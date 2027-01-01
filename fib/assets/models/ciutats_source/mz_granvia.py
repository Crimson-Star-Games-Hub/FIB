"""M-Zero, Gran Vía: façanes monumentals, cinema, boca de metro, baixos saquejats i el grup escultòric dels terrats.

Les façanes són mòduls de 4 m de fons que s'encaixen mitgera amb mitgera (8 i 12 m d'ample); el davant és y = 0.
"""
from mz_parts import *  # noqa: F401,F403
from mz_parts import CORNICE, STRING, L, P
import estatues
from estatues import posa

GOLD_ = "MAT_KcGoldDirty"
WARMSTONE = "MAT_KcLimestoneDark"


def urn(x, y, z, s=1.0, mat=PALE):
    turn([(0, 0), (0.30, 0), (0.30, 0.10), (0.12, 0.22), (0.34, 0.62), (0.38, 0.82), (0.24, 0.95), (0.10, 1.12), (0, 1.35)], mat, (x, y, z), segs=9, angle=40) if s == 1.0 else \
        turn([(a * s, b * s) for a, b in ((0, 0), (0.30, 0), (0.30, 0.10), (0.12, 0.22), (0.34, 0.62), (0.38, 0.82), (0.24, 0.95), (0.10, 1.12), (0, 1.35))], mat, (x, y, z), segs=9, angle=40)


def rebars(rng, u0, u1, o, z, n=6, drop=0.8):
    """Armadures que surten d'un trencament de cornisa."""
    for i in range(n):
        u = rng.uniform(u0, u1)
        pipe([place("s", u, o - 0.3, z), place("s", u, o + 0.25, z - 0.02), place("s", u + rng.uniform(-0.3, 0.3), o + rng.uniform(0.4, 0.8), z - rng.uniform(0.2, drop))], 0.022, RUST, 0.0, 4)


@asset("MZ_FachadaMonumental", "Façana monumental de deu plantes", "modul", "madrid", budget=15000)
def fachada_monumental():
    """12 m d'ample, 4 m de fons, 33,6 m fins al terrat: sòcol de granit de dos pisos, cos de finestres, ordre gegant i frontó. S'encaixa entre mitgeres."""
    w, z1, h = 12.0, PB + FL, PB + FL * 9
    e = w / 2
    us = bays(-5.6, 5.6, 5)
    # Sòcol encoixinat amb el gran arc d'entrada
    base = [rect_hole(u, 0.0, 1.65, 3.55) for u in us if u] + [arc_hole(0, 4.35, 2.3)] + [rect_hole(u, 5.55, 1.15, 1.75) for u in us if u]
    pierced("s", -e, e, 0, z1, 0, GRANITE, base, 0.42, DARK)
    arched("s", 0, 4.35, 2.3, -0.42, -0.004, GRANITE)
    archivolt("s", 0, 4.35, 2.3, 0.0, 0.42, 0.14, PALE, n=12)
    rusticated("s", -e, e, 0, 0.75, z1 - 0.30, GRANITE, 0.72, 0.10, base[:4] + [(0, 2.8, 3.2, 5.8)] + base[5:], 4, long=1.7)
    boxes("s", [(u, 0.07, 0.38, 0.59, 0.24, 0.76) for u in (-5.60, -3.36, 3.36, 5.60)] + [(s * 1.41, 0.07, 0.38, 0.50, 0.24, 0.76) for s in (-1, 1)], GRANITE)
    first = base[5:]
    lights("s", ruin_windows("s", first, 0, 9, 0.42, 0.25), 0, 0.42, FRAME, 2, 1)
    # Botigues: una reixa mig alçada, una de tapiada, dues d'esventrades
    for i, u in enumerate(u for u in us if u):
        if i == 0:
            corrugated(1.63, 2.1, place("s", u, -0.18, 2.5), "MAT_KcMetalGrey", pitch=0.16, amp=0.02)
        elif i == 1:
            f("s", u, -0.22, 1.7, 1.64, 0.12, 3.4, RUIN, 0.0)
            bull_mark("s", u, -0.16, 2.0, 1.0, RED, 0.006)
        elif i == 2:
            for k in range(6):
                add(L.box((1.9, 0.05, 0.24), place("s", u, 0.02 + 0.02 * (k % 2), 0.45 + 0.47 * k), (0, 0.07 * sin(k * 2.3), 0), mat_name=PLANKG if k % 2 else PLANK, bevel=0.0))
        else:
            lights("s", [rect_hole(u, 0.0, 1.65, 3.55)], 0, 0.42, FRAME, 2, 2)
        f("s", u, 0.10, 3.95, 0.40, 0.36, 0.62, PALE, 0.0)
    leaf("s", -0.52, -0.30, 0, 1.0, 2.9, JOINERY, "vidre", GOLD_)
    leaf("s", 0.52, -0.30, 0, 1.0, 2.9, JOINERY, "vidre", GOLD_)
    f("s", 0, -0.28, 3.02, 2.3, 0.16, 0.20, GRANITE, 0.0)
    bars([[place("s", 0, -0.28, 3.1), place("s", 1.1 * cos(a), -0.28, 4.35 + 1.1 * sin(a))] for a in (0.25, 0.8, pi / 2, pi - 0.8, pi - 0.25)], 0.05, FRAME)
    anchor("door", (0, 0, 0), 0, 2.1, 2.9)
    moulding("s", -e, e, 0.0, z1 - 0.28, CORNICE, PALE)
    # Cos de finestres i ordre gegant de dues plantes
    low = grid_holes(us, z1, 5, 1.15, 1.95, FL, 0.70)
    zg = z1 + FL * 5
    high = [rect_hole(u, zg + 0.55 + FL * k, 1.15, 2.1) for k in (0, 1) for u in us]
    za = zg + FL * 2
    attic = [rect_hole(u, za + 1.05, 1.0, 1.35) for u in us]
    pierced("s", -e, e, z1, h, 0, WARMSTONE, low + high + attic, 0.40)
    ok = ruin_windows("s", low + high + attic, 0, 21, 0.40, 0.26)
    boxes("s", [(u, -0.33, z, 0.09, 0.08, hh) for u, z, _, hh in ok] + [(u, -0.33, z + 0.42, ww, 0.06, 0.07) for u, z, ww, _ in ok], FRAME)
    sills("s", low, 0, PALE, 0.12, 0.10, 0.12)
    boxes("s", [(u, 0.05, z + 1.12, 1.45, 0.18, 0.26) for u, z, _, _ in low] + [(u, 0.09, z + 1.18, 0.26, 0.26, 0.42) for u, z, _, _ in low[:5] + low[20:]], PALE)
    boxes("s", [(u, 0.03, z, 0.16, 0.12, 2.2) for u0, z, _, _ in low[:5] for u in (u0 - 0.66, u0 + 0.66)], PALE)
    piers = [-5.66, -3.36, -1.12, 1.12, 3.36, 5.66]
    boxes("s", [(u, 0.06, (z1 + zg) / 2, 0.62, 0.20, zg - z1) for u in (-5.66, 5.66)] + [(u, 0.10, z1 + 0.8 + 1.6 * k, 0.74, 0.22, 0.75) for u in (-5.63, 5.63) for k in range(10)], PALE)
    for u in us[1:4]:
        balco("s", u, 0.0, z1 + FL + 0.55, 1.7, 0.55, 0.28, False)
    for u in (us[0], us[4]):
        balco("s", u, 0.0, z1 + 3 * FL + 0.55, 1.7, 0.55, 0.28, False)
    # Balconada correguda, columnes i entaulament
    f("s", 0, 0.36, zg - 0.02, w, 0.95, 0.26, PALE, 0.0)
    boxes("s", [(u, 0.30, zg - 0.45, 0.34, 0.60, 0.62) for u in piers], PALE)
    for a, b in ((-5.35, -3.7), (-3.05, -1.45), (-0.8, 0.8), (1.45, 3.05), (3.7, 5.35)):
        if a != 1.45:
            balustrada("s", a, b, 0.72, zg + 0.10, 0.88, 0.52, PALE, (), 0.20, False)
    for i, u in enumerate(piers):
        f("s", u, 0.44, zg + 0.52, 0.74, 0.72, 0.86, PALE, 0.0)
        x = max(-5.6, min(5.6, u))
        turn([(0.38, 0), (0.38, 0.10), (0.29, 0.22), (0.29, 1.8), (0.245, 5.0), (0.33, 5.12)], PALE, (x, -0.42, zg + 0.94), segs=9, angle=50)
        boxes("s", [(x, 0.42, za - 0.12, 0.72, 0.66, 0.24), (x - 0.31, 0.42, za - 0.30, 0.17, 0.70, 0.20), (x + 0.31, 0.42, za - 0.30, 0.17, 0.70, 0.20)], PALE)
    f("s", 0, 0.22, za + 0.20, w, 0.86, 0.44, PALE, 0.0)
    cut = 3.9                                     # la cornisa va caure en aquest punt
    moulding("s", -e, cut, 0.55, za + 0.42, CORNICE, PALE)
    f("s", (cut - e) / 2, 0.36, za + 0.60, cut + e, 0.75, 0.30, PALE, 0.0)
    dentils("s", -e, cut, 0.55, za + 0.36, PALE, 0.28, 0.50, 0.20, 0.22)
    f("s", (cut + e) / 2, 0.12, za + 0.56, e - cut, 0.30, 0.30, RUIN, 0.0)
    rebars(Random(3), cut, 5.8, 0.3, za + 0.55, 6, 0.9)
    boxes("s", [(u, 0.04, za + 2.0, 0.55, 0.18, 2.0) for u in piers[1:5]] + [(u, 0.04, za + 2.0, 0.62, 0.18, 2.0) for u in (-5.66, 5.66)], PALE)
    party(w, h, front=0.4)
    # Coronament: cornisa, balustrada, frontó corb amb escut, urnes i dues figures
    moulding("s", -e, e, 0.0, h - 0.10, CORNICE, PALE)
    f("s", 0, -0.16, h + 0.22, w, 0.62, 0.50, PALE, 0.0)
    balustrada("s", -5.7, -2.6, -0.05, h + 0.45, 0.92, 0.42, PALE, (4, 5), 0.24)
    balustrada("s", 2.6, 5.7, -0.05, h + 0.45, 0.92, 0.42, PALE, (4,), 0.24)
    f("s", 0, -0.25, h + 1.35, 4.6, 0.80, 2.0, PALE, 0.0)
    pediment("s", 0, 0.12, h + 2.36, 4.8, 1.05, PALE, 0.0, True)
    f("s", 0, -0.25, h + 2.42, 4.9, 0.95, 0.20, PALE, 0.0)
    f("s", 0, -0.30, h + 2.85, 3.4, 0.60, 0.75, PALE, 0.0)
    shield("s", 0, 0.14, h + 1.45, 0.95, PALE)
    for s in (-1, 1):
        f("s", s * 2.42, 0.02, h + 1.25, 0.50, 0.55, 1.75, PALE, 0.0)
        sculpt(human(PALE, "lanza" if s > 0 else "ala"), PALE, (s * 2.42, 0.02, h + 2.08), 0.2 * -s, 1.05, 650, 0.034)
        urn(s * 5.62, 0.15, h + 1.34)
    # La Horda només hi ha penjat el drap
    bars([[place("s", -1.75, 0.95, zg + 1.0), place("s", 1.75, 0.95, zg + 1.0)]], 0.07, CAST, caps=True)
    bars([[place("s", u, 0.62, zg + 0.94), place("s", u, 0.97, zg + 0.98)] for u in (-0.7, 0.7)], 0.05, CAST)
    hang([(-1.6, -0.97, zg + 1.0), (0, -0.97, zg + 1.0), (1.6, -0.97, zg + 1.0)], 7.4, CAPOTE, folds=4, deep=0.09, seed=2, torn=0.22, nv=5)
    bull_mark("s", 0, 1.075, zg - 2.4, 2.1, GOLD_, 0.01, 0.06)


@asset("MZ_FachadaTemplete", "Façana amb templet al terrat", "modul", "madrid", budget=15000)
def fachada_templete():
    """8 m d'ample, 4 m de fons: totxo i pedra, tribuna corba de cinc pisos i un templet de columnes i cúpula al terrat (27,2 m; 35 m amb el templet)."""
    w, h, z1 = 8.0, PB + FL * 7, PB
    e = w / 2
    holes = [rect_hole(-2.6, 0.55, 1.9, 3.1), rect_hole(2.6, 0.55, 1.9, 3.1), rect_hole(0, 0, 1.5, 3.6)]
    pierced("s", -e, e, 0, z1, 0, GRANITE, holes, 0.42, DARK)
    rusticated("s", -e, e, 0, 0.62, z1 - 0.42, GRANITE, 0.68, 0.10, holes, 7, long=1.5)
    boxes("s", [(s * u, 0.06, 0.30, b, 0.24, 0.60) for s in (-1, 1) for u, b in ((3.75, 0.5), (1.2, 0.86))] + [(s * 2.6, 0.02, 0.28, 1.9, 0.12, 0.55) for s in (-1, 1)], GRANITE)
    lights("s", [holes[0]], 0, 0.42, FRAME, 2, 2)
    f("s", 2.6, -0.20, 2.1, 1.88, 0.05, 3.08, SHEET, 0.0)
    scrap(1.2, 1.3, (2.9, 0.12, 2.3), TIN, (0.02, 0.08, 0), 3)
    leaf("s", 0, -0.30, 0, 1.46, 2.75, JOINERY, "plafons", GOLD_)
    f("s", 0, -0.28, 2.86, 1.5, 0.14, 0.16, GRANITE, 0.0)
    anchor("door", (0, 0, 0), 0, 1.4, 2.7)
    for s in (-1, 1):
        volute("s", s * 0.98, 0.06, 3.75, 0.24, -s, PALE)
    moulding("s", -e, e, 0.0, z1 - 0.34, CORNICE, PALE)
    # Cos de totxo amb balcons als costats i cantoneres de pedra
    wins = [rect_hole(s * 2.75, z1 + FL * k + 0.12, 1.15, 2.45) for k in range(7) for s in (-1, 1)]
    mid = [rect_hole(0, z1 + FL * 5 + 0.45, 2.3, 2.2), rect_hole(0, z1 + FL * 6 + 0.55, 1.3, 1.7)]
    pierced("s", -e, e, z1, h, 0, BRICK, wins + mid, 0.40)
    ok = ruin_windows("s", wins + mid[1:], 0, 5, 0.40, 0.28)
    lights("s", ok, 0, 0.40, JOINERY, 2, 1)
    lights("s", mid[:1], 0, 0.40, JOINERY, 4, 1)
    boxes("s", [(u + q * 0.70, 0.04, z + 0.05, 0.22, 0.16, 2.6) for u, z, _, _ in wins for q in (-1, 1)] + [(u, 0.07, z + 1.42, 1.85, 0.24, 0.24) for u, z, _, _ in wins], PALE)
    for i, (u, z, _, _) in enumerate(wins):
        if i % 4 in (0, 3):
            add(flat("s", [(u - 0.95, z + 1.54), (u + 0.95, z + 1.54), (u, z + 1.98)], -0.02, 0.16, PALE, "Frontonet"))
        if i not in (5, 12, 13):
            balco("s", u, 0.0, z - 1.32, 1.75, 0.55, 0.25, False)
    for s in (-1, 1):
        boxes("s", [(s * (e - 0.24 - 0.05 * (k % 2)), 0.04, z1 + 0.32 + 0.64 * k, 0.48 + 0.10 * (k % 2) * -1 + 0.1, 0.16, 0.60) for k in range(35)], PALE)
    for k in (1, 3, 5, 6):
        f("s", 0, 0.03, z1 + FL * k - 0.10, w, 0.16, 0.18, PALE, 0.0)
    # Tribuna corba
    n, half, out = 8, 1.45, 1.05
    bow = [(half * -cos(pi * i / n), -0.02 - out * sin(pi * i / n) ** 0.8) for i in range(n + 1)]
    ztop = z1 + FL * 5
    prism(bow, z1 + 0.35, ztop - 0.1, GLASS)
    prism([(x * 0.55, y * 0.45) for x, y in bow], z1 - 0.62, z1 - 0.1, PALE)
    prism([(x * 0.85, y * 0.80) for x, y in bow], z1 - 0.12, z1 + 0.20, PALE)
    for k in range(6):
        z = z1 + FL * k
        big = [(x * 1.07, y * 1.07) for x, y in bow]
        prism(big, z + (0.12 if k == 0 else -0.28), z + (0.95 if k < 5 else 0.28), PALE if k in (0, 5) else BRICK)
        if 0 < k < 5:
            prism([(x * 1.03, y * 1.03) for x, y in big], z + 0.88, z + 0.98, PALE)
            prism([(x * 1.03, y * 1.03) for x, y in big], z - 0.34, z - 0.20, PALE)
    bars([[(x * 1.02, y * 1.02, z1 + 0.4), (x * 1.02, y * 1.02, ztop - 0.2)] for x, y in bow], 0.13, PALE)
    bars([[(x * 1.02, y * 1.02, z1 + FL * k + 2.25) for x, y in bow] for k in range(5)], 0.07, JOINERY)
    for k, i, m in ((1, 2, SHEET), (2, 5, PLANKG), (3, 3, CAPOTE), (4, 6, DARK)):     # vidres tapats
        (x0, y0), (x1, y1) = bow[i], bow[i + 1]
        with on((x0 * 1.03, y0 * 1.03), (x1 * 1.03, y1 * 1.03)) as c:
            f("s", 0, 0.0, z1 + FL * k + 1.92, c.len - 0.1, 0.05, 1.9, m, 0.0)
    balustrada("s", -1.0, 1.0, 0.72, ztop + 0.26, 0.85, 0.30, PALE, (3,), 0.18, False)
    party(w, h, front=0.4)
    # Cornisa sobre mènsules, balustrada i templet rodó
    f("s", 0, 0.28, h + 0.10, w, 0.98, 0.20, PALE, 0.0)
    moulding("s", -e, e, 0.0, h - 0.32, STRING, PALE)
    boxes("s", [(u, 0.28, h - 0.16, 0.18, 0.62, 0.32) for u in bays(-3.9, 3.9, 11)], PALE)
    f("s", 0, 0.12, h + 0.32, w, 0.44, 0.26, PALE, 0.0)
    for s in (-1, 1):
        balustrada("s", *sorted((s * 3.75, s * 2.2)), 0.22, h + 0.44, 0.85, 0.34, PALE, (2,) if s > 0 else (), 0.22)
        urn(s * 3.75, -0.10, h + 1.26, 0.9)
    cy, r = 1.75, 1.62
    f("s", 0, -cy, h + 0.95, 4.1, 3.9, 1.95, BRICK, 0.0)
    f("s", 0, -cy, h + 2.0, 4.4, 4.2, 0.22, PALE, 0.0)
    f("s", 0, 0.24, h + 1.05, 1.1, 0.08, 1.3, DARK, 0.0)
    boxes("s", [(q * 0.66, 0.24, h + 1.05, 0.18, 0.14, 1.5) for q in (-1, 1)] + [(0, 0.24, h + 1.78, 1.6, 0.18, 0.16)], PALE)
    zt = h + 2.1
    turn([(0, 0), (r + 0.32, 0), (r + 0.32, 0.2), (r + 0.12, 0.2), (r + 0.12, 0.36), (0, 0.36)], PALE, (0, cy, zt), segs=24)
    for i in range(8):
        a = tau * (i + 0.5) / 8
        if i == 6:                            # una columna partida, apuntalada
            turn([(0.21, 0), (0.17, 0.14), (0.16, 0.95), (0.05, 1.2), (0, 1.1)], PALE, (r * 0.93 * cos(a), cy + r * 0.93 * sin(a), zt + 0.34), segs=9)
            add(bar3((r * 0.8 * cos(a) + 0.2, cy + r * 0.8 * sin(a), zt + 0.34), (r * 0.8 * cos(a), cy + r * 0.8 * sin(a), zt + 2.9), 0.14, 0.14, PLANK, 0.0))
            continue
        turn([(0.22, 0), (0.22, 0.1), (0.16, 0.2), (0.135, 2.25), (0.17, 2.32), (0.23, 2.5), (0.23, 2.58)], PALE, (r * 0.93 * cos(a), cy + r * 0.93 * sin(a), zt + 0.34), segs=9)
    turn([(r * 0.72, 0), (r + 0.12, 0), (r + 0.12, 0.28), (r + 0.36, 0.42), (r + 0.36, 0.54), (r + 0.1, 0.62), (0, 0.62), (0, 0.3), (r * 0.72, 0.3)], PALE, (0, cy, zt + 2.88), segs=24)
    dome(0, cy, zt + 3.48, r + 0.02, 1.75, "MAT_KcCopperGreen", 24, 8, GOLD_, 0.10, 1.0, 0.62, 7)
    turn([(0, 0), (0.42, 0), (0.36, 0.1), (0.10, 0.3), (0.10, 0.5), (0.36, 0.62), (0.44, 0.8), (0.38, 0.78), (0, 0.66)], CAST, (0, cy, zt + 0.35), segs=10)
    flames(0, cy, zt + 1.08, 0.32, 0.8, 7, 4)
    anchor("smoke", (0, cy, zt + 2.6))


@asset("MZ_CineMarquesina", "Cinema de gran marquesina", "edifici", "madrid", budget=15000)
def cine_marquesina():
    """12 m d'ample, 4 m de fons, 17 m d'alt: marquesina de 3 m de volada, rètol vertical i vestíbul reculat transitable amb taquilla."""
    w, h, col = 12.0, 15.2, "MAT_KcConcretePale"
    e = w / 2
    strips = [rect_hole(s * u, 6.4, 0.75, 6.6) for s in (-1, 1) for u in (2.75, 3.85)]
    mouth = rect_hole(0, 0, 7.4, 3.7)
    pierced("s", -e, e, 0, 4.7, 0, "MAT_MarbleDark", [mouth], 0.35, None)
    pierced("s", -e, e, 4.7, h, 0, col, strips, 0.35)
    boxes("s", [(u, -0.27, 6.4 + 0.55 * k, 0.75, 0.05, 0.05) for u in (-3.85, -2.75, 2.75, 3.85) for k in range(1, 12)], FRAME)
    for u, z, m, hh in ((-2.75, 8.0, SHEET, 1.4), (3.85, 11.4, SHEET, 1.6), (2.75, 7.2, DARK, 1.5), (-3.85, 10.6, DARK, 1.2)):
        f("s", u, -0.24, z, 0.74, 0.06, hh, m, 0.0)
    # Plafó central acanalat que puja més enllà del terrat, amb un emblema solar de llautó
    for i, (a, t) in enumerate(((2.05, h + 1.1), (1.45, h + 1.9), (0.85, h + 2.6))):
        f("s", 0, 0.02 + 0.11 * i, (4.9 + t) / 2, 2 * a, 0.32 + 0.12 * i, t - 4.9, ("MAT_KcTileCream", col, "MAT_KcTileCream")[i], 0.02)
    boxes("s", [(u, 0.53, 9.0, 0.10, 0.10, 7.2) for u in (-0.6, -0.3, 0.0, 0.3, 0.6)], GOLD_)
    c = (0, h + 0.5)
    cyl(0.62, 0.12, place("s", 0, 0.56, c[1]), GOLD_, (pi / 2, 0, 0), 20)
    cyl(0.42, 0.16, place("s", 0, 0.56, c[1]), "MAT_KcMetalRed", (pi / 2, 0, 0), 16)
    bars([[place("s", 0.62 * cos(a), 0.54, c[1] + 0.62 * sin(a)), place("s", (1.55 if k % 2 else 1.15) * cos(a), 0.54, c[1] + (1.55 if k % 2 else 1.15) * sin(a))] for k, a in enumerate([pi * i / 8 for i in range(9)])], 0.09, GOLD_, 0.04, (0, 1, 0), caps=True)
    # Cantonades corbes i bandes horitzontals
    for s in (-1, 1):
        for z in (5.4, 13.6, 14.2, 14.8):
            f("s", s * 4.02, 0.04, z, 3.9, 0.16, 0.14, "MAT_KcMetalRed" if z > 14 else col, 0.0)
        f("s", s * 5.3, 0.02, 10.0, 0.7, 0.12, 6.6, "MAT_KcTileCream", 0.0)
    f("s", 0, -0.12, h + 0.42, w, 0.30, 0.84, col, 0.0)
    f("s", 0, -0.12, h + 0.87, w + 0.02, 0.42, 0.10, GOLD_, 0.0)
    party(w, h, front=0.35, collide=False)
    # Marquesina de cantells rodons
    def lip(k, o0=0.0):
        r = 0.9
        pts = [(-5.2 * k, 0.1)] + [(-5.2 * k + r - r * cos(a), -3.0 * k + r - r * sin(a)) for a in (0, pi / 6, pi / 3, pi / 2)]
        return pts + [(-x, y) for x, y in reversed(pts)]
    zm = 3.95
    prism(lip(1.0), zm, zm + 0.16, "MAT_KcMetalRed", 50)
    prism(lip(0.965), zm + 0.14, zm + 0.92, "MAT_KcMetalCream", 50)
    prism(lip(1.0), zm + 0.90, zm + 1.06, "MAT_KcMetalRed", 50)
    f("s", 0, 2.885, zm + 0.53, 7.6, 0.10, 0.70, "MAT_SignWhite", 0.0)
    boxes("s", [(0, 2.95, zm + z_, 7.6, 0.03, 0.03) for z_ in (0.53, 0.22)], DARK)
    text("HOY 6 TOROS 6", place("s", -0.4, 2.945, zm + 0.575), 0.26, DARK, 0.03, res=1)
    text("SIN PERDÓN", place("s", 0.5, 2.945, zm + 0.255), 0.24, "MAT_KcMetalRed", 0.03, res=1)
    bulbs = [(x, y) for x in [-4.4 + 0.8 * i for i in range(12)] for y in (-2.4, -1.6, -0.8)]
    boxes("s", [(x, -y, zm - 0.03, 0.13, 0.13, 0.08) for i, (x, y) in enumerate(bulbs) if i % 7 in (0, 2, 3)], WARM)
    boxes("s", [(x, -y, zm - 0.03, 0.13, 0.13, 0.08) for i, (x, y) in enumerate(bulbs) if i % 7 not in (0, 2, 3, 5)], DARK)
    for s in (-1, 1):
        add(bar3((s * 3.6, -2.5, zm + 1.0), (s * 3.3, -0.02, 7.6), 0.06, 0.06, CAST, 0.0))
        anchor("light", (s * 2.4, -1.5, 3.7))
    solid((10.2, 2.9, 1.0), (0, -1.45, zm + 0.5))
    # Rètol vertical
    X = 5.35
    f("s", X, 0.98, 10.3, 0.42, 1.30, 8.6, "MAT_KcMetalRed", 0.03)
    f("s", X, 0.98, 14.75, 0.34, 1.0, 0.6, GOLD_, 0.02)
    f("s", X, 1.10, 5.85, 0.30, 0.9, 0.5, GOLD_, 0.02)
    boxes("s", [(X, 0.18, z, 0.16, 0.4, 0.16) for z in (7.0, 10.0, 13.4)], CAST)
    for i, ch in enumerate("AURORA"):
        z = 13.05 - 1.30 * i
        for s in (-1, 1):
            if (i, s) in ((3, 1), (1, -1)):
                continue
            text(ch, (X + s * 0.215, -0.98, z), 0.98, "MAT_KcSignWhite" if i != 4 else WARM, 0.05, (pi / 2, 0.10 if i == 2 else 0, s * pi / 2), res=1)
    boxes("s", [(X + s * 0.215, 0.98 + q * 0.58, 6.6 + 0.62 * k, 0.05, 0.09, 0.09) for s in (-1, 1) for q in (-1, 1) for k in range(13) if (k * 5 + q) % 7 < 4], WARM)
    # Vestíbul reculat: portes, taquilla, cartelleres i sostre
    d = 1.75
    f("s", 0, -d - 0.05, 1.85, 7.5, 0.12, 3.7, "MAT_KcTileCream", 0.0)
    for s in (-1, 1):
        f("s", s * 3.76, -(d + 0.35) / 2, 1.85, 0.12, d - 0.33, 3.7, "MAT_KcTileCream", 0.0)
        solid((2.25, d + 0.1, 4.7), (s * 4.87, d / 2, 2.35))
    f("s", 0, -(d + 0.35) / 2, 3.74, 7.6, d - 0.33, 0.10, "MAT_KcTileCream", 0.0)
    f("s", 0, -d / 2 + 0.02, 0.02, 7.4, d, 0.05, "MAT_MarbleDark", 0.0)
    f("s", 0, -d + 0.02, 1.4, 5.0, 0.06, 2.8, DARK, 0.0)
    for i, u in enumerate((-1.86, -0.62, 0.62, 1.86)):
        if i == 2:
            with group((u + 0.58, d - 0.10, 0.02), (0, 0, -1.15)):
                leaf("s", -0.58, 0.0, 0, 1.12, 2.45, "MAT_BrassAged", "vidre", GOLD_)
        else:
            leaf("s", u, -d + 0.09, 0.03, 1.12, 2.45, "MAT_BrassAged", "vidre", GOLD_)
    boxes("s", [(u, -d + 0.10, 1.4, 0.12, 0.14, 2.8) for u in (-2.5, -1.24, 0.0, 1.24, 2.5)] + [(0, -d + 0.10, 2.66, 5.1, 0.16, 0.26)], GOLD_)
    anchor("door", (0.62, d - 0.2, 0), 0, 1.1, 2.45)
    solid((w, 4 - d, h), (0, d + (4 - d) / 2, h / 2))
    solid((w, d, h - 4.7), (0, d / 2, (h + 4.7) / 2))
    solid((7.4, d, 0.9), (0, d / 2, 4.2))
    turn([(0, 0), (0.62, 0), (0.62, 1.0), (0.68, 1.03), (0.68, 1.09), (0, 1.09)], "MAT_KcMetalRed", (-2.95, 0.72, 0.03), segs=14, angle=50)
    turn([(0.58, 1.05), (0.58, 2.05)], "MAT_GlassDirty", (-2.95, 0.72, 0.03), segs=14)
    turn([(0, 2.03), (0.66, 2.03), (0.70, 2.2), (0.55, 2.4), (0, 2.45)], GOLD_, (-2.95, 0.72, 0.03), segs=14, angle=40)
    solid((1.2, 1.2, 2.4), (-2.95, 0.72, 1.2))
    text("TAQUILLA", (-2.95, 0.02, 2.22), 0.13, DARK, 0.03, res=1)
    for s in (-1, 1):
        for u in (4.35, 5.35):
            f("s", s * u, 0.03, 2.05, 0.86, 0.10, 1.9, GOLD_, 0.0)
            f("s", s * u, 0.07, 2.05, 0.72, 0.05, 1.74, "MAT_ShelterPoster" if (s, u) != (1, 4.35) else DARK, 0.0)
    bull_mark("s", 4.35, 0.098, 2.1, 0.62, RED, 0.006)


@asset("MZ_BocaMetro", "Boca de metro", "infra", "madrid", budget=9000)
def boca_metro():
    """Boca de granit de 4,4 × 7,4 m amb marquesina de ferro i vidre. Baixa sis graons fins a z = -0,99: el terreny hi necessita un forat de 2,6 × 4,6 m; el fons és fosc."""
    w, y0, y1 = 2.6, -2.9, 1.3
    # Graons de granit gastats i caixa
    for i in range(6):
        z = -0.165 * (i + 1)
        f("s", 0, -(y0 + 0.15 + 0.32 * i), (z - 0.99) / 2 if i < 5 else -0.98, w, 0.34, max(0.02, z + 0.99) if i < 5 else 0.02, GRANITE, 0.0)
        f("s", 0, -(y0 + 0.03 + 0.32 * i), z - 0.02, w, 0.05, 0.045, PALE, 0.0) if i < 5 else None
        solid((w, 0.32, 0.12), (0, y0 + 0.15 + 0.32 * i, max(-0.93, z - 0.06)))
    f("s", 0, -(y0 + 1.9 + y1 + 1.1) / 2, -0.98, w, y1 + 1.1 - y0 - 1.9, 0.02, GRANITE, 0.0)
    solid((w, 3.4, 0.09), (0, 0.6, -0.94))
    for s in (-1, 1):
        # Murs de contenció i ampit massís amb passamà
        f("e" if s > 0 else "w", (y0 + y1) / 2 * (1), w / 2 + 0.24, -0.02, y1 - y0 + 0.02, 0.48, 1.94, GRANITE, 0.0)
        for k in range(3):
            f("e" if s > 0 else "w", y0 + 0.72 + 1.38 * k, w / 2 + 0.25, 0.42, 1.26, 0.54, 0.66, GRANITE, 0.025)
        f("e" if s > 0 else "w", (y0 + y1) / 2, w / 2 + 0.24, 1.0, y1 - y0 + 0.1, 0.66, 0.14, PALE, 0.02)
        solid((0.5, y1 - y0, 2.0), (s * (w / 2 + 0.24), (y0 + y1) / 2, 0.02))
        add(tube([(s * (w / 2 - 0.08), y0 + 0.1, 0.92), (s * (w / 2 - 0.08), y0 + 1.9, -0.05), (s * (w / 2 - 0.08), y1, -0.05)], 0.028, "MAT_BrassAged", 1, 7))
        for y, z in ((y0 + 0.35, 0.78), (y0 + 1.75, 0.03), (0.6, -0.05)):
            add(bar3((s * (w / 2 - 0.08), y, z), (s * (w / 2 + 0.02), y, z - 0.06), 0.03, 0.03, "MAT_BrassAged", 0.0))
        # Pilars de l'entrada amb fanal
        f("s", s * (w / 2 + 0.26), -y0 + 0.02, 0.76, 0.78, 0.78, 1.5, GRANITE, 0.03)
        f("s", s * (w / 2 + 0.26), -y0 + 0.02, 1.57, 0.94, 0.94, 0.16, PALE, 0.03)
        solid((0.8, 0.8, 1.6), (s * (w / 2 + 0.26), y0 - 0.02, 0.8))
        turn([(0, 0), (0.17, 0), (0.17, 0.08), (0.06, 0.18), (0.05, 1.0), (0.10, 1.08), (0, 1.1)], CAST, (s * (w / 2 + 0.26), y0 - 0.02, 1.64), segs=9)
        if s < 0:
            ball(0.19, (s * (w / 2 + 0.26), y0 - 0.02, 2.88), WARM, segs=12)
            anchor("light", (s * (w / 2 + 0.26), y0 - 0.02, 2.88))
        else:                             # el globus de la dreta és trencat
            turn([(0.09, 0), (0.17, 0.09), (0.185, 0.18), (0.13, 0.22)], "MAT_GlassDirty", (s * (w / 2 + 0.26), y0 - 0.02, 2.72), segs=10)
            fire_bowl(s * (w / 2 + 0.26), y0 - 0.02, 1.66, 0.30, 0.5, 3, n=5, light=False)
    # Cos del fons: portal d'arc amb la reixa mig alçada
    yb = y1 + 0.06
    hole = [arc_hole(0, 0.55, 2.1, None, -0.98)]
    add(wall("s", -w / 2 - 0.55, w / 2 + 0.55, -0.98, 2.55, -yb - 0.55, -yb + 0.06, GRANITE, hole, None, 0.0))
    arched("s", 0, 0.55, 2.1, -yb - 0.54, -yb + 0.055, GRANITE)
    archivolt("s", 0, 0.55, 2.1, -yb + 0.06, 0.30, 0.10, PALE, n=12)
    for s in (-1, 1):
        f("s", s * (w / 2 + 0.28), -yb - 1.55, 0.78, 0.54, 2.1, 3.53, GRANITE, 0.0)
        for k in range(4):
            f("e" if s > 0 else "w", yb + 1.45, w / 2 + 0.56, 0.35 + 0.6 * k, 2.2, 0.10, 0.54, GRANITE, 0.02)
        solid((0.55, 2.7, 3.5), (s * (w / 2 + 0.28), yb + 1.3, 0.78))
    f("s", 0, -yb - 2.5, 0.78, w + 1.1, 0.25, 3.53, GRANITE, 0.0)
    f("s", 0, -yb - 2.33, 0.6, w, 0.05, 3.1, DARK, 0.0)
    f("s", 0, -yb - 1.3, 2.44, w + 1.1, 2.6, 0.24, GRANITE, 0.0)
    solid((w + 1.1, 2.7, 0.8), (0, yb + 1.3, 2.2))
    solid((w, 0.2, 3.4), (0, yb + 1.7, 0.7))
    belt([(-w / 2 - 0.55, yb - 0.06), (w / 2 + 0.55, yb - 0.06), (w / 2 + 0.55, yb + 2.62), (-w / 2 - 0.55, yb + 2.62)], 2.50, ((0.0, 0.0), (0.10, 0.06), (0.24, 0.12), (0.28, 0.22), (0.0, 0.26)), PALE)
    f("s", 0, -yb - 1.3, 2.72, w + 0.9, 2.5, 0.14, GRANITE, 0.0)
    f("s", 0, -yb + 0.10, 2.06, 2.3, 0.10, 0.44, "MAT_KcTileCream", 0.012)
    text("METRO", place("s", 0, -yb + 0.175, 1.92), 0.30, "MAT_KcMetalRed", 0.06, res=2)
    bars([[place("s", u, -yb - 0.30, 0.15 + 0.03 * sin(u * 9)), place("s", u, -yb - 0.30, 1.0 + max(0, 1.05 ** 2 - u * u) ** 0.5 * 0.55)] for u in [-0.95 + 0.19 * i for i in range(11)]] +
         [[place("s", -1.0, -yb - 0.30, z), place("s", 1.0, -yb - 0.30, z)] for z in (0.25, 0.8)], 0.035, CAST)
    # Marquesina de ferro i vidre en ventall
    def leafy(u, v):
        x = (u - 0.5) * 2 * 2.25
        y = yb - 0.02 - 3.1 * v * (1 - 0.18 * (2 * u - 1) ** 2)
        return (x, y, 2.92 + 0.62 * v + 0.42 * (1 - (2 * u - 1) ** 2) * (0.4 + 0.6 * v))
    ribs_ = [k / 6 for k in range(7)]
    bars([[Vector(leafy(u, v / 6)) for v in range(7)] for u in ribs_] + [[Vector(leafy(u / 12, v)) for u in range(13)] for v in (0.0, 0.5, 1.0)], 0.07, "MAT_KcIronGreen", 0.09)
    for i in range(6):
        for j in range(2):
            if (i, j) in ((1, 1), (4, 0), (4, 1)):
                continue
            sheet(lambda a, b, i=i, j=j: Vector(leafy((i + 0.02 + 0.96 * a) / 6, (j + 0.02 + 0.96 * b) / 2)) + Vector((0, 0, 0.015)), 2, 2, 0.02, "MAT_GlassDirty" if (i + j) % 3 else "MAT_KcGlassFrost")
    for s in (-1, 1):
        add(tube([(s * 1.55, yb - 0.04, 1.9), (s * 1.55, yb - 0.8, 2.5), (s * 1.5, yb - 1.7, 3.22)], 0.045, "MAT_KcIronGreen", 4, 7))
        ring(0.24, 0.03, (s * 1.55, yb - 0.32, 2.72), "MAT_KcIronGreen", (0, pi / 2, 0), 12, 5)
        f("s", s * 1.55, -yb + 0.02, 2.86, 0.14, 0.14, 0.5, "MAT_KcIronGreen", 0.0)
    f("s", 0, -yb + 0.02, 2.90, 4.5, 0.10, 0.12, "MAT_KcIronGreen", 0.0)
    anchor("light", (0, yb - 0.4, 1.6))
    anchor("door", (0, y0, 0), 0, 2.4, 2.4)


@asset("MZ_BajosGranito", "Baixos de granit amb aparador saquejat", "modul", "madrid", budget=12000)
def bajos_granito():
    """Planta baixa de 8 × 4 m i 4,8 m d'alt: botiga transitable amb l'aparador rebentat. A sobre s'hi posa qualsevol planta de 8 m."""
    w, h, e = 8.0, PB, 4.0
    show, door = rect_hole(-1.35, 0.55, 4.0, 2.75), rect_hole(2.35, 0, 1.5, 3.3)
    add(wall("s", -e, e, 0, h, -0.45, 0, GRANITE, [show, door], None, 0.0))
    rusticated("s", -e, e, 0, 0.55, 3.55, GRANITE, 0.60, 0.10, [show, door], 2, long=1.3)
    f("s", -1.35, 0.03, 0.28, 4.0, 0.14, 0.54, GRANITE, 0.0)
    boxes("s", [(-3.68, 0.06, 0.28, 0.64, 0.24, 0.55), (1.12, 0.06, 0.28, 0.92, 0.24, 0.55), (3.55, 0.06, 0.28, 0.90, 0.24, 0.55)], GRANITE)
    # Rètol antic de vidre negre amb lletres daurades, unes quantes caigudes
    f("s", -0.35, 0.03, 3.98, 6.9, 0.14, 0.72, "MAT_MarbleDark", 0.012)
    boxes("s", [(-0.35, 0.09, 3.98 + q * 0.36, 7.0, 0.10, 0.06) for q in (-1, 1)] + [(-0.35 + q * 3.47, 0.09, 3.98, 0.06, 0.10, 0.76) for q in (-1, 1)], GOLD_)
    for i, ch in enumerate("SEDERÍAS"):
        if i not in (4, 6):
            text(ch, place("s", -2.65 + 0.66 * i, 0.12, 3.78 - (0.06 if i == 2 else 0)), 0.42, GOLD_, 0.04, (pi / 2, 0.22 if i == 2 else 0, 0), res=1)
    moulding("s", -e, e, 0.0, h - 0.36, CORNICE, PALE)
    # Aparador: marc de llautó, vidre estellat i lona
    u0, u1, z0, z1 = -3.35, 0.65, 0.55, 3.30
    boxes("s", [(-1.35, -0.14, z0 + 0.04, 4.0, 0.12, 0.08), (-1.35, -0.14, z1 - 0.04, 4.0, 0.12, 0.08), (-1.35, -0.14, 2.62, 4.0, 0.10, 0.07)] + [(u, -0.14, 1.92, 0.08, 0.12, 2.75) for u in (u0 + 0.04, -1.35, u1 - 0.04)], "MAT_BrassAged")
    for pts in (((u0 + 0.08, 0.63), (u0 + 1.0, 0.63), (u0 + 0.42, 0.95), (u0 + 0.55, 1.5), (u0 + 0.25, 1.35), (u0 + 0.08, 2.1)), ((-1.31, 0.63), (-0.5, 0.63), (-0.75, 0.82), (-1.0, 1.2), (-1.31, 1.05)),
                ((u1 - 0.08, 2.58), (u1 - 0.08, 1.2), (u1 - 0.35, 1.7), (u1 - 0.30, 2.15), (u1 - 0.95, 2.58)), ((u0 + 0.08, 2.67), (-1.39, 2.67), (-1.39, 3.21), (u0 + 0.08, 3.21))):
        add(flat("s", list(pts), -0.15, -0.135, "MAT_GlassDirty", "Vidre"))
    # Interior: terra de rajola, mostrador bolcat, prestatges buits, maniquí i rotlles de roba
    f("s", 0, -2.2, 0.02, w - 0.5, 3.5, 0.06, "MAT_KcTileCream", 0.0)
    solid((w, 4, 0.05), (0, 2, 0.02))
    for s in (-1, 1):
        f("s", s * (e - 0.13), -2.2, h / 2 - 0.12, 0.26, 3.6, h - 0.24, BRICK, 0.0)
        f("s", s * (e - 0.28), -2.2, 1.95, 0.06, 3.5, 3.9, "MAT_KcStuccoOchre", 0.0)
        solid((0.32, 4, h), (s * (e - 0.16), 2, h / 2))
    f("s", 0, -3.87, h / 2 - 0.12, w, 0.26, h - 0.24, BRICK, 0.0)
    f("s", 0, -3.71, 1.95, w - 0.6, 0.06, 3.9, "MAT_KcStuccoOchre", 0.0)
    solid((w, 0.35, h), (0, 3.85, h / 2))
    f("s", 0, -2.0, h - 0.13, w, 3.98, 0.25, CEMENT, 0.0)
    f("s", 0, -2.05, 4.0, w - 0.5, 3.3, 0.10, "MAT_KcStuccoOchre", 0.0)
    solid((w, 4, 0.9), (0, 2, h - 0.45))
    for a, b, z_, h_ in ((-e, u0, 0, h), (u1, 1.6, 0, h), (3.1, e, 0, h), (u0, u1, 0, 0.55), (u0, 3.1, 3.3, h)):
        solid((b - a, 0.45, h_ - z_), ((a + b) / 2, 0.225, (h_ + z_) / 2))
    for x in (-2.6, 0.2):
        boxes("s", [(x + q * 1.2, -3.45, 1.45, 0.07, 0.42, 2.9) for q in (-1, 1)] + [(x, -3.45, z, 2.4, 0.42, 0.05) for z in (0.12, 0.85, 2.3, 2.88)], JOINERY)
        add(L.box((2.36, 0.40, 0.045), (x, 3.42, 1.52), (0, 0.16 if x > 0 else -0.02, 0), mat_name=JOINERY, bevel=0.0))
        solid((2.5, 0.45, 2.9), (x, 3.45, 1.45))
    rng = Random(8)
    for k, m in enumerate((CAPOTE, "MAT_KcClothWhite", "MAT_KcClothPurple", "MAT_KcTarpBlue", CAPOTE)):
        cyl(0.075, 0.95, (-3.0 + 0.55 * k + (0.6 if k > 2 else 0), 3.42, 0.95), m, (0, pi / 2, 0.06 * (k - 2)), 9)
    with group((1.9, 2.55, 0.42), (0.0, 1.52, 0.25)):
        add(L.box((0.95, 1.9, 0.68), (0, 0, 0), mat_name=JOINERY, bevel=0.015))
        add(L.box((0.06, 2.0, 0.80), (0.50, 0, 0), mat_name="MAT_MarbleDark", bevel=0.01))
    solid((0.75, 1.95, 0.9), (1.9, 2.55, 0.45), 14)
    turn([(0, 0), (0.20, 0), (0.18, 0.03), (0.025, 0.05), (0.025, 0.82), (0.13, 0.86), (0.16, 1.0), (0.115, 1.16), (0.165, 1.38), (0.12, 1.5), (0.045, 1.55), (0.045, 1.64), (0, 1.66)], "MAT_KcClothWhite", (-2.45, 1.0, 0.05), segs=12, angle=50)
    with group((-0.5, 1.3, 0.17), (pi / 2 - 0.1, 0, 0.9)):
        turn([(0, -0.35), (0.13, -0.32), (0.16, -0.15), (0.115, 0.0), (0.165, 0.24), (0.05, 0.42), (0, 0.44)], "MAT_KcClothWhite", segs=12, angle=50)
    sheet(lambda a, b: (-0.9 + 1.5 * a, 1.0 + 1.2 * b + 0.1 * sin(a * 6), 0.07 + 0.05 * abs(sin(a * 9 + b * 4)) + 0.04 * sin(b * 11) ** 2), 14, 10, 0.012, "MAT_KcClothPurple")
    for k in range(7):
        add(L.box((rng.uniform(0.12, 0.3), rng.uniform(0.1, 0.25), 0.06), (rng.uniform(-3, 3), rng.uniform(0.7, 3.0), 0.08), (0, 0, rng.uniform(0, 3)), mat_name=(PLANK, "MAT_Cardboard", RUIN)[k % 3], bevel=0.0))
    # Porta esbotzada i la ratlla de la Horda
    with group((3.02, 0.36, 0.06), (0, 0, -1.25)):
        leaf("s", -0.70, 0.0, 0, 1.36, 2.55, "MAT_BrassAged", "vidre", GOLD_)
    boxes("s", [(2.35, -0.20, 2.68, 1.5, 0.12, 0.10)] + [(2.35 + q * 0.71, -0.20, 1.65, 0.08, 0.14, 3.3) for q in (-1, 1)], "MAT_BrassAged")
    anchor("door", (2.35, 0, 0), 0, 1.3, 2.55)
    bull_mark("s", 1.12, 0.105, 2.35, 0.62, RED, 0.006)
    add(bar3((-1.6, 1.9, 3.95), (-1.6, 1.9, 3.2), 0.02, 0.02, CAST, 0.0))
    ball(0.16, (-1.6, 1.9, 3.1), WARM, segs=10)
    anchor("light", (-1.6, 1.9, 2.95))


@asset("MZ_GrupoEscultorico", "Grup escultòric de terrat", "carrer", "madrid", budget=26000)
def grupo_escultorico():
    """Victòria en un carro tirat per dos cavalls encabritats, sobre un sòcol de 5 × 3 m que s'assenta en un terrat o en una plaça. 5,9 m d'alt."""
    b = "MAT_KcCopperGreen"
    f("s", 0, 0, 0.22, 5.2, 3.6, 0.44, GRANITE, 0.03)
    f("s", 0, 0, 0.86, 4.7, 3.1, 0.90, PALE, 0.02)
    belt([(-2.35, -1.55), (2.35, -1.55), (2.35, 1.55), (-2.35, 1.55)], 1.22, ((0.0, 0.0), (0.06, 0.05), (0.18, 0.10), (0.20, 0.20), (0.0, 0.24)), PALE)
    f("s", 0, 0, 1.36, 4.66, 3.06, 0.20, PALE, 0.0)
    for face, o, a in (("s", 1.56, 1.7), ("n", 1.56, 1.7), ("e", 2.36, 0.9), ("w", 2.36, 0.9)):
        f(face, 0, o, 0.86, 2 * a, 0.06, 0.52, GRANITE, 0.01)
    solid((5.2, 3.6, 0.44), (0, 0, 0.22))
    solid((4.7, 3.1, 1.0), (0, 0, 0.95))
    z = 1.44
    # Roques d'on surten els cavalls
    rng = Random(4)
    rocks = [L.sphere(0.5, (x, y, 0.05), mat_name=b, scale=(1.2, 0.9, 0.5), segments=10, rings=7) for x, y in ((-1.2, -0.1), (1.2, -0.1), (-0.6, 0.5), (0.6, 0.5), (0, 0.9), (0, -0.2))]
    sculpt(rocks + [L.sphere(0.34, (rng.uniform(-1.6, 1.6), rng.uniform(-0.5, 0.9), 0.08), mat_name=b, scale=(1, 1, 0.55), segments=8, rings=6) for _ in range(5)], b, (0, 0.15, z), 0, 1.0, 700, 0.05)
    for s, r_ in ((-1, 0.86), (1, 0.70)):
        add(posa(estatues.horse(b, r_, s * 0.30, s, 7300), (s * 1.05, -0.35, z + 0.10), s * 0.16, 1.12))
    # Carro: caixa corba, eix i dues rodes de radis
    with group((0, 0.75, z)):
        pts = [(0.78 * cos(a), 0.62 * sin(a)) for a in [pi + pi * i / 10 for i in range(11)]]
        sheet(lambda u, v: (0.80 * cos(pi + pi * u) * (1 + 0.08 * v), 0.66 * sin(pi + pi * u) * (1 + 0.10 * v), 0.62 + (0.62 + 0.28 * sin(pi * u)) * v), 14, 4, 0.05, b)
        add(L.box((1.5, 0.75, 0.10), (0, 0.05, 0.62), mat_name=b, bevel=0.0))
        add(L.box((1.2, 0.5, 0.60), (0, 0.10, 0.32), mat_name=b, bevel=0.0))
        cyl(0.06, 2.1, (0, 0.05, 0.52), b, (0, pi / 2, 0), 8)
        for s in (-1, 1):
            ring(0.50, 0.055, (s * 0.96, 0.05, 0.54), b, (0, pi / 2, 0), 20, 6)
            cyl(0.11, 0.16, (s * 0.96, 0.05, 0.54), b, (0, pi / 2, 0), 10)
            bars([[(s * 0.96, 0.05, 0.54), (s * 0.96, 0.05 + 0.5 * cos(a), 0.54 + 0.5 * sin(a))] for a in [tau * i / 8 for i in range(8)]], 0.05, b)
        add(bar3((0, -0.6, 0.55), (0, -1.6, 1.15), 0.09, 0.09, b, 0.0))
    # Victòria alada: ha perdut l'ala dreta i porta un trofeu de saquejador
    add(posa(estatues.victory(b, (-1,), 7300), (0, 0.80, z + 0.64), 0, 1.30))
    for s in (-1, 1):
        add(tube([(s * 0.30, 0.24, z + 2.33), (s * 0.55, -0.40, z + 2.3), (s * (0.95), -1.05, z + 2.55)], 0.018, CAST, 4, 5))
    add(tube([(0.26, 0.95, z + 2.62), (0.40, 1.02, z + 2.78), (0.44, 1.05, z + 2.98)], 0.022, RUST, 3, 5))
    hang([(-0.75, 0.10, z + 1.40), (0, -0.02, z + 1.62), (0.75, 0.10, z + 1.40)], 0.85, CAPOTE, folds=4, seed=6, torn=0.3, nv=4)
    flare = [(q * 0.98, -1.35, z + 0.0) for q in (-1, 1)]
    for x, y, zz in flare:
        fire_bowl(x, y, zz, 0.24, 0.42, int(x * 3), n=5)
