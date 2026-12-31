"""El Arrabal: taller, posada, defenses, parades de mercat i vida de campament.

Reutilitza la fusteria i la xapa de `kit_arrabal`. Els mòduls (tanca, passarel·la, escala) documenten
l'origen a la seva pròpia funció.
"""
from city_parts import *  # noqa: F401,F403
from city_parts import CLOTH, DARK, IRON, JOINERY, L, PAINT, RUST, STEEL, TIMBER, WALL
from kit_arrabal import (GREY, PLANKS, ROPE, RUBBER, TIN, TIN_RUST, TIN_ZINC, barraca, beam, boards, bulb, clad, core, door, drum,
                         hatch, pole, roof, stovepipe, tin, tyre, weights)

MEAT, FISH = "MAT_KcMeat", "MAT_KcFish"


def crate(x, y, z, w=0.55, d=0.38, h=0.26, yaw=0.0, mat=GREY):
    """Caixa de llistons oberta."""
    with group((x, y, z), (0, 0, yaw)):
        box((w - 0.04, d - 0.04, 0.02), (0, 0, 0.02), mat, 0.0, segs=1)
        for i in range(3):
            q = h * (i + 0.5) / 3
            for s in (-1, 1):
                box((w, 0.016, h / 3 - 0.015), (0, s * (d / 2 - 0.008), q), mat, 0.0, segs=1)
                box((0.016, d - 0.034, h / 3 - 0.015), (s * (w / 2 - 0.008), 0, q), mat, 0.0, segs=1)


def table(x0, x1, y0, y1, h, seed=0, mat=PLANKS):
    """Taulell de taulons sobre cavallets, amb travesser baix."""
    n = max(3, round((y1 - y0) / 0.2))
    for i in range(n):
        w = (y1 - y0) / n
        box((x1 - x0 + 0.03 * (i % 2), w - 0.01, 0.04), ((x0 + x1) / 2, y0 + w * (i + 0.5), h - 0.02), mat if i % 3 else GREY, 0.005, segs=1)
    for x in (x0 + 0.14, x1 - 0.14):
        for y in (y0 + 0.08, y1 - 0.08):
            beam((x, y, 0), (x, y, h - 0.035), 0.075, 0.075, GREY)
        beam((x, y0 + 0.08, h - 0.10), (x, y1 - 0.08, h - 0.10), 0.06, 0.10, GREY)
        beam((x, y0 + 0.08, 0.25), (x, y1 - 0.08, 0.25), 0.05, 0.07, GREY)
    beam((x0 + 0.14, y1 - 0.08, 0.30), (x1 - 0.14, y1 - 0.08, 0.30), 0.05, 0.08, GREY)
    solid((x1 - x0, y1 - y0, h), ((x0 + x1) / 2, (y0 + y1) / 2, h / 2))


# --- Edificis --------------------------------------------------------------------

@asset("KC_Taller", "Taller obert de xapa", "edifici", "arrabal", budget=12000)
def taller():
    x0, x1, y0, y1, zf, zb = -3.3, 3.3, -2.3, 2.3, 3.25, 2.55
    k = (zf - zb) / (y1 - y0)
    clad("n", x0, x1, y1, 0.0, lambda u: zb - 0.02, [(1.9, 1.6, 1.1, 0.55)], TIN, 81)
    clad("w", y0 + 0.5, y1, -x0, 0.0, lambda u: zf - (u - y0) * k - 0.03, (), TIN, 82)
    boards("e", y0 + 1.2, y1, x1, 0.0, lambda u: zf - (u - y0) * k - 0.03, (), GREY, 83)
    hatch("n", 1.9, y1, 1.6, 1.1, 0.55)
    for x in (x0, 0.55, x1):
        for y, z in ((y0, zf), (0.0, (zf + zb) / 2), (y1 - 0.09, zb)):
            if x == 0.55 and y == 0.0:
                continue
            pole((x * 0.985, y, 0), (x * 0.985, y, z - 0.02), 0.075)
            if y == y0:
                box((0.3, 0.3, 0.12), (x * 0.985, y, 0.06), "MAT_KcConcreteStained", 0.02, segs=1)
                solid((0.2, 0.2, zf), (x * 0.985, y, zf / 2))
    beam((x0 - 0.15, y0, zf - 0.08), (x1 + 0.15, y0, zf - 0.08), 0.12, 0.16)
    beam((x0 + 0.05, 0, 2.86), (x1 - 0.05, 0, 2.86), 0.12, 0.14)
    for x in (x0 * 0.985, 0.55, x1 * 0.985):
        beam((x, y0, zf - 0.115), (x, y1 - 0.09, zb - 0.10), 0.09, 0.10)
    at = roof(x0 - 0.3, x1 + 0.3, (y0 - 0.65, zf + 0.65 * k + 0.06), (y1 + 0.25, zb - 0.25 * k + 0.06), 84, purlins=5, step=1.1, pitch=0.28)
    weights(at, [(-2.5, 0.25, "roda"), (-0.6, 0.6, "pedra"), (1.0, 0.25, "roda"), (2.6, 0.5, "totxo"), (1.8, 0.85, "pedra")], 85)
    solid((x1 - x0, 0.14, zb), (0, y1, zb / 2))
    solid((0.14, y1 - y0 - 0.5, 2.6), (x0, 0.25, 1.3))
    solid((0.14, y1 - y0 - 1.2, 2.6), (x1, 0.6, 1.3))
    signboard("s", -1.45, -y0 + 0.05, zf - 0.17, 2.3, 0.44, "TALLER", "MAT_KcSignBlue")
    anchor("sign", (-1.45, y0 - 0.12, zf - 0.17), 0, 2.3, 0.44)
    for i in range(9):  # solera de formigó a trossos
        box((2.12, 1.42, 0.05), (-2.14 + (i % 3) * 2.14, -1.45 + (i // 3) * 1.45, 0.012 + 0.006 * ((i * 5) % 3)), "MAT_KcConcreteStained", 0.02, segs=1)
    # Banc de treball, amb cargol, eines i tauler
    table(-2.9, -0.2, 1.45, 2.15, 0.92)
    box((2.3, 0.085, 0.85), (-1.55, 2.252, 1.60), PLANKS, 0.006, segs=1)
    for i, (kind, h) in enumerate((("clau", 0.32), ("clau", 0.26), ("martell", 0.34), ("clau", 0.40), ("serra", 0.36), ("clau", 0.2), ("martell", 0.28))):
        x = -2.48 + i * 0.31
        cyl(0.008, 0.05, (x, 2.185, 1.86), IRON, (pi / 2, 0, 0), 6)
        box((0.028, 0.014, h), (x, 2.182, 1.85 - h / 2), STEEL if kind == "clau" else GREY, 0.004, segs=1)
        if kind == "clau":
            ring(0.028, 0.009, (x, 2.182, 1.85 - h), STEEL, (pi / 2, 0, 0), 10, 6)
        elif kind == "martell":
            box((0.13, 0.03, 0.035), (x, 2.176, 1.85 - h), STEEL, 0.006, segs=1)
        else:
            box((0.10, 0.006, h * 0.8), (x + 0.05, 2.178, 1.80 - h / 2), STEEL, 0.0, segs=1)
    with group((-2.45, 1.62, 0.92)):
        box((0.16, 0.20, 0.04), (0, 0, 0.02), IRON, 0.008)
        box((0.10, 0.12, 0.10), (0, 0.02, 0.09), "MAT_KcMetalBlue", 0.02)
        for y in (-0.10, 0.02):
            box((0.17, 0.035, 0.09), (0, y, 0.16), "MAT_KcMetalBlue", 0.01)
        cyl(0.014, 0.22, (0, -0.16, 0.13), STEEL, (pi / 2, 0, 0), 8)
        cyl(0.007, 0.20, (0, -0.26, 0.13), STEEL, (0, pi / 2, 0), 6)
    box((0.42, 0.22, 0.20), (-1.2, 1.78, 1.02), "MAT_KcMetalRed", 0.015)
    pipe([(-1.36, 1.78, 1.12), (-1.36, 1.78, 1.18), (-1.04, 1.78, 1.18), (-1.04, 1.78, 1.12)], 0.01, STEEL, segs=6)
    for i, x in enumerate((-0.75, -0.6, -0.47)):
        turn([(0, 0), (0.05, 0), (0.05, 0.12), (0.03, 0.15), (0, 0.15)], ("MAT_KcMetalYellow", STEEL, "MAT_KcMetalGreen")[i], (x, 1.9, 0.92), segs=10)
    engine_hoist(1.95, 0.15)
    for i in range(4):
        tyre((-2.85 + 0.02 * (i % 2), -0.5, 0.15 + i * 0.205), (0, 0, i))
    solid((0.66, 0.66, 0.86), (-2.85, -0.5, 0.43))
    tyre((-2.86, 0.32, 0.36), (0, pi / 2 - 0.20, 0))
    drum(2.95, 1.85, 0.03, "MAT_KcMetalYellow")
    drum(2.32, 1.9, 0.03, "MAT_KcMetalBlue")
    solid((1.25, 0.65, 0.9), (2.63, 1.88, 0.45))
    crate(0.4, 1.8, 0.03, 0.6, 0.45, 0.3, 0.2)
    crate(0.42, 1.8, 0.33, 0.55, 0.42, 0.26, -0.1)
    bulb((-1.4, 0.0, 2.80), 0.45)
    bulb((1.9, 0.0, 2.80), 0.30)
    anchor("npc", (-1.5, 1.0, 0.03), 180)


def engine_hoist(x, y):
    """Cabra de pals amb politja i un motor penjat."""
    for s in (-1, 1):
        pole((x - 0.95, y + s * 0.62, 0.0), (x - 0.85, y - s * 0.05, 2.32), 0.045)
        pole((x + 0.95, y + s * 0.62, 0.0), (x + 0.85, y - s * 0.05, 2.32), 0.045)
        solid((0.14, 1.35, 1.9), (x + s * 0.93, y, 0.95))
    pole((x - 1.05, y, 2.24), (x + 1.05, y, 2.24), 0.055)
    ring(0.075, 0.012, (x, y, 2.20), STEEL, (pi / 2, 0, 0), 14, 6)
    cyl(0.07, 0.05, (x, y, 2.08), "MAT_KcMetalYellow", (pi / 2, 0, 0), 14)
    pipe([(x, y, 2.05), (x, y, 1.62)], 0.012, STEEL, segs=6)
    for s in (-1, 1):
        pipe([(x, y, 1.64), (x + s * 0.24, y, 1.24)], 0.010, STEEL, segs=6)
    box((0.62, 0.30, 0.30), (x, y, 1.05), IRON, 0.02)
    box((0.60, 0.20, 0.10), (x, y, 1.245), RUST, 0.015)
    box((0.50, 0.22, 0.13), (x - 0.03, y, 0.85), DARK, 0.03)
    for i in range(4):
        cyl(0.028, 0.10, (x - 0.21 + i * 0.14, y - 0.175, 1.13), RUST, (pi / 2, 0, 0), 8)
    pipe([(x - 0.24, y - 0.22, 1.13), (x + 0.24, y - 0.22, 1.13), (x + 0.30, y - 0.22, 0.92)], 0.034, RUST, 0.04, 8)
    cyl(0.10, 0.04, (x + 0.34, y, 0.95), STEEL, (0, pi / 2, 0), 14)
    cyl(0.055, 0.04, (x + 0.34, y - 0.06, 1.13), STEEL, (0, pi / 2, 0), 12)
    cyl(0.15, 0.05, (x - 0.335, y, 0.98), RUST, (0, pi / 2, 0), 16)
    solid((0.75, 0.42, 0.55), (x, y, 1.05))


@asset("KC_Posada", "Posada amb taulell i galeria", "edifici", "arrabal", budget=12000)
def posada():
    x0, x1, y0, y1, h1 = -3.9, 3.9, -1.7, 2.9, 2.85
    south = [(-2.45, 1.05, 1.0, 2.10), (1.55, 1.50, 2.5, 1.10)]
    body(x0, x1, y0, y1, h1, {"s": south, "e": [(1.2, 1.55, 0.9, 1.0)]}, t=0.32)
    core(x0 + 0.33, x1 - 0.33, y0 + 1.0, y1 - 0.33, h1 - 0.06, h1 - 0.06)
    box((x1 - x0 - 0.5, 1.2, 0.05), (0, y0 + 0.70, h1 - 0.10), PLANKS, 0.0, segs=1)
    door("s", -2.45, 1.52, 0.96, 2.05)
    hatch("e", 1.2, x1, 1.55, 0.84, 0.92)
    # Taulell obert: marc, barra, lleixes amb ampolles i porticó alçat
    for s in (-1, 1):
        f("s", 1.55 + s * 1.22, 1.70, 1.50, 0.11, 0.14, 1.10, GREY, 0.01)
    f("s", 1.55, 1.71, 2.09, 2.75, 0.16, 0.13, GREY, 0.01)
    f("s", 1.55, 1.74, 0.955, 2.8, 0.62, 0.06, PLANKS, 0.012)
    for u in (0.45, 1.55, 2.65):
        add(bar3(place("s", u, 1.72, 0.58), place("s", u, 1.98, 0.92), 0.06, 0.06, GREY, 0.006))
    rng = Random(9)
    for z in (1.18, 1.62):
        f("s", 1.55, 0.79, z, 2.5, 0.20, 0.03, PLANKS, 0.004)
        for i in range(9):
            u = 0.48 + i * 0.265 + rng.uniform(-.03, .03)
            q = rng.uniform(0.85, 1.1)
            turn([(0, 0), (0.042, 0), (0.042, 0.15 * q), (0.015, 0.21 * q), (0.015, 0.27 * q), (0, 0.27 * q)],
                 rng.choice(("MAT_FnGlassGreen", "MAT_DrugGlass", "MAT_KcSignWhite")), place("s", u, 0.85, z + 0.012), segs=6)
    for u in (0.8, 1.0, 2.3):
        turn([(0, 0), (0.035, 0), (0.042, 0.10), (0.036, 0.10), (0.03, 0.01), (0, 0.01)], TIN_ZINC, place("s", u, 1.90, 0.985), segs=10)
    for u in (0.75, 1.55, 2.35):
        x, y = u, -2.42
        cyl(0.17, 0.045, (x, y, 0.66), PLANKS, segs=14, bevel=0.008)
        for k in range(3):
            a = tau * k / 3 + 0.4
            beam((x + 0.09 * cos(a), y + 0.09 * sin(a), 0.65), (x + 0.19 * cos(a), y + 0.19 * sin(a), 0.0), 0.035, 0.035, GREY)
        solid((0.36, 0.36, 0.68), (x, y, 0.34))
    # Pis de dalt de taulons, una mica volat
    z2 = h1 + 0.13
    for i in range(9):
        x = x0 + 0.15 + i * (x1 - x0 - 0.3) / 8
        beam((x, y0 - 0.32, h1 + 0.055), (x, y1 + 0.10, h1 + 0.055), 0.11, 0.13)
    X0, X1, Y0, Y1, h2, ym, rise = x0 + 0.02, x1 - 0.02, y0 - 0.22, y1 - 0.02, 2.25, 0.5, 0.95
    top = lambda u: z2 + h2 + rise * (1 - abs(u - ym) / (Y1 - ym + 0.02)) - 0.05
    add(loft([[(x, Y0 + .07, z2 - 0.02), (x, Y1 - .07, z2 - 0.02), (x, Y1 - .07, z2 + h2 - 0.12), (x, ym, z2 + h2 + rise - 0.17), (x, Y0 + .07, z2 + h2 - 0.12)]
              for x in (X0 + .07, X1 - .07)], "Fosca", DARK))
    upper = [(-2.5, z2 + 1.25, 0.85, 0.95), (0.0, z2 + 1.25, 0.85, 0.95), (2.5, z2 + 1.25, 0.85, 0.95)]
    boards("s", X0, X1, -Y0, z2 - 0.02, lambda u: z2 + h2 - 0.03, upper, PLANKS, 91, 0.26, 0.0)
    for fc in ("e", "w"):
        boards(fc, Y0, Y1, X1, z2 - 0.02, lambda u: z2 + h2 + rise * (1 - abs(u - ym) / (2.45 if u < ym else 2.4)) - 0.08, [(1.4, z2 + 1.25, 0.8, 0.8)] if fc == "e" else (), GREY, 92, 0.28, 0.0)
    clad("n", X0, X1, Y1, z2 - 0.02, lambda u: z2 + h2 - 0.03, (), TIN, 94)
    hatch("s", -2.5, -Y0, z2 + 1.25, 0.85, 0.95)
    hatch("s", 0.0, -Y0, z2 + 1.25, 0.85, 0.95, "tela")
    hatch("s", 2.5, -Y0, z2 + 1.25, 0.85, 0.95)
    hatch("e", 1.4, X1, z2 + 1.25, 0.8, 0.8)
    for x in (X0, X1):
        for y in (Y0, Y1):
            beam((x, y, z2 - 0.05), (x, y, z2 + h2 - 0.02), 0.13, 0.13)
    solid((X1 - X0, Y1 - Y0, h2 + 0.1), (0, (Y0 + Y1) / 2, z2 + h2 / 2))
    at = roof(X0 - 0.35, X1 + 0.35, (Y0 - 0.40, z2 + h2 - 0.10), (ym, z2 + h2 + rise), 95, purlins=3, step=1.3, pitch=0.3)
    roof(X0 - 0.35, X1 + 0.35, (Y1 + 0.35, z2 + h2 - 0.10), (ym, z2 + h2 + rise), 96, purlins=3, step=1.3, pitch=0.3)
    ztop = z2 + h2 + rise
    add(loft([[(x, ym + a, ztop + b) for a, b in ((-0.2, -0.045), (0, 0.095), (0.2, -0.045), (0.2, -0.03), (0, 0.11), (-0.2, -0.03))] for x in (X0 - 0.37, X1 + 0.38)], "Carener", TIN_ZINC))
    weights(at, [(-2.8, 0.35, "pedra"), (0.9, 0.45, "roda"), (3.0, 0.35, "pedra")], 7)
    chimney_z = ztop - 0.6
    box((0.55, 0.45, 1.7), (-2.9, 1.7, chimney_z + 0.35), "MAT_RuinBrick", 0.012, segs=1)
    box((0.66, 0.56, 0.09), (-2.9, 1.7, chimney_z + 1.21), "MAT_KcConcreteStained", 0.015, segs=1)
    anchor("smoke", (-2.9, 1.7, chimney_z + 1.3))
    # Galeria: pals, teulada baixa i rètol damunt la biga
    for x in (-3.75, -1.25, 1.25, 3.75):
        pole((x, -3.55, 0), (x, -3.55, 2.42), 0.07)
        box((0.26, 0.26, 0.10), (x, -3.55, 0.05), "MAT_KcConcreteStained", 0.02, segs=1)
        solid((0.16, 0.16, 2.4), (x, -3.55, 1.2))
        beam((x, -3.52, 2.36), (x, -1.70, 2.70), 0.08, 0.09)
    beam((-3.95, -3.55, 2.44), (3.95, -3.55, 2.44), 0.12, 0.14)
    roof(-4.05, 4.05, (-3.95, 2.45), (-1.98, 2.83), 97, purlins=3, step=1.35, pitch=0.3)
    signboard("s", 0.0, 3.62, 2.98, 3.0, 0.52, "POSADA", "MAT_KcSignRed")
    for x in (-1.2, 1.2):
        beam((x, -3.60, 2.50), (x, -3.60, 3.22), 0.07, 0.07)
    anchor("sign", (0, -3.72, 2.98), 0, 3.0, 0.52)
    bulb((-2.5, -3.52, 2.38), 0.22)
    bulb((2.5, -3.52, 2.38), 0.22)
    box((1.4, 0.34, 0.05), (-0.75, -2.05, 0.46), GREY, 0.008, segs=1)
    for x in (-1.3, -0.2):
        box((0.07, 0.30, 0.44), (x, -2.05, 0.22), GREY, 0.008, segs=1)
    pot(-3.3, -2.05, 0.0, 0.18)
    pot(3.55, -2.1, 0.0, 0.2)
    anchor("npc", (1.55, -0.95, 0.0))


# --- Defenses i passos -----------------------------------------------------------

@asset("KC_TorreChatarra", "Torre de guaita amb escala", "infra", "arrabal", budget=8000)
def torre_vigia():
    H, a, b = 4.6, 1.45, 1.05

    def leg(sx, sy, z):
        q = a + (b - a) * z / H
        return Vector((sx * q, sy * q, z))
    for sx in (-1, 1):
        for sy in (-1, 1):
            pole(leg(sx, sy, 0), leg(sx, sy, H), 0.085)
            box((0.42, 0.42, 0.14), (sx * a, sy * a, 0.07), "MAT_KcConcreteStained", 0.02, segs=1)
            solid((0.30, 0.30, 2.4), (*(leg(sx, sy, 1.2).xy), 1.2))
    for i, (z0, z1) in enumerate(((0.35, 2.35), (2.45, 4.35))):
        for p, q in (((-1, 1), (1, 1)), ((1, 1), (1, -1)), ((-1, 1), (-1, -1))):
            for s, t in ((p, q), (q, p)):
                beam(leg(*s, z0), leg(*t, z1), 0.05, 0.09, TIMBER if i else GREY)
        for p, q in (((-1, 1), (1, 1)), ((1, 1), (1, -1)), ((-1, 1), (-1, -1)), ((-1, -1), (1, -1))):
            beam(leg(*p, z1 + 0.05), leg(*q, z1 + 0.05), 0.08, 0.10)
    for x in (-1.05, 0.0, 1.05):
        beam((x, -1.42, H + 0.03), (x, 1.42, H + 0.03), 0.10, 0.12)
    top = H + 0.12
    for i in range(14):
        box((2.75 + 0.05 * (i % 3), 0.19, 0.035), (0, -1.32 + i * 0.203, top - 0.02), PLANKS if i % 3 else GREY, 0.004, segs=1)
    solid((2.8, 2.84, 0.14), (0, 0, top - 0.07))
    # Parapet de xapa; davant hi ha el pas de l'escala
    for sx in (-1, 1):
        for sy in (-1, 1):
            pole((sx * 1.32, sy * 1.32, H - 0.05), (sx * 1.32, sy * 1.32, top + (2.35 if sy < 0 else 2.05)), 0.05)
            solid((0.12, 0.12, 2.0), (sx * 1.32, sy * 1.32, top + 1.0))
    fence = lambda u: top + 0.98
    clad("n", -1.36, 1.36, 1.37, top - 0.10, fence, (), TIN, 101)
    clad("e", -1.36, 1.36, 1.37, top - 0.10, fence, (), TIN, 102)
    clad("w", -1.36, 1.36, 1.37, top - 0.10, fence, (), TIN, 103)
    clad("s", 0.45, 1.36, 1.37, top - 0.10, fence, (), TIN, 104)
    clad("s", -1.36, -0.45, 1.37, top - 0.10, fence, (), TIN, 105)
    for p, q in (((-1.32, 1.32), (1.32, 1.32)), ((1.32, 1.32), (1.32, -1.32)), ((-1.32, 1.32), (-1.32, -1.32)), ((-1.32, -1.32), (-0.42, -1.32)), ((0.42, -1.32), (1.32, -1.32))):
        beam((*p, top + 0.96), (*q, top + 0.96), 0.09, 0.06)
    for x in (-0.42, 0.42):
        pole((x, -1.34, H), (x, -1.34, top + 1.02), 0.04)
    solid((2.72, 0.10, 1.05), (0, 1.36, top + 0.5))
    for x in (-1.36, 1.36):
        solid((0.10, 2.72, 1.05), (x, 0, top + 0.5))
        solid((0.92, 0.10, 1.05), (x * 0.665, -1.36, top + 0.5))
    beam((-1.45, -1.32, top + 2.34), (1.45, -1.32, top + 2.34), 0.08, 0.09)
    beam((-1.45, 1.32, top + 2.04), (1.45, 1.32, top + 2.04), 0.08, 0.09)
    for x in (-1.32, 1.32):
        beam((x, -1.62, top + 2.32), (x, 1.52, top + 1.955), 0.07, 0.09)
    at = roof(-1.65, 1.65, (-1.72, top + 2.45), (1.62, top + 2.06), 106, purlins=3)
    weights(at, [(-0.8, 0.4, "pedra"), (0.9, 0.55, "totxo")], 3)
    # Escala de mà vertical, separada de les potes
    for x in (-0.24, 0.24):
        pole((x, -1.62, 0.0), (x, -1.52, top + 1.0), 0.034, GREY)
        for z in (1.5, 4.55):
            beam((x, -1.58, z), (x, -1.02 if z > 4 else -1.30, z), 0.05, 0.05, GREY)
    beam((-1.32, -1.31, 1.5), (1.32, -1.31, 1.5), 0.07, 0.08)
    for i in range(16):
        z = 0.3 + i * 0.30
        beam((-0.29, -1.638 + 0.10 * z / 5.7, z), (0.29, -1.638 + 0.10 * z / 5.7, z), 0.035, 0.045, PLANKS, 0.004)
    anchor("climb", (0, -1.65, 0), 180, 0.55, top)
    anchor("npc", (0.4, 0.3, top))
    # Projector i campana d'avís
    pole((1.32, -1.36, top + 1.0), (1.32, -1.58, top + 1.22), 0.022, IRON)
    turn([(0, 0), (0.07, 0.01), (0.14, 0.12), (0.15, 0.20), (0.135, 0.20), (0.06, 0.04), (0, 0.03)], "MAT_KcMetalGrey", (1.32, -1.56, top + 1.24), (pi / 2 + 0.25, 0, 0), 16)
    turn([(0, 0.16), (0.13, 0.16), (0, 0.175)], "MAT_KcLampSodium", (1.32, -1.56, top + 1.24), (pi / 2 + 0.25, 0, 0), 14)
    anchor("light", (1.32, -1.80, top + 1.18))
    pipe([(-0.8, -1.32, top + 2.30), (-0.8, -1.32, top + 2.14)], 0.01, ROPE, segs=5)
    turn([(0, 0.17), (0.04, 0.16), (0.06, 0.08), (0.10, 0.0), (0.085, 0.0), (0.03, 0.10), (0, 0.12)], "MAT_BrassAged", (-0.8, -1.32, top + 1.98), segs=14)


@asset("KC_PuertaChatarra", "Porta de l'arrabal feta de ferralla", "infra", "arrabal", budget=8000)
def puerta_chatarra():
    """Pas lliure d'uns 2,9 m entre les fulles, que queden obertes cap a dins (+Y)."""
    for s in (-1, 1):
        for x in (1.85, 3.35):
            beam((s * x, 0.0, 0), (s * x, 0.0, 4.35 if x < 2 else 3.1), 0.17, 0.17, "MAT_KcSleeper")
        clad("s", min(s * 1.95, s * 3.35), max(s * 1.95, s * 3.35), 0.10, 0.0, lambda u: 3.15 - 0.10 * abs(u), (), TIN, 111 + s)
        for z in (0.5, 1.6, 2.6):
            beam((s * 1.85, 0.03, z), (s * 3.35, 0.03, z), 0.07, 0.10)
        beam((s * 1.9, 0.10, 2.9), (s * 2.0, 1.55, 0.0), 0.11, 0.11, "MAT_KcSleeper")
        solid((1.75, 0.26, 3.0), (s * 2.6, 0, 1.5))
        for k in range(3):
            tyre((s * (2.35 + 0.02 * k), -0.45, 0.10 + k * 0.205), (0, 0, k))
        tyre((s * 3.02, -0.44, 0.10))
        solid((1.35, 0.66, 0.62), (s * 2.7, -0.45, 0.31))
        # Fulla oberta: bastidor, xapes i un capó clavat
        with group((s * 1.72, 0.16, 0.0), (0, 0, s * -0.12)):
            for y in (0.05, 1.60):
                box((0.07, 0.07, 2.75), (0, y, 1.47), RUST, 0.006, segs=1)
            for z in (0.14, 1.45, 2.81):
                box((0.06, 1.58, 0.07), (0, 0.825, z), RUST, 0.006, segs=1)
            bar((0, 0.10, 0.2), (0, 1.55, 1.42), 0.05, 0.03, RUST)
            fc = "e" if s < 0 else "w"
            tin(fc, 0.04, 0.86, 0.055, 0.12, lambda u: 2.80, TIN_RUST, 5)
            tin(fc, 0.80, 1.62, 0.070, 0.10, lambda u: 2.72, TIN_ZINC if s > 0 else TIN_RUST, 6)
            f(fc, 0.8, 0.095, 1.55, 0.95, 0.03, 0.62, PAINT, 0.012)
        for z in (0.45, 1.5, 2.5):
            box((0.12, 0.13, 0.07), (s * 1.775, 0.13, z), STEEL, 0.008, segs=1)
        solid((0.16, 1.62, 2.8), (s * 1.62, 0.97, 1.42), s * -7)
    beam((-2.05, 0, 4.12), (2.05, 0, 4.16), 0.19, 0.22, "MAT_KcSleeper")
    beam((-1.95, 0, 3.42), (1.95, 0, 3.42), 0.12, 0.14, "MAT_KcSleeper")
    solid((3.9, 0.2, 0.95), (0, 0, 3.80))
    clad("s", -1.76, 1.76, 0.07, 3.46, lambda u: 4.04, (), (TIN_RUST, TIN_ZINC), 118)
    signboard("s", 0, 0.10, 3.76, 2.6, 0.46, "EL ARRABAL", GREY)
    anchor("sign", (0, -0.2, 3.76), 0, 2.6, 0.46)
    for s in (-1, 1):
        x = s * 1.85
        beam((x, 0.0, 4.28), (x, -0.62, 4.28), 0.05, 0.06, RUST)
        bulb((x, -0.58, 4.27), 0.22)
    # Filferro d'arç damunt de les ales
    for s in (-1, 1):
        n = 30
        pipe([(s * (1.98 + 1.36 * i / n), 0.03 + 0.11 * cos(i * 1.05), 3.17 - 0.07 * i / n + 0.11 * sin(i * 1.05)) for i in range(n + 1)], 0.005, STEEL, 0.0, 4)


def _fence_frame(seed):
    for x in (-1.0, 1.0):
        pole((x, 0.10, 0), (x, 0.10, 2.25 + 0.1 * (seed % 2)), 0.06)
        beam((x, 0.13, 1.55), (x, 0.95, 0.0), 0.08, 0.08)
    for z in (0.55, 1.65):
        beam((-1.5, 0.045, z), (1.5, 0.045, z), 0.06, 0.09)
    solid((3.0, 0.16, 2.1), (0, 0, 1.05))


@asset("KC_VallaChatarra", "Tanca de xapa, tram de 3 m", "modul", "arrabal", budget=3000)
def valla_chatarra():
    """Mòdul de 3 m sobre X; origen al mig, al pla de la xapa, amb els puntals cap a +Y."""
    _fence_frame(1)
    hs = {}
    rng = Random(4)
    for i in range(4):
        a, b = -1.5 + i * 0.75, -0.75 + i * 0.75
        h = rng.uniform(1.95, 2.35)
        hs[i] = h
        tin("s", a - (0.03 if i else 0), b + (0.03 if i < 3 else 0), 0.02 + 0.016 * (i % 2), 0.0 + rng.uniform(0, 0.03), lambda u, h=h: h, (TIN_RUST, PAINT, TIN_RUST, TIN_ZINC)[i], i)
    f("s", 0.45, 0.046, 0.55, 0.62, 0.03, 0.45, "MAT_SheetRusty", 0.004)
    f("s", -0.95, 0.050, 1.35, 0.95, 0.03, 0.17, GREY, 0.004)
    tyre((-0.55, -0.38, 0.10))
    tyre((-0.52, -0.40, 0.305), (0, 0, 1))
    solid((0.66, 0.66, 0.42), (-0.54, -0.39, 0.21))


@asset("KC_VallaChatarraB", "Tanca de portes de cotxe i palets, tram de 3 m", "modul", "arrabal", budget=3000)
def valla_chatarra_b():
    """Mòdul de 3 m sobre X; mateix origen que `KC_VallaChatarra`."""
    _fence_frame(2)
    # Dos palets drets
    for k, x in enumerate((-1.0, 0.98)):
        for i in range(6):
            f("s", x, 0.075, 0.16 + i * 0.205, 0.98, 0.02, 0.125, PLANKS if (i + k) % 3 else GREY, 0.0)
        for u in (-0.42, 0.0, 0.42):
            f("s", x + u, 0.03, 0.62, 0.09, 0.07, 1.22, GREY, 0.004)
    # Porta de cotxe: planxa bombada i muntants de la finestra
    outline = [(-0.50, 0.12), (0.42, 0.06), (0.52, 0.30), (0.52, 0.86), (-0.52, 0.90), (-0.54, 0.45)]
    rings = [[(x * k, y, 0.48 + (z - 0.48) * k) for x, z in outline] for y, k in ((0.0, 1.0), (-0.045, 1.0), (-0.075, 0.93), (-0.082, 0.6))]
    add(loft(rings, "Porta", PAINT))
    pipe([(-0.48, -0.03, 0.88), (-0.34, -0.03, 1.32), (0.44, -0.03, 1.34), (0.49, -0.03, 0.86)], 0.025, PAINT, 0.06, 7)
    box((0.82, 0.012, 0.44), (0.04, -0.02, 1.10), "MAT_SheetRusty", 0.0, segs=1)
    box((0.14, 0.03, 0.03), (0.34, -0.09, 0.74), "MAT_KcRailSteel", 0.008, segs=1)
    # Capó i planxes del capdamunt
    tin("s", -1.5, -0.42, 0.03, 1.28, lambda u: 2.14 + 0.05 * u, TIN_RUST, 3)
    tin("s", -0.47, 0.55, 0.05, 1.36, lambda u: 2.05, TIN_ZINC, 4)
    tin("s", 0.50, 1.5, 0.03, 1.26, lambda u: 2.22 - 0.06 * u, PAINT, 5)
    f("s", 0.0, 0.068, 1.66, 2.96, 0.03, 0.12, GREY, 0.004)
    pipe([(-1.5 + 3.0 * i / 48, 0.03 + 0.10 * cos(i * 1.05), 2.20 + 0.10 * sin(i * 1.05)) for i in range(49)], 0.005, STEEL, 0.0, 4)


@asset("KC_PasarelaMadera", "Passarel·la de fusta, tram de 3 m", "modul", "arrabal", budget=3000)
def pasarela_madera():
    """Tram de 3 m sobre X, amb el terra a z = 1,20; origen al centre. Enllaça amb `KC_EscaleraMadera`."""
    for x in (-1.2, 1.2):
        for y in (-0.62, 0.62):
            pole((x, y, 0), (x, y, 2.22), 0.055)
            solid((0.12, 0.12, 1.1), (x, y, 0.55))
        beam((x, -0.72, 1.03), (x, 0.72, 1.03), 0.08, 0.11, GREY)
    for y in (-0.52, 0.52):
        beam((-1.5, y, 1.12), (1.5, y, 1.12), 0.08, 0.10)
    beam((-1.2, 0.66, 0.15), (1.2, 0.66, 1.0), 0.04, 0.08, GREY)
    beam((-1.2, -0.66, 1.0), (1.2, -0.66, 0.15), 0.04, 0.08, GREY)
    for i in range(15):
        box((0.188, 1.30 + 0.05 * (i % 3), 0.035), (-1.4 + i * 0.2, 0.01 * (i % 2), 1.183), PLANKS if i % 4 else GREY, 0.004, segs=1)
    for y in (-0.60, 0.60):
        beam((-1.5, y, 2.13), (1.5, y, 2.13), 0.05, 0.07, GREY)
        beam((-1.5, y, 1.68), (1.5, y, 1.68), 0.035, 0.06, GREY)
        solid((3.0, 0.08, 1.0), (0, y, 1.70))
    solid((3.0, 1.36, 0.12), (0, 0, 1.14))


@asset("KC_EscaleraMadera", "Escala de fusta fins a 1,20 m", "modul", "arrabal", budget=3000)
def escalera_madera():
    """Puja cap a +X fins a z = 1,20; origen a la vora de dalt, que toca el cap de `KC_PasarelaMadera`."""
    n, run, rise = 6, 0.28, 0.2
    for i in range(n):
        x = -run * (n - i - 0.5)
        box((run + 0.02, 1.22, 0.04), (x, 0, rise * (i + 1) - 0.02), PLANKS if i % 3 else GREY, 0.006, segs=1)
        solid((run, 1.24, rise * (i + 1)), (x, 0, rise * (i + 1) / 2))
    for y in (-0.55, 0.0, 0.55):
        beam((-run * n + 0.02, y, 0.03), (-0.02, y, 1.02), 0.05, 0.20, GREY)
    for y in (-0.62, 0.62):
        pole((-run * n + 0.14, y, 0), (-run * n + 0.14, y, 1.22), 0.045)
        pole((-0.12, y, 0), (-0.12, y, 2.18), 0.045)
        beam((-run * n + 0.10, y, 1.14), (-0.02, y, 2.13), 0.05, 0.07, GREY)
        beam((-run * n + 0.12, y, 0.66), (-0.10, y, 1.62), 0.035, 0.05, GREY)
    anchor("climb", (-run * n, 0, 0), -90, 1.2, 1.2)


# --- Mercat ----------------------------------------------------------------------

def stall(w, d, zf, zb, seed, cover="tela", mat=CLOTH):
    """Quatre pals i coberta de tela o de xapa, amb el davant a -Y."""
    for x in (-w / 2, w / 2):
        for y, z in ((-d / 2, zf), (d / 2, zb)):
            pole((x, y, 0), (x, y, z - 0.03), 0.045, seed=seed)
            solid((0.10, 0.10, z), (x, y, z / 2))
        beam((x, -d / 2 - (0.34 if cover == "xapa" else 0.12), zf - 0.02 + (0.03 if cover == "xapa" else 0)), (x, d / 2 + 0.1, zb - 0.02), 0.06, 0.07)
    for y, z in ((-d / 2, zf), (d / 2, zb)):
        beam((-w / 2 - 0.12, y, z - 0.10), (w / 2 + 0.12, y, z - 0.10), 0.06, 0.08)
    if cover == "xapa":
        roof(-w / 2 - 0.2, w / 2 + 0.2, (-d / 2 - 0.4, zf + 0.09), (d / 2 + 0.2, zb + 0.045), seed, purlins=3)
        return
    ya, yb, X = -d / 2 - 0.45, d / 2 + 0.15, w / 2 + 0.18
    zat = lambda b: zf + 0.035 + (zb - zf) * ((ya + (yb - ya) * b) + d / 2) / d
    sheet(lambda a, b: (-X + 2 * X * a, ya + (yb - ya) * b, zat(b) - 0.07 * sin(pi * b) * sin(pi * a) - 0.05 * max(0.0, 1 - b * 5) * (1 + sin(a * 14) * 0.4)), 16, 7, 0.006, mat)
    sheet(lambda a, b: (-X + 2 * X * a, ya - 0.012 * sin(a * 44) * b, zat(0) - 0.05 * (1 + sin(a * 14) * 0.4) + 0.004 - 0.20 * b * (0.84 + 0.16 * sin(a * 25))), 30, 1, 0.006, mat)


def hook(x, y, z, drop=0.16):
    """Ganxo de ferro en S."""
    pipe([(x, y, z + 0.035), (x + 0.025, y, z + 0.05), (x + 0.03, y, z), (x, y, z - drop * 0.6), (x - 0.025, y, z - drop), (x + 0.015, y, z - drop - 0.02)], 0.006, STEEL, 0.03, 5, 2)


def ham(x, y, z, size=1.0, mat=MEAT, yaw=0.0):
    """Peça de carn penjada: canya prima, cuixa ampla i asimètrica."""
    prof = ((0.0, 0.022, 0.022), (0.10, 0.030, 0.028), (0.20, 0.055, 0.045), (0.28, 0.084, 0.063), (0.36, 0.106, 0.077), (0.44, 0.115, 0.085), (0.52, 0.102, 0.077), (0.575, 0.072, 0.055), (0.605, 0.03, 0.025))
    rings = [[(x + (cos(yaw) * (rx * cos(a) + rx * 0.35) - sin(yaw) * ry * sin(a)) * size, y + (sin(yaw) * (rx * cos(a) + rx * 0.35) + cos(yaw) * ry * sin(a)) * size, z - t * size)
              for a in [tau * k / 16 for k in range(16)]] for t, rx, ry in prof]
    add(loft(rings, "Carn", mat))


def fish(x, y, z, length, yaw):
    """Peix sencer ajagut."""
    with group((x, y, z), (0, 0, yaw)):
        prof = ((-0.5, 0.012, 0.02), (-0.42, 0.05, 0.05), (-0.25, 0.10, 0.075), (0.0, 0.115, 0.08), (0.25, 0.06, 0.05), (0.38, 0.026, 0.022), (0.5, 0.13, 0.010))
        add(loft([[(t * length, h * length * cos(a), 0.05 * length + min(w, 0.05) * length * sin(a)) for a in [tau * k / 8 for k in range(8)]] for t, h, w in prof], "Peix", FISH))


@asset("KC_PuestoCarne", "Parada de carn i peix amb ganxos", "carrer", "arrabal", budget=8000)
def puesto_carne():
    stall(2.8, 1.7, 2.45, 2.20, 121, "tela", "MAT_KcClothRed")
    table(-1.25, 1.25, -0.72, 0.05, 0.90)
    sheet(lambda a, b: (-1.22 + 2.44 * a, -0.732 - 0.014 * b * (1 + sin(a * 30)), 0.905 - 0.46 * b), 24, 2, 0.005, "MAT_KcClothWhite")
    # Barra de ganxos entre els pals del darrere i peces penjades
    pipe([(-1.45, 0.32, 1.95), (1.45, 0.32, 1.95)], 0.018, STEEL, segs=8)
    for x in (-1.4, 1.4):
        beam((x, -0.90, 1.95), (x, 0.92, 1.95), 0.05, 0.06, GREY)
    for i, (x, s, m) in enumerate(((-1.05, 1.0, MEAT), (-0.68, 1.15, MEAT), (-0.28, 0.85, "MAT_CryptBone"), (0.12, 1.05, MEAT), (0.95, 0.9, MEAT))):
        hook(x, 0.32, 1.935)
        ham(x - 0.02, 0.32, 1.80, s, m if i != 2 else MEAT, i * 0.7)
    hook(0.55, 0.32, 1.935)
    for k in range(5):  # ristra de botifarres
        cushion((0.055, 0.055, 0.16), (0.53 + 0.015 * (k % 2), 0.32, 1.72 - k * 0.145), MEAT, 0.5, (0.12 * (-1) ** k, 0, 0), wrinkle=0.0, n=4)
    # Tallador, ganivets, costelles i safates de peix
    cyl(0.25, 0.11, (-0.85, -0.32, 0.955), "MAT_BarkDead", segs=18, bevel=0.012)
    with group((-0.80, -0.32, 1.055), (0, pi / 2, 0.5)):
        ham(0, 0, 0.22, 0.75)
    with group((-0.98, -0.45, 1.075), (0.5, 0, 0.6)):
        box((0.17, 0.006, 0.09), (0.05, 0, 0.0), STEEL, 0.0, segs=1)
        cyl(0.014, 0.13, (-0.10, 0, 0.02), PLANKS, (0, pi / 2, 0), 8)
    for x in (0.05, 0.75):
        box((0.62, 0.52, 0.02), (x, -0.35, 0.913), TIN_ZINC, 0.0, segs=1)
        for s in (-1, 1):
            box((0.62, 0.015, 0.06), (x, -0.35 + s * 0.255, 0.935), TIN_ZINC, 0.0, segs=1)
            box((0.015, 0.49, 0.06), (x + s * 0.302, -0.35, 0.935), TIN_ZINC, 0.0, segs=1)
    rng = Random(6)
    for x in (0.05, 0.75):
        for i in range(5):
            fish(x - 0.20 + i * 0.10, -0.35 + rng.uniform(-.02, .02), 0.925 + 0.012 * (i % 2), rng.uniform(0.32, 0.42), pi / 2 + rng.uniform(-.15, .15))
    # Romana penjada davant
    pipe([(1.12, -0.86, 2.33), (1.12, -0.86, 1.98)], 0.006, STEEL, segs=5)
    turn([(0, -0.02), (0.085, -0.02), (0.09, 0.0), (0.085, 0.02), (0, 0.02)], "MAT_KcSignWhite", (1.12, -0.86, 1.90), (pi / 2, 0, 0), 16)
    ring(0.09, 0.009, (1.12, -0.86, 1.90), RUST, (pi / 2, 0, 0), 16, 6)
    for k in range(3):
        a = tau * k / 3
        pipe([(1.12, -0.86, 1.81), (1.12 + 0.13 * cos(a), -0.86 + 0.13 * sin(a), 1.53)], 0.004, STEEL, segs=4)
    turn([(0, 0), (0.10, 0.008), (0.145, 0.045), (0.138, 0.045), (0.095, 0.014), (0, 0.007)], TIN_ZINC, (1.12, -0.86, 1.49), segs=16)
    drum(-1.02, 0.62, 0.0, "MAT_KcMetalBlue", 0.62, 0.24, False)
    crate(0.7, 0.6, 0.0, 0.6, 0.4, 0.28, 0.1)
    bulb((0.0, -0.85, 2.31), 0.20)
    anchor("npc", (0.0, 0.62, 0))


@asset("KC_PuestoTelas", "Parada de teles i roba", "carrer", "arrabal", budget=8000)
def puesto_telas():
    stall(3.0, 1.9, 2.5, 2.35, 131, "tela", CLOTH)
    colours = ("MAT_KcClothRed", "MAT_KcTarpOrange", "MAT_KcClothWhite", "MAT_KcTarpGreen", "MAT_FabricBurgundy", "MAT_KcTarpGrey", "MAT_FabricEmerald")
    table(-1.3, 0.75, -0.80, -0.05, 0.80)
    # Rotlles apilats de través i plecs
    for k, count in enumerate((5, 4)):
        for i in range(count):
            x, z = -1.02 + i * 0.185 + k * 0.092, 0.80 + 0.088 + k * 0.16
            m = colours[(i * 2 + k) % 7]
            cyl(0.089, 0.62, (x, -0.42 + 0.02 * (i % 2), z), m, (pi / 2, 0, 0), 14)
            cyl(0.022, 0.70, (x, -0.42 + 0.02 * (i % 2), z), "MAT_Cardboard", (pi / 2, 0, 0), 8)
    for j, x in enumerate((0.15, 0.50)):
        for i in range(5):
            cushion((0.30, 0.42, 0.05), (x + 0.008 * (i % 3), -0.42, 0.823 + i * 0.045), colours[(i * 3 + j) % 7], 0.12, (0, 0, 0.05 * (i % 2)), 0.015, 0.002, 3)
    # Barra del darrere amb draps estesos, i peces de roba al costat
    pipe([(-1.5, 0.93, 2.02), (1.5, 0.93, 2.02)], 0.02, GREY, segs=7)
    for i in range(4):
        x, w, drop = -1.12 + i * 0.75, 0.62, (1.45, 1.2, 1.55, 1.3)[i]
        sheet(lambda a, b, x=x, w=w, drop=drop, i=i: (x + (a - 0.5) * w * (1 - 0.10 * b), 0.897 - 0.03 * b + 0.030 * sin(a * 21 + i) * (0.25 + b), 2.04 - drop * b * (1 + 0.02 * sin(a * 8 + i))), 12, 3, 0.006, colours[(i * 2 + 1) % 7])
        sheet(lambda a, b, x=x, w=w, i=i: (x + (a - 0.5) * w, 0.897 + 0.066 * b, 2.04 + 0.006 - 0.30 * max(0.0, b - 0.5) + 0.004 * sin(a * 21)), 6, 2, 0.006, colours[(i * 2 + 1) % 7])
    beam((1.5, -0.95, 1.80), (1.5, 0.95, 1.80), 0.045, 0.05, GREY)
    for i in range(5):
        shirt(1.5, -0.68 + i * 0.32, 1.775, colours[(i + 2) % 7])
    # Maniquí de modista, cistell i estora
    turn([(0, 0.86), (0.10, 0.86), (0.165, 0.98), (0.12, 1.14), (0.165, 1.32), (0.17, 1.40), (0.055, 1.47), (0.05, 1.54), (0, 1.55)], "MAT_SackCloth", (1.08, -0.72, 0.0), segs=16)
    cyl(0.02, 0.84, (1.08, -0.72, 0.45), GREY, segs=8)
    for k in range(3):
        a = tau * k / 3 + 0.5
        beam((1.08, -0.72, 0.16), (1.08 + 0.22 * cos(a), -0.72 + 0.22 * sin(a), 0.015), 0.035, 0.03, GREY)
    solid((0.36, 0.36, 1.5), (1.08, -0.72, 0.75))
    turn([(0, 0), (0.17, 0), (0.22, 0.28), (0.235, 0.30), (0.20, 0.30), (0.17, 0.22), (0, 0.22)], "MAT_SackCloth", (-1.05, -1.02, 0.0), segs=14)
    cushion((0.29, 0.29, 0.15), (-1.05, -1.02, 0.285), "MAT_KcClothWhite", 0.5, wrinkle=0.03, n=6, seed=2)
    bulb((-0.4, -0.95, 2.36), 0.20)
    anchor("npc", (-0.3, 0.45, 0))


def shirt(x, y, z, mat):
    """Camisa en un penjador, vista de cantó des del davant."""
    pipe([(x, y, z + 0.055), (x + 0.02, y, z + 0.035), (x, y, z - 0.01), (x, y, z - 0.05)], 0.005, STEEL, 0.01, 4, 2)
    outline = ((-0.07, 0.0), (-0.24, -0.09), (-0.33, -0.42), (-0.235, -0.46), (-0.19, -0.24), (-0.20, -0.72), (0.20, -0.72), (0.19, -0.24), (0.235, -0.46), (0.33, -0.42), (0.24, -0.09), (0.07, 0.0))
    add(loft([[(x + u, y + s * (0.018 + 0.03 * min(1.0, -v * 2)), z - 0.045 + v) for u, v in outline] for s in (-1, 1)], "Camisa", mat))


@asset("KC_PuestoChatarra", "Parada de ferralla i eines", "carrer", "arrabal", budget=8000)
def puesto_chatarra():
    stall(3.0, 1.8, 2.42, 2.12, 141, "xapa")
    table(-1.3, 1.3, -0.78, 0.0, 0.84, mat=GREY)
    clad("n", -1.5, 1.5, 0.90, 0.45, lambda u: 1.95, (), (TIN_RUST, TIN_ZINC), 142)
    beam((-1.5, 0.86, 1.25), (1.5, 0.86, 1.25), 0.05, 0.08, GREY)
    # Caixa de peces, engranatges, tubs, ràdio i llaunes
    crate(-1.0, -0.40, 0.84, 0.46, 0.40, 0.17, 0.05, PLANKS)
    rng = Random(8)
    for i in range(9):
        x, y = -1.0 + rng.uniform(-.15, .15), -0.40 + rng.uniform(-.12, .12)
        if i % 3:
            cyl(rng.uniform(.012, .022), rng.uniform(.14, .24), (x, y, 0.93 + i * 0.008), (RUST, STEEL)[i % 2], (pi / 2 + rng.uniform(-.2, .2), 0, rng.uniform(0, 3)), 8)
        else:
            ring(0.05, 0.016, (x, y, 0.93 + i * 0.008), RUST, (rng.uniform(-.3, .3), 0.2, 0), 14, 6)
    for x, y, r, rot, m in ((-0.48, -0.52, 0.15, (0, 0, 0), RUST), (-0.36, -0.22, 0.11, (0, 0, 0.3), STEEL), (-0.47, -0.50, 0.09, (0, 0, 0.5), STEEL)):
        gear(x, y, 0.862 if r != 0.09 else 0.902, r, rot[2], m)
    box((0.42, 0.20, 0.27), (0.16, -0.30, 0.975), "MAT_KcMetalCream", 0.03)
    box((0.22, 0.012, 0.18), (0.10, -0.404, 0.985), "MAT_SackCloth", 0.004, segs=1)
    for z in (0.93, 1.03):
        cyl(0.026, 0.03, (0.30, -0.412, z), DARK, (pi / 2, 0, 0), 12)
    pipe([(0.33, -0.25, 1.10), (0.40, -0.23, 1.50)], 0.004, STEEL, segs=5)
    for i in range(5):
        box((0.035, 0.34, 0.012), (0.56 + i * 0.075, -0.42 + 0.02 * (i % 2), 0.848), STEEL if i % 2 else RUST, 0.003, (0, 0, 0.08 * (-1) ** i), 1)
        ring(0.026, 0.008, (0.56 + i * 0.075 + 0.014 * (-1) ** (i + 1) * -1, -0.60 + 0.02 * (i % 2), 0.849), STEEL if i % 2 else RUST, (0, 0, 0), 8, 4)
    for i, (x, y) in enumerate(((1.02, -0.22), (1.14, -0.30), (1.05, -0.38))):
        turn([(0, 0), (0.045, 0), (0.045, 0.11), (0.04, 0.115), (0.036, 0.10), (0, 0.10)], ("MAT_KcMetalRed", TIN_ZINC, "MAT_KcMetalYellow")[i], (x, y, 0.84), segs=12)
    # Al darrere hi pengen un volant, tapaboques, cadena i fanal
    ring(0.19, 0.015, (-1.0, 0.852, 1.60), DARK, (pi / 2, 0, 0), 20, 6)
    for a in (0.5, 2.6, 4.7):
        pipe([(-1.0, 0.855, 1.60), (-1.0 + 0.19 * cos(a), 0.852, 1.60 + 0.19 * sin(a))], 0.012, STEEL, segs=6)
    cyl(0.045, 0.05, (-1.0, 0.856, 1.60), DARK, (pi / 2, 0, 0), 12)
    for x, z in ((-0.42, 1.62), (0.0, 1.55)):
        turn([(0, 0.055), (0.05, 0.055), (0.07, 0.03), (0.13, 0.045), (0.18, 0.02), (0.185, 0.0), (0, 0.0)], "MAT_KcRailSteel", (x, 0.888, z), (pi / 2, 0, 0), 20)
    for i in range(12):
        ring(0.026, 0.007, (0.42, 0.845, 1.80 - i * 0.042), RUST, (pi / 2, 0, 0) if i % 2 else (pi / 2, 0, pi / 2), 7, 4)
    pipe([(0.42, 0.90, 1.83), (0.42, 0.82, 1.83)], 0.008, STEEL, segs=5)
    pipe([(0.85, 0.90, 1.82), (0.85, 0.80, 1.82), (0.85, 0.80, 1.70)], 0.008, STEEL, segs=5)
    turn([(0, 0), (0.07, 0), (0.075, 0.04), (0.05, 0.06), (0.06, 0.13), (0.05, 0.19), (0.065, 0.20), (0.02, 0.27), (0, 0.27)], "MAT_KcMetalBlue", (0.85, 0.80, 1.44), segs=14)
    # A terra: llanta, pila de pneumàtics, bateria i bidons
    tyre((-1.12, 0.45, 0.10))
    tyre((-1.10, 0.47, 0.305), (0, 0, 1))
    turn([(0, 0.05), (0.06, 0.05), (0.09, 0.02), (0.17, 0.03), (0.20, 0.10), (0.215, 0.10), (0.20, 0.0), (0, 0.0)], RUST, (1.18, -1.02, 0.20), (pi / 2 - 0.25, 0, 0), 18)
    box((0.30, 0.18, 0.21), (0.72, -1.0, 0.105), DARK, 0.012)
    for x in (0.63, 0.81):
        cyl(0.016, 0.03, (x, -1.0, 0.222), STEEL, segs=8)
    drum(1.1, 0.5, 0.0, "MAT_KcMetalOchre", 0.6, 0.23)
    anchor("npc", (0.0, 0.45, 0))
    bulb((0.0, -0.9, 2.30), 0.2)


def gear(x, y, z, r, yaw, mat):
    """Roda dentada plana."""
    n = 14
    pts = []
    for i in range(n):
        for da, k in ((-0.30, 0.86), (-0.18, 1.0), (0.18, 1.0), (0.30, 0.86)):
            a = tau * (i + da) / n + yaw
            pts.append((x + r * k * cos(a), y + r * k * sin(a)))
    add(loft([[(px, py, z + s) for px, py in pts] for s in (-0.018, 0.018)], "Engranatge", mat))
    cyl(r * 0.28, 0.055, (x, y, z), mat, segs=12)


# --- Vida de campament -----------------------------------------------------------

@asset("KC_RecogeAguas", "Recollida d'aigua de pluja amb bidons", "infra", "arrabal", budget=8000)
def recoge_aguas():
    for x in (-1.45, 1.45):
        pole((x, 0.85, 0), (x, 0.85, 2.75), 0.055)
        pole((x, -0.35, 0), (x, -0.35, 2.22), 0.055)
        beam((x, -0.45, 2.17), (x, 0.95, 2.72), 0.07, 0.08)
        beam((x, 0.80, 0.4), (x, -0.32, 1.7), 0.04, 0.07, GREY)
        solid((0.12, 1.35, 2.2), (x, 0.25, 1.1))
    roof(-1.65, 1.65, (-0.60, 2.215), (1.05, 2.86), 151, purlins=3)
    # Canal de llauna i baixants cap als bidons
    prof = [(-0.075, 0.03), (-0.07, -0.03), (-0.035, -0.07), (0.035, -0.07), (0.07, -0.03), (0.075, 0.03), (0.065, 0.03), (0.06, -0.025), (0.03, -0.058), (-0.03, -0.058), (-0.06, -0.025), (-0.065, 0.03)]
    add(loft([[(x, -0.66 + a, z + b) for a, b in prof] for x, z in ((-1.7, 2.14), (1.7, 2.09))], "Canal", TIN_ZINC))
    for x in (-1.45, 0.0, 1.45):
        beam((x, -0.76, 2.03), (x, -0.32, 2.09), 0.03, 0.035, IRON)
    pipe([(1.35, -0.66, 2.06), (1.35, -0.66, 1.80), (0.98, -0.62, 1.55), (0.98, -0.62, 1.22)], 0.04, TIN_ZINC, 0.08, 10)
    # Bidons sobre una tarima, comunicats per baix i amb aixeta
    for y in (-0.86, -0.38):
        beam((-1.35, y, 0.25), (1.35, y, 0.25), 0.10, 0.12, GREY)
        for x in (-1.15, 0.0, 1.15):
            box((0.24, 0.20, 0.19), (x, y, 0.095), "MAT_RuinBrick", 0.012, segs=1)
    for i in range(8):
        box((0.315, 0.72, 0.035), (-1.17 + i * 0.334, -0.62, 0.325), PLANKS if i % 3 else GREY, 0.004, segs=1)
    for x, m, lid in ((-0.98, "MAT_KcMetalBlue", True), (-0.33, PAINT, True), (0.32, "MAT_KcMetalRed", True), (0.98, "MAT_KcMetalBlue", False)):
        drum(x, -0.62, 0.342, m, lid=lid)
    pipe([(-0.98, -0.90, 0.46), (-0.98, -0.955, 0.46), (0.98, -0.955, 0.46), (0.98, -0.90, 0.46)], 0.018, STEEL, 0.02, 8)
    for x in (-0.33, 0.32):
        pipe([(x, -0.955, 0.46), (x, -0.90, 0.46)], 0.018, STEEL, segs=7)
    pipe([(0.0, -0.95, 0.46), (0.0, -1.08, 0.46), (0.0, -1.11, 0.40)], 0.016, "MAT_BrassAged", 0.03, 8)
    box((0.07, 0.012, 0.014), (0.0, -1.04, 0.50), "MAT_BrassAged", 0.004, segs=1)
    cyl(0.008, 0.04, (0, -1.04, 0.48), "MAT_BrassAged", segs=6)
    turn([(0, 0), (0.12, 0), (0.155, 0.27), (0.165, 0.275), (0.145, 0.275), (0.115, 0.02), (0, 0.02)], TIN_ZINC, (0.0, -1.14, 0.0), segs=16)
    pipe([(-0.15, -1.14, 0.26), (-0.10, -1.17, 0.10 + 0.24), (0.10, -1.17, 0.34), (0.15, -1.14, 0.26)], 0.005, STEEL, 0.05, 5)
    solid((2.75, 0.80, 1.25), (0, -0.62, 0.62))
    # Escaleta d'estris a sota la coberta
    crate(-0.7, 0.45, 0, 0.55, 0.4, 0.3, 0.15)
    turn([(0, 0), (0.15, 0), (0.19, 0.02), (0.22, 0.20), (0.21, 0.20), (0.17, 0.03), (0, 0.02)], TIN_ZINC, (0.35, 0.5, 0), segs=16)
    anchor("npc", (0, -1.7, 0), 0)


@asset("KC_Letrina", "Latrina de fusta", "carrer", "arrabal", budget=3000)
def letrina():
    k = 0.13
    core(-0.56, 0.56, -0.56, 0.56, 2.10, 1.95)
    slope = lambda u: 2.22 - (u + 0.63) * k - 0.03
    boards("s", -0.62, 0.62, 0.63, 0.06, lambda u: 2.20, [(0.0, 1.0, 0.72, 1.90)], GREY, 161, r=0.0)
    boards("n", -0.62, 0.62, 0.63, 0.06, lambda u: 2.04, (), GREY, 162, r=0.0)
    boards("e", -0.62, 0.62, 0.63, 0.06, slope, (), PLANKS, 163, r=0.0)
    boards("w", -0.62, 0.62, 0.63, 0.06, slope, (), GREY, 164, r=0.0)
    for x in (-0.6, 0.6):
        for y in (-0.6, 0.6):
            beam((x, y, 0), (x, y, 2.14 if y < 0 else 2.0), 0.10, 0.10)
    for x in (-0.60, 0.60):
        beam((x, -0.92, 2.145), (x, 0.76, 1.93), 0.07, 0.09)
    leaf("s", 0.0, 0.585, 0.09, 0.70, 1.84, JOINERY, "taulons")
    # Respirall tallat a la porta, com una lluna plena
    cyl(0.055, 0.012, (0, -0.655, 1.66), DARK, (pi / 2, 0, 0), 14)
    f("s", 0, 0.70, 0.04, 0.9, 0.24, 0.08, GREY, 0.01)
    roof(-0.85, 0.85, (-0.98, 2.27), (0.82, 2.04), 165, purlins=2)
    cyl(0.055, 2.55, (0.42, 0.72, 1.275), "MAT_KcMetalGrey", segs=10)
    turn([(0, 0), (0.09, 0), (0.02, 0.07), (0, 0.07)], TIN_RUST, (0.42, 0.72, 2.54), segs=10)
    f("n", 0.42, 0.70, 1.5, 0.16, 0.10, 0.03, IRON, 0.0)
    drum(0.92, -0.35, 0.0, "MAT_KcMetalBlue", 0.55, 0.21, False)
    solid((1.32, 1.32, 2.1), (0, 0, 1.05))
    anchor("door", (0, -0.68, 0.08), 0, 0.70, 1.84)


@asset("KC_CasetaGenerador", "Caseta del generador", "infra", "arrabal", budget=8000)
def caseta_generador():
    """Oberta pel davant; el generador és a la vista."""
    x0, x1, y0, y1, zf, zb = -1.35, 1.35, -0.95, 0.95, 2.25, 1.95
    k = (zf - zb) / (y1 - y0)
    clad("n", x0, x1, y1, 0.05, lambda u: zb - 0.03, (), TIN, 171)
    for fc in ("e", "w"):
        clad(fc, y0, y1, x1, 0.05, lambda u: zf - (u - y0) * k - 0.03, (), TIN, 172)
    for x in (x0 + 0.03, x1 - 0.03):
        for y, z in ((y0 + 0.03, zf), (y1 - 0.07, zb)):
            pole((x, y, 0), (x, y, z - 0.02), 0.05)
    beam((x0, y0 + 0.03, zf - 0.06), (x1, y0 + 0.03, zf - 0.06), 0.08, 0.10)
    beam((x0, y1 - 0.07, zb - 0.06), (x1, y1 - 0.07, zb - 0.06), 0.08, 0.10)
    at = roof(x0 - 0.25, x1 + 0.25, (y0 - 0.45, zf + 0.45 * k + 0.05), (y1 + 0.22, zb - 0.22 * k + 0.05), 174, purlins=3)
    weights(at, [(-0.7, 0.4, "pedra"), (0.8, 0.5, "totxo")], 4)
    solid((2.7, 0.12, 2.0), (0, y1, 1.0))
    for x in (x0, x1):
        solid((0.12, 1.9, 2.0), (x, 0, 1.0))
    box((2.3, 1.45, 0.14), (0, 0.05, 0.06), "MAT_KcConcreteStained", 0.02, segs=1)
    # Grup electrogen: bancada, motor amb aletes, alternador, dipòsit i tub d'escapament
    for y in (-0.18, 0.34):
        beam((-0.85, y, 0.19), (0.75, y, 0.19), 0.08, 0.12, RUST)
    box((0.62, 0.42, 0.40), (-0.42, 0.08, 0.45), "MAT_KcMetalGreen", 0.025)
    for i in range(6):
        box((0.36, 0.38, 0.016), (-0.42, 0.08, 0.68 + i * 0.038), IRON, 0.003, segs=1)
    box((0.26, 0.28, 0.24), (-0.42, 0.08, 0.77), IRON, 0.012)
    cyl(0.22, 0.60, (0.27, 0.08, 0.48), PAINT, (0, pi / 2, 0), 20, 0.015)
    for i in range(8):
        a = tau * i / 8
        box((0.44, 0.018, 0.03), (0.27, 0.08 + 0.222 * cos(a), 0.48 + 0.222 * sin(a)), PAINT, 0.0, (a, 0, 0), 1)
    cyl(0.10, 0.07, (0.60, 0.08, 0.48), IRON, (0, pi / 2, 0), 16)
    cyl(0.27, 0.06, (-0.78, 0.08, 0.47), IRON, (0, pi / 2, 0), 20, 0.008)
    cyl(0.06, 0.05, (-0.83, 0.08, 0.47), STEEL, (0, pi / 2, 0), 12)
    box((0.22, 0.12, 0.26), (0.30, 0.05, 0.80), "MAT_KcMetalGrey", 0.012)
    for x, m in ((0.25, "MAT_KcSignWhite"), (0.35, "MAT_KcSignalRed")):
        cyl(0.026, 0.014, (x, -0.015, 0.85), m, (pi / 2, 0, 0), 12)
    pipe([(-0.42, 0.24, 0.72), (-0.42, 0.50, 0.72), (-0.42, 0.50, 1.55), (-0.42, 0.98, 1.72), (-0.42, 1.12, 1.72), (-0.42, 1.12, 2.55)], 0.035, RUST, 0.08, 9)
    cyl(0.075, 0.42, (-0.42, 0.50, 1.15), RUST, segs=12, bevel=0.015)
    anchor("smoke", (-0.42, 1.12, 2.6))
    cyl(0.15, 0.50, (0.85, 0.72, 1.42), "MAT_KcMetalRed", (0, pi / 2, 0), 16, 0.02)
    for x in (0.70, 1.0):
        beam((x, 0.96, 1.24), (x, 0.52, 1.24), 0.05, 0.05, GREY)
        beam((x, 0.95, 0.95), (x, 0.56, 1.22), 0.04, 0.04, GREY)
    pipe([(0.80, 0.66, 1.28), (0.72, 0.52, 0.90), (0.0, 0.40, 0.80), (-0.28, 0.20, 0.72)], 0.010, DARK, 0.10, 6)
    solid((1.7, 0.62, 0.95), (-0.08, 0.10, 0.55))
    drum(1.0, -0.40, 0.0, "MAT_KcMetalOchre")
    solid((0.60, 0.60, 0.88), (1.0, -0.40, 0.44))
    # Quadre a la paret de l'oest i cable cap al pal
    box((0.09, 0.34, 0.44), (-1.275, -0.25, 1.45), "MAT_KcMetalGrey", 0.012)
    box((0.03, 0.05, 0.13), (-1.22, -0.25, 1.48), "MAT_KcSignalRed", 0.006, segs=1)
    pipe([(0.30, 0.06, 0.92), (0.30, 0.02, 1.10), (-0.2, -0.28, 0.16), (-1.24, -0.25, 0.20), (-1.25, -0.25, 1.24)], 0.013, DARK, 0.08, 6)
    pole((-1.62, 0.85, 0), (-1.62, 0.85, 3.5), 0.06)
    beam((-1.95, 0.85, 3.30), (-1.29, 0.85, 3.30), 0.07, 0.08)
    for x in (-1.88, -1.36):
        turn([(0, 0), (0.035, 0), (0.05, 0.03), (0.03, 0.05), (0.045, 0.08), (0.02, 0.11), (0, 0.11)], "MAT_KcSignWhite", (x, 0.85, 3.335), segs=10)
    pipe([(-1.28, -0.25, 1.66), (-1.40, -0.20, 1.80), (-1.53, 0.80, 1.95), (-1.54, 0.80, 3.0), (-1.38, 0.82, 3.38)], 0.012, DARK, 0.08, 6)
    solid((0.14, 0.14, 3.4), (-1.62, 0.85, 1.7))
    bulb((0.0, -0.92, 2.15), 0.18)


@asset("KC_HornoComun", "Forn i foc comú de cuina", "carrer", "arrabal", budget=8000)
def horno_comun():
    # Bancada de runa i forn de fang amb boca, i una llar al costat amb olla
    body(-1.75, 1.35, -0.55, 0.85, 0.78, t=0.3, mat="MAT_KcRubblework", bevel=0.03)
    box((3.22, 1.52, 0.08), (-0.2, 0.15, 0.80), "MAT_KcLimestone", 0.02, segs=1)
    cx, cy, r, z0 = -0.85, 0.15, 0.72, 0.84
    dome = [(r, 0.0), (r * 1.0, 0.16), (r * 0.93, 0.34), (r * 0.76, 0.53), (r * 0.5, 0.67), (r * 0.22, 0.74), (0, 0.755)]
    turn(dome, "MAT_KcAdobe", (cx, cy, z0 - 0.01), segs=26, angle=60)
    # Boca: arc de totxos i fosca de dins
    for i in range(9):
        a = pi * (i + 0.5) / 9
        box((0.10, 0.26, 0.085), (cx + 0.265 * cos(a), cy - r + 0.02, z0 + 0.10 + 0.265 * sin(a)), "MAT_RuinBrick", 0.008, (0, pi / 2 - a, 0), 1)
    for s in (-1, 1):
        box((0.085, 0.26, 0.11), (cx + s * 0.265, cy - r + 0.02, z0 + 0.052), "MAT_RuinBrick", 0.008, segs=1)
    add(loft([[(cx + 0.222 * cos(a), y, z0 + 0.10 + 0.222 * sin(a)) for a in [pi * k / 12 for k in range(13)]] + [(cx - 0.222, y, z0 + 0.004), (cx + 0.222, y, z0 + 0.004)] for y in (cy - r - 0.045, cy - 0.3)], "Boca", DARK))
    for i in range(7):
        add(chunk(Random(i), (0.09, 0.07, 0.05), "MAT_Ember", (cx - 0.14 + 0.045 * i, cy - r - 0.055 + 0.01 * (i % 3), z0 + 0.03)))
    stovepipe(cx, cy + 0.32, z0 + 0.55, z0 + 2.15, 0.085)
    # Llar oberta: graella sobre totxos, brases, olla i cullerot
    for s in (-1, 1):
        for k in range(3):
            box((0.13, 0.62, 0.075), (0.72 + s * 0.40, 0.10, z0 + 0.034 + k * 0.077), "MAT_RuinBrick", 0.008, (0, 0, 0.03 * (-1) ** k), 1)
    for i in range(9):
        cyl(0.008, 0.90, (0.72, -0.16 + i * 0.065, z0 + 0.238), IRON, (0, pi / 2, 0), 6)
    rng = Random(12)
    for i in range(12):
        add(chunk(rng, (0.11, 0.09, 0.07), "MAT_Ember" if i % 3 else "MAT_Dust", (0.72 + rng.uniform(-.24, .24), 0.10 + rng.uniform(-.2, .2), z0 + 0.03)))
    turn([(0, 0), (0.15, 0.0), (0.20, 0.05), (0.21, 0.24), (0.225, 0.26), (0.20, 0.26), (0.19, 0.20), (0, 0.20)], IRON, (0.60, 0.12, z0 + 0.246), segs=20)
    for s in (-1, 1):
        ring(0.035, 0.008, (0.60 + s * 0.235, 0.12, z0 + 0.43), IRON, (pi / 2, 0, 0), 12, 6)
    pipe([(0.64, 0.14, z0 + 0.42), (0.74, 0.18, z0 + 0.72)], 0.011, PLANKS, segs=6)
    turn([(0, 0), (0.09, 0.0), (0.105, 0.03), (0.10, 0.13), (0.03, 0.16), (0.028, 0.18), (0, 0.18)], "MAT_KcMetalBlue", (0.98, 0.15, z0 + 0.246), segs=16)
    pipe([(1.07, 0.15, z0 + 0.32), (1.15, 0.15, z0 + 0.40)], 0.013, "MAT_KcMetalBlue", segs=6)
    # Coberta de xapa sobre quatre pals, pala de forner, llenya i seients
    for x in (-1.95, 1.55):
        pole((x, -0.75, 0), (x, -0.75, 2.62), 0.055)
        pole((x, 1.02, 0), (x, 1.02, 2.30), 0.055)
        beam((x, -0.85, 2.60), (x, 1.12, 2.24), 0.07, 0.08)
        for y in (-0.75, 1.02):
            solid((0.12, 0.12, 2.3), (x, y, 1.15))
    at = roof(-2.2, 1.8, (-1.10, 2.76), (1.28, 2.32), 181, purlins=3)
    weights(at, [(0.9, 0.4, "pedra"), (-1.6, 0.6, "totxo")], 9)
    pole((1.42, -0.62, 0.02), (1.50, -0.70, 1.75), 0.016, GREY)
    box((0.26, 0.02, 0.34), (1.505, -0.705, 1.88), PLANKS, 0.008, (0.05, 0, 0), 1)
    for i in range(12):
        cyl(0.062, 0.42, (-1.62 + (i % 6) * 0.13 + 0.065 * (i // 6), -0.78, 0.064 + (i // 6) * 0.11), "MAT_BarkDead", (pi / 2, 0, 0), 7)
    for x, y in ((-0.25, -1.75), (0.95, -1.7)):
        cyl(0.21, 0.40, (x, y, 0.20), "MAT_BarkDead", segs=12, bevel=0.015)
        solid((0.4, 0.4, 0.4), (x, y, 0.2))
    anchor("light", (cx, -0.95, 1.05))
    anchor("light", (0.72, 0.10, 1.35))
    anchor("npc", (0.6, -1.0, 0), 180)


@asset("KC_Tendedero", "Estenedor entre pals", "carrer", "arrabal", prop=True, budget=3000)
def tendedero():
    for x in (-2.1, 2.1):
        pole((x, 0, 0), (x * 1.02, 0, 2.25), 0.05)
        beam((x * 1.015, -0.42, 2.08), (x * 1.015, 0.42, 2.08), 0.06, 0.07, GREY)
        add(chunk(Random(int(x * 3)), (0.34, 0.30, 0.16), "MAT_KcLimestoneDark", (x, 0.02, 0.06)))
        solid((0.14, 0.14, 2.1), (x, 0, 1.05))
    sag = lambda x: 2.10 - 0.16 * (1 - (x / 2.14) ** 2)
    for y in (-0.36, 0.36):
        pipe([(x, y, sag(x)) for x in (-2.14, -1.4, -0.7, 0, 0.7, 1.4, 2.14)], 0.005, ROPE, 0.0, 4)
    for x, y, w, drop, mat, seed in ((-1.42, -0.36, 0.95, 1.15, "MAT_KcClothWhite", 1), (1.15, -0.36, 1.15, 1.25, CLOTH, 2), (-0.25, 0.36, 0.9, 1.05, "MAT_KcClothRed", 3), (1.35, 0.36, 0.5, 0.65, "MAT_KcClothWhite", 4)):
        sheet(lambda a, b, x=x, y=y, w=w, drop=drop, s=seed: (x + (a - 0.5) * w * (1 - 0.05 * b), y - 0.012 - 0.01 * b + 0.022 * sin(a * 15 + s) * b, sag(x + (a - 0.5) * w) + 0.008 - drop * b * (1 + 0.02 * sin(a * 9 + s))), 12, 4, 0.005, mat)
        for u in (-0.40, 0.40):
            box((0.014, 0.034, 0.075), (x + u * w, y - 0.008, sag(x + u * w) + 0.0), PLANKS, 0.0, segs=1)
    for i, x in enumerate((-0.48, 0.10)):
        shirt_front(x, -0.36, sag(x) + 0.004, ("MAT_FabricEmerald", "MAT_SackCloth")[i])
    turn([(0, 0), (0.18, 0), (0.24, 0.26), (0.25, 0.27), (0.22, 0.27), (0.18, 0.18), (0, 0.18)], "MAT_SackCloth", (-0.5, -0.75, 0), segs=14)
    cushion((0.31, 0.31, 0.15), (-0.5, -0.75, 0.25), "MAT_KcClothWhite", 0.5, wrinkle=0.03, n=5, seed=6)


def shirt_front(x, y, z, mat):
    """Camisa estesa, pinçada per les espatlles."""
    outline = ((-0.19, 0.005), (-0.08, 0.0), (0.0, -0.05), (0.08, 0.0), (0.19, 0.005), (0.25, -0.10), (0.29, -0.40), (0.215, -0.42), (0.18, -0.20), (0.195, -0.68), (0.0, -0.70), (-0.20, -0.67), (-0.18, -0.20), (-0.225, -0.43), (-0.30, -0.40), (-0.25, -0.10))
    add(loft([[(x + u, y + s * 0.009 + 0.02 * v, z + v) for u, v in outline] for s in (-1, 1)], "Samarreta", mat))
    for u in (-0.14, 0.14):
        box((0.014, 0.034, 0.075), (x + u, y, z), PLANKS, 0.0, segs=1)
