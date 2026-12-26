#!/usr/bin/env python3
"""Genera els bucles de so propis de la identitat sonora d'El Raso.

Tots els sons són PCM mono 16 bits a 22.050 Hz, en bucle perfecte (amb
creuament suau de la cua cap a l'inici) i sense dependències externes:
  - hub_neon_hum.wav     brunzit elèctric del neó del MOTEL
  - hub_market_chatter.wav xerrameca de fons del mercat
  - hub_radio_window.wav ràdio vella que fuig d'una finestra
  - hub_wind_wires.wav   vent xiulant entre els cables del poble
  - hub_birds.wav        ocells del matí a la plaça

Ús: python fib/tools/make_hub_sounds.py
"""
from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent / "assets" / "Sounds" / "Ambiance" / "hub"
RATE = 22050
TAU = math.tau


def write_loop(name: str, samples: list[float], crossfade: float = 0.25) -> None:
    """Desa el so amb un creuament cua→inici perquè el bucle no faci clic."""
    ROOT.mkdir(parents=True, exist_ok=True)
    n = len(samples)
    fade = max(1, int(crossfade * RATE))
    frames = n - fade
    out = bytearray()
    for i in range(frames):
        v = samples[i]
        if i < fade:
            t = float(i) / float(fade)
            v = samples[frames + i] * (1.0 - t) + samples[i] * t
        v = max(-1.0, min(1.0, v))
        out += struct.pack("<h", int(v * 32767.0))
    path = ROOT / name
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(bytes(out))
    print("GEN", path, len(out), "bytes", round(frames / RATE, 2), "s")


def neon_hum(seconds: float = 2.4) -> list[float]:
    n = int(seconds * RATE)
    out = []
    for i in range(n):
        t = float(i) / RATE
        # 60 Hz de xarxa + harmònics del ballast i un batec suau de 2 Hz.
        buzz = 0.44 * math.sin(TAU * 60.0 * t)
        buzz += 0.22 * math.sin(TAU * 120.0 * t + 0.4)
        buzz += 0.12 * math.sin(TAU * 180.0 * t + 1.1)
        buzz += 0.08 * math.sin(TAU * 300.0 * t + 2.0) * (0.6 + 0.4 * math.sin(TAU * 2.0 * t))
        crackle = 0.04 * math.sin(TAU * 2400.0 * t) * max(0.0, math.sin(TAU * 0.5 * t)) ** 8
        out.append(0.32 * (buzz + crackle))
    return out


def market_chatter(seconds: float = 4.4) -> list[float]:
    rng = random.Random(4211)
    n = int(seconds * RATE)
    out = [0.0] * n
    # Diverses veus simultànies: síl·labes/formants amb envoltant i pausa.
    voices = 5
    for v in range(voices):
        f0 = 105.0 + v * 19.0 + rng.random() * 14.0
        pos = int(rng.random() * 0.5 * RATE)
        while pos < n:
            dur = rng.uniform(0.09, 0.24)
            gap = rng.uniform(0.05, 0.22)
            f = f0 * rng.uniform(0.9, 1.15)
            f1 = rng.uniform(450.0, 900.0)
            f2 = rng.uniform(1100.0, 2200.0)
            length = int(dur * RATE)
            phase = rng.random() * TAU
            amp = rng.uniform(0.14, 0.28)
            for k in range(length):
                tt = float(k) / RATE
                x = float(k) / max(1, length - 1)
                env = math.sin(math.pi * x) ** 0.7
                glottal = (
                    math.sin(TAU * f * tt + phase)
                    + 0.42 * math.sin(TAU * f * 2.0 * tt + phase * 1.7)
                    + 0.20 * math.sin(TAU * f * 3.0 * tt + 0.3)
                )
                form = 0.55 * math.sin(TAU * f1 * tt) + 0.25 * math.sin(TAU * f2 * tt)
                sample = (glottal * 0.55 + form * 0.25) * env * amp
                idx = pos + k
                if idx < n:
                    out[idx] += sample
            pos += length + int(gap * RATE)
    # Remor de fons del mercat (gent movent-se, caixes, papers).
    low = 0.0
    for i in range(n):
        white = rng.uniform(-1.0, 1.0)
        low += 0.03 * (white - low)
        out[i] += low * 0.35 + white * 0.015
    peak = max(1e-6, max(abs(x) for x in out))
    return [x / peak * 0.62 for x in out]


def radio_window(seconds: float = 5.2) -> list[float]:
    rng = random.Random(7331)
    n = int(seconds * RATE)
    out = [0.0] * n
    # Melodia nostàlgica de válvules amb vibrato i banda estreta d'AM.
    notes = [
        (392.0, 0.45), (493.88, 0.35), (587.33, 0.55), (493.88, 0.35),
        (440.0, 0.5), (349.23, 0.45), (392.0, 0.7), (0.0, 0.3),
        (523.25, 0.4), (587.33, 0.4), (493.88, 0.45), (440.0, 0.65),
    ]
    tpos = 0.0
    for freq, dur in notes:
        start = int(tpos * RATE)
        length = int(dur * RATE)
        if freq > 0.0:
            for k in range(length):
                idx = start + k
                if idx >= n:
                    break
                t = float(k) / RATE
                x = float(k) / max(1, length - 1)
                env = min(1.0, x * 12.0) * min(1.0, (1.0 - x) * 8.0)
                vib = 1.0 + 0.006 * math.sin(TAU * 5.2 * t)
                tone = math.sin(TAU * freq * vib * t)
                tone += 0.28 * math.sin(TAU * freq * 2.0 * t)
                tone += 0.12 * math.sin(TAU * freq * 3.0 * t)
                carrier = 1.0 + 0.25 * math.sin(TAU * 1.7 * t)
                out[idx] += tone * env * carrier * 0.24
        tpos += dur
    # Soroll de ràdio vella amb cruixits i caiguda de senyal.
    low = 0.0
    for i in range(n):
        t = float(i) / RATE
        white = rng.uniform(-1.0, 1.0)
        low += 0.18 * (white - low)
        static = (white - low) * 0.035
        if rng.random() < 0.0008:
            static += rng.uniform(-0.3, 0.3)
        fade = 0.65 + 0.35 * math.sin(TAU * 0.19 * t + 1.0)
        out[i] = out[i] * fade + static
    return out


def wind_wires(seconds: float = 4.2) -> list[float]:
    rng = random.Random(9187)
    n = int(seconds * RATE)
    out = []
    low = 0.0
    low2 = 0.0
    for i in range(n):
        t = float(i) / RATE
        white = rng.uniform(-1.0, 1.0)
        low += 0.025 * (white - low)
        low2 += 0.11 * (low - low2)
        gust = 0.55 + 0.25 * math.sin(TAU * t / seconds * 2.0) + 0.12 * math.sin(TAU * t / seconds * 5.0 + 1.3)
        whistle_f = 510.0 + 90.0 * math.sin(TAU * t / seconds * 3.0 + 0.4)
        whistle = math.sin(TAU * whistle_f * t) * 0.045 * gust
        wire = math.sin(TAU * 118.0 * t) * 0.025 * (0.5 + 0.5 * math.sin(TAU * t / seconds * 4.0))
        out.append((low2 * 2.2 + low * 0.8 + whistle + wire) * gust * 0.55)
    return out


def birds(seconds: float = 5.4) -> list[float]:
    rng = random.Random(5501)
    n = int(seconds * RATE)
    out = [0.0] * n
    # Dues espècies: refilats curts ràpids i un cant més llarg amb dos tons.
    bursts = [
        (0.25, 0.10, 2900.0, 3800.0), (0.55, 0.08, 3200.0, 2700.0),
        (1.15, 0.16, 2300.0, 3100.0), (1.55, 0.09, 3500.0, 2900.0),
        (2.25, 0.12, 2800.0, 4000.0), (2.45, 0.08, 3900.0, 3000.0),
        (3.05, 0.18, 2100.0, 2900.0), (3.55, 0.09, 3300.0, 2600.0),
        (4.1, 0.13, 3000.0, 4200.0), (4.7, 0.10, 2600.0, 3400.0),
    ]
    for start, dur, f0, f1 in bursts:
        st = int((start + rng.uniform(-0.04, 0.04)) * RATE)
        length = int(dur * RATE)
        for k in range(length):
            idx = st + k
            if idx < 0 or idx >= n:
                continue
            x = float(k) / max(1, length - 1)
            f = f0 + (f1 - f0) * x
            t = float(k) / RATE
            env = math.sin(math.pi * x) ** 0.8 * (1.0 - 0.25 * x)
            chirp = math.sin(TAU * f * t) + 0.30 * math.sin(TAU * f * 2.0 * t)
            chirp += 0.12 * math.sin(TAU * f * 3.0 * t)
            out[idx] += chirp * env * rng.uniform(0.10, 0.17)
    # Vent suau del fullatge de fons.
    low = 0.0
    for i in range(n):
        white = rng.uniform(-1.0, 1.0)
        low += 0.02 * (white - low)
        out[i] += low * 0.35
    return out


def main() -> None:
    write_loop("hub_neon_hum.wav", neon_hum(), 0.15)
    write_loop("hub_market_chatter.wav", market_chatter(), 0.35)
    write_loop("hub_radio_window.wav", radio_window(), 0.25)
    write_loop("hub_wind_wires.wav", wind_wires(), 0.3)
    write_loop("hub_birds.wav", birds(), 0.3)


if __name__ == "__main__":
    main()
