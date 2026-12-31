"""Pinta els materials propis dels kits de ciutats: mosaics, ceràmica, tàpia, esgrafiat...

Dibuixos propis i periòdics (sense costura), sense fonts externes. Surten a
`assets/materials/ambientcg/<conjunt>/` perquè el carregador de materials llegeix aquella
carpeta; les files de `CityStyleMaterials` diuen l'escala i el color de cadascun.

Ús: blender --background --python assets/models/ciutats_source/paint_ciutats.py [-- conjunt ...]
Cap dibuix no conté text: la cal·ligrafia àrab necessita algú que la sàpiga llegir.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "furniture_source"))
import bpy  # noqa: E402
import numpy as np  # noqa: E402

import paint_motel as PM  # noqa: E402

S, X, Y = PM.S, PM.X, PM.Y
soft, wrap, base, put, grain = PM.soft, PM.wrap, PM.base, PM.put, PM.grain
OUT = os.path.normpath(os.path.join(HERE, "..", "..", "materials", "ambientcg"))
TAU = 2 * np.pi

WHITE, IVORY = (.80, .77, .68), (.72, .66, .54)
BLUE, GREEN, OCHRE, BLACK = (.07, .17, .36), (.07, .27, .19), (.62, .36, .09), (.045, .045, .05)
TURQ, CLAY, WINE = (.10, .38, .38), (.47, .23, .14), (.30, .06, .06)


def cell(a, n):
    """Índex de casella d'una quadrícula de `n`, periòdic."""
    return np.floor(a * n).astype(int) % n


def pick(i, j, n, colors, seed):
    """Un color per casella."""
    table = np.random.default_rng(seed).integers(len(colors), size=(n, n))
    return np.array(colors, float)[table[i % n, j % n]]


def wear(img, rng, amount=.16):
    """Envelliment suau i periòdic."""
    return img * (1 - amount * .55 + amount * grain(rng, 5) + amount * .5 * grain(rng, 19))[..., None]


def blur(a, n=1):
    for _ in range(n):
        a = (a + np.roll(a, 1, 0) + np.roll(a, -1, 0) + np.roll(a, 1, 1) + np.roll(a, -1, 1)) / 5
    return a


def cells(rng, n, jitter=.85, stretch=1.0):
    """Voronoi periòdic: (distància a la vora, índex del germen, distància al germen)."""
    gx, gy = np.meshgrid(np.arange(n), np.arange(n))
    px = (gx + .5 + jitter * (rng.random((n, n)) - .5)) / n
    py = (gy + .5 + jitter * (rng.random((n, n)) - .5)) / n
    best = np.full((S, S), 9.0)
    second, who = best.copy(), np.zeros((S, S), int)
    ci, cj = np.floor(X * n).astype(int), np.floor(Y * n).astype(int)
    for dj in range(-2, 3):
        for di in range(-2, 3):
            i, j = (ci + di) % n, (cj + dj) % n
            dx, dy = X - px[j, i], (Y - py[j, i]) * stretch
            dx, dy = dx - np.round(dx), dy - np.round(dy / stretch) * stretch
            d = np.hypot(dx, dy)
            closer = d < best
            second = np.where(closer, best, np.minimum(second, d))
            who = np.where(closer, j * n + i, who)
            best = np.minimum(best, d)
    return second - best, who, best


# --- Granada -------------------------------------------------------------

def nasrid_star(rng):
    """Estels de vuit puntes i creus, amb cinta blanca."""
    n = 4
    u, v = wrap(X, 1 / n), wrap(Y, 1 / n)
    star = np.minimum(np.maximum(np.abs(u), np.abs(v)), (np.abs(u) + np.abs(v)) / np.sqrt(2)) - .088
    img = base(WHITE)
    img[:] = pick(cell(X, n), cell(Y, n), n, (BLUE, GREEN, BLACK, OCHRE), 4)
    cu, cv = wrap(X + .5 / n, 1 / n), wrap(Y + .5 / n, 1 / n)
    put(img, soft(-star), (.115, .25, .22))
    put(img, soft(np.minimum(np.maximum(np.abs(cu), np.abs(cv)), (np.abs(cu) + np.abs(cv)) / np.sqrt(2)) - .030), OCHRE)
    core = np.minimum(np.maximum(np.abs(u), np.abs(v)), (np.abs(u) + np.abs(v)) / np.sqrt(2)) - .036
    put(img, soft(core), WHITE)
    lace = np.minimum(np.abs(star) - .0085, np.abs(core) - .0022)
    put(img, soft(lace), WHITE)
    joint = soft(np.minimum(np.abs(np.abs(star) - .0095), np.abs(np.abs(core) - .003)) - .0006, .0014)
    put(img, joint * .8, (.22, .19, .15))
    return wear(img, rng), -3.0 * joint + 1.0 * grain(rng, 40), .24 + .4 * joint, 0 * joint


def nasrid_lace(rng):
    """Llaç de vuit: quatre famílies de cintes que s'encreuen sobre camps de color."""
    p = .25
    lines = [wrap(X, p), wrap(Y, p), wrap(X + Y, p) / np.sqrt(2), wrap(X - Y, p) / np.sqrt(2)]
    field = (np.floor(X / p * 2) + np.floor(Y / p * 2)).astype(int) % 2
    diag = (np.floor((X + Y) / p + .5) + np.floor((X - Y) / p + .5)).astype(int) % 2
    img = np.where(field[..., None], np.array(TURQ), np.array(BLACK)) * 1.0
    img = np.where((diag == 1)[..., None], np.array(BLUE), img)
    r = np.hypot(wrap(X, p), wrap(Y, p))
    put(img, soft(r - .030), OCHRE)
    h = np.zeros((S, S))
    for k, d in enumerate(lines):
        band = soft(np.abs(d) - .0105)
        put(img, band, WHITE)
        put(img, soft(np.abs(np.abs(d) - .0105) - .0008, .0014) * .85, (.20, .17, .13))
        h = np.maximum(h, band)
    return wear(img, rng), h * 2.5 + grain(rng, 40), .26 + .10 * h, 0 * h


def nasrid_wave(rng):
    """Triangles de costats corbats (la «pajarita»), en tres colors i blanc."""
    p, q = X * 7 + Y * 4, Y * 8
    k = .16
    a = p + k * np.sin(TAU * q)
    b = q + k * np.sin(TAU * (-p - q))
    fa, fb = a - np.floor(a), b - np.floor(b)
    up = fa + fb < 1
    i, j = np.floor(a).astype(int), np.floor(b).astype(int)
    tone = np.array((BLUE, GREEN, OCHRE, BLACK), float)[(i + 2 * j) % 4]
    img = np.where(up[..., None], tone, np.array(WHITE))
    d = np.minimum.reduce([np.minimum(fa, 1 - fa), np.minimum(fb, 1 - fb), np.abs(fa + fb - 1) / 1.4]) / 8
    joint = soft(d - .0014, .0016)
    put(img, joint, (.30, .26, .20))
    return wear(img, rng), -3.0 * joint + grain(rng, 40), .24 + .4 * joint, 0 * d


def yeseria(rng):
    """Guix tallat: xarxa de rombes lobulats amb palmeta a dins."""
    nx, ny = 4, 3
    u, v = wrap(X, 1 / nx) * nx * 2, wrap(Y, 1 / ny) * ny * 2
    u2, v2 = wrap(X + .5 / nx, 1 / nx) * nx * 2, wrap(Y + .5 / ny, 1 / ny) * ny * 2
    h = np.zeros((S, S))
    tint = np.zeros((S, S))
    for a, b in ((u, v), (u2, v2)):
        r = np.abs(a) + np.abs(b)
        t = np.arctan2(np.abs(b), np.abs(a) + 1e-6)
        lobe = r - .93 + .055 * np.cos(t * 12)
        inside = r < 1.0
        h = np.maximum(h, soft(np.abs(lobe) - .050, .05) * inside)
        h = np.maximum(h, .7 * soft(np.abs(lobe + .13) - .016, .03) * inside)
        # Palmeta: tija, fulles i pinya
        stem = soft(np.abs(a) - .020, .03) * (np.abs(b) < .62)
        leaf = np.zeros((S, S))
        for s in (-.42, -.12, .18):
            d = np.hypot(np.abs(a) - .20, (b - s) * .9 - .30 * np.abs(a)) - .135
            leaf = np.maximum(leaf, soft(np.abs(d) - .032, .035))
            leaf = np.maximum(leaf, .8 * soft(d + .085, .05))
        cone = np.hypot(a, (b - .52) * .7) - .10
        motif = np.maximum.reduce([stem, leaf, soft(cone, .04)]) * (lobe < -.18)
        h = np.maximum(h, .85 * motif)
        tint = np.maximum(tint, soft(lobe + .20, .04) * (1 - motif))
    h = blur(h, 2)
    img = base((.74, .69, .58)) * (.80 + .24 * h)[..., None]
    put(img, tint * .20 * (grain(rng, 6) > .38), (.10, .17, .27))
    return wear(img, rng, .2), h * 13, np.full((S, S), .86), 0 * h


def tapial(rng):
    """Tàpia: tongades de 80 cm amb capes picades, grava i forats de les agulles."""
    n = 3
    row = (Y * n) % 1
    layers = .5 + .5 * np.sin(TAU * (Y * 24 + .10 * grain(rng, 6)))
    tone = np.random.default_rng(8).random(n)[cell(Y, n)]
    speck = grain(rng, 90) * .6 + grain(rng, 200) * .4
    shade = .74 + .16 * tone + .12 * layers * grain(rng, 9) + .20 * (grain(rng, 14) - .5) + .22 * (speck - .5)
    img = base((.52, .285, .175)) * shade[..., None]
    stones = soft(cells(rng, 38)[2] - .0042, .003) * (grain(rng, 30) > .52)
    put(img, stones, (.52, .42, .32), shade)
    lime = soft(np.minimum(row, 1 - row) - .018, .02) * (.35 + .5 * grain(rng, 12))
    put(img, lime * .7, (.58, .42, .31))
    hx = wrap(X + .125 * (cell(Y, n) % 2), .25)
    hole = soft(np.maximum(np.abs(hx) - .013, np.abs(row - .10) / n - .011), .004)
    put(img, hole, (.09, .05, .035))
    h = shade * 7 + stones * 2.5 - hole * 9 - lime * 1.5
    return img, h, np.full((S, S), .95), 0 * h


# --- Tecnat --------------------------------------------------------------

def tec_solar(rng):
    """Placa solar nassarita: cel·les fosques en estel dins d'una malla de llautó."""
    n = 5
    u, v = wrap(X, 1 / n), wrap(Y, 1 / n)
    star = np.minimum(np.maximum(np.abs(u), np.abs(v)), (np.abs(u) + np.abs(v)) / np.sqrt(2)) - .070
    img = base((.018, .036, .062))
    put(img, soft(-star), (.014, .050, .058))
    wires = np.minimum(np.abs(wrap(X, 1 / 60)), np.abs(wrap(Y, 1 / 20)))
    put(img, soft(wires - .0006, .001) * .35, (.32, .36, .38))
    img = img * (.8 + .5 * np.random.default_rng(2).random((n, n))[cell(Y, n), cell(X, n)])[..., None]
    gold = np.maximum(soft(np.abs(star) - .0042), soft(np.abs(star + .034) - .0012))
    put(img, gold, (.60, .43, .19))
    return img, gold * 3, .16 + .20 * gold, gold * .9


# --- Puerto Hundido ------------------------------------------------------

def tile_frame(n, joint=.0013):
    """Junta de rajola i coordenades de dins de cada peça (-1 a 1)."""
    u, v = wrap(X, 1 / n) * n * 2, wrap(Y, 1 / n) * n * 2
    d = (1 - np.maximum(np.abs(u), np.abs(v))) / n / 2
    return u, v, soft(d - joint, .0014), np.clip(d / .010, 0, 1)


def cabanyal(rng, draw, n=8, gloss=.20):
    u, v, joint, edge = tile_frame(n)
    img = draw(u, v, n)
    tone = np.random.default_rng(6).random((n, n))[cell(Y, n), cell(X, n)]
    img = img * (.88 + .20 * tone)[..., None]
    crack = (np.random.default_rng(12).random((n, n)) > .97)[cell(Y, n), cell(X, n)]
    line = soft(np.abs(u * .8 + v * .6 + .25 * np.sin(v * 3)) / n / 2 - .0007, .001) * crack
    put(img, np.maximum(joint, line * .8), (.36, .32, .26))
    return wear(img, rng, .2), blur(np.minimum(edge, 1) * 3.2 - joint * 2 - line * 2, 1), gloss + .45 * joint, 0 * joint


def cabanyal_a(rng):
    """Mocadoret: cada rajola partida en diagonal, verd i blanc."""
    def draw(u, v, n):
        i, j = cell(X, n), cell(Y, n)
        a = np.where((i % 2 == 0), u, -u)
        b = np.where((j % 2 == 0), v, -v)
        img = base(WHITE)
        put(img, soft((a + b) / n / 2, .002), (.055, .25, .15))
        return img
    return cabanyal(rng, draw)


def cabanyal_b(rng):
    """Blau de cobalt sobre blanc: quarts de cercle que fan rosasses cada quatre rajoles."""
    def draw(u, v, n):
        i, j = cell(X, n) % 2, cell(Y, n) % 2
        a, b = np.where(i == 0, 1 - u, 1 + u), np.where(j == 0, 1 - v, 1 + v)
        r, t = np.hypot(a, b), np.arctan2(b, a)
        img = base(WHITE)
        k = 1 / n / 2
        for r0, w in ((1.72, .10), (1.50, .035), (.52, .05)):
            put(img, soft((np.abs(r - r0) - w) * k), (.05, .14, .40))
        petal = np.abs(np.sin(t * 4)) * .55 + .62
        put(img, soft((r - petal) * k) * (r > .60), (.10, .24, .52))
        put(img, soft((r - petal * .72) * k) * (r > .60), WHITE)
        put(img, soft((r - .30) * k), (.60, .40, .12))
        c = np.hypot(2 - a, 2 - b)
        put(img, soft((np.abs(c - .34) - .06) * k), (.05, .14, .40))
        return img
    return cabanyal(rng, draw)


def cabanyal_c(rng):
    """Rosassa groga i verda, amb quadrat blau al voltant."""
    def draw(u, v, n):
        r, t = np.hypot(u, v), np.arctan2(v, u)
        k = 1 / n / 2
        img = base((.76, .70, .54))
        put(img, soft((.86 - np.maximum(np.abs(u), np.abs(v))) * k), (.08, .20, .36))
        put(img, soft((r - .52 - .20 * np.cos(4 * t)) * k), (.64, .42, .08))
        put(img, soft((r - .40 - .17 * np.cos(4 * t + np.pi)) * k), (.09, .29, .17))
        put(img, soft((r - .20) * k), (.48, .16, .07))
        put(img, soft((r - .09) * k), (.76, .70, .54))
        return img
    return cabanyal(rng, draw)


def cabanyal_d(rng):
    """Rajola llisa bisellada; el color el posa la fila del material."""
    def draw(u, v, n):
        return base((.78, .77, .74)) * (1 - .10 * (np.maximum(np.abs(u), np.abs(v)) > .82))[..., None]
    rgb, h, rough, metal = cabanyal(rng, draw, 8, .15)
    u, v, _, _ = tile_frame(8)
    return rgb, h + np.clip((1 - np.maximum(np.abs(u), np.abs(v))) / .2, 0, 1) * 5, rough, metal


def mussels(rng):
    """Crosta de musclos, algues i sal."""
    gap, who, near = cells(rng, 26, .9, .62)
    tone = np.random.default_rng(3).random(26 * 26)[who]
    keep = grain(rng, 6) * .65 + grain(rng, 17) * .35 + (tone - .5) * .16 > .43
    dome = np.clip(gap / .016, 0, 1) ** .6
    img = base((.27, .27, .22)) * (.6 + .7 * grain(rng, 50))[..., None]
    algae = np.clip((grain(rng, 9) - .44) * 5, 0, 1) * (.4 + .6 * grain(rng, 80))
    put(img, algae, (.075, .125, .045), .6 + .9 * grain(rng, 60))
    shell = np.array((.035, .043, .062)) + tone[..., None] * np.array((.045, .045, .05))
    shell = shell * (.55 + .75 * dome)[..., None]
    img = np.where(keep[..., None], shell, img)
    salt = soft(cells(rng, 60)[2] - .0036, .002) * (grain(rng, 24) > .56)
    put(img, salt, (.60, .58, .50))
    h = np.where(keep, 4 + 11 * dome, 2 * grain(rng, 60)) + salt * 2
    return img, blur(h, 1), np.where(keep, .42, .85), 0 * h


# --- M-Zero --------------------------------------------------------------

def crater_glass(rng):
    """Terra fos: vidre verd fosc amb bombolles, venes i crosta de cendra."""
    n1, n2 = grain(rng, 5), grain(rng, 14)
    flow = .5 + .5 * np.sin(TAU * (2 * X + 3 * Y) + 7 * n1 + 4 * n2)
    img = base((.050, .078, .062)) * (.55 + .9 * flow)[..., None]
    put(img, np.clip((flow - .72) * 3, 0, 1) * .5, (.13, .185, .125))
    gap, _, _ = cells(rng, 7, .95)
    crack = soft(gap - .0022 - .003 * n2, .003)
    put(img, crack, (.012, .013, .012))
    bubble = soft(cells(rng, 44)[2] - .0045, .002) * (grain(rng, 20) > .5)
    put(img, bubble, (.018, .024, .020))
    ash = np.clip((grain(rng, 8) * .6 + grain(rng, 31) * .4 - .61) * 4, 0, 1)
    put(img, ash, (.15, .142, .125), .7 + .5 * grain(rng, 70))
    h = flow * 9 - crack * 7 - bubble * 4 + ash * 2.5
    return img, h, .14 + .75 * ash + .3 * crack, 0 * h


# --- Zaragoza ------------------------------------------------------------

def mudejar(rng):
    """Totxo aragonès: filades primes i rombes que sobresurten mig totxo."""
    rows, cols = 32, 8
    row = cell(Y, rows)
    fx, fy = (X * cols + .5 * (row % 2)) % 1, (Y * rows) % 1
    col = np.floor(X * cols + .5 * (row % 2)).astype(int) % cols
    d = np.minimum(np.minimum(fx, 1 - fx) / cols, np.minimum(fy, 1 - fy) / rows)
    joint = soft(d - .0022, .002)
    tone = np.random.default_rng(9).random((rows, cols))[row, col]
    # Rombes: decidits per meitats de totxo perquè el dibuix vagi esglaonat
    cx, cy = (np.floor(X * cols * 2) + .5) / cols / 2, (row + .5) / rows
    r = np.abs(wrap(cx, .5)) / .25 + np.abs(wrap(cy, .5)) / .25
    r2 = np.abs(wrap(cx + .25, .5)) / .25 + np.abs(wrap(cy + .25, .5)) / .25
    out = (np.abs(np.minimum(r, r2) - .98) < .16) * 1.0
    img = np.array((.50, .285, .175)) * (.74 + .42 * tone)[..., None] * (.80 + .34 * grain(rng, 60))[..., None]
    img = img * (.72 + .40 * out)[..., None]
    put(img, joint, (.44, .37, .28), .7 + .5 * grain(rng, 50))
    h = blur(out, 2) * 9 + (1 - joint) * 2.5 + grain(rng, 90)
    return wear(img, rng, .22), h, np.full((S, S), .92), 0 * h


# --- Barcelona -----------------------------------------------------------

def trencadis(rng):
    """Trossos de ceràmica blanca amb taques de color, rejuntats."""
    n = 17
    gap, who, _ = cells(rng, n, .95)
    r = np.random.default_rng(21)
    zone = grain(rng, 3)
    pal = np.array(((.74, .73, .68), (.80, .79, .74), (.66, .66, .62), (.09, .25, .42), (.10, .36, .34), (.62, .40, .10), (.10, .26, .13), (.50, .17, .09)))
    plain, vivid = r.integers(3, size=n * n), r.integers(3, 8, size=n * n)
    chance = r.random(n * n)
    gy, gx = np.divmod(np.arange(n * n), n)
    z = zone[((gy + .5) / n * S).astype(int) * -1 - 1, ((gx + .5) / n * S).astype(int)]
    img = pal[np.where(chance < np.clip((z - .40) * 2.4, .06, .9), vivid, plain)[who]]
    img = img * (.86 + .22 * r.random(n * n)[who])[..., None]
    joint = soft(gap - .0045, .003)
    put(img, joint, (.38, .36, .31))
    tilt = (r.random(n * n)[who] - .5) * np.sin(TAU * (X + Y) * 3) * 1.5
    return wear(img, rng, .14), np.clip(gap / .010, 0, 1) * 4 + tilt, .16 + .6 * joint, 0 * joint


def panot(rng):
    """Panot de vorera: flor de quatre pètals dins de cercles, peça de 20 cm."""
    n = 4
    u, v, joint, _ = tile_frame(n, .0016)
    r = np.hypot(u, v)
    groove = np.zeros((S, S))
    k = 1 / n / 2
    for a, b in ((.40, 0), (-.40, 0), (0, .40), (0, -.40)):
        p = np.hypot(u - a, v - b)
        away = (np.abs(u - a) + np.abs(v - b) < 9)
        outer = r > .30
        groove = np.maximum(groove, soft((np.abs(p - .33) - .030) * k, .003) * outer * away)
        groove = np.maximum(groove, soft((np.abs(p - .16) - .022) * k, .003))
    groove = np.maximum(groove, soft((np.abs(r - .17) - .030) * k, .003))
    groove = np.maximum(groove, soft((np.abs(r - .88) - .028) * k, .003))
    tone = np.random.default_rng(17).random((n, n))[cell(Y, n), cell(X, n)]
    speck = grain(rng, 130) * .5 + grain(rng, 220) * .5
    img = base((.36, .355, .34)) * (.78 + .26 * tone + .30 * (speck - .5) + .12 * grain(rng, 6))[..., None]
    dirt = np.maximum(blur(groove, 3) * .75, joint)
    put(img, dirt, (.115, .105, .09))
    return img, blur(-groove * 9 - joint * 7, 2) + speck * 1.5, np.full((S, S), .9), 0 * r


def sgraffito(rng):
    """Esgrafiat de l'Eixample: garlandes i medallons rascats en dos tons."""
    n = 2
    img = base((.545, .345, .235))
    light = np.zeros((S, S))
    for ox, oy in ((0, 0), (.25, .25)):
        u, v = wrap(X + ox, 1 / n), wrap(Y + oy, 1 / n)
        r, t = np.hypot(u, v), np.arctan2(v, u)
        light = np.maximum(light, soft(np.abs(r - .150) - .0055, .003))
        light = np.maximum(light, soft(r - (.060 + .034 * np.abs(np.cos(3 * t))), .003) * (r > .020))
        light = np.maximum(light, soft(np.abs(r - .118 - .010 * np.sin(12 * t)) - .0045, .003))
        for k in range(8):
            a = TAU * k / 8 + .2
            du, dv = u - .1835 * np.cos(a), v - .1835 * np.sin(a)
            along, side = du * np.cos(a + .9) + dv * np.sin(a + .9), -du * np.sin(a + .9) + dv * np.cos(a + .9)
            light = np.maximum(light, soft(np.abs(side) - .011 * np.clip(1 - (along / .030) ** 2, 0, 1), .003) * (np.abs(along) < .030))
    scratch = grain(rng, 110)
    put(img, light * (.86 + .14 * (grain(rng, 13) > .30)), (.74, .655, .50))
    img = img * (.88 + .22 * scratch)[..., None]
    return wear(img, rng, .2), blur(light, 1) * 5 + scratch * 1.6, np.full((S, S), .9), 0 * light


def scale_roof(rng):
    """Escata vidriada; surt neutra i el color el posa la fila del material."""
    n = 8
    img, h = base((.10, .10, .10)), np.zeros((S, S))
    tones = np.random.default_rng(31).random((2 * n, n))
    # De dalt a baix: cada filera tapa el cap de la de sota
    for k in range(2 * n + 2, -2, -1):
        cy = k / n / 2
        shift = .5 / n if k % 2 else 0.0
        u, v = wrap(X + shift, 1 / n), cy - Y
        w = .5 / n
        shape = np.where(v > 0, np.abs(u) - w * .97, np.hypot(u, v) - w * .97)
        inside = soft(shape, .002) * (v < .066) * (v > -w)
        tone = tones[k % (2 * n), np.floor((X + shift) * n).astype(int) % n]
        lit = np.clip(1.02 - .75 * np.clip((v + w * .2) / (w * 1.9), 0, 1), .25, 1.1)
        put(img, inside, (.80, .80, .78), (.72 + .36 * tone) * lit)
        h = h * (1 - inside) + inside * (9 - (v + w) * 95 + 14 * np.clip(-shape / w, 0, .25))
    return wear(img, rng, .15), h, np.full((S, S), .17), 0 * h


def hydraulic(rng):
    """Mosaic hidràulic: cub i estel en gris, crema i vermell apagat."""
    n = 4
    u, v, joint, _ = tile_frame(n, .0010)
    r, t = np.hypot(u, v), np.arctan2(v, u)
    k = 1 / n / 2
    img = base((.60, .55, .44))
    put(img, soft((.80 - (np.abs(u) + np.abs(v)) / 1.25) * k), (.20, .22, .22))
    put(img, soft((.96 - (np.abs(u) + np.abs(v)) / 1.25) * k), (.40, .16, .12))
    put(img, soft((r - .58 - .13 * np.cos(8 * t)) * k), (.40, .16, .12))
    put(img, soft((r - .42 - .10 * np.cos(8 * t)) * k), (.60, .55, .44))
    put(img, soft((r - .24) * k), (.20, .22, .22))
    put(img, joint, (.20, .18, .15))
    img = img * (.90 + .16 * grain(rng, 90))[..., None]
    return wear(img, rng, .28), -joint * 3, .48 + .3 * joint, 0 * r


def plane_bark(rng):
    """Escorça de plàtan que es pela a plaques: oliva, gris i crema, amb les vores alçades."""
    def field(a, b, c):
        g = .55 * grain(rng, a) + .30 * grain(rng, b) + .15 * grain(rng, c)
        return (g - g.min()) / (g.max() - g.min())
    img, h = base((.37, .34, .24)), np.zeros((S, S))
    for color, cut, args in (((.50, .45, .33), .50, (5, 11, 23)), ((.30, .31, .20), .60, (6, 13, 29)), ((.70, .64, .47), .60, (5, 12, 27)), ((.78, .73, .58), .70, (7, 15, 31))):
        f = field(*args)
        m = np.clip((f - cut) / .012, 0, 1)
        edge = np.clip(1 - np.abs(f - cut) / .018, 0, 1)
        img = img * (1 - m[..., None]) + np.array(color) * m[..., None]
        img = img * (1 - .30 * edge[..., None])
        h = h - m * 1.6
    fine = grain(rng, 60)
    return img * (.90 + .16 * fine + .08 * grain(rng, 17))[..., None], h + fine * .5, .86 + .08 * fine, np.zeros((S, S))


SETS = {f.__name__.replace("_", ""): f for f in (
    nasrid_star, nasrid_lace, nasrid_wave, yeseria, tapial, tec_solar, cabanyal_a, cabanyal_b, cabanyal_c, cabanyal_d,
    mussels, crater_glass, mudejar, trencadis, panot, sgraffito, scale_roof, hydraulic, plane_bark)}


def importer(path, normal):
    """Fitxa d'importació com la dels altres conjunts; Godot hi afegeix l'identificador."""
    if os.path.exists(path + ".import"):
        return
    model = os.path.join(OUT, "metrotile", "metrotile_%s.jpg.import" % ("normal" if normal else "color"))
    text = open(model, encoding="utf-8").read()
    params = text[text.index("[params]"):]
    with open(path + ".import", "w", encoding="utf-8", newline="\n") as f:
        f.write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n' + re.sub("\r", "", params))


def write(folder, slot, rgb):
    PM.put_file(folder, slot, rgb)
    importer(os.path.join(OUT, folder, "%s_%s.jpg" % (folder, slot)), slot == "normal")


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for i, (name, fn) in enumerate(SETS.items()):
        if args and name not in args:
            continue
        rgb, h, rough, metal = fn(np.random.default_rng(300 + i))
        gy, gx = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2, (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / 2
        nm = np.dstack([-gx * .5, gy * .5, np.ones_like(h)])
        write(name, "color", np.clip(rgb, 0, 1))
        write(name, "normal", nm / np.linalg.norm(nm, axis=2, keepdims=True) * .5 + .5)
        dirt = np.clip(1 - blur(np.maximum(blur(h, 6) - h, 0), 1) * .12, .45, 1)
        write(name, "orm", np.dstack([dirt, np.clip(rough, 0.05, 1), metal]))
        print("PINTAT", name)


if __name__ == "__main__":
    main()
