"""Tecnat d'Al-Andalus, barri dels humans: cases, serveis i un banc.

Calç, fusta clara i rajola llisa amb una filada blava, sempre la mateixa. Còmode i net,
sense cap màquina a la vista ni cap xemeneia: el menjar, l'aigua i la llum els posa el
Tecnat. Les finestres no tenen porticons ni cortines, i totes les portes porten número.
"""
from tec_parts import *  # noqa: F401,F403
from math import atan2


@asset("TEC_CasaDosPlantes", "Casa de calç de dues plantes", "edifici", "tecnat", budget=15000)
def casa_dos_plantes():
    """7 × 6 m i 8 m amb la teulada; les cases es posen de costat amb el carener seguit."""
    x, y, h = 3.5, 3.0, 6.3
    low = [(0.35, 1.72, 1.0, 1.35), (2.25, 1.72, 1.0, 1.35)]
    high = [(u, 4.72, 1.0, 1.35) for u in (-2.0, 0.35, 2.25)]
    door = (-2.0, 1.08, 1.05, 2.15)
    back = [(-2.1, 1.72, 1.0, 1.35), (2.1, 1.72, 1.0, 1.35)] + [(u, 4.72, 1.0, 1.35) for u in (-2.1, 0, 2.1)]
    side = [(u, 4.72, 1.0, 1.35) for u in (-1.2, 1.2)] + [(1.2, 1.72, 1.0, 1.35)]
    gate = (0.0, 1.08, 1.05, 2.15)
    body(-x, x, -y, y, h, {"s": low + high + [door], "n": back + [gate], "e": side, "w": side}, t=0.36, mat=LIME, bevel=0.0)
    for face, holes, o in (("s", low + high, y), ("n", back, y), ("e", side, x), ("w", side, x)):
        for hole in holes:
            lime_window(face, hole, o)
    lime_door("s", -2.0, y)
    lime_door("n", 0.0, y)
    for face, o, spans in (("s", y, ((-x, -2.64), (-1.36, x))), ("n", y, ((-x, -0.64), (0.64, x))), ("e", x, ((-y, y),)), ("w", x, ((-y, y),))):
        for a, b in spans:
            tile_band(face, a, b, o, 0.72)
    # Imposta de planta i ràfec de maó emblanquinat
    cornice(-x, x, -y, y, 3.22, profile=((0.03, 0.0), (0.05, 0.03), (0.05, 0.12), (0.0, 0.14)), mat=PLAIN)
    cornice(-x, x, -y, y, h - 0.47, profile=((0.05, 0.0), (0.05, 0.09), (0.14, 0.09), (0.14, 0.19), (0.24, 0.19), (0.24, 0.31)), mat=LIME)
    gable_x(P, -x, x, -y, y, h, 1.45, LIME, 0.42, courses=5, soffit=True, rafters=False)
    for face, o in (("e", x), ("w", x)):
        add(flat(face, [(-y, h - 0.02), (y, h - 0.02), (0, h + 1.36)], o - 0.36, o, LIME, "Tester"))
        star_ring(face, 0, o, h + 0.45, 0.24, 0.05, 0.03, PALE)
        star_plate(face, 0, o - 0.006, h + 0.45, 0.20, 0.012, "MAT_Charcoal")
        for s in (-1, 1):
            # Sotarràfec clar del voladís
            k = 1.45 / y
            add(flat(face, [(s * (y + 0.36), h - 0.36 * k - 0.075), (0, h + 1.45 - 0.075), (0, h + 1.45 - 0.115), (s * (y + 0.36), h - 0.36 * k - 0.115)], o - 0.02, o + 0.15, PALE, "Rafec"))
    # Balconet de fusta al mig de dalt
    f("s", 0.35, y + 0.36, 3.86, 1.90, 0.78, 0.09, PALE, 0.008)
    for s in (-1, 1):
        add(bar3((0.35 + s * 0.78, -y + 0.02, 3.40), (0.35 + s * 0.78, -y - 0.62, 3.82), 0.09, 0.09, PALE, 0.0))
        f("s", 0.35 + s * 0.91, y + 0.71, 4.38, 0.07, 0.07, 1.0, PALE, 0.0)
        f("s", 0.35 + s * 0.91, y + 0.36, 4.86, 0.06, 0.70, 0.06, PALE, 0.0)
        for k in range(4):
            f("s", 0.35 + s * 0.91, y + 0.12 + 0.15 * k, 4.38, 0.03, 0.03, 0.94, PALE, 0.0)
    f("s", 0.35, y + 0.71, 4.88, 1.92, 0.09, 0.06, PALE, 0.0)
    for k in range(12):
        f("s", 0.35 - 0.77 + 0.14 * k, y + 0.71, 4.38, 0.03, 0.03, 0.94, PALE, 0.0)
    solid((1.9, 0.75, 1.1), (0.35, -y - 0.36, 4.35))
    # Tendal de lli de la porta, número i propietat
    awning("s", -2.0, y, 2.92, 1.7, 0.85, 0.28, LINEN, PALE, 0.12)
    number_tile("s", -1.02, y, 1.62, "114")
    emblem_tec("s", -2.0, y, 3.02 + 0.62, 0.20, PALE, LINE, 0.03)
    number_tile("n", 1.0, y, 1.62, "114", 0.10)
    lamp_box("s", -2.92, y, 2.0)
    for i, u in enumerate((-0.62, 1.30, 3.12)):
        plant_pot(u, -y - 0.30, 0, 0.17, i)
    for u in (-0.05, 0.75):
        plant_pot(u, -y - 0.42, 3.91, 0.10, 9, 0.26)
    drain("s", 3.36, y, h - 0.35)
    drain("n", 3.36, y, h - 0.35)


@asset("TEC_CasaPati", "Casa amb pati", "edifici", "tecnat", budget=20000)
def casa_pati():
    """10 × 10 m, una planta, teulades cap a dins. S'hi entra pel pas del davant (1,5 × 2,4 m) i el pati és obert."""
    a, b, c, h = 5.0, 2.70, 1.95, 3.75
    wins = {"s": [(-3.0, 1.72, 1.0, 1.35), (3.0, 1.72, 1.0, 1.35)], "e": [(-2.6, 1.72, 1.0, 1.35), (0, 1.72, 1.0, 1.35), (2.6, 1.72, 1.0, 1.35)]}
    wins["n"], wins["w"] = [(-2.6, 1.72, 1.0, 1.35), (2.6, 1.72, 1.0, 1.35)], wins["e"]
    gate = (0, 1.20, 1.50, 2.40)
    body(-a, a, -a, a, h, dict(wins, s=wins["s"] + [gate]), t=0.34, mat=LIME, bevel=0.0, collide=False)
    for face in "snew":
        for hole in wins[face]:
            lime_window(face, hole, a)
        for u0, u1 in (((-a, -0.92), (0.92, a)) if face == "s" else ((-a, a),)):
            tile_band(face, u0, u1, a, 0.72)
        f(face, 0, a - 0.17, h + 0.04, 2 * a + (0.12 if face in "sn" else -0.58), 0.46, 0.09, PLAIN, 0.01)
    # Portal
    for s in (-1, 1):
        f("s", s * 0.84, a + 0.02, 1.25, 0.18, 0.12, 2.50, PALE, 0.01)
    f("s", 0, a + 0.02, 2.52, 2.05, 0.14, 0.22, PALE, 0.01)
    number_tile("s", 1.28, a, 1.65, "206")
    emblem_tec("s", 0, a, 3.22, 0.20, PALE, LINE, 0.03)
    lamp_box("s", -1.35, a, 2.0)
    awning("s", 0, a, 2.95, 2.3, 0.95, 0.28, LINEN, PALE, 0.12)
    for s in (-1, 1):
        f("s", s * 3.0, a + 0.22, 0.40, 1.9, 0.44, 0.09, PLAIN, 0.012)
        f("s", s * 3.0, a + 0.20, 0.18, 1.7, 0.34, 0.36, LIME, 0.0)
        f("s", s * 3.0, a + 0.376, 0.18, 1.6, 0.014, 0.20, GLAZED, 0.0)
        solid((1.9, 0.44, 0.45), (s * 3.0, -a - 0.22, 0.225))
        plant_pot(s * 4.35, -a - 0.28, 0, 0.18, 3)
        plant_pot(s * 1.70, -a - 0.28, 0, 0.18, 4)
    for face in "ewn":
        for u in (-4.2, -1.3, 1.3, 4.2):
            plant_pot(*place(face, u, a + 0.26, 0)[:2], 0, 0.17, 6)
    cornice(-a, a, -a, a, h - 0.22, profile=((0.05, 0.0), (0.05, 0.08), (0.12, 0.08), (0.12, 0.16), (0.05, 0.19)), mat=LIME)
    anchor("door", (0, -a, 0), 0, 1.5, 2.4)
    # Terra i envans del pati i del pas
    f("s", 0, 0, 0.02, 2 * b + 0.02, 2 * b + 0.02, 0.05, PLAIN, 0.0)
    f("s", 0, (a + b) / 2, 0.02, 1.62, a - b + 0.10, 0.052, PLAIN, 0.0)
    solid((2 * b, 2 * b, 0.05), (0, 0, 0.02))
    door = (0, 1.08, 1.05, 2.15)
    pane_ = (1.75, 1.72, 0.85, 1.20)
    add(wall("s", -b, b, 0, 3.0, -b - 0.2, -b, LIME, [door, pane_, (-1.75, *pane_[1:])], None, 0.0))
    for face in "ew":
        add(wall(face, -b, b, 0, 3.0, -b - 0.2, -b, LIME, [door, pane_, (-1.75, *pane_[1:])], None, 0.0))
    add(wall("n", -b, b, 0, 3.0, -b - 0.2, -b, LIME, [gate], None, 0.0))
    for face in "sew":
        o = -b
        f(face, 0, o - 0.17, 1.08, 1.05, 0.03, 2.15, DARK, 0.0)
        leaf(face, 0, o - 0.10, 0.045, 1.03, 2.10, PALE, "taulons", BRASS)
        for u in (-1.75, 1.75):
            lime_window(face, (u, *pane_[1:]), o, 2, 2, 0.12)
        for u0, u1 in ((-b, -0.56), (0.56, b)):
            tile_band(face, u0, u1, o, 0.72, 0.04)
    for u0, u1 in ((-b, -0.78), (0.78, b)):
        tile_band("n", u0, u1, -b, 0.72, 0.04)
    for s in (-1, 1):
        f("s", s * 0.85, (a + b) / 2, 1.25, 0.20, a - b - 0.30, 2.50, LIME, 0.0)
        f("s", s * 0.742, (a + b) / 2, 0.40, 0.02, a - b - 0.30, 0.72, PLAIN, 0.0)
    f("s", 0, (a + b) / 2, 2.56, 1.90, a - b - 0.10, 0.16, PALE, 0.0)
    # Teulades: vessen totes cap al pati
    e, z0, z1 = c, 2.72, h - 0.16
    q = a - 0.36
    for p0, p1, r0, r1 in (((e, e), (-e, e), (q, q), (-q, q)), ((-e, -e), (e, -e), (-q, -q), (q, -q)), ((-e, e), (-e, -e), (-q, q), (-q, -q)), ((e, -e), (e, e), (q, -q), (q, q))):
        tiles(P, (*p0, z0), (*p1, z0), (*r0, z1), (*r1, z1), 4, sag=0.0, rafters=False)
    for sx in (-1, 1):
        for sy in (-1, 1):
            ridge(P, (sx * e, sy * e, z0 + 0.02), (sx * q, sy * q, z1 + 0.02), 0.0, 0.09)
            post(sx * (c + 0.10), sy * (c + 0.10), 0.03, 2.60, 0.13)
    for face in "snew":
        f(face, 0, c + 0.10, 2.60, 2 * c + 0.36, 0.13, 0.16, PALE, 0.0)
        for s in (-1, 1):
            f(face, s * 0.66, c + 0.10, 1.30 if face == "n" else 2.45, 0.11, 0.11, 2.50 if face == "n" else 0.16, PALE, 0.0)
    # Taronger al mig, dins d'un escocell de rajola, i testos iguals
    for face in "snew":
        f(face, 0, 0.62, 0.20, 1.40 if face in "sn" else 1.08, 0.16, 0.36, PLAIN, 0.01)
        f(face, 0, 0.704, 0.33, 1.38, 0.012, 0.08, LINE, 0.0)
    f("s", 0, 0, 0.30, 1.12, 1.12, 0.08, SOIL, 0.0)
    shrub(0, 0, 0.32, 1.05, 1.45, 330, 5, "MAT_FruitOrange")
    solid((1.4, 1.4, 0.4), (0, 0, 0.2))
    solid((0.3, 0.3, 1.6), (0, 0, 1.1))
    for i, (sx, sy) in enumerate(((-1, 1), (1, 1), (-1, -1), (1, -1))):
        plant_pot(sx * 2.45, sy * 2.45, 0.04, 0.15, i)
    f("s", -1.70, -2.42, 0.44, 1.0, 0.36, 0.06, PALE, 0.01)
    for s in (-1, 1):
        f("s", -1.70 + s * 0.38, -2.42, 0.22, 0.07, 0.30, 0.40, PALE, 0.0)
    for size, loc in (((4.2, 2.3, h), (-2.9, -3.85, h / 2)), ((4.2, 2.3, h), (2.9, -3.85, h / 2)), ((10, 2.3, h), (0, 3.85, h / 2)), ((2.3, 5.4, h), (-3.85, 0, h / 2)), ((2.3, 5.4, h), (3.85, 0, h / 2))):
        solid(size, loc)
    solid((1.6, 2.3, 1.2), (0, -3.85, 3.10))
    anchor("light", (0, -3.8, 2.3))
    anchor("npc", (1.2, -1.2, 0.05), 0)


@asset("TEC_TaulellRepartiment", "Taulell de repartiment", "carrer", "tecnat", budget=13500)
def taulell():
    """Parada de 4,4 × 2,6 m amb tres finestretes numerades i prestatges de racions idèntiques."""
    x, y = 2.2, 1.3
    f("s", 0, 0, 0.05, 2 * x + 0.2, 2 * y + 0.1, 0.10, PLAIN, 0.01)
    solid((2 * x + 0.2, 2 * y + 0.1, 0.10), (0, 0, 0.05))
    add(wall("n", -x, x, 0.09, 2.9, y - 0.18, y, LIME, (), None, 0.0))
    tile_band("n", -x, x, y, 0.72, 0.10)
    number_tile("n", 0, y, 1.9, "TURNOS 1 2 3", 0.11)
    for face in "ew":
        holes = [(0.45, 1.13, 0.95, 2.06)] if face == "e" else ()
        add(wall(face, -y + 0.05, y - 0.18, 0.09, 2.9, x - 0.18, x, LIME, holes, None, 0.0))
        for a, b in (((-y + 0.05, -0.08), (0.97, y)) if face == "e" else ((-y + 0.05, y),)):
            tile_band(face, a, b, x, 0.72, 0.10)
    # Porta del personal, oberta contra la paret
    leaf("e", -0.53, x + 0.055, 0.12, 0.93, 2.02, PALE, "taulons", BRASS)
    for v in (-0.07, 0.97):
        f("e", v, x - 0.09, 1.12, 0.06, 0.20, 2.05, PALE, 0.0)
    f("e", 0.45, x - 0.09, 2.18, 1.12, 0.20, 0.08, PALE, 0.0)
    anchor("door", (x, 0.45, 0.1), 90, 0.95, 2.05)
    # Taulell amb davantal de rajola
    f("s", 0, y - 0.20, 0.52, 2 * x - 0.36, 0.14, 0.86, LIME, 0.0)
    for i in range(3):
        u = -1.34 + 1.34 * i
        f("s", u, y - 0.125, 0.52, 1.18, 0.03, 0.66, GLAZED, 0.0)
        f("s", u, y - 0.118, 0.74, 1.18, 0.03, 0.09, LINE, 0.0)
        number_tile("s", u, y - 0.105, 0.46, "123"[i], 0.17)
        # Pila de bols, un plat de pa i una safata
        for k in range(5):
            turn([(0, 0), (0.05, 0), (0.085, 0.05), (0.078, 0.05), (0.045, 0.012), (0, 0.012)], "MAT_KcGlazeWhite", (u - 0.36, -y + 0.30, 1.015 + 0.022 * k), segs=12)
        f("s", u + 0.14, y - 0.30, 1.035, 0.52, 0.32, 0.03, PALE, 0.006)
        for k in range(3):
            ball(0.075, (u - 0.02 + 0.16 * k, -y + 0.30, 1.085), "MAT_KcThatch", (1, 1.1, 0.62), 10)
    f("s", 0, y - 0.24, 0.985, 2 * x - 0.30, 0.62, 0.06, PALE, 0.01)
    for u in (-x + 0.09, -0.67, 0.67, x - 0.09):
        f("s", u, y - 0.12, 1.92 if abs(u) < 1 else 1.50, 0.12, 0.12, 1.82 if abs(u) < 1 else 2.80, PALE, 0.008)
    f("s", 0, y - 0.12, 2.80, 2 * x, 0.14, 0.22, PALE, 0.008)
    f("s", 0, y - 0.12, 2.09, 2 * x - 0.2, 0.08, 0.07, PALE, 0.0)
    f("s", 0, y - 0.115, 2.40, 2 * x - 0.22, 0.05, 0.56, LIME, 0.0)
    # Prestatges: racions embolicades en lli, gerres i cistells, tot a la mateixa distància
    for k in range(4):
        z = 0.62 + 0.52 * k
        f("s", 0, -y + 0.38, z, 2 * x - 0.40, 0.38, 0.04, PALE, 0.0)
        for i in range(12):
            u = -1.76 + 0.32 * i
            if k in (0, 2):
                f("s", u, -y + 0.37, z + 0.11, 0.21, 0.26, 0.17, LINEN, 0.02)
                f("s", u, -y + 0.37, z + 0.112, 0.03, 0.266, 0.176, LINE, 0.0)
            elif k == 1:
                turn([(0, 0), (0.07, 0), (0.09, 0.08), (0.09, 0.17), (0.055, 0.21), (0.065, 0.24), (0, 0.24)], "MAT_KcGlazeWhite", (u, y - 0.37, z + 0.02), segs=10)
            elif i % 2 == 0:
                basket(u + 0.16, y - 0.36, z + 0.02, 0.15, 0.18, "MAT_FruitOrange")
    for s in (-1, 1):
        f("s", s * (x - 0.22), -y + 0.38, 1.35, 0.05, 0.38, 2.5, PALE, 0.0)
    # Coberta de teula a una aigua i tendal
    tiles(P, (-x - 0.25, -y - 0.10, 2.95), (x + 0.25, -y - 0.10, 2.95), (-x - 0.25, y + 0.15, 3.40), (x + 0.25, y + 0.15, 3.40), 3, sag=0.0, rafters=False)
    for face in "ew":
        add(flat(face, [(-y + 0.05, 2.88), (y, 2.88), (y, 3.34), (-y + 0.05, 2.98)], x - 0.18, x, LIME, "Tester"))
    f("n", 0, y - 0.09, 3.10, 2 * x, 0.18, 0.44, LIME, 0.0)
    awning("s", 0, y - 0.05, 2.58, 2 * x, 1.05, 0.30, LINEN, PALE, 0.14)
    signboard("s", 0, y - 0.06, 2.775, 1.7, 0.29, "REPARTO", GLAZED, "MAT_KcSignBlue")
    emblem_tec("w", 0, x, 2.0, 0.26, PALE, LINE, 0.03)
    solid((2 * x, 0.18, 2.9), (0, y - 0.09, 1.45))
    solid((0.18, 2 * y - 0.1, 2.9), (-x + 0.09, 0, 1.45))
    solid((0.24, 1.2, 2.9), (x - 0.09, -0.65, 1.45))
    solid((0.18, 0.35, 2.9), (x - 0.09, 1.1, 1.45))
    solid((2 * x - 0.3, 0.62, 1.0), (0, -y + 0.24, 0.5))
    solid((2 * x - 0.4, 0.40, 2.5), (0, y - 0.38, 1.35))
    anchor("light", (0, -0.2, 2.4))
    anchor("npc", (0, 0.1, 0.1), 0)
    anchor("sign", (0, -y, 2.8))


def star_light(x, y, z, r, a, t, dr, dh):
    """Lluerna d'estel d'una cúpula `dr` × `dh`, a l'azimut `a` i a la fracció `t` de l'alçada."""
    q, k = dr * cos(pi / 2 * t), dh * sin(pi / 2 * t)
    nx, nz = cos(pi / 2 * t) / dr, sin(pi / 2 * t) / dh
    tilt = atan2(nz, nx)
    with group((x + q * cos(a), y + q * sin(a), z + k), (-tilt, 0, a + pi / 2)):
        star_plate("s", 0, -0.05, 0, r * 1.35, 0.075, PLAIN)
        star_plate("s", 0, 0.02, 0, r, 0.022, FROST)


@asset("TEC_BanyPublic", "Bany públic", "edifici", "tecnat", budget=16000)
def bany_public():
    """10 × 7 m: una sala de cúpula gran i dues de petites amb lluernes d'estel; porta al davant."""
    x, y, h = 5.0, 3.5, 3.3
    door = (0, 1.08, 1.05, 2.15)
    slits = [(u, 2.35, 0.55, 0.75) for u in (-4.0, -2.6, 2.6, 4.0)]
    side = [(u, 2.35, 0.55, 0.75) for u in (-1.6, 0, 1.6)]
    body(-x, x, -y, y, h, {"s": slits + [(0, 1.52, 1.90, 3.04)], "n": slits + [(0, 2.35, 0.55, 0.75)], "e": side, "w": side}, t=0.42, mat=LIME, bevel=0.0)
    curve = arch_panel("s", 0, 0, 1.90, 3.04, 1.95, "mig", y - 0.418, y - 0.002, LIME, inner=1.70)
    arch_band("s", curve, y, 0.20, 0.05, PLAIN, 1.95)
    add(wall("s", -0.94, 0.94, 0, 3.02, y - 0.44, y - 0.30, LIME, [door], None, 0.0))
    lime_door("s", 0, y - 0.30, depth=0.06)
    number_tile("s", 0, y - 0.30, 2.62, "BAÑOS", 0.13)
    for face, holes, o in (("s", slits, y), ("n", slits + [(0, 2.35, 0.55, 0.75)], y), ("e", side, x), ("w", side, x)):
        for hole in holes:
            lime_window(face, hole, o, 1, 1)
        for a, b in (((-x, -1.10), (1.10, x)) if face == "s" else ((-(x if face == "n" else y), x if face == "n" else y),)):
            tile_band(face, a, b, o, 1.05)
    cornice(-x, x, -y, y, h - 0.10, profile=((0.05, 0.0), (0.05, 0.08), (0.12, 0.10), (0.12, 0.20), (0.0, 0.22)), mat=PLAIN)
    f("s", 0, 0, h + 0.02, 2 * x - 0.1, 2 * y - 0.1, 0.18, LIME, 0.0)
    # Cúpules emblanquinades sobre tambors baixos
    domes = ((0, 0, 2.45, 1.75, 0.55), (-3.55, 0, 1.30, 0.95, 0.35), (3.55, 0, 1.30, 0.95, 0.35))
    for cx, cy, r, dh, drum in domes:
        octo([(0, 0), (r + 0.18, 0), (r + 0.18, drum), (0, drum)], LIME, (cx, cy, h + 0.05))
        octo([(r, drum - 0.12), (r + 0.205, drum - 0.12), (r + 0.205, drum - 0.02), (r, drum - 0.02)], LINE, (cx, cy, h + 0.05))
        z = h + 0.04 + drum
        dome(cx, cy, z, r, dh, LIME, 32)
        rows_ = ((8, 0.26), (8, 0.52), (4, 0.76)) if r > 2 else ((6, 0.30), (3, 0.66))
        for k, (n, t) in enumerate(rows_):
            for i in range(n):
                star_light(cx, cy, z, 0.17 if r > 2 else 0.13, tau * (i + 0.5 * (k % 2)) / n + 0.2, t, r, dh)
        turn([(0, -0.05), (0.16, -0.03), (0.10, 0.06), (0.13, 0.14), (0, 0.24)], PLAIN, (cx, cy, z + dh), segs=12)
        solid((r * 1.7, r * 1.7, drum + dh * 0.7), (cx, cy, h + (drum + dh * 0.7) / 2))
    # Llotja d'espera: banc, penjador i tovalloles iguals
    for s in (-1, 1):
        f("s", s * 3.0, y + 0.24, 0.40, 2.9, 0.46, 0.10, PLAIN, 0.012)
        f("s", s * 3.0, y + 0.22, 0.18, 2.7, 0.36, 0.36, LIME, 0.0)
        f("s", s * 3.0, y + 0.476, 0.40, 2.9, 0.012, 0.07, LINE, 0.0)
        solid((2.9, 0.48, 0.45), (s * 3.0, -y - 0.24, 0.225))
        f("s", s * 3.0, y + 0.03, 1.74, 2.6, 0.05, 0.12, PALE, 0.006)
        for i in range(5):
            u = s * 3.0 - 1.04 + 0.52 * i
            f("s", u, y + 0.09, 1.72, 0.035, 0.12, 0.035, PALE, 0.0)
            sheet(lambda a, b, u=u, i=i: place("s", u + (a - 0.5) * 0.30 * (0.7 + 0.3 * min(1, b * 3)), y + 0.075 + 0.020 * sin(a * tau * 1.5 + i) * min(1, b * 4), 1.72 - 0.66 * b), 8, 5, 0.010, "MAT_KcClothSand")
        lamp_box("s", s * 1.42, y, 2.10)
        basket(s * 1.75, -y - 0.28, 0, 0.20, 0.34)
    emblem_tec("s", 0, y + 0.05, 3.30, 0.20, PALE, LINE, 0.03)
    # Sortida de vapor i d'aigua per darrere, sense res a la vista
    f("n", 0, y + 0.24, 0.10, 3.0, 0.48, 0.20, PLAIN, 0.01)
    f("n", 0, y + 0.24, 0.205, 2.8, 0.26, 0.012, WATER, 0.0)
    anchor("smoke", (0, 0, h + 2.6))
    anchor("npc", (-1.2, -y - 1.0, 0), 0)


@asset("TEC_EscolaOberta", "Escola oberta", "edifici", "tecnat", budget=16000)
def escola():
    """Porxo de 9 × 7 m amb nou pupitres iguals i pissarra; obert pel davant i pels costats, amb ampits de 0,8 m."""
    x, y = 4.5, 3.5
    f("s", 0, 0, 0.08, 2 * x, 2 * y, 0.16, PLAIN, 0.015)
    solid((2 * x, 2 * y, 0.16), (0, 0, 0.08))
    zb = 2.95
    for px in (-x + 0.22, -1.42, 1.42, x - 0.22):
        post(px, -y + 0.22, 0.15, zb, 0.17)
    for s in (-1, 1):
        for py in (-0.95, 1.25):
            post(s * (x - 0.22), py, 0.15, zb, 0.17)
        f("e" if s > 0 else "w", 0.10, x - 0.22, 0.52, 6.0, 0.16, 0.74, LIME, 0.0)
        f("e" if s > 0 else "w", 0.10, x - 0.22, 0.91, 6.1, 0.24, 0.06, PLAIN, 0.008)
        f("e" if s > 0 else "w", 0.10, x - 0.13, 0.80, 6.0, 0.012, 0.09, LINE, 0.0)
        solid((0.24, 6.1, 0.8), (s * (x - 0.22), 0.10, 0.54))
        for t in (-1, 1):
            f("s", s * (x - 0.22), 0, zb - 0.05 + 0.14, 0.16, 2 * y + 0.2, 0.22, PALE, 0.0) if t > 0 else None
    # Mur del fons amb la pissarra
    add(wall("n", -x, x, 0.15, zb, y - 0.30, y, LIME, [(u, 1.75, 1.0, 1.35) for u in (-3.35, 3.35)], None, 0.0))
    for u in (-3.35, 3.35):
        lime_window("n", (u, 1.75, 1.0, 1.35), y)
    tile_band("n", -x, x, y, 0.72, 0.15)
    tile_band("s", -x + 0.3, x - 0.3, -y + 0.30, 0.60, 0.16)
    number_tile("n", 0, y, 1.9, "ESCUELA", 0.13)
    o = -y + 0.30
    f("s", 0, o + 0.03, 1.72, 3.9, 0.06, 1.50, PALE, 0.008)
    f("s", 0, o + 0.045, 1.72, 3.7, 0.05, 1.32, "MAT_KcSlate", 0.0)
    f("s", 0, o + 0.09, 0.95, 3.7, 0.12, 0.04, PALE, 0.0)
    chalk = "MAT_FnPaper"
    for turn_ in (0, pi / 4):
        with group((-1.05, -(o + 0.074), 1.74), (0, turn_, 0)):
            for a, b in (((-0.34, -0.34), (0.34, -0.34)), ((0.34, -0.34), (0.34, 0.34)), ((0.34, 0.34), (-0.34, 0.34)), ((-0.34, 0.34), (-0.34, -0.34))):
                add(bar3((a[0], 0, a[1]), (b[0], 0, b[1]), 0.016, 0.006, chalk, 0.0))
    ring(0.48, 0.008, (-1.05, -(o + 0.073), 1.74), chalk, (pi / 2, 0, 0), 32, 4)
    text("8 x 45 = 360", (0.72, -(o + 0.074), 1.98), 0.17, chalk, 0.006, res=1)
    text("AGUA  LUZ  ORDEN", (0.72, -(o + 0.074), 1.58), 0.13, chalk, 0.006, res=1)
    f("s", 0.72, o + 0.073, 1.52, 1.5, 0.006, 0.010, chalk, 0.0)
    for i in range(3):
        f("s", -0.4 + 0.12 * i, o + 0.10, 0.98, 0.07, 0.014, 0.014, chalk, 0.0)
    # Biguetam i teulada
    for yy in (-y + 0.22, y - 0.15):
        f("s", 0, -yy, zb + 0.09, 2 * x + 0.2, 0.16, 0.22, PALE, 0.0)
    f("s", 0, -0.0, zb + 0.09, 2 * x + 0.1, 0.16, 0.22, PALE, 0.0)
    f("s", 0, 0, zb + 0.235, 2 * x + 0.5, 2 * y + 0.5, 0.07, PALE, 0.0)
    hipped(-x, x, -y, y, zb + 0.30, 1.75, 0.38, 3)
    signboard("s", 0, y - 0.22, zb - 0.16, 2.0, 0.30, "ESCUELA", GLAZED, "MAT_KcSignBlue")
    # Nou pupitres amb banc, tots amb el mateix quadern
    for i in range(3):
        for k in range(3):
            u, v = -2.55 + 2.55 * i, -1.70 + 1.45 * k
            f("s", u, -v, 0.86, 1.30, 0.46, 0.045, PALE, 0.008)
            f("s", u, -(v - 0.62), 0.58, 1.30, 0.30, 0.045, PALE, 0.008)
            for s in (-1, 1):
                f("s", u + s * 0.55, -v, 0.50, 0.06, 0.38, 0.68, PALE, 0.0)
                f("s", u + s * 0.55, -(v - 0.62), 0.36, 0.06, 0.26, 0.42, PALE, 0.0)
                f("s", u + s * 0.55, -(v - 0.31), 0.24, 0.05, 0.62, 0.06, PALE, 0.0)
                f("s", u + s * 0.32, -(v + 0.02), 0.888, 0.24, 0.30, 0.014, BANNER, 0.0)
                f("s", u + s * 0.32, -(v + 0.02), 0.894, 0.22, 0.28, 0.014, "MAT_FnPaper", 0.0)
            solid((1.3, 0.46, 0.75), (u, v, 0.53))
            solid((1.3, 0.30, 0.46), (u, v - 0.62, 0.38))
    star_lamp((0, 0, zb - 0.42), 0.15, mat=PALE, rod=0.36)
    # Tarima del mestre, a un costat
    f("s", -3.55, -2.50, 0.24, 1.0, 1.0, 0.17, PALE, 0.01)
    cushion((0.50, 0.50, 0.14), (-3.55, 2.50, 0.395), LINEN, 0.25, r=0.05, n=6)
    anchor("npc", (-3.55, 2.50, 0.33), 0)
    solid((2 * x, 0.30, 2.8), (0, y - 0.15, 1.55))
    solid((2 * x + 0.5, 2 * y + 0.5, 0.3), (0, 0, zb + 0.20))
    solid((5.5, 3.5, 1.2), (0, 0, zb + 0.95))


@asset("TEC_Safareig", "Safareig amb canal", "carrer", "tecnat", budget=14000)
def safareig():
    """Porxo de 7,4 × 4,4 m amb pica de dos rentadors, canal d'entrada a l'esquerra i roba estesa al fons."""
    x, y = 3.4, 1.9
    f("s", 0, 0, 0.05, 7.4, 4.4, 0.10, PLAIN, 0.012)
    solid((7.4, 4.4, 0.10), (0, 0, 0.05))
    zb = 2.60
    for sx in (-1, 0, 1):
        for sy in (-1, 1):
            post(sx * x, sy * y, 0.09, zb, 0.15)
    for sy in (-1, 1):
        f("s", 0, sy * y, zb + 0.07, 2 * x + 0.5, 0.15, 0.20, PALE, 0.0)
    for i in range(7):
        u = -x + 2 * x * i / 6
        f("s", u, 0, zb + 0.17, 0.10, 2 * y + 0.10, 0.12, PALE, 0.0)
    gable_x(P, -x, x, -y, y, zb + 0.22, 0.95, PALE, 0.35, courses=3, rafters=False)
    for face in "ew":
        add(flat(face, [(-y, zb + 0.18), (y, zb + 0.18), (0, zb + 1.10)], x - 0.05, x + 0.05, PALE, "Tester"))
    # Pica partida: vores inclinades de rentar a banda i banda
    lx, ly, zt = 5.4, 1.70, 0.92
    for s in (-1, 1):
        f("s", 0, s * (ly / 2 - 0.09), 0.46, lx, 0.18, 0.74, LIME, 0.0)
        f("s", 0, s * (ly / 2 + 0.006), 0.42, lx - 0.2, 0.02, 0.50, GLAZED, 0.0)
        f("s", 0, s * (ly / 2 + 0.010), 0.72, lx - 0.2, 0.024, 0.09, LINE, 0.0)
        f("s", s * (lx / 2 - 0.09), 0, 0.46, 0.18, ly - 0.36, 0.74, LIME, 0.0)
        f("s", s * (lx / 2 - 0.10), 0, zt - 0.03, 0.26, ly + 0.10, 0.09, MARBLE, 0.01)
        for i in range(6):
            u = -2.10 + 0.84 * i
            with group((u, -s * (ly / 2 - 0.16), zt - 0.055), (s * 0.30, 0, 0)):
                add(L.box((0.78, 0.50, 0.06), (0, 0, 0), mat_name=MARBLE, bevel=0.012, segs=1))
                for k in range(7):
                    add(L.box((0.62, 0.022, 0.016), (0, -0.18 + 0.06 * k, 0.034), mat_name=MARBLE, bevel=0.0))
            f("s", u + 0.42, s * (ly / 2 - 0.10), zt - 0.03, 0.06, 0.26, 0.10, LIME, 0.0)
    f("s", 0, 0, 0.46, 0.14, ly - 0.36, 0.74, LIME, 0.0)
    f("s", 0, 0, zt - 0.05, 0.20, ly - 0.40, 0.07, MARBLE, 0.008)
    f("s", 0, 0, 0.72, lx - 0.34, ly - 0.34, 0.05, WATER, 0.0)
    f("s", 0, 0, 0.20, lx - 0.34, ly - 0.34, 0.20, LINE, 0.0)
    solid((lx, ly + 0.2, zt), (0, 0, zt / 2))
    # Canal: arriba en alt, vessa a la pica i surt per l'altre cap
    for s, z in ((-1, 1.02), (1, 0.66)):
        u0, u1 = s * 2.62, s * 3.70
        m, w = (u0 + u1) / 2, abs(u1 - u0)
        f("s", m, 0, z - 0.09, w, 0.46, 0.08, PLAIN, 0.0)
        for t in (-1, 1):
            f("s", m, t * 0.20, z, w, 0.08, 0.20, PLAIN, 0.006)
        f("s", m, 0, z - 0.005, w - 0.01, 0.34, 0.09, WATER, 0.0)
        f("s", s * 3.45, 0, (z - 0.12 + 0.09) / 2, 0.34, 0.40, z - 0.21, LIME, 0.0)
        solid((w, 0.5, z), (m, 0, z / 2))
    f("s", -2.575, 0, 0.90, 0.02, 0.32, 0.30, CLEAR, 0.0)
    # Roba estesa: túniques idèntiques
    add(bar3((-x, y - 0.0, 2.30), (x, y - 0.0, 2.30), 0.03, 0.03, PALE, 0.0))
    for i in range(6):
        u = -2.75 + 0.95 * i + (0.35 if i > 2 else 0)
        if abs(u) < 0.35:
            continue

        def tunic(a, b, u=u, i=i):
            w = 0.36 if b < 0.28 else 0.23 + 0.07 * b
            return Vector((u + (a - 0.5) * 2 * w, y + 0.02 + 0.030 * sin(a * 9 + i) * b, 2.33 - 1.15 * b))
        sheet(tunic, 12, 9, 0.012, LINEN)
        f("n", u, y + 0.035, 2.18, 0.05, 0.03, 0.22, LINE, 0.0)
    for i, (bx, by) in enumerate(((-2.2, -1.35), (-0.9, -1.35), (1.3, -1.35), (2.4, 1.30))):
        basket(bx, by, 0.10, 0.22, 0.26)
        ball(0.17, (bx, by, 0.36), LINEN, (1, 1, 0.55), 10)
    number_tile("s", 0, y + 0.075, 1.75, "3", 0.12)
    star_lamp((x / 3, 0, 2.10), 0.13, mat=PALE, rod=0.46)
    star_lamp((-x / 3, 0, 2.10), 0.13, mat=PALE, rod=0.46)
    solid((2 * x + 0.4, 2 * y + 0.4, 0.5), (0, 0, zb + 0.40))
    anchor("npc", (-1.3, -1.45, 0.1), 180)


@asset("TEC_BancRajola", "Banc de rajola", "carrer", "tecnat", prop=True, budget=4000)
def banc_rajola():
    """Banc d'obra de 2,4 m amb respatller corbat, braços i seient de rajola."""
    f("s", 0, 0.02, 0.05, 2.50, 0.74, 0.10, PLAIN, 0.012)
    f("s", 0, 0.03, 0.23, 2.30, 0.56, 0.30, LIME, 0.0)
    f("s", 0, 0.315, 0.22, 2.10, 0.02, 0.22, GLAZED, 0.0)
    for i in range(7):
        star_plate("s", -0.90 + 0.30 * i, 0.318, 0.22, 0.070, 0.014, LINE)
    f("s", 0, 0.05, 0.405, 2.42, 0.62, 0.07, GLAZED, 0.014)
    f("s", 0, 0.361, 0.405, 2.40, 0.012, 0.045, LINE, 0.0)
    n = 20
    top = [(-1.21 + 2.42 * i / n, 0.80 + 0.20 * cos(pi * (-1 + 2 * i / n)) * 0.5 + 0.10) for i in range(n + 1)]
    add(flat("s", [(-1.21, 0.08), (1.21, 0.08)] + top[::-1], -0.36, -0.20, LIME, "Respatller"))
    inner = [(u * 0.90, z - 0.09) for u, z in top]
    add(flat("s", [(-1.09, 0.45), (1.09, 0.45)] + inner[::-1], -0.21, -0.185, GLAZED, "Plafo"))
    add(tube([place("s", u, -0.28, z) for u, z in top], 0.055, GLAZED, 1, 8))
    add(tube([place("s", u, -0.186, z) for u, z in [(-1.09, 0.45)] + inner + [(1.09, 0.45)]], 0.016, LINE, 1, 6))
    add(tube([place("n", u * 0.86, 0.36, z - 0.16) for u, z in top], 0.014, LINE, 1, 6))
    f("n", 0, 0.36, 0.30, 2.20, 0.02, 0.36, GLAZED, 0.0)
    emblem_tec("s", 0, -0.186, 0.72, 0.13, LINE, "MAT_KcGlazeWhite", 0.014)
    for s in (-1, 1):
        add(flat("e" if s > 0 else "w", [(0.34, 0.08), (0.34, 0.80), (0.10, 0.70), (-0.18, 0.66), (-0.27, 0.62), (-0.30, 0.54), (-0.28, 0.08)], 1.13, 1.25, LIME, "Brac"))
        with group((s * 1.19, 0, 0)):
            add(tube([(0, 0.32, 0.80), (0, 0.10, 0.705), (0, -0.18, 0.67), (0, -0.28, 0.63), (0, -0.315, 0.55)], 0.052, GLAZED, 3, 8))
    solid((2.5, 0.72, 0.44), (0, 0, 0.22))
    solid((2.42, 0.18, 0.95), (0, 0.28, 0.48))
    anchor("npc", (-0.55, -0.10, 0.44), 0)
    anchor("npc", (0.55, -0.10, 0.44), 0)
