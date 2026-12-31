"""L'Inhibidor i les portes de seguretat del búnker (`bunker_brutalist/BK_*`).

`MAT_InhibitorBand`, `MAT_InhibitorPanel` i `MAT_InhibitorCore` canvien de color
en joc (`bunker_world.gd`): només els poden portar les parts que fan llum.
"""
from math import cos, pi, sin, tau

from furn_bunker import AMBER, GREENP, GUN, lamp, louvres, meter, rotary
from furn_lib import bar, box, cyl, group, label, pipe, ring, turn
from furn_plant import BLK, BRS, GRN, GRY, IRON, RED, RST, STL, X90, Y90, YEL, bolts
from furn_sewer import flange, solid

BAND, PANEL, CORE = "MAT_InhibitorBand", "MAT_InhibitorPanel", "MAT_InhibitorCore"
COPPER, CERAMIC = "MAT_FnCopper", "MAT_FnEnamel"


def insulator(loc, h, r=0.055, n=4, rot=(0, 0, 0)):
    """Aïllador de porcellana amb faldons."""
    prof = [(0, 0), (r * 0.62, 0)]
    for i in range(n):
        z = h * (i + 0.15) / n
        d = h / n
        prof += [(r * 0.55, z), (r, z + d * 0.18), (r * 0.96, z + d * 0.34), (r * 0.55, z + d * 0.62)]
    prof += [(r * 0.5, h), (0, h)]
    turn(prof, CERAMIC, loc, rot, 16, 45.0)


def cabinet(s):
    """Armari rectificador: tres finestres, instruments i barres a dalt."""
    x, w, d, h = s * 2.02, 0.98, 1.10, 2.34
    y0, f = 0.30, 0.30 - 1.10 / 2
    base = 0.17
    box((w - 0.06, d - 0.06, 0.08), (x, y0, base + 0.04), BLK, 0.004)
    box((w, d, h - 0.20), (x, y0, base + 0.08 + (h - 0.20) / 2), GRN, 0.016, segs=3)
    top = base + 0.08 + h - 0.20
    box((w + 0.05, d + 0.05, 0.045), (x, y0, top + 0.012), GUN, 0.008)
    box((w - 0.13, 0.020, 1.52), (x, f - 0.008, 1.49), GUN, 0.008)
    for k in range(3):  # finestres amb el resplendor dels tubs
        z = 2.06 - 0.50 * k
        for q in (-1, 1):
            box((0.68, 0.045, 0.030), (x, f - 0.036, z + q * 0.115), GUN, 0.006)
            box((0.030, 0.044, 0.20), (x + q * 0.325, f - 0.036, z), GUN, 0.006)
        box((0.625, 0.012, 0.205), (x, f - 0.022, z), PANEL, 0.0)
        for i in range(9):  # làmines de protecció
            box((0.007, 0.018, 0.205), (x - 0.27 + 0.0675 * i, f - 0.038, z), GUN, 0.0)
        for i in range(3):
            label(x - 0.22 + 0.22 * i, f - 0.0195, z - 0.185, 0.11, 0.022)
        bolts([(x + q * 0.385, f - 0.019, z + v * 0.12) for q in (-1, 1) for v in (-1, 1)], 0.010)
    louvres(x, f - 0.004, 0.33, 0.62, 9, GRN, 0.034)
    for z in (0.66, 1.45, 2.24):  # frontisses
        cyl(0.014, 0.10, (x + s * (w / 2 + 0.004), f + 0.03, z), STL, segs=10)
    box((0.03, 0.05, 0.22), (x - s * (w / 2 - 0.055), f - 0.040, 0.82), STL, 0.006)
    for i in range(3):
        insulator((x - 0.28 + 0.28 * i, y0 - 0.12, top + 0.03), 0.30, 0.066)
    # Lateral: aletes de refrigeració
    for i in range(12):
        box((0.040, d - 0.24, 0.012), (x + s * (w / 2 + 0.018), y0, 0.60 + 0.115 * i), GRN, 0.0)


def inhibitor():
    """Màquina de l'Inhibidor: columna de bobines entre dos rectificadors."""
    # Bancada de formigó amb el cantell ratllat
    box((5.20, 1.94, 0.16), (0, 0.02, 0.08), "MAT_ConcreteRaw", 0.022, segs=2)
    for s in (-1, 1):
        box((5.10, 0.05, 0.03), (0, 0.02 + s * 0.93, 0.160), IRON, 0.003)
    box((5.06, 0.004, 0.105), (0, -0.9515, 0.083), YEL, 0.0)
    for i in range(24):
        x = -2.50 + 0.208 * i
        solid([[(x + a, y, 0.083 + b) for a, b in ((0, -0.0525), (0.10, -0.0525), (0.19, 0.0525), (0.09, 0.0525))] for y in (-0.9530, -0.9555)], BLK, 10.0)
    for s in (-1, 1):
        cabinet(s)
    # Basament de la columna
    yc = 0.18
    turn([(0, 0.15), (1.02, 0.15), (1.02, 0.21), (0.96, 0.24), (0.90, 0.30), (0.86, 0.56), (0.92, 0.62), (0.96, 0.62), (0.96, 0.70), (0.60, 0.72), (0, 0.72)], GRN, (0, yc, 0), segs=56, angle=30.0)
    bolts([(0.985 * cos(tau * i / 24), yc + 0.985 * sin(tau * i / 24), 0.214) for i in range(24)], 0.017, "z")
    bolts([(0.90 * cos(tau * (i + 0.5) / 20), yc + 0.90 * sin(tau * (i + 0.5) / 20), 0.704) for i in range(20)], 0.015, "z")
    for i in range(12):
        a = tau * i / 12
        with group((0, yc, 0), (0, 0, a)):
            solid([[(0.86, y, 0.26), (0.99, y, 0.24), (0.90, y, 0.60), (0.86, y, 0.60)] for y in (-0.014, 0.014)], GRN, 20.0)
    # Columna: nucli, varetes i bobines
    turn([(0, 0.72), (0.120, 0.72), (0.135, 0.78), (0.150, 1.20), (0.135, 1.62), (0.150, 2.05), (0.135, 2.46), (0.120, 2.52), (0, 2.52)], CORE, (0, yc, 0), segs=28, angle=60.0)
    for i in range(8):
        a = tau * i / 8 + pi / 8
        cx, cy = 0.50 * cos(a), yc + 0.50 * sin(a)
        cyl(0.022, 1.86, (cx, cy, 1.62), STL, segs=12)
        for z in (0.735, 2.46):
            cyl(0.045, 0.05, (cx, cy, z), STL, segs=6)
        for k in range(5):  # separadors de porcellana
            z = 0.955 + 0.335 * k
            cyl(0.046, 0.115, (cx, cy, z), CERAMIC, segs=10, bevel=0.0)
            bar((cx, cy, z), (0.60 * cos(a), yc + 0.60 * sin(a), z), 0.034, 0.030, BRS, 0.003)
    for k in range(5):
        z = 0.955 + 0.335 * k
        ring(0.655, 0.034, (0, yc, z), BAND, a=56, b=9)
        for q in (-1, 1):  # espires de coure a banda i banda del tub encès
            for j in range(2):
                ring(0.640 + 0.012 * j, 0.0165, (0, yc, z + q * (0.055 + 0.032 * j)), COPPER, a=44, b=6)
        for i in range(8):  # abraçadores
            a = tau * i / 8 + pi / 8
            with group((0.655 * cos(a), yc + 0.655 * sin(a), z), (0, 0, a)):
                box((0.095, 0.042, 0.235), (0.002, 0, 0), GUN, 0.008, segs=1)
    # Capçal
    turn([(0, 2.50), (0.60, 2.50), (0.78, 2.53), (0.80, 2.56), (0.80, 2.64), (0.76, 2.68), (0.62, 2.76), (0.40, 2.82), (0.30, 2.84), (0.30, 2.90), (0.16, 2.92), (0, 2.92)], GRN, (0, yc, 0), segs=56, angle=30.0)
    bolts([(0.74 * cos(tau * i / 20), yc + 0.74 * sin(tau * i / 20), 2.695) for i in range(20)], 0.014, "z")
    ring(0.805, 0.012, (0, yc, 2.60), STL, a=56, b=8)
    turn([(0, 2.90), (0.10, 2.90), (0.10, 2.94), (0.055, 2.96), (0.055, 3.06), (0, 3.07)], BRS, (0, yc, 0), segs=20)
    # Barres de coure dels rectificadors al capçal
    for s in (-1, 1):
        for i, (y, z) in enumerate(((yc - 0.16, 2.745), (yc, 2.765), (yc + 0.16, 2.745))):
            x0, x1 = s * (1.74 + 0.28 * i), s * 0.46
            box((abs(x0 - x1), 0.052, 0.013), ((x0 + x1) / 2, y, z), COPPER, 0.002)
            cyl(0.016, 0.10, (x0, yc, 2.745), BRS, segs=12)
            if y != yc:
                box((0.052, 0.18, 0.013), (x0, (y + yc) / 2, z), COPPER, 0.002)
        # Circuit d'aigua, amb brides i manòmetre
        for y, z in ((yc - 0.34, 0.40), (yc + 0.34, 0.40)):
            pipe([(s * 1.56, y, 0.92 if y > yc else 0.52), (s * 1.30, y, 0.92 if y > yc else 0.52), (s * 1.18, y, z), (s * 0.80, y, z)], 0.052, RST if y > yc else STL, 0.09, 14)
            flange((s * 1.44, y, 0.92 if y > yc else 0.52), 0.052, IRON, Y90, 0.014, 6)
    # Pupitre local davant la columna
    y1 = -0.86
    solid([[(x, y, z) for y, z in ((y1, 0.16), (y1 + 0.26, 0.16), (y1 + 0.26, 0.98), (y1 + 0.18, 1.00), (y1, 0.80))] for x in (-0.86, 0.86)], GRY, 20.0)
    for s in (-1, 1):
        solid([[(s * 0.875 + e, y, z) for y, z in ((y1 - 0.012, 0.16), (y1 + 0.275, 0.16), (y1 + 0.275, 1.00), (y1 + 0.18, 1.02), (y1 - 0.012, 0.81))] for e in (-0.014, 0.014)], GRN, 20.0)
    for i in range(3):
        box((0.52, 0.012, 0.48), (-0.56 + 0.56 * i, y1 - 0.004, 0.45), GRY, 0.006)
        louvres(-0.56 + 0.56 * i, y1 - 0.012, 0.30, 0.30, 5, GRY)
    with group((0, y1 + 0.088, 0.902), (-(pi / 2 - 0.8380), 0, 0)):  # cara inclinada: davant cap a -Y
        for i in range(5):
            meter(-0.62 + 0.31 * i, -0.004, 0.028, 0.115, -0.5 + 0.25 * i)
        for i in range(12):
            if i % 3 == 0:
                rotary(-0.66 + 0.12 * i, -0.003, -0.075, 0.3 * i, 0.016)
            else:
                lamp(-0.66 + 0.12 * i, -0.003, -0.075, (AMBER, GREENP)[i % 2], 0.010)
    for x, a in ((-0.35, 0.4), (0.35, -0.6)):
        pipe([(x, yc - 0.86, 0.45), (x, yc - 0.96, 0.45), (x, yc - 0.98, 0.52)], 0.012, BRS, 0.03, 8)
    # Cables gruixuts que surten de la bancada cap a la rasa
    for x, k in ((-0.24, 0), (-0.08, 1), (0.08, 0), (0.24, 1)):
        pipe([(x, y1 + 0.05, 0.24), (x, y1 - 0.10, 0.22), (x * 0.9, y1 - 0.24, 0.10), (x * 0.8, y1 - 0.36, 0.030)], 0.026, (BLK, RED)[k], 0.08, 10)


# --- Portes de seguretat --------------------------------------------------------

LEAF_T, POST, HEAD, DEPTH = 0.12, 0.24, 0.16, 0.36
WIN0, WIN1, STILE = 1.04, 1.96, 0.18


def door_leaf(w, h, panes):
    """Fulla blindada amb l'eix de la frontissa a x = 0; simètrica en Y perquè la
    mateixa peça, girada, faci de fulla dreta."""
    def build():
        g = 0.006
        pane = (w - 2 * STILE - (panes - 1) * 0.065) / panes
        for x in (STILE / 2 + g / 2, w - STILE / 2 - g / 2):  # muntants
            box((STILE - g, LEAF_T - 0.012, h - 0.03), (x, 0, 0.02 + (h - 0.03) / 2), GUN, 0.006)
        for z0, z1 in ((0.02, 0.20), (WIN0 - 0.12, WIN0), (WIN1, WIN1 + 0.12), (h - 0.14, h - 0.012)):  # travessers
            box((w - 2 * STILE + 0.004, LEAF_T - 0.016, z1 - z0), (w / 2, 0, (z0 + z1) / 2), GUN, 0.004)
        for z0, z1 in ((0.198, WIN0 - 0.118), (WIN1 + 0.118, h - 0.138)):  # plafons de planxa
            box((w - 2 * STILE + 0.01, LEAF_T - 0.056, z1 - z0), (w / 2, 0, (z0 + z1) / 2), GRN, 0.0)
        n = max(2, round((w - 2 * STILE) / 0.45))
        for q in (-1, 1):
            y = q * (LEAF_T / 2 - 0.022)
            for i in range(1, n):  # nervis soldats
                x = STILE + (w - 2 * STILE) * i / n
                box((0.034, 0.020, WIN0 - 0.33), (x, y, 0.198 + (WIN0 - 0.316) / 2), GRN, 0.003)
            m = int((w - 2 * STILE - 0.12) / 0.20)
            pad = (w - 2 * STILE - m * 0.20 + 0.02) / 2
            # Banda ratllada al travesser de sota la finestra
            yy = q * (LEAF_T / 2 - 0.008)
            for i in range(m):
                x = STILE + pad + 0.20 * i
                solid([[(x + a, yy + q * e, WIN0 - 0.06 + b) for a, b in ((0, -0.042), (0.09, -0.042), (0.155, 0.042), (0.065, 0.042))] for e in (-0.004, 0.0028)], YEL, 10.0)
            rivets = [(x, q * (LEAF_T / 2 - 0.006), z) for x in (0.05, w - 0.05) for z in [0.16 + (h - 0.34) * k / 7 for k in range(8)]]
            for x, y0, z in rivets:
                turn([(0, 0), (0.013, 0), (0.010, 0.006), (0, 0.008)], STL, (x, y0, z), (X90 if q < 0 else (-pi / 2, 0, 0)), 10)
            # Tirador
            pipe([(w - 0.09, q * 0.05, 1.18), (w - 0.09, q * 0.105, 1.21), (w - 0.09, q * 0.105, 1.52), (w - 0.09, q * 0.05, 1.55)], 0.013, STL, 0.03, 10)
        # Tapajunt de la trobada entre fulles: cada una en porta un, en cares oposades
        box((0.070, 0.0115, h - 0.05), (w + 0.004, LEAF_T / 2 - 0.0002, 0.02 + (h - 0.05) / 2), GUN, 0.003)
        for i in range(panes):
            c = STILE + pane / 2 + i * (pane + 0.065)
            for q in (-1, 1):  # galze del vidre
                for z in (WIN0 + 0.012, WIN1 - 0.012):
                    box((pane, 0.018, 0.026), (c, q * 0.028, z), BLK, 0.003)
                for s in (-1, 1):
                    box((0.026, 0.018, WIN1 - WIN0 - 0.05), (c + s * (pane / 2 - 0.013), q * 0.028, (WIN0 + WIN1) / 2), BLK, 0.003)
            if i:
                box((0.070, LEAF_T - 0.016, WIN1 - WIN0 + 0.004), (c - pane / 2 - 0.0325, 0, (WIN0 + WIN1) / 2), GUN, 0.004)
        for z in (0.34, h / 2, h - 0.34):  # frontisses
            cyl(0.024, 0.20, (0.004, 0, z), STL, segs=16)
    return build


def door_frame(w, h):
    """Bastiment d'acer: brancals en caixa, llinda i topall."""
    def build():
        x = w / 2 + 0.01 + POST / 2
        for s in (-1, 1):
            box((POST, DEPTH, h + HEAD), (s * x, 0, (h + HEAD) / 2), GUN, 0.008)
            for q in (-1, 1):
                box((POST - 0.09, 0.010, h - 0.30), (s * x, q * (DEPTH / 2 + 0.001), h / 2 + 0.02), GRN, 0.006)
                for k in range(8):
                    for t in (-1, 1):
                        turn([(0, 0), (0.012, 0), (0.009, 0.006), (0, 0.008)], STL, (s * x + t * (POST / 2 - 0.022), q * DEPTH / 2, 0.14 + (h - 0.16) * k / 7), (X90 if q < 0 else (-pi / 2, 0, 0)), 10)
            box((0.012, 0.05, h - 0.02), (s * (w / 2 + 0.006), 0.115, h / 2), BLK, 0.0)
        box((w + 0.028, DEPTH, HEAD), (0, 0, h + HEAD / 2), GUN, 0.008)
        n = round(w / 0.42)
        for q in (-1, 1):
            for k in range(n):
                turn([(0, 0), (0.012, 0), (0.009, 0.006), (0, 0.008)], STL, (-w / 2 + w * (k + 0.5) / n, q * DEPTH / 2, h + HEAD * 0.74), (X90 if q < 0 else (-pi / 2, 0, 0)), 10)
    return build


def door_button():
    """Polsador de porta: caixa de fosa, cèrcol i bolet il·luminat."""
    box((0.18, 0.050, 0.30), (0, -0.025, 0), GUN, 0.012, segs=3)
    box((0.145, 0.010, 0.235), (0, -0.052, 0), GRY, 0.006)
    for sx in (-1, 1):
        for sz in (-1, 1):
            cyl(0.008, 0.008, (sx * 0.055, -0.058, sz * 0.100), STL, X90, 6)
    turn([(0, 0), (0.052, 0), (0.052, 0.012), (0.044, 0.018), (0, 0.018)], STL, (0, -0.056, 0.022), X90, 28)
    turn([(0, 0), (0.036, 0), (0.038, 0.016), (0.030, 0.026), (0, 0.029)], "MAT_TerminalLamp", (0, -0.070, 0.022), X90, 24)
    label(0, -0.0565, -0.075, 0.09, 0.024)
    cyl(0.013, 0.10, (0, -0.022, 0.195), "MAT_FnZinc", segs=12)


ASSETS = {
    "BK_InhibitorMachine": inhibitor, "BK_DoorButton": door_button,
    "BK_DoorFrameSmall": door_frame(3.46, 2.66), "BK_DoorLeafSmall": door_leaf(1.725, 2.66, 1),
    "BK_DoorFrameLarge": door_frame(7.44, 2.71), "BK_DoorLeafLarge": door_leaf(3.715, 2.71, 3),
}
