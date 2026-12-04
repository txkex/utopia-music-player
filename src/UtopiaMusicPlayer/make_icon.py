#!/usr/bin/env python3
"""Draws the Utopia app icon (no extra libraries needed) and writes
Resources/AppIcon60x60@2x.png (120 px) and Resources/AppIcon60x60@3x.png (180 px).
Run it from the project folder:  python3 make_icon.py"""
import math, os, struct, zlib

def seg(px, py, ax, ay, bx, by):
    dx, dy = bx - ax, by - ay
    t = max(0.0, min(1.0, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - (ax + t * dx), py - (ay + t * dy))

W = 0.088            # stroke width of the U
LX, RX = 0.31, 0.60
TOP, MID = 0.29, 0.58
HEAD_Y, HRX, HRY, TILT, HOFF = 0.285, 0.098, 0.074, math.radians(-20), 0.050   # note heads on top of the two arms
R = (RX - LX) / 2    # arc radius of the U's curve
CX = (LX + RX) / 2

def u_dist(x, y):
    d = min(seg(x, y, LX, TOP, LX, MID), seg(x, y, RX, TOP, RX, MID))
    if y >= MID:
        d = min(d, abs(math.hypot(x - CX, y - MID) - R))
    return d

def in_head(x, y, cx):
    dx, dy = x - cx, y - HEAD_Y
    c, s = math.cos(TILT), math.sin(TILT)
    xr, yr = dx * c + dy * s, -dx * s + dy * c
    return (xr / HRX) ** 2 + (yr / HRY) ** 2 <= 1.0

def lerp(a, b, t): return a + (b - a) * t

def pixel(x, y):
    t = min(1.0, max(0.0, (x * 0.45 + y * 0.9) / 1.35))
    r = lerp(0.99, 0.36, t); g = lerp(0.30, 0.06, t); b = lerp(0.44, 0.40, t)   # pink -> deep purple
    if u_dist(x, y) <= W / 2:                                                   # the U (its arms are the note stems)
        r = g = b = 1.0
    elif in_head(x, y, LX + HOFF) or in_head(x, y, RX + HOFF):                  # music-note heads
        r = g = b = 1.0
    return r, g, b

def render(n, ss=4):
    rows = []
    for j in range(n):
        row = bytearray([0])
        for i in range(n):
            R_ = G_ = B_ = 0.0
            for sj in range(ss):
                for si in range(ss):
                    r, g, b = pixel((i + (si + .5) / ss) / n, (j + (sj + .5) / ss) / n)
                    R_ += r; G_ += g; B_ += b
            k = ss * ss
            row += bytes([int(R_ / k * 255 + .5), int(G_ / k * 255 + .5), int(B_ / k * 255 + .5)])
        rows.append(bytes(row))
    return rows

def png(path, n):
    raw = b"".join(render(n))
    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)
    data = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", n, n, 8, 2, 0, 0, 0)) \
        + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    with open(path, "wb") as f: f.write(data)
    print("wrote", path)

if __name__ == "__main__":
    os.makedirs("Resources", exist_ok=True)
    png("Resources/AppIcon60x60@2x.png", 120)
    png("Resources/AppIcon60x60@3x.png", 180)
