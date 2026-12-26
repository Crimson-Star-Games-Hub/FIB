"""Kit de la casa ranchera de Paco (auster / rural, afores d'El Raso).

Geometria procedural pròpia feta amb els ajudants compartits del projecte
(`mansion_builder_lib`, `brutalist_asset_lib` i `ranch_build_lib`). Els
materials `MAT_*` es resolen a Godot amb `RanchMaterialLibrary` /
`HeroMaterialLibrary` (PBR + `hero_pbr.gdshader`). Els fronts miren cap a -Y de
Blender (Godot +Z).

Inclou:
  - arquitectura i estris del ranxo: casa, cobert, parada, tanques, porta,
    bassa, bala de palla, molí de vent (torre + rodet) i espantaocells;
  - 4 parcel·les de cultiu (tomàquet, col, blat de moro i blat);
  - 8 fruites i verdures soltes per a la parada i les cistelles (tomàquet,
    col, enciam, blat de moro, pastanaga, pebrot, poma i carbassa).

Execució:
    blender --background --factory-startup --python-expr "import sys; sys.path.insert(0, r'F:\\FIB\\fib\\assets\\models\\ranch_austere_source'); import build_ranch_assets as B; B.run(True)"
o des de Blender:
    exec(open(r"...\\build_ranch_assets.py", encoding="utf-8").read(), globals())
    objs = run(True)
"""
import os
import sys
import random
from math import radians, sin, cos, atan2, sqrt, pi, tau

from mathutils import Vector, Quaternion

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)
MODELS_ROOT = os.path.normpath(os.path.join(HERE, ".."))
if os.path.join(MODELS_ROOT, "mansion_hero_source") not in sys.path:
    sys.path.insert(0, os.path.join(MODELS_ROOT, "mansion_hero_source"))
if os.path.join(MODELS_ROOT, "brutalist_source_common") not in sys.path:
    sys.path.insert(0, os.path.join(MODELS_ROOT, "brutalist_source_common"))

import mansion_builder_lib as L
import brutalist_asset_lib as B
import ranch_build_lib as RB
from ranch_build_lib import (
    PLASTER, ROOF, SOIL, HAY, LEAF, LEAF_L, FRUIT, CORN, WHEAT, WATER, AWNING,
    PUMP, WOOD, WOOD_B, WOOD_D, CORR, RUST, STEEL, IRON, CONC, CONC_D, BRICK,
    GLASS, GLASS_D, CREAM, ROPE, LINEN, CLOTH_D, DARK, LAMP,
    P_TOMATO, P_APPLE, P_MELON, P_MELON_STRIPE, P_CARROT, P_PEPPER, P_CABBAGE,
    P_LETTUCE, P_CORN, P_HUSK, P_CHEESE,
    setup_materials, finish_ground, finish_centered, finish_at_origin, beam,
    rod, plank, rbox, make_mesh, curved_leaf, wrapped_leaf, lathe_lobed,
    lathe_striped, curved_tube, cloth_grid, stone_cluster,
)
from ranch_house_parts import (
    ra_ranch_house, ra_house_wall, ra_house_window_shutter, ra_house_door,
    ra_house_roof, ra_house_chimney, _rotate_about,
)
from ranch_shack_builder import ra_ranch_shack

# Àlies fetes servir en aquest fitxer.
from ranch_build_lib import L as LIB_L


# ===========================================================================
#  Ajudants addicionals
# ===========================================================================

def nail(parts, p, mat=IRON, r=0.012, h=0.03, axis=(0, 0, 1), name="Clau"):
    a = Vector(axis).normalized()
    p0 = Vector(p) - a * h * 0.5
    return rod(p0, p0 + a * h, r, mat, 6, name)


def cleat(parts, p0, p1, w=0.10, d=0.06, mat=WOOD, name="Travesser"):
    return beam(p0, p1, w, d, mat, 0.01, name)


def leaf_cluster(parts, base, count, length, width, seed=0, mat=LEAF,
                 mat2=LEAF_L, spread=0.8, lift=0.6, name="LeafCluster"):
    rng = random.Random(seed)
    bx, by, bz = base
    for i in range(count):
        a = tau * float(i) / float(count) + rng.uniform(-0.18, 0.18)
        d = Vector((cos(a), sin(a), lift + rng.uniform(-0.15, 0.18)))
        l = length * rng.uniform(0.82, 1.12)
        w = width * rng.uniform(0.82, 1.12)
        curved_leaf(parts, (bx + cos(a) * 0.02, by + sin(a) * 0.02, bz),
                    d, l, w, mat if i % 2 == 0 else mat2,
                    bend=rng.uniform(0.05, 0.11), droop=rng.uniform(0.08, 0.16),
                    roll=rng.uniform(-0.25, 0.25), name=name)


def tomato_fruit(parts, center, radius, lobes=5, mat=P_TOMATO, name="Tomàquet",
                 calyx=True, segs=14):
    r = radius
    profile = [
        (r * 0.26, r * 0.10), (r * 0.68, r * 0.34), (r * 0.94, r * 0.68),
        (r * 1.00, r * 1.02), (r * 0.92, r * 1.38), (r * 0.70, r * 1.68),
        (r * 0.38, r * 1.86),
    ]
    lathe_lobed(parts, profile, mat, segs=segs, lobes=lobes, lobe_depth=0.045,
                top_center_z=r * 1.78, center=center, name=name)
    if calyx:
        cx, cy, cz = center
        phase = (cx * 3.7 + cy * 2.3) % tau
        for k in range(5):
            a = tau * k / 5.0 + phase
            d = Vector((cos(a), sin(a), -0.22))
            curved_leaf(parts, (cx + cos(a) * r * 0.10, cy + sin(a) * r * 0.10,
                                cz + r * 1.80),
                        d, r * 0.75, r * 0.34, LEAF if k % 2 == 0 else LEAF_L,
                        bend=0.012, droop=0.025, thickness=r * 0.035,
                        name="CalzeTomàquet")
        curved_tube(parts, [(cx, cy, cz + r * 1.80),
                            (cx + r * 0.06, cy, cz + r * 2.12),
                            (cx + r * 0.14, cy + r * 0.02, cz + r * 2.36)],
                    [r * 0.13, r * 0.10, r * 0.07], LEAF_L, segs=6,
                    name="TijaTomàquet")


def cheese_wheel(parts, center, radius, height, mat=P_CHEESE, seed=0, name="Formatge"):
    cx, cy, cz = center
    # Perfil arrodonit de formatge curat amb crosta.
    profile = [
        (radius * 0.90, cz), (radius * 0.99, cz + height * 0.10),
        (radius, cz + height * 0.50), (radius * 0.98, cz + height * 0.88),
        (radius * 0.88, cz + height),
    ]
    lathe_lobed(parts, profile, mat, segs=18, center=(cx, cy, 0.0),
                lobes=0, top_center_z=cz + height, bottom_center_z=cz,
                name=name)
    # Solc de la crosta i una esquerda
    rng = random.Random(seed)
    for k in range(2):
        a = rng.uniform(0, tau)
        px = cx + cos(a) * radius * 0.96
        py = cy + sin(a) * radius * 0.96
        parts.append(L.box((0.012, radius * 0.42, height * 0.42),
                           (px, py, cz + height * (0.38 + 0.22 * k)),
                           (0.0, 0.0, a + pi * 0.5), P_CHEESE, 0.004, 1, 30.0,
                           "SolcFormatge"))


# ===========================================================================
#  2. Cobert obert (eines, prestatges, sacs, barril i llanterna)
# ===========================================================================

def ra_ranch_barn():
    p = []
    w, d = 5.8, 4.0
    rng = random.Random(211)
    # Solera de formigó amb junta i algun bassal.
    p.append(rbox((w + 0.25, d + 0.25, 0.10), (0.0, 0.0, 0.05), CONC, bevel=0.02, name="Solera"))
    for k in range(3):
        p.append(L.box((0.025, d + 0.1, 0.006), (-1.3 + k * 1.3, 0.0, 0.103),
                       (0.0, 0.0, 0.0), CONC_D, 0.0, 1, 30.0, "JuntaSolera"))
    # Paret del darrere de taulons verticals amb travessers.
    boards = 9
    for i in range(boards):
        bx = -2.62 + 5.24 * float(i) / float(boards - 1)
        bw = 0.56 + rng.uniform(-0.03, 0.03)
        bh = 2.45 + rng.uniform(-0.03, 0.03)
        p.append(rbox((bw, 0.095, bh), (bx, 1.86 + rng.uniform(-0.012, 0.012), 0.11 + bh * 0.5),
                      WOOD_B if i % 3 else WOOD, (0.0, rng.uniform(-0.012, 0.012), 0.0),
                      bevel=0.012, name="TaulaDarrere"))
    p.append(rbox((5.55, 0.08, 0.14), (0.0, 1.76, 0.55), WOOD_D, bevel=0.014, name="TravesserDarrere"))
    p.append(rbox((5.55, 0.08, 0.14), (0.0, 1.76, 2.10), WOOD_D, bevel=0.014, name="TravesserDarrereAlt"))
    # Tancaments laterals baixos de taulons verticals.
    for sx in (-2.76, 2.76):
        for i in range(6):
            by = -1.55 + 3.15 * float(i) / 5.0
            p.append(rbox((0.095, 0.56, 1.12 + rng.uniform(-0.04, 0.04)),
                          (sx, by, 0.64), WOOD_B if i % 2 == 0 else WOOD,
                          (rng.uniform(-0.015, 0.015), 0.0, 0.0), bevel=0.012, name="TaulaLateral"))
        p.append(rbox((0.07, 3.45, 0.12), (sx - 0.06 * (1 if sx > 0 else -1), 0.05, 1.15),
                      WOOD_D, bevel=0.012, name="TravesserLateral"))
    # Posts amb sabata de formigó, bigues i encavallada.
    for sx in (-2.72, 2.72):
        p.append(rbox((0.34, 0.34, 0.14), (sx, -1.82, 0.07), CONC, bevel=0.02, name="SabataPost"))
        p.append(rbox((0.18, 0.18, 2.42), (sx, -1.82, 1.25), WOOD_D, bevel=0.02, name="PostDavanter"))
        p.append(rbox((0.18, 0.18, 2.82), (sx, 1.84, 1.48), WOOD_D, bevel=0.02, name="PostDarrere"))
        p.append(beam((sx, -1.82, 2.02), (sx, -1.20, 2.40), 0.11, 0.11, WOOD_B, 0.012, "MensulaDavantera"))
        p.append(beam((sx, 1.84, 2.35), (sx, 1.24, 2.68), 0.11, 0.11, WOOD_B, 0.012, "MensulaDarrere"))
    p.append(rbox((5.86, 0.16, 0.18), (0.0, -1.82, 2.39), WOOD_D, bevel=0.016, name="BigadaDavantera"))
    p.append(rbox((5.86, 0.16, 0.18), (0.0, 1.84, 2.80), WOOD_D, bevel=0.016, name="BigadaDarrere"))
    roof_ang = radians(6.2)
    for sx in (-2.55, -0.85, 0.85, 2.55):
        p.append(beam((sx, -2.10, 2.42), (sx, 2.12, 2.86), 0.12, 0.14, WOOD_B, 0.012, "Caballet"))
    p.append(rbox((6.45, 4.75, 0.10), (0.0, 0.0, 2.72), (roof_ang, 0.0, 0.0),
                  CORR, bevel=0.014, name="CobertaXapa"))
    for i in range(11):
        rx = -3.05 + i * 0.61
        p.append(rod((rx, -2.35, 2.48), (rx, 2.35, 2.99), 0.035, CORR, 6, "NerviCoberta"))
    p.append(rbox((6.52, 0.08, 0.22), (0.0, -2.36, 2.30), RUST, bevel=0.012, name="CarenaXapa"))
    # Banc de treball, calaixos, prestatge i eines.
    p.append(rbox((2.75, 0.68, 0.10), (-1.05, 1.16, 0.90), WOOD_B, bevel=0.018, name="TaulaTreball"))
    for k in range(3):
        p.append(rbox((2.62, 0.035, 0.17), (-1.05, 1.50, 0.24 + k * 0.21), WOOD_D,
                      (0.0, 0.0, 0.0), bevel=0.01, name="FaldóTreball"))
    for bx in (-2.30, 0.20):
        p.append(rbox((0.14, 0.60, 0.82), (bx, 1.16, 0.49), WOOD_D, bevel=0.014, name="CamaTaula"))
    p.append(rbox((2.4, 0.10, 0.16), (-1.05, 1.22, 0.42), WOOD_D, bevel=0.012, name="TravesserTaula"))
    p.append(rbox((0.55, 0.42, 0.26), (-2.02, 1.16, 1.08), WOOD, bevel=0.02, name="CalaixEines"))
    p.append(L.sphere(0.035, (-2.02, 0.94, 1.08), IRON, scale=(1, 0.6, 1), segments=8, rings=5,
                      name="TiradorCalaix"))
    p.append(rbox((1.7, 0.10, 0.06), (-0.95, 1.80, 1.52), WOOD_D, bevel=0.014, name="Prestatge"))
    p.append(rbox((1.7, 0.10, 0.05), (-0.95, 1.80, 1.92), WOOD_D, bevel=0.014, name="PrestatgeAlt"))
    for bx in (-1.72, -0.18):
        p.append(beam((bx, 1.80, 1.36), (bx, 1.80, 1.66), 0.08, 0.09, WOOD_D, 0.01, "MensulaPrestatge"))
    # Eines penjades: martell, serra, clau, aixada i forca.
    p.append(beam((-0.28, 1.78, 1.58), (-0.28, 1.78, 2.04), 0.045, 0.045, WOOD, 0.008, "MànecMartell"))
    p.append(rbox((0.20, 0.07, 0.075), (-0.28, 1.78, 2.05), IRON, bevel=0.01, name="CapMartell"))
    p.append(rbox((0.026, 0.09, 0.70), (0.10, 1.78, 1.92), STEEL, bevel=0.006, name="FullaSerra"))
    p.append(rbox((0.13, 0.07, 0.24), (0.10, 1.78, 1.56), WOOD, bevel=0.012, name="MànecSerra"))
    for k in range(6):
        p.append(beam((0.02, 1.78, 2.20 - k * 0.05), (0.16, 1.78, 2.16 - k * 0.05), 0.012, 0.012,
                      STEEL, 0.002, "DentSerra"))
    for wx_t in (0.52, 0.78):
        p.append(rod((wx_t, 1.79, 1.60), (wx_t, 1.79, 1.92), 0.018, STEEL, 6, "ClauAnglesa"))
        p.append(rod((wx_t - 0.05, 1.79, 1.92), (wx_t + 0.05, 1.79, 1.92), 0.018, STEEL, 6, "ClauAnglesa2"))
    p.append(rod((1.28, 1.78, 0.10), (1.28, 1.73, 1.48), 0.028, WOOD_B, 7, "MànecAixada"))
    p.append(rbox((0.20, 0.03, 0.24), (1.28, 1.72, 1.56), STEEL,
                  (radians(-12.0), 0.0, 0.0), bevel=0.01, name="FullaAixada"))
    # Caixa d'eines, ampolla, pots i cabàs.
    p.append(rbox((0.60, 0.42, 0.30), (-0.95, 1.16, 1.10), WOOD, bevel=0.022, name="CaixaEines"))
    p.append(beam((-1.20, 1.16, 1.26), (-1.10, 1.16, 1.36), 0.035, 0.035, IRON, 0.006, "NansaCaixa"))
    p.append(beam((-0.70, 1.16, 1.26), (-0.60, 1.16, 1.36), 0.035, 0.035, IRON, 0.006, "NansaCaixa2"))
    p.append(L.cylinder(0.055, 0.22, (0.95, 1.12, 1.04), (0.0, 0.0, 0.0), GLASS_D, 10, 0.012, 35.0,
                        "AmpollaTaller"))
    p.append(L.cylinder(0.035, 0.08, (0.95, 1.12, 1.18), (0.0, 0.0, 0.0), WOOD, 8, 0.008, 35.0,
                        "TapAmpolla"))
    for jx, jy, jr, jh in ((0.55, 1.70, 0.09, 0.20), (0.78, 1.62, 0.075, 0.17), (-1.82, -0.2, 0.16, 0.30)):
        p.append(L.lathe([(jr * 0.8, 0.0), (jr, jh * 0.15), (jr, jh * 0.86), (jr * 0.72, jh),
                          (jr * 0.80, jh + 0.025)], CREAM, 12, (jx, jy, 0.12 if jy > 1 else 0.0),
                         (0, 0, 0), 35.0, "Pot"))
    p.append(L.torus(0.24, 0.022, (0.65, 1.69, 0.72), (0.0, radians(90), 0.0), ROPE, 16, 6,
                     "NansaPrestatge"))
    p.append(L.torus(0.16, 0.018, (-1.55, 1.76, 1.10), (0.0, radians(90), 0.0), ROPE, 16, 6,
                     "RotlloCorda"))
    # Sacs de gra, barril, caixa i palla.
    for i, sx in enumerate((-2.12, -1.58)):
        sz = 0.36
        p.append(L.sphere(0.34, (sx, 1.28, 0.36 + (0.10 if i == 1 else 0.0)), LINEN,
                          scale=(1.0, 0.86, 0.95), segments=12, rings=8, name="SacGrano"))
        p.append(L.torus(0.10, 0.025, (sx, 1.26, 0.68 + (0.10 if i == 1 else 0.0)),
                         (radians(90), 0.0, 0.0), ROPE, 10, 5, "NusSac"))
    p.append(L.lathe([(0.26, 0.0), (0.31, 0.12), (0.32, 0.52), (0.30, 0.80), (0.26, 0.84)],
                     WOOD_B, 16, (1.95, -0.10, 0.10), (0, 0, 0), 38.0, "Barril"))
    for bz in (0.32, 0.68):
        p.append(L.torus(0.325, 0.025, (1.95, -0.10, 0.10 + bz), (0.0, 0.0, 0.0), RUST, 18, 6,
                         "CèrcolBarril"))
    p.append(rbox((0.72, 0.56, 0.48), (1.42, 0.78, 0.34), WOOD, bevel=0.03, name="CaixaCobert"))
    for k in range(2):
        p.append(rbox((0.74, 0.03, 0.07), (1.42, 0.49, 0.24 + k * 0.17), WOOD_D, bevel=0.008,
                      name="LlistaCaixa"))
    # Llanterna penjada de la biga davantera.
    p.append(rod((0.0, -1.82, 2.30), (0.0, -1.82, 2.16), 0.012, IRON, 6, "CadenaLlanterna"))
    p.append(rbox((0.16, 0.16, 0.045), (0.0, -1.82, 2.14), IRON, bevel=0.01, name="TapaLlanterna"))
    p.append(rbox((0.10, 0.10, 0.18), (0.0, -1.82, 2.03), LAMP, bevel=0.01, name="VidreLlanterna"))
    p.append(rbox((0.15, 0.15, 0.03), (0.0, -1.82, 1.93), IRON, bevel=0.006, name="BaseLlanterna"))
    return finish_ground(p, "RA_RanchBarn", center_xy=False)


# ===========================================================================
#  3. Parada de Paco (taula, tendal amb plecs, caixes buides per a fruita,
#     cimeres de formatge, gerres i llet; les fruites són GLB a part)
# ===========================================================================

def _crate_empty(parts, center, w, d, h, seed=0, name="Caixa"):
    cx, cy, cz = center
    rng = random.Random(seed)
    # Fons de llistons i potes.
    for k in range(3):
        pz = cz + 0.014
        py = cy - d * 0.5 + d * (0.17 + k * 0.33)
        parts.append(rbox((w - 0.04, d * 0.28, 0.024), (cx, py, pz), WOOD_B,
                          (0.0, 0.0, 0.0), bevel=0.005, name=name + "Fons"))
    for sx in (-w * 0.5, w * 0.5):
        for sy in (-d * 0.5, d * 0.5):
            parts.append(rbox((0.035, 0.035, h), (cx + sx, cy + sy, cz + h * 0.5),
                              WOOD_D, bevel=0.006, name=name + "Canto"))
    for sy in (-d * 0.5, d * 0.5):
        for k in range(2):
            parts.append(rbox((w, 0.028, h * 0.34), (cx, cy + sy, cz + h * (0.26 + 0.48 * k)),
                              WOOD_B if k == 0 else WOOD, (0.0, 0.0, rng.uniform(-0.004, 0.004)),
                              bevel=0.006, name=name + "Llista"))
    for sx in (-w * 0.5, w * 0.5):
        for k in range(2):
            parts.append(rbox((0.028, d, h * 0.34), (cx + sx, cy, cz + h * (0.26 + 0.48 * k)),
                              WOOD_B if k == 0 else WOOD, (rng.uniform(-0.004, 0.004), 0.0, 0.0),
                              bevel=0.006, name=name + "Llista"))


def _basket(parts, center, radius, height, mat=HAY, name="Cistella"):
    cx, cy, cz = center
    prof = [(radius * 0.74, 0.0), (radius * 0.92, height * 0.10),
            (radius, height * 0.58), (radius * 0.96, height * 0.92),
            (radius * 0.90, height), (radius * 0.86, height * 0.14),
            (radius * 0.70, 0.035)]
    parts.append(L.lathe(prof, mat, 18, (cx, cy, cz), (0, 0, 0), 40.0, name))
    for k in range(3):
        r = radius * (0.82 + k * 0.055)
        z = cz + height * (0.18 + k * 0.28)
        parts.append(L.torus(r, 0.022, (cx, cy, z), (0, 0, 0), ROPE, 20, 5, name + "Cèrcol"))
    # Nansa de vímet.
    pts = []
    for i in range(9):
        a = pi * float(i) / 8.0
        pts.append((cx + cos(a) * radius * 0.98, cy, cz + height * 0.92 + sin(a) * radius * 0.62))
    for i in range(len(pts) - 1):
        parts.append(rod(pts[i], pts[i + 1], 0.028, ROPE, 6, name + "Nansa"))


def ra_farm_stand():
    p = []
    # Taulell de posts, potes tornejades, travessers i faldó del darrere.
    for i in range(4):
        py = -0.46 + i * 0.305
        p.append(rbox((2.98, 0.29, 0.085), (0.0, py, 0.86), WOOD_B if i % 2 == 0 else WOOD,
                      bevel=0.014, name="TaulaPost"))
    p.append(rbox((2.84, 0.08, 0.11), (0.0, 0.55, 0.79), WOOD_D, bevel=0.014, name="FaldóDarrereAlt"))
    for sx in (-1.32, 1.32):
        for sy in (-0.42, 0.42):
            p.append(L.lathe([(0.095, 0.0), (0.11, 0.06), (0.075, 0.18), (0.095, 0.36),
                              (0.07, 0.56), (0.09, 0.76), (0.08, 0.81)],
                             WOOD_D, 12, (sx, sy, 0.0), (0, 0, 0), 38.0, "PotaTaula"))
    for sx in (-1.25, 1.25):
        p.append(beam((sx, 0.42, 0.26), (sx, -0.42, 0.74), 0.07, 0.07, WOOD_D, 0.01, "Travesser"))
    p.append(rbox((2.62, 0.07, 0.10), (-0.02, 0.0, 0.24), WOOD_D, bevel=0.012, name="TravesserBaix"))
    # Quatre posts del tendal amb peus i tornapuntes.
    for sx in (-1.52, 1.52):
        for sy in (-0.68, 0.68):
            p.append(rbox((0.16, 0.16, 0.10), (sx, sy, 0.05), CONC, bevel=0.014, name="PeuPostTendal"))
            p.append(rbox((0.11, 0.11, 2.52), (sx, sy, 1.36), WOOD, bevel=0.015, name="PostTendal"))
            p.append(beam((sx, sy, 2.20), (sx * 0.86, sy, 2.62), 0.06, 0.06, WOOD_D, 0.008,
                          "TornapuntaTendal"))
    p.append(beam((-1.58, -0.68, 2.70), (1.58, -0.68, 2.70), 0.10, 0.12, WOOD_D, 0.012, "BigadaDavantera"))
    p.append(beam((-1.58, 0.68, 2.86), (1.58, 0.68, 2.86), 0.10, 0.12, WOOD_D, 0.012, "BigadaDarrere"))
    for sx in (-1.58, 1.58):
        p.append(beam((sx, -0.68, 2.70), (sx, 0.68, 2.86), 0.10, 0.10, WOOD_D, 0.01, "LlandaTendal"))

    # Tendal de lona amb plecs i faldó ondulat (malla corba amb gruix).
    def awning_pos(u, v):
        x = -1.72 + 3.44 * u
        y = 0.82 - 1.82 * v
        z = 2.86 - 0.34 * v - 0.05 * sin(pi * u) - 0.025 * sin(3.0 * pi * u) * (0.3 + 0.7 * v)
        return (x, y, z)

    cloth_grid(p, 18, 8, awning_pos, AWNING, thickness=0.012, name="TendalLona")

    def valance_pos(u, v):
        x = -1.72 + 3.44 * u
        y = -0.985 - 0.035 * v
        z = awning_pos(u, 1.0)[2] - 0.02 - v * (0.24 + 0.045 * sin(8.0 * pi * u))
        return (x, y, z)

    cloth_grid(p, 20, 2, valance_pos, AWNING, thickness=0.010, name="FaldóTendal")
    # Cartell de fusta suspès (la cara frontal queda a z_godot≈0,97 per al Label3D).
    p.append(rbox((2.58, 0.065, 0.50), (0.0, -0.925, 2.57), WOOD_D, bevel=0.018, name="MarcCartell"))
    p.append(rbox((2.42, 0.030, 0.36), (0.0, -0.957, 2.57), WOOD_B, bevel=0.010, name="FonsCartell"))
    for sx in (-1.0, 1.0):
        p.append(rod((sx * 0.9, -0.90, 2.83), (sx * 0.9, -0.90, 2.93), 0.012, IRON, 6, "CadenaCartell"))
    p.append(L.torus(0.028, 0.009, (0.0, -0.90, 2.94), (radians(90), 0.0, 0.0), IRON, 10, 4,
                     "AnellaCartell"))

    # Tres caixes buides (la fruita i verdura es munten com a GLB a part).
    # Paredolls baixos perquè els productes GLB es vegin bé des de fora.
    _crate_empty(p, (-0.95, 0.12, 0.915), 0.74, 0.50, 0.19, 31, "CaixaTomàquets")
    _crate_empty(p, (-0.12, 0.12, 0.915), 0.74, 0.50, 0.22, 32, "CaixaCols")
    _crate_empty(p, (0.71, 0.12, 0.915), 0.74, 0.50, 0.17, 33, "CaixaBlatDeMorc")

    # Formatges curats sobre un drap i gerres de llet.
    p.append(rbox((0.66, 0.50, 0.022), (1.29, -0.26, 0.924), (0.0, 0.0, 0.10),
                  LINEN, bevel=0.008, name="DrapFormatges"))
    p.append(rbox((0.54, 0.36, 0.012), (1.29, -0.27, 0.94), (0.0, 0.0, -0.08),
                  LINEN, bevel=0.004, name="DrapFormatges2"))
    cheese_wheel(p, (1.19, -0.30, 0.935), 0.185, 0.115, P_CHEESE, 41, "FormatgeGran")
    cheese_wheel(p, (1.43, -0.21, 0.935), 0.140, 0.10, P_CHEESE, 42, "FormatgePetit")
    for bx, by in ((1.24, 0.18), (1.42, 0.30), (1.06, 0.32)):
        p.append(L.lathe([(0.052, 0.0), (0.075, 0.05), (0.078, 0.16), (0.048, 0.23),
                          (0.050, 0.27), (0.036, 0.31)], CREAM, 12, (bx, by, 0.905),
                         (0, 0, 0), 38.0, "GerroLlet"))
        p.append(L.cylinder(0.038, 0.035, (bx, by, 0.905 + 0.32), (0, 0, 0), WOOD_B, 8, 0.006,
                            35.0, "TapGerro"))
    # Cistella gran de vímet i llauna de llet.
    _basket(p, (-1.85, -0.20, 0.01), 0.44, 0.33, HAY, "CistellaVímet")
    p.append(L.lathe([(0.22, 0.0), (0.26, 0.04), (0.25, 0.48), (0.21, 0.58),
                      (0.14, 0.63), (0.15, 0.69), (0.10, 0.71)],
                     STEEL, 16, (2.05, 0.35, 0.0), (0, 0, 0), 40.0, "LlaunaLlet"))
    p.append(L.torus(0.175, 0.022, (2.05, 0.35, 0.42), (0.0, 0.0, 0.0), IRON, 16, 5, "CèrcolLlauna"))
    p.append(L.torus(0.18, 0.022, (2.05, 0.35, 0.25), (0.0, 0.0, 0.0), IRON, 16, 5, "CèrcolLlauna2"))
    p.append(L.torus(0.085, 0.016, (2.19, 0.35, 0.56), (radians(90), 0.0, 0.0), IRON, 12, 5,
                     "NansaLlauna"))
    p.append(L.torus(0.085, 0.016, (1.91, 0.35, 0.56), (radians(90), 0.0, 0.0), IRON, 12, 5,
                     "NansaLlauna2"))
    return finish_ground(p, "RA_FarmStand", center_xy=False)


# ===========================================================================
#  4-5. Tanques i porta del clos
# ===========================================================================

def ra_fence_segment():
    p = []
    rng = random.Random(301)
    # Es manté dins l'embolcall original de 2,98 x 0,22 x 1,20 m perquè els
    # trams encaixin amb la disposició del clos i l'auditoria.
    for sx in (-1.375, 1.375):
        p.append(L.lathe([(0.105, 0.0), (0.098, 0.10), (0.086, 0.60), (0.082, 1.10),
                          (0.070, 1.17), (0.042, 1.19), (0.012, 1.195)],
                         WOOD_B, 10, (sx, 0.0, 0.0), (0, 0, 0), 35.0, "PostFusta"))
        p.append(L.torus(0.082, 0.016, (sx, 0.0, 0.96), (0.0, 0.0, 0.0), ROPE, 10, 5, "CordaPost"))
    for k, z in enumerate((0.34, 0.68, 1.00)):
        y = 0.055 - k * 0.025
        p.append(rbox((2.72 - k * 0.06, 0.07, 0.15), (0.0, y, z),
                      WOOD_B if k % 2 == 0 else WOOD,
                      (0.0, 0.0, radians(rng.uniform(-0.8, 0.8))),
                      bevel=0.016, name="BaranaFusta"))
        for sx in (-1.375, 1.375):
            nail(p, (sx, y - 0.048, z), IRON, 0.014, 0.045, (0, 1, 0), "ClauBarana")
    p.append(beam((-1.20, 0.01, 0.34), (1.20, 0.01, 1.00), 0.095, 0.07, WOOD_D, 0.014, "TravesserFusta"))
    for sx in (-0.7, 0.7):
        nail(p, (sx, -0.044, 0.66), IRON, 0.012, 0.04, (0, 1, 0), "ClauTravesser")
    return finish_ground(p, "RA_FenceSegment")


def ra_fence_gate():
    p = []
    for sx in (-1.42, 1.42):
        p.append(L.lathe([(0.145, 0.0), (0.13, 0.12), (0.115, 1.30), (0.11, 1.42),
                          (0.15, 1.48), (0.10, 1.56), (0.035, 1.60)],
                         WOOD_D, 12, (sx, 0.0, 0.0), (0, 0, 0), 38.0, "PostPorta"))
        p.append(rbox((0.26, 0.32, 0.12), (sx, 0.0, 0.06), CONC, bevel=0.018, name="SabataPostPorta"))
    # Fulla oberta cap a +Y local de Blender (Godot -Z; amb yaw 0 mira al pati).
    gx = -1.28
    for k, z in enumerate((0.28, 0.58, 0.88, 1.12)):
        p.append(rbox((0.085, 2.02, 0.125), (gx, 1.03, z), WOOD_B if k % 2 == 0 else WOOD,
                      bevel=0.015, name="BarraPorta"))
    for by in (0.20, 1.86):
        p.append(rbox((0.095, 0.11, 1.18), (gx, by, 0.70), WOOD, bevel=0.014, name="TaulóPorta"))
    p.append(beam((gx, 0.16, 0.30), (gx, 1.88, 1.08), 0.085, 0.075, WOOD_D, 0.012, "TravesserPorta"))
    # Frontisses de ferro amb cargols i passador.
    for z in (0.34, 0.96):
        p.append(rbox((0.055, 0.38, 0.095), (gx, 0.28, z), RUST, bevel=0.012, name="Frontissa"))
        p.append(L.cylinder(0.030, 0.16, (gx - 0.075, 0.06, z), (0, 0, 0), IRON, 8, 0.006, 35.0,
                            "PivotFrontissa"))
        for by in (0.16, 0.29, 0.42):
            nail(p, (gx + 0.032, by, z), IRON, 0.012, 0.025, (1, 0, 0), "CargolFrontissa")
    p.append(rod((gx - 0.06, 1.72, 0.88), (gx + 0.10, 1.72, 0.88), 0.022, IRON, 8, "Passador"))
    p.append(L.torus(0.05, 0.015, (gx + 0.14, 1.72, 0.82), (radians(90), 0.0, 0.0), IRON, 10, 5,
                     "AnellaPassador"))
    # Pany a l'altre costat.
    p.append(rbox((0.09, 0.14, 0.13), (gx - 0.02, 1.84, 0.60), RUST, bevel=0.014, name="Pany"))
    return finish_ground(p, "RA_FenceGate", center_xy=False)


# ===========================================================================
#  6-10. Bassa, bala de palla, molí de vent, rodet i espantaocells
# ===========================================================================

def ra_trough():
    p = []
    # Costats de taulons encaixats amb cantells bisellats.
    for k in range(3):
        z = 0.19 + k * 0.155
        p.append(rbox((2.22, 0.095, 0.14), (0.0, -0.345, z), WOOD_B if k % 2 == 0 else WOOD,
                      bevel=0.012, name="CostatBassaNord"))
        p.append(rbox((2.22, 0.095, 0.14), (0.0, 0.345, z), WOOD_B if k % 2 == 0 else WOOD,
                      bevel=0.012, name="CostatBassaSud"))
    for sx in (-1.075, 1.075):
        for k in range(2):
            p.append(rbox((0.085, 0.66, 0.21), (sx, 0.0, 0.22 + k * 0.20), WOOD, bevel=0.012,
                          name="TestaBassa"))
    p.append(rbox((2.20, 0.74, 0.075), (0.0, 0.0, 0.155), WOOD_D, bevel=0.012, name="FonsBassa"))
    for sx in (-0.72, 0.72):
        p.append(rbox((0.22, 0.84, 0.15), (sx, 0.0, 0.075), WOOD_D, bevel=0.018, name="PeuBassa"))
        for sy in (-0.355, 0.355):
            p.append(rbox((0.06, 0.035, 0.055), (sx, sy, 0.55), RUST, bevel=0.008, name="CèrcolAlt"))
            p.append(rbox((0.06, 0.035, 0.055), (sx, sy, 0.25), RUST, bevel=0.008, name="CèrcolBaix"))
            nail(p, (sx, sy * 1.07, 0.55), IRON, 0.012, 0.02, (0, 1, 0), "Rebló")
            nail(p, (sx, sy * 1.07, 0.25), IRON, 0.012, 0.02, (0, 1, 0), "Rebló")
    # Superfície d'aigua amb ones suaus.
    def water_pos(u, v):
        x = -1.01 + 2.02 * u
        y = -0.28 + 0.56 * v
        z = 0.505 + 0.012 * sin(u * pi * 7.0 + v * 3.0) * sin(v * pi * 2.0 + 0.4)
        return (x, y, z)
    cloth_grid(p, 12, 6, water_pos, WATER, thickness=0.012, name="AiguaBassa")
    return finish_ground(p, "RA_Trough")


def ra_hay_bale():
    p = []
    rng = random.Random(401)
    # Bala de palla amb cantonades rodones i capes de brins.
    p.append(rbox((1.24, 0.82, 0.70), (0.0, 0.0, 0.35), HAY, bevel=0.105, name="BalaPalla"))
    for sx in (-0.35, 0.35):
        p.append(rbox((0.042, 0.855, 0.735), (sx, 0.0, 0.35), ROPE, bevel=0.012, name="CordaBala"))
        p.append(L.torus(0.055, 0.016, (sx, 0.0, 0.72), (0.0, 0.0, 0.0), ROPE, 10, 5, "NusCorda"))
    # Brins solts a les vores i per la superfície.
    for _ in range(34):
        a = rng.uniform(0.0, tau)
        px = cos(a) * rng.uniform(0.42, 0.64)
        py = sin(a) * rng.uniform(0.28, 0.44)
        pz = rng.uniform(0.02, 0.68)
        p.append(rod((px, py, pz), (px + rng.uniform(-0.18, 0.18), py + rng.uniform(-0.15, 0.15),
                                    pz + rng.uniform(-0.06, 0.09)), 0.010 + rng.uniform(0.0, 0.008),
                     HAY, 4, "BriPalla"))
    for _ in range(8):
        px = rng.uniform(-0.5, 0.5)
        py = rng.uniform(-0.34, 0.34)
        p.append(rod((px, py, 0.70), (px + rng.uniform(-0.12, 0.12), py + rng.uniform(-0.1, 0.1),
                                      0.77 + rng.uniform(0.0, 0.06)), 0.011, HAY, 4, "BriPallaAlt"))
    return finish_ground(p, "RA_HayBale")


def ra_water_pump():
    p = []
    base_half = 1.25
    top_half = 0.34
    top_z = 5.18

    def leg_pt(sx, sy, z):
        t = z / top_z
        h = base_half + (top_half - base_half) * t
        return Vector((sx * h, sy * h, z))

    corners = [(-1.0, -1.0), (1.0, -1.0), (1.0, 1.0), (-1.0, 1.0)]
    for sx, sy in corners:
        p.append(rbox((0.42, 0.42, 0.14), (sx * base_half, sy * base_half, 0.07), CONC,
                      bevel=0.025, name="BasePotaMoli"))
        p.append(beam(leg_pt(sx, sy, 0.12), leg_pt(sx, sy, top_z), 0.085, 0.085, PUMP, 0.012, "PotaMoli"))
        for bz in (0.16, 1.15, 2.45, 3.75, 5.04):
            q = leg_pt(sx, sy, bz)
            nail(p, q, IRON, 0.022, 0.03, (sx, sy, 0.0), "ReblóMoli")
    ring_zs = [1.15, 2.45, 3.75, 5.05]
    for ri, z in enumerate(ring_zs):
        pts = [leg_pt(sx, sy, z) for sx, sy in corners]
        for i in range(4):
            p.append(beam(pts[i], pts[(i + 1) % 4], 0.06, 0.06, PUMP, 0.008, "AnellaMoli"))
        if ri < len(ring_zs) - 1:
            z2 = ring_zs[ri + 1]
            pts2 = [leg_pt(sx, sy, z2) for sx, sy in corners]
            for i in range(4):
                p.append(beam(pts[i], pts2[(i + 1) % 4], 0.036, 0.036, RUST, 0.006, "CreuMoli"))
                p.append(beam(pts[(i + 1) % 4], pts2[i], 0.036, 0.036, RUST, 0.006, "CreuMoli2"))
    # Plataforma de taulons amb barana baixa, coixinet i timó.
    for k in range(5):
        p.append(rbox((0.20, 1.05, 0.06), (-0.42 + k * 0.21, 0.0, 5.10), WOOD_B,
                      bevel=0.01, name="TaulóPlataforma"))
    p.append(L.lathe([(0.18, 0.0), (0.20, 0.08), (0.17, 0.20), (0.19, 0.30), (0.12, 0.36)],
                     IRON, 12, (0.0, -0.02, 5.13), (0, 0, 0), 38.0, "CoixinetMoli"))
    p.append(rod((0.0, 0.12, 5.44), (0.0, 1.32, 5.50), 0.035, PUMP, 8, "BigadaTimó"))
    p.append(rod((0.0, 0.12, 5.32), (0.0, 1.10, 5.38), 0.025, PUMP, 6, "TirantTimó"))
    # Timó amb forma de fulla retallada.
    vane_pts = [(-0.26, 0.20), (0.26, 0.20), (0.46, 0.62), (0.32, 1.00),
                (0.0, 0.88), (-0.32, 1.00), (-0.46, 0.62)]
    p.append(L.prism_xz(vane_pts, 0.045, y=1.16, mat_name=RUST, bevel=0.008,
                        loc=(0.0, 0.0, 4.84), rot=(0.0, 0.0, radians(90.0)), name="TimóMoli"))
    p.append(beam((0.0, 1.16, 5.34), (0.0, 1.16, 5.88), 0.05, 0.05, PUMP, 0.008, "MuntantTimó"))
    # Bomba central, canona i tub de descàrrega.
    p.append(L.lathe([(0.15, 0.0), (0.16, 0.08), (0.12, 0.16), (0.13, 0.90),
                      (0.11, 1.05), (0.14, 1.10)], STEEL, 12, (0.0, 0.10, 2.20),
                     (0, 0, 0), 38.0, "CanonaMoli"))
    for bz in (2.55, 2.96, 3.36):
        p.append(L.torus(0.17, 0.022, (0.0, 0.10, bz), (0.0, 0.0, 0.0), PUMP, 14, 5, "Abraçadora"))
    p.append(rod((0.0, -0.02, 5.20), (0.0, -0.02, 5.66), 0.04, STEEL, 8, "EixMoli"))
    p.append(L.torus(0.11, 0.03, (0.0, -0.18, 5.44), (radians(90), 0.0, 0.0), IRON, 14, 5, "Volandera"))
    # Escaleta de ferro per la cara oest.
    for lx in (-0.22, 0.22):
        p.append(rod((lx, -1.30, 0.30), (lx, -0.52, 4.96), 0.026, RUST, 6, "BaranaEscaleta"))
    for i in range(11):
        t = (i + 0.5) / 11.0
        z = 0.42 + t * 4.42
        y = -1.29 + t * 0.78
        p.append(rod((-0.23, y, z), (0.23, y, z), 0.021, RUST, 6, "GrapóEscaleta"))
    return finish_ground(p, "RA_WaterPump", center_xy=False)


def ra_pump_rotor():
    p = []
    p.append(L.lathe([(0.14, -0.15), (0.16, -0.10), (0.15, 0.04), (0.12, 0.14), (0.06, 0.17)],
                     IRON, 14, (0.0, 0.0, 0.0), (radians(90.0), 0.0, 0.0), 38.0, "RodeMoli"))
    p.append(L.torus(1.16, 0.035, (0.0, -0.03, 0.0), (radians(90.0), 0.0, 0.0), PUMP, 26, 6, "AnellaRoded"))
    p.append(L.torus(0.46, 0.03, (0.0, -0.03, 0.0), (radians(90.0), 0.0, 0.0), PUMP, 18, 6, "AnellaInterior"))
    for i in range(18):
        a = tau * float(i) / 18.0
        # Pala amb dues seccions lleugerament girades (efecte de curvatura).
        for part in range(2):
            a2 = a + (0.10 if part == 0 else 0.0)
            rr = 0.58 if part == 0 else 1.00
            bx = sin(a) * rr
            bz = cos(a) * rr
            p.append(L.box((0.21, 0.028, 0.46), (bx, -0.07 - part * 0.025, bz),
                           (radians(0.0), a2, radians(18.0 + part * 10.0)), PUMP,
                           0.008, 1, 30.0, "PalaMoli"))
        p.append(beam((sin(a) * 0.16, -0.03, cos(a) * 0.16),
                      (sin(a) * 1.11, -0.03, cos(a) * 1.11), 0.026, 0.026, STEEL, 0.005, "RadiMoli"))
    for i in range(6):
        a = tau * float(i) / 6.0
        nail(p, (sin(a) * 0.14, -0.155, cos(a) * 0.14), IRON, 0.016, 0.04, (0, -1, 0), "CargolRode")
    return finish_at_origin(p, "RA_PumpRotor")


def ra_scarecrow():
    p = []
    rng = random.Random(505)
    # Pal lleugerament tort, creu amb tornapuntes i lligalls de corda.
    p.append(rbox((0.105, 0.105, 2.18), (0.0, 0.06, 1.09), WOOD_D,
                  (radians(0.8), radians(-0.5), 0.0), bevel=0.018,
                  name="PalEspantaocells"))
    p.append(rbox((0.078, 0.08, 0.19), (0.012, 0.06, 2.25), WOOD_B,
                  (radians(6.0), radians(-4.0), radians(18.0)), bevel=0.012,
                  name="CimalEspantaocells"))
    p.append(rbox((1.80, 0.085, 0.10), (0.0, 0.035, 1.69), WOOD_B,
                  (0.0, 0.0, radians(1.5)), bevel=0.016,
                  name="CreuEspantaocells"))
    p.append(beam((0.02, 0.06, 1.52), (-0.53, 0.06, 1.68), 0.06, 0.055, WOOD_B,
                  0.008, "TornapuntaEsq"))
    p.append(beam((0.02, 0.06, 1.52), (0.53, 0.06, 1.68), 0.06, 0.055, WOOD_B,
                  0.008, "TornapuntaDreta"))
    p.append(L.torus(0.093, 0.022, (0.0, 0.06, 1.655), (0.0, 0.0, 0.0), ROPE,
                     12, 5, "LligallCreu1"))
    p.append(L.torus(0.093, 0.022, (0.0, 0.06, 1.725), (0.0, 0.0, 0.0), ROPE,
                     12, 5, "LligallCreu2"))

    # Abric de sac amb forma de tors, no una caixa: anells el·líptics suavitzats.
    coat_st = [
        (0.86, 0.300, 0.200, 0.012), (0.98, 0.335, 0.228, 0.004),
        (1.15, 0.300, 0.212, 0.0), (1.32, 0.252, 0.172, 0.0),
        (1.48, 0.286, 0.196, -0.004), (1.63, 0.330, 0.202, -0.004),
        (1.74, 0.318, 0.184, 0.0), (1.81, 0.175, 0.132, 0.01),
        (1.84, 0.105, 0.098, 0.018),
    ]
    segs = 16
    verts = []
    rings = []
    for (z, rx, ry, oy) in coat_st:
        ring = []
        for k in range(segs):
            a = tau * float(k) / float(segs)
            rr = 1.0 + 0.035 * sin(3.0 * a + z * 2.0)
            ring.append(len(verts))
            verts.append((rx * rr * cos(a), oy + ry * rr * sin(a), z))
        rings.append(ring)
    faces = []
    for j in range(len(rings) - 1):
        for k in range(segs):
            faces.append((rings[j][k], rings[j][(k + 1) % segs],
                          rings[j + 1][(k + 1) % segs], rings[j + 1][k]))
    cb = len(verts)
    verts.append((0.0, 0.012, 0.84))
    for k in range(segs):
        faces.append((cb, rings[0][(k + 1) % segs], rings[0][k]))
    ct = len(verts)
    verts.append((0.0, 0.018, 1.85))
    for k in range(segs):
        faces.append((ct, rings[-1][k], rings[-1][(k + 1) % segs]))
    make_mesh(p, "AbricEspantaocells", verts, faces, CLOTH_D)
    # Vores esparracades de l'abric (pales de roba penjant).
    for k in range(11):
        a = tau * float(k) / 11.0 + 0.12
        bx = cos(a) * 0.29
        by = 0.012 + sin(a) * 0.205
        d = Vector((cos(a) * 0.22, sin(a) * 0.22, -1.0))
        curved_leaf(p, (bx, by, 0.94), d, rng.uniform(0.24, 0.42),
                    rng.uniform(0.09, 0.16),
                    CLOTH_D if k % 3 else LINEN, bend=0.02, droop=0.025,
                    roll=rng.uniform(-0.35, 0.35), segs=4, thickness=0.008,
                    name="FaldillaEsparracada")
    # Pedaç gran al pit i pedaç menut al costat, amb punts de costura.
    p.append(rbox((0.30, 0.036, 0.27), (-0.10, -0.198, 1.49), WOOD_B,
                  (0.0, 0.0, radians(8.0)), bevel=0.018, name="PedaçPit"))
    for k in range(5):
        zz = 1.365 + k * 0.058
        for sx in (-1.0, 1.0):
            xx = -0.10 + sx * 0.142
            p.append(rod((xx, -0.224, zz), (xx + 0.018 * sx, -0.224, zz + 0.026),
                         0.0075, LINEN, 4, "PuntPedaçPit"))
    p.append(rbox((0.16, 0.032, 0.15), (0.17, -0.188, 1.20), AWNING,
                  (0.0, 0.0, radians(-11.0)), bevel=0.012, name="PedaçCostat"))
    for k in range(3):
        zz = 1.155 + k * 0.046
        p.append(rod((0.10, -0.208, zz), (0.122, -0.208, zz + 0.02), 0.007, LINEN,
                     4, "PuntPedaçCostat"))
    for bx in (-0.07, -0.055):
        p.append(L.cylinder(0.028, 0.018, (bx, -0.214, 1.64 if bx > -0.06 else 1.41),
                            (radians(90.0), 0.0, 0.0), WOOD_D, 10, 0.006, 35.0,
                            "BotóAbric"))
    # Butxaca i cinturó de corda amb nus i caps penjant.
    p.append(rbox((0.18, 0.032, 0.065), (0.09, -0.212, 1.16), WOOD_D,
                  (0.0, 0.0, radians(-5.0)), bevel=0.01, name="ButxacaEspantaocells"))
    p.append(L.torus(0.266, 0.027, (0.0, 0.0, 1.305), (0.0, 0.0, 0.0), ROPE,
                     20, 6, "CinturóCorda"))
    p.append(L.torus(0.266, 0.014, (0.0, 0.0, 1.335), (0.0, 0.0, 0.0), ROPE,
                     20, 5, "CinturóCorda2"))
    p.append(L.sphere(0.042, (-0.08, -0.208, 1.30), ROPE, scale=(1.0, 0.8, 1.0),
                      segments=8, rings=5, name="NusCinturó"))
    curved_tube(p, [(-0.08, -0.225, 1.29), (-0.13, -0.245, 1.12),
                    (-0.10, -0.25, 0.96)], [0.026, 0.022, 0.014], ROPE, segs=6,
                name="CapCorda1")
    curved_tube(p, [(-0.06, -0.225, 1.29), (-0.04, -0.24, 1.13),
                    (-0.075, -0.245, 1.03)], [0.023, 0.019, 0.012], ROPE, segs=6,
                name="CapCorda2")
    # Mocador vermell al coll amb nus i dues puntes.
    p.append(L.torus(0.172, 0.048, (0.0, 0.012, 1.795), (0.0, 0.0, 0.0), CLOTH_D,
                     18, 7, "MocadorColl"))
    p.append(L.sphere(0.05, (0.08, -0.155, 1.77), CLOTH_D, scale=(1.0, 0.85, 1.0),
                      segments=8, rings=5, name="NusMocador"))
    curved_leaf(p, (0.10, -0.175, 1.75), (0.25, -0.10, -1.0), 0.30, 0.115,
                CLOTH_D, bend=0.03, droop=0.025, roll=0.25, segs=4,
                thickness=0.008, name="PuntaMocador1")
    curved_leaf(p, (0.04, -0.18, 1.74), (-0.12, -0.08, -1.0), 0.24, 0.10,
                CLOTH_D, bend=0.025, droop=0.025, roll=-0.25, segs=4,
                thickness=0.008, name="PuntaMocador2")

    # Mànigues corbades i amples amb punys esparracats i mans de palla.
    for sx in (-1.0, 1.0):
        start_arm = len(p)
        pts = [(sx * 0.29, 0.01, 1.68), (sx * 0.50, 0.02, 1.625),
               (sx * 0.70, 0.0, 1.585), (sx * 0.855, -0.02, 1.57)]
        curved_tube(p, pts, [0.145, 0.138, 0.125, 0.108], CLOTH_D, segs=10,
                    name="MànigaEspantaocells")
        p.append(L.torus(0.110, 0.022, (sx * 0.855, -0.02, 1.57),
                         (0.0, radians(90.0), 0.0), ROPE, 14, 5,
                         "LligallPuny"))
        for k in range(4):
            a = tau * k / 4.0 + 0.4
            curved_leaf(p, (sx * 0.865, -0.02 + sin(a) * 0.085,
                            1.57 + cos(a) * 0.06),
                        (sx * 0.45, sin(a) * 0.28, -0.9 + cos(a) * 0.22),
                        rng.uniform(0.16, 0.23), rng.uniform(0.075, 0.105),
                        CLOTH_D if k % 3 else LINEN, bend=0.02, droop=0.02,
                        roll=rng.uniform(-0.3, 0.3), segs=3, thickness=0.007,
                        name="EstripPuny")
        # Graponet de palla lligat i dits de palla.
        p.append(L.sphere(0.075, (sx * 0.90, -0.02 + sx * 0.01, 1.555), HAY,
                          scale=(1.25, 0.95, 0.85), segments=10, rings=6,
                          name="GraponetPalla"))
        p.append(L.torus(0.068, 0.016, (sx * 0.875, -0.02, 1.56),
                         (0.0, radians(90.0), 0.0), ROPE, 10, 4,
                         "LligallPalla"))
        for k in range(7):
            fy = -0.075 + k * 0.026
            fz = 1.555 + rng.uniform(-0.025, 0.035)
            curved_tube(p, [(sx * 0.94, fy, fz),
                            (sx * 1.015, fy * 1.4, fz + rng.uniform(-0.025, 0.06)),
                            (sx * 1.085, fy * 1.9, fz + rng.uniform(-0.09, 0.09))],
                        [0.016, 0.012, 0.004], HAY, segs=4, name="DitPalla")
        if sx > 0.0:
            # Pedaç a la màniga dreta amb punts.
            p.append(rbox((0.16, 0.032, 0.13), (0.51, -0.125, 1.635), LINEN,
                          (0.0, 0.0, radians(6.0)), bevel=0.012,
                          name="PedaçMàniga"))
            for k in range(3):
                xx = 0.46 + k * 0.045
                p.append(rod((xx, -0.146, 1.58), (xx + 0.016, -0.146, 1.61),
                             0.0065, WOOD_D, 4, "PuntPedaçMàniga"))
        else:
            # Llauna rovellada penjant del braç esquerre.
            p.append(rod((-0.80, -0.025, 1.52), (-0.81, -0.035, 1.34), 0.010,
                         ROPE, 5, "CordillLlauna"))
            p.append(L.cylinder(0.055, 0.10, (-0.81, -0.04, 1.28),
                                (radians(8.0), 0.0, 0.0), RUST, 10, 0.01, 35.0,
                                "LlaunaEspantaocells"))
        # Pedaç de teixit a l'esquena (visible des del darrere).
        if sx > 0.0:
            p.append(rbox((0.24, 0.028, 0.22), (-0.08, 0.205, 1.44), AWNING,
                          (0.0, 0.0, radians(-7.0)), bevel=0.014,
                          name="PedaçEsquena"))
            for k in range(3):
                p.append(rod((0.0, 0.223, 1.36 + k * 0.06),
                             (0.02, 0.223, 1.385 + k * 0.06), 0.007, LINEN, 4,
                             "PuntPedaçEsquena"))

    # Cap de sac amb forma irregular, coll lligat i pèl de palla.
    lathe_lobed(p, [(0.060, 0.0), (0.130, 0.06), (0.176, 0.16), (0.192, 0.27),
                    (0.173, 0.37), (0.122, 0.45), (0.060, 0.50)],
                LINEN, segs=18, lobes=3, lobe_depth=0.035,
                center=(0.0, 0.0, 1.80), top_center_z=0.50,
                bottom_center_z=0.0, name="CapSacEspantaocells")
    p.append(L.torus(0.135, 0.028, (0.0, 0.008, 1.815), (0.0, 0.0, 0.0), ROPE,
                     14, 5, "CosturaColl"))
    p.append(L.torus(0.139, 0.014, (0.0, 0.008, 1.84), (0.0, 0.0, 0.0), ROPE,
                     14, 5, "CosturaColl2"))
    for k in range(7):
        a = -0.9 + k * 0.3
        curved_tube(p, [(cos(a) * 0.14, sin(a) * 0.11, 1.86),
                        (cos(a) * 0.17, sin(a) * 0.15, 1.90),
                        (cos(a) * 0.19, sin(a) * 0.18, 1.88)],
                    [0.016, 0.011, 0.003], HAY, segs=4, name="PallaColl")
    #  - ulls de botó amb dues puntades en X (un de més gran i tort).
    for sx, ex, ez, er, tilt in ((-1.0, -0.075, 2.086, 0.039, -0.14),
                                 (1.0, 0.078, 2.074, 0.034, 0.19)):
        p.append(L.sphere(er, (ex, -0.206, ez), DARK, scale=(1.0, 0.36, 1.0),
                          segments=12, rings=7, name="UllBotóEspantaocells"))
        for e in (-1.0, 1.0):
            dx, dz = cos(tilt + e * 0.72) * er * 1.25, sin(tilt + e * 0.72) * er * 1.25
            p.append(rod((ex - dx, -0.226, ez - dz), (ex + dx, -0.226, ez + dz),
                         0.0075, LINEN, 4, "PuntUllEspantaocells"))
        # Celles de corda ondulades.
        p.append(curved_tube(p, [(ex - 0.05, -0.215, ez + er + 0.028),
                                 (ex, -0.222, ez + er + 0.047),
                                 (ex + 0.05, -0.215, ez + er + 0.024)],
                             [0.008, 0.009, 0.007], WOOD_D, segs=4,
                             name="CellaCorda"))
    # Nas de sac nuat.
    p.append(L.sphere(0.037, (0.005, -0.206, 2.02), LINEN, scale=(0.9, 0.9, 1.18),
                      segments=10, rings=6, name="NasSac"))
    p.append(L.torus(0.025, 0.007, (0.005, -0.240, 2.005), (radians(72.0), 0.0, 0.0),
                     ROPE, 10, 4, "PuntNas"))
    # Boca cosida torta amb creus.
    mouth_pts = [(-0.118, -0.203, 1.962), (-0.060, -0.211, 1.944),
                 (0.010, -0.214, 1.948), (0.072, -0.211, 1.936),
                 (0.120, -0.198, 1.962)]
    curved_tube(p, mouth_pts, [0.010, 0.0115, 0.0115, 0.0105, 0.0075],
                WOOD_D, segs=5, name="BocaCosida")
    for k in range(6):
        mx = -0.085 + k * 0.034
        mz = 1.952 - 0.012 * sin(k * 1.1)
        p.append(rod((mx - 0.008, -0.228, mz - 0.022),
                     (mx + 0.008, -0.228, mz + 0.022), 0.0065, LINEN, 4,
                     "PuntBoca"))
    # Pedaç al front del sac amb costura.
    p.append(rbox((0.125, 0.028, 0.105), (0.095, -0.186, 2.195), AWNING,
                  (0.0, radians(12.0), radians(-14.0)), bevel=0.01,
                  name="PedaçCap"))
    for k in range(2):
        p.append(rod((0.05 + k * 0.055, -0.205, 2.26),
                     (0.065 + k * 0.055, -0.205, 2.225), 0.0065, LINEN, 4,
                     "PuntPedaçCap"))

    # Barret de palla vell, tort, amb ala ondulada, copa abonyegada i pedaç.
    hat_start = len(p)

    def brim_pos(u, v):
        a = tau * u
        r = 0.158 + 0.292 * v
        r *= 1.0 + 0.055 * sin(2.0 * a + 0.7) * v
        z = 2.255 - 0.115 * (v ** 1.85) + 0.036 * sin(3.0 * a + 0.5) * v \
            - 0.032 * sin(a + 0.8) * (v ** 1.2)
        return (cos(a) * r * 1.03, sin(a) * r * 0.93 - 0.012, z)

    cloth_grid(p, 28, 5, brim_pos, HAY, thickness=0.014, name="AlaBarret")
    lathe_lobed(p, [(0.190, 0.0), (0.208, 0.06), (0.192, 0.15), (0.150, 0.25),
                    (0.092, 0.33), (0.026, 0.37)],
                HAY, segs=18, lobes=3, lobe_depth=0.04, phase=0.6,
                center=(0.008, -0.006, 2.245), top_center_z=0.355,
                bottom_center_z=0.0, name="CopaBarret")
    p.append(L.torus(0.205, 0.027, (0.008, -0.006, 2.305), (0.0, 0.0, 0.0),
                     CLOTH_D, 20, 6, "CintaBarret"))
    p.append(L.torus(0.209, 0.013, (0.008, -0.006, 2.342), (0.0, 0.0, 0.0),
                     ROPE, 20, 5, "CintaBarretCorda"))
    p.append(L.sphere(0.038, (0.158, -0.12, 2.315), CLOTH_D, scale=(1.1, 0.8, 0.9),
                      segments=8, rings=5, name="NusBarret"))
    p.append(rbox((0.115, 0.026, 0.115), (0.135, -0.135, 2.43), LINEN,
                  (radians(-18.0), radians(22.0), radians(8.0)), bevel=0.01,
                  name="PedaçBarret"))
    for k in range(3):
        p.append(rod((0.09 + k * 0.034, -0.158, 2.475 - k * 0.012),
                     (0.095 + k * 0.034, -0.158, 2.438 - k * 0.012),
                     0.0055, WOOD_D, 4, "PuntPedaçBarret"))
    # Brins de palla sortint de l'ala.
    for k in range(12):
        a = tau * k / 12.0 + rng.uniform(-0.15, 0.15)
        r0 = rng.uniform(0.40, 0.455)
        bx = cos(a) * r0 * 1.03
        by = sin(a) * r0 * 0.93 - 0.012
        bz = 2.255 - 0.115 * ((r0 - 0.158) / 0.292) ** 1.85
        curved_tube(p, [(bx, by, bz), (bx * 1.10, by * 1.10, bz - 0.025),
                        (bx * 1.16 + rng.uniform(-0.04, 0.04),
                         by * 1.16, bz - rng.uniform(0.05, 0.12))],
                    [0.012, 0.008, 0.0025], HAY, segs=4, name="BriBarret")
    _rotate_about(p, hat_start, (0.0, 0.0, 2.25),
                  (radians(-6.0), radians(3.0), radians(3.0)))

    # Corb de fenc posat a l'espatlla dreta, amb bec, ala plegada, cua i potes.
    p.append(L.sphere(0.095, (0.63, -0.025, 1.865), DARK,
                      scale=(1.50, 0.82, 0.86), segments=12, rings=8,
                      name="CosCorb"))
    p.append(L.sphere(0.062, (0.742, -0.035, 1.93), DARK,
                      scale=(0.96, 0.90, 1.15), segments=10, rings=7,
                      name="CollCorb"))
    p.append(L.sphere(0.052, (0.770, -0.050, 2.002), DARK,
                      scale=(1.06, 0.94, 0.92), segments=10, rings=7,
                      name="CapCorb"))
    curved_tube(p, [(0.806, -0.058, 2.002), (0.865, -0.052, 1.994),
                    (0.908, -0.046, 1.972)], [0.026, 0.017, 0.0025],
                WOOD_D, segs=6, name="BecCorb")
    curved_tube(p, [(0.803, -0.054, 1.993), (0.858, -0.049, 1.979)],
                [0.016, 0.002], WOOD_D, segs=5, name="BecCorbBaix")
    for side in (-1.0, 1.0):
        p.append(L.sphere(0.010, (0.792, -0.050 + side * 0.041, 2.017),
                          CREAM, scale=(1.0, 0.55, 1.0), segments=8, rings=5,
                          name="UllCorb"))
        p.append(L.sphere(0.005, (0.795, -0.050 + side * 0.045, 2.017),
                          DARK, segments=6, rings=4, name="Pupil·laCorb"))
    # Ala plegada i plomes.
    p.append(L.sphere(0.068, (0.590, -0.082, 1.855), DARK,
                      scale=(1.55, 0.32, 0.60), segments=10, rings=6,
                      name="AlaCorb"))
    for k in range(3):
        curved_leaf(p, (0.565, -0.060 + k * 0.018, 1.86 - k * 0.01),
                    (-1.0, 0.05 + k * 0.05, -0.22 - k * 0.12),
                    0.19 + k * 0.025, 0.048, DARK, bend=0.015, droop=0.02,
                    thickness=0.006, segs=4, name="PlomaAlaCorb")
    for k in range(3):
        curved_leaf(p, (0.508, -0.030 + k * 0.026, 1.825 - k * 0.01),
                    (-1.0, 0.04 + k * 0.10, -0.28 - k * 0.08),
                    0.20 + k * 0.02, 0.045, DARK, bend=0.012, droop=0.015,
                    thickness=0.006, segs=4, name="PlomaCuaCorb")
    # Potes i urpes agafades a la creu.
    for lx, ly in ((0.585, -0.020), (0.665, 0.010)):
        p.append(rod((lx, ly, 1.795), (lx - 0.005, ly + 0.015, 1.742), 0.012,
                     RUST, 5, "PotaCorb"))
        for toe in (-1.0, 0.0, 1.0):
            p.append(rod((lx - 0.005, ly + 0.015, 1.742),
                         (lx - 0.045 + 0.015 * toe, ly + 0.015 + toe * 0.05, 1.725),
                         0.008, RUST, 4, "UrpaCorb"))
    # Pedres i herba seca a la base del pal.
    for k in range(4):
        a = k * 1.57 + 0.4
        p.append(L.sphere(0.075, (cos(a) * 0.13, 0.06 + sin(a) * 0.12, 0.045),
                          CONC_D, scale=(1.25, 1.0, 0.55), segments=7, rings=4,
                          name="PedraPeuEspantaocells"))
    for k in range(5):
        a = k * 1.26
        curved_tube(p, [(cos(a) * 0.12, 0.06 + sin(a) * 0.11, 0.02),
                        (cos(a) * 0.18, 0.06 + sin(a) * 0.16, 0.14),
                        (cos(a) * 0.22, 0.06 + sin(a) * 0.20, 0.25)],
                    [0.012, 0.008, 0.0025], HAY, segs=4, name="HerbaSecaPeu")
    return finish_ground(p, "RA_Scarecrow")


# ===========================================================================
#  11-14. Cultius: parcel·les de 2,2 x 3,0 m
# ===========================================================================

def _soil_plot(parts, seed=0, ridges=3):
    rng = random.Random(seed)
    parts.append(rbox((2.2, 3.0, 0.16), (0.0, 0.0, 0.08), SOIL, bevel=0.05, name="Parcel·laTerra"))
    # Cantonades de fusta que aguanten la terra.
    for sx in (-1.06, 1.06):
        parts.append(rbox((0.06, 2.92, 0.16), (sx, 0.0, 0.09), WOOD_B, bevel=0.012, name="CantóParcel·la"))
    xs = [-0.68, 0.0, 0.68]
    for rx in xs:
        parts.append(rbox((0.54, 2.78, 0.11), (rx, 0.0, 0.155), SOIL, bevel=0.045, name="CavallóTerra"))
        for k in range(9):
            ty = -1.22 + k * 0.305 + rng.uniform(-0.05, 0.05)
            tx = rx + rng.uniform(-0.13, 0.13)
            parts.append(L.sphere(rng.uniform(0.055, 0.085), (tx, ty, 0.175), SOIL,
                                  scale=(1.35, 1.1, 0.36), segments=6, rings=4,
                                  name="Terrossos"))
    # Alguna pedra petita i males herbes a la vora.
    for i in range(5):
        side = -1 if i % 2 == 0 else 1
        parts.append(L.sphere(0.05 + rng.uniform(0, 0.03),
                              (rng.uniform(-0.8, 0.8), side * rng.uniform(1.34, 1.42), 0.04),
                              CONC_D, scale=(1.3, 1.0, 0.55), segments=6, rings=4,
                              name="PedraParcel·la"))
    return xs


def _crop_tomato_fruit(parts, center, r, name="TomàquetCamp"):
    profile = [(r * 0.30, r * 0.12), (r * 0.72, r * 0.38), (r * 0.96, r * 0.72),
               (r * 1.0, r * 1.05), (r * 0.90, r * 1.4), (r * 0.66, r * 1.68),
               (r * 0.36, r * 1.84)]
    lathe_lobed(parts, profile, FRUIT, segs=10, lobes=5, lobe_depth=0.04,
                top_center_z=r * 1.78, center=center, name=name)
    cx, cy, cz = center
    for k in range(3):
        a = tau * k / 3.0 + (cx * 3.1) % 1.2
        curved_leaf(parts, (cx, cy, cz + r * 1.82),
                    (cos(a), sin(a), -0.25), r * 0.7, r * 0.32, LEAF,
                    bend=0.008, droop=0.02, thickness=0.004, segs=3, name="Calze")
    curved_tube(parts, [(cx, cy, cz + r * 1.80), (cx + 0.012, cy, cz + r * 2.05)],
                [r * 0.12, r * 0.08], LEAF_L, segs=5, name="TijaFruit")


def ra_crop_tomato():
    p = []
    rng = random.Random(52)
    _soil_plot(p, 501)
    for rx in (-0.66, 0.0, 0.66):
        for py in (-0.94, 0.0, 0.94):
            bx = rx + rng.uniform(-0.03, 0.03)
            by = py + rng.uniform(-0.03, 0.03)
            # Tutor de canya, corda i tija principal corbada.
            p.append(L.lathe([(0.019, 0.0), (0.017, 0.12), (0.015, 0.80), (0.011, 1.30),
                              (0.006, 1.34)], WOOD_B, 7, (bx + 0.055, by + 0.05, 0.14),
                             (radians(rng.uniform(-3, 3)), radians(rng.uniform(-3, 3)), 0), 35.0,
                             "TutorTomàquet"))
            p.append(curved_tube(p, [(bx, by, 0.14), (bx + 0.015, by - 0.01, 0.45),
                                      (bx - 0.02, by + 0.015, 0.78),
                                      (bx + 0.01, by, 1.08)],
                                 [0.022, 0.020, 0.017, 0.010], LEAF, segs=6, name="TijaTomàquet"))
            for lz in (0.55, 0.74, 0.93):
                p.append(L.torus(0.04, 0.008, (bx + 0.04, by + 0.04, lz), (0.0, 0.0, 0.0),
                                 ROPE, 8, 4, "LligallTomàquet"))
            # 6 fulles grans corbades al voltant de la tija.
            for li in range(6):
                a = tau * float(li) / 6.0 + rng.uniform(-0.3, 0.3)
                lz = 0.34 + li * 0.13
                d = Vector((cos(a), sin(a), 0.28 + rng.uniform(-0.12, 0.2)))
                curved_leaf(p, (bx + cos(a) * 0.025, by + sin(a) * 0.025, lz), d,
                            rng.uniform(0.26, 0.36), rng.uniform(0.13, 0.18),
                            LEAF if li % 2 == 0 else LEAF_L,
                            bend=rng.uniform(0.05, 0.11), droop=rng.uniform(0.10, 0.19),
                            roll=rng.uniform(-0.35, 0.35), segs=5, name="FullaTomàquet")
            for ti in range(3):
                a = tau * float(ti) / 3.0 + rng.uniform(0.0, 0.8)
                tr = rng.uniform(0.038, 0.052)
                tloc = (bx + cos(a) * rng.uniform(0.10, 0.15),
                        by + sin(a) * rng.uniform(0.10, 0.15),
                        0.48 + ti * 0.20 + rng.uniform(-0.04, 0.04))
                _crop_tomato_fruit(p, tloc, tr)
    return finish_ground(p, "RA_CropTomato")


def ra_crop_cabbage():
    p = []
    rng = random.Random(53)
    _soil_plot(p, 502)
    for rx in (-0.66, 0.0, 0.66):
        for py in (-1.05, -0.35, 0.35, 1.05):
            cx = rx + rng.uniform(-0.025, 0.025)
            cy = py + rng.uniform(-0.025, 0.025)
            core_r = rng.uniform(0.070, 0.080)
            lathe_lobed(p, [(core_r * 0.35, 0.0), (core_r * 0.85, 0.025),
                            (core_r, 0.08), (core_r * 0.92, 0.14), (core_r * 0.55, 0.175)],
                        P_CABBAGE, segs=12, center=(cx, cy, 0.15),
                        top_center_z=0.17, name="CorCol")
            # Fulles exteriors embolcallant el cap (tancades a dalt).
            for li in range(6):
                a0 = tau * float(li) / 6.0 + rng.uniform(-0.2, 0.2)
                wrapped_leaf(p, (cx, cy, 0.15 + 0.090), rng.uniform(0.105, 0.122),
                             radians(148.0), radians(12.0), a0, radians(128.0),
                             P_CABBAGE if li % 2 == 0 else LEAF_L,
                             flare=0.07, curl=0.045, ruffle=0.018, wave=3.0,
                             phase=li * 1.3, thickness=0.007, segs_u=5, segs_v=4,
                             name="FullaColExterior")
            for li in range(3):
                a0 = tau * float(li) / 3.0 + 0.5
                wrapped_leaf(p, (cx, cy, 0.15 + 0.084), 0.082,
                             radians(142.0), radians(5.0), a0, radians(118.0),
                             LEAF_L, flare=0.025, curl=0.03, ruffle=0.008,
                             phase=li * 2.1, thickness=0.006, segs_u=4, segs_v=3,
                             name="FullaColInterior")
    return finish_ground(p, "RA_CropCabbage")


def ra_crop_corn():
    p = []
    rng = random.Random(54)
    _soil_plot(p, 503)
    for rx in (-0.66, 0.0, 0.66):
        for py in (-0.94, 0.0, 0.94):
            bx = rx + rng.uniform(-0.03, 0.03)
            by = py + rng.uniform(-0.03, 0.03)
            h = rng.uniform(1.72, 1.92)
            points = [(bx, by, 0.14), (bx + 0.02, by + 0.02, h * 0.35),
                      (bx - 0.015, by - 0.01, h * 0.65), (bx, by, h)]
            p.append(curved_tube(p, points, [0.045, 0.040, 0.030, 0.016], LEAF, segs=7,
                                 name="TijaBlatDeMorc"))
            # Fulles llargues i corbades en espiral al voltant de la tija.
            for li in range(5):
                a = tau * float(li) / 5.0 + rng.uniform(-0.25, 0.25)
                lz = 0.42 + li * 0.27
                d = Vector((cos(a), sin(a), 0.42 + rng.uniform(-0.12, 0.16)))
                curved_leaf(p, (bx + cos(a) * 0.02, by + sin(a) * 0.02, lz), d,
                            rng.uniform(0.58, 0.74), rng.uniform(0.10, 0.14),
                            LEAF if li % 2 == 0 else LEAF_L,
                            bend=rng.uniform(0.16, 0.24), droop=rng.uniform(0.30, 0.42),
                            roll=rng.uniform(-0.5, 0.5), segs=6, name="FullaBlatDeMorc")
            # Dues panotxes amb beina.
            for ci in range(2):
                ca = tau * float(ci) / 2.0 + rng.uniform(0.3, 1.0)
                cz = 0.92 + ci * 0.22 + rng.uniform(-0.04, 0.04)
                cx = bx + cos(ca) * 0.075
                cy = by + sin(ca) * 0.075
                p.append(L.lathe([(0.006, 0.0), (0.052, 0.025), (0.062, 0.11),
                                  (0.050, 0.20), (0.020, 0.245)],
                                 CORN, 10, (cx, cy, cz), (0, 0, 0), 35.0, "Panís"))
                curved_leaf(p, (bx + cos(ca) * 0.02, by + sin(ca) * 0.02, cz + 0.02),
                            (cos(ca) * 0.28, sin(ca) * 0.28, 0.95),
                            0.24, 0.085, P_HUSK, bend=0.04, droop=0.05, segs=4,
                            name="BeinaPanís")
            # Plomall daurat.
            for ti in range(5):
                a = tau * float(ti) / 5.0 + rng.uniform(-0.2, 0.2)
                p.append(curved_tube(p, [(bx, by, h - 0.02),
                                         (bx + cos(a) * 0.08, by + sin(a) * 0.08, h + 0.10),
                                         (bx + cos(a) * 0.15, by + sin(a) * 0.15, h + 0.20)],
                                     [0.012, 0.009, 0.004], CORN, segs=5, name="Plomall"))
    return finish_ground(p, "RA_CropCorn")


def ra_crop_wheat():
    p = []
    rng = random.Random(55)
    _soil_plot(p, 504)
    for rx in (-0.68, 0.0, 0.68):
        for py in (-1.10, -0.37, 0.37, 1.10):
            cx = rx + rng.uniform(-0.03, 0.03)
            cy = py + rng.uniform(-0.03, 0.03)
            for k in range(9):
                ox = rng.uniform(-0.15, 0.15)
                oy = rng.uniform(-0.15, 0.15)
                h = rng.uniform(0.76, 1.04)
                tilt_x = rng.uniform(-0.12, 0.12)
                tilt_y = rng.uniform(-0.12, 0.12)
                top = Vector((cx + ox + tilt_x * h, cy + oy + tilt_y * h, 0.17 + h))
                base = Vector((cx + ox, cy + oy, 0.17))
                mid = base.lerp(top, 0.55) + Vector((tilt_x * 0.12, tilt_y * 0.12, 0.0))
                p.append(curved_tube(p, [base, mid, top], [0.013, 0.010, 0.006],
                                     WHEAT, segs=4, name="TijaBlat", cap=False))
                p.append(L.sphere(0.060, (top.x + tilt_x * 0.04, top.y + tilt_y * 0.04, top.z + 0.07),
                                  WHEAT, scale=(0.62, 0.62, 1.75), segments=6, rings=4,
                                  name="EspigaBlat"))
                # Arista curta a la punta de l'espiga.
                p.append(rod((top.x, top.y, top.z + 0.15),
                             (top.x + tilt_x * 0.35, top.y + tilt_y * 0.35, top.z + 0.25),
                             0.004, WHEAT, 3, "AristaBlat"))
                if k % 2 == 0:
                    a = rng.uniform(0.0, tau)
                    curved_leaf(p, (base.x, base.y, 0.18),
                                (cos(a), sin(a), 1.1), rng.uniform(0.45, 0.62), 0.035,
                                LEAF_L if k % 4 == 0 else WHEAT, bend=0.10, droop=0.10,
                                roll=rng.uniform(-0.3, 0.3), segs=4, thickness=0.004,
                                name="FullaBlat")
    return finish_ground(p, "RA_CropWheat")


# ===========================================================================
#  15-22. Fruites i verdures (GLB individuals per a la parada i les cistelles)
# ===========================================================================

def ra_produce_tomato():
    p = []
    tomato_fruit(p, (0.0, 0.0, 0.0), 0.067, lobes=5, mat=P_TOMATO, name="Tomàquet")
    return finish_ground(p, "RA_ProduceTomato")


def ra_produce_apple():
    p = []
    r = 0.062
    profile = [(r * 0.30, r * 0.06), (r * 0.72, r * 0.26), (r * 0.95, r * 0.58),
               (r * 1.02, r * 0.96), (r * 0.96, r * 1.34), (r * 0.78, r * 1.68),
               (r * 0.48, r * 1.88), (r * 0.20, r * 1.98)]
    lathe_lobed(p, profile, P_APPLE, segs=22, lobes=5, lobe_depth=0.028,
                top_center_z=r * 1.74, center=(0.0, 0.0, 0.0), name="Poma")
    curved_tube(p, [(0.0, 0.0, r * 1.72), (0.004, 0.0, r * 2.05),
                    (0.018, 0.005, r * 2.32)], [0.007, 0.0055, 0.004],
                WOOD_D, segs=6, name="TijaPoma")
    curved_leaf(p, (0.006, 0.0, r * 2.02), (0.75, 0.35, 0.45), 0.062, 0.032,
                LEAF if False else P_LETTUCE, bend=0.014, droop=0.018,
                thickness=0.004, segs=4, name="FullaPoma")
    return finish_ground(p, "RA_ProduceApple")


def ra_produce_melon():
    p = []
    r = 0.150
    # Meló de Totana: ovalat, amb dotze costelles i sis franges verdes
    # ondulades sobre una pell groc-verda. Dues malles de material PBR.
    profile = [(r * 0.22, 0.006), (r * 0.62, 0.020), (r * 0.90, 0.052),
               (r * 1.00, 0.098), (r * 0.98, 0.145), (r * 0.82, 0.185),
               (r * 0.48, 0.212)]
    def stripe(a_mid, t_mid):
        # Sis franges amples amb vores ondulades; els clots queden clars.
        wav = 0.36 * sin(2.0 * a_mid + 1.3 * t_mid) + 0.18 * sin(5.0 * t_mid)
        return 1 if cos(6.0 * a_mid + wav) > 0.10 else 0
    lathe_striped(p, profile, [P_MELON, P_MELON_STRIPE], stripe, segs=48,
                  lobes=12, lobe_depth=0.035, top_center_z=0.202,
                  bottom_center_z=0.0, center=(0.0, 0.0, 0.0),
                  phase=0.35, name="Meló")
    # Cicatriu del peduncle i tija gruixuda i corba.
    p.append(L.lathe([(0.032, 0.0), (0.040, 0.010), (0.028, 0.022)],
                     WOOD_B, 12, (0.0, 0.0, 0.198), (0, 0, 0), 35.0,
                     "CicatriuMeló"))
    curved_tube(p, [(0.0, 0.0, 0.198), (0.012, 0.006, 0.236),
                    (0.038, 0.016, 0.270)], [0.025, 0.020, 0.014],
                WOOD_B, segs=8, name="TijaMeló")
    # Fulles grans de meloner i un circell cargolat.
    for k in range(2):
        a = -0.65 + k * 1.25
        curved_leaf(p, (0.012, 0.004, 0.236), (cos(a) * 0.7, sin(a) * 0.7, 0.22),
                    0.17 + 0.02 * k, 0.145 - 0.02 * k,
                    LEAF if k % 2 == 0 else LEAF_L, bend=0.045, droop=0.075,
                    roll=0.25 - 0.4 * k, segs=6, name="FullaMeló")
    curved_tube(p, [(0.020, 0.012, 0.228), (0.060, 0.030, 0.236),
                    (0.090, 0.058, 0.218), (0.070, 0.086, 0.205),
                    (0.040, 0.078, 0.213), (0.052, 0.052, 0.228)],
                [0.006, 0.005, 0.0045, 0.004, 0.0035, 0.0025],
                WOOD_B, segs=5, name="CircellMeló")
    return finish_ground(p, "RA_ProduceMelon")


def ra_produce_pepper():
    p = []
    r = 0.056
    profile = [(r * 0.38, 0.006), (r * 0.75, 0.022), (r * 0.98, 0.050),
               (r * 1.04, 0.082), (r * 0.98, 0.115), (r * 0.82, 0.145),
               (r * 0.56, 0.168), (r * 0.28, 0.178)]
    lathe_lobed(p, profile, P_PEPPER, segs=20, lobes=3, lobe_depth=0.075,
                top_center_z=0.170, bottom_center_z=0.0, center=(0.0, 0.0, 0.0),
                name="Pebrot")
    curved_tube(p, [(0.0, 0.0, 0.170), (0.006, 0.0, 0.198),
                    (0.024, 0.005, 0.226)], [0.012, 0.010, 0.008],
                LEAF, segs=6, name="TijaPebrot")
    for k in range(4):
        a = tau * k / 4.0 + 0.3
        curved_leaf(p, (0.0, 0.0, 0.138), (cos(a), sin(a), -0.15), 0.048, 0.034,
                    LEAF, bend=0.006, droop=0.012, thickness=0.004, segs=3,
                    name="CalzePebrot")
    return finish_ground(p, "RA_ProducePepper")


def ra_produce_cabbage():
    p = []
    r = 0.105
    lathe_lobed(p, [(r * 0.35, 0.012), (r * 0.82, 0.035), (r * 0.98, 0.085),
                    (r * 0.90, 0.142), (r * 0.58, 0.176)],
                P_CABBAGE, segs=16, center=(0.0, 0.0, 0.005),
                top_center_z=0.180, name="CorCol")
    for li in range(8):
        a0 = tau * float(li) / 8.0 + (0.2 if li % 2 == 0 else 0.0)
        wrapped_leaf(p, (0.0, 0.0, 0.100), r * (1.06 if li % 2 == 0 else 1.00),
                     radians(150.0), radians(10.0), a0, radians(132.0),
                     P_CABBAGE if li % 2 == 0 else LEAF_L,
                     flare=0.085, curl=0.05, ruffle=0.024, wave=3.0,
                     phase=li * 1.37, thickness=0.008, segs_u=6, segs_v=4,
                     name="FullaCol")
    for li in range(4):
        a0 = tau * float(li) / 4.0 + 0.55
        wrapped_leaf(p, (0.0, 0.0, 0.104), r * 0.80,
                     radians(146.0), radians(4.0), a0, radians(124.0),
                     LEAF_L, flare=0.03, curl=0.03, ruffle=0.010, phase=li * 1.9,
                     thickness=0.006, segs_u=4, segs_v=3, name="FullaColInterior")
    return finish_ground(p, "RA_ProduceCabbage", center_xy=False)


def ra_produce_lettuce():
    p = []
    r = 0.088
    lathe_lobed(p, [(r * 0.35, 0.012), (r * 0.85, 0.035), (r * 0.96, 0.075),
                    (r * 0.80, 0.125), (r * 0.42, 0.150)],
                P_LETTUCE, segs=14, center=(0.0, 0.0, 0.005),
                top_center_z=0.152, name="CorEnciam")
    for li in range(9):
        a0 = tau * float(li) / 9.0 + (0.15 if li % 2 else 0.0)
        wrapped_leaf(p, (0.0, 0.0, 0.082), r * (1.14 if li % 3 == 0 else 1.04),
                     radians(146.0), radians(16.0), a0, radians(132.0),
                     P_LETTUCE if li % 2 == 0 else LEAF_L,
                     flare=0.12, curl=0.10, ruffle=0.045, wave=4.0,
                     phase=li * 1.1, thickness=0.006, segs_u=7, segs_v=4,
                     name="FullaEnciam")
    for li in range(4):
        a0 = tau * float(li) / 4.0 + 0.3
        wrapped_leaf(p, (0.0, 0.0, 0.09), r * 0.74,
                     radians(142.0), radians(5.0), a0, radians(115.0),
                     LEAF, flare=0.05, curl=0.05, ruffle=0.015, phase=li * 1.7,
                     thickness=0.005, segs_u=4, segs_v=3, name="FullaEnciamInterior")
    return finish_ground(p, "RA_ProduceLettuce")


def ra_produce_corn():
    p = []
    # Panotxa tombada sobre el terra, amb grans en relleu i beines.
    segs = 22
    rows = 20
    half_len = 0.098
    center_z = 0.043
    verts = []
    rings = []
    for i in range(rows + 1):
        t = float(i) / float(rows)
        x = -half_len + 2.0 * half_len * t
        base_r = 0.036 * (max(0.0, sin(pi * min(1.0, max(0.0, 0.05 + t * 0.92)))) ** 0.34)
        ring = []
        for j in range(segs):
            a = tau * float(j) / float(segs)
            kernel = 1.0 + 0.055 * cos(11.0 * a + (0.0 if i % 2 == 0 else 0.28)) \
                * (0.55 + 0.45 * cos(2.0 * pi * t * 8.0))
            rr = max(0.002, base_r * kernel)
            ring.append(len(verts))
            verts.append((x, rr * cos(a), center_z + rr * sin(a)))
        rings.append(ring)
    faces = []
    for i in range(rows):
        for j in range(segs):
            faces.append((rings[i][j], rings[i][(j + 1) % segs],
                          rings[i + 1][(j + 1) % segs], rings[i + 1][j]))
    c0 = len(verts)
    verts.append((-half_len - 0.008, 0.0, center_z))
    for j in range(segs):
        faces.append((c0, rings[0][j], rings[0][(j + 1) % segs]))
    c1 = len(verts)
    verts.append((half_len + 0.008, 0.0, center_z))
    for j in range(segs):
        faces.append((c1, rings[-1][(j + 1) % segs], rings[-1][j]))
    make_mesh(p, "Panotxa", verts, faces, P_CORN)
    # Beines que embolcallen la panotxa i s'obren a la punta.
    for k in range(4):
        a = tau * float(k) / 4.0 + 0.3
        y0 = cos(a) * 0.030
        z0 = center_z + sin(a) * 0.030
        d = Vector((1.0, cos(a) * 0.16 + 0.05 * sin(a), sin(a) * 0.10 + 0.06))
        curved_leaf(p, (-half_len - 0.012, y0, z0), d, 0.195, 0.095, P_HUSK,
                    bend=0.028, droop=0.018, roll=(a * 0.15), segs=6,
                    thickness=0.008, name="BeinaBlatDeMorc")
    for k in range(3):
        a = tau * float(k) / 3.0 + 0.9
        cz = max(0.020, center_z + sin(a) * 0.036)
        curved_leaf(p, (half_len * 0.35, cos(a) * 0.036, cz),
                    (-0.55 + 0.4 * cos(a), cos(a) * 0.55, 0.26 + 0.18 * (sin(a) + 1.0)),
                    0.11, 0.060, P_HUSK, bend=0.018, droop=0.025, segs=4,
                    thickness=0.006, name="BeinaOberta")
    for k in range(5):
        a = tau * float(k) / 5.0 + 0.2
        y0 = cos(a) * 0.012
        z0 = center_z + sin(a) * 0.012
        curved_tube(p, [(half_len - 0.006, y0, z0),
                        (half_len + 0.045, y0 * 1.8, z0 + 0.018),
                        (half_len + 0.075, y0 * 2.4, z0 + 0.030)],
                    [0.004, 0.003, 0.0015], WHEAT, segs=4, name="SedaBlatDeMorc")
    return finish_ground(p, "RA_ProduceCorn")


def ra_produce_carrot():
    p = []
    # Pastanaga tombada al llarg de l'eix X.
    segs = 16
    rows = 18
    x0, x1 = -0.080, 0.085
    verts = []
    rings = []
    for i in range(rows + 1):
        t = float(i) / float(rows)
        x = x0 + (x1 - x0) * t
        base_r = 0.034 * ((1.0 - t) ** 0.72) + 0.0035
        ring = []
        for j in range(segs):
            a = tau * float(j) / float(segs)
            anella = 1.0 + 0.035 * sin(t * pi * 9.0)
            rr = max(0.002, base_r * anella)
            ring.append(len(verts))
            verts.append((x, rr * cos(a), 0.034 + rr * sin(a)))
        rings.append(ring)
    faces = []
    for i in range(rows):
        for j in range(segs):
            faces.append((rings[i][j], rings[i][(j + 1) % segs],
                          rings[i + 1][(j + 1) % segs], rings[i + 1][j]))
    c0 = len(verts)
    verts.append((x0 - 0.006, 0.0, 0.034))
    for j in range(segs):
        faces.append((c0, rings[0][j], rings[0][(j + 1) % segs]))
    c1 = len(verts)
    verts.append((x1 + 0.008, 0.0, 0.034))
    for j in range(segs):
        faces.append((c1, rings[-1][(j + 1) % segs], rings[-1][j]))
    make_mesh(p, "Pastanaga", verts, faces, P_CARROT)
    # Corona de fulles verdes.
    for k in range(7):
        a = tau * float(k) / 7.0 + 0.25
        d = Vector((-0.95, cos(a) * 0.42, 0.55 + 0.15 * sin(a)))
        curved_leaf(p, (x0 - 0.002, cos(a) * 0.018, 0.042 + sin(a) * 0.014), d,
                    0.10 + 0.035 * (k % 3 == 0), 0.024, LEAF if k % 2 else LEAF_L,
                    bend=0.015, droop=0.035, roll=a * 0.1, segs=4,
                    thickness=0.005, name="FullaPastanaga")
    return finish_ground(p, "RA_ProduceCarrot")


# ===========================================================================
#  Registre i execució
# ===========================================================================

BUILDERS = [
    ("RA_RanchHouse", ra_ranch_house),
    ("RA_RanchShack", ra_ranch_shack),
    ("RA_HouseWall", ra_house_wall),
    ("RA_HouseWindowShutter", ra_house_window_shutter),
    ("RA_HouseDoor", ra_house_door),
    ("RA_HouseRoof", ra_house_roof),
    ("RA_HouseChimney", ra_house_chimney),
    ("RA_RanchBarn", ra_ranch_barn),
    ("RA_FarmStand", ra_farm_stand),
    ("RA_FenceSegment", ra_fence_segment),
    ("RA_FenceGate", ra_fence_gate),
    ("RA_Trough", ra_trough),
    ("RA_HayBale", ra_hay_bale),
    ("RA_WaterPump", ra_water_pump),
    ("RA_PumpRotor", ra_pump_rotor),
    ("RA_Scarecrow", ra_scarecrow),
    ("RA_CropTomato", ra_crop_tomato),
    ("RA_CropCabbage", ra_crop_cabbage),
    ("RA_CropCorn", ra_crop_corn),
    ("RA_CropWheat", ra_crop_wheat),
    ("RA_ProduceTomato", ra_produce_tomato),
    ("RA_ProduceApple", ra_produce_apple),
    ("RA_ProduceMelon", ra_produce_melon),
    ("RA_ProducePepper", ra_produce_pepper),
    ("RA_ProduceCabbage", ra_produce_cabbage),
    ("RA_ProduceLettuce", ra_produce_lettuce),
    ("RA_ProduceCorn", ra_produce_corn),
    ("RA_ProduceCarrot", ra_produce_carrot),
]


def run(restart=True, only=None):
    """Genera el kit. `only` pot ser una llista de noms de GLB a regenerar."""
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    setup_materials()
    L.ROOT = RB.RANCH_ROOT
    objs = []
    for name, fn in BUILDERS:
        if only and name not in only:
            continue
        print("=== BUILD", name)
        objs.append(fn())
    return objs
