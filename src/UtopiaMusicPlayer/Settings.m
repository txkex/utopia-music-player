#import "Common.h"

NSString *const SettingsChangedNotification = @"SettingsChanged";

#pragma mark - Settings store

@implementation Settings
+ (void)registerDefaults {
  NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
  // Older versions had a plain on/off "hideDupes"; carry that choice over to the new three-way setting.
  if ([ud objectForKey:@"dupeMode"] == nil && [ud objectForKey:@"hideDupes"] != nil) [ud setInteger:[ud boolForKey:@"hideDupes"] ? 1 : 0 forKey:@"dupeMode"];
  [ud registerDefaults:@{
    @"source": @0,          // 0 on this device, 1 Jellyfin, 2 both
    @"dupeMode": @1,       // when both are on and a song exists in both: 0 show both, 1 keep this iPod's copy, 2 keep Jellyfin's copy
    @"albumView": @0,       // 0 grid, 1 list, 2 cover flow
    @"albumSort": @0,       // 0 by album artist, 1 by title, 2 by artist
    @"onlineInfo": @YES,    // look up album covers and years online when the song file and Jellyfin have none
    @"onlineLyrics": @YES,  // look lyrics up on LRCLIB when the song has none
    @"prefetchLocal": @YES, // look up every on-device song's lyrics and missing covers in the background, ahead of playing them
    @"streamQuality": @0,   // Jellyfin playback quality: 0 original, 1 320 kbps, 2 256 kbps, 3 128 kbps
    @"downloadQuality": @0, // same choices, used when saving songs to this iPod
    @"syncOnLaunch": @YES,  // refresh the saved Jellyfin song list from the server every time the app starts
    @"gapless": @YES,       // load the next song early so it starts with no gap
    @"crossfade": @0,       // seconds the end of one song overlaps the start of the next (0 = off; when on it replaces gapless)
    @"npBackground": @0,    // Now Playing background: 0 the album cover, blurred; 1 the theme's background
    @"liveThemes": @YES,    // themes move: drifting lights, rain, petals, stars... (also off with Reduce Motion or Low Power Mode)
    @"speedPct": @100,      // playback speed in percent (50...200)
    @"theme": @0,          // see +[Theme names]: 0 Utopia, 1 Spotify, 2 Apple Music, 3 Amazon Music, 4 Frutiger Aero, 5 Windows 95, 6 Vaporwave, 7 SoundCloud, 8 Pandora, 9 Winamp, 10 Windows XP, 11 iTunes, 12 Zune, 13 Game Boy, 14 Commodore 64, 15 Hi-Fi Receiver, 16 Terminal, 17 Emo, 18 Shoegaze, 19 Sludge, 20 Y2K Chrome, 21 Aurora, 22 Lo-Fi Rain, 23 Cosmic, 24 Cassette, 25 Blood Moon, 26 Sakura, 27 Deep Sea, 28 Ember, 29 Snowfall, 30 Fireflies, 31 Vinyl, 32 Christmas, 33 Halloween. Only ever append: the saved number is the position.
  }];
}
+ (NSInteger)intFor:(NSString *)k { return [[NSUserDefaults standardUserDefaults] integerForKey:k]; }
+ (BOOL)boolFor:(NSString *)k { return [[NSUserDefaults standardUserDefaults] boolForKey:k]; }
+ (void)setInt:(NSInteger)v for:(NSString *)k {
  [[NSUserDefaults standardUserDefaults] setInteger:v forKey:k];
  [[NSNotificationCenter defaultCenter] postNotificationName:SettingsChangedNotification object:nil userInfo:@{@"key": k}];
}
+ (void)setBool:(BOOL)v for:(NSString *)k {
  [[NSUserDefaults standardUserDefaults] setBool:v forKey:k];
  [[NSNotificationCenter defaultCenter] postNotificationName:SettingsChangedNotification object:nil userInfo:@{@"key": k}];
}
@end

#pragma mark - Themes

static UIColor *RGB(CGFloat r, CGFloat g, CGFloat b) { return [UIColor colorWithRed:r green:g blue:b alpha:1]; }

// One dictionary per theme. Text stays white everywhere, so every background is dark or mid-tone.
// bg / accent / dim: page color, highlight color, secondary text. radius: multiplier for corner radii.
// navBG / navTint: navigation bar (absent = the default dark bar). tabBG / tabTint / tabOff / lightTab: tab bar.
NSDictionary *ThemeSpecAt(NSInteger index) {
  static NSArray<NSDictionary *> *specs; static dispatch_once_t once;
  dispatch_once(&once, ^{
    specs = @[
      @{@"bg": RGB(.05, .05, .07), @"accent": RGB(.98, .27, .42), @"dim": [UIColor colorWithWhite:1 alpha:.55], @"radius": @1},                 // Utopia
      @{@"bg": RGB(.07, .07, .07), @"accent": RGB(.12, .73, .33), @"dim": [UIColor colorWithWhite:1 alpha:.6], @"radius": @.5,                   // Spotify
        @"navBG": RGB(.07, .07, .07), @"tabBG": RGB(.03, .03, .03)},
      @{@"bg": RGB(0, 0, 0), @"accent": RGB(.98, .14, .24), @"dim": [UIColor colorWithWhite:1 alpha:.6], @"radius": @1.2,                        // Apple Music
        @"navBG": RGB(0, 0, 0), @"tabBG": RGB(.09, .09, .1)},
      @{@"bg": RGB(.043, .078, .118), @"accent": RGB(.145, .82, .855), @"dim": [UIColor colorWithWhite:1 alpha:.58], @"radius": @.8,            // Amazon Music
        @"navBG": RGB(.043, .078, .118), @"tabBG": RGB(.025, .05, .08)},
      @{@"bg": RGB(.04, .36, .58), @"accent": RGB(.58, .93, .3), @"dim": [UIColor colorWithRed:.82 green:.93 blue:1 alpha:.78], @"radius": @1.8,  // Frutiger Aero
        @"navBG": RGB(.02, .45, .74), @"navTint": UIColor.whiteColor, @"tabBG": RGB(.02, .28, .47), @"tabTint": RGB(.58, .93, .3)},
      @{@"bg": RGB(0, .5, .5), @"accent": RGB(1, 1, .45), @"dim": [UIColor colorWithRed:.85 green:1 blue:1 alpha:.8], @"radius": @0,             // Windows 95
        @"navBG": RGB(0, 0, .5), @"navTint": UIColor.whiteColor, @"tabBG": RGB(.75, .75, .75), @"tabTint": RGB(0, 0, .5), @"tabOff": RGB(.25, .25, .25), @"lightTab": @YES},
      @{@"bg": RGB(.1, .03, .2), @"accent": RGB(1, .44, .81), @"dim": [UIColor colorWithRed:.8 green:.7 blue:1 alpha:.65], @"radius": @1.3,       // Vaporwave
        @"navBG": RGB(.17, .05, .32), @"navTint": RGB(0, .85, 1), @"tabBG": RGB(.07, .02, .14), @"tabTint": RGB(1, .44, .81)},

      // ---- Music apps ----
      @{@"bg": RGB(.09, .09, .1), @"accent": RGB(1, .33, 0), @"dim": [UIColor colorWithWhite:1 alpha:.58], @"radius": @.6,                         // SoundCloud: graphite, signal orange
        @"navBG": RGB(.11, .11, .12), @"tabBG": RGB(.05, .05, .055)},
      @{@"bg": RGB(.04, .07, .17), @"accent": RGB(.3, .52, 1), @"dim": [UIColor colorWithRed:.78 green:.84 blue:1 alpha:.62], @"radius": @1.1,   // Pandora: midnight navy, cobalt
        @"navBG": RGB(.05, .09, .21), @"tabBG": RGB(.025, .045, .11)},

      // ---- Player and OS skins ----
      @{@"bg": RGB(.15, .15, .18), @"accent": RGB(.3, .95, .2), @"dim": [UIColor colorWithRed:.7 green:.78 blue:.7 alpha:.75], @"radius": @.2,    // Winamp: slate metal, LCD lime, nearly square
        @"navBG": RGB(.21, .21, .26), @"navTint": RGB(.3, .95, .2), @"tabBG": RGB(.09, .09, .11), @"tabOff": RGB(.55, .58, .62)},
      @{@"bg": RGB(.13, .27, .64), @"accent": RGB(.36, .82, .3), @"dim": [UIColor colorWithRed:.82 green:.9 blue:1 alpha:.78], @"radius": @.7,   // Windows XP: Luna blue, Start-button green, beige tab bar
        @"navBG": RGB(0, .33, .93), @"navTint": UIColor.whiteColor, @"tabBG": RGB(.93, .91, .84), @"tabTint": RGB(0, .27, .78), @"tabOff": RGB(.4, .4, .35), @"lightTab": @YES},
      @{@"bg": RGB(.27, .28, .3), @"accent": RGB(.35, .72, 1), @"dim": [UIColor colorWithWhite:1 alpha:.68], @"radius": @1.5,                    // iTunes (brushed metal era): grey aluminium, Aqua blue, pill shapes
        @"navBG": RGB(.33, .34, .37), @"navTint": UIColor.whiteColor, @"tabBG": RGB(.2, .21, .23), @"tabTint": RGB(.35, .72, 1)},

      // ---- Hardware eras ----
      @{@"bg": RGB(0, 0, 0), @"accent": RGB(.97, .05, .58), @"dim": [UIColor colorWithWhite:1 alpha:.55], @"radius": @0,                         // Zune: flat black, magenta, square tiles
        @"navBG": RGB(0, 0, 0), @"tabBG": RGB(.07, .07, .07), @"tabOff": RGB(.5, .5, .5)},
      @{@"bg": RGB(.19, .38, .19), @"accent": RGB(.72, .86, .18), @"dim": [UIColor colorWithRed:.78 green:.9 blue:.6 alpha:.85], @"radius": @0,    // Game Boy: four greens of the DMG screen
        @"navBG": RGB(.06, .22, .06), @"tabBG": RGB(.06, .22, .06), @"tabOff": RGB(.5, .66, .42)},
      @{@"bg": RGB(.25, .19, .55), @"accent": RGB(.63, .63, 1), @"dim": [UIColor colorWithRed:.7 green:.68 blue:1 alpha:.8], @"radius": @0,       // Commodore 64: blue-violet screen, light-blue text
        @"navBG": RGB(.17, .12, .42), @"tabBG": RGB(.12, .09, .32), @"tabOff": RGB(.5, .47, .8)},
      @{@"bg": RGB(.16, .1, .07), @"accent": RGB(1, .72, .28), @"dim": [UIColor colorWithRed:.95 green:.82 blue:.62 alpha:.7], @"radius": @.4,   // Hi-Fi Receiver: walnut cabinet, lit-dial amber
        @"navBG": RGB(.23, .145, .09), @"tabBG": RGB(.1, .06, .04), @"tabOff": RGB(.62, .5, .38)},

      // ---- v0.3 additions (artwork, fonts and the rest are in ThemeFX.m) ----
      @{@"bg": RGB(.01, .03, .01), @"accent": RGB(.2, 1, .35), @"dim": [UIColor colorWithRed:.45 green:.85 blue:.5 alpha:.75], @"radius": @0,      // Terminal
        @"navBG": RGB(0, .02, 0), @"navTint": RGB(.2, 1, .35), @"tabBG": RGB(0, .015, 0), @"tabOff": RGB(.1, .45, .15)},
      @{@"bg": RGB(.04, .02, .03), @"accent": RGB(.92, .06, .22), @"dim": [UIColor colorWithRed:1 green:.8 blue:.85 alpha:.6], @"radius": @.3,      // Emo
        @"navBG": RGB(.02, .01, .015), @"tabBG": RGB(.03, .01, .02), @"tabOff": RGB(.5, .45, .47)},
      @{@"bg": RGB(.12, .10, .18), @"accent": RGB(1, .62, .78), @"dim": [UIColor colorWithRed:.88 green:.84 blue:1 alpha:.7], @"radius": @1.6,       // Shoegaze
        @"navBG": RGB(.14, .11, .21), @"tabBG": RGB(.09, .07, .14), @"tabOff": RGB(.6, .56, .72)},
      @{@"bg": RGB(.10, .09, .06), @"accent": RGB(.78, .62, .2), @"dim": [UIColor colorWithRed:.9 green:.85 blue:.7 alpha:.62], @"radius": @.2,      // Sludge
        @"navBG": RGB(.07, .065, .04), @"tabBG": RGB(.05, .045, .03), @"tabOff": RGB(.45, .42, .32)},
      @{@"bg": RGB(.17, .2, .26), @"accent": RGB(.55, .85, 1), @"dim": [UIColor colorWithRed:.85 green:.9 blue:1 alpha:.72], @"radius": @2,          // Y2K Chrome
        @"navBG": RGB(.22, .26, .33), @"navTint": UIColor.whiteColor, @"tabBG": RGB(.12, .14, .19), @"tabTint": RGB(.55, .85, 1)},
      @{@"bg": RGB(.02, .04, .09), @"accent": RGB(.3, 1, .7), @"dim": [UIColor colorWithRed:.75 green:.9 blue:1 alpha:.65], @"radius": @1.2,        // Aurora
        @"navBG": RGB(.02, .05, .11), @"tabBG": RGB(.01, .03, .07)},
      @{@"bg": RGB(.11, .13, .17), @"accent": RGB(.66, .74, 1), @"dim": [UIColor colorWithRed:.85 green:.88 blue:.95 alpha:.62], @"radius": @1.2,    // Lo-Fi Rain
        @"navBG": RGB(.1, .12, .16), @"tabBG": RGB(.07, .08, .11)},
      @{@"bg": RGB(.02, .01, .06), @"accent": RGB(.75, .5, 1), @"dim": [UIColor colorWithRed:.82 green:.78 blue:1 alpha:.62], @"radius": @1,         // Cosmic
        @"navBG": RGB(.03, .02, .08), @"tabBG": RGB(.015, .01, .04)},
      @{@"bg": RGB(.17, .11, .07), @"accent": RGB(1, .55, .15), @"dim": [UIColor colorWithRed:.98 green:.86 blue:.7 alpha:.7], @"radius": @.5,       // Cassette
        @"navBG": RGB(.2, .13, .08), @"tabBG": RGB(.12, .08, .05), @"tabOff": RGB(.6, .48, .36)},
      @{@"bg": RGB(.05, .01, .01), @"accent": RGB(1, .2, .12), @"dim": [UIColor colorWithRed:1 green:.78 blue:.75 alpha:.6], @"radius": @.8,         // Blood Moon
        @"navBG": RGB(.06, .01, .01), @"tabBG": RGB(.035, .005, .005)},
      @{@"bg": RGB(.2, .07, .16), @"accent": RGB(1, .6, .78), @"dim": [UIColor colorWithRed:1 green:.85 blue:.92 alpha:.7], @"radius": @1.6,         // Sakura
        @"navBG": RGB(.24, .08, .19), @"tabBG": RGB(.14, .05, .11), @"tabOff": RGB(.75, .55, .68)},
      @{@"bg": RGB(.01, .12, .2), @"accent": RGB(.2, .9, .85), @"dim": [UIColor colorWithRed:.75 green:.95 blue:1 alpha:.65], @"radius": @1.4,       // Deep Sea
        @"navBG": RGB(.01, .16, .26), @"tabBG": RGB(.005, .07, .12)},

      // ---- v0.4 additions ----
      @{@"bg": RGB(.08, .04, .03), @"accent": RGB(1, .45, .12), @"dim": [UIColor colorWithRed:1 green:.84 blue:.72 alpha:.62], @"radius": @.6,        // Ember
        @"navBG": RGB(.1, .05, .035), @"tabBG": RGB(.05, .025, .02), @"tabOff": RGB(.6, .45, .38)},
      @{@"bg": RGB(.05, .08, .16), @"accent": RGB(.72, .86, 1), @"dim": [UIColor colorWithRed:.82 green:.88 blue:1 alpha:.65], @"radius": @1.3,      // Snowfall
        @"navBG": RGB(.06, .1, .19), @"tabBG": RGB(.03, .05, .11)},
      @{@"bg": RGB(.03, .07, .05), @"accent": RGB(.85, 1, .35), @"dim": [UIColor colorWithRed:.78 green:.9 blue:.75 alpha:.62], @"radius": @1,       // Fireflies
        @"navBG": RGB(.03, .08, .05), @"tabBG": RGB(.015, .04, .03), @"tabOff": RGB(.45, .58, .45)},
      @{@"bg": RGB(.07, .06, .06), @"accent": RGB(.95, .75, .35), @"dim": [UIColor colorWithRed:.95 green:.88 blue:.78 alpha:.6], @"radius": @.8,     // Vinyl
        @"navBG": RGB(.08, .07, .065), @"tabBG": RGB(.04, .035, .035), @"tabOff": RGB(.55, .5, .45)},
      @{@"bg": RGB(.04, .08, .14), @"accent": RGB(.95, .32, .35), @"dim": [UIColor colorWithRed:.86 green:.9 blue:.95 alpha:.62], @"radius": @1.2,   // Christmas
        @"navBG": RGB(.05, .1, .17), @"tabBG": RGB(.025, .05, .09), @"tabOff": RGB(.5, .58, .68)},
      @{@"bg": RGB(.07, .03, .09), @"accent": RGB(1, .55, .1), @"dim": [UIColor colorWithRed:1 green:.88 blue:.75 alpha:.62], @"radius": @.8,        // Halloween
        @"navBG": RGB(.09, .04, .11), @"tabBG": RGB(.04, .015, .05), @"tabOff": RGB(.6, .5, .6)},
    ];
  });
  NSInteger i = MAX(0, MIN((NSInteger)specs.count - 1, index));
  return specs[i];
}
NSDictionary *ThemeSpec(void) { return ThemeSpecAt([Settings intFor:@"theme"]); }

@implementation Theme
+ (NSArray<NSString *> *)names { return @[@"Utopia", @"Spotify", @"Apple Music", @"Amazon Music", @"Frutiger Aero", @"Windows 95", @"Vaporwave",
    @"SoundCloud", @"Pandora", @"Winamp", @"Windows XP", @"iTunes", @"Zune", @"Game Boy", @"Commodore 64", @"Hi-Fi Receiver",
    @"Terminal", @"Emo", @"Shoegaze", @"Sludge", @"Y2K Chrome", @"Aurora", @"Lo-Fi Rain", @"Cosmic", @"Cassette", @"Blood Moon", @"Sakura", @"Deep Sea",
    @"Ember", @"Snowfall", @"Fireflies", @"Vinyl", @"Christmas", @"Halloween"]; }
+ (NSInteger)index { return MAX(0, MIN((NSInteger)[self names].count - 1, [Settings intFor:@"theme"])); }
+ (UIColor *)bg { return ThemeSpec()[@"bg"]; }
+ (UIColor *)accent { return ThemeSpec()[@"accent"]; }
+ (UIColor *)dim { return ThemeSpec()[@"dim"]; }
+ (UIColor *)navTint { return ThemeSpec()[@"navTint"] ?: [self accent]; }
+ (UIColor *)tabTint { return ThemeSpec()[@"tabTint"] ?: [self accent]; }
+ (CGFloat)radius { return [ThemeSpec()[@"radius"] doubleValue]; }

+ (void)styleNavBar:(UINavigationBar *)b {
  UIColor *bg = ThemeSpec()[@"navBG"];
  b.prefersLargeTitles = YES; b.barStyle = UIBarStyleBlack; b.tintColor = [self navTint];
  if (!bg) return;
  NSDictionary *white = @{NSForegroundColorAttributeName: UIColor.whiteColor};
  b.translucent = NO; b.barTintColor = bg; b.titleTextAttributes = white; b.largeTitleTextAttributes = white;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 130000
  if (@available(iOS 13.0, *)) {
    UINavigationBarAppearance *a = [UINavigationBarAppearance new]; [a configureWithOpaqueBackground];
    a.backgroundColor = bg; a.titleTextAttributes = white; a.largeTitleTextAttributes = white;
    b.standardAppearance = a; b.scrollEdgeAppearance = a; b.compactAppearance = a;
  }
#endif
}

+ (void)styleTabBar:(UITabBar *)t {
  NSDictionary *s = ThemeSpec(); UIColor *bg = s[@"tabBG"], *tint = [self tabTint];
  t.barStyle = [s[@"lightTab"] boolValue] ? UIBarStyleDefault : UIBarStyleBlack; t.tintColor = tint;
  if (!bg) return;
  UIColor *off = s[@"tabOff"] ?: [UIColor colorWithWhite:1 alpha:.5];
  t.translucent = NO; t.barTintColor = bg; t.unselectedItemTintColor = off;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 130000
  if (@available(iOS 13.0, *)) {
    UITabBarAppearance *a = [UITabBarAppearance new]; [a configureWithOpaqueBackground]; a.backgroundColor = bg;
    UITabBarItemAppearance *ia = a.stackedLayoutAppearance;
    ia.normal.iconColor = off; ia.normal.titleTextAttributes = @{NSForegroundColorAttributeName: off};
    ia.selected.iconColor = tint; ia.selected.titleTextAttributes = @{NSForegroundColorAttributeName: tint};
    t.standardAppearance = a;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 150000
    if (@available(iOS 15.0, *)) t.scrollEdgeAppearance = a;
#endif
  }
#endif
}
@end

#pragma mark - Shared styling

static void StyleCell(UITableViewCell *c) {
  CGFloat a = CGColorGetAlpha([Theme cellFill].CGColor);
  c.backgroundColor = a > 0 ? [Theme cellFill] : [UIColor colorWithWhite:1 alpha:.07];   // grouped rows keep a visible card even on plain themes
  c.textLabel.textColor = UIColor.whiteColor;
  c.detailTextLabel.textColor = DIM;
  UIView *sel = [UIView new]; sel.backgroundColor = [Theme selection]; c.selectedBackgroundView = sel;
  c.tintColor = ACCENT;
}
static void StyleTable(UITableView *tv) {
  tv.backgroundColor = BG; tv.backgroundView = [Theme backgroundView]; tv.separatorColor = [Theme separator];
  tv.contentInset = UIEdgeInsetsMake(0, 0, 76, 0); tv.scrollIndicatorInsets = tv.contentInset; // clear of the mini player
}
static void StyleHeaders(UIView *v) {
  if ([v isKindOfClass:UITableViewHeaderFooterView.class]) {
    UITableViewHeaderFooterView *h = (UITableViewHeaderFooterView *)v; h.textLabel.textColor = DIM;
  }
}

#pragma mark - Equalizer screen

@interface EqVC : UITableViewController @end
@implementation EqVC
- (instancetype)init { return [super initWithStyle:UITableViewStyleGrouped]; }
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Equalizer"; StyleTable(self.tableView);
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 3; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return s == 0 ? 3 : (s == 1 ? EQ_BANDS : 2); }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return s == 1 ? @"Bands" : nil; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s { return nil; }
- (void)tableView:(UITableView *)tv willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s { StyleHeaders(v); }
- (void)tableView:(UITableView *)tv willDisplayFooterView:(UIView *)v forSection:(NSInteger)s { StyleHeaders(v); }

static NSString *FreqName(int b) { float f = [Eq frequency:b]; return f >= 1000 ? [NSString stringWithFormat:@"%gk", f / 1000] : [NSString stringWithFormat:@"%g", f]; }
static NSString *DbText(float v) { return [NSString stringWithFormat:@"%+.1f dB", v]; }

- (UITableViewCell *)sliderCell:(UITableView *)tv title:(NSString *)title value:(float)v tag:(NSInteger)tag {
  UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
  StyleCell(c); c.selectionStyle = UITableViewCellSelectionStyleNone;
  CGFloat W = tv.bounds.size.width;
  UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, 64, 48)]; l.text = title; l.textColor = UIColor.whiteColor; l.font = [UIFont systemFontOfSize:14]; [c.contentView addSubview:l];
  UILabel *d = [[UILabel alloc] initWithFrame:CGRectMake(W - 90, 0, 76, 48)]; d.text = DbText(v); d.textColor = DIM; d.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular]; d.textAlignment = NSTextAlignmentRight;
  d.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin; d.tag = 77; [c.contentView addSubview:d];
  UISlider *s = [[UISlider alloc] initWithFrame:CGRectMake(84, 9, W - 84 - 96, 30)]; s.minimumValue = -12; s.maximumValue = 12; s.value = v; s.tag = tag;
  s.minimumTrackTintColor = ACCENT; s.maximumTrackTintColor = [UIColor colorWithWhite:1 alpha:.25];
  s.autoresizingMask = UIViewAutoresizingFlexibleWidth;
  [s addTarget:self action:@selector(sliderMoved:) forControlEvents:UIControlEventValueChanged];
  [c.contentView addSubview:s];
  return c;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  Eq *eq = [Eq shared];
  if (ip.section == 1) return [self sliderCell:tv title:[FreqName((int)ip.row) stringByAppendingString:@" Hz"] value:[eq gain:(int)ip.row] tag:ip.row];
  if (ip.section == 0 && ip.row == 2) return [self sliderCell:tv title:@"Preamp" value:eq.preamp tag:100];
  UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil]; StyleCell(c);
  if (ip.section == 0 && ip.row == 0) {
    c.textLabel.text = @"Equalizer"; c.selectionStyle = UITableViewCellSelectionStyleNone;
    UISwitch *sw = [UISwitch new]; sw.on = eq.enabled; sw.onTintColor = ACCENT; [sw addTarget:self action:@selector(toggled:) forControlEvents:UIControlEventValueChanged]; c.accessoryView = sw;
  } else if (ip.section == 0) {
    c.textLabel.text = @"Preset"; NSArray *n = [Eq presetNames];
    c.detailTextLabel.text = (eq.preset >= 0 && eq.preset < (NSInteger)n.count) ? n[eq.preset] : @"Custom"; c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
  } else {
    c.textLabel.text = ip.row == 0 ? @"Save as Preset…" : @"Reset to Flat"; c.textLabel.textColor = ACCENT; c.textLabel.textAlignment = NSTextAlignmentCenter;
  }
  return c;
}
- (void)toggled:(UISwitch *)sw { [Eq shared].enabled = sw.on; }
- (void)sliderMoved:(UISlider *)s {
  float v = roundf(s.value * 2) / 2; // half-dB steps
  UILabel *d = (UILabel *)[s.superview viewWithTag:77]; d.text = DbText(v);
  if (s.tag == 100) { [Eq shared].preamp = v; return; }
  if (v == [[Eq shared] gain:(int)s.tag]) return; // same half-dB step: nothing changed
  [[Eq shared] setGain:v band:(int)s.tag];
  if (![Eq shared].enabled) { [Eq shared].enabled = YES; [self.tableView reloadRowsAtIndexPaths:@[[NSIndexPath indexPathForRow:0 inSection:0]] withRowAnimation:UITableViewRowAnimationNone]; } // moving a band turns the EQ on, like picking a preset does
  UITableViewCell *pc = [self.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:1 inSection:0]];
  pc.detailTextLabel.text = @"Custom";
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  if (ip.section == 2 && ip.row == 0) { [self savePreset]; return; }
  if (ip.section == 2) { [[Eq shared] applyPreset:0]; [Eq shared].preamp = 0; [tv reloadData]; return; }
  if (!(ip.section == 0 && ip.row == 1)) return;
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Preset" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
  NSArray *names = [Eq presetNames];
  for (NSUInteger i = 0; i < names.count; i++) {
    NSString *t = ([Eq shared].preset == (NSInteger)i) ? [names[i] stringByAppendingString:@" \u2713"] : names[i];
    [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
      [[Eq shared] applyPreset:(NSInteger)i]; if (![Eq shared].enabled) [Eq shared].enabled = YES; [tv reloadData];
    }]];
  }
  if ((NSInteger)names.count > [Eq builtInCount])
    [a addAction:[UIAlertAction actionWithTitle:@"Delete a Preset…" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { [self deletePreset]; }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
// Saves the bands and preamp as they are now under a name of your own. The same name replaces that preset.
- (void)savePreset {
  Eq *eq = [Eq shared]; NSInteger nb = [Eq builtInCount]; NSArray *names = [Eq presetNames];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Save as Preset" message:nil preferredStyle:UIAlertControllerStyleAlert];
  [a addTextFieldWithConfigurationHandler:^(UITextField *f) {
    f.placeholder = @"Name"; f.autocapitalizationType = UITextAutocapitalizationTypeWords; f.clearButtonMode = UITextFieldViewModeWhileEditing;
    if (eq.preset >= nb && eq.preset < (NSInteger)names.count) f.text = names[eq.preset];
  }];
  __weak UIAlertController *wa = a; __weak EqVC *ws = self;
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [a addAction:[UIAlertAction actionWithTitle:@"Save" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    NSString *n = [wa.textFields.firstObject.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!n.length) return;
    for (NSInteger i = 0; i < nb; i++) if ([names[i] caseInsensitiveCompare:n] == NSOrderedSame) { n = [n stringByAppendingString:@" (Mine)"]; break; } // built-ins can't be replaced
    [[Eq shared] savePresetNamed:n]; [ws.tableView reloadData];
  }]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)deletePreset {
  NSArray *names = [Eq presetNames]; NSInteger nb = [Eq builtInCount];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Delete a Preset" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
  for (NSInteger i = nb; i < (NSInteger)names.count; i++)
    [a addAction:[UIAlertAction actionWithTitle:names[i] style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { [[Eq shared] deletePreset:i]; [self.tableView reloadData]; }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
@end

#pragma mark - Theme picker

static NSString *ThemeBlurb(NSInteger i) {
  NSArray *b = @[
    @"Pink and purple glow, like the app icon.", @"Green wash on near-black, rounded type.", @"Pure black and red, system type.",
    @"Navy into teal, a cyan line on the player.", @"Sky, bubbles and grass. Glossy glass.", @"Teal desktop, navy title bar, square bevels.",
    @"Striped sunset over a neon grid.", @"Graphite with a faint orange waveform.", @"Midnight blue, a glossy cobalt player.",
    @"Brushed metal, LCD green, monospace.", @"The Bliss hill and sky, Luna blue.", @"Brushed aluminium and Aqua blue.",
    @"Black, a magenta glow, light Metro type.", @"Four greens and an LCD pixel grid.", @"Scanlines, CRT edges, the blue border.",
    @"Walnut grain and an amber dial.",
    @"Green phosphor, falling glyphs, a glowing edge.", @"Black and blood red over a fading checkerboard.", @"Pink and blue haze with film grain.",
    @"Mud, rust and heavy grain. Typewriter type.", @"Banded gunmetal chrome with a sheen.", @"Green and violet light over a night sky.",
    @"Rain on the window at night, handwritten type.", @"Nebula glow and a field of stars.", @"Brown plastic, 70s stripes, marker-pen labels.",
    @"A red moon over black, fog along the bottom.", @"Deep plum with drifting petals.", @"Light rays through teal water, bubbles.",
  ];
  return i < (NSInteger)b.count ? b[i] : @"";
}

// Every theme with a little picture of the app wearing it. Tapping one applies it at once.
@implementation ThemePickerVC
- (instancetype)init { return [super initWithStyle:UITableViewStylePlain]; }
+ (NSMutableDictionary<NSNumber *, UIImage *> *)thumbs { static NSMutableDictionary *d; if (!d) d = [NSMutableDictionary dictionary]; return d; }
+ (UIImage *)blank {
  static UIImage *i;
  if (!i) { UIGraphicsBeginImageContextWithOptions(CGSizeMake(60, 106), NO, 0); i = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext(); }
  return i;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Theme"; StyleTable(self.tableView); self.tableView.rowHeight = 122;
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  NSInteger n = [Theme names].count;
  NSMutableArray *todo = [NSMutableArray array];
  for (NSInteger i = 0; i < n; i++) if (!ThemePickerVC.thumbs[@(i)]) [todo addObject:@(i)];
  if (!todo.count) return;
  __weak ThemePickerVC *weakSelf = self;
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ // drawing 28 pictures takes a moment on an iPod: do it off the main thread
    for (NSNumber *k in todo) {
      UIImage *img = [Theme previewForTheme:k.integerValue size:CGSizeMake(60, 106)];
      dispatch_async(dispatch_get_main_queue(), ^{
        if (img) ThemePickerVC.thumbs[k] = img;
        UITableViewCell *c = [weakSelf.tableView cellForRowAtIndexPath:[NSIndexPath indexPathForRow:k.integerValue inSection:0]];
        if (c && img) { c.imageView.image = img; [c setNeedsLayout]; }
      });
    }
  });
}
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return [Theme names].count; }
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  UITableViewCell *c = [tv dequeueReusableCellWithIdentifier:@"t"] ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"t"];
  StyleCell(c);
  NSInteger i = ip.row;
  c.textLabel.text = [Theme names][i]; c.textLabel.font = [UIFont boldSystemFontOfSize:17];
  c.detailTextLabel.text = ThemeBlurb(i); c.detailTextLabel.numberOfLines = 3; c.detailTextLabel.font = [UIFont systemFontOfSize:13];
  c.imageView.image = ThemePickerVC.thumbs[@(i)] ?: [ThemePickerVC blank];
  c.imageView.layer.cornerRadius = 6; c.imageView.clipsToBounds = YES;
  c.accessoryType = i == [Theme index] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
  return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  if (ip.row == [Theme index]) return;
  [Settings setInt:ip.row for:@"theme"]; // the app delegate rebuilds the interface and reopens this screen
}
@end

#pragma mark - Settings screen

static NSString *WhenText(NSTimeInterval t) {
  if (t <= 0) return @"Never";
  NSDateFormatter *f = [NSDateFormatter new]; f.dateStyle = NSDateFormatterMediumStyle; f.timeStyle = NSDateFormatterShortStyle; f.doesRelativeDateFormatting = YES;
  return [f stringFromDate:[NSDate dateWithTimeIntervalSince1970:t]];
}
static NSString *QualityName(NSString *key) {
  NSArray *n = QualityNames(); NSInteger i = [Settings intFor:key];
  return n[MAX(0, MIN((NSInteger)n.count - 1, i))];
}

// One row of Settings. The text is worked out every time the table draws, so it's always current.
@interface SRow : NSObject
@property (nonatomic, copy) NSString *text, *detail;
@property (nonatomic, copy) NSString *key;                  // a switch for this on/off setting
@property (nonatomic) BOOL nav, action;                     // an arrow to another screen or a choice / a button in the accent color
@property (nonatomic, copy) void (^tap)(SettingsVC *vc);
@property (nonatomic, strong) UIImage *image;               // a logo before the text (About)
@end
@implementation SRow @end
static void OpenLink(NSString *url) { NSURL *u = [NSURL URLWithString:url]; if (u) [UIApplication.sharedApplication openURL:u options:@{} completionHandler:nil]; }
static SRow *Nav(NSString *t, NSString *d, void (^tap)(SettingsVC *)) { SRow *r = [SRow new]; r.text = t; r.detail = d; r.nav = YES; r.tap = tap; return r; }
static SRow *Switch(NSString *t, NSString *key) { SRow *r = [SRow new]; r.text = t; r.key = key; return r; }
static SRow *Action(NSString *t, NSString *d, void (^tap)(SettingsVC *)) { SRow *r = [SRow new]; r.text = t; r.detail = d; r.action = YES; r.tap = tap; return r; }
static SRow *Info(NSString *t, NSString *d) { SRow *r = [SRow new]; r.text = t; r.detail = d; return r; }

@interface SettingsVC ()
- (void)pick:(NSString *)title options:(NSArray<NSString *> *)opts current:(NSInteger)cur key:(NSString *)key;
- (void)confirm:(NSString *)title message:(NSString *)msg action:(NSString *)btn handler:(void (^)(void))h;
@end

@implementation SettingsVC { NSArray<NSDictionary *> *_secs; }   // each: title, rows, and optionally footer
- (instancetype)init { return [super initWithStyle:UITableViewStyleGrouped]; }
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Settings"; StyleTable(self.tableView);
  NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
  for (NSString *n in @[LibraryChangedNotification, LibrarySyncNotification, DownloadsChangedNotification, SettingsChangedNotification])
    [nc addObserver:self selector:@selector(refresh) name:n object:nil];
  [self refresh];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)viewWillAppear:(BOOL)a { [super viewWillAppear:a]; [self refresh]; }
- (void)refresh { _secs = [self model]; [self.tableView reloadData]; }

// Everything in Settings, in order: how it sounds, how it looks, where the music comes from, the accounts, storage, stats, links.
- (NSArray<NSDictionary *> *)model {
  Jellyfin *jf = [Jellyfin shared]; Library *lib = [Library shared]; Downloads *dl = [Downloads shared];
  NSMutableArray *secs = [NSMutableArray array];

  Eq *eq = [Eq shared]; NSArray *pn = [Eq presetNames];
  NSString *eqText = !eq.enabled ? @"Off" : ((eq.preset >= 0 && eq.preset < (NSInteger)pn.count) ? pn[eq.preset] : @"Custom");
  NSInteger cf = [Settings intFor:@"crossfade"];
  [secs addObject:@{@"title": @"Playback", @"rows": @[
    Nav(@"Equalizer", eqText, ^(SettingsVC *vc) { [vc.navigationController pushViewController:[EqVC new] animated:YES]; }),
    Switch(@"Gapless playback", @"gapless"),
    Nav(@"Crossfade", cf > 0 ? [NSString stringWithFormat:@"%ld seconds", (long)cf] : @"Off", ^(SettingsVC *vc) { [vc crossfade]; }),
  ]}];

  [secs addObject:@{@"title": @"Appearance", @"rows": @[
    Nav(@"Theme", [Theme names][[Theme index]], ^(SettingsVC *vc) { [vc.navigationController pushViewController:[ThemePickerVC new] animated:YES]; }),
    Switch(@"Animated backgrounds", @"liveThemes"),
    Nav(@"Now Playing background", [Settings intFor:@"npBackground"] == 1 ? @"Theme" : @"Album art", ^(SettingsVC *vc) {
      [vc pick:@"Now Playing background" options:@[@"Album art", @"Theme"] current:[Settings intFor:@"npBackground"] key:@"npBackground"]; }),
    Nav(@"Album view", @[@"Grid", @"List", @"Cover Flow"][MAX(0, MIN(2, [Settings intFor:@"albumView"]))], ^(SettingsVC *vc) {
      [vc pick:@"Album view" options:@[@"Grid", @"List", @"Cover Flow"] current:[Settings intFor:@"albumView"] key:@"albumView"]; }),
    Nav(@"Sort albums by", @[@"Album Artist", @"Title", @"Artist"][MAX(0, MIN(2, [Settings intFor:@"albumSort"]))], ^(SettingsVC *vc) {
      [vc pick:@"Sort albums by" options:@[@"Album Artist", @"Title", @"Artist"] current:[Settings intFor:@"albumSort"] key:@"albumSort"]; }),
  ]}];

  NSInteger src = MAX(0, MIN(2, [Settings intFor:@"source"]));
  NSMutableArray *libRows = [NSMutableArray arrayWithObject:Nav(@"Music source", @[@"This iPod", @"Jellyfin", @"Both"][src], ^(SettingsVC *vc) { [vc pickSource]; })];
  if (src == 2) [libRows addObject:Nav(@"Hide duplicates", @[@"Off", @"Keep iPod copy", @"Keep Jellyfin copy"][MAX(0, MIN(2, [Settings intFor:@"dupeMode"]))], ^(SettingsVC *vc) {
    [vc pick:@"Hide duplicates" options:@[@"Off (show both)", @"Keep the iPod copy", @"Keep the Jellyfin copy"] current:[Settings intFor:@"dupeMode"] key:@"dupeMode"]; })];
  [libRows addObject:Switch(@"Find missing covers online", @"onlineInfo")];
  [libRows addObject:Switch(@"Find lyrics online", @"onlineLyrics")];
  [libRows addObject:Switch(@"Auto get local lyrics & cover", @"prefetchLocal")];
  NSString *note = lib.note ?: lib.status;
  [secs addObject:note.length ? @{@"title": @"Library", @"rows": libRows, @"footer": note} : @{@"title": @"Library", @"rows": libRows}];

  NSMutableArray *jfRows = [NSMutableArray array];
  if (jf.loggedIn) {
    [jfRows addObject:Info(jf.userName.length ? jf.userName : @"Signed in", jf.server)];
    [jfRows addObject:Nav(@"Streaming quality", QualityName(@"streamQuality"), ^(SettingsVC *vc) { [vc pick:@"Streaming quality" options:QualityNames() current:[Settings intFor:@"streamQuality"] key:@"streamQuality"]; })];
    [jfRows addObject:Nav(@"Download quality", QualityName(@"downloadQuality"), ^(SettingsVC *vc) { [vc pick:@"Download quality" options:QualityNames() current:[Settings intFor:@"downloadQuality"] key:@"downloadQuality"]; })];
    [jfRows addObject:Switch(@"Sync on launch", @"syncOnLaunch")];
    [jfRows addObject:Action(@"Sync now", lib.syncing ? @"Syncing…" : WhenText(lib.lastSync), ^(SettingsVC *vc) { if (![Library shared].syncing) [[Library shared] syncNow]; [vc refresh]; })];
    [jfRows addObject:Action(@"Sign out", nil, ^(SettingsVC *vc) {
      [vc confirm:@"Sign out of Jellyfin?" message:nil action:@"Sign Out" handler:^{
        [jf signOut]; if ([Settings intFor:@"source"] != 0) [Settings setInt:0 for:@"source"]; else [[Library shared] reload]; [vc refresh]; }]; })];
  } else [jfRows addObject:Action(@"Sign in to Jellyfin…", nil, ^(SettingsVC *vc) { [[Library shared] signInFrom:vc done:^(BOOL ok) { [vc refresh]; }]; })];
  [secs addObject:@{@"title": @"Jellyfin", @"rows": jfRows}];

  NSUInteger n = dl.tracks.count, p = dl.pending.count;
  NSString *dlText = n ? [NSString stringWithFormat:@"%@ · %@", FormatCount((NSInteger)n), FormatBytes(dl.totalBytes)] : @"None";
  if (p) dlText = [dlText stringByAppendingFormat:@" · %lu downloading", (unsigned long)p];
  [secs addObject:@{@"title": @"Storage", @"rows": @[
    Nav(@"Downloads", dlText, ^(SettingsVC *vc) { [vc.navigationController pushViewController:MakeDownloadsScreen(NO) animated:YES]; }),
    Action(@"Clear library cache", nil, ^(SettingsVC *vc) {
      [vc confirm:@"Clear library cache?" message:@"This forgets the saved Jellyfin song list and cover art, then downloads the list again. Your downloaded songs stay." action:@"Clear" handler:^{ [[Library shared] clearCache]; }]; }),
    Action(@"Clear saved lyrics", nil, ^(SettingsVC *vc) {
      [vc confirm:@"Clear saved lyrics?" message:@"They will be looked up again the next time you play each song." action:@"Clear" handler:^{ [Lyrics clearCache]; }]; }),
    Action(@"Remove all downloads", nil, ^(SettingsVC *vc) {
      Downloads *d = [Downloads shared]; if (!d.tracks.count && !d.pending.count && !d.failed.count) return;
      [vc confirm:@"Remove all downloads?" message:@"Every downloaded song is deleted from this iPod. Your songs on Jellyfin aren't touched." action:@"Remove All" handler:^{ [[Downloads shared] removeAll]; }]; }),
  ]}];

  [secs addObject:@{@"title": @"Listening", @"rows": @[
    Nav(@"Listening stats", nil, ^(SettingsVC *vc) { [vc.navigationController pushViewController:[StatsVC new] animated:YES]; }),
    Action(@"Reset listening stats", nil, ^(SettingsVC *vc) {
      [vc confirm:@"Reset listening stats?" message:@"Play counts and listening time will be erased. This can't be undone." action:@"Reset" handler:^{ [[Stats shared] reset]; }]; }),
  ]}];

  SRow *gh = Nav(@"GitHub", @"github.com/txkex", ^(SettingsVC *vc) { OpenLink(@"https://github.com/txkex"); }); gh.image = AboutLogo(0);
  SRow *web = Nav(@"Website", @"tyke.lol", ^(SettingsVC *vc) { OpenLink(@"https://tyke.lol/"); }); web.image = AboutLogo(1);
  [secs addObject:@{@"title": @"About", @"rows": @[gh, web]}];
  return secs;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return _secs.count; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return [_secs[s][@"rows"] count]; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return _secs[s][@"title"]; }
- (NSString *)tableView:(UITableView *)tv titleForFooterInSection:(NSInteger)s { return _secs[s][@"footer"]; }
- (void)tableView:(UITableView *)tv willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s { StyleHeaders(v); }
- (void)tableView:(UITableView *)tv willDisplayFooterView:(UIView *)v forSection:(NSInteger)s { StyleHeaders(v); }
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  SRow *r = _secs[ip.section][@"rows"][ip.row];
  UITableViewCell *c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil]; StyleCell(c);
  c.textLabel.text = r.text; c.detailTextLabel.text = r.detail; c.imageView.image = r.image;
  if (r.action) c.textLabel.textColor = ACCENT;
  if (r.nav) c.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
  if (r.key) {
    UISwitch *sw = [UISwitch new]; sw.on = [Settings boolFor:r.key]; sw.onTintColor = ACCENT; sw.accessibilityIdentifier = r.key;
    [sw addTarget:self action:@selector(switched:) forControlEvents:UIControlEventValueChanged];
    c.accessoryView = sw;
  }
  if (!r.tap) c.selectionStyle = UITableViewCellSelectionStyleNone;
  return c;
}
- (void)switched:(UISwitch *)sw { [Settings setBool:sw.on for:sw.accessibilityIdentifier]; }
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  SRow *r = _secs[ip.section][@"rows"][ip.row];
  if (r.tap) r.tap(self);
}

- (void)pick:(NSString *)title options:(NSArray<NSString *> *)opts current:(NSInteger)cur key:(NSString *)key {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleActionSheet];
  for (NSUInteger i = 0; i < opts.count; i++) {
    NSString *t = ((NSInteger)i == cur) ? [opts[i] stringByAppendingString:@" ✓"] : opts[i];
    [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [Settings setInt:(NSInteger)i for:key]; }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
// Jellyfin or Both needs an account first: sign in, then switch.
- (void)pickSource {
  NSArray *opts = @[@"On this iPod", @"Jellyfin", @"Both, combined"]; NSInteger cur = [Settings intFor:@"source"];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Music source" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
  for (NSUInteger i = 0; i < opts.count; i++) {
    NSString *t = ((NSInteger)i == cur) ? [opts[i] stringByAppendingString:@" ✓"] : opts[i];
    [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
      if (i != 0 && ![Jellyfin shared].loggedIn) [[Library shared] signInFrom:self done:^(BOOL ok) { if (ok) [Settings setInt:(NSInteger)i for:@"source"]; }];
      else [Settings setInt:(NSInteger)i for:@"source"];
    }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)crossfade { // stored as seconds, so each choice maps to its value
  NSArray<NSNumber *> *secs = @[@0, @2, @4, @6, @8, @10, @12]; NSInteger cur = [Settings intFor:@"crossfade"];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Crossfade" message:@"Songs blend into each other. While it's on, it takes the place of gapless playback." preferredStyle:UIAlertControllerStyleActionSheet];
  for (NSNumber *n in secs) {
    NSString *t = n.integerValue ? [NSString stringWithFormat:@"%@ seconds", n] : @"Off";
    if (n.integerValue == cur) t = [t stringByAppendingString:@" ✓"];
    [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [Settings setInt:n.integerValue for:@"crossfade"]; }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)confirm:(NSString *)title message:(NSString *)msg action:(NSString *)btn handler:(void (^)(void))h {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [a addAction:[UIAlertAction actionWithTitle:btn style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { h(); }]];
  [self presentViewController:a animated:YES completion:nil];
}

@end
