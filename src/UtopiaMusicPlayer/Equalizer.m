#import "Common.h"
#import <MediaToolbox/MediaToolbox.h>

// ---------------------------------------------------------------------------------------------------------------------
// 10-band graphic equalizer. It runs inside an MTAudioProcessingTap attached to each AVPlayerItem, so it works for local
// files and for Jellyfin streams alike. The audio thread never touches Objective-C objects: it reads the plain C globals
// below, which the Eq object keeps up to date.
// ---------------------------------------------------------------------------------------------------------------------

static float gGain[EQ_BANDS];
static float gPre;
static volatile int gOn, gVer;

static const float kFreq[EQ_BANDS] = {32, 64, 125, 250, 500, 1000, 2000, 4000, 8000, 16000};
static const float kQ = 1.41f;
#define MAXCH 8

typedef struct {
  double sr; UInt32 ch, bits; bool isFloat, interleaved, supported, wasOn;
  int ver, nActive; float preLin;
  float b0[EQ_BANDS], b1[EQ_BANDS], b2[EQ_BANDS], a1[EQ_BANDS], a2[EQ_BANDS];
  float z1[MAXCH][EQ_BANDS], z2[MAXCH][EQ_BANDS];
} EqCtx;

// RBJ "peaking EQ" biquad per band. Every band keeps its own slot and filter state, even when it's flat (it then passes
// audio through unchanged), so moving one slider never hands another band's state to a different filter, which clicked.
static void Rebuild(EqCtx *c) {
  c->ver = gVer; __sync_synchronize(); // read the version before the gains, so a change made meanwhile triggers another rebuild
  c->nActive = 0;
  float top = 0; // the biggest boost, taken back off the preamp so boosted songs don't clip
  for (int i = 0; i < EQ_BANDS; i++) {
    float g = gGain[i];
    bool live = fabsf(g) >= 0.05f && kFreq[i] < c->sr * 0.45;
    if (live && g > top) top = g;
    if (live) c->nActive = i + 1;
    if (!live) { c->b0[i] = 1; c->b1[i] = c->b2[i] = c->a1[i] = c->a2[i] = 0; continue; }
    double A = pow(10.0, g / 40.0), w = 2 * M_PI * kFreq[i] / c->sr, al = sin(w) / (2 * kQ), cw = cos(w);
    double a0 = 1 + al / A;
    c->b0[i] = (float)((1 + al * A) / a0); c->b1[i] = (float)(-2 * cw / a0); c->b2[i] = (float)((1 - al * A) / a0);
    c->a1[i] = (float)(-2 * cw / a0); c->a2[i] = (float)((1 - al / A) / a0);
  }
  c->preLin = powf(10.f, (gPre - top) / 20.f);
}

// Soft limiter: untouched below 0.9, then eases toward 1 instead of clipping flat, so a loud peak sounds rounded, not cracked.
static inline float Clip(float x) {
  float a = fabsf(x);
  if (a <= 0.9f) return x;
  float y = 0.9f + 0.1f * tanhf((a - 0.9f) * 10.f);
  return x < 0 ? -y : y;
}

static inline float Filter(EqCtx *c, UInt32 chn, float x) {
  x *= c->preLin;
  float *z1 = c->z1[chn], *z2 = c->z2[chn];
  for (int j = 0; j < c->nActive; j++) {
    float y = c->b0[j] * x + z1[j];
    z1[j] = c->b1[j] * x - c->a1[j] * y + z2[j];
    z2[j] = c->b2[j] * x - c->a2[j] * y;
    x = y;
  }
  return x;
}

static void TapInit(MTAudioProcessingTapRef tap, void *info, void **storage) { *storage = calloc(1, sizeof(EqCtx)); }
static void TapFinalize(MTAudioProcessingTapRef tap) { free(MTAudioProcessingTapGetStorage(tap)); }
static void TapPrepare(MTAudioProcessingTapRef tap, CMItemCount maxFrames, const AudioStreamBasicDescription *f) {
  EqCtx *c = (EqCtx *)MTAudioProcessingTapGetStorage(tap);
  // Prepared again with the same sound format (iOS changed only the chunk size, e.g. as the screen turned off): keep the
  // filters as they are, so the sound carries on without a click.
  if (c->supported && c->sr == (f->mSampleRate > 0 ? f->mSampleRate : 44100) && c->ch == f->mChannelsPerFrame && c->bits == f->mBitsPerChannel) return;
  c->sr = f->mSampleRate > 0 ? f->mSampleRate : 44100; c->ch = f->mChannelsPerFrame; c->bits = f->mBitsPerChannel;
  c->isFloat = (f->mFormatFlags & kAudioFormatFlagIsFloat) != 0;
  c->interleaved = (f->mFormatFlags & kAudioFormatFlagIsNonInterleaved) == 0;
  c->supported = (c->isFloat && c->bits == 32) || (!c->isFloat && (c->bits == 16 || c->bits == 32));
  c->ver = -1; c->wasOn = false;
}
static void TapUnprepare(MTAudioProcessingTapRef tap) {}

static void TapProcess(MTAudioProcessingTapRef tap, CMItemCount n, MTAudioProcessingTapFlags flags, AudioBufferList *abl,
                       CMItemCount *nOut, MTAudioProcessingTapFlags *flagsOut) {
  if (MTAudioProcessingTapGetSourceAudio(tap, n, abl, flagsOut, NULL, nOut) != noErr) return;
  EqCtx *c = (EqCtx *)MTAudioProcessingTapGetStorage(tap);
  if (!c || !c->supported) return;
  if (!gOn) { c->wasOn = false; return; }
  if (!c->wasOn) { memset(c->z1, 0, sizeof c->z1); memset(c->z2, 0, sizeof c->z2); c->wasOn = true; c->ver = -1; }
  if (c->ver != gVer) Rebuild(c);
  if (c->nActive == 0 && c->preLin == 1.f) return;
  CMItemCount frames = *nOut;
  for (UInt32 b = 0; b < abl->mNumberBuffers; b++) {
    AudioBuffer *buf = &abl->mBuffers[b];
    UInt32 stride = buf->mNumberChannels ? buf->mNumberChannels : 1;
    for (UInt32 k = 0; k < stride; k++) {
      UInt32 chn = (c->interleaved ? 0 : b) + k; if (chn >= MAXCH) break;
      if (c->isFloat) {
        float *p = (float *)buf->mData + k;
        for (CMItemCount i = 0; i < frames; i++) p[i * stride] = Clip(Filter(c, chn, p[i * stride]));
      } else if (c->bits == 16) {
        SInt16 *p = (SInt16 *)buf->mData + k;
        for (CMItemCount i = 0; i < frames; i++) p[i * stride] = (SInt16)lrintf(Clip(Filter(c, chn, p[i * stride] / 32768.f)) * 32767.f);
      } else {
        SInt32 *p = (SInt32 *)buf->mData + k;
        for (CMItemCount i = 0; i < frames; i++) p[i * stride] = (SInt32)lrintf(Clip(Filter(c, chn, p[i * stride] / 2147483648.f)) * 2147483520.f);
      }
    }
  }
}

#pragma mark - Eq object

static NSString *const kEqOn = @"eqOn", *const kEqPre = @"eqPre", *const kEqPreset = @"eqPreset", *const kEqGains = @"eqGains";

@implementation Eq {
  float _g[EQ_BANDS];
}
+ (instancetype)shared {
  static Eq *s; static dispatch_once_t t;
  dispatch_once(&t, ^{ s = [Eq new]; [s load]; });
  return s;
}
static NSArray<NSString *> *BuiltInNames(void) {
  return @[@"Flat", @"Bass Boost", @"Bass Reducer", @"Treble Boost", @"Vocal", @"Rock", @"Pop", @"Jazz", @"Classical", @"Electronic", @"Hip-Hop", @"Acoustic", @"Loudness", @"Metal"];
}
// Your own presets: [{name, gains (10 numbers), pre}], kept in the app's settings.
static NSString *const kEqMine = @"eqMyPresets";
static NSArray<NSDictionary *> *MyPresets(void) {
  NSArray *a = [[NSUserDefaults standardUserDefaults] arrayForKey:kEqMine]; NSMutableArray *ok = [NSMutableArray array];
  for (id p in a) if ([p isKindOfClass:NSDictionary.class] && [p[@"name"] isKindOfClass:NSString.class] && [p[@"gains"] isKindOfClass:NSArray.class] && [p[@"gains"] count] == EQ_BANDS) [ok addObject:p];
  return ok;
}
+ (NSInteger)builtInCount { return (NSInteger)BuiltInNames().count; }
+ (NSArray<NSString *> *)presetNames {
  NSMutableArray *n = [BuiltInNames() mutableCopy];
  for (NSDictionary *p in MyPresets()) [n addObject:p[@"name"]];
  return n;
}
static const float kPresets[14][EQ_BANDS] = {
  { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
  { 6, 5, 4, 2, 1, 0, 0, 0, 0, 0},
  {-6,-5,-4,-2,-1, 0, 0, 0, 0, 0},
  { 0, 0, 0, 0, 0, 1, 2, 4, 5, 6},
  {-2,-3,-3, 1, 3, 3, 3, 1, 0,-1},
  { 5, 4, 3, 1,-1,-1, 1, 3, 4, 5},
  {-1, 2, 4, 4, 2, 0,-1,-1,-1,-1},
  { 3, 2, 1, 2,-2,-2, 0, 1, 2, 3},
  { 4, 3, 3, 2,-1,-1, 0, 2, 3, 4},
  { 5, 4, 1, 0,-2, 2, 1, 1, 4, 5},
  { 5, 4, 1, 3,-1,-1, 1,-1, 2, 3},
  { 4, 4, 3, 1, 2, 2, 3, 3, 3, 2},
  { 5, 3, 0, 0,-1, 0, 0,-1, 3, 5},
  { 5, 4, 2, 0,-2,-2, 1, 3, 4, 3},   // Metal: tight low end, scooped low mids, guitar bite at 2-4k, cymbal air
};
+ (float)frequency:(int)b { return kFreq[b]; }
- (void)load {
  NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
  _enabled = [d boolForKey:kEqOn]; _preamp = [d floatForKey:kEqPre];
  _preset = [d objectForKey:kEqPreset] ? [d integerForKey:kEqPreset] : 0;
  NSArray *a = [d arrayForKey:kEqGains];
  for (int i = 0; i < EQ_BANDS; i++) _g[i] = (a.count == EQ_BANDS) ? [a[i] floatValue] : 0;
  [self push];
}
- (void)push { // copy to the globals the audio thread reads, and ask it to rebuild
  for (int i = 0; i < EQ_BANDS; i++) gGain[i] = _g[i];
  gPre = _preamp; gOn = _enabled ? 1 : 0;
  __sync_synchronize(); gVer++; _version = gVer; // publish the new values before the version the audio thread checks
}
- (void)save {
  NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
  NSMutableArray *a = [NSMutableArray array]; for (int i = 0; i < EQ_BANDS; i++) [a addObject:@(_g[i])];
  [d setBool:_enabled forKey:kEqOn]; [d setFloat:_preamp forKey:kEqPre]; [d setInteger:_preset forKey:kEqPreset]; [d setObject:a forKey:kEqGains];
}
- (void)changed { [self push]; [self save]; }
- (void)setEnabled:(BOOL)e {
  BOOL was = _enabled; _enabled = e; [self changed];
  if (was != e) [[Player shared] equalizerToggled];   // put the EQ on (or take it off) the songs already loaded
}
- (void)setPreamp:(float)p { _preamp = MAX(-12, MIN(12, p)); [self changed]; }
- (float)gain:(int)b { return _g[b]; }
- (void)setGain:(float)db band:(int)b { _g[b] = MAX(-12, MIN(12, db)); _preset = -1; [self changed]; }
- (void)applyPreset:(NSInteger)i {
  NSInteger nb = [Eq builtInCount];
  if (i >= nb) {
    NSArray *mine = MyPresets(); if (i - nb >= (NSInteger)mine.count) return;
    NSDictionary *p = mine[i - nb];
    for (int b = 0; b < EQ_BANDS; b++) _g[b] = MAX(-12, MIN(12, [p[@"gains"][b] floatValue]));
    _preamp = MAX(-12, MIN(12, [p[@"pre"] floatValue]));
    _preset = i; [self changed]; return;
  }
  if (i < 0 || i >= 14) return;
  for (int b = 0; b < EQ_BANDS; b++) _g[b] = kPresets[i][b];
  _preset = i; [self changed];
}
- (void)savePresetNamed:(NSString *)name {
  name = [name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  if (!name.length) return;
  NSMutableArray *g = [NSMutableArray array]; for (int b = 0; b < EQ_BANDS; b++) [g addObject:@(_g[b])];
  NSDictionary *p = @{@"name": name, @"gains": g, @"pre": @(_preamp)};
  NSMutableArray *mine = [MyPresets() mutableCopy]; NSInteger at = -1;
  for (NSUInteger k = 0; k < mine.count; k++) if ([mine[k][@"name"] caseInsensitiveCompare:name] == NSOrderedSame) { at = (NSInteger)k; break; }
  if (at >= 0) mine[at] = p; else { [mine addObject:p]; at = (NSInteger)mine.count - 1; }
  [[NSUserDefaults standardUserDefaults] setObject:mine forKey:kEqMine];
  _preset = [Eq builtInCount] + at; [self changed];
}
- (void)deletePreset:(NSInteger)i {
  NSInteger nb = [Eq builtInCount], k = i - nb;
  NSMutableArray *mine = [MyPresets() mutableCopy]; if (k < 0 || k >= (NSInteger)mine.count) return;
  [mine removeObjectAtIndex:k]; [[NSUserDefaults standardUserDefaults] setObject:mine forKey:kEqMine];
  if (_preset == i) _preset = -1; else if (_preset > i) _preset--;   // the sound stays as it is; it just isn't a saved preset any more
  [self changed];
}
- (void)snapshotGains:(float *)gains preamp:(float *)preamp enabled:(BOOL *)enabled {
  for (int i = 0; i < EQ_BANDS; i++) gains[i] = _g[i];
  *preamp = _preamp; *enabled = _enabled;
}

// Only while the EQ is on. With the EQ in the sound path, iOS's audio service has to ask this app for every chunk of sound, and on
// some iPods it gave up as soon as the screen locked, which stopped the music. With the EQ off nothing is attached, so iOS plays the song by itself.
+ (void)attachToItem:(AVPlayerItem *)item asset:(AVURLAsset *)asset {
  if (![Eq shared].enabled) return; // also loads the saved settings before the first song plays
  [asset loadValuesAsynchronouslyForKeys:@[@"tracks"] completionHandler:^{
    if ([asset statusOfValueForKey:@"tracks" error:nil] != AVKeyValueStatusLoaded) return;
    AVAssetTrack *tr = [asset tracksWithMediaType:AVMediaTypeAudio].firstObject;
    if (!tr) return; // the stream didn't expose a track; the song just plays without EQ
    MTAudioProcessingTapCallbacks cb; memset(&cb, 0, sizeof cb); // filled in at run time (a const initializer trips a harmless linker alignment warning)
    cb.version = kMTAudioProcessingTapCallbacksVersion_0; cb.init = TapInit; cb.finalize = TapFinalize;
    cb.prepare = TapPrepare; cb.unprepare = TapUnprepare; cb.process = TapProcess;
    MTAudioProcessingTapRef tap = NULL;
    if (MTAudioProcessingTapCreate(kCFAllocatorDefault, &cb, kMTAudioProcessingTapCreationFlag_PostEffects, &tap) != noErr || !tap) return;
    AVMutableAudioMixInputParameters *ip = [AVMutableAudioMixInputParameters audioMixInputParametersWithTrack:tr];
    ip.audioTapProcessor = tap; CFRelease(tap);
    AVMutableAudioMix *mix = [AVMutableAudioMix audioMix]; mix.inputParameters = @[ip];
    dispatch_async(dispatch_get_main_queue(), ^{ item.audioMix = mix; });
  }];
}
@end
