#import "Common.h"
#import <ImageIO/ImageIO.h>
#import <dlfcn.h>
#import <objc/message.h>

NSString *const LibraryChangedNotification = @"LibraryChanged";
NSString *const LibrarySyncNotification = @"LibrarySync";
static NSString *const kLastSyncKey = @"jf_lastSync";

NSString *FormatCount(NSInteger n) { return [NSNumberFormatter localizedStringFromNumber:@(n) numberStyle:NSNumberFormatterDecimalStyle]; }
NSString *FormatDuration(double s) {
  long t = (long)(s + .5), h = t / 3600, m = (t % 3600) / 60;
  if (h >= 48) return [NSString stringWithFormat:@"%ldd %ldh", h / 24, h % 24];
  if (h) return [NSString stringWithFormat:@"%ldh %ldm", h, m];
  if (m) return [NSString stringWithFormat:@"%ld min", m];
  return [NSString stringWithFormat:@"%lds", t];
}

@implementation Track @end
@implementation Album @end
@implementation Artist @end

#pragma mark - Artwork

// Jellyfin covers are saved on disk (Caches/Art) in two sizes, so grids open instantly, work offline, and every row of an album shares one file.
static NSString *ArtDir(void) {
  static NSString *d; static dispatch_once_t t;
  dispatch_once(&t, ^{
    d = [[NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"Art"] copy];
    [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  });
  return d;
}
static NSString *ArtPath(NSString *artId, BOOL big) {
  return [ArtDir() stringByAppendingPathComponent:[NSString stringWithFormat:@"%@_%@.jpg", [artId stringByReplacingOccurrencesOfString:@"/" withString:@"_"], big ? @"l" : @"s"]];
}
// Decodes a saved cover straight to the size needed (px = pixels), without inflating the whole picture.
static UIImage *Thumb(NSString *path, CGFloat px) {
  CGImageSourceRef src = CGImageSourceCreateWithURL((__bridge CFURLRef)[NSURL fileURLWithPath:path], NULL);
  if (!src) return nil;
  NSDictionary *o = @{(id)kCGImageSourceCreateThumbnailFromImageAlways: @YES, (id)kCGImageSourceCreateThumbnailWithTransform: @YES,
                      (id)kCGImageSourceShouldCacheImmediately: @YES, (id)kCGImageSourceThumbnailMaxPixelSize: @(px)};
  CGImageRef cg = CGImageSourceCreateThumbnailAtIndex(src, 0, (__bridge CFDictionaryRef)o);
  CFRelease(src);
  if (!cg) return nil;
  UIImage *i = [UIImage imageWithCGImage:cg scale:UIScreen.mainScreen.scale orientation:UIImageOrientationUp];
  CGImageRelease(cg);
  return i;
}
static NSMutableDictionary<NSString *, NSMutableArray *> *InFlight(void) {
  static NSMutableDictionary *m; static dispatch_once_t t;
  dispatch_once(&t, ^{ m = [NSMutableDictionary dictionary]; });
  return m;
}

@implementation Art
+ (NSCache *)cache { static NSCache *c; static dispatch_once_t t; dispatch_once(&t, ^{ c = [NSCache new]; c.countLimit = 160; }); return c; }
+ (UIImage *)placeholder {
  static UIImage *p; static dispatch_once_t t;
  dispatch_once(&t, ^{
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(200, 200), YES, 0);
    [[UIColor colorWithWhite:.16 alpha:1] setFill]; UIRectFill(CGRectMake(0, 0, 200, 200));
    NSDictionary *a = @{NSFontAttributeName: [UIFont systemFontOfSize:90], NSForegroundColorAttributeName: [UIColor colorWithWhite:.4 alpha:1]};
    NSString *n = @"\u266A"; CGSize s = [n sizeWithAttributes:a];
    [n drawAtPoint:CGPointMake((200 - s.width) / 2, (200 - s.height) / 2) withAttributes:a];
    p = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  });
  return p;
}

// Downloads url to path. Several callers asking for the same file share one request.
+ (void)fetch:(NSURL *)u to:(NSString *)path then:(void (^)(void))then {
  NSMutableDictionary *m = InFlight();
  @synchronized (m) {
    NSMutableArray *w = m[path];
    if (w) { [w addObject:[then copy]]; return; }
    m[path] = [NSMutableArray arrayWithObject:[then copy]];
  }
  [[[NSURLSession sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
    NSInteger code = [r isKindOfClass:NSHTTPURLResponse.class] ? [(NSHTTPURLResponse *)r statusCode] : 0;
    if (d.length && code / 100 == 2 && [r.MIMEType hasPrefix:@"image/"]) [d writeToFile:path atomically:YES];
    NSArray *ws; @synchronized (m) { ws = m[path]; [m removeObjectForKey:path]; }
    for (void (^w)(void) in ws) w();
  }] resume];
}

+ (void)jellyfinArt:(Track *)t px:(CGFloat)px done:(void (^)(UIImage *))fin {
  BOOL big = px > 300; NSString *aid = t.artId, *want = ArtPath(aid, big), *other = ArtPath(aid, !big);
  NSURL *base = t.artURL;
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    NSFileManager *fm = [NSFileManager defaultManager];
    if ([fm fileExistsAtPath:want]) { UIImage *i = Thumb(want, px); if (i) { fin(i); return; } }
    if (!base) { fin([fm fileExistsAtPath:other] ? Thumb(other, px) : nil); return; } // signed out: use whichever size was saved
    NSURL *u = [NSURL URLWithString:[base.absoluteString stringByAppendingFormat:@"&maxHeight=%d", big ? 600 : 300]];
    [self fetch:u to:want then:^{
      UIImage *i = [fm fileExistsAtPath:want] ? Thumb(want, px) : nil;
      if (!i && [fm fileExistsAtPath:other]) i = Thumb(other, px); // offline: any saved size beats a placeholder
      fin(i);
    }];
  });
}

+ (void)image:(Track *)t size:(CGFloat)pt done:(void (^)(UIImage *))done {
  NSString *k = [NSString stringWithFormat:@"%@|%d", t.key, (int)pt];
  UIImage *hit = [[self cache] objectForKey:k];
  if (hit) { done(hit); return; }
  void (^give)(UIImage *) = ^(UIImage *i) {
    if (i) [[self cache] setObject:i forKey:k];
    dispatch_async(dispatch_get_main_queue(), ^{ done(i); });
  };
  // The song file's own cover or Jellyfin's always wins; only when there is none is it looked up online.
  void (^fin)(UIImage *) = ^(UIImage *i) {
    if (i || ![OnlineInfo enabled]) { give(i); return; }
    dispatch_async(dispatch_get_main_queue(), ^{ [[OnlineInfo shared] coverFor:t px:pt * UIScreen.mainScreen.scale done:give]; });
  };
  if (t.artwork) {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ fin([t.artwork imageWithSize:CGSizeMake(pt, pt)]); });
  } else if (t.artId.length) {
    [self jellyfinArt:t px:pt * UIScreen.mainScreen.scale done:fin];
  } else if (t.artURL) {
    NSURL *u = [NSURL URLWithString:[t.artURL.absoluteString stringByAppendingFormat:@"&maxHeight=%d", (int)(pt * 2)]];
    [[[NSURLSession sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) { fin(d ? [UIImage imageWithData:d] : nil); }] resume];
  } else fin(nil);
}

// Forgets every saved cover except the ones that belong to downloaded songs (those have to keep working offline).
+ (void)clearCache {
  [[self cache] removeAllObjects];
  NSMutableSet *keep = [NSMutableSet set];
  for (Track *t in [Downloads shared].tracks) {
    if (!t.artId.length) continue;
    [keep addObject:ArtPath(t.artId, NO).lastPathComponent]; [keep addObject:ArtPath(t.artId, YES).lastPathComponent];
  }
  NSFileManager *fm = [NSFileManager defaultManager];
  for (NSString *f in [fm contentsOfDirectoryAtPath:ArtDir() error:nil] ?: @[]) if (![keep containsObject:f]) [fm removeItemAtPath:[ArtDir() stringByAppendingPathComponent:f] error:nil];
}
@end

#pragma mark - Library

typedef void (^JFDone)(NSArray<Track *> *tracks, NSString *err);

static NSArray *SortTracks(NSArray<Track *> *a) {
  return [a sortedArrayUsingComparator:^NSComparisonResult(Track *x, Track *y) {
    NSInteger dx = MAX(1, x.disc), dy = MAX(1, y.disc);   // no disc number = disc 1
    if (dx != dy) return dx < dy ? NSOrderedAscending : NSOrderedDescending;
    if (x.number != y.number) return x.number < y.number ? NSOrderedAscending : NSOrderedDescending;
    return [x.title localizedCaseInsensitiveCompare:y.title];
  }];
}
static NSString *Fold(NSString *s) { return [s stringByFoldingWithOptions:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch locale:nil]; }
static NSString *Sig(Track *t) { return Fold([NSString stringWithFormat:@"%@|%@|%@", t.title, t.artist, t.album]); }

@implementation Library {
  NSInteger _gen; NSArray *_songs, *_albums, *_artists; NSString *_status, *_note; // _gen: only the newest reload may publish results
  NSDictionary<NSString *, Track *> *_byId;
  // What the last load produced, kept so a settings change (sort, duplicates...) re-publishes instantly instead of re-reading everything.
  NSArray<Track *> *_localTracks, *_jfTracks; NSDictionary<NSString *, NSString *> *_jfKeys; NSString *_jfOwner; // _jfKeys: each Jellyfin song's own album key
  BOOL _localLoaded, _jfLoaded, _launchChecked, _syncing;
  NSString *_syncText, *_syncError; NSTimeInterval _lastSync;
  NSMutableArray<JFDone> *_waiters; // reloads waiting for a first-ever sync (nothing saved yet)
  NSInteger _prefetchGen;           // bumped to stop the background lookups (see "Getting lyrics and covers ahead")
}
+ (instancetype)shared {
  static Library *s; static dispatch_once_t t;
  dispatch_once(&t, ^{
    s = [Library new];
    s->_songs = @[]; s->_albums = @[]; s->_artists = @[]; s->_byId = @{}; s->_waiters = [NSMutableArray array];
    s->_lastSync = [[NSUserDefaults standardUserDefaults] doubleForKey:kLastSyncKey];
    [[NSNotificationCenter defaultCenter] addObserver:s selector:@selector(settingChanged:) name:SettingsChangedNotification object:nil];
  });
  return s;
}
- (void)settingChanged:(NSNotification *)n {
  NSString *k = n.userInfo[@"key"];
  if ([@[@"source", @"dupeMode", @"albumSort"] containsObject:k]) [self reload];
  if ([@[@"prefetchLocal", @"onlineLyrics", @"onlineInfo"] containsObject:k]) [self startPrefetch];
}
- (Track *)trackForUID:(NSString *)uid {
  if (!uid) return nil;
  return _byId[uid] ?: [[Downloads shared] trackForUID:uid]; // a downloaded song still resolves (playlists) when the library list doesn't have it
}
- (BOOL)syncing { return _syncing; }
- (NSTimeInterval)lastSync { return _lastSync; }
- (NSString *)note {
  if (_syncing && _syncText) return _syncText;
  if (_note) return _note;
  if (_syncError && _jfLoaded && [Jellyfin shared].loggedIn && [Settings intFor:@"source"] != 0)
    return [NSString stringWithFormat:@"Couldn't sync with Jellyfin (%@). Showing the saved list.", _syncError];
  return nil;
}
- (void)setLoading:(NSString *)text {
  _status = text;
  if (!_songs.count) [[NSNotificationCenter defaultCenter] postNotificationName:LibraryChangedNotification object:nil]; // only while there's nothing to show yet
}
- (void)postSync { [[NSNotificationCenter defaultCenter] postNotificationName:LibrarySyncNotification object:nil]; }

#pragma mark Track numbers from the song files

// iTunes sometimes syncs songs without their track and disc numbers even though the files have them. For those songs the numbers
// are read from the file's own tags (once, in the background) and kept in Caches/track-numbers.json: uid -> [disc, number],
// [0, 0] when the file had none either.
static NSString *NumbersPath(void) {
  return [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"track-numbers.json"];
}
static NSDictionary *SavedNumbers(void) {
  NSData *d = [NSData dataWithContentsOfFile:NumbersPath()];
  id j = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
  return [j isKindOfClass:NSDictionary.class] ? j : @{};
}
// "3/12" or "3" -> 3
static NSInteger LeadingNumber(id v) { return [v isKindOfClass:NSString.class] || [v isKindOfClass:NSNumber.class] ? [v integerValue] : 0; }
// iTunes-style tags keep "track 3 of 12" as 8 bytes: 0, 0, 0, 3, 0, 12, 0, 0.
static NSInteger PairNumber(id v) {
  if ([v isKindOfClass:NSData.class] && [(NSData *)v length] >= 4) { const uint8_t *b = [(NSData *)v bytes]; return b[2] << 8 | b[3]; }
  return LeadingNumber(v);
}
static void NumbersFromFile(NSURL *url, NSInteger *disc, NSInteger *number) {
  *disc = 0; *number = 0;
  AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
  for (NSString *fmt in asset.availableMetadataFormats) {
    for (AVMetadataItem *m in [asset metadataForFormat:fmt]) {
      NSString *id_ = m.identifier; id v = m.value;
      if ([id_ isEqualToString:AVMetadataIdentifieriTunesMetadataTrackNumber]) { if (!*number) *number = PairNumber(v); }
      else if ([id_ isEqualToString:AVMetadataIdentifierID3MetadataTrackNumber]) { if (!*number) *number = LeadingNumber(m.stringValue ?: v); }
      else if ([id_ isEqualToString:AVMetadataIdentifieriTunesMetadataDiscNumber]) { if (!*disc) *disc = PairNumber(v); }
      else if ([id_ isEqualToString:AVMetadataIdentifierID3MetadataPartOfASet]) { if (!*disc) *disc = LeadingNumber(m.stringValue ?: v); }
    }
  }
}
// Reads the numbers for songs that came without any, saves them, and reloads once if any were found.
- (void)fillNumbersFor:(NSArray<Track *> *)missing {
  if (!missing.count) return;
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
    NSMutableDictionary *saved = [SavedNumbers() mutableCopy]; BOOL found = NO;
    for (Track *t in missing) {
      @autoreleasepool {
        NSInteger d, n; NumbersFromFile(t.url, &d, &n);
        saved[t.uid] = @[@(d), @(n)]; if (n) found = YES;
      }
    }
    [[NSJSONSerialization dataWithJSONObject:saved options:0 error:nil] writeToFile:NumbersPath() atomically:YES];
    if (found) dispatch_async(dispatch_get_main_queue(), ^{ [self reload]; });
  });
}

// Reads the on-device music library. done runs on main.
- (void)loadLocal:(void (^)(NSArray<Track *> *tracks, NSString *err))done {
  [MPMediaLibrary requestAuthorization:^(MPMediaLibraryAuthorizationStatus s) {
    if (s != MPMediaLibraryAuthorizationStatusAuthorized) { dispatch_async(dispatch_get_main_queue(), ^{ done(nil, @"Allow Music access in Settings."); }); return; }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
      NSMutableArray *a = [NSMutableArray array], *missing = [NSMutableArray array];
      NSDictionary *saved = SavedNumbers();
      for (MPMediaItem *m in [MPMediaQuery songsQuery].items) {
        if (!m.assetURL) continue; // cloud-only or protected items can't be played here
        Track *t = [Track new];
        t.title = m.title ?: @"Unknown"; t.artist = m.artist ?: @"Unknown Artist"; t.album = m.albumTitle ?: @"Unknown Album";
        t.albumArtist = m.albumArtist ?: t.artist; t.disc = m.discNumber; t.number = m.albumTrackNumber;
        t.duration = m.playbackDuration; t.url = m.assetURL; t.artwork = m.artwork;
        t.persistentID = m.persistentID; t.uid = [NSString stringWithFormat:@"lo:%llu", m.persistentID];
        t.added = m.dateAdded.timeIntervalSince1970;
        NSDate *rel = [m valueForProperty:MPMediaItemPropertyReleaseDate];
        if ([rel isKindOfClass:NSDate.class]) t.year = [[NSCalendar currentCalendar] component:NSCalendarUnitYear fromDate:rel];
        t.key = [NSString stringWithFormat:@"%@|%@", t.album, t.albumArtist];
        t.quality = m.assetURL.pathExtension.length ? m.assetURL.pathExtension.uppercaseString : nil; // MP3, M4A, WAV, AIFF...
        if (!t.number) {                                     // synced without numbers: use the ones read from the file
          NSArray *s = saved[t.uid];
          if ([s isKindOfClass:NSArray.class] && s.count == 2) { if (!t.disc) t.disc = [s[0] integerValue]; t.number = [s[1] integerValue]; }
          else [missing addObject:t];
        }
        [a addObject:t];
      }
      dispatch_async(dispatch_get_main_queue(), ^{ done(a, nil); [self fillNumbersFor:missing]; });
    });
  }];
}

#pragma mark Loading + syncing

- (void)reload { [self reloadForce:NO]; }
- (void)syncNow { [self reloadForce:YES]; }

// force: re-scan this device and refresh the Jellyfin list from the server. Otherwise the saved list is used, and the server is only
// asked when there is no saved list yet or (once per launch) when "Sync on launch" is on.
- (void)reloadForce:(BOOL)force {
  NSInteger gen = ++_gen, src = [Settings intFor:@"source"];
  BOOL wantLocal = src != 1, wantJF = src != 0;
  _note = nil;
  if (wantJF && ![Jellyfin shared].loggedIn) {
    if (!wantLocal) { [self applyLocal:nil jellyfin:nil combined:NO err:@"Open Settings and sign in to Jellyfin." gen:gen]; return; }
    wantJF = NO; _note = @"Jellyfin isn't signed in, so only on-device music is shown.";
  }
  BOOL combined = wantLocal && wantJF;
  __block NSArray *loc = @[], *jf = @[]; __block NSString *err = nil; __block int pending = (wantLocal ? 1 : 0) + (wantJF ? 1 : 0);
  void (^finish)(void) = ^{
    if (--pending > 0 || gen != self->_gen) return;
    [self applyLocal:loc jellyfin:jf combined:combined err:err gen:gen];
  };
  if (wantLocal) {
    if (_localLoaded && !force) { loc = _localTracks ?: @[]; finish(); }
    else [self loadLocal:^(NSArray<Track *> *t, NSString *e) {
      if (e) err = e; else { self->_localTracks = t; self->_localLoaded = YES; }
      loc = t ?: @[]; finish();
    }];
  }
  if (wantJF) {
    [self loadJellyfin:force done:^(NSArray<Track *> *t, NSString *e) {
      if (e) { err = e; if (wantLocal) self->_note = [NSString stringWithFormat:@"Jellyfin: %@", e]; }
      jf = t ?: @[]; finish();
    }];
  }
}

- (void)setJF:(NSArray<Track *> *)t {
  _jfTracks = t; _jfLoaded = YES;
  Jellyfin *jf = [Jellyfin shared]; _jfOwner = [NSString stringWithFormat:@"%@|%@", jf.server, jf.userName];
  NSMutableDictionary *k = [NSMutableDictionary dictionaryWithCapacity:t.count];
  for (Track *x in t) if (x.uid && x.key) k[x.uid] = x.key;
  _jfKeys = k;
}

- (void)loadJellyfin:(BOOL)force done:(JFDone)done {
  if (_jfLoaded) { // already in memory
    done(_jfTracks, nil);
    if (force) [self runSync:nil];
    return;
  }
  BOOL sync = force || (!_launchChecked && [Settings boolFor:@"syncOnLaunch"]);
  _launchChecked = YES;
  [[Jellyfin shared] loadCachedTracks:^(NSArray<Track *> *cached) {
    if (self->_jfLoaded) { done(self->_jfTracks, nil); if (sync) [self runSync:nil]; return; } // a sync finished while this was reading
    if (cached.count) {
      [self setJF:cached]; done(cached, nil);          // the app opens instantly from the saved list...
      if (sync) [self runSync:nil];                    // ...and refreshes from the server in the background
    } else [self runSync:done];                        // nothing saved yet: the first load has to wait for the server
  }];
}

// Downloads the whole Jellyfin list. Waiters (reloads with nothing to show yet) get the result; otherwise the library is just re-published.
- (void)runSync:(JFDone)done {
  if (done) [_waiters addObject:[done copy]];
  if (_syncing) return;
  Jellyfin *jf = [Jellyfin shared];
  if (!jf.loggedIn) {
    NSArray *w = [_waiters copy]; [_waiters removeAllObjects];
    for (JFDone b in w) b(nil, @"Not signed in to Jellyfin.");
    return;
  }
  _syncing = YES; _syncText = @"Syncing Jellyfin\u2026"; [self postSync];
  [jf fetchProgress:^BOOL(NSInteger loaded, NSInteger total) {
    NSString *n = total > loaded ? [NSString stringWithFormat:@"%@ of %@ songs", FormatCount(loaded), FormatCount(total)] : [NSString stringWithFormat:@"%@ songs", FormatCount(loaded)];
    self->_syncText = [@"Syncing Jellyfin\u2026 " stringByAppendingString:n];
    if (!self->_songs.count) [self setLoading:[@"Loading from Jellyfin\u2026\n" stringByAppendingString:n]];
    [self postSync];
    return YES;
  } done:^(NSArray<Track *> *t, NSString *e) {
    self->_syncing = NO; self->_syncText = nil;
    NSArray *w = [self->_waiters copy]; [self->_waiters removeAllObjects];
    if (!e) {
      [self setJF:t]; self->_syncError = nil; self->_lastSync = [NSDate date].timeIntervalSince1970;
      [[NSUserDefaults standardUserDefaults] setDouble:self->_lastSync forKey:kLastSyncKey];
      [jf saveCachedTracks:t];
    } else self->_syncError = e;
    [self postSync];
    for (JFDone b in w) b(e ? nil : t, e);
    if (!e && !w.count) [self reloadForce:NO]; // a background refresh finished: show the new list
    else if (e && !w.count) [[NSNotificationCenter defaultCenter] postNotificationName:LibraryChangedNotification object:nil];
  }];
}

// Forgets the saved Jellyfin list and cover art, then loads the list fresh. Downloads are kept.
- (void)clearCache {
  [[Jellyfin shared] clearCachedTracks]; [Art clearCache]; [[OnlineInfo shared] clear];
  _jfTracks = nil; _jfKeys = nil; _jfOwner = nil; _jfLoaded = NO; _syncError = nil; _lastSync = 0;
  [[NSUserDefaults standardUserDefaults] removeObjectForKey:kLastSyncKey];
  [self postSync];
  [self reloadForce:NO];
}

- (void)applyLocal:(NSArray<Track *> *)loc jellyfin:(NSArray<Track *> *)jf combined:(BOOL)combined err:(NSString *)err gen:(NSInteger)gen {
  if (gen != _gen) return;
  NSInteger sortMode = [Settings intFor:@"albumSort"], dupe = [Settings intFor:@"dupeMode"]; // dupe: 0 show both, 1 keep the on-device copy, 2 keep the Jellyfin copy
  NSDictionary<NSString *, NSString *> *jfKeys = _jfKeys;
  // Merging, grouping and sorting 20,000+ songs takes a few seconds on an old iPod, so it runs off the main thread.
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    for (Track *t in jf) { NSString *k = jfKeys[t.uid]; if (k) t.key = k; } // undo any merged key from an earlier "Both" view
    NSMutableArray *tracks = [NSMutableArray array];
    if (combined) {
      NSMutableSet *locSigs = [NSMutableSet set], *jfSigs = [NSMutableSet set];
      if (dupe == 2) for (Track *t in jf) [jfSigs addObject:Sig(t)];
      if (dupe == 1) for (Track *t in loc) [locSigs addObject:Sig(t)];
      for (Track *t in loc) { if (dupe == 2 && [jfSigs containsObject:Sig(t)]) continue; [tracks addObject:t]; } // hidden: the on-device copy of a song Jellyfin has
      for (Track *t in jf) { if (dupe == 1 && [locSigs containsObject:Sig(t)]) continue; [tracks addObject:t]; }  // hidden: the Jellyfin copy of a song this iPod has
      for (Track *t in tracks) t.key = Fold([NSString stringWithFormat:@"%@|%@", t.album, t.albumArtist]); // same album from both sources shows once
    } else { [tracks addObjectsFromArray:loc ?: @[]]; if (jf.count) [tracks addObjectsFromArray:jf]; }

    NSMutableDictionary *g = [NSMutableDictionary dictionary], *byId = [NSMutableDictionary dictionary];
    for (Track *t in tracks) {
      NSMutableArray *a = g[t.key]; if (!a) { a = [NSMutableArray array]; g[t.key] = a; } [a addObject:t];
      t.hay = Fold([NSString stringWithFormat:@"%@\n%@\n%@", t.title, t.artist, t.album]);
      if (t.uid) byId[t.uid] = t;
    }
    NSMutableArray *albums = [NSMutableArray array];
    for (NSMutableArray *a in g.allValues) {
      Track *f = a.firstObject; Album *al = [Album new];
      al.title = f.album; al.artist = f.albumArtist; al.tracks = SortTracks(a); [albums addObject:al];
    }
    [albums sortUsingComparator:^NSComparisonResult(Album *x, Album *y) {
      NSComparisonResult byArtist = [x.artist localizedCaseInsensitiveCompare:y.artist], byTitle = [x.title localizedCaseInsensitiveCompare:y.title];
      if (sortMode == 1) return byTitle != NSOrderedSame ? byTitle : byArtist;
      if (sortMode == 2) { // by the first song's artist rather than the album artist
        NSString *a = x.tracks.firstObject.artist.length ? x.tracks.firstObject.artist : x.artist, *b = y.tracks.firstObject.artist.length ? y.tracks.firstObject.artist : y.artist;
        NSComparisonResult r = [(a ?: @"") localizedCaseInsensitiveCompare:(b ?: @"")]; return r != NSOrderedSame ? r : byTitle;
      }
      return byArtist != NSOrderedSame ? byArtist : byTitle;
    }];
    NSMutableDictionary *ga = [NSMutableDictionary dictionary];
    for (Album *al in albums) { NSMutableArray *a = ga[al.artist]; if (!a) { a = [NSMutableArray array]; ga[al.artist] = a; } [a addObject:al]; }
    NSMutableArray *artists = [NSMutableArray array];
    for (NSString *n in ga) { Artist *r = [Artist new]; r.name = n; r.albums = ga[n]; [artists addObject:r]; }
    [artists sortUsingComparator:^NSComparisonResult(Artist *x, Artist *y) { return [x.name localizedCaseInsensitiveCompare:y.name]; }];
    NSArray *songs = [tracks sortedArrayUsingComparator:^NSComparisonResult(Track *x, Track *y) { return [x.title localizedCaseInsensitiveCompare:y.title]; }];
    dispatch_async(dispatch_get_main_queue(), ^{
      if (gen != self->_gen) return;
      self->_loaded = YES;
      self->_status = err ?: (tracks.count ? nil : @"No songs found.");
      if (tracks.count) self->_status = nil;
      self->_songs = songs; self->_albums = albums; self->_artists = artists; self->_byId = byId;
      [[NSNotificationCenter defaultCenter] postNotificationName:LibraryChangedNotification object:nil];
      [self startPrefetch];
    });
  });
}

#pragma mark Deleting songs

static MPMediaItem *LocalItem(uint64_t pid) {
  MPMediaQuery *q = [MPMediaQuery new];
  [q addFilterPredicate:[MPMediaPropertyPredicate predicateWithValue:@(pid) forProperty:MPMediaItemPropertyPersistentID]];
  return q.items.firstObject;
}
// Synced songs. First the way the Music app does it (MPMediaLibrary's own remove); whatever is still there afterwards is removed
// through the iPod's music library database (MusicLibrary.framework, part of iOS 12), which also takes the file away.
static NSInteger RemoveLocal(NSArray<NSNumber *> *pids) {
  NSMutableArray *items = [NSMutableArray array];
  for (NSNumber *p in pids) { MPMediaItem *m = LocalItem(p.unsignedLongLongValue); if (m) [items addObject:m]; }
  if (!items.count) return 0;
  MPMediaLibrary *ml = [MPMediaLibrary defaultMediaLibrary];
  SEL rm = NSSelectorFromString(@"removeItems:");
  if ([ml respondsToSelector:rm]) ((void (*)(id, SEL, id))objc_msgSend)(ml, rm, items);
  NSMutableArray<NSNumber *> *left = [NSMutableArray array];
  for (NSNumber *p in pids) if (LocalItem(p.unsignedLongLongValue)) [left addObject:p];
  if (left.count) {
    dlopen("/System/Library/PrivateFrameworks/MusicLibrary.framework/MusicLibrary", RTLD_LAZY);
    Class L = NSClassFromString(@"ML3MusicLibrary"), T = NSClassFromString(@"ML3Track");
    SEL shared = NSSelectorFromString(@"autoupdatingSharedLibrary"), del = NSSelectorFromString(@"deleteFromLibrary:deletionType:persistentIDs:count:");
    id lib = [L respondsToSelector:shared] ? ((id (*)(id, SEL))objc_msgSend)(L, shared) : nil;
    if (lib && [T respondsToSelector:del]) {
      int64_t *ids = calloc(left.count, sizeof(int64_t));
      for (NSUInteger i = 0; i < left.count; i++) ids[i] = (int64_t)left[i].unsignedLongLongValue;
      ((BOOL (*)(id, SEL, id, int, const int64_t *, unsigned long))objc_msgSend)(T, del, lib, 2, ids, left.count); // 2: remove the song and its file
      free(ids);
    }
  }
  NSInteger gone = 0;
  for (NSNumber *p in pids) if (!LocalItem(p.unsignedLongLongValue)) gone++;
  return gone;
}
- (void)deleteTracks:(NSArray<Track *> *)tracks done:(void (^)(NSInteger, NSInteger))done {
  NSMutableArray<NSNumber *> *pids = [NSMutableArray array]; NSInteger dl = 0, tried = 0;
  for (Track *t in tracks) {
    if (t.itemId.length) { if ([[Downloads shared] isDownloaded:t]) { [[Downloads shared] remove:t]; dl++; } } // Jellyfin: only the copy on this iPod
    else if (t.persistentID) { [pids addObject:@(t.persistentID)]; tried++; }
  }
  // Don't leave a deleted song playing.
  Track *cur = [Player shared].current;
  if (cur && !cur.itemId.length && [pids containsObject:@(cur.persistentID)]) [[Player shared] next];
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    NSInteger gone = pids.count ? RemoveLocal(pids) : 0;
    dispatch_async(dispatch_get_main_queue(), ^{
      if (gone) [self reload];
      if (done) done(gone + dl, tried - gone);
    });
  });
}

#pragma mark Getting lyrics and covers ahead

// With Settings > Library > "Auto get local lyrics & cover" on, every song on this iPod has its lyrics (and its album's missing cover
// and year) looked up in the background, one song at a time with a pause between, so they're ready when it plays. Each song is
// done once: the finished ones are listed in Caches/prefetched.txt and skipped next launch. Lookups follow the "Find ... online" switches.
static NSString *PrefetchDonePath(void) {
  return [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject stringByAppendingPathComponent:@"prefetched.txt"];
}
static void MarkPrefetched(NSString *uid) {
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
    @synchronized ([Library class]) {
      NSFileHandle *h = [NSFileHandle fileHandleForWritingAtPath:PrefetchDonePath()];
      if (!h) { [[NSFileManager defaultManager] createFileAtPath:PrefetchDonePath() contents:nil attributes:nil]; h = [NSFileHandle fileHandleForWritingAtPath:PrefetchDonePath()]; }
      [h seekToEndOfFile]; [h writeData:[[uid stringByAppendingString:@"\n"] dataUsingEncoding:NSUTF8StringEncoding]]; [h closeFile];
    }
  });
}
- (void)startPrefetch {
  NSInteger g = ++_prefetchGen;
  BOOL lyr = [Settings boolFor:@"onlineLyrics"], info = [OnlineInfo enabled];
  if (![Settings boolFor:@"prefetchLocal"] || (!lyr && !info)) return;
  NSMutableArray<Track *> *list = [NSMutableArray array];
  for (Track *t in _songs) if (!t.itemId.length && t.uid.length) [list addObject:t];
  if (!list.count) return;
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
    NSString *s = [NSString stringWithContentsOfFile:PrefetchDonePath() encoding:NSUTF8StringEncoding error:nil] ?: @"";
    NSMutableSet *done = [NSMutableSet setWithArray:[s componentsSeparatedByString:@"\n"]];
    dispatch_async(dispatch_get_main_queue(), ^{ [self prefetch:list at:0 done:done albums:[NSMutableSet set] gen:g lyrics:lyr info:info]; });
  });
}
- (void)prefetch:(NSArray<Track *> *)list at:(NSUInteger)i done:(NSMutableSet *)done albums:(NSMutableSet *)albums gen:(NSInteger)g lyrics:(BOOL)lyr info:(BOOL)info {
  while (i < list.count && [done containsObject:list[i].uid]) i++;
  if (g != _prefetchGen || i >= list.count) return;
  Track *t = list[i];
  __weak Library *ws = self;
  void (^next)(void) = ^{
    [done addObject:t.uid]; MarkPrefetched(t.uid);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
      [ws prefetch:list at:i + 1 done:done albums:albums gen:g lyrics:lyr info:info];
    });
  };
  void (^lyrics)(void) = ^{ if (lyr) [Lyrics fetchFor:t done:^(Lyrics *l) { next(); }]; else next(); };
  BOOL firstOfAlbum = info && t.key.length && ![albums containsObject:t.key];
  if (!firstOfAlbum) { lyrics(); return; }
  [albums addObject:t.key];
  void (^cover)(void) = ^{   // only when the song file has no cover of its own
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
      BOOL own = t.artwork && [t.artwork imageWithSize:CGSizeMake(8, 8)];
      dispatch_async(dispatch_get_main_queue(), ^{
        if (own || t.artURL) lyrics(); else [[OnlineInfo shared] coverFor:t px:64 done:^(UIImage *img) { lyrics(); }];
      });
    });
  };
  if (t.year <= 0) [[OnlineInfo shared] yearFor:t done:^(NSInteger y) { cover(); }]; else cover();
}

#pragma mark Jellyfin sign-in

- (void)signInFrom:(UIViewController *)vc done:(void (^)(BOOL))done {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Jellyfin" message:@"Sign in to your server" preferredStyle:UIAlertControllerStyleAlert];
  Jellyfin *jf = [Jellyfin shared];
  [a addTextFieldWithConfigurationHandler:^(UITextField *f) { f.placeholder = @"http://192.168.1.10:8096"; f.text = jf.server; f.keyboardType = UIKeyboardTypeURL; f.autocapitalizationType = UITextAutocapitalizationTypeNone; f.autocorrectionType = UITextAutocorrectionTypeNo; }];
  [a addTextFieldWithConfigurationHandler:^(UITextField *f) { f.placeholder = @"Username"; f.text = jf.userName; f.autocapitalizationType = UITextAutocapitalizationTypeNone; f.autocorrectionType = UITextAutocorrectionTypeNo; }];
  [a addTextFieldWithConfigurationHandler:^(UITextField *f) { f.placeholder = @"Password"; f.secureTextEntry = YES; }];
  __weak UIAlertController *wa = a;
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:^(UIAlertAction *x) { if (done) done(NO); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Sign In" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    [[Jellyfin shared] loginServer:wa.textFields[0].text user:wa.textFields[1].text pass:wa.textFields[2].text done:^(NSString *err) {
      if (!err) {
        // A different server or account means the list in memory belongs to someone else. (The saved file checks this itself.)
        Jellyfin *j = [Jellyfin shared];
        if (![[NSString stringWithFormat:@"%@|%@", j.server, j.userName] isEqual:self->_jfOwner]) { self->_jfLoaded = NO; self->_jfTracks = nil; self->_jfKeys = nil; self->_syncError = nil; }
        [self reload]; if (done) done(YES); return;
      }
      UIAlertController *e = [UIAlertController alertControllerWithTitle:@"Couldn't sign in" message:err preferredStyle:UIAlertControllerStyleAlert];
      [e addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
      [vc presentViewController:e animated:YES completion:nil];
      if (done) done(NO);
    }];
  }]];
  [vc presentViewController:a animated:YES completion:nil];
}
@end
