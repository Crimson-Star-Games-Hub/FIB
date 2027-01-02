#!/usr/bin/env python3
"""Genera els sons propis de la guerra de l'Ebre (`assets/Sounds/Ambiance/guerra/`).

Síntesi pura, sense llicència ni cap altre programa: PCM mono de 16 bits a 22.050 Hz.
  guerra_banya    banya de la Horda: dos tocs llargs, ronca i desafinada
  guerra_sirena   sirena de mà de la presa: puja, s'aguanta i cau
  guerra_xiulet   projectil de morter que baixa
  guardia_balisa  balisa de recollida de la Guàrdia: dos xiulets curts
  guerra_tambor   tambor de marxa: quatre cops secs que creixen (entrada d'onada)

Ús (des de `fib/`): python3 tools/make_war_sounds.py      i després `godot --import`.
"""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "Sounds" / "Ambiance" / "guerra"
RATE = 22050


def save(name, samples, level=0.85):
    top = max(abs(v) for v in samples) or 1.0
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / (name + ".wav")), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(b"".join(struct.pack("<h", int(v / top * level * 32767)) for v in samples))


def echo(samples, delay, gain, tail=1.2):
    """Ressò contra l'altra riba: còpies cada cop més fluixes i apagades."""
    step = int(delay * RATE)
    out = samples + [0.0] * int(tail * RATE)
    low = 0.0
    for i in range(step, len(out)):
        low += 0.25 * (out[i - step] - low)
        out[i] += low * gain
    return out


def horn():
    """Bufada: harmònics que s'obren amb la força de l'aire, i un batec lent perquè no surti neta."""
    rng = random.Random(4101)
    out, phase = [], 0.0
    for start, seconds, pitch in ((0.0, 1.5, 98.0), (1.75, 3.0, 110.0)):
        out += [0.0] * max(0, int(start * RATE) - len(out))
        for i in range(int(seconds * RATE)):
            t = i / RATE
            blow = min(1.0, t / 0.22) * min(1.0, (seconds - t) / 0.35)
            bend = pitch * (0.94 + 0.06 * min(1.0, t / 0.30)) * (1.0 + 0.006 * math.sin(tau(5.1, t)) + 0.004 * math.sin(tau(0.9, t)))
            phase += bend / RATE
            v = sum(math.sin(math.tau * phase * k) * (blow ** (0.6 + 0.35 * k)) / k ** 0.75 for k in range(1, 12))
            out.append(blow * (v + 0.18 * rng.uniform(-1, 1) * blow))
    return echo(out, 0.31, 0.42, 1.6)


def tau(hz, t):
    return math.tau * hz * t


def siren():
    """Disc perforat que es fa girar amb una maneta."""
    out, phase, seconds = [], 0.0, 7.5
    for i in range(int(seconds * RATE)):
        t = i / RATE
        spin = min(1.0, t / 2.4) ** 0.7 if t < 5.0 else max(0.0, 1.0 - (t - 5.0) / 2.5) ** 1.5
        spin *= 1.0 + 0.015 * math.sin(tau(2.2, t))
        phase += (70.0 + 440.0 * spin) / RATE
        saw = sum(math.sin(math.tau * phase * k) / k for k in (1, 2, 3, 4, 5, 7))
        out.append(saw * min(1.0, spin * 1.6))
    return echo(out, 0.27, 0.35, 1.2)


def whistle():
    """Cau de to i creix fins a l'impacte, que l'ha de tallar."""
    rng = random.Random(4103)
    out, phase, air, seconds = [], 0.0, 0.0, 2.2
    for i in range(int(seconds * RATE)):
        t = i / RATE
        k = t / seconds
        phase += (1750.0 - 1000.0 * k ** 1.5) / RATE
        air += 0.35 * (rng.uniform(-1, 1) - air)
        out.append((0.12 + 0.88 * k ** 2) * (math.sin(math.tau * phase) + 0.35 * math.sin(math.tau * phase * 2.01) + 0.9 * air))
    return out


def beacon():
    """Balisa de la Guàrdia: dos xiulets curts i un de més fi a sota."""
    out = []
    for i in range(int(0.9 * RATE)):
        t = i / RATE
        gate = sum(max(0.0, min(1.0, (t - a) * 90.0, (b - t) * 60.0)) for a, b in ((0.0, 0.11), (0.19, 0.42)))
        out.append(gate * (math.sin(tau(1870.0, t)) + 0.35 * math.sin(tau(2805.0, t))))
    return echo(out, 0.21, 0.22, 0.6)


def drum():
    """Quatre cops de tambor de marxa: pell ofegada i soroll de fusta, cada cop més fort."""
    rng = random.Random(4107)
    out = []
    for hit, level in enumerate((0.55, 0.75, 0.9, 1.0)):
        out += [0.0] * max(0, int(hit * 0.34 * RATE) - len(out))
        for i in range(int(0.3 * RATE)):
            t = i / RATE
            decay = math.exp(-t * 14.0)
            skin = math.sin(tau(82.0, t)) * decay + 0.5 * math.sin(tau(164.0, t)) * decay * decay
            knock = rng.uniform(-1, 1) * math.exp(-t * 40.0) * 0.5
            out.append(level * (skin + knock))
    return echo(out, 0.29, 0.3, 0.8)


if __name__ == "__main__":
    save("guerra_banya", horn())
    save("guerra_sirena", siren(), 0.7)
    save("guardia_balisa", beacon(), 0.6)
    save("guerra_xiulet", whistle(), 0.7)
    save("guerra_tambor", drum(), 0.8)
    print("Fet:", OUT)
