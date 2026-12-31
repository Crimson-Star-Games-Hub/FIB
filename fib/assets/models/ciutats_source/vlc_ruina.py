"""Puerto Hundido, cases destruïdes."""
from ruina_parts import *  # noqa: F401,F403


@asset("VLC_CasaSenseSostre", "Casa del Cabanyal sense sostre", "ruina", "valencia", budget=20000)
def casa_sense_sostre():
    """8 × 8 m, com `VLC_CasaVerda` i `VLC_CasaBlava`. Només parets i bigues, plena de runa; 7,5 m. No s'hi entra."""
    s = [(0, 1.8, 1.4, 3.3), (-2.45, 2.4, 1.15, 2.1), (2.45, 2.4, 1.15, 2.1), (-2.45, 5.4, 0.9, 1.3), (0, 5.4, 0.9, 1.3), (2.45, 5.4, 0.9, 1.3)]
    ruin(-4, 4, -4, 4, {"s": [(0, 7.2), (.3, 6.7), (.5, 7.3), (.7, 4.3), (1, 3.1)], "n": [(0, 6.6), (.5, 4.8), (1, 6.0)], "w": [(0, 7.0), (.5, 8.0), (1, 6.4)], "e": [(0, 3.1), (.5, 4.8), (1, 6.0)]},
         [(4.0, -3.6, 1.4, 0.10)], RUIN, {"s": s, "n": s[1:]}, 91, t=0.36, skin_=CREAM, heap=(1.1, 1.9), skirt=0.45)
    # Rajola que encara aguanta al sòcol, i bigues del sostre mig caigudes
    for a, b in ((-3.95, -0.78), (0.78, 3.9)):
        f("s", (a + b) / 2, 4.05, 0.72, b - a, 0.05, 0.9, "MAT_KcCabanyalBlue", 0.0)
        f("s", (a + b) / 2, 4.06, 1.20, b - a, 0.07, 0.10, "MAT_KcLimestone", 0.0)
    for i, (y, dz) in enumerate(((-2.4, 0), (-1.2, -.3), (0.2, 0), (1.5, -1.1), (2.7, 0))):
        add(bar3((-3.8, y, 6.2), (3.7 if i in (2, 4) else 0.4, y + 0.1, 6.1 + dz * 2 - (0.9 if i in (2, 4) else 0)), 0.17, 0.2, CHAR, 0.0))
