"""Deixalles: bosses, papers, mobles trencats i foc apagat."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import P, add, bar, box, carton, cushion, cyl, group, merge, pipe, ring, sheet, turn
from pilot_car import loft
from res_runa_lib import (GYPSUM, PINE, RUST, blob, chunk, dome, ground, hollow, jag, lump, n3, paper, plank, plate, rag, rest, shard, strew, terrain, timber,
                          trash_bag)

FAMILY = "runa"
DIRT = ["brutícia", "carrer", "interior", "abandonat"]
BAG, BAG2, BAG3 = "MAT_TrashBagBlack", "MAT_TrashBagDusty", "MAT_TrashBagGreen"
TIN = ("MAT_FnZinc", "MAT_FnRust", "MAT_RvPaintMaroon", "MAT_RvPaintForest")


def can(loc, rot, seed, r=0.037, h=0.11):
    """Llauna oberta i bonyeguda, amb la tapa aixecada."""
    rng = random.Random(seed)
    m = TIN[seed % len(TIN)]
    with group(loc, rot):
        rows = []
        n = 14
        dent = rng.uniform(0, tau)
        for z, k in ((0, 0.90), (0.002, 1), (0.004, 1.0), (h * 0.3, 0.985), (h * 0.55, 0.985), (h - 0.003, 1.0), (h, 0.98), (h, 0.92), (h * 0.45, 0.90), (0.006, 0.90)):
            row = []
            for i in range(n):
                q = tau * i / n
                d = 1 - 0.28 * rng.random() * 0 - 0.24 * max(0, cos(q - dent)) ** 3 * sin(pi * min(1, max(0, z / h))) ** 1
                row.append((cos(q) * r * k * d, sin(q) * r * k * d, z))
            rows.append(row)
        o = loft(rows, "Llauna", m)
        L._shade(o, 40.0)
        add(o)
        if seed % 2 == 0:
            with group((-r * 0.9, 0, h), (0, -1.1 - 0.4 * rng.random(), 0)):
                cyl(r * 0.88, 0.0012, (r * 0.9, 0, 0), "MAT_FnZinc", segs=14)


def flask(loc, rot, seed, r=0.036, h=0.27, broken=False):
    m = ("MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnGlassDirty")[seed % 3]
    with group(loc, rot):
        if broken:
            rows = []
            for z, k in ((0, 0.9), (0.004, 1), (h * 0.25, 1), (h * 0.34, 1), (h * 0.34, 0.93), (0.012, 0.92)):
                rows.append([(cos(tau * i / 14) * r * k, sin(tau * i / 14) * r * k, z + (0.045 * n3(i * 1.9, seed) if z > h * 0.3 else 0)) for i in range(14)])
            o = loft(rows, "Ampolla", m)
            L._shade(o, 40.0)
            add(o)
        else:
            turn([(0, 0.006), (r * 0.7, 0.0), (r * 0.98, 0.004), (r, 0.012), (r, h * 0.55), (r * 0.86, h * 0.65), (r * 0.40, h * 0.77), (r * 0.34, h * 0.94), (r * 0.42, h * 0.95), (r * 0.42, h), (r * 0.26, h), (r * 0.24, h * 0.8), (0, h * 0.72)], m, segs=14)


def _can_lying(x, y, z, yaw, seed):
    can((x, y, z + 0.037), (pi / 2, 0, yaw), seed)


def _bottle_lying(x, y, z, yaw, seed, broken=False):
    flask((x, y, z + 0.036), (pi / 2, 0, yaw), seed, broken=broken)


def bags():
    spots = ((-0.42, 0.12, 0.0, 0.31, BAG), (0.16, 0.18, 0.0, 0.34, BAG2), (0.62, 0.02, 0.0, 0.27, BAG), (-0.14, -0.30, 0.0, 0.28, BAG3), (0.36, -0.34, 0.0, 0.25, BAG), (-0.14, 0.16, 0.30, 0.28, BAG), (0.38, 0.06, 0.32, 0.25, BAG2))
    for i, (x, y, z, r, m) in enumerate(spots):
        trash_bag((x, y, z), r, m, i + 1, (0, 0, i * 1.3) if z == 0 else (0.22 * (-1) ** i, 0.3 * (-1) ** i, i))
    # Una bossa rebentada que vessa
    trash_bag((-0.78, -0.20, 0.13), 0.24, BAG2, 11, (1.25, 0.1, 0.5), 0.75)
    _can_lying(-0.66, -0.60, 0, 0.7, 2)
    _can_lying(-0.88, -0.66, 0, 2.2, 5)
    _bottle_lying(-0.50, -0.62, 0, 1.1, 0)
    for i in range(6):
        paper(0.16, 0.22, (-0.70 + 0.11 * i, -0.52 - 0.07 * (i % 3), 0.002 + 0.002 * i), i * 1.7, "MAT_FnPaperOld" if i % 2 else "MAT_FnPaper", i)
    ground()


def heap():
    """Munt barrejat: bosses, caixes, draps, llaunes, un pneumàtic i trossos de moble."""
    fn = dome(0.95, 0.72, 0.38, 5, 0.3)
    terrain(fn, -1.1, 1.1, -0.9, 0.9, 24, 20, "MAT_FnSoil")
    trash_bag((-0.30, 0.18, 0.18), 0.28, BAG, 3, (0.2, -0.2, 0.4))
    trash_bag((0.48, -0.10, 0.10), 0.26, BAG2, 4, (0.1, 0.35, 1.4))
    trash_bag((-0.62, -0.32, 0.02), 0.23, BAG3, 7, (-0.1, -0.3, 2.4))
    with group((0.20, 0.32, 0.30), (0.25, -0.35, 0.5)):
        carton((0.40, 0.30, 0.26), (0, 0, 0), 0, open_=True, seed=2)
    with group((-0.02, -0.40, 0.17), (0.30, 0.10, -0.4)):
        carton((0.34, 0.26, 0.18), (0, 0, 0), 0, seed=5)
    # Pneumàtic mig enterrat
    with group((0.72, 0.30, 0.20), (0.9, 0.3, 0.4)):
        hollow(turn([(0.17, -0.08), (0.20, -0.095), (0.27, -0.09), (0.295, -0.06), (0.30, 0), (0.295, 0.06), (0.27, 0.09), (0.20, 0.095), (0.17, 0.08), (0.185, 0.06), (0.25, 0.05), (0.265, 0), (0.25, -0.05), (0.185, -0.06), (0.17, -0.08)], "MAT_FnRubber", segs=28))
    rag(lambda u, v: (-0.55 + 0.75 * u, -0.10 + 0.45 * v, max(0.0, fn(-0.55 + 0.75 * u, -0.10 + 0.45 * v)) + 0.035 + 0.05 * sin(u * 9 + v * 4) * 0.6), 14, 9, "MAT_RvBurlap", 0.006, 3, 0.10)
    rag(lambda u, v: (0.25 + 0.55 * u, -0.72 + 0.40 * v, max(0.0, fn(0.25 + 0.55 * u, -0.72 + 0.40 * v)) + 0.03 + 0.03 * sin(u * 11 + v * 3)), 11, 8, "MAT_RvCanvasRed", 0.005, 6, 0.10)
    plank((-0.85, 0.42, 0.08), (0.05, 0.12, 0.72), 0.10, 0.022, "MAT_RvWoodWhite", 4)
    plank((-0.10, -0.72, 0.03), (0.75, -0.42, 0.24), 0.08, 0.02, "MAT_FnOak", 7)
    rng = random.Random(6)
    for i in range(13):
        q, r = rng.uniform(0, tau), 0.35 + 0.65 * rng.random()
        x, y = cos(q) * r, sin(q) * r * 0.78
        z = max(0, fn(x, y)) + 0.005
        (_can_lying if i % 3 else _bottle_lying)(x, y, z, rng.uniform(0, 6), i)
    for i in range(12):
        q, r = rng.uniform(0, tau), rng.random() ** 0.5
        x, y = cos(q) * r * 1.0, sin(q) * r * 0.78
        paper(0.18, 0.25, (x, y, max(0, fn(x, y)) + 0.02), rng.uniform(0, 6), ("MAT_FnPaperOld", "MAT_FnPaper", "MAT_FnCard")[i % 3], i, 0.05)
    merge({"MAT_RvPaintMaroon": "MAT_FnRust", "MAT_RvPaintForest": "MAT_FnZinc", "MAT_FnGlassDirty": "MAT_FnGlassGreen", "MAT_FnTape": "MAT_FnPaperOld", "MAT_FnPaper": "MAT_FnPaperOld"})
    ground()


def _flat_box(w, d, h, loc, rot, seed):
    """Capsa desplegada: cos i solapes en una peça, amb plecs i una punta aixecada."""
    rng = random.Random(seed)
    pts = [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]
    with group(loc, rot):
        rows = [(-d / 2 - h, 0.92), (-d / 2 - 0.004, 0.97), (-d / 2, 1.0), (0, 1.0), (d / 2, 1.0), (d / 2 + 0.004, 0.97), (d / 2 + h, 0.92)]
        lift = rng.uniform(0.02, 0.10)

        def fn(u, v):
            k = v * (len(rows) - 1)
            i = min(int(k), len(rows) - 2)
            y = rows[i][0] + (rows[i + 1][0] - rows[i][0]) * (k - i)
            s = rows[i][1] + (rows[i + 1][1] - rows[i][1]) * (k - i)
            z = lift * max(0, abs(y) - d / 2) / h * (1 if y > 0 else 0.3) + 0.012 * n3(u * 2.5, v * 2.5, seed)
            return ((u - 0.5) * w * s, y, z)
        sheet(fn, 8, 12, 0.005, "MAT_FnCard", 30.0)
        # Cinta d'embalar pel mig i un quadre imprès
        with group((0, 0, 0.0028)):
            sheet(lambda u, v: ((u - 0.5) * 0.05 + 0.02, (v - 0.5) * (d * 0.96), 0.0015 + 0.012 * n3((0.5 + ((u - 0.5) * 0.05 + 0.02) / w) * 2.5, 0.5 * 2.5 + (v - 0.5) * 0.8, seed)), 1, 6, 0.002, "MAT_FnTape", 30.0)
    _ = pts


def cardboard():
    for i, (x, y, w, d, h, a, t) in enumerate(((0.0, 0.05, 0.72, 0.46, 0.20, 0.15, 0.0), (0.18, -0.12, 0.56, 0.40, 0.16, 1.2, 0.02), (-0.28, 0.12, 0.60, 0.34, 0.15, -0.5, -0.02), (0.05, 0.02, 0.48, 0.36, 0.14, 2.2, 0.03), (-0.10, -0.14, 0.52, 0.30, 0.12, 0.8, -0.03))):
        _flat_box(w, d, h, (x, y, 0.012 + 0.024 * i), (t, -t * 0.7, a), i + 1)
    ground(0.0)


def newspapers():
    """Diaris vells: un plec obert, fulls solts rebregats i un feix lligat."""
    rng = random.Random(3)
    for k in range(9):
        q, r = rng.uniform(0, tau), rng.random() ** 0.6
        x, y, a = cos(q) * r * 0.62, sin(q) * r * 0.44, rng.uniform(0, tau)
        with group((x, y, 0.004 + 0.0057 * k), (0.012 * sin(k * 2.0 + 1), 0.010 * cos(k * 3.0), a)):
            w, h = 0.56, 0.38
            amp = rng.uniform(0.01, 0.035)
            sheet(lambda u, v, k=k, amp=amp: ((u - 0.5) * w, (v - 0.5) * h, 0.004 + amp * abs(sin((u - 0.5) * pi)) * 0.5 + amp * 0.8 * (0.5 + 0.5 * n3(u * 3, v * 3, k))), 8, 5, 0.0025, "MAT_FnPaperOld" if k % 3 == 0 else "MAT_FnPaper", 50.0)
            # Columnes de text i foto: taques d'impremta fines que segueixen el full
            for c, (u0, u1, v0, v1) in enumerate(((0.05, 0.45, 0.84, 0.92), (0.05, 0.23, 0.10, 0.76), (0.27, 0.45, 0.44, 0.76), (0.56, 0.72, 0.08, 0.90), (0.76, 0.94, 0.08, 0.52))):
                sheet(lambda u, v, k=k, amp=amp, q=(u0, u1, v0, v1): ((q[0] + (q[1] - q[0]) * u - 0.5) * w, (q[2] + (q[3] - q[2]) * v - 0.5) * h, 0.0066 + amp * abs(sin((q[0] + (q[1] - q[0]) * u - 0.5) * pi)) * 0.5 + amp * 0.8 * (0.5 + 0.5 * n3((q[0] + (q[1] - q[0]) * u) * 3, (q[2] + (q[3] - q[2]) * v) * 3, k))), 2, 3, 0.0012, "MAT_FnInk" if c == 0 else "MAT_FnGrey", 50.0)
    for i, (x, y) in enumerate(((0.52, 0.30), (-0.55, -0.32), (0.10, 0.48))):
        lump(0.075, 0.065, 0.06, (x, y, 0.0), "MAT_FnPaperOld", i + 3, n=12, m=7, rough=0.42, freq=3.4, angle=25)
    with group((0.46, -0.30, 0.0), (0, 0, 0.35)):
        for i in range(9):
            with group((rng.uniform(-0.006, 0.006), rng.uniform(-0.006, 0.006), 0.014 * i + 0.008), (0, 0, rng.uniform(-0.05, 0.05))):
                cushion((0.29, 0.21, 0.0135), (0, 0, 0), "MAT_FnPaperOld" if i % 3 else "MAT_FnPaper", 0.05, r=0.005, wrinkle=0.002, n=6, seed=i)
        for a, b in (((0.0, -0.108), (0.0, 0.108)), ((-0.148, 0.0), (0.148, 0.0))):
            pipe([(a[0], a[1], 0.004), (a[0] * 1.01, a[1] * 1.01, 0.132), (b[0] * 1.01, b[1] * 1.01, 0.132), (b[0], b[1], 0.004)], 0.003, "MAT_RvRope", 0.01, 6, 2)
    ground(0.0)


def papers():
    """Documents i carpetes caigudes d'un arxiu."""
    rng = random.Random(7)
    for k in range(34):
        q, r = rng.uniform(0, tau), rng.random() ** 0.62
        paper(0.21, 0.297, (cos(q) * r * 0.80, sin(q) * r * 0.55, 0.0015 + 0.0016 * k), rng.uniform(0, tau), ("MAT_FnPaper", "MAT_FnPaperOld", "MAT_FnPaper", "MAT_RvPlasticPink")[k % 4 if k % 12 == 3 else k % 3], k, 0.030)
    for i, (x, y, a, o_) in enumerate(((-0.25, 0.10, 0.4, 0.35), (0.35, -0.18, 2.1, 0.14), (0.12, 0.34, -0.9, 0.55))):
        with group((x, y, 0.060 + 0.008 * i), (0.03, -0.04, a)):
            box((0.235, 0.32, 0.0025), (0, 0, 0), "MAT_FnFolder", 0.0)
            for j in range(4):
                box((0.21, 0.297, 0.0025), (0.004 * j - 0.004, 0.006 * (j % 2), 0.004 + 0.0032 * j), "MAT_FnPaper", 0.0, (0, 0, 0.03 * (j - 1)))
            with group((-0.1175, 0, 0.018), (0, -o_, 0)):
                box((0.235, 0.32, 0.0025), (0.1175, 0, 0), "MAT_FnFolder", 0.0)
                box((0.08, 0.035, 0.0018), (0.13, 0.05, 0.0018), "MAT_FnPaper", 0.0)
    # Arxivador de palanca obert
    with group((-0.52, -0.26, 0.05), (0.10, 0.08, 0.7)):
        box((0.29, 0.32, 0.004), (0.0, 0, 0.0), "MAT_FnBookGreen", 0.0)
        box((0.004, 0.32, 0.075), (-0.145, 0, 0.037), "MAT_FnBookGreen", 0.0)
        for s in (-1, 1):
            pipe([(-0.09, s * 0.04, 0.0), (-0.09, s * 0.04, 0.045), (-0.045, s * 0.04, 0.045), (-0.045, s * 0.04, 0.0)], 0.0028, "MAT_FnSteel", 0.02, 6, 3)
        for j in range(5):
            box((0.21, 0.297, 0.003), (0.02 + 0.003 * j, 0, 0.005 + 0.0035 * j), "MAT_FnPaperOld", 0.0, (0, 0, 0.012 * (j - 2)))
    ground(-0.004)


def cans_bottles():
    rng = random.Random(5)
    pts = []
    k = 0
    while len(pts) < 19 and k < 400:
        k += 1
        q, r = rng.uniform(0, tau), rng.random() ** 0.6
        x, y = cos(q) * r * 0.62, sin(q) * r * 0.45
        if all((x - a) ** 2 + (y - b) ** 2 > 0.155 ** 2 for a, b in pts):
            pts.append((x, y))
    for i, (x, y) in enumerate(pts):
        a = rng.uniform(0, tau)
        if i % 5 == 0:
            can((x, y, 0), (0, 0, a), i)
        elif i % 5 in (1, 3):
            _can_lying(x, y, 0, a, i)
        elif i % 5 == 2:
            _bottle_lying(x, y, 0, a, i)
        else:
            flask((x, y, 0), (0, 0, a), i, broken=i % 2 == 0)
    for i in range(16):
        q, r = rng.uniform(0, tau), rng.random() ** 0.6
        shard((cos(q) * r * 0.55, sin(q) * r * 0.4, 0.001 + 0.0007 * i), rng.uniform(0.012, 0.035), ("MAT_FnGlassGreen", "MAT_FnGlassAmber")[i % 2], i)
    ground()


def _chair(parts="abcdlrsk", W="MAT_FnWalnut", seat="MAT_FnVinylRust", split=False):
    """Cadira de cuina; `parts` diu quines peces té: potes a b c d, respatller l r, seient s, barrots k."""
    for k, (x, y) in {"a": (-0.18, -0.18), "b": (0.18, -0.18)}.items():
        if k in parts:
            pipe([(x, y, 0.42), (x * 1.06, y * 1.08, 0.0)], 0.019, W, 0, 10, 1, 0.013)
    for k, s in (("c", -1), ("d", 1)):
        if k in parts:
            timber((s * 0.175, 0.19, 0.0), (s * 0.175, 0.17, 0.46), 0.030, 0.036, W, 4, 0.0, (False, False))
            timber((s * 0.175, 0.17, 0.44), (s * 0.165, 0.25, 0.90 if (s > 0 or not split) else 0.66), 0.030, 0.034, W, 5 + s, 0.05, (False, split and s < 0))
    if "s" in parts:
        for y in (-0.185, 0.172):
            box((0.36, 0.022, 0.055), (0, y, 0.415), W, 0.004)
        for s in (-1, 1):
            box((0.022, 0.34, 0.052), (s * 0.182, -0.005, 0.414), W, 0.004)
        cushion((0.41, 0.40, 0.045), (0, -0.01, 0.462), seat, 0.5, r=0.022, wrinkle=0.004, n=9, sag=0.012)
    if "r" in parts:
        for z, h in ((0.84, 0.085), (0.66, 0.05)):
            y = 0.17 + (z - 0.44) * 0.174
            sheet(lambda u, v, y=y, z=z, h=h: ((u - 0.5) * 0.345, y + 0.030 * sin(pi * u), z + (v - 0.5) * h), 8, 2, 0.014, W, 40.0)
    if "k" in parts:
        for y in (-0.19, 0.185):
            pipe([(-0.185, y, 0.20), (0.185, y, 0.20)], 0.009, W, 0, 8, 1)


def chair_broken():
    """Cadira tombada amb una pota arrencada i el seient esbudellat."""
    first = len(P)
    with group((0.02, 0.20, 0.205), (0.0, pi / 2 + 0.06, 0.45)):
        with group((0, 0, -0.36)):
            _chair("acdlrs", split=True)
            rag(lambda u, v: (-0.10 + 0.20 * u, -0.10 + 0.17 * v, 0.488 + 0.03 * sin(pi * u) * sin(pi * v)), 7, 6, "MAT_FnFoam", 0.012, 4, 0.05, 0.010)
    rest(first)
    pipe([(-0.42, -0.42, 0.018), (-0.08, -0.52, 0.020)], 0.018, "MAT_FnWalnut", 0, 10, 1, 0.013)
    pipe([(0.16, -0.46, 0.012), (0.44, -0.30, 0.012)], 0.010, "MAT_FnWalnut", 0, 8, 1)
    for i in range(7):
        a = i * 1.9
        plank((-0.10 + 0.05 * i, -0.34 + 0.05 * (i % 3), 0.006), (-0.10 + 0.05 * i + 0.07 * cos(a), -0.34 + 0.05 * (i % 3) + 0.07 * sin(a), 0.007), 0.012, 0.008, "MAT_FnWalnut", i)
    for i in range(5):
        lump(0.035, 0.03, 0.022, (-0.25 + 0.09 * i, -0.18 - 0.04 * (i % 2), 0), "MAT_FnFoam", i, n=9, m=5, rough=0.4)
    ground()


def _table_half(s, W):
    """Mitja taula de menjador; `s` és el costat de les potes i x = 0 la fractura estellada."""
    pts = [(0, -0.42), (s * 0.74, -0.42), (s * 0.78, -0.38), (s * 0.78, 0.38), (s * 0.74, 0.42), (0, 0.42)]
    if s < 0:
        pts = pts[::-1]
    br = [False] * 6
    br[5] = True
    plate(jag(pts, br, 0.045, 0.045, 4 + s), 0.028, W, 3, 0.004)
    for y in (-0.33, 0.33):
        turn([(0, 0), (0.017, 0), (0.021, 0.05), (0.026, 0.30), (0.020, 0.52), (0.030, 0.56), (0.026, 0.60), (0.034, 0.64), (0.034, 0.715), (0, 0.715)], W, (s * 0.66, y, -0.712), segs=12)
    for y in (-0.33, 0.33):
        timber((s * 0.62, y, -0.045), (s * 0.06, y, -0.045), 0.022, 0.085, W, 7, 0.05, (False, True))
    box((0.022, 0.62, 0.085), (s * 0.66, 0, -0.045), W, 0.003)


def table_split():
    """Taula partida pel mig, amb la vaixella trencada al sot."""
    W = "MAT_FnOak"
    th = 0.80
    for s in (-1, 1):
        # Cada meitat bascula sobre les seves potes fins que la fractura toca terra
        with group((s * 0.985, 0, 0.0), (0, -s * th, 0)):
            with group((-s * 0.66, 0, 0.712)):
                _table_half(s, W)
    rng = random.Random(4)
    for i in range(18):
        q, r = rng.uniform(0, tau), rng.random() ** 0.6
        shard((cos(q) * r * 0.40, sin(q) * r * 0.50, 0.001 + 0.0009 * i), rng.uniform(0.02, 0.055), "MAT_FnPorcelain", i, (rng.uniform(-0.1, 0.1), rng.uniform(-0.1, 0.1), 0), 0.005)
    turn([(0, 0.0), (0.055, 0.0), (0.075, 0.006), (0.125, 0.020), (0.123, 0.024), (0.072, 0.010), (0, 0.007)], "MAT_FnPorcelain", (0.02, -0.56, 0.0), segs=28)
    _bottle_lying(-0.12, 0.52, 0, 0.8, 0)
    for i in range(9):
        a = i * 2.1
        plank((0.12 * cos(a), -0.2 + 0.05 * i, 0.007), (0.12 * cos(a) + 0.14 * cos(a * 1.7), -0.2 + 0.05 * i + 0.14 * sin(a * 1.7), 0.009), 0.018, 0.010, W, i)
    ground()


def furniture_pile():
    """Mobles apilats com una barricada: taula de costat, calaixera, cadires i un somier."""
    W = "MAT_FnWalnut"
    # Calaixera sense un calaix
    with group((-0.62, 0.10, 0.0), (0, 0, 0.12)):
        w, d, h = 0.86, 0.44, 0.84
        for s in (-1, 1):
            box((0.024, d, h), (s * (w / 2 - 0.012), 0, h / 2), W, 0.004)
        box((w + 0.03, d + 0.03, 0.028), (0, -0.003, h + 0.013), W, 0.006)
        box((w - 0.046, 0.010, h - 0.03), (0, d / 2 - 0.007, h / 2), "MAT_RvPlywood", 0.0)
        for i in range(4):
            z = 0.12 + i * 0.196
            box((w - 0.046, d - 0.03, 0.016), (0, -0.003, z - 0.088), W, 0.002)
            if i == 2:
                box((w - 0.07, 0.012, 0.10), (0, 0.18, z), "MAT_FnShadow", 0.0)
                continue
            out = (0.0, 0.16, 0, 0.05)[i]
            box((w - 0.056, 0.022, 0.172), (0, -d / 2 + 0.010 - out, z + 0.006), "MAT_FnTeak", 0.006)
            if out:
                for s in (-1, 1):
                    box((0.012, d - 0.06, 0.13), (s * (w / 2 - 0.045), 0.0 - out + 0.01, z), "MAT_FnPine", 0.001)
                box((w - 0.10, d - 0.06, 0.008), (0, 0.01 - out, z - 0.055), "MAT_FnPine", 0.0)
            for s in (-1, 1):
                turn([(0, 0), (0.008, 0), (0.007, 0.012), (0.016, 0.020), (0.014, 0.028), (0, 0.030)], "MAT_FnBrass", (s * 0.22, -d / 2 - out, z + 0.006), (pi / 2, 0, 0), 12)
    # Taula tombada de costat, amb les potes enfora
    with group((0.62, 0.28, 0.44), (-pi / 2 + 0.10, 0.06, -0.10)):
        box((1.25, 0.82, 0.030), (0, 0, 0), "MAT_FnOak", 0.006)
        for x in (-0.54, 0.54):
            for y in (-0.33, 0.33):
                timber((x, y, -0.01), (x, y, -0.70), 0.052, 0.052, "MAT_FnOak", 3, 0.0, (False, False))
            box((0.024, 0.60, 0.08), (x, 0, -0.054), "MAT_FnOak", 0.003)
        for y in (-0.33, 0.33):
            box((1.03, 0.022, 0.08), (0, y, -0.054), "MAT_FnOak", 0.003)
    # Cadires encavalcades a sobre
    with group((-0.62, 0.02, 1.335), (pi, 0.0, 0.5)):
        _chair("abcdrsk", "MAT_FnWalnut", "MAT_FnVinylGreen")
    with group((0.42, -0.42, 0.19), (0.10, -pi / 2 + 0.10, 0.35)):
        with group((0, 0, -0.30)):
            _chair("abcdrsk", "MAT_FnTeak", "MAT_FnVinylRust")
    # Somier recolzat al darrere
    with group((0.05, 0.66, 0.02), (0.30, 0, 0.03)):
        with group((0, 0, 0)):
            for x in (-0.92, 0.92):
                box((0.035, 0.035, 1.34), (x, 0, 0.67), RUST, 0.004)
            for z in (0.02, 1.32):
                box((1.81, 0.031, 0.031), (0, 0, z), RUST, 0.004)
            for i in range(13):
                x = -0.80 + i * 0.133
                pipe([(x, 0, 0.03), (x + 0.02, 0.03 + 0.02 * sin(i), 0.65), (x, 0, 1.31)], 0.005, "MAT_FnIron", 0.2, 5, 2)
            for i in range(7):
                z = 0.18 + i * 0.165
                pipe([(-0.91, 0, z), (0, 0.045, z + 0.01 * sin(i * 2)), (0.91, 0, z)], 0.004, "MAT_FnIron", 0.3, 5, 2)
    plank((-0.95, -0.46, 0.02), (0.05, -0.62, 0.03), 0.10, 0.02, "MAT_FnPine", 3)
    ground()


def shelf():
    """Prestatgeria de fusta caiguda de cara sobre els seus llibres."""
    from furn_lib import book
    W = "MAT_FnTeak"
    w, h, d = 0.90, 1.80, 0.28
    first = len(P)
    with group((0.0, 0.92, 0.16), (pi / 2 - 0.10, 0.02, 0.04)):
        for s in (-1, 1):
            box((0.022, d, h), (s * (w / 2 - 0.011), 0, h / 2), W, 0.003)
        box((w - 0.05, 0.008, h * 0.93), (0, d / 2 - 0.006, h / 2), "MAT_RvPlywood", 0.0)
        for i, z in enumerate((0.05, 0.42, 0.78, 1.14, 1.48, h - 0.014)):
            if i == 3:
                with group((-w / 2 + 0.03, 0, z), (0, 0.42, 0)):
                    box((w - 0.10, d - 0.02, 0.020), ((w - 0.10) / 2, 0, 0), W, 0.002)
                continue
            box((w - 0.042, d - 0.012, 0.020), (0, 0, z), W, 0.002)
    rest(first)
    rng = random.Random(9)
    mats = ("MAT_FnBookRed", "MAT_FnBookGreen", "MAT_FnBookTan", "MAT_FnBookBlue", "MAT_FnBookCream")
    # Dues piles de llibres que aguanten el capdamunt
    for x in (-0.30, 0.26):
        for i in range(4):
            with group((x, -0.70, 0.018 + 0.034 * i), (0, pi / 2, 0)):
                with group((0, 0, 0), (0.4 * i + x, 0, 0)):
                    book(0.032, 0.17, 0.23, mats[(i + (x > 0)) % 5], False)
    placed = []
    for i in range(26):
        # Cap llibre no en travessa cap altre
        for _ in range(80):
            x, y = rng.uniform(-0.90, 0.90), rng.uniform(-1.32, 0.60)
            if y > -0.98 and abs(x) < 0.5:
                x = (0.58 + 0.34 * rng.random()) * (1 if x > 0 else -1)
            if all((x - a) ** 2 + (y - b) ** 2 > 0.285 ** 2 for a, b in placed):
                break
        else:
            continue
        placed.append((x, y))
        t = rng.uniform(0.022, 0.045)
        with group((x, y, t / 2 + 0.004 + 0.0013 * (i % 9)), (rng.uniform(-0.05, 0.05), pi / 2 + rng.uniform(-0.05, 0.05), 0)):
            with group((0, 0, 0), (rng.uniform(0, tau), 0, 0)):
                book(t, rng.uniform(0.13, 0.18), rng.uniform(0.18, 0.24), mats[i % 5], i % 3 == 0)
    for i in range(9):
        paper(0.14, 0.20, (rng.uniform(-0.8, 0.8), -1.1 + 0.12 * rng.uniform(-1.5, 2), 0.003 + 0.0015 * i), rng.uniform(0, 6), "MAT_FnPaperOld", i)
    ground()


def mattress():
    """Matalàs podrit, amb la vora esqueixada, l'escuma i les molles a l'aire."""
    with group((0, 0, 0.105), (0, 0.01, 0.05)):
        cushion((0.92, 1.86, 0.19), (0, 0, 0), "MAT_FnTicking", 0.05, r=0.07, wrinkle=0.030, n=16, piping="MAT_FnBookBlue", seed=4, sag=0.055)
        for i in range(9):
            x, y = (-0.26, 0.0, 0.26)[i % 3], (-0.55, 0.0, 0.55)[i // 3]
            cyl(0.013, 0.006, (x, y, 0.062), "MAT_FnBookTan", segs=10)
        for i, (x, y, rx, ry) in enumerate(((0.10, 0.42, 0.24, 0.30), (-0.15, -0.35, 0.26, 0.20))):
            pts = jag(blob(rx, ry, i + 5, 14, 0.35), None, 0.06, 0.012, i)
            top = lambda x_, y_: 0.095 * (1 + 0.05 * (1 - (x_ / 0.46) ** 2) * (1 - (y_ / 0.93) ** 2)) - 0.055 * (1 - (x_ / 0.46) ** 2) * (1 - (y_ / 0.93) ** 2)
            rows = []
            for k in (0.05, 0.5, 1.0):
                rows.append([(x + p.x * k, y + p.y * k, top(x + p.x * k, y + p.y * k) + 0.022 * (1 - k ** 6) + 0.004) for p in pts])
            rows = [[(a, b, c - 0.05) for a, b, c in rows[-1]]] + rows[::-1]
            o = loft(rows, "Taca", "MAT_FnStain")
            L._shade(o, 80.0)
            add(o)
        # Estrip amb escuma i tres molles
        rag(lambda u, v: (0.20 + 0.27 * u, -0.86 + 0.30 * v, 0.085 + 0.045 * sin(pi * u) * sin(pi * v)), 8, 8, "MAT_FnFoam", 0.030, 3, 0.06, 0.022)
        for i, (x, y, k) in enumerate(((0.30, -0.80, 0.15), (0.38, -0.66, 0.11), (0.24, -0.70, 0.13))):
            pts = [(x + (0.020 + 0.008 * sin(t * 0.7)) * cos(t), y + (0.020 + 0.008 * sin(t * 0.7)) * sin(t), 0.07 + k * t / (tau * 4)) for t in [tau * j / 9 for j in range(37)]]
            pipe(pts, 0.0024, RUST, 0, 5, 1)
    rag(lambda u, v: (-0.62 + 0.55 * u, 0.42 + 0.62 * v, 0.215 * min(1, max(0.02, (u - 0.18) * 3.5)) + 0.012 + 0.02 * sin(v * 9 + u * 5)), 12, 10, "MAT_FnBlanket", 0.008, 5, 0.10)
    ground()


def tv():
    """Televisor de vàlvules rebentat: tub esberlat, caixa de fusta oberta i xassís a la vista."""
    W = "MAT_FnTeak"
    with group((0, 0.05, 0.02), (0.16, -0.10, 0.22)):
        w, h, d, t = 0.62, 0.48, 0.36, 0.016
        box((w, d, t), (0, 0, t / 2), W, 0.004)
        box((w, d, t), (0, 0, h - t / 2), W, 0.004)
        for s in (-1, 1):
            box((t, d - 0.004, h - 2 * t + 0.004), (s * (w / 2 - t / 2), 0, h / 2), W, 0.004)
        # Frontal amb el forat de la pantalla, d'una sola peça
        a, b = 0.46, 0.36
        cx = -0.055

        def rr(ww, hh, r, y, n=5):
            out = []
            for sx, sz, q0 in ((1, 1, 0), (-1, 1, pi / 2), (-1, -1, pi), (1, -1, 1.5 * pi)):
                for i in range(n + 1):
                    q = q0 + pi / 2 * i / n
                    out.append((cx + sx * (ww / 2 - r) + cos(q) * r, y, h / 2 + sz * (hh / 2 - r) + sin(q) * r))
            return out
        import bmesh
        from pilot_car import new_object
        bm = bmesh.new()
        rings = [[bm.verts.new(q) for q in row] for row in (rr(a, b, 0.07, -0.110), rr(a, b, 0.07, -0.186), rr(a + 0.012, b + 0.012, 0.074, -0.194), rr(a + 0.040, b + 0.040, 0.085, -0.190), rr(a + 0.044, b + 0.044, 0.087, -0.170))]
        for p, q in zip(rings, rings[1:]):
            for i in range(len(p)):
                bm.faces.new((p[i], p[(i + 1) % len(p)], q[(i + 1) % len(p)], q[i]))
        o = new_object(bm, "Marc", "MAT_FnPlastic")
        L._shade(o, 50)
        add(o)
        box((0.095, 0.012, h - 2 * t - 0.004), (w / 2 - t - 0.047, -d / 2 + 0.010, h / 2), "MAT_FnBakelite", 0.002)
        for z in (0.36, 0.27):
            turn([(0, 0), (0.026, 0), (0.024, 0.014), (0.012, 0.016), (0.010, 0.022), (0, 0.022)], "MAT_FnPlastic", (w / 2 - t - 0.047, -d / 2 + 0.005, z), (pi / 2, 0, 0), 18)
        for i in range(7):
            box((0.066, 0.004, 0.005), (w / 2 - t - 0.047, -d / 2 + 0.003, 0.05 + i * 0.020), "MAT_FnBrass", 0.0)
        for y, x, k in ((-d / 2 + 0.012, cx, 0.0),):
            box((a + 0.06, 0.010, 0.045), (cx, y + 0.004, h - t - 0.020), W, 0.0)
            box((a + 0.06, 0.010, 0.045), (cx, y + 0.004, t + 0.020), W, 0.0)
            box((0.030, 0.010, h - 2 * t), (cx - a / 2 - 0.022, y + 0.005, h / 2), W, 0.0)
        # Tub: con de vidre trencat per davant
        n = 24
        rows = []
        for y, k in ((-0.165, 1.0), (-0.12, 1.0), (-0.02, 0.62), (0.05, 0.24), (0.07, 0.10), (0.16, 0.09)):
            rows.append([(cx + cos(tau * i / n) * 0.21 * k, y + (0.075 * abs(n3(i * 1.4, 3)) if y < -0.16 else 0), h / 2 + sin(tau * i / n) * 0.165 * k) for i in range(n)])
        bm = bmesh.new()
        vs = [[bm.verts.new(q) for q in row] for row in rows]
        for p, q in zip(vs, vs[1:]):
            for i in range(n):
                bm.faces.new((p[i], p[(i + 1) % n], q[(i + 1) % n], q[i]))
        bm.faces.new(vs[-1])
        o = new_object(bm, "Tub", "MAT_FnScreen")
        md = o.modifiers.new("G", "SOLIDIFY")
        md.thickness = 0.006
        L._apply_mods(o)
        L._shade(o, 50)
        add(o)
        ring(0.040, 0.016, (cx, 0.055, h / 2), "MAT_FnCopper", (pi / 2, 0, 0), 20, 8)
        # Xassís amb vàlvules, vist pel darrere obert
        box((w - 0.05, 0.20, 0.035), (0, 0.06, 0.055), "MAT_FnZinc", 0.003)
        for i, (x, y) in enumerate(((-0.22, 0.10), (-0.13, 0.12), (0.12, 0.11), (0.20, 0.08))):
            turn([(0, 0), (0.013, 0), (0.014, 0.045), (0.010, 0.058), (0.003, 0.064), (0, 0.064)], "MAT_RvGlassSmoke", (x, y, 0.072), segs=12)
        box((0.075, 0.065, 0.075), (0.215, 0.0, 0.11), "MAT_FnIron", 0.004)
        for i in range(4):
            pipe([(-0.18 + 0.1 * i, 0.10, 0.07), (-0.16 + 0.09 * i, 0.18 + 0.02 * (i % 2), 0.16), (cx + 0.02 * (i - 1), 0.15, h / 2)], 0.003, ("MAT_FnRed", "MAT_FnRubber", "MAT_RvPlasticYellow", "MAT_RvPlasticGreen")[i], 0.05, 5, 3)
        for s in (-1, 1):
            pipe([(s * 0.02, 0.05, h - 0.002), (s * 0.02, 0.05, h + 0.03), (s * (0.24 if s > 0 else 0.10), 0.10, h + (0.34 if s > 0 else 0.20))], 0.0028, "MAT_FnChrome", 0.01, 6, 2)
        cyl(0.03, 0.018, (0, 0.05, h + 0.008), "MAT_FnBakelite", segs=16, bevel=0.004)
    with group((0.30, 0.48, 0.012), (0.02, 0.0, 0.5)):
        box((0.56, 0.42, 0.006), (0, 0, 0), "MAT_RvPlywood", 0.0)
        for i in range(6):
            for s in (-1, 1):
                box((0.10, 0.010, 0.003), (s * 0.12, -0.10 + 0.04 * i, 0.0035), "MAT_FnShadow", 0.0)
    rng = random.Random(6)
    for i in range(28):
        q, r = rng.uniform(-pi, 0), rng.random() ** 0.7
        shard((cos(q) * r * 0.45, -0.20 + sin(q) * r * 0.42, 0.001 + 0.0007 * i), rng.uniform(0.012, 0.055), "MAT_FnGlassDirty", i, (rng.uniform(-0.1, 0.1), 0, 0), 0.006)
    merge({"MAT_RvPlasticYellow": "MAT_FnRed", "MAT_RvPlasticGreen": "MAT_FnRubber", "MAT_FnBrass": "MAT_FnChrome"})
    ground()


def burnt_cart():
    """Carro de roba d'hospital cremat, amb la roba carbonitzada i cendra a sota."""
    M = "MAT_RvBurntMetal"
    w, d, h = 0.92, 0.56, 0.78
    c = [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]
    with group((0, 0, 0), (0, 0.055, 0)):
        for i, (x, y) in enumerate(c):
            pipe([(x, y, 0.15), (x + 0.02 * sin(i * 2), y + 0.015, 0.5), (x, y, h)], 0.014, M, 0.1, 8, 3)
            if i != 2:
                with group((x, y, 0.0), (0, 0, i * 0.9)):
                    turn([(0, -0.012), (0.040, -0.012), (0.046, 0), (0.040, 0.012), (0, 0.012)], "MAT_FnCoal", (0, 0.02, 0.046), (0, pi / 2, 0), 16)
                    for s in (-1, 1):
                        bar((s * 0.018, 0.02, 0.040), (s * 0.016, 0.0, 0.125), 0.022, 0.004, M)
                    box((0.050, 0.050, 0.007), (0, 0, 0.128), M, 0.001)
        for z in (0.16, h):
            sag = 0.05 if z == h else 0.0
            for a, b in zip(c, c[1:] + c[:1]):
                mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 * (0.9 if sag else 1), z - sag)
                pipe([(a[0], a[1], z), mid, (b[0], b[1], z)], 0.013, M, 0.25, 8, 4)
        for i in range(8):
            x = -w / 2 + w * (i + 0.5) / 8
            pipe([(x, -d / 2, 0.16), (x, d / 2, 0.16)], 0.005, M, 0, 5, 1)
        # Sac de lona mig cremat: vora superior rosegada pel foc
        n = 40

        def sack(u, v):
            q = tau * u
            ex = 0.42 * (abs(cos(q)) ** 0.55) * (1 if cos(q) > 0 else -1)
            ey = 0.245 * (abs(sin(q)) ** 0.55) * (1 if sin(q) > 0 else -1)
            top = 0.52 + 0.30 * n3(cos(q) * 1.6, sin(q) * 1.6, 5) + 0.10 * n3(q * 4, 2)
            k = 0.88 + 0.12 * v + 0.05 * sin(q * 9) * (1 - v)
            return (ex * k, ey * k, 0.18 + (top - 0.18) * v)
        sheet(sack, n, 7, 0.006, "MAT_RvWoodBurnt", 75.0)
        for i, (x, y, z, r, m) in enumerate(((-0.18, 0.03, 0.20, 0.24, "MAT_FnCoal"), (0.17, -0.02, 0.20, 0.23, "MAT_RvAsh"), (0.0, 0.08, 0.32, 0.20, "MAT_FnCoal"))):
            lump(r, r * 0.8, r * 0.75, (x, y, z), m, i + 2, (0.1, 0.1, i), 20, 9, 0.28, 0.4, 3.0, 0.14)
        rag(lambda u, v: (-0.10 + 0.46 * u, -0.20 - 0.10 * v - 0.06 * min(1, v * 3), 0.42 + 0.14 * sin(min(1, v * 2.2) * pi / 2) - 0.45 * max(0, v - 0.35)), 12, 10, "MAT_FnSheet", 0.005, 7, 0.10, 0.022)
    fn = dome(0.62, 0.48, 0.045, 4, 0.35)
    terrain(fn, -0.95, 0.95, -0.8, 0.8, 24, 20, "MAT_RvAsh")
    strew(fn, 0.75, 0.55, 34, 6, ("MAT_FnCoal", "MAT_RvWoodBurnt"), 0.015, 0.06, bricks=False)
    ground()


def campfire():
    """Foguera freda: rotllana de pedres, cendra, tions i una llauna enfumada."""
    rng = random.Random(3)
    n = 11
    for i in range(n):
        q = tau * i / n + rng.uniform(-0.08, 0.08)
        if i == 4:
            continue
        r = 0.42 + rng.uniform(-0.03, 0.04)
        k = rng.uniform(0.085, 0.115)
        lump(k, k * 0.78, k * 0.70, (cos(q) * r, sin(q) * r, -0.004), "MAT_RvRock" if i % 3 else "MAT_FnLimestone", i, (0, 0, q + pi / 2 + rng.uniform(-0.3, 0.3)), 12, 7, 0.26, 0.55, 1.6, angle=38)
    lump(0.10, 0.08, 0.07, (0.62, -0.26, 0), "MAT_RvRock", 30, (0, 0, 1), 12, 7, 0.26, 0.5, 1.6, angle=38)
    fn = dome(0.36, 0.36, 0.055, 6, 0.4)
    terrain(fn, -0.42, 0.42, -0.42, 0.42, 20, 20, "MAT_RvAsh")
    for i in range(7):
        q = tau * i / 7 + 0.4
        r0, r1 = 0.05 + 0.05 * rng.random(), 0.27 + 0.10 * rng.random()
        a, b = Vector((cos(q) * r1, sin(q) * r1, 0.035)), Vector((cos(q + 0.5) * r0, sin(q + 0.5) * r0, 0.10 + 0.05 * (i % 3)))
        timber(a, b, 0.045, 0.040, "MAT_RvWoodBurnt" if i % 3 else "MAT_FnCoal", i, 0.03)
    timber((0.34, 0.10, 0.045), (0.72, 0.26, 0.030), 0.055, 0.050, "MAT_FnBark", 9, 0.02)
    timber((0.18, 0.045, 0.080), (0.355, 0.106, 0.045), 0.050, 0.045, "MAT_RvWoodBurnt", 10, 0.02)
    strew(fn, 0.34, 0.34, 40, 8, ("MAT_FnCoal", "MAT_RvWoodBurnt", "MAT_RvAsh"), 0.012, 0.045, 0.7, bricks=False)
    can((-0.12, -0.52, 0.0), (0, 0, 0.5), 1)
    _can_lying(0.16, -0.60, 0, 0.4, 5)
    _bottle_lying(-0.58, -0.22, 0, 1.9, 1)
    ground()


ASSETS = {
    "RV_TrashBags": (bags, "Bosses d'escombraries en munt, una de rebentada", "terra", DIRT),
    "RV_TrashHeap": (heap, "Munt de deixalles barrejades", "terra", DIRT + ["abocador"]),
    "RV_CardboardFlat": (cardboard, "Cartrons desplegats i aplanats", "terra", DIRT + ["magatzem"]),
    "RV_NewspapersScattered": (newspapers, "Diaris vells escampats i un feix lligat", "terra", DIRT + ["casa"]),
    "RV_PapersScattered": (papers, "Documents i carpetes escampats", "terra", ["brutícia", "oficina", "ajuntament", "hospital"]),
    "RV_CansBottles": (cans_bottles, "Llaunes i ampolles escampades", "terra", DIRT + ["campament"]),
    "RV_FurniturePile": (furniture_pile, "Mobles apilats com una barricada", "terra", ["barricada", "casa", "motel", "abandonat"]),
    "RV_ChairBroken": (chair_broken, "Cadira tombada i trencada", "terra", ["casa", "motel", "abandonat"]),
    "RV_TableSplit": (table_split, "Taula partida pel mig amb vaixella trencada", "terra", ["casa", "motel", "abandonat"]),
    "RV_ShelfCollapsed": (shelf, "Prestatgeria caiguda sobre els llibres", "terra", ["casa", "biblioteca", "ajuntament", "abandonat"]),
    "RV_MattressRotten": (mattress, "Matalàs podrit amb les molles a l'aire", "terra", ["casa", "motel", "campament", "abandonat"]),
    "RV_TVBurst": (tv, "Televisor antic rebentat", "terra", ["casa", "motel", "abandonat"]),
    "RV_BurntClothCart": (burnt_cart, "Carro de roba cremat", "terra", ["hospital", "motel", "abandonat"]),
    "RV_CampfireDead": (campfire, "Foguera apagada amb cendra i tions", "terra", ["campament", "bosc", "platja", "carrer"]),
}
_ = (GYPSUM, PINE, chunk)
