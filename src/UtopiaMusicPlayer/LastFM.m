#import "Common.h"
#import <CommonCrypto/CommonDigest.h>

// ---------------------------------------------------------------------------------------------------------------------
// Last.fm: shows what's playing on your profile and scrobbles what you listen to.
// Last.fm's rule: a song counts once it's longer than 30 seconds and you've heard half of it or 4 minutes, whichever comes
// first (Stats measures that, then calls -scrobble:). Scrobbles wait in a queue on disk, so listening offline is sent later,
// in batches of up to 50.
// The API key and secret come from the build (LASTFM_KEY / LASTFM_SECRET, see the Makefile). Without them Last.fm is hidden.
// Your password is only sent once, to Last.fm, to get a session key; only the session key is kept.
// ---------------------------------------------------------------------------------------------------------------------

#ifndef LASTFM_KEY
#define LASTFM_KEY ""
#endif
#ifndef LASTFM_SECRET
#define LASTFM_SECRET ""
#endif

NSString *const LastFMChangedNotification = @"LastFMChanged";
static NSString *const kAPI = @"https://ws.audioscrobbler.com/2.0/";

static NSString *MD5(NSString *s) {
  const char *c = s.UTF8String; unsigned char d[CC_MD5_DIGEST_LENGTH];
  CC_MD5(c, (CC_LONG)strlen(c), d);
  NSMutableString *o = [NSMutableString string]; for (int i = 0; i < CC_MD5_DIGEST_LENGTH; i++) [o appendFormat:@"%02x", d[i]];
  return o;
}
static NSString *Enc(NSString *s) {
  static NSCharacterSet *ok;
  if (!ok) ok = [NSCharacterSet characterSetWithCharactersInString:@"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~"];
  return [s stringByAddingPercentEncodingWithAllowedCharacters:ok] ?: @"";
}
static NSString *QueuePath(void) {
  NSString *dir = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return [dir stringByAppendingPathComponent:@"lastfm-queue.json"];
}

@implementation LastFM {
  NSString *_sk, *_user; NSMutableArray<NSDictionary *> *_queue; BOOL _sending;
}
+ (instancetype)shared {
  static LastFM *s; static dispatch_once_t t;
  dispatch_once(&t, ^{
    s = [LastFM new];
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    s->_sk = [d stringForKey:@"lfm_sk"]; s->_user = [d stringForKey:@"lfm_user"];
    NSData *q = [NSData dataWithContentsOfFile:QueuePath()];
    NSArray *a = q ? [NSJSONSerialization JSONObjectWithData:q options:0 error:nil] : nil;
    s->_queue = [a isKindOfClass:NSArray.class] ? [a mutableCopy] : [NSMutableArray array];
    [[NSNotificationCenter defaultCenter] addObserver:s selector:@selector(send) name:UIApplicationDidBecomeActiveNotification object:nil];
  });
  return s;
}
- (BOOL)available { return strlen(LASTFM_KEY) > 0 && strlen(LASTFM_SECRET) > 0; }
- (BOOL)signedIn { return self.available && _sk.length > 0; }
- (NSString *)userName { return _user; }
- (NSUInteger)pending { return _queue.count; }
- (void)changed { [[NSNotificationCenter defaultCenter] postNotificationName:LastFMChangedNotification object:nil]; }
- (void)saveQueue {
  NSData *d = [NSJSONSerialization dataWithJSONObject:_queue options:0 error:nil];
  if (d) [d writeToFile:QueuePath() atomically:YES];
}

// One signed API call. done runs on main with the reply, or an error message and Last.fm's error code (0 = no connection).
- (void)call:(NSString *)method params:(NSDictionary<NSString *, NSString *> *)params session:(BOOL)withSession
        done:(void (^)(NSDictionary *json, NSString *err, NSInteger code))done {
  NSMutableDictionary<NSString *, NSString *> *p = [params mutableCopy];
  p[@"method"] = method; p[@"api_key"] = @LASTFM_KEY;
  if (withSession) p[@"sk"] = _sk ?: @"";
  NSMutableString *sig = [NSMutableString string];
  for (NSString *k in [p.allKeys sortedArrayUsingSelector:@selector(compare:)]) [sig appendFormat:@"%@%@", k, p[k]];
  [sig appendString:@LASTFM_SECRET];
  p[@"api_sig"] = MD5(sig); p[@"format"] = @"json";   // format isn't part of the signature
  NSMutableArray *pairs = [NSMutableArray array];
  for (NSString *k in p) [pairs addObject:[NSString stringWithFormat:@"%@=%@", Enc(k), Enc(p[k])]];
  NSMutableURLRequest *r = [NSMutableURLRequest requestWithURL:[NSURL URLWithString:kAPI]];
  r.HTTPMethod = @"POST"; r.timeoutInterval = 20;
  [r setValue:@"application/x-www-form-urlencoded" forHTTPHeaderField:@"Content-Type"];
  r.HTTPBody = [[pairs componentsJoinedByString:@"&"] dataUsingEncoding:NSUTF8StringEncoding];
  [[[NSURLSession sharedSession] dataTaskWithRequest:r completionHandler:^(NSData *data, NSURLResponse *resp, NSError *e) {
    NSDictionary *j = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (![j isKindOfClass:NSDictionary.class]) j = nil;
    NSInteger code = [j[@"error"] integerValue];
    NSString *err = e ? @"No connection to Last.fm" : (code ? ([j[@"message"] description] ?: @"Last.fm error") : (j ? nil : @"Last.fm didn't answer"));
    dispatch_async(dispatch_get_main_queue(), ^{ done(err ? nil : j, err, code); });
  }] resume];
}

- (void)signInUser:(NSString *)u password:(NSString *)pw done:(void (^)(NSString *err))done {
  if (!self.available) { done(@"This build of Utopia has no Last.fm key"); return; }
  [self call:@"auth.getMobileSession" params:@{@"username": u ?: @"", @"password": pw ?: @""} session:NO done:^(NSDictionary *j, NSString *err, NSInteger code) {
    NSDictionary *s = [j[@"session"] isKindOfClass:NSDictionary.class] ? j[@"session"] : nil;
    NSString *key = [s[@"key"] description];
    if (!key.length) { done(code == 4 ? @"Wrong username or password" : (err ?: @"Couldn't sign in")); return; }
    self->_sk = key; self->_user = [s[@"name"] description] ?: u;
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    [d setObject:self->_sk forKey:@"lfm_sk"]; [d setObject:self->_user forKey:@"lfm_user"];
    [self changed]; [self send]; done(nil);
  }];
}
- (void)signOut {
  _sk = nil; [_queue removeAllObjects]; [self saveQueue];
  [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"lfm_sk"];   // the username stays, to fill in next time
  [self changed];
}

static NSDictionary *Info(Track *t) {
  NSMutableDictionary *d = [NSMutableDictionary dictionary];
  d[@"artist"] = t.artist ?: @""; d[@"track"] = t.title ?: @"";
  if (t.album.length) d[@"album"] = t.album;
  if (t.albumArtist.length && ![t.albumArtist isEqualToString:t.artist]) d[@"albumArtist"] = t.albumArtist;
  if (t.duration > 0) d[@"duration"] = [NSString stringWithFormat:@"%d", (int)(t.duration + .5)];
  return d;
}
- (void)nowPlaying:(Track *)t {
  if (!self.signedIn || !t.title.length || !t.artist.length) return;
  [self call:@"track.updateNowPlaying" params:Info(t) session:YES done:^(NSDictionary *j, NSString *err, NSInteger code) {
    if (code == 9) [self sessionExpired];
  }];
}
- (void)scrobble:(Track *)t startedAt:(NSTimeInterval)when {
  if (!self.signedIn || !t.title.length || !t.artist.length) return;
  NSMutableDictionary *d = [Info(t) mutableCopy]; d[@"timestamp"] = [NSString stringWithFormat:@"%lld", (long long)when];
  [_queue addObject:d];
  while (_queue.count > 3000) [_queue removeObjectAtIndex:0];   // weeks offline: keep the newest
  [self saveQueue]; [self changed]; [self send];
}
- (void)sessionExpired { _sk = nil; [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"lfm_sk"]; [self changed]; }
- (void)send {
  if (_sending || !self.signedIn || !_queue.count) return;
  _sending = YES;
  NSUInteger n = MIN(50, _queue.count);
  NSArray *batch = [_queue subarrayWithRange:NSMakeRange(0, n)];
  NSMutableDictionary *p = [NSMutableDictionary dictionary];
  [batch enumerateObjectsUsingBlock:^(NSDictionary *s, NSUInteger i, BOOL *stop) {
    for (NSString *k in s) p[[NSString stringWithFormat:@"%@[%lu]", k, (unsigned long)i]] = s[k];
  }];
  [self call:@"track.scrobble" params:p session:YES done:^(NSDictionary *j, NSString *err, NSInteger code) {
    self->_sending = NO;
    if (code == 9) { [self sessionExpired]; return; }                     // signed out on the website: sign in again, the queue waits
    BOOL retry = err && (code == 0 || code == 8 || code == 10 || code == 11 || code == 13 || code == 16 || code == 26 || code == 29);
    if (retry) return;                                                    // offline or Last.fm is busy: try again later
    // Sent (or refused for good, such as a song Last.fm won't take): either way it leaves the queue.
    [self->_queue removeObjectsInRange:NSMakeRange(0, MIN(n, self->_queue.count))];
    [self saveQueue]; [self changed];
    if (self->_queue.count) [self send];
  }];
}
@end
