# ATENCIÓ: generador antic. Només és vàlid per a BH_StripWindow; no s'ha de
# tornar a executar per a la resta (vegeu furniture_source/README.md).
"""Biblioteca de geometria per als assets Brutalistes/Racionalistes de l'Hospital.

Reutilitza `mansion_builder_lib` (bisells dirigits, torns, barres, màscares de
vèrtex i exportació GLB) amb una paleta de materials hospitalària.
"""
import sys
import importlib
from math import radians, sin, cos, pi, tau

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere, prism_xz,
                                 prism_xy, frustum, chamfered_frustum, join, finish_asset)

HOSP_ROOT = r"F:\FIB\fib\assets\models\hospital_brutalist"
L.ROOT = HOSP_ROOT

L.MATERIALS.update({
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_HospitalWhite": ((0.60, 0.60, 0.54, 1.0), 0.58, 0.0),
    "MAT_HospitalGreen": ((0.15, 0.30, 0.23, 1.0), 0.52, 0.0),
    "MAT_LaminateTeal": ((0.10, 0.27, 0.26, 1.0), 0.34, 0.0),
    "MAT_EnamelWhite": ((0.64, 0.64, 0.58, 1.0), 0.26, 0.15),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Mattress": ((0.42, 0.43, 0.36, 1.0), 0.94, 0.0),
    "MAT_Curtain": ((0.20, 0.36, 0.31, 1.0), 0.95, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.9, 0.0),
    "MAT_GlassWindow": ((0.035, 0.055, 0.065, 1.0), 0.10, 0.35),
    "MAT_ScreenGreen": ((0.08, 0.26, 0.20, 1.0), 0.2, 0.0),
    "MAT_RedLight": ((0.60, 0.05, 0.03, 1.0), 0.35, 0.0),
    "MAT_ColdLight": ((0.68, 0.80, 0.76, 1.0), 0.25, 0.0),
    "MAT_Blood": ((0.12, 0.02, 0.015, 1.0), 0.38, 0.0),
    "MAT_ConcreteWet": ((0.18, 0.20, 0.18, 1.0), 0.42, 0.0),
    "MAT_ConcreteSpalled": ((0.42, 0.40, 0.35, 1.0), 0.92, 0.0),
    "MAT_ScreenFabric": ((0.22, 0.34, 0.33, 1.0), 0.95, 0.0),
    "MAT_YellowPaint": ((0.58, 0.44, 0.12, 1.0), 0.55, 0.0),
    "MAT_StainedSteel": ((0.22, 0.24, 0.23, 1.0), 0.55, 0.8),
})


def wheel(loc, radius, width=0.06, tire="MAT_Iron", hub="MAT_Chrome"):
    x, y, z = loc
    return [
        cylinder(radius, width, (x, y, z), (0, pi * 0.5, 0), tire, segments=20, bevel=0.008),
        cylinder(radius * 0.42, width + 0.025, (x, y, z), (0, pi * 0.5, 0), hub, segments=14),
    ]


def caster(loc, radius=0.05, width=0.04):
    x, y, z = loc
    p = wheel((x, y, z), radius, width, "MAT_Iron", "MAT_Rust")
    p.append(box((0.035, width + 0.03, radius * 1.6), (x, y, z + radius * 1.5), mat_name="MAT_Steel", bevel=0.006))
    return p


# ---------------------------------------------------------------------------
# 1. Llit d'hospital
# ---------------------------------------------------------------------------
def bh_hospital_bed():
    p = []
    # Bastidor i potes
    for sx in (-1, 1):
        p.append(box((0.055, 0.055, 0.62), (sx * 0.47, -1.02, 0.31), mat_name="MAT_Steel", bevel=0.01))
        p.append(box((0.055, 0.055, 1.12), (sx * 0.47, 1.02, 0.56), mat_name="MAT_Steel", bevel=0.01))
        for sy in (-0.86, 0.86):
            p.extend(caster((sx * 0.42, sy, 0.065), 0.065, 0.045))
            p.append(box((0.05, 0.05, 0.13), (sx * 0.42, sy, 0.17), mat_name="MAT_Steel", bevel=0.008))
        # Barana lateral plegable
        p.append(box((0.035, 1.50, 0.035), (sx * 0.50, -0.05, 0.88), mat_name="MAT_Steel", bevel=0.008))
        for sy in (-0.62, 0.0, 0.62):
            p.append(box((0.025, 0.025, 0.22), (sx * 0.50, sy, 0.76), mat_name="MAT_Chrome", bevel=0.006))
    # Capçal i peus (xapa blanca esmaltada amb bonys)
    p.append(box((1.00, 0.055, 0.56), (0, 1.04, 0.86), mat_name="MAT_EnamelWhite", bevel=0.035))
    p.append(box((0.98, 0.05, 0.42), (0, -1.04, 0.78), mat_name="MAT_EnamelWhite", bevel=0.03))
    p.append(box((0.94, 0.035, 0.035), (0, 1.06, 1.15), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.10, 0.02, 0.30), (0.38, 1.07, 0.86), mat_name="MAT_Rust", bevel=0.004))
    # Bastida inferior i matalàs
    p.append(box((0.92, 1.98, 0.05), (0, 0, 0.60), mat_name="MAT_Steel", bevel=0.01))
    for sy in (-0.70, 0.0, 0.70):
        p.append(box((0.94, 0.045, 0.045), (0, sy, 0.55), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.88, 1.94, 0.15), (0, 0, 0.70), mat_name="MAT_Mattress", bevel=0.055, segs=2))
    p.append(box((0.88, 0.56, 0.055), (0, -0.68, 0.795), mat_name="MAT_Curtain", bevel=0.025, segs=2))
    p.append(box((0.54, 0.34, 0.11), (0, 0.70, 0.815), rot=(radians(-5), 0, 0), mat_name="MAT_Mattress", bevel=0.045, segs=2))
    # Manovella i mànec
    p.append(cylinder(0.015, 0.38, (0.72, -1.02, 0.5), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome", segments=10))
    p.append(box((0.04, 0.04, 0.16), (0.90, -1.02, 0.5), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.12, 0.02, 0.02), (0.96, -1.02, 0.565), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_HospitalBed")


# ---------------------------------------------------------------------------
# 2. Suero
# ---------------------------------------------------------------------------
def bh_iv_stand():
    p = []
    for i in range(5):
        a = tau * i / 5.0
        tip = (cos(a) * 0.28, sin(a) * 0.28, 0.075)
        p.append(bar3((0, 0, 0.10), tip, 0.03, 0.03, "MAT_Steel", 0.006, "PotaSuero"))
        p.extend(wheel((tip[0], tip[1], 0.045), 0.038, 0.03, "MAT_Iron", "MAT_Rust"))
    p.append(cylinder(0.035, 0.14, (0, 0, 0.13), mat_name="MAT_Steel", segments=14))
    p.append(cylinder(0.019, 1.85, (0, 0, 1.06), mat_name="MAT_Chrome", segments=14))
    p.append(cylinder(0.032, 0.07, (0, 0, 1.92), mat_name="MAT_Chrome", segments=14))
    p.append(box((0.38, 0.02, 0.018), (0, 0, 1.873), mat_name="MAT_Chrome", bevel=0.005))
    p.append(box((0.02, 0.38, 0.018), (0, 0, 1.867), mat_name="MAT_Chrome", bevel=0.005))
    for sx in (-1, 1):
        p.append(sphere(0.018, (sx * 0.19, 0, 1.87), mat_name="MAT_Chrome", segments=10, rings=5))
        for sy in (-1, 1):
            hx = sx * 0.19 + (0.0 if sy < 0 else 0.008)
            p.append(bar3((hx, 0, 1.87), (hx, sy * 0.05, 1.80), 0.014, 0.014, "MAT_Chrome", 0.003, "Ganxo"))
    # Bossa de sèrum i via
    p.append(box((0.16, 0.055, 0.28), (0.22, 0, 1.64), mat_name="MAT_GlassDirty", bevel=0.025, segs=2))
    p.append(box((0.06, 0.04, 0.06), (0.22, 0, 1.80), mat_name="MAT_Steel", bevel=0.008))
    p.append(bar3((0.22, 0, 1.50), (0.21, 0.06, 1.26), 0.012, 0.012, "MAT_GlassDirty", 0.003, "Tub"))
    p.append(cylinder(0.022, 0.09, (0.21, 0.06, 1.20), mat_name="MAT_GlassDirty", segments=12))
    p.append(bar3((0.21, 0.06, 1.15), (0.12, 0.08, 0.92), 0.012, 0.012, "MAT_GlassDirty", 0.003, "Tub"))
    # Bomba d'infusió
    p.append(box((0.15, 0.11, 0.20), (0, -0.06, 1.22), mat_name="MAT_EnamelWhite", bevel=0.015))
    p.append(box((0.10, 0.012, 0.06), (0, -0.12, 1.26), mat_name="MAT_ScreenGreen", bevel=0.003))
    return finish_asset(p, "BH_IVStand")


# ---------------------------------------------------------------------------
# 3. Tauleta de nit
# ---------------------------------------------------------------------------
def bh_bedside_cabinet():
    p = []
    p.append(box((0.42, 0.38, 0.10), (0, 0, 0.08), mat_name="MAT_Steel", bevel=0.01))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.17, sy * 0.15, 0.038), 0.038, 0.028))
    p.append(box((0.46, 0.42, 0.62), (0, 0, 0.44), mat_name="MAT_EnamelWhite", bevel=0.025))
    p.append(box((0.48, 0.44, 0.035), (0, 0, 0.7675), mat_name="MAT_HospitalWhite", bevel=0.012))
    # Calaix i porta
    p.append(box((0.40, 0.028, 0.15), (0, -0.215, 0.62), mat_name="MAT_EnamelWhite", bevel=0.012))
    p.append(box((0.16, 0.028, 0.022), (0, -0.238, 0.62), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.40, 0.028, 0.40), (0, -0.215, 0.34), mat_name="MAT_EnamelWhite", bevel=0.012))
    p.append(box((0.022, 0.03, 0.14), (0.14, -0.238, 0.47), mat_name="MAT_Steel", bevel=0.006))
    # Ronya i cops
    p.append(box((0.20, 0.012, 0.10), (-0.10, -0.232, 0.16), mat_name="MAT_Rust", bevel=0.003))
    p.append(box((0.44, 0.03, 0.15), (0, 0.20, 0.155), mat_name="MAT_Rust", bevel=0.004))
    # Objectes sobre la tauleta
    p.append(box((0.26, 0.18, 0.022), (-0.05, 0.0, 0.796), mat_name="MAT_Steel", bevel=0.008))
    p.append(lathe([(0.0, 0.0), (0.035, 0.0), (0.035, 0.12), (0.02, 0.15), (0.022, 0.17), (0.0, 0.17)],
                   mat_name="MAT_GlassDirty", segments=14, loc=(0.09, 0.02, 0.785)))
    p.append(box((0.13, 0.10, 0.03), (-0.10, -0.02, 0.82), rot=(0, 0, radians(12)), mat_name="MAT_Paper", bevel=0.005))
    return finish_asset(p, "BH_BedsideCabinet")


# ---------------------------------------------------------------------------
# 4. Monitor de terra
# ---------------------------------------------------------------------------
def bh_floor_monitor():
    p = []
    for i in range(5):
        a = tau * i / 5.0
        tip = (cos(a) * 0.25, sin(a) * 0.25, 0.08)
        p.append(bar3((0, 0, 0.11), tip, 0.032, 0.032, "MAT_Steel", 0.006, "PotaMonitor"))
        p.extend(wheel((tip[0], tip[1], 0.048), 0.042, 0.032, "MAT_Iron", "MAT_Rust"))
    p.append(cylinder(0.035, 0.12, (0, 0, 0.14), mat_name="MAT_Steel", segments=14))
    p.append(cylinder(0.022, 1.04, (0, 0, 0.66), mat_name="MAT_Chrome", segments=14))
    p.append(box((0.50, 0.10, 0.34), (0, 0, 1.34), mat_name="MAT_Steel", bevel=0.03, segs=2))
    p.append(box((0.42, 0.012, 0.25), (0, -0.057, 1.35), mat_name="MAT_ScreenGreen", bevel=0.004))
    p.append(box((0.38, 0.04, 0.22), (0, 0.068, 1.34), mat_name="MAT_EnamelWhite", bevel=0.012))
    for i in range(3):
        p.append(cylinder(0.015, 0.02, (-0.12 + i * 0.06, -0.062, 1.18), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Rust", segments=10))
    p.append(bar3((0.12, 0.02, 1.18), (0.17, 0.09, 0.86), 0.016, 0.016, "MAT_Iron", 0.004, "Cable"))
    p.append(bar3((0.17, 0.09, 0.86), (0.06, 0.07, 0.48), 0.016, 0.016, "MAT_Iron", 0.004, "Cable"))
    return finish_asset(p, "BH_FloorMonitor")


# ---------------------------------------------------------------------------
# 5. Llitera
# ---------------------------------------------------------------------------
def bh_stretcher():
    p = []
    for sx in (-1, 1):
        for sy in (-0.72, 0.72):
            p.extend(caster((sx * 0.33, sy, 0.09), 0.085, 0.05))
            p.append(box((0.05, 0.05, 0.20), (sx * 0.33, sy, 0.24), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.045, 1.78, 0.05), (sx * 0.33, 0, 0.61), mat_name="MAT_Steel", bevel=0.01))
        for sy in (-0.55, 0.0, 0.55):
            p.append(box((0.028, 0.028, 0.22), (sx * 0.37, sy, 0.76), mat_name="MAT_Chrome", bevel=0.006))
        p.append(box((0.03, 1.12, 0.03), (sx * 0.37, 0, 0.87), mat_name="MAT_Chrome", bevel=0.006))
    for sy in (-0.72, 0.72):
        p.append(box((0.615, 0.045, 0.05), (0, sy, 0.61), mat_name="MAT_Steel", bevel=0.01))
    # Mànec de conducció i barra dels peus
    p.append(box((0.78, 0.045, 0.045), (0, 1.05, 0.97), mat_name="MAT_Chrome", bevel=0.012))
    for sx in (-1, 1):
        p.append(bar3((sx * 0.33, 0.80, 0.62), (sx * 0.33, 1.05, 0.97), 0.04, 0.04, "MAT_Steel", 0.008, "Mane"))
    p.append(box((0.68, 0.04, 0.04), (0, -1.03, 0.84), mat_name="MAT_Chrome", bevel=0.008))
    for sx in (-1, 1):
        p.append(bar3((sx * 0.33, -0.78, 0.62), (sx * 0.33, -1.03, 0.84), 0.035, 0.035, "MAT_Steel", 0.008, "Barra"))
    # Matalàs, coixí i corretges
    p.append(box((0.68, 1.88, 0.11), (0, 0, 0.70), mat_name="MAT_Curtain", bevel=0.04, segs=2))
    p.append(box((0.50, 0.32, 0.09), (0, 0.68, 0.79), rot=(radians(-6), 0, 0), mat_name="MAT_Mattress", bevel=0.04, segs=2))
    for sy in (-0.35, 0.15):
        p.append(box((0.70, 0.055, 0.018), (0, sy, 0.762), mat_name="MAT_Iron", bevel=0.004))
    # Bomba d'oxigen sota el llit
    p.append(cylinder(0.075, 0.46, (0, 0.25, 0.50), rot=(pi * 0.5, 0, 0), mat_name="MAT_EnamelWhite", segments=16))
    p.append(cylinder(0.03, 0.08, (0, 0.50, 0.50), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=10))
    p.append(box((0.44, 0.04, 0.03), (0, 0.28, 0.40), mat_name="MAT_Rust", bevel=0.006))
    return finish_asset(p, "BH_Stretcher")


# ---------------------------------------------------------------------------
# 6. Cadira de rodes
# ---------------------------------------------------------------------------
def bh_wheelchair():
    p = []
    # Rodes grans, llantes i radis
    for sx in (-1, 1):
        wx = sx * 0.34
        p.append(torus(0.285, 0.032, (wx, 0.02, 0.32), rot=(0, pi * 0.5, 0), mat_name="MAT_Iron",
                       major_seg=28, minor_seg=8))
        p.append(torus(0.255, 0.018, (wx, 0.02, 0.32), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome",
                       major_seg=28, minor_seg=6))
        p.append(torus(0.20, 0.012, (sx * 0.375, 0.02, 0.32), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome",
                       major_seg=24, minor_seg=6))
        p.append(cylinder(0.05, 0.075, (wx, 0.02, 0.32), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome", segments=16))
        for i in range(8):
            a = tau * i / 8.0
            p.append(bar3((wx, 0.02 + cos(a) * 0.045, 0.32 + sin(a) * 0.045),
                          (wx, 0.02 + cos(a) * 0.255, 0.32 + sin(a) * 0.255),
                          0.014, 0.014, "MAT_Steel", 0.003, "Radi"))
        # Roda petita davantera
        p.extend(wheel((sx * 0.20, -0.33, 0.085), 0.085, 0.04, "MAT_Iron", "MAT_Rust"))
    # Xassís tubular
    for sx in (-1, 1):
        x = sx * 0.25
        p.append(bar3((x, 0.22, 0.54), (x, -0.22, 0.54), 0.04, 0.04, "MAT_Chrome", 0.009, "Xassis"))
        p.append(bar3((x, 0.24, 0.52), (x, 0.29, 1.02), 0.04, 0.04, "MAT_Chrome", 0.009, "Respatller"))
        p.append(bar3((x, 0.29, 1.02), (x, 0.42, 1.04), 0.035, 0.035, "MAT_Chrome", 0.008, "Mànec"))
        p.append(cylinder(0.025, 0.14, (x, 0.42, 1.04), rot=(0, pi * 0.5, 0), mat_name="MAT_Iron", segments=12))
        p.append(bar3((x, -0.22, 0.54), (x, -0.32, 0.14), 0.04, 0.04, "MAT_Chrome", 0.009, "TubDavanter"))
        p.append(bar3((x, -0.31, 0.18), (sx * 0.18, -0.46, 0.16), 0.03, 0.03, "MAT_Chrome", 0.007, "Reposapeus"))
        p.append(box((0.17, 0.20, 0.025), (sx * 0.18, -0.50, 0.165), rot=(radians(8), 0, 0),
                     mat_name="MAT_Steel", bevel=0.015))
        # Braç i recolzabraç
        p.append(bar3((x, 0.16, 0.56), (sx * 0.28, 0.10, 0.72), 0.03, 0.03, "MAT_Chrome", 0.007, "Brac"))
        p.append(box((0.05, 0.34, 0.035), (sx * 0.28, -0.03, 0.74), mat_name="MAT_Iron", bevel=0.012))
    p.append(bar3((-0.25, -0.22, 0.54), (0.25, -0.22, 0.54), 0.03, 0.03, "MAT_Chrome", 0.007, "Travesser"))
    p.append(bar3((-0.25, 0.20, 0.24), (0.25, -0.20, 0.24), 0.028, 0.028, "MAT_Chrome", 0.006, "Travesser"))
    # Seient i respatller de lona
    p.append(box((0.48, 0.46, 0.045), (0, -0.01, 0.535), mat_name="MAT_LaminateTeal", bevel=0.018))
    p.append(box((0.48, 0.045, 0.46), (0, 0.25, 0.77), rot=(radians(-8), 0, 0), mat_name="MAT_LaminateTeal", bevel=0.018))
    return finish_asset(p, "BH_Wheelchair")


# ---------------------------------------------------------------------------
# 7. Carro de medicació
# ---------------------------------------------------------------------------
def bh_med_cart():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.32, sy * 0.19, 0.062), 0.055, 0.04))
    p.append(box((0.80, 0.52, 0.70), (0, 0, 0.56), mat_name="MAT_EnamelWhite", bevel=0.025))
    for i in range(4):
        z = 0.28 + i * 0.165
        p.append(box((0.72, 0.024, 0.14), (0, -0.267, z), mat_name="MAT_HospitalWhite", bevel=0.01))
        p.append(box((0.22, 0.026, 0.022), (0, -0.29, z), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.84, 0.56, 0.03), (0, 0, 0.925), mat_name="MAT_Steel", bevel=0.008))
    for sy in (-1, 1):
        p.append(box((0.82, 0.022, 0.035), (0, sy * 0.27, 0.955), mat_name="MAT_Steel", bevel=0.006))
        p.append(box((0.22, 0.05, 0.022), (-0.39, sy * 0.20, 0.97), mat_name="MAT_Chrome", bevel=0.006))
    # Nansa de pujada
    for sy in (-0.20, 0.20):
        p.append(bar3((0.40, sy, 0.90), (0.46, sy, 1.02), 0.035, 0.035, "MAT_Chrome", 0.008, "Nansa"))
    p.append(cylinder(0.026, 0.48, (0.46, 0, 1.02), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=12))
    # Medicaments sobre la safata
    p.append(lathe([(0.0, 0.0), (0.045, 0.0), (0.05, 0.05), (0.03, 0.13), (0.03, 0.17), (0.0, 0.17)],
                   mat_name="MAT_GlassDirty", segments=14, loc=(-0.20, 0.02, 0.94)))
    p.append(lathe([(0.0, 0.0), (0.045, 0.0), (0.05, 0.06), (0.03, 0.14), (0.0, 0.14)],
                   mat_name="MAT_GlassDirty", segments=14, loc=(0.10, 0.00, 0.94)))
    p.append(box((0.20, 0.16, 0.07), (0.28, 0.05, 0.975), mat_name="MAT_Paper", bevel=0.008))
    p.append(box((0.22, 0.18, 0.02), (-0.25, -0.15, 0.95), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.74, 0.02, 0.10), (-0.02, 0.265, 0.19), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_MedCart")


# ---------------------------------------------------------------------------
# 8. Carro de neteja
# ---------------------------------------------------------------------------
def bh_cleaning_cart():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.32, sy * 0.19, 0.06), 0.05, 0.038))
        p.append(bar3((sx * 0.34, -0.21, 0.14), (sx * 0.34, -0.21, 0.95), 0.035, 0.035, "MAT_Steel", 0.008, "Post"))
        p.append(bar3((sx * 0.34, 0.21, 0.14), (sx * 0.34, 0.21, 0.95), 0.035, 0.035, "MAT_Steel", 0.008, "Post"))
    p.append(box((0.76, 0.5, 0.05), (0, 0, 0.24), mat_name="MAT_Steel", bevel=0.01))
    for sy in (-1, 1):
        p.append(box((0.76, 0.028, 0.035), (0, sy * 0.21, 0.80), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.72, 0.46, 0.025), (0, 0, 0.66), mat_name="MAT_Steel", bevel=0.008))
    p.append(bar3((-0.34, 0, 0.95), (0.34, 0, 0.95), 0.035, 0.035, "MAT_Steel", 0.008, "Barra"))
    p.append(cylinder(0.025, 0.66, (0, 0, 1.04), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome", segments=12))
    for sx in (-1, 1):
        p.append(bar3((sx * 0.34, 0, 0.95), (sx * 0.34, 0, 1.04), 0.03, 0.03, "MAT_Steel", 0.007, "Suport"))
    # Cubell, fregona i ampolles
    p.append(lathe([(0.0, 0.0), (0.14, 0.0), (0.16, 0.26), (0.15, 0.26), (0.13, 0.02), (0.0, 0.02)],
                   mat_name="MAT_LaminateTeal", segments=20, loc=(-0.17, 0, 0.27)))
    p.append(cylinder(0.11, 0.03, (-0.17, 0, 0.55), mat_name="MAT_Iron", segments=18))
    p.append(bar3((-0.14, 0.04, 0.30), (0.02, 0.22, 1.28), 0.026, 0.026, "MAT_Plywood", 0.006, "Pal"))
    p.append(box((0.30, 0.12, 0.05), (-0.14, 0.04, 0.26), mat_name="MAT_HospitalWhite", bevel=0.012))
    p.append(box((0.28, 0.32, 0.40), (0.20, 0.02, 0.72), mat_name="MAT_HospitalWhite", bevel=0.02))
    p.append(box((0.30, 0.34, 0.035), (0.20, 0.02, 0.94), mat_name="MAT_LaminateTeal", bevel=0.01))
    p.append(lathe([(0.0, 0.0), (0.045, 0.0), (0.05, 0.17), (0.025, 0.23), (0.0, 0.23)],
                   mat_name="MAT_EnamelWhite", segments=14, loc=(0.12, -0.13, 0.675)))
    p.append(cylinder(0.02, 0.06, (0.12, -0.13, 0.93), mat_name="MAT_HospitalGreen", segments=10))
    p.append(box((0.6, 0.4, 0.03), (0.02, 0, 0.72), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_CleaningCart")


# ---------------------------------------------------------------------------
# 9. Taulell de recepció (5,6 m)
# ---------------------------------------------------------------------------
def bh_reception_counter():
    p = []
    # Cos de formigó i sòcol
    p.append(box((5.50, 0.82, 0.10), (0, 0.02, 0.05), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(box((5.60, 0.86, 0.84), (0, 0, 0.52), mat_name="MAT_ConcreteRaw", bevel=0.022))
    # Panells frontals de laminat hospitalari (desgastats) i xapa d'acer
    for i in range(4):
        cx = -2.07 + i * 1.38
        p.append(box((1.30, 0.03, 0.66), (cx, -0.442, 0.56), mat_name="MAT_HospitalWhite", bevel=0.014))
        p.append(box((1.30, 0.028, 0.11), (cx, -0.44, 0.17), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.06, 0.035, 0.50), (cx - 0.60, -0.45, 0.56), mat_name="MAT_HospitalGreen", bevel=0.008))
    # Sobre de formigó polit amb vora d'acer
    p.append(box((5.78, 1.04, 0.075), (0, -0.06, 1.06), mat_name="MAT_ConcreteDark", bevel=0.02))
    p.append(box((5.80, 0.03, 0.035), (0, -0.575, 1.04), mat_name="MAT_Steel", bevel=0.008))
    # Mampara de vidre brut amb muntants d'acer
    for x in (-2.30, -1.15, 0.0, 1.15, 2.30):
        p.append(box((0.045, 0.045, 0.5275), (x, -0.30, 1.34875), mat_name="MAT_Steel", bevel=0.01))
    for x in (-1.72, -0.57, 0.57, 1.72):
        if abs(x - 0.57) < 0.01:
            continue  # pas lliure
        p.append(box((1.08, 0.018, 0.42), (x, -0.30, 1.33), mat_name="MAT_GlassDirty", bevel=0.003))
    p.append(box((2.32, 0.045, 0.045), (0, -0.30, 1.635), mat_name="MAT_Steel", bevel=0.01))
    # Taulell de treball interior i monitors orientats al personal
    p.append(box((5.40, 0.40, 0.045), (0, 0.21, 0.92), mat_name="MAT_Plywood", bevel=0.012))
    for x in (-1.45, 0.35):
        p.append(cylinder(0.03, 0.18, (x, 0.16, 1.03), mat_name="MAT_Steel", segments=12))
        p.append(box((0.46, 0.075, 0.32), (x, 0.16, 1.26), mat_name="MAT_Steel", bevel=0.025))
        p.append(box((0.39, 0.012, 0.24), (x, 0.205, 1.26), mat_name="MAT_ScreenGreen", bevel=0.004))
        p.append(box((0.40, 0.14, 0.025), (x, 0.01, 1.04), rot=(radians(-8), 0, 0), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.26, 0.07, 0.18), (-0.55, 0.05, 1.0), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((0.22, 0.06, 0.05), (-0.55, 0.05, 1.07), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.25, 0.02, 0.33), (1.15, 0.05, 0.955), rot=(0, 0, radians(14)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.21, 0.02, 0.27), (1.10, 0.06, 0.975), rot=(0, 0, radians(-8)), mat_name="MAT_Paper", bevel=0.004))
    # Ronya i cops al formigó
    p.append(box((5.50, 0.035, 0.10), (0, 0.435, 0.12), mat_name="MAT_Rust", bevel=0.006))
    p.append(box((0.55, 0.02, 0.42), (-2.45, -0.445, 0.58), mat_name="MAT_HospitalGreen", bevel=0.008))
    return finish_asset(p, "BH_ReceptionCounter")


# ---------------------------------------------------------------------------
# 10. Banc de sala d'espera (4 places)
# ---------------------------------------------------------------------------
def bh_waiting_bench():
    p = []
    for sx in (-1, 1):
        x = sx * 1.02
        for sy in (-0.20, 0.20):
            p.append(box((0.08, 0.08, 0.558), (x, sy, 0.301), mat_name="MAT_Steel", bevel=0.012))
            p.append(box((0.18, 0.14, 0.022), (x, sy, 0.011), mat_name="MAT_Iron", bevel=0.006))
        p.append(box((0.08, 0.50, 0.07), (x, 0, 0.60), mat_name="MAT_Steel", bevel=0.012))
        p.append(bar3((x, 0.24, 0.60), (x, 0.30, 0.95), 0.06, 0.05, "MAT_Steel", 0.01, "Esquena"))
    p.append(box((2.30, 0.07, 0.08), (0, 0, 0.585), mat_name="MAT_Steel", bevel=0.015))
    p.append(box((2.30, 0.055, 0.055), (0, 0.275, 0.92), mat_name="MAT_Steel", bevel=0.012))
    # Seients i respatllers de fiberglass verd-fosc
    for i in range(4):
        cx = -0.90 + i * 0.60
        p.append(box((0.54, 0.48, 0.055), (cx, -0.03, 0.66), mat_name="MAT_LaminateTeal", bevel=0.03, segs=2))
        p.append(box((0.54, 0.05, 0.40), (cx, 0.255, 0.86), rot=(radians(-8), 0, 0), mat_name="MAT_LaminateTeal", bevel=0.025, segs=2))
        p.append(box((0.40, 0.04, 0.04), (cx, 0.0, 0.61), mat_name="MAT_Steel", bevel=0.008))
    # Reposabracos
    for cx in (-0.60, 0.0, 0.60):
        p.append(bar3((cx, 0.20, 0.60), (cx, -0.05, 0.83), 0.035, 0.035, "MAT_Steel", 0.008, "Brac"))
        p.append(bar3((cx, -0.05, 0.83), (cx, -0.25, 0.83), 0.035, 0.035, "MAT_Steel", 0.008, "Brac"))
        p.append(box((0.05, 0.26, 0.035), (cx, -0.13, 0.845), mat_name="MAT_Iron", bevel=0.012))
    return finish_asset(p, "BH_WaitingBench")


# ---------------------------------------------------------------------------
# 11. Cadira d'oficina
# ---------------------------------------------------------------------------
def bh_office_chair():
    p = []
    for i in range(5):
        a = tau * i / 5.0
        tip = (cos(a) * 0.25, sin(a) * 0.25, 0.075)
        p.append(bar3((0, 0, 0.10), tip, 0.035, 0.035, "MAT_Iron", 0.007, "PotaCadira"))
        p.extend(wheel((tip[0], tip[1], 0.042), 0.038, 0.028, "MAT_Iron", "MAT_Rust"))
    p.append(cylinder(0.03, 0.36, (0, 0, 0.27), mat_name="MAT_Chrome", segments=14))
    p.append(box((0.44, 0.42, 0.07), (0, -0.02, 0.48), mat_name="MAT_LaminateTeal", bevel=0.03, segs=2))
    p.append(box((0.42, 0.06, 0.42), (0, 0.22, 0.78), rot=(radians(-7), 0, 0), mat_name="MAT_LaminateTeal", bevel=0.025, segs=2))
    p.append(bar3((0, 0.17, 0.48), (0, 0.22, 0.62), 0.04, 0.04, "MAT_Steel", 0.008, "SuportEsquena"))
    for sx in (-1, 1):
        p.append(bar3((sx * 0.22, 0.05, 0.48), (sx * 0.27, 0.03, 0.66), 0.03, 0.03, "MAT_Steel", 0.007, "Brac"))
        p.append(box((0.04, 0.28, 0.03), (sx * 0.27, 0.0, 0.675), mat_name="MAT_Iron", bevel=0.01))
    return finish_asset(p, "BH_OfficeChair")


# ---------------------------------------------------------------------------
# 12. Arxivador metàl·lic
# ---------------------------------------------------------------------------
def bh_filing_cabinet():
    p = []
    p.append(box((0.58, 0.52, 0.08), (0, 0, 0.04), mat_name="MAT_Iron", bevel=0.01))
    p.append(box((0.60, 0.54, 1.28), (0, 0, 0.72), mat_name="MAT_Steel", bevel=0.018))
    p.append(box((0.63, 0.57, 0.03), (0, 0, 1.375), mat_name="MAT_HospitalGreen", bevel=0.01))
    for i in range(4):
        z = 0.24 + i * 0.295
        if i == 2:
            # Calaix mig obert
            p.append(box((0.54, 0.20, 0.25), (0, -0.34, z), mat_name="MAT_HospitalGreen", bevel=0.012))
            p.append(box((0.54, 0.03, 0.25), (0, -0.455, z), mat_name="MAT_HospitalGreen", bevel=0.012))
            for k in range(3):
                p.append(box((0.48, 0.18, 0.015), (0, -0.34, z - 0.07 + k * 0.07), mat_name="MAT_Paper", bevel=0.003))
            p.append(box((0.16, 0.03, 0.028), (0, -0.475, z + 0.02), mat_name="MAT_Chrome", bevel=0.006))
        else:
            p.append(box((0.54, 0.028, 0.26), (0, -0.272, z), mat_name="MAT_HospitalGreen", bevel=0.012))
            p.append(box((0.16, 0.03, 0.028), (0, -0.295, z + 0.02), mat_name="MAT_Chrome", bevel=0.006))
            p.append(box((0.09, 0.012, 0.055), (0, -0.288, z - 0.06), mat_name="MAT_Paper", bevel=0.002))
    # Ronya i cops
    p.append(box((0.62, 0.02, 0.14), (0, -0.272, 0.15), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.02, 0.54, 0.18), (0.302, 0, 0.14), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_FilingCabinet")


# ---------------------------------------------------------------------------
# 13. Taula d'operacions
# ---------------------------------------------------------------------------
def bh_operating_table():
    p = []
    p.append(box((0.72, 0.88, 0.10), (0, 0, 0.05), mat_name="MAT_ConcreteDark", bevel=0.02))
    p.append(box((0.64, 0.78, 0.08), (0, 0, 0.14), mat_name="MAT_Steel", bevel=0.015))
    p.append(cylinder(0.16, 0.56, (0, 0, 0.45), mat_name="MAT_Iron", segments=24))
    p.append(box((0.34, 0.40, 0.20), (0, 0, 0.65), mat_name="MAT_Steel", bevel=0.02))
    p.append(box((0.60, 2.18, 0.065), (0, 0, 0.80), mat_name="MAT_Steel", bevel=0.015))
    # Coixinets segmentats
    p.append(box((0.50, 0.48, 0.09), (0, 0.79, 0.875), mat_name="MAT_Mattress", bevel=0.035, segs=2))
    p.append(box((0.58, 0.86, 0.10), (0, 0.16, 0.88), mat_name="MAT_Mattress", bevel=0.035, segs=2))
    p.append(box((0.54, 0.82, 0.09), (0, -0.64, 0.875), mat_name="MAT_Mattress", bevel=0.035, segs=2))
    p.append(box((0.54, 0.16, 0.06), (0, 1.06, 0.86), rot=(radians(8), 0, 0), mat_name="MAT_Mattress", bevel=0.025))
    for sx in (-1, 1):
        p.append(box((0.24, 0.42, 0.04), (sx * 0.42, 0.16, 0.835), mat_name="MAT_Steel", bevel=0.012))
        p.append(box((0.20, 0.36, 0.025), (sx * 0.44, 0.16, 0.868), mat_name="MAT_Mattress", bevel=0.015))
    for y in (-0.25, 0.45):
        p.append(box((0.62, 0.055, 0.016), (0, y, 0.915), mat_name="MAT_Iron", bevel=0.004))
    # Comandaments i manovella
    p.append(box((0.12, 0.24, 0.30), (0.34, 0.0, 0.62), mat_name="MAT_Steel", bevel=0.02))
    for i in range(3):
        p.append(cylinder(0.022, 0.04, (0.41, -0.06 + i * 0.06, 0.68), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome", segments=10))
    p.append(cylinder(0.016, 0.28, (-0.58, -0.55, 0.68), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=10))
    p.append(box((0.05, 0.05, 0.18), (-0.58, -0.70, 0.76), mat_name="MAT_Steel", bevel=0.008))
    return finish_asset(p, "BH_OperatingTable")


# ---------------------------------------------------------------------------
# 14. Focus quirúrgic de sostre
# ---------------------------------------------------------------------------
def bh_surgical_lamp():
    p = []
    p.append(cylinder(0.28, 0.07, (0, 0, -0.035), mat_name="MAT_Steel", segments=24))
    p.append(cylinder(0.04, 0.86, (0, 0, -0.50), mat_name="MAT_Steel", segments=14))
    p.append(sphere(0.095, (0, 0, -0.95), mat_name="MAT_Chrome", segments=16, rings=8))
    p.append(bar3((0, 0, -0.95), (0.55, 0, -1.36), 0.065, 0.065, "MAT_HospitalWhite", 0.015, "Brac1"))
    p.append(cylinder(0.075, 0.14, (0.55, 0, -1.36), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=16))
    p.append(bar3((0.55, 0, -1.36), (0.0, 0, -1.88), 0.06, 0.06, "MAT_HospitalWhite", 0.014, "Brac2"))
    p.append(cylinder(0.07, 0.14, (0, 0, -1.88), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=16))
    p.append(cylinder(0.045, 0.32, (0, 0, -2.04), mat_name="MAT_Steel", segments=14))
    # Cúpula del focus
    p.append(lathe([(0.34, 0.0), (0.34, 0.06), (0.30, 0.15), (0.21, 0.24), (0.10, 0.29), (0.0, 0.30)],
                   mat_name="MAT_EnamelWhite", segments=32, loc=(0, 0, -2.72)))
    p.append(torus(0.335, 0.022, (0, 0, -2.71), mat_name="MAT_Chrome", major_seg=32, minor_seg=8))
    p.append(cylinder(0.08, 0.035, (0, 0, -2.735), mat_name="MAT_ColdLight", segments=20))
    for i in range(6):
        a = tau * i / 6.0
        lx, ly = cos(a) * 0.21, sin(a) * 0.21
        p.append(cylinder(0.072, 0.04, (lx, ly, -2.735), mat_name="MAT_GlassDirty", segments=16))
        p.append(cylinder(0.050, 0.02, (lx, ly, -2.752), mat_name="MAT_ColdLight", segments=16))
        p.append(bar3((lx * 0.4, ly * 0.4, -2.735), (lx, ly, -2.735), 0.022, 0.022, "MAT_Steel", 0.005, "BracLlum"))
    p.append(cylinder(0.018, 0.22, (0, 0, -2.83), mat_name="MAT_Chrome", segments=12))
    p.append(box((0.05, 0.24, 0.05), (0, 0, -2.94), mat_name="MAT_Chrome", bevel=0.015))
    # Cable
    p.append(bar3((0.05, 0.04, -0.08), (0.14, 0.05, -0.68), 0.022, 0.022, "MAT_Iron", 0.005, "Cable"))
    p.append(bar3((0.14, 0.05, -0.68), (0.50, 0.04, -1.30), 0.022, 0.022, "MAT_Iron", 0.005, "Cable"))
    p.append(bar3((0.50, 0.04, -1.30), (0.44, 0.03, -1.86), 0.022, 0.022, "MAT_Iron", 0.005, "Cable"))
    return finish_asset(p, "BH_SurgicalLamp")


# ---------------------------------------------------------------------------
# 15. Pica de rentar mans
# ---------------------------------------------------------------------------
def bh_scrub_sink():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.055, 0.055, 0.555), (sx * 0.78, sy * 0.22, 0.3025), mat_name="MAT_Steel", bevel=0.01))
            p.append(box((0.11, 0.11, 0.025), (sx * 0.78, sy * 0.22, 0.0125), mat_name="MAT_Iron", bevel=0.006))
    p.append(box((1.78, 0.60, 0.20), (0, 0, 0.68), mat_name="MAT_Steel", bevel=0.02))
    p.append(box((1.80, 0.045, 0.58), (0, 0.275, 0.88), mat_name="MAT_Steel", bevel=0.012))
    # Dues piques
    for sx in (-0.43, 0.43):
        p.append(box((0.68, 0.44, 0.015), (sx, -0.01, 0.786), mat_name="MAT_Iron", bevel=0.004))
        for sy in (-1, 1):
            p.append(box((0.74, 0.04, 0.035), (sx, -0.01 + sy * 0.24, 0.805), mat_name="MAT_Chrome", bevel=0.01))
        for k in (-1, 1):
            p.append(box((0.04, 0.44, 0.035), (sx + k * 0.35, -0.01, 0.805), mat_name="MAT_Chrome", bevel=0.01))
        # Aixeta de coll de cigne
        p.append(cylinder(0.024, 0.26, (sx, 0.24, 0.94), mat_name="MAT_Chrome", segments=14))
        p.append(bar3((sx, 0.24, 1.07), (sx, 0.20, 1.18), 0.04, 0.04, "MAT_Chrome", 0.01, "Aixeta"))
        p.append(bar3((sx, 0.20, 1.18), (sx, 0.05, 1.18), 0.04, 0.04, "MAT_Chrome", 0.01, "Aixeta"))
        p.append(bar3((sx, 0.05, 1.18), (sx, 0.03, 1.08), 0.04, 0.04, "MAT_Chrome", 0.01, "Aixeta"))
        p.append(box((0.08, 0.10, 0.04), (sx + 0.17, 0.24, 1.02), mat_name="MAT_Chrome", bevel=0.012))
    # Dispensadors de sabó i pedals
    for sx in (-0.85, 0.85):
        p.append(box((0.12, 0.08, 0.22), (sx, 0.225, 1.12), mat_name="MAT_EnamelWhite", bevel=0.015))
        p.append(box((0.05, 0.04, 0.07), (sx, 0.18, 1.03), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((1.30, 0.035, 0.03), (0, -0.26, 0.10), mat_name="MAT_Chrome", bevel=0.008))
    for sx in (-0.35, 0.35):
        p.append(box((0.20, 0.12, 0.02), (sx, -0.26, 0.12), rot=(radians(12), 0, 0), mat_name="MAT_Steel", bevel=0.006))
    # Ronya
    p.append(box((0.30, 0.015, 0.16), (-0.68, -0.292, 0.64), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_ScrubSink")


# ---------------------------------------------------------------------------
# 16. Armari d'instruments
# ---------------------------------------------------------------------------
def bh_instrument_cabinet():
    p = []
    p.append(box((0.86, 0.46, 0.06), (0, 0, 0.03), mat_name="MAT_Iron", bevel=0.01))
    p.append(box((0.94, 0.52, 1.88), (0, 0, 1.00), mat_name="MAT_EnamelWhite", bevel=0.02))
    p.append(box((0.98, 0.56, 0.04), (0, 0, 1.98), mat_name="MAT_HospitalWhite", bevel=0.012))
    # Portes de vidre superiors
    for sx in (-1, 1):
        cx = sx * 0.23
        p.append(box((0.43, 0.02, 0.88), (cx, -0.265, 1.42), mat_name="MAT_GlassDirty", bevel=0.004))
        # Marc d'acer
        p.append(box((0.46, 0.035, 0.04), (cx, -0.28, 1.88), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.46, 0.035, 0.04), (cx, -0.28, 0.96), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.04, 0.035, 0.88), (cx - 0.21, -0.28, 1.42), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.04, 0.035, 0.88), (cx + 0.21, -0.28, 1.42), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.022, 0.035, 0.18), (sx * 0.035, -0.30, 1.38), mat_name="MAT_Chrome", bevel=0.006))
    # Prestatges interiors i instrumental
    for z in (1.10, 1.38, 1.66):
        p.append(box((0.84, 0.44, 0.025), (0, 0.0, z), mat_name="MAT_Steel", bevel=0.006))
    for z, x, m in ((1.125, -0.22, "MAT_Steel"), (1.125, 0.14, "MAT_HospitalGreen"),
                    (1.405, -0.12, "MAT_Steel"), (1.405, 0.24, "MAT_HospitalGreen"),
                    (1.685, 0.02, "MAT_Steel")):
        p.append(box((0.28, 0.24, 0.05), (x, -0.02, z + 0.045), mat_name=m, bevel=0.01))
        p.append(box((0.20, 0.16, 0.02), (x, -0.02, z + 0.08), mat_name="MAT_Chrome", bevel=0.005))
    # Calaixos inferiors
    for i in range(2):
        z = 0.34 + i * 0.29
        p.append(box((0.86, 0.025, 0.26), (0, -0.27, z), mat_name="MAT_HospitalWhite", bevel=0.012))
        p.append(box((0.22, 0.028, 0.024), (0, -0.292, z + 0.02), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.96, 0.02, 0.12), (0, -0.26, 0.15), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_InstrumentCabinet")


# ---------------------------------------------------------------------------
# 17. Màquina d'anestèsia
# ---------------------------------------------------------------------------
def bh_anesthesia_machine():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.29, sy * 0.21, 0.06), 0.055, 0.04))
    p.append(box((0.70, 0.56, 0.08), (0, 0, 0.14), mat_name="MAT_Steel", bevel=0.015))
    p.append(box((0.68, 0.52, 0.72), (0, 0, 0.56), mat_name="MAT_HospitalWhite", bevel=0.02))
    for i in range(3):
        z = 0.30 + i * 0.205
        p.append(box((0.60, 0.026, 0.18), (0, -0.268, z), mat_name="MAT_EnamelWhite", bevel=0.01))
        p.append(box((0.18, 0.028, 0.022), (0, -0.29, z + 0.01), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.68, 0.48, 0.03), (0, 0.0, 0.935), mat_name="MAT_Steel", bevel=0.008))
    # Monitor
    p.append(cylinder(0.03, 0.16, (0, 0.04, 1.03), mat_name="MAT_Steel", segments=12))
    p.append(box((0.46, 0.12, 0.32), (0, 0.04, 1.26), mat_name="MAT_Steel", bevel=0.025))
    p.append(box((0.38, 0.012, 0.22), (0, -0.026, 1.27), mat_name="MAT_ScreenGreen", bevel=0.004))
    for i in range(3):
        p.append(cylinder(0.015, 0.02, (-0.1 + i * 0.1, -0.032, 1.115), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Rust", segments=10))
    # Vaporitzadors
    for sx in (-0.13, 0.10):
        p.append(box((0.11, 0.12, 0.22), (sx, 0.02, 1.06), mat_name="MAT_Steel", bevel=0.015))
        p.append(cylinder(0.035, 0.03, (sx, -0.05, 1.09), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=12))
    for sx in (-1, 1):
        cx = sx * 0.39
        p.append(cylinder(0.062, 0.52, (cx, 0.16, 0.43), mat_name="MAT_EnamelWhite", segments=16))
        p.append(cylinder(0.066, 0.05, (cx, 0.16, 0.58), mat_name="MAT_HospitalGreen", segments=16))
        p.append(cylinder(0.025, 0.09, (cx, 0.16, 0.73), mat_name="MAT_Chrome", segments=10))
        p.append(box((0.03, 0.22, 0.035), (cx, 0.05, 0.78), rot=(radians(-14), 0, 0), mat_name="MAT_Chrome", bevel=0.007))
    # Tubuladures i bossa reservori
    p.append(bar3((0.14, 0, 1.02), (0.26, -0.14, 0.96), 0.032, 0.032, "MAT_Iron", 0.008, "Tub"))
    p.append(bar3((0.26, -0.14, 0.96), (0.22, -0.26, 0.78), 0.032, 0.032, "MAT_Iron", 0.008, "Tub"))
    p.append(cylinder(0.07, 0.22, (0.22, -0.27, 0.66), mat_name="MAT_Iron", segments=16))
    p.append(bar3((-0.14, 0, 1.02), (-0.26, -0.12, 0.92), 0.032, 0.032, "MAT_Iron", 0.008, "Tub"))
    return finish_asset(p, "BH_AnesthesiaMachine")


# ---------------------------------------------------------------------------
# 18. Prestatgeria industrial
# ---------------------------------------------------------------------------
def bh_shelf_unit():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.055, 0.055, 2.10), (sx * 0.94, sy * 0.24, 1.05), mat_name="MAT_Steel", bevel=0.01))
    for z in (0.24, 0.69, 1.14, 1.59, 2.04):
        p.append(box((2.00, 0.52, 0.04), (0, 0, z), mat_name="MAT_Steel", bevel=0.01))
    # Creus de rigidesa al darrere (la segona barra va 4 mm desplaçada en
    # fondària perquè les cares de les dues diagonals no coincideixin)
    for z0, z1 in ((0.26, 1.12), (1.16, 2.04)):
        p.append(bar3((-0.92, 0.265, z0), (0.92, 0.265, z1), 0.022, 0.022, "MAT_Steel", 0.005, "Creu"))
        p.append(bar3((0.92, 0.269, z0), (-0.92, 0.269, z1), 0.022, 0.022, "MAT_Steel", 0.005, "Creu"))
    # Capses, caixes i bidons
    items = [
        (0.265, -0.62, 0.34, 0.44, 0.20, 0.0, "MAT_Paper", 0.0),
        (0.265, -0.08, 0.34, 0.46, 0.22, 0.0, "MAT_Plywood", 0.0),
        (0.265, 0.52, 0.34, 0.46, 0.20, 0.0, "MAT_Paper", 8.0),
        (0.715, -0.45, 0.34, 0.44, 0.20, 0.0, "MAT_LaminateTeal", 0.0),
        (0.715, 0.18, 0.30, 0.40, 0.19, 0.0, "MAT_Paper", -7.0),
        (0.715, 0.66, 0.30, 0.44, 0.20, 0.0, "MAT_Plywood", 0.0),
        (1.165, -0.58, 0.34, 0.48, 0.22, 0.0, "MAT_Paper", 5.0),
        (1.165, 0.10, 0.34, 0.50, 0.24, 0.0, "MAT_Plywood", 0.0),
        (1.615, -0.42, 0.36, 0.46, 0.22, 0.0, "MAT_LaminateTeal", -4.0),
        (1.615, 0.30, 0.34, 0.46, 0.20, 0.0, "MAT_Paper", 0.0),
        (2.065, -0.50, 0.32, 0.44, 0.19, 0.0, "MAT_Plywood", 0.0),
    ]
    for z, x, w, d, h, y, m, ry in items:
        p.append(box((w, d, h), (x, y, z - 0.02 + h * 0.5), rot=(0, 0, radians(ry)), mat_name=m, bevel=0.018))
        if m == "MAT_Paper":
            p.append(box((w * 0.62, 0.015, h * 0.35), (x, y - d * 0.5 - 0.01, z - 0.02 + h * 0.55),
                         mat_name="MAT_HospitalGreen", bevel=0.003))
    return finish_asset(p, "BH_ShelfUnit")


# ---------------------------------------------------------------------------
# 19. Caixa de subministraments
# ---------------------------------------------------------------------------
def bh_crate():
    p = []
    p.append(box((0.90, 0.70, 0.60), (0, 0, 0.30), mat_name="MAT_Plywood", bevel=0.015))
    p.append(box((0.94, 0.74, 0.05), (0, 0, 0.625), mat_name="MAT_Plywood", bevel=0.012))
    for sx in (-1, 1):
        p.append(box((0.05, 0.73, 0.615), (sx * 0.435, 0, 0.3125), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.14, 0.03, 0.05), (sx * 0.49, 0, 0.45), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.06, 0.71, 0.05), (sx * 0.25, 0, 0.60), mat_name="MAT_Iron", bevel=0.008))
    for sy in (-1, 1):
        p.append(box((0.91, 0.05, 0.042), (0, sy * 0.335, 0.60), mat_name="MAT_Iron", bevel=0.008))
        p.append(box((0.91, 0.05, 0.05), (0, sy * 0.335, 0.08), mat_name="MAT_Rust", bevel=0.008))
    # Creu sanitària pintada i faixa verda
    p.append(box((0.72, 0.012, 0.09), (0, -0.355, 0.36), mat_name="MAT_HospitalGreen", bevel=0.003))
    p.append(box((0.20, 0.012, 0.055), (0, -0.36, 0.48), mat_name="MAT_Blood", bevel=0.003))
    p.append(box((0.055, 0.012, 0.20), (0, -0.364, 0.48), mat_name="MAT_Blood", bevel=0.003))
    return finish_asset(p, "BH_Crate")


# ---------------------------------------------------------------------------
# 20. Ampolla d'oxigen
# ---------------------------------------------------------------------------
def bh_oxygen_tank():
    p = []
    p.append(lathe([(0.0, 0.0), (0.145, 0.0), (0.145, 0.80), (0.125, 0.92), (0.065, 1.0),
                    (0.045, 1.04), (0.045, 1.13), (0.0, 1.13)], mat_name="MAT_EnamelWhite", segments=24))
    p.append(cylinder(0.155, 0.035, (0, 0, 0.016), mat_name="MAT_Rust", segments=24))
    p.append(cylinder(0.148, 0.08, (0, 0, 0.60), mat_name="MAT_HospitalGreen", segments=24))
    p.append(cylinder(0.032, 0.10, (0, 0, 1.15), mat_name="MAT_Chrome", segments=12))
    p.append(box((0.10, 0.08, 0.08), (0, -0.10, 1.16), mat_name="MAT_Steel", bevel=0.015))
    p.append(cylinder(0.038, 0.03, (0, -0.15, 1.17), rot=(pi * 0.5, 0, 0), mat_name="MAT_EnamelWhite", segments=14))
    p.append(box((0.16, 0.02, 0.10), (0.02, -0.146, 0.82), mat_name="MAT_Paper", bevel=0.004))
    return finish_asset(p, "BH_OxygenTank")


# ---------------------------------------------------------------------------
# 21. Màquina expenedora
# ---------------------------------------------------------------------------
def bh_vending_machine():
    p = []
    p.append(box((0.82, 0.72, 0.08), (0, 0, 0.04), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.98, 0.80, 1.92), (0, 0, 1.04), mat_name="MAT_HospitalGreen", bevel=0.025))
    p.append(box((1.00, 0.82, 0.06), (0, 0, 2.03), mat_name="MAT_Steel", bevel=0.015))
    # Aparador de vidre i productes
    p.append(box((0.66, 0.03, 1.02), (-0.11, -0.405, 1.36), mat_name="MAT_GlassDirty", bevel=0.004))
    for z in (0.95, 1.22, 1.49, 1.76):
        p.append(box((0.64, 0.16, 0.025), (-0.11, -0.31, z), mat_name="MAT_Steel", bevel=0.006))
        for i in range(5):
            p.append(cylinder(0.034, 0.11, (-0.35 + i * 0.12, -0.36, z + 0.075), mat_name="MAT_Chrome", segments=12))
            p.append(cylinder(0.035, 0.03, (-0.35 + i * 0.12, -0.36, z + 0.02), mat_name="MAT_RedLight" if i % 2 == 0 else "MAT_Paper", segments=12))
    # Panell de control i boca de recollida
    p.append(box((0.22, 0.04, 1.25), (0.34, -0.405, 1.35), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.12, 0.025, 0.07), (0.34, -0.43, 1.66), mat_name="MAT_ScreenGreen", bevel=0.004))
    for i in range(6):
        p.append(box((0.055, 0.025, 0.05), (0.31 + (i % 2) * 0.08, -0.43, 1.42 - (i // 2) * 0.08), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.10, 0.025, 0.14), (0.34, -0.43, 1.05), mat_name="MAT_Chrome", bevel=0.006))
    p.append(box((0.62, 0.035, 0.28), (-0.11, -0.41, 0.42), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.56, 0.03, 0.04), (-0.11, -0.42, 0.56), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.98, 0.02, 0.14), (0, -0.405, 0.14), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.02, 0.80, 0.14), (0.495, 0, 0.14), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_VendingMachine")


# ---------------------------------------------------------------------------
# 22. Finestra de cinta (façana exterior)
# ---------------------------------------------------------------------------
def bh_strip_window():
    p = []
    # Marc de formigó prefabricat i aplacat d'acer
    p.append(box((5.90, 0.36, 0.20), (0, 0, -1.00), mat_name="MAT_ConcreteRaw", bevel=0.025))
    p.append(box((5.90, 0.30, 0.16), (0, 0, 1.00), mat_name="MAT_ConcreteRaw", bevel=0.02))
    for sx in (-1, 1):
        p.append(box((0.18, 0.26, 1.90), (sx * 2.82, 0, 0), mat_name="MAT_ConcreteRaw", bevel=0.015))
    for sx in (-2.62, 2.62):
        p.append(box((0.10, 0.22, 1.82), (sx, 0, 0), mat_name="MAT_Steel", bevel=0.012))
    for x in (-1.32, 0.0, 1.32):
        p.append(box((0.07, 0.18, 1.82), (x, 0, 0), mat_name="MAT_Steel", bevel=0.012))
    for z in (-0.44, 0.44):
        p.append(box((5.30, 0.16, 0.055), (0, 0, z), mat_name="MAT_Steel", bevel=0.01))
    # Vuits panys de vidre fosc; un trencat, un de taulat amb fusta
    xs = (-1.97, -0.66, 0.66, 1.97)
    zs = (-0.44, 0.44)
    for ix, x in enumerate(xs):
        for iz, z in enumerate(zs):
            if ix == 2 and iz == 1:
                continue  # vidre trencat
            if ix == 0 and iz == 0:
                p.append(box((1.24, 0.025, 0.82), (x, -0.01, z), mat_name="MAT_Plywood", rot=(0, 0, 0), bevel=0.008))
                p.append(box((1.30, 0.02, 0.06), (x, -0.035, z + 0.22), rot=(0, 0, radians(17)), mat_name="MAT_Plywood", bevel=0.006))
            else:
                p.append(box((1.24, 0.025, 0.82), (x, -0.01, z), mat_name="MAT_GlassWindow", bevel=0.004))
    # Fragment de vidre trencat i marc ronyós
    p.append(prism_xz([(-1.72, 0.66), (-1.22, 0.66), (-1.36, 0.30), (-1.60, 0.52)], 0.022, y=-0.012,
                      mat_name="MAT_GlassWindow", bevel=0.003))
    p.append(box((5.50, 0.03, 0.05), (0, -0.13, -0.86), mat_name="MAT_Rust", bevel=0.006))
    p.append(box((0.05, 0.03, 1.80), (-2.64, -0.12, 0), mat_name="MAT_Rust", bevel=0.006))
    return finish_asset(p, "BH_StripWindow")




# ---------------------------------------------------------------------------
# 23. Carro d'instrumental quirúrgic (Mayo)
# ---------------------------------------------------------------------------
def bh_instrument_trolley():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.34, sy * 0.22, 0.055), 0.05, 0.038))
            p.append(box((0.035, 0.035, 0.80), (sx * 0.34, sy * 0.22, 0.48), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.80, 0.52, 0.05), (0, 0, 0.88), mat_name="MAT_Steel", bevel=0.015))
    for sy in (-1, 1):
        p.append(box((0.80, 0.03, 0.05), (0, sy * 0.25, 0.93), mat_name="MAT_Chrome", bevel=0.008))
    for sx in (-1, 1):
        p.append(box((0.03, 0.50, 0.05), (sx * 0.39, 0, 0.93), mat_name="MAT_Chrome", bevel=0.008))
    p.append(box((0.76, 0.48, 0.03), (0, 0, 0.44), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.74, 0.03, 0.04), (0, 0.25, 0.46), mat_name="MAT_Chrome", bevel=0.008))
    for sx in (-0.30, 0.30):
        p.append(bar3((sx, 0.22, 0.90), (sx, 0.36, 1.02), 0.03, 0.03, "MAT_Chrome", 0.007, "Nansa"))
    p.append(cylinder(0.022, 0.66, (0, 0.36, 1.02), rot=(0, pi * 0.5, 0), mat_name="MAT_Iron", segments=12))
    # Safata d'acer amb instrumental
    p.append(box((0.54, 0.38, 0.025), (-0.07, 0, 0.925), mat_name="MAT_Chrome", bevel=0.01))
    for i in range(4):
        p.append(box((0.024, 0.24, 0.016), (-0.26 + i * 0.09, -0.02, 0.945), mat_name="MAT_Steel", bevel=0.004))
        p.append(box((0.05, 0.07, 0.014), (-0.26 + i * 0.09, 0.09, 0.945), mat_name="MAT_Iron", bevel=0.003))
    p.append(box((0.16, 0.12, 0.08), (0.27, 0.08, 0.94), mat_name="MAT_GlassDirty", bevel=0.015))
    p.append(box((0.20, 0.15, 0.04), (-0.10, 0.21, 0.955), mat_name="MAT_Curtain", bevel=0.012))
    p.append(box((0.20, 0.03, 0.08), (0.25, -0.12, 0.97), mat_name="MAT_Steel", bevel=0.008))
    return finish_asset(p, "BH_InstrumentTrolley")


# ---------------------------------------------------------------------------
# 24. Carro de parada / desfibril·lador
# ---------------------------------------------------------------------------
def bh_defib_cart():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.27, sy * 0.19, 0.06), 0.055, 0.04))
    p.append(box((0.64, 0.48, 0.10), (0, 0, 0.16), mat_name="MAT_Steel", bevel=0.015))
    p.append(box((0.66, 0.50, 0.70), (0, 0, 0.55), mat_name="MAT_HospitalGreen", bevel=0.025))
    for i in range(3):
        z = 0.30 + i * 0.20
        p.append(box((0.58, 0.025, 0.175), (0, -0.263, z), mat_name="MAT_EnamelWhite", bevel=0.012))
        p.append(box((0.18, 0.03, 0.024), (0, -0.283, z + 0.01), mat_name="MAT_Chrome", bevel=0.007))
    p.append(box((0.68, 0.52, 0.04), (0, 0, 0.93), mat_name="MAT_Steel", bevel=0.012))
    # Desfibril·lador
    p.append(box((0.52, 0.36, 0.26), (0.02, 0.02, 1.08), mat_name="MAT_Steel", bevel=0.03, segs=2))
    p.append(box((0.30, 0.02, 0.17), (0.05, -0.165, 1.10), mat_name="MAT_ScreenGreen", bevel=0.005))
    for i in range(3):
        p.append(cylinder(0.02, 0.03, (-0.16 + i * 0.06, -0.17, 1.01), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Rust", segments=10))
    for sx in (-1, 1):
        p.append(box((0.09, 0.16, 0.10), (sx * 0.30, -0.04, 1.03), mat_name="MAT_Iron", bevel=0.02))
        p.append(bar3((sx * 0.30, -0.02, 1.07), (sx * 0.30, 0.10, 0.98), 0.035, 0.035, "MAT_Chrome", 0.008, "MànecPala"))
    p.append(bar3((0.28, -0.12, 1.04), (0.36, -0.20, 0.92), 0.022, 0.022, "MAT_Iron", 0.005, "Cable"))
    p.append(bar3((0.36, -0.20, 0.92), (0.30, -0.24, 0.72), 0.022, 0.022, "MAT_Iron", 0.005, "Cable"))
    p.append(box((0.68, 0.04, 0.04), (0, 0.27, 0.98), mat_name="MAT_Chrome", bevel=0.01))
    for sx in (-0.28, 0.28):
        p.append(bar3((sx, 0.24, 0.94), (sx, 0.27, 0.98), 0.03, 0.03, "MAT_Steel", 0.007, "Nansa"))
    return finish_asset(p, "BH_DefibCart")


# ---------------------------------------------------------------------------
# 25. Mampara plegable d'hospital
# ---------------------------------------------------------------------------
def bh_privacy_screen():
    p = []
    for i, cx in enumerate((-0.60, 0.0, 0.60)):
        for sx in (-1, 1):
            px = cx + sx * 0.27
            p.append(box((0.035, 0.035, 1.62), (px, 0, 0.86), mat_name="MAT_Steel", bevel=0.008))
            p.append(box((0.07, 0.38, 0.03), (px, 0, 0.045), mat_name="MAT_Steel", bevel=0.008))
            for sy in (-0.17, 0.17):
                p.extend(wheel((px, sy, 0.035), 0.035, 0.025, "MAT_Iron", "MAT_Rust"))
        p.append(box((0.58, 0.035, 0.035), (cx, 0, 1.67), mat_name="MAT_Chrome", bevel=0.008))
        p.append(box((0.58, 0.035, 0.035), (cx, 0, 0.14), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.52, 0.022, 1.28), (cx, 0, 0.88), mat_name="MAT_ScreenFabric", bevel=0.006))
        p.append(box((0.52, 0.03, 0.04), (cx, 0, 1.51), mat_name="MAT_Curtain", bevel=0.005))
        if i < 2:
            for hz in (0.45, 1.45):
                p.append(cylinder(0.028, 0.14, (cx + 0.30, 0, hz), mat_name="MAT_Chrome", segments=12))
    return finish_asset(p, "BH_PrivacyScreen")


# ---------------------------------------------------------------------------
# 26. Armarí metàl·lic (taquilla)
# ---------------------------------------------------------------------------
def bh_steel_locker():
    p = []
    p.append(box((0.86, 0.46, 0.08), (0, 0, 0.04), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.90, 0.48, 1.80), (0, 0, 0.98), mat_name="MAT_HospitalGreen", bevel=0.018))
    p.append(box((0.94, 0.52, 0.04), (0, 0, 1.90), mat_name="MAT_Steel", bevel=0.012))
    for sx in (-0.22, 0.22):
        p.append(box((0.42, 0.025, 1.62), (sx, -0.25, 1.00), mat_name="MAT_HospitalGreen", bevel=0.012))
        for i in range(4):
            p.append(box((0.24, 0.02, 0.025), (sx, -0.268, 1.62 + float(i) * 0.045), mat_name="MAT_ConcreteDark", bevel=0.004))
        p.append(box((0.025, 0.03, 0.14), (sx * -0.4, -0.28, 1.08), mat_name="MAT_Chrome", bevel=0.007))
        p.append(box((0.10, 0.012, 0.05), (sx, -0.266, 1.53), mat_name="MAT_Paper", bevel=0.002))
    p.append(box((0.92, 0.02, 0.14), (0, -0.25, 0.16), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.02, 0.50, 0.16), (0.452, 0, 0.16), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_SteelLocker")


# ---------------------------------------------------------------------------
# 27. Bidó industrial
# ---------------------------------------------------------------------------
def bh_drum():
    p = []
    p.append(lathe([(0.0, 0.0), (0.29, 0.0), (0.29, 0.84), (0.27, 0.90), (0.0, 0.90)],
                   mat_name="MAT_HospitalGreen", segments=24))
    for z in (0.28, 0.58):
        p.append(torus(0.295, 0.018, (0, 0, z), mat_name="MAT_Rust", major_seg=24, minor_seg=6))
    p.append(torus(0.282, 0.02, (0, 0, 0.89), mat_name="MAT_Rust", major_seg=24, minor_seg=6))
    p.append(cylinder(0.285, 0.03, (0, 0, 0.915), mat_name="MAT_Steel", segments=24))
    p.append(cylinder(0.035, 0.035, (0.12, 0.06, 0.945), mat_name="MAT_Iron", segments=12))
    p.append(cylinder(0.025, 0.03, (-0.14, -0.06, 0.943), mat_name="MAT_Rust", segments=10))
    p.append(box((0.24, 0.015, 0.20), (0, -0.292, 0.60), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((0.14, 0.02, 0.035), (0, -0.296, 0.65), mat_name="MAT_RedLight", bevel=0.003))
    p.append(box((0.035, 0.02, 0.14), (0, -0.296, 0.65), mat_name="MAT_RedLight", bevel=0.003))
    p.append(box((0.20, 0.02, 0.07), (0, -0.294, 0.12), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_Drum")


# ---------------------------------------------------------------------------
# 28. Palet amb capses de subministraments
# ---------------------------------------------------------------------------
def bh_pallet_load():
    p = []
    for sy in (-0.42, 0.0, 0.42):
        p.append(box((1.20, 0.10, 0.09), (0, sy, 0.045), mat_name="MAT_Plywood", bevel=0.008))
    for i in range(5):
        p.append(box((0.20, 1.0, 0.03), (-0.48 + i * 0.24, 0, 0.135), mat_name="MAT_Plywood", bevel=0.006))
    for sx in (-0.45, 0.0, 0.45):
        p.append(box((0.08, 0.92, 0.07), (sx, 0, 0.10), mat_name="MAT_Steel", bevel=0.004))
    # Capses apilades
    p.append(box((0.88, 0.74, 0.42), (-0.03, 0.0, 0.36), mat_name="MAT_Paper", bevel=0.02))
    p.append(box((0.72, 0.62, 0.36), (0.02, 0.02, 0.75), mat_name="MAT_Plywood", bevel=0.018))
    p.append(box((0.46, 0.38, 0.26), (-0.12, -0.02, 1.06), mat_name="MAT_Paper", bevel=0.015))
    p.append(box((0.60, 0.02, 0.10), (-0.03, -0.375, 0.40), mat_name="MAT_HospitalGreen", bevel=0.004))
    p.append(box((0.50, 0.02, 0.06), (0.02, -0.295, 0.80), mat_name="MAT_HospitalGreen", bevel=0.004))
    p.append(box((0.12, 0.02, 0.08), (-0.03, -0.38, 0.25), mat_name="MAT_Blood", bevel=0.003))
    # Cintes d'acer
    for sx in (-0.26, 0.26):
        p.append(box((0.03, 0.03, 0.82), (sx, -0.375, 0.54), mat_name="MAT_Iron", bevel=0.004))
        p.append(box((0.03, 0.03, 0.38), (sx, 0.335, 0.56), mat_name="MAT_Iron", bevel=0.004))
    p.append(box((0.53, 0.76, 0.025), (0, 0.0, 0.945), mat_name="MAT_Iron", bevel=0.004))
    return finish_asset(p, "BH_PalletLoad")


# ---------------------------------------------------------------------------
# 29. Aspirador quirúrgic
# ---------------------------------------------------------------------------
def bh_suction_unit():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.extend(caster((sx * 0.18, sy * 0.16, 0.05), 0.045, 0.035))
    p.append(box((0.42, 0.38, 0.055), (0, 0, 0.15), mat_name="MAT_Steel", bevel=0.01))
    p.append(lathe([(0.0, 0.0), (0.13, 0.0), (0.135, 0.32), (0.12, 0.34), (0.0, 0.34)],
                   mat_name="MAT_GlassDirty", segments=20, loc=(0, 0.02, 0.20)))
    p.append(cylinder(0.145, 0.04, (0, 0.02, 0.55), mat_name="MAT_Chrome", segments=20))
    p.append(box((0.42, 0.34, 0.30), (0, 0.02, 0.80), mat_name="MAT_EnamelWhite", bevel=0.025))
    p.append(cylinder(0.055, 0.02, (-0.10, -0.155, 0.84), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=16))
    p.append(cylinder(0.02, 0.03, (0.08, -0.16, 0.88), rot=(pi * 0.5, 0, 0), mat_name="MAT_ScreenGreen", segments=10))
    p.append(cylinder(0.02, 0.03, (0.15, -0.16, 0.88), rot=(pi * 0.5, 0, 0), mat_name="MAT_Rust", segments=10))
    p.append(bar3((0.10, 0.05, 0.58), (0.2, 0.08, 0.70), 0.03, 0.03, "MAT_Iron", 0.007, "Tub"))
    p.append(bar3((0.2, 0.08, 0.70), (0.16, -0.05, 0.80), 0.03, 0.03, "MAT_Iron", 0.007, "Tub"))
    p.append(box((0.38, 0.035, 0.035), (0, 0.22, 1.0), mat_name="MAT_Chrome", bevel=0.01))
    for sx in (-0.17, 0.17):
        p.append(bar3((sx, 0.20, 0.92), (sx, 0.22, 1.0), 0.03, 0.03, "MAT_Steel", 0.007, "Nansa"))
    return finish_asset(p, "BH_SuctionUnit")


# ---------------------------------------------------------------------------
# 30. Panell de gasos medicinals (muntatge a paret)
# ---------------------------------------------------------------------------
def bh_wall_gas_panel():
    p = []
    p.append(box((1.50, 0.10, 0.65), (0, -0.05, 0.0), mat_name="MAT_EnamelWhite", bevel=0.015))
    p.append(box((1.54, 0.03, 0.06), (0, -0.105, 0.30), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((1.54, 0.03, 0.06), (0, -0.105, -0.30), mat_name="MAT_Steel", bevel=0.008))
    # Preses de gas amb codi de color
    for i, m in enumerate(("MAT_HospitalGreen", "MAT_EnamelWhite", "MAT_YellowPaint", "MAT_HospitalGreen", "MAT_EnamelWhite")):
        x = -0.54 + i * 0.27
        p.append(cylinder(0.085, 0.05, (x, -0.12, -0.08), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=16))
        p.append(cylinder(0.060, 0.06, (x, -0.14, -0.08), rot=(pi * 0.5, 0, 0), mat_name=m, segments=16))
        p.append(cylinder(0.025, 0.05, (x, -0.17, -0.08), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=10))
    # Canonada, cabalímetres i manòmetre
    p.append(bar3((-0.68, -0.105, 0.20), (0.68, -0.105, 0.20), 0.035, 0.035, "MAT_Rust", 0.007, "Cano"))
    p.append(bar3((0.66, -0.105, 0.1825), (0.66, -0.105, -0.27), 0.035, 0.035, "MAT_Chrome", 0.007, "Cano"))
    for x in (-0.42, -0.14):
        p.append(cylinder(0.035, 0.16, (x, -0.115, 0.08), mat_name="MAT_GlassDirty", segments=14))
        p.append(cylinder(0.042, 0.025, (x, -0.115, 0.17), mat_name="MAT_Chrome", segments=14))
        p.append(cylinder(0.042, 0.025, (x, -0.115, 0.00), mat_name="MAT_Chrome", segments=14))
    p.append(cylinder(0.06, 0.04, (0.40, -0.11, 0.10), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=18))
    p.append(cylinder(0.045, 0.015, (0.40, -0.14, 0.10), rot=(pi * 0.5, 0, 0), mat_name="MAT_EnamelWhite", segments=18))
    p.append(box((0.20, 0.012, 0.07), (-0.52, -0.108, -0.22), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((0.20, 0.012, 0.07), (0.08, -0.108, -0.22), mat_name="MAT_Paper", bevel=0.003))
    return finish_asset(p, "BH_WallGasPanel")


# ---------------------------------------------------------------------------
# 31. Senyal de terra mullat
# ---------------------------------------------------------------------------
def bh_caution_sign():
    p = []
    p.append(box((0.34, 0.025, 0.62), (0, -0.075, 0.31), rot=(radians(-12), 0, 0), mat_name="MAT_YellowPaint", bevel=0.012))
    p.append(box((0.34, 0.025, 0.62), (0, 0.075, 0.31), rot=(radians(12), 0, 0), mat_name="MAT_YellowPaint", bevel=0.012))
    p.append(cylinder(0.022, 0.36, (0, 0, 0.61), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=12))
    for sx in (-1, 1):
        p.append(box((0.025, 0.24, 0.03), (sx * 0.17, 0, 0.02), mat_name="MAT_Iron", bevel=0.006))
    p.append(box((0.24, 0.02, 0.18), (0, -0.105, 0.34), rot=(radians(-12), 0, 0), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.16, 0.022, 0.035), (0, -0.112, 0.38), rot=(radians(-12), 0, 0), mat_name="MAT_Blood", bevel=0.003))
    p.append(box((0.035, 0.022, 0.16), (0, -0.112, 0.34), rot=(radians(-12), 0, 0), mat_name="MAT_Blood", bevel=0.003))
    p.append(box((0.20, 0.02, 0.20), (0, 0.10, 0.33), rot=(radians(12), 0, 0), mat_name="MAT_YellowPaint", bevel=0.004))
    return finish_asset(p, "BH_CautionSign")

# ---------------------------------------------------------------------------
# 32. Paperera metàl·lica sanitària
# ---------------------------------------------------------------------------
def bh_waste_bin():
    p = []
    # Cos troncocònic amb peu, aro i bossa fosca a dins.
    p.append(lathe([(0.0, 0.0), (0.23, 0.0), (0.245, 0.05), (0.265, 0.54),
                    (0.285, 0.60), (0.255, 0.625), (0.0, 0.625)],
                   mat_name="MAT_HospitalGreen", segments=22))
    p.append(cylinder(0.25, 0.035, (0, 0, 0.018), mat_name="MAT_Iron", segments=20, bevel=0.008))
    p.append(torus(0.272, 0.022, (0, 0, 0.61), mat_name="MAT_Steel", major_seg=24, minor_seg=6))
    p.append(cylinder(0.235, 0.018, (0, 0, 0.628), mat_name="MAT_Iron", segments=20))
    p.append(sphere(0.15, (0.03, 0.02, 0.635), mat_name="MAT_PaintedMetal",
                    scale=(1.15, 0.9, 0.42), segments=14, rings=7))
    # Costelles verticals d'acer
    for i in range(10):
        a = tau * float(i) / 10.0
        p.append(box((0.04, 0.025, 0.44), (cos(a) * 0.247, sin(a) * 0.247, 0.31),
                     rot=(0, 0, a), mat_name="MAT_Steel", bevel=0.006))
    # Etiqueta frontal i banda vermella de residus
    p.append(box((0.20, 0.02, 0.11), (0, -0.255, 0.40), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.15, 0.022, 0.03), (0, -0.258, 0.43), mat_name="MAT_Blood", bevel=0.003))
    p.append(box((0.27, 0.022, 0.045), (0, -0.252, 0.24), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "BH_WasteBin")


BUILDERS = [
    ("BH_HospitalBed", bh_hospital_bed),
    ("BH_IVStand", bh_iv_stand),
    ("BH_BedsideCabinet", bh_bedside_cabinet),
    ("BH_FloorMonitor", bh_floor_monitor),
    ("BH_Stretcher", bh_stretcher),
    ("BH_Wheelchair", bh_wheelchair),
    ("BH_MedCart", bh_med_cart),
    ("BH_CleaningCart", bh_cleaning_cart),
    ("BH_ReceptionCounter", bh_reception_counter),
    ("BH_WaitingBench", bh_waiting_bench),
    ("BH_OfficeChair", bh_office_chair),
    ("BH_FilingCabinet", bh_filing_cabinet),
    ("BH_OperatingTable", bh_operating_table),
    ("BH_SurgicalLamp", bh_surgical_lamp),
    ("BH_ScrubSink", bh_scrub_sink),
    ("BH_InstrumentCabinet", bh_instrument_cabinet),
    ("BH_AnesthesiaMachine", bh_anesthesia_machine),
    ("BH_ShelfUnit", bh_shelf_unit),
    ("BH_Crate", bh_crate),
    ("BH_OxygenTank", bh_oxygen_tank),
    ("BH_VendingMachine", bh_vending_machine),
    ("BH_StripWindow", bh_strip_window),
    ("BH_InstrumentTrolley", bh_instrument_trolley),
    ("BH_DefibCart", bh_defib_cart),
    ("BH_PrivacyScreen", bh_privacy_screen),
    ("BH_SteelLocker", bh_steel_locker),
    ("BH_Drum", bh_drum),
    ("BH_PalletLoad", bh_pallet_load),
    ("BH_SuctionUnit", bh_suction_unit),
    ("BH_WallGasPanel", bh_wall_gas_panel),
    ("BH_CautionSign", bh_caution_sign),
    ("BH_WasteBin", bh_waste_bin),
]


def run(restart=True):
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    objs = []
    for name, fn in BUILDERS:
        print("=== BUILD", name)
        objs.append(fn())
    return objs
