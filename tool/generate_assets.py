"""Generates every non-code asset of Rijal Al-Fajr in one run.

Usage (from the project root):
    python -I tool/generate_assets.py

Outputs:
  assets/quran/quran_meta.json   compact Tanzil metadata (suras, juz, quarters, pages, sajdas)
  assets/audio/*.wav             3 soft rising alarm tones (20 s, 22.05 kHz, 16-bit mono)
  assets/images/*.png            app icon, adaptive foreground, monochrome, splash logo
  store/graphics/*.png           512 icon + 1024x500 feature graphic
  ios/Runner/Sounds/*.wav        copies for iOS notification sounds (< 30 s)
"""
import json
import math
import os
import random
import shutil
import struct
import sys
import wave
import xml.etree.ElementTree as ET

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))


def p(*parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    return path


# ---------------------------------------------------------------- Quran meta
def build_quran_meta():
    tree = ET.parse(os.path.join(ROOT, 'tool', 'tanzil', 'quran-data.xml'))
    root = tree.getroot()
    suras = []
    for s in root.find('suras'):
        suras.append([
            int(s.get('ayas')), int(s.get('start')), s.get('name'),
            s.get('tname'), s.get('ename'),
            'M' if s.get('type') == 'Meccan' else 'D', int(s.get('order')),
        ])

    def pairs(tag, child):
        return [[int(e.get('sura')), int(e.get('aya'))] for e in root.find(tag).iter(child)]

    meta = {
        'source': 'Tanzil Project quran-data.xml (C) 2008-2009 Tanzil.info, CC-BY. https://tanzil.net',
        'suras': suras,
        'juzs': pairs('juzs', 'juz'),
        'quarters': pairs('hizbs', 'quarter'),
        'pages': pairs('pages', 'page'),
        'sajdas': [[int(e.get('sura')), int(e.get('aya')), e.get('type')]
                   for e in root.find('sajdas').iter('sajda')],
    }
    assert len(meta['suras']) == 114 and len(meta['juzs']) == 30
    assert len(meta['quarters']) == 240 and len(meta['pages']) == 604
    assert sum(s[0] for s in suras) == 6236
    with open(p('assets', 'quran', 'quran_meta.json'), 'w', encoding='utf-8') as f:
        json.dump(meta, f, ensure_ascii=False, separators=(',', ':'))

    # Validate the bundled text (read only, never modified).
    ayahs = {}
    with open(p('assets', 'quran', 'quran_uthmani.txt'), encoding='utf-8') as f:
        for line in f:
            line = line.rstrip('\n')
            if not line or line.startswith('#'):
                continue
            s, a, t = line.split('|', 2)
            ayahs[(int(s), int(a))] = t
    assert len(ayahs) == 6236, len(ayahs)
    bism = ayahs[(1, 1)] + ' '
    missing = [s for s in range(2, 115) if s != 9 and not ayahs[(s, 1)].startswith(bism)]
    print('quran ok; surahs whose ayah 1 lacks bismillah prefix:', missing)


# ---------------------------------------------------------------- Audio
RATE = 22050


def write_wav(name, samples):
    for path in (p('assets', 'audio', name), p('ios', 'Runner', 'Sounds', name)):
        with wave.open(path, 'w') as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, s)) * 32000)) for s in samples))


def bell(freq, t, decay=2.2):
    env = math.exp(-t * decay)
    return env * (math.sin(2 * math.pi * freq * t) * 0.6 + math.sin(2 * math.pi * freq * 2.01 * t) * 0.25
                  + math.sin(2 * math.pi * freq * 3.0 * t) * 0.1)


def tone(pattern, seconds=20.0, step=0.5, decay=2.2, pad=None):
    n = int(seconds * RATE)
    out = [0.0] * n
    note_len = int(2.5 * RATE)
    for k in range(int(seconds / step)):
        f = pattern[k % len(pattern)]
        start = int(k * step * RATE)
        for i in range(min(note_len, n - start)):
            out[start + i] += bell(f, i / RATE, decay)
    if pad:
        for i in range(n):
            t = i / RATE
            out[i] += 0.22 * (math.sin(2 * math.pi * pad * t) + 0.4 * math.sin(2 * math.pi * pad * 1.5 * t)) * (0.6 + 0.4 * math.sin(2 * math.pi * 0.12 * t))
    peak = max(abs(x) for x in out) or 1
    res = []
    for i, x in enumerate(out):
        t = i / RATE
        ramp = 0.35 + 0.65 * min(1.0, t / (seconds * 0.5))  # audible start, rises to full
        fade = min(1.0, (seconds - t) / 0.4)
        res.append(x / peak * ramp * fade * 0.95)
    return res


def build_audio():
    # Calm, slow pentatonic phrases over a warm pad; volume rises gently.
    write_wav('dawn.wav', tone([261.63, 329.63, 392.0, 440.0, 392.0, 329.63, 293.66, 329.63], step=1.25, decay=0.9, pad=130.81))
    write_wav('breeze.wav', tone([392.0, 440.0, 523.25, 440.0, 392.0, 329.63], step=1.7, decay=0.7, pad=196.0))
    write_wav('chime.wav', tone([523.25, 659.25, 783.99, 659.25], step=1.1, decay=1.4, pad=261.63))
    print('audio ok')


# ---------------------------------------------------------------- Artwork
NAVY = (11, 30, 63)
INDIGO = (43, 42, 102)
GOLD = (242, 184, 75)
ORANGE = (255, 154, 90)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def sky(size):
    w, h = size
    img = Image.new('RGB', size)
    px = img.load()
    for y in range(h):
        t = y / (h - 1)
        c = lerp(NAVY, INDIGO, min(1, t / 0.6)) if t < 0.6 else lerp(INDIGO, ORANGE, (t - 0.6) / 0.4)
        for x in range(w):
            px[x, y] = c
    glow = Image.new('L', size, 0)
    ImageDraw.Draw(glow).ellipse([w * 0.1, h * 0.72, w * 0.9, h * 1.25], fill=255)
    glow = glow.filter(ImageFilter.GaussianBlur(w * 0.09))
    img = Image.composite(Image.new('RGB', size, GOLD), img, glow.point(lambda v: int(v * 0.55)))
    return img


def crescent(draw, cx, cy, r, color, bg_shift=(0.38, -0.22), cut=None):
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color)
    ox, oy = cx + r * bg_shift[0], cy + r * bg_shift[1]
    rr = r * 0.86
    draw.ellipse([ox - rr, oy - rr, ox + rr, oy + rr], fill=cut)


def star(draw, cx, cy, r, color):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rad = r if i % 2 == 0 else r * 0.42
        pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    draw.polygon(pts, fill=color)


def mosque(draw, w, h, base_y, scale, color):
    cx = w / 2
    s = scale
    # main body
    draw.rectangle([cx - 0.26 * s, base_y - 0.16 * s, cx + 0.26 * s, base_y], fill=color)
    # dome
    draw.ellipse([cx - 0.2 * s, base_y - 0.42 * s, cx + 0.2 * s, base_y - 0.06 * s], fill=color)
    draw.polygon([(cx - 0.035 * s, base_y - 0.40 * s), (cx, base_y - 0.50 * s), (cx + 0.035 * s, base_y - 0.40 * s)], fill=color)
    # minarets
    for side in (-1, 1):
        mx = cx + side * 0.36 * s
        draw.rectangle([mx - 0.045 * s, base_y - 0.52 * s, mx + 0.045 * s, base_y], fill=color)
        draw.rectangle([mx - 0.065 * s, base_y - 0.42 * s, mx + 0.065 * s, base_y - 0.39 * s], fill=color)
        draw.polygon([(mx - 0.05 * s, base_y - 0.52 * s), (mx, base_y - 0.64 * s), (mx + 0.05 * s, base_y - 0.52 * s)], fill=color)
    # ground
    draw.rectangle([0, base_y, w, h], fill=color)


def emblem(size, transparent=False, mono=None, scale_factor=1.0):
    """Crescent + star + mosque silhouette. Rendered 4x then downsampled."""
    S = size * 4
    if transparent:
        img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    else:
        img = sky((S, S)).convert('RGBA')
    d = ImageDraw.Draw(img)
    f = scale_factor
    c = (S / 2, S / 2)
    moon_col = mono or GOLD + (255,)
    sil_col = mono or NAVY + (255,)
    # crescent: draw on its own layer so the cut-out is transparent
    layer = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    r = S * 0.17 * f
    mx, my = c[0] + S * 0.13 * f, c[1] - S * 0.17 * f
    ld.ellipse([mx - r, my - r, mx + r, my + r], fill=moon_col)
    rr = r * 0.84
    ox, oy = mx + r * 0.42, my - r * 0.18
    ld.ellipse([ox - rr, oy - rr, ox + rr, oy + rr], fill=(0, 0, 0, 0))
    star(ld, mx + r * 0.55, my + r * 0.05, r * 0.28, moon_col)
    img = Image.alpha_composite(img, layer)
    d = ImageDraw.Draw(img)
    if not transparent and mono is None:
        rnd = random.Random(7)
        for _ in range(28):
            x, y = rnd.random() * S, rnd.random() * S * 0.45
            rs = rnd.choice([2, 3, 4]) * S / 1024
            d.ellipse([x - rs, y - rs, x + rs, y + rs], fill=(255, 245, 220, 200))
    sil = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    mosque(ImageDraw.Draw(sil), S, S, c[1] + S * 0.30 * f, S * 0.62 * f, sil_col)
    if transparent:
        # keep the silhouette inside a circle-friendly safe zone
        mask = Image.new('L', (S, S), 0)
        ImageDraw.Draw(mask).rectangle([0, 0, S, c[1] + S * 0.34 * f], fill=255)
        sil.putalpha(Image.composite(sil.getchannel('A'), Image.new('L', (S, S), 0), mask))
    img = Image.alpha_composite(img, sil)
    return img.resize((size, size), Image.LANCZOS)


def build_art():
    icon = emblem(1024)
    icon.convert('RGB').save(p('assets', 'images', 'app_icon.png'))
    emblem(1024, transparent=True, scale_factor=0.62).save(p('assets', 'images', 'icon_foreground.png'))
    emblem(1024, transparent=True, mono=(255, 255, 255, 255), scale_factor=0.62).save(p('assets', 'images', 'icon_monochrome.png'))
    emblem(768, transparent=True, scale_factor=0.8).save(p('assets', 'images', 'splash_logo.png'))
    icon.resize((512, 512), Image.LANCZOS).convert('RGB').save(p('store', 'graphics', 'icon_512.png'))
    # Feature graphic 1024x500: sky + emblem on the right side (text is added in the store console)
    fg = sky((1024, 500)).convert('RGBA')
    em = emblem(420, transparent=True, scale_factor=0.95)
    fg.alpha_composite(em, (1024 - 470, 50))
    rnd = random.Random(3)
    d = ImageDraw.Draw(fg)
    for _ in range(60):
        x, y = rnd.random() * 1024, rnd.random() * 230
        rs = rnd.choice([1, 1.5, 2])
        d.ellipse([x - rs, y - rs, x + rs, y + rs], fill=(255, 245, 220, 190))
    fg.convert('RGB').save(p('store', 'graphics', 'feature_graphic_1024x500.png'))
    print('art ok')


if __name__ == '__main__':
    build_quran_meta()
    build_audio()
    # Icon/splash art now lives in tool/generate_icon.py
    sys.exit(0)
