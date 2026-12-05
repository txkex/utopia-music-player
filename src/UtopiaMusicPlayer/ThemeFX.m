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
//                 terminal checker haze noise chrome aurora rain stars tape moon petals rays embers snow forest vinyl xmas spooky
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

      // 22 Lo-Fi Rain: handwritten type, rain on a dark window, a soft blue glow in the corner
      @{@"font": @"Noteworthy-Light", @"fontBold": @"Noteworthy-Bold",
        @"bg": @"rain", @"tint": K(.8, .88, 1, .16), @"tint2": K(.42, .5, 1, .24), @"cell": K(0, 0, 0, .25), @"sel": K(.6, .7, 1, .22), @"sep": K(1, 1, 1, .08),
        @"mini": @"flat", @"miniFill": K(.09, .10, .13, .96), @"miniTop": K(.66, .74, 1, 1)},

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

      // ---- v0.4 additions ----
      // 28 Ember: condensed Futura, a fire glowing below the screen, sparks rising and fading
      @{@"font": @"Futura-CondensedMedium", @"fontBold": @"Futura-CondensedExtraBold", @"fscale": @1.06,
        @"bg": @"embers", @"tint": K(1, .42, .1, .55), @"tint2": K(.85, .12, .05, .45), @"cell": K(0, 0, 0, .3), @"sel": K(1, .45, .12, .28), @"sep": K(1, .6, .3, .1),
        @"mini": @"flat", @"miniFill": K(.09, .04, .03, .97), @"miniTop": K(1, .45, .12, 1)},

      // 29 Snowfall: light Gothic type, a winter night, snow drifting down past the moon onto the hills
      @{@"font": @"AppleSDGothicNeo-Light", @"fontMid": @"AppleSDGothicNeo-Regular", @"fontBold": @"AppleSDGothicNeo-Bold", @"fontLight": @"AppleSDGothicNeo-Thin",
        @"bg": @"snow", @"tint": K(.85, .92, 1, .35), @"tint2": K(.4, .55, .9, .3), @"cell": K(0, 0, 0, .22), @"sel": K(.72, .86, 1, .22), @"sep": K(1, 1, 1, .1)},

      // 30 Fireflies: Georgia, pine trees against a green night sky, fireflies wandering and blinking
      @{@"font": @"Georgia", @"fontBold": @"Georgia-Bold", @"fscale": @.97,
        @"bg": @"forest", @"tint": K(.85, 1, .35, 1), @"tint2": K(.25, .55, .4, .35), @"cell": K(0, 0, 0, .25), @"sel": K(.85, 1, .35, .2), @"sep": K(1, 1, 1, .08),
        @"mini": @"flat", @"miniFill": K(.03, .08, .05, .96), @"miniEdge": K(.85, 1, .35, .45)},

      // 31 Vinyl: Didot, a record spinning under a warm lamp
      @{@"font": @"Didot", @"fontBold": @"Didot-Bold",
        @"bg": @"vinyl", @"tint": K(1, .78, .45, .22), @"cell": K(0, 0, 0, .3), @"sel": K(.95, .75, .35, .22), @"sep": K(1, .9, .7, .1),
        @"mini": @"flat", @"miniFill": K(.05, .045, .045, .97), @"miniEdge": K(.95, .75, .35, .6)},

      // 32 Christmas: Cochin, a moonlit night over snowy pines, a lit tree, snow falling, Santa crossing the moon
      @{@"font": @"Cochin", @"fontBold": @"Cochin-Bold", @"fscale": @1.06,
        @"bg": @"xmas", @"tint": K(1, .84, .45, 1), @"cell": K(0, 0, 0, .25), @"sel": K(.95, .32, .35, .25), @"sep": K(1, 1, 1, .08),
        @"mini": @"flat", @"miniFill": K(.04, .08, .14, .97), @"miniEdge": K(.95, .32, .35, .6)},

      // 33 Halloween: Copperplate, a harvest moon behind a dead tree, a graveyard, jack-o'-lanterns, bats and fog
      @{@"font": @"Copperplate", @"fontBold": @"Copperplate-Bold", @"fontLight": @"Copperplate-Light",
        @"bg": @"spooky", @"tint": K(1, .6, .15, 1), @"cell": K(0, 0, 0, .38), @"sel": K(1, .55, .1, .25), @"sep": K(1, .7, .4, .08),
        @"mini": @"flat", @"miniFill": K(.07, .03, .09, .97), @"miniTop": K(1, .55, .1, 1)},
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
    @{@"w": @1.1, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Ember
    @{@"w": @0.8, @"sharp": @NO, @"fx": @"", @"tiles": @"grad"}, // Snowfall
    @{@"w": @0.9, @"sharp": @NO, @"fx": @"glow", @"tiles": @"grad"}, // Fireflies
    @{@"w": @1.0, @"sharp": @NO, @"fx": @"", @"tiles": @"flat"}, // Vinyl
    @{@"w": @1.0, @"sharp": @NO, @"fx": @"glow", @"tiles": @"gloss"}, // Christmas
    @{@"w": @1.15, @"sharp": @YES, @"fx": @"glow", @"tiles": @"grad"}, // Halloween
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

// ---- Christmas and Halloween scenery. dev/theme-preview draws the same shapes in a browser, to try changes quickly. ----
#define PMV(x, y) CGContextMoveToPoint(c, (x), (y))
#define PLN(x, y) CGContextAddLineToPoint(c, (x), (y))
#define PQD(qx, qy, x, y) CGContextAddQuadCurveToPoint(c, (qx), (qy), (x), (y))
#define POV(x, y, w, h) CGContextAddEllipseInRect(c, CGRectMake((x), (y), (w), (h)))
static void FillWith(CGContextRef c, UIColor *col) { [col setFill]; CGContextFillPath(c); }
static void StrokeWith(CGContextRef c, UIColor *col, CGFloat w) {
  [col setStroke]; CGContextSetLineWidth(c, w); CGContextSetLineCap(c, kCGLineCapRound); CGContextSetLineJoin(c, kCGLineJoinRound); CGContextStrokePath(c);
}

// Christmas: the edges of the far ridge, the moonlit snowfield and the near drift.
static CGFloat XRidge(CGFloat x, CGFloat W, CGFloat H) { return H * .74 + 10 * sin(x / W * 1.6 * M_PI + .5) + 5 * sin(x / W * 5 * M_PI); }
static CGFloat XField(CGFloat x, CGFloat W, CGFloat H) { return H * .815 + 7 * sin(x / W * 1.3 * M_PI + 2.2); }
static CGFloat XDrift(CGFloat x, CGFloat W, CGFloat H) { return H * .9 + 6 * sin(x / W * 2.1 * M_PI + .7); }
// A snowy pine: ragged tiers, each with a rim of snow along its top edges (the tier drawn in snow, then again a little lower in green-black).
static void Pine(CGContextRef c, CGFloat x, CGFloat baseY, CGFloat h, UIColor *dark, UIColor *snow, uint32_t seed) {
  uint32_t s = seed; const int tiers = 7;
  for (int pass = 0; pass < 2; pass++) for (int t = 0; t < tiers; t++) {
    CGFloat f = t / (CGFloat)(tiers - 1), ty = baseY - h + h * f * .82, tw = h * (.05 + f * .27), th = h * (.2 + f * .06);
    CGFloat droop = th * .25, dy = pass ? 1.6 : 0, jit = (Rnd(&s) - .5) * tw * .12;
    PMV(x, ty + dy); PQD(x + tw * .5, ty + th * .45 + dy, x + tw + jit, ty + th + droop * .2 + dy);
    PLN(x + tw * .55, ty + th * .82 + dy); PLN(x + tw * .3, ty + th + dy * .5); PLN(x - tw * .3, ty + th + dy * .5); PLN(x - tw * .55, ty + th * .82 + dy);
    PLN(x - tw - jit, ty + th + droop * .2 + dy); PQD(x - tw * .5, ty + th * .45 + dy, x, ty + dy); CGContextClosePath(c);
    FillWith(c, pass ? dark : snow);
  }
  CGContextAddRect(c, CGRectMake(x - h * .025, baseY - h * .08, h * .05, h * .1)); FillWith(c, dark);
}
// The lights on the big tree: one string wound round it in a spiral, a bulb every few points along it, each a random color
// (never the same twice in a row). depth is 1 in front and falls toward 0 round the back; bulbs hidden behind the tree are left
// out. The string ends after a full sweep across the front, so the bottom row is complete. Fills up to 120; returns how many.
static int XmasLights(CGFloat W, CGFloat H, CGPoint *pts, CGFloat *depth, int *kinds) {
  CGFloat x = W * .2, baseY = H * .835, h = H * .3, top = baseY - h, turns = 5.33, along = 0, next = 0, px = 0, py = 0;
  uint32_t s = 311; int n = 0, k = 0;
  for (int i = 0; i <= 900 && n < 120; i++) {
    CGFloat u = .06 + .94 * i / 900.0, r = h * (.03 + u * .3) * .66, th = u * turns * 2 * M_PI;
    CGFloat lx = x + r * sin(th), ly = top + u * h * .95 + r * .16 * cos(th);
    if (i) along += hypot(lx - px, ly - py);
    px = lx; py = ly;
    if (along < next) continue;
    next = along + 8 + Rnd(&s) * 4;
    CGFloat d = (cos(th) + 1) / 2;
    if (d < .22) continue;
    k = (k + 1 + (int)floor(Rnd(&s) * 3)) % 4;
    CGFloat jx = (Rnd(&s) - .5) * 1.4, jy = (Rnd(&s) - .5) * 1.4;
    pts[n] = CGPointMake(lx + jx, ly + jy); depth[n] = d; kinds[n] = k; n++;
  }
  return n;
}
static UIColor *XmasLightColor(int k) {   // red, amber, green, blue
  switch (k) { case 0: return K(1, .28, .22, 1); case 1: return K(1, .68, .22, 1); case 2: return K(.3, .85, .42, 1); default: return K(.32, .55, 1, 1); }
}
static UIColor *BulbCore(UIColor *col) {   // the hot middle of a bulb: its color pushed toward white
  CGFloat r, g, b, a; [col getRed:&r green:&g blue:&b alpha:&a];
  return K(MIN(1, r + .45), MIN(1, g + .45), MIN(1, b + .45), a);
}

// Santa's sleigh and team in silhouette, 136 x 40 points, flying right. Frame 0: the reindeer's legs stretched out, 1: tucked in.
static void Reindeer(CGContextRef c, CGFloat x, CGFloat y, int f, BOOL rudolph) {
  UIColor *ink = K(.02, .035, .07, 1);
  POV(x - 7, y - 3.5, 14, 7); FillWith(c, ink);
  PMV(x + 3.5, y - 2); PLN(x + 9, y - 8.5); PLN(x + 11.5, y - 7.2); PLN(x + 7, y + .5); CGContextClosePath(c); FillWith(c, ink);
  POV(x + 9, y - 10, 6, 3); FillWith(c, ink);
  PMV(x - 6.5, y - 2.2); PLN(x - 9.5, y - 4.2); PLN(x - 7, y); CGContextClosePath(c); FillWith(c, ink);
  PMV(x + 10, y - 9.6); PQD(x + 8, y - 14, x + 4.5, y - 15.2);
  PMV(x + 8.4, y - 12.6); PLN(x + 9.6, y - 15.6);
  PMV(x + 6.6, y - 14.4); PLN(x + 6.2, y - 16.8);
  StrokeWith(c, ink, .8);
  if (f == 0) {
    PMV(x + 5, y + 2); PLN(x + 10, y + 4.5); PLN(x + 14, y + 5);
    PMV(x + 3.5, y + 2.5); PLN(x + 8, y + 6.5); PLN(x + 11.5, y + 7.5);
    PMV(x - 5, y + 2); PLN(x - 10, y + 4.5); PLN(x - 14.5, y + 6);
    PMV(x - 4, y + 2.5); PLN(x - 8.5, y + 6.5); PLN(x - 12, y + 9);
  } else {
    PMV(x + 5, y + 2); PLN(x + 7.5, y + 6.5); PLN(x + 4.5, y + 9);
    PMV(x + 3.5, y + 2.5); PLN(x + 5, y + 7.5); PLN(x + 2, y + 9.5);
    PMV(x - 5, y + 2); PLN(x - 2.5, y + 7); PLN(x - 6, y + 9.5);
    PMV(x - 4, y + 2.5); PLN(x - 1.5, y + 7.5); PLN(x - 4, y + 10);
  }
  StrokeWith(c, ink, 1.3);
  if (rudolph) { Glow(c, CGPointMake(x + 15, y - 8.6), 0, 6, K(1, .2, .15, .85)); POV(x + 13.8, y - 9.8, 2.4, 2.4); FillWith(c, K(1, .25, .2, 1)); }
}
static void SantaFrame(CGContextRef c, int f) {
  UIColor *ink = K(.02, .035, .07, 1);
  POV(7, 10, 15, 15); FillWith(c, ink);                                                    // the sack
  PMV(13, 11); PLN(15, 6); PLN(17, 11); CGContextClosePath(c); FillWith(c, ink);
  POV(19, 11, 14, 19); FillWith(c, ink);                                                   // Santa
  POV(24.5, 5.5, 8, 8); FillWith(c, ink);                                                  // his head
  PMV(24.5, 8); PLN(32.5, 7.2); PQD(30, 1, 22, 2.4); PQD(24.5, 4.5, 24.5, 8); CGContextClosePath(c); FillWith(c, ink);   // hat
  POV(20.4, .8, 3.2, 3.2); FillWith(c, ink);
  PMV(4, 17); PLN(8, 29); PLN(42, 29);                                                     // the sleigh, curling up at the front
  PQD(50, 28.5, 52, 21); PQD(53, 15.5, 58, 16.5); PQD(54.5, 18, 55.5, 22);
  PQD(54, 33, 43, 34); PLN(10, 34); PQD(3.5, 33, 3, 24); PQD(2.5, 17, 4, 17); CGContextClosePath(c); FillWith(c, ink);
  PMV(30, 16); PLN(38, 14); StrokeWith(c, ink, 2.2);                                       // his arm, holding the reins
  PMV(13, 34); PLN(13, 38.5); PMV(37, 34); PLN(37, 38.5); PMV(2, 38.5); PLN(46, 38.5); PQD(56, 38.5, 57, 32); StrokeWith(c, ink, 1.5);
  const CGFloat xs[] = {70, 88, 106, 124}, ys[] = {24, 22.8, 21.6, 20.4};
  PMV(38, 14); PQD(52, 22, xs[0] + 2, ys[0] - 2); for (int i = 1; i < 4; i++) PLN(xs[i] + 2, ys[i] - 2); StrokeWith(c, ink, .6);
  for (int i = 0; i < 4; i++) Reindeer(c, xs[i], ys[i], (f + i) % 2, i == 3);
}

// Halloween: the ground line, the ink everything is cut from, and where the jack-o'-lanterns sit (x and radius, parts of the width).
static CGFloat HGround(CGFloat x, CGFloat W, CGFloat H) { return H * .8 + 8 * sin(x / W * 1.8 * M_PI + .6) + 4 * sin(x / W * 6 * M_PI); }
static UIColor *HInk(void) { return K(.025, .008, .035, 1); }
static const CGFloat Lanterns[2][2] = {{.29, .075}, {.79, .056}};
static CGPoint LanternAt(int i, CGFloat W, CGFloat H, CGFloat *r) { CGFloat x = W * Lanterns[i][0]; *r = W * Lanterns[i][1]; return CGPointMake(x, HGround(x, W, H) + *r * .45); }
// A bare, crooked branch and everything growing off it, leaning a little toward the moon.
static void Branch(CGContextRef c, CGPoint a, CGFloat ang, CGFloat len, CGFloat w, int depth, uint32_t *s) {
  CGPoint b = CGPointMake(a.x + cos(ang) * len, a.y + sin(ang) * len);
  CGFloat qx = (a.x + b.x) / 2 + (Rnd(s) - .5) * len * .35, qy = (a.y + b.y) / 2 + (Rnd(s) - .5) * len * .35;
  PMV(a.x, a.y); PQD(qx, qy, b.x, b.y); StrokeWith(c, HInk(), w);
  if (depth <= 0) return;
  int kids = 2 + (Rnd(s) < .4 ? 1 : 0);
  for (int k = 0; k < kids; k++) {
    CGFloat spread = (k - (kids - 1) / 2.0) * .62 + (Rnd(s) - .5) * .4 + .08;
    Branch(c, b, ang + spread, len * (.64 + Rnd(s) * .16), w * .64, depth - 1, s);
  }
}
static void LanternFace(CGContextRef c, CGFloat x, CGFloat y, CGFloat r, CGFloat h) {
  for (int e = -1; e <= 1; e += 2) { PMV(x + e * r * .14, y - h * .08); PLN(x + e * r * .52, y - h * .16); PLN(x + e * r * .3, y - h * .5); CGContextClosePath(c); }
  PMV(x - r * .08, y + h * .1); PLN(x + r * .08, y + h * .1); PLN(x, y - h * .06); CGContextClosePath(c);
  PMV(x - r * .62, y + h * .16);                                                          // a wide grin with two square teeth
  PQD(x, y + h * .42, x + r * .62, y + h * .16);
  PQD(x + r * .5, y + h * .62, x + r * .16, y + h * .66);
  PLN(x + r * .16, y + h * .48); PLN(x + r * .02, y + h * .5); PLN(x + r * .02, y + h * .68);
  PLN(x - r * .2, y + h * .68);
  PLN(x - r * .2, y + h * .5); PLN(x - r * .34, y + h * .48); PLN(x - r * .34, y + h * .64);
  PQD(x - r * .56, y + h * .56, x - r * .62, y + h * .16); CGContextClosePath(c);
}
// A jack-o'-lantern in silhouette: only the carved face glows. The moving layer adds a flickering light over the face.
static void Lantern(CGContextRef c, CGFloat x, CGFloat y, CGFloat r, BOOL live) {
  CGFloat h = r * .8; UIColor *body = K(.1, .035, .03, 1);
  if (!live) Glow(c, CGPointMake(x, y), 0, r * 2.6, K(1, .48, .12, .28));
  POV(x - r, y - h, r * 1.15, h * 2); FillWith(c, body);
  POV(x - r * .15, y - h, r * 1.15, h * 2); FillWith(c, body);
  POV(x - r * .62, y - h * 1.03, r * 1.24, h * 2.06); FillWith(c, body);
  CGContextSaveGState(c); POV(x - r, y - h * 1.03, r * 2, h * 2.06); CGContextClip(c);
  Glow(c, CGPointMake(x + r * .5, y - h * .9), 0, r * 1.1, K(1, .55, .25, .32));          // moonlight catching the top
  CGContextRestoreGState(c);
  PMV(x - r * .32, y - h * .95); PQD(x - r * .42, y, x - r * .32, y + h * .95);
  PMV(x + r * .32, y - h * .95); PQD(x + r * .42, y, x + r * .32, y + h * .95); StrokeWith(c, K(.05, .015, .015, 1), MAX(1, r * .05));
  PMV(x - r * .06, y - h * .92); PQD(x - r * .02, y - h * 1.25, x + r * .16, y - h * 1.32); PLN(x + r * .18, y - h * 1.18);
  PQD(x + r * .06, y - h * 1.12, x + r * .08, y - h * .92); CGContextClosePath(c); FillWith(c, K(.08, .06, .03, 1));   // stem
  CGContextSaveGState(c); LanternFace(c, x, y, r, h); CGContextClip(c);
  [K(1, .52, .1, 1) setFill]; CGContextFillRect(c, CGRectMake(x - r, y - h, r * 2, h * 2));
  Glow(c, CGPointMake(x, y + h * .05), 0, r * .85, K(1, .93, .6, 1));
  CGContextRestoreGState(c);
}
// A bat, about 2s wide, centered on (x, y). Frame 0 wings up, 1 level, 2 down.
static const CGFloat BatPts[3][13][2] = {
  {{0, -.1}, {.05, -.3}, {.1, -.13}, {.3, -.42}, {.62, -.72}, {1, -.8}, {.82, -.5}, {.7, -.42}, {.58, -.44}, {.46, -.22}, {.3, -.2}, {.16, -.02}, {0, .3}},
  {{0, -.1}, {.05, -.3}, {.1, -.13}, {.35, -.32}, {.75, -.42}, {1, -.2}, {.82, -.08}, {.7, .06}, {.56, -.02}, {.42, .1}, {.28, .02}, {.14, .06}, {0, .3}},
  {{0, -.1}, {.05, -.3}, {.1, -.13}, {.34, -.06}, {.66, .12}, {.94, .42}, {.74, .32}, {.64, .44}, {.52, .26}, {.4, .34}, {.28, .18}, {.14, .12}, {0, .3}},
};
static void BatShape(CGContextRef c, CGFloat x, CGFloat y, CGFloat s, int f) {
  for (int i = 0; i < 13; i++) { if (i) PLN(x + BatPts[f][i][0] * s, y + BatPts[f][i][1] * s); else PMV(x + BatPts[f][i][0] * s, y + BatPts[f][i][1] * s); }
  for (int i = 11; i > 0; i--) PLN(x - BatPts[f][i][0] * s, y + BatPts[f][i][1] * s);
  CGContextClosePath(c);
}
// A thin cloud: three soft, stretched puffs.
static void Wisp(CGContextRef c, CGFloat x, CGFloat y, CGFloat r, UIColor *col) {
  const CGFloat parts[3][3] = {{-1.6, .25, .7}, {0, 0, 1}, {1.9, -.2, .6}};
  for (int i = 0; i < 3; i++) {
    CGContextSaveGState(c); CGContextTranslateCTM(c, x + parts[i][0] * r * 2, y + parts[i][1] * r); CGContextScaleCTM(c, 4, 1);
    Glow(c, CGPointZero, 0, r * parts[i][2], Fade(col, .7)); CGContextRestoreGState(c);
  }
}

#pragma mark - Background artwork

// Draws one screen-sized tile. It becomes a pattern color, so every view that uses BG gets the artwork.
// live = the moving layer (LiveFX) will draw the bubbles, rain, petals... itself, so leave them out here: a frozen copy under
// a moving one is what made those themes look half-still.
static UIImage *RenderBG(NSString *style, NSDictionary *fx, UIColor *base, CGSize sz, BOOL live) {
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
    for (int i = 0; i < 16 && !live; i++) {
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
    for (CGFloat x = 6; x < W && !live; x += 5) {
      CGFloat n = fabs(sin(x * .045) * cos(x * .013 + 1)) * .6 + Rnd(&s) * .4, h = 6 + n * H * .09;
      [K(1, .33, 0, .10) setFill]; CGContextFillRect(c, CGRectMake(x, mid - h, 2.4, h * 2));
    }

  } else if ([style isEqualToString:@"corner"]) {             // Zune: black with a glow in the bottom corner
    Glow(c, CGPointMake(W, H), 0, W * 1.3, tint);

  } else if ([style isEqualToString:@"terminal"]) {           // Terminal: columns of glyphs, brightest at the bottom of each column, scanlines
    UIFont *f = [UIFont fontWithName:@"Menlo-Regular" size:11] ?: [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightRegular];
    NSString *glyphs = @"0123456789ABCDEF<>/{}[]=+*#$%&";
    uint32_t s = 21;
    for (CGFloat x = 3; x < W && !live; x += 13) {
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

  } else if ([style isEqualToString:@"rain"]) {               // Lo-Fi Rain: a soft glow in the corner, streaks of rain
    Glow(c, CGPointMake(W * .92, H * .95), 0, W * .95, tint2);
    uint32_t s = 41;
    CGContextSetLineWidth(c, .7); CGContextSetLineCap(c, kCGLineCapRound);
    for (int i = 0; i < 280 && !live; i++) {
      CGFloat x = Rnd(&s) * (W + 60) - 30, y = Rnd(&s) * H, len = 10 + Rnd(&s) * 26;
      [Fade(tint, .4 + .6 * Rnd(&s)) setStroke];
      CGContextMoveToPoint(c, x, y); CGContextAddLineToPoint(c, x - len * .18, y + len); CGContextStrokePath(c);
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
    for (int i = 0; i < 46 && !live; i++) {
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
    for (int i = 0; i < 7 && !live; i++) {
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
    for (int i = 0; i < 30 && !live; i++) {
      CGFloat x = Rnd(&s) * W, y = H * .3 + Rnd(&s) * H * .7, r = 1.5 + Rnd(&s) * 4;
      [K(1, 1, 1, .08 + Rnd(&s) * .12) setStroke]; CGContextStrokeEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
    }
  }

  if ([style isEqualToString:@"embers"]) {                     // Ember: a fire glowing below the bottom edge, smoke up top, sparks
    Glow(c, CGPointMake(W * .5, H * 1.08), 0, W * 1.15, tint);
    Glow(c, CGPointMake(W * .2, H * 1.02), 0, W * .7, tint2);
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H * .35), @[K(0, 0, 0, .35), K(0, 0, 0, 0)], NULL);
    uint32_t s = 111;
    for (int i = 0; i < 60 && !live; i++) {
      CGFloat x = Rnd(&s) * W, y = H * (.35 + Rnd(&s) * .65), r = .6 + Rnd(&s) * 1.4;
      [K(1, .55 + Rnd(&s) * .35, .2, .3 + Rnd(&s) * .6) setFill]; CGContextFillEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
    }
    Grain(c, W, H, 3000, .05, 113);

  } else if ([style isEqualToString:@"snow"]) {                // Snowfall: night sky to pale hills, the moon, snowflakes
    const CGFloat L3[] = {0, .7, 1};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.02, .04, .1, 1), base, K(.16, .2, .32, 1)], L3);
    Glow(c, CGPointMake(W * .82, H * .07), 0, W * .7, Fade(tint2, 1));
    [K(.92, .95, 1, .5) setFill]; CGContextFillEllipseInRect(c, CGRectMake(W * .82 - W * .045, H * .07 - W * .045, W * .09, W * .09));
    Stars(c, W, H * .45, 60, 121);
    for (int k = 0; k < 3; k++) {                               // three soft snowy hills, nearer ones lighter
      UIBezierPath *p = [UIBezierPath bezierPath]; CGFloat top = H * (.8 + k * .05);
      [p moveToPoint:CGPointMake(0, H)];
      for (CGFloat x = 0; x <= W; x += 4) [p addLineToPoint:CGPointMake(x, top + 14 * sin(x / W * (2 + k) * M_PI + k * 1.7))];
      [p addLineToPoint:CGPointMake(W, H)]; [p closePath];
      [K(.75, .82, .95, .07 + k * .05) setFill]; [p fill];
    }
    uint32_t s = 123;
    for (int i = 0; i < 90 && !live; i++) {
      CGFloat x = Rnd(&s) * W, y = Rnd(&s) * H, r = .7 + Rnd(&s) * 1.8;
      [K(1, 1, 1, .25 + Rnd(&s) * .55) setFill]; CGContextFillEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
    }

  } else if ([style isEqualToString:@"forest"]) {              // Fireflies: green night, mist, a line of pine trees, fireflies
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.04, .12, .1, 1), base], NULL);
    Glow(c, CGPointMake(W * .78, H * .14), 0, W * .7, Fade(tint2, 1));
    Stars(c, W, H * .4, 40, 131);
    uint32_t s = 133;
    for (int k = 0; k < 2; k++) {                               // two rows of pines: the far row paler and smaller
      [(k ? K(.01, .03, .02, 1) : K(.05, .12, .09, 1)) setFill];
      CGFloat baseY = H * (k ? .97 : .9), size = k ? 1 : .7;
      for (CGFloat x = -20; x < W + 20; x += (18 + Rnd(&s) * 22) * size) {
        CGFloat h = (70 + Rnd(&s) * 90) * size, w = h * .32;
        UIBezierPath *p = [UIBezierPath bezierPath];
        for (int t = 0; t < 3; t++) {                           // three tiers of branches
          CGFloat ty = baseY - h + t * h * .28, tw = w * (.55 + t * .3);
          [p moveToPoint:CGPointMake(x, ty)]; [p addLineToPoint:CGPointMake(x + tw, ty + h * .42)]; [p addLineToPoint:CGPointMake(x - tw, ty + h * .42)]; [p closePath];
        }
        [p appendPath:[UIBezierPath bezierPathWithRect:CGRectMake(x - w * .08, baseY - h * .2, w * .16, h * .25)]];
        [p fill];
      }
      if (!k) LinearGrad(c, CGPointMake(0, H * .78), CGPointMake(0, H * .92), @[K(.5, .7, .6, 0), K(.5, .7, .6, .1)], NULL);   // mist between the rows
      [(k ? K(.01, .03, .02, 1) : K(.05, .12, .09, 1)) setFill]; CGContextFillRect(c, CGRectMake(0, baseY - 2, W, H - baseY + 2));
    }
    for (int i = 0; i < 22 && !live; i++) {
      CGFloat x = Rnd(&s) * W, y = H * (.3 + Rnd(&s) * .6);
      Glow(c, CGPointMake(x, y), 0, 7, Fade(tint, .55)); [Fade(tint, .95) setFill]; CGContextFillEllipseInRect(c, CGRectMake(x - 1.2, y - 1.2, 2.4, 2.4));
    }

  } else if ([style isEqualToString:@"vinyl"]) {               // Vinyl: a warm lamp from above, a record at the lower right
    Glow(c, CGPointMake(W * .3, -H * .05), 0, W * 1.2, tint);
    if (!live) {
      CGPoint m = CGPointMake(W * 1.0, H * .76); CGFloat R = W * .6;
      [K(.02, .02, .02, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(m.x - R, m.y - R, R * 2, R * 2));
      CGContextSetLineWidth(c, .5);
      for (CGFloat rr = R * .38; rr < R * .97; rr += 1.6) { [K(1, 1, 1, .035 + .03 * fmod(rr, 7) / 7) setStroke]; CGContextStrokeEllipseInRect(c, CGRectMake(m.x - rr, m.y - rr, rr * 2, rr * 2)); }
      [K(.5, .34, .14, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(m.x - R * .3, m.y - R * .3, R * .6, R * .6));
      [K(0, 0, 0, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(m.x - 4, m.y - 4, 8, 8));
    }
    Grain(c, W, H, 2500, .05, 141);
    Vignette(c, W, H, .45);

  } else if ([style isEqualToString:@"xmas"]) {                // Christmas: a moonlit night, snowy pines, a lit tree
    const CGFloat L3[] = {0, .48, .8};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.015, .03, .07, 1), base, K(.13, .21, .28, 1)], L3);
    CGPoint mo = CGPointMake(W * .72, H * .17); CGFloat mr = W * .12;
    Glow(c, mo, 0, W * 1.05, K(.6, .75, 1, .13));
    Stars(c, W, H * .62, 85, 201);
    Glow(c, mo, mr, mr * 2.8, K(.85, .92, 1, .2));
    CGContextSaveGState(c); POV(mo.x - mr, mo.y - mr, mr * 2, mr * 2); CGContextClip(c);   // the moon, softly shaded
    [K(.97, .96, .92, 1) setFill]; CGContextFillRect(c, CGRectMake(mo.x - mr, mo.y - mr, mr * 2, mr * 2));
    Glow(c, CGPointMake(mo.x - mr * .3, mo.y - mr * .1), 0, mr * .38, K(.8, .82, .87, .45));
    Glow(c, CGPointMake(mo.x + mr * .25, mo.y + mr * .3), 0, mr * .3, K(.82, .84, .9, .4));
    Glow(c, CGPointMake(mo.x + mr * .1, mo.y - mr * .45), 0, mr * .2, K(.84, .86, .9, .35));
    Glow(c, CGPointMake(mo.x + mr * .55, mo.y + mr * .55), 0, mr * 1.4, K(.55, .62, .76, .5));
    CGContextRestoreGState(c);
    UIColor *ridge = K(.075, .13, .19, 1);                       // the far ridge and a row of little pines
    PMV(0, H); for (CGFloat x = 0; x <= W; x += 4) PLN(x, XRidge(x, W, H)); PLN(W, H); FillWith(c, ridge);
    uint32_t s = 211;
    for (CGFloat x = -6; x < W + 6; x += 6 + Rnd(&s) * 11) {
      CGFloat h = 7 + Rnd(&s) * 13, y = XRidge(x, W, H) + 2;
      PMV(x, y - h); PLN(x + h * .28, y); PLN(x - h * .28, y); FillWith(c, ridge);
    }
    CGContextSaveGState(c);                                       // the moonlit snowfield
    PMV(0, H); for (CGFloat x = 0; x <= W; x += 4) PLN(x, XField(x, W, H)); PLN(W, H); CGContextClosePath(c); CGContextClip(c);
    LinearGrad(c, CGPointMake(0, H * .8), CGPointMake(0, H), @[K(.24, .32, .43, 1), K(.1, .15, .22, 1)], NULL);
    CGContextRestoreGState(c);
    UIColor *dark = K(.015, .035, .06, 1), *snow = K(.62, .72, .85, .5);   // a stand of pines with the lit tree in it, two on the right
    Pine(c, W * -.03, XField(0, W, H) + 6, H * .22, dark, snow, 221);
    Pine(c, W * .33, XField(W * .33, W, H) + 4, H * .15, dark, snow, 223);
    Pine(c, W * .2, H * .835, H * .3, dark, snow, 225);
    Pine(c, W * .9, XField(W * .9, W, H) + 8, H * .2, dark, snow, 227);
    Pine(c, W * 1.02, XField(W, W, H) + 6, H * .27, dark, snow, 229);
    CGContextSaveGState(c);                                       // the near drift
    PMV(0, H); for (CGFloat x = 0; x <= W; x += 4) PLN(x, XDrift(x, W, H)); PLN(W, H); CGContextClosePath(c); CGContextClip(c);
    LinearGrad(c, CGPointMake(0, H * .89), CGPointMake(0, H), @[K(.34, .42, .55, 1), K(.16, .21, .3, 1)], NULL);
    CGContextRestoreGState(c);
    Glow(c, CGPointMake(W * .2, H * .835 - H * .3 * .45), 0, H * .3 * .5, K(1, .7, .35, .09));   // the lights' spill on the branches
    CGPoint lp[120]; CGFloat ld[120]; int lk[120], ln = XmasLights(W, H, lp, ld, lk);   // the bulbs (the moving layer adds their glow)
    for (int i = 0; i < ln; i++) {
      UIColor *lc = XmasLightColor(lk[i]); CGFloat d = ld[i], r = .5 + d * .55;
      if (!live) Glow(c, lp[i], 0, 2.5 + d * 4, Fade(lc, .3 + d * .4));
      [Fade(BulbCore(lc), live ? .2 + d * .3 : .35 + d * .65) setFill]; CGContextFillEllipseInRect(c, CGRectMake(lp[i].x - r, lp[i].y - r, r * 2, r * 2));
    }
    CGPoint st = CGPointMake(W * .2, H * .835 - H * .3 + 1);   // the top of the tree: one bright point with a faint four-way glint
    Glow(c, st, 0, 12, K(1, .85, .55, .45));
    PMV(st.x - 7, st.y); PLN(st.x + 7, st.y); PMV(st.x, st.y - 8); PLN(st.x, st.y + 6); StrokeWith(c, K(1, .9, .7, .45), .6);
    [K(1, .97, .88, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(st.x - 1.5, st.y - 1.5, 3, 3));
    uint32_t f = 231;
    for (int i = 0; i < 80 && !live; i++) {
      CGFloat x = Rnd(&f) * W, y = Rnd(&f) * H, r = .6 + Rnd(&f) * 1.5;
      [K(1, 1, 1, .25 + Rnd(&f) * .5) setFill]; CGContextFillEllipseInRect(c, CGRectMake(x - r, y - r, r * 2, r * 2));
    }
    Vignette(c, W, H, .35);

  } else if ([style isEqualToString:@"spooky"]) {              // Halloween: a harvest moon behind a dead tree, a graveyard on the hill, jack-o'-lanterns, fog
    const CGFloat L4[] = {0, .4, .7, .82};
    LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H), @[K(.02, .008, .05, 1), base, K(.2, .07, .12, 1), K(.42, .16, .1, 1)], L4);
    Stars(c, W, H * .5, 55, 301);
    CGPoint mo = CGPointMake(W * .63, H * .3); CGFloat mr = W * .22;
    Glow(c, mo, mr, W * 1.15, K(1, .5, .2, .2));
    Glow(c, mo, mr, mr * 1.7, K(1, .68, .32, .3));
    CGContextSaveGState(c); POV(mo.x - mr, mo.y - mr, mr * 2, mr * 2); CGContextClip(c);
    [K(.95, .56, .22, 1) setFill]; CGContextFillRect(c, CGRectMake(mo.x - mr, mo.y - mr, mr * 2, mr * 2));
    Glow(c, CGPointMake(mo.x - mr * .3, mo.y - mr * .35), 0, mr * 1.3, K(1, .9, .62, 1));
    const CGFloat maria[5][4] = {{-.28, .12, .34, .35}, {.3, -.18, .26, .3}, {.12, .4, .22, .3}, {-.05, -.45, .16, .25}, {.45, .3, .14, .25}};
    for (int i = 0; i < 5; i++) Glow(c, CGPointMake(mo.x + maria[i][0] * mr, mo.y + maria[i][1] * mr), 0, maria[i][2] * mr, K(.86, .48, .2, maria[i][3]));
    CGContextRestoreGState(c);
    if (!live) { Wisp(c, mo.x - mr * .2, mo.y + mr * .38, mr * .2, K(.09, .03, .09, .8)); Wisp(c, mo.x + mr * .55, mo.y - mr * .2, mr * .12, K(.09, .03, .09, .7)); }
    uint32_t s = 311; CGFloat bx = W * .1, by = HGround(W * .1, W, H) + 4, top = H * .5; UIColor *ink = HInk();
    PMV(bx - 20, by + 6); PQD(bx - 9, by - 6, bx - 7, by - 40); PQD(bx - 4, top + 40, bx + 2, top); PLN(bx + 8, top + 2);   // the trunk
    PQD(bx + 7, top + 50, bx + 9, by - 30); PQD(bx + 11, by - 6, bx + 24, by + 6); CGContextClosePath(c); FillWith(c, ink);
    Branch(c, CGPointMake(bx + 5, top + 1), -M_PI_2 + .35, H * .13, 7, 5, &s);
    Branch(c, CGPointMake(bx + 2, top + 2), -M_PI_2 - .3, H * .1, 5.5, 4, &s);
    Branch(c, CGPointMake(bx + 7, top + 60), -.55, H * .1, 4.5, 4, &s);
    Branch(c, CGPointMake(bx - 5, top + 80), -M_PI + .45, H * .06, 3.5, 3, &s);
    PMV(0, H); for (CGFloat x = 0; x <= W; x += 4) PLN(x, HGround(x, W, H)); PLN(W, H); FillWith(c, ink);   // the hill
    const CGFloat graves[3][4] = {{.47, 15, 23, -.08}, {.555, 11, 16, .1}, {.93, 14, 21, .06}};
    for (int i = 0; i < 3; i++) {
      CGFloat x = W * graves[i][0], gw = graves[i][1], gh = graves[i][2], y = HGround(x, W, H) + 4;
      CGContextSaveGState(c); CGContextTranslateCTM(c, x, y); CGContextRotateCTM(c, graves[i][3]);
      CGContextAddRect(c, CGRectMake(-gw / 2, -gh + gw / 2, gw, gh - gw / 2)); FillWith(c, ink);
      POV(-gw / 2, -gh, gw, gw); FillWith(c, ink); CGContextRestoreGState(c);
    }
    CGFloat crx = W * .67, cry = HGround(crx, W, H) + 3;
    CGContextSaveGState(c); CGContextTranslateCTM(c, crx, cry); CGContextRotateCTM(c, -.05);
    CGContextAddRect(c, CGRectMake(-2, -28, 4, 28)); CGContextAddRect(c, CGRectMake(-7.5, -22, 15, 4)); FillWith(c, ink); CGContextRestoreGState(c);
    const CGFloat FL[] = {0, .55, 1};                              // low fog over the ground
    LinearGrad(c, CGPointMake(0, H * .72), CGPointMake(0, H * .9), @[K(.55, .42, .62, 0), K(.55, .42, .62, .13), K(.55, .42, .62, 0)], FL);
    for (int i = 0; i < 2; i++) { CGFloat r; CGPoint m = LanternAt(i, W, H, &r); Lantern(c, m.x, m.y, r, live); }
    uint32_t b = 321;
    for (int i = 0; i < 5 && !live; i++) {
      CGFloat x = mo.x + (Rnd(&b) - .5) * mr * 2.6, y = mo.y + (Rnd(&b) - .5) * mr * 1.8, sz = 6 + Rnd(&b) * 7;
      BatShape(c, x, y, sz, i % 3); FillWith(c, ink);
    }
    Vignette(c, W, H, .42);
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

// Moves l through `pts` forever at an even speed, along a smooth curve. phase (0...1) starts it part of the way through, so
// a screen full of these never starts empty or in step.
static void Along(CALayer *l, NSArray *pts, CFTimeInterval dur, CGFloat phase) {
  CAKeyframeAnimation *k = [CAKeyframeAnimation animationWithKeyPath:@"position"];
  k.values = pts; k.duration = dur; k.repeatCount = HUGE_VALF; k.calculationMode = kCAAnimationCubicPaced;
  k.timeOffset = phase * dur; k.removedOnCompletion = NO; k.fillMode = kCAFillModeBoth;
  [l addAnimation:k forKey:@"along"];
}
// Points from a to b that sway sideways `waves` times by amp, for things that rise or fall through water or air.
static NSArray *Sway(CGPoint a, CGPoint b, CGFloat amp, CGFloat waves, CGFloat ph) {
  NSMutableArray *v = [NSMutableArray array]; int n = 16;
  for (int i = 0; i <= n; i++) {
    CGFloat t = i / (CGFloat)n, side = amp * sin(t * waves * 2 * M_PI + ph);
    CGFloat dx = b.x - a.x, dy = b.y - a.y, len = MAX(1, hypot(dx, dy));
    [v addObject:P(a.x + dx * t - dy / len * side, a.y + dy * t + dx / len * side)];
  }
  return v;
}
// A soap bubble: almost clear in the middle, a bright rim, a glint up top and a faint reflection below.
static UIImage *SoapBubble(CGFloat r) {
  return DrawImage(CGSizeMake(r * 2, r * 2), 0, ^(CGContextRef c) {
    CGPoint m = CGPointMake(r, r);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    NSArray *body = @[(__bridge id)K(1, 1, 1, .02).CGColor, (__bridge id)K(.8, .95, 1, .10).CGColor, (__bridge id)K(1, 1, 1, .38).CGColor];
    const CGFloat bl[] = {0, .72, 1};
    CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)body, bl);
    CGContextDrawRadialGradient(c, g, m, 0, m, r - .5, 0); CGGradientRelease(g);
    [K(1, 1, 1, .55) setStroke]; CGContextSetLineWidth(c, 1); CGContextStrokeEllipseInRect(c, CGRectMake(.5, .5, r * 2 - 1, r * 2 - 1));
    CGContextSaveGState(c);                                   // the glint: a soft curved highlight, top left
    CGContextTranslateCTM(c, r * .62, r * .5); CGContextRotateCTM(c, -.6); CGContextScaleCTM(c, 1, .5);
    Glow(c, CGPointZero, 0, r * .36, K(1, 1, 1, .9));
    CGContextRestoreGState(c);
    CGContextSetLineWidth(c, MAX(1, r * .07)); CGContextSetLineCap(c, kCGLineCapRound); [K(1, 1, 1, .35) setStroke];
    CGContextAddArc(c, r, r, r * .78, M_PI * .15, M_PI * .55, 0); CGContextStrokePath(c);
    CGColorSpaceRelease(cs);
  });
}
// A sheet of rain: streaks in a tile that wraps top to bottom, scrolled down forever and tilted by `tilt`, so the rain falls
// at a slant and never runs out. Cheap: one image, moved by the GPU.
static void RainSheet(CALayer *host, CGSize sz, int n, CGFloat len0, CGFloat len1, CGFloat width, UIColor *col, CFTimeInterval dur, CGFloat tilt, uint32_t seed) {
  CGFloat W = sz.width, H = sz.height, cw = W * cos(tilt) + H * sin(tilt) + 30, ch = W * sin(tilt) + H * cos(tilt) + 30;
  UIImage *tile = DrawImage(CGSizeMake(cw, ch), 1, ^(CGContextRef c) {
    uint32_t s = seed; CGContextSetLineCap(c, kCGLineCapRound); CGContextSetLineWidth(c, width);
    for (int i = 0; i < n; i++) {
      CGFloat x = Rnd(&s) * cw, y = Rnd(&s) * ch, len = len0 + Rnd(&s) * (len1 - len0), a = .35 + Rnd(&s) * .65;
      for (int w = 0; w < 2; w++) {                           // drawn twice where it crosses the bottom, so the tile wraps
        CGFloat y0 = y - w * ch; if (w && y + len < ch) break;
        for (int seg = 0; seg < 4; seg++) {                   // the tail fades out behind the drop
          [Fade(col, a * (seg + 1) / 4.0) setStroke];
          CGContextMoveToPoint(c, x, y0 + len * seg / 4.0); CGContextAddLineToPoint(c, x, y0 + len * (seg + 1) / 4.0); CGContextStrokePath(c);
        }
      }
    }
  });
  CAReplicatorLayer *r = [CAReplicatorLayer layer]; r.instanceCount = 2; r.instanceTransform = CATransform3DMakeTranslation(0, -ch, 0);
  r.bounds = CGRectMake(0, 0, cw, ch); r.position = CGPointMake(W / 2, H / 2); r.transform = CATransform3DMakeRotation(tilt, 0, 0, 1);
  CALayer *t = [CALayer layer]; t.contents = (__bridge id)CG(tile); t.frame = r.bounds; [r addSublayer:t]; [host addSublayer:r];
  [t addAnimation:Loop(@"position.y", @(ch / 2), @(ch * 1.5), dur, NO) forKey:@"fall"];
}
// A four-point glint, for chrome.
static UIImage *GlintImage(CGFloat r) {
  return DrawImage(CGSizeMake(r * 2, r * 2), 0, ^(CGContextRef c) {
    Glow(c, CGPointMake(r, r), 0, r * .45, K(1, 1, 1, .9));
    [K(1, 1, 1, .95) setFill];
    for (int i = 0; i < 2; i++) {
      UIBezierPath *p = [UIBezierPath bezierPath]; CGFloat w = r * .07;
      if (i == 0) { [p moveToPoint:CGPointMake(0, r)]; [p addQuadCurveToPoint:CGPointMake(r * 2, r) controlPoint:CGPointMake(r, r - w)]; [p addQuadCurveToPoint:CGPointMake(0, r) controlPoint:CGPointMake(r, r + w)]; }
      else { [p moveToPoint:CGPointMake(r, 0)]; [p addQuadCurveToPoint:CGPointMake(r, r * 2) controlPoint:CGPointMake(r - w, r)]; [p addQuadCurveToPoint:CGPointMake(r, 0) controlPoint:CGPointMake(r + w, r)]; }
      [p fill];
    }
  });
}
// A cassette hub: the wound tape, the white hub with its six teeth.
static UIImage *ReelImage(CGFloat R, CGFloat pack) {
  return DrawImage(CGSizeMake(R * 2, R * 2), 0, ^(CGContextRef c) {
    CGPoint m = CGPointMake(R, R); CGFloat hub = R * .36;
    [K(.10, .06, .04, .85) setFill]; CGContextFillEllipseInRect(c, CGRectMake(R - R * pack, R - R * pack, R * pack * 2, R * pack * 2));
    [K(1, 1, 1, .08) setStroke]; CGContextSetLineWidth(c, .6);
    for (CGFloat rr = hub + 3; rr < R * pack; rr += 2.5) CGContextStrokeEllipseInRect(c, CGRectMake(R - rr, R - rr, rr * 2, rr * 2));   // the tape's layers
    [K(.96, .90, .80, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(m.x - hub, m.y - hub, hub * 2, hub * 2));
    CGContextSetBlendMode(c, kCGBlendModeClear);
    CGContextFillEllipseInRect(c, CGRectMake(m.x - hub * .55, m.y - hub * .55, hub * 1.1, hub * 1.1));
    CGContextSetBlendMode(c, kCGBlendModeNormal);
    [K(.96, .90, .80, 1) setFill];
    for (int i = 0; i < 6; i++) {                             // the teeth the deck's spindle turns
      CGContextSaveGState(c); CGContextTranslateCTM(c, m.x, m.y); CGContextRotateCTM(c, i * M_PI / 3);
      CGContextFillRect(c, CGRectMake(-hub * .09, -hub * .58, hub * .18, hub * .22)); CGContextRestoreGState(c);
    }
    [K(.10, .06, .04, 1) setFill];
    for (int i = 0; i < 3; i++) {                             // three windows in the hub
      CGContextSaveGState(c); CGContextTranslateCTM(c, m.x, m.y); CGContextRotateCTM(c, i * M_PI * 2 / 3 + .5);
      CGContextFillEllipseInRect(c, CGRectMake(-hub * .12, hub * .66, hub * .24, hub * .2)); CGContextRestoreGState(c);
    }
  });
}

// Builds the motion for artwork `st` in a layer of size sz. overlay = drawn over the blurred cover in Now Playing, where only the
// light touches belong (no grids, bars or bands across the controls).
static void LiveFX(CALayer *L, NSString *st, NSDictionary *fx, CGSize sz, BOOL overlay) {
  CGFloat W = sz.width, H = sz.height;
  UIColor *tint = fx[@"tint"] ?: [Theme accent], *tint2 = fx[@"tint2"] ?: tint, *acc = [Theme accent];

  if ([st isEqualToString:@"plain"]) {                 // plain themes: one faint light in the accent color, drifting
    if ([Theme radius] <= 0) return;                          // Windows 95 stays perfectly still
    Orb(L, CGPointMake(W * .2, H * .1), W * .9, 1, Fade(acc, .3), CGVectorMake(W * .25, H * .08), 11);

  } else if ([st isEqualToString:@"glow"]) {                  // Utopia: the two glows drift and breathe, specks of light rise
    Orb(L, CGPointMake(0, 0), W * 1.2, 1, Fade(tint, 1.4), CGVectorMake(W * .2, H * .1), 9);
    Orb(L, CGPointMake(W, H * .12), W * 1.05, 1, Fade(tint2, 1.4), CGVectorMake(W * .18, H * .12), 11);
    CAEmitterCell *c = Cell(DotImage(K(1, 1, 1, .85), 2), 3.5, 14, 22, 10, -M_PI_2, .5);
    c.scaleRange = .5; c.alphaRange = .4; c.alphaSpeed = -.035;
    Emitter(L, sz, H + 4, @[c], 14);

  } else if ([st isEqualToString:@"fade"]) {                  // Spotify / Amazon / Pandora: the color wash breathes
    Orb(L, CGPointMake(W * .5, 0), W * 1.15, 1.4, Fade(tint, .9), CGVectorMake(W * .22, H * .06), 8);

  } else if ([st isEqualToString:@"aero"]) {                  // Frutiger Aero: the sun glare pulses, soap bubbles drift up through the sky
    Orb(L, CGPointMake(W * .85, H * .05), W * .9, 1, K(1, 1, 1, .5), CGVectorMake(W * .05, H * .03), 6);
    UIImage *bub = SoapBubble(44); uint32_t s = 7;
    for (int i = 0; i < 18; i++) {
      CGFloat r = 6 + Rnd(&s) * Rnd(&s) * 34, x = Rnd(&s) * W, speed = 14 + r * .8 + Rnd(&s) * 10;   // big bubbles rise a little faster
      CALayer *b = [CALayer layer]; b.contents = (__bridge id)CG(bub); b.bounds = CGRectMake(0, 0, r * 2, r * 2);
      b.opacity = .55 + Rnd(&s) * .45; [L addSublayer:b];
      CGPoint a = CGPointMake(x, H + r + 4), e = CGPointMake(x + (Rnd(&s) - .3) * W * .3, -r - 4);
      Along(b, Sway(a, e, 6 + Rnd(&s) * 16, 1 + Rnd(&s) * 2, Rnd(&s) * 6), (H + r * 2 + 8) / speed, Rnd(&s));
      CABasicAnimation *w = Loop(@"transform.scale", @.95, @1.05, 1.4 + Rnd(&s) * 1.6, YES); w.timeOffset = Rnd(&s) * 3;
      [b addAnimation:w forKey:@"wobble"];
    }

  } else if ([st isEqualToString:@"outrun"]) {                // Vaporwave: the neon grid rolls toward you, the sun shimmers, stars blink
    CGFloat hz = H * .58;
    Orb(L, CGPointMake(W * .5, hz - W * .02), W * .5, 1, K(1, .35, .65, .6), CGVectorMake(0, 0), 3);
    Twinkles(L, CGRectMake(0, 0, W, hz * .7), 45, K(1, 1, 1, 1), 61);
    if (!overlay) for (int i = 0; i < 10; i++) {
      CALayer *line = [CALayer layer]; line.backgroundColor = Fade(tint, 1.8).CGColor;
      line.bounds = CGRectMake(0, 0, W, 2); line.position = CGPointMake(W / 2, hz); [L addSublayer:line];
      CABasicAnimation *y = Loop(@"position.y", @(hz), @(H + 2), 3, NO);
      y.timingFunction = [CAMediaTimingFunction functionWithControlPoints:.55 :0 :1 :1]; y.timeOffset = i * .3;
      CABasicAnimation *o = Loop(@"opacity", @0, @1, 3, NO); o.timeOffset = i * .3;
      [line addAnimation:y forKey:@"y"]; [line addAnimation:o forKey:@"o"];
    }

  } else if ([st isEqualToString:@"wave"]) {                  // SoundCloud: the waveform scrolls by and bounces to a beat
    Orb(L, CGPointMake(W * .5, -H * .05), W * 1.1, 1, K(1, .33, 0, .25), CGVectorMake(W * .12, 0), 7);
    if (overlay) return;
    CGFloat up = H * .10, down = H * .055, bh = up + down + 2, mid = up + 1; int nb = MIN(400, (int)(W / 5)); CGFloat hs[400], *hp = hs; uint32_t s = 9;
    for (int i = 0; i < nb; i++) { CGFloat t = i / (CGFloat)nb; hs[i] = .12 + fabs(sin(t * M_PI * 6) * cos(t * M_PI * 2 + 1)) * .55 + Rnd(&s) * .33; }
    CGFloat period = nb * 5;
    UIImage *bars = DrawImage(CGSizeMake(period * 3, bh), 0, ^(CGContextRef c) {
      for (int k = 0; k < 3; k++) for (int i = 0; i < nb; i++) {
        CGFloat x = k * period + i * 5 + 1, h = hp[i];
        [K(1, .33, 0, .34) setFill]; CGContextFillRect(c, CGRectMake(x, mid - h * up, 3, h * up - .5));   // the bar
        [K(1, .33, 0, .13) setFill]; CGContextFillRect(c, CGRectMake(x, mid + .5, 3, h * down));          // its fainter reflection
      }
    });
    CALayer *l = [CALayer layer]; l.contents = (__bridge id)CG(bars); l.bounds = CGRectMake(0, 0, period * 3, bh);
    l.anchorPoint = CGPointMake(0, mid / bh); l.position = CGPointMake(0, H * .80); [L addSublayer:l];
    [l addAnimation:Loop(@"position.x", @0, @(-period), 16, NO) forKey:@"scroll"];
    CAKeyframeAnimation *beat = Keys(@"transform.scale.y", @[@.84, @1.1, @.93, @.84], @[@0, @.09, @.45, @1], .5);   // 120 bpm, from the line
    CAMediaTimingFunction *out = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    beat.timingFunctions = @[out, out, out];
    [l addAnimation:beat forKey:@"beat"];

  } else if ([st isEqualToString:@"brushed"]) {               // Winamp / iTunes: light glances off the metal
    Sheen(L, sz, .18, 6, .3);

  } else if ([st isEqualToString:@"bliss"]) {                 // Windows XP: clouds drift across the sky
    uint32_t s = 15;
    for (int i = 0; i < 5; i++) {
      CGFloat r = 34 + Rnd(&s) * 46, y = Rnd(&s) * H * .5, half = r * 2.4, dur = 30 + Rnd(&s) * 25;
      CALayer *cl = Orb(L, CGPointMake(-half, y), r, 2.4, K(1, 1, 1, .5), CGVectorMake(0, 0), 9 + i);
      CABasicAnimation *a = Loop(@"position.x", @(-half), @(W + half), dur, NO); a.timeOffset = Rnd(&s) * dur;
      [cl addAnimation:a forKey:@"drift"];
    }

  } else if ([st isEqualToString:@"corner"]) {                // Zune: the corner glow swells and fades
    Orb(L, CGPointMake(W, H), W * 1.3, 1, Fade(tint, 1.6), CGVectorMake(W * .1, H * .06), 5);
    Orb(L, CGPointMake(W * .1, H * .25), W * .5, 1, Fade(acc, .15), CGVectorMake(W * .1, H * .06), 12);

  } else if ([st isEqualToString:@"dots"]) {                  // Game Boy: a slow refresh band and a faint flicker of the LCD
    if (!overlay) Roll(L, sz, Fade(tint, 2.5), 90, 5);
    CALayer *lcd = [CALayer layer]; lcd.frame = CGRectMake(0, 0, W, H); lcd.backgroundColor = Fade(tint, .35).CGColor; [L addSublayer:lcd];
    [lcd addAnimation:Keys(@"opacity", @[@0, @.6, @0, @0, @.4, @0], @[@0, @.04, @.08, @.6, @.63, @.66], 5) forKey:@"flick"];

  } else if ([st isEqualToString:@"scan"]) {                  // Commodore 64: the picture rolls and flickers like a TV
    if (!overlay) Roll(L, sz, K(.63, .63, 1, .16), 120, 4.5);
    CALayer *tv = [CALayer layer]; tv.frame = CGRectMake(0, 0, W, H); tv.backgroundColor = K(0, 0, 0, .06).CGColor; [L addSublayer:tv];
    [tv addAnimation:Keys(@"opacity", @[@0, @1, @0, @.6, @0], @[@0, @.3, @.5, @.8, @1], .35) forKey:@"flick"];

  } else if ([st isEqualToString:@"wood"]) {                  // Hi-Fi receiver: the amber dial lamp glows and flickers
    Flicker(Orb(L, CGPointMake(W * .5, -H * .02), W * .75, 1.3, K(1, .72, .28, .42), CGVectorMake(0, 0), 6), 3.2);
    if (!overlay) Sheen(L, sz, .1, 8, .25);

  } else if ([st isEqualToString:@"terminal"]) {              // Terminal: columns of glyphs stream down the whole screen
    UIFont *f = [UIFont fontWithName:@"Menlo-Regular" size:11] ?: [UIFont monospacedDigitSystemFontOfSize:11 weight:UIFontWeightRegular];
    NSString *glyphs = @"0123456789ABCDEF<>/{}[]=+*#$%&";
    UIColor *g = [tint colorWithAlphaComponent:.8];
    NSMutableArray<UIImage *> *strips = [NSMutableArray array]; uint32_t s = 33;
    for (int k = 0; k < 10; k++) {
      int len = 5 + (int)(Rnd(&s) * 19);
      NSMutableArray *chars = [NSMutableArray array];
      for (int j = 0; j < len; j++) { NSUInteger gi = (NSUInteger)(Rnd(&s) * glyphs.length) % glyphs.length; [chars addObject:[glyphs substringWithRange:NSMakeRange(gi, 1)]]; }
      [strips addObject:DrawImage(CGSizeMake(10, len * 14), 0, ^(CGContextRef c) {
        for (int j = 0; j < len; j++) {                        // the tail fades in from the top; the newest glyph, at the bottom, is nearly white
          UIColor *cc = j == len - 1 ? K(.85, 1, .88, 1) : Fade(g, pow((j + 1.0) / len, 1.5));
          [chars[j] drawAtPoint:CGPointMake(0, j * 14) withAttributes:@{NSFontAttributeName: f, NSForegroundColorAttributeName: cc}];
        }
      })];
    }
    CGFloat lane = H + 24 * 14 + 14;                            // the longest strip fits between two in the same column
    for (CGFloat x = 3; x < W; x += 13) {
      if (Rnd(&s) < .15) continue;                              // a few columns stay dark
      int per = Rnd(&s) < .4 ? 2 : 1; CGFloat speed = 45 + Rnd(&s) * 105, ph = Rnd(&s);
      for (int q = 0; q < per; q++) {
        UIImage *im = strips[(NSUInteger)(Rnd(&s) * strips.count) % strips.count];
        CALayer *col = [CALayer layer]; col.contents = (__bridge id)CG(im); col.bounds = CGRectMake(0, 0, 10, im.size.height);
        col.anchorPoint = CGPointMake(0, 1); col.position = CGPointMake(x, 0); if (overlay) col.opacity = .6; [L addSublayer:col];
        CABasicAnimation *a = Loop(@"position.y", @0, @(lane), lane / speed, NO); a.timeOffset = fmod(ph + q / (CGFloat)per, 1) * lane / speed;
        [col addAnimation:a forKey:@"fall"];
      }
    }
    if (!overlay) {                                             // the scanlines go over the glyphs, like on the tube
      CALayer *sl = [CALayer layer]; sl.frame = CGRectMake(0, 0, W, H);
      sl.backgroundColor = [UIColor colorWithPatternImage:DrawImage(CGSizeMake(1, 3), 0, ^(CGContextRef c) { [K(0, 0, 0, .25) setFill]; CGContextFillRect(c, CGRectMake(0, 0, 1, 1)); })].CGColor;
      [L addSublayer:sl];
    }

  } else if ([st isEqualToString:@"checker"]) {               // Emo: the red glow beats like a heart, embers drift up
    CALayer *h = Orb(L, CGPointMake(W * .5, -H * .08), W * 1.1, 1.2, Fade(tint, .8), CGVectorMake(0, 0), 4);
    [h removeAnimationForKey:@"breathe"];
    [h addAnimation:Keys(@"opacity", @[@.35, @1, @.5, @.9, @.35, @.35], @[@0, @.07, @.15, @.24, @.5, @1], 2.2) forKey:@"beat"];
    CAEmitterCell *c = Cell(DotImage(K(1, .25, .3, .95), 2), 3.5, 12, 30, 14, -M_PI_2, .4);
    c.scaleRange = .6; c.alphaSpeed = -.06; c.xAcceleration = 2;
    Emitter(L, sz, H + 4, @[c], 12);

  } else if ([st isEqualToString:@"haze"]) {                  // Shoegaze: the pink and blue haze swirls slowly, the grain dances
    uint32_t s = 13;
    for (int i = 0; i < 4; i++) {
      CGPoint p = CGPointMake(Rnd(&s) * W, Rnd(&s) * H);
      Orb(L, p, W * (.45 + Rnd(&s) * .3), 1, Fade(i % 2 ? tint : tint2, 1.4), CGVectorMake(W * (.25 + Rnd(&s) * .2), H * (.1 + Rnd(&s) * .1)), 9 + i * 2);
    }
    GrainFlicker(L, sz, .1, 4000);

  } else if ([st isEqualToString:@"noise"]) {                 // Sludge: heavy grain churns, the mud glow swells from below
    Orb(L, CGPointMake(W * .2, H), W * 1, 1.3, Fade(tint, 1.1), CGVectorMake(W * .18, H * .05), 7);
    GrainFlicker(L, sz, .13, 6000);

  } else if ([st isEqualToString:@"chrome"]) {                // Y2K Chrome: the bands of the metal flow slowly, light runs across it, glints flash
    if (overlay) { Sheen(L, sz, .3, 4, -.45 + M_PI_2); return; }
    CGFloat tilt = -.16, cw = W * cos(tilt) + H * fabs(sin(tilt)) + 40, ch = W * fabs(sin(tilt)) + H * cos(tilt) + 40, per = H * 1.1;
    NSArray<UIColor *> *metal = @[K(.10, .12, .17, 1), K(.38, .44, .55, 1), K(.16, .19, .26, 1), K(.30, .36, .47, 1), K(.08, .10, .15, 1), K(.26, .31, .42, 1)];
    const CGFloat stops[] = {0, .18, .34, .5, .62, .8};
    NSMutableArray *cols = [NSMutableArray array], *locs = [NSMutableArray array];
    for (int r = 0; r < 3; r++) for (int i = 0; i < 6; i++) { [cols addObject:(id)metal[i].CGColor]; [locs addObject:@((r + stops[i]) / 3)]; }
    [cols addObject:(id)metal[0].CGColor]; [locs addObject:@1];
    CALayer *frame = [CALayer layer]; frame.bounds = CGRectMake(0, 0, cw, ch); frame.position = CGPointMake(W / 2, H / 2);
    frame.transform = CATransform3DMakeRotation(tilt, 0, 0, 1); [L addSublayer:frame];
    CAGradientLayer *bands = [CAGradientLayer layer]; bands.colors = cols; bands.locations = locs;
    bands.startPoint = CGPointMake(.5, 0); bands.endPoint = CGPointMake(.5, 1);
    bands.bounds = CGRectMake(0, 0, cw, per * 3); bands.position = CGPointMake(cw / 2, ch / 2); [frame addSublayer:bands];
    [bands addAnimation:Loop(@"position.y", @(ch / 2), @(ch / 2 + per), 26, NO) forKey:@"flow"];   // one repeat of the bands per loop: seamless
    CGFloat ang = -.45, D = hypot(W, H) * .65;                  // two bright bands of light run across, never stopping
    for (int i = 0; i < 2; i++) {
      CAGradientLayer *b = [CAGradientLayer layer];
      b.colors = @[(id)K(1, 1, 1, 0).CGColor, (id)K(1, 1, 1, i ? .10 : .22).CGColor, (id)K(1, 1, 1, 0).CGColor];
      b.startPoint = CGPointMake(.5, 0); b.endPoint = CGPointMake(.5, 1);
      b.bounds = CGRectMake(0, 0, D * 2.4, i ? 30 : 60); b.transform = CATransform3DMakeRotation(ang, 0, 0, 1); [L addSublayer:b];
      CGFloat nx = -sin(ang), ny = cos(ang);                     // across the band
      CABasicAnimation *m = Loop(@"position", P(W / 2 - nx * D, H / 2 - ny * D), P(W / 2 + nx * D, H / 2 + ny * D), i ? 11 : 7, NO);
      m.timeOffset = i * 4; [b addAnimation:m forKey:@"run"];
    }
    UIImage *gl = GlintImage(14); uint32_t s = 20;
    for (int i = 0; i < 5; i++) {                               // glints flash where the light catches an edge
      CALayer *g = [CALayer layer]; g.contents = (__bridge id)CG(gl); g.bounds = CGRectMake(0, 0, 28, 28);
      g.position = CGPointMake(W * (.08 + Rnd(&s) * .84), H * (.05 + Rnd(&s) * .8)); g.transform = CATransform3DMakeScale(0, 0, 1); [L addSublayer:g];
      CATransform3D z = CATransform3DMakeScale(.01, .01, 1), on = CATransform3DRotate(CATransform3DMakeScale(1, 1, 1), .4, 0, 0, 1),
        off = CATransform3DRotate(CATransform3DMakeScale(.01, .01, 1), .8, 0, 0, 1);
      CFTimeInterval dur = 3.5 + Rnd(&s) * 3;
      CAKeyframeAnimation *k = Keys(@"transform", @[[NSValue valueWithCATransform3D:z], [NSValue valueWithCATransform3D:z], [NSValue valueWithCATransform3D:on],
        [NSValue valueWithCATransform3D:off], [NSValue valueWithCATransform3D:z]], @[@0, @.7, @.76, @.86, @1], dur);
      k.timeOffset = Rnd(&s) * dur; [g addAnimation:k forKey:@"glint"];
    }

  } else if ([st isEqualToString:@"aurora"]) {                // Aurora: the curtains sway and brighten, stars twinkle
    Twinkles(L, CGRectMake(0, 0, W, H * .8), 55, K(1, 1, 1, 1), 31);
    NSArray<UIColor *> *cols = @[tint, tint2, tint];
    for (int b = 0; b < 3; b++) {
      UIColor *col = Fade(cols[b], 1.8);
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
      CABasicAnimation *x = Loop(@"position.x", @(W / 2 - W * .16), @(W / 2 + W * .16), 7 + b * 2, YES); x.timeOffset = b * 4;
      CABasicAnimation *o = Loop(@"opacity", @.35, @1, 4 + b * 1.5, YES); o.timeOffset = b * 2;
      CABasicAnimation *sy = Loop(@"transform.scale.y", @.85, @1.2, 5 + b, YES);
      [l addAnimation:x forKey:@"sway"]; [l addAnimation:o forKey:@"glow"]; [l addAnimation:sy forKey:@"stretch"];
    }

  } else if ([st isEqualToString:@"rain"]) {                  // Lo-Fi Rain: rain falls in two layers, the glow in the corner breathes
    Orb(L, CGPointMake(W * .92, H * .95), W * .8, 1, Fade(tint2, 1), CGVectorMake(W * .03, H * .02), 9);
    RainSheet(L, sz, 170, 8, 18, .6, K(.8, .88, 1, .22), 1.4, .16, 41);    // far: fine and slow
    RainSheet(L, sz, 50, 22, 40, 1, K(.85, .92, 1, .42), .75, .16, 43);    // near: longer, brighter, faster
  } else if ([st isEqualToString:@"stars"]) {                 // Cosmic: the nebulae breathe, stars twinkle, a shooting star now and then
    Orb(L, CGPointMake(W * .15, H * .22), W * 1, 1, Fade(tint, 1.4), CGVectorMake(W * .12, H * .07), 10);
    Orb(L, CGPointMake(W * .9, H * .62), W * .9, 1, Fade(tint2, 1.4), CGVectorMake(W * .12, H * .08), 12);
    Twinkles(L, CGRectMake(0, 0, W, H), 90, K(1, 1, 1, 1), 52);
    ShootingStar(L, sz, 5);

  } else if ([st isEqualToString:@"tape"]) {                  // Cassette: the two hubs turn like a tape playing, light glances off the plastic
    if (!overlay) {
      CGFloat R = W * .17;
      for (int i = 0; i < 2; i++) {
        CALayer *reel = [CALayer layer]; reel.contents = (__bridge id)CG(ReelImage(R, i ? .62 : .95));
        reel.bounds = CGRectMake(0, 0, R * 2, R * 2); reel.position = CGPointMake(W * (i ? .74 : .26), H * .40); reel.opacity = .22; [L addSublayer:reel];
        [reel addAnimation:Loop(@"transform.rotation.z", @0, @(2 * M_PI), i ? 3 : 4.6, NO) forKey:@"spin"];   // the full reel turns slower
      }
    }
    Sheen(L, sz, .12, 7, .3);
    if (!overlay) GrainFlicker(L, sz, .05, 2500);

  } else if ([st isEqualToString:@"moon"]) {                  // Blood Moon: the moon's halo pulses, fog rolls along the bottom
    Orb(L, CGPointMake(W * .74, H * .17), W * .7, 1, Fade(tint, .6), CGVectorMake(0, 0), 4);
    Twinkles(L, CGRectMake(0, 0, W, H * .55), 35, K(1, .85, .8, 1), 74);
    uint32_t s = 75;
    for (int i = 0; i < 3; i++) {
      CGFloat y = H * (.82 + i * .07), r = H * .09;
      CALayer *fog = Orb(L, CGPointMake(W * .5, y), r, 3.2, K(.6, .08, .06, .55), CGVectorMake(W * (.3 + Rnd(&s) * .2), 0), 12 + i * 4);
      fog.timeOffset = i * 5;
    }

  } else if ([st isEqualToString:@"petals"]) {                // Sakura: petals blow across on the wind, tumbling as they go
    Orb(L, CGPointMake(W * .15, H * .06), W * 1, 1, K(1, .7, .85, .38), CGVectorMake(W * .08, H * .05), 7);
    UIColor *pc = Fade(tint, 2);
    UIImage *petal = DrawImage(CGSizeMake(18, 14), 0, ^(CGContextRef c) {   // a cherry petal, with the notch at its tip
      UIBezierPath *p = [UIBezierPath bezierPath];
      [p moveToPoint:CGPointMake(1, 7)];
      [p addCurveToPoint:CGPointMake(17, 3) controlPoint1:CGPointMake(4, 0) controlPoint2:CGPointMake(13, -.5)];
      [p addLineToPoint:CGPointMake(14.5, 7)]; [p addLineToPoint:CGPointMake(17, 11)];
      [p addCurveToPoint:CGPointMake(1, 7) controlPoint1:CGPointMake(13, 14.5) controlPoint2:CGPointMake(4, 14)];
      [p closePath]; [pc setFill]; [p fill];
      CGContextSaveGState(c); [p addClip]; Glow(c, CGPointMake(2, 7), 0, 9, K(1, 1, 1, .45)); CGContextRestoreGState(c);
    });
    uint32_t s = 81;
    for (int i = 0; i < 24; i++) {
      CGFloat sc = .6 + Rnd(&s) * .7, speed = 40 + Rnd(&s) * 45; CGPoint a, b;
      if (Rnd(&s) < .35) { a = CGPointMake(Rnd(&s) * W * .8, -16); b = CGPointMake(a.x + W * .7, H * (.45 + Rnd(&s) * .5)); }   // from the top
      else { a = CGPointMake(-20, -H * .1 + Rnd(&s) * H * .75); b = CGPointMake(W + 20, a.y + H * (.2 + Rnd(&s) * .35)); }    // from the left
      CALayer *holder = [CALayer layer]; holder.bounds = CGRectMake(0, 0, 18 * sc, 14 * sc); [L addSublayer:holder];
      CALayer *pl = [CALayer layer]; pl.contents = (__bridge id)CG(petal); pl.frame = holder.bounds; pl.opacity = .55 + Rnd(&s) * .45; [holder addSublayer:pl];
      Along(holder, Sway(a, b, 10 + Rnd(&s) * 24, 1 + Rnd(&s) * 1.5, Rnd(&s) * 6), hypot(b.x - a.x, b.y - a.y) / speed, Rnd(&s));
      CGFloat turn = (Rnd(&s) < .5 ? -1 : 1) * 2 * M_PI;
      CABasicAnimation *spin = Loop(@"transform.rotation.z", @0, @(turn), 3 + Rnd(&s) * 5, NO); spin.timeOffset = Rnd(&s) * 8;
      CABasicAnimation *flip = Loop(@"transform.scale.y", @1, @(-1), .7 + Rnd(&s) * 1.4, YES); flip.timeOffset = Rnd(&s) * 2;   // tumbling edge-on and over
      [holder addAnimation:spin forKey:@"spin"]; [pl addAnimation:flip forKey:@"flip"];
    }

  } else if ([st isEqualToString:@"rays"]) {                  // Deep Sea: light ripples at the surface, the rays sway with it, bubbles rise, specks sink
    uint32_t s = 91;
    if (!overlay) {
      for (int i = 0; i < 7; i++) {                             // each ray sways and brightens on its own clock, like light through moving water
        CGFloat x = Rnd(&s) * W * 1.2 - W * .1, w0 = 8 + Rnd(&s) * 30, spread = W * (.1 + Rnd(&s) * .3), rw = w0 + spread + 4;
        UIImage *ray = DrawImage(CGSizeMake(rw, H * .85), 1, ^(CGContextRef c) {
          UIBezierPath *p = [UIBezierPath bezierPath];
          [p moveToPoint:CGPointMake(2, 0)]; [p addLineToPoint:CGPointMake(2 + w0, 0)];
          [p addLineToPoint:CGPointMake(2 + w0 + spread, H * .85)]; [p addLineToPoint:CGPointMake(2 + spread * .6, H * .85)]; [p closePath];
          [p addClip]; LinearGrad(c, CGPointMake(0, 0), CGPointMake(0, H * .85), @[Fade(tint, 3.2), Fade(tint, 0)], NULL);
        });
        CALayer *l = [CALayer layer]; l.contents = (__bridge id)CG(ray); l.bounds = CGRectMake(0, 0, rw, H * .85);
        l.anchorPoint = CGPointMake((2 + w0 / 2) / rw, 0); l.position = CGPointMake(x, -4); [L addSublayer:l];
        CGFloat sw = .03 + Rnd(&s) * .04;
        CABasicAnimation *r = Loop(@"transform.rotation.z", @(-sw), @(sw), 5 + Rnd(&s) * 5, YES); r.timeOffset = Rnd(&s) * 10;
        CABasicAnimation *o = Loop(@"opacity", @.3, @1, 2.5 + Rnd(&s) * 3.5, YES); o.timeOffset = Rnd(&s) * 6;
        [l addAnimation:r forKey:@"sway"]; [l addAnimation:o forKey:@"shimmer"];
      }
      for (int k = 0; k < 2; k++) {                             // ripples of light at the surface: two nets drifting opposite ways
        CGFloat bandH = H * .2;
        UIImage *net = DrawImage(CGSizeMake(W * 2, bandH), 1, ^(CGContextRef c) {
          uint32_t q = 5 + k * 7; CGContextSetLineWidth(c, 1.4);
          for (int row = 0; row < 9; row++) {
            CGFloat y0 = row * bandH / 9 + 4, a = .16 * (1 - row / 9.0), p1 = Rnd(&q) * 6, p2 = Rnd(&q) * 6;
            int m1 = 3 + (int)(Rnd(&q) * 3), m2 = 7 + (int)(Rnd(&q) * 5);   // whole waves per screen width, so the image wraps
            [K(.75, 1, 1, a) setStroke];
            for (CGFloat x = 0; x <= W * 2; x += 3) {
              CGFloat y = y0 + 5 * sin(x / W * m1 * 2 * M_PI + p1) + 2.5 * sin(x / W * m2 * 2 * M_PI + p2);
              if (x == 0) CGContextMoveToPoint(c, x, y); else CGContextAddLineToPoint(c, x, y);
            }
            CGContextStrokePath(c);
          }
        });
        CALayer *n = [CALayer layer]; n.contents = (__bridge id)CG(net); n.bounds = CGRectMake(0, 0, W * 2, bandH);
        n.position = CGPointMake(k ? 0 : W, bandH / 2); [L addSublayer:n];
        [n addAnimation:Loop(@"position.x", @(k ? 0 : W), @(k ? W : 0), k ? 19 : 14, NO) forKey:@"drift"];
      }
      for (int i = 0; i < 26; i++) {                            // specks sinking slowly through the dark
        CGFloat r = .6 + Rnd(&s) * 1, x = Rnd(&s) * W;
        CALayer *d = [CALayer layer]; d.bounds = CGRectMake(0, 0, r * 2, r * 2); d.cornerRadius = r; d.backgroundColor = K(.8, 1, 1, 1).CGColor;
        d.opacity = .15 + Rnd(&s) * .3; [L addSublayer:d];
        Along(d, Sway(CGPointMake(x, -6), CGPointMake(x + (Rnd(&s) - .5) * 40, H + 6), 6 + Rnd(&s) * 8, .5 + Rnd(&s), Rnd(&s) * 6), 25 + Rnd(&s) * 20, Rnd(&s));
      }
    }
    UIImage *bub = SoapBubble(16);
    for (int k = 0; k < 4; k++) {                               // bubbles rise from the bottom in thin streams, and a few on their own
      BOOL stream = k < 3; CGFloat sx = W * (.12 + Rnd(&s) * .76); CFTimeInterval dur = 7 + Rnd(&s) * 3;
      for (int i = 0; i < (stream ? 6 : 8); i++) {
        CGFloat r = stream ? 1.5 + Rnd(&s) * 2.5 : 3 + Rnd(&s) * 4, x = stream ? sx + (Rnd(&s) - .5) * 8 : Rnd(&s) * W;
        CFTimeInterval d = stream ? dur : 9 + Rnd(&s) * 6; CGFloat ph = stream ? i / 6.0 + Rnd(&s) * .05 : Rnd(&s);
        CALayer *b = [CALayer layer]; b.contents = (__bridge id)CG(bub); b.bounds = CGRectMake(0, 0, r * 2, r * 2); [L addSublayer:b];
        Along(b, Sway(CGPointMake(x, H + r + 4), CGPointMake(x + (Rnd(&s) - .5) * 30, -r - 4), 2 + Rnd(&s) * 5, 2 + Rnd(&s) * 2, Rnd(&s) * 6), d, ph);
        CABasicAnimation *grow = Loop(@"transform.scale", @.7, @1.3, d, NO); grow.timeOffset = ph * d;   // bubbles swell as they near the surface
        [b addAnimation:grow forKey:@"grow"];
      }
    }

  } else if ([st isEqualToString:@"embers"]) {                // Ember: the fire below flickers, sparks rise, drift and burn out
    CALayer *fire = Orb(L, CGPointMake(W * .5, H * 1.05), W * 1.05, 1.2, Fade(tint, 1.3), CGVectorMake(W * .04, 0), 6);
    Flicker(fire, 1.7);
    CALayer *fire2 = Orb(L, CGPointMake(W * .2, H * 1.02), W * .6, 1, Fade(tint2, 1.3), CGVectorMake(W * .05, H * .01), 5);
    Flicker(fire2, 2.3);
    uint32_t s = 115;
    UIImage *spark = DrawImage(CGSizeMake(12, 12), 0, ^(CGContextRef c) { Glow(c, CGPointMake(6, 6), 0, 6, K(1, .6, .2, .9)); [K(1, .9, .6, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(4.8, 4.8, 2.4, 2.4)); });
    for (int i = 0; i < 38; i++) {
      CGFloat x = Rnd(&s) * W, sc = .5 + Rnd(&s) * .9, rise = H * (.45 + Rnd(&s) * .55);
      CFTimeInterval d = 4 + Rnd(&s) * 5; CGFloat ph = Rnd(&s);
      CALayer *p = [CALayer layer]; p.contents = (__bridge id)CG(spark); p.bounds = CGRectMake(0, 0, 12 * sc, 12 * sc); [L addSublayer:p];
      Along(p, Sway(CGPointMake(x, H + 6), CGPointMake(x + (Rnd(&s) - .3) * 70, H + 6 - rise), 6 + Rnd(&s) * 16, 1 + Rnd(&s) * 1.5, Rnd(&s) * 6), d, ph);
      CAKeyframeAnimation *o = Keys(@"opacity", @[@0, @1, @.8, @0], @[@0, @.08, @.6, @1], d); o.timeOffset = ph * d;   // flares up, then burns out
      [p addAnimation:o forKey:@"burn"];
    }
    if (!overlay) GrainFlicker(L, sz, .04, 1800);

  } else if ([st isEqualToString:@"snow"]) {                  // Snowfall: the moon glows, snow drifts down in three depths
    Orb(L, CGPointMake(W * .82, H * .07), W * .65, 1, Fade(tint2, 1.2), CGVectorMake(0, 0), 8);
    Twinkles(L, CGRectMake(0, 0, W, H * .45), 25, K(1, 1, 1, 1), 125);
    uint32_t s = 127;
    for (int layer = 0; layer < 3; layer++) {                 // far: small and slow; near: big, fast, a little blurred-looking
      CGFloat r0 = layer == 0 ? .8 : layer == 1 ? 1.5 : 2.6, a0 = layer == 0 ? .45 : layer == 1 ? .7 : .85;
      UIImage *flake = DrawImage(CGSizeMake(r0 * 4, r0 * 4), 0, ^(CGContextRef c) { Glow(c, CGPointMake(r0 * 2, r0 * 2), r0 * .6, r0 * 2, K(1, 1, 1, a0)); [K(1, 1, 1, a0) setFill]; CGContextFillEllipseInRect(c, CGRectMake(r0, r0, r0 * 2, r0 * 2)); });
      int n = layer == 0 ? 40 : layer == 1 ? 26 : 12;
      for (int i = 0; i < n; i++) {
        CGFloat x = Rnd(&s) * W, speed = (layer == 0 ? 14 : layer == 1 ? 24 : 38) * (.8 + Rnd(&s) * .4);
        CALayer *f = [CALayer layer]; f.contents = (__bridge id)CG(flake); f.bounds = CGRectMake(0, 0, r0 * 4, r0 * 4); [L addSublayer:f];
        CGPoint a = CGPointMake(x, -8), b = CGPointMake(x + (Rnd(&s) - .5) * 60, H + 8);
        Along(f, Sway(a, b, 8 + Rnd(&s) * 18, 1 + Rnd(&s) * 2, Rnd(&s) * 6), (H + 16) / speed, Rnd(&s));
      }
    }

  } else if ([st isEqualToString:@"forest"]) {                // Fireflies: they wander slowly and blink on and off, out of step
    Orb(L, CGPointMake(W * .78, H * .14), W * .6, 1, Fade(tint2, 1.2), CGVectorMake(0, 0), 9);
    uint32_t s = 135;
    UIImage *fly = DrawImage(CGSizeMake(24, 24), 0, ^(CGContextRef c) { Glow(c, CGPointMake(12, 12), 0, 12, Fade(tint, .55)); Glow(c, CGPointMake(12, 12), 0, 4, Fade(tint, 1)); });
    for (int i = 0; i < 26; i++) {
      CGFloat sc = .6 + Rnd(&s) * .7, cx = Rnd(&s) * W, cy = H * (.25 + Rnd(&s) * .65);
      CALayer *f = [CALayer layer]; f.contents = (__bridge id)CG(fly); f.bounds = CGRectMake(0, 0, 24 * sc, 24 * sc); [L addSublayer:f];
      NSMutableArray *pts = [NSMutableArray array];             // a slow loop of wandering points around where it lives
      for (int k = 0; k < 6; k++) [pts addObject:P(cx + (Rnd(&s) - .5) * 90, cy + (Rnd(&s) - .5) * 70)];
      [pts addObject:pts.firstObject];
      Along(f, pts, 14 + Rnd(&s) * 14, Rnd(&s));
      CFTimeInterval d = 2.5 + Rnd(&s) * 3;
      CAKeyframeAnimation *blink = Keys(@"opacity", @[@0, @0, @1, @1, @0, @0], @[@0, @.3, @.42, @.62, @.78, @1], d); blink.timeOffset = Rnd(&s) * d;
      [f addAnimation:blink forKey:@"blink"];
    }

  } else if ([st isEqualToString:@"vinyl"]) {                 // Vinyl: the record turns at 33 1/3, light glints across its grooves, the lamp glows
    Orb(L, CGPointMake(W * .3, -H * .05), W * 1.1, 1, Fade(tint, 1.4), CGVectorMake(W * .02, 0), 8);
    if (!overlay) {
      CGFloat R = W * .6;
      UIImage *rec = DrawImage(CGSizeMake(R * 2, R * 2), 0, ^(CGContextRef c) {
        CGPoint m = CGPointMake(R, R);
        [K(.02, .02, .02, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(0, 0, R * 2, R * 2));
        CGContextSetLineWidth(c, .5);
        for (CGFloat rr = R * .38; rr < R * .97; rr += 1.6) { [K(1, 1, 1, .035 + .03 * fmod(rr, 7) / 7) setStroke]; CGContextStrokeEllipseInRect(c, CGRectMake(m.x - rr, m.y - rr, rr * 2, rr * 2)); }
        [K(.5, .34, .14, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(m.x - R * .3, m.y - R * .3, R * .6, R * .6));
        [K(.85, .65, .3, 1) setFill]; CGContextFillRect(c, CGRectMake(m.x - R * .22, m.y - R * .05, R * .44, R * .035));   // a printed line on the label shows it turning
        [K(.85, .65, .3, 1) setFill]; CGContextFillRect(c, CGRectMake(m.x - R * .15, m.y + R * .06, R * .3, R * .025));
        [K(0, 0, 0, 1) setFill]; CGContextFillEllipseInRect(c, CGRectMake(m.x - 4, m.y - 4, 8, 8));
      });
      CALayer *record = [CALayer layer]; record.contents = (__bridge id)CG(rec); record.bounds = CGRectMake(0, 0, R * 2, R * 2);
      record.position = CGPointMake(W * 1.0, H * .76); record.opacity = .85; [L addSublayer:record];
      [record addAnimation:Loop(@"transform.rotation.z", @0, @(2 * M_PI), 1.8, NO) forKey:@"spin"];
      UIImage *shine = DrawImage(CGSizeMake(R * 2, R * 2), 0, ^(CGContextRef c) {   // the reflection stays put while the record turns under it
        CGContextAddEllipseInRect(c, CGRectMake(0, 0, R * 2, R * 2)); CGContextClip(c);
        CGContextTranslateCTM(c, R, R); CGContextRotateCTM(c, -.7);
        for (int k = 0; k < 2; k++) {
          CGContextSaveGState(c); CGContextRotateCTM(c, k * M_PI);
          UIBezierPath *w = [UIBezierPath bezierPath]; [w moveToPoint:CGPointZero];
          [w addArcWithCenter:CGPointZero radius:R startAngle:-.18 endAngle:.18 clockwise:YES]; [w closePath]; [w addClip];
          Glow(c, CGPointZero, R * .3, R, K(1, 1, 1, .1)); CGContextRestoreGState(c);
        }
      });
      CALayer *sh = [CALayer layer]; sh.contents = (__bridge id)CG(shine); sh.bounds = record.bounds; sh.position = record.position; [L addSublayer:sh];
      [sh addAnimation:Loop(@"opacity", @.6, @1, 3, YES) forKey:@"glint"];
    }
    if (!overlay) GrainFlicker(L, sz, .04, 1500);

  } else if ([st isEqualToString:@"xmas"]) {                  // Christmas: the tree's lights shimmer, the star glows, snow falls, Santa crosses the moon
    CGPoint mo = CGPointMake(W * .72, H * .17);
    Orb(L, mo, W * .5, 1, K(.8, .9, 1, .14), CGVectorMake(0, 0), 7);
    Twinkles(L, CGRectMake(0, 0, W, H * .6), 22, K(1, 1, 1, 1), 205);
    uint32_t s = 207;
    if (!overlay) {
      NSMutableArray *lit = [NSMutableArray array];             // one glowing bulb per color; small bulbs (round the back) dimmer
      for (int k = 0; k < 4; k++) {
        UIColor *col = XmasLightColor(k);
        [lit addObject:DrawImage(CGSizeMake(16, 16), 0, ^(CGContextRef c) { Glow(c, CGPointMake(8, 8), 0, 8, Fade(col, .8)); [BulbCore(col) setFill]; CGContextFillEllipseInRect(c, CGRectMake(6, 6, 4, 4)); })];
      }
      CGPoint lp[120]; CGFloat ld[120]; int lk[120], ln = XmasLights(W, H, lp, ld, lk);
      for (int i = 0; i < ln; i++) {
        CGFloat d = ld[i], sz = 4 + d * 5;
        CALayer *b = [CALayer layer]; b.contents = (__bridge id)CG(lit[lk[i]]); b.bounds = CGRectMake(0, 0, sz, sz); b.position = lp[i]; [L addSublayer:b];
        CFTimeInterval dur = 1.6 + Rnd(&s) * 2.4;                // each one shimmers softly on its own slow clock
        CABasicAnimation *sh = Loop(@"opacity", @(.45 + .3 * d), @(.6 + .4 * d), dur, YES); sh.timeOffset = Rnd(&s) * dur * 2;
        [b addAnimation:sh forKey:@"shimmer"];
      }
      Orb(L, CGPointMake(W * .2, H * .835 - H * .3 + 1), 16, 1, K(1, .85, .5, .6), CGVectorMake(0, 0), 2.6);   // the star
    }
    for (int layer = 0; layer < 3; layer++) {                 // snow in three depths
      CGFloat r0 = layer == 0 ? .8 : layer == 1 ? 1.5 : 2.6, a0 = layer == 0 ? .45 : layer == 1 ? .7 : .85;
      UIImage *flake = DrawImage(CGSizeMake(r0 * 4, r0 * 4), 0, ^(CGContextRef c) { Glow(c, CGPointMake(r0 * 2, r0 * 2), r0 * .6, r0 * 2, K(1, 1, 1, a0)); [K(1, 1, 1, a0) setFill]; CGContextFillEllipseInRect(c, CGRectMake(r0, r0, r0 * 2, r0 * 2)); });
      int n = layer == 0 ? 40 : layer == 1 ? 24 : 10;
      for (int i = 0; i < n; i++) {
        CGFloat x = Rnd(&s) * W, speed = (layer == 0 ? 14 : layer == 1 ? 24 : 38) * (.8 + Rnd(&s) * .4);
        CALayer *f = [CALayer layer]; f.contents = (__bridge id)CG(flake); f.bounds = CGRectMake(0, 0, r0 * 4, r0 * 4); [L addSublayer:f];
        Along(f, Sway(CGPointMake(x, -8), CGPointMake(x + (Rnd(&s) - .5) * 60, H + 8), 8 + Rnd(&s) * 16, 1 + Rnd(&s) * 2, Rnd(&s) * 6), (H + 16) / speed, Rnd(&s));
      }
    }
    if (!overlay) {                                             // every half minute Santa's sleigh crosses the moon, the reindeer galloping
      CGFloat sc = MIN(1.15, W / 300);
      NSMutableArray *frames = [NSMutableArray array];
      for (int f = 0; f < 2; f++) [frames addObject:(__bridge id)CG(DrawImage(CGSizeMake(136, 40), 0, ^(CGContextRef c) { SantaFrame(c, f); }))];
      CALayer *santa = [CALayer layer]; santa.contents = frames[0]; santa.bounds = CGRectMake(0, 0, 136 * sc, 40 * sc);
      santa.transform = CATransform3DMakeRotation(-.12, 0, 0, 1); santa.position = CGPointMake(-200, -200); [L addSublayer:santa];
      CAKeyframeAnimation *gallop = Keys(@"contents", frames, nil, .36); gallop.calculationMode = kCAAnimationDiscrete;
      [santa addAnimation:gallop forKey:@"gallop"];
      CGFloat x0 = -80 * sc, x1 = W + 80 * sc, y0 = H * .29, y1 = H * .06;
      NSMutableArray *pts = [NSMutableArray arrayWithObject:P(x0, y0)]; NSMutableArray *times = [NSMutableArray arrayWithObject:@0];
      for (int i = 0; i <= 36; i++) {
        CGFloat q = i / 36.0;
        [pts addObject:P(x0 + (x1 - x0) * q, y0 + (y1 - y0) * q - 16 * sin(q * M_PI) + 3 * sin(q * M_PI * 12))];
        [times addObject:@(.7 + .3 * q)];
      }
      CAKeyframeAnimation *fly = Keys(@"position", pts, times, 30); fly.timeOffset = 30 * .58;   // the first pass comes a few seconds in
      [santa addAnimation:fly forKey:@"fly"];
    }

  } else if ([st isEqualToString:@"spooky"]) {                // Halloween: the moon glows, clouds drift across it, the lanterns flicker, fog creeps, bats flap past
    CGPoint mo = CGPointMake(W * .63, H * .3); CGFloat mr = W * .22;
    Orb(L, mo, W * .7, 1, K(1, .55, .2, .16), CGVectorMake(0, 0), 8);
    if (!overlay) {
      const CGFloat clouds[3][4] = {{.38, .2, 70, 0}, {-.2, .12, 95, .45}, {.75, .17, 120, .7}};
      for (int i = 0; i < 3; i++) {
        CGFloat r = clouds[i][1] * mr;
        UIImage *wisp = DrawImage(CGSizeMake(r * 18, r * 3), 0, ^(CGContextRef c) { Wisp(c, r * 9, r * 1.5, r, K(.09, .03, .09, .78)); });
        CALayer *w = [CALayer layer]; w.contents = (__bridge id)CG(wisp); w.bounds = CGRectMake(0, 0, r * 18, r * 3);
        w.position = CGPointMake(-W * .4, mo.y + clouds[i][0] * mr); [L addSublayer:w];
        CABasicAnimation *drift = Loop(@"position.x", @(-W * .4), @(W * 1.4), clouds[i][2], NO); drift.timeOffset = clouds[i][3] * clouds[i][2];
        [w addAnimation:drift forKey:@"drift"];
      }
      for (int i = 0; i < 2; i++) { CGFloat r; CGPoint m = LanternAt(i, W, H, &r); Flicker(Orb(L, m, r * 2.4, 1, K(1, .5, .12, .35), CGVectorMake(0, 0), 3), 1.1 + i * .5); }
      UIImage *fog = DrawImage(CGSizeMake(W, 90), 0, ^(CGContextRef c) {
        uint32_t fs = 171;
        for (int i = 0; i < 9; i++) {
          CGContextSaveGState(c); CGContextTranslateCTM(c, Rnd(&fs) * W, 45 + (Rnd(&fs) - .5) * 26); CGContextScaleCTM(c, 3, 1);
          Glow(c, CGPointZero, 0, 18 + Rnd(&fs) * 14, K(.72, .6, .82, .11)); CGContextRestoreGState(c);
        }
      });
      for (int k = 0; k < 2; k++) {                             // two banks of fog drifting opposite ways, each two copies wide so it never ends
        CAReplicatorLayer *r = [CAReplicatorLayer layer]; r.instanceCount = 2; r.instanceTransform = CATransform3DMakeTranslation(W, 0, 0);
        r.frame = CGRectMake(k ? -W : 0, H * (.75 + k * .07), W * 2, 90); [L addSublayer:r];
        CALayer *f = [CALayer layer]; f.contents = (__bridge id)CG(fog); f.frame = CGRectMake(0, 0, W, 90); [r addSublayer:f];
        [r addAnimation:Loop(@"position.x", @(k ? 0 : W), @(k ? W : 0), 40 + k * 15, NO) forKey:@"creep"];
      }
    }
    NSMutableArray *batFrames = [NSMutableArray array];        // bats: three wing positions, flipped through
    for (int f = 0; f < 3; f++) [batFrames addObject:(__bridge id)CG(DrawImage(CGSizeMake(30, 26), 0, ^(CGContextRef c) { BatShape(c, 15, 14, 14, f); FillWith(c, HInk()); }))];
    NSArray *flapFrames = @[batFrames[0], batFrames[1], batFrames[2], batFrames[1]];
    uint32_t s = 331;
    for (int i = 0; i < 6; i++) {
      CGFloat sc = (7 + Rnd(&s) * 7) / 14, y0 = H * (.08 + Rnd(&s) * .4), y1 = H * (.08 + Rnd(&s) * .4); BOOL ltr = Rnd(&s) < .5;
      CFTimeInterval dur = 9 + Rnd(&s) * 9; CGFloat ph = Rnd(&s), amp = 14 + Rnd(&s) * 22, waves = 2 + Rnd(&s) * 3;
      CALayer *b = [CALayer layer]; b.contents = batFrames[1]; b.bounds = CGRectMake(0, 0, 30 * sc, 26 * sc); b.position = CGPointMake(-100, -100); [L addSublayer:b];
      Along(b, Sway(CGPointMake(ltr ? -30 : W + 30, y0), CGPointMake(ltr ? W + 30 : -30, y1), amp, waves, Rnd(&s) * 6), dur, ph);
      CAKeyframeAnimation *flap = Keys(@"contents", flapFrames, nil, .28); flap.calculationMode = kCAAnimationDiscrete; flap.timeOffset = Rnd(&s) * .28;
      [b addAnimation:flap forKey:@"flap"];
    }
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

// The current theme's artwork, drawn once per theme (nil for themes with a plain background). live = the version under the
// moving layer, without the things that move.
static UIImage *ArtImage(BOOL live) {
  static NSMutableDictionary<NSNumber *, id> *cache;
  if (!cache) cache = [NSMutableDictionary dictionary];
  NSNumber *key = @([Theme index] * 2 + (live ? 1 : 0));
  id hit = cache[key]; if (hit) return hit == NSNull.null ? nil : hit;
  NSDictionary *fx = FXSpec(); NSString *style = fx[@"bg"];
  UIImage *img = nil;
  if (style.length && ![style isEqualToString:@"plain"]) img = RenderBG(style, fx, ThemeSpec()[@"bg"], UIScreen.mainScreen.bounds.size, live);
  cache[key] = img ?: NSNull.null; return img;
}
+ (UIImage *)artImage { return ArtImage(NO); }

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
  UIImage *img = ArtImage([self animates]);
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
  FXLive *v = [[FXLive alloc] initWithImage:nil]; v.style = st; v.fx = FXSpec(); v.overlay = YES; v.alpha = 1;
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
  UIImage *art = (style.length && ![style isEqualToString:@"plain"]) ? RenderBG(style, fx, base, CGSizeMake(320, 568), NO) : nil;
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
