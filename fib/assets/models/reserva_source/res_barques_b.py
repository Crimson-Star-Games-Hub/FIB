"""Estris de navegar i de bus: batiscaf, escafandre, rems, forabord, armilles i salvavides."""
from math import cos, pi, sin, tau

from mathutils import Vector, noise

from furn_lib import P, ball, bar, box, cushion, cyl, group, pipe, ring, sheet
from res_barques import outboard
from res_mar_lib import BRASS, turn, GREY, IRON, PINE, ROPE, RUST, coil, drop, limb, oar, rope, slim, solid

FAMILY = "mar"
COPPER, STEEL, RUBBER = "MAT_FnCopper", "MAT_FnSteel", "MAT_FnRubber"


# --- Minisubmarí --------------------------------------------------------------------

def _port(loc, rot, r=0.20, glass="MAT_RvGlassSmoke", mat=BRASS, bolts=10):
    """Ull de bou amb brida i cargols; mira cap a +Z local."""
    with group(loc, rot):
        turn([(0, -0.03), (r * 1.25, -0.03), (r * 1.25, 0.018), (r * 1.05, 0.034), (r * 0.98, 0.034), (r * 0.94, 0.012), (0, 0.012)], mat, segs=26)
        turn([(0, 0.0), (r * 0.955, 0.0), (r * 0.93, 0.020), (r * 0.5, 0.034), (0, 0.038)], glass, segs=22)
        for i in range(bolts):
            a = tau * i / bolts
            cyl(0.012, 0.016, (r * 1.15 * cos(a), r * 1.15 * sin(a), 0.030), STEEL, segs=6)


def minisub():
    """Batiscaf de butxaca groc: casc reblat, torreta, finestra de proa, hèlix i patins."""
    Y = "MAT_RvPaintYellow"
    zc = 1.02
    prof = [(-1.95, 0.10), (-1.85, 0.20), (-1.50, 0.38), (-1.0, 0.57), (-0.4, 0.68), (0.3, 0.70), (0.9, 0.67), (1.25, 0.56), (1.45, 0.42), (1.52, 0.30)]
    turn([(0, -1.95)] + [(r, y) for y, r in prof] + [(0, 1.52)], Y, (0, 0, zc), (-pi / 2, 0, 0), 36, 40)
    for y, r in ((-1.0, 0.57), (-0.35, 0.684), (0.35, 0.700), (0.95, 0.655)):
        turn([(r - 0.02, -0.035), (r + 0.012, -0.030), (r + 0.012, 0.030), (r - 0.02, 0.035)], Y, (0, y, zc), (-pi / 2, 0, 0), 36)
        for i in range(24):
            a = tau * (i + 0.5) / 24
            ball(0.011, ((r + 0.013) * cos(a), y, zc + (r + 0.013) * sin(a)), "MAT_FnYellow", segs=6)
    _port((0, 1.50, zc), (-pi / 2, 0, 0), 0.30, bolts=14)
    for s in (-1, 1):
        _port((s * 0.655, 0.65, zc + 0.16), (0, s * (pi / 2 - 0.22), 0), 0.13, bolts=8)
        _port((s * 0.655, -0.02, zc + 0.16), (0, s * (pi / 2 - 0.22), 0), 0.13, bolts=8)
    # Torreta amb escotilla i ullets.
    rows = []
    for z, w, l, c in ((0.52, 0.34, 0.60, 0.0), (0.72, 0.31, 0.52, 0.0), (1.02, 0.28, 0.46, -0.02), (1.08, 0.25, 0.43, -0.02)):
        rows.append([(w * cos(a), c + l * sin(a) * (1.0 if sin(a) > 0 else 1.15), zc + z) for a in (tau * j / 28 for j in range(28))])
    solid(rows, Y, 40.0)
    turn([(0, 0), (0.225, 0), (0.24, 0.015), (0.235, 0.045), (0.16, 0.085), (0, 0.10)], "MAT_RvPaintOrange", (0, -0.02, zc + 1.075), segs=26)
    ring(0.085, 0.010, (0, -0.02, zc + 1.20), STEEL, a=20, b=6)
    for a in (0, pi / 2):
        bar((-0.08 * cos(a), -0.02 - 0.08 * sin(a), zc + 1.20), (0.08 * cos(a), -0.02 + 0.08 * sin(a), zc + 1.20), 0.012, 0.012, STEEL)
    cyl(0.014, 0.05, (0, -0.02, zc + 1.175), STEEL, segs=8)
    _port((0, 0.445, zc + 0.86), (-pi / 2 + 0.14, 0, 0), 0.095, bolts=8)
    pipe([(0.12, -0.40, zc + 1.05), (0.12, -0.40, zc + 1.75), (0.12, -0.28, zc + 1.80)], 0.022, "MAT_FnBronzeDark", 0.05, 10)
    # Tancs de llast, patins i baranes.
    for s in (-1, 1):
        limb([(s * 0.66, -1.05, zc - 0.40), (s * 0.68, -0.92, zc - 0.40), (s * 0.68, 0, zc - 0.40), (s * 0.68, 0.92, zc - 0.40), (s * 0.66, 1.05, zc - 0.40)], [0.05, 0.165, 0.17, 0.165, 0.05], "MAT_RvPaintOrange", 18, steps=3)
        for y in (-0.62, 0.62):
            ring(0.172, 0.010, (s * 0.68, y, zc - 0.40), STEEL, (pi / 2, 0, 0), 20, 5)
            pipe([(s * 0.40, y, zc - 0.50), (s * 0.60, y, 0.30), (s * 0.62, y, 0.05)], 0.030, STEEL, 0.1, 9)
        pipe([(s * 0.62, -1.15, 0.045), (s * 0.62, 1.10, 0.045), (s * 0.62, 1.38, 0.20)], 0.040, STEEL, 0.2, 10)
        pipe([(s * 0.33, -0.55, zc + 0.60), (s * 0.34, -0.55, zc + 0.78), (s * 0.34, 0.65, zc + 0.78), (s * 0.33, 0.65, zc + 0.60)], 0.014, STEEL, 0.06, 8)
        # Aletes de popa.
        solid([[(s * x, y, zc + dz) for x, y in ((0.10, -1.25), (0.74, -1.62), (0.74, -1.92), (0.08, -1.88))] for dz in (-0.016, 0.016)], "MAT_RvPaintOrange", 20.0)
        solid([[(dx, y, zc + s * z) for z, y in ((0.10, -1.25), (0.60, -1.66), (0.60, -1.95), (0.08, -1.88))] for dx in (-0.016, 0.016)], "MAT_RvPaintOrange", 20.0)
    turn([(0, 0), (0.07, 0), (0.065, 0.10), (0.03, 0.17), (0, 0.18)], BRASS, (0, -1.94, zc), (pi / 2, 0, 0), 16)
    for i in range(4):
        a = tau * i / 4 + 0.4
        rows = []
        for j in range(6):
            u = j / 5
            r, w = 0.04 + 0.21 * u, 0.02 + 0.055 * sin(pi * min(1, u * 0.85 + 0.12))
            c, s = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
            d = s * cos(0.8 - 0.35 * u) + Vector((0, 1, 0)) * sin(0.8 - 0.35 * u)
            nn = d.cross(c)
            rows.append([Vector((0, -2.02, zc)) + c * r + d * w * p + nn * q for p, q in ((-1, 0), (0, 0.006), (1, 0), (0, -0.005))])
        solid(rows, BRASS, 60.0)
    turn([(0.262, -0.07), (0.275, -0.07), (0.285, 0), (0.270, 0.07), (0.258, 0.07), (0.262, -0.07)], STEEL, (0, -2.02, zc), (pi / 2, 0, 0), 30)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        bar((0.10 * cos(a), -1.83, zc + 0.10 * sin(a)), (0.268 * cos(a), -2.0, zc + 0.268 * sin(a)), 0.02, 0.012, STEEL)
    # Focus i braç articulat.
    for s in (-1, 1):
        pipe([(s * 0.40, 0.95, zc + 0.48), (s * 0.42, 1.05, zc + 0.66)], 0.016, STEEL, 0, 8)
        turn([(0, -0.09), (0.05, -0.085), (0.085, -0.02), (0.095, 0.05), (0.10, 0.055), (0.088, 0.055), (0, 0.045)], IRON, (s * 0.42, 1.08, zc + 0.70), (-pi / 2 - 0.1, 0, 0), 18)
        turn([(0, 0.046), (0.084, 0.050), (0.05, 0.066), (0, 0.070)], "MAT_FnGlassDirty", (s * 0.42, 1.08, zc + 0.70), (-pi / 2 - 0.1, 0, 0), 16)
    arm = [(0.30, 1.20, zc - 0.38), (0.42, 1.62, zc - 0.30), (0.30, 2.0, zc - 0.62)]
    for a, b, r in ((arm[0], arm[1], 0.040), (arm[1], arm[2], 0.032)):
        limb([a, b], [r, r * 0.85], STEEL, 10, steps=2)
    for q in arm[:2]:
        cyl(0.055, 0.10, q, IRON, (0, pi / 2, 0), 14, 0.006)
    for a in (-0.5, 0.5):
        pipe([arm[2], (0.30 + 0.07 * a * 2, 2.08, zc - 0.68), (0.30 + 0.02 * a, 2.18, zc - 0.76)], 0.013, IRON, 0.03, 7, 3, 0.007)
    drop()
    slim()


# --- Escafandre -------------------------------------------------------------------------

def helmet():
    """Casc de bus de coure amb pitral; la base del pitral és a z = 0."""
    rows = []
    for z, w, d in ((0.0, 0.235, 0.205), (0.012, 0.235, 0.205), (0.055, 0.215, 0.180), (0.105, 0.165, 0.140), (0.135, 0.128, 0.122), (0.150, 0.122, 0.120)):
        dip = 0.030 if z < 0.02 else 0.0
        rows.append([(w * cos(a), d * sin(a), z - dip * sin(a) ** 2 + 0.030) for a in (tau * j / 28 for j in range(28))])
    solid(rows, COPPER, 50.0)
    for i in range(12):
        a = tau * (i + 0.5) / 12
        x, y = 0.228 * cos(a), 0.198 * sin(a)
        turn([(0, 0), (0.013, 0), (0.013, 0.010), (0.006, 0.012), (0.006, 0.026), (0, 0.026)], BRASS, (x * 0.96, y * 0.96, 0.071), segs=8)
    turn([(0.120, 0), (0.136, 0.0), (0.138, 0.010), (0.136, 0.034), (0.120, 0.036)], BRASS, (0, 0, 0.172), segs=28)
    turn([(0, 0.18), (0.123, 0.18), (0.132, 0.23), (0.148, 0.29), (0.152, 0.345), (0.142, 0.405), (0.112, 0.455), (0.060, 0.487), (0, 0.495)], COPPER, segs=32, angle=80, smooth=3)

    def window(loc, rot, r, grille):
        with group(loc, rot):
            turn([(0, -0.03), (r * 1.22, -0.03), (r * 1.24, 0.016), (r * 1.08, 0.030), (r * 0.98, 0.028), (r * 0.94, 0.008), (0, 0.008)], BRASS, segs=24)
            turn([(0, 0.003), (r * 0.95, 0.003), (r * 0.94, 0.015), (0, 0.018)], "MAT_RvGlassSmoke", segs=20)
            for i in range(8):
                a = tau * i / 8
                cyl(0.0055, 0.010, (r * 1.14 * cos(a), r * 1.14 * sin(a), 0.026), COPPER, segs=6)
            if grille:
                for k in (-0.33, 0.33):
                    pipe([(k * r, -r * 0.98, 0.022), (k * r, -r * 0.75, 0.042), (k * r, r * 0.75, 0.042), (k * r, r * 0.98, 0.022)], 0.0036, BRASS, 0.02, 6, 2)
                    pipe([(-r * 0.98, k * r, 0.022), (-r * 0.75, k * r, 0.045), (r * 0.75, k * r, 0.045), (r * 0.98, k * r, 0.022)], 0.0036, BRASS, 0.02, 6, 2)
    window((0, -0.150, 0.330), (pi / 2, 0, 0), 0.064, False)
    for s in (-1, 1):
        window((s * 0.140, -0.045, 0.330), (pi / 2, 0, s * (pi / 2 - 0.30)), 0.055, True)
        ring(0.018, 0.005, (s * 0.075, -0.145, 0.410), BRASS, (0.3, pi / 2, 0), 12, 5)
    window((0, -0.105, 0.448), (pi / 2 - 0.95, 0, 0), 0.040, True)
    # Colze de l'aire darrere, vàlvula al costat.
    pipe([(0.05, 0.13, 0.34), (0.05, 0.185, 0.34), (0.05, 0.20, 0.27)], 0.020, BRASS, 0.03, 12)
    cyl(0.027, 0.022, (0.05, 0.202, 0.262), BRASS, segs=6)
    turn([(0, 0), (0.022, 0), (0.022, 0.022), (0.030, 0.026), (0.030, 0.040), (0.012, 0.046), (0, 0.046)], BRASS, (0.115, -0.10, 0.262), (pi / 2, 0, 0.9), 14)


def diving_helmet():
    """Casc sol, amb un tros de mànega tallada."""
    helmet()
    limb([(0.05, 0.203, 0.26), (0.055, 0.215, 0.12), (0.10, 0.25, 0.026), (0.22, 0.22, 0.017), (0.33, 0.10, 0.017), (0.36, -0.04, 0.017)], [0.017] * 6, RUBBER, 10, steps=5)


def diving_suit():
    """Vestit de bus clàssic en un maniquí de fusta: lona, pitral, ploms i sabates."""
    C = "MAT_RvCanvasSand"
    box((0.86, 0.66, 0.05), (0, 0.02, 0.025), "MAT_DriftWoodDark", 0.008)
    box((0.80, 0.60, 0.035), (0, 0.02, 0.066), GREY, 0.008)
    z0 = 0.083
    cyl(0.028, 1.30, (0, 0.10, z0 + 0.64), IRON, segs=12)
    bar((0, 0.30, z0 + 0.02), (0, 0.11, z0 + 0.42), 0.04, 0.04, GREY, 0.006)
    # Tors, cames i braços de lona gruixuda, tot una mica caigut.
    torso = []
    for i, (z, w, d, y) in enumerate(((0.80, 0.17, 0.135, 0.02), (0.86, 0.215, 0.165, 0.015), (0.95, 0.225, 0.175, 0.0), (1.05, 0.215, 0.165, -0.005), (1.16, 0.225, 0.165, 0.0), (1.28, 0.24, 0.165, 0.0), (1.38, 0.235, 0.150, 0.01), (1.45, 0.17, 0.12, 0.01), (1.48, 0.13, 0.10, 0.01))):
        row = []
        for j in range(26):
            a = tau * j / 26
            q = Vector((w * cos(a), y + d * sin(a), z0 + z))
            row.append(q + noise.noise_vector(Vector((q.x * 5, q.y * 5, q.z * 16))) * 0.016)
        torso.append(row)
    solid(torso, C, 80.0)
    for s in (-1, 1):
        limb([(s * 0.10, 0.02, z0 + 0.92), (s * 0.125, 0.01, z0 + 0.74), (s * 0.14, -0.015, z0 + 0.50), (s * 0.145, 0.0, z0 + 0.30), (s * 0.15, 0.0, z0 + 0.16)], [0.125, 0.128, 0.105, 0.108, 0.085], C, 16, 0.020, 13, seed=2 + s)
        limb([(s * 0.19, 0.01, z0 + 1.36), (s * 0.285, 0.01, z0 + 1.27), (s * 0.335, -0.01, z0 + 1.06), (s * 0.34, -0.07, z0 + 0.86), (s * 0.325, -0.12, z0 + 0.74)], [0.085, 0.092, 0.074, 0.068, 0.050], C, 14, 0.016, 15, seed=6 + s)
        turn([(0.044, 0), (0.056, 0.003), (0.057, 0.045), (0.046, 0.05)], RUBBER, (s * 0.324, -0.125, z0 + 0.72), (0.4, 0, 0), 16)
        # Guants de tres dits.
        limb([(s * 0.323, -0.125, z0 + 0.74), (s * 0.318, -0.145, z0 + 0.67), (s * 0.310, -0.160, z0 + 0.60)], [0.036, 0.047, 0.030], RUBBER, 12, flat=0.6)
        for k in (-1, 0, 1):
            limb([(s * 0.310 + 0.0, -0.158 + 0.026 * k, z0 + 0.62), (s * 0.300, -0.166 + 0.030 * k, z0 + 0.56), (s * 0.285, -0.168 + 0.028 * k, z0 + 0.515)], [0.017, 0.016, 0.010], RUBBER, 9)
        # Sabates de plom amb corretges.
        rows = []
        for z, k in ((0.0, 1.0), (0.030, 1.0), (0.032, 0.94), (0.075, 0.92), (0.11, 0.76), (0.14, 0.52)):
            rows.append([(s * 0.155 + 0.068 * k * cos(a), -0.050 + (0.165 * k + (0.02 if sin(a) < 0 else 0)) * sin(a) + 0.045 * (1 - k), z0 + z) for a in (tau * j / 20 for j in range(20))])
        solid(rows, "MAT_FnLeather", 35.0)
        turn([(0.066, 0), (0.072, 0.0), (0.072, 0.028), (0.066, 0.028)], "MAT_RvLead", (s * 0.155, -0.05, z0 + 0.001), segs=8)
        cushion((0.115, 0.13, 0.05), (s * 0.155, -0.148, z0 + 0.075), BRASS, 0.3, (0.25, 0, 0), 0.02, 0.0, 6)
        for z, r in ((0.17, 0.095), (0.115, 0.098)):
            ring(r, 0.008, (s * 0.150, -0.004 - (0.03 if z < 0.15 else 0), z0 + z), "MAT_FnLeather", (0.12, 0, 0), 20, 5)
    ring(0.226, 0.014, (0, 0.0, z0 + 0.98), "MAT_FnLeather", a=28, b=6)
    for o in P[-1:]:
        o.scale = (1.0, 0.78, 1.6)
    # Ploms de pit i esquena amb cordes, ganivet al cinturó.
    for sy in (-1, 1):
        y = sy * 0.200 + 0.002
        rows = []
        for k, dy in ((0.94, 0.0), (1.0, 0.008), (1.0, 0.030), (0.92, 0.038)):
            rows.append([(k * a, y + sy * dy, z0 + 1.15 + k * b) for a, b in ((-0.10, 0.09), (0.0, 0.10), (0.10, 0.09), (0.105, 0.0), (0.06, -0.10), (0.0, -0.125), (-0.06, -0.10), (-0.105, 0.0))])
        solid(rows, "MAT_RvLead", 30.0)
        for s in (-1, 1):
            rope([(s * 0.075, y + sy * 0.018, z0 + 1.235), (s * 0.10, y * 0.96, z0 + 1.36), (s * 0.12, y * 0.55, z0 + 1.475)], 0.008)
    limb([(-0.215, -0.09, z0 + 1.02), (-0.225, -0.10, z0 + 0.92), (-0.225, -0.10, z0 + 0.80)], [0.022, 0.024, 0.016], BRASS, 10)
    limb([(-0.214, -0.088, z0 + 1.02), (-0.210, -0.086, z0 + 1.11)], [0.016, 0.018], "MAT_FnWalnut", 10, steps=3)
    with group((0, 0.012, z0 + 1.375)):
        helmet()
    limb([(0.05, 0.215, z0 + 1.635), (0.05, 0.235, z0 + 1.45), (0.12, 0.25, z0 + 1.15), (0.27, 0.16, z0 + 1.00), (0.33, 0.20, z0 + 0.6), (0.33, 0.22, z0 + 0.15), (0.24, 0.24, z0 + 0.02)], [0.016] * 7, RUBBER, 9, steps=5)


# --- Rems, forabord, armilles --------------------------------------------------------------

def single_oar():
    with group((0, -1.25, 0.034), (0, 0, 0)):
        oar(2.5)


def oars_rack():
    """Dos rems i una pala drets en un suport de paret; z = 0 és el terra."""
    for z in (0.42, 1.62):
        box((0.78, 0.032, 0.11), (0, -0.016, z), GREY, 0.006)
        for x in (-0.36, -0.14, 0.06, 0.27, 0.36):
            limb([(x, -0.03, z), (x, -0.09, z + 0.004), (x, -0.135, z + 0.03)], [0.014, 0.013, 0.012], PINE, 8, steps=3)
        for x in (-0.31, 0.31):
            cyl(0.009, 0.006, (x, -0.034, z + 0.025), IRON, (pi / 2, 0, 0), 8)
    for x, l, tip, lean in ((-0.25, 2.40, "MAT_RvWoodRed", 0.010), (-0.04, 2.30, "MAT_RvWoodBlue", -0.012), (0.165, 1.75, "MAT_RvWoodWhite", 0.02)):
        with group((x, -0.080, 0.004), (pi / 2, lean, 0)):
            oar(l, tip=tip)


def outboard_stand():
    """Motor forabord penjat d'un cavallet, amb el dipòsit a sota."""
    for s in (-1, 1):
        bar((s * 0.24, -0.34, 0.01), (s * 0.20, -0.02, 0.92), 0.07, 0.04, PINE, 0.006)
        bar((s * 0.24, 0.36, 0.01), (s * 0.20, 0.055, 0.86), 0.07, 0.04, PINE, 0.006)
        bar((s * 0.245, -0.25, 0.24), (s * 0.245, 0.28, 0.24), 0.06, 0.026, PINE, 0.004)
    box((0.56, 0.044, 0.20), (0, 0.0, 0.88), "MAT_RvPlywood", 0.008)
    box((0.50, 0.46, 0.022), (0, 0.01, 0.278), GREY, 0.004)
    with group((0, 0.012, 0.925)):
        outboard(1.0, "MAT_RvPaintNavy")
    with group((0.0, -0.10, 0.290), (0, 0, 0.12)):
        cushion((0.38, 0.22, 0.17), (0, 0, 0.087), "MAT_FnPaintRed", 0.12, r=0.035, wrinkle=0.0, n=8)
        cyl(0.030, 0.026, (0.10, 0, 0.185), BRASS, segs=14, bevel=0.004)
        pipe([(-0.09, 0, 0.17), (-0.09, 0, 0.215), (0.02, 0, 0.215), (0.02, 0, 0.17)], 0.008, "MAT_FnPaintRed", 0.03, 8)
    rope([(-0.13, -0.10, 0.44), (-0.17, -0.17, 0.52), (-0.13, -0.04, 0.80), (-0.05, 0.10, 1.05)], 0.007, RUBBER, 0.08)


def _jacket(seed=0):
    """Armilla de suro folrada de lona, penjada; origen al coll."""
    O = "MAT_RvCanvasOrange"
    for s in (-1, 1):
        for i, z in enumerate((-0.18, -0.315, -0.45)):
            cushion((0.170 - 0.004 * i, 0.128, 0.060), (s * 0.095, -0.075 - 0.01 * i, z), O, 0.35, (pi / 2 + 0.05, 0, s * 0.10), 0.026, 0.005, 7, seed=seed + i)
        limb([(s * 0.095, -0.06, -0.12), (s * 0.085, -0.035, -0.02), (s * 0.075, 0.0, 0.015), (s * 0.085, 0.030, -0.03), (s * 0.095, 0.035, -0.12)], [0.040, 0.044, 0.044, 0.044, 0.04], O, 12, 0.006, flat=0.45, ref=(0, 1, 0), seed=seed)
    cushion((0.37, 0.42, 0.045), (0, 0.030, -0.30), O, 0.25, (pi / 2, 0, 0), 0.022, 0.006, 8, seed=seed + 5)
    for z in (-0.25, -0.385):
        pipe([(-0.200, 0.02, z), (-0.205, -0.07, z), (-0.09, -0.122, z - 0.004), (0.09, -0.122, z - 0.004), (0.205, -0.07, z), (0.200, 0.02, z)], 0.007, "MAT_FnLinen", 0.05, 6, 3)
        rope([(0.0, -0.122, z - 0.004), (0.03, -0.128, z - 0.06), (0.02, -0.125, z - 0.13)], 0.005, "MAT_FnLinen", 0.03, 5, 2)
        ball(0.012, (0, -0.124, z - 0.004), "MAT_FnLinen", segs=8)


def life_jackets():
    """Tres armilles en un penjador de paret; z = 0 a la barra."""
    box((1.42, 0.030, 0.13), (0, -0.015, 0.04), GREY, 0.006)
    for x in (-0.62, 0.62):
        cyl(0.010, 0.008, (x, -0.032, 0.07), IRON, (pi / 2, 0, 0), 8)
    for i, x in enumerate((-0.47, 0.0, 0.47)):
        pipe([(x, -0.02, 0.045), (x, -0.135, 0.030), (x, -0.155, 0.075)], 0.011, IRON, 0.03, 8, 3)
        rope([(x - 0.06, -0.10, -0.045), (x, -0.125, 0.045), (x + 0.06, -0.10, -0.045)], 0.006, "MAT_FnLinen", 0.02)
        with group((x, -0.10, -0.055), ((0, 0.05 * (i - 1), 0.10 * (1 - i)))):
            _jacket(i * 7)


def life_ring(x=0, y=0, z=0):
    """Salvavides de suro amb quatre bandes i corda."""
    R = 0.29
    turn([(R + 0.075 * cos(a), 0.055 * sin(a)) for a in (tau * j / 12 for j in range(13))], "MAT_RvCanvasOrange", (x, y, z), (pi / 2, 0, 0), 36, 80)
    for i in range(4):
        a0 = tau * i / 4 + pi / 4
        rows = []
        for k in range(5):
            a = a0 + (k / 4 - 0.5) * 0.42
            rows.append([(x + (R + 0.079 * cos(q)) * cos(a), y + 0.059 * sin(q), z + (R + 0.079 * cos(q)) * sin(a)) for q in (tau * j / 12 for j in range(12))])
        solid(rows, "MAT_FnLinen", 60.0)
        pts = []
        for k in range(7):
            a = a0 + tau / 4 * k / 6
            r = R + 0.088 - 0.028 * sin(pi * k / 6) ** 0.5 * (-1 if i != 2 else -2.2)
            pts.append((x + r * cos(a), y - 0.01, z + r * sin(a)))
        rope(pts, 0.007, bend=0.03, segs=6, steps=2)


def life_ring_post():
    """Salvavides al seu pal de fusta amb teuladet i corda adujada."""
    limb([(0, 0, 0), (0, 0, 1.0), (0, 0, 2.06)], [0.058, 0.054, 0.050], GREY, 12)
    box((0.74, 0.034, 0.84), (0, -0.066, 1.42), "MAT_RvWoodWhite", 0.008)
    for x in (-0.30, 0.30):
        box((0.07, 0.030, 0.90), (x, -0.036, 1.42), GREY, 0.005)
    for s in (-1, 1):
        with group((s * 0.215, -0.12, 1.955), (0, s * 0.42, 0)):
            box((0.50, 0.36, 0.024), (0, 0, 0), "MAT_RvWoodRed", 0.005)
    pipe([(0, -0.08, 1.70), (0, -0.20, 1.69), (0, -0.215, 1.735)], 0.012, IRON, 0.03, 8, 3)
    life_ring(0, -0.150, 1.415)
    pipe([(0.0, -0.08, 0.93), (0.0, -0.19, 0.92), (0.0, -0.20, 0.96)], 0.011, IRON, 0.03, 8, 3)
    with group((0, -0.135, 0.79), (pi / 2 + 0.06, 0, 0)):
        coil(0, 0, -0.035, 0.135, 4, 0.010)
    rope([(0.13, -0.13, 0.82), (0.24, -0.12, 0.92), (0.30, -0.13, 1.12)], 0.010)
    turn([(0.06, 0.0), (0.16, 0.0), (0.13, 0.05), (0.06, 0.08)], "MAT_RvConcrete", (0, 0, 0.003), segs=14)


ASSETS = {
    "RV_MiniSubmarine": (minisub, "Minisubmarí groc reblat, amb torreta, braç i focus", "terra", ["port", "platja", "laboratori", "embarcacions"]),
    "RV_DivingSuit": (diving_suit, "Escafandre clàssic complet en un suport", "terra", ["port", "museu", "mansió", "bus"]),
    "RV_DivingHelmet": (diving_helmet, "Casc de bus de coure amb mànega", "sobretaula", ["port", "museu", "mansió", "bus"]),
    "RV_Oar": (single_oar, "Rem solt a terra", "terra", ["platja", "port", "embarcacions"]),
    "RV_OarRack": (oars_rack, "Suport de paret amb dos rems i una pala (z = 0 al terra)", "paret", ["port", "caseta", "embarcacions"]),
    "RV_OutboardStand": (outboard_stand, "Motor forabord en un cavallet amb dipòsit", "terra", ["port", "taller", "embarcacions"]),
    "RV_LifeJackets": (life_jackets, "Penjador amb tres armilles de suro (z = 0 a la barra)", "paret", ["port", "vaixell", "caseta"]),
    "RV_LifeRingPost": (life_ring_post, "Pal amb salvavides, teuladet i corda", "terra", ["port", "platja", "piscina"]),
}
