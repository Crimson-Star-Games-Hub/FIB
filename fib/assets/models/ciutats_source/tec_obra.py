"""Tecnat d'Al-Andalus, obra dels mutants: murs, arcs, gelosies solars, cúpula i pèrgola.

La geometria nassarita és la tecnologia: les gelosies són plaques solars, els estels
són llums i els canals refrigeren les màquines. Tot net i sencer. Encaixa amb la
quadrícula de 4 m i plantes de 3,2 m dels `KC_Mod*`: l'origen dels murs és al mig de la
base, al pla de fora, i la paret va cap endins (+Y).
"""
from ciutats_parts import *  # noqa: F401,F403

STUCCO, LACE, TILE, TURQ = "MAT_KcStuccoWhite", "MAT_KcYeseriaClean", "MAT_KcNasridStar", "MAT_KcGlazeTurquoise"
SOLAR, WARM, MARBLE = "MAT_KcTecSolar", "MAT_KcLampTecWarm", "MAT_KcMarbleWhite"
T = 0.40


def dado(face, u0, u1, o, h=1.15, mat=TILE):
    """Sòcol de mosaic amb rivet de llautó."""
    f(face, (u0 + u1) / 2, o + 0.012, h / 2, u1 - u0, 0.024, h, mat, 0.0)
    f(face, (u0 + u1) / 2, o + 0.022, h + 0.03, u1 - u0, 0.044, 0.06, BRASS, 0.0)
    f(face, (u0 + u1) / 2, o + 0.020, 0.06, u1 - u0, 0.040, 0.12, MARBLE, 0.0)


def crown(face, u0, u1, o, z):
    """Fris de guix tallat i cornisa fina."""
    f(face, (u0 + u1) / 2, o + 0.015, z - 0.33, u1 - u0, 0.03, 0.42, LACE, 0.0)
    for dz in (-0.56, -0.10):
        f(face, (u0 + u1) / 2, o + 0.020, z + dz, u1 - u0, 0.04, 0.035, BRASS, 0.0)
    moulding(face, u0, u1, o, z - 0.08, ((0.03, 0.0), (0.05, 0.02), (0.05, 0.05), (0.0, 0.08)), MARBLE)


@asset("TEC_MurEstuc", "Mur d'estuc amb sòcol de mosaic", "modul", "tecnat", budget=5000)
def mur_estuc():
    """Tram de 4 m × 3,2 m, amb dos estels de llum encastats."""
    add(wall("s", -2, 2, 0, 3.2, -T, 0, STUCCO, (), None, 0.0))
    for face, o in (("s", 0.0), ("n", T)):
        dado(face, -2, 2, o)
        crown(face, -2, 2, o, 3.2)
    for u in (-1.0, 1.0):
        star_plate("s", u, -0.004, 2.0, 0.20, 0.012, WARM)
        star_ring("s", u, 0.0, 2.0, 0.25, 0.05, 0.035, BRASS)
        anchor("light", (u, -0.25, 2.0))
    solid((4, T, 3.2), (0, T / 2, 1.6))


@asset("TEC_ArcPorta", "Arc de ferradura amb porta corredissa", "modul", "tecnat", budget=12000)
def arc_porta():
    """Tram de 4 m amb pas lliure de 1,7 × 2,7 m: les fulles de vidre van amagades a la paret, mig obertes."""
    w, h, zs = 2.3, 2.95, 1.46
    add(wall("s", -2, 2, 0, 3.6, -T, 0, STUCCO, [rect_hole(0, 0, w, h)], None, 0.0))
    for face, o0, o1, o in (("s", -T, 0.0, 0.0),):
        curve = arch_panel(face, 0, 0, w, h, zs, "ferradura", o0 + 0.002, o1 - 0.002, STUCCO, inner=1.74)
    for face, o in (("s", 0.0), ("n", T)):
        arch_band(face, curve, o, 0.13, 0.045, LACE)
        for s in (-1, 1):
            dado(face, min(s * 1.15, s * 2), max(s * 1.15, s * 2), o)
            f(face, s * 1.20, o + 0.03, 1.24, 0.10, 0.06, 2.48, BRASS, 0.0)
        f(face, 0, o + 0.03, 3.05, 2.50, 0.06, 0.08, BRASS, 0.0)
        for i in range(5):
            star_plate(face, -0.96 + 0.48 * i, o + 0.0, 3.30, 0.13, 0.035, WARM if i % 2 == 0 else TURQ)
        f(face, 0, o + 0.012, 3.30, 2.9, 0.02, 0.40, LACE, 0.0)
        f(face, 0, o + 0.03, 3.565, 4, 0.06, 0.07, MARBLE, 0.0)
    # Fulles de vidre gelosia, gairebé recollides
    for s in (-1, 1):
        star_screen("s", s * 1.03, -T / 2 - 0.02, 1.02, 0.30, 1.90, 0.30, 0.018, 0.03, BRASS, "MAT_KcGlassFrost", frame=False)
        solid((0.85, T, 3.6), (s * 1.575, T / 2, 1.8))
    f("s", 0, -T / 2, 0.012, 2.2, T, 0.024, BRASS, 0.0)
    solid((4, T, 0.65), (0, T / 2, 3.27))
    anchor("door", (0, 0, 0), 0, 1.7, 2.7)
    anchor("light", (0, -0.35, 3.1))


@asset("TEC_GelosiaSolar", "Gelosia solar", "modul", "tecnat", budget=15000)
def gelosia_solar():
    """Tram de 4 m: plaques en estel dins d'un marc de llautó que es veu a banda i banda."""
    for s in (-1, 1):
        f("s", s * 1.90, -0.14, 1.60, 0.20, 0.28, 3.2, STUCCO, 0.012)
    f("s", 0, -0.14, 0.16, 3.62, 0.30, 0.32, MARBLE, 0.012)
    f("s", 0, -0.14, 3.09, 3.62, 0.28, 0.22, STUCCO, 0.012)
    star_screen("s", 0, -0.14, 1.65, 3.52, 2.60, 0.86, 0.045, 0.07, BRASS, SOLAR)
    for i in range(4):
        for k in range(3):
            star_plate("s", -1.32 + 0.88 * i, -0.13, 0.35 + 0.8667 * (k + 0.5), 0.11, 0.05, "MAT_KcLampTurquoise" if (i + k) % 3 == 0 else BRASS, turn_=pi / 8)
    f("s", 0, 0.02, 3.09, 3.62, 0.03, 0.05, BRASS, 0.0)
    pipe([(-1.86, 0.30, 0.25), (-1.86, 0.30, 0.10), (1.86, 0.30, 0.10), (1.86, 0.30, 0.25)], 0.022, BRASS, 0.05, 8)
    solid((4, 0.28, 3.2), (0, 0.14, 1.6))
    anchor("light", (0, -0.4, 1.6))


@asset("TEC_ColumnaLlum", "Columna amb nervi de llum", "modul", "tecnat", prop=True, budget=6000)
def columna_llum():
    """Quatre columnetes de marbre al voltant d'un nucli que il·lumina; 3,6 m."""
    turn([(0, 0), (0.46, 0), (0.46, 0.10), (0.40, 0.14), (0.40, 0.30), (0.34, 0.36), (0, 0.36)], MARBLE, segs=8, angle=20, rot=(0, 0, pi / 8))
    add(L.cylinder(0.075, 2.45, (0, 0, 1.55), mat_name=WARM, segments=12))
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        x, y = 0.19 * cos(a), 0.19 * sin(a)
        turn([(0.075, 0), (0.075, 0.05), (0.05, 0.10), (0.05, 2.25), (0.07, 2.30), (0.05, 2.36), (0.05, 2.42), (0, 2.42)], MARBLE, (x, y, 0.36), segs=10)
    for z in (1.15, 1.95):
        ring(0.255, 0.018, (0, 0, z), BRASS, a=24, b=6)
    prof = [(0.44, 2.76), (0.52, 2.90), (0.52, 2.98), (0.66, 3.12), (0.66, 3.22), (0.84, 3.38), (0.84, 3.52)]
    add(loft([[(sx * q / 2, sy * q / 2, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in prof], "Capitell", LACE))
    f("s", 0, 0, 3.56, 0.92, 0.92, 0.08, MARBLE, 0.008)
    for face in "snew":
        star_plate(face, 0, 0.42, 3.44, 0.06, 0.02, WARM)
    solid((0.62, 0.62, 3.6), (0, 0, 1.8))
    anchor("light", (0, 0, 1.6))


@asset("TEC_CupulaEstels", "Cúpula d'estels sobre tambor", "modul", "tecnat", budget=24000)
def cupula_estels():
    """Cobreix un tram de 8 × 8 m: es posa sobre quatre murs de 2 × 2. Tambor vuitavat amb estels i closca vidrada."""
    f("s", 0, 0, 0.10, 8.0, 8.0, 0.20, STUCCO, 0.02)
    f("s", 0, 0, 0.24, 8.16, 8.16, 0.10, MARBLE, 0.02)
    r = 3.45
    corners = [(r / cos(pi / 8) * cos(pi / 8 + tau * i / 8), r / cos(pi / 8) * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    add(L.prism_xy(corners, 0.25, 1.85, mat_name=STUCCO, bevel=0.02))
    sweep(corners, 1.62, closed_profile(((0.02, 0.0), (0.06, 0.04), (0.06, 0.12), (0.16, 0.18), (0.16, 0.26), (0.0, 0.30))), MARBLE)
    sweep(corners, 0.27, closed_profile(((0.03, 0.0), (0.03, 0.30), (0.0, 0.33))), TILE)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            f("s", 0, r + 0.004, 1.12, 1.9, 0.02, 0.86, LACE, 0.0)
            star_plate("s", 0, r + 0.012, 1.12, 0.36, 0.02, WARM)
            star_ring("s", 0, r + 0.014, 1.12, 0.43, 0.07, 0.05, BRASS)
            for s in (-1, 1):
                star_plate("s", s * 0.70, r + 0.012, 1.12, 0.17, 0.03, TURQ)
    dome(0, 0, 1.84, 3.30, 2.75, "MAT_KcGlazeTurquoise", 32, 16, BRASS, 0.085, 1.12)
    for i in range(16):
        a = tau * (i + 0.5) / 16
        for t, k in ((0.34, 0.24), (0.62, 0.17)):
            # Estels encastats a la closca: seguint la mateixa corba de `dome`
            q = 3.30 * cos(pi / 2 * t) ** (1 / 1.12)
            zz = 2.75 * sin(pi / 2 * t)
            q *= 1 + 0.12 * 0.55 * sin(pi * min(1.0, zz / 2.75 * 1.25))
            tilt = pi / 2 * t * 0.86
            with group((q * cos(a), q * sin(a), 1.88 + zz), (-tilt, 0, a + pi / 2)):
                star_plate("s", 0, -0.02, 0, k, 0.06, WARM)
    finial(0, 0, 4.58, 1.3)
    solid((8, 8, 0.3), (0, 0, 0.15))
    solid((6.9, 6.9, 1.6), (0, 0, 1.05))
    solid((5.0, 5.0, 2.2), (0, 0, 2.9))
    anchor("light", (0, -3.9, 1.2))


@asset("TEC_PergolaFotovoltaica", "Pèrgola fotovoltaica", "modul", "tecnat", budget=14000)
def pergola():
    """Ombra de 4 × 4 m amb vuit columnetes i sostre de plaques en estel; s'enfila per tots quatre costats."""
    for x in (-1.8, 1.8):
        for y in (-1.8, 1.8):
            slim_column(x, y, 0, 2.95, 0.085, MARBLE, LACE)
    for face in "snew":
        f(face, 0, 1.8, 3.05, 4.0 if face in "sn" else 3.58, 0.24, 0.22, STUCCO, 0.0)
        f(face, 0, 1.925, 3.05, 3.9, 0.02, 0.05, BRASS, 0.0)
        curve = arch_panel(face, 0, 2.05, 3.30, 0.89, 2.06, "escarser", 1.75, 1.85, LACE, inner=3.24)
        arch_band(face, curve, 1.85, 0.05, 0.02, BRASS)
    for i in range(4):
        for k in range(4):
            x, y = -1.35 + 0.9 * i, -1.35 + 0.9 * k
            add(L.box((0.84, 0.84, 0.03), (x, y, 3.22), rot=(0.10, 0, 0), mat_name=SOLAR, bevel=0.0))
    for i in range(5):
        for a, b in (((-1.8 + 0.9 * i, -1.85, 3.17), (-1.8 + 0.9 * i, 1.85, 3.17)), ((-1.85, -1.8 + 0.9 * i, 3.155), (1.85, -1.8 + 0.9 * i, 3.155))):
            add(bar3(a, b, 0.045, 0.05, BRASS, 0.0))
    star_lamp((0, 0, 2.55), 0.18, rod=0.42)
    solid((4, 4, 0.2), (0, 0, 3.15))


@asset("TEC_PavimentCanal", "Paviment amb canal refrigerant", "modul", "tecnat", budget=5000)
def paviment():
    """Rajola de 4 × 4 m: marbre amb faixa de mosaic i canal d'aigua que travessa de davant a darrere."""
    for s in (-1, 1):
        add(L.box((1.70, 4.0, 0.12), (s * 1.15, 0, 0.0), mat_name="MAT_KcTileCream", bevel=0.0))
        add(L.box((0.16, 4.0, 0.03), (s * 0.55, 0, 0.055), mat_name=TILE, bevel=0.0))
        add(L.box((0.12, 4.0, 0.14), (s * 0.27, 0, 0.0), mat_name=MARBLE, bevel=0.0))
        add(L.box((0.03, 4.0, 0.012), (s * 0.195, 0, 0.068), mat_name=BRASS, bevel=0.0))
        for y in (-1.0, 1.0):
            star_top(s * 1.25, y, 0.058, 0.36, TILE)
            star_top(s * 1.25, y, 0.068, 0.12, WARM)
    add(L.box((0.44, 4.0, 0.03), (0, 0, -0.045), mat_name=TURQ, bevel=0.0))
    add(L.box((0.42, 4.0, 0.012), (0, 0, 0.012), mat_name="MAT_KcGlassWaterTank", bevel=0.0))
    for y in (-1.0, 1.0):
        turn([(0, 0), (0.10, 0), (0.10, 0.03), (0.03, 0.05), (0.03, 0.09), (0, 0.10)], BRASS, (0, y, -0.03), segs=8)
    solid((4, 4, 0.12), (0, 0, 0.0))


def star_top(x, y, z, r, mat, h=0.01):
    """Estel pla encastat al paviment."""
    pts = star(r)
    add(loft([[(x + a, y + b, z + q) for a, b in pts] for q in (-0.03, h)], "EstelTerra", mat))
