"""Senyals de trànsit i de carretera, cartells de fusta i casolans, tanques, pissarres i taulers d'anuncis.

Els cartells impresos (`cartell_*.jpg`) els pinta `res_cartells_posters.ps1`."""
import random
from math import cos, pi, sin, tau

import bmesh
import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cyl, group, pipe, ring, settle, sheet, turn
from mathutils import Euler, Matrix, Vector
from pilot_car import loft, new_object
from res_retols_lib import (BLACK, BRASS, COND, DECO, FACE, FAT, GILL, GILLX, GILT, GOLD, HAND, IRON, ROMAN, RUST, SCRIPT, SHADOW, SIGN, SLAB, STEEL,
                            TWCEN, ZINC, arc, both, chain, channel, grow, letters, oval, rim, rrect, screws, slab, tube)

FAMILY = "retols"
WHITE, RED, BLUE, CREAM = "MAT_RvPaintWhite", "MAT_FnPaintRed", "MAT_FnEnamelBlue", "MAT_RvPaintCream"
WOOD, PLANK, CONC = "MAT_RvBarkBrown", "MAT_RvWoodGrey", "MAT_RvConcrete"
MANU = "segoeprb.ttf"


def uvsheet(fn, nu, nv, mat, uvfn=lambda u, v: (u, v)):
    """Làmina impresa amb la forma de `fn(u, v)`; u d'esquerra a dreta, v de baix a dalt."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rows = [[bm.verts.new(fn(i / nu, j / nv)) for i in range(nu + 1)] for j in range(nv + 1)]
    for j in range(nv):
        for i in range(nu):
            ks = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
            f = bm.faces.new([rows[b][a] for a, b in ks])
            for loop, (a, b) in zip(f.loops, ks):
                loop[uv].uv = uvfn(a / nu, b / nv)
    obj = new_object(bm, "Paper", mat)
    L._shade(obj, 80.0)
    return add(obj)


# --- Senyals de trànsit --------------------------------------------------------
Y0 = -0.040   # cara de la xapa, davant del pal
S = 0.0018    # gruix de cada capa de pintura


def _hole(x, z, r=0.013, y=Y0 - 3 * S):
    """Forat de bala amb la vora esquinçada."""
    turn([(r, 0.0005), (r * 1.5, 0.0), (r * 0.9, 0.0035), (r * 0.5, 0.001)], RUST, (x, y, z), FACE, 9)
    cyl(r * 0.8, 0.004, (x, y - 0.0004, z), SHADOW, FACE, 9)


def layer(pts, i, mat):
    slab(pts, Y0 - i * S, S + 0.0015, mat)


def tri(r, up=True, k=0.16):
    """Triangle de cantells rodons."""
    out = []
    for i in range(3):
        a = pi / 2 + i * tau / 3 + (0 if up else pi)
        c = (cos(a) * r * (1 - k * 2), sin(a) * r * (1 - k * 2))
        out += [(c[0] + cos(a + d) * r * k, c[1] + sin(a + d) * r * k) for d in (-1.05, -0.5, 0, 0.5, 1.05)]
    return out


def octagon(r):
    return [(cos(pi / 8 + i * pi / 4) * r, sin(pi / 8 + i * pi / 4) * r) for i in range(8)]


def stop():
    layer(octagon(0.41), 0, WHITE)
    layer(octagon(0.385), 1, RED)
    letters("STOP", (0, Y0 - S + 0.001, 0), WHITE, 0.245, 0.62, 0.0030, GILL, 2, 1.04)


def give_way():
    with group((0, 0, -0.06)):
        layer(tri(0.52, False, 0.08), 0, RED)
        layer(tri(0.36, False, 0.05), 1, WHITE)
    letters("CEDA", (0, Y0 - S + 0.001, 0.075), BLACK, 0.055, None, 0.0030, GILL, 2)
    letters("EL PASO", (0, Y0 - S + 0.001, 0.0), BLACK, 0.045, None, 0.0030, GILL, 2)


def no_entry():
    layer(oval(0.33, 0.33, 40), 0, WHITE)
    layer(oval(0.315, 0.315, 40), 1, RED)
    layer(rrect(0.46, 0.105, 0.012, 3), 2, WHITE)


def no_parking():
    layer(oval(0.33, 0.33, 40), 0, RED)
    layer(oval(0.262, 0.262, 40), 1, "MAT_RvPlasticBlue")
    d = [(-0.21, 0.172), (-0.172, 0.21), (0.21, -0.172), (0.172, -0.21)]
    layer(d, 2, RED)


def limit(n="40"):
    layer(oval(0.33, 0.33, 40), 0, RED)
    layer(oval(0.262, 0.262, 40), 1, WHITE)
    letters(n, (0, Y0 - S + 0.001, 0), BLACK, 0.21, 0.40, 0.0030, GILL, 3)


def way(turned=0.0):
    layer(oval(0.33, 0.33, 40), 0, WHITE)
    layer(oval(0.315, 0.315, 40), 1, "MAT_RvPlasticBlue")
    c, s = cos(turned), sin(turned)
    a = [(-0.045, -0.21), (0.045, -0.21), (0.045, 0.04), (0.135, 0.04), (0.0, 0.22), (-0.135, 0.04), (-0.045, 0.04)]
    layer([(x * c + z * s, z * c - x * s) for x, z in a], 2, WHITE)


def danger(kind):
    with group((0, 0, -0.06)):
        layer(tri(0.48, True, 0.08), 0, RED)
        layer(tri(0.345, True, 0.05), 1, WHITE)
    y = Y0 - S + 0.001
    if kind == "!":
        slab([(-0.022, 0.115), (-0.012, -0.055), (0.012, -0.055), (0.022, 0.115)], y - 0.003, 0.003, BLACK)
        cyl(0.021, 0.003, (0, y - 0.0015, -0.105), BLACK, FACE, 14)
    elif kind == "curva":
        q = [(-0.045, -0.165), (-0.045, -0.06), (-0.02, 0.0), (0.03, 0.03), (0.045, 0.06)]
        left = grow(q + [(q[-1][0], q[-1][1])], 0)[:0]
        w = 0.020
        side = [(x - w, z) for x, z in q[:3]] + [(0.012, 0.055), (0.024, 0.085)] + [(-0.004, 0.10), (0.075, 0.135), (0.088, 0.045), (0.063, 0.062)] + [(0.045, 0.008), (0.015, -0.02), (-0.045 + w, -0.07), (-0.045 + w, -0.165)]
        slab(left + side, y - 0.003, 0.003, BLACK)
    else:   # pas a nivell sense barreres: locomotora
        for pts in ([(-0.13, -0.09), (0.10, -0.09), (0.10, -0.025), (-0.035, -0.025), (-0.035, 0.055), (-0.13, 0.055)], [(0.045, -0.026), (0.085, -0.026), (0.092, 0.035), (0.038, 0.035)], [(0.095, -0.09), (0.145, -0.115), (0.095, -0.115)]):
            slab(pts, y - 0.003, 0.003, BLACK)
        for x in (-0.09, -0.02, 0.05):
            cyl(0.027, 0.0038, (x, y - 0.0019, -0.115), BLACK, FACE, 14)
        for x, z, r in ((0.05, 0.065, 0.018), (0.015, 0.090, 0.024)):
            cyl(r, 0.003, (x, y - 0.0015, z), BLACK, FACE, 12)


def square(kind):
    layer(rrect(0.60, 0.60, 0.045, 4), 0, WHITE)
    layer(rrect(0.57, 0.57, 0.035, 4), 1, "MAT_RvPlasticBlue")
    if kind == "H":
        letters("H", (0, Y0 - S + 0.001, 0.04), WHITE, 0.33, None, 0.0030, GILL, 2)
        letters("HOSPITAL", (0, Y0 - S + 0.001, -0.215), WHITE, 0.052, 0.44, 0.0030, GILL, 2, 1.1)
    elif kind == "tren":
        layer(rrect(0.27, 0.30, 0.05, 4, 0, 0.055), 2, WHITE)
        layer(rrect(0.20, 0.10, 0.015, 3, 0, 0.105), 3, "MAT_RvPlasticBlue")
        for s in (-1, 1):
            cyl(0.021, 0.003, (s * 0.078, Y0 - 2 * S - 0.0007, -0.045), "MAT_RvPlasticBlue", FACE, 14)
            slab([(s * 0.07, -0.105), (s * 0.10, -0.105), (s * 0.15, -0.165), (s * 0.115, -0.165)], Y0 - 2 * S, S + 0.0015, WHITE)
        letters("ESTACIÓN", (0, Y0 - S + 0.001, -0.225), WHITE, 0.050, 0.44, 0.0030, GILL, 2, 1.1)
    else:
        layer([(0, 0.23), (-0.24, -0.20), (0.24, -0.20)], 2, WHITE)
        y = Y0 - 2 * S
        cyl(0.026, 0.0035, (0.008, y - 0.001, 0.095), BLACK, FACE, 14)
        for pts in ([(-0.012, 0.062), (0.024, 0.060), (0.030, -0.030), (-0.016, -0.026)], [(-0.012, -0.022), (0.012, -0.030), (-0.030, -0.095), (-0.062, -0.150), (-0.084, -0.140), (-0.052, -0.085)],
                    [(0.004, -0.028), (0.030, -0.028), (0.048, -0.090), (0.086, -0.142), (0.066, -0.155), (0.026, -0.098)], [(-0.012, 0.060), (-0.062, 0.010), (-0.052, 0.000), (-0.010, 0.036)],
                    [(0.024, 0.058), (0.072, 0.012), (0.063, 0.002), (0.026, 0.034)]):
            slab(pts, y - 0.0025, 0.004, BLACK)
        for i in range(5):
            slab([(-0.19 + i * 0.082, -0.192), (-0.15 + i * 0.082, -0.192), (-0.146 + i * 0.076, -0.166), (-0.178 + i * 0.076, -0.166)], y - 0.0016, 0.0025, BLACK)


def on_post(face, half=0.33, h=2.45, lean=None, holes=(), seed=0):
    """Pal galvanitzat amb la senyal; `lean` = (altura del plec, gir x, gir y, gir z) per als torts."""
    cz = h - half - 0.03
    turn([(0, 0.0), (0.13, 0.0), (0.12, 0.035), (0.07, 0.060), (0.033, 0.066), (0, 0.066)], CONC, segs=16)
    zb, rot = (h * 0.5, (0, 0, 0)) if lean is None else (lean[0], lean[1:])
    top = Euler((rot[0], rot[1], 0)).to_matrix() @ Vector((0, 0, h - zb))
    pipe([(0, 0, 0.03), (0, 0, zb), (top.x, top.y, zb + top.z)] if lean else [(0, 0, 0.03), (0, 0, h)], 0.030, ZINC, 0.16, 14, 6)
    with group((0, 0, zb), (rot[0], rot[1], 0)):
        cyl(0.0325, 0.018, (0, 0, h - zb + 0.004), "MAT_RvPlasticBlack", segs=14, bevel=0.004)
        with group((0, 0, cz - zb), (0, 0, lean[3] if lean else 0)):
            face()
            for z in (-half * 0.45, half * 0.45):
                box((0.20, 0.0035, 0.035), (0, Y0 + 0.0035, z), ZINC, 0.0)
                pipe([(-0.055, Y0 + 0.004, z), (-0.036, 0.024, z), (0.036, 0.024, z), (0.055, Y0 + 0.004, z)], 0.0055, ZINC, 0.03, 6, 3)
            for x, z in holes:
                _hole(x, z)


# --- Carretera -------------------------------------------------------------------
def arrow_board(w, h, text, km, right=True, mat=WHITE, ink=BLACK, font=GILL):
    """Fletxa direccional de xapa amb vora; cara cap a -Y al pla Y0."""
    s = 1 if right else -1
    pts = [(-w / 2, -h / 2), (w / 2 - h * 0.45, -h / 2), (w / 2, 0), (w / 2 - h * 0.45, h / 2), (-w / 2, h / 2)]
    pts = [(x * s, z) for x, z in (pts if right else pts[::-1])]
    layer(pts, 0, ink)
    layer(grow(pts, -0.014), 1, mat)
    off = -h * 0.10 * s
    if km:
        letters(text, (off - w * 0.10, Y0 - S + 0.001, 0), ink, h * 0.42, w * 0.60, 0.0030, font, 2, 1.04)
        letters(km, (off + w * 0.31, Y0 - S + 0.001, 0), ink, h * 0.42, w * 0.16, 0.0030, font, 2)
    else:
        letters(text, (off, Y0 - S + 0.001, 0), ink, h * 0.42, w * 0.78, 0.0030, font, 2, 1.04)


def road_single():
    """Fletxa única cap a Múrcia sobre dos pals de fusta quitranada."""
    for x in (-0.45, 0.35):
        turn([(0, 0), (0.055, 0), (0.052, 1.0), (0.048, 1.72), (0.030, 1.76), (0, 1.765)], WOOD, (x, 0.018, 0), segs=12)
    with group((0, 0, 1.45)):
        arrow_board(1.55, 0.34, "MURCIA", "32")
        screws([(x, z) for x in (-0.45, 0.35) for z in (-0.135, 0.135)], Y0 - S, 0.010)


def road_fork():
    """Pal amb tres fletxes de carretera en sentits diferents, una de despenjada."""
    turn([(0, 0.0), (0.20, 0.0), (0.18, 0.05), (0.06, 0.085), (0, 0.085)], CONC, segs=18)
    pipe([(0, 0, 0.03), (0.0, 0, 3.05)], 0.036, ZINC, 0, 16, 1)
    turn([(0, -0.01), (0.040, -0.01), (0.040, 0.012), (0.018, 0.030), (0.026, 0.050), (0, 0.075)], ZINC, (0, 0, 3.05), segs=16)
    for z, txt, km, r, a, tilt in ((2.78, "CARTAGENA", "41", True, 0.0, 0), (2.42, "SAN PEDRO", "9", False, 0.0, 0), (2.06, "EL RASO", "4", True, -0.55, 0.13)):
        with group((0, 0, z), (0, tilt, a)):
            with group((0.42 if r else -0.42, -0.014, 0)):
                arrow_board(1.30, 0.28, txt, km, r)
            for dz in ((-0.08, 0.08) if not tilt else (0.0,)):
                ring(0.040, 0.007, (0, 0, dz), IRON, a=16, b=6)
                box((0.12, 0.010, 0.030), (0, Y0 - 0.0085, dz), IRON, 0.0)


def town_entry():
    """Entrada de poble: placa rectangular amb el nom sobre dos pals de tub."""
    for x in (-0.55, 0.55):
        turn([(0, 0.0), (0.13, 0.0), (0.12, 0.04), (0.036, 0.062), (0, 0.062)], CONC, (x, 0, 0), segs=14)
        pipe([(x, 0, 0.03), (x, 0, 2.02)], 0.030, ZINC, 0, 12, 1)
        cyl(0.0325, 0.016, (x, 0, 2.022), "MAT_RvPlasticBlack", segs=12, bevel=0.003)
    with group((0, 0, 1.68)):
        layer(rrect(1.60, 0.56, 0.05, 4), 0, BLACK)
        layer(rrect(1.565, 0.525, 0.04, 4), 1, WHITE)
        letters("EL RASO", (0, Y0 - S + 0.001, 0.05), BLACK, 0.21, 1.3, 0.0030, GILL, 2, 1.06)
        letters("PROVINCIA DE MURCIA", (0, Y0 - S + 0.001, -0.165), BLACK, 0.055, 1.2, 0.0030, GILL, 2, 1.12)
        for x in (-0.55, 0.55):
            for z in (-0.17, 0.17):
                box((0.12, 0.0035, 0.035), (x, Y0 + 0.0035, z), ZINC, 0.0)
        _hole(0.62, -0.12)
        _hole(0.50, 0.17, 0.010)


def milestone():
    """Fita quilomètrica de pedra amb el cap vermell i la cota pintada."""
    def ring_(z, w, d, r):
        return [(x, y, z) for x, y in rrect(w, d, r, 3)]
    o = loft([ring_(-0.0, 0.50, 0.30, 0.04), ring_(0.09, 0.49, 0.29, 0.04), ring_(0.105, 0.42, 0.235, 0.035), ring_(0.52, 0.405, 0.225, 0.035)], "Fita", "MAT_RvGypsum")
    L._shade(o, 40)
    add(o)
    rows = []
    for i in range(9):
        a = i / 8 * pi / 2
        rows.append(ring_(0.515 + 0.20 * sin(a), 0.412 * max(0.12, cos(a) ** 0.6), 0.232 * max(0.45, cos(a) ** 0.35), 0.022 if i > 6 else 0.035))
    o = loft(rows, "Cap", RED)
    L._shade(o, 50)
    add(o)
    letters("C-3319", (0, -0.112, 0.565), "MAT_RvPaintWhite", 0.060, 0.30, 0.0085, GILL, 2)
    letters("KM", (0, -0.112, 0.435), BLACK, 0.045, None, 0.0065, GILL, 2)
    letters("12", (0, -0.113, 0.30), BLACK, 0.155, 0.30, 0.0075, GILL, 3)
    letters("EL RASO 4", (0, -0.114, 0.165), BLACK, 0.038, 0.33, 0.0075, GILL, 2)
    for a in range(9):
        t = a * 0.72
        ball(0.028 + 0.012 * (a % 3), (cos(t) * 0.27, sin(t) * 0.17, 0.008), "MAT_RvRock", (1.2, 1, 0.6), 8)
    settle()


def city_panel():
    """Panell direccional de ciutat: dos pals de fosa i quatre llistons de fletxa."""
    iron = "MAT_RvCastIron"
    for x in (-0.62, 0.62):
        turn([(0, 0), (0.11, 0), (0.11, 0.04), (0.085, 0.07), (0.070, 0.20), (0.050, 0.26), (0.038, 0.30), (0.034, 2.45), (0.048, 2.47), (0.048, 2.50), (0.024, 2.52), (0.040, 2.57), (0.030, 2.62), (0, 2.65)], iron, (x, 0.035, 0), segs=18)
    pipe([(x, 0.035, z) for x, z in arc(0, 2.36, 0.62, 0.22, 0, 180, 12)], 0.013, iron, 0.02, 8, 1)
    with group((0, 0.030, 2.44)):
        letters("EL RASO", (0, 0, 0), SIGN, 0.085, 0.62, 0.012, ROMAN, 2, 1.1)
    bar((-0.62, 0.035, 2.37), (0.62, 0.035, 2.37), 0.018, 0.018, iron)
    for i, (txt, r, m, ink) in enumerate((("AYUNTAMIENTO", True, "MAT_RvPaintNavy", CREAM), ("HOSPITAL", False, "MAT_RvPaintNavy", CREAM), ("PLAZA DE LA GLORIA", True, "MAT_RvPaintNavy", CREAM), ("PLAYA", False, "MAT_RvPaintMaroon", CREAM))):
        with group((0, 0, 2.18 - i * 0.255)):
            arrow_board(1.48, 0.215, txt, "", r, m, ink)
            for x in (-0.62, 0.62):
                box((0.06, 0.030, 0.05), (x, Y0 + 0.0175, 0), iron, 0.003)


# --- Tanca publicitària -------------------------------------------------------------
def billboard(tex, torn):
    """Tanca de 6 x 3 m: bastida de fusta i ferro, passera, focus i làmines de paper."""
    z0, w, h = 1.7, 6.0, 3.0
    for x in (-2.6, -0.9, 0.9, 2.6):
        box((0.16, 0.16, z0 + h + 0.04), (x, 0.17, (z0 + h + 0.06) / 2), WOOD, 0.012)
        bar((x, 0.17, z0 + h * 0.72), (x, 1.75, 0.02), 0.10, 0.10, WOOD, 0.006)
        bar((x, 0.17, z0 * 0.55), (x, 1.22, z0 * 0.62), 0.07, 0.05, WOOD, 0.004)
        turn([(0, 0), (0.20, 0), (0.17, 0.08), (0, 0.09)], CONC, (x, 0.17, 0), segs=10)
        turn([(0, 0), (0.17, 0), (0.14, 0.06), (0, 0.07)], CONC, (x, 1.76, 0), segs=10)
    for z in (z0 + 0.25, z0 + 1.45, z0 + 2.7):
        box((w, 0.045, 0.12), (0, 0.068, z), PLANK, 0.004)
    rng = random.Random(3)
    for i in range(12):
        box((w / 12 - 0.012, 0.022, h - 0.02), (-w / 2 + w / 12 * (i + 0.5), 0.036 + rng.uniform(-0.002, 0.002), z0 + h / 2), "MAT_RvPlywood", 0.0)
    # Sis fulls de paper encolats, amb alguna punta que es desenganxa.
    for i in range(6):
        u0, y = i / 6, 0.0155 - 0.0022 * (i % 2)
        def full(u, v, i=i, u0=u0, y=y):
            lift = 0.0
            if i in torn:
                c = max(0.0, (v - 0.52) / 0.48) if torn[i] > 0 else max(0.0, (0.45 - v) / 0.45)
                c *= u if i % 2 else 1 - u
                lift = c ** 1.6 * 0.55
            sgn = 1 if i in torn and torn[i] > 0 else -1
            return (-w / 2 + w * (u0 + u * 0.1675) * 0.998, y - lift - 0.002 * sin(u * 9 + i), z0 + 0.02 + (h - 0.04) * v - sgn * lift * 0.75)
        uvsheet(full, 6 if i in torn else 3, 14 if i in torn else 3, "MAT_RvTex_" + tex, lambda u, v, u0=u0: (min(1, u0 + u * 0.1675), v))
    rect = [(-w / 2, z0), (w / 2, z0), (w / 2, z0 + h), (-w / 2, z0 + h)]
    rim(rect, [(0.10, 0.075), (0.10, -0.03), (0.07, -0.055), (0.02, -0.055), (-0.01, -0.03), (-0.01, 0.010), (0.02, 0.075)], "MAT_RvPaintForest", 35)
    # Passera i focus de braç.
    for x in (-2.6, -0.9, 0.9, 2.6):
        bar((x, 0.10, z0 - 0.17), (x, -0.62, z0 - 0.17), 0.06, 0.06, IRON, 0.0)
        bar((x, 0.09, z0 - 0.70), (x, -0.56, z0 - 0.20), 0.035, 0.035, IRON, 0.0)
    for i, y in enumerate((-0.20, -0.36, -0.52)):
        box((5.7 - (0.9 if i == 1 else 0), 0.14, 0.03), (0 if i != 1 else -0.42, y, z0 - 0.124), PLANK, 0.003)
    for x in (-1.75, 0.0, 1.75):
        pipe([(x, -0.03, z0 + h + 0.06), (x, -0.30, z0 + h + 0.30), (x, -0.80, z0 + h + 0.28), (x, -0.95, z0 + h + 0.12)], 0.016, IRON, 0.18, 8, 4)
        with group((x, -0.96, z0 + h + 0.12), (0.55, 0, 0)):
            turn([(0.02, 0.05), (0.05, 0.03), (0.07, -0.02), (0.17, -0.10), (0.165, -0.105), (0.06, -0.03), (0, -0.02)], "MAT_FnShadeEnamel", segs=18)
            turn([(0, -0.10), (0.03, -0.085), (0.035, -0.05), (0.02, -0.02)], "MAT_RvGlassMilk", segs=10)


# --- Fusta i cartells casolans ------------------------------------------------------
def plank(w, h, t, x, y, z, mat, seed, rot=0.0, arrow=0):
    """Post serrada a mà: vores irregulars i un cap esberlat."""
    rng = random.Random(seed)
    n = 7
    top = [(w / 2 - w * i / n, h / 2 + rng.uniform(-0.006, 0.006)) for i in range(n + 1)]
    low = [(-w / 2 + w * i / n, -h / 2 + rng.uniform(-0.006, 0.006)) for i in range(n + 1)]
    if arrow:
        end = [(w / 2 + h * 0.52, 0.01)]
    else:
        end = [(w / 2 + rng.uniform(-0.02, 0.015), h * q) for q in (-0.22, 0.05, 0.28)]
    start = [(-w / 2 + rng.uniform(-0.03, 0.02), h * q) for q in (0.3, 0.12, -0.1, -0.3)]
    pts = low + end + top + start
    if arrow < 0:
        pts = [(-a, b) for a, b in pts[::-1]]
    with group((x, y, z), (0, rot, 0)):
        slab(pts, -t / 2, t, mat, 0.003)
    return pts


def nails(pts, y):
    screws(pts, y, 0.006, RUST)


def stake(x, y, h, seed=0, r=0.034, lean=0.0):
    """Estaca partida, amb nusos i la punta esmussada."""
    rng = random.Random(seed)
    rows = []
    for i in range(8):
        z = h * i / 7
        rows.append([(x + lean * z + cos(a) * r * rng.uniform(0.85, 1.12), y + sin(a) * r * rng.uniform(0.85, 1.12), z + (rng.uniform(-0.02, 0.02) if i == 7 else 0)) for a in [tau * k / 8 for k in range(8)]])
    o = loft(rows, "Estaca", WOOD)
    L._shade(o, 40)
    add(o)


def private():
    """Cartell de fusta clavat en una estaca: PROPIEDAD PRIVADA."""
    stake(-0.0, 0.0, 1.42, 2, 0.040)
    for i, z in enumerate((1.22, 1.05, 0.88)):
        plank(0.74, 0.160, 0.022, 0, -0.050, z, PLANK, i + 3, (0.0, -0.012, 0.02)[i])
    for x in (-0.27, 0.27):
        box((0.045, 0.018, 0.48), (x, -0.031, 1.05), PLANK, 0.002)
    letters("PROPIEDAD", (0, -0.060, 1.215), BLACK, 0.080, 0.60, 0.0035, SLAB, 2, 1.0)
    letters("PRIVADA", (0, -0.060, 1.050), BLACK, 0.080, 0.60, 0.0035, SLAB, 2, 1.04)
    letters("NO PASAR", (0, -0.060, 0.880), RED, 0.080, 0.60, 0.0035, SLAB, 2, 1.04)
    nails([(x, z) for x in (-0.27, 0.27) for z in (1.27, 1.17, 1.10, 1.00, 0.93, 0.83)], -0.061)


def water():
    """AGUA: fletxa de post sobre estaca torta, amb una garrafa penjada."""
    stake(0, 0, 1.30, 5, 0.036, 0.05)
    plank(0.72, 0.20, 0.024, 0.10, -0.052, 1.10, "MAT_RvWoodBlue", 8, -0.07, 1)
    with group((0.10, -0.0625, 1.10), (0, -0.07, 0)):
        letters("AGUA", (0.0, 0, 0), WHITE, 0.115, 0.52, 0.0035, MANU, 2, 1.05)
        nails([(-0.055, 0.06), (-0.045, -0.06)], -0.0008)
    pipe([(0.036, -0.026, 0.915), (-0.05, -0.07, 0.885), (-0.075, -0.085, 0.80)], 0.0035, "MAT_RvRope", 0.03, 6, 3)
    with group((-0.078, -0.088, 0.565)):
        turn([(0, 0), (0.062, 0), (0.070, 0.012), (0.070, 0.13), (0.060, 0.165), (0.022, 0.20), (0.020, 0.225), (0, 0.225)], "MAT_RvPlasticBlue", segs=18)
        cyl(0.024, 0.018, (0, 0, 0.232), WHITE, segs=12)
        pipe([(0.018, 0, 0.205), (0.055, 0, 0.215), (0.066, 0, 0.175), (0.062, 0, 0.13)], 0.009, "MAT_RvPlasticBlue", 0.03, 8, 3)


def barter():
    """TRUEQUE: porta de cotxe vella pintada a brotxa, repenjada en dues estaques."""
    for x, s in ((-0.42, 1), (0.40, 4)):
        stake(x, 0.03, 1.28, s, 0.032)
    pts = [(-0.55, -0.34), (0.42, -0.36), (0.52, -0.28), (0.56, 0.06), (0.54, 0.16), (-0.56, 0.14), (-0.58, -0.20)]
    win = [(-0.54, 0.135), (0.525, 0.155), (0.36, 0.42), (0.26, 0.47), (-0.30, 0.46), (-0.44, 0.40)]
    with group((0, -0.045, 0.78), (0, 0.045, 0)):
        slab(pts, -0.028, 0.055, "MAT_RvPaintMint", 0.012)
        rim(win, [(0.0, -0.022), (0.0, 0.020), (-0.030, 0.020), (-0.030, -0.022)], "MAT_RvPaintMint", 40)
        rim(grow(win, -0.028), [(0.004, -0.016), (0.004, 0.014), (-0.012, 0.010), (-0.012, -0.012)], "MAT_FnRubber", 40)
        tube([(-0.52, -0.02), (0.53, 0.0)], -0.029, 0.007, "MAT_FnChrome", False, 0, 8, 1)
        box((0.14, 0.020, 0.024), (0.38, -0.040, 0.085), "MAT_FnChrome", 0.008)
        letters("TRUEQUE", (-0.05, -0.0265, -0.115), CREAM, 0.150, 0.86, 0.0038, MANU, 2, 1.04)
        letters("se cambia de todo", (-0.05, -0.0265, -0.265), CREAM, 0.050, 0.6, 0.0034, MANU, 2, 1.0)
        for x in (-0.42, 0.40):
            pipe([(x - 0.045, 0.0, 0.40), (x - 0.03, -0.034, 0.44), (x + 0.03, -0.034, 0.43), (x + 0.04, 0.06, 0.41), (x - 0.04, 0.115, 0.415), (x - 0.045, 0.0, 0.40)], 0.005, "MAT_RvRope", 0.02, 6, 3)
        nails([(-0.40, 0.09), (0.12, 0.10)], -0.029)


def refuge():
    """REFUGIO: tres posts desiguals amb casa i fletxa, per penjar en un mur o una tanca."""
    for i, (z, w, m) in enumerate(((0.165, 0.92, PLANK), (0.0, 1.02, "MAT_RvWoodWhite"), (-0.165, 0.86, PLANK))):
        plank(w, 0.155, 0.022, (0.02, -0.02, 0.03)[i], -0.041, z, m, 20 + i, (0.015, 0.0, -0.02)[i])
    for x in (-0.33, 0.33):
        box((0.05, 0.028, 0.50), (x, -0.0150, 0.0), WOOD, 0.003)
    letters("REFUGIO", (-0.01, -0.051, 0.0), RED, 0.105, 0.82, 0.0038, MANU, 2, 1.06)
    y = -0.051
    slab([(-0.36, 0.115), (-0.24, 0.115), (-0.24, 0.165), (-0.21, 0.165), (-0.30, 0.228), (-0.39, 0.165), (-0.36, 0.165)], y - 0.003, 0.004, RED)
    letters("2 noches · agua", (0.09, y, 0.165), BLACK, 0.045, 0.50, 0.0038, MANU, 1)
    slab([(-0.30, -0.178), (0.12, -0.172), (0.11, -0.205), (0.27, -0.160), (0.12, -0.118), (0.12, -0.150), (-0.29, -0.156)], y - 0.003, 0.004, RED)
    nails([(x, z) for x in (-0.33, 0.33) for z in (0.215, 0.120, 0.045, -0.050, -0.125, -0.215)], -0.052)
    pipe([(-0.33, -0.012, 0.24), (-0.20, -0.010, 0.33), (0.0, -0.007, 0.385), (0.20, -0.010, 0.33), (0.33, -0.012, 0.24)], 0.004, RUST, 0.05, 6, 3)
    cyl(0.007, 0.022, (0, -0.009, 0.388), IRON, FACE, 8)


def camping():
    """Tòtem de càmping: dos troncs, teulada i taulers amb tenda, foc i estrelles."""
    for x in (-0.62, 0.62):
        rng = random.Random(int(x * 10))
        rows = [[(x + cos(a) * 0.085 * rng.uniform(0.94, 1.06), sin(a) * 0.085 * rng.uniform(0.94, 1.06), 2.55 * i / 6) for a in [tau * k / 12 for k in range(12)]] for i in range(7)]
        o = loft(rows, "Tronc", WOOD)
        L._shade(o, 50)
        add(o)
        for k in range(7):
            a = k * 0.9
            ball(0.07 + 0.02 * (k % 3), (x + cos(a) * 0.15, sin(a) * 0.15, 0.02), "MAT_RvRock", (1.1, 1, 0.75), 8)
    for s in (-1, 1):
        with group((0, s * 0.155, 2.60), (-s * 0.62, 0, 0)):
            for k in range(3):
                box((1.72, 0.130, 0.024), (0.01 * (k - 1), s * (k - 1) * 0.118, 0.012 * (1 - k)), "MAT_RvWoodGreen", 0.004)
    cyl(0.030, 1.76, (0, 0, 2.705), WOOD, (0, pi / 2, 0), 10)
    box((1.24, 0.05, 0.62), (0, -0.03, 2.08), "MAT_RvWoodGreen", 0.008)
    letters("CAMPING", (0, -0.053, 2.255), CREAM, 0.135, 1.0, 0.010, FAT, 2, 1.05)
    letters("EL PINAR", (0, -0.053, 2.085), "MAT_RvPaintYellow", 0.090, 0.8, 0.010, FAT, 2, 1.05)
    letters("★ ★", (0, -0.053, 1.90), "MAT_RvPaintYellow", 0.095, None, 0.008, "seguisym.ttf", 1)
    for i, (txt, z) in enumerate((("RECEPCIÓN", 1.64), ("DUCHAS", 1.41), ("PLAYA", 1.18))):
        plank(1.02, 0.17, 0.030, 0, -0.045, z, "MAT_FnPine", 40 + i, 0.01 * (i - 1), 1 if i != 1 else -1)
        bar((-0.62, -0.02, z), (0.62, -0.02, z), 0.035, 0.035, WOOD, 0.0)
        letters(txt, (0.10, -0.059, z), "MAT_FnWalnut", 0.075, 0.62, 0.007, GILL, 2, 1.08)
        with group((-0.38, -0.0585, z)):
            ink = "MAT_FnWalnut"
            if i == 0:
                slab([(-0.065, -0.045), (-0.018, -0.045), (0, -0.005), (0.018, -0.045), (0.065, -0.045), (0.006, 0.055), (-0.006, 0.055)], -0.006, 0.008, ink)
            elif i == 1:
                slab(arc(0, 0.015, 0.045, 0.035, 0, 180, 8), -0.006, 0.008, ink)
                for k in range(4):
                    box((0.006, 0.006, 0.035), (-0.030 + 0.020 * k, -0.003, -0.020), ink, 0.0)
            else:
                for k in range(3):
                    pipe([(-0.055 + 0.022 * j, -0.004, 0.028 - 0.030 * k + (0.008 if j % 2 else -0.008)) for j in range(6)], 0.005, ink, 0.02, 6, 2)
    settle()


def blackboard():
    """Pissarra plegable de vorera amb el menú escrit amb guix a les dues cares."""
    h, w, a = 1.12, 0.62, 0.20
    for side in (0, pi):
        with group((0, 0, 0), (0, 0, side)):
            with group((0, -sin(a) * h - 0.012, 0), (-a, 0, 0)):
                for s in (-1, 1):
                    box((0.045, 0.024, h), (s * (w / 2 - 0.0225), 0, h / 2), "MAT_FnOak", 0.005)
                for z, hh in ((h - 0.035, 0.070), (0.20, 0.055)):
                    box((w - 0.088, 0.0225, hh), (0, 0, z), "MAT_FnOak", 0.004)
                box((w - 0.080, 0.010, h - 0.28), (0, 0.001, 0.22 + (h - 0.28) / 2), "MAT_RvSlate", 0.0)
                y = -0.0035
                if side == 0:
                    rows = (("MENÚ DEL DÍA", 0.945, 0.055, "MAT_RvGypsum", SCRIPT), ("Michirones", 0.830, 0.042, "MAT_RvGypsum", MANU), ("Arroz con conejo", 0.745, 0.042, "MAT_RvGypsum", MANU),
                            ("Caldero del Mar Menor", 0.660, 0.042, "MAT_RvGypsum", MANU), ("Paparajotes", 0.575, 0.042, "MAT_RvPaintPink", MANU), ("Pan y vino", 0.490, 0.042, "MAT_RvGypsum", MANU), ("3 PTAS", 0.355, 0.080, "MAT_RvPaintYellow", FAT))
                else:
                    rows = (("HOY", 0.930, 0.085, "MAT_RvPaintYellow", FAT), ("Café de puchero", 0.790, 0.048, "MAT_RvGypsum", MANU), ("Churros", 0.690, 0.048, "MAT_RvGypsum", MANU), ("Vermut de grifo", 0.590, 0.048, "MAT_RvPaintPink", MANU))
                for txt, z, k, m, f in rows:
                    letters(txt, (0, y, z), m, k, w - 0.14, 0.0018, f, 1, 1.0, 0, 0.8)
                if side == 0:
                    tube([(-0.20, 0.895), (-0.05, 0.888), (0.08, 0.897), (0.20, 0.890)], y - 0.001, 0.0022, "MAT_RvGypsum", False, 0.05, 4, 2)
                else:
                    with group((0, y, 0.40)):
                        tube([(-0.07, 0.07), (-0.06, -0.03), (-0.03, -0.055), (0.03, -0.055), (0.06, -0.03), (0.07, 0.07)], -0.001, 0.0026, "MAT_RvGypsum", True, 0.03, 4, 2)
                        tube([(0.066, 0.045), (0.105, 0.035), (0.095, -0.015), (0.062, -0.01)], -0.001, 0.0026, "MAT_RvGypsum", False, 0.03, 4, 3)
                        for x in (-0.03, 0.0, 0.03):
                            tube([(x, 0.085), (x + 0.012, 0.105), (x - 0.008, 0.125), (x + 0.004, 0.145)], -0.001, 0.0022, "MAT_RvGypsum", False, 0.02, 4, 2)
                box((0.20, 0.035, 0.012), (0.10, -0.026, 0.232), "MAT_FnOak", 0.003)
                cyl(0.0055, 0.060, (0.08, -0.030, 0.2425), "MAT_RvGypsum", (0, pi / 2, 0.2), 8)
    for s in (-1, 1):
        cyl(0.010, 0.050, (s * (w / 2 - 0.035), 0, h * cos(a) - 0.012), BRASS, (0, pi / 2, 0), 10)
        chain_z = 0.36
        pipe([(s * (w / 2 - 0.02), -0.150, chain_z), (s * (w / 2 - 0.02), 0, chain_z - 0.05), (s * (w / 2 - 0.02), 0.150, chain_z)], 0.003, IRON, 0.15, 5, 4)


def note(x, z, w, h, rot, seed, mat="MAT_FnPaperOld", y=-0.03, lines=5, head=True):
    """Full clavat amb xinxeta: una mica corbat i amb ratlles escrites."""
    rng = random.Random(seed)
    c = rng.uniform(0.010, 0.028)
    def surf(u, v):
        return ((u - 0.5) * w, -0.004 - c * (1 - v) ** 2 * (0.6 + 0.4 * sin(u * 3 + seed)), (v - 1) * h + 0.012)
    with group((x, y, z), (0, rot, 0)):
        sheet(surf, 3, 5, 0.0012, mat)
        def ink(v0, v1, u0, u1, m="MAT_FnInk"):
            sheet(lambda u, v: tuple(Vector(surf(u0 + (u1 - u0) * u, v0 + (v1 - v0) * v)) + Vector((0, -0.0022, 0))), 3, 1, 0.0010, m)
        if head:
            ink(0.80, 0.89, 0.18, 0.82, "MAT_FnPaintRed" if seed % 3 == 0 else "MAT_FnInk")
        for i in range(lines):
            v = 0.68 - i * 0.60 / max(1, lines)
            ink(v, v + 0.022, 0.12, rng.uniform(0.62, 0.9))
        turn([(0, 0), (0.004, 0.002), (0.0075, 0.007), (0.006, 0.010), (0, 0.011)], ("MAT_RvPlasticRed", BRASS, "MAT_RvPlasticBlue")[seed % 3], (0, -0.004, -0.006), FACE, 10)


def poster_sheet(tex, w, h, y, curls, amp=0.09, nu=8, nv=12):
    """Cartell enganxat al mur amb puntes que es desprenen; `curls` = {(costat x, costat z): força}."""
    def surf(u, v):
        x, z = (u - 0.5) * w, (v - 0.5) * h
        lift, dx, dz = 0.0, 0.0, 0.0
        for (sx, sz), k in curls.items():
            d = max(0.0, (sx * x / w + sz * z / h) * 1.0 - 0.52) / 0.48
            lift += k * amp * d ** 1.4
            dx -= sx * k * amp * 0.9 * d ** 2
            dz -= sz * k * amp * 0.9 * d ** 2
        wave = 0.0016 * sin(u * 7 + v * 3) + 0.0014 * sin(v * 11)
        return (x + dx, y - lift + wave, z + dz)
    return uvsheet(surf, nu, nv, "MAT_RvTex_cartell_" + tex)


def notice_board(post):
    """Tauler d'anuncis de suro ple de papers; amb peus i teuladeta o per penjar."""
    w, h = 1.30, 0.86
    z = 1.42 if post else 0.0
    with group((0, 0, z)):
        box((w, 0.020, h), (0, -0.012, 0), "MAT_FnCork", 0.0)
        rect = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
        rim(rect, [(0.030, -0.002), (0.030, -0.040), (0.018, -0.050), (-0.006, -0.050), (-0.016, -0.038), (-0.016, -0.015)], "MAT_FnWalnut" if not post else "MAT_RvWoodGreen", 35)
        with group((-0.42, -0.0275, 0.04), (0, 0.02, 0)):
            poster_sheet("feria", 0.40, 0.60, -0.001, {(1, -1): 0.6}, nu=6, nv=8)
            screws([(-0.18, 0.28), (0.18, 0.28), (-0.18, -0.28)], -0.003, 0.006, BRASS)
        for i, (x, zz, a, b, r, m, n) in enumerate(((-0.08, 0.34, 0.20, 0.27, 0.05, "MAT_FnPaper", 6), (0.18, 0.31, 0.17, 0.22, -0.07, "MAT_FnPaperOld", 4), (0.43, 0.35, 0.22, 0.30, 0.03, "MAT_FnPaperOld", 7),
                                                    (-0.09, 0.02, 0.15, 0.13, -0.09, "MAT_RvPaintYellow", 2), (0.12, 0.03, 0.21, 0.28, 0.04, "MAT_FnPaper", 6), (0.36, -0.01, 0.13, 0.10, 0.12, "MAT_FnFolder", 2),
                                                    (0.51, -0.02, 0.16, 0.21, -0.05, "MAT_FnPaper", 4), (-0.10, -0.17, 0.18, 0.20, 0.06, "MAT_FnPaperOld", 4), (0.35, -0.16, 0.19, 0.20, -0.03, "MAT_FnPaper", 4))):
            note(x, zz, a, b, r, i + 1, m, -0.0215, n)
        # Foto enganxada i una clau penjada.
        with group((0.09, -0.024, -0.33), (0, 0.10, 0)):
            box((0.11, 0.003, 0.085), (0, -0.003, 0), "MAT_FnPaper", 0.0)
            box((0.094, 0.003, 0.066), (0, -0.0048, 0.004), "MAT_FnShadow", 0.0)
        with group((0.56, -0.026, -0.27)):
            cyl(0.003, 0.02, (0, -0.004, 0), STEEL, FACE, 6)
            ring(0.013, 0.0022, (0, -0.009, -0.012), BRASS, FACE, 14, 5)
            box((0.006, 0.003, 0.050), (0, -0.009, -0.048), BRASS, 0.001)
            box((0.014, 0.003, 0.010), (0.007, -0.0088, -0.064), BRASS, 0.0)
        with group((0, 0, h / 2 + 0.105)):
            box((0.98, 0.026, 0.125), (0, -0.018, 0), "MAT_FnWalnut" if not post else "MAT_RvWoodGreen", 0.006)
            letters("ANUNCIOS", (0, -0.029, 0), SIGN if not post else CREAM, 0.068, 0.82, 0.008, ROMAN if not post else GILL, 2, 1.15)
    if post:
        for x in (-0.76, 0.76):
            box((0.09, 0.09, 2.12), (x, 0.035, 1.06), "MAT_RvWoodGreen", 0.010)
            for z2 in (1.10, 1.74):
                box((0.10, 0.054, 0.06), (x * 0.94, 0.022, z2), IRON, 0.004)
        for zz in (1.12, 1.74):
            box((1.44, 0.045, 0.07), (0, 0.024, zz), "MAT_RvWoodGreen", 0.004)
        for s in (-1, 1):
            with group((0, 0.035 + s * 0.150, 2.155), (-s * 0.50, 0, 0)):
                for k in range(3):
                    box((1.86, 0.122, 0.020), (0.012 * (k - 1), s * (k - 1) * 0.112, 0.010 * (1 - k)), PLANK, 0.003)
        cyl(0.026, 1.88, (0, 0.035, 2.232), "MAT_RvWoodGreen", (0, pi / 2, 0), 10)


def column():
    """Columna anunciadora déco: fust folrat de cartells, cornisa daurada i cúpula de zinc."""
    iron = "MAT_RvPaintForest"
    turn([(0, 0), (0.66, 0), (0.66, 0.10), (0.62, 0.14), (0.61, 0.30), (0.57, 0.36), (0.545, 0.42), (0.545, 2.42), (0.60, 2.46), (0.61, 2.62), (0.68, 2.66), (0.70, 2.72), (0.66, 2.76), (0, 2.76)], iron, segs=40, angle=30)
    for z, r in ((0.44, 0.552), (2.40, 0.552), (2.54, 0.612), (0.22, 0.622)):
        turn([(r - 0.012, z - 0.014), (r + 0.006, z - 0.010), (r + 0.006, z + 0.010), (r - 0.012, z + 0.014)], GOLD, segs=40)
    prof = [(0.64, 2.75), (0.60, 2.86), (0.47, 3.00), (0.28, 3.11), (0.12, 3.17), (0.08, 3.22), (0.10, 3.27), (0.05, 3.33), (0.018, 3.40), (0.014, 3.58), (0, 3.62)]
    turn(prof, "MAT_FnZinc", segs=32, angle=40)
    for i in range(12):
        a = tau * i / 12
        pipe([(cos(a) * (r + 0.004), sin(a) * (r + 0.004), z) for r, z in prof[:5]], 0.012, "MAT_FnZinc", 0.05, 6, 1)
        slab([(-0.05, 0), (0.05, 0), (0.05, 0.05), (0, 0.13), (-0.05, 0.05)], 0, 0.014, GOLD, 0.003).matrix_world = Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((0, -0.692, 2.70))
    names = ("circo", "tren", "ballet", "balneario")
    for i, t in enumerate(names):
        a0 = -pi / 2 + i * tau / 4
        half = 0.735
        r = 0.5485
        def wrap(u, v, a0=a0, i=i):
            c = max(0.0, u + (1 - v) - 1.55) / 0.45 if i == 1 else 0.0
            a = a0 + (u - 0.5) * 2 * half - 0.10 * c
            q = r + 0.10 * c ** 1.5
            return (cos(a) * q, sin(a) * q, 0.60 + 1.21 * v + 0.05 * i % 0.13 + 0.05 * c)
        uvsheet(wrap, 14, 8, "MAT_RvTex_cartell_" + t)
        for k in range(2):
            a = a0 + tau / 8
            zz = 0.75 + 0.78 * k + 0.1 * (i % 2)
            sheet(lambda u, v, a=a, zz=zz: (cos(a + (u - 0.5) * 0.12) * (r - 0.0005), sin(a + (u - 0.5) * 0.12) * (r - 0.0005), zz + 0.34 * v + 0.02 * sin(u * 9)), 3, 1, 0.0015, ("MAT_FnPaperOld", "MAT_FnPaper")[k])



G, W = "terra", "paret"
R = ["carrer", "carretera", "senyalització"]
ASSETS = {
    "RV_SignStop": (lambda: on_post(stop, 0.38, holes=((0.24, 0.20),)), "Senyal de STOP en pal", G, R),
    "RV_SignStopBent": (lambda: on_post(stop, 0.38, lean=(0.75, 0.10, -0.42, 0.35), holes=((0.24, 0.20), (-0.21, -0.19), (0.05, -0.26))), "Senyal de STOP amb el pal doblegat", G, R),
    "RV_SignYield": (lambda: on_post(give_way, 0.32), "Ceda el paso en pal", G, R),
    "RV_SignYieldBent": (lambda: on_post(give_way, 0.32, lean=(0.45, -0.38, 0.16, -0.3)), "Ceda el paso amb el pal vinclat cap endavant", G, R),
    "RV_SignNoEntry": (lambda: on_post(no_entry), "Direcció prohibida en pal", G, R),
    "RV_SignNoParking": (lambda: on_post(no_parking, h=2.3), "Prohibit aparcar en pal", G, R),
    "RV_SignSpeed40": (lambda: on_post(limit), "Límit de 40 en pal", G, R),
    "RV_SignSpeed40Bent": (lambda: on_post(limit, lean=(1.15, 0.30, 0.30, 0.6), holes=((0.10, 0.17), (-0.18, 0.05))), "Límit de 40 amb el pal tort i forats de bala", G, R),
    "RV_SignKeepStraight": (lambda: on_post(way), "Direcció obligatòria recta", G, R),
    "RV_SignKeepRight": (lambda: on_post(lambda: way(2.2)), "Pas obligatori per la dreta", G, R),
    "RV_SignDanger": (lambda: on_post(lambda: danger("!"), 0.32), "Perill en pal", G, R),
    "RV_SignDangerBent": (lambda: on_post(lambda: danger("!"), 0.32, lean=(0.28, 0.0, 0.55, 0.2)), "Perill amb el pal mig tombat", G, R),
    "RV_SignCurve": (lambda: on_post(lambda: danger("curva"), 0.32), "Perill, corba a la dreta", G, R),
    "RV_SignRailCrossing": (lambda: on_post(lambda: danger("tren"), 0.32), "Pas a nivell sense barreres", G, R + ["ferrocarril"]),
    "RV_SignCrosswalk": (lambda: on_post(lambda: square("peato")), "Pas de vianants en pal", G, R),
    "RV_SignStationPost": (lambda: on_post(lambda: square("tren")), "Indicador d'estació en pal", G, R + ["ferrocarril"]),
    "RV_SignHospitalPost": (lambda: on_post(lambda: square("H")), "Indicador d'hospital en pal", G, R + ["hospital"]),
    "RV_RoadArrowMurcia": (road_single, "Fletxa de carretera MURCIA 32 sobre pals de fusta", G, R),
    "RV_RoadSignFork": (road_fork, "Cruïlla amb tres fletxes de carretera, una de despenjada", G, R),
    "RV_RoadTownEntry": (town_entry, "Entrada de poble EL RASO", G, R),
    "RV_Milestone": (milestone, "Fita quilomètrica de pedra", G, R),
    "RV_CityDirections": (city_panel, "Panell direccional de ciutat amb quatre fletxes", G, ["carrer", "plaça", "senyalització"]),
    "RV_BillboardMarMenor": (lambda: billboard("cartell_tanca_mar", {5: 1, 2: -1}), "Tanca publicitària de 6 m: Mar Menor", G, R + ["platja"]),
    "RV_BillboardVermut": (lambda: billboard("cartell_tanca_vermut", {0: 1, 3: 1}), "Tanca publicitària de 6 m: vermut", G, R),
    "RV_SignWoodPrivate": (private, "Cartell de fusta clavat: propiedad privada", G, ["camp", "ranxo", "bosc"]),
    "RV_SignHandAgua": (water, "Senyal casolà AGUA amb garrafa penjada", G, ["campament", "camp", "supervivents"]),
    "RV_SignHandTrueque": (barter, "Senyal casolà TRUEQUE pintat en una porta de cotxe", G, ["campament", "mercat", "supervivents"]),
    "RV_SignHandRefugio": (refuge, "Senyal casolà REFUGIO de posts, penjat amb filferro", W, ["campament", "supervivents"]),
    "RV_CampingTotem": (camping, "Tòtem de càmping amb teuladeta i fletxes", G, ["càmping", "platja", "bosc"]),
    "RV_SidewalkBoard": (blackboard, "Pissarra plegable de vorera amb el menú", G, ["carrer", "bar", "restaurant"]),
    "RV_NoticeBoardWall": (lambda: notice_board(False), "Tauler d'anuncis de suro amb papers", W, ["ajuntament", "escola", "motel", "oficina"]),
    "RV_NoticeBoardPost": (lambda: notice_board(True), "Tauler d'anuncis de carrer amb teuladeta", G, ["carrer", "plaça", "càmping"]),
    "RV_AdColumnDeco": (column, "Columna anunciadora déco amb quatre cartells", G, ["carrer", "plaça", "déco"]),
}
