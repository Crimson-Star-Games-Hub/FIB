# ATENCIÓ: generador antic. No s'ha de tornar a executar per als models refets;
# només en queden els pins, el matoll, la foguera, la runa i les dunes A/B.
"""Kit d'assets hero de la Platja del Naufragi (Brutalista / Racionalista).

Reutilitza `mansion_builder_lib` (bisells dirigits, torns, barres, mascares de
vertex i exportacio GLB) i `brutalist_asset_lib` (canonades, barrils i runa)
amb una paleta de formigo vist castigat per la sal, acer rovellat de vaixell,
contenidors maritims i fusta d'arrossegament. Executar des de Blender:
    exec(open(r"...\\build_platja_assets.py", encoding="utf-8").read(), globals())
    objs = run(True)
"""
import os
import sys
import importlib
import random
from math import radians, sin, cos, pi, tau, sqrt, atan2

from mathutils import Vector

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
sys.path.insert(0, r"F:\FIB\fib\assets\models\brutalist_source_common")
import mansion_builder_lib as L
importlib.reload(L)
import brutalist_asset_lib as B
importlib.reload(B)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere, prism_xz,
                                 prism_xy, frustum, chamfered_frustum, join, finish_asset)

PLAY_ROOT = r"F:\FIB\fib\assets\models\platja_brutalist"
SRC_ROOT = r"F:\FIB\fib\assets\models\platja_brutalist_source"
os.makedirs(PLAY_ROOT, exist_ok=True)
L.ROOT = PLAY_ROOT

# Materials del kit: nom -> (color base lineal, rugositat, metall).
# Godot els substitueix pels materials PBR de `HeroMaterialLibrary`.
L.MATERIALS.update({
    # Formigo i pedra de costa
    "MAT_CoastConcrete": ((0.42, 0.42, 0.39, 1.0), 0.88, 0.0),
    "MAT_CoastConcreteDark": ((0.18, 0.20, 0.19, 1.0), 0.92, 0.0),
    "MAT_CoastSand": ((0.48, 0.40, 0.28, 1.0), 0.96, 0.0),
    "MAT_Seaweed": ((0.05, 0.085, 0.035, 1.0), 0.82, 0.0),
    # Vaixell i contenidors
    "MAT_ShipHull": ((0.055, 0.07, 0.09, 1.0), 0.62, 0.50),
    "MAT_ShipRed": ((0.30, 0.06, 0.04, 1.0), 0.68, 0.30),
    "MAT_ShipDeck": ((0.12, 0.15, 0.13, 1.0), 0.78, 0.25),
    "MAT_ShipWhite": ((0.62, 0.62, 0.56, 1.0), 0.55, 0.05),
    "MAT_ShipVoid": ((0.008, 0.008, 0.009, 1.0), 0.95, 0.0),
    "MAT_ContainerFrame": ((0.10, 0.11, 0.12, 1.0), 0.55, 0.60),
    "MAT_ContainerBlue": ((0.06, 0.13, 0.22, 1.0), 0.58, 0.30),
    "MAT_ContainerOrange": ((0.42, 0.15, 0.04, 1.0), 0.58, 0.30),
    "MAT_ContainerGreen": ((0.06, 0.16, 0.09, 1.0), 0.58, 0.30),
    "MAT_ContainerWhite": ((0.52, 0.50, 0.44, 1.0), 0.60, 0.20),
    "MAT_BoatOrange": ((0.44, 0.14, 0.04, 1.0), 0.66, 0.15),
    # Fusta, roba i vegetacio
    "MAT_MooringRope": ((0.38, 0.31, 0.20, 1.0), 0.95, 0.0),
    "MAT_Tarp": ((0.22, 0.23, 0.16, 1.0), 0.96, 0.0),
    "MAT_DriftWood": ((0.38, 0.34, 0.26, 1.0), 0.88, 0.0),
    "MAT_DriftWoodDark": ((0.14, 0.11, 0.075, 1.0), 0.80, 0.0),
    "MAT_PineBark": ((0.16, 0.11, 0.075, 1.0), 0.90, 0.0),
    "MAT_PineNeedles": ((0.065, 0.13, 0.05, 1.0), 0.78, 0.0),
    "MAT_DuneGrass": ((0.34, 0.29, 0.14, 1.0), 0.90, 0.0),
    # Emissors
    "MAT_BeaconLamp": ((0.95, 0.75, 0.40, 1.0), 0.30, 0.0),
    "MAT_PorchLamp": ((0.95, 0.68, 0.36, 1.0), 0.32, 0.0),
    "MAT_CampfireFlame": ((1.0, 0.45, 0.12, 1.0), 0.35, 0.0),
    "MAT_Ember": ((0.85, 0.20, 0.04, 1.0), 0.40, 0.0),
    # Compartits amb altres kits
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_CopperPatina": ((0.20, 0.36, 0.30, 1.0), 0.62, 0.55),
    "MAT_Steel": ((0.18, 0.20, 0.23, 1.0), 0.34, 1.0),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.90, 0.0),
    "MAT_GlassDirty": ((0.11, 0.155, 0.14, 1.0), 0.12, 0.25),
    "MAT_RedLight": ((0.35, 0.03, 0.02, 1.0), 0.35, 0.0),
    "MAT_ColdLight": ((0.65, 0.75, 0.72, 1.0), 0.30, 0.0),
})


# ---------------------------------------------------------------------------
#  Ajudes geometriques
# ---------------------------------------------------------------------------
def prism_yz(pts, x, thickness, mat_name="MAT_Steel", bevel=0.0, name="PrismYZ"):
    """Prisma amb el poligon (y, z) extrut al llarg de X, centrat a `x`."""
    return L.prism_xz(pts, thickness, y=0.0, mat_name=mat_name, bevel=bevel,
                      loc=(x, 0.0, 0.0), rot=(0.0, 0.0, pi * 0.5), name=name)


def beam_between(p0, p1, width, depth, mat_name="MAT_Steel", bevel=0.01, name="Beam"):
    return bar3(p0, p1, width, depth, mat_name, bevel, name)


def loft_rings(rings, mat_name, name="Loft", smooth=42.0):
    """Solid tancat per seccions tancades (quads + ventalls a les tapes)."""
    n = len(rings[0])
    m = len(rings)
    verts = []
    for r in rings:
        for v in r:
            verts.append((float(v[0]), float(v[1]), float(v[2])))
    faces = []
    for k in range(m - 1):
        a = k * n
        b = (k + 1) * n
        for i in range(n):
            j = (i + 1) % n
            faces.append((a + i, a + j, b + j, b + i))
    c0 = len(verts)
    cen0 = sum((Vector((v[0], v[1], v[2])) for v in rings[0]), Vector()) / n
    verts.append((cen0.x, cen0.y, cen0.z))
    c1 = len(verts)
    cen1 = sum((Vector((v[0], v[1], v[2])) for v in rings[-1]), Vector()) / n
    verts.append((cen1.x, cen1.y, cen1.z))
    for i in range(n):
        j = (i + 1) % n
        faces.append((c0, i, j))
        faces.append((c1, (m - 1) * n + j, (m - 1) * n + i))
    me = L.bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = L.bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    L._shade(obj, smooth)
    L._assign(obj, mat_name)
    return obj


def cylinder_between(p0, p1, r, mat_name="MAT_Steel", segments=10, bevel=0.0, name="Rod"):
    return B.cyl_between(p0, p1, r, mat_name, segments, bevel, name)


def ring_plane(center, normal, major, minor, mat_name="MAT_Steel", name="Ring"):
    return B.ring_in_plane(center, normal, major, minor, mat_name, 20, 6, name)


# ===========================================================================
#  1. CSCL Europa: vaixell porta-contenidors encallat
# ===========================================================================
SHIP_KEEL = -2.0
SHIP_DECK = 5.0
SHIP_HALF_BEAM = 5.0


def _ship_half_beam(y):
    if y > 16.0:
        t = (y - 16.0) / 7.0
        return 5.0 - 0.9 * (t ** 1.7)
    if y < -8.0:
        t = (-8.0 - y) / 15.0
        return max(0.18, 5.0 * ((max(0.0, 1.0 - t * t)) ** 0.72))
    return 5.0


def _ship_bottom_z(y):
    if y < -17.0:
        return -2.0 + ((-17.0 - y) / 6.0) * 0.9
    if y > 19.0:
        return -2.0 + ((y - 19.0) / 4.0) * 0.7
    return -2.0


def _ship_deck_z(y):
    if y < -13.0:
        return 5.0 + ((-13.0 - y) / 10.0) * 1.3
    if y > 17.0:
        return 5.0 + ((y - 17.0) / 6.0) * 0.55
    return 5.0


def _ship_side_x(y, z):
    b = _ship_half_beam(y)
    zwl = 0.35
    if z >= zwl:
        # Francbord vertical (costats rectes de vaixell de carrega).
        return b
    bz = _ship_bottom_z(y)
    k = max(0.06, 0.68 * 5.0 * ((b / 5.0) ** 1.25))
    t = max(0.0, min(1.0, (z - bz) / max(zwl - bz, 0.01)))
    return k + (b - k) * (t ** 0.55)


def pb_ship():
    p = []
    ys = [-23.0, -22.4, -21.4, -20.0, -18.5, -17.0, -15.5, -14.0, -12.5, -11.0,
          -9.0, -8.0, -5.0, -2.0, 1.0, 4.0, 7.0, 10.0, 13.0, 16.0, 17.5, 19.0,
          20.5, 22.0, 23.0]
    zwl = 0.35
    lower_rings = []
    upper_rings = []
    for y in ys:
        bz = _ship_bottom_z(y)
        d = _ship_deck_z(y)
        lower_zs = [bz + (zwl - bz) * f for f in (0.0, 0.25, 0.5, 0.75, 1.0)]
        lower = [(-_ship_side_x(y, z), y, z) for z in lower_zs]
        lower += [(_ship_side_x(y, z), y, z) for z in reversed(lower_zs)]
        lower_rings.append(lower)
        upper_zs = [zwl + (d - zwl) * f for f in (0.0, 0.35, 0.7, 1.0)]
        upper = [(-_ship_side_x(y, z), y, z) for z in upper_zs]
        upper += [(_ship_side_x(y, z), y, z) for z in reversed(upper_zs)]
        upper_rings.append(upper)
    p.append(loft_rings(lower_rings, "MAT_ShipRed", "CascObraViva", 45.0))
    p.append(loft_rings(upper_rings, "MAT_ShipHull", "CascFrancBord", 45.0))
    # Bulb de proa i timo.
    p.append(sphere(0.72, (0.0, -22.3, -1.25), "MAT_ShipRed", scale=(0.85, 2.0, 0.85), segments=14, rings=8))
    p.append(prism_yz([(22.6, -1.9), (23.8, -1.7), (23.8, -0.3), (22.7, -0.2)], 0.0, 0.18,
                      "MAT_ShipRed", bevel=0.02, name="Timo"))
    # Coberta de planxes i costures.
    p.append(box((7.4, 30.0, 0.07), (0.0, 3.0, 5.045), mat_name="MAT_ShipDeck", bevel=0.015, name="Coberta"))
    for sy in range(-10, 18, 3):
        xw = _ship_half_beam(float(sy)) * 2.0 - 1.0
        p.append(box((max(1.0, xw), 0.045, 0.016), (0.0, float(sy), 5.09),
                     mat_name="MAT_CoastConcreteDark", bevel=0.004, name="CosturaCoberta"))
    # Planxes del buc: costures longitudinals, quadernes i marques de calat.
    for zc in (1.0, 2.2, 3.4, 4.45):
        x = _ship_side_x(2.0, zc) + 0.012
        for sx in (-1.0, 1.0):
            p.append(box((0.035, 22.0, 0.055), (sx * x, 3.0, zc),
                         mat_name="MAT_CoastConcreteDark", bevel=0.006, name="JuntaPlanxa"))
    for sy in range(-7, 14, 4):
        for sx in (-1.0, 1.0):
            x = _ship_side_x(float(sy), 4.2)
            p.append(box((0.035, 0.12, 1.1), (sx * (x + 0.01), float(sy), 4.25),
                         mat_name="MAT_Rust", bevel=0.006, name="Quaderna"))
    for sx in (-1.0, 1.0):
        for k in range(6):
            zc = 0.9 + k * 0.45
            x = _ship_side_x(-17.0, zc) + 0.02
            p.append(box((0.03, 0.34 if k % 2 == 0 else 0.2, 0.05), (sx * x, -17.3, zc),
                         mat_name="MAT_ShipWhite", bevel=0.004, name="Calat"))
    # Ancores i cubell d'ancora a proa.
    for sx in (-1.0, 1.0):
        xa = _ship_side_x(-18.2, 3.5)
        p.append(box((0.12, 0.85, 0.85), (sx * (xa + 0.02), -18.2, 3.55),
                     mat_name="MAT_ShipVoid", bevel=0.04, name="CaixaAncora"))
        p.append(box((0.09, 0.16, 1.15), (sx * (xa + 0.11), -18.2, 3.35),
                     mat_name="MAT_Iron", bevel=0.02, name="CanxaAncora"))
        p.append(box((0.09, 0.85, 0.14), (sx * (xa + 0.14), -18.2, 3.05),
                     mat_name="MAT_Iron", bevel=0.025, name="UnaAncora"))
        p.append(box((0.09, 0.24, 0.62), (sx * (xa + 0.12), -17.75, 3.25),
                     rot=(0.45, 0.0, 0.0), mat_name="MAT_Iron", bevel=0.02, name="Ancora"))
        p.append(box((0.09, 0.24, 0.62), (sx * (xa + 0.12), -18.65, 3.25),
                     rot=(-0.45, 0.0, 0.0), mat_name="MAT_Iron", bevel=0.02, name="Ancora"))
    # Barana de coberta: muntants i passamà seguint la borda.
    rail_ys = [-21.5, -20.0, -18.5, -17.0, -15.5, -14.0, -12.5, -11.0, -9.0, -7.0,
               -5.0, -3.0, -1.0, 1.0, 3.0, 5.0, 7.0, 9.0, 11.0, 13.0, 15.0, 17.0]
    for sx in (-1.0, 1.0):
        prev = None
        for y in rail_ys:
            if sx < 0.0 and 0.3 < y < 5.2:
                prev = None
                continue
            if sx < 0.0 and 0.0 < y < 3.0:
                continue
            b = _ship_half_beam(y) - 0.14
            dz = _ship_deck_z(y)
            base = Vector((sx * b, y, dz + 0.05))
            top = base + Vector((0.0, 0.0, 1.0))
            p.append(cylinder_between(base, top, 0.028, "MAT_Steel", 8, name="Muntant"))
            if prev is not None:
                p.append(cylinder_between(prev + Vector((0, 0, 1.0)), top, 0.032, "MAT_Steel", 8, name="Passama"))
                p.append(cylinder_between(prev + Vector((0, 0, 0.55)), base + Vector((0, 0, 0.55)),
                                          0.024, "MAT_Rust", 8, name="BaranaMitja"))
            prev = base
    # Escolleres i cobertes d'escotilla (dues bodegues).
    for (hy0, hy1) in ((1.2, 9.4), (-7.0, 0.2)):
        cy = (hy0 + hy1) * 0.5
        ln = hy1 - hy0
        for sx in (-3.25, 3.25):
            p.append(box((0.18, ln + 0.3, 0.46), (sx, cy, 5.24), mat_name="MAT_ShipDeck", bevel=0.02, name="BordaEscotilla"))
        for ey in (hy0 - 0.06, hy1 + 0.06):
            p.append(box((6.68, 0.18, 0.46), (0.0, ey, 5.24), mat_name="MAT_ShipDeck", bevel=0.02, name="BordaEscotilla"))
        p.append(box((6.2, ln - 0.1, 0.12), (0.0, cy, 5.31), mat_name="MAT_ShipDeck", bevel=0.02, name="TapaEscotilla"))
        for k in range(1, int(ln / 0.85)):
            yy = hy0 + float(k) * (ln / max(1, int(ln / 0.85)))
            p.append(box((6.1, 0.11, 0.06), (0.0, yy, 5.39), mat_name="MAT_Rust", bevel=0.012, name="NerviTapa"))
        # Grapes i cadenes de subjeccio.
        for sx in (-3.5, 3.5):
            for k in range(3):
                yy = hy0 + 0.8 + float(k) * ((ln - 1.6) / 2.0)
                p.append(box((0.12, 0.16, 0.08), (sx * 0.94, yy, 5.48), mat_name="MAT_Rust", bevel=0.015, name="Grapa"))
    # Pal de proa, botaló i llum de proa.
    p.append(cylinder(0.12, 6.0, (0.0, -19.5, 8.4), mat_name="MAT_ShipHull", segments=12, bevel=0.015))
    p.append(box((2.6, 0.12, 0.12), (0.0, -19.5, 9.9), mat_name="MAT_Steel", bevel=0.02))
    p.append(cylinder_between((0.0, -19.5, 11.4), (0.0, -21.8, 8.0), 0.04, "MAT_Rust", 8, name="EstaiProa"))
    p.append(cylinder_between((0.0, -19.5, 11.4), (0.0, -15.4, 12.2), 0.035, "MAT_Rust", 8, name="CablePont"))
    p.append(box((0.22, 0.22, 0.22), (0.0, -19.5, 11.5), mat_name="MAT_ShipWhite", bevel=0.03, name="LlumProa"))
    # Càrrega: grues de coberta enreixades.
    for gy, tip_y in ((11.4, 4.2), (-11.6, -18.0)):
        p.append(cylinder(0.95, 2.1, (0.0, gy, 6.05), mat_name="MAT_ShipWhite", segments=18, bevel=0.03))
        p.append(cylinder(1.02, 0.22, (0.0, gy, 5.12), mat_name="MAT_CoastConcreteDark", segments=18, bevel=0.03))
        p.append(box((1.7, 1.5, 1.35), (0.0, gy, 7.7), mat_name="MAT_ShipWhite", bevel=0.04, name="MaquinaGrua"))
        p.append(box((0.75, 0.85, 1.0), (1.05, gy - 0.15, 7.65), mat_name="MAT_ShipWhite", bevel=0.035, name="CabinaGrua"))
        p.append(box((0.05, 0.6, 0.62), (1.44, gy - 0.15, 7.75), mat_name="MAT_GlassDirty", bevel=0.015, name="VidreCabina"))
        base = Vector((0.0, gy - 0.35, 8.25))
        tip = Vector((0.0, tip_y, 14.4))
        p.append(box((0.55, 0.55, 0.7), (0.0, gy - 0.2, 8.5), mat_name="MAT_Rust", bevel=0.03, name="SuportPloma"))
        d = tip - base
        length = d.length
        dirv = d.normalized()
        side = Vector((0.34, 0.0, 0.0))
        upv = dirv.cross(side).normalized() * 0.32
        corners = [base + side + upv, base - side + upv, base - side - upv, base + side - upv]
        tips = [tip + side * 0.65 + upv * 0.6, tip - side * 0.65 + upv * 0.6,
                tip - side * 0.65 - upv * 0.6, tip + side * 0.65 - upv * 0.6]
        for i in range(4):
            p.append(cylinder_between(corners[i], tips[i], 0.055, "MAT_ShipWhite", 8, name="CordaPloma"))
        nseg = 9
        for s in range(nseg):
            t0 = float(s) / nseg
            t1 = float(s + 1) / nseg
            for i in range(4):
                j = (i + 1) % 4
                a0 = corners[i].lerp(tips[i], t0)
                b0 = corners[j].lerp(tips[j], t0)
                a1 = corners[i].lerp(tips[i], t1)
                b1 = corners[j].lerp(tips[j], t1)
                p.append(cylinder_between(a0, b0, 0.034, "MAT_ShipWhite", 6, name="Tirant"))
                if s % 2 == 0:
                    p.append(cylinder_between(a0, b1, 0.028, "MAT_Rust", 6, name="Tirant"))
                else:
                    p.append(cylinder_between(b0, a1, 0.028, "MAT_Rust", 6, name="Tirant"))
        # Politja, cable i ganxo.
        p.append(cylinder(0.26, 0.24, (0.0, tip_y, 14.4), rot=(pi * 0.5, 0.0, 0.0),
                          mat_name="MAT_Rust", segments=12, bevel=0.02))
        hook = Vector((0.0, tip_y + 0.7, 9.9))
        p.append(cylinder_between(tip, hook, 0.028, "MAT_Iron", 6, name="CableGrua"))
        p.append(box((0.32, 0.34, 0.5), hook, mat_name="MAT_Rust", bevel=0.03, name="PolitjaGanxo"))
        p.append(ring_plane(hook - Vector((0.0, 0.0, 0.32)), (0.0, 1.0, 0.0), 0.16, 0.045, "MAT_Iron", "Ganxo"))
    # Superestructura esglaonada de popa.
    p.append(box((7.6, 7.3, 3.0), (0.0, 19.15, 6.5), mat_name="MAT_ShipWhite", bevel=0.04, name="BlocPonent1"))
    p.append(box((6.8, 6.2, 2.4), (0.0, 19.3, 9.2), mat_name="MAT_ShipWhite", bevel=0.04, name="BlocPonent2"))
    p.append(box((6.0, 5.2, 2.2), (0.0, 19.4, 11.5), mat_name="MAT_ShipWhite", bevel=0.04, name="BlocPonent3"))
    # Pont de comandament amb ales.
    p.append(box((8.6, 3.4, 2.1), (0.0, 18.3, 13.65), mat_name="MAT_ShipWhite", bevel=0.04, name="Pont"))
    p.append(box((9.4, 3.9, 0.2), (0.0, 18.4, 14.78), mat_name="MAT_ShipDeck", bevel=0.03, name="CobertaPont"))
    p.append(box((7.9, 0.10, 1.0), (0.0, 16.56, 13.85), mat_name="MAT_GlassDirty", bevel=0.02, name="VidrePont"))
    for k in range(8):
        p.append(box((0.09, 0.15, 1.05), (-3.5 + float(k) * 1.0, 16.52, 13.85), mat_name="MAT_ShipWhite", bevel=0.015))
    for sx in (-1.0, 1.0):
        p.append(box((0.10, 2.6, 1.0), (sx * 4.3, 18.4, 13.85), mat_name="MAT_GlassDirty", bevel=0.02))
        p.append(box((0.12, 0.12, 1.1), (sx * 4.32, 17.2, 14.25), mat_name="MAT_Steel", bevel=0.014))
        p.append(box((0.12, 0.12, 1.1), (sx * 4.32, 19.6, 14.25), mat_name="MAT_Steel", bevel=0.014))
        p.append(cylinder_between((sx * 4.32, 17.2, 15.35), (sx * 4.32, 19.6, 15.35), 0.035, "MAT_Steel", 8, name="BaranaAla"))
        p.append(box((0.24, 0.24, 0.24), (sx * 4.3, 16.9, 15.45), mat_name="MAT_ShipVoid", bevel=0.03))
        p.append(box((0.16, 0.16, 0.16), (sx * 4.3, 16.9, 15.45),
                     mat_name="MAT_RedLight" if sx < 0 else "MAT_ColdLight", bevel=0.03))
    # Finestres i portes de les tres plantes.
    tiers = [(15.5, 7.6, 8.0, 1.0), (16.2, 6.8, 10.4, 1.0), (16.8, 6.0, 12.6, 1.0)]
    for ti, (fy, w, ztop, _) in enumerate(tiers):
        zbase = ztop - (3.0 if ti == 0 else 2.4 if ti == 1 else 2.2)
        nwin = 5 if ti == 0 else 4
        for r in range(2 if ti == 0 else 1):
            wz = zbase + 0.95 + float(r) * 1.15
            for k in range(nwin):
                xc = (float(k) - (nwin - 1) * 0.5) * (w - 1.2) / max(1, nwin - 1)
                p.append(box((0.62, 0.06, 0.48), (xc, fy, wz), mat_name="MAT_GlassDirty", bevel=0.02, name="Finestra"))
                p.append(box((0.72, 0.04, 0.08), (xc, fy - 0.02, wz + 0.29), mat_name="MAT_ShipWhite", bevel=0.012))
        for sx in (-1.0, 1.0):
            side_x = sx * (w * 0.5 + 0.02)
            for k in range(3):
                yc = fy + 1.4 + float(k) * 1.5
                p.append(box((0.06, 0.72, 0.45), (side_x, yc, zbase + 1.2),
                             mat_name="MAT_GlassDirty", bevel=0.02, name="FinestraLateral"))
    # Porta exterior de la planta baixa.
    p.append(box((0.95, 0.07, 1.95), (2.25, 15.48, 6.0), mat_name="MAT_ContainerBlue", bevel=0.025, name="Porta"))
    # Balcons i baranes dels pisos.
    for (by, bz, bw) in ((15.42, 8.0, 7.9), (16.12, 10.4, 6.9)):
        p.append(box((bw, 0.55, 0.09), (0.0, by - 0.2, bz + 0.02), mat_name="MAT_ShipDeck", bevel=0.02))
        for k in range(7):
            xc = -bw * 0.5 + 0.25 + float(k) * (bw - 0.5) / 6.0
            p.append(box((0.045, 0.045, 0.95), (xc, by - 0.45, bz + 0.52), mat_name="MAT_Steel", bevel=0.01))
        p.append(cylinder_between((-bw * 0.5 + 0.1, by - 0.45, bz + 1.0),
                                  (bw * 0.5 - 0.1, by - 0.45, bz + 1.0), 0.035, "MAT_Steel", 8, name="BaranaBalco"))
    # Escala exterior lateral i tubs de salvament.
    for sx in (-1.0, 1.0):
        for k in range(2):
            p.append(cylinder(0.33, 1.25, (sx * 3.75, 17.7 + float(k) * 1.35, 8.35),
                              rot=(pi * 0.5, 0.0, 0.0), mat_name="MAT_ShipWhite", segments=14, bevel=0.03))
            p.append(box((0.42, 0.14, 0.3), (sx * 3.75, 17.7 + float(k) * 1.35, 7.95), mat_name="MAT_Rust", bevel=0.02))
    # Xemeneia inclinada amb banda blanca i corona negra.
    def funnel_ring(cy, cz, rx, ry, n=16):
        return [(rx * cos(tau * i / n), cy + ry * sin(tau * i / n), cz) for i in range(n)]
    f_bot = funnel_ring(20.1, 12.6, 1.55, 1.05)
    f_mid = funnel_ring(20.9, 15.5, 1.45, 1.0)
    f_band0 = funnel_ring(21.25, 16.7, 1.42, 0.98)
    f_band1 = funnel_ring(21.32, 17.05, 1.41, 0.975)
    f_top0 = funnel_ring(21.5, 17.9, 1.37, 0.95)
    f_top1 = funnel_ring(21.58, 17.55 + 0.72, 1.34, 0.93)
    p.append(loft_rings([f_bot, f_mid, f_band0], "MAT_ShipRed", "Xemeneia", 45.0))
    p.append(loft_rings([f_band0, f_band1], "MAT_ShipWhite", "BandaXemeneia", 45.0))
    p.append(loft_rings([f_band1, f_top0, f_top1], "MAT_Iron", "CoronaXemeneia", 45.0))
    p.append(cylinder(0.32, 1.6, (0.0, 21.7, 18.9), mat_name="MAT_Iron", segments=14, bevel=0.02))
    p.append(cylinder(0.22, 1.2, (0.62, 21.55, 18.5), mat_name="MAT_Iron", segments=12, bevel=0.02))
    p.append(cylinder(0.08, 1.9, (-0.85, 21.2, 18.7), mat_name="MAT_Steel", segments=10, bevel=0.015))
    for k in range(6):
        zz = 13.0 + float(k) * 0.7
        tt = (zz - 12.6) / 5.3
        yy = 20.1 + (21.58 - 20.1) * tt
        p.append(box((0.55, 0.10, 0.06), (0.0, yy + 1.02, zz + 0.55), mat_name="MAT_Steel", bevel=0.01, name="EsglaoXemeneia"))
    # Màstil de radar i antenes sobre el pont.
    p.append(cylinder(0.11, 4.6, (0.0, 20.6, 17.1), mat_name="MAT_ShipWhite", segments=12, bevel=0.015))
    p.append(box((3.1, 0.11, 0.11), (0.0, 20.6, 18.1), mat_name="MAT_Steel", bevel=0.02))
    p.append(box((2.4, 0.16, 0.16), (0.0, 20.30, 18.75), mat_name="MAT_ShipWhite", bevel=0.04, name="Radar"))
    p.append(cylinder(0.07, 2.4, (0.75, 20.6, 18.6), mat_name="MAT_Steel", segments=8))
    p.append(cylinder(0.06, 1.8, (-0.75, 20.6, 18.3), mat_name="MAT_Steel", segments=8))
    p.append(cylinder(0.035, 3.4, (0.0, 20.6, 18.5), mat_name="MAT_Steel", segments=6))
    p.append(sphere(0.42, (1.2, 19.9, 15.35), "MAT_ShipWhite", scale=(1.0, 1.0, 0.85), segments=14, rings=8))
    p.append(cylinder(0.16, 0.4, (1.2, 19.9, 15.05), mat_name="MAT_Steel", segments=12))
    # Banderola i pal de popa amb llum vermella.
    p.append(cylinder(0.09, 3.6, (0.0, 22.5, 15.5), mat_name="MAT_Steel", segments=10, bevel=0.015))
    p.append(box((0.26, 0.26, 0.26), (0.0, 22.5, 17.4), mat_name="MAT_RedLight", bevel=0.04, name="LlumPopa"))
    # Bitàcules i cabrestant a proa i a popa.
    for by in (-14.0, -9.0, 13.2):
        for sx in (-1.0, 1.0):
            xb = sx * (_ship_half_beam(by) - 0.62)
            for off in (-0.38, 0.38):
                p.append(lathe([(0.0, 0.0), (0.17, 0.0), (0.16, 0.12), (0.11, 0.25),
                                (0.16, 0.32), (0.16, 0.40), (0.0, 0.40)],
                               mat_name="MAT_Rust", segments=12,
                               loc=(xb, by + off, _ship_deck_z(by) + 0.04)))
    p.append(cylinder(0.34, 0.7, (0.0, -15.2, 5.9), rot=(0.0, pi * 0.5, 0.0), mat_name="MAT_Rust", segments=14, bevel=0.03))
    p.append(cylinder(0.30, 0.55, (-0.55, -15.2, 5.85), rot=(0.0, pi * 0.5, 0.0), mat_name="MAT_Iron", segments=14, bevel=0.03))
    p.append(cylinder(0.30, 0.55, (0.55, -15.2, 5.85), rot=(0.0, pi * 0.5, 0.0), mat_name="MAT_Iron", segments=14, bevel=0.03))
    # Danys: bretxa de babord (x=-5, y=+2 -> Godot z=-2), forat a coberta i planxes doblades.
    p.append(box((0.06, 6.4, 3.4), (-5.02, 2.0, 2.1), mat_name="MAT_ShipVoid", bevel=0.02, name="BretxaFosca"))
    for i in range(7):
        ang = tau * float(i) / 7.0
        py = 2.0 + cos(ang) * 3.25
        pz = 2.1 + sin(ang) * 1.72
        pts = [(-0.55, -0.65), (0.5, -0.35), (0.36, 0.5), (-0.2, 0.72), (-0.6, 0.2)]
        px = -5.04 - 0.025 * float(i % 3)
        pl = prism_yz([(py + a, pz + b) for a, b in pts], px, 0.12,
                      "MAT_ShipRed" if i % 2 == 0 else "MAT_ShipHull", bevel=0.02, name="PlanxaEstripada")
        p.append(pl)
    for k in range(4):
        yy = -0.9 + float(k) * 1.9
        p.append(box((0.12, 0.12, 3.7), (-5.07, yy, 2.1), rot=(radians(4.0), 0.0, 0.0),
                     mat_name="MAT_Rust", bevel=0.02, name="QuadernaTrencada"))
    # Forat a la coberta (Godot x=-1.2, z=-2 -> Blender y=2.0).
    p.append(prism_xy([(-3.25, 0.85), (-1.9, 0.55), (-0.2, 0.75), (0.55, 1.2), (0.5, 2.25),
                       (-0.3, 2.65), (-1.6, 2.55), (-2.45, 3.0), (-3.3, 2.4)],
                      -0.10, 0.08, "MAT_ShipVoid", bevel=0.0, loc=(-1.0, 0.0, 5.40), name="ForatCoberta"))
    for i in range(6):
        ang = tau * float(i) / 6.0
        px = -1.2 + cos(ang) * 1.65
        py = 1.95 + sin(ang) * 1.15
        pl = box((0.65, 0.95, 0.09), (px, py, 5.46), rot=(radians(10.0) * cos(ang), radians(8.0),
                                                           ang), mat_name="MAT_ShipHull", bevel=0.025, name="PlanxaDoblada")
        p.append(pl)
    p.append(box((3.6, 1.1, 0.14), (2.8, 9.8, 5.22), rot=(0.0, 0.42, 0.2), mat_name="MAT_ShipHull", bevel=0.03, name="PlanxaCaiguda"))
    p.append(box((0.18, 1.6, 1.3), (3.65, 13.4, 5.85), rot=(0.3, 0.9, -0.2), mat_name="MAT_ShipHull", bevel=0.03, name="PlanxaCostella"))
    p.append(box((2.6, 0.16, 1.2), (0.3, 14.8, 5.85), rot=(-0.25, 0.0, 0.3), mat_name="MAT_ShipRed", bevel=0.03, name="PlanxaCostella"))
    return finish_asset(p, "PB_CSCLEuropa")


# ===========================================================================
#  2-5. Contenidors marítims
# ===========================================================================
def make_container(body_mat, name):
    def fn():
        p = []
        lx, wy, h = 6.0, 2.4, 2.5
        p.append(box((lx - 0.22, wy - 0.22, h - 0.18), (0.0, 0.0, h * 0.5),
                     mat_name=body_mat, bevel=0.025, name="Caixa"))
        # Marc perimetral i cantoneres.
        for sy in (-1.0, 1.0):
            p.append(box((lx, 0.14, 0.18), (0.0, sy * (wy * 0.5 - 0.07), 0.09),
                         mat_name="MAT_ContainerFrame", bevel=0.02, name="MarcInferior"))
            p.append(box((lx, 0.14, 0.18), (0.0, sy * (wy * 0.5 - 0.07), h - 0.09),
                         mat_name="MAT_ContainerFrame", bevel=0.02, name="MarcSuperior"))
        for sx in (-1.0, 1.0):
            p.append(box((0.14, wy, 0.18), (sx * (lx * 0.5 - 0.07), 0.0, 0.09),
                         mat_name="MAT_ContainerFrame", bevel=0.02))
            p.append(box((0.14, wy, 0.18), (sx * (lx * 0.5 - 0.07), 0.0, h - 0.09),
                         mat_name="MAT_ContainerFrame", bevel=0.02))
            for sy in (-1.0, 1.0):
                for zz in (0.11, h - 0.11):
                    p.append(box((0.24, 0.24, 0.24), (sx * (lx * 0.5 - 0.12), sy * (wy * 0.5 - 0.12), zz),
                                 mat_name="MAT_ContainerFrame", bevel=0.03, name="Cantonera"))
                    p.append(box((0.06, 0.10, 0.06), (sx * (lx * 0.5 - 0.12), sy * (wy * 0.5 - 0.01), zz),
                                 mat_name="MAT_ShipVoid", bevel=0.005, name="ForatCantonera"))
        # Corrugacions verticals als costats llargs.
        for sy in (-1.0, 1.0):
            for i in range(16):
                xc = -2.62 + float(i) * 0.349
                p.append(box((0.15, 0.12, h - 0.40), (xc, sy * (wy * 0.5 - 0.11 - 0.03), h * 0.5),
                             mat_name=body_mat, bevel=0.012, segs=1, name="Corrugacio"))
            p.append(box((5.55, 0.05, 0.10), (0.0, sy * (wy * 0.5 - 0.005), 1.25),
                         mat_name="MAT_ContainerFrame", bevel=0.012, name="CintaPelada"))
        # Sostre amb nervis.
        p.append(box((lx - 0.26, wy - 0.26, 0.08), (0.0, 0.0, h - 0.05), mat_name=body_mat, bevel=0.018))
        for i in range(5):
            xc = -2.2 + float(i) * 1.1
            p.append(box((0.08, wy - 0.36, 0.035), (xc, 0.0, h + 0.005), mat_name="MAT_ContainerFrame", bevel=0.008))
        # Portes al cap +X: fulles, barres de tancament, frontisses i manovelles.
        end_x = lx * 0.5 + 0.01
        for sy in (-1.0, 1.0):
            p.append(box((0.06, 1.04, h - 0.34), (end_x, sy * 0.54, h * 0.5),
                         mat_name=body_mat, bevel=0.018, name="Porta"))
            p.append(box((0.03, 0.05, h - 0.40), (end_x + 0.035, sy * 0.04, h * 0.5),
                         mat_name="MAT_ShipVoid", bevel=0.008, name="GomaPorta"))
        for yy in (-0.92, -0.34, 0.34, 0.92):
            p.append(cylinder(0.036, h - 0.20, (end_x + 0.075, yy, h * 0.5),
                              mat_name="MAT_Steel", segments=10, name="BarraTancament"))
            p.append(box((0.07, 0.26, 0.07), (end_x + 0.14, yy + (0.10 if yy < 0 else -0.10), 1.05),
                         rot=(0.0, 0.0, radians(16.0) if yy < 0 else radians(-16.0)),
                         mat_name="MAT_Rust", bevel=0.015, name="Manovella"))
            p.append(box((0.08, 0.12, 0.08), (end_x + 0.07, yy, h - 0.28),
                         mat_name="MAT_ContainerFrame", bevel=0.012))
        for sy in (-1.0, 1.0):
            for zz in (0.55, 1.25, 1.95):
                p.append(cylinder(0.035, 0.12, (end_x + 0.02, sy * 0.99, zz),
                                  mat_name="MAT_Rust", segments=8, name="Frontissa"))
        # Placa blanca de caracteristiques.
        p.append(box((0.035, 0.40, 0.28), (end_x + 0.045, -0.55, 1.65), mat_name="MAT_Paper", bevel=0.008))
        return finish_asset(p, name)
    return fn


# ===========================================================================
#  6. Far Brutalista de El Raso
# ===========================================================================
def pb_lighthouse():
    p = []
    # Sòcol escalonat octogonal.
    p.append(chamfered_frustum(7.2, 7.2, 6.6, 6.6, 0.0, 0.6, chamfer=0.95,
                               mat_name="MAT_CoastConcreteDark", bevel=0.04, name="Socol1"))
    p.append(chamfered_frustum(6.2, 6.2, 5.8, 5.8, 0.6, 1.4, chamfer=0.78,
                               mat_name="MAT_CoastConcrete", bevel=0.04, name="Socol2"))
    # Torre troncopiramidal de formigo vist amb xamfrans.
    z0, z1 = 1.4, 16.6
    p.append(chamfered_frustum(5.0, 5.0, 3.4, 3.4, z0, z1, chamfer=0.45,
                               mat_name="MAT_CoastConcrete", bevel=0.05, name="Torre"))
    def tw(z):
        return 5.0 + (3.4 - 5.0) * (z - z0) / (z1 - z0)
    # Llindes horitzontals d'encofrat.
    for zz in (4.2, 6.8, 9.4, 12.0, 14.6):
        w = tw(zz) + 0.07
        p.append(chamfered_frustum(w, w, w, w, zz - 0.045, zz + 0.045,
                                   chamfer=max(0.2, 0.45 * w / 5.0), mat_name="MAT_CoastConcreteDark",
                                   bevel=0.012, name="JuntaEncofrat"))
    # Finestres espitlleres alternes.
    slots = [(6.1, "front"), (8.9, "right"), (10.3, "front"), (12.1, "left"), (13.1, "back")]
    for zz, face in slots:
        w = tw(zz)
        if face == "front":
            p.append(box((0.26, 0.12, 1.45), (0.0, -(w * 0.5 - 0.02), zz + 0.7),
                         mat_name="MAT_GlassDirty", bevel=0.02, name="Espitllera"))
            p.append(box((0.44, 0.28, 0.10), (0.0, -(w * 0.5 - 0.03), zz - 0.05),
                         mat_name="MAT_CoastConcreteDark", bevel=0.02, name="Ampit"))
        elif face == "back":
            p.append(box((0.26, 0.12, 1.45), (0.0, (w * 0.5 - 0.02), zz + 0.7),
                         mat_name="MAT_GlassDirty", bevel=0.02, name="Espitllera"))
            p.append(box((0.44, 0.28, 0.10), (0.0, (w * 0.5 - 0.03), zz - 0.05),
                         mat_name="MAT_CoastConcreteDark", bevel=0.02, name="Ampit"))
        else:
            sx = 1.0 if face == "right" else -1.0
            p.append(box((0.12, 0.26, 1.45), (sx * (w * 0.5 - 0.02), 0.0, zz + 0.7),
                         mat_name="MAT_GlassDirty", bevel=0.02, name="Espitllera"))
            p.append(box((0.28, 0.44, 0.10), (sx * (w * 0.5 - 0.03), 0.0, zz - 0.05),
                         mat_name="MAT_CoastConcreteDark", bevel=0.02, name="Ampit"))
    # Portal d'entrada racionalista, porta d'acer i graons.
    for sx in (-1.0, 1.0):
        p.append(box((0.24, 0.42, 2.7), (sx * 0.74, -2.62, 2.78), mat_name="MAT_CoastConcreteDark",
                     bevel=0.03, name="Portal"))
    p.append(box((1.72, 0.42, 0.30), (0.0, -2.62, 4.06), mat_name="MAT_CoastConcreteDark", bevel=0.03))
    p.append(box((2.1, 1.35, 0.17), (0.0, -3.18, 4.28), rot=(radians(-4.0), 0.0, 0.0),
                 mat_name="MAT_CoastConcrete", bevel=0.035, name="Tendal"))
    for sx in (-0.9, 0.9):
        p.append(cylinder_between((sx, -3.7, 4.24), (sx * 1.15, -2.55, 5.25), 0.035, "MAT_Rust", 8, name="Tirant"))
    p.append(box((1.08, 0.14, 2.05), (0.0, -2.50, 2.44), mat_name="MAT_ContainerBlue", bevel=0.035, name="PortaFar"))
    p.append(box((0.78, 0.05, 0.62), (0.0, -2.58, 3.02), mat_name="MAT_ContainerBlue", bevel=0.02))
    p.append(box((0.78, 0.05, 0.86), (0.0, -2.58, 1.88), mat_name="MAT_ContainerBlue", bevel=0.02))
    p.append(box((0.16, 0.08, 0.06), (0.36, -2.62, 2.25), mat_name="MAT_Rust", bevel=0.015, name="Manoia"))
    p.append(box((1.16, 0.10, 0.14), (0.0, -2.50, 3.52), mat_name="MAT_GlassDirty", bevel=0.02))
    for i in range(3):
        p.append(box((2.6 - float(i) * 0.15, 0.48, 0.34), (0.0, -3.42 - float(i) * 0.36, 1.23 - float(i) * 0.34),
                     mat_name="MAT_CoastConcreteDark" if i == 0 else "MAT_CoastConcrete", bevel=0.03, name="Grao"))
    # Cos annex baix a la dreta (sala de màquines / magatzem).
    p.append(box((3.2, 4.2, 3.1), (4.35, 0.55, 1.55), mat_name="MAT_CoastConcrete", bevel=0.05, name="Annex"))
    p.append(box((3.8, 4.8, 0.26), (4.35, 0.55, 3.23), mat_name="MAT_CoastConcreteDark", bevel=0.04, name="CobertaAnnex"))
    p.append(box((3.8, 0.16, 0.26), (4.35, -1.85, 3.48), mat_name="MAT_CoastConcrete", bevel=0.025))
    p.append(box((0.16, 4.8, 0.26), (6.15, 0.55, 3.48), mat_name="MAT_CoastConcrete", bevel=0.025))
    p.append(box((0.95, 0.10, 1.95), (4.0, -1.58, 1.0), mat_name="MAT_ContainerBlue", bevel=0.035, name="PortaAnnex"))
    p.append(box((0.45, 0.12, 0.55), (5.35, -1.58, 2.1), mat_name="MAT_GlassDirty", bevel=0.025, name="FinestraAnnex"))
    p.append(box((0.62, 0.16, 0.10), (5.35, -1.64, 1.80), mat_name="MAT_CoastConcreteDark", bevel=0.02))
    p.append(box((0.85, 0.10, 0.62), (4.1, 1.8, 2.15), mat_name="MAT_CoastConcreteDark", bevel=0.025))
    for k in range(5):
        p.append(box((0.76, 0.08, 0.05), (4.1, 1.74, 1.94 + float(k) * 0.11), rot=(radians(28.0), 0.0, 0.0),
                     mat_name="MAT_Rust", bevel=0.012, name="Persiana"))
    p.append(box((0.28, 0.20, 0.42), (3.05, -1.66, 1.55), mat_name="MAT_ContainerFrame", bevel=0.025))
    p.append(cylinder_between((3.05, -1.58, 1.76), (3.05, -1.58, 3.45), 0.035, "MAT_Rust", 8, name="Conduit"))
    p.append(cylinder_between((3.05, -1.58, 3.45), (2.2, -1.58, 3.45), 0.035, "MAT_Rust", 8, name="Conduit"))
    # Galeria cantileverada amb permòdols, barana i llanterna.
    p.append(cylinder(3.12, 0.44, (0.0, 0.0, 16.9), mat_name="MAT_CoastConcrete", segments=24, bevel=0.045))
    p.append(cylinder(2.45, 0.30, (0.0, 0.0, 16.55), mat_name="MAT_CoastConcreteDark", segments=20, bevel=0.03))
    for i in range(8):
        a = tau * float(i) / 8.0
        xc, yc = cos(a) * 2.35, sin(a) * 2.35
        p.append(box((1.15, 0.24, 0.60), (xc, yc, 16.42), rot=(0.0, 0.0, a + pi * 0.5),
                     mat_name="MAT_CoastConcreteDark", bevel=0.03, name="Permodol"))
    for i in range(24):
        a = tau * float(i) / 24.0
        xc, yc = cos(a) * 2.96, sin(a) * 2.96
        p.append(cylinder(0.035, 1.05, (xc, yc, 17.65), mat_name="MAT_Steel", segments=8, name="BaranaPost"))
    p.append(torus(2.96, 0.045, (0.0, 0.0, 18.18), mat_name="MAT_Steel", major_seg=32, minor_seg=8, name="PassamaFar"))
    p.append(torus(2.96, 0.028, (0.0, 0.0, 17.68), mat_name="MAT_Rust", major_seg=32, minor_seg=6, name="BaranaMitja"))
    p.append(cylinder(1.85, 0.28, (0.0, 0.0, 17.24), mat_name="MAT_CoastConcreteDark", segments=20, bevel=0.03))
    p.append(cylinder(1.52, 2.15, (0.0, 0.0, 18.55), mat_name="MAT_GlassDirty", segments=24, name="Llanterna"))
    for i in range(12):
        a = tau * float(i) / 12.0
        xc, yc = cos(a) * 1.55, sin(a) * 1.55
        p.append(cylinder(0.045, 2.2, (xc, yc, 18.55), mat_name="MAT_ContainerFrame", segments=8, name="MuntantLlanterna"))
    for zz in (17.5, 18.55, 19.6):
        p.append(torus(1.56, 0.045, (0.0, 0.0, zz), mat_name="MAT_ContainerFrame", major_seg=24, minor_seg=6))
    p.append(cylinder(0.48, 0.75, (0.0, 0.0, 17.7), mat_name="MAT_Iron", segments=16, bevel=0.02))
    p.append(lathe([(0.0, 18.08), (0.72, 18.08), (0.82, 18.30), (0.66, 18.52), (0.82, 18.74),
                    (0.72, 18.96), (0.0, 18.96)], mat_name="MAT_BeaconLamp", segments=20, loc=(0, 0, 0)))
    p.append(cylinder(0.28, 1.1, (0.0, 0.0, 18.55), mat_name="MAT_BeaconLamp", segments=16))
    # Coberta de coure oxidat, parallamps i antena amb llum vermella.
    p.append(lathe([(2.18, 19.62), (2.22, 19.78), (1.95, 19.95), (1.4, 20.30),
                    (0.68, 20.63), (0.16, 20.80), (0.0, 20.84)],
                   mat_name="MAT_CopperPatina", segments=24, loc=(0, 0, 0), name="CobertaFar"))
    p.append(torus(2.18, 0.07, (0.0, 0.0, 19.64), mat_name="MAT_Iron", major_seg=24, minor_seg=6))
    p.append(cylinder(0.05, 1.5, (0.0, 0.0, 21.5), mat_name="MAT_Steel", segments=8, name="Parallamps"))
    p.append(cylinder(0.085, 2.5, (1.15, 0.85, 20.9), mat_name="MAT_Steel", segments=10))
    p.append(box((1.3, 0.07, 0.07), (1.15, 0.85, 21.5), mat_name="MAT_Steel", bevel=0.015))
    p.append(box((0.8, 0.06, 0.06), (1.15, 0.85, 21.9), mat_name="MAT_Steel", bevel=0.015))
    p.append(box((0.20, 0.20, 0.20), (1.15, 0.85, 22.18), mat_name="MAT_RedLight", bevel=0.03, name="LlumAntena"))
    # Escala d'acer al darrere de la torre.
    p.append(cylinder_between((-0.24, 2.56, 1.6), (-0.24, 1.76, 16.8), 0.035, "MAT_Steel", 8, name="EscalaRail"))
    p.append(cylinder_between((0.24, 2.56, 1.6), (0.24, 1.76, 16.8), 0.035, "MAT_Steel", 8, name="EscalaRail"))
    for k in range(1, 42):
        t = float(k) / 43.0
        zz = 1.6 + t * 15.2
        yy = 2.56 + (1.76 - 2.56) * t
        p.append(cylinder_between((-0.24, yy, zz), (0.24, yy, zz), 0.025, "MAT_Rust", 6, name="EsglaoEscala"))
    # Fanals i canalons.
    p.append(box((0.24, 0.16, 0.36), (1.5, -2.48, 2.9), mat_name="MAT_CoastConcreteDark", bevel=0.025))
    p.append(box((0.18, 0.10, 0.22), (1.5, -2.55, 2.86), mat_name="MAT_PorchLamp", bevel=0.03))
    p.append(cylinder_between((2.7, 0.55, 3.22), (2.7, 0.55, 15.9), 0.055, "MAT_Rust", 8, name="Baixant"))
    return finish_asset(p, "PB_Lighthouse")


# ===========================================================================
#  7. Caseta de la Confraria de Pescadors (Brutalista)
# ===========================================================================
def pb_coast_station():
    p = []
    # Sòcol i graó d'entrada.
    p.append(box((7.8, 4.6, 0.35), (0.0, 0.0, 0.175), mat_name="MAT_CoastConcreteDark", bevel=0.035, name="Socol"))
    p.append(box((1.8, 0.72, 0.18), (1.95, -2.55, 0.09), mat_name="MAT_CoastConcrete", bevel=0.03, name="Grao"))
    # Interiors foscos darrere de portes i finestres.
    p.append(box((6.2, 3.1, 2.6), (0.0, 0.0, 1.9), mat_name="MAT_ShipVoid", bevel=0.0, name="InteriorFosc"))
    # Mur frontal (y=-1.72) amb obertura de finestra i porta.
    p.append(box((4.95, 0.36, 1.20), (-1.025, -1.72, 0.95), mat_name="MAT_CoastConcrete", bevel=0.035))
    p.append(box((1.05, 0.36, 1.20), (2.975, -1.72, 0.95), mat_name="MAT_CoastConcrete", bevel=0.035))
    p.append(box((7.0, 0.36, 0.75), (0.0, -1.72, 2.925), mat_name="MAT_CoastConcrete", bevel=0.035))
    p.append(box((1.05, 0.36, 0.20), (1.95, -1.72, 2.45), mat_name="MAT_CoastConcrete", bevel=0.03))
    p.append(box((0.55, 0.36, 1.00), (-3.225, -1.72, 2.05), mat_name="MAT_CoastConcrete", bevel=0.03))
    p.append(box((1.15, 0.36, 1.00), (0.875, -1.72, 2.05), mat_name="MAT_CoastConcrete", bevel=0.03))
    p.append(box((1.05, 0.36, 1.00), (2.975, -1.72, 2.05), mat_name="MAT_CoastConcrete", bevel=0.03))
    # Mur del darrere i murs laterals.
    p.append(box((7.0, 0.36, 2.95), (0.0, 1.72, 1.825), mat_name="MAT_CoastConcrete", bevel=0.035, name="MurDarrere"))
    for sx in (-1.0, 1.0):
        p.append(box((0.36, 3.8, 2.95), (sx * 3.32, 0.0, 1.825), mat_name="MAT_CoastConcrete", bevel=0.035, name="MurLateral"))
    # Finestra de cinta amb vidre brut, marc d'acer i muntants.
    p.append(box((3.25, 0.05, 0.96), (-1.325, -1.76, 2.05), mat_name="MAT_GlassDirty", bevel=0.015, name="VidreCinta"))
    for zz in (1.55, 2.55):
        p.append(box((3.36, 0.12, 0.07), (-1.325, -1.80, zz), mat_name="MAT_ContainerFrame", bevel=0.015))
    for xx in (-2.95, 0.3):
        p.append(box((0.07, 0.12, 1.0), (xx, -1.80, 2.05), mat_name="MAT_ContainerFrame", bevel=0.015))
    for xx in (-2.15, -1.33, -0.51):
        p.append(box((0.055, 0.12, 0.96), (xx, -1.80, 2.05), mat_name="MAT_ContainerFrame", bevel=0.012))
    p.append(box((3.5, 0.48, 0.13), (-1.325, -1.98, 1.52), mat_name="MAT_CoastConcreteDark", bevel=0.03, name="AmpitCinta"))
    # Porta d'acer, marc, panells i manovella.
    p.append(box((1.10, 0.14, 2.10), (1.95, -1.68, 1.36), mat_name="MAT_ContainerFrame", bevel=0.025))
    p.append(box((0.96, 0.08, 1.96), (1.95, -1.72, 1.36), mat_name="MAT_ContainerBlue", bevel=0.03, name="PortaEstacio"))
    p.append(box((0.72, 0.045, 0.66), (1.95, -1.77, 1.72), mat_name="MAT_ContainerBlue", bevel=0.025))
    p.append(box((0.72, 0.045, 0.72), (1.95, -1.77, 0.90), mat_name="MAT_ContainerBlue", bevel=0.025))
    p.append(box((0.42, 0.06, 0.20), (1.95, -1.79, 2.07), mat_name="MAT_GlassDirty", bevel=0.015))
    p.append(box((0.16, 0.09, 0.06), (2.34, -1.80, 1.38), mat_name="MAT_Rust", bevel=0.015, name="Manoia"))
    for zz in (0.62, 1.36, 2.08):
        p.append(box((0.07, 0.10, 0.16), (1.44, -1.77, zz), mat_name="MAT_Rust", bevel=0.015))
    # Toldilla de formigó damunt la porta amb tirants.
    p.append(box((2.35, 1.35, 0.18), (1.95, -2.38, 2.72), rot=(radians(-3.0), 0.0, 0.0),
                 mat_name="MAT_CoastConcrete", bevel=0.035, name="ToldillaEstacio"))
    for sx in (0.95, 2.95):
        p.append(cylinder_between((sx, -2.95, 2.66), (sx, -1.95, 3.42), 0.035, "MAT_Rust", 8, name="TirantToldilla"))
    # Finestres espitlleres laterals i del darrere.
    for sx in (-1.0, 1.0):
        p.append(box((0.10, 1.35, 0.38), (sx * 3.50, 0.35, 2.2), mat_name="MAT_GlassDirty", bevel=0.02, name="EspitlleraLateral"))
        p.append(box((0.18, 1.55, 0.10), (sx * 3.55, 0.35, 1.96), mat_name="MAT_CoastConcreteDark", bevel=0.02))
        for yy in (-0.25, 0.35, 0.95):
            p.append(box((0.06, 0.055, 0.38), (sx * 3.53, yy, 2.2), mat_name="MAT_ContainerFrame", bevel=0.01))
    p.append(box((1.4, 0.10, 0.36), (0.0, 1.90, 2.2), mat_name="MAT_GlassDirty", bevel=0.02, name="EspitlleraDarrere"))
    p.append(box((1.6, 0.16, 0.10), (0.0, 1.94, 1.97), mat_name="MAT_CoastConcreteDark", bevel=0.02))
    # Coberta plana amb volada, ampit i desguassos.
    p.append(box((8.0, 4.9, 0.28), (0.0, 0.0, 3.44), mat_name="MAT_CoastConcrete", bevel=0.04, name="CobertaEstacio"))
    p.append(box((8.0, 0.16, 0.30), (0.0, -2.37, 3.71), mat_name="MAT_CoastConcrete", bevel=0.025))
    p.append(box((8.0, 0.16, 0.30), (0.0, 2.37, 3.71), mat_name="MAT_CoastConcrete", bevel=0.025))
    for sx in (-1.0, 1.0):
        p.append(box((0.16, 4.4, 0.30), (sx * 3.92, 0.0, 3.71), mat_name="MAT_CoastConcrete", bevel=0.025))
    p.append(box((0.22, 0.22, 0.45), (-2.7, 1.4, 3.75), mat_name="MAT_CoastConcreteDark", bevel=0.025, name="XemeneiaVent"))
    p.append(box((0.30, 0.30, 0.10), (-2.7, 1.4, 4.02), mat_name="MAT_Rust", bevel=0.02))
    p.append(cylinder(0.035, 2.3, (2.9, -1.1, 4.75), mat_name="MAT_Steel", segments=8, name="Antena"))
    p.append(box((0.9, 0.05, 0.05), (2.9, -1.1, 5.35), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.6, 0.05, 0.05), (2.9, -1.1, 5.0), mat_name="MAT_Steel", bevel=0.012))
    p.append(cylinder_between((3.55, -2.0, 3.35), (3.55, -2.0, 1.1), 0.07, "MAT_Rust", 10, name="Baixant"))
    # Rètol de formigó, quadre elèctric, conducte i llum de portal.
    p.append(box((4.0, 0.10, 0.34), (-1.25, -1.92, 2.94), mat_name="MAT_CoastConcreteDark", bevel=0.025, name="PlacaRetol"))
    p.append(box((0.42, 0.20, 0.56), (-3.05, -1.94, 1.75), mat_name="MAT_ContainerFrame", bevel=0.03, name="Quadre"))
    p.append(box((0.30, 0.04, 0.42), (-3.05, -2.05, 1.75), mat_name="MAT_CoastConcreteDark", bevel=0.015))
    p.append(cylinder_between((-3.05, -1.98, 2.03), (-3.05, -1.98, 3.42), 0.032, "MAT_Rust", 8, name="Conduit"))
    p.append(box((0.24, 0.18, 0.34), (0.75, -1.96, 2.86), mat_name="MAT_CoastConcreteDark", bevel=0.025))
    p.append(box((0.18, 0.10, 0.20), (0.75, -2.04, 2.82), mat_name="MAT_PorchLamp", bevel=0.03, name="FanalPortal"))
    # Banc de formigó i pica exterior a la façana.
    p.append(box((2.4, 0.55, 0.12), (-1.3, -2.18, 0.62), mat_name="MAT_CoastConcrete", bevel=0.03, name="Banc"))
    for xx in (-2.35, -0.25):
        p.append(box((0.22, 0.45, 0.56), (xx, -2.18, 0.35), mat_name="MAT_CoastConcreteDark", bevel=0.025))
    return finish_asset(p, "PB_CoastStation")


# ===========================================================================
#  8-9. Embarcador de formigó (tram sencer i tram trencat)
# ===========================================================================
def pb_jetty_slab():
    p = []
    p.append(box((3.2, 6.0, 0.22), (0.0, 0.0, -0.11), mat_name="MAT_CoastConcrete", bevel=0.03, name="Llosa"))
    p.append(box((0.18, 6.0, 0.24), (1.51, 0.0, 0.11), mat_name="MAT_CoastConcrete", bevel=0.025, name="Vorada"))
    p.append(box((0.12, 6.0, 0.12), (-1.54, 0.0, 0.05), mat_name="MAT_CoastConcreteDark", bevel=0.02))
    p.append(box((3.2, 0.03, 0.015), (0.0, 0.0, 0.006), mat_name="MAT_CoastConcreteDark", bevel=0.004, name="JuntaDilatacio"))
    for i in range(1, 4):
        p.append(box((2.9, 0.025, 0.012), (0.0, -3.0 + float(i) * 1.5, 0.006),
                     mat_name="MAT_CoastConcreteDark", bevel=0.003))
    # Bigues i travessers.
    for sx in (-1.25, 1.25):
        p.append(box((0.32, 6.0, 0.44), (sx, 0.0, -0.44), mat_name="MAT_CoastConcrete", bevel=0.03, name="Biga"))
    p.append(box((0.26, 6.0, 0.38), (0.0, 0.0, -0.41), mat_name="MAT_CoastConcrete", bevel=0.025))
    for yy in (-2.72, 2.72):
        p.append(box((3.2, 0.24, 0.36), (0.0, yy, -0.40), mat_name="MAT_CoastConcreteDark", bevel=0.025))
    # Piles de formigó dins l'aigua amb anell de marea.
    for sx in (-1.25, 1.25):
        for yy in (-2.55, 2.55):
            p.append(cylinder(0.25, 1.9, (sx, yy, -1.35), mat_name="MAT_CoastConcreteDark",
                              segments=14, bevel=0.03, name="Pila"))
            p.append(cylinder(0.28, 0.28, (sx, yy, -0.62), mat_name="MAT_Seaweed", segments=14))
            p.append(cylinder(0.27, 0.18, (sx, yy, -2.2), mat_name="MAT_Rust", segments=14))
    # Barana d'acer a un costat, amb un tram doblegat.
    for yy in (-2.75, -0.92, 0.92):
        p.append(cylinder(0.035, 1.05, (-1.48, yy, 0.525), mat_name="MAT_Steel", segments=8))
    # Darrer post doblegat per la mar.
    p.append(cylinder_between((-1.48, 2.75, 0.0), (-1.38, 2.95, 0.95), 0.035, "MAT_Steel", 8, name="PostDoblegat"))
    p.append(cylinder_between((-1.48, -2.75, 1.05), (-1.48, -0.92, 1.05), 0.045, "MAT_Steel", 8, name="Passama"))
    p.append(cylinder_between((-1.48, -0.92, 1.05), (-1.48, 0.92, 1.05), 0.045, "MAT_Steel", 8, name="Passama"))
    p.append(cylinder_between((-1.48, 0.92, 1.05), (-1.38, 2.95, 0.95), 0.045, "MAT_Rust", 8, name="Passama"))
    p.append(cylinder_between((-1.48, -2.75, 0.58), (-1.48, 2.75, 0.58), 0.028, "MAT_Rust", 8, name="BaranaMitja"))
    # Bitàcula de ferro colat i desguàs.
    p.append(lathe([(0.0, 0.0), (0.20, 0.0), (0.19, 0.08), (0.11, 0.16), (0.12, 0.34),
                    (0.18, 0.42), (0.18, 0.50), (0.0, 0.50)], mat_name="MAT_Rust", segments=14,
                   loc=(1.42, -2.1, 0.23)))
    p.append(box((0.17, 0.10, 0.03), (1.42, -2.1, 0.74), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.18, 0.16, 0.10), (1.46, 1.6, 0.17), mat_name="MAT_ShipVoid", bevel=0.015))
    return finish_asset(p, "PB_JettySlab")


def pb_jetty_broken():
    p = []
    # Restes de llosa amb vora trencada.
    outline = [(-1.6, -3.0), (1.6, -3.0), (1.6, 0.2), (1.15, 0.85), (0.35, 1.35),
               (-0.45, 0.72), (-1.15, 1.2), (-1.6, 0.35)]
    p.append(prism_xy(outline, -0.22, 0.0, mat_name="MAT_CoastConcrete", bevel=0.028, name="LlosaTrencada"))
    p.append(box((0.18, 3.5, 0.24), (1.51, -1.25, 0.11), mat_name="MAT_CoastConcrete", bevel=0.025))
    p.append(box((0.12, 3.3, 0.12), (-1.54, -1.35, 0.05), mat_name="MAT_CoastConcreteDark", bevel=0.02))
    for sx in (-1.25, 1.25):
        p.append(box((0.32, 3.9, 0.44), (sx, -1.2, -0.44), mat_name="MAT_CoastConcrete", bevel=0.03, name="BigaTrencada"))
    for sx in (-1.25, 1.25):
        p.append(cylinder(0.25, 1.9, (sx, -2.55, -1.35), mat_name="MAT_CoastConcreteDark",
                          segments=14, bevel=0.03))
        p.append(cylinder(0.28, 0.28, (sx, -2.55, -0.62), mat_name="MAT_Seaweed", segments=14))
    # Ferrers exposats i doblegats de la vora trencada.
    rebar = [((-1.2, -0.5, -0.05), (-1.05, 1.05, -0.02)), ((0.25, -0.4, -0.05), (0.4, 1.3, -0.25)),
             ((0.95, -0.4, -0.05), (1.1, 1.0, 0.15)), ((-0.35, -0.3, -0.08), (-0.4, 0.85, -0.55)),
             ((-0.9, -0.4, -0.18), (-0.75, 1.05, -0.5)), ((0.6, -0.4, -0.18), (0.7, 1.25, -0.7))]
    for a, b in rebar:
        p.append(cylinder_between(a, b, 0.022, "MAT_Rust", 6, name="Ferro"))
    for a, b in ([(1.25, -2.75, 0.0), (1.35, -0.2, -0.6)],):
        p.append(cylinder_between(a, b, 0.032, "MAT_Rust", 8, name="FerroBiga"))
    for yy in (-2.7, -1.0):
        p.append(cylinder(0.035, 1.05, (-1.48, yy, 0.525), mat_name="MAT_Steel", segments=8))
    p.append(cylinder_between((-1.48, -2.7, 1.05), (-1.48, -1.0, 1.05), 0.045, "MAT_Steel", 8))
    p.append(cylinder_between((-1.48, -1.0, 1.05), (-1.32, -0.15, 0.55), 0.045, "MAT_Rust", 8, name="PassamaTrencat"))
    p.append(cylinder_between((-1.48, -2.7, 0.58), (-1.48, -1.0, 0.58), 0.028, "MAT_Rust", 8))
    # Blocs caiguts al costat.
    p.append(prism_xz([(-1.2, 0.0), (-0.2, -0.2), (0.3, 0.35), (-0.15, 0.7), (-0.95, 0.55)],
                      0.45, mat_name="MAT_CoastConcreteDark", bevel=0.03, loc=(2.35, 0.6, -0.1),
                      rot=(0.25, 0.5, 0.3), name="BlocCaigut"))
    p.append(box((0.7, 0.55, 0.45), (2.2, -1.6, -0.15), rot=(0.2, 0.4, -0.3),
                 mat_name="MAT_CoastConcrete", bevel=0.035, name="BlocCaigut"))
    return finish_asset(p, "PB_JettyBroken")


# ===========================================================================
#  10-13. Defenses marítimes, tanca del camí i fita
# ===========================================================================
def pb_breakwater():
    p = []
    p.append(chamfered_frustum(2.3, 2.3, 2.02, 2.02, 0.0, 1.85, chamfer=0.28,
                               mat_name="MAT_CoastConcrete", bevel=0.06, name="BlocEscullera"))
    # Capses d'izada discretes a la cara superior i junta de formigonat.
    for sx in (-0.34, 0.34):
        p.append(box((0.24, 0.36, 0.045), (sx, 0.0, 1.86), mat_name="MAT_CoastConcreteDark",
                     bevel=0.02, name="CapsaIzada"))
    p.append(ring_plane((0.0, 0.0, 1.88), (0.0, 0.0, 1.0), 0.18, 0.04, "MAT_Rust", "AnellaIzada"))
    p.append(box((0.46, 0.04, 0.46), (0.68, -1.03, 0.48), mat_name="MAT_Seaweed",
                 bevel=0.015, name="Alga"))
    p.append(box((0.38, 0.03, 0.34), (-0.76, -1.02, 0.27), mat_name="MAT_Seaweed",
                 rot=(0.0, 0.0, 0.18), bevel=0.015, name="Alga"))
    return finish_asset(p, "PB_BreakwaterBlock")


def pb_seawall():
    p = []
    p.append(box((6.0, 0.56, 2.2), (0.0, 0.0, 1.1), mat_name="MAT_CoastConcrete", bevel=0.04, name="Mur"))
    p.append(box((6.04, 0.70, 0.16), (0.0, 0.0, 2.28), mat_name="MAT_CoastConcreteDark", bevel=0.03, name="Remat"))
    p.append(box((6.0, 0.86, 0.28), (0.0, 0.0, 0.14), mat_name="MAT_CoastConcreteDark", bevel=0.03, name="Sabata"))
    for xx in (-2.0, 0.0, 2.0):
        p.append(prism_yz([(0.26, 0.28), (0.98, 0.28), (0.28, 2.05)], xx, 0.34,
                          "MAT_CoastConcrete", bevel=0.03, name="Contrafort"))
    for xx in (-3.0, -1.0, 1.0, 3.0):
        p.append(box((0.035, 0.60, 2.12), (xx, 0.0, 1.14), mat_name="MAT_CoastConcreteDark", bevel=0.008, name="Junta"))
    for xx in (-1.7, 0.1, 1.8):
        p.append(box((0.14, 0.05, 0.14), (xx, -0.285, 0.62), mat_name="MAT_ShipVoid", bevel=0.02, name="Desguas"))
        p.append(box((0.10, 0.02, 0.62), (xx, -0.295, 0.34), mat_name="MAT_Rust", bevel=0.01, name="Rovell"))
    p.append(box((0.34, 0.06, 0.34), (1.15, -0.31, 1.35), mat_name="MAT_Rust", bevel=0.025))
    p.append(ring_plane((1.15, -0.44, 1.22), (0.0, 1.0, 0.0), 0.16, 0.035, "MAT_Rust", "AnellaMooring"))
    for zz in (0.42, 2.05):
        p.append(box((5.7, 0.02, 0.045), (0.0, -0.295, zz), mat_name="MAT_CoastConcreteDark", bevel=0.008))
    return finish_asset(p, "PB_SeaWallSegment")


def pb_guardrail():
    p = []
    p.append(box((3.0, 0.30, 0.26), (0.0, 0.0, 0.13), mat_name="MAT_CoastConcrete", bevel=0.03, name="Vorada"))
    for xx in (-1.32, 0.0, 1.32):
        p.append(box((0.18, 0.18, 0.04), (xx, 0.0, 0.28), mat_name="MAT_Rust", bevel=0.012))
        p.append(cylinder(0.045, 0.98, (xx, 0.0, 0.75), mat_name="MAT_Steel", segments=10, bevel=0.008))
    p.append(cylinder_between((-1.5, 0.0, 1.22), (1.5, 0.0, 1.22), 0.042, "MAT_Steel", 10, name="Passama"))
    p.append(cylinder_between((-1.5, 0.0, 0.86), (1.5, 0.0, 0.86), 0.028, "MAT_Rust", 8, name="BaranaMitja"))
    p.append(box((0.22, 0.16, 0.025), (0.0, -0.04, 1.30), mat_name="MAT_Paper", bevel=0.005))
    return finish_asset(p, "PB_GuardRail")


def pb_fita():
    p = []
    p.append(box((1.05, 0.75, 0.20), (0.0, 0.0, 0.10), mat_name="MAT_CoastConcreteDark", bevel=0.035, name="BaseFita"))
    p.append(frustum(0.80, 0.54, 0.64, 0.42, 0.20, 1.78, mat_name="MAT_CoastConcrete", bevel=0.04, name="CosFita"))
    p.append(box((0.62, 0.40, 0.10), (0.0, 0.0, 1.83), mat_name="MAT_CoastConcreteDark", bevel=0.025, name="CoronaFita"))
    # Placa d'acer encastada amb rivets i banda blanca.
    p.append(box((0.46, 0.05, 0.52), (0.0, -0.285, 1.15), mat_name="MAT_ContainerFrame", bevel=0.025, name="PlacaFita"))
    p.append(box((0.34, 0.025, 0.30), (0.0, -0.315, 1.22), mat_name="MAT_CoastConcreteDark", bevel=0.012))
    p.append(box((0.30, 0.02, 0.05), (0.0, -0.33, 1.02), mat_name="MAT_Paper", bevel=0.006))
    for sx in (-0.18, 0.18):
        for sz in (0.93, 1.37):
            p.append(cylinder(0.022, 0.05, (sx, -0.31, sz), rot=(pi * 0.5, 0.0, 0.0),
                              mat_name="MAT_Chrome", segments=8))
    p.append(box((0.70, 0.04, 0.12), (0.0, -0.265, 0.48), mat_name="MAT_ShipWhite", bevel=0.015, name="FranjaFita"))
    return finish_asset(p, "PB_FitaMarker")


# ===========================================================================
#  14. Bot salvavides
# ===========================================================================
def pb_lifeboat():
    p = []
    ys = [2.55, 2.3, 1.8, 1.0, 0.0, -1.0, -1.8, -2.25, -2.6]
    rings = []
    for y in ys:
        if y >= 0.0:
            t = y / 2.55
            b = 1.02 * (1.0 - 0.36 * (t ** 2.0))
            bottom = 0.04 + 0.28 * (t ** 2.0)
            top = 0.78 + 0.06 * (t ** 2.0)
        else:
            t = (-y) / 2.6
            b = max(0.045, 1.02 * (1.0 - (t ** 1.75)))
            bottom = 0.04 + 0.34 * (t ** 1.8)
            top = 0.78 + 0.09 * (t ** 1.5)
        k = max(0.025, b * 0.16)
        bz = top - 0.30
        pts = [(-b, top), (-b * 0.86, bz), (-k, bottom), (k, bottom), (b * 0.86, bz), (b, top)]
        rings.append([(x, y, z) for x, z in pts])
    p.append(loft_rings(rings, "MAT_BoatOrange", "CascBot", 48.0))
    # Banyera fosca, bancs i regala blanca.
    p.append(box((1.55, 3.9, 0.12), (0.0, 0.0, 0.72), mat_name="MAT_ShipVoid", bevel=0.02, name="Banyera"))
    for by in (-1.15, -0.35, 0.45, 1.25):
        p.append(box((1.66, 0.28, 0.065), (0.0, by, 0.80), mat_name="MAT_DriftWood", bevel=0.02, name="Banc"))
    for sx in (-1.0, 1.0):
        p.append(box((0.10, 4.0, 0.075), (sx * 1.0, 0.0, 0.80), mat_name="MAT_ShipWhite", bevel=0.02, name="Regala"))
        p.append(box((0.035, 2.6, 0.11), (sx * 1.005, 0.0, 0.60), mat_name="MAT_ShipWhite", bevel=0.01, name="FranjaBlanca"))
        p.append(box((0.10, 0.5, 0.55), (sx * 0.96, 2.25, 0.58), mat_name="MAT_ShipRed", bevel=0.03))
        p.append(box((0.12, 0.16, 0.18), (sx * 0.94, 0.6, 0.86), mat_name="MAT_Rust", bevel=0.025, name="Estopa"))
        p.append(ring_plane((sx * 0.94, 0.6, 0.95), (0.0, 1.0, 0.0), 0.08, 0.022, "MAT_Iron", "ForcaRem"))
    p.append(box((0.12, 4.7, 0.09), (0.0, 0.0, 0.02), mat_name="MAT_ShipRed", bevel=0.025, name="Quilla"))
    p.append(box((0.14, 0.55, 0.35), (0.0, 2.55, 0.30), mat_name="MAT_ShipRed", bevel=0.025, name="TimóBot"))
    # Remes desmuntades dins del bot.
    for sx, ang in ((-0.25, 0.10), (0.28, -0.07)):
        p.append(cylinder_between((sx, -1.75, 0.86), (sx + ang, 1.75, 0.86), 0.028, "MAT_Plywood", 8, name="Rem"))
        p.append(box((0.20, 0.62, 0.045), (sx + ang * 0.9, 1.72, 0.86), rot=(0.0, 0.0, ang),
                     mat_name="MAT_Plywood", bevel=0.02, name="Palada"))
    # Corda a proa i número pintat.
    for i in range(3):
        p.append(torus(0.20 - float(i) * 0.03, 0.04, (0.0, -2.15, 0.84 + float(i) * 0.055),
                       mat_name="MAT_MooringRope", major_seg=16, minor_seg=6, name="CordaBot"))
    p.append(box((0.26, 0.03, 0.10), (0.0, 2.58, 0.66), mat_name="MAT_Paper", bevel=0.008, name="NumeroBot"))
    return finish_asset(p, "PB_Lifeboat")


# ===========================================================================
#  15-16. Caixes de càrrega
# ===========================================================================
def _crate_base(open_top=False):
    p = []
    lx, wy, h = 0.95, 0.74, 0.86
    if open_top:
        p.append(box((lx - 0.08, wy - 0.08, h - 0.10), (0.0, 0.0, (h - 0.10) * 0.5 + 0.04),
                     mat_name="MAT_Plywood", bevel=0.025, name="CosCaixa"))
        p.append(box((lx - 0.2, wy - 0.2, 0.05), (0.0, 0.0, h - 0.03), mat_name="MAT_ShipVoid", bevel=0.005))
    else:
        p.append(box((lx - 0.08, wy - 0.08, h - 0.06), (0.0, 0.0, (h - 0.06) * 0.5 + 0.04),
                     mat_name="MAT_Plywood", bevel=0.025, name="CosCaixa"))
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            p.append(box((0.075, 0.075, h), (sx * (lx * 0.5 - 0.05), sy * (wy * 0.5 - 0.05), h * 0.5),
                         mat_name="MAT_DriftWoodDark", bevel=0.015, name="CantoneraFusta"))
    for sy in (-1.0, 1.0):
        for zz in (0.14, h - 0.14):
            p.append(box((lx, 0.06, 0.11), (0.0, sy * (wy * 0.5 - 0.03), zz),
                         mat_name="MAT_DriftWoodDark", bevel=0.015, name="Llisto"))
    for sx in (-1.0, 1.0):
        for zz in (0.14, h - 0.14):
            p.append(box((0.06, wy, 0.11), (sx * (lx * 0.5 - 0.03), 0.0, zz),
                         mat_name="MAT_DriftWoodDark", bevel=0.015))
    if not open_top:
        for k in range(4):
            p.append(box((lx - 0.06, wy / 4.0 - 0.02, 0.055), (0.0, -wy * 0.5 + 0.06 + float(k) * (wy - 0.12) / 3.0, h + 0.015),
                         mat_name="MAT_Plywood", bevel=0.018, name="TaulaTapa"))
    else:
        # Tapa mig oberta i una aïlla recolzada.
        p.append(box((lx - 0.06, wy * 0.42, 0.055), (0.02, wy * 0.30, h + 0.02), rot=(radians(-6.0), 0.0, radians(3.0)),
                     mat_name="MAT_Plywood", bevel=0.018, name="TapaOberta"))
        p.append(box((lx - 0.08, wy * 0.44, 0.055), (0.48, -wy * 0.68, h * 0.55), rot=(radians(76.0), 0.0, radians(-8.0)),
                     mat_name="MAT_Plywood", bevel=0.018, name="TapaRecolzada"))
        # Contingut: pots i palla.
        for sx, sy in ((-0.18, -0.08), (0.12, 0.06), (-0.02, 0.16)):
            p.append(cylinder(0.065, 0.17, (sx, sy, h - 0.10), mat_name="MAT_Steel", segments=12, bevel=0.01))
        p.append(box((0.30, 0.22, 0.04), (0.2, -0.12, h - 0.08), rot=(0.0, 0.0, 0.3), mat_name="MAT_Paper", bevel=0.015))
    # Faixa de ferro i estampat blanc.
    for xx in (-0.24, 0.24):
        p.append(box((0.055, wy + 0.03, h + 0.03), (xx, 0.0, h * 0.5), mat_name="MAT_Rust", bevel=0.008, name="CintaFerro"))
    p.append(box((0.46, 0.025, 0.22), (0.0, -wy * 0.5 - 0.005, h * 0.55), mat_name="MAT_Paper", bevel=0.008, name="Estampat"))
    p.append(box((0.32, 0.02, 0.045), (0.0, -wy * 0.5 - 0.022, h * 0.55 + 0.02), mat_name="MAT_ShipWhite", bevel=0.005))
    return p


def pb_crate():
    return finish_asset(_crate_base(False), "PB_CargoCrate")


def pb_crate_open():
    return finish_asset(_crate_base(True), "PB_CargoCrateOpen")


# ===========================================================================
#  17-18. Barrils de petroli
# ===========================================================================
def make_barrel(body_mat, band_mat, name):
    def fn():
        p = B.barrel_parts(body_mat=body_mat, band_mat=band_mat, cap_mat="MAT_Iron", hazard=False)
        p.append(box((0.22, 0.02, 0.16), (0.0, -0.295, 0.50), mat_name="MAT_Paper", bevel=0.008, name="Etiqueta"))
        p.append(box((0.15, 0.02, 0.05), (0.0, -0.307, 0.52), mat_name="MAT_ShipRed", bevel=0.005))
        return finish_asset(p, name)
    return fn


# ===========================================================================
#  19-21. Palet, rotllo de corda i foguera
# ===========================================================================
def pb_pallet():
    p = []
    lx, wy = 1.2, 1.0
    for sy in (-0.42, 0.0, 0.42):
        p.append(box((lx, 0.11, 0.022), (0.0, sy, 0.011), mat_name="MAT_DriftWood", bevel=0.006, name="FonsPalet"))
    for sx in (-0.55, 0.0, 0.55):
        for sy in (-0.42, 0.0, 0.42):
            p.append(box((0.11, 0.11, 0.10), (sx, sy, 0.072), mat_name="MAT_DriftWoodDark", bevel=0.01, name="BlocPalet"))
    for i in range(7):
        yy = -0.45 + float(i) * 0.15
        p.append(box((lx, 0.13, 0.026), (0.0, yy, 0.135), mat_name="MAT_DriftWood", bevel=0.008, name="TaulaPalet"))
    for sx in (-0.55, 0.55):
        for sy in (-0.42, 0.0, 0.42):
            p.append(cylinder(0.012, 0.03, (sx, sy, 0.152), mat_name="MAT_Rust", segments=6))
    return finish_asset(p, "PB_Pallet")


def pb_rope_coil():
    p = []
    for i in range(5):
        p.append(torus(0.34 - float(i) * 0.028, 0.05, (0.02 * sin(float(i) * 1.7), 0.015 * cos(float(i) * 2.1),
                    0.05 + float(i) * 0.045), mat_name="MAT_MooringRope",
                     major_seg=22, minor_seg=7, name="VoltaCorda"))
        p[-1].rotation_euler = (radians(3.0 * (i % 2)), radians(2.5 * sin(float(i))), 0.0)
    p.append(cylinder_between((0.32, 0.05, 0.06), (0.66, -0.22, 0.045), 0.048, "MAT_MooringRope", 8, name="CapCorda"))
    p.append(cylinder_between((0.55, -0.15, 0.045), (0.72, -0.34, 0.04), 0.042, "MAT_MooringRope", 8, name="CapCorda"))
    return finish_asset(p, "PB_RopeCoil")


def pb_campfire():
    p = []
    p.append(cylinder(0.44, 0.035, (0.0, 0.0, 0.018), mat_name="MAT_CoastConcreteDark", segments=16))
    for i in range(9):
        a = tau * float(i) / 9.0 + 0.15
        r = 0.60 + 0.05 * sin(float(i) * 2.3)
        p.append(prism_xz([(-0.18, -0.14), (0.16, -0.17), (0.22, 0.08), (-0.08, 0.17), (-0.20, 0.05)],
                          0.30, mat_name="MAT_CoastConcrete" if i % 3 else "MAT_CoastConcreteDark",
                          bevel=0.025, loc=(cos(a) * r, sin(a) * r, 0.11),
                          rot=(0.2 * sin(float(i)), a, 0.15 * cos(float(i) * 2.0)), name="PedraFoc"))
    for i in range(5):
        a = tau * float(i) / 5.0
        p.append(cylinder_between((cos(a) * 0.36, sin(a) * 0.36, 0.07),
                                  (cos(a + 2.4) * 0.10, sin(a + 2.4) * 0.10, 0.20),
                                  0.065, "MAT_DriftWoodDark", 8, name="TroncCremat"))
    for i in range(7):
        a = tau * float(i) / 7.0 + 0.3
        p.append(box((0.11, 0.09, 0.055), (cos(a) * 0.22, sin(a) * 0.22, 0.085),
                     rot=(0.0, 0.0, a), mat_name="MAT_Ember", bevel=0.015, name="Brasa"))
    for i in range(3):
        a = tau * float(i) / 3.0 + 0.4
        p.append(lathe([(0.0, 0.0), (0.075, 0.045), (0.095, 0.14), (0.055, 0.26), (0.0, 0.36)],
                       mat_name="MAT_CampfireFlame", segments=10,
                       loc=(cos(a) * 0.09, sin(a) * 0.09, 0.15 + 0.025 * float(i))))
    # Trípode amb calderó penjat.
    for i in range(3):
        a = tau * float(i) / 3.0 + 0.5
        p.append(cylinder_between((cos(a) * 0.62, sin(a) * 0.62, 0.05), (0.02 * cos(a), 0.02 * sin(a), 1.42),
                                  0.032, "MAT_Rust", 8, name="Potenca"))
    p.append(ring_plane((0.0, 0.0, 1.38), (0.0, 0.0, 1.0), 0.10, 0.022, "MAT_Iron", "AnellaTripode"))
    p.append(cylinder_between((0.0, 0.0, 1.38), (0.0, 0.0, 0.95), 0.014, "MAT_Iron", 6, name="Cadena"))
    p.append(lathe([(0.0, 0.70), (0.15, 0.70), (0.22, 0.80), (0.23, 0.94), (0.18, 1.00),
                    (0.0, 0.99)], mat_name="MAT_Iron", segments=16, loc=(0.0, 0.0, 0.0), name="Caldero"))
    p.append(ring_plane((0.0, 0.0, 1.18), (1.0, 0.0, 0.0), 0.19, 0.018, "MAT_Rust", "NansaCaldero"))
    return finish_asset(p, "PB_Campfire")


# ===========================================================================
#  22. Toldilla dels saquejadors
# ===========================================================================
def pb_scav_tent():
    p = []
    # Marc de tubs rovellats: tendal inclinat d'un sol vessant (front alt a -Y).
    def roof_z(y):
        return 2.52 + (1.28 - 2.52) * ((y + 1.95) / 3.90)
    for sx in (-1.95, 1.95):
        p.append(cylinder_between((sx, -1.50, 0.0), (sx, -1.58, 2.36), 0.045, "MAT_Rust", 10, name="PostDavanter"))
        p.append(cylinder_between((sx, 1.50, 0.0), (sx, 1.56, 1.40), 0.045, "MAT_Rust", 10, name="PostDarrere"))
        p.append(cylinder_between((sx, -1.95, 2.52), (sx, 1.95, 1.28), 0.05, "MAT_Rust", 10, name="Cavall"))
        for yy in (-1.50, 1.50):
            p.append(box((0.26, 0.26, 0.07), (sx, yy, 0.035), mat_name="MAT_CoastConcreteDark",
                         bevel=0.015, name="PeuTub"))
    for yy in (-1.78, -0.60, 0.60, 1.78):
        zz = roof_z(yy) + 0.02
        p.append(cylinder_between((-2.18, yy, zz), (2.18, yy, zz), 0.032, "MAT_Rust", 8, name="Travesser"))
    # Lona en panells solapats, amb una esquerda i vores irregulars.
    slope = atan2(2.552 - 1.248, 4.10)
    centers = [-1.67, -0.89, -0.11, 0.67, 1.45]
    widths = [4.30, 4.38, 3.10, 4.34, 4.18]
    xoffs = [0.0, 0.03, -0.62, -0.02, 0.05]
    for i in range(len(centers)):
        yy = centers[i]
        zz = roof_z(yy) + 0.075 - 0.025 * abs(sin(float(i) * 1.9))
        p.append(box((widths[i], 0.90, 0.035), (xoffs[i], yy, zz),
                     rot=(-slope, 0.0, 0.014 * sin(float(i) * 2.3)),
                     mat_name="MAT_Tarp", bevel=0.012, name="Lona"))
    # Dos petits retalls esquinçats a les cantonades de la vora davantera.
    for spec in [(-1.78, 0.52, 0.34), (1.66, 0.48, 0.27)]:
        xx, wid, hh = spec
        p.append(box((wid, 0.035, hh), (xx, -2.03, 2.50 - hh * 0.5),
                     rot=(radians(-7.0), radians(4.0 * sin(xx)), radians(3.0 * sin(xx * 3.0))),
                     mat_name="MAT_Tarp", bevel=0.014, name="RetallDavant"))
    # Faldó posterior parcial i una tira esqueixada a la dreta.
    p.append(box((2.75, 0.035, 0.72), (-0.72, 2.03, 0.96), rot=(radians(4.0), 0.0, radians(-1.5)),
                 mat_name="MAT_Tarp", bevel=0.014, name="FaldoDarrere"))
    p.append(box((0.82, 0.035, 0.50), (1.55, 2.03, 1.06), rot=(radians(5.0), radians(4.0), radians(4.0)),
                 mat_name="MAT_Tarp", bevel=0.014, name="TiraDarrere"))
    # Cordes i estaques.
    for sx in (-1.95, 1.95):
        for sy, topz in ((-1.95, 2.50), (1.95, 1.30)):
            peg = Vector((sx * 1.36, sy * 1.30, 0.06))
            p.append(cylinder_between((sx, sy, topz), tuple(peg), 0.018, "MAT_MooringRope", 6, name="CordaTensada"))
            p.append(cylinder_between(tuple(peg - Vector((0, 0, 0.06))), tuple(peg + Vector((0, 0.08, 0.18))),
                                      0.03, "MAT_Rust", 6, name="Estaca"))
    return finish_asset(p, "PB_ScavTent")


# ===========================================================================
#  23-24. Troncs d'arrossegament
# ===========================================================================
def _drift_log(length, radius, seed, name, bend=0.22):
    rng = random.Random(seed)
    rings = []
    steps = 14
    for k in range(steps + 1):
        t = float(k) / steps
        x = -length * 0.5 + t * length
        taper = 0.55 + 0.45 * sin(pi * min(1.0, t * 1.08)) ** 0.5
        rr = radius * taper * (1.0 + 0.16 * sin(float(k) * 2.3 + rng.uniform(-0.2, 0.2)))
        yc = bend * sin(pi * t) * length * 0.16 + 0.08 * sin(float(k) * 1.1)
        zc = rr + 0.015 + 0.05 * sin(pi * t)
        ring = []
        for i in range(9):
            a = tau * float(i) / 9.0
            rr2 = rr * (1.0 + 0.14 * sin(float(k) * 1.7 + float(i) * 2.1 + seed))
            ring.append((x, yc + rr2 * cos(a), max(0.01, zc + rr2 * sin(a) * 0.86)))
        rings.append(ring)
    p = [loft_rings(rings, "MAT_DriftWood", name + "_Tronc", 46.0)]
    # Branques trencades.
    for bi in range(2):
        xb = -length * 0.22 + float(bi) * length * 0.36
        yb = bend * sin(pi * 0.45) * length * 0.16
        p.append(cylinder_between((xb, yb, radius * 1.2), (xb + 0.45, yb + 0.55, radius * 2.0 + 0.25),
                                  0.065, "MAT_DriftWoodDark", 8, name="Branca"))
    return finish_asset(p, name)


def pb_drift_log_a():
    return _drift_log(4.4, 0.23, 41, "PB_DriftLogA", bend=0.25)


def pb_drift_log_b():
    return _drift_log(2.9, 0.32, 57, "PB_DriftLogB", bend=-0.18)


# ===========================================================================
#  25. Planxa del casc amb el nom del vaixell
# ===========================================================================
def pb_hull_plate():
    p = []
    outline = [(-2.65, -1.25), (-1.7, -1.35), (-0.4, -1.30), (0.9, -1.34), (1.9, -1.18),
               (2.55, -0.92), (2.32, -0.35), (2.68, 0.10), (2.38, 0.62), (2.60, 1.08),
               (1.35, 1.26), (-0.2, 1.32), (-1.7, 1.28), (-2.65, 1.22)]
    p.append(prism_xy(outline, 0.0, 0.15, "MAT_ShipHull", bevel=0.022, name="PlanxaCasc"))
    p.append(box((5.05, 0.36, 0.024), (0.0, -0.84, 0.162), mat_name="MAT_ShipRed", bevel=0.006, name="FranjaVermella"))
    p.append(box((4.85, 0.055, 0.018), (0.0, 0.86, 0.160), mat_name="MAT_CoastConcreteDark", bevel=0.004))
    # Cantonada doblegada cap amunt amb nervis.
    flap = prism_xy([(2.2, -0.95), (2.9, -0.6), (2.65, 0.15), (2.9, 0.75), (2.2, 0.95), (2.45, 0.0)],
                    0.0, 0.12, "MAT_ShipRed", bevel=0.015, name="AletaDoblegada")
    flap.rotation_euler = (radians(8.0), radians(-24.0), 0.0)
    flap.location = (0.38, 0.0, 0.28)
    p.append(flap)
    for sx in (-2.0, 0.0, 1.9):
        p.append(cylinder(0.04, 0.20, (sx, 0.0, 0.15), mat_name="MAT_Rust", segments=8))
    for k in range(5):
        p.append(box((0.05, 1.9, 0.018), (-1.9 + float(k) * 0.9, 0.2, 0.159), rot=(0.0, 0.0, 0.0),
                     mat_name="MAT_CoastConcreteDark", bevel=0.004))
    p.append(box((1.2, 0.32, 0.02), (-1.1, 0.25, 0.168), rot=(0.0, 0.0, 0.08),
                 mat_name="MAT_Rust", bevel=0.006, name="Rovell"))
    return finish_asset(p, "PB_HullPlate")


# ===========================================================================
#  26. Boia de navegació encallada
# ===========================================================================
def pb_buoy():
    p = []
    p.append(lathe([(0.0, 0.0), (0.50, 0.0), (0.62, 0.18), (0.65, 0.45), (0.56, 0.72),
                    (0.34, 0.90), (0.26, 1.05), (0.26, 1.30)], mat_name="MAT_ShipRed",
                   segments=20, loc=(0, 0, 0), name="Flotador"))
    p.append(cylinder(0.30, 0.20, (0.0, 0.0, 0.86), mat_name="MAT_ShipWhite", segments=18, bevel=0.02))
    for i in range(4):
        a = tau * float(i) / 4.0
        x, y = cos(a) * 0.38, sin(a) * 0.38
        p.append(cylinder_between((x, y, 1.25), (x * 1.15, y * 1.15, 1.95), 0.03, "MAT_Rust", 8, name="BarraBoia"))
    p.append(ring_plane((0.0, 0.0, 1.95), (0.0, 0.0, 1.0), 0.44, 0.035, "MAT_Rust", "AnellaBoia"))
    p.append(cylinder(0.20, 0.32, (0.0, 0.0, 2.06), mat_name="MAT_Iron", segments=14, bevel=0.02))
    p.append(box((0.20, 0.20, 0.18), (0.0, 0.0, 2.28), mat_name="MAT_RedLight", bevel=0.035, name="LlumBoia"))
    # Cadena d'ancoratge.
    for i in range(4):
        p.append(torus(0.10, 0.028, (0.35 - float(i) * 0.22, 0.55 + float(i) * 0.12, 0.03 + 0.02 * (i % 2)),
                       mat_name="MAT_Rust", major_seg=12, minor_seg=5))
    return finish_asset(p, "PB_WreckBuoy")


# ===========================================================================
#  27-30. Vegetació de costa feta a Blender
# ===========================================================================
def _pine(name, height, seed, lean_x, lean_y, pad_counts):
    rng = random.Random(seed)
    p = []
    # Tronc corbat amb anells de 8 cares.
    segs = 9
    rings = []
    def trunk_xy(t):
        return Vector((lean_x * (t ** 1.5) + 0.15 * sin(t * 3.1 + seed), lean_y * (t ** 1.4), t * height))
    for s in range(segs + 1):
        t = float(s) / segs
        c = trunk_xy(t)
        r = (0.30 * (1.0 - t) ** 0.8 + 0.055) * (1.0 if t < 0.92 else 0.55)
        ring = []
        for i in range(8):
            a = tau * float(i) / 8.0
            rr = r * (1.0 + 0.12 * sin(float(i) * 3.0 + t * 7.0))
            ring.append((c.x + rr * cos(a), c.y + rr * sin(a), max(0.0, c.z)))
        rings.append(ring)
    p.append(loft_rings(rings, "MAT_PineBark", name + "_Tronc", 45.0))
    # Branques i coixinets de fulles.
    pads = []
    for pi, (t_frac, dx, dy, dz, radius) in enumerate(pad_counts):
        base = trunk_xy(t_frac)
        center = base + Vector((dx, dy, dz))
        # Branca principal i dues secundàries.
        mid = base.lerp(center, 0.62) + Vector((0.0, 0.0, 0.35))
        p.append(cylinder_between(tuple(base), tuple(mid), 0.09, "MAT_PineBark", 8, name="Branca"))
        p.append(cylinder_between(tuple(mid), tuple(center + Vector((0, 0, -0.15))), 0.065, "MAT_PineBark", 8, name="Branca"))
        for k in range(3):
            a = tau * float(k) / 3.0 + pi * 1.3
            sub = center + Vector((cos(a) * radius * 0.62, sin(a) * radius * 0.62, -0.1))
            p.append(cylinder_between(tuple(center + Vector((0, 0, -0.15))), tuple(sub), 0.045, "MAT_PineBark", 6, name="Ramificacio"))
        pads.append((center, radius))
    # Fulles: molts petits coixinets allargassats i cons de fulles.
    for (center, radius) in pads:
        ncl = 11
        for k in range(ncl):
            a = tau * float(k) / ncl + rng.uniform(-0.3, 0.3)
            rr = rng.uniform(0.15, 0.78) * radius
            off = Vector((cos(a) * rr, sin(a) * rr * 0.85, rng.uniform(-0.18, 0.20)))
            sc = rng.uniform(0.45, 0.74) * (0.75 + radius * 0.18)
            p.append(sphere(0.55, tuple(center + off), "MAT_PineNeedles",
                            scale=(sc * rng.uniform(0.9, 1.25), sc * rng.uniform(0.85, 1.15), sc * rng.uniform(0.38, 0.55)),
                            segments=7, rings=4, name="Fulles"))
        for k in range(5):
            a = tau * float(k) / 5.0 + rng.uniform(-0.25, 0.25)
            tip = center + Vector((cos(a) * (radius * 0.95), sin(a) * (radius * 0.8), rng.uniform(-0.30, 0.02)))
            root = center + Vector((cos(a) * radius * 0.35, sin(a) * radius * 0.30, 0.05))
            p.append(cylinder_between(tuple(root), tuple(tip), 0.075, "MAT_PineNeedles", 6, name="Ramell"))
    return finish_asset(p, name)


def pb_pine_a():
    pads = [(0.55, 0.1, 0.0, 0.25, 1.45), (0.66, -1.15, 0.45, 0.3, 1.3),
            (0.70, 1.20, -0.35, 0.25, 1.4), (0.83, 0.25, 1.05, 0.35, 1.3),
            (0.88, -0.55, -0.85, 0.30, 1.15), (1.0, 0.1, 0.15, 0.45, 1.55)]
    return _pine("PB_PineA", 8.6, 11, 0.65, 0.45, pads)


def pb_pine_b():
    pads = [(0.48, 1.05, 0.35, 0.15, 1.2), (0.58, -0.8, -0.5, 0.2, 1.15),
            (0.72, 0.45, -0.95, 0.25, 1.25), (0.82, -0.45, 0.95, 0.25, 1.05),
            (0.94, 0.35, 0.0, 0.35, 1.3)]
    return _pine("PB_PineB", 6.2, 23, -0.85, 0.55, pads)


def pb_shrub():
    rng = random.Random(71)
    p = []
    for k in range(6):
        a = tau * float(k) / 6.0 + rng.uniform(-0.3, 0.3)
        p.append(cylinder_between((0.0, 0.0, 0.0), (cos(a) * 0.42, sin(a) * 0.42, 0.72 + 0.12 * float(k % 2)),
                                  0.032, "MAT_PineBark", 6, name="Tija"))
    for k in range(10):
        a = tau * float(k) / 10.0 + 0.3
        rr = rng.uniform(0.15, 0.62)
        zz = rng.uniform(0.40, 0.95)
        sc = rng.uniform(0.36, 0.55)
        p.append(sphere(0.55, (cos(a) * rr, sin(a) * rr, zz), "MAT_PineNeedles",
                        scale=(sc * 1.15, sc, sc * 0.72), segments=7, rings=4, name="FullaArbust"))
    return finish_asset(p, "PB_Shrub")


def pb_dune_grass():
    rng = random.Random(89)
    p = []
    for k in range(32):
        a = tau * float(k) / 32.0 + rng.uniform(-0.12, 0.12)
        r0 = rng.uniform(0.0, 0.26)
        h = rng.uniform(0.55, 1.05)
        lean = rng.uniform(0.18, 0.5)
        base = (cos(a) * r0, sin(a) * r0, 0.02)
        mid = (cos(a) * (r0 + lean * 0.35), sin(a) * (r0 + lean * 0.35), h * 0.55)
        tip = (cos(a) * (r0 + lean), sin(a) * (r0 + lean), h)
        p.append(bar3(base, mid, 0.024, 0.012, "MAT_DuneGrass", 0.004, "FullaHerba"))
        p.append(bar3(mid, tip, 0.016, 0.008, "MAT_DuneGrass", 0.002, "PuntaHerba"))
    for k in range(4):
        a = tau * float(k) / 4.0 + 0.5
        p.append(cylinder(0.014, 0.85, (cos(a) * 0.12, sin(a) * 0.12, 0.45), mat_name="MAT_DuneGrass", segments=5))
        p.append(box((0.07, 0.07, 0.24), (cos(a) * 0.14, sin(a) * 0.14, 0.90), rot=(0.0, 0.0, a),
                     mat_name="MAT_DuneGrass", bevel=0.01))
    return finish_asset(p, "PB_DuneGrass")


# ===========================================================================
#  31-32. Dunes de sorra
# ===========================================================================
def _dune(name, sx, sy, sz, seed):
    rng = random.Random(seed)
    n = 22
    rings = []
    levels = [(0.0, 1.0), (0.16, 0.93), (0.34, 0.80), (0.54, 0.62), (0.74, 0.40), (0.90, 0.20), (1.0, 0.04)]
    for li, (zf, rf) in enumerate(levels):
        ring = []
        for i in range(n):
            a = tau * float(i) / n
            wob = 1.0 + 0.10 * sin(a * 3.0 + float(seed)) * (1.0 - zf) + 0.05 * sin(a * 5.0 + float(li))
            ring.append((cos(a) * sx * rf * wob, sin(a) * sy * rf * (1.0 + 0.08 * sin(a * 2.0 + 1.0)), sz * zf))
        rings.append(ring)
    p = [loft_rings(rings, "MAT_CoastSand", name, 55.0)]
    return finish_asset(p, name)


def pb_dune_a():
    return _dune("PB_DuneA", 3.6, 2.4, 0.78, 31)


def pb_dune_b():
    return _dune("PB_DuneB", 2.3, 1.8, 0.55, 47)


# ===========================================================================
#  33. Runa de formigó i ferralla
# ===========================================================================
def pb_rubble():
    p = B.rubble_parts(seed=19, count=12, mats=("MAT_CoastConcrete", "MAT_CoastConcreteDark"),
                       rebar_mat="MAT_Rust", size_scale=1.0)
    return finish_asset(p, "PB_RubblePile")


# ===========================================================================
#  34. Algues i brosa de la línia de marea
# ===========================================================================
def pb_kelp():
    rng = random.Random(53)
    p = []
    # Mata d'algues arrossegada: làmines amples i xafades, no pues radiants.
    for k in range(7):
        a = tau * float(k) / 7.0 + rng.uniform(-0.3, 0.3)
        dist = rng.uniform(0.10, 0.58)
        cx, cy = cos(a) * dist * 1.25, sin(a) * dist * 0.72
        sx = rng.uniform(0.28, 0.48)
        sy = rng.uniform(0.14, 0.24)
        obj = sphere(0.5, (0.0, 0.0, 0.0), "MAT_Seaweed",
                     scale=(sx, sy, rng.uniform(0.035, 0.06)), segments=9, rings=4, name="LaminadaAlga")
        obj.rotation_euler = (0.0, 0.0, a + rng.uniform(-0.4, 0.4))
        obj.location = (cx, cy, 0.025 + 0.012 * (k % 2))
        p.append(obj)
    return finish_asset(p, "PB_KelpDebris")


# ===========================================================================
#  Registre i execució
# ===========================================================================
BUILDERS = [
    ("PB_CSCLEuropa", pb_ship),
    ("PB_ContainerBlue", make_container("MAT_ContainerBlue", "PB_ContainerBlue")),
    ("PB_ContainerOrange", make_container("MAT_ContainerOrange", "PB_ContainerOrange")),
    ("PB_ContainerGreen", make_container("MAT_ContainerGreen", "PB_ContainerGreen")),
    ("PB_ContainerWhite", make_container("MAT_ContainerWhite", "PB_ContainerWhite")),
    ("PB_Lighthouse", pb_lighthouse),
    ("PB_CoastStation", pb_coast_station),
    ("PB_JettySlab", pb_jetty_slab),
    ("PB_JettyBroken", pb_jetty_broken),
    ("PB_BreakwaterBlock", pb_breakwater),
    ("PB_SeaWallSegment", pb_seawall),
    ("PB_GuardRail", pb_guardrail),
    ("PB_FitaMarker", pb_fita),
    ("PB_Lifeboat", pb_lifeboat),
    ("PB_CargoCrate", pb_crate),
    ("PB_CargoCrateOpen", pb_crate_open),
    ("PB_OilBarrelBlue", make_barrel("MAT_ContainerBlue", "MAT_Rust", "PB_OilBarrelBlue")),
    ("PB_OilBarrelRust", make_barrel("MAT_Rust", "MAT_Iron", "PB_OilBarrelRust")),
    ("PB_Pallet", pb_pallet),
    ("PB_RopeCoil", pb_rope_coil),
    ("PB_Campfire", pb_campfire),
    ("PB_ScavTent", pb_scav_tent),
    ("PB_DriftLogA", pb_drift_log_a),
    ("PB_DriftLogB", pb_drift_log_b),
    ("PB_HullPlate", pb_hull_plate),
    ("PB_WreckBuoy", pb_buoy),
    ("PB_PineA", pb_pine_a),
    ("PB_PineB", pb_pine_b),
    ("PB_Shrub", pb_shrub),
    ("PB_DuneGrass", pb_dune_grass),
    ("PB_DuneA", pb_dune_a),
    ("PB_DuneB", pb_dune_b),
    ("PB_RubblePile", pb_rubble),
    ("PB_KelpDebris", pb_kelp),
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
