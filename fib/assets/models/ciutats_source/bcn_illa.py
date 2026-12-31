"""Barcelona, l'illa fortificada: els blocs tancats que s'han fet poble, cadascun amb bandera pròpia.

`BCN_XamfraVagons` ocupa el mateix quadrat de cantonada que `BCN_XamfraModernista`. Perquè el pas
arribi al pati, a cada costat s'hi ha de treure la primera façana del darrere: la meitat interior
dels dos catets queda oberta.
"""
from bcn_parts import *  # noqa: F401,F403

METRO_GREY = "MAT_KcMetalGrey"
SGR = "MAT_KcSgraffito"


def vago(length, z0=0.0, nose=(False, False), bogies=(-0.32, 0.32), boarded=(), seed=0, number="214", half=1.25, skirt=True):
    """Vagó de metro al llarg de X, centrat; el pis és a z0 + 1,05 (o a z0 + 0,15 sense bogis). Alçada, 3,55 m."""
    z = z0 if bogies else z0 - 0.90
    low = [(-half, 0.95), (-half, 1.88), (half, 1.88), (half, 0.95)]
    high = [(-half, 1.86), (-half, 2.98), (-half + 0.10, 3.24), (half - 0.10, 3.24), (half, 2.98), (half, 1.86)]
    roof = [(-half + 0.02, 3.16), (-half + 0.16, 3.36), (-0.55, 3.52), (0.55, 3.52), (half - 0.16, 3.36), (half - 0.02, 3.16)]
    for prof, mat, d in ((low, "MAT_KcMetalRed", 0.0), (high, "MAT_KcMetalCream", 0.0), (roof, METRO_GREY, 0.04)):
        L._shade(add(loft([[(x, y, z + q) for y, q in prof] for x in (-length / 2 - d, length / 2 + d)], "Caixa", mat)), 30.0)
    boxes("s", [(0, 0, z + 1.885, length + 0.01, 2 * half + 0.05, 0.05), (0, 0, z + 0.98, length + 0.01, 2 * half + 0.04, 0.09)], "MAT_KcMetalBlack")
    # Portes de dues fulles i finestres, a les dues bandes
    n = max(1, round(length / 3.6))
    glass, frames, dark, planks, rng = [], [], [], [], Random(seed)
    for face in "sn":
        rows = {"g": [], "f": [], "d": [], "p": []}
        for i in range(n):
            c = -length / 2 + length * (i + 0.5) / n
            for s in (-1, 1):
                rows["f"].append((c + s * 0.33, half + 0.012, z + 2.02, 0.63, 0.05, 2.0))
                rows["g"].append((c + s * 0.33, half + 0.030, z + 2.42, 0.40, 0.03, 0.86))
            rows["d"].append((c, half + 0.02, z + 2.02, 0.03, 0.05, 2.0))
            for s in (-1, 1):
                w = length / n / 2 - 0.66 - 0.24
                if w > 0.35:
                    u = c + s * (0.66 + 0.12 + w / 2)
                    rows["g"].append((u, half + 0.008, z + 2.45, w, 0.03, 0.80))
                    rows["f"] += [(u, half + 0.012, z + 2.45 + q * 0.42, w + 0.08, 0.05, 0.05) for q in (-1, 1)] + [(u + q * w / 2, half + 0.012, z + 2.45, 0.05, 0.05, 0.86) for q in (-1, 1)]
                    if boarded == "tot" or (face, i, s) in boarded:
                        rows["p"] += [(u + rng.uniform(-.04, .04), half + 0.06 + 0.012 * (k % 2), z + 2.17 + 0.27 * k, w + 0.25, 0.04, 0.17) for k in range(3)]
        glass.append((face, rows["g"]))
        for key, mat in (("f", "MAT_KcMetalRed"), ("g", DARKG), ("d", "MAT_KcMetalBlack"), ("p", PLANKG)):
            if rows[key]:
                boxes(face, rows[key], mat)
    # Testers: cabina amb parabrisa i fars, o tall cec
    for e, face, is_nose in ((-1, "w", nose[0]), (1, "e", nose[1])):
        o = length / 2
        if is_nose:
            for u in (-0.72, 0.72):
                f(face, u, o + 0.012, z + 2.42, 0.86, 0.04, 0.86, DARKG, 0.0)
                bars([[place(face, u + a * 0.45, o + 0.03, z + 2.42 + b * 0.45) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]], 0.06, "MAT_KcMetalBlack")
                turn([(0.15, 0), (0.15, 0.07), (0.11, 0.09), (0, 0.06)], "MAT_KcMetalCream", place(face, u * 1.12, o, z + 1.45), (pi / 2, 0, pi / 2 * e), segs=10)
                turn([(0.10, 0.06), (0.10, 0.082), (0, 0.095)], "MAT_LampWarm", place(face, u * 1.12, o, z + 1.45), (pi / 2, 0, pi / 2 * e), segs=8)
            f(face, 0, o + 0.03, z + 2.03, 0.52, 0.06, 2.0, "MAT_KcMetalRed", 0.0)
            f(face, 0, o + 0.05, z + 2.42, 0.34, 0.05, 0.84, DARKG, 0.0)
            f(face, 0, o + 0.01, z + 3.13, 1.3, 0.05, 0.22, "MAT_KcMetalBlack", 0.0)
            text(number, place(face, 0, o + 0.055, z + 3.06), 0.15, "MAT_KcMetalCream", 0.03, (pi / 2, 0, pi / 2 * e), res=1)
            f(face, 0, o + 0.10, z + 0.92, 2.3, 0.22, 0.20, "MAT_KcMetalBlack", 0.02)
            f(face, 0, o + 0.24, z + 0.80, 0.26, 0.36, 0.24, "MAT_KcMetalBlack", 0.02)
        else:
            f(face, 0, o + 0.02, z + 2.03, 0.80, 0.05, 2.0, "MAT_KcMetalBlack", 0.0)
    add(L.box((length - 0.3, 1.9, 0.26), (0, 0, z + 0.84), mat_name="MAT_KcMetalBlack", bevel=0.0))
    for b in bogies:
        x = b * length
        for dx in (-0.62, 0.62):
            for s in (-1, 1):
                turn([(0.0, -0.05), (0.38, -0.05), (0.42, -0.07), (0.42, -0.03), (0.38, 0.05), (0, 0.05)], RUST, (x + dx, s * 0.78, z + 0.40), (pi / 2, 0, 0), segs=12, angle=30)
        boxes("s", [(x, s * 0.95, z + 0.46, 1.9, 0.10, 0.22) for s in (-1, 1)] + [(x, 0, z + 0.62, 0.5, 1.9, 0.22)], "MAT_KcMetalBlack")


def spot(x, y, z, yaw=0.0, tilt=-0.3):
    """Reflector d'automòbil sobre un peu; ancora `light`."""
    bars([[(x, y, z), (x, y, z + 0.75)]], 0.06, STEEL)
    with group((x, y, z + 0.85), (0, 0, yaw)):
        turn([(0, -0.20), (0.12, -0.18), (0.22, 0.04), (0.23, 0.10), (0.20, 0.10)], METRO_GREY, (0, 0, 0), (pi / 2 - tilt, 0, 0), segs=12, angle=50)
        turn([(0.20, 0.07), (0, 0.09)], "MAT_LampWarm", (0, 0, 0), (pi / 2 - tilt, 0, 0), segs=12)
    d = Vector((sin(yaw), -cos(yaw), 0))
    anchor("light", (x + d.x * 0.35, y + d.y * 0.35, z + 0.85))


@asset("BCN_XamfraVagons", "Xamfrà tapiat amb porta de vagons", "modul", "barcelona", budget=15000)
def xamfra_vagons():
    """Triangle de catets de 8 m, com `BCN_XamfraModernista`; els vagons volen 2,5 m cap al carrer. Pas de 3,2 × 3,5 m fins al vèrtex interior."""
    h2 = CH / 2
    # Restes de l'antiga façana
    # Coronament trencat a graons, més alt a les mitgeres
    lo = lambda u: 0.62 * int(6.2 * (abs(u) / h2) ** 1.5 + (0.6 if u > 0 else 0.1))
    fn, marks = jag(6, -0.30, 0.55, -h2, h2, 0.36)
    holes = [(0, 1.9, 3.3, 3.8)] + [(u, 6.12, 1.2, 2.55) for u in (-3.9, 0.0, 3.9)] + [(u, 9.2, 1.2, 2.2) for u in (-3.9, 3.9)]
    w = wall("s", -h2, h2, 0, 8.6, -0.80, -0.35, SGR, holes[:4], lambda u: lo(u) + fn(u), 0.0, list(marks) + [-h2, h2])
    bpy.context.view_layer.update()
    # Per dins i als trencalls es veu el totxo
    w.data.materials.append(L.mat(BRICK))
    for p in w.data.polygons:
        p.material_index = int(p.normal.y > -0.6)
    for v in w.data.vertices:
        lim = h2 - v.co.y - 0.01
        v.co.x = max(-lim, min(lim, v.co.x))
    add(w)
    for s in (-1, 1):
        # Tapiat de sota: pedra de Montjuïc i totxo fins a la mitgera
        add(prism_xy([(s * 4.36, 0.02), (s * (h2 - 0.04), 0.02), (s * (h2 - 0.36), 0.36), (s * 4.36, 0.36)][::s], 0, 4.8, MONT, 0.0))
        rows = [(s * 5.0, 0.03 + 0.02 * (k % 2), 0.3 + 0.62 * k, 1.05 - 0.12 * (k % 2), 0.10, 0.56) for k in range(8)]
        boxes("s", rows, MONT)
        patch("s", s * 4.65, -0.35, 9.3, 1.2, 1.8, 3 + s)
        patch("s", s * 1.9, -0.35, 7.7, 1.3, 0.9, 6 + s)
        boxes("s", [(s * 3.9 + q * 0.70, -0.33, 6.12, 0.18, 0.10, 2.7) for q in (-1, 1)] + [(s * 3.9, -0.32, 7.52, 1.7, 0.14, 0.20), (s * 3.9, -0.10, 4.80, 1.9, 0.6, 0.14)], MONT)
        solid((1.2, 0.7, 9.0), (s * 4.95, 0.45, 4.5))
        # Vagons drets de punta al carrer: els brancals de la porta
        with group((s * 3.02, -0.62, 0), (0, 0, -pi / 2)):
            vago(3.3, 0.0, (False, True), (0.0,), "tot", 4 + s, "%d" % (214 + s * 3))
        solid((2.56, 3.5, 3.5), (s * 3.02, -0.62, 1.75))
        sacks((s * 1.85, -2.72), (s * 4.3, -2.72), 3, 0.0, 6 + s, 0.05)
        solid((2.7, 0.4, 0.75), (s * 3.05, -2.72, 0.37))
        # Muntants de la porta i fulles de xapa obertes cap endins
        for y in (-2.15, 0.62):
            f("s", s * 1.70, -y, 1.82, 0.20, 0.24, 3.64, TIMBER, 0.0)
        f("s", s * 1.70, -2.05, 1.75, 0.07, 2.5, 3.2, SHEET, 0.0)
        bars([[(s * 1.655, 0.85, z0_), (s * 1.655, 3.25, z1_)] for z0_, z1_ in ((0.3, 0.3), (3.1, 3.1), (0.3, 3.1))], 0.09, STEEL)
        solid((0.14, 2.6, 3.3), (s * 1.72, 2.05, 1.65))
        f("s", s * 1.95, -3.05, 2.35, 0.36, 0.36, 4.7, BRICK, 0.0)
        solid((0.36, 0.36, 4.7), (s * 1.95, 3.05, 2.35))
    f("s", 0, -0.33, 4.72, 2 * h2 - 1.4, 0.10, 0.18, MONT, 0.0)
    solid((3.3, 0.45, 4.2), (0, 0.58, 5.9))
    # Carrils que carreguen el vagó de guàrdia
    for y in (-2.05, 0.02):
        bars([[(-4.5, y, 3.60), (4.5, y, 3.60)]], 0.16, RUST, 0.16)
    with group((0, -1.12, 0)):
        vago(10.4, 3.66, (True, True), (), "tot", 9, "ILLA")
    zr = 3.66 + 2.62
    solid((10.5, 2.56, 2.65), (0, -1.12, zr - 1.30))
    f("s", 0, 2.44, 3.60, 5.0, 0.10, 0.44, PLANK, 0.0)
    text("ILLA DEL FORN", place("s", 0, 2.50, 3.50), 0.24, "MAT_KcMetalBlack", 0.03, res=1)
    anchor("sign", (0, -2.55, 3.6))
    # Pas de guàrdia al sostre del vagó
    boxes("s", [(-4.9 + 0.7 * i, 1.12, zr + 0.02, 0.66, 1.9, 0.06) for i in range(15)], PLANK)
    solid((10.4, 2.0, 0.10), (0, -1.12, zr + 0.03))
    sacks((-5.0, -1.98), (-1.5, -1.98), 3, zr + 0.05, 3, 0.05)
    sacks((1.5, -1.98), (5.0, -1.98), 3, zr + 0.05, 4, 0.05)
    bars([[(x, -0.24, zr - 0.05), (x, -0.22, zr + 1.1)] for x in (-5.0, -2.5, 2.5, 5.0)] + [[(a, -0.22, zr + q), (b, -0.22, zr + q)] for a, b in ((-5.0, -2.5), (2.5, 5.0)) for q in (0.6, 1.08)], 0.05, STEEL)
    for s in (-1, 1):
        solid((3.6, 0.4, 0.5), (s * 3.25, -1.98, zr + 0.28))
        anchor("npc", (s * 3.0, -1.2, zr + 0.08))
    spot(-1.0, -2.0, zr + 0.06, -0.4)
    spot(1.0, -2.0, zr + 0.06, 0.5)
    # Replà interior sobre el pas, amb escala de mà
    add(prism_xy([(-4.7, 0.80), (4.7, 0.80), (1.2, 4.30), (-1.2, 4.30)], 4.62, 4.80, PLANKG, 0.0))
    bars([[(x, 0.8, 4.52), (x, min(4.2, h2 - abs(x) - 0.2), 4.52)] for x in (-3.4, -1.95, 0.0, 1.95, 3.4)], 0.16, TIMBER, 0.2)
    solid((6.0, 1.9, 0.18), (0, 1.75, 4.71))
    solid((2.6, 1.6, 0.18), (0, 3.5, 4.71))
    ladder("n", -1.45, 4.22, 0.0, 5.7, 0.45, STEEL)
    anchor("climb", (1.45, 4.55, 0))
    ladder("n", 0.0, -0.06, 4.8, zr + 0.2, 0.45, STEEL)
    # Estendard i bandera de l'illa
    island_flag("s", 0.0, 2.36, zr + 0.02, 2.1, 2.2, "forn", 2)
    island_pole(4.6, 0.62, 9.0, 5.6, "forn", 2.3, 1.45, 0.2, 5)
    for s in (-1, 1):
        # Bidons de foc als costats del pas
        turn([(0, 0), (0.28, 0), (0.29, 0.3), (0.28, 0.6), (0.28, 0.86), (0.25, 0.86), (0.25, 0.7), (0, 0.7)], RUST, (s * 2.15, -3.45, 0), segs=10)
        flames(s * 2.15, -3.45, 0.68, 0.18, 0.5, 5, s, light=True)
        solid((0.56, 0.56, 0.86), (s * 2.15, -3.45, 0.43))
    anchor("light", (0, 1.6, 4.2))
    anchor("door", (0, -2.6, 0), 0, 3.2, 3.4)


@asset("BCN_MurCarrer", "Mur de carrer entre façanes", "modul", "barcelona", budget=9000)
def mur_carrer():
    """8 m d'ample × 2,4 de fons × 5 d'alt; es repeteix pels costats per tancar un carrer. Pas de ronda a 2,7 m pel costat de dins (+Y)."""
    rng = Random(11)
    # Base de llambordes i carreus d'enderroc
    z = 0.0
    for k in range(4):
        h, u = (0.42, 0.36, 0.34, 0.30)[k], -4.0
        rows = {MONT: [], "MAT_KcCobble": [], PALE: []}
        while u < 3.99:
            w = min(rng.uniform(0.45, 1.15), 4.0 - u)
            if 4.0 - u - w < 0.3:
                w = 4.0 - u
            m = rng.choice((MONT, MONT, "MAT_KcCobble", PALE))
            rows[m].append((u + w / 2, 0.02 + rng.uniform(-0.05, 0.05), z + h / 2, w - 0.02, 0.62, h - 0.015))
            u += w
        for m, r in rows.items():
            if r:
                boxes("s", r, m)
        z += h
    solid((8, 0.75, 1.45), (0, 0, 0.72))
    # Muntants de carril i pell de portes, xapes i persianes
    for i in range(5):
        x = -3.88 + 1.94 * i
        bars([[(x, 0.10, 1.0), (x, 0.10, 4.45)]], 0.13, RUST, 0.15)
        bars([[(x, 0.10, 4.35), (x, -0.02, 4.86)]], 0.05, RUST)
    x, i = -4.0, 0
    skins = ((SHEET, 1.15), (JOINERY, 0.92), ("MAT_KcMetalBlue", 1.0), ("MAT_KcCorrugatedZinc", 1.3), ("MAT_ShutterWood", 0.95), (SHEET, 1.0), ("MAT_KcMetalRed", 0.86), ("MAT_KcCorrugatedZinc", 0.95))
    while x < 3.95:
        mat, w = skins[i % len(skins)]
        w = min(w, 4.0 - x)
        top = rng.uniform(3.75, 4.25)
        tilt = rng.uniform(-0.02, 0.02)
        o = 0.10 + 0.035 * (i % 2)
        if "Corrugated" in mat:
            corrugated(w + 0.06, top - 1.35, (x + w / 2, -o, (top + 1.35) / 2), mat, (0, tilt, 0), 0.15, 0.022, 2, 0.02, seed=i)
        else:
            f("s", x + w / 2, o, (top + 1.35) / 2, w - 0.02, 0.05, top - 1.35, mat, 0.0)
            if mat == JOINERY:
                boxes("s", [(x + w / 2, o + 0.035, q, w - 0.24, 0.03, 0.8) for q in (1.95, 3.0)], mat)
            elif mat == "MAT_ShutterWood":
                boxes("s", [(x + w / 2, o + 0.035, 1.55 + 0.17 * q, w - 0.16, 0.03, 0.12) for q in range(14)], mat)
        x += w
        i += 1
    for q in (1.62, 3.45):
        bars([[(-4.0, -0.20, q), (4.0, -0.20, q + 0.02)]], 0.09, STEEL, 0.05)
    # Plaques de carrer reaprofitades com a pedaços
    for u, zz, w, h, mat, a in ((-1.9, 2.75, 1.25, 0.34, "MAT_KcSignBlue", 0.12), (2.6, 2.15, 1.1, 0.45, "MAT_KcSignGreen", -0.09)):
        with group((u, -0.185 if u < 0 else -0.155, zz), (0, a, 0)):
            box((w, 0.03, h), (0, 0, 0), mat, 0.0)
            text("SORTIDA" if u < 0 else "HOSPITAL", (0, -0.025, -0.07), 0.15, "MAT_KcSignWhite", 0.02, res=1)
    # Espitlleres
    for u in (-3.0, 0.35, 3.3):
        f("s", u, 0.15, 3.72, 0.62, 0.12, 0.24, "MAT_KcMetalBlack", 0.0)
        bars([[place("s", u + a * 0.34, 0.20, 3.72 + b * 0.17) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]], 0.06, STEEL)
    solid((8, 0.4, 2.9), (0, 0.0, 2.9))
    # Pas de ronda
    boxes("n", [(3.78 - 0.445 * k, 1.05, 2.68, 0.42, 1.25, 0.05) for k in range(18)], PLANK)
    for x in (-3.9, -1.3, 1.3, 3.9):
        bars([[(x, 1.55, 0), (x, 1.55, 3.7)], [(x, 0.15, 2.58), (x, 1.62, 2.58)], [(x, 1.55, 1.5), (x, 0.35, 2.5)]], 0.10, TIMBER)
    bars([[(-4.0, 1.55, q), (4.0, 1.55, q)] for q in (3.2, 3.68)], 0.07, TIMBER)
    solid((8, 1.3, 0.12), (0, 1.03, 2.65))
    solid((8, 0.08, 1.0), (0, 1.55, 3.2))
    ladder("n", -2.6, 1.62, 0.0, 3.6, 0.45, TIMBER)
    anchor("climb", (2.6, 2.05, 0))
    # Filferro i sacs a dalt
    pts = [(-4.0 + 8.0 * k / 126, -0.02 + 0.27 * cos(tau * k / 9), 4.55 + 0.27 * sin(tau * k / 9)) for k in range(127)]
    bars([pts, [(-4.0, -0.02, 4.72), (4.0, -0.02, 4.72)]], 0.020, STEEL, sides=3)
    sacks((-3.9, 0.62), (-1.0, 0.62), 3, 2.71, 2, 0.1)
    sacks((1.4, 0.62), (3.9, 0.62), 3, 2.71, 5, 0.1)
    island_flag("s", 0.4, 0.26, 3.45, 1.5, 1.9, "lila", 5)
    # Eriçons de carril al davant
    for x in (-2.6, 2.4):
        bars([[(x - 0.6, -1.5, 0.03), (x + 0.5, -1.0, 1.05)], [(x + 0.6, -1.55, 0.03), (x - 0.5, -0.95, 1.05)], [(x, -0.75, 0.03), (x + 0.05, -1.75, 1.05)]], 0.11, RUST, caps=True)
        solid((1.2, 1.0, 0.9), (x, -1.25, 0.45))
    anchor("npc", (0.4, 1.0, 2.72))
    anchor("light", (0.4, 0.9, 4.2))
    bars([[(0.4, 1.55, 3.65), (0.4, 1.55, 4.6), (0.4, 0.95, 4.6)]], 0.05, STEEL)
    turn([(0.05, 0.20), (0.20, 0.0), (0.18, 0.0), (0, 0.10)], METRO_GREY, (0.4, 0.98, 4.38), segs=10)
    ball(0.07, (0.4, 0.98, 4.40), "MAT_LampWarm", segs=8)


@asset("BCN_PontIlles", "Pont penjat entre dues illes", "infra", "barcelona", budget=14000)
def pont():
    """20 m de llum (un carrer) amb el tauler a 8 m, la cota del segon pis de les façanes. S'hi arriba pels balcons o per l'escala d'una torre."""
    zd = 8.0
    dip = lambda x: zd + 0.02 - 0.42 * (1 - (x / 8.3) ** 2) if abs(x) < 8.3 else zd + 0.02
    # Torres de bastida
    for s in (-1, 1):
        x = s * 9.2
        posts = [(x + a, b) for a in (-0.75, 0.75) for b in (-1.0, 1.0)]
        bars([[(px, py, 0.0), (px, py, zd + 3.4)] for px, py in posts], 0.14, RUST)
        br = []
        for k in range(4):
            za, zb = 2.0 * k, 2.0 * (k + 1)
            for b in (-1.0, 1.0):
                br += [[(x - 0.75, b, zb), (x + 0.75, b, zb)], [(x - 0.75 * (-1) ** k, b, za), (x + 0.75 * (-1) ** k, b, zb)]]
            for a in (-0.75, 0.75):
                br += [[(x + a, -1.0, zb), (x + a, 1.0, zb)], [(x + a, -(-1.0) ** k, za), (x + a, (-1.0) ** k, zb)]]
        bars(br, 0.07, RUST)
        for px, py in posts:
            f("s", px, -py, 0.09, 0.42, 0.42, 0.18, "MAT_KcConcreteStained", 0.0)
        # Pòrtic de dalt que tiba els cables, fet de carril
        bars([[(x, -1.35, zd + 3.4), (x, 1.35, zd + 3.4)]], 0.20, STEEL, 0.24, caps=True)
        bars([[(x + a, b, zd + 2.6), (x + a, b * 0.35, zd + 3.35)] for a in (-0.75, 0.75) for b in (-1, 1)], 0.08, RUST)
        bars([[(x + 0.75, b, zd + 3.38), (x - 0.75, b, zd + 3.38)] for b in (-1, 1)], 0.12, RUST)
        solid((1.7, 0.2, 3.4), (x, -1.0, zd + 1.7))
        solid((1.7, 0.2, 3.4), (x, 1.0, zd + 1.7))
        for px, py in posts:
            solid((0.3, 0.3, zd), (px, py, zd / 2))
        # Passera cap al balcó de la casa
        f("s", s * 9.75, 0, zd + 0.03, 1.4, 1.7, 0.06, PLANK, 0.0)
    ladder("w", 0.0, 8.29, 0.0, zd + 1.0, 0.5, STEEL, True)
    anchor("climb", (-7.9, 0, 0))
    # Tauler: taulons, portes i trossos d'andana
    rng, rows = Random(4), {PLANK: [], PLANKG: [], JOINERY: [], SHEET: []}
    x = -8.45
    while x < 8.4:
        w = rng.uniform(0.24, 0.42)
        m = rng.choice((PLANK, PLANK, PLANKG, PLANKG, JOINERY if rng.random() < 0.5 else PLANK, SHEET if rng.random() < 0.4 else PLANKG))
        rows[m].append((x + w / 2, rng.uniform(-0.05, 0.05), dip(x + w / 2) - 0.03, w - 0.03, 1.55 + rng.uniform(-0.08, 0.14), 0.05))
        x += w
    for m, r in rows.items():
        if r:
            boxes("s", r, m)
    xs = [-8.45 + 16.9 * k / 14 for k in range(15)]
    for b in (-0.72, 0.72):
        bars([[(q, b, dip(q) - 0.13) for q in xs]], 0.12, RUST, 0.16)
        solid((16.9, 0.10, 1.5), (0, b * 1.12, zd + 0.40))
    for q0, q1 in zip((-8.45, -5.2, -1.8, 1.8, 5.2), (-5.2, -1.8, 1.8, 5.2, 8.45)):
        solid((q1 - q0, 1.6, 0.12), ((q0 + q1) / 2, 0, (dip(q0) + dip(q1)) / 2 - 0.07))
    # Cables portants i pèndols
    cat = lambda q: zd + 1.22 + 2.15 * (q / 9.2) ** 2 - 0.30
    hang = []
    for b in (-0.98, 0.98):
        pipe([(q, b, cat(q)) for q in [-9.2 + 18.4 * k / 12 for k in range(13)]], 0.035, DARK, 0, 6, 1)
        pipe([(9.2, b, zd + 3.42), (9.95, b, zd + 3.0)], 0.03, DARK, 0, 5, 1)
        pipe([(-9.2, b, zd + 3.42), (-9.95, b, zd + 3.0)], 0.03, DARK, 0, 5, 1)
        hang += [[(q, b, cat(q)), (q, b * 0.76, dip(q) - 0.08)] for q in xs[1:-1]]
    bars(hang, 0.035, STEEL)
    for b in (-0.86, 0.86):
        for q in (0.5, 0.98):
            pipe([(x_, b, dip(x_) + q) for x_ in xs[::2]], 0.022, ROPE, 0, 5, 1)
    # Xapes i lones que tapen la vista des del carrer
    for c, w, m in ((-6.2, 1.7, SHEET), (-2.1, 1.5, "MAT_KcMetalBlue"), (3.2, 1.8, "MAT_KcCorrugatedZinc"), (6.6, 1.3, "MAT_KcMetalRed")):
        for b in (-0.89, 0.89):
            if m in (SHEET, "MAT_KcCorrugatedZinc"):
                corrugated(w, 0.95, (c, b, dip(c) + 0.42), m, (0, 0.03 * b, 0), 0.15, 0.02, 1, 0.02, seed=int(c))
            elif b < 0:
                f("s", c, -b, dip(c) + 0.42, w, 0.04, 0.9, m, 0.0)
    # Coberta de tela a mig pont, bombetes i les dues banderes
    for q in (-1.9, 1.9):
        bars([[(q, -0.95, dip(q)), (q, -0.95, dip(q) + 2.35), (q, 0.95, dip(q) + 2.35), (q, 0.95, dip(q))]], 0.07, TIMBER)
    sheet(lambda a, b: Vector((-2.1 + 4.2 * a, -1.1 + 2.2 * b, dip(0) + 2.42 - 0.16 * sin(pi * a) + 0.05 * sin(b * 7))), 8, 5, 0.012, "MAT_KcTarpOrange")
    island_flag("s", -9.2, 1.08, zd + 3.3, 1.3, 3.0, "aigua", 2)
    island_flag("s", 9.2, 1.08, zd + 3.3, 1.3, 3.0, "hort", 6)
    island_flag("n", 9.2, 1.08, zd + 3.3, 1.3, 3.0, "aigua", 3)
    island_flag("n", -9.2, 1.08, zd + 3.3, 1.3, 3.0, "hort", 7)
    for q in (-5.4, 0.0, 5.4):
        pipe([(q, -0.98, cat(q)), (q, -0.98, cat(q) - 0.0), (q, -1.05, cat(q) - 0.18)], 0.01, DARK, 0, 4)
        ball(0.065, (q, -1.05, cat(q) - 0.22), "MAT_LampWarm", segs=8)
        anchor("light", (q, -1.05, cat(q) - 0.3))
    # Politja de cistelles, perquè les dues illes canviïn gènere sense pujar
    bars([[(-7.4, -0.8, dip(-7.4) + 0.9), (-7.4, -1.7, dip(-7.4) + 1.35)]], 0.10, TIMBER, caps=True)
    pipe([(-7.4, -1.62, dip(-7.4) + 1.25), (-7.4, -1.62, 3.4)], 0.012, ROPE, 0, 5, 1)
    turn([(0, 0), (0.26, 0), (0.33, 0.34), (0.30, 0.34), (0.24, 0.05), (0, 0.05)], PLANK, (-7.4, -1.62, 2.75), segs=10)
    bars([[(-7.4 + a, -1.62, 3.08), (-7.4, -1.62, 3.45)] for a in (-0.30, 0.30)], 0.02, ROPE)
    anchor("npc", (0, 0, dip(0) + 0.02))
    anchor("door", (-10.4, 0, zd + 0.06), -90, 1.4, 2.2)
    anchor("door", (10.4, 0, zd + 0.06), 90, 1.4, 2.2)


@asset("BCN_TorreAiguaIlla", "Torre d'aigües del pati", "infra", "barcelona", budget=12000)
def torre_aigua():
    """6,5 × 6,5 m de base i 19 m d'alt: la vella torre de maó del pati d'illa, que ara reparteix aigua per canonades als pisos."""
    oct_ = lambda q, off=0.0: [(q / cos(pi / 8) * cos(pi / 8 + tau * i / 8), q / cos(pi / 8) * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    add(prism_xy(oct_(2.55), 0, 0.7, MONT, 0.03))
    add(prism_xy(oct_(2.25), 0.68, 13.34, BRICK, 0.0))
    sweep(oct_(2.25), 0.70, closed_profile(((0.12, 0.0), (0.16, 0.08), (0.02, 0.22))), PALE)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            # Pilastres a les arestes, arcs cecs i espitlleres
            with group((0, 0, 0), (0, 0, pi / 8)):
                f("s", 0, 2.40, 6.9, 0.44, 0.24, 12.4, "MAT_KcBrickAragon", 0.0)
            for z, h in ((1.4, 3.4), (5.6, 2.9), (9.4, 2.9)):
                if i == 0 and z < 2:
                    continue
                c = [(a, z + h - 0.55 + b) for a, b in arc_curve("mig", 1.05, 8)]
                add(flat("s", [(0.525, z), *c, (-0.525, z)] if c[0][0] > 0 else [(-0.525, z), *c, (0.525, z)], 2.20, 2.262, "MAT_KcBrickSooty", "Arc"))
                archivolt("s", 0, z + h - 0.55, 1.05, 2.25, 0.18, 0.09, "MAT_KcBrickAragon", n=7, key=False, imposts=False)
                if i % 2 == 0 and z > 5:
                    f("s", 0, 2.27, z + 1.3, 0.34, 0.05, 1.3, DARKG, 0.0)
                    f("s", 0, 2.30, z + 0.6, 0.6, 0.16, 0.10, PALE, 0.0)
            boxes("s", [(-0.66 + 0.33 * j, 2.36, 12.75, 0.17, 0.24, 0.5) for j in range(5)], BRICK)
    sweep(oct_(2.25), 12.95, closed_profile(((0.02, 0.0), (0.22, 0.10), (0.34, 0.20), (0.34, 0.36), (0.0, 0.42))), PALE)
    sweep(oct_(2.25), 5.05, closed_profile(((0.02, 0.0), (0.19, 0.05), (0.19, 0.17), (0.0, 0.22))), PALE)
    sweep(oct_(2.25), 8.80, closed_profile(((0.02, 0.0), (0.19, 0.05), (0.19, 0.17), (0.0, 0.22))), PALE)
    solid((5.1, 5.1, 13.3), (0, 0, 6.65))
    # Balcó de forja i dipòsit de planxa reblonada amb barret de zinc
    ring_ = [(2.52 * cos(tau * i / 16 + pi / 8), 2.52 * sin(tau * i / 16 + pi / 8)) for i in range(17)]
    forja(ring_, 13.36, 1.0, 0.26, FERRO, 0.0, None, posts=False)
    turn([(0, 0), (1.95, 0), (1.95, 3.2), (0, 3.2)], "MAT_KcMetalBlue", (0, 0, 13.3), segs=20, angle=30)
    for z in (13.45, 14.5, 15.55, 16.42):
        turn([(1.94, 0), (2.02, 0), (2.02, 0.10), (1.94, 0.10)], RUST, (0, 0, z), segs=20, angle=30)
    bars([([(1.97 * cos(a), 1.97 * sin(a), 13.4), (1.97 * cos(a), 1.97 * sin(a), 16.5)], (cos(a), sin(a), 0)) for a in (tau * j / 10 for j in range(10))], 0.10, RUST, 0.06)
    turn([(2.35, 0), (2.35, 0.06), (1.2, 0.95), (0.40, 1.35), (0.30, 1.7), (0.42, 1.75), (0, 2.25)], ZINC, (0, 0, 16.45), segs=16, angle=30)
    solid((4.0, 4.0, 4.2), (0, 0, 15.4))
    add(L.cylinder(0.03, 1.3, (0, 0, 19.1), mat_name=STEEL, segments=6))
    # Embuts de lona que recullen la pluja
    for i in range(4):
        a = tau * i / 4 + pi / 4
        d, e = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        bars([[d * 2.3 + Vector((0, 0, 14.2)), d * 3.7 + e * s_ * 1.25 + Vector((0, 0, 15.2))] for s_ in (-1, 1)] + [[d * 3.7 + e * s_ * 1.25 + Vector((0, 0, 15.2)), d * 2.45 + e * s_ * 0.2 + Vector((0, 0, 13.4))] for s_ in (-1, 1)], 0.07, TIMBER)
        sheet(lambda u, v, d=d, e=e: d * (2.0 + 1.75 * v) + e * ((u - 0.5) * (0.4 + 2.15 * v)) + Vector((0, 0, 14.25 + 0.98 * v - 0.42 * sin(pi * u) * v)), 6, 4, 0.012, "MAT_KcTarpBlue" if i % 2 else "MAT_KcTarpOrange")
    # Porta, canonades de repartiment i escala

    leaf("s", 0, 2.24, 0.70, 1.0, 2.1, JOINERY)
    archivolt("s", 0, 2.80, 1.05, 2.25, 0.22, 0.10, PALE, n=9, key=False)
    f("s", 0, 2.23, 3.05, 1.0, 0.03, 0.5, DARKG, 0.0)
    f("s", 0, 2.75, 0.35, 1.5, 0.5, 0.34, MONT, 0.0)
    f("s", 0, 3.02, 0.16, 1.5, 0.5, 0.33, MONT, 0.0)
    solid((1.5, 0.6, 0.34), (0, -2.95, 0.17))
    solid((1.5, 0.3, 0.52), (0, -2.65, 0.26))
    anchor("door", (0, -2.3, 0.68), 0, 1.0, 2.1)
    ladder("w", 0, 2.42, 0.7, 14.0, 0.45, RUST)
    anchor("climb", (-3.0, 0, 0))
    for s, face in ((1, "e"), (-1, "n")):
        for k, (u, zt) in enumerate(((-0.35, 9.6), (0.0, 7.0), (0.35, 5.6))):
            p = [place(face, u, 2.1, 13.9), place(face, u, 2.78, 13.75), place(face, u, 2.78, zt + 0.5), place(face, u * 1.6, 3.25, zt)]
            pipe(p, 0.045, (ZINC, RUST, ZINC)[k], 0.12, 7)
        boxes(face, [(0, 2.50, z, 0.95, 0.60, 0.06) for z in (6.2, 9.9, 12.3)], RUST)
    # Aiguamans del pati: pica de rajola i tres aixetes
    for face in "e":
        f(face, 0, 3.05, 0.38, 2.5, 0.72, 0.76, "MAT_KcTileBlue", 0.0)
        f(face, 0, 3.05, 0.78, 2.6, 0.82, 0.07, PALE, 0.0)
        f(face, 0, 3.05, 0.825, 2.3, 0.54, 0.02, "MAT_StainedBlue", 0.0)
        f(face, 0, 2.55, 1.0, 2.5, 0.3, 0.9, BRICK, 0.0)
        for u in (-0.8, 0.0, 0.8):
            pipe([place(face, u, 2.65, 1.25), place(face, u, 2.95, 1.25), place(face, u, 2.95, 1.10)], 0.025, BRASS, 0.04, 6)
            f(face, u, 2.86, 1.285, 0.14, 0.03, 0.05, BRASS, 0.0)
        solid((0.8, 2.6, 0.9), place(face, 0, 3.05, 0.45))
    for x, y, m in ((3.0, -1.9, ZINC), (3.45, -2.1, "MAT_KcMetalBlue"), (3.2, 1.9, ZINC)):
        turn([(0, 0), (0.12, 0), (0.17, 0.28), (0.155, 0.28), (0.11, 0.03), (0, 0.03)], m, (x, y, 0), segs=10)
        bars([[(x + 0.16 * cos(t), y, 0.27 + 0.16 * sin(t)) for t in (pi * j / 6 for j in range(7))]], 0.012, STEEL)
    island_flag("s", 0, 2.41, 12.6, 1.35, 5.2, "aigua", 8)
    anchor("npc", (4.3, 0, 0))
    anchor("light", (0, -2.7, 3.6))
    creeper("n", 1.3, 2.45, 0.1, 6.0, 1.4, 150, 3)
