"""Hospital Universitari de Terrassa: trams de tota la fondària per muntar el bloc, cos d'entrada, marquesina i lletres.

Es posen en fila sobre X, amb l'origen al mig de la façana de davant (y = 0) i l'edifici cap enrere fins a y = 14. El
darrere també és façana: girada 180° i moguda 14 m, una peça fa de l'altre cap. Les mides són a `hut_parts.py` i els
trams esfondrats a `hut_ruina.py`.
"""
import os

from PIL import ImageFont

from hut_parts import *  # noqa: F401,F403
from hut_parts import P  # noqa: F401
from kit_lib import MODELS

NAME = "Hospital Universitari de Terrassa"
SEAMLESS += ["HUT_Tram", "HUT_Escala", "HUT_Testera"]


def bay_block(seed, worn, lost):
    for face, o in (("s", 0), ("n", DEPTH)):
        facade(face, -4, 4, o, seed + (face == "n") * 7, worn, lost=lost)
    for s in (-1, 1):
        party_wall(4.0, s)
    terrace(-4, 4)
    solid((BAY, DEPTH, LID), (0, DEPTH / 2, LID / 2))


@asset("HUT_Tram", "Hospital de Terrassa · tram de 8 m", "modul", "terrassa", budget=14000)
def tram():
    """Tram de 8 × 14 m i 33,7 d'alt: planta baixa de 4,5 m, vuit plantes de 3,3 i la de lames fosques. Davant i darrere són façana i es repeteix exacte en X."""
    bay_block(3, 0.10, 0.03)
    downpipe("s", -3.72, 0.05, LID - 0.2, 0.15, ZINC, 0.06)


@asset("HUT_TramVell", "Hospital de Terrassa · tram malmès de 8 m", "modul", "terrassa", budget=15000)
def tram_vell():
    """Com HUT_Tram, amb moltes finestres rebentades o tapiades, lames caigudes i trossos de façana saltats fins al totxo; alterneu-los."""
    bay_block(17, 0.42, 0.28)
    rng = Random(4)
    for u, z, r in ((-2.0, PB + FL * 4 + 0.35, 0.62), (2.1, PB + FL * 6 + 0.3, 0.75), (0.0, PB + FL * 2 + 2.95, 0.55), (-1.6, PB + 0.35, 0.5), (1.9, PB + FL * 3 + 0.32, 0.45)):
        scar(u, z, r, rng)
    for u, z, r, s in ((0.1, PB + FL * 7 + 0.0, 0.30, 2), (-3.2, PB + FL * 5, 0.26, 3)):
        spall(u, 0.06, z, r, s)


def scar(u, z, r, rng):
    """Clapa d'arrebossat caigut: totxo a la vista amb una vora de morter trencat."""
    n = 14
    ring = [(u + r * rng.uniform(0.7, 1.15) * cos(tau * i / n) * 1.35, z + r * rng.uniform(0.7, 1.1) * sin(tau * i / n) * 0.62) for i in range(n)]
    add(flat("s", ring, -0.05, 0.012, CREAM))
    add(flat("s", [(u + (a - u) * 0.9, z + (b - z) * 0.88) for a, b in ring], -0.05, 0.019, "MAT_KcBrickSooty"))


@asset("HUT_Escala", "Hospital de Terrassa · escala entre ales", "modul", "terrassa", budget=6000)
def escala():
    """Nucli de 4 m que separa les dues ales: un tall de vidre fosc de dalt a baix entre dues pilastres, un pam més alt que els trams i amb la creu al capdamunt. A +X hi va l'ala avançada, amb la façana 1,6 m més endavant: el retorn de paret ja és aquí."""
    top = CAP + 0.25
    for face, o in (("s", 0), ("n", DEPTH)):
        d = -1 if face == "n" else 1
        plain(face, [(s * 1.45, o - 0.18, top / 2, 1.10, 0.44, top) for s in (-1, 1)], RENDER)
        f(face, 0, o - 0.18, (ROOF + 1.1 + top) / 2, 1.80, 0.43, top - ROOF - 1.1, RENDER, 0.0)
        f(face, 0, o - 0.42, (ROOF + 1.1) / 2, 1.82, 0.05, ROOF + 1.1, GLASS, 0.0)
        f(face, 0, o - 0.52, (ROOF + 1.1) / 2, 1.82, 0.05, ROOF + 1.1, DARK, 0.0)
        rows = [(0, o - 0.35, 0.9 + 1.1 * i, 1.80, 0.10, 0.07) for i in range(29)]
        boxes(face, rows + [(u, o - 0.36, (ROOF + 1.1) / 2, 0.07, 0.08, ROOF + 1.1) for u in (-0.86, 0, 0.86)], ALU)
        rng = Random(9 + d)
        for i in range(29):
            for u in (-0.43, 0.43):
                p = rng.random()
                if p < 0.26:
                    f(face, u, o - 0.385, 1.45 + 1.1 * i, 0.78, 0.02, 1.02, DARK if p < 0.17 else SHEET, 0.0)
        plain(face, [(0, o - 0.14, top + 0.035, 4.0, 0.60, 0.07)], ALU)
    for a, b in ((1.15, 0.36), (0.36, 1.15)):      # la creu de l'hospital, verdosa com la de debò
        f("s", 0, 0.085, ROOF + 2.05, a, 0.10 if a > b else 0.104, b, PANEL, 0.0)
    for s in (-1, 1):
        party_wall(2.0, s)
    # L'ala de +X avança 1,6 m: el retorn de la seva paret, i darrere el d'aquest nucli
    f("e", -0.80, 1.945, CAP / 2, 1.58, 0.10, CAP, RENDER, 0.0)
    f("e", 13.21, 1.965, CAP / 2, 1.56, 0.13, CAP, RENDER, 0.0)
    for k in range(N):
        boxes("e", [(-0.80, 1.995, PB + FL * k + 0.02, 1.58, 0.03, 0.07)], CREAM)
    terrace(-2, 2)
    solid((4.0, DEPTH, LID), (0, DEPTH / 2, LID / 2))


@asset("HUT_Testera", "Hospital de Terrassa · cap del bloc", "modul", "terrassa", budget=9000)
def testera():
    """Cap de 4 m amb una lògia fosca a cada planta; tanca el bloc per -X. Per a l'altre extrem, gireu-la 180° i moveu-la 14 m enrere."""
    for face, o in (("s", 0), ("n", DEPTH)):
        holes = [(0.25, PB + FL * k + 1.62, 2.5, 2.35) for k in range(N)]
        obj = pierced(face, -2, 2, 0, ROOF - 0.12, o, RENDER, holes, 1.3, None, None, ())
        unworn(obj, face)
        f(face, 0.25, o - 1.32, PB + FL * N / 2, 2.6, 0.05, FL * N, DARK, 0.0)
        rows = [(0.25, o - 0.13, PB + FL * k + 0.90, 2.5, 0.12, 0.90) for k in range(N) if k not in (3, 6)]
        boxes(face, rows, RENDER)
        boxes(face, [(0.25, o - 0.12, z + 0.50, 2.5, 0.18, 0.06) for _, _, z, *_ in rows], CREAM)
        boxes(face, [(0.25, o - 1.28, PB + FL * k + 1.25, 1.1, 0.08, 1.55) for k in range(N)], SHELL)
        boxes(face, [(0.25 + 0.27 * s, o - 1.235, PB + FL * k + 1.3, 0.44, 0.03, 1.3) for k in range(N) for s in (-1, 1)], GLASS)
        for k in (3, 6):                # l'ampit ha caigut i queda la barana torta
            z = PB + FL * k + 0.5
            bars([[place(face, -1.0, o - 0.10, z + 0.85), place(face, 0.3, o + 0.10, z + 0.72), place(face, 1.5, o - 0.05, z + 0.15)]], 0.05, "MAT_Rust")
        plain(face, [(0, o + 0.012, PB + FL * k + 0.02, 4.0, 0.05, 0.07) for k in range(N)], CREAM)
        plain(face, [(0, o + 0.015, 0.35, 4.0, 0.11, 0.70)], COND)
        crowning(face, -2, 2, o, 5)
    # Costat llarg: mur cec amb una filera de finestres estretes i la planta de lames
    side = [(y, PB + FL * k + 1.78, 0.9, 1.30) for k in range(N) for y in (4.6, 9.4)]
    pierced("w", 0.02, DEPTH - 0.02, 0, ROOF - 0.12, 2.0, RENDER, side, DEEP, GLASS, None, ())
    f("w", DEPTH / 2, 1.60, ROOF / 2, DEPTH - 0.9, 0.04, ROOF, DARK, 0.0)
    glazing("w", side, 2.0, 12, 0.3)
    sills("w", side, 2.0, CREAM, 0.07, 0.05, 0.07)
    boxes("w", [(DEPTH / 2, 2.012, PB + FL * k + 0.02, DEPTH + 0.06, 0.05, 0.07) for k in range(N)], CREAM)
    f("w", DEPTH / 2, 2.015, 0.35, DEPTH + 0.13, 0.11, 0.70, COND, 0.0)
    crowning("w", 0.41, DEPTH - 0.41, 2.0, 6)
    party_wall(2.0, 1)
    terrace(-1.6, 2)
    solid((4.0, DEPTH, LID), (0, DEPTH / 2, LID / 2))


@asset("HUT_Podi", "Hospital de Terrassa · cos d'entrada amb aletes", "edifici", "terrassa", budget=38000)
def podi():
    """Cos baix de 36 × 14 m i 13,4 d'alt que es clava 2 m dins de l'ala avançada: caixa de formigó cremós amb una ranura de 35 aletes sobre una planta baixa vidrada, 3 m enretirada. Dues portes dobles ancorades al mig i el nom en blau a dalt a l'esquerra."""
    X, Z0, Z1, TOP = 18.0, 4.6, 13.4, 13.4
    a0, a1 = 6.9, 11.5
    # Caixa: panells de baix i de dalt, caps i llosa vista des de sota
    f("s", 0, -0.45, (Z0 + a0) / 2, 2 * X, 0.9, a0 - Z0, CREAM, 0.03)
    f("s", 0, -0.45, (a1 + TOP) / 2, 2 * X, 0.9, TOP - a1, CREAM, 0.03)
    for s in (-1, 1):
        add(flat("s", [(s * X, a0 - 0.02), (s * (X - 1.0), a0 - 0.02), (s * (X - 1.55), a1 + 0.02), (s * X, a1 + 0.02)][::s], -0.9, -0.002, CREAM))
        f("e" if s > 0 else "w", 7.45, X - 0.25, (Z0 + TOP) / 2, 13.1, 0.5, TOP - Z0, CREAM, 0.02)
        boxes("e" if s > 0 else "w", [(3.5 * i + 2.6, X + 0.004, (Z0 + TOP) / 2, 0.04, 0.02, TOP - Z0 - 0.1) for i in range(4)], DARK)
    f("s", 0, -7.5, Z0 + 0.2, 2 * X - 0.9, 13.0, 0.4, COND, 0.0)
    f("s", 0, -7.5, TOP - 0.45, 2 * X - 0.9, 13.0, 0.3, COND, 0.0)
    f("s", 0, -7.5, TOP - 0.285, 2 * X - 0.9, 13.0, 0.03, ASPHALT, 0.0)
    boxes("s", [(-X + 4 * i, 0.003, z, 0.035, 0.02, h) for i in range(1, 9) for z, h in (((Z0 + a0) / 2, a0 - Z0 - 0.1), ((a1 + TOP) / 2, TOP - a1 - 0.1))], DARK)
    # Ranura: vidre, montants i aletes, unes quantes trencades
    f("s", 0, -0.86, (a0 + a1) / 2, 2 * X - 1.6, 0.04, a1 - a0, GLASS, 0.0)
    f("s", 0, -1.3, (a0 + a1) / 2, 2 * X - 1.0, 0.04, a1 - a0, DARK, 0.0)
    boxes("s", [(0, -0.82, z, 2 * X - 2.1, 0.07, 0.07) for z in (a0 + 0.9, a0 + 3.2)], ALU)
    rng, rows, n = Random(6), [], 35
    span = X - 1.75
    for i in range(n):
        u, zc, h = -span + 2 * span * i / (n - 1), (a0 + a1) / 2, a1 - a0 + 0.04
        if i in (9, 24, 25):            # només en queda el monyó de dalt o de baix
            keep = (1.7, 0.9, 2.3)[(9, 24, 25).index(i)]
            up = i != 24
            z = (a1 - keep / 2) if up else (a0 + keep / 2)
            box((0.34, 0.66, keep), (u, 0.42, z), CREAM, 0.0)
            end = z + (-keep / 2 if up else keep / 2)
            add(chunk(rng, (0.35, 0.66, 0.35), COND, (u, 0.42, end), rough=0.06))
            bars([[(u + q, 0.3 + abs(q), end), (u + q * 1.4, 0.15, end + (-0.5 if up else 0.5)), (u + q * 3, -0.05 - abs(q), end + (-0.9 if up else 0.8))] for q in (-0.1, 0.02, 0.11)], 0.024, "MAT_Rust", sides=3)
            continue
        rows.append((u, -0.42, zc, 0.34, 0.66, h))
    boxes("s", rows, CREAM)
    for i in range(0, n - 1):            # plafons i forats al vidre, entre aletes
        u, p = -span + 2 * span * (i + 0.5) / (n - 1), rng.random()
        if p < 0.38:
            f("s", u, -0.835, a0 + (0.45 if p < 0.2 else 2.05), 0.56, 0.02, 0.86 if p < 0.2 else 2.24, SHELL if p < 0.1 else DARK, 0.0)
    # Coronament esberlat
    f("s", 0, -0.45, TOP + 0.03, 2 * X + 0.06, 0.98, 0.06, ALU, 0.0)
    for u, z, r, s in ((-15.6, 5.3, 0.55, 1), (4.3, 12.6, 0.60, 2), (11.2, 5.0, 0.42, 3), (15.0, 12.2, 0.5, 4), (-3.0, 6.3, 0.34, 5)):
        spall(u, 0.0, z, r, s)
    words(NAME, (-17.3, -0.05, 12.05), 0.62, "MAT_KcHutBlue", 0.08, align="LEFT", res=3, font=LETTER)
    anchor("sign", (-9.0, -0.1, 12.3), 0, 16.0, 0.7)
    # Planta baixa: vidriera enretirada, pilars i vestíbul fosc
    y, o = 3.0, -3.0
    f("s", 0, -3.14, Z0 / 2, 2 * X - 0.8, 0.04, Z0, GLASS, 0.0)
    f("s", 0, -3.9, Z0 / 2, 2 * X - 0.8, 0.05, Z0, DARK, 0.0)
    dw, dh, doors = 1.05, 2.45, (-1.4, 1.4)
    posts = [u for u in [-X + 0.45 + 2.34 * i for i in range(16)] if abs(u) > 3.2] + [-2.52, -0.28, 0.28, 2.52]
    boxes("s", [(u, o, Z0 / 2, 0.09, 0.14, Z0) for u in posts], ALU)
    boxes("s", [(s * (X + 2.5) / 2, o + 0.004, z, X - 3.0, 0.13, 0.08) for s in (-1, 1) for z in (0.06, 0.9, 3.0)] + [(0, o + 0.004, z, 5.0, 0.13, 0.09) for z in (dh + 0.06, 3.2)], ALU)
    cells = sorted(posts)
    for a, b in zip(cells, cells[1:]):
        if b < -2.5 or a > 2.5:
            p, c, w = rng.random(), (a + b) / 2, b - a - 0.1
            if p < 0.45:
                f("s", c, o - 0.08, 1.95, w, 0.03, 2.05, PLANKG if p < 0.2 else SHEET if p < 0.32 else DARK, 0.0)
            f("s", c, o - 0.06, 0.48, w, 0.04, 0.78, PANEL, 0.0)
    for d in doors:
        for s in (-1, 1):
            door_leaf(d + s * (dw / 2 + 0.004), o + 0.01, dw - 0.008, dh, s)
        anchor("door", (d, y, 0), 0, 2 * dw, dh)
    f("s", 0, o + 0.45, 0.012, 2 * X - 1.0, 0.9, 0.024, STEEL, 0.0)
    f("s", 0, o + 0.03, 3.9, 5.0, 0.10, 0.9, BLUE, 0.0)       # faixa de l'entrada, amb la H
    boxes("s", [(-1.9, o + 0.095, 3.9, 0.11, 0.05, 0.56), (-1.55, o + 0.095, 3.9, 0.11, 0.05, 0.56), (-1.725, o + 0.095, 3.9, 0.26, 0.046, 0.11)], SHELL)
    words("Entrada", (0.55, -o * 1.0 - 0.09, 3.68), 0.42, SHELL, 0.03, res=3, font=LETTER)
    for s in (-1, 1):
        f("e" if s > 0 else "w", 8.5, X - 0.3, Z0 / 2, 11.0, 0.36, Z0, CREAM, 0.0)
        for u in (5.0, 10.0, 15.0):
            box((0.62, 0.62, Z0), (s * u, 0.95, Z0 / 2), CREAM, 0.02)
            box((0.68, 0.68, 0.9), (s * u, 0.95, 0.45), COND, 0.01)
            solid((0.64, 0.64, Z0), (s * u, 0.95, Z0 / 2))
    for x in (-7.5, 0, 7.5):
        box((1.8, 0.26, 0.05), (x, 1.9, Z0 - 0.02), ALU, 0)
        box((1.7, 0.16, 0.03), (x, 1.9, Z0 - 0.05), FROST, 0)
        anchor("light", (x, 1.9, Z0 - 0.25))
    for s in (-1, 1):
        anchor("npc", (s * 3.3, 1.4, 0))
    solid((2 * X, DEPTH, TOP - Z0), (0, DEPTH / 2, (Z0 + TOP) / 2))
    solid((2 * X, DEPTH - 3.0, Z0), (0, 3.0 + (DEPTH - 3.0) / 2, Z0 / 2))


def canopy(x0, x1, seed):
    """Llosa plana de 5 m amb la vora alta i l'angle de fora arrodonit."""
    r, y0, y1, pts = 1.1, 0.0, -5.0, []
    pts = [(x0, y0), (x0, y1 + r)] + [(x0 + r - r * cos(a), y1 + r - r * sin(a)) for a in (pi / 6, pi / 3)] + [(x0 + r, y1), (x1, y1), (x1, y0)]
    prism(pts, 3.45, 4.10, CREAM)
    prism([(x + (0.25 if x == x0 else -0.25 if x == x1 else 0.1), y + (0.25 if y < -2 else -0.1)) for x, y in pts], 4.06, 4.13, ASPHALT)
    solid((x1 - x0, 5.0, 0.68), ((x0 + x1) / 2, -2.5, 3.79))
    prism([(x + (0.35 if x == x0 else -0.35 if x == x1 else 0.15), y + (0.35 if y < -2 else -0.2)) for x, y in pts], 3.38, 3.47, COND)


def post(x, y, h=3.42):
    box((0.50, 0.50, h), (x, y, h / 2), SHELL, 0.02)
    box((0.56, 0.56, 1.25), (x, y, 0.625), COND, 0.015)
    solid((0.5, 0.5, h), (x, y, h / 2))


@asset("HUT_Marquesina", "Hospital de Terrassa · marquesina", "modul", "terrassa", prop=True, budget=6000)
def marquesina():
    """Sostre pla de 14 × 5 m (pas lliure de 3,4) sobre pilars quadrats blancs amb el peu fosc; va de y = 0 cap a -5, arrambat al cos d'entrada, i té un banc a sota."""
    canopy(-7, 7, 2)
    for x in (-5.8, -1.9, 1.9, 5.8):
        post(x, -4.2)
        post(x, -0.9)
    for x in (-3.85, 3.85):
        box((1.8, 0.26, 0.05), (x, -2.5, 3.36), ALU, 0)
        box((1.7, 0.16, 0.03), (x, -2.5, 3.33), FROST, 0)
        anchor("light", (x, -2.5, 3.15))
    for u, z, r, s in ((-4.4, 3.62, 0.34, 1), (3.1, 3.95, 0.30, 2), (6.3, 3.6, 0.28, 3)):
        with group((0, -5.0, 0)):
            spall(u, 0.0, z, r, s)
    boxes("s", [(0, 1.0 + 0.14 * i, 0.46, 2.6, 0.11, 0.05) for i in range(4)], "MAT_KcPlanksGrey")
    boxes("s", [(u, 1.2, 0.22, 0.08, 0.5, 0.43) for u in (-1.0, 1.0)], COND)
    solid((2.6, 0.55, 0.48), (0, -1.2, 0.24))


@asset("HUT_Lletres", "Hospital de Terrassa · lletres del terrat", "modul", "terrassa", budget=24000)
def lletres():
    """Nom en lletres blanques d'1,85 m sobre una bastida de 40 m: poseu-la al terrat (z = 33,1). Unes quantes lletres han girat i una penja, però es llegeix sencer."""
    h, z0 = 1.85, 2.3
    ttf = ImageFont.truetype(os.path.join(MODELS, "..", "fonts", LETTER), 1000)
    k = h / 690.0
    total = ttf.getlength(NAME) * k
    bent = {3: (8, 0.0), 12: (-13, -0.14), 21: (9, 0.0), 29: (-24, -0.52)}
    for i, c in enumerate(NAME):
        if c == " ":
            continue
        u = ttf.getlength(NAME[:i]) * k - total / 2
        tilt, drop = bent.get(i, (0, 0.0))
        words(c, (u, -0.16, z0 + drop), h, "MAT_KcHutLetter", 0.16, (pi / 2, radians(-tilt), 0), align="LEFT", res=3, font=LETTER)
    half = total / 2 + 0.4
    n = 12
    us = [-half + 2 * half * i / n for i in range(n + 1)]
    boxes("s", [(0, 0.06, z, 2 * half, 0.05, 0.05) for z in (z0 + 0.3, z0 + 1.1)] + [(0, 0.06, z0 - 0.45, 2 * half, 0.09, 0.09)], STEEL)
    bars([[(u, 0.06, 0), (u, 0.06, z0 + 1.2)] for u in us], 0.08, STEEL)
    bars([[(u, 1.5, 0.05), (u, 0.10, z0 + 0.95)] for u in us] + [[(a, 0.08, 0.1), (b, 0.08, z0 - 0.5)] for a, b in list(zip(us, us[1:]))[::3]], 0.07, "MAT_Rust")
    boxes("s", [(u, -0.75, 0.06, 0.34, 1.9, 0.12) for u in us], COND)
    solid((2 * half, 0.4, z0 + 1.2), (0, 0.05, (z0 + 1.2) / 2))


@asset("HUT_Terrat", "Hospital de Terrassa · instal·lacions del terrat", "modul", "terrassa", budget=6000)
def terrat():
    """Conjunt de 5 × 4 m per al terrat (z = 33,1): caseta de màquines, parabòlica, antenes i un dipòsit tombat."""
    box((2.6, 2.2, 2.3), (-0.9, 0.6, 1.15), CREAM, 0.02)
    box((2.9, 2.5, 0.12), (-0.9, 0.6, 2.34), COND, 0.0)
    box((0.9, 0.05, 1.9), (-0.9, -0.52, 0.98), PANEL, 0.0)
    boxes("e", [(0.6, 0.415, 1.4 + 0.11 * i, 1.2, 0.05, 0.06) for i in range(6)], LOUVRE)
    with group((1.7, -0.4, 1.35), (radians(-48), 0, radians(24))):
        turn([(0, 0), (0.45, 0.06), (0.80, 0.21), (0.95, 0.33), (0.93, 0.36), (0.78, 0.24), (0.44, 0.09), (0, 0.03)], SHELL, (0, 0, 0), segs=20)
        bars([[(0.9 * cos(a), 0.9 * sin(a), 0.33), (0, 0, 0.95)] for a in (0.3, 2.4, 4.5)], 0.03, STEEL, sides=3)
    pipe([(1.7, -0.3, 0), (1.7, -0.3, 1.3)], 0.06, STEEL, 0.05, 8)
    for x, y, h, s in ((0.1, 1.3, 7.2, 1), (-1.9, 1.3, 5.4, 2), (1.9, 1.3, 3.2, 3)):
        antenna(x, y, 0 if x > 1 else 2.3 if x < 0.3 else 0, h - (2.3 if x < 0.3 else 0), s)
    with group((1.9, 0.9, 0.5), (0, pi / 2, 0.4)):
        turn([(0, -0.6), (0.48, -0.6), (0.5, -0.55), (0.5, 0.55), (0.48, 0.6), (0, 0.66)], ZINC, (0, 0, 0), segs=18)
    solid((2.6, 2.2, 2.3), (-0.9, 0.6, 1.15))
