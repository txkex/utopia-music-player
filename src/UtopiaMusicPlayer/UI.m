#import "Common.h"
#import "LogoData.h"
#import <QuartzCore/QuartzCore.h>

static NSString *Dur(double s) { int t = (int)(s + .5); return [NSString stringWithFormat:@"%d:%02d", t / 60, t % 60]; }

// Icons drawn in code (no image files needed). Each theme picks a look: line weight, round or sharp corners, glow or pixel art (Theme iconWeight / iconSharp / iconEffect).
// 0 albums, 1 artists, 2 songs, 3 search, 4 close (chevron), 5 play, 6 pause, 7 next, 8 previous, 9 playlists, 10 lyrics,
// 11 add to playlist, 12 more, 13 download, 14 stats, 15 settings, 16 code, 17 website, 18 up next, 19 sleep, 20 home,
// 21 shuffle, 22 repeat, 23 heart, 24 heart (filled), 30 home (filled, selected tab), 31 albums (filled, selected tab).
// Generated from a drawing script so the set stays consistent; edit the shapes together.
// Pixel themes (Windows 95, Winamp, Game Boy, Commodore 64, Terminal): every icon is hand-drawn on a 16 x 16 grid (see
// dev/make_pixel_icons.py) and each dot is drawn as a whole number of screen pixels, so the edges stay crisp at any size.
static const char *PixelArt(int k) {
  switch (k) {
    case 0: return "...................##########....................##############..#............#..#....####....#..#...#....#...#..#..#......#..#..#..#..##..#..#..#..#..##..#..#..#..#......#..#..#...#....#...#..#....####....#..#............#..##############.................";
    case 1: return "......................####...........######..........######..........######..........######...........####..........................................########.......##########.....############....############...##############..##############.................";
    case 2: return "........................................#...............###.............#.##............#..#............#..#............#..#............#...............#...........#####..........######..........######..........#####........................................";
    case 3: return "....................#####..........#.....#........#.......#......#.........#.....#.........#.....#.........#.....#.........#.....#.........#......#.......#........#.....###........#####.###..............###..............###..............##.................";
    case 4: return "..................................................................##........##....###......###.....###....###.......###..###.........######...........####.............##.......................................................................................";
    case 5: return "...................................##..............###.............#####...........######..........########........#########.......#########.......########........######..........#####...........###.............##...........................................";
    case 6: return "...................................####..####......####..####......####..####......####..####......####..####......####..####......####..####......####..####......####..####......####..####......####..####......####..####...................................";
    case 7: return ".................................................................##.....##.......###....###......#####..#####....######.######...######.######...#####..#####....###....###......##.....##......................................................................";
    case 8: return ".....................................................................##.....##......###....###....#####..#####...######.######...######.######....#####..#####......###....###.......##.....##..................................................................";
    case 9: return ".................##############..##############..................................##############..##############.............................###..#######....###..#######....#............####...........#####............####...................................";
    case 10: return "..................................############...#............#..#............#..#..########..#..#............#..#..#####.....#..#............#..#............#...###.########......#.#.............##..............#...........................................";
    case 11: return "................##############..##############..................................#########.......#########.................................##....######....##....######..#######.........#######...........##..............##....................................";
    case 12: return ".................................................................................................###..###..###...###..###..###...###..###..###..................................................................................................................";
    case 13: return ".....................######........###....###.....##........##....#....##....#...##....##....##..#.....##.....#..#..#..##..#..#..#..##.##.##..#..#...######...#..##...####...##...#....##....#....##........##.....###....###........######.....................";
    case 14: return "......................................###.............###.............###.............###..###........###..###........###..###...###..###..###...###..###..###...###..###..###...###..###..###...###..###..###...###..###..###..................................";
    case 15: return ".......##..............##.........###..##..###....############....############.....##########......###....###...######....############....######...###....###......##########.....############....############....###..##..###.........##..............##.......";
    case 16: return ".........................................#...........#..###.........#...#..#.......#....#...#.....##....#...##...##.....#....##..##....#.....##...##...#....##.....#...#....#.......#..#...#.........###..#...........#.........................................";
    case 17: return ".....................######........##..##..##.....#...#..#...#...#...#....#...#..#...#....#...#.#...#......#...##################...#......#...#.#...#....#...#..#...#....#...#...#...#..#...#.....##..##..##........######.....................................";
    case 18: return ".................................##..............####..########..####..########..##..............................................##############..##############..................................##############..##############.................................";
    case 19: return "......................#.............##.............###............####............#####..........######..........#######.........#########...#....###########.....###########......#########........#######...........###.......................................";
    case 20: return ".......................##.............####...........##..##.........##....##.......##......##.....##........##...#.#........#.#....#........#......#........#......#...##...#......#...##...#......#...##...#......#...##...#......##########...................";
    case 21: return "............................#...............##..##.......######...#.....#...##.....#...#....#.......#.#..............#..............#.#............#...#....#.....#.....#...##..##.......######.............##..............#...................................";
    case 22: return "..........................#...............##......#########.#....#........##.....#........#......#...............#............#...............#......#........#.....##........#....#.#########......##...............#..........................................";
    case 23: return "..................................####....####...#....#..#....#.#......##......##..............##..............#.#............#...#..........#.....#........#.......#......#.........#....#...........#..#.............##.......................................";
    case 24: return "..................................####....####...######..######.################################################.##############...############.....##########.......########.........######...........####.............##.......................................";
    case 30: return ".......................##.............####...........######.........########.......##########.....############...##############....##########......##########......####..####......####..####......####..####......####..####......####..####...................";
    case 31: return "...................##########....................##############..##############..######....####..#####......###..####........##..####...##...##..####...##...##..####........##..#####......###..######....####..##############..##############.................";
  }
  return NULL;
}
static UIImage *PixelGlyph(int k, CGFloat s) {
  const char *a = PixelArt(k); if (!a) return nil;
  CGFloat sc = UIScreen.mainScreen.scale, d = MAX(1, lround(s * sc / 16)) / sc, side = d * 16;
  UIGraphicsBeginImageContextWithOptions(CGSizeMake(side, side), NO, sc);
  [UIColor.blackColor setFill];
  for (int y = 0; y < 16; y++) for (int x = 0; x < 16; x++) if (a[y * 16 + x] == '#') UIRectFill(CGRectMake(x * d, y * d, d, d));
  UIImage *i = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  return [i imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}

#define GP(x, y) CGPointMake(s * (x), s * (y))
#define GR(x, y, w, h) CGRectMake(s * (x), s * (y), s * (w), s * (h))
static BOOL gGlyphPlain; // set while drawing the colored tiles: no glow there
static UIImage *Glyph(int k, CGFloat s) {
  // The theme's icon look: line weight, sharp or round corners, a soft glow, or hand-drawn pixel art.
  NSString *fx = gGlyphPlain ? @"" : [Theme iconEffect]; BOOL glow = [fx isEqualToString:@"glow"], sharp = [Theme iconSharp];
  if ([fx isEqualToString:@"pixel"]) { UIImage *px = PixelGlyph(k, s); if (px) return px; }
  CGFloat wk = [Theme iconWeight];
  UIGraphicsBeginImageContextWithOptions(CGSizeMake(s, s), NO, 0);
  CGContextRef ctx = UIGraphicsGetCurrentContext();
  if (glow) CGContextSetShadowWithColor(ctx, CGSizeZero, MAX(2, s * .12), [UIColor colorWithWhite:0 alpha:.6].CGColor);
  [UIColor.blackColor setStroke]; [UIColor.blackColor setFill];
  void (^st)(UIBezierPath *, CGFloat) = ^(UIBezierPath *q, CGFloat w) {
    q.lineWidth = s * w * wk;
    q.lineCapStyle = sharp ? kCGLineCapSquare : kCGLineCapRound; q.lineJoinStyle = sharp ? kCGLineJoinMiter : kCGLineJoinRound; [q stroke];
  };
  void (^cut)(UIBezierPath *) = ^(UIBezierPath *q) {
    CGContextSaveGState(ctx); CGContextSetShadowWithColor(ctx, CGSizeZero, 0, NULL);
    CGContextSetBlendMode(ctx, kCGBlendModeClear); [q fill]; CGContextRestoreGState(ctx);
  };
  UIBezierPath *p = [UIBezierPath bezierPath];
  switch (k) {
    case 0: // albums
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.14, 0.26, 0.72, 0.62) cornerRadius:s * 0.14]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.26, 0.13)]; [p addLineToPoint:GP(0.74, 0.13)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.36, 0.43, 0.28, 0.28)]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.465, 0.535, 0.07, 0.07)]]; [p fill]; p = [UIBezierPath bezierPath];
      break;
    case 1: // artists
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.33, 0.12, 0.34, 0.34)]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.16, 0.88)]; [p addCurveToPoint:GP(0.5, 0.57) controlPoint1:GP(0.16, 0.66) controlPoint2:GP(0.32, 0.57)];
      [p addCurveToPoint:GP(0.84, 0.88) controlPoint1:GP(0.68, 0.57) controlPoint2:GP(0.84, 0.66)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 2: // songs
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.2, 0.66, 0.3, 0.22)]]; [p fill]; p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.48, 0.76)]; [p addLineToPoint:GP(0.48, 0.14)];
      [p addCurveToPoint:GP(0.78, 0.4) controlPoint1:GP(0.6, 0.2) controlPoint2:GP(0.78, 0.22)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 3: // search
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.14, 0.14, 0.56, 0.56)]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.63, 0.63)]; [p addLineToPoint:GP(0.86, 0.86)]; st(p, 0.1); p = [UIBezierPath bezierPath];
      break;
    case 4: // close
      [p moveToPoint:GP(0.2, 0.38)]; [p addLineToPoint:GP(0.5, 0.66)]; [p addLineToPoint:GP(0.8, 0.38)]; st(p, 0.09); p = [UIBezierPath bezierPath];
      break;
    case 5: // play
      [p moveToPoint:GP(0.3, 0.18)]; [p addLineToPoint:GP(0.84, 0.5)]; [p addLineToPoint:GP(0.3, 0.82)]; [p closePath];
      [p fill]; st(p, 0.1); p = [UIBezierPath bezierPath];
      break;
    case 6: // pause
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.22, 0.16, 0.2, 0.68) cornerRadius:s * 0.07]];
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.58, 0.16, 0.2, 0.68) cornerRadius:s * 0.07]]; [p fill]; p = [UIBezierPath bezierPath];
      break;
    case 7: // next
      [p moveToPoint:GP(0.1, 0.25)]; [p addLineToPoint:GP(0.48, 0.5)]; [p addLineToPoint:GP(0.1, 0.75)]; [p closePath]; [p moveToPoint:GP(0.5, 0.25)];
      [p addLineToPoint:GP(0.88, 0.5)]; [p addLineToPoint:GP(0.5, 0.75)]; [p closePath]; [p fill]; st(p, 0.07); p = [UIBezierPath bezierPath];
      break;
    case 8: // previous
      [p moveToPoint:GP(0.9, 0.25)]; [p addLineToPoint:GP(0.52, 0.5)]; [p addLineToPoint:GP(0.9, 0.75)]; [p closePath]; [p moveToPoint:GP(0.5, 0.25)];
      [p addLineToPoint:GP(0.12, 0.5)]; [p addLineToPoint:GP(0.5, 0.75)]; [p closePath]; [p fill]; st(p, 0.07); p = [UIBezierPath bezierPath];
      break;
    case 9: // playlists
      [p moveToPoint:GP(0.1, 0.2)]; [p addLineToPoint:GP(0.9, 0.2)]; [p moveToPoint:GP(0.1, 0.4)]; [p addLineToPoint:GP(0.9, 0.4)];
      [p moveToPoint:GP(0.1, 0.6)]; [p addLineToPoint:GP(0.5, 0.6)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.58, 0.74, 0.22, 0.16)]]; [p fill]; p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.78, 0.8)]; [p addLineToPoint:GP(0.78, 0.48)];
      [p addCurveToPoint:GP(0.92, 0.62) controlPoint1:GP(0.84, 0.5) controlPoint2:GP(0.92, 0.54)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 10: // lyrics
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.1, 0.14, 0.8, 0.58) cornerRadius:s * 0.2]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.3, 0.72)]; [p addLineToPoint:GP(0.26, 0.9)]; [p addLineToPoint:GP(0.48, 0.72)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.3, 0.36)]; [p addLineToPoint:GP(0.7, 0.36)]; [p moveToPoint:GP(0.3, 0.52)]; [p addLineToPoint:GP(0.56, 0.52)];
      st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 11: // add
      [p moveToPoint:GP(0.1, 0.24)]; [p addLineToPoint:GP(0.9, 0.24)]; [p moveToPoint:GP(0.1, 0.46)]; [p addLineToPoint:GP(0.6, 0.46)];
      [p moveToPoint:GP(0.1, 0.68)]; [p addLineToPoint:GP(0.46, 0.68)]; [p moveToPoint:GP(0.6, 0.7)]; [p addLineToPoint:GP(0.92, 0.7)];
      [p moveToPoint:GP(0.76, 0.54)]; [p addLineToPoint:GP(0.76, 0.86)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 12: // more
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.12, 0.42, 0.16, 0.16)]];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.42, 0.42, 0.16, 0.16)]];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.72, 0.42, 0.16, 0.16)]]; [p fill]; p = [UIBezierPath bezierPath];
      break;
    case 13: // download
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.1, 0.1, 0.8, 0.8)]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.5, 0.29)]; [p addLineToPoint:GP(0.5, 0.68)]; [p moveToPoint:GP(0.34, 0.53)]; [p addLineToPoint:GP(0.5, 0.69)];
      [p addLineToPoint:GP(0.66, 0.53)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 14: // stats
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.14, 0.5, 0.18, 0.38) cornerRadius:s * 0.06]];
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.41, 0.16, 0.18, 0.72) cornerRadius:s * 0.06]];
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.68, 0.36, 0.18, 0.52) cornerRadius:s * 0.06]]; [p fill]; p = [UIBezierPath bezierPath];
      break;
    case 15: // settings
      [p moveToPoint:GP(0.7994, 0.4198)]; [p addLineToPoint:GP(0.905, 0.4359)]; [p addLineToPoint:GP(0.905, 0.5641)]; [p addLineToPoint:GP(0.7994, 0.5802)];
      [p addLineToPoint:GP(0.7685, 0.655)]; [p addLineToPoint:GP(0.8317, 0.741)]; [p addLineToPoint:GP(0.741, 0.8317)]; [p addLineToPoint:GP(0.655, 0.7685)];
      [p addLineToPoint:GP(0.5802, 0.7994)]; [p addLineToPoint:GP(0.5641, 0.905)]; [p addLineToPoint:GP(0.4359, 0.905)];
      [p addLineToPoint:GP(0.4198, 0.7994)]; [p addLineToPoint:GP(0.345, 0.7685)]; [p addLineToPoint:GP(0.259, 0.8317)];
      [p addLineToPoint:GP(0.1683, 0.741)]; [p addLineToPoint:GP(0.2315, 0.655)]; [p addLineToPoint:GP(0.2006, 0.5802)];
      [p addLineToPoint:GP(0.095, 0.5641)]; [p addLineToPoint:GP(0.095, 0.4359)]; [p addLineToPoint:GP(0.2006, 0.4198)];
      [p addLineToPoint:GP(0.2315, 0.345)]; [p addLineToPoint:GP(0.1683, 0.259)]; [p addLineToPoint:GP(0.259, 0.1683)]; [p addLineToPoint:GP(0.345, 0.2315)];
      [p addLineToPoint:GP(0.4198, 0.2006)]; [p addLineToPoint:GP(0.4359, 0.095)]; [p addLineToPoint:GP(0.5641, 0.095)];
      [p addLineToPoint:GP(0.5802, 0.2006)]; [p addLineToPoint:GP(0.655, 0.2315)]; [p addLineToPoint:GP(0.741, 0.1683)];
      [p addLineToPoint:GP(0.8317, 0.259)]; [p addLineToPoint:GP(0.7685, 0.345)]; [p closePath]; [p fill]; st(p, 0.05); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.37, 0.37, 0.26, 0.26)]]; cut(p); p = [UIBezierPath bezierPath];
      break;
    case 16: // code
      [p moveToPoint:GP(0.32, 0.28)]; [p addLineToPoint:GP(0.1, 0.5)]; [p addLineToPoint:GP(0.32, 0.72)]; [p moveToPoint:GP(0.68, 0.28)];
      [p addLineToPoint:GP(0.9, 0.5)]; [p addLineToPoint:GP(0.68, 0.72)]; [p moveToPoint:GP(0.56, 0.2)]; [p addLineToPoint:GP(0.44, 0.8)];
      st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 17: // website
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.1, 0.1, 0.8, 0.8)]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.33, 0.1, 0.34, 0.8)]]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p moveToPoint:GP(0.12, 0.5)]; [p addLineToPoint:GP(0.88, 0.5)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 18: // up next
      [p moveToPoint:GP(0.1, 0.12)]; [p addLineToPoint:GP(0.3, 0.24)]; [p addLineToPoint:GP(0.1, 0.36)]; [p closePath];
      [p fill]; st(p, 0.05); p = [UIBezierPath bezierPath]; [p moveToPoint:GP(0.42, 0.24)]; [p addLineToPoint:GP(0.9, 0.24)]; [p moveToPoint:GP(0.1, 0.52)];
      [p addLineToPoint:GP(0.9, 0.52)]; [p moveToPoint:GP(0.1, 0.78)]; [p addLineToPoint:GP(0.9, 0.78)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 19: // sleep
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.12, 0.14, 0.74, 0.74)]]; [p fill]; p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.36, 0.02, 0.64, 0.64)]]; cut(p); p = [UIBezierPath bezierPath];
      break;
    case 20: // home
      [p moveToPoint:GP(0.5, 0.14)]; [p addLineToPoint:GP(0.87, 0.47)]; [p addLineToPoint:GP(0.78, 0.47)]; [p addLineToPoint:GP(0.78, 0.86)];
      [p addLineToPoint:GP(0.22, 0.86)]; [p addLineToPoint:GP(0.22, 0.47)]; [p addLineToPoint:GP(0.13, 0.47)]; [p closePath];
      st(p, 0.08); p = [UIBezierPath bezierPath]; [p moveToPoint:GP(0.42, 0.86)]; [p addLineToPoint:GP(0.42, 0.64)]; [p addLineToPoint:GP(0.58, 0.64)];
      [p addLineToPoint:GP(0.58, 0.86)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 21: // shuffle
      [p moveToPoint:GP(0.1, 0.28)]; [p addLineToPoint:GP(0.28, 0.28)];
      [p addCurveToPoint:GP(0.72, 0.72) controlPoint1:GP(0.5, 0.28) controlPoint2:GP(0.5, 0.72)]; [p addLineToPoint:GP(0.86, 0.72)];
      [p moveToPoint:GP(0.1, 0.72)]; [p addLineToPoint:GP(0.28, 0.72)];
      [p addCurveToPoint:GP(0.72, 0.28) controlPoint1:GP(0.5, 0.72) controlPoint2:GP(0.5, 0.28)]; [p addLineToPoint:GP(0.86, 0.28)];
      st(p, 0.08); p = [UIBezierPath bezierPath]; [p moveToPoint:GP(0.75, 0.17)]; [p addLineToPoint:GP(0.87, 0.28)]; [p addLineToPoint:GP(0.75, 0.39)];
      [p moveToPoint:GP(0.75, 0.61)]; [p addLineToPoint:GP(0.87, 0.72)]; [p addLineToPoint:GP(0.75, 0.83)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 22: // repeat
      [p moveToPoint:GP(0.14, 0.52)]; [p addLineToPoint:GP(0.14, 0.42)];
      [p addCurveToPoint:GP(0.3, 0.28) controlPoint1:GP(0.14, 0.33) controlPoint2:GP(0.2, 0.28)]; [p addLineToPoint:GP(0.84, 0.28)];
      [p moveToPoint:GP(0.86, 0.48)]; [p addLineToPoint:GP(0.86, 0.58)];
      [p addCurveToPoint:GP(0.7, 0.72) controlPoint1:GP(0.86, 0.67) controlPoint2:GP(0.8, 0.72)]; [p addLineToPoint:GP(0.16, 0.72)];
      st(p, 0.08); p = [UIBezierPath bezierPath]; [p moveToPoint:GP(0.73, 0.17)]; [p addLineToPoint:GP(0.85, 0.28)]; [p addLineToPoint:GP(0.73, 0.39)];
      [p moveToPoint:GP(0.27, 0.61)]; [p addLineToPoint:GP(0.15, 0.72)]; [p addLineToPoint:GP(0.27, 0.83)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 23: // heart
      [p moveToPoint:GP(0.5, 0.84)]; [p addCurveToPoint:GP(0.09, 0.35) controlPoint1:GP(0.2, 0.64) controlPoint2:GP(0.09, 0.5)];
      [p addCurveToPoint:GP(0.31, 0.13) controlPoint1:GP(0.09, 0.21) controlPoint2:GP(0.19, 0.13)];
      [p addCurveToPoint:GP(0.5, 0.26) controlPoint1:GP(0.4, 0.13) controlPoint2:GP(0.46, 0.18)];
      [p addCurveToPoint:GP(0.69, 0.13) controlPoint1:GP(0.54, 0.18) controlPoint2:GP(0.6, 0.13)];
      [p addCurveToPoint:GP(0.91, 0.35) controlPoint1:GP(0.81, 0.13) controlPoint2:GP(0.91, 0.21)];
      [p addCurveToPoint:GP(0.5, 0.84) controlPoint1:GP(0.91, 0.5) controlPoint2:GP(0.8, 0.64)]; [p closePath]; st(p, 0.08); p = [UIBezierPath bezierPath];
      break;
    case 24: // heart fill
      [p moveToPoint:GP(0.5, 0.84)]; [p addCurveToPoint:GP(0.09, 0.35) controlPoint1:GP(0.2, 0.64) controlPoint2:GP(0.09, 0.5)];
      [p addCurveToPoint:GP(0.31, 0.13) controlPoint1:GP(0.09, 0.21) controlPoint2:GP(0.19, 0.13)];
      [p addCurveToPoint:GP(0.5, 0.26) controlPoint1:GP(0.4, 0.13) controlPoint2:GP(0.46, 0.18)];
      [p addCurveToPoint:GP(0.69, 0.13) controlPoint1:GP(0.54, 0.18) controlPoint2:GP(0.6, 0.13)];
      [p addCurveToPoint:GP(0.91, 0.35) controlPoint1:GP(0.81, 0.13) controlPoint2:GP(0.91, 0.21)];
      [p addCurveToPoint:GP(0.5, 0.84) controlPoint1:GP(0.91, 0.5) controlPoint2:GP(0.8, 0.64)]; [p closePath]; [p fill]; p = [UIBezierPath bezierPath];
      break;
    case 30: // home sel
      [p moveToPoint:GP(0.5, 0.14)]; [p addLineToPoint:GP(0.87, 0.47)]; [p addLineToPoint:GP(0.78, 0.47)]; [p addLineToPoint:GP(0.78, 0.86)];
      [p addLineToPoint:GP(0.22, 0.86)]; [p addLineToPoint:GP(0.22, 0.47)]; [p addLineToPoint:GP(0.13, 0.47)]; [p closePath];
      [p fill]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.43, 0.63, 0.14, 0.3) cornerRadius:s * 0.04]]; cut(p); p = [UIBezierPath bezierPath];
      break;
    case 31: // albums sel
      [p moveToPoint:GP(0.26, 0.13)]; [p addLineToPoint:GP(0.74, 0.13)]; st(p, 0.08); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(0.1, 0.22, 0.8, 0.7) cornerRadius:s * 0.16]]; [p fill]; p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.34, 0.41, 0.32, 0.32)]]; cut(p); p = [UIBezierPath bezierPath];
      [p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(0.455, 0.525, 0.09, 0.09)]]; [p fill]; p = [UIBezierPath bezierPath];
      break;
  }
  UIImage *i = UIGraphicsGetImageFromCurrentImageContext();
  UIGraphicsEndImageContext();
  return [i imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}
#undef GP
#undef GR

// Buttons dip a little under the finger and spring back when let go.
@interface PressFX : NSObject @end
@implementation PressFX
+ (void)down:(UIView *)b {
  [UIView animateWithDuration:.12 delay:0 options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                   animations:^{ b.transform = CGAffineTransformMakeScale(.86, .86); } completion:nil];
}
+ (void)up:(UIView *)b {
  [UIView animateWithDuration:.4 delay:0 usingSpringWithDamping:.45 initialSpringVelocity:0 options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                   animations:^{ b.transform = CGAffineTransformIdentity; } completion:nil];
}
@end
static void Springy(UIControl *b) {
  [b addTarget:[PressFX class] action:@selector(down:) forControlEvents:UIControlEventTouchDown | UIControlEventTouchDragEnter];
  [b addTarget:[PressFX class] action:@selector(up:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel | UIControlEventTouchDragExit];
}

// A rounded colored tile with a white glyph (Downloads / Listening Stats / Settings / smart playlists):
// an iOS-style rounded square with a soft top-to-bottom gradient of the color.
static UIImage *IconTile(int k, UIColor *color) {
  static NSMutableDictionary<NSString *, UIImage *> *cache;
  if (!cache) cache = [NSMutableDictionary dictionary];
  CGFloat cr = 0, cg = 0, cb = 0, ca = 1;
  if (![color getRed:&cr green:&cg blue:&cb alpha:&ca]) { CGFloat w = 0; [color getWhite:&w alpha:&ca]; cr = cg = cb = w; }
  NSString *key = [NSString stringWithFormat:@"%ld-%d-%.3f-%.3f-%.3f", (long)[Theme index], k, cr, cg, cb]; // per theme, and the same glyph can come in different colors
  if (cache[key]) return cache[key];
  const CGFloat S = 56, G = 30;
  gGlyphPlain = YES; UIImage *g = Glyph(k, G); gGlyphPlain = NO; // no glow inside a tile
  NSString *look = [Theme tileStyle]; // grad, flat or gloss
  UIGraphicsBeginImageContextWithOptions(CGSizeMake(S, S), NO, 0);
  CGContextRef ctx = UIGraphicsGetCurrentContext();
  CGContextSaveGState(ctx);
  UIBezierPath *shape = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, S, S) cornerRadius:S * .2237 * MIN(1.3, [Theme radius])]; // square for Windows 95, Zune...
  [shape addClip];
  BOOL flat = [look isEqualToString:@"flat"];
  CGFloat comps[8] = {flat ? cr : MIN(1, cr * 1.15 + .07), flat ? cg : MIN(1, cg * 1.15 + .07), flat ? cb : MIN(1, cb * 1.15 + .07), 1,
                      flat ? cr : cr * .82, flat ? cg : cg * .82, flat ? cb : cb * .82, 1};
  CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
  CGGradientRef grad = CGGradientCreateWithColorComponents(cs, comps, NULL, 2);
  CGContextDrawLinearGradient(ctx, grad, CGPointZero, CGPointMake(0, S), 0);
  CGGradientRelease(grad); CGColorSpaceRelease(cs);
  if ([look isEqualToString:@"gloss"]) { // a shine across the top half, like an Aqua / Aero button
    [[UIColor colorWithWhite:1 alpha:.3] setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(-S * .3, -S * .62, S * 1.6, S * 1.12)] fill];
  }
  CGContextRestoreGState(ctx);
  CGContextSaveGState(ctx);
  CGContextTranslateCTM(ctx, 0, S); CGContextScaleCTM(ctx, 1, -1); // CGContextClipToMask wants a bottom-left origin
  CGRect r = CGRectMake((S - G) / 2, (S - G) / 2, G, G);
  CGContextClipToMask(ctx, r, g.CGImage);
  [UIColor.whiteColor setFill]; CGContextFillRect(ctx, r);
  CGContextRestoreGState(ctx);
  UIImage *i = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  cache[key] = i; return i;
}

#pragma mark - Small helpers (toast, name prompt, add to playlist, download)

static void Toast(NSString *msg) {
  UIWindow *w = UIApplication.sharedApplication.keyWindow; if (!w) return;
  UILabel *l = [UILabel new]; l.text = msg; l.textColor = UIColor.whiteColor; l.font = [UIFont boldSystemFontOfSize:14]; l.textAlignment = NSTextAlignmentCenter;
  CGFloat r = 0, g = 0, b = 0, a = 1; if (![BG getRed:&r green:&g blue:&b alpha:&a]) { [BG getWhite:&r alpha:&a]; g = b = r; }
  CGFloat lum = .3 * r + .59 * g + .11 * b; // the theme's page color, unless it is too light for white text
  l.backgroundColor = lum > .35 ? [UIColor colorWithWhite:.12 alpha:.96] : [BG colorWithAlphaComponent:.97];
  l.layer.borderColor = [ACCENT colorWithAlphaComponent:.55].CGColor; l.layer.borderWidth = 1;
  l.layer.cornerRadius = MIN(16, RAD(16)); l.clipsToBounds = YES; l.numberOfLines = 2;
  CGSize sz = [l sizeThatFits:CGSizeMake(w.bounds.size.width - 80, 60)];
  l.frame = CGRectMake(0, 0, MIN(w.bounds.size.width - 40, sz.width + 32), sz.height + 18);
  l.center = CGPointMake(w.bounds.size.width / 2, w.bounds.size.height - 150); l.alpha = 0; [w addSubview:l];
  [UIView animateWithDuration:.2 animations:^{ l.alpha = 1; } completion:^(BOOL f) {
    [UIView animateWithDuration:.3 delay:1.6 options:0 animations:^{ l.alpha = 0; } completion:^(BOOL f2) { [l removeFromSuperview]; }];
  }];
}

static void NamePrompt(UIViewController *vc, NSString *title, NSString *text, NSString *button, void (^done)(NSString *name)) {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleAlert];
  [a addTextFieldWithConfigurationHandler:^(UITextField *f) { f.placeholder = @"Name"; f.text = text; f.autocapitalizationType = UITextAutocapitalizationTypeWords; f.clearButtonMode = UITextFieldViewModeWhileEditing; }];
  __weak UIAlertController *wa = a;
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [a addAction:[UIAlertAction actionWithTitle:button style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { done(wa.textFields.firstObject.text ?: @""); }]];
  [vc presentViewController:a animated:YES completion:nil];
}

static void AddToPlaylist(UIViewController *vc, NSArray<Track *> *tracks) {
  if (!tracks.count) return;
  Playlists *pl = [Playlists shared];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Add to playlist" message:tracks.count > 1 ? [NSString stringWithFormat:@"%lu songs", (unsigned long)tracks.count] : nil preferredStyle:UIAlertControllerStyleActionSheet];
  [a addAction:[UIAlertAction actionWithTitle:@"New Playlist\u2026" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    NamePrompt(vc, @"New Playlist", nil, @"Create", ^(NSString *n) {
      Playlist *p = [pl create:n]; [pl add:tracks to:p];
      Toast([NSString stringWithFormat:@"Added to \u201C%@\u201D", p.name]);
    });
  }]];
  for (Playlist *p in pl.all) {
    [a addAction:[UIAlertAction actionWithTitle:p.name style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
      NSInteger n = [pl add:tracks to:p];
      Toast(n ? [NSString stringWithFormat:@"Added to \u201C%@\u201D", p.name] : [NSString stringWithFormat:@"Already in \u201C%@\u201D", p.name]);
    }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [vc presentViewController:a animated:YES completion:nil];
}

// Saves Jellyfin songs to this iPod at the Download quality chosen in Settings. On-device songs are skipped (they're already here).
static void DownloadTracks(NSArray<Track *> *tracks) {
  if (![Jellyfin shared].loggedIn) { Toast(@"Sign in to Jellyfin in Settings to download songs"); return; }
  NSMutableArray *jf = [NSMutableArray array];
  for (Track *t in tracks) if (t.itemId.length) [jf addObject:t];
  if (!jf.count) { Toast(@"Those songs are already on this iPod"); return; }
  NSInteger n = [[Downloads shared] download:jf];
  NSArray *names = QualityNames();
  if (n) Toast([NSString stringWithFormat:@"Downloading %@ %@ \u00B7 %@", FormatCount(n), n == 1 ? @"song" : @"songs", names[MAX(0, MIN((NSInteger)names.count - 1, [Settings intFor:@"downloadQuality"]))]]);
  else Toast(@"Already downloaded or downloading");
}

static void PlayNext(NSArray<Track *> *t) {
  if (!t.count) return;
  BOOL had = [Player shared].current != nil; [[Player shared] playNext:t];
  if (had) Toast(t.count == 1 ? @"Playing next" : [NSString stringWithFormat:@"%@ songs playing next", FormatCount((NSInteger)t.count)]);
}
static void PlayLater(NSArray<Track *> *t) {
  if (!t.count) return;
  BOOL had = [Player shared].current != nil; [[Player shared] playLater:t];
  if (had) Toast(t.count == 1 ? @"Added to Up Next" : [NSString stringWithFormat:@"%@ songs added to Up Next", FormatCount((NSInteger)t.count)]);
}

// Top-bar buttons: Add and Download show as icons, anything else as text.
static UIBarButtonItem *BarItem(NSString *title, id target, SEL action) {
  int g = [title isEqualToString:@"Add"] ? 11 : ([title isEqualToString:@"Download"] ? 13 : -1);
  if (g < 0) return [[UIBarButtonItem alloc] initWithTitle:title style:UIBarButtonItemStylePlain target:target action:action];
  UIBarButtonItem *b = [[UIBarButtonItem alloc] initWithImage:Glyph(g, 24) style:UIBarButtonItemStylePlain target:target action:action];
  b.accessibilityLabel = [title isEqualToString:@"Add"] ? @"Add to playlist" : title;
  return b;
}
// The app's icon and name, for the top of Home.
static UIView *LogoTitle(void) {
  UIImage *icon = [UIImage imageNamed:@"AppIcon60x60"];
  UILabel *l = [UILabel new]; l.text = @"Utopia"; l.textColor = UIColor.whiteColor; l.font = [UIFont systemFontOfSize:20 weight:UIFontWeightHeavy];
  [l sizeToFit];
  CGFloat iw = icon ? 28 : 0, gap = icon ? 8 : 0, w = iw + gap + l.bounds.size.width;
  UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 32)];
  if (icon) {
    UIImageView *iv = [[UIImageView alloc] initWithImage:icon]; iv.frame = CGRectMake(0, 2, 28, 28);
    iv.layer.cornerRadius = 7; iv.clipsToBounds = YES; [v addSubview:iv];
  }
  l.frame = CGRectMake(iw + gap, 0, l.bounds.size.width, 32); [v addSubview:l];
  v.accessibilityLabel = @"Utopia"; v.isAccessibilityElement = YES;
  return v;
}
static void OpenSettings(UIViewController *vc) { [vc.navigationController pushViewController:[SettingsVC new] animated:YES]; }

// Removes songs from this iPod after asking. Synced songs are deleted; Jellyfin songs only lose their download.
static void DeleteFromIPod(UIViewController *vc, NSString *what, NSArray<Track *> *tracks) {
  NSInteger local = 0, jf = 0;
  for (Track *t in tracks) { if (t.itemId.length) { if ([[Downloads shared] isDownloaded:t]) jf++; } else if (t.persistentID) local++; }
  if (!local && !jf) { Toast(@"Nothing on this iPod to delete"); return; }
  NSInteger n = local + jf;
  NSString *msg = [NSString stringWithFormat:@"%@ %@ will be removed from this iPod. This can't be undone.%@", FormatCount(n), n == 1 ? @"song" : @"songs",
                   jf ? @"\nJellyfin songs stay on your server." : @""];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"Delete \u201C%@\u201D?", what] message:msg preferredStyle:UIAlertControllerStyleAlert];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [a addAction:[UIAlertAction actionWithTitle:@"Delete" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) {
    [[Library shared] deleteTracks:tracks done:^(NSInteger deleted, NSInteger failed) {
      if (failed && !deleted) Toast(@"iOS wouldn't delete those songs");
      else if (failed) Toast([NSString stringWithFormat:@"Deleted %@ \u00B7 %@ couldn't be deleted", FormatCount(deleted), FormatCount(failed)]);
      else Toast(deleted == 1 ? @"Deleted 1 song" : [NSString stringWithFormat:@"Deleted %@ songs", FormatCount(deleted)]);
      if (deleted && vc.navigationController.topViewController == vc && vc.navigationController.viewControllers.count > 1 && [what isEqualToString:vc.title])
        [vc.navigationController popViewControllerAnimated:YES]; // the album or artist page you were on is gone
    }];
  }]];
  [vc presentViewController:a animated:YES completion:nil];
}

// Press and hold an album: queue it, shuffle it, add it to a playlist or download it.
static void AlbumOptions(UIViewController *vc, Album *al) {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:al.title message:al.artist preferredStyle:UIAlertControllerStyleActionSheet];
  [a addAction:[UIAlertAction actionWithTitle:@"Play Next" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { PlayNext(al.tracks); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Play Later" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { PlayLater(al.tracks); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Shuffle" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [[Player shared] shuffleQueue:al.tracks]; }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Add to Playlist\u2026" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { AddToPlaylist(vc, al.tracks); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Download" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { DownloadTracks(al.tracks); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Delete from iPod" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { DeleteFromIPod(vc, al.title ?: @"Album", al.tracks); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [vc presentViewController:a animated:YES completion:nil];
}

// Recent searches: the songs, albums and artists you opened from Search (newest first, at most 15), shown with their
// pictures while the search bar is empty. Each is {k: song / album / artist, id: the song's uid (for an album, its first
// song's), or the artist's name}.
static NSString *const RecentsChangedNotification = @"RecentSearchesChanged";
static NSArray<NSDictionary *> *RecentList(void) { return [[NSUserDefaults standardUserDefaults] arrayForKey:@"recentItems"] ?: @[]; }
static void RecentSave(NSArray<NSDictionary *> *a) {
  [[NSUserDefaults standardUserDefaults] setObject:a forKey:@"recentItems"];
  [[NSNotificationCenter defaultCenter] postNotificationName:RecentsChangedNotification object:nil];
}
static void RecentRemove(NSDictionary *it) {
  NSMutableArray *a = [NSMutableArray array];
  for (NSDictionary *x in RecentList()) if (![x isEqual:it]) [a addObject:x];
  RecentSave(a);
}
static void RecentAdd(NSDictionary *it) {
  if (![it[@"id"] length]) return;
  NSMutableArray *a = [NSMutableArray arrayWithObject:it];
  for (NSDictionary *x in RecentList()) if (![x isEqual:it]) [a addObject:x];
  while (a.count > 15) [a removeLastObject];
  RecentSave(a);
}

// Lets you pick a picture from the Photos library (no permission prompt: iOS runs the picker out of process).
@interface PhotoPicker : NSObject <UIImagePickerControllerDelegate, UINavigationControllerDelegate>
@property (nonatomic, copy) void (^done)(UIImage *img);
@property (nonatomic, strong) PhotoPicker *keep; // keeps the picker's delegate alive while it is on screen
+ (void)pickFrom:(UIViewController *)vc done:(void (^)(UIImage *img))done;
@end
@implementation PhotoPicker
+ (void)pickFrom:(UIViewController *)vc done:(void (^)(UIImage *))done {
  if (![UIImagePickerController isSourceTypeAvailable:UIImagePickerControllerSourceTypePhotoLibrary]) { Toast(@"Photos aren't available"); return; }
  PhotoPicker *p = [PhotoPicker new]; p.done = done; p.keep = p;
  UIImagePickerController *c = [UIImagePickerController new];
  c.sourceType = UIImagePickerControllerSourceTypePhotoLibrary; c.delegate = p;
  [vc presentViewController:c animated:YES completion:nil];
}
- (void)imagePickerController:(UIImagePickerController *)c didFinishPickingMediaWithInfo:(NSDictionary<NSString *, id> *)info {
  UIImage *i = info[UIImagePickerControllerOriginalImage];
  [c dismissViewControllerAnimated:YES completion:^{ if (i && self.done) self.done(i); self.keep = nil; }];
}
- (void)imagePickerControllerDidCancel:(UIImagePickerController *)c { [c dismissViewControllerAnimated:YES completion:^{ self.keep = nil; }]; }
@end

#pragma mark - Row model + cell

@interface Row : NSObject
@property (nonatomic, copy) NSString *title, *sub;
@property (nonatomic, strong) Track *art;
@property (nonatomic, strong) UIImage *image;                    // shown instead of the track's cover (an icon, or a playlist's own photo)
@property (nonatomic, strong) Track *song;                       // set on song rows: a small arrow shows when the song is downloaded
@property (nonatomic) BOOL round, dim, chevron;
@property (nonatomic, copy) void (^tap)(UIViewController *);
@property (nonatomic, copy) NSArray<Track *> *(^tracks)(void);   // enables the "Playlist" and "Download" swipe actions
@property (nonatomic, copy) void (^del)(void);                   // enables the "Delete" swipe action
@property (nonatomic, copy) void (^rename)(UIViewController *);  // enables the "Rename" swipe action
@property (nonatomic) BOOL erasable;                             // songs, albums, artists: a "Delete" swipe that removes r.tracks from this iPod
@property (nonatomic, copy) NSDictionary *recent;                // opening it from Search adds it to the recent searches
@end
@implementation Row @end
@interface Sec : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, strong) NSArray<Row *> *rows;
@end
@implementation Sec @end
static Sec *S(NSString *t, NSArray *r) { Sec *s = [Sec new]; s.title = t; s.rows = r; return s; }

@interface RowCell : UITableViewCell
@property (nonatomic, strong) UIImageView *art;
@property (nonatomic, copy) NSString *token;
@property (nonatomic) BOOL round;
@end
@implementation RowCell
- (instancetype)initWithStyle:(UITableViewCellStyle)st reuseIdentifier:(NSString *)r {
  self = [super initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:r];
  self.backgroundColor = [Theme cellFill];
  self.textLabel.textColor = UIColor.whiteColor; self.textLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
  self.detailTextLabel.textColor = DIM; self.detailTextLabel.font = [UIFont systemFontOfSize:13];
  _art = [UIImageView new]; _art.clipsToBounds = YES; _art.contentMode = UIViewContentModeScaleAspectFill; [self.contentView addSubview:_art];
  UIView *sel = [UIView new]; sel.backgroundColor = [Theme selection]; self.selectedBackgroundView = sel;
  return self;
}
- (void)layoutSubviews {
  [super layoutSubviews];
  CGFloat h = self.contentView.bounds.size.height, w = self.contentView.bounds.size.width, s = h - 16;
  _art.frame = CGRectMake(16, 8, s, s); _art.layer.cornerRadius = _round ? s / 2 : MIN(s / 2, RAD(5));
  CGFloat x = _art.hidden ? 16 : 16 + s + 12;
  CGRect f = self.textLabel.frame; f.origin.x = x; f.size.width = w - x - 12; self.textLabel.frame = f;
  f = self.detailTextLabel.frame; f.origin.x = x; f.size.width = w - x - 12; self.detailTextLabel.frame = f;
  self.separatorInset = UIEdgeInsetsMake(0, x, 0, 0);
}
@end

#pragma mark - Generic list (songs, artists, search, playlists, album and artist pages, downloads)

@interface ListVC : UITableViewController <UISearchResultsUpdating, UISearchBarDelegate>
@property (nonatomic, copy) NSArray<Sec *> *(^build)(NSString *);
@property (nonatomic, copy) NSString *emptyText;
// watchesDownloads: rebuilds as downloads progress (Downloads screen, Playlists tab). ownEmpty: always show emptyText, never the library's loading status.
@property (nonatomic) BOOL searchable, indexed, showSettings, showsCount, watchesDownloads, ownEmpty;
// Optional header with artwork, three text lines and Play / Shuffle buttons (albums and playlists).
@property (nonatomic, copy) NSArray<NSString *> *(^headLines)(void);
@property (nonatomic, copy) NSArray<Track *> *(^headTracks)(void);
@property (nonatomic, copy) UIImage *(^headImage)(void);              // optional own photo for the header (playlists)
@property (nonatomic, copy) void (^headTap)(UIViewController *);      // tapping the header picture (playlists: choose a photo)
@property (nonatomic, copy) void (^headLine2Tap)(UIViewController *); // tapping the second header line (album pages: open the artist)
@property (nonatomic, copy) NSString *leftTitle, *rightTitle;
@property (nonatomic, copy) void (^leftTap)(UIViewController *);
@property (nonatomic, copy) void (^rightTap)(UIViewController *);
@property (nonatomic, copy) NSString *rightTitle2;                     // optional second button, to the left of the first (album pages: Download)
@property (nonatomic, copy) void (^rightTap2)(UIViewController *);
@property (nonatomic, copy) NSArray<NSString *> *segments;            // optional switch under the title (Downloads: Songs / Albums / Artists)
@property (nonatomic) NSInteger segment;                               // which one is picked; build reads it
@property (nonatomic, copy) NSString *segmentKey;                      // remembered in NSUserDefaults under this key
@end

@implementation ListVC {
  NSArray<Sec *> *_secs; NSString *_q;
}
- (instancetype)init { return [super initWithStyle:UITableViewStylePlain]; }
- (void)viewDidLoad {
  [super viewDidLoad];
  UITableView *tv = self.tableView;
  tv.backgroundColor = BG; tv.backgroundView = [Theme backgroundView]; tv.separatorColor = [Theme separator]; tv.rowHeight = 64;
  tv.sectionIndexColor = ACCENT; tv.sectionIndexBackgroundColor = UIColor.clearColor;
  tv.contentInset = UIEdgeInsetsMake(0, 0, 76, 0); tv.scrollIndicatorInsets = tv.contentInset;
  [tv registerClass:[RowCell class] forCellReuseIdentifier:@"r"];
  if (self.searchable) {
    UISearchController *sc = [[UISearchController alloc] initWithSearchResultsController:nil];
    sc.searchResultsUpdater = self; sc.searchBar.delegate = self; sc.obscuresBackgroundDuringPresentation = NO;
    sc.searchBar.barStyle = UIBarStyleBlack; sc.searchBar.tintColor = ACCENT; sc.searchBar.placeholder = @"Songs, albums, artists";
    self.navigationItem.searchController = sc; self.navigationItem.hidesSearchBarWhenScrolling = NO;
    self.definesPresentationContext = YES;
  }
  if (self.rightTitle) {
    UIBarButtonItem *r1 = BarItem(self.rightTitle, self, @selector(rightTapped));
    if (self.rightTitle2) {
      UIBarButtonItem *r2 = BarItem(self.rightTitle2, self, @selector(right2Tapped));
      self.navigationItem.rightBarButtonItems = @[r1, r2]; // r1 is the right-most
    } else self.navigationItem.rightBarButtonItem = r1;
  }
  if (self.leftTitle) self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:self.leftTitle style:UIBarButtonItemStylePlain target:self action:@selector(leftTapped)];
  self.navigationItem.leftItemsSupplementBackButton = YES; // keeps the Back button next to a left-hand action such as Download
  if (self.headLines) self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  if (self.segments.count && !self.headLines) {
    if (self.segmentKey) self.segment = [[NSUserDefaults standardUserDefaults] integerForKey:self.segmentKey];
    self.segment = MAX(0, MIN((NSInteger)self.segments.count - 1, self.segment));
    UIView *h = [[UIView alloc] initWithFrame:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 52)];
    UISegmentedControl *sg = [[UISegmentedControl alloc] initWithItems:self.segments];
    sg.selectedSegmentIndex = self.segment; sg.tintColor = ACCENT;
    sg.frame = CGRectMake(16, 10, h.bounds.size.width - 32, 32); sg.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [sg addTarget:self action:@selector(segmentChanged:) forControlEvents:UIControlEventValueChanged];
    [h addSubview:sg]; tv.tableHeaderView = h;
  }
  NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
  [nc addObserver:self selector:@selector(reload) name:LibraryChangedNotification object:nil];
  [nc addObserver:self selector:@selector(reload) name:PlaylistsChangedNotification object:nil];
  [nc addObserver:self selector:@selector(downloadsChanged) name:DownloadsChangedNotification object:nil];
  if (self.searchable) [nc addObserver:self selector:@selector(reload) name:RecentsChangedNotification object:nil];
  if (self.watchesDownloads) [nc addObserver:self selector:@selector(progressTick) name:DownloadProgressNotification object:nil];
  [self reload];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)viewWillAppear:(BOOL)a { [super viewWillAppear:a]; if (_secs) [self.tableView reloadData]; } // refreshes the downloaded arrows
- (void)rightTapped { if (self.rightTap) self.rightTap(self); }
- (void)segmentChanged:(UISegmentedControl *)sg {
  self.segment = sg.selectedSegmentIndex;
  if (self.segmentKey) [[NSUserDefaults standardUserDefaults] setInteger:self.segment forKey:self.segmentKey];
  [self reload];
}
- (void)leftTapped { if (self.leftTap) self.leftTap(self); }
- (void)right2Tapped { if (self.rightTap2) self.rightTap2(self); }
- (void)searchBarSearchButtonClicked:(UISearchBar *)sb { [sb resignFirstResponder]; }
- (void)updateSearchResultsForSearchController:(UISearchController *)sc { _q = sc.searchBar.text; [self reload]; }
- (void)downloadsChanged { if (self.watchesDownloads) [self reload]; else [self.tableView reloadData]; } // cheap: only the visible rows are redrawn
// Progress ticks twice a second: only the visible subtitles change, so a swipe in progress isn't interrupted by a full reload.
- (void)progressTick {
  NSArray<Sec *> *old = _secs, *neu = self.build ? self.build(_q ?: @"") : @[];
  BOOL same = neu.count == old.count;
  for (NSUInteger i = 0; same && i < neu.count; i++) same = neu[i].rows.count == old[i].rows.count;
  if (!same) { [self reload]; return; }
  _secs = neu;
  for (NSIndexPath *ip in self.tableView.indexPathsForVisibleRows) {
    UITableViewCell *c = [self.tableView cellForRowAtIndexPath:ip];
    if (c && ip.section < (NSInteger)neu.count && ip.row < (NSInteger)neu[ip.section].rows.count) c.detailTextLabel.text = neu[ip.section].rows[ip.row].sub;
  }
}
- (void)reload {
  _secs = self.build ? self.build(_q ?: @"") : @[];
  NSInteger n = 0; for (Sec *s in _secs) n += s.rows.count;
  UILabel *l = nil;
  if (!n) {
    l = [UILabel new]; l.numberOfLines = 0; l.textAlignment = NSTextAlignmentCenter; l.textColor = DIM; l.font = [UIFont systemFontOfSize:15];
    NSString *st = [Library shared].status;
    l.text = (!self.headLines && !self.ownEmpty && st) ? st : (_q.length ? @"No results" : (self.emptyText ?: @"Nothing here yet"));
  }
  [Theme backdrop:self.tableView message:l];   // the theme's artwork (kept running across reloads), with the empty-list message on top
  if (self.showsCount) {
    UILabel *f = nil;
    if (n) {
      f = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 64)];
      f.textAlignment = NSTextAlignmentCenter; f.textColor = DIM; f.font = [UIFont systemFontOfSize:15];
      f.text = [NSString stringWithFormat:@"%@ %@", FormatCount(n), n == 1 ? @"Song" : @"Songs"];
    }
    self.tableView.tableFooterView = f;
  }
  if (self.headLines) self.tableView.tableHeaderView = [self header];
  [self.tableView reloadData];
}
- (UIView *)header {
  CGFloat W = UIScreen.mainScreen.bounds.size.width;
  NSArray<Track *> *tr = self.headTracks ? self.headTracks() : @[];
  NSArray<NSString *> *lines = self.headLines ? self.headLines() : @[];
  CGFloat A = MIN(220, floor(W * .56)), y = 18;
  UIView *h = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 10)]; h.clipsToBounds = YES;
  // Backdrop: the cover again, blurred, fading into the page at the bottom.
  UIView *back = [UIView new]; back.userInteractionEnabled = NO; [h addSubview:back];
  UIImageView *bd = [UIImageView new]; bd.contentMode = UIViewContentModeScaleAspectFill; bd.clipsToBounds = YES; bd.alpha = .6; [back addSubview:bd];
  UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]]; [back addSubview:blur];
  // The cover, with a soft shadow.
  UIView *box = [[UIView alloc] initWithFrame:CGRectMake((W - A) / 2, y, A, A)];
  box.layer.shadowColor = UIColor.blackColor.CGColor; box.layer.shadowOpacity = .6; box.layer.shadowRadius = 16; box.layer.shadowOffset = CGSizeMake(0, 10);
  box.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:box.bounds cornerRadius:RAD(10)].CGPath;
  UIImageView *iv = [[UIImageView alloc] initWithFrame:box.bounds];
  iv.image = [Art placeholder]; iv.layer.cornerRadius = RAD(10); iv.clipsToBounds = YES; iv.contentMode = UIViewContentModeScaleAspectFill;
  [box addSubview:iv]; [h addSubview:box];
  UIImage *own = self.headImage ? self.headImage() : nil;
  if (own) { iv.image = own; bd.image = own; }
  else if (tr.firstObject) [Art image:tr.firstObject size:440 done:^(UIImage *i) { if (i) { iv.image = i; bd.image = i; } }];
  if (self.headTap) {
    iv.userInteractionEnabled = YES; [iv addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(headTapped)]];
    UILabel *cam = [[UILabel alloc] initWithFrame:CGRectMake(0, A - 26, A, 26)];
    cam.text = own ? @"Change photo" : @"Add photo"; cam.textAlignment = NSTextAlignmentCenter; cam.textColor = UIColor.whiteColor;
    cam.font = [UIFont boldSystemFontOfSize:12]; cam.backgroundColor = [UIColor colorWithWhite:0 alpha:.55]; [iv addSubview:cam];
  }
  y += A + 16;
  // Title (up to two lines), then the accent line (tappable on album pages), then details.
  if (lines.count > 0) {
    UILabel *t = [UILabel new]; t.text = lines[0]; t.numberOfLines = 2; t.textAlignment = NSTextAlignmentCenter;
    t.font = [UIFont boldSystemFontOfSize:22]; t.textColor = UIColor.whiteColor;
    CGFloat th = MIN(56, ceil([t sizeThatFits:CGSizeMake(W - 40, 60)].height));
    t.frame = CGRectMake(20, y, W - 40, th); [h addSubview:t]; y += th + 3;
  }
  if (lines.count > 1) {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(20, y, W - 40, 22)];
    l.text = lines[1]; l.textAlignment = NSTextAlignmentCenter; l.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium]; l.textColor = ACCENT;
    if (self.headLine2Tap) { l.userInteractionEnabled = YES; [l addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(line2Tapped)]]; }
    [h addSubview:l]; y += 24;
  }
  if (lines.count > 2) {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(20, y, W - 40, 18)];
    l.text = lines[2]; l.textAlignment = NSTextAlignmentCenter; l.font = [UIFont systemFontOfSize:13]; l.textColor = DIM;
    [h addSubview:l]; y += 20;
  }
  y += 14;
  // Play (filled with the theme color) and Shuffle (glass).
  CGFloat bw = MIN(150, floor((W - 52) / 2));
  UIButton *play = [UIButton buttonWithType:UIButtonTypeSystem]; play.frame = CGRectMake(W / 2 - 6 - bw, y, bw, 42);
  play.backgroundColor = ACCENT; play.tintColor = UIColor.whiteColor; play.layer.cornerRadius = MIN(21, RAD(21));
  [play setImage:Glyph(5, 14) forState:UIControlStateNormal]; [play setTitle:@"  Play" forState:UIControlStateNormal];
  play.titleLabel.font = [UIFont boldSystemFontOfSize:16]; [play addTarget:self action:@selector(playAll) forControlEvents:UIControlEventTouchUpInside];
  UIButton *shuf = [UIButton buttonWithType:UIButtonTypeSystem]; shuf.frame = CGRectMake(W / 2 + 6, y, bw, 42);
  shuf.backgroundColor = [UIColor colorWithWhite:1 alpha:.14]; shuf.tintColor = ACCENT; shuf.layer.cornerRadius = MIN(21, RAD(21));
  [shuf setImage:Glyph(21, 18) forState:UIControlStateNormal]; [shuf setTitle:@"  Shuffle" forState:UIControlStateNormal];
  shuf.titleLabel.font = [UIFont boldSystemFontOfSize:16]; [shuf addTarget:self action:@selector(shuffleAll) forControlEvents:UIControlEventTouchUpInside];
  [h addSubview:play]; [h addSubview:shuf];
  y += 42 + 18;
  h.frame = CGRectMake(0, 0, W, y);
  back.frame = h.bounds; bd.frame = back.bounds; blur.frame = back.bounds;
  CAGradientLayer *fade = [CAGradientLayer layer]; fade.frame = back.bounds;
  fade.colors = @[(id)UIColor.blackColor.CGColor, (id)UIColor.blackColor.CGColor, (id)UIColor.clearColor.CGColor]; fade.locations = @[@0, @.55, @1];
  back.layer.mask = fade;
  return h;
}
- (void)line2Tapped { if (self.headLine2Tap) self.headLine2Tap(self); }
- (void)headTapped { if (self.headTap) self.headTap(self); }
- (void)playAll { NSArray *t = self.headTracks ? self.headTracks() : nil; if (!t.count) return; [Player shared].shuffle = NO; [[Player shared] playQueue:t index:0]; }
- (void)shuffleAll { NSArray *t = self.headTracks ? self.headTracks() : nil; if (!t.count) return; [[Player shared] shuffleQueue:t]; }

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return _secs.count; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return _secs[s].rows.count; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s { return _secs[s].title.length ? _secs[s].title : nil; }
- (NSArray *)sectionIndexTitlesForTableView:(UITableView *)tv { return self.indexed ? [_secs valueForKey:@"title"] : nil; }
- (void)tableView:(UITableView *)tv willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s {
  UITableViewHeaderFooterView *h = (UITableViewHeaderFooterView *)v;
  h.backgroundView = [UIView new]; h.backgroundView.backgroundColor = UIColor.clearColor; h.textLabel.textColor = ACCENT;   // see-through: the theme shows behind
  h.textLabel.layer.shadowColor = UIColor.blackColor.CGColor; h.textLabel.layer.shadowOpacity = .6; h.textLabel.layer.shadowRadius = 3; h.textLabel.layer.shadowOffset = CGSizeZero;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  RowCell *c = [tv dequeueReusableCellWithIdentifier:@"r" forIndexPath:ip];
  Row *r = _secs[ip.section].rows[ip.row];
  NSString *sub = r.sub;
  if (r.song && [[Downloads shared] isDownloaded:r.song]) sub = [sub stringByAppendingString:@" \u00B7 \u2193"]; // saved on this iPod
  c.textLabel.text = r.title; c.detailTextLabel.text = sub; c.round = r.round; c.art.hidden = !(r.art || r.image);
  c.accessoryType = r.chevron ? UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
  c.contentView.alpha = r.dim ? .4 : 1; c.selectionStyle = r.tap ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
  c.token = nil;
  if (r.image) c.art.image = r.image;
  else if (r.art) {
    c.art.image = [Art placeholder];
    NSString *tok = [NSString stringWithFormat:@"%p", r]; c.token = tok;
    [Art image:r.art size:112 done:^(UIImage *i) { if (i && [c.token isEqualToString:tok]) c.art.image = i; }];
  }
  return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  Row *r = _secs[ip.section].rows[ip.row];
  if (self.searchable && r.recent) RecentAdd(r.recent); // what you open from Search shows up there next time
  if (r.tap) r.tap(self);
}
- (UISwipeActionsConfiguration *)tableView:(UITableView *)tv trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)ip {
  Row *r = _secs[ip.section].rows[ip.row]; NSMutableArray *acts = [NSMutableArray array];
  if (r.del) {
    UIContextualAction *a = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Delete" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { r.del(); done(YES); }];
    [acts addObject:a];
  } else if (r.erasable && r.tracks) {
    UIContextualAction *a = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Delete" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { DeleteFromIPod(self, r.title ?: @"", r.tracks()); done(NO); }];
    [acts addObject:a];
  }
  if (r.rename) {
    UIContextualAction *a = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Rename" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { r.rename(self); done(YES); }];
    a.backgroundColor = [UIColor colorWithWhite:.35 alpha:1]; [acts addObject:a];
  }
  if (r.tracks) {
    UIContextualAction *a = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Playlist" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { AddToPlaylist(self, r.tracks()); done(YES); }];
    a.backgroundColor = ACCENT; [acts addObject:a];
    if ([Jellyfin shared].loggedIn) { // only offered while something in the row can still be downloaded
      BOOL need = NO;
      for (Track *t in r.tracks()) if (t.itemId.length && ![[Downloads shared] isDownloaded:t]) { need = YES; break; }
      if (need) {
        UIContextualAction *d = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Download" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { DownloadTracks(r.tracks()); done(YES); }];
        d.backgroundColor = [UIColor colorWithRed:.2 green:.45 blue:.85 alpha:1]; [acts addObject:d];
      }
    }
  }
  return acts.count ? [UISwipeActionsConfiguration configurationWithActions:acts] : nil;
}
// Swipe right on a song, album or artist: Play Next / Play Later.
- (UISwipeActionsConfiguration *)tableView:(UITableView *)tv leadingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)ip {
  Row *r = _secs[ip.section].rows[ip.row];
  NSArray<Track *> *(^tracks)(void) = r.tracks;
  Track *song = r.song;
  if (!tracks && song) tracks = ^NSArray<Track *> *{ return @[song]; };
  if (!tracks) return nil;
  UIContextualAction *nx = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Play Next" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { PlayNext(tracks()); done(YES); }];
  nx.backgroundColor = [UIColor colorWithRed:.45 green:.3 blue:.85 alpha:1];
  UIContextualAction *lt = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Later" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { PlayLater(tracks()); done(YES); }];
  lt.backgroundColor = [UIColor colorWithRed:.95 green:.55 blue:.15 alpha:1];
  return [UISwipeActionsConfiguration configurationWithActions:@[nx, lt]];
}
@end

#pragma mark - Row and page builders

// The year from the files / Jellyfin; if none of them has one, what was found online (see OnlineInfo).
static NSInteger AlbumYear(Album *a) { for (Track *t in a.tracks) if (t.year > 0) return t.year; return [[OnlineInfo shared] cachedYearFor:a.tracks.firstObject]; }
static NSArray<Track *> *ArtistTracks(Artist *x) { NSMutableArray *a = [NSMutableArray array]; for (Album *al in x.albums) [a addObjectsFromArray:al.tracks]; return a; }
static Artist *FindArtist(NSString *name) {
  if (!name.length) return nil;
  for (Artist *x in [Library shared].artists) if ([x.name caseInsensitiveCompare:name] == NSOrderedSame) return x;
  return nil;
}
static Album *FindAlbum(Track *t) {
  if (!t) return nil;
  NSArray<Album *> *all = [Library shared].albums;
  for (Album *a in all) if ([a.tracks.firstObject.key isEqual:t.key]) return a;
  for (Album *a in all) if ([a.title isEqual:t.album] && ([a.artist isEqual:t.albumArtist] || [a.artist isEqual:t.artist])) return a;
  return nil;
}
// An artist's albums, newest first (albums without a year go last, by title).
static NSArray<Album *> *AlbumsByYear(NSArray<Album *> *albums) {
  return [albums sortedArrayUsingComparator:^NSComparisonResult(Album *x, Album *y) {
    NSInteger a = AlbumYear(x), b = AlbumYear(y);
    if (a != b) { if (!a) return NSOrderedDescending; if (!b) return NSOrderedAscending; return a > b ? NSOrderedAscending : NSOrderedDescending; }
    return [x.title localizedCaseInsensitiveCompare:y.title];
  }];
}

static ListVC *ArtistDetail(Artist *x);
static Row *AlbumRow(Album *a);
static Row *SongRow(Track *t, NSArray<Track *> *queue);

static ListVC *AlbumDetail(Album *a) {
  ListVC *v = [ListVC new]; v.title = a.title;
  if (!AlbumYear(a) && a.tracks.count) { // no year anywhere: look it up, then redraw the header
    __weak ListVC *wv = v;
    [[OnlineInfo shared] yearFor:a.tracks.firstObject done:^(NSInteger y) { if (y > 0) [wv reload]; }];
  }
  v.headTracks = ^NSArray *{ return a.tracks; };
  v.headLines = ^NSArray *{
    double total = 0; for (Track *t in a.tracks) total += t.duration;
    NSMutableArray *bits = [NSMutableArray arrayWithObject:@"Album"];
    NSInteger yr = AlbumYear(a); if (yr) [bits addObject:[NSString stringWithFormat:@"%ld", (long)yr]];
    [bits addObject:[NSString stringWithFormat:@"%lu %@, %@", (unsigned long)a.tracks.count, a.tracks.count == 1 ? @"song" : @"songs", FormatDuration(total)]];
    NSString *q = a.tracks.firstObject.quality; if (q.length) [bits addObject:q];
    return @[a.title ?: @"", a.artist ?: @"", [bits componentsJoinedByString:@" \u00B7 "]];
  };
  v.headLine2Tap = ^(UIViewController *vc) { // the artist's name opens their page
    Artist *x = FindArtist(a.artist); if (x) [vc.navigationController pushViewController:ArtistDetail(x) animated:YES];
  };
  v.rightTitle = @"Add"; v.rightTap = ^(UIViewController *vc) { AddToPlaylist(vc, a.tracks); };
  v.rightTitle2 = @"Download"; v.rightTap2 = ^(UIViewController *vc) { DownloadTracks(a.tracks); };
  v.build = ^NSArray *(NSString *q) {
    // Songs, split by disc when the album has more than one.
    NSMutableArray *out = [NSMutableArray array], *rows = [NSMutableArray array];
    NSInteger discs = 0, lastDisc = NSIntegerMin;
    for (Track *t in a.tracks) if (t.disc != lastDisc) { discs++; lastDisc = t.disc; }
    lastDisc = NSIntegerMin; NSInteger i = 0;
    for (Track *t in a.tracks) {
      if (discs > 1 && t.disc != lastDisc) {
        if (rows.count) [out addObject:S([NSString stringWithFormat:@"Disc %ld", (long)MAX(1, lastDisc)], rows)];
        rows = [NSMutableArray array]; lastDisc = t.disc;
      }
      Row *r = [Row new]; NSInteger idx = i++;
      r.title = [NSString stringWithFormat:@"%ld  %@", (long)(t.number ?: idx + 1), t.title];
      NSString *who = t.artist.length ? t.artist : a.artist;
      r.sub = who.length ? [NSString stringWithFormat:@"%@ \u00B7 %@", who, Dur(t.duration)] : Dur(t.duration); r.song = t;
      r.tap = ^(UIViewController *vc) { [[Player shared] playQueue:a.tracks index:idx]; };
      r.tracks = ^NSArray *{ return @[t]; };
      [rows addObject:r];
    }
    if (rows.count) [out addObject:S(discs > 1 ? [NSString stringWithFormat:@"Disc %ld", (long)MAX(1, lastDisc)] : nil, rows)];
    // More albums by the same artist.
    Artist *x = FindArtist(a.artist); NSMutableArray *more = [NSMutableArray array];
    for (Album *o in AlbumsByYear(x.albums)) if (o != a && ![o.title isEqual:a.title]) [more addObject:AlbumRow(o)];
    if (more.count) [out addObject:S([NSString stringWithFormat:@"More by %@", a.artist], more)];
    return out;
  };
  return v;
}
static Row *AlbumRow(Album *a) {
  Row *r = [Row new]; r.title = a.title;
  NSInteger yr = AlbumYear(a);
  r.sub = yr ? [NSString stringWithFormat:@"%@ \u00B7 %ld", a.artist, (long)yr] : [NSString stringWithFormat:@"%@ \u00B7 %lu songs", a.artist, (unsigned long)a.tracks.count];
  r.art = a.tracks.firstObject; if (r.art.uid) r.recent = @{@"k": @"album", @"id": r.art.uid};
  r.tap = ^(UIViewController *vc) { [vc.navigationController pushViewController:AlbumDetail(a) animated:YES]; };
  r.tracks = ^NSArray *{ return a.tracks; }; r.erasable = YES;
  return r;
}
static ListVC *ArtistDetail(Artist *x) {
  ListVC *v = [ListVC new]; v.title = x.name;
  v.headTracks = ^NSArray *{ return ArtistTracks(x); };
  v.headLines = ^NSArray *{
    NSUInteger n = 0; for (Album *a in x.albums) n += a.tracks.count;
    return @[x.name ?: @"", @"Artist", [NSString stringWithFormat:@"%lu %@ \u00B7 %@ %@", (unsigned long)x.albums.count, x.albums.count == 1 ? @"album" : @"albums",
                                         FormatCount((NSInteger)n), n == 1 ? @"song" : @"songs"]];
  };
  v.rightTitle = @"Add"; v.rightTap = ^(UIViewController *vc) { AddToPlaylist(vc, ArtistTracks(x)); };
  v.rightTitle2 = @"Download"; v.rightTap2 = ^(UIViewController *vc) { DownloadTracks(ArtistTracks(x)); };
  v.build = ^NSArray *(NSString *q) {
    NSMutableArray *out = [NSMutableArray array];
    // Top songs: the artist's most played, when there are any plays yet.
    NSDictionary<NSString *, NSNumber *> *pc = [[Stats shared] playCounts];
    NSMutableArray<Track *> *played = [NSMutableArray array];
    for (Track *t in ArtistTracks(x)) if (pc[t.uid].integerValue > 0) [played addObject:t];
    [played sortUsingComparator:^NSComparisonResult(Track *a, Track *b) { return [pc[b.uid] compare:pc[a.uid]]; }];
    if (played.count > 5) [played removeObjectsInRange:NSMakeRange(5, played.count - 5)];
    if (played.count) {
      NSMutableArray *rows = [NSMutableArray array];
      for (Track *t in played) {
        Row *r = SongRow(t, played); NSInteger n = pc[t.uid].integerValue;
        r.sub = [NSString stringWithFormat:@"%@ \u00B7 %ld %@", t.album, (long)n, n == 1 ? @"play" : @"plays"];
        [rows addObject:r];
      }
      [out addObject:S(@"Top Songs", rows)];
    }
    NSMutableArray *rows = [NSMutableArray array]; for (Album *a in AlbumsByYear(x.albums)) [rows addObject:AlbumRow(a)];
    [out addObject:S(@"Albums", rows)];
    return out;
  };
  return v;
}
static Row *ArtistRow(Artist *x) {
  NSUInteger n = 0; for (Album *a in x.albums) n += a.tracks.count;
  Row *r = [Row new]; r.title = x.name; r.round = YES; r.art = x.albums.firstObject.tracks.firstObject;
  if (x.name.length) r.recent = @{@"k": @"artist", @"id": x.name};
  r.sub = [NSString stringWithFormat:@"%lu albums \u00B7 %lu songs", (unsigned long)x.albums.count, (unsigned long)n];
  r.tap = ^(UIViewController *vc) { [vc.navigationController pushViewController:ArtistDetail(x) animated:YES]; };
  r.tracks = ^NSArray *{ return ArtistTracks(x); }; r.erasable = YES;
  return r;
}
static Row *SongRow(Track *t, NSArray<Track *> *queue) {
  Row *r = [Row new]; r.title = t.title; r.sub = [NSString stringWithFormat:@"%@ \u00B7 %@", t.artist, t.album]; r.art = t; r.song = t;
  if (t.uid) r.recent = @{@"k": @"song", @"id": t.uid};
  r.tap = ^(UIViewController *vc) { [[Player shared] playQueue:queue index:[queue indexOfObject:t]]; };
  r.tracks = ^NSArray *{ return @[t]; }; r.erasable = YES;
  return r;
}
// What albums are sorted and lettered by (Settings > Sort albums by): 0 album artist, 1 title, 2 artist (the first song's).
static NSString *AlbumSortName(Album *a, NSInteger mode) {
  if (mode == 1) return a.title ?: @"";
  if (mode == 2) { NSString *s = a.tracks.firstObject.artist; return s.length ? s : (a.artist ?: @""); }
  return a.artist ?: @"";
}
static NSString *Letter(NSString *s) {
  NSString *c = s.length ? [[s substringToIndex:1] stringByFoldingWithOptions:NSDiacriticInsensitiveSearch locale:nil].uppercaseString : @"#";
  unichar u = c.length ? [c characterAtIndex:0] : '#'; return (u >= 'A' && u <= 'Z') ? c : @"#";
}
static NSArray<Sec *> *Grouped(NSArray *items, NSString *(^name)(id), Row *(^mk)(id)) {
  NSMutableDictionary *g = [NSMutableDictionary dictionary];
  for (id it in items) { NSString *L = Letter(name(it)); NSMutableArray *a = g[L]; if (!a) { a = [NSMutableArray array]; g[L] = a; } [a addObject:mk(it)]; }
  NSArray *keys = [g.allKeys sortedArrayUsingComparator:^NSComparisonResult(NSString *x, NSString *y) {
    if ([x isEqual:@"#"]) return NSOrderedDescending; if ([y isEqual:@"#"]) return NSOrderedAscending; return [x compare:y];
  }];
  NSMutableArray *out = [NSMutableArray array]; for (NSString *k in keys) [out addObject:S(k, g[k])]; return out;
}
UIViewController *MakeArtistScreen(NSString *name) { Artist *x = FindArtist(name); return x ? ArtistDetail(x) : nil; }
UIViewController *MakeAlbumScreen(NSString *uid) { Album *a = FindAlbum([[Library shared] trackForUID:uid]); return a ? AlbumDetail(a) : nil; }
static BOOL Hit(NSString *s, NSString *q) { return s.length && [s rangeOfString:q options:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch].location != NSNotFound; }

#pragma mark - Downloads (helpers; the screen is after the album views)

// Downloaded songs as albums and artists, made from the saved songs only, so their pages show and play what is on this iPod.
static NSString *DLArtist(Track *t) { return t.albumArtist.length ? t.albumArtist : (t.artist.length ? t.artist : @"Unknown Artist"); }
static NSArray<Album *> *DLAlbums(NSArray<Track *> *tracks) {
  NSMutableDictionary<NSString *, NSMutableArray *> *g = [NSMutableDictionary dictionary]; NSMutableArray *order = [NSMutableArray array];
  for (Track *t in tracks) {
    NSString *k = [NSString stringWithFormat:@"%@\n%@", DLArtist(t), t.album ?: @""];
    NSMutableArray *a = g[k]; if (!a) { a = [NSMutableArray array]; g[k] = a; [order addObject:k]; }
    [a addObject:t];
  }
  NSMutableArray<Album *> *out = [NSMutableArray array];
  for (NSString *k in order) {
    NSArray *tr = [g[k] sortedArrayUsingComparator:^NSComparisonResult(Track *a, Track *b) {
      if (a.disc != b.disc) return a.disc < b.disc ? NSOrderedAscending : NSOrderedDescending;
      if (a.number != b.number) return a.number < b.number ? NSOrderedAscending : NSOrderedDescending;
      return [a.title localizedCaseInsensitiveCompare:b.title];
    }];
    Track *f = tr.firstObject; Album *al = [Album new];
    al.title = f.album.length ? f.album : @"Unknown Album"; al.artist = DLArtist(f); al.tracks = tr;
    [out addObject:al];
  }
  NSInteger mode = [Settings intFor:@"albumSort"];   // same order as the Albums tab
  [out sortUsingComparator:^NSComparisonResult(Album *a, Album *b) {
    NSComparisonResult r = [AlbumSortName(a, mode) localizedCaseInsensitiveCompare:AlbumSortName(b, mode)];
    return r != NSOrderedSame ? r : (mode == 1 ? [a.artist localizedCaseInsensitiveCompare:b.artist] : [a.title localizedCaseInsensitiveCompare:b.title]);
  }];
  return out;
}
static NSArray<Artist *> *DLArtists(NSArray<Album *> *albums) {
  NSMutableDictionary<NSString *, NSMutableArray *> *by = [NSMutableDictionary dictionary];
  for (Album *al in albums) { NSMutableArray *a = by[al.artist]; if (!a) { a = [NSMutableArray array]; by[al.artist] = a; } [a addObject:al]; }
  NSMutableArray<Artist *> *out = [NSMutableArray array];
  for (NSString *name in [by.allKeys sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)]) {
    Artist *x = [Artist new]; x.name = name; x.albums = by[name]; [out addObject:x];
  }
  return out;
}
static void RemoveDownloads(NSArray<Track *> *tracks) { for (Track *t in tracks) [[Downloads shared] remove:t]; }
// What is downloading right now and what failed, shown under the list.
static NSArray<Sec *> *DLStatusSecs(void) {
  Downloads *dl = [Downloads shared]; NSMutableArray *out = [NSMutableArray array];
  NSArray<Track *> *pend = dl.pending, *fail = dl.failed;
  if (pend.count) {   // in progress and failed go at the bottom
      NSMutableArray *rows = [NSMutableArray array];
      for (Track *t in pend) {
        Row *r = [Row new]; r.title = t.title; r.art = t;
        double p = [dl progressFor:t]; unsigned long long got = [dl bytesFor:t];
        NSString *st = p >= 0 ? [NSString stringWithFormat:@"%d%%", (int)(p * 100)] : (got ? FormatBytes(got) : @"Waiting…");
        r.sub = [NSString stringWithFormat:@"%@ · %@", t.artist, st];
        r.del = ^{ [[Downloads shared] cancel:t]; };
        [rows addObject:r];
      }
      [out addObject:S([NSString stringWithFormat:@"Downloading · %@", FormatCount((NSInteger)pend.count)], rows)];
    }
    if (fail.count) {
      NSMutableArray *rows = [NSMutableArray array];
      for (Track *t in fail) {
        Row *r = [Row new]; r.title = t.title; r.art = t;
        r.sub = [NSString stringWithFormat:@"%@ · %@ · tap to retry", t.artist, [dl failureFor:t] ?: @"Failed"];
        r.tap = ^(UIViewController *vc) { [[Downloads shared] retry:t]; };
        r.del = ^{ [[Downloads shared] cancel:t]; };
        [rows addObject:r];
      }
      [out addObject:S(@"Failed", rows)];
    }
  return out;
}

#pragma mark - Playlist pages

static ListVC *PlaylistDetail(Playlist *p) {
  ListVC *v = [ListVC new]; v.title = p.name;
  __weak ListVC *wv = v;
  v.headTracks = ^NSArray *{ return [[Playlists shared] tracksIn:p]; };
  v.headImage = ^UIImage *{ return [[Playlists shared] photoFor:p]; };
  v.headTap = ^(UIViewController *vc) { // tap the picture to add, change or remove the playlist's photo
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Playlist photo" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [a addAction:[UIAlertAction actionWithTitle:@"Choose from Photos\u2026" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
      [PhotoPicker pickFrom:vc done:^(UIImage *img) { [[Playlists shared] setPhoto:img for:p]; }];
    }]];
    if ([[Playlists shared] photoFor:p])
      [a addAction:[UIAlertAction actionWithTitle:@"Remove Photo" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { [[Playlists shared] setPhoto:nil for:p]; }]];
    [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [vc presentViewController:a animated:YES completion:nil];
  };
  v.headLines = ^NSArray *{
    NSArray<Track *> *t = [[Playlists shared] tracksIn:p]; double total = 0; for (Track *x in t) total += x.duration;
    return @[p.name ?: @"", @"Playlist", [NSString stringWithFormat:@"%lu songs \u00B7 %d min", (unsigned long)p.items.count, (int)(total / 60 + .5)]];
  };
  v.emptyText = @"No songs yet.\nSwipe any song, album or artist and tap Playlist,\nor tap Add on the Now Playing screen.";
  v.rightTitle = @"Rename";
  v.rightTap = ^(UIViewController *vc) {
    NamePrompt(vc, @"Rename Playlist", p.name, @"Save", ^(NSString *n) { [[Playlists shared] rename:p to:n]; wv.title = p.name; });
  };
  v.rightTitle2 = @"Download"; v.rightTap2 = ^(UIViewController *vc) { DownloadTracks([[Playlists shared] tracksIn:p]); };
  v.build = ^NSArray *(NSString *q) {
    NSArray<Track *> *avail = [[Playlists shared] tracksIn:p]; NSMutableArray *rows = [NSMutableArray array];
    for (NSUInteger i = 0; i < p.items.count; i++) {
      NSDictionary *it = p.items[i]; Track *t = [[Library shared] trackForUID:it[@"uid"]]; NSInteger idx = (NSInteger)i;
      Row *r;
      if (t) { r = SongRow(t, avail); r.tracks = nil; }
      else { r = [Row new]; r.title = it[@"title"]; r.sub = [NSString stringWithFormat:@"%@ \u00B7 not in the current music source", it[@"artist"]]; r.dim = YES; }
      r.del = ^{ [[Playlists shared] removeItemAt:idx from:p]; };
      [rows addObject:r];
    }
    return @[S(nil, rows)];
  };
  return v;
}

// Import: a list of server / on-device playlists to pick from. Each dictionary has id, name, sub and (on-device) items.
static void ShowImportList(UIViewController *vc, NSString *title, NSArray<NSDictionary *> *lists) {
  ListVC *v = [ListVC new]; v.title = title; v.ownEmpty = YES; v.emptyText = @"No playlists found.";
  __weak ListVC *wv = v;
  v.build = ^NSArray *(NSString *q) {
    NSMutableArray *rows = [NSMutableArray array];
    for (NSDictionary *l in lists) {
      Row *r = [Row new]; r.title = l[@"name"]; r.sub = l[@"sub"];
      r.tap = ^(UIViewController *c) {
        void (^finish)(NSArray<NSDictionary *> *, NSString *) = ^(NSArray<NSDictionary *> *items, NSString *err) {
          if (err || !items.count) { Toast(err ?: @"That playlist is empty"); return; }
          Playlist *p = [[Playlists shared] create:l[@"name"] items:items];
          Toast([NSString stringWithFormat:@"Imported \u201C%@\u201D \u00B7 %lu songs", p.name, (unsigned long)p.items.count]);
          [wv.navigationController popViewControllerAnimated:YES];
        };
        if (l[@"items"]) finish(l[@"items"], nil);
        else { Toast(@"Importing\u2026"); [[Jellyfin shared] fetchPlaylistItems:l[@"id"] done:finish]; }
      };
      [rows addObject:r];
    }
    return @[S(nil, rows)];
  };
  [vc.navigationController pushViewController:v animated:YES];
}

// The playlists made in the Music app on this iPod. Songs are matched by the same id the on-device library uses.
static void DevicePlaylists(void (^done)(NSArray<NSDictionary *> *lists, NSString *err)) {
  [MPMediaLibrary requestAuthorization:^(MPMediaLibraryAuthorizationStatus s) {
    if (s != MPMediaLibraryAuthorizationStatusAuthorized) { dispatch_async(dispatch_get_main_queue(), ^{ done(nil, @"Allow Music access in Settings."); }); return; }
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
      NSMutableArray *lists = [NSMutableArray array];
      for (MPMediaPlaylist *pl in [MPMediaQuery playlistsQuery].collections) {
        NSMutableArray *items = [NSMutableArray array];
        for (MPMediaItem *m in pl.items) {
          if (!m.assetURL) continue;
          [items addObject:@{@"uid": [NSString stringWithFormat:@"lo:%llu", m.persistentID], @"title": m.title ?: @"", @"artist": m.artist ?: @"",
                             @"album": m.albumTitle ?: @"", @"dur": @(m.playbackDuration)}];
        }
        if (!items.count) continue;
        NSString *name = [pl valueForProperty:MPMediaPlaylistPropertyName];
        [lists addObject:@{@"id": [NSString stringWithFormat:@"%llu", pl.persistentID], @"name": name.length ? name : @"Playlist",
                           @"sub": [NSString stringWithFormat:@"%@ %@", FormatCount((NSInteger)items.count), items.count == 1 ? @"song" : @"songs"], @"items": items}];
      }
      dispatch_async(dispatch_get_main_queue(), ^{ done(lists, nil); });
    });
  }];
}

#pragma mark - Importing playlist files

// Reads the files, finds their songs in the library, then saves the playlist (one file) or lets you pick (several, or an iTunes library).
static void ImportPlaylistData(UIViewController *vc, NSArray<NSDictionary *> *files) { // each: data, name
  Library *lib = [Library shared]; NSArray<Track *> *songs = lib.songs;
  if (!songs.count) { // e.g. opened from another app while Utopia was still starting: import as soon as the library is in
    Toast(@"Importing once your library has loaded…");
    __block id obs = [[NSNotificationCenter defaultCenter] addObserverForName:LibraryChangedNotification object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *n) {
      if (![Library shared].songs.count) return;
      [[NSNotificationCenter defaultCenter] removeObserver:obs]; obs = nil;
      ImportPlaylistData(vc, files);
    }];
    return;
  }
  Toast(@"Reading playlist\u2026");
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    NSMutableArray *lists = [NSMutableArray array]; NSString *firstErr = nil;
    for (NSDictionary *f in files) {
      NSString *err = nil; NSArray *ls = [PlaylistFiles listsInData:f[@"data"] name:f[@"name"] error:&err];
      if (!ls && !firstErr) firstErr = err;
      for (NSDictionary *l in ls) {
        NSArray *entries = l[@"entries"]; NSArray *items = [PlaylistFiles match:entries songs:songs];
        [lists addObject:@{@"name": l[@"name"], @"items": items, @"total": @(entries.count),
                           @"sub": [NSString stringWithFormat:@"%@ of %@ songs found", FormatCount((NSInteger)items.count), FormatCount((NSInteger)entries.count)]}];
      }
    }
    dispatch_async(dispatch_get_main_queue(), ^{
      if (!lists.count) { Toast(firstErr ?: @"No playlists found in that file"); return; }
      if (lists.count > 1) { ShowImportList(vc, @"Playlist Files", lists); return; }
      NSDictionary *l = lists.firstObject; NSArray *items = l[@"items"]; NSInteger total = [l[@"total"] integerValue];
      if (!items.count) { Toast([NSString stringWithFormat:@"None of the %@ songs in \u201C%@\u201D are in your library", FormatCount(total), l[@"name"]]); return; }
      Playlist *p = [[Playlists shared] create:l[@"name"] items:items];
      NSString *miss = (NSInteger)items.count < total ? [NSString stringWithFormat:@" \u00B7 %@ not in your library", FormatCount(total - (NSInteger)items.count)] : @"";
      Toast([NSString stringWithFormat:@"Imported \u201C%@\u201D \u00B7 %@ songs%@", p.name, FormatCount((NSInteger)p.items.count), miss]);
    });
  });
}
static void ImportPlaylistURLs(UIViewController *vc, NSArray<NSURL *> *urls) {
  NSMutableArray *files = [NSMutableArray array];
  for (NSURL *u in urls) {
    BOOL scoped = [u startAccessingSecurityScopedResource]; // files opened in place from another app or Files
    NSData *d = [NSData dataWithContentsOfURL:u];
    if (scoped) [u stopAccessingSecurityScopedResource];
    if (d) [files addObject:@{@"data": d, @"name": u.lastPathComponent ?: @"Playlist"}];
  }
  if (files.count) ImportPlaylistData(vc, files); else Toast(@"Couldn't open that file");
}

static void SaveLyricsFiles(NSArray<NSURL *> *urls); // below: .lrc files picked or opened go to the Lyrics folder

@interface PlaylistPicker : NSObject <UIDocumentPickerDelegate>
@property (nonatomic, weak) UIViewController *vc;
@end
@implementation PlaylistPicker
- (void)documentPicker:(UIDocumentPickerViewController *)c didPickDocumentsAtURLs:(NSArray<NSURL *> *)urls {
  NSArray *lrc = [urls filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"pathExtension ==[c] 'lrc'"]];
  NSMutableArray *rest = [urls mutableCopy]; [rest removeObjectsInArray:lrc];
  if (lrc.count) SaveLyricsFiles(lrc); // picked by mistake or on purpose: lyrics files still end up useful
  UIViewController *v = self.vc; if (v && rest.count) ImportPlaylistURLs(v, rest);
}
@end
static PlaylistPicker *gPicker; // the picker only holds its delegate weakly

// .lrc lyric files: kept in Documents/Utopia/Lyrics, where Now Playing looks first (matched by "Artist - Title.lrc" or "Title.lrc").
static void SaveLyricsFiles(NSArray<NSURL *> *urls) {
  NSString *dir = [Lyrics folder]; NSInteger n = 0;
  for (NSURL *u in urls) {
    BOOL scoped = [u startAccessingSecurityScopedResource];
    NSData *d = [NSData dataWithContentsOfURL:u];
    if (scoped) [u stopAccessingSecurityScopedResource];
    if (d && [d writeToFile:[dir stringByAppendingPathComponent:u.lastPathComponent] atomically:YES]) n++;
  }
  Toast(n ? [NSString stringWithFormat:@"Saved %ld lyrics %@", (long)n, n == 1 ? @"file" : @"files"] : @"Couldn't save that lyrics file");
}

static NSArray<NSString *> *PlaylistExtensions(void) { return @[@"m3u", @"m3u8", @"pls", @"xspf", @"wpl", @"asx", @"xml", @"txt"]; }

// Files left in Documents/Utopia/Playlists (copied over with ssh, Filza or a file manager).
static void ImportFromFolder(UIViewController *vc) {
  NSString *dir = [PlaylistFiles folder]; NSMutableArray *files = [NSMutableArray array];
  for (NSString *n in [[[NSFileManager defaultManager] contentsOfDirectoryAtPath:dir error:nil] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)]) {
    if (![PlaylistExtensions() containsObject:n.pathExtension.lowercaseString]) continue;
    NSData *d = [NSData dataWithContentsOfFile:[dir stringByAppendingPathComponent:n]]; if (d) [files addObject:@{@"data": d, @"name": n}];
  }
  if (files.count) { ImportPlaylistData(vc, files); return; }
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"No playlist files yet"
    message:[NSString stringWithFormat:@"Copy .m3u, .m3u8, .pls, .xspf, .wpl or iTunes .xml files into this folder on your iPod, then try again:\n\n%@", dir]
    preferredStyle:UIAlertControllerStyleAlert];
  [a addAction:[UIAlertAction actionWithTitle:@"Copy Folder Path" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { UIPasteboard.generalPasteboard.string = dir; Toast(@"Copied"); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
  [vc presentViewController:a animated:YES completion:nil];
}

// A playlist file on the web or your server (http/https link).
static void ImportFromLink(UIViewController *vc) {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Playlist link" message:@"The web address of an .m3u, .pls or .xspf file." preferredStyle:UIAlertControllerStyleAlert];
  [a addTextFieldWithConfigurationHandler:^(UITextField *f) {
    f.placeholder = @"http://\u2026/playlist.m3u"; f.keyboardType = UIKeyboardTypeURL;
    f.autocapitalizationType = UITextAutocapitalizationTypeNone; f.autocorrectionType = UITextAutocorrectionTypeNo;
    NSString *clip = UIPasteboard.generalPasteboard.string; if ([clip hasPrefix:@"http"]) f.text = clip;
  }];
  __weak UIAlertController *wa = a;
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [a addAction:[UIAlertAction actionWithTitle:@"Import" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    NSURL *u = [NSURL URLWithString:[wa.textFields.firstObject.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]];
    if (!u.scheme.length || !u.host.length) { Toast(@"That doesn't look like a web address"); return; }
    Toast(@"Downloading\u2026");
    [[[NSURLSession sharedSession] dataTaskWithURL:u completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
      dispatch_async(dispatch_get_main_queue(), ^{
        NSInteger code = [r isKindOfClass:NSHTTPURLResponse.class] ? ((NSHTTPURLResponse *)r).statusCode : 200;
        if (!d.length || e || code >= 400) { Toast(e.localizedDescription ?: @"Couldn't download that playlist"); return; }
        NSString *name = [u.lastPathComponent stringByRemovingPercentEncoding] ?: @"Playlist";
        ImportPlaylistData(vc, @[@{@"data": d, @"name": name}]);
      });
    }] resume];
  }]];
  [vc presentViewController:a animated:YES completion:nil];
}

static void ImportPlaylists(UIViewController *vc) {
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Import playlist" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
  if ([Jellyfin shared].loggedIn) {
    [a addAction:[UIAlertAction actionWithTitle:@"From Jellyfin" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
      Toast(@"Loading playlists\u2026");
      [[Jellyfin shared] fetchPlaylists:^(NSArray<NSDictionary *> *lists, NSString *err) {
        if (err) Toast(err); else if (!lists.count) Toast(@"No playlists on the server"); else ShowImportList(vc, @"Jellyfin Playlists", lists);
      }];
    }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"From this iPod" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    DevicePlaylists(^(NSArray<NSDictionary *> *lists, NSString *err) {
      if (err) Toast(err); else if (!lists.count) Toast(@"No playlists in the Music app"); else ShowImportList(vc, @"iPod Playlists", lists);
    });
  }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Playlist File\u2026" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    UIDocumentPickerViewController *p = [[UIDocumentPickerViewController alloc] initWithDocumentTypes:@[@"public.data", @"public.content", @"public.m3u-playlist"] inMode:UIDocumentPickerModeImport];
    gPicker = [PlaylistPicker new]; gPicker.vc = vc; p.delegate = gPicker; p.allowsMultipleSelection = YES;
    [vc presentViewController:p animated:YES completion:nil];
  }]];
  [a addAction:[UIAlertAction actionWithTitle:@"From the Playlists Folder" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { ImportFromFolder(vc); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"From a Link\u2026" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { ImportFromLink(vc); }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [vc presentViewController:a animated:YES completion:nil];
}

#pragma mark - Smart playlists (they fill themselves from the library and your listening)

enum { SmartFav, SmartAdded, SmartRecent, SmartMost, SmartNever, SmartForgotten, SmartCount };
static NSString *SmartName(NSInteger k) { return @[@"Favorites", @"Recently Added", @"Recently Played", @"Most Played", @"Never Played", @"Forgotten Favorites"][k]; }
static NSString *SmartBlurb(NSInteger k) {
  return @[@"Songs you've hearted", @"The newest songs in your library", @"What you've listened to lately", @"Your all-time favorites",
           @"Songs you haven't played yet", @"Loved once, not heard in two months"][k];
}
static UIColor *SmartColor(NSInteger k) {
  NSArray *c = @[[UIColor colorWithRed:.95 green:.25 blue:.35 alpha:1], [UIColor colorWithRed:.2 green:.5 blue:.95 alpha:1], [UIColor colorWithRed:.95 green:.5 blue:.15 alpha:1],
                 [UIColor colorWithRed:.92 green:.22 blue:.4 alpha:1], [UIColor colorWithRed:.3 green:.7 blue:.45 alpha:1],
                 [UIColor colorWithRed:.55 green:.35 blue:.9 alpha:1]];
  return c[k];
}
static int SmartGlyph(NSInteger k) { int g[] = {24, 13, 18, 14, 2, 19}; return g[k]; }
static NSArray<Track *> *Cap(NSArray<Track *> *a, NSUInteger n) { return a.count > n ? [a subarrayWithRange:NSMakeRange(0, n)] : a; }

static NSArray<Track *> *SmartTracks(NSInteger kind) {
  Library *lib = [Library shared]; Stats *st = [Stats shared];
  NSMutableArray<Track *> *a = [NSMutableArray array];
  switch (kind) {
    case SmartFav:
      for (NSString *u in [[Player shared] favoriteUIDs]) { Track *t = [lib trackForUID:u]; if (t) [a addObject:t]; }
      return a;
    case SmartAdded: {
      for (Track *t in lib.songs) if (t.added > 0) [a addObject:t];
      [a sortUsingComparator:^NSComparisonResult(Track *x, Track *y) { return x.added > y.added ? NSOrderedAscending : (x.added < y.added ? NSOrderedDescending : NSOrderedSame); }];
      return Cap(a, 100);
    }
    case SmartRecent:
      for (NSString *u in [st recentUIDs:150]) { Track *t = [lib trackForUID:u]; if (t) [a addObject:t]; if (a.count >= 100) break; }
      return a;
    case SmartMost: {
      NSDictionary<NSString *, NSNumber *> *pc = [st playCounts];
      for (NSString *u in [pc keysSortedByValueUsingComparator:^NSComparisonResult(NSNumber *x, NSNumber *y) { return [y compare:x]; }]) {
        Track *t = [lib trackForUID:u]; if (t) [a addObject:t]; if (a.count >= 100) break;
      }
      return a;
    }
    case SmartNever: {
      NSDictionary *pc = [st playCounts];
      for (Track *t in lib.songs) if (!pc[t.uid] && [st lastPlayed:t.uid] == 0) { [a addObject:t]; if (a.count >= 200) break; }
      return a;
    }
    default: { // forgotten favorites: three or more plays, nothing in the last 60 days
      NSDictionary<NSString *, NSNumber *> *pc = [st playCounts]; NSTimeInterval cutoff = [NSDate date].timeIntervalSince1970 - 60 * 86400;
      for (NSString *u in [pc keysSortedByValueUsingComparator:^NSComparisonResult(NSNumber *x, NSNumber *y) { return [y compare:x]; }]) {
        if (pc[u].integerValue < 3 || [st lastPlayed:u] > cutoff) continue;
        Track *t = [lib trackForUID:u]; if (t) [a addObject:t]; if (a.count >= 100) break;
      }
      return a;
    }
  }
}

static ListVC *SmartDetail(NSInteger kind) {
  ListVC *v = [ListVC new]; v.title = SmartName(kind); v.ownEmpty = YES;
  v.emptyText = kind == SmartFav ? @"Tap the heart on Now Playing to keep a song here." : kind == SmartAdded ? @"Nothing yet. Dates come from your library (Jellyfin songs get them on the next sync)."
              : (kind == SmartNever ? @"You've played everything!" : @"Nothing yet. Listen to some music and this fills itself.");
  __block NSArray<Track *> *list = nil; // worked out once per reload (the rows are built first), so the header and the rows always agree
  v.headTracks = ^NSArray *{ if (!list) list = SmartTracks(kind); return list; };
  v.headLines = ^NSArray *{
    return @[SmartName(kind), @"Smart Playlist", [NSString stringWithFormat:@"%@ %@ \u00B7 updates by itself", FormatCount((NSInteger)list.count), list.count == 1 ? @"song" : @"songs"]];
  };
  v.build = ^NSArray *(NSString *q) {
    NSArray<Track *> *t = SmartTracks(kind); list = t;
    NSDictionary<NSString *, NSNumber *> *pc = kind == SmartMost || kind == SmartForgotten ? [[Stats shared] playCounts] : nil;
    NSMutableArray *rows = [NSMutableArray array];
    for (Track *x in t) {
      Row *r = SongRow(x, t);
      if (pc) { NSInteger n = pc[x.uid].integerValue; r.sub = [NSString stringWithFormat:@"%@ \u00B7 %ld %@", x.artist, (long)n, n == 1 ? @"play" : @"plays"]; }
      [rows addObject:r];
    }
    return rows.count ? @[S(nil, rows)] : @[];
  };
  return v;
}
static Row *SmartRow(NSInteger k) {
  Row *r = [Row new]; r.title = SmartName(k); r.sub = SmartBlurb(k); r.chevron = YES;
  r.image = IconTile(SmartGlyph(k), SmartColor(k));
  r.tap = ^(UIViewController *vc) { [vc.navigationController pushViewController:SmartDetail(k) animated:YES]; };
  r.tracks = ^NSArray *{ return SmartTracks(k); };
  return r;
}

static ListVC *PlaylistsRoot(void) {
  ListVC *v = [ListVC new]; v.title = @"Playlists";

  v.leftTitle = @"Import"; v.leftTap = ^(UIViewController *vc) { ImportPlaylists(vc); };
  v.rightTitle = @"New"; v.rightTap = ^(UIViewController *vc) { NamePrompt(vc, @"New Playlist", nil, @"Create", ^(NSString *n) { [[Playlists shared] create:n]; }); };
  v.build = ^NSArray *(NSString *q) {
    NSMutableArray *rows = [NSMutableArray array];
    for (Playlist *pl in [Playlists shared].all) {
      Row *r = [Row new]; r.title = pl.name; NSArray<Track *> *t = [[Playlists shared] tracksIn:pl];
      r.sub = [NSString stringWithFormat:@"%lu %@", (unsigned long)pl.items.count, pl.items.count == 1 ? @"song" : @"songs"]; r.art = t.firstObject;
      r.image = [[Playlists shared] photoFor:pl]; // the playlist's own photo wins over the first song's cover
      r.tap = ^(UIViewController *vc) { [vc.navigationController pushViewController:PlaylistDetail(pl) animated:YES]; };
      r.tracks = nil; r.del = ^{ [[Playlists shared] remove:pl]; };
      r.rename = ^(UIViewController *vc) { NamePrompt(vc, @"Rename Playlist", pl.name, @"Save", ^(NSString *nm) { [[Playlists shared] rename:pl to:nm]; }); };
      [rows addObject:r];
    }
    if (!rows.count) { Row *none = [Row new]; none.title = @"No playlists yet"; none.sub = @"Tap New to make one"; [rows addObject:none]; }
    NSMutableArray *smart = [NSMutableArray array]; for (NSInteger k = 0; k < SmartCount; k++) [smart addObject:SmartRow(k)];
    return @[S(@"My Playlists", rows), S(@"Smart Playlists", smart)];
  };
  return v;
}

#pragma mark - Cover Flow (optional album view)

@interface CoverCell : UICollectionViewCell
@property (nonatomic, strong) UIImageView *art, *refl;
@property (nonatomic, copy) NSString *token;
@end
@implementation CoverCell
- (instancetype)initWithFrame:(CGRect)f {
  self = [super initWithFrame:f];
  _art = [UIImageView new]; _refl = [UIImageView new];
  for (UIImageView *v in @[_art, _refl]) { v.contentMode = UIViewContentModeScaleAspectFill; v.clipsToBounds = YES; [self addSubview:v]; }
  CAGradientLayer *m = [CAGradientLayer layer];
  m.colors = @[(id)UIColor.clearColor.CGColor, (id)UIColor.clearColor.CGColor, (id)[UIColor colorWithWhite:1 alpha:.32].CGColor];
  m.locations = @[@0, @.55, @1]; _refl.layer.mask = m;
  return self;
}
- (void)layoutSubviews {
  [super layoutSubviews];
  CGFloat s = self.bounds.size.width;
  _art.frame = CGRectMake(0, 0, s, s);
  _refl.transform = CGAffineTransformIdentity; _refl.bounds = CGRectMake(0, 0, s, s); _refl.center = CGPointMake(s / 2, s + 2 + s / 2);
  _refl.transform = CGAffineTransformMakeScale(1, -1); _refl.layer.mask.frame = _refl.bounds;
}
- (void)setImage:(UIImage *)i { _art.image = i; _refl.image = i; }
@end

@interface CoverFlowLayout : UICollectionViewLayout
@property (nonatomic) CGFloat item;
- (CGFloat)spacing;
@end
@implementation CoverFlowLayout
- (CGFloat)spacing { return self.item * .2; }
- (CGSize)collectionViewContentSize {
  NSInteger n = [self.collectionView numberOfItemsInSection:0];
  return CGSizeMake(MAX(0, n - 1) * self.spacing + self.collectionView.bounds.size.width, self.collectionView.bounds.size.height);
}
- (UICollectionViewLayoutAttributes *)attrs:(NSInteger)i {
  UICollectionViewLayoutAttributes *a = [UICollectionViewLayoutAttributes layoutAttributesForCellWithIndexPath:[NSIndexPath indexPathForItem:i inSection:0]];
  CGFloat w = self.collectionView.bounds.size.width, sp = self.spacing;
  CGFloat base = w / 2 + i * sp, d = (base - (self.collectionView.contentOffset.x + w / 2)) / sp;
  CGFloat sg = d < 0 ? -1 : 1, m = MIN(fabs(d), 1);
  a.size = CGSizeMake(self.item, self.item * 1.5);
  a.center = CGPointMake(base + sg * m * self.item * .42, self.item * .75 + 8);
  CATransform3D t = CATransform3DIdentity; t.m34 = -1.0 / 650;
  t = CATransform3DTranslate(t, 0, 0, -m * self.item * .5);
  t = CATransform3DRotate(t, -sg * m * 1.0, 0, 1, 0);
  a.transform3D = t; a.zIndex = 1000 - (NSInteger)(fabs(d) * 100);
  return a;
}
- (NSArray *)layoutAttributesForElementsInRect:(CGRect)r {
  NSInteger n = [self.collectionView numberOfItemsInSection:0]; CGFloat w = self.collectionView.bounds.size.width;
  NSInteger lo = MAX(0, (NSInteger)floor((r.origin.x - w / 2 - self.item) / self.spacing));
  NSInteger hi = MIN(n - 1, (NSInteger)ceil((CGRectGetMaxX(r) - w / 2 + self.item) / self.spacing));
  NSMutableArray *out = [NSMutableArray array]; for (NSInteger i = lo; i <= hi; i++) [out addObject:[self attrs:i]]; return out;
}
- (UICollectionViewLayoutAttributes *)layoutAttributesForItemAtIndexPath:(NSIndexPath *)ip { return [self attrs:ip.item]; }
- (BOOL)shouldInvalidateLayoutForBoundsChange:(CGRect)b { return YES; }
- (CGPoint)targetContentOffsetForProposedContentOffset:(CGPoint)p withScrollingVelocity:(CGPoint)v {
  NSInteger n = [self.collectionView numberOfItemsInSection:0];
  CGFloat i = MAX(0, MIN(n - 1, round(p.x / self.spacing))); return CGPointMake(i * self.spacing, p.y);
}
@end

@interface CoverFlowVC : UIViewController <UICollectionViewDataSource, UICollectionViewDelegate, UITableViewDataSource, UITableViewDelegate>
@property (nonatomic, copy) NSArray<Album *> *(^source)(void);   // optional: other albums than the library's (Downloads)
@property (nonatomic, copy) NSString *emptyText;
@end
@implementation CoverFlowVC {
  UICollectionView *_cv; CoverFlowLayout *_lay; UILabel *_t, *_a, *_empty; UITableView *_tv; NSInteger _idx; UIView *_head; NSArray<Album *> *_albums;
}
- (UILabel *)label:(CGFloat)sz bold:(BOOL)b color:(UIColor *)c {
  UILabel *l = [UILabel new]; l.font = b ? [UIFont boldSystemFontOfSize:sz] : [UIFont systemFontOfSize:sz]; l.textColor = c; l.textAlignment = NSTextAlignmentCenter; [self.view addSubview:l]; return l;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = ART;
  _lay = [CoverFlowLayout new]; _lay.item = 170;
  _cv = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:_lay];
  _cv.backgroundColor = UIColor.clearColor; _cv.dataSource = self; _cv.delegate = self; _cv.showsHorizontalScrollIndicator = NO;
  _cv.decelerationRate = UIScrollViewDecelerationRateFast; [_cv registerClass:[CoverCell class] forCellWithReuseIdentifier:@"c"];
  _cv.alwaysBounceVertical = NO; _cv.directionalLockEnabled = YES;
  [_cv addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(held:)]];
  // The covers, title and artist sit in the song table's header, so the whole page scrolls and every song can be reached.
  _head = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 1, 330)];
  [_head addSubview:_cv];
  _t = [self label:20 bold:YES color:UIColor.whiteColor]; _a = [self label:15 bold:NO color:ACCENT];
  [_head addSubview:_t]; [_head addSubview:_a];
  _tv = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
  _tv.backgroundColor = UIColor.clearColor; _tv.separatorColor = [Theme separator]; _tv.rowHeight = 48;
  _tv.dataSource = self; _tv.delegate = self; _tv.tableHeaderView = _head; _tv.contentInset = UIEdgeInsetsMake(0, 0, 76, 0); _tv.scrollIndicatorInsets = _tv.contentInset;
  [self.view addSubview:_tv];
  _empty = [self label:15 bold:NO color:DIM]; _empty.numberOfLines = 0;
  NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
  [nc addObserver:self selector:@selector(reloadAlbums) name:LibraryChangedNotification object:nil];
  if (self.source) [nc addObserver:self selector:@selector(reloadAlbums) name:DownloadsChangedNotification object:nil];
  [nc addObserver:self selector:@selector(playerChanged) name:PlayerChangedNotification object:nil];
  [self reloadAlbums];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)viewDidLayoutSubviews {
  [super viewDidLayoutSubviews];
  CGFloat W = self.view.bounds.size.width;
  _tv.frame = self.view.bounds;
  _cv.frame = CGRectMake(0, 0, W, 270);
  _t.frame = CGRectMake(16, 272, W - 32, 24); _a.frame = CGRectMake(16, 296, W - 32, 20);
  if (_head.bounds.size.width != W) { // new width: resize the header and hand it back to the table
    _head.frame = CGRectMake(0, 0, W, 330);
    _tv.tableHeaderView = _head;
  }
  _empty.frame = CGRectInset(self.view.bounds, 24, 0);
}
- (Album *)cur { NSArray *a = _albums; return _idx < (NSInteger)a.count ? a[_idx] : nil; }
- (void)reloadAlbums {
  _albums = self.source ? self.source() : [Library shared].albums;
  _idx = 0; [_cv reloadData]; _cv.contentOffset = CGPointZero; [self showLabels]; [_tv reloadData];
  _empty.text = _albums.count ? nil : (self.emptyText ?: ([Library shared].status ?: @"No albums yet"));
}
- (void)showLabels { _t.text = [self cur].title; _a.text = [self cur].artist; }
- (void)showTracks { [_tv reloadData]; }
- (void)playerChanged { [_tv reloadData]; }
- (NSInteger)collectionView:(UICollectionView *)cv numberOfItemsInSection:(NSInteger)s { return _albums.count; }
- (UICollectionViewCell *)collectionView:(UICollectionView *)cv cellForItemAtIndexPath:(NSIndexPath *)ip {
  CoverCell *c = [cv dequeueReusableCellWithReuseIdentifier:@"c" forIndexPath:ip];
  Album *a = _albums[ip.item]; [c setImage:[Art placeholder]];
  NSString *tok = [NSString stringWithFormat:@"%p", a]; c.token = tok;
  [Art image:a.tracks.firstObject size:260 done:^(UIImage *i) { if (i && [c.token isEqualToString:tok]) [c setImage:i]; }];
  return c;
}
- (void)collectionView:(UICollectionView *)cv didSelectItemAtIndexPath:(NSIndexPath *)ip {
  if (ip.item == _idx) [self.navigationController pushViewController:AlbumDetail(_albums[ip.item]) animated:YES];
  else [cv setContentOffset:CGPointMake(ip.item * _lay.spacing, 0) animated:YES];
}
- (void)held:(UILongPressGestureRecognizer *)g {
  if (g.state != UIGestureRecognizerStateBegan) return;
  NSArray *albums = _albums; if (!albums.count) return;
  NSIndexPath *ip = [_cv indexPathForItemAtPoint:[g locationInView:_cv]];
  NSInteger i = ip ? ip.item : _idx;
  if (i >= 0 && i < (NSInteger)albums.count) AlbumOptions(self, albums[i]);
}
- (void)scrollViewDidScroll:(UIScrollView *)sv {
  NSInteger n = _albums.count; if (sv != _cv || !n) return;
  NSInteger i = MAX(0, MIN(n - 1, (NSInteger)lround(sv.contentOffset.x / _lay.spacing)));
  if (i == _idx) return;
  _idx = i; [self showLabels];
  [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(showTracks) object:nil];
  [self performSelector:@selector(showTracks) withObject:nil afterDelay:.12];
}
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return [self cur].tracks.count; }
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  UITableViewCell *c = [tv dequeueReusableCellWithIdentifier:@"t"] ?: [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"t"];
  Track *t = [self cur].tracks[ip.row];
  c.backgroundColor = UIColor.clearColor; c.detailTextLabel.textColor = DIM;
  c.textLabel.textColor = [Player shared].current == t ? ACCENT : UIColor.whiteColor;
  c.textLabel.text = [NSString stringWithFormat:@"%ld  %@", (long)(t.number ?: ip.row + 1), t.title]; c.detailTextLabel.text = Dur(t.duration);
  UIView *sel = [UIView new]; sel.backgroundColor = [Theme selection]; c.selectedBackgroundView = sel;
  return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES]; [[Player shared] playQueue:[self cur].tracks index:ip.row];
}
- (UISwipeActionsConfiguration *)tableView:(UITableView *)tv trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)ip {
  Track *t = [self cur].tracks[ip.row]; NSMutableArray *acts = [NSMutableArray array];
  UIContextualAction *del = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleDestructive title:@"Delete" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { DeleteFromIPod(self, t.title ?: @"Song", @[t]); done(NO); }];
  [acts addObject:del];
  UIContextualAction *a = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Playlist" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { AddToPlaylist(self, @[t]); done(YES); }];
  a.backgroundColor = ACCENT; [acts addObject:a];
  if ([Jellyfin shared].loggedIn && t.itemId.length && ![[Downloads shared] isDownloaded:t]) {
    UIContextualAction *d = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:@"Download" handler:^(UIContextualAction *x, UIView *v, void (^done)(BOOL)) { DownloadTracks(@[t]); done(YES); }];
    d.backgroundColor = [UIColor colorWithRed:.2 green:.45 blue:.85 alpha:1]; [acts addObject:d];
  }
  return [UISwipeActionsConfiguration configurationWithActions:acts];
}
@end

#pragma mark - Album grid (default album view)

@interface AlbumCell : UICollectionViewCell
@property (nonatomic, strong) UIImageView *art;
@property (nonatomic, strong) UILabel *t, *a;
@property (nonatomic, copy) NSString *token;
@end
@implementation AlbumCell
- (instancetype)initWithFrame:(CGRect)f {
  self = [super initWithFrame:f];
  _art = [UIImageView new]; _art.contentMode = UIViewContentModeScaleAspectFill; _art.clipsToBounds = YES; _art.layer.cornerRadius = RAD(8); [self.contentView addSubview:_art];
  _t = [UILabel new]; _t.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold]; _t.textColor = UIColor.whiteColor;
  _a = [UILabel new]; _a.font = [UIFont systemFontOfSize:12]; _a.textColor = DIM;
  [self.contentView addSubview:_t]; [self.contentView addSubview:_a];
  return self;
}
- (void)layoutSubviews {
  [super layoutSubviews];
  CGFloat s = self.bounds.size.width;
  _art.frame = CGRectMake(0, 0, s, s); _t.frame = CGRectMake(2, s + 6, s - 4, 18); _a.frame = CGRectMake(2, s + 24, s - 4, 16);
}
- (void)setHighlighted:(BOOL)h { // the cover dips under the finger
  [super setHighlighted:h];
  [UIView animateWithDuration:h ? .12 : .35 delay:0 usingSpringWithDamping:h ? 1 : .6 initialSpringVelocity:0
                      options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                   animations:^{ self.contentView.transform = h ? CGAffineTransformMakeScale(.94, .94) : CGAffineTransformIdentity; } completion:nil];
}
@end

@interface AlbumGridVC : UIViewController <UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (nonatomic, copy) NSArray<Album *> *(^source)(void);   // optional: other albums than the library's (Downloads)
@property (nonatomic, copy) NSString *emptyText;
@end
@implementation AlbumGridVC {
  UICollectionView *_cv; UILabel *_empty; UIView *_jump; NSArray<NSString *> *_letters; NSArray<NSNumber *> *_first; CGFloat _rowH; NSArray<Album *> *_albums;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = ART;
  UICollectionViewFlowLayout *lay = [UICollectionViewFlowLayout new];
  lay.minimumInteritemSpacing = 12; lay.minimumLineSpacing = 14; lay.sectionInset = UIEdgeInsetsMake(12, 16, 12, 28);
  _cv = [[UICollectionView alloc] initWithFrame:self.view.bounds collectionViewLayout:lay];
  _cv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  _cv.backgroundColor = UIColor.clearColor; _cv.dataSource = self; _cv.delegate = self; _cv.alwaysBounceVertical = YES;
  _cv.contentInset = UIEdgeInsetsMake(0, 0, 76, 0); _cv.scrollIndicatorInsets = _cv.contentInset;
  [_cv registerClass:[AlbumCell class] forCellWithReuseIdentifier:@"a"];
  [_cv addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(held:)]];
  [self.view addSubview:_cv];
  _empty = [UILabel new]; _empty.numberOfLines = 0; _empty.textAlignment = NSTextAlignmentCenter; _empty.textColor = DIM; _empty.font = [UIFont systemFontOfSize:15]; [self.view addSubview:_empty];
  _jump = [UIView new]; [self.view addSubview:_jump];
  UILongPressGestureRecognizer *g = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(jumped:)]; g.minimumPressDuration = 0; [_jump addGestureRecognizer:g];
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reload) name:LibraryChangedNotification object:nil];
  if (self.source) [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reload) name:DownloadsChangedNotification object:nil];
  [self reload];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)viewDidLayoutSubviews {
  [super viewDidLayoutSubviews];
  _empty.frame = CGRectInset(self.view.bounds, 24, 0);
  [self layoutJump];
}
- (void)reload {
  _albums = self.source ? self.source() : [Library shared].albums;
  NSArray<Album *> *albums = _albums;
  _empty.text = albums.count ? nil : (self.emptyText ?: ([Library shared].status ?: @"No albums yet"));
  NSInteger mode = [Settings intFor:@"albumSort"];
  NSMutableArray *ls = [NSMutableArray array], *fi = [NSMutableArray array]; NSMutableSet *seen = [NSMutableSet set];
  for (NSUInteger i = 0; i < albums.count; i++) {
    NSString *L = Letter(AlbumSortName(albums[i], mode));
    if ([seen containsObject:L]) continue; [seen addObject:L]; [ls addObject:L]; [fi addObject:@(i)];
  }
  _letters = ls; _first = fi;
  [_cv reloadData]; [self layoutJump];
}
- (void)layoutJump {
  for (UIView *v in [_jump.subviews copy]) [v removeFromSuperview];
  NSUInteger n = _letters.count; _jump.hidden = n < 3;
  if (n < 3) return;
  CGFloat top = self.view.safeAreaInsets.top + 8, avail = self.view.bounds.size.height - top - 90;
  _rowH = MIN(16, avail / n); CGFloat H = _rowH * n;
  _jump.frame = CGRectMake(self.view.bounds.size.width - 24, top + (avail - H) / 2, 24, H);
  for (NSUInteger i = 0; i < n; i++) {
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(0, i * _rowH, 24, _rowH)]; l.text = _letters[i]; l.textAlignment = NSTextAlignmentCenter;
    l.font = [UIFont boldSystemFontOfSize:MIN(11, _rowH - 2)]; l.textColor = ACCENT; [_jump addSubview:l];
  }
}
- (void)jumped:(UILongPressGestureRecognizer *)g {
  if (g.state != UIGestureRecognizerStateBegan && g.state != UIGestureRecognizerStateChanged) return;
  if (!_letters.count || _rowH <= 0) return;
  NSInteger i = MAX(0, MIN((NSInteger)_letters.count - 1, (NSInteger)floor([g locationInView:_jump].y / _rowH)));
  [_cv scrollToItemAtIndexPath:[NSIndexPath indexPathForItem:[_first[i] integerValue] inSection:0] atScrollPosition:UICollectionViewScrollPositionTop animated:NO];
}
- (void)held:(UILongPressGestureRecognizer *)g {
  if (g.state != UIGestureRecognizerStateBegan) return;
  NSIndexPath *ip = [_cv indexPathForItemAtPoint:[g locationInView:_cv]]; if (!ip) return;
  AlbumOptions(self, _albums[ip.item]);
}
- (NSInteger)collectionView:(UICollectionView *)cv numberOfItemsInSection:(NSInteger)s { return _albums.count; }
- (CGSize)collectionView:(UICollectionView *)cv layout:(UICollectionViewLayout *)l sizeForItemAtIndexPath:(NSIndexPath *)ip {
  CGFloat W = cv.bounds.size.width, cols = W >= 500 ? 3 : 2, w = floor((W - 16 - 28 - 12 * (cols - 1)) / cols);
  return CGSizeMake(w, w + 46);
}
- (UICollectionViewCell *)collectionView:(UICollectionView *)cv cellForItemAtIndexPath:(NSIndexPath *)ip {
  AlbumCell *c = [cv dequeueReusableCellWithReuseIdentifier:@"a" forIndexPath:ip];
  Album *a = _albums[ip.item];
  c.t.text = a.title; c.a.text = a.artist; c.art.image = [Art placeholder];
  NSString *tok = [NSString stringWithFormat:@"%p", a]; c.token = tok;
  [Art image:a.tracks.firstObject size:200 done:^(UIImage *i) { if (i && [c.token isEqualToString:tok]) c.art.image = i; }];
  return c;
}
- (void)collectionView:(UICollectionView *)cv didSelectItemAtIndexPath:(NSIndexPath *)ip {
  [self.navigationController pushViewController:AlbumDetail(_albums[ip.item]) animated:YES];
}
@end

#pragma mark - Albums tab (switches between grid, list and Cover Flow)

@interface AlbumsVC : UIViewController @end
@implementation AlbumsVC {
  UIViewController *_child; NSInteger _mode;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Albums"; self.view.backgroundColor = ART;
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  _mode = -1;
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingChanged:) name:SettingsChangedNotification object:nil];
  [self showMode];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)settingChanged:(NSNotification *)n { if ([n.userInfo[@"key"] isEqual:@"albumView"]) [self showMode]; }
- (UIViewController *)makeChild:(NSInteger)mode {
  if (mode == 2) return [CoverFlowVC new];
  if (mode == 1) {
    ListVC *l = [ListVC new]; l.indexed = YES; l.emptyText = @"No albums yet";
    Library *lib = [Library shared];
    l.build = ^NSArray *(NSString *q) {
      NSInteger mode = [Settings intFor:@"albumSort"];
      return Grouped(lib.albums, ^NSString *(id x) { return AlbumSortName(x, mode); }, ^Row *(id x) { return AlbumRow(x); });
    };
    return l;
  }
  return [AlbumGridVC new];
}
- (void)showMode {
  NSInteger m = MAX(0, MIN(2, [Settings intFor:@"albumView"]));
  if (_child && m == _mode) return;
  if (_child) { [_child willMoveToParentViewController:nil]; [_child.view removeFromSuperview]; [_child removeFromParentViewController]; }
  _mode = m; _child = [self makeChild:m];
  [self addChildViewController:_child]; _child.view.frame = self.view.bounds;
  _child.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  [self.view addSubview:_child.view]; [_child didMoveToParentViewController:self];
}
@end

#pragma mark - Downloads tab (Songs / Albums / Artists saved on this iPod)

// The Songs, Artists and (in list view) Albums lists, with what is downloading and what failed underneath.
static ListVC *DLListPage(NSInteger mode) {
  ListVC *v = [ListVC new]; v.watchesDownloads = YES; v.ownEmpty = YES;
  v.emptyText = @"No downloads yet.\nSwipe a song, album or artist and tap Download,\nor tap Download on an album page.";
  v.build = ^NSArray *(NSString *q) {
    Downloads *dl = [Downloads shared]; NSMutableArray *out = [NSMutableArray array];
    NSArray<Track *> *done = dl.tracks;
    if (done.count) {
      NSString *head = [NSString stringWithFormat:@"%@ %@ · %@", FormatCount((NSInteger)done.count), done.count == 1 ? @"song" : @"songs", FormatBytes(dl.totalBytes)];
      NSMutableArray *rows = [NSMutableArray array];
      if (mode == 1) for (Album *al in DLAlbums(done)) {
        Row *r = AlbumRow(al); r.recent = nil; NSArray *tr = al.tracks; r.del = ^{ RemoveDownloads(tr); }; [rows addObject:r];
      } else if (mode == 2) for (Artist *x in DLArtists(DLAlbums(done))) {
        Row *r = ArtistRow(x); r.recent = nil; NSArray *tr = ArtistTracks(x); r.del = ^{ RemoveDownloads(tr); }; [rows addObject:r];
      } else for (Track *t in done) {
        Row *r = SongRow(t, done); r.recent = nil; r.del = ^{ [[Downloads shared] remove:t]; }; [rows addObject:r];
      }
      [out addObject:S(head, rows)];
    }
    [out addObjectsFromArray:DLStatusSecs()];
    return out;
  };
  return v;
}

@interface DownloadsVC : UIViewController
@property (nonatomic) BOOL root;   // a tab of its own: Shuffle goes on the left
@end
@implementation DownloadsVC {
  UIView *_bar; UISegmentedControl *_sg; UIViewController *_child; NSInteger _seg, _view;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Downloads"; self.view.backgroundColor = ART;
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  UIBarButtonItem *sh = BarItem(@"Shuffle", self, @selector(shuffle));
  if (self.root) self.navigationItem.leftBarButtonItem = sh; else self.navigationItem.rightBarButtonItem = sh;
  _bar = [UIView new]; [self.view addSubview:_bar];
  _sg = [[UISegmentedControl alloc] initWithItems:@[@"Songs", @"Albums", @"Artists"]]; _sg.tintColor = ACCENT;
  _sg.selectedSegmentIndex = MAX(0, MIN(2, [[NSUserDefaults standardUserDefaults] integerForKey:@"downloadsView"]));
  [_sg addTarget:self action:@selector(picked) forControlEvents:UIControlEventValueChanged];
  [_bar addSubview:_sg];
  _seg = -1;
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingChanged:) name:SettingsChangedNotification object:nil];
  [self show];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)shuffle { NSArray<Track *> *t = [Downloads shared].tracks; if (t.count) [[Player shared] shuffleQueue:t]; }
- (void)picked { [[NSUserDefaults standardUserDefaults] setInteger:_sg.selectedSegmentIndex forKey:@"downloadsView"]; [self show]; }
- (void)settingChanged:(NSNotification *)n { if ([n.userInfo[@"key"] isEqual:@"albumView"] || [n.userInfo[@"key"] isEqual:@"albumSort"]) { _seg = -1; [self show]; } }
- (void)show {
  NSInteger s = _sg.selectedSegmentIndex, m = MAX(0, MIN(2, [Settings intFor:@"albumView"]));
  if (_child && s == _seg && (s != 1 || m == _view)) return;
  if (_child) { [_child willMoveToParentViewController:nil]; [_child.view removeFromSuperview]; [_child removeFromParentViewController]; }
  _seg = s; _view = m;
  NSArray<Album *> *(^albums)(void) = ^NSArray<Album *> *{ return DLAlbums([Downloads shared].tracks); };
  NSString *none = @"No downloaded albums yet.";
  if (s == 1 && m == 0) { AlbumGridVC *g = [AlbumGridVC new]; g.source = albums; g.emptyText = none; _child = g; }
  else if (s == 1 && m == 2) { CoverFlowVC *c = [CoverFlowVC new]; c.source = albums; c.emptyText = none; _child = c; }
  else _child = DLListPage(s);
  [self addChildViewController:_child]; [self.view insertSubview:_child.view belowSubview:_bar]; [_child didMoveToParentViewController:self];
  [self.view setNeedsLayout];
}
- (void)viewDidLayoutSubviews {
  [super viewDidLayoutSubviews];
  CGFloat top = self.view.safeAreaInsets.top, W = self.view.bounds.size.width, H = self.view.bounds.size.height;
  _bar.frame = CGRectMake(0, top, W, 52); _sg.frame = CGRectMake(16, 10, W - 32, 32);
  _child.view.frame = CGRectMake(0, top + 52, W, H - top - 52);
}
@end

UIViewController *MakeDownloadsScreen(BOOL root) { DownloadsVC *v = [DownloadsVC new]; v.root = root; v.title = @"Downloads"; return v; }

#pragma mark - Up Next (the queue)

@interface QueueVC : UITableViewController @end
@implementation QueueVC { BOOL _quiet; }
- (instancetype)init { return [super initWithStyle:UITableViewStylePlain]; }
- (void)viewDidLoad {
  [super viewDidLoad];
  self.title = @"Up Next";
  UITableView *tv = self.tableView;
  tv.backgroundColor = BG; tv.backgroundView = [Theme backgroundView]; tv.separatorColor = [Theme separator]; tv.rowHeight = 60;
  [tv registerClass:[RowCell class] forCellReuseIdentifier:@"r"];
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(close)];
  self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Clear" style:UIBarButtonItemStylePlain target:self action:@selector(clear)];
  self.editing = YES; tv.allowsSelectionDuringEditing = YES; // drag handles always showing
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(changed) name:PlayerChangedNotification object:nil];
  [self updateFooter];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)close { [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)clear {
  if (![Player shared].upNext.count) return;
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Clear Up Next?" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
  [a addAction:[UIAlertAction actionWithTitle:@"Clear" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { [[Player shared] clearUpNext]; }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)changed { if (_quiet) return; [self.tableView reloadData]; [self updateFooter]; }
- (void)updateFooter {
  UILabel *f = nil;
  if (![Player shared].upNext.count) {
    f = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 110)]; f.numberOfLines = 0;
    f.textAlignment = NSTextAlignmentCenter; f.textColor = DIM; f.font = [UIFont systemFontOfSize:15];
    f.text = @"Nothing queued.\nSwipe right on any song, album or artist\nand tap Play Next or Later.";
  }
  self.tableView.tableFooterView = f;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return 2; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { Player *p = [Player shared]; return s == 0 ? (p.current ? 1 : 0) : (NSInteger)p.upNext.count; }
- (NSString *)tableView:(UITableView *)tv titleForHeaderInSection:(NSInteger)s {
  Player *p = [Player shared];
  if (s == 0) return p.current ? @"Now Playing" : nil;
  NSUInteger n = p.upNext.count; if (!n) return nil;
  double total = 0; for (Track *t in p.upNext) total += t.duration;
  NSString *mode = p.shuffle ? @" \u00B7 shuffled" : (p.repeat ? @" \u00B7 repeat" : @"");
  return [NSString stringWithFormat:@"Up Next \u00B7 %@ %@, %@%@", FormatCount((NSInteger)n), n == 1 ? @"song" : @"songs", FormatDuration(total), mode];
}
- (void)tableView:(UITableView *)tv willDisplayHeaderView:(UIView *)v forSection:(NSInteger)s {
  UITableViewHeaderFooterView *h = (UITableViewHeaderFooterView *)v;
  h.backgroundView = [UIView new]; h.backgroundView.backgroundColor = UIColor.clearColor; h.textLabel.textColor = ACCENT;   // see-through: the theme shows behind
  h.textLabel.layer.shadowColor = UIColor.blackColor.CGColor; h.textLabel.layer.shadowOpacity = .6; h.textLabel.layer.shadowRadius = 3; h.textLabel.layer.shadowOffset = CGSizeZero;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  RowCell *c = [tv dequeueReusableCellWithIdentifier:@"r" forIndexPath:ip];
  Player *p = [Player shared]; NSArray<Track *> *up = p.upNext;
  Track *t = ip.section == 0 ? p.current : (ip.row < (NSInteger)up.count ? up[ip.row] : nil);
  c.textLabel.text = t.title; c.detailTextLabel.text = [NSString stringWithFormat:@"%@ \u00B7 %@", t.artist ?: @"", Dur(t.duration)];
  c.textLabel.textColor = ip.section == 0 ? ACCENT : UIColor.whiteColor;
  c.art.hidden = NO; c.round = NO; c.art.image = [Art placeholder];
  NSString *tok = [NSString stringWithFormat:@"%p-%ld-%ld", t, (long)ip.section, (long)ip.row]; c.token = tok;
  if (t) [Art image:t size:112 done:^(UIImage *i) { if (i && [c.token isEqualToString:tok]) c.art.image = i; }];
  return c;
}
- (BOOL)tableView:(UITableView *)tv canEditRowAtIndexPath:(NSIndexPath *)ip { return ip.section == 1; }
- (BOOL)tableView:(UITableView *)tv canMoveRowAtIndexPath:(NSIndexPath *)ip { return ip.section == 1; }
- (UITableViewCellEditingStyle)tableView:(UITableView *)tv editingStyleForRowAtIndexPath:(NSIndexPath *)ip { return ip.section == 1 ? UITableViewCellEditingStyleDelete : UITableViewCellEditingStyleNone; }
- (BOOL)tableView:(UITableView *)tv shouldIndentWhileEditingRowAtIndexPath:(NSIndexPath *)ip { return NO; }
- (NSIndexPath *)tableView:(UITableView *)tv targetIndexPathForMoveFromRowAtIndexPath:(NSIndexPath *)from toProposedIndexPath:(NSIndexPath *)to {
  return to.section == 1 ? to : [NSIndexPath indexPathForRow:0 inSection:1];
}
- (void)tableView:(UITableView *)tv moveRowAtIndexPath:(NSIndexPath *)from toIndexPath:(NSIndexPath *)to {
  _quiet = YES; [[Player shared] moveUpNextFrom:from.row to:to.row]; _quiet = NO;
}
- (void)tableView:(UITableView *)tv commitEditingStyle:(UITableViewCellEditingStyle)st forRowAtIndexPath:(NSIndexPath *)ip {
  if (st != UITableViewCellEditingStyleDelete) return;
  _quiet = YES; [[Player shared] removeUpNextAt:ip.row]; _quiet = NO;
  [tv deleteRowsAtIndexPaths:@[ip] withRowAnimation:UITableViewRowAnimationAutomatic];
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self changed]; }); // refresh the header count
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  if (ip.section == 1) [[Player shared] jumpToUpNext:ip.row];
}
@end

#pragma mark - Scrolling title

// A label that scrolls its text sideways when it is too long to fit: it waits two seconds, glides to the end of the
// text and around again, with the edges fading out. Text that fits just sits there like a normal label.
@interface Marquee : UILabel @end
@implementation Marquee { UIView *_box; UILabel *_a, *_b; NSString *_last; CGFloat _lastW; BOOL _rolling; }
- (void)drawTextInRect:(CGRect)r { if (!_rolling) [super drawTextInRect:r]; }   // while scrolling, the copies inside draw it
- (void)setText:(NSString *)t { [super setText:t]; [self setNeedsLayout]; }
- (void)setFont:(UIFont *)f { [super setFont:f]; _last = nil; [self setNeedsLayout]; }
- (void)setTextColor:(UIColor *)c { [super setTextColor:c]; _a.textColor = c; _b.textColor = c; }
- (void)didMoveToWindow { [super didMoveToWindow]; _last = nil; [self setNeedsLayout]; }   // animations stop off screen: start again
- (void)layoutSubviews {
  [super layoutSubviews];
  NSString *t = self.text ?: @""; CGFloat W = self.bounds.size.width, H = self.bounds.size.height;
  if (!self.window || ([t isEqualToString:_last] && W == _lastW)) return;
  _last = t; _lastW = W;
  CGFloat tw = ceil([t sizeWithAttributes:@{NSFontAttributeName: self.font}].width);
  [_box.layer removeAllAnimations];
  _rolling = W > 0 && tw > W + 1;
  _box.hidden = !_rolling; self.layer.mask = nil; [self setNeedsDisplay];
  if (!_rolling) return;
  if (!_box) { _box = [UIView new]; _a = [UILabel new]; _b = [UILabel new]; [_box addSubview:_a]; [_box addSubview:_b]; [self addSubview:_box]; }
  for (UILabel *l in @[_a, _b]) { l.text = t; l.font = self.font; l.textColor = self.textColor; }
  CGFloat gap = 48, run = tw + gap, pause = 2, speed = 32;
  _a.frame = CGRectMake(0, 0, tw, H); _b.frame = CGRectMake(run, 0, tw, H); _box.frame = CGRectMake(0, 0, run + tw, H);
  CFTimeInterval glide = run / speed, total = pause + glide;
  CAKeyframeAnimation *k = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
  k.values = @[@0, @0, @(-run)]; k.keyTimes = @[@0, @(pause / total), @1]; k.duration = total; k.repeatCount = HUGE_VALF;
  [_box.layer addAnimation:k forKey:@"roll"];
  CAGradientLayer *fade = [CAGradientLayer layer]; fade.frame = self.bounds;   // soft edges while it scrolls
  fade.startPoint = CGPointMake(0, .5); fade.endPoint = CGPointMake(1, .5);
  CGFloat e = MIN(.12, 14 / W);
  fade.colors = @[(id)UIColor.clearColor.CGColor, (id)UIColor.blackColor.CGColor, (id)UIColor.blackColor.CGColor, (id)UIColor.clearColor.CGColor];
  fade.locations = @[@0, @(e), @(1 - e), @1];
  self.layer.mask = fade;
}
@end

#pragma mark - Now Playing

@interface NowPlayingVC : UIViewController <UITableViewDataSource, UITableViewDelegate, UIGestureRecognizerDelegate> @end
@implementation NowPlayingVC {
  UIImageView *_bg, *_art; UIView *_artBox, *_shade; CAGradientLayer *_shadeLayer;
  UILabel *_t, *_a, *_al, *_el, *_rem, *_q, *_lyrMsg; UISlider *_sl;
  UIButton *_play, *_shuf, *_rep, *_prev, *_next, *_close, *_lyrBtn, *_addBtn, *_dlBtn, *_speedBtn, *_sleepBtn, *_queueBtn, *_favBtn;
  MPVolumeView *_vol; NSTimer *_timer; BOOL _drag, _wasPlaying; Track *_shown;
  UITableView *_lt; Lyrics *_lyrics; BOOL _lyrOn; NSInteger _lyrState, _lyrIdx; NSTimeInterval _lyrHold; // _lyrState: 0 idle, 1 loading, 2 ready, 3 none
}
- (UIButton *)btn:(UIImage *)img action:(SEL)sel {
  UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem]; b.tintColor = UIColor.whiteColor; [b setImage:img forState:UIControlStateNormal];
  [b addTarget:self action:sel forControlEvents:UIControlEventTouchUpInside]; Springy(b); [self.view addSubview:b]; return b;
}
- (UILabel *)label:(CGFloat)sz bold:(BOOL)b color:(UIColor *)c {
  UILabel *l = [UILabel new]; l.font = b ? [UIFont boldSystemFontOfSize:sz] : [UIFont systemFontOfSize:sz]; l.textColor = c; l.textAlignment = NSTextAlignmentCenter; [self.view addSubview:l]; return l;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = BG;
  // Background, picked in Settings > Theme > Now Playing background: the cover blown up and blurred, or the theme's own
  // background with its motion. Never both at once. Either way it's darkened toward the bottom so the controls stay readable.
  _bg = [UIImageView new]; _bg.contentMode = UIViewContentModeScaleAspectFill; _bg.clipsToBounds = YES; [self.view addSubview:_bg];
  if ([Settings intFor:@"npBackground"] == 1) {
    _bg.hidden = YES;
    UIView *theme = [Theme backgroundView];
    if (theme) { theme.frame = self.view.bounds; theme.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight; [self.view addSubview:theme]; }
    else self.view.backgroundColor = ART;
  } else {
    UIVisualEffectView *fx = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]]; fx.tag = 9; [self.view addSubview:fx];
  }
  if ([Theme animates] && [Settings intFor:@"npBackground"] != 1) {
    // The blurred cover drifts and zooms very slowly.
    CABasicAnimation *z = [CABasicAnimation animationWithKeyPath:@"transform"];
    CATransform3D t = CATransform3DMakeScale(1.18, 1.18, 1); t = CATransform3DTranslate(t, -14, 10, 0);
    z.fromValue = [NSValue valueWithCATransform3D:CATransform3DMakeScale(1.04, 1.04, 1)]; z.toValue = [NSValue valueWithCATransform3D:t];
    z.duration = 24; z.autoreverses = YES; z.repeatCount = HUGE_VALF; z.removedOnCompletion = NO;
    z.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [_bg.layer addAnimation:z forKey:@"drift"];
  }
  _shade = [UIView new]; _shade.userInteractionEnabled = NO; [self.view addSubview:_shade];
  _shadeLayer = [CAGradientLayer layer];
  _shadeLayer.colors = @[(id)[UIColor colorWithWhite:0 alpha:.05].CGColor, (id)[UIColor colorWithWhite:0 alpha:.15].CGColor, (id)[UIColor colorWithWhite:0 alpha:.6].CGColor];
  _shadeLayer.locations = @[@0, @.45, @1]; [_shade.layer addSublayer:_shadeLayer];
  // The cover, with a shadow. Swipe it left or right to skip.
  _artBox = [UIView new];
  _artBox.layer.shadowColor = UIColor.blackColor.CGColor; _artBox.layer.shadowOpacity = .55; _artBox.layer.shadowRadius = 18; _artBox.layer.shadowOffset = CGSizeMake(0, 12);
  [self.view addSubview:_artBox];
  _art = [UIImageView new]; _art.contentMode = UIViewContentModeScaleAspectFill; _art.clipsToBounds = YES; _art.layer.cornerRadius = RAD(12); [_artBox addSubview:_art];
  UISwipeGestureRecognizer *sl = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swiped:)]; sl.direction = UISwipeGestureRecognizerDirectionLeft;
  UISwipeGestureRecognizer *sr = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swiped:)]; sr.direction = UISwipeGestureRecognizerDirectionRight;
  [_artBox addGestureRecognizer:sl]; [_artBox addGestureRecognizer:sr];
  _lt = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
  _lt.backgroundColor = UIColor.clearColor; _lt.separatorStyle = UITableViewCellSeparatorStyleNone; _lt.dataSource = self; _lt.delegate = self;
  _lt.rowHeight = UITableViewAutomaticDimension; _lt.estimatedRowHeight = 44; _lt.showsVerticalScrollIndicator = NO; _lt.hidden = YES;
  [self.view addSubview:_lt];
  _lyrMsg = [self label:16 bold:NO color:DIM]; _lyrMsg.numberOfLines = 0; _lyrMsg.hidden = YES;
  // Hold the lyrics (or tap the "no lyrics" note) for timing, Search Again and your own .lrc files.
  [_lt addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(lyricsMenu:)]];
  _lyrMsg.userInteractionEnabled = YES; [_lyrMsg addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(lyricsMenu:)]];
  _close = [self btn:Glyph(4, 28) action:@selector(close)];
  _lyrBtn = [self btn:Glyph(10, 26) action:@selector(toggleLyrics)]; _addBtn = [self btn:Glyph(11, 26) action:@selector(addToPlaylist)];
  _lyrBtn.accessibilityLabel = @"Lyrics"; _addBtn.accessibilityLabel = @"Add to playlist";
  _dlBtn = [self btn:Glyph(13, 26) action:@selector(downloadCurrent)]; _dlBtn.accessibilityLabel = @"Download";
  _t = [Marquee new]; _t.font = [UIFont boldSystemFontOfSize:21]; _t.textColor = UIColor.whiteColor; _t.textAlignment = NSTextAlignmentCenter; [self.view addSubview:_t];
  _favBtn = [self btn:Glyph(23, 24) action:@selector(favorite)]; _favBtn.accessibilityLabel = @"Favorite";
  // Pull the screen down to close it (anywhere but the sliders and the lyrics).
  UIPanGestureRecognizer *pull = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pulled:)]; pull.delegate = self;
  [self.view addGestureRecognizer:pull];
  _a = [self label:17 bold:NO color:ACCENT]; _al = [self label:13 bold:NO color:DIM];
  _a.userInteractionEnabled = YES; [_a addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goArtist)]];
  _al.userInteractionEnabled = YES; [_al addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goAlbum)]];
  _sl = [UISlider new]; _sl.minimumTrackTintColor = ACCENT; _sl.maximumTrackTintColor = [UIColor colorWithWhite:1 alpha:.22];
  // The scrubber knob follows the theme: a dot, or a square block for sharp and pixel themes.
  BOOL blocky = [Theme iconSharp] || [[Theme iconEffect] isEqualToString:@"pixel"];
  UIGraphicsBeginImageContextWithOptions(CGSizeMake(14, 14), NO, 0); [UIColor.whiteColor setFill];
  [(blocky ? [UIBezierPath bezierPathWithRect:CGRectMake(2, 1, 10, 12)] : [UIBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, 12, 12)]) fill];
  UIImage *dot = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  [_sl setThumbImage:dot forState:UIControlStateNormal];
  [_sl addTarget:self action:@selector(scrubStart) forControlEvents:UIControlEventTouchDown];
  [_sl addTarget:self action:@selector(scrub) forControlEvents:UIControlEventValueChanged];
  [_sl addTarget:self action:@selector(scrubEnd) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
  [self.view addSubview:_sl];
  _el = [self label:12 bold:NO color:DIM]; _rem = [self label:12 bold:NO color:DIM];
  _el.textAlignment = NSTextAlignmentLeft; _rem.textAlignment = NSTextAlignmentRight;
  _el.font = _rem.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightRegular];
  _q = [self label:11 bold:YES color:[UIColor colorWithWhite:1 alpha:.75]]; // file format badge: FLAC 24/96, ALAC 16/44.1, MP3 320 kbps...
  _q.layer.borderColor = [UIColor colorWithWhite:1 alpha:.35].CGColor; _q.layer.borderWidth = .5; _q.layer.cornerRadius = MIN(4, RAD(4));
  _q.adjustsFontSizeToFitWidth = YES; _q.minimumScaleFactor = .75; _q.hidden = YES;
  // Transport: a big round play button in the theme color.
  _play = [self btn:Glyph(5, 28) action:@selector(toggle)];
  _play.backgroundColor = ACCENT; _play.layer.shadowColor = ACCENT.CGColor; _play.layer.shadowOpacity = .6; _play.layer.shadowRadius = 12; _play.layer.shadowOffset = CGSizeZero;
  _prev = [self btn:Glyph(8, 26) action:@selector(prevT)]; _next = [self btn:Glyph(7, 26) action:@selector(nextT)];
  _shuf = [self btn:Glyph(21, 22) action:@selector(shuffle)]; _rep = [self btn:Glyph(22, 22) action:@selector(repeat)];
  _shuf.accessibilityLabel = @"Shuffle"; _rep.accessibilityLabel = @"Repeat";
  _vol = [[MPVolumeView alloc] init]; _vol.tintColor = UIColor.whiteColor; [self.view addSubview:_vol];
  // Bottom bar: playback speed, sleep timer, Up Next.
  _speedBtn = [self btn:nil action:@selector(speedMenu)]; _speedBtn.titleLabel.font = [UIFont boldSystemFontOfSize:15];
  _sleepBtn = [self btn:Glyph(19, 20) action:@selector(sleepMenu)]; _sleepBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
  _queueBtn = [self btn:Glyph(18, 22) action:@selector(openQueue)];
  _speedBtn.accessibilityLabel = @"Playback speed"; _sleepBtn.accessibilityLabel = @"Sleep timer"; _queueBtn.accessibilityLabel = @"Up Next";
  _lyrIdx = -1; _lyrOn = [[NSUserDefaults standardUserDefaults] boolForKey:@"lyricsOpen"];
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateDownloadButton) name:DownloadsChangedNotification object:nil];
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:PlayerChangedNotification object:nil];
  [self applyLyricsMode];
  [self refresh];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (UIStatusBarStyle)preferredStatusBarStyle { return UIStatusBarStyleLightContent; }
- (void)viewDidAppear:(BOOL)a { [super viewDidAppear:a]; _timer = [NSTimer scheduledTimerWithTimeInterval:.4 target:self selector:@selector(tick) userInfo:nil repeats:YES]; }
- (void)viewWillDisappear:(BOOL)a { [super viewWillDisappear:a]; [_timer invalidate]; _timer = nil; }
- (void)viewDidLayoutSubviews {
  [super viewDidLayoutSubviews];
  CGFloat W = self.view.bounds.size.width, top = MAX(20, self.view.safeAreaInsets.top), bot = self.view.safeAreaInsets.bottom;
  CGFloat H = self.view.bounds.size.height - bot;
  _bg.frame = self.view.bounds; [self.view viewWithTag:9].frame = self.view.bounds;
  _shade.frame = self.view.bounds; [CATransaction begin]; [CATransaction setDisableActions:YES]; _shadeLayer.frame = _shade.bounds; [CATransaction commit];
  CGFloat bt = top + 2;
  _close.frame = CGRectMake(10, bt, 48, 44);
  _lyrBtn.frame = CGRectMake(W - 58, bt, 48, 44); _addBtn.frame = CGRectMake(W - 110, bt, 48, 44); _dlBtn.frame = CGRectMake(W - 162, bt, 48, 44);
  // The cover gets whatever height is left over once everything below it has its room (so it fits a 4-inch iPod).
  CGFloat artTop = bt + 50, s = MAX(140, MIN(W - 64, H - artTop - 296));
  _artBox.bounds = CGRectMake(0, 0, s, s); _artBox.center = CGPointMake(W / 2, artTop + s / 2);
  _artBox.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:_artBox.bounds cornerRadius:RAD(12)].CGPath;
  _art.bounds = _artBox.bounds; _art.center = CGPointMake(s / 2, s / 2); // bounds + center: _art may be scaled down (paused)
  CGFloat y = artTop + s + 16;
  _lt.frame = CGRectMake(0, artTop - 4, W, MAX(120, y - artTop));
  CGFloat lh = _lt.bounds.size.height; _lt.contentInset = UIEdgeInsetsMake(lh * .35, 0, lh * .55, 0);
  _lyrMsg.frame = CGRectMake(32, artTop - 4 + lh / 2 - 40, W - 64, 80);
  _t.frame = CGRectMake(56, y, W - 112, 26); _favBtn.frame = CGRectMake(W - 54, y - 9, 44, 44); _a.frame = CGRectMake(24, y + 28, W - 48, 21); _al.frame = CGRectMake(24, y + 50, W - 48, 17);
  _sl.frame = CGRectMake(24, y + 72, W - 48, 30);
  _el.frame = CGRectMake(24, y + 100, 80, 16); _rem.frame = CGRectMake(W - 104, y + 100, 80, 16);
  CGFloat qw = MIN(W - 216, [_q sizeThatFits:CGSizeMake(W - 216, 18)].width + 14); _q.frame = CGRectMake((W - qw) / 2, y + 99, qw, 18);
  CGFloat by = y + 152;
  _play.bounds = CGRectMake(0, 0, 64, 64); _play.center = CGPointMake(W / 2, by); _play.layer.cornerRadius = 32 * MIN(1, [Theme radius]); // a circle, or a square for Windows 95 / Zune
  _prev.bounds = _next.bounds = CGRectMake(0, 0, 56, 56); _prev.center = CGPointMake(W / 2 - 78, by); _next.center = CGPointMake(W / 2 + 78, by);
  _shuf.bounds = _rep.bounds = CGRectMake(0, 0, 44, 44); _shuf.center = CGPointMake(W / 2 - 132, by); _rep.center = CGPointMake(W / 2 + 132, by);
  _vol.frame = CGRectMake(32, by + 44, W - 64, 30);
  CGFloat barY = MAX(by + 80, H - 50), third = (W - 32) / 3;
  _speedBtn.frame = CGRectMake(16, barY, third, 44); _sleepBtn.frame = CGRectMake(16 + third, barY, third, 44); _queueBtn.frame = CGRectMake(16 + third * 2, barY, third, 44);
}
- (void)close { [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)toggle { [[Player shared] toggle]; }
- (void)favorite {
  Track *t = [Player shared].current; if (!t) return;
  [[Player shared] toggleFavorite:t]; // refresh redraws the heart
  BOOL on = [[Player shared] isFavorite:t];
  Toast(on ? @"Added to Favorites" : @"Removed from Favorites");
  if (on) { // a little pop
    _favBtn.transform = CGAffineTransformMakeScale(1.35, 1.35);
    [UIView animateWithDuration:.45 delay:0 usingSpringWithDamping:.4 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction
                     animations:^{ self->_favBtn.transform = CGAffineTransformIdentity; } completion:nil];
  }
}
- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)g {
  if (![g isKindOfClass:UIPanGestureRecognizer.class]) return YES;
  CGPoint v = [(UIPanGestureRecognizer *)g velocityInView:self.view], at = [g locationInView:self.view];
  if (v.y <= 0 || fabs(v.y) < fabs(v.x) * 1.3) return NO; // only a downward pull; sideways is the cover's skip swipe
  if (CGRectContainsPoint(CGRectInset(_sl.frame, 0, -12), at) || CGRectContainsPoint(CGRectInset(_vol.frame, 0, -12), at)) return NO;
  if (!_lt.hidden && CGRectContainsPoint(_lt.frame, at)) return NO;
  return YES;
}
- (void)pulled:(UIPanGestureRecognizer *)g {
  UIView *v = self.view; CGFloat H = v.bounds.size.height, ty = MAX(0, [g translationInView:v].y);
  if (g.state == UIGestureRecognizerStateChanged) { v.transform = CGAffineTransformMakeTranslation(0, ty); return; }
  if (g.state != UIGestureRecognizerStateEnded && g.state != UIGestureRecognizerStateCancelled) return;
  if (g.state == UIGestureRecognizerStateEnded && (ty > H * .22 || [g velocityInView:v].y > 900)) {
    [UIView animateWithDuration:.25 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{ v.transform = CGAffineTransformMakeTranslation(0, H); }
                     completion:^(BOOL f) { [self dismissViewControllerAnimated:NO completion:nil]; }];
  } else {
    [UIView animateWithDuration:.45 delay:0 usingSpringWithDamping:.8 initialSpringVelocity:0 options:UIViewAnimationOptionAllowUserInteraction
                     animations:^{ v.transform = CGAffineTransformIdentity; } completion:nil];
  }
}
- (void)prevT { [[Player shared] previous]; }
- (void)nextT { [[Player shared] next]; }
- (void)shuffle { [Player shared].shuffle = ![Player shared].shuffle; Toast([Player shared].shuffle ? @"Shuffle on" : @"Shuffle off"); [self refresh]; }
- (void)repeat { [Player shared].repeat = ![Player shared].repeat; Toast([Player shared].repeat ? @"Repeat on" : @"Repeat off"); [self refresh]; }
- (void)scrubStart { _drag = YES; }
- (void)scrub { _el.text = Dur(_sl.value); _rem.text = [NSString stringWithFormat:@"-%@", Dur(MAX(0, _sl.maximumValue - _sl.value))]; }
- (void)scrubEnd { [[Player shared] seek:_sl.value]; _drag = NO; }
- (void)addToPlaylist { Track *t = [Player shared].current; if (t) AddToPlaylist(self, @[t]); }

// Swipe the cover: it slides away, the song changes, the new cover slides in from the other side.
- (void)swiped:(UISwipeGestureRecognizer *)g {
  if (![Player shared].current) return;
  BOOL left = g.direction == UISwipeGestureRecognizerDirectionLeft; CGFloat W = self.view.bounds.size.width;
  [UIView animateWithDuration:.18 animations:^{
    self->_artBox.transform = CGAffineTransformMakeTranslation(left ? -W : W, 0); self->_artBox.alpha = 0;
  } completion:^(BOOL f) {
    if (left) [[Player shared] next]; else [[Player shared] previous];
    self->_artBox.transform = CGAffineTransformMakeTranslation(left ? W * .5 : -W * .5, 0);
    [UIView animateWithDuration:.28 delay:0 usingSpringWithDamping:.85 initialSpringVelocity:0 options:0 animations:^{
      self->_artBox.transform = CGAffineTransformIdentity; self->_artBox.alpha = 1;
    } completion:nil];
  }];
}

// Tapping the artist or album line closes Now Playing and opens that page in the current tab.
- (void)openPage:(UIViewController *)page {
  if (!page) return;
  UITabBarController *tabs = (UITabBarController *)self.presentingViewController;
  [self dismissViewControllerAnimated:YES completion:^{
    if (![tabs isKindOfClass:UITabBarController.class]) return;
    UINavigationController *n = (UINavigationController *)tabs.selectedViewController;
    if ([n isKindOfClass:UINavigationController.class]) [n pushViewController:page animated:YES];
  }];
}
- (void)goArtist { Track *t = [Player shared].current; Artist *x = FindArtist(t.albumArtist) ?: FindArtist(t.artist); if (x) [self openPage:ArtistDetail(x)]; }
- (void)goAlbum { Album *a = FindAlbum([Player shared].current); if (a) [self openPage:AlbumDetail(a)]; }

- (void)openQueue {
  UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:[QueueVC new]];
  [Theme dressNav:n.navigationBar]; n.navigationBar.prefersLargeTitles = NO;
  [self presentViewController:n animated:YES completion:nil];
}
- (void)speedMenu {
  Player *p = [Player shared];
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Playback Speed" message:@"The pitch stays the same." preferredStyle:UIAlertControllerStyleActionSheet];
  for (NSNumber *v in @[@0.5, @0.75, @1, @1.25, @1.5, @1.75, @2]) {
    float f = v.floatValue; BOOL on = fabsf(p.speed - f) < .01f;
    NSString *t = [NSString stringWithFormat:@"%g\u00D7%@", f, on ? @" \u2713" : @""];
    [a addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [Player shared].speed = f; }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)sleepMenu {
  Player *p = [Player shared]; NSTimeInterval left = p.sleepAt > 0 ? p.sleepAt - [NSDate date].timeIntervalSince1970 : 0;
  NSString *msg = left > 0 ? [NSString stringWithFormat:@"Stops in %@", Dur(left)] : (p.sleepAfterSong ? @"Stops when this song ends" : @"Stop playing after\u2026");
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Sleep Timer" message:msg preferredStyle:UIAlertControllerStyleActionSheet];
  for (NSNumber *m in @[@5, @15, @30, @45, @60, @90]) {
    [a addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"%@ minutes", m] style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
      [[Player shared] sleepIn:m.doubleValue * 60]; Toast([NSString stringWithFormat:@"Stopping in %@ minutes", m]);
    }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"End of This Song" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [Player shared].sleepAfterSong = YES; Toast(@"Stopping after this song"); }]];
  if (left > 0 || p.sleepAfterSong)
    [a addAction:[UIAlertAction actionWithTitle:@"Turn Off Timer" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *x) { [[Player shared] sleepIn:0]; [Player shared].sleepAfterSong = NO; }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)updateBottomBar {
  Player *p = [Player shared];
  [_speedBtn setTitle:[NSString stringWithFormat:@"%g\u00D7", p.speed] forState:UIControlStateNormal];
  _speedBtn.tintColor = fabsf(p.speed - 1) > .01f ? ACCENT : [UIColor colorWithWhite:1 alpha:.8];
  NSTimeInterval left = p.sleepAt > 0 ? p.sleepAt - [NSDate date].timeIntervalSince1970 : 0;
  NSString *st = left > 0 ? [NSString stringWithFormat:@" %d min", (int)ceil(left / 60)] : (p.sleepAfterSong ? @" End" : @"");
  [UIView performWithoutAnimation:^{ [self->_sleepBtn setTitle:st forState:UIControlStateNormal]; [self->_sleepBtn layoutIfNeeded]; }];
  _sleepBtn.tintColor = (left > 0 || p.sleepAfterSong) ? ACCENT : [UIColor colorWithWhite:1 alpha:.8];
  NSUInteger n = p.upNext.count;
  [UIView performWithoutAnimation:^{ [self->_queueBtn setTitle:n ? [NSString stringWithFormat:@" %@", FormatCount((NSInteger)n)] : @"" forState:UIControlStateNormal]; [self->_queueBtn layoutIfNeeded]; }];
  _queueBtn.tintColor = [UIColor colorWithWhite:1 alpha:.8]; _queueBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
}

// Saves the playing song to this iPod (with its lyrics). The icon turns pink once it is saved and dims while it downloads.
- (void)downloadCurrent {
  Track *t = [Player shared].current; if (!t) return;
  if (!t.itemId.length) { Toast(@"This song is already on this iPod"); return; }
  if ([[Downloads shared] isDownloaded:t]) { Toast(@"Already downloaded"); return; }
  DownloadTracks(@[t]);
  [self updateDownloadButton];
}
- (void)updateDownloadButton {
  Track *t = [Player shared].current; Downloads *dl = [Downloads shared];
  BOOL saved = t && [dl isDownloaded:t], busy = NO;
  if (t && !saved) for (Track *x in dl.pending) if ([x.uid isEqual:t.uid]) { busy = YES; break; }
  _dlBtn.tintColor = saved ? ACCENT : UIColor.whiteColor;
  _dlBtn.alpha = (t && !t.itemId.length) ? .35 : (busy ? .55 : 1); // dimmed: already on the device, or downloading now
}

#pragma mark Lyrics

- (void)lyricsMenu:(UIGestureRecognizer *)g {
  if ([g isKindOfClass:UILongPressGestureRecognizer.class] && g.state != UIGestureRecognizerStateBegan) return;
  Track *t = _shown; if (!t || self.presentedViewController) return;
  double off = [Lyrics offsetFor:t];
  NSString *timing = fabs(off) > .01 ? [NSString stringWithFormat:@" · timing %+.1f s", off] : @"";
  NSString *msg = _lyrics ? [NSString stringWithFormat:@"%@ lyrics from %@%@", _lyrics.synced ? @"Synced" : @"Plain", _lyrics.source.length ? _lyrics.source : @"unknown", timing]
                          : @"No lyrics for this song yet.";
  UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Lyrics" message:msg preferredStyle:UIAlertControllerStyleActionSheet];
  __weak NowPlayingVC *ws = self;
  void (^nudge)(double) = ^(double by) {
    double v = round(([Lyrics offsetFor:t] + by) * 10) / 10; [Lyrics setOffset:v for:t];
    NowPlayingVC *s = ws; if (!s) return; s->_lyrIdx = -2; [s tickLyrics];
    Toast(fabs(v) < .01 ? @"Lyrics timing reset" : [NSString stringWithFormat:@"Lyrics %@ by %.1f s", v > 0 ? @"later" : @"earlier", fabs(v)]);
  };
  if (_lyrics.synced) {
    [a addAction:[UIAlertAction actionWithTitle:@"Show Lines Earlier (−0.5 s)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { nudge(-.5); }]];
    [a addAction:[UIAlertAction actionWithTitle:@"Show Lines Later (+0.5 s)" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { nudge(.5); }]];
    if (fabs(off) > .01) [a addAction:[UIAlertAction actionWithTitle:@"Reset Timing" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { nudge(-[Lyrics offsetFor:t]); }]];
  }
  [a addAction:[UIAlertAction actionWithTitle:@"Search Again" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    [Lyrics forget:t]; NowPlayingVC *s = ws; if (!s) return;
    if (!s->_lyrOn) [s toggleLyrics]; else [s loadLyrics];
  }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Use Your Own .lrc File…" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) {
    NSString *dir = [Lyrics folder];
    UIAlertController *h = [UIAlertController alertControllerWithTitle:@"Your own lyrics"
      message:[NSString stringWithFormat:@"Open an .lrc file in Utopia from Files or another app, or copy it into this folder. Name it “%@ - %@.lrc” (or just the song title):\n\n%@", t.artist ?: @"Artist", t.title ?: @"Title", dir]
      preferredStyle:UIAlertControllerStyleAlert];
    [h addAction:[UIAlertAction actionWithTitle:@"Copy Folder Path" style:UIAlertActionStyleDefault handler:^(UIAlertAction *y) { UIPasteboard.generalPasteboard.string = dir; Toast(@"Copied"); }]];
    [h addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleCancel handler:nil]];
    [ws presentViewController:h animated:YES completion:nil];
  }]];
  [a addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
  [self presentViewController:a animated:YES completion:nil];
}
- (void)toggleLyrics {
  _lyrOn = !_lyrOn; [[NSUserDefaults standardUserDefaults] setBool:_lyrOn forKey:@"lyricsOpen"];
  [self applyLyricsMode];
  if (_lyrOn && _lyrState == 0) [self loadLyrics];
}
- (void)applyLyricsMode {
  _lt.hidden = !_lyrOn; _art.hidden = _lyrOn; _lyrBtn.tintColor = _lyrOn ? ACCENT : UIColor.whiteColor;
  [self updateLyricsMessage];
}
- (void)updateLyricsMessage {
  NSString *m = nil;
  if (_lyrOn) {
    if (_lyrState == 1) m = @"Looking for lyrics\u2026";
    else if (_lyrState == 3) m = [Settings boolFor:@"onlineLyrics"] ? @"No lyrics found for this song." : @"No lyrics found.\nTurn on \u201CFind lyrics online\u201D in Settings to search LRCLIB.";
  }
  _lyrMsg.text = m; _lyrMsg.hidden = !m; _lt.hidden = !_lyrOn || m != nil;
}
- (void)loadLyrics {
  Track *t = _shown; if (!t) return;
  _lyrState = 1; _lyrics = nil; _lyrIdx = -1; [_lt reloadData]; [self updateLyricsMessage];
  [Lyrics fetchFor:t done:^(Lyrics *l) {
    if (self->_shown != t) return;
    self->_lyrics = l; self->_lyrState = l ? 2 : 3; self->_lyrIdx = -1;
    [self->_lt reloadData]; [self updateLyricsMessage];
    [self->_lt setContentOffset:CGPointMake(0, -self->_lt.contentInset.top) animated:NO];
  }];
}
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return _lyrics.lines.count; }
- (void)styleLyric:(UILabel *)l row:(NSInteger)r {
  BOOL on = _lyrics.synced;
  l.font = [UIFont boldSystemFontOfSize:on ? 24 : 19];
  l.textColor = on ? [UIColor colorWithWhite:1 alpha:(r == _lyrIdx ? 1 : .35)] : [UIColor colorWithWhite:1 alpha:.88];
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  UITableViewCell *c = [tv dequeueReusableCellWithIdentifier:@"l"];
  if (!c) {
    c = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"l"];
    c.backgroundColor = UIColor.clearColor; c.selectionStyle = UITableViewCellSelectionStyleNone; c.textLabel.numberOfLines = 0;
  }
  LyricLine *ln = _lyrics.lines[ip.row];
  c.textLabel.text = ln.text.length ? ln.text : (_lyrics.synced ? @"\u266A" : @" ");
  [self styleLyric:c.textLabel row:ip.row];
  return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  if (!_lyrics.synced) return;
  _lyrHold = 0; [[Player shared] seek:MAX(0, _lyrics.lines[ip.row].t + [Lyrics offsetFor:_shown])]; [self tick];
}
- (void)scrollViewWillBeginDragging:(UIScrollView *)sv { _lyrHold = [NSDate date].timeIntervalSince1970 + 4; } // don't fight the finger while reading
- (void)tickLyrics {
  if (!_lyrOn || _lyrState != 2 || !_lyrics.synced) return;
  double t = [Player shared].time + .25 - [Lyrics offsetFor:_shown]; NSInteger idx = -1; NSArray<LyricLine *> *L = _lyrics.lines;
  for (NSInteger i = 0; i < (NSInteger)L.count; i++) { if (L[i].t <= t) idx = i; else break; }
  if (idx == _lyrIdx) return;
  _lyrIdx = idx;
  for (NSIndexPath *ip in _lt.indexPathsForVisibleRows) { UITableViewCell *c = [_lt cellForRowAtIndexPath:ip]; if (c) [self styleLyric:c.textLabel row:ip.row]; }
  if (idx >= 0 && [NSDate date].timeIntervalSince1970 > _lyrHold)
    [_lt scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:idx inSection:0] atScrollPosition:UITableViewScrollPositionMiddle animated:YES];
}

- (void)refresh {
  Player *p = [Player shared]; Track *t = p.current;
  if (t != _shown) {
    _shown = t; _t.text = t.title; _a.text = t.artist;
    NSString *al = t.album ?: @""; NSInteger yr = t.year > 0 ? t.year : [[OnlineInfo shared] cachedYearFor:t];
    if (yr > 0) al = [NSString stringWithFormat:@"%@ \u00B7 %ld", al, (long)yr];
    _al.text = al;
    if (!yr && t) [[OnlineInfo shared] yearFor:t done:^(NSInteger y) { // nothing in the file or Jellyfin: fill it in when found online
      if (y > 0 && self->_shown == t) self->_al.text = [NSString stringWithFormat:@"%@ \u00B7 %ld", t.album ?: @"", (long)y];
    }];
    [UIView transitionWithView:_t duration:.25 options:UIViewAnimationOptionTransitionCrossDissolve animations:nil completion:nil];
    [Art image:t size:600 done:^(UIImage *i) {
      if (self->_shown != t) return;
      UIImage *im = i ?: [Art placeholder];
      [UIView transitionWithView:self->_art duration:.3 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{ self->_art.image = im; } completion:nil];
      [UIView transitionWithView:self->_bg duration:.5 options:UIViewAnimationOptionTransitionCrossDissolve animations:^{ self->_bg.image = im; } completion:nil];
    }];
    _lyrics = nil; _lyrState = 0; _lyrIdx = -1; [_lt reloadData];
    if (_lyrOn) [self loadLyrics]; else [self updateLyricsMessage];
  }
  if (![(_q.text ?: @"") isEqualToString:(t.quality ?: @"")]) { _q.text = t.quality; [self.view setNeedsLayout]; }
  _q.hidden = !t.quality.length;
  [self updateDownloadButton];
  [_play setImage:Glyph(p.playing ? 6 : 5, 28) forState:UIControlStateNormal];
  BOOL fav = t && [p isFavorite:t]; _favBtn.hidden = !t;
  [_favBtn setImage:Glyph(fav ? 24 : 23, 24) forState:UIControlStateNormal]; _favBtn.tintColor = fav ? ACCENT : [UIColor colorWithWhite:1 alpha:.75];
  _shuf.tintColor = p.shuffle ? ACCENT : [UIColor colorWithWhite:1 alpha:.55]; _rep.tintColor = p.repeat ? ACCENT : [UIColor colorWithWhite:1 alpha:.55];
  [self updateBottomBar];
  if (p.playing != _wasPlaying || !_art.transform.a) { // the cover shrinks a little while paused
    _wasPlaying = p.playing;
    [UIView animateWithDuration:.4 delay:0 usingSpringWithDamping:.7 initialSpringVelocity:0 options:UIViewAnimationOptionBeginFromCurrentState animations:^{
      self->_art.transform = p.playing ? CGAffineTransformIdentity : CGAffineTransformMakeScale(.86, .86);
      self->_artBox.layer.shadowOpacity = p.playing ? .55 : .25;
    } completion:nil];
  }
  [self tick];
}
- (void)tick {
  [self tickLyrics];
  if (_drag) return;
  Player *p = [Player shared]; double d = p.duration;
  _sl.maximumValue = d > 0 ? d : 1; _sl.value = p.time; _el.text = Dur(p.time);
  _rem.text = d > 0 ? [NSString stringWithFormat:@"-%@", Dur(MAX(0, d - p.time))] : @"";
  if (p.sleepAt > 0) [self updateBottomBar]; // the sleep countdown
}
@end

#pragma mark - Tabs + mini player

@interface MainTabs : UITabBarController @end
@implementation MainTabs {
  UIVisualEffectView *_mini; UIImageView *_thumb; UILabel *_t, *_a; UIButton *_play, *_next; Track *_shown;
  UIView *_track, *_bar; NSTimer *_progress;
}
- (UIButton *)btn:(int)k action:(SEL)sel {
  UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem]; b.tintColor = UIColor.whiteColor; [b setImage:Glyph(k, 24) forState:UIControlStateNormal];
  [b addTarget:[Player shared] action:sel forControlEvents:UIControlEventTouchUpInside]; Springy(b); [_mini.contentView addSubview:b]; return b;
}
- (void)viewDidLoad {
  [super viewDidLoad];
  _mini = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
  _mini.layer.cornerRadius = 14; _mini.clipsToBounds = YES; _mini.hidden = YES;
  [Theme dressMini:_mini]; // the theme's surface (flat, gloss, bevel...) and corner radius
  _thumb = [UIImageView new]; _thumb.layer.cornerRadius = MIN(20, RAD(6)); _thumb.clipsToBounds = YES; _thumb.contentMode = UIViewContentModeScaleAspectFill; [_mini.contentView addSubview:_thumb];
  _t = [Marquee new]; _t.textColor = UIColor.whiteColor; _t.font = [UIFont boldSystemFontOfSize:14]; [_mini.contentView addSubview:_t];
  _a = [UILabel new]; _a.textColor = DIM; _a.font = [UIFont systemFontOfSize:12]; [_mini.contentView addSubview:_a];
  _play = [self btn:5 action:@selector(toggle)]; _next = [self btn:7 action:@selector(next)];
  // A thin progress line along the bottom edge.
  _track = [UIView new]; _track.backgroundColor = [UIColor colorWithWhite:1 alpha:.12]; _track.userInteractionEnabled = NO; [_mini.contentView addSubview:_track];
  _bar = [UIView new]; _bar.backgroundColor = ACCENT; _bar.userInteractionEnabled = NO; [_mini.contentView addSubview:_bar];
  __weak MainTabs *weakSelf = self; // weak: a theme change replaces this controller, and the timer must not keep the old one alive
  _progress = [NSTimer timerWithTimeInterval:.5 repeats:YES block:^(NSTimer *tm) { MainTabs *me = weakSelf; if (me) [me tickProgress]; else [tm invalidate]; }];
  [[NSRunLoop mainRunLoop] addTimer:_progress forMode:NSRunLoopCommonModes];
  [_mini addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openNow)]];
  // Swipe the mini player left for the next song, right for the previous one; swipe up to open Now Playing.
  UISwipeGestureRecognizer *sl = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swiped:)]; sl.direction = UISwipeGestureRecognizerDirectionLeft;
  UISwipeGestureRecognizer *sr = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swiped:)]; sr.direction = UISwipeGestureRecognizerDirectionRight;
  UISwipeGestureRecognizer *su = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(openNow)]; su.direction = UISwipeGestureRecognizerDirectionUp;
  [_mini addGestureRecognizer:sl]; [_mini addGestureRecognizer:sr]; [_mini addGestureRecognizer:su];
  [self.view addSubview:_mini];
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refresh) name:PlayerChangedNotification object:nil];
  dispatch_async(dispatch_get_main_queue(), ^{ [self refresh]; }); // after launch finishes: a song may already be loaded (the interface is rebuilt when the theme changes)
}
- (void)dealloc { [_progress invalidate]; }
- (void)openNow {
  if (self.presentedViewController) return;
  NowPlayingVC *v = [NowPlayingVC new];
  v.modalPresentationStyle = UIModalPresentationOverFullScreen; v.modalPresentationCapturesStatusBarAppearance = YES; // the library shows behind it while you pull it down
  [self presentViewController:v animated:YES completion:nil];
}
- (void)swiped:(UISwipeGestureRecognizer *)g {
  BOOL left = g.direction == UISwipeGestureRecognizerDirectionLeft;
  UIView *c = _mini.contentView;
  [UIView animateWithDuration:.15 animations:^{ c.transform = CGAffineTransformMakeTranslation(left ? -40 : 40, 0); c.alpha = .3; } completion:^(BOOL f) {
    if (left) [[Player shared] next]; else [[Player shared] previous];
    c.transform = CGAffineTransformMakeTranslation(left ? 40 : -40, 0);
    [UIView animateWithDuration:.22 animations:^{ c.transform = CGAffineTransformIdentity; c.alpha = 1; }];
  }];
}
- (void)tickProgress {
  if (_mini.hidden) return;
  Player *p = [Player shared]; double d = p.duration, k = d > 0 ? MAX(0, MIN(1, p.time / d)) : 0;
  CGFloat w = _mini.bounds.size.width;
  _track.frame = CGRectMake(0, _mini.bounds.size.height - 2, w, 2);
  _bar.frame = CGRectMake(0, _mini.bounds.size.height - 2, w * k, 2);
}
- (void)viewDidLayoutSubviews {
  [super viewDidLayoutSubviews];
  CGFloat w = self.view.bounds.size.width - 16, h = 60;
  _mini.bounds = CGRectMake(0, 0, w, h); _mini.center = CGPointMake(8 + w / 2, CGRectGetMinY(self.tabBar.frame) - 6 - h / 2); // bounds + center: it may be mid-animation
  UIView *surface = [_mini.contentView viewWithTag:7701]; // ThemeFX's panel: keep it the mini player's size
  if (surface && !CGRectEqualToRect(surface.frame, _mini.bounds)) { surface.frame = _mini.bounds; [surface setNeedsDisplay]; }
  _thumb.frame = CGRectMake(10, 10, 40, 40);
  _t.frame = CGRectMake(60, 11, w - 160, 20); _a.frame = CGRectMake(60, 31, w - 160, 18);
  _play.frame = CGRectMake(w - 96, 0, 48, h); _next.frame = CGRectMake(w - 48, 0, 48, h);
  [self.view bringSubviewToFront:_mini];
}
- (void)refresh {
  Player *p = [Player shared]; Track *t = p.current;
  BOOL wasHidden = _mini.hidden;
  _mini.hidden = !t; _t.text = t.title;
  _a.text = t.album.length ? [NSString stringWithFormat:@"%@ · %@", t.artist, t.album] : t.artist;
  if (t && wasHidden) { // first song: the mini player rises into place
    _mini.transform = CGAffineTransformMakeTranslation(0, 90); _mini.alpha = 0;
    [UIView animateWithDuration:.45 delay:0 usingSpringWithDamping:.8 initialSpringVelocity:0 options:0 animations:^{
      self->_mini.transform = CGAffineTransformIdentity; self->_mini.alpha = 1;
    } completion:nil];
  }
  [self tickProgress];
  [_play setImage:Glyph(p.playing ? 6 : 5, 24) forState:UIControlStateNormal];
  if (t != _shown) {
    _shown = t; _thumb.image = [Art placeholder];
    if (t) [Art image:t size:100 done:^(UIImage *i) { if (i && self->_shown == t) self->_thumb.image = i; }];
  }
}
@end

#pragma mark - Library tab (Albums, Artists and Songs behind one switch)

@interface LibraryVC : UIViewController
@property (nonatomic, strong) ListVC *artists, *songs;
@end
@implementation LibraryVC {
  UISegmentedControl *_seg; UIViewController *_child; AlbumsVC *_albums;
}
- (instancetype)init { self = [super initWithNibName:nil bundle:nil]; self.title = @"Library"; return self; } // set now so the tab has its name
- (void)viewDidLoad {
  [super viewDidLoad];
  self.view.backgroundColor = ART;
  self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  _seg = [[UISegmentedControl alloc] initWithItems:@[@"Albums", @"Artists", @"Songs"]];
  _seg.tintColor = ACCENT; _seg.frame = CGRectMake(0, 0, 250, 30);
  _seg.selectedSegmentIndex = MAX(0, MIN(2, [[NSUserDefaults standardUserDefaults] integerForKey:@"libraryTab"]));
  [_seg addTarget:self action:@selector(segChanged) forControlEvents:UIControlEventValueChanged];
  self.navigationItem.titleView = _seg;
  _albums = [AlbumsVC new];
  [self show];
}
- (void)segChanged { [[NSUserDefaults standardUserDefaults] setInteger:_seg.selectedSegmentIndex forKey:@"libraryTab"]; [self show]; }
- (void)show {
  NSInteger m = _seg.selectedSegmentIndex;
  UIViewController *next = m == 0 ? (UIViewController *)_albums : (m == 1 ? (UIViewController *)self.artists : (UIViewController *)self.songs);
  if (!next || next == _child) return;
  if (_child) { [_child willMoveToParentViewController:nil]; [_child.view removeFromSuperview]; [_child removeFromParentViewController]; }
  _child = next;
  [self addChildViewController:next]; next.view.frame = self.view.bounds;
  next.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  [self.view addSubview:next.view]; [next didMoveToParentViewController:self];
}
@end

#pragma mark - Home tab (shelves of albums, smart playlists)

// A horizontal row of album covers inside one table row.
@interface ShelfCell : UITableViewCell <UICollectionViewDataSource, UICollectionViewDelegate>
@property (nonatomic, strong) NSArray<Album *> *albums;
@property (nonatomic, copy) void (^pick)(Album *a);
@property (nonatomic, copy) void (^hold)(Album *a);
@end
@implementation ShelfCell { UICollectionView *_cv; }
- (instancetype)initWithStyle:(UITableViewCellStyle)st reuseIdentifier:(NSString *)r {
  self = [super initWithStyle:st reuseIdentifier:r];
  self.backgroundColor = UIColor.clearColor; self.selectionStyle = UITableViewCellSelectionStyleNone;
  UICollectionViewFlowLayout *lay = [UICollectionViewFlowLayout new];
  lay.scrollDirection = UICollectionViewScrollDirectionHorizontal; lay.itemSize = CGSizeMake(130, 172);
  lay.minimumLineSpacing = 14; lay.sectionInset = UIEdgeInsetsMake(0, 16, 0, 16);
  _cv = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:lay];
  _cv.backgroundColor = UIColor.clearColor; _cv.showsHorizontalScrollIndicator = NO; _cv.dataSource = self; _cv.delegate = self;
  _cv.decelerationRate = UIScrollViewDecelerationRateFast;
  [_cv registerClass:[AlbumCell class] forCellWithReuseIdentifier:@"a"];
  [_cv addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(held:)]];
  [self.contentView addSubview:_cv];
  return self;
}
- (void)layoutSubviews { [super layoutSubviews]; _cv.frame = CGRectMake(0, 8, self.contentView.bounds.size.width, 176); }
- (void)setAlbums:(NSArray<Album *> *)albums { _albums = albums; [_cv reloadData]; [_cv setContentOffset:CGPointZero animated:NO]; }
- (NSInteger)collectionView:(UICollectionView *)cv numberOfItemsInSection:(NSInteger)s { return _albums.count; }
- (UICollectionViewCell *)collectionView:(UICollectionView *)cv cellForItemAtIndexPath:(NSIndexPath *)ip {
  AlbumCell *c = [cv dequeueReusableCellWithReuseIdentifier:@"a" forIndexPath:ip];
  Album *a = _albums[ip.item];
  c.t.text = a.title; c.a.text = a.artist; c.art.image = [Art placeholder]; c.art.layer.cornerRadius = RAD(8);
  NSString *tok = [NSString stringWithFormat:@"%p", a]; c.token = tok;
  [Art image:a.tracks.firstObject size:260 done:^(UIImage *i) { if (i && [c.token isEqualToString:tok]) c.art.image = i; }];
  return c;
}
- (void)collectionView:(UICollectionView *)cv didSelectItemAtIndexPath:(NSIndexPath *)ip { if (self.pick) self.pick(_albums[ip.item]); }
- (void)held:(UILongPressGestureRecognizer *)g {
  if (g.state != UIGestureRecognizerStateBegan || !self.hold) return;
  NSIndexPath *ip = [_cv indexPathForItemAtPoint:[g locationInView:_cv]]; if (ip) self.hold(_albums[ip.item]);
}
@end

@interface HomeVC : UITableViewController @end
@implementation HomeVC { NSArray<NSDictionary *> *_secs; } // each: title + albums (a shelf) or rows
- (instancetype)init { self = [super initWithStyle:UITableViewStylePlain]; self.title = @"Home"; return self; }
- (void)openStats { [self.navigationController pushViewController:[StatsVC new] animated:YES]; }
- (void)openSettings { OpenSettings(self); }
- (void)viewDidLoad {
  [super viewDidLoad];
  UITableView *tv = self.tableView;
  tv.backgroundColor = BG; tv.separatorColor = [Theme separator];
  tv.contentInset = UIEdgeInsetsMake(0, 0, 76, 0); tv.scrollIndicatorInsets = tv.contentInset; // clear of the mini player
  [tv registerClass:[ShelfCell class] forCellReuseIdentifier:@"s"]; [tv registerClass:[RowCell class] forCellReuseIdentifier:@"r"];
  self.navigationItem.titleView = LogoTitle(); self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
  // Listening Stats on the left, Settings on the right.
  UIBarButtonItem *stats = [[UIBarButtonItem alloc] initWithImage:Glyph(14, 22) style:UIBarButtonItemStylePlain target:self action:@selector(openStats)];
  UIBarButtonItem *gear = [[UIBarButtonItem alloc] initWithImage:Glyph(15, 22) style:UIBarButtonItemStylePlain target:self action:@selector(openSettings)];
  stats.accessibilityLabel = @"Listening Stats"; gear.accessibilityLabel = @"Settings";
  self.navigationItem.leftBarButtonItem = stats; self.navigationItem.rightBarButtonItem = gear;
  NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
  [nc addObserver:self selector:@selector(rebuild) name:LibraryChangedNotification object:nil];
  [self rebuild];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)viewWillAppear:(BOOL)a { [super viewWillAppear:a]; [self rebuild]; } // "Recently Played" changes as you listen
- (void)rebuild {
  Library *lib = [Library shared]; Stats *st = [Stats shared];
  NSMutableDictionary<NSString *, Album *> *byKey = [NSMutableDictionary dictionary];
  for (Album *a in lib.albums) { NSString *k = a.tracks.firstObject.key; if (k) byKey[k] = a; }
  Album *(^albumOf)(Track *) = ^Album *(Track *t) { return t.key ? byKey[t.key] : nil; };
  NSMutableArray *secs = [NSMutableArray array];
  // Recently played albums, newest first.
  NSMutableArray<Album *> *recent = [NSMutableArray array];
  for (NSString *u in [st recentUIDs:300]) {
    Album *a = albumOf([lib trackForUID:u]); if (a && ![recent containsObject:a]) [recent addObject:a];
    if (recent.count >= 15) break;
  }
  if (recent.count) [secs addObject:@{@"title": @"Recently Played", @"albums": recent}];
  // Recently added albums: by their newest song.
  NSMutableArray<Album *> *added = [NSMutableArray array]; NSMutableDictionary<NSValue *, NSNumber *> *when = [NSMutableDictionary dictionary];
  for (Album *a in lib.albums) {
    NSTimeInterval m = 0; for (Track *t in a.tracks) m = MAX(m, t.added);
    if (m > 0) { [added addObject:a]; when[[NSValue valueWithNonretainedObject:a]] = @(m); }
  }
  [added sortUsingComparator:^NSComparisonResult(Album *x, Album *y) {
    return [when[[NSValue valueWithNonretainedObject:y]] compare:when[[NSValue valueWithNonretainedObject:x]]];
  }];
  if (added.count > 15) [added removeObjectsInRange:NSMakeRange(15, added.count - 15)];
  if (added.count) [secs addObject:@{@"title": @"Recently Added", @"albums": added}];
  // Smart playlists, and shuffle everything.
  NSMutableArray *rows = [NSMutableArray array];
  if (lib.songs.count) {
    Row *all = [Row new]; all.title = @"Shuffle All Songs"; all.sub = [NSString stringWithFormat:@"%@ songs", FormatCount((NSInteger)lib.songs.count)];
    all.image = IconTile(21, ACCENT);
    all.tap = ^(UIViewController *vc) { [[Player shared] shuffleQueue:[Library shared].songs]; };
    [rows addObject:all];
  }
  for (NSInteger k = 0; k < SmartCount; k++) [rows addObject:SmartRow(k)];
  [secs addObject:@{@"title": @"Smart Playlists", @"rows": rows}];
  // Your most played albums, all time.
  NSDictionary<NSString *, NSNumber *> *pc = [st playCounts]; NSMutableDictionary<NSValue *, NSNumber *> *score = [NSMutableDictionary dictionary];
  NSMutableArray<Album *> *top = [NSMutableArray array];
  for (NSString *u in pc) {
    Album *a = albumOf([lib trackForUID:u]); if (!a) continue;
    NSValue *k = [NSValue valueWithNonretainedObject:a];
    if (!score[k]) [top addObject:a];
    score[k] = @(score[k].integerValue + pc[u].integerValue);
  }
  [top sortUsingComparator:^NSComparisonResult(Album *x, Album *y) {
    return [score[[NSValue valueWithNonretainedObject:y]] compare:score[[NSValue valueWithNonretainedObject:x]]];
  }];
  if (top.count > 15) [top removeObjectsInRange:NSMakeRange(15, top.count - 15)];
  if (top.count) [secs addObject:@{@"title": @"Your Top Albums", @"albums": top}];
  _secs = secs;
  UILabel *empty = nil;
  if (!lib.songs.count) {
    empty = [UILabel new]; empty.numberOfLines = 0; empty.textAlignment = NSTextAlignmentCenter; empty.textColor = DIM; empty.font = [UIFont systemFontOfSize:15];
    empty.text = lib.status ?: @"Your library is empty.\nPick a music source in Settings.";
  }
  [Theme backdrop:self.tableView message:empty];
  [self.tableView reloadData];
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tv { return _secs.count; }
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)s { return _secs[s][@"albums"] ? 1 : [_secs[s][@"rows"] count]; }
- (CGFloat)tableView:(UITableView *)tv heightForRowAtIndexPath:(NSIndexPath *)ip { return _secs[ip.section][@"albums"] ? 192 : 64; }
- (CGFloat)tableView:(UITableView *)tv heightForHeaderInSection:(NSInteger)s { return 44; }
- (UIView *)tableView:(UITableView *)tv viewForHeaderInSection:(NSInteger)s {
  UIView *h = [[UIView alloc] initWithFrame:CGRectMake(0, 0, tv.bounds.size.width, 44)];
  h.backgroundColor = UIColor.clearColor;   // see-through: the theme shows behind
  UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(16, 12, tv.bounds.size.width - 32, 28)];
  l.text = _secs[s][@"title"]; l.font = [UIFont boldSystemFontOfSize:21]; l.textColor = UIColor.whiteColor; [h addSubview:l];
  l.layer.shadowColor = UIColor.blackColor.CGColor; l.layer.shadowOpacity = .6; l.layer.shadowRadius = 3; l.layer.shadowOffset = CGSizeZero;
  return h;
}
- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)ip {
  NSDictionary *sec = _secs[ip.section];
  if (sec[@"albums"]) {
    ShelfCell *c = [tv dequeueReusableCellWithIdentifier:@"s" forIndexPath:ip];
    __weak HomeVC *ws = self;
    c.pick = ^(Album *a) { [ws.navigationController pushViewController:AlbumDetail(a) animated:YES]; };
    c.hold = ^(Album *a) { if (ws) AlbumOptions(ws, a); };
    c.albums = sec[@"albums"];
    return c;
  }
  RowCell *c = [tv dequeueReusableCellWithIdentifier:@"r" forIndexPath:ip];
  Row *r = sec[@"rows"][ip.row];
  c.textLabel.text = r.title; c.detailTextLabel.text = r.sub; c.textLabel.textColor = UIColor.whiteColor;
  c.art.hidden = !r.image; c.art.image = r.image; c.round = NO; c.token = nil;
  c.accessoryType = r.chevron ? UITableViewCellAccessoryDisclosureIndicator : UITableViewCellAccessoryNone;
  return c;
}
- (void)tableView:(UITableView *)tv didSelectRowAtIndexPath:(NSIndexPath *)ip {
  [tv deselectRowAtIndexPath:ip animated:YES];
  NSDictionary *sec = _secs[ip.section]; if (sec[@"albums"]) return;
  Row *r = sec[@"rows"][ip.row]; if (r.tap) r.tap(self);
}
@end

#pragma mark - Logos for Settings > About

// The GitHub logo (0) or the website's T (1), white on transparent, from LogoData.h.
UIImage *AboutLogo(NSInteger which) {
  static NSMutableDictionary<NSNumber *, UIImage *> *cache;
  if (!cache) cache = [NSMutableDictionary dictionary];
  if (cache[@(which)]) return cache[@(which)];
  NSData *d = [[NSData alloc] initWithBase64EncodedString:which ? kTykeLogoB64 : kGitHubLogoB64 options:NSDataBase64DecodingIgnoreUnknownCharacters];
  UIImage *logo = d ? [UIImage imageWithData:d] : nil; if (!logo) return nil;
  const CGFloat S = 30;
  UIGraphicsBeginImageContextWithOptions(CGSizeMake(S, S), NO, 0);
  CGFloat k = MIN(S / logo.size.width, S / logo.size.height), w = logo.size.width * k, h = logo.size.height * k;
  [logo drawInRect:CGRectMake((S - w) / 2, (S - h) / 2, w, h)];
  UIImage *i = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  cache[@(which)] = i; return i;
}

#pragma mark - App delegate

#pragma mark - Loading cover (shown at launch until the library has loaded)

// The app icon with an empty U (as in the launch image) that fills up with a moving wave while the library loads. Once it has
// loaded, the U fills to the top, the icon pops with a ring of light, and the cover zooms away into the app.
// It goes after 12 seconds whatever happens (Home then shows the status itself).
static UIBezierPath *IconU(CGFloat s) {   // the U of the app icon, drawn on a 180 x 180 icon, scaled by s
  UIBezierPath *u = [UIBezierPath bezierPath];
  [u moveToPoint:CGPointMake(72 * s, 48 * s)];
  [u addQuadCurveToPoint:CGPointMake(56 * s, 64 * s) controlPoint:CGPointMake(56 * s, 42 * s)];
  [u addLineToPoint:CGPointMake(56 * s, 103 * s)];
  [u addArcWithCenter:CGPointMake(82 * s, 103 * s) radius:26 * s startAngle:M_PI endAngle:0 clockwise:NO];
  [u addLineToPoint:CGPointMake(108 * s, 64 * s)];
  [u addQuadCurveToPoint:CGPointMake(124 * s, 48 * s) controlPoint:CGPointMake(108 * s, 42 * s)];
  return u;
}
@interface LoadingCover : UIView @end
@implementation LoadingCover { UILabel *_note; BOOL _finishing; NSDate *_shown; CALayer *_tile, *_rise; CGFloat _full; }
- (CAShapeLayer *)uLayer:(CGFloat)s color:(UIColor *)c {
  CAShapeLayer *l = [CAShapeLayer layer]; l.path = IconU(s).CGPath; l.fillColor = nil; l.strokeColor = c.CGColor;
  l.lineWidth = 16 * s; l.lineCap = kCALineCapRound; l.lineJoin = kCALineJoinRound; return l;
}
- (instancetype)initWithFrame:(CGRect)f {
  self = [super initWithFrame:f];
  self.backgroundColor = [UIColor colorWithRed:15 / 255.0 green:15 / 255.0 blue:20 / 255.0 alpha:1];
  self.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  CGFloat W = f.size.width, cy = f.size.height / 2 - 40, T = 120, s = T / 180;
  // The icon's tile: its pink-to-purple gradient, glowing softly.
  CAGradientLayer *tile = [CAGradientLayer layer]; _tile = tile;
  tile.colors = @[(id)[UIColor colorWithRed:250 / 255.0 green:77 / 255.0 blue:112 / 255.0 alpha:1].CGColor,
                  (id)[UIColor colorWithRed:94 / 255.0 green:16 / 255.0 blue:102 / 255.0 alpha:1].CGColor];
  tile.startPoint = CGPointZero; tile.endPoint = CGPointMake(1, 1);
  tile.bounds = CGRectMake(0, 0, T, T); tile.position = CGPointMake(W / 2, cy); tile.cornerRadius = 26;
  tile.shadowColor = [UIColor colorWithRed:250 / 255.0 green:69 / 255.0 blue:107 / 255.0 alpha:1].CGColor;
  tile.shadowOffset = CGSizeZero; tile.shadowRadius = 26; tile.shadowOpacity = .35;
  tile.shadowPath = [UIBezierPath bezierPathWithRoundedRect:tile.bounds cornerRadius:26].CGPath;
  CABasicAnimation *glow = [CABasicAnimation animationWithKeyPath:@"shadowOpacity"];
  glow.fromValue = @.2; glow.toValue = @.6; glow.duration = 1.1; glow.autoreverses = YES; glow.repeatCount = HUGE_VALF;
  [tile addAnimation:glow forKey:@"g"];
  [self.layer addSublayer:tile];
  // The empty U, then the white that fills it: a wave in a layer that rises, seen only through the U.
  [tile addSublayer:[self uLayer:s color:[UIColor colorWithWhite:1 alpha:.22]]];
  CALayer *inside = [CALayer layer]; inside.frame = tile.bounds; inside.mask = [self uLayer:s color:UIColor.blackColor];
  [tile addSublayer:inside];
  _rise = [CALayer layer]; _rise.anchorPoint = CGPointZero; _rise.bounds = CGRectMake(0, 0, T, T * 2); _rise.position = CGPointMake(0, T);
  [inside addSublayer:_rise];
  CAShapeLayer *wave = [CAShapeLayer layer]; UIBezierPath *wp = [UIBezierPath bezierPath]; CGFloat amp = 4;
  [wp moveToPoint:CGPointMake(-T, 0)];
  for (CGFloat x = -T; x <= 2 * T; x += 2) [wp addLineToPoint:CGPointMake(x, amp * sin(x / T * 2 * M_PI))];
  [wp addLineToPoint:CGPointMake(2 * T, T * 2)]; [wp addLineToPoint:CGPointMake(-T, T * 2)]; [wp closePath];
  wave.path = wp.CGPath; wave.fillColor = UIColor.whiteColor.CGColor; wave.frame = CGRectMake(0, 0, T, T * 2);
  CABasicAnimation *roll = [CABasicAnimation animationWithKeyPath:@"position.x"];   // the wave rolls sideways
  roll.byValue = @(T); roll.duration = 1.2; roll.repeatCount = HUGE_VALF; [wave addAnimation:roll forKey:@"r"];
  [_rise addSublayer:wave];
  // Rise quickly at first, then slower and slower, up to most of the way while it waits.
  _full = 36 * s - 6; CGFloat most = _full + (T - _full) * .18;
  CABasicAnimation *up = [CABasicAnimation animationWithKeyPath:@"position.y"];
  up.fromValue = @(T); up.toValue = @(most); up.duration = 3.2;
  up.timingFunction = [CAMediaTimingFunction functionWithControlPoints:.2 :.7 :.3 :1];
  _rise.position = CGPointMake(0, most); [_rise addAnimation:up forKey:@"up"];
  _note = [[UILabel alloc] initWithFrame:CGRectMake(20, cy + T / 2 + 34, W - 40, 40)];
  _note.textAlignment = NSTextAlignmentCenter; _note.numberOfLines = 2; _note.font = [UIFont systemFontOfSize:14];
  _note.textColor = [UIColor colorWithWhite:1 alpha:.5]; _note.text = @"Loading your music...";
  [self addSubview:_note];
  _shown = [NSDate date];
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(check) name:LibraryChangedNotification object:nil];
  __weak LoadingCover *ws = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(12 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [ws finish]; });
  return self;
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)check {
  Library *lib = [Library shared];
  if (lib.status.length) _note.text = lib.status;
  if (!lib.loaded && !lib.songs.count) return;
  NSTimeInterval wait = MAX(0, .6 + _shown.timeIntervalSinceNow);   // let the U start filling first, so it never just flashes
  __weak LoadingCover *ws = self;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(wait * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [ws finish]; });
}
// Fill the U to the top, pop the icon with a ring of light, then zoom away into the app.
- (void)finish {
  if (_finishing) return; _finishing = YES;
  [[NSNotificationCenter defaultCenter] removeObserver:self];
  [UIView animateWithDuration:.2 animations:^{ self->_note.alpha = 0; }];
  CGFloat now = [(NSNumber *)[_rise.presentationLayer valueForKeyPath:@"position.y"] doubleValue];
  [_rise removeAnimationForKey:@"up"];
  [CATransaction begin];
  [CATransaction setCompletionBlock:^{ [self pop]; }];
  CABasicAnimation *top = [CABasicAnimation animationWithKeyPath:@"position.y"];
  top.fromValue = @(now); top.toValue = @(_full); top.duration = .35;
  top.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseIn];
  _rise.position = CGPointMake(0, _full); [_rise addAnimation:top forKey:@"top"];
  [CATransaction commit];
}
- (void)pop {
  CAKeyframeAnimation *bounce = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
  bounce.values = @[@1, @1.14, @.96, @1.02, @1]; bounce.keyTimes = @[@0, @.3, @.6, @.8, @1]; bounce.duration = .45;
  [_tile addAnimation:bounce forKey:@"pop"];
  for (int i = 0; i < 2; i++) {   // two rings of light spread out from the icon
    CAShapeLayer *ring = [CAShapeLayer layer]; CGFloat r = 64;
    ring.path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(-r, -r, r * 2, r * 2) cornerRadius:30].CGPath;
    ring.position = _tile.position; ring.fillColor = nil; ring.lineWidth = 3;
    ring.strokeColor = (i ? [UIColor colorWithRed:250 / 255.0 green:69 / 255.0 blue:107 / 255.0 alpha:1] : UIColor.whiteColor).CGColor;
    ring.opacity = 0; [self.layer insertSublayer:ring below:_tile];
    CABasicAnimation *grow = [CABasicAnimation animationWithKeyPath:@"transform.scale"]; grow.fromValue = @1; grow.toValue = @3.2;
    CABasicAnimation *fade = [CABasicAnimation animationWithKeyPath:@"opacity"]; fade.fromValue = @.9; fade.toValue = @0;
    CAAnimationGroup *g = [CAAnimationGroup animation]; g.animations = @[grow, fade]; g.duration = .7;
    g.beginTime = CACurrentMediaTime() + .08 + i * .12; g.fillMode = kCAFillModeBackwards;
    g.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    [ring addAnimation:g forKey:@"ring"];
  }
  [UIView animateWithDuration:.45 delay:.3 options:UIViewAnimationOptionCurveEaseIn animations:^{
    self.alpha = 0; self.transform = CGAffineTransformMakeScale(1.25, 1.25);
  } completion:^(BOOL d) { [self removeFromSuperview]; }];
}
@end

@interface AppDelegate () <UITabBarControllerDelegate> @end
@implementation AppDelegate
// "Open in Utopia" from Files, Safari, Mail or a file manager: playlist files are imported, .lrc files saved as lyrics.
- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary *)o {
  if (!url.isFileURL) return NO;
  UITabBarController *t = (UITabBarController *)self.window.rootViewController;
  if (![t isKindOfClass:UITabBarController.class]) return NO;
  if ([url.pathExtension.lowercaseString isEqualToString:@"lrc"]) { SaveLyricsFiles(@[url]); return YES; }
  if (t.presentedViewController) [t dismissViewControllerAnimated:NO completion:nil];
  t.selectedIndex = MIN(2, (NSInteger)t.viewControllers.count - 1); // the Playlists tab
  [[NSUserDefaults standardUserDefaults] setInteger:(NSInteger)t.selectedIndex forKey:@"lastTab"];
  UINavigationController *n = (UINavigationController *)t.selectedViewController;
  if ([n isKindOfClass:UINavigationController.class]) [n popToRootViewControllerAnimated:NO];
  UIViewController *vc = [n isKindOfClass:UINavigationController.class] ? n.topViewController : n;
  dispatch_async(dispatch_get_main_queue(), ^{ ImportPlaylistURLs(vc, @[url]); });
  return YES;
}
- (void)tabBarController:(UITabBarController *)t didSelectViewController:(UIViewController *)vc { // reopen on the tab you used last
  [[NSUserDefaults standardUserDefaults] setInteger:(NSInteger)t.selectedIndex forKey:@"lastTab"];
  // The chosen tab's icon gives a little bounce.
  NSMutableArray<UIView *> *buttons = [NSMutableArray array];
  for (UIView *v in t.tabBar.subviews) if ([v isKindOfClass:UIControl.class]) [buttons addObject:v];
  [buttons sortUsingComparator:^NSComparisonResult(UIView *a, UIView *b) { return a.frame.origin.x < b.frame.origin.x ? NSOrderedAscending : NSOrderedDescending; }];
  NSUInteger i = t.selectedIndex;
  if (i < buttons.count && !UIAccessibilityIsReduceMotionEnabled()) {
    UIView *b = buttons[i]; UIView *icon = nil;
    for (UIView *s in b.subviews) if ([s isKindOfClass:UIImageView.class]) { icon = s; break; }
    icon.transform = CGAffineTransformMakeScale(.72, .72);
    [UIView animateWithDuration:.5 delay:0 usingSpringWithDamping:.42 initialSpringVelocity:8 options:UIViewAnimationOptionAllowUserInteraction
                     animations:^{ icon.transform = CGAffineTransformIdentity; } completion:nil];
  }
}
- (UINavigationController *)nav:(UIViewController *)vc icon:(int)k {
  UINavigationController *n = [[UINavigationController alloc] initWithRootViewController:vc];
  [Theme dressNav:n.navigationBar]; // bar color, tint and the theme's typeface
  n.tabBarItem.title = vc.title; n.tabBarItem.image = Glyph(k, 26);
  int sel = k == 20 ? 30 : (k == 0 ? 31 : k); // Home and Library fill in when selected
  n.tabBarItem.selectedImage = Glyph(sel, 26);
  return n;
}
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)o {
  [Settings registerDefaults];
  // Throw away the pictures iOS saved of Utopia's screen, so an old one can't show when it opens next. Only Utopia's own folder:
  // the app lives in /Applications, where the Caches folder is shared with other apps.
  NSString *caches = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
  NSString *mine = NSBundle.mainBundle.bundleIdentifier;
  if (mine.length) [[NSFileManager defaultManager] removeItemAtPath:[[caches stringByAppendingPathComponent:@"Snapshots"] stringByAppendingPathComponent:mine] error:nil];
  // Safety net: if the app has died during startup twice in a row, go back to the default theme so it can open.
  NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
  NSInteger fails = [ud integerForKey:@"launchFails"];
  if (fails >= 2) { [ud setInteger:0 forKey:@"theme"]; fails = 0; }
  [ud setInteger:fails + 1 forKey:@"launchFails"]; [ud synchronize];
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    [ud setInteger:0 forKey:@"launchFails"]; [ud synchronize]; // made it: this launch counts as good
  });
  ThemeFontsEnable();
  self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
  [self buildInterface];
  [self.window makeKeyAndVisible];
  [Theme dressWindow:self.window];
  LoadingCover *cover = [[LoadingCover alloc] initWithFrame:self.window.bounds];   // until the library has loaded
  [self.window addSubview:cover];
  dispatch_async(dispatch_get_main_queue(), ^{ [self.window bringSubviewToFront:cover]; }); // stays above the tabs even if they are added late
  [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingChanged:) name:SettingsChangedNotification object:nil];
  [Player shared]; [Eq shared]; [Playlists shared]; [Downloads shared]; [[Library shared] reload]; // reload shows the saved library at once, then syncs if Sync on launch is on
  return YES;
}
// A new theme: every screen read its colors, fonts and artwork when it was made, so build the whole interface again,
// then bring the person back to Settings (from the Home tab), where they picked it.
- (void)settingChanged:(NSNotification *)n {
  BOOL live = [n.userInfo[@"key"] isEqual:@"liveThemes"]; // the Animated backgrounds switch: rebuild too, then back to Settings
  if (![n.userInfo[@"key"] isEqual:@"theme"] && !live) return;
  dispatch_async(dispatch_get_main_queue(), ^{ // let the picker finish closing first
    UIViewController *root = self.window.rootViewController;
    void (^rebuild)(void) = ^{
      [self buildInterface];
      [Theme dressWindow:self.window];
      UITabBarController *t = (UITabBarController *)self.window.rootViewController;
      t.selectedIndex = 0;
      UINavigationController *more = (UINavigationController *)t.selectedViewController;
      [more pushViewController:[SettingsVC new] animated:NO];
      if (!live) [more pushViewController:[ThemePickerVC new] animated:NO];
      [UIView transitionWithView:self.window duration:.35 options:UIViewAnimationOptionTransitionCrossDissolve animations:nil completion:nil];
    };
    if (root.presentedViewController) [root dismissViewControllerAnimated:NO completion:rebuild]; else rebuild();
  });
}
- (void)buildInterface {
  Library *lib = [Library shared];
  ListVC *artists = [ListVC new]; artists.title = @"Artists"; artists.indexed = YES; artists.showSettings = YES; artists.emptyText = @"No artists yet";
  artists.build = ^NSArray *(NSString *q) { return Grouped(lib.artists, ^NSString *(id x) { return ((Artist *)x).name; }, ^Row *(id x) { return ArtistRow(x); }); };
  ListVC *songs = [ListVC new]; songs.title = @"Songs"; songs.indexed = YES; songs.showSettings = YES; songs.showsCount = YES; songs.emptyText = @"No songs yet";
  songs.build = ^NSArray *(NSString *q) { NSArray *all = lib.songs; return Grouped(all, ^NSString *(id x) { return ((Track *)x).title; }, ^Row *(id x) { return SongRow(x, all); }); };
  ListVC *search = [ListVC new]; search.title = @"Search"; search.searchable = YES; search.emptyText = @"Search your songs, albums, and artists.";
  search.build = ^NSArray *(NSString *q) {
    if (!q.length) { // nothing typed yet: the songs, albums and artists you opened from here before
      NSMutableArray *rows = [NSMutableArray array];
      for (NSDictionary *it in RecentList()) {
        NSString *k = it[@"k"], *ident = it[@"id"]; Row *r = nil;
        if ([k isEqual:@"song"]) { Track *t = [lib trackForUID:ident]; if (t) { r = SongRow(t, @[t]); r.sub = [NSString stringWithFormat:@"Song · %@", t.artist]; } }
        else if ([k isEqual:@"album"]) { Album *a = FindAlbum([lib trackForUID:ident]); if (a) { r = AlbumRow(a); r.sub = [NSString stringWithFormat:@"Album · %@", a.artist]; } }
        else if ([k isEqual:@"artist"]) { Artist *x = FindArtist(ident); if (x) { r = ArtistRow(x); r.sub = @"Artist"; } }
        if (!r) continue; // not in the current music source
        r.del = ^{ RecentRemove(it); };
        [rows addObject:r];
      }
      if (!rows.count) return @[];
      Row *clear = [Row new]; clear.title = @"Clear Recent"; clear.tap = ^(UIViewController *vc) { RecentSave(@[]); };
      [rows addObject:clear];
      return @[S(@"Recent", rows)];
    }
    NSMutableArray *ar = [NSMutableArray array], *al = [NSMutableArray array], *tr = [NSMutableArray array], *so = [NSMutableArray array], *out = [NSMutableArray array];
    for (Artist *x in lib.artists) if (Hit(x.name, q)) [ar addObject:ArtistRow(x)];
    for (Album *x in lib.albums) if (Hit(x.title, q) || Hit(x.artist, q)) [al addObject:AlbumRow(x)];
    NSString *fq = [q stringByFoldingWithOptions:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch locale:nil];
    for (Track *t in lib.songs) if ([t.hay rangeOfString:fq].location != NSNotFound) [tr addObject:t]; // t.hay is folded once at load: instant over 20,000 songs
    for (Track *t in tr) { if (so.count >= 100) break; [so addObject:SongRow(t, tr)]; }
    if (ar.count) [out addObject:S(@"Artists", ar)]; if (al.count) [out addObject:S(@"Albums", al)]; if (so.count) [out addObject:S(@"Songs", so)];
    return out;
  };
  MainTabs *t = [MainTabs new];
  LibraryVC *library = [LibraryVC new]; library.artists = artists; library.songs = songs;
  t.viewControllers = @[[self nav:[HomeVC new] icon:20], [self nav:library icon:0], [self nav:PlaylistsRoot() icon:9], [self nav:MakeDownloadsScreen(YES) icon:13], [self nav:search icon:3]];
  t.selectedIndex = MAX(0, MIN(4, [[NSUserDefaults standardUserDefaults] integerForKey:@"lastTab"]));
  t.delegate = self;
  [Theme dressTabs:t.tabBar];
  self.window.rootViewController = t; self.window.backgroundColor = BG;
}
// iOS takes a picture of the screen as the app leaves it (into the app switcher, Home, or the lock screen) and shows that picture
// the next time the app opens, even after it was swiped away. So whenever the app stops being in front, the launch picture goes
// over the screen first: opening then always starts from the empty U, never a flash of the old screen.
// (The app switcher never sends "entered background" before you swipe the app away, so this must happen on "resign active".)
- (void)coverForSnapshot {
  if ([self.window viewWithTag:7790]) return;
  UIImageView *shield = [[UIImageView alloc] initWithFrame:self.window.bounds]; shield.tag = 7790;
  shield.image = [UIImage imageNamed:@"Default-568h"]; shield.contentMode = UIViewContentModeScaleAspectFill;
  shield.backgroundColor = [UIColor colorWithRed:15 / 255.0 green:15 / 255.0 blue:20 / 255.0 alpha:1];
  shield.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
  [self.window addSubview:shield];
}
- (void)applicationWillResignActive:(UIApplication *)app { [self coverForSnapshot]; }
- (void)applicationDidEnterBackground:(UIApplication *)app {
  [[Stats shared] flush]; [[Player shared] saveState];
  [self coverForSnapshot];
  [app ignoreSnapshotOnNextApplicationLaunch];
}
- (void)applicationDidBecomeActive:(UIApplication *)app {   // in front again: take the cover away
  UIView *shield = [self.window viewWithTag:7790]; if (!shield) return;
  shield.tag = 0;   // a new cover can go up while this one fades
  [UIView animateWithDuration:.2 animations:^{ shield.alpha = 0; } completion:^(BOOL d) { [shield removeFromSuperview]; }];
}
// Lets iOS run the "save state" step, the only place where it honours ignoreSnapshotOnNextApplicationLaunch. Nothing is restored.
- (BOOL)application:(UIApplication *)app shouldSaveApplicationState:(NSCoder *)c { return YES; }
- (BOOL)application:(UIApplication *)app shouldRestoreApplicationState:(NSCoder *)c { return NO; }
- (void)application:(UIApplication *)app willEncodeRestorableStateWithCoder:(NSCoder *)c { [app ignoreSnapshotOnNextApplicationLaunch]; }
- (void)applicationWillTerminate:(UIApplication *)app { [[Stats shared] flush]; [[Player shared] saveState]; }
@end
