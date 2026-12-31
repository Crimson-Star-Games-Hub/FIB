"""Puerto Hundido, marques de l'aigua: crosta de façana, fanal, cotxe, bus, canyís i troncs."""
from veh_parts import CHROME, INSIDE, TYRE, Hull, bumper, lamp, lip, seat, wheel, wheelhouse
from kit_calle import CASTING, lantern

from vlc_parts import *  # noqa: F401,F403
from vlc_parts import A

LOG = PLANKG


def cluster(points, seed=0, n=9, r=0.034, mat="MAT_KcSlate"):
    """Raïms de musclos de veritat: gotes clavades en ventall. `points`: [(punt, normal)]."""
    rng = Random(seed)
    vs, fs = [], []
    for p, g in points:
        p, g = Vector(p), Vector(g).normalized()
        e = g.orthogonal().normalized()
        up = g.cross(e)
        for _ in range(n):
            a, d = rng.random() * tau, 0.10 * rng.random() ** 0.6
            c = p + (e * cos(a) + up * sin(a)) * d
            t = (g * rng.uniform(0.5, 1.0) + e * rng.uniform(-0.7, 0.7) + up * rng.uniform(-0.7, 0.7)).normalized()
            s = t.orthogonal().normalized()
            q = s.cross(t)
            k, ln = r * rng.uniform(0.7, 1.15), rng.uniform(0.07, 0.11)
            m = len(vs)
            vs += [c - t * 0.02] + [c + t * ln * 0.55 + (s * cos(tau * i / 6) * 0.55 + q * sin(tau * i / 6)) * k for i in range(6)] + [c + t * ln]
            for i in range(6):
                j = (i + 1) % 6
                fs += [(m, m + 1 + j, m + 1 + i), (m + 7, m + 1 + i, m + 1 + j)]
    obj = raw(vs, fs, mat, 60.0, "Musclos")
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()


def mussels(face, spots, o, seed=0, n=9):
    """`cluster` sobre una façana: [(u, z)]."""
    cluster([(place(face, u, o + 0.02, z), place(face, 0, 1, 0)) for u, z in spots], seed, n)


@asset("VLC_LiniaAigua", "Línia de musclos i algues", "modul", "valencia", prop=True, budget=6000)
def linia_aigua():
    """Crosta de 4 m × 1,1 m per enganxar a qualsevol façana: el pla de paret és a y = 0."""
    path = [(-2, 0), (2, 0)]
    waterline(path, 4, 1.10, 0.18)
    rng = Random(3)
    mussels("s", [(rng.uniform(-1.85, 1.85), rng.uniform(0.08, 0.50)) for _ in range(26)], 0.03, 2)
    strands([(rng.uniform(-1.9, 1.9), -0.035, rng.uniform(0.45, 0.76)) for _ in range(22)], 5, 5, 0.34)
    strands([(rng.uniform(-1.9, 1.9), -0.045, rng.uniform(0.3, 0.6)) for _ in range(10)], 6, 5, 0.26, "MAT_KcLeafLight")
    # Cargolins i glans de mar a la franja de sal
    for i in range(34):
        u, z, r = rng.uniform(-1.9, 1.9), rng.uniform(0.42, 0.66), rng.uniform(0.014, 0.028)
        turn([(r, 0), (r * 0.55, r * 1.1), (r * 0.35, r * 0.7), (0, r * 0.7)], SALT, (u, -0.022, z), (pi / 2, 0, 0), 6, 30)
    solid((4.0, 0.08, 0.8), (0, -0.03, 0.40))


@asset("VLC_FanalAlgues", "Fanal inclinat amb algues", "carrer", "valencia", prop=True, budget=6000)
def fanal_algues():
    """Fanal de fosa de 4 m, inclinat 9°; algú hi manté el llum encès i hi amarra la barca."""
    add(chunk(Random(4), (0.85, 0.80, 0.50), STONE_DARK, (0.02, 0.0, 0.10), rough=0.04))
    lean = radians(9)
    with group((0, 0, 0.12), (radians(-2), lean, 0)):
        turn([(0, 0), (0.24, 0), (0.24, 0.10), (0.19, 0.16), (0.17, 0.52), (0.20, 0.58), (0.20, 0.64), (0.13, 0.72), (0.10, 0.92), (0.125, 0.98), (0.075, 1.06),
              (0.060, 2.45), (0.095, 2.50), (0.095, 2.56), (0.055, 2.62), (0.045, 3.15), (0.085, 3.20), (0.05, 3.28), (0, 3.28)], "MAT_KcIronGreen", segs=14, angle=32)
        for i in range(8):
            a = tau * i / 8
            bar((0.195 * cos(a), 0.195 * sin(a), 0.17), (0.178 * cos(a), 0.178 * sin(a), 0.52), 0.024, 0.024, "MAT_KcIronGreen", 0)
        for s in (-1, 1):
            pipe([(s * 0.05, 0, 2.58), (s * 0.26, 0, 2.62), (s * 0.44, 0, 2.80), (s * 0.40, 0, 2.98)], 0.018, "MAT_KcIronGreen", 0.16, 6, 3)
            ball(0.034, (s * 0.40, 0, 3.0), "MAT_KcIronGreen", segs=8)
            pipe([(s * 0.05, 0, 2.95), (s * 0.17, 0, 2.86), (s * 0.24, 0, 2.66)], 0.012, "MAT_KcIronGreen", 0.08, 5, 2)
        ring_ = lambda r: [(r * cos(tau * i / 9), r * sin(tau * i / 9)) for i in range(9)]
        waterline(ring_(0.185), 3, 0.98, 9, True, False)
        strands([(0.17 * cos(a), 0.17 * sin(a), 0.75) for a in (0.4, 1.5, 2.6, 3.9, 5.2)], 2, 5, 0.36)
        mussels("s", [(-0.05, 0.36), (0.08, 0.50), (0.0, 0.22)], 0.17, 4, 8)
        mussels("n", [(0.05, 0.40), (-0.06, 0.25)], 0.17, 5, 8)
        lantern(0, 0, 3.24, 1.0)
        # Corda d'amarrar i boia
        lash(0, 0, 1.30, 0.075, 5)
        # Placa de carrer
        box((0.60, 0.014, 0.20), (0, -0.078, 2.02), "MAT_KcSignBlue", 0.003, segs=1)
        text("C. DE LA REINA", (0, -0.087, 1.985), 0.062, "MAT_KcSignWhite", 0.006, res=1)
        for z in (1.95, 2.09):
            ring(0.069, 0.007, (0, 0, z), RUST, a=10, b=4)
    import kit_lib
    kit_lib._anchors[:] = [q for q in kit_lib._anchors if q[0] != "light"]
    anchor("light", (3.5 * sin(lean), 0.10, 3.5))
    line((0.20, -0.06, 1.40), (0.62, -0.55, 0.12), -0.02, 0.012, ROPE, 6)
    buoy(0.66, -0.58, 0.14, 0.14, ORANGE)
    solid((0.7, 0.7, 1.1), (0.08, 0, 0.55))
    solid((0.30, 0.30, 2.5), (0.38, 0.06, 2.3))


@asset("VLC_CotxeSubmergit", "Cotxe submergit", "vehicle", "valencia", prop=True, budget=13500)
def cotxe_submergit():
    """Berlina clavada de morro al fang: aigua fins a la finestra. Mira a -Y; hi amarren les nanses."""
    import pilot_car as C
    parts = [C.body_shell(True), C.cabin(True)]
    parts.append(L.box((1.05, 3.9, 0.16), (0, 0, 0.33), mat_name=INSIDE, bevel=0.01, segs=1))
    parts += [L.torus(0.185, 0.011, (-0.33, 0.40, 0.90), (radians(62), 0, 0), "MAT_Rust", 16, 5), L.bar3((-0.33, 0.40, 0.90), (-0.33, 0.80, 0.72), 0.03, 0.03, "MAT_Rust", 0.0),
              L.bar3((-0.515, 0.40, 0.90), (-0.145, 0.40, 0.90), 0.02, 0.012, "MAT_Rust", 0.0), L.bar3((-0.74, 0.80, 0.72), (0.74, 0.80, 0.72), 0.06, 0.06, "MAT_Rust", 0.0),
              L.bar3((-0.33, 0.78, 0.74), (-0.33, 0.95, 0.34), 0.05, 0.05, "MAT_Rust", 0.0)]
    parts += [L.cylinder(0.04, 1.45, (0, y, 0.30), (0, pi / 2, 0), "MAT_Rust", 8) for y in (1.28, -1.22)]
    C.crush(parts, 0.5)
    for x, y in ((-0.7, 1.28), (0.7, 1.28), (-0.7, -1.22), (0.7, -1.22)):
        w = C.wheel(x, y, True, y > 0)
        for o in w:
            if len(o.data.polygons) > 300:
                m = o.modifiers.new("Alleuger", "DECIMATE")
                m.ratio = 0.18
                L._apply_mods(o)
        parts += w
    swap = {"MAT_CarPaint": "MAT_CarPaintGreen", "MAT_CarSteel": "MAT_CarRust"}
    with group((0, 0, -0.34), (radians(-7), radians(5), pi)):
        for o in parts:
            for i, m in enumerate(o.data.materials):
                if m.name in swap:
                    o.data.materials[i] = L.mat(swap[m.name])
            L._shade(o, 32.0)
            add(o)
            clip_floor(o)
    # Marca de l'aigua seguint la carrosseria: una pell que es pinta sobre les cares baixes
    bpy.context.view_layer.update()
    shell = parts[0]
    vs, fs = [], []
    rng = Random(6)
    me, mw = shell.data, shell.matrix_world
    rot = mw.to_3x3()
    for q in me.polygons:
        c, n = mw @ q.center, (rot @ q.normal).normalized()
        lim = 0.52 + 0.10 * noise.noise(c * 3.0)
        if abs(n.z) < 0.6 and c.z < lim and abs(c.x) > 0.55 or abs(n.z) < 0.6 and (c.z < lim and abs(c.y) > 1.85):
            k = len(vs)
            vs += [mw @ me.vertices[v].co + n * (0.014 + 0.02 * max(0, noise.noise((mw @ me.vertices[v].co) * 9))) for v in q.vertices]
            fs.append(tuple(range(k, k + len(q.vertices))))
    raw(vs, fs, WEED, 60.0, "Pell")
    low = [(mw @ q.center, (rot @ q.normal).normalized()) for q in me.polygons if q.area > 0.004]
    low = [(c, n) for c, n in low if 0.05 < c.z < 0.55 and abs(n.z) < 0.7 and n.dot(Vector((c.x, c.y * 0.5, 0))) > 0]
    cluster(rng.sample([q for q in low if q[0].z < 0.48], 14), 4, 8)
    strands([c + n * 0.03 for c, n in rng.sample(low, 24)], 3, 5, 0.30)
    # Fang que ha entrat i s'ha assentat al voltant
    heap = add(mound(2.5, 0.20, "MAT_KcEarth", 5))
    heap.scale = (0.62, 1.0, 1.0)
    bpy.context.view_layer.update()
    # Nansa sobre el sostre i corda cap a una boia
    zr = 1.17
    for z in (0.0, 0.16, 0.32):
        ring(0.20 - 0.03 * (z > 0.3), 0.010, (0.05, 0.42, zr + z), DRIFT, a=12, b=4)
    for i in range(7):
        a = tau * i / 7
        pipe([(0.05 + 0.20 * cos(a), 0.42 + 0.20 * sin(a), zr - 0.06), (0.05 + 0.20 * cos(a), 0.42 + 0.20 * sin(a), zr + 0.16), (0.05 + 0.17 * cos(a), 0.42 + 0.17 * sin(a), zr + 0.33), (0.05, 0.42, zr + 0.36)], 0.006, DRIFT, 0.04, 4, 2)
    crossed_net(lambda a, b: (0.05 + (0.205 - 0.03 * b) * cos(tau * a), 0.42 + (0.205 - 0.03 * b) * sin(tau * a), zr - 0.02 + 0.35 * b), 12, 4, 0.006)
    line((0.05, 0.42, zr + 0.35), (-1.12, 0.95, 0.10), -0.05, 0.010, ROPE, 8)
    buoy(-1.15, 0.98, 0.13, 0.13, YELLOW)
    solid((1.75, 4.2, 0.75), (0, 0, 0.38))
    solid((1.45, 1.9, 0.5), (0, 0.25, 0.95))


@asset("VLC_BusPont", "Bus fent de pont", "vehicle", "valencia", budget=15000)
def bus_pont():
    """12 m al llarg de X: s'hi passa per dins, de punta a punta, amb el terra a 0,60 m com les passeres."""
    dz, w = -0.20, 1.25
    n0 = len(P)
    h = Hull(1.40, 0.045)
    h.shell([(-5.22, 1.10, 0.50, 2.98, 0.24, 0.08, 0.08), (-5.05, 1.20, 0.40, 3.10, 0.26, 0.08, 0.05, 0.03), (-4.80, w, 0.36, 3.14, 0.27, 0.06, 0, 0.05),
             (4.75, w, 0.36, 3.14, 0.27, 0.06, 0, 0.05), (5.02, 1.21, 0.42, 3.08, 0.27, 0.07), (5.16, 1.13, 0.52, 2.96, 0.25, 0.07)], "MAT_CarPaintBlue", 0.8)
    h.hollow([(-5.6, 0.77), (-5.6, 2.80), (5.6, 2.80), (5.6, 0.77)], 0.94)
    h.hollow([(-4.9, 0.77), (-4.9, 2.90), (4.9, 2.90), (4.9, 0.77)], 1.10)
    for y in (-3.05, 2.75):
        h.arch(y, 0.44, 0.56, w)
    for s in (-1, 1):
        for i in range(8):
            y = -4.62 + i * 1.17
            glass = (True, False, "trencat", False, True, False, False, "trencat")[(i * 3 + (2 if s > 0 else 0)) % 8]
            h.side(s, w, [(y, 1.52), (y + 1.02, 1.52), (y + 1.02, 2.46), (y, 2.46)], glass, depth=0.20)
    h.finish((1.45, "MAT_KcMetalCream"), [((-1.2, 1.5, 0.9), 0.9, (0.08, 0, 0)), ((0.3, 1.8, 3.15), 1.2, (0, 0, -0.07)), ((1.2, -3.8, 1.0), 0.9, (-0.09, 0, 0))], 7)
    for s in (-1, 1):
        box((0.02, 9.2, 0.045), (s * (w + 0.004), 0.0, 1.445), CHROME, 0.0, segs=1)
        for y in (-3.05, 2.75):
            lip(s * (w - 0.005), y, 0.44, 0.56, "MAT_CarPaintBlue", 20, 160)
            turn([(0, -0.08), (0.27, -0.08), (0.29, 0.02), (0.20, 0.03), (0.16, -0.02), (0, -0.02)], "MAT_CarRust", (s * 1.06, y, 0.46), (0, s * pi / 2, 0), 12)
        lamp(s * 0.86, -5.20, 0.86, 0.10, "MAT_CarLens" if s < 0 else None)
        box((0.10, 0.05, 0.28), (s * 0.95, 5.15, 0.98), "MAT_CarTail", 0.0, segs=1)
        pipe([(s * 1.0, -4.95, 2.66), (s * 1.0, 0.0, 2.72), (s * 1.0, 4.85, 2.66)], 0.015, CHROME, 0, 6)
        for y in (-3.4, -1.1, 1.2, 3.5):
            cyl(0.017, 2.12, (s * 0.985, y, 1.83), CHROME, segs=6)
    box((1.9, 0.12, 0.30), (0, -5.16, 2.93), "MAT_KcMetalBlack", 0.02, segs=1)
    text("31  MALVA-ROSA", (0, -5.232, 2.86), 0.15, "MAT_KcSignWhite", 0.012, res=0)
    # Seients aprofitats com a banc i com a jardinera
    for x, y in ((0.70, -3.6), (0.70, -2.5), (-0.70, 1.9), (-0.70, 3.0), (0.70, 3.9)):
        seat(x, y, 1.20, 0.60)
        box((0.10, 0.10, 0.36), (x, y, 0.97), IRON, 0.0, segs=1)
        solid_bus(x, y, dz)
    for i, (x, y) in enumerate(((-0.86, -3.7), (-0.86, -1.6), (0.86, 0.6))):
        box((0.26, 0.90, 0.22), (x, y, 0.90), (W_GREEN, PLANK, W_GREEN)[i], 0.004, segs=1)
        for j in range(3):
            plant(x, y - 0.30 + 0.30 * j, 1.0, 0.42, 9, i * 3 + j, "MAT_KcLeafLight", 0.8, 0.08)
    lantern_oil(0.0, -2.2, 2.94, 0.14, False)
    lantern_oil(0.0, 2.6, 2.94, 0.14, False)
    # Passeres de taulons: dins i a tots dos caps
    boxes([(0, -5.55, 0.70, 1.9, 0.12, 0.10), (0, 5.55, 0.70, 1.9, 0.12, 0.10)], SLEEPER)
    deck(-0.93, 0.93, -6.0, 6.0, 0.80, 3, "y", 0.21, jag=0.01, collide=False)
    # El cos s'ha construït al llarg de Y: es gira i s'enfonsa
    bpy.context.view_layer.update()
    m = Matrix.Translation((0, 0, dz)) @ Matrix.Rotation(pi / 2, 4, "Z")
    for o in P[n0:]:
        o.matrix_world = m @ o.matrix_world
    bpy.context.view_layer.update()
    for x in (-5.85, 5.85):
        for y in (-0.98, 0.98):
            pile(x, y, 1.65, 0.07, int(x + y * 3), 0.7)
            solid((0.14, 0.14, 1.6), (x, y, 0.8))
            lash(x, y, 0.74, 0.07, 3)
        box((0.12, 2.1, 0.11), (x, 0, 0.46), SLEEPER, 0.0, segs=1)
    waterline([(-4.7, -1.255), (4.7, -1.255), (5.12, -1.14), (5.17, 1.14), (4.7, 1.255), (-4.7, 1.255), (-5.17, 1.14), (-5.17, -1.14)], 8, 0.72, 0.36, True)
    rng = Random(2)
    strands([(rng.uniform(-4.6, 4.6), s * 1.29, rng.uniform(0.42, 0.55)) for _ in range(12) for s in (-1, 1)], 3, 4, 0.32)
    # Al sostre: xarxa estesa, caixes i una olla que recull pluja
    crossed_net(lambda a, b: (-2.6 + 3.0 * a, -1.29 + 1.9 * b, 2.97 + 0.02 * sin(a * 9) - 0.75 * max(0, 0.16 - b) / 0.16), 16, 10)
    crossed_net(lambda a, b: (-2.6 + 3.0 * a, -1.28 - 0.03 * sin(a * 11), 2.22 - 0.35 * b), 16, 3)
    turn([(0, 0), (0.24, 0), (0.30, 0.42), (0.27, 0.42), (0.22, 0.05), (0, 0.05)], RUST, (3.2, 0.25, 2.97), segs=12)
    for i in range(4):
        buoy(1.0 + 0.3 * i, -0.55 + 0.08 * (i % 2), 3.10, 0.12, (ORANGE, "MAT_KcMetalYellow")[i % 2])
    thrift({"MAT_CarRust": RUST, SALT: WEED, "MAT_KcMetalYellow": ORANGE, IRON: RUST, DRIFT: PLANKG, "MAT_CarTail": RUST, "MAT_CarLens": "MAT_KcMetalCream", W_GREEN: "MAT_CarPaintBlue"})
    solid((11.9, 1.95, 0.14), (0, 0, DECK - 0.07))
    for s in (-1, 1):
        solid((10.3, 0.16, 2.3), (0, s * 1.17, 1.62))
    solid((10.3, 2.5, 0.2), (0, 0, 2.84))
    for x in (-2.6, 2.2):
        anchor("light", (x, 0, 2.3))
    anchor("npc", (0.9, 0.45, DECK), 180)


def solid_bus(x, y, dz):
    """Col·lisió d'un seient del bus, ja girada."""
    solid((0.55, 0.60, 0.75), (-y, x, 0.98 + dz * 0.0))


@asset("VLC_Canyis", "Bardissa de canyís", "natura", "valencia", budget=9000)
def canyis():
    """Mata de 4 × 1,8 m sobre un banc de fang; s'enfila al llarg de X."""
    rng = Random(7)
    spots = []
    while len(spots) < 150:
        x, y = rng.uniform(-1.95, 1.95), rng.gauss(0, 0.36)
        if abs(y) < 0.85 - 0.12 * sin(x * 2.2):
            spots.append((x, y))
    reeds(spots, 3)
    heap = add(mound(2.15, 0.16, "MAT_KcEarth", 4))
    heap.scale = (0.95, 0.46, 1)
    for i in range(16):
        a = tau * i / 16
        plant(1.85 * cos(a) * rng.uniform(0.8, 1), 0.72 * sin(a) * rng.uniform(0.7, 1), 0.02, 0.55, 8, i, "MAT_KcLeafLight" if i % 3 else "MAT_KcDryLeaf", 0.45, 0.035)
    # Brossa que hi queda enganxada
    box((0.95, 0.16, 0.03), (0.6, -0.66, 0.06), PLANKG, 0.0, (0, 0.05, 0.25), 1)
    buoy(-1.1, -0.62, 0.12, 0.11, ORANGE)
    turn([(0, 0), (0.045, 0), (0.045, 0.16), (0.016, 0.21), (0.016, 0.26), (0, 0.26)], "MAT_GlassDirty", (-0.4, -0.70, 0.05), (1.45, 0, 0.7), 8)
    solid((3.7, 1.0, 1.3), (0, 0, 0.65))


@asset("VLC_TroncEncallat", "Troncs i brossa encallats", "natura", "valencia", prop=True, budget=9000)
def tronc():
    """Embús d'uns 5 × 2,5 m: un tronc sencer amb arrels, posts, bidó, pneumàtic, xarxa i una porta."""
    rng = Random(9)
    trunk([(-2.5, 0.15, 0.32), (-1.6, 0.02, 0.33), (-0.6, 0.14, 0.40), (0.6, -0.16, 0.46), (1.5, 0.02, 0.74), (2.1, 0.16, 0.84), (2.7, 0.10, 1.12)], [0.34, 0.27, 0.25, 0.23, 0.18, 0.15, 0.07], LOG, 14, 0.24, 2, 5)
    for i in range(15):                   # arrels a l'aire
        a = tau * i / 15 + rng.uniform(-0.2, 0.2)
        ln = rng.uniform(0.30, 1.0)
        trunk([(-2.38, 0.15 + 0.12 * cos(a), 0.34 + 0.12 * sin(a)), (-2.62, 0.15 + 0.34 * ln * cos(a), max(0.06, 0.34 + 0.34 * ln * sin(a))), (-2.72 - 0.2 * rng.random(), 0.15 + 0.85 * ln * cos(a), max(0.03, 0.36 + 0.85 * ln * sin(a)))],
              [0.095, 0.045 + 0.02 * ln, 0.012], LOG, 6, 0.30, i, 3)
    for p, q, r in (((0.9, -0.1, 0.55), (1.25, -0.85, 1.15), (1.45, -1.05, 1.75)), ((1.5, 0.0, 0.70), (1.55, 0.65, 1.30), (1.9, 0.95, 1.55)), ((-0.3, 0.0, 0.45), (-0.45, 0.60, 0.62), (-0.35, 1.15, 0.45))):
        trunk([p, q, r], [0.085, 0.055, 0.018], LOG, 7, 0.22, int(p[0] * 9), 4)
    trunk([(-1.7, -1.05, 0.13), (0.0, -0.78, 0.17), (1.6, -0.95, 0.12)], [0.13, 0.12, 0.08], DRIFT, 9, 0.1, 5, 4)
    trunk([(-1.2, 0.95, 0.12), (0.4, 0.60, 0.20), (2.2, 0.85, 0.10)], [0.11, 0.10, 0.06], SLEEPER, 8, 0.1, 6, 4)
    boxes([(rng.uniform(-1.7, 1.7), rng.uniform(-0.9, 0.9), 0.05 + 0.055 * (i % 5), rng.uniform(0.8, 1.9), rng.uniform(0.10, 0.19), 0.03, rng.uniform(-0.9, 0.9), rng.uniform(-0.07, 0.07)) for i in range(13)], PLANKG)
    with group((0.35, -0.55, 0.62), (radians(24), radians(-6), 0.22)):
        box((1.95, 0.80, 0.045), (0, 0, 0), W_BLUE, 0.004, segs=1)
        for x in (-0.48, 0.46):
            box((0.72, 0.52, 0.02), (x, 0, 0.028), W_BLUE, 0.006, segs=1)
        ball(0.03, (0.88, -0.28, 0.05), "MAT_BrassAged", segs=8)
    A.drum(-1.05, -0.62, 0.30, ORANGE, 0.86, 0.28, True, (pi / 2 - 0.15, 0.0, 1.1))
    A.tyre((1.80, -0.62, 0.17), (0.35, 0.12, 0), 0.33, 0.20)
    crossed_net(lambda a, b: (-0.95 + 1.9 * a, 0.42 - 0.95 * b, 0.70 - 0.55 * (2 * b - 1) ** 2 + 0.05 * sin(a * 11 + b * 6) + 0.05 * a), 18, 11)
    for i in range(4):
        buoy(-0.7 + 0.42 * i, 0.40, 0.24 + 0.03 * i, 0.075, ("MAT_KcMetalYellow", ORANGE)[i % 2])
    strands([(rng.uniform(-2.0, 1.8), rng.choice((-1.0, -0.2, 0.25, 0.7)), rng.uniform(0.3, 0.52)) for _ in range(22)], 4, 6, 0.35)
    heap = add(mound(2.3, 0.14, "MAT_KcEarth", 8))
    heap.scale = (1.05, 0.55, 1)
    solid((4.8, 0.62, 0.62), (0.0, 0.05, 0.33))
    solid((3.4, 1.9, 0.26), (0, 0, 0.13))
