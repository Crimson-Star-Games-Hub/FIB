"""Botigues: taulells, bàscules, prestatgeries i parades de menjar."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, carton, cup, cushion, cyl, group, merge, pipe, pull, ring, sheet
from furn_stalls import jar, sack, tin
from res_comerc_lib import (AMBER, B, BAK, C, CLEAR, ENAM, GREEN, I, INK, MAHO, OAK, PAPER, PORC, RUB, S, SHADOW, W, Z, card, ex, oval, panels, rrect, skin,
                            spirit, spirits, sweep, text, turn)

FAMILY = "comerc"
HAM, FAT = "MAT_RvMeat", "MAT_RvFat"
MERGED = {"MAT_FnTape": "MAT_FnCard", INK: SHADOW, "MAT_FnZinc": S, "MAT_FnPaperOld": PAPER, "MAT_FnOilCan": "MAT_FnBookGreen", "MAT_RvStraw": "MAT_FnMustardPlastic", "MAT_FnSalt": PAPER,
          "MAT_FnFolder": "MAT_FnCard", BAK: SHADOW, "MAT_FnRed": "MAT_FnFeltRed", "MAT_FnMustard": "MAT_FnMustardPlastic", "MAT_FnBookRed": "MAT_FnFeltRed", "MAT_FnTeak": W}


def _tag(x, y, z, body, w=0.07, rot=(0, 0, 0)):
    """Etiqueta de preu: cartró amb la xifra."""
    with group((x, y, z), rot):
        box((w, 0.002, w * 0.62), (0, 0, 0), PAPER, 0.0)
        text(body, w * 0.46, (0, -0.0010, 0), INK, deep=0.0012)


def shop_counter():
    """Taulell de botiga: aparador de vidre davant i a sobre, calaixos al darrere."""
    w, d = 1.80, 0.62
    box((w - 0.08, d - 0.08, 0.10), (0, 0, 0.05), SHADOW, 0.0)
    with group((0, -d / 2 + 0.004, 0)):
        panels(-w / 2 + 0.012, w / 2 - 0.012, 0, 0.09, 0.46, 3, W, "MAT_FnBurl")
    for s in (-1, 1):
        with group((s * (w / 2 - 0.004), 0, 0), (0, 0, s * pi / 2)):
            panels(-d / 2 + 0.034, d / 2 - 0.004, 0, 0.0915, 0.4585, 1, W)
    box((w - 0.05, d - 0.06, 0.020), (0, 0.004, 0.110), W, 0.0)
    box((w - 0.002, d - 0.002, 0.030), (0, 0, 0.475), W, 0.006)
    # Bastidor de l'aparador
    for sx in (-1, 1):
        for y in (-d / 2 + 0.020, 0.10):
            box((0.036, 0.036, 0.42), (sx * (w / 2 - 0.020), y, 0.698), W, 0.004)
        box((0.030, 0.34, 0.030), (sx * (w / 2 - 0.020), -0.095, 0.900), W, 0.003)
        box((0.006, 0.345, 0.400), (sx * (w / 2 - 0.020), -0.095, 0.690), CLEAR, 0.0)
    for z in (0.505, 0.900):
        box((w - 0.074, 0.030, 0.030), (0, -d / 2 + 0.020, z), W, 0.003)
    box((w - 0.07, 0.006, 0.38), (0, -d / 2 + 0.020, 0.700), CLEAR, 0.0)
    box((w - 0.09, 0.32, 0.007), (0, -0.095, 0.690), CLEAR, 0.0)
    for x in (-0.55, 0.0, 0.55):
        box((0.010, 0.30, 0.012), (x, -0.095, 0.6805), B, 0.002)
    box((w - 0.05, 0.016, 0.42), (0, 0.128, 0.695), W, 0.0)
    # Sobre: vidre davant i fusta de treball al darrere, cantonera de llautó
    box((w + 0.016, 0.050, 0.034), (0, -d / 2 + 0.018, 0.931), W, 0.008, segs=3)
    box((w + 0.016, 0.270, 0.034), (0, d / 2 - 0.125, 0.931), W, 0.008, segs=3)
    for s in (-1, 1):
        box((0.050, 0.31, 0.0325), (s * (w / 2 - 0.018), -0.10, 0.9305), W, 0.006)
    box((w - 0.07, 0.315, 0.010), (0, -0.113, 0.936), CLEAR, 0.0)
    for s in (-1, 1):
        box((0.030, 0.052, 0.038), (s * (w / 2 - 0.006), -d / 2 + 0.018, 0.931), B, 0.006)
    # Calaixos del darrere, un d'obert
    box((w - 0.05, 0.17, 0.42), (0, 0.215, 0.700), W, 0.0)
    for r_ in range(2):
        for k in range(4):
            x, z = -0.645 + 0.43 * k, 0.60 + 0.20 * r_
            out = 0.13 if (k, r_) == (1, 1) else 0.0
            box((0.41, 0.020, 0.185), (x, d / 2 - 0.004 + out, z), OAK, 0.005)
            if out:
                for s in (-1, 1):
                    box((0.012, out + 0.01, 0.13), (x + s * 0.185, d / 2 + out / 2 - 0.008, z), OAK, 0.0)
                box((0.36, out + 0.01, 0.008), (x, d / 2 + out / 2 - 0.008, z - 0.058), OAK, 0.0)
                box((0.24, 0.10, 0.05), (x - 0.02, d / 2 + 0.055, z - 0.028), "MAT_FnFolder", 0.003)
            with group((x, d / 2 + 0.0042 + out, z), (0, 0, pi)):
                cup(0, 0, 0, 0.09, B)
    box((w - 0.07, 0.012, 0.34), (0, d / 2 - 0.040, 0.29), OAK, 0.002)
    # Gènere: pots, capses, teles plegades, llaunes i una ploma
    rng = random.Random(3)
    for k in range(7):
        jar(-0.74 + 0.085 * k, -0.15 + 0.07 * (k % 2), 0.6935, 0.032, 0.115, rng.choice(("MAT_FnSalt", "MAT_FnStain", "MAT_FnMustardPlastic", "MAT_RvStraw")))
    for k in range(5):
        cushion((0.20, 0.16, 0.030), (0.05 + 0.002 * k, -0.10, 0.708 + 0.029 * k), ("MAT_FnFeltRed", "MAT_FnLinen", "MAT_FnBookBlue", "MAT_FnLinen", "MAT_FnMustard")[k], 0.05, (0, 0, 0.04 * (k % 3 - 1)), 0.012, 0.002, 5, seed=k)
    for k in range(4):
        carton((0.13, 0.10, 0.07), (0.30 + 0.15 * (k % 3) + 0.05 * (k // 3), -0.09, 0.694 + 0.0705 * (k // 3)), 0.06 * (k - 1), seed=k)
    for k in range(9):
        tin(-0.70 + 0.10 * k, -0.17 + 0.10 * (k % 2), 0.4905, 0.036, 0.085, rng)
    for k in range(3):
        carton((0.20, 0.14, 0.09), (0.35 + 0.19 * k, -0.11, 0.4905), 0.1 * (k - 1), seed=k + 9)
    _tag(-0.40, -0.265, 0.522, "3", 0.06)
    _tag(0.40, -0.265, 0.522, "5", 0.06)
    merge(MERGED)


def cash_register():
    """Caixa registradora mecànica de llautó: cos corbat, tecles, maneta i calaix obert."""
    w = 0.44
    box((w + 0.05, 0.44, 0.022), (0, 0, 0.013), MAHO, 0.006, segs=3)
    box((w + 0.02, 0.41, 0.115), (0, 0.006, 0.0815), MAHO, 0.004)
    out = 0.12
    box((w - 0.03, 0.022, 0.085), (0, -0.210 - out, 0.080), B, 0.008, segs=3)
    pull(0, -0.221 - out, 0.080, 0.12, B)
    for s in (-1, 1):
        box((0.010, out + 0.02, 0.060), (s * 0.190, -0.200 - out / 2, 0.075), OAK, 0.0)
    box((0.375, out + 0.02, 0.008), (0, -0.200 - out / 2, 0.047), OAK, 0.0)
    for k in range(4):
        box((0.006, out + 0.01, 0.045), (-0.112 + 0.075 * k, -0.200 - out / 2, 0.072), OAK, 0.0)
    rng = random.Random(1)
    for k in range(16):
        cyl(0.011, 0.0025, (-0.148 + 0.075 * (k % 5) + rng.uniform(-0.015, 0.015), -0.235 - rng.uniform(0, 0.06), 0.0525 + 0.0018 * (k // 5)), B if k % 3 else S, (rng.uniform(-0.1, 0.1), 0, 0), 12)
    box((w + 0.036, 0.425, 0.020), (0, 0.004, 0.146), "MAT_FnMarble", 0.006, segs=3)
    # Cos: perfil corbat (y, z) d'un costat a l'altre
    prof = [(0.180, 0.155), (-0.190, 0.155), (-0.196, 0.175), (-0.176, 0.200), (-0.120, 0.265), (-0.070, 0.350), (-0.040, 0.385), (-0.030, 0.420), (-0.030, 0.460), (0.110, 0.460), (0.120, 0.420), (0.155, 0.36), (0.185, 0.27)]
    ex(prof, -w / 2 + 0.012, w / 2 - 0.012, B, 40)
    for s in (-1, 1):
        x = s * (w / 2 - 0.008)
        ex([(y * 1.03, 0.155 + (z - 0.155) * 1.015) for y, z in prof], x - 0.008, x + 0.008, B, 40)
        ring(0.060, 0.005, (s * (w / 2 + 0.0005), 0.02, 0.265), B, (0, pi / 2, 0), 28, 6)
        ring(0.035, 0.004, (s * (w / 2 + 0.0005), 0.02, 0.265), B, (0, pi / 2, 0), 20, 6)
        for k in range(8):
            a = tau * k / 8
            pipe([(s * w / 2, 0.02 + 0.018 * cos(a), 0.265 + 0.018 * sin(a)), (s * (w / 2 + 0.003), 0.02 + 0.056 * cos(a), 0.265 + 0.056 * sin(a))], 0.0035, B, 0, 5, 1)
    # Tecles en quatre rengles
    for r_ in range(4):
        y, z = -0.176 + 0.026 * r_ + 0.004, 0.212 + 0.034 * r_
        for k in range(9):
            x = -0.164 + 0.041 * k
            pipe([(x, y + 0.025, z - 0.018), (x, y - 0.018, z + 0.010)], 0.0028, S, 0, 5, 1)
            with group((x, y - 0.020, z + 0.011), (0.60, 0, 0)):
                cyl(0.0135, 0.005, (0, 0, 0.001), B, segs=12)
                cyl(0.0112, 0.003, (0, 0, 0.0035), PORC if (k + r_) % 8 else "MAT_FnRed", segs=12)
                box((0.0025, 0.009, 0.0014), (0, 0, 0.0051), INK, 0.0)
    # Visor amb banderetes i frontó calat
    box((w - 0.02, 0.150, 0.110), (0, 0.040, 0.512), B, 0.010, segs=3)
    box((w - 0.09, 0.006, 0.066), (0, -0.0350, 0.515), SHADOW, 0.0)
    for k, q in enumerate("0350"):
        box((0.060, 0.003, 0.050), (-0.112 + 0.075 * k, -0.0395, 0.515), PORC, 0.0)
        text(q, 0.050, (-0.112 + 0.075 * k, -0.0412, 0.515), INK, deep=0.0010)
    box((w - 0.085, 0.003, 0.070), (0, -0.0460, 0.515), CLEAR, 0.0)
    for s in (-1, 1):
        box((w - 0.06, 0.014, 0.010), (0, -0.0430, 0.515 + s * 0.040), B, 0.003)
    sweep([(-0.02, 0.565), (0.082, 0.565), (0.088, 0.573), (0.080, 0.583), (-0.02, 0.583)], [(-w / 2 + 0.004, 0.04), (w / 2 - 0.004, 0.04)], B)
    skin([[(x, y, z) for x, z in [(-0.17, 0.580)] + [(-0.17 * cos(a) * (1 - 0.12 * sin(3 * a) ** 2), 0.584 + 0.075 * sin(a) ** 0.7) for a in [pi * i / 14 for i in range(1, 14)]] + [(0.17, 0.580)]] for y in (0.030, 0.044)], B, 35)
    text("CAJA", 0.040, (0, 0.0285, 0.612), B, deep=0.003)
    # Maneta
    cyl(0.020, 0.030, (w / 2 + 0.018, 0.02, 0.265), S, (0, pi / 2, 0), 16, 0.003)
    pipe([(w / 2 + 0.030, 0.02, 0.265), (w / 2 + 0.034, -0.05, 0.285), (w / 2 + 0.034, -0.115, 0.345)], 0.0075, S, 0.04, 8, 4)
    turn([(0, 0), (0.009, 0), (0.015, 0.02), (0.014, 0.055), (0, 0.062)], "MAT_RvEbony", (w / 2 + 0.028, -0.115, 0.345), (0, pi / 2, 0), 14)


def counter_scale():
    """Bàscula de ventall: cap semicircular amb escala, peu esmaltat i plat."""
    m = "MAT_RvPaintCream"
    skin([oval(0.190, 0.135, 0.012, 32, 3.4), oval(0.198, 0.143, 0.022, 32, 3.4), oval(0.196, 0.141, 0.050, 32, 3.4), oval(0.165, 0.105, 0.085, 32, 2.8, 0, 0.01), oval(0.075, 0.055, 0.120, 32, 2.3, 0.06, 0.02), oval(0.050, 0.038, 0.200, 32, 2.2, 0.07, 0.02), oval(0.045, 0.034, 0.270, 32, 2.2, 0.07, 0.02)], m)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.016, 0.020, (sx * 0.14, sy * 0.09, 0.010), RUB, segs=12)
    # Cap de ventall
    cx, cz, n = 0.07, 0.285, 22
    arc = lambda r, a0=0.62: [(cx + r * cos(a), cz + r * sin(a)) for a in [a0 + (pi - 2 * a0) * i / n for i in range(n + 1)]]
    fan = [(cx + 0.045, cz - 0.03)] + arc(0.285) + [(cx - 0.045, cz - 0.03)]
    skin([[(x, y, z) for x, z in fan] for y in (-0.012, 0.052)], m, 40)
    face = [(cx + 0.030, cz + 0.055)] + arc(0.262) + [(cx - 0.030, cz + 0.055)]
    skin([[(x, y, z) for x, z in face] for y in (-0.0155, -0.006)], PAPER, 40)
    pipe([(x, -0.013, z) for x, z in fan + fan[:1]], 0.0065, C, 0.01, 8, 1)
    for k in range(41):
        a = 0.72 + (pi - 1.44) * k / 40
        l = 0.026 if k % 5 == 0 else 0.013
        r = 0.246 - l / 2
        box((0.0018, 0.0022, l), (cx + r * cos(a), -0.0158, cz + r * sin(a)), INK, 0.0, (0, pi / 2 - a, 0))
    for k in range(9):
        a = pi - (0.72 + (pi - 1.44) * k / 8)
        text(str(k), 0.024, (cx + 0.203 * cos(a), -0.0158, cz + 0.203 * sin(a)), INK, deep=0.0011)
    bar((cx, -0.021, cz + 0.02), (cx + 0.232 * cos(2.0), -0.021, cz + 0.232 * sin(2.0)), 0.005, 0.002, "MAT_FnRed", 0.0)
    cyl(0.018, 0.018, (cx, -0.019, cz + 0.030), C, (pi / 2, 0, 0), 16, 0.003)
    # Plat
    cyl(0.013, 0.085, (-0.115, 0.0, 0.105), C, segs=12)
    pipe([(-0.115, 0.0, 0.135), (-0.115, 0.095, 0.142)], 0.006, C, 0, 8, 1)
    pipe([(-0.115, 0.0, 0.135), (-0.115, -0.095, 0.142)], 0.006, C, 0, 8, 1)
    pipe([(-0.205, 0.0, 0.142), (-0.025, 0.0, 0.142)], 0.006, C, 0, 8, 1)
    turn([(0, 0.0), (0.100, 0.0), (0.122, 0.014), (0.126, 0.016), (0.124, 0.020), (0.098, 0.006), (0, 0.006)], S, (-0.115, 0, 0.146), segs=36)
    text("2 KG", 0.030, (-0.05, -0.1385, 0.036), "MAT_FnRed", (pi / 2 - 0.02, 0, 0), 0.004)


def steelyard():
    """Romana de ferro penjada: ganxo, braç dentat, piló corredor i plat amb cadenes."""
    pipe([(0, 0, 0.0), (0, 0, -0.10), (0.022, 0, -0.125), (0, 0, -0.148), (-0.020, 0, -0.130)], 0.0055, I, 0.02, 8, 4)
    turn([(0, -0.006), (0.030, -0.006), (0.032, 0.0), (0, 0.0)], I, segs=16)
    ring(0.020, 0.0048, (0, 0, -0.166), I, (pi / 2, 0, 0), 18, 6)
    with group((0, 0, -0.215), (0, 0.09, 0)):
        for s in (-1, 1):
            box((0.024, 0.005, 0.085), (0, s * 0.013, 0.006), I, 0.002)
        cyl(0.006, 0.040, (0, 0, 0.036), I, (pi / 2, 0, 0), 10)
        cyl(0.007, 0.046, (0, 0, -0.020), B, (pi / 2, 0, 0), 10)
        skin([[(x, a, -0.012 + b) for a, b in ((0, h), (-h * 0.75, 0), (0, -h), (h * 0.75, 0))] for x, h in ((-0.13, 0.010), (-0.115, 0.017), (0.0, 0.021), (0.05, 0.014), (0.62, 0.009), (0.63, 0.006))], I, 30)
        ball(0.013, (0.636, 0, -0.012), I, segs=10)
        for k in range(26):
            box((0.0022, 0.010, 0.005), (0.085 + 0.020 * k, 0, 0.0015 - 0.0001 * k), B, 0.0)
        # Piló
        pipe([(0.33, 0.012, 0.004), (0.33, 0, 0.012), (0.33, -0.012, 0.004), (0.33, -0.010, -0.050), (0.33, 0, -0.060)], 0.0035, I, 0.01, 6, 3)
    turn([(0, 0), (0.026, 0.0), (0.040, 0.020), (0.043, 0.050), (0.032, 0.080), (0.014, 0.092), (0.010, 0.105), (0, 0.108)], I, (0.325, 0, -0.405), segs=20, angle=60)
    pipe([(0.325, 0, -0.300), (0.325, 0, -0.265)], 0.0035, I, 0, 6, 1)
    # Plat penjat de tres cadenes
    px = -0.122
    pipe([(px, 0, -0.205), (px, 0, -0.235)], 0.004, I, 0, 8, 1)
    ring(0.016, 0.0036, (px, 0, -0.250), I, (pi / 2, 0, 0.6), 16, 6)
    for k in range(3):
        a = tau * k / 3 + 0.4
        x1, y1 = px + 0.150 * cos(a), 0.150 * sin(a)
        n = 13
        for i in range(n):
            t = (i + 0.5) / n
            ring(0.0135, 0.0022, (px + (x1 - px) * t, y1 * t, -0.262 - 0.355 * t), S, (pi / 2 + 0.3, 0, a + (pi / 2 if i % 2 else 0)), 8, 4)
    turn([(0, 0), (0.09, 0.004), (0.145, 0.030), (0.162, 0.044), (0.158, 0.047), (0.140, 0.034), (0.088, 0.008), (0, 0.004)], B, (px, 0, -0.660), segs=36)


# --- Prestatgeries ------------------------------------------------------------------------

def _shelving(w=1.60, h=2.20, d=0.34):
    """Moble de botiga de fusta: calaixos baixos, muntants tornejats i cornisa."""
    box((w - 0.03, d + 0.055, 0.09), (0, -0.025, 0.045), SHADOW, 0.0)
    box((w, d + 0.09, 0.50), (0, -0.045, 0.335), W, 0.005)
    f = -0.045 - (d + 0.09) / 2
    for r_ in range(2):
        for k in range(4):
            x, z = -w / 2 + 0.03 + (w - 0.06) * (k + 0.5) / 4, 0.215 + 0.235 * r_
            out = 0.035 if (k, r_) == (2, 0) else 0.0
            box(((w - 0.06) / 4 - 0.014, 0.022 + out, 0.215), (x, f - 0.006 - out / 2, z), "MAT_FnTeak", 0.006)
            cup(x, f - 0.0152 - out, z - 0.01, 0.085, B)
    box((w + 0.03, d + 0.125, 0.030), (0, -0.045, 0.598), W, 0.010, segs=3)
    for s in (-1, 1):
        box((0.030, d, h - 0.70), (s * (w / 2 - 0.016), 0, 0.612 + (h - 0.70) / 2), W, 0.004)
        turn([(0, 0), (0.022, 0), (0.022, 0.05), (0.013, 0.07), (0.018, 0.12), (0.013, 0.20), (0.017, (h - 0.7) / 2), (0.013, h - 0.90), (0.018, h - 0.82), (0.013, h - 0.77), (0.022, h - 0.75), (0.022, h - 0.70), (0, h - 0.70)], W, (s * (w / 2 - 0.018), -d / 2 - 0.012, 0.612), segs=14)
    box((0.024, d - 0.02, h - 0.668), (0, 0.004, 0.612 + (h - 0.668) / 2), W, 0.002)
    for k in range(10):
        box(((w - 0.05) / 10 - 0.002, 0.012, h - 0.664), (-w / 2 + 0.025 + (w - 0.05) * (k + 0.5) / 10, d / 2 - 0.008, 0.606 + (h - 0.664) / 2), "MAT_FnTeak", 0.0)
    zs = [0.613, 0.98, 1.32, 1.66]
    for z in zs[1:]:
        for s in (-1, 1):
            box((w / 2 - 0.045, d - 0.030, 0.020), (s * w / 4, -0.004, z - 0.010), W, 0.003)
            box((w / 2 - 0.047, 0.008, 0.026), (s * w / 4, -d / 2 + 0.009, z - 0.010), B, 0.002)
    p = [(-w / 2, d / 2), (-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2)]
    sweep([(-0.04, h - 0.10), (0.022, h - 0.10), (0.022, h - 0.075), (0.050, h - 0.045), (0.060, h - 0.030), (0.060, h), (-0.04, h)], p, W)
    box((w - 0.03, d - 0.03, 0.016), (0, 0, h - 0.06), W, 0.0)
    return zs


def shelf_empty():
    _shelving()
    # El que queda quan ja s'ho han endut tot
    rng = random.Random(9)
    tin(-0.55, 0.02, 0.981, 0.040, 0.10, rng)
    with group((0.40, 0.03, 1.321 + 0.036), (0, pi / 2, 0.6)):
        tin(0, 0, 0, 0.036, 0.09, rng)
    with group((0.34, -0.02, 0.614)):
        carton((0.24, 0.17, 0.12), (0, 0, 0), 0.4, open_=True, seed=2)
    spirit(-0.20, 0.03, 1.661, 2, GREEN)
    for x, z in ((-0.4, 0.980), (0.4, 0.980), (-0.4, 1.320), (0.4, 1.660)):
        _tag(x, -0.1656, z - 0.010, "%d" % rng.randint(1, 9), 0.05)


def shelf_full():
    zs = _shelving()
    rng = random.Random(21)
    for i, z in enumerate(zs):
        z += 0.001
        for s in (-1, 1):
            x0, x1 = (-0.765, -0.018) if s < 0 else (0.018, 0.765)
            kind = (i * 2 + (s > 0)) % 8
            if kind in (0, 5):
                for k in range(8):
                    for y in (-0.075,):
                        if rng.random() < 0.90:
                            tin(x0 + 0.055 + 0.0905 * k, y + rng.uniform(-0.006, 0.006), z, 0.039, 0.105, rng)
                            if k % 2 and y < 0 and rng.random() < 0.8:
                                tin(x0 + 0.055 + 0.0905 * k, y, z + 0.1055, 0.039, 0.105, rng)
            elif kind in (1, 6):
                x = x0 + 0.02
                while x < x1 - 0.13:
                    w = rng.uniform(0.10, 0.19)
                    if x + w > x1:
                        break
                    h = rng.uniform(0.11, 0.24)
                    m = rng.choice(("MAT_FnBookRed", "MAT_FnFolder", "MAT_FnBookGreen", "MAT_FnFolder"))
                    with group((x + w / 2, -0.03 + rng.uniform(-0.02, 0.02), z), (0, 0, rng.uniform(-0.05, 0.05))):
                        box((w - 0.004, 0.16, h), (0, 0, h / 2), m, 0.003, segs=1)
                        box((w * 0.7, 0.002, h * 0.42), (0, -0.0805, h * 0.55), PAPER, 0.0)
                        box((w * 0.5, 0.003, h * 0.07), (0, -0.0821, h * 0.62), INK, 0.0)
                    x += w + 0.004
            elif kind in (2, 7):
                spirits(x0, x1, -0.05, z, 40 + i, 0.12)
            elif kind == 3:
                for k in range(7):
                    if k != 4:
                        jar(x0 + 0.062 + 0.103 * k, -0.05 + 0.02 * (k % 2), z, 0.044, 0.165, rng.choice(("MAT_FnMustardPlastic", "MAT_FnStain", "MAT_RvStraw", "MAT_FnSalt")))
            else:
                for k in range(4):
                    turn([(0, 0), (0.072, 0), (0.078, 0.01), (0.078, 0.18), (0.070, 0.20), (0.070, 0.215), (0.066, 0.225), (0.012, 0.235), (0.012, 0.25), (0, 0.252)], ("MAT_FnBookRed", "MAT_FnBookGreen")[k % 2], (x0 + 0.10 + 0.18 * k, -0.03, z), segs=18)
                    box((0.075, 0.003, 0.07), (x0 + 0.10 + 0.18 * k, -0.1085, z + 0.10), PAPER, 0.0)
            _tag((x0 + x1) / 2 + rng.uniform(-0.2, 0.2), -0.1656 - (0.10 if i == 0 else 0), z - 0.011 if i else 0.6278, "%d" % rng.randint(1, 9), 0.05)
    merge(MERGED)


def _gondola(full):
    """Góndola de supermercat de dues cares: plafó perforat, lleixes i portapreus."""
    w, h = 1.20, 1.50
    m = "MAT_RvPaintCream"
    for s in (-1, 1):
        box((0.045, 0.060, h), (s * (w / 2 - 0.024), 0, h / 2), "MAT_FnGrey", 0.004)
        box((0.040, 0.86, 0.085), (s * (w / 2 - 0.024), 0, 0.055), "MAT_FnGrey", 0.006)
        for y in (-0.39, 0.39):
            cyl(0.018, 0.016, (s * (w / 2 - 0.024), y, 0.008), RUB, segs=10)
    box((w - 0.092, 0.024, h - 0.16), (0, 0, 0.14 + (h - 0.16) / 2), m, 0.0)
    box((w + 0.004, 0.075, 0.030), (0, 0, h), "MAT_FnRed", 0.008)
    for s in (-1, 1):
        for k in range(10):
            for q in range(3):
                box((0.007, 0.002, 0.007), (-0.45 + 0.1 * k, s * 0.0125, 1.33 + 0.045 * q), SHADOW, 0.0)
    rng = random.Random(5 if full else 6)
    for face in (0, 1):
        with group(rot=(0, 0, pi * face)):
            box((w - 0.094, 0.018, 0.10), (0, -0.405, 0.070), "MAT_FnGrey", 0.003)
            for i, (z, d) in enumerate(((0.140, 0.42), (0.52, 0.34), (0.86, 0.30), (1.18, 0.26))):
                fallen = not full and face == 0 and i == 2
                missing = not full and face == 1 and i == 3
                if missing:
                    continue
                with group((0, -0.014, z), (0.0, 0.10 if fallen else 0.0, 0)):
                    dz = -0.045 if fallen else 0.0
                    box((w - 0.10, d, 0.016), (0, -d / 2, dz), m, 0.002)
                    box((w - 0.10, 0.008, 0.036), (0, -d + 0.001, dz + 0.0065), "MAT_FnRed", 0.002)
                    box((w - 0.12, 0.002, 0.024), (0, -d - 0.0040, dz + 0.0065), PAPER, 0.0)
                    if i:
                        for s in (-1, 1):
                            x = s * (w / 2 - 0.056)
                            ex([(-0.003, -0.075 + dz), (-0.003, dz - 0.004), (-d + 0.02, dz - 0.004), (-d + 0.02, dz - 0.018)], x - 0.002, x + 0.002, "MAT_FnGrey")
                    if fallen:
                        continue
                    if not full:
                        if i == 0:
                            tin(-0.3 + 0.5 * face, -0.2, 0.0085, 0.039, 0.10, rng)
                        continue
                    kind = (i + face * 2) % 4
                    x = -w / 2 + 0.075
                    while x < w / 2 - 0.09:
                        if rng.random() < 0.13:
                            x += 0.10
                            continue
                        if kind == 0:
                            for y in (-d + 0.055,):
                                tin(x + 0.02, y, 0.0085, 0.040, 0.11, rng)
                            x += 0.088
                        elif kind == 1:
                            hh = rng.choice((0.19, 0.23))
                            box((0.125, 0.055, hh), (x + 0.045, -d + 0.05, 0.0085 + hh / 2), rng.choice(("MAT_FnBookRed", "MAT_FnMustardPlastic", "MAT_FnBookGreen")), 0.002, (0, 0, rng.uniform(-0.05, 0.05)), 1)
                            box((0.075, 0.002, hh * 0.45), (x + 0.045, -d + 0.0175, hh * 0.58), PAPER, 0.0)
                            x += 0.142
                        elif kind == 2:
                            spirit(x + 0.02, -d + 0.06, 0.0085, 1 + int(x * 3) % 2, rng.choice((GREEN, CLEAR)), 0.036, 0.25, PAPER, "MAT_FnRed", 8)
                            x += 0.095
                        else:
                            skin([oval(a, b, 0.0085 + zz, 10, 3.2, x + 0.03, -d + 0.07) for a, b, zz in ((0.050, 0.030, 0), (0.056, 0.038, 0.03), (0.054, 0.037, 0.12), (0.048, 0.010, 0.165), (0.050, 0.004, 0.185))], rng.choice((PAPER, "MAT_FnFolder")))
                            box((0.06, 0.003, 0.05), (x + 0.03, -d + 0.0305, 0.085), "MAT_FnRed", 0.0)
                            x += 0.128
                    for q in (-0.32, 0.36):
                        _tag(q, -d - 0.0062, 0.0065, "%d" % rng.randint(1, 9), 0.036)


def gondola_full():
    _gondola(True)


def gondola_empty():
    _gondola(False)


# --- Carn, peix i pa ------------------------------------------------------------------------

def _hook(x, y, z, h=0.11):
    pipe([(x, y - 0.012, z - 0.008), (x, y - 0.010, z + 0.016), (x, y + 0.012, z + 0.014), (x, y + 0.006, z - h * 0.5), (x, y - 0.002, z - h + 0.012), (x, y - 0.020, z - h), (x, y - 0.026, z - h + 0.024)], 0.0034, S, 0.014, 6, 3)


def _ham(x, y, z, a=0.0, k=1.0):
    """Pernil curat penjat per la canya: maça, garró i peülla."""
    with group((x, y, z), (0, 0, a), k):
        sec = [(0.0, 0.012, 0.012, 0, 0), (-0.03, 0.022, 0.018, 0, 0), (-0.10, 0.021, 0.022, 0, 0), (-0.20, 0.032, 0.034, 0.004, 0), (-0.30, 0.062, 0.058, 0.012, 0), (-0.42, 0.105, 0.078, 0.022, 0), (-0.54, 0.118, 0.082, 0.024, 0), (-0.64, 0.092, 0.066, 0.016, 0), (-0.70, 0.045, 0.034, 0.010, 0)]
        rows = [oval(p, q, zz, 18, 2.1, cx, cy) for zz, p, q, cx, cy in sec]
        for r_ in rows[4:8]:
            for i, (px, py, pz) in enumerate(r_):
                r_[i] = (px + 0.004 * sin(i * 2.3 + pz * 40), py + 0.004 * cos(i * 1.9 + pz * 30), pz + 0.006 * sin(i * 1.3))
        skin(rows, FAT, 80)
        arc = [pi * (1.22 + 0.56 * i / 8) for i in range(9)]
        skin([[(cx + p * f * cos(t), cy + q * f * sin(t), zz) for f, ts in ((1.055, arc), (0.70, arc[::-1])) for t in ts] for zz, p, q, cx, cy in sec[4:8]], HAM, 60)
        skin([oval(0.016, 0.014, 0.0, 10), oval(0.018, 0.017, 0.030, 10, 2, 0, -0.012), oval(0.010, 0.009, 0.058, 10, 2, 0, -0.024)], "MAT_FnBakelite", 60)
        ring(0.0235, 0.0028, (0, 0, -0.085), "MAT_RvRope", a=14, b=5)
        pipe([(0, 0.020, -0.085), (0, 0.010, 0.070), (0, -0.010, 0.070), (0, -0.020, -0.085)], 0.0025, "MAT_RvRope", 0.02, 5, 3)


def _sausages(x, y, z, n=4, seed=0):
    """Enfilall de xoriços en garlanda, penjat d'un punt."""
    rng = random.Random(seed)
    for s in (-1, 1):
        px, pz = x, z
        for k in range(n):
            a = 0.16 * s * (1.6 - k * 0.5) + rng.uniform(-0.05, 0.05)
            l = 0.115
            qx, qz = px + l * sin(a), pz - l * cos(a)
            c = 0.010 * s
            pipe([(px, y, pz - 0.004), (px + (qx - px) * 0.12, y, pz - l * 0.12), ((px + qx) / 2 + c, y - 0.006, (pz + qz) / 2), (px + (qx - px) * 0.88, y, pz - l * 0.88), (qx, y, qz + 0.004)], 0.0150, HAM, 0.03, 8, 3)
            ball(0.0065, (px, y, pz), "MAT_RvRope", segs=6)
            px, pz = qx, qz
        ball(0.0065, (px, y, pz), "MAT_RvRope", segs=6)


def butcher_rail():
    """Barra de carnisseria de paret amb ganxos, pernils i embotits."""
    w = 1.50
    for x in (-0.66, 0.0, 0.66):
        box((0.050, 0.012, 0.12), (x, -0.005, 0.0), I, 0.003)
        pipe([(x, -0.004, 0.035), (x, -0.155, 0.035), (x, -0.165, 0.0)], 0.0085, I, 0.03, 10, 4)
        pipe([(x, -0.004, -0.045), (x, -0.120, 0.030)], 0.006, I, 0, 8, 1)
        for z in (-0.045, 0.045):
            cyl(0.005, 0.004, (x + 0.015, -0.0125, z), S, (pi / 2, 0, 0), 8)
    cyl(0.0125, w, (0, -0.165, 0.0), S, (0, pi / 2, 0), 14)
    for s in (-1, 1):
        ball(0.018, (s * w / 2, -0.165, 0.0), S, segs=12)
    for x in (-0.55, -0.27, -0.10, 0.17, 0.36, 0.55):
        _hook(x, -0.165, 0.0)
    _ham(-0.55, -0.185, -0.175, 0.3)
    _ham(-0.27, -0.185, -0.175, -0.4, 0.92)
    _sausages(0.17, -0.188, -0.102, 5, 1)
    _sausages(0.36, -0.188, -0.102, 4, 2)


def butcher_case():
    """Vitrina de carnisseria: sòcol de rajola i marbre, vidre inclinat i barra de ganxos."""
    w = 1.70
    box((w - 0.06, 0.74, 0.10), (0, 0.02, 0.05), SHADOW, 0.0)
    box((w, 0.80, 0.66), (0, 0, 0.42), "MAT_RvTileWhite", 0.006)
    n, m_ = 11, 4
    for k in range(1, n):
        box((0.003, 0.003, 0.60), (-w / 2 + w * k / n, -0.4003, 0.42), "MAT_FnGrey", 0.0)
    for q in range(1, m_):
        box((w - 0.01, 0.0036, 0.003), (0, -0.4003, 0.12 + 0.60 * q / m_), "MAT_FnGrey", 0.0)
    box((w + 0.002, 0.014, 0.05), (0, -0.402, 0.700), "MAT_FnRed", 0.003)
    text("CARNICERÍA", 0.17, (0, -0.4035, 0.4275), "MAT_FnRed", deep=0.005)
    box((w + 0.05, 0.86, 0.045), (0, 0, 0.770), "MAT_FnMarble", 0.010, segs=3)
    # Safates i vidres
    for s in (-1, 1):
        x = s * (w / 2 - 0.012)
        side = [(-0.395, 0.792), (-0.375, 0.93), (-0.19, 1.26), (0.10, 1.26), (0.10, 0.792)]
        pipe([(x, y, z) for y, z in side], 0.011, C, 0.02, 10, 3)
        ex([(y * 0.985, z - 0.004) for y, z in side], x - 0.003, x + 0.003, CLEAR)
        cyl(0.012, 0.42, (x, 0.10, 1.45), C, segs=12)
    for y, z in ((-0.375, 0.93), (-0.19, 1.26), (0.10, 1.26)):
        pipe([(-w / 2 + 0.012, y, z), (w / 2 - 0.012, y, z)], 0.010, C, 0, 10, 1)
    skin([[(x, y, z) for y, z in ((-0.374, 0.935), (-0.191, 1.258), (-0.197, 1.261), (-0.380, 0.938))] for x in (-w / 2 + 0.02, w / 2 - 0.02)], CLEAR, 30)
    box((w - 0.04, 0.006, 0.135), (0, -0.384, 0.862), CLEAR, 0.0, (0.143, 0, 0))
    box((w - 0.04, 0.28, 0.007), (0, -0.045, 1.262), CLEAR, 0.0)
    pipe([(-w / 2 + 0.012, 0.10, 1.655), (w / 2 - 0.012, 0.10, 1.655)], 0.0125, C, 0, 12, 1)
    for x in (-0.62, -0.38, -0.02, 0.22, 0.60):
        _hook(x, 0.10, 1.655)
    _ham(-0.62, 0.080, 1.480, 0.2, 0.80)
    _sausages(-0.02, 0.077, 1.553, 4, 5)
    _sausages(0.22, 0.077, 1.553, 3, 6)
    for k in range(4):
        x = -0.60 + 0.40 * k
        with group((x, -0.17, 0.793), (0.04, 0, 0)):
            box((0.36, 0.34, 0.012), (0, 0, 0.012), S, 0.004)
            for s in (-1, 1):
                box((0.36, 0.008, 0.026), (0, s * 0.166, 0.025), S, 0.002)
                box((0.008, 0.33, 0.0255), (s * 0.176, 0, 0.025), S, 0.002)
            if k == 0:
                for q in range(6):
                    skin([[(px * 1.0 - 0.09 + 0.09 * (q % 3), py - 0.075 + 0.14 * (q // 3), 0.020 + zz) for px, py, _ in oval(0.052 * kk, 0.062 * kk, 0, 14, 2.6)] for zz, kk in ((0, 0.96), (0.006, 1.0), (0.018, 1.0), (0.024, 0.94))], HAM, 60)
                    skin([[(px - 0.09 + 0.09 * (q % 3) + 0.044, py - 0.075 + 0.14 * (q // 3), 0.021 + zz) for px, py, _ in oval(0.012, 0.050, 0, 10)] for zz in (0, 0.0245)], FAT, 60)
            elif k == 1:
                for q in range(7):
                    pipe([(-0.13, -0.12 + 0.040 * q, 0.034), (0.0, -0.125 + 0.040 * q, 0.034), (0.13, -0.115 + 0.040 * q, 0.034)], 0.0145, HAM, 0.05, 8, 2)
            elif k == 3:
                skin([oval(0.10, 0.075, 0.018, 18, 2.6), oval(0.115, 0.085, 0.035, 18, 2.5), oval(0.112, 0.084, 0.085, 18, 2.5), oval(0.08, 0.06, 0.110, 18, 2.3)], FAT, 70)
            _tag(-0.10, -0.178, 0.050, ("8", "6", "5", "7")[k], 0.06, (-0.25, 0, 0))
    # Ganivets i taula de tallar
    box((0.40, 0.17, 0.035), (0.50, 0.265, 0.811), "MAT_FnPine", 0.008)
    with group((0.52, 0.26, 0.8295), (0, 0, 0.25)):
        skin([[(-0.14, 0.02, z), (0.05, 0.024, z), (0.05, -0.040, z), (-0.10, -0.040, z), (-0.14, -0.030, z)] for z in (0.0, 0.003)], S, 30)
        box((0.12, 0.028, 0.020), (0.105, 0.008, 0.010), BAK, 0.006)
        for q in (0.075, 0.13):
            cyl(0.004, 0.0215, (q, 0.008, 0.0100), B, segs=8)


def _fish(x, y, z, a, l, m, belly):
    """Peix sencer ajagut de costat, amb cua forcada, aletes i ull."""
    with group((x, y, z), (0, 0, a), l):
        sec = [(-0.50, 0.010, 0.012), (-0.46, 0.040, 0.030), (-0.36, 0.085, 0.050), (-0.18, 0.120, 0.062), (0.05, 0.105, 0.052), (0.25, 0.058, 0.032), (0.36, 0.028, 0.016), (0.40, 0.040, 0.010), (0.50, 0.105, 0.005)]
        rows = []
        for xx, h, t in sec:
            r_ = []
            for i in range(12):
                c, s = cos(tau * i / 12), sin(tau * i / 12)
                notch = -0.05 * (1 - abs(c)) if xx == 0.50 else 0.0
                r_.append((xx + notch, h * c, 0.060 + t * s))
            rows.append(r_)
        skin(rows, m, 70)
        sheet(lambda u, v: (-0.20 + 0.34 * u, 0.095 + (0.055 * sin(pi * min(1, u * 1.2 + 0.1)) + 0.01) * v, 0.060), 6, 1, 0.008, m)
        sheet(lambda u, v: (-0.02 + 0.16 * u, -0.085 - (0.045 * (1 - u) + 0.01) * v, 0.060), 3, 1, 0.008, m)
        cyl(0.016, 0.012, (-0.405, 0.022, 0.105), PAPER, segs=10)
        cyl(0.008, 0.016, (-0.405, 0.022, 0.105), INK, segs=8)
        pipe([(-0.315, 0.060, 0.098), (-0.290, 0.0, 0.118), (-0.315, -0.060, 0.096)], 0.004, belly, 0.05, 4, 3)


def fish_counter():
    """Taulell de peixateria: llosa de marbre inclinada amb gel, peix i canal de desguàs."""
    w = 1.80
    box((w - 0.08, 0.78, 0.09), (0, 0.04, 0.045), SHADOW, 0.0)
    ex([(0.44, 0.08), (0.44, 1.00), (0.20, 1.00), (-0.40, 0.76), (-0.40, 0.08)], -w / 2 + 0.01, w / 2 - 0.01, "MAT_RvTileBlue", 30)
    for k in range(1, 12):
        box((0.003, 0.003, 0.64), (-w / 2 + 0.01 + (w - 0.02) * k / 12, -0.4003, 0.42), PAPER, 0.0)
    for q in range(1, 5):
        box((w - 0.03, 0.0036, 0.003), (0, -0.4003, 0.10 + 0.64 * q / 5), PAPER, 0.0)
    text("PESCADO FRESCO", 0.155, (0, -0.4035, 0.42), PAPER, deep=0.005)
    # Llosa inclinada amb vores
    tilt = 0.38
    with group((0, -0.10, 0.900), (tilt, 0, 0)):
        box((w + 0.04, 0.76, 0.045), (0, 0, 0), "MAT_FnMarble", 0.010, segs=3)
        for s in (-1, 1):
            box((0.030, 0.74, 0.060), (s * (w / 2 + 0.003), 0, 0.042), "MAT_FnMarble", 0.008)
        # Gel: capa irregular
        rng = random.Random(3)

        def ice(u, v):
            e = min(u, 1 - u, v, 1 - v)
            return (u - 0.5) * (w - 0.10), -0.335 + 0.66 * v, 0.026 + min(1, e * 14) * (0.018 + 0.010 * sin(u * 37 + v * 11) * sin(v * 29 + u * 7)) + rng.uniform(0, 0.007) * min(1, e * 14)
        sheet(ice, 46, 18, 0.004, "MAT_FnSalt", 30)
        for k in range(4):
            _fish(-0.63 + 0.125 * k, -0.02, 0.022, pi / 2 + 0.10, 0.46, "MAT_RvAluminium", "MAT_FnSteel")
        for k in range(9):
            _fish(0.02 + 0.055 * k, 0.17 - 0.014 * (k % 2), 0.034, pi / 2 + 0.25, 0.20, "MAT_RvAluminium", "MAT_FnSteel")
        for k in range(4):
            _fish(0.10 + 0.115 * k, -0.17, 0.026, pi / 2 - 0.12, 0.31, "MAT_RvFlowerRed" if k % 5 else "MAT_FnFishDry", "MAT_FnFishDry")
        for k in range(3):
            _fish(0.72, 0.18 - 0.17 * k, 0.026, pi + 0.08 * k, 0.24, "MAT_FnFishDry", "MAT_FnFishDry")
        for x, y, q in ((-0.45, -0.31, "9"), (0.28, 0.03, "4"), (0.32, -0.345, "7"), (0.72, -0.30, "6")):
            box((0.004, 0.003, 0.09), (x, y + 0.004, 0.065), S, 0.0)
            _tag(x, y, 0.115, q, 0.085, (-tilt, 0, 0))
    # Canal i aixeta de galleda
    ex([(-0.400, 0.735), (-0.500, 0.700), (-0.512, 0.745), (-0.504, 0.745), (-0.494, 0.712), (-0.400, 0.745)], -w / 2 - 0.01, w / 2 + 0.01, Z)
    pipe([(0.70, -0.455, 0.725), (0.70, -0.455, 0.40), (0.70, -0.425, 0.12)], 0.016, Z, 0.05, 12, 4)
    turn([(0, 0), (0.095, 0), (0.125, 0.22), (0.131, 0.224), (0.128, 0.230), (0.120, 0.226), (0.092, 0.010), (0, 0.010)], Z, (0.70, -0.56, 0), segs=28)
    pipe([(0.575, -0.56, 0.215), (0.572, -0.60, 0.15), (0.63, -0.685, 0.10), (0.77, -0.685, 0.10), (0.828, -0.60, 0.15), (0.825, -0.56, 0.215)], 0.0035, S, 0.05, 6, 4)
    box((w + 0.03, 0.27, 0.035), (0, 0.375, 1.015), "MAT_FnMarble", 0.008, segs=3)


def bakery_rack():
    """Prestatge de fleca: lleixes inclinades de llistons amb pans i cistell de barres."""
    w = 1.30
    for s in (-1, 1):
        for y in (-0.21, 0.20):
            box((0.050, 0.050, 1.78 if y > 0 else 1.42), (s * (w / 2 - 0.026), y, 0.89 if y > 0 else 0.71), "MAT_FnPine", 0.006)
        bar((s * (w / 2 - 0.026), -0.21, 1.405), (s * (w / 2 - 0.026), 0.20, 1.765), 0.046, 0.046, "MAT_FnPine", 0.005)
        for z in (0.16, 0.95):
            box((0.036, 0.39, 0.060), (s * (w / 2 - 0.026), 0, z), "MAT_FnPine", 0.004)
    box((w - 0.03, 0.026, 0.20), (0, 0.206, 1.70), "MAT_FnPine", 0.006)
    text("PAN DEL DÍA", 0.115, (0, 0.1915, 1.70), "MAT_FnStain", deep=0.002)
    rng = random.Random(14)
    B_ = "MAT_RvBread"

    def loaf(x, y, z, a, b, h, rot, cuts, m=B_):
        with group((x, y, z), (0, 0, rot)):
            skin([oval(a * 0.86, b * 0.84, 0, 18, 2.2), oval(a, b, h * 0.28, 18, 2.2), oval(a * 0.95, b * 0.92, h * 0.62, 18, 2.1), oval(a * 0.66, b * 0.60, h * 0.92, 18), oval(a * 0.22, b * 0.2, h, 18)], m, 80)
            for k in range(cuts):
                t = (k - (cuts - 1) / 2) * a * 1.25 / max(1, cuts)
                q = 1 - (t / a) ** 2
                pipe([(t - b * 0.28, -b * 0.55 * q, h * (0.80 * q + 0.03)), (t, 0, h * (0.985 * q ** 0.5 + 0.006)), (t + b * 0.28, b * 0.55 * q, h * (0.80 * q + 0.03))], 0.0055, "MAT_FnSalt", 0.04, 5, 3)
    for i, z in enumerate((0.42, 0.78, 1.14)):
        with group((0, -0.005, z), (0.30, 0, 0)):
            for k in range(6):
                box((w - 0.105, 0.052, 0.014), (0, -0.215 + 0.082 * k, 0), "MAT_FnPine", 0.003, segs=1)
            for s in (-1, 1):
                box((0.024, 0.47, 0.028), (s * (w / 2 - 0.066), -0.010, -0.0205), "MAT_FnPine", 0.003, segs=1)
            box((w - 0.105, 0.016, 0.060), (0, -0.250, 0.024), "MAT_FnPine", 0.004)
            if i == 0:
                for k in range(4):
                    if k != 2:
                        loaf(-0.42 + 0.28 * k, -0.02, 0.008, 0.125, 0.125, 0.105, rng.random(), 3)
            elif i == 1:
                for k in range(5):
                    loaf(-0.47 + 0.225 * k, -0.135, 0.008, 0.098, 0.068, 0.075, rng.uniform(-0.2, 0.2), 2)
                    if k not in (1, 4):
                        loaf(-0.45 + 0.225 * k, 0.045, 0.008, 0.098, 0.068, 0.075, rng.uniform(-0.2, 0.2), 2)
            else:
                for k in range(6):
                    if k != 3:
                        loaf(-0.47 + 0.185 * k, -0.02, 0.008, 0.185, 0.048, 0.062, pi / 2 + rng.uniform(-0.08, 0.08), 4)
            _tag(-0.30 + 0.25 * i, -0.2595, 0.026, "%d" % (i + 1), 0.055)
    # Cistell de vímet amb barres dretes
    with group((0.40, -0.02, 0.0)):
        rows = [(0.0, 0.135), (0.02, 0.140), (0.10, 0.150), (0.18, 0.157), (0.26, 0.165), (0.285, 0.172), (0.30, 0.165), (0.285, 0.156), (0.03, 0.130)]
        skin([[(r_ * (1 + 0.018 * cos(12 * a + pi * (k % 2))) * cos(a), r_ * (1 + 0.018 * cos(12 * a + pi * (k % 2))) * sin(a), z) for a in [tau * i / 48 for i in range(48)]] for k, (z, r_) in enumerate(rows)], "MAT_RvWicker", 30)
        for z in (0.06, 0.13, 0.20):
            ring(0.147 + z * 0.06, 0.006, (0, 0, z), "MAT_RvWicker", a=28, b=5)
        for k in range(7):
            a = k * 2.4
            q = 0.095 * (k / 7) ** 0.5
            with group((q * cos(a), q * sin(a), 0.03), (-q * 1.1 * sin(a), q * 1.1 * cos(a), a)):
                h = 0.31 + 0.015 * (k % 3)
                skin([oval(0.012, 0.012, 0, 10), oval(0.030, 0.026, 0.04, 10), oval(0.034, 0.030, h * 0.5, 10), oval(0.030, 0.026, h - 0.05, 10), oval(0.011, 0.011, h, 10)], B_, 80)
    sack(-0.38, 0.0, 0.0, 0.155, 0.36)


ASSETS = {
    "RV_ShopCounterGlass": (shop_counter, "Taulell de botiga amb aparador de vidre i calaixos al darrere", "terra", ["botiga", "farmàcia", "merceria"]),
    "RV_CashRegister": (cash_register, "Caixa registradora mecànica de llautó amb el calaix obert", "sobretaula", ["botiga", "bar", "hotel"]),
    "RV_CounterScaleFan": (counter_scale, "Bàscula de taulell de ventall", "sobretaula", ["botiga", "mercat", "carnisseria"]),
    "RV_SteelyardHanging": (steelyard, "Romana de ferro penjada amb piló i plat de llautó", "sostre", ["botiga", "mercat", "magatzem"]),
    "RV_ShopShelvesFull": (shelf_full, "Prestatgeria de botiga de fusta, plena de gènere", "terra", ["botiga", "colmado"]),
    "RV_ShopShelvesEmpty": (shelf_empty, "Prestatgeria de botiga de fusta, gairebé buida", "terra", ["botiga", "colmado"]),
    "RV_GondolaFull": (gondola_full, "Góndola de supermercat de dues cares amb productes", "terra", ["supermercat", "botiga", "gasolinera"]),
    "RV_GondolaEmpty": (gondola_empty, "Góndola de supermercat saquejada, amb una lleixa despenjada", "terra", ["supermercat", "botiga", "gasolinera"]),
    "RV_ButcherCase": (butcher_case, "Vitrina de carnisseria amb safates i barra de ganxos", "terra", ["carnisseria", "mercat"]),
    "RV_ButcherRail": (butcher_rail, "Barra de paret amb ganxos, pernils i embotits; z = 0 és la barra", "paret", ["carnisseria", "mercat", "celler", "bar"]),
    "RV_FishCounter": (fish_counter, "Taulell de peixateria inclinat amb gel i peix", "terra", ["peixateria", "mercat", "port"]),
    "RV_BakeryRack": (bakery_rack, "Prestatge de fleca amb pans, cistell de barres i sac de farina", "terra", ["fleca", "mercat", "cuina"]),
}
