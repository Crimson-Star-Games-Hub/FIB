"""Peces de les catacumbes d'El Raso (`catacumbes_brutalist/CT_*`).

Els nínxols tenen l'origen al pla del mur: la caixa entra 0,42 m cap a dins
(+Y), pel forat que ja hi ha a `pilot_catacumbes_inside.py`.
"""
import random
from math import cos, pi, sin, sqrt, tau

import bmesh
import bpy
from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_bones import long_bone, mound, ossuary_pile, scatter, skeleton, skull, stack
from furn_church import candle, moulding
from furn_lib import P, add, ball, bar, box, cyl, group, pipe, ring, settle, turn
from pilot_car import loft

S, M, I, B = "MAT_FnLimestone", "MAT_FnMarble", "MAT_FnIron", "MAT_FnBrass"
DARK, WAX, WET, MOSS, RUST = "MAT_CryptEngraved", "MAT_ChurchWax", "MAT_CryptPlinth", "MAT_CryptMoss", "MAT_FnRust"
BRICK, MORTAR = "MAT_FnBrick", "MAT_CryptMortar"


def text(body, loc, size, mat=DARK, depth=0.0016):
    """Lletres picades: es fan de debò, planes i fosques."""
    cu = bpy.data.curves.new("Text", "FONT")
    cu.body, cu.size, cu.align_x, cu.align_y, cu.resolution_u, cu.extrude = body, size, "CENTER", "CENTER", 1, depth
    cu.space_character = 1.12
    o = bpy.data.objects.new("Text", cu)
    bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o)
    bpy.data.objects.remove(o)
    me.materials.clear()
    ref = L.box((0.01, 0.01, 0.01), (0, 0, 0), mat_name=mat, bevel=0.0, segs=1)
    me.materials.append(ref.data.materials[0])
    bpy.data.objects.remove(ref)
    for f in me.polygons:
        f.material_index = 0
    for v in me.vertices:
        x, y, z = v.co
        v.co = (x + loc[0], loc[1] - z, y + loc[2])
    o = bpy.data.objects.new("Text", me)
    bpy.context.scene.collection.objects.link(o)
    return add(o)


def cross(x, y, z, h, mat=DARK, t=0.004, w=None):
    """Creu patent en relleu sobre un pla que mira a −Y."""
    w = w or h * 0.13
    for ang, k in ((0, 0.5), (pi, 0.5), (pi / 2, 0.40), (-pi / 2, 0.40)):
        d, n = Vector((sin(ang), 0, cos(ang))), Vector((cos(ang), 0, -sin(ang)))
        c = Vector((x, y, z + h * 0.06))
        quad = [c - n * w * 0.35, c + n * w * 0.35, c + d * h * k + n * w * 0.75, c + d * h * k - n * w * 0.75]
        e = t * (1 if ang in (0, pi) else 0.85)
        add(loft([[tuple(q + Vector((0, o, 0))) for q in quad] for o in (0.003, -e)], "Creu", mat))


def rough(obj, amount, freq=6.0, seed=0):
    """Desgast: menja els cantells amb soroll."""
    for v in obj.data.vertices:
        q = obj.matrix_world @ v.co
        v.co += noise.noise_vector(q * freq + Vector((seed, 0, 0))) * amount
    return obj


def stone(k, loc, rot, mat, seed, flat=0.6):
    o = L.box((k, k * (0.6 + 0.35 * ((seed * 7) % 5) / 5), k * flat), (0, 0, 0), mat_name=mat, bevel=k * 0.09, segs=2)
    for v in o.data.vertices:
        v.co += noise.noise_vector(v.co * (2.2 / k) + Vector((seed * 3.7, 0, 0))) * k * 0.13
    o.location, o.rotation_euler = loc, rot
    L._shade(o, 42.0)
    return add(o)


# --- Nínxols ------------------------------------------------------------------
W, SILL, SPR, RISE, DEEP = 0.94, -0.35, 0.14, 0.20, 0.42


def outline(grow, n=10):
    pts = [(-W / 2 - grow, SILL - grow), (-W / 2 - grow, SPR)]
    pts += [(-(W / 2 + grow) * cos(pi * i / n), SPR + (RISE + grow) * sin(pi * i / n)) for i in range(1, n)]
    return pts + [(W / 2 + grow, SPR), (W / 2 + grow, SILL - grow)]


def frame(broken=False):
    """Brancals, ampit i arc de pedra; surten 4 cm del mur."""
    rng = random.Random(7 + broken)
    box((1.10, 0.10, 0.062), (0, -0.008, SILL - 0.031), S, 0.010)
    for s in (-1, 1):
        for k in range(2):
            if broken and s > 0 and k == 1:
                continue
            h = (SPR - SILL) / 2
            box((0.066, 0.072 + rng.uniform(-0.006, 0.006), h - 0.004), (s * (W / 2 + 0.030), -0.004, SILL + h * (k + 0.5)), S, 0.007)
    n = 7
    for k in range(n):
        if broken and k > 3:
            continue
        a0, a1 = pi * k / n + 0.008, pi * (k + 1) / n - 0.008
        quad = [(-(W / 2 + g) * cos(a), SPR + (RISE + g) * sin(a)) for a, g in ((a0, -0.003), (a1, -0.003), (a1, 0.066), (a0, 0.066))]
        o = loft([[(x, y, z) for x, z in quad] for y in (0.032, -0.040 - rng.uniform(0, 0.005))], "Dovella", S)
        L._shade(o, 25.0)
        add(o)


def recess():
    """Interior del nínxol: volteta i costats de maó arrebossat, fons i jaç."""
    # Els costats passen 2 mm per dins del forat del mur
    inner, outer = outline(-0.002), outline(0.03)
    rows = []
    for y0, y1 in ((0.012, DEEP),):
        sect = inner + outer[::-1]
        rows = [[(x, y, z) for x, z in sect] for y in (y0, (y0 + y1) / 2, y1)]
    bm = bmesh.new()
    vs = [[bm.verts.new(q) for q in r] for r in rows]
    m = len(rows[0])
    for a, b in zip(vs, vs[1:]):
        for i in range(m):
            bm.faces.new((a[i], a[(i + 1) % m], b[(i + 1) % m], b[i]))
    half = m // 2
    for r in (vs[0], vs[-1]):
        for i in range(half - 1):
            bm.faces.new((r[i], r[i + 1], r[m - 2 - i], r[m - 1 - i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    from pilot_car import new_object
    o = new_object(bm, "Volteta", MORTAR)
    L._shade(o, 40.0)
    add(o)
    back = loft([[(x, y, z) for x, z in outline(0.02)] for y in (DEEP - 0.012, DEEP)], "Fons", MORTAR)
    add(back)
    box((W + 0.02, DEEP - 0.03, 0.05), (0, DEEP / 2 + 0.018, SILL + 0.012), S, 0.008)


def loculus():
    recess()
    frame()


def loculus_broken():
    recess()
    frame(True)
    rng = random.Random(3)
    # Restes de la llosa que el tancava, trencada i caiguda cap endins
    o = loft([[(x, y, z) for x, z in ((-0.46, -0.33), (0.10, -0.33), (0.02, -0.10), (-0.14, -0.02), (-0.24, 0.10), (-0.46, 0.13))] for y in (0.030, 0.062)], "Llosa", M)
    L._shade(o, 25.0)
    add(o)
    for i in range(6):
        stone(rng.uniform(0.07, 0.14), (rng.uniform(-0.05, 0.40), rng.uniform(0.10, 0.30), SILL + 0.075), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.random() * 3), (BRICK, M, S)[i % 3], i)
    long_bone((-0.30, 0.25, SILL + 0.055), (0.12, 0.20, SILL + 0.055), 0.013, 2)
    skull((0.28, 0.24, SILL + 0.036), 0.5, 0.0, 0.1, seed=6)


def loculus_sealed():
    """Tancat amb la làpida de marbre original, rebuda amb guix."""
    frame()
    add(rough(loft([[(x, y, z) for x, z in outline(0.012, 14)] for y in (0.040, 0.012)], "Guix", MORTAR), 0.0))
    o = loft([[(x, y, z) for x, z in outline(-0.035 - e, 14)] for y, e in ((0.02, 0), (-0.008, 0), (-0.014, 0.006))], "Lapida", M)
    L._shade(o, 25.0)
    add(o)
    cross(0, -0.0135, 0.155, 0.20, t=0.0016)
    text("R · I · P", (0, -0.0135, -0.03), 0.085)
    for z, w in ((-0.12, 0.60), (-0.175, 0.44), (-0.23, 0.52)):
        rng = random.Random(int(z * -1000))
        x = -w / 2
        while x < w / 2:
            k = rng.uniform(0.02, 0.09)
            if rng.random() < 0.8:
                box((min(k, w / 2 - x + 0.01), 0.003, 0.020), (x + k / 2, -0.0138, z), DARK, 0.0)
            x += k + 0.014
    for s in (-1, 1):
        ball(0.014, (s * 0.37, -0.014, -0.30), B, (1, 0.6, 1), 10)


# --- Sarcòfags ------------------------------------------------------------------
BODY = [(0.08, 0.0), (0.08, 0.075), (0.055, 0.095), (0.035, 0.13), (0.004, 0.15), (0.0, 0.17), (0.0, 0.655), (0.018, 0.675), (0.028, 0.70), (0.045, 0.715), (0.045, 0.75)]


def strigils(x0, x1, y, z0, z1, face):
    """Solcs en essa, com als sarcòfags tardoromans."""
    n = max(3, round((x1 - x0) / 0.062))
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        rows = []
        for k in range(8):
            t = k / 7
            cx = x + 0.030 * sin((t - 0.5) * pi * 2) * face
            w = 0.010 * (0.35 + 0.65 * sin(pi * min(1, max(0, t * 0.96 + 0.02))))
            z = z0 + (z1 - z0) * t
            rows.append([(cx - w, y + face * 0.004, z), (cx, y - face * 0.011, z), (cx + w, y + face * 0.004, z)])
        o = loft(rows, "Estrigil", S)
        L._shade(o, 60.0)
        add(o)


def coffin(hollow=False):
    w, d = 2.36, 1.06
    steps = BODY + ([(-0.11, 0.752), (-0.13, 0.735), (-0.14, 0.24)] if hollow else [(-0.10, 0.752)])
    moulding(w, d, 0, steps, S)
    for face in (1, -1):
        y = -face * d / 2
        for s in (-1, 1):
            # Pilastres dels caps
            box((0.13, 0.05, 0.50), (s * (w / 2 - 0.075), y, 0.41), S, 0.008)
            box((0.155, 0.062, 0.035), (s * (w / 2 - 0.075), y, 0.645), S, 0.006)
            strigils(*sorted((s * 0.36, s * (w / 2 - 0.20))), y, 0.185, 0.635, face)
        # Medalló central amb la creu
        o = loft([[(cos(tau * i / 32) * r, y - face * e, 0.41 + sin(tau * i / 32) * r) for i in range(32)] for r, e in ((0.235, -0.01), (0.235, 0.016), (0.215, 0.028), (0.195, 0.026), (0.185, 0.008))], "Medallo", S)
        L._shade(o, 35.0)
        add(o)
        if face > 0:
            cross(0, y - 0.0075, 0.40, 0.27, DARK, 0.004, 0.04)
        else:
            with group((0, 0, 0), (0, 0, pi)):
                cross(0, -y - 0.0075, 0.40, 0.27, DARK, 0.004, 0.04)
    for s in (-1, 1):
        for k in (-1, 1):
            box((0.05, 0.36, 0.40), (s * (w / 2 + 0.004), k * 0.22, 0.41), S, 0.016)


LID = [(0.03, 0.0), (0.055, 0.012), (0.08, 0.030), (0.08, 0.062), (0.062, 0.080), (0.020, 0.088), (-0.02, 0.092), (-0.47, 0.225), (-0.49, 0.232)]


def lid():
    first = len(P)
    moulding(2.36, 1.06, 0, LID, S)
    for sx in (-1, 1):
        for sy in (-1, 1):
            o = L.sphere(0.115, (sx * 1.13, sy * 0.48, 0.078), mat_name=S, scale=(1, 1, 0.92), segments=14, rings=8)
            add(o)
    return P[first:]


def sarcophagus():
    coffin()
    with group((0, 0, 0.754)):
        lid()


def sarcophagus_open():
    coffin(True)
    skeleton(0.245)
    with group((0.16, 0.40, 0.754), (0, 0, 0.13)):
        lid()
    for i, (x, y) in enumerate(((-1.18, -0.56), (-1.02, -0.62), (1.3, -0.55))):
        stone(0.07 + 0.02 * i, (x, y, 0.03), (0.2, 0.1, i), S, i)


def cut(objs, x, tilt, keep):
    """Es queda la part de la tapa a un costat del pla inclinat, amb la cara tapada."""
    n = Vector((cos(tilt), sin(tilt), 0.0))
    for o in list(objs):
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.transform(o.matrix_world)
        geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
        res = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=(x, 0, 0), plane_no=n * keep, clear_inner=True)
        edges = [e for e in res["geom_cut"] if isinstance(e, bmesh.types.BMEdge)]
        if edges:
            bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=edges)
        if not bm.verts:
            P.remove(o)
            bpy.data.objects.remove(o)
            bm.free()
            continue
        for v in bm.verts:
            if abs((v.co - Vector((x, 0, 0))).dot(n)) < 0.002:
                v.co += n * 0.035 * noise.noise(v.co * 7)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(o.data)
        bm.free()
        o.matrix_world.identity()


def sarcophagus_worn():
    coffin(True)
    box((2.06, 0.76, 0.05), (0, 0, 0.262), DARK, 0.0)
    skull((0.70, -0.10, 0.285), 0.8, 0.0, 0.2, seed=8)
    for i in range(5):
        long_bone((0.25 + 0.05 * i, -0.25 + 0.1 * i, 0.30), (0.62 + 0.04 * i, -0.18 + 0.08 * i, 0.30), 0.013, i)
    with group((0, 0, 0.754)):
        part = lid()
        cut(part, 0.22, 0.25, -1)
    with group((0.30, -0.02, 0.710), (0.0, 0.10, -0.05)):
        part = lid()
        cut(part, 0.30, 0.25, 1)
    rng = random.Random(5)
    for i in range(9):
        k = rng.uniform(0.05, 0.13)
        stone(k, (rng.uniform(0.5, 1.45), rng.choice((-0.60, -0.57, 0.58)), k * 0.40), (rng.random() * 0.5, 0.2, rng.random() * 3), S, i)
    for i, (x, y, r) in enumerate(((-1.05, -0.56, 0.12), (-0.6, -0.585, 0.08), (0.95, 0.56, 0.13))):
        with group((x, y, 0.076)):
            mound(r, r * 0.35, 0.018, MOSS, i, 0.25, 14, 4)


# --- Altar i relíquies ------------------------------------------------------------
def altar():
    moulding(2.80, 1.30, 0, [(0.08, 0), (0.08, 0.10), (0.065, 0.12), (-0.10, 0.122)], S)
    w, d = 2.34, 0.98
    moulding(w, d, 0.12, [(0.05, 0), (0.05, 0.05), (0.02, 0.09), (0, 0.11), (0, 0.78), (0.03, 0.80), (0.06, 0.85), (0.06, 0.87), (-0.05, 0.872)], S)
    moulding(2.72, 1.28, 0.985, [(0.02, 0), (0.06, 0.02), (0.08, 0.06), (0.08, 0.13), (0.065, 0.15), (0.04, 0.156), (-0.04, 0.157)], S)
    for face in (-1, 1):
        y = face * d / 2
        for x in (-1.06, -0.62, 0.62, 1.06):
            turn([(0, 0), (0.075, 0), (0.075, 0.03), (0.055, 0.045), (0.062, 0.06), (0.050, 0.075), (0.054, 0.30), (0.046, 0.55), (0.055, 0.565), (0.050, 0.58), (0.072, 0.66), (0.080, 0.66), (0.080, 0.70), (0, 0.70)],
                 M, (x, y + face * 0.02, 0.215), segs=18)
        # Finestra de les relíquies amb la reixa
        box((0.96, 0.03, 0.52), (0, y + face * 0.004, 0.565), S, 0.01)
        box((0.80, 0.012, 0.38), (0, y + face * 0.0165, 0.565), DARK, 0.0)
        for i in range(9):
            pipe([(-0.36 + i * 0.09, y + face * 0.034, 0.375), (-0.36 + i * 0.09, y + face * 0.034, 0.755)], 0.007, B, segs=7)
        for z in (0.46, 0.565, 0.67):
            box((0.80, 0.008, 0.018), (0, y + face * 0.034, z), B, 0.002)
        for s in (-1, 1):
            with group((s * 0.84, y + face * 0.002, 0.56), (0, 0, 0 if face < 0 else pi)):
                cross(0, 0, 0, 0.24, DARK, 0.004, 0.03)
    for i, (x, h) in enumerate(((-1.22, 0.10), (-1.08, 0.07), (1.20, 0.09), (1.07, 0.05))):
        melted(x, -0.28 + 0.06 * i, 1.141, 0.026, h, i, False)


def reliquary():
    G = "MAT_FnGilt"
    moulding(0.50, 0.32, 0, [(0.03, 0), (0.03, 0.018), (0.018, 0.028), (0.008, 0.036), (-0.02, 0.037)], G)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.016, 0), (0.016, 0.01), (0.010, 0.016), (0.012, 0.09), (0.010, 0.16), (0.016, 0.168), (0.016, 0.18), (0, 0.18)], G, (sx * 0.235, sy * 0.145, 0.036), segs=12)
            ball(0.014, (sx * 0.245, sy * 0.155, 0.0095), G, segs=10)
    box((0.45, 0.004, 0.17), (0, -0.142, 0.125), "MAT_FnGlassClear", 0.0)
    box((0.45, 0.004, 0.17), (0, 0.142, 0.125), "MAT_FnGlassClear", 0.0)
    for s in (-1, 1):
        box((0.004, 0.27, 0.17), (s * 0.232, 0, 0.125), "MAT_FnGlassClear", 0.0)
    box((0.42, 0.24, 0.022), (0, 0, 0.046), "MAT_FnVelvetRed", 0.008)
    skull((-0.09, 0.02, 0.056), 0.25, 0, 0, seed=1, scale=0.74)
    long_bone((0.02, 0.05, 0.068), (0.20, 0.02, 0.068), 0.010, 1)
    long_bone((0.03, -0.05, 0.068), (0.19, 0.06, 0.082), 0.009, 2)
    moulding(0.50, 0.32, 0.214, [(-0.02, -0.002), (0.02, 0), (0.026, 0.012), (0.012, 0.022), (-0.005, 0.030), (-0.105, 0.095), (-0.115, 0.104), (-0.15, 0.106)], G)
    for s in (-1, 1):
        ball(0.012, (s * 0.12, 0, 0.326), G, segs=10)
    cross(0, 0.002, 0.338, 0.05, G, 0.006, 0.012)


# --- Cera i llums -----------------------------------------------------------------
def melted(x, y, z, r, h, seed, lit):
    """Espelma gastada: regalims pels costats i vora desigual."""
    n = 14
    rows = []
    for j in range(9):
        t = j / 8
        ring_ = []
        for i in range(n):
            a = tau * i / n
            drip = max(0, noise.noise(Vector((cos(a) * 2.3, sin(a) * 2.3, seed * 5.1 + t * 0.7))))
            k = r * (1.0 + 0.9 * (1 - t) ** 5 + 0.55 * drip * (1 - 0.3 * t))
            if j == 8:
                k *= 0.80
            top = h * t + (0.10 * r * noise.noise(Vector((cos(a), sin(a), seed * 3.0))) * 4 if t > 0.8 else 0)
            ring_.append((x + cos(a) * k, y + sin(a) * k, z + top))
        rows.append(ring_)
    rows.append([(x + cos(tau * i / n) * r * 0.45, y + sin(tau * i / n) * r * 0.45, z + h - r * 0.35) for i in range(n)])
    o = loft(rows, "Cera", WAX)
    L._shade(o, 60.0)
    add(o)
    cyl(0.0016, 0.022, (x, y, z + h - r * 0.35 + 0.010), DARK, segs=5)
    if lit:
        turn([(0, 0), (0.007, 0.008), (0.009, 0.018), (0.005, 0.034), (0, 0.050)], "MAT_ChurchFlame", (x, y, z + h - r * 0.2), segs=10, smooth=2)


def pool(a, b, x, y, seed, h=0.012):
    with group((x, y, 0.0)):
        mound(a, b, h, WAX, seed, 0.30, 30, 4)


def candle_cluster():
    pool(0.40, 0.28, 0.0, 0.0, 2, 0.016)
    spec = ((0.0, 0.05, 0.036, 0.60), (-0.12, 0.10, 0.032, 0.44), (0.14, 0.09, 0.034, 0.50), (-0.21, -0.02, 0.030, 0.30), (-0.07, -0.09, 0.034, 0.24), (0.08, -0.07, 0.030, 0.35), (0.22, -0.03, 0.032, 0.22), (-0.30, 0.08, 0.028, 0.16), (0.31, 0.09, 0.028, 0.13), (0.16, -0.17, 0.026, 0.10), (-0.17, -0.17, 0.027, 0.12))
    for i, (x, y, r, h) in enumerate(spec):
        melted(x, y, 0.004, r * 0.86, h, i, i not in (7, 9))


def candle_stubs():
    pool(0.33, 0.30, 0.0, 0.0, 7, 0.014)
    rng = random.Random(2)
    for i in range(11):
        a, q = i * 2.4, 0.05 + 0.022 * i
        melted(cos(a) * q, sin(a) * q * 0.9, 0.003, rng.uniform(0.024, 0.036), rng.uniform(0.03, 0.10) + (0.12 if i == 2 else 0), 20 + i, False)
    with group((0.27, 0.16, 0.024), (pi / 2, 0, 0.7)):
        candle(0, 0, -0.06, 0.13, 0.019, False)


def lamp():
    """Fanal d'oli de ferro penjat amb cadena; el ganxo és a z = 0."""
    turn([(0, 0), (0.045, 0), (0.045, -0.012), (0.020, -0.025), (0, -0.025)], I, segs=16)
    for k in range(17):
        ring(0.021, 0.0042, (0, 0, -0.045 - k * 0.0665), I, (pi / 2, 0, (k % 2) * pi / 2), 10, 5)
    ring(0.030, 0.005, (0, 0, -1.178), I, (pi / 2, 0, 0), 14, 6)
    # Teulada de sis aigües amb xemeneia
    turn([(0, 0.0), (0.030, 0.0), (0.034, -0.012), (0.026, -0.020), (0.026, -0.040), (0.050, -0.052), (0.125, -0.092), (0.150, -0.105), (0.150, -0.113), (0.115, -0.108), (0, -0.090)], I, (0, 0, -1.205), segs=6, angle=20)
    for k in range(6):
        a = tau * k / 6
        x, y = cos(a) * 0.106, sin(a) * 0.106
        bar((x, y, -1.312), (x * 0.84, y * 0.84, -1.505), 0.012, 0.012, I, 0.002)
        a += pi / 6
        p0, p1 = (cos(a) * 0.092, sin(a) * 0.092, -1.40), (cos(a) * 0.092, sin(a) * 0.092, -1.408)
        with group(((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, -1.41), (0, 0, a + pi / 2)):
            box((0.100, 0.006, 0.008), (0, 0, 0), I, 0.001)
            box((0.006, 0.005, 0.185), (0, 0.0, 0), I, 0.001)
    turn([(0.092, -1.315), (0.077, -1.500), (0.073, -1.500), (0.088, -1.315)], "MAT_FnGlassClear", (0, 0, 0), segs=6, angle=10)
    turn([(0, -1.495), (0.105, -1.495), (0.110, -1.505), (0.105, -1.520), (0.060, -1.532), (0.024, -1.545), (0.012, -1.560), (0, -1.566)], I, segs=6, angle=20)
    turn([(0, 0), (0.052, 0), (0.058, 0.012), (0.050, 0.034), (0.020, 0.044), (0.012, 0.060), (0, 0.060)], B, (0, 0, -1.495), segs=16)
    turn([(0, 0), (0.014, 0.010), (0.020, 0.030), (0.012, 0.062), (0, 0.088)], "MAT_ChurchLampWarm", (0, 0, -1.440), segs=12, smooth=3)


# --- Pedra, plaques, urnes i ferro ------------------------------------------------
def bench():
    n = 14
    rows = []
    for i in range(n + 1):
        x = -1.12 + 2.24 * i / n
        dip = 0.012 * (1 - (x / 1.12) ** 4) + 0.006 * noise.noise(Vector((x * 3, 0, 0)))
        rows.append([(x, y, z) for y, z in ((-0.30, 0.435), (-0.32, 0.455), (-0.318, 0.535), (-0.29, 0.558 - dip * 0.6), (0, 0.560 - dip), (0.29, 0.558 - dip * 0.6), (0.318, 0.535), (0.32, 0.455), (0.30, 0.435))])
    o = loft(rows, "Seient", S)
    L._shade(o, 35.0)
    add(o)
    for s in (-1, 1):
        prof = [(-0.27, 0), (0.27, 0), (0.27, 0.07), (0.22, 0.10), (0.17, 0.20), (0.18, 0.30), (0.25, 0.38), (0.25, 0.445), (-0.25, 0.445), (-0.25, 0.38), (-0.18, 0.30), (-0.17, 0.20), (-0.22, 0.10), (-0.27, 0.07)]
        o = loft([[(s * 0.80 + dx, y * k, z) for y, z in prof] for dx, k in ((-0.11, 0.97), (-0.10, 1), (0.10, 1), (0.11, 0.97))], "Peu", S)
        L._shade(o, 35.0)
        add(o)


def plaque():
    for i, (k, y0, y1, m) in enumerate(((0.0, 0.0, -0.045, S), (0.055, -0.030, -0.052, M))):
        a, b = 0.59 - k, 0.36 - k
        o = loft([[(sx * (a - e), y, sz * (b - e)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, e in ((y0, 0), (y1 + 0.012, 0), (y1, 0.012))], "Placa", m)
        L._shade(o, 20.0)
        add(o)
    cross(0, -0.0515, 0.18, 0.17, B, 0.012, 0.030)
    for k, (z, body, size) in enumerate(((0.035, "D · O · M", 0.075), (-0.055, "HERMANDAD DE ÁNIMAS", 0.062), (-0.135, "REQUIESCANT IN PACE", 0.050), (-0.215, "MDCCXLII", 0.058))):
        text(body, (0, -0.0515, z), size)
    for sx in (-1, 1):
        for sz in (-1, 1):
            turn([(0, 0), (0.020, 0), (0.017, 0.010), (0.008, 0.017), (0, 0.019)], B, (sx * 0.50, -0.051, sz * 0.27), (pi / 2, 0, 0), segs=14)


URN = [(0, 0), (0.115, 0), (0.115, 0.022), (0.085, 0.036), (0.052, 0.058), (0.046, 0.075), (0.058, 0.090), (0.110, 0.135), (0.168, 0.215), (0.194, 0.300), (0.190, 0.360), (0.160, 0.415), (0.115, 0.445), (0.106, 0.465), (0.132, 0.485), (0.136, 0.500)]


def gadroons(z=0.0):
    for k in range(18):
        a = tau * k / 18
        pipe([(cos(a) * r, sin(a) * r, z + h) for r, h in ((0.070, 0.098), (0.128, 0.150), (0.172, 0.218), (0.186, 0.262))], 0.012, S, 0.04, 6, 2, 0.016)


def urn():
    turn(URN + [(0, 0.500)], S, segs=36)
    gadroons()
    ring(0.193, 0.007, (0, 0, 0.305), S, a=36, b=6)
    turn([(0.130, 0.500), (0.142, 0.508), (0.138, 0.522), (0.110, 0.545), (0.055, 0.568), (0.022, 0.576), (0.018, 0.588), (0.030, 0.604), (0.026, 0.622), (0.010, 0.636), (0, 0.640)], S, segs=32)
    for s in (-1, 1):
        pipe([(s * 0.180, 0, 0.375), (s * 0.206, 0, 0.42), (s * 0.170, 0, 0.462), (s * 0.110, 0, 0.455)], 0.010, S, 0.03, 8)


def urn_broken():
    """Mitja urna dreta i la resta en tests al voltant."""
    n, rows = 30, []
    prof = URN[:11]
    for r, h in prof:
        rows.append([(cos(tau * i / n) * r - 0.05, sin(tau * i / n) * r + 0.02, h) for i in range(n)])
    top = [(0.176, 0.385), (0.160, 0.375), (0.178, 0.300), (0.150, 0.210), (0.08, 0.130), (0.0, 0.110)]
    for r, h in top:
        rows.append([(cos(tau * i / n) * max(r, 0.004) - 0.05, sin(tau * i / n) * max(r, 0.004) + 0.02, h) for i in range(n)])
    for j in range(8, 14):
        for i in range(n):
            x, y, z = rows[j][i]
            a = tau * i / n
            bite = 0.11 * max(0, sin(a * 1.5 + 0.6)) ** 2 + 0.03 * noise.noise(Vector((cos(a) * 4, sin(a) * 4, 1)))
            rows[j][i] = (x, y, z - bite * max(0, (z - 0.24) / 0.14))
    o = loft(rows, "Urna", S)
    L._shade(o, 50.0)
    add(o)
    with group((-0.05, 0.02, 0)):
        gadroons()
    mound_x = 0.20
    with group((mound_x, -0.10, 0)):
        mound(0.20, 0.16, 0.035, "MAT_CryptAsh", 3, 0.25, 20, 5)
    rng = random.Random(8)
    for i in range(12):
        a0, k = rng.uniform(0, tau), rng.uniform(0.05, 0.10)
        x, y = rng.uniform(-0.42, 0.50), rng.uniform(-0.36, 0.34)
        if (x + 0.05) ** 2 + (y - 0.02) ** 2 < 0.045:
            x += 0.32
        x = min(x, 0.46)
        rows = []
        m = 5
        for e in (0.0, 0.013):
            for j in range(3):
                pass
            rows.append([(cos(tau * q / m + a0) * k * rng.uniform(0.7, 1.1), sin(tau * q / m + a0) * k * rng.uniform(0.5, 0.9), e + 0.012 * cos(tau * q / m)) for q in range(m)])
        with group((x, y, 0.014), (rng.uniform(-0.15, 0.15), rng.uniform(-0.15, 0.15), 0)):
            o = loft(rows, "Test", S)
            add(o)
    with group((0.30, 0.20, 0.118), (0.9, 0.3, 0)):
        turn([(0, -0.02), (0.130, -0.02), (0.142, -0.01), (0.138, 0.006), (0.110, 0.029), (0.055, 0.050), (0.022, 0.058), (0.030, 0.085), (0.010, 0.115), (0, 0.118)], S, (0, 0, 0), segs=26)


def grille(bent=False):
    """Reixa forjada: muntants bombats, llates reblades, frontisses i pany."""
    w, h = 0.52, 0.355
    rng = random.Random(4)
    m = RUST if bent else I
    for z in (-h, h):
        if bent and z > 0:
            pipe([(-w, -0.030, z), (-0.1, -0.030, z), (0.22, -0.045, z - 0.015), (w, -0.085, z - 0.05)], 0.011, m, 0.1, 6)
        else:
            box((2 * w + 0.022, 0.014, 0.022), (0, -0.030, z), m, 0.003)
    for s in (-1, 1):
        if bent and s > 0:
            pipe([(w, -0.085, h - 0.05), (w + 0.01, -0.06, 0.05), (w, -0.030, -h)], 0.011, m, 0.1, 6)
        else:
            box((0.022, 0.014, 2 * h), (s * w, -0.0305, 0), m, 0.003)
    for i in range(8):
        x = -w + (i + 1) * 2 * w / 9
        if bent and i in (4, 5):
            if i == 4:
                pipe([(x, -0.030, -h), (x + 0.02, -0.036, -0.18), (x + 0.10, -0.075, -0.05)], 0.0075, m, 0.05, 7, 4, 0.006)
            else:
                pipe([(x, -0.040, h - 0.01), (x - 0.01, -0.036, 0.20), (x + 0.05, -0.06, 0.10)], 0.0075, m, 0.05, 7, 4, 0.006)
            continue
        sag = 0.035 if bent and i > 5 else 0.0
        pipe([(x, -0.030, -h), (x + sag, -0.030 - sag, 0), (x, -0.030 - (0.02 if sag else 0), h - sag * 0.5)], 0.0075, m, 0.1, 8, 3)
        for z in (-0.02, 0.0, 0.02):
            ball(0.0125 if z else 0.017, (x + sag * 0.95, -0.030 - sag * 0.95, z), m, segs=8)
    for z in (-0.20, 0.20):
        if bent and z > 0:
            pipe([(-w, -0.040, z), (-0.05, -0.040, z), (0.06, -0.055, z - 0.03)], 0.008, m, 0.05, 6)
            continue
        box((2 * w, 0.007, 0.026), (0, -0.0415, z), m, 0.002)
        for i in range(8):
            ball(0.0065, (-w + (i + 1) * 2 * w / 9, -0.046, z), m, (1, 0.6, 1), 6)
    for z in (-0.24, 0.24):
        cyl(0.013, 0.09, (-w - 0.013, -0.026, z), m, segs=12)
        box((0.02, 0.028, 0.05), (-w - 0.013, -0.014, z), m, 0.002)
    if not bent:
        box((0.085, 0.030, 0.105), (w - 0.045, -0.052, -0.02), m, 0.004)
        cyl(0.011, 0.004, (w - 0.045, -0.069, -0.005), DARK, (pi / 2, 0, 0), 12)
        box((0.006, 0.004, 0.022), (w - 0.045, -0.0689, -0.02), DARK, 0.0)
    _ = rng


def rubble():
    rng = random.Random(12)
    a, b, h = 0.86, 0.74, 0.56
    mound(a, b, h, "MAT_CryptRubble", 6, 0.24, 34, 9)
    for i in range(104):
        t = (i / 104) ** 1.2
        q = rng.uniform(0, tau)
        k = rng.choice((0.09, 0.12, 0.17, 0.24, 0.32)) * rng.uniform(0.85, 1.15) * (1 - 0.35 * t)
        r = (1 - t) ** 0.62
        loc = (cos(q) * a * r * 0.94, sin(q) * b * r * 0.94, max(k * 0.30, h * t ** 0.85 + k * 0.10))
        m = (S, S, BRICK, MORTAR)[i % 4]
        if m == BRICK:
            k = min(k, 0.24)
        stone(k, loc, (rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.random() * 3), m, i, 0.32 if m == BRICK else 0.62)
    for i, (p0, p1) in enumerate((((-0.70, 0.20, 0.30), (0.25, -0.30, 1.05)), ((0.1, 0.62, 0.05), (0.72, 0.05, 0.62)))):
        bar(p0, p1, 0.11, 0.09, "MAT_FnPine", 0.008)
    settle(-0.02)
    _ = sqrt


def chips():
    """Engrunes de pedra, guix i maó d'un metre quadrat, per a les vores del terra."""
    rng = random.Random(21)
    for i in range(34):
        q, r = rng.uniform(0, tau), rng.random() ** 0.8
        k = rng.uniform(0.018, 0.075) * (1.15 - 0.6 * r)
        stone(k, (cos(q) * r * 0.55, sin(q) * r * 0.38, k * 0.18), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.random() * 3), (S, MORTAR, BRICK, MORTAR)[i % 4], i, 0.55)


ASSETS = {
    "CT_FloorChips": chips, "CT_LoculusNiche": loculus, "CT_LoculusBroken": loculus_broken, "CT_LoculusSealed": loculus_sealed, "CT_BoneStack": stack, "CT_OssuaryPile": ossuary_pile,
    "CT_BoneScatter": scatter, "CT_Sarcophagus": sarcophagus, "CT_SarcophagusOpen": sarcophagus_open, "CT_SarcophagusWorn": sarcophagus_worn,
    "CT_AltarReliquary": altar, "CT_ReliquaryBox": reliquary, "CT_CandleCluster": candle_cluster, "CT_CandleStubs": candle_stubs, "CT_OilLamp": lamp,
    "CT_StoneBench": bench, "CT_FuneraryPlaque": plaque, "CT_Urn": urn, "CT_UrnBroken": urn_broken, "CT_IronGrille": grille,
    "CT_IronGrilleBent": lambda: grille(True), "CT_RubblePile": rubble,
}
