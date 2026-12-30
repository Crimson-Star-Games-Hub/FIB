"""Plaques de carrer de ceràmica i números de casa."""
import random
from math import cos, pi, sin, tau

from furn_lib import box, cyl, group, turn
from res_retols_lib import BRASS, DECO, FACE, ROMAN, SLAB, STEEL, letters, oval, rim, rrect, screws, slab

FAMILY = "retols"


# --- Plaques de carrer i números -------------------------------------------------
def street(lines, seed):
    """Placa de rajola blava i blanca: sis o vuit rajoles amb sanefa i lletres en relleu, una mica escantonada."""
    rng = random.Random(seed)
    nx, ny, t = 4, 2, 0.15
    miss = rng.randrange(nx)
    box((nx * t + 0.012, 0.010, ny * t + 0.012), (0, -0.005, 0), "MAT_RvGypsum", 0.003)
    for i in range(nx):
        for j in range(ny):
            x, z = (i - (nx - 1) / 2) * t, (j - (ny - 1) / 2) * t
            h = t / 2 - 0.0012
            pts = [(x - h, z - h), (x + h, z - h), (x + h, z + h), (x - h, z + h)]
            if i == miss and j == 0:
                c = rng.uniform(0.02, 0.045)
                pts[0:1] = [(x - h, z - h + c), (x - h + c * 0.5, z - h + c * 0.7), (x - h + c * 1.1, z - h)]
            slab(pts, -0.017 - rng.uniform(0, 0.0012), 0.012, "MAT_RvTileWhite", 0.0012)
    w, h = nx * t, ny * t
    rim(rrect(w - 0.030, h - 0.030, 0.022, 4), [(0.005, -0.016), (0.005, -0.0200), (-0.005, -0.0200), (-0.005, -0.016)], "MAT_RvTileBlue", 30)
    rim(rrect(w - 0.054, h - 0.054, 0.014, 4), [(0.0015, -0.016), (0.0015, -0.0195), (-0.0015, -0.0195), (-0.0015, -0.016)], "MAT_RvTileBlue", 30)
    for sx in (-1, 1):
        for sz in (-1, 1):
            with group((sx * (w / 2 - 0.048), -0.0165, sz * (h / 2 - 0.048))):
                slab([(cos(tau * k / 8) * (0.016 if k % 2 == 0 else 0.007), sin(tau * k / 8) * (0.016 if k % 2 == 0 else 0.007)) for k in range(8)], -0.0035, 0.004, "MAT_RvTileBlue")
    zs = {1: (0.0,), 2: (0.045, -0.040), 3: (0.072, 0.0, -0.068)}[len(lines)]
    for i, (s, z) in enumerate(zip(lines, zs)):
        small = len(lines) > 1 and s in ("CALLE", "PLAZA", "CALLE DEL", "PLAZA DE LA", "PASEO DE LA", "CALLEJÓN DEL", "AVENIDA DE LA")
        letters(s, (0, -0.0165, z), "MAT_RvTileBlue", 0.034 if small else 0.062, w - 0.12, 0.0070, ROMAN if seed % 2 else SLAB, 2, 1.06)


def number_enamel():
    """Número 7: xapa oval esmaltada i bombada."""
    turn([(0, 0.020), (0.085, 0.017), (0.108, 0.010), (0.112, 0.003), (0.110, -0.0), (0, 0)], "MAT_FnEnamelBlue", rot=FACE, segs=32, angle=60).scale = (0.82, 1.0, 1)
    letters("7", (0, -0.015, 0.004), "MAT_FnEnamel", 0.095, None, 0.008, SLAB, 3)
    rim(oval(0.078, 0.094, 32), [(0.0025, -0.010), (0.0025, -0.0185), (-0.0025, -0.0190), (-0.0025, -0.010)], "MAT_FnEnamel", 40)
    screws([(0, 0.103), (0, -0.103)], -0.010, 0.005)


def number_tile():
    """Número 23: rajola de ceràmica blanca amb sanefa blava."""
    box((0.16, 0.006, 0.16), (0, -0.003, 0), "MAT_RvGypsum", 0.002)
    slab(rrect(0.15, 0.15, 0.004, 2), -0.014, 0.010, "MAT_RvTileWhite", 0.0015)
    rim(rrect(0.132, 0.132, 0.03, 4), [(0.003, -0.012), (0.003, -0.0165), (-0.003, -0.0165), (-0.003, -0.012)], "MAT_RvTileBlue", 30)
    letters("23", (0, -0.0135, 0), "MAT_RvTileBlue", 0.068, 0.095, 0.0035, ROMAN, 3)


def number_brass():
    """Número 114: xifres déco de llautó separades de la paret, una penjant d'un sol clau."""
    for i, c in enumerate("114"):
        tilt = 0.0 if i != 2 else 0.30
        with group((-0.09 + i * 0.09 + (0.008 if i == 2 else 0), -0.010, -0.010 if i == 2 else 0), (0, tilt, 0)):
            letters(c, (0, 0, 0), BRASS, 0.13, 0.085, 0.008, DECO, 3)
        for z in ((0.045, -0.045) if i != 2 else (0.030,)):
            cyl(0.003, 0.016, (-0.09 + i * 0.09 + (0.012 if i == 2 else 0.004), -0.0070, z), STEEL, FACE, 8)


ASSETS = {
    "RV_HouseNumberEnamel": (number_enamel, "Número de casa 7, oval esmaltat", "paret", ["carrer", "casa"]),
    "RV_HouseNumberTile": (number_tile, "Número de casa 23, rajola", "paret", ["carrer", "casa"]),
    "RV_HouseNumberBrass": (number_brass, "Número de casa 114, xifres déco de llautó", "paret", ["carrer", "casa", "déco"]),
}
for _i, (_id, _lines) in enumerate((("Mayor", ("CALLE", "MAYOR")), ("Gloria", ("PLAZA DE LA", "GLORIA")), ("Mar", ("CALLE DEL", "MAR")), ("Sal", ("PASEO DE LA", "SAL")),
                                    ("Azahar", ("CALLEJÓN DEL", "AZAHAR")), ("Huerta", ("AVENIDA DE LA", "HUERTA")))):
    ASSETS["RV_StreetPlaque" + _id] = (lambda a=_lines, b=_i: street(a, b), "Placa de carrer de ceràmica: %s" % " ".join(_lines), "paret", ["carrer", "façana", "senyalització"])
