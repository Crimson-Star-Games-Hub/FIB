"""Elements que es repeteixen al kit de la Segona Gran Horda.

La Horda no construeix, s'apropia: xapa rebregada, bigues, cotxes aixafats, banyes,
ciris i teles. Tot va una mica tort, però cada cosa descansa en una altra.
"""
from math import atan2  # noqa: F401

import bmesh
from mathutils import noise

import kit_arrabal as A
from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import L, P
from kit_calle import box, hoop  # noqa: F401
from veh_parts import bumper, lamp, lip, wheel  # noqa: F401

RED, SOOT, SHEET, MELT = "MAT_KcHordeRed", "MAT_KcHordeBlack", "MAT_SheetRusty", "MAT_KcMeltedSteel"
TIN_RUST, TIN_ZINC, CAST, RAIL = "MAT_KcCorrugatedRust", "MAT_KcCorrugatedZinc", "MAT_KcCastIron", "MAT_KcRailSteel"
RUST = "MAT_KcCorrugatedRust"      # MAT_Rust surt taronja viu en bigues grans
BONE, HORN, ASH, WAX = "MAT_KcHornBone", "MAT_KcHornDark", "MAT_KcHordeAsh", "MAT_KcWaxCandle"
# MAT_KcHide és gairebé negre: només per a pells fosques
HIDE, HIDE_PALE, HIDE_DARK = "MAT_KcAdobe", "MAT_KcSandbag", "MAT_KcHide"
CAPE, PINK, PURPLE, BLACK = "MAT_KcCapoteRed", "MAT_KcCapotePink", "MAT_KcClothPurple", "MAT_KcClothBlack"
YELLOW, WHITE, SAND = "MAT_KcClothSand", "MAT_KcSignWhite", "MAT_KcArenaSand"
SLEEPER, GREY, PLANKS, ROPE = "MAT_KcSleeper", "MAT_KcPlanksGrey", "MAT_KcPlanks", "MAT_SackCloth"
RUBBER, FIRE, CANDLE = "MAT_Rubber", "MAT_KcLampFire", "MAT_KcLampCandle"
CREAM, OCHRE, BLUE, GREEN = "MAT_KcMetalCream", "MAT_KcMetalOchre", "MAT_KcMetalBlue", "MAT_KcMetalGreen"
SKIN = (SHEET, "MAT_CarRust", SHEET, RED, CREAM, "MAT_CarRust", TIN_RUST, OCHRE, "MAT_KcMetalGrey", BLUE)


# --- Barres, punxes i cadenes ----------------------------------------------------

def _frame(d, up=(0, 0, 1)):
    d = Vector(d).normalized()
    side = d.cross(Vector(up))
    if side.length < 0.15:
        side = d.cross(Vector((0, 1, 0)))
    side.normalize()
    return d, side, side.cross(d)


def _rail(pts):
    """Marcs que es transporten al llarg d'una corba sense girar de cop: [(costat, dalt)]."""
    out, side = [], None
    for i in range(len(pts)):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if side is None:
            _, side, _ = _frame(d)
        side = (side - d * side.dot(d)).normalized()
        out.append((side, side.cross(d)))
    return out


def horn(base_, tip, r=0.10, bow=(0, 0, 0.25), mat=BONE, n=9, segs=8):
    """Banya corba. La de `ciutats_parts` es pinça quan la punta passa de la vertical."""
    a, b, c = Vector(base_), Vector(tip), Vector(bow)
    pts = [a.lerp(b, i / n) + c * (4 * (i / n) * (1 - i / n)) for i in range(n + 1)]
    rows = [[p + (side * cos(tau * j / segs) + top * sin(tau * j / segs)) * r * max(0.05, (1 - i / n) ** 0.75) for j in range(segs)]
            for i, (p, (side, top)) in enumerate(zip(pts, _rail(pts)))]
    obj = add(loft(rows, "Banya", mat))
    L._shade(obj, 50.0)
    return obj


def ibeam(a, b, h=0.22, w=0.16, mat=RUST, t=0.024, up=(0, 0, 1)):
    """Biga de doble T entre dos punts."""
    a, b = Vector(a), Vector(b)
    _, side, top = _frame(b - a, up)
    x, y, k = w / 2, h / 2, t / 2
    prof = ((-x, -y), (x, -y), (x, -y + t), (k, -y + t), (k, y - t), (x, y - t), (x, y), (-x, y), (-x, y - t), (-k, y - t), (-k, -y + t), (-x, -y + t))
    obj = add(loft([[p + side * u + top * v for u, v in prof] for p in (a, b)], "Biga", mat))
    L._shade(obj, 25.0)
    return obj


def spike(a, b, r=0.055, mat=SLEEPER, tip=0.32, segs=6):
    """Pal esmolat pel cap `b`."""
    a, b = Vector(a), Vector(b)
    d, side, top = _frame(b - a)
    rows = [[p + (side * cos(tau * j / segs) + top * sin(tau * j / segs)) * k for j in range(segs)]
            for p, k in ((a, r), (b - d * tip, r * 0.92), (b, r * 0.07))]
    obj = add(loft(rows, "Punxa", mat))
    L._shade(obj, 40.0)
    return obj


def chain(a, b, sag=0.15, link=0.12, mat=IRON):
    """Cadena de baules de debò entre dos punts, en una sola malla."""
    a, b = Vector(a), Vector(b)
    m = 40
    path = [a.lerp(b, i / m) - Vector((0, 0, sag * 4 * (i / m) * (1 - i / m))) for i in range(m + 1)]
    total = sum((q - p).length for p, q in zip(path, path[1:]))
    n = max(1, round(total / (link * 0.72)))
    bm, r = bmesh.new(), link * 0.115

    def at(s):
        for p, q in zip(path, path[1:]):
            k = (q - p).length
            if s <= k or q is path[-1]:
                return p.lerp(q, min(1.0, s / max(k, 1e-6))), (q - p).normalized()
            s -= k
    for i in range(n):
        c, d = at(total * (i + 0.5) / n)
        d, side, top = _frame(d)
        e = side if i % 2 else top
        o = d.cross(e)
        rows = []
        for j in range(8):
            t = tau * j / 8
            p = c + d * (cos(t) * link * 0.5) + e * (sin(t) * link * 0.30)
            out = (d * cos(t) + e * sin(t)).normalized()
            rows.append([bm.verts.new(p + (out * cos(tau * k / 3) + o * sin(tau * k / 3)) * r) for k in range(3)])
        for p, q in zip(rows, rows[1:] + rows[:1]):
            for k in range(3):
                bm.faces.new((p[k], p[(k + 1) % 3], q[(k + 1) % 3], q[k]))
    obj = add(new_object(bm, "Cadena", mat))
    L._shade(obj, 70.0)
    return obj


def lash(p, d, r=0.07, w=0.14, mat=ROPE):
    """Lligada de corda o filferro al voltant d'un pal."""
    obj = L.lathe([(r * 0.8, -w / 2), (r, -w / 2), (r * 1.18, -w * 0.32), (r, -w * 0.16), (r * 1.2, 0), (r, w * 0.16), (r * 1.18, w * 0.32), (r, w / 2), (r * 0.8, w / 2)],
                  mat_name=mat, segments=8, angle=60)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = Vector(d).to_track_quat("Z", "Y")
    obj.location = p
    return add(obj)


def barbs(a, b, r=0.10, mat=STEEL, pitch=0.42):
    """Rotlle de filferro d'arç."""
    a, b = Vector(a), Vector(b)
    d, side, top = _frame(b - a)
    n = max(8, int((b - a).length / pitch * 6))
    pipe([a.lerp(b, i / n) + (side * cos(i * tau / 6) + top * sin(i * tau / 6)) * r for i in range(n + 1)], 0.006, mat, 0.0, 3)


# --- Xapa ------------------------------------------------------------------------

def scrap(w, h, loc, mat=SHEET, rot=(0, 0, 0), seed=0, dent=0.05, rag=0.10, nu=6, nv=4, thick=0.008):
    """Planxa rebregada de vores irregulars; dreta (pla XZ), centrada, mirant a -Y."""
    rng = Random(seed * 7 + 3)
    top, low = [rng.uniform(-1, 0.4) for _ in range(nu + 1)], [rng.uniform(-0.4, 1) for _ in range(nu + 1)]
    lef, rig = [rng.uniform(-0.3, 1) for _ in range(nv + 1)], [rng.uniform(-1, 0.3) for _ in range(nv + 1)]
    k = min(w, h) * rag

    def fn(u, v):
        i, j = round(u * nu), round(v * nv)
        x = (u - 0.5) * w + k * (lef[j] * (1 - u) ** 3 + rig[j] * u ** 3)
        z = (v - 0.5) * h + k * (low[i] * (1 - v) ** 3 + top[i] * v ** 3)
        return (x, dent * noise.noise(Vector((x * 1.9 + seed, z * 1.9, seed * 0.7))) * 1.6, z)
    obj = sheet(fn, nu, nv, thick, mat, 28.0)
    obj.location, obj.rotation_euler = loc, rot
    return obj


def ragged(z0, z1, seed=0, step=0.21):
    """Coronament estripat per a `A.tin`/`A.clad`: queixals d'alçada desigual entre z0 i z1."""
    def fn(u):
        k = u / step + seed * 0.37
        i = int(k // 1)
        a, b = Random(i * 31 + int(seed * 13)).random(), Random(i * 57 + int(seed * 13) + 5).uniform(-0.35, 0.35)
        return z0 + (z1 - z0) * max(0.0, min(1.0, a + b * (k - i)))
    return fn


def skin(surf, t0, t1, a0, a1, nt, na, mats, seed=0, off=0.035, lift=0.05, drop=0.0, sub=(2, 3), holes=()):
    """Cobreix una superfície `surf(t, a)` -> punt amb planxes que s'encavalquen, com una cuirassa.

    `t` va al llarg del cos i `a` al voltant. `holes`: [(t0, t1, a0, a1)] sense planxes.
    """
    rng = Random(seed)
    dt, da = (t1 - t0) / nt, (a1 - a0) / na

    def nrm(t, a):
        e = 0.01
        n = (surf(t + e, a) - surf(t - e, a)).cross(surf(t, a + e) - surf(t, a - e))
        n.normalize()
        return n
    flip = 1.0
    c = sum((surf((t0 + t1) / 2, a0 + (a1 - a0) * i / 8) for i in range(8)), Vector()) / 8
    m = (t0 + t1) / 2, (a0 + a1) / 2
    if nrm(*m).dot(surf(*m) - c) < 0:
        flip = -1.0
    for i in range(nt):
        for j in range(na):
            tc, ac = t0 + dt * (i + 0.5), a0 + da * (j + (0.5 if i % 2 else 0.25))
            if rng.random() < drop or any(h[0] < tc < h[1] and h[2] < ac < h[3] for h in holes):
                continue
            ht, ha = dt * rng.uniform(0.52, 0.66), da * rng.uniform(0.50, 0.64)
            tw, o = rng.uniform(-0.12, 0.12), off * rng.uniform(0.6, 1.5) + 0.006 * (j % 2)

            def fn(u, v):
                t, a = tc + (2 * v - 1) * ht + tw * (2 * u - 1) * ht, ac + (2 * u - 1) * ha
                t = max(t0 - dt * 0.1, min(t1 + dt * 0.1, t))
                return surf(t, a) + nrm(t, a) * flip * (o + lift * v)
            sheet(fn, sub[1], sub[0], 0.012, rng.choice(mats), 30.0)


def tube_surf(path, radii):
    """Superfície d'un tub de radi variable: `t` 0..1 i `a` en radiants. Serveix per a `skin`."""
    pts = catmull([Vector(p) for p in path], 8)
    n, rails = len(pts) - 1, _rail(pts)

    def fn(t, a):
        k = max(0.0, min(1.0, t)) * n
        i = min(n - 1, int(k))
        side, top = (rails[i][m].lerp(rails[i + 1][m], k - i).normalized() for m in (0, 1))
        q = max(0.0, min(1.0, t)) * (len(radii) - 1)
        j = min(len(radii) - 2, int(q))
        return pts[i].lerp(pts[i + 1], k - i) + (side * cos(a) + top * sin(a)) * (radii[j] + (radii[j + 1] - radii[j]) * (q - j))
    return fn


def body_surf(stations, power=1.0):
    """Superfície d'un cos allargat en Y: `stations` [(y, z, mitja amplada, mitja alçada)]; a = 0 és dalt."""
    a_ = catmull([Vector((y, z, 0)) for y, z, _, _ in stations], 6)
    b_ = catmull([Vector((w, h, 0)) for _, _, w, h in stations], 6)
    n = len(a_) - 1

    def fn(t, a):
        k = max(0.0, min(1.0, t)) * n
        i = min(n - 1, int(k))
        c, r = a_[i].lerp(a_[i + 1], k - i), b_[i].lerp(b_[i + 1], k - i)
        u, v = sin(a), cos(a)
        return Vector((r.x * abs(u) ** power * (1 if u > 0 else -1), c.x, c.y + r.y * abs(v) ** power * (1 if v > 0 else -1)))
    return fn


def core(surf, k=0.93, mat=DARK, nt=12, na=14):
    """Nucli fosc que omple una superfície de `skin` perquè no s'hi vegi el buit."""
    rows = []
    for i in range(nt + 1):
        ring_ = [surf(i / nt, tau * j / na) for j in range(na)]
        c = sum(ring_, Vector()) / na
        rows.append([c + (p - c) * k for p in ring_])
    L._shade(add(loft(rows, "Nucli", mat)), 60.0)


def big_horn(path, r0, r1=0.03, n=8, mats=(BONE,), segs=10, tip=HORN, seam=IRON):
    """Banya gegant de virolles soldades: cada tram entra dins de l'anterior."""
    surf = tube_surf(path, [r0 + (r1 - r0) * (i / 10) ** 1.25 for i in range(11)])
    for i in range(n):
        a, b = i / n, (i + 1) / n + (0.02 if i < n - 1 else 0.0)
        mat = tip if i >= n - 2 and tip else mats[i % len(mats)]
        rows = []
        for t, k in ((a, 1.05), (a + (b - a) * 0.5, 1.01), (b, 0.97)):
            c = sum((surf(t, tau * j / segs) for j in range(segs)), Vector()) / segs
            rows.append([c + (surf(t, tau * j / segs) - c) * k for j in range(segs)])
        L._shade(add(loft(rows, "Virolla", mat)), 40.0)
        if seam and 0 < i:
            c = sum((surf(a, tau * j / segs) for j in range(segs)), Vector()) / segs
            r = (surf(a, 0) - c).length
            d = sum((surf(a + 0.02, tau * j / segs) for j in range(segs)), Vector()) / segs - c
            lash(c, d, r * 1.08, max(0.04, r * 0.35), seam)


# --- Cotxes i rodes -----------------------------------------------------------------

def _eye(x, y, z, r, lit):
    """Far amb cèrcol, molt lleuger."""
    turn([(0, -0.04), (r * 1.15, -0.04), (r * 1.15, 0.012), (r * 0.92, 0.012), (r * 0.86, -0.012), (0, -0.012)], "MAT_KcMetalGrey", (x, y, z), (pi / 2, 0, 0), 10)
    turn([(0, -0.02), (r * 0.88, -0.02), (r * 0.6, 0.014), (0, 0.022)], "MAT_CarLens" if lit else DARK, (x, y, z), (pi / 2, 0, 0), 10)


def _fender(y, z, droop, mat="MAT_KcMetalGrey"):
    """Para-xocs guerxat de cotxe."""
    q = -1 if y < 0 else 1
    rows = []
    for x, d in ((-0.86, 0.30), (-0.84, 0.07), (-0.60, 0.0), (0.0, -0.03), (0.60, 0.0), (0.84, 0.07), (0.86, 0.30)):
        c = Vector((x, y - q * d, z + droop * x))
        e = Vector((x * 0.5, q * (1.2 - abs(x)), 0)).normalized()
        rows.append([c + e * a + Vector((0, 0, b)) for a, b in ((-0.02, -0.055), (0.03, -0.045), (0.035, 0.04), (-0.02, 0.055))])
    add(loft(rows, "ParaXocs", mat))


def wreck(loc=(0, 0, 0), rot=(0, 0, 0), mat=PAINT, seed=0, roof=1.0, wheels="t.rt", s=1.0, full=True, bonnet=True):
    """Cotxe desballestat (4,1 × 1,7 m, davant a -Y, base a z = 0,13). `roof` 0..1 és quant de sostre queda dret.

    `wheels`: per roda (davant esquerra, davant dreta, darrere esquerra, darrere dreta), 't' pneumàtic, 'r' llanda o '.' res.
    """
    rng = Random(seed)
    ph = Vector((seed * 5.3, 1.7, 0))
    with group(loc, rot, s):
        rows = []
        for y, w, z0, z1 in ((-2.06, .68, .28, .60), (-2.0, .77, .18, .68), (-1.75, .80, .15, .74), (-1.3, .82, .14, .80), (-0.95, .82, .13, .85), (-0.45, .83, .13, .89),
                             (0.2, .83, .13, .90), (0.8, .83, .13, .90), (1.3, .82, .14, .87), (1.75, .80, .16, .83), (2.0, .76, .20, .78), (2.06, .68, .30, .70)):
            half = [(w * 0.5, z0), (w - 0.05, z0 + 0.01), (w, z0 + 0.10), (w + 0.018, (z0 + z1) / 2 + 0.06), (w - 0.005, z1 - 0.10), (w - 0.06, z1 - 0.01), (w * 0.5, z1 + 0.03)]
            ring_ = [Vector((x, y, z)) for x, z in half] + [Vector((-x, y, z)) for x, z in reversed(half)]
            rows.append([p + noise.noise_vector(p * 1.5 + ph) * 0.06 for p in ring_])
        L._shade(add(loft(rows, "Carrosseria", mat)), 30.0)
        zr = 0.92 + 0.46 * roof
        sx, sy = rng.uniform(-0.12, 0.12) * (1.3 - roof), rng.uniform(-0.05, 0.15)
        box((1.36, 1.9, 0.05), (0, 0.16, 0.925), DARK, 0.0)
        if roof > 0.12:
            for q in (-1, 1):
                for a, b in (((0.74, -0.93), (0.58, -0.32)), ((0.76, 0.22), (0.62, 0.24)), ((0.73, 1.22), (0.57, 0.80))):
                    add(bar3((q * a[0], a[1], 0.84), (q * b[0] + sx, b[1] + sy, zr), 0.055, 0.075, mat, 0.0))
            for x in (-0.36, 0.36):
                box((0.44, 0.11, 0.42 * roof), (x, 0.30, 0.92 + 0.19 * roof), "MAT_CarSeat", 0.02, (-0.2, 0, 0))
        sheet(lambda u, v: Vector(((u - 0.5) * 1.30 + sx, -0.40 + 1.28 * v + sy, zr - 0.05 * (2 * u - 1) ** 2 + 0.02 - (0.16 * (1.2 - roof)) * sin(pi * u) * sin(pi * v)))
              + noise.noise_vector(Vector((u * 2, v * 2, seed))) * 0.05, 6, 5, 0.02, mat, 35.0)
        if bonnet:
            tilt = rng.uniform(0.02, 0.10)
            scrap(1.30, 1.05, (0, -1.42, 0.83 + tilt * 0.4), mat, (-pi / 2 - 0.08 + tilt, 0, 0), seed + 2, 0.04, 0.02, 5, 4, 0.014)
        box((1.30, 0.16, 0.17), (0, -1.99, 0.50), DARK, 0.0)
        for i in range(4):
            box((0.78, 0.02, 0.014), (0, -2.09, 0.445 + 0.037 * i), RAIL, 0.0)
        for q in (-1, 1):
            _eye(q * 0.56, -2.02, 0.51, 0.095, rng.random() < 0.5)
            box((0.16, 0.06, 0.11), (q * 0.58, 2.04, 0.60), RED, 0.0)
            for y in (-0.86, 0.16, 1.04):
                box((0.09, 0.014, 0.62), (q * 0.812, y, 0.50), DARK, 0.0)
            for i, y in enumerate((-1.30, 1.28)):
                kind = wheels[(0 if q < 0 else 1) + 2 * i]
                cyl(0.36, 0.14, (q * 0.79, y, 0.24), DARK, (0, pi / 2, 0), 12)
                if full:
                    lip(q * 0.845, y, 0.24, 0.36, mat, -14, 194)
                if kind == "t":
                    A.tyre((q * 0.80, y, 0.20), (0, pi / 2, 0), 0.31, 0.20)
                if kind in "tr":
                    turn([(0, 0.05), (0.06, 0.05), (0.08, 0.02), (0.15, 0.0), (0.19, 0.08), (0.20, 0.08), (0.20, -0.08), (0, -0.08)], RUST, (q * 0.80, y, 0.20), (0, q * pi / 2, 0), 10)
        for q in (-1, 1):
            box((0.09, 0.30, 0.09), (q * 0.45, -2.0, 0.33), RUST, 0.0)
        _fender(-2.12, 0.30, rng.uniform(-0.07, 0.07))
        if full:
            for q in (-1, 1):
                box((0.09, 0.36, 0.09), (q * 0.45, 1.97, 0.35), RUST, 0.0)
            _fender(2.07, 0.33, rng.uniform(-0.1, 0.1))


def rim_bowl(loc, r=0.30, mat=RUST):
    """Llanda girada que fa de braser."""
    turn([(0, 0.02), (r * 0.55, 0), (r * 0.62, r * 0.22), (r * 0.92, r * 0.36), (r, r * 0.55), (r * 0.94, r * 0.55), (r * 0.80, r * 0.42), (0, r * 0.36)], mat, loc, segs=14)


def big_tyre(loc, r, w, segs=24, rot=(0, pi / 2, 0)):
    """Pneumàtic rodó de debò i amb solcs, per a les rodes que es veuen de prop."""
    turn([(r * 0.60, -w * 0.34), (r * 0.66, -w * 0.5), (r * 0.90, -w * 0.52), (r * 0.985, -w * 0.38), (r, -w * 0.12), (r * 0.965, -w * 0.09), (r * 0.965, w * 0.09), (r, w * 0.12), (r * 0.985, w * 0.38),
          (r * 0.90, w * 0.52), (r * 0.66, w * 0.5), (r * 0.60, w * 0.34), (r * 0.72, 0), (r * 0.60, -w * 0.34)], RUBBER, loc, rot, segs, 35)


def spoked(x, y, z, r, n=10, mat=RAIL, t=0.012):
    """Llanda de radis, amb boixa; l'eix va en X."""
    ring(r, r * 0.07, (x, y, z), mat, (0, pi / 2, 0), 24, 5)
    for i in range(n):
        a = tau * i / n
        s_ = 0.05 * (-1) ** i
        bar((x + s_, y + 0.03 * cos(a + 0.5), z + 0.03 * sin(a + 0.5)), (x, y + r * cos(a), z + r * sin(a)), t, t, mat, 0)
    cyl(r * 0.20, 0.14, (x, y, z), CAST, (0, pi / 2, 0), 10)


def surface(obj):
    """Alçada real d'un objecte ja fet: retorna `z(x, y)`."""
    from mathutils.bvhtree import BVHTree
    me, m = obj.data, obj.matrix_basis
    tree = BVHTree.FromPolygons([m @ v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])

    def fn(x, y):
        hit = tree.ray_cast(Vector((x, y, 50.0)), Vector((0, 0, -1)))[0]
        return hit.z if hit else 0.0
    return fn


def rim_wheel(x, y, z, r, q, mat=RUST):
    """Llanda d'acer vista de cara, per a una roda a la banda `q` (-1 o 1)."""
    turn([(0, 0.02), (r * 0.28, 0.02), (r * 0.36, -0.01), (r * 0.72, -0.03), (r * 0.92, 0.03), (r * 1.02, 0.04), (r * 1.02, -0.06), (0, -0.06)], mat, (x, y, z), (0, q * pi / 2, 0), 12)


def fire_bowl(x, y, z, r=0.32, h=0.6, seed=0, mat=RUST, light=True, n=7):
    rim_bowl((x, y, z), r, mat)
    rng = Random(seed)
    for i in range(4):
        a = tau * i / 4 + rng.random()
        spike((x - r * 0.5 * cos(a), y - r * 0.5 * sin(a), z + r * 0.36), (x + r * 0.7 * cos(a), y + r * 0.7 * sin(a), z + r * 0.8), r * 0.12, DARK, 0.05, 5)
    flames(x, y, z + r * 0.40, r * 0.8, h, n, seed, light)


def torch(x, y, z, h=1.6, lean=(0.0, 0.0), seed=0, light=True, mat=RUST):
    """Torxa clavada: tub, cistella de barres i foc."""
    p = Vector((x + lean[0], y + lean[1], z + h))
    pipe([(x, y, z), p], 0.028, mat, 0.0, 6)
    turn([(0, 0), (0.05, 0), (0.12, 0.12), (0.13, 0.20), (0.11, 0.20), (0, 0.10)], CAST, p, segs=8)
    flames(p.x, p.y, p.z + 0.10, 0.12, 0.42, 5, seed, light)


# --- Marques i trofeus -----------------------------------------------------------------

def bull_skull(loc, s=1.0, yaw=0.0, span=1.0, mat=BONE, horns=HORN, paint=None, tilt=0.0):
    """Crani de toro de la Horda: com el de `ciutats_parts` però amb conques, celles i os nasal esculpits.

    `paint` hi afegeix una creu pintada al front; `tilt` > 0 el fa mirar avall.
    """
    table = ((-0.15, 0.10, 0.05), (-0.12, 0.17, 0.10), (-0.04, 0.205, 0.135), (0.03, 0.245, 0.150), (0.09, 0.250, 0.150), (0.15, 0.205, 0.145), (0.22, 0.155, 0.130), (0.30, 0.118, 0.112),
             (0.38, 0.098, 0.095), (0.45, 0.106, 0.080), (0.52, 0.098, 0.060), (0.57, 0.060, 0.035))
    n = 20
    with group(loc, (tilt, 0, yaw), s):
        rows = []
        for t, w, d in table:
            ring_ = []
            for j in range(n):
                a = tau * j / n
                c, k = cos(a), sin(a)
                x = w * abs(c) ** 0.8 * (1 if c > 0 else -1)
                y = -d * abs(k) ** 0.75 * (1 if k > 0 else -0.35)
                if k > 0:
                    y += 0.018 * max(0.0, 1 - abs(x) / 0.05) * (0.0 < t < 0.40)         # solc del mig
                    e = ((abs(x) - 0.170) / 0.065) ** 2 + ((t - 0.085) / 0.062) ** 2
                    y += 0.085 * max(0.0, 1 - e)                                          # conques
                    y -= 0.022 * max(0.0, 1 - ((abs(x) - 0.15) / 0.09) ** 2 - ((t - 0.0) / 0.05) ** 2)   # celles
                ring_.append((x, y, -t))
            rows.append(ring_)
        L._shade(add(loft(rows, "Crani", mat)), 42.0)
        for q in (-1, 1):
            ball(0.050, (q * 0.172, -0.060, -0.085), DARK, (0.95, 0.55, 1.05), 8)
            add(loft([[(q * x, y, -t) for x, t in ((0.012, 0.36), (0.050, 0.43), (0.046, 0.51), (0.012, 0.50))] for y in (-0.04, -0.101)], "Narius", DARK))
            turn([(0.060, 0), (0.074, 0.01), (0.070, 0.05), (0.060, 0.055)], mat, (q * 0.175, -0.045, 0.045), (0, q * 1.35, 0), 9)
            horn((q * 0.17, -0.045, 0.045), (q * 0.64 * span, -0.17, 0.44), 0.062, (q * 0.17 * span, 0, -0.11), horns)
        if paint:
            for a, b in (((0, 0.10), (0, -0.30)), ((-0.10, -0.015), (0.10, -0.015))):
                add(bar3((a[0], -0.135, a[1]), (b[0], -0.128, b[1]), 0.036, 0.034, paint, 0.0))


def strip(face, pts, widths, o0, o1, mat):
    """Cinta plana d'ample variable sobre una façana: `pts` [(u, z)]."""
    pts = [Vector(p) for p in pts]
    rings = []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        q = Vector((-d.y, d.x)) * widths[i] / 2
        rings.append([place(face, *c) for c in ((p.x + q.x, o0, p.y + q.y), (p.x + q.x, o1, p.y + q.y), (p.x - q.x, o1, p.y - q.y), (p.x - q.x, o0, p.y - q.y))])
    return add(loft(rings, "Cinta", mat))


def bull_mark(face, u, o, z, s=1.0, mat=RED, depth=0.006, back=0.05):
    """Cap de toro pintat a brotxa, la marca de la Horda (1 m de banya a banya amb `s` = 1)."""
    head = [(-0.17, 0.12), (-0.13, -0.10), (-0.075, -0.34), (0.075, -0.34), (0.13, -0.10), (0.17, 0.12)]
    add(flat(face, [(u + a * s, z + b * s) for a, b in head], o - back, o + depth, mat, "Marca"))
    for q in (-1, 1):
        strip(face, [(u + q * a * s, z + b * s) for a, b in ((0.05, 0.15), (0.22, 0.13), (0.38, 0.20), (0.46, 0.34), (0.44, 0.52))], [k * s for k in (0.10, 0.12, 0.10, 0.065, 0.012)], o - back, o + depth * 1.3, mat)
        strip(face, [(u + q * a * s, z + b * s) for a, b in ((0.14, 0.02), (0.30, -0.06))], [0.08 * s, 0.02 * s], o - back, o + depth * 0.8, mat)


def daub(face, pts, w, o, mat=RED, depth=0.006):
    """Brotxada: comença ampla i acaba prima."""
    n = len(pts) - 1
    strip(face, pts, [w * (0.75 if i == 0 else 1.0 - 0.8 * (i / n) ** 3) for i in range(n + 1)], o - 0.05, o + depth, mat)


def number_plate(loc, rot=(0, 0, 0), s=1.0, seed=0, mat=WHITE):
    """Matrícula sense text llegible: banda de color i traços."""
    rng = Random(seed)
    with group(loc, rot, s):
        box((0.46, 0.012, 0.11), (0, 0, 0), mat, 0.0)
        box((0.045, 0.016, 0.106), (-0.206, 0, 0), "MAT_KcSignBlue", 0.0)
        for i in range(6):
            x, a = -0.14 + 0.062 * i + (0.02 if i > 3 else 0), rng.choice((-1, 1))
            pts = [(0.018, 0.035), (0.018, -0.035), (-0.018, -0.035), (-0.018, -0.018), (0.004, -0.018), (0.004, 0.035)]
            add(flat("s", [(x + a * u, a * z) for u, z in pts], 0.004, 0.0085, SOOT, "Traç"))


def helmet(loc, kind=0, mat=SOOT, rot=(0, 0, 0), s=1.0):
    """Casc guanyat en combat. `kind`: 0 militar, 1 d'obra, 2 integral de moto."""
    with group(loc, rot, s):
        if kind == 2:
            ball(0.15, (0, 0, 0.14), mat, (0.92, 1.08, 1.0), 12)
            box((0.20, 0.10, 0.085), (0, -0.125, 0.15), DARK, 0.02)
            box((0.17, 0.06, 0.05), (0, -0.140, 0.05), mat, 0.015)
        else:
            turn([(0.125, 0), (0.172 if kind == 0 else 0.150, -0.005), (0.150, 0.035), (0.140, 0.085), (0.112, 0.140), (0.06, 0.172), (0, 0.180)], mat, segs=11, angle=50)
            turn([(0, 0.02), (0.13, 0.02)], DARK, segs=8)
            if kind == 1:
                box((0.03, 0.24, 0.02), (0, 0, 0.172), mat, 0.008)
                box((0.20, 0.10, 0.012), (0, -0.165, 0.008), mat, 0.004, (0.15, 0, 0))


def sword(p, d, length=0.92, grip=CAPE, s=1.0, blade=RAIL, guard=GOLD, up=(0, 0, 1)):
    """Estoc de matador: `p` és la guarda i `d` cap on apunta la fulla."""
    p = Vector(p)
    d, side, top = _frame(d, up)
    rows = [[q + side * w + top * t for w, t in ((k, 0), (0, k * 0.28), (-k, 0), (0, -k * 0.28))] for q, k in ((p, 0.020 * s), (p + d * length * s * 0.86, 0.013 * s), (p + d * length * s, 0.001))]
    add(loft(rows, "Fulla", blade))
    add(bar3(p - side * 0.095 * s, p + side * 0.095 * s, 0.020 * s, 0.020 * s, guard, 0.0))
    add(bar3(p, p - d * 0.13 * s, 0.032 * s, 0.026 * s, grip, 0.0))
    ball(0.026 * s, p - d * 0.145 * s, guard, segs=6)


def banderilla(p, d, length=0.72, mats=(CAPE, WHITE), s=1.0):
    """Bastó amb serrells de paper; `p` és la punta d'arpó."""
    p = Vector(p)
    d, side, top = _frame(d)
    e = p + d * length * s
    add(bar3(p, p + d * 0.07 * s, 0.008 * s, 0.008 * s, RAIL, 0.0))
    add(bar3(p + d * 0.06 * s, e, 0.018 * s, 0.018 * s, PLANKS, 0.0))
    n = 6
    for i in range(n):
        c = p + d * s * (0.16 + (length - 0.22) * i / n)
        q = c + d * s * (length - 0.22) / n * 1.05
        rows = [[k + (side * cos(tau * j / 6 + i) + top * sin(tau * j / 6 + i)) * r * s for j in range(6)] for k, r in ((c, 0.036), (q, 0.016))]
        add(loft(rows, "Serrell", mats[i % len(mats)]))


# --- Ciris, teles i pells -----------------------------------------------------------------

def candle(x, y, z, r=0.03, h=0.25, lit=True, seed=0, lean=0.0):
    """Ciri amb la cera escorreguda."""
    rng = Random(seed)
    a = rng.random() * tau
    with group((x, y, z), (lean * cos(a), lean * sin(a), a)):
        turn([(0, -0.01), (r * 1.9, -0.01), (r * 1.6, 0.012), (r * 1.12, 0.04), (r, h * 0.5), (r * 1.06, h * 0.86), (r * 0.92, h), (0, h - 0.012)], WAX, segs=7 if r < 0.037 else 9, angle=60)
        for i in range(1 if r < 0.037 else 2):
            t = rng.random() * tau
            k = h * rng.uniform(0.35, 0.85)
            pipe([(r * 0.95 * cos(t), r * 0.95 * sin(t), h * 0.97), (r * 1.08 * cos(t), r * 1.08 * sin(t), h - k)], r * 0.24, WAX, 0.0, 4, 1, r * 0.38)
        if lit:
            f_ = 0.055 + r * 0.6
            rows = [[(w * cos(tau * j / 5), w * sin(tau * j / 5), h - 0.014 + f_ * t) for j in range(5)] for t, w in ((0, r * 0.12), (0.35, r * 0.42), (0.65, r * 0.26), (1.0, 0.001))]
            add(loft(rows, "Flama", CANDLE))


def candles(spots, seed=0, lit=0.8, r=(0.025, 0.05), h=(0.12, 0.40)):
    """Ciris a cada punt (x, y, z); els de darrere de la llista són més baixos."""
    rng = Random(seed)
    for i, (x, y, z) in enumerate(spots):
        k = 1.0 - 0.5 * i / max(1, len(spots))
        candle(x, y, z, rng.uniform(*r), (h[0] + (h[1] - h[0]) * rng.random()) * (0.6 + 0.4 * k), rng.random() < lit, seed * 31 + i, rng.uniform(0, 0.05))


def drips(face, u0, u1, o, z, drop, seed=0, mat=WAX, thick=0.035, lip_=0.06, step=0.05):
    """Cera que ha vessat per un cantell: dits de llargada desigual que pengen de `z`."""
    rng = Random(seed)
    n = max(6, int((u1 - u0) / step))
    fall, k = [], 0.4
    for i in range(n + 1):
        k = rng.random() ** 1.6 if i % 2 else k * 0.45
        fall.append(max(0.12, k) * drop)
    fall[0] = fall[-1] = drop * 0.08

    def fn(a, b):
        i = round(a * n)
        u = u0 + (u1 - u0) * a
        if b < 0.21:
            return place(face, u, o - lip_ * (1 - b * 5), z + 0.016)
        t = (b - 0.2) / 0.8
        return place(face, u, o + thick * (0.35 + 0.65 * sin(pi * min(1.0, t * 0.9 + 0.1))) * (1.0 if i % 2 else 0.35), z + 0.012 - fall[i] * t)
    return sheet(fn, n, 5, 0.02, mat, 70.0)


def pelt(loc, rot, w=1.0, h=1.4, mat=HIDE, seed=0, dent=0.05, fn_=None, spots=3):
    """Pell sencera amb les quatre potes, dreta i centrada; `fn_` la pot emmotllar a una superfície."""
    rng = Random(seed)
    nv, nu = 12, 6
    half = [0.10, 0.20, 0.50, 0.52, 0.34, 0.32, 0.33, 0.34, 0.36, 0.52, 0.46, 0.20, 0.06]
    half = [k * rng.uniform(0.88, 1.10) for k in half]

    def fn(u, v):
        k = half[round(v * nv)]
        x, z = (2 * u - 1) * k * w, (v - 0.5) * h
        z += (abs(2 * u - 1) ** 2) * 0.06 * h * (1 if v > 0.5 else -1) * (k > 0.4)
        y = dent * noise.noise(Vector((x * 3 + seed, z * 3, 0.3))) * 1.5
        return fn_(x, y, z) if fn_ else (x, y, z)
    obj = sheet(fn, nu, nv, 0.012, mat, 70.0)
    obj.location, obj.rotation_euler = loc, rot
    # Clapes fosques, com una pell de vaca; es veuen per les dues bandes
    for _ in range(spots):
        cu, cv, r = rng.uniform(0.25, 0.75), rng.uniform(0.2, 0.85), rng.uniform(0.10, 0.17)
        ph, k_ = rng.random() * tau, half[round(cv * nv)] * w

        def blot(u, v):
            a, q = u * tau, r * v * (1 + 0.3 * sin(3 * u * tau + ph) + 0.2 * sin(2 * u * tau))
            x, z = (2 * cu - 1) * k_ + q * h * 0.8 * cos(a), (cv - 0.5) * h + q * h * sin(a)
            lim = 0.97 * min(half[min(nv, max(0, int((z / h + 0.5) * nv) + e))] for e in (0, 1)) * w
            x = max(-lim, min(lim, x))
            y = dent * noise.noise(Vector((x * 3 + seed, z * 3, 0.3))) * 1.5
            return fn_(x, y, z) if fn_ else (x, y, z)
        obj = sheet(blot, 14, 2, 0.026, HIDE_DARK, 70.0)
        obj.location, obj.rotation_euler = loc, rot


def cloth_mark(fn, cu, cv, su, sv, mat=RED, thick=0.02):
    """La marca del toro pintada en una tela corba `fn(u, v)`; es veu per les dues bandes."""
    def at(x, z, d):
        u, v, e = cu + x * su, cv - z * sv, 0.01
        n = (Vector(fn(u + e, v)) - Vector(fn(u - e, v))).cross(Vector(fn(u, v + e)) - Vector(fn(u, v - e))).normalized()
        return Vector(fn(u, v)) + n * d

    def line(pts, widths, k=5):
        path, wide = catmull([Vector((*p, 0)) for p in pts], k), []
        for i in range(len(path)):
            q = i / k
            j = min(len(widths) - 2, int(q))
            wide.append(widths[j] + (widths[j + 1] - widths[j]) * (q - j))
        rows = []
        for i, p in enumerate(path):
            d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
            o = Vector((-d.y, d.x, 0)) * wide[i] / 2
            a, b = p + o, p - o
            rows.append([at(a.x, a.y, thick / 2), at(p.x, p.y, thick / 2), at(b.x, b.y, thick / 2), at(b.x, b.y, -thick / 2), at(p.x, p.y, -thick / 2), at(a.x, a.y, -thick / 2)])
        add(loft(rows, "Marca", mat))
    line([(0, 0.13), (0, 0.0), (0, -0.18), (0, -0.34)], [0.34, 0.28, 0.19, 0.14])
    for q in (-1, 1):
        line([(q * 0.10, 0.12), (q * 0.24, 0.13), (q * 0.38, 0.20), (q * 0.46, 0.34), (q * 0.44, 0.52)], [0.09, 0.12, 0.10, 0.065, 0.01])


def hang(top_, drop, mat, out=(0, -1, 0), folds=5, deep=0.07, seed=0, torn=0.12, flare=0.0, nv=8, thick=0.012):
    """Tela que penja d'una corba `top_` (llista de punts) amb plecs que s'obren cap avall."""
    rng = Random(seed)
    path = catmull([Vector(p) for p in top_], 6)
    n = max(16, folds * 6)
    ph, tear = rng.uniform(0, tau), [rng.random() ** 1.5 for _ in range(n + 1)]
    out = Vector(out)

    def fn(a, b):
        k = a * (len(path) - 1)
        i = min(len(path) - 2, int(k))
        p = path[i].lerp(path[i + 1], k - i)
        fall = drop(a) if callable(drop) else drop
        fall *= 1 - torn * tear[round(a * n)]
        w = deep * (0.25 + 0.75 * b) * sin(a * folds * tau + ph + 0.5 * sin(b * 3 + ph))
        return p + out * (w + flare * b * b) + Vector((0, 0, -fall * b))
    return sheet(fn, n, nv, thick, mat, 75.0)


def rock_heap(rng, spots, mats=("MAT_KcConcreteStained", "MAT_RuinBrick", ASH), size=(0.18, 0.42)):
    """Pedres i runa que falquen un pal: [(x, y, z)]."""
    for i, (x, y, z) in enumerate(spots):
        s = rng.uniform(*size)
        add(chunk(rng, (s, s * rng.uniform(0.6, 0.9), s * rng.uniform(0.45, 0.7)), mats[i % len(mats)], (x, y, z + s * 0.22), rough=0.05))


def ash_bed(x, y, r, h=0.06, mat=ASH, seed=0):
    heap = add(mound(r, h, mat, seed))
    heap.location = (x, y, 0.0)
    return heap


def ground_sheet(x0, x1, y0, y1, h=0.05, mat=SAND, seed=0, ragged_=("s",)):
    """Terra afegit (sorra, palla...) que encaixa amb el tram del costat; `ragged_` són els costats de vora irregular."""
    nx, ny = max(4, int((x1 - x0) / 0.4)), max(4, int((y1 - y0) / 0.4))

    def fn(u, v):
        x, y = x0 + (x1 - x0) * u, y0 + (y1 - y0) * v
        w = noise.noise(Vector((x * 1.3 + seed, y * 1.3, 2.1)))
        edge = 1.0
        if "s" in ragged_ and v < 0.5:
            y += 0.30 * w * (1 - 2 * v)
            edge = min(edge, v * 5)
        if "n" in ragged_ and v > 0.5:
            y += 0.30 * w * (2 * v - 1)
            edge = min(edge, (1 - v) * 5)
        for k, e in (("w", u), ("e", 1 - u)):
            if k in ragged_:
                x += (0.25 * w) * max(0.0, 1 - 3 * e) * (1 if k == "w" else -1)
                edge = min(edge, e * 5)
        flat_ = 0.0 if ("w" not in ragged_ and u in (0.0, 1.0)) else w
        return (x, y, -0.012 + (h + 0.6 * h * flat_) * max(0.0, min(1.0, edge)))
    return sheet(fn, nx, ny, 0.02, mat, 80.0)
