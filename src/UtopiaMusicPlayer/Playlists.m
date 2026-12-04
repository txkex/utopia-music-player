#import "Common.h"

NSString *const PlaylistsChangedNotification = @"PlaylistsChanged";

@implementation Playlist @end

static NSString *SupportDir(void) {
  NSString *dir = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return dir;
}
static NSString *StorePath(void) { return [SupportDir() stringByAppendingPathComponent:@"playlists.json"]; }

// Each playlist's own cover photo is a small JPEG named after the playlist's id.
static NSString *PhotoDir(void) {
  NSString *d = [SupportDir() stringByAppendingPathComponent:@"PlaylistPhotos"];
  [[NSFileManager defaultManager] createDirectoryAtPath:d withIntermediateDirectories:YES attributes:nil error:nil];
  return d;
}
static NSString *PhotoPath(Playlist *p) { return [PhotoDir() stringByAppendingPathComponent:[p.pid stringByAppendingString:@".jpg"]]; }

@implementation Playlists {
  NSMutableArray<Playlist *> *_all;
  NSCache *_photos;
}
+ (instancetype)shared {
  static Playlists *s; static dispatch_once_t t;
  dispatch_once(&t, ^{ s = [Playlists new]; [s load]; });
  return s;
}
- (NSArray<Playlist *> *)all { return [_all copy]; }

- (void)load {
  _all = [NSMutableArray array]; _photos = [NSCache new];
  NSData *d = [NSData dataWithContentsOfFile:StorePath()];
  NSArray *a = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
  if (![a isKindOfClass:NSArray.class]) return;
  for (NSDictionary *j in a) {
    if (![j isKindOfClass:NSDictionary.class]) continue;
    Playlist *p = [Playlist new]; p.pid = j[@"pid"] ?: [NSUUID UUID].UUIDString; p.name = j[@"name"] ?: @"Playlist";
    p.items = [NSMutableArray array];
    for (NSDictionary *i in ([j[@"items"] isKindOfClass:NSArray.class] ? j[@"items"] : @[])) if ([i isKindOfClass:NSDictionary.class] && i[@"uid"]) [p.items addObject:i];
    [_all addObject:p];
  }
}
- (void)changed {
  NSMutableArray *a = [NSMutableArray array];
  for (Playlist *p in _all) [a addObject:@{@"pid": p.pid, @"name": p.name, @"items": p.items}];
  [[NSJSONSerialization dataWithJSONObject:a options:0 error:nil] writeToFile:StorePath() atomically:YES];
  [[NSNotificationCenter defaultCenter] postNotificationName:PlaylistsChangedNotification object:nil];
}

- (Playlist *)create:(NSString *)name {
  Playlist *p = [Playlist new]; p.pid = [NSUUID UUID].UUIDString; p.items = [NSMutableArray array];
  NSString *n = [name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  p.name = n.length ? n : @"New Playlist";
  [_all addObject:p]; [self changed]; return p;
}

// Import: makes a playlist from dictionaries with uid, title, artist, album, dur. A song is only added once.
- (Playlist *)create:(NSString *)name items:(NSArray<NSDictionary *> *)items {
  Playlist *p = [Playlist new]; p.pid = [NSUUID UUID].UUIDString; p.items = [NSMutableArray array];
  NSString *n = [name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  p.name = n.length ? n : @"Imported Playlist";
  NSMutableSet *have = [NSMutableSet set];
  for (NSDictionary *i in items) {
    NSString *uid = [i[@"uid"] isKindOfClass:NSString.class] ? i[@"uid"] : nil;
    if (!uid.length || [have containsObject:uid]) continue;
    [have addObject:uid];
    [p.items addObject:@{@"uid": uid, @"title": i[@"title"] ?: @"", @"artist": i[@"artist"] ?: @"", @"album": i[@"album"] ?: @"", @"dur": i[@"dur"] ?: @0}];
  }
  [_all addObject:p]; [self changed]; return p;
}

- (void)rename:(Playlist *)p to:(NSString *)name {
  NSString *n = [name stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  if (!n.length) return; p.name = n; [self changed];
}
- (void)remove:(Playlist *)p {
  [_photos removeObjectForKey:p.pid];
  [[NSFileManager defaultManager] removeItemAtPath:PhotoPath(p) error:nil];
  [_all removeObject:p]; [self changed];
}
- (NSInteger)add:(NSArray<Track *> *)tracks to:(Playlist *)p {
  NSMutableSet *have = [NSMutableSet set]; for (NSDictionary *i in p.items) [have addObject:i[@"uid"]];
  NSInteger added = 0;
  for (Track *t in tracks) {
    if (!t.uid || [have containsObject:t.uid]) continue;
    [have addObject:t.uid]; added++;
    [p.items addObject:@{@"uid": t.uid, @"title": t.title ?: @"", @"artist": t.artist ?: @"", @"album": t.album ?: @"", @"dur": @(t.duration)}];
  }
  if (added) [self changed];
  return added;
}
- (void)removeItemAt:(NSInteger)i from:(Playlist *)p {
  if (i < 0 || i >= (NSInteger)p.items.count) return;
  [p.items removeObjectAtIndex:i]; [self changed];
}
- (NSArray<Track *> *)tracksIn:(Playlist *)p {
  NSMutableArray *out = [NSMutableArray array];
  for (NSDictionary *i in p.items) { Track *t = [[Library shared] trackForUID:i[@"uid"]]; if (t) [out addObject:t]; }
  return out;
}

#pragma mark Photos

- (UIImage *)photoFor:(Playlist *)p {
  if (!p.pid) return nil;
  UIImage *hit = [_photos objectForKey:p.pid]; if (hit) return hit;
  UIImage *i = [UIImage imageWithContentsOfFile:PhotoPath(p)];
  if (i) [_photos setObject:i forKey:p.pid];
  return i;
}
- (void)setPhoto:(UIImage *)img for:(Playlist *)p {
  if (!p.pid) return;
  [_photos removeObjectForKey:p.pid];
  NSString *path = PhotoPath(p);
  if (!img) [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
  else {
    // Shrunk to at most 600 px on the long side so a photo from the camera roll doesn't fill the iPod.
    CGFloat longest = MAX(img.size.width, img.size.height), k = longest > 600 ? 600 / longest : 1;
    CGSize sz = CGSizeMake(MAX(1, round(img.size.width * k)), MAX(1, round(img.size.height * k)));
    UIGraphicsBeginImageContextWithOptions(sz, YES, 1);
    [img drawInRect:CGRectMake(0, 0, sz.width, sz.height)]; // drawing also applies the photo's rotation
    UIImage *r = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
    [UIImageJPEGRepresentation(r, .85) writeToFile:path atomically:YES];
  }
  [[NSNotificationCenter defaultCenter] postNotificationName:PlaylistsChangedNotification object:nil];
}
@end
