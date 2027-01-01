"""Short chat sounds (send, receive, typing), synthesized here so nobody
holds rights to them. Writes 16-bit mono WAVs, then m4a for listening.

    python3 tool/chat_sounds/make_chat_sounds.py <out dir>
"""
import os
import subprocess
import sys
import wave

import numpy as np

R = 44100


def t(sec):
    return np.arange(int(R * sec)) / R


def env(n, attack=0.004, decay=0.08):
    x = np.arange(n) / R
    a = np.clip(x / attack, 0, 1)
    return a * np.exp(-x / decay)


def sine_sweep(f0, f1, sec, curve=2.0):
    x = t(sec)
    f = f0 + (f1 - f0) * (x / sec) ** curve
    return np.sin(2 * np.pi * np.cumsum(f) / R)


def tone(f, sec, decay, partials=((1, 1.0),), attack=0.003):
    x = t(sec)
    s = sum(a * np.sin(2 * np.pi * f * k * x) for k, a in partials)
    return s * env(len(x), attack, decay)


def noise(sec, seed=1):
    return np.random.default_rng(seed).standard_normal(int(R * sec))


def lowpass(x, cutoff):
    # one-pole, run twice
    a = np.exp(-2 * np.pi * cutoff / R)
    for _ in range(2):
        y = np.empty_like(x)
        acc = 0.0
        for i, v in enumerate(x):
            acc = (1 - a) * v + a * acc
            y[i] = acc
        x = y
    return x


def bandish(x, lo, hi):
    return lowpass(x, hi) - lowpass(x, lo)


def place(parts, total):
    out = np.zeros(int(R * total))
    for start, sig in parts:
        i = int(R * start)
        n = min(len(sig), len(out) - i)
        out[i:i + n] += sig[:n]
    return out


# --- send -----------------------------------------------------------------
def send_whoosh():
    sec = 0.28
    n = noise(sec, 3)
    x = t(sec)
    # rising band of air
    lo = bandish(n, 900, 2600) * np.sin(np.pi * x / sec) ** 2
    lo += 0.25 * sine_sweep(500, 1400, sec) * np.sin(np.pi * x / sec) ** 3
    return lo


def send_pop():
    sec = 0.12
    s = sine_sweep(380, 900, sec, 0.6) * env(int(R * sec), 0.002, 0.035)
    return s


def send_tick():
    return tone(1760, 0.14, 0.03, ((1, 1), (2.76, 0.25)))


def send_swoop():
    sec = 0.18
    s = sine_sweep(600, 1500, sec, 1.5) * env(int(R * sec), 0.01, 0.06)
    return s + 0.3 * tone(1500, sec, 0.05)


# --- receive --------------------------------------------------------------
def recv_didum():
    a = tone(1318.5, 0.35, 0.09, ((1, 1), (3, 0.08)))
    b = tone(987.8, 0.5, 0.16, ((1, 1), (3, 0.08)))
    return place([(0, a), (0.11, b)], 0.62)


def recv_wood():
    sec = 0.2
    body = tone(620, sec, 0.028, ((1, 1), (2.3, 0.4), (4.1, 0.15)), 0.001)
    click = bandish(noise(0.02, 5), 1500, 5000) * env(int(R * 0.02), 0.0005, 0.004)
    return place([(0, body), (0, 0.4 * click)], sec)


def recv_bell():
    return tone(1567.98, 0.7, 0.22, ((1, 1), (2.01, 0.3), (3.0, 0.1)))


def recv_bubble():
    a = sine_sweep(500, 1000, 0.09, 0.5) * env(int(R * 0.09), 0.002, 0.03)
    b = sine_sweep(700, 1300, 0.11, 0.5) * env(int(R * 0.11), 0.002, 0.04)
    return place([(0, a), (0.09, b)], 0.24)


# --- typing ---------------------------------------------------------------
def typing_soft():
    # one gentle note when "typing…" shows
    return 0.7 * tone(880, 0.3, 0.07, ((1, 1), (2, 0.15)))


def typing_keys():
    clicks = []
    rng = np.random.default_rng(9)
    at = 0.0
    for i in range(6):
        c = bandish(noise(0.03, 20 + i), 2000, 7000) * env(int(R * 0.03), 0.0005, 0.006)
        clicks.append((at, 0.6 * c))
        at += 0.11 + rng.uniform(0, 0.12)
    return place(clicks, at + 0.1)


def typing_dots():
    a = [(i * 0.16, 0.5 * tone(1046.5, 0.12, 0.03)) for i in range(3)]
    return place(a, 0.6)


# --- drop: the + button tears off the edge ---------------------------------
def drop_plip():
    a = sine_sweep(440, 1270, 0.13, 1.6) * env(int(R * 0.13), 0.003, 0.045)
    b = sine_sweep(760, 1780, 0.09, 1.4) * env(int(R * 0.09), 0.002, 0.025)
    return place([(0, a), (0.085, 0.35 * b)], 0.22)


# --- drop-land: it melts into the edge; each a drop, unlike "drop" ----------
def bubble(f0, f1, sec, decay):
    # a drop under water: the tone stays, then bends up as it closes
    return sine_sweep(f0, f1, sec, 3) * env(int(R * sec), 0.002, decay)


def land_double():
    # two small drops one after the other, the second lower: "plip-plop"
    return place([(0, 0.7 * bubble(1250, 1700, 0.07, 0.018)),
                  (0.085, bubble(780, 1150, 0.12, 0.03))], 0.24)


def land_cave():
    # a drop falling in a cave: the tick of the water, the drop, two echoes
    tick = bandish(noise(0.01, 7), 2000, 6000) * env(int(R * 0.01), 0.0005, 0.002)
    tick /= np.abs(tick).max()
    one = place([(0, 0.25 * tick), (0.018, bubble(980, 1500, 0.13, 0.032))], 0.16)
    return place([(0, one), (0.13, 0.3 * one), (0.26, 0.1 * one)], 0.45)


def land_splash():
    # a small splash: a breath of water and tiny bubbles in it
    sec = 0.3
    water = bandish(noise(sec, 11), 700, 3200) * env(int(R * sec), 0.012, 0.06)
    water /= np.abs(water).max()
    parts = [(0, 0.6 * water)]
    for at, f in ((0.02, 700), (0.07, 1050), (0.12, 850)):
        b = sine_sweep(f, f * 1.25, 0.06) * env(int(R * 0.06), 0.003, 0.014)
        parts.append((at, 0.45 * b))
    return place(parts, 0.32)


def land_bubble():
    # one of the splash's bubbles alone, a little longer (Daniel: one drop,
    # no water noise)
    sec = 0.12
    return sine_sweep(1000, 1300, sec) * env(int(R * sec), 0.003, 0.022)


SOUNDS = {
    "send-1-whoosh": send_whoosh,
    "send-2-pop": send_pop,
    "send-3-tick": send_tick,
    "send-4-swoop": send_swoop,
    "receive-1-di-dum": recv_didum,
    "receive-2-wood": recv_wood,
    "receive-3-bell": recv_bell,
    "receive-4-bubble": recv_bubble,
    "typing-1-soft-note": typing_soft,
    "typing-2-keys": typing_keys,
    "typing-3-dots": typing_dots,
    "drop": drop_plip,
    "drop_land-1-double": land_double,
    "drop_land-2-cave": land_cave,
    "drop_land-3-splash": land_splash,
    "drop_land-4-bubble": land_bubble,
}


def write(path, x, peak=0.6):
    x = x / (np.abs(x).max() + 1e-9) * peak
    fade = int(R * 0.005)
    x[-fade:] *= np.linspace(1, 0, fade)
    data = (x * 32767).astype("<i2").tobytes()
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(R)
        w.writeframes(data)


def main(out, names):
    os.makedirs(out, exist_ok=True)
    for name, make in SOUNDS.items():
        if names and name not in names:
            continue
        wav = os.path.join(out, name + ".wav")
        write(wav, make())
        subprocess.run(["afconvert", "-f", "m4af", "-d", "aac", "-b", "128000",
                        wav, os.path.join(out, name + ".m4a")], check=True)
        print(name)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
