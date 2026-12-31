"""Gas domèstic: bombones i cremadors (peça de mostra del kit de reserva)."""
from math import pi

from furn_lib import box, cushion, cyl, group, pipe, ring, turn

FAMILY = "vida"
ORANGE, IRON, BRASS = "MAT_RvPaintOrange", "MAT_FnIron", "MAT_FnBrass"


def _bottle(paint):
    turn([(0, 0.045), (0.105, 0.040), (0.142, 0.070), (0.150, 0.110), (0.150, 0.400), (0.143, 0.442), (0.105, 0.485), (0.050, 0.505), (0, 0.507)],
         paint, segs=32, angle=60)
    ring(0.1500, 0.0035, (0, 0, 0.262), paint, a=32, b=6)
    turn([(0.118, 0.0), (0.126, 0.0), (0.128, 0.012), (0.122, 0.075), (0.112, 0.075), (0.116, 0.010)], paint, segs=28)
    cyl(0.021, 0.035, (0, 0, 0.518), BRASS, segs=14, bevel=0.003)
    turn([(0, 0), (0.030, 0), (0.033, 0.010), (0.028, 0.026), (0, 0.028)], "MAT_RvPlasticBlack", (0, 0, 0.532), segs=16)
    for s in (-1, 1):
        pipe([(s * 0.092, -0.055, 0.468), (s * 0.098, -0.052, 0.565), (s * 0.098, 0.052, 0.565), (s * 0.092, 0.055, 0.468)], 0.0075, paint, 0.03, 8, 3)


def butane():
    _bottle(ORANGE)


def butane_hose():
    """Bombona blava petita amb regulador i mànega fins a un fogó de càmping."""
    _bottle("MAT_RvPaintNavy")
    pipe([(0.0, -0.02, 0.552), (0.03, -0.12, 0.60), (0.12, -0.24, 0.30), (0.20, -0.32, 0.012), (0.36, -0.30, 0.012), (0.47, -0.20, 0.06)],
         0.0065, "MAT_FnRubber", 0.09, 8, 6)
    with group((0.62, -0.12, 0)):
        for x in (-0.13, 0.13):
            for y in (-0.10, 0.10):
                cyl(0.012, 0.045, (x, y, 0.0225), "MAT_FnRubber", segs=10)
        cushion((0.34, 0.27, 0.06), (0, 0, 0.074), "MAT_FnEnamelGreen", puff=0.0, r=0.016, wrinkle=0.0, n=6)
        turn([(0, 0), (0.052, 0), (0.056, 0.010), (0.040, 0.024), (0, 0.026)], IRON, (0, 0, 0.103), segs=24)
        for i in range(4):
            box((0.10, 0.007, 0.012), (0.085, 0, 0.147), IRON, 0.002) if i == 0 else box(
                (0.10, 0.007, 0.012) if i == 2 else (0.007, 0.10, 0.012), ((0, 0.085, -0.085, 0)[i] if i != 1 else 0, (0, 0.085, 0, -0.085)[i], 0.147), IRON, 0.002)
        ring(0.135, 0.005, (0, 0, 0.140), IRON)
        turn([(0, 0), (0.016, 0), (0.014, 0.018), (0, 0.020)], "MAT_FnBakelite", (0.08, -0.133, 0.074), (pi / 2, 0, 0), 14)


ASSETS = {
    "RV_ButaneOrange": (butane, "Bombona de butà taronja", "terra", ["casa", "cuina", "carrer", "gas"]),
    "RV_ButaneStove": (butane_hose, "Bombona blava amb fogó de càmping", "terra", ["casa", "campament", "cuina", "gas"]),
}
