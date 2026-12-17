#import "Common.h"
#import <dlfcn.h>

// Keeping the app awake while music plays. With the EQ on, iOS's audio service asks this app for every chunk of sound; on some
// iPods iOS still froze the app when the screen locked, so the music stopped until the screen came back on. While a song is
// meant to be playing, the app holds a "keep running" claim with iOS's process manager (BackBoardServices, part of iOS 12) and
// lets go of it on pause. Looked up by name: if it isn't there, nothing happens.
@interface NSObject (UtopiaBKS)
- (instancetype)initWithPID:(int)pid flags:(unsigned)flags reason:(unsigned)reason name:(NSString *)name withHandler:(void (^)(BOOL acquired))handler;
- (void)invalidate;
@end
static id gKeepAwake;
static void KeepAwake(BOOL on) {
  if (!on) { [gKeepAwake invalidate]; gKeepAwake = nil; return; }
  if (gKeepAwake) return;
  static Class cls; static dispatch_once_t t;
  dispatch_once(&t, ^{
    dlopen("/System/Library/PrivateFrameworks/BackBoardServices.framework/BackBoardServices", RTLD_LAZY);
    cls = NSClassFromString(@"BKSProcessAssertion");
  });
  if (!cls) return;
  // flags: don't suspend (1) + don't slow the CPU down (2). Reason: run without a time limit (10004); if iOS refuses that, "playing audio" (1).
  __block id a = [[cls alloc] initWithPID:getpid() flags:3 reason:10004 name:@"Utopia playback" withHandler:^(BOOL ok) {
    if (ok) return;
    dispatch_async(dispatch_get_main_queue(), ^{
      if (gKeepAwake != a) return;
      [a invalidate];
      gKeepAwake = [[cls alloc] initWithPID:getpid() flags:3 reason:1 name:@"Utopia playback" withHandler:nil];
    });
  }];
  gKeepAwake = a;
}
NSString *const PlayerChangedNotification = @"PlayerChanged";

// Playback.
// _q is the play order. With Shuffle on it is already shuffled (the playing song first), and _orig keeps the order the songs came in
// so turning Shuffle off can put it back. Up Next is simply everything in _q after _i.
// Gapless: the next song is loaded into the AVQueuePlayer behind the current one, so it starts the instant the current one ends.
// Crossfade: a few seconds before the end, the next song starts in a second player and the two volumes are swapped over.
@implementation Player {
  AVQueuePlayer *_p, *_old;                 // _p is what you hear; _old is the song fading out during a crossfade
  NSMutableArray<Track *> *_q, *_orig; NSInteger _i;
  AVPlayerItem *_curItem, *_nextItem; NSInteger _nextIdx;
  Track *_artFor; UIImage *_img;
  NSTimer *_tick, *_fadeTimer; NSInteger _tickCount;
  NSTimeInterval _fadeStart, _fadeLen; BOOL _fading;
  BOOL _restored, _quietStart, _wantPlay; double _resumeAt; // resume: the queue from last time is loaded paused, at the spot it stopped
}
+ (instancetype)shared {
  static Player *s; static dispatch_once_t t;
  dispatch_once(&t, ^{ s = [Player new]; [s setup]; });
  return s;
}
static NSTimeInterval Now(void) { return [NSDate date].timeIntervalSince1970; }
static NSString *QueuePath(void) {
  NSString *dir = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return [dir stringByAppendingPathComponent:@"queue.json"];
}

- (void)setup {
  _q = [NSMutableArray array]; _orig = [NSMutableArray array]; _nextIdx = -1;
  NSInteger pct = [Settings intFor:@"speedPct"]; _speed = (pct >= 50 && pct <= 200) ? pct / 100.0f : 1.0f;
  _p = [self makePlayer];
  // AVAudioSession is looked up by name at run time: the iOS 16 SDK says it lives in AVFAudio, a framework iOS 12 doesn't have,
  // so a direct reference would make the app fail to launch. On iOS 12 the class is inside AVFoundation and this finds it.
  id sess = [(id)NSClassFromString(@"AVAudioSession") sharedInstance];
  [sess setCategory:@"AVAudioSessionCategoryPlayback" error:nil];
  // When the screen turns off, iOS switches audio to bigger chunks to save power, and rebuilding the sound path (with the EQ in it)
  // left a short gap. Asking for the big chunks from the start means nothing changes when the screen goes off. (A music player
  // doesn't need the quick response small chunks give.)
  if ([sess respondsToSelector:@selector(setPreferredIOBufferDuration:error:)]) [sess setPreferredIOBufferDuration:.093 error:nil];
  [sess setActive:YES error:nil];
  NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
  [nc addObserver:self selector:@selector(ended:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
  [nc addObserver:self selector:@selector(failed:) name:AVPlayerItemFailedToPlayToEndTimeNotification object:nil];
  [nc addObserver:self selector:@selector(settingChanged:) name:SettingsChangedNotification object:nil];
  [nc addObserver:self selector:@selector(libraryChanged) name:LibraryChangedNotification object:nil];
  [nc addObserver:self selector:@selector(routeChanged:) name:@"AVAudioSessionRouteChangeNotification" object:nil];
  [nc addObserver:self selector:@selector(interrupted:) name:@"AVAudioSessionInterruptionNotification" object:nil];
  // Four times a second: listening stats (every fourth tick), the sleep timer and the crossfade start. Runs in the background too (audio mode).
  _tick = [NSTimer timerWithTimeInterval:.25 target:self selector:@selector(tick) userInfo:nil repeats:YES];
  [[NSRunLoop mainRunLoop] addTimer:_tick forMode:NSRunLoopCommonModes];
  MPRemoteCommandCenter *c = [MPRemoteCommandCenter sharedCommandCenter];
  [c.playCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *e) { [self resume]; return MPRemoteCommandHandlerStatusSuccess; }];
  [c.pauseCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *e) { [self pause]; return MPRemoteCommandHandlerStatusSuccess; }];
  [c.togglePlayPauseCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *e) { [self toggle]; return MPRemoteCommandHandlerStatusSuccess; }];
  [c.nextTrackCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *e) { [self next]; return MPRemoteCommandHandlerStatusSuccess; }];
  [c.previousTrackCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *e) { [self previous]; return MPRemoteCommandHandlerStatusSuccess; }];
  [c.changePlaybackPositionCommand addTargetWithHandler:^MPRemoteCommandHandlerStatus(MPRemoteCommandEvent *e) { [self seek:((MPChangePlaybackPositionCommandEvent *)e).positionTime]; return MPRemoteCommandHandlerStatusSuccess; }];
}

#pragma mark - Speakers and interruptions

// The sound moved: to AirPlay, Bluetooth, headphones or back. Headphones pulled out pause, like every music app; for anything
// else (picking an AirPlay speaker) playback carries on, so the switch can't leave it stopped and silent.
- (void)routeChanged:(NSNotification *)n {
  NSUInteger reason = [n.userInfo[@"AVAudioSessionRouteChangeReasonKey"] unsignedIntegerValue];
  dispatch_async(dispatch_get_main_queue(), ^{
    if (reason == 2) { if (self->_p.rate > 0) [self pause]; return; }   // 2 = old device unavailable
    if (reason == 1 || reason == 4) {                                       // 1 new device, 4 override (a picked speaker)
      id sess = [(id)NSClassFromString(@"AVAudioSession") sharedInstance]; [sess setActive:YES error:nil];
      if (self->_wantPlay && self->_p.currentItem && self->_p.rate == 0) { self->_p.rate = self->_speed; }
    }
  });
}
// A call or alarm took the sound; when it is over and iOS says to resume, carry on.
- (void)interrupted:(NSNotification *)n {
  NSUInteger type = [n.userInfo[@"AVAudioSessionInterruptionTypeKey"] unsignedIntegerValue];      // 1 began, 0 ended
  NSUInteger opts = [n.userInfo[@"AVAudioSessionInterruptionOptionKey"] unsignedIntegerValue];    // 1 should resume
  if (type != 0 || !(opts & 1)) return;
  dispatch_async(dispatch_get_main_queue(), ^{
    id sess = [(id)NSClassFromString(@"AVAudioSession") sharedInstance]; [sess setActive:YES error:nil];
    if (self->_wantPlay && self->_p.currentItem) self->_p.rate = self->_speed;
  });
}

#pragma mark - Players and items

- (AVQueuePlayer *)makePlayer {
  AVQueuePlayer *p = [AVQueuePlayer new];
  p.actionAtItemEnd = AVPlayerActionAtItemEndAdvance;
  // AirPlay: the iPod plays the song itself and sends the sound to the speaker, like any other app's audio. Otherwise AVPlayer
  // tries to hand the song's address to the speaker, which can't open songs stored on the iPod (or use the EQ), so it went silent.
  p.allowsExternalPlayback = NO;
  [p addObserver:self forKeyPath:@"rate" options:0 context:nil];
  [p addObserver:self forKeyPath:@"currentItem" options:0 context:nil];
  return p;
}
- (void)retire:(AVQueuePlayer *)p {
  if (!p) return;
  [p pause]; [p removeAllItems];
  [p removeObserver:self forKeyPath:@"rate"]; [p removeObserver:self forKeyPath:@"currentItem"];
}

// Where the audio comes from: the saved copy when the song is downloaded (works offline), otherwise a Jellyfin stream built from the
// current Streaming quality setting, otherwise the on-device file.
- (AVPlayerItem *)itemFor:(Track *)t local:(BOOL *)isLocal {
  NSURL *url = t.url; BOOL local = NO;
  if (t.itemId.length) {
    NSURL *saved = [[Downloads shared] localURLFor:t];
    if (saved) {
      url = saved; local = YES;
      Track *d = [[Downloads shared] trackForUID:t.uid];
      if (d.quality.length) { t.quality = d.quality; t.qualityFinal = NO; } // badge shows what was saved (e.g. "MP3 320 kbps"), not the server's original
    } else url = [[Jellyfin shared] streamURLFor:t] ?: t.url;
  }
  if (isLocal) *isLocal = local;
  if (!url) return nil;
  // Precise timing: without it, seeking in a variable-bitrate MP3 guesses where in the file a time is, lands in the wrong
  // place, and the clock no longer matches what you hear.
  AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:@{AVURLAssetPreferPreciseDurationAndTimingKey: @YES}];
  AVPlayerItem *item = [AVPlayerItem playerItemWithAsset:asset];
  item.audioTimePitchAlgorithm = @"Spectral"; // AVAudioTimePitchAlgorithmSpectral: other speeds keep the singer's pitch
  [Eq attachToItem:item asset:asset];         // equalizer (when on), local or Jellyfin
  return item;
}

- (NSInteger)indexAfter:(NSInteger)i {
  if (i + 1 < (NSInteger)_q.count) return i + 1;
  return (self.repeat && _q.count) ? 0 : -1;
}

// Loads the next song behind the current one (gapless). Called whenever the queue, the current song or the settings change.
- (void)prepareNext {
  if (_nextItem) { if ([_p.items containsObject:_nextItem]) [_p removeItem:_nextItem]; _nextItem = nil; }
  _nextIdx = -1;
  if (_fading || self.sleepAfterSong || !_p.currentItem || [Settings intFor:@"crossfade"] > 0 || ![Settings boolFor:@"gapless"]) return;
  NSInteger n = [self indexAfter:_i]; if (n < 0) return;
  AVPlayerItem *it = [self itemFor:_q[n] local:NULL];
  if (!it || ![_p canInsertItem:it afterItem:_p.currentItem]) return;
  [_p insertItem:it afterItem:_p.currentItem];
  _nextItem = it; _nextIdx = n;
}

#pragma mark - State

- (Track *)current { return (_i >= 0 && _i < (NSInteger)_q.count) ? _q[_i] : nil; }
- (BOOL)playing { return _p.rate > 0; }
- (double)time { if (_resumeAt > 0) return _resumeAt; double t = CMTimeGetSeconds(_p.currentTime); return isnan(t) ? 0 : t; }
// The library's length wins: Jellyfin streams (and saved copies) are converted on the fly into MP3 with no length in the file,
// so what iOS reports for them is a guess from the first few seconds and is often wrong. The player's figure is only used
// when the library doesn't know the length.
- (double)duration {
  double known = self.current.duration;
  if (known > 0) return known;
  double d = CMTimeGetSeconds(_p.currentItem.duration);
  return (isnan(d) || isinf(d) || d <= 0) ? 0 : d;
}
- (NSArray<Track *> *)upNext {
  NSInteger from = _i + 1;
  return from < (NSInteger)_q.count ? [_q subarrayWithRange:NSMakeRange(from, _q.count - from)] : @[];
}

#pragma mark - Starting songs

- (void)load:(NSInteger)i { [self load:i play:YES]; }
- (void)load:(NSInteger)i play:(BOOL)play {
  if (i < 0 || i >= (NSInteger)_q.count) return;
  [self endFade];
  _i = i; _nextItem = nil; _nextIdx = -1; _resumeAt = 0;
  AVPlayerItem *item = [self itemFor:_q[i] local:NULL];
  [_p removeAllItems];
  if (item) [_p insertItem:item afterItem:nil];
  _curItem = item; _p.volume = 1;
  if (play) [self go]; else [_p pause];
  [self began];
  [self prepareNext];
  [self saveState];
}
// A song just became the current one (by tap, skip, gapless hand-over or crossfade).
- (void)began {
  Track *t = self.current; if (!t) return;
  if (!_quietStart) [[Stats shared] trackStarted:t]; // a restored song isn't "played" until you press play
  [self publish];
  // Jellyfin tracks start with just the container ("M4A"); fetch the real codec so Now Playing can say FLAC 24/96, ALAC, etc.
  if (t.itemId.length && !t.qualityFinal && ![[Downloads shared] localURLFor:t])
    [[Jellyfin shared] describe:t done:^{ if (self.current == t) [self publish]; }];
}
- (void)go {
  _quietStart = NO; _wantPlay = YES;
  if (_resumeAt > 0) { // first play after a relaunch: jump to where it stopped, then play
    double at = _resumeAt; _resumeAt = 0;
    [_p seekToTime:CMTimeMakeWithSeconds(at, 600) toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero completionHandler:^(BOOL done) {
      dispatch_async(dispatch_get_main_queue(), ^{ self->_p.rate = self->_speed; [self updateInfo]; });
    }];
    return;
  }
  _p.rate = _speed;
}

- (NSMutableArray<Track *> *)shuffled:(NSArray<Track *> *)a first:(Track *)first {
  NSMutableArray *m = [a mutableCopy];
  NSUInteger fi = first ? [m indexOfObjectIdenticalTo:first] : NSNotFound;
  if (fi != NSNotFound) [m removeObjectAtIndex:fi];
  for (NSUInteger k = m.count; k > 1; k--) [m exchangeObjectAtIndex:k - 1 withObjectAtIndex:arc4random_uniform((uint32_t)k)];
  if (first) [m insertObject:first atIndex:0];
  return m;
}
- (void)playQueue:(NSArray<Track *> *)q index:(NSInteger)i {
  if (!q.count) return;
  i = MAX(0, MIN((NSInteger)q.count - 1, i));
  _orig = [q mutableCopy];
  if (_shuffle) { _q = [self shuffled:q first:q[i]]; [self load:0]; }
  else { _q = [q mutableCopy]; [self load:i]; }
}
- (void)shuffleQueue:(NSArray<Track *> *)q {
  if (!q.count) return;
  _shuffle = YES;
  [self playQueue:q index:(NSInteger)arc4random_uniform((uint32_t)q.count)];
}
- (void)setShuffle:(BOOL)on {
  if (on == _shuffle) return;
  _shuffle = on;
  Track *cur = self.current; if (!cur) return;
  if (on) { _orig = [_q mutableCopy]; _q = [self shuffled:_q first:cur]; _i = 0; }
  else {
    NSUInteger k = [_orig indexOfObjectIdenticalTo:cur];
    if (k == NSNotFound) { [_orig insertObject:cur atIndex:0]; k = 0; }
    _q = [_orig mutableCopy]; _i = (NSInteger)k;
  }
  [self queueChanged];
}

#pragma mark - Transport

- (void)toggle { if (_p.rate > 0) [self pause]; else [self resume]; }
- (void)pause { _wantPlay = NO; [self endFade]; [_p pause]; [self savePosition]; KeepAwake(NO); }
- (void)resume {
  if (!self.current) return;
  if (!_p.currentItem) { [self load:_i]; return; } // the queue had finished: start the song again
  [self go];
}
- (void)next {
  if (!_q.count) return;
  NSInteger n = [self indexAfter:_i];
  if (n >= 0) [self load:n]; else [self pause];
}
- (void)previous { if (_i == 0 || self.time > 3) [self seek:0]; else [self load:_i - 1]; }
- (void)seek:(double)t {
  _resumeAt = 0; [self endFade];
  [_p seekToTime:CMTimeMakeWithSeconds(t, 600) toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero];   // exactly there, not the nearest guess
  [self updateInfo];
}
- (void)setSpeed:(float)s {
  _speed = MAX(.5f, MIN(2.f, s));
  if (_p.rate > 0) _p.rate = _speed;
  [Settings setInt:lroundf(_speed * 100) for:@"speedPct"];
  [self publish];
}

#pragma mark - Queue editing

- (void)queueChanged { [self prepareNext]; [self publish]; [self saveState]; }
- (void)playNext:(NSArray<Track *> *)tracks {
  if (!tracks.count) return;
  if (!self.current) { [self playQueue:tracks index:0]; return; }
  [_q insertObjects:tracks atIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(_i + 1, tracks.count)]];
  if (_shuffle) {
    NSUInteger k = [_orig indexOfObjectIdenticalTo:self.current], at = k == NSNotFound ? _orig.count : k + 1;
    [_orig insertObjects:tracks atIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(at, tracks.count)]];
  }
  [self queueChanged];
}
- (void)playLater:(NSArray<Track *> *)tracks {
  if (!tracks.count) return;
  if (!self.current) { [self playQueue:tracks index:0]; return; }
  [_q addObjectsFromArray:tracks];
  if (_shuffle) [_orig addObjectsFromArray:tracks];
  [self queueChanged];
}
- (void)removeUpNextAt:(NSInteger)i {
  NSInteger k = _i + 1 + i; if (i < 0 || k >= (NSInteger)_q.count) return;
  Track *t = _q[k]; [_q removeObjectAtIndex:k];
  if (_shuffle) { NSUInteger o = [_orig indexOfObjectIdenticalTo:t]; if (o != NSNotFound) [_orig removeObjectAtIndex:o]; }
  [self queueChanged];
}
- (void)moveUpNextFrom:(NSInteger)from to:(NSInteger)to {
  NSInteger a = _i + 1 + from, b = _i + 1 + to, n = (NSInteger)_q.count;
  if (from < 0 || to < 0 || a >= n || b >= n || a == b) return;
  Track *t = _q[a]; [_q removeObjectAtIndex:a]; [_q insertObject:t atIndex:b];
  [self queueChanged];
}
- (void)jumpToUpNext:(NSInteger)i { [self load:_i + 1 + i]; }
- (void)clearUpNext {
  NSInteger from = _i + 1;
  if (from < (NSInteger)_q.count) [_q removeObjectsInRange:NSMakeRange(from, _q.count - from)];
  _orig = [_q mutableCopy];
  [self queueChanged];
}

#pragma mark - Song ends, gapless hand-over

- (void)ended:(NSNotification *)n {
  AVPlayerItem *it = n.object;
  dispatch_async(dispatch_get_main_queue(), ^{
    if (it != self->_curItem) return;   // a crossfaded-out or replaced song
    if (self->_nextItem) return;         // gapless: the queue player has already moved on by itself
    if (self.sleepAfterSong) {           // sleep timer "end of song": stop, ready on the next song
      self->_sleepAfterSong = NO;
      NSInteger nx = [self indexAfter:self->_i];
      if (nx >= 0) [self load:nx play:NO]; else [self publish];
      return;
    }
    [self songOver];
  });
}
// The song is over: the next one, or stop at the end of the queue.
- (void)songOver {
  NSInteger nx = [self indexAfter:_i];
  if (nx >= 0) [self load:nx]; else { [_p pause]; [_p removeAllItems]; _curItem = nil; [self publish]; } // end of the queue
}
- (void)equalizerToggled {
  for (AVPlayerItem *it in @[_curItem ?: (id)NSNull.null, _nextItem ?: (id)NSNull.null]) {
    if (![it isKindOfClass:AVPlayerItem.class]) continue;
    if ([Eq shared].enabled) { if (!it.audioMix && [it.asset isKindOfClass:AVURLAsset.class]) [Eq attachToItem:it asset:(AVURLAsset *)it.asset]; }
    else it.audioMix = nil;
  }
}
- (void)failed:(NSNotification *)n {
  AVPlayerItem *it = n.object;
  dispatch_async(dispatch_get_main_queue(), ^{ if (it == self->_curItem) [self next]; });
}
- (void)itemChanged {
  AVPlayerItem *cur = _p.currentItem;
  if (_nextItem && cur == _nextItem) { // the preloaded song just started with no gap
    _i = _nextIdx; _curItem = cur; _nextItem = nil; _nextIdx = -1;
    [self began];
    [self prepareNext];
    [self saveState];
  }
}
- (void)observeValueForKeyPath:(NSString *)k ofObject:(id)o change:(NSDictionary *)c context:(void *)x {
  dispatch_async(dispatch_get_main_queue(), ^{
    if ([k isEqualToString:@"currentItem"]) { if (o == self->_p) [self itemChanged]; }
    else [self publish];
  });
}
- (void)settingChanged:(NSNotification *)n {
  NSString *k = n.userInfo[@"key"];
  if ([k isEqual:@"crossfade"] || [k isEqual:@"gapless"]) [self prepareNext];
}

#pragma mark - Crossfade, sleep timer, stats

- (void)tick {
  _tickCount++;
  KeepAwake(_wantPlay && _p.currentItem != nil);
  if (_tickCount % 4 == 0 && !_quietStart) [[Stats shared] tickTrack:self.current playing:self.playing];
  if (_tickCount % 40 == 0 && self.playing) [self savePosition]; // every 10 s
  if (self.sleepAt > 0 && Now() >= self.sleepAt) { _sleepAt = 0; [self pause]; [self publish]; }
  // A stream converted on the fly has no real length, so after a seek its clock can drift from the song. The library knows
  // the song's real length: once the clock runs past it, the song is over.
  if (!_fading && self.playing && self.current.duration > 0 && self.time > self.current.duration + 1.5) {
    if (self.sleepAfterSong) { _sleepAfterSong = NO; NSInteger nx = [self indexAfter:_i]; if (nx >= 0) [self load:nx play:NO]; else [self pause]; [self publish]; }
    else [self songOver];
  }
  NSInteger cf = [Settings intFor:@"crossfade"];
  if (cf > 0 && !_fading && self.playing && !self.sleepAfterSong) {
    double d = self.duration, left = (d - self.time) / MAX(.5f, _speed);
    if (d > cf * 2 + 1 && left <= cf && left > .3) [self startCrossfade:cf];
  }
}
- (void)startCrossfade:(NSInteger)secs {
  NSInteger n = [self indexAfter:_i]; if (n < 0) return;
  AVPlayerItem *item = [self itemFor:_q[n] local:NULL]; if (!item) return;
  [self endFade];
  _fading = YES;
  _old = _p;                       // keeps playing while its volume goes down
  _p = [self makePlayer];
  _i = n; _nextItem = nil; _nextIdx = -1;
  [_p insertItem:item afterItem:nil]; _curItem = item;
  _p.volume = 0; [self go]; [self saveState];
  _fadeStart = Now(); _fadeLen = secs;
  _fadeTimer = [NSTimer timerWithTimeInterval:.05 target:self selector:@selector(fadeStep) userInfo:nil repeats:YES];
  [[NSRunLoop mainRunLoop] addTimer:_fadeTimer forMode:NSRunLoopCommonModes];
  [self began];
}
- (void)fadeStep {
  double k = (Now() - _fadeStart) / MAX(.1, _fadeLen);
  if (k >= 1) { [self endFade]; return; }
  _p.volume = (float)sin(k * M_PI_2); _old.volume = (float)cos(k * M_PI_2); // equal-power: no dip in loudness halfway
}
- (void)endFade {
  if (!_fading && !_old) return;
  [_fadeTimer invalidate]; _fadeTimer = nil;
  [self retire:_old]; _old = nil;
  _p.volume = 1; _fading = NO;
}
- (void)sleepIn:(NSTimeInterval)secs {
  _sleepAt = secs > 0 ? Now() + secs : 0;
  if (secs > 0 && _sleepAfterSong) { _sleepAfterSong = NO; [self prepareNext]; }
  [self publish];
}
- (void)setSleepAfterSong:(BOOL)on {
  _sleepAfterSong = on;
  if (on) _sleepAt = 0;
  [self prepareNext]; // no gapless hand-over when we're about to stop
  [self publish];
}

#pragma mark - Resume after relaunch

// The queue goes to a file (it can be the whole library); the position goes to the defaults, which is cheap to write often.
- (void)savePosition {
  if (self.current) [[NSUserDefaults standardUserDefaults] setDouble:self.time forKey:@"resumeTime"];
}
- (void)saveState {
  if (!_restored && !self.current) return; // nothing loaded yet: don't wipe last time's queue before it is restored
  _restored = YES;
  [self savePosition];
  NSString *path = QueuePath();
  if (!self.current) { [[NSFileManager defaultManager] removeItemAtPath:path error:nil]; return; }
  NSMutableArray *q = [NSMutableArray arrayWithCapacity:_q.count], *o = [NSMutableArray array];
  for (Track *t in _q) [q addObject:t.uid ?: @""];
  if (_shuffle) for (Track *t in _orig) [o addObject:t.uid ?: @""];
  NSDictionary *d = @{@"q": q, @"o": o, @"i": @(_i), @"shuffle": @(_shuffle), @"repeat": @(self.repeat)};
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
    NSData *data = [NSJSONSerialization dataWithJSONObject:d options:0 error:nil];
    if (data) [data writeToFile:path atomically:YES];
  });
}
- (void)libraryChanged {
  if (_restored) return;
  if (self.current) { _restored = YES; return; }
  Library *lib = [Library shared]; if (!lib.songs.count) return; // wait for the library to load
  _restored = YES;
  NSData *data = [NSData dataWithContentsOfFile:QueuePath()]; if (!data) return;
  NSDictionary *s = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
  if (![s isKindOfClass:NSDictionary.class] || ![s[@"q"] isKindOfClass:NSArray.class]) return;
  NSArray *uq = s[@"q"], *uo = [s[@"o"] isKindOfClass:NSArray.class] ? s[@"o"] : @[];
  NSInteger si = [s[@"i"] integerValue], ni = -1;
  NSMutableArray<Track *> *q = [NSMutableArray array], *o = [NSMutableArray array];
  for (NSUInteger k = 0; k < uq.count; k++) {
    id u = uq[k]; Track *t = [u isKindOfClass:NSString.class] ? [lib trackForUID:u] : nil; if (!t) continue;
    if ((NSInteger)k == si) ni = (NSInteger)q.count;
    [q addObject:t];
  }
  if (ni < 0) return; // the song that was playing is gone from the library
  for (id u in uo) { Track *t = [u isKindOfClass:NSString.class] ? [lib trackForUID:u] : nil; if (t) [o addObject:t]; }
  _shuffle = [s[@"shuffle"] boolValue]; self.repeat = [s[@"repeat"] boolValue];
  _q = q; _orig = (_shuffle && o.count) ? o : [q mutableCopy];
  double at = [[NSUserDefaults standardUserDefaults] doubleForKey:@"resumeTime"];
  _quietStart = YES;
  [self load:ni play:NO];
  _resumeAt = at > 1 ? at : 0;
  [self savePosition]; // load: wrote 0 while _resumeAt was still unset
  [self publish];
}

#pragma mark - Favorites (the heart on Now Playing)

- (NSArray<NSString *> *)favoriteUIDs { return [[NSUserDefaults standardUserDefaults] arrayForKey:@"favorites"] ?: @[]; }
- (BOOL)isFavorite:(Track *)t { return t.uid.length && [[self favoriteUIDs] containsObject:t.uid]; }
- (void)toggleFavorite:(Track *)t {
  if (!t.uid.length) return;
  NSMutableArray *a = [[self favoriteUIDs] mutableCopy];
  if ([a containsObject:t.uid]) [a removeObject:t.uid]; else [a insertObject:t.uid atIndex:0]; // newest first
  [[NSUserDefaults standardUserDefaults] setObject:a forKey:@"favorites"];
  [self publish];
}

#pragma mark - Now Playing info (lock screen)

- (void)publish {
  Track *t = self.current;
  if (t != _artFor) {
    _artFor = t; _img = nil;
    if (t) [Art image:t size:300 done:^(UIImage *i) { if (i && self.current == t) { self->_img = i; [self updateInfo]; } }];
  }
  [self updateInfo];
  [[NSNotificationCenter defaultCenter] postNotificationName:PlayerChangedNotification object:nil];
}
- (void)updateInfo {
  Track *t = self.current;
  if (!t) { [MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo = nil; return; }
  NSMutableDictionary *d = [@{
    MPMediaItemPropertyTitle: t.title ?: @"", MPMediaItemPropertyArtist: t.artist ?: @"", MPMediaItemPropertyAlbumTitle: t.album ?: @"",
    MPMediaItemPropertyPlaybackDuration: @(self.duration), MPNowPlayingInfoPropertyElapsedPlaybackTime: @(self.time),
    MPNowPlayingInfoPropertyPlaybackRate: @(_p.rate)} mutableCopy];
  UIImage *img = _img;
  if (img) d[MPMediaItemPropertyArtwork] = [[MPMediaItemArtwork alloc] initWithBoundsSize:img.size requestHandler:^UIImage *(CGSize s) { return img; }];
  [MPNowPlayingInfoCenter defaultCenter].nowPlayingInfo = d;
}
@end
