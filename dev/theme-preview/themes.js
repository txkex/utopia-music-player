// Preview of the Christmas and Halloween theme artwork. Written to mirror ThemeFX.m line by line (same shapes, numbers and
// seeds), so what you see here is what the iPod draws. Still artwork = RenderBG, moving parts = LiveFX.
const W = 320, H = 568;
const K = (r, g, b, a = 1) => [r, g, b, a];
const css = c => `rgba(${Math.round(c[0] * 255)},${Math.round(c[1] * 255)},${Math.round(c[2] * 255)},${c[3]})`;
const Fade = (c, k) => [c[0], c[1], c[2], Math.min(1, c[3] * k)];
const Rng = seed => ({ v: seed >>> 0 });
function Rnd(s) { s.v = (Math.imul(s.v, 1664525) + 1013904223) >>> 0; return ((s.v >>> 8) & 0xFFFF) / 65535; }

function Glow(c, x, y, r0, r1, col) {
  const g = c.createRadialGradient(x, y, r0, x, y, r1);
  g.addColorStop(0, css(col)); g.addColorStop(1, css(Fade(col, 0)));
  c.save();
  if (r0 > 0) { c.beginPath(); c.rect(-1e4, -1e4, 2e4, 2e4); c.arc(x, y, r0, 0, Math.PI * 2, true); c.clip('evenodd'); }
  c.fillStyle = g; c.fillRect(x - r1, y - r1, r1 * 2, r1 * 2); c.restore();
}
function LinearGrad(c, x0, y0, x1, y1, cols, locs) {
  const g = c.createLinearGradient(x0, y0, x1, y1);
  cols.forEach((col, i) => g.addColorStop(locs ? locs[i] : i / (cols.length - 1), css(col)));
  c.fillStyle = g; c.fillRect(-W, -H, W * 3, H * 3);
}
function Stars(c, w, h, n, seed) {
  const s = Rng(seed);
  for (let i = 0; i < n; i++) {
    const x = Rnd(s) * w, y = Rnd(s) * h, r = .3 + Rnd(s) * Rnd(s) * 1.4, a = .25 + Rnd(s) * .6;
    c.fillStyle = css(K(1, 1, 1, a)); c.beginPath(); c.ellipse(x, y, r, r, 0, 0, 7); c.fill();
  }
}
function Vignette(c, a) {
  const g = c.createRadialGradient(W / 2, H / 2, W * .35, W / 2, H / 2, Math.hypot(W, H) / 2);
  g.addColorStop(0, 'rgba(0,0,0,0)'); g.addColorStop(1, `rgba(0,0,0,${a})`); c.fillStyle = g; c.fillRect(0, 0, W, H);
}
function fillPath(c, col, build) { c.fillStyle = css(col); c.beginPath(); build(c); c.fill(); }
function strokePath(c, col, w, build) { c.strokeStyle = css(col); c.lineWidth = w; c.lineCap = 'round'; c.lineJoin = 'round'; c.beginPath(); build(c); c.stroke(); }
function ellipse(c, x, y, w, h) { c.moveTo(x + w, y + h / 2); c.ellipse(x + w / 2, y + h / 2, w / 2, h / 2, 0, 0, Math.PI * 2); }

// ======================================================================= CHRISTMAS
const XBASE = K(.04, .08, .14);
const XMOON = [W * .72, H * .17], XMR = W * .12;
const XTREE = [W * .2, H * .835, H * .3];     // the lit tree: x, base y, height
// Snowfield edges: far ridge, middle field, near drift.
const xRidge = x => H * .74 + 10 * Math.sin(x / W * 1.6 * Math.PI + .5) + 5 * Math.sin(x / W * 5 * Math.PI);
const xField = x => H * .815 + 7 * Math.sin(x / W * 1.3 * Math.PI + 2.2);
const xDrift = x => H * .9 + 6 * Math.sin(x / W * 2.1 * Math.PI + .7);

// A snowy pine: ragged tiers, each with a rim of snow along its top edges. Wider and denser near the bottom.
function Pine(c, x, baseY, h, dark, snow, seed) {
  const s = Rng(seed), tiers = 7;
  for (let pass = 0; pass < 2; pass++) {
    for (let t = 0; t < tiers; t++) {
      const f = t / (tiers - 1), ty = baseY - h + h * f * .82, tw = h * (.05 + f * .27), th = h * (.2 + f * .06);
      const droop = th * .25, dy = pass ? 1.6 : 0, jit = (Rnd(s) - .5) * tw * .12;
      fillPath(c, pass ? dark : snow, c => {
        c.moveTo(x, ty + dy);
        c.quadraticCurveTo(x + tw * .5, ty + th * .45 + dy, x + tw + jit, ty + th + droop * .2 + dy);
        c.lineTo(x + tw * .55, ty + th * .82 + dy); c.lineTo(x + tw * .3, ty + th + dy * .5);
        c.lineTo(x - tw * .3, ty + th + dy * .5); c.lineTo(x - tw * .55, ty + th * .82 + dy);
        c.lineTo(x - tw - jit, ty + th + droop * .2 + dy);
        c.quadraticCurveTo(x - tw * .5, ty + th * .45 + dy, x, ty + dy);
      });
    }
  }
  fillPath(c, dark, c => c.rect(x - h * .025, baseY - h * .08, h * .05, h * .1));
}
// The lights on the big tree: one warm-white string wound round it in a spiral, a light every few points along it.
// depth is 1 in front and falls toward 0 round the back; the ones hidden behind the tree are left out.
function XmasLights() {
  const [x, baseY, h] = XTREE, top = baseY - h, out = [], s = Rng(311), turns = 5.33;
  let along = 0, next = 0, px = 0, py = 0, k = 0;
  for (let i = 0; i <= 900 && out.length < 120; i++) {
    const u = .06 + .94 * i / 900, r = h * (.03 + u * .3) * .66, th = u * turns * 2 * Math.PI;
    const lx = x + r * Math.sin(th), ly = top + u * h * .95 + r * .16 * Math.cos(th);
    if (i) along += Math.hypot(lx - px, ly - py);
    px = lx; py = ly;
    if (along < next) continue;
    next = along + 8 + Rnd(s) * 4;
    const d = (Math.cos(th) + 1) / 2;
    if (d < .22) continue;
    k = (k + 1 + Math.floor(Rnd(s) * 3)) % 4;                 // a random color, never the same twice in a row
    out.push([lx + (Rnd(s) - .5) * 1.4, ly + (Rnd(s) - .5) * 1.4, d, k]);
  }
  return out;
}
const XLIGHT = [K(1, .28, .22), K(1, .68, .22), K(.3, .85, .42), K(.32, .55, 1)];   // red, amber, green, blue
const Core = col => K(Math.min(1, col[0] + .45), Math.min(1, col[1] + .45), Math.min(1, col[2] + .45), col[3]);   // the hot middle of a bulb

function drawXmas(c, live) {
  c.fillStyle = css(XBASE); c.fillRect(0, 0, W, H);
  LinearGrad(c, 0, 0, 0, H, [K(.015, .03, .07), XBASE, K(.13, .21, .28)], [0, .48, .8]);
  const [mx, my] = XMOON, mr = XMR;
  Glow(c, mx, my, 0, W * 1.05, K(.6, .75, 1, .13));
  Stars(c, W, H * .62, 85, 201);
  Glow(c, mx, my, mr, mr * 2.8, K(.85, .92, 1, .2));
  c.save(); c.beginPath(); c.arc(mx, my, mr, 0, 7); c.clip();
  c.fillStyle = css(K(.97, .96, .92)); c.fillRect(mx - mr, my - mr, mr * 2, mr * 2);
  Glow(c, mx - mr * .3, my - mr * .1, 0, mr * .38, K(.8, .82, .87, .45));
  Glow(c, mx + mr * .25, my + mr * .3, 0, mr * .3, K(.82, .84, .9, .4));
  Glow(c, mx + mr * .1, my - mr * .45, 0, mr * .2, K(.84, .86, .9, .35));
  Glow(c, mx + mr * .55, my + mr * .55, 0, mr * 1.4, K(.55, .62, .76, .5));
  c.restore();

  // the far ridge, with a row of little pines
  const ridge = K(.075, .13, .19);
  fillPath(c, ridge, c => { c.moveTo(0, H); for (let x = 0; x <= W; x += 4) c.lineTo(x, xRidge(x)); c.lineTo(W, H); });
  const s = Rng(211);
  for (let x = -6; x < W + 6; x += 6 + Rnd(s) * 11) {
    const h = 7 + Rnd(s) * 13, y = xRidge(x) + 2;
    fillPath(c, ridge, c => { c.moveTo(x, y - h); c.lineTo(x + h * .28, y); c.lineTo(x - h * .28, y); });
  }
  // the moonlit snowfield and the near drift
  c.save(); c.beginPath(); c.moveTo(0, H); for (let x = 0; x <= W; x += 4) c.lineTo(x, xField(x)); c.lineTo(W, H); c.clip();
  LinearGrad(c, 0, H * .8, 0, H, [K(.24, .32, .43), K(.1, .15, .22)]); c.restore();

  // the pines: a stand on the left with the lit tree in it, two on the right
  const dark = K(.015, .035, .06), snow = K(.62, .72, .85, .5);
  Pine(c, W * -.03, xField(0) + 6, H * .22, dark, snow, 221);
  Pine(c, W * .33, xField(W * .33) + 4, H * .15, dark, snow, 223);
  Pine(c, XTREE[0], XTREE[1], XTREE[2], dark, snow, 225);
  Pine(c, W * .9, xField(W * .9) + 8, H * .2, dark, snow, 227);
  Pine(c, W * 1.02, xField(W) + 6, H * .27, dark, snow, 229);

  c.save(); c.beginPath(); c.moveTo(0, H); for (let x = 0; x <= W; x += 4) c.lineTo(x, xDrift(x)); c.lineTo(W, H); c.clip();
  LinearGrad(c, 0, H * .89, 0, H, [K(.34, .42, .55), K(.16, .21, .3)]); c.restore();

  // the tree's lights: their warm spill on the branches, then each bulb (the moving layer adds the glow)
  Glow(c, XTREE[0], XTREE[1] - XTREE[2] * .45, 0, XTREE[2] * .5, K(1, .7, .35, .09));
  for (const [lx, ly, d, k] of XmasLights()) {
    if (!live) Glow(c, lx, ly, 0, 2.5 + d * 4, Fade(XLIGHT[k], .3 + d * .4));
    fillPath(c, Fade(Core(XLIGHT[k]), live ? .2 + d * .3 : .35 + d * .65), c => c.arc(lx, ly, .5 + d * .55, 0, 7));
  }
  // the top of the tree: one bright point with a faint four-way glint
  const st = [XTREE[0], XTREE[1] - XTREE[2] + 1];
  Glow(c, st[0], st[1], 0, 12, K(1, .85, .55, .45));
  strokePath(c, K(1, .9, .7, .45), .6, c => { c.moveTo(st[0] - 7, st[1]); c.lineTo(st[0] + 7, st[1]); c.moveTo(st[0], st[1] - 8); c.lineTo(st[0], st[1] + 6); });
  fillPath(c, K(1, .97, .88), c => c.arc(st[0], st[1], 1.5, 0, 7));

  if (!live) { const f = Rng(231); for (let i = 0; i < 80; i++) { const x = Rnd(f) * W, y = Rnd(f) * H, r = .6 + Rnd(f) * 1.5; fillPath(c, K(1, 1, 1, .25 + Rnd(f) * .5), c => c.arc(x, y, r, 0, 7)); } }
  Vignette(c, .35);
}
function StarPath(c, x, y, r) {
  for (let i = 0; i < 10; i++) {
    const a = -Math.PI / 2 + i * Math.PI / 5, rr = i % 2 ? r * .42 : r;
    i ? c.lineTo(x + rr * Math.cos(a), y + rr * Math.sin(a)) : c.moveTo(x + rr * Math.cos(a), y + rr * Math.sin(a));
  }
  c.closePath();
}

// Santa's sleigh and team as a silhouette, 136 x 40 points, flying right. Frame 0: legs stretched, 1: tucked.
const SANTA_INK = K(.02, .035, .07);
function Reindeer(c, x, y, f, rudolph) {
  fillPath(c, SANTA_INK, c => {
    ellipse(c, x - 7, y - 3.5, 14, 7);
    c.moveTo(x + 3.5, y - 2); c.lineTo(x + 9, y - 8.5); c.lineTo(x + 11.5, y - 7.2); c.lineTo(x + 7, y + .5);
    ellipse(c, x + 9, y - 10, 6, 3);
    c.moveTo(x - 6.5, y - 2.2); c.lineTo(x - 9.5, y - 4.2); c.lineTo(x - 7, y);
  });
  strokePath(c, SANTA_INK, .8, c => {
    c.moveTo(x + 10, y - 9.6); c.quadraticCurveTo(x + 8, y - 14, x + 4.5, y - 15.2);
    c.moveTo(x + 8.4, y - 12.6); c.lineTo(x + 9.6, y - 15.6);
    c.moveTo(x + 6.6, y - 14.4); c.lineTo(x + 6.2, y - 16.8);
  });
  strokePath(c, SANTA_INK, 1.3, c => {
    if (f === 0) {
      c.moveTo(x + 5, y + 2); c.lineTo(x + 10, y + 4.5); c.lineTo(x + 14, y + 5);
      c.moveTo(x + 3.5, y + 2.5); c.lineTo(x + 8, y + 6.5); c.lineTo(x + 11.5, y + 7.5);
      c.moveTo(x - 5, y + 2); c.lineTo(x - 10, y + 4.5); c.lineTo(x - 14.5, y + 6);
      c.moveTo(x - 4, y + 2.5); c.lineTo(x - 8.5, y + 6.5); c.lineTo(x - 12, y + 9);
    } else {
      c.moveTo(x + 5, y + 2); c.lineTo(x + 7.5, y + 6.5); c.lineTo(x + 4.5, y + 9);
      c.moveTo(x + 3.5, y + 2.5); c.lineTo(x + 5, y + 7.5); c.lineTo(x + 2, y + 9.5);
      c.moveTo(x - 5, y + 2); c.lineTo(x - 2.5, y + 7); c.lineTo(x - 6, y + 9.5);
      c.moveTo(x - 4, y + 2.5); c.lineTo(x - 1.5, y + 7.5); c.lineTo(x - 4, y + 10);
    }
  });
  if (rudolph) { Glow(c, x + 15, y - 8.6, 0, 6, K(1, .2, .15, .85)); fillPath(c, K(1, .25, .2), c => c.arc(x + 15, y - 8.6, 1.2, 0, 7)); }
}
function SantaFrame(c, f) {
  fillPath(c, SANTA_INK, c => {
    ellipse(c, 7, 10, 15, 15);                                                    // the sack
    c.moveTo(13, 11); c.lineTo(15, 6); c.lineTo(17, 11);
    ellipse(c, 19, 11, 14, 19);                                                   // Santa
    c.moveTo(30, 9.5); c.arc(28.5, 9.5, 4, 0, 7);                                 // head
    c.moveTo(24.5, 8); c.lineTo(32.5, 7.2); c.quadraticCurveTo(30, 1, 22, 2.4); c.quadraticCurveTo(24.5, 4.5, 24.5, 8);   // hat
    c.moveTo(23.6, 2.4); c.arc(22, 2.4, 1.6, 0, 7);
    c.moveTo(4, 17); c.lineTo(8, 29); c.lineTo(42, 29);                           // the sleigh, curling up at the front
    c.quadraticCurveTo(50, 28.5, 52, 21); c.quadraticCurveTo(53, 15.5, 58, 16.5); c.quadraticCurveTo(54.5, 18, 55.5, 22);
    c.quadraticCurveTo(54, 33, 43, 34); c.lineTo(10, 34); c.quadraticCurveTo(3.5, 33, 3, 24); c.quadraticCurveTo(2.5, 17, 4, 17);
  });
  strokePath(c, SANTA_INK, 2.2, c => { c.moveTo(30, 16); c.lineTo(38, 14); });   // his arm, holding the reins
  strokePath(c, SANTA_INK, 1.5, c => {
    c.moveTo(13, 34); c.lineTo(13, 38.5); c.moveTo(37, 34); c.lineTo(37, 38.5);
    c.moveTo(2, 38.5); c.lineTo(46, 38.5); c.quadraticCurveTo(56, 38.5, 57, 32);
  });
  const xs = [70, 88, 106, 124], ys = [24, 22.8, 21.6, 20.4];
  strokePath(c, SANTA_INK, .6, c => { c.moveTo(38, 14); c.quadraticCurveTo(52, 22, xs[0] + 2, ys[0] - 2); for (let i = 1; i < 4; i++) c.lineTo(xs[i] + 2, ys[i] - 2); });
  for (let i = 0; i < 4; i++) Reindeer(c, xs[i], ys[i], (f + i) % 2, i === 3);
}

// ======================================================================= HALLOWEEN
const HBASE = K(.06, .03, .08);
const HMOON = [W * .63, H * .3], HMR = W * .22;
const hGround = x => H * .8 + 8 * Math.sin(x / W * 1.8 * Math.PI + .6) + 4 * Math.sin(x / W * 6 * Math.PI);
const HINK = K(.025, .008, .035);
const LANTERNS = [[.29, .075], [.79, .056]];   // x and radius, as parts of the width
const lanternAt = i => { const x = W * LANTERNS[i][0], r = W * LANTERNS[i][1]; return [x, hGround(x) + r * .45, r]; };

function Branch(c, x, y, ang, len, w, depth, s) {
  const bx = x + Math.cos(ang) * len, by = y + Math.sin(ang) * len;
  const qx = (x + bx) / 2 + (Rnd(s) - .5) * len * .35, qy = (y + by) / 2 + (Rnd(s) - .5) * len * .35;
  strokePath(c, HINK, w, c => { c.moveTo(x, y); c.quadraticCurveTo(qx, qy, bx, by); });
  if (depth <= 0) return;
  const kids = 2 + (Rnd(s) < .4 ? 1 : 0);
  for (let k = 0; k < kids; k++) {
    const spread = (k - (kids - 1) / 2) * .62 + (Rnd(s) - .5) * .4 + .08;   // leans a little right, toward the moon
    Branch(c, bx, by, ang + spread, len * (.64 + Rnd(s) * .16), w * .64, depth - 1, s);
  }
}
// A jack-o'-lantern in silhouette: only the carved face glows. The moving layer adds a flickering light over the face.
function Lantern(c, x, y, r, live) {
  const h = r * .8;
  if (!live) Glow(c, x, y, 0, r * 2.6, K(1, .48, .12, .28));
  fillPath(c, K(.1, .035, .03), c => { ellipse(c, x - r, y - h, r * 1.15, h * 2); ellipse(c, x - r * .15, y - h, r * 1.15, h * 2); ellipse(c, x - r * .62, y - h * 1.03, r * 1.24, h * 2.06); });
  c.save(); c.beginPath(); ellipse(c, x - r, y - h * 1.03, r * 2, h * 2.06); c.clip();
  Glow(c, x + r * .5, y - h * .9, 0, r * 1.1, K(1, .55, .25, .32));   // moonlight catching the top
  c.restore();
  strokePath(c, K(.05, .015, .015), Math.max(1, r * .05), c => { c.moveTo(x - r * .32, y - h * .95); c.quadraticCurveTo(x - r * .42, y, x - r * .32, y + h * .95); c.moveTo(x + r * .32, y - h * .95); c.quadraticCurveTo(x + r * .42, y, x + r * .32, y + h * .95); });
  fillPath(c, K(.08, .06, .03), c => { c.moveTo(x - r * .06, y - h * .92); c.quadraticCurveTo(x - r * .02, y - h * 1.25, x + r * .16, y - h * 1.32); c.lineTo(x + r * .18, y - h * 1.18); c.quadraticCurveTo(x + r * .06, y - h * 1.12, x + r * .08, y - h * .92); });
  c.save();
  c.beginPath(); LanternFace(c, x, y, r, h); c.clip();
  c.fillStyle = css(K(1, .52, .1)); c.fillRect(x - r, y - h, r * 2, h * 2);
  Glow(c, x, y + h * .05, 0, r * .85, K(1, .93, .6, 1));
  c.restore();
}
function LanternFace(c, x, y, r, h) {
  for (const e of [-1, 1]) { c.moveTo(x + e * r * .14, y - h * .08); c.lineTo(x + e * r * .52, y - h * .16); c.lineTo(x + e * r * .3, y - h * .5); c.closePath(); }
  c.moveTo(x - r * .08, y + h * .1); c.lineTo(x + r * .08, y + h * .1); c.lineTo(x, y - h * .06); c.closePath();
  c.moveTo(x - r * .62, y + h * .16);                                                 // a wide grin with two square teeth
  c.quadraticCurveTo(x, y + h * .42, x + r * .62, y + h * .16);
  c.quadraticCurveTo(x + r * .5, y + h * .62, x + r * .16, y + h * .66);
  c.lineTo(x + r * .16, y + h * .48); c.lineTo(x + r * .02, y + h * .5); c.lineTo(x + r * .02, y + h * .68);
  c.quadraticCurveTo(x - r * .2, y + h * .68, x - r * .2, y + h * .68);
  c.lineTo(x - r * .2, y + h * .5); c.lineTo(x - r * .34, y + h * .48); c.lineTo(x - r * .34, y + h * .64);
  c.quadraticCurveTo(x - r * .56, y + h * .56, x - r * .62, y + h * .16); c.closePath();
}
// A bat, about 2s wide. Frame 0 wings up, 1 level, 2 down.
const BAT = [
  [[0, -.1], [.05, -.3], [.1, -.13], [.3, -.42], [.62, -.72], [1, -.8], [.82, -.5], [.7, -.42], [.58, -.44], [.46, -.22], [.3, -.2], [.16, -.02], [0, .3]],
  [[0, -.1], [.05, -.3], [.1, -.13], [.35, -.32], [.75, -.42], [1, -.2], [.82, -.08], [.7, .06], [.56, -.02], [.42, .1], [.28, .02], [.14, .06], [0, .3]],
  [[0, -.1], [.05, -.3], [.1, -.13], [.34, -.06], [.66, .12], [.94, .42], [.74, .32], [.64, .44], [.52, .26], [.4, .34], [.28, .18], [.14, .12], [0, .3]],
];
function BatPath(c, x, y, s, f) {
  const p = BAT[f];
  p.forEach(([px, py], i) => i ? c.lineTo(x + px * s, y + py * s) : c.moveTo(x + px * s, y + py * s));
  for (let i = p.length - 2; i > 0; i--) c.lineTo(x - p[i][0] * s, y + p[i][1] * s);
  c.closePath();
}
function Wisp(c, x, y, r, col) {   // a thin cloud: three soft stretched puffs
  for (const [dx, dy, k] of [[-1.6, .25, .7], [0, 0, 1], [1.9, -.2, .6]]) { c.save(); c.translate(x + dx * r * 2, y + dy * r); c.scale(4, 1); Glow(c, 0, 0, 0, r * k, Fade(col, .7)); c.restore(); }
}

function drawSpooky(c, live) {
  c.fillStyle = css(HBASE); c.fillRect(0, 0, W, H);
  LinearGrad(c, 0, 0, 0, H, [K(.02, .008, .05), HBASE, K(.2, .07, .12), K(.42, .16, .1)], [0, .4, .7, .82]);
  Stars(c, W, H * .5, 55, 301);
  const [mx, my] = HMOON, mr = HMR;
  Glow(c, mx, my, mr, W * 1.15, K(1, .5, .2, .2));
  Glow(c, mx, my, mr, mr * 1.7, K(1, .68, .32, .3));
  c.save(); c.beginPath(); c.arc(mx, my, mr, 0, 7); c.clip();
  c.fillStyle = css(K(.95, .56, .22)); c.fillRect(mx - mr, my - mr, mr * 2, mr * 2);
  Glow(c, mx - mr * .3, my - mr * .35, 0, mr * 1.3, K(1, .9, .62, 1));
  for (const [dx, dy, rr, a] of [[-.28, .12, .34, .35], [.3, -.18, .26, .3], [.12, .4, .22, .3], [-.05, -.45, .16, .25], [.45, .3, .14, .25]])
    Glow(c, mx + dx * mr, my + dy * mr, 0, rr * mr, K(.86, .48, .2, a));
  c.restore();
  if (!live) { Wisp(c, mx - mr * .2, my + mr * .38, mr * .2, K(.09, .03, .09, .8)); Wisp(c, mx + mr * .55, my - mr * .2, mr * .12, K(.09, .03, .09, .7)); }

  // the dead tree on the left, reaching toward the moon
  const s = Rng(311), bx = W * .1, by = hGround(W * .1) + 4, top = H * .5;
  fillPath(c, HINK, c => {
    c.moveTo(bx - 20, by + 6); c.quadraticCurveTo(bx - 9, by - 6, bx - 7, by - 40);
    c.quadraticCurveTo(bx - 4, top + 40, bx + 2, top); c.lineTo(bx + 8, top + 2);
    c.quadraticCurveTo(bx + 7, top + 50, bx + 9, by - 30); c.quadraticCurveTo(bx + 11, by - 6, bx + 24, by + 6);
  });
  Branch(c, bx + 5, top + 1, -Math.PI / 2 + .35, H * .13, 7, 5, s);
  Branch(c, bx + 2, top + 2, -Math.PI / 2 - .3, H * .1, 5.5, 4, s);
  Branch(c, bx + 7, top + 60, -.55, H * .1, 4.5, 4, s);
  Branch(c, bx - 5, top + 80, -Math.PI + .45, H * .06, 3.5, 3, s);

  // the ground, gravestones and a cross on the horizon
  fillPath(c, HINK, c => { c.moveTo(0, H); for (let x = 0; x <= W; x += 4) c.lineTo(x, hGround(x)); c.lineTo(W, H); });
  for (const [gx, gw, gh, tilt] of [[.47, 15, 23, -.08], [.555, 11, 16, .1], [.93, 14, 21, .06]]) {
    const x = W * gx, y = hGround(x) + 4;
    c.save(); c.translate(x, y); c.rotate(tilt);
    fillPath(c, HINK, c => { c.moveTo(-gw / 2, 0); c.lineTo(-gw / 2, -gh + gw / 2); c.arc(0, -gh + gw / 2, gw / 2, Math.PI, 0); c.lineTo(gw / 2, 0); });
    c.restore();
  }
  { const x = W * .67, y = hGround(x) + 3; c.save(); c.translate(x, y); c.rotate(-.05); fillPath(c, HINK, c => { c.rect(-2, -28, 4, 28); c.rect(-7.5, -22, 15, 4); }); c.restore(); }

  // low fog over the ground
  LinearGrad(c, 0, H * .72, 0, H * .9, [K(.55, .42, .62, 0), K(.55, .42, .62, .13), K(.55, .42, .62, 0)], [0, .55, 1]);

  for (let i = 0; i < 2; i++) { const [x, y, r] = lanternAt(i); Lantern(c, x, y, r, live); }
  if (!live) { const b = Rng(321); for (let i = 0; i < 5; i++) { const x = mx + (Rnd(b) - .5) * mr * 2.6, y = my + (Rnd(b) - .5) * mr * 1.8, sz = 6 + Rnd(b) * 7; fillPath(c, HINK, c => BatPath(c, x, y, sz, i % 3)); } }
  Vignette(c, .42);
}

// ======================================================================= the moving layer (a stand-in for LiveFX)
function liveXmas(c, t) {
  const [mx, my] = XMOON;
  Glow(c, mx, my, XMR, W * .55, K(.8, .9, 1, .08 + .05 * Math.sin(t * 1.1)));
  const s = Rng(207);
  XmasLights().forEach(([lx, ly, d, k]) => {     // each light shimmers softly on its own slow clock
    const dur = 1.6 + Rnd(s) * 2.4, ph = Rnd(s), lo = .45 + .3 * d, hi = .6 + .4 * d;
    const a = lo + (hi - lo) * (.5 - .5 * Math.cos(((t / dur + ph) % 1) * Math.PI * 2));
    const sz = 4 + d * 5;
    Glow(c, lx, ly, 0, sz / 2, Fade(XLIGHT[k], .8 * a)); fillPath(c, Fade(Core(XLIGHT[k]), a), c => c.arc(lx, ly, .5 + d * .55, 0, 7));
  });
  const st = [XTREE[0], XTREE[1] - XTREE[2] + 1];
  Glow(c, st[0], st[1], 0, 16, K(1, .85, .5, .3 + .15 * Math.sin(t * 1.6)));
  const f = Rng(241);
  for (let layer = 0; layer < 3; layer++) {
    const r0 = [.8, 1.5, 2.6][layer], a0 = [.45, .7, .85][layer], n = [40, 24, 10][layer], v = [14, 24, 38][layer];
    for (let i = 0; i < n; i++) {
      const x0 = Rnd(f) * W, sp = v * (.8 + Rnd(f) * .4), dx = (Rnd(f) - .5) * 60, amp = 8 + Rnd(f) * 16, ph = Rnd(f);
      const p = ((t * sp) / (H + 16) + ph) % 1, x = x0 + dx * p + Math.sin(p * 9 + i) * amp * .5, y = -8 + p * (H + 16);
      Glow(c, x, y, r0 * .5, r0 * 2, K(1, 1, 1, a0 * .5)); fillPath(c, K(1, 1, 1, a0), c => c.arc(x, y, r0, 0, 7));
    }
  }
  // Santa: every 30 s, across the moon, bobbing; the reindeer gallop
  const cyc = 30, p = ((t + 30 * .58) % cyc) / cyc;
  if (p > .7) {
    const q = (p - .7) / .3, sc = Math.min(1.15, W / 300), x0 = -80 * sc, x1 = W + 80 * sc;
    const x = x0 + (x1 - x0) * q, y = H * .29 + (H * .06 - H * .29) * q - 16 * Math.sin(q * Math.PI) + 3 * Math.sin(q * Math.PI * 12);
    c.save(); c.translate(x - 68 * sc, y - 20 * sc); c.scale(sc, sc); c.rotate(-.12);
    SantaFrame(c, Math.floor(t / .18) % 2); c.restore();
  }
}
function liveSpooky(c, t) {
  const [mx, my] = HMOON, mr = HMR;
  Glow(c, mx, my, mr, W * .7, K(1, .55, .2, .08 + .05 * Math.sin(t * .9)));
  // clouds drifting across the moon
  [[.38, .2, 70, 0], [-.2, .12, 95, .45], [.75, .17, 120, .7]].forEach(([dy, r, dur, ph]) => {
    const p = (t / dur + ph) % 1; Wisp(c, -W * .4 + p * W * 1.8, my + dy * mr, r * mr, K(.09, .03, .09, .78));
  });
  for (let i = 0; i < 2; i++) {     // the faces flicker like candles
    const [x, y, r] = lanternAt(i), k = .75 + .25 * Math.sin(t * 13 + i * 2) * Math.sin(t * 5.3 + i);
    Glow(c, x, y, 0, r * 2.4, K(1, .5, .12, .3 * k));
  }
  for (let k = 0; k < 2; k++) {     // fog banks
    const off = ((t / (40 + k * 15)) % 1) * W * (k ? 1 : -1), s = Rng(171 + k);
    for (let i = 0; i < 9; i++) {
      const fx = Rnd(s) * W, fy = H * (.8 + k * .07) + (Rnd(s) - .5) * 26, fr = 18 + Rnd(s) * 14;
      for (const w of [-W, 0, W]) { c.save(); c.translate(((fx + off) % W + W) % W + w, fy); c.scale(3, 1); Glow(c, 0, 0, 0, fr, K(.72, .6, .82, .11)); c.restore(); }
    }
  }
  const s = Rng(331);
  for (let i = 0; i < 6; i++) {     // bats, flapping, swooping past the moon
    const sc = 7 + Rnd(s) * 7, y0 = H * (.08 + Rnd(s) * .4), y1 = H * (.08 + Rnd(s) * .4), ltr = Rnd(s) < .5, dur = 9 + Rnd(s) * 9, ph = Rnd(s), amp = 14 + Rnd(s) * 22, wav = 2 + Rnd(s) * 3;
    const p = (t / dur + ph) % 1, x = ltr ? -30 + p * (W + 60) : W + 30 - p * (W + 60), y = y0 + (y1 - y0) * p + Math.sin(p * wav * Math.PI * 2) * amp;
    const fr = [0, 1, 2, 1][Math.floor(t / .07 + i) % 4];
    fillPath(c, HINK, c => BatPath(c, x, y, sc, fr));
  }
}

// ======================================================================= page
function fakeApp(c, accent, dim) {
  c.fillStyle = 'rgba(0,0,0,.35)'; c.fillRect(0, 0, W, 64);
  c.font = '600 30px Georgia'; c.fillStyle = '#fff'; c.fillText('Home', 16, 102);
  const rows = [['Shuffle All'], ['Lover', 'Taylor Swift'], ['Blonde', 'Frank Ocean'], ['In Rainbows', 'Radiohead'], ['Currents', 'Tame Impala'], ['Ctrl', 'SZA']];
  rows.forEach(([a, b], i) => {
    const y = 118 + i * 52; c.fillStyle = 'rgba(0,0,0,.26)'; c.fillRect(0, y, W, 52);
    c.fillStyle = accent; c.globalAlpha = i ? .85 : 1; c.fillRect(14, y + 6, 40, 40); c.globalAlpha = 1;
    c.font = '16px Georgia'; c.fillStyle = i ? '#fff' : accent; c.fillText(a, 66, y + (b ? 24 : 32));
    if (b) { c.font = '12px Georgia'; c.fillStyle = dim; c.fillText(b, 66, y + 42); }
  });
  c.fillStyle = 'rgba(10,10,20,.92)'; c.fillRect(8, H - 105, W - 16, 50); c.fillStyle = accent; c.fillRect(14, H - 99, 38, 38);
  c.fillStyle = 'rgba(5,5,10,.95)'; c.fillRect(0, H - 49, W, 49);
}
const scenes = {
  xmas: { draw: drawXmas, live: liveXmas, accent: '#f2525a', dim: 'rgba(220,230,242,.62)' },
  spooky: { draw: drawSpooky, live: liveSpooky, accent: '#ff8f29', dim: 'rgba(255,224,191,.62)' },
};
const caches = {};
for (const id in scenes) {
  for (const live of [true, false]) {
    const off = document.createElement('canvas'); off.width = W * 2; off.height = H * 2;
    const c = off.getContext('2d'); c.scale(2, 2); scenes[id].draw(c, live); caches[id + live] = off;
  }
}
const t0 = performance.now();
function frame() {
  const t = (performance.now() - t0) / 1000, still = document.getElementById('still').checked, ui = document.getElementById('ui').checked;
  for (const id in scenes) {
    const cv = document.getElementById(id), c = cv.getContext('2d');
    c.setTransform(1, 0, 0, 1, 0, 0); c.drawImage(caches[id + !still], 0, 0); c.setTransform(2, 0, 0, 2, 0, 0);
    if (!still) scenes[id].live(c, t);
    if (ui) fakeApp(c, scenes[id].accent, scenes[id].dim);
  }
  requestAnimationFrame(frame);
}
frame();
window.seek = s => { /* for screenshots: jump the clock */ window.__t = s; };
