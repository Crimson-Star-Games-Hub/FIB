# ATENCIÓ: generador antic. No s'ha de tornar a executar: el kit actual surt de
# furniture_source/ i raso_brutalist_source/pilot_*.py.
"""Kit d'assets hero de l'Esglesia de El Raso (Brutalista / Racionalista).

Reutilitza `mansion_builder_lib` (bisells dirigits, torns, barres, mascares de
vertex i exportacio GLB) amb una paleta de formigó vist, roure fosc i bronze
envellit. Executar des de Blender:
    exec(open(r"...\\build_church_assets.py", encoding="utf-8").read(), globals())
    objs = run(True)
"""
import os
import sys
import importlib
from math import radians, sin, cos, pi, tau

from mathutils import Vector

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere, prism_xz,
                                 prism_xy, frustum, chamfered_frustum, join, finish_asset)

CHURCH_ROOT = r"F:\FIB\fib\assets\models\church_brutalist"
os.makedirs(CHURCH_ROOT, exist_ok=True)
L.ROOT = CHURCH_ROOT

L.MATERIALS.update({
    "MAT_ChurchConcrete": ((0.30, 0.29, 0.27, 1.0), 0.88, 0.0),
    "MAT_ChurchConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_ChurchOak": ((0.090, 0.048, 0.026, 1.0), 0.46, 0.0),
    "MAT_ChurchOakWorn": ((0.17, 0.100, 0.055, 1.0), 0.58, 0.0),
    "MAT_ChurchBronze": ((0.28, 0.180, 0.070, 1.0), 0.40, 0.92),
    "MAT_ChurchStone": ((0.48, 0.45, 0.39, 1.0), 0.70, 0.0),
    "MAT_ChurchTerrazzo": ((0.34, 0.32, 0.28, 1.0), 0.34, 0.0),
    "MAT_ChurchPlaster": ((0.52, 0.48, 0.40, 1.0), 0.90, 0.0),
    "MAT_ChurchFabricRed": ((0.20, 0.040, 0.040, 1.0), 0.94, 0.0),
    "MAT_ChurchFabricPurple": ((0.11, 0.045, 0.15, 1.0), 0.94, 0.0),
    "MAT_ChurchLinen": ((0.62, 0.57, 0.46, 1.0), 0.94, 0.0),
    "MAT_ChurchWax": ((0.68, 0.60, 0.44, 1.0), 0.62, 0.0),
    "MAT_ChurchWater": ((0.035, 0.060, 0.060, 1.0), 0.06, 0.25),
    "MAT_ChurchFlame": ((1.0, 0.62, 0.22, 1.0), 0.35, 0.0),
    "MAT_ChurchLampWarm": ((0.76, 0.60, 0.36, 1.0), 0.30, 0.0),
    "MAT_ChurchGlassBlue": ((0.08, 0.18, 0.48, 1.0), 0.18, 0.10),
    "MAT_ChurchGlassAmber": ((0.55, 0.32, 0.08, 1.0), 0.18, 0.10),
    "MAT_ChurchGlassRed": ((0.50, 0.07, 0.05, 1.0), 0.18, 0.10),
    # Compartits amb el kit de l'hospital / paleta general.
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_Steel": ((0.18, 0.20, 0.23, 1.0), 0.34, 1.0),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_GlassDirty": ((0.16, 0.20, 0.19, 1.0), 0.10, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.9, 0.0),
})


# ---------------------------------------------------------------------------
#  Ajudes geometriques
# ---------------------------------------------------------------------------
def prism_yz(pts, x, thickness, mat_name="MAT_ChurchOak", bevel=0.0, name="PrismYZ"):
    """Prisma amb el poligon (y, z) extrut al llarg de X, centrat a `x`."""
    return L.prism_xz(pts, thickness, y=0.0, mat_name=mat_name, bevel=bevel,
                      loc=(x, 0.0, 0.0), rot=(0.0, 0.0, pi * 0.5), name=name)


def cyl_between(p0, p1, r, mat_name="MAT_ChurchBronze", segments=14, bevel=0.012, name="Limb"):
    a = Vector(p0)
    b = Vector(p1)
    d = b - a
    length = d.length
    if length < 1e-5:
        raise ValueError("cyl_between amb longitud nul·la")
    q = d.to_track_quat("Z", "Y")
    mid = (a + b) * 0.5
    return L.cylinder(r, length, loc=tuple(mid), rot=tuple(q.to_euler()),
                      mat_name=mat_name, segments=segments, bevel=bevel, name=name)


def flame_parts(x, y, z, scale=1.0):
    prof = [(0.0, 0.0), (0.022 * scale, 0.015 * scale), (0.028 * scale, 0.048 * scale),
            (0.019 * scale, 0.090 * scale), (0.0, 0.135 * scale)]
    return [L.lathe(prof, mat_name="MAT_ChurchFlame", segments=10, loc=(x, y, z), angle=60.0)]


def candle_parts(x, y, z, r=0.032, h=0.30, with_flame=True):
    p = []
    p.append(cylinder(r, h, (x, y, z + h * 0.5), mat_name="MAT_ChurchWax", segments=14, bevel=0.008))
    # Cera fosa al voltant de la metxa
    p.append(sphere(r * 1.08, (x, y, z + h - 0.008), mat_name="MAT_ChurchWax",
                    scale=(1.0, 1.0, 0.30), segments=12, rings=6))
    p.append(cylinder(0.006, 0.045, (x, y, z + h + 0.02), mat_name="MAT_Iron", segments=6))
    if with_flame:
        p.extend(flame_parts(x, y, z + h + 0.035, 1.0))
    return p


def oct_lathe(prof, mat_name, segments=8, loc=(0, 0, 0), angle=22.0):
    return L.lathe(prof, mat_name=mat_name, segments=segments, loc=loc, angle=angle)


# ---------------------------------------------------------------------------
# 1. Banc de l'esglesia (roure massís, 3 m)
# ---------------------------------------------------------------------------
def ch_pew():
    p = []
    for sx in (-1.47, 1.47):
        # Panell lateral i recolzabraç
        p.append(box((0.08, 0.50, 0.46), (sx, 0.04, 0.23), mat_name="MAT_ChurchOak", bevel=0.018))
        p.append(box((0.10, 0.62, 0.055), (sx, -0.01, 0.68), mat_name="MAT_ChurchOak", bevel=0.022))
        p.append(box((0.075, 0.09, 0.62), (sx, 0.29, 0.76), rot=(radians(-6), 0, 0),
                     mat_name="MAT_ChurchOak", bevel=0.018))
        p.append(box((0.07, 0.08, 0.21), (sx, -0.22, 0.575), mat_name="MAT_ChurchOak", bevel=0.015))
        p.append(box((0.09, 0.10, 0.06), (sx, -0.22, 0.035), mat_name="MAT_ChurchOakWorn", bevel=0.015))
        # Petit cargol de bronze a l'extrem
        p.append(cylinder(0.018, 0.105, (sx, 0.02, 0.69), rot=(0, pi * 0.5, 0),
                          mat_name="MAT_ChurchBronze", segments=10))
    # Seient en tres taules amb lleuger pendent
    p.append(box((2.84, 0.16, 0.07), (0, -0.19, 0.495), rot=(radians(-2), 0, 0),
                 mat_name="MAT_ChurchOakWorn", bevel=0.018))
    p.append(box((2.84, 0.16, 0.07), (0, -0.02, 0.502), rot=(radians(-2), 0, 0),
                 mat_name="MAT_ChurchOakWorn", bevel=0.018))
    p.append(box((2.84, 0.16, 0.07), (0, 0.15, 0.509), rot=(radians(-2), 0, 0),
                 mat_name="MAT_ChurchOakWorn", bevel=0.018))
    p.append(box((2.86, 0.075, 0.055), (0, -0.285, 0.478), mat_name="MAT_ChurchOak", bevel=0.02))
    # Respatller de tres taulons
    p.append(box((2.84, 0.055, 0.10), (0, 0.262, 0.60), rot=(radians(-6), 0, 0),
                 mat_name="MAT_ChurchOak", bevel=0.015))
    for zc in (0.71, 0.85, 0.985):
        p.append(box((2.84, 0.045, 0.125), (0, 0.286, zc), rot=(radians(-6), 0, 0),
                     mat_name="MAT_ChurchOak", bevel=0.016))
    p.append(box((2.90, 0.12, 0.055), (0, 0.305, 1.06), rot=(radians(-6), 0, 0),
                 mat_name="MAT_ChurchOak", bevel=0.02))
    # Prestatge de llibres al darrere
    p.append(box((2.78, 0.16, 0.035), (0, 0.405, 0.84), rot=(radians(-6), 0, 0),
                 mat_name="MAT_ChurchOak", bevel=0.012))
    p.append(box((2.78, 0.035, 0.07), (0, 0.485, 0.875), mat_name="MAT_ChurchOak", bevel=0.012))
    # Genollera encoixinada al davant
    for sx in (-1.02, 1.02):
        p.append(box((0.085, 0.17, 0.20), (sx, -0.45, 0.10), mat_name="MAT_ChurchOak", bevel=0.014))
        p.append(box((0.07, 0.24, 0.045), (sx, -0.45, 0.22), mat_name="MAT_ChurchOak", bevel=0.01))
    p.append(box((2.36, 0.195, 0.06), (0, -0.45, 0.25), mat_name="MAT_ChurchFabricRed", bevel=0.022, segs=2))
    # Llista de bronze al respatller
    p.append(box((0.24, 0.012, 0.075), (0, 0.245, 1.06), rot=(radians(-6), 0, 0),
                 mat_name="MAT_ChurchBronze", bevel=0.006))
    return finish_asset(p, "CH_Pew")


# ---------------------------------------------------------------------------
# 2. Confessionari (formigó i roure, amb reixeta de bronze)
# ---------------------------------------------------------------------------
def ch_confessional():
    p = []
    # Basament i estructura de formigó
    p.append(box((1.82, 1.96, 0.12), (0, 0, 0.06), mat_name="MAT_ChurchConcreteDark", bevel=0.02))
    for sx in (-0.80, 0.80):
        p.append(box((0.18, 1.86, 2.38), (sx, 0.02, 1.31), mat_name="MAT_ChurchConcrete", bevel=0.026))
    p.append(box((1.80, 0.16, 2.38), (0, 0.87, 1.31), mat_name="MAT_ChurchConcrete", bevel=0.022))
    p.append(box((1.84, 1.98, 0.18), (0, 0.02, 2.52), mat_name="MAT_ChurchConcreteDark", bevel=0.026))
    # Creu de bronze al capdamunt
    p.append(box((0.065, 0.065, 0.40), (0, -0.58, 2.82), mat_name="MAT_ChurchBronze", bevel=0.012))
    p.append(box((0.25, 0.065, 0.065), (0, -0.58, 2.88), mat_name="MAT_ChurchBronze", bevel=0.012))
    # Tancament frontal de roure
    p.append(box((1.44, 0.05, 0.90), (0, -0.94, 0.57), mat_name="MAT_ChurchOak", bevel=0.018))
    p.append(box((1.44, 0.055, 0.42), (0, -0.94, 2.17), mat_name="MAT_ChurchOak", bevel=0.018))
    p.append(box((1.50, 0.11, 0.08), (0, -0.93, 2.40), mat_name="MAT_ChurchOakWorn", bevel=0.016))
    # Porta central del capella
    p.append(box((0.50, 0.06, 1.16), (0, -0.947, 1.60), mat_name="MAT_ChurchOakWorn", bevel=0.02))
    for sx in (-0.27, 0.27):
        p.append(box((0.045, 0.07, 1.16), (sx, -0.945, 1.60), mat_name="MAT_ChurchOak", bevel=0.012))
    p.append(box((0.34, 0.02, 0.34), (0, -0.984, 1.86), mat_name="MAT_ChurchOak", bevel=0.012))
    p.append(box((0.34, 0.02, 0.44), (0, -0.984, 1.34), mat_name="MAT_ChurchOak", bevel=0.012))
    p.append(cylinder(0.018, 0.10, (0.17, -1.00, 1.56), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_ChurchBronze", segments=12))
    p.append(box((0.05, 0.025, 0.12), (0.17, -1.015, 1.56), mat_name="MAT_ChurchBronze", bevel=0.008))
    for hz in (1.15, 1.95):
        p.append(box((0.035, 0.03, 0.11), (-0.225, -0.985, hz), mat_name="MAT_Iron", bevel=0.006))
    # Reixetes laterals amb fons fosc, cortina lila i barrots de bronze
    for sx in (-1, 1):
        cx = sx * 0.49
        p.append(box((0.38, 0.025, 0.86), (cx, -0.905, 1.50), mat_name="MAT_ChurchConcreteDark", bevel=0.008))
        p.append(box((0.14, 0.03, 0.82), (cx + sx * 0.09, -0.925, 1.50), mat_name="MAT_ChurchFabricPurple", bevel=0.01))
        for i in range(5):
            bx = cx - 0.15 + float(i) * 0.075
            p.append(cylinder(0.011, 0.86, (bx, -0.972, 1.50), mat_name="MAT_ChurchBronze", segments=8))
        for bz in (1.16, 1.50, 1.84):
            p.append(box((0.36, 0.02, 0.02), (cx, -0.976, bz), mat_name="MAT_ChurchBronze", bevel=0.005))
    # Marc vertical entre porta i reixetes
    for sx in (-0.70, 0.70):
        p.append(box((0.035, 0.06, 1.26), (sx, -0.945, 1.61), mat_name="MAT_ChurchOak", bevel=0.01))
    return finish_asset(p, "CH_Confessional")


# ---------------------------------------------------------------------------
# 3. Altar major (monolit de formigó, llosa de pedra i frontal de bronze)
# ---------------------------------------------------------------------------
def ch_altar():
    p = []
    p.append(box((3.16, 1.16, 0.12), (0, 0, 0.06), mat_name="MAT_ChurchConcreteDark", bevel=0.025))
    p.append(box((2.96, 1.02, 0.86), (0, 0, 0.52), mat_name="MAT_ChurchConcrete", bevel=0.04, segs=2))
    # Llosa de pedra de la mensa
    p.append(box((3.05, 1.05, 0.06), (0, 0, 0.955), mat_name="MAT_ChurchConcreteDark", bevel=0.015))
    p.append(box((3.36, 1.30, 0.14), (0, 0, 1.02), mat_name="MAT_ChurchStone", bevel=0.028, segs=2))
    # Frontal de bronze amb relleu de creu i raigs
    p.append(box((2.22, 0.05, 0.56), (0, -0.535, 0.50), mat_name="MAT_ChurchBronze", bevel=0.02))
    p.append(box((1.94, 0.03, 0.42), (0, -0.565, 0.50), mat_name="MAT_ChurchConcreteDark", bevel=0.01))
    p.append(box((0.10, 0.05, 0.36), (0, -0.585, 0.50), mat_name="MAT_ChurchBronze", bevel=0.012))
    p.append(box((0.26, 0.05, 0.10), (0, -0.585, 0.57), mat_name="MAT_ChurchBronze", bevel=0.012))
    for i in range(6):
        ang = radians(-62.0 + float(i) * 24.8)
        x0 = sin(ang) * 0.10
        z0 = 0.57 + cos(ang) * 0.10
        x1 = sin(ang) * 0.27
        z1 = 0.57 + cos(ang) * 0.27
        p.append(bar3((x0, -0.585, z0), (x1, -0.585, z1), 0.028, 0.03, "MAT_ChurchBronze", 0.006, "Raig"))
    for sx in (-1.0, -0.82, 0.82, 1.0):
        p.append(box((0.05, 0.04, 0.46), (sx, -0.572, 0.50), mat_name="MAT_ChurchBronze", bevel=0.01))
    # Drap d'altar de lli i faixa de burgundy
    p.append(box((3.30, 1.24, 0.016), (0, 0, 1.096), mat_name="MAT_ChurchLinen", bevel=0.006))
    p.append(box((3.30, 0.016, 0.34), (0, -0.632, 0.925), mat_name="MAT_ChurchLinen", bevel=0.006))
    p.append(box((3.30, 0.012, 0.055), (0, -0.643, 0.80), mat_name="MAT_ChurchFabricRed", bevel=0.004))
    p.append(box((3.30, 0.012, 0.03), (0, -0.643, 1.08), mat_name="MAT_ChurchFabricRed", bevel=0.004))
    # Petita creu de bronze al centre del frontal de lli
    p.append(box((0.035, 0.02, 0.22), (0, -0.646, 0.93), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.15, 0.02, 0.035), (0, -0.646, 0.97), mat_name="MAT_ChurchBronze", bevel=0.006))
    return finish_asset(p, "CH_Altar")


# ---------------------------------------------------------------------------
# 4. Sagrari (bronze i llautó envellit)
# ---------------------------------------------------------------------------
def ch_tabernacle():
    p = []
    p.append(box((0.72, 0.62, 0.10), (0, 0, 0.05), mat_name="MAT_ChurchStone", bevel=0.02))
    p.append(box((0.60, 0.50, 0.58), (0, 0, 0.39), mat_name="MAT_ChurchBronze", bevel=0.025, segs=2))
    p.append(box((0.64, 0.54, 0.06), (0, 0, 0.71), mat_name="MAT_ChurchBronze", bevel=0.018))
    p.append(box((0.54, 0.44, 0.06), (0, 0, 0.77), mat_name="MAT_ChurchBronze", bevel=0.018))
    # Porta daurada amb creu i pom
    p.append(box((0.34, 0.03, 0.44), (0, -0.26, 0.38), mat_name="MAT_ChurchStone", bevel=0.012))
    p.append(box((0.05, 0.025, 0.28), (0, -0.282, 0.39), mat_name="MAT_ChurchBronze", bevel=0.008))
    p.append(box((0.19, 0.025, 0.05), (0, -0.282, 0.45), mat_name="MAT_ChurchBronze", bevel=0.008))
    for sx in (-0.21, 0.21):
        p.append(box((0.03, 0.03, 0.46), (sx, -0.262, 0.38), mat_name="MAT_ChurchBronze", bevel=0.008))
        p.append(sphere(0.028, (sx, -0.285, 0.38), mat_name="MAT_ChurchBronze", segments=10, rings=5))
    # Coronament esglaonat, creueta i quatre boles
    p.append(box((0.30, 0.26, 0.08), (0, 0, 0.84), mat_name="MAT_ChurchBronze", bevel=0.018))
    p.append(box((0.045, 0.045, 0.20), (0, 0, 0.96), mat_name="MAT_ChurchBronze", bevel=0.01))
    p.append(box((0.13, 0.045, 0.045), (0, 0, 0.99), mat_name="MAT_ChurchBronze", bevel=0.01))
    for sx in (-0.26, 0.26):
        for sy in (-0.20, 0.20):
            p.append(sphere(0.035, (sx, sy, 0.77), mat_name="MAT_ChurchBronze", segments=10, rings=5))
    # Raigs de bronze darrere la porta
    for i in range(5):
        ang = radians(-50.0 + float(i) * 25.0)
        p.append(bar3((sin(ang) * 0.20, -0.27, 0.38 + cos(ang) * 0.20),
                      (sin(ang) * 0.32, -0.26, 0.38 + cos(ang) * 0.32),
                      0.018, 0.018, "MAT_ChurchBronze", 0.004, "RaigSagrari"))
    return finish_asset(p, "CH_Tabernacle")


# ---------------------------------------------------------------------------
# 5. Crucifix de paret (roure fosc i corpus de bronze)
# ---------------------------------------------------------------------------
def ch_crucifix():
    p = []
    # Origen al centre de la cara posterior (y = 0), el crucifix s'avança cap a -Y.
    y_back = 0.0
    p.append(box((0.26, 0.16, 4.40), (0, y_back - 0.09, 0.0), mat_name="MAT_ChurchOak", bevel=0.025))
    p.append(box((2.30, 0.16, 0.24), (0, y_back - 0.085, 0.72), mat_name="MAT_ChurchOak", bevel=0.025))
    # Placa INRI i claus de bronze
    p.append(box((0.52, 0.05, 0.20), (0, y_back - 0.19, 1.44), mat_name="MAT_ChurchBronze", bevel=0.012))
    p.append(box((0.32, 0.02, 0.045), (0, y_back - 0.22, 1.44), mat_name="MAT_ChurchOak", bevel=0.005))
    p.append(box((0.045, 0.02, 0.15), (0, y_back - 0.22, 1.44), mat_name="MAT_ChurchOak", bevel=0.005))
    # Corpus de bronze
    yc = y_back - 0.25
    bronze = "MAT_ChurchBronze"
    p.append(sphere(0.27, (0, yc, 0.52), mat_name=bronze, scale=(0.78, 0.46, 1.18), segments=18, rings=10))
    p.append(sphere(0.21, (0, yc, 0.18), mat_name=bronze, scale=(0.80, 0.46, 1.0), segments=16, rings=9))
    p.append(cyl_between((0, yc, 0.78), (0, yc - 0.02, 0.98), 0.075, bronze, 14, 0.02, "Coll"))
    # Cap inclinat
    p.append(sphere(0.135, (0.02, yc - 0.03, 1.10), mat_name=bronze, scale=(0.88, 0.95, 1.12), segments=16, rings=10))
    p.append(sphere(0.10, (0.03, yc + 0.02, 1.14), mat_name=bronze, scale=(1.05, 0.75, 0.85), segments=14, rings=8))
    p.append(box((0.035, 0.06, 0.055), (0.02, yc - 0.15, 1.09), mat_name=bronze, bevel=0.01))
    # Corona d'espines
    p.append(torus(0.138, 0.016, (0.02, yc - 0.025, 1.17), mat_name=bronze, major_seg=20, minor_seg=6))
    for i in range(8):
        a = tau * float(i) / 8.0
        p.append(cyl_between((0.02 + cos(a) * 0.14, yc - 0.025 + sin(a) * 0.14, 1.17),
                             (0.02 + cos(a) * 0.20, yc - 0.025 + sin(a) * 0.20, 1.17 + 0.04 * (i % 2)),
                             0.012, bronze, 6, 0.003, "Espina"))
    # Braços oberts sobre el travesser
    for sx in (-1, 1):
        sh = (sx * 0.22, yc, 0.72)
        el = (sx * 0.48, yc - 0.02, 0.735)
        wr = (sx * 0.84, yc - 0.03, 0.74)
        p.append(sphere(0.105, sh, mat_name=bronze, segments=14, rings=8))
        p.append(cyl_between(sh, el, 0.072, bronze, 12, 0.02, "Brac"))
        p.append(sphere(0.072, el, mat_name=bronze, segments=12, rings=6))
        p.append(cyl_between(el, wr, 0.058, bronze, 12, 0.018, "Avambrac"))
        p.append(sphere(0.07, (sx * 0.88, yc - 0.035, 0.74), mat_name=bronze, scale=(1.05, 0.75, 0.85), segments=12, rings=6))
        p.append(cylinder(0.022, 0.07, (sx * 0.88, yc - 0.10, 0.74), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=8))
    # Tapall de lli
    p.append(box((0.36, 0.22, 0.26), (0, yc - 0.04, 0.04), mat_name="MAT_ChurchLinen", bevel=0.035, segs=2))
    p.append(box((0.16, 0.20, 0.34), (0.10, yc - 0.02, -0.08), rot=(0, 0, radians(-8)),
                 mat_name="MAT_ChurchLinen", bevel=0.03, segs=2))
    p.append(torus(0.10, 0.025, (0, yc - 0.12, 0.14), rot=(pi * 0.5, 0, 0), mat_name=bronze, major_seg=16, minor_seg=5))
    # Cames i peus
    for sx in (-1, 1):
        hip = (sx * 0.10, yc, -0.10)
        knee = (sx * 0.105, yc, -0.58)
        foot = (sx * 0.02, yc - 0.03, -1.24 if sx > 0 else -1.19)
        p.append(sphere(0.105, hip, mat_name=bronze, segments=12, rings=6))
        p.append(cyl_between(hip, knee, 0.085, bronze, 12, 0.02, "Cuixa"))
        p.append(sphere(0.078, knee, mat_name=bronze, segments=12, rings=6))
        p.append(cyl_between(knee, foot, 0.062, bronze, 12, 0.018, "Cama"))
        p.append(sphere(0.075, (foot[0], foot[1] - 0.05, foot[2]), mat_name=bronze, scale=(1.0, 1.5, 0.6), segments=12, rings=6))
    # Peu de bronze i clau
    p.append(box((0.34, 0.24, 0.06), (0, yc - 0.03, -1.29), mat_name=bronze, bevel=0.02))
    p.append(cylinder(0.025, 0.12, (0.02, yc - 0.16, -1.24), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=8))
    return finish_asset(p, "CH_Crucifix")


# ---------------------------------------------------------------------------
# 6. Canelobre de peu (bronze, cinc espelmes)
# ---------------------------------------------------------------------------
def ch_candelabra():
    p = []
    base = [(0.0, 0.0), (0.25, 0.0), (0.25, 0.035), (0.20, 0.065), (0.12, 0.085),
            (0.085, 0.14), (0.055, 0.18), (0.045, 0.26), (0.038, 0.55), (0.05, 0.58),
            (0.032, 0.60), (0.035, 0.95), (0.05, 0.99), (0.03, 1.02), (0.032, 1.26),
            (0.00, 1.32)]
    p.append(L.lathe(base, mat_name="MAT_ChurchBronze", segments=16))
    # Braços en S cap als costats
    for sx in (-1, 1):
        for dist, top in ((0.20, 1.36), (0.38, 1.42)):
            pts = [(0.0, 1.18), (sx * dist * 0.45, 1.14), (sx * dist * 0.80, 1.20),
                   (sx * dist, 1.30), (sx * dist, top)]
            for i in range(len(pts) - 1):
                p.append(bar3((pts[i][0], 0, pts[i][1]), (pts[i + 1][0], 0, pts[i + 1][1]),
                              0.035, 0.028, "MAT_ChurchBronze", 0.008, "Brac"))
            p.append(L.lathe([(0.0, 0.0), (0.055, 0.0), (0.062, 0.018), (0.03, 0.032), (0.0, 0.034)],
                             mat_name="MAT_ChurchBronze", segments=12, loc=(sx * dist, 0, top)))
    # Cinc ciris: centre i quatre laterals
    for x, zbase in ((0.0, 1.30), (-0.20, 1.36), (0.20, 1.36), (-0.38, 1.42), (0.38, 1.42)):
        p.append(L.lathe([(0.0, 0.0), (0.06, 0.0), (0.062, 0.02), (0.03, 0.04), (0.0, 0.04)],
                         mat_name="MAT_ChurchBronze", segments=12, loc=(x, 0, zbase)))
        p.extend(candle_parts(x, 0, zbase + 0.03, 0.024, 0.34 if x == 0 else 0.28))
    return finish_asset(p, "CH_Candelabra")


# ---------------------------------------------------------------------------
# 7. Ciri d'altar amb peu de bronze
# ---------------------------------------------------------------------------
def ch_altar_candlestick():
    p = []
    prof = [(0.0, 0.0), (0.105, 0.0), (0.105, 0.025), (0.08, 0.045), (0.042, 0.06),
            (0.03, 0.10), (0.038, 0.15), (0.026, 0.19), (0.03, 0.40), (0.042, 0.44),
            (0.024, 0.47), (0.03, 0.50), (0.058, 0.53), (0.055, 0.56), (0.0, 0.56)]
    p.append(L.lathe(prof, mat_name="MAT_ChurchBronze", segments=14))
    p.extend(candle_parts(0, 0, 0.56, 0.03, 0.38))
    return finish_asset(p, "CH_AltarCandlestick")


# ---------------------------------------------------------------------------
# 8. Ciri votiu d'acer i vidre acolorit (tres graons)
# ---------------------------------------------------------------------------
def ch_votive_rack():
    p = []
    # Bastidor d'acer negre
    for sx in (-0.58, 0.58):
        p.append(box((0.055, 0.55, 0.055), (sx, 0.0, 0.035), mat_name="MAT_Iron", bevel=0.01))
        p.append(bar3((sx, 0.22, 0.05), (sx, 0.20, 1.18), 0.045, 0.045, "MAT_Iron", 0.008, "Muntant"))
        p.append(bar3((sx, -0.20, 0.05), (sx, 0.18, 1.02), 0.04, 0.04, "MAT_Iron", 0.008, "Travesser"))
    for z, y, w in ((0.98, -0.22, 1.18), (0.72, -0.08, 1.18), (0.46, 0.06, 1.18)):
        p.append(box((w, 0.24, 0.045), (0, y, z), mat_name="MAT_Iron", bevel=0.01))
        p.append(box((0.96, 0.02, 0.07), (0, y - 0.115, z + 0.10), mat_name="MAT_Iron", bevel=0.006))
        # Sis vasos de vidre votiu per graó
        for i in range(6):
            x = -0.42 + float(i) * 0.168
            mat_glass = "MAT_ChurchGlassAmber" if (i + int(z * 10)) % 2 == 0 else "MAT_ChurchGlassRed"
            p.append(cylinder(0.036, 0.085, (x, y, z + 0.068), mat_name=mat_glass, segments=12, bevel=0.006))
            p.append(torus(0.036, 0.006, (x, y, z + 0.112), mat_name=mat_glass, major_seg=12, minor_seg=5))
            p.extend(flame_parts(x, y, z + 0.112, 0.45))
    # Caixa de donatius i targes
    p.append(box((0.28, 0.16, 0.16), (0.36, 0.18, 1.10), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((0.22, 0.012, 0.07), (0.36, 0.095, 1.13), mat_name="MAT_ChurchBronze", bevel=0.004))
    return finish_asset(p, "CH_VotiveRack")


# ---------------------------------------------------------------------------
# 9. Pica baptismal octogonal (formigó i pedra amb aigua)
# ---------------------------------------------------------------------------
def ch_baptismal_font():
    p = []
    p.append(oct_lathe([(0.0, 0.0), (0.58, 0.0), (0.58, 0.12), (0.50, 0.17), (0.42, 0.20),
                        (0.37, 0.62), (0.40, 0.70), (0.55, 0.78), (0.59, 0.96), (0.56, 1.02),
                        (0.50, 1.02), (0.0, 1.02)], mat_name="MAT_ChurchStone", segments=8, angle=20.0))
    p.append(oct_lathe([(0.0, 0.0), (0.54, 0.0), (0.54, 0.035), (0.0, 0.035)],
                       mat_name="MAT_ChurchConcreteDark", segments=8, angle=20.0))
    p.append(oct_lathe([(0.0, 0.0), (0.395, 0.0), (0.40, 0.08), (0.0, 0.08)],
                       mat_name="MAT_ChurchBronze", segments=8, loc=(0, 0, 0.67), angle=20.0))
    p.append(box((0.22, 0.03, 0.14), (0, -0.375, 0.68), mat_name="MAT_ChurchBronze", bevel=0.008))
    p.append(box((0.04, 0.02, 0.16), (0, -0.395, 0.68), mat_name="MAT_ChurchStone", bevel=0.004))
    p.append(box((0.11, 0.02, 0.04), (0, -0.395, 0.72), mat_name="MAT_ChurchStone", bevel=0.004))
    # Aigua quieta dins la pica
    p.append(cylinder(0.47, 0.018, (0, 0, 1.03), mat_name="MAT_ChurchWater", segments=8))
    return finish_asset(p, "CH_BaptismalFont")


# ---------------------------------------------------------------------------
# 10. Pila d'aigua beneita de peu
# ---------------------------------------------------------------------------
def ch_holy_water_stoup():
    p = []
    p.append(oct_lathe([(0.0, 0.0), (0.20, 0.0), (0.20, 0.10), (0.14, 0.15), (0.075, 0.18),
                        (0.065, 0.72), (0.09, 0.78), (0.17, 0.86), (0.17, 0.98), (0.14, 1.00),
                        (0.0, 1.00)], mat_name="MAT_ChurchStone", segments=8, angle=22.0))
    p.append(oct_lathe([(0.0, 0.0), (0.175, 0.0), (0.175, 0.05), (0.0, 0.05)],
                       mat_name="MAT_ChurchBronze", segments=8, loc=(0, 0, 0.92), angle=22.0))
    p.append(cylinder(0.135, 0.015, (0, 0, 0.982), mat_name="MAT_ChurchWater", segments=8))
    p.append(box((0.12, 0.02, 0.08), (0, -0.068, 0.60), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.028, 0.015, 0.075), (0, -0.081, 0.60), mat_name="MAT_ChurchStone", bevel=0.004))
    p.append(box((0.06, 0.015, 0.028), (0, -0.081, 0.61), mat_name="MAT_ChurchStone", bevel=0.004))
    return finish_asset(p, "CH_HolyWaterStoup")


# ---------------------------------------------------------------------------
# 11. Ambo de la Paraula (formigó, roure i bronze amb evangeliari)
# ---------------------------------------------------------------------------
def ch_ambo():
    p = []
    p.append(box((1.10, 0.86, 0.10), (0, 0, 0.05), mat_name="MAT_ChurchConcreteDark", bevel=0.02))
    p.append(frustum(0.96, 0.72, 0.78, 0.56, 0.10, 0.98, mat_name="MAT_ChurchConcrete", bevel=0.03))
    # Frontal de bronze amb creu
    p.append(box((0.56, 0.03, 0.42), (0, -0.375, 0.56), mat_name="MAT_ChurchBronze", bevel=0.012))
    p.append(box((0.07, 0.035, 0.32), (0, -0.398, 0.56), mat_name="MAT_ChurchConcreteDark", bevel=0.006))
    p.append(box((0.22, 0.035, 0.07), (0, -0.398, 0.63), mat_name="MAT_ChurchConcreteDark", bevel=0.006))
    # Faristol inclinat cap al lector
    p.append(box((1.04, 0.56, 0.055), (0, 0.02, 1.065), rot=(radians(-16), 0, 0),
                 mat_name="MAT_ChurchOak", bevel=0.018))
    p.append(box((0.92, 0.07, 0.06), (0, -0.255, 1.145), rot=(radians(-16), 0, 0),
                 mat_name="MAT_ChurchOakWorn", bevel=0.016))
    # Evangelari obert
    p.append(box((0.56, 0.40, 0.035), (0, 0.01, 1.105), rot=(radians(-16), 0, 0),
                 mat_name="MAT_ChurchFabricRed", bevel=0.012))
    for sx in (-0.135, 0.135):
        p.append(box((0.25, 0.36, 0.022), (sx, 0.01, 1.135), rot=(radians(-16), 0, 0),
                     mat_name="MAT_ChurchLinen", bevel=0.008))
    p.append(bar3((0.0, -0.17, 1.09), (0.0, 0.17, 1.185), 0.022, 0.022, "MAT_ChurchFabricRed", 0.004, "Marcador"))
    # Petit llum de lectura de bronze
    p.append(bar3((0.42, -0.14, 0.98), (0.42, -0.14, 1.42), 0.03, 0.03, "MAT_ChurchBronze", 0.008, "Tija"))
    p.append(bar3((0.42, -0.14, 1.42), (0.30, -0.12, 1.50), 0.028, 0.028, "MAT_ChurchBronze", 0.008, "BracLlum"))
    p.append(L.lathe([(0.0, 0.0), (0.11, 0.0), (0.12, 0.05), (0.04, 0.12), (0.0, 0.14)],
                     mat_name="MAT_ChurchBronze", segments=14, loc=(0.27, -0.12, 1.47)))
    p.append(cylinder(0.085, 0.05, (0.27, -0.12, 1.46), mat_name="MAT_ChurchLampWarm", segments=14))
    return finish_asset(p, "CH_Ambo")


# ---------------------------------------------------------------------------
# 12. Cadira del celebrant (roure fosc, seient vermell, creu de bronze)
# ---------------------------------------------------------------------------
def ch_celebrant_chair():
    p = []
    for sx in (-0.30, 0.30):
        # Potes davanteres i del darrere (les del darrere pugen fins al respatller)
        p.append(box((0.075, 0.075, 0.66), (sx, -0.32, 0.33), mat_name="MAT_ChurchOak", bevel=0.016))
        p.append(box((0.08, 0.09, 1.72), (sx, 0.30, 0.86), mat_name="MAT_ChurchOak", bevel=0.018))
        p.append(box((0.075, 0.56, 0.06), (sx, -0.01, 0.69), mat_name="MAT_ChurchOak", bevel=0.018))
        p.append(box((0.06, 0.06, 0.16), (sx, -0.30, 0.61), mat_name="MAT_ChurchOak", bevel=0.012))
        p.append(sphere(0.045, (sx, 0.30, 1.74), mat_name="MAT_ChurchBronze", segments=12, rings=6))
    # Seient i coixí
    p.append(box((0.70, 0.62, 0.09), (0, -0.03, 0.47), mat_name="MAT_ChurchOak", bevel=0.022))
    p.append(box((0.62, 0.52, 0.075), (0, -0.05, 0.535), mat_name="MAT_ChurchFabricRed", bevel=0.028, segs=2))
    # Respatller alt amb travessers
    p.append(box((0.64, 0.06, 0.58), (0, 0.30, 1.38), mat_name="MAT_ChurchOakWorn", bevel=0.02))
    p.append(box((0.68, 0.10, 0.09), (0, 0.29, 1.70), mat_name="MAT_ChurchOak", bevel=0.022))
    p.append(box((0.60, 0.055, 0.15), (0, 0.28, 0.86), mat_name="MAT_ChurchOak", bevel=0.016))
    p.append(box((0.50, 0.04, 0.10), (0, 0.26, 0.62), mat_name="MAT_ChurchOak", bevel=0.014))
    # Creu de bronze encastada al respatller
    p.append(box((0.045, 0.025, 0.30), (0, 0.265, 1.40), mat_name="MAT_ChurchBronze", bevel=0.008))
    p.append(box((0.17, 0.025, 0.045), (0, 0.265, 1.46), mat_name="MAT_ChurchBronze", bevel=0.008))
    # Reposapeus
    p.append(box((0.54, 0.22, 0.055), (0, -0.42, 0.16), mat_name="MAT_ChurchOakWorn", bevel=0.016))
    for sx in (-0.22, 0.22):
        p.append(box((0.05, 0.05, 0.16), (sx, -0.42, 0.08), mat_name="MAT_ChurchOak", bevel=0.01))
    return finish_asset(p, "CH_CelebrantChair")


# ---------------------------------------------------------------------------
# 13. Verge Maria amb el Nen (escultura modernista de pedra, corona de bronze)
# ---------------------------------------------------------------------------
def _pedestal_parts(h=0.55, w=0.76):
    p = []
    p.append(box((w, w, 0.12), (0, 0, 0.06), mat_name="MAT_ChurchConcreteDark", bevel=0.02))
    p.append(frustum(w - 0.10, w - 0.10, w - 0.18, w - 0.18, 0.12, h,
                     mat_name="MAT_ChurchConcrete", bevel=0.022))
    p.append(box((w - 0.04, w - 0.04, 0.06), (0, 0, h - 0.01), mat_name="MAT_ChurchConcreteDark", bevel=0.018))
    p.append(box((0.30, 0.025, 0.17), (0, -(w - 0.18) * 0.5 - 0.005, h * 0.52), mat_name="MAT_ChurchBronze", bevel=0.008))
    return p


def ch_madonna():
    p = _pedestal_parts(0.55, 0.76)
    z0 = 0.55
    stone = "MAT_ChurchStone"
    # Roba principal i mantell
    p.append(L.lathe([(0.0, 0.0), (0.27, 0.0), (0.30, 0.05), (0.27, 0.25), (0.23, 0.62),
                      (0.21, 0.92), (0.24, 1.06), (0.25, 1.16), (0.17, 1.27), (0.0, 1.30)],
                     mat_name=stone, segments=10, loc=(0, 0, z0), angle=30.0))
    p.append(L.lathe([(0.0, 0.0), (0.30, 0.0), (0.31, 0.06), (0.27, 0.45), (0.24, 0.78),
                      (0.25, 0.98), (0.20, 1.14), (0.0, 1.18)],
                     mat_name=stone, segments=10, loc=(0, 0.02, z0 + 0.08), angle=24.0))
    # Plecs de la roba
    for i in range(5):
        ang = radians(-52.0 + float(i) * 26.0)
        p.append(cyl_between((sin(ang) * 0.20, -cos(ang) * 0.18, z0 + 0.94),
                             (sin(ang) * 0.26, -cos(ang) * 0.26, z0 + 0.12), 0.022, stone, 8, 0.008, "Plec"))
    # Cap, vel i faccions essencials
    p.append(sphere(0.125, (0, -0.02, z0 + 1.37), mat_name=stone, scale=(0.88, 0.95, 1.08), segments=16, rings=10))
    p.append(sphere(0.155, (0, 0.055, z0 + 1.38), mat_name=stone, scale=(1.02, 0.78, 1.10), segments=16, rings=10))
    p.append(box((0.035, 0.06, 0.06), (0, -0.142, z0 + 1.36), mat_name=stone, bevel=0.012))
    for sx in (-0.13, 0.13):
        p.append(box((0.075, 0.20, 0.42), (sx, 0.03, z0 + 1.22), rot=(0, sx * radians(-8), 0),
                     mat_name=stone, bevel=0.03, segs=2))
    # Corona de bronze
    p.append(torus(0.095, 0.015, (0, 0.005, z0 + 1.475), mat_name="MAT_ChurchBronze", major_seg=18, minor_seg=6))
    for i in range(5):
        a = radians(-60.0 + float(i) * 30.0)
        p.append(sphere(0.026, (sin(a) * 0.095, 0.005 + cos(a) * 0.02, z0 + 1.51 + cos(a) * 0.035),
                        mat_name="MAT_ChurchBronze", segments=10, rings=5))
    # Braç dret recollit sobre el pit i braç esquerre sostenint el Nen
    p.append(cyl_between((-0.21, -0.02, z0 + 1.16), (-0.27, -0.12, z0 + 0.92), 0.065, stone, 10, 0.018, "BracDret"))
    p.append(cyl_between((-0.27, -0.12, z0 + 0.92), (-0.06, -0.20, z0 + 1.02), 0.055, stone, 10, 0.016, "AvambracDret"))
    p.append(sphere(0.055, (-0.045, -0.205, z0 + 1.03), mat_name=stone, scale=(0.9, 0.8, 1.2), segments=10, rings=6))
    p.append(cyl_between((0.21, -0.02, z0 + 1.16), (0.30, -0.13, z0 + 0.92), 0.07, stone, 10, 0.018, "BracEsq"))
    p.append(cyl_between((0.30, -0.13, z0 + 0.92), (0.18, -0.22, z0 + 0.82), 0.06, stone, 10, 0.016, "AvambracEsq"))
    p.append(sphere(0.06, (0.16, -0.23, z0 + 0.82), mat_name=stone, scale=(1.0, 0.8, 0.9), segments=10, rings=6))
    # Nen Jesús
    p.append(L.lathe([(0.0, 0.0), (0.105, 0.0), (0.12, 0.05), (0.10, 0.26), (0.13, 0.38),
                      (0.075, 0.46), (0.0, 0.48)], mat_name=stone, segments=10,
                     loc=(0.18, -0.10, z0 + 0.66), angle=30.0))
    p.append(sphere(0.085, (0.18, -0.11, z0 + 1.20), mat_name=stone, scale=(0.92, 0.95, 1.06), segments=14, rings=8))
    p.append(torus(0.062, 0.012, (0.18, -0.11, z0 + 1.265), mat_name="MAT_ChurchBronze", major_seg=14, minor_seg=5))
    p.append(cyl_between((0.13, -0.16, z0 + 0.98), (0.06, -0.22, z0 + 1.02), 0.035, stone, 8, 0.01, "BracNen"))
    # Creixent de bronze als peus
    p.append(torus(0.24, 0.028, (0, -0.10, z0 + 0.06), rot=(pi * 0.5, 0, 0), mat_name="MAT_ChurchBronze",
                   major_seg=20, minor_seg=6))
    return finish_asset(p, "CH_Madonna")


# ---------------------------------------------------------------------------
# 14. Crist Redemptor (escultura de pedra, cor i halo de bronze)
# ---------------------------------------------------------------------------
def ch_christ_statue():
    p = _pedestal_parts(0.55, 0.76)
    z0 = 0.55
    stone = "MAT_ChurchStone"
    p.append(L.lathe([(0.0, 0.0), (0.28, 0.0), (0.31, 0.05), (0.28, 0.30), (0.24, 0.70),
                      (0.22, 1.00), (0.25, 1.10), (0.28, 1.18), (0.20, 1.30), (0.0, 1.33)],
                     mat_name=stone, segments=10, loc=(0, 0, z0), angle=28.0))
    # Mantell creuat sobre el pit
    p.append(prism_xz([(-0.24, 0.22), (0.24, 0.22), (0.16, 0.62), (0.0, 0.74), (-0.16, 0.62)],
                      0.05, y=-0.235, mat_name=stone, bevel=0.025, loc=(0, 0, z0), name="Mantell"))
    # Cap, cabells i barba
    p.append(sphere(0.13, (0, -0.02, z0 + 1.40), mat_name=stone, scale=(0.9, 0.95, 1.08), segments=16, rings=10))
    p.append(sphere(0.145, (0, 0.045, z0 + 1.43), mat_name=stone, scale=(1.0, 0.82, 0.95), segments=14, rings=8))
    p.append(prism_xz([(-0.085, 0.0), (0.085, 0.0), (0.045, -0.18), (-0.045, -0.18)],
                      0.07, y=-0.135, mat_name=stone, bevel=0.02, loc=(0, 0, z0 + 1.28), name="Barba"))
    p.append(box((0.035, 0.06, 0.06), (0, -0.145, z0 + 1.40), mat_name=stone, bevel=0.012))
    # Halo de bronze darrere el cap
    p.append(torus(0.24, 0.02, (0, 0.14, z0 + 1.44), rot=(pi * 0.5, 0, 0), mat_name="MAT_ChurchBronze",
                   major_seg=24, minor_seg=6))
    for i in range(8):
        a = tau * float(i) / 8.0
        p.append(cyl_between((cos(a) * 0.24, 0.14, z0 + 1.44 + sin(a) * 0.24),
                             (cos(a) * 0.32, 0.14, z0 + 1.44 + sin(a) * 0.32),
                             0.012, "MAT_ChurchBronze", 6, 0.003, "RaigHalo"))
    # Braços oberts amb mànigues amples
    for sx in (-1, 1):
        sh = (sx * 0.24, -0.02, z0 + 1.18)
        el = (sx * 0.42, -0.08, z0 + 1.07)
        hand = (sx * 0.60, -0.17, z0 + 1.00)
        p.append(sphere(0.115, sh, mat_name=stone, segments=12, rings=7))
        p.append(cyl_between(sh, el, 0.095, stone, 12, 0.025, "Maquina"))
        p.append(sphere(0.085, el, mat_name=stone, segments=10, rings=6))
        p.append(cyl_between(el, hand, 0.07, stone, 12, 0.02, "Avambrac"))
        p.append(box((0.15, 0.18, 0.28), (sx * 0.34, -0.03, z0 + 0.93), rot=(0, 0, sx * radians(12)),
                     mat_name=stone, bevel=0.04, segs=2))
        p.append(sphere(0.07, hand, mat_name=stone, scale=(1.0, 0.8, 0.95), segments=10, rings=6))
    # Cor de bronze amb flama sobre el pit
    p.append(sphere(0.075, (0, -0.255, z0 + 1.08), mat_name="MAT_ChurchBronze", scale=(0.9, 0.55, 1.05), segments=12, rings=7))
    p.extend(flame_parts(0.0, -0.275, z0 + 1.13, 0.45))
    # Faixa de bronze i plecs
    p.append(box((0.44, 0.32, 0.06), (0, -0.02, z0 + 0.86), mat_name="MAT_ChurchBronze", bevel=0.02))
    for i in range(4):
        ang = radians(-42.0 + float(i) * 28.0)
        p.append(cyl_between((sin(ang) * 0.20, -cos(ang) * 0.20, z0 + 0.84),
                             (sin(ang) * 0.27, -cos(ang) * 0.27, z0 + 0.12), 0.024, stone, 8, 0.008, "Plec"))
    return finish_asset(p, "CH_ChristStatue")


# ---------------------------------------------------------------------------
# 15. Placa del Via Crucis (relleu de bronze sobre formigó)
# ---------------------------------------------------------------------------
def ch_station_plaque():
    p = []
    # Origen al centre de la cara posterior (y = 0); la placa s'avança cap a -Y.
    p.append(box((0.62, 0.10, 0.84), (0, -0.05, 0.0), mat_name="MAT_ChurchConcreteDark", bevel=0.022))
    p.append(box((0.54, 0.035, 0.76), (0, -0.112, 0.0), mat_name="MAT_ChurchConcrete", bevel=0.014))
    p.append(box((0.46, 0.03, 0.68), (0, -0.135, 0.0), mat_name="MAT_ChurchConcreteDark", bevel=0.01))
    for sx in (-0.22, 0.22):
        p.append(box((0.025, 0.02, 0.68), (sx, -0.155, 0.0), mat_name="MAT_ChurchBronze", bevel=0.005))
    for sz in (-0.33, 0.33):
        p.append(box((0.46, 0.02, 0.025), (0, -0.155, sz), mat_name="MAT_ChurchBronze", bevel=0.005))
    bronze = "MAT_ChurchBronze"
    # Creu i corpus simplificat en relleu
    p.append(box((0.045, 0.03, 0.44), (0, -0.165, 0.08), mat_name=bronze, bevel=0.008))
    p.append(box((0.26, 0.03, 0.045), (0, -0.165, 0.17), mat_name=bronze, bevel=0.008))
    p.append(sphere(0.045, (0, -0.18, 0.20), mat_name=bronze, scale=(0.8, 0.55, 1.0), segments=10, rings=6))
    p.append(box((0.024, 0.028, 0.15), (0, -0.18, 0.10), mat_name=bronze, bevel=0.005))
    p.append(box((0.16, 0.028, 0.022), (0, -0.18, 0.19), mat_name=bronze, bevel=0.005))
    for sx in (-1, 1):
        # Figures orants agenollades als peus
        fx = sx * 0.145
        p.append(prism_xz([(fx - 0.055, -0.27), (fx + 0.055, -0.27), (fx + 0.025, -0.14), (fx - 0.025, -0.14)],
                          0.025, y=-0.17, mat_name=bronze, bevel=0.005))
        p.append(sphere(0.032, (fx, -0.185, -0.115), mat_name=bronze, segments=10, rings=6))
        p.append(bar3((fx - sx * 0.025, -0.185, -0.19), (fx + sx * 0.015, -0.185, -0.12),
                      0.02, 0.02, bronze, 0.004, "BracOracio"))
    return finish_asset(p, "CH_StationPlaque")


# ---------------------------------------------------------------------------
# 16. Aplic de paret brutalista (formigó, bronze i vidre càlid)
# ---------------------------------------------------------------------------
def ch_wall_sconce():
    p = []
    p.append(box((0.20, 0.05, 0.34), (0, -0.025, 0.0), mat_name="MAT_ChurchConcreteDark", bevel=0.014))
    p.append(box((0.07, 0.20, 0.055), (0, -0.15, 0.12), mat_name="MAT_ChurchBronze", bevel=0.012))
    p.append(bar3((0, -0.15, 0.12), (0, -0.20, -0.02), 0.04, 0.04, "MAT_ChurchBronze", 0.008, "Tornapunt"))
    p.append(cylinder(0.048, 0.28, (0, -0.21, 0.02), mat_name="MAT_ChurchLampWarm", segments=14, bevel=0.008))
    p.append(cylinder(0.058, 0.035, (0, -0.21, 0.17), mat_name="MAT_ChurchBronze", segments=14, bevel=0.008))
    p.append(cylinder(0.058, 0.035, (0, -0.21, -0.13), mat_name="MAT_ChurchBronze", segments=14, bevel=0.008))
    p.append(sphere(0.032, (0, -0.21, 0.195), mat_name="MAT_ChurchBronze", segments=10, rings=5))
    return finish_asset(p, "CH_WallSconce")


# ---------------------------------------------------------------------------
# 17. Llum penjada de la nau (llarga, formigó, acer i difusor càlid)
# ---------------------------------------------------------------------------
def ch_nave_pendant():
    p = []
    # Origen a dalt (z = 0); baixa ~3,3 m.
    for sx in (-0.86, 0.86):
        p.append(cylinder(0.024, 3.0, (sx, 0, -1.5), mat_name="MAT_Steel", segments=10, bevel=0.004))
        p.append(cylinder(0.055, 0.07, (sx, 0, -0.03), mat_name="MAT_ChurchBronze", segments=12, bevel=0.008))
        p.append(cylinder(0.045, 0.08, (sx, 0, -3.03), mat_name="MAT_ChurchBronze", segments=12, bevel=0.008))
    p.append(box((2.40, 0.30, 0.20), (0, 0, -3.15), mat_name="MAT_ChurchConcreteDark", bevel=0.028, segs=2))
    for sx in (-1.22, 1.22):
        p.append(box((0.06, 0.34, 0.24), (sx, 0, -3.15), mat_name="MAT_ChurchBronze", bevel=0.014))
    p.append(box((2.24, 0.18, 0.05), (0, 0, -3.28), mat_name="MAT_ChurchLampWarm", bevel=0.012))
    for sx in (-0.56, 0.0, 0.56):
        p.append(box((0.035, 0.22, 0.03), (sx, 0, -3.30), mat_name="MAT_ChurchBronze", bevel=0.006))
    return finish_asset(p, "CH_NavePendant")


# ---------------------------------------------------------------------------
# 18. Llàntia del Santíssim (cadena llarga i vidre vermell)
# ---------------------------------------------------------------------------
def ch_sanctuary_lamp():
    p = []
    # Origen a dalt (z = 0); baixa ~6,5 m fins a la llàntia.
    p.append(cylinder(0.09, 0.05, (0, 0, -0.04), mat_name="MAT_ChurchBronze", segments=14, bevel=0.01))
    p.append(cylinder(0.018, 6.0, (0, 0, -3.0), mat_name="MAT_ChurchBronze", segments=8))
    # Corona i tapa de la llàntia
    p.append(L.lathe([(0.0, 0.0), (0.16, 0.0), (0.17, 0.04), (0.10, 0.10), (0.035, 0.14), (0.0, 0.15)],
                     mat_name="MAT_ChurchBronze", segments=14, loc=(0, 0, -6.14)))
    p.append(box((0.03, 0.03, 0.16), (0, 0, -5.99), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(cylinder(0.105, 0.36, (0, 0, -6.34), mat_name="MAT_ChurchGlassRed", segments=16, bevel=0.012))
    for i in range(4):
        a = tau * float(i) / 4.0
        cx = cos(a) * 0.118
        cy = sin(a) * 0.118
        p.append(bar3((cx, cy, -6.14), (cx, cy, -6.54), 0.018, 0.018, "MAT_ChurchBronze", 0.004, "Cage"))
    p.append(torus(0.118, 0.014, (0, 0, -6.14), mat_name="MAT_ChurchBronze", major_seg=18, minor_seg=5))
    p.append(torus(0.118, 0.014, (0, 0, -6.54), mat_name="MAT_ChurchBronze", major_seg=18, minor_seg=5))
    p.append(L.lathe([(0.0, 0.0), (0.11, 0.0), (0.09, 0.04), (0.03, 0.07), (0.0, 0.08)],
                     mat_name="MAT_ChurchBronze", segments=14, loc=(0, 0, -6.63)))
    p.append(sphere(0.035, (0, 0, -6.72), mat_name="MAT_ChurchBronze", segments=10, rings=5))
    return finish_asset(p, "CH_SanctuaryLamp")


# ---------------------------------------------------------------------------
# 19. Munt de runa de formigó (blocs, guix i ferro)
# ---------------------------------------------------------------------------
def ch_debris_pile():
    p = []
    chunks = [
        ((0.64, 0.50, 0.26), (0.00, 0.00, 0.105), (radians(4), 0, radians(8)), "MAT_ChurchConcrete"),
        ((0.46, 0.38, 0.22), (-0.44, 0.14, 0.09), (radians(-6), 0, radians(-14)), "MAT_ChurchConcreteDark"),
        ((0.42, 0.34, 0.20), (0.40, 0.18, 0.085), (radians(7), 0, radians(16)), "MAT_ChurchPlaster"),
        ((0.36, 0.30, 0.18), (0.12, -0.34, 0.075), (radians(-8), 0, radians(-6)), "MAT_ChurchConcrete"),
        ((0.50, 0.34, 0.24), (0.06, 0.08, 0.28), (radians(10), radians(8), radians(-11)), "MAT_ChurchConcrete"),
        ((0.34, 0.26, 0.18), (-0.28, -0.10, 0.25), (radians(-12), radians(6), radians(18)), "MAT_ChurchConcreteDark"),
        ((0.26, 0.22, 0.14), (0.38, -0.05, 0.23), (radians(14), radians(-10), radians(8)), "MAT_ChurchPlaster"),
        ((0.24, 0.18, 0.12), (-0.56, -0.24, 0.06), (radians(3), 0, radians(24)), "MAT_ChurchConcrete"),
        ((0.30, 0.20, 0.13), (0.56, 0.34, 0.055), (radians(-4), 0, radians(-20)), "MAT_ChurchConcreteDark"),
    ]
    for size, loc, rot, m in chunks:
        p.append(box(size, loc, rot=rot, mat_name=m, bevel=0.025, segs=1))
    # Ferros corbats i bigueta
    rods = [
        ((-0.16, 0.06, 0.20), (0.10, -0.06, 0.58)),
        ((0.26, 0.14, 0.16), (0.44, 0.30, 0.50)),
        ((-0.42, 0.12, 0.12), (-0.64, 0.26, 0.42)),
    ]
    for a, b in rods:
        p.append(cyl_between(a, b, 0.017, "MAT_Rust", 8, 0.004, "FerroRuna"))
    p.append(box((0.90, 0.07, 0.07), (0.05, 0.22, 0.36), rot=(radians(12), radians(8), radians(28)),
                 mat_name="MAT_Rust", bevel=0.012))
    return finish_asset(p, "CH_DebrisPile")


# ---------------------------------------------------------------------------
# 20. Finestra estreta de vitrall per a la façana exterior
# ---------------------------------------------------------------------------
def ch_slit_window():
    p = []
    # Origen al centre; la cara frontal és -Y.
    for sx in (-0.53, 0.53):
        p.append(box((0.19, 0.42, 5.40), (sx, 0, 0), mat_name="MAT_ChurchConcrete", bevel=0.028))
    for sz in (-2.595, 2.595):
        p.append(box((1.25, 0.44, 0.21), (0, 0, sz), mat_name="MAT_ChurchConcrete", bevel=0.028))
    # Mare d'acer i travessers
    p.append(box((0.06, 0.10, 4.92), (0, -0.02, 0), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.92, 0.10, 0.06), (0, -0.02, 0), mat_name="MAT_Steel", bevel=0.012))
    for z in (-2.44, -1.47, -0.49, 0.49, 1.47, 2.44):
        p.append(box((0.86, 0.10, 0.055), (0, -0.02, z), mat_name="MAT_Steel", bevel=0.01))
    # Deu panys de vidre acolorit (un de trencat i un de taulat)
    rows = [-1.965, -0.985, -0.005, 0.975, 1.955]
    colors = [
        ["MAT_ChurchGlassBlue", "MAT_ChurchGlassAmber"],
        ["MAT_ChurchGlassAmber", "MAT_ChurchGlassBlue"],
        ["MAT_ChurchGlassBlue", "MAT_ChurchGlassRed"],
        ["MAT_ChurchGlassRed", "MAT_ChurchGlassBlue"],
        ["MAT_ChurchGlassAmber", "MAT_ChurchGlassBlue"],
    ]
    for r, zc in enumerate(rows):
        for c, xc in enumerate((-0.20, 0.20)):
            if r == 2 and c == 1:
                # Pany trencat: taula de roure clavada
                p.append(box((0.38, 0.035, 0.90), (xc, -0.06, zc), rot=(0, 0, radians(3)),
                             mat_name="MAT_ChurchOakWorn", bevel=0.01))
                p.append(box((0.42, 0.03, 0.06), (xc, -0.085, zc + 0.26), rot=(0, 0, radians(-7)),
                             mat_name="MAT_ChurchOak", bevel=0.008))
                p.append(box((0.42, 0.03, 0.06), (xc, -0.085, zc - 0.27), rot=(0, 0, radians(5)),
                             mat_name="MAT_ChurchOak", bevel=0.008))
                continue
            if r == 4 and c == 0:
                p.append(box((0.38, 0.03, 0.88), (xc, -0.055, zc),
                             mat_name="MAT_GlassDirty", bevel=0.006))
                continue
            p.append(box((0.38, 0.03, 0.90), (xc, -0.055, zc), mat_name=colors[r][c], bevel=0.006))
    # Ampits i grafies de rovell
    p.append(box((1.31, 0.50, 0.10), (0, -0.04, -2.63), mat_name="MAT_ChurchConcreteDark", bevel=0.02))
    p.append(box((0.09, 0.03, 4.80), (-0.45, -0.085, 0), mat_name="MAT_Rust", bevel=0.006))
    return finish_asset(p, "CH_SlitWindow")


# ---------------------------------------------------------------------------
# 22. Armari de vestiments de la sagristia (roure fosc i bronze)
# ---------------------------------------------------------------------------
def ch_sacristy_cabinet():
    p = []
    W, D, H = 2.36, 0.58, 2.22
    p.append(box((W, D, 0.10), (0, 0, 0.05), mat_name="MAT_ChurchConcreteDark", bevel=0.014, segs=1))
    body_h = H - 0.24
    p.append(box((W - 0.04, D - 0.04, body_h), (0, 0, 0.10 + body_h * 0.5),
                 mat_name="MAT_ChurchOak", bevel=0.02))
    p.append(box((W + 0.04, D + 0.03, 0.06), (0, 0, H - 0.12),
                 mat_name="MAT_ChurchOakWorn", bevel=0.014))
    p.append(box((W + 0.08, D + 0.06, 0.07), (0, 0, H - 0.025),
                 mat_name="MAT_ChurchStone", bevel=0.016))
    yf = -D * 0.5 + 0.005
    for i, cx in enumerate((-0.76, 0.0, 0.76)):
        # Porta alta amb plafó i tirador de bronze
        p.append(box((0.68, 0.045, 1.44), (cx, yf, 1.30),
                     mat_name="MAT_ChurchOakWorn", bevel=0.02))
        p.append(box((0.56, 0.022, 1.24), (cx, yf - 0.03, 1.30),
                     mat_name="MAT_ChurchOak", bevel=0.012))
        p.append(box((0.48, 0.018, 0.21), (cx, yf - 0.043, 1.80),
                     mat_name="MAT_ChurchOakWorn", bevel=0.01))
        hx = cx + (0.23 if i == 0 else (-0.23 if i == 2 else 0.23))
        p.append(box((0.035, 0.05, 0.24), (hx, yf - 0.065, 1.18),
                     mat_name="MAT_ChurchBronze", bevel=0.009))
        for hz in (1.30, 1.56):
            p.append(cylinder(0.026, 0.045, (cx + (-0.31 if i == 0 else 0.31), yf - 0.015, hz),
                              (pi * 0.5, 0, 0), "MAT_Iron", segments=10))
        # Calaix inferior
        p.append(box((0.68, 0.038, 0.34), (cx, yf, 0.31),
                     mat_name="MAT_ChurchOak", bevel=0.015))
        p.append(box((0.20, 0.028, 0.045), (cx, yf - 0.04, 0.31),
                     mat_name="MAT_ChurchBronze", bevel=0.008))
    # Muntants verticals de roure entre portes
    for sx in (-1.14, -0.38, 0.38, 1.14):
        p.append(box((0.07, 0.05, body_h - 0.06), (sx, yf - 0.01, 0.10 + body_h * 0.5),
                     mat_name="MAT_ChurchOak", bevel=0.01))
    # Motllura inferior
    p.append(box((W + 0.02, D + 0.02, 0.05), (0, 0, 0.14),
                 mat_name="MAT_ChurchOakWorn", bevel=0.01))
    return finish_asset(p, "CH_SacristyCabinet")


BUILDERS = [
    ("CH_Pew", ch_pew),
    ("CH_Confessional", ch_confessional),
    ("CH_Altar", ch_altar),
    ("CH_Tabernacle", ch_tabernacle),
    ("CH_Crucifix", ch_crucifix),
    ("CH_Candelabra", ch_candelabra),
    ("CH_AltarCandlestick", ch_altar_candlestick),
    ("CH_VotiveRack", ch_votive_rack),
    ("CH_BaptismalFont", ch_baptismal_font),
    ("CH_HolyWaterStoup", ch_holy_water_stoup),
    ("CH_Ambo", ch_ambo),
    ("CH_CelebrantChair", ch_celebrant_chair),
    ("CH_Madonna", ch_madonna),
    ("CH_ChristStatue", ch_christ_statue),
    ("CH_StationPlaque", ch_station_plaque),
    ("CH_WallSconce", ch_wall_sconce),
    ("CH_NavePendant", ch_nave_pendant),
    ("CH_SanctuaryLamp", ch_sanctuary_lamp),
    ("CH_DebrisPile", ch_debris_pile),
    ("CH_SlitWindow", ch_slit_window),
    ("CH_SacristyCabinet", ch_sacristy_cabinet),
]


def validate_object(obj):
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
    non_manifold = sum(1 for e in bm.edges if len(e.link_faces) != 2)
    degenerate = sum(1 for f in bm.faces if f.calc_area() < 1e-9)
    vol = bm.calc_volume(signed=True)
    bm.free()
    return ngons, non_manifold, degenerate, vol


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


def validate_all(objs):
    bad = 0
    for obj in objs:
        ngons, non_manifold, degenerate, vol = validate_object(obj)
        ok = ngons == 0 and non_manifold == 0 and degenerate == 0 and vol > 0
        print("VALID %s | ok=%s ngons=%d nonmanifold=%d degenerate=%d vol=%.4f" % (
            obj.name, ok, ngons, non_manifold, degenerate, vol))
        if not ok:
            bad += 1
    return bad
