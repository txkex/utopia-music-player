"""Draws docs/img/social.png (three iPod touches with theme recordings), the card shown when the install page is shared (1200 x 630).
Uses frames from the theme recordings in docs/img and the app icon.   python scripts/make_social.py"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IMG = os.path.join(ROOT, "docs", "img")
F = "C:/Windows/Fonts"
CW, CH, S = 1200, 630, 2            # drawn at 2x, saved at 1x


def font(n, s): return ImageFont.truetype(os.path.join(F, n), s * S)


def glow(im, cx, cy, r, col, a):
    yy, xx = np.mgrid[0:im.height, 0:im.width]
    d = np.clip(1 - np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / r, 0, 1) ** 1.8 * a
    layer = Image.new("RGBA", im.size, col + (0,)); layer.putalpha(Image.fromarray((d * 255).astype(np.uint8)))
    im.alpha_composite(layer)


def rmask(w, h, r):
    m = Image.new("L", (w * 4, h * 4), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, w * 4 - 1, h * 4 - 1), r * 4, fill=255)
    return m.resize((w, h), Image.LANCZOS)


def frame(slug, i):
    g = Image.open(os.path.join(IMG, f"theme-{slug}.gif")); g.seek(i % g.n_frames); return g.convert("RGBA")


def phone(slug, fi, w):
    """an iPod touch (front): black glass with the forehead and chin, home button, camera and speaker, and a silver edge"""
    scr = frame(slug, fi); h = round(w * scr.height / scr.width)
    scr = scr.resize((w, h), Image.LANCZOS)
    side, top, bot = round(w * .07), round(w * .26), round(w * .26)
    PW, PH = w + side * 2, h + top + bot; r = round(PW * .17)
    p = Image.new("RGBA", (PW, PH), (0, 0, 0, 0)); d = ImageDraw.Draw(p)
    d.rounded_rectangle((0, 0, PW - 1, PH - 1), r, fill=(196, 198, 206))                       # aluminium edge
    e = 3 * S; d.rounded_rectangle((e, e, PW - 1 - e, PH - 1 - e), r - e, fill=(14, 14, 18))     # glass
    p.alpha_composite(scr, (side, top))
    cx = PW // 2
    sw = round(w * .2); d.rounded_rectangle((cx - sw // 2, top // 2 - 3 * S, cx + sw // 2, top // 2 + 3 * S), 3 * S, fill=(42, 42, 50))   # speaker
    cr = round(4.5 * S); d.ellipse((cx - sw // 2 - 22 * S - cr, top // 2 - cr, cx - sw // 2 - 22 * S + cr, top // 2 + cr), fill=(30, 32, 44))  # camera
    hb = round(bot * .30); hy = top + h + bot // 2
    d.ellipse((cx - hb, hy - hb, cx + hb, hy + hb), fill=(20, 20, 24), outline=(70, 70, 80), width=2 * S)   # home button
    q = round(hb * .42); d.rounded_rectangle((cx - q, hy - q, cx + q, hy + q), round(q * .35), outline=(95, 95, 105), width=max(2, S + 1))
    return p


def place(card, p, cx, cy, angle):
    p = p.rotate(angle, resample=Image.BICUBIC, expand=True)
    sh = Image.new("RGBA", p.size, (0, 0, 0, 0)); sh.putalpha(p.getchannel("A").point(lambda v: v * 0.55))
    sh = sh.filter(ImageFilter.GaussianBlur(22 * S))
    card.alpha_composite(sh, (int(cx - p.width / 2), int(cy - p.height / 2 + 24 * S)))
    card.alpha_composite(p, (int(cx - p.width / 2), int(cy - p.height / 2)))


W, H = CW * S, CH * S
card = Image.new("RGBA", (W, H), (12, 10, 20, 255))
glow(card, 0, 0, 900 * S, (250, 69, 107), .35)
glow(card, W, H, 900 * S, (124, 77, 255), .35)

# three phones fanned on the right
place(card, phone("vaporwave", 10, 205 * S), 770 * S, 330 * S, 9)
place(card, phone("game-boy", 20, 205 * S), 1070 * S, 330 * S, -9)
place(card, phone("utopia", 5, 222 * S), 920 * S, 315 * S, 0)

d = ImageDraw.Draw(card)
icon = Image.open(os.path.join(ROOT, "docs", "CydiaIcon.png")).convert("RGBA").resize((104 * S, 104 * S), Image.LANCZOS)
icon.putalpha(Image.fromarray(np.minimum(np.array(icon.getchannel("A")), np.array(rmask(104 * S, 104 * S, 24 * S)))))
x0 = 72 * S
card.alpha_composite(icon, (x0, 92 * S))
d.text((x0 - 4 * S, 210 * S), "Utopia", font=font("segoeuib.ttf", 96), fill=(255, 255, 255))
d.text((x0, 340 * S), "A music player for\nyour iPod touch.", font=font("segoeui.ttf", 40), fill=(222, 215, 238), spacing=6 * S)
# pills
x, y = x0, 476 * S
for t in ["Jellyfin", "Lyrics", "34 themes"]:
    f = font("seguisb.ttf", 24); tw = d.textlength(t, font=f)
    d.rounded_rectangle((x, y, x + tw + 36 * S, y + 46 * S), 23 * S, fill=(250, 69, 107, 40), outline=(250, 69, 107), width=2 * S)
    d.text((x + 18 * S, y + 7 * S), t, font=f, fill=(255, 196, 210)); x += tw + 50 * S
d.text((x0, 552 * S), "Free & open source  \u00b7  jailbroken iOS 12+", font=font("segoeui.ttf", 22), fill=(150, 144, 170))

out = card.resize((CW, CH), Image.LANCZOS).convert("RGB")
p = os.path.join(IMG, "social.png"); out.save(p, optimize=True); print(p, os.path.getsize(p) // 1024, "KB")
