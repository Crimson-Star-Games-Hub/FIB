"""M-Zero, torres i ferro: gratacel del rellotge, torres inclinades i nau d'estació."""
from mz_parts import *  # noqa: F401,F403
from mz_parts import CORNICE, STRING, L, P

GOLD_ = "MAT_KcGoldDirty"
BONE_ = "MAT_KcLimestoneDark"      # parament del gratacel, entre la pedra blanca i el granit


# --- Gratacel del rellotge ------------------------------------------------------------------

@asset("MZ_RascacielosReloj", "Gratacel dels anys vint amb rellotge", "edifici", "madrid", budget=26000)
def rascacielos():
    """Tres cossos esglaonats de 20 × 14 m de planta i 67 m d'alt amb l'agulla, amb torre de rellotge a quatre cares; la cantonada dreta té una mossegada d'explosió. Disseny propi."""
    tiers = ((10.0, 7.0, 0.0, 9, True), (7.4, 5.4, 0, 3, False), (4.6, 4.2, 0, 2, False))
    fl, z = 3.2, 0.0
    pb = 5.4
    heights = []
    for k, (hx, hy, _, n, base) in enumerate(tiers):
        z0 = z
        h = (pb if base else 0.0) + n * fl
        heights.append((hx, hy, z0, z0 + h))
        x_, y_ = hx - 0.32, hy - 0.32
        full = [(-x_, -y_), (x_, -y_), (x_, y_), (-x_, y_)]
        if base:                # la mossegada buida el nucli de la cantonada
            prism(full, 0, 13.6, DARK)
            prism([(-x_, -y_), (5.7, -y_), (5.7, -2.7), (x_, -2.7), (x_, y_), (-x_, y_)], 13.6, 26.8, SOOTY)
            prism(full, 26.8, z0 + h - 0.05, CEMENT)
        else:
            prism(full, z0, z0 + h - 0.05, DARK)
        prism([(-hx + 0.05, -hy + 0.05), (hx - 0.05, -hy + 0.05), (hx - 0.05, hy - 0.05), (-hx + 0.05, hy - 0.05)], z0 + h - 0.25, z0 + h, ASPHALT)
        for face in "snew":
            e, o = (hx, hy) if face in "sn" else (hy, hx)
            m = ((6, 4, 3) if face == "s" else (4, 3, 3))[k]
            us = bays(-e + 0.7, e - 0.7, m)
            zf = z0 + (pb if base else 0.0)
            holes = grid_holes(us, zf, n, 1.15, 1.85, fl, 0.80)
            blown = [q for q in holes if k == 0 and ((face == "s" and q[0] > 5.4) or (face == "e" and q[0] < -3.4)) and 14.5 < q[1] < 25.5]
            holes = [q for q in holes if q not in blown]
            if base:
                mb = m + 1 - m % 2
                shops = [rect_hole(u, 0.0 if i == mb // 2 else 0.7, 1.7, 3.9 if i == mb // 2 else 3.1) for i, u in enumerate(bays(-e + 0.7, e - 0.7, mb))]
                pierced(face, -e, e, 0, pb, o, GRANITE, shops, 0.34, None)
                rusticated(face, -e, e, o, 0.65, pb - 0.45, GRANITE, 1.05, 0.10, shops, 5, long=2.4)
                lights(face, [s_ for i, s_ in enumerate(shops) if i % 3 != 1], o, 0.30, FRAME, 2, 1)
                for i, s_ in enumerate(shops):
                    if i % 3 == 1:
                        f(face, s_[0], o - 0.16, s_[1], s_[2] - 0.02, 0.05, s_[3], SHEET if i % 2 else PLANKG, 0.0)
                f(face, 0, o + 0.10, pb - 0.22, 2 * e + 0.4, 0.36, 0.40, PALE, 0.0)
                boxes(face, [(-e + 0.35 + (2 * e - 0.7) * i / mb, o + 0.08, 0.32, 0.95, 0.26, 0.64) for i in range(mb + 1)], GRANITE)
            if k == 0 and face in "se":
                _blown_wall(face, e, o, zf, z0 + h, holes)
            else:
                pierced(face, -e, e, zf, z0 + h, o, BONE_, holes, 0.34, GLASS)
            glass_boxes = [(u, o - 0.30, z_, w_, 0.03, h_) for u, z_, w_, h_ in holes]
            rng = Random(k * 7 + ord(face))
            whole = [g for g in glass_boxes if rng.random() < 0.62]
            if k == 0 and face in "se":
                boxes(face, whole, GLASS)
            else:
                boxes(face, [(g[0], g[1] + 0.02, *g[2:]) for g in glass_boxes if g not in whole], DARK)
            some = [q for q in holes if rng.random() < 0.20]
            boxes(face, [(q[0], o - 0.22, q[1] - q[3] * 0.12, q[2], 0.05, q[3] * 0.76) for q in some], PLANKG)
            boxes(face, [(q[0], o - 0.26, q[1], 0.07, 0.06, q[3]) for q in holes if q not in some and face != "n"], FRAME)
            sills(face, holes, o, PALE, 0.10, 0.10)
            # Pilastres verticals que fan pujar la mirada
            step = (2 * e - 1.4) / m
            piers = [-e + 0.7 + step * i for i in range(m + 1)]
            boxes(face, [(u, o + 0.05, (zf + z0 + h) / 2 - 0.05, 0.34, 0.18, h - (zf - z0) - 0.1) for u in piers if not (k == 0 and ((face == "s" and u > 6.3) or (face == "e" and u < -3.3)))], PALE)
            if k == 0:
                for u in piers:
                    if (face == "s" and u > 6.3) or (face == "e" and u < -3.3):
                        boxes(face, [(u, o + 0.05, (zf + 14.0) / 2, 0.34, 0.18, 14.0 - zf), (u, o + 0.05, (26.2 + z0 + h) / 2, 0.34, 0.18, z0 + h - 26.3)], PALE)
            # Coronament de cada cos: fris, cornisa, ampit i pinacles
            t = z0 + h
            f(face, 0, o + 0.03, t - 0.30, 2 * e, 0.16, 0.42, PALE, 0.0)
            f(face, 0, o + 0.16, t + 0.04, 2 * e + 0.8, 0.70, 0.22, PALE, 0.0)
            if face in "se":
                dentils(face, -e, e, o + 0.08, t - 0.17, PALE, 0.40, 1.0, 0.20, 0.24)
            f(face, 0, o - 0.14, t + 0.55, 2 * e, 0.28, 0.84, PALE, 0.0)
            f(face, 0, o - 0.14, t + 1.0, 2 * e + 0.1, 0.42, 0.10, PALE, 0.0)
            boxes(face, [(u, o - 0.02, t + 0.55, 0.42, 0.30, 0.86) for u in piers], PALE)
        for sx in (-1, 1):
            for sy in (-1, 1):
                if k == 0 and sx > 0 and sy < 0:
                    continue
                px, py, t = sx * (hx - 0.35), sy * (hy - 0.35), z0 + h + 1.0
                add(L.frustum(0.8, 0.8, 0.62, 0.62, 0, 0.9, PALE, (px, py, t), 0.0))
                turn([(0, 0), (0.36, 0), (0.34, 0.5), (0.22, 1.0), (0.06, 1.4), (0, 1.62)], PALE, (px, py, t + 0.88), segs=8)
        solid((2 * hx, 2 * hy, h), (0, 0, z0 + h / 2))
        z = z0 + h
    _bite(heights[0][0], heights[0][1])
    # Portalada de dos pisos amb emblema buidat
    for s in (-1, 1):
        ionic(s * 1.75, -7.62, 0.0, 5.3, 0.34, PALE, 14)
        f("s", s * 1.75, 7.30, 6.9, 0.62, 0.62, 2.6, PALE, 0.0)
    f("s", 0, 7.48, 5.50, 4.6, 1.15, 0.42, PALE, 0.02)
    pediment("s", 0, 7.55, 8.2, 4.4, 1.2, PALE, 0.42, True)
    f("s", 0, 7.30, 8.12, 4.4, 0.70, 0.20, PALE, 0.0)
    f("s", 0, 7.02, 6.9, 2.9, 0.16, 2.5, PALE, 0.0)
    shield("s", 0, 7.09, 6.95, 0.95, PALE)
    leaf("s", 0, 6.80, 0, 1.68, 3.0, "MAT_BrassAged", "plafons", GOLD_)
    f("s", 0, 6.78, 3.45, 1.68, 0.05, 0.9, GLASS, 0.0)
    anchor("door", (0, -7.0, 0), 0, 1.7, 3.0)
    # Torre del rellotge
    hx, hy = 2.9, 2.9
    z0 = z
    prism([(-hx, -hy), (hx, -hy), (hx, hy), (-hx, hy)], z0, z0 + 5.6, PALE)
    solid((2 * hx, 2 * hy, 5.6), (0, 0, z0 + 2.8))
    for face in "snew":
        for s in (-1, 1):
            boxes(face, [(s * 2.45, hx + 0.05, z0 + 2.6, 0.62, 0.22, 5.0), (s * 2.45, hx + 0.08, z0 + 4.75, 0.78, 0.30, 0.22)], PALE)
        yaw = {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]
        c = place(face, 0, hx + 0.02, z0 + 3.0)
        with group(c, (0, 0, yaw)):
            cyl(1.55, 0.16, (0, 0, 0), GOLD_, (pi / 2, 0, 0), 20)
            cyl(1.38, 0.20, (0, 0, 0), DARK if face == "e" else "MAT_KcMetalCream", (pi / 2, 0, 0), 20)
            boxes("s", [(1.18 * cos(tau * i / 12), 0.11, 1.18 * sin(tau * i / 12), 0.10, 0.04, 0.10) for i in range(12)], DARK if face != "e" else GOLD_)
            if face != "e":
                bars([[(0, -0.13, -0.15), (0.42, -0.13, 0.62)], [(0.08, -0.15, -0.2), (-0.30, -0.15, 1.0)]], 0.09, DARK, 0.03, (0, 1, 0), caps=True)
        f(face, 0, hx + 0.05, z0 + 0.85, 3.6, 0.16, 0.7, PALE, 0.0)
        f(face, 0, hx + 0.20, z0 + 5.25, 2 * hx + 0.7, 0.75, 0.30, PALE, 0.0)
        dentils(face, -hx, hx, hx + 0.05, z0 + 4.98, PALE, 0.3, 0.5, 0.2, 0.2)
        boxes(face, [(s * 1.72, hx + 0.02, z0 + 4.45, 0.62, 0.10, 0.62) for s in (-1, 1)], PALE)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.42, 0), (0.42, 0.5), (0.36, 1.1), (0.22, 1.6), (0.05, 2.1), (0, 2.35)], PALE, (sx * 2.65, sy * 2.65, z0 + 5.4), segs=8)
    # Remat: templet vuitavat, cos esglaonat i agulla que ara fa de torre de senyals
    prism(ngon(0, 0, 2.1, 8, pi / 8), z0 + 5.3, z0 + 6.2, PALE)
    prism(ngon(0, 0, 1.35, 8, pi / 8), z0 + 6.1, z0 + 9.0, DARK)
    for a, b in edges(ngon(0, 0, 1.85, 8, pi / 8)):
        with on(a, b) as w:
            add(wall("s", -w.len / 2, w.len / 2, z0 + 6.15, z0 + 9.0, -0.3, 0, PALE, [rect_hole(0, z0 + 6.4, 0.72, 2.1)], None, 0.0))
            arch_panel("s", 0, z0 + 6.4, 0.72, 2.1, z0 + 8.05, "mig", -0.29, -0.004, PALE, inner=0.68, n=5)
    prism(ngon(0, 0, 2.15, 8, pi / 8), z0 + 8.95, z0 + 9.2, PALE)
    L._shade(add(loft([[(*p, z0 + zz) for p in ngon(0, 0, q, 8, pi / 8)] for q, zz in ((1.95, 9.18), (1.85, 9.7), (1.2, 10.7), (0.55, 11.3), (0.45, 12.1))], "Coberta", SLATE)), 25.0)
    top = z0 + 12.0
    bars([[(0.42 * cos(t), 0.42 * sin(t), top - 0.3), (0.07 * cos(t), 0.07 * sin(t), top + 4.6)] for t in (0, tau / 3, 2 * tau / 3)] +
         [[(0.42 * (1 - k / 5) * cos(t) + 0.04 * cos(t), 0.42 * (1 - k / 5) * sin(t) + 0.04 * sin(t), top + 0.9 * k) for t in (0, tau / 3, 2 * tau / 3, tau)] for k in range(5)], 0.06, CAST)
    ball(0.16, (0, 0, top + 4.6), "MAT_KcSignalRed", segs=8)
    anchor("light", (0, 0, top + 4.6))
    anchor("smoke", (8.6, -5.6, 21))


def _blown_wall(face, e, o, z0, z1, holes):
    """Pany de paret amb la cantonada de baix a l'est i al davant esbotzada entre 14 i 26 m."""
    s = 1 if face == "s" else -1
    lim = 6.2 if s > 0 else 3.15
    left = [h for h in holes if h[0] * s < lim]
    right = [h for h in holes if h not in left]
    a, b = (-e, lim) if s > 0 else (-lim, e)
    pierced(face, a, b, z0, z1, o, BONE_, left, 0.34, None)
    a, b = (lim, e) if s > 0 else (-e, -lim)
    fn, marks = jag(5 if s > 0 else 8, -1.3, 0.9, a, b, 0.6)
    pierced(face, a, b, z0, 14.0, o, BONE_, [h for h in right if h[1] < 13], 0.34, None, fn, marks)
    up = pierced(face, a, b, 26.4, z1, o, BONE_, [h for h in right if h[1] > 26.4], 0.34, None)
    return up


def _bite(hx, hy):
    """Interior de la cantonada esbotzada: forjats escapçats, pilars, envans amb paper pintat, armadures i runa."""
    rng = Random(12)
    x0, y0 = 5.7, -2.7
    prev = None
    for i, z in enumerate((13.75, 16.95, 20.15, 23.35, 26.45)):
        out = (1.0, 0.62, 0.30, 0.55, 1.0)[i]
        ex, ey = x0 + (hx - 0.4 - x0) * out, y0 + (-hy + 0.4 - y0) * out
        pts = [(x0 - 0.2, y0 + 0.2), (x0 - 0.2, -hy + 0.4)]
        pts += [(x0 + 1.0 + (hx - 1.4 - x0) * out * 0.35, -hy + 0.4), (ex + rng.uniform(-0.5, 0), ey + 0.9), (ex + 0.1, ey + rng.uniform(1.2, 1.8)), (hx - 0.4, y0 - 0.9 * out)]
        pts += [(hx - 0.4, y0 + 0.2)]
        prism(pts, z - 0.32, z, CEMENT)
        if i in (0, 4):
            prism([(x0 - 0.2, y0 + 0.2), (x0 - 0.2, -hy + 0.4), (hx - 0.4, -hy + 0.4), (hx - 0.4, y0 + 0.2)], z - 0.34, z - 0.04, CEMENT)
        for k in range(2, 6):
            x, y = pts[k]
            for _ in range(1):
                a = Vector((x - 0.35, y + 0.35, z - 0.16))
                b = a + Vector((rng.uniform(0.5, 0.9), -rng.uniform(0.5, 0.9), 0))
                pipe([a, b, b + Vector((rng.uniform(0.0, 0.4), -rng.uniform(0.0, 0.4), -rng.uniform(0.3, 0.9)))], 0.028, RUST, 0.0, 4)
        if prev is not None:
            # Parets de fons de cada pis amb el seu color, una porta i un pilar
            col = ("MAT_KcStuccoOchre", "MAT_KcTileCream", "MAT_KcStuccoOchre", "MAT_KcStuccoRose")[i - 1]
            zm, hh = (prev + z - 0.32) / 2, z - 0.32 - prev
            f("s", (x0 + hx - 0.4) / 2, -y0 + 0.02, zm, hx - 0.4 - x0, 0.10, hh, col, 0.0)
            f("e", (y0 - hy + 0.4) / 2, x0 + 0.02, zm, hy - 0.4 + y0, 0.10, hh, col, 0.0)
            f("s", x0 + 1.0 + 1.6 * (i % 2), -y0 + 0.06, prev + 1.05, 0.95, 0.08, 2.1, DARK if i % 2 else JOINERY, 0.0)
        prev = z
    for x, y, a, b in ((x0 + 1.3, -4.6, 13.7, 26.2), (hx - 0.9, y0 - 0.6, 13.7, 26.2), (hx - 0.9, -hy + 0.9, 13.7, 15.6), (hx - 0.9, -hy + 0.9, 24.6, 26.2)):
        add(bar3((x, y, a), (x + (0.12 if b - a < 5 else 0), y, b), 0.46, 0.46, CEMENT, 0.0))
    for k in range(7):
        s_ = rng.uniform(0.35, 0.95)
        add(L.box((s_, s_ * 0.8, s_ * 0.6), (rng.uniform(6.6, 9.0), rng.uniform(-6.0, -3.6), 13.72 + s_ * 0.25), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.uniform(0, 3)), mat_name=(BONE_, CEMENT, BRICK)[k % 3], bevel=0.0))
    bars([[(x0 + 0.6, -hy + 0.6, 16.9), (hx - 1.0, -4.0, 17.65)]], 0.05, CAST)
    hang([(6.45, -hy + 0.32, 20.02), (7.2, -hy + 0.30, 19.95), (7.7, -hy + 0.32, 20.05)], 2.6, CAPOTE, folds=3, seed=5, torn=0.35, nv=4)


# --- Torres inclinades ------------------------------------------------------------------------

@asset("MZ_TorresInclinadas", "Torres inclinades, parella", "edifici", "madrid", budget=26000)
def torres_inclinadas():
    """Dues torres de planta de rombe que s'inclinen l'una cap a l'altra, amb gelosia estructural d'acer; l'esquerra ha perdut el cap. 46 × 13 m, 38 m d'alt. Disseny propi."""
    for s in (-1, 1):
        _torre_inclinada(s)
    # Passarel·la de cables i lones que uneix les dues torres, plaça trencada i restes
    for y in (-1.1, 1.1):
        cable((-8.7, y, 22.2), (8.9, y, 22.6), 1.6, 0.06, CAST, 14)
        cable((-8.7, y, 23.3), (8.9, y, 23.7), 1.6, 0.045, CAST, 14)
    for i in range(30):
        t = (i + 0.5) / 30
        x = -8.7 + 17.6 * t
        z = 22.2 + 0.4 * t - 1.6 * 4 * t * (1 - t)
        if i not in (11, 12, 19):
            add(L.box((0.50, 2.5, 0.06), (x, 0, z + 0.07), (0, -0.36 * (0.5 - t) * -2, 0), mat_name=PLANKG if i % 3 else SHEET, bevel=0.0))
        if i % 3 == 1:
            bars([[(x, y, z), (x, y, z + 1.1)] for y in (-1.1, 1.1)], 0.03, CAST)
    debris(-9.5, -7.6, 3.0, 0.9, 14, 18, ("MAT_KcConcreteStained", MELT, "MAT_KcConcreteStained"))
    debris(-15.5, 7.5, 2.4, 0.7, 8, 12, ("MAT_KcConcreteStained", MELT, SHEET))


def _torre_inclinada(s):
    H = 38.0 if s > 0 else 9 * 38.0 / 11
    full, lean, cx = 38.0, 9.8, 17.6
    hx, hy = 5.6, 5.2
    levels = 11
    step = full / levels

    def at(u, v, z):
        """Punt del rombe (u, v en -1..1) a l'alçada z; s'inclina cap al mig i gira una mica."""
        t = z / full
        a = 0.16 * s * t
        x, y = u * hx * (1 - 0.10 * t), v * hy * (1 - 0.10 * t)
        x, y = x * cos(a) - y * sin(a), x * sin(a) + y * cos(a)
        return Vector((s * (cx - lean * t) + x, y, z))

    corners = [(-1, -0.55), (0, -1), (1, -0.55), (1, 0.55), (0, 1), (-1, 0.55)]

    def hexagon(z, k=1.0):
        c = at(0, 0, z)
        return [c + (at(u, v, z) - c) * k for u, v in corners]
    n_top = round(H / step)
    # Nucli de vidre per plantes, amb les de dalt buidades a la torre trencada
    glassy = n_top if s > 0 else n_top - 2
    for i in range(glassy):
        z0, z1 = i * step, (i + 1) * step
        obj = add(loft([hexagon(z0 + 0.22, 0.93), hexagon(z1 - 0.10, 0.93)], "Vidre", (GLASS, "MAT_GlassDirty")[(i + (s > 0)) % 3 == 0]))
        L._shade(obj, 20.0)
    for i in range(n_top + 1):
        z = min(i * step, H - 0.15)
        if s < 0 and i == n_top:
            pts = [Vector(p) for p in hexagon(z, 0.95)]
            c = at(0, 0, z)
            pts = [c + (p - c) * k for p, k in zip(pts, (0.45, 0.95, 0.75, 1.0, 0.65, 0.9))]
            add(loft([[p - Vector((0, 0, 0.3)) for p in pts], pts], "Forjat", CEMENT))
        else:
            add(loft([hexagon(z - 0.02 if i else 0.0, 0.965), hexagon(z + 0.26, 0.965)], "Forjat", CEMENT if s < 0 and i >= glassy else FRAME))
    mull = []
    for i in range(glassy):
        lo, hi = hexagon(i * step + 0.2, 0.945), hexagon((i + 1) * step, 0.945)
        for j in range(6):
            mull += [[lo[j].lerp(lo[(j + 1) % 6], q / 5), hi[j].lerp(hi[(j + 1) % 6], q / 5)] for q in range(1, 5)]
    bars(mull, 0.09, FRAME, 0.09)
    # Plafons cecs que trenquen el vidre
    rng = Random(21 + s)
    for i in range(glassy):
        for j in range(6):
            if rng.random() < 0.42:
                a0, b0 = hexagon(i * step + 0.3, 0.945)[j], hexagon(i * step + 0.3, 0.945)[(j + 1) % 6]
                a1, b1 = hexagon((i + 1) * step - 0.05, 0.945)[j], hexagon((i + 1) * step - 0.05, 0.945)[(j + 1) % 6]
                t0 = rng.uniform(0.05, 0.6)
                t1 = t0 + rng.uniform(0.18, 0.36)
                quad = [a0.lerp(b0, t0), a0.lerp(b0, t1), a1.lerp(b1, t1), a1.lerp(b1, t0)]
                c = at(0, 0, (i + 0.5) * step)
                add(loft([quad, [p + Vector(((p - c).x, (p - c).y, 0)).normalized() * 0.09 for p in quad]], "Plafo", rng.choice((DARK, DARK, SHEET, PLANKG, FRAME))))
    # Gelosia estructural: diagonals contínues que pugen dos pisos per cara
    items, thick = [], []
    k = 1.0
    top_i = n_top if s > 0 else n_top
    for j in range(6):
        thick.append([hexagon(z, k)[j] for z in [H * q / 8 for q in range(9)]])
        for i in range(0, top_i):
            z0, z1 = i * step, min((i + 1) * step, H)
            a0, b0, a1, b1 = hexagon(z0, k)[j], hexagon(z0, k)[(j + 1) % 6], hexagon(z1, k)[j], hexagon(z1, k)[(j + 1) % 6]
            m0, m1 = a0.lerp(b0, 0.5), a1.lerp(b1, 0.5)
            if s < 0 and i >= glassy and rng.random() < 0.45:
                continue
            if i % 2 == 0:
                items += [[a0, m1], [b0, m1]]
            else:
                items += [[m0, a1], [m0, b1]]
    bars(thick, 0.62, "MAT_KcMetalCream", 0.62)
    bars(items, 0.34, "MAT_KcMetalRed", 0.34, caps=True)
    # Sòcol, vestíbul i entrada
    base_ = [(p.x, p.y) for p in hexagon(0, 1.10)]
    prism(base_, 0, 0.34, GRANITE)
    door = Vector(((base_[0][0] + base_[1][0]) / 2, (base_[0][1] + base_[1][1]) / 2))
    p0, p1 = hexagon(0, 0.94)[0], hexagon(0, 0.94)[1]
    with on(p0, p1) as w:
        f("s", 0, 0.25, 1.65, 2.3, 0.6, 2.65, DARK, 0.0)
        for q in (-1, 1):
            f("s", q * 1.22, 0.30, 1.65, 0.22, 0.75, 2.65, FRAME, 0.0)
        f("s", 0, 0.75, 3.05, 3.4, 1.7, 0.22, "MAT_KcMetalRed", 0.0)
        leaf("s", 0.55, 0.58, 0.34, 1.05, 2.4, SHEET, "xapa")
        leaf("s", -0.55, 0.58, 0.34, 1.05, 2.4, FRAME, "llis")
        w.anchor("door", (0, -0.6, 0.34), 0, 2.2, 2.4)
    for i in range(8):
        z0, z1 = H * i / 8, H * (i + 1) / 8
        c = at(0, 0, (z0 + z1) / 2)
        solid((2 * hx * 0.96 + (1.0 if i else 0.3), 2 * hy * 0.82, z1 - z0), (c.x, c.y, (z0 + z1) / 2))
    if s > 0:
        roof = hexagon(H, 0.9)
        add(loft([[p for p in roof], [p + Vector((0, 0, 1.3)) for p in roof]], "Coronament", FRAME))
        c = at(0, 0, H + 1.2)
        for x, y, h in ((-1.8, 1.0, 2.0), (1.5, -1.2, 1.5)):
            f("s", c.x + x, -(c.y + y), H + 1.3 + h / 2, 2.2, 1.8, h, CEMENT, 0.0)
        antenna(c.x, c.y, H + 1.2, 4.5, 3)
        pole_flag(c.x + 3.2, c.y - 2.6, H + 1.2, 4.6, 2.6, 1.7, CAPOTE, CAST, 0.06, 0.3, 4)
    else:
        for i in range(12):                 # armadures i bigues que surten del cap trencat
            u, v = rng.uniform(-0.38, 0.38), rng.uniform(-0.38, 0.38)
            p = at(u, v, H - 0.35)
            pipe([p, p + Vector((rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.uniform(0.8, 2.0))), p + Vector((rng.uniform(-1.6, 1.6), rng.uniform(-1.6, 1.6), rng.uniform(1.0, 2.6)))], 0.05, MELT, 0.3, 5)
        for u, v in ((-0.8, -0.4), (0.75, 0.35), (0.0, 0.8), (0.1, -0.8)):
            p = at(u, v, (n_top - 2) * step)
            add(bar3(p, at(u, v, H - 0.1), 0.55, 0.55, CEMENT, 0.0))
        c = at(0, 0, (n_top - 2) * step)
        L._shade(add(loft([[(c.x + x, c.y + y, c.z + z) for x, y in ((-1.8, -1.4), (1.8, -1.4), (1.8, 1.4), (-1.8, 1.4))] for z in (0.1, 2 * step - 0.6)], "Nucli", SOOTY)), 20.0)


# --- Nau d'estació ----------------------------------------------------------------------------------

@asset("MZ_NaveEstacion", "Nau d'estació de ferro i vidre, tram", "edifici", "madrid", budget=24000)
def nave_estacion():
    """Tram de 8 m de llarg (en Y) i 26 m de llum, 14,5 m d'alt: dues encavallades de ferro sobre murs de totxo. S'encadena en Y; el vidre mancat deixa veure el cel."""
    W, zw, Hc = 13.0, 4.6, 9.6
    N = 16

    def arc(t, d=0.0):
        """Curva de casc de vaixell girat: dreta als peus i plana a dalt. t de 0 (dreta) a 1."""
        a = pi * t
        c, q = cos(a), sin(a)
        return Vector(((W - 0.5 - d) * abs(c) ** 0.86 * (1 if c > 0 else -1), 0, zw + (Hc - d) * q ** 0.80))
    # Murs laterals amb arcades cegues, finestrals i porta
    for face, s in (("w", -1), ("e", 1)):
        holes = [rect_hole(u, 0.0 if (face == "e" and u < 0) else 1.0, 2.5, 3.25 if (face == "e" and u < 0) else 2.25) for u in (-2.0, 2.0)]
        add(wall(face, -4, 4, 0, zw, W - 0.35, W + 0.35, BRICK, holes, None, 0.0))
        for u, z, a, h in holes:
            zb = z - h / 2
            c = arch_panel(face, u, zb, a, h, zb + h - 1.27, "mig", W - 0.345, W + 0.345, BRICK, inner=2.44, n=14)
            for ff, o in ((face, W + 0.35),):
                arch_band(ff, c, o, 0.26, 0.09, PALE)
                f(ff, u, o + 0.05, zb + h + 0.05, 0.34, 0.24, 0.44, PALE, 0.0)
            if zb > 0.5:
                f(face, u, W, z, a, 0.03, h, "MAT_GlassDirty", 0.0)
                boxes(face, [(u + (i - 1.5) * 0.62, W + 0.02, z, 0.06, 0.10, h) for i in range(4)] + [(u, W + 0.02, zb + k * 0.72, a, 0.09, 0.05) for k in range(1, 4)], "MAT_KcIronGreen")
                f(face, u, W + 0.02, zb - 0.06, a + 0.3, 0.9, 0.12, PALE, 0.0)
            else:
                anchor("door", (W + 0.35, u, 0), 90, 2.4, 2.9)
        for y in (-3.99 + 0.45, 0.0, 3.99 - 0.45):
            f(face, y, W + 0.42, zw / 2, 0.8, 0.24, zw, BRICK, 0.0)
            f(face, y, W + 0.44, 0.45, 0.92, 0.34, 0.9, GRANITE, 0.0)
        for z, o in ((zw - 0.30, 0.0), ):
            for o_, sgn in ((W + 0.35, 1),):
                moulding(face, -4, 4, o_ + 0.18, z, CORNICE, PALE)
        f(face, 0, W + 0.02, zw + 0.04, 8, 1.15, 0.12, PALE, 0.0)
        f(face, 0, W - 0.36, 0.55, 8, 0.05, 1.1, "MAT_KcTileCream", 0.0) if face == "w" else None
        spans = [(-4, -3.25), (-0.75, 4)] if face == "e" else [(-4, 4)]
        for a, b in spans:
            solid((0.8, b - a, zw), (s * W, (a + b) / 2, zw / 2))
        if face == "e":
            solid((0.8, 2.5, zw - 3.25), (s * W, -2.0, (zw + 3.25) / 2))
    # Encavallades de gelosia
    for y in (-2.0, 2.0):
        off = Vector((0, y, 0))
        outer = [arc(i / 32) + off for i in range(33)]
        inner = [arc(i / 32, 0.85) + off for i in range(33)]
        inner[0] = Vector((W - 0.9, y, zw - 0.3))
        inner[-1] = Vector((-W + 0.9, y, zw - 0.3))
        bars([outer, inner], 0.24, "MAT_KcIronGreen", 0.10, (0, 0, 1))
        web = []
        for i in range(32):
            web.append([outer[i], inner[i + 1]] if i % 2 == 0 else [inner[i], outer[i + 1]])
        web += [[outer[i], inner[i]] for i in range(0, 33, 2)]
        bars(web, 0.07, "MAT_KcIronGreen", 0.07, (0, 1, 0))
        for s in (-1, 1):
            f("s", s * (W - 0.72), -y, zw - 0.55, 0.62, 0.62, 0.95, PALE, 0.02)
            add(tube([(s * (W - 0.6), y, zw - 0.1), (s * (W - 1.6), y, zw + 1.6), (s * (W - 1.35), y, zw + 3.2)], 0.05, "MAT_KcIronGreen", 5, 6))
            # Roda de forja als carcanyols
            ring(0.36, 0.045, (s * (W - 0.95), y, zw + 0.75), "MAT_KcIronGreen", (pi / 2, 0, 0), 14, 5)
    # Corretges i vidriera: quadres sencers, bruts, tapats o buits
    bars([[arc(i / N) + Vector((0, y, 0.04)) for y in (-4, 4)] for i in range(1, N)], 0.10, "MAT_KcIronGreen", 0.16)
    bars([[arc(i / 32) + Vector((0, y, 0.07)) for i in range(33)] for y in (-3.97, -3.0, -1.0, 0.0, 1.0, 3.0, 3.97)], 0.06, "MAT_KcIronGreen", 0.07)
    rng = Random(17)
    ys = (-3.97, -3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0, 3.97)
    for mat, lo, hi in (("MAT_KcGlassFrost", 0.0, 0.17), ("MAT_GlassDirty", 0.17, 0.58), (TIN, 0.58, 0.70)):
        rng = Random(17)
        bm = bmesh.new()
        for i in range(N):
            for ya, yb in zip(ys, ys[1:]):
                q = rng.random()
                if i in (0, N - 1):
                    q *= 0.69
                if 6 <= i <= 9 and rng.random() < 0.55:
                    q = 0.9
                if not lo <= q < hi:
                    continue
                for m in range(2):
                    a, b = arc((i + m / 2) / N), arc((i + (m + 1) / 2) / N)
                    nrm = Vector((a.x, 0, a.z - zw)).normalized() * 0.03
                    p = [a + Vector((0, ya + 0.02, 0.075)), b + Vector((0, ya + 0.02, 0.075)), b + Vector((0, yb - 0.02, 0.075)), a + Vector((0, yb - 0.02, 0.075))]
                    lo_, hi_ = [bm.verts.new(v) for v in p], [bm.verts.new(v + nrm) for v in p]
                    bm.faces.new(lo_)
                    bm.faces.new(hi_)
                    for e in range(4):
                        bm.faces.new((lo_[e], lo_[(e + 1) % 4], hi_[(e + 1) % 4], hi_[e]))
        obj = add(new_object(bm, "Vidriera", mat))
        L._shade(obj, 30.0)
    # Llanternó del carener i fumera de la Horda
    top = arc(0.5)
    for s in (-1, 1):
        bars([[(s * 1.5, y, top.z - 0.05), (s * 1.5, y, top.z + 0.75)] for y in (-3.95, -2, 0, 2, 3.95)], 0.08, "MAT_KcIronGreen")
        add(bar3((s * 1.5, -4, top.z + 0.75), (s * 1.5, 4, top.z + 0.75), 0.12, 0.12, "MAT_KcIronGreen", 0.0))
    add(loft([[(x, y, z) for x, z in ((-1.9, top.z + 0.68), (0, top.z + 1.25), (1.9, top.z + 0.68), (1.9, top.z + 0.76), (0, top.z + 1.33), (-1.9, top.z + 0.76))] for y in (-4, 4)], "Llanterno", ZTIN))
    # Llums penjats i lona de càrrega
    for x in (-6.0, 6.0):
        z = min((arc(i / 200, 0.85) for i in range(201)), key=lambda p: abs(p.x - x)).z
        add(bar3((x, 2.0, z), (x, 2.0, 5.6), 0.03, 0.03, CAST, 0.0))
        turn([(0, 0.30), (0.12, 0.28), (0.42, 0), (0.40, 0), (0.10, 0.22), (0, 0.22)], CAST, (x, 2.0, 5.35), segs=12)
        ball(0.12, (x, 2.0, 5.45), WARM, segs=8)
        anchor("light", (x, 2.0, 5.2))
    hang([(-3.4, -2.0, arc(0.5).z - 1.02), (0.0, -2.05, arc(0.5).z - 0.95), (3.4, -2.0, arc(0.5).z - 1.02)], 4.6, CAPOTE, folds=5, deep=0.12, seed=4, torn=0.3, nv=6)
    bull_mark("s", 0, 2.18, 10.6, 2.6, "MAT_KcGoldDirty", 0.01, 0.05)
