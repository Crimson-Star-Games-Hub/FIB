"""Llibreria comuna de geometria per als kits Brutalista/Racionalista del
clavegueram i del búnker.

Reutilitza `mansion_builder_lib` (bisells dirigits, torns, barres, toros,
màscares de vèrtex i exportació GLB) i hi afegeix materials i peces
compartides entre tots dos kits (canonades, vàlvules, barrils, escales,
graelles, runa...). Els scripts de cada kit només defineixen els assets.
"""
import sys
import importlib
import random
from math import radians, sin, cos, pi, tau

MANSION_SRC = r"F:\FIB\fib\assets\models\mansion_hero_source"
if MANSION_SRC not in sys.path:
    sys.path.insert(0, MANSION_SRC)
import mansion_builder_lib as L
importlib.reload(L)
from mathutils import Vector
from mansion_builder_lib import (
    box, bar3, lathe, cylinder, torus, sphere, prism_xz, prism_xy,
    frustum, chamfered_frustum, join, finish_asset,
)

# Materials del kit: nom -> (color base lineal, rugositat, metall).
# Els colors són aproximacions de previsualització; Godot els substitueix
# pels materials PBR de `BrutalistMaterialLibrary` / `HeroMaterialLibrary`.
L.MATERIALS.update({
    # Compartits amb l'hospital (el shader hero ja els coneix)
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_HospitalWhite": ((0.60, 0.60, 0.54, 1.0), 0.58, 0.0),
    "MAT_Steel": ((0.18, 0.20, 0.23, 1.0), 0.34, 1.0),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.90, 0.0),
    "MAT_GlassDirty": ((0.11, 0.155, 0.14, 1.0), 0.12, 0.25),
    "MAT_RedLight": ((0.35, 0.03, 0.02, 1.0), 0.35, 0.0),
    "MAT_ColdLight": ((0.65, 0.75, 0.72, 1.0), 0.30, 0.0),
    "MAT_ScreenGreen": ((0.04, 0.16, 0.12, 1.0), 0.20, 0.0),
    # Clavegueram i búnker
    "MAT_WetConcrete": ((0.10, 0.115, 0.10, 1.0), 0.55, 0.0),
    "MAT_SewerGreen": ((0.05, 0.16, 0.12, 1.0), 0.55, 0.0),
    "MAT_Slime": ((0.05, 0.13, 0.05, 1.0), 0.72, 0.0),
    "MAT_HazardYellow": ((0.62, 0.42, 0.06, 1.0), 0.55, 0.0),
    "MAT_BlackPaint": ((0.012, 0.012, 0.012, 1.0), 0.62, 0.0),
    "MAT_MilitaryGreen": ((0.045, 0.085, 0.045, 1.0), 0.48, 0.35),
    "MAT_Gunmetal": ((0.025, 0.03, 0.035, 1.0), 0.42, 0.85),
    "MAT_Rubber": ((0.01, 0.01, 0.01, 1.0), 0.90, 0.0),
    "MAT_Canvas": ((0.18, 0.16, 0.09, 1.0), 0.92, 0.0),
    "MAT_AmberLight": ((0.95, 0.58, 0.20, 1.0), 0.30, 0.0),
    "MAT_GreenLight": ((0.20, 0.90, 0.42, 1.0), 0.25, 0.0),
    "MAT_ScreenAmber": ((0.45, 0.26, 0.06, 1.0), 0.20, 0.0),
    "MAT_TerminalScreen": ((0.40, 0.24, 0.06, 1.0), 0.20, 0.0),
    "MAT_TerminalLamp": ((0.45, 0.04, 0.03, 1.0), 0.30, 0.0),
    "MAT_InhibitorBand": ((0.50, 0.05, 0.02, 1.0), 0.30, 0.0),
    "MAT_InhibitorPanel": ((0.42, 0.04, 0.02, 1.0), 0.30, 0.0),
    "MAT_InhibitorCore": ((0.55, 0.28, 0.06, 1.0), 0.22, 0.0),
})


# ---------------------------------------------------------------------------
#  Utilitats de forma
# ---------------------------------------------------------------------------

def wheel(loc, radius, width=0.06, tire="MAT_Gunmetal", hub="MAT_Steel"):
    x, y, z = loc
    return [
        cylinder(radius, width, (x, y, z), (0, pi * 0.5, 0), tire, segments=18, bevel=0.008),
        cylinder(radius * 0.42, width + 0.025, (x, y, z), (0, pi * 0.5, 0), hub, segments=12),
    ]


def caster(loc, radius=0.05, width=0.04, tire="MAT_Gunmetal", hub="MAT_Steel"):
    x, y, z = loc
    p = wheel((x, y, z), radius, width, tire, hub)
    p.append(box((0.035, width + 0.03, radius * 1.6), (x, y, z + radius * 1.5),
                 mat_name="MAT_Steel", bevel=0.006))
    return p


def _orient(obj, quat, loc):
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = quat
    obj.location = loc


def cyl_between(p0, p1, radius, mat_name="MAT_Iron", segments=16, bevel=0.0, name="Cyl"):
    """Cilindre entre dos punts (eix local Z alineat amb p1 - p0)."""
    p0 = Vector(p0)
    p1 = Vector(p1)
    d = p1 - p0
    if d.length <= 1e-6:
        raise ValueError("cyl_between amb longitud nul·la")
    obj = cylinder(radius, d.length, (0, 0, 0), (0, 0, 0), mat_name,
                   segments=segments, bevel=bevel, name=name)
    _orient(obj, d.to_track_quat("Z", "Y"), (p0 + p1) * 0.5)
    return obj


def ring_in_plane(center, normal, major, minor, mat_name="MAT_Steel",
                  major_seg=24, minor_seg=8, name="Ring"):
    obj = torus(major, minor, (0, 0, 0), (0, 0, 0), mat_name,
                major_seg=major_seg, minor_seg=minor_seg, name=name)
    n = Vector(normal)
    if n.length <= 1e-6:
        n = Vector((0, 0, 1))
    _orient(obj, n.normalized().to_track_quat("Z", "Y"), Vector(center))
    return obj


def shaft_ring(center, normal, major, minor, mat_name="MAT_Steel",
               major_seg=24, minor_seg=8, name="Ring"):
    obj = torus(major, minor, (0, 0, 0), (0, 0, 0), mat_name,
                major_seg=major_seg, minor_seg=minor_seg, name=name)
    n = Vector(normal)
    if n.length <= 1e-6:
        n = Vector((0, 0, 1))
    _orient(obj, n.normalized().to_track_quat("Z", "Y"), center)
    return obj


def bolt_circle(center, normal, ring_r, count, radius=0.018, height=0.03,
                mat_name="MAT_Steel", start=0.0):
    n = Vector(normal)
    if n.length <= 1e-6:
        n = Vector((0, 0, 1))
    n = n.normalized()
    u = n.orthogonal().normalized()
    v = n.cross(u).normalized()
    c = Vector(center)
    out = []
    for i in range(count):
        a = tau * float(i) / float(count) + start
        p = c + u * (cos(a) * ring_r) + v * (sin(a) * ring_r)
        out.append(cyl_between(p - n * height * 0.5, p + n * height * 0.5,
                               radius, mat_name, segments=8, name="Bolt"))
    return out


def flange(center, axis, radius, width=0.06, mat_name="MAT_Steel",
           bolts=6, bolt_r=0.018, bolt_mat=None):
    ax = Vector(axis).normalized()
    c = Vector(center)
    p = [cyl_between(c - ax * width * 0.5, c + ax * width * 0.5, radius,
                     mat_name, segments=20, bevel=0.008, name="Flange")]
    if bolts > 0:
        p += bolt_circle(c + ax * (width * 0.5 + 0.012), ax, radius * 0.78,
                         bolts, radius=bolt_r, height=0.028,
                         mat_name=bolt_mat or mat_name)
    return p


def handwheel(center, normal, radius=0.24, mat_name="MAT_HazardYellow",
              spoke_mat=None, spokes=5, tube=0.028, name="Volant"):
    n = Vector(normal)
    if n.length <= 1e-6:
        n = Vector((0, 0, 1))
    n = n.normalized()
    u = n.orthogonal().normalized()
    v = n.cross(u).normalized()
    c = Vector(center)
    spoke_mat = spoke_mat or mat_name
    p = [ring_in_plane(c, n, radius, tube, mat_name, major_seg=24, minor_seg=8, name=name)]
    p.append(cyl_between(c - n * 0.08, c + n * 0.10, radius * 0.26,
                         "MAT_Steel", segments=12, name="VolantHub"))
    for i in range(spokes):
        a = tau * float(i) / float(spokes)
        rim = c + u * (cos(a) * radius) + v * (sin(a) * radius)
        p.append(cyl_between(c, rim, tube * 0.72, spoke_mat, segments=8, name="Radi"))
    return p


def pipe_x(x0, x1, y, z, r, mat_name="MAT_Rust", flanges=(), flange_mat="MAT_Iron",
           segments=16):
    p = [cyl_between((x0, y, z), (x1, y, z), r, mat_name, segments=segments, name="Tubo")]
    for fx in flanges:
        p.extend(flange((fx, y, z), (1, 0, 0), r * 1.42, 0.07, flange_mat, bolts=6))
    return p


def pipe_z(x, y, z0, z1, r, mat_name="MAT_Rust", flanges=(), flange_mat="MAT_Iron",
           segments=16):
    p = [cyl_between((x, y, z0), (x, y, z1), r, mat_name, segments=segments, name="Tubo")]
    for fz in flanges:
        p.extend(flange((x, y, fz), (0, 0, 1), r * 1.42, 0.07, flange_mat, bolts=6))
    return p


def hazard_stripes(center, width, height, depth, count=5, mat_a="MAT_HazardYellow",
                   mat_b="MAT_BlackPaint", rot=(0, 0, 0), name="Franja"):
    """Fila de franges alternes per a senyalització industrial (pla XZ)."""
    p = []
    step = width / float(count)
    w = step * 0.62
    cx, cy, cz = center
    for i in range(count):
        if i % 2 != 0:
            continue
        x = cx - width * 0.5 + step * (float(i) + 0.5)
        p.append(box((w, depth, height), (0, 0, 0), rot, mat_a, bevel=0.003, name=name))
        p[-1].location = (x, cy, cz)
        p[-1].rotation_euler = rot
    # base fosca perquè es llegeixi com a placa pintada
    p.append(box((width, depth * 0.55, height), (cx, cy + depth * 0.25, cz),
                 rot, mat_b, bevel=0.002, name=name + "Fons"))
    return p


def ladder_parts(height=4.45, rail_mat="MAT_Steel", rung_mat="MAT_Rust",
                 width=0.46, name="Escala"):
    p = []
    for sx in (-width * 0.5, width * 0.5):
        p.append(box((0.06, 0.09, height), (sx, 0.0, height * 0.5),
                     mat_name=rail_mat, bevel=0.012))
        # suports petits
        for z in (0.55, height * 0.5, height - 0.55):
            p.append(box((0.09, 0.12, 0.07), (sx, 0.04, z), mat_name=rung_mat, bevel=0.008))
    z = 0.28
    while z < height - 0.12:
        p.append(cyl_between((-width * 0.5, 0.02, z), (width * 0.5, 0.02, z),
                             0.024, rung_mat, segments=12, name=name + "Esglao"))
        z += 0.30
    # barra superior corbada cap al sostre
    for sx in (-width * 0.5, width * 0.5):
        p.append(bar3((sx, 0.0, height - 0.08), (sx, 0.32, height - 0.08),
                      0.05, 0.05, rail_mat, 0.008, name + "Ancoratge"))
        p.append(bar3((sx, 0.32, height - 0.08), (sx, 0.32, height - 0.30),
                      0.05, 0.05, rail_mat, 0.008, name + "Ancoratge"))
    return p


def cable_tray_parts(length=2.2, wall_mount=True, steel="MAT_Steel",
                     cables=("MAT_Rubber", "MAT_Rubber", "MAT_Rust")):
    """Safata de cables de paret: origen al pla de paret (Y=0), s'obre cap a -Y."""
    p = []
    hw = length * 0.5
    p.append(box((length, 0.34, 0.03), (0, -0.19, -0.02), mat_name=steel, bevel=0.008))
    p.append(box((length, 0.035, 0.09), (0, -0.36, 0.01), mat_name=steel, bevel=0.008))
    p.append(box((length, 0.035, 0.06), (0, -0.02, -0.005), mat_name=steel, bevel=0.008))
    # categories de subjecció a la paret
    for x in (-hw * 0.72, 0.0, hw * 0.72):
        p.append(box((0.07, 0.30, 0.055), (x, -0.15, -0.10), mat_name="MAT_Iron", bevel=0.008))
        p.append(bar3((x, -0.01, -0.20), (x, -0.20, -0.06), 0.045, 0.045,
                      "MAT_Iron", 0.006, "Mensula"))
    # cables
    for i, cmat in enumerate(cables):
        y = -0.10 - i * 0.07
        z = 0.055 + (i % 2) * 0.025
        p.append(cyl_between((-hw + 0.06, y, z), (hw - 0.06, y, z),
                             0.042 - i * 0.005, cmat, segments=12, name="Cable"))
    for x in (-hw * 0.35, hw * 0.35):
        p.append(box((0.055, 0.30, 0.03), (x, -0.19, 0.09), mat_name="MAT_BlackPaint", bevel=0.005))
    return p


def wall_pipe_parts(length=2.4, pipe_a="MAT_Rust", pipe_b="MAT_Steel",
                    bracket="MAT_Iron", wheel_mat="MAT_HazardYellow"):
    """Feix de canonades de paret: origen al pla de paret (Y=0), surt cap a -Y."""
    p = []
    hw = length * 0.5
    for i, (z, r, m) in enumerate([(0.12, 0.10, pipe_a), (-0.16, 0.075, pipe_b),
                                    (-0.36, 0.055, pipe_b)]):
        p.append(cyl_between((-hw + 0.02, -0.18, z), (hw - 0.02, -0.18, z),
                             r, m, segments=16, name="Canonada"))
        for fx in (-hw * 0.55, hw * 0.55):
            p.extend(flange((fx, -0.18, z), (1, 0, 0), r * 1.45, 0.065,
                            "MAT_Iron", bolts=6, bolt_r=0.014))
    # abraçadores a paret
    for x in (-hw * 0.78, 0.0, hw * 0.78):
        p.append(box((0.07, 0.07, 0.86), (x, -0.05, -0.12), mat_name=bracket, bevel=0.01))
        p.append(box((0.11, 0.26, 0.06), (x, -0.18, 0.12), mat_name=bracket, bevel=0.008))
        p.append(box((0.11, 0.20, 0.05), (x, -0.16, -0.36), mat_name=bracket, bevel=0.008))
    # vàlvula manual al tub inferior
    p.append(cyl_between((hw * 0.35, -0.18, -0.36), (hw * 0.35, -0.42, -0.36),
                         0.085, "MAT_Iron", segments=16, name="ValvulaCos"))
    p.append(cyl_between((hw * 0.35, -0.42, -0.36), (hw * 0.35, -0.52, -0.36),
                         0.035, "MAT_Steel", segments=12, name="EixValvula"))
    p.extend(handwheel((hw * 0.35, -0.56, -0.36), (0, 1, 0), 0.20, wheel_mat, spokes=5))
    return p


def barrel_parts(body_mat="MAT_Rust", band_mat="MAT_HazardYellow",
                 cap_mat="MAT_Iron", hazard=True):
    p = []
    # cos amb cossos i anells de reforç
    p.append(lathe([(0.0, 0.0), (0.27, 0.0), (0.29, 0.03), (0.29, 0.85),
                    (0.27, 0.88), (0.0, 0.88)], mat_name=body_mat, segments=24,
                   loc=(0, 0, 0)))
    for z in (0.05, 0.29, 0.59, 0.83):
        p.append(torus(0.292, 0.022, (0, 0, z), mat_name=band_mat if (hazard and z == 0.44) else body_mat,
                       major_seg=24, minor_seg=8, name="AnellBarril"))
    if hazard:
        p.append(lathe([(0.0, 0.36), (0.294, 0.36), (0.294, 0.52), (0.0, 0.52)],
                       mat_name=band_mat, segments=24, loc=(0, 0, 0)))
        # franges negres pintades sobre la banda groga
        for i in range(4):
            a = tau * i / 4.0 + 0.3
            x = cos(a) * 0.297
            y = sin(a) * 0.297
            b = box((0.10, 0.025, 0.15), (x, y, 0.44), rot=(0, 0, a + pi * 0.5),
                    mat_name="MAT_BlackPaint", bevel=0.002)
            p.append(b)
    # tapa, brida i taps
    p.append(cylinder(0.285, 0.035, (0, 0, 0.872), mat_name=cap_mat, segments=24, bevel=0.008))
    p.append(cylinder(0.055, 0.055, (0.13, 0.08, 0.905), mat_name="MAT_Chrome", segments=14))
    p.append(cylinder(0.035, 0.04, (-0.15, -0.05, 0.90), mat_name=cap_mat, segments=12))
    p.append(box((0.09, 0.04, 0.03), (-0.17, -0.20, 0.60), mat_name=cap_mat, bevel=0.006))
    return p


def rubble_parts(seed=7, count=13, mats=("MAT_ConcreteRaw", "MAT_ConcreteDark"),
                 rebar_mat="MAT_Rust", size_scale=1.0):
    rng = random.Random(seed)
    p = []
    for i in range(count):
        a = rng.uniform(0, tau)
        r = rng.uniform(0.0, 0.68) * size_scale
        cx = cos(a) * r
        cy = sin(a) * r
        w = rng.uniform(0.22, 0.62) * size_scale
        d = rng.uniform(0.18, 0.52) * size_scale
        h = rng.uniform(0.14, 0.34) * size_scale
        cz = h * 0.42 + rng.uniform(0.0, 0.22) * size_scale * (1.0 - r / (0.75 * size_scale))
        rot = (rng.uniform(-0.38, 0.38), rng.uniform(-0.3, 0.3), rng.uniform(0, tau))
        mat = mats[i % len(mats)]
        obj = prism_xz([(-w * 0.5, -h * 0.5), (w * 0.18, -h * 0.62),
                        (w * 0.56, -h * 0.12), (w * 0.42, h * 0.55),
                        (-w * 0.30, h * 0.42)], d, y=0.0, mat_name=mat,
                       bevel=0.018, loc=(cx, cy, cz), rot=rot, name="Runa")
        p.append(obj)
    # bigues de formigó i ferros retorçats
    p.append(box((1.25 * size_scale, 0.22 * size_scale, 0.16 * size_scale),
                 (0.05, 0.0, 0.11 * size_scale), rot=(0.08, 0.42, 0.12),
                 mat_name=mats[0], bevel=0.02))
    p.append(box((0.75 * size_scale, 0.36 * size_scale, 0.20 * size_scale),
                 (-0.42 * size_scale, 0.30 * size_scale, 0.14 * size_scale),
                 rot=(-0.2, 0.1, -0.5), mat_name=mats[-1], bevel=0.02))
    for i in range(4):
        x0 = (-0.35 + i * 0.22) * size_scale
        y0 = (-0.1 + (i % 2) * 0.18) * size_scale
        z0 = 0.22 * size_scale
        x1 = x0 + 0.12 * size_scale
        y1 = y0 - 0.18 * size_scale
        z1 = (0.55 + 0.12 * (i % 3)) * size_scale
        x2 = x1 + 0.10 * size_scale
        y2 = y1 - 0.10 * size_scale
        z2 = z1 + 0.05 * size_scale
        p.append(cyl_between((x0, y0, z0), (x1, y1, z1), 0.016 * size_scale,
                             rebar_mat, segments=8, name="Ferro"))
        p.append(cyl_between((x1, y1, z1), (x2, y2, z2), 0.016 * size_scale,
                             rebar_mat, segments=8, name="Ferro"))
    return p


def sign_plate_parts(width=1.0, height=0.5, plate="MAT_BlackPaint",
                     border="MAT_HazardYellow", rivet="MAT_Steel"):
    """Placa de senyal de paret: origen al pla de paret, front cap a -Y."""
    p = []
    p.append(box((width, 0.05, height), (0, -0.03, 0), mat_name=plate, bevel=0.018))
    p.append(box((width + 0.06, 0.035, 0.055), (0, -0.065, height * 0.5 - 0.02),
                 mat_name=border, bevel=0.012))
    p.append(box((width + 0.06, 0.035, 0.055), (0, -0.065, -height * 0.5 + 0.02),
                 mat_name=border, bevel=0.012))
    for sx in (-width * 0.5 + 0.06, width * 0.5 - 0.06):
        for sz in (-height * 0.5 + 0.06, height * 0.5 - 0.06):
            p.append(cylinder(0.022, 0.03, (sx, -0.07, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=rivet, segments=10))
    p.append(box((width * 0.18, 0.02, height * 0.55), (width * 0.38, -0.062, 0),
                 mat_name=border, bevel=0.006))
    return p
