"""Genera el tret i la recàrrega de les armes basades en armes reals.

Cada so es munta amb trossos de les gravacions de `assets/Sounds/Guns/`:
canviats de to, retallats, filtrats i sobreposats, perquè cap arma no soni
igual que una altra. Es fa amb el Python de Blender, que ja porta numpy i `aud`
(llegeix MP3). Sortida: `assets/Sounds/Guns/Reals/<arma>_{shot,reload}.wav`,
PCM mono de 16 bits a 44,1 kHz.

    blender -b --factory-startup --python tools/make_weapon_sounds.py
"""
import wave
from pathlib import Path

import aud
import numpy as np

GUNS = Path(__file__).resolve().parent.parent / "assets" / "Sounds" / "Guns"
OUT = GUNS / "Reals"
RATE = 44100
PEAK = 0.89

# Tros útil de cada gravació, en segons: (fitxer, inici, final).
CLIPS = {
    "9mm": ("9mm_shot", 0.175, 1.40),
    "rifle": ("powerfull_rifle_shot", 0.085, 1.30),
    "lever_shot": ("lever_action_shot", 0.150, 0.52),
    "lever_work": ("lever_action_shot", 0.56, 1.10),
    "shotgun": ("shotgun_shot", 0.070, 1.40),
    "slug": ("shotgun_shot_with_rack_before", 0.835, 1.60),
    "electro": ("electro_sniper", 0.060, 0.50),
    "bolt_open": ("gun_cocking", 0.63, 0.80),
    "bolt_close": ("gun_cocking", 1.08, 1.32),
    "mag_out": ("reload_rifle", 0.36, 0.60),
    "mag_in": ("reload_rifle", 0.66, 0.98),
    "rack_back": ("shotgun_rack", 0.05, 0.25),
    "rack_fwd": ("shotgun_rack", 0.30, 0.53),
    "cyl_open": ("revolver_reload", 0.14, 0.50),
    "rounds": ("revolver_reload", 0.50, 1.55),
    "cyl_spin": ("revolver_reload", 1.60, 2.30),
    "cyl_close": ("revolver_reload", 2.85, 3.25),
}

# Capes: (tros, segon on entra, to, volum, tall de greus/aguts en Hz o 0, durada màxima o 0).
SHOTS = {
    "glock_17": [("9mm", 0, 1.10, 1.0, 0, 0.75)],
    "colt_1911": [("9mm", 0, 0.82, 1.0, 6500, 1.0), ("shotgun", 0, 1.30, 0.25, 900, 0.4)],
    "colt_python": [("lever_shot", 0, 0.86, 0.9, 0, 0), ("rifle", 0, 0.92, 0.6, 5000, 1.1)],
    "uzi": [("9mm", 0, 1.26, 1.0, 7500, 0.34), ("bolt_close", 0.045, 1.5, 0.22, 0, 0.1)],
    "mp5": [("9mm", 0, 1.00, 0.9, 4200, 0.36), ("rifle", 0, 1.55, 0.35, 0, 0.2)],
    "ak47": [("rifle", 0, 0.96, 1.0, 0, 0.55), ("slug", 0, 1.15, 0.30, 1800, 0.35)],
    "m4a1": [("rifle", 0, 1.24, 1.0, 0, 0.45), ("9mm", 0, 1.45, 0.35, 0, 0.3)],
    "cetme_c": [("rifle", 0, 0.82, 1.0, 0, 0.70), ("shotgun", 0, 1.05, 0.40, 1400, 0.5)],
    "mauser_m43": [("rifle", 0, 0.72, 1.0, 0, 1.4), ("slug", 0, 0.85, 0.40, 1500, 0.8),
                   ("bolt_open", 0.52, 0.95, 0.30, 0, 0), ("bolt_close", 0.78, 0.95, 0.34, 0, 0)],
    "dragunov_svd": [("rifle", 0, 0.88, 1.0, 0, 1.2), ("lever_shot", 0, 0.70, 0.45, 0, 0)],
    "winchester_94": [("lever_shot", 0, 0.94, 1.0, 0, 0), ("rifle", 0, 1.05, 0.45, 4000, 0.9),
                      ("lever_work", 0.36, 1.12, 0.60, 0, 0)],
    "remington_870": [("slug", 0, 0.92, 1.0, 0, 0.9), ("shotgun", 0, 0.88, 0.50, 2500, 0.9),
                      ("rack_back", 0.42, 0.90, 0.34, 0, 0), ("rack_fwd", 0.64, 0.90, 0.38, 0, 0)],
}

RELOADS = {
    "glock_17": [("mag_out", 0, 1.22, 0.7, 0, 0), ("mag_in", 0.55, 1.18, 0.9, 0, 0), ("bolt_close", 1.00, 1.25, 0.8, 0, 0)],
    "colt_1911": [("mag_out", 0, 0.95, 0.7, 0, 0), ("mag_in", 0.62, 0.90, 0.9, 0, 0), ("bolt_close", 1.15, 0.95, 0.9, 0, 0)],
    "colt_python": [("cyl_open", 0, 1.05, 0.8, 0, 0), ("rounds", 0.45, 0.95, 0.8, 0, 0), ("cyl_spin", 1.55, 1.0, 0.5, 0, 0),
                    ("cyl_close", 2.10, 1.05, 0.9, 0, 0)],
    "uzi": [("mag_out", 0, 1.10, 0.8, 0, 0), ("mag_in", 0.75, 1.05, 1.0, 0, 0), ("bolt_open", 1.35, 0.80, 0.8, 0, 0)],
    "mp5": [("bolt_open", 0, 1.15, 0.7, 0, 0), ("mag_out", 0.35, 1.05, 0.7, 0, 0), ("mag_in", 1.00, 1.10, 0.9, 0, 0),
            ("bolt_close", 1.55, 1.10, 1.0, 0, 0)],
    "ak47": [("mag_out", 0, 0.80, 0.9, 0, 0), ("mag_in", 0.90, 0.82, 1.0, 0, 0), ("rack_back", 1.55, 0.85, 0.6, 0, 0),
             ("rack_fwd", 1.80, 0.85, 0.7, 0, 0)],
    "m4a1": [("mag_out", 0, 1.00, 0.8, 0, 0), ("mag_in", 0.85, 1.00, 1.0, 0, 0), ("bolt_close", 1.50, 1.05, 0.8, 0, 0)],
    "cetme_c": [("mag_out", 0, 0.75, 0.9, 0, 0), ("mag_in", 1.00, 0.76, 1.0, 0, 0), ("bolt_open", 1.75, 0.80, 0.8, 0, 0),
                ("bolt_close", 2.00, 0.85, 0.9, 0, 0)],
    "mauser_m43": [("bolt_open", 0, 0.88, 0.8, 0, 0), ("lever_work", 0.50, 0.80, 0.7, 5000, 0), ("mag_in", 1.45, 1.25, 0.6, 0, 0),
                   ("bolt_close", 2.10, 0.85, 0.9, 0, 0)],
    "dragunov_svd": [("mag_out", 0, 0.88, 0.9, 0, 0), ("mag_in", 1.00, 0.92, 1.0, 0, 0), ("rack_back", 1.75, 1.0, 0.6, 0, 0),
                     ("rack_fwd", 1.98, 1.0, 0.7, 0, 0)],
    "winchester_94": [("bolt_open", 0.38 * k, 1.35 + 0.04 * (k % 3), 0.45, 0, 0) for k in range(5)]
    + [("lever_work", 1.95, 1.0, 0.9, 0, 0)],
    "remington_870": [("mag_in", 0.42 * k, 1.35 + 0.05 * (k % 3), 0.55, 0, 0.2) for k in range(5)]
    + [("rack_back", 2.15, 0.95, 0.8, 0, 0), ("rack_fwd", 2.36, 0.95, 0.9, 0, 0)],
}

_cache = {}


def clip(name):
    if name not in _cache:
        file, start, end = CLIPS[name]
        sound = aud.Sound.file(str(GUNS / (file + ".mp3")))
        rate = sound.specs[0]
        data = sound.data().mean(axis=1)[int(start * rate):int(end * rate)]
        n = int(len(data) * RATE / rate)
        data = np.interp(np.linspace(0, len(data) - 1, n), np.arange(len(data)), data)
        _cache[name] = data / np.abs(data).max()
    return _cache[name]


def lowpass(x, hz):
    f = np.fft.rfftfreq(len(x), 1.0 / RATE)
    return np.fft.irfft(np.fft.rfft(x) / (1.0 + (f / hz) ** 4), len(x))


def layer(name, pitch, gain, cut, length):
    x = clip(name)
    x = np.interp(np.arange(0, len(x) - 1, pitch), np.arange(len(x)), x)
    if cut:
        x = lowpass(x, cut)
        x /= np.abs(x).max()
    if length:
        x = x[:int(length * RATE)]
    # Entrada de mig mil·lisegon i cua que s'apaga: cap tall no fa clic.
    a, z = 24, max(64, int(len(x) * 0.45))
    env = np.ones(len(x))
    env[:a] = np.linspace(0, 1, a)
    env[-z:] *= np.cos(np.linspace(0, np.pi / 2, z)) ** 2
    return x * env * gain


def render(layers, path, drive):
    parts = [(int(t * RATE), layer(n, p, g, c, d)) for n, t, p, g, c, d in layers]
    out = np.zeros(max(i + len(x) for i, x in parts))
    for i, x in parts:
        out[i:i + len(x)] += x
    out = np.tanh(out * drive)
    out *= PEAK / np.abs(out).max()
    with wave.open(str(path), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((out * 32767).astype("<i2").tobytes())
    print("[so] %s %.2f s" % (path.name, len(out) / RATE))


OUT.mkdir(exist_ok=True)
for arma, capes in SHOTS.items():
    render(capes, OUT / (arma + "_shot.wav"), 1.6)
for arma, capes in RELOADS.items():
    render(capes, OUT / (arma + "_reload.wav"), 1.0)
