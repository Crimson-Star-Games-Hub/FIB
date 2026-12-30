"""Models dels objectes que abans eren un paquet genèric: farmàcia, munició,
materials de fabricació, menjar de pagès i objectes de missió.

Comparteix convencions, rols de material (`MAT_Pickup*`) i eines amb
`build_pickup_assets.py`. Cada peça reposa a z = 0 i mira cap a -Y.

Ús:
  blender -b --factory-startup --python build_pickup_supplies.py [-- PK_Nom ...]
"""
import os
import sys
import random
from math import radians, sin, cos, pi, tau

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS = os.path.dirname(HERE)
sys.path[:0] = [HERE, os.path.join(MODELS, "mansion_hero_source")]
import build_pickup_assets as P
import mansion_builder_lib as L
from mansion_builder_lib import (
    box, bar3, lathe, cylinder, torus, sphere, prism_xz, prism_xy, finish_asset,
)

L.ROOT = os.path.join(MODELS, "item_pickups")
FLAT = (pi * 0.5, 0, 0)     # cilindre amb l'eix a Y
SIDE = (0, pi * 0.5, 0)     # cilindre amb l'eix a X

GLASS, LIQUID, LABEL, FOIL, CORK = ["MAT_Pickup" + n for n in ("Glass", "Liquid", "Label", "Foil", "Cork")]
BODY, ACCENT, DARK, FOOD, PAPER = ["MAT_Pickup" + n for n in ("Body", "Accent", "Dark", "Food", "Paper")]
INK, STAIN, SEAL, GOLD, RUST = ["MAT_Pickup" + n for n in ("Ink", "Stain", "Seal", "Gold", "Rust")]


def b(size, loc, mat, rot=(0, 0, 0), bevel=0.002, segs=2):
    return box(size, loc, rot, mat, bevel=min(bevel, min(size) * 0.45), segs=segs)


def cyl(r, h, loc, mat, rot=(0, 0, 0), seg=24, bevel=0.0):
    return cylinder(r, h, loc, rot, mat, segments=seg, bevel=bevel)


def screw(p, x, y, z, yaw, length=0.034, r=0.0028):
    """Cargol estirat: cabota amb ranura, canya i filets."""
    d = (cos(yaw), sin(yaw))
    rot = (0, pi * 0.5, yaw)
    p.append(cyl(r, length, (x, y, z), ACCENT, rot, 10))
    for i in range(7):
        t = -0.05 + i * 0.085
        p.append(torus(r * 1.12, r * 0.24, (x + d[0] * length * t, y + d[1] * length * t, z), rot, ACCENT, 10, 4))
    hx, hy = x - d[0] * length * 0.5, y - d[1] * length * 0.5
    p.append(cyl(r * 2.1, r * 1.5, (hx, hy, z), ACCENT, rot, 14, 0.0005))
    p.append(b((r * 0.5, r * 3.4, r * 0.8), (hx - d[0] * r * 0.8, hy - d[1] * r * 0.8, z), DARK, (0, 0, yaw), 0.0002))


def nut(p, x, y, z, r=0.0075, rot=(0, 0, 0)):
    hexa = [(r * cos(i * tau / 6), r * sin(i * tau / 6)) for i in range(6)]
    p.append(prism_xy(hexa, -r * 0.4, r * 0.4, ACCENT, 0.0006, (x, y, z), rot))
    p.append(cyl(r * 0.52, r * 0.86, (x, y, z), DARK, rot, 14))


# --- Farmàcia ----------------------------------------------------------------

def first_aid():
    p = [b((0.26, 0.17, 0.052), (0, 0, 0.027), BODY, bevel=0.012, segs=4),
         b((0.26, 0.17, 0.040), (0, 0, 0.076), BODY, bevel=0.012, segs=4),
         b((0.252, 0.162, 0.008), (0, 0, 0.0545), DARK, bevel=0.001)]
    p += [b((0.066, 0.022, 0.0025), (0, 0, 0.0965), SEAL, bevel=0.0006),
          b((0.022, 0.066, 0.0025), (0, 0, 0.0968), SEAL, bevel=0.0006)]
    for sx in (-0.085, 0.085):
        p += [b((0.026, 0.006, 0.030), (sx, -0.086, 0.056), ACCENT, bevel=0.0015),
              b((0.018, 0.005, 0.010), (sx, -0.0895, 0.047), ACCENT, bevel=0.0012)]
        p.append(cyl(0.004, 0.034, (sx, 0.087, 0.0545), ACCENT, SIDE, 12))
    p.append(b((0.086, 0.010, 0.010), (0, -0.103, 0.050), DARK, bevel=0.004, segs=3))
    for sx in (-0.038, 0.038):
        p.append(b((0.010, 0.020, 0.010), (sx, -0.094, 0.050), DARK, bevel=0.003))
    p.append(b((0.060, 0.0015, 0.018), (0.060, -0.0858, 0.026), LABEL, bevel=0.0004))
    finish_asset(p, "PK_FirstAid")


def bandage():
    prof = [(0.006, 0.0)]
    for i in range(9):
        r = 0.010 + i * 0.0021
        prof += [(r, 0.0012 * (i % 2)), (r + 0.0012, 0.0)]
    top = [(r, 0.060 - z) for r, z in reversed(prof)]
    p = [lathe(prof + [(0.0300, 0.001), (0.0300, 0.059)] + top + [(0.006, 0.0)], PAPER, 40)]
    p.append(b((0.052, 0.060, 0.0022), (0.024, 0, 0.0016), PAPER, bevel=0.0006))
    for o in p[:1]:
        o.rotation_euler = FLAT
        o.location = (0, 0.030, 0.0300)
    for z in (0.012, 0.030, 0.048):
        p.append(torus(0.0300, 0.0005, (0, 0.030 - z, 0.0300), FLAT, LABEL, 36, 4))
    # Segon rotlle, dret, i l'imperdible.
    p.append(lathe([(0.004, 0), (0.020, 0), (0.021, 0.002), (0.021, 0.048), (0.020, 0.050), (0.004, 0.050), (0.004, 0)],
                   PAPER, 32, (-0.052, 0.006, 0)))
    for r in (0.008, 0.012, 0.016):
        p.append(torus(r, 0.0006, (-0.052, 0.006, 0.0501), mat_name=STAIN, major_seg=28, minor_seg=4))
    p += [bar3((0.030, -0.022, 0.0036), (0.048, -0.010, 0.0036), 0.0012, 0.0012, ACCENT, 0.0002),
          bar3((0.031, -0.026, 0.0036), (0.050, -0.013, 0.0036), 0.0012, 0.0012, ACCENT, 0.0002),
          b((0.007, 0.006, 0.0024), (0.031, -0.024, 0.0040), ACCENT, (0, 0, 0.6), 0.0008)]
    finish_asset(p, "PK_Bandage")


def remedy():
    p = [lathe([(0, 0), (0.034, 0), (0.038, 0.005), (0.038, 0.068), (0.033, 0.078), (0.031, 0.082),
                (0.031, 0.088), (0, 0.088)], GLASS, 36),
         lathe([(0, 0.004), (0.0345, 0.004), (0.0345, 0.056), (0, 0.056)], LIQUID, 32),
         lathe([(0, 0.084), (0.044, 0.080), (0.040, 0.088), (0.035, 0.093), (0, 0.095)], PAPER, 18),
         torus(0.0335, 0.0018, (0, 0, 0.082), mat_name=STAIN, major_seg=30, minor_seg=6),
         torus(0.0335, 0.0018, (0, 0, 0.0855), mat_name=STAIN, major_seg=30, minor_seg=6)]
    P.label_band(p, 0.0386, 0.036, 0.034)
    p += [b((0.030, 0.0012, 0.002), (0, -0.0390, 0.030 + i * 0.006), INK, bevel=0.0002) for i in range(3)]
    for i in range(5):
        a = -0.7 + i * 0.35
        p.append(sphere(0.008, (0.048 + 0.008 * cos(a * 3), -0.030 + i * 0.011, 0.004), FOOD, (1.3, 0.55, 0.28), 12, 6))
    p.append(bar3((0.050, -0.036, 0.003), (0.052, 0.026, 0.003), 0.002, 0.002, FOOD, 0.0004))
    finish_asset(p, "PK_Remedy")


def pills():
    p = [b((0.058, 0.040, 0.0016), (0, 0, 0.0020), PAPER, (0, 0, 0.15), 0.0005),
         b((0.050, 0.034, 0.0016), (0.004, 0.002, 0.0036), PAPER, (0, 0, -0.35), 0.0005)]
    rng = random.Random(4)
    for i in range(7):
        x, y = rng.uniform(-0.016, 0.018), rng.uniform(-0.011, 0.011)
        p.append(cyl(0.0046, 0.0032, (x, y, 0.0062 + 0.0016 * (i % 2)), LABEL, (rng.uniform(-.3, .3), rng.uniform(-.3, .3), 0), 18, 0.0008))
    p += [b((0.040, 0.016, 0.014), (-0.046, 0.022, 0.008), LABEL, (0, 0, 0.5), 0.005, 3),
          b((0.040, 0.004, 0.0145), (-0.046, 0.022, 0.008), SEAL, (0, 0, 0.5), 0.001)]
    finish_asset(p, "PK_Chalk")


# --- Munició -----------------------------------------------------------------

def cartridge(p, x, y, z, rot, r=0.0050, h=0.019):
    p.append(lathe([(0, 0), (r, 0), (r, 0.0012), (r * 0.86, 0.0018), (r * 0.98, 0.003), (r * 0.98, h), (0, h)],
                   GOLD, 16, (x, y, z), rot))
    p.append(lathe([(r * 0.94, h - 0.001), (r * 0.94, h + r * 0.6), (r * 0.70, h + r * 1.5), (r * 0.25, h + r * 2.0), (0, h + r * 2.05)],
                   ACCENT, 16, (x, y, z), rot))


def ammo_box():
    p = [b((0.098, 0.064, 0.003), (0, 0, 0.0016), BODY)]
    for sy in (-0.031, 0.031):
        p.append(b((0.098, 0.0024, 0.034), (0, sy, 0.018), BODY, bevel=0.0008))
    for sx in (-0.048, 0.048):
        p.append(b((0.0024, 0.0596, 0.034), (sx, 0, 0.018), BODY, bevel=0.0008))
    p.append(b((0.098, 0.036, 0.0022), (0, 0.045, 0.047), BODY, (radians(48), 0, 0), 0.0006))
    p.append(b((0.093, 0.0590, 0.004), (0, 0, 0.020), DARK, bevel=0.0004))
    for i in range(7):
        for j in range(4):
            if (i, j) in ((5, 0), (6, 0), (6, 1)):
                continue
            cartridge(p, -0.039 + i * 0.013, -0.0205 + j * 0.0137, 0.020, (0, 0, 0))
    p += [b((0.074, 0.0012, 0.020), (0, -0.0327, 0.018), LABEL, bevel=0.0003),
          b((0.074, 0.0012, 0.005), (0, -0.0333, 0.024), SEAL, bevel=0.0003)]
    cartridge(p, 0.050, -0.046, 0.0050, (0, pi * 0.5, 0.4))
    cartridge(p, 0.020, -0.052, 0.0050, (0, pi * 0.5, -0.5))
    finish_asset(p, "PK_AmmoBox")


def shells():
    p = []

    def shell(x, y, z, rot):
        r = 0.0102
        p.append(lathe([(0, 0), (r * 1.10, 0), (r * 1.10, 0.0018), (r, 0.0024), (r, 0.016), (0, 0.016)], GOLD, 22, (x, y, z), rot))
        p.append(lathe([(r * 0.97, 0.015), (r * 0.97, 0.062), (r * 0.80, 0.0655), (r * 0.45, 0.0640), (0, 0.0630)], SEAL, 22, (x, y, z), rot))
    for i in range(3):
        shell(-0.024 + i * 0.024, 0.014, 0, (0, 0, 0))
    for i in range(2):
        shell(-0.012 + i * 0.024, 0.036, 0, (0, 0, 0))
    shell(-0.040, -0.018, 0.0112, (0, pi * 0.5, 0.18))
    shell(0.036, -0.036, 0.0112, (0, pi * 0.5, 2.7))
    finish_asset(p, "PK_Shells")


def battery():
    p = [b((0.088, 0.058, 0.078), (0, 0, 0.040), BODY, bevel=0.005, segs=3),
         b((0.090, 0.060, 0.012), (0, 0, 0.078), DARK, bevel=0.003),
         b((0.0895, 0.0595, 0.026), (0, 0, 0.040), ACCENT, bevel=0.0012),
         b((0.044, 0.0012, 0.018), (0, -0.0302, 0.040), LABEL, bevel=0.0003)]
    for sx, m in ((-0.026, SEAL), (0.026, DARK)):
        p += [cyl(0.0075, 0.010, (sx, 0, 0.088), ACCENT, seg=20, bevel=0.001),
              torus(0.0095, 0.0022, (sx, 0, 0.0845), mat_name=m, major_seg=20, minor_seg=6)]
    pts = [(-0.026, 0, 0.094), (-0.022, -0.012, 0.106), (-0.006, -0.020, 0.108), (0.008, -0.030, 0.098), (0.012, -0.0345, 0.076), (0.014, -0.0345, 0.060)]
    p += [bar3(pts[i], pts[i + 1], 0.0040, 0.0040, SEAL, 0.0016) for i in range(len(pts) - 1)]
    p += [sphere(0.0022, q, SEAL, segments=10, rings=6) for q in pts[1:-1]]
    finish_asset(p, "PK_Battery")


# --- Materials ---------------------------------------------------------------

def scrap_iron():
    p = [b((0.20, 0.036, 0.006), (0, 0.020, 0.004), RUST, (0, 0, 0.12), 0.001),
         b((0.006, 0.20, 0.034), (-0.030, 0, 0.024), RUST, (0, 0.35, 1.0), 0.001),
         b((0.17, 0.030, 0.005), (0.010, -0.030, 0.014), RUST, (0.12, 0, -0.4), 0.001),
         b((0.17, 0.005, 0.030), (0.004, -0.043, 0.026), RUST, (0.12, 0, -0.4), 0.001)]
    p.append(cyl(0.011, 0.19, (0.012, 0.012, 0.033), BODY, (0, pi * 0.5 - 0.06, 0.7), 18))
    p.append(torus(0.0118, 0.0028, (0.079, 0.068, 0.027), (0, pi * 0.5, 0.7), RUST, 18, 6))
    for i in range(3):
        x = -0.06 + i * 0.06
        p.append(cyl(0.0048, 0.004, (x, 0.020 + x * 0.12, 0.0080), DARK, seg=12))
    finish_asset(p, "PK_ScrapIron")


def scrap_mix():
    p = [P.sheet_mesh("Xapa", 0.15, 0.11, 10, 8, 0.010, RUST, 0.0014, True, 1.3, 0.030, 0.003)]
    r_out, teeth = 0.030, 14
    gear = []
    for i in range(teeth * 4):
        a = i * tau / (teeth * 4)
        r = r_out if i % 4 in (1, 2) else r_out * 0.84
        gear.append((r * cos(a), r * sin(a)))
    p += [prism_xy(gear, -0.004, 0.004, BODY, 0.0006, (-0.030, -0.018, 0.030), (0.5, 0.2, 0)),
          cyl(0.011, 0.014, (-0.030, -0.018, 0.030), ACCENT, (0.5, 0.2, 0), 20, 0.001)]
    p[-1].name = "Boixa"
    for i in range(9):
        p.append(torus(0.0095, 0.0016, (0.018 + i * 0.0046, 0.010, 0.030), (0, pi * 0.5 + 0.18, 0.4), ACCENT, 18, 6))
    p += [bar3((-0.060, 0.045, 0.026), (0.050, 0.030, 0.034), 0.010, 0.004, BODY, 0.0008),
          cyl(0.006, 0.070, (0.045, -0.034, 0.022), RUST, (0, pi * 0.5, -0.5), 14)]
    nut(p, 0.010, -0.040, 0.026, 0.009, (0.3, 0.2, 0))
    finish_asset(p, "PK_ScrapMix")


def screws():
    p = [lathe([(0, 0), (0.030, 0), (0.033, 0.002), (0.035, 0.020), (0.0365, 0.021), (0.0365, 0.0225), (0.0335, 0.0225),
                (0.0315, 0.0035), (0, 0.0035)], RUST, 36, (-0.010, 0.012, 0))]
    rng = random.Random(9)
    for i in range(13):
        a = rng.uniform(0, tau)
        r = rng.uniform(0, 0.013)
        screw(p, -0.010 + r * cos(a), 0.012 + r * sin(a), 0.008 + 0.0014 * i, rng.uniform(0, tau), 0.026)
    screw(p, 0.036, -0.022, 0.0060, 0.5)
    screw(p, 0.010, -0.036, 0.0060, 2.8)
    nut(p, 0.044, 0.004, 0.0032)
    nut(p, -0.032, -0.036, 0.0032)
    nut(p, 0.030, -0.040, 0.0032, 0.006)
    finish_asset(p, "PK_Screws")


def toolbox():
    p = [b((0.32, 0.15, 0.10), (0, 0, 0.052), SEAL, bevel=0.006, segs=3),
         b((0.322, 0.152, 0.007), (0, 0, 0.1035), DARK, bevel=0.001)]
    lid = [(-0.075, 0), (0.075, 0), (0.075, 0.018), (0.034, 0.046), (-0.034, 0.046), (-0.075, 0.018)]
    p.append(prism_xz(lid, 0.32, 0.0, SEAL, 0.003, (0, 0, 0.106), (0, 0, pi * 0.5)))
    p.append(b((0.150, 0.016, 0.014), (0, 0, 0.184), DARK, bevel=0.006, segs=3))
    for sx in (-0.072, 0.072):
        p.append(b((0.008, 0.012, 0.036), (sx, 0, 0.166), ACCENT, bevel=0.002))
        p += [b((0.030, 0.006, 0.040), (sx * 1.35, -0.0775, 0.108), ACCENT, bevel=0.0015),
              b((0.020, 0.006, 0.012), (sx * 1.35, -0.081, 0.094), ACCENT, bevel=0.0015)]
    for sx in (-0.156, 0.156):
        for sy in (-0.070, 0.070):
            p.append(b((0.018, 0.018, 0.098), (sx, sy, 0.051), ACCENT, bevel=0.004))
    p.append(b((0.090, 0.0014, 0.030), (0, -0.0757, 0.050), LABEL, bevel=0.0004))
    # Clau anglesa recolzada a davant.
    p += [bar3((-0.090, -0.100, 0.005), (0.050, -0.112, 0.005), 0.014, 0.006, ACCENT, 0.002),
          b((0.028, 0.012, 0.008), (0.064, -0.103, 0.005), ACCENT, (0, 0, 0.35), 0.002),
          b((0.028, 0.012, 0.008), (0.062, -0.125, 0.005), ACCENT, (0, 0, -0.45), 0.002),
          torus(0.010, 0.004, (-0.096, -0.0995, 0.005), mat_name=ACCENT, major_seg=18, minor_seg=6)]
    finish_asset(p, "PK_Toolbox")


def powder():
    p = [lathe([(0, 0), (0.040, 0), (0.042, 0.002), (0.042, 0.092), (0.040, 0.096), (0.026, 0.102), (0.024, 0.104), (0.024, 0.110), (0, 0.110)], BODY, 40),
         lathe([(0, 0.108), (0.027, 0.108), (0.028, 0.110), (0.028, 0.124), (0.026, 0.127), (0, 0.127)], DARK, 28),
         torus(0.0424, 0.0014, (0, 0, 0.004), mat_name=ACCENT, major_seg=40, minor_seg=6),
         torus(0.0424, 0.0014, (0, 0, 0.092), mat_name=ACCENT, major_seg=40, minor_seg=6)]
    P.label_band(p, 0.0428, 0.048, 0.056)
    p.append(prism_xz([(0, 0.020), (0.017, -0.010), (-0.017, -0.010)], 0.0014, 0.0, SEAL, 0.0, (0, -0.0434, 0.050)))
    p.append(lathe([(0, 0), (0.026, 0), (0.018, 0.005), (0.007, 0.011), (0, 0.012)], INK, 24, (0.056, -0.034, 0)))
    finish_asset(p, "PK_Powder")


def plastic():
    p = []
    for i, (w, d, yaw, m) in enumerate([(0.17, 0.12, 0.1, BODY), (0.15, 0.11, -0.25, ACCENT), (0.13, 0.12, 0.4, BODY)]):
        p.append(b((w, d, 0.004), (0, 0, 0.0025 + i * 0.0052), m, (0, 0, yaw), 0.0012))
    p.append(lathe([(0, 0), (0.026, 0), (0.030, 0.004), (0.030, 0.060), (0.024, 0.074), (0.012, 0.080), (0.012, 0.092), (0, 0.092)],
                   BODY, 28, (0.014, 0.008, 0.016)))
    p.append(cyl(0.0140, 0.014, (0.014, 0.008, 0.110), SEAL, seg=24, bevel=0.0015))
    p.append(torus(0.0302, 0.0012, (0.014, 0.008, 0.040), mat_name=ACCENT, major_seg=28, minor_seg=5))
    p.append(cyl(0.007, 0.11, (-0.045, -0.012, 0.024), DARK, (0, pi * 0.5, 0.9), 16))
    finish_asset(p, "PK_Plastic")


def leather():
    prof, z = [], 0
    p = []
    for i in range(4):
        r = 0.012 + i * 0.0062
        p.append(lathe([(r, -0.085 + 0.003 * (i % 2)), (r + 0.0044, -0.085), (r + 0.0044, 0.085), (r, 0.085 - 0.003 * (i % 2)), (r, -0.085)],
                       BODY if i % 2 else FOOD, 36, (0, 0, 0.0352), SIDE))
    p.append(P.sheet_mesh("Solapa", 0.166, 0.085, 10, 6, 0.0025, BODY, 0.0036, False, 2.0, 0.004, 0.0012))
    p[-1].location = (0, -0.044, 0.0036)
    for sx in (-0.045, 0.045):
        p.append(torus(0.0362, 0.0024, (sx, 0, 0.0352), SIDE, STAIN, 36, 6))
        p.append(sphere(0.005, (sx, -0.022, 0.066), STAIN, (1.4, 1, 0.8), 12, 8))
    finish_asset(p, "PK_Leather")


# --- Menjar ------------------------------------------------------------------

def ration():
    p = [b((0.115, 0.078, 0.042), (0, 0, 0.022), BODY, bevel=0.010, segs=4),
         b((0.117, 0.080, 0.004), (0, 0, 0.040), ACCENT, bevel=0.0015),
         b((0.106, 0.070, 0.003), (0, 0, 0.0440), BODY, bevel=0.0014),
         b((0.066, 0.040, 0.0012), (0, 0, 0.0460), LABEL, bevel=0.0003)]
    p += [b((0.046 - i * 0.010, 0.004, 0.001), (0, 0.010 - i * 0.010, 0.0469), INK, bevel=0.0002) for i in range(3)]
    p += [torus(0.008, 0.0014, (0.044, 0, 0.0470), mat_name=ACCENT, major_seg=18, minor_seg=6)]
    for i in range(3):
        p.append(b((0.052, 0.052, 0.007), (0.060, -0.050, 0.0045 + i * 0.0078), FOOD, (0, 0, 0.3 + i * 0.12), 0.0022))
    finish_asset(p, "PK_Ration")


def milk():
    p = [lathe([(0, 0), (0.036, 0), (0.040, 0.005), (0.040, 0.120), (0.034, 0.142), (0.022, 0.164), (0.0205, 0.180), (0.0235, 0.184),
                (0.0235, 0.190), (0, 0.190)], GLASS, 36),
         lathe([(0, 0.004), (0.0365, 0.004), (0.0365, 0.120), (0.031, 0.141), (0.019, 0.162), (0, 0.162)], LABEL, 32),
         lathe([(0, 0.186), (0.0255, 0.186), (0.0255, 0.191), (0.022, 0.196), (0, 0.197)], FOIL, 28),
         torus(0.0410, 0.0010, (0, 0, 0.110), mat_name=GLASS, major_seg=32, minor_seg=5),
         torus(0.0410, 0.0010, (0, 0, 0.020), mat_name=GLASS, major_seg=32, minor_seg=5)]
    finish_asset(p, "PK_Milk")


def eggs():
    p = [lathe([(0, 0.004), (0.050, 0.004), (0.074, 0.020), (0.082, 0.042), (0.086, 0.043), (0.084, 0.036), (0.076, 0.014), (0.052, 0), (0, 0)], BODY, 40)]
    for i in range(6):
        p.append(torus(0.060 + i * 0.0048, 0.0038, (0, 0, 0.006 + i * 0.0066), mat_name=BODY if i % 2 else ACCENT, major_seg=44, minor_seg=6))
    rng = random.Random(2)
    spots = [(0.036 * cos(i * tau / 6), 0.036 * sin(i * tau / 6), 0.030) for i in range(6)] + [(0, 0, 0.034), (0.014, 0.012, 0.062)]
    for i, (x, y, z) in enumerate(spots):
        e = lathe([(0, -0.026), (0.010, -0.0238), (0.0170, -0.0165), (0.0205, -0.006), (0.0205, 0.002), (0.0180, 0.013), (0.0120, 0.0225), (0.0055, 0.0272), (0, 0.0285)],
                  FOOD if i % 3 else LABEL, 24, (x, y, z), (rng.uniform(0.9, 1.5), rng.uniform(-0.3, 0.3), rng.uniform(0, tau)))
        p.append(e)
    finish_asset(p, "PK_Eggs")


def cheese():
    cut = radians(62)
    n = 30
    ring = [(0.070 * cos(cut + (tau - cut) * i / n), 0.070 * sin(cut + (tau - cut) * i / n)) for i in range(n + 1)]
    inner = [(x * 0.965, y * 0.965) for x, y in ring]
    p = [prism_xy([(0, 0)] + ring, 0.002, 0.050, BODY, 0.0025),
         prism_xy([(0.003, 0.002)] + inner, 0.0045, 0.0475, FOOD, 0.0)]
    # Falca separada, amb la crosta a fora.
    w = [(0.068 * cos(cut * i / 8), 0.068 * sin(cut * i / 8)) for i in range(9)]
    p += [prism_xy([(0, 0)] + w, 0.002, 0.050, FOOD, 0.0015, (0.030, 0.012, 0)),
          prism_xy([(x * 0.985, y * 0.985) for x, y in w] + [(x * 1.03, y * 1.03) for x, y in reversed(w)], 0.0015, 0.0505, BODY, 0.0006, (0.030, 0.012, 0))]
    rng = random.Random(5)
    for i in range(8):
        t = rng.uniform(0.2, 0.85) * 0.068
        p.append(sphere(rng.uniform(0.0014, 0.0030), (0.030 + t, 0.0119, rng.uniform(0.010, 0.042)), STAIN, (1, 0.25, 1), 10, 6))
    p.append(cyl(0.088, 0.010, (0.010, 0, -0.004), STAIN, seg=40, bevel=0.003))
    P.place_parts(p, (0, 0, 0.009))
    finish_asset(p, "PK_Cheese")


def vegetables():
    p = []
    for i, (x, y, yaw, z) in enumerate([(-0.030, -0.020, 0.10, 0.014), (-0.026, 0.010, -0.06, 0.014), (-0.028, -0.005, 0.03, 0.036)]):
        rot = (0, -pi * 0.5, yaw)
        p.append(lathe([(0, 0), (0.010, 0.001), (0.0135, 0.007), (0.0130, 0.030), (0.0095, 0.070), (0.0050, 0.105), (0.0012, 0.126), (0, 0.128)],
                       ACCENT, 20, (x + 0.05, y, z), rot))
        for k in range(4):
            p.append(torus(0.0128 - k * 0.0018, 0.0004, (x + 0.05 - (0.014 + k * 0.020) * cos(yaw), y - (0.014 + k * 0.020) * sin(yaw), z), rot, STAIN, 18, 4))
        for k in range(5):
            a = -0.5 + k * 0.25
            tip = (x + 0.05 + 0.060 * cos(a), y + 0.050 * sin(a), z + 0.010 + 0.005 * (k % 2))
            p.append(bar3((x + 0.05, y, z), tip, 0.0026, 0.0026, BODY, 0.0006))
            for q in range(4):
                f = 0.45 + q * 0.18
                p.append(sphere(0.0068, (x + 0.05 + (tip[0] - x - 0.05) * f, y + (tip[1] - y) * f, z + (tip[2] - z) * f + 0.002), BODY, (1.4, 0.9, 0.35), 10, 6))
    for x, y, r in ((0.020, -0.056, 0.026), (-0.034, -0.060, 0.022)):
        p.append(lathe([(0, r * 0.10), (r * 0.35, 0.0), (r * 0.85, r * 0.35), (r, r * 0.85), (r * 0.85, r * 1.35), (r * 0.45, r * 1.60), (0, r * 1.48)], SEAL, 28, (x, y, 0)))
        for k in range(5):
            a = k * tau / 5
            p.append(sphere(r * 0.24, (x + r * 0.26 * cos(a), y + r * 0.26 * sin(a), r * 1.60), BODY, (1.5 if k % 2 else 1.1, 0.7, 0.2), 10, 6))
        p.append(cyl(r * 0.07, r * 0.4, (x, y, r * 1.72), BODY, (0.2, 0.1, 0), 8))
    finish_asset(p, "PK_Vegetables")


# --- Missió ------------------------------------------------------------------

def radio():
    p = [b((0.092, 0.040, 0.180), (0, 0, 0.092), BODY, bevel=0.006, segs=3),
         b((0.080, 0.003, 0.070), (0, -0.0205, 0.052), DARK, bevel=0.001)]
    p += [b((0.070, 0.002, 0.003), (0, -0.0226, 0.024 + i * 0.0080), ACCENT, bevel=0.0006) for i in range(8)]
    p += [b((0.056, 0.003, 0.026), (0, -0.0206, 0.118), LABEL, bevel=0.001),
          b((0.0015, 0.0012, 0.022), (0.010, -0.0226, 0.118), SEAL, bevel=0.0003)]
    p += [b((0.0010, 0.0010, 0.007), (-0.024 + i * 0.006, -0.0225, 0.111), INK, bevel=0.0002) for i in range(9)]
    for sx, r in ((-0.024, 0.010), (0.022, 0.012)):
        p += [cyl(r, 0.012, (sx, -0.024, 0.154), ACCENT, FLAT, 24, 0.0015),
              b((0.0018, 0.003, r), (sx, -0.0305, 0.154 + r * 0.4), DARK, bevel=0.0004)]
    p += [cyl(0.0075, 0.016, (0.032, 0.006, 0.189), DARK, seg=18, bevel=0.001),
          cyl(0.0034, 0.110, (0.032, 0.006, 0.250), ACCENT, seg=12), cyl(0.0022, 0.080, (0.032, 0.006, 0.344), ACCENT, seg=10),
          sphere(0.0042, (0.032, 0.006, 0.385), DARK, segments=12, rings=8),
          b((0.008, 0.022, 0.040), (-0.049, 0, 0.115), DARK, bevel=0.003)]
    for sx in (-0.040, 0.040):
        for z in (0.010, 0.174):
            p.append(cyl(0.0028, 0.002, (sx, -0.0206, z), ACCENT, FLAT, 10))
    P.place_parts(p, (0, 0, 0.0))
    finish_asset(p, "PK_Radio")


def core():
    p = [lathe([(0, 0), (0.040, 0), (0.044, 0.004), (0.044, 0.018), (0.034, 0.024), (0.030, 0.026), (0, 0.026)], BODY, 40),
         lathe([(0, 0.116), (0.030, 0.116), (0.034, 0.118), (0.044, 0.124), (0.044, 0.138), (0.040, 0.142), (0, 0.142)], BODY, 40),
         lathe([(0, 0.024), (0.021, 0.024), (0.024, 0.040), (0.024, 0.102), (0.021, 0.118), (0, 0.118)], GLASS, 32)]
    for i in range(6):
        a = i * tau / 6
        x, y = 0.036 * cos(a), 0.036 * sin(a)
        p += [cyl(0.0036, 0.100, (x, y, 0.071), ACCENT, seg=12),
              cyl(0.0052, 0.006, (x, y, 0.0255), DARK, seg=6), cyl(0.0052, 0.006, (x, y, 0.1165), DARK, seg=6)]
    p += [torus(0.0365, 0.0030, (0, 0, z), mat_name=DARK, major_seg=40, minor_seg=8) for z in (0.052, 0.090)]
    p += [torus(0.0445, 0.0012, (0, 0, z), mat_name=ACCENT, major_seg=40, minor_seg=5) for z in (0.011, 0.131)]
    p.append(cyl(0.012, 0.010, (0, 0, 0.146), ACCENT, seg=24, bevel=0.002))
    finish_asset(p, "PK_SentinelCore")


def crucifix():
    p = [b((0.026, 0.012, 0.230), (0, 0, 0.142), BODY, bevel=0.003),
         b((0.130, 0.012, 0.026), (0, 0, 0.190), BODY, bevel=0.003)]
    for x, z, s in ((0, 0.258, 1), (-0.066, 0.190, 1), (0.066, 0.190, 1)):
        p += [sphere(0.0090, (x, 0, z), GOLD, (1, 0.7, 1), 16, 10)]
    n = 12
    for i in range(n):
        a = i * tau / n + tau / 24
        if min(abs(sin(a)), abs(cos(a))) > 0.2:
            p.append(bar3((0.012 * cos(a), -0.002, 0.190 + 0.012 * sin(a)), (0.032 * cos(a), -0.002, 0.190 + 0.032 * sin(a)), 0.0026, 0.0026, GOLD, 0.0008))
    # Figura: cap, tronc, braços i cames en volum continu suau.
    p += [sphere(0.0072, (0.002, -0.0125, 0.207), GOLD, (0.9, 0.95, 1.2), 16, 10),
          lathe([(0, 0), (0.0066, 0.002), (0.0072, 0.010), (0.0064, 0.020), (0.0092, 0.036), (0.0085, 0.044), (0.003, 0.048), (0, 0.048)], GOLD, 18, (0, -0.0105, 0.152)),
          lathe([(0, 0), (0.0095, 0.001), (0.0088, 0.014), (0, 0.016)], ACCENT, 16, (0, -0.0105, 0.143))]
    for s in (-1, 1):
        p += [bar3((s * 0.007, -0.011, 0.193), (s * 0.030, -0.010, 0.198), 0.0048, 0.0048, GOLD, 0.002),
              bar3((s * 0.029, -0.010, 0.198), (s * 0.050, -0.009, 0.203), 0.0040, 0.0040, GOLD, 0.0018),
              bar3((s * 0.0036, -0.011, 0.146), (s * 0.0048, -0.014, 0.116), 0.0066, 0.0066, GOLD, 0.003),
              bar3((s * 0.0046, -0.014, 0.117), (s * 0.0014, -0.010, 0.084), 0.0052, 0.0052, GOLD, 0.0024)]
    p.append(b((0.024, 0.002, 0.012), (0, -0.0070, 0.234), LABEL, bevel=0.0005))
    p += [b((0.090, 0.056, 0.014), (0, 0, 0.007), BODY, bevel=0.004), b((0.060, 0.038, 0.016), (0, 0, 0.021), BODY, bevel=0.004),
          b((0.091, 0.057, 0.0022), (0, 0, 0.0142), GOLD, bevel=0.0006)]
    finish_asset(p, "PK_Crucifix")


BUILDERS = [
    ("PK_FirstAid", first_aid), ("PK_Bandage", bandage), ("PK_Remedy", remedy), ("PK_Chalk", pills),
    ("PK_AmmoBox", ammo_box), ("PK_Shells", shells), ("PK_Battery", battery),
    ("PK_ScrapIron", scrap_iron), ("PK_ScrapMix", scrap_mix), ("PK_Screws", screws), ("PK_Toolbox", toolbox),
    ("PK_Powder", powder), ("PK_Plastic", plastic), ("PK_Leather", leather),
    ("PK_Ration", ration), ("PK_Milk", milk), ("PK_Eggs", eggs), ("PK_Cheese", cheese), ("PK_Vegetables", vegetables),
    ("PK_Radio", radio), ("PK_SentinelCore", core), ("PK_Crucifix", crucifix),
]


if __name__ == "__main__":
    wanted = set(sys.argv[sys.argv.index("--") + 1:]) if "--" in sys.argv else None
    for name, fn in BUILDERS:
        if wanted and name not in wanted:
            continue
        print("=== BUILD", name)
        L.new_scene()
        fn()
    print("PROVISIONS FETES")
