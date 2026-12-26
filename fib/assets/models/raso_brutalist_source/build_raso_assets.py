"""Kit Brutalista/Racionalista d'El Raso, la gasolinera i el Motel.

Genera tots els assets amb Blender (script procedimental, sense Tripo3D) cap a
`fib/assets/models/raso_brutalist/` amb el prefix `RB_`. Reutilitza
`mansion_builder_lib` (bisells, torns, barres, màscares de vèrtex i exportació
GLB) amb una paleta de formigó vist, totxo, acer pintat i acabats de motel.

Convencions: Blender Z amunt, metres reals, front cap a -Y (Godot +Z), origen
a la base per a peces de terra i al punt de muntatge per a peces de paret/
sostre. Els colors de vèrtex (R aresta, G brutícia baixa, B variació) surten
de `finish_asset`.
"""
import sys
import math
import bpy
import bmesh
import importlib
from math import asin, radians, sin, cos, pi, tau
from mathutils import Vector, Matrix, Euler, noise as mnoise

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere,
                                 prism_xz, prism_xy, join, finish_asset)

RASO_ROOT = r"F:\FIB\fib\assets\models\raso_brutalist"
L.ROOT = RASO_ROOT
# Els GLB hero d'El Raso surten sense cares coplanars entre materials: cada
# exportació separa els detalls (vidres, marcs, rètols, xapes) 2 mm.
L.RESOLVE_COPLANAR_DEFAULT = True

# Paleta de previsualització de Blender; Godot la substitueix per
# `RasoMaterialLibrary` / `HeroMaterialLibrary` segons el nom MAT_*.
L.MATERIALS.update({
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_HospitalWhite": ((0.60, 0.60, 0.54, 1.0), 0.58, 0.0),
    "MAT_HospitalGreen": ((0.15, 0.30, 0.23, 1.0), 0.52, 0.0),
    "MAT_EnamelWhite": ((0.64, 0.64, 0.58, 1.0), 0.26, 0.15),
    "MAT_Steel": ((0.18, 0.20, 0.23, 1.0), 0.34, 1.0),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Mattress": ((0.42, 0.43, 0.36, 1.0), 0.94, 0.0),
    "MAT_Curtain": ((0.20, 0.36, 0.31, 1.0), 0.95, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.90, 0.0),
    "MAT_GlassWindow": ((0.035, 0.055, 0.065, 1.0), 0.10, 0.35),
    "MAT_GlassFrosted": ((0.72, 0.64, 0.48, 1.0), 0.28, 0.0),
    "MAT_GlassDirty": ((0.11, 0.155, 0.14, 1.0), 0.12, 0.25),
    "MAT_ScreenGreen": ((0.08, 0.26, 0.20, 1.0), 0.20, 0.0),
    "MAT_RedLight": ((0.35, 0.03, 0.02, 1.0), 0.35, 0.0),
    "MAT_ColdLight": ((0.65, 0.75, 0.72, 1.0), 0.30, 0.0),
    "MAT_Wood": ((0.055, 0.032, 0.02, 1.0), 0.48, 0.0),
    "MAT_WoodWarm": ((0.20, 0.11, 0.055, 1.0), 0.55, 0.0),
    "MAT_Leather": ((0.20, 0.055, 0.035, 1.0), 0.52, 0.0),
    "MAT_Linen": ((0.52, 0.47, 0.38, 1.0), 0.95, 0.0),
    "MAT_PaintedMetal": ((0.022, 0.028, 0.027, 1.0), 0.42, 0.65),
    # Nous del kit d'El Raso / gasolinera / motel
    "MAT_BoardConcrete": ((0.20, 0.19, 0.16, 1.0), 0.88, 0.0),
    "MAT_BrickRaw": ((0.15, 0.055, 0.032, 1.0), 0.90, 0.0),
    "MAT_PaintOchre": ((0.32, 0.20, 0.05, 1.0), 0.56, 0.05),
    "MAT_PaintTeal": ((0.03, 0.095, 0.105, 1.0), 0.52, 0.05),
    "MAT_PaintRedFaded": ((0.20, 0.035, 0.025, 1.0), 0.56, 0.05),
    "MAT_SignWhite": ((0.55, 0.53, 0.44, 1.0), 0.45, 0.0),
    "MAT_AsphaltRoof": ((0.03, 0.03, 0.03, 1.0), 0.92, 0.0),
    "MAT_PoolTile": ((0.03, 0.095, 0.12, 1.0), 0.36, 0.0),
    "MAT_CarBlue": ((0.02, 0.055, 0.08, 1.0), 0.36, 0.45),
    "MAT_CarRust": ((0.11, 0.055, 0.03, 1.0), 0.86, 0.25),
    "MAT_Charcoal": ((0.012, 0.012, 0.014, 1.0), 0.85, 0.0),
    "MAT_CanvasTarp": ((0.18, 0.12, 0.06, 1.0), 0.92, 0.0),
    "MAT_MotelBlanket": ((0.18, 0.065, 0.03, 1.0), 0.94, 0.0),
    "MAT_MotelVinyl": ((0.08, 0.028, 0.022, 1.0), 0.52, 0.0),
    "MAT_MotelCarpet": ((0.035, 0.035, 0.033, 1.0), 0.96, 0.0),
    "MAT_MotelCurtain": ((0.06, 0.10, 0.095, 1.0), 0.95, 0.0),
    "MAT_DampStain": ((0.025, 0.035, 0.025, 1.0), 0.72, 0.0),
    "MAT_FreshConcrete": ((0.34, 0.33, 0.30, 1.0), 0.82, 0.0),
    "MAT_TownFlagRed": ((0.44, 0.055, 0.035, 1.0), 0.90, 0.0),
    "MAT_TownFlagYellow": ((0.68, 0.45, 0.08, 1.0), 0.90, 0.0),
    "MAT_NeonRed": ((0.60, 0.04, 0.025, 1.0), 0.35, 0.0),
    "MAT_NeonCyan": ((0.05, 0.45, 0.45, 1.0), 0.35, 0.0),
    "MAT_LampWarm": ((0.85, 0.55, 0.25, 1.0), 0.30, 0.0),
    # Rètol Googie del Motel: marró vermellós, groc mostassa i lletres crema.
    "MAT_MotelSignMaroon": ((0.28, 0.045, 0.05, 1.0), 0.58, 0.05),
    "MAT_MotelSignYellow": ((0.78, 0.56, 0.08, 1.0), 0.55, 0.05),
    "MAT_MotelSignCream": ((0.86, 0.80, 0.62, 1.0), 0.42, 0.02),
    # Plàstic de bosses d'escombraries: negre satinat, gris brut i verd fosc.
    "MAT_TrashBagBlack": ((0.018, 0.018, 0.021, 1.0), 0.30, 0.0),
    "MAT_TrashBagDusty": ((0.033, 0.035, 0.036, 1.0), 0.36, 0.0),
    "MAT_TrashBagGreen": ((0.014, 0.027, 0.022, 1.0), 0.32, 0.0),
})


def _grid_x(x0, x1, step):
    out = []
    v = x0
    while v <= x1 + 1e-6:
        out.append(v)
        v += step
    return out


def _win(parts, x, y, z, w=1.5, h=1.7, yaw=0.0, frame="MAT_Steel", sill=True,
         glass="MAT_GlassWindow", mullion=True):
    """Finestra enrasada en una façana frontal (placa al pla XZ, gruix a Y)."""
    if yaw == 0.0:
        parts.append(box((w + 0.34, 0.24, h + 0.30), (x, y + 0.03, z), mat_name="MAT_ConcreteDark", bevel=0.015, segs=1))
        parts.append(box((w, 0.06, h), (x, y - 0.10, z), mat_name=frame, bevel=0.01, segs=1))
        parts.append(box((w - 0.12, 0.035, h - 0.12), (x, y - 0.135, z), mat_name=glass, bevel=0.004, segs=1))
        if mullion:
            parts.append(box((0.055, 0.05, h - 0.12), (x, y - 0.16, z), mat_name=frame, bevel=0.006, segs=1))
            parts.append(box((w - 0.12, 0.05, 0.055), (x, y - 0.16, z + 0.12), mat_name=frame, bevel=0.006, segs=1))
        if sill:
            parts.append(box((w + 0.55, 0.42, 0.13), (x, y - 0.14, z - h * 0.5 - 0.14), mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))
    else:
        parts.append(box((0.24, w + 0.34, h + 0.30), (x + 0.03, y, z), mat_name="MAT_ConcreteDark", bevel=0.015, segs=1))
        parts.append(box((0.06, w, h), (x - 0.10, y, z), mat_name=frame, bevel=0.01, segs=1))
        parts.append(box((0.035, w - 0.12, h - 0.12), (x - 0.135, y, z), mat_name=glass, bevel=0.004, segs=1))
        if mullion:
            parts.append(box((0.05, 0.055, h - 0.12), (x - 0.16, y, z), mat_name=frame, bevel=0.006, segs=1))
        if sill:
            parts.append(box((0.42, w + 0.55, 0.13), (x - 0.14, y, z - h * 0.5 - 0.14), mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))


def _door_slab(parts, x, y, z, w=1.15, h=2.3, mat="MAT_PaintTeal", frame="MAT_ConcreteDark"):
    parts.append(box((w + 0.30, 0.16, h + 0.14), (x, y, z + 0.075), mat_name=frame, bevel=0.015, segs=1))
    parts.append(box((w, 0.08, h), (x, y - 0.12, z), mat_name=mat, bevel=0.012, segs=1))
    parts.append(box((0.07, 0.10, 0.20), (x + w * 0.34, y - 0.20, z), mat_name="MAT_Chrome", bevel=0.01, segs=1))
    parts.append(box((w - 0.24, 0.03, 0.34), (x, y - 0.175, z + h * 0.22), mat_name="MAT_Rust", bevel=0.004, segs=1))


def _steps(parts, x, y_front, z_top, width, count=3, rise=0.16, depth=0.42):
    # Els graons surten cap endavant (-Y, davant de la façana), no cap endins.
    # `y_front` és la vora interior del replà superior (costat de l'edifici);
    # els graons baixen cap a -Y: el més alt toca la façana i el més baix
    # queda més endavant, amb amplada decreixent cap amunt.
    for i in range(count):
        h = rise * float(i + 1)
        y_out = y_front - depth * float(count - i)
        parts.append(box((width - float(i) * 0.3, depth, h),
                         (x, y_out + depth * 0.5, h * 0.5),
                         mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))


# ===========================================================================
#  1. ESGLÉSIA BRUTALISTA
# ===========================================================================
def rb_church():
    p = []
    # Nau principal de formigó vist amb coberta plana i llanterna central.
    p.append(box((15.2, 19.0, 10.0), (0, 0.4, 5.0), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    p.append(box((16.0, 20.4, 0.55), (0, 0.0, 10.25), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
    p.append(box((3.4, 15.8, 1.5), (0, 0.6, 11.25), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((4.2, 16.6, 0.26), (0, 0.6, 12.12), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    # Claraboia de cinta a la llanterna
    for sx in (-1.72, 1.72):
        p.append(box((0.10, 13.6, 0.52), (sx, 0.6, 11.25), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
        for y in _grid_x(-5.6, 6.6, 2.44):
            p.append(box((0.16, 0.12, 0.62), (sx + (0.04 if sx > 0 else -0.04), y, 11.25), mat_name="MAT_Steel", bevel=0.008, segs=1))
    # Contraforts / brise-soleil laterals
    for sx in (-1, 1):
        for y in (-7.2, -3.6, 0.0, 3.6, 7.2):
            p.append(box((1.05, 0.85, 8.8), (sx * 7.9, y, 4.4), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
        for y in (-5.4, -1.8, 1.8, 5.4):
            p.append(box((0.14, 0.42, 5.2), (sx * 7.64, y, 5.6), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
            p.append(box((0.24, 0.62, 0.20), (sx * 7.74, y, 3.0), mat_name="MAT_ConcreteDark", bevel=0.012, segs=1))
    # Façana frontal massissa i portal en degradació
    p.append(box((16.0, 0.85, 10.8), (0, -9.62, 5.4), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
    p.append(box((3.8, 0.32, 4.5), (0, -10.08, 2.25), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    p.append(box((7.4, 2.9, 0.48), (0, -10.95, 5.05), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    for sx in (-2.75, 2.75):
        p.append(box((0.9, 1.9, 5.4), (sx, -10.45, 2.7), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    _steps(p, 0, -10.05, 0.0, 5.4, 3, 0.16, 0.42)
    # Finestres altes en fenedura a la façana (banda dreta)
    for x in (1.85, 3.55, 5.25):
        p.append(box((0.42, 0.2, 4.3), (x, -10.10, 7.6), mat_name="MAT_Charcoal", bevel=0.008, segs=1))
        p.append(box((0.28, 0.12, 4.0), (x, -10.20, 7.6), mat_name="MAT_GlassWindow", bevel=0.005, segs=1))
    # Creu monumental en relleu a la façana
    p.append(box((0.42, 0.34, 2.9), (4.1, -10.18, 7.9), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((1.75, 0.34, 0.42), (4.1, -10.18, 8.55), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    # Campanar asimètric a l'angle oest
    tx, ty = -6.0, -7.4
    p.append(box((5.0, 5.0, 19.2), (tx, ty, 9.6), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    for z in (3.9, 7.7, 11.5, 15.3):
        p.append(box((5.4, 5.4, 0.34), (tx, ty, z), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((5.9, 5.9, 0.55), (tx, ty, 19.45), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    # Campana oberta amb làmpades de formigó
    for face_y in (-9.92, -4.88):
        p.append(box((2.5, 0.22, 3.0), (tx, face_y, 17.4), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
        for i in range(4):
            p.append(box((0.24, 0.34, 3.1), (tx - 0.9 + i * 0.6, face_y + (0.08 if face_y < ty else -0.08), 17.4),
                         mat_name="MAT_ConcreteDark", bevel=0.012, segs=1))
    for face_x in (-8.52, -3.48):
        p.append(box((0.22, 2.5, 3.0), (face_x, ty, 17.4), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    # Creu del campanar
    p.append(box((0.42, 0.42, 3.1), (tx, ty, 21.25), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((1.9, 0.42, 0.42), (tx, ty, 21.85), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    # Taques d'humitat i esquerdes
    for spec in [((2.6, 0.06, 2.2), (2.9, -10.07, 2.1)), ((2.0, 0.06, 1.6), (-2.4, -10.07, 8.9)),
                 ((2.4, 0.06, 3.4), (-6.0, -9.95, 5.6)), ((1.2, 0.06, 2.0), (5.8, -10.07, 1.5))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_ConcreteDark", bevel=0.005, segs=1))
    return finish_asset(p, "RB_Church")


# ===========================================================================
#  2. AJUNTAMENT BRUTALISTA (4 plantes)
# ===========================================================================
def rb_town_hall():
    p = []
    # Cos baix de totxo i cos alt de formigó, amb franges de forjat.
    p.append(box((21.6, 19.6, 7.2), (0, 0, 3.6), mat_name="MAT_BrickRaw", bevel=0.03, segs=1))
    p.append(box((21.6, 19.6, 8.8), (0, 0, 11.6), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    for z, h in ((0.4, 0.8), (3.6, 0.30), (7.2, 0.42), (10.4, 0.30), (13.6, 0.30), (16.0, 0.42)):
        p.append(box((22.5, 20.5, h), (0, 0, z), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    # Façana sud: 4 plantes de finestres amb brise-soleil verticals
    fy = -9.85
    for floor in range(4):
        z = 2.25 + float(floor) * 3.5
        if floor == 0:
            xs = (-8.4, -4.9, 4.9, 8.4)
        else:
            xs = (-8.4, -4.9, -1.6, 1.6, 4.9, 8.4)
        for x in xs:
            _win(p, x, fy, z, 1.55, 1.85, 0.0, "MAT_Steel")
        if floor > 0:
            p.append(box((20.8, 0.55, 0.16), (0, fy - 0.28, z - 1.18), mat_name="MAT_ConcreteLight" if "MAT_ConcreteLight" in L.MATERIALS else "MAT_ConcreteRaw", bevel=0.015, segs=1))
    # Brise-soleil verticals: el central s'atura sota el rellotge perquè la
    # pilastra no li passi pel mig i la esfera quedi sencera.
    for x in (-10.2, -6.65, -3.25, 0.0, 3.25, 6.65, 10.2):
        if abs(x) < 0.001:
            p.append(box((0.34, 0.85, 6.4), (x, fy - 0.42, 10.0),
                         mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
        else:
            p.append(box((0.34, 0.85, 9.4), (x, fy - 0.42, 11.5),
                         mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    # Portalada amb porxo massís i columnes
    p.append(box((3.9, 0.42, 4.5), (0, fy - 0.14, 2.25), mat_name="MAT_Charcoal", bevel=0.015, segs=1))
    p.append(box((7.0, 3.0, 0.52), (0, fy - 1.45, 4.85), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    for sx in (-2.55, 2.55):
        p.append(box((0.62, 0.62, 4.6), (sx, fy - 2.55, 2.3), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
        p.append(box((0.86, 0.86, 0.28), (sx, fy - 2.55, 0.14), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    # El replà superior dels graons arriba fins al portal perquè la porta
    # interactiva hi recolzi sense que cap graó li tapi la part de baix.
    _steps(p, 0, fy - 0.30, 0.0, 5.6, 3, 0.16, 0.42)
    # Rellotge de formigó i màstil
    p.append(cylinder(1.12, 0.30, (0, fy - 0.22, 14.45), (pi * 0.5, 0, 0), "MAT_ConcreteDark", segments=36, bevel=0.03))
    p.append(cylinder(0.92, 0.10, (0, fy - 0.41, 14.45), (pi * 0.5, 0, 0), "MAT_SignWhite", segments=32))
    p.append(box((0.07, 0.05, 0.72), (0.0, fy - 0.48, 14.70), mat_name="MAT_Charcoal", bevel=0.005, segs=1))
    p.append(box((0.52, 0.05, 0.07), (0.20, fy - 0.48, 14.45), mat_name="MAT_Charcoal", bevel=0.005, segs=1))
    for i in range(12):
        a = tau * float(i) / 12.0
        p.append(box((0.05, 0.04, 0.14), (sin(a) * 0.80, fy - 0.47, 14.45 + cos(a) * 0.80),
                     rot=(0, a, 0), mat_name="MAT_ConcreteDark", bevel=0.004, segs=1))
    # Nucli d'escales amb fenedures verticals a l'extrem est
    p.append(box((3.0, 4.6, 17.2), (9.5, -7.0, 8.6), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
    for z in (4.2, 8.4, 12.6, 15.6):
        p.append(box((0.55, 0.24, 1.9), (9.5, -9.36, z), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
        p.append(box((0.34, 0.12, 1.6), (9.5, -9.46, z), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
    # Coberta: muret, caseta de màquines i màstil de bandera
    for spec in [((21.8, 0.35, 0.75), (0, 9.9, 16.35)), ((21.8, 0.35, 0.75), (0, -9.9, 16.35)),
                 ((0.35, 20.0, 0.75), (-10.9, 0, 16.35)), ((0.35, 20.0, 0.75), (10.9, 0, 16.35))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((4.6, 3.4, 1.7), (-5.6, 4.2, 17.0), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((5.1, 3.9, 0.22), (-5.6, 4.2, 17.95), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(cylinder(0.07, 5.0, (-9.2, -8.6, 18.9), mat_name="MAT_Steel", segments=12))
    # La bandera ja no és un parell de caixes rígides: és un asset propi
    # (`RB_TownHallFlag`) amb tela subdividida, esquinçada i animada pel vent.
    # Finestres laterals (est i oest) i taques
    for sx, yaw_side in ((-10.86, 1), (10.86, -1)):
        for z in (2.25, 5.75, 9.25, 12.75):
            for y in (-5.5, 0.0, 5.5):
                p.append(box((0.12, 1.35, 1.65), (sx, y, z), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
                p.append(box((0.18, 1.65, 0.16), (sx + yaw_side * 0.02, y, z - 0.94), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    for spec in [((2.6, 0.06, 2.0), (6.3, fy - 0.05, 12.3)), ((1.8, 0.06, 1.4), (-7.4, fy - 0.05, 4.6)),
                 ((2.0, 0.06, 1.8), (2.0, fy - 0.05, 8.6))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_ConcreteDark", bevel=0.005, segs=1))
    return finish_asset(p, "RB_TownHall")


# ===========================================================================
#  2b. BANDERA DE L'AJUNTAMENT (tela esquinçada i onejant)
# ===========================================================================
def rb_town_hall_flag():
    """Bandera gran de l'Ajuntament: 3,8 × 2,1 m, amb vol esquinçat, un forat
    i una esquerda. El pal queda a `RB_TownHall`; l'origen és al punte de
    subjecció (pal) perquè el shader l'ancori per `x = 0`."""
    width = 3.8
    height = 2.1
    thick = 0.018
    cols = 26
    rows = 14

    def smoothstep(a, b, x):
        t = max(0.0, min(1.0, (x - a) / (b - a)))
        return t * t * (3.0 - 2.0 * t)

    def point(u, v):
        # v = 0 a dalt, 1 a baix; u = 0 al pal, 1 al vol.
        # Vol esfilagarsat i caigut, vora inferior amb una tira penjant.
        trim = 0.15 * smoothstep(0.45, 1.0, v) + 0.028 * sin(v * 23.0 + 0.4) + 0.018 * sin(v * 47.0 + 1.7)
        x = width * u * (1.0 - trim)
        bottom_rise = 0.16 * smoothstep(0.5, 1.0, u) + 0.026 * sin(u * 29.0 + 0.6) + 0.016 * sin(u * 61.0 + 1.2)
        tatter = 0.11 * math.exp(-((u - 0.58) / 0.05) ** 2)
        droop = 0.08 * (u ** 1.7)
        z_top = height * 0.5 - droop
        z_bottom = -height * 0.5 + bottom_rise - tatter - droop
        z = z_top - v * (z_top - z_bottom)
        return (x, z)

    def alive(c, r):
        u = (float(c) + 0.5) / float(cols)
        v = (float(r) + 0.5) / float(rows)
        # Esquerda des del vol cap endins, a l'alçada del groc.
        if 0.44 <= v <= 0.58 and u > 0.73 + abs(v - 0.51) * 0.8:
            return False
        # Forat irregular a la meitat inferior.
        if ((u - 0.61) / 0.055) ** 2 + ((v - 0.66) / 0.075) ** 2 < 1.0:
            return False
        # Estrips a la vora del vol.
        if u > 0.90 and 0.27 < v < 0.34:
            return False
        if u > 0.86 and v > 0.88:
            return False
        return True

    def face_mat(c, r):
        v = (float(r) + 0.5) / float(rows)
        return 0 if (v < 0.25 or v >= 0.75) else 1

    verts = []
    faces = []
    mats = []
    vid = {}

    def add_vert(layer, i, j):
        key = (layer, i, j)
        if key in vid:
            return vid[key]
        u = float(i) / float(cols)
        v = float(j) / float(rows)
        x, z = point(u, v)
        y = -thick * 0.5 if layer == 0 else thick * 0.5
        idx = len(verts)
        verts.append((x, y, z))
        vid[key] = idx
        return idx

    for r in range(rows):
        for c in range(cols):
            if not alive(c, r):
                continue
            m = face_mat(c, r)
            f00 = add_vert(0, c, r)
            f10 = add_vert(0, c + 1, r)
            f11 = add_vert(0, c + 1, r + 1)
            f01 = add_vert(0, c, r + 1)
            b00 = add_vert(1, c, r)
            b10 = add_vert(1, c + 1, r)
            b11 = add_vert(1, c + 1, r + 1)
            b01 = add_vert(1, c, r + 1)
            faces.append((f00, f01, f11, f10))
            mats.append(m)
            faces.append((b00, b10, b11, b01))
            mats.append(m)
            # Tancament lateral a les vores de la tela (forat, esquerda i vol).
            if r == 0 or not alive(c, r - 1):
                faces.append((f00, f10, b10, b00))
                mats.append(m)
            if r == rows - 1 or not alive(c, r + 1):
                faces.append((f01, b01, b11, f11))
                mats.append(m)
            if c == 0 or not alive(c - 1, r):
                faces.append((f00, b00, b01, f01))
                mats.append(m)
            if c == cols - 1 or not alive(c + 1, r):
                faces.append((f10, f11, b11, b10))
                mats.append(m)

    me = bpy.data.meshes.new("RB_TownHallFlag")
    me.from_pydata(verts, [], faces)
    me.update()
    me.validate()
    obj = bpy.data.objects.new("RB_TownHallFlag", me)
    L._link_to_export(obj)
    me.materials.append(L.mat("MAT_TownFlagRed"))
    me.materials.append(L.mat("MAT_TownFlagYellow"))
    for i, poly in enumerate(me.polygons):
        poly.material_index = mats[i]
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    L._shade(obj, 38.0)
    return finish_asset([obj], "RB_TownHallFlag")


# ===========================================================================
#  3-4. HABITATGES RACIONALISTES (2 plantes i 1 planta)
# ===========================================================================
def _house_common(p, floors):
    h = 3.6 * float(floors) + 0.35
    # Marcs de formigó i tancaments de totxo
    p.append(box((9.5, 9.5, h - 0.35), (0, 0, (h - 0.35) * 0.5), mat_name="MAT_BrickRaw", bevel=0.03, segs=1))
    for sx in (-4.85, 4.85):
        for sy in (-4.85, 4.85):
            p.append(box((0.42, 0.42, h), (sx, sy, h * 0.5), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    for floor in range(floors):
        z = 0.15 + 3.65 * float(floor)
        p.append(box((10.15, 10.15, 0.30), (0, 0, z), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    # Forjat de coberta i murets de terrassa
    p.append(box((10.15, 10.15, 0.26), (0, 0, h - 0.1), mat_name="MAT_AsphaltRoof", bevel=0.02, segs=1))
    for spec in [((10.2, 0.28, 0.62), (0, 4.92, h + 0.25)), ((10.2, 0.28, 0.62), (0, -4.92, h + 0.25)),
                 ((0.28, 10.2, 0.62), (-4.92, 0, h + 0.25)), ((0.28, 10.2, 0.62), (4.92, 0, h + 0.25))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    # Façana frontal (y = -4.9)
    fy = -4.88
    _door_slab(p, 0.0, fy - 0.02, 1.25, 1.6, 2.45, "MAT_PaintTeal")
    p.append(box((2.6, 1.15, 0.18), (0, fy - 0.58, 2.85), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    for x in (-2.95, 2.95):
        _win(p, x, fy, 1.85, 1.45, 1.5, 0.0, "MAT_Steel")
    if floors >= 2:
        # Balcó corregut de planta primera amb barana d'acer que envolta el
        # davant i les dues testeres fins a la façana (abans quedaven obertes).
        p.append(box((7.6, 1.7, 0.18), (0, fy - 0.82, 3.72), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
        rail_x = 3.68
        rail_y = fy - 1.58
        wall_y = fy - 0.02
        for x in (-rail_x, -2.45, -1.2, 0.0, 1.2, 2.45, rail_x):
            p.append(box((0.055, 0.055, 1.0), (x, rail_y, 4.28), mat_name="MAT_Steel", bevel=0.006, segs=1))
        p.append(box((rail_x * 2.0 + 0.07, 0.07, 0.07), (0, rail_y, 4.78), mat_name="MAT_Steel", bevel=0.008, segs=1))
        p.append(box((rail_x * 2.0 + 0.07, 0.05, 0.05), (0, rail_y, 4.32), mat_name="MAT_Steel", bevel=0.006, segs=1))
        side_len = wall_y - rail_y
        side_mid = (wall_y + rail_y) * 0.5
        for sx in (-rail_x, rail_x):
            for k in range(4):
                yy = rail_y + side_len * float(k) / 3.0
                p.append(box((0.055, 0.055, 1.0), (sx, yy, 4.28), mat_name="MAT_Steel", bevel=0.006, segs=1))
            p.append(box((0.07, side_len + 0.07, 0.07), (sx, side_mid, 4.78), mat_name="MAT_Steel", bevel=0.008, segs=1))
            p.append(box((0.05, side_len + 0.05, 0.05), (sx, side_mid, 4.32), mat_name="MAT_Steel", bevel=0.006, segs=1))
        # Porta practicable al balcó: recolza sobre la llosa (z = 3.81) i
        # substitueix l'antic finestral que no permetia sortir-hi.
        _door_slab(p, -2.35, fy - 0.02, 3.81 + 2.15 * 0.5, 1.15, 2.15, "MAT_PaintOchre")
        _win(p, 1.35, fy, 5.55, 1.65, 1.45, 0.0, "MAT_Steel", sill=False)
        _win(p, 3.8, fy, 5.55, 0.85, 1.45, 0.0, "MAT_Steel", sill=False)
        # Brise-soleil vertical de formigó
        p.append(box((0.26, 0.95, 3.2), (-0.35, fy - 0.45, 5.4), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    else:
        for x in (-3.4, 3.4):
            _win(p, x, fy, 1.85, 1.3, 1.5, 0.0, "MAT_Steel")
    # Finestres i detalls laterals (est i oest)
    for sx, yaw_side in ((-4.88, 1), (4.88, -1)):
        for floor in range(floors):
            z = 1.85 + float(floor) * 3.65
            for y in (-2.2, 2.2):
                p.append(box((0.12, 1.15, 1.4), (sx, y, z), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
                p.append(box((0.18, 1.45, 0.14), (sx + yaw_side * 0.03, y, z - 0.82), mat_name="MAT_ConcreteRaw", bevel=0.01, segs=1))
    # Baixant d'aigua i instal·lacions de coberta. El paviment de la terrassa
    # queda a `roof_top`: cada equip hi recolza amb la seva base, sense flotar.
    roof_top = h + 0.03
    p.append(box((0.13, 0.13, h - 0.4), (4.72, -4.95, (h - 0.4) * 0.5), mat_name="MAT_Rust", bevel=0.01, segs=1))
    ac_h = 0.85
    p.append(box((1.25, 1.0, ac_h), (2.8, 2.6, roof_top + ac_h * 0.5), mat_name="MAT_PaintedMetal", bevel=0.02, segs=1))
    p.append(box((1.35, 1.1, 0.12), (2.8, 2.6, roof_top + ac_h + 0.06), mat_name="MAT_ConcreteDark", bevel=0.012, segs=1))
    if floors >= 2:
        hut_h = 0.85
        p.append(box((1.7, 1.7, hut_h), (-2.8, 2.6, roof_top + hut_h * 0.5), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
        p.append(cylinder(0.06, 1.2, (-2.8, 2.6, roof_top + hut_h + 0.575), mat_name="MAT_Rust", segments=10))
    else:
        p.append(cylinder(0.55, 1.0, (-2.7, 2.7, roof_top + 0.5), mat_name="MAT_ConcreteRaw", segments=20, bevel=0.02))
    # Taques i esquerdes a la façana
    p.append(box((2.2, 0.06, 1.6), (2.6, fy - 0.05, 0.95), mat_name="MAT_ConcreteDark", bevel=0.005, segs=1))
    p.append(box((0.06, 0.06, 1.8), (-4.95, fy - 0.05, 3.2), mat_name="MAT_Charcoal", bevel=0.005, segs=1))
    return h


def rb_house_2f():
    p = []
    _house_common(p, 2)
    # Tanca baixa de formigó a l'entrada
    p.append(box((4.2, 0.22, 0.95), (0, -5.75, 0.475), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    return finish_asset(p, "RB_HouseBlock2F")


def rb_house_1f():
    p = []
    _house_common(p, 1)
    p.append(box((3.4, 0.22, 0.85), (0, -5.6, 0.425), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    return finish_asset(p, "RB_HouseBlock1F")


# ===========================================================================
#  5-6. FÀBRICA (nau amb teulada en dent de serra) i xemeneia
# ===========================================================================
def _factory_hall(name, ruined=False):
    p = []
    # Nau: sòcol de formigó, cos de totxo i pilastres de formigó
    p.append(box((30.4, 20.4, 1.1), (0, 0, 0.55), mat_name="MAT_ConcreteDark", bevel=0.03, segs=1))
    p.append(box((29.6, 19.6, 10.9), (0, 0, 6.55), mat_name="MAT_BrickRaw", bevel=0.03, segs=1))
    for x in (-14.8, -9.6, -4.8, 0.0, 4.8, 9.6, 14.8):
        p.append(box((0.62, 0.55, 11.0), (x, -9.9, 6.5), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
        p.append(box((0.62, 0.55, 11.0), (x, 9.9, 6.5), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    p.append(box((30.2, 20.2, 0.45), (0, 0, 12.2), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    # Teulada en dent de serra (5 naus)
    bay_w = 6.0
    angle = radians(18.0)
    panel_len = bay_w / cos(angle)
    rise = bay_w * (rise_tan := __import__("math").tan(angle))
    for i in range(5):
        x = -15.0 + bay_w * (float(i) + 0.5)
        if ruined and i == 3:
            for y in (-7.0, -2.5, 2.5, 7.0):
                p.append(box((0.26, 20.2, 0.34), (x, 0, 12.95), mat_name="MAT_Steel", bevel=0.02, segs=1))
            # Blocs trencats a la vora del forat
            p.append(box((2.4, 2.0, 0.35), (x - 1.1, -8.2, 12.55), rot=(radians(6), 0, radians(-12)), mat_name="MAT_BrickRaw", bevel=0.02, segs=1))
            p.append(box((1.8, 1.6, 0.32), (x + 1.2, 8.4, 12.5), rot=(radians(-9), 0, radians(9)), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
            continue
        mat = "MAT_AsphaltRoof" if i % 2 == 0 else "MAT_ConcreteDark"
        p.append(box((panel_len + 0.08, 20.7, 0.22), (x, 0, 12.35 + rise * 0.5), rot=(0, angle, 0), mat_name=mat, bevel=0.02, segs=1))
        gx = x + bay_w * 0.5 - 0.10
        p.append(box((0.14, 20.0, rise * 0.72), (gx, 0, 12.35 + rise * 0.62), mat_name="MAT_GlassWindow", bevel=0.01, segs=1))
        for y in (-9.8, -4.9, 0.0, 4.9, 9.8):
            p.append(box((0.22, 0.14, rise * 0.90), (gx, y, 12.35 + rise * 0.60), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Façana frontal (y = -9.8): moll de càrrega amb persiana metàl·lica
    fy = -9.84
    p.append(box((7.6, 0.35, 6.5), (0, fy - 0.10, 3.45), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    for i in range(8):
        p.append(box((7.1, 0.16, 0.10), (0, fy - 0.32, 0.62 + float(i) * 0.78), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(box((8.3, 0.65, 0.45), (0, fy - 0.34, 7.05), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    # Porta d'oficines a l'oest (x = -11.5): marc, porxo i llum
    dx = -11.5
    p.append(box((2.2, 0.35, 3.0), (dx, fy - 0.10, 1.5), mat_name="MAT_Charcoal", bevel=0.015, segs=1))
    p.append(box((3.3, 1.7, 0.26), (dx, fy - 0.75, 3.45), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    for sx in (-1.05, 1.05):
        p.append(box((0.14, 0.14, 3.3), (dx + sx, fy - 0.25, 1.65), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((0.48, 0.20, 0.14), (dx, fy - 0.72, 3.26), mat_name="MAT_LampWarm", bevel=0.02, segs=1))
    # Finestres d'oficines a la façana nord (6.2 i 9.2 m)
    for z in (6.3, 9.3):
        for x in (-11.5, -7.5, 7.5, 11.5):
            _win(p, x, fy, z, 1.55, 1.85, 0.0, "MAT_Steel")
    # Banda de rètol de formigó (sobre l'entrada, prou ample per al nom)
    p.append(box((16.5, 0.30, 1.8), (0, fy - 0.12, 10.35), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((15.8, 0.08, 1.3), (0, fy - 0.30, 10.35), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    for x in (-7.8, 7.8):
        p.append(box((0.28, 0.28, 1.5), (x, fy - 0.26, 10.35), mat_name="MAT_Steel", bevel=0.015, segs=1))
    # Finestres laterals
    for sx, yaw_side in ((-14.84, 1), (14.84, -1)):
        for y in (-6.0, -2.0, 2.0, 6.0):
            p.append(box((0.14, 1.3, 3.8), (sx, y, 7.8), mat_name="MAT_GlassWindow", bevel=0.008, segs=1))
            p.append(box((0.22, 1.55, 0.18), (sx + yaw_side * 0.03, y, 5.8), mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))
    if ruined:
        # Esquerdes i esvorancs al coronament
        p.append(box((3.4, 0.4, 2.4), (11.2, fy - 0.12, 11.0), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    return finish_asset(p, name)


def rb_factory_hall():
    return _factory_hall("RB_FactoryHall", False)


def rb_factory_hall_ruined():
    return _factory_hall("RB_FactoryHallRuined", True)


def rb_chimney():
    p = []
    p.append(box((3.8, 3.8, 1.2), (0, 0, 0.6), mat_name="MAT_ConcreteDark", bevel=0.03, segs=1))
    p.append(box((3.0, 3.0, 16.2), (0, 0, 9.3), mat_name="MAT_BrickRaw", bevel=0.03, segs=1))
    for z in (5.2, 9.0, 12.8, 16.4):
        p.append(box((3.45, 3.45, 0.32), (0, 0, z), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((3.55, 3.55, 0.85), (0, 0, 17.8), mat_name="MAT_BrickRaw", bevel=0.025, segs=1))
    p.append(box((3.85, 3.85, 0.42), (0, 0, 18.4), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(box((2.5, 2.5, 0.12), (0, 0, 18.64), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    p.append(box((0.26, 0.26, 0.26), (1.68, 1.68, 18.76), mat_name="MAT_RedLight", bevel=0.02, segs=1))
    return finish_asset(p, "RB_Chimney")


# ===========================================================================
#  7. GASOLINERA: marquesina, sortidor, botiga i tòtem
# ===========================================================================
def rb_gas_canopy():
    p = []
    # Llosa de coberta amb cassetons i nervis vistos
    p.append(box((20.4, 15.4, 0.92), (0, 0, 5.06), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
    p.append(box((20.8, 15.8, 0.18), (0, 0, 5.61), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    for x in _grid_x(-9.0, 9.0, 2.0):
        p.append(box((0.26, 14.2, 0.40), (x, 0, 4.48), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    for y in _grid_x(-6.3, 6.3, 2.1):
        p.append(box((19.2, 0.26, 0.34), (0, y, 4.42), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    # Faixa pintada vermella i rètol de la gasolinera
    p.append(box((20.55, 0.10, 0.34), (0, -7.74, 5.22), mat_name="MAT_PaintRedFaded", bevel=0.012, segs=1))
    p.append(box((20.55, 0.10, 0.34), (0, 7.74, 5.22), mat_name="MAT_PaintRedFaded", bevel=0.012, segs=1))
    for sx in (-10.24, 10.24):
        p.append(box((0.10, 15.5, 0.34), (sx, 0, 5.22), mat_name="MAT_PaintRedFaded", bevel=0.012, segs=1))
    p.append(box((5.6, 0.26, 0.72), (0, -7.88, 5.18), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    p.append(box((4.8, 0.10, 0.18), (0, -8.04, 5.26), mat_name="MAT_PaintOchre", bevel=0.01, segs=1))
    p.append(box((3.6, 0.10, 0.16), (-1.4, -8.06, 5.04), mat_name="MAT_SignWhite", bevel=0.01, segs=1))
    # Quatre columnes de formigó amb basament i capitell
    for sx in (-8.0, 8.0):
        for sy in (-6.5, 6.5):
            p.append(box((0.95, 0.95, 0.34), (sx, sy, 0.17), mat_name="MAT_ConcreteDark", bevel=0.03, segs=1))
            p.append(box((0.55, 0.55, 4.75), (sx, sy, 2.55), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
            p.append(box((0.82, 0.82, 0.28), (sx, sy, 4.78), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
            p.append(box((0.64, 0.64, 0.32), (sx, sy, 0.52), mat_name="MAT_Rust", bevel=0.01, segs=1))
    # Lluminàries lineals sota la marquesina
    for x in (-5.0, 0.0, 5.0):
        for y in (-3.2, 3.2):
            p.append(box((2.2, 0.42, 0.14), (x, y, 4.20), mat_name="MAT_PaintedMetal", bevel=0.015, segs=1))
            p.append(box((1.9, 0.30, 0.05), (x, y, 4.12), mat_name="MAT_ColdLight", bevel=0.01, segs=1))
    return finish_asset(p, "RB_GasCanopy")


def rb_fuel_pump():
    p = []
    # Illot de formigó
    p.append(box((1.35, 0.95, 0.18), (0, 0, 0.09), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(box((1.15, 0.78, 0.06), (0, 0, 0.21), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    # Cos del sortidor
    p.append(box((0.64, 0.44, 1.52), (0, 0.05, 0.98), mat_name="MAT_EnamelWhite", bevel=0.035, segs=1))
    p.append(box((0.68, 0.48, 0.18), (0, 0.05, 1.78), mat_name="MAT_PaintRedFaded", bevel=0.025, segs=1))
    p.append(box((0.76, 0.56, 0.12), (0, 0.05, 1.92), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((0.72, 0.52, 0.10), (0, 0.05, 0.30), mat_name="MAT_Rust", bevel=0.02, segs=1))
    # Panell frontal (cap a -Y): finestreta, números, comandaments
    p.append(box((0.52, 0.06, 0.48), (0, -0.19, 1.42), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((0.42, 0.04, 0.34), (0, -0.23, 1.44), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
    p.append(box((0.32, 0.025, 0.07), (0, -0.26, 1.45), mat_name="MAT_SignWhite", bevel=0.004, segs=1))
    p.append(box((0.44, 0.05, 0.36), (0, -0.21, 0.82), mat_name="MAT_PaintTeal", bevel=0.012, segs=1))
    for i in range(4):
        p.append(box((0.34, 0.025, 0.035), (0, -0.245, 0.68 + float(i) * 0.09), mat_name="MAT_Charcoal", bevel=0.004, segs=1))
    # Lateral amb mànega i broquet
    p.append(bar3((0.36, 0.02, 1.55), (0.58, -0.06, 1.18), 0.055, 0.055, "MAT_Charcoal", 0.012, "Manega"))
    p.append(bar3((0.58, -0.06, 1.18), (0.62, -0.10, 0.72), 0.050, 0.050, "MAT_Charcoal", 0.012, "Manega"))
    p.append(bar3((0.62, -0.10, 0.72), (0.42, -0.16, 0.52), 0.050, 0.050, "MAT_Charcoal", 0.012, "Manega"))
    p.append(box((0.14, 0.10, 0.30), (0.38, -0.20, 0.54), rot=(radians(18), 0, 0), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((0.20, 0.14, 0.10), (0.44, -0.26, 0.44), mat_name="MAT_Rust", bevel=0.015, segs=1))
    p.append(box((0.12, 0.08, 0.26), (0.36, 0.02, 1.58), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Finestra del panell lateral i tapes
    p.append(box((0.05, 0.30, 1.0), (0.33, 0.12, 1.02), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(cylinder(0.16, 0.06, (0, -0.02, 2.02), mat_name="MAT_GlassFrosted", segments=20, bevel=0.02))
    p.append(cylinder(0.09, 0.08, (0, -0.02, 2.10), mat_name="MAT_Steel", segments=14))
    return finish_asset(p, "RB_FuelPump")


def rb_gas_shop():
    p = []
    # Botiga/taller de la gasolinera: cos baix de totxo amb pòrtics de formigó.
    # Alçada continguda (coberta a 4,15 m) perquè la marquesina gran (a 4,6 m)
    # passi per sobre sense intersectar-hi.
    p.append(box((12.2, 9.2, 0.32), (0, 0, 0.16), mat_name="MAT_ConcreteDark", bevel=0.03, segs=1))
    p.append(box((11.5, 8.7, 3.55), (0, 0, 2.1), mat_name="MAT_BrickRaw", bevel=0.03, segs=1))
    for sx in (-5.45, 5.45):
        for sy in (-4.05, 4.05):
            p.append(box((0.62, 0.62, 3.85), (sx, sy, 2.12), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    p.append(box((12.9, 9.9, 0.36), (0, 0, 3.96), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    p.append(box((12.3, 9.3, 0.14), (0, 0, 4.21), mat_name="MAT_AsphaltRoof", bevel=0.02, segs=1))
    # Ràfec frontal curt
    p.append(box((12.9, 1.0, 0.22), (0, -4.85, 3.72), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    for sx in (-5.85, 5.85):
        p.append(box((0.20, 0.20, 3.5), (sx, -5.25, 1.9), mat_name="MAT_Steel", bevel=0.02, segs=1))
    # Façana nord (y = -4.38): porta central, aparador i finestres
    fy = -4.38
    p.append(box((2.3, 0.30, 2.50), (0, fy, 1.42), mat_name="MAT_Charcoal", bevel=0.015, segs=1))
    p.append(box((2.6, 0.22, 0.20), (0, fy - 0.12, 2.78), mat_name="MAT_Steel", bevel=0.015, segs=1))
    # Aparador esquerre amb vidre i muntants
    p.append(box((3.9, 0.22, 1.95), (-3.35, fy, 1.82), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((3.62, 0.06, 1.68), (-3.35, fy - 0.09, 1.82), mat_name="MAT_GlassWindow", bevel=0.006, segs=1))
    for x in (-4.55, -3.35, -2.15):
        p.append(box((0.08, 0.10, 1.72), (x, fy - 0.15, 1.82), mat_name="MAT_Steel", bevel=0.01, segs=1))
    p.append(box((4.2, 0.5, 0.16), (-3.35, fy - 0.18, 0.72), mat_name="MAT_ConcreteRaw", bevel=0.015, segs=1))
    # Finestra dreta (amb fusta clavada)
    _win(p, 3.6, fy, 1.85, 1.8, 1.65, 0.0, "MAT_Steel")
    p.append(box((1.4, 0.07, 0.24), (3.6, fy - 0.25, 2.12), rot=(0, 0, radians(-9)), mat_name="MAT_Plywood", bevel=0.015, segs=1))
    p.append(box((1.4, 0.07, 0.22), (3.6, fy - 0.25, 1.62), rot=(0, 0, radians(7)), mat_name="MAT_Plywood", bevel=0.015, segs=1))
    # Banda de rètol pintada (MERCADO es posa amb Label3D al codi)
    p.append(box((8.4, 0.20, 0.64), (-1.6, fy - 0.14, 3.32), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    p.append(box((7.6, 0.06, 0.14), (-1.6, fy - 0.26, 3.44), mat_name="MAT_PaintRedFaded", bevel=0.01, segs=1))
    p.append(box((5.2, 0.06, 0.12), (-2.4, fy - 0.26, 3.22), mat_name="MAT_SignWhite", bevel=0.01, segs=1))
    # Porta de servei/taller a l'este (x = +5.85)
    p.append(box((0.24, 4.2, 2.6), (5.78, 0.4, 1.62), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    for i in range(8):
        p.append(box((0.14, 3.95, 0.09), (5.90, 0.4, 0.45 + float(i) * 0.28), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(box((0.42, 4.6, 0.28), (5.8, 0.4, 3.05), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    # Finestra oest i instal·lacions a la coberta (a l'extrem est, fora de la marquesina)
    for y in (-2.0, 2.0):
        p.append(box((0.16, 1.35, 1.2), (-5.82, y, 2.1), mat_name="MAT_GlassWindow", bevel=0.008, segs=1))
        p.append(box((0.24, 1.6, 0.14), (-5.85, y, 1.42), mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))
    p.append(box((1.6, 1.1, 0.62), (-4.2, 2.2, 4.58), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    p.append(box((1.75, 1.25, 0.10), (-4.2, 2.2, 4.94), mat_name="MAT_ConcreteDark", bevel=0.015, segs=1))
    p.append(box((0.8, 0.8, 0.45), (-4.2, -2.2, 4.50), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(cylinder(0.08, 1.0, (-5.2, 0.5, 4.75), mat_name="MAT_Rust", segments=12))
    p.append(box((0.10, 0.10, 3.8), (5.55, -4.6, 2.0), mat_name="MAT_Rust", bevel=0.01, segs=1))
    # Taques d'humitat i cartells vells
    p.append(box((2.4, 0.08, 1.4), (4.4, fy - 0.08, 0.82), mat_name="MAT_ConcreteDark", bevel=0.006, segs=1))
    return finish_asset(p, "RB_GasShop")


def rb_gas_totem():
    p = []
    p.append(box((2.0, 1.1, 0.45), (0, 0, 0.225), mat_name="MAT_ConcreteDark", bevel=0.03, segs=1))
    p.append(box((1.65, 0.42, 5.7), (0, 0, 3.3), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
    p.append(box((1.9, 0.56, 0.18), (0, 0, 6.24), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    for side in (-1, 1):
        y = side * 0.235
        p.append(box((1.32, 0.06, 4.85), (0, y, 3.3), mat_name="MAT_Charcoal", bevel=0.015, segs=1))
        p.append(box((1.18, 0.05, 0.55), (0, y + side * 0.02, 5.48), mat_name="MAT_PaintRedFaded", bevel=0.015, segs=1))
        p.append(box((0.86, 0.05, 0.14), (0, y + side * 0.03, 5.52), mat_name="MAT_SignWhite", bevel=0.01, segs=1))
        for i in range(4):
            z = 4.72 - float(i) * 0.78
            p.append(box((1.05, 0.05, 0.58), (0, y + side * 0.02, z), mat_name="MAT_PaintOchre" if i == 0 else "MAT_SignWhite", bevel=0.012, segs=1))
            p.append(box((0.66, 0.04, 0.14), (0.06, y + side * 0.055, z), mat_name="MAT_Charcoal", bevel=0.008, segs=1))
        p.append(box((1.2, 0.05, 0.9), (0, y + side * 0.02, 1.05), mat_name="MAT_PaintTeal", bevel=0.015, segs=1))
    p.append(box((1.7, 0.50, 0.35), (0, 0, 0.75), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    return finish_asset(p, "RB_GasTotem")


# ===========================================================================
#  8. MOTEL EXTERIOR I PISCINA
# ===========================================================================
def rb_motel_block():
    p = []
    # Cos principal: planta baixa i primera, amb passadís exterior a l'oest.
    # Blender: X = llarg de façana (24 m), Y = fondària (20 m), front a -Y.
    p.append(box((24.4, 20.4, 0.36), (0, 0, 0.18), mat_name="MAT_ConcreteDark", bevel=0.03, segs=1))
    p.append(box((23.6, 19.6, 7.45), (0, 0, 4.02), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    p.append(box((24.3, 20.3, 0.36), (0, 0, 7.92), mat_name="MAT_AsphaltRoof", bevel=0.03, segs=1))
    # Murets de coberta
    for spec in [((24.4, 0.32, 0.72), (0, 10.0, 8.4)), ((24.4, 0.32, 0.72), (0, -10.0, 8.4)),
                 ((0.32, 20.3, 0.72), (-12.05, 0, 8.4)), ((0.32, 20.3, 0.72), (12.05, 0, 8.4))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    # Franges de forjat profundes i ràfec
    p.append(box((24.7, 0.72, 0.34), (0, -9.95, 4.02), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    p.append(box((24.8, 0.85, 0.42), (0, -9.95, 8.05), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((0.45, 20.1, 0.34), (-11.98, 0, 4.02), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((0.45, 20.1, 0.34), (11.98, 0, 4.02), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    # Passadís exterior volat a la façana oest (front -Y): llosa, barana i pilars
    p.append(box((25.0, 2.5, 0.22), (0, -11.25, 4.20), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(box((25.0, 2.5, 0.20), (0, -11.25, 0.20), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    p.append(box((24.8, 0.18, 0.92), (0, -12.42, 4.78), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((24.9, 0.07, 0.07), (0, -12.42, 5.33), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for x in _grid_x(-12.0, 12.0, 2.0):
        p.append(box((0.09, 0.09, 1.25), (x, -12.42, 4.78), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Tancament de les dues testeres del balcó fins a la façana. El tester
    # nord va de punta a punta; el sud deixa el buit de l'escala exterior
    # (y = -11.7..-10.3), amb els dos brancals corresponents.
    end_x = 12.42
    p.append(box((0.18, 2.55, 0.92), (-end_x, -11.20, 4.78), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((0.07, 2.58, 0.07), (-end_x, -11.20, 5.33), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for y in (-12.42, -11.20, -9.98):
        p.append(box((0.09, 0.09, 1.25), (-end_x, y, 4.78), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for y0, y1 in [(-12.5, -11.7), (-10.3, -9.95)]:
        ymid = (y0 + y1) * 0.5
        ylen = y1 - y0
        p.append(box((0.18, ylen, 0.92), (end_x, ymid, 4.78), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
        p.append(box((0.07, ylen + 0.04, 0.07), (end_x, ymid, 5.33), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for y in (-12.42, -11.72, -10.28, -9.98):
        p.append(box((0.09, 0.09, 1.25), (end_x, y, 4.78), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for x in (-12.0, -6.0, 0.0, 6.0, 12.0):
        p.append(box((0.42, 0.42, 4.15), (x, -12.15, 2.1), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
        p.append(box((0.62, 0.62, 0.22), (x, -12.15, 0.11), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
        p.append(box((0.58, 0.58, 0.26), (x, -12.15, 4.02), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    # Placa de formigó del passadís de la planta baixa (vorera)
    p.append(box((25.0, 2.5, 0.10), (0, -11.25, 0.05), mat_name="MAT_ConcreteLight" if "MAT_ConcreteLight" in L.MATERIALS else "MAT_ConcreteRaw", bevel=0.01, segs=1))
    # Finestres a les dues plantes. A la planta baixa l'unica porta es el
    # portal de recepció (mes avall); les antigues portes d'habitacio s'han
    # eliminat. A la planta alta es conserva una sola porta (x = 9.0, extrem
    # sud del balco), que enllaça amb l'escala exterior i l'interior de la
    # segona planta. Així l'exterior coincideix amb l'interior: a baix una
    # entrada i a dalt una porta de balcó, i la resta són finestres.
    fy = -9.84
    upper_door_x = 9.0
    for floor in range(2):
        z0 = 1.5 + float(floor) * 3.95
        if floor == 1:
            _door_slab(p, upper_door_x, fy - 0.06, z0, 1.1, 2.3, "MAT_PaintOchre")
            p.append(box((0.42, 0.10, 0.12), (upper_door_x - 0.7, fy - 0.18,
                        z0 + 1.15), mat_name="MAT_LampWarm", bevel=0.015, segs=1))
        for x in (-7.5, -4.5, -1.5, 4.5, 7.5, 10.4):
            _win(p, x, fy, z0 + 0.45, 1.35, 1.35, 0.0, "MAT_Steel")
    # Portal d'entrada cobert (x = +2.0, que correspon al world z = center + 2)
    p.append(box((2.5, 0.40, 3.05), (2.0, fy - 0.10, 1.62), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    p.append(box((4.4, 2.9, 0.30), (2.0, -11.1, 3.72), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    for sx in (0.3, 3.7):
        p.append(box((0.26, 0.26, 3.55), (sx, -12.25, 1.78), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((2.0, 0.10, 0.45), (2.0, -12.62, 3.5), mat_name="MAT_PaintRedFaded", bevel=0.015, segs=1))
    # Brise-soleil i pilastres verticals de formigó a la façana
    for x in (-11.2, -4.6, 4.6, 11.2):
        p.append(box((0.40, 0.95, 7.9), (x, -10.10, 4.0), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    # Finestres laterals (est i nord)
    for sx in (-11.82, 11.82):
        for floor in range(2):
            for y in (-5.5, 0.0, 5.5):
                p.append(box((0.14, 1.25, 1.25), (sx, y, 1.95 + float(floor) * 3.95), mat_name="MAT_GlassWindow", bevel=0.008, segs=1))
                p.append(box((0.24, 1.55, 0.14), (sx, y, 1.22 + float(floor) * 3.95), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    for x in (-7.0, 0.0, 7.0):
        for floor in range(2):
            p.append(box((1.35, 0.14, 1.25), (x, 9.82, 1.95 + float(floor) * 3.95), mat_name="MAT_GlassWindow", bevel=0.008, segs=1))
            p.append(box((1.65, 0.24, 0.14), (x, 9.85, 1.22 + float(floor) * 3.95), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    # Coberta: caseta d'escales, climatitzadors, dipòsit i antena
    p.append(box((4.4, 3.6, 2.1), (-7.0, 2.2, 9.15), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
    p.append(box((4.9, 4.1, 0.24), (-7.0, 2.2, 10.3), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    p.append(box((1.9, 1.4, 0.9), (5.5, 3.0, 8.55), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    p.append(box((1.9, 1.4, 0.9), (8.2, -1.8, 8.55), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    for lx in (-0.95, 0.95):
        for lz in (-0.95, 0.95):
            p.append(box((0.14, 0.14, 1.9), (4.0 + lx, 5.2 + lz, 8.95), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(cylinder(1.45, 2.3, (4.0, 5.2, 10.9), mat_name="MAT_ConcreteDark", segments=24, bevel=0.03))
    p.append(cylinder(1.55, 0.14, (4.0, 5.2, 12.08), mat_name="MAT_Steel", segments=24))
    p.append(cylinder(0.05, 4.4, (9.8, -5.0, 10.5), mat_name="MAT_Steel", segments=10))
    for z in (9.8, 11.0, 12.2):
        p.append(box((1.3, 0.05, 0.05), (9.8, -5.0, z), mat_name="MAT_Steel", bevel=0.01, segs=1))
    # Taques d'humitat i baixants
    for spec in [((2.6, 0.07, 2.2), (-6.2, fy - 0.12, 1.5)), ((2.2, 0.07, 1.6), (7.8, fy - 0.12, 5.9)),
                 ((1.8, 0.07, 2.4), (10.0, fy - 0.12, 1.7))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_ConcreteDark", bevel=0.005, segs=1))
    for x in (-11.8, 11.8):
        p.append(box((0.14, 0.14, 7.6), (x, fy - 0.10, 4.0), mat_name="MAT_Rust", bevel=0.01, segs=1))
    return finish_asset(p, "RB_MotelBlock")


def rb_empty_pool():
    p = []
    # Brocal i paret interior de la piscina buida (12 x 8 m)
    p.append(box((12.6, 0.62, 0.46), (0, 3.95, 0.23), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(box((12.6, 0.62, 0.46), (0, -3.95, 0.23), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(box((0.62, 8.5, 0.46), (5.95, 0, 0.23), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    p.append(box((0.62, 8.5, 0.46), (-5.95, 0, 0.23), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    for y in (3.42, -3.42):
        p.append(box((11.3, 0.22, 0.24), (0, y, 0.28), mat_name="MAT_PoolTile", bevel=0.012, segs=1))
    for x in (5.42, -5.42):
        p.append(box((0.22, 7.1, 0.24), (x, 0, 0.28), mat_name="MAT_PoolTile", bevel=0.012, segs=1))
    p.append(box((10.8, 6.9, 0.08), (0, 0, 0.05), mat_name="MAT_PaintTeal", bevel=0.01, segs=1))
    # Escocell, esquerdes i fullaraca al fons
    p.append(box((0.7, 0.7, 0.02), (0, 0, 0.10), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    for spec in [((1.8, 0.04, 0.35), (-2.4, 1.6, 0.095), 0.4), ((1.3, 0.04, 0.28), (1.8, -1.2, 0.095), -0.7),
                 ((0.9, 0.35, 0.10), (3.8, 2.4, 0.14), 0.3), ((1.4, 0.6, 0.12), (-4.0, -2.6, 0.15), -0.2)]:
        p.append(box(spec[0], spec[1], rot=(0, spec[2], 0), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    # Escala de gat d'acer
    for y in (-0.20, 0.20):
        p.append(bar3((5.55, y, 0.55), (5.20, y, -0.02), 0.055, 0.055, "MAT_Chrome", 0.01, "Escala"))
        p.append(bar3((5.55, y, 0.55), (5.30, y, 0.88), 0.055, 0.055, "MAT_Chrome", 0.01, "Escala"))
    for z in (0.12, 0.36, 0.60):
        p.append(box((0.06, 0.48, 0.05), (5.56 - z * 0.4, 0, z), mat_name="MAT_Chrome", bevel=0.01, segs=1))
    # Trampolí de formigó
    p.append(box((0.9, 2.4, 0.14), (3.2, 4.6, 0.58), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((0.5, 0.5, 0.55), (3.2, 5.2, 0.3), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((1.6, 0.5, 0.42), (3.2, 5.9, 0.21), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    return finish_asset(p, "RB_EmptyPool")


# ===========================================================================
#  8B. RÈTOL GOOGIE DEL MOTEL (RB_MotelSign)
# ===========================================================================
def _motel_sign_letter(parts, ch, cx, cz, height, stroke, depth, face_y, mirror):
    """Lletra de neó/lletra de canal en relleu al pla XZ (extruïda a Y)."""
    hw_map = {"M": 0.64, "O": 0.53, "T": 0.60, "E": 0.49, "L": 0.49}
    hw = hw_map[ch]
    top = cz + height * 0.5
    bot = cz - height * 0.5
    base_x = -cx if mirror else cx
    sx_sign = -1.0 if mirror else 1.0

    def X(x):
        return base_x + sx_sign * x

    def seg(x0, z0, x1, z1):
        parts.append(bar3((X(x0), face_y, z0), (X(x1), face_y, z1),
                          stroke, depth, "MAT_MotelSignCream", 0.032,
                          "Lletra%s" % ch))

    if ch == "M":
        sx = hw - stroke * 0.5
        seg(-sx, bot, -sx, top)
        seg(sx, bot, sx, top)
        vz = cz - height * 0.16
        seg(-sx, top - stroke * 0.5, 0.0, vz)
        seg(0.0, vz, sx, top - stroke * 0.5)
    elif ch == "O":
        sx = hw - stroke * 0.5
        seg(-sx, bot, -sx, top)
        seg(sx, bot, sx, top)
        seg(-hw, bot + stroke * 0.5, hw, bot + stroke * 0.5)
        seg(-hw, top - stroke * 0.5, hw, top - stroke * 0.5)
    elif ch == "T":
        seg(-hw, top - stroke * 0.5, hw, top - stroke * 0.5)
        seg(0.0, bot, 0.0, top - stroke * 0.5)
    elif ch == "E":
        stem_x = -hw + stroke * 0.5
        seg(stem_x, bot, stem_x, top)
        seg(stem_x, top - stroke * 0.5, hw, top - stroke * 0.5)
        seg(stem_x, cz, hw * 0.78, cz)
        seg(stem_x, bot + stroke * 0.5, hw, bot + stroke * 0.5)
    elif ch == "L":
        stem_x = -hw + stroke * 0.5
        seg(stem_x, bot, stem_x, top)
        seg(stem_x, bot + stroke * 0.5, hw, bot + stroke * 0.5)


def _ribbon_xz(parts, pts, width, depth, mat_name, name):
    """Cinta metàl·lica plana d'amplada `width` seguint una polilínia (x, z)."""
    n = len(pts)
    left = []
    right = []
    half = width * 0.5
    for i, (x, z) in enumerate(pts):
        if i == 0:
            tx, tz = pts[1][0] - x, pts[1][1] - z
        elif i == n - 1:
            tx, tz = x - pts[i - 1][0], z - pts[i - 1][1]
        else:
            tx = pts[i + 1][0] - pts[i - 1][0]
            tz = pts[i + 1][1] - pts[i - 1][1]
        ln = (tx * tx + tz * tz) ** 0.5 or 1.0
        tx /= ln
        tz /= ln
        nx, nz = -tz, tx
        left.append((x + nx * half, z + nz * half))
        right.append((x - nx * half, z - nz * half))
    for i in range(n - 1):
        quad = [left[i], right[i], right[i + 1], left[i + 1]]
        parts.append(prism_xz(quad, depth, y=0.0, mat_name=mat_name,
                              bevel=0.0, name="%s%d" % (name, i)))


def rb_motel_sign():
    """Rètol Googie del Motel: marquesina marró amb lletres crema MOTEL a les
    dues cares, fletxa groga corbada per dalt i fletxa inferior, bombetes i
    neó vermellenc, sobre una torre d'acer de quatre potes amb creus."""
    p = []
    # Base de coberta amb àncores.
    p.append(box((5.0, 1.55, 0.18), (0, 0, 0.09),
                 mat_name="MAT_Iron", bevel=0.035, segs=1))
    for sx in (-2.1, 2.1):
        for sy in (-0.58, 0.58):
            p.append(box((0.44, 0.44, 0.30), (sx, sy, 0.16),
                         mat_name="MAT_Rust", bevel=0.03, segs=1))
            p.append(cylinder(0.060, 0.09, (sx, sy, 0.35),
                              mat_name="MAT_Steel", segments=8))
    # Torre d'acer de quatre potes inclinades cap enfora.
    bottom_z, top_z = 0.28, 3.05
    base_pts = {"fl": (-1.75, -0.50), "fr": (1.75, -0.50),
                "bl": (-1.75, 0.50), "br": (1.75, 0.50)}
    top_pts = {"fl": (-2.85, -0.34), "fr": (2.85, -0.34),
               "bl": (-2.85, 0.34), "br": (2.85, 0.34)}

    def leg_pt(key, t):
        bx, by = base_pts[key]
        tx, ty = top_pts[key]
        return (bx + (tx - bx) * t, by + (ty - by) * t,
                bottom_z + (top_z - bottom_z) * t)

    for key in base_pts:
        bx, by = base_pts[key]
        tx, ty = top_pts[key]
        p.append(bar3((bx, by, bottom_z), (tx, ty, top_z),
                      0.18, 0.18, "MAT_Iron", 0.025, "PotaRètol"))
    for t in (0.38, 0.92):
        for pair in (("fl", "fr"), ("bl", "br"), ("fl", "bl"), ("fr", "br")):
            p.append(bar3(leg_pt(pair[0], t), leg_pt(pair[1], t),
                          0.075, 0.075, "MAT_Steel", 0.015, "Tirant"))
    for t0, t1 in ((0.05, 0.38), (0.38, 0.92)):
        for pair in (("fl", "fr"), ("bl", "br"), ("fl", "bl"), ("fr", "br")):
            p.append(bar3(leg_pt(pair[0], t0), leg_pt(pair[1], t1),
                          0.06, 0.06, "MAT_Steel", 0.012, "Creu"))
            p.append(bar3(leg_pt(pair[1], t0), leg_pt(pair[0], t1),
                          0.06, 0.06, "MAT_Rust", 0.012, "Creu"))
    # Plataforma superior i recolzaments de la marquesina.
    p.append(box((7.4, 0.92, 0.16), (0, 0, 2.72),
                 mat_name="MAT_Iron", bevel=0.03, segs=1))
    for x in (-3.2, -1.6, 0.0, 1.6, 3.2):
        p.append(box((0.12, 0.98, 0.10), (x, 0, 2.84),
                     mat_name="MAT_Steel", bevel=0.015, segs=1))
    for x in (-2.85, 0.0, 2.85):
        p.append(box((0.16, 0.16, 0.28), (x, 0, 2.98),
                     mat_name="MAT_Rust", bevel=0.02, segs=1))
    # Marquesina marró amb marc de rovell.
    panel_z, panel_h, panel_w, panel_d = 4.15, 2.5, 8.8, 0.62
    p.append(box((panel_w, panel_d, panel_h), (0, 0, panel_z),
                 mat_name="MAT_MotelSignMaroon", bevel=0.06, segs=2))
    for z in (panel_z - panel_h * 0.5 + 0.06, panel_z + panel_h * 0.5 - 0.06):
        p.append(box((panel_w + 0.12, panel_d + 0.07, 0.12), (0, 0, z),
                     mat_name="MAT_Rust", bevel=0.022, segs=1))
    for sx in (-panel_w * 0.5 + 0.06, panel_w * 0.5 - 0.06):
        p.append(box((0.12, panel_d + 0.07, panel_h + 0.12), (sx, 0, panel_z),
                     mat_name="MAT_Rust", bevel=0.022, segs=1))
    for x in (-2.9, -1.0, 1.0, 2.9):
        p.append(box((0.11, 0.10, panel_h - 0.36),
                     (x, panel_d * 0.5 + 0.04, panel_z),
                     mat_name="MAT_Steel", bevel=0.015, segs=1))
    # Fletxa groga superior en boomerang i punta.
    upper_pts = [(-4.15, 4.55), (-4.65, 5.65), (-3.85, 6.85), (-2.15, 7.42),
                 (0.05, 7.35), (2.0, 6.75), (3.55, 5.85), (4.55, 4.75)]
    _ribbon_xz(p, upper_pts, 0.92, 0.55, "MAT_MotelSignYellow", "FletxaSuperior")
    p.append(prism_xz([(4.98, 5.14), (5.19, 4.05), (4.12, 4.36)], 0.56, y=0.0,
                      mat_name="MAT_MotelSignYellow", bevel=0.025,
                      name="PuntaSuperior"))
    # Fletxa groga inferior apuntant avall a l'esquerra.
    lower_pts = [(3.20, 3.60), (2.55, 2.72), (1.15, 2.12),
                 (-0.45, 1.50), (-1.95, 0.72)]
    _ribbon_xz(p, lower_pts, 0.58, 0.50, "MAT_MotelSignYellow", "FletxaInferior")
    p.append(prism_xz([(-1.73, 0.29), (-2.70, 0.33), (-2.17, 1.15)], 0.51, y=0.0,
                      mat_name="MAT_MotelSignYellow", bevel=0.025,
                      name="PuntaInferior"))
    # Tirants prims de la fletxa superior a la marquesina.
    for x, z in ((-2.45, 7.05), (0.0, 6.86), (2.45, 6.38)):
        p.append(bar3((x, 0.0, panel_z + panel_h * 0.5 - 0.05),
                      (x, 0.0, z), 0.07, 0.07, "MAT_Steel", 0.012,
                      "TirantFletxa"))
    # Lletres MOTEL a les dues cares.
    specs = [("M", 1.28), ("O", 1.06), ("T", 1.20), ("E", 0.98), ("L", 0.98)]
    gap = 0.25
    total_w = sum(w for _, w in specs) + gap * (len(specs) - 1)
    for side in (-1.0, 1.0):
        face_y = side * (panel_d * 0.5 + 0.055)
        cursor = -total_w * 0.5
        for ch, w in specs:
            cx = cursor + w * 0.5
            _motel_sign_letter(p, ch, cx, panel_z, 1.72, 0.30, 0.11,
                               face_y, side > 0.0)
            cursor += w + gap
    # Neó vermell al marc i bombetes càlides a tot el perímetre de les dues cares.
    for side in (-1.0, 1.0):
        ny = side * (panel_d * 0.5 + 0.025)
        for z in (panel_z - panel_h * 0.5 + 0.23, panel_z + panel_h * 0.5 - 0.23):
            p.append(box((8.05, 0.035, 0.045), (0, ny, z),
                         mat_name="MAT_NeonRed", bevel=0.01, segs=1))
        for x in (-4.15, 4.15):
            p.append(box((0.045, 0.035, 2.05), (x, ny, panel_z),
                         mat_name="MAT_NeonRed", bevel=0.01, segs=1))
        by = side * (panel_d * 0.5 + 0.035)
        bulb_i = 0
        for i in range(11):
            x = -3.85 + float(i) * 0.77
            for z in (panel_z - panel_h * 0.5 + 0.17,
                      panel_z + panel_h * 0.5 - 0.17):
                dead = (bulb_i % 7 == 3)
                p.append(sphere(0.072, (x, by, z),
                                mat_name="MAT_Charcoal" if dead else "MAT_LampWarm",
                                segments=8, rings=4, name="BombetaRètol"))
                bulb_i += 1
        for x in (-4.28, 4.28):
            for z in (panel_z - 0.48, panel_z + 0.48):
                p.append(sphere(0.065, (x, by, z), mat_name="MAT_LampWarm",
                                segments=8, rings=4, name="BombetaRètol"))
    return finish_asset(p, "RB_MotelSign")


# ===========================================================================
#  9. PLAÇA: font seca brutalista i rètol de benvinguda
# ===========================================================================
def rb_plaza_fountain():
    p = []
    p.append(cylinder(4.20, 0.58, (0, 0, 0.29), mat_name="MAT_ConcreteRaw", segments=40, bevel=0.03))
    p.append(cylinder(3.62, 0.10, (0, 0, 0.62), mat_name="MAT_Charcoal", segments=36))
    p.append(cylinder(3.85, 0.12, (0, 0, 0.56), mat_name="MAT_ConcreteDark", segments=36))
    p.append(cylinder(0.62, 2.05, (0, 0, 1.62), mat_name="MAT_ConcreteDark", segments=24, bevel=0.03))
    p.append(cylinder(0.88, 0.16, (0, 0, 0.78), mat_name="MAT_ConcreteRaw", segments=24, bevel=0.02))
    p.append(cylinder(1.30, 0.20, (0, 0, 2.74), mat_name="MAT_ConcreteRaw", segments=32, bevel=0.03))
    p.append(cylinder(1.05, 0.07, (0, 0, 2.86), mat_name="MAT_Charcoal", segments=28))
    # Monòlit central i canonades seques
    p.append(box((0.50, 0.50, 1.65), (0, 0, 3.55), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((0.70, 0.70, 0.14), (0, 0, 4.42), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    for i in range(4):
        a = tau * float(i) / 4.0 + pi * 0.25
        dx, dy = cos(a), sin(a)
        p.append(bar3((dx * 0.25, dy * 0.25, 3.0), (dx * 2.6, dy * 2.6, 2.86), 0.11, 0.11, "MAT_Rust", 0.02, "Canonada"))
        p.append(cylinder(0.15, 0.10, (dx * 2.62, dy * 2.62, 2.84), mat_name="MAT_Rust", segments=16))
    # Bancs de formigó adossats al brocal
    for i in range(4):
        a = tau * float(i) / 4.0
        p.append(box((1.5, 0.5, 0.42), (cos(a) * 4.35, sin(a) * 4.35, 0.21), rot=(0, 0, a + pi * 0.5),
                     mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    # Mates seques i brutícia
    p.append(box((0.75, 0.75, 0.45), (0.4, -0.3, 3.05), rot=(0.2, 0.4, 0.1), mat_name="MAT_HospitalGreen", bevel=0.03, segs=1))
    p.append(box((1.4, 1.2, 0.06), (-2.0, 1.4, 0.68), rot=(0, 0.6, 0), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    return finish_asset(p, "RB_PlazaFountain")


def rb_welcome_sign():
    p = []
    # Dos pals de formigó dins de l'amplada del tauler (x = ±4.2)
    for x in (-4.2, 4.2):
        p.append(box((0.46, 0.48, 4.7), (x, 0, 2.35), mat_name="MAT_BoardConcrete", bevel=0.03, segs=1))
        p.append(box((0.72, 0.74, 0.26), (x, 0, 0.13), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
        p.append(box((0.56, 0.58, 0.18), (x, 0, 4.36), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
        p.append(bar3((x, 0.05, 4.25), (x * 0.72, 0.05, 3.05), 0.12, 0.12, "MAT_Steel", 0.015, "Tirant"))
    # Tauler de formigó amb marc metàl·lic
    p.append(box((10.0, 0.20, 1.6), (0, 0, 3.7), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((10.1, 0.06, 0.12), (0, 0.11, 4.46), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((10.1, 0.06, 0.12), (0, 0.11, 2.94), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((9.5, 0.04, 1.18), (0, 0.11, 3.7), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    p.append(box((8.8, 0.05, 0.9), (0, 0.13, 3.7), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    for x in (-4.7, 4.7):
        p.append(box((0.16, 0.18, 1.7), (x, 0, 3.7), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((10.0, 0.24, 0.18), (0, 0, 4.58), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((1.8, 0.7, 0.45), (-2.9, 0.15, 0.22), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    p.append(box((1.4, 0.7, 0.35), (3.1, 0.15, 0.17), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    return finish_asset(p, "RB_WelcomeSign")


# ===========================================================================
# 10. MOBILIARI URBÀ, VEHICLES I RUNES
# ===========================================================================
def rb_street_lamp():
    p = []
    p.append(box((0.58, 0.58, 0.42), (0, 0, 0.21), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    p.append(box((0.24, 0.24, 5.3), (0, 0, 3.0), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
    for z in (1.2, 4.0):
        p.append(box((0.32, 0.32, 0.14), (0, 0, z), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((1.45, 0.16, 0.16), (0.62, 0, 5.58), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(bar3((0.2, 0, 4.8), (0.9, 0, 5.5), 0.10, 0.10, "MAT_Steel", 0.015, "Tirant"))
    p.append(box((0.68, 0.40, 0.18), (1.18, 0, 5.46), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    p.append(box((0.52, 0.30, 0.06), (1.18, 0, 5.35), mat_name="MAT_LampWarm", bevel=0.015, segs=1))
    p.append(box((0.05, 0.05, 2.8), (0.16, 0, 3.1), mat_name="MAT_Rust", bevel=0.008, segs=1))
    return finish_asset(p, "RB_StreetLamp")


def rb_power_pole():
    p = []
    p.append(lathe([(0.20, 0.0), (0.20, 0.5), (0.16, 1.2), (0.12, 8.0), (0.10, 8.2)],
                   mat_name="MAT_ConcreteRaw", segments=16))
    p.append(box((2.7, 0.15, 0.15), (0, 0, 7.2), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((2.1, 0.13, 0.13), (0, 0, 6.5), mat_name="MAT_Steel", bevel=0.015, segs=1))
    for x in (-1.05, -0.35, 0.35, 1.05):
        p.append(cylinder(0.065, 0.24, (x, 0, 7.38), mat_name="MAT_HospitalWhite", segments=12))
        p.append(cylinder(0.085, 0.05, (x, 0, 7.30), mat_name="MAT_HospitalWhite", segments=12))
    p.append(box((0.62, 0.50, 0.88), (0.38, 0.05, 5.8), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    for z in (5.45, 5.75, 6.05):
        p.append(box((0.70, 0.54, 0.05), (0.38, 0.05, z), mat_name="MAT_PaintedMetal", bevel=0.01, segs=1))
    p.append(box((0.6, 0.08, 0.08), (0, 0, 7.28), mat_name="MAT_Steel", bevel=0.01, segs=1))
    p.append(box((0.30, 0.30, 0.10), (-0.5, 0, 6.9), mat_name="MAT_ConcreteDark", bevel=0.015, segs=1))
    return finish_asset(p, "RB_PowerPole")


def rb_bench():
    p = []
    for sx in (-0.82, 0.82):
        p.append(box((0.16, 0.62, 0.48), (sx, 0, 0.24), mat_name="MAT_ConcreteRaw", bevel=0.025, segs=1))
        p.append(box((0.12, 0.16, 0.55), (sx, -0.27, 0.72), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    for y in (-0.19, 0.0, 0.19):
        p.append(box((1.92, 0.15, 0.06), (0, y, 0.51), mat_name="MAT_WoodWarm", bevel=0.015, segs=1))
    for z in (0.75, 0.94):
        p.append(box((1.92, 0.06, 0.16), (0, -0.30, z), mat_name="MAT_WoodWarm", bevel=0.015, segs=1))
    p.append(box((0.08, 0.08, 0.48), (0, -0.06, 0.28), mat_name="MAT_ConcreteDark", bevel=0.012, segs=1))
    return finish_asset(p, "RB_Bench")


def rb_bus_stop():
    p = []
    # Refugi racionalista: mur de formigó, vidre i volada d'acer
    p.append(box((3.9, 0.20, 1.95), (0, 0.78, 1.32), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((3.1, 0.05, 1.15), (0, 0.65, 1.52), mat_name="MAT_GlassWindow", bevel=0.008, segs=1))
    for x in (-1.9, 1.9):
        p.append(box((0.18, 0.18, 2.8), (x, 0.78, 1.4), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((4.5, 2.0, 0.18), (0, 0.12, 2.78), mat_name="MAT_ConcreteDark", bevel=0.025, segs=1))
    p.append(box((4.2, 1.7, 0.05), (0, 0.12, 2.66), mat_name="MAT_ConcreteRaw", bevel=0.01, segs=1))
    # Banc interior
    for x in (-1.3, 1.3):
        p.append(box((0.14, 0.44, 0.46), (x, 0.32, 0.23), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    p.append(box((3.3, 0.46, 0.08), (0, 0.30, 0.50), mat_name="MAT_WoodWarm", bevel=0.018, segs=1))
    p.append(box((3.3, 0.07, 0.42), (0, 0.58, 0.78), rot=(radians(-8), 0, 0), mat_name="MAT_WoodWarm", bevel=0.018, segs=1))
    # Panell lateral de parada
    p.append(box((0.12, 1.3, 1.9), (2.05, 0.1, 1.3), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((0.05, 1.05, 1.35), (2.12, 0.1, 1.42), mat_name="MAT_PaintOchre", bevel=0.01, segs=1))
    p.append(box((0.06, 0.8, 0.22), (2.15, 0.1, 1.95), mat_name="MAT_SignWhite", bevel=0.01, segs=1))
    return finish_asset(p, "RB_BusStop")


def rb_dumpster():
    p = []
    p.append(box((2.0, 1.25, 1.02), (0, 0, 0.68), mat_name="MAT_HospitalGreen", bevel=0.03, segs=1))
    p.append(box((2.1, 1.35, 0.14), (0, 0, 1.26), rot=(radians(-3), 0, 0), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    p.append(box((1.95, 0.10, 0.92), (0, -0.64, 0.68), mat_name="MAT_PaintedMetal", bevel=0.02, segs=1))
    for x in _grid_x(-0.75, 0.75, 0.5):
        p.append(box((0.08, 0.06, 0.86), (x, -0.70, 0.68), mat_name="MAT_Steel", bevel=0.012, segs=1))
        p.append(box((0.08, 0.06, 0.86), (x, 0.70, 0.68), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for sx in (-0.8, 0.8):
        p.append(box((0.30, 0.22, 0.18), (sx, -0.25, 0.13), mat_name="MAT_Steel", bevel=0.02, segs=1))
        for sy in (-0.45, 0.45):
            p.append(cylinder(0.14, 0.12, (sx, sy, 0.14), (pi * 0.5, 0, 0), "MAT_Iron", segments=16, bevel=0.015))
        p.append(box((0.10, 0.08, 1.65), (sx * 1.12, 0, 0.85), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((0.9, 0.06, 0.20), (0, -0.72, 1.0), mat_name="MAT_SignWhite", bevel=0.01, segs=1))
    p.append(box((1.4, 0.05, 0.35), (0.2, -0.715, 0.45), mat_name="MAT_Rust", bevel=0.008, segs=1))
    return finish_asset(p, "RB_Dumpster")


def _car(name, wrecked=False):
    p = []
    body = "MAT_CarRust" if wrecked else "MAT_CarBlue"
    trim = "MAT_Rust" if wrecked else "MAT_Chrome"
    glass = "MAT_Charcoal" if wrecked else "MAT_GlassWindow"
    tire = "MAT_Iron"
    hub = "MAT_Rust" if wrecked else "MAT_Steel"
    # Rodes (eix al llarg de X). Cada roda queda dins el seu pas de roda:
    # la carrosseria lateral s'obre al voltant de la roda amb un marge net i
    # un arc de passada de roda, de manera que pneumàtic i carrosseria no es
    # toquen ni comparteixen cares.
    wheel_r = 0.34
    wheel_w = 0.22
    wheel_x = 0.79
    wheel_z = 0.34
    axle_y = 1.32
    well_gap = 0.04
    body_bottom = 0.40
    body_top = 0.88
    body_half_w = 0.90
    panel_inner_x = 0.64
    well_top = wheel_z + wheel_r + well_gap
    well_inner_y = axle_y - wheel_r - well_gap
    well_outer_y = axle_y + wheel_r + well_gap
    for sx in (-wheel_x, wheel_x):
        for sy in (-axle_y, axle_y):
            p.append(cylinder(wheel_r, wheel_w, (sx, sy, wheel_z), (0, pi * 0.5, 0), tire, segments=20, bevel=0.03))
            p.append(cylinder(0.18, 0.24, (sx, sy, wheel_z), (0, pi * 0.5, 0), hub, segments=16, bevel=0.015))
    # Bau interior fosc entre les rodes: fa de fons del pas de roda i no toca
    # els pneumàtics (queden 3 cm de joc entre el bau i la cara interior).
    p.append(box((1.30, 3.96, 0.47), (0, 0, 0.635), mat_name="MAT_Charcoal", bevel=0.03, segs=1))
    # Carrosseria inferior: panells laterals amb els dos passos de roda buits
    # i una faixa contínua de muscle per sobre, una mica més eixida que el
    # panell perquè la línia de cintura quedi marcada.
    panel_cx = (panel_inner_x + body_half_w) * 0.5
    panel_w = body_half_w - panel_inner_x
    band_outer_x = body_half_w + 0.01
    band_w = band_outer_x - panel_inner_x
    band_bottom = well_top - 0.015
    lower_h = well_top - body_bottom
    lower_cz = (well_top + body_bottom) * 0.5
    for side in (-1.0, 1.0):
        p.append(box((band_w, 3.96, body_top - band_bottom),
                     (side * (panel_inner_x + band_outer_x) * 0.5, 0, (body_top + band_bottom) * 0.5),
                     mat_name=body, bevel=0.03, segs=2))
        p.append(box((panel_w, 2.0 * well_inner_y, lower_h),
                     (side * panel_cx, 0, lower_cz), mat_name=body, bevel=0.03, segs=2))
        front_len = 1.98 - well_outer_y
        p.append(box((panel_w, front_len, lower_h),
                     (side * panel_cx, (1.98 + well_outer_y) * 0.5, lower_cz),
                     mat_name=body, bevel=0.03, segs=2))
        p.append(box((panel_w, front_len, lower_h),
                     (side * panel_cx, -(1.98 + well_outer_y) * 0.5, lower_cz),
                     mat_name=body, bevel=0.03, segs=2))
        # Arc de passada de roda pintat al cos, en segments que envolten la
        # part superior del pneumàtic amb 2 cm de separació.
        arch_r = 0.385
        arch_t = 0.05
        arch_x = side * 0.895
        arc_segs = 8
        arc_a0 = asin((body_bottom - wheel_z) / arch_r)
        arc_a1 = pi - arc_a0
        arc_step = (arc_a1 - arc_a0) / float(arc_segs)
        chord = 2.0 * arch_r * sin(arc_step * 0.5) + 0.008
        for wy in (-axle_y, axle_y):
            for k in range(arc_segs):
                am = arc_a0 + arc_step * (float(k) + 0.5)
                p.append(box((0.045, chord, arch_t),
                             (arch_x, wy + arch_r * cos(am), wheel_z + arch_r * sin(am)),
                             rot=(am + pi * 0.5, 0, 0),
                             mat_name=body, bevel=0.012, segs=1))
    # Carrosseria inferior, capó i maleter (darrere a -Y)
    p.append(box((1.68, 1.18, 0.13), (0, 1.28, 0.92), mat_name=body, bevel=0.04, segs=2))
    p.append(box((1.68, 0.92, 0.15), (0, -1.50, 0.95), mat_name=body, bevel=0.04, segs=2))
    # Cabina i vidres
    p.append(box((1.58, 1.85, 0.12), (0, -0.14, 1.47), mat_name=body, bevel=0.035, segs=2))
    for sx in (-0.77, 0.77):
        p.append(box((0.05, 1.45, 0.44), (sx, -0.16, 1.19), mat_name=glass, bevel=0.015, segs=1))
        p.append(box((0.07, 0.09, 0.50), (sx, -0.14, 1.20), mat_name=body, bevel=0.015, segs=1))
    p.append(box((1.48, 0.06, 0.62), (0, 0.74, 1.17), rot=(radians(-36), 0, 0), mat_name=glass, bevel=0.015, segs=1))
    p.append(box((1.48, 0.06, 0.56), (0, -1.00, 1.19), rot=(radians(30), 0, 0), mat_name=glass, bevel=0.015, segs=1))
    # Paragolpes, graella, fars i llums del darrere
    p.append(box((1.84, 0.18, 0.17), (0, 2.02, 0.52), mat_name=trim, bevel=0.03, segs=1))
    p.append(box((1.84, 0.18, 0.17), (0, -2.02, 0.52), mat_name=trim, bevel=0.03, segs=1))
    p.append(box((0.86, 0.08, 0.26), (0, 1.99, 0.78), mat_name="MAT_Charcoal", bevel=0.015, segs=1))
    for sx in (-0.66, 0.66):
        p.append(box((0.26, 0.07, 0.16), (sx, 1.99, 0.80), mat_name="MAT_LampWarm" if not wrecked else "MAT_Charcoal", bevel=0.02, segs=1))
        p.append(box((0.28, 0.07, 0.15), (sx, -1.99, 0.80), mat_name="MAT_RedLight" if not wrecked else "MAT_Rust", bevel=0.02, segs=1))
        p.append(box((0.16, 0.10, 0.09), (sx * 1.14, 0.62, 1.08), mat_name=body, bevel=0.02, segs=1))
        p.append(box((0.05, 0.18, 0.05), (sx * 0.925, 0.05, 0.95), mat_name=trim, bevel=0.012, segs=1))
    p.append(box((0.52, 0.04, 0.13), (0, -2.07, 0.73), mat_name="MAT_SignWhite" if not wrecked else "MAT_Rust", bevel=0.008, segs=1))
    p.append(box((0.52, 0.04, 0.13), (0, 2.06, 0.60), mat_name="MAT_SignWhite" if not wrecked else "MAT_Rust", bevel=0.008, segs=1))
    p.append(cylinder(0.045, 0.30, (0.55, -2.13, 0.26), (pi * 0.5, 0, 0), "MAT_Rust", segments=12))
    if wrecked:
        # Cops, capó mig obert i rovell
        p.append(box((1.45, 0.9, 0.10), (0.05, 1.30, 1.06), rot=(radians(24), 0, radians(4)), mat_name=body, bevel=0.03, segs=1))
        p.append(box((0.85, 0.5, 0.22), (-0.35, -0.4, 1.12), rot=(radians(8), 0, radians(-9)), mat_name=body, bevel=0.04, segs=1))
        p.append(box((1.30, 0.9, 0.05), (0.2, 0.2, 1.56), rot=(radians(4), 0, radians(5)), mat_name="MAT_CarRust", bevel=0.02, segs=1))
    else:
        p.append(bar3((0.92, 0.62, 0.92), (0.98, 0.55, 1.03), 0.04, 0.04, trim, 0.01, "Retrovisor"))
        p.append(bar3((-0.92, 0.62, 0.92), (-0.98, 0.55, 1.03), 0.04, 0.04, trim, 0.01, "Retrovisor"))
        for sx in (-0.70, 0.70):
            p.append(box((0.20, 0.30, 0.012), (sx, 1.28, 1.0), mat_name="MAT_Charcoal", bevel=0.004, segs=1))
    return finish_asset(p, name)


def rb_car_sedan():
    return _car("RB_CarSedan", False)


def rb_car_wreck():
    return _car("RB_CarWreck", True)


def rb_dead_tree():
    p = []
    p.append(lathe([(0.26, 0.0), (0.24, 0.35), (0.20, 1.6), (0.13, 3.3), (0.07, 4.2), (0.0, 4.25)],
                   mat_name="MAT_Wood", segments=14))
    for i in range(4):
        a = tau * float(i) / 4.0 + 0.3
        p.append(bar3((cos(a) * 0.18, sin(a) * 0.18, 0.28), (cos(a) * 0.72, sin(a) * 0.72, 0.04),
                      0.13, 0.13, "MAT_Wood", 0.025, "Arrel"))
    limbs = [
        ((0.05, 0.0, 2.65), (1.25, 0.25, 3.95), 0.13, 0.09),
        ((1.25, 0.25, 3.95), (1.95, 0.35, 4.55), 0.08, 0.05),
        ((1.0, 0.22, 3.55), (1.55, -0.35, 4.15), 0.07, 0.04),
        ((-0.08, 0.02, 2.95), (-1.15, -0.35, 4.05), 0.12, 0.08),
        ((-1.15, -0.35, 4.05), (-1.75, -0.55, 4.65), 0.075, 0.045),
        ((-0.95, -0.28, 3.70), (-1.35, 0.30, 4.35), 0.065, 0.04),
        ((0.02, 0.12, 3.35), (0.35, 1.15, 4.25), 0.10, 0.06),
        ((0.35, 1.15, 4.25), (0.55, 1.65, 4.85), 0.06, 0.04),
        ((-0.05, 0.08, 3.1), (-0.25, -1.05, 4.15), 0.10, 0.06),
        ((-0.25, -1.05, 4.15), (-0.35, -1.55, 4.75), 0.06, 0.04),
        ((0.0, 0.0, 4.0), (0.2, 0.1, 5.0), 0.07, 0.045),
    ]
    for p0, p1, w0, w1 in limbs:
        p.append(bar3(p0, p1, w0, w0, "MAT_Wood", 0.015, "Branca"))
        p.append(bar3(p1, (p1[0] + (p1[0] - p0[0]) * 0.35, p1[1] + (p1[1] - p0[1]) * 0.35, p1[2] + 0.25 * w1 / 0.05),
                      w1, w1, "MAT_Wood", 0.01, "Branca"))
    return finish_asset(p, "RB_DeadTree")


def rb_barrel():
    p = []
    p.append(cylinder(0.30, 0.92, (0, 0, 0.46), mat_name="MAT_PaintOchre", segments=22, bevel=0.02))
    for z in (0.10, 0.32, 0.60, 0.82):
        p.append(cylinder(0.315, 0.045, (0, 0, z), mat_name="MAT_Rust", segments=22, bevel=0.008))
    p.append(cylinder(0.30, 0.035, (0, 0, 0.93), mat_name="MAT_Rust", segments=22))
    p.append(cylinder(0.30, 0.035, (0, 0, 0.02), mat_name="MAT_Rust", segments=22))
    p.append(cylinder(0.055, 0.05, (0.14, 0.08, 0.95), mat_name="MAT_Steel", segments=12))
    p.append(box((0.20, 0.10, 0.16), (-0.3, -0.12, 0.55), mat_name="MAT_PaintTeal", bevel=0.01, segs=1))
    return finish_asset(p, "RB_Barrel")


def rb_crate():
    p = []
    p.append(box((0.86, 0.66, 0.62), (0, 0, 0.31), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    p.append(box((0.90, 0.70, 0.05), (0, 0, 0.635), mat_name="MAT_Plywood", bevel=0.015, segs=1))
    for sx in (-0.44, 0.44):
        for sy in (-0.34, 0.34):
            p.append(box((0.06, 0.06, 0.66), (sx, sy, 0.33), mat_name="MAT_Steel", bevel=0.01, segs=1))
        p.append(box((0.05, 0.68, 0.06), (sx * 1.02, 0, 0.14), mat_name="MAT_Rust", bevel=0.01, segs=1))
        p.append(box((0.05, 0.68, 0.06), (sx * 1.02, 0, 0.56), mat_name="MAT_Rust", bevel=0.01, segs=1))
    for sy in (-0.34, 0.34):
        p.append(box((0.88, 0.05, 0.06), (0, sy * 1.02, 0.14), mat_name="MAT_Rust", bevel=0.01, segs=1))
        p.append(box((0.88, 0.05, 0.06), (0, sy * 1.02, 0.56), mat_name="MAT_Rust", bevel=0.01, segs=1))
    p.append(box((0.52, 0.012, 0.16), (0, -0.335, 0.38), mat_name="MAT_SignWhite", bevel=0.005, segs=1))
    p.append(box((0.16, 0.02, 0.30), (0.30, -0.35, 0.40), mat_name="MAT_PaintRedFaded", bevel=0.005, segs=1))
    return finish_asset(p, "RB_Crate")


def rb_container():
    p = []
    # Contenidor marítim de 6 m amb nervis i portes
    p.append(box((5.86, 2.30, 2.40), (0, 0, 1.30), mat_name="MAT_PaintTeal", bevel=0.035, segs=1))
    for sx in (-2.93, 2.93):
        for sy in (-1.13, 1.13):
            p.append(box((0.16, 0.16, 2.60), (sx, sy, 1.30), mat_name="MAT_Steel", bevel=0.02, segs=1))
    for z in (0.10, 2.50):
        for sy in (-1.13, 1.13):
            p.append(box((6.0, 0.16, 0.16), (0, sy, z), mat_name="MAT_Steel", bevel=0.02, segs=1))
        for sx in (-2.93, 2.93):
            p.append(box((0.16, 2.4, 0.16), (sx, 0, z), mat_name="MAT_Steel", bevel=0.02, segs=1))
    for sy in (-1.17, 1.17):
        for x in _grid_x(-2.6, 2.6, 0.325):
            p.append(box((0.12, 0.06, 2.10), (x, sy, 1.30), mat_name="MAT_PaintTeal", bevel=0.012, segs=1))
    # Portes al darrere (y = -1.17? millor a l'extrem +Y?)
    for x in (-0.45, 0.45):
        p.append(box((0.86, 0.08, 2.12), (x, -1.18, 1.30), mat_name="MAT_PaintTeal", bevel=0.02, segs=1))
        p.append(box((0.06, 0.08, 2.20), (x * 1.55, -1.24, 1.30), mat_name="MAT_Steel", bevel=0.012, segs=1))
        p.append(box((0.22, 0.06, 0.08), (x * 1.55, -1.30, 1.05), mat_name="MAT_Chrome", bevel=0.01, segs=1))
    p.append(box((1.6, 0.06, 0.38), (1.55, -1.18, 1.62), mat_name="MAT_SignWhite", bevel=0.012, segs=1))
    p.append(box((1.0, 0.06, 0.18), (1.55, -1.19, 1.94), mat_name="MAT_PaintRedFaded", bevel=0.01, segs=1))
    for spec in [((1.8, 0.08, 0.9), (-1.6, -1.18, 0.68)), ((1.2, 0.08, 1.5), (-0.4, -1.18, 1.7))]:
        p.append(box(spec[0], spec[1], mat_name="MAT_Rust", bevel=0.01, segs=1))
    return finish_asset(p, "RB_Container")


def rb_rubble_pile():
    p = []
    # Tres cursos encaixats: la fila inferior recolza plana a terra i les
    # superiors queden encabides dins l'anterior, sense blocs flotant amb buits
    # a sota. La ferralla arrenca de dins els blocs, no del no-res.
    chunks = [
        ((2.0, 1.5, 0.32), (0.0, 0.0, 0.16), (0.0, 0.0, 0.18), "MAT_ConcreteRaw"),
        ((1.5, 1.05, 0.30), (-0.55, 0.42, 0.15), (0.0, 0.0, -0.55), "MAT_BoardConcrete"),
        ((1.3, 0.95, 0.28), (0.62, -0.40, 0.14), (0.0, 0.0, 0.40), "MAT_ConcreteRaw"),
        ((1.25, 0.9, 0.34), (0.05, 0.20, 0.42), (0.05, 0.08, 0.40), "MAT_BrickRaw"),
        ((1.05, 0.8, 0.32), (-0.62, -0.32, 0.36), (-0.04, -0.06, -0.35), "MAT_BrickRaw"),
        ((0.9, 0.7, 0.30), (0.72, 0.42, 0.36), (0.06, 0.0, 0.30), "MAT_ConcreteDark"),
        ((0.9, 0.62, 0.28), (0.10, 0.06, 0.62), (0.05, 0.04, 0.15), "MAT_ConcreteRaw"),
        ((0.62, 0.48, 0.24), (-0.30, -0.48, 0.56), (0.03, 0.0, 0.45), "MAT_BoardConcrete"),
    ]
    for size, loc, rot, mat in chunks:
        p.append(box(size, loc, rot=rot, mat_name=mat, bevel=0.025, segs=1))
    # Ferralla retorçada ancorada dins els blocs
    for p0, p1, p2 in [((0.3, 0.1, 0.25), (0.55, 0.4, 1.05), (0.9, 0.25, 1.45)),
                       ((-0.4, -0.25, 0.22), (-0.82, -0.48, 0.95), (-1.0, -0.15, 1.28)),
                       ((0.05, 0.35, 0.28), (0.22, 0.75, 0.85), (0.58, 0.95, 0.92))]:
        p.append(bar3(p0, p1, 0.05, 0.05, "MAT_Rust", 0.01, "Ferralla"))
        p.append(bar3(p1, p2, 0.05, 0.05, "MAT_Rust", 0.01, "Ferralla"))
    return finish_asset(p, "RB_RubblePile")


def rb_market_stall():
    p = []
    for sx in (-1.05, 1.05):
        for sy in (-0.78, 0.78):
            p.append(box((0.08, 0.08, 2.2), (sx, sy, 1.1), mat_name="MAT_Steel", bevel=0.015, segs=1))
    for sx in (-1.05, 1.05):
        p.append(box((0.07, 1.62, 0.07), (sx, 0, 2.18), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for sy in (-0.78, 0.78):
        p.append(box((2.18, 0.07, 0.07), (0, sy, 2.18), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((2.62, 2.05, 0.08), (0, 0, 2.27), rot=(radians(-4), 0, 0), mat_name="MAT_CanvasTarp", bevel=0.025, segs=1))
    p.append(box((2.4, 0.04, 1.15), (0, 0.82, 1.42), mat_name="MAT_CanvasTarp", bevel=0.015, segs=1))
    p.append(box((0.04, 1.5, 0.95), (-1.1, 0, 1.46), mat_name="MAT_CanvasTarp", bevel=0.015, segs=1))
    p.append(box((2.25, 1.05, 0.09), (0, 0, 0.9), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    p.append(box((2.1, 0.9, 0.07), (0, 0, 0.35), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    for sx in (-0.96, 0.96):
        p.append(box((0.07, 0.07, 0.9), (sx, 0, 0.45), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Gèneres: caixes, sacs i pots
    p.append(box((0.62, 0.5, 0.28), (-0.55, 0.05, 1.08), rot=(0, 0.15, 0), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    p.append(box((0.5, 0.42, 0.22), (0.35, 0.12, 1.05), rot=(0, -0.2, 0), mat_name="MAT_PaintOchre", bevel=0.02, segs=1))
    p.append(box((0.42, 0.36, 0.24), (0.8, -0.1, 1.32), rot=(0, 0.1, 0), mat_name="MAT_CanvasTarp", bevel=0.04, segs=2))
    p.append(box((0.34, 0.30, 0.2), (-0.78, -0.05, 1.32), rot=(0, -0.12, 0), mat_name="MAT_CanvasTarp", bevel=0.035, segs=2))
    for x in (-0.5, 0.0, 0.5):
        p.append(cylinder(0.13, 0.2, (x, 0.62, 1.04), mat_name="MAT_PaintTeal" if x == 0.0 else "MAT_Rust", segments=16, bevel=0.015))
    return finish_asset(p, "RB_MarketStall")


# ===========================================================================
# 11. INTERIOR DEL MOTEL: recepció, passadís i habitacions
# ===========================================================================
def rb_motel_reception_desk():
    p = []
    # Taulell monolític: formigó, lamel·les de fusta i vidre de protecció
    p.append(box((5.25, 1.15, 0.12), (0, 0, 0.06), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((5.0, 0.92, 0.94), (0, 0.02, 0.57), mat_name="MAT_ConcreteRaw", bevel=0.03, segs=1))
    p.append(box((5.06, 0.06, 0.16), (0, -0.48, 0.12), mat_name="MAT_Steel", bevel=0.015, segs=1))
    for i in range(19):
        x = -2.34 + float(i) * 0.26
        p.append(box((0.14, 0.05, 0.72), (x, -0.49, 0.58), mat_name="MAT_Plywood", bevel=0.012, segs=1))
    p.append(box((5.32, 1.28, 0.09), (0, -0.04, 1.09), mat_name="MAT_BoardConcrete", bevel=0.025, segs=1))
    p.append(box((5.0, 0.32, 0.05), (0, 0.38, 1.27), mat_name="MAT_Steel", bevel=0.015, segs=1))
    for sx in (-2.1, 2.1):
        p.append(box((0.08, 0.08, 0.24), (sx, 0.38, 1.16), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Mampara de vidre amb perfils d'acer i finestreta de pas
    for x in (-2.2, -0.75, 0.75, 2.2):
        p.append(box((0.07, 0.07, 0.86), (x, 0.18, 1.55), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((4.5, 0.07, 0.07), (0, 0.18, 1.98), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((1.32, 0.04, 0.78), (-1.47, 0.20, 1.56), mat_name="MAT_GlassDirty", bevel=0.008, segs=1))
    p.append(box((1.32, 0.04, 0.78), (1.47, 0.20, 1.56), mat_name="MAT_GlassDirty", bevel=0.008, segs=1))
    p.append(box((1.32, 0.04, 0.24), (0, 0.20, 1.83), mat_name="MAT_GlassDirty", bevel=0.008, segs=1))
    # Campana, llibre de registre i safata
    p.append(cylinder(0.13, 0.09, (-1.25, -0.22, 1.18), mat_name="MAT_Steel", segments=20, bevel=0.015))
    p.append(cylinder(0.04, 0.06, (-1.25, -0.22, 1.27), mat_name="MAT_Chrome", segments=12))
    p.append(box((0.48, 0.60, 0.06), (1.05, -0.05, 1.16), rot=(0, 0.18, 0), mat_name="MAT_Paper", bevel=0.015, segs=1))
    p.append(box((0.40, 0.08, 0.05), (1.10, -0.12, 1.20), rot=(0, 0.18, 0), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    p.append(box((0.34, 0.28, 0.05), (-0.25, -0.28, 1.16), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(box((0.26, 0.20, 0.02), (-0.25, -0.28, 1.195), mat_name="MAT_Paper", bevel=0.006, segs=1))
    p.append(cylinder(0.015, 0.26, (0.35, -0.25, 1.24), (0, 0, radians(24)), mat_name="MAT_Charcoal", segments=10))
    return finish_asset(p, "RB_MotelReceptionDesk")


def rb_motel_key_board():
    p = []
    # Origen al centre del tauler (muntatge a paret)
    p.append(box((4.6, 0.10, 1.4), (0, 0.0, 0), mat_name="MAT_Plywood", bevel=0.025, segs=1))
    p.append(box((4.72, 0.06, 1.52), (0, 0.04, 0), mat_name="MAT_Steel", bevel=0.02, segs=1))
    for row in range(2):
        z = 0.33 - float(row) * 0.66
        for i in range(6):
            x = -1.9 + float(i) * 0.76
            p.append(box((0.10, 0.05, 0.10), (x, -0.07, z + 0.15), mat_name="MAT_Steel", bevel=0.01, segs=1))
            p.append(bar3((x, -0.10, z + 0.10), (x, -0.12, z - 0.03), 0.025, 0.025, "MAT_Chrome", 0.006, "Ganxo"))
            p.append(box((0.05, 0.03, 0.16), (x, -0.13, z - 0.10), mat_name="MAT_Chrome", bevel=0.008, segs=1))
            p.append(box((0.16, 0.025, 0.10), (x + 0.02, -0.125, z - 0.25), rot=(0, 0, radians(-8 if i % 2 else 9)),
                         mat_name="MAT_PaintOchre" if i % 2 == 0 else "MAT_Paper", bevel=0.01, segs=1))
    p.append(box((3.6, 0.03, 0.10), (0, -0.06, 0.64), mat_name="MAT_SignWhite", bevel=0.01, segs=1))
    return finish_asset(p, "RB_MotelKeyBoard")


def rb_motel_sofa():
    p = []
    # Sofà racionalista: estructura d'acer, seient i respatller de vinil (respatller a -Y)
    for sx in (-1.1, 1.1):
        p.append(box((0.08, 0.85, 0.30), (sx, 0.05, 0.18), mat_name="MAT_Steel", bevel=0.015, segs=1))
        p.append(box((0.16, 0.95, 0.52), (sx * 1.14, 0.02, 0.58), mat_name="MAT_MotelVinyl", bevel=0.035, segs=2))
    p.append(box((2.35, 0.86, 0.12), (0, 0.03, 0.36), mat_name="MAT_Steel", bevel=0.02, segs=1))
    for sx in (-0.58, 0.58):
        p.append(box((1.10, 0.82, 0.22), (sx, 0.05, 0.53), mat_name="MAT_MotelVinyl", bevel=0.05, segs=2))
        p.append(box((1.10, 0.22, 0.62), (sx, -0.36, 0.85), rot=(radians(-8), 0, 0), mat_name="MAT_MotelVinyl", bevel=0.05, segs=2))
        p.append(box((0.06, 0.20, 0.06), (sx, -0.24, 0.66), mat_name="MAT_Rust", bevel=0.015, segs=1))
    p.append(box((2.50, 0.10, 0.10), (0, -0.47, 1.14), mat_name="MAT_Steel", bevel=0.015, segs=1))
    return finish_asset(p, "RB_MotelSofa")


def rb_motel_armchair():
    p = []
    for sx in (-0.38, 0.38):
        for sy in (-0.32, 0.32):
            p.append(box((0.055, 0.055, 0.30), (sx, sy, 0.15), mat_name="MAT_Steel", bevel=0.012, segs=1))
        p.append(box((0.13, 0.86, 0.18), (sx * 1.22, 0.0, 0.62), mat_name="MAT_MotelVinyl", bevel=0.03, segs=2))
    p.append(box((0.92, 0.86, 0.12), (0, 0, 0.34), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((0.74, 0.80, 0.20), (0, 0.02, 0.50), mat_name="MAT_MotelVinyl", bevel=0.05, segs=2))
    p.append(box((0.78, 0.20, 0.62), (0, -0.36, 0.82), rot=(radians(-8), 0, 0), mat_name="MAT_MotelVinyl", bevel=0.05, segs=2))
    p.append(box((0.94, 0.06, 0.06), (0, -0.45, 1.10), mat_name="MAT_Steel", bevel=0.012, segs=1))
    return finish_asset(p, "RB_MotelArmchair")


def rb_motel_coffee_table():
    p = []
    p.append(box((1.5, 0.78, 0.07), (0, 0, 0.42), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    p.append(box((1.56, 0.84, 0.04), (0, 0, 0.37), mat_name="MAT_Steel", bevel=0.015, segs=1))
    for sx in (-0.68, 0.68):
        for sy in (-0.31, 0.31):
            p.append(box((0.055, 0.055, 0.36), (sx, sy, 0.18), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((1.36, 0.64, 0.04), (0, 0, 0.14), mat_name="MAT_Plywood", bevel=0.015, segs=1))
    p.append(cylinder(0.13, 0.05, (-0.35, 0.0, 0.48), mat_name="MAT_Ceramic", segments=18, bevel=0.015))
    p.append(box((0.36, 0.26, 0.05), (0.25, 0.05, 0.48), rot=(0, 0.2, 0), mat_name="MAT_Paper", bevel=0.01, segs=1))
    p.append(cylinder(0.025, 0.11, (0.55, -0.12, 0.51), mat_name="MAT_GlassDirty", segments=12))
    return finish_asset(p, "RB_MotelCoffeeTable")


def rb_motel_luggage_cart():
    p = []
    p.append(box((1.05, 0.68, 0.06), (0, 0, 0.34), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    p.append(box((1.12, 0.72, 0.05), (0, 0, 0.29), mat_name="MAT_Steel", bevel=0.015, segs=1))
    for sx in (-0.46, 0.46):
        for sy in (-0.26, 0.26):
            p.append(box((0.05, 0.05, 0.30), (sx, sy, 0.15), mat_name="MAT_Steel", bevel=0.012, segs=1))
            p.append(cylinder(0.115, 0.06, (sx, sy, 0.115), (0, pi * 0.5, 0), "MAT_Iron", segments=18, bevel=0.012))
            p.append(cylinder(0.05, 0.07, (sx + (0.02 if sx > 0 else -0.02), sy, 0.115), (0, pi * 0.5, 0), "MAT_Steel", segments=12))
    for sx in (-0.46, 0.46):
        p.append(bar3((sx, 0.28, 0.30), (sx, 0.30, 1.95), 0.055, 0.055, "MAT_Steel", 0.012, "Muntant"))
    p.append(box((1.02, 0.07, 0.07), (0, 0.30, 1.95), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((0.86, 0.5, 0.28), (0, 0.02, 0.52), rot=(0, 0.12, 0), mat_name="MAT_Leather", bevel=0.045, segs=2))
    p.append(box((0.55, 0.38, 0.22), (0.05, 0.0, 0.78), rot=(0, -0.08, 0), mat_name="MAT_PaintOchre", bevel=0.04, segs=2))
    p.append(box((0.10, 0.04, 0.16), (0.05, 0.0, 0.92), mat_name="MAT_PaintedMetal", bevel=0.015, segs=1))
    return finish_asset(p, "RB_MotelLuggageCart")


def rb_motel_ice_machine():
    p = []
    p.append(box((1.22, 0.84, 0.12), (0, 0, 0.06), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
    p.append(box((1.16, 0.78, 1.68), (0, 0, 0.96), mat_name="MAT_HospitalWhite", bevel=0.035, segs=1))
    p.append(box((1.20, 0.82, 0.10), (0, 0, 1.82), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((1.02, 0.06, 1.10), (0, -0.40, 1.14), mat_name="MAT_PaintedMetal", bevel=0.02, segs=1))
    for i in range(8):
        p.append(box((0.86, 0.04, 0.045), (0, -0.45, 0.72 + float(i) * 0.095), mat_name="MAT_Charcoal", bevel=0.008, segs=1))
    p.append(box((0.44, 0.05, 0.22), (-0.22, -0.44, 1.55), mat_name="MAT_Charcoal", bevel=0.015, segs=1))
    p.append(box((0.30, 0.03, 0.12), (-0.22, -0.47, 1.56), mat_name="MAT_ScreenGreen", bevel=0.006, segs=1))
    p.append(cylinder(0.035, 0.05, (0.32, -0.45, 1.54), (pi * 0.5, 0, 0), "MAT_Chrome", segments=12))
    p.append(box((0.38, 0.05, 0.12), (0.24, -0.44, 1.36), mat_name="MAT_PaintTeal", bevel=0.012, segs=1))
    p.append(box((1.16, 0.06, 0.14), (0, -0.40, 0.28), mat_name="MAT_Rust", bevel=0.01, segs=1))
    for sx in (-0.56, 0.56):
        p.append(box((0.05, 0.10, 0.45), (sx, -0.42, 1.0), mat_name="MAT_Chrome", bevel=0.012, segs=1))
    p.append(box((0.7, 0.5, 0.04), (0, 0.42, 1.2), mat_name="MAT_Rust", bevel=0.01, segs=1))
    return finish_asset(p, "RB_MotelIceMachine")


def rb_motel_plant():
    p = []
    p.append(cylinder(0.34, 0.52, (0, 0, 0.26), mat_name="MAT_ConcreteRaw", segments=24, bevel=0.03))
    p.append(cylinder(0.30, 0.05, (0, 0, 0.53), mat_name="MAT_Charcoal", segments=20))
    p.append(cylinder(0.06, 1.25, (0.0, 0.0, 1.10), mat_name="MAT_Wood", segments=10))
    stems = [
        ((0.0, 0.0, 0.7), (0.45, 0.12, 1.45), 0.05, 0.04),
        ((0.0, 0.0, 0.95), (-0.42, 0.20, 1.62), 0.05, 0.04),
        ((0.0, 0.0, 1.2), (0.18, -0.38, 1.85), 0.045, 0.035),
        ((0.0, 0.0, 1.4), (-0.22, -0.25, 2.0), 0.04, 0.03),
    ]
    for p0, p1, w0, w1 in stems:
        p.append(bar3(p0, p1, w0, w0, "MAT_Wood", 0.012, "Tija"))
    leaves = [
        ((0.45, 0.12, 1.45), (0.95, 0.30, 1.60), (0.9, 0.45, 1.95)),
        ((0.45, 0.12, 1.45), (0.80, -0.20, 1.72), (0.7, -0.35, 2.0)),
        ((-0.42, 0.20, 1.62), (-0.95, 0.42, 1.78), (-0.85, 0.65, 2.12)),
        ((-0.42, 0.20, 1.62), (-0.78, -0.12, 1.88), (-0.65, -0.4, 2.18)),
        ((0.18, -0.38, 1.85), (0.55, -0.72, 2.05), (0.25, -0.95, 2.32)),
        ((0.18, -0.38, 1.85), (-0.12, -0.82, 2.02), (-0.38, -0.95, 2.25)),
        ((-0.22, -0.25, 2.0), (-0.55, 0.05, 2.28), (-0.45, 0.4, 2.55)),
        ((0.0, 0.0, 2.25), (0.28, 0.15, 2.62), (0.12, 0.32, 2.95)),
    ]
    for p0, p1, p2 in leaves:
        p.append(bar3(p0, p1, 0.035, 0.035, "MAT_HospitalGreen", 0.01, "Fulla"))
        p.append(bar3(p1, p2, 0.035, 0.035, "MAT_HospitalGreen", 0.01, "Fulla"))
        p.append(box((0.34, 0.03, 0.20), p2, rot=(radians(25), radians(12), radians(38)),
                     mat_name="MAT_HospitalGreen", bevel=0.025, segs=2))
    return finish_asset(p, "RB_MotelPlant")


def rb_motel_bed():
    p = []
    # Llit doble: capçal a +Y (Godot -Z), peus a -Y
    for sx in (-0.78, 0.78):
        p.append(box((0.06, 0.06, 0.42), (sx, 0.92, 0.21), mat_name="MAT_Steel", bevel=0.012, segs=1))
        p.append(box((0.06, 0.06, 0.42), (sx, -0.92, 0.21), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((1.62, 2.04, 0.10), (0, 0, 0.36), mat_name="MAT_Steel", bevel=0.02, segs=1))
    p.append(box((1.58, 2.02, 0.22), (0, -0.02, 0.52), mat_name="MAT_Mattress", bevel=0.055, segs=2))
    p.append(box((1.62, 1.50, 0.09), (0, -0.30, 0.67), mat_name="MAT_Linen", bevel=0.045, segs=2))
    p.append(box((1.66, 0.62, 0.09), (0, -0.68, 0.69), mat_name="MAT_MotelBlanket", bevel=0.04, segs=2))
    p.append(box((0.64, 0.40, 0.13), (0, 0.74, 0.69), rot=(radians(-5), 0, 0), mat_name="MAT_Linen", bevel=0.05, segs=2))
    # Capçal de tub d'acer i panell encoixinat de vinil
    for sx in (-0.82, 0.82):
        p.append(box((0.06, 0.08, 1.0), (sx, 1.06, 0.5), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((1.76, 0.08, 0.08), (0, 1.06, 1.02), mat_name="MAT_Steel", bevel=0.018, segs=1))
    p.append(box((1.72, 0.12, 0.62), (0, 1.04, 0.68), mat_name="MAT_MotelVinyl", bevel=0.045, segs=2))
    p.append(box((1.50, 0.04, 0.03), (0, 0.975, 0.68), mat_name="MAT_Rust", bevel=0.01, segs=1))
    return finish_asset(p, "RB_MotelBed")


def rb_motel_nightstand():
    p = []
    # Tauleta de nit d'acer i fusta amb llum de taula incorporada
    for sx in (-0.25, 0.25):
        for sy in (-0.24, 0.24):
            p.append(box((0.04, 0.04, 0.26), (sx, sy, 0.13), mat_name="MAT_Steel", bevel=0.01, segs=1))
    p.append(box((0.58, 0.56, 0.50), (0, 0, 0.52), mat_name="MAT_Plywood", bevel=0.025, segs=1))
    p.append(box((0.62, 0.60, 0.05), (0, 0, 0.79), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((0.50, 0.03, 0.18), (0, -0.29, 0.64), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(box((0.50, 0.03, 0.22), (0, -0.29, 0.40), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(box((0.16, 0.03, 0.025), (0, -0.32, 0.64), mat_name="MAT_Chrome", bevel=0.008, segs=1))
    p.append(box((0.16, 0.03, 0.025), (0, -0.32, 0.44), mat_name="MAT_Chrome", bevel=0.008, segs=1))
    # Llum de taula
    p.append(cylinder(0.12, 0.035, (0, 0.02, 0.835), mat_name="MAT_Steel", segments=18, bevel=0.015))
    p.append(cylinder(0.025, 0.36, (0, 0.02, 1.02), mat_name="MAT_Chrome", segments=12))
    p.append(lathe([(0.21, 0.0), (0.19, 0.03), (0.13, 0.24), (0.115, 0.27)],
                   mat_name="MAT_LampWarm", segments=22, loc=(0, 0.02, 1.17)))
    p.append(cylinder(0.12, 0.03, (0, 0.02, 1.16), mat_name="MAT_Steel", segments=16))
    p.append(cylinder(0.07, 0.08, (0.16, -0.12, 0.86), mat_name="MAT_GlassDirty", segments=14))
    return finish_asset(p, "RB_MotelNightstand")


def rb_motel_desk():
    p = []
    # Escriptori d'acer i fusta amb cadira encaixada (cadira cap a -Y = Godot +Z)
    p.append(box((1.82, 0.78, 0.07), (0, 0, 0.76), mat_name="MAT_Plywood", bevel=0.02, segs=1))
    p.append(box((1.86, 0.82, 0.035), (0, 0, 0.71), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for sx in (-0.86, 0.86):
        for sy in (-0.34, 0.34):
            p.append(box((0.06, 0.06, 0.72), (sx, sy, 0.36), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((0.52, 0.66, 0.58), (0.54, 0.0, 0.42), mat_name="MAT_PaintedMetal", bevel=0.02, segs=1))
    for i in range(3):
        z = 0.22 + float(i) * 0.19
        p.append(box((0.46, 0.03, 0.15), (0.54, -0.345, z), mat_name="MAT_Plywood", bevel=0.012, segs=1))
        p.append(box((0.18, 0.03, 0.025), (0.54, -0.37, z), mat_name="MAT_Chrome", bevel=0.008, segs=1))
    p.append(box((1.72, 0.05, 0.22), (0, 0.36, 0.62), mat_name="MAT_Plywood", bevel=0.012, segs=1))
    # Objectes: llum d'escriptori, papers i llibre
    p.append(cylinder(0.11, 0.03, (-0.62, 0.10, 0.81), mat_name="MAT_Steel", segments=16, bevel=0.012))
    p.append(bar3((-0.62, 0.10, 0.82), (-0.62, 0.02, 1.18), 0.035, 0.035, "MAT_Chrome", 0.008, "Braç"))
    p.append(bar3((-0.62, 0.02, 1.18), (-0.32, -0.12, 1.22), 0.035, 0.035, "MAT_Chrome", 0.008, "Braç"))
    p.append(box((0.28, 0.18, 0.10), (-0.34, -0.14, 1.19), rot=(0, 0, radians(-18)), mat_name="MAT_PaintedMetal", bevel=0.02, segs=1))
    p.append(box((0.24, 0.15, 0.015), (-0.34, -0.145, 1.135), rot=(0, 0, radians(-18)), mat_name="MAT_LampWarm", bevel=0.006, segs=1))
    p.append(box((0.34, 0.46, 0.03), (-0.15, 0.02, 0.81), rot=(0, 0.12, 0), mat_name="MAT_Paper", bevel=0.008, segs=1))
    p.append(box((0.30, 0.22, 0.06), (0.35, 0.10, 0.825), rot=(0, -0.08, 0), mat_name="MAT_PaintRedFaded", bevel=0.012, segs=1))
    p.append(cylinder(0.045, 0.11, (0.10, -0.18, 0.85), mat_name="MAT_Ceramic", segments=14))
    # Cadira d'acer i vinil
    cx, cy = 0.0, -0.78
    for sx in (-0.22, 0.22):
        for sy in (-0.20, 0.20):
            p.append(box((0.04, 0.04, 0.44), (cx + sx, cy + sy, 0.22), mat_name="MAT_Steel", bevel=0.01, segs=1))
        p.append(bar3((cx + sx, cy + 0.22, 0.44), (cx + sx, cy + 0.28, 0.86), 0.04, 0.04, "MAT_Steel", 0.01, "Respatller"))
    p.append(box((0.50, 0.46, 0.07), (cx, cy, 0.47), mat_name="MAT_MotelVinyl", bevel=0.025, segs=2))
    p.append(box((0.50, 0.07, 0.42), (cx, cy + 0.28, 0.72), rot=(radians(-6), 0, 0), mat_name="MAT_MotelVinyl", bevel=0.025, segs=2))
    return finish_asset(p, "RB_MotelDesk")


def rb_motel_window():
    p = []
    # Finestra de cinta amb marc profund de formigó, perfils d'acer i cortines (cara +Z a -Y)
    p.append(box((2.55, 0.34, 0.18), (0, 0, 0.92), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((2.55, 0.40, 0.18), (0, 0, -0.86), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    for sx in (-1.14, 1.14):
        p.append(box((0.18, 0.36, 1.86), (sx, 0, 0), mat_name="MAT_BoardConcrete", bevel=0.02, segs=1))
    p.append(box((2.18, 0.07, 0.07), (0, 0.02, 0.82), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((2.18, 0.07, 0.07), (0, 0.02, -0.76), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for sx in (-1.03, 0.0, 1.03):
        p.append(box((0.06, 0.07, 1.56), (sx, 0.02, 0.03), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((2.0, 0.045, 1.48), (0, 0.02, 0.03), mat_name="MAT_GlassWindow", bevel=0.008, segs=1))
    p.append(box((2.0, 0.055, 0.055), (0, 0.02, 0.10), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Cortines descurades i barra
    p.append(cylinder(0.025, 2.5, (0, -0.20, 1.0), (0, pi * 0.5, 0), "MAT_Steel", segments=10))
    for sx in (-1.14, 1.14):
        p.append(box((0.34, 0.06, 1.82), (sx, -0.20, 0.08), rot=(0, radians(4 * sx), radians(3 * sx)), mat_name="MAT_MotelCurtain", bevel=0.025, segs=1))
    return finish_asset(p, "RB_MotelWindow")


def rb_motel_painting():
    p = []
    p.append(box((1.15, 0.08, 0.85), (0, 0, 0), mat_name="MAT_PaintedMetal", bevel=0.015, segs=1))
    p.append(box((1.03, 0.04, 0.73), (0, -0.045, 0), mat_name="MAT_Paper", bevel=0.008, segs=1))
    p.append(box((0.38, 0.025, 0.52), (-0.28, -0.075, -0.04), mat_name="MAT_PaintOchre", bevel=0.008, segs=1))
    p.append(box((0.26, 0.025, 0.34), (0.08, -0.076, 0.14), mat_name="MAT_PaintTeal", bevel=0.008, segs=1))
    p.append(box((0.30, 0.025, 0.12), (0.26, -0.077, -0.22), mat_name="MAT_Charcoal", bevel=0.008, segs=1))
    p.append(box((0.12, 0.026, 0.44), (0.30, -0.077, 0.08), mat_name="MAT_PaintRedFaded", bevel=0.008, segs=1))
    p.append(box((0.42, 0.026, 0.06), (-0.06, -0.078, -0.24), mat_name="MAT_Rust", bevel=0.006, segs=1))
    return finish_asset(p, "RB_MotelPainting")


def rb_motel_ceiling_lamp():
    p = []
    # Origen a dalt (sostre); penja cap avall
    p.append(box((0.30, 0.30, 0.06), (0, 0, -0.03), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(cylinder(0.03, 0.30, (0, 0, -0.20), mat_name="MAT_Steel", segments=12))
    p.append(cylinder(0.12, 0.10, (0, 0, -0.38), mat_name="MAT_PaintedMetal", segments=18))
    p.append(lathe([(0.10, 0.0), (0.22, -0.06), (0.24, -0.20), (0.20, -0.22)],
                   mat_name="MAT_PaintedMetal", segments=24, loc=(0, 0, -0.42)))
    p.append(cylinder(0.18, 0.10, (0, 0, -0.58), mat_name="MAT_LampWarm", segments=22, bevel=0.03))
    p.append(torus(0.205, 0.025, (0, 0, -0.50), mat_name="MAT_Steel", major_seg=24, minor_seg=6))
    return finish_asset(p, "RB_MotelCeilingLamp")


def rb_motel_wall_sconce():
    p = []
    # Origen al punt de muntatge; la llum sobresurt cap a -Y (Godot +Z)
    p.append(box((0.24, 0.07, 0.40), (0, -0.035, 0), mat_name="MAT_PaintedMetal", bevel=0.015, segs=1))
    p.append(bar3((0, -0.06, 0.08), (0, -0.24, 0.24), 0.045, 0.045, "MAT_Steel", 0.01, "Brac"))
    p.append(box((0.26, 0.30, 0.06), (0, -0.26, 0.26), mat_name="MAT_PaintedMetal", bevel=0.025, segs=1))
    p.append(box((0.20, 0.22, 0.12), (0, -0.26, 0.18), mat_name="MAT_LampWarm", bevel=0.03, segs=1))
    for sx in (-0.11, 0.11):
        p.append(box((0.025, 0.025, 0.22), (sx, -0.38, 0.07), mat_name="MAT_Steel", bevel=0.008, segs=1))
    p.append(box((0.26, 0.025, 0.025), (0, -0.38, -0.04), mat_name="MAT_Steel", bevel=0.008, segs=1))
    return finish_asset(p, "RB_MotelWallSconce")


# ===========================================================================
# 12. SEGONA PASSADA: envelliment, reparacions, mercat i extras del Motel
# ===========================================================================
def rb_damp_patch():
    p = []
    # Taca d'humitat irregular (origen al centre, es munta enganxada a la paret).
    main = [(-1.05, 1.05), (0.25, 1.18), (0.95, 0.78), (1.08, -0.15), (0.55, -1.12),
            (-0.35, -1.18), (-1.02, -0.55)]
    p.append(prism_xz(main, 0.022, y=-0.011, mat_name="MAT_DampStain", bevel=0.006, name="TacaHumitat"))
    core = [(-0.62, 0.58), (0.12, 0.70), (0.58, 0.28), (0.50, -0.55), (-0.12, -0.82), (-0.64, -0.30)]
    p.append(prism_xz(core, 0.016, y=-0.028, mat_name="MAT_Charcoal", bevel=0.004, name="TacaFosca"))
    # Vores de sal nitrat i regalims d'òxid cap avall.
    p.append(prism_xz([(-0.95, 0.55), (-0.35, 0.75), (-0.55, 0.22), (-1.0, 0.0)], 0.014, y=-0.034,
                      mat_name="MAT_ConcreteDark", bevel=0.004, name="VoraHumitat"))
    for x, z0, z1, w in [(-0.45, -0.25, -1.38, 0.07), (0.22, -0.35, -1.18, 0.05), (0.62, 0.15, -0.92, 0.045)]:
        p.append(box((w, 0.016, abs(z0 - z1)), (x, -0.036, (z0 + z1) * 0.5),
                     mat_name="MAT_Rust", bevel=0.004, segs=1))
    return finish_asset(p, "RB_DampPatch")


def _peel_paint(name, paint_mat):
    p = []
    # Base de formigó a la vista on ha caigut la pintura.
    base = [(-1.05, 0.68), (0.82, 0.75), (1.08, 0.22), (0.98, -0.58), (0.18, -0.74),
            (-0.72, -0.66), (-1.06, -0.08)]
    p.append(prism_xz(base, 0.024, y=-0.012, mat_name="MAT_ConcreteRaw", bevel=0.006, name="BaseFormigo"))
    # Restes de pintura escrostonada (diverses peces irregulars separades).
    rem1 = [(-0.98, 0.62), (0.45, 0.68), (0.72, 0.30), (0.18, 0.05), (-0.28, 0.16), (-0.62, -0.05), (-0.96, 0.08)]
    p.append(prism_xz(rem1, 0.012, y=-0.034, mat_name=paint_mat, bevel=0.004, name="Pintura1"))
    rem2 = [(0.38, -0.22), (0.95, -0.18), (0.92, -0.55), (0.45, -0.66), (0.12, -0.42)]
    p.append(prism_xz(rem2, 0.012, y=-0.034, mat_name=paint_mat, bevel=0.004, name="Pintura2"))
    rem3 = [(-0.85, -0.35), (-0.42, -0.22), (-0.52, -0.58), (-0.93, -0.52)]
    p.append(prism_xz(rem3, 0.012, y=-0.034, mat_name=paint_mat, bevel=0.004, name="Pintura3"))
    # Escates soltes i una esquerda fina al formigó.
    for x, z, w, h, r in [(-0.15, 0.42, 0.22, 0.10, 0.3), (0.58, 0.05, 0.18, 0.08, -0.4),
                          (-0.62, 0.55, 0.14, 0.07, 0.15), (0.02, -0.52, 0.20, 0.07, 0.6)]:
        p.append(box((w, 0.010, h), (x, -0.040, z), rot=(0, r, 0), mat_name=paint_mat, bevel=0.003, segs=1))
    p.append(box((0.035, 0.012, 0.62), (0.12, -0.031, -0.16), rot=(0, 0.35, 0), mat_name="MAT_Charcoal",
                 bevel=0.003, segs=1))
    return finish_asset(p, name)


def rb_peel_paint_teal():
    return _peel_paint("RB_PeelPaintTeal", "MAT_PaintTeal")


def rb_peel_paint_ochre():
    return _peel_paint("RB_PeelPaintOchre", "MAT_PaintOchre")


def rb_repair_plate():
    p = []
    # Placa d'acer clavada amb cargols, soldadura i una faixa de reforç.
    p.append(box((1.50, 0.055, 1.00), (0, -0.028, 0), mat_name="MAT_Steel", bevel=0.015, segs=1))
    p.append(box((1.34, 0.035, 0.84), (0, -0.058, 0), mat_name="MAT_Rust", bevel=0.01, segs=1))
    p.append(box((1.24, 0.025, 0.72), (0, -0.073, 0), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    for sx in (-0.62, 0.62):
        for sz in (-0.38, 0.0, 0.38):
            p.append(cylinder(0.045, 0.035, (sx, -0.085, sz), (pi * 0.5, 0, 0), "MAT_Chrome", segments=12, bevel=0.008))
    p.append(box((0.10, 0.03, 1.10), (-0.30, -0.078, 0.0), rot=(0, 0.0, 0), mat_name="MAT_Rust", bevel=0.008, segs=1))
    p.append(box((0.10, 0.03, 1.10), (0.30, -0.078, 0.0), rot=(0, 0.0, 0), mat_name="MAT_Rust", bevel=0.008, segs=1))
    p.append(box((1.42, 0.035, 0.06), (0, -0.085, 0.20), mat_name="MAT_Chrome", bevel=0.01, segs=1))
    return finish_asset(p, "RB_RepairPlate")


def rb_repair_mortar():
    p = []
    # Pegat de formigó fresc amb vores irregulars, ferralla i un tauló d'encofrat.
    main = [(-0.88, 0.58), (0.72, 0.64), (0.92, 0.18), (0.85, -0.55), (0.25, -0.66),
            (-0.78, -0.58), (-0.94, -0.05)]
    p.append(prism_xz(main, 0.04, y=-0.02, mat_name="MAT_FreshConcrete", bevel=0.01, name="PegatFormigo"))
    p.append(box((0.95, 0.03, 0.52), (-0.12, -0.045, 0.18), rot=(0, 0.08, 0), mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))
    p.append(box((0.55, 0.03, 0.34), (0.34, -0.045, -0.30), rot=(0, -0.1, 0), mat_name="MAT_ConcreteRaw", bevel=0.012, segs=1))
    p.append(box((1.90, 0.035, 0.14), (0, -0.055, -0.70), mat_name="MAT_Plywood", bevel=0.015, segs=1))
    for x in (-0.66, 0.66):
        p.append(box((0.07, 0.05, 0.18), (x, -0.07, -0.70), mat_name="MAT_Steel", bevel=0.01, segs=1))
    p.append(bar3((-0.72, -0.08, 0.38), (0.75, -0.08, 0.25), 0.045, 0.045, "MAT_Rust", 0.01, "Ferralla"))
    p.append(bar3((0.45, -0.08, 0.48), (0.32, -0.08, -0.42), 0.04, 0.04, "MAT_Rust", 0.01, "Ferralla"))
    p.append(prism_xz([(-0.55, -0.30), (-0.12, -0.18), (-0.24, -0.50), (-0.62, -0.48)], 0.014, y=-0.055,
                      mat_name="MAT_DampStain", bevel=0.004, name="Humitat"))
    return finish_asset(p, "RB_RepairMortar")


def rb_market_shelf():
    p = []
    # Prestatgeria de mercat d'acer i fusta amb llaunes, ampolles, capses i sacs.
    for sx in (-0.95, 0.95):
        for sy in (-0.24, 0.24):
            p.append(box((0.06, 0.06, 2.10), (sx, sy, 1.05), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for z in (0.24, 0.72, 1.20, 1.68, 2.08):
        p.append(box((2.00, 0.54, 0.05), (0, 0, z), mat_name="MAT_Plywood", bevel=0.012, segs=1))
    for z in (0.24, 1.20):
        p.append(bar3((-0.92, 0.27, z), (0.92, 0.27, z + 0.95), 0.035, 0.035, "MAT_Steel", 0.008, "Creu"))
        p.append(bar3((0.92, 0.27, z), (-0.92, 0.27, z + 0.95), 0.035, 0.035, "MAT_Steel", 0.008, "Creu"))
    # Gèneres de la prestatgeria (fila per fila).
    goods = [
        ("can", [-0.78, -0.42, -0.06, 0.30, 0.66], 0.99, "MAT_SignWhite"),
        ("box", [-0.68, 0.10, 0.62], 1.47, "MAT_PaintOchre"),
        ("bottle", [-0.82, -0.58, -0.34, -0.10, 0.24, 0.48, 0.72, 0.86], 1.92, "MAT_GlassDirty"),
    ]
    for kind, xs, z, m in goods:
        for i, x in enumerate(xs):
            if kind == "can":
                p.append(cylinder(0.065, 0.16, (x, -0.08, z), mat_name=m if i % 3 else "MAT_PaintRedFaded",
                                  segments=12, bevel=0.01))
                p.append(cylinder(0.068, 0.03, (x, -0.08, z + 0.07), mat_name="MAT_Steel", segments=12))
            elif kind == "box":
                p.append(box((0.42, 0.36, 0.28), (x, -0.04, z), mat_name=m if i % 2 else "MAT_CanvasTarp",
                             bevel=0.02, segs=1))
                p.append(box((0.30, 0.02, 0.12), (x, -0.23, z + 0.03), mat_name="MAT_SignWhite", bevel=0.006, segs=1))
            else:
                p.append(lathe([(0.0, 0.0), (0.065, 0.0), (0.065, 0.24), (0.045, 0.30), (0.03, 0.34),
                                (0.03, 0.40), (0.0, 0.40)], mat_name=m if i % 3 else "MAT_PaintTeal",
                               segments=12, loc=(x, 0.04, z)))
                p.append(cylinder(0.045, 0.03, (x, 0.04, z + 0.41), mat_name="MAT_Rust", segments=10))
    # Sacs i caixa a la lleixa inferior, més capses de conserves a la segona.
    p.append(box((0.55, 0.40, 0.30), (-0.60, 0.02, 0.42), rot=(0, 0.12, 0), mat_name="MAT_CanvasTarp", bevel=0.05, segs=2))
    p.append(box((0.50, 0.38, 0.26), (0.10, 0.0, 0.40), mat_name="MAT_CanvasTarp", bevel=0.05, segs=2))
    p.append(box((0.46, 0.34, 0.24), (0.62, 0.0, 1.37), rot=(0, -0.1, 0), mat_name="MAT_PaintRedFaded", bevel=0.02, segs=1))
    p.append(box((1.45, 0.02, 0.18), (0, -0.285, 2.10), mat_name="MAT_PaintTeal", bevel=0.01, segs=1))
    p.append(box((1.10, 0.015, 0.08), (0.05, -0.30, 2.10), mat_name="MAT_SignWhite", bevel=0.006, segs=1))
    return finish_asset(p, "RB_MarketShelf")


def rb_produce_crate():
    p = []
    # Caixa de fruita i verdura amb llistons, nanses i gèneres.
    p.append(box((0.80, 0.55, 0.05), (0, 0, 0.15), mat_name="MAT_Plywood", bevel=0.012, segs=1))
    for sy in (-0.26, 0.26):
        for i in range(4):
            p.append(box((0.78, 0.035, 0.095), (0, sy, 0.24 + float(i) * 0.105), mat_name="MAT_Plywood", bevel=0.01, segs=1))
    for sx in (-0.39, 0.39):
        for i in range(4):
            p.append(box((0.035, 0.50, 0.095), (sx, 0, 0.24 + float(i) * 0.105), mat_name="MAT_Plywood", bevel=0.01, segs=1))
        p.append(box((0.06, 0.12, 0.05), (sx * 1.05, 0, 0.44), mat_name="MAT_Rust", bevel=0.012, segs=1))
    # Conills de col, tomàquets i carbasses
    for i, (x, y) in enumerate([(-0.24, -0.14), (0.0, -0.15), (0.24, -0.14), (-0.12, 0.04), (0.12, 0.04)]):
        p.append(sphere(0.09, (x, y, 0.45 + (0.03 if i % 2 else 0.0)), mat_name="MAT_HospitalGreen",
                        segments=10, rings=5))
    for i, (x, y) in enumerate([(-0.26, 0.10), (-0.08, 0.12), (0.10, 0.12), (0.28, 0.10), (0.0, 0.20)]):
        p.append(sphere(0.06, (x, y, 0.43), mat_name="MAT_PaintRedFaded" if i % 2 else "MAT_PaintOchre",
                        segments=10, rings=5))
    p.append(sphere(0.13, (0.22, -0.12, 0.49), mat_name="MAT_PaintOchre", segments=12, rings=6))
    p.append(box((0.22, 0.14, 0.018), (0.12, -0.285, 0.28), rot=(0, 0.08, 0), mat_name="MAT_SignWhite", bevel=0.005, segs=1))
    return finish_asset(p, "RB_ProduceCrate")


def rb_motel_luggage_rack():
    p = []
    # Cavallet de maletes plegable d'acer i corretges.
    for sy in (-0.20, 0.20):
        p.append(bar3((-0.38, sy, 0.03), (0.38, sy, 0.50), 0.05, 0.05, "MAT_Steel", 0.012, "Cama"))
        p.append(bar3((0.38, sy, 0.03), (-0.38, sy, 0.50), 0.05, 0.05, "MAT_Steel", 0.012, "Cama"))
        p.append(cylinder(0.035, 0.10, (-0.40, sy, 0.03), (0, pi * 0.5, 0), "MAT_Rust", segments=12))
        p.append(cylinder(0.035, 0.10, (0.40, sy, 0.03), (0, pi * 0.5, 0), "MAT_Rust", segments=12))
    for sx in (-0.30, 0.0, 0.30):
        p.append(box((0.08, 0.49, 0.035), (sx, 0, 0.51), mat_name="MAT_Plywood", bevel=0.01, segs=1))
    p.append(box((0.86, 0.07, 0.06), (0, 0.21, 0.51), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((0.86, 0.07, 0.06), (0, -0.21, 0.51), mat_name="MAT_Steel", bevel=0.012, segs=1))
    # Petita bossa de viatge oblidada
    p.append(box((0.44, 0.30, 0.18), (-0.20, 0.02, 0.62), rot=(0, 0.1, 0), mat_name="MAT_MotelBlanket", bevel=0.04, segs=2))
    p.append(bar3((-0.38, 0.02, 0.70), (-0.02, 0.02, 0.70), 0.035, 0.035, "MAT_MotelVinyl", 0.01, "Nansa"))
    return finish_asset(p, "RB_MotelLuggageRack")


def rb_motel_radiator():
    p = []
    # Radiador de ferro colat sota la finestra, amb vàlvula i canonades.
    for i in range(12):
        x = -0.66 + float(i) * 0.12
        p.append(box((0.085, 0.16, 0.58), (x, 0, 0.42), mat_name="MAT_Iron", bevel=0.025, segs=2))
        p.append(box((0.11, 0.18, 0.07), (x, 0, 0.13), mat_name="MAT_Iron", bevel=0.015, segs=1))
    for z in (0.16, 0.68):
        p.append(cylinder(0.045, 1.44, (0, 0.02, z), (0, pi * 0.5, 0), "MAT_Rust", segments=14, bevel=0.01))
    p.append(cylinder(0.06, 0.16, (0.78, 0.02, 0.68), (0, pi * 0.5, 0), "MAT_Steel", segments=14))
    p.append(cylinder(0.07, 0.06, (0.86, 0.02, 0.68), (0, pi * 0.5, 0), "MAT_PaintRedFaded", segments=14))
    p.append(box((0.18, 0.06, 0.06), (0.86, 0.02, 0.74), rot=(0, 0, 0.4), mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    p.append(bar3((-0.76, 0.02, 0.16), (-0.84, 0.02, 0.0), 0.06, 0.06, "MAT_Rust", 0.012, "Canonada"))
    p.append(box((1.20, 0.20, 0.035), (0, 0, 0.02), mat_name="MAT_Rust", bevel=0.006, segs=1))
    return finish_asset(p, "RB_MotelRadiator")


def rb_motel_tv():
    p = []
    # Televisor de tub sobre taula baixa d'acer (habitacions i sala d'espera).
    for sx in (-0.30, 0.30):
        for sy in (-0.22, 0.22):
            p.append(box((0.04, 0.04, 0.46), (sx, sy, 0.23), mat_name="MAT_Steel", bevel=0.01, segs=1))
    for z in (0.12, 0.45):
        p.append(box((0.66, 0.48, 0.04), (0, 0, z), mat_name="MAT_Plywood" if z < 0.3 else "MAT_PaintedMetal",
                     bevel=0.012, segs=1))
    p.append(box((0.68, 0.46, 0.44), (0, 0, 0.70), mat_name="MAT_PaintedMetal", bevel=0.035, segs=2))
    p.append(box((0.56, 0.06, 0.34), (-0.02, -0.235, 0.71), mat_name="MAT_Charcoal", bevel=0.025, segs=2))
    p.append(box((0.48, 0.035, 0.28), (-0.02, -0.27, 0.71), mat_name="MAT_GlassWindow", bevel=0.015, segs=2))
    p.append(box((0.12, 0.035, 0.30), (0.27, -0.24, 0.71), mat_name="MAT_Charcoal", bevel=0.012, segs=1))
    for i in range(4):
        p.append(cylinder(0.022, 0.03, (0.27, -0.265, 0.57 + float(i) * 0.07), (pi * 0.5, 0, 0), "MAT_Chrome", segments=10))
    p.append(cylinder(0.02, 0.55, (-0.18, 0.05, 1.06), (0.35, 0.25, 0.0), "MAT_Chrome", segments=10))
    p.append(cylinder(0.02, 0.48, (0.16, 0.05, 1.06), (-0.30, -0.20, 0.0), "MAT_Chrome", segments=10))
    p.append(box((0.20, 0.14, 0.05), (0.42, -0.20, 0.47), mat_name="MAT_Paper", bevel=0.01, segs=1))
    p.append(box((0.22, 0.05, 0.05), (0.30, 0.0, 0.36), mat_name="MAT_PaintRedFaded", bevel=0.01, segs=1))
    return finish_asset(p, "RB_MotelTV")


def rb_motel_notice_board():
    p = []
    # Tauló d'anuncis de paret (origen al centre; cara decorada a -Y = Godot +Z).
    p.append(box((1.25, 0.06, 0.85), (0, -0.03, 0), mat_name="MAT_PaintedMetal", bevel=0.02, segs=1))
    p.append(box((1.13, 0.03, 0.73), (0, -0.065, 0), mat_name="MAT_Plywood", bevel=0.01, segs=1))
    p.append(box((1.13, 0.035, 0.06), (0, -0.08, 0.36), mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((1.13, 0.035, 0.06), (0, -0.08, -0.36), mat_name="MAT_Steel", bevel=0.012, segs=1))
    for x, z, w, h, r, m in [
        (-0.34, 0.16, 0.34, 0.42, 0.05, "MAT_Paper"), (0.10, 0.20, 0.28, 0.30, -0.06, "MAT_SignWhite"),
        (0.38, 0.05, 0.24, 0.34, 0.08, "MAT_PaintOchre"), (-0.28, -0.22, 0.30, 0.20, -0.04, "MAT_Paper"),
        (0.06, -0.18, 0.38, 0.24, 0.03, "MAT_SignWhite"), (0.40, -0.24, 0.20, 0.16, -0.08, "MAT_Paper"),
    ]:
        p.append(box((w, 0.012, h), (x, -0.086, z), rot=(0, r, 0), mat_name=m, bevel=0.004, segs=1))
        p.append(cylinder(0.018, 0.03, (x, -0.095, z + h * 0.36), (pi * 0.5, 0, 0), "MAT_Chrome", segments=8))
    for sx in (-0.55, 0.55):
        for sz in (-0.35, 0.35):
            p.append(cylinder(0.025, 0.03, (sx, -0.085, sz), (pi * 0.5, 0, 0), "MAT_Rust", segments=8))
    return finish_asset(p, "RB_MotelNoticeBoard")


# ===========================================================================
#  Registre i execució
# ===========================================================================
def rb_motel_wardrobe():
    p = []
    # Armari d'habitació de motel: estructura d'acer, portes de fusta i metall.
    W, D, H = 1.18, 0.58, 2.00
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.06, 0.06, 0.10), (sx * (W * 0.5 - 0.10), sy * (D * 0.5 - 0.09), 0.05),
                         mat_name="MAT_Steel", bevel=0.012, segs=1))
    p.append(box((W - 0.04, D - 0.02, 0.08), (0, 0, 0.14), mat_name="MAT_PaintedMetal", bevel=0.015, segs=1))
    body_z0 = 0.18
    body_h = H - 0.34
    p.append(box((W - 0.06, D - 0.04, body_h), (0, 0, body_z0 + body_h * 0.5),
                 mat_name="MAT_Plywood", bevel=0.02, segs=1))
    for sx in (-1, 1):
        p.append(box((0.035, D, body_h + 0.04), (sx * (W * 0.5 - 0.018), 0, body_z0 + body_h * 0.5),
                     mat_name="MAT_PaintedMetal", bevel=0.012, segs=1))
    top_z = body_z0 + body_h
    p.append(box((W + 0.02, D + 0.02, 0.06), (0, 0, top_z + 0.03),
                 mat_name="MAT_Steel", bevel=0.014, segs=1))
    p.append(box((W - 0.10, D - 0.09, 0.025), (0, 0, top_z + 0.072),
                 mat_name="MAT_Charcoal", bevel=0.006, segs=1))
    # Dues portes amb marc metàl·lic, plafó de fusta, reixeta i mirall brut
    yf = -D * 0.5 + 0.005
    door_w = (W - 0.16) * 0.5
    door_h = body_h - 0.10
    door_z = body_z0 + body_h * 0.5 + 0.005
    for i, cx in enumerate((-(W - 0.16) * 0.25, (W - 0.16) * 0.25)):
        p.append(box((door_w, 0.045, door_h), (cx, yf, door_z),
                     mat_name="MAT_PaintedMetal", bevel=0.018, segs=1))
        p.append(box((door_w - 0.10, 0.02, door_h - 0.14), (cx, yf - 0.032, door_z),
                     mat_name="MAT_Plywood", bevel=0.012, segs=1))
        # Reixeta de ventilació a la part alta
        for j in range(5):
            p.append(box((door_w - 0.16, 0.022, 0.028),
                         (cx, yf - 0.045, door_z + door_h * 0.5 - 0.16 - float(j) * 0.05),
                         mat_name="MAT_Steel", bevel=0.006, segs=1))
        # Mirall brut a la porta esquerra i full encartat a la dreta
        if i == 0:
            p.append(box((door_w - 0.18, 0.018, door_h * 0.45),
                         (cx, yf - 0.047, door_z + door_h * 0.26),
                         mat_name="MAT_GlassWindow", bevel=0.004, segs=1))
            p.append(box((door_w - 0.14, 0.014, 0.032),
                         (cx, yf - 0.055, door_z + door_h * 0.26 + door_h * 0.225),
                         mat_name="MAT_Steel", bevel=0.005, segs=1))
        else:
            p.append(box((0.15, 0.01, 0.19), (cx + 0.05, yf - 0.047, door_z + 0.02),
                         rot=(0, 0, radians(-4)), mat_name="MAT_Paper", bevel=0.003, segs=1))
            p.append(box((0.09, 0.012, 0.035), (cx + 0.05, yf - 0.052, door_z + 0.06),
                         mat_name="MAT_PaintRedFaded", bevel=0.003, segs=1))
        # Nansa cromada a la vora interior
        hx = cx + (door_w * 0.36 if i == 0 else -door_w * 0.36)
        p.append(box((0.028, 0.045, 0.22), (hx, yf - 0.065, door_z - 0.03),
                     mat_name="MAT_Chrome", bevel=0.008, segs=1))
        for hz in (-0.09, 0.09):
            p.append(cylinder(0.022, 0.03, (hx, yf - 0.05, door_z - 0.03 + hz), (pi * 0.5, 0, 0),
                              "MAT_Chrome", segments=10))
        # Frontisses
        outer = -1 if i == 0 else 1
        hx2 = cx + outer * (door_w * 0.5 + 0.012)
        for hz in (-door_h * 0.36, door_h * 0.36):
            p.append(cylinder(0.03, 0.11, (hx2, yf - 0.012, door_z + hz),
                              mat_name="MAT_Rust", segments=10))
    # Banda de desgast i rovell a la base
    p.append(box((W - 0.08, 0.02, 0.09), (0, yf - 0.005, body_z0 + 0.04),
                 mat_name="MAT_Rust", bevel=0.004, segs=1))
    return finish_asset(p, "RB_MotelWardrobe")


def rb_trash_bin():
    p = []
    # Paperera de carrer metàl·lica amb costelles, aro i bossa fosca.
    p.append(lathe([(0.0, 0.0), (0.27, 0.0), (0.29, 0.05), (0.315, 0.76),
                    (0.33, 0.82), (0.30, 0.85), (0.0, 0.85)],
                   mat_name="MAT_PaintTeal", segments=20))
    p.append(cylinder(0.30, 0.04, (0, 0, 0.028), mat_name="MAT_Rust", segments=20, bevel=0.01))
    p.append(torus(0.318, 0.026, (0, 0, 0.835), mat_name="MAT_Steel", major_seg=22, minor_seg=6))
    p.append(cylinder(0.285, 0.022, (0, 0, 0.855), mat_name="MAT_Charcoal", segments=20))
    p.append(sphere(0.19, (-0.02, 0.03, 0.87), mat_name="MAT_Charcoal",
                    scale=(1.12, 0.9, 0.38), segments=14, rings=7))
    for i in range(12):
        a = tau * float(i) / 12.0
        p.append(box((0.045, 0.026, 0.60), (cos(a) * 0.298, sin(a) * 0.298, 0.42),
                     rot=(0, 0, a), mat_name="MAT_Steel", bevel=0.006, segs=1))
    # Faixes de rovell i rètol frontal
    p.append(cylinder(0.317, 0.045, (0, 0, 0.16), mat_name="MAT_Rust", segments=20))
    p.append(box((0.30, 0.02, 0.13), (0, -0.305, 0.56), mat_name="MAT_SignWhite", bevel=0.005, segs=1))
    p.append(box((0.24, 0.022, 0.045), (0, -0.308, 0.59), mat_name="MAT_PaintOchre", bevel=0.004, segs=1))
    # Nanses laterals
    for sx in (-1, 1):
        p.append(box((0.04, 0.05, 0.24), (sx * 0.33, 0, 0.62), mat_name="MAT_Rust", bevel=0.01, segs=1))
    return finish_asset(p, "RB_TrashBin")


# --- Bosses d'escombraries realistes (malla paramètrica) --------------------
# Perfil radial (fracció del radi màxim) des del fons (zf=0) fins al coll
# estret on es lliga la bossa (zf=1). El coll queda a zf ~0,94.
_BAG_PROFILE = [
    (0.000, 0.000), (0.020, 0.480), (0.050, 0.760), (0.095, 0.920),
    (0.170, 1.000), (0.300, 1.055), (0.440, 1.025), (0.570, 0.955),
    (0.690, 0.860), (0.790, 0.700), (0.860, 0.520), (0.905, 0.340),
    (0.935, 0.200), (0.965, 0.150), (0.985, 0.120), (1.000, 0.000),
]


def _sstep(a, b, x):
    if b <= a:
        return 0.0 if x < a else 1.0
    t = (x - a) / (b - a)
    t = 0.0 if t < 0.0 else (1.0 if t > 1.0 else t)
    return t * t * (3.0 - 2.0 * t)


def _curve_at(pts, x):
    """Interpolació de Hermite (Catmull-Rom no uniforme) per a un perfil."""
    if x <= pts[0][0]:
        return pts[0][1]
    if x >= pts[-1][0]:
        return pts[-1][1]
    for i in range(len(pts) - 1):
        x0, y0 = pts[i]
        x1, y1 = pts[i + 1]
        if x0 <= x <= x1:
            h = x1 - x0
            t = (x - x0) / h
            m0 = (y1 - y0) / h if i == 0 else (y1 - pts[i - 1][1]) / (x1 - pts[i - 1][0])
            m1 = (y1 - y0) / h if i + 2 >= len(pts) else (pts[i + 2][1] - y0) / (pts[i + 2][0] - x0)
            t2 = t * t
            t3 = t2 * t
            return ((2.0 * t3 - 3.0 * t2 + 1.0) * y0 + (t3 - 2.0 * t2 + t) * h * m0
                    + (-2.0 * t3 + 3.0 * t2) * y1 + (t3 - t2) * h * m1)
    return pts[-1][1]


def _cr_point(pts, t):
    """Catmull-Rom uniforme per a una llista de Vector (corba de l'orella)."""
    n = len(pts) - 1
    s = max(0.0, min(1.0, t)) * float(n)
    i = min(int(s), n - 1)
    u = s - float(i)
    p0 = pts[max(i - 1, 0)]
    p1 = pts[i]
    p2 = pts[i + 1]
    p3 = pts[min(i + 2, n)]
    u2 = u * u
    u3 = u2 * u
    return 0.5 * ((p1 * 2.0) + (p2 - p0) * u + (p0 * 2.0 - p1 * 5.0 + p2 * 4.0 - p3) * u2
                  + (p1 * 3.0 - p0 - p2 * 3.0 + p3) * u3)


def _cr_scalar(vals, t):
    n = len(vals) - 1
    s = max(0.0, min(1.0, t)) * float(n)
    i = min(int(s), n - 1)
    u = s - float(i)
    v0 = vals[max(i - 1, 0)]
    v1 = vals[i]
    v2 = vals[i + 1]
    v3 = vals[min(i + 2, n)]
    u2 = u * u
    u3 = u2 * u
    return 0.5 * ((v1 * 2.0) + (v2 - v0) * u + (v0 * 2.0 - v1 * 5.0 + v2 * 4.0 - v3) * u2
                  + (v1 * 3.0 - v0 - v2 * 3.0 + v3) * u3)


def _solidify(obj, thickness):
    L._set_active(obj)
    md = obj.modifiers.new("Gruix", "SOLIDIFY")
    md.thickness = thickness
    md.offset = -1.0
    L._apply_mods(obj)


def _bag_body_part(name, mat_name, seed, R, H, sx, sy, lean):
    """Cos de bossa: sac irregular amb plecs de tensió cap al nus i base xafada."""
    N = 48
    M = 34
    n_pleats = 7 + int(abs(seed * 3.0) % 3)
    ph2 = seed * 1.7
    ph3 = seed * 2.9
    sway_x = 0.028 * sin(seed * 4.1)
    sway_y = 0.022 * cos(seed * 3.3)
    a2 = 0.090 + 0.030 * sin(seed * 1.9)
    a3 = 0.060 + 0.025 * cos(seed * 2.7)
    offx = lean[0]
    offy = lean[1]
    verts = [(0.0, 0.0, 0.0)]
    rings = []
    for j in range(1, M):
        zf = float(j) / float(M)
        f = max(0.0, _curve_at(_BAG_PROFILE, zf))
        env_body = (sin(pi * min(1.0, zf / 0.94)) ** 0.58) if zf < 0.94 else 0.0
        # Els plecs de tensió només dominen la meitat alta, cap al nus.
        tie_env = _sstep(0.54, 0.84, zf) * (1.0 - _sstep(0.945, 1.0, zf))
        base_env = _sstep(0.012, 0.06, zf) * (1.0 - _sstep(0.10, 0.28, zf))
        sag_env = _sstep(0.12, 0.30, zf) * (1.0 - _sstep(0.55, 0.80, zf))
        lx = offx * (zf ** 1.7) + sway_x * sin(pi * zf)
        ly = offy * (zf ** 1.7) + sway_y * sin(pi * zf)
        ring = []
        for i in range(N):
            th = tau * float(i) / float(N)
            ct, st = cos(th), sin(th)
            # Forma asimètrica del contingut (bonys grans)
            bulge = (a2 * sin(2.0 * th + ph2 + 0.9 * sin(zf * 3.0 + seed))
                     + a3 * sin(3.0 * th - ph3 + zf * 1.5)
                     + 0.030 * sin(5.0 * th + seed * 2.1 + zf * 2.0))
            p = Vector((ct * 1.3 + seed * 3.1, st * 1.3 - seed * 1.9, zf * 2.2 + seed * 1.3))
            lump = (mnoise.noise(p) * 0.115
                    + mnoise.noise(p * 2.3 + Vector((4.7, -2.1, 8.3))) * 0.038)
            # Estripaments i arrugues fines de plàstic (soroll estirat)
            p2 = Vector((ct * 4.1 + seed * 2.4, st * 4.1 - seed * 0.8, zf * 1.7 + seed * 2.6))
            wr = mnoise.noise(p2) * 0.060
            # Plecs arrodonits de costura/compressions horitzontals
            q2 = Vector((ct * 1.15 + seed, st * 1.15 - seed * 0.7,
                         zf * 7.2 + 0.55 * sin(2.0 * th + seed)))
            fold_h = mnoise.noise(q2)
            # Xarxa de crestes vives (arestes de plegar el plàstic)
            q3 = Vector((ct * 2.3 + seed * 1.3, st * 2.3 - seed * 2.2, zf * 3.3 + seed))
            cr = max(0.0, 1.0 - abs(mnoise.noise(q3))) ** 2.4
            q4 = Vector((ct * 3.1 + seed * 2.2, st * 3.1 + seed * 0.4, zf * 5.0 + seed * 1.7))
            cr2 = max(0.0, 1.0 - abs(mnoise.noise(q4))) ** 2.0
            # Plecs de tensió cap al nus: crestes amples i valls estretes
            fold_mask = 0.50 + 0.50 * (0.5 + 0.5 * sin(2.0 * th + seed * 1.9 + 0.6 * sin(3.0 * th)))
            fold_phase = (n_pleats * th + 1.6 * sin(2.0 * th + seed)
                          + 0.9 * sin(3.0 * th - seed * 1.4)
                          + 1.2 * sin(zf * 4.5 + seed))
            crest = (abs(sin(fold_phase)) ** 0.72
                     + 0.32 * abs(sin(fold_phase * 2.1 + 0.8 + seed)) ** 0.9)
            fold = crest - 0.72
            r = R * f * (1.0 + env_body * (
                bulge + lump + wr + 0.040 * fold_h + 0.125 * (cr - 0.22)
                + 0.075 * (cr2 - 0.24)))
            r += R * 0.090 * fold * fold_mask * tie_env
            base_wave = sin(zf * 58.0 + 2.4 * cos(th - seed) + seed * 3.7 + 0.7 * sin(3.0 * th))
            r += R * 0.034 * base_wave * base_env
            r += R * 0.014 * sin(zf * 23.0 + 1.6 * sin(2.0 * th + seed)) * sag_env
            if r < 0.0:
                r = 0.0
            ring.append(len(verts))
            verts.append((lx + r * sx * ct, ly + r * sy * st, H * zf))
        rings.append(ring)
    top = len(verts)
    verts.append((offx, offy, H))
    faces = []
    r0 = rings[0]
    for i in range(N):
        faces.append((0, r0[(i + 1) % N], r0[i]))
    for j in range(len(rings) - 1):
        a = rings[j]
        b = rings[j + 1]
        for i in range(N):
            i2 = (i + 1) % N
            faces.append((a[i], a[i2], b[i2], b[i]))
    rl = rings[-1]
    for i in range(N):
        faces.append((rl[i], rl[(i + 1) % N], top))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    L._shade(obj, 62.0)
    L._assign(obj, mat_name)
    return obj


def _bag_collar_part(name, mat_name, seed, R, H, sx, sy, lean, n_pl, phase):
    """Faldilla arrugada de plàstic per sobre del nus, amb plecs suaus i caiguts."""
    N = 36
    M = 4
    cx = lean[0]
    cy = lean[1]
    tilt_dir = seed * 1.3
    verts = []
    for j in range(M + 1):
        v = float(j) / float(M)
        spread = 1.0 - (1.0 - v) ** 1.85
        for i in range(N):
            th = tau * float(i) / float(N)
            pleat = (sin(n_pl * th + phase)
                     + 0.34 * sin((n_pl + 3) * th + phase * 1.7 + 1.1)
                     + 0.18 * sin((n_pl * 2 - 1) * th - phase * 0.8))
            pv = max(-1.0, min(1.0, pleat * 0.62))
            lobe = 0.5 + 0.5 * pv
            # Plecs suaus que s'obren cap enfora com una tulipa, amb la vora ondulada
            r = R * (0.160 + (0.150 + 0.062 * lobe) * spread
                     * (1.0 + 0.070 * sin(2.0 * th + seed)
                        + 0.040 * sin(3.0 * th - seed * 1.4))
                     + 0.008 * sin(n_pl * 3.0 * th + phase) * spread)
            droop = 1.0 - 0.11 * (0.5 + 0.5 * sin(th - tilt_dir)) * spread
            z = H * (0.918 + (0.070 + 0.035 * lobe) * (v ** 1.05) * droop
                     * (1.0 + 0.030 * sin(2.0 * th + seed * 0.7)))
            verts.append((cx + r * sx * cos(th), cy + r * sy * sin(th), z))
    faces = []
    for j in range(M):
        a = j * N
        b = (j + 1) * N
        for i in range(N):
            i2 = (i + 1) % N
            faces.append((a + i, a + i2, b + i2, b + i))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    _solidify(obj, 0.006)
    L._shade(obj, 76.0)
    L._assign(obj, mat_name)
    return obj


def _bag_ear_part(name, mat_name, pts, widths, thickness, twist, seed):
    """Nansa/orella de la bossa: cinta de plàstic ondulada i girada."""
    samples = 10
    sides = 6
    raw = [_cr_point(pts, float(k) / float(samples)) for k in range(samples + 1)]
    tangents = []
    for k in range(samples + 1):
        a = raw[max(k - 1, 0)]
        b = raw[min(k + 1, samples)]
        d = b - a
        tangents.append(d.normalized() if d.length > 1e-6 else Vector((0.0, 0.0, 1.0)))
    prev_n = Vector((0.0, 1.0, 0.0))
    if abs(tangents[0].dot(prev_n)) > 0.9:
        prev_n = Vector((1.0, 0.0, 0.0))
    verts = []
    rings = []
    for k in range(samples + 1):
        t = float(k) / float(samples)
        p = raw[k]
        tg = tangents[k]
        nv = prev_n - tg * prev_n.dot(tg)
        if nv.length < 1e-5:
            nv = Vector((1.0, 0.0, 0.0)) - tg * tg.x
        nv.normalize()
        prev_n = nv
        b = tg.cross(nv).normalized()
        tw = _cr_scalar(twist, t) + 0.32 * sin(t * 5.0 + seed)
        wdir = nv * cos(tw) + b * sin(tw)
        hdir = tg.cross(wdir).normalized()
        wob = 1.0 + 0.09 * sin(t * 7.5 + seed) + 0.045 * sin(t * 14.0 + seed * 2.3)
        hw = max(0.004, _cr_scalar(widths, t) * 0.5 * wob)
        ht = thickness * 0.5
        edge_wave = 0.007 * sin(t * 10.5 + seed) + 0.004 * sin(t * 21.0)
        ring = []
        for s in range(sides):
            a = tau * float(s) / float(sides)
            # secció aplanada amb vores lleugerament arrodonides
            cx = cos(a)
            sy = sin(a) * (0.68 + 0.32 * abs(cx))
            # ondulació de la cinta al llarg del seu ample
            crease = (0.0030 * sin(cx * pi * 1.5 + seed) * wob
                      + 0.012 * (cx * cx - 0.35) * sin(t * 6.5 + seed * 1.3))
            wp = p + wdir * (hw * cx + edge_wave * abs(cx)) + hdir * (ht * sy + crease)
            ring.append(len(verts))
            verts.append((wp.x, wp.y, wp.z))
        rings.append(ring)
    faces = []
    for k in range(samples):
        a = rings[k]
        b = rings[k + 1]
        for s in range(sides):
            s2 = (s + 1) % sides
            faces.append((a[s], a[s2], b[s2], b[s]))
    c0 = len(verts)
    verts.append((raw[0].x, raw[0].y, raw[0].z))
    c1 = len(verts)
    verts.append((raw[-1].x, raw[-1].y, raw[-1].z))
    for s in range(sides):
        s2 = (s + 1) % sides
        faces.append((c0, rings[0][s2], rings[0][s]))
        faces.append((c1, rings[-1][s], rings[-1][s2]))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    L._shade(obj, 78.0)
    L._assign(obj, mat_name)
    return obj


def _make_bag(name, mat_name, seed, R, H, sx=1.0, sy=1.0, lean=(0.0, 0.0),
              ear_yaw=0.0, ear_len=1.0, loc=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0),
              flatten=False):
    """Construeix una bossa lligada completa (cos, faldilla, nus i orelles)."""
    parts = []
    parts.append(_bag_body_part(name + "_Cos", mat_name, seed, R, H, sx, sy, lean))
    n_pl = 6 + int(abs(seed * 3.0) % 3)
    parts.append(_bag_collar_part(name + "_Faldilla", mat_name, seed, R, H, sx, sy,
                                  lean, n_pl, seed * 2.2))
    # Nus: doble volta irregular de plàstic al coll de la bossa
    lx, ly = lean
    knot_z = H * 0.94
    t1 = torus(R * 0.205, 0.015, (lx, ly, knot_z), rot=(0.10, -0.08, seed * 1.7),
               mat_name=mat_name, major_seg=14, minor_seg=4)
    t1.scale = (1.0, 1.0, 0.72)
    parts.append(t1)
    t2 = torus(R * 0.215, 0.011, (lx, ly, knot_z + 0.012),
               rot=(-0.42, 0.30, seed * 2.3), mat_name=mat_name,
               major_seg=14, minor_seg=4)
    t2.scale = (1.0, 1.0, 0.70)
    parts.append(t2)
    ka = ear_yaw + 0.5 + seed
    kb = Vector((lx + cos(ka) * 0.03, ly + sin(ka) * 0.03, knot_z + 0.022))
    parts.append(sphere(0.036, kb, mat_name=mat_name, scale=(1.15, 1.0, 0.86),
                        segments=8, rings=5, name=name + "_Nus"))
    # Dues orelles de plàstic, una més llarga i doblegada que l'altra
    ca, sa = cos(ear_yaw), sin(ear_yaw)
    sz = R / 0.29

    def place(x, y, z):
        return Vector((kb.x + x * ca - y * sa, kb.y + x * sa + y * ca, kb.z + z))

    L1 = ear_len
    pts_a = [
        place(0.0, 0.0, -0.015 * sz),
        place(0.035 * sz * L1, -0.020 * sz, 0.065 * sz * L1),
        place(0.095 * sz * L1, -0.045 * sz, 0.115 * sz * L1),
        place(0.155 * sz * L1, -0.060 * sz, 0.125 * sz * L1),
        place(0.200 * sz * L1, -0.040 * sz, 0.082 * sz * L1),
    ]
    pts_b = [
        place(0.0, 0.0, -0.015 * sz),
        place(-0.030 * sz, 0.032 * sz, 0.055 * sz),
        place(-0.090 * sz, 0.068 * sz, 0.092 * sz * (0.8 + 0.2 * L1)),
        place(-0.150 * sz, 0.090 * sz, 0.070 * sz * L1),
        place(-0.175 * sz, 0.115 * sz, 0.015 * sz),
    ]
    parts.append(_bag_ear_part(name + "_OrellaA", mat_name, pts_a,
                               [0.042 * sz, 0.075 * sz, 0.095 * sz, 0.084 * sz, 0.042 * sz],
                               0.010 * sz, [0.0, 0.35, 1.25], seed))
    parts.append(_bag_ear_part(name + "_OrellaB", mat_name, pts_b,
                               [0.038 * sz, 0.068 * sz, 0.088 * sz, 0.072 * sz, 0.036 * sz],
                               0.009 * sz, [0.0, -0.45, -1.05], seed + 1.7))
    obj = join(parts, name, apply_transforms=True)
    L._set_active(obj)
    obj.location = loc
    obj.rotation_euler = rot
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if flatten:
        # Bossa ajaguda: el pes aplana la part baixa contra el terra.
        minz = min(v.co.z for v in obj.data.vertices)
        for v in obj.data.vertices:
            v.co.z = v.co.z - minz - 0.022
            if v.co.z < 0.004:
                v.co.z = 0.004
        obj.data.update()
    return obj


def _trash_can_part(loc, yaw, seed):
    """Llauna esclafada de refresc, tombada a terra."""
    mat_body = "MAT_SignWhite"
    mat_band = "MAT_PaintRedFaded"
    N = 20
    M = 10
    Lc = 0.118
    verts = []
    rings = []
    for j in range(M + 1):
        t = float(j) / float(M)
        z = t * Lc
        if t < 0.08:
            base_r = 0.031
        elif t < 0.16:
            base_r = 0.033
        elif t < 0.80:
            base_r = 0.033
        elif t < 0.92:
            base_r = 0.033 - (t - 0.80) / 0.12 * 0.009
        else:
            base_r = 0.024
        crush = _sstep(0.20, 0.42, t) * (1.0 - _sstep(0.62, 0.86, t))
        ring = []
        for i in range(N):
            th = tau * float(i) / float(N)
            dents = (0.20 * sin(2.0 * th + seed * 1.3)
                     + 0.12 * sin(3.0 * th - seed * 2.1 + t * 4.0)
                     + 0.10 * sin(th + seed))
            rr = max(0.008, base_r * (1.0 + crush * dents))
            vx = rr * cos(th)
            vy = rr * sin(th) * (1.0 - 0.35 * crush)
            ring.append(len(verts))
            verts.append((vx, vy, z))
        rings.append(ring)
    faces = []
    for j in range(M):
        a = rings[j]
        b = rings[j + 1]
        for i in range(N):
            i2 = (i + 1) % N
            faces.append((a[i], a[i2], b[i2], b[i]))
    cb = len(verts)
    verts.append((0.0, 0.0, 0.0))
    ct = len(verts)
    verts.append((0.0, 0.0, Lc))
    for i in range(N):
        i2 = (i + 1) % N
        faces.append((cb, rings[0][i2], rings[0][i]))
        faces.append((ct, rings[-1][i], rings[-1][i2]))
    me = bpy.data.meshes.new("Llauna")
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Llauna", me)
    L.ensure_collection().objects.link(obj)
    # Banda de pintura gravada a la part central
    band = cylinder(0.0333, 0.046, (0, 0, 0.061), mat_name=mat_band, segments=18)
    L._shade(obj, 60.0)
    L._assign(obj, mat_body)
    mat = Matrix.Translation(Vector(loc)) @ Euler((radians(78.0), 0.0, yaw), "XYZ").to_matrix().to_4x4()
    obj.matrix_world = mat
    band.matrix_world = mat @ Matrix.Translation(Vector((0.0, 0.0, 0.061)))
    return [obj, band]


def _paper_scrap_part(name, loc, rot, seed, w=0.20, d=0.15):
    """Full de paper arrugat i estripat a terra."""
    nx, ny = 7, 5
    verts = []
    for j in range(ny + 1):
        for i in range(nx + 1):
            u = float(i) / float(nx)
            v = float(j) / float(ny)
            x = (u - 0.5) * w
            y = (v - 0.5) * d
            if i == 0 or i == nx:
                x += 0.006 * sin(v * 11.0 + seed)
            if j == ny:
                y += 0.004 * sin(u * 9.0 + seed * 1.4)
            z = 0.006 + 0.010 * sin(u * 5.2 + seed) * sin(v * 4.1 + seed * 0.7)
            curl = max(0.0, abs(u - 0.5) * 2.0 - 0.4)
            z += 0.028 * curl * curl
            verts.append((x, y, max(0.002, z)))
    faces = []
    for j in range(ny):
        for i in range(nx):
            if i >= nx - 1 and j >= ny - 1:
                continue
            a = j * (nx + 1) + i
            b = a + 1
            c = a + nx + 1
            dd = c + 1
            faces.append((a, b, dd))
            faces.append((a, dd, c))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    _solidify(obj, 0.0016)
    obj.rotation_euler = rot
    obj.location = loc
    L._shade(obj, 55.0)
    L._assign(obj, "MAT_Paper")
    return obj


# Escala final de la pila perquè l'empremta quedi dins l'àmbit dels 1,1 m
# (com el model antic) tot mantenint l'alçada de les bosses.
_TRASH_PILE_SCALE = (0.865, 0.865, 0.95)


def rb_trash_bag():
    p = []
    # Tres bosses d'escombraries negres diferents: una de gran al darrere,
    # una de més petita recolzada al davant i una de grisa ajaguda al costat.
    big = _make_bag("BossaGran", "MAT_TrashBagBlack", 0.7, 0.292, 0.565,
                    sx=1.03, sy=0.97, lean=(-0.045, 0.02), ear_yaw=0.55,
                    ear_len=1.0, loc=(-0.22, 0.02, 0.0), rot=(0.0, 0.0, radians(15.0)))
    p.append(big)
    small = _make_bag("BossaMitjana", "MAT_TrashBagGreen", 2.4, 0.235, 0.475,
                      sx=1.02, sy=0.96, lean=(0.035, -0.02), ear_yaw=-0.65,
                      ear_len=0.90, loc=(0.10, -0.12, 0.0), rot=(0.0, 0.0, radians(-25.0)))
    p.append(small)
    lying = _make_bag("BossaAjaguda", "MAT_TrashBagDusty", 4.1, 0.215, 0.42,
                      sx=1.0, sy=0.95, lean=(0.02, 0.01), ear_yaw=1.1,
                      ear_len=0.80, loc=(0.08, 0.25, 0.0),
                      rot=(radians(82.0), 0.0, radians(70.0)), flatten=True)
    p.append(lying)
    # Restes de brossa al costat de la pila
    can = _trash_can_part((-0.46, -0.22, 0.034), radians(35.0), 1.3)
    p.extend(can)
    p.append(_paper_scrap_part("PaperEscampat", (0.36, -0.25, 0.003),
                               (0.0, 0.0, radians(38.0)), 2.1))
    obj = join(p, "RB_TrashBag", apply_transforms=True)
    # Centra la pila a l'origen XY, aplica l'escala final i deixa la base a Z=0.
    sx, sy, sz = _TRASH_PILE_SCALE
    xs = [v.co.x * sx for v in obj.data.vertices]
    ys = [v.co.y * sy for v in obj.data.vertices]
    zs = [v.co.z * sz for v in obj.data.vertices]
    dx = (min(xs) + max(xs)) * 0.5
    dy = (min(ys) + max(ys)) * 0.5
    dz = min(zs)
    for v, x, y, z in zip(obj.data.vertices, xs, ys, zs):
        v.co.x = x - dx
        v.co.y = y - dy
        v.co.z = z - dz
    obj.data.update()
    L.export_asset(obj, "RB_TrashBag")
    return obj


BUILDERS = [
    ("RB_Church", rb_church),
    ("RB_TownHall", rb_town_hall),
    ("RB_TownHallFlag", rb_town_hall_flag),
    ("RB_HouseBlock2F", rb_house_2f),
    ("RB_HouseBlock1F", rb_house_1f),
    ("RB_FactoryHall", rb_factory_hall),
    ("RB_FactoryHallRuined", rb_factory_hall_ruined),
    ("RB_Chimney", rb_chimney),
    ("RB_GasCanopy", rb_gas_canopy),
    ("RB_FuelPump", rb_fuel_pump),
    ("RB_GasShop", rb_gas_shop),
    ("RB_GasTotem", rb_gas_totem),
    ("RB_MotelBlock", rb_motel_block),
    ("RB_MotelSign", rb_motel_sign),
    ("RB_EmptyPool", rb_empty_pool),
    ("RB_PlazaFountain", rb_plaza_fountain),
    ("RB_WelcomeSign", rb_welcome_sign),
    ("RB_StreetLamp", rb_street_lamp),
    ("RB_PowerPole", rb_power_pole),
    ("RB_Bench", rb_bench),
    ("RB_BusStop", rb_bus_stop),
    ("RB_Dumpster", rb_dumpster),
    ("RB_CarSedan", rb_car_sedan),
    ("RB_CarWreck", rb_car_wreck),
    ("RB_DeadTree", rb_dead_tree),
    ("RB_Barrel", rb_barrel),
    ("RB_Crate", rb_crate),
    ("RB_Container", rb_container),
    ("RB_RubblePile", rb_rubble_pile),
    ("RB_MarketStall", rb_market_stall),
    ("RB_MotelReceptionDesk", rb_motel_reception_desk),
    ("RB_MotelKeyBoard", rb_motel_key_board),
    ("RB_MotelSofa", rb_motel_sofa),
    ("RB_MotelArmchair", rb_motel_armchair),
    ("RB_MotelCoffeeTable", rb_motel_coffee_table),
    ("RB_MotelLuggageCart", rb_motel_luggage_cart),
    ("RB_MotelIceMachine", rb_motel_ice_machine),
    ("RB_MotelPlant", rb_motel_plant),
    ("RB_MotelBed", rb_motel_bed),
    ("RB_MotelNightstand", rb_motel_nightstand),
    ("RB_MotelDesk", rb_motel_desk),
    ("RB_MotelWindow", rb_motel_window),
    ("RB_MotelPainting", rb_motel_painting),
    ("RB_MotelCeilingLamp", rb_motel_ceiling_lamp),
    ("RB_MotelWallSconce", rb_motel_wall_sconce),
    # Segona passada: desgast, reparacions, mercat i extras del Motel
    ("RB_DampPatch", rb_damp_patch),
    ("RB_PeelPaintTeal", rb_peel_paint_teal),
    ("RB_PeelPaintOchre", rb_peel_paint_ochre),
    ("RB_RepairPlate", rb_repair_plate),
    ("RB_RepairMortar", rb_repair_mortar),
    ("RB_MarketShelf", rb_market_shelf),
    ("RB_ProduceCrate", rb_produce_crate),
    ("RB_MotelLuggageRack", rb_motel_luggage_rack),
    ("RB_MotelRadiator", rb_motel_radiator),
    ("RB_MotelTV", rb_motel_tv),
    ("RB_MotelNoticeBoard", rb_motel_notice_board),
    ("RB_MotelWardrobe", rb_motel_wardrobe),
    ("RB_TrashBin", rb_trash_bin),
    ("RB_TrashBag", rb_trash_bag),
]


def run(restart=True, only=None):
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    wanted = set(only or [])
    objs = []
    for name, fn in BUILDERS:
        if wanted and name not in wanted:
            continue
        print("=== BUILD", name)
        objs.append(fn())
    return objs


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    run(only=args if args else None)
