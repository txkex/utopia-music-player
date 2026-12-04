#import "Common.h"

@implementation LyricLine @end

#pragma mark - Parsing

// "[01:23.45] text", "[01:23] text", several stamps per line, and metadata tags like [ar:Artist] (ignored).
static NSArray<LyricLine *> *ParseLRC(NSString *s, BOOL *synced) {
  static NSRegularExpression *re;
  static dispatch_once_t once;
  dispatch_once(&once, ^{ re = [NSRegularExpression regularExpressionWithPattern:@"\\[(\\d{1,3}):(\\d{1,2})(?:[.:](\\d{1,3}))?\\]" options:0 error:nil]; });
  NSMutableArray *out = [NSMutableArray array];
  NSString *norm = [[s stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"] stringByReplacingOccurrencesOfString:@"\r" withString:@"\n"];
  double shift = 0; // [offset:+500] = show every line half a second sooner
  NSRange off = [norm rangeOfString:@"\\[offset:\\s*[+-]?\\d+\\s*\\]" options:NSRegularExpressionSearch | NSCaseInsensitiveSearch];
  if (off.location != NSNotFound) {
    NSString *tag = [norm substringWithRange:off]; NSRange colon = [tag rangeOfString:@":"];
    shift = [[[tag substringFromIndex:colon.location + 1] stringByTrimmingCharactersInSet:[NSCharacterSet characterSetWithCharactersInString:@" ]+"]] doubleValue] / 1000.0;
  }
  for (NSString *raw in [norm componentsSeparatedByString:@"\n"]) {
    NSArray *ms = [re matchesInString:raw options:0 range:NSMakeRange(0, raw.length)];
    NSMutableArray *stamps = [NSMutableArray array]; NSUInteger end = 0;
    for (NSTextCheckingResult *m in ms) {
      if (m.range.location != end) break; // stamps only count at the start of the line
      double mins = [[raw substringWithRange:[m rangeAtIndex:1]] doubleValue], sec = [[raw substringWithRange:[m rangeAtIndex:2]] doubleValue], frac = 0;
      if ([m rangeAtIndex:3].location != NSNotFound) { NSString *f = [raw substringWithRange:[m rangeAtIndex:3]]; frac = f.doubleValue / pow(10, f.length); }
      [stamps addObject:@(mins * 60 + sec + frac)]; end = NSMaxRange(m.range);
    }
    if (!stamps.count) continue;
    NSString *text = [[raw substringFromIndex:end] stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    for (NSNumber *t in stamps) { LyricLine *l = [LyricLine new]; l.t = MAX(0, t.doubleValue - shift); l.text = text; [out addObject:l]; }
  }
  if (!out.count) { *synced = NO; return nil; }
  [out sortUsingComparator:^NSComparisonResult(LyricLine *a, LyricLine *b) { return a.t < b.t ? NSOrderedAscending : (a.t > b.t ? NSOrderedDescending : NSOrderedSame); }];
  *synced = YES; return out;
}

static NSArray<LyricLine *> *ParsePlain(NSString *s) {
  NSMutableArray *out = [NSMutableArray array]; BOOL lastBlank = YES;
  NSString *norm = [[s stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"] stringByReplacingOccurrencesOfString:@"\r" withString:@"\n"];
  for (NSString *raw in [norm componentsSeparatedByString:@"\n"]) {
    NSString *t = [raw stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
    if (!t.length && lastBlank) continue; // collapse runs of blank lines
    lastBlank = !t.length;
    LyricLine *l = [LyricLine new]; l.text = t; [out addObject:l];
  }
  while (out.count && !((LyricLine *)out.lastObject).text.length) [out removeLastObject];
  return out;
}

// Text that may be LRC (has stamps) or plain.
static Lyrics *FromText(NSString *s, NSString *source) {
  if (![s isKindOfClass:NSString.class] || ![s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].length) return nil;
  BOOL synced = NO; NSArray *lines = ParseLRC(s, &synced);
  if (!lines.count) { lines = ParsePlain(s); synced = NO; }
  if (!lines.count) return nil;
  Lyrics *l = [Lyrics new]; l.lines = lines; l.synced = synced; l.source = source; return l;
}

static Lyrics *FromJellyfin(NSArray<NSDictionary *> *items) {
  NSMutableArray *lines = [NSMutableArray array]; BOOL synced = NO;
  for (NSDictionary *i in items) {
    if (![i isKindOfClass:NSDictionary.class]) continue;
    LyricLine *l = [LyricLine new]; l.text = [i[@"Text"] isKindOfClass:NSString.class] ? i[@"Text"] : @"";
    if ([i[@"Start"] isKindOfClass:NSNumber.class]) { l.t = [i[@"Start"] doubleValue] / 1e7; synced = YES; }
    [lines addObject:l];
  }
  if (!lines.count) return nil;
  Lyrics *r = [Lyrics new]; r.lines = lines; r.synced = synced; r.source = @"Jellyfin"; return r;
}

#pragma mark - Disk cache

static NSString *CacheDir(void) {
  static NSString *d; static dispatch_once_t t;
  dispatch_once(&t, ^{
    d = [[NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"Lyrics"] copy];
    [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  });
  return d;
}
static NSString *FileName(Track *t) {
  NSString *id_ = t.uid ?: [NSString stringWithFormat:@"x%lu", (unsigned long)[[t.artist stringByAppendingString:t.title ?: @""] hash]];
  return [[id_ stringByReplacingOccurrencesOfString:@":" withString:@"_"] stringByAppendingString:@".json"];
}
static NSString *CachePath(Track *t) { return [CacheDir() stringByAppendingPathComponent:FileName(t)]; }

// Lyrics of downloaded songs live here (Application Support), so they survive Clear Cache and iOS cleaning up Caches.
static NSString *OfflineDir(void) {
  static NSString *d; static dispatch_once_t t;
  dispatch_once(&t, ^{
    d = [[NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"Lyrics"] copy];
    [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  });
  return d;
}
static NSString *OfflinePath(Track *t) { return [OfflineDir() stringByAppendingPathComponent:FileName(t)]; }
static NSData *LyricsJSON(Lyrics *l) {
  NSMutableArray *a = [NSMutableArray array]; for (LyricLine *x in l.lines) [a addObject:@[@(x.t), x.text ?: @""]];
  return [NSJSONSerialization dataWithJSONObject:@{@"synced": @(l.synced), @"source": l.source ?: @"", @"lines": a} options:0 error:nil];
}
// Main thread. Whenever lyrics turn up for a song that is downloaded, they are kept with the download.
static void SaveOffline(Track *t, Lyrics *l) {
  if (!l || !t.uid.length || ![[Downloads shared] isDownloaded:t]) return;
  NSString *p = OfflinePath(t);
  if ([[NSFileManager defaultManager] fileExistsAtPath:p]) return;
  [LyricsJSON(l) writeToFile:p atomically:YES];
}
static void SaveCache(Track *t, Lyrics *l) { // l == nil records "nothing found" so we don't ask the internet again for two weeks
  NSDictionary *d;
  if (l) {
    NSMutableArray *a = [NSMutableArray array]; for (LyricLine *x in l.lines) [a addObject:@[@(x.t), x.text ?: @""]];
    d = @{@"synced": @(l.synced), @"source": l.source ?: @"", @"lines": a};
  } else d = @{@"none": @YES, @"ts": @([NSDate date].timeIntervalSince1970)};
  NSData *data = [NSJSONSerialization dataWithJSONObject:d options:0 error:nil];
  [data writeToFile:CachePath(t) atomically:YES];
}
static Lyrics *FromCache(NSDictionary *j) {
  NSArray *a = [j[@"lines"] isKindOfClass:NSArray.class] ? j[@"lines"] : nil; if (!a.count) return nil;
  NSMutableArray *lines = [NSMutableArray array];
  for (NSArray *p in a) { if (p.count < 2) continue; LyricLine *l = [LyricLine new]; l.t = [p[0] doubleValue]; l.text = p[1]; [lines addObject:l]; }
  Lyrics *r = [Lyrics new]; r.lines = lines; r.synced = [j[@"synced"] boolValue]; r.source = j[@"source"]; return r;
}

#pragma mark - LRCLIB (free, no key; https://lrclib.net)

static void LrclibGet(NSString *path, NSDictionary<NSString *, NSString *> *q, void (^done)(id json, NSInteger code)) {
  NSURLComponents *c = [NSURLComponents componentsWithString:[@"https://lrclib.net/api/" stringByAppendingString:path]];
  NSMutableArray *items = [NSMutableArray array];
  for (NSString *k in q) if (q[k].length) [items addObject:[NSURLQueryItem queryItemWithName:k value:q[k]]];
  c.queryItems = items;
  NSMutableURLRequest *r = [NSMutableURLRequest requestWithURL:c.URL cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:15];
  [r setValue:@"UtopiaMusicPlayer/0.3 (iOS music player)" forHTTPHeaderField:@"User-Agent"];
  [[[NSURLSession sharedSession] dataTaskWithRequest:r completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
    NSInteger code = [resp isKindOfClass:NSHTTPURLResponse.class] ? [(NSHTTPURLResponse *)resp statusCode] : 0;
    id j = (data && code / 100 == 2) ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    done(j, code);
  }] resume];
}

static Lyrics *FromLrclib(NSDictionary *j) {
  if (![j isKindOfClass:NSDictionary.class]) return nil;
  Lyrics *l = FromText(j[@"syncedLyrics"], @"LRCLIB");
  if (l.synced) return l;
  return FromText(j[@"plainLyrics"], @"LRCLIB");
}

// done(lyrics, definitive): definitive is NO when the request failed (offline, server down) so nothing gets cached as "none".
static void LrclibFind(Track *t, void (^done)(Lyrics *l, BOOL definitive)) {
  NSMutableDictionary *q = [@{@"artist_name": t.artist ?: @"", @"track_name": t.title ?: @"", @"album_name": t.album ?: @""} mutableCopy];
  if (t.duration > 0) q[@"duration"] = [NSString stringWithFormat:@"%d", (int)(t.duration + .5)];
  LrclibGet(@"get", q, ^(id j, NSInteger code) {
    Lyrics *l = FromLrclib(j);
    if (l) { done(l, YES); return; }
    if (code != 404 && code / 100 != 2) { done(nil, NO); return; } // network trouble: try again another time
    // No exact match (album names often differ). Fall back to a looser search and take the closest length.
    LrclibGet(@"search", @{@"track_name": t.title ?: @"", @"artist_name": t.artist ?: @""}, ^(id arr, NSInteger c2) {
      if (![arr isKindOfClass:NSArray.class]) { done(nil, c2 == 404 || c2 / 100 == 2); return; }
      NSDictionary *best = nil; double bestGap = 1e9;
      for (NSDictionary *d in arr) {
        if (![d isKindOfClass:NSDictionary.class]) continue;
        BOOL hasSynced = [d[@"syncedLyrics"] isKindOfClass:NSString.class] && [d[@"syncedLyrics"] length];
        BOOL hasPlain = [d[@"plainLyrics"] isKindOfClass:NSString.class] && [d[@"plainLyrics"] length];
        if (!hasSynced && !hasPlain) continue;
        double gap = t.duration > 0 ? fabs([d[@"duration"] doubleValue] - t.duration) : 0;
        if (t.duration > 0 && gap > 4) continue; // a different recording
        if (!hasSynced) gap += 100; // prefer synced when lengths are close
        if (gap < bestGap) { bestGap = gap; best = d; }
      }
      done(best ? FromLrclib(best) : nil, YES);
    });
  });
}

#pragma mark - Your own lyric files

static NSString *Loose(NSString *s) { // no case, accents, spaces or punctuation
  if (!s.length) return @"";
  NSString *f = [s stringByFoldingWithOptions:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch locale:nil];
  return [[f componentsSeparatedByCharactersInSet:NSCharacterSet.alphanumericCharacterSet.invertedSet] componentsJoinedByString:@""];
}
// "Artist - Title.lrc", "Title - Artist.lrc", "Artist - Album - Title.lrc", "01 Title.lrc" or "Title.lrc" (synced .lrc wins over .txt).
static Lyrics *FromFolder(Track *t) {
  NSString *dir = [Lyrics folder];
  NSArray *names = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:dir error:nil];
  if (!names.count || !t.title.length) return nil;
  NSString *ti = Loose(t.title), *ar = Loose(t.artist), *al = Loose(t.album);
  NSArray *strong = ar.length ? @[[ar stringByAppendingString:ti], [ti stringByAppendingString:ar], [[ar stringByAppendingString:al] stringByAppendingString:ti]] : @[];
  NSString *best = nil; int bestScore = 0;
  for (NSString *n in names) {
    NSString *ext = n.pathExtension.lowercaseString; if (![ext isEqual:@"lrc"] && ![ext isEqual:@"txt"]) continue;
    NSString *base = n.stringByDeletingPathExtension;
    base = [base stringByReplacingOccurrencesOfString:@"^\\d{1,3}(\\s*[-._]\\s*|\\s+)" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, base.length)];
    NSString *k = Loose(base); int score = 0;
    if ([strong containsObject:k]) score = 3; else if ([k isEqualToString:ti]) score = 2; else continue;
    if ([ext isEqual:@"lrc"]) score += 1;
    if (score > bestScore) { bestScore = score; best = n; }
  }
  if (!best) return nil;
  NSData *d = [NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:best]];
  NSString *s = d ? ([[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] ?: [[NSString alloc] initWithData:d encoding:NSWindowsCP1252StringEncoding]) : nil;
  if ([s hasPrefix:@"\uFEFF"]) s = [s substringFromIndex:1];
  return FromText(s, @"Lyrics file");
}

#pragma mark - Lyrics

@implementation Lyrics

+ (NSString *)folder {
  NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
  NSString *dir = [[docs stringByAppendingPathComponent:@"Utopia"] stringByAppendingPathComponent:@"Lyrics"];
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return dir;
}
+ (void)forget:(Track *)t {
  if (!t) return;
  [[NSFileManager defaultManager] removeItemAtPath:CachePath(t) error:nil];
  [[NSFileManager defaultManager] removeItemAtPath:OfflinePath(t) error:nil];
}
+ (double)offsetFor:(Track *)t {
  if (!t.uid.length) return 0;
  return [[[NSUserDefaults standardUserDefaults] dictionaryForKey:@"lyricOffsets"][t.uid] doubleValue];
}
+ (void)setOffset:(double)secs for:(Track *)t {
  if (!t.uid.length) return;
  NSMutableDictionary *d = [[[NSUserDefaults standardUserDefaults] dictionaryForKey:@"lyricOffsets"] mutableCopy] ?: [NSMutableDictionary dictionary];
  if (fabs(secs) < .01) [d removeObjectForKey:t.uid]; else d[t.uid] = @(secs);
  [[NSUserDefaults standardUserDefaults] setObject:d forKey:@"lyricOffsets"];
}

+ (void)clearCache { [[NSFileManager defaultManager] removeItemAtPath:CacheDir() error:nil]; [[NSFileManager defaultManager] createDirectoryAtPath:CacheDir() withIntermediateDirectories:YES attributes:nil error:nil]; }

+ (void)downloadFor:(Track *)t {
  if (!t.uid.length) return;
  // An earlier "nothing found" note shouldn't stop a deliberate download from looking again.
  NSData *c = [NSData dataWithContentsOfFile:CachePath(t)];
  id cj = c ? [NSJSONSerialization JSONObjectWithData:c options:0 error:nil] : nil;
  if ([cj isKindOfClass:NSDictionary.class] && cj[@"none"]) [[NSFileManager defaultManager] removeItemAtPath:CachePath(t) error:nil];
  [self fetchFor:t done:^(Lyrics *l) {}]; // fetchFor keeps whatever it finds with the download (SaveOffline)
}
+ (void)removeOffline:(Track *)t { if (t.uid.length) [[NSFileManager defaultManager] removeItemAtPath:OfflinePath(t) error:nil]; }
+ (void)removeAllOffline {
  NSFileManager *fm = [NSFileManager defaultManager];
  for (NSString *f in [fm contentsOfDirectoryAtPath:OfflineDir() error:nil] ?: @[]) [fm removeItemAtPath:[OfflineDir() stringByAppendingPathComponent:f] error:nil];
}

// The lyrics tag of an on-device song (what you'd see in Apple Music). Usually plain text, occasionally LRC.
static Lyrics *EmbeddedLyrics(Track *t) {
  if (!t.persistentID) return nil;
  MPMediaQuery *q = [MPMediaQuery songsQuery];
  [q addFilterPredicate:[MPMediaPropertyPredicate predicateWithValue:@(t.persistentID) forProperty:MPMediaItemPropertyPersistentID]];
  return FromText(q.items.firstObject.lyrics, @"Song file");
}

+ (void)fetchFor:(Track *)t done:(void (^)(Lyrics *))done {
  if (!t) { done(nil); return; }
  void (^deliver)(Lyrics *) = ^(Lyrics *l) { dispatch_async(dispatch_get_main_queue(), ^{ SaveOffline(t, l); done(l); }); };
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    // Your own files come first (not cached: change the file and it shows next time).
    Lyrics *mine = FromFolder(t);
    if (mine) { dispatch_async(dispatch_get_main_queue(), ^{ done(mine); }); return; }
    // 0. lyrics saved with a downloaded song (works offline)
    NSData *off = [NSData dataWithContentsOfFile:OfflinePath(t)];
    id oj = off ? [NSJSONSerialization JSONObjectWithData:off options:0 error:nil] : nil;
    if ([oj isKindOfClass:NSDictionary.class]) { Lyrics *l = FromCache(oj); if (l) { deliver(l); return; } }
    // 1. disk cache
    NSData *cached = [NSData dataWithContentsOfFile:CachePath(t)];
    id cj = cached ? [NSJSONSerialization JSONObjectWithData:cached options:0 error:nil] : nil;
    if ([cj isKindOfClass:NSDictionary.class]) {
      if (cj[@"none"]) { if ([NSDate date].timeIntervalSince1970 - [cj[@"ts"] doubleValue] < 14 * 86400) { deliver(nil); return; } }
      else { Lyrics *l = FromCache(cj); if (l) { deliver(l); return; } }
    }
    __block Lyrics *best = nil; // best unsynced lyrics seen so far, used if nothing synced turns up
    void (^finish)(Lyrics *, BOOL) = ^(Lyrics *l, BOOL cacheMiss) {
      if (l) SaveCache(t, l); else if (cacheMiss) SaveCache(t, nil);
      deliver(l);
    };
    // 2. online sources, run after the free local ones
    void (^online)(void) = ^{
      if (![Settings boolFor:@"onlineLyrics"]) { finish(best, NO); return; }
      LrclibFind(t, ^(Lyrics *l, BOOL definitive) {
        if (l.synced || (l && !best)) { finish(l, NO); return; }
        finish(best, definitive && !best);
      });
    };
    // 3. on-device lyrics tag
    void (^embedded)(void) = ^{
      Lyrics *e = EmbeddedLyrics(t);
      if (e.synced) { finish(e, NO); return; }
      if (e && !best) best = e;
      online();
    };
    // 4. Jellyfin first (it is the fastest and the most likely to match your files)
    [[Jellyfin shared] lyricsFor:t done:^(NSArray<NSDictionary *> *items) {
      Lyrics *j = items ? FromJellyfin(items) : nil;
      if (j.synced) { finish(j, NO); return; }
      if (j) best = j;
      dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), embedded);
    }];
  });
}
@end
