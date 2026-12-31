"""Barcelona, l'Eixample: façanes de davant i de darrere i coronament.

Com s'uneixen (vegeu `bcn_parts`): cada façana fa 8 o 12 m d'ample i 4 m de fons, amb l'origen al
mig de la base i al pla de fora. Una casa sencera de 8 m de fons és una façana de davant i una
`BCN_FacanaDarrere` d'esquena. El xamfrà va al centre del quadrat de 8 × 8 m de la cantonada,
girat 45°: els catets toquen la mitgera de la primera casa de cada carrer.
"""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import CORNICE, STRING

FLOORS = [PB + FL * k for k in range(N)]
SGR, SGG = "MAT_KcSgraffito", "MAT_KcSgraffitoGreen"
FINE = ((0.03, 0.0), (0.07, 0.03), (0.07, 0.09), (0.02, 0.12))


def balconera(face, u, z, w, h, o, frames, surround=True, blind_=0.0, dark=False, crest=False, frame=JOINERY, depth=0.26, foot=True):
    """Finestra fins a terra dins d'un forat ja fet. Els brancals es guarden a `frames` per fondre'ls en una malla."""
    c = z + h / 2
    window(P, face, u, c, w, h, o - depth, DARKG if dark else GLASS, frame, 2, 1, None, 0.0)
    boxes(face, [(u, o - depth + 0.035, z + 0.42, w - 0.08, 0.05, 0.76)], frame)
    if foot and not surround:
        frames.append((u, o - 0.12, z + 0.02, w + 0.04, 0.34, 0.07))
    if surround:
        frames += [(u + s * (w / 2 + 0.09), o + 0.02, c, 0.18, 0.09, h + 0.02) for s in (-1, 1)]
        frames += [(u, o + 0.03, z + h + 0.10, w + 0.44, 0.13, 0.20), (u, o + 0.07, z + h + 0.23, w + 0.60, 0.26, 0.07)]
    if crest:
        bars([([Vector(place(face, a, o + 0.03, b)) for a, b in curl(u + s * 0.24, z + h + 0.42, 0.16, pi / 2, 0.9, s, 7, 0.6)], place(face, 0, 1, 0)) for s in (-1, 1)], 0.07, MONT, 0.10, sides=3)
        turn([(0.11, 0), (0.13, 0.10), (0.05, 0.24), (0, 0.26)], MONT, place(face, u, o + 0.05, z + h + 0.26), segs=6, angle=50)
    if blind_:
        cord_blind(face, u, o - 0.16, z + h + 0.012, w - 0.06, (h - 0.1) * blind_)


def rustic_base(face, u0, u1, o, holes, z1=PB, mat=MONT, courses=8, deep=0.05):
    """Encoixinat de carreus dels baixos: filades en relleu que s'aturen als forats."""
    rows, h = [], z1 / courses
    for k in range(courses):
        za, zb = h * k + 0.02, h * (k + 1) - 0.02
        cuts = sorted((u - w / 2 - 0.20, u + w / 2 + 0.20) for u, z, w, hh in holes if z - hh / 2 < zb and z + hh / 2 > za)
        at = u0
        for a, b in cuts + [(u1, u1)]:
            if a - at > 0.12:
                rows.append(((at + a) / 2, o + deep / 2 - 0.01, (za + zb) / 2, a - at - 0.02, deep + 0.02, zb - za))
            at = max(at, b)
    return boxes(face, rows, mat)


def crown_cornice(face, u0, u1, o, z=TOP, mat=MONT, step=0.55, parapet=True, wallmat=None):
    """Cornisa gran amb permòdols i ampit; el cavallet acaba a `CAP`."""
    n = max(2, round((u1 - u0) / step))
    boxes(face, [(u0 + (u1 - u0) * (i + 0.5) / n, o + 0.17, z - 0.30, 0.15, 0.38, 0.26) for i in range(n)], mat)
    f(face, (u0 + u1) / 2, o + 0.02, z - 0.52, u1 - u0, 0.09, 0.10, mat, 0.0)
    f(face, (u0 + u1) / 2, o + 0.05, z - 0.08, u1 - u0 - 0.02, 0.18, 0.30, mat, 0.0)
    moulding(face, u0, u1, o + 0.12, z - 0.17, CORNICE, mat)
    if parapet:
        f(face, (u0 + u1) / 2, o - 0.14, (z + CAP) / 2, u1 - u0, 0.28, CAP - z, wallmat or mat, 0.0)
        f(face, (u0 + u1) / 2, o - 0.13, CAP + 0.02, u1 - u0, 0.42, 0.10, mat, 0.0)


@asset("BCN_FacanaRegia", "Façana règia amb esgrafiats", "modul", "barcelona", budget=15500)
def facana_regia():
    """12 m d'ample × 4 de fons: tribuna de pedra a dues plantes, esgrafiats i balustrada. Es junta pels costats amb qualsevol façana del kit."""
    ax = (-4.75, -2.62, 0.0, 2.62, 4.75)
    ground = [(0, 2.05, 2.3, 4.1), (-3.9, 1.95, 2.9, 3.5), (3.9, 1.95, 2.9, 3.5)]
    holes = [(u, z + 1.32, 1.15, 2.55) for k, z in enumerate(FLOORS) for u in ax]
    add(wall("s", -6, 6, 0, PB, -0.45, 0, MONT, ground, None, 0.0))
    add(wall("s", -6, 6, PB, TOP, -0.45, 0, SGR, holes, None, 0.0))
    half_house(12, badalot=2.6, seed=3)
    rustic_base("s", -6, 6, 0.0, ground)
    # Baixos: portal d'arc carpanell i dues botigues
    for u, z, w, h in ground:
        zs = z + h / 2 - 0.9
        c = arch_panel("s", u, zs, w, 0.9, zs, "carpanell" if u else "mig", -0.44, -0.01, MONT, n=10)
        arch_band("s", c, 0.0, 0.24, 0.12, PALE, feet=zs - 0.1 if not u else zs - 0.2)
        f("s", u, 0.10, z + h / 2 + 0.16, 0.30, 0.24, 0.44, PALE, 0.03)
    for s in (-1, 1):
        shopfront("s", s * 3.9, 0.0, 2.9, 3.2, 0.2, 1.0 if s < 0 else 0.62, "MAT_KcMetalGreen", 0.30)
        f("s", s * 3.9, -0.1, 0.1, 2.9, 0.4, 0.2, MONT, 0.0)
        f("s", s * 3.9, -0.32, 3.56, 2.85, 0.05, 0.32, DARKG, 0.0)
    leaf("s", 0, -0.34, 0, 2.24, 2.95, JOINERY)
    f("s", 0, -0.36, 3.5, 2.24, 0.03, 1.1, "MAT_StainedAmber", 0.0)
    bars([[place("s", 0, -0.33, 2.98), place("s", 1.15 * cos(a), -0.33, 2.98 + 1.1 * sin(a))] for a in (tau * j / 16 for j in range(1, 8))] + [[place("s", -1.15, -0.33, 2.98), place("s", 1.15, -0.33, 2.98)]], 0.05, FERRO)
    anchor("door", (0, 0, 0), 0, 2.2, 2.9)
    f("s", 3.9, 0.10, 4.38, 2.5, 0.08, 0.42, BLIND, 0.0)
    text("MERCERIA", place("s", 3.9, 0.145, 4.28), 0.21, PALE, 0.02, res=1)
    anchor("sign", (3.9, -0.15, 4.38))
    moulding("s", -6, 6, 0.0, PB - 0.12, ((0.05, 0.0), (0.12, 0.05), (0.20, 0.12), (0.20, 0.22), (0.04, 0.26)), PALE)
    # Plantes nobles
    frames, rng = [], Random(8)
    for k, z in enumerate(FLOORS):
        for i, u in enumerate(ax):
            if k < 2 and i == 2:
                continue
            blind_ = (0.0, 0.9, 0.0, 0.55, 0.0, 0.35)[(i * 2 + k * 3) % 6]
            balconera("s", u, z + 0.04, 1.15, 2.55, 0.0, frames, True, 0.0 if k == 2 and i == 1 else blind_, (i + k) % 4 == 1, k == 0)
        if k:
            moulding("s", -6, 6, 0.0, z - 0.10, FINE, MONT)
    boxes("s", frames, MONT)
    tribuna("s", [(-1.85, 0.0), (-1.45, 0.95), (1.45, 0.95), (1.85, 0.0)], 0.0, PB + 0.06, FL, 2, PALE, top=False, tint="MAT_StainedBlue")
    for s in (-1, 1):
        c = s * (2.62 + 4.75) / 2
        ferro_balco("s", c, 0.0, PB + 0.04, 3.55, 0.78, belly=0.12, motif="c", gap=0.24, corbels=3, every=1.1)
        for u in (2.62, 4.75):
            ferro_balco("s", s * u, 0.0, FLOORS[1] + 0.04, 1.75, 0.55, belly=0.10, motif=None, gap=0.19)
    ferro_balco("s", 0.0, 0.0, FLOORS[2] + 0.04, 11.4, 0.80, belly=0.08, motif=None, gap=0.28, corbels=6)
    # Als dos pisos de dalt, baranes a ran de paret
    rail = []
    for u in ax:
        for z in FLOORS[3:]:
            rail += [[place("s", u + d, 0.03, z + 0.06), place("s", u + d, 0.03, z + 1.0)] for d in (-0.5, -0.3, -0.1, 0.1, 0.3, 0.5)] + [[place("s", u - 0.62, 0.03, z + q), place("s", u + 0.62, 0.03, z + q)] for q in (0.10, 0.80, 1.0)]
    bars(rail, 0.035, FERRO, sides=3)
    for s in (-1, 1):
        carreus("s", s * 6.0, 0.0, PB + 0.2, TOP - 0.6, -s, MONT, 0.53, 0.46, 0.30)
    # Coronament: balustrada amb un frontó de trencadís
    crown_cornice("s", -6, 6, 0.0, parapet=False)
    balustrada("s", -6, -1.7, 0.05, TOP + 0.05, 0.84, 0.40, PALE, missing=(3, 4), piers=False)
    balustrada("s", 1.7, 6, 0.05, TOP + 0.05, 0.84, 0.40, PALE, missing=(7,))
    gable = [(-1.7, TOP)] + [(-1.7 * cos(pi * t / 12), TOP + 1.0 + 1.35 * sin(pi * t / 12) ** 1.4) for t in (0, 1, 2, 4, 5, 6, 7, 8, 10, 11, 12)] + [(1.7, TOP)]
    add(flat("s", gable, -0.30, 0.0, MONT, "Fronto"))
    add(flat("s", [(a * 0.80, TOP + 0.12 + (b - TOP) * 0.84) for a, b in gable], -0.05, 0.05, TREN, "Trencadis"))
    bars([([Vector(place("s", a, -0.13, b)) for a, b in gable[1:-1]], (0, -1, 0))], 0.20, PALE, 0.50, caps=True)
    ring(0.42, 0.08, place("s", 0, 0.06, TOP + 1.2), PALE, (pi / 2, 0, 0), 10, 4)
    for s in (-1, 1):
        turn([(0.22, 0), (0.12, 0.12), (0.26, 0.42), (0.10, 0.66), (0.15, 0.80), (0, 0.95)], PALE, (s * 5.8, 0.10, TOP + 0.86), segs=8, angle=50)
    # Un segle i mig: clapes, testos, un tendal i bidons al terrat
    for u, z, w, h, s in ((-3.7, 12.0, 1.1, 1.3, 1), (3.68, 17.3, 1.0, 1.5, 2), (-1.3, 18.0, 0.9, 1.2, 3), (1.32, 14.7, 0.8, 0.9, 5)):
        patch("s", u, 0.0, z, w, h, s)
    testos([(u, -0.55, z + 0.04, 0.16) for u, z in ((-5.1, FLOORS[0]), (-2.4, FLOORS[0]), (3.0, FLOORS[2]), (-4.2, FLOORS[2]), (-3.4, FLOORS[2]), (5.0, FLOORS[0]))], 3)
    cord_blind("s", 4.75, 0.0, FLOORS[2] + 2.62, 1.30, 0.75, 0.74, 1.0, CLOTH, FLOORS[2] + 0.03)
    downpipe("s", -5.95 + 0.25, 0.02, TOP - 0.5, 0.3)
    anchor("light", (0, -0.5, 4.4))
    for k in (0, 2):
        anchor("balcony", (-3.68, -0.4, FLOORS[k] + 0.06))


@asset("BCN_FacanaRenda", "Façana senzilla de rendes", "modul", "barcelona", budget=12000)
def facana_renda():
    """8 m d'ample × 4 de fons, tres eixos de balcons plans. L'ampit és llis: hi encaixa `BCN_CoronamentTrencadis`."""
    ax = (-2.65, 0.0, 2.65)
    ground = [(-2.3, 1.75, 2.6, 3.5), (0.45, 1.45, 1.3, 2.9), (2.55, 1.85, 1.9, 2.9)]
    holes = [(u, z + 1.27, 1.12, 2.45) for z in FLOORS for u in ax]
    add(wall("s", -4, 4, 0, PB, -0.45, 0, MONT, ground, None, 0.0))
    add(wall("s", -4, 4, PB, TOP, -0.45, 0, WALL, holes, None, 0.0))
    half_house(8, seed=5, badalot=-1.6)
    boxes("s", [(0, 0.02, z, 8, 0.05, 0.05) for z in (0.9, 3.75, 4.3)] + [(u, 0.03, 0.42, w, 0.08, 0.84) for u, w in ((-3.8, 0.4), (-0.6, 0.8), (1.35, 0.5), (3.75, 0.5))], MONT)
    shopfront("s", -2.3, 0.0, 2.6, 3.5, 0.0, 0.45, PAINT, 0.28)
    leaf("s", 0.45, -0.30, 0, 1.26, 2.35, JOINERY)
    f("s", 0.45, -0.32, 2.62, 1.26, 0.03, 0.5, DARKG, 0.0)
    f("s", 0.45, -0.28, 2.37, 1.28, 0.08, 0.07, JOINERY, 0.0)
    opening("s", (2.55, 1.85, 1.9, 2.9), 0.0, "tapiada", sill=None)
    f("s", 2.55, -0.05, 0.36, 1.9, 0.3, 0.09, MONT, 0.0)
    boxes("s", [(0.45 + s * 0.76, 0.02, 1.5, 0.20, 0.10, 3.0) for s in (-1, 1)] + [(0.45, 0.04, 3.06, 1.95, 0.16, 0.24)], PALE)
    anchor("door", (0.45, 0, 0), 0, 1.25, 2.35)
    signboard("s", -2.3, -0.01, 4.02, 2.5, 0.38, "QUEVIURES", PAINT, CREAM)
    anchor("sign", (-2.3, -0.12, 4.02))
    moulding("s", -4, 4, 0.0, PB - 0.12, STRING, MONT)
    frames = []
    for k, z in enumerate(FLOORS):
        for i, u in enumerate(ax):
            if (i, k) == (2, 3):
                # Pis esventrat i tapat amb taulons
                f("s", u, -0.30, z + 1.27, 1.12, 0.03, 2.45, DARK, 0.0)
                boxes("s", [(u + 0.03 * (j % 2), -0.02 + 0.02 * (j % 2), z + 0.3 + 0.36 * j, 1.5, 0.04, 0.24) for j in range(5)], PLANKG)
            else:
                balconera("s", u, z + 0.04, 1.12, 2.45, 0.0, frames, False, (0.0, 0.62, 0.0, 0.92)[(i + k * 2) % 4] if (i, k) not in ((0, 1), (1, 3), (2, 0)) else 0.0, (i * k) % 3 == 1)
            frames += [(u + s * 0.63, 0.012, z + 1.30, 0.14, 0.045, 2.6) for s in (-1, 1)] + [(u, 0.016, z + 2.69, 1.5, 0.055, 0.18)]
            out = (0.72, 0.66, 0.60, 0.54, 0.40)[k]
            f("s", u, out / 2, z - 0.03, 1.85, out + 0.05, 0.13, MONT, 0.0)
            boxes("s", [(u + s * 0.62, out * 0.35, z - 0.18, 0.12, out * 0.7, 0.18) for s in (-1, 1)], MONT)
            a, e = 0.87, out - 0.05
            forja([(u - a, 0), (u - a, -e), (u + a, -e), (u + a, 0)], z + 0.03, 0.98, 0.16, FERRO, 0.0, "c" if k == 0 else None, 0.55)
        solid((7.2, (0.72, 0.66, 0.60, 0.54, 0.40)[k], 1.2), (0, -(0.72, 0.66, 0.60, 0.54, 0.40)[k] / 2, z + 0.4))
    boxes("s", frames, CREAM)
    # Persianes de cordill per damunt de la barana, roba estesa i tendals
    cord_blind("s", ax[0], 0.0, FLOORS[1] + 2.5, 1.10, 0.75, 0.62, 1.0, BLIND, FLOORS[1] + 0.03)
    cord_blind("s", ax[1], 0.0, FLOORS[3] + 2.5, 1.10, 0.55, 0.50, 1.0, BLIND, FLOORS[3] + 0.03)
    awning("s", ax[2], 0.0, FLOORS[0] + 2.75, 1.55, 0.85, 0.5, CLOTH, FERRO)
    rng = Random(3)
    bars([[place("s", -3.5, 0.56, FLOORS[2] + 0.99), place("s", 0.85, 0.56, FLOORS[2] + 0.99)]], 0.014, DARK)
    for i, (c, w, h, m) in enumerate(((-1.62, 0.55, 0.8, "MAT_KcClothWhite"), (-1.05, 0.42, 0.6, CLOTH), (-1.35, 0.3, 0.45, "MAT_KcClothRed"))):
        sheet(lambda a, b: place("s", c + 0.02 * i + (a - .5) * w, 0.56 + 0.05 * b + 0.03 * sin(a * 9 + i) * b, FLOORS[2] + 0.99 - h * b), 6, 2, 0.008, m)
    testos([(u, -0.34, FLOORS[k] + 0.03, 0.14) for u, k in ((-3.2, 0), (-2.2, 0), (0.6, 1), (2.2, 2), (3.1, 2), (-0.5, 4))], 5)
    # Fris d'esgrafiat, cornisa i ampit llis
    f("s", 0, 0.006, TOP - 0.96, 8, 0.03, 0.50, SGR, 0.0)
    f("s", 0, -0.02, TOP - 0.62, 8, 0.10, 0.20, CREAM, 0.0)
    boxes("s", [(u, 0.02, TOP - 0.94, 0.30, 0.05, 0.54) for u in (-3.85, -1.32, 1.32, 3.85)], CREAM)
    crown_cornice("s", -4, 4, 0.0, wallmat=WALL, step=0.8)
    for u, z, w, h, s in ((-1.35, 9.2, 0.9, 1.6, 1), (1.3, 13.0, 1.0, 1.2, 4), (3.7, 15.9, 0.5, 1.8, 6), (-3.7, 18.2, 0.5, 1.1, 7), (1.3, 6.2, 0.7, 0.7, 8)):
        patch("s", u, 0.0, z, w, h, s)

    cable(place("s", -4, 0.05, PB + 0.55), place("s", 1.3, 0.05, PB + 0.45), 0.12)
    cable(place("s", 1.3, 0.05, PB + 0.45), place("s", 1.3, 0.05, FLOORS[3] - 0.4), 0.0)
    f("s", 1.3, 0.06, PB + 0.45, 0.20, 0.12, 0.26, PAINT, 0.0)
    anchor("light", (0.45, -0.5, 3.3))
    anchor("balcony", (0, -0.35, FLOORS[1] + 0.04))


@asset("BCN_FacanaDarrere", "Façana del darrere amb galeries", "modul", "barcelona", budget=15000)
def facana_darrere():
    """8 m d'ample × 4 de fons: la cara que dona al pati d'illa. Va d'esquena a una façana de davant; les galeries volen 1,3 m."""
    out = 1.3
    ground = [(-2.4, 1.25, 1.2, 2.5), (0.6, 1.9, 2.6, 1.7), (3.0, 1.25, 1.0, 2.5)]
    holes = [(u, z + 1.22, w, 2.36) for z in FLOORS for u, w in ((-2.3, 2.2), (0.55, 1.0), (2.55, 1.8))]
    add(wall("s", -4, 4, 0, PB, -0.40, 0, BRICK, ground, None, 0.0))
    add(wall("s", -4, 4, PB, TOP, -0.40, 0, WALL, holes, None, 0.0))
    half_house(8, front=0.40, seed=9)
    opening("s", ground[1], 0.0, "reixa", cols=3)
    doorway("s", -2.4, 0.0, 1.2, 2.5, surround=None, mat=JOINERY)
    f("s", 3.0, -0.25, 1.25, 1.0, 0.04, 2.5, SHEET, 0.0)
    boxes("s", [(-3.5, 0.03, 0.35, 1.0, 0.10, 0.7), (-0.85, 0.03, 0.35, 1.9, 0.10, 0.7), (0.6, 0.03, 0.35, 2.9, 0.08, 0.7), (3.75, 0.03, 0.35, 0.5, 0.10, 0.7)], MONT)
    for z, w, u in ((3.6, 1.6, -0.9), (2.6, 1.2, 1.9)):
        patch("s", u, 0.0, z, w, 1.1, int(z * 3), WALL)
    for i, (u, z, w, h) in enumerate(holes):
        if w > 1.5:
            window(P, "s", u, z, w, h, -0.25, GLASS if i % 4 else DARKG, JOINERY, 3 if w > 2 else 2, 2, None, 0.0)
        else:
            window(P, "s", u, z, w, h, -0.25, DARKG, JOINERY, 1, 2, None, (0.0, 0.7)[i % 2])
    # Forjats de galeria, muntants de ferro i tancaments
    for k in range(N + 1):
        z = FLOORS[k] if k < N else TOP
        f("s", 0, out / 2 - 0.01, z - 0.08, 7.94, out + 0.02, 0.18, MONT if k < N else MONT, 0.0)
        f("s", 0, out + 0.01, z - 0.10, 7.98, 0.06, 0.24, FERRO, 0.0)
    posts = [[(u, -out + 0.08, z0), (u, -out + 0.08, z1)] for u in (-3.9, -0.55, 1.55, 3.9) for z0, z1 in ((0.0, TOP - 0.1),)]
    bars(posts, 0.13, FERRO, 0.13)
    bars([[place("s", u, out - 0.1, z - 0.75), place("s", u + s * 0.55, out - 0.1, z - 0.18)] for u in (-3.9, -0.55, 1.55, 3.9) for z in FLOORS for s in (-1, 1) if abs(u + s * 0.55) < 3.95], 0.07, FERRO)

    e = out - 0.06
    for k, z in enumerate(FLOORS):
        # Galeria de vidres a l'esquerra
        f("s", -2.22, e, z + 0.48, 3.3, 0.06, 0.94, JOINERY, 0.0)
        boxes("s", [(-3.46 + 0.62 * j, e + 0.035, z + 0.48, 0.46, 0.03, 0.66) for j in range(5)], JOINERY)
        f("s", -2.22, e, z + 1.85, 3.3, 0.02, 1.76, GLASS if k != 3 else DARKG, 0.0)
        boxes("s", [(-3.84 + 0.54 * j, e + 0.01, z + 1.95, 0.07, 0.07, 2.02) for j in range(7)] + [(-2.22, e + 0.012, z + q, 3.3, 0.072, 0.06) for q in (0.97, 2.18, 2.95)], JOINERY)
        boxes("s", [(-3.57 + 0.54 * j, e + 0.018, z + 2.56, 0.46, 0.012, 0.68) for j in range(6) if (j + k) % 5 != 3], "MAT_StainedAmber")
        f("s", -0.56, out / 2, z + 1.5, 0.05, out - 0.1, 2.9, JOINERY, 0.0)
        # Tram obert amb barana
        if k != 2:
            forja([(-0.5, -e), (3.92, -e), (3.92, 0)], z + 0.02, 1.0, 0.19, FERRO, 0, "c" if k == 0 else None, 0.7, posts=False)
        else:
            corrugated(2.3, 2.75, (2.72, -e - 0.01, z + 1.45), SHEET, pitch=0.16, amp=0.02, bend=0.03, seed=4)
            forja([(-0.5, -e), (1.5, -e)], z + 0.02, 1.0, 0.19, FERRO, 0, None, posts=False)
            boxes("s", [(2.72, e - 0.03, z + q, 2.4, 0.05, 0.07) for q in (0.15, 1.45, 2.75)], JOINERY)
    solid((7.95, out, TOP - PB + 0.2), (0, -out / 2, (TOP + PB) / 2))
    for u in (-3.9, -0.55, 1.55, 3.9):
        solid((0.16, 0.16, PB - 0.2), (u, -out + 0.08, (PB - 0.2) / 2))
    # Persianes, roba estesa, safareig i canonades
    cord_blind("s", 2.75, out - 0.04, FLOORS[4] + FL - 0.15, 2.0, 2.0)
    cord_blind("s", 0.5, out - 0.04, FLOORS[1] + FL - 0.15, 1.9, 1.7)
    for k, u, w in ((0, 2.6, 2.3), (3, 1.2, 2.6)):
        z = FLOORS[k] + 1.75
        bars([[place("s", u - w / 2, out + 0.42, z), place("s", u + w / 2, out + 0.42, z)]], 0.014, DARK)
        bars([[place("s", u + s * w / 2, out - 0.08, z - 0.80), place("s", u + s * w / 2, out + 0.46, z + 0.02)] for s in (-1, 1)], 0.035, RUST)
        for i, (c, ww, h, m) in enumerate(((-0.75, 0.6, 0.95, "MAT_KcClothWhite"), (0.05, 0.5, 0.7, CLOTH), (0.75, 0.65, 0.85, "MAT_KcClothWhite"))):
            sheet(lambda a, b: place("s", u + c + (a - .5) * ww, out + 0.42 + 0.03 * sin(a * 9 + i) * b, z - h * b), 6, 2, 0.008, m)
    for u in (3.62, -0.40):
        downpipe("s", u, 0.0, TOP - 0.3, 0.2)
    for i, (u, k) in enumerate(((0.0, 0), (0.6, 0), (3.4, 3), (2.4, 1), (3.3, 1))):
        testos([(u, -1.0, FLOORS[k] + 0.0, 0.17)], i)
    creeper("s", 3.4, out + 0.02, 0.0, FLOORS[1] + 1.2, 1.1, 230, 5)
    f("s", 0, -0.12, TOP + 0.44, 8, 0.24, 0.9, WALL, 0.0)
    f("s", 0, -0.12, TOP + 0.92, 8, 0.36, 0.08, MONT, 0.0)
    water_tank(1.8, 2.4, TOP + 0.05, 0.6, 1.1)

    anchor("light", (-0.9, -0.5, 3.4))


@asset("BCN_CoronamentTrencadis", "Coronament de trencadís", "modul", "barcelona", budget=8000)
def coronament():
    """8 m d'ample i 4 d'alt. Es posa sobre l'ampit d'una façana de 8 m: origen a z = 21,77 (`BCN_FacanaRenda`)."""
    H = lambda u: 1.0 + 2.15 * 2.718 ** (-(u / 1.35) ** 2) + 0.42 * cos(u * pi / 2) * (abs(u) > 1.4) + 0.15
    eyes = [(-0.62, 0.62, 0.42, 0.72), (-2.55, -1.75, 0.34, 0.70), (1.75, 2.55, 0.34, 0.70)]
    fn = lambda u, t, o: Vector((u, -o, H(u) * t))
    us = grid(-4, 4, 0.36, [v for q in eyes for v in q[:2]], 0.16)
    skin(fn, us, [0, 0.16, 0.34, 0.42, 0.56, 0.70, 0.72, 1.0], eyes, 0.36, TREN, back=True)
    soft_corners(fn, eyes, 0.36, 0.35, TREN, low=True, n=3)
    bars([([fn(u, 1.0, -0.18) + Vector((0, 0, 0.05)) for u in us], (0, 0, 1))], 0.52, "MAT_KcScaleGreen", 0.18, caps=True, shade=50)
    f("s", 0, -0.17, 0.10, 8.0, 0.46, 0.20, MONT, 0.02)
    for a, b, c, d in eyes:
        # Òculs amb reixa d'espiral
        cu, z0, z1 = (a + b) / 2, H((a + b) / 2) * c, H((a + b) / 2) * d
        cz, r = (z0 + z1) / 2, min(b - a, z1 - z0) / 2
        pts = curl(cu, cz, r * 0.98, pi / 2, 2.2, 1 if cu <= 0 else -1, 22, 0.86)
        bars([([Vector(place("s", p, -0.16, q)) for p, q in pts], (0, -1, 0))], 0.045, FERRO, 0.05)
        bars([[place("s", cu, -0.16, z0 - 0.03), place("s", cu, -0.16, z1 + 0.05)], [place("s", a - 0.03, -0.16, cz), place("s", b + 0.03, -0.16, cz)]], 0.04, FERRO)
    rng = Random(2)
    kinds = ("MAT_KcScaleBlue", "MAT_KcScaleYellow", "MAT_KcScaleGreen")
    for i in range(18):
        u = rng.uniform(-3.7, 3.7)
        z = H(u) * rng.uniform(0.18, 0.92)
        if all(not (a - 0.2 < u < b + 0.2 and c - 0.12 < z / H(u) < d + 0.12) for a, b, c, d in eyes):
            r = rng.uniform(0.09, 0.17)
            turn([(r, -0.05), (r, 0.03), (r * 0.6, 0.06), (0, 0.06)], kinds[i % 3], place("s", u, 0, z), (pi / 2, 0, 0), segs=9, angle=60)
    # Remats: brot de ferro al mig i boles als extrems
    z = H(0) + 0.1
    turn([(0.30, 0), (0.20, 0.16), (0.36, 0.46), (0.40, 0.62), (0.16, 0.86), (0, 0.9)], kinds[0], (0, 0.18, z - 0.03), segs=10, angle=50)
    bars([[Vector((0, 0.18, z + 0.8)), Vector((0.10 * cos(a), 0.18 + 0.10 * sin(a), z + 1.15)), Vector((0.30 * cos(a), 0.18 + 0.30 * sin(a), z + 1.35))] for a in (tau * j / 5 for j in range(5))] + [[Vector((0, 0.18, z + 0.8)), Vector((0, 0.18, z + 1.75))]], 0.04, FERRO, caps=True)
    for u in (-3.74, 3.74):
        turn([(0.22, 0), (0.14, 0.14), (0.14, 0.24)], MONT, (u, 0.18, H(u) + 0.08), segs=10)
        ball(0.27, (u, 0.18, H(u) + 0.50), TREN, segs=10)
    # Darrere: tornapuntes de maó i una guaita feta amb taulons
    for u in (-2.9, 0.0, 2.9):
        add(loft([[(u + d, y, zz) for y, zz in ((0.30, 0.0), (1.05, 0.0), (0.85, 0.25), (0.30, H(u) * 0.72))] for d in (-0.13, 0.13)], "Contrafort", BRICK))
        solid((0.26, 0.7, 0.8), (u, 0.7, 0.4))
    f("s", 1.45, -0.80, 0.62, 2.6, 0.86, 0.06, PLANK, 0.0)
    solid((2.6, 0.86, 0.08), (1.45, 0.80, 0.62))
    bars([[(x, y, 0.0), (x, y, 0.62)] for x in (0.3, 2.65) for y in (0.45, 1.15)], 0.08, TIMBER)
    anchor("npc", (1.45, 0.82, 0.66))
    for a, b in ((-4.0, -1.0), (-1.0, 1.0), (1.0, 4.0)):
        solid((b - a, 0.40, 3.0 if a == -1.0 else 1.2), ((a + b) / 2, 0.18, 1.5 if a == -1.0 else 0.6))
