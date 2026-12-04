// ThemeFX.m: everything a theme does beyond the basic colors in Settings.m.
//
// ThemeSpec() (Settings.m) holds the colors, corner radius and bar colors. FXSpec() below holds the rest, in the same order as
// +[Theme names]: the typeface, the background artwork, how rows and separators look, the mini player's surface, and an optional
// frame around the whole screen. To add a theme, add an entry to both lists (always at the end).
//
// FXSpec keys (all optional):
//   font / fontMid / fontBold / fontLight   PostScript font names for regular, medium, semibold+ and light text. No "font" = system font.
//   fscale        size multiplier (some faces run small or wide)
//   bg            artwork name drawn by RenderBG: plain glow fade aero outrun brushed bliss dots scan wood wave corner
//                 terminal checker haze noise chrome aurora rain stars tape moon petals rays
//   tint, tint2   colors that artwork uses
//   cell          fill behind every row (keeps text readable on busy artwork)
//   sel, sep      row highlight color and separator color
//   mini          mini player surface: blur (default) flat gloss bevel sunken
//   miniFill, miniFill2, miniEdge, miniEdgeW, miniTop, miniHi, miniLo, miniHi2, miniLo2   colors for that surface
//   frame, frameW color and width of a border drawn around the whole window
#import "Common.h"
#import <objc/runtime.h>

#define K(r, g, b, a) [UIColor colorWithRed:(r) green:(g) blue:(b) alpha:(a)]

static NSDictionary *FXSpecAt(NSInteger index) {
  static NSArray<NSDictionary *> *specs; static dispatch_once_t once;
  dispatch_once(&once, ^{
    specs = @[
      // 0 Utopia: the glow of the app icon, pink into purple
      @{@"bg": @"glow", @"tint": K(.98, .27, .42, .30), @"tint2": K(.45, .18, .85, .32)},

      // 1 Spotify: rounded geometric type, a green wash fading into black, a dark grey mini player
      @{@"font": @"AvenirNext-Regular", @"fontMid": @"AvenirNext-Medium", @"fontBold": @"AvenirNext-Bold",
        @"bg": @"fade", @"tint": K(.10, .30, .17, 1),
        @"mini": @"flat", @"miniFill": K(.18, .18, .18, .98)},

      // 2 Apple Music: system type on pure black, translucent mini player
      @{@"bg": @"plain"},

      // 3 Amazon Music: navy fading to teal, a thin cyan line on the mini player
      @{@"font": @"HelveticaNeue", @"fontMid": @"HelveticaNeue-Medium", @"fontBold": @"HelveticaNeue-Bold", @"fontLight": @"HelveticaNeue-Light",
        @"bg": @"fade", @"tint": K(0, .22, .32, 1),
        @"mini": @"flat", @"miniFill": K(.06, .12, .18, .98), @"miniTop": K(.145, .82, .855, 1)},

      // 4 Frutiger Aero: humanist type, sky with bokeh and a grass bank, glass rows, a glossy gel mini player
      @{@"font": @"Optima-Regular", @"fontBold": @"Optima-Bold", @"fscale": @1.03,
        @"bg": @"aero", @"cell": K(1, 1, 1, .10), @"sel": K(1, 1, 1, .28), @"sep": K(1, 1, 1, .22),
        @"mini": @"gloss", @"miniFill": K(.12, .58, .88, .96), @"miniFill2": K(.02, .30, .55, .96), @"miniEdge": K(1, 1, 1, .6)},

      // 5 Windows 95: Arial, flat teal desktop, a raised navy title-bar panel with the classic bevel
      @{@"font": @"ArialMT", @"fontBold": @"Arial-BoldMT", @"fscale": @.96,
        @"bg": @"plain", @"sel": K(0, 0, .5, 1), @"sep": K(0, .32, .32, 1),
        @"mini": @"bevel", @"miniFill": K(0, 0, .5, 1), @"miniHi": K(1, 1, 1, 1), @"miniLo": K(0, 0, 0, 1), @"miniHi2": K(.75, .75, .75, 1), @"miniLo2": K(.5, .5, .5, 1)},

      // 6 Vaporwave: Futura, a striped sunset over a neon grid, dark neon-edged mini player
      @{@"font": @"Futura-Medium", @"fontBold": @"Futura-Bold",
        @"bg": @"outrun", @"tint": K(0, .85, 1, .55), @"cell": K(0, 0, 0, .30), @"sel": K(1, .44, .81, .30), @"sep": K(0, .85, 1, .30),
        @"mini": @"flat", @"miniFill": K(.07, .02, .14, .94), @"miniEdge": K(0, .85, 1, .9)},

      // 7 SoundCloud: condensed bold titles, a faint waveform, an orange line on the mini player
      @{@"font": @"HelveticaNeue", @"fontMid": @"HelveticaNeue-Medium", @"fontBold": @"HelveticaNeue-CondensedBold",
        @"bg": @"wave", @"tint": K(1, .33, 0, 1),
        @"mini": @"flat", @"miniFill": K(.14, .14, .15, .98), @"miniTop": K(1, .33, 0, 1)},

      // 8 Pandora: blue wash, glossy blue mini player
      @{@"font": @"AvenirNext-Regular", @"fontMid": @"AvenirNext-Medium", @"fontBold": @"AvenirNext-DemiBold",
        @"bg": @"fade", @"tint": K(.10, .22, .60, 1),
        @"mini": @"gloss", @"miniFill": K(.14, .28, .70, .98), @"miniFill2": K(.07, .16, .46, .98)},

      // 9 Winamp: monospaced type, brushed slate metal, black playlist rows, a sunken LCD panel
      @{@"font": @"Menlo-Regular", @"fontBold": @"Menlo-Bold", @"fscale": @.9,
        @"bg": @"brushed", @"tint": K(.26, .26, .31, 1), @"tint2": K(.10, .10, .13, 1),
        @"cell": K(0, 0, 0, .45), @"sel": K(0, .2, .8, .7), @"sep": K(.3, .95, .2, .18),
        @"mini": @"sunken", @"miniFill": K(.02, .05, .02, 1), @"miniHi": K(1, 1, 1, .32), @"miniLo": K(0, 0, 0, .9), @"miniHi2": K(1, 1, 1, .12), @"miniLo2": K(0, 0, 0, .5)},

      // 10 Windows XP: Trebuchet, the Bliss sky and hill, a glossy Luna blue mini player
      @{@"font": @"TrebuchetMS", @"fontBold": @"TrebuchetMS-Bold",
        @"bg": @"bliss", @"cell": K(0, 0, 0, .20), @"sel": K(.2, .5, 1, .55), @"sep": K(1, 1, 1, .18),
        @"mini": @"gloss", @"miniFill": K(.20, .48, .98, 1), @"miniFill2": K(0, .25, .80, 1), @"miniEdge": K(0, 0, .55, 1)},

      // 11 iTunes: Verdana (the closest thing to Lucida Grande on iOS), brushed aluminium, an Aqua gel pill
      @{@"font": @"Verdana", @"fontBold": @"Verdana-Bold", @"fscale": @.94,
        @"bg": @"brushed", @"tint": K(.34, .35, .38, 1), @"tint2": K(.21, .22, .24, 1),
        @"sel": K(.35, .72, 1, .45), @"sep": K(0, 0, 0, .30),
        @"mini": @"gloss", @"miniFill": K(.50, .80, 1, 1), @"miniFill2": K(.08, .42, .88, 1), @"miniEdge": K(1, 1, 1, .45)},

      // 12 Zune: light Metro type, black with a magenta glow, no separators, a flat magenta tile
      @{@"font": @"HelveticaNeue-Light", @"fontMid": @"HelveticaNeue", @"fontBold": @"HelveticaNeue-Medium",
        @"bg": @"corner", @"tint": K(.97, .05, .58, .40), @"sel": K(.97, .05, .58, .35), @"sep": UIColor.clearColor,
        @"mini": @"flat", @"miniFill": K(.97, .05, .58, 1)},

      // 13 Game Boy: Courier, an LCD pixel grid, a dark-green bezel around the screen
      @{@"font": @"CourierNewPSMT", @"fontMid": @"CourierNewPS-BoldMT", @"fontBold": @"CourierNewPS-BoldMT",
        @"bg": @"dots", @"tint": K(.03, .14, .03, .30), @"cell": K(.06, .22, .06, .18), @"sel": K(.72, .86, .18, .35), @"sep": K(.06, .22, .06, .85),
        @"mini": @"flat", @"miniFill": K(.06, .22, .06, 1), @"miniEdge": K(.72, .86, .18, 1), @"miniEdgeW": @2,
        @"frame": K(.06, .22, .06, 1), @"frameW": @5},

      // 14 Commodore 64: monospace, scanlines and a CRT vignette, the light-blue border
      @{@"font": @"Menlo-Regular", @"fontBold": @"Menlo-Bold", @"fscale": @.9,
        @"bg": @"scan", @"sel": K(.63, .63, 1, .35), @"sep": K(.63, .63, 1, .30),
        @"mini": @"flat", @"miniFill": K(.17, .12, .42, 1), @"miniEdge": K(.63, .63, 1, 1), @"miniEdgeW": @2,
        @"frame": K(.53, .49, .80, 1), @"frameW": @7},

      // 15 Hi-Fi Receiver: engraved Copperplate, walnut grain, a lit amber dial
      @{@"font": @"Copperplate", @"fontBold": @"Copperplate-Bold", @"fontLight": @"Copperplate-Light", @"fscale": @.95,
        @"bg": @"wood", @"tint": K(.22, .13, .08, 1), @"cell": K(0, 0, 0, .30), @"sel": K(1, .72, .28, .28), @"sep": K(1, .72, .28, .22),
        @"mini": @"flat", @"miniFill": K(.05, .03, .02, .96), @"miniEdge": K(1, .72, .28, .9)},

      // ---- v0.3 additions ----
      // 16 Terminal: green phosphor, falling glyph columns, a thin glowing screen edge
      @{@"font": @"Menlo-Regular", @"fontBold": @"Menlo-Bold", @"fscale": @.9,
        @"bg": @"terminal", @"tint": K(.2, 1, .35, .16), @"cell": K(0, 0, 0, .55), @"sel": K(.2, 1, .35, .25), @"sep": K(.2, 1, .35, .15),
        @"mini": @"sunken", @"miniFill": K(0, .05, .01, 1), @"miniHi": K(.2, 1, .35, .45), @"miniLo": K(0, 0, 0, 1), @"miniHi2": K(.2, 1, .35, .15), @"miniLo2": K(0, 0, 0, .6),
        @"frame": K(.2, 1, .35, .55), @"frameW": @2},

      // 17 Emo: condensed heavy type, a red glow over a fading checkerboard
      @{@"font": @"AvenirNextCondensed-Medium", @"fontMid": @"AvenirNextCondensed-DemiBold", @"fontBold": @"AvenirNextCondensed-Heavy", @"fscale": @1.04,
        @"bg": @"checker", @"tint": K(.9, .05, .2, .38), @"cell": K(0, 0, 0, .35), @"sel": K(.9, .05, .2, .35), @"sep": K(1, 1, 1, .08),
        @"mini": @"flat", @"miniFill": K(.06, .02, .03, .97), @"miniTop": K(.9, .05, .2, 1)},

      // 18 Shoegaze: light airy type, blurred pink and blue haze with film grain, a frosted mini player
      @{@"font": @"GillSans", @"fontLight": @"GillSans-Light", @"fontMid": @"GillSans", @"fontBold": @"GillSans-SemiBold", @"fscale": @1.05,
        @"bg": @"haze", @"tint": K(1, .55, .75, .34), @"tint2": K(.45, .6, 1, .34), @"cell": K(0, 0, 0, .18), @"sel": K(1, .62, .78, .25), @"sep": K(1, 1, 1, .1)},

      // 19 Sludge: condensed typewriter, heavy grain over a mud glow, a sunken panel
      @{@"font": @"AmericanTypewriter-Condensed", @"fontLight": @"AmericanTypewriter-CondensedLight", @"fontBold": @"AmericanTypewriter-CondensedBold", @"fscale": @1.02,
        @"bg": @"noise", @"tint": K(.30, .22, .08, .55), @"cell": K(0, 0, 0, .30), @"sel": K(.75, .62, .2, .25), @"sep": K(.75, .62, .2, .15),
        @"mini": @"sunken", @"miniFill": K(.07, .06, .04, 1), @"miniHi": K(1, .9, .6, .22), @"miniLo": K(0, 0, 0, .9)},

      // 20 Y2K Chrome: Futura, banded gunmetal chrome with a sheen, a glossy steel pill
      @{@"font": @"Futura-Medium", @"fontBold": @"Futura-Bold",
        @"bg": @"chrome", @"cell": K(0, 0, 0, .28), @"sel": K(.55, .85, 1, .3), @"sep": K(1, 1, 1, .18),
        @"mini": @"gloss", @"miniFill": K(.36, .46, .62, 1), @"miniFill2": K(.12, .16, .24, 1), @"miniEdge": K(.8, .9, 1, .7)},

      // 21 Aurora: Avenir, a night sky with green and violet curtains of light
      @{@"font": @"AvenirNext-Regular", @"fontMid": @"AvenirNext-Medium", @"fontBold": @"AvenirNext-DemiBold",
        @"bg": @"aurora", @"tint": K(.2, 1, .6, .42), @"tint2": K(.6, .3, 1, .36), @"cell": K(0, 0, 0, .25), @"sel": K(.3, 1, .7, .22), @"sep": K(1, 1, 1, .08)},

      // 22 Lo-Fi Rain: handwritten type, rain on a dark window, a warm lamp in the corner
      @{@"font": @"Noteworthy-Light", @"fontBold": @"Noteworthy-Bold",
        @"bg": @"rain", @"tint": K(.8, .88, 1, .16), @"tint2": K(1, .65, .35, .30), @"cell": K(0, 0, 0, .25), @"sel": K(1, .72, .45, .22), @"sep": K(1, 1, 1, .08),
        @"mini": @"flat", @"miniFill": K(.09, .10, .13, .96), @"miniTop": K(1, .72, .45, 1)},

      // 23 Cosmic: thin type, nebula glows and a field of stars
      @{@"font": @"HelveticaNeue-Light", @"fontMid": @"HelveticaNeue", @"fontBold": @"HelveticaNeue-Bold", @"fontLight": @"HelveticaNeue-Thin",
        @"bg": @"stars", @"tint": K(.55, .2, .9, .34), @"tint2": K(.1, .4, .9, .30), @"cell": K(0, 0, 0, .25), @"sel": K(.75, .5, 1, .25), @"sep": K(1, 1, 1, .08),
        @"mini": @"flat", @"miniFill": K(.05, .03, .12, .95), @"miniEdge": K(.75, .5, 1, .6)},

      // 24 Cassette: marker-pen label type, brown plastic with 70s stripes, a beveled deck
      @{@"font": @"MarkerFelt-Thin", @"fontBold": @"MarkerFelt-Wide",
        @"bg": @"tape", @"cell": K(0, 0, 0, .25), @"sel": K(1, .55, .15, .25), @"sep": K(1, .85, .6, .12),
        @"mini": @"bevel", @"miniFill": K(.24, .16, .10, 1), @"miniHi": K(1, .85, .6, .45), @"miniLo": K(0, 0, 0, .8), @"miniHi2": K(1, .85, .6, .15), @"miniLo2": K(0, 0, 0, .4)},

      // 25 Blood Moon: Baskerville, a red moon over black, fog along the bottom
      @{@"font": @"Baskerville", @"fontMid": @"Baskerville-SemiBold", @"fontBold": @"Baskerville-Bold", @"fscale": @1.04,
        @"bg": @"moon", @"tint": K(.85, .18, .1, 1), @"cell": K(0, 0, 0, .30), @"sel": K(1, .2, .12, .25), @"sep": K(1, .3, .2, .1),
        @"mini": @"flat", @"miniFill": K(.08, .01, .01, .96), @"miniEdge": K(1, .2, .12, .5)},

      // 26 Sakura: Avenir, deep plum with drifting petals, a glossy pink pill
      @{@"font": @"Avenir-Book", @"fontMid": @"Avenir-Medium", @"fontBold": @"Avenir-Heavy", @"fontLight": @"Avenir-Light",
        @"bg": @"petals", @"tint": K(1, .72, .85, .5), @"cell": K(0, 0, 0, .18), @"sel": K(1, .6, .78, .25), @"sep": K(1, 1, 1, .1),
        @"mini": @"gloss", @"miniFill": K(.62, .22, .45, .97), @"miniFill2": K(.34, .10, .27, .97)},

      // 27 Deep Sea: Futura, light rays falling through teal water, bubbles
      @{@"font": @"Futura-Medium", @"fontBold": @"Futura-Bold",
        @"bg": @"rays", @"tint": K(.6, 1, 1, .09), @"cell": K(0, 0, 0, .22), @"sel": K(.2, .9, .85, .25), @"sep": K(1, 1, 1, .1)},
    ];
  });
  NSInteger i = MAX(0, MIN((NSInteger)specs.count - 1, index));
  return specs[i];
}
static NSDictionary *FXSpec(void) { return FXSpecAt([Theme index]); }

// Icon look per theme, by theme number: line weight, sharp corners, effect (glow / pixel) and the colored row tiles (grad / flat / gloss).
// Generated with dev/make_icons.py, which also draws a preview of every theme's icons.
static NSDictionary *IconSpec(void) {
  static NSArray<NSDictionary *> *specs; static dispatch_once_t once;
  dispatch_once(&once, ^{ specs = @[
    @{@"w": @1.0, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // Utopia
    @{@"w": @1.25, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // Spotify
    @{@"w": @0.8, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // Apple Music
    @{@"w": @1.0, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // Amazon Music
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"", @"tiles": @"gloss"}, // Frutiger Aero
    @{@"w": @1.0, @"sharp": @YES, @"fx": @"pixel", @"tiles": @"flat"}, // Windows 95
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Vaporwave
    @{@"w": @1.3, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // SoundCloud
    @{@"w": @1.0, @"sharp": @NO, @"fx": @"", @"tiles": @"gloss"}, // Pandora
    @{@"w": @1.0, @"sharp": @YES, @"fx": @"pixel", @"tiles": @"flat"}, // Winamp
    @{@"w": @1.1, @"sharp": @NO, @"fx": @"", @"tiles": @"gloss"}, // Windows XP
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"", @"tiles": @"gloss"}, // iTunes
    @{@"w": @0.7, @"sharp": @NO, @"fx": @"", @"tiles": @"flat"}, // Zune
    @{@"w": @1.0, @"sharp": @YES, @"fx": @"pixel", @"tiles": @"flat"}, // Game Boy
    @{@"w": @1.0, @"sharp": @YES, @"fx": @"pixel", @"tiles": @"flat"}, // Commodore 64
    @{@"w": @0.85, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Hi-Fi Receiver
    @{@"w": @1.0, @"sharp": @YES, @"fx": @"pixel", @"tiles": @"flat"}, // Terminal
    @{@"w": @1.1, @"sharp": @YES, @"fx": @"", @"tiles": @"flat"}, // Emo
    @{@"w": @0.75, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Shoegaze
    @{@"w": @1.35, @"sharp": @YES, @"fx": @"", @"tiles": @"flat"}, // Sludge
    @{@"w": @1.0, @"sharp": @NO, @"fx": @"", @"tiles": @"gloss"}, // Y2K Chrome
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Aurora
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // Lo-Fi Rain
    @{@"w": @0.7, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Cosmic
    @{@"w": @1.15, @"sharp": @YES, @"fx": @"", @"tiles": @"flat"}, // Cassette
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Blood Moon
    @{@"w": @0.8, @"sharp": @NO, @"fx": @"", @"tiles": @"gloss"}, // Sakura
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Deep Sea
  ]; });
  NSInteger i = [Theme index];
  return i >= 0 && i < (NSInteger)specs.count ? specs[i] : specs.firstObject;
}

#pragma mark - Drawing helpers

static inline CGFloat Rnd(uint32_t *s) { *s = *s * 1664525u + 1013904223u; return ((*s >> 8) & 0xFFFF) / 65535.0; }   // small repeatable random numbers, so artwork never changes between launches

static void LinearGrad(CGContextRef c, CGPoint a, CGPoint b, NSArray<UIColor *> *cols, const CGFloat *locs) {
  CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
  NSMutableArray *arr = [NSMutableArray array];
  for (UIColor *u in cols) [arr addObject:(__bridge id)u.CGColor];
  CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)arr, locs);
  CGContextDrawLinearGradient(c, g, a, b, kCGGradientDrawsBeforeStartLocation | kCGGradientDrawsAfterEndLocation);
  CGGradientRelease(g); CGColorSpaceRelease(cs);
}

// A glow: `inner` at the center, the same color fading to transparent at radius r0..r1.
static void Glow(CGContextRef c, CGPoint p, CGFloat r0, CGFloat r1, UIColor *inner) {
  CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
  NSArray *arr = @[(__bridge id)inner.CGColor, (__bridge id)[inner colorWithAlphaComponent:0].CGColor];
  CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)arr, NULL);
  CGContextDrawRadialGradient(c, g, p, r0, p, r1, kCGGradientDrawsAfterEndLocation);
  CGGradientRelease(g); CGColorSpaceRelease(cs);
}

// Film grain: n single-point specks, half light and half dark.
static void Grain(CGContextRef c, CGFloat W, CGFloat H, int n, CGFloat maxA, uint32_t seed) {
  uint32_t s = seed;
  for (int i = 0; i < n; i++) {
    CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H, a = Rnd(&s) * maxA;
    [(Rnd(&s) < .5 ? K(1, 1, 1, a) : K(0, 0, 0, a)) setFill];
    CGContextFillRect(c, CGRectMake(x, y, 1, 1));
  }
}

// Darkens the edges of the picture, like an old screen or a photo.
static void Vignette(CGContextRef c, CGFloat W, CGFloat H, CGFloat alpha) {
  CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
  NSArray *arr = @[(__bridge id)K(0, 0, 0, 0).CGColor, (__bridge id)K(0, 0, 0, alpha).CGColor];
  CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)arr, NULL);
  CGContextDrawRadialGradient(c, g, CGPointMake(W / 2, H / 2), W * .35, CGPointMake(W / 2, H / 2), hypot(W, H) / 2, kCGGradientDrawsAfterEndLocation);
  CGGradientRelease(g); CGColorSpaceRelease(cs);
}

// Small white dots of random size and brightness inside W x H.
static void Stars(CGContextRef c, CGFloat W, CGFloat H, int n, uint32_t seed) {
  uint32_t s = seed;
  for (int i = 0; i < n; i++) {
    CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H, r = .3 + Rnd(&s) * Rnd(&s) * 1.4, a = .25 + Rnd(&s) * .6;
    [K(1, 1, 1, a) setFill]; CGContextFillEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
  }
}

static UIColor *Fade(UIColor *col, CGFloat k) { return [col colorWithAlphaComponent:MIN(1, CGColorGetAlpha(col.CGColor) * k)]; }

#pragma mark - Background artwork

// Draws one screen-sized tile. It becomes a pattern color, so every view that uses BG gets the artwork.
static UIImage *RenderBG(NSString *style, NSDictionary *fx, UIColor *base, CGSize sz) {
  CGFloat W = sz.width, H = sz.height;
  UIGraphicsBeginImageContextWithOptions(sz, YES, 2);
  CGContextRef c = UIGraphicsGetCurrentContext();
  [base setFill]; CGContextFillRect(c, CGRectMake(0, 0, W, H));
  UIColor *tint = fx[@"tint"], *tint2 = fx[@"tint2"];

  if ([style isEqualToString:@"glow"]) {                      // Utopia: two soft glows, like the icon
    Glow(c, CGPointMake(0, 0), 0, W * 1.3, tint);
    Glow(c, CGPointMake(W, H * .12), 0, W * 1.1, tint2);

  } else if ([style isEqualToString:@"fade"]) {               // Spotify / Amazon / Pandora: a color wash that fades into the page
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H * .5), @[tint, base], NULL);

  } else if ([style isEqualToString:@"aero"]) {               // Frutiger Aero: sky, sun glare, bokeh, a bank of grass
    const CGFloat L[] = {0, .55, 1};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.02, .30, .54, 1), K(.06, .46, .74, 1), K(.03, .28, .48, 1)], L);
    Glow(c, CGPointMake(W * .85, H * .05), 0, W * .9, K(1, 1, 1, .42));
    uint32_t s = 7;
    for (int i = 0; i < 16; i++) {
      CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H * .72, r = 12 + Rnd(&s) * 44, a = .04 + Rnd(&s) * .08;
      CGRect bubble = CGRectMake(x - r, y - r, r * 2, r * 2);
      [K(1, 1, 1, a) setFill]; CGContextFillEllipseInRect(c, bubble);
      [K(1, 1, 1, a * 1.6) setStroke]; CGContextSetLineWidth(c, .8); CGContextStrokeEllipseInRect(c, bubble);
    }
    CGContextSaveGState(c);
    CGContextAddEllipseInRect(c, CGRectMake(-W * .4, H * .90, W * 1.8, H * .35)); CGContextClip(c);
    LinearGrad(c, CGPointMake(0, H * .90), CGPointMake(0, H * 1.08), @[K(.50, .88, .28, .75), K(.12, .45, .15, .75)], NULL);
    CGContextRestoreGState(c);

  } else if ([style isEqualToString:@"outrun"]) {             // Vaporwave: striped sun on the horizon, neon grid below
    CGFloat hz = H * .58;
    const CGFloat L[] = {0, .7, 1};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, hz), @[K(.07, .02, .17, 1), K(.30, .06, .42, 1), K(.82, .18, .58, 1)], L);
    LinearGrad(c, CGPointMake(0, hz), CGPointMake(0, H), @[K(.20, .03, .30, 1), K(.05, .01, .12, 1)], NULL);
    CGPoint sc = CGPointMake(W * .5, hz - W * .02); CGFloat sr = W * .30;
    CGContextSaveGState(c);
    CGContextAddEllipseInRect(c, CGRectMake(sc.x - sr, sc.y - sr, sr * 2, sr * 2)); CGContextClip(c);
    CGContextClipToRect(c, CGRectMake(0, 0, W, hz));
    LinearGrad(c, CGPointMake(0, sc.y - sr), CGPointMake(0, hz), @[K(1, .88, .38, 1), K(1, .30, .62, 1)], NULL);
    [K(.62, .12, .50, 1) setFill];
    for (int i = 0; i < 6; i++) CGContextFillRect(c, CGRectMake(sc.x - sr, sc.y + sr * (.08 + i * .16), sr * 2, 1.2 + i * 1.5));
    CGContextRestoreGState(c);
    [(tint ?: K(0, .85, 1, .5)) setStroke]; CGContextSetLineWidth(c, .8);
    for (int j = 1; j <= 10; j++) { CGFloat t = j / 10.0, y = hz + (H - hz) * t * t; CGContextMoveToPoint(c, 0, y); CGContextAddLineToPoint(c, W, y); }
    for (int i = -9; i <= 9; i++) { CGContextMoveToPoint(c, W / 2, hz); CGContextAddLineToPoint(c, W / 2 + i * W * .24, H); }
    CGContextStrokePath(c);

  } else if ([style isEqualToString:@"brushed"]) {            // Winamp / iTunes: brushed metal
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[tint, tint2], NULL);
    uint32_t s = 11;
    for (int i = 0; i < 700; i++) {
      CGFloat y = Rnd(&s) * H, x = Rnd(&s) * W, len = W * (.2 + .8 * Rnd(&s)), a = .02 + .05 * Rnd(&s);
      [(Rnd(&s) < .5 ? K(1, 1, 1, a) : K(0, 0, 0, a)) setFill];
      CGContextFillRect(c, CGRectMake(x, y, len, .5));
    }

  } else if ([style isEqualToString:@"bliss"]) {              // Windows XP: sky, clouds, the green hill
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.06, .22, .68, 1), K(.25, .55, .92, 1)], NULL);
    uint32_t s = 5;
    for (int i = 0; i < 6; i++) {
      CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H * .5, r = 36 + Rnd(&s) * 50;
      CGContextSaveGState(c);
      CGContextTranslateCTM(c, x, y); CGContextScaleCTM(c, 2.4, 1);
      Glow(c, CGPointZero, 0, r, K(1, 1, 1, .30));
      CGContextRestoreGState(c);
    }
    UIBezierPath *hill = [UIBezierPath bezierPath];
    [hill moveToPoint:CGPointMake(0, H * .86)];
    [hill addCurveToPoint:CGPointMake(W, H * .80) controlPoint1:CGPointMake(W * .30, H * .74) controlPoint2:CGPointMake(W * .70, H * .92)];
    [hill addLineToPoint:CGPointMake(W, H)]; [hill addLineToPoint:CGPointMake(0, H)]; [hill closePath];
    CGContextSaveGState(c);
    [hill addClip];
    LinearGrad(c, CGPointMake(0, H * .74), CGPointMake(0, H), @[K(.45, .72, .22, .95), K(.14, .42, .10, .95)], NULL);
    CGContextRestoreGState(c);

  } else if ([style isEqualToString:@"dots"]) {               // Game Boy: the LCD's pixel grid
    [tint setFill];
    for (CGFloat x = 0; x < W; x += 3) CGContextFillRect(c, CGRectMake(x, 0, .5, H));
    for (CGFloat y = 0; y < H; y += 3) CGContextFillRect(c, CGRectMake(0, y, W, .5));

  } else if ([style isEqualToString:@"scan"]) {               // Commodore 64: scanlines and a darkened edge
    [K(0, 0, 0, .12) setFill];
    for (CGFloat y = 0; y < H; y += 3) CGContextFillRect(c, CGRectMake(0, y, W, 1.2));
    Vignette(c, W, H, .38);

  } else if ([style isEqualToString:@"wood"]) {               // Hi-Fi receiver: walnut grain, darker at the top and bottom
    CGFloat br = 0, bg = 0, bb = 0, ba = 0; [tint getRed:&br green:&bg blue:&bb alpha:&ba];
    uint32_t s = 3;
    for (CGFloat y0 = 0; y0 < H; y0 += 48) {
      CGFloat phase = Rnd(&s) * 20;
      for (CGFloat x = 0; x < W; x += 1) {
        CGFloat n = .5 * sin(x * .31 + phase + 2 * sin(x * .047)) + .5 * sin(x * .13 + 1.7 + phase);
        CGFloat k = 1 + .22 * n + .06 * (Rnd(&s) - .5);
        [K(MIN(1, br * k), MIN(1, bg * k), MIN(1, bb * k), 1) setFill];
        CGContextFillRect(c, CGRectMake(x, y0, 1, 48));
      }
    }
    const CGFloat L[] = {0, .5, 1};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(0, 0, 0, .35), K(0, 0, 0, 0), K(0, 0, 0, .45)], L);

  } else if ([style isEqualToString:@"wave"]) {               // SoundCloud: a faint waveform along the bottom
    Glow(c, CGPointMake(W * .5, -H * .05), 0, W * 1.2, K(1, .33, 0, .16));
    uint32_t s = 9; CGFloat mid = H * .80;
    for (CGFloat x = 6; x < W; x += 5) {
      CGFloat n = fabs(sin(x * .045) * cos(x * .013 + 1)) * .6 + Rnd(&s) * .4, h = 6 + n * H * .09;
      [K(1, .33, 0, .10) setFill]; CGContextFillRect(c, CGRectMake(x, mid - h, 2.4, h * 2));
    }

  } else if ([style isEqualToString:@"corner"]) {             // Zune: black with a glow in the bottom corner
    Glow(c, CGPointMake(W, H), 0, W * 1.3, tint);

  } else if ([style isEqualToString:@"terminal"]) {           // Terminal: columns of glyphs, brightest at the bottom of each column, scanlines
    UIFont *f = [UIFont fontWithName:@"Menlo-Regular" size:11] ?: [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightRegular];
    NSString *glyphs = @"0123456789ABCDEF<>/{}[]=+*#$%&";
    uint32_t s = 21;
    for (CGFloat x = 3; x < W; x += 13) {
      int len = 4 + (int)(Rnd(&s) * 26); CGFloat y0 = -H * .2 + Rnd(&s) * H;
      for (int j = 0; j < len; j++) {
        CGFloat y = y0 + j * 14; if (y < -14 || y > H) continue;
        NSUInteger gi = (NSUInteger)(Rnd(&s) * glyphs.length) % glyphs.length;
        [[glyphs substringWithRange:NSMakeRange(gi, 1)] drawAtPoint:CGPointMake(x, y)
          withAttributes:@{NSFontAttributeName: f, NSForegroundColorAttributeName: Fade(tint, (j + 1.0) / len)}];
      }
    }
    [K(0, 0, 0, .25) setFill];
    for (CGFloat y = 0; y < H; y += 3) CGContextFillRect(c, CGRectMake(0, y, W, 1));
    Vignette(c, W, H, .5);

  } else if ([style isEqualToString:@"checker"]) {            // Emo: a red glow up top, a checkerboard fading in along the bottom
    Glow(c, CGPointMake(W * .5, -H * .08), 0, W * 1.15, tint);
    CGFloat sq = W / 10, top = H * .68;
    for (int r = 0; top + r * sq < H; r++) {
      CGFloat a = .02 + .07 * (r * sq) / (H - top);
      [K(1, 1, 1, a) setFill];
      for (int q = 0; q < 10; q++) if ((r + q) % 2 == 0) CGContextFillRect(c, CGRectMake(q * sq, top + r * sq, sq, sq));
    }
    Vignette(c, W, H, .45);

  } else if ([style isEqualToString:@"haze"]) {               // Shoegaze: big overlapping soft glows, then grain
    uint32_t s = 13;
    for (int i = 0; i < 6; i++) {
      CGPoint p = CGPointMake(Rnd(&s) * W, Rnd(&s) * H);
      Glow(c, p, 0, W * (.45 + Rnd(&s) * .5), (i % 2) ? tint : tint2);
    }
    Grain(c, W, H, 5000, .06, 17);

  } else if ([style isEqualToString:@"noise"]) {              // Sludge: a mud-colored swell from below, heavy grain, dark edges
    LinearGrad(c, CGPointMake(0, H * .4), CGPointMake(0, H), @[Fade(tint, 0), tint], NULL);
    Glow(c, CGPointMake(W * .2, H * 1.02), 0, W * .9, Fade(tint, .8));
    Grain(c, W, H, 12000, .12, 29);
    Vignette(c, W, H, .55);

  } else if ([style isEqualToString:@"chrome"]) {             // Y2K Chrome: banded gunmetal, one bright diagonal sheen
    const CGFloat L[] = {0, .18, .34, .5, .62, .8, 1};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(W * .25, H),
      @[K(.10, .12, .17, 1), K(.38, .44, .55, 1), K(.16, .19, .26, 1), K(.30, .36, .47, 1), K(.08, .10, .15, 1), K(.26, .31, .42, 1), K(.10, .12, .17, 1)], L);
    const CGFloat L3[] = {0, .5, 1};
    for (int i = 0; i < 2; i++) {
      CGContextSaveGState(c);
      CGContextTranslateCTM(c, W * .5, H * (.28 + i * .4)); CGContextRotateCTM(c, -.45);
      CGFloat t = 22 - i * 10;
      CGContextClipToRect(c, CGRectMake(-W * 1.5, -t, W * 3, t * 2));
      LinearGrad(c, CGPointMake(0, -t), CGPointMake(0, t), @[K(1, 1, 1, 0), K(1, 1, 1, .17 - i * .07), K(1, 1, 1, 0)], L3);
      CGContextRestoreGState(c);
    }

  } else if ([style isEqualToString:@"aurora"]) {             // Aurora: stars, then three wavy curtains of light
    Stars(c, W, H * .8, 120, 31);
    NSArray<UIColor *> *cols = @[tint, tint2, tint];
    for (int b = 0; b < 3; b++) {
      UIColor *col = cols[b];
      CGFloat y0 = H * (.10 + b * .10), amp = H * (.035 + .015 * b), ph = b * 1.9, band = H * (.18 - b * .035);
      UIBezierPath *p = [UIBezierPath bezierPath];
      for (CGFloat x = 0; x <= W + 4; x += 4) {
        CGFloat y = y0 + amp * sin(x / W * 5.0 + ph) + amp * .4 * sin(x / W * 13.0 + ph * 2);
        if (x == 0) [p moveToPoint:CGPointMake(x, y)]; else [p addLineToPoint:CGPointMake(x, y)];
      }
      for (CGFloat x = W + 4; x >= 0; x -= 4) [p addLineToPoint:CGPointMake(x, y0 + band + amp * .6 * sin(x / W * 4.0 + ph + 1))];
      [p closePath];
      CGContextSaveGState(c); [p addClip];
      LinearGrad(c, CGPointMake(0, y0 - amp), CGPointMake(0, y0 + band + amp), @[Fade(col, .15), col, Fade(col, 0)], (const CGFloat[]){0, .3, 1});
      CGContextRestoreGState(c);
      Glow(c, CGPointMake(W * (.3 + .2 * b), y0 + band * .4), 0, W * .7, Fade(col, .25));
    }

  } else if ([style isEqualToString:@"rain"]) {               // Lo-Fi Rain: a warm lamp glow, streaks of rain, a few drops on the glass
    Glow(c, CGPointMake(W * .92, H * .95), 0, W * .95, tint2);
    uint32_t s = 41;
    CGContextSetLineWidth(c, .7); CGContextSetLineCap(c, kCGLineCapRound);
    for (int i = 0; i < 280; i++) {
      CGFloat x = Rnd(&s) * (W + 60) - 30, y = Rnd(&s) * H, len = 10 + Rnd(&s) * 26;
      [Fade(tint, .4 + .6 * Rnd(&s)) setStroke];
      CGContextMoveToPoint(c, x, y); CGContextAddLineToPoint(c, x - len * .18, y + len); CGContextStrokePath(c);
    }
    for (int i = 0; i < 45; i++) {
      CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H, r = 1.5 + Rnd(&s) * 3.5;
      [K(1, 1, 1, .05) setFill]; CGContextFillEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
      [K(1, 1, 1, .14) setStroke]; CGContextSetLineWidth(c, .5); CGContextStrokeEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
    }

  } else if ([style isEqualToString:@"stars"]) {              // Cosmic: two nebula glows and a star field
    Glow(c, CGPointMake(W * .15, H * .22), 0, W * .95, tint);
    Glow(c, CGPointMake(W * .9, H * .62), 0, W * .85, tint2);
    Glow(c, CGPointMake(W * .45, H * .95), 0, W * .6, Fade(tint, .6));
    Stars(c, W, H, 300, 51);

  } else if ([style isEqualToString:@"tape"]) {               // Cassette: slanted 70s stripes over brown plastic, grain
    NSArray<UIColor *> *bands = @[K(.98, .78, .30, .55), K(.98, .55, .15, .55), K(.85, .30, .12, .55), K(.45, .16, .10, .55)];
    CGFloat h = H * .024;
    CGContextSaveGState(c);
    CGContextTranslateCTM(c, 0, H * .70); CGContextRotateCTM(c, -.12);
    for (NSUInteger i = 0; i < bands.count; i++) { [bands[i] setFill]; CGContextFillRect(c, CGRectMake(-W * .2, i * h * 1.2, W * 1.6, h)); }
    CGContextRestoreGState(c);
    Grain(c, W, H, 6000, .07, 61);
    Vignette(c, W, H, .4);

  } else if ([style isEqualToString:@"moon"]) {               // Blood Moon: stars, a red moon with craters, fog along the bottom
    Stars(c, W, H * .55, 80, 73);
    CGPoint m = CGPointMake(W * .74, H * .17); CGFloat r = W * .2;
    Glow(c, m, r * .9, W * 1.1, Fade(tint, .28));
    CGContextSaveGState(c);
    CGContextAddEllipseInRect(c, CGRectMake(m.x - r, m.y - r, r * 2, r * 2)); CGContextClip(c);
    LinearGrad(c, CGPointMake(m.x - r, m.y - r), CGPointMake(m.x + r, m.y + r), @[Fade(tint, .95), K(.35, .04, .03, .95)], NULL);
    uint32_t s = 71;
    for (int i = 0; i < 9; i++) {
      CGFloat cx = m.x + (Rnd(&s) - .5) * r * 1.6, cy = m.y + (Rnd(&s) - .5) * r * 1.6, cr = r * (.06 + Rnd(&s) * .16);
      [K(0, 0, 0, .16) setFill]; CGContextFillEllipseInRect(c, CGRectMake(cx - cr, cy - cr, cr * 2, cr * 2));
    }
    CGContextRestoreGState(c);
    LinearGrad(c, CGPointMake(0, H * .6), CGPointMake(0, H), @[K(.3, .02, .02, 0), K(.3, .02, .02, .35)], NULL);

  } else if ([style isEqualToString:@"petals"]) {             // Sakura: a soft light and drifting petals
    Glow(c, CGPointMake(W * .15, H * .06), 0, W, K(1, .7, .85, .22));
    uint32_t s = 81;
    for (int i = 0; i < 46; i++) {
      CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H, sz = 5 + Rnd(&s) * 9, rot = Rnd(&s) * M_PI * 2, a = .3 + Rnd(&s) * .9;
      CGContextSaveGState(c);
      CGContextTranslateCTM(c, x, y); CGContextRotateCTM(c, rot);
      UIBezierPath *p = [UIBezierPath bezierPath];
      [p moveToPoint:CGPointMake(-sz, 0)];
      [p addQuadCurveToPoint:CGPointMake(sz, 0) controlPoint:CGPointMake(0, -sz * .9)];
      [p addQuadCurveToPoint:CGPointMake(-sz, 0) controlPoint:CGPointMake(0, sz * .9)];
      [p closePath];
      [Fade(tint, MIN(1, a)) setFill]; [p fill];
      CGContextRestoreGState(c);
    }

  } else if ([style isEqualToString:@"rays"]) {               // Deep Sea: teal at the surface, dark below, light rays and bubbles
    const CGFloat L3[] = {0, .5, 1};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.04, .32, .42, 1), base, K(0, .04, .08, 1)], L3);
    uint32_t s = 91;
    for (int i = 0; i < 7; i++) {
      CGFloat x = Rnd(&s) * W * 1.2 - W * .1, w0 = 8 + Rnd(&s) * 30, spread = W * (.1 + Rnd(&s) * .3);
      UIBezierPath *p = [UIBezierPath bezierPath];
      [p moveToPoint:CGPointMake(x - w0 / 2, 0)]; [p addLineToPoint:CGPointMake(x + w0 / 2, 0)];
      [p addLineToPoint:CGPointMake(x + w0 / 2 + spread, H * .85)]; [p addLineToPoint:CGPointMake(x - w0 / 2 + spread * .6, H * .85)];
      [p closePath];
      CGContextSaveGState(c); [p addClip];
      LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H * .85), @[tint, Fade(tint, 0)], NULL);
      CGContextRestoreGState(c);
    }
    CGContextSetLineWidth(c, .7);
    for (int i = 0; i < 30; i++) {
      CGFloat x = Rnd(&s) * W, y = H * .3 + Rnd(&s) * H * .7, r = 1.5 + Rnd(&s) * 4;
      [K(1, 1, 1, .08 + Rnd(&s) * .12) setStroke]; CGContextStrokeEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
    }
  }

  UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
  UIGraphicsEndImageContext();
  return img;
}

#pragma mark - Mini player surface and window frame

// Draws the mini player's background: flat, glossy, or a 3D bevel.
@interface FXPanel : UIView
@property (nonatomic, copy) NSString *style;
@property (nonatomic, strong) NSDictionary *fx;
@property (nonatomic) CGFloat radius;
@end

static void Bevel(CGContextRef c, CGRect r, UIColor *hi, UIColor *lo) {
  [hi setFill];
  CGContextFillRect(c, CGRectMake(r.origin.x, r.origin.y, r.size.width, 1));
  CGContextFillRect(c, CGRectMake(r.origin.x, r.origin.y, 1, r.size.height));
  [lo setFill];
  CGContextFillRect(c, CGRectMake(r.origin.x, CGRectGetMaxY(r) - 1, r.size.width, 1));
  CGContextFillRect(c, CGRectMake(CGRectGetMaxX(r) - 1, r.origin.y, 1, r.size.height));
}

@implementation FXPanel
- (instancetype)initWithFrame:(CGRect)f {
  self = [super initWithFrame:f];
  self.backgroundColor = UIColor.clearColor; self.opaque = NO; self.userInteractionEnabled = NO;
  self.contentMode = UIViewContentModeRedraw;
  self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  return self;
}
- (void)drawRect:(CGRect)rect {
  CGContextRef c = UIGraphicsGetCurrentContext();
  CGRect b = self.bounds; NSDictionary *fx = self.fx; NSString *st = self.style;
  UIColor *fill = fx[@"miniFill"] ?: K(.1, .1, .1, 1);
  [fill setFill]; CGContextFillRect(c, b);

  if ([st isEqualToString:@"gloss"]) {                       // gel: a gradient, with a glass highlight over the top half
    UIColor *f2 = fx[@"miniFill2"] ?: fill;
    CGContextSaveGState(c);
    CGContextClipToRect(c, b);
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, b.size.height), @[fill, f2], NULL);
    CGRect hl = CGRectMake(0, 0, b.size.width, b.size.height * .5);
    CGContextClipToRect(c, hl);
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, hl.size.height), @[K(1, 1, 1, .38), K(1, 1, 1, .06)], NULL);
    CGContextRestoreGState(c);
  }
  if ([st isEqualToString:@"bevel"] || [st isEqualToString:@"sunken"]) {   // two 1pt rings, light and dark swapped for sunken
    UIColor *hi = fx[@"miniHi"] ?: K(1, 1, 1, .5), *lo = fx[@"miniLo"] ?: K(0, 0, 0, .5);
    UIColor *hi2 = fx[@"miniHi2"] ?: hi, *lo2 = fx[@"miniLo2"] ?: lo;
    if ([st isEqualToString:@"sunken"]) { UIColor *t = hi; hi = lo; lo = t; t = hi2; hi2 = lo2; lo2 = t; }
    Bevel(c, b, hi, lo);
    Bevel(c, CGRectInset(b, 1, 1), hi2, lo2);
  }
  UIColor *top = fx[@"miniTop"];
  if (top) { [top setFill]; CGContextFillRect(c, CGRectMake(0, 0, b.size.width, 2)); }
  UIColor *edge = fx[@"miniEdge"];
  if (edge) {
    CGFloat w = [fx[@"miniEdgeW"] doubleValue]; if (w <= 0) w = 1;
    UIBezierPath *p = [UIBezierPath bezierPathWithRoundedRect:CGRectInset(b, w / 2, w / 2) cornerRadius:MAX(0, self.radius - w / 2)];
    p.lineWidth = w; [edge setStroke]; [p stroke];
  }
}
@end

// A border around the whole screen (Commodore 64, Game Boy). Never takes touches.
@interface FXFrame : UIView
@property (nonatomic, strong) UIColor *edgeColor;
@property (nonatomic) CGFloat edgeWidth;
@end
@implementation FXFrame
- (instancetype)initWithFrame:(CGRect)f {
  self = [super initWithFrame:f];
  self.backgroundColor = UIColor.clearColor; self.opaque = NO; self.userInteractionEnabled = NO;
  self.contentMode = UIViewContentModeRedraw;
  self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  return self;
}
- (void)drawRect:(CGRect)rect {
  CGContextRef c = UIGraphicsGetCurrentContext(); CGRect b = self.bounds; CGFloat w = self.edgeWidth;
  [self.edgeColor setFill];
  CGContextFillRect(c, CGRectMake(0, 0, b.size.width, w));
  CGContextFillRect(c, CGRectMake(0, b.size.height - w, b.size.width, w));
  CGContextFillRect(c, CGRectMake(0, 0, w, b.size.height));
  CGContextFillRect(c, CGRectMake(b.size.width - w, 0, w, b.size.height));
}
@end

#pragma mark - Live backgrounds: the motion on top of each theme's artwork

// All of this is Core Animation (layers, particle emitters and repeating animations): the GPU runs it without waking the app,
// and a screen that isn't showing costs nothing. It is off when Settings > Animated backgrounds is off, when Reduce Motion is on,
// and in Low Power Mode. Every theme gets its own motion, picked by its "bg" artwork name.

static UIImage *DrawImage(CGSize sz, CGFloat scale, void (^draw)(CGContextRef c)) {
  UIGraphicsBeginImageContextWithOptions(sz, NO, scale);
  draw(UIGraphicsGetCurrentContext());
  UIImage *img = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  return img;
}
// A soft round light. Small on purpose: the layer stretches it, and a glow has no detail to lose.
static UIImage *GlowImage(UIColor *col) {
  return DrawImage(CGSizeMake(128, 128), 1, ^(CGContextRef c) { Glow(c, CGPointMake(64, 64), 0, 64, col); });
}
static UIImage *DotImage(UIColor *col, CGFloat r) {
  return DrawImage(CGSizeMake(r * 2, r * 2), 0, ^(CGContextRef c) { [col setFill]; CGContextFillEllipseInRect(c, CGRectMake(0, 0, r * 2, r * 2)); });
}
static UIImage *BubbleImage(UIColor *col, CGFloat r) {
  return DrawImage(CGSizeMake(r * 2 + 2, r * 2 + 2), 0, ^(CGContextRef c) {
    CGRect b = CGRectMake(1, 1, r * 2, r * 2);
    [Fade(col, .25) setFill]; CGContextFillEllipseInRect(c, b);
    [col setStroke]; CGContextSetLineWidth(c, .8); CGContextStrokeEllipseInRect(c, b);
    [Fade(col, 1.6) setFill]; CGContextFillEllipseInRect(c, CGRectMake(1 + r * .5, 1 + r * .45, r * .45, r * .3));   // the glint
  });
}
static CGImageRef CG(UIImage *img) { return img.CGImage; }

static CABasicAnimation *Loop(NSString *key, id from, id to, CFTimeInterval dur, BOOL reverse) {
  CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:key];
  a.fromValue = from; a.toValue = to; a.duration = dur; a.autoreverses = reverse; a.repeatCount = HUGE_VALF;
  a.removedOnCompletion = NO; a.fillMode = kCAFillModeBoth;
  a.timingFunction = [CAMediaTimingFunction functionWithName:reverse ? kCAMediaTimingFunctionEaseInEaseOut : kCAMediaTimingFunctionLinear];
  return a;
}
static CAKeyframeAnimation *Keys(NSString *key, NSArray *values, NSArray *times, CFTimeInterval dur) {
  CAKeyframeAnimation *k = [CAKeyframeAnimation animationWithKeyPath:key];
  k.values = values; k.keyTimes = times; k.duration = dur; k.repeatCount = HUGE_VALF;
  k.removedOnCompletion = NO; k.fillMode = kCAFillModeBoth;
  return k;
}
static NSValue *P(CGFloat x, CGFloat y) { return [NSValue valueWithCGPoint:CGPointMake(x, y)]; }

// A soft light that wanders a little and breathes. sx stretches it sideways (clouds, fog).
static CALayer *Orb(CALayer *host, CGPoint p, CGFloat r, CGFloat sx, UIColor *col, CGVector drift, CFTimeInterval dur) {
  CALayer *l = [CALayer layer]; l.contents = (__bridge id)CG(GlowImage(col));
  l.bounds = CGRectMake(0, 0, r * 2 * sx, r * 2); l.position = p; [host addSublayer:l];
  if (drift.dx || drift.dy) [l addAnimation:Loop(@"position", P(p.x - drift.dx, p.y - drift.dy), P(p.x + drift.dx, p.y + drift.dy), dur, YES) forKey:@"drift"];
  [l addAnimation:Loop(@"opacity", @.5, @1, dur * .62, YES) forKey:@"breathe"];
  return l;
}
// Stars (or specks of light) that fade in and out on their own clocks.
static void Twinkles(CALayer *host, CGRect area, int n, UIColor *col, uint32_t seed) {
  uint32_t s = seed;
  for (int i = 0; i < n; i++) {
    CGFloat r = .6 + Rnd(&s) * Rnd(&s) * 1.6;
    CALayer *d = [CALayer layer]; d.bounds = CGRectMake(0, 0, r * 2, r * 2); d.cornerRadius = r; d.backgroundColor = col.CGColor;
    d.position = CGPointMake(CGRectGetMinX(area) + Rnd(&s) * area.size.width, CGRectGetMinY(area) + Rnd(&s) * area.size.height);
    d.opacity = 0; [host addSublayer:d];
    CABasicAnimation *a = Loop(@"opacity", @0, @(.5 + Rnd(&s) * .5), 1.2 + Rnd(&s) * 2.8, YES); a.timeOffset = Rnd(&s) * 6;
    [d addAnimation:a forKey:@"twinkle"];
  }
}
// A band of light that sweeps across every `every` seconds, like light catching metal or glass. angle tilts it.
static void Sheen(CALayer *host, CGSize sz, CGFloat alpha, CFTimeInterval every, CGFloat angle) {
  CGFloat d = hypot(sz.width, sz.height), w = MAX(40, sz.width * .3);
  CAGradientLayer *g = [CAGradientLayer layer];
  g.colors = @[(id)K(1, 1, 1, 0).CGColor, (id)K(1, 1, 1, alpha).CGColor, (id)K(1, 1, 1, 0).CGColor];
  g.startPoint = CGPointMake(0, .5); g.endPoint = CGPointMake(1, .5);
  g.bounds = CGRectMake(0, 0, w, d * 1.3); g.position = CGPointMake(-d * .5, sz.height / 2);
  g.transform = CATransform3DMakeRotation(angle, 0, 0, 1); [host addSublayer:g];
  CAKeyframeAnimation *k = Keys(@"position.x", @[@(-d * .5), @(-d * .5), @(sz.width + d * .5)], @[@0, @.62, @1], every);
  k.timingFunctions = @[[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionLinear], [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut]];
  [g addAnimation:k forKey:@"sweep"];
}
// A soft band that rolls down the screen, like an old monitor's refresh.
static void Roll(CALayer *host, CGSize sz, UIColor *col, CGFloat h, CFTimeInterval dur) {
  CAGradientLayer *g = [CAGradientLayer layer];
  g.colors = @[(id)Fade(col, 0).CGColor, (id)col.CGColor, (id)Fade(col, 0).CGColor];
  g.bounds = CGRectMake(0, 0, sz.width, h); g.position = CGPointMake(sz.width / 2, -h); [host addSublayer:g];
  [g addAnimation:Loop(@"position.y", @(-h), @(sz.height + h), dur, NO) forKey:@"roll"];
}
// Film grain that changes every few frames, like a projector. Three frames of noise, flipped through.
static void GrainFlicker(CALayer *host, CGSize sz, CGFloat maxA, int n) {
  NSMutableArray *frames = [NSMutableArray array];
  for (int f = 0; f < 3; f++) [frames addObject:(__bridge id)CG(DrawImage(sz, 1, ^(CGContextRef c) { Grain(c, sz.width, sz.height, n, maxA, 101 + f * 17); }))];
  CALayer *l = [CALayer layer]; l.frame = CGRectMake(0, 0, sz.width, sz.height); l.contents = frames[0]; [host addSublayer:l];
  CAKeyframeAnimation *k = Keys(@"contents", frames, nil, .24); k.calculationMode = kCAAnimationDiscrete;
  [l addAnimation:k forKey:@"grain"];
}
// A light that flickers like a bulb or an old dial lamp.
static void Flicker(CALayer *l, CFTimeInterval dur) {
  [l removeAnimationForKey:@"breathe"];
  [l addAnimation:Keys(@"opacity", @[@.85, @1, @.7, @.95, @.8, @1, @.9, @.85], @[@0, @.1, @.18, @.3, @.55, @.62, @.8, @1], dur) forKey:@"flicker"];
}
// A shooting star now and then.
static void ShootingStar(CALayer *host, CGSize sz, CFTimeInterval every) {
  CAGradientLayer *g = [CAGradientLayer layer];
  g.colors = @[(id)K(1, 1, 1, 0).CGColor, (id)K(1, 1, 1, .9).CGColor]; g.startPoint = CGPointMake(0, .5); g.endPoint = CGPointMake(1, .5);
  g.bounds = CGRectMake(0, 0, 70, 1.2); g.cornerRadius = .6; g.opacity = 0;
  CGPoint a = CGPointMake(sz.width * .95, sz.height * .06), b = CGPointMake(sz.width * .3, sz.height * .34);
  g.transform = CATransform3DMakeRotation(atan2(b.y - a.y, b.x - a.x), 0, 0, 1); [host addSublayer:g];   // bright end leads
  CAKeyframeAnimation *m = Keys(@"position", @[P(a.x, a.y), P(b.x, b.y), P(b.x, b.y)], @[@0, @.07, @1], every);
  CAKeyframeAnimation *o = Keys(@"opacity", @[@0, @1, @0, @0], @[@0, @.02, @.07, @1], every);
  [g addAnimation:m forKey:@"fly"]; [g addAnimation:o forKey:@"fade"];
}
static CAEmitterCell *Cell(UIImage *img, float birth, float life, CGFloat v, CGFloat vRange, CGFloat lon, CGFloat range) {
  CAEmitterCell *c = [CAEmitterCell emitterCell]; c.contents = (__bridge id)CG(img);
  c.birthRate = birth; c.lifetime = life; c.velocity = v; c.velocityRange = vRange; c.emissionLongitude = lon; c.emissionRange = range;
  return c;
}
// An emitter along a line across the width at height y, or over the whole area when y is NAN. Pre-filled so it doesn't start empty.
static CAEmitterLayer *Emitter(CALayer *host, CGSize sz, CGFloat y, NSArray<CAEmitterCell *> *cells, CFTimeInterval prefill) {
  CAEmitterLayer *e = [CAEmitterLayer layer]; e.frame = CGRectMake(0, 0, sz.width, sz.height);
  if (isnan(y)) { e.emitterShape = kCAEmitterLayerRectangle; e.emitterMode = kCAEmitterLayerSurface; e.emitterPosition = CGPointMake(sz.width / 2, sz.height / 2); e.emitterSize = sz; }
  else { e.emitterShape = kCAEmitterLayerLine; e.emitterPosition = CGPointMake(sz.width / 2, y); e.emitterSize = CGSizeMake(sz.width * 1.1, 1); }
  e.emitterCells = cells; e.beginTime = CACurrentMediaTime() - prefill; [host addSublayer:e];
  return e;
}

// Builds the motion for artwork `st` in a layer of size sz. overlay = drawn over the blurred cover in Now Playing, where only the
// light touches belong (no grids, bars or bands across the controls).
static void LiveFX(CALayer *L, NSString *st, NSDictionary *fx, CGSize sz, BOOL overlay) {
  CGFloat W = sz.width, H = sz.height;
  UIColor *tint = fx[@"tint"] ?: [Theme accent], *tint2 = fx[@"tint2"] ?: tint, *acc = [Theme accent];

  if ([st isEqualToString:@"miniSheen"]) {                    // the mini player: a glint across its surface now and then
    Sheen(L, sz, .13, 9, .35);

  } else if ([st isEqualToString:@"plain"]) {                 // plain themes: one faint light in the accent color, drifting
    if ([Theme radius] <= 0) return;                          // Windows 95 stays perfectly still
    Orb(L, CGPointMake(W * .2, H * .1), W * .8, 1, Fade(acc, .16), CGVectorMake(W * .15, H * .05), 14);

  } else if ([st isEqualToString:@"glow"]) {                  // Utopia: the two glows drift and breathe, specks of light rise
    Orb(L, CGPointMake(0, 0), W * 1.1, 1, Fade(tint, .7), CGVectorMake(W * .12, H * .06), 11);
    Orb(L, CGPointMake(W, H * .12), W * .95, 1, Fade(tint2, .7), CGVectorMake(W * .1, H * .08), 13);
    CAEmitterCell *c = Cell(DotImage(K(1, 1, 1, .5), 1.5), 1.2, 14, 14, 8, -M_PI_2, .5);
    c.scaleRange = .5; c.alphaRange = .4; c.alphaSpeed = -.035;
    Emitter(L, sz, H + 4, @[c], 14);

  } else if ([st isEqualToString:@"fade"]) {                  // Spotify / Amazon / Pandora: the color wash breathes
    Orb(L, CGPointMake(W * .5, 0), W * 1.05, 1.4, Fade(tint, .55), CGVectorMake(W * .14, H * .03), 10);

  } else if ([st isEqualToString:@"aero"]) {                  // Frutiger Aero: the sun glare pulses, bubbles float up
    Orb(L, CGPointMake(W * .85, H * .05), W * .8, 1, K(1, 1, 1, .3), CGVectorMake(W * .03, H * .02), 7);
    CAEmitterCell *c = Cell(BubbleImage(K(1, 1, 1, .35), 18), .7, 26, 22, 10, -M_PI_2, .25);
    c.scale = .7; c.scaleRange = .5; c.xAcceleration = 1.5;
    Emitter(L, sz, H + 40, @[c], 26);

  } else if ([st isEqualToString:@"outrun"]) {                // Vaporwave: the neon grid rolls toward you, the sun shimmers, stars blink
    CGFloat hz = H * .58;
    Orb(L, CGPointMake(W * .5, hz - W * .02), W * .5, 1, K(1, .35, .65, .35), CGVectorMake(0, 0), 4);
    Twinkles(L, CGRectMake(0, 0, W, hz * .7), 26, K(1, 1, 1, 1), 61);
    if (!overlay) for (int i = 0; i < 6; i++) {
      CALayer *line = [CALayer layer]; line.backgroundColor = Fade(tint, 1.5).CGColor;
      line.bounds = CGRectMake(0, 0, W, 1.4); line.position = CGPointMake(W / 2, hz); [L addSublayer:line];
      CABasicAnimation *y = Loop(@"position.y", @(hz), @(H + 2), 3, NO);
      y.timingFunction = [CAMediaTimingFunction functionWithControlPoints:.55 :0 :1 :1]; y.timeOffset = i * .5;
      CABasicAnimation *o = Loop(@"opacity", @0, @1, 3, NO); o.timeOffset = i * .5;
      [line addAnimation:y forKey:@"y"]; [line addAnimation:o forKey:@"o"];
    }

  } else if ([st isEqualToString:@"wave"]) {                  // SoundCloud: the waveform scrolls by and pulses
    Orb(L, CGPointMake(W * .5, -H * .05), W * 1.1, 1, K(1, .33, 0, .12), CGVectorMake(W * .08, 0), 9);
    if (overlay) return;
    CGFloat bh = H * .24; int nb = (int)(W / 5); CGFloat hs[400], *hp = hs; uint32_t s = 9;
    for (int i = 0; i < nb && i < 400; i++) { CGFloat t = i / (CGFloat)nb; hs[i] = 6 + (fabs(sin(t * M_PI * 6) * cos(t * M_PI * 2 + 1)) * .6 + Rnd(&s) * .4) * H * .09; }
    UIImage *bars = DrawImage(CGSizeMake(W * 2, bh), 0, ^(CGContextRef c) {
      [K(1, .33, 0, .13) setFill];
      for (int k = 0; k < 2; k++) for (int i = 0; i < nb && i < 400; i++) CGContextFillRect(c, CGRectMake(k * W + i * 5 + 1, bh / 2 - hp[i], 2.4, hp[i] * 2));
    });
    CALayer *l = [CALayer layer]; l.contents = (__bridge id)CG(bars); l.bounds = CGRectMake(0, 0, W * 2, bh); l.position = CGPointMake(W, H * .80); [L addSublayer:l];
    [l addAnimation:Loop(@"position.x", @(W), @0, 18, NO) forKey:@"scroll"];
    [l addAnimation:Loop(@"transform.scale.y", @.8, @1.15, .9, YES) forKey:@"pulse"];

  } else if ([st isEqualToString:@"brushed"]) {               // Winamp / iTunes: light glances off the metal
    Sheen(L, sz, .09, 8, .3);

  } else if ([st isEqualToString:@"bliss"]) {                 // Windows XP: clouds drift across the sky
    uint32_t s = 15;
    for (int i = 0; i < 5; i++) {
      CGFloat r = 34 + Rnd(&s) * 46, y = Rnd(&s) * H * .5, half = r * 2.4, dur = 55 + Rnd(&s) * 45;
      CALayer *cl = Orb(L, CGPointMake(-half, y), r, 2.4, K(1, 1, 1, .32), CGVectorMake(0, 0), 9 + i);
      CABasicAnimation *a = Loop(@"position.x", @(-half), @(W + half), dur, NO); a.timeOffset = Rnd(&s) * dur;
      [cl addAnimation:a forKey:@"drift"];
    }

  } else if ([st isEqualToString:@"corner"]) {                // Zune: the corner glow swells and fades
    Orb(L, CGPointMake(W, H), W * 1.2, 1, Fade(tint, .9), CGVectorMake(W * .06, H * .04), 6);
    Orb(L, CGPointMake(W * .1, H * .25), W * .5, 1, Fade(acc, .15), CGVectorMake(W * .1, H * .06), 12);

  } else if ([st isEqualToString:@"dots"]) {                  // Game Boy: a slow refresh band and a faint flicker of the LCD
    if (!overlay) Roll(L, sz, Fade(tint, 1.2), 70, 7);
    CALayer *lcd = [CALayer layer]; lcd.frame = CGRectMake(0, 0, W, H); lcd.backgroundColor = Fade(tint, .35).CGColor; [L addSublayer:lcd];
    [lcd addAnimation:Keys(@"opacity", @[@0, @.6, @0, @0, @.4, @0], @[@0, @.04, @.08, @.6, @.63, @.66], 5) forKey:@"flick"];

  } else if ([st isEqualToString:@"scan"]) {                  // Commodore 64: the picture rolls and flickers like a TV
    if (!overlay) Roll(L, sz, K(.63, .63, 1, .07), 110, 6);
    CALayer *tv = [CALayer layer]; tv.frame = CGRectMake(0, 0, W, H); tv.backgroundColor = K(0, 0, 0, .06).CGColor; [L addSublayer:tv];
    [tv addAnimation:Keys(@"opacity", @[@0, @1, @0, @.6, @0], @[@0, @.3, @.5, @.8, @1], .35) forKey:@"flick"];

  } else if ([st isEqualToString:@"wood"]) {                  // Hi-Fi receiver: the amber dial lamp glows and flickers
    Flicker(Orb(L, CGPointMake(W * .5, -H * .02), W * .75, 1.3, K(1, .72, .28, .22), CGVectorMake(0, 0), 6), 3.2);
    if (!overlay) Sheen(L, sz, .05, 11, .25);

  } else if ([st isEqualToString:@"terminal"]) {              // Terminal: columns of glyphs rain down the screen
    UIFont *f = [UIFont fontWithName:@"Menlo-Regular" size:11] ?: [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightRegular];
    NSString *glyphs = @"0123456789ABCDEF<>/{}[]=+*#$%&";
    UIColor *g = [tint colorWithAlphaComponent:.6];
    NSMutableArray *cells = [NSMutableArray array]; uint32_t s = 33;
    for (int k = 0; k < 6; k++) {
      int len = 6 + (int)(Rnd(&s) * 14);
      NSMutableArray *chars = [NSMutableArray array];
      for (int j = 0; j < len; j++) { NSUInteger gi = (NSUInteger)(Rnd(&s) * glyphs.length) % glyphs.length; [chars addObject:[glyphs substringWithRange:NSMakeRange(gi, 1)]]; }
      UIImage *col = DrawImage(CGSizeMake(10, len * 14), 0, ^(CGContextRef c) {
        for (int j = 0; j < len; j++) {
          UIColor *cc = j == len - 1 ? K(.8, 1, .85, .95) : Fade(g, (j + 1.0) / len);   // the newest glyph, at the bottom, is nearly white
          [chars[j] drawAtPoint:CGPointMake(0, j * 14) withAttributes:@{NSFontAttributeName: f, NSForegroundColorAttributeName: cc}];
        }
      });
      [cells addObject:Cell(col, .22, 16, 80, 45, M_PI_2, 0)];
    }
    Emitter(L, sz, -140, cells, 12);

  } else if ([st isEqualToString:@"checker"]) {               // Emo: the red glow beats like a heart, embers drift up
    CALayer *h = Orb(L, CGPointMake(W * .5, -H * .08), W * 1.1, 1.2, Fade(tint, .8), CGVectorMake(0, 0), 4);
    [h removeAnimationForKey:@"breathe"];
    [h addAnimation:Keys(@"opacity", @[@.35, @1, @.5, @.9, @.35, @.35], @[@0, @.07, @.15, @.24, @.5, @1], 2.2) forKey:@"beat"];
    CAEmitterCell *c = Cell(DotImage(K(1, .2, .25, .7), 1.6), 1.4, 12, 22, 12, -M_PI_2, .4);
    c.scaleRange = .6; c.alphaSpeed = -.06; c.xAcceleration = 2;
    Emitter(L, sz, H + 4, @[c], 12);

  } else if ([st isEqualToString:@"haze"]) {                  // Shoegaze: the pink and blue haze swirls slowly, the grain dances
    uint32_t s = 13;
    for (int i = 0; i < 4; i++) {
      CGPoint p = CGPointMake(Rnd(&s) * W, Rnd(&s) * H);
      Orb(L, p, W * (.45 + Rnd(&s) * .3), 1, Fade(i % 2 ? tint : tint2, .8), CGVectorMake(W * (.15 + Rnd(&s) * .15), H * (.06 + Rnd(&s) * .08)), 12 + i * 3);
    }
    GrainFlicker(L, sz, .07, 3000);

  } else if ([st isEqualToString:@"noise"]) {                 // Sludge: heavy grain churns, the mud glow swells from below
    Orb(L, CGPointMake(W * .2, H), W * .9, 1.3, Fade(tint, .6), CGVectorMake(W * .1, H * .03), 9);
    GrainFlicker(L, sz, .13, 6000);

  } else if ([st isEqualToString:@"chrome"]) {                // Y2K Chrome: a bright glint runs across the chrome
    Sheen(L, sz, .2, 5, -.45 + M_PI_2);
    if (!overlay) Sheen(L, sz, .08, 7, .4);

  } else if ([st isEqualToString:@"aurora"]) {                // Aurora: the curtains sway and brighten, stars twinkle
    Twinkles(L, CGRectMake(0, 0, W, H * .8), 30, K(1, 1, 1, 1), 31);
    NSArray<UIColor *> *cols = @[tint, tint2, tint];
    for (int b = 0; b < 3; b++) {
      UIColor *col = Fade(cols[b], .8);
      CGFloat y0 = H * (.10 + b * .10), amp = H * (.035 + .015 * b), ph = b * 1.9 + .7, band = H * (.18 - b * .035), X0 = -W * .25;
      UIImage *img = DrawImage(CGSizeMake(W * 1.5, y0 + band + amp * 2), 1, ^(CGContextRef c) {
        CGContextTranslateCTM(c, -X0, 0);
        UIBezierPath *p = [UIBezierPath bezierPath];
        for (CGFloat x = X0; x <= W - X0; x += 4) {
          CGFloat y = y0 + amp * sin(x / W * 5.0 + ph) + amp * .4 * sin(x / W * 13.0 + ph * 2);
          if (x == X0) [p moveToPoint:CGPointMake(x, y)]; else [p addLineToPoint:CGPointMake(x, y)];
        }
        for (CGFloat x = W - X0; x >= X0; x -= 4) [p addLineToPoint:CGPointMake(x, y0 + band + amp * .6 * sin(x / W * 4.0 + ph + 1))];
        [p closePath]; [p addClip];
        const CGFloat locs[] = {0, .3, 1};
        LinearGrad(c, CGPointMake(0, y0 - amp), CGPointMake(0, y0 + band + amp), @[Fade(col, .1), col, Fade(col, 0)], locs);
      });
      CALayer *l = [CALayer layer]; l.contents = (__bridge id)CG(img);
      l.anchorPoint = CGPointMake(.5, 0); l.bounds = CGRectMake(0, 0, img.size.width, img.size.height); l.position = CGPointMake(W / 2, 0);
      l.opacity = 0; [L addSublayer:l];
      CABasicAnimation *x = Loop(@"position.x", @(W / 2 - W * .12), @(W / 2 + W * .12), 10 + b * 3, YES); x.timeOffset = b * 4;
      CABasicAnimation *o = Loop(@"opacity", @.1, @.75, 5 + b * 2, YES); o.timeOffset = b * 2;
      CABasicAnimation *sy = Loop(@"transform.scale.y", @.9, @1.12, 7 + b, YES);
      [l addAnimation:x forKey:@"sway"]; [l addAnimation:o forKey:@"glow"]; [l addAnimation:sy forKey:@"stretch"];
    }

  } else if ([st isEqualToString:@"rain"]) {                  // Lo-Fi Rain: rain falls, drops slide down the glass, the lamp flickers
    Flicker(Orb(L, CGPointMake(W * .92, H * .95), W * .8, 1, Fade(tint2, .5), CGVectorMake(0, 0), 6), 4);
    UIImage *streak = DrawImage(CGSizeMake(6, 26), 0, ^(CGContextRef c) {
      CGContextSetLineWidth(c, .8); CGContextSetLineCap(c, kCGLineCapRound); [Fade(tint, 2.5) setStroke];
      CGContextMoveToPoint(c, 5, 1); CGContextAddLineToPoint(c, 1, 25); CGContextStrokePath(c);
    });
    CAEmitterCell *rain = Cell(streak, 26, 1.5, 520, 120, M_PI_2 + .16, .02); rain.scaleRange = .4; rain.alphaRange = .5;
    CAEmitterCell *drop = Cell(BubbleImage(K(1, 1, 1, .2), 3.5), .25, 18, 14, 10, M_PI_2, .05); drop.scaleRange = .5; drop.yAcceleration = 1.5; drop.alphaSpeed = -.05;
    Emitter(L, sz, -30, @[rain], 2);
    Emitter(L, sz, NAN, @[drop], 18);

  } else if ([st isEqualToString:@"stars"]) {                 // Cosmic: the nebulae breathe, stars twinkle, a shooting star now and then
    Orb(L, CGPointMake(W * .15, H * .22), W * .9, 1, Fade(tint, .7), CGVectorMake(W * .06, H * .04), 14);
    Orb(L, CGPointMake(W * .9, H * .62), W * .8, 1, Fade(tint2, .7), CGVectorMake(W * .06, H * .05), 17);
    Twinkles(L, CGRectMake(0, 0, W, H), 50, K(1, 1, 1, 1), 52);
    ShootingStar(L, sz, 9);

  } else if ([st isEqualToString:@"tape"]) {                  // Cassette: light glances off the plastic, dust floats in the air
    Sheen(L, sz, .07, 9, .3);
    CAEmitterCell *c = Cell(DotImage(K(1, .9, .7, .5), 1.2), 1.5, 12, 6, 5, -M_PI_2, M_PI);
    c.scaleRange = .5; c.alphaSpeed = -.04;
    Emitter(L, sz, NAN, @[c], 12);
    if (!overlay) GrainFlicker(L, sz, .05, 2500);

  } else if ([st isEqualToString:@"moon"]) {                  // Blood Moon: the moon's halo pulses, fog rolls along the bottom
    Orb(L, CGPointMake(W * .74, H * .17), W * .6, 1, Fade(tint, .35), CGVectorMake(0, 0), 5);
    Twinkles(L, CGRectMake(0, 0, W, H * .55), 18, K(1, .85, .8, 1), 74);
    uint32_t s = 75;
    for (int i = 0; i < 3; i++) {
      CGFloat y = H * (.82 + i * .07), r = H * .09;
      CALayer *fog = Orb(L, CGPointMake(W * .5, y), r, 3.2, K(.55, .08, .06, .3), CGVectorMake(W * (.25 + Rnd(&s) * .2), 0), 18 + i * 6);
      fog.timeOffset = i * 5;
    }

  } else if ([st isEqualToString:@"petals"]) {                // Sakura: petals fall, spinning and drifting on the wind
    Orb(L, CGPointMake(W * .15, H * .06), W * .9, 1, K(1, .7, .85, .2), CGVectorMake(W * .05, H * .03), 9);
    UIImage *petal = DrawImage(CGSizeMake(16, 16), 0, ^(CGContextRef c) {
      UIBezierPath *p = [UIBezierPath bezierPath];
      [p moveToPoint:CGPointMake(1, 8)];
      [p addQuadCurveToPoint:CGPointMake(15, 8) controlPoint:CGPointMake(8, 1)];
      [p addQuadCurveToPoint:CGPointMake(1, 8) controlPoint:CGPointMake(8, 15)];
      [Fade(tint, 1.6) setFill]; [p fill];
    });
    CAEmitterCell *c = Cell(petal, 1.6, 20, 34, 16, M_PI_2, .5);
    c.spin = .8; c.spinRange = 2.4; c.scale = .8; c.scaleRange = .4; c.xAcceleration = 5; c.alphaRange = .4;
    Emitter(L, sz, -12, @[c], 20);

  } else if ([st isEqualToString:@"rays"]) {                  // Deep Sea: the light rays sway, bubbles rise
    if (!overlay) {
      UIImage *rays = DrawImage(CGSizeMake(W * 1.4, H), 1, ^(CGContextRef c) {
        uint32_t s = 93; CGContextTranslateCTM(c, W * .2, 0);
        for (int i = 0; i < 6; i++) {
          CGFloat x = Rnd(&s) * W * 1.2 - W * .1, w0 = 8 + Rnd(&s) * 26, spread = W * (.1 + Rnd(&s) * .3);
          UIBezierPath *p = [UIBezierPath bezierPath];
          [p moveToPoint:CGPointMake(x - w0 / 2, 0)]; [p addLineToPoint:CGPointMake(x + w0 / 2, 0)];
          [p addLineToPoint:CGPointMake(x + w0 / 2 + spread, H * .85)]; [p addLineToPoint:CGPointMake(x - w0 / 2 + spread * .6, H * .85)];
          [p closePath];
          CGContextSaveGState(c); [p addClip];
          LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H * .85), @[Fade(tint, 1.4), Fade(tint, 0)], NULL);
          CGContextRestoreGState(c);
        }
      });
      CALayer *l = [CALayer layer]; l.contents = (__bridge id)CG(rays);
      l.anchorPoint = CGPointMake(.5, 0); l.bounds = CGRectMake(0, 0, W * 1.4, H); l.position = CGPointMake(W / 2, 0); [L addSublayer:l];
      [l addAnimation:Loop(@"transform.rotation.z", @(-.06), @.06, 11, YES) forKey:@"sway"];
      [l addAnimation:Loop(@"opacity", @.4, @1, 6, YES) forKey:@"shimmer"];
    }
    CAEmitterCell *c = Cell(BubbleImage(K(1, 1, 1, .35), 5), 1.3, 16, 55, 30, -M_PI_2, .12);
    c.scale = .7; c.scaleRange = .5; c.xAcceleration = 2; c.alphaSpeed = -.03;
    Emitter(L, sz, H + 10, @[c], 16);
  }
}

// The live background view: the theme's artwork (when it has one) with the moving layer on top. Builds its animation once it knows
// its size, again if the size changes, and again when the app comes back (iOS can drop animations while the app is away).
@interface FXLive : UIView
@property (nonatomic, copy) NSString *style; @property (nonatomic, strong) NSDictionary *fx; @property (nonatomic) BOOL overlay;
@end
@implementation FXLive { UIImageView *_iv; CALayer *_fxl; CGSize _built; }
- (instancetype)initWithImage:(UIImage *)img {
  if ((self = [super initWithFrame:UIScreen.mainScreen.bounds])) {
    self.userInteractionEnabled = NO; self.clipsToBounds = YES;
    if (img) {
      _iv = [[UIImageView alloc] initWithFrame:self.bounds]; _iv.image = img; _iv.contentMode = UIViewContentModeScaleAspectFill;
      _iv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight; [self addSubview:_iv];
    }
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(wake) name:UIApplicationWillEnterForegroundNotification object:nil];
  }
  return self;
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)wake { _built = CGSizeZero; [self setNeedsLayout]; }
- (void)layoutSubviews {
  [super layoutSubviews];
  CGSize sz = self.bounds.size;
  if (sz.width < 1 || sz.height < 1 || CGSizeEqualToSize(sz, _built)) return;
  _built = sz;
  [_fxl removeFromSuperlayer];
  _fxl = [CALayer layer]; _fxl.frame = self.bounds; _fxl.masksToBounds = YES;
  if (_iv) [self.layer insertSublayer:_fxl above:_iv.layer]; else [self.layer insertSublayer:_fxl atIndex:0];   // under any message shown on top
  [CATransaction begin]; [CATransaction setDisableActions:YES];
  LiveFX(_fxl, self.style ?: @"plain", self.fx ?: @{}, sz, self.overlay);
  [CATransaction commit];
}
@end

#pragma mark - Theme (FX)

@implementation Theme (FX)
+ (CGFloat)iconWeight { return [IconSpec()[@"w"] doubleValue] ?: 1; }
+ (BOOL)iconSharp { return [IconSpec()[@"sharp"] boolValue]; }
+ (NSString *)iconEffect { return IconSpec()[@"fx"] ?: @""; }
+ (NSString *)tileStyle { return IconSpec()[@"tiles"] ?: @"grad"; }

// The current theme's artwork, drawn once per theme (nil for themes with a plain background).
+ (UIImage *)artImage {
  static NSMutableDictionary<NSNumber *, id> *cache;
  if (!cache) cache = [NSMutableDictionary dictionary];
  NSNumber *key = @([self index]);
  id hit = cache[key]; if (hit) return hit == NSNull.null ? nil : hit;
  NSDictionary *fx = FXSpec(); NSString *style = fx[@"bg"];
  UIImage *img = nil;
  if (style.length && ![style isEqualToString:@"plain"]) img = RenderBG(style, fx, ThemeSpec()[@"bg"], UIScreen.mainScreen.bounds.size);
  cache[key] = img ?: NSNull.null; return img;
}

+ (UIColor *)backgroundColor {
  UIImage *img = [self artImage];
  return img ? [UIColor colorWithPatternImage:img] : ThemeSpec()[@"bg"];
}

// Moving backgrounds are on unless they're switched off in Settings, Reduce Motion is on, or the iPod is in Low Power Mode.
+ (BOOL)animates {
  if (![Settings boolFor:@"liveThemes"] || UIAccessibilityIsReduceMotionEnabled()) return NO;
  return !NSProcessInfo.processInfo.lowPowerModeEnabled;
}

+ (UIView *)backgroundView {
  UIImage *img = [self artImage];
  NSString *st = FXSpec()[@"bg"] ?: @"plain";
  if ([self animates] && (img || [self radius] > 0)) {   // the artwork with its motion on top (plain themes get a drifting light)
    FXLive *v = [[FXLive alloc] initWithImage:img]; v.style = st; v.fx = FXSpec(); return v;
  }
  if (!img) return nil;
  UIImageView *v = [[UIImageView alloc] initWithImage:img];
  v.contentMode = UIViewContentModeScaleAspectFill; v.clipsToBounds = YES;
  return v;
}

// Puts the theme background behind a table, with an optional message (an empty list) on top. A table that already has one
// keeps it, so the animation doesn't restart every time the list reloads.
+ (void)backdrop:(UITableView *)tv message:(UIView *)msg {
  UIView *bgv = tv.backgroundView;
  if (bgv.tag != 7710) { bgv = [self backgroundView]; bgv.tag = 7710; }
  for (UIView *v in [bgv.subviews copy]) if (v.tag == 7711) [v removeFromSuperview];
  if (msg) {
    msg.tag = 7711;
    if (bgv) { msg.frame = bgv.bounds; msg.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight; [bgv addSubview:msg]; }
    else bgv = msg;
  }
  if (tv.backgroundView != bgv) tv.backgroundView = bgv;
}

// The theme's motion alone, see-through, for Now Playing (over the blurred cover). nil when there's nothing to show.
+ (UIView *)liveOverlay {
  if (![self animates]) return nil;
  NSString *st = FXSpec()[@"bg"] ?: @"plain";
  if ([st isEqualToString:@"plain"] && [self radius] <= 0) return nil;
  FXLive *v = [[FXLive alloc] initWithImage:nil]; v.style = st; v.fx = FXSpec(); v.overlay = YES; v.alpha = .75;
  return v;
}

+ (UIColor *)cellFill { return FXSpec()[@"cell"] ?: UIColor.clearColor; }
+ (UIColor *)selection { return FXSpec()[@"sel"] ?: [UIColor colorWithWhite:1 alpha:.1]; }
+ (UIColor *)separator { return FXSpec()[@"sep"] ?: [UIColor colorWithWhite:1 alpha:.1]; }

// Returns nil for themes that keep the system typeface.
+ (UIFont *)fontSize:(CGFloat)size weight:(UIFontWeight)w {
  NSDictionary *fx = FXSpec(); NSString *name = fx[@"font"];
  if (!name) return nil;
  if (w >= UIFontWeightSemibold) name = fx[@"fontBold"] ?: name;
  else if (w >= UIFontWeightMedium) name = fx[@"fontMid"] ?: name;
  else if (w <= UIFontWeightLight) name = fx[@"fontLight"] ?: name;
  CGFloat k = [fx[@"fscale"] doubleValue]; if (k <= 0) k = 1;
  return [UIFont fontWithName:name size:size * k];
}

+ (void)dressNav:(UINavigationBar *)b {
  UIColor *bg = ThemeSpec()[@"navBG"];
  NSDictionary *title = @{NSForegroundColorAttributeName: UIColor.whiteColor, NSFontAttributeName: [UIFont boldSystemFontOfSize:17]};
  NSDictionary *large = @{NSForegroundColorAttributeName: UIColor.whiteColor, NSFontAttributeName: [UIFont boldSystemFontOfSize:34]};
  b.prefersLargeTitles = YES; b.barStyle = UIBarStyleBlack; b.tintColor = [self navTint];
  b.titleTextAttributes = title; b.largeTitleTextAttributes = large;
  if (!bg) return;
  b.translucent = NO; b.barTintColor = bg;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 130000
  if (@available(iOS 13.0, *)) {
    UINavigationBarAppearance *a = [UINavigationBarAppearance new]; [a configureWithOpaqueBackground];
    a.backgroundColor = bg; a.titleTextAttributes = title; a.largeTitleTextAttributes = large;
    b.standardAppearance = a; b.scrollEdgeAppearance = a; b.compactAppearance = a;
  }
#endif
}

+ (void)dressTabs:(UITabBar *)t {
  NSDictionary *s = ThemeSpec(); UIColor *bg = s[@"tabBG"], *tint = [self tabTint];
  t.barStyle = [s[@"lightTab"] boolValue] ? UIBarStyleDefault : UIBarStyleBlack; t.tintColor = tint;
  if (!bg) return;
  UIColor *off = s[@"tabOff"] ?: [UIColor colorWithWhite:1 alpha:.5];
  UIFont *tf = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
  t.translucent = NO; t.barTintColor = bg; t.unselectedItemTintColor = off;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 130000
  if (@available(iOS 13.0, *)) {
    UITabBarAppearance *a = [UITabBarAppearance new]; [a configureWithOpaqueBackground]; a.backgroundColor = bg;
    UITabBarItemAppearance *ia = a.stackedLayoutAppearance;
    ia.normal.iconColor = off; ia.normal.titleTextAttributes = @{NSForegroundColorAttributeName: off, NSFontAttributeName: tf};
    ia.selected.iconColor = tint; ia.selected.titleTextAttributes = @{NSForegroundColorAttributeName: tint, NSFontAttributeName: tf};
    t.standardAppearance = a;
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= 150000
    if (@available(iOS 15.0, *)) t.scrollEdgeAppearance = a;
#endif
  }
#endif
}

// Gives the mini player this theme's surface and corner radius. Safe to call more than once.
+ (void)dressMini:(UIVisualEffectView *)m {
  NSDictionary *fx = FXSpec(); NSString *st = fx[@"mini"] ?: @"blur";
  for (UIView *v in [m.contentView.subviews copy]) if (v.tag == 7701 || v.tag == 7703) [v removeFromSuperview];
  m.layer.cornerRadius = 14 * [self radius];
  if ([self animates]) {   // a glint runs across the surface now and then
    FXLive *sh = [[FXLive alloc] initWithImage:nil]; sh.frame = m.bounds; sh.style = @"miniSheen"; sh.tag = 7703;
    sh.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [m.contentView insertSubview:sh atIndex:0];
  }
  if ([st isEqualToString:@"blur"]) return;
  m.effect = nil;
  FXPanel *p = [[FXPanel alloc] initWithFrame:m.bounds];
  p.tag = 7701; p.style = st; p.fx = fx; p.radius = m.layer.cornerRadius;
  [m.contentView insertSubview:p atIndex:0];
}

// A tiny picture of the app in theme i: artwork, nav bar, a few rows, the mini player and the tab bar.
// Uses only the spec tables and Core Graphics, so the theme picker can draw these on a background queue.
+ (UIImage *)previewForTheme:(NSInteger)i size:(CGSize)sz {
  NSDictionary *fx = FXSpecAt(i), *ts = ThemeSpecAt(i);
  UIColor *base = ts[@"bg"], *acc = ts[@"accent"], *dim = ts[@"dim"];
  NSString *style = fx[@"bg"];
  UIImage *art = (style.length && ![style isEqualToString:@"plain"]) ? RenderBG(style, fx, base, CGSizeMake(320, 568)) : nil;
  UIGraphicsBeginImageContextWithOptions(sz, YES, 0);
  CGContextRef c = UIGraphicsGetCurrentContext();
  CGFloat W = sz.width, H = sz.height, bar = H * .13, rowH = H * .13;
  [base setFill]; CGContextFillRect(c, CGRectMake(0, 0, W, H));
  if (art) [art drawInRect:CGRectMake(0, 0, W, H)];
  UIColor *nav = ts[@"navBG"];
  if (nav) { [nav setFill]; CGContextFillRect(c, CGRectMake(0, 0, W, bar)); }
  [UIColor.whiteColor setFill]; CGContextFillRect(c, CGRectMake(W * .1, bar * .45, W * .45, 3));
  UIColor *cell = fx[@"cell"];
  for (int r = 0; r < 4; r++) {
    CGFloat y = bar + 5 + r * rowH;
    if (cell) { [cell setFill]; CGContextFillRect(c, CGRectMake(0, y - 2, W, rowH - 1)); }
    [K(1, 1, 1, .85) setFill]; CGContextFillRect(c, CGRectMake(W * .1, y + 1, W * (.5 + .12 * (r % 2)), 2.5));
    [(r == 1 ? acc : dim) setFill]; CGContextFillRect(c, CGRectMake(W * .1, y + 6, W * .35, 2));
  }
  CGFloat my = H - bar - H * .13;
  UIBezierPath *mp = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(3, my, W - 6, H * .1) cornerRadius:3 * [ts[@"radius"] doubleValue]];
  [(fx[@"miniFill"] ?: K(.16, .16, .18, .95)) setFill]; [mp fill];
  UIColor *edge = fx[@"miniEdge"] ?: fx[@"miniTop"];
  if (edge) { [edge setStroke]; mp.lineWidth = 1; [mp stroke]; }
  [acc setFill]; CGContextFillEllipseInRect(c, CGRectMake(W - 15, my + H * .05 - 4, 8, 8));
  [(ts[@"tabBG"] ?: K(.08, .08, .09, 1)) setFill]; CGContextFillRect(c, CGRectMake(0, H - bar, W, bar));
  UIColor *on = ts[@"tabTint"] ?: acc, *off = ts[@"tabOff"] ?: K(1, 1, 1, .5);
  for (int k = 0; k < 4; k++) { [(k == 0 ? on : off) setFill]; CGContextFillEllipseInRect(c, CGRectMake(W * (k + .5) / 4 - 3, H - bar * .62, 6, 6)); }
  UIColor *frame = fx[@"frame"];
  if (frame) { [frame setStroke]; CGContextSetLineWidth(c, 2); CGContextStrokeRect(c, CGRectInset(CGRectMake(0, 0, W, H), 1, 1)); }
  UIImage *img = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  return img;
}

// Adds (or removes) the border around the whole screen.
+ (void)dressWindow:(UIWindow *)w {
  [[w viewWithTag:7702] removeFromSuperview];
  NSDictionary *fx = FXSpec(); UIColor *col = fx[@"frame"];
  if (!col) return;
  FXFrame *f = [[FXFrame alloc] initWithFrame:w.bounds];
  f.tag = 7702; f.edgeColor = col; f.edgeWidth = [fx[@"frameW"] doubleValue];
  [w addSubview:f];
}

@end

#pragma mark - Typeface: make every system font request follow the theme

// The app asks UIKit for [UIFont systemFontOfSize:...] in dozens of places. Rather than touch each one, these three class methods are
// swapped for versions that ask the theme first. Themes without a "font" entry get the normal system font back.
// Only the app's own UI asks for themed fonts: never off the main thread, never before launch has finished,
// and never from inside a themed-font lookup (UIKit may ask for a system font while building another font).
static BOOL FXFontsReady, FXFontBusy;
void ThemeFontsEnable(void) { FXFontsReady = YES; }
static UIFont *FXThemeFont(CGFloat s, UIFontWeight w) {
  if (!FXFontsReady || FXFontBusy || s <= 0 || ![NSThread isMainThread]) return nil;
  FXFontBusy = YES;
  UIFont *f = [Theme fontSize:s weight:w];
  FXFontBusy = NO;
  return f;
}

@interface UIFont (ThemeFX) @end
@implementation UIFont (ThemeFX)
+ (UIFont *)fx_systemFontOfSize:(CGFloat)s weight:(UIFontWeight)w {
  UIFont *f = FXThemeFont(s, w);
  return f ?: [self fx_systemFontOfSize:s weight:w];   // after the swap this is the original implementation
}
+ (UIFont *)fx_systemFontOfSize:(CGFloat)s {
  UIFont *f = FXThemeFont(s, UIFontWeightRegular);
  return f ?: [self fx_systemFontOfSize:s];
}
+ (UIFont *)fx_boldSystemFontOfSize:(CGFloat)s {
  UIFont *f = FXThemeFont(s, UIFontWeightBold);
  return f ?: [self fx_boldSystemFontOfSize:s];
}
+ (void)load {
  Class meta = object_getClass([UIFont class]);
  SEL pairs[3][2] = {
    {@selector(systemFontOfSize:weight:), @selector(fx_systemFontOfSize:weight:)},
    {@selector(systemFontOfSize:), @selector(fx_systemFontOfSize:)},
    {@selector(boldSystemFontOfSize:), @selector(fx_boldSystemFontOfSize:)},
  };
  for (int i = 0; i < 3; i++) {
    Method a = class_getInstanceMethod(meta, pairs[i][0]), b = class_getInstanceMethod(meta, pairs[i][1]);
    if (a && b) method_exchangeImplementations(a, b);
  }
}
@end
