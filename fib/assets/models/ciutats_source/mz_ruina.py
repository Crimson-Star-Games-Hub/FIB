"""M-Zero, edificis bombardejats: encaixen a la filera de les façanes de la Gran Vía i de les cases de totxo."""
from ruina_parts import *  # noqa: F401,F403

GRANITE, SMOKED, MBRICK, SOOTY = "MAT_KcStoneGranite", "MAT_KcStoneSmoked", "MAT_KcBrickMadrid", "MAT_KcBrickSooty"


@asset("MZ_FachadaBombardeada", "Gran edifici rebentat per l'explosió", "ruina", "madrid", budget=25000)
def fachada_bombardeada():
    """12 m d'ample × 4 de fons, com `MZ_FachadaMonumental`. Un esvoranc de sis plantes, forjats penjant i armadures; 27 m."""
    zs, us = [PB + FL * k for k in range(7)], (-4.6, -2.3, 0.0, 2.3, 4.6)
    ruin(-6, 6, 0, 4, {"s": [(0, 26.4), (.12, 27.2), (.24, 22.6), (.34, 15.4), (.46, 8.4), (.58, 5.4), (.74, 7.2), (.86, 14.6), (1, 18.8)], "n": [(0, 26), (.4, 22), (.75, 18.4), (1, 19.4)],
                       "w": [(0, 26.6), (1, 26)], "e": [(0, 19), (1, 19.6)]},
         [(4.8, -5.6, 5.6, 0.0), (8.0, -5.6, 5.6, 0.04), (11.2, -5.6, 5.6, 0.09), (14.4, -5.6, 5.6, 0.16), (17.6, -5.6, 1.2, 0.06), (20.8, -5.6, -1.4, 0.03)], SMOKED,
         {"s": [(0, 1.9, 2.6, 3.9), (-4, 1.9, 2.4, 3.6), (4, 1.9, 2.4, 3.6)] + [(u, z + 1.55, 1.2, 2.0) for z in zs for u in us], "n": [(u, z + 1.5, 1.1, 1.6) for z in zs for u in (-3.6, 0, 3.6)]},
         71, inner=SOOTY, base=(PB, GRANITE), dress=GRANITE, heap=(1.6, 2.6))
    # Pilars i jàssera de formigó que encara s'aguanten al mig de l'esvoranc
    rng = Random(4)
    for x, h in ((-1.6, 14.3), (1.5, 11.0), (4.0, 14.3)):
        f("s", x, -1.9, h / 2, 0.42, 0.42, h, SLAB, 0.02)
        rods((x, 1.9, h), (0, 0, 1), 6, rng, 0.9, 0.12)


@asset("MZ_CasaLadrilloRuina", "Casa de totxo ensorrada cap al carrer", "ruina", "madrid", budget=20000)
def casa_ladrillo_ruina():
    """8 m d'ample × 4 de fons, com `MZ_CasaLadrillo`. Mitja façana caiguda i tres pisos a la vista; 14 m."""
    zs = [3.9 + 3.1 * k for k in range(4)]
    ruin(-4, 4, 0, 4, {"s": [(0, 4.4), (.18, 3.0), (.38, 4.2), (.52, 8.8), (.7, 12.6), (1, 14.2)], "n": [(0, 10), (.4, 12.4), (1, 14.4)], "w": [(0, 6.4), (1, 10)], "e": [(0, 14), (1, 14.6)]},
         [(3.9, -3.6, 3.6, 0.0), (7.0, -3.6, 3.6, 0.07), (10.1, -1.0, 3.6, 0.03)], MBRICK,
         {"s": [(-2.5, 1.3, 1.2, 2.7), (0.2, 1.5, 1.6, 2.2), (2.7, 1.5, 1.6, 2.2)] + [(u, z + 1.35, 1.0, 2.1) for z in zs for u in (-2.6, 0, 2.6)], "n": [(u, z + 1.4, 1.0, 1.5) for z in zs for u in (-2, 2)]},
         83, inner=SOOTY, dress=GRANITE, heap=(1.6, 2.2), burnt=0.4)
