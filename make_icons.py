"""Modern icon set for Utopia. One description per icon (coordinates 0..1), turned into
(a) the Objective-C Glyph() function and (b) a preview PNG drawn with PIL, so what you see is what the app draws.
Ops: M x y | L x y | C x1 y1 x2 y2 x y | Z | O x y w h (oval) | R x y w h r (rounded rect)
     S w (stroke) | F (fill) | FS w (fill, then stroke for rounded corners) | X (clear-fill: cut a hole)"""
import math, sys

W = .08  # standard stroke weight (fraction of the icon size)

def tri(a, b, c): return [('M',)+a, ('L',)+b, ('L',)+c, ('Z',)]
def line(x1, y1, x2, y2): return [('M', x1, y1), ('L', x2, y2)]
def poly(pts, close=True):
    out = [('M',)+pts[0]] + [('L',)+p for p in pts[1:]]
    return out + ([('Z',)] if close else [])

def gear():
    pts = []
    for i in range(8):
        a0 = i * 45
        for r, d in ((.31, -15), (.41, -9), (.41, 9), (.31, 15)):
            a = math.radians(a0 + d); pts.append((round(.5 + r * math.cos(a), 4), round(.5 + r * math.sin(a), 4)))
    return poly(pts) + [('FS', .05), ('O', .37, .37, .26, .26), ('X',)]

HEART = [('M', .5, .84), ('C', .2, .64, .09, .5, .09, .35), ('C', .09, .21, .19, .13, .31, .13),
         ('C', .4, .13, .46, .18, .5, .26), ('C', .54, .18, .6, .13, .69, .13),
         ('C', .81, .13, .91, .21, .91, .35), ('C', .91, .5, .8, .64, .5, .84), ('Z',)]
HOUSE = [(.5, .14), (.87, .47), (.78, .47), (.78, .86), (.22, .86), (.22, .47), (.13, .47)]

ICONS = {
  0:  [('R', .14, .26, .72, .62, .14), ('S', W), *line(.26, .13, .74, .13), ('S', W),
       ('O', .36, .43, .28, .28), ('S', W), ('O', .465, .535, .07, .07), ('F',)],                      # albums
  1:  [('O', .33, .12, .34, .34), ('S', W),
       ('M', .16, .88), ('C', .16, .66, .32, .57, .5, .57), ('C', .68, .57, .84, .66, .84, .88), ('S', W)],  # artists
  2:  [('O', .2, .66, .3, .22), ('F',), *line(.48, .76, .48, .14), ('C', .6, .2, .78, .22, .78, .4), ('S', W)],  # songs
  3:  [('O', .14, .14, .56, .56), ('S', W), *line(.63, .63, .86, .86), ('S', W + .02)],                # search
  4:  [*poly([(.2, .38), (.5, .66), (.8, .38)], False), ('S', W + .01)],                              # chevron down
  5:  [*tri((.3, .18), (.84, .5), (.3, .82)), ('FS', .1)],                                            # play
  6:  [('R', .22, .16, .2, .68, .07), ('R', .58, .16, .2, .68, .07), ('F',)],                         # pause
  7:  [*tri((.1, .25), (.48, .5), (.1, .75)), *tri((.5, .25), (.88, .5), (.5, .75)), ('FS', .07)],    # next
  8:  [*tri((.9, .25), (.52, .5), (.9, .75)), *tri((.5, .25), (.12, .5), (.5, .75)), ('FS', .07)],    # previous
  9:  [*line(.1, .2, .9, .2), *line(.1, .4, .9, .4), *line(.1, .6, .5, .6), ('S', W),
       ('O', .58, .74, .22, .16), ('F',), *line(.78, .8, .78, .48), ('C', .84, .5, .92, .54, .92, .62), ('S', W)],  # playlists
  10: [('R', .1, .14, .8, .58, .2), ('S', W), *poly([(.3, .72), (.26, .9), (.48, .72)], False), ('S', W),
       *line(.3, .36, .7, .36), *line(.3, .52, .56, .52), ('S', W)],                                  # lyrics
  11: [*line(.1, .24, .9, .24), *line(.1, .46, .6, .46), *line(.1, .68, .46, .68),
       *line(.6, .7, .92, .7), *line(.76, .54, .76, .86), ('S', W)],                                  # add to playlist
  12: [('O', .12, .42, .16, .16), ('O', .42, .42, .16, .16), ('O', .72, .42, .16, .16), ('F',)],      # more
  13: [('O', .1, .1, .8, .8), ('S', W), *line(.5, .29, .5, .68),
       *poly([(.34, .53), (.5, .69), (.66, .53)], False), ('S', W)],                                 # download
  14: [('R', .14, .5, .18, .38, .06), ('R', .41, .16, .18, .72, .06), ('R', .68, .36, .18, .52, .06), ('F',)],  # stats
  15: gear(),                                                                                         # settings
  16: [*poly([(.32, .28), (.1, .5), (.32, .72)], False), *poly([(.68, .28), (.9, .5), (.68, .72)], False),
       *line(.56, .2, .44, .8), ('S', W)],                                                            # code
  17: [('O', .1, .1, .8, .8), ('S', W), ('O', .33, .1, .34, .8), ('S', W),
       *line(.12, .5, .88, .5), ('S', W)],                                                            # website
  18: [*tri((.1, .12), (.3, .24), (.1, .36)), ('FS', .05),
       *line(.42, .24, .9, .24), *line(.1, .52, .9, .52), *line(.1, .78, .9, .78), ('S', W)],          # up next
  19: [('O', .12, .14, .74, .74), ('F',), ('O', .36, .02, .64, .64), ('X',)],                         # sleep (moon)
  20: [*poly(HOUSE), ('S', W), *poly([(.42, .86), (.42, .64), (.58, .64), (.58, .86)], False), ('S', W)],  # home
  21: [('M', .1, .28), ('L', .28, .28), ('C', .5, .28, .5, .72, .72, .72), ('L', .86, .72),
       ('M', .1, .72), ('L', .28, .72), ('C', .5, .72, .5, .28, .72, .28), ('L', .86, .28), ('S', W),
       *poly([(.75, .17), (.87, .28), (.75, .39)], False), *poly([(.75, .61), (.87, .72), (.75, .83)], False), ('S', W)],  # shuffle
  22: [('M', .14, .52), ('L', .14, .42), ('C', .14, .33, .2, .28, .3, .28), ('L', .84, .28),
       ('M', .86, .48), ('L', .86, .58), ('C', .86, .67, .8, .72, .7, .72), ('L', .16, .72), ('S', W),
       *poly([(.73, .17), (.85, .28), (.73, .39)], False), *poly([(.27, .61), (.15, .72), (.27, .83)], False), ('S', W)],  # repeat
  23: [*HEART, ('S', W)],                                                                             # heart
  24: [*HEART, ('F',)],                                                                               # heart filled
  30: [*poly(HOUSE), ('FS', W), ('R', .43, .63, .14, .3, .04), ('X',)],                              # home (selected)
  31: [*line(.26, .13, .74, .13), ('S', W), ('R', .1, .22, .8, .7, .16), ('F',),
       ('O', .34, .41, .32, .32), ('X',), ('O', .455, .525, .09, .09), ('F',)],                     # albums (selected)
}
NAMES = {0: 'albums', 1: 'artists', 2: 'songs', 3: 'search', 4: 'close', 5: 'play', 6: 'pause', 7: 'next', 8: 'previous',
         9: 'playlists', 10: 'lyrics', 11: 'add', 12: 'more', 13: 'download', 14: 'stats', 15: 'settings', 16: 'code',
         17: 'website', 18: 'up next', 19: 'sleep', 20: 'home', 21: 'shuffle', 22: 'repeat', 23: 'heart', 24: 'heart fill',
         30: 'home sel', 31: 'albums sel'}

# Per-theme icon look, by theme number: line weight, sharp corners, effect (glow / pixel) and the colored tiles (grad / flat / gloss).
THEMES = [
  ('Utopia',        1.0,  False, '',      'grad'),
  ('Spotify',       1.25, False, '',      'grad'),
  ('Apple Music',   .8,   False, '',      'grad'),
  ('Amazon Music',  1.0,  False, '',      'grad'),
  ('Frutiger Aero', .9,   False, '',      'gloss'),
  ('Windows 95',    1.0,  True,  'pixel', 'flat'),
  ('Vaporwave',     .9,   False, 'glow',  'grad'),
  ('SoundCloud',    1.3,  False, '',      'grad'),
  ('Pandora',       1.0,  False, '',      'gloss'),
  ('Winamp',        1.0,  True,  'pixel', 'flat'),
  ('Windows XP',    1.1,  False, '',      'gloss'),
  ('iTunes',        .9,   False, '',      'gloss'),
  ('Zune',          .7,   False, '',      'flat'),
  ('Game Boy',      1.0,  True,  'pixel', 'flat'),
  ('Commodore 64',  1.0,  True,  'pixel', 'flat'),
  ('Hi-Fi Receiver',.85,  False, 'glow',  'grad'),
  ('Terminal',      1.0,  True,  'pixel', 'flat'),
  ('Emo',           1.1,  True,  '',      'flat'),
  ('Shoegaze',      .75,  False, 'glow',  'grad'),
  ('Sludge',        1.35, True,  '',      'flat'),
  ('Y2K Chrome',    1.0,  False, '',      'gloss'),
  ('Aurora',        .9,   False, 'glow',  'grad'),
  ('Lo-Fi Rain',    .9,   False, '',      'grad'),
  ('Cosmic',        .7,   False, 'glow',  'grad'),
  ('Cassette',      1.15, True,  '',      'flat'),
  ('Blood Moon',    .9,   False, 'glow',  'grad'),
  ('Sakura',        .8,   False, '',      'gloss'),
  ('Deep Sea',      .9,   False, 'glow',  'grad'),
]

def objc_themes():
    rows = []
    for (n, w, sh, fx, tl) in THEMES:
        rows.append('    @{@"w": @%s, @"sharp": @%s, @"fx": @"%s", @"tiles": @"%s"}, // %s' % (w, 'YES' if sh else 'NO', fx, tl, n))
    return '\n'.join(rows)

def f(v): return ('%.4f' % v).rstrip('0').rstrip('.') if v else '0'

def objc():
    out = []
    for k in sorted(ICONS):
        body = []
        for op in ICONS[k]:
            c = op[0]
            if c == 'M': body.append('[p moveToPoint:GP(%s, %s)];' % (f(op[1]), f(op[2])))
            elif c == 'L': body.append('[p addLineToPoint:GP(%s, %s)];' % (f(op[1]), f(op[2])))
            elif c == 'C': body.append('[p addCurveToPoint:GP(%s, %s) controlPoint1:GP(%s, %s) controlPoint2:GP(%s, %s)];' % tuple(map(f, (op[5], op[6], op[1], op[2], op[3], op[4]))))
            elif c == 'Z': body.append('[p closePath];')
            elif c == 'O': body.append('[p appendPath:[UIBezierPath bezierPathWithOvalInRect:GR(%s, %s, %s, %s)]];' % tuple(map(f, op[1:5])))
            elif c == 'R': body.append('[p appendPath:[UIBezierPath bezierPathWithRoundedRect:GR(%s, %s, %s, %s) cornerRadius:s * %s]];' % tuple(map(f, op[1:6])))
            elif c == 'S': body.append('st(p, %s); p = [UIBezierPath bezierPath];' % f(op[1]))
            elif c == 'F': body.append('[p fill]; p = [UIBezierPath bezierPath];')
            elif c == 'FS': body.append('[p fill]; st(p, %s); p = [UIBezierPath bezierPath];' % f(op[1]))
            elif c == 'X': body.append('cut(p); p = [UIBezierPath bezierPath];')
        lines, cur = [], ''
        for b in body:
            if len(cur) + len(b) > 150: lines.append(cur); cur = ''
            cur += ('' if not cur else ' ') + b
        lines.append(cur)
        out.append('    case %d: // %s\n      %s\n      break;' % (k, NAMES[k], '\n      '.join(lines)))
    return """// Icons drawn in code (no image files needed), in one modern line style: even stroke weight, rounded ends and corners.
// 0 albums, 1 artists, 2 songs, 3 search, 4 close (chevron), 5 play, 6 pause, 7 next, 8 previous, 9 playlists, 10 lyrics,
// 11 add to playlist, 12 more, 13 download, 14 stats, 15 settings, 16 code, 17 website, 18 up next, 19 sleep, 20 home,
// 21 shuffle, 22 repeat, 23 heart, 24 heart (filled), 30 home (filled, selected tab), 31 albums (filled, selected tab).
// Generated from a drawing script so the set stays consistent; edit the shapes together.
#define GP(x, y) CGPointMake(s * (x), s * (y))
#define GR(x, y, w, h) CGRectMake(s * (x), s * (y), s * (w), s * (h))
static BOOL gGlyphPlain; // set while drawing the colored tiles: no glow there
static UIImage *Glyph(int k, CGFloat s) {
  // The theme's icon look: line weight, sharp or round corners, a soft glow, or chunky pixels (drawn on a coarse grid, then enlarged without smoothing).
  NSString *fx = gGlyphPlain ? @"" : [Theme iconEffect]; BOOL pixel = [fx isEqualToString:@"pixel"], glow = [fx isEqualToString:@"glow"], sharp = [Theme iconSharp];
  CGFloat wk = pixel ? 1.5 : [Theme iconWeight], full = s, dot = MAX(2, round(full / 14));
  if (pixel) s = floor(full / dot); // drawn small, then every dot is snapped fully on or off and enlarged
  UIGraphicsBeginImageContextWithOptions(CGSizeMake(s, s), NO, pixel ? 1 : 0);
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
%s
  }
  UIImage *i = UIGraphicsGetImageFromCurrentImageContext();
  UIGraphicsEndImageContext();
  if (pixel) { // snap each dot on or off, then enlarge with hard edges
    size_t n = (size_t)s; uint8_t *buf = calloc(n * n * 4, 1);
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef bc = CGBitmapContextCreate(buf, n, n, 8, n * 4, cs, kCGImageAlphaPremultipliedLast);
    CGContextDrawImage(bc, CGRectMake(0, 0, n, n), i.CGImage);
    for (size_t j = 0; j < n * n; j++) { uint8_t a = buf[j * 4 + 3] >= 110 ? 255 : 0; buf[j * 4] = buf[j * 4 + 1] = buf[j * 4 + 2] = 0; buf[j * 4 + 3] = a; }
    CGImageRef snapped = CGBitmapContextCreateImage(bc);
    CGContextRelease(bc); CGColorSpaceRelease(cs); free(buf);
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(full, full), NO, 0);
    CGContextRef big = UIGraphicsGetCurrentContext();
    CGContextSetInterpolationQuality(big, kCGInterpolationNone);
    CGContextTranslateCTM(big, 0, s * dot); CGContextScaleCTM(big, 1, -1); // CGContextDrawImage draws bottom-up
    CGContextDrawImage(big, CGRectMake(0, 0, s * dot, s * dot), snapped);
    CGImageRelease(snapped);
    i = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
  }
  return [i imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}
#undef GP
#undef GR
""" % '\n'.join(out)

# ---------- preview ----------
def render(k, px, style=None):
    from PIL import Image, ImageDraw, ImageFilter
    w_k, sharp, fx = (style[1], style[2], style[3]) if style else (1.0, False, '')
    if fx == 'pixel':
        dot = max(2, round(px / 14)); g = int(px // dot)
        small = render(k, g, (None, PIXEL_W, sharp, ''))
        small = small.point(lambda v: 255 if v >= 110 else 0)
        big = small.resize((g * dot, g * dot), Image.NEAREST)
        out = Image.new('L', (px, px), 0); out.paste(big, (0, 0)); return out
    SS = 8 if fx != 'raw' else 1; S = px * SS
    img = Image.new('L', (S, S), 0); d = ImageDraw.Draw(img)
    subs, cur = [], None
    def P(x, y): return (x * S, y * S)
    def flush(): pass
    def bez(p0, p1, p2, p3, n=24):
        return [tuple((1-t)**3*a + 3*(1-t)**2*t*b + 3*(1-t)*t**2*c + t**3*e for a, b, c, e in zip(p0, p1, p2, p3)) for t in [i / n for i in range(1, n + 1)]]
    def oval(x, y, w, h, n=48):
        return [P(x + w/2 + w/2*math.cos(2*math.pi*i/n), y + h/2 + h/2*math.sin(2*math.pi*i/n)) for i in range(n)]
    def rrect(x, y, w, h, r):
        r = min(r, w/2, h/2); pts = []
        for cx, cy, a0 in ((x+w-r, y+r, -90), (x+w-r, y+h-r, 0), (x+r, y+h-r, 90), (x+r, y+r, 180)):
            for i in range(9): a = math.radians(a0 + i * 90 / 8); pts.append(P(cx + r*math.cos(a), cy + r*math.sin(a)))
        return pts
    for op in ICONS[k]:
        c = op[0]
        if c == 'M': cur = {'pts': [P(op[1], op[2])], 'closed': False}; subs.append(cur)
        elif c == 'L': cur['pts'].append(P(op[1], op[2]))
        elif c == 'C': cur['pts'] += bez(cur['pts'][-1], P(op[1], op[2]), P(op[3], op[4]), P(op[5], op[6]))
        elif c == 'Z': cur['closed'] = True
        elif c == 'O': subs.append({'pts': oval(*op[1:5]), 'closed': True})
        elif c == 'R': subs.append({'pts': rrect(*op[1:6]), 'closed': True})
        else:
            fill = 0 if c == 'X' else 255
            if c in ('F', 'FS', 'X'):
                for sp in subs:
                    if len(sp['pts']) > 2: d.polygon(sp['pts'], fill=fill)
            if c in ('S', 'FS'):
                w = op[1] * S * (w_k if fx != 'raw' else 1.1)
                w = max(1, round(w)) if fx == 'raw' else w
                for sp in subs:
                    pts = sp['pts'] + ([sp['pts'][0]] if sp['closed'] else [])
                    for a, b in zip(pts, pts[1:]): d.line([a, b], fill=255, width=max(1, int(w)))
                    if sharp:
                        for q in pts: d.rectangle([q[0]-w/2, q[1]-w/2, q[0]+w/2, q[1]+w/2], fill=255)
                    else:
                        for q in pts: d.ellipse([q[0]-w/2, q[1]-w/2, q[0]+w/2, q[1]+w/2], fill=255)
            subs, cur = [], None
    out = img.resize((px, px), Image.LANCZOS) if SS > 1 else img
    if fx == 'glow':
        halo = out.filter(ImageFilter.GaussianBlur(px * .1)).point(lambda v: int(v * .75))
        from PIL import ImageChops
        out = ImageChops.lighter(out, halo)
    return out

def tile(k, rgb, S=56, G=30, style=None, radius=1.0):
    from PIL import Image, ImageDraw
    SS = 4; big = S * SS
    bg = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    grad = Image.new('RGBA', (big, big))
    tl = style[4] if style else 'grad'
    top = tuple(min(255, int(c * 1.15 + 18)) for c in rgb); bot = tuple(int(c * .82) for c in rgb)
    if tl == 'flat': top = bot = rgb
    gd = ImageDraw.Draw(grad)
    for y in range(big):
        t = y / big; gd.line([(0, y), (big, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bot)) + (255,))
    mask = Image.new('L', (big, big), 0); ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1], radius=max(0, int(big * .2237 * min(1.3, radius))), fill=255)
    bg.paste(grad, (0, 0), mask)
    if tl == 'gloss':
        shine = Image.new('RGBA', (big, big), (255, 255, 255, 0)); sd = ImageDraw.Draw(shine)
        sd.ellipse([-big * .3, -big * .62, big * 1.3, big * .5], fill=(255, 255, 255, 80))
        m2 = Image.new('L', (big, big), 0); m2.paste(mask, (0, 0)); bg.paste(shine, (0, 0), ImageChops_multiply(shine, m2))
    bg = bg.resize((S, S), Image.LANCZOS)
    g = render(k, G, (style[0], style[1], style[2], '' if style[3] == 'glow' else style[3], style[4]) if style else None); white = Image.new('RGBA', (G, G), (255, 255, 255, 255))
    bg.paste(white, ((S - G) // 2, (S - G) // 2), g)
    return bg

def ImageChops_multiply(shine, mask):
    from PIL import ImageChops
    return ImageChops.multiply(shine.split()[3], mask)

PIXEL_W = 1.5
RADIUS = [1, .5, 1.2, .8, 1.8, 0, 1.3, .6, 1.1, .2, .7, 1.5, 0, 0, 0, .4, 0, .3, 1.6, .2, 2, 1.2, 1.2, 1, .5, .8, 1.6, 1.4]
ACCENTS = [(250,69,107),(31,186,84),(250,36,61),(37,209,218),(148,237,77),(255,255,115),(255,112,207),(255,84,0),(77,133,255),(77,242,51),
           (92,209,77),(89,184,255),(247,13,148),(184,219,46),(161,161,255),(255,184,71),(51,255,89),(235,15,56),(255,158,199),(199,158,51),
           (140,217,255),(77,255,179),(255,184,115),(191,128,255),(255,140,38),(255,51,31),(255,153,199),(51,230,217)]
BGS = [(13,13,18),(18,18,18),(0,0,0),(11,20,30),(10,92,148),(0,128,128),(26,8,51),(23,23,26),(10,18,43),(38,38,46),(33,69,163),(69,71,77),
       (0,0,0),(48,97,48),(64,48,140),(41,26,18),(3,8,3),(10,5,8),(31,26,46),(26,23,15),(43,51,66),(5,10,23),(28,33,43),(5,3,15),(43,28,18),
       (13,3,3),(51,18,41),(3,31,51)]

def themes_preview(path):
    from PIL import Image, ImageDraw
    show = [5, 2, 3, 11, 21, 15, 10, 20]  # play, pause, prev? (indices of ICONS keys below)
    keys = [5, 7, 21, 22, 23, 13, 15, 20, 3]
    rowh = 64; sheet = Image.new('RGB', (130 + len(keys) * 40 + 3 * 46, len(THEMES) * rowh), (0, 0, 0)); d = ImageDraw.Draw(sheet)
    for r, st in enumerate(THEMES):
        y = r * rowh; d.rectangle([0, y, sheet.width, y + rowh - 1], fill=BGS[r])
        d.text((6, y + 26), st[0], fill=(230, 230, 230))
        for n, k in enumerate(keys):
            g = render(k, 28, st); col = ACCENTS[r] if k in (23,) else (255, 255, 255)
            sheet.paste(col, (130 + n * 40, y + 18, 158 + n * 40, y + 46), g)
        for n, (k, rgb) in enumerate([(14, (46, 163, 97)), (24, (242, 64, 89)), (15, (107, 107, 107))]):
            t = tile(k, rgb, S=40, G=22, style=st, radius=RADIUS[r]); sheet.paste(t, (130 + len(keys) * 40 + n * 46, y + 12), t)
    sheet.save(path)

def preview(path):
    from PIL import Image, ImageDraw
    keys = sorted(ICONS); cols = 7; cell = 110
    rows = (len(keys) + cols - 1) // cols
    sheet = Image.new('RGB', (cols * cell, rows * cell + 120), (24, 24, 28)); d = ImageDraw.Draw(sheet)
    for n, k in enumerate(keys):
        x, y = (n % cols) * cell, (n // cols) * cell
        g = render(k, 56); sheet.paste((255, 255, 255), (x + 27, y + 14, x + 83, y + 70), g)
        g2 = render(k, 24); sheet.paste((255, 70, 120), (x + 43, y + 74, x + 67, y + 98), g2)
        d.text((x + 4, y + 98), '%d %s' % (k, NAMES[k]), fill=(150, 150, 160))
    tiles = [(13, (51, 115, 217)), (14, (46, 163, 97)), (15, (107, 107, 107)), (24, (242, 64, 89)), (21, (255, 45, 120)), (19, (140, 89, 230))]
    for n, (k, rgb) in enumerate(tiles):
        t = tile(k, rgb); sheet.paste(t, (20 + n * 80, rows * cell + 30), t)
    sheet.save(path)

if __name__ == '__main__':
    if sys.argv[1] == 'preview': preview(sys.argv[2])
    elif sys.argv[1] == 'themes': themes_preview(sys.argv[2])
    elif sys.argv[1] == 'table': sys.stdout.write(objc_themes())
    else: sys.stdout.write(objc())
