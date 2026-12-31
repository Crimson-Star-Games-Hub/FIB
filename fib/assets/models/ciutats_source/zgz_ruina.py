"""Zaragoza, blocs destruïts que la Confederació encara no ha refet."""
from ruina_parts import *  # noqa: F401,F403

ARAG, ALAB = "MAT_KcBrickAragon", "MAT_KcStoneAlabaster"


@asset("ZGZ_BlocEnsorrat", "Bloc de totxo esllavissat", "ruina", "zaragoza", budget=25000)
def bloc_ensorrat():
    """14 × 10 m, com `ZGZ_BlocRestaurat`. La meitat dreta és un vessant de runa i l'esquerra encara fa quatre plantes; 17 m."""
    zs = [4.0 + 3.2 * k for k in range(4)]
    us = (-5.4, -2.7, 0.0, 2.7, 5.4)
    s = [(-5.2, 1.75, 1.9, 2.3), (-2.75, 1.75, 1.9, 2.3), (0, 1.45, 1.7, 2.9), (2.75, 1.75, 1.9, 2.3)] + [(u, z + 1.6, 1.15, 1.65) for z in zs for u in us]
    ruin(-7, 7, -5, 5, {"s": [(0, 16.4), (.2, 17.2), (.34, 14.0), (.46, 9.4), (.6, 5.6), (.78, 3.2), (1, 2.2)], "n": [(0, 17), (.3, 15.6), (.6, 10.2), (1, 6.4)],
                         "w": [(0, 16.6), (.5, 17.4), (1, 17)], "e": [(0, 2.2), (.4, 4.2), (1, 6.4)]},
         [(4.0, -6.6, 5.0, 0.0), (7.2, -6.6, 2.6, 0.05), (10.4, -6.6, 0.6, 0.08), (13.6, -6.6, -2.4, 0.04)], ARAG,
         {"s": s, "n": [(u, z + 1.6, 1.15, 1.65) for z in zs for u in us], "w": [(v, z + 1.6, 1.15, 1.65) for z in zs for v in (-2.8, 0, 2.8)]}, 97, dress=ALAB, inner=ARAG, heap=(1.8, 2.8), skirt=1.2)
