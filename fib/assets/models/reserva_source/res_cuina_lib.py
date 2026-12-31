"""Ajudants comuns de res_cuina, res_cuina_b i res_menjar."""
from math import cos, pi, sin, tau
from random import Random

from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import add, box, cyl, group, pipe, ring, turn
from pilot_car import catmull, cut, loft

PORC, CHR, IRON, BRASS = "MAT_FnPorcelain", "MAT_FnChrome", "MAT_FnIron", "MAT_FnBrass"
PINE, OAK, DARK, BAK = "MAT_FnPine", "MAT_FnOak", "MAT_FnShadow", "MAT_FnBakelite"
GLASS, PAPER, ZINC = "MAT_FnGlassClear", "MAT_FnPaper", "MAT_FnZinc"
BREAD, MEAT, FAT, CHEESE = "MAT_RvBread", "MAT_RvMeat", "MAT_RvFat", "MAT_RvCheese"
RED, GREEN, YOUNG = "MAT_RvFlowerRed", "MAT_RvLeafGreen", "MAT_RvLeafYoung"
FRONT = (pi / 2, 0, 0)


def rr(w, h, r, n=5):
    """Rectangle de cantons rodons, en 2D."""
    r = max(0.0004, min(r, w * 0.499, h * 0.499))
    out = []
    for q, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            t = pi / 2 * (q + i / n)
            out.append((sx * (w / 2 - r) + r * cos(t), sy * (h / 2 - r) + r * sin(t)))
    return out


def slab(w, h, r, levels, mat, loc=(0, 0, 0), axis="z", n=5, angle=42.0):
    """Volum de planta arrodonida; `levels` = [(cota, encongiment)]. Tornant enrere queda buit."""
    rings = []
    for t, k in levels:
        pts = rr(w - 2 * k, h - 2 * k, r - k, n)
        rings.append([Vector(loc) + Vector((a, b, t) if axis == "z" else (a, t, b)) for a, b in pts])
    obj = loft(rings, "Llosa", mat)
    L._shade(obj, angle)
    return add(obj)


def board(pts, y0, y1, mat, axis="y", angle=30.0):
    """Tauler retallat amb el contorn `pts`, entre dues cotes."""
    obj = loft([[(a, y, b) if axis == "y" else ((y, a, b) if axis == "x" else (a, b, y)) for a, b in pts] for y in (y0, y1)], "Tauler", mat)
    L._shade(obj, angle)
    return add(obj)


def vessel(prof, t, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=28, angle=45.0, smooth=0):
    """Atuell obert: perfil de fora (de baix a la vora) i paret de gruix `t`."""
    if smooth:
        prof = [(max(0.0, q.x), q.y) for q in catmull([Vector((a, b, 0)) for a, b in prof], smooth)]
    if prof[0][0] > 0:
        prof = [(0, prof[0][1])] + list(prof)
    inner = [(max(0.001, r - t), max(z, prof[0][1] + t)) for r, z in reversed(prof[1:])]
    return turn(list(prof) + inner + [(0, prof[0][1] + t)], mat, loc, rot, segs, angle)


def band(prof, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24):
    """Cèrcol sense tapes (el torn de furn_lib tapa els extrems oberts)."""
    sector(prof, 0, tau, mat, segs, loc, rot)


def plate(x, y, z, r=0.12, mat=PORC, rot=(0, 0, 0), rim=None):
    with group((x, y, z), rot):
        turn([(0, 0), (r * 0.55, 0), (r * 0.62, 0.004), (r * 0.96, 0.017), (r, 0.021), (r * 0.97, 0.022), (r * 0.62, 0.009), (r * 0.55, 0.0055), (0, 0.005)], mat, segs=26, angle=60)
        if rim:
            ring(r * 0.985, 0.0022, (0, 0, 0.0210), rim, a=26, b=5)


def tumbler(x, y, z, r=0.034, h=0.10, mat=GLASS):
    vessel([(r * 0.78, 0), (r, h)], 0.0025, mat, (x, y, z), segs=16)


def teacup(x, y, z, r=0.040, h=0.062, mat=PORC, rot=0.0, tilt=(0, 0, 0)):
    with group((x, y, z), tilt):
        vessel([(r * 0.5, 0), (r * 0.55, 0.004), (r * 0.9, h * 0.45), (r, h)], 0.003, mat, segs=18, smooth=2)
        with group((0, 0, 0), (0, 0, rot)):
            pipe([(r * 0.90, 0, h * 0.82), (r * 1.55, 0, h * 0.86), (r * 1.5, 0, h * 0.36), (r * 0.80, 0, h * 0.30)], 0.0038, mat, 0.015, 6, 3)


def worm(pts, mat, segs=10, steps=4, flat=1.0, floor=None, wob=0.0, seed=0, angle=75.0):
    """Tub orgànic de gruix variable; `pts` = [(x, y, z, radi)]."""
    path = catmull([Vector(p[:3]) for p in pts], steps)
    rad = [max(0.0006, q.x) for q in catmull([Vector((p[3], 0, 0)) for p in pts], steps)]
    d = (path[1] - path[0]).normalized()
    side = d.cross(Vector((0, 0, 1)))
    if side.length < 0.1:
        side = d.cross(Vector((0, 1, 0)))
    side.normalize()
    rings = []
    for i, q in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        rg = []
        for j in range(segs):
            p = q + (side * cos(tau * j / segs) + up * sin(tau * j / segs) * flat) * rad[i]
            if wob:
                p += noise.noise_vector(p * 22 + Vector((seed * 5.3, 1, 2))) * wob * min(1.0, rad[i] / 0.01)
            if floor is not None:
                p.z = max(p.z, floor)
            rg.append(p)
        rings.append(rg)
    obj = loft(rings, "Cuc", mat)
    L._shade(obj, angle)
    return add(obj)


def sections(secs, steps=4):
    a = catmull([Vector(s[:3]) for s in secs], steps)
    b = catmull([Vector((s[3], s[4], 0)) for s in secs], steps)
    return [(p.x, p.y, p.z, max(0.001, q.x), max(0.001, q.y)) for p, q in zip(a, b)]


def body(secs, mat, segs=18, steps=4, wob=0.0, seed=0, floor=None, angle=75.0):
    """Cos orgànic al llarg de X; `secs` = [(x, y, z, ry, rz)]. Torna les seccions llises."""
    fine = sections(secs, steps)
    rings = []
    for x, y, z, ry, rz in fine:
        rg = []
        for j in range(segs):
            p = Vector((x, y + ry * cos(tau * j / segs), z + rz * sin(tau * j / segs)))
            if wob:
                p += noise.noise_vector(p * 14 + Vector((seed * 4.7, 3, 5))) * wob
            if floor is not None:
                p.z = max(p.z, floor)
            rg.append(p)
        rings.append(rg)
    obj = loft(rings, "Cos", mat)
    L._shade(obj, angle)
    add(obj)
    return fine


def sector(poly, a0, a1, mat, n=16, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Revolució parcial d'un polígon tancat [(radi, z)], amb els dos talls plans."""
    rings = [[(max(0.0008, r) * cos(a0 + (a1 - a0) * i / n), max(0.0008, r) * sin(a0 + (a1 - a0) * i / n), z) for r, z in poly] for i in range(n + 1)]
    with group(loc, rot):
        obj = loft(rings, "Sector", mat)
        L._shade(obj, 35.0)
        add(obj)


def leaf_door(x, z, w, h, y, mat, hinge=-1, ajar=0.0, r=0.006, thick=0.022, panel=True, extra=None):
    """Porta amb plafó enfonsat; frontissa a l'esquerra (-1) o a la dreta (1). `y` = pla del moble."""
    with group((x + hinge * w / 2, y, z), (0, 0, hinge * ajar)):
        with group((-hinge * w / 2, 0, 0)):
            if panel:
                m = min(0.055, w * 0.17)
                slab(w, h, r, [(-0.0015, 0), (-thick + 0.003, 0), (-thick, 0.003), (-thick, m), (-thick + 0.007, m + 0.008), (-thick + 0.007, m + 0.030), (-thick + 0.002, m + 0.042)], mat, axis="y", n=3, angle=25)
            else:
                slab(w, h, r, [(-0.0015, 0), (-thick + 0.004, 0), (-thick, 0.004)], mat, axis="y", n=4)
            if extra:
                extra()


def hinges(x, y, zs, mat=BRASS, h=0.05):
    for z in zs:
        cyl(0.0055, h, (x, y, z), mat, segs=10, bevel=0.001)
        for s in (-1, 1):
            cyl(0.0035, 0.004, (x, y, z + s * (h / 2 + 0.001)), mat, segs=8)


def egg(loc, mat="MAT_RvIvory", rot=(0, 0, 0), k=1.0):
    r = 0.022 * k
    turn([(0, -1.18 * r), (0.55 * r, -1.02 * r), (0.93 * r, -0.45 * r), (r, 0.05 * r), (0.86 * r, 0.65 * r), (0.5 * r, 1.16 * r), (0, 1.38 * r)], mat, loc, rot, 12, 80)


def tin(x, y, z, r=0.037, h=0.11, label=PAPER, open_=False, k=20):
    prof = [(0, 0), (r * 0.94, 0), (r, 0.002), (r, 0.006), (r * 0.97, 0.008)]
    for i in range(3):
        zz = h * (0.42 + 0.08 * i)
        prof += [(r * 0.97, zz - 0.004), (r * 0.95, zz), (r * 0.97, zz + 0.004)] if not label else []
    prof += [(r * 0.97, h - 0.008), (r, h - 0.006), (r, h - 0.001), (r * 0.94, h)]
    prof += [(r * 0.93, 0.006), (0, 0.006)] if open_ else [(r * 0.92, h - 0.004), (r * 0.6, h - 0.004), (r * 0.57, h - 0.003), (0, h - 0.003)]
    if k < 20 and label:
        prof = [(r * 0.97, 0), (r, 0.004), (r * 0.97, 0.008), (r * 0.97, h - 0.008), (r, h - 0.004), (r * 0.94, h), (r * 0.92, h - 0.004)]
    turn(prof, ZINC, (x, y, z), segs=k, angle=35)
    if label:
        q = r * (0.985 if k >= 20 else 1.012)
        band([(r * 0.96, h * 0.13), (q, h * 0.13), (q, h * 0.87), (r * 0.96, h * 0.87)], label, (x, y, z), segs=k)


def jar(x, y, z, r=0.045, h=0.13, fill="MAT_RvFlowerRed", lid=ZINC, cloth=None, level=0.76, tag=True, a=0.0, k=18):
    """Pot de conserva de vidre amb contingut, tapa o drap lligat i etiqueta escrita."""
    with group((x, y, z), (0, 0, a)):
        lite = k <= 12
        turn([(r * 0.945, 0.006), (r * 0.945, h * level)] if lite else [(0, 0.004), (r * 0.90, 0.004), (r * 0.945, 0.010), (r * 0.945, h * level), (0, h * level)], fill, segs=k)
        turn([(0, 0), (r * 0.93, 0), (r, 0.008), (r, h * 0.70), (r * 0.93, h * 0.80), (r * 0.78, h * 0.86), (r * 0.78, h * 0.93)], GLASS, segs=k, angle=60)
        if cloth:
            n = 24 if k > 12 else 15
            rings = [[(q * r * (1 + (0.10 * sin(5 * tau * j / n) if q > 1 else 0)) * cos(tau * j / n), q * r * (1 + (0.10 * sin(5 * tau * j / n) if q > 1 else 0)) * sin(tau * j / n), h * zz) for j in range(n)]
                     for q, zz in ((0.05, 1.0), (0.72, 0.995), (0.86, 0.955), (0.83, 0.885), (1.08, 0.80), (1.05, 0.795), (0.80, 0.875), (0.10, 0.88))]
            o = loft(rings, "Drap", cloth)
            L._shade(o, 60)
            add(o)
            ring(r * 0.845, 0.0022, (0, 0, h * 0.888), "MAT_RvRope", a=20 if k > 12 else 10, b=5 if k > 12 else 4)
        else:
            turn([(r * 0.87, h * 0.86), (r * 0.88, h * 0.975), (r * 0.80, h)] if lite else [(0, h * 0.855), (r * 0.86, h * 0.855), (r * 0.88, h * 0.87), (r * 0.88, h * 0.975), (r * 0.80, h), (0, h * 0.995)], lid, segs=k)
        if tag:
            m, a1 = 5, 0.55
            pts = [(-pi / 2 - a1 + 2 * a1 * i / m) for i in range(m + 1)]
            o = loft([[(r * k * cos(t), r * k * sin(t), zz) for t, k in [(t, 1.02) for t in pts] + [(t, 1.002) for t in reversed(pts)]] for zz in (h * 0.24, h * 0.56)], "Etiqueta", PAPER)
            add(o)
            for i in range(2 if k > 12 else 0):
                box((r * (0.62 - 0.2 * i), 0.0010, 0.003), (0, -r * 1.0215, h * (0.44 - 0.09 * i)), "MAT_FnInk", 0)


def weave(rfun, z0, z1, rows, ups, mat, loc=(0, 0, 0), sy=1.0, r=0.0045, amp=0.004, uprights=True):
    """Vímet trenat: tires ondulades al voltant de muntants. `rfun(t)` = radi a l'alçada t (0..1)."""
    n = ups * 2
    with group(loc):
        for k in range(rows):
            t = (k + 0.5) / rows
            R, z = rfun(t), z0 + (z1 - z0) * t
            rings = []
            for j in range(n):
                a = tau * j / n
                q = R + amp * cos(pi * j + pi * k)
                c = Vector((q * cos(a), q * sin(a) * sy, z))
                e = Vector((cos(a), sin(a) * sy, 0)).normalized()
                rings.append([c + e * r * cos(tau * i / 5) + Vector((0, 0, (z1 - z0) / rows * 0.54 * sin(tau * i / 5))) for i in range(5)])
            rings.append(rings[0])
            o = loft(rings, "Vimet", mat)
            L._shade(o, 80)
            add(o)
        if uprights:
            for j in range(ups):
                a = tau * (2 * j + 0.0) / n
                pts = [(rfun(t) * cos(a), rfun(t) * sin(a) * sy, z0 + (z1 - z0) * t) for t in (0, 0.5, 1)]
                pipe(pts, r * 0.8, mat, 0.03, 5, 2)


def rim_braid(R, z, mat, sy=1.0, r=0.008, n=40, loc=(0, 0, 0)):
    """Vora de cistell: dos caps retorçats."""
    with group(loc):
        for ph in (0, pi):
            rings = []
            for j in range(n):
                a = tau * j / n
                t = n / 4 * a + ph
                q = R + r * 0.6 * cos(t)
                c = Vector((q * cos(a), q * sin(a) * sy, z + r * 0.6 * sin(t)))
                e = Vector((cos(a), sin(a) * sy, 0)).normalized()
                rings.append([c + (e * cos(tau * i / 5) + Vector((0, 0, 1)) * sin(tau * i / 5)) * r * 0.75 for i in range(5)])
            rings.append(rings[0])
            o = loft(rings, "Vora", mat)
            L._shade(o, 80)
            add(o)


def knife(l=0.20, w=0.030, handle="MAT_FnWalnut", blade="MAT_FnSteel"):
    """Ganivet pla sobre XY: fulla cap a +X, mànec cap a -X, z = 0 a sota."""
    n = 8
    top = [(l * i / n, w * 0.5 - w * 0.45 * (i / n) ** 4) for i in range(n + 1)]
    low = [(l * i / n, -w * 0.5 + w * 0.92 * (i / n) ** 2.6) for i in range(n + 1)]
    add(loft([[(x, a, 0.0035), (x, b, 0.0043), (x, a, 0.0055)] for (x, a), (_, b) in zip(top, low)], "Fulla", blade))
    slab(0.115, w * 0.72, 0.008, [(0.0, 0.003), (0.002, 0), (0.009, 0), (0.012, 0.003)], handle, (-0.055, w * 0.12, 0), n=3)
    for x in (-0.03, -0.075):
        cyl(0.003, 0.0122, (x, w * 0.12, 0.0068), BRASS, segs=8)


def spoon(l=0.19, mat="MAT_FnSteel"):
    """Cullera plana al llarg de X, pala a +X."""
    with group((l * 0.42, 0, 0.004), (0, 0, 0)):
        rings = []
        for k, zz in ((0.02, 0.0), (0.6, 0.001), (1.0, 0.0065), (0.93, 0.0068), (0.55, 0.0025), (0.02, 0.0015)):
            rings.append([(0.028 * k * cos(tau * j / 16) * (1 + 0.12 * cos(tau * j / 16)), 0.019 * k * sin(tau * j / 16), zz - 0.003) for j in range(16)])
        o = loft(rings, "Pala", mat)
        L._shade(o, 60)
        add(o)
    pipe([(l * 0.28 + 0.002, 0, 0.0085), (l * 0.12, 0, 0.012), (-l * 0.45, 0, 0.004)], 0.0030, mat, 0.05, 6, 3, taper=0.0045)


def fork(l=0.19, mat="MAT_FnSteel"):
    pipe([(l * 0.30, 0, 0.008), (l * 0.12, 0, 0.012), (-l * 0.45, 0, 0.004)], 0.0030, mat, 0.05, 6, 3, taper=0.0045)
    box((0.018, 0.022, 0.003), (l * 0.33, 0, 0.0075), mat, 0.0012)
    for i in range(4):
        pipe([(l * 0.36, -0.0090 + 0.006 * i, 0.0072), (l * 0.45, -0.0090 + 0.006 * i, 0.004), (l * 0.56, -0.0090 + 0.006 * i, 0.009)], 0.0014, mat, 0.02, 4, 2)


def curtain(x0, x1, y, z_top, z_bot, mat, folds=9, depth=0.012, gather=1.0):
    from furn_lib import sheet
    w = x1 - x0
    sheet(lambda u, v: (x0 + w * (u * (1 - 0.0 * v) + 0.010 * sin(u * 31 + v * 4)), y + (depth * (0.6 + 0.5 * v)) * sin(u * tau * folds + 0.7 * sin(v * 3 + u * 5)) * gather,
                        z_top - (z_top - z_bot) * v + 0.004 * sin(u * 23) * v), folds * 9, 6, 0.003, mat)


def fewer(**pairs):
    """Ajunta materials gairebé iguals dins d'un mateix asset (cada un és una crida de dibuix)."""
    from furn_lib import merge
    merge({("MAT_" + a): ("MAT_" + b) for a, b in pairs.items()})
