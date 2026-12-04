"""Draws the promo images for the GitHub page: an animated phone screen for nine themes, a showcase strip and a social card.

    python scripts/make_promo.py        (needs Pillow and numpy; uses fonts from C:/Windows/Fonts)

The screens are illustrations of each theme's look and motion, drawn here in Python. They are not screenshots.
Output goes to docs/img/.
"""
import math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "docs", "img")
FONTS = "C:/Windows/Fonts"
W, H = 360, 640          # drawn at 2x, saved at half size
FRAMES, MS = 24, 70      # one seamless loop
TAU = math.pi * 2


def font(name, size):
    try:
        return ImageFont.truetype(os.path.join(FONTS, name), size)
    except OSError:
        return ImageFont.truetype(os.path.join(FONTS, "segoeui.ttf"), size)


def rgba(c, a=1.0):
    return (int(c[0]), int(c[1]), int(c[2]), int(max(0, min(1, a)) * 255))


# ---------- drawing helpers ----------
_YY, _XX = np.mgrid[0:256, 0:256]
_D = np.sqrt((_XX - 127.5) ** 2 + (_YY - 127.5) ** 2) / 127.5
GLOW = np.clip(1 - _D, 0, 1) ** 1.6


def over(base, sprite, x, y):
    """alpha-composite sprite onto base with its top-left at (x, y), clipping at the edges."""
    x, y = int(round(x)), int(round(y))
    sw, sh = sprite.size
    l, t = max(0, -x), max(0, -y)
    r, b = min(sw, base.width - x), min(sh, base.height - y)
    if r <= l or b <= t:
        return
    base.alpha_composite(sprite.crop((l, t, r, b)), (x + l, y + t))


def glow(base, cx, cy, r, col, a, sx=1.0):
    if r < 2 or a <= 0:
        return
    m = Image.fromarray((GLOW * 255 * a).astype(np.uint8)).resize((max(2, int(r * 2 * sx)), max(2, int(r * 2))), Image.BILINEAR)
    s = Image.new("RGBA", m.size, rgba(col)); s.putalpha(m)
    over(base, s, cx - r * sx, cy - r)


def vgrad(w, h, stops):
    """vertical gradient; stops = [(pos 0..1, (r,g,b)), ...]"""
    ys = np.linspace(0, 1, h)[:, None]
    out = np.zeros((h, 1, 3))
    for i in range(3):
        out[:, 0, i] = np.interp(ys[:, 0], [p for p, _ in stops], [c[i] for _, c in stops])
    return Image.fromarray(np.repeat(out, w, axis=1).astype(np.uint8), "RGB").convert("RGBA")


def layer():
    return Image.new("RGBA", (W, H), (0, 0, 0, 0))


def stars(rng, n, area_h):
    return [(rng.random() * W, rng.random() * area_h, 0.6 + rng.random() * rng.random() * 2.2, rng.random()) for _ in range(n)]


def draw_stars(img, st, t, twinkle=True):
    lay = layer(); d = ImageDraw.Draw(lay)
    for x, y, r, ph in st:
        a = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(TAU * (t * 2 + ph))) if twinkle else 0.7
        d.ellipse((x - r, y - r, x + r, y + r), fill=(255, 255, 255, int(255 * a)))
    img.alpha_composite(lay)


# ---------- the nine themes ----------
SONGS = [("Glass Rivers", "Northern Hours"), ("Midnight Static", "Lumen"), ("Paper Satellites", "The Quiet Fleet"),
         ("Neon Tide", "Halcyon Drive"), ("Slow Orbit", "Mira Vale"), ("Somewhere Warm", "Velvet Arcade")]

THEMES = [
    dict(slug="utopia", name="Utopia", bg=(13, 13, 18), acc=(250, 69, 107), dim=(255, 255, 255, .55), font="segoeuib.ttf", body="segoeui.ttf", rad=1, cell=.0),
    dict(slug="vaporwave", name="Vaporwave", bg=(26, 8, 51), acc=(255, 112, 207), dim=(204, 179, 255, .7), font="bahnschrift.ttf", body="bahnschrift.ttf", rad=1.3, cell=.3),
    dict(slug="lofi-rain", name="Lo-Fi Rain", bg=(28, 33, 43), acc=(255, 184, 115), dim=(217, 224, 242, .65), font="Inkfree.ttf", body="Inkfree.ttf", rad=1.2, cell=.25),
    dict(slug="cosmic", name="Cosmic", bg=(5, 3, 15), acc=(191, 128, 255), dim=(209, 199, 255, .65), font="segoeuil.ttf", body="segoeuil.ttf", rad=1, cell=.25),
    dict(slug="sakura", name="Sakura", bg=(51, 18, 41), acc=(255, 153, 199), dim=(255, 217, 235, .7), font="segoeuib.ttf", body="segoeui.ttf", rad=1.6, cell=.18),
    dict(slug="terminal", name="Terminal", bg=(3, 8, 3), acc=(51, 255, 89), dim=(115, 217, 128, .75), font="consolab.ttf", body="consola.ttf", rad=0, cell=.55),
    dict(slug="aurora", name="Aurora", bg=(5, 10, 23), acc=(77, 255, 179), dim=(191, 230, 255, .65), font="seguisb.ttf", body="segoeui.ttf", rad=1.2, cell=.25),
    dict(slug="deep-sea", name="Deep Sea", bg=(3, 31, 51), acc=(51, 230, 217), dim=(191, 242, 255, .65), font="bahnschrift.ttf", body="bahnschrift.ttf", rad=1.4, cell=.22),
    dict(slug="frutiger-aero", name="Frutiger Aero", bg=(10, 92, 148), acc=(148, 237, 77), dim=(209, 237, 255, .8), font="segoeuib.ttf", body="segoeui.ttf", rad=1.8, cell=.1),
]


def make_bg(th):
    """returns f(t) -> RGBA background for one theme; random layouts are fixed per theme so the loop is seamless."""
    s = th["slug"]; rng = random.Random(s)
    base = Image.new("RGBA", (W, H), rgba(th["bg"]))

    if s == "utopia":
        motes = [(rng.random() * W, rng.random() * H, 1 + rng.random() * 2, rng.random()) for _ in range(40)]
        def f(t):
            im = base.copy()
            glow(im, 0 + 30 * math.sin(TAU * t), 0 + 20 * math.cos(TAU * t), W * 1.25, (250, 69, 107), .34 + .08 * math.sin(TAU * t))
            glow(im, W - 25 * math.sin(TAU * t), H * .12 + 25 * math.sin(TAU * t + 1), W * 1.05, (124, 77, 255), .3)
            lay = layer(); d = ImageDraw.Draw(lay)
            for x, y, r, ph in motes:
                yy = (y - t * H * .5) % H
                d.ellipse((x - r, yy - r, x + r, yy + r), fill=(255, 255, 255, int(70 + 60 * math.sin(TAU * (t + ph)))))
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "vaporwave":
        hz = H * .58
        sky = vgrad(W, int(hz), [(0, (18, 5, 43)), (.7, (77, 15, 107)), (1, (209, 46, 148))])
        ground = vgrad(W, H - int(hz), [(0, (51, 8, 77)), (1, (13, 3, 31))])
        st = stars(rng, 40, hz * .65)
        def f(t):
            im = base.copy(); im.paste(sky, (0, 0)); im.paste(ground, (0, int(hz)))
            draw_stars(im, st, t)
            sr, sc = W * .30, (W / 2, hz - W * .02)
            glow(im, sc[0], sc[1], sr * 1.9, (255, 90, 170), .35 + .1 * math.sin(TAU * t))
            sun = vgrad(int(sr * 2), int(sr * 2), [(0, (255, 224, 97)), (1, (255, 77, 158))])
            m = Image.new("L", sun.size, 0); md = ImageDraw.Draw(m); md.ellipse((0, 0, sr * 2, sr * 2), fill=255)
            md.rectangle((0, hz - (sc[1] - sr), sr * 2, sr * 2), fill=0)
            for i in range(6):
                yy = sr + sr * (.08 + i * .16) + ((t * sr * .16) % (sr * .16))
                md.rectangle((0, yy, sr * 2, yy + 1.5 + i * 1.6), fill=0)
            sun.putalpha(m); over(im, sun, sc[0] - sr, sc[1] - sr)
            g = layer(); d = ImageDraw.Draw(g); col = (0, 217, 255, 190)
            for j in range(12):
                k = ((j + t) / 12) ** 2; y = hz + (H - hz) * k
                d.line((0, y, W, y), fill=col, width=2)
            for i in range(-9, 10):
                d.line((W / 2, hz, W / 2 + i * W * .24, H), fill=col, width=2)
            im.alpha_composite(g.filter(ImageFilter.GaussianBlur(2.5))); im.alpha_composite(g)
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "lofi-rain":
        streaks = [(rng.random() * (W + 80) - 20, rng.random() * H, 14 + rng.random() * 30, rng.choice([1, 2])) for _ in range(150)]
        drops = [(rng.random() * W, rng.random() * H, 2 + rng.random() * 6) for _ in range(30)]
        def f(t):
            im = base.copy()
            glow(im, W * .92, H * .95, W * .95, (255, 166, 89), .32 + .05 * math.sin(TAU * t * 3) + .03 * math.sin(TAU * t * 7))
            lay = layer(); d = ImageDraw.Draw(lay)
            for x, y, ln, k in streaks:
                yy = (y + t * H * k) % (H + 60) - 30; xx = x - (yy - y) * .18
                d.line((xx, yy, xx - ln * .18, yy + ln), fill=(204, 224, 255, 70), width=1)
            for x, y, r in drops:
                yy = (y + t * H * .15) % H
                d.ellipse((x - r, yy - r, x + r, yy + r), fill=(255, 255, 255, 14), outline=(255, 255, 255, 40))
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "cosmic":
        st = stars(rng, 140, H)
        def f(t):
            im = base.copy()
            glow(im, W * .15, H * .22, W * .95, (140, 51, 230), .34 + .08 * math.sin(TAU * t))
            glow(im, W * .9, H * .62, W * .85, (26, 102, 230), .30 + .08 * math.cos(TAU * t))
            glow(im, W * .45, H * .95, W * .6, (140, 51, 230), .2)
            draw_stars(im, st, t)
            if t < .35:   # a shooting star
                k = t / .35; a = math.sin(math.pi * k)
                x0, y0, x1, y1 = W * .95, H * .06, W * .25, H * .36
                hx, hy = x0 + (x1 - x0) * k, y0 + (y1 - y0) * k
                lay = layer(); d = ImageDraw.Draw(lay)
                for i in range(12):
                    q = i / 12
                    d.line((hx - (x1 - x0) * .14 * q, hy - (y1 - y0) * .14 * q, hx - (x1 - x0) * .14 * (q + .09), hy - (y1 - y0) * .14 * (q + .09)),
                           fill=(255, 255, 255, int(255 * a * (1 - q))), width=2)
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "sakura":
        petals = [(rng.random() * W, rng.random() * H, 7 + rng.random() * 9, rng.random() * TAU, rng.choice([-1, 1]), rng.random(), .4 + rng.random() * .6) for _ in range(34)]
        def petal(sz, rot, a):
            p = Image.new("RGBA", (int(sz * 2.4), int(sz * 2.4)), (0, 0, 0, 0)); d = ImageDraw.Draw(p)
            c = sz * 1.2; d.ellipse((c - sz, c - sz * .55, c + sz, c + sz * .55), fill=(255, 184, 217, int(255 * a)))
            return p.rotate(math.degrees(rot), resample=Image.BICUBIC)
        def f(t):
            im = base.copy()
            glow(im, W * .15, H * .06, W * 1.05, (255, 179, 217), .25 + .05 * math.sin(TAU * t))
            for x, y, sz, rot, spin, ph, a in petals:
                yy = (y + t * H) % (H + 40) - 20; xx = x + 14 * math.sin(TAU * (t + ph))
                p = petal(sz, rot + spin * TAU * t, a); over(im, p, xx - p.width / 2, yy - p.height / 2)
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "terminal":
        f11 = font("consola.ttf", 20); chars = "0123456789ABCDEF<>/{}[]=+*#$%&"
        cols = []
        for x in range(4, W, 22):
            ln = 5 + rng.randint(0, 16)
            cols.append((x, rng.random() * (H + ln * 24), ln, [rng.choice(chars) for _ in range(ln)], rng.choice([1, 1, 2])))
        def f(t):
            im = base.copy(); lay = layer(); d = ImageDraw.Draw(lay)
            for x, y0, ln, glyphs, k in cols:
                span = H + ln * 24; top = (y0 + t * span * k) % span - ln * 24
                for j, g in enumerate(glyphs):
                    y = top + j * 24
                    if -24 < y < H:
                        a = (j + 1) / ln
                        d.text((x, y), g, font=f11, fill=(210, 255, 220, 240) if j == ln - 1 else (51, 255, 89, int(150 * a)))
            for y in range(0, H, 6):
                d.rectangle((0, y, W, y + 1), fill=(0, 0, 0, 70))
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "aurora":
        st = stars(rng, 90, H * .8)
        def f(t):
            im = base.copy(); draw_stars(im, st, t)
            for b, col in enumerate([(51, 255, 153), (153, 77, 255), (51, 255, 153)]):
                curt = layer(); d = ImageDraw.Draw(curt)
                y0, amp, ph = H * (.10 + b * .10), H * (.035 + .015 * b), b * 1.9 + TAU * t * (1 if b % 2 else -1)
                band = H * (.18 - b * .035) * (1 + .1 * math.sin(TAU * t + b))
                for x in range(0, W, 3):
                    y = y0 + amp * math.sin(x / W * 5 + ph) + amp * .4 * math.sin(x / W * 13 + ph * 2)
                    for k in range(int(band)):
                        a = (k / band) ** .4 * (1 - k / band) * 1.6
                        d.point((x, y + k), fill=col + (int(110 * a * (.7 + .3 * math.sin(TAU * t + b))),))
                curt = curt.filter(ImageFilter.GaussianBlur(3)); im.alpha_composite(curt)
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "deep-sea":
        water = vgrad(W, H, [(0, (10, 82, 107)), (.5, (3, 31, 51)), (1, (0, 10, 20))])
        rays = [(rng.random() * W * 1.2 - W * .1, 16 + rng.random() * 50, W * (.1 + rng.random() * .3), rng.random()) for _ in range(7)]
        bubbles = [(rng.random() * W, rng.random() * H, 3 + rng.random() * 7, rng.random(), rng.choice([1, 2])) for _ in range(28)]
        def f(t):
            im = water.copy(); g = layer(); d = ImageDraw.Draw(g)
            for x, w0, spread, ph in rays:
                sw = 30 * math.sin(TAU * (t + ph)); a = int(30 + 20 * math.sin(TAU * (t + ph)))
                d.polygon([(x - w0 / 2, 0), (x + w0 / 2, 0), (x + w0 / 2 + spread + sw, H * .85), (x - w0 / 2 + spread * .6 + sw, H * .85)], fill=(153, 255, 255, a))
            fade = Image.fromarray((np.clip(1 - np.linspace(0, 1.15, H), 0, 1)[:, None].repeat(W, 1) * 255).astype(np.uint8))
            g.putalpha(Image.fromarray((np.array(g.getchannel("A"), dtype=float) * np.array(fade) / 255).astype(np.uint8)))
            im.alpha_composite(g.filter(ImageFilter.GaussianBlur(6)))
            lay = layer(); d = ImageDraw.Draw(lay)
            for x, y, r, ph, k in bubbles:
                yy = (y - t * H * k) % (H + 20); xx = x + 6 * math.sin(TAU * (t * k + ph))
                d.ellipse((xx - r, yy - r, xx + r, yy + r), fill=(255, 255, 255, 18), outline=(255, 255, 255, 90), width=1)
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f

    if s == "frutiger-aero":
        sky = vgrad(W, H, [(0, (5, 77, 138)), (.55, (15, 117, 189)), (1, (8, 71, 122))])
        bubbles = [(rng.random() * W, rng.random() * H, 10 + rng.random() * 40, rng.random()) for _ in range(16)]
        def f(t):
            im = sky.copy()
            glow(im, W * .85, H * .05, W * .9, (255, 255, 255), .42 + .08 * math.sin(TAU * t))
            lay = layer(); d = ImageDraw.Draw(lay)
            for x, y, r, ph in bubbles:
                yy = (y - t * H * .5) % (H + 2 * r) - r; xx = x + 8 * math.sin(TAU * (t + ph))
                d.ellipse((xx - r, yy - r, xx + r, yy + r), fill=(255, 255, 255, 22), outline=(255, 255, 255, 60), width=2)
                d.ellipse((xx - r * .5, yy - r * .55, xx - r * .05, yy - r * .25), fill=(255, 255, 255, 70))
            hill = layer(); hd = ImageDraw.Draw(hill)
            hd.ellipse((-W * .4, H * .90, W * 1.4, H * 1.25), fill=(77, 184, 64, 220))
            im.alpha_composite(hill)
            if "lay" in locals(): im.alpha_composite(lay)
            return im
        return f
    raise ValueError(s)


def rr(d, box, r, **kw):
    if r <= 0:
        d.rectangle(box, **kw)
    else:
        d.rounded_rectangle(box, radius=r, **kw)


def make_ui(th):
    """the app's interface on top: status bar, title, song rows, mini player, tab bar."""
    ui = layer(); d = ImageDraw.Draw(ui)
    acc, dim, R = th["acc"], th["dim"], th["rad"]
    fb, fr = th["font"], th["body"]
    small, title = font(fr, 22), font(fb, 52 if th["slug"] != "terminal" else 44)
    row_t, row_s = font(fb if th["slug"] != "lofi-rain" else fr, 26), font(fr, 21)
    d.text((W / 2, 14), "9:41", font=font("segoeuib.ttf", 22), fill=(255, 255, 255, 235), anchor="mt")
    d.rounded_rectangle((W - 52, 18, W - 24, 32), radius=4, outline=(255, 255, 255, 200), width=2)
    d.rectangle((W - 49, 21, W - 32, 29), fill=(255, 255, 255, 220))
    d.text((28, 62), "Songs", font=title, fill=(255, 255, 255, 255))
    d.text((W - 28, 82), th["name"], font=small, fill=rgba(acc), anchor="rm")
    y = 150
    for i, (song, artist) in enumerate(SONGS[:5]):
        if th["cell"]:
            d.rectangle((0, y, W, y + 92), fill=(0, 0, 0, int(255 * th["cell"])))
        cover = vgrad(64, 64, [(0, tuple(min(255, int(c * (1.1 - i * .08))) for c in acc)), (1, (40 + i * 20, 30, 90 + i * 25))])
        m = Image.new("L", (64, 64), 0); rr(ImageDraw.Draw(m), (0, 0, 63, 63), int(10 * min(R, 1.5)), fill=255)
        cover.putalpha(m); ui.alpha_composite(cover, (28, y + 14))
        d.text((108, y + 18), song, font=row_t, fill=rgba(acc) if i == 1 else (255, 255, 255, 245))
        d.text((108, y + 52), artist, font=row_s, fill=rgba(dim[:3], dim[3]))
        d.line((108, y + 92, W, y + 92), fill=(255, 255, 255, 25), width=1)
        y += 93
    # mini player
    my = H - 196
    rr(d, (14, my, W - 14, my + 88), int(26 * R), fill=(16, 14, 22, 238), outline=rgba(acc, .45), width=2)
    cov = vgrad(60, 60, [(0, acc), (1, (60, 30, 110))]); m = Image.new("L", (60, 60), 0)
    rr(ImageDraw.Draw(m), (0, 0, 59, 59), int(10 * min(R, 1.5)), fill=255); cov.putalpha(m); ui.alpha_composite(cov, (28, my + 14))
    d.text((102, my + 18), SONGS[1][0], font=font(fb, 25), fill=(255, 255, 255, 255))
    d.text((102, my + 50), SONGS[1][1], font=font(fr, 20), fill=rgba(dim[:3], dim[3]))
    px = W - 62; d.polygon([(px, my + 28), (px, my + 60), (px + 26, my + 44)], fill=(255, 255, 255, 255))
    d.rectangle((30, my + 82, W - 30, my + 84), fill=(255, 255, 255, 35)); d.rectangle((30, my + 82, 30 + (W - 60) * .38, my + 84), fill=rgba(acc))
    # tab bar
    d.rectangle((0, H - 96, W, H), fill=(8, 8, 12, 235))
    for k, label in enumerate(["Home", "Library", "Search", "Playlists"]):
        cx = W * (k + .5) / 4; col = rgba(acc) if k == 1 else (255, 255, 255, 130)
        if k == 0: d.polygon([(cx - 14, H - 62), (cx, H - 76), (cx + 14, H - 62), (cx + 14, H - 48), (cx - 14, H - 48)], outline=col, width=3)
        if k == 1:
            for q in range(4): rr(d, (cx - 15 + (q % 2) * 17, H - 77 + (q // 2) * 15, cx - 3 + (q % 2) * 17, H - 65 + (q // 2) * 15), 3, fill=col)
        if k == 2: d.ellipse((cx - 13, H - 77, cx + 7, H - 57), outline=col, width=3); d.line((cx + 5, H - 59, cx + 14, H - 50), fill=col, width=4)
        if k == 3:
            for q in range(3): d.line((cx - 14, H - 72 + q * 9, cx + 14, H - 72 + q * 9), fill=col, width=3)
        d.text((cx, H - 34), label, font=font("segoeui.ttf", 17), fill=col, anchor="mt")
    return ui


def screen_mask(w, h, r):
    m = Image.new("L", (w, h), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, w - 1, h - 1), radius=r, fill=255); return m


def render(th):
    bg, ui = make_bg(th), make_ui(th)
    frames = []
    for i in range(FRAMES):
        im = bg(i / FRAMES); im.alpha_composite(ui)
        frames.append(im.resize((W // 2, H // 2), Image.LANCZOS))
    return frames


def save_gif(frames, path, transparent_corners=False):
    """one shared palette for every frame, so colors don't flicker between frames."""
    rgb = [f.convert("RGB") for f in frames]
    strip = Image.new("RGB", (rgb[0].width, rgb[0].height * 4))
    for k in range(4): strip.paste(rgb[k * len(rgb) // 4], (0, rgb[0].height * k))
    pal = strip.quantize(colors=255, method=Image.Quantize.MEDIANCUT)
    q = [f.quantize(palette=pal, dither=Image.Dither.FLOYDSTEINBERG) for f in rgb]
    q[0].save(path, save_all=True, append_images=q[1:], duration=MS, loop=0, optimize=True, disposal=1)


def main():
    os.makedirs(OUT, exist_ok=True)
    all_frames = {}
    for th in THEMES:
        fr = render(th); all_frames[th["slug"]] = fr
        p = os.path.join(OUT, f"theme-{th['slug']}.gif"); save_gif(fr, p)
        print(f"{p}  {os.path.getsize(p) // 1024} KB")

    # Showcase strip for the README: five phones, animated.
    pick = ["vaporwave", "cosmic", "utopia", "sakura", "lofi-rain"]
    pw, ph, gap, pad = W // 2, H // 2, 26, 30
    bezel = 9
    SW, SH = pad * 2 + len(pick) * (pw + bezel * 2) + (len(pick) - 1) * gap, ph + bezel * 2 + pad * 2
    back = vgrad(SW, SH, [(0, (18, 14, 28)), (1, (8, 7, 12))])
    glow(back, SW * .2, 0, SW * .4, (250, 69, 107), .25); glow(back, SW * .85, SH, SW * .35, (124, 77, 255), .25)
    mask = screen_mask(pw, ph, 22)
    strip_frames = []
    for i in range(FRAMES):
        im = back.copy(); d = ImageDraw.Draw(im)
        for k, slug in enumerate(pick):
            x = pad + k * (pw + bezel * 2 + gap); y = pad
            d.rounded_rectangle((x, y, x + pw + bezel * 2, y + ph + bezel * 2), radius=30, fill=(28, 28, 34), outline=(70, 70, 82), width=2)
            scr = all_frames[slug][i].copy(); scr.putalpha(mask); im.alpha_composite(scr, (x + bezel, y + bezel))
        strip_frames.append(im)
    p = os.path.join(OUT, "showcase.gif"); save_gif(strip_frames, p); print(f"{p}  {os.path.getsize(p) // 1024} KB")

    # Social card (shown when the link is shared): 1200 x 630.
    CW, CH = 1200, 630
    card = vgrad(CW, CH, [(0, (20, 14, 30)), (1, (8, 7, 12))])
    glow(card, 0, 0, 700, (250, 69, 107), .4); glow(card, CW, CH * .2, 600, (124, 77, 255), .3)
    icon = Image.open(os.path.join(ROOT, "docs", "CydiaIcon.png")).convert("RGBA").resize((120, 120), Image.LANCZOS)
    icon.putalpha(Image.fromarray(np.minimum(np.array(icon.getchannel("A")), np.array(screen_mask(120, 120, 27)))))
    card.alpha_composite(icon, (70, 80))
    d = ImageDraw.Draw(card)
    d.text((70, 225), "Utopia", font=font("segoeuib.ttf", 92), fill=(255, 255, 255))
    d.text((72, 340), "A music player for Jellyfin\nand your iPod's own library,\nwith 28 animated themes.", font=font("segoeui.ttf", 34), fill=(205, 198, 222), spacing=10)
    d.text((72, 500), "Jailbroken iOS 12+   ·   Open source", font=font("seguisb.ttf", 28), fill=(250, 69, 107))
    big = (W * 62 // 100, H * 62 // 100); m2 = screen_mask(*big, 26)
    for k, (slug, fi) in enumerate([("cosmic", 6), ("utopia", 3), ("vaporwave", 10)]):
        x, y = 690 + k * 160, 60 + (0 if k == 1 else 40)
        d.rounded_rectangle((x - 9, y - 9, x + big[0] + 9, y + big[1] + 9), radius=34, fill=(28, 28, 34), outline=(70, 70, 82), width=2)
        scr = all_frames[slug][fi].resize(big, Image.LANCZOS); scr.putalpha(m2); card.alpha_composite(scr, (x, y))
    p = os.path.join(OUT, "social.png"); card.convert("RGB").save(p, optimize=True); print(f"{p}  {os.path.getsize(p) // 1024} KB")


if __name__ == "__main__":
    main()
