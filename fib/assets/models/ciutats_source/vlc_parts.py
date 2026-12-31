"""Elements que es repeteixen a Puerto Hundido: marca de l'aigua, taulons, pilots, barques, xarxes i rajola.

Cotes del kit: `DECK` (0,60 m) és el terra de tot el que flota o fa de passera, i els
trams encaixen cada 4 m. La làmina d'aigua la posa el joc, cap a z = 0,3; la marca de
sal, algues i musclos arriba entre 0,5 i 1 m.
"""
from math import atan2

from mathutils import noise

from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import CORNICE, STRING, L, P, _closed_loft  # noqa: F401
from kit_natura import blades, leaf_blade, trunk  # noqa: F401
import kit_arrabal as A
import kit_lib

sys.path.append(os.path.normpath(os.path.join(HERE, "../reserva_source")))
import res_mar_lib as M  # noqa: E402

DECK = 0.60
MUSSEL, WEED, SALT, ALGAE = "MAT_KcMussels", "MAT_CoastAlgae", "MAT_KcSaltCrust", "MAT_KcAlgae"
PLANK, PLANKG, SLEEPER, DRIFT = "MAT_KcPlanks", "MAT_KcPlanksGrey", "MAT_KcSleeper", "MAT_DriftWoodDark"
ROPE, NET, RUBBER = "MAT_MooringRope", "MAT_KcTarpGreen", "MAT_Rubber"
GODELLA, COURSE, WHITE = "MAT_KcStoneGodella", "MAT_KcStoneCourse", "MAT_KcWhitewash"
T_GREEN, T_BLUE, T_YELLOW = "MAT_KcCabanyalGreen", "MAT_KcCabanyalBlue", "MAT_KcCabanyalYellow"
P_BLUE, P_GREEN, P_OCHRE, P_WHITE, P_WINE = ("MAT_KcCabanyalPlain" + c for c in ("Blue", "Green", "Ochre", "White", "Wine"))
W_BLUE, W_GREEN, W_RED, W_CREAM, W_BROWN = ("MAT_Joinery" + c for c in ("Blue", "Green", "Red", "Cream", "Brown"))
BLUE, ORANGE, YELLOW, RED, CREAM = "MAT_KcMetalBlue", "MAT_BoatOrange", "MAT_KcMetalYellow", "MAT_KcMetalRed", "MAT_KcMetalCream"


# --- Malles agrupades ----------------------------------------------------------

def raw(verts, faces, mat, angle=30.0, name="Malla"):
    """Malla directa: les cares ja venen girades cap enfora."""
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([tuple(v) for v in verts], [], faces)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, angle)
    return add(obj)


def face_now(obj):
    """Làmina oberta: fixa cap on miren les cares ara mateix, perquè la unió final no les giri."""
    bpy.context.view_layer.update()
    mesh, rot = obj.data, obj.matrix_world.to_3x3()
    layer = mesh.attributes.get(L.FACING) or mesh.attributes.new(L.FACING, "FLOAT_VECTOR", "FACE")
    for q in mesh.polygons:
        layer.data[q.index].vector = (rot @ q.normal).normalized()
    return obj


def boxes(items, mat):
    """Moltes caixes en una sola malla: (x, y, z, sx, sy, sz[, gir, capcineig en Y])."""
    vs, fs = [], []
    for it in items:
        x, y, z, sx, sy, sz = it[:6]
        yaw, roll = (tuple(it[6:]) + (0.0, 0.0))[:2]
        m = Matrix.Rotation(yaw, 3, "Z") @ Matrix.Rotation(roll, 3, "Y")
        n = len(vs)
        vs += [Vector((x, y, z)) + m @ Vector((a * sx / 2, b * sy / 2, c * sz / 2)) for c in (-1, 1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        fs += [tuple(n + k for k in q) for q in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7))]
    return raw(vs, fs, mat) if vs else None


def fboxes(face, items, mat):
    """Com `boxes`, amb coordenades de façana: (u, o, z, su, so, sz)."""
    return boxes([(*place(face, u, o, z), *((su, so) if face in "sn" else (so, su)), sz) for u, o, z, su, so, sz in items], mat)


def edges(points, fn, closed=True, skip=()):
    """Crida `fn(i, llargada)` a cada costat d'un contorn antihorari, amb la cara 's' cap enfora i u = 0 al mig."""
    n = len(points)
    for i in range(n if closed else n - 1):
        if i in skip:
            continue
        a, b = Vector(points[i]), Vector(points[(i + 1) % n])
        d, c = b - a, (a + b) / 2
        with group((c.x, c.y, 0), (0, 0, atan2(d.y, d.x))):
            fn(i, d.length)


def octagon(r, cx=0.0, cy=0.0):
    k = r / cos(pi / 8)
    return [(cx + k * cos(pi / 8 + tau * i / 8), cy + k * sin(pi / 8 + tau * i / 8)) for i in range(8)]


# --- Marca de l'aigua --------------------------------------------------------------

def _band(path, z0, z1, mat, seed, thick, step, rows, ragged, closed, ribbon=0.0):
    """Crosta oberta per darrere que ressegueix un camí (x, y); l'exterior és a la dreta.

    Amb `ribbon` només queda una cinta d'aquella alçada al capdamunt (la ratlla de sal)."""
    rng, pts, nrm = Random(seed), [], []
    path = [Vector(p[:2]) for p in path]
    ends = path[1:] + path[:1] if closed else path[1:]
    for a, b in zip(path, ends):
        d = b - a
        n = max(1, round(d.length / step))
        e = Vector((d.y, -d.x)).normalized()
        for i in range(n):
            pts.append(a.lerp(b, i / n))
            nrm.append(e if i or not pts[1:] else (e + nrm[-1]).normalized())
    if not closed:
        pts.append(path[-1])
        nrm.append(nrm[-1])
    m = len(pts)
    vs, fs = [], []
    for i, (p, e) in enumerate(zip(pts, nrm)):
        q = Vector((p.x, p.y, seed * 3.7))
        top = z1 - (z1 - z0) * ragged * min(1.0, max(0.0, 0.42 + 0.95 * noise.noise(q * 0.9) + 0.45 * noise.noise(q * 3.1) + rng.uniform(-0.1, 0.1)))
        low = z0 if not ribbon else top - ribbon * max(0.12, 0.65 + 1.3 * noise.noise(q * 1.7 + Vector((9, 0, 0))))
        for k in range(rows + 1):
            q = p + e * thick * (0.12 if k == rows else rng.uniform(0.4, 1.0))
            vs.append((q.x, q.y, low + (top - low) * k / rows))
        q = p - e * 0.03
        vs.append((q.x, q.y, top + 0.004))
    w = rows + 2
    for i in range(m if closed else m - 1):
        j = (i + 1) % m
        fs += [(i * w + k, j * w + k, j * w + k + 1, i * w + k + 1) for k in range(rows + 1)]
    return face_now(raw(vs, fs, mat, 60.0, "Crosta"))


def waterline(path, seed=0, top=0.95, step=0.34, closed=False, salt=True):
    """Marca de l'aigua completa sobre un camí en planta: sal, algues i musclos."""
    if salt and top > 0.6:
        _band(path, 0.0, top, SALT, seed, 0.010, step * 0.7, 1, 0.20, closed, 0.075)
    _band(path, 0.0, top * 0.80, WEED, seed + 1, 0.030, step * 0.8, 1, 0.42, closed)
    _band(path, 0.0, top * 0.52, MUSSEL, seed + 2, 0.062, step, 2, 0.50, closed)


def tide(face, u0, u1, o, seed=0, top=0.95, step=0.34, salt=True):
    """`waterline` sobre un tram de façana."""
    a, b = place(face, u0, o, 0), place(face, u1, o, 0)
    waterline([a, b] if face in "se" else [b, a], seed, top, step, False, salt)


def tide_box(x0, x1, y0, y1, seed=0, top=0.95, step=0.34):
    waterline([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], seed, top, step, True)


def strands(points, seed=0, n=5, length=0.45, mat=ALGAE):
    """Algues que pengen de cada punt."""
    rng, rows = Random(seed), []
    for p in points:
        p = Vector(p)
        for _ in range(n):
            a, ln, w = rng.random() * tau, length * rng.uniform(0.5, 1.2), rng.uniform(0.025, 0.05)
            side = Vector((cos(a), sin(a), 0)) * w / 2
            q = p + Vector((rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), 0.01))
            mid = q + Vector((rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), -ln * 0.5))
            rows.append((q, mid - side, q + Vector((rng.uniform(-0.09, 0.09), rng.uniform(-0.09, 0.09), -ln)), mid + side))
    blades(rows, mat, "Algues")


# --- Fusta, pilots i cordes ------------------------------------------------------

def deck(x0, x1, y0, y1, z=DECK, seed=0, along="y", w=0.20, t=0.04, mats=(PLANKG, DRIFT, PLANK), jag=0.05, skip=(), collide=True):
    """Terra de taulons amb la cara de dalt a `z`; `along` és la direcció del taulo."""
    rng = Random(seed)
    lo, hi, a, b = (x0, x1, y0, y1) if along == "y" else (y0, y1, x0, x1)
    n = max(1, round((hi - lo) / w))
    st, sets = (hi - lo) / n, {m: [] for m in mats}
    for i in range(n):
        if i in skip:
            continue
        p, q = a + rng.uniform(0, jag), b - rng.uniform(0, jag)
        c, dz, k = lo + st * (i + 0.5), -rng.random() * 0.010, rng.random()
        row = (c, (p + q) / 2, z - t / 2 + dz, st - rng.uniform(0.008, 0.022), q - p, t)
        if along == "x":
            row = (row[1], row[0], row[2], row[4], row[3], row[5])
        sets[mats[min(len(mats) - 1, (0 if k < 0.56 else 1 if k < 0.88 else 2))]].append((*row, rng.uniform(-0.006, 0.006)))
    for mat, rows in sets.items():
        boxes(rows, mat)
    if collide:
        solid((x1 - x0, y1 - y0, 0.14), ((x0 + x1) / 2, (y0 + y1) / 2, z - 0.07))


def pile(x, y, z1, r=0.09, seed=0, mark=0.62, mat=SLEEPER, z0=0.0, lean=0.0, segs=8):
    """Pilot de fusta amb crosta al peu i cap gastat."""
    rng = Random(seed)
    top = Vector((x + lean, y + rng.uniform(-0.02, 0.02), z1))
    trunk([(x, y, z0), ((x + top.x) / 2, (y + top.y) / 2, (z0 + z1) / 2), top], [r * 1.05, r, r * 0.92], mat, segs, 0.05, seed, 1)
    if mark:
        ring_ = [(x + r * 0.98 * cos(tau * i / 7), y + r * 0.98 * sin(tau * i / 7)) for i in range(7)]
        _band(ring_, z0, mark, WEED, seed, 0.022, 9, 1, 0.45, True)
        _band(ring_, z0, mark * 0.66, MUSSEL, seed + 1, 0.040, 9, 1, 0.45, True)


def lash(x, y, z, r=0.10, turns=3, mat=ROPE):
    """Lligada de corda al voltant d'un pal."""
    for i in range(turns):
        turn([(r * 0.9, -0.015), (r + 0.017, 0.0), (r * 0.9, 0.015)], mat, (x, y, z + (i - (turns - 1) / 2) * 0.026), segs=8, angle=60)


def line(a, b, sag=0.12, r=0.012, mat=ROPE, n=6):
    cable(a, b, sag, r, mat, n)


def rope_rail(points, z=DECK, height=0.95, sag=0.07, seed=0, mark=0.0, r=0.05, mat=SLEEPER, base=0.12):
    """Barana de pals i dues cordes; `points` són els (x, y) dels pals. Posa-hi col·lisió."""
    for i, (x, y) in enumerate(points):
        pile(x, y, z + height + 0.06, r, seed + i, mark, mat, z - base, segs=6)
        lash(x, y, z + height - 0.03, r + 0.004, 2)
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        for h in (0.95, 0.52):
            line((x0, y0, z + height * h), (x1, y1, z + height * h), sag, 0.013, ROPE, 5)
        d = Vector((x1 - x0, y1 - y0))
        solid((max(abs(d.x), 0.08), max(abs(d.y), 0.08), height), ((x0 + x1) / 2, (y0 + y1) / 2, z + height / 2)) if min(abs(d.x), abs(d.y)) < 0.3 else \
            solid((d.length, 0.08, height), ((x0 + x1) / 2, (y0 + y1) / 2, z + height / 2), math_deg(atan2(d.y, d.x)))


def math_deg(a):
    return a * 180.0 / pi


def barrel(x, y, z, axis="x", mat=BLUE, r=0.235, h=0.86, seed=0):
    """Bidó ajagut que fa de flotador, amb cèrcols; `z` és el fons."""
    prof = [(0, -h / 2 + 0.015), (r * 0.92, -h / 2 + 0.015), (r * 0.94, -h / 2), (r, -h / 2 + 0.01)]
    for t in (-0.17, 0.17):
        prof += [(r, t * h - 0.03), (r + 0.014, t * h), (r, t * h + 0.03)]
    prof += [(r, h / 2 - 0.01), (r * 0.94, h / 2), (r * 0.92, h / 2 - 0.015), (0, h / 2 - 0.015)]
    turn(prof, mat, (x, y, z + r), (0, pi / 2, 0) if axis == "x" else (pi / 2, 0, 0), 12, 35)
    end = h / 2 - 0.01
    for s in (-1, 1):
        q = [(x + (s * end if axis == "x" else 0), y + (s * end if axis == "y" else 0), z + r * 1.05)]
        if (seed + (s > 0)) % 2:
            strands(q, seed, 4, 0.22)


def fender(x, y, z, r=0.27, face="s"):
    """Pneumàtic de defensa penjat d'una corda."""
    A.tyre((x, y, z), (pi / 2, 0, 0) if face in "sn" else (0, pi / 2, 0), r, 0.16)
    line((x, y, z + r * 0.94), (x, y, z + r + 0.22), 0.0, 0.012, ROPE, 1)


def lantern_oil(x, y, z, hang=0.12, light=True):
    """Fanal d'oli petit penjat d'un ganxo: `z` és el punt d'on penja."""
    if hang:
        add(L.cylinder(0.006, hang, (x, y, z - hang / 2), mat_name=IRON, segments=5))
    b = z - hang - 0.27
    turn([(0, 0), (0.075, 0), (0.08, 0.05), (0.05, 0.06), (0, 0.06)], RUST, (x, y, b), segs=8)
    turn([(0, 0.055), (0.05, 0.055), (0.062, 0.11), (0.045, 0.17), (0, 0.17)], "MAT_LampWarm", (x, y, b), segs=8)
    turn([(0, 0.165), (0.085, 0.165), (0.05, 0.215), (0.02, 0.22), (0.014, 0.275), (0, 0.28)], RUST, (x, y, b), segs=8)
    for i in range(3):
        a = tau * i / 3
        add(L.cylinder(0.005, 0.13, (x + 0.07 * cos(a), y + 0.07 * sin(a), b + 0.11), mat_name=RUST, segments=4))
    if light:
        anchor("light", (x, y, b + 0.10))


def buoy(x, y, z, r=0.15, mat=ORANGE):
    ball(r, (x, y, z), mat, (1, 1, 1.1), 10)
    turn([(r * 0.3, 0), (r * 0.3, r * 0.4), (0, r * 0.4)], RUBBER, (x, y, z + r * 1.0), segs=6)


def net(fn, nu, nv, w=0.010, mat=NET):
    """Xarxa de malles en rombe: `fn(a, b)` dona el punt (0..1). Cintes de dues cares."""
    vs, fs = [], []
    for i in range(nu):
        for j in range(nv):
            for p, q in ((((i + (j % 2)) / nu, j / nv), ((i + 1 - (j % 2)) / nu, (j + 1) / nv)),):
                for c, d in ((p, q),):
                    a, b = Vector(fn(*c)), Vector(fn(*d))
                    t = (b - a).normalized()
                    s = t.cross(Vector((0.31, 0.55, 0.77))).normalized() * w / 2
                    n = len(vs)
                    vs += [a - s, a + s, b + s, b - s, a - s, a + s, b + s, b - s]
                    fs += [(n, n + 1, n + 2, n + 3), (n + 7, n + 6, n + 5, n + 4)]
    return face_now(raw(vs, fs, mat, 80.0, "Xarxa"))


def crossed_net(fn, nu, nv, w=0.010, mat=NET):
    """Dues famílies de fils creuats."""
    net(fn, nu, nv, w, mat)
    net(lambda a, b: fn(1 - a, b), nu, nv, w, mat)


def rowboat(x, y, z, yaw=0.0, length=3.4, beam=1.25, depth=0.50, low=W_CREAM, high=W_BLUE, oars=True, tilt=0.0, seed=0, strakes=5):
    """Bot de rems (proa cap a +Y abans de girar), uns 1.700 triangles."""
    with group((x, y, z), (0, tilt, yaw)):
        h = M.Hull(length, beam, depth, stern=0.74, full=0.66)
        h.planks(strakes, lambda i: high if i == strakes - 1 else low, nt=9)
        h.stem(0.05, 0.075, SLEEPER)
        h.transom(high)
        h.gunwale(0.05, 0.036, PLANK, 0.006, nt=9)
        h.frames([0.2, 0.42, 0.64], SLEEPER, 0.032, 0.024, 0.028, 0.96)
        h.sole(0.12, 0.10, 0.76, PLANKG, 0.17)
        for yy in (-length * 0.40, -0.10, length * 0.26):
            h.thwart(yy, depth * 0.66, 0.24, PLANK)
        if oars:
            for s in (-1, 1):
                q = Vector((s * 0.30, -length * 0.42, depth * 0.66 + 0.04))
                e = q + Vector((s * 0.05, length * 0.66, 0.10))
                pipe([q, e], 0.020, DRIFT, 0, 6)
                d = (e - q).normalized()
                add(bar3(e - d * 0.05, e + d * 0.42, 0.13, 0.018, high, 0.0))


def plant(x, y, z, h=0.35, n=9, seed=0, mat="MAT_KcLeafLight", spread=0.5, w=0.07):
    """Mata de fulles que surten d'un punt."""
    rng, rows = Random(seed), []
    for i in range(n):
        a = i * 2.39996 + rng.random()
        d = Vector((cos(a) * spread, sin(a) * spread, rng.uniform(0.6, 1.1)))
        rows.append(leaf_blade(Vector((x + 0.02 * cos(a), y + 0.02 * sin(a), z)), d, h * rng.uniform(0.7, 1.15), w * rng.uniform(0.8, 1.2), h * 0.28))
    blades(rows, mat, "Mata")


def reeds(spots, seed=0, h=(1.6, 2.7), dry=0.35):
    """Canyís: canya, dues o tres fulles i plomall. `spots`: [(x, y)]."""
    rng = Random(seed)
    stems, green, brown, plume = [], [], [], []
    for x, y in spots:
        k = rng.uniform(*h)
        a, ln = rng.random() * tau, rng.uniform(0.03, 0.16) * k
        base, tip = Vector((x, y, -0.02)), Vector((x + ln * cos(a), y + ln * sin(a), k))
        mid = base.lerp(tip, 0.5) + Vector((0, 0, 0.03))
        r = rng.uniform(0.007, 0.012)
        stems.append((base, mid, tip, r))
        rows = brown if rng.random() < dry else green
        for j in range(3):
            p = base.lerp(tip, 0.30 + 0.21 * j)
            b = a + j * 2.3 + rng.random()
            rows.append(leaf_blade(p, Vector((cos(b), sin(b), 1.0)), rng.uniform(0.40, 0.70), 0.045, 0.26))
        if rng.random() < 0.72:
            for b in (a, a + 1.6):
                plume.append(leaf_blade(tip - Vector((0, 0, 0.06)), Vector((cos(b) * 0.35, sin(b) * 0.35, 1)), rng.uniform(0.24, 0.38), 0.085, 0.09))
    vs, fs = [], []
    for base, mid, tip, r in stems:
        n = len(vs)
        for p, q in ((base, r), (mid, r * 0.8), (tip, r * 0.4)):
            vs += [p + Vector((cos(tau * i / 3), sin(tau * i / 3), 0)) * q for i in range(3)]
        fs += [(n + 3 * k + i, n + 3 * k + (i + 1) % 3, n + 3 * k + 3 + (i + 1) % 3, n + 3 * k + 3 + i) for k in range(2) for i in range(3)]
    raw(vs, fs, "MAT_KcThatch", 60.0, "Canyes")
    for rows, mat in ((green, "MAT_KcLeafLight"), (brown, "MAT_KcDryLeaf"), (plume, "MAT_KcThatch")):
        if rows:
            blades(rows, mat, "Canyis")


def laundry(a, b, seed=0, mats=("MAT_KcClothWhite", "MAT_KcClothRed", "MAT_KcTarpBlue"), n=4, drop=0.75, sag=0.10):
    """Corda d'estendre entre dos punts, amb peces de roba."""
    a, b, rng = Vector(a), Vector(b), Random(seed)
    line(a, b, sag, 0.007, ROPE, 8)
    d = (b - a) / n
    side = Vector((-d.y, d.x, 0)).normalized()
    at = lambda t: a.lerp(b, t) - Vector((0, 0, sag * 4 * t * (1 - t)))
    for i in range(n):
        t0, t1 = (i + rng.uniform(0.08, 0.2)) / n, (i + rng.uniform(0.75, 0.92)) / n
        h, ph = drop * rng.uniform(0.55, 1.1), rng.random() * 6
        sheet(lambda u, v, t0=t0, t1=t1, h=h, ph=ph: at(t0 + (t1 - t0) * u) + side * 0.05 * v * sin(u * 7 + ph) + Vector((0, 0, 0.006 - h * v)), 6, 3, 0.007, mats[(i + seed) % len(mats)])


# --- Façanes de rajola ---------------------------------------------------------------

def tiled(face, u0, u1, o, z0, z1, mat, holes=(), top=None, marks=()):
    """Xapat de rajola de 2 cm sobre una paret, amb els mateixos forats."""
    return add(wall(face, u0, u1, z0, z1, o - 0.02, o + 0.02, mat, [h for h in holes if z0 < h[1] < z1 or abs(h[1] - (z0 + z1) / 2) < (h[3] + z1 - z0) / 2], top, 0.0, marks))


def bald(face, spots, o, mat="MAT_RuinPlaster", seed=0, s=0.146):
    """Clapes on la rajola ha caigut: contorn esglaonat que segueix les juntes. `spots`: [(u, z, columnes, files)]."""
    rng, items = Random(seed), []
    for u, z, nx, nz in spots:
        a = 0
        for k in range(nz):
            w = max(1, nx - rng.randint(0, 2) - (k in (0, nz - 1)))
            a += rng.choice((-1, 0, 0, 1))
            items.append((u + a * s, o + 0.002, z + k * s, w * s, 0.014, s + 0.002))
    fboxes(face, items, mat)


def tile_frame(face, u, o, z, w, h, mat=P_WHITE, b=0.15, sill=True):
    """Cinta de rajola al voltant d'un forat (centre u, z)."""
    items = [(u + s * (w / 2 + b / 2), o + 0.012, z, b, 0.05, h + 2 * b) for s in (-1, 1)] + [(u, o + 0.012, z + h / 2 + b / 2, w, 0.05, b)]
    if sill:
        items.append((u, o + 0.012, z - h / 2 - b / 2, w, 0.05, b))
    fboxes(face, items, mat)


def raised_door(face, u, o, w=1.15, top=3.0, mat=W_GREEN, style="plafons", depth=0.24, infill="MAT_RuinBrick", fan=True, seed=0):
    """Porta alta de casa amb el llindar apujat a la cota de les passeres. El forat va de 0 a `top`."""
    h = 2.12
    f(face, u, o - depth - 0.10, top / 2, w, 0.04, top, DARK, 0.0)
    f(face, u, o - depth + 0.02, DECK / 2 - 0.02, w - 0.004, 0.22, DECK - 0.04, infill, 0.0)
    f(face, u, o - depth / 2 + 0.03, DECK - 0.02, w - 0.004, depth + 0.10, 0.05, PLANK, 0.0)
    leaf(face, u, o - depth, DECK, w - 0.12, h, mat, style)
    for s in (-1, 1):
        f(face, u + s * (w / 2 - 0.03), o - depth + 0.02, (DECK + top) / 2, 0.06, 0.10, top - DECK, mat, 0.0)
    z = DECK + h
    f(face, u, o - depth + 0.02, z + 0.04, w, 0.11, 0.08, mat, 0.0)
    if fan and top - z > 0.25:
        q = (z + 0.08 + top) / 2
        f(face, u, o - depth, q, w - 0.1, 0.02, top - z - 0.08, "MAT_GlassDirty", 0.0)
        fboxes(face, [(u + (i - 1) * w / 4, o - depth + 0.02, q, 0.025, 0.03, top - z - 0.08) for i in range(3)], mat)
    anchor("door", place(face, u, o, DECK), {"s": 0, "e": 90, "n": 180, "w": -90}[face], w - 0.12, h)


def forged_rail(face, u, o, z, w, out, h=0.96, gap=0.115, curl=True, mat=IRON):
    """Barana de forja de tres costats amb barrots, faixa de cercles i passamà."""
    e, a = o + out - 0.05, w / 2 - 0.04
    for (a0, b0), (a1, b1) in (((u - a, e), (u + a, e)), ((u - a, e), (u - a, o)), ((u + a, e), (u + a, o))):
        ln = abs(a1 - a0) + abs(b1 - b0)
        for hh, d in ((h, 0.05), (h - 0.17, 0.022), (0.08, 0.03)):
            add(bar3(place(face, a0, b0, z + hh), place(face, a1, b1, z + hh), d, d * 0.7, mat, 0.0))
        n = max(2, round(ln / gap))
        fboxes(face, [(a0 + (a1 - a0) * i / n, b0 + (b1 - b0) * i / n, z + (h - 0.17) / 2 + 0.04, 0.016, 0.016, h - 0.25) for i in range(1, n)], mat)
        if curl:
            k = max(1, round(ln / 0.20))
            for i in range(k):
                t = (i + 0.5) / k
                rot = (pi / 2, 0, 0) if (face in "sn") == (a0 != a1) else (0, pi / 2, 0)
                ring(0.068, 0.009, place(face, a0 + (a1 - a0) * t, b0 + (b1 - b0) * t, z + h - 0.09), mat, rot, 8, 3)


def forged_balcony(face, u, o, z, w, out=0.55, slab=STONE, tile=None, curl=True, solid_=True):
    """Balcó de casa del Cabanyal: llosa prima motllurada, mènsules de ferro i barana de forja."""
    f(face, u, o + out / 2 - 0.03, z - 0.04, w, out + 0.06, 0.08, slab, 0.015)
    f(face, u, o + out / 2 - 0.06, z - 0.10, w - 0.10, out - 0.04, 0.05, tile or slab, 0.0)
    for s in (-1, 1):
        x = u + s * (w / 2 - 0.20)
        pipe([place(face, x, o - 0.02, z - 0.50), place(face, x, o + out * 0.30, z - 0.42), place(face, x, o + out * 0.80, z - 0.13)], 0.018, IRON, 0.2, 5, 3)
    forged_rail(face, u, o, z, w, out, curl=curl)
    if solid_:
        solid((w, out, 1.1) if face in "sn" else (out, w, 1.1), place(face, u, o + out / 2, z + 0.45))


def orange_branch(face, u, o, z, s=1.0, n=3, seed=0, fruit="MAT_FruitOrange", leaf_="MAT_KcGlazeTurquoise", flower=True):
    """Ram de taronges en ceràmica: fruits, fulles en relleu i flors d'atzavara blanca."""
    rng = Random(seed)
    for i in range(n * 2 + 3):
        a = tau * i / (n * 2 + 3) + 0.3
        c = Vector((cos(a), sin(a) * 0.8)) * 0.30 * s
        t, w, ln = Vector((cos(a), sin(a))), 0.085 * s, 0.17 * s
        q = Vector((-t.y, t.x))
        pts = [c - t * ln, c + q * w, c + t * ln, c - q * w]
        add(flat(face, [(u + p.x, z + p.y) for p in pts], o - 0.02, o + 0.035 * s, leaf_, "Fulla"))
    for i in range(n):
        a = tau * i / n + 0.5 + seed
        r = 0.14 * s
        ball(r, place(face, u + cos(a) * r * 1.0, o + 0.05 * s, z + sin(a) * r * 0.95), fruit, (1, 1, 1), 10)
    if flower:
        for i in range(2):
            a = pi * i + 0.2 + rng.random() * 0.4
            star_plate(face, u + cos(a) * 0.37 * s, o + 0.03 * s, z + sin(a) * 0.26 * s, 0.075 * s, 0.03 * s, P_WHITE, 5)


# --- Gòtic valencià ----------------------------------------------------------------

def rise_of(w):
    """Alçada d'un arc apuntat de llum `w`, amb el marge que deixa `arch_panel`."""
    return 0.818 * (w - 0.04) + 0.04


def gothic(face, u, z, w, h, o0, o1, mat=GODELLA, lights=2, glass="MAT_GlassDirty", depth=0.30, hood=0.13, tracery=True, n=12, inner=None, back=DARK):
    """Finestral apuntat dins d'un forat `rect_hole(u, z, w, h)`: carcanyols, mainells, arquets i roseta."""
    zs = z + h - rise_of(w)
    curve = arch_panel(face, u, z, w, h, zs, "apuntat", o0, o1, mat, inner, n)
    if hood:
        arch_band(face, curve, o1, hood, 0.09, mat, min(0.25, (zs - z) * 0.5))
    p = o1 - depth
    if glass:
        f(face, u, p - 0.05, z + h / 2, w - 0.01, 0.03, h - 0.01, glass, 0.0)
    if back:
        f(face, u, p - 0.10, z + h / 2, w - 0.01, 0.03, h - 0.01, back, 0.0)
    if tracery:
        b = min(0.11, w * 0.07)
        lw = (w - 0.06) / lights
        z2 = zs - 0.10 * w
        fboxes(face, [(u - w / 2 + 0.03 + lw * i, p + 0.02, (z + z2) / 2, b, 0.14, z2 - z) for i in range(lights + 1)], mat)
        for i in range(lights):
            c = arc_curve("apuntat", lw - b, 6)
            arch_band(face, [(u - w / 2 + 0.03 + lw * (i + 0.5) + a, z2 + q) for a, q in c], p + 0.05, b * 0.8, 0.04, mat)
        r = w * (0.275 if lights == 2 else 0.17)
        rot = (pi / 2, 0, 0) if face in "sn" else (0, pi / 2, 0)
        zc = z2 + 0.818 * lw + r * 0.62
        ring(r, b * 0.45, place(face, u, p + 0.05, zc), mat, rot, 12, 3)
        for i in range(4):
            a = tau * i / 4
            ring(r * 0.42, b * 0.32, place(face, u + r * 0.50 * cos(a), p + 0.05, zc + r * 0.50 * sin(a)), mat, rot, 6, 3)
    return curve


def corbels(u0, u1, o, z, out=0.6, h=0.9, gap=0.75, w=0.30, mat=STONE, face="s"):
    """Matacà: permòdols de tres graons sota un ampit volat."""
    n = max(1, round((u1 - u0) / gap))
    rows = []
    for i in range(n + 1):
        u = u0 + (u1 - u0) * i / n
        rows += [(u, o + out * k / 2 - 0.03, z - h + h * (j + 0.5) / 3, w, out * k + 0.06, h / 3 + 0.005) for j, k in enumerate((0.34, 0.68, 1.0))]
    fboxes(face, rows, mat)


def crenels(u0, u1, o, z, t=0.35, w=0.62, gap=0.50, h=0.80, mat=STONE, face="s", point=0.0, capmat=None, skip=()):
    """Merlets lleugers en una sola malla; amb `point` porten caputxa."""
    n = max(1, round((u1 - u0 + gap) / (w + gap)))
    st = (u1 - u0 - w) / max(1, n - 1)
    us = [u0 + w / 2 + st * i for i in range(n) if i not in skip] if n > 1 else [(u0 + u1) / 2]
    fboxes(face, [(u, o - t / 2, z + h / 2, w, t, h) for u in us] + [(u, o - t / 2, z + h + 0.03, w + 0.08, t + 0.08, 0.07) for u in us], mat)
    if point:
        vs, fs = [], []
        for u in us:
            m = len(vs)
            vs += [place(face, u + a * (w / 2 + 0.02), o - t / 2 + b * (t / 2 + 0.02), z + h + 0.06) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))] + [place(face, u, o - t / 2, z + h + point)]
            quad = [(m, m + 1, m + 4), (m + 1, m + 2, m + 4), (m + 2, m + 3, m + 4), (m + 3, m, m + 4)]
            fs += quad if face in "se" else [tuple(reversed(q)) for q in quad]
        raw(vs, fs, capmat or mat, 20.0, "Caputxes")


# --- Estalvi de materials -------------------------------------------------------------

THRIFT = {"MAT_ShipRust": RUST, TIMBER: SLEEPER, P_BLUE: ROOF, P_GREEN: ROOF, "MAT_KcLeaf": "MAT_KcLeafLight", YELLOW: ORANGE, "MAT_KcClothRed": "MAT_KcTarpOrange",
          IRON: RUST, ZINC: RUST, SALT: WEED, BLUE: W_BLUE}


def thrift(pairs, base=False):
    """Unifica materials gairebé iguals al final d'una peça: cada un és una crida de dibuix més.

    `pairs` = {material: substitut}; amb `base` hi suma la taula `THRIFT` d'atrezzo de casa flotant."""
    table = dict(THRIFT, **pairs) if base else pairs
    for obj in P:
        name = obj.data.materials[0].name if obj.data.materials else ""
        seen = set()
        while name in table and name not in seen:
            seen.add(name)
            name = table[name]
        if seen:
            L._assign(obj, name)


# --- Cases --------------------------------------------------------------------------

def letters(face, u, o, z, h, words, mat, depth=0.016, res=1):
    """Lletres de volum sobre qualsevol cara; `z` és la base."""
    yaw = {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]
    text(words, place(face, u, o, z), h, mat, depth, (pi / 2, 0, yaw), res=res)


def core(x0, x1, y0, y1, z0, z1, d=0.62):
    """Nucli fosc: perquè cap finestra no travessi la casa."""
    box((x1 - x0 - 2 * d, y1 - y0 - 2 * d, z1 - z0), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), DARK, 0.0, segs=1)


def tile_line(face, u0, u1, o, z, mat, h=0.15, d=0.03):
    """Filada de rajola llisa que ressalta de la façana."""
    f(face, (u0 + u1) / 2, o + d / 2 - 0.01, z, u1 - u0, d + 0.02, h, mat, 0.0)


def gutter_stain(face, spots, o, z0, z1, seed=0, mat=SALT):
    """Regalims prims i irregulars. `spots`: [(u, ample)]."""
    rng = Random(seed)
    for u, w in spots:
        a = z0 + (z1 - z0) * rng.uniform(0.0, 0.4)
        add(flat(face, [(u - w * 0.4, z1), (u - w * 0.22, a + 0.2), (u + w * 0.1, a), (u + w * 0.5, z1)], o - 0.02, o + 0.006, mat, "Regalim"))


# A les cases amb rajola hi ha molts acabats: els petits es fonen amb el més semblant
HOUSE = {"MAT_GlassDirty": GLASS, PLANK: PLANKG, ZINC: IRON, RUST: IRON, STEEL: IRON, ROPE: PLANKG, SLEEPER: "MAT_PoleWood", DRIFT: PLANKG,
         "MAT_RuinPlaster": "MAT_KcStuccoCream", "MAT_ShutterWood": "MAT_PoleWood", W_BROWN: "MAT_PoleWood", "MAT_KcThatch": PLANKG}


def testers(x0, x1, y0, y1, z, rise, mat, t=0.42):
    """Triangles de les dues mitgeres sota una teulada `gable_x`."""
    ym = (y0 + y1) / 2
    for a, b in ((x0, x0 + t), (x1 - t, x1)):
        add(loft([[(x, y0 + 0.05, z - 0.12), (x, y1 - 0.05, z - 0.12), (x, y1 - 0.05, z - 0.03), (x, ym, z + rise - 0.10), (x, y0 + 0.05, z - 0.03)] for x in (a, b)], "Tester", mat))


def clip_floor(obj):
    """Talla per z = 0 el que ha quedat sota l'aigua."""
    bpy.context.view_layer.update()
    mw = obj.matrix_world.copy()
    if min((mw @ v.co).z for v in obj.data.vertices) >= -0.02:
        return
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    inv = mw.inverted()
    co = inv @ Vector((0, 0, 0))
    no = (mw.to_3x3().transposed() @ Vector((0, 0, 1))).normalized()
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no, clear_inner=True)
    bm.to_mesh(obj.data)
    bm.free()


# --- Xapa ---------------------------------------------------------------------------

def grid_mesh(rows, mat, out, angle=35.0, name="Pell"):
    """Superfície de quadrats entre files de punts iguals; `out(centre)` diu cap on ha de mirar."""
    m = len(rows[0])
    vs = [Vector(p) for r in rows for p in r]
    fs = []
    for i in range(len(rows) - 1):
        for j in range(m - 1):
            q = (i * m + j, i * m + j + 1, i * m + m + j + 1, i * m + m + j)
            a, b, c, d = (vs[k] for k in q)
            n = (c - a).cross(d - b)
            if n.length < 1e-9:
                continue
            fs.append(q if n.dot(Vector(out((a + c) / 2))) > 0 else q[::-1])
    obj = raw(vs, fs, mat, angle, name)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
    bm.to_mesh(obj.data)
    bm.free()
    return face_now(obj)


def cbox(loc, rot=(0, 0, 0), mat="MAT_ContainerBlue", doors="tancades", frame="MAT_ContainerFrame", ribs=22, length=6.06, code=""):
    """Contenidor lleuger (uns 900 triangles) al llarg de X; `loc` és el centre de la base.

    `doors`: 'tancades', 'obertes' (capsa buida per dins) o ''. No posa col·lisions."""
    lx, ly, h = length / 2, 1.22, 2.59
    first = len(P)
    with group(loc, rot):
        for s in (-1, 1):
            pts = []
            for i in range(ribs):
                x = -lx + 0.12 + (2 * lx - 0.24) * i / ribs
                w = (2 * lx - 0.24) / ribs
                pts += [(x, 0.0), (x + w * 0.35, 0.0), (x + w * 0.5, 0.045), (x + w * 0.85, 0.045)]
            pts.append((lx - 0.12, 0.0))
            grid_mesh([[(x, s * (ly - 0.03 - d), z) for x, d in pts] for z in (0.10, h - 0.10)], mat, lambda c, s=s: (0, s, 0), 20.0)
            if doors == "obertes":
                grid_mesh([[(x, s * (ly - 0.09), z) for x in (-lx + 0.1, lx - 0.1)] for z in (0.10, h - 0.10)], frame, lambda c, s=s: (0, -s, 0))
        if doors != "obertes":
            box((2 * lx - 0.3, 2 * ly - 0.24, h - 0.3), (0, 0, h / 2), DARK, 0.0, segs=1)
        box((2 * lx - 0.1, 2 * ly - 0.1, 0.04), (0, 0, h - 0.05), mat, 0.0, segs=1)
        box((2 * lx - 0.1, 2 * ly - 0.1, 0.05), (0, 0, 0.12), PLANKG, 0.0, segs=1)
        rows = [(sx * (lx - 0.06), sy * (ly - 0.06), h / 2, 0.13, 0.13, h - 0.02) for sx in (-1, 1) for sy in (-1, 1)]
        for z in (0.075, h - 0.06):
            rows += [(0, s * (ly - 0.05), z, 2 * lx - 0.25, 0.09, 0.13) for s in (-1, 1)] + [(s * (lx - 0.05), 0, z, 0.09, 2 * ly - 0.25, 0.13) for s in (-1, 1)]
        boxes(rows, mat)
        boxes([(sx * (lx - 0.075), sy * (ly - 0.075), z, 0.17, 0.17, 0.12) for sx in (-1, 1) for sy in (-1, 1) for z in (0.06, h - 0.06)], frame)
        f("w", 0, lx - 0.05, h / 2, 2 * ly - 0.26, 0.04, h - 0.26, mat, 0.0)
        for s in (-1, 1):
            if doors == "tancades":
                f("e", s * 0.545, lx - 0.045, h / 2, 1.05, 0.05, h - 0.28, mat, 0.0)
                fboxes("e", [(s * 0.545 + q, lx + 0.0, h / 2, 0.035, 0.035, h - 0.3) for q in (-0.26, 0.26)] + [(s * 0.545 + 0.02, lx + 0.01, 1.05, 0.5, 0.03, 0.045)], frame)
            elif doors == "obertes":
                with group((lx - 0.02, s * (ly - 0.04), 0), (0, 0, s * 0.35)):
                    box((1.05, 0.05, h - 0.28), (0.53, 0, h / 2), mat, 0.0, segs=1)
                    boxes([(0.27, s * -0.045, h / 2, 0.035, 0.035, h - 0.3), (0.80, s * -0.045, h / 2, 0.035, 0.035, h - 0.3)], frame)
        if code:
            letters("s", lx - 1.25, ly - 0.02, h - 0.52, 0.17, code, "MAT_ContainerWhite" if "White" not in mat else "MAT_ShipHull", 0.012, 0)
    for obj in P[first:]:
        if obj.data.attributes.get(L.FACING):
            face_now(obj)


def chain_links(a, b, sag=0.0, r=0.10, mat=RUST):
    """Cadena d'anelles alternades."""
    a, b = Vector(a), Vector(b)
    n = max(2, round((b - a).length / (r * 1.5)))
    for i in range(n + 1):
        t = i / n
        q = a.lerp(b, t) - Vector((0, 0, sag * 4 * t * (1 - t)))
        d = (b - a).normalized() - Vector((0, 0, sag * 4 * (1 - 2 * t) / (b - a).length))
        e = d.to_track_quat("X", "Z").to_euler()
        ring(r, r * 0.27, q, mat, (e.x + (pi / 2 if i % 2 else 0), e.y, e.z), 7, 4)


def stair_run(x0, y, z0, z1, n, run, w=0.95, mat="MAT_ShipDeck", side=0, rail=IRON):
    """Tram recte d'escala al llarg de X (`run` negatiu puja cap a -X) amb sarcies, col·lisions i barana."""
    rise = (z1 - z0) / n
    for i in range(n):
        x, z = x0 + run * (i + 0.5), z0 + rise * (i + 1)
        solid((abs(run), w, 0.2), (x, y, z - 0.1))
    boxes([(x0 + run * (i + 0.5), y, z0 + rise * (i + 1) - 0.02, abs(run) + 0.02, w - 0.05, 0.04) for i in range(n)], mat)
    e = Vector((x0 + run * n, y, z1))
    for s in (-1, 1):
        add(bar3((x0, y + s * w / 2, z0 + 0.04), (e.x, y + s * w / 2, z1 - 0.10), 0.05, 0.24, RUST, 0.0))
        if side and s != side:
            continue
        k = max(2, n // 5)
        for i in range(k + 1):
            p = Vector((x0, y + s * w / 2, z0)).lerp(Vector((e.x, y + s * w / 2, z1)), i / k)
            box((0.04, 0.04, 1.0), (p.x, p.y, p.z + 0.48), rail, 0.0, segs=1)
        for h in (0.52, 0.97):
            add(bar3((x0, y + s * w / 2, z0 + h), (e.x, y + s * w / 2, z1 + h), 0.04, 0.04, rail, 0.0))


def rail_run(points, z, mat=IRON, h=1.0, gap=1.5, solid_=True):
    """Barana de vaixell: muntants i tres tubs."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        d = Vector((x1 - x0, y1 - y0))
        n = max(1, round(d.length / gap))
        boxes([(x0 + d.x * i / n, y0 + d.y * i / n, z + h / 2 - 0.02, 0.045, 0.045, h) for i in range(n + 1)], mat)
        for q in (0.38, 0.70, 1.0):
            add(bar3((x0, y0, z + h * q), (x1, y1, z + h * q), 0.04, 0.04, mat, 0.0))
        if solid_:
            solid((d.length, 0.08, h), ((x0 + x1) / 2, (y0 + y1) / 2, z + h / 2), math_deg(atan2(d.y, d.x)))


# --- Obra gran -----------------------------------------------------------------------

def prism(points, z0, z1, mat, bevel=0.0, taper=1.0, name="Prisma"):
    """Prisma de contorn antihorari qualsevol; `taper` encongeix el contorn de dalt respecte del centre."""
    c = sum((Vector(p) for p in points), Vector((0, 0))) / len(points)
    top = [c + (Vector(p) - c) * taper for p in points]
    obj = loft([[(p[0], p[1], z0) for p in points], [(p[0], p[1], z1) for p in top]], name, mat)
    L._shade(obj, 25.0)
    return add(obj)


def offset(points, d):
    """Contorn antihorari desplaçat `d` cap enfora."""
    n, out = len(points), []
    for i in range(n):
        a, b, c = Vector(points[i - 1]), Vector(points[i]), Vector(points[(i + 1) % n])
        e, g = (b - a).normalized(), (c - b).normalized()
        na, nb = Vector((e.y, -e.x)), Vector((g.y, -g.x))
        m = (na + nb).normalized()
        out.append(tuple(b + m * d / max(0.3, m.dot(na))))
    return out


def crown_merlons(face, u0, u1, o, z, w=0.92, gap=0.58, h=0.76, t=0.30, mat=GODELLA, skip=()):
    """Merlets de la Llotja i dels palaus valencians: dau amb motllura i corona de tres puntes."""
    n = max(1, round((u1 - u0 + gap) / (w + gap)))
    st = (u1 - u0 - w) / max(1, n - 1)
    items, vs, fs = [], [], []
    for i in range(n):
        if i in skip:
            continue
        u = u0 + w / 2 + st * i
        items += [(u, o - t / 2, z + h * 0.40, w * 0.80, t, h * 0.80), (u, o - t / 2, z + h * 0.84, w, t + 0.12, 0.12)]
        for k, hh in ((-1, 0.42), (0, 0.62), (1, 0.42)):
            m, c, r = len(vs), u + k * w * 0.33, w * 0.165
            zz = z + h * 0.84 + 0.055
            vs += [place(face, c + a * r, o - t / 2 + b * t * 0.42, zz) for a, b in ((-1, 1), (1, 1), (1, -1), (-1, -1))] + [place(face, c, o - t / 2, zz + hh)]
            fs += [(m + q, m + (q + 1) % 4, m + 4) for q in range(4)]
    fboxes(face, items, mat)
    obj = raw(vs, fs, mat, 20.0, "Corones")
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()


def gablet(face, u, o, z, w, h, mat=GODELLA, d=0.14, crockets=4):
    """Gablet gòtic sobre un arc: dos rampants, fulles i floró. `z` és el peu dels rampants."""
    for s in (-1, 1):
        a, b = place(face, u + s * w / 2, o + d / 2 - 0.02, z), place(face, u, o + d / 2 - 0.02, z + h)
        add(bar3(a, b, d, 0.13, mat, 0.0))
        for i in range(1, crockets):
            t = i / crockets
            box((0.13, 0.13, 0.13), place(face, u + s * (w / 2 * (1 - t) + 0.07), o + d / 2, z + h * t + 0.05), mat, 0.0, (0.6, 0.6, 0.4), 1)
    f(face, u, o + d / 2 - 0.01, z + h + 0.18, 0.12, 0.12, 0.5, mat, 0.0)
    f(face, u, o + d / 2 - 0.01, z + h + 0.34, 0.36, 0.13, 0.12, mat, 0.0)
    ball(0.10, place(face, u, o + d / 2, z + h + 0.50), mat, segs=6)


def bell(x, y, z, r, mat="MAT_KcCopperGreen", yoke=True):
    """Campana penjada: `z` és la boca. Fa 1,15 vegades el diàmetre d'alt."""
    turn([(r * 0.90, 0.02), (r, 0), (r * 1.02, r * 0.10), (r * 0.80, r * 0.42), (r * 0.62, r * 1.0), (r * 0.55, r * 1.45), (r * 0.40, r * 1.66), (0, r * 1.72)], mat, (x, y, z), segs=14, angle=50)
    ball(r * 0.13, (x, y, z + r * 0.02), IRON, segs=6)
    pipe([(x, y, z + r * 0.05), (x, y, z + r * 1.4)], r * 0.04, IRON, 0, 5)
    if yoke:
        box((r * 1.7, r * 0.42, r * 0.55), (x, y, z + r * 1.95), SLEEPER, 0.02, segs=1)
        box((r * 0.9, r * 0.36, r * 0.45), (x, y, z + r * 2.40), SLEEPER, 0.02, segs=1)
