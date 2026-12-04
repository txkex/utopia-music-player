"""Draws docs/img/social.png, the card shown when the install page is shared (1200 x 630).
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
    scr = frame(slug, fi); h = round(w * scr.height / scr.width)
    scr = scr.resize((w, h), Image.LANCZOS); b = 10 * S
    p = Image.new("RGBA", (w + b * 2, h + b * 2), (0, 0, 0, 0)); d = ImageDraw.Draw(p)
    d.rounded_rectangle((0, 0, p.width - 1, p.height - 1), 40 * S, fill=(22, 21, 28), outline=(78, 76, 92), width=2 * S)
    scr.putalpha(rmask(w, h, 30 * S)); p.alpha_composite(scr, (b, b))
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
place(card, phone("vaporwave", 10, 230 * S), 770 * S, 340 * S, 9)
place(card, phone("game-boy", 20, 230 * S), 1070 * S, 340 * S, -9)
place(card, phone("utopia", 5, 250 * S), 920 * S, 315 * S, 0)

d = ImageDraw.Draw(card)
icon = Image.open(os.path.join(ROOT, "docs", "CydiaIcon.png")).convert("RGBA").resize((104 * S, 104 * S), Image.LANCZOS)
icon.putalpha(Image.fromarray(np.minimum(np.array(icon.getchannel("A")), np.array(rmask(104 * S, 104 * S, 24 * S)))))
x0 = 72 * S
card.alpha_composite(icon, (x0, 92 * S))
d.text((x0 - 4 * S, 210 * S), "Utopia", font=font("segoeuib.ttf", 96), fill=(255, 255, 255))
d.text((x0, 340 * S), "A music player for\nyour iPod touch.", font=font("segoeui.ttf", 40), fill=(222, 215, 238), spacing=6 * S)
# pills
x, y = x0, 476 * S
for t in ["Jellyfin", "Lyrics", "28 themes"]:
    f = font("seguisb.ttf", 24); tw = d.textlength(t, font=f)
    d.rounded_rectangle((x, y, x + tw + 36 * S, y + 46 * S), 23 * S, fill=(250, 69, 107, 40), outline=(250, 69, 107), width=2 * S)
    d.text((x + 18 * S, y + 7 * S), t, font=f, fill=(255, 196, 210)); x += tw + 50 * S
d.text((x0, 552 * S), "Free & open source  \u00b7  jailbroken iOS 12+", font=font("segoeui.ttf", 22), fill=(150, 144, 170))

out = card.resize((CW, CH), Image.LANCZOS).convert("RGB")
p = os.path.join(IMG, "social.png"); out.save(p, optimize=True); print(p, os.path.getsize(p) // 1024, "KB")
