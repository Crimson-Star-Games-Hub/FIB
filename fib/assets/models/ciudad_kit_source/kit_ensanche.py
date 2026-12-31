"""El Ensanche: reconstrucció racionalista i brutalista que no es va acabar mai, i
l'única peça art déco de la ciutat (el casino). Els edificis públics són a
`kit_ensanche_publico.py` i les obres, a `kit_ensanche_obra.py`."""
from city_parts import *  # noqa: F401,F403

COLD, STAINED, BOARD = "MAT_KcConcreteStained", "MAT_KcConcreteStained", "MAT_KcConcreteCold"
FRAME, SHEET, BRICK = "MAT_KcMetalGrey", "MAT_KcCorrugatedRust", "MAT_RuinBrick"
MARBLE, BRASS, GRANITE = "MAT_FnMarbleBlack", "MAT_BrassAged", "MAT_KcSlate"


def wins(face, holes, o, seed=0, frame=JOINERY, depth=0.20, cols=2, sill=None, wreck=0.12, shut=0.25):
    """Finestres senzilles en sèrie: algunes amb persiana, tapiades o sense vidre."""
    rng = Random(seed)
    for u, z, w, h in holes:
        k = rng.random()
        if k < wreck * 0.5:
            f(face, u, o - depth - 0.12, z, w, 0.03, h, DARK, 0.0)
            f(face, u + rng.uniform(-0.1, 0.1), o - depth + 0.03, z - h * 0.18, w - 0.02, 0.04, h * 0.5, "MAT_KcPlanksGrey", 0.0)
        elif k < wreck:
            f(face, u, o - depth, z, w - 0.004, 0.10, h - 0.004, BRICK, 0.0)
        else:
            closed = rng.uniform(0.25, 1.0) if rng.random() < shut else 0.0
            window(P, face, u, z, w, h, o - depth, GLASS, frame, cols, 1, sill, closed)


def rail(a, b, z, h=0.95, mat=STEEL, bars=(0.32, 0.62), post=1.9):
    """Barana de tub horitzontal, pròpia del racionalisme."""
    a, b = Vector((*a, z)), Vector((*b, z))
    up = Vector((0, 0, 1))
    add(bar3(a + up * h, b + up * h, 0.055, 0.055, mat, 0.0))
    for t in bars:
        add(bar3(a + up * t, b + up * t, 0.026, 0.026, mat, 0.0))
    n = max(1, round((b - a).length / post))
    for i in range(n + 1):
        q = a.lerp(b, i / n)
        add(bar3(q - up * 0.05, q + up * (h - 0.02), 0.04, 0.04, mat, 0.0))


def celosia(face, u, o, z, w, h, nx, nz, mat=CONCRETE, t=0.05, deep=0.16, missing=(), diag=False):
    """Gelosia de peces de formigó. `missing`: cel·les (i, k) trencades."""
    cw, ch = w / nx, h / nz
    for i in range(nx + 1):
        f(face, u - w / 2 + cw * i, o, z, t, deep, h, mat, 0.0)
    for k in range(nz + 1):
        f(face, u, o - 0.006, z - h / 2 + ch * k, w, deep - 0.02, t, mat, 0.0)
    if diag:
        for i in range(nx):
            for k in range(nz):
                if (i, k) in missing:
                    continue
                s = 1 if (i + k) % 2 else -1
                x, y = u - w / 2 + cw * (i + 0.5), z - h / 2 + ch * (k + 0.5)
                add(bar3(place(face, x - s * cw / 2, o - 0.01, y - ch / 2), place(face, x + s * cw / 2, o - 0.01, y + ch / 2), t * 0.8, deep * 0.5, mat, 0.0))


def run(path, o0, o1, z0, z1, mat, angle=28.0):
    """Peça correguda per un camí [(x, y, nx, ny)], entre `o0` i `o1` cap enfora."""
    obj = loft([[(x + nx * o, y + ny * o, z) for o, z in ((o0, z0), (o1, z0), (o1, z1), (o0, z1))] for x, y, nx, ny in path], "Correguda", mat)
    L._shade(obj, angle)
    return add(obj)


def corner(cx, cy, r, a0=-90.0, a1=0.0, n=9, before=0.0, after=0.0):
    """Camí d'una cantonada corba, amb trams rectes opcionals a banda i banda."""
    pts = []
    for i in range(n + 1):
        a = radians(a0 + (a1 - a0) * i / n)
        pts.append((cx + r * cos(a), cy + r * sin(a), cos(a), sin(a)))
    a, b = radians(a0), radians(a1)
    if before:
        pts.insert(0, (pts[0][0] + sin(a) * before, pts[0][1] - cos(a) * before, cos(a), sin(a)))
    if after:
        pts.append((pts[-1][0] - sin(b) * after, pts[-1][1] + cos(b) * after, cos(b), sin(b)))
    return pts


def slab(x0, x1, y0, y1, z0, z1, mat=CONCRETE, r=0.02):
    return add(L.box((x1 - x0, y1 - y0, z1 - z0), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), mat_name=mat, bevel=r, segs=1))


def ramp(x0, x1, ya, yb, za, zb, mat=BOARD, thick=0.22, n=14, treads=0):
    """Rampa (o tram d'escala amb `treads` graons) de (ya, za) a (yb, zb), amb la col·lisió per llesques."""
    if treads:
        top = []
        for i in range(treads):
            y, y2 = ya + (yb - ya) * i / treads, ya + (yb - ya) * (i + 1) / treads
            z = za + (zb - za) * (i + 1) / treads
            top += [(y, z), (y2, z)]
        prof = [(ya, za)] + top + [(yb, zb - thick), (ya + (yb - ya) * 0.06, za)]
    else:
        prof = [(ya, za), (yb, zb), (yb, zb - thick), (ya, za - thick)]
    add(loft([[(x, y, z) for y, z in prof] for x in (x0, x1)], "Rampa", mat))
    n = treads or n
    for i in range(n):
        z = za + (zb - za) * (i + 1) / n
        solid((x1 - x0, abs(yb - ya) / n, 0.24), ((x0 + x1) / 2, ya + (yb - ya) * (i + 0.5) / n, z - 0.12))


def shaft(x0, x1, y0, y1, zs, holes=None, t=0.3, mat=BOARD, faces="snew", collide=True):
    """Com `body`, però per tongades: sense vèrtexs enmig del pany, el desgast del formigó no hi fa taques."""
    for face in faces:
        half = (x0, x1) if face in "sn" else (y0 + t, y1 - t)
        o = {"s": -y0, "n": y1, "e": x1, "w": -x0}[face]
        for a, b in zip(zs, zs[1:]):
            mine = [q for q in (holes or {}).get(face, ()) if a < q[1] < b]
            if mine:
                add(wall(face, *half, a, b, o - t, o, mat, mine, None, 0.0))
            else:
                f(face, sum(half) / 2, o - t / 2, (a + b) / 2, half[1] - half[0], t, b - a, mat, 0.0)
    if collide:
        solid((x1 - x0, y1 - y0, zs[-1] - zs[0]), ((x0 + x1) / 2, (y0 + y1) / 2, (zs[0] + zs[-1]) / 2))


def clothesline(face, u, o, z, w, seed=0, back=1.0):
    """Fil d'estendre amb dos draps, penjat de dos braços que surten de la paret."""
    rng = Random(seed)
    for s in (-1, 1):
        add(bar3(place(face, u + s * w / 2, o + 0.04, z), place(face, u + s * w / 2, o - back, z), 0.03, 0.03, RUST, 0.0))
    add(bar3(place(face, u - w / 2, o, z), place(face, u + w / 2, o, z), 0.01, 0.01, DARK, 0.0))
    for i, mat in enumerate((CLOTH, "MAT_KcClothWhite")):
        c, ww, hh = u + (i - 0.5) * w * 0.45, rng.uniform(0.5, 0.8), rng.uniform(0.6, 0.9)
        sheet(lambda a, b: place(face, c + (0.5 - a) * ww * (1 - 0.1 * b), o + 0.03 * sin(a * 9 + i) * b, z + 0.01 - hh * b), 6, 2, 0.008, mat)


@asset("KC_BloqueGalerias", "Bloc d'habitatges amb galeries corregudes", "edifici", "ensanche", budget=18000)
def bloque_galerias():
    """Cinc plantes sobre botigues. Els veïns han tancat mitja façana com han pogut."""
    x0, x1, y0, y1, base, fl, n = -11.0, 11.0, -4.6, 4.6, 3.4, 2.95, 5
    h, o = base + n * fl, 4.6
    bays = [-9.17 + 3.667 * i for i in range(6)]
    shops = [(u, 1.35, 2.9, 2.7) for u in bays if u != bays[2]] + [(bays[2], 1.25, 1.5, 2.5)]
    front = [(u, base + k * fl + 1.16, 2.0, 2.2) for k in range(n) for u in bays]
    back = [(u, base + k * fl + 1.6, 1.1, 1.1) for k in range(n) for u in (-9.2, -6.3, -3.6, 3.6, 6.3, 9.2)]
    side = [(1.6, base + k * fl + 1.7, 0.7, 0.8) for k in range(n)]
    body(x0, x1, y0, y1, h, {"s": shops + front, "n": back, "e": side, "w": side}, bevel=0.0)
    for i, (u, z, w, hh) in enumerate(shops[:-1]):
        shopfront("s", u, o, w, hh, closed=(1.0, 0.5, 1.0, 1.0, 0.75)[i], mat=(FRAME, PAINT, FRAME, "MAT_KcMetalOchre", FRAME)[i])
    doorway("s", bays[2], o, 1.5, 2.5, surround=CONCRETE)
    wins("s", front, o, 3, wreck=0.05, shut=0.12)
    wins("n", back, o, 5, cols=1, shut=0.12)
    for face in "ew":
        wins(face, side, 11.0, 8, cols=1, wreck=0.0)
    rng = Random(12)
    for k in range(n):
        z = base + k * fl
        f("s", 0, o + 0.60, z - 0.09, 22.16, 1.30, 0.20, CONCRETE, 0.02)
        for i, u in enumerate(bays):
            kind = "pbpbtpxbpbbptbpbxpbbtpbxpbpbtb"[k * 6 + i]
            if kind in "pb":
                f("s", u, o + 1.18, z + 0.46, 3.50, 0.09, 0.90, PAINT if kind == "p" else BOARD, 0.012)
                f("s", u, o + 1.18, z + 0.955, 3.52, 0.15, 0.07, CONCRETE, 0.0)
            elif kind == "t":  # galeria tancada amb finestrals
                f("s", u, o + 1.16, z + 0.47, 3.50, 0.10, 0.94, BRICK, 0.0)
                window(P, "s", u, z + 1.85, 3.5, 1.80, o + 1.13, "MAT_GlassDirty", FRAME, 4, 1, None, 0.0)
            else:  # galeria tancada amb xapa
                corrugated(3.5, 2.72, (u, -o - 1.18, z + 1.38), SHEET, pitch=0.16, amp=0.02, bend=0.02, seed=i + k)
                for t in (0.10, 1.4, 2.66):
                    f("s", u, o + 1.13, z + t, 3.52, 0.05, 0.07, TIMBER, 0.0)
        for i in range(7):
            f("s", -11.0 + 3.667 * i, o + 0.58, z + fl / 2 - 0.09, 0.16, 1.20, fl - 0.2, WALL, 0.0)
    f("s", 0, o + 0.66, h - 0.02, 22.3, 1.42, 0.22, CONCRETE, 0.02)
    solid((22.1, 1.25, h - base), (0, -o - 0.62, (h + base) / 2))
    clothesline("s", bays[1], o + 0.95, base + fl + 2.25, 3.0, 2)
    clothesline("s", bays[3], o + 0.95, base + 3 * fl + 2.25, 3.0, 5)
    # Caixa d'escala del darrere, amb gelosia de dalt a baix.
    shaft(-1.7, 1.7, 4.55, 6.5, (0.0, h + 2.3), {"n": [(0, 2.1 + 8.0, 1.9, 14.5)]}, 0.25, BOARD, "nwe")
    f("n", 0, 6.245, 10.1, 2.3, 0.03, 14.8, DARK, 0.0)
    celosia("n", 0, 6.38, 10.1, 1.9, 14.5, 4, 26, CONCRETE, 0.06, 0.14)
    slab(-1.95, 1.95, 4.4, 6.75, h + 2.3, h + 2.48)
    f("n", 0, 6.54, 1.1, 1.05, 0.10, 2.2, PAINT, 0.01)
    anchor("door", (0, 6.6, 0), 180, 1.05, 2.2)
    for z in (base - 0.12, *[base + k * fl - 0.12 for k in range(1, n)]):
        for face, u, w in (("n", -6.35, 9.3), ("n", 6.35, 9.3), ("e", 0, 9.24), ("w", 0, 9.24)):
            f(face, u, (o if face == "n" else 11.0) - 0.02, z, w, 0.10, 0.26, CONCRETE, 0.0)
    flat_roof(x0, x1, y0, y1, h + 0.1, 0.7, cap=CONCRETE)
    for x, y in ((-7.5, 1.5), (-5.6, 2.2), (6.8, 1.6)):
        water_tank(x, y, h + 0.1, 0.6, 1.1)
    antenna(-9.5, -1.5, h + 0.1, 2.8, 1)
    antenna(4.2, 0.5, h + 0.1, 2.3, 4)
    downpipe("n", -10.6, o, h - 0.3)
    downpipe("n", 10.6, o, h - 0.3)
    for u, z in ((-4.9, 8.6), (7.8, 11.4), (-7.8, 14.4)):
        aircon("n", u, o, z)
    signboard("s", bays[1], o, 3.02, 2.6, 0.36, "FERRETERÍA", PAINT)
    anchor("light", (bays[2], -o - 0.7, 3.0))


@asset("KC_TorrePunto", "Torre d'habitatges de nou plantes", "edifici", "ensanche", budget=18000)
def torre_punto():
    b, base, fl, n = 6.2, 3.7, 2.9, 9
    h = base + n * fl
    zs = [base + k * fl for k in range(n)]
    sn = [(u, z + 1.55, 1.5, 1.35) for z in zs for u in (-4.3,)] + [(-1.3, z + 1.75, 0.7, 0.95) for z in zs] + [(3.6, z + 1.16, 1.9, 2.2) for z in zs]
    ew = [(u, z + 1.55, 1.5, 1.35) for z in zs for u in (-3.6, 3.6)]
    ground = [(0, 1.3, 2.4, 2.6), (-4.0, 2.1, 2.6, 1.2), (4.0, 2.1, 2.6, 1.2)]
    body(-b, b, -b, b, h, {"s": sn + ground, "n": sn, "e": ew, "w": ew}, bevel=0.0)
    for i, face in enumerate("snew"):
        wins(face, sn if face in "sn" else ew, b, 20 + i, frame="MAT_FrameWhite", wreck=0.14)
    wins("s", ground[1:], b, 2, wreck=0.0, cols=3)
    f("s", 0, b - 0.5, 1.3, 2.4, 0.04, 2.6, DARK, 0.0)
    for s in (-1, 1):
        leaf("s", s * 0.6, b - 0.38, 0.0, 1.18, 2.55, PAINT, "xapa")
    anchor("door", (0, -b, 0), 0, 2.4, 2.6)
    # Marquesina i sòcol
    f("s", 0, b + 0.85, 3.02, 5.2, 1.9, 0.20, CONCRETE, 0.02)
    for s in (-1, 1):
        f("s", s * 2.35, b + 1.55, 1.46, 0.20, 0.20, 2.92, CONCRETE, 0.012)
        solid((0.2, 0.2, 2.9), (s * 2.35, -b - 1.55, 1.45))
    f("s", 0, b + 0.9, 0.05, 5.4, 1.8, 0.12, TRIM, 0.015)
    # Costelles verticals i forjats vistos
    for face in "snew":
        for u in ((-0.2, 1.5) if face in "sn" else (0.0,)):
            f(face, u, b + 0.08, (base + h) / 2 + 0.2, 0.34, 0.34, h - base + 0.5, BOARD, 0.02)
        for i, z in enumerate(zs):
            f(face, 0, b - 0.03, z - 0.11, 2 * b - 0.1, 0.12, 0.24, CONCRETE, 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.62, 0.62, h - base + 0.5), (sx * (b - 0.06), sy * (b - 0.06), (base + h) / 2 + 0.2), BOARD, 0.03, segs=1)
    # Balcons: ampit de color, amb algun que ha perdut el plafó.
    for face, seed in (("s", 1), ("n", 7)):
        rng = Random(seed)
        for k, z in enumerate(zs):
            f(face, 3.72, b + 0.62, z - 0.075, 3.9, 1.30, 0.17, CONCRETE, 0.015)
            bare = rng.random() < 0.28
            for s in (-1, 1):
                c = place(face, 3.72 + s * 1.88, b + 0.1, 0), place(face, 3.72 + s * 1.88, b + 1.2, 0)
                f(face, 3.72 + s * 1.88, b + 0.66, z + 0.46, 0.09, 1.10, 0.92, BOARD, 0.0)
            if bare:
                rail(place(face, 1.92, b + 1.19, 0)[:2], place(face, 5.52, b + 1.19, 0)[:2], z, 0.92, RUST)
            else:
                f(face, 3.72, b + 1.19, z + 0.46, 3.66, 0.08, 0.86, PAINT, 0.0)
        solid((3.9, 1.3, h - base - 1.8), (3.72 if face == "s" else 3.72, -b - 0.65 if face == "s" else b + 0.65, (h + base) / 2 - 0.9))
    clothesline("s", 3.72, b + 1.0, zs[3] + 2.2, 3.2, 3)
    flat_roof(-b, b, -b, b, h + 0.12, 1.0, cap=CONCRETE)
    body(-2.4, 2.4, -1.6, 2.2, h + 2.9, {"s": [(0.9, h + 1.15, 0.95, 2.0)]}, t=0.25, z0=h, mat=BOARD, bevel=0.0, collide=False)
    solid((4.8, 3.8, 2.9), (0, 0.3, h + 1.45))
    f("s", 0.9, 1.45, h + 1.15, 0.95, 0.05, 2.0, PAINT, 0.0)
    slab(-2.65, 2.65, -1.85, 2.45, h + 2.9, h + 3.08)
    water_tank(-4.3, 3.6, h + 0.12)
    antenna(1.6, 1.4, h + 3.05, 3.2, 2)
    antenna(-1.7, 0.2, h + 3.05, 2.4, 9)
    for face, u, k in (("e", 1.6, 2), ("w", -1.7, 5), ("n", -2.6, 4), ("e", -1.7, 6), ("s", -2.6, 6)):
        aircon(face, u, b, zs[k] + 1.2)


@asset("KC_EsquinaRedonda", "Bloc de cantonada amb balcons corbs i botigues", "edifici", "ensanche")
def esquina_redonda():
    """La cantonada corba és la de davant a la dreta (+X, -Y)."""
    b, r, base, fl, n = 7.0, 3.6, 3.6, 3.05, 4
    h = base + n * fl
    zs = [base + k * fl for k in range(n)]
    cx, cy = b - r, -b + r
    s_up = [(u, z + 1.5, 1.6, 1.5) for z in zs for u in (-5.2, -2.6)] + [(1.6, z + 1.16, 1.6, 2.2) for z in zs]
    e_up = [(u, z + 1.5, 1.6, 1.5) for z in zs for u in (5.2, 2.6)] + [(-1.6, z + 1.16, 1.6, 2.2) for z in zs]
    s_low, e_low = [(-4.9, 1.4, 3.2, 2.8), (-1.6, 1.3, 1.4, 2.6), (1.6, 1.4, 2.9, 2.8)], [(-1.6, 1.4, 2.9, 2.8), (2.4, 1.4, 3.6, 2.8), (5.6, 2.2, 1.2, 1.0)]
    back = [(u, z + 1.6, 1.0, 1.1) for z in zs for u in (-4.5, -0.5, 4.5)]
    for face, u0, u1, holes in (("s", -b, cx, s_up + s_low), ("e", cy, b - 0.02, e_up + e_low), ("n", -b, b - 0.42, back), ("w", -b + 0.42, b - 0.42, back)):
        add(wall(face, u0, u1, 0.0, h, b - 0.42, b, WALL, holes, None, 0.0))
    wins("s", s_up, b, 4)
    wins("e", e_up, b, 9)
    wins("n", back, b, 14, cols=1)
    wins("w", back, b, 15, cols=1)
    shopfront("s", -4.9, b, 3.2, 2.8, closed=1.0)
    shopfront("s", 1.6, b, 2.9, 2.8, closed=0.35, mat=PAINT)
    shopfront("e", -1.6, b, 2.9, 2.8, closed=0.0, mat=PAINT)
    shopfront("e", 2.4, b, 3.6, 2.8, closed=1.0)
    wins("e", e_low[2:], b, 1, wreck=0.0)
    doorway("s", -1.6, b, 1.4, 2.6, surround=CONCRETE)
    # Cantonada: bandes de paret i finestra correguda.
    path = corner(cx, cy, r)
    run(path, -0.42, 0.0, 0.0, 0.42, CONCRETE)
    run(path, -0.30, -0.24, 0.42, 2.8, "MAT_GlassDirty")
    run(path, -0.42, 0.0, 2.8, zs[0] + 0.9, WALL)
    for i, z in enumerate(zs):
        run(path, -0.26, -0.20, z + 0.9, z + 2.35, GLASS)
        run(path, -0.42, 0.0, z + 2.35, zs[i + 1] + 0.9 if i < n - 1 else h, WALL)
        for j in (0, 3, 6, 9):
            x, y, nx, ny = path[j]
            for lo, hi in ((z + 0.9, z + 2.35),) + (((0.42, 2.8),) if i == 0 else ()):
                add(L.box((0.09, 0.16, hi - lo), (x - nx * 0.18, y - ny * 0.18, (lo + hi) / 2), (0, 0, radians(-90 + 10 * j) + pi / 2), mat_name=FRAME, bevel=0.0))
    # Balcons corbs amb ampit de formigó i passamà de tub.
    ext = corner(cx, cy, r, before=2.75, after=2.75)
    for k, z in enumerate(zs):
        run(ext, -0.04, 1.05, z - 0.17, z, CONCRETE)
        run(ext, 0.93, 1.05, z, z + 0.62, PAINT if k % 2 == 0 else CONCRETE)
        run(ext, 0.97, 1.02, z + 0.84, z + 0.89, STEEL)
        for j in (0, 1, 4, 7, 10, 11):
            x, y, nx, ny = ext[j]
            add(bar3((x + nx * 0.995, y + ny * 0.995, z + 0.6), (x + nx * 0.995, y + ny * 0.995, z + 0.86), 0.035, 0.035, STEEL, 0.0))
        for x, y, nx, ny in (ext[0], ext[-1]):
            slab(min(x + nx * 0.02, x + nx * 1.05) - abs(ny) * 0.05, max(x + nx * 0.02, x + nx * 1.05) + abs(ny) * 0.05,
                 min(y + ny * 0.02, y + ny * 1.05) - abs(nx) * 0.05, max(y + ny * 0.02, y + ny * 1.05) + abs(nx) * 0.05, z - 0.004, z + 0.88, BOARD, 0.0)
    whole = corner(cx, cy, r, before=2 * b - r, after=2 * b - r - 0.02)
    run(whole, -0.03, 1.25, 3.12, 3.32, CONCRETE)
    run(whole, 1.23, 1.28, 3.08, 3.36, PAINT)
    run(whole, -0.24, 0.0, h, h + 0.85, WALL)
    run(whole, -0.32, 0.10, h + 0.85, h + 0.95, CONCRETE)
    for face, u0, u1 in (("n", -b, b), ("w", -b + 0.24, b - 0.24)):
        f(face, (u0 + u1) / 2, b - 0.12, h + 0.425, u1 - u0, 0.24, 0.85, WALL, 0.0)
        f(face, (u0 + u1) / 2, b - 0.12, h + 0.902, u1 - u0 + 0.02, 0.40, 0.09, CONCRETE, 0.0)
    add(prism_xy([(-b + 0.1, -b + 0.1), (cx, -b + 0.1)] + [(x - nx * 0.1, y - ny * 0.1) for x, y, nx, ny in path[1:]] + [(b - 0.1, b - 0.1), (-b + 0.1, b - 0.1)], h - 0.1, h + 0.08, ASPHALT))
    solid((2 * b - r, 2 * b, h), (-r / 2, 0, h / 2))
    solid((r, 2 * b - r, h), (b - r / 2, r / 2, h / 2))
    solid((r * 1.38, r * 1.38, h), (cx, cy, h / 2), 45)
    text("CAFÉ MODERNO", (1.6, -b - 1.30, 3.12), 0.22, "MAT_KcSignWhite", 0.03)
    anchor("sign", (1.6, -b - 1.3, 3.2))
    body(-5.8, -2.6, 2.0, 5.4, h + 2.6, t=0.25, z0=h, mat=BOARD, bevel=0.0, collide=False)
    slab(-6.0, -2.4, 1.8, 5.6, h + 2.6, h + 2.76)
    water_tank(1.5, 3.8, h + 0.08)
    antenna(-4.2, 3.6, h + 2.7)
    downpipe("n", 6.3, b, h - 0.3)
    aircon("w", 1.6, b, 6.0)
    aircon("n", 2.4, b, 9.2)


@asset("KC_OficinasCelosia", "Oficines amb façana de gelosia", "edifici", "ensanche")
def oficinas_celosia():
    """Planta baixa enretirada darrere dels pilars: el porxo és transitable."""
    x0, x1, y0, y1, base, fl, n = -7.2, 7.2, -5.0, 5.0, 3.6, 3.2, 4
    h = base + n * fl
    zs = [base + k * fl for k in range(n)]
    body(x0, x1, y0 + 2.4, y1, base, {"s": [(0, 1.35, 2.6, 2.7), (-4.6, 1.55, 4.0, 2.2), (4.6, 1.55, 4.0, 2.2)]}, t=0.3, mat=BOARD, bevel=0.0)
    strip = [(u, z + 1.65, 6.2, 1.7) for z in zs for u in (-3.45, 3.45)]
    side = [(-1.8, z + 1.65, 1.0, 1.7) for z in zs]
    rear = [(u, z + 1.65, 2.4, 1.4) for z in zs for u in (-5.2, -1.75, 1.75, 5.2)]
    body(x0, x1, y0, y1, h, {"s": strip, "e": side, "w": side, "n": rear}, z0=base, bevel=0.0)
    slab(x0 - 0.12, x1 + 0.12, y0 - 0.12, y1 + 0.12, base - 0.18, base + 0.16, CONCRETE)
    wins("s", strip, 5.0, 3, frame=FRAME, cols=4, wreck=0.0, shut=0.15)
    wins("n", rear, 5.0, 6, frame=FRAME, cols=3)
    for face in "ew":
        wins(face, side, 7.2, 7, frame=FRAME, cols=1, wreck=0.0)
    for x in (-6.7, -2.3, 2.3, 6.7):
        add(loft([[(x + sx * a, -4.55 + sy * a * 1.5, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for a, z in ((0.16, 0.0), (0.30, base - 0.18))], "Pilar", BOARD))
        solid((0.5, 0.8, base - 0.2), (x, -4.55, base / 2 - 0.1))
    f("s", 0, 2.2, 1.35, 2.6, 0.04, 2.7, "MAT_GlassDirty", 0.0)
    for u in (-1.28, 0.0, 1.28):
        f("s", u, 2.26, 1.35, 0.07, 0.10, 2.7, FRAME, 0.0)
    f("s", 0, 2.255, 2.15, 2.5, 0.09, 0.07, FRAME, 0.0)
    anchor("door", (0, y0 + 2.4, 0), 0, 2.4, 2.1)
    wins("s", [(-4.6, 1.55, 4.0, 2.2), (4.6, 1.55, 4.0, 2.2)], 2.6, 1, frame=FRAME, cols=4, wreck=0.0, shut=0.9)
    # Gelosia penjada davant de cada planta, dins d'un marc.
    for k, z in enumerate(zs):
        gone = {(i, j) for i, j in ((3, 1), (4, 1), (4, 2), (15, 0), (16, 1))} if k in (1, 3) else set()
        celosia("s", 0, 5.72, z + 1.67, 13.9, 2.62, 22, 4, CONCRETE, 0.055, 0.18, gone, True)
        f("s", 0, 5.43, z + 0.20, 14.4, 0.90, 0.16, CONCRETE, 0.0)
    f("s", 0, 5.43, h - 0.06, 14.4, 0.90, 0.18, CONCRETE, 0.0)
    for s in (-1, 1):
        f("s", s * 7.08, 5.43, (base + h) / 2 + 0.02, 0.24, 0.94, h - base + 0.12, BOARD, 0.02)
    solid((14.4, 0.9, h - base), (0, -5.45, (h + base) / 2))
    flat_roof(x0, x1, y0, y1, h + 0.1, 0.6, mat=BOARD, cap=CONCRETE)
    for x in (-3.4, 3.8):
        box((2.2, 1.4, 1.2), (x, 1.6, h + 0.68), "MAT_KcMetalGrey", 0.02)
        for i in range(3):
            box((2.0, 0.03, 0.10), (x, 0.88, h + 0.5 + i * 0.25), DARK, 0.0)
    signboard("s", -4.6, 2.6, 3.05, 3.2, 0.40, "SINDICATO DE AGUAS", "MAT_KcSignBlue")
    anchor("light", (0, -4.0, 3.2))
    downpipe("w", 4.5, 7.2, h - 0.3)
