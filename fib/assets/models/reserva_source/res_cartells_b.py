"""Cartells impresos: full de paper amb les puntes corbades i versió emmarcada."""
from math import pi, sin

from furn_lib import box, cyl, pipe, turn
from res_cartells import poster_sheet, uvsheet
from res_retols_lib import BLACK, BRASS, FACE, GILT, GOLD, STEEL, rim, screws, slab

FAMILY = "retols"
POSTERS = [("feria", "Feria", "gran fira d'El Raso", ["fira"]), ("circo", "Circo", "circ Maximino", ["circ", "fira"]), ("cine", "Cine", "pel·lícula «La sombra del puerto»", ["cinema"]),
           ("vermut", "Vermut", "vermut Don Hilario", ["bar"]), ("vacuna", "Vacuna", "campanya de vacunació", ["hospital", "escola"]), ("toros", "Toros", "corrida de toros", ["bar", "plaça"]),
           ("ballet", "Ballet", "ballet del Teatro Gloria", ["teatre"]), ("tren", "Tren", "tren Levante Expreso", ["estació"]), ("balneario", "Balneario", "balneari del Mar Menor", ["platja", "motel"]),
           ("alcalde", "Alcalde", "propaganda de l'Alcalde", ["ajuntament", "propaganda"]), ("aereo", "Aereo", "festival aeri de l'aeroclub", ["aeròdrom"]), ("naranjas", "Naranjas", "taronges de l'horta", ["mercat"])]


def loose(tex, i):
    corners = [{(1, -1): 1.0}, {(-1, -1): 0.9, (1, 1): 0.45}, {(1, 1): 1.0}, {(1, -1): 0.6, (-1, -1): 0.7}, {(-1, 1): 0.9}, {(-1, -1): 1.1}][i % 6]
    w, h = 0.60, 0.90
    poster_sheet(tex, w, h, -0.006, corners)
    free = {k for k in corners}
    for sx in (-1, 1):
        for sz in (-1, 1):
            if (sx, sz) in free:
                continue
            if i % 2:
                turn([(0, -0.004), (0.004, 0.002), (0.0085, 0.006), (0.007, 0.0095), (0, 0.0105)], (BRASS, STEEL)[i % 4 // 2], (sx * (w / 2 - 0.022), -0.006, sz * (h / 2 - 0.022)), FACE, 10)
            else:
                box((0.085, 0.0012, 0.030), (sx * (w / 2 - 0.012), -0.0105, sz * (h / 2 - 0.012)), "MAT_FnTape", 0.0, (0, sx * sz * 0.8, 0))


def framed(tex, i):
    w, h = 0.60, 0.90
    rect = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    kind = i % 3
    box((w + 0.02, 0.008, h + 0.02), (0, -0.007, 0), "MAT_FnCard", 0.0)
    uvsheet(lambda u, v: ((u - 0.5) * w, -0.0135 - 0.0015 * sin(v * 5), (v - 0.5) * h), 1, 6, "MAT_RvTex_cartell_" + tex)
    if kind == 0:    # noguera amb filet daurat
        rim(rect, [(0.045, -0.002), (0.045, -0.026), (0.034, -0.036), (0.012, -0.034), (0.002, -0.024), (-0.004, -0.022), (-0.004, -0.010), (0.004, -0.002)], "MAT_FnWalnut", 35)
        rim(rect, [(-0.0005, -0.020), (-0.0025, -0.0265), (-0.0085, -0.0245), (-0.0085, -0.015)], GILT, 35)
    elif kind == 1:  # déco esglaonat, laca i or
        rim(rect, [(0.050, -0.002), (0.050, -0.022), (0.030, -0.022), (0.030, -0.032), (-0.006, -0.032), (-0.006, -0.010), (0.004, -0.002)], "MAT_FnLacquer", 30)
        rim(rect, [(0.022, -0.030), (0.022, -0.038), (0.010, -0.038), (0.010, -0.030)], GOLD, 30)
        for sx in (-1, 1):
            for sz in (-1, 1):
                for k in range(3):
                    s = 0.062 - 0.016 * k
                    e = 0.056 - 0.002 * k
                    c = [(e, e), (e - s, e), (e, e - s)]
                    pts = [(sx * (w / 2 + a), sz * (h / 2 + b)) for a, b in c]
                    slab(pts if sx * sz > 0 else pts[::-1], -0.0405 - 0.0025 * k, 0.012, GOLD if k != 1 else BLACK)
    else:            # llauner: perfil prim d'alumini amb grapes
        rim(rect, [(0.016, -0.002), (0.016, -0.024), (0.010, -0.028), (-0.004, -0.028), (-0.004, -0.010), (0.004, -0.002)], "MAT_RvAluminium", 35)
        for sx in (-1, 1):
            for z in (-0.25, 0.25):
                box((0.020, 0.010, 0.050), (sx * (w / 2 + 0.010), -0.0265, z), STEEL, 0.002)
                screws([(sx * (w / 2 + 0.010), z)], -0.0315, 0.005, BRASS)
    if kind != 2:
        for z in (h / 2 + 0.085,):
            pipe([(-w * 0.28, -0.012, h / 2 + 0.02), (0, -0.006, z), (w * 0.28, -0.012, h / 2 + 0.02)], 0.0018, STEEL, 0.0, 5, 1)
            cyl(0.005, 0.018, (0, -0.008, z + 0.002), BRASS, FACE, 8)


ASSETS = {}
for _i, (_tex, _id, _txt, _tags) in enumerate(POSTERS):
    ASSETS["RV_Poster" + _id] = (lambda t=_tex, i=_i: loose(t, i), "Cartell de paper amb les puntes corbades: " + _txt, "paret", ["cartell"] + _tags)
    ASSETS["RV_PosterFramed" + _id] = (lambda t=_tex, i=_i: framed(t, i), "Cartell emmarcat: " + _txt, "paret", ["cartell", "quadre"] + _tags)
