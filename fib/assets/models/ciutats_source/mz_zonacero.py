"""M-Zero, Zona Cero: vora de cràter, terra vitrificat, torre fosa, façana amb ombres, bigues retorçades i túnel de metro obert."""
from mathutils import noise

from mz_parts import *  # noqa: F401,F403
from mz_parts import L, P

GLOW = "MAT_KcLampFire"


def lumps(x, y, k, seed):
    """Soroll suau entre -1 i 1, periòdic només per la llavor."""
    return max(-1.0, min(1.0, noise.noise(Vector((x * k + seed * 7.3, y * k - seed * 3.1, seed * 1.7))) * 1.6))


def bent(pts, h=0.34, w=0.22, mat=MELT, t=0.035, twist=0.0, steps=5, thin=1.0):
    """Biga en I que segueix una corba, amb torsió: tres làmines contínues. `thin` aprima la punta fosa."""
    path = catmull([Vector(p) for p in pts], steps)
    n = len(path)
    frames, up = [], None
    for i, p in enumerate(path):
        d = (path[min(n - 1, i + 1)] - path[max(0, i - 1)]).normalized()
        if up is None:
            up = Vector((0, 0, 1)) if abs(d.z) < 0.8 else Vector((0, 1, 0))
        side = d.cross(up).normalized()
        up = side.cross(d).normalized()
        a = twist * i / (n - 1)
        k = 1.0 + (thin - 1.0) * (i / (n - 1)) ** 2
        frames.append((p, (side * cos(a) + up * sin(a)) * k, (up * cos(a) - side * sin(a)) * k))
    for cu, cv, hu, hv in ((0, h / 2, w / 2, t / 2), (0, -h / 2, w / 2, t / 2), (0, 0, t / 2, h / 2)):
        obj = loft([[p + s * (cu + a * hu) + u * (cv + b * hv) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for p, s, u in frames], "Biga", mat)
        L._shade(obj, 35.0)
        add(obj)
    return path


def drip(x, y, z, r=0.10, h=0.5, mat=MELT):
    """Regalim de metall refredat que penja."""
    turn([(0, 0.05), (r, 0.04), (r * 0.55, -h * 0.35), (r * 0.28, -h * 0.7), (r * 0.42, -h * 0.88), (0, -h)], mat, (x, y, z), segs=7, angle=70)


def shard(rng, x, y, z, s, mat=CRATER):
    """Estella de vidre de cràter clavada al terra."""
    a, h = rng.uniform(0, tau), s * rng.uniform(1.2, 2.4)
    lean = Vector((cos(a), sin(a), 0)) * h * rng.uniform(0.15, 0.55)
    n = 5
    ring_ = [Vector((x + s * 0.42 * rng.uniform(0.7, 1.2) * cos(tau * i / n + a), y + s * 0.30 * rng.uniform(0.7, 1.2) * sin(tau * i / n + a), z - s * 0.25)) for i in range(n)]
    mid = [Vector((x, y, z)) + (p - Vector((x, y, p.z))) * 0.8 + lean * 0.55 + Vector((0, 0, h * 0.6)) for p in ring_]
    tip = [Vector((x, y, z + h)) + lean + (p - Vector((x, y, p.z))) * 0.12 for p in ring_]
    obj = loft([ring_, mid, tip], "Estella", mat)
    L._shade(obj, 12.0)
    return add(obj)


# --- Vora de cràter -----------------------------------------------------------------------------

@asset("MZ_BordeCrater", "Vora de cràter, tram", "natura", "madrid", budget=9000)
def borde_crater():
    """Tram de 22,5° d'un cràter de 24 m de radi: 16 trams tanquen el cercle. El centre és a y = +24, z = 0; per dins baixa com un talús i per fora fa pendent. 3,6 m d'alt."""
    R, half = 24.0, radians(11.25)

    def prof(q):
        """Alçada segons la distància radial q (negativa = dins del cràter)."""
        pts = ((-5.2, 0.0), (-4.2, 0.22), (-3.0, 0.75), (-1.9, 1.75), (-1.0, 2.75), (-0.35, 3.20), (0.3, 3.15), (1.2, 2.55), (2.6, 1.55), (4.2, 0.60), (5.6, 0.0))
        for (a, za), (b, zb) in zip(pts, pts[1:]):
            if q <= b:
                t = (q - a) / (b - a)
                return za + (zb - za) * (t * t * (3 - 2 * t) * 0.4 + t * 0.6)
        return 0.0

    def ground(u, v, lift=0.0):
        a = (u - 0.5) * 2 * half
        q = -5.2 + 10.8 * v
        edge = min(1.0, min(u, 1 - u) * 5) ** 0.8          # els extrems casen amb el tram del costat
        fall = min(1.0, min(v, 1 - v) * 7)
        z = prof(q) + edge * fall * (0.42 * lumps(a * R, q, 0.45, 1) + 0.16 * lumps(a * R, q, 1.5, 2))
        r = R + q + edge * fall * 0.3 * lumps(a * R, q, 0.6, 3)
        return Vector((r * sin(a), R - r * cos(a), max(0.0, z) + lift))
    # Tres franges: vidre fos per dins, formigó i terra a dalt, cendra per fora
    def cut(c, u):
        return c if c in (0.0, 1.0) else c + 0.035 * min(1.0, min(u, 1 - u) * 6) * lumps(u * 9, c * 5, 1.0, 4)
    for a, b, mat, nv in ((0.0, 0.40, CRATER, 14), (0.40, 0.58, SMOKED, 7), (0.58, 0.80, ASH, 8), (0.80, 1.0, "MAT_KcEarth", 6)):
        obj = sheet(lambda u, v, a=a, b=b: ground(u, cut(a, u) + (cut(b, u) - cut(a, u)) * v), 28, nv, 0.06, mat)
        L._shade(obj, 28.0 if mat == CRATER else 50.0)
    for u in (0.001, 0.999):                 # els extrems, tapats: es veuen si el tram queda sol
        line = [ground(u, k / 22) for k in range(23)]
        d = Vector((0.05 if u < 0.5 else -0.05, 0, 0))
        add(loft([[p - Vector((0, 0, 0.02)), Vector((p.x, p.y, -0.02)), Vector((p.x, p.y, -0.02)) + d, p - Vector((0, 0, 0.02)) + d] for p in line], "Costat", SMOKED))
    rng = Random(7)
    # Costelles de vidre que regalimen cap a dins
    for i in range(9):
        u = 0.06 + 0.11 * i + rng.uniform(-0.02, 0.02)
        path = [ground(u + 0.012 * sin(k * 1.3 + i), 0.44 - 0.07 * k, 0.04) for k in range(rng.randint(4, 6))]
        add(tube(path, 0.20, CRATER, 2, 7, 0.10))
    for i in range(16):
        u, v = rng.uniform(0.05, 0.95), rng.choice((rng.uniform(0.03, 0.2), rng.uniform(0.36, 0.5)))
        p = ground(u, v)
        shard(rng, p.x, p.y, p.z, rng.uniform(0.22, 0.55))
    # Capes de carrer trencat a la cresta: asfalt, llambordes i lloses drettes
    for i in range(12):
        u = 0.05 + 0.082 * i
        p = ground(u, rng.uniform(0.44, 0.56), 0.02)
        s = rng.uniform(0.8, 1.7)
        a = (u - 0.5) * 2 * half
        add(L.box((s, s * rng.uniform(0.6, 0.9), 0.20), p + Vector((0, 0, 0.10)), (rng.uniform(0.15, 1.15), rng.uniform(-0.4, 0.4), a + rng.uniform(-0.8, 0.8)), mat_name=(ASPHALT, CEMENT, GRANITE)[i % 3], bevel=0.0))
        if i % 3 == 1:
            for k in range(3):
                pipe([p + Vector((0.2 * k - 0.2, -0.05, 0.06)), p + Vector((0.2 * k - 0.25, 0.75, 0.65)), p + Vector((0.2 * k - 0.1, 0.95 + 0.1 * k, 0.5))], 0.018, RUST, 0.0, 4)
    p = ground(0.70, 0.50)
    bent([p + Vector((-0.6, -1.2, -0.7)), p + Vector((-0.2, 0.0, 0.9)), p + Vector((0.6, 1.4, 1.5)), p + Vector((1.7, 2.2, 0.9))], 0.32, 0.2, twist=0.7, steps=4)
    p = ground(0.22, 0.55)
    turn([(0.50, 0), (0.50, 1.5), (0.40, 1.5), (0.40, 0)], CEMENT, p + Vector((0, 0.5, 0.05)), (-1.15, 0, 0.2), 12)
    for i in range(30):
        u, v = rng.uniform(0.04, 0.96), 0.60 + 0.36 * rng.random() ** 1.5
        p, s = ground(u, v), rng.uniform(0.15, 0.62)
        add(L.box((s, s * 0.8, s * 0.6), p + Vector((0, 0, s * 0.12)), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.uniform(0, 3)), mat_name=(CEMENT, RUIN, SMOKED)[i % 3], bevel=0.0))
    # Col·lisió per esglaons que es poden pujar per fora fins a la cresta
    for k in range(7):
        a = -half + 2 * half * (k + 0.5) / 7
        for q0, q1 in ((-3.6, -2.4), (-2.4, -1.4), (-1.4, -0.6), (-0.6, 0.6), (0.6, 1.5), (1.5, 2.4), (2.4, 3.3), (3.3, 4.4)):
            r, zz = R + (q0 + q1) / 2, prof((q0 + q1) / 2)
            if zz > 0.3:
                solid((2 * half * r / 7 + 0.1, q1 - q0, zz), (r * sin(a), R - r * cos(a), zz / 2), degrees(a))


@asset("MZ_SueloVitrificado", "Terra vitrificat, mòdul", "natura", "madrid", budget=7000)
def suelo_vitrificado():
    """Mòdul de 8 × 8 m que casa pels quatre costats (vores a z = 0,04): asfalt fos amb ones, esquerdes, bombolles rebentades i restes incrustades."""
    def h(x, y):
        e = min(1.0, max(0.0, min(4 - abs(x), 4 - abs(y)) / 1.3))
        e = e * e * (3 - 2 * e)
        r = (x * x + (y - 0.4) ** 2) ** 0.5
        ripple = 0.055 * sin(r * 4.2 - 0.9 * lumps(x, y, 0.5, 5) * 3) * max(0.0, 1 - r / 5)
        return 0.04 + e * (0.10 + 0.13 * lumps(x, y, 0.42, 8) + 0.05 * lumps(x, y, 1.6, 9) + ripple)
    bm = bmesh.new()
    n = 32
    vs = [[bm.verts.new((-4 + 8 * i / n, -4 + 8 * j / n, max(0.0, h(-4 + 8 * i / n, -4 + 8 * j / n)))) for i in range(n + 1)] for j in range(n + 1)]
    for j in range(n):
        for i in range(n):
            q = (vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i])
            if (i + j) % 2:
                bm.faces.new((q[0], q[1], q[2]))
                bm.faces.new((q[0], q[2], q[3]))
            else:
                bm.faces.new((q[0], q[1], q[3]))
                bm.faces.new((q[1], q[2], q[3]))
    obj = add(new_object(bm, "Vidre", CRATER))
    L._shade(obj, 40.0)
    f("s", 0, 0, 0.0, 7.98, 7.98, 0.03, ASPHALT, 0.0)
    solid((8, 8, 0.12), (0, 0, 0.02))
    rng = Random(3)
    # Bombolles rebentades
    for x, y, r in ((-2.1, 1.5, 0.55), (1.6, -1.9, 0.42), (2.4, 1.9, 0.70), (-1.2, -2.2, 0.34), (0.3, 2.7, 0.30)):
        z = h(x, y) - 0.05
        turn([(r * 1.7, -0.04), (r * 1.35, 0.03), (r * 1.1, 0.10), (r, 0.12), (r * 0.90, 0.09), (r * 0.80, -0.01), (0, -0.03)], CRATER, (x, y, z + 0.03), (rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), 0), 14, angle=70)
    # Esquerdes que brillen encara amb un to càlid al fons (dues, curtes) i esquerdes fosques
    def crack(x, y, a, l, w, mat):
        p, pts = Vector((x, y)), []
        for _ in range(int(l / 0.3)):
            pts.append(p.copy())
            a += rng.uniform(-0.5, 0.5)
            p += Vector((cos(a), sin(a))) * 0.3
        rows = []
        for i, q in enumerate(pts):
            d = (pts[min(len(pts) - 1, i + 1)] - pts[max(0, i - 1)]).normalized()
            s = Vector((-d.y, d.x)) * w * (0.25 + sin(pi * (i + 0.3) / len(pts)))
            rows.append([(q.x - s.x, q.y - s.y, h(*(q - s)) + 0.007), (q.x + s.x, q.y + s.y, h(*(q + s)) + 0.007), (q.x, q.y, h(*q) - 0.03)])
        add(loft(rows, "Esquerda", mat))
    for x, y, a, l, m in ((-3.0, -0.6, 0.3, 3.0, DARK), (0.6, -0.4, 1.2, 2.7, DARK), (0.4, -0.3, -0.9, 2.4, DARK), (-0.4, 0.5, 2.5, 2.1, DARK), (2.2, -0.2, 0.2, 1.5, DARK)):
        crack(x, y, a, l, 0.035, m)
    # Restes atrapades: un fanal ajagut, un volant, una roda i claus d'acer
    add(tube([(-3.1, -3.0, 0.16), (-1.6, -3.1, 0.20), (-0.2, -2.8, 0.18), (0.6, -2.6, 0.10)], 0.07, MELT, 4, 8))
    ring(0.20, 0.022, (1.1, 0.9, h(1.1, 0.9) + 0.05), DARK, (0.4, 0.2, 0), 14, 5)
    ring(0.27, 0.095, (-3.0, 2.9, h(-3.0, 2.9) + 0.03), "MAT_RubberTire", (0.25, 0.1, 0), 16, 7)
    for i in range(9):
        x, y = rng.uniform(-3.3, 3.3), rng.uniform(-3.3, 3.3)
        shard(rng, x, y, h(x, y), rng.uniform(0.12, 0.30))
    for i in range(5):
        x, y = rng.uniform(-3, 3), rng.uniform(-3, 3)
        ash_bed(x, y, rng.uniform(0.35, 0.8), 0.03 + max(0.0, h(x, y)) + 0.03, ASH, i)


# --- Torre fosa -----------------------------------------------------------------------------------------

@asset("MZ_TorreFundida", "Esquelet de torre fosa", "ruina", "madrid", budget=22000)
def torre_fundida():
    """Esquelet d'acer de 12 × 9 m i 27 m d'alt que s'ha doblegat cap a +X amb la calor: pilars tous, forjats que pengen i regalims de metall."""
    fl, n = 3.4, 8
    xs, ys = (-5.5, -1.85, 1.85, 5.5), (-4.0, 0.0, 4.0)
    rng = Random(31)

    def sway(x, y, z):
        """Deformació global: es doblega cap a +X i s'enfonsa per la banda fosa."""
        t = z / (fl * n)
        side = (x + 5.5) / 11
        return Vector((x + 4.6 * t ** 2.3 + 0.35 * sin(z * 0.45 + y), y + 0.7 * sin(t * 3.1) * t + 0.12 * sin(z * 0.9 + x), z - (0.5 + 3.4 * side ** 1.6) * t ** 1.7))
    top = {}
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            full = n if i in (0, 1) else (6 if i == 2 else 5)
            full -= (j == 0 and i > 0)
            top[i, j] = full
            zs = [fl * full * k / (full * 2) for k in range(full * 2 + 1)]
            pts = [sway(x, y, z) for z in zs]
            if full < n:                     # la punta fosa es vincla cap avall
                p = pts[-1]
                pts += [p + Vector((0.55, rng.uniform(-0.3, 0.3), 0.45)), p + Vector((1.25, rng.uniform(-0.5, 0.5), 0.15)), p + Vector((1.6, rng.uniform(-0.6, 0.6), -0.8))]
            bent(pts, 0.42, 0.34, MELT, 0.05, twist=rng.uniform(-0.5, 0.5), steps=1, thin=0.45 if full < n else 0.8)
            solid((0.6, 0.6, fl * 2.5), (*sway(x, y, fl)[:2], fl * 1.25))
            f("s", x, -y, 0.12, 1.0, 1.0, 0.36, CEMENT, 0.02)
    # Jàsseres que s'esllangueixen entre pilars
    for k in range(1, n + 1):
        z = fl * k
        for (i0, j0), (i1, j1) in [((i, j), (i + 1, j)) for i in range(3) for j in range(3)] + [((i, j), (i, j + 1)) for i in range(4) for j in range(2)]:
            if top[i0, j0] < k or top[i1, j1] < k:
                if min(top[i0, j0], top[i1, j1]) == k - 1 and top[i0, j0] >= k and rng.random() < 0.7:
                    a = sway(xs[i0], ys[j0], z)
                    bent([a, a + Vector((0.9, 0.1, -0.15)), a + Vector((1.8, 0.3, -0.9)), a + Vector((2.1, 0.35, -2.0))] if i1 > i0 else [a, a + Vector((0.1, 0.9, -0.1)), a + Vector((0.3, 1.7, -0.8)), a + Vector((0.3, 1.9, -1.7))], 0.28, 0.18, MELT, 0.035, rng.uniform(-0.6, 0.6), 2, 0.5)
                continue
            if rng.random() < 0.07:
                continue
            a, b = sway(xs[i0], ys[j0], z), sway(xs[i1], ys[j1], z)
            m = a.lerp(b, 0.5) - Vector((0, 0, 0.10 + 0.35 * rng.random() * k / n))
            bent([a, m, b], 0.28, 0.18, MELT, 0.035, 0.0, 2 if j0 == j1 and k < 6 else 1)
    # Forjats: plaques de formigó que encara aguanten, vinclades com un drap
    for k, i, j, sag, rag in ((1, 0, 0, 0.12, 0), (1, 0, 1, 0.10, 0), (1, 1, 1, 0.16, 0), (1, 2, 0, 0.5, 1), (2, 0, 1, 0.18, 0), (2, 1, 0, 0.4, 1), (3, 0, 0, 0.3, 1), (3, 0, 1, 0.2, 0), (3, 1, 1, 0.5, 1), (4, 0, 1, 0.35, 0), (5, 0, 0, 0.7, 1), (5, 1, 1, 0.8, 1), (6, 0, 1, 0.45, 0), (7, 0, 1, 0.8, 1)):
        z = fl * k + 0.16
        x0, x1, y0, y1 = xs[i], xs[i + 1], ys[j], ys[j + 1]
        cut = [rng.uniform(0.55, 1.0) for _ in range(9)] if rag else [1.0] * 9

        def slab(u, v, z=z, x0=x0, x1=x1, y0=y0, y1=y1, cut=cut, sag=sag):
            v_ = v * cut[min(8, round(u * 8))] if j == 0 else 1 - (1 - v) * cut[min(8, round(u * 8))]
            p = sway(x0 + (x1 - x0) * u, y0 + (y1 - y0) * v_, z)
            p.z -= sag * sin(pi * u) * sin(pi * min(1, v_)) + (0.6 * sag * max(0, (v if j == 0 else 1 - v) - 0.7) if rag else 0)
            return p
        sheet(slab, 6, 4, 0.16, CEMENT, 30.0)
        if rag:
            for _ in range(5):
                u = rng.random()
                a = slab(u, 1.0 if j == 0 else 0.0)
                q = 1 if j == 0 else -1
                pipe([slab(u, 0.8 if j == 0 else 0.2), a + Vector((0, 0.1 * q, 0)), a + Vector((0, 0.35 * q, -0.05)), a + Vector((rng.uniform(-0.3, 0.3), 0.7 * q, -rng.uniform(0.4, 1.0)))], 0.024, RUST, 0.0, 4)
        if i == 0 and k in (1, 2):
            solid((x1 - x0, y1 - y0, 0.2), ((x0 + x1) / 2, (y0 + y1) / 2, z))
    # Regalims sota les jàsseres i bassals de metall al peu
    for _ in range(12):
        i, j, k = rng.randrange(1, 4), rng.randrange(3), rng.randint(2, 6)
        if top[i, j] >= k:
            p = sway(xs[i] + rng.uniform(-0.12, 0.12), ys[j], fl * k)
            drip(p.x, p.y, p.z, rng.uniform(0.09, 0.17), rng.uniform(0.5, 1.4))
    for x, y, r in ((5.9, -3.2, 1.5), (4.4, 1.0, 1.1), (6.6, 3.4, 1.3), (1.9, -3.8, 0.8)):
        turn([(0, 0.24), (r * 0.35, 0.22), (r * 0.75, 0.14), (r * 0.97, 0.06), (r, 0.0)], MELT, (x, y, 0.0), segs=15, angle=70)
    # Restes de façana cortina als pisos baixos de la banda freda
    for k in range(3):
        for j in range(2):
            a, b = sway(xs[0], ys[j], fl * k + 0.3), sway(xs[0], ys[j + 1], fl * k + 0.3)
            c, d = sway(xs[0], ys[j], fl * (k + 1) - 0.2), sway(xs[0], ys[j + 1], fl * (k + 1) - 0.2)
            o = Vector((-0.24, 0, 0))
            bars([[a.lerp(b, t) + o, c.lerp(d, t) + o] for t in (0.0, 0.25, 0.5, 0.75, 1.0)] + [[a.lerp(c, t) + o, b.lerp(d, t) + o] for t in (0.0, 0.4, 1.0)], 0.07, FRAME)
            for q in range(4):
                if rng.random() < 0.55 - 0.12 * k:
                    t0, t1 = q / 4 + 0.01, (q + 1) / 4 - 0.01
                    add(loft([[p + o + Vector((e, 0, 0)) for p in (a.lerp(b, t0), a.lerp(b, t1), c.lerp(d, t1), c.lerp(d, t0))] for e in (-0.015, 0.015)], "Vidre", "MAT_GlassDirty" if rng.random() < 0.7 else SHEET))
    debris(-1.0, -5.0, 2.2, 0.8, 5, 16, (CEMENT, SMOKED, MELT))
    debris(3.4, 5.2, 1.8, 0.6, 8, 12, (CEMENT, MELT, RUIN))


# --- Façana amb ombres --------------------------------------------------------------------------------------

@asset("MZ_FachadaSombras", "Façana ombrejada per l'explosió", "ruina", "madrid", budget=11000)
def fachada_sombras():
    """Pany de façana de 12 m d'ample i 9,6 m d'alt, tot fumat menys on hi havia algú o alguna cosa: silueta d'una família, un ciclista, un fanal i un arbre."""
    X, T = 6.0, 0.45
    # Trencat d'un sol costat: cau cap a l'oest amb una queixalada, no en dents iguals
    line = ((-6.0, -2.5), (-5.3, -2.3), (-4.9, -1.7), (-3.4, -1.75), (-3.1, -0.9), (-2.5, -1.1), (-2.2, -2.45), (-0.9, -2.5),
            (-0.6, -1.5), (0.3, -1.3), (0.5, -0.45), (2.3, -0.5), (2.6, 0.25), (4.7, 0.3), (4.9, 0.55), (6.0, 0.5))
    marks = [u for u, _ in line[1:-1]]

    def fn(u):
        for (ua, ha), (ub, hb) in zip(line, line[1:]):
            if u <= ub:
                return ha + (hb - ha) * max(0.0, (u - ua) / (ub - ua))
        return line[-1][1]

    holes = [rect_hole(-4.3, 0, 1.15, 2.5)] + [rect_hole(u, 4.6, 1.15, 2.1) for u in (-4.3, -1.45, 1.45, 4.3)] + [rect_hole(4.3, 1.0, 1.15, 1.75)]
    add(wall("s", -X, X, 0, 9.0, -T, 0, PALE, holes, fn, 0.0, marks))
    add(wall("s", -X + 0.02, X - 0.02, 0, 8.98, -T - 0.05, -T + 0.01, "MAT_KcStuccoRose", holes, lambda u: fn(u) - 0.02, 0.0, marks))
    boxes("s", [(u, 0.04, 0.35, w_, 0.14, 0.70) for u, w_ in ((-5.44, 1.12), (1.14, 9.70))], GRANITE)
    f("s", 0, 0.05, 3.85, 2 * X, 0.20, 0.22, PALE, 0.0)
    f("s", 0, 0.10, 4.02, 2 * X, 0.30, 0.12, GRANITE, 0.0)
    for u, z, w_, h_ in holes[1:]:
        boxes("s", [(u + q * 0.68, 0.03, z, 0.20, 0.12, h_ + 0.1) for q in (-1, 1)] + [(u, 0.05, z + h_ / 2 + 0.15, 1.75, 0.18, 0.24), (u, 0.07, z - h_ / 2 - 0.08, 1.6, 0.24, 0.14)], GRANITE)
    # Marcs cremats, una porta de xapa i reixes toves
    for i, (u, z, w_, h_) in enumerate(holes[1:]):
        bars([[place("s", u + q * 0.5, -0.3, z - h_ / 2), place("s", u + q * 0.5 + (0.12 if i == 1 else 0), -0.3 + (0.25 if i == 1 else 0), z + h_ / 2)] for q in (-1, 0, 1) if (i + q) % 4 != 3], 0.07, DARK)
    leaf("s", -4.3, -0.30, 0, 1.12, 2.45, SHEET, "xapa")
    anchor("door", (-4.3, 0, 0), 0, 1.1, 2.4)
    f("s", -4.3, -0.40, 1.25, 1.14, 0.06, 2.5, DARK, 0.0)
    # Siluetes clares: la paret neta on la llum no va arribar
    o0, o1 = -0.02, 0.012
    CLEAN, HALO = SMOKED, "MAT_KcLimestoneDark"

    def smooth(pts, n=3):
        q = catmull([Vector((u, z, 0)) for u, z in pts[-1:] + pts + pts[:2]], n)
        return [(p.x, p.y) for p in q[n:n + len(pts) * n]]

    def fat(pts, d):
        """Contorn engreixat `d` metres: la penombra."""
        out, m = [], len(pts)
        area = sum(pts[i][0] * pts[(i + 1) % m][1] - pts[(i + 1) % m][0] * pts[i][1] for i in range(m))
        for i in range(m):
            a, b = Vector(pts[i - 1]), Vector(pts[(i + 1) % m])
            t = (b - a).normalized() if (b - a).length > 1e-6 else Vector((1, 0))
            out.append((pts[i][0] + (t.y if area > 0 else -t.y) * d, pts[i][1] - (t.x if area > 0 else -t.x) * d))
        return out

    def shadow(pts):
        add(flat("s", fat(pts, 0.05), o0, o1 - 0.005, HALO, "Penombra"))
        add(flat("s", pts, o0, o1, CLEAN, "Ombra"))

    def shape(pts, dx=0.0, dz=0.0, s=1.0, flip=1):
        shadow([(dx + u * s, dz + z * s) for u, z in pts])

    def disc(u, z, r, n=16, k=1.0):
        shadow([(u + r * cos(tau * i / n), z + r * k * sin(tau * i / n)) for i in range(n)])

    def line(pts, ws):
        strip("s", pts, [w_ + 0.07 for w_ in ws], o0, o1 - 0.005, HALO)
        strip("s", pts, ws, o0, o1, CLEAN)
    man = [(-0.20, 0), (-0.04, 0), (0.0, 0.72), (0.06, 0), (0.22, 0), (0.19, 0.95), (0.25, 1.38), (0.36, 1.05), (0.44, 0.72), (0.51, 0.76), (0.42, 1.22), (0.27, 1.52), (0.08, 1.56), (-0.08, 1.56), (-0.26, 1.50), (-0.38, 1.18), (-0.40, 0.76), (-0.31, 0.76), (-0.26, 1.12), (-0.19, 0.95)]
    woman = [(-0.12, 0), (0.12, 0), (0.12, 0.42), (0.34, 0.44), (0.16, 1.02), (0.20, 1.36), (0.46, 1.62), (0.66, 1.92), (0.59, 1.97), (0.36, 1.72), (0.10, 1.50), (-0.10, 1.50), (-0.24, 1.40), (-0.34, 1.02), (-0.46, 0.80), (-0.39, 0.76), (-0.24, 1.0), (-0.15, 1.02), (-0.32, 0.44), (-0.12, 0.42)]
    kid = [(-0.13, 0), (-0.02, 0), (0.0, 0.40), (0.04, 0), (0.15, 0), (0.13, 0.55), (0.17, 0.85), (0.40, 0.98), (0.40, 1.05), (0.12, 0.98), (-0.12, 0.98), (-0.28, 0.72), (-0.24, 0.66), (-0.13, 0.80)]
    shape(smooth(man), -0.95, 0.72, 1.06)
    disc(-0.95, 0.72 + 1.79, 0.135)
    shape(smooth(woman), 0.55, 0.72, 1.02)
    disc(0.56, 0.72 + 1.72, 0.125)
    shape([(-0.16, 0), (0.16, 0), (0.17, 0.12), (-0.15, 0.12)], 0.56, 0.72 + 1.80, 0.9)
    shape(smooth(kid), -0.22, 0.72, 1.0)
    disc(-0.22, 0.72 + 1.12, 0.115)
    # Ciclista
    for u in (2.15, 3.2):
        pts = [(u + 0.34 * cos(tau * i / 18), 1.08 + 0.34 * sin(tau * i / 18)) for i in range(19)]
        line(pts, [0.055] * 19)
    for a, b, w_ in (((2.15, 1.08), (2.50, 1.55), 0.05), ((2.50, 1.55), (2.98, 1.52), 0.05), ((2.98, 1.52), (3.2, 1.08), 0.05), ((2.50, 1.55), (2.68, 1.06), 0.05), ((2.68, 1.06), (2.98, 1.52), 0.05), ((2.15, 1.08), (2.68, 1.06), 0.045), ((2.98, 1.52), (3.02, 1.78), 0.05), ((3.02, 1.78), (3.14, 1.80), 0.05),
                     ((2.46, 1.62), (2.82, 1.36), 0.15), ((2.82, 1.36), (2.70, 1.02), 0.11), ((2.46, 1.64), (2.72, 2.10), 0.24), ((2.72, 2.08), (3.06, 1.80), 0.09)):
        line([a, b], [w_, w_])
    disc(2.84, 2.30, 0.13)
    # Fanal i arbre
    line([(5.35, 0.72), (5.35, 3.35)], [0.13, 0.08])
    shape([(-0.10, 0), (0.10, 0), (0.18, 0.34), (0.0, 0.46), (-0.18, 0.34)], 5.35, 3.30)
    line([(-2.55, 0.72), (-2.52, 1.7), (-2.62, 2.5)], [0.20, 0.13, 0.07])
    for a, b in (((-2.52, 1.6), (-2.2, 2.3)), ((-2.54, 1.85), (-3.0, 2.5)), ((-2.6, 2.4), (-2.45, 3.0)), ((-2.6, 2.4), (-2.9, 3.05)), ((-2.2, 2.3), (-2.0, 2.75))):
        line([a, b], [0.08, 0.03])
    rng = Random(2)
    for _ in range(12):
        disc(-2.55 + rng.uniform(-0.55, 0.55), 2.85 + rng.uniform(-0.45, 0.6), rng.uniform(0.14, 0.24), 7, 0.8)
    # Contraforts, forjats escapçats i travesses a l'esquena; ofrenes al peu
    for k, z in enumerate((3.75, 7.0)):
        prism([(-X + 0.1, T - 0.05), (X - 0.1, T - 0.05)] + [(x, T + rng.uniform(0.5, 1.2)) for x in (5.0, 3.4, 1.8, 0.2, -1.4, -3.0, -4.8)], z - 0.22, z, CEMENT, 20)
        for i in range(8):
            x = -5.2 + 1.45 * i
            add(bar3((x, T - 0.05, z - 0.32), (x, T + rng.uniform(0.9, 1.7), z - 0.32 - rng.uniform(0, 0.12)), 0.16, 0.20, DARK if i % 3 else PLANKG, 0.0))
    for s in (-1, 1):
        f("s", s * (X - 0.18), -T - 0.55, 2.9, 0.34, 1.2, 5.8, BRICK, 0.0)
        solid((0.35, 1.7, 5.8), (s * (X - 0.18), 0.85, 2.9))
    for a, b in (((-2.0, 3.3, 0.0), (-2.0, 0.42, 4.6)), ((2.4, 3.3, 0.0), (2.4, 0.42, 4.6))):
        add(bar3(a, b, 0.20, 0.24, PLANK, 0.0))
        f("s", a[0], -3.35, 0.12, 0.7, 0.5, 0.24, GRANITE, 0.0)
        solid((0.4, 0.8, 1.6), (a[0], 3.0, 0.8))
    solid((2 * X, T, 7.6), (0, T / 2, 3.8))
    for i in range(9):
        u = -1.5 + 0.32 * i + rng.uniform(-0.08, 0.08)
        h_ = rng.uniform(0.10, 0.30)
        cyl(rng.uniform(0.03, 0.05), h_, (u, -0.30 - rng.uniform(0, 0.25), h_ / 2), "MAT_KcClothWhite", segs=7)
    anchor("light", (-0.3, -0.5, 0.5))
    debris(4.4, -0.75, 1.0, 0.35, 4, 10, (SMOKED, GRANITE, RUIN), collide=False)


@asset("MZ_VigasRetorcidas", "Bigues retorçades", "ruina", "madrid", prop=True, budget=6000)
def vigas_retorcidas():
    """Nus de sis bigues d'acer torçades per la calor, 7 × 5 m i 4,3 m d'alt, que surten d'un bloc de fonament."""
    rng = Random(6)
    prism([(-1.5, -0.9), (0.2, -1.25), (1.4, -0.7), (1.6, 0.6), (0.3, 1.15), (-1.3, 0.8)], 0.0, 0.62, CEMENT, 15)
    prism([(-0.9, -0.5), (0.6, -0.8), (1.0, 0.3), (-0.2, 0.7)], 0.55, 0.95, SMOKED, 15)
    solid((2.8, 1.9, 0.8), (0, 0, 0.4))
    rows = (([(-0.6, 0, 0.3), (-0.8, 0.1, 1.9), (-1.7, -0.2, 3.3), (-3.2, -0.6, 3.6), (-4.0, -0.9, 2.5)], 0.42, 0.28, 0.9),
            ([(0.3, 0.2, 0.3), (0.5, 0.3, 2.2), (0.1, 0.7, 3.8), (0.9, 1.5, 4.2), (1.9, 1.9, 3.3), (2.0, 2.0, 2.0)], 0.38, 0.26, -1.1),
            ([(0.8, -0.3, 0.3), (1.5, -0.6, 1.5), (2.8, -1.0, 1.9), (3.5, -1.2, 0.9), (3.6, -1.3, 0.06)], 0.34, 0.24, 1.4),
            ([(-0.2, -0.5, 0.3), (-0.4, -1.0, 1.5), (-1.0, -1.9, 1.7), (-1.6, -2.4, 0.8), (-1.7, -2.5, 0.05)], 0.28, 0.18, -0.8),
            ([(-3.4, 1.7, 0.18), (-1.8, 1.5, 0.35), (-0.4, 1.3, 1.15), (0.7, 0.6, 2.1), (1.7, -0.3, 2.7), (2.7, -0.5, 3.6)], 0.32, 0.22, 2.0),
            ([(-2.9, -1.6, 0.16), (-1.5, -0.9, 0.7), (0.0, -0.4, 1.3), (1.3, 0.6, 1.2), (2.7, 1.6, 0.16)], 0.26, 0.18, -1.6))
    for pts, h, w, tw in rows:
        path = bent(pts, h, w, MELT, 0.04, tw, 5, 0.75)
        for p in path[len(path) // 3::6]:
            if p.z > 1.2:
                drip(p.x, p.y, p.z, rng.uniform(0.07, 0.12), rng.uniform(0.45, 0.9))
    for _ in range(12):
        a = rng.uniform(0, tau)
        p = Vector((0.8 * cos(a), 0.6 * sin(a), 0.55))
        pipe([p, p + Vector((0.3 * cos(a), 0.3 * sin(a), rng.uniform(0.4, 0.9))), p + Vector((rng.uniform(0.7, 1.3) * cos(a), rng.uniform(0.7, 1.3) * sin(a), rng.uniform(0.2, 1.1)))], 0.022, RUST, 0.2, 5)
    turn([(0, 0.20), (0.5, 0.18), (1.0, 0.10), (1.35, 0.0)], MELT, (-2.3, -0.2, 0.0), segs=13, angle=70)
    ash_bed(0.3, -1.6, 1.3, 0.10, ASH, 3)
    solid((1.0, 0.6, 3.0), (-0.75, 0.05, 1.5))
    solid((0.7, 0.8, 3.4), (0.4, 0.4, 1.7))
    solid((2.2, 0.6, 0.9), (2.4, -0.9, 1.4), -18)


# --- Túnel de metro obert al cel ---------------------------------------------------------------------------------

@asset("MZ_TunelMetro", "Túnel de metro obert al cel", "infra", "madrid", budget=15000)
def tunel_metro():
    """Tram de 8 m (en X) d'un túnel de via doble de 7,4 m de llum, amb la volta esfondrada: s'encadena en X. Es mostra a nivell de terra (la rasant és z = 0,2); per enfonsar-lo cal abaixar tot el tram 5,6 m."""
    Lx, r, zs, t = 4.0, 3.7, 1.5, 0.55
    H = 5.6

    def vault(a):
        """Punt interior de la volta: a de 0 (sud, y = -r) a pi."""
        return (-r * cos(a), zs + (r * 0.88) * sin(a))
    rng = Random(12)
    # Volta trencada: de cada banda en queda un tros amb la vora irregular; al fons (x = 4) encara hi ha un arc sencer
    def reach(u, side):
        base = 0.33 + 0.05 * sin(u * 9 + side) + 0.035 * sin(u * 23 + 2 * side)
        return base if u < 0.80 else base + (0.5 - base) * min(1.0, (u - 0.80) / 0.06)
    for s in (0, 1):
        def shell(u, v, d=0.0):
            a = pi * reach(u, s * 2) * v
            y, z = vault(a if s == 0 else pi - a)
            c = (y, z - zs)
            l = max(0.01, (c[0] ** 2 + c[1] ** 2) ** 0.5)
            return Vector((-Lx + 2 * Lx * u, y + c[0] / l * d, z + c[1] / l * d))
        nu, nv = 26, 8
        sheet(lambda u, v: shell(u, v, 0.04), nu, nv, 0.08, SOOTY, 45.0)
        sheet(lambda u, v: shell(u, v, 0.06 + (t - 0.06) / 2), nu, nv, t - 0.06, CEMENT, 45.0)
        rim = [[shell(i / nu, 1.0, d) for d in (-0.004, t + 0.004)] for i in range(nu + 1)]
        add(loft([[a, b, b + Vector((0, 0.05 if s else -0.05, -0.06)), a + Vector((0, 0.05 if s else -0.05, -0.06))] for a, b in rim], "Vora", RUIN))
        for u, k in ((0.0, 1), (1.0, -1)):
            add(loft([[shell(u, j / nv, -0.002), shell(u, j / nv, t + 0.002), shell(u, j / nv, t + 0.002) + Vector((0.03 * k, 0, 0)), shell(u, j / nv, -0.002) + Vector((0.03 * k, 0, 0))] for j in range(nv + 1)], "Cap", CEMENT))
        for i in range(13):
            u = 0.03 + 0.058 * i
            p, q = shell(u, 0.98, t * 0.5), shell(u, 0.90, t * 0.5)
            d = (p - q).normalized()
            pipe([q, p + d * 0.5, p + d * rng.uniform(0.9, 1.5) + Vector((rng.uniform(-0.3, 0.3), 0, -rng.uniform(0.2, 0.9)))], 0.022, RUST, 0.0, 4)
    for face, s in (("s", -1), ("n", 1)):
        # Parets, sòcol, cables i terres de dalt
        f("s", 0, -s * (r + t / 2), zs / 2 + 0.02, 2 * Lx, t, zs + 0.04, CEMENT, 0.0)
        f("s", 0, -s * (r - 0.01), 0.72, 2 * Lx, 0.05, 1.42, "MAT_KcTileCream", 0.0)
        f("s", 0, -s * (r - 0.02), 1.22, 2 * Lx, 0.05, 0.16, "MAT_KcTileBlue", 0.0)
        f("s", 0, -s * (r - 0.03), 1.47, 2 * Lx, 0.10, 0.10, GRANITE, 0.0)
        for z, m in ((1.75, DARK), (1.95, RUST), (2.12, DARK)):
            y = s * (r * (1 - ((z - zs) / (r * 0.88)) ** 2) ** 0.5 - 0.07)
            cable((-Lx, y, z), (Lx, y, z), 0.02, 0.035, m, 8)
        boxes("s", [(-3.0 + 2 * i, -s * (r - 0.10), 1.92, 0.06, 0.26, 0.60) for i in range(4)], CAST)
        solid((2 * Lx, 0.8, 3.0), (0, s * (r + 0.25), 1.5))
        solid((2 * Lx, 0.9, 1.6), (0, s * (r - 0.35), 3.7))
        # Capes de carrer a banda i banda: terra, asfalt i vorera
        zt = H
        pts = [(s * (r * 0.62), zt - 0.9), *[(s * (r + t - 0.1) * cos(radians(q)), zs + (r * 0.88 + t - 0.1) * sin(radians(q))) for q in (55, 40, 20, 0)], (s * (r + t), 0.0), (s * (r + 2.1), 0.0), (s * (r + 2.1), zt - 0.22)]
        rows = []
        for i in range(9):
            x = -Lx + i
            k = 0.45 * sin(i * 1.9 + s) * (0 if i in (0, 8) else 1)
            rows.append([(x, y + (k * s if j == 0 else 0), z) for j, (y, z) in enumerate([(s * (r * 0.70), zt - 0.24)] + pts[1:7] + [(s * (r + 2.1), zt - 0.24)])])
        obj = add(loft(rows, "Terreny", "MAT_KcEarth"))
        L._shade(obj, 40.0)
        edge = [(-Lx + i, s * (r * 0.66 + (0.45 * sin(i * 1.9 + s) + 0.12 * sin(i * 5.1) if 0 < i < 8 else 0))) for i in range(9)]
        far = [(Lx, s * (r + 2.1)), (-Lx, s * (r + 2.1))]
        prism(edge + far if s > 0 else (edge + far)[::-1], zt - 0.26, zt - 0.06, ASPHALT, 20)
        solid((2 * Lx, 2.9, 0.4), (0, s * (r + 0.65), zt - 0.25))
        solid((2 * Lx, 1.6, zt - 0.4), (0, s * (r + 1.3), (zt - 0.4) / 2))
        f("s", 0, -s * (r + 1.55), zt + 0.02, 2 * Lx, 1.1, 0.16, "MAT_KcConcretePale", 0.0)
        f("s", 0, -s * (r + 0.95), zt + 0.02, 2 * Lx, 0.12, 0.17, GRANITE, 0.0)
    # Solera, balast, travesses i dues vies
    f("s", 0, 0, 0.05, 2 * Lx, 2 * r, 0.10, CEMENT, 0.0)
    solid((2 * Lx, 2 * r, 0.2), (0, 0, 0.08))
    for y in (-1.75, 1.75):
        add(loft([[(x, y + a, z + (0.02 * sin(x * 7 + a * 5) if z > 0.1 else 0)) for a, z in ((-1.35, 0.08), (-1.05, 0.24), (1.05, 0.24), (1.35, 0.08))] for x in [-Lx + 0.8 * i for i in range(11)]], "Balast", "MAT_KcBallast"))
        boxes("s", [(-Lx + 0.3 + 0.62 * i, -y, 0.27, 0.22, 2.2, 0.12) for i in range(13)], "MAT_KcSleeper")
        for q in (-0.72, 0.72):
            ibeam((-Lx, y + q, 0.41), (Lx, y + q, 0.41), 0.17, 0.10, "MAT_KcRailSteel", 0.03)
    # Volta caiguda, vegetació que hi ha entrat, llum que entra i una senyal
    for i in range(16):
        s_ = rng.uniform(0.35, 1.25)
        x, y = rng.uniform(-3.4, 1.4), rng.uniform(-1.6, 2.0)
        add(L.box((s_, s_ * rng.uniform(0.5, 0.9), 0.35), (x, y, 0.28 + rng.uniform(0, 0.2)), (rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.uniform(0, 3)), mat_name=(CEMENT, "MAT_KcTileCream", CEMENT, ASPHALT)[i % 4], bevel=0.0))
    debris(-1.2, 0.3, 2.3, 0.9, 13, 22, (CEMENT, RUIN, ASPHALT), z=0.12, collide=False)
    solid((2.6, 2.4, 0.9), (-1.2, 0.3, 0.45))
    f("s", 2.9, r - 0.14, 2.15, 0.9, 0.08, 0.36, "MAT_KcSignWhite", 0.0)
    f("s", 2.9, r - 0.06, 2.15, 0.06, 0.24, 0.10, CAST, 0.0)
    text("VÍA 1", (2.9, -(r - 0.19), 2.06), 0.20, DARK, 0.02, (pi / 2, 0, pi), res=1)
    for x in (3.5,):
        ball(0.10, (x, r - 0.28, 2.55), WARM, segs=8)
        add(bar3((x, r - 0.28, 2.55), (x, r - 0.02, 2.62), 0.03, 0.03, CAST, 0.0))
        anchor("light", (x, r - 0.45, 2.5))
