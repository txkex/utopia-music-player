#import "Common.h"
#import <ImageIO/ImageIO.h>

// Album covers and release years from the internet, used only when neither the song file on this iPod nor Jellyfin has them.
// Order: iTunes Search (cover + year), then Deezer (cover). Both are free and need no account.
// Everything found is saved (Caches/OnlineArt + online-info.json) so each album is looked up once; "nothing found" is
// remembered for two weeks. Requests go out one at a time with a pause between them, to stay well inside the services' limits.

static NSString *Dir(void) {
  static NSString *d; static dispatch_once_t t;
  dispatch_once(&t, ^{
    d = [[NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"OnlineArt"] copy];
    [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  });
  return d;
}
static NSString *InfoPath(void) { return [Dir() stringByAppendingPathComponent:@"online-info.json"]; }

static NSString *Loose(NSString *s) {
  if (!s.length) return @"";
  NSString *f = [s stringByFoldingWithOptions:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch locale:nil];
  return [[f componentsSeparatedByCharactersInSet:NSCharacterSet.alphanumericCharacterSet.invertedSet] componentsJoinedByString:@""];
}
static NSString *Plain(NSString *s) { // "Album (Deluxe Edition) [Remastered]" -> "Album"
  if (!s.length) return @"";
  return [[s stringByReplacingOccurrencesOfString:@"\\s*[\\(\\[][^\\)\\]]*[\\)\\]]" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, s.length)]
          stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
}
static NSString *ArtistOf(Track *t) { return t.albumArtist.length ? t.albumArtist : (t.artist ?: @""); }
// One id per album (or per song when it has no album name), used for file names and the info table.
static NSString *KeyFor(Track *t) {
  NSString *s = t.album.length ? [NSString stringWithFormat:@"a|%@|%@", Loose(ArtistOf(t)), Loose(Plain(t.album))]
                               : [NSString stringWithFormat:@"s|%@|%@", Loose(t.artist), Loose(t.title)];
  uint64_t h = 1469598103934665603ULL; // FNV-1a
  for (NSUInteger i = 0; i < s.length; i++) { h ^= [s characterAtIndex:i]; h *= 1099511628211ULL; }
  return [NSString stringWithFormat:@"%016llx", h];
}

@implementation OnlineInfo {
  NSMutableDictionary *_info;                                  // key -> {year, art (file name), none (time of a miss)}
  NSMutableDictionary<NSString *, NSMutableArray *> *_waiting; // key -> callbacks for a lookup in progress
  dispatch_queue_t _q; NSTimeInterval _last, _offlineUntil; // _offlineUntil: no network, so skip lookups for a minute
}
+ (instancetype)shared {
  static OnlineInfo *s; static dispatch_once_t t;
  dispatch_once(&t, ^{
    s = [OnlineInfo new]; s->_waiting = [NSMutableDictionary dictionary];
    s->_q = dispatch_queue_create("utopia.onlineinfo", DISPATCH_QUEUE_SERIAL);
    NSData *d = [NSData dataWithContentsOfFile:InfoPath()];
    id j = d ? [NSJSONSerialization JSONObjectWithData:d options:NSJSONReadingMutableContainers error:nil] : nil;
    s->_info = [j isKindOfClass:NSMutableDictionary.class] ? j : [NSMutableDictionary dictionary];
  });
  return s;
}
+ (BOOL)enabled { return [Settings boolFor:@"onlineInfo"]; }

- (void)save {
  NSDictionary *copy; @synchronized (self) { copy = [_info copy]; }
  NSData *d = [NSJSONSerialization dataWithJSONObject:copy options:0 error:nil];
  if (d) [d writeToFile:InfoPath() atomically:YES];
}

// Blocking GET on the lookup queue, spaced out so the services aren't flooded when a grid of covers scrolls by.
- (id)json:(NSString *)url code:(NSInteger *)codeOut {
  NSTimeInterval gap = 1.2 - ([NSDate date].timeIntervalSince1970 - _last);
  if (gap > 0) [NSThread sleepForTimeInterval:gap];
  _last = [NSDate date].timeIntervalSince1970;
  NSMutableURLRequest *r = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:url] cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:15];
  [r setValue:@"UtopiaMusicPlayer/0.3 (iOS music player)" forHTTPHeaderField:@"User-Agent"];
  __block id out = nil; __block NSInteger code = 0;
  dispatch_semaphore_t sem = dispatch_semaphore_create(0);
  [[[NSURLSession sharedSession] dataTaskWithRequest:r completionHandler:^(NSData *d, NSURLResponse *resp, NSError *e) {
    code = [resp isKindOfClass:NSHTTPURLResponse.class] ? [(NSHTTPURLResponse *)resp statusCode] : 0;
    if (d && code / 100 == 2) out = [NSJSONSerialization JSONObjectWithData:d options:0 error:nil];
    dispatch_semaphore_signal(sem);
  }] resume];
  dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC));
  if (codeOut) *codeOut = code;
  return out;
}
static NSString *Q(NSString *s) { return [s stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.alphanumericCharacterSet] ?: @""; }

// How well a result's names fit the song: 0 = not this album.
static int Fit(Track *t, NSString *artist, NSString *album, NSString *title) {
  NSString *wa = Loose(ArtistOf(t)), *wa2 = Loose(t.artist), *ra = Loose(artist);
  BOOL artistOK = ra.length && ((wa.length && ([ra containsString:wa] || [wa containsString:ra])) || (wa2.length && ([ra containsString:wa2] || [wa2 containsString:ra])));
  if (!artistOK) return 0;
  if (t.album.length) {
    NSString *want = Loose(Plain(t.album)), *got = Loose(Plain(album));
    if ([want isEqualToString:got]) return 3;
    if (want.length >= 4 && got.length && ([got hasPrefix:want] || [want hasPrefix:got])) return 2;
    return 0;
  }
  return [Loose(title) isEqualToString:Loose(t.title)] ? 2 : 0;
}

// Runs on _q. Returns {year, artURL} (either may be missing), or nil when the services couldn't be reached.
- (NSDictionary *)lookUp:(Track *)t {
  NSString *artist = ArtistOf(t); NSMutableDictionary *got = [NSMutableDictionary dictionary]; BOOL reached = NO;
  // 1. iTunes Search: album (or the song, when there's no album name)
  NSString *term = Q([NSString stringWithFormat:@"%@ %@", artist, t.album.length ? Plain(t.album) : (t.title ?: @"")]);
  NSString *url = [NSString stringWithFormat:@"https://itunes.apple.com/search?media=music&entity=%@&limit=15&term=%@", t.album.length ? @"album" : @"song", term];
  NSInteger code = 0; NSDictionary *j = [self json:url code:&code];
  if (code / 100 == 2) reached = YES;
  NSDictionary *best = nil; int bestFit = 0;
  for (NSDictionary *r in ([j isKindOfClass:NSDictionary.class] && [j[@"results"] isKindOfClass:NSArray.class]) ? j[@"results"] : @[]) {
    if (![r isKindOfClass:NSDictionary.class]) continue;
    int f = Fit(t, r[@"artistName"], r[@"collectionName"], r[@"trackName"]);
    if (f > bestFit) { bestFit = f; best = r; }
  }
  if (best) {
    NSString *art = [best[@"artworkUrl100"] isKindOfClass:NSString.class] ? best[@"artworkUrl100"] : nil;
    if (art.length) got[@"art"] = [art stringByReplacingOccurrencesOfString:@"100x100bb" withString:@"600x600bb"];
    NSString *rd = [best[@"releaseDate"] isKindOfClass:NSString.class] ? best[@"releaseDate"] : nil;
    if (rd.length >= 4 && [rd substringToIndex:4].integerValue > 1800) got[@"year"] = @([rd substringToIndex:4].integerValue);
  }
  // 2. Deezer, for a cover iTunes didn't have
  if (!got[@"art"]) {
    NSString *dq = t.album.length ? [NSString stringWithFormat:@"artist:\"%@\" album:\"%@\"", artist, Plain(t.album)] : [NSString stringWithFormat:@"artist:\"%@\" track:\"%@\"", t.artist ?: @"", t.title ?: @""];
    NSString *durl = [NSString stringWithFormat:@"https://api.deezer.com/search/%@?limit=10&q=%@", t.album.length ? @"album" : @"track", Q(dq)];
    NSInteger c2 = 0; NSDictionary *dj = [self json:durl code:&c2];
    if (c2 / 100 == 2) reached = YES;
    for (NSDictionary *r in ([dj isKindOfClass:NSDictionary.class] && [dj[@"data"] isKindOfClass:NSArray.class]) ? dj[@"data"] : @[]) {
      if (![r isKindOfClass:NSDictionary.class]) continue;
      NSDictionary *al = t.album.length ? r : ([r[@"album"] isKindOfClass:NSDictionary.class] ? r[@"album"] : nil);
      NSString *an = [r[@"artist"] isKindOfClass:NSDictionary.class] ? r[@"artist"][@"name"] : nil;
      if (Fit(t, an, al[@"title"], r[@"title"]) && [al[@"cover_xl"] isKindOfClass:NSString.class]) { got[@"art"] = al[@"cover_xl"]; break; }
    }
  }
  return reached || got.count ? got : nil;
}

// Finds (once) what the internet knows about the song's album, then calls back on main with the saved entry (or nil).
- (void)entryFor:(Track *)t done:(void (^)(NSDictionary *e))done {
  if (!t || (!t.album.length && !t.title.length) || (!t.artist.length && !t.albumArtist.length)) { done(nil); return; }
  NSString *key = KeyFor(t);
  NSDictionary *e; @synchronized (self) { e = _info[key]; }
  if (e && (!e[@"none"] || [NSDate date].timeIntervalSince1970 - [e[@"none"] doubleValue] < 14 * 86400)) { done(e); return; }
  if (![OnlineInfo enabled] || [NSDate date].timeIntervalSince1970 < _offlineUntil) { done(nil); return; }
  @synchronized (self) {
    NSMutableArray *w = _waiting[key];
    if (w) { [w addObject:[done copy]]; return; }
    _waiting[key] = [NSMutableArray arrayWithObject:[done copy]];
  }
  dispatch_async(_q, ^{
    NSDictionary *found = nil, *res = [self lookUp:t];
    if (!res) self->_offlineUntil = [NSDate date].timeIntervalSince1970 + 60;
    if (res) {
      NSMutableDictionary *n = [NSMutableDictionary dictionary];
      if (res[@"year"]) n[@"year"] = res[@"year"];
      if (res[@"art"]) { // save the cover now, so it works offline from here on
        NSData *img = [NSData dataWithContentsOfURL:[NSURL URLWithString:res[@"art"]]];
        if (img.length && [UIImage imageWithData:img]) { NSString *f = [key stringByAppendingString:@".jpg"]; if ([img writeToFile:[Dir() stringByAppendingPathComponent:f] atomically:YES]) n[@"art"] = f; }
      }
      if (!n.count) n[@"none"] = @([NSDate date].timeIntervalSince1970);
      @synchronized (self) { self->_info[key] = n; }
      [self save]; found = n;
    }
    NSArray *ws; @synchronized (self) { ws = self->_waiting[key]; [self->_waiting removeObjectForKey:key]; }
    dispatch_async(dispatch_get_main_queue(), ^{ for (void (^w)(NSDictionary *) in ws) w(found); });
  });
}

- (void)coverFor:(Track *)t px:(CGFloat)px done:(void (^)(UIImage *))done {
  [self entryFor:t done:^(NSDictionary *e) {
    NSString *f = e[@"art"]; if (!f.length) { done(nil); return; }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
      NSString *path = [Dir() stringByAppendingPathComponent:f]; UIImage *i = nil;
      CGImageSourceRef src = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
      if (src) {
        NSDictionary *o = @{(id)kCGImageSourceCreateThumbnailFromImageAlways: @YES, (id)kCGImageSourceCreateThumbnailWithTransform: @YES, (id)kCGImageSourceThumbnailMaxPixelSize: @(px)};
        CGImageRef cg = CGImageSourceCreateThumbnailAtIndex(src, 0, (__bridge CFDictionaryRef)o); CFRelease(src);
        if (cg) { i = [UIImage imageWithCGImage:cg scale:UIScreen.mainScreen.scale orientation:UIImageOrientationUp]; CGImageRelease(cg); }
      }
      dispatch_async(dispatch_get_main_queue(), ^{ done(i); });
    });
  }];
}

- (NSInteger)cachedYearFor:(Track *)t {
  if (!t) return 0;
  NSDictionary *e; @synchronized (self) { e = _info[KeyFor(t)]; }
  return [e[@"year"] integerValue];
}
- (void)yearFor:(Track *)t done:(void (^)(NSInteger year))done {
  [self entryFor:t done:^(NSDictionary *e) { done([e[@"year"] integerValue]); }];
}

- (void)clear {
  @synchronized (self) { [_info removeAllObjects]; }
  NSFileManager *fm = [NSFileManager defaultManager];
  for (NSString *f in [fm contentsOfDirectoryAtPath:Dir() error:nil] ?: @[]) [fm removeItemAtPath:[Dir() stringByAppendingPathComponent:f] error:nil];
}
@end
