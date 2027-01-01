"""Hospital Universitari de Terrassa: mòduls per muntar blocs de quatre plantes i els seus rètols.

REGLES DE LA GRAELLA (coordenades de Godot, amb y amunt)
--------------------------------------------------------
- Tram de 8 m, planta baixa de 4,8 m i tres plantes de 3,2 m: terrat a y = 14,4 i ampit fins a 15,4.
- **Façanes** (`HUT_Facana`, `HUT_FacanaVella`, `HUT_Entrada`): l'origen és al mig de la base, al pla de fora, i van
  0,42 m cap endins. Un bloc de `n` × `m` trams centrat a C té les de davant a C.z + 4m amb gir 0, les de darrere a
  C.z - 4m amb gir 180, les de llevant a C.x + 4n amb gir 90 i les de ponent a C.x - 4n amb gir -90. L'entrada en val dues.
- **Cantonada** (`HUT_Cantonada`): l'origen és a l'aresta de fora. Amb gir 0 va a la de davant i ponent (x mínima, z màxima);
  amb 90, a la de davant i llevant; amb 180, a la de darrere i llevant; amb -90, a la de darrere i ponent.
- **Cobertes** (`HUT_Coberta`, `HUT_CobertaTecnica`): una casella de 8 × 8 a y = 14,4; l'origen és al mig de la vora de
  davant i va cap enrere (z = 0 a -8).
- L'edifici és buit i no s'hi entra: la porta de l'entrada porta a una altra escena (`SceneDoor` a l'ancoratge `door`).
"""
import bmesh

from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import P  # noqa: F401
from kit_lib import text as words
from kit_modulos import SEAMLESS, _loosen
from mz_parts import PLANKG, SHEET, bars, boxes, lights, pierced, ruin_windows, sills

SEAMLESS += ["HUT_Facana", "HUT_Entrada", "HUT_Cantonada"]

CON, COND = "MAT_KcHutConcrete", "MAT_KcHutConcreteDark"
ALU, PANEL, BLUE, SHELL = "MAT_KcHutAlu", "MAT_KcHutPanel", "MAT_KcHutBlue", "MAT_KcHutShell"
FROST = "MAT_KcGlassFrost"
LETTER = "Barlow-SemiBold.ttf"
BAY, PB, FL, N = 8.0, 4.8, 3.2, 3
TOP = PB + N * FL
CAP = TOP + 1.0
DEEP = 0.30                      # del pla de la paret al vidre
WIN_W, WIN_H, SILL = 1.50, 1.80, 0.80


def unworn(obj):
    """Separa les cares d'una peça que arriba a la junta amb el mòdul del costat: així el desgast de cantell no la dibuixa.

    `_loosen` desa cap on mira cada cara, i aquestes malles surten sense orientar: primer s'orienten. La paret foradada
    no té darrere; si queda del revés, es gira sencera."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    front = min(v.co.y for v in bm.verts)
    if sum(q.normal.y * q.calc_area() for q in bm.faces if all(v.co.y < front + 1e-4 for v in q.verts)) > 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    _loosen(obj)


def plain(face, rows, mat):
    """Caixes que arriben fins a la junta amb el mòdul del costat: cantells nets i sense desgast."""
    boxes(face, rows, mat)
    unworn(P[-1])


def backing(u0, u1, z0=0.0, z1=CAP):
    """Tancament fosc del darrere: l'edifici no és transitable, però no s'hi ha de veure a través."""
    plain("s", [((u0 + u1) / 2, -0.40, (z0 + z1) / 2, u1 - u0, 0.04, z1 - z0)], DARK)


def crowning(u0, u1):
    """Faixa del terrat, ampit i cavallet."""
    c, w = (u0 + u1) / 2, u1 - u0
    plain("s", [(c, -0.06, TOP + 0.45, w, 0.28, 0.90)], CON)
    plain("s", [(c, 0.05, TOP - 0.08, w, 0.46, 0.46)], CON)
    plain("s", [(c, -0.06, CAP - 0.04, w, 0.40, 0.08)], ALU)


def upper(u0, u1, seed=0, worn=0.0):
    """Tres plantes de finestres en graella entre costelles de formigó, trams de 2 m."""
    n = round((u1 - u0) / 2)
    us = [u0 + 2 * i + 1 for i in range(n)]
    holes, plates = [], []
    for k in range(N):
        for i, u in enumerate(us):
            z = PB + FL * k + SILL + WIN_H / 2
            if (i + 2 * k) % 4 == 1:     # finestra estreta amb plafó de color al costat
                holes.append((u + 0.33, z, 0.84, WIN_H))
                plates.append((u - 0.43, 0.005, z, 0.62, 0.05, WIN_H))
            else:
                holes.append((u, z, WIN_W, WIN_H))
    pierced("s", u0, u1, PB, TOP, 0, CON, holes, DEEP, GLASS, None, ())
    unworn(P[-2])
    boxes("s", plates, PANEL)
    boxes("s", [(u, 0.035, z + q, w - 0.06, 0.02, 0.03) for u, _, z, w, _, h in plates for q in (-0.45, 0.0, 0.45)], PANEL)
    rng = Random(seed)
    whole = ruin_windows("s", holes, 0, seed, DEEP, worn, (PLANKG, SHEET, DARK, DARK)) if worn else holes
    wide = [h for h in whole if h[2] > 1]
    lights("s", wide, 0, DEEP, ALU, 2, 1)
    lights("s", [h for h in whole if h[2] < 1], 0, DEEP, ALU, 1, 1)
    sills("s", holes, 0, ALU, 0.07, 0.04, 0.05)
    # Persianes a mitja alçada, cadascuna com la va deixar algú
    for u, z, w, h in whole:
        if rng.random() < 0.42:
            add(blind("s", u, -DEEP + 0.115, z + h / 2 - 0.005, w - 0.03, h * rng.choice((0.25, 0.4, 0.6, 0.85)), SHELL, 0.12))
    # Costelles; les dels caps fan mitja amplada i es completen amb les del mòdul del costat
    boxes("s", [(u0 + 2 * i, 0.10, (PB + TOP) / 2, 0.20, 0.28, TOP - PB - 0.1) for i in range(1, n)], CON)
    plain("s", [(u, 0.10, (PB + TOP) / 2, 0.10, 0.28, TOP - PB - 0.1) for u in (u0 + 0.05, u1 - 0.05)], CON)
    # Forjats: el de la planta baixa vola i fa ombra
    c, w = (u0 + u1) / 2, u1 - u0
    plain("s", [(c, 0.06, PB - 0.05, w, 0.60, 0.50)], CON)
    plain("s", [(c, 0.03, PB + FL * k - 0.02, w, 0.22, 0.26) for k in range(1, N)], CON)
    # Lames de sol damunt de cada finestra, entre costelles
    lost = {rng.randrange(len(holes) * 3) for _ in range(round(len(holes) * 3 * worn * 0.6))}
    slats, at = [], 0
    for h in holes:
        u = us[min(range(n), key=lambda i: abs(us[i] - h[0]))]
        for q in range(3):
            if at not in lost:
                slats.append((u, 0.13 + 0.035 * q, h[1] + WIN_H / 2 + 0.06 - 0.11 * q, 1.81, 0.13, 0.022))
            at += 1
    boxes("s", slats, ALU)
    return holes


def ground(u0, u1, seed=0, worn=0.0):
    """Planta baixa enretirada: sòcol fosc, finestrals i pilars vistos. Trams de 4 m."""
    n = round((u1 - u0) / 4)
    holes = [(u0 + 4 * i + 2, 2.42, 3.20, 3.00) for i in range(n)]
    pierced("s", u0, u1, 0, PB - 0.25, -0.08, CON, holes, DEEP - 0.04, GLASS, None, ())
    unworn(P[-2])
    c, w = (u0 + u1) / 2, u1 - u0
    plain("s", [(c, -0.06, 0.30, w, 0.14, 0.60)], COND)
    whole = ruin_windows("s", holes, -0.08, seed, DEEP - 0.04, worn, (PLANKG, SHEET)) if worn else holes
    lights("s", whole, -0.08, DEEP - 0.04, ALU, 3, 1)
    boxes("s", [(u, -0.27, z + 0.78, w_ - 0.1, 0.06, 0.06) for u, z, w_, h in whole], ALU)
    sills("s", holes, -0.08, ALU, 0.07, 0.04, 0.05)
    if n > 1:
        boxes("s", [(u0 + 4 * i, 0.03, 2.30, 0.50, 0.34, 4.60) for i in range(1, n)], CON)
    plain("s", [(u, 0.03, 2.30, 0.25, 0.34, 4.60) for u in (u0 + 0.125, u1 - 0.125)], CON)


def spall(u, o, z, r, seed, mat=COND):
    """Recobriment saltat: clap rugós i dues barres rovellades al descobert."""
    rng = Random(seed)
    pts = [(u + r * rng.uniform(0.7, 1.15) * cos(tau * i / 9), z + r * 0.6 * rng.uniform(0.7, 1.15) * sin(tau * i / 9)) for i in range(9)]
    add(flat("s", pts, o - 0.03, o + 0.007, mat))
    bars([[place("s", u - r * 0.75, o + 0.012, z + q * r), place("s", u + r * 0.75, o + 0.016, z + q * r + 0.015)] for q in (-0.2, 0.2)], 0.018, RUST)


def facade(seed, worn):
    upper(-4, 4, seed, worn)
    ground(-4, 4, seed + 5, worn)
    crowning(-4, 4)
    backing(-4, 4)
    solid((BAY, 0.42, CAP), (0, 0.21, CAP / 2))


@asset("HUT_Facana", "Hospital · façana, tram de 8 m", "modul", "terrassa", budget=9000)
def facana():
    """Tram de 8 × 15,4 m que es repeteix exacte en X: planta baixa de 4,8 m i tres plantes de 3,2 m amb finestres en graella, lames de sol i plafons de color. Terrat a z = 14,4."""
    facade(3, 0.0)
    downpipe("s", -3.55, 0.20, 4.5, 0.15, ZINC, 0.055)


@asset("HUT_FacanaVella", "Hospital · façana malmesa, tram de 8 m", "modul", "terrassa", budget=10000)
def facana_vella():
    """Com HUT_Facana però amb finestres tapiades amb taulons i xapa, lames caigudes i formigó saltat; alterneu-la amb l'altra perquè no es noti la repetició."""
    facade(11, 0.34)
    for u, o, z, r, s in ((-1.3, 0.36, PB - 0.04, 0.34, 1), (2.5, 0.28, TOP - 0.05, 0.36, 2), (0.55, 0.14, PB + FL - 0.01, 0.17, 3), (3.1, 0.14, PB + 2 * FL - 0.02, 0.17, 4)):
        spall(u, o, z, r, s)


@asset("HUT_Cantonada", "Hospital · pilar de cantonada", "modul", "terrassa", budget=1500)
def cantonada():
    """Pilar de 0,86 m de costat i 15,5 d'alt que tapa la trobada de dues façanes; l'origen és l'aresta de fora i l'edifici queda cap a +X i +Y."""
    a, b = -0.38, 0.48
    c, w = (a + b) / 2, b - a
    add(L.box((w, w, CAP + 0.06), (c, c, (CAP + 0.06) / 2), mat_name=CON, bevel=0.03, segs=1))
    for z in (PB - 0.05, PB + FL - 0.02, PB + 2 * FL - 0.02, TOP - 0.08):      # juntes de les peces prefabricades
        add(L.box((w + 0.012, w + 0.012, 0.03), (c, c, z), mat_name=DARK, bevel=0.0))
    add(L.box((w + 0.03, w + 0.03, 0.62), (c, c, 0.31), mat_name=COND, bevel=0.015, segs=1))
    add(L.box((w + 0.08, w + 0.08, 0.08), (c, c, CAP + 0.09), mat_name=ALU, bevel=0.01, segs=1))
    solid((w, w, CAP), (c, c, CAP / 2))


def door_leaf(u, o, w, h, hinge):
    """Fulla de porta de vestíbul: marc d'alumini, vidre, barra d'empènyer i sòcol d'acer."""
    boxes("s", [(u + s * (w / 2 - 0.045), o, h / 2, 0.09, 0.05, h) for s in (-1, 1)]
          + [(u, o, z, w - 0.18, 0.05, t) for z, t in ((h - 0.05, 0.10), (0.06, 0.12))], ALU)
    f("s", u, o - 0.004, h / 2, w - 0.17, 0.016, h - 0.2, GLASS, 0.0)
    f("s", u, o + 0.014, 0.26, w - 0.17, 0.03, 0.30, STEEL, 0.0)
    f("s", u, o + 0.016, 1.42, w - 0.17, 0.02, 0.10, FROST, 0.0)
    x = u - hinge * (w / 2 - 0.16)
    pipe([place("s", x, o + 0.02, 0.85), place("s", x, o + 0.085, 0.88), place("s", x, o + 0.085, 1.62), place("s", x, o + 0.02, 1.65)], 0.016, STEEL, 0.03, 8, 2)


def planter(x, y, seed):
    """Jardinera de formigó amb mates seques."""
    add(L.box((2.0, 0.80, 0.52), (x, y, 0.26), mat_name=CON, bevel=0.03, segs=1))
    add(L.box((1.78, 0.58, 0.04), (x, y, 0.515), mat_name="MAT_KcEarth", bevel=0.0))
    rng = Random(seed)
    for i in range(16):
        q, a = (x + rng.uniform(-0.75, 0.75), y + rng.uniform(-0.2, 0.2)), rng.random() * tau
        r, t = rng.uniform(0.10, 0.28), rng.uniform(0.25, 0.70)
        pipe([(*q, 0.50), (q[0] + r * 0.3 * cos(a), q[1] + r * 0.3 * sin(a), 0.52 + t * 0.6), (q[0] + r * cos(a), q[1] + r * sin(a), 0.52 + t)], 0.011, "MAT_KcDryLeaf", 0.05, 4, 2, 0.003)
    solid((2.0, 0.80, 0.6), (x, y, 0.3))


NAME = "Hospital Universitari de Terrassa"


@asset("HUT_Entrada", "Hospital · entrada principal amb marquesina", "edifici", "terrassa", budget=24000)
def entrada():
    """Ocupa dos trams (16 m) i encaixa amb HUT_Facana pels dos costats. Vestíbul vidrat de 8 m amb dues portes dobles, mur cortina a les plantes i marquesina de 12 × 4,4 m (pas lliure de 3,5 m) amb el nom en lletres de volum."""
    X = 4.0
    for s in (-1, 1):
        a, b = sorted((s * X, s * 8.0))
        upper(a, b, 21 + s, 0.12)
        ground(a, b, 30 + s, 0.0)
    crowning(-8, 8)
    backing(-8, 8)
    # Mur cortina de les tres plantes, dins d'un marc de formigó
    zc, hc = (PB + TOP) / 2, TOP - PB
    f("s", 0, -0.14, zc, 2 * X - 0.02, 0.04, hc, GLASS, 0.0)
    for s in (-1, 1):
        f("s", s * X, 0.16, zc + 0.1, 0.36, 0.52, hc + 0.1, CON, 0.02)
    f("s", 0, 0.15, TOP - 0.10, 2 * X + 0.34, 0.50, 0.56, CON, 0.02)
    us = [-X + 2 * X * i / 5 for i in range(1, 5)]
    boxes("s", [(u, -0.06, zc, 0.07, 0.15, hc) for u in us], ALU)
    rows, cell = [], []
    for k in range(N):
        z = PB + FL * k
        rows += [(0, -0.07, z + q, 2 * X - 0.34, 0.12, 0.06) for q in (0.86, 2.56)]
        cell += [(u, z) for u in [-X + 2 * X * (i + 0.5) / 5 for i in range(5)]]
    boxes("s", rows, ALU)
    wide = 2 * X / 5 - 0.075
    boxes("s", [(u if abs(u) < 3 else u * 0.975, -0.105, z + 0.415, wide - (0.16 if abs(u) > 3 else 0), 0.035, 0.825) for u, z in cell], PANEL)
    rng = Random(8)
    for u, z in cell:      # vidres perduts, persianes interiors
        w, c = wide - (0.16 if abs(u) > 3 else 0), u if abs(u) < 3 else u * 0.975
        p = rng.random()
        if p < 0.16:
            f("s", c, -0.108, z + 1.71, w, 0.02, 1.63, DARK, 0.0)
            for q in (-1, 1):      # esquerdes de vidre que encara s'aguanten al marc
                add(flat("s", [(c + q * w / 2, z + 0.90), (c + q * w * rng.uniform(0.1, 0.3), z + 0.90), (c + q * w * 0.36, z + 1.15), (c + q * w * 0.42, z + rng.uniform(1.5, 2.2)), (c + q * w / 2, z + 2.3)][::q], -0.10, -0.09, GLASS))
        elif p < 0.28:
            f("s", c, -0.10, z + 1.71, w, 0.03, 1.63, PLANKG, 0.0)
        elif p < 0.62:
            add(blind("s", c, -0.10, z + 2.52, w - 0.01, 1.6 * rng.choice((0.3, 0.5, 0.75)), SHELL, 0.12))
    # Forjat sobre el vestíbul i mur cortina de la planta baixa
    f("s", 0, 0.06, PB - 0.05, 2 * X - 0.36, 0.56, 0.50, CON, 0.0)
    o = -0.20
    f("s", 0, o - 0.06, 2.27, 2 * X - 0.02, 0.03, 4.54, GLASS, 0.0)
    for s in (-1, 1):
        f("s", s * X, 0.03, 2.30, 0.50, 0.46, 4.60, CON, 0.02)
    dw, dh, doors = 1.05, 2.45, (-1.25, 1.25)
    posts = [-3.72, -2.36, -0.14, 0.14, 2.36, 3.72]
    boxes("s", [(u, o, 2.27, 0.08, 0.14, 4.54) for u in posts], ALU)
    boxes("s", [(0, o + 0.004, z, 7.5, 0.13, 0.08) for z in (dh + 0.06, 3.50, 4.48)] + [(s * 3.04, o + 0.004, z, 1.30, 0.13, 0.08) for s in (-1, 1) for z in (0.05, 1.05)], ALU)
    boxes("s", [(s * 3.04, o - 0.02, 0.55, 1.28, 0.04, 0.94) for s in (-1, 1)], PANEL)
    for d in doors:
        for s in (-1, 1):
            door_leaf(d + s * (dw / 2 + 0.004), o + 0.01, dw - 0.008, dh, s)
        anchor("door", (d, -o, 0), 0, 2 * dw, dh)
    f("s", 0, 0.05, 0.012, 2 * X - 0.52, 0.56, 0.024, STEEL, 0.0)
    # Marquesina: llosa volada sobre dos pilars rodons i dos tirants, faixa blava i lletres
    x0, out, zb, zt = 6.0, 4.4, 3.5, 3.92
    add(L.box((2 * x0, out - 0.1, 0.34), (0, -out / 2 - 0.02, zb + 0.20), mat_name=CON, bevel=0.02, segs=1))
    add(L.box((2 * x0 - 0.3, out - 0.5, 0.03), (0, -out / 2 - 0.02, zt - 0.04), mat_name=ASPHALT, bevel=0.0))
    fz, fh = 3.91, 0.92
    f("s", 0, out - 0.02, fz, 2 * x0 + 0.10, 0.10, fh, BLUE, 0.01)
    for face in "ew":
        f(face, -out / 2 - 0.02, x0, fz, out - 0.10, 0.10, fh, BLUE, 0.01)
    for z in (fz - fh / 2, fz + fh / 2):
        boxes("s", [(0, out - 0.02, z, 2 * x0 + 0.16, 0.16, 0.05)], ALU)
        boxes("e", [(-out / 2 - 0.02, x0, z, out - 0.18, 0.16, 0.05)], ALU)
        boxes("w", [(-out / 2 - 0.02, x0, z, out - 0.18, 0.16, 0.05)], ALU)
    words(NAME, (0.45, -out - 0.045, fz - 0.16), 0.44, SHELL, 0.05, res=4, font=LETTER)
    for a, b in ((0.56, 0.19), (0.19, 0.56)):       # creu sanitària
        f("s", -5.45, out + 0.045, fz, a, 0.05 if a > b else 0.052, b, SHELL, 0.0)
    for sx in (-1, 1):
        x, y = sx * 5.2, -out + 0.75
        add(L.cylinder(0.17, zb + 0.04, (x, y, (zb + 0.04) / 2), mat_name=CON, segments=18))
        add(L.cylinder(0.20, 0.5, (x, y, 0.25), mat_name=COND, segments=18))
        add(L.cylinder(0.24, 0.05, (x, y, zb), mat_name=ALU, segments=18))
        solid((0.36, 0.36, zb), (x, y, zb / 2))
        # Tirants que aguanten el vol des de les costelles
        bars([[(sx * X, -0.40, 7.2), (sx * X, -out + 0.5, zt - 0.06)]], 0.06, STEEL)
        add(L.cylinder(0.11, 0.10, (sx * X, -0.44, 7.22), (pi / 2, 0, 0), mat_name=STEEL, segments=12))
    # Llums encastats al sostre de la marquesina
    for x in (-3.6, 0, 3.6):
        box((1.8, 0.26, 0.03), (x, -2.2, zb + 0.022), ALU, 0)
        box((1.7, 0.16, 0.03), (x, -2.2, zb + 0.012), FROST, 0)
        anchor("light", (x, -2.2, zb - 0.15))
    anchor("sign", (0.45, -out - 0.08, fz), 0, 9.6, 0.5)
    for s in (-1, 1):
        planter(s * 3.35, -0.95, 5 + s)
        anchor("npc", (s * 2.9, -2.6, 0))
    solid((16.0, 0.42, CAP), (0, 0.21, CAP / 2))
    solid((2 * x0, out, 0.9), (0, -out / 2, zb + 0.45))


def roof():
    add(L.box((BAY, BAY, 0.25), (0, 4.0, -0.125), mat_name=COND, bevel=0.0))
    add(L.box((BAY, BAY, 0.03), (0, 4.0, 0.012), mat_name=ASPHALT, bevel=0.0))
    for q in (-2, 0, 2):        # solapaments de la tela asfàltica
        add(L.box((0.10, BAY, 0.012), (q, 4.0, 0.03), mat_name=COND, bevel=0.0))
    solid((BAY, BAY, 0.25), (0, 4.0, -0.125))


@asset("HUT_Coberta", "Hospital · coberta plana de 8 × 8 m", "modul", "terrassa", budget=1500)
def coberta():
    """Casella de terrat transitable: poseu-la a z = 14,4 amb l'origen a la línia de façana; va de y = 0 a 8 cap enrere."""
    roof()
    for x, y in ((-2.9, 5.6),):
        turn([(0.13, 0), (0.13, 0.55), (0.24, 0.56), (0.24, 0.66), (0, 0.74)], ZINC, (x, y, 0.02), segs=14)
    add(L.box((0.34, 0.34, 0.015), (1.0, 2.0, 0.032), mat_name="MAT_KcCastIron", bevel=0.0))


@asset("HUT_CobertaTecnica", "Hospital · coberta amb sala de màquines", "modul", "terrassa", budget=9000)
def coberta_tecnica():
    """La mateixa casella amb una pantalla de lames de 5,6 × 4,8 m i 2,6 d'alt que tanca climatitzadores, conductes i dues xemeneies: trenca la línia del terrat vista des del carrer."""
    roof()
    x0, y0, y1, h = 2.8, 2.0, 6.8, 2.5
    for face, e, c, o in (("s", x0, 0, -y0), ("n", x0, 0, y1), ("e", (y1 - y0) / 2, (y0 + y1) / 2, x0), ("w", (y1 - y0) / 2, (y0 + y1) / 2, x0)):
        m = 4
        boxes(face, [(c - e + 2 * e * i / m, o - 0.06, h / 2, 0.09, 0.09, h) for i in range(m + (face in "sn"))], STEEL)
        gone = {"s": 7, "e": 3}.get(face, -1)
        boxes(face, [(c, o, 0.34 + 0.165 * i, 2 * e - (0 if face in "sn" else 0.07), 0.045, 0.105) for i in range(13) if i != gone], ALU)
    for x in (-1.3, 1.3):
        box((1.9, 2.7, 1.55), (x, 4.4, 0.90), SHELL, 0.03)
        box((1.7, 2.5, 0.16), (x, 4.4, 0.09), STEEL, 0)
        for y in (3.75, 5.05):
            turn([(0.50, 0), (0.50, 0.26), (0.46, 0.26), (0.46, 0.06), (0, 0.06)], STEEL, (x, y, 1.66), segs=18)
            for k in range(5):
                a = tau * k / 5
                box((0.40, 0.13, 0.02), (x + 0.24 * cos(a), y + 0.24 * sin(a), 1.80), DARK, 0, (0.35, 0, a))
            cyl(0.07, 0.16, (x, y, 1.78), DARK, segs=10)
        boxes("s", [(x, -3.04, 0.45 + 0.13 * i, 1.6, 0.03, 0.06) for i in range(9)], DARK)
    box((0.76, 0.50, 0.46), (0, 4.4, 1.28), ZINC, 0.01)
    for x in (-0.28, 0.28):
        turn([(0.17, 0), (0.17, 3.3), (0.21, 3.32), (0.21, 3.42), (0.13, 3.42), (0.13, 3.0), (0, 3.0)], ZINC, (x, 6.15, 0.02), segs=14)
        box((0.5, 0.5, 0.10), (x, 6.15, 0.07), COND, 0)
    solid((2 * x0, y1 - y0, h), (0, (y0 + y1) / 2, h / 2))


@asset("HUT_Placa", "Hospital · placa de paret amb el nom", "carrer", "terrassa", prop=True, budget=600)
def placa():
    """Placa esmaltada de 3,20 × 0,80 m, en català i amb el castellà petit a sota; l'origen és a la paret, a la vora de baix. Pengeu-la en un pany llis."""
    w, h = 3.2, 0.8
    for s in (-1, 1):
        for z in (0.16, h - 0.16):
            f("s", s * 1.2, 0.02, z, 0.10, 0.06, 0.10, STEEL, 0.0)
    f("s", 0, 0.055, h / 2, w + 0.02, 0.03, h + 0.02, ALU, 0.004)
    boxes("s", [(0, 0.068, z, w + 0.06, 0.05, 0.03) for z in (-0.005, h + 0.005)] + [(s * (w / 2 + 0.015), 0.068, h / 2, 0.03, 0.05, h - 0.02) for s in (-1, 1)], ALU)
    picture(w, h, (0, -0.076, h / 2), "MAT_KcHutPlaca")
    solid((w, 0.09, h), (0, -0.045, h / 2))


@asset("HUT_Totem", "Hospital · tòtem del recinte", "carrer", "terrassa", prop=True, budget=1500)
def totem():
    """Monòlit de 3,5 m per a l'accés: nom i direccions en català i castellà a la cara de davant (Urgències, dreta; Entrada i Consultes, endavant; Hospitalització i Aparcament, esquerra). El darrere és xapa llisa."""
    w, h, z0 = 1.6, 3.2, 0.30
    add(L.box((2.1, 0.9, 0.16), (0, 0, 0.06), mat_name=COND, bevel=0.02, segs=1))
    add(L.box((w - 0.12, 0.16, 0.30), (0, 0, 0.26), mat_name=STEEL, bevel=0.0))
    add(L.box((w + 0.02, 0.24, h + 0.02), (0, 0, z0 + h / 2), mat_name=BLUE, bevel=0.012, segs=1))
    for s in (-1, 1):
        add(L.box((0.07, 0.29, h + 0.06), (s * (w / 2 + 0.03), 0, z0 + h / 2), mat_name=ALU, bevel=0.01, segs=1))
    add(L.box((w + 0.16, 0.31, 0.05), (0, 0, z0 + h + 0.04), mat_name=ALU, bevel=0.01, segs=1))
    boxes("n", [(0, 0.125, z0 + h * q, w - 0.02, 0.02, 0.03) for q in (0.33, 0.66)], ALU)
    picture(w, h, (0, -0.1275, z0 + h / 2), "MAT_KcHutTotem")
    solid((w + 0.1, 0.3, h + 0.3), (0, 0, (h + 0.3) / 2))
    solid((2.1, 0.9, 0.12), (0, 0, 0.06))
