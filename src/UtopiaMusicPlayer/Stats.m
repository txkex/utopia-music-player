#import "Common.h"

// ---------------------------------------------------------------------------------------------------------------------
// Listening stats. Time is stored per day and per song ("2026-12-03": {uid: [seconds, plays]}), which is small even after
// years of listening and lets the week / month / year / all-time views be worked out by adding up days.
// A "play" counts once you've listened to 30 seconds of a song (or half of it, for songs shorter than a minute).
// ---------------------------------------------------------------------------------------------------------------------

static NSString *StorePath(void) {
  NSString *dir = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return [dir stringByAppendingPathComponent:@"stats.json"];
}
static NSDateFormatter *DayFmt(void) {
  static NSDateFormatter *f; static dispatch_once_t t;
  dispatch_once(&t, ^{ f = [NSDateFormatter new]; f.dateFormat = @"yyyy-MM-dd"; f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"]; });
  return f;
}

@implementation Stats {
  NSMutableDictionary<NSString *, NSArray *> *_meta;                                // uid -> [title, artist, album]
  NSMutableDictionary<NSString *, NSNumber *> *_last;                               // uid -> when it last started playing
  NSMutableDictionary<NSString *, NSMutableDictionary<NSString *, NSMutableArray *> *> *_days;
  NSString *_cur; double _listened; BOOL _counted, _scrobbled, _dirty; NSTimeInterval _lastTick, _lastFlush, _startedAt;
}
+ (instancetype)shared {
  static Stats *s; static dispatch_once_t t;
  dispatch_once(&t, ^{ s = [Stats new]; [s load]; });
  return s;
}
- (void)load {
  _meta = [NSMutableDictionary dictionary]; _days = [NSMutableDictionary dictionary]; _last = [NSMutableDictionary dictionary];
  NSData *d = [NSData dataWithContentsOfFile:StorePath()];
  NSDictionary *j = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
  if (![j isKindOfClass:NSDictionary.class]) return;
  NSDictionary *m = [j[@"meta"] isKindOfClass:NSDictionary.class] ? j[@"meta"] : @{};
  for (NSString *k in m) if ([m[k] isKindOfClass:NSArray.class] && [m[k] count] >= 3) _meta[k] = m[k];
  NSDictionary *ll = [j[@"last"] isKindOfClass:NSDictionary.class] ? j[@"last"] : @{};
  for (NSString *k in ll) if ([ll[k] isKindOfClass:NSNumber.class]) _last[k] = ll[k];
  NSDictionary *dd = [j[@"days"] isKindOfClass:NSDictionary.class] ? j[@"days"] : @{};
  for (NSString *day in dd) {
    if (![dd[day] isKindOfClass:NSDictionary.class]) continue;
    NSMutableDictionary *o = [NSMutableDictionary dictionary];
    for (NSString *uid in dd[day]) {
      NSArray *e = dd[day][uid]; if (![e isKindOfClass:NSArray.class] || e.count < 2) continue;
      o[uid] = [NSMutableArray arrayWithObjects:e[0], e[1], nil];
    }
    _days[day] = o;
  }
}
- (void)flush {
  if (!_dirty) return;
  _dirty = NO; _lastFlush = [NSDate date].timeIntervalSince1970;
  NSData *data = [NSJSONSerialization dataWithJSONObject:@{@"meta": _meta, @"days": _days, @"last": _last} options:0 error:nil];
  if (data) [data writeToFile:StorePath() atomically:YES];
}
- (void)reset {
  [_meta removeAllObjects]; [_days removeAllObjects]; [_last removeAllObjects]; _listened = 0; _counted = NO; _dirty = YES; [self flush];
}

- (void)trackStarted:(Track *)t {
  if (!t.uid) { _cur = nil; return; }
  _cur = t.uid; _listened = 0; _counted = NO; _scrobbled = NO; _lastTick = 0; _startedAt = [NSDate date].timeIntervalSince1970;
  [[LastFM shared] nowPlaying:t];
  _meta[t.uid] = @[t.title ?: @"", t.artist ?: @"", t.album ?: @""];
  _last[t.uid] = @([NSDate date].timeIntervalSince1970); _dirty = YES;
}
- (NSArray<NSString *> *)recentUIDs:(NSInteger)limit {
  NSArray *keys = [_last keysSortedByValueUsingComparator:^NSComparisonResult(NSNumber *a, NSNumber *b) { return [b compare:a]; }];
  return (limit > 0 && (NSInteger)keys.count > limit) ? [keys subarrayWithRange:NSMakeRange(0, limit)] : keys;
}
- (NSTimeInterval)lastPlayed:(NSString *)uid { return uid ? [_last[uid] doubleValue] : 0; }
- (NSDictionary<NSString *, NSNumber *> *)playCounts {
  NSMutableDictionary *out = [NSMutableDictionary dictionary];
  for (NSString *day in _days) for (NSString *uid in _days[day]) {
    NSInteger p = [_days[day][uid][1] integerValue];
    if (p > 0) out[uid] = @([out[uid] integerValue] + p);
  }
  return out;
}
- (void)tickTrack:(Track *)t playing:(BOOL)playing {
  NSTimeInterval now = [NSDate date].timeIntervalSince1970;
  if (!t.uid) return;
  if (![t.uid isEqualToString:_cur]) [self trackStarted:t];
  double dt = _lastTick > 0 ? now - _lastTick : 0; _lastTick = now;
  if (!playing) return;
  dt = MIN(MAX(dt, 0), 2.5); // a gap (app suspended, seek storm) never counts as listening
  if (dt <= 0) return;
  NSString *day = [DayFmt() stringFromDate:[NSDate date]];
  NSMutableDictionary *m = _days[day]; if (!m) { m = [NSMutableDictionary dictionary]; _days[day] = m; }
  NSMutableArray *e = m[t.uid]; if (!e) { e = [NSMutableArray arrayWithObjects:@0, @0, nil]; m[t.uid] = e; }
  e[0] = @([e[0] doubleValue] + dt); _listened += dt;
  double need = (t.duration > 0 && t.duration < 60) ? t.duration * .5 : 30;
  if (!_counted && _listened >= need) { _counted = YES; e[1] = @([e[1] integerValue] + 1); }
  // Last.fm's rule: songs over 30 seconds, once you've heard half of it or 4 minutes.
  if (!_scrobbled && t.duration > 30 && _listened >= MIN(240, t.duration / 2)) { _scrobbled = YES; [[LastFM shared] scrobble:t startedAt:_startedAt]; }
  _dirty = YES;
  if (now - _lastFlush > 30) [self flush];
}

- (NSDictionary *)reportSince:(NSTimeInterval)since limit:(NSInteger)limit {
  NSMutableDictionary<NSString *, NSMutableArray *> *byTrack = [NSMutableDictionary dictionary];
  double total = 0; NSInteger plays = 0, activeDays = 0;
  for (NSString *day in _days) {
    NSDate *start = [DayFmt() dateFromString:day]; if (!start) continue;
    if (since > 0 && start.timeIntervalSince1970 + 86400 <= since) continue;
    BOOL any = NO;
    for (NSString *uid in _days[day]) {
      NSArray *e = _days[day][uid]; double s = [e[0] doubleValue]; NSInteger p = [e[1] integerValue];
      if (s <= 0 && p <= 0) continue;
      any = YES; total += s; plays += p;
      NSMutableArray *a = byTrack[uid]; if (!a) { a = [NSMutableArray arrayWithObjects:@0, @0, nil]; byTrack[uid] = a; }
      a[0] = @([a[0] doubleValue] + s); a[1] = @([a[1] integerValue] + p);
    }
    if (any) activeDays++;
  }
  NSMutableDictionary *artists = [NSMutableDictionary dictionary], *albums = [NSMutableDictionary dictionary];
  NSMutableArray *tracks = [NSMutableArray array];
  // uid: one of the songs (the most listened), for the picture and to open the artist or album
  void (^add)(NSMutableDictionary *, NSString *, NSString *, NSString *, double, NSInteger, NSString *) = ^(NSMutableDictionary *d, NSString *key, NSString *name, NSString *sub, double s, NSInteger p, NSString *uid) {
    NSMutableDictionary *x = d[key];
    if (!x) { x = [@{@"name": name, @"sub": sub ?: @"", @"plays": @0, @"secs": @0, @"uid": uid, @"best": @0} mutableCopy]; d[key] = x; }
    if (s > [x[@"best"] doubleValue]) { x[@"best"] = @(s); x[@"uid"] = uid; }
    x[@"plays"] = @([x[@"plays"] integerValue] + p); x[@"secs"] = @([x[@"secs"] doubleValue] + s);
  };
  for (NSString *uid in byTrack) {
    NSArray *m = _meta[uid]; if (!m) continue;
    double s = [byTrack[uid][0] doubleValue]; NSInteger p = [byTrack[uid][1] integerValue];
    [tracks addObject:@{@"name": m[0], @"sub": m[1], @"plays": @(p), @"secs": @(s), @"uid": uid}];
    add(artists, m[1], m[1], @"", s, p, uid);
    add(albums, [NSString stringWithFormat:@"%@|%@", m[2], m[1]], m[2], m[1], s, p, uid);
  }
  NSArray *(^top)(NSArray *) = ^NSArray *(NSArray *a) {
    NSArray *sorted = [a sortedArrayUsingComparator:^NSComparisonResult(NSDictionary *x, NSDictionary *y) {
      NSInteger px = [x[@"plays"] integerValue], py = [y[@"plays"] integerValue];
      if (px != py) return px > py ? NSOrderedAscending : NSOrderedDescending;
      double sx = [x[@"secs"] doubleValue], sy = [y[@"secs"] doubleValue];
      return sx > sy ? NSOrderedAscending : (sx < sy ? NSOrderedDescending : NSOrderedSame);
    }];
    return (limit > 0 && (NSInteger)sorted.count > limit) ? [sorted subarrayWithRange:NSMakeRange(0, limit)] : sorted;
  };
  return @{@"time": @(total), @"plays": @(plays), @"songs": @(byTrack.count), @"days": @(activeDays),
           @"artists": top(artists.allValues), @"albums": top(albums.allValues), @"tracks": top(tracks)};
}
@end

#pragma mark - Stats screen

// A row with a picture: the song's cover, the album's, or the artist's (round).
@interface StatCell : UITableViewCell
@property (nonatomic, strong) UIImageView *art;
@property (nonatomic, copy) NSString *token;
@property (nonatomic) BOOL round;
@end
@implementation StatCell
- (instancetype)initWithStyle:(UITableViewCellStyle)st reuseIdentifier:(NSString *)r {
  self = [super initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:r];
  self.backgroundColor = [UIColor colorWithWhite:1 alpha:.07]; self.textLabel.textColor = UIColor.whiteColor; self.detailTextLabel.textColor = DIM;
  self.textLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium]; self.detailTextLabel.font = [UIFont systemFontOfSize:13];
  UIView *sel = [UIView new]; sel.backgroundColor = [Theme selection]; self.selectedBackgroundView = sel;
  _art = [UIImageView new]; _art.clipsToBounds = YES; _art.contentMode = UIViewContentModeScaleAspectFill; [self.contentView addSubview:_art];
  return self;
}
- (void)layoutSubviews {
  [super layoutSubviews];
  CGFloat h = self.contentView.bounds.size.height, w = self.contentView.bounds.size.width, a = h - 14;
  _art.frame = CGRectMake(15, 7, a, a); _art.layer.cornerRadius = _round ? a / 2 : MIN(a / 2, RAD(5));
  CGFloat x = 15 + a + 12;
  CGRect f = self.textLabel.frame; f.origin.x = x; f.size.width = w - x - 8; self.textLabel.frame = f;
  f = self.detailTextLabel.frame; f.origin.x = x; f.size.width = w - x - 8; self.detailTextLabel.frame = f;
  self.separatorInset = UIEdgeInsetsMake(0, x, 0, 0);
}
@end

@implementation StatsVC {
  UISegmentedControl *_seg; NSDictionary *_r;
}
- (instancetype)init { return [super initWithStyle:UITableViewStyleGrouped]; }
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Listening Stats";
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  UITableView *tv = self.tableView;
  tv.backgroundColor = BG; tv.backgroundView = [Theme backgroundView]; tv.separatorColor = [Theme separator];
  tv.contentInset = UIEdgeInsetsMake(0, 0, 76, 0); tv.scrollIndicatorInsets = tv.contentInset;
  [tv registerClass:[StatCell class] forCellReuseIdentifier:@"s"];
  _seg = [[UISegmentedControl alloc] initWithItems:@[@"Week", @"Month", @"Year", @"All Time"]];
  _seg.selectedSegmentIndex = 1; _seg.tintColor = ACCENT;
  [_seg addTarget:self action:@selector(rangeChanged) forControlEvents:UIControlEventValueChanged];
  UIView *h = [[UIView alloc] initWithFrame:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 52)];
  _seg.frame = CGRectMake(16, 10, h.bounds.size.width - 32, 32); _seg.autoresizingMask = UIViewAutoresizingFlexibleWidth;
  [h addSubview:_seg]; tv.tableHeaderView = h;
}
- (void)viewWillAppear:(BOOL)a { [super viewWillAppear:a]; [self rangeChanged]; }
- (void)rangeChanged {
  NSInteger days[] = {7, 30, 365, 0}; NSInteger d = days[_seg.selectedSegmentIndex];
  [[Stats shared] flush];
  _r = [[Stats shared] reportSince:d ? [NSDate date].timeIntervalSince1970 - d * 86400 : 0 limit:10];
  UILabel *l = nil;
  if ([_r[@"plays"] integerValue] == 0 && [_r[@"time"] doubleValue] < 1) {
    l = [UILabel new]; l.numberOfLines = 0; l.textAlignment = NSTextAlignmentCenter; l.textColor = DIM; l.font = [UIFont systemFontOfSize:15];
    l.text = @"Nothing here yet.\nPlay some music and it will show up.";
  }
  [Theme backdrop:self.tableView message:l]; [self.tableView reloadData];   // keeps the theme background running behind the rows
}
- (BOOL)hasData { return [_r[@"plays"] integerValue] > 0 || [_r[@"time"] doubleValue] >= 1; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return [self hasData] ? 4 : 0; }
- (NSArray *)listFor:(NSInteger)s { return _r[@[@"", @"artists", @"albums", @"tracks"][s]]; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? 4 : (NSInteger)[self listFor:s].count; }
- (CGFloat)tableView:(UITableView *)tv heightForRowAtIndexPath:(NSIndexPath *)ip { return ip.section == 0 ? 44 : 62; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
  if (s == 0) return nil; if (![self listFor:s].count) return nil;
  return @[@"", @"Top Artists", @"Top Albums", @"Top Songs"][s];
}
- (void)tableView:(UITableView *)tv willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s {
  if ([v isKindOfClass:UITableViewHeaderFooterView.class]) ((UITableViewHeaderFooterView *)v).textLabel.textColor = DIM;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  if (ip.section == 0) {
    UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    c.backgroundColor = [UIColor colorWithWhite:1 alpha:.07]; c.textLabel.textColor = UIColor.whiteColor;
    c.selectionStyle = UITableViewCellSelectionStyleNone;
    NSArray *names = @[@"Listening time", @"Plays", @"Different songs", @"Days listened"];
    NSArray *vals = @[FormatDuration([_r[@"time"] doubleValue]), FormatCount([_r[@"plays"] integerValue]), FormatCount([_r[@"songs"] integerValue]), FormatCount([_r[@"days"] integerValue])];
    c.textLabel.text = names[ip.row]; c.detailTextLabel.text = vals[ip.row]; c.detailTextLabel.textColor = ACCENT;
    c.detailTextLabel.font = [UIFont boldSystemFontOfSize:17];
    return c;
  }
  StatCell *c = [tv dequeueReusableCellWithIdentifier:@"s" forIndexPath:ip];
  NSDictionary *e = [self listFor:ip.section][ip.row]; NSInteger p = [e[@"plays"] integerValue];
  c.textLabel.text = [NSString stringWithFormat:@"%ld.  %@", (long)ip.row + 1, e[@"name"]];
  NSString *stat = [NSString stringWithFormat:@"%@ %@ \u00B7 %@", FormatCount(p), p == 1 ? @"play" : @"plays", FormatDuration([e[@"secs"] doubleValue])];
  c.detailTextLabel.text = [e[@"sub"] length] ? [NSString stringWithFormat:@"%@ \u00B7 %@", e[@"sub"], stat] : stat;
  c.round = ip.section == 1; [c setNeedsLayout];
  Track *t = [[Library shared] trackForUID:e[@"uid"]];
  c.art.image = [Art placeholder];
  NSString *tok = [NSString stringWithFormat:@"%ld-%ld-%@", (long)ip.section, (long)ip.row, e[@"uid"]]; c.token = tok;
  if (t) [Art image:t size:96 done:^(UIImage *i) { if (i && [c.token isEqualToString:tok]) c.art.image = i; }];
  c.selectionStyle = t ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
  c.accessoryType = t && ip.section < 3 ? UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
  return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  if (ip.section == 0) return;
  NSDictionary *e = [self listFor:ip.section][ip.row];
  UIViewController *v = nil;
  if (ip.section == 1) v = MakeArtistScreen(e[@"name"]) ?: MakeArtistScreen([[Library shared] trackForUID:e[@"uid"]].albumArtist);   // a featured artist: their album artist
  else if (ip.section == 2) v = MakeAlbumScreen(e[@"uid"]);
  else { Track *t = [[Library shared] trackForUID:e[@"uid"]]; if (t) [[Player shared] playQueue:@[t] index:0]; return; }
  if (v) [self.navigationController pushViewController:v animated:YES];
}
@end
