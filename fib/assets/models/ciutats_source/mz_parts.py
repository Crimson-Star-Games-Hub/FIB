"""Elements compartits del kit de M-Zero (Madrid): façanes girades, sèries de finestres, coronaments i figures.

**Gran Vía.** Les façanes-mòdul fan 4 m de fons i 8 o 12 m d'ample: planta baixa de 4,8 m (`PB`) i plantes
de 3,2 m (`FL`), com els `KC_Mod*`. S'encaixen mitgera amb mitgera, a la mateixa línia de façana (y = 0).
"""
from math import atan2, degrees

import bmesh

from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import CORNICE, STRING, L, P  # noqa: F401
from bcn_parts import balustrada, bars, boxes as _boxes  # noqa: F401
from hor_parts import (ash_bed, bull_mark, chain, daub, fire_bowl, hang, ibeam, scrap, spike, strip, torch)  # noqa: F401

GRANITE, SMOKED, PALE = "MAT_KcStoneGranite", "MAT_KcStoneSmoked", "MAT_KcStoneSooted"
BRICK, SOOTY, SLATE = "MAT_KcBrickMadrid", "MAT_KcBrickSooty", "MAT_KcScaleSlate"
RED, ASH, MELT, CRATER = "MAT_KcHordeRed", "MAT_KcHordeAsh", "MAT_KcMeltedSteel", "MAT_KcCraterGlass"
CAPOTE, SAND, SHEET, TIN = "MAT_KcCapoteRed", "MAT_KcArenaSand", "MAT_SheetRusty", "MAT_KcCorrugatedRust"
ZTIN, CAST, PLANK, PLANKG = "MAT_KcCorrugatedZinc", "MAT_KcCastIron", "MAT_KcPlanks", "MAT_KcPlanksGrey"
LEAD, TILE_AZ, RUIN = "MAT_KcLeadSheet", "MAT_KcCabanyalBlue", "MAT_RuinBrick"
FRAME, WARM, CEMENT = "MAT_KcMetalGrey", "MAT_LampWarm", "MAT_KcConcreteStained"
PB, FL, DEPTH = 4.8, 3.2, 4.0


def boxes(face, rows, mat):
    """`boxes` de Barcelona, però una llista buida no fa cap peça."""
    return _boxes(face, rows, mat) if rows else None


# --- Façanes girades --------------------------------------------------------------

class on(group):
    """Façana en qualsevol direcció: la cara 's' local va de `p0` a `p1` (contorn antihorari, l'interior és +Y local).

    Fa servir `.solid()` i `.anchor()`, que sí que segueixen el gir; `.len` és l'amplada.
    """

    def __init__(self, p0, p1, z=0.0):
        d = Vector((p1[0] - p0[0], p1[1] - p0[1], 0))
        self.len, self.yaw = d.length, atan2(d.y, d.x)
        super().__init__(((p0[0] + p1[0]) / 2, (p0[1] + p1[1]) / 2, z), (0, 0, self.yaw))

    def __enter__(self):
        super().__enter__()
        return self

    def solid(self, size, loc, yaw=0.0):
        solid(size, self.m @ Vector(loc), yaw + degrees(self.yaw))

    def anchor(self, kind, loc, yaw=0.0, w=0.0, h=0.0):
        anchor(kind, self.m @ Vector(loc), yaw + degrees(self.yaw), w, h)


def edges(pts):
    """Costats d'un contorn tancat."""
    return list(zip(pts, pts[1:] + pts[:1]))


def ngon(x, y, r, n, turn_=0.0):
    return [(x + r * cos(turn_ + tau * i / n), y + r * sin(turn_ + tau * i / n)) for i in range(n)]


def prism(pts, z0, z1, mat, shade=30.0):
    """Volum recte sobre un contorn (x, y) convex o còncau suau."""
    obj = loft([[(x, y, z) for x, y in pts] for z in (z0, z1)], "Prisma", mat)
    L._shade(obj, shade)
    return add(obj)


def grow(pts, d):
    """Contorn antihorari convex engreixat `d` metres."""
    out, n = [], len(pts)
    for i in range(n):
        a, b, c = (Vector(pts[(i + k) % n]) for k in (-1, 0, 1))
        d0, d1 = (b - a).normalized(), (c - b).normalized()
        n0, n1 = Vector((d0.y, -d0.x)), Vector((d1.y, -d1.x))
        m = (n0 + n1) / max(0.3, 1.0 + n0.dot(n1))
        out.append((b.x + m.x * d, b.y + m.y * d))
    return out


def belt(pts, z, profile, mat):
    """Motllura que envolta tot un contorn antihorari."""
    return sweep(pts, z, closed_profile(profile), mat)


# --- Parets i finestres en sèrie --------------------------------------------------------

def pierced(face, u0, u1, z0, z1, o, mat, holes=(), depth=0.30, glass=GLASS, top=None, marks=(0.0,)):
    """Paret foradada sense cara de darrere, amb un sol vidre darrere de tots els forats: barata per a torres."""
    obj = wall(face, u0, u1, z0, z1, o - depth, o, mat, holes, top, 0.0, marks)
    axis, side = (1, -1 if face == "s" else 1) if face in "sn" else (0, 1 if face == "e" else -1)
    back = side * (o - depth)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.delete(bm, geom=[q for q in bm.faces if all(abs(v.co[axis] - back) < 1e-4 for v in q.verts)], context="FACES")
    bm.to_mesh(obj.data)
    bm.free()
    add(obj)
    if glass and holes:
        a, b = min(h[0] - h[2] / 2 for h in holes) - 0.08, max(h[0] + h[2] / 2 for h in holes) + 0.08
        c, d = min(h[1] - h[3] / 2 for h in holes) - 0.08, max(h[1] + h[3] / 2 for h in holes) + 0.08
        f(face, (a + b) / 2, o - depth + 0.02, (c + d) / 2, b - a, 0.03, d - c, glass, 0.0)
    return obj


def lights(face, holes, o, depth=0.30, frame=FRAME, cols=2, rows=1, bar_=0.06):
    """Marcs i muntants de moltes finestres en una sola malla, a `depth` metres dins de la paret."""
    q, rows_ = o - depth + 0.065, []
    for u, z, w, h in holes:
        for s in (-1, 1):
            rows_.append((u + s * (w - bar_) / 2, q, z, bar_, 0.07, h))
            rows_.append((u, q, z + s * (h - bar_) / 2, w - bar_ * 2, 0.07, bar_))
        rows_ += [(u - w / 2 + w * i / cols, q, z, bar_ * 0.8, 0.055, h - bar_ * 2) for i in range(1, cols)]
        rows_ += [(u, q - 0.004, z - h / 2 + h * i / rows, w - bar_ * 2, 0.045, bar_ * 0.7) for i in range(1, rows)]
    if rows_:
        boxes(face, rows_, frame)


def sills(face, holes, o, mat=GRANITE, out=0.10, over=0.12, t=0.12, head=None):
    """Ampits (i, amb `head`, llindes) de moltes finestres."""
    rows = [(u, o + out / 2 - 0.05, z - h / 2 - t / 2 + 0.02, w + over * 2, out + 0.10, t) for u, z, w, h in holes]
    if head:
        rows += [(u, o + head / 2 - 0.05, z + h / 2 + 0.13, w + over * 2, head + 0.10, 0.26) for u, z, w, h in holes]
    boxes(face, rows, mat)


def ruin_windows(face, holes, o, seed=0, depth=0.30, share=0.35, mats=(PLANKG, SHEET, RUIN, DARK, CAPOTE)):
    """Tapa a l'atzar una part de les finestres: taulons, xapa, totxo, buit fosc o un drap. Torna les que queden senceres."""
    rng, rest = Random(seed), []
    for hole in holes:
        u, z, w, h = hole
        if rng.random() > share:
            rest.append(hole)
            continue
        mat = rng.choice(mats)
        if mat == PLANKG:
            n = rng.randint(2, 4)
            for i in range(n):
                a, t = z - h / 2 + h * (i + 0.6) / n, rng.uniform(-0.12, 0.12)
                add(bar3(place(face, u - w / 2 - 0.08, o + 0.03, a - t), place(face, u + w / 2 + 0.08, o + 0.03, a + t), 0.045, h / n * 0.62, mat, 0.0))
            f(face, u, o - depth + 0.06, z, w - 0.01, 0.03, h - 0.01, DARK, 0.0)
        elif mat == CAPOTE:
            f(face, u, o - depth + 0.06, z, w - 0.01, 0.03, h - 0.01, DARK, 0.0)
            ph = rng.uniform(0, tau)
            sheet(lambda a, b: place(face, u + (a - 0.5) * (w - 0.04), o - depth + 0.14 + 0.05 * sin(a * 11 + ph) * (0.4 + b), z + h / 2 - 0.02 - h * 0.94 * b), 6, 3, 0.012, mat)
        else:
            k = 0.0 if mat == DARK else rng.uniform(0.04, 0.12)
            f(face, u, o - depth + 0.06 + k, z, w - 0.004, 0.05, h - 0.004, mat, 0.0)
    return rest


def grid_holes(us, z0, floors, w, h, step=FL, lift=0.95):
    """Forats iguals a cada planta: `z0` és el terra de la primera i `lift` l'ampit."""
    return [(u, z0 + step * k + lift + h / 2, w, h) for k in range(floors) for u in us]


def dentils(face, u0, u1, o, z, mat, w=0.16, gap=0.18, h=0.18, out=0.14):
    n = max(1, round((u1 - u0) / (w + gap)))
    boxes(face, [(u0 + (u1 - u0) * (i + 0.5) / n, o + out / 2 - 0.02, z, w, out + 0.04, h) for i in range(n)], mat)


def rusticated(face, u0, u1, o, z0, z1, mat=GRANITE, h=0.52, out=0.10, holes=(), seed=0, joint=0.035, long=1.25):
    """Encoixinat de carreus amb la junta rebaixada; respecta els forats [(u, z, w, h)]."""
    n = max(1, round((z1 - z0) / h))
    step, rows, rng = (z1 - z0) / n, [], Random(seed)
    for k in range(n):
        z = z0 + step * (k + 0.5)
        spans = sorted((q[0] - q[2] / 2, q[0] + q[2] / 2) for q in holes if abs(q[1] - z) < q[3] / 2 + step * 0.25)
        a = u0
        for b, c in spans + [(u1, u1)]:
            if b - a > 0.12:
                m = max(1, round((b - a) / long))
                cuts = [a] + [a + (b - a) * (i + (0.32 if k % 2 else -0.0)) / m for i in range(1, m)] + [b]
                rows += [((p + q) / 2, o + out / 2 - 0.03 + rng.uniform(-0.012, 0.012), z, q - p - joint, out + 0.06, step - joint) for p, q in zip(cuts, cuts[1:])]
            a = max(a, c)
    return boxes(face, rows, mat)


def party(w, h, depth=DEPTH, front=0.4, mat=BRICK, roof=ASPHALT, parapet=0.8, cap=GRANITE, collide=True):
    """Tot el que hi ha darrere d'una façana-mòdul: mitgeres, esquena plana i terrat amb ampit."""
    for s in (-1, 1):
        f("s", s * (w / 2 - 0.13), -(front + depth) / 2 + 0.01, (h + parapet) / 2, 0.26, depth - front + 0.02, h + parapet, mat, 0.0)
        f("s", s * (w / 2 - 0.13), -(front + depth) / 2, h + parapet + 0.03, 0.34, depth - front, 0.07, cap, 0.0)
    f("s", 0, -depth + 0.12, (h + parapet) / 2, w - 0.50, 0.24, h + parapet - 0.01, mat, 0.0)
    f("s", 0, -depth + 0.12, h + parapet + 0.025, w - 0.4, 0.32, 0.07, cap, 0.0)
    f("s", 0, -(front + depth) / 2, h - 0.08, w - 0.48, depth - front + 0.02, 0.16, roof, 0.0)
    if h > 8:                      # finestrons de celobert, baixant i taques a l'esquena
        rows = [(u, 4.0 + FL * k + 1.7) for k in range(int((h - 5.5) / FL) + 1) for u in bays(-w / 2 + 0.6, w / 2 - 0.6, 3 if w > 9 else 2)]
        boxes("n", [(u, depth + 0.02, z, 0.80, 0.08, 1.15) for u, z in rows], CEMENT)
        for m, r in ((GLASS, 0), (DARK, 1), (PLANKG, 2)):
            boxes("n", [(u, depth + 0.045, z, 0.62, 0.05, 0.97) for i, (u, z) in enumerate(rows) if (i * 5 + i // 4) % 3 == r], m)
        f("n", w / 2 - 0.55, depth + 0.05, h / 2 + 0.2, 0.12, 0.12, h - 0.4, LEAD, 0.0)
    if collide:
        solid((w, depth, h), (0, depth / 2, h / 2))


def ionic(x, y, z0, z1, r=0.42, mat=PALE, segs=16, base=True, yaw=0.0, collide=True):
    """Columna jònica: basa àtica, fust amb èntasi i capitell de volutes."""
    h = z1 - z0
    turn([(0, 0), (r * 1.34, 0), (r * 1.38, r * 0.12), (r * 1.30, r * 0.26), (r * 1.10, r * 0.32), (r * 1.10, r * 0.42), (r * 1.22, r * 0.50), (r * 1.14, r * 0.62), (r, r * 0.70),
          (r, h * 0.33), (r * 0.86, h - r * 0.92), (r * 0.98, h - r * 0.86), (r * 0.98, h - r * 0.74), (r * 0.88, h - r * 0.70), (r * 1.10, h - r * 0.42), (0, h - r * 0.42)], mat, (x, y, z0), segs=segs, angle=38)
    with group((x, y, z0 + h), (0, 0, yaw)):
        for q in (-1, 1):
            for s in (-1, 1):
                cyl(r * 0.36, r * 0.24, (q * r * 0.98, s * r * 0.80, -r * 0.58), mat, (pi / 2, 0, 0), 10)
            cyl(r * 0.26, r * 1.5, (q * r * 0.98, 0, -r * 0.58), mat, (pi / 2, 0, 0), 8)
        add(L.box((r * 2.5, r * 2.0, r * 0.26), (0, 0, -r * 0.36), mat_name=mat, bevel=0.0))
        add(L.box((r * 2.45, r * 2.45, r * 0.24), (0, 0, -r * 0.12), mat_name=mat, bevel=0.012, segs=1))
        if base:
            add(L.box((r * 2.9, r * 2.9, r * 0.30), (0, 0, -h - r * 0.14), mat_name=mat, bevel=0.012, segs=1))
    if collide:
        solid((r * 2, r * 2, h), (x, y, z0 + h / 2))


def plank_deck(x0, x1, y0, y1, z, n=6, mat=PLANK, seed=0, gap=0.02, t=0.05, along="x", collide=True):
    """Terra de taulons amb la punta desigual; `z` és la cota de dalt."""
    rng = Random(seed)
    for i in range(n):
        a, b = rng.uniform(-0.09, 0.05), rng.uniform(-0.05, 0.09)
        dz = rng.uniform(-0.008, 0.0)
        if along == "x":
            w = (y1 - y0) / n
            add(L.box((x1 - x0 + b - a, w - gap, t), ((x0 + a + x1 + b) / 2, y0 + w * (i + 0.5), z - t / 2 + dz), (0, 0, rng.uniform(-0.004, 0.004)), mat_name=mat, bevel=0.0))
        else:
            w = (x1 - x0) / n
            add(L.box((w - gap, y1 - y0 + b - a, t), (x0 + w * (i + 0.5), (y0 + a + y1 + b) / 2, z - t / 2 + dz), (0, 0, rng.uniform(-0.004, 0.004)), mat_name=mat, bevel=0.0))
    if collide:
        solid((x1 - x0, y1 - y0, 0.16), ((x0 + x1) / 2, (y0 + y1) / 2, z - 0.08))


def tube_rail(a, b, z, h=1.0, mat=RUST, post=1.6):
    """Barana de tub de bastida entre dos punts (x, y)."""
    a, b, up = Vector((*a[:2], z)), Vector((*b[:2], z)), Vector((0, 0, 1))
    n = max(1, round((b - a).length / post))
    bars([[a + up * h, b + up * h], [a + up * h * 0.5, b + up * h * 0.5]] + [[a.lerp(b, i / n) - up * 0.12, a.lerp(b, i / n) + up * (h + 0.05)] for i in range(n + 1)], 0.045, mat, caps=True)


# --- Figures esculpides --------------------------------------------------------------------

def limb(pts, r0, r1, mat, steps=4):
    return tube(pts, r0, mat, steps, 9, r1)


def human(mat, pose="lanza", robe=True):
    """Parts d'una figura clàssica de 2 m, davant a -Y; s'han de fondre amb `fuse`. `pose`: 'ala' (braç alçat), 'riendas' o 'lanza'."""
    out = []
    prof = [(0.92, .19, .14), (1.02, .20, .15), (1.16, .17, .125), (1.30, .20, .135), (1.46, .235, .14), (1.56, .20, .11), (1.62, .08, .075), (1.72, .062, .065)]
    out.append(loft([[(w * cos(tau * i / 18), d * sin(tau * i / 18) - 0.02 * sin(z * 3), z) for i in range(18)] for z, w, d in prof], "Tors", mat))
    head = Vector((0, -0.03, 1.84))
    out.append(L.sphere(0.115, head, mat_name=mat, scale=(0.86, 1.0, 1.22), segments=14, rings=10))
    out.append(L.sphere(0.125, head + Vector((0, 0.035, 0.03)), mat_name=mat, scale=(0.95, 0.95, 1.05), segments=14, rings=10))
    if robe:
        rings = []
        for z, rx, ry, amp in ((0.02, .36, .32, .055), (0.30, .31, .27, .05), (0.65, .25, .21, .035), (0.95, .20, .155, .012), (1.05, .19, .145, .0)):
            rings.append([((rx + amp * (abs(sin(tau * i / 40 * 4.5 + z)) * 1.6 - 1)) * cos(tau * i / 40), (ry + amp * (abs(sin(tau * i / 40 * 4.5 + z)) * 1.6 - 1)) * sin(tau * i / 40) + 0.10 * (1 - z), z) for i in range(40)])
        out.append(loft(rings, "Tunica", mat))
        out.append(limb([(0.09, -0.10, 0.95), (0.13, -0.24, 0.55), (0.12, -0.22, 0.05)], 0.10, 0.06, mat))
    else:
        for s, k in ((-1, -0.16), (1, 0.12)):
            out.append(limb([(s * 0.10, 0, 0.98), (s * 0.13, k * 0.6 - 0.05, 0.52), (s * 0.13, k + 0.02, 0.08)], 0.105, 0.05, mat))
            out.append(limb([(s * 0.13, k + 0.04, 0.05), (s * 0.14, k - 0.16, 0.04)], 0.05, 0.035, mat, 2))
        out.append(loft([[(0.21 * cos(tau * i / 24) * k, 0.17 * sin(tau * i / 24) * k + 0.01 * (i % 2), z) for i in range(24)] for z, k in ((0.68, 1.12), (0.90, 1.05), (1.04, 0.92))], "Faldo", mat))
    arms = {"ala": (((-0.22, 0, 1.50), (-0.36, -0.10, 1.70), (-0.34, -0.16, 2.06)), ((0.22, 0, 1.50), (0.38, -0.02, 1.30), (0.44, -0.18, 1.14))),
            "riendas": (((-0.22, 0, 1.50), (-0.32, -0.12, 1.26), (-0.24, -0.42, 1.24)), ((0.22, 0, 1.50), (0.32, -0.12, 1.26), (0.24, -0.42, 1.28))),
            "lanza": (((-0.22, 0, 1.50), (-0.40, -0.05, 1.32), (-0.44, -0.26, 1.46)), ((0.22, 0, 1.50), (0.33, 0.04, 1.24), (0.26, -0.08, 1.02)))}[pose]
    for pts in arms:
        out.append(limb(pts, 0.070, 0.040, mat))
        out.append(L.sphere(0.052, pts[-1], mat_name=mat, segments=8, rings=6))
    # Mantell que cau de l'espatlla i vola enrere
    out.append(tube([(0.16, 0.06, 1.52), (0.0, 0.17, 1.35), (-0.10, 0.26, 0.95), (-0.05, 0.36, 0.55)], 0.09, mat, 4, 9, 0.12))
    out.append(tube([(-0.14, 0.06, 1.52), (-0.12, 0.19, 1.30), (-0.22, 0.27, 0.90), (-0.24, 0.40, 0.48)], 0.08, mat, 4, 9, 0.11))
    return out


def wing(side, mat, s=1.0, base=(0, 0.12, 1.48)):
    """Ala oberta amb tres fileres de plomes."""
    x, y, z = base
    out = [tube([(x + side * a * s, y + b * s, z + c * s) for a, b, c in ((0.06, 0, 0), (0.42, 0.12, 0.42), (0.72, 0.16, 0.92), (0.80, 0.14, 1.30))], 0.075 * s, mat, 5, 8, 0.03 * s)]
    for row, (n, ln, w, back) in enumerate(((11, 1.02, 0.105, 0.0), (9, 0.62, 0.10, -0.035), (7, 0.34, 0.09, -0.065))):
        for i in range(n):
            t = (i + 0.6) / n
            root = Vector((x + side * (0.10 + 0.70 * t ** 0.9) * s, y + (0.10 * t + back + 0.03) * s, z + (0.02 + 1.22 * t ** 1.35) * s))
            a = radians(-78 + 98 * t)
            tip = root + Vector((side * cos(a) * 0.95, 0.10 - back, sin(a))) * ln * s * (0.72 + 0.42 * t)
            d = (tip - root).normalized()
            q = Vector((-d.z * side, 0, d.x * side)) * w * s
            mid = root.lerp(tip, 0.55)
            pts = [root - q * 0.6, mid - q, tip - q * 0.25, tip + q * 0.25, mid + q, root + q * 0.6]
            out.append(loft([[p + Vector((0, e * s, 0)) for p in pts] for e in (-0.016, 0.016)], "Ploma", mat))
    return out


def horse(mat, rear=0.55, turn_=0.0, stride=0.0):
    """Parts d'un cavall de 1,65 m de creu, cap a -Y, encabritat `rear` radiants; per a `fuse`."""
    out = []
    hip = Vector((0, 0.72, 1.12))
    m = Matrix.Translation(hip) @ Matrix.Rotation(-rear, 4, "X") @ Matrix.Translation(-hip)

    def q(*pts):
        return [m @ Vector(p) for p in pts]
    body_ = ((0.98, 1.20, .10, .12), (0.90, 1.20, .22, .24), (0.70, 1.21, .285, .30), (0.35, 1.17, .27, .29), (-0.05, 1.16, .275, .30), (-0.40, 1.19, .27, .32), (-0.66, 1.24, .22, .27), (-0.80, 1.28, .12, .16))
    out.append(loft([[m @ Vector((w * cos(tau * i / 18), y, z + h * sin(tau * i / 18))) for i in range(18)] for y, z, w, h in body_], "Cos", mat))
    neck = q((0, -0.52, 1.30), (turn_ * 0.10, -0.78, 1.62), (turn_ * 0.24, -0.92, 1.92))
    out.append(tube(neck, 0.235, mat, 5, 12, 0.125))
    h0 = neck[-1]
    nose = h0 + Vector((turn_ * 0.20, -0.50, -0.34))
    out.append(tube([h0 + Vector((0, 0.06, 0.04)), h0.lerp(nose, 0.45), nose], 0.135, mat, 5, 10, 0.075))
    out.append(L.sphere(0.082, nose, mat_name=mat, segments=10, rings=7))
    for s in (-1, 1):
        out.append(tube([h0 + Vector((s * 0.06, 0.05, 0.10)), h0 + Vector((s * 0.085, 0.05, 0.26))], 0.038, mat, 2, 6, 0.008))
    crest = [neck[0] + Vector((0, 0.16, 0.16)), neck[1] + Vector((0, 0.17, 0.08)), neck[2] + Vector((0, 0.10, 0.14)), neck[2] + Vector((0, -0.08, 0.14))]
    for k in range(3):
        out.append(tube([p + Vector((0.05 * (k - 1), 0.04 * (k % 2), 0)) for p in crest], 0.055, mat, 5, 6, 0.035))
    # Potes de darrere clavades a terra; les de davant, plegades a l'aire
    for s, d in ((-1, stride), (1, -stride)):
        out.append(tube([(s * 0.16, 0.66, 1.20), (s * 0.19, 0.55 + d, 0.86), (s * 0.18, 0.92 + d, 0.55), (s * 0.18, 0.84 + d, 0.12)], 0.175, mat, 5, 10, 0.055))
        out.append(tube([(s * 0.18, 0.84 + d, 0.14), (s * 0.18, 0.80 + d, 0.05)], 0.062, mat, 2, 8, 0.085))
        k = 0.12 * s
        fore = q((s * 0.15, -0.50, 1.08), (s * 0.17, -0.80 + k, 0.92))
        knee = fore[1]
        out.append(tube([fore[0], knee], 0.125, mat, 4, 9, 0.066))
        shin = knee + Vector((0, 0.10 - k, -0.40)) if rear > 0.3 else knee + Vector((0, 0.04, -0.50))
        out.append(tube([knee, shin, shin + Vector((0, 0.09 if rear > 0.3 else -0.02, -0.08))], 0.062, mat, 3, 8, 0.066))
    out.append(tube(q((0, 0.94, 1.30), (0.03, 1.16, 1.28), (0.05, 1.28, 0.95), (0.02, 1.24, 0.60)), 0.07, mat, 5, 8, 0.10))
    return out


def sculpt(parts, mat, loc, yaw=0.0, s=1.0, faces=2600, voxel=0.03):
    """Fon les parts en una sola pell i la col·loca."""
    obj = fuse(parts, mat, voxel, faces, 3)
    obj.location, obj.rotation_euler, obj.scale = loc, (0, 0, yaw), (s, s, s)
    return add(obj)


def almenas(face, u0, u1, o, z, pitch=0.88, w=0.44, t=0.36, h=0.42, cap=0.22, mat=BRICK, capmat=PALE):
    """Merlets amb caputxa, a pas constant perquè continuïn d'un costat a l'altre; només dues malles."""
    n = max(1, round((u1 - u0) / pitch))
    us = [u0 + (u1 - u0) * (i + 0.5) / n for i in range(n)]
    boxes(face, [(u, o - t / 2, z + h / 2, w, t, h) for u in us], mat)
    bm = bmesh.new()
    for u in us:
        base_ = [bm.verts.new(place(face, u + a * (w / 2 + 0.035), o - t / 2 + b * (t / 2 + 0.035), z + h - 0.01)) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        tip = bm.verts.new(place(face, u, o - t / 2, z + h + cap))
        bm.faces.new(base_)
        for i in range(4):
            bm.faces.new((base_[i], base_[(i + 1) % 4], tip))
    obj = new_object(bm, "Caputxes", capmat)
    L._shade(obj, 20.0)
    return add(obj)
