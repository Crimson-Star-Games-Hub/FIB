"""Portes gastades dels exteriors d'El Raso.

Origen al centre de la fulla (com els models `HE_Door*`): amplada en X, gruix en
Y i alçada en Z. Les dues cares porten el mateix detall perquè `Door` les pot
ensenyar per qualsevol costat. A les de doble fulla cap peça no creua x = 0:
`door_double_leaves.gd` les parteix per aquí.

`MAT_DoorPaint` és la fusta pintada (`Door.panel_material` la canvia).
"""
from math import pi, radians
from random import Random

from mansion_builder_lib import box, cylinder, torus
from pilot_facade import building, finish
from pilot_props import tube

PAINT, OLD, IRON, RUST = "MAT_DoorPaint", "MAT_ShutterWood", "MAT_Iron", "MAT_Rust"
GLASS, DARK, BRASS = "MAT_GlassWindow", "MAT_Charcoal", "MAT_ChurchBronze"


def _box(p, x, y, z, w, d, h, mat, bevel=0.008, tilt=0.0):
    p.append(box((w, d, h), (x, y, z), (0, tilt, 0), mat, bevel, 1))


def _studs(p, x, z, side, y, mat=IRON, r=0.016):
    p.append(cylinder(r, 0.022, (x, side * y, z), (pi / 2, 0, 0), mat, 7))


def _raised(p, x, z, w, h, y=0.018):
    """Quarteró: motllura enfonsada i plafó en relleu, a les dues cares."""
    _box(p, x, 0, z, w, 0.03, h, PAINT, 0.0)
    for s in (-1, 1):
        _box(p, x, s * y, z, w - 0.10, 0.030, h - 0.10, PAINT, 0.012)


def _pull(p, x, z, side, length=0.42, y=0.045, mat=IRON):
    p.append(tube([(x, side * y, z - length / 2), (x, side * (y + 0.055), z - length / 2 + 0.05),
                   (x, side * (y + 0.055), z + length / 2 - 0.05), (x, side * y, z + length / 2)], 0.011, mat, 3, 7))
    for s in (-1, 1):
        _box(p, x, side * (y - 0.006), z + s * length / 2, 0.05, 0.014, 0.08, mat, 0.004)


def panelled():
    """Porta de casa amb quarterons, mirilla de reixa i pedaços."""
    p, w, h = building(), 1.50, 2.40
    for x in (-w / 2 + 0.075, w / 2 - 0.075):
        _box(p, x, 0, 0, 0.15, 0.075, h, PAINT, 0.01)
    _box(p, 0, 0, 0, 0.13, 0.07, h - 0.02, PAINT, 0.01)
    rows = [(-1.2, 0.24), (-0.36, 0.14), (0.40, 0.14), (1.09, 0.22)]
    for z, t in rows:
        _box(p, 0, 0, z + (t / 2 if z == -1.2 else 0), w - 0.02, 0.066, t, PAINT, 0.01)
    for s in (-1, 1):
        x = s * 0.332
        _raised(p, x, -0.695, 0.535, 0.53)
        _raised(p, x, 0.02, 0.535, 0.62)
    _raised(p, -0.332, 0.725, 0.535, 0.51)
    # Mirilla amb reixa i vidre brut
    _box(p, 0.332, 0, 0.725, 0.535, 0.012, 0.51, GLASS, 0.0)
    for side in (-1, 1):
        for i in range(5):
            _box(p, 0.332 - 0.18 + i * 0.09, side * 0.026, 0.725, 0.012, 0.012, 0.50, IRON, 0.0)
        _box(p, 0.332, side * 0.028, 0.725, 0.53, 0.010, 0.025, IRON, 0.0)
        # Escopidor podrit, pedaç clavat, ferramenta
        _box(p, 0, side * 0.055, -1.10, w - 0.06, 0.05, 0.10, OLD, 0.012, radians(0.6))
        _box(p, -0.30, side * 0.050, -0.60, 0.74, 0.022, 0.15, OLD, 0.006, radians(-3.0))
        for x in (-0.62, 0.02):
            _studs(p, x, -0.60, side, 0.064, RUST, 0.010)
        _box(p, 0.655, side * 0.043, 0.02, 0.07, 0.012, 0.30, IRON, 0.004)
        p.append(cylinder(0.030, 0.07, (0.655, side * 0.075, 0.07), (pi / 2, 0, 0), BRASS, 14, 0.006))
        p.append(cylinder(0.010, 0.016, (0.655, side * 0.047, -0.05), (pi / 2, 0, 0), DARK, 8))
        p.append(torus(0.055, 0.010, (0, side * 0.058, 0.60), (pi / 2, 0, 0), IRON, 16, 6))
        _box(p, 0, side * 0.044, 0.665, 0.05, 0.03, 0.05, IRON, 0.008)
        _box(p, 0, side * 0.041, 0.10, 0.10, 0.010, 0.04, IRON, 0.0)
        for z in (-0.85, 0.85):
            _box(p, -0.71, side * 0.040, z, 0.07, 0.012, 0.16, RUST, 0.004)
    return finish(p, "RB_DoorPanelled")


def plank():
    """Porta de taulons amb frontisses de forja i forrellat."""
    p, w, h, rng = building(), 1.50, 2.40, Random(5)
    _box(p, 0, 0, 0, w - 0.05, 0.018, h - 0.06, DARK, 0.0)
    n, x = 7, -w / 2
    widths = [rng.uniform(0.8, 1.2) for _ in range(n)]
    total = sum(widths)
    for i, share in enumerate(widths):
        bw = w * share / total
        top = 0.0 if i in (0, n - 1) else rng.uniform(0.0, 0.02)
        low = rng.choice((0.0, 0.0, 0.03, 0.08))
        _box(p, x + bw / 2, rng.uniform(-0.004, 0.004), (low - top) / 2, bw - 0.009, 0.05, h - low - top, PAINT if i != 4 else OLD, 0.007)
        x += bw
    for side in (-1, 1):
        for z, tilt in ((-0.80, 0.0), (0.78, 0.6)):
            _box(p, -0.12, side * 0.036, z, 1.18, 0.012, 0.075, IRON, 0.004, radians(tilt))
            for k in range(6):
                _studs(p, -0.65 + k * 0.21, z, side, 0.046)
            p.append(cylinder(0.024, 0.13, (-0.725, side * 0.044, z), (0, 0, 0), RUST, 10, 0.004))
        _box(p, 0.0, side * 0.039, -0.02, 1.36, 0.028, 0.14, OLD, 0.008, radians(-0.8))
        for k in range(5):
            _studs(p, -0.6 + k * 0.3, -0.02 - 0.004 * k, side, 0.057, RUST, 0.010)
        _box(p, 0.60, side * 0.044, 0.22, 0.20, 0.026, 0.13, RUST, 0.006)
        p.append(cylinder(0.012, 0.30, (0.56, side * 0.066, 0.22), (0, pi / 2, 0), IRON, 8))
        p.append(torus(0.062, 0.011, (0.36, side * 0.052, 0.20), (pi / 2, 0, 0), IRON, 16, 6))
        _box(p, 0.36, side * 0.034, 0.265, 0.045, 0.024, 0.06, IRON, 0.006)
    return finish(p, "RB_DoorPlank")


def tall():
    """Doble fulla d'edifici públic: vidre amb reixa a dalt i sòcol rebentat."""
    p, w, h = building(), 2.40, 2.80
    for s in (-1, 1):
        c, lw = s * w / 4, w / 2 - 0.008
        for x in (c - s * (lw / 2 - 0.065), c + s * (lw / 2 - 0.065)):
            _box(p, x, 0, 0, 0.13, 0.075, h, PAINT, 0.01)
        for z, t in ((-1.28, 0.24), (-0.42, 0.13), (0.00, 0.12), (1.32, 0.16)):
            _box(p, c, 0, z, lw - 0.02, 0.066, t, PAINT, 0.01)
        inner = lw - 0.25
        _raised(p, c, -0.82, inner, 0.68)
        _raised(p, c, -0.21, inner, 0.31)
        _box(p, c, 0, 0.65, inner, 0.012, 1.19, GLASS, 0.0)
        for side in (-1, 1):
            for i in range(6):
                _box(p, c - inner / 2 + inner * (i + 0.5) / 6, side * 0.027, 0.65, 0.013, 0.013, 1.18, IRON, 0.0)
            for z in (0.30, 0.65, 1.00):
                _box(p, c, side * 0.029, z, inner, 0.009, 0.026, IRON, 0.0)
            for z in (0.475, 0.825):
                p.append(torus(0.095, 0.009, (c, side * 0.033, z), (pi / 2, 0, 0), IRON, 16, 5))
            _box(p, c, side * 0.042, -1.27, lw - 0.05, 0.010, 0.22, RUST, 0.003, radians(0.5 * s))
            for i in range(5):
                _studs(p, c - 0.44 + i * 0.22, -1.19, side, 0.048, IRON, 0.009)
            _pull(p, s * 0.10, 0.05, side, 0.52, 0.040, BRASS)
            for z in (-1.0, 0.0, 1.05):
                _box(p, s * (w / 2 - 0.035), side * 0.040, z, 0.06, 0.012, 0.15, RUST, 0.004)
    # Tapajunt a la fulla dreta i un tauler que tapa el vidre trencat.
    _box(p, 0.03, -0.042, 0, 0.055, 0.022, h - 0.02, PAINT, 0.005)
    for side in (-1, 1):
        _box(p, -0.60, side * 0.048, 0.36, 0.98, 0.020, 0.21, OLD, 0.006, radians(4.0))
    return finish(p, "RB_DoorTall")


def church():
    """Portalada de taulons amb claus de forja i anelles."""
    p, w, h, rng = building(), 2.70, 3.30, Random(11)
    for s in (-1, 1):
        lw = w / 2 - 0.006
        _box(p, s * (lw / 2 + 0.006), 0, 0, lw - 0.03, 0.02, h - 0.05, DARK, 0.0)
        for i in range(6):
            bw = lw / 6
            low = rng.choice((0.0, 0.0, 0.02, 0.05))
            _box(p, s * (0.006 + bw * (i + 0.5)), rng.uniform(-0.004, 0.004), low / 2, bw - 0.008, 0.066, h - low, PAINT, 0.008)
        c = s * (lw / 2 + 0.006)
        for side in (-1, 1):
            for z in (-1.35, -0.45, 0.45, 1.35):
                _box(p, c, side * 0.043, z, lw - 0.04, 0.014, 0.10, IRON, 0.004)
                for k in range(6):
                    p.append(cylinder(0.026, 0.03, (c - lw / 2 + 0.11 + k * (lw - 0.22) / 5, side * 0.058, z), (pi / 2, 0, 0), IRON, 6, 0.0))
            p.append(torus(0.10, 0.014, (s * 0.24, side * 0.066, -0.04), (pi / 2, 0, 0), IRON, 20, 7))
            p.append(cylinder(0.055, 0.03, (s * 0.24, side * 0.050, 0.07), (pi / 2, 0, 0), IRON, 12, 0.006))
        # Porta petita retallada només a la fulla de llevant
        if s > 0:
            for x in (0.30, 1.13):
                _box(p, x, -0.040, -0.62, 0.012, 0.012, 2.0, DARK, 0.0)
    _box(p, 0.035, -0.050, 0, 0.065, 0.028, h - 0.02, PAINT, 0.006)
    return finish(p, "RB_DoorChurch")


def clinic():
    """Porta batent d'hospital: xapa pintada, ull de vidre i planxes de cop."""
    p, w, h = building(), 3.00, 3.20
    skin, trim = "MAT_FrameWhite", "MAT_DownpipeZinc"
    for s in (-1, 1):
        lw = w / 2 - 0.008
        c = s * w / 4
        # Fulla amb el forat del vidre: quatre trams
        _box(p, c, 0, -0.62, lw, 0.06, 1.96, skin, 0.008)
        _box(p, c, 0, 1.28, lw, 0.06, 0.64, skin, 0.008)
        for t in (-1, 1):
            _box(p, c + t * (lw / 2 - 0.19), 0, 0.66, 0.38, 0.058, 0.60, skin, 0.0)
        _box(p, c, 0, 0.66, lw - 0.76, 0.012, 0.60, GLASS, 0.0)
        for side in (-1, 1):
            gw = lw - 0.76
            for x, z, ww, hh in ((c, 0.36, gw + 0.08, 0.04), (c, 0.96, gw + 0.08, 0.04), (c - gw / 2, 0.66, 0.04, 0.60), (c + gw / 2, 0.66, 0.04, 0.60)):
                _box(p, x, side * 0.034, z, ww, 0.016, hh, trim, 0.004)
            for i in range(1, 6):
                _box(p, c - gw / 2 + gw * i / 6, side * 0.008, 0.66, 0.004, 0.004, 0.58, IRON, 0.0)
                _box(p, c, side * 0.009, 0.36 + 0.10 * i, gw, 0.004, 0.004, IRON, 0.0)
            _box(p, c, side * 0.036, -1.36, lw - 0.06, 0.012, 0.42, trim, 0.004, radians(0.4 * s))
            _box(p, c, side * 0.040, -0.52, lw - 0.10, 0.030, 0.16, "MAT_PaintTeal", 0.010)
            _box(p, s * 0.13, side * 0.036, 0.02, 0.13, 0.012, 0.46, trim, 0.004)
            _pull(p, s * 0.13, 0.02, side, 0.34, 0.046, trim)
            for z in (-1.1, 0.1, 1.3):
                _box(p, s * (w / 2 - 0.04), side * 0.034, z, 0.07, 0.014, 0.17, RUST, 0.004)
            for i in range(6):
                _studs(p, c - 0.6 + i * 0.24, -1.20, side, 0.044, IRON, 0.009)
    return finish(p, "RB_DoorClinic")


def steel():
    """Porta de nau: planxes reblades, travesser i finestreta amb malla."""
    p, w, h = building(), 2.00, 2.80
    sheet = "MAT_DoorPaint"
    _box(p, 0, 0, -0.86, w, 0.055, 1.08, sheet, 0.006)
    _box(p, 0, 0, 0.115, w, 0.050, 0.86, sheet, 0.006)
    _box(p, 0, 0, 1.23, w, 0.055, 0.34, sheet, 0.006)
    for s in (-1, 1):
        _box(p, s * 0.66, 0, 0.80, 0.68, 0.052, 0.52, sheet, 0.0)
    _box(p, 0, 0, 0.80, 0.64, 0.012, 0.52, GLASS, 0.0)
    for side in (-1, 1):
        for x in (-0.96, 0.96):
            _box(p, x, side * 0.036, 0, 0.075, 0.022, h - 0.01, RUST, 0.004)
        for z in (-1.36, -0.32, 0.54, 1.06, 1.36):
            _box(p, 0, side * 0.038, z, 1.85, 0.022, 0.075, RUST, 0.004)
        for z in (-0.32, 0.54, 1.06):
            for i in range(9):
                _studs(p, -0.84 + i * 0.21, z, side, 0.053, IRON, 0.013)
        length = (1.8 ** 2 + 0.92 ** 2) ** 0.5
        p.append(box((length, 0.018, 0.07), (0, side * 0.034, -0.84), (0, 0.4725, 0), RUST, 0.004, 1))
        for i in range(1, 6):
            _box(p, -0.32 + 0.64 * i / 6, side * 0.016, 0.80, 0.010, 0.010, 0.50, IRON, 0.0)
        for i in range(1, 5):
            _box(p, 0, side * 0.018, 0.54 + 0.52 * i / 5, 0.64, 0.010, 0.010, IRON, 0.0)
        # Planxa soldada, tirador i forrellat
        _box(p, -0.45, side * 0.033, 0.12, 0.56, 0.010, 0.46, "MAT_DownpipeZinc", 0.003, radians(4.0))
        _pull(p, 0.80, 0.10, side, 0.40, 0.045, IRON)
        _box(p, 0.80, side * 0.046, -0.20, 0.24, 0.035, 0.11, IRON, 0.006)
        p.append(cylinder(0.016, 0.34, (0.77, side * 0.075, -0.20), (0, pi / 2, 0), RUST, 8))
        for z in (-1.0, 0.95):
            p.append(cylinder(0.032, 0.20, (-0.985, side * 0.05, z), (0, 0, 0), IRON, 10, 0.004))
    return finish(p, "RB_DoorSteel")


def boards():
    """Taulons clavats als brancals. Origen a terra, al pla de la façana."""
    p, rng = building(), Random(3)
    for i, (z, w, tilt) in enumerate(((0.55, 1.98, -5.0), (1.02, 1.84, 3.0), (1.62, 2.04, -2.0), (2.12, 1.90, 6.0), (1.32, 2.42, 44.0))):
        y = -0.085 - 0.034 * (i % 2) - (0.068 if i == 4 else 0.0)
        _box(p, rng.uniform(-0.04, 0.04), y, z, w, 0.030, rng.uniform(0.13, 0.19), OLD, 0.006, radians(tilt))
        if i < 4:
            for s in (-1, 1):
                for k in (-0.03, 0.03):
                    p.append(cylinder(0.011, 0.014, (s * 0.86, y - 0.017, z - s * 0.86 * radians(tilt) + k), (pi / 2, 0, 0), RUST, 6))
    return finish(p, "RB_DoorBoards")


ASSETS = {"RB_DoorBoards": boards, "RB_DoorPanelled": panelled, "RB_DoorPlank": plank, "RB_DoorTall": tall,
          "RB_DoorChurch": church, "RB_DoorClinic": clinic, "RB_DoorSteel": steel}
