"""Barcelona, l'Eixample modernista: el portal amb porter i el xamfrà amb tribuna, que casen amb les façanes de `bcn_eixample.py`."""
from bcn_parts import *  # noqa: F401,F403
from bcn_eixample import FINE, FLOORS, SGG, balconera, crown_cornice, rustic_base
import furn_bones
from furn_bones import long_bone, skull


def porter(x, y, z, yaw=0.0):
    """El porter, amb els ossos en materials que `CityKit` sap pintar."""
    keep = furn_bones.BONE, furn_bones.CAVITY, furn_bones.TEETH
    furn_bones.BONE, furn_bones.CAVITY, furn_bones.TEETH, furn_bones._skull = "MAT_KcScoCream", DARK, "MAT_KcScoCream", None
    porter_body(x, y, z, yaw)
    furn_bones.BONE, furn_bones.CAVITY, furn_bones.TEETH = keep
    furn_bones._skull = None


def porter_body(x, y, z, yaw):
    """Esquelet assegut a la cadira, amb la gorra i la jaqueta de l'uniforme."""
    with group((x, y, z), (0, 0, yaw)):
        for sx in (-1, 1):
            for sy in (-1, 1):
                box((0.04, 0.04, 0.46), (sx * 0.20, sy * 0.20, 0.23), TIMBER, 0.0)
            box((0.04, 0.04, 0.55), (sx * 0.20, 0.21, 0.73), TIMBER, 0.0)
        box((0.46, 0.46, 0.05), (0, 0, 0.46), JOINERY, 0.01)
        for zz in (0.72, 0.95):
            box((0.42, 0.03, 0.09), (0, 0.21, zz), TIMBER, 0.0)
        # Jaqueta buida, vinclada endavant
        rows = []
        for zz, rx, ry, cy in ((0.49, .20, .14, 0.03), (0.66, .17, .12, 0.05), (0.86, .19, .12, 0.03), (0.99, .20, .10, -0.01), (1.05, .13, .08, -0.03), (1.08, .06, .055, -0.04)):
            rows.append([(rx * (1 + 0.06 * sin(5 * t)) * cos(t), cy + ry * (1 + 0.08 * sin(4 * t + zz * 9)) * sin(t), zz) for t in (tau * i / 14 for i in range(14))])
        L._shade(add(loft(rows, "Jaqueta", "MAT_KcClothPurple")), 60.0)
        for i in range(4):
            ball(0.018, (0.03, -0.088 - 0.010 * (i in (1, 2)), 0.62 + 0.10 * i), BRASS, segs=6)
        for s in (-1, 1):
            add(tube([(s * 0.18, 0.0, 0.98), (s * 0.24, -0.02, 0.74), (s * 0.17, -0.20, 0.60)], 0.052, "MAT_KcClothPurple", 3, 8, 0.045))
            long_bone((s * 0.17, -0.19, 0.60), (s * 0.12, -0.30, 0.555), 0.010, 3 + s)
            add(tube([(s * 0.09, 0.0, 0.52), (s * 0.11, -0.40, 0.52), (s * 0.12, -0.44, 0.40), (s * 0.12, -0.42, 0.14)], 0.068, "MAT_KcMetalBlack", 2, 8, 0.05))
            long_bone((s * 0.12, -0.42, 0.18), (s * 0.12, -0.42, 0.06), 0.013, 5 + s)
            box((0.09, 0.25, 0.08), (s * 0.13, -0.48, 0.04), "MAT_KcMetalBlack", 0.03)
        skull((0.01, -0.06, 1.07), 0.25, -0.32, 0.18, True, 2)
        turn([(0, 0.02), (0.112, 0.0), (0.112, 0.05), (0.135, 0.09), (0, 0.11)], "MAT_KcClothPurple", (0.01, -0.03, 1.215), (0.30, 0.16, 0.2), segs=14, angle=40)
        box((0.15, 0.09, 0.012), (0.03, -0.135, 1.185), "MAT_KcMetalBlack", 0.0, (0.5, 0.1, 0.2))


@asset("BCN_PortalModernista", "Portal modernista amb porter", "modul", "barcelona", budget=15000)
def portal():
    """4 m d'ample, 4 de fons i 4,8 d'alt: una planta baixa per posar sota qualsevol pis. El pas és lliure de davant a darrere (1,5 × 2,9 m)."""
    H = PB
    # Façana de pedra ondulada amb una obertura d'ala de papallona
    curve_ = lambda n=20: [(1.32 * cos(t) * (1 - 0.18 * max(0.0, sin(t)) ** 3), 1.75 + 2.05 * max(0.0, sin(t)) ** 0.85 + 0.10 * abs(sin(3 * t)) * (sin(t) > 0.05)) for t in (pi * i / n for i in range(n + 1))]
    c = curve_()
    out_ = []
    for u, z in c:
        dx, dz = u, z - 1.7
        k = min(2.0 / abs(dx) if abs(dx) > 1e-6 else 1e9, (H - 1.7) / dz if dz > 1e-6 else 1e9)
        out_.append((dx * k, 1.7 + dz * k))
    wave = lambda u, z: 0.06 * sin(u * 2.6 + z * 1.4) + 0.10 * max(0.0, 1 - z / 0.9)
    rings = []
    for (p, q) in zip(c, out_):
        rings.append([place("s", p[0], -0.50, p[1]), place("s", p[0], 0.10 + wave(*p), p[1]), place("s", (p[0] + q[0]) / 2, 0.02 + wave(*p) * 0.6, (p[1] + q[1]) / 2), place("s", q[0], 0.0, q[1]), place("s", q[0], -0.50, q[1])])
    corner_ = []
    for a, b, qa, qb in zip(rings, rings[1:], out_, out_[1:]):
        corner_.append(a)
        if (abs(qa[1] - H) < 1e-6) != (abs(qb[1] - H) < 1e-6):
            m = [(Vector(x) + Vector(y)) / 2 for x, y in zip(a, b)]
            s = 1 if qa[0] + qb[0] > 0 else -1
            m[3], m[4] = Vector(place("s", 2.0 * s, 0.0, H)), Vector(place("s", 2.0 * s, -0.50, H))
            corner_.append(m)
    corner_.append(rings[-1])
    L._shade(add(loft(corner_, "Portada", MONT)), 50.0)
    for s in (-1, 1):
        prof = [(-0.5, 0.0), (0.22, 0.0), (0.20, 0.35), (0.10, 0.9), (0.10, 1.76), (-0.5, 1.76)]
        add(loft([[place("s", u, a if a < 0 else a * k, b) for a, b in prof] for u, k in ((s * 1.32, 1.0), (s * 1.62, 0.8), (s * 2.0, 0.05))], "Brancal", MONT))
        solid((0.68, 0.6, H), (s * 1.66, 0.22, H / 2))
    solid((2.64, 0.5, 0.95), (0, 0.25, 4.3))
    # Fulles i flors esculpides que ressegueixen l'arc
    bars([([Vector(place("s", u * 1.10, 0.15 + wave(u, z), 1.75 + (z - 1.75) * 1.06)) for u, z in c], (0, -1, 0))], 0.13, PALE, 0.10, shade=60)
    for i in range(2, len(c) - 2, 2):
        u, z = c[i][0] * 1.24, 1.75 + (c[i][1] - 1.75) * 1.14
        for k in range(5):
            a = tau * k / 5 + i
            ball(0.055, place("s", u + 0.065 * cos(a), 0.12, z + 0.065 * sin(a)), PALE, (1, 0.7, 1), 6)
        ball(0.04, place("s", u, 0.17, z), "MAT_KcScaleYellow", segs=6)
    # Tarja de vidre i ferro, amb el número de la casa
    f("s", 0, -0.34, 3.35, 2.35, 0.03, 0.95, "MAT_StainedBlue", 0.0)
    items = [[(0, 2.9), (0.1 * s, 3.2), (0.45 * s, 3.55), (0.95 * s, 3.5)] for s in (-1, 1)] + [curl(s * 0.55, 3.18, 0.24, pi / 2, 1.4, s, 12) for s in (-1, 1)] + [[(-1.2, 2.88), (1.2, 2.88)], [(-1.2, 3.02), (1.2, 3.02)]]
    bars([([Vector(place("s", u, -0.31, z)) for u, z in ln], (0, -1, 0)) for ln in items], 0.045, FERRO, 0.05)
    turn([(0.24, 0), (0.24, 0.03), (0.20, 0.05), (0, 0.05)], "MAT_KcGlazeWhite", place("s", 0, -0.30, 3.42), (pi / 2, 0, 0), segs=16)
    text("214", place("s", 0, -0.215, 3.335), 0.17, "MAT_KcMetalBlack", 0.05, res=1)
    # Porta de dues fulles: una de tancada i l'altra oberta cap endins
    def door_leaf():
        f("s", 0.0, 0.0, 0.45, 1.14, 0.05, 0.88, JOINERY, 0.0)
        boxes("s", [(-0.54, 0, 1.45, 0.09, 0.055, 2.86), (0.54, 0, 1.45, 0.09, 0.055, 2.86), (0, 0, 2.84, 1.1, 0.055, 0.09), (0, 0, 0.93, 1.1, 0.055, 0.09)], JOINERY)
        f("s", 0, 0, 1.88, 1.0, 0.012, 1.85, DARKG, 0.0)
        ln = [[(-0.45, 1.0), (-0.1, 1.5), (-0.42, 2.1), (-0.05, 2.75)], [(0.45, 1.0), (0.12, 1.6), (0.42, 2.2), (0.08, 2.75)], curl(-0.05, 1.95, 0.24, 0, 1.3, 1, 10), curl(0.1, 1.35, 0.18, pi, 1.2, -1, 10)]
        bars([([Vector(place("s", u, 0.03, z)) for u, z in q], (0, -1, 0)) for q in ln], 0.035, FERRO, 0.025)
        boxes("s", [(0, 0.03, 0.45, 0.72, 0.03, 0.5)], JOINERY)
        pipe([place("s", -0.44, 0.03, 1.05), place("s", -0.44, 0.09, 1.10), place("s", -0.44, 0.09, 1.45), place("s", -0.44, 0.03, 1.5)], 0.014, BRASS, 0.03, 6)
    with group((0.60, 0.33, 0)):
        door_leaf()
    with group((-1.17, 0.40, 0), (0, 0, radians(98))):
        with group((0.58, 0, 0)):
            door_leaf()
    solid((1.2, 0.1, 2.9), (0.60, 0.33, 1.45))
    solid((0.12, 1.2, 2.9), (-1.24, 0.96, 1.45))
    # Vestíbul: terra hidràulic, arrambador de rajola i volta esgrafiada
    f("s", 0, -2.0, 0.02, 3.98, 3.98, 0.05, "MAT_KcHydraulic", 0.0)
    solid((4, 4, 0.05), (0, 2.0, 0.02))
    for face, s in (("e", -1), ("w", 1)):
        f("s", s * 1.90, -2.25, H / 2, 0.20, 3.5, H, "MAT_KcScoCream", 0.0)
        f("s", s * 1.785, -2.25, 0.78, 0.03, 3.46, 1.46, "MAT_KcScaleYellow", 0.0)
        f("s", s * 1.775, -2.25, 1.54, 0.05, 3.46, 0.08, "MAT_KcScaleBlue", 0.0)
        f("s", s * 1.79, -2.25, 2.35, 0.02, 3.46, 1.5, SGG, 0.0)
        solid((0.2, 3.5, H), (s * 1.90, 2.25, H / 2))
    vault = [(-1.82, 3.15)] + [(-1.82 * cos(pi * i / 10), 3.15 + 0.95 * sin(pi * i / 10)) for i in range(1, 10)] + [(1.82, 3.15)]
    rings = [[(u, y, z) for u, z in vault] + [(2.0, y, H), (-2.0, y, H)] for y in (0.48, 4.0)]
    add(loft(rings, "Volta", "MAT_KcScoCream"))
    for y in (0.62, 2.2, 3.9):
        bars([([Vector((u * 0.99, y, z - 0.02)) for u, z in vault], (0, 1, 0))], 0.10, PALE, 0.20)
    # Garita del porter, amb finestreta, correu i ell a dins
    x0, x1, y0, y1 = 0.72, 1.76, 2.05, 3.75
    f("s", (x0 + x1) / 2, -y0, 0.50, x1 - x0, 0.06, 0.95, JOINERY, 0.0)
    f("s", x0, -(y0 + y1) / 2, 0.50, 0.06, y1 - y0, 0.95, JOINERY, 0.0)
    boxes("w", [(y0 + 0.28 + 0.56 * i, -x0 + 0.04, 0.5, 0.40, 0.03, 0.62) for i in range(3)], JOINERY)
    f("s", x0 - 0.02, -(y0 + y1) / 2, 1.0, 0.24, y1 - y0 + 0.1, 0.05, "MAT_KcVarnishedWood", 0.0)
    bars([[(x, y, 0.95), (x, y, 2.35)] for x, y in ((x0, y0), (x0, (y0 + y1) / 2), (x0, y1), (x1 - 0.03, y0))] + [[(x0, y1, 2.35), (x0, y0, 2.35), (x1, y0, 2.35)]], 0.07, JOINERY)
    f("s", x0, -(y0 + y1) / 2 - 0.42, 1.68, 0.02, 0.80, 1.3, GLASS, 0.0)
    f("s", (x0 + x1) / 2, -y0, 1.68, x1 - x0 - 0.1, 0.02, 1.3, GLASS, 0.0)
    f("s", (x0 + x1) / 2, -(y0 + y1) / 2, 2.41, x1 - x0 + 0.12, y1 - y0 + 0.12, 0.08, JOINERY, 0.0)
    solid((x1 - x0, y1 - y0, 2.4), ((x0 + x1) / 2, (y0 + y1) / 2, 1.2))
    porter(1.28, 2.95, 0.045, radians(-68))
    boxes("e", [(3.0 + 0.24 * (i - 1.5), -1.70, 1.75 + 0.19 * k, 0.22, 0.15, 0.17) for i in range(4) for k in range(4)], "MAT_KcVarnishedWood")
    boxes("e", [(3.0 + 0.24 * (i - 1.5), -1.62, 1.79 + 0.19 * k, 0.12, 0.012, 0.025) for i in range(4) for k in range(4)], BRASS)
    f("e", 3.0, -1.71, 2.45, 1.02, 0.18, 0.06, "MAT_KcVarnishedWood", 0.0)
    f("s", x0 + 0.52, -y0 + 0.045, 2.18, 0.70, 0.03, 0.18, "MAT_KcScoCream", 0.0)
    text("PORTERIA", (x0 + 0.52, y0 - 0.075, 2.13), 0.10, "MAT_KcMetalBlack", 0.03, res=1)
    # Llum penjat i fullaraca que ha entrat del carrer
    pipe([(-0.2, 1.8, 4.10), (-0.2, 1.8, 3.35)], 0.012, BRASS, 0.0, 6)
    turn([(0.0, 0.0), (0.13, 0.06), (0.17, 0.22), (0.10, 0.36), (0.03, 0.42)], "MAT_LampWarm", (-0.2, 1.8, 2.95), segs=8, angle=20)
    ring(0.165, 0.014, (-0.2, 1.8, 3.17), BRASS, a=12, b=5)
    anchor("light", (-0.2, 1.8, 2.9))
    rng = Random(6)
    for i in range(22):
        with group((rng.uniform(-1.0, 0.6), 0.6 + 2.4 * rng.random() ** 2, 0.052 + 0.003 * (i % 4)), (0, 0, rng.uniform(0, 6))):
            box((0.12, 0.07, 0.008), (0, 0, 0), "MAT_KcDryLeaf", 0.0)
    anchor("door", (0, 0, 0), 0, 1.5, 2.9)
    anchor("door", (-0.5, 4.0, 0.045), 180, 2.2, 3.0)
    f("s", 0, 0.30, 0.02, 2.5, 0.7, 0.05, MONT, 0.0)


# --- Xamfrà ----------------------------------------------------------------------------------------

def miter(obj):
    """Talla a 45° els dos caps d'un mur de xamfrà perquè no surti dels catets."""
    bpy.context.view_layer.update()
    for v in obj.data.vertices:
        if v.co.y > 0:
            lim = CH / 2 - v.co.y
            v.co.x = max(-lim, min(lim, v.co.x))
    return add(obj)


@asset("BCN_XamfraModernista", "Xamfrà modernista amb tribuna", "modul", "barcelona", budget=15000)
def xamfra():
    """Triangle de catets de 8 m amb el xamfrà d'11,31 m al davant (26 m amb la cúpula). Centre del quadrat de cantonada de 8 × 8, girat 45°; planta baixa i pisos a les mateixes cotes que les façanes."""
    h2 = CH / 2
    ax = (-4.15, 4.15)
    ground = [(0, 2.0, 2.2, 4.0), (-2.75, 2.15, 2.0, 3.3), (2.75, 2.15, 2.0, 3.3), (-4.75, 2.15, 1.05, 3.3), (4.75, 2.15, 1.05, 3.3)]
    holes = [(u, z + 1.32, 1.15, 2.55) for z in FLOORS for u in ax] + [(u, z + 1.32, 1.0, 2.55) for z in FLOORS[3:] for u in (-1.45, 0.0, 1.45)]
    miter(wall("s", -h2, h2, 0, PB, -0.45, 0, MONT, ground, None, 0.0))
    miter(wall("s", -h2, h2, PB, TOP, -0.45, 0, SGG, holes, None, 0.0))
    add(prism_xy([(-h2 + 0.45, 0.449), (h2 - 0.45, 0.449), (0, h2)], 0, TOP - 0.02, BRICK))
    add(prism_xy([(-h2 + 0.3, 0.3), (h2 - 0.3, 0.3), (0, h2 - 0.01)], TOP - 0.03, TOP + 0.04, "MAT_RoofTile"))
    for s in (-1, 1):
        # Ampit de mitgera al llarg dels catets
        a, b = Vector((s * (h2 - 0.42), 0.30, TOP + 0.30)), Vector((0, h2 - 0.14, TOP + 0.30))
        bars([[a, b]], 0.24, BRICK, 0.58, caps=True)
        bars([[a + Vector((0, 0, 0.32)), b + Vector((0, 0, 0.32))]], 0.34, PALE, 0.06, caps=True)
    solid((CH - 1.4, 1.4, TOP), (0, 0.7, TOP / 2))
    solid((CH - 4.2, 1.4, TOP), (0, 2.1, TOP / 2))
    solid((CH - 7.0, 1.4, TOP), (0, 3.5, TOP / 2))
    # Farmàcia als baixos
    rustic_base("s", -h2 + 0.05, h2 - 0.05, 0.0, ground, courses=7)
    for i, (u, z, w, h) in enumerate(ground):
        zs = z + h / 2 - (0.75 if w > 1.5 else 0.45)
        c = arch_panel("s", u, zs, w, z + h / 2 - zs, zs, "ferradura" if i == 0 else "carpanell", -0.44, -0.01, MONT, inner=w - 0.12 if i == 0 else None, n=14 if i == 0 else 8)
        arch_band("s", c, 0.0, 0.17, 0.10, PALE, feet=0.6)
        if i:
            window(P, "s", u, z, w, h, -0.32, DARKG if i % 2 else GLASS, JOINERY, 3 if w > 1.5 else 2, 1, None, 0.0)
            f("s", u, -0.27, z - h / 2 + 0.35, w - 0.06, 0.06, 0.7, "MAT_KcVarnishedWood", 0.0)
            f("s", u, -0.26, zs + 0.05, w - 0.06, 0.05, 0.08, JOINERY, 0.0)
            f("s", u, -0.12, 0.25, w, 0.4, 0.5, MONT, 0.0)
    leaf("s", 0, -0.34, 0, 2.1, 2.7, "MAT_KcVarnishedWood")
    f("s", 0, -0.36, 3.3, 2.1, 0.03, 1.2, "MAT_StainedAmber", 0.0)
    f("s", 0, -0.33, 2.74, 2.12, 0.08, 0.08, JOINERY, 0.0)
    anchor("door", (0, 0, 0), 0, 2.0, 2.7)
    f("s", 0, 0.05, 4.33, 5.4, 0.08, 0.52, TREN, 0.0)
    boxes("s", [(0, 0.06, 4.33 + s * 0.29, 5.5, 0.14, 0.07) for s in (-1, 1)], PALE)
    text("FARMÀCIA", place("s", 0, 0.105, 4.17), 0.32, "MAT_KcScaleBlue", 0.04, squeeze=1.3, res=1)
    anchor("sign", (0, -0.14, 4.33))
    moulding("s", -h2, h2, 0.0, PB - 0.14, ((0.05, 0.0), (0.12, 0.05), (0.22, 0.12), (0.22, 0.24), (0.04, 0.28)), PALE)
    # Tribuna de tres plantes, amb terrassa al damunt
    plan = [(-2.75, 0.0), (-2.15, 1.05), (2.15, 1.05), (2.75, 0.0)]
    tribuna("s", plan, 0.0, PB + 0.06, FL, 3, PALE, top=False, tint="MAT_StainedBlue", foot=0.20)
    z = PB + 3 * FL + 0.22
    add(loft([[place("s", u * 0.99, o - 0.02, zz) for u, o in plan] for zz in (z - 0.06, z)], "Terrassa", "MAT_KcHydraulic"))
    ferro = [(-2.70, 0.0), (-2.10, -1.02), (2.10, -1.02), (2.70, 0.0)]
    forja(ferro, z, 1.0, 0.20, FERRO, 0.10, "c", 0.9)
    frames = []
    for k, zf in enumerate(FLOORS):
        for i, u in enumerate(ax):
            balconera("s", u, zf + 0.04, 1.15, 2.55, 0.0, frames, True, (0.0, 0.85, 0.4)[(i + k) % 3], (i + k) % 4 == 2, k == 0)
            if k < 4:
                ferro_balco("s", u, 0.0, zf + 0.04, 1.95, 0.62, belly=0.12 if k < 2 else 0.0, motif="flor" if k == 0 else None, gap=0.22, every=1.0)
        if k >= 3:
            for i, u in enumerate((-1.45, 0.0, 1.45)):
                balconera("s", u, zf + 0.04, 1.0, 2.55, 0.0, frames, True, (0.0, 0.5, 0.0)[(i + k) % 3], i == k - 3)
        if k:
            for s in (-1, 1):
                a, b = (2.85, h2) if k < 3 else (0.0, h2)
                moulding("s", min(s * a, s * b), max(s * a, s * b), 0.0, zf - 0.10, FINE, MONT)
    ferro_balco("s", 0, 0.0, FLOORS[4] + 0.04, 4.3, 0.5, belly=0.0, motif=None, gap=0.2, corbels=4)
    boxes("s", frames, MONT)
    # Columnes adossades als caps, que tapen la junta amb la casa veïna
    for s in (-1, 1):
        x = s * (h2 - 0.20)
        turn([(0.34, 0), (0.30, 0.3), (0.22, 0.5), (0.22, TOP - PB - 1.4), (0.34, TOP - PB - 1.0), (0.34, TOP - PB - 0.7), (0.26, TOP - PB - 0.5)], PALE, (x, 0.02, PB + 0.14), segs=12, angle=40)
        turn([(0.26, 0), (0.36, 0.2), (0.36, 0.9), (0.22, 1.2), (0.32, 1.7), (0.10, 2.4), (0, 2.5)], TREN, (x, 0.02, TOP + 0.02), segs=8, angle=45)
    crown_cornice("s", -h2 + 0.1, h2 - 0.1, 0.0, parapet=False, step=0.7)
    for s in (-1, 1):
        a, b = sorted((s * 2.05, s * (h2 - 0.45)))
        balustrada("s", a, b, 0.05, TOP + 0.05, 0.84, 0.42, PALE, missing=(2,) if s < 0 else (5, 6))
    # Torratxa central amb cúpula d'escata
    y = 1.55
    turn([(2.0, 0), (2.0, 0.5), (1.82, 0.6), (1.82, 3.0), (2.12, 3.25), (2.12, 3.45), (1.95, 3.5)], MONT, (0, y, TOP), segs=16, angle=30)
    for i in range(16):
        if i % 2 == 0:
            with group((0, y, TOP), (0, 0, tau * i / 16 + pi / 16)):
                f("s", 0, 1.80, 1.85, 0.44, 0.06, 1.7, DARKG, 0.0)
                boxes("s", [(q * 0.28, 1.83, 1.85, 0.12, 0.14, 1.95) for q in (-1, 1)] + [(0, 1.84, 2.78, 0.70, 0.18, 0.14)], PALE)
    prof = [(1.98, 0), (2.02, 0.4), (1.90, 1.0), (1.55, 1.7), (1.05, 2.25), (0.50, 2.65), (0.34, 3.0)]
    turn(prof, "MAT_KcScaleGreen", (0, y, TOP + 3.45), segs=20, angle=60)
    bars([([Vector((q * 1.02 * cos(a), y + q * 1.02 * sin(a), TOP + 3.45 + k)) for q, k in prof], (cos(a), sin(a), 0)) for a in (tau * j / 8 for j in range(8))], 0.16, "MAT_KcScaleYellow", 0.10, sides=3)
    turn([(0.36, 0), (0.42, 0.15), (0.20, 0.4), (0.30, 0.8), (0.06, 1.2), (0.04, 1.9), (0, 1.9)], TREN, (0, y, TOP + 6.4), segs=10, angle=50)
    solid((3.6, 2.8, 5.2), (0, y, TOP + 2.6))
    # Veïnat: tendal, plantes, clapes i sacs a l'entrada
    awning("s", 2.75, 0.02, 3.95, 2.2, 1.1, 0.5, CLOTH, FERRO)
    for u, zz, w, hh, s in ((-3.2, 10.7, 0.6, 1.2, 2), (3.25, 13.9, 0.6, 1.4, 3), (-2.6, 18.9, 1.0, 1.3, 5), (5.15, 9.3, 0.6, 1.4, 6)):
        patch("s", u, 0.0, zz, w, hh, s)
    testos([(-4.75, -0.40, FLOORS[1] + 0.03, 0.15), (4.6, -0.40, FLOORS[2] + 0.03, 0.15), (-1.7, -0.75, z, 0.2), (1.8, -0.75, z, 0.2)], 4)

    anchor("light", (0, -0.5, 4.0))
    anchor("balcony", (0, -0.6, z))
    anchor("npc", (0, -0.55, z))
