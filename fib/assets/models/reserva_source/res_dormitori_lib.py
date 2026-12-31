"""Ajudants del dormitori i del bany: tubs, volutes, roba penjada, mantes i peces ovalades."""
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import add, ball, box, cushion, cyl, pipe, sheet, turn
from pilot_car import catmull, loft, new_object


def nz(*q):
    return noise.noise(Vector(q))


def tube(pts, r, mat, segs=8, smooth=0, angle=60.0):
    """Tub sense colzes duplicats; `r` pot ser una llista (radi a cada punt)."""
    radii = list(r) if isinstance(r, (list, tuple)) else [r] * len(pts)
    path = [Vector(q) for q in pts]
    if smooth:
        path = catmull(path, smooth)
        radii = [q.x for q in catmull([Vector((k, 0, 0)) for k in radii], smooth)]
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
        rings.append([q + (side * cos(tau * j / segs) + up * sin(tau * j / segs)) * max(0.0006, radii[i]) for j in range(segs)])
    obj = loft(rings, "Tub", mat)
    L._shade(obj, angle)
    return add(obj)


def spiral(cx, cz, r, a0, turns, n=12, inner=0.2):
    out = []
    for i in range(n + 1):
        t = i / n
        a, k = a0 + tau * turns * t, r * (1 - (1 - inner) * t)
        out.append((cx + k * cos(a), cz + k * sin(a)))
    return out


def scroll(a, b, r, mat, y=0.0, kind="C", m=1, th=0.007, turns=1.15, segs=6, r2=None):
    """Voluta forjada entre `a` (dalt) i `b` (baix), al pla XZ; `m` = -1 la reflecteix respecte x = 0."""
    if kind == "C":
        top = spiral(a[0], a[1], r, pi, -turns)
    else:
        top = spiral(a[0], a[1], r, 0.0, turns)
    pts = list(reversed(top)) + spiral(b[0], b[1], r2 or r, pi, turns)
    tube([(m * x, y, z) for x, z in pts], th, mat, segs)


def arch(x0, x1, lo, hi, y, t, mat, n=24, r=0.006, angle=50.0):
    """Tauler vertical de contorn corbat: `lo(x)` i `hi(x)` en donen les vores."""
    rings = []
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        a, b, h = lo(x), hi(x), t / 2
        rings.append([(x, y - h, a + r), (x, y - h, b - r), (x, y - h + r, b), (x, y + h - r, b), (x, y + h, b - r), (x, y + h, a + r), (x, y + h - r, a), (x, y - h + r, a)])
    obj = loft(rings, "Tauler", mat)
    L._shade(obj, angle)
    return add(obj)


def oval(sections, mat, n=32, closed=False, angle=60.0):
    """Pisa i xapa: seccions (z, rx, davant, darrere[, potència[, cy]]) unides de baix a dalt.

    Amb `closed` l'última secció torna a la primera (anelles, seients, vores enrotllades).
    """
    bm, rows = bmesh.new(), []
    for s in sections:
        z, rx, yf, yb = s[:4]
        p = s[4] if len(s) > 4 else 2.0
        cy = s[5] if len(s) > 5 else 0.0
        row = []
        for j in range(n):
            a = tau * j / n
            c, q = cos(a), sin(a)
            x = rx * (1 if c >= 0 else -1) * abs(c) ** (2 / p)
            ry = (yb if q >= 0 else -yf) * abs(q) ** (2 / p)
            row.append(bm.verts.new((x, cy + ry, z)))
        rows.append(row)
    pairs = list(zip(rows, rows[1:])) + ([(rows[-1], rows[0])] if closed else [])
    for a, b in pairs:
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if not closed:
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1])
    obj = new_object(bm, "Oval", mat)
    L._shade(obj, angle)
    return add(obj)


def hoop(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=36, angle=45.0):
    """Peça tornejada de secció tancada: `turn` tapa els extrems i taparia els forats."""
    obj = oval([(z, max(r, 0.0008), max(r, 0.0008), max(r, 0.0008)) for r, z in profile], mat, segs, closed=True, angle=angle)
    obj.location, obj.rotation_euler = loc, rot
    return obj


def cover(w, y0, y1, top, drop, mat, seed=0, foot=0.0, thick=0.010, nu=26, nv=22, rumple=0.012, skew=0.0, left=None):
    """Manta o vànova sobre un matalàs de mitja amplada `w`: plana a dalt i amb caient als costats i als peus."""
    left = drop if left is None else left

    def fn(u, v):
        d = -(w + left) + (2 * w + left + drop) * u
        run = (y0 - y1) + foot
        e = v * run
        y = y0 - e + skew * d
        n = nz(d * 4 + seed, y * 3.4, 2.0)
        kx, ky = max(0.0, abs(d) - w), max(0.0, e - (y0 - y1))
        s = 1 if d > 0 else -1
        fold = 0.5 + 0.5 * sin(y * 23 + n * 4 + seed)
        fold_y = 0.5 + 0.5 * sin(d * 23 + n * 4 + seed)
        x = d if not kx else s * (w + 0.010 + 0.024 * min(1, kx * 7) * fold + 0.35 * min(kx, ky))
        if ky:
            y = y1 + skew * d - (0.010 + 0.024 * min(1, ky * 7) * fold_y + 0.35 * min(kx, ky))
        z = top - max(kx, ky) + rumple * n + rumple * 0.9 * max(0.0, nz(d * 6 + y * 5, y * 2.5, 9 + seed)) * (0 if kx or ky else 1)
        if not kx and not ky:
            z -= 0.010 * (abs(d) / w) ** 6
        return x, y, max(0.008, z)
    return sheet(fn, nu, nv, thick, mat)


def lay(path, w0, w1, mat, amp=0.014, seed=0, nu=26, nv=16, thick=0.007, axis="x", freq=26.0, wave=0.02, smooth=6, pinch=0.0):
    """Tela que segueix un camí (s, z) amb plecs al llarg; `w0`..`w1` és l'amplada en l'altre eix."""
    pts = catmull([Vector((a, b, 0)) for a, b in path], smooth)
    acc = [0.0]
    for a, b in zip(pts, pts[1:]):
        acc.append(acc[-1] + (b - a).length)

    def fn(u, v):
        s = u * acc[-1]
        i = 0
        while i < len(acc) - 2 and acc[i + 1] < s:
            i += 1
        t = (s - acc[i]) / max(1e-6, acc[i + 1] - acc[i])
        q = pts[i].lerp(pts[i + 1], t)
        d = (pts[i + 1] - pts[i]).normalized()
        g = w0 + (w1 - w0) * v
        n = nz(s * 3 + seed, g * 3, 5.0)
        off = amp * (0.5 + 0.5 * sin(g * freq + n * 4 + seed)) + amp * 0.6 * abs(nz(s * 7, g * 6, seed + 1.0))
        a, z = q.x - d.y * off, q.y + d.x * off
        mid = (w0 + w1) / 2
        g = mid + (g - mid) * (1 - pinch * sin(pi * u)) + wave * nz(s * 4, seed + 3.0, v)
        return (a, g, z) if axis == "x" else (g, a, z)
    return sheet(fn, nu, nv, thick, mat)


def drape(x0, x1, y, z, front, back, mat, seed=0, r=0.012, amp=0.012, nu=22, nv=12, thick=0.005, freq=30.0):
    """Tela a cavall d'una barra que va en X: cau `front` cap a -Y i `back` cap a +Y."""
    k = r + 0.006
    lay([(y - k - 0.004, z - front), (y - k - 0.002, z - front * 0.5), (y - k, z - 0.004), (y, z + k), (y + k, z - 0.004), (y + k + 0.002, z - back * 0.5), (y + k + 0.004, z - back)],
        x0, x1, mat, amp, seed, nu, nv, thick, "y", freq, 0.012, 4)


def heap(x, y, z, rx, ry, h, mat, seed=0, thick=0.006, nu=30, nv=9):
    """Roba feta un manyoc: cúpula baixa amb plecs irregulars."""
    def fn(u, v):
        a = tau * u
        k = 1 + 0.22 * nz(cos(a) * 1.6 + seed, sin(a) * 1.6, 3.0)
        ridge = abs(nz(cos(a) * v * 3 + seed, sin(a) * v * 3, 8.0))
        zz = h * (1 - v ** 2.4) * (0.80 + 0.55 * ridge) + 0.004 + thick
        return x + rx * v * k * cos(a), y + ry * v * k * sin(a), z + zz
    return sheet(fn, nu, nv, thick, mat, 80)


def folded(x, y, z, w, d, mats, h=0.028, seed=0):
    """Pila de roba plegada; torna l'alçada de dalt."""
    for i, m in enumerate(mats):
        k = nz(i * 1.7 + seed, 2.0, seed)
        cushion((w * (1 + 0.08 * k), d * (1 - 0.06 * k), h), (x + 0.012 * k, y - 0.01 * k, z + h * 0.5 + 0.0015), m, 0.10, (0, 0, 0.10 * k), h * 0.49, 0.002, 5, seed=i + seed)
        z += h * 0.98
    return z


def garment(w, h, mat, seed=0, flare=1.0, sleeves=0.0, thick=0.036, hanger=True, mat_h="MAT_FnPine", neck=0.05):
    """Peça de roba en un penjador, al pla XZ i penjant de z = 0 (la barra)."""
    top = -0.085
    rings, n = [], 21
    prof = [(0.0, neck / w * 2, 0.35), (0.018, 0.55, 0.65), (0.045, 0.92, 0.9), (0.10, 1.0, 1.0), (0.24, 0.93, 1.05), (0.42, 0.88, 1.0), (0.62, 0.92 * (0.5 + flare / 2), 1.1), (0.82, 0.97 * flare, 1.2), (1.0, 1.0 * flare, 1.2)]
    for t, kw, kt in prof:
        ring = []
        for j in range(n):
            a = tau * j / n
            fold = 1 + (0.34 * sin(a * 5 + seed) + 0.2 * sin(a * 9 + seed * 2)) * min(1, t * 1.6)
            ring.append((w / 2 * kw * cos(a), thick * kt * sin(a) * fold + 0.012 * nz(t * 3, seed, 1.0), top - h * t + 0.008 * sin(a * 3 + seed) * t))
        rings.append(ring)
    obj = loft(rings, "Roba", mat)
    L._shade(obj, 80)
    add(obj)
    if sleeves:
        for s in (-1, 1):
            k = nz(seed, s, 4.0) * 0.05
            tube([(s * w * 0.38, 0, top - 0.055), (s * w * 0.50, -0.004, top - 0.11), (s * (w * 0.535), 0.010 + k, top - 0.30), (s * (w * 0.52 + k * 0.3), -0.012 + k, top - sleeves)],
                 [0.036, 0.050, 0.040, 0.034], mat, 9, 2, 80)
    if hanger:
        tube([(-w * 0.40, 0, top - 0.040), (-w * 0.2, 0, top - 0.004), (0, 0, top + 0.010), (w * 0.2, 0, top - 0.004), (w * 0.40, 0, top - 0.040)], [0.008, 0.011, 0.012, 0.011, 0.008], mat_h, 6, 2)
        pipe([(0, 0, top + 0.008), (0, 0, -0.030), (0.020, 0, -0.016), (0.019, 0, 0.010), (0, 0, 0.015), (-0.017, 0, 0.008)], 0.0022, "MAT_FnSteel", 0.010, 5, 1)


def panel(w, h, t, mat, loc=(0, 0, 0), stile=0.07, field=None, mid=()):
    """Porta de plafons (marc, junta enfonsada i plafó en relleu), centrada a `loc`."""
    x, y, z = loc
    for s in (-1, 1):
        box((stile, t, h), (x + s * (w - stile) / 2, y, z), mat, 0.004)
    cuts = [-h / 2 + stile / 2] + [q for q in mid] + [h / 2 - stile / 2]
    for q in cuts:
        box((w - 2 * stile + 0.004, t - 0.002, stile), (x, y, z + q), mat, 0.004)
    for a, b in zip(cuts, cuts[1:]):
        hh = b - a - stile
        box((w - 2 * stile + 0.01, t * 0.35, hh + 0.01), (x, y + t * 0.12, z + (a + b) / 2), field or mat, 0.0)
        box((w - 2 * stile - 0.035, t * 0.72, hh - 0.035), (x, y - t * 0.03, z + (a + b) / 2), field or mat, min(0.012, t * 0.3), segs=2)


def drawer(x, y, z, w, h, d, mat, out=0.0, inner="MAT_FnPine", bead=0.004):
    """Calaix: front amb motllura al pla `y` i caixa real si surt (`out`)."""
    y -= out
    box((w, 0.020, h), (x, y, z), mat, bead)
    if h > 0.07:
        box((w - 0.040, 0.007, h - 0.040), (x, y - 0.0115, z), mat, 0.003)
    if out > 0.02:
        for s in (-1, 1):
            box((0.012, d, h - 0.035), (x + s * (w / 2 - 0.022), y + d / 2 + 0.006, z - 0.004), inner, 0.002)
        box((w - 0.05, 0.012, h - 0.045), (x, y + d, z - 0.008), inner, 0.002)
        box((w - 0.05, d, 0.008), (x, y + d / 2 + 0.004, z - h / 2 + 0.022), inner, 0.0)


def cabriole(x, y, h, mat, sx, sy, k=1.0):
    """Pota de cabra: genoll sortit, canya fina i peu arrodonit."""
    q = 0.7071
    pts = [(0.000, 1.0), (0.016, 0.80), (0.012, 0.58), (-0.004, 0.32), (0.002, 0.14), (0.020, 0.05), (0.022, 0.0)]
    rr = [0.034, 0.033, 0.024, 0.015, 0.014, 0.022, 0.018]
    tube([(x + sx * a * q * 1.5 * k, y + sy * a * q * 1.5 * k, b * h) for a, b in pts], [r * k for r in rr], mat, 10, 3)


def petal(x, z, ang, ln, w, y, mat, relief=0.35):
    """Fulla tallada en relleu sobre un tauler que mira cap a -Y."""
    c, s = cos(ang), sin(ang)
    tube([(x + c * ln * t, y - w * relief * sin(pi * min(1, t + 0.1)), z + s * ln * t) for t in (0.0, 0.25, 0.55, 0.85, 1.0)],
         [w * 0.35, w * 0.9, w, w * 0.5, 0.001], mat, 8, 2, 80)


def shoe(mat="MAT_FnLeather", sole="MAT_FnRubber", ln=0.28):
    """Sabata de cordons, amb la punta cap a -Y; volum buit fosc a la boca."""
    k = ln / 0.28
    rings = []
    for y, w, h, zb in ((0.130, 0.022, 0.070, 0.012), (0.120, 0.032, 0.082, 0.010), (0.080, 0.036, 0.085, 0.010), (0.035, 0.035, 0.088, 0.010), (0.000, 0.038, 0.072, 0.010), (-0.05, 0.046, 0.055, 0.010), (-0.10, 0.045, 0.045, 0.010), (-0.135, 0.030, 0.034, 0.011), (-0.148, 0.012, 0.022, 0.014)):
        rings.append([(k * w * cos(tau * j / 14), k * y, k * (max(zb, (zb + h) / 2 + (h - zb) / 2 * sin(tau * j / 14)))) for j in range(14)])
    obj = loft(rings, "Sabata", mat)
    L._shade(obj, 80)
    add(obj)
    oval([(0.0, 0.036 * k, 0.13 * k, 0.12 * k, 2.3), (0.011 * k, 0.042 * k, 0.147 * k, 0.130 * k, 2.3), (0.015 * k, 0.041 * k, 0.144 * k, 0.127 * k, 2.3)], sole, 18)
    box((0.056 * k, 0.062 * k, 0.018), (0, 0.092 * k, 0.0085), sole, 0.004)
    oval([(0.0855 * k, 0.020 * k, 0.035 * k, 0.036 * k, 2.0, 0.078 * k), (0.0895 * k, 0.022 * k, 0.037 * k, 0.038 * k, 2.0, 0.078 * k)], "MAT_FnShadow", 14)
    for i in range(3):
        tube([(-0.016 * k, k * (0.028 - 0.018 * i), k * (0.083 - 0.007 * i)), (0.016 * k, k * (0.022 - 0.018 * i), k * (0.083 - 0.007 * i))], 0.0022, "MAT_FnInk", 5)


_ = (ball, cyl, turn)
