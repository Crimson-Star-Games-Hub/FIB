"""Barcelona, cases destruïdes: encaixen a la mateixa filera i amb la mateixa línia de façana que les senceres."""
from ruina_parts import *  # noqa: F401,F403
from city_parts import WALL

FL_ = [PB + FL * k for k in range(N)]
AX = (-2.65, 0.0, 2.65)
GROUND = [(-2.3, 1.75, 2.6, 3.5), (0.45, 1.45, 1.3, 2.9), (2.55, 1.85, 1.9, 2.9)]
TALL = [(u, z + 1.27, 1.12, 2.45) for z in FL_ for u in AX]
BACK = [(u, z + 1.4, 1.0, 1.7) for z in FL_ for u in (-2.2, 2.0)]


def balco(face, u, z, seed, o=0.0, tilt=0.0):
    """Balcó que encara penja, amb la barana doblegada."""
    f(face, u, o + 0.32, z - 0.05, 1.7, 0.66, 0.12, MONT, 0.0)
    rng = Random(seed)
    rows = [[place(face, u - .8 + 1.6 * i / 9, o + 0.6, z), place(face, u - .8 + 1.6 * i / 9 + rng.uniform(-.06, .06), o + 0.6 + tilt * rng.uniform(.6, 1), z + 0.95 - abs(tilt) * .5)] for i in range(10) if rng.random() < .85]
    bars(rows, 0.022, FERRO)
    bars([[place(face, u - .82, o + 0.6 + tilt * .8, z + 0.95 - abs(tilt) * .5), place(face, u + .82, o + 0.6 + tilt * .7, z + 0.9 - abs(tilt) * .5)], [place(face, u - .8, o, z + .9), place(face, u - .82, o + 0.6 + tilt * .8, z + 0.95 - abs(tilt) * .5)]], 0.035, FERRO)


@asset("BCN_FacanaEnsorrada", "Façana de l'Eixample ensorrada amb els pisos a la vista", "ruina", "barcelona", budget=20000)
def facana_ensorrada():
    """8 m d'ample × 4 de fons, com `BCN_FacanaRenda`. Queda sencera la meitat esquerra fins a la quarta planta; la dreta ensenya les habitacions."""
    ruin(-4, 4, 0, 4, {"s": [(0, 18.8), (.22, 19.6), (.40, 16.2), (.52, 9.6), (.62, 5.4), (.85, 4.9), (1, 6.2)], "n": [(0, 19), (.5, 17.4), (.8, 14.6), (1, 12.5)],
                       "w": [(0, 19), (1, 20.4)], "e": [(0, 9.0), (.5, 11.8), (1, 13.4)]},
         [(4.8, -3.6, 3.6, 0.0), (8.0, -3.6, 3.6, 0.03), (11.2, -3.6, 2.6, 0.10), (14.4, -3.6, 0.8, 0.04)], RUIN, {"s": GROUND + TALL, "n": BACK}, 11, skin_=WALL, base=(PB, MONT), heap=(1.2, 1.9))
    for u, z, k in ((-2.65, FL_[0], 1), (-2.65, FL_[1], 2), (0.0, FL_[1] - 3.2, 3), (-2.65, FL_[3], 4)):
        balco("s", u, z, k, tilt=0.22 if k % 2 else 0.05)


@asset("BCN_FacanaCremada", "Façana de l'Eixample cremada", "ruina", "barcelona", budget=20000)
def facana_cremada():
    """8 m d'ample × 4 de fons, com `BCN_FacanaRenda`. Buida per dins i sense coberta, amb el sutge que surt de cada balcó."""
    ruin(-4, 4, 0, 4, {"s": [(0, 21.2), (.25, 20.4), (.45, 21.0), (.62, 18.2), (.8, 17.0), (1, 19.6)], "n": [(0, 17), (.4, 13.6), (1, 16)],
                       "w": [(0, 20.8), (1, 17)], "e": [(0, 19), (1, 15.6)]},
         [(4.8, -3.6, 3.6, 0.0), (11.2, -3.6, -0.4, 0.14)], WALL, {"s": GROUND + TALL, "n": BACK}, 23, base=(PB, MONT), heap=(1.4, 1.6), burnt=0.8, slabs=False)
    for u, z, k in ((0.0, FL_[0], 1), (2.65, FL_[0], 5), (-2.65, FL_[2], 3), (0.0, FL_[3], 6)):
        balco("s", u, z, k, tilt=0.12)


@asset("BCN_FacanaEnderroc", "Casa de l'Eixample reduïda als baixos", "ruina", "barcelona", budget=20000)
def facana_enderroc():
    """8 m d'ample × 4 de fons, com `BCN_FacanaRenda`. Només en queden els baixos i un vessant de runa; 9 m al punt més alt."""
    ruin(-4, 4, 0, 4, {"s": [(0, 8.8), (.12, 7.0), (.26, 4.9), (.55, 4.3), (.72, 2.4), (1, 3.4)], "n": [(0, 9.4), (.3, 6.0), (1, 4.2)], "w": [(0, 8.8), (1, 9.4)], "e": [(0, 3.4), (1, 4.4)]},
         [(4.8, -3.6, 0.6, 0.12)], RUIN, {"s": GROUND + TALL[:3], "n": BACK[:2]}, 37, skin_=WALL, base=(PB, MONT), heap=(2.3, 4.0), skirt=1.3)


@asset("BCN_FacanaRegiaRuina", "Façana règia partida per la meitat", "ruina", "barcelona", budget=24000)
def facana_regia_ruina():
    """12 m d'ample × 4 de fons, com `BCN_FacanaRegia`. Oberta pel mig fins al primer pis, amb els forjats penjant."""
    us = (-4.6, -2.3, 0.0, 2.3, 4.6)
    ruin(-6, 6, 0, 4, {"s": [(0, 17.6), (.18, 19.4), (.30, 15.4), (.38, 8.6), (.5, 5.0), (.62, 6.0), (.72, 11.4), (.84, 13.4), (1, 11.8)], "n": [(0, 17), (.35, 15.2), (.7, 11.6), (1, 12.6)],
                       "w": [(0, 17.8), (1, 18.6)], "e": [(0, 12), (1, 13)]},
         [(4.8, -5.6, 5.6, 0.0), (8.0, -5.6, 5.6, 0.05), (11.2, -5.6, 1.6, 0.10), (14.4, -5.6, -2.0, 0.03)], RUIN,
         {"s": [(0, 1.8, 2.2, 3.7), (-3.9, 1.8, 2.4, 3.4), (3.9, 1.8, 2.4, 3.4)] + [(u, z + 1.27, 1.15, 2.45) for z in FL_ for u in us], "n": [(u, z + 1.4, 1.0, 1.7) for z in FL_ for u in (-4, 0, 4)]},
         41, skin_=OCHRE, base=(PB, MONT), heap=(1.5, 2.2))
    for u, z, k in ((-4.6, FL_[0], 1), (4.6, FL_[0], 2), (-4.6, FL_[2], 4), (4.6, FL_[1], 7)):
        balco("s", u, z, k, tilt=0.15)


@asset("BCN_BlocBarcelonetaRuina", "Bloc de pescadors sense els pisos de dalt", "ruina", "barcelona", budget=18000)
def bloc_barceloneta_ruina():
    """4,6 m d'ample × 9 de fons, com `BCN_BlocBarceloneta`. Sense coberta i obert pel davant."""
    s = [(-0.95, 1.2, 1.0, 2.4), (0.95, 1.6, 1.1, 1.3)] + [(u, 3.6 + 3.0 * k + 1.2, 0.9, 2.0) for k in range(4) for u in (-1.05, 1.05)]
    ruin(-2.28, 2.28, -4.5, 4.5, {"s": [(0, 13.2), (.35, 11.4), (.6, 7.6), (1, 6.4)], "n": [(0, 9), (.5, 12.2), (1, 13)], "w": [(0, 13.2), (.5, 10.4), (1, 9)], "e": [(0, 6.4), (.4, 8.0), (1, 13)]},
         [(3.6, -1.9, 1.9, 0.0), (6.6, -1.9, 1.9, 0.04), (9.6, -1.9, 1.0, 0.07)], RUIN, {"s": s, "n": s}, 53, t=0.34, skin_=CREAM, heap=(0.9, 1.4), skirt=0.8)


@asset("BCN_CasaGoticaRuina", "Casa gòtica esbotzada", "ruina", "barcelona", budget=20000)
def casa_gotica_ruina():
    """10 × 9 m, com `BCN_CasaGotica`. Carreus de pedra, sense teulada i amb la cantonada caiguda."""
    up = [rect_hole(-2.9, 4.55, 1.5, 1.75), rect_hole(0.6, 4.55, 1.5, 1.75)]
    ruin(-5, 5, -4.5, 4.5, {"s": [(0, 9.4), (.3, 8.2), (.55, 7.0), (.7, 3.8), (1, 2.6)], "n": [(0, 9.6), (.5, 7.6), (1, 6.0)], "w": [(0, 9.4), (.5, 8.0), (1, 9.6)], "e": [(0, 2.6), (.4, 4.4), (1, 6.0)]},
         [(4.0, -4.5, 3.2, 0.05)], MONT, {"s": [rect_hole(-0.9, 0, 2.2, 3.3)] + up, "n": up}, 61, t=0.5, inner=MONT, heap=(1.3, 2.4), skirt=0.9)
