#import "Common.h"

NSString *const DownloadsChangedNotification = @"DownloadsChanged";
NSString *const DownloadProgressNotification = @"DownloadProgress";

NSString *FormatBytes(unsigned long long b) {
  return [NSByteCountFormatter stringFromByteCount:(long long)b countStyle:NSByteCountFormatterCountStyleFile];
}

// Index 0 is Original (no conversion); the rest are MP3-class bitrates the Jellyfin server converts down to.
NSInteger QualityKbps(NSInteger index) {
  static const NSInteger k[4] = {0, 320, 256, 128};
  return (index >= 0 && index < 4) ? k[index] : 0;
}
NSArray<NSString *> *QualityNames(void) { return @[@"Original", @"320 kbps", @"256 kbps", @"128 kbps"]; }

#pragma mark - Paths

static NSString *SupportBase(void) {
  NSString *dir = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return dir;
}
static NSString *FilesDir(void) { // the downloaded audio files
  static NSString *d; static dispatch_once_t t;
  dispatch_once(&t, ^{
    d = [[SupportBase() stringByAppendingPathComponent:@"Downloads"] copy];
    [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  });
  return d;
}
static NSString *ManifestPath(void) { return [SupportBase() stringByAppendingPathComponent:@"downloads.json"]; }

static void DropUID(NSMutableArray<Track *> *a, NSString *uid) {
  for (NSInteger i = (NSInteger)a.count - 1; i >= 0; i--) if ([a[i].uid isEqual:uid]) [a removeObjectAtIndex:i];
}

#pragma mark - Downloads

@interface Downloads () <NSURLSessionDownloadDelegate>
@end

@implementation Downloads {
  NSURLSession *_session;
  NSMutableArray<Track *> *_done, *_pending, *_failed;      // _done: newest first. _pending: in the order they were queued.
  NSMutableDictionary<NSString *, Track *> *_doneByUid, *_byUid; // _byUid: pending + failed tracks
  NSMutableDictionary<NSString *, NSDictionary *> *_meta;   // uid -> manifest entry of a finished download
  NSMutableDictionary<NSString *, NSURLSessionDownloadTask *> *_active;
  NSMutableDictionary<NSString *, NSNumber *> *_got, *_total, *_wantKbps; // _wantKbps: quality a queued song was asked for (also marks "queued")
  NSMutableDictionary<NSString *, NSString *> *_errors;
  NSTimeInterval _lastTick;
  UIBackgroundTaskIdentifier _bg;
}

+ (instancetype)shared {
  static Downloads *s; static dispatch_once_t t;
  dispatch_once(&t, ^{ s = [Downloads new]; [s setup]; });
  return s;
}

- (void)setup {
  _done = [NSMutableArray array]; _pending = [NSMutableArray array]; _failed = [NSMutableArray array];
  _doneByUid = [NSMutableDictionary dictionary]; _byUid = [NSMutableDictionary dictionary]; _meta = [NSMutableDictionary dictionary];
  _active = [NSMutableDictionary dictionary]; _got = [NSMutableDictionary dictionary]; _total = [NSMutableDictionary dictionary];
  _wantKbps = [NSMutableDictionary dictionary]; _errors = [NSMutableDictionary dictionary];
  _bg = UIBackgroundTaskInvalid;
  NSURLSessionConfiguration *c = [NSURLSessionConfiguration defaultSessionConfiguration];
  c.timeoutIntervalForRequest = 60; c.HTTPMaximumConnectionsPerHost = 2;
  _session = [NSURLSession sessionWithConfiguration:c delegate:self delegateQueue:[NSOperationQueue mainQueue]];
  [self loadManifest];
}

#pragma mark Manifest

- (Track *)trackFromMeta:(NSDictionary *)m {
  Track *t = [Track new];
  t.uid = m[@"uid"]; t.itemId = m[@"itemId"]; t.title = m[@"title"] ?: @"Unknown"; t.artist = m[@"artist"] ?: @"Unknown Artist";
  t.album = m[@"album"] ?: @"Unknown Album"; t.albumArtist = m[@"albumArtist"] ?: t.artist;
  t.key = m[@"key"] ?: [NSString stringWithFormat:@"%@|%@", t.album, t.albumArtist];
  NSString *art = m[@"artId"]; t.artId = art.length ? art : nil;
  t.disc = [m[@"disc"] integerValue]; t.number = [m[@"number"] integerValue]; t.duration = [m[@"dur"] doubleValue];
  t.quality = m[@"quality"]; t.qualityFinal = NO;
  t.url = [NSURL fileURLWithPath:[FilesDir() stringByAppendingPathComponent:m[@"file"]]];
  t.artURL = [[Jellyfin shared] artURLForId:t.artId]; // nil when signed out; the saved cover on disk is used then
  return t;
}

- (void)loadManifest {
  NSData *d = [NSData dataWithContentsOfFile:ManifestPath()];
  NSArray *a = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
  if (![a isKindOfClass:NSArray.class]) return;
  NSFileManager *fm = [NSFileManager defaultManager]; BOOL dropped = NO;
  for (NSDictionary *m in a) {
    if (![m isKindOfClass:NSDictionary.class] || ![m[@"uid"] isKindOfClass:NSString.class] || ![m[@"file"] isKindOfClass:NSString.class]) continue;
    if (![fm fileExistsAtPath:[FilesDir() stringByAppendingPathComponent:m[@"file"]]]) { dropped = YES; continue; } // file went missing
    Track *t = [self trackFromMeta:m];
    _meta[t.uid] = m; _doneByUid[t.uid] = t; [_done addObject:t];
  }
  if (dropped) [self saveManifest];
}

- (void)saveManifest {
  NSMutableArray *a = [NSMutableArray arrayWithCapacity:_done.count];
  for (Track *t in _done) if (_meta[t.uid]) [a addObject:_meta[t.uid]];
  [[NSJSONSerialization dataWithJSONObject:a options:0 error:nil] writeToFile:ManifestPath() atomically:YES];
}

#pragma mark Queries

- (NSArray<Track *> *)tracks { return [_done copy]; }
- (NSArray<Track *> *)pending { return [_pending copy]; }
- (NSArray<Track *> *)failed { return [_failed copy]; }
- (unsigned long long)totalBytes {
  unsigned long long n = 0; for (NSDictionary *m in _meta.allValues) n += [m[@"bytes"] unsignedLongLongValue]; return n;
}
- (BOOL)isDownloaded:(Track *)t { return t.uid && _meta[t.uid] != nil; }
- (NSURL *)localURLFor:(Track *)t {
  NSDictionary *m = t.uid ? _meta[t.uid] : nil; if (!m) return nil;
  NSString *p = [FilesDir() stringByAppendingPathComponent:m[@"file"]];
  return [[NSFileManager defaultManager] fileExistsAtPath:p] ? [NSURL fileURLWithPath:p] : nil;
}
- (Track *)trackForUID:(NSString *)uid { return uid ? _doneByUid[uid] : nil; }
- (double)progressFor:(Track *)t {
  if (!t.uid || !_active[t.uid]) return -1;
  double tot = [_total[t.uid] doubleValue]; if (tot <= 0) return -1;
  return MIN(.99, [_got[t.uid] doubleValue] / tot);
}
- (unsigned long long)bytesFor:(Track *)t { return t.uid ? [_got[t.uid] unsignedLongLongValue] : 0; }
- (NSString *)failureFor:(Track *)t { return t.uid ? _errors[t.uid] : nil; }

#pragma mark Queue

- (void)changed {
  [self updateBackground];
  [[NSNotificationCenter defaultCenter] postNotificationName:DownloadsChangedNotification object:nil];
}

// Keeps the app alive for a little while if you leave it mid-download (music playing keeps it alive indefinitely).
- (void)updateBackground {
  UIApplication *app = UIApplication.sharedApplication;
  if (_pending.count && _bg == UIBackgroundTaskInvalid) {
    _bg = [app beginBackgroundTaskWithExpirationHandler:^{ [app endBackgroundTask:self->_bg]; self->_bg = UIBackgroundTaskInvalid; }];
  } else if (!_pending.count && _bg != UIBackgroundTaskInvalid) {
    [app endBackgroundTask:_bg]; _bg = UIBackgroundTaskInvalid;
  }
}

- (void)forget:(Track *)t { // drops every trace of a queued / failed song
  NSString *uid = t.uid; if (!uid) return;
  DropUID(_pending, uid); DropUID(_failed, uid);
  [_active removeObjectForKey:uid]; [_got removeObjectForKey:uid]; [_total removeObjectForKey:uid];
  [_wantKbps removeObjectForKey:uid]; [_errors removeObjectForKey:uid]; [_byUid removeObjectForKey:uid];
}

- (NSInteger)download:(NSArray<Track *> *)tracks {
  if (![Jellyfin shared].loggedIn) return 0;
  NSInteger kbps = QualityKbps([Settings intFor:@"downloadQuality"]), n = 0;
  for (Track *t in tracks) {
    if (!t.itemId.length || !t.uid || _meta[t.uid] || _wantKbps[t.uid]) continue; // not a Jellyfin song, already saved, or already queued
    if (_errors[t.uid]) [self forget:t];                                         // asking again after a failure = retry
    _wantKbps[t.uid] = @(kbps); _byUid[t.uid] = t; [_pending addObject:t]; n++;
  }
  if (n) { [self pump]; [self changed]; }
  return n;
}

- (void)pump {
  while (_active.count < 2) {
    Track *next = nil;
    for (Track *t in _pending) if (!_active[t.uid]) { next = t; break; }
    if (!next) break;
    [self start:next];
  }
}

- (void)start:(Track *)t {
  NSInteger kbps = [_wantKbps[t.uid] integerValue];
  NSURL *u = [[Jellyfin shared] streamURLForItem:t.itemId kbps:kbps];
  if (!u) { [self fail:t message:@"Not signed in to Jellyfin"]; return; }
  NSURLSessionDownloadTask *task = [_session downloadTaskWithURL:u];
  task.taskDescription = t.uid;
  _active[t.uid] = task; _got[t.uid] = @0; [_total removeObjectForKey:t.uid];
  [task resume];
}

- (void)fail:(Track *)t message:(NSString *)msg {
  NSString *uid = t.uid;
  DropUID(_pending, uid);
  [_active removeObjectForKey:uid]; [_got removeObjectForKey:uid]; [_total removeObjectForKey:uid]; [_wantKbps removeObjectForKey:uid];
  _errors[uid] = msg.length ? msg : @"Download failed"; _byUid[uid] = t;
  if (![_failed containsObject:t]) [_failed addObject:t];
  [self changed];
}

- (void)cancel:(Track *)t {
  NSString *uid = t.uid; if (!uid) return;
  NSURLSessionDownloadTask *k = _active[uid];
  [self forget:t]; [k cancel];
  [self changed]; [self pump];
}
- (void)retry:(Track *)t {
  if (!t.uid || !_errors[t.uid]) return;
  [self download:@[t]];
}
- (void)remove:(Track *)t {
  NSDictionary *m = t.uid ? _meta[t.uid] : nil; if (!m) return;
  [[NSFileManager defaultManager] removeItemAtPath:[FilesDir() stringByAppendingPathComponent:m[@"file"]] error:nil];
  [_meta removeObjectForKey:t.uid]; [_doneByUid removeObjectForKey:t.uid]; DropUID(_done, t.uid); [Lyrics removeOffline:t];
  [self saveManifest]; [self changed];
}
- (void)removeAll {
  for (NSURLSessionDownloadTask *k in _active.allValues) [k cancel];
  [_active removeAllObjects]; [_pending removeAllObjects]; [_failed removeAllObjects]; [_byUid removeAllObjects];
  [_got removeAllObjects]; [_total removeAllObjects]; [_wantKbps removeAllObjects]; [_errors removeAllObjects];
  NSFileManager *fm = [NSFileManager defaultManager];
  for (NSString *f in [fm contentsOfDirectoryAtPath:FilesDir() error:nil] ?: @[]) [fm removeItemAtPath:[FilesDir() stringByAppendingPathComponent:f] error:nil];
  [_meta removeAllObjects]; [_doneByUid removeAllObjects]; [_done removeAllObjects]; [Lyrics removeAllOffline];
  [self saveManifest]; [self changed];
}

#pragma mark Finishing a file

// The file's extension matters: AVPlayer decides how to decode a local file from it.
- (NSString *)extensionFor:(NSHTTPURLResponse *)r track:(Track *)t {
  NSDictionary *map = @{@"audio/mpeg": @"mp3", @"audio/mp3": @"mp3", @"audio/flac": @"flac", @"audio/x-flac": @"flac",
                        @"audio/mp4": @"m4a", @"audio/x-m4a": @"m4a", @"audio/m4a": @"m4a", @"audio/aac": @"aac", @"audio/x-aac": @"aac",
                        @"audio/wav": @"wav", @"audio/x-wav": @"wav", @"audio/wave": @"wav", @"audio/aiff": @"aiff", @"audio/x-aiff": @"aiff", @"audio/x-caf": @"caf"};
  NSString *e = map[(r.MIMEType ?: @"").lowercaseString];
  if (e) return e;
  NSArray *known = @[@"mp3", @"flac", @"m4a", @"aac", @"wav", @"aiff", @"aif", @"caf", @"mp4", @"m4b"];
  NSString *fn = r.suggestedFilename.pathExtension.lowercaseString;
  if ([known containsObject:fn]) return fn;
  NSString *tok = [t.quality.lowercaseString componentsSeparatedByString:@" "].firstObject;
  if ([tok isEqual:@"alac"]) return @"m4a";
  if ([known containsObject:tok]) return tok;
  return @"mp3";
}

- (void)URLSession:(NSURLSession *)s downloadTask:(NSURLSessionDownloadTask *)task didWriteData:(int64_t)w totalBytesWritten:(int64_t)tw totalBytesExpectedToWrite:(int64_t)te {
  NSString *uid = task.taskDescription; Track *t = uid ? _byUid[uid] : nil;
  if (!t || !_active[uid]) return;
  _got[uid] = @(tw);
  if (te > 0) _total[uid] = @(te);
  else { // converted streams have no length: estimate from the song's duration and the bitrate asked for
    NSInteger kbps = [_wantKbps[uid] integerValue]; if (kbps <= 0) kbps = 320;
    if (t.duration > 0) _total[uid] = @(MAX((double)tw, t.duration * kbps * 125));
  }
  NSTimeInterval now = [NSDate timeIntervalSinceReferenceDate];
  if (now - _lastTick >= .5) { _lastTick = now; [[NSNotificationCenter defaultCenter] postNotificationName:DownloadProgressNotification object:nil]; }
}

- (void)URLSession:(NSURLSession *)s downloadTask:(NSURLSessionDownloadTask *)task didFinishDownloadingToURL:(NSURL *)loc {
  NSString *uid = task.taskDescription; Track *t = uid ? _byUid[uid] : nil;
  if (!t || !_active[uid]) return; // cancelled
  NSHTTPURLResponse *r = [task.response isKindOfClass:NSHTTPURLResponse.class] ? (NSHTTPURLResponse *)task.response : nil;
  if (r && r.statusCode / 100 != 2) { [self fail:t message:[NSString stringWithFormat:@"Server error (%ld)", (long)r.statusCode]]; [self pump]; return; }
  NSInteger kbps = [_wantKbps[uid] integerValue];
  NSString *ext = [self extensionFor:r track:t];
  NSString *name = [NSString stringWithFormat:@"%@_%ld.%@", t.itemId, (long)kbps, ext];
  NSString *dest = [FilesDir() stringByAppendingPathComponent:name];
  NSFileManager *fm = [NSFileManager defaultManager];
  [fm removeItemAtPath:dest error:nil];
  NSError *err = nil;
  if (![fm moveItemAtURL:loc toURL:[NSURL fileURLWithPath:dest] error:&err]) { [self fail:t message:err.localizedDescription ?: @"Couldn't save the file"]; [self pump]; return; }
  unsigned long long bytes = [[fm attributesOfItemAtPath:dest error:nil] fileSize];
  if (bytes < 1024) { [fm removeItemAtPath:dest error:nil]; [self fail:t message:@"The server sent an empty file"]; [self pump]; return; }

  // What the saved file is: the original (its own format), or an MP3 the server made.
  NSString *src = [t.quality.lowercaseString componentsSeparatedByString:@" "].firstObject ?: @"";
  NSString *quality = t.quality.length ? t.quality : ext.uppercaseString;
  if ([ext isEqual:@"mp3"] && src.length && ![src isEqual:@"mp3"]) quality = [NSString stringWithFormat:@"MP3 %ld kbps", (long)(kbps ?: 320)];

  NSDictionary *m = @{@"uid": uid, @"itemId": t.itemId, @"title": t.title ?: @"", @"artist": t.artist ?: @"", @"album": t.album ?: @"",
                      @"albumArtist": t.albumArtist ?: @"", @"key": t.key ?: @"", @"artId": t.artId ?: @"", @"disc": @(t.disc), @"number": @(t.number),
                      @"dur": @(t.duration), @"quality": quality, @"file": name, @"bytes": @(bytes), @"date": @([NSDate date].timeIntervalSince1970)};
  Track *d = [self trackFromMeta:m];
  _meta[uid] = m; _doneByUid[uid] = d; DropUID(_done, uid); [_done insertObject:d atIndex:0];
  [self forget:t];
  [self saveManifest];
  [Lyrics downloadFor:d]; // fetch its lyrics now and keep them with the file
  // Keep the cover on disk so the song still has artwork offline.
  [Art image:d size:300 done:^(UIImage *i) {}]; [Art image:d size:100 done:^(UIImage *i) {}];
  [self changed]; [self pump];
}

- (void)URLSession:(NSURLSession *)s task:(NSURLSessionTask *)task didCompleteWithError:(NSError *)error {
  NSString *uid = task.taskDescription; Track *t = uid ? _byUid[uid] : nil;
  if (!t || !_active[uid] || !error) return; // finished fine (handled above) or cancelled by us
  [self fail:t message:error.localizedDescription]; [self pump];
}
@end
