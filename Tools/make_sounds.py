"""Makes every sound of the pets from scratch: one soft instrument for each, a short tune for each mood. MIT.
Run: python3 Tools/make_sounds.py   (needs numpy, scipy and ffmpeg)"""
import subprocess, sys, os
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100
rng = np.random.default_rng(3)
def t(d): return np.arange(int(d * SR)) / SR
def low(x, f, n=2): return sosfilt(butter(n, f / (SR / 2), output='sos'), x)
def hz(note):
    names = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
    return 440 * 2 ** ((names[note[0]] + ('#' in note) - ('b' in note) - 9 + 12 * (int(note[-1]) - 4)) / 12)
def soft(x, attack):  # a round start and an end at zero
    n = int(attack * SR); x = x.copy(); x[:n] *= .5 - .5 * np.cos(np.linspace(0, np.pi, n))
    m = int(.08 * SR); x[-m:] *= .5 + .5 * np.cos(np.linspace(0, np.pi, m)); return x

# each instrument: a pure tone with a few quiet partials that die sooner than it does
def felt(f, d=1.3): x = t(d); return soft(sum(a * np.sin(2 * np.pi * f * k * x) * np.exp(-x * (3.2 + 2.2 * k)) for k, a in ((1, 1), (2, .28), (3, .08))), .008)
def drop(f, d=.4): x = t(d); return soft(np.sin(2 * np.pi * np.cumsum(f * (1 + .35 * (1 - np.exp(-x * 22)))) / SR) * np.exp(-x * 13), .009)
def hum(f, d=.5): x = t(d); return soft((np.sin(2 * np.pi * f * x + .25 * np.sin(2 * np.pi * 4.5 * x)) + .12 * np.sin(4 * np.pi * f * x)) * np.sin(np.pi * np.minimum(x / d, 1)) ** .7, .05)
def bowl(f, d=1.8): x = t(d); return soft(np.sin(2 * np.pi * f * x) * np.exp(-2.4 * x) + .22 * np.sin(2 * np.pi * f * 2.004 * x) * np.exp(-3.6 * x) + .07 * np.sin(2 * np.pi * f * 2.99 * x) * np.exp(-6 * x), .022)
def pizz(f, d=.5): x = t(d); return soft(sum(a * np.sin(2 * np.pi * f * k * x) * np.exp(-x * (11 + 6 * k)) for k, a in ((1, 1), (2, .4), (3, .12))), .006)
def wood(f, d=.6): x = t(d); return soft(np.sin(2 * np.pi * f * x) * np.exp(-9 * x) + .14 * np.sin(2 * np.pi * f * 3.93 * x) * np.exp(-32 * x), .006)

# a small warm room
_n = int(.7 * SR); ROOM = low(rng.normal(size=_n) * np.exp(-np.arange(_n) / SR * 8), 1800); ROOM /= np.sqrt((ROOM ** 2).sum())

def tune(play, notes, room=.22, top=3200, level=.10):
    """notes: (when, note, loudness). Every sound ends with the same loudness, and none is near the limit."""
    parts = [(int(at * SR), g * play(hz(n))) for at, n, g in notes]
    out = np.zeros(max(i + len(x) for i, x in parts) + int(.35 * SR))
    for i, x in parts: out[i:i + len(x)] += x
    out = low(out + room * fftconvolve(out, ROOM)[:len(out)], top)
    keep = np.nonzero(np.abs(out) > .004 * np.abs(out).max())[0][-1]; out = out[:keep]
    m = min(int(.15 * SR), len(out) // 3); out[-m:] *= np.linspace(1, 0, m) ** 2
    loud = np.sqrt((out[:int(.5 * SR)] ** 2).mean()); out *= level / loud
    return out * min(1, .5 / np.abs(out).max())

S = {}
def pet(name, play, happy, mad, love, poke, **k):
    for m, n in (('happy', happy), ('mad', mad), ('love', love), ('poke', poke)): S[f'{name}-{m}'] = tune(play, n, **k)
# a felt piano: calm and warm
pet('claudia', felt, [(0, 'D4', .8), (.13, 'A4', .8), (.26, 'F#4', 1)], [(0, 'F4', .9), (.2, 'D4', 1)], [(0, 'D4', .7), (.12, 'F#4', .7), (.24, 'A4', .8), (.4, 'D5', .8)], [(0, 'A4', .9), (.09, 'B4', .7)], room=.3, top=2600)
# drops of water
pet('whale', drop, [(0, 'E4', .8), (.11, 'G4', .9), (.22, 'C5', .9)], [(0, 'G4', .9), (.17, 'E4', .9), (.34, 'C4', 1)], [(0, 'C4', .7), (.09, 'E4', .8), (.18, 'G4', .8), (.27, 'C5', .8), (.42, 'G4', .6)], [(0, 'A4', 1)], room=.3, top=2600)
# a singing bowl: low and slow
pet('dragon', bowl, [(0, 'G3', 1), (.2, 'D4', .7)], [(0, 'Eb3', 1), (.26, 'D3', 1)], [(0, 'G3', .9), (.17, 'B3', .7), (.34, 'D4', .7), (.51, 'G4', .5)], [(0, 'D4', .9)], room=.35, top=2200)
# plucked strings on tiptoe
pet('imp', pizz, [(0, 'A4', .8), (.09, 'C5', .8), (.18, 'A4', .7), (.3, 'E5', .8)], [(0, 'C5', .9), (.11, 'B4', .9), (.22, 'Bb4', .9), (.35, 'A3', 1)], [(0, 'A4', .8), (.1, 'C5', .8), (.2, 'E5', .8), (.36, 'A4', .8)], [(0, 'E5', .8), (.07, 'F5', .7)], room=.2, top=3000)
# a small marimba
pet('pet', wood, [(0, 'C5', .8), (.1, 'E5', .9)], [(0, 'E4', .9), (.14, 'C4', 1)], [(0, 'C5', .7), (.09, 'E5', .8), (.18, 'G5', .8)], [(0, 'G4', 1)], room=.2, top=3000)
S['silent'] = np.zeros(int(.1 * SR))

if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else 'App/Sounds'
    os.makedirs(out, exist_ok=True)
    def write(x, *to): subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '1', '-i', '-', *to], input=(np.clip(x, -1, 1) * 32000).astype('<i2').tobytes(), check=True)
    for name, x in S.items(): write(x, '-c:a', 'pcm_s16le', f'{out}/{name}.caf')
    if len(sys.argv) > 2:  # a preview with all of them in a row
        gap = lambda d: np.zeros(int(d * SR))
        write(np.concatenate([p for c in ('claudia', 'whale', 'dragon', 'imp', 'pet') for p in [q for m in ('happy', 'mad', 'love', 'poke') for q in (S[f'{c}-{m}'], gap(.35))] + [gap(.8)]]), '-b:a', '192k', sys.argv[2])
