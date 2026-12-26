"""Pieces i constructors reutilitzables de cases rurals (Blender).

Aquest mòdul separa les peces d'una casa (porta, finestra amb porticons,
teulada de teula, xemeneia i panell de paret) de la casa sencera. Així:

  - `RA_RanchHouse` continua sent la casa rural bonica (reutilitzable en
    altres llocs) i es construeix amb els mateixos mòduls.
  - Els mòduls s'exporten també com a GLB solts (`RA_HouseWall`,
    `RA_HouseWindowShutter`, `RA_HouseDoor`, `RA_HouseRoof`,
    `RA_HouseChimney`) per muntar cases noves.
  - `ranch_shack_builder.py` munta la xavola post-apocalíptica de Paco
    reutilitzant la porta, la finestra i la xemeneia (amb desgast).

Totes les peces miren cap a -Y de Blender (Godot +Z) i tenen la base a Z=0
quan s'exporten com a GLB independent.
"""
import random
from math import radians, sin, cos, atan2, sqrt, pi, tau

from mathutils import Vector, Matrix, Euler

from ranch_build_lib import (
    L, PLASTER, ROOF, HAY, LEAF, LEAF_L, WOOD, WOOD_B, WOOD_D, CORR, RUST,
    IRON, CONC, CONC_D, BRICK, GLASS, GLASS_D, CREAM, ROPE,
    rbox, beam, rod, curved_leaf, curved_tube, cloth_grid, finish_ground,
)


# ===========================================================================
#  Ajudants de transformació i detall
# ===========================================================================

def _place(parts, start, loc=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0)):
    """Aplica translació + rotació (radians, XYZ) a les peces creades des de `start`."""
    import bpy
    bpy.context.view_layer.update()
    m = Matrix.Translation(Vector(loc)) @ Euler(rot, "XYZ").to_matrix().to_4x4()
    for obj in parts[start:]:
        obj.matrix_world = m @ obj.matrix_world


def _rotate_about(parts, start, pivot, rot):
    """Rota les peces creades des de `start` al voltant de `pivot`."""
    import bpy
    bpy.context.view_layer.update()
    pv = Vector(pivot)
    m = Matrix.Translation(pv) @ Euler(rot, "XYZ").to_matrix().to_4x4() \
        @ Matrix.Translation(-pv)
    for obj in parts[start:]:
        obj.matrix_world = m @ obj.matrix_world


def _nail(parts, p, mat=IRON, r=0.012, h=0.035, axis=(0.0, 1.0, 0.0), name="Clau"):
    a = Vector(axis).normalized()
    p0 = Vector(p) - a * h * 0.5
    return rod(p0, p0 + a * h, r, mat, 5, name)


def _leaf_cluster(parts, base, count, length, width, seed=0, mat=LEAF,
                  mat2=LEAF_L, lift=0.6, name="Planta"):
    rng = random.Random(seed)
    bx, by, bz = base
    for i in range(count):
        a = tau * float(i) / float(count) + rng.uniform(-0.18, 0.18)
        d = Vector((cos(a), sin(a), lift + rng.uniform(-0.15, 0.18)))
        curved_leaf(parts, (bx + cos(a) * 0.02, by + sin(a) * 0.02, bz), d,
                    length * rng.uniform(0.82, 1.12), width * rng.uniform(0.82, 1.12),
                    mat if i % 2 == 0 else mat2, bend=rng.uniform(0.05, 0.11),
                    droop=rng.uniform(0.08, 0.16), roll=rng.uniform(-0.25, 0.25),
                    name=name)


def _trim(prefix, name):
    return (prefix + "_" + name) if prefix else name


# ===========================================================================
#  Porta de fusta amb plafons (reutilitzable / amb desgast)
# ===========================================================================

def add_house_door(parts, origin=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0),
                   weathered=False, name_prefix=""):
    """Porta de 1,50 x 2,46 m amb marc, plafons, frontisses i tirador.

    Coordenades locals: el pla de la paret és Y=0, la base de terra Z=0 i la
    porta mira cap a -Y. Els desplaçaments Y negatius són cap a fora.
    """
    start = len(parts)
    nm = lambda s: _trim(name_prefix, s)
    frame_mat = WOOD_B if weathered else WOOD_D
    door_mat = WOOD_B if weathered else WOOD
    panel_mat = WOOD_D if weathered else WOOD_D
    parts.append(rbox((1.50, 0.13, 2.46), (0.0, -0.04, 1.53), frame_mat,
                      bevel=0.02, name=nm("MarcPorta")))
    parts.append(rbox((1.18, 0.09, 2.16), (0.0, -0.105, 1.45), door_mat,
                      bevel=0.018, name=nm("Porta")))
    parts.append(rbox((1.02, 0.035, 0.92), (0.0, -0.155, 0.86), panel_mat,
                      bevel=0.012, name=nm("PlafoBaix")))
    parts.append(rbox((1.02, 0.035, 1.02), (0.0, -0.155, 1.93), panel_mat,
                      bevel=0.012, name=nm("PlafoAlt")))
    parts.append(rbox((0.66, 0.04, 0.52), (0.0, -0.18, 2.02),
                      WOOD_B if weathered else WOOD, bevel=0.01,
                      name=nm("PlafoAltInterior")))
    parts.append(rbox((1.58, 0.40, 0.08), (0.0, -0.24, 0.18), CONC_D,
                      bevel=0.012, name=nm("LlindaPorta")))
    for hz in (0.55, 1.95):
        parts.append(rbox((0.06, 0.10, 0.28), (-0.62, -0.14, hz),
                          RUST if weathered else RUST, bevel=0.01,
                          name=nm("FrontissaPorta")))
        _nail(parts, (-0.62, -0.19, hz), IRON, 0.014, 0.02, (0, 1, 0),
              nm("CargolFrontissa"))
    if weathered:
        # Tirador senzill de ferro rovellat i posts clavant la porta.
        parts.append(rbox((0.10, 0.045, 0.26), (0.40, -0.20, 1.38), RUST,
                          bevel=0.01, name=nm("ManetaFerro")))
        parts.append(L.torus(0.07, 0.016, (0.40, -0.28, 1.31),
                             (radians(90.0), 0.0, 0.0), IRON, 12, 5,
                             nm("AnellaPorta")))
        b1z = 1.34
        parts.append(rbox((0.17, 0.045, 2.12), (-0.12, -0.235, b1z),
                          WOOD_B, (0.0, radians(19.0), 0.0), bevel=0.012,
                          name=nm("TaulóClavat1")))
        parts.append(rbox((0.15, 0.045, 1.72), (0.18, -0.255, 1.08),
                          WOOD, (0.0, radians(-14.0), 0.0), bevel=0.012,
                          name=nm("TaulóClavat2")))
        for bx, bz in ((-0.42, 0.88), (0.18, 1.64), (0.36, 0.78),
                       (-0.32, 1.92)):
            _nail(parts, (bx, -0.285, bz), IRON, 0.016, 0.045, (0, 1, 0),
                  nm("ClauTauló"))
    else:
        parts.append(L.sphere(0.055, (0.42, -0.20, 1.42), WOOD, scale=(0.85, 0.85, 1.0),
                              segments=10, rings=6, name=nm("EscutTirador")))
        parts.append(L.torus(0.085, 0.018, (0.42, -0.28, 1.36),
                             (radians(90.0), 0.0, 0.0), IRON, 14, 6,
                             nm("TiradorPorta")))
    _place(parts, start, origin, rot)


# ===========================================================================
#  Finestra amb marc, reixes i porticons de lamel·les (reutilitzable)
# ===========================================================================

def add_house_window(parts, origin=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0),
                     weathered=False, name_prefix="", backing=True):
    """Finestra de 1,44 x 1,40 m amb porticons oberts i reixa.

    Origen local al centre de la finestra sobre el pla de la paret (Y=0);
    la finestra mira cap a -Y. `backing` afegeix un petit pedaç de paret al
    darrere perquè el GLB solt es pugui reutilitzar tal qual.
    """
    start = len(parts)
    nm = lambda s: _trim(name_prefix, s)
    if backing:
        parts.append(rbox((2.42, 0.10, 1.62), (0.0, 0.06, 0.0), PLASTER,
                          bevel=0.02, name=nm("PedaçParetFinestra")))
    frame_mat = WOOD_B if weathered else CREAM
    parts.append(rbox((1.44, 0.09, 1.40), (0.0, -0.03, 0.0), frame_mat,
                      bevel=0.015, name=nm("MarcFinestra")))
    parts.append(rbox((1.14, 0.06, 1.10), (0.0, -0.065, 0.0),
                      GLASS_D if weathered else GLASS, bevel=0.008,
                      name=nm("Vidre")))
    parts.append(rbox((0.05, 0.06, 1.10), (0.0, -0.10, 0.0), frame_mat,
                      bevel=0.006, name=nm("MainellV")))
    parts.append(rbox((1.14, 0.06, 0.05), (0.0, -0.10, 0.0), frame_mat,
                      bevel=0.006, name=nm("MainellH")))
    parts.append(rbox((1.60, 0.25, 0.11), (0.0, -0.13, -0.70), CONC,
                      bevel=0.015, name=nm("Ampit")))
    bar_mat = RUST if weathered else IRON
    for bi, bx in enumerate((-0.38, 0.0, 0.38)):
        if weathered and bi == 1:
            continue
        parts.append(rod((bx, -0.14, -0.53), (bx, -0.14, 0.53), 0.018,
                         bar_mat, 6, nm("ReixaFinestra")))
    for bz in (-0.24, 0.25):
        parts.append(rod((-0.60, -0.14, bz), (0.60, -0.14, bz), 0.016,
                         bar_mat, 6, nm("TravessaReixa")))
    for side in (-1.0, 1.0):
        sh_start = len(parts)
        sx = side * 0.96
        parts.append(rbox((0.45, 0.075, 1.28), (sx, -0.065, 0.0),
                          WOOD_B if weathered else WOOD, bevel=0.012,
                          name=nm("Portico")))
        parts.append(rbox((0.36, 0.045, 0.10), (sx, -0.12, 0.0), WOOD_D,
                          bevel=0.008, name=nm("TravessaPortico")))
        for k in range(6):
            if weathered and side > 0.0 and k in (1, 4):
                continue
            parts.append(rbox((0.36, 0.032, 0.115), (sx, -0.135, -0.52 + k * 0.205),
                              WOOD_D, (radians(-24.0), 0.0, 0.0), bevel=0.006,
                              name=nm("Lamel·laPortico")))
        if weathered and side > 0.0:
            # Porticó despenjat, girat dins seu pla i amb frontissa rovellada.
            _rotate_about(parts, sh_start, (sx, -0.065, 0.0),
                          (0.0, radians(17.0), radians(3.0)))
            parts.append(rbox((0.06, 0.10, 0.20), (sx - 0.16, -0.06, 0.52),
                              RUST, bevel=0.01, name=nm("FrontissaTrencada")))
        elif weathered:
            parts.append(rbox((0.06, 0.10, 0.18), (sx + 0.16, -0.06, -0.52),
                              RUST, bevel=0.01, name=nm("FrontissaRovellada")))
    if weathered:
        # Taulons clavant la finestra i un vidre trencat suggerit amb fils.
        parts.append(rbox((1.68, 0.045, 0.16), (0.0, -0.205, 0.20), WOOD_B,
                          (0.0, radians(13.0), 0.0), bevel=0.01,
                          name=nm("TaulóFinestra1")))
        parts.append(rbox((1.58, 0.045, 0.15), (0.04, -0.225, -0.16), WOOD,
                          (0.0, radians(-19.0), 0.0), bevel=0.01,
                          name=nm("TaulóFinestra2")))
        for bx, bz in ((-0.55, 0.29), (0.52, 0.09), (-0.42, -0.31),
                       (0.50, -0.37)):
            _nail(parts, (bx, -0.26, bz), IRON, 0.016, 0.045, (0, 1, 0),
                  nm("ClauFinestra"))
    _place(parts, start, origin, rot)


# ===========================================================================
#  Xemeneia de maó (reutilitzable / amb desgast)
# ===========================================================================

def add_house_chimney(parts, origin=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0),
                      weathered=False, name_prefix=""):
    """Xemeneia de 0,72 x 0,72 x 1,62 m amb corona i pots de fang."""
    start = len(parts)
    nm = lambda s: _trim(name_prefix, s)
    parts.append(rbox((0.80, 0.80, 0.18), (0.0, 0.0, 0.09), BRICK,
                      bevel=0.02, name=nm("SocalXemeneia")))
    parts.append(rbox((0.72, 0.72, 1.48), (0.0, 0.0, 0.88), BRICK,
                      bevel=0.022, name=nm("Xemeneia")))
    parts.append(rbox((0.82, 0.82, 0.10), (0.0, 0.0, 1.59), BRICK,
                      bevel=0.016, name=nm("CollXemeneia")))
    parts.append(rbox((0.88, 0.88, 0.12), (0.0, 0.0, 1.68), CONC,
                      bevel=0.015, name=nm("CoronaXemeneia")))
    # Dos pots de fang; si està desgastada, un de trencat i tort.
    parts.append(L.lathe([(0.105, 0.0), (0.12, 0.08), (0.10, 0.26), (0.115, 0.30)],
                         ROOF, 12, (-0.16, 0.0, 1.74), (0, 0, 0), 35.0,
                         nm("PotXemeneia")))
    if weathered:
        parts.append(L.lathe([(0.11, 0.0), (0.125, 0.06), (0.095, 0.14)],
                             ROOF, 12, (0.15, 0.02, 1.74),
                             (radians(7.0), radians(-11.0), 0.0), 35.0,
                             nm("PotXemeneiaTrencat")))
        # Esquerda i grapa de ferro.
        parts.append(rod((0.11, -0.368, 1.42), (0.02, -0.368, 0.92), 0.010, CONC_D, 4,
                         nm("EsquerdaXemeneia")))
        parts.append(rbox((0.10, 0.035, 0.045), (0.06, -0.37, 1.04), RUST,
                          bevel=0.008, name=nm("GrapaXemeneia")))
    else:
        parts.append(L.lathe([(0.105, 0.0), (0.12, 0.08), (0.10, 0.26), (0.115, 0.30)],
                             ROOF, 12, (0.16, 0.0, 1.74), (0, 0, 0), 35.0,
                             nm("PotXemeneia2")))
    _place(parts, start, origin, rot)


# ===========================================================================
#  Teulada de teula a dues aigües (reutilitzable / amb teules perdudes)
# ===========================================================================

def add_house_roof(parts, origin=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0),
                   width=11.95, half_span=4.10, rise=1.30, tile_cols=14,
                   tile_rows=4, ridge_tiles=13, gable_half=None, gable_x=None,
                   gable_thick=0.26, gutter=True, weathered=False, seed=0,
                   name_prefix=""):
    """Teulada a dues aigües amb teules corbes reals.

    Origen local: centre de la línia de carener a l'altura de l'eave (Z=0);
    el carener puja `rise` i les aigües baixen fins a Z=0 a ±Y `half_span`.
    """
    start = len(parts)
    nm = lambda s: _trim(name_prefix, s)
    rng = random.Random(seed)
    angle = atan2(rise, half_span)
    slope_len = sqrt(half_span * half_span + rise * rise)
    ridge_z = rise
    ns, nc = sin(angle), cos(angle)

    def roof_pt(side, x, s, off=0.0):
        base = Vector((x, side * half_span * s, ridge_z - rise * s))
        n = Vector((0.0, side * ns, nc))
        return base + n * off

    for side in (-1.0, 1.0):
        mid = roof_pt(side, 0.0, 0.5, 0.02)
        parts.append(rbox((width, slope_len + 0.12, 0.16), mid, ROOF,
                          (-side * angle, 0.0, 0.0), bevel=0.02,
                          name=nm("Teulada")))
        tile_span = max(0.1, width - 0.70)
        step_x = tile_span / max(1, tile_cols - 1)
        step_s = 0.98 / float(max(1, tile_rows))
        for col in range(tile_cols):
            tx = -tile_span * 0.5 + col * step_x
            for row in range(tile_rows):
                if weathered and rng.random() < 0.26:
                    continue
                s0 = 0.02 + row * step_s
                s1 = s0 + step_s * 1.16
                q0 = roof_pt(side, tx, s0, 0.105)
                q1 = roof_pt(side, tx, s1, 0.105)
                parts.append(L.cylinder(0.074, (q1 - q0).length, q0,
                                        (q1 - q0).normalized().to_track_quat("Z", "Y").to_euler(),
                                        ROOF, 8, 0.0, 30.0, nm("TeulaCorbada")))
        if gutter and not (weathered and side < 0.0):
            e0 = roof_pt(side, -width * 0.49, 1.0, 0.02)
            e1 = roof_pt(side, width * 0.49, 1.0, 0.02)
            parts.append(rod(e0 + Vector((0.0, side * 0.16, -0.04)),
                             e1 + Vector((0.0, side * 0.16, -0.04)),
                             0.065, RUST, 8, nm("CanaloTeulada")))
    # Teules de carener individuals.
    ridge_span = max(0.1, width - 1.05)
    rstep = ridge_span / max(1, ridge_tiles - 1)
    for i in range(ridge_tiles):
        if weathered and rng.random() < 0.22:
            continue
        tx = -ridge_span * 0.5 + i * rstep
        if weathered:
            parts.append(L.cylinder(0.115, 0.93, (tx, 0.0, ridge_z + 0.16),
                                    (0.0, pi * 0.5, 0.0), ROOF, 10, 0.018, 38.0,
                                    nm("TeulaCarena")))
        else:
            parts.append(L.cylinder(0.115, 0.93, (tx, 0.0, ridge_z + 0.16),
                                    (0.0, pi * 0.5, 0.0), ROOF, 10, 0.018, 38.0,
                                    nm("TeulaCarena")))
    if gable_half is not None:
        gx = gable_x if gable_x is not None else (width * 0.5 - 0.28)
        pts = [(-gable_half, -0.02), (gable_half, -0.02), (0.0, ridge_z - 0.02)]
        for sx in (-gx, gx):
            parts.append(L.prism_xz(pts, gable_thick, 0.0, PLASTER, 0.0,
                                    (sx, 0.0, 0.0), (0.0, 0.0, radians(90.0)),
                                    nm("Fronto")))
    _place(parts, start, origin, rot)


# ===========================================================================
#  Panell de paret reutilitzable
# ===========================================================================

def add_house_wall(parts, origin=(0.0, 0.0, 0.0), rot=(0.0, 0.0, 0.0),
                   width=3.0, height=3.0, thick=0.26, name_prefix=""):
    """Panell de paret de guix amb sòcol de pedra i faixa de maó vist."""
    start = len(parts)
    nm = lambda s: _trim(name_prefix, s)
    parts.append(rbox((width + 0.04, thick + 0.04, 0.32), (0.0, 0.0, 0.16),
                      CONC, bevel=0.022, name=nm("SocolParet")))
    wh = height - 0.28
    parts.append(rbox((width, thick, wh), (0.0, 0.0, 0.28 + wh * 0.5),
                      PLASTER, bevel=0.032, name=nm("ParetGuix")))
    parts.append(rbox((width * 0.62, 0.035, 0.36), (-width * 0.12, -thick * 0.5 - 0.018, 0.48),
                      BRICK, bevel=0.010, name=nm("FaixaMao")))
    rng = random.Random(17)
    for r in range(2):
        for c in range(5):
            ox = -width * 0.12 - width * 0.26 + c * 0.29 + (0.14 if r else 0.0)
            parts.append(rbox((0.25, 0.022, 0.13),
                              (ox, -thick * 0.5 - 0.040, 0.36 + r * 0.18 + rng.uniform(-0.008, 0.008)),
                              BRICK if (r + c) % 3 else CONC, bevel=0.006,
                              name=nm("Mao")))
    _place(parts, start, origin, rot)


# ===========================================================================
#  Casa rural bonica (reutilitzable per a altres llocs)
# ===========================================================================

def ra_ranch_house():
    p = []
    wx, wy, wh = 10.6, 7.0, 3.0
    p.append(rbox((10.86, 7.26, 0.36), (0.0, 0.0, 0.18), CONC, bevel=0.03, name="Socol"))
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            for i in range(4):
                long_q = (i % 2 == 0)
                p.append(rbox((0.30 if long_q else 0.20, 0.20 if long_q else 0.30, 0.17),
                              (sx * 5.23, sy * 3.43, 0.10 + i * 0.18),
                              CONC if i % 2 else CONC_D, bevel=0.015, name="Quio"))
    p.append(rbox((wx, wy, wh), (0.0, 0.0, 1.80), PLASTER, bevel=0.035, name="CosCasa"))
    rng = random.Random(121)
    for bx in (-4.0, 4.0):
        p.append(rbox((1.85, 0.075, 0.40), (bx, -3.535, 0.58), BRICK, bevel=0.01, name="FaixaMao"))
        for r in range(2):
            for c in range(6):
                ox = bx - 0.76 + c * 0.30 + (0.15 if r % 2 else 0.0)
                if abs(ox - bx) > 0.86:
                    continue
                p.append(rbox((0.26, 0.035, 0.14),
                              (ox, -3.585, 0.43 + r * 0.19 + rng.uniform(-0.01, 0.01)),
                              BRICK if (r + c) % 3 else CONC, bevel=0.008, name="Mao"))
    p.append(rbox((0.08, 2.3, 0.40), (5.335, 1.8, 0.58), BRICK, bevel=0.01, name="FaixaMaoLateral"))
    p.append(rbox((11.02, 0.18, 0.18), (0.0, -3.56, 3.10), WOOD_D, bevel=0.018, name="MotlluraFaçana"))
    p.append(rbox((11.02, 0.18, 0.18), (0.0, 3.56, 3.10), WOOD_D, bevel=0.018, name="MotlluraDarrere"))
    # Terassa del porxo i graons.
    p.append(rbox((10.95, 2.10, 0.18), (0.0, -4.55, 0.09), CONC, bevel=0.022, name="PorxoSlab"))
    for tx in range(-4, 5):
        p.append(L.box((0.02, 1.95, 0.006), (float(tx) * 1.18, -4.55, 0.184),
                       (0.0, 0.0, 0.0), CONC_D, 0.0, 1, 30.0, "JuntaPorxo"))
    p.append(rbox((2.90, 0.55, 0.10), (0.0, -5.86, 0.05), CONC, bevel=0.015, name="Grao"))
    # Teulada amb el mòdul reutilitzable.
    add_house_roof(p, origin=(0.0, 0.0, 3.30), width=11.95, half_span=4.10,
                   rise=1.30, tile_cols=14, tile_rows=4, ridge_tiles=13,
                   gable_half=3.5, gable_x=5.17, gutter=True, name_prefix="Casa")
    # Grosses bigues i cabirons del ràfec.
    for sy in (-3.95, 3.95):
        p.append(beam((-5.28, sy, 3.08), (5.28, sy, 3.08), 0.17, 0.19, WOOD_D, 0.014, "RafecBigues"))
    for sx in [-4.7, -3.2, -1.6, 0.0, 1.6, 3.2, 4.7]:
        p.append(beam((sx, -4.00, 3.12), (sx, -2.75, 3.48), 0.10, 0.12, WOOD_D, 0.01, "CabiróDavanter"))
        p.append(beam((sx, 4.00, 3.12), (sx, 2.75, 3.48), 0.10, 0.12, WOOD_D, 0.01, "CabiróDarrere"))
    # Xemeneia reutilitzable.
    add_house_chimney(p, origin=(-3.25, 1.35, 3.53), name_prefix="Casa")
    # Porxo.
    post_xs = [-4.95, -1.75, 1.75, 4.95]
    for px in post_xs:
        p.append(rbox((0.30, 0.30, 0.18), (px, -5.25, 0.27), CONC, bevel=0.02, name="BasePost"))
        p.append(rbox((0.17, 0.17, 2.52), (px, -5.25, 1.56), WOOD, bevel=0.02, name="PostPorxo"))
        p.append(rbox((0.24, 0.24, 0.12), (px, -5.25, 2.80), WOOD_D, bevel=0.018, name="CapitellPost"))
        p.append(beam((px, -5.25, 2.18), (px, -4.32, 2.78), 0.10, 0.10, WOOD, 0.012, "Tornapunta"))
        p.append(beam((px, -5.25, 2.18), (px - 0.30 if px < 0 else px + 0.30, -5.25, 2.62),
                      0.08, 0.08, WOOD, 0.01, "MensulaPost"))
    p.append(rbox((10.98, 0.18, 0.20), (0.0, -5.25, 2.92), WOOD, bevel=0.018, name="BigadaPorxo"))
    for sx in (-5.25, 5.25):
        p.append(beam((sx, -5.25, 2.92), (sx, -3.5, 3.02), 0.16, 0.16, WOOD, 0.014, "LladresPorxo"))
    porch_angle = radians(9.6)
    p.append(rbox((11.30, 2.42, 0.10), (0.0, -4.56, 3.21), (porch_angle, 0.0, 0.0),
                  CORR, bevel=0.012, name="CobertaPorxo"))
    for i in range(17):
        rx = -5.35 + i * 0.67
        p0 = Vector((rx, -3.58, 3.45))
        p1 = Vector((rx, -5.68, 3.07))
        p.append(rod(p0 + Vector((0, 0, 0.04)), p1 + Vector((0, 0, 0.04)), 0.032, CORR, 6,
                     "NerviXapa"))
    for sx in (-4.9, -2.45, 0.0, 2.45, 4.9):
        p.append(beam((sx, -3.52, 3.22), (sx, -5.68, 2.82), 0.09, 0.11, WOOD_D, 0.01, "CaballetPorxo"))
    p.append(rbox((10.98, 0.10, 0.22), (0.0, -5.76, 3.00), WOOD_D, bevel=0.012, name="FaldóPorxo"))
    # Porta i finestres reutilitzables.
    add_house_door(p, origin=(0.0, -3.50, 0.0), name_prefix="Casa")
    add_house_window(p, origin=(-3.40, -3.50, 2.02), name_prefix="CasaEsq")
    add_house_window(p, origin=(3.40, -3.50, 2.02), name_prefix="CasaDreta")
    # Fanal de porxo.
    p.append(beam((1.30, -3.56, 2.52), (1.30, -3.82, 2.52), 0.04, 0.04, IRON, 0.006, "BrasFanal"))
    p.append(rbox((0.18, 0.18, 0.05), (1.30, -3.82, 2.50), IRON, bevel=0.01, name="TapaFanal"))
    p.append(rbox((0.12, 0.12, 0.22), (1.30, -3.82, 2.36), "MAT_GlassFrosted", bevel=0.012, name="VidreFanal"))
    p.append(rbox((0.17, 0.17, 0.035), (1.30, -3.82, 2.24), IRON, bevel=0.008, name="BaseFanal"))
    # Banc de fusta.
    p.append(rbox((1.68, 0.44, 0.075), (-3.30, -4.05, 0.68), WOOD, bevel=0.014, name="SeientBanc"))
    for k in range(4):
        p.append(rbox((1.60, 0.085, 0.035), (-3.30, -4.22 + k * 0.115, 0.74), WOOD_B, bevel=0.008,
                      name="LlistóBanc"))
    p.append(rbox((1.68, 0.08, 0.16), (-3.30, -3.85, 1.10), WOOD, bevel=0.014, name="TravesserBanc"))
    p.append(rbox((1.68, 0.07, 0.12), (-3.30, -3.85, 0.92), WOOD, bevel=0.014, name="TravesserBanc2"))
    for bx in (-3.98, -2.62):
        p.append(rbox((0.10, 0.38, 0.50), (bx, -4.05, 0.43), WOOD_D, bevel=0.012, name="CamaBanc"))
    # Gerros de fang amb plantes.
    for gx in (-4.55, 2.55):
        gy = -4.05
        p.append(L.lathe([(0.13, 0.0), (0.20, 0.10), (0.18, 0.34), (0.10, 0.46), (0.13, 0.50)],
                         ROOF, 16, (gx, gy, 0.18), (0, 0, 0), 38.0, "GerroFang"))
        _leaf_cluster(p, (gx, gy, 0.63), 7, 0.24, 0.10, seed=int(abs(gx) * 10),
                      mat=LEAF, mat2=LEAF_L, lift=0.75, name="PlantaGerro")
    return finish_ground(p, "RA_RanchHouse", center_xy=False)


# ===========================================================================
#  Mòduls solts per reutilitzar en altres cases
# ===========================================================================

def ra_house_wall():
    p = []
    add_house_wall(p, origin=(0.0, 0.0, 0.0))
    return finish_ground(p, "RA_HouseWall")


def ra_house_window_shutter():
    p = []
    add_house_window(p, origin=(0.0, 0.0, 0.0), weathered=False)
    return finish_ground(p, "RA_HouseWindowShutter")


def ra_house_door():
    p = []
    add_house_door(p, origin=(0.0, 0.0, 0.0), weathered=False)
    return finish_ground(p, "RA_HouseDoor")


def ra_house_roof():
    p = []
    add_house_roof(p, origin=(0.0, 0.0, 0.0), width=4.20, half_span=2.20,
                   rise=0.72, tile_cols=6, tile_rows=4, ridge_tiles=6,
                   gable_half=1.90, gable_x=1.88, gable_thick=0.24, gutter=True)
    return finish_ground(p, "RA_HouseRoof")


def ra_house_chimney():
    p = []
    add_house_chimney(p, origin=(0.0, 0.0, 0.0))
    return finish_ground(p, "RA_HouseChimney")
