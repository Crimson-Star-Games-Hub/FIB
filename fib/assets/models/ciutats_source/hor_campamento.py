"""Segona Gran Horda, el campament: lones, cuir, foc i el que calgui per a una nit o per a un hivern."""
import kit_arrabal_mercado as M
from kit_rural import ring_solid

from hor_parts import *  # noqa: F401,F403
from hor_parts import A

TARP = "MAT_KcTarpGrey"
WATER = "MAT_KcGlassWaterMurky"


def deg(a):
    return a * 180.0 / pi


def patch(surf, u0, u1, v0, v1, mat, off=0.02, seed=0, nu=5, nv=4):
    """Pedaç cosit sobre una superfície `surf(u, v, off)`."""
    def fn(u, v):
        w = 0.06 * noise.noise(Vector((u * 3, v * 3, seed)))
        return surf(u0 + (u1 - u0) * (u + w), v0 + (v1 - v0) * (v - w), off)
    return sheet(fn, nu, nv, 0.014, mat, 70.0)


@asset("HOR_Yurta", "Iurta de lones i pells", "edifici", "horda", budget=24000)
def yurta():
    """Iurta de 6 m de diàmetre i 3,7 m d'alt, buida per dins; porta al sud d'1 × 2 m sempre oberta."""
    rng = Random(12)
    R, H = 3.0, 2.02
    gap = 0.205                          # mig angle de la porta
    a0, a1 = -pi / 2 + gap, 3 * pi / 2 - gap

    def wall(u, v, off=0.0):
        a = a0 + (a1 - a0) * u
        r = R + off + 0.05 * sin(pi * v) + 0.035 * sin(a * 24) * (0.3 + v * 0.7) * (1 - v * 0.6) + 0.06 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, v * 2)))
        return Vector((r * cos(a), r * sin(a), -0.03 + (H + 0.05) * v))
    n = 9
    mats = (HIDE_PALE, TARP, HIDE, HIDE_PALE, RED, HIDE_PALE, HIDE, TARP, HIDE_PALE)
    for i in range(n):       # peces de lona i cuir que s'encavalquen
        lap = 0.012
        sheet(lambda u, v, i=i: wall(max(0.0, min(1.0, (i - lap * 6 * (i > 0) + (1 + 0.07) * u) / n)), v, 0.018 * (i % 2)), 9, 4, 0.03, mats[i], 60.0)
    sheet(lambda u, v: wall(u, 0.0 + v * (0.15 + 0.07 * noise.noise(Vector((u * 40, 0.3, 0))) + 0.05 * sin(u * 71)), 0.062 - 0.02 * v), 66, 1, 0.012, "MAT_KcEarth", 60.0)      # fang de baix
    for u0, u1, v0, v1, m in ((0.30, 0.36, 0.35, 0.70, RED), (0.62, 0.67, 0.20, 0.55, TARP), (0.08, 0.12, 0.40, 0.75, HIDE), (0.86, 0.90, 0.3, 0.6, PURPLE)):
        patch(wall, u0, u1, v0, v1, m, 0.045, int(u0 * 50))
    # Gelosia de fustes per dins
    for i in range(30):
        for d in (-1, 1):
            u = (i + 0.5) / 30
            p0, p1 = wall(u, 0.03, -0.10 - 0.02 * (d > 0)), wall(max(0.002, min(0.998, u + d * 0.055)), 0.97, -0.10 - 0.02 * (d > 0))
            add(bar3(p0, p1, 0.018, 0.034, PLANKS, 0.0))
    # Sostre: corona, bigues i faldons de pell
    crown = 3.42

    def top_(a, t, off=0.0, sag=0.10):
        r = 3.16 - (3.16 - 0.46) * t
        s = sag * sin(pi * t) * abs(sin(a * 7)) ** 0.8
        return Vector((r * cos(a), r * sin(a), H - 0.10 + (crown - H + 0.12) * t - s + off + 0.26 * max(0.0, -sin(a)) ** 24 * (1 - t)))
    for i in range(14):
        a = tau * i / 14
        A.pole((2.93 * cos(a), 2.93 * sin(a), H - 0.05), (0.44 * cos(a), 0.44 * sin(a), crown - 0.05), 0.035, SLEEPER, i)
    rmats = (HIDE, HIDE_PALE, TARP, HIDE_PALE, HIDE, RED, HIDE_PALE)
    for k, (t0, t1, m0) in enumerate(((0.52, 1.0, 3), (0.0, 0.60, 0))):
        for i in range(7):
            b0, b1 = tau * i / 7 + 0.15 * k - 0.04, tau * (i + 1) / 7 + 0.15 * k + 0.04

            def fn(u, v, b0=b0, b1=b1, t0=t0, t1=t1, i=i, k=k):
                e = 0.05 * noise.noise(Vector((u * 4, i * 3.1, k))) if v == 0 else 0.0
                return top_(b0 + (b1 - b0) * u, t0 + e + (t1 - t0 - e) * v, 0.05 + 0.016 * (i % 2) + (0.03 if k == 0 else 0.0))
            sheet(fn, 8, 5, 0.026, rmats[(i + m0) % 7], 60.0)
    A.tyre((0, 0, crown + 0.04), (0.02, 0.03, 0), 0.56, 0.20)
    for i in range(7):       # banyes que tanquen el forat del fum
        a = tau * i / 7 + 0.2
        horn((0.46 * cos(a), 0.46 * sin(a), crown + 0.08), (0.26 * cos(a), 0.26 * sin(a), crown + 1.05), 0.075, (0.22 * cos(a), 0.22 * sin(a), 0), BONE, 6)
    # Cordes: cinturons, trava del sostre i pesos
    for v, o in ((0.28, 0.075), (0.62, 0.085), (0.93, 0.07)):
        pipe([wall(i / 44, v, o) for i in range(45)], 0.016, ROPE, 0.0, 5)
    for i in range(9):
        a = tau * i / 9 + 0.25
        if abs((a + pi / 2 + pi) % tau - pi) < 0.3:
            continue
        pipe([top_(a, t, 0.11, 0.0) for t in (0.95, 0.6, 0.3, 0.02)] + [Vector((3.22 * cos(a), 3.22 * sin(a), 1.35))], 0.015, ROPE, 0.08, 5, 2)
        p = Vector((3.22 * cos(a), 3.22 * sin(a), 1.25))
        if i % 3 == 0:
            A.tyre(p, (pi / 2, 0, a + pi / 2), 0.27, 0.16)
        else:
            add(chunk(rng, (0.24, 0.20, 0.26), "MAT_KcStoneGranite", p, rough=0.05))
    # Pells sobre el sostre
    for a, t, s in ((0.35, 0.32, 1.25), (2.5, 0.36, 1.35), (4.05, 0.30, 1.15)):
        def lay(x, y, z, a=a, t=t):
            return top_(a + x / 1.9, t + z / 3.0, 0.115 + max(0, y) * 0.3)
        pelt((0, 0, 0), (0, 0, 0), s, s * 1.15, (HIDE_DARK, HIDE_DARK, HIDE)[int(a) % 3], int(a * 9), 0.03, lay, 0)
    # Portalada: ullals, crani i lona recollida
    for q in (-1, 1):
        A.beam((q * 0.62, -3.02, 0), (q * 0.60, -3.04, 2.22), 0.13, 0.15, SLEEPER)
        horn((q * 0.80, -3.16, -0.05), (q * 0.30, -3.30, 2.75), 0.115, (q * 0.42, -0.10, 0), BONE, 10)
        lash((q * 0.93, -3.20, 1.35), (0, 0, 1), 0.10, 0.12, ROPE)
        A.beam((q * 0.62, -3.05, 1.35), (q * 0.93, -3.18, 1.35), 0.05, 0.05, SLEEPER)
    A.beam((-0.82, -3.04, 2.16), (0.82, -3.04, 2.20), 0.13, 0.15, SLEEPER)
    bull_skull((0, -3.22, 2.72), 1.05, 0.0, paint=RED, tilt=0.12)
    A.beam((0, -3.04, 2.15), (0, -3.12, 2.80), 0.08, 0.08, SLEEPER)
    hang([(0.50, -3.10, 2.12), (0.62, -3.13, 2.12), (0.76, -3.10, 2.12)], 1.85, RED, folds=2, deep=0.05, seed=4, torn=0.12, flare=0.0)
    lash((0.63, -3.13, 1.15), (0, 0, 1), 0.10, 0.08, ROPE)
    sheet(lambda u, v: ((u - 0.5) * 1.15, -3.95 + 1.6 * v, 0.018 + 0.02 * noise.noise(Vector((u * 4, v * 4, 0)))), 6, 7, 0.02, CAPE)
    for i in range(11):      # estaques esmolades que surten de sota la lona
        a = -pi / 2 + 0.62 + (tau - 1.24) * i / 10
        c, s_ = cos(a), sin(a)
        spike((2.98 * c, 2.98 * s_, -0.05), (3.72 * c, 3.72 * s_, 1.0 + 0.25 * (i % 3)), 0.055, SLEEPER if i % 3 else PLANKS, 0.35)
    # Interior: foc, jaç, baül, estores i un gat de cotxe que fa de taula
    sheet(lambda u, v: ((0.15 + 2.62 * v) * cos(u * tau), (0.15 + 2.62 * v) * sin(u * tau), 0.012 + 0.012 * noise.noise(Vector((u * 9, v * 4, 0)))), 26, 4, 0.012, "MAT_KcThatch")
    rock_heap(rng, [(0.62 * cos(t), 0.62 * sin(t), 0) for t in [tau * i / 9 for i in range(9)]], ("MAT_KcStoneGranite", ASH), (0.20, 0.30))
    fire_bowl(0, 0, -0.01, 0.48, 0.65, 3)
    for i in range(3):
        a = tau * i / 3 + 0.4
        bar((0.75 * cos(a), 0.75 * sin(a), 0.0), (0.03 * cos(a), 0.03 * sin(a), 1.75), 0.03, 0.03, RUST, 0)
    chain((0, 0, 1.74), (0, 0, 1.27), 0.0, 0.07)
    turn([(0, 0), (0.12, 0.02), (0.20, 0.12), (0.19, 0.24), (0.21, 0.26), (0.18, 0.26), (0.17, 0.14), (0, 0.10)], CAST, (0, 0, 0.92), segs=12)
    pipe([(-0.19, 0, 1.16), (-0.10, 0, 1.30), (0.10, 0, 1.30), (0.19, 0, 1.16)], 0.010, IRON, 0.08, 5, 2)
    with group((1.55, 1.25, 0), (0, 0, 0.88)):       # jaç
        box((1.05, 2.05, 0.24), (0, 0, 0.13), SLEEPER, 0.02)
        cushion((1.0, 1.95, 0.18), (0, 0, 0.32), HIDE_PALE, 0.25, r=0.06, wrinkle=0.02, n=6, seed=2)
        cushion((0.70, 0.36, 0.16), (0, 0.72, 0.46), PURPLE, 0.35, r=0.05, wrinkle=0.01, n=6, seed=3)
        sheet(lambda u, v: ((u - 0.5) * 1.22, -1.05 + 1.45 * v, 0.435 + 0.02 * noise.noise(Vector((u * 5, v * 5, 4))) - 0.22 * max(0.0, abs(2 * u - 1) - 0.82) * 5 * 0.4), 10, 8, 0.03, HIDE, 70.0)
    solid((1.1, 2.1, 0.45), (1.55, 1.25, 0.22), deg(0.88))
    M.crate(-1.85, 1.05, 0.017, 0.95, 0.52, 0.50, 0.75, RED)
    helmet((-1.90, 1.10, 0.36), 1, RAIL, (0, 0, 0.4), 1.1)
    solid((0.95, 0.55, 0.5), (-1.85, 1.05, 0.25), deg(0.75))
    for i, (x, y) in enumerate(((-1.35, -0.55), (1.35, -0.60), (-0.4, 1.35))):
        cushion((0.62, 0.55, 0.17), (x, y, 0.09), (CAPE, HIDE, PURPLE)[i], 0.3, (0, 0, i), r=0.06, wrinkle=0.015, n=5, seed=i)
    for i, x in enumerate((-0.35, -0.12, 0.14)):
        bar((x, 2.62, 0.0), (x + 0.05, 2.78, 1.95), 0.03, 0.03, PLANKS, 0)
        spike((x + 0.05, 2.78, 1.90), (x + 0.06, 2.80, 2.12), 0.035, RAIL, 0.6, 5)
    # Parets: caixes al voltant, amb la porta lliure
    m = 13
    for i in range(m):
        a = a0 + (a1 - a0) * (i + 0.5) / m
        w = 2 * R * sin((a1 - a0) / m / 2) + 0.05
        solid((0.16, w, 2.0), (R * cos(a) * 1.0, R * sin(a), 1.0), deg(a))
    solid((1.2, 1.2, 0.5), (0, 0, 0.25))
    for q in (-1, 1):
        solid((0.22, 0.35, 2.1), (q * 0.78, -3.10, 1.05))
    anchor("door", (0, -3.05, 0), 0, 1.0, 2.05)
    anchor("npc", (-1.35, -0.55, 0.05), 110)


@asset("HOR_HogueraBidon", "Foguera en bidó gran", "carrer", "horda", budget=14000)
def hoguera():
    """Dipòsit tallat d'1,5 m de diàmetre ple de foc, amb rotllana de seients de 5 m."""
    rng = Random(5)
    ash_bed(0, 0, 1.75, 0.09, ASH, 3)
    r = 0.74

    def shell(u, v):
        a = u * tau
        t = 1.12 + 0.16 * sin(a * 2 + 0.6) + 0.07 * sin(a * 7)
        k = 1 + 0.03 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, v * 3))) + 0.10 * max(0.0, v - 0.75)
        return Vector((r * k * cos(a), r * k * sin(a), 0.16 + t * v))
    vents = []
    for row in range(6):     # reixat de planxes amb boques de foc tallades
        for i in range(24):
            if row in (1, 2) and i % 4 == 1:
                vents.append((i, row)) if row == 1 else None
                continue
            sheet(lambda u, v, i=i, row=row: shell((i + u) / 24, (row + v) / 6), 1, 1, 0.03, SHEET if (i // 5) % 5 == 3 and row > 2 else "MAT_CarRust", 40.0)
    for z in (0.18, 0.80):
        ring(r + 0.02, 0.028, (0, 0, z), RUST, a=24, b=5)
    for i, _ in vents:
        a = (i + 0.5) / 24 * tau
        for d in (-0.05, 0.05):
            bar((0.75 * cos(a + d), 0.75 * sin(a + d), 0.32), (0.75 * cos(a + d), 0.75 * sin(a + d), 0.76), 0.02, 0.02, DARK, 0)
    cyl(r - 0.06, 0.05, (0, 0, 0.24), DARK, segs=18)
    cyl(r - 0.10, 0.48, (0, 0, 0.52), FIRE, segs=16)      # brasa que es veu per les boques
    cyl(r - 0.03, 0.06, (0, 0, 0.90), SOOT, segs=18)
    for i in range(4):
        a = tau * i / 4 + 0.5
        A.beam((0.55 * cos(a), 0.55 * sin(a), 0.20), (0.92 * cos(a), 0.92 * sin(a), -0.04), 0.09, 0.09, RUST)
    for i in range(9):       # bigues i cadires que cremen
        a = tau * i / 9 + rng.random() * 0.4
        spike((-0.35 * cos(a), -0.35 * sin(a), 0.86), (0.60 * cos(a), 0.60 * sin(a), 1.55 + 0.45 * rng.random()), 0.06, SOOT if i % 3 else SLEEPER, 0.12, 5)
    flames(0, 0, 0.90, 0.62, 1.65, 16, 7)
    for i in range(6):
        a = tau * i / 6 + 0.25
        horn((0.76 * cos(a), 0.76 * sin(a), 1.10), (1.10 * cos(a), 1.10 * sin(a), 1.62), 0.055, (0.16 * cos(a), 0.16 * sin(a), -0.05), BONE, 6)
    ring_solid(0, 0, 0.80, 0, 1.3)
    # Seients: pneumàtics, seient de cotxe, biga sobre blocs, caixa i sac
    for a, k in ((3.65, 0), (4.35, 1), (5.75, 0), (0.55, 1), (2.75, 0)):
        x, y = 2.15 * cos(a), 2.15 * sin(a)
        A.tyre((x, y, 0.12), (0, 0, a), 0.38, 0.24)
        A.tyre((x + 0.02, y + 0.02, 0.35), (0.03, 0, a + 1), 0.36, 0.22)
        cushion((0.56, 0.52, 0.13), (x, y, 0.49), (HIDE, CAPE)[k], 0.3, (0, 0, a), r=0.05, wrinkle=0.012, n=6, seed=int(a * 7))
        solid((0.72, 0.72, 0.52), (x, y, 0.26))
    a = 5.05
    with group((2.2 * cos(a), 2.2 * sin(a), 0), (0, 0, a - pi / 2)):     # seient de darrere d'un cotxe
        box((1.25, 0.52, 0.16), (0, 0, 0.08), RUST, 0.02)
        cushion((1.22, 0.55, 0.22), (0, -0.02, 0.27), "MAT_CarSeat", 0.2, r=0.06, wrinkle=0.01, n=8, seed=4)
        cushion((1.22, 0.20, 0.55), (0, 0.30, 0.55), "MAT_CarSeat", 0.2, (-0.22, 0, 0), r=0.06, wrinkle=0.01, n=8, seed=5)
    solid((1.25, 0.75, 0.6), (2.2 * cos(a), 2.2 * sin(a), 0.3), deg(a - pi / 2))
    a = 1.55
    with group((2.2 * cos(a), 2.2 * sin(a), 0), (0, 0, a - pi / 2)):     # biga sobre blocs
        for q in (-1, 1):
            box((0.24, 0.36, 0.34), (q * 0.75, 0, 0.16), "MAT_KcConcreteStained", 0.02, (0, 0, 0.1 * q))
        box((2.0, 0.34, 0.12), (0, 0, 0.385), SLEEPER, 0.02)
        pelt((0.35, 0, 0.475), (-pi / 2, 0, 0.3), 0.75, 0.95, HIDE, 3, 0.02, lambda x, y, z: (x, y * 0.5 + max(0.0, abs(z) - 0.20) * 0.9, max(-0.24, min(0.24, z))), 0)
    solid((2.0, 0.38, 0.45), (2.2 * cos(a), 2.2 * sin(a), 0.22), deg(a - pi / 2))
    # Tambor, llenya, ampolles i llances clavades
    A.drum(-1.55, -1.95, 0.0, RED, 0.55, 0.27)
    turn([(0, 0), (0.285, -0.01), (0.29, -0.08), (0.275, -0.08), (0.27, 0)], HIDE_PALE, (-1.55, -1.95, 0.565), segs=14)
    for i in range(9):
        k = (0, 0, 0, 0, 1, 1, 1, 2, 2)[i]
        j = i - (0, 4, 7)[k]
        A.pole((1.35 + 0.05 * k, 1.55 + 0.17 * j + 0.085 * k, 0.09 + 0.145 * k), (2.25, 1.62 + 0.17 * j + 0.085 * k, 0.09 + 0.145 * k), 0.085, PLANKS if i % 3 else SLEEPER, i)
    for i, (x, y) in enumerate(((-2.35, 0.25), (-2.25, 0.42), (2.35, -0.25))):
        A.pole((x, y, -0.05), (x + 0.15 * (i - 1), y + 0.05, 2.25), 0.024, PLANKS, i)
        spike((x + 0.15 * (i - 1), y + 0.05, 2.18), (x + 0.17 * (i - 1), y + 0.05, 2.55), 0.045, RAIL, 0.6, 4)
        rock_heap(rng, [(x + 0.1, y - 0.08, 0), (x - 0.1, y + 0.06, 0)], (ASH, "MAT_KcStoneGranite"), (0.18, 0.26))
    hang([(2.36, -0.26, 2.12), (2.55, -0.27, 2.10), (2.78, -0.26, 2.12)], 0.8, CAPE, folds=2, deep=0.05, seed=2, torn=0.45)
    bar((2.33, -0.25, 2.12), (2.80, -0.26, 2.12), 0.022, 0.022, PLANKS, 0)
    for x, y, m_ in ((-1.35, -1.55, "MAT_FnGlassGreen"), (-1.22, -1.62, "MAT_FnGlassGreen"), (1.55, -1.05, CAST)):
        turn([(0, 0), (0.045, 0), (0.045, 0.16), (0.016, 0.21), (0.016, 0.28), (0, 0.28)], m_, (x, y, 0.02), segs=8)


@asset("HOR_JaulaPresos", "Gàbia de presoners", "infra", "horda", budget=12500)
def jaula():
    """Gàbia de 2,4 × 2,4 m i 2,5 m d'alt sobre pneumàtics, amb la porta mig oberta (pas de 0,9 m)."""
    rng = Random(2)
    z0, H, S = 0.20, 2.45, 1.15
    for x in (-0.85, 0.85):
        for y in (-0.85, 0.85):
            A.tyre((x, y, 0.07), (0, 0, x + y), 0.36, 0.16)
    for q in (-1, 1):
        ibeam((q * 0.95, -1.25, 0.11), (q * 0.95, 1.25, 0.11), 0.12, 0.12, MELT)
    for i in range(11):
        box((2.42 + 0.06 * (i % 3), 0.215, 0.045), (0.02 * (i % 2), -1.10 + 0.22 * i, z0 - 0.02), GREY if i % 4 else SLEEPER, 0.0)
    solid((2.4, 2.4, 0.18), (0, 0, 0.11))
    for sx in (-1, 1):
        for sy in (-1, 1):
            ibeam((sx * S, sy * S, z0 - 0.05), (sx * (S + rng.uniform(-0.03, 0.03)), sy * S, H + 0.05), 0.12, 0.10, RUST, up=(1, 0, 0))
    for face in "snew":
        for z in ((z0 + 0.06, 1.35, H - 0.05) if face != "s" else (H - 0.05,)):
            a, b = Vector(place(face, -S, S, z)), Vector(place(face, S, S, z + rng.uniform(-0.03, 0.03)))
            A.beam(a, b, 0.06, 0.08, RUST)
        if face == "s":
            continue
        for i in range(11):      # barrots; alguns doblegats per algú que va provar de sortir
            u = -S + 0.115 + 0.207 * i
            bow = 0.0
            if face == "e" and i in (5, 6):
                bow = -0.10 if i == 5 else 0.11
            p = [Vector(place(face, u + bow * sin(pi * t), S + 0.02 * sin(pi * t) * (i % 3), z0 + (H - z0 - 0.05) * t)) for t in ((0, 0.3, 0.55, 1.0) if bow else (0, 1.0))]
            pipe(p, 0.019, RAIL if (i + ord(face)) % 4 else RUST, 0.0, 6)
        solid({"n": (2.4, 0.12, 2.4), "e": (0.12, 2.4, 2.4), "w": (0.12, 2.4, 2.4)}[face], (*Vector(place(face, 0, S, 0)).xy, 1.25))
    # Front: barrots als costats i porta oberta
    for u in (-0.95, -0.75, -0.55, 0.55, 0.75, 0.95):
        A.pole(place("s", u, S, z0), place("s", u, S, H - 0.05), 0.021, RAIL)
    for q in (-1, 1):
        solid((0.62, 0.12, 2.4), (q * 0.84, -S, 1.25))
        A.beam((q * 1.15, -S, 1.35), (q * 0.50, -S, 1.36), 0.05, 0.08, RUST)
    with group((-0.50, -S - 0.06, z0 + 0.03), (0, 0, -1.95)):
        for z in (0.03, 0.95, 1.95):
            A.beam((0, 0, z), (0.92, 0, z), 0.05, 0.07, RUST)
        for x in (0.02, 0.90):
            A.beam((x, 0, 0), (x, 0, 1.98), 0.05, 0.05, RUST)
        for i in range(3):
            A.pole((0.24 + 0.22 * i, 0, 0), (0.24 + 0.22 * i, 0, 1.96), 0.018, RAIL)
        scrap(0.72, 0.62, (0.46, -0.035, 0.52), SHEET, (0, 0.05, 0), 4, 0.02, 0.06)
        chain((0.88, -0.05, 1.05), (0.95, -0.07, 0.40), 0.02, 0.08)
    for z in (0.28, 1.95):
        box((0.10, 0.10, 0.12), (-0.52, -S - 0.03, z0 + z), CAST, 0.0)
    # Sostre: bigues, xapa solta, punxes i crani
    for i in range(5):
        y = -1.05 + 0.52 * i
        A.beam((-1.28, y, H + 0.025), (1.28, y + 0.03, H + 0.025), 0.07, 0.09, RUST if i % 2 else SLEEPER)
    scrap(1.75, 1.45, (0.25, 0.42, H + 0.075), TIN_RUST, (pi / 2, 0, 0.06), 6, 0.02, 0.10)
    scrap(1.15, 1.25, (-0.66, 0.30, H + 0.115), RED, (pi / 2, 0.03, -0.12), 7, 0.02, 0.10)
    A.tyre((0.45, 0.55, H + 0.175), (0, 0, 0), 0.34, 0.19)
    for sx in (-1, 1):
        for sy in (-1, 1):
            spike((sx * S, sy * S, H - 0.05), (sx * (S + 0.16), sy * (S + 0.16), H + 0.75), 0.055, SLEEPER, 0.35)
        horn((sx * 0.55, -S - 0.02, H + 0.02), (sx * 0.95, -S - 0.35, H + 0.55), 0.07, (sx * 0.18, 0, -0.05), BONE, 7)
    bull_skull((0, -S - 0.12, H + 0.12), 0.9, 0.05, paint=PURPLE)
    A.beam((0, -S + 0.1, H + 0.02), (0, -S - 0.10, H + 0.10), 0.08, 0.08, SLEEPER)
    # Dins: palla, galleda, escudella, cadena a la paret i una manta
    for i in range(3):
        heap = add(mound(0.55 - 0.08 * i, 0.13, "MAT_KcThatch", i + 3))
        heap.location = (0.45 - 0.45 * i, 0.60 - 0.12 * (i % 2), z0 - 0.01)
    sheet(lambda u, v: (0.05 + 1.0 * u, 0.32 + 0.55 * v, z0 + 0.10 + 0.05 * noise.noise(Vector((u * 5, v * 5, 1))) + 0.05 * sin(pi * v)), 9, 6, 0.02, HIDE, 70.0)
    turn([(0, 0.01), (0.11, 0.01), (0.15, 0.26), (0.16, 0.27), (0.14, 0.27), (0.10, 0.03), (0, 0.03)], RAIL, (-0.85, -0.55, z0), (0, 0, 0), 14)
    pipe([(-1.0, -0.55, z0 + 0.25), (-0.95, -0.50, z0 + 0.08), (-0.72, -0.48, z0 + 0.12), (-0.70, -0.55, z0 + 0.25)], 0.006, IRON, 0.06, 4, 2)
    turn([(0, 0.01), (0.06, 0.01), (0.10, 0.05), (0.09, 0.05), (0, 0.025)], SLEEPER, (0.55, -0.35, z0), segs=10)
    chain((0.60, S - 0.05, 1.32), (0.30, 0.55, z0 + 0.15), 0.12, 0.08)
    chain((-0.60, S - 0.05, 1.32), (-0.62, S - 0.10, 0.62), 0.0, 0.08)
    ring(0.055, 0.013, (-0.62, S - 0.10, 0.57), IRON, (pi / 2, 0, 0.3), 10, 5)
    for i in range(3):       # cadenes que l'ancoren al terra
        x, y = ((-1.75, -0.2), (1.75, 0.4), (0.3, 1.8))[i]
        spike((x, y, 0.28), (x * 0.96, y * 0.96, -0.05), 0.04, RAIL, 0.1, 5)
        chain((x, y, 0.16), (x * 0.66, y * 0.66 if i < 2 else 1.18, 0.16), 0.05, 0.10)
    anchor("door", (0, -S, z0), 0, 0.95, 2.05)
    anchor("npc", (0.35, 0.25, z0 + 0.12), 180)


@asset("HOR_Abrevadero", "Abeurador de dipòsit tallat", "carrer", "horda", budget=10000)
def abrevadero():
    """Cisterna oberta de 3 m sobre travesses, amb un sortidor de benzina que fa de bomba i barra de lligar."""
    rng = Random(8)
    zc, r, half = 0.72, 0.52, 1.5
    mud = lambda u, v: (-2.3 + 4.4 * u + 0.3 * noise.noise(Vector((v * 3, 0, 1))) * (u in (0, 1)), -1.35 + 2.5 * v + 0.3 * noise.noise(Vector((u * 5, 0, 2))) * (v in (0, 1)),
                        -0.015 + 0.055 * min(1, 5 * u, 5 * (1 - u), 5 * v, 5 * (1 - v)) * (1 + 0.8 * noise.noise(Vector((u * 7, v * 5, 5)))))
    sheet(mud, 14, 10, 0.02, "MAT_KcEarth", 80.0)
    # Mig cilindre amb el fons bombat
    rows = []
    for x, k in ((-half - 0.14, 0.45), (-half - 0.09, 0.80), (-half, 1.0), (-0.5, 1.0), (0.5, 1.01), (half, 1.0), (half + 0.09, 0.80), (half + 0.14, 0.45)):
        rows.append([Vector((x, r * k * cos(pi + pi * j / 12), zc + r * k * sin(pi + pi * j / 12))) for j in range(13)])
    outer = rows

    def tank(u, v):
        i = round(u * (len(outer) - 1))
        p = outer[i][round(v * 12)]
        return p + Vector((0, 0, 0.02 * noise.noise(p * 2.0)))
    sheet(tank, 7, 12, 0.03, "MAT_CarRust", 45.0)
    for q in (-1, 1):
        A.beam((-half - 0.10, q * r, zc + 0.02), (half + 0.10, q * r, zc + 0.02), 0.06, 0.06, RUST)
        A.beam((q * (half + 0.10), -r * 0.85, zc + 0.02), (q * (half + 0.10), r * 0.85, zc + 0.02), 0.06, 0.06, RUST)
    box((2 * half + 0.05, 2 * r - 0.08, 0.02), (0, 0, zc - 0.13), WATER, 0.0)
    for x in (-1.05, 0.0, 1.0):
        pipe([(x, (r + 0.01) * cos(pi + pi * j / 10), zc + (r + 0.01) * sin(pi + pi * j / 10)) for j in range(11)], 0.028, RAIL, 0.0, 5)
        A.beam((x, -0.62, 0.09), (x, 0.62, 0.09), 0.16, 0.20, SLEEPER)
        for q in (-1, 1):
            A.beam((x, q * 0.58, 0.14), (x, q * 0.34, 0.34), 0.12, 0.14, SLEEPER)
    solid((3.3, 1.1, 0.78), (0, 0, 0.39))
    # Sortidor vell que fa de bomba, amb la mànega dins de l'aigua
    x, y = -1.05, 0.98
    box((0.66, 0.52, 0.10), (x, y, 0.05), "MAT_KcConcreteStained", 0.02)
    box((0.52, 0.38, 1.25), (x, y, 0.72), RED, 0.05)
    box((0.40, 0.03, 0.34), (x, y - 0.185, 1.12), CREAM, 0.01)
    for k in range(3):
        box((0.30, 0.012, 0.045), (x, y - 0.203, 1.04 + 0.08 * k), DARK, 0.0)
    box((0.42, 0.03, 0.44), (x, y - 0.185, 0.55), RUST, 0.01)
    turn([(0, 0), (0.05, 0), (0.05, 0.10), (0.17, 0.18), (0.21, 0.32), (0.17, 0.46), (0, 0.52)], CREAM, (x, y, 1.33), segs=14)
    bull_mark("s", x, -y + 0.21, 1.665, 0.24, RED, 0.006, 0.05)
    pipe([(x + 0.26, y, 0.95), (x + 0.42, y - 0.08, 1.05), (x + 0.55, y - 0.30, 0.95), (x + 0.42, y - 0.62, 0.95), (x + 0.42, y - 0.75, 0.66)], 0.026, RUBBER, 0.12, 7, 4)
    A.beam((x - 0.26, y, 0.85), (x - 0.42, y - 0.02, 0.86), 0.05, 0.05, IRON)       # palanca
    A.beam((x - 0.40, y + 0.25, 0.62), (x - 0.42, y - 0.42, 1.18), 0.035, 0.05, RUST)
    solid((0.68, 0.55, 1.8), (x, y, 0.9))
    # Barra de lligar bèsties amb banyes i cordes
    for x in (0.35, 2.05):
        A.beam((x, 1.02, -0.05), (x + 0.04, 1.0, 1.32), 0.13, 0.13, SLEEPER)
        horn((x + 0.04, 0.98, 1.24), (x + (0.35 if x > 1 else -0.28), 0.85, 1.68), 0.055, (0.14 if x > 1 else -0.14, 0, -0.04), BONE, 6)
    A.pole((0.15, 0.95, 1.08), (2.28, 0.95, 1.12), 0.055, PLANKS)
    for x, l in ((0.85, 0.50), (1.55, 0.62)):
        ring(0.075, 0.018, (x, 0.95, 1.10), ROPE, (0, pi / 2, 0.1), 10, 5)
        pipe([(x, 0.89, 1.06), (x + 0.03, 0.84, 1.06 - l * 0.6), (x + 0.10, 0.82, 1.06 - l), (x + 0.16, 0.84, 1.06 - l * 0.5), (x + 0.03, 0.90, 1.04)], 0.014, ROPE, 0.10, 5, 3)
    solid((2.1, 0.2, 1.2), (1.2, 0.98, 0.6))
    # Galledes, bidó i sac de farratge
    for x, y, m_, rot in ((1.35, -0.82, RAIL, (0, 0, 0)), (1.02, -1.00, SHEET, (1.35, 0, 0.5))):
        turn([(0, 0.01), (0.11, 0.01), (0.15, 0.27), (0.16, 0.28), (0.14, 0.28), (0.10, 0.03), (0, 0.03)], m_, (x, y, 0.03 if rot[0] == 0 else 0.12), rot, 14)
    turn([(0, 0), (0.13, 0), (0, 0.004)], WATER, (1.35, -0.82, 0.24), segs=12)
    A.drum(-1.75, -0.85, 0.02, BLUE, 0.88, 0.29, False)
    turn([(0, 0), (0.268, 0), (0, 0.004)], WATER, (-1.75, -0.85, 0.74), segs=14)
    solid((0.58, 0.58, 0.9), (-1.75, -0.85, 0.45))
    for i, (x, y) in enumerate(((1.85, 0.42), (1.95, 0.60))):
        heap = add(mound(0.42, 0.24, "MAT_KcThatch", i + 8))
        heap.location = (x, y, 0.0)
    bull_skull((1.68, 0.0, 0.70), 0.72, pi / 2)
    rock_heap(rng, [(-0.55, -0.70, 0), (0.52, -0.72, 0), (-2.0, 0.6, 0)], ("MAT_KcStoneGranite", ASH), (0.18, 0.28))


@asset("HOR_CocinaAsador", "Cuina d'ast", "carrer", "horda", budget=15000)
def asador():
    """Ast de 2,2 m amb un porc senglar sencer, manivela de bicicleta i taula feta amb un capó."""
    rng = Random(6)
    MEAT, ROAST = "MAT_KcMeat", "MAT_KcMeatRoasted"
    ash_bed(0, 0, 1.25, 0.07, ASH, 4)
    rock_heap(rng, [(1.02 * cos(t), 0.62 * sin(t), 0) for t in [tau * i / 14 for i in range(14)]], ("MAT_KcStoneGranite", ASH, "MAT_KcConcreteStained"), (0.24, 0.36))
    for i in range(7):
        a = rng.random() * tau
        x = -0.6 + 0.2 * i
        spike((x - 0.25 * cos(a), -0.22 * sin(a), 0.08), (x + 0.3 * cos(a), 0.26 * sin(a), 0.20), 0.05, SOOT if i % 2 else SLEEPER, 0.1, 5)
    flames(-0.32, 0, 0.055, 0.30, 0.50, 8, 3, True)
    flames(0.34, 0.02, 0.055, 0.30, 0.45, 8, 9, False)
    solid((2.2, 1.35, 0.35), (0, 0, 0.17))
    zs = 1.18
    for q in (-1, 1):       # forques fetes amb bigues i un ganxo soldat
        for s_ in (-1, 1):
            A.beam((q * 1.32, s_ * 0.42, 0), (q * 1.30, -s_ * 0.10, zs + 0.24), 0.07, 0.08, RUST)
        A.beam((q * 1.31, -0.25, 0.42), (q * 1.31, 0.25, 0.42), 0.05, 0.05, RUST)
        solid((0.16, 0.8, 1.3), (q * 1.31, 0, 0.65))
    cyl(0.022, 3.10, (0.12, 0, zs), RAIL, (0, pi / 2, 0), 8)
    # Porc senglar rostit: cos, cap, orelles, ullals i potes lligades
    with group((0, 0, zs), (0.35, 0, -pi / 2)):
        core(body_surf([(-0.74, 0.03, .075, .085), (-0.66, 0.03, .13, .15), (-0.42, 0.0, .19, .235), (-0.05, -0.02, .205, .24), (0.30, 0.0, .20, .215), (0.52, 0.02, .16, .175), (0.62, 0.03, .06, .07)]), 1.0, ROAST, 16, 14)
        core(body_surf([(-1.13, 0.02, .045, .05), (-1.10, 0.02, .060, .062), (-0.98, 0.03, .075, .080), (-0.84, 0.05, .115, .125), (-0.72, 0.04, .12, .14), (-0.62, 0.03, .08, .10)]), 1.0, ROAST, 9, 12)
        for q in (-1, 1):
            spike((q * 0.075, -0.78, 0.13), (q * 0.14, -0.70, 0.29), 0.055, ROAST, 0.5, 5)
            horn((q * 0.050, -1.02, 0.01), (q * 0.085, -1.07, 0.11), 0.014, (q * 0.03, 0, 0), BONE, 4, 6)
            for y0, y1 in ((-0.50, -0.74), (0.42, 0.70)):
                add(tube([(q * 0.12, y0, -0.12), (q * 0.12, (y0 + y1) / 2, -0.26), (q * 0.06, y1, -0.24), (q * 0.045, y1 + (0.20 if y1 > 0 else -0.16), -0.17)], 0.085, ROAST, 4, 8, 0.028))
        for y in (-0.60, -0.28, 0.08, 0.40):       # lligades de filferro
            s_ = 0.17 if abs(y) > 0.5 else 0.232
            ring(1.0, 0.03, (0, y, 0.0), IRON, (pi / 2, 0, 0), 18, 4)
            P[-1].scale = ((s_ if abs(y) > 0.35 else 0.212), s_ + 0.012, 0.3)
    # Volant de bicicleta amb manivela
    x = 1.60
    for x_ in (x,):
        ring(0.33, 0.018, (x_, 0, zs), RAIL, (0, pi / 2, 0), 24, 5)
        for i in range(10):
            a = tau * i / 10
            bar((x_ - 0.03 * (-1) ** i, 0.02 * cos(a), zs + 0.02 * sin(a)), (x_, 0.33 * cos(a), zs + 0.33 * sin(a)), 0.006, 0.006, STEEL, 0)
        cyl(0.045, 0.10, (x_, 0, zs), CAST, (0, pi / 2, 0), 10)
    A.beam((x + 0.05, 0, zs), (x + 0.05, -0.20, zs + 0.24), 0.02, 0.035, IRON)
    cyl(0.022, 0.16, (x + 0.13, -0.20, zs + 0.24), PLANKS, (0, pi / 2, 0), 8)
    # Fumera: capó penjat que recull el fum, amb una canonada
    for q in (-1, 1):
        A.beam((q * 1.05, 0.72, 0), (q * 0.98, 0.62, 2.45), 0.09, 0.10, SLEEPER)
        A.beam((q * 0.99, 0.64, 2.36), (q * 0.90, -0.38, 2.30), 0.07, 0.08, SLEEPER)
        A.beam((q * 1.02, 0.66, 1.75), (q * 0.94, 0.05, 2.28), 0.06, 0.06, RUST)
        solid((0.14, 0.14, 2.4), (q * 1.02, 0.67, 1.2))

    def hood(u, v):
        x, y = (u - 0.5) * 2.05, -0.55 + 1.25 * v
        return Vector((x, y, 2.38 + 0.30 * sin(pi * u) ** 0.8 * sin(pi * (0.15 + 0.7 * v)))) + noise.noise_vector(Vector((x * 1.5, y * 1.5, 3))) * 0.05
    sheet(hood, 10, 6, 0.018, "MAT_CarRust", 40.0)
    pipe([(0.25, 0.20, 2.55), (0.25, 0.20, 3.05), (0.42, 0.24, 3.25), (0.40, 0.22, 3.75)], 0.10, RUST, 0.10, 10)
    turn([(0.02, 0.10), (0.18, 0.0), (0.19, -0.01), (0.02, 0.07)], SHEET, (0.40, 0.22, 3.82), (0.1, 0, 0), 10)
    for i in range(3):
        a = tau * i / 3
        bar((0.40 + 0.09 * cos(a), 0.22 + 0.09 * sin(a), 3.70), (0.40 + 0.09 * cos(a), 0.22 + 0.09 * sin(a), 3.88), 0.012, 0.012, RUST, 0)
    anchor("smoke", (0.40, 0.22, 3.85))
    # Estris i embotits penjats de la biga
    A.beam((-1.05, -0.36, 2.32), (1.0, -0.36, 2.30), 0.06, 0.07, SLEEPER)
    for i, x in enumerate((-0.86, -0.70, -0.52, 0.55, 0.72, 0.88)):
        l = 0.22 + 0.06 * (i % 3)
        bar((x, -0.38, 2.30), (x, -0.40, 2.30 - l), 0.010, 0.010, IRON, 0)
        if i < 3:
            add(tube([(x, -0.40, 2.31 - l), (x + 0.03, -0.41, 2.20 - l), (x + 0.02, -0.40, 2.02 - l), (x - 0.01, -0.40, 1.93 - l)], 0.036, MEAT, 3, 7, 0.022))
        elif i % 2:
            turn([(0, 0), (0.05, 0.015), (0.075, 0.06), (0.068, 0.06), (0, 0.025)], RAIL, (x, -0.43, 2.27 - l), (0.3, 0, 0), 10)
        else:
            box((0.07, 0.012, 0.22), (x, -0.40, 2.20 - l), RAIL, 0.0, (0, 0.05, 0))
    # Taula: capó sobre bidons, amb tall, olla i ganivet
    tx, ty = -2.15, -0.15
    for y in (-0.55, 0.45):
        A.drum(tx, ty + y, 0.0, OCHRE if y > 0 else RED, 0.80, 0.27)
    scrap(1.75, 1.05, (tx, ty, 0.835), BLUE, (pi / 2, 0, pi / 2 + 0.05), 5, 0.02, 0.04)
    box((0.62, 0.50, 0.06), (tx + 0.02, ty - 0.45, 0.885), SLEEPER, 0.01, (0, 0, 0.15))
    core(body_surf([(-0.17, 0, .02, .02), (-0.13, 0, .08, .07), (0.02, 0, .095, .08), (0.12, 0, .05, .05), (0.17, 0, .025, .025), (0.32, 0, .018, .018), (0.35, 0, .03, .028), (0.36, 0, .004, .004)]), 1.0, ROAST, 10, 9)
    P[-1].location, P[-1].rotation_euler = (tx - 0.02, ty - 0.50, 0.985), (0, 0, 0.9)
    box((0.24, 0.075, 0.008), (tx + 0.16, ty - 0.33, 0.925), RAIL, 0.0, (0, 0, 0.7))
    box((0.13, 0.035, 0.03), (tx + 0.30, ty - 0.21, 0.93), PLANKS, 0.005, (0, 0, 0.7))
    turn([(0, 0), (0.20, 0), (0.22, 0.05), (0.22, 0.30), (0.235, 0.31), (0.21, 0.31), (0.20, 0.24), (0, 0.24)], CAST, (tx, ty + 0.38, 0.84), segs=16)
    turn([(0, 0), (0.20, 0), (0, 0.005)], "MAT_KcEarth", (tx, ty + 0.38, 1.09), segs=14)
    bar((tx - 0.05, ty + 0.35, 1.08), (tx + 0.22, ty + 0.52, 1.42), 0.022, 0.03, PLANKS, 0)
    for i in range(3):
        turn([(0, 0), (0.05, 0), (0.09, 0.04), (0.08, 0.04), (0, 0.015)], (SLEEPER, RAIL, SLEEPER)[i], (tx - 0.30, ty - 0.05 + 0.02 * i, 0.815 + 0.022 * i), segs=10)
    solid((1.05, 1.7, 0.88), (tx, ty, 0.44))
    # Llenya i seient
    for i in range(6):
        k = 0 if i < 3 else 1 if i < 5 else 2
        j = i - (0, 3, 5)[k]
        A.pole((1.55, 0.95 + 0.17 * j + 0.085 * k, 0.09 + 0.145 * k), (2.45, 1.0 + 0.17 * j + 0.085 * k, 0.09 + 0.145 * k), 0.085, PLANKS if i % 2 else SLEEPER, i)
    solid((0.95, 0.55, 0.42), (2.0, 1.15, 0.21))
    A.tyre((2.05, -0.75, 0.12), (0, 0, 0.3), 0.36, 0.24)
    A.tyre((2.06, -0.73, 0.34), (0, 0, 1.3), 0.35, 0.22)
    cushion((0.52, 0.50, 0.12), (2.05, -0.74, 0.48), HIDE, 0.3, r=0.05, wrinkle=0.01, n=6, seed=2)
    solid((0.7, 0.7, 0.5), (2.05, -0.74, 0.25))
    anchor("npc", (2.05, -0.74, 0.5), 60)
