"""Renders Google Play store graphics with real Arabic shaping (HTML + headless Chrome).

Usage: python -I tool/store_frames.py <raw_screens_dir>
  raw_screens_dir contains ar_<name>.png / en_<name>.png phone captures (1080x2400).
Outputs to store/graphics:
  screenshots/<lang>/<n>_<name>.png  1080x1920 framed screenshots
  feature_graphic_1024x500.png
"""
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
CHROME = r'C:\Program Files\Google\Chrome\Application\chrome.exe'

SHOTS = [
    ('home', ('منبه الفجر… بصوت الأذان', 'سماءٌ حيّة تتبع مواقيت صلاتك'),
     ('A Fajr alarm… with the adhan', 'A living sky that follows your prayer times')),
    ('checkin', ('سجّل فجرك في المسجد', 'صلواتي اليوم ✓ وسلسلة الأيام وتحدي الأربعين'),
     ('Check in your Fajr at the mosque', 'My prayers today ✓, streaks and the 40-day challenge')),
    ('alarms', ('أذانٌ بأصوات قريبة من القلب', 'وبعد الغفوة نغمة هادئة توقظك بلا فزع'),
     ('Adhan in heartfelt voices', 'After a snooze, a calm tone wakes you gently')),
    ('quran', ('مصحف كامل بالرسم العثماني', 'اضغط مرتين للتلاوة، ومطولًا للتفسير'),
     ('The complete Quran, Uthmani script', 'Double-tap to listen, long-press for tafsir')),
    ('adhkar', ('أذكارك بعد كل صلاة', 'من حصن المسلم مع مسبحة رقمية'),
     ('Adhkar after every prayer', 'From Hisn al-Muslim, with a digital tasbih')),
    ('stats', ('تقدّمك في صفحة واحدة', 'تقويم الفجر والرتب والإنجازات'),
     ('Your progress at a glance', 'Fajr calendar, ranks and achievements')),
]

CSS = """
@font-face { font-family: Cairo; src: url('Cairo-ExtraBold.ttf'); font-weight: 800; }
@font-face { font-family: Cairo; src: url('Cairo-SemiBold.ttf'); font-weight: 600; }
html, body { margin: 0; padding: 0; direction: ltr; }
html { width: %(w)dpx; height: %(h)dpx; overflow: hidden; }
body { position: absolute; left: 0; top: 0; width: %(w)dpx; height: %(h)dpx; overflow: hidden; font-family: Cairo, sans-serif;
  background: linear-gradient(180deg, #060E24 0%%, #13235A 38%%, #3B2F78 66%%, #9A4F7E 88%%, #F08A5D 100%%);
  position: relative; }
.lattice { position: absolute; inset: 0; opacity: .10;
  background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='90' height='90'><g fill='none' stroke='%%23F2B84B' stroke-width='1.2'><rect x='27' y='27' width='36' height='36'/><rect x='27' y='27' width='36' height='36' transform='rotate(45 45 45)'/><circle cx='45' cy='45' r='9'/></g></svg>"); }
.glow { position: absolute; left: -20%%; right: -20%%; bottom: -35%%; height: 60%%;
  background: radial-gradient(ellipse at center, rgba(255,196,120,.55), rgba(255,196,120,0) 65%%); }
.star { position: absolute; width: 3px; height: 3px; border-radius: 50%%; background: #FFF6E1; opacity: .8; }
"""

SHOT_HTML = """<!doctype html><html lang="%(lang)s"><head><meta charset="utf-8"><style>%(css)s
.head { position: absolute; top: 92px; left: 70px; right: 70px; text-align: center; color: #fff; }
.title { font-weight: 800; font-size: 64px; line-height: 1.25; white-space: nowrap;
  background: linear-gradient(90deg, #FFE3A3, #F2B84B, #FF9A5A); -webkit-background-clip: text; color: transparent;
  filter: drop-shadow(0 6px 18px rgba(0,0,0,.35)); }
.sub { margin-top: 18px; font-weight: 600; font-size: 40px; color: rgba(255,255,255,.88); line-height: 1.4; }
.phone { position: absolute; left: 50%%; bottom: -120px; transform: translateX(-50%%);
  width: 700px; height: 1530px; border-radius: 86px; padding: 18px; box-sizing: border-box;
  background: linear-gradient(145deg, #2A2F45, #0B0E18 60%%, #2A2F45);
  box-shadow: 0 40px 90px rgba(0,0,0,.55), 0 0 0 3px rgba(242,184,75,.55), 0 0 80px rgba(242,184,75,.25); }
.screen { width: 100%%; height: 100%%; border-radius: 70px; overflow: hidden; background: #000; }
.screen img { width: 100%%; display: block; }
.notch { position: absolute; top: 34px; left: 50%%; width: 26px; height: 26px; margin-left: -13px; border-radius: 50%%; background: #05070d; }
</style></head><body><div class="lattice"></div><div class="glow"></div>%(stars)s
<div class="head" dir="%(dir)s"><div class="title">%(title)s</div><div class="sub">%(sub)s</div></div>
<div class="phone"><div class="screen"><img src="%(img)s"></div><div class="notch"></div></div>
<script>
// Keep each title on one line: shrink until it fits the header width.
var t = document.querySelector('.title'), w = document.querySelector('.head').clientWidth, fs = 64;
t.style.display = 'inline-block';
while (t.scrollWidth > w && fs > 40) { fs -= 2; t.style.fontSize = fs + 'px'; }
</script>
</body></html>"""

FEATURE_HTML = """<!doctype html><html lang="ar"><head><meta charset="utf-8"><style>%(css)s
.emb { position: absolute; left: 40px; top: 30px; width: 440px; height: 440px;
  filter: drop-shadow(0 0 40px rgba(242,184,75,.45)); }
.txt { position: absolute; right: 70px; top: 120px; width: 520px; text-align: right; }
.title { font-weight: 800; font-size: 104px; line-height: 1.1;
  background: linear-gradient(90deg, #FFE3A3, #F2B84B, #FF9A5A); -webkit-background-clip: text; color: transparent;
  filter: drop-shadow(0 6px 18px rgba(0,0,0,.35)); }
.sub { margin-top: 16px; font-weight: 600; font-size: 38px; color: rgba(255,255,255,.92); }
.chip { display: inline-block; margin-top: 22px; padding: 8px 26px; border-radius: 40px; font-weight: 600; font-size: 26px;
  color: #0B1E3F; background: linear-gradient(90deg, #FFE3A3, #F2B84B, #FF9A5A); }
.sky { position: absolute; left: 0; right: 0; bottom: 0; height: 90px;
  background: linear-gradient(0deg, rgba(6,14,36,.9), rgba(6,14,36,0)); }
</style></head><body><div class="lattice"></div><div class="glow"></div>%(stars)s
<img class="emb" src="emblem.png">
<div class="txt" dir="rtl"><div class="title">رجال الفجر</div><div class="sub">استيقظ للفجر… وامشِ إلى النور</div>
<div class="chip">منبه بالأذان · مصحف · أذكار</div></div><div class="sky"></div>
</body></html>"""


def stars(w, h, n, seed):
    import random
    r = random.Random(seed)
    return ''.join(
        f'<div class="star" style="left:{r.random() * w:.0f}px;top:{r.random() * h * 0.45:.0f}px;opacity:{0.35 + r.random() * 0.6:.2f}"></div>'
        for _ in range(n))


def render(html, w, h, out_png, work):
    page = os.path.join(work, 'page.html')
    open(page, 'w', encoding='utf-8').write(html)
    shot = os.path.join(work, 'shot.png')
    if os.path.exists(shot):
        os.remove(shot)
    subprocess.run([CHROME, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                    f'--window-size={w},{h}', f'--screenshot={shot}', 'file:///' + page.replace('\\', '/')],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=120)
    os.makedirs(os.path.dirname(out_png), exist_ok=True)
    shutil.copy(shot, out_png)


def main(raw):
    work = tempfile.mkdtemp(prefix='frames_')
    for f in ('Cairo-ExtraBold.ttf', 'Cairo-SemiBold.ttf'):
        shutil.copy(os.path.join(ROOT, 'assets', 'fonts', f), work)
    shutil.copy(os.path.join(ROOT, 'assets', 'images', 'splash_logo.png'), os.path.join(work, 'emblem.png'))
    out_dir = os.path.join(ROOT, 'store', 'graphics')
    for lang in ('ar', 'en'):
        for i, (name, ar, en) in enumerate(SHOTS, 1):
            src = os.path.join(raw, f'{lang}_{name}.png')
            if not os.path.exists(src):
                print('missing', src)
                continue
            shutil.copy(src, os.path.join(work, 'screen.png'))
            title, sub = ar if lang == 'ar' else en
            html = SHOT_HTML % {
                'css': CSS % {'w': 1080, 'h': 1920}, 'lang': lang, 'dir': 'rtl' if lang == 'ar' else 'ltr',
                'title': title, 'sub': sub, 'img': 'screen.png', 'stars': stars(1080, 1920, 70, i)}
            render(html, 1080, 1920, os.path.join(out_dir, 'screenshots', lang, f'{i:02d}_{name}.png'), work)
            print('ok', lang, name)
    html = FEATURE_HTML % {'css': CSS % {'w': 1024, 'h': 500}, 'stars': stars(1024, 500, 60, 99)}
    render(html, 1024, 500, os.path.join(out_dir, 'feature_graphic_1024x500.png'), work)
    print('ok feature graphic')
    shutil.rmtree(work, ignore_errors=True)


if __name__ == '__main__':
    main(sys.argv[1])
