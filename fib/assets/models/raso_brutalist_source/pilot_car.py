"""Cotxe abandonat de la zona pilot d'El Raso (berlina dels anys setanta).

La carrosseria és una sola superfície contínua: una secció que canvia al llarg
del cotxe, amb passos de roda, juntes de portes i habitacle tallats amb
booleans. Davant del cotxe cap a +Y (Godot -Z); el maleter queda a -Y.
"""
from math import cos, pi, radians, sin, tau

import bpy
import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box, cylinder, lathe, torus

PAINT = "MAT_CarPaint"
AXLE_FRONT, AXLE_REAR = 1.28, -1.22
WHEEL_R = 0.31
TRACK = 0.70
ARCH_R = 0.385


def curve(points, x):
    """Interpolació suau (monòtona) d'una taula (x, valor)."""
    if x <= points[0][0]:
        return points[0][1]
    for (x0, v0), (x1, v1) in zip(points, points[1:]):
        if x <= x1:
            t = (x - x0) / (x1 - x0)
            t = t * t * (3.0 - 2.0 * t)
            return v0 + (v1 - v0) * t
    return points[-1][1]


HALF_W = [(-2.12, 0.70), (-2.02, 0.765), (-1.7, 0.80), (0.2, 0.825), (1.5, 0.80), (2.0, 0.765), (2.12, 0.70)]
DECK = [(-2.12, 0.80), (-2.0, 0.865), (-1.15, 0.905), (0.7, 0.905), (1.3, 0.875), (2.0, 0.80), (2.12, 0.73)]
SILL = [(-2.12, 0.38), (-1.7, 0.27), (-0.9, 0.235), (0.9, 0.235), (1.75, 0.27), (2.12, 0.36)]


# Pressupost del kit d'El Raso: 15.000 triangles per peça.
TYRE_RATIO = 0.30


def lighten_tyres(parts):
    """Els pneumàtics surten molt densos: se'n redueix la malla."""
    for obj in parts:
        if obj.data.materials and obj.data.materials[0].name == "MAT_Rubber":
            mod = obj.modifiers.new("Alleuger", "DECIMATE")
            mod.ratio = TYRE_RATIO
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = obj
            obj.select_set(True)
            bpy.ops.object.modifier_apply(modifier=mod.name)


def catmull(points, steps):
    out = []
    n = len(points)
    for i in range(n - 1):
        p0, p1 = Vector(points[max(i - 1, 0)]), Vector(points[i])
        p2, p3 = Vector(points[i + 1]), Vector(points[min(i + 2, n - 1)])
        for s in range(steps):
            t = s / steps
            out.append(0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                              + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    out.append(Vector(points[-1]))
    return out


def new_object(bm, name, material):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, material)
    return obj


def loft(rings, name, material):
    """Volum tancat a partir d'anells amb el mateix nombre de punts."""
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in ring] for ring in rings]
    n = len(rows[0])
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    return new_object(bm, name, material)


def cut(target, tools):
    """Resta `tools` a `target` i els esborra."""
    for tool in tools:
        mod = target.modifiers.new("Tall", "BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.solver = "EXACT"
        mod.object = tool
        bpy.context.view_layer.objects.active = target
        target.select_set(True)
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(tool, do_unlink=True)


def one_material(o):
    """Després d'un tall, les cares noves duen el material del tallador: hi torna el de la peça."""
    for poly in o.data.polygons:
        poly.material_index = 0
    while len(o.data.materials) > 1:
        o.data.materials.pop(index=len(o.data.materials) - 1)


def cutter(size, loc, rot=(0, 0, 0)):
    return box(size, loc, rot, mat_name=PAINT, bevel=0.0)


def prism(points, axis, lo, hi):
    """Prisma d'un polígon; `axis` 'x' o 'y' és la direcció d'extrusió."""
    def at(u, v, w):
        return (w, u, v) if axis == "x" else (u, w, v)
    return loft([[at(u, v, lo) for u, v in points], [at(u, v, hi) for u, v in points]], "Tallador", PAINT)


def body_shell(wrecked):
    rings = []
    stations = [-2.12, -2.10, -2.06, -2.0] + [-1.9 + 0.19 * i for i in range(21)] + [2.0, 2.06, 2.10, 2.12]
    for y in stations:
        w, top, sill = curve(HALF_W, y), curve(DECK, y), curve(SILL, y)
        waist = 0.5 * (sill + top) + 0.07
        half = catmull([(0.55 * w, sill), (0.93 * w, sill + 0.01), (0.985 * w, sill + 0.09),
                        (1.0 * w, waist - 0.05), (1.022 * w, waist), (0.995 * w, waist + 0.05),
                        (0.965 * w, top - 0.055), (0.90 * w, top - 0.008), (0.55 * w, top + 0.012),
                        (0.0, top + 0.02)], 2)
        ring = [(p.x, y, p.y) for p in half] + [(-p.x, y, p.y) for p in reversed(half[:-1])]
        rings.append(ring)
    shell = loft(rings, "Carrosseria", PAINT)
    tools = []
    for y in (AXLE_FRONT, AXLE_REAR):
        for side in (-1, 1):
            tools.append(cylinder(ARCH_R, 0.55, (side * 0.80, y, WHEEL_R + 0.02), (0, pi / 2, 0),
                                  mat_name=PAINT, segments=40, bevel=0.0))
    # Habitacle: buit, perquè s'hi vegin els seients.
    tools.append(cutter((1.32, 1.70, 0.62), (0, -0.22, 0.75)))
    # Juntes: portes, capó, maleter.
    for side in (-1, 1):
        x = side * 0.86
        for y in (0.66, -0.17, -0.90):
            tools.append(cutter((0.13, 0.014, 0.62), (x, y, 0.63)))
        tools.append(cutter((0.13, 1.57, 0.014), (x, -0.12, 0.325)))
        tools.append(cutter((0.014, 1.26, 0.10), (side * 0.665, 1.42, 0.90)))
        tools.append(cutter((0.014, 0.84, 0.10), (side * 0.665, -1.55, 0.91)))
    tools.append(cutter((1.34, 0.014, 0.10), (0, 0.80, 0.915)))
    tools.append(cutter((1.34, 0.014, 0.10), (0, -1.14, 0.925)))
    tools.append(cutter((1.32, 0.12, 0.17), (0, 2.13, 0.60)))  # boca de la graella
    cut(shell, tools)
    return shell


def cabin_ring(z, grow=0.0):
    t = (z - 0.86) / (1.36 - 0.86)
    front = 0.80 + (0.20 - 0.80) * t - grow
    rear = -1.22 + (-0.82 + 1.22) * t + grow
    half = 0.755 + (0.60 - 0.755) * t - grow
    ring = []
    cy, hy = 0.5 * (front + rear), 0.5 * (front - rear)
    power = 0.24
    for i in range(32):
        a = tau * (i + 0.5) / 32
        c, s = cos(a), sin(a)
        ring.append((half * abs(c) ** power * (1 if c >= 0 else -1),
                     cy + hy * abs(s) ** power * (1 if s >= 0 else -1), z))
    return ring


def cabin(wrecked):
    levels = [0.86, 0.95, 1.05, 1.15, 1.25, 1.31, 1.345]
    rings = [cabin_ring(z) for z in levels]
    for grow, z in ((0.012, 1.372), (0.05, 1.392), (0.14, 1.404), (0.32, 1.412)):
        rings.append([(x, y, z) for x, y, _ in cabin_ring(1.345, grow)])
    outer = loft(rings, "Habitacle", PAINT)
    inner_levels = [0.80, 0.95, 1.05, 1.15, 1.25, 1.345]
    inner = loft([cabin_ring(z, 0.045) for z in inner_levels], "Buit", PAINT)
    side_front = [(0.55, 0.945), (0.17, 1.30), (-0.16, 1.315), (-0.16, 0.945)]
    side_rear = [(-0.24, 0.945), (-0.24, 1.315), (-0.69, 1.30), (-0.93, 0.945)]
    shield = [(-0.66, 0.955), (-0.53, 1.31), (0.53, 1.31), (0.66, 0.955)]
    cut(outer, [inner, prism(side_front, "x", -1.0, 1.0), prism(side_rear, "x", -1.0, 1.0),
                prism(shield, "y", 0.0, 1.2), prism(shield, "y", -1.6, -0.45)])
    return outer


def glass_quad(points, name, material="MAT_CarGlass"):
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in points]
    bm.faces.new(vs)
    ret = bmesh.ops.extrude_face_region(bm, geom=list(bm.faces))
    n = (Vector(points[1]) - Vector(points[0])).cross(Vector(points[2]) - Vector(points[0])).normalized()
    for v in ret["geom"]:
        if isinstance(v, bmesh.types.BMVert):
            v.co += n * 0.005
    return new_object(bm, name, material)


def wheel(x, y, flat, bare):
    """Roda amb pneumàtic desinflat (`flat`) o només la llanta (`bare`)."""
    side = 1 if x > 0 else -1
    parts = []
    rim = [(0.0, 0.03), (0.055, 0.045), (0.075, 0.03), (0.13, 0.012), (0.165, 0.03), (0.178, 0.07),
           (0.19, 0.075), (0.192, 0.055), (0.176, 0.02), (0.176, -0.075), (0.19, -0.08), (0.0, -0.08)]
    rot = (0, side * pi / 2, 0)
    cap = [(0.0, 0.052), (0.05, 0.050), (0.075, 0.040), (0.10, 0.036), (0.115, 0.022), (0.0, 0.015)]
    drop = 0.03 if flat else 0.0
    z = WHEEL_R - drop
    if bare:
        z = 0.20
    parts.append(lathe(rim, mat_name="MAT_CarSteel", segments=20, loc=(x, y, z), rot=rot))
    if not bare:
        parts.append(lathe(cap, mat_name="MAT_CarChrome", segments=18, loc=(x, y, z), rot=rot))
    for i in range(4):
        a = tau * i / 4 + 0.4
        parts.append(cylinder(0.010, 0.02, (x + side * 0.035, y + 0.045 * cos(a), z + 0.045 * sin(a)),
                              (0, pi / 2, 0), mat_name="MAT_Iron", segments=8, bevel=0.0))
    if not bare:
        tire = lathe([(0.185, 0.075), (0.215, 0.092), (0.262, 0.094), (0.292, 0.078), (0.306, 0.05),
                      (0.300, 0.045), (0.309, 0.02), (0.303, 0.015), (0.303, -0.015), (0.309, -0.02),
                      (0.300, -0.045), (0.306, -0.05), (0.292, -0.078), (0.262, -0.094), (0.215, -0.092),
                      (0.185, -0.075)], mat_name="MAT_Rubber", segments=30, loc=(x, y, z), rot=rot)
        bpy.context.view_layer.update()
        # El pes esclafa el pneumàtic contra el terra i el fa eixamplar.
        world = tire.matrix_world
        inverse = world.inverted()
        for v in tire.data.vertices:
            p = world @ v.co
            floor = 0.0
            if flat and p.z < 0.12:
                k = (0.12 - p.z) / 0.15
                p.x += (p.x - x) * 0.55 * k
                p.y += (p.y - y) * 0.10 * k
            p.z = max(p.z, floor)
            v.co = inverse @ p
        parts.append(tire)
    return parts


def lamp(x, y, z, r, material, rim="MAT_CarChrome", rear=False):
    s = -1 if rear else 1
    rot = (radians(-90 * s), 0, 0)
    return [lathe([(r * 0.0, 0.028), (r * 0.5, 0.022), (r * 0.85, 0.008), (r * 0.93, 0.0), (0.0, -0.02)],
                  mat_name=material, segments=24, loc=(x, y, z), rot=rot),
            torus(r, 0.010, (x, y, z), (radians(90), 0, 0), mat_name=rim)]


def bumper(y, z, front):
    s = 1 if front else -1
    pts = [(-0.80, y - s * 0.26), (-0.795, y - s * 0.10), (-0.74, y - s * 0.02), (-0.5, y + s * 0.02),
           (0.0, y + s * 0.035), (0.5, y + s * 0.02), (0.74, y - s * 0.02), (0.795, y - s * 0.10), (0.80, y - s * 0.26)]
    path = catmull(pts, 4)
    rings = []
    section = [(0.0, -0.055), (0.018, -0.048), (0.03, -0.02), (0.034, 0.0), (0.03, 0.02), (0.018, 0.048), (0.0, 0.055), (-0.008, 0.0)]
    for i, p in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        n = Vector((d.y, -d.x)) * (-s)
        rings.append([(p.x + n.x * a, p.y + n.y * a, z + b) for a, b in section])
    return loft(rings, "ParaXocs", "MAT_CarChrome")


def seat(x, y, rear=False):
    w = 1.16 if rear else 0.48
    return [box((w, 0.48, 0.15), (x, y, 0.50), (radians(4), 0, 0), "MAT_CarSeat", bevel=0.05, segs=2),
            box((w, 0.13, 0.52), (x, y - 0.27, 0.76), (radians(-14), 0, 0), "MAT_CarSeat", bevel=0.05, segs=2)]


def crush(objs, amount):
    """Abonyega la xapa: soroll suau i morro enfonsat."""
    for obj in objs:
        bpy.context.view_layer.update()
        world = obj.matrix_world.copy()
        inverse = world.inverted()
        for v in obj.data.vertices:
            p = world @ v.co
            n = noise.noise_vector(p * 2.3 + Vector((3.1, 0, 0)))
            k = max(0.0, min(1.0, (p.y - 1.0) / 1.1))
            p += n * (0.018 + 0.05 * k) * amount
            hit = k * k * max(0.0, 1.0 - abs(p.x - 0.35) / 1.1) * amount
            p.y -= 0.30 * hit
            p.z += 0.10 * hit * sin(p.y * 9.0)
            v.co = inverse @ p


def build(name, wrecked=False):
    parts = [body_shell(wrecked), cabin(wrecked)]
    trim = []
    trim.append(bumper(2.13, 0.47, True))
    trim.append(bumper(-2.13, 0.49, False))
    # Graella: lames primes dins la boca, amb el fons fosc.
    trim.append(box((1.30, 0.02, 0.16), (0, 2.062, 0.60), mat_name="MAT_Charcoal", bevel=0.0))
    for i in range(6):
        trim.append(box((1.30, 0.022, 0.008), (0, 2.095, 0.535 + i * 0.026), mat_name="MAT_CarChrome", bevel=0.002, segs=1))
    for side in (-1, 1):
        if not (wrecked and side == 1):
            trim += lamp(side * 0.53, 2.115, 0.60, 0.085, "MAT_CarLens")
        trim.append(box((0.13, 0.03, 0.06), (side * 0.58, 2.115, 0.41), mat_name="MAT_CarAmber", bevel=0.008))
        trim.append(box((0.26, 0.035, 0.115), (side * 0.53, -2.115, 0.665), mat_name="MAT_CarTail", bevel=0.012))
        trim.append(box((0.29, 0.02, 0.14), (side * 0.53, -2.108, 0.665), mat_name="MAT_CarChrome", bevel=0.006))
        for y in (0.02, -0.72):
            trim.append(box((0.022, 0.13, 0.022), (side * 0.835, y, 0.765), mat_name="MAT_CarChrome", bevel=0.007))
        for y, z0 in ((AXLE_FRONT, 0), (AXLE_REAR, 0)):
            arc = []
            for i in range(17):
                a = radians(-4 + 188 * i / 16)
                arc.append(((ARCH_R + 0.004) * cos(a), (ARCH_R + 0.004) * sin(a)))
            rings = [[(side * (0.812 + dx), y + py * (1 + dr), WHEEL_R + 0.02 + pz * (1 + dr))
                      for dx, dr in ((-0.03, 0.0), (0.006, 0.0), (0.008, 0.035), (-0.03, 0.05))] for py, pz in arc]
            trim.append(loft(rings, "Arc", PAINT))
        # Llistó lateral i retrovisor.
        trim.append(box((0.012, 1.50, 0.022), (side * 0.842, -0.12, 0.60), mat_name="MAT_CarChrome", bevel=0.004, segs=1))
        if side == -1 or not wrecked:
            trim.append(bar3((side * 0.76, 0.56, 0.93), (side * 0.86, 0.58, 0.99), 0.014, 0.014, "MAT_CarChrome", 0.003))
            trim.append(box((0.13, 0.035, 0.085), (side * 0.90, 0.585, 1.02), mat_name="MAT_CarChrome", bevel=0.014, segs=2))
    trim.append(box((0.50, 0.010, 0.11), (0, -2.128, 0.60), mat_name="MAT_SignWhite", bevel=0.004))
    if not wrecked:
        trim.append(box((0.50, 0.010, 0.11), (0.0, 2.172, 0.47), mat_name="MAT_SignWhite", bevel=0.004))
    # Bressol inferior i passos de roda interiors.
    trim.append(box((1.05, 3.9, 0.20), (0, 0, 0.36), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    trim.append(box((1.0, 1.10, 0.36), (0, 1.42, 0.60), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    trim.append(box((1.0, 0.85, 0.36), (0, -1.55, 0.60), mat_name="MAT_Charcoal", bevel=0.02, segs=1))
    trim.append(cylinder(0.022, 0.35, (-0.42, -2.02, 0.28), (radians(90), 0, 0), "MAT_Rust", segments=12))
    # Interior: seients, quadre i volant.
    trim += seat(-0.33, 0.10) + seat(0.33, 0.10) + seat(0.0, -0.62, True)
    trim.append(box((1.30, 0.24, 0.17), (0, 0.60, 0.83), (radians(-12), 0, 0), "MAT_Charcoal", bevel=0.04, segs=3))
    trim.append(torus(0.185, 0.013, (-0.33, 0.42, 0.90), (radians(62), 0, 0), "MAT_Charcoal"))
    trim.append(bar3((-0.33, 0.42, 0.90), (-0.33, 0.58, 0.80), 0.03, 0.03, "MAT_Charcoal", 0.005))
    # Vidres: el cotxe sencer conserva parabrisa i lluneta; al sinistrat no en queda cap.
    if not wrecked:
        trim.append(glass_quad([(-0.66, 0.665, 0.95), (0.66, 0.665, 0.95), (0.545, 0.235, 1.315), (-0.545, 0.235, 1.315)], "Parabrisa"))
        trim.append(glass_quad([(0.66, -1.12, 0.95), (-0.66, -1.12, 0.95), (-0.545, -0.835, 1.315), (0.545, -0.835, 1.315)], "Lluneta"))
        trim.append(glass_quad([(-0.715, -0.24, 0.945), (-0.715, -0.93, 0.945), (-0.60, -0.69, 1.30), (-0.60, -0.24, 1.315)], "VidreDarrere"))
        for x in (-0.28, 0.22):
            trim.append(bar3((x, 0.76, 0.935), (x + 0.36, 0.60, 1.03), 0.008, 0.008, "MAT_Iron", 0.0))
    if wrecked:
        crush(parts + trim, 1.0)
        # Capó mig obert i torçat.
        hood = box((1.28, 1.05, 0.022), (0.03, 1.33, 1.05), (radians(17), radians(3), radians(2)), PAINT, bevel=0.008)
        trim.append(hood)
    for i, (x, y) in enumerate(((-TRACK, AXLE_FRONT), (TRACK, AXLE_FRONT), (-TRACK, AXLE_REAR), (TRACK, AXLE_REAR))):
        if wrecked and i == 1:
            continue
        trim += wheel(x, y, flat=wrecked or i in (0, 3), bare=wrecked and i == 2)
    parts += trim
    for obj in parts:
        L._shade(obj, 32.0)
    lighten_tyres(parts)
    return L.finish_asset(parts, name)
