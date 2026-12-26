#!/usr/bin/env python3
"""Genera el so realista dels salts del jugador a partir de foley CC0 existent.

Substitueix el clip retro de 8 bits del pack `500-game-sound-effects` (s30)
per un enlairament compost amb gravacions reals del mateix pack CC0:
  - botí que empeny el terra (`boots_leather_step_..._s32.wav`),
  - roba i equip que es mouen (`cloth_heavy_..._s35.wav` i un pessic d'`armor_..._s35.wav`),
  - un bufit molt suau d'esforç (`breath_..._s27.wav`, filtrat i baixat de to),
  - i una capa de fregament pròpia de cada superfície (pedra, formigó, fusta,
    metall, catifa, sorra, grava, herba) extreta dels passos CC0 del pack.

Cada capa es normalitza pel seu RMS abans de barrejar-la perquè totes les
superfícies tinguin una textura pròpia audible i el conjunt quedi equilibrat
(lluny del «bump» greu i del xiulet retro).

Sortida: `fib/assets/Sounds/Movement/jump_<superfície>.wav`, PCM mono 16 bits
a 48 kHz. Els fitxers font són CC0 (vegeu LICENSES.txt del pack).

Ús: python fib/tools/make_movement_sounds.py
"""
from __future__ import annotations

import math
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
SFX_ROOT = ROOT / "assets" / "Production" / "500-game-sound-effects"
OUT_ROOT = ROOT / "assets" / "Sounds" / "Movement"
RATE = 48000
TARGET_RMS = 0.115
MAX_PEAK = 0.78

SOURCES = {
    "boot": SFX_ROOT / "02_footsteps" / "boots_leather_step_48kHz_16bit_0.43s_01_s32.wav",
    "cloth": SFX_ROOT / "03_movement_cloth_gear" / "cloth_heavy_48kHz_16bit_0.37s_01_s35.wav",
    "gear": SFX_ROOT / "03_movement_cloth_gear" / "armor_48kHz_16bit_0.45s_01_s35.wav",
    "breath": SFX_ROOT / "09_human_nonverbal" / "breath_48kHz_16bit_4.27s_01_s27.wav",
}

# Cada superfície té el seu clip de pas CC0, un retall propi i un pes dins la
# barreja (nivell RMS relatiu al botí). Així el salt sona diferent a cada terra.
SURFACES = {
    "concrete": {
        "file": SFX_ROOT / "02_footsteps" / "concrete_48kHz_16bit_0.11s_01_s12.wav",
        "start": 0.0, "end": 0.08, "pitch": 0.82, "level": 0.34, "lowpass": 2600.0, "highpass": 90.0,
    },
    "stone": {
        "file": SFX_ROOT / "02_footsteps" / "stone_48kHz_16bit_0.29s_01_s31.wav",
        "start": 0.03, "end": 0.21, "pitch": 0.86, "level": 0.52, "lowpass": 4200.0, "highpass": 110.0,
    },
    "wood": {
        "file": SFX_ROOT / "02_footsteps" / "wood_48kHz_16bit_0.25s_01_s12.wav",
        "start": 0.0, "end": 0.11, "pitch": 0.80, "level": 0.36, "lowpass": 3000.0, "highpass": 90.0,
    },
    "metal": {
        "file": SFX_ROOT / "02_footsteps" / "hard_footstep_48kHz_16bit_0.49s_02_s27.wav",
        "start": 0.08, "end": 0.30, "pitch": 0.84, "level": 0.42, "lowpass": 4600.0, "highpass": 120.0,
    },
    "carpet": {
        "file": SFX_ROOT / "02_footsteps" / "carpet_48kHz_16bit_0.14s_01_s12.wav",
        "start": 0.0, "end": 0.08, "pitch": 0.78, "level": 0.28, "lowpass": 1900.0, "highpass": 90.0,
    },
    "sand": {
        "file": SFX_ROOT / "02_footsteps" / "sand_48kHz_16bit_0.3s_03_s03.wav",
        "start": 0.0, "end": 0.24, "pitch": 0.88, "level": 0.50, "lowpass": 5200.0, "highpass": 140.0,
    },
    "gravel": {
        "file": SFX_ROOT / "02_footsteps" / "gravel_48kHz_16bit_0.7s_01_s31.wav",
        "start": 0.0, "end": 0.26, "pitch": 0.90, "level": 0.56, "lowpass": 5600.0, "highpass": 140.0,
    },
    "grass": {
        "file": SFX_ROOT / "02_footsteps" / "grass_48kHz_16bit_0.67s_02_s12.wav",
        "start": 0.0, "end": 0.20, "pitch": 0.88, "level": 0.44, "lowpass": 4600.0, "highpass": 120.0,
    },
}


def load_mono(path: Path) -> np.ndarray:
    """Llegeix un WAV PCM 16 bits i el retorna com a mono float32 a 48 kHz."""
    with wave.open(str(path), "rb") as wav:
        channels = wav.getnchannels()
        rate = wav.getframerate()
        frames = wav.readframes(wav.getnframes())
    data = np.frombuffer(frames, dtype="<i2").astype(np.float32) / 32768.0
    if channels > 1:
        data = data.reshape(-1, channels).mean(axis=1)
    if rate != RATE:
        data = pitch_shift(data, rate / float(RATE))
    return data


def pitch_shift(samples: np.ndarray, pitch: float) -> np.ndarray:
    """Canvia el to i la durada (pitch > 1 = més agut i curt)."""
    if abs(pitch - 1.0) < 1e-4:
        return samples.copy()
    length = max(1, int(round(len(samples) / pitch)))
    old_x = np.linspace(0.0, len(samples) - 1, length)
    return np.interp(old_x, np.arange(len(samples)), samples).astype(np.float32)


def clip(samples: np.ndarray, start: float, end: float) -> np.ndarray:
    a = max(0, int(round(start * RATE)))
    b = min(len(samples), int(round(end * RATE)))
    return samples[a:b].copy()


def fade_in(samples: np.ndarray, seconds: float) -> np.ndarray:
    n = min(len(samples), max(1, int(round(seconds * RATE))))
    ramp = 0.5 - 0.5 * np.cos(np.linspace(0.0, math.pi, n))
    samples[:n] *= ramp.astype(np.float32)
    return samples


def fade_out(samples: np.ndarray, seconds: float) -> np.ndarray:
    n = min(len(samples), max(1, int(round(seconds * RATE))))
    ramp = 0.5 + 0.5 * np.cos(np.linspace(0.0, math.pi, n))
    samples[-n:] *= ramp.astype(np.float32)
    return samples


def eq(samples: np.ndarray, *, lowpass: float | None = None, highpass: float | None = None,
       shelf_hz: float | None = None, shelf_db: float = 0.0, order: float = 2.0) -> np.ndarray:
    """EQ zero-phase per FFT: passa-baix, passa-alt i prestatge agut suau."""
    n = len(samples)
    size = 1 << (n - 1).bit_length()
    size *= 2
    spectrum = np.fft.rfft(samples, n=size)
    freqs = np.fft.rfftfreq(size, d=1.0 / RATE)
    response = np.ones_like(freqs)
    if lowpass is not None:
        response *= 1.0 / np.sqrt(1.0 + (freqs / lowpass) ** (2.0 * order))
    if highpass is not None:
        response *= (freqs / highpass) ** order / np.sqrt(1.0 + (freqs / highpass) ** (2.0 * order))
    if shelf_hz is not None and abs(shelf_db) > 0.01:
        gain = 10.0 ** (shelf_db / 20.0)
        x = (freqs / shelf_hz) ** 2
        response *= 1.0 + (gain - 1.0) * x / (1.0 + x)
    filtered = np.fft.irfft(spectrum * response, n=size)[:n]
    return filtered.astype(np.float32)


def rms(samples: np.ndarray) -> float:
    return float(np.sqrt(np.mean(samples.astype(np.float64) ** 2)))


def prepare(samples: np.ndarray, *, start: float, end: float, pitch: float = 1.0,
            level: float = 1.0, lowpass: float | None = None, highpass: float | None = None,
            shelf_hz: float | None = None, shelf_db: float = 0.0,
            fade_in_s: float = 0.004, fade_out_s: float = 0.06) -> np.ndarray:
    """Retalla, canvia el to, filtra, ajusta el RMS i aplica fades."""
    out = clip(samples, start, end)
    out = pitch_shift(out, pitch)
    out = eq(out, lowpass=lowpass, highpass=highpass, shelf_hz=shelf_hz, shelf_db=shelf_db)
    out = fade_in(out, fade_in_s)
    out = fade_out(out, min(fade_out_s, len(out) / RATE * 0.6))
    current = rms(out)
    if current > 1e-6:
        out = out * (level / current)
    return out.astype(np.float32)


def mix_into(buffer: np.ndarray, layer: np.ndarray, start_seconds: float) -> None:
    start = max(0, int(round(start_seconds * RATE)))
    end = min(len(buffer), start + len(layer))
    if end <= start:
        return
    buffer[start:end] += layer[: end - start]


def build_jump(surface: str, sources: dict[str, np.ndarray]) -> np.ndarray:
    spec = SURFACES[surface]
    surface_raw = load_mono(spec["file"])
    layers: list[tuple[np.ndarray, float]] = []

    # 1. Botí que empeny i es desenganxa del terra (nivell de referència = 1.0).
    boot = prepare(sources["boot"], start=0.005, end=0.25, pitch=0.92, level=1.0,
                   lowpass=6000.0, highpass=300.0, shelf_hz=800.0, shelf_db=6.0,
                   fade_in_s=0.002, fade_out_s=0.12)
    layers.append((boot, 0.0))

    # 2. Fregament de la superfície: cua del pas, més greu i apagat.
    scuff = prepare(surface_raw, start=spec["start"], end=spec["end"],
                    pitch=spec["pitch"], level=spec["level"], lowpass=spec["lowpass"],
                    highpass=spec["highpass"], fade_in_s=0.006, fade_out_s=0.11)
    layers.append((scuff, 0.015))

    # 3. Roba i corretges en enlairar-se (just després de l'empenta). El
    # prestatge agut li treu el to de manta i li dona el cruixit de tela real.
    cloth = prepare(sources["cloth"], start=0.010, end=0.33, pitch=0.96, level=0.62,
                    lowpass=6500.0, highpass=350.0, shelf_hz=1000.0, shelf_db=8.0,
                    fade_in_s=0.012, fade_out_s=0.16)
    layers.append((cloth, 0.028))

    # 4. Pessic metàl·lic molt lleu de l'equip (corretges, sivella o arma).
    gear = prepare(sources["gear"], start=0.045, end=0.19, pitch=1.12, level=0.24,
                   lowpass=7500.0, highpass=600.0, fade_in_s=0.02, fade_out_s=0.08)
    layers.append((gear, 0.050))

    # 5. Bufit d'esforç contingut, fosc i per darrere (no és un gruny).
    breath = prepare(sources["breath"], start=0.99, end=1.24, pitch=0.84, level=0.26,
                     lowpass=2100.0, highpass=260.0, fade_in_s=0.045, fade_out_s=0.10)
    layers.append((breath, 0.055))

    end_time = max(start + len(layer) / RATE for layer, start in layers)
    buffer = np.zeros(int(math.ceil(end_time * RATE)) + 1, dtype=np.float32)
    for layer, start in layers:
        mix_into(buffer, layer, start)

    buffer = fade_out(buffer, 0.025)
    # Mateixa sonoritat a totes les superf?cies; el pic es limita per seguretat.
    current = rms(buffer)
    if current > 1e-6:
        buffer *= TARGET_RMS / current
    peak = float(np.max(np.abs(buffer)))
    if peak > MAX_PEAK:
        buffer *= MAX_PEAK / peak
    return buffer


def write_wav(path: Path, samples: np.ndarray) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(samples, -1.0, 1.0)
    frames = (pcm * 32767.0).astype("<i2").tobytes()
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        wav.writeframes(frames)
    print("GEN", path.relative_to(ROOT), f"{len(samples) / RATE:.3f}s", f"{len(frames) + 44} bytes")


def main() -> None:
    sources = {name: load_mono(path) for name, path in SOURCES.items()}
    for surface in SURFACES:
        samples = build_jump(surface, sources)
        write_wav(OUT_ROOT / f"jump_{surface}.wav", samples)


if __name__ == "__main__":
    main()
