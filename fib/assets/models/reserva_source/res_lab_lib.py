"""Ajudants comuns del laboratori i de l'equip mèdic del kit de reserva."""
from math import cos, exp, pi, sin, tau

import bpy
from mathutils import Vector, noise

from furn_lib import L, P, add, box, cyl, loft, pipe, sheet, turn
from pilot_car import catmull, cut

WHT, GRN, GRY, BLK = "MAT_FnEnamel", "MAT_FnEnamelGreen", "MAT_FnEnamelGrey", "MAT_FnBlack"
CHR, STL, RUB, BRS, IRN = "MAT_FnChrome", "MAT_FnSteel", "MAT_FnRubber", "MAT_FnBrass", "MAT_FnIron"
BAK, PAP, INK, SHD = "MAT_FnBakelite", "MAT_FnPaper", "MAT_FnInk", "MAT_FnShadow"
CLR, PANE, FORM = "MAT_FnGlassClear", "MAT_RvGlassPane", "MAT_RvFormalin"
FRONT = (pi / 2, 0, 0)   # l'eix Z de la peça mira cap a -Y
SIDE = (0, pi / 2, 0)    # l'eix Z de la peça mira cap a +X


def rod(a, b, r, mat, segs=8):
    return pipe([a, b], r, mat, 0, segs, 1)


def rounded(w, d, r, n=4):
    """Rectangle de cantons rodons, en sentit antihorari."""
    r = min(r, w * 0.499, d * 0.499)
    out = []
    for cx, cy, a0 in ((1, 1, 0), (-1, 1, 1), (-1, -1, 2), (1, -1, 3)):
        for i in range(n + 1):
            a = pi / 2 * (a0 + i / n)
            out.append((cx * (w / 2 - r) + r * cos(a), cy * (d / 2 - r) + r * sin(a)))
    return out


def shell(secs, mat, angle=45.0, n=4, smooth=0):
    """Carcassa: seccions (x, y, z, ample, fondo, radi) apilades en Z."""
    if smooth:
        a = catmull([Vector(s[:3]) for s in secs], smooth)
        b = catmull([Vector(s[3:6]) for s in secs], smooth)
        secs = [(*p, *q) for p, q in zip(a, b)]
    obj = loft([[(x + a, y + b, z) for a, b in rounded(w, d, r, n)] for x, y, z, w, d, r in secs], "Carcassa", mat)
    L._shade(obj, angle)
    return add(obj)


def plate(pts, lo, hi, axis, mat, bevel=0.004, segs=2):
    """Planxa d'un perfil; els punts són els dos eixos que no són `axis`, en ordre x, y, z."""
    def at(u, v, w):
        return (w, u, v) if axis == "x" else (u, w, v) if axis == "y" else (u, v, w)
    obj = loft([[at(u, v, w) for u, v in pts] for w in (lo, hi)], "Planxa", mat)
    if bevel:
        mod = obj.modifiers.new("Bisell", "BEVEL")
        mod.width, mod.segments, mod.limit_method, mod.angle_limit = bevel, segs, "ANGLE", 0.6
        L._apply_mods(obj)
    L._shade(obj, 35)
    return add(obj)


def hole(target, size, loc, mat, rot=(0, 0, 0), round_=False, bevel=0.0):
    """Buida una peça; les parets del forat queden amb el material `mat`."""
    if round_:
        tool = L.cylinder(size[0], size[1], loc, rot, mat_name=mat, segments=32)
    else:
        tool = L.box(size, loc, rot, mat_name=mat, bevel=bevel, segs=3)
    cut(target, [tool])
    L._shade(target, 35)
    return target


def limb(path, sizes, mat, n=12, smooth=4, power=1.0, side=(1, 0, 0), wob=0.0, seed=0.0, caps=True):
    """Volum escombrat: camí i semieixos (lateral, gruix) interpolats suaument."""
    pts = catmull([Vector(q) for q in path], smooth)
    dims = catmull([Vector((a, b, 0)) for a, b in sizes], smooth)
    side = Vector(side)
    rings = []
    for i, q in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        s = side - d * side.dot(d)
        s = s.normalized() if s.length > 1e-4 else Vector((0, 1, 0))
        side = s
        up = d.cross(s)
        ring = []
        for j in range(n):
            c, e = cos(tau * j / n), sin(tau * j / n)
            v = s * dims[i].x * abs(c) ** power * (1 if c > 0 else -1) + up * dims[i].y * abs(e) ** power * (1 if e > 0 else -1)
            p = q + v
            if wob:
                p = p + v.normalized() * noise.noise(p * 14 + Vector((seed, 0, 0))) * wob
            ring.append(p)
        rings.append(ring)
    obj = loft(rings, "Membre", mat)
    L._shade(obj, 60)
    return add(obj)


def blob(loc, scale, mat, rot=(0, 0, 0), segs=14):
    obj = L.sphere(1.0, (0, 0, 0), mat_name=mat, scale=scale, segments=segs, rings=segs // 2 + 2)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def fuse(first, voxel, mat, tris=3000, smooth=6, rough=0.0, freq=20.0):
    """Fon en una sola pell tot el que s'ha afegit des de l'índex `first`."""
    bpy.context.view_layer.update()
    objs = P[first:]
    del P[first:]
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    m = obj.modifiers.new("Voxel", "REMESH")
    m.mode, m.voxel_size = "VOXEL", voxel
    m = obj.modifiers.new("Suau", "SMOOTH")
    m.factor, m.iterations = 0.6, smooth
    L._apply_mods(obj)
    if rough:
        for v in obj.data.vertices:
            v.co += v.normal * noise.noise(v.co * freq) * rough
    count = sum(len(q.vertices) - 2 for q in obj.data.polygons)
    if count > tris:
        m = obj.modifiers.new("Alleuger", "DECIMATE")
        m.ratio = tris / count
        L._apply_mods(obj)
    L._assign(obj, mat)
    for q in obj.data.polygons:
        q.material_index = 0
    L._shade(obj, 80)
    return add(obj)


def screws(pts, rot=FRONT, r=0.005, mat=STL):
    for q in pts:
        cyl(r, 0.006, q, mat, rot, 6)


def dial(x, y, z, r, needle=0.7, rim=CHR):
    """Rellotge d'agulla encarat a -Y."""
    turn([(0, -0.006), (r, -0.006), (r * 1.04, 0.004), (r * 1.02, 0.013), (r * 0.90, 0.015), (r * 0.88, 0.007), (0, 0.007)], rim, (x, y, z), FRONT, 16)
    cyl(r * 0.86, 0.003, (x, y - 0.0085, z), PAP, FRONT, 14)
    for i in range(5):
        a = -0.6 + (pi + 1.2) * i / 4
        with_a = Vector((cos(a), 0, sin(a)))
        rod(Vector((x, y - 0.0105, z)) + with_a * r * 0.62, Vector((x, y - 0.0105, z)) + with_a * r * 0.78, r * 0.025, INK, 4)
    v = Vector((cos(needle * pi), 0, sin(needle * pi)))
    rod(Vector((x, y - 0.013, z)) - v * r * 0.2, Vector((x, y - 0.013, z)) + v * r * 0.66, r * 0.028, INK, 4)
    cyl(r * 0.08, 0.005, (x, y - 0.013, z), BLK, FRONT, 8)


def pilot(x, y, z, r=0.009, mat="MAT_FnPilotRed"):
    turn([(0, -0.004), (r * 1.4, -0.004), (r * 1.4, 0.003), (r * 1.05, 0.005), (0, 0.005)], CHR, (x, y, z), FRONT, 9)
    turn([(0, 0.004), (r, 0.004), (r * 0.85, 0.010), (r * 0.4, 0.0135), (0, 0.014)], mat, (x, y, z), FRONT, 9)


def toggle(x, y, z, up=True):
    cyl(0.009, 0.008, (x, y - 0.002, z), CHR, FRONT, 10)
    s = 0.012 if up else -0.012
    pipe([(x, y, z), (x, y - 0.024, z + s)], 0.0028, CHR, 0, 6, 1, 0.0045)


def pointer(x, y, z, r=0.018, a=0.5):
    """Comandament de baquelita amb faldilla i ratlla blanca."""
    turn([(0, -0.003), (r * 1.25, -0.003), (r * 1.2, 0.004), (r * 0.85, 0.007), (r * 0.78, 0.020), (r * 0.6, 0.0225), (0, 0.0225)], BAK, (x, y, z), FRONT, 12)
    v = Vector((cos(a), 0, sin(a))) * r * 0.62
    o = Vector((x, y - 0.0225, z))
    rod(o, o + v, 0.0012, PAP, 4)


def wheel(loc, r, mat, spokes=5, rot=FRONT, tube=None):
    """Volant de vàlvula amb radis i botó."""
    from furn_lib import group, ring
    t = tube or r * 0.09
    with group(loc, rot):
        ring(r, t, (0, 0, 0), mat, a=28, b=8)
        turn([(0, -t * 1.5), (r * 0.2, -t * 1.5), (r * 0.22, t), (r * 0.1, t * 1.8), (0, t * 1.8)], mat, segs=14)
        for i in range(spokes):
            a = tau * i / spokes
            pipe([(r * 0.1 * cos(a), r * 0.1 * sin(a), 0), (r * cos(a), r * sin(a), 0)], t * 0.75, mat, 0, 6, 1)


def liquid(profile, mat, loc, segs=16):
    turn(profile, mat, loc, segs=segs)


def tube(x, y, z, r=0.008, h=0.13, fill=0.5, mat=FORM, stopper=None, rot=(0, 0, 0)):
    from furn_lib import group
    with group((x, y, z), rot):
        turn([(0, 0), (r * 0.6, r * 0.18), (r, r * 0.9), (r, h - 0.002), (r * 1.15, h), (r * 0.9, h)], CLR, segs=10)
        if fill:
            turn([(0, 0.0015), (r * 0.5, r * 0.32), (r * 0.82, r), (r * 0.82, h * fill), (0, h * fill)], mat, segs=8)
        if stopper:
            turn([(0, h - 0.008), (r * 0.8, h - 0.008), (r * 1.05, h + 0.010), (0, h + 0.012)], stopper, segs=10)


def beaker(x, y, z, r=0.035, h=0.09, fill=0.0, mat="MAT_FnFluid"):
    turn([(0, 0), (r * 0.92, 0), (r, r * 0.1), (r, h * 0.96), (r * 1.08, h), (r * 1.03, h), (r * 0.95, h * 0.94), (r * 0.95, 0.004), (0, 0.004)], CLR, (x, y, z), segs=22)
    if fill:
        turn([(0, 0.0065), (r * 0.90, 0.0065), (r * 0.90, h * fill), (0, h * fill)], mat, (x, y, z), segs=18)
    for i in range(4):
        rod((x - 0.007, y - r * 1.012, z + h * (0.25 + 0.15 * i)), (x + 0.007, y - r * 1.012, z + h * (0.25 + 0.15 * i)), 0.0007, PAP, 4)


def erlen(x, y, z, r=0.045, h=0.13, fill=0.4, mat="MAT_FnFluid", stopper=None):
    turn([(0, 0), (r * 0.9, 0), (r, r * 0.12), (r * 0.96, h * 0.12), (r * 0.36, h * 0.74), (r * 0.33, h * 0.95), (r * 0.42, h), (r * 0.30, h)], CLR, (x, y, z), segs=22)
    if fill:
        q = r * 0.96 + (r * 0.36 - r * 0.96) * max(0, (fill - 0.12) / 0.62)
        turn([(0, 0.003), (r * 0.86, 0.003), (r * 0.94, h * 0.12), (q * 0.95, h * fill), (0, h * fill)], mat, (x, y, z), segs=18)
    if stopper:
        turn([(0, h * 0.93), (r * 0.27, h * 0.93), (r * 0.37, h * 1.08), (0, h * 1.09)], stopper, (x, y, z), segs=12)


def round_flask(x, y, z, r=0.055, neck=0.09, fill=0.4, mat="MAT_FnFluid"):
    """Matràs esfèric; `z` és el centre de la bola."""
    n = 9
    arc = [(r * sin(pi * i / n * 0.92), -r * cos(pi * i / n * 0.92)) for i in range(n + 1)]
    turn(arc + [(r * 0.24, r + neck), (r * 0.30, r + neck + 0.003), (r * 0.20, r + neck + 0.003)], CLR, (x, y, z), segs=24)
    if fill:
        top = -r + 2 * r * fill
        pts = [(r * 0.95 * sin(a), -r * 0.95 * cos(a)) for a in [pi * i / 16 for i in range(17)]]
        pts = [q for q in pts if q[1] < top]
        turn(pts + [((max(0, (r * 0.95) ** 2 - top ** 2)) ** 0.5, top), (0, top)], mat, (x, y, z), segs=18)


def body_height(x, y, thin=1.0):
    """Relleu d'un cos estirat al llarg de Y (cap a +Y), en metres sobre la taula."""
    def g(cx, cy, sx, sy, h, p=1.0):
        return h * exp(-((((x - cx) / sx) ** 2 + ((y - cy) / sy) ** 2) ** p))
    long = 0.20 if y > -0.80 else 0.075   # la roba baixa a poc a poc des dels dits cap a les cames
    parts = [g(-0.11, -0.42, 0.10, 0.40, 0.120), g(0.11, -0.40, 0.10, 0.40, 0.128),
             g(-0.085, -0.80, 0.068, long, 0.185, 1.25), g(0.095, -0.79, 0.068, long, 0.172, 1.25), g(0, -0.80, 0.13, long, 0.120, 1.3),
             g(0, 0.36, 0.24, 0.26, 0.205, 1.5), g(0, 0.02, 0.22, 0.22, 0.165, 1.3), g(0, 0.55, 0.14, 0.14, 0.120),
             g(-0.25, 0.16, 0.065, 0.36, 0.095), g(0.25, 0.16, 0.065, 0.36, 0.095), g(0, 0.77, 0.110, 0.130, 0.190, 1.7)]
    # Màxim suau: la tela no dibuixa arestes entre els volums
    return sum(q ** 5 for q in parts) ** 0.2 * thin


def cover(hx, hy, top, drop, mat, height=None, nx=30, ny=46, seed=0.0, thick=0.006, edge=0.74, flare=0.03):
    """Llençol sobre una superfície de 2hx × 2hy que cau pels quatre costats."""
    ey = 1 - (1 - edge) * hx / hy * 1.1

    def fn(u, v):
        s, t = u * 2 - 1, v * 2 - 1
        ks, kt = max(0.0, (abs(s) - edge) / (1 - edge)), max(0.0, (abs(t) - ey) / (1 - ey))
        x = (1 if s > 0 else -1) * hx * min(1.0, abs(s) / edge)
        y = (1 if t > 0 else -1) * hy * min(1.0, abs(t) / ey)
        n = noise.noise(Vector((x * 7, y * 5, seed)))
        k = max(ks, kt)
        if k <= 0:
            return x, y, top + (height(x, y) if height else 0.0) + 0.006 * n
        fold = sin((y if ks >= kt else x) * 23 + n * 3 + seed)
        out = min(1.0, k * 3) * 0.014 + flare * k * (0.5 + 0.5 * fold)
        if ks > 0:
            x += (1 if x > 0 else -1) * out
        if kt > 0:
            y += (1 if y > 0 else -1) * out
        return x, y, top - 0.004 - drop * k * (1 + 0.10 * noise.noise(Vector((x * 3, y * 3, seed + 5))))
    return sheet(fn, nx, ny, thick, mat)


def unify(pairs):
    """Com `furn_lib.merge`, però també a les parets dels forats (segona ranura)."""
    for obj in P:
        for i, m in enumerate(obj.data.materials):
            if m.name in pairs:
                obj.data.materials[i] = L.mat(pairs[m.name])
