"""Premium app icon + splash artwork (original art, no logos).

Run: python -I tool/generate_icon.py
Outputs (assets/images): app_icon.png (full bleed, iOS/legacy), icon_background.png +
icon_foreground.png (Android adaptive), icon_monochrome.png, splash_logo.png,
and store/graphics/icon_512.png.
"""
import math
import os
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
S = 2048  # supersampled canvas
GOLD_HI = (255, 236, 179)
GOLD = (242, 184, 75)
GOLD_DEEP = (201, 138, 18)


def out(*p):
    path = os.path.join(ROOT, *p)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return path


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def vgrad(size, stops):
    w, h = size
    img = Image.new('RGB', size)
    px = img.load()
    for y in range(h):
        t = y / (h - 1)
        for i in range(len(stops) - 1):
            (t0, c0), (t1, c1) = stops[i], stops[i + 1]
            if t0 <= t <= t1:
                c = lerp(c0, c1, (t - t0) / (t1 - t0))
                break
        for x in range(w):
            px[x, y] = c
    return img


def glow(mask, radius, color, strength=1.0):
    g = mask.filter(ImageFilter.GaussianBlur(radius))
    g = g.point(lambda v: min(255, int(v * strength)))
    layer = Image.new('RGBA', mask.size, color + (0,))
    layer.putalpha(g)
    return layer


def gold_fill(mask, top=GOLD_HI, mid=GOLD, bottom=GOLD_DEEP):
    """Fills mask with a vertical metallic gold gradient."""
    grad = vgrad(mask.size, [(0, top), (0.55, mid), (1, bottom)]).convert('RGBA')
    grad.putalpha(mask)
    return grad


def sky(size):
    img = vgrad(size, [(0, (6, 14, 38)), (0.38, (18, 30, 78)), (0.62, (54, 42, 112)),
                       (0.82, (150, 80, 130)), (1, (246, 150, 92))])
    w, h = size
    # dawn glow on the horizon
    m = Image.new('L', size, 0)
    ImageDraw.Draw(m).ellipse([w * 0.05, h * 0.78, w * 0.95, h * 1.3], fill=255)
    img = Image.composite(Image.new('RGB', size, (255, 196, 120)), img, m.filter(ImageFilter.GaussianBlur(w * 0.08)).point(lambda v: int(v * 0.55)))
    # stars
    d = ImageDraw.Draw(img)
    rnd = random.Random(21)
    for _ in range(70):
        x, y = rnd.random() * w, rnd.random() * h * 0.55
        r = rnd.choice([1.5, 2, 2.5, 3.5]) * w / 1024
        a = rnd.randint(150, 255)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 246, 225) if a > 200 else (200, 210, 255))
    return img.convert('RGBA')


def star8_path(cx, cy, r, inner=0.0):
    """Two overlapping squares = eight-point star (Rub el Hizb outline)."""
    polys = []
    for rot in (0, math.pi / 4):
        polys.append([(cx + r * math.cos(rot + k * math.pi / 2 + math.pi / 4), cy + r * math.sin(rot + k * math.pi / 2 + math.pi / 4)) for k in range(4)])
    return polys


def emblem_layers(size, scale=1.0, cy_shift=0.0, mono=False):
    """Returns RGBA emblem (star frame + crescent + mosque) on transparent bg."""
    w = h = size
    c = (w / 2, h / 2 + cy_shift * h)
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0))

    # --- eight-point star frame
    r = w * 0.36 * scale
    frame = Image.new('L', (w, h), 0)
    fd = ImageDraw.Draw(frame)
    for poly in star8_path(c[0], c[1] - h * 0.04 * scale, r):
        fd.polygon(poly, outline=255, width=max(2, int(w * 0.012 * scale)))
    fd.ellipse([c[0] - r * 0.78, c[1] - h * 0.04 * scale - r * 0.78, c[0] + r * 0.78, c[1] - h * 0.04 * scale + r * 0.78],
               outline=255, width=max(1, int(w * 0.006 * scale)))
    if mono:
        img.alpha_composite(Image.merge('RGBA', [frame.point(lambda v: 255)] * 3 + [frame.point(lambda v: int(v * 0.6))]))
    else:
        img.alpha_composite(glow(frame, w * 0.012, GOLD, 1.4))
        img.alpha_composite(gold_fill(frame.point(lambda v: int(v * 0.85))))

    # --- crescent
    cr = w * 0.205 * scale
    mx, my = c[0], c[1] - h * 0.07 * scale
    moon = Image.new('L', (w, h), 0)
    md = ImageDraw.Draw(moon)
    md.ellipse([mx - cr, my - cr, mx + cr, my + cr], fill=255)
    cut = Image.new('L', (w, h), 0)
    ox, oy, rr = mx + cr * 0.42, my - cr * 0.22, cr * 0.86
    ImageDraw.Draw(cut).ellipse([ox - rr, oy - rr, ox + rr, oy + rr], fill=255)
    moon = ImageChops.subtract(moon, cut)
    # small star inside the crescent opening
    st = Image.new('L', (w, h), 0)
    sx, sy, sr = mx + cr * 0.55, my - cr * 0.05, cr * 0.26
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rad = sr if i % 2 == 0 else sr * 0.42
        pts.append((sx + rad * math.cos(a), sy + rad * math.sin(a)))
    ImageDraw.Draw(st).polygon(pts, fill=255)
    moon = ImageChops.lighter(moon, st)
    if mono:
        img.alpha_composite(Image.merge('RGBA', [moon.point(lambda v: 255)] * 3 + [moon]))
    else:
        img.alpha_composite(glow(moon, w * 0.05, (255, 200, 110), 1.1))
        img.alpha_composite(glow(moon, w * 0.015, GOLD_HI, 1.3))
        img.alpha_composite(gold_fill(moon))

    # --- mosque silhouette
    base = c[1] + h * 0.33 * scale
    s = w * 0.62 * scale
    sil = Image.new('L', (w, h), 0)
    d = ImageDraw.Draw(sil)
    cx = c[0]
    d.rectangle([cx - 0.27 * s, base - 0.15 * s, cx + 0.27 * s, base], fill=255)
    d.ellipse([cx - 0.19 * s, base - 0.40 * s, cx + 0.19 * s, base - 0.06 * s], fill=255)
    d.polygon([(cx - 0.03 * s, base - 0.385 * s), (cx, base - 0.47 * s), (cx + 0.03 * s, base - 0.385 * s)], fill=255)
    d.ellipse([cx - 0.012 * s, base - 0.50 * s, cx + 0.012 * s, base - 0.476 * s], fill=255)
    for side in (-1, 1):
        x = cx + side * 0.36 * s
        d.rectangle([x - 0.04 * s, base - 0.5 * s, x + 0.04 * s, base], fill=255)
        d.rectangle([x - 0.06 * s, base - 0.41 * s, x + 0.06 * s, base - 0.385 * s], fill=255)
        d.polygon([(x - 0.045 * s, base - 0.5 * s), (x, base - 0.62 * s), (x + 0.045 * s, base - 0.5 * s)], fill=255)
        # small side domes
        sx2 = cx + side * 0.2 * s
        d.ellipse([sx2 - 0.07 * s, base - 0.22 * s, sx2 + 0.07 * s, base - 0.08 * s], fill=255)
    # arch windows (cut out)
    for k in (-1, 0, 1):
        ax = cx + k * 0.11 * s
        d.rectangle([ax - 0.028 * s, base - 0.1 * s, ax + 0.028 * s, base], fill=0)
        d.ellipse([ax - 0.028 * s, base - 0.128 * s, ax + 0.028 * s, base - 0.072 * s], fill=0)
    if mono:
        img.alpha_composite(Image.merge('RGBA', [sil.point(lambda v: 255)] * 3 + [sil]))
    else:
        body = Image.new('RGBA', (w, h), (8, 16, 44, 0))
        body.putalpha(sil)
        # gold rim light: outline of the silhouette
        edge = ImageChops.subtract(sil.filter(ImageFilter.MaxFilter(11)), sil)
        img.alpha_composite(glow(sil, w * 0.02, (255, 170, 100), 0.6))
        img.alpha_composite(body)
        img.alpha_composite(gold_fill(edge.point(lambda v: int(v * 0.9))))
        # lit windows
        win = Image.new('L', (w, h), 0)
        wd = ImageDraw.Draw(win)
        for k in (-1, 0, 1):
            ax = cx + k * 0.11 * s
            wd.rectangle([ax - 0.022 * s, base - 0.094 * s, ax + 0.022 * s, base - 0.01 * s], fill=255)
            wd.ellipse([ax - 0.022 * s, base - 0.12 * s, ax + 0.022 * s, base - 0.076 * s], fill=255)
        img.alpha_composite(glow(win, w * 0.01, (255, 190, 90), 1.2))
        img.alpha_composite(gold_fill(win))
    return img


def down(img, size):
    return img.resize((size, size), Image.LANCZOS)


def main():
    bg = sky((S, S))
    em = emblem_layers(S)
    full = bg.copy()
    full.alpha_composite(em)
    # subtle vignette
    vig = Image.new('L', (S, S), 0)
    ImageDraw.Draw(vig).ellipse([-S * 0.2, -S * 0.2, S * 1.2, S * 1.2], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(S * 0.12))
    dark = Image.new('RGBA', (S, S), (0, 0, 0, 255))
    dark.putalpha(vig.point(lambda v: int((255 - v) * 0.55)))
    full.alpha_composite(dark)
    down(full, 1024).convert('RGB').save(out('assets', 'images', 'app_icon.png'))
    down(full, 512).convert('RGB').save(out('store', 'graphics', 'icon_512.png'))

    # Android adaptive: background (sky) + foreground (emblem inside the 66% safe zone)
    down(bg, 1024).convert('RGB').save(out('assets', 'images', 'icon_background.png'))
    down(emblem_layers(S, scale=0.78), 1024).save(out('assets', 'images', 'icon_foreground.png'))
    down(emblem_layers(S, scale=0.78, mono=True), 1024).save(out('assets', 'images', 'icon_monochrome.png'))

    # Splash: emblem only (Android 12 shows it inside a circle on navy)
    down(emblem_layers(S, scale=0.78), 1024).save(out('assets', 'images', 'splash_logo.png'))
    print('icon ok')


if __name__ == '__main__':
    main()
