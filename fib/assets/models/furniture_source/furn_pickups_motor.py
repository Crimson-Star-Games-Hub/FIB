"""Objectes del cotxe: llauna de combustible i corretja de motor. Vegeu `furn_pickups.py`."""
from math import cos, pi, sin, tau

from furn_lib import box, cyl, group, pipe, ring
from furn_pickups import BLACK, IRON, RUBBER, RUST, STEEL

RED = "MAT_FnPaintRed"


def fuel_can():
    """Llauna prima de cinc litres, amb nervis, nansa plegada i broc amb tap."""
    box((0.170, 0.100, 0.232), (0, 0, 0.120), RED, 0.016)
    for z in (0.008, 0.234):  # rebaves de les tapes
        box((0.174, 0.104, 0.007), (0, 0, z), RED, 0.003)
    for z in (0.066, 0.092, 0.150, 0.176):  # nervis premsats que donen tota la volta
        box((0.1735, 0.1035, 0.008), (0, 0, z), RED, 0.0035)
    box((0.120, 0.0030, 0.036), (0, -0.0505, 0.121), BLACK, 0.001)
    # Nansa de vareta amb dos suports.
    for x in (-0.058, 0.018):
        box((0.014, 0.030, 0.008), (x, 0, 0.240), STEEL, 0.002)
    pipe([(-0.058, 0, 0.240), (-0.056, 0, 0.276), (0.016, 0, 0.276), (0.018, 0, 0.240)], 0.0050, STEEL, 0.016, 10)
    # Broc inclinat i tap amb cadeneta.
    with group((0.058, 0, 0.240), (0, 0.40, 0)):
        cyl(0.0170, 0.030, (0, 0, 0.010), RED, segs=22)
        cyl(0.0205, 0.016, (0, 0, 0.032), IRON, segs=22, bevel=0.002)
        for k in range(11):
            a = tau * k / 11
            box((0.0030, 0.0030, 0.013), (0.0205 * cos(a), 0.0205 * sin(a), 0.032), IRON, 0.0008)
    pipe([(0.076, 0.012, 0.268), (0.090, 0.040, 0.225), (0.074, 0.0535, 0.196)], 0.0013, STEEL, 0.02, 6)
    box((0.030, 0.0020, 0.022), (-0.052, -0.0510, 0.196), RUST, 0.0008)


def engine_belt():
    """Corretja trapezial nova, plegada en forma de ronyó, amb la cinta de paper que la lliga."""
    pts = []
    n = 48
    for k in range(n + 1):
        a = tau * k / n
        r = 0.105 + 0.022 * cos(2 * a) - 0.018 * sin(a) + 0.008 * sin(3 * a)
        pts.append((r * cos(a), r * sin(a) * 0.86, 0.0075 + 0.0035 * (1 + sin(2 * a + 0.7))))
    pipe(pts, 0.0062, RUBBER, 0, 8)
    # Dents de la cara interior.
    for k in range(n):
        x0, y0, z0 = pts[k]
        a = tau * k / n
        with group((x0 * 0.945, y0 * 0.945, z0), (0, 0, a)):
            box((0.0062, 0.0050, 0.0100), (0, 0, 0), RUBBER, 0.0012, segs=1)
    x, y, z = pts[n // 4]
    ring(0.0112, 0.0016, (x, y - 0.002, z), "MAT_FnPaperOld", (0, pi / 2, 0), 20, 6)


ASSETS = {"PK_FuelCan": fuel_can, "PK_EngineBelt": engine_belt}
