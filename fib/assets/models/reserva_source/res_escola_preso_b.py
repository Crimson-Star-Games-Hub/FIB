"""Escola i gimnàs, i les últimes peces de presó."""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
import mansion_builder_lib as L
from furn_bones import long_bone, rib, skull, vertebra
from furn_home_small import frame
from furn_lib import (add, ball, bar, book, books, box, caster, cushion, cyl, group, knob, pipe, pull, ring, sheet, turn)
from mathutils import Vector
from pilot_car import loft
from res_oficina_lib import (INK, OLD, PAPER, crumple, page, pile, printed, prism, rrect, screw, shell, text, tube)

FAMILY = "institucional"
STEEL, CHROME, OAK, IRON, BRASS = "MAT_FnSteel", "MAT_FnChrome", "MAT_FnOak", "MAT_FnIron", "MAT_FnBrass"
GREY, SHADOW, CAST, WALNUT, BONE = "MAT_FnGrey", "MAT_FnShadow", "MAT_RvCastIron", "MAT_FnWalnut", "MAT_RvBone"


def desk_double():
    """Pupitre doble amb banc unit, tapes inclinades i tinters."""
    m = OAK
    for s in (-1, 1):
        x = s * 0.52
        prism([(-0.42, 0), (0.42, 0), (0.42, 0.045), (0.36, 0.060), (-0.36, 0.060), (-0.42, 0.045)], x - 0.022, x + 0.022, m, "x", 0.006)
        prism([(-0.30, 0.055), (-0.18, 0.055), (-0.13, 0.57), (-0.135, 0.735), (-0.385, 0.640), (-0.385, 0.54), (-0.30, 0.50)], x - 0.018, x + 0.018, m, "x", 0.005)
        prism([(0.16, 0.055), (0.38, 0.055), (0.435, 0.80), (0.395, 0.80), (0.345, 0.43), (0.11, 0.43), (0.11, 0.39), (0.17, 0.37)], x - 0.018, x + 0.018, m, "x", 0.005)
    # Caixó, prestatge i tapes (l'alumne seu a +Y i mira cap a -Y)
    box((1.00, 0.24, 0.012), (0, -0.258, 0.545), m, 0.0)
    box((1.00, 0.014, 0.150), (0, -0.372, 0.585), m, 0.003)
    box((1.10, 0.075, 0.020), (0, -0.365, 0.665), m, 0.005)
    slope = -0.13
    for s in (-1, 1):
        open_ = s < 0
        with group((s * 0.275, -0.325, 0.671), (slope + (0.0 if not open_ else 0.42), 0, 0)):
            box((0.540, 0.345, 0.018), (0, 0.172, 0.0), m, 0.005)
            for q in (-1, 1):
                box((0.022, 0.055, 0.003), (q * 0.20, 0.020, 0.0100), BRASS, 0.001)
        turn([(0.010, 0.0), (0.024, 0), (0.025, 0.004), (0.017, 0.005), (0.015, -0.012), (0, -0.012)], "MAT_FnPorcelain", (s * 0.275 + 0.15, -0.368, 0.6745), segs=18)
        box((0.20, 0.010, 0.004), (s * 0.275 - 0.05, -0.370, 0.6755), SHADOW, 0.001)
    for i, mt in enumerate(("MAT_FnBookRed", "MAT_FnBookGreen", "MAT_FnBookTan")):
        box((0.17, 0.21, 0.020), (-0.28 + 0.004 * i, -0.25, 0.5625 + 0.0205 * i), mt, 0.002, (0, 0, 0.08 * i))
    with group((0.22, -0.16, 0.6625), (slope, 0, 0)):
        page(0, 0, 0.0, 0.08, 3, 0.17, 0.22, lines=6)
        pipe([(0.12, -0.05, 0.005), (0.16, 0.08, 0.005)], 0.0035, "MAT_FnPaintRed", segs=6)
    for i in range(3):
        box((1.10, 0.082, 0.020), (0, 0.155 + 0.088 * i, 0.440), m, 0.006)
    with group((0, 0.408, 0.70), (-0.13, 0, 0)):
        for i in range(2):
            box((1.10, 0.018, 0.085), (0, 0, -0.045 + 0.105 * i), m, 0.006)
    box((1.00, 0.10, 0.018), (0, -0.05, 0.115), m, 0.005)


def desk_single():
    """Pupitre individual de tub amb cadira unida i braç de fusta."""
    c = "MAT_FnEnamelGreen"
    for s in (-1, 1):
        pipe([(s * 0.20, 0.28, 0.012), (s * 0.20, -0.20, 0.012), (s * 0.20, -0.24, 0.30), (s * 0.20, -0.26, 0.655)], 0.0125, c, 0.08, 10, 5)
        pipe([(s * 0.20, 0.10, 0.012), (s * 0.18, 0.05, 0.40), (s * 0.18, 0.36, 0.42), (s * 0.18, 0.44, 0.82)], 0.0125, c, 0.08, 10, 5)
        for y in (-0.17, 0.26):
            cyl(0.017, 0.022, (s * 0.20, y, 0.011), "MAT_FnRubber", (pi / 2, 0, 0), 10)
    for y, z in ((-0.20, 0.028), (0.22, 0.405)):
        pipe([(-0.19, y, z), (0.19, y, z)], 0.010, c, segs=8)

    def seat(u, v):
        x, y = (u - 0.5) * 2, (v - 0.5) * 2
        return Vector((x * 0.205 * (1 - 0.10 * max(0, y)), 0.205 - y * 0.20, 0.432 - 0.014 * (1 - x * x) * (1 - y * y) - 0.018 * max(0, y - 0.6)))
    sheet(seat, 12, 10, 0.012, "MAT_RvPlywood", 60)
    sheet(lambda u, v: Vector(((u - 0.5) * 0.40, 0.405 + 0.035 * (1 - ((u - 0.5) * 2) ** 2) + 0.022 * v, 0.66 + 0.185 * v + 0.02 * (1 - ((u - 0.5) * 2) ** 2) * (v - 0.5))), 12, 6, 0.012, "MAT_RvPlywood", 60)
    for s in (-1, 1):
        for z in (0.70, 0.80):
            screw(s * 0.172, 0.405 + 0.022 * (z - 0.66) / 0.185, z, 0.007, CHROME)
    # Calaixera de xapa i tapa
    with group((0, -0.255, 0.660), (0.10, 0, 0)):
        for s in (-1, 1):
            box((0.006, 0.34, 0.095), (s * 0.262, -0.005, 0.040), c, 0.002)
        box((0.520, 0.34, 0.005), (0, -0.005, -0.004), c, 0.0)
        box((0.520, 0.005, 0.092), (0, -0.172, 0.040), c, 0.0)
        prism(rrect(0.60, 0.42, 0.03, 0, -0.01), 0.089, 0.107, "MAT_RvPlywood", "z", 0.004)
        box((0.44, 0.012, 0.004), (0, -0.185, 0.1075), SHADOW, 0.001)
        box((0.17, 0.23, 0.022), (-0.10, 0.01, 0.0105), "MAT_FnBookBlue", 0.002, (0, 0, 0.05))
        box((0.16, 0.21, 0.016), (0.12, 0.03, 0.0078), "MAT_FnBookRed", 0.002, (0, 0, -0.08))
        page(0.03, -0.01, 0.1072, -0.12, 2, 0.17, 0.22, lines=5)


def teacher_desk():
    """Taula de mestre amb llibres, globus de paper i poma."""
    m = WALNUT
    box((1.50, 0.72, 0.030), (0, 0, 0.755), m, 0.009, segs=3)
    for sx in (-1, 1):
        for sy in (-1, 1):
            prism([(-0.028, 0), (0.028, 0), (0.036, 0.742), (-0.036, 0.742)], sx * 0.69 - 0.034, sx * 0.69 + 0.034, m, "x", 0.007)
            obj = add.__globals__["P"][-1]
            obj.location.y += sy * 0.30
        box((0.022, 0.54, 0.36), (sx * 0.69, 0, 0.54), m, 0.003)
    box((1.32, 0.020, 0.42), (0, -0.300, 0.52), m, 0.003)
    for i in range(3):
        box((0.38, 0.012, 0.32), (-0.42 + 0.42 * i, -0.312, 0.52), m, 0.006)
    # Costat del mestre (+Y): calaixos i passacames
    with group((0, 0, 0), (0, 0, pi)):
        box((0.38, 0.50, 0.42), (-0.46, -0.05, 0.52), m, 0.003)
        for i in range(3):
            z = 0.375 + 0.138 * i
            box((0.35, 0.018, 0.125), (-0.46, -0.306 - (0.0 if i != 2 else 0.09), z), m, 0.004)
            pull(-0.46, -0.316 - (0.0 if i != 2 else 0.09), z, 0.09, BRASS, out=0.022)
        for s in (-1, 1):
            box((0.010, 0.11, 0.085), (-0.46 + s * 0.155, -0.255, 0.645), m, 0.0)
        box((0.68, 0.018, 0.085), (0.09, -0.292, 0.692), m, 0.004)
        pull(0.09, -0.302, 0.692, 0.10, BRASS, out=0.022)
    books(-0.66, -0.40, -0.12, 0.7705, 0.17, 5, False)
    box((0.012, 0.15, 0.14), (-0.385, -0.12, 0.840), CAST, 0.003)
    pile(0.05, 0.10, 0.770, 6, 7, 0.012, a=pi)
    pile(0.42, 0.10, 0.770, 11, 9, 0.02, a=pi + 0.2)
    with group((0.27, -0.14, 0.770)):
        turn([(0, 0.006), (0.014, 0.0), (0.030, 0.010), (0.038, 0.032), (0.034, 0.056), (0.016, 0.068), (0.004, 0.060), (0, 0.058)], "MAT_FnPaintRed", segs=20, smooth=2)
        pipe([(0, 0, 0.058), (0.006, 0.002, 0.082)], 0.0018, "MAT_FnBark", segs=5)
    with group((0.60, -0.20, 0.770)):
        turn([(0, 0), (0.045, 0), (0.047, 0.006), (0.012, 0.012), (0.009, 0.018), (0.040, 0.050), (0.042, 0.060), (0.036, 0.058), (0, 0.030)], BRASS, segs=24)
        turn([(0, 0.0), (0.006, 0.0), (0.006, 0.02), (0.011, 0.03), (0.010, 0.065), (0, 0.07)], "MAT_RvEbony", (0, 0, 0.062), segs=12)
    pipe([(-0.20, 0.27, 0.775), (0.35, 0.29, 0.775)], 0.005, OAK, segs=7)


def _chalk_rail(w, y, z, d=0.07):
    prism([(y, z), (y - d, z), (y - d - 0.004, z + 0.014), (y - d + 0.004, z + 0.014), (y - d + 0.007, z + 0.008), (y, z + 0.008)], -w / 2, w / 2, OAK, "x")
    for i, x in enumerate((-0.20, -0.09, 0.03, 0.10)):
        cyl(0.0052, 0.040 + 0.010 * (i % 2), (x, y - 0.030, z + 0.0130), ("MAT_FnGesso", "MAT_FnGesso", "MAT_RvPlasticYellow", "MAT_RvPlasticPink")[i], (0, pi / 2, 0.3 * i), 9)
    with group((w * 0.32, y - 0.034, z + 0.0082), (0, 0, 0.1)):
        box((0.13, 0.045, 0.016), (0, 0, 0.008), "MAT_FnFeltGreen", 0.003)
        box((0.135, 0.050, 0.018), (0, 0, 0.0245), OAK, 0.005)


def blackboard_wall():
    """Pissarra de paret escrita, amb lleixa de guixos; z = 0 al centre."""
    w, h = 2.30, 1.18
    box((w - 0.04, 0.012, h - 0.04), (0, -0.009, 0), "MAT_FnShadeEnamel", 0.0)
    frame(w, h, 0.050, 0.034, OAK, 0.0, -0.001)
    printed(w - 0.10, h - 0.10, (0, -0.0166, 0), "MAT_RvTex_pizarra_clase")
    _chalk_rail(1.90, -0.026, -h / 2 + 0.035)
    for s in (-1, 1):
        box((0.040, 0.010, 0.040), (s * 1.02, -0.0078, h / 2 + 0.012), BRASS, 0.003)
        screw(s * 1.02, -0.0130, h / 2 + 0.018, 0.006)


def blackboard_easel():
    """Pissarra de peu sobre cavallet plegable."""
    lean = -0.16
    with group((0, -0.22, 0.0), (lean, 0, 0)):
        for s in (-1, 1):
            bar((s * 0.50, 0, 0.004), (s * 0.40, 0, 1.78), 0.045, 0.026, OAK, 0.005)
        box((0.86, 0.022, 0.060), (0, 0.004, 1.70), OAK, 0.005)
        box((1.02, 0.022, 0.050), (0, 0.004, 0.32), OAK, 0.005)
        box((1.06, 0.085, 0.022), (0, -0.032, 0.660), OAK, 0.005)
        box((1.06, 0.012, 0.022), (0, -0.070, 0.680), OAK, 0.004)
        for s in (-1, 1):
            cyl(0.009, 0.10, (s * 0.44, -0.012, 0.640), BRASS, (pi / 2, 0, 0), 10)
        with group((0, -0.036, 1.115)):
            box((1.12, 0.014, 0.82), (0, 0.004, 0), "MAT_FnShadeEnamel", 0.0)
            frame(1.18, 0.88, 0.048, 0.026, OAK, 0.0, 0.012)
            printed(1.084, 0.784, (0, -0.0046, 0), "MAT_RvTex_pizarra_clase", uv=(0, 0, 0.62, 1))
        cyl(0.0055, 0.055, (0.20, -0.050, 0.6770), "MAT_FnGesso", (0, pi / 2, 0.2), 9)
    for s in (-1, 1):
        bar((s * 0.36, 0.42, 0.004), (s * 0.34, 0.075, 1.68), 0.038, 0.022, OAK, 0.005)
        pipe([(s * 0.43, -0.10, 0.62), (s * 0.38, 0.12, 0.50), (s * 0.355, 0.28, 0.62)], 0.003, "MAT_RvRope", 0.12, 5, 5)
    box((0.72, 0.022, 0.045), (0, 0.350, 0.36), OAK, 0.004)
    cyl(0.010, 0.80, (0, 0.068, 1.665), IRON, (0, pi / 2, 0), 10)


def _globe_ball(r, loc, tilt):
    """Esfera amb UV geogràfiques per al mapa pintat."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    nu, nv = 40, 20
    vs = [[bm.verts.new((r * sin(pi * v / nv) * cos(tau * u / nu), r * sin(pi * v / nv) * sin(tau * u / nu), -r * cos(pi * v / nv))) for u in range(nu)] if 0 < v < nv else [bm.verts.new((0, 0, -r if v == 0 else r))] for v in range(nv + 1)]
    for v in range(nv):
        for u in range(nu):
            a, b, q = vs[v], vs[v + 1], (u + 1) % nu
            pts = ([(a[0], u + 0.5, v)] if len(a) == 1 else [(a[u], u, v), (a[q], u + 1, v)]) + ([(b[0], u + 0.5, v + 1)] if len(b) == 1 else [(b[q], u + 1, v + 1), (b[u], u, v + 1)])
            face = bm.faces.new([p[0] for p in pts])
            for loop, p in zip(face.loops, pts):
                loop[uv].uv = (p[1] / nu, p[2] / nv)
    me = bpy.data.meshes.new("Globus")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Globus", me)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, "MAT_RvTex_globo_terraqueo")
    L._shade(obj, 80)
    obj.location, obj.rotation_euler = loc, tilt
    return add(obj)


def globe():
    """Globus terraqüi escolar amb meridià de llautó."""
    turn([(0, 0), (0.105, 0), (0.110, 0.008), (0.100, 0.020), (0.060, 0.030), (0.030, 0.040), (0.018, 0.060), (0.024, 0.075), (0.013, 0.090), (0.012, 0.112), (0, 0.114)], WALNUT, segs=34, angle=50)
    c = Vector((0, 0, 0.285))
    tilt = 0.41
    with group(c, (0, tilt, 0)):
        _globe_ball(0.150, (0, 0, 0), (0, 0, -pi / 2 + 0.4))
        for s in (-1, 1):
            turn([(0, 0), (0.009, 0), (0.008, 0.014), (0.004, 0.020), (0, 0.021)], BRASS, (0, 0, s * 0.149), (0 if s > 0 else pi, 0, 0), 12)
        pts = [(cos(t) * 0.166, 0, sin(t) * 0.166) for t in [-pi / 2 + pi * i / 20 for i in range(21)]]
        rings = [[Vector((x * k, y, z * k)) for k, y in ((0.985, -0.007), (1.015, -0.007), (1.015, 0.007), (0.985, 0.007))] for x, y0, z in pts]
        o = loft(rings, "Meridia", BRASS)
        L._shade(o, 40)
        add(o)
    ball(0.011, (0, 0, 0.1145), BRASS, segs=10)


def abacus():
    """Àbac escolar de peu amb boles de colors."""
    for s in (-1, 1):
        box((0.028, 0.034, 0.50), (s * 0.28, 0, 0.27), OAK, 0.006)
        prism([(-0.10, 0), (0.10, 0), (0.10, 0.022), (0.030, 0.045), (-0.030, 0.045), (-0.10, 0.022)], s * 0.28 - 0.017, s * 0.28 + 0.017, OAK, "x", 0.005)
    for z in (0.075, 0.510):
        box((0.56, 0.030, 0.026), (0, 0, z), OAK, 0.005)
    rng = random.Random(4)
    cols = ("MAT_FnPaintRed", "MAT_RvPlasticYellow", "MAT_FnEnamelGreen", "MAT_RvPaintNavy", OAK)
    for r in range(10):
        z = 0.115 + 0.040 * r
        cyl(0.0024, 0.55, (0, 0, z), STEEL, (0, pi / 2, 0), 6)
        left = rng.randint(1, 9)
        for i in range(10):
            x = -0.252 + 0.0275 * i if i < left else 0.252 - 0.0275 * (9 - i)
            turn([(0, -0.0125), (0.008, -0.0125), (0.0165, -0.005), (0.0165, 0.005), (0.008, 0.0125), (0, 0.0125)], cols[(r // 2) % 5], (x, 0, z), (0, pi / 2, 0), 10, 60)


def anatomy():
    """Esquelet d'anatomia dret, penjat del seu peu amb rodes."""
    for k in range(5):
        a = tau * k / 5 + 0.3
        pipe([(0, 0.10, 0.085), (cos(a) * 0.14, 0.10 + sin(a) * 0.14, 0.085), (cos(a) * 0.27, 0.10 + sin(a) * 0.27, 0.062)], 0.012, CHROME, 0.05, 8, 3)
        turn([(0, -0.009), (0.019, -0.009), (0.022, -0.005), (0.022, 0.005), (0.019, 0.009), (0, 0.009)], "MAT_FnRubber", (cos(a) * 0.27, 0.10 + sin(a) * 0.27, 0.022), (pi / 2, 0, a * 2), 14)
        cyl(0.007, 0.05, (cos(a) * 0.27, 0.10 + sin(a) * 0.27, 0.045), STEEL, segs=8)
    pipe([(0, 0.10, 0.07), (0, 0.10, 1.80), (0, 0.0, 1.80), (0, 0.0, 1.735)], 0.011, CHROME, 0.05, 10, 5)
    # Columna
    path = [(0.015, 0.93), (0.045, 1.02), (0.030, 1.12), (0.055, 1.25), (0.050, 1.38), (0.020, 1.47), (0.012, 1.535)]
    pts = [Vector((0, y, z)) for y, z in path]
    from pilot_car import catmull
    line = catmull(pts, 3)
    for i, p in enumerate(line):
        with group((p.x, p.y, p.z - 0.010), (0, 0, 0)):
            turn([(0, 0), (0.017, 0), (0.014, 0.008), (0.014, 0.012), (0.017, 0.019), (0, 0.019)], BONE, segs=8)
            box((0.008, 0.032, 0.010), (0, 0.026, 0.004), BONE, 0.0, (-0.3, 0, 0))
            box((0.052, 0.009, 0.009), (0, 0.016, 0.010), BONE, 0.0)
    pipe([p for p in pts], 0.009, "MAT_FnFolder", 0.03, 7, 2)
    skull((0, 0.0, 1.535), jaw=True, seed=3)
    # Costelles: arcs que baixen cap endavant fins a l'estern
    for i in range(10):
        z = 1.435 - 0.030 * i
        w = 0.075 + 0.062 * sin(pi * min(1, (i + 1.2) / 9.5)) if i < 9 else 0.115
        d = 0.070 + 0.050 * sin(pi * min(1, (i + 1.5) / 11))
        back = 0.052
        for s in (-1, 1):
            n = 9
            full = 1.0 if i < 7 else 0.80 - 0.10 * (i - 7)
            p = []
            for k in range(n + 1):
                t = pi * full * k / n
                p.append((s * (0.012 + w * sin(t) ** 0.8 if t < pi * 0.98 else 0.016), back - d + d * cos(t), z - 0.075 * (k / n) - 0.012 * sin(t)))
            if full == 1.0:
                p[-1] = (s * 0.014, back - 2 * d, z - 0.070)
            tube(p, 0.0050, BONE, 6)
    pipe([(0, -0.092, 1.385), (0, -0.140, 1.27), (0, -0.172, 1.165)], 0.012, BONE, 0.05, 8, 3, 0.007)
    # Cintura: clavícules, omòplats i pelvis
    for s in (-1, 1):
        pipe([(s * 0.018, -0.088, 1.395), (s * 0.085, -0.075, 1.418), (s * 0.175, 0.010, 1.428)], 0.0070, BONE, 0.05, 7, 3)
        o = loft([[(s * x, y + dy, z) for x, z in ((0.060, 1.415), (0.170, 1.430), (0.180, 1.405), (0.125, 1.33), (0.095, 1.255), (0.070, 1.30))] for y, dy in ((0.085, 0.0), (0.085, 0.007))], "Omoplat", BONE)
        add(L._finish_part(o, BONE, 0.003, 1, 50))
        bar((s * 0.075, 0.094, 1.385), (s * 0.182, 0.055, 1.440), 0.012, 0.012, BONE, 0.004)
        # Braç, avantbraç i mà
        sh, el, wr = (s * 0.188, 0.015, 1.415), (s * 0.225, 0.030, 1.110), (s * 0.235, -0.030, 0.870)
        long_bone(sh, el, 0.0115, 3)
        long_bone((s * 0.217, 0.028, 1.098), (s * 0.226, -0.028, 0.872), 0.0070, 5)
        long_bone((s * 0.235, 0.030, 1.100), (s * 0.248, -0.024, 0.872), 0.0066, 6)
        cushion((0.046, 0.028, 0.026), (s * 0.238, -0.030, 0.858), BONE, 0.2, r=0.010, wrinkle=0.003, n=5)
        for f in range(5):
            x0 = s * (0.220 + 0.009 * f)
            ln = (0.105, 0.165, 0.178, 0.168, 0.142)[f]
            ang = (-0.34, -0.06, 0.0, 0.06, 0.13)[f]
            pp = [Vector((x0 + s * sin(ang) * ln * t, -0.032 - 0.030 * t * t, 0.852 - ln * t)) for t in (0, 0.42, 0.72, 1.0)]
            for a, b in zip(pp, pp[1:]):
                tube([a, a.lerp(b, 0.12), a.lerp(b, 0.5), b], 0.0042, BONE, 5)
        # Ilíac: closca corbada
        sheet(lambda u, v, s=s: Vector((s * (0.028 + 0.100 * sin(pi * 0.5 * u) + 0.012 * v), 0.050 - 0.120 * u + 0.030 * sin(pi * u) * (1 - v), 0.900 + (0.105 - 0.045 * abs(u - 0.45) * 2) * v - 0.030 * u * (1 - v))), 8, 5, 0.009, BONE, 70)
        ring(0.026, 0.0080, (s * 0.048, -0.042, 0.862), BONE, (0.5, s * 0.5, 0), 16, 6)
        pipe([(s * 0.078, -0.030, 0.890), (s * 0.045, -0.062, 0.888), (s * 0.006, -0.070, 0.878)], 0.0080, BONE, 0.03, 7, 3)
        # Cama i peu
        ball(0.021, (s * 0.092, -0.010, 0.892), BONE, segs=12)
        long_bone((s * 0.108, -0.006, 0.885), (s * 0.082, 0.0, 0.480), 0.0150, 8)
        ball(0.017, (s * 0.082, -0.030, 0.478), BONE, (1, 0.55, 1.1), 10)
        long_bone((s * 0.080, 0.0, 0.462), (s * 0.080, 0.018, 0.105), 0.0130, 9)
        long_bone((s * 0.106, 0.012, 0.440), (s * 0.102, 0.026, 0.100), 0.0062, 10)
        cushion((0.046, 0.115, 0.044), (s * 0.090, 0.012, 0.078), BONE, 0.2, (0.18, 0, 0), r=0.018, wrinkle=0.004, n=6, seed=2)
        for f in range(5):
            x0 = s * (0.074 + 0.010 * f)
            pipe([(x0, -0.035, 0.075), (x0 + s * 0.006 * f, -0.105 + 0.006 * f, 0.052), (x0 + s * 0.007 * f, -0.155 + 0.010 * f, 0.040)], 0.0050, BONE, 0.03, 5, 2)
    prism([(-0.040, 0.945), (0.040, 0.945), (0.028, 0.890), (0.010, 0.835), (-0.010, 0.835), (-0.028, 0.890)], 0.030, 0.048, BONE, "y", 0.005)

    # La calavera i els ossos llargs vénen de les catacumbes: aquí, os net
    for o in add.__globals__["P"]:
        for i, m in enumerate(o.data.materials):
            swap = {"MAT_CryptBone": BONE, "MAT_CryptCavity": SHADOW}.get(m.name.split(".")[0])
            if swap:
                o.data.materials[i] = L.mat(swap)


def school_shelf():
    """Prestatgeria baixa de llibres escolars, un xic desordenada."""
    w, d, h = 1.10, 0.30, 1.05
    m = "MAT_RvBirch"
    for s in (-1, 1):
        box((0.024, d, h), (s * (w / 2 - 0.012), 0, h / 2), m, 0.004)
    for z in (0.075, 0.385, 0.700, h - 0.012):
        box((w - 0.050, d - 0.012, 0.022), (0, 0.0, z), m, 0.004)
    box((w - 0.050, 0.010, h - 0.09), (0, d / 2 - 0.010, 0.55), m, 0.0)
    box((w - 0.052, 0.018, 0.060), (0, -d / 2 + 0.030, 0.034), m, 0.002)
    books(-0.52, 0.20, -0.02, 0.0862, 0.19, 1)
    books(-0.52, -0.15, -0.02, 0.3962, 0.19, 2)
    books(0.02, 0.51, -0.02, 0.3962, 0.19, 3)
    books(-0.20, 0.51, -0.02, 0.7112, 0.19, 4)
    for i in range(6):
        box((0.19, 0.22, 0.022), (0.36, -0.01, 0.0975 + 0.0225 * i), ("MAT_FnBookRed", "MAT_FnBookBlue", "MAT_FnBookTan", "MAT_FnBookGreen")[i % 4], 0.002, (0, 0, 0.07 * (i % 3 - 1)))
    for i in range(3):
        box((0.21, 0.16, 0.026), (-0.38, -0.01, 0.7245 + 0.0265 * i), ("MAT_FnBookGreen", "MAT_FnBookRed", "MAT_FnBookCream")[i], 0.002, (0, 0, 0.12 * i))
    with group((-0.40, 0.0, h)):
        for i in range(3):
            box((0.055, 0.055, 0.055), (-0.06 + 0.065 * i, 0, 0.0268), ("MAT_FnPaintRed", "MAT_RvPlasticYellow", "MAT_RvPaintNavy")[i], 0.004, (0, 0, 0.2 * i))
        box((0.055, 0.055, 0.055), (-0.025, 0, 0.0818), "MAT_FnEnamelGreen", 0.004, (0, 0, 0.5))
    with group((0.25, 0.0, h - 0.001)):
        pile(0, 0, 0.0, 6, 3, 0.012, 0.17, 0.22, 0.3)


def coat_rack():
    """Penjador infantil amb ganxos, noms i roba oblidada; paret, z = 0 al centre."""
    prism([(x, z) for x, z in rrect(1.50, 0.20, 0.05)], -0.024, -0.002, "MAT_RvWoodBlue", "y", 0.004)
    prism([(-0.002, 0.098), (-0.17, 0.098), (-0.17, 0.118), (-0.002, 0.118)], -0.75, 0.75, "MAT_RvWoodBlue", "x", 0.004)
    for s in (-1, 1):
        prism([(-0.004, 0.100), (-0.14, 0.100), (-0.12, 0.080), (-0.05, 0.050), (-0.004, -0.02)], s * 0.66 - 0.010, s * 0.66 + 0.010, "MAT_RvWoodBlue", "x", 0.003)
    names = ("ANA", "LUIS", "PEPE", "ROSA", "JUAN")
    for i in range(5):
        x = -0.52 + 0.26 * i
        box((0.13, 0.003, 0.036), (x, -0.0252, 0.030), PAPER, 0.0)
        text(names[i], 0.026, (x, -0.0276, 0.030), ("MAT_FnPaintRed", "MAT_FnBookBlue")[i % 2])
        box((0.030, 0.004, 0.060), (x, -0.0255, -0.035), BRASS, 0.0015)
        pipe([(x, -0.025, -0.030), (x, -0.065, -0.030), (x, -0.075, 0.006)], 0.0048, BRASS, 0.02, 8)
        ball(0.0088, (x, -0.075, 0.010), BRASS, segs=8)
        pipe([(x, -0.025, -0.052), (x, -0.050, -0.062), (x, -0.052, -0.040)], 0.0042, BRASS, 0.012, 7)
    # Bata penjada i motxilla
    def smock(u, v):
        a = tau * u
        w = 0.035 + 0.155 * min(1, v * 3.0) ** 0.7 + 0.03 * v
        fold = 1 + 0.10 * v * sin(5 * a + 1) + 0.05 * v * sin(9 * a)
        return Vector((-0.26 + cos(a) * w * fold, -0.074 + sin(a) * (0.030 + 0.020 * v) * fold, -0.020 - 0.56 * v - 0.02 * abs(cos(a)) * (1 - v)))
    sheet(smock, 32, 16, 0.004, "MAT_FnCheck", 75)
    for s in (-1, 1):
        def arm(u, v, s=s):
            a = tau * u
            r = 0.040 - 0.008 * v
            return Vector((-0.26 + s * (0.150 + 0.050 * v) + cos(a) * r, -0.074 + sin(a) * r * 0.62, -0.085 - 0.33 * v + 0.015 * sin(v * 9) * cos(a)))
        sheet(arm, 14, 9, 0.004, "MAT_FnCheck", 75)
    with group((0.52, -0.075, -0.28)):
        cushion((0.27, 0.10, 0.30), (0, 0, 0), "MAT_FnLeather", 0.0, r=0.03, wrinkle=0.004, n=9)
        sheet(lambda u, v: Vector(((u - 0.5) * 0.275, 0.02 - 0.078 * sin(min(1, v * 2.2) * pi / 2), 0.158 - 0.19 * max(0, v - 0.35) - 0.006 * (1 - sin(min(1, v * 2.2) * pi / 2)))), 8, 10, 0.005, "MAT_FnVinylTan", 60)
        for s in (-1, 1):
            box((0.022, 0.006, 0.11), (s * 0.075, -0.0635, 0.030), "MAT_FnLeather", 0.002)
            box((0.030, 0.005, 0.022), (s * 0.075, -0.0672, 0.005), BRASS, 0.002)
        pipe([(-0.035, -0.02, 0.150), (-0.030, -0.005, 0.235), (0.030, -0.005, 0.235), (0.035, -0.02, 0.150)], 0.006, "MAT_FnLeather", 0.03, 7, 4)
    with group((-0.45, -0.085, 0.120)):
        box((0.20, 0.11, 0.08), (0, 0, 0.0395), "MAT_FnEnamelBlue", 0.012)
        pipe([(-0.04, 0, 0.078), (-0.035, 0, 0.100), (0.035, 0, 0.100), (0.04, 0, 0.078)], 0.004, STEEL, 0.015, 7)


def vaulting_box():
    """Plint de gimnàs de cinc calaixos amb coixí de cuir."""
    z, l0, w0 = 0.0, 1.42, 0.62
    n, hh = 5, 0.170
    for i in range(n):
        a, b = 1 - 0.065 * i, 1 - 0.065 * (i + 1)
        off = 0.012 * (i == 3)
        for s in (-1, 1):
            o = loft([[(x, s * (w0 / 2 * k - t), zz) for x, t in ((-l0 / 2 * k2, 0), (l0 / 2 * k2, 0), (l0 / 2 * k2, 0.022), (-l0 / 2 * k2, 0.022))] for k, k2, zz in ((a, 1 - 0.03 * i, z + 0.002), (b, 1 - 0.03 * (i + 1), z + hh - 0.004))], "Costat", "MAT_RvBirch")
            add(L._finish_part(o, "MAT_RvBirch", 0.004, 1, 35))
            o = loft([[(s * (l0 / 2 * k2 - 0.030 - t), y, zz) for y, t in ((-w0 / 2 * k + 0.0235, 0), (w0 / 2 * k - 0.0235, 0), (w0 / 2 * k - 0.0235, 0.022), (-w0 / 2 * k + 0.0235, 0.022))] for k, k2, zz in ((a, 1 - 0.03 * i, z + 0.002), (b, 1 - 0.03 * (i + 1), z + hh - 0.004))], "Testera", "MAT_RvBirch")
            add(L._finish_part(o, "MAT_RvBirch", 0.003, 1, 35))
            # Forat de la nansa
            k = (a + b) / 2
            prism([(x, zz) for x, zz in rrect(0.13, 0.036, 0.017, 0, z + hh * 0.55)], *sorted((s * (w0 / 2 * k + 0.0045), s * (w0 / 2 * k - 0.012))), SHADOW, "y")
        z += hh
    k = 1 - 0.065 * n
    box((l0 * 0.855, w0 * k - 0.004, 0.024), (0, 0, z + 0.010), "MAT_RvBirch", 0.004)
    cushion((l0 * 0.88, w0 * k + 0.06, 0.12), (0, 0, z + 0.076), "MAT_FnVinylTan", 0.12, r=0.052, wrinkle=0.004, n=16, seed=3, piping="MAT_FnLeather")


def gym_mat():
    """Matalassos de gimnàs: un d'estès i un de plegat a sobre, amb nanses."""
    c = "MAT_RvCanvasOlive"
    cushion((1.90, 0.98, 0.075), (0, 0, 0.040), c, 0.10, r=0.030, wrinkle=0.007, n=18, seed=1, piping="MAT_FnLeather")
    for s in (-1, 1):
        for x in (-0.60, 0.60):
            pipe([(x - 0.09, s * 0.485, 0.045), (x - 0.06, s * 0.530, 0.040), (x + 0.06, s * 0.530, 0.040), (x + 0.09, s * 0.485, 0.045)], 0.009, "MAT_FnLeather", 0.03, 7, 3)
    cushion((0.90, 0.95, 0.075), (0.36, 0.02, 0.118), "MAT_RvCanvasBlue", 0.10, (0, 0, 0.10), r=0.030, wrinkle=0.007, n=12, seed=2)
    cushion((0.90, 0.95, 0.075), (0.37, 0.02, 0.200), "MAT_RvCanvasBlue", 0.18, (0, -0.03, 0.10), r=0.030, wrinkle=0.009, n=12, seed=4)
    with group((0.355, 0.02, 0.158), (0, 0, 0.10)):
        pipe([(-0.448, -0.42, 0.0), (-0.448, 0.42, 0.0)], 0.036, "MAT_RvCanvasBlue", segs=12)


def wall_bars():
    """Espatlleres de gimnàs; paret, z = 0 a terra."""
    m, h = "MAT_RvBirch", 2.45
    for x in (-0.90, 0.0, 0.90):
        box((0.040, 0.115, h), (x, -0.062, h / 2), m, 0.007)
        for z in (0.30, 2.10):
            box((0.085, 0.006, 0.055), (x + (0.055 if x <= 0 else -0.055), -0.0045, z), IRON, 0.002)
    for i in range(14):
        z = 0.14 + 0.165 * i
        y = -0.088 if i < 13 else -0.150
        if i == 13:
            for x in (-0.90, 0, 0.90):
                box((0.036, 0.075, 0.060), (x, -0.146, z), m, 0.008)
        for s in (-1, 1):
            if (i, s) == (5, 1):
                continue
            o = loft([[(x, y + cos(tau * k / 12) * 0.0145, z + sin(tau * k / 12) * 0.020) for k in range(12)] for x in ((s * 0.45 - 0.440), (s * 0.45 + 0.440))], "Barrot", m)
            L._shade(o, 50)
            add(o)
    # Barrot trencat
    with group((0.02, -0.088, 0.965), (0, 0.42, 0)):
        o = loft([[(x, cos(tau * k / 10) * 0.0145 * q, sin(tau * k / 10) * 0.020 * q + 0.004 * (k % 3 - 1) * (q < 0.9)) for k in range(10)] for x, q in ((0.0, 1), (0.30, 1), (0.36, 0.75), (0.41, 0.35))], "Barrot", m)
        L._shade(o, 40)
        add(o)
    # Corda de saltar penjada
    pipe([(-0.50, -0.112, 1.62), (-0.52, -0.128, 1.36), (-0.46, -0.128, 1.02), (-0.38, -0.128, 1.08), (-0.40, -0.128, 1.40), (-0.42, -0.110, 1.630), (-0.42, -0.085, 1.654), (-0.42, -0.062, 1.60)], 0.0055, "MAT_RvRope", 0.05, 7, 4)


def gun_locker():
    """Taquilla d'armes amb porta de reixa entreoberta i dos fusells."""
    m, w, d, h = "MAT_FnGrey", 0.92, 0.42, 1.95
    for s in (-1, 1):
        box((0.022, d, h - 0.06), (s * (w / 2 - 0.011), 0, 0.06 + (h - 0.06) / 2), m, 0.004)
    box((w - 0.046, 0.014, h - 0.08), (0, d / 2 - 0.010, h / 2 + 0.03), m, 0.0)
    for z in (0.080, 0.420, 1.68, h - 0.012):
        box((w - 0.046, d - 0.028, 0.020), (0, -0.002, z), m, 0.003)
    box((w - 0.03, d - 0.04, 0.066), (0, 0, 0.034), "MAT_FnBlack", 0.002)
    # Calaix de munició amb pany
    box((w - 0.060, 0.018, 0.305), (0, -d / 2 + 0.012, 0.250), m, 0.005)
    box((0.22, 0.004, 0.050), (0, -d / 2 + 0.0015, 0.330), PAPER, 0.0)
    text("MUNICIÓN", 0.032, (0, -d / 2 - 0.0012, 0.330), "MAT_FnPaintRed")
    pull(0, -d / 2 + 0.004, 0.230, 0.13, STEEL, out=0.030)
    cyl(0.013, 0.010, (0.30, -d / 2 + 0.002, 0.250), BRASS, (pi / 2, 0, 0), 14)
    # Suports de fusells folrats
    box((w - 0.05, 0.090, 0.040), (0, 0.10, 1.18), OAK, 0.006)
    box((w - 0.05, 0.16, 0.030), (0, 0.045, 0.446), OAK, 0.005)
    for i in range(6):
        x = -0.35 + 0.14 * i
        cyl(0.024, 0.0430, (x, 0.058, 1.18), "MAT_FnFeltGreen", segs=14)
        if i in (0, 1, 4):
            with group((x, 0.022, 0.462), (-0.050, 0, 0)):
                o = loft([[(sx * tx, y + sy * ty, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z, y, tx, ty in ((0.0, 0.0, 0.017, 0.062), (0.03, 0.0, 0.019, 0.063), (0.20, 0.010, 0.017, 0.046), (0.29, 0.022, 0.014, 0.026), (0.36, 0.022, 0.017, 0.028), (0.55, 0.020, 0.018, 0.026), (0.86, 0.020, 0.014, 0.018))], "Culata", WALNUT)
                add(L._finish_part(o, WALNUT, 0.007, 2, 45))
                cyl(0.0085, 0.74, (0, 0.004, 0.80), "MAT_FnSootSteel", segs=12)
                box((0.026, 0.030, 0.17), (0, 0.000, 0.42), "MAT_FnSootSteel", 0.005)
                pipe([(0.012, -0.002, 0.40), (0.046, -0.010, 0.395)], 0.005, STEEL, segs=7)
                ball(0.009, (0.050, -0.011, 0.394), STEEL, segs=8)
                pipe([(0, 0.044, 0.40), (0, 0.072, 0.37), (0, 0.068, 0.31), (0, 0.044, 0.30)], 0.0028, "MAT_FnSootSteel", 0.02, 6)
                box((0.003, 0.012, 0.014), (0, -0.0085, 1.155), "MAT_FnSootSteel", 0.0)
    for i, x in enumerate((-0.32, -0.20, 0.16, 0.30)):
        box((0.10, 0.15, 0.075), (x, 0.0, 1.7285), ("MAT_FnFolder", "MAT_RvPaintOlive")[i % 2], 0.003, (0, 0, 0.08 * i))
    # Portes de reixa
    for s, op in ((-1, 0.0), (1, 0.85)):
        with group((s * (w / 2 - 0.008), -d / 2 - 0.004, 1.175), (0, 0, s * op)):
            dw = w / 2 - 0.012
            for x in (0.016, dw - 0.016):
                box((0.032, 0.018, 1.50), (-s * x, 0, 0), m, 0.003)
            for z in (-0.734, 0.0, 0.734):
                box((dw - 0.060, 0.016, 0.032), (-s * dw / 2, 0, z), m, 0.003)
            for k in range(9):
                bar((-s * (0.030 + (dw - 0.06) * k / 8), 0, -0.725), (-s * (0.030 + (dw - 0.06) * k / 8), 0, 0.725), 0.005, 0.005, STEEL, 0.0)
            for k in range(26):
                z = -0.69 + 0.0552 * k
                box((dw - 0.055, 0.004, 0.005), (-s * dw / 2, 0.0035, z), STEEL, 0.0)
            for z in (-0.60, 0.60):
                cyl(0.009, 0.08, (0, 0, z), IRON, segs=10)
            box((0.045, 0.010, 0.10), (-s * (dw - 0.022), -0.012, 0.05), IRON, 0.003)
    pipe([(-0.030, -d / 2 - 0.022, 1.20), (-0.030, -d / 2 - 0.045, 1.20), (-0.030, -d / 2 - 0.045, 1.165), (-0.030, -d / 2 - 0.022, 1.165)], 0.005, CHROME, 0.012, 8, 4)
    with group((-0.030, -d / 2 - 0.040, 1.128)):
        prism([(x, z) for x, z in rrect(0.048, 0.050, 0.010)], -0.011, 0.011, BRASS, "y", 0.003)


def mess_table():
    """Taula de menjador de presó amb quatre tamborets units i safates."""
    prism(rrect(1.30, 0.78, 0.10, n=6), 0.735, 0.760, STEEL, "z", 0.006)
    cyl(0.048, 0.70, (0, 0, 0.385), GREY, segs=20)
    prism(rrect(0.50, 0.42, 0.05), 0.0, 0.012, GREY, "z", 0.003)
    prism(rrect(0.60, 0.40, 0.05), 0.716, 0.7365, GREY, "z", 0.003)
    for sx in (-1, 1):
        for sy in (-1, 1):
            screw(sx * 0.21, sy * 0.17, 0.0115, 0.013, IRON, (0, 0, 0))
            pipe([(sx * 0.02, sy * 0.02, 0.17), (sx * 0.36, sy * 0.40, 0.17), (sx * 0.42, sy * 0.60, 0.20), (sx * 0.42, sy * 0.62, 0.42)], 0.024, GREY, 0.10, 12, 5)
            turn([(0, 0), (0.075, 0), (0.090, 0.012), (0.152, 0.018), (0.160, 0.028), (0.152, 0.038), (0.10, 0.034), (0, 0.030)], STEEL, (sx * 0.42, sy * 0.62, 0.415), segs=30)
    for x, y, a in ((-0.36, -0.17, 0.08), (0.34, 0.15, pi - 0.12)):
        with group((x, y, 0.7603), (0, 0, a)):
            o = loft([[(p, q, z) for p, q in rrect(u, v, r)] for u, v, z, r in ((0.32, 0.22, 0.0, 0.03), (0.36, 0.26, 0.016, 0.03), (0.365, 0.265, 0.017, 0.03), (0.350, 0.250, 0.0165, 0.03), (0.315, 0.215, 0.004, 0.03))], "Safata", "MAT_RvAluminium")
            L._shade(o, 35)
            add(o)
            for bx, by, bw, bd in ((-0.085, 0.045, 0.13, 0.085), (0.060, 0.045, 0.13, 0.085), (-0.050, -0.055, 0.20, 0.085)):
                o = loft([[(p, q, z) for p, q in rrect(bw + e, bd + e, 0.02, bx, by)] for e, z in ((0.0, 0.0045), (0.0, 0.0120), (-0.006, 0.0125), (-0.014, 0.0070))], "Cavitat", "MAT_RvAluminium")
                L._shade(o, 35)
                add(o)
            turn([(0, 0), (0.028, 0), (0.033, 0.055), (0.035, 0.058), (0.031, 0.056), (0.027, 0.004), (0, 0.004)], "MAT_FnEnamel", (0.115, -0.055, 0.0045), segs=18)
            pipe([(-0.13, -0.10, 0.018), (0.02, -0.105, 0.018)], 0.0030, STEEL, segs=6)
            ball(0.013, (0.032, -0.105, 0.019), STEEL, (1.4, 0.9, 0.3), 10)


def pillory():
    """Cep de fusta de peu, amb forats per al cap i les mans."""
    m = "MAT_RvWoodGrey"
    prism([(-0.42, 0), (0.42, 0), (0.42, 0.10), (0.30, 0.125), (-0.30, 0.125), (-0.42, 0.10)], -0.56, -0.44, m, "x", 0.010)
    prism([(-0.42, 0), (0.42, 0), (0.42, 0.10), (0.30, 0.125), (-0.30, 0.125), (-0.42, 0.10)], 0.44, 0.56, m, "x", 0.010)
    box((0.90, 0.12, 0.075), (0, 0, 0.055), m, 0.008)
    for s in (-1, 1):
        box((0.095, 0.095, 1.68), (s * 0.50, 0, 0.955), m, 0.008)
        prism([(s * 0.50 - 0.055, 1.79), (s * 0.50 + 0.055, 1.79), (s * 0.50 + 0.055, 1.82), (s * 0.50, 1.87), (s * 0.50 - 0.055, 1.82)], -0.055, 0.055, m, "y", 0.006)
        for q in (-1, 1):
            bar((s * 0.50, q * 0.30, 0.12), (s * 0.50, q * 0.045, 0.56), 0.055, 0.060, m, 0.006)
        for z in (1.22, 1.50):
            screw(s * 0.50, -0.048, z, 0.014, IRON)

    def board(z0, z1, holes, top):
        """Tauló amb mitges llunes retallades a la vora."""
        edge = [(-0.445, z1 if top else z0)]
        zz = z1 if top else z0
        for x, r in holes:
            edge += [(x - cos(pi * i / 10) * r, zz - (1 if top else -1) * sin(pi * i / 10) * r) for i in range(11)]
        edge += [(0.445, zz)]
        other = z0 if top else z1
        # Tires verticals: evita polígons còncaus grans
        pts = edge
        bm = bmesh.new()
        rows = [[bm.verts.new((x, y, z)) for x, z in pts] + [bm.verts.new((x, y, other)) for x, z in pts] for y in (-0.034, 0.034)]
        n = len(pts)
        for i in range(n - 1):
            bm.faces.new((rows[0][i], rows[0][i + 1], rows[0][n + i + 1], rows[0][n + i]))
            bm.faces.new((rows[1][i], rows[1][n + i], rows[1][n + i + 1], rows[1][i + 1]))
            bm.faces.new((rows[0][i], rows[1][i], rows[1][i + 1], rows[0][i + 1]))
            bm.faces.new((rows[0][n + i], rows[0][n + i + 1], rows[1][n + i + 1], rows[1][n + i]))
        for i in (0, n - 1):
            bm.faces.new((rows[0][i], rows[0][n + i], rows[1][n + i], rows[1][i]))
        from pilot_car import new_object
        o = new_object(bm, "Taulo", m)
        L._shade(o, 35)
        add(o)
    holes = ((-0.27, 0.042), (0.0, 0.078), (0.27, 0.042))
    board(1.13, 1.345, holes, True)
    with group((-0.445, 0, 1.349), (0, -0.13, 0)):
        with group((0.445, 0, -1.349)):
            board(1.349, 1.56, holes, False)
            box((0.10, 0.006, 0.055), (0.38, -0.0365, 1.42), IRON, 0.002)
    box((0.10, 0.006, 0.075), (0.38, -0.0365, 1.27), IRON, 0.002)
    ring(0.018, 0.005, (0.38, -0.050, 1.290), IRON, (0, pi / 2, 0), 14, 6)
    for z in (1.27, 1.43):
        box((0.13, 0.006, 0.040), (-0.40, -0.0370 if z < 1.35 else -0.0385, z), IRON, 0.002)
    cyl(0.011, 0.20, (-0.452, -0.050, 1.35), IRON, segs=10)
    box((0.90, 0.30, 0.040), (0, -0.05, 0.145), m, 0.006)


def camera():
    """Càmera de vigilància antiga amb braç de paret; z = 0 a la placa."""
    c = "MAT_FnPlastic"
    box((0.12, 0.012, 0.16), (0, -0.007, 0), GREY, 0.004)
    for sx in (-1, 1):
        for sz in (-1, 1):
            screw(sx * 0.043, -0.0125, sz * 0.062, 0.007, IRON)
    pipe([(0, -0.010, -0.03), (0, -0.17, -0.03), (0, -0.20, 0.045)], 0.014, GREY, 0.05, 12, 5)
    turn([(0, 0), (0.024, 0), (0.026, 0.010), (0.026, 0.028), (0.018, 0.036), (0, 0.036)], GREY, (0, -0.200, 0.038), segs=20)
    prism([(-0.235, 0.045), (-0.165, 0.045), (-0.165, 0.10), (-0.235, 0.10)], -0.017, 0.017, GREY, "x", 0.004)
    cyl(0.010, 0.050, (0, -0.200, 0.085), IRON, (0, pi / 2, 0), 12)
    with group((0, -0.215, 0.150), (0.24, 0, 0.22)):
        o = loft([[(x, y, z) for x, z in rrect(a, b, r)] for a, b, y, r in ((0.085, 0.080, 0.165, 0.012), (0.105, 0.098, 0.155, 0.014), (0.110, 0.102, 0.10, 0.014), (0.110, 0.102, -0.145, 0.014), (0.104, 0.096, -0.155, 0.014))], "Cos", c)
        L._shade(o, 35)
        add(o)
        prism([(x, z) for x, z in ((-0.066, 0.040), (-0.062, 0.062), (0.062, 0.062), (0.066, 0.040), (0.070, 0.040), (0.066, 0.067), (-0.066, 0.067), (-0.070, 0.040))], -0.215, 0.130, c, "y")
        box((0.092, 0.006, 0.084), (0, -0.1555, 0), "MAT_FnBlack", 0.002)
        turn([(0, 0), (0.034, 0), (0.034, 0.030), (0.037, 0.032), (0.037, 0.052), (0.032, 0.055), (0.028, 0.044), (0, 0.040)], "MAT_RvPlasticBlack", (0, -0.157, 0), (pi / 2, 0, 0), 26)
        turn([(0, 0.0445), (0.015, 0.0440), (0.026, 0.0415)], "MAT_RvGlassSmoke", (0, -0.158, 0), (pi / 2, 0, 0), 20)
        cyl(0.0045, 0.006, (0.034, -0.1585, 0.032), "MAT_FnPilotRed", (pi / 2, 0, 0), 9)
        for i in range(6):
            box((0.004, 0.012, 0.040), (0.0535, 0.02 + 0.020 * i, 0), SHADOW, 0.001)
            box((0.004, 0.012, 0.040), (-0.0535, 0.02 + 0.020 * i, 0), SHADOW, 0.001)
        cyl(0.012, 0.030, (0.020, 0.172, -0.012), IRON, (pi / 2, 0, 0), 12)
        box((0.050, 0.075, 0.010), (0, 0.0, -0.054), GREY, 0.003)
    pipe([(-0.020, -0.046, 0.181), (-0.021, -0.020, 0.170), (-0.022, -0.020, 0.095), (0.03, -0.030, -0.01), (0.03, -0.022, -0.05), (0.03, -0.010, -0.055)], 0.0048, "MAT_FnRubber", 0.03, 7, 4)


ASSETS = {
    "RV_SchoolDeskDouble": (desk_double, "Pupitre doble de fusta amb banc i una tapa oberta (l'alumne seu a +Y)", "terra", ["escola", "casa"]),
    "RV_SchoolDeskSingle": (desk_single, "Pupitre individual de tub amb seient unit (l'alumne seu a +Y)", "terra", ["escola"]),
    "RV_TeacherDesk": (teacher_desk, "Taula de mestre amb llibres, exercicis i campaneta", "terra", ["escola", "oficina"]),
    "RV_BlackboardWall": (blackboard_wall, "Pissarra de paret escrita, amb guixos (z = 0 al centre)", "paret", ["escola", "ajuntament", "búnker"]),
    "RV_BlackboardEasel": (blackboard_easel, "Pissarra de peu sobre cavallet", "terra", ["escola", "bar", "campament"]),
    "RV_GlobeSchool": (globe, "Globus terraqüi escolar amb meridià de llautó", "sobretaula", ["escola", "oficina", "casa", "mansió"]),
    "RV_Abacus": (abacus, "Àbac escolar amb boles de colors", "sobretaula", ["escola", "casa"]),
    "RV_AnatomySkeleton": (anatomy, "Esquelet d'anatomia penjat del seu peu", "terra", ["escola", "hospital", "laboratori"]),
    "RV_SchoolBookshelf": (school_shelf, "Prestatgeria baixa de llibres escolars", "terra", ["escola", "biblioteca", "casa"]),
    "RV_ChildCoatRack": (coat_rack, "Penjador infantil amb noms, bata i motxilla (z = 0 al centre)", "paret", ["escola", "casa"]),
    "RV_VaultingBox": (vaulting_box, "Plint de gimnàs amb coixí de cuir", "terra", ["escola", "gimnàs"]),
    "RV_GymMats": (gym_mat, "Matalassos de gimnàs, un estès i un plegat", "terra", ["escola", "gimnàs", "refugi"]),
    "RV_WallBars": (wall_bars, "Espatlleres de gimnàs amb un barrot trencat (z = 0 a terra)", "paret", ["escola", "gimnàs"]),
    "RV_GunLocker": (gun_locker, "Taquilla d'armes amb porta de reixa entreoberta i fusells", "terra", ["comissaria", "presó", "búnker"]),
    "RV_PrisonMessTable": (mess_table, "Taula de menjador de presó amb tamborets units i safates", "terra", ["presó", "búnker", "fàbrica"]),
    "RV_Pillory": (pillory, "Cep de fusta de peu, amb el tauló aixecat", "terra", ["presó", "plaça", "catacumbes"]),
    "RV_CameraSurveillance": (camera, "Càmera de vigilància antiga amb braç (z = 0 a la placa)", "paret", ["presó", "banc", "búnker"]),
}
