"""Studio-style processing for the family's recordings (3 adhans + 3 children's ayah).

Chain: high/low-pass -> spectral noise reduction -> silence trim -> warm EQ
(+presence) -> gentle compression -> stereo hall reverb (mosque feel) ->
loudness normalise + soft limiter.

Usage: python -I tool/process_voices.py <raw_dir_with_v1..v6.wav>
Outputs:
  assets/audio/<id>.m4a                  (AAC 160k stereo, used by alarms / preview)
  ios/Runner/Sounds/<id>.caf             (IMA4, <= 29.5 s, iOS notification sounds)
  android/app/src/main/res/raw/<id>.ogg  (Vorbis, Android notification sounds)
"""
import os
import subprocess
import sys

import imageio_ffmpeg
import librosa
import noisereduce as nr
import numpy as np
import soundfile as sf
from scipy import signal

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
SR = 48000
FF = imageio_ffmpeg.get_ffmpeg_exe()

# raw file -> (output id, reverb seconds, wet mix)
JOBS = {
    'v1.wav': ('adhan1', 2.8, 0.27),
    'v2.wav': ('adhan2', 2.8, 0.27),
    'v3.wav': ('adhan3', 2.8, 0.27),
    'v4.wav': ('ayah_kid1', 1.8, 0.22),
    'v5.wav': ('ayah_kid2', 1.8, 0.22),
    'v6.wav': ('ayah_kid3', 1.8, 0.22),
}


def biquad_peak(f0, gain_db, q):
    a = 10 ** (gain_db / 40)
    w0 = 2 * np.pi * f0 / SR
    alpha = np.sin(w0) / (2 * q)
    b = [1 + alpha * a, -2 * np.cos(w0), 1 - alpha * a]
    den = [1 + alpha / a, -2 * np.cos(w0), 1 - alpha / a]
    return np.array(b) / den[0], np.array(den) / den[0]


def biquad_shelf(f0, gain_db, high):
    a = 10 ** (gain_db / 40)
    w0 = 2 * np.pi * f0 / SR
    alpha = np.sin(w0) / 2 * np.sqrt(2)
    cw = np.cos(w0)
    if high:
        b = [a * ((a + 1) + (a - 1) * cw + 2 * np.sqrt(a) * alpha), -2 * a * ((a - 1) + (a + 1) * cw),
             a * ((a + 1) + (a - 1) * cw - 2 * np.sqrt(a) * alpha)]
        den = [(a + 1) - (a - 1) * cw + 2 * np.sqrt(a) * alpha, 2 * ((a - 1) - (a + 1) * cw),
               (a + 1) - (a - 1) * cw - 2 * np.sqrt(a) * alpha]
    else:
        b = [a * ((a + 1) - (a - 1) * cw + 2 * np.sqrt(a) * alpha), 2 * a * ((a - 1) - (a + 1) * cw),
             a * ((a + 1) - (a - 1) * cw - 2 * np.sqrt(a) * alpha)]
        den = [(a + 1) + (a - 1) * cw + 2 * np.sqrt(a) * alpha, -2 * ((a - 1) + (a + 1) * cw),
               (a + 1) + (a - 1) * cw - 2 * np.sqrt(a) * alpha]
    return np.array(b) / den[0], np.array(den) / den[0]


def compress(x, thr_db=-22.0, ratio=3.0, attack=0.008, release=0.18):
    env = np.zeros_like(x)
    a_att, a_rel = np.exp(-1 / (attack * SR)), np.exp(-1 / (release * SR))
    level = 0.0
    ax = np.abs(x)
    for i in range(len(x)):
        c = a_att if ax[i] > level else a_rel
        level = c * level + (1 - c) * ax[i]
        env[i] = level
    db = 20 * np.log10(env + 1e-9)
    over = np.maximum(db - thr_db, 0)
    gain_db = -over * (1 - 1 / ratio)
    return x * 10 ** (gain_db / 20)


def hall_ir(seconds, seed):
    """Decorrelated stereo hall impulse response with early reflections."""
    rng = np.random.default_rng(seed)
    n = int(seconds * SR)
    t = np.arange(n) / SR
    out = []
    for ch in range(2):
        noise = rng.standard_normal(n)
        # darker tail: progressively low-passed
        b, a = signal.butter(2, 6500 / (SR / 2), 'low')
        noise = signal.lfilter(b, a, noise)
        env = np.exp(-6.9 * t / seconds)  # RT60 = seconds
        ir = noise * env
        pre = int(0.022 * SR)
        ir = np.concatenate([np.zeros(pre), ir])
        for d, g in [(0.011, 0.5), (0.019, 0.38), (0.029, 0.3), (0.041, 0.22), (0.057, 0.16)]:
            k = pre + int((d + 0.003 * ch) * SR)
            if k < len(ir):
                ir[k] += g * (1 if (ch + k) % 2 else -1)
        out.append(ir / np.sqrt(np.sum(ir ** 2)))
    return np.stack(out)


def process(path, rt, wet, seed, target_db=-14.0):
    y, _ = librosa.load(path, sr=SR, mono=True)
    b, a = signal.butter(4, 85 / (SR / 2), 'high')
    y = signal.filtfilt(b, a, y)
    b, a = signal.butter(4, 12500 / (SR / 2), 'low')
    y = signal.filtfilt(b, a, y)
    y = nr.reduce_noise(y=y, sr=SR, stationary=False, prop_decrease=0.8, time_mask_smooth_ms=60)
    y, _ = librosa.effects.trim(y, top_db=38)
    pad = np.zeros(int(0.25 * SR))
    y = np.concatenate([pad, y, pad])
    for bb, aa in [biquad_shelf(180, 2.0, False), biquad_peak(320, -1.5, 1.0), biquad_peak(3200, 2.5, 0.9),
                   biquad_shelf(9000, 1.5, True)]:
        y = signal.lfilter(bb, aa, y)
    y = y / (np.max(np.abs(y)) + 1e-9) * 0.7
    y = compress(y)
    ir = hall_ir(rt, seed)
    tail = int(rt * 0.8 * SR)
    dry = np.concatenate([y, np.zeros(tail)])
    st = np.stack([dry, dry])
    rev = np.stack([signal.fftconvolve(dry, ir[c])[: len(dry)] for c in range(2)])
    rev *= np.sqrt(np.mean(dry ** 2)) / (np.sqrt(np.mean(rev ** 2)) + 1e-9)
    mix = (1 - wet) * st + wet * rev * 1.4
    # loudness to ~ -14 dBFS RMS, then soft limiter at -1 dBFS
    rms = np.sqrt(np.mean(mix ** 2))
    mix *= 10 ** (target_db / 20) / (rms + 1e-9)
    ceiling = 10 ** (-0.5 / 20)
    mix = np.tanh(mix / ceiling) * ceiling
    fade = int(0.6 * SR)
    mix[:, -fade:] *= np.linspace(1, 0, fade)
    return mix.T


def ff(*args):
    subprocess.run([FF, '-y', '-v', 'error', *args], check=True)


def main(raw):
    tmp = os.path.join(raw, 'processed')
    os.makedirs(tmp, exist_ok=True)
    dirs = {
        'm4a': os.path.join(ROOT, 'assets', 'audio'),
        'caf': os.path.join(ROOT, 'ios', 'Runner', 'Sounds'),
        'ogg': os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res', 'raw'),
    }
    for d in dirs.values():
        os.makedirs(d, exist_ok=True)
    for i, (src, (oid, rt, wet)) in enumerate(JOBS.items()):
        # adhans are alarm sounds: mastered loud (-10 dBFS RMS); children softer (-12).
        out = process(os.path.join(raw, src), rt, wet, seed=11 + i, target_db=-10.0 if oid.startswith('adhan') else -12.0)
        wav = os.path.join(tmp, oid + '.wav')
        sf.write(wav, out, SR, subtype='PCM_24')
        ff('-i', wav, '-ar', '44100', '-c:a', 'aac', '-b:a', '160k', os.path.join(dirs['m4a'], oid + '.m4a'))
        ff('-i', wav, '-t', '29.5', '-af', 'afade=t=out:st=28.5:d=1', '-ar', '44100', '-ac', '1', '-c:a', 'adpcm_ima_qt',
           os.path.join(dirs['caf'], oid + '.caf'))
        ff('-i', wav, '-ar', '44100', '-c:a', 'libvorbis', '-q:a', '5', os.path.join(dirs['ogg'], oid + '.ogg'))
        print(f'{oid}: {len(out) / SR:.1f}s ok')


if __name__ == '__main__':
    main(sys.argv[1])
