"""Makes every sound of the pets from scratch: a small made-up voice for each, and a few effects. MIT.
Run: python3 Tools/make_sounds.py   (needs numpy, scipy and ffmpeg)"""
import subprocess, sys, os
import numpy as np
from scipy.signal import lfilter, butter
SR = 44100
rng = np.random.default_rng(7)
VOWEL = {'a': (850, 1300, 2800), 'e': (520, 2000, 2800), 'i': (320, 2500, 3200), 'o': (500, 900, 2700), 'u': (350, 800, 2600), 'n': (280, 1100, 2400)}

def t(d): return np.arange(int(d * SR)) / SR
def env(n, a=.012, r=.05):
    e = np.ones(n); i, j = min(int(a * SR), n // 2), min(int(r * SR), n // 2)
    e[:i] = np.linspace(0, 1, i); e[n - j:] *= np.linspace(1, 0, j) ** 1.5
    return e
def low(x, f): return lfilter(*butter(2, f / (SR / 2)), x)
def high(x, f): return lfilter(*butter(2, f / (SR / 2), 'high'), x)

def syllable(v, f0, f1, d, size=1.0, breath=.04, rough=0.0):
    """One sung vowel. size makes the mouth smaller; the pitch goes from f0 to f1."""
    x = t(d); n = len(x)
    f = np.linspace(f0, f1, n) * (1 + .012 * np.sin(2 * np.pi * 6 * x)) * (1 + rough * lfilter([.02], [1, -.98], rng.normal(size=n)) * 3)
    ph = np.cumsum(f) / SR
    src = sum(np.sin(2 * np.pi * k * ph) / k ** 1.25 for k in range(1, 26) if k * max(f0, f1) < 9000) + breath * high(rng.normal(size=n), 1500)
    out = np.zeros(n)
    for F, g, bw in zip(VOWEL[v], (1, .55, .25), (110, 150, 220)):
        F = min(F * size, 9000); r = np.exp(-np.pi * bw / SR); w = 2 * np.pi * F / SR
        out += g * lfilter([1 - r], [1, -2 * r * np.cos(w), r * r], src)
    return out / (np.abs(out).max() + 1e-9) * env(n, .02, .06)

def bell(f, d=.7, g=1.0): x = t(d); return g * sum(a * np.sin(2 * np.pi * f * m * x) * np.exp(-x * k) for m, a, k in ((1, 1, 6), (2.76, .35, 11), (5.4, .12, 20)))
def bubble(f=500, d=.09): x = t(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + 1.6 * x / d)) / SR) * np.sin(np.pi * x / d) ** 1.2
def page(d=.32): n = len(t(d)); return high(rng.normal(size=n), 2500) * np.sin(np.pi * np.linspace(0, 1, n)) ** 2 * (0.6 + .4 * np.sin(np.linspace(0, 60, n)))
def growl(d=.7, f=62): x = t(d); return low(np.sign(np.sin(2 * np.pi * f * x + 2 * np.sin(2 * np.pi * 23 * x))) * (.6 + .4 * np.sin(2 * np.pi * 27 * x)), 420) * env(len(x), .08, .3)
def fire(d=.6): n = len(t(d)); return low(high(rng.normal(size=n), 300), 2600) * np.sin(np.pi * np.linspace(0, 1, n) ** .6) ** 1.5
def boing(f=240, d=.35): x = t(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + .5 * np.sin(2 * np.pi * 14 * x) * np.exp(-6 * x)) + 260 * x) / SR) * np.exp(-7 * x)
def whalesong(d=.9): x = t(d); return np.sin(2 * np.pi * np.cumsum(230 + 150 * np.sin(np.pi * x / d) ** 2 + 6 * np.sin(2 * np.pi * 7 * x)) / SR) * env(len(x), .15, .35)
def pluck(f, d=.45): x = t(d); return np.sin(2 * np.pi * f * x + 1.4 * np.exp(-12 * x) * np.sin(4 * np.pi * f * x)) * np.exp(-8 * x)

def mix(*parts, d=None):
    end = max(at + len(x) / SR for at, x, g in parts); out = np.zeros(int(end * SR) + 200)
    for at, x, g in parts: i = int(at * SR); out[i:i + len(x)] += g * x
    out = high(out, 90); out = np.tanh(1.3 * out / np.abs(out).max()) ; return .8 * out / np.abs(out).max() * env(len(out), .002, .03)

def say(notes, **k):
    """notes: (vowel, start pitch, end pitch, length, gap)"""
    out, at = [], 0
    for v, a, b, d, gap in notes: out.append((at, syllable(v, a, b, d, **k), 1)); at += d + gap
    return mix(*out)

L = dict(size=1.05, breath=.05); W = dict(size=1.28, breath=.03); D = dict(size=.95, breath=.12); I = dict(size=1.32, breath=.05); P = dict(size=1.6, breath=.02)
S = {
 # the lady with the book: calm, a page and warm bells
 'claudia-happy': mix((0, page(.28), .25), (.18, say([('a', 235, 262, .13, .03), ('a', 262, 300, .22, 0)], **L), 1), (.2, bell(784), .18), (.32, bell(1175), .15)),
 'claudia-mad': mix((0, say([('u', 290, 215, .34, .05)], **L), 1), (.36, page(.12), .5), (.45, low(rng.normal(size=int(.09 * SR)), 260) * env(int(.09 * SR), .002, .08), 2.6)),
 'claudia-love': mix((0, say([('u', 240, 250, .12, .02), ('u', 250, 330, .16, .01), ('u', 330, 290, .22, 0)], **L), 1), (.12, bell(659), .2), (.26, bell(988), .2), (.4, bell(1319), .18)),
 'claudia-poke': say([('a', 290, 400, .16, 0)], **L),
 # the whale: round and hungry, with bubbles
 'whale-happy': mix((0, bubble(420), .5), (.09, bubble(560), .5), (.16, say([('u', 380, 420, .11, .03), ('o', 430, 560, .24, 0)], **W), 1)),
 'whale-mad': mix((0, say([('u', 460, 400, .16, .02), ('u', 420, 270, .36, 0)], **W), 1), (.1, whalesong(.8), .35), (.62, bubble(260, .14), .5)),
 'whale-love': mix((0, say([('a', 430, 470, .1, .05), ('u', 450, 480, .1, .05), ('n', 480, 620, .3, 0)], **W), 1), *[(.3 + .09 * i, bubble(500 + 110 * i, .08), .4) for i in range(4)]),
 'whale-poke': mix((0, say([('u', 430, 640, .15, 0)], **W), 1), (.08, bubble(700, .07), .5)),
 # the dragon: low, slow, a rumble and crystal
 'dragon-happy': mix((0, say([('n', 200, 190, .22, .04), ('a', 205, 180, .3, 0)], **D), 1), (.1, bell(1568, .8), .14), (.2, bell(2093, .8), .1)),
 'dragon-mad': mix((0, growl(.85), .9), (.12, say([('u', 215, 150, .5, 0)], size=.95, breath=.12, rough=.25), .9), (.45, fire(.6), .45)),
 'dragon-love': mix((0, say([('n', 190, 235, .26, .03), ('u', 235, 205, .3, 0)], **D), 1), *[(.15 + .1 * i, bell(f, .8), .13) for i, f in enumerate((1319, 1568, 2093, 2637))]),
 'dragon-poke': mix((0, say([('e', 205, 270, .22, 0)], **D), 1), (.05, growl(.25, 80), .3)),
 # the imp: quick and cheeky, with a sting
 'imp-happy': mix((0, say([('e', 470, 500, .08, .035), ('e', 520, 550, .08, .035), ('e', 590, 520, .17, 0)], **I), 1), (.02, pluck(440), .2), (.14, pluck(554), .2), (.26, pluck(659), .2)),
 'imp-mad': mix((0, say([('i', 560, 380, .34, 0)], size=1.32, breath=.1, rough=.15), 1), (.12, pluck(311), .35), (.24, pluck(294), .35), (.36, pluck(277, .6), .4), (.3, fire(.35), .2)),
 'imp-love': mix((0, say([('u', 470, 520, .09, .06), ('a', 540, 480, .1, .04), ('a', 520, 610, .24, 0)], **I), 1), (.3, pluck(659), .2), (.4, pluck(880), .22)),
 'imp-poke': mix((0, say([('a', 560, 760, .14, 0)], **I), 1), (.02, boing(330, .2), .25)),
 # the drawn pets share one: tiny and bouncy
 'pet-happy': mix((0, boing(300, .2), .4), (.06, say([('u', 600, 760, .09, .03), ('i', 760, 900, .14, 0)], **P), 1)),
 'pet-mad': mix((0, say([('u', 700, 560, .12, .03), ('u', 620, 380, .3, 0)], **P), 1), (.1, boing(150, .4), .5)),
 'pet-love': mix((0, say([('i', 640, 700, .08, .03), ('i', 720, 800, .08, .03), ('u', 820, 960, .2, 0)], **P), 1), (.2, bell(1319), .2), (.32, bell(1760), .2)),
 'pet-poke': mix((0, boing(260, .32), .9), (.03, say([('u', 640, 900, .12, 0)], **P), .8)),
 'silent': np.zeros(int(.1 * SR)),
}
out = sys.argv[1] if len(sys.argv) > 1 else 'App/Sounds'
os.makedirs(out, exist_ok=True)
for name, x in S.items():
    pcm = (np.clip(x, -1, 1) * 32000).astype('<i2').tobytes()
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'pcm_s16le', f'{out}/{name}.caf'], input=pcm, check=True)
if len(sys.argv) > 2:  # a preview with all of them in a row
    gap = np.zeros(int(.45 * SR)); y = np.concatenate([np.concatenate([S[f'{c}-{m}'], gap]) for c in ('claudia', 'whale', 'dragon', 'imp', 'pet') for m in ('happy', 'mad', 'love', 'poke')])
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', '-b:a', '160k', sys.argv[2]], input=(y * 32000).astype('<i2').tobytes(), check=True)
for n, x in S.items():
    if x.any(): X = np.abs(np.fft.rfft(x)) ** 2; print(f'{n:14} {len(x)/SR:.2f}s rms {np.sqrt((x**2).mean()):.2f} centre {(X*np.fft.rfftfreq(len(x),1/SR)).sum()/X.sum():.0f}Hz nan={np.isnan(x).any()}')
