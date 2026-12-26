"""Xavola post-apocalíptica de Paco (Blender), feta amb peces reutilitzables.

La casa rural bonica (`RA_RanchHouse`) es queda al kit per a altres llocs.
Aquesta xavola reutilitza els mateixos constructors de porta, finestra amb
porticons i xemeneia (`ranch_house_parts`), però amb desgast, i els combina
amb xapa ondulada oxidada, taulons, maó, guix vell, una teulada de teules
aprofitada, lona i un cobert lateral. Mirrora cap a -Y de Blender (Godot +Z).
"""
import random
from math import radians, sin, cos, pi, tau, sqrt, atan2

from mathutils import Vector

from ranch_build_lib import (
    L, PLASTER, ROOF, HAY, LEAF, LEAF_L, TARP, SHEET_FADED, WOOD, WOOD_B,
    WOOD_D, CORR, RUST, STEEL, IRON, CONC, CONC_D, BRICK, GLASS, GLASS_D,
    CREAM, ROPE, LINEN, CLOTH_D, DARK, LAMP,
    rbox, beam, rod, cloth_grid, finish_ground,
)
from ranch_house_parts import (
    add_house_door, add_house_window, add_house_chimney, _nail,
)


def _corrugated_sheet(parts, center, u_axis, v_axis, width, length, waves=10,
                      amp=0.022, sag=0.03, mat=CORR, thickness=0.014,
                      cols=None, rows=4, name="XapaOndulada"):
    """Xapa ondulada corbada amb ones reals (malla amb gruix)."""
    c = Vector(center)
    u = Vector(u_axis).normalized()
    v = Vector(v_axis).normalized()
    n = u.cross(v)
    if abs(n.z) > 0.05 and n.z < 0.0:
        n = -n
    n.normalize()
    ncols = cols if cols is not None else max(16, waves * 4)

    def pos(a, b):
        p = c + u * ((a - 0.5) * width) + v * ((b - 0.5) * length) \
            + n * (amp * sin(tau * waves * a) - sag * sin(pi * b))
        return (p.x, p.y, p.z)

    cloth_grid(parts, ncols, rows, pos, mat, thickness=thickness, name=name)


def _sheet_roof_point(ridge, eave, x, s, off=0.0):
    """Punt sobre un pla de teulada definit per carener i ràfec (canals YZ)."""
    r = Vector(ridge)
    e = Vector(eave)
    d = e - r
    u = Vector((1.0, 0.0, 0.0))
    n = d.normalized().cross(u)
    if n.z < 0.0:
        n = -n
    n.normalize()
    p = r + d * s + Vector((x, 0.0, 0.0)) + n * off
    return p, n, d


def _log(parts, p0, p1, r=0.07, mat=WOOD_B, name="Tronc"):
    return rod(p0, p1, r, mat, 8 if r > 0.045 else 6, name)


def _lay_house_core(p, rng):
    """Players, bigues i coberta de la xavola (sense paret de davant)."""
    # Solera de formigó trencada i graons.
    p.append(rbox((8.98, 5.68, 0.16), (0.0, 0.0, 0.08), CONC, bevel=0.035,
                  name="LlosaXavola"))
    p.append(rbox((0.026, 4.85, 0.006), (0.78, 0.18, 0.164), CONC_D,
                  (0.0, 0.0, radians(7.0)), bevel=0.002, name="EsquerdaLlosa"))
    p.append(rbox((3.1, 0.022, 0.006), (-1.15, -0.65, 0.164), CONC_D,
                  (0.0, 0.0, radians(-23.0)), bevel=0.002, name="EsquerdaLlosa2"))
    p.append(rbox((1.05, 0.028, 0.012), (-2.45, 1.60, 0.166), CONC_D,
                  (0.0, 0.0, radians(12.0)), bevel=0.004, name="LlosaAixecada"))
    # Cos central: guix vell que fa de fons entre els pedaços.
    p.append(rbox((8.25, 5.02, 2.55), (0.0, 0.0, 1.475), PLASTER, bevel=0.04,
                  name="CosXavola"))
    # Posts de cantonada i bigues de fusta.
    for sx in (-4.10, 4.10):
        for sy in (-2.54, 2.54):
            p.append(rbox((0.17, 0.17, 2.72),
                          (sx, sy, 1.55),
                          WOOD_D if sx < 0 else WOOD_B,
                          (radians(rng.uniform(-1.0, 1.0)), radians(rng.uniform(-1.2, 1.2)), 0.0),
                          bevel=0.02, name="PostCantonadaXavola"))
    p.append(rbox((8.42, 0.14, 0.18), (0.0, -2.58, 2.76), WOOD_D,
                  (radians(1.0), radians(-1.2), 0.0), bevel=0.016,
                  name="BigadaFaçanaXavola"))
    p.append(rbox((8.42, 0.14, 0.18), (0.0, 2.56, 2.74), WOOD_D,
                  (radians(-1.5), radians(1.0), 0.0), bevel=0.016,
                  name="BigadaDarrereXavola"))
    for sx in (-4.12, 4.12):
        p.append(rbox((0.14, 5.22, 0.17), (sx, 0.0, 2.72), WOOD_B,
                      (radians(rng.uniform(-1.0, 1.0)), radians(rng.uniform(-1.5, 1.5)), 0.0),
                      bevel=0.016, name="BigadaLateralXavola"))
    # Panys de paret de la façana.
    #  - esquerra: taulons verticals aprofitats.
    x = -4.03
    while x < -1.02:
        bw = rng.uniform(0.33, 0.52)
        top = rng.uniform(2.50, 2.84)
        p.append(rbox((bw, 0.075, top - 0.18),
                      (x + bw * 0.5, -2.585, 0.18 + (top - 0.18) * 0.5),
                      WOOD_B if rng.random() < 0.5 else WOOD,
                      (0.0, rng.uniform(-0.018, 0.018), rng.uniform(-0.022, 0.022)),
                      bevel=0.012, name="TaulóFaçana"))
        x += bw + 0.018
    # Restes de guix vell a la cantonada.
    p.append(rbox((0.62, 0.045, 1.96), (-3.99, -2.625, 1.55), PLASTER,
                  (0.0, radians(1.5), 0.0), bevel=0.03, name="EnguixatVell"))
    p.append(rbox((3.05, 0.065, 0.12), (-2.55, -2.638, 1.10), WOOD_D,
                  (0.0, radians(-1.0), 0.0), bevel=0.014, name="TravesserFaçana"))
    p.append(rbox((3.12, 0.065, 0.12), (-2.55, -2.638, 2.30), WOOD_D,
                  (0.0, radians(1.3), 0.0), bevel=0.014, name="TravesserFaçanaAlt"))
    # Finestra reaprofitada de la casa, amb un porticó despenjat i taulons.
    add_house_window(p, origin=(-2.55, -2.645, 1.95), weathered=True,
                     name_prefix="Xavola")
    _corrugated_sheet(p, (-2.55, -2.82, 2.80), (1.0, 0.0, 0.0), (0.0, -1.0, -0.14),
                      2.15, 0.58, waves=12, amp=0.012, sag=0.02,
                      mat=SHEET_FADED, thickness=0.012, cols=40, rows=3,
                      name="TendaletFinestra")
    # Porta vella, mig clavada.
    add_house_door(p, origin=(-0.35, -2.605, 0.02), weathered=True,
                   name_prefix="Xavola")
    p.append(rbox((1.86, 0.18, 0.16), (-0.35, -2.70, 2.62), WOOD_D,
                  (0.0, radians(-1.5), 0.0), bevel=0.018, name="LlindaPortaXavola"))
    #  - dreta: xapa ondulada, pedaç rovellat i planxa esmaltada.
    _corrugated_sheet(p, (2.76, -2.675, 1.64), (1.0, 0.0, 0.035), (0.0, 0.0, 1.0),
                      2.86, 2.10, waves=14, amp=0.021, sag=0.022, mat=CORR,
                      thickness=0.014, cols=56, rows=4, name="XapaFaçanaDreta")
    _corrugated_sheet(p, (2.30, -2.71, 2.27), (0.94, 0.0, 0.34), (0.0, 0.0, 1.0),
                      1.58, 1.08, waves=8, amp=0.018, sag=0.018, mat=RUST,
                      thickness=0.012, cols=32, rows=3, name="PedaçRovellat")
    _corrugated_sheet(p, (1.05, -2.71, 1.55), (0.0, 0.08, 1.0), (1.0, 0.0, -0.03),
                      1.05, 0.86, waves=7, amp=0.018, sag=0.016, mat=SHEET_FADED,
                      thickness=0.012, cols=28, rows=3, name="PedaçPlanxa")
    for sx, sz in ((1.00, 0.55), (4.12, 0.58), (4.12, 2.66), (1.05, 2.68),
                   (2.76, 2.67)):
        _nail(p, (sx, -2.725, sz), IRON, 0.020, 0.05, (0, 1, 0), "ClauXapaFaçana")
    # Maó vist sota la xapa.
    p.append(rbox((1.46, 0.065, 0.44), (3.05, -2.602, 0.44), BRICK,
                  (0.0, radians(-0.8), 0.0), bevel=0.014, name="MaoVistFaçana"))
    for k in range(4):
        p.append(rbox((0.30, 0.045, 0.12),
                      (2.50 + k * 0.33, -2.645, 0.33 + (k % 2) * 0.16),
                      BRICK if k % 3 else CONC, bevel=0.007, name="MaoSoltFaçana"))
    # Lona verda descolorida a la part alta dreta de la façana.
    def facade_tarp(u, v):
        px = 1.38 + 2.46 * u + 0.025 * sin(v * 5.0 + u * 2.0)
        pz = 2.88 - 1.02 * v - 0.08 * sin(pi * u) * v
        py = -2.745 - 0.055 * sin(pi * u * 3.0 + v * 2.0) * (0.35 + 0.65 * v) \
            - 0.035 * sin(v * 7.0)
        return (px, py, pz)

    cloth_grid(p, 18, 6, facade_tarp, TARP, thickness=0.012, name="LonaFaçana")
    for tx, tz in ((1.42, 2.82), (3.80, 2.80), (2.62, 2.86)):
        _nail(p, (tx, -2.77, tz), IRON, 0.018, 0.045, (0, 1, 0), "ClauLonaFaçana")

    # Paret lateral esquerra (x negativa): xapa clara + taulons i maó.
    _corrugated_sheet(p, (-4.195, -0.02, 1.44), (0.0, -1.0, 0.0), (0.0, 0.0, 1.0),
                      4.95, 2.44, waves=15, amp=0.022, sag=0.024, mat=SHEET_FADED,
                      thickness=0.014, cols=60, rows=4, name="XapaLateralEsq")
    for i in range(4):
        by = -2.30 + i * 1.52
        p.append(rbox((0.08, 0.34, rng.uniform(2.05, 2.58)),
                      (-4.235, by, 0.22 + 1.20),
                      WOOD_B if i % 2 else WOOD,
                      (rng.uniform(-0.02, 0.02), 0.0, rng.uniform(-0.02, 0.02)),
                      bevel=0.012, name="TaulóLateralEsq"))
    p.append(rbox((0.07, 0.60, 0.58), (-4.22, -1.86, 0.47), BRICK,
                  bevel=0.014, name="MaoLateralEsq"))
    _corrugated_sheet(p, (-4.21, -1.78, 1.98), (0.0, 0.98, 0.18), (0.0, 0.0, 1.0),
                      1.55, 1.20, waves=8, amp=0.018, sag=0.02, mat=RUST,
                      thickness=0.012, cols=32, rows=3, name="PedaçRovellatEsq")

    # Paret lateral dreta (davant del cobert).
    _corrugated_sheet(p, (4.205, -1.74, 1.46), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0),
                      1.62, 2.44, waves=6, amp=0.022, sag=0.02, mat=CORR,
                      thickness=0.014, cols=28, rows=3, name="XapaLateralDreta")
    p.append(rbox((0.08, 0.38, 2.38), (4.24, -1.09, 1.39), WOOD_B,
                  (0.0, 0.0, radians(1.5)), bevel=0.012, name="TaulóLateralDreta"))

    # Paret del darrere: xapa gran, taulons i una finestreta tapiada.
    _corrugated_sheet(p, (0.20, 2.605, 1.50), (-1.0, 0.0, 0.0), (0.0, 0.0, 1.0),
                      7.65, 2.36, waves=18, amp=0.022, sag=0.022, mat=CORR,
                      thickness=0.014, cols=68, rows=4, name="XapaDarrere")
    p.append(rbox((1.12, 0.075, 2.42), (-3.55, 2.635, 1.38), WOOD_B,
                  (0.0, radians(1.0), 0.0), bevel=0.012, name="TaulonsDarrereEsq"))
    p.append(rbox((1.20, 0.075, 2.36), (3.50, 2.635, 1.36), WOOD,
                  (0.0, radians(-1.2), 0.0), bevel=0.012, name="TaulonsDarrereDreta"))
    p.append(rbox((1.55, 0.065, 0.46), (2.85, 2.62, 0.44), BRICK,
                  bevel=0.014, name="MaoDarrere"))
    p.append(rbox((0.94, 0.07, 0.84), (1.15, 2.66, 1.96), WOOD_D,
                  bevel=0.012, name="FinestretaDarrere"))
    for k in range(2):
        p.append(rbox((1.06, 0.05, 0.16), (1.15, 2.70, 1.78 + k * 0.32), WOOD,
                      (0.0, radians(8.0 - k * 17.0), 0.0), bevel=0.011,
                      name="TaulóFinestretaDarrere"))
    _corrugated_sheet(p, (-3.35, 2.66, 0.68), (-1.0, 0.0, 0.0), (0.0, 0.0, 1.0),
                      1.35, 0.52, waves=7, amp=0.018, sag=0.02, mat=RUST,
                      thickness=0.012, cols=28, rows=3, name="PedaçRovellatDarrere")

    # Teulada principal: cavallets, xapa ondulada, teules reaprofitades,
    # xemeneia vella i una antena torta.
    ridge = Vector((0.0, 0.10, 3.42))
    eave_f = Vector((0.0, -2.95, 2.70))
    eave_b = Vector((0.0, 2.78, 2.62))
    d_f = eave_f - ridge
    d_b = eave_b - ridge
    len_f = d_f.length
    len_b = d_b.length
    ang_f = atan2(ridge.z - eave_f.z, ridge.y - eave_f.y)
    ang_b = atan2(ridge.z - eave_b.z, eave_b.y - ridge.y)
    mid_f = (ridge + eave_f) * 0.5
    mid_b = (ridge + eave_b) * 0.5
    n_f = d_f.normalized().cross(Vector((1.0, 0.0, 0.0)))
    if n_f.z < 0.0:
        n_f = -n_f
    n_b = d_b.normalized().cross(Vector((1.0, 0.0, 0.0)))
    if n_b.z < 0.0:
        n_b = -n_b
    # Panells de fusta sota la coberta.
    p.append(rbox((9.24, len_f + 0.06, 0.09), mid_f - n_f * 0.055, WOOD_D,
                  (ang_f, 0.0, 0.0), bevel=0.018, name="TegellFustaDavanter"))
    p.append(rbox((9.24, len_b + 0.06, 0.09), mid_b - n_b * 0.055, WOOD_D,
                  (-ang_b, 0.0, 0.0), bevel=0.018, name="TegellFustaDarrere"))
    # Coberta de xapa ondulada a la part dreta del davant.
    for xc, wdt, mat_x, mat_name in (
            (0.12, 2.55, SHEET_FADED, "XapaTeulada1"),
            (2.52, 2.45, CORR, "XapaTeulada2"),
            (4.42, 1.05, SHEET_FADED, "XapaTeulada3")):
        pc, _n, _v = _sheet_roof_point(ridge, eave_f, xc, 0.47, 0.075)
        _corrugated_sheet(p, pc, (1.0, 0.0, 0.0), d_f.normalized(), wdt,
                          len_f * 0.94, waves=max(8, int(wdt * 4.8)), amp=0.024,
                          sag=0.038, mat=mat_x, thickness=0.014, rows=5,
                          name=mat_name)
    # Teules de la casa vella reaprofitades a la part esquerra del davant.
    rng_t = random.Random(918)
    tx0, tx1 = -4.42, -1.42
    cols_t, rows_t = 5, 4
    step_tx = (tx1 - tx0) / cols_t
    s0_t, s1_t = 0.07, 0.93
    step_s = (s1_t - s0_t) / rows_t
    for ci in range(cols_t):
        tx = tx0 + (ci + 0.5) * step_tx
        for ri in range(rows_t):
            if rng_t.random() < 0.18:
                continue
            sa = s0_t + ri * step_s
            sb = min(0.99, sa + step_s * 1.13)
            qa, _na, _va = _sheet_roof_point(ridge, eave_f, tx, sa, 0.115)
            qb, _nb, _vb = _sheet_roof_point(ridge, eave_f, tx, sb, 0.115)
            rot_q = (qb - qa).normalized().to_track_quat("Z", "Y").to_euler()
            p.append(L.cylinder(0.073 + rng_t.uniform(-0.004, 0.004),
                                (qb - qa).length, qa, rot_q, ROOF, 8, 0.0, 30.0,
                                "TeulaReaprofitada"))
    # Coberta del darrere.
    for xc, wdt, mat_x, mat_name in (
            (-3.05, 3.0, CORR, "XapaDarrere1"),
            (0.05, 3.15, SHEET_FADED, "XapaDarrere2"),
            (3.05, 2.85, CORR, "XapaDarrere3")):
        pc, _n, _v = _sheet_roof_point(ridge, eave_b, xc, 0.48, 0.07)
        _corrugated_sheet(p, pc, (1.0, 0.0, 0.0), d_b.normalized(), wdt,
                          len_b * 0.95, waves=max(8, int(wdt * 4.6)), amp=0.022,
                          sag=0.032, mat=mat_x, thickness=0.014, rows=4,
                          name=mat_name)
    pc, _n, _v = _sheet_roof_point(ridge, eave_b, 1.70, 0.75, 0.09)
    _corrugated_sheet(p, pc, (0.94, 0.0, 0.22), d_b.normalized(), 1.55, 1.18,
                      waves=8, amp=0.02, sag=0.022, mat=RUST, thickness=0.012,
                      rows=3, name="PedaçRovellatTeulada")
    # Biga de carener i llistons de fusta que subjecten la xapa.
    p.append(beam((-4.72, 0.08, 3.44), (4.72, 0.14, 3.45), 0.16, 0.15, WOOD_D,
                  0.014, "BigaCarenaXavola"))
    p.append(beam((-4.35, -2.80, 2.80), (4.35, -2.80, 2.80), 0.13, 0.13, WOOD_B,
                  0.012, "RafecDavanterXavola"))
    p.append(beam((0.35, 0.02, 3.55), (0.85, -2.85, 2.86), 0.14, 0.06, WOOD_B,
                  0.01, "LlistóTeulada1"))
    p.append(beam((-0.55, 0.04, 3.56), (-0.15, -2.82, 2.88), 0.14, 0.06, WOOD,
                  0.01, "LlistóTeulada2"))
    p.append(beam((2.95, 0.0, 3.54), (3.25, -2.82, 2.84), 0.13, 0.06, WOOD_D,
                  0.01, "LlistóTeulada3"))
    # Lona tirant sobre la teulada dreta, tibada amb cordes i pedres.
    def roof_tarp(u, v):
        px = 1.92 + 2.58 * u
        ss = 0.30 + 0.71 * v
        base, nn, _dv = _sheet_roof_point(ridge, eave_f, px, ss, 0.135)
        ripple = 0.035 * sin(pi * u * 3.0 + v * 2.3) \
            + 0.022 * sin(v * pi * 4.0 + u * 1.5)
        base = base + nn * ripple
        return (base.x, base.y, base.z)

    cloth_grid(p, 20, 7, roof_tarp, TARP, thickness=0.013, name="LonaTeulada")
    for k in range(3):
        cx = 2.05 + k * 1.05
        base, nn, _dv = _sheet_roof_point(ridge, eave_f, cx, 0.78, 0.20)
        p.append(L.sphere(0.17 + 0.03 * k, tuple(base), CONC,
                          scale=(1.1, 0.9, 0.55), segments=8, rings=5,
                          name="PedraLonaTeulada"))
    # Pneumàtic vell damunt la lona.
    tire_p, tire_n, _dv = _sheet_roof_point(ridge, eave_f, 3.18, 0.56, 0.26)
    p.append(L.torus(0.28, 0.085, tuple(tire_p), (radians(78.0), 0.0, radians(9.0)),
                     DARK, 18, 8, "PneumaticTeulada"))
    # Xemeneia de maó vella, torta, amb un pot trencat.
    add_house_chimney(p, origin=(-2.72, 1.22, 3.07),
                      rot=(radians(-3.0), radians(4.0), 0.0), weathered=True,
                      name_prefix="Xavola")
    # Antena de filferro torta i rovellada (silueta post-apocalíptica).
    p.append(rod((3.55, 0.95, 3.26), (3.72, 0.85, 5.02), 0.028, RUST, 6,
                 "PalAntena"))
    p.append(rod((3.20, 0.90, 4.62), (4.24, 0.80, 4.58), 0.018, RUST, 6,
                 "BarraAntena1"))
    p.append(rod((3.28, 0.88, 4.22), (4.06, 0.81, 4.18), 0.016, RUST, 6,
                 "BarraAntena2"))
    p.append(beam((3.58, 0.95, 3.30), (2.95, 0.55, 3.34), 0.05, 0.05, WOOD_D,
                  0.008, "TirantAntena1"))
    p.append(beam((3.58, 0.95, 3.30), (3.95, 1.42, 3.28), 0.05, 0.05, WOOD_D,
                  0.008, "TirantAntena2"))
    p.append(rod((3.22, 0.90, 4.62), (3.20, 0.92, 4.38), 0.018, RUST, 5,
                 "BaixantAntena1"))
    p.append(rod((4.22, 0.80, 4.58), (4.20, 0.82, 4.34), 0.018, RUST, 5,
                 "BaixantAntena2"))
    # Llauna buida penjant de l'antena.
    p.append(L.cylinder(0.055, 0.13, (3.26, 0.87, 4.27), (radians(12.0), 0.0, 0.0),
                        RUST, 8, 0.008, 35.0, "LlaunaAntena"))

    # -----------------------------------------------------------------------
    #  Porxo davanter (cobert d'entrada)
    # -----------------------------------------------------------------------
    # Tarima de taulons.
    for k in range(6):
        by = -4.25 + k * 0.285
        p.append(rbox((3.22, 0.255, 0.075),
                      (-0.48 + rng.uniform(-0.03, 0.03), by, 0.215 + rng.uniform(-0.012, 0.012)),
                      WOOD_B if k % 2 == 0 else WOOD,
                      (rng.uniform(-0.012, 0.012), 0.0, rng.uniform(-0.01, 0.01)),
                      bevel=0.012, name="TaulóPorxoXavola"))
    for sx in (-1.90, 0.96):
        p.append(rbox((0.14, 1.70, 0.16), (sx, -3.47, 0.12), WOOD_D,
                      bevel=0.014, name="BigóPorxoXavola"))
        p.append(rbox((0.28, 0.28, 0.15), (sx, -4.32, 0.075), CONC,
                      bevel=0.02, name="PedraPostPorxo"))
    p.append(rbox((1.68, 0.46, 0.085), (-0.35, -4.66, 0.042), CONC,
                  bevel=0.02, name="GraóPorxoXavola"))
    p.append(rbox((0.52, 0.34, 0.065), (-1.40, -4.60, 0.033), CONC_D,
                  (0.0, 0.0, radians(9.0)), bevel=0.012, name="GraóTrencatPorxo"))
    # Posts desparellats i biga torta.
    porch_posts = [(-2.02, -4.31, WOOD_D, -0.035), (1.06, -4.29, WOOD_B, 0.045)]
    for px, py, matp, tilt in porch_posts:
        p.append(rbox((0.17, 0.17, 2.18), (px, py, 1.28), matp,
                      (radians(tilt * 18.0), radians(tilt * 14.0), 0.0),
                      bevel=0.018, name="PostPorxoXavola"))
        p.append(L.torus(0.115, 0.026, (px, py, 2.03), (0.0, 0.0, 0.0), ROPE,
                         12, 5, "LligallPostPorxo"))
    p.append(beam((-2.12, -4.31, 2.37), (1.16, -4.29, 2.28), 0.15, 0.16, WOOD_D,
                  0.014, "BigadaPorxoXavola"))
    p.append(beam((-2.02, -4.28, 2.02), (-1.44, -4.27, 2.34), 0.08, 0.08, WOOD_B,
                  0.01, "TornapuntaPorxo1"))
    p.append(beam((1.06, -4.27, 2.00), (0.56, -4.25, 2.30), 0.08, 0.08, WOOD_B,
                  0.01, "TornapuntaPorxo2"))
    p.append(beam((0.96, -3.46, 0.25), (1.01, -4.23, 2.06), 0.075, 0.075, WOOD,
                  0.01, "PuntalPorxoXavola"))
    # Teuladeta del porxo: xapa ondulada, pedaç rovellat i lona.
    p_wall = Vector((0.0, -2.62, 2.85))
    p_front = Vector((0.0, -4.55, 2.24))
    dp = p_front - p_wall
    midp = (p_wall + p_front) * 0.5
    np = dp.normalized().cross(Vector((1.0, 0.0, 0.0)))
    if np.z < 0.0:
        np = -np
    _corrugated_sheet(p, midp + np * 0.095, (1.0, 0.0, 0.0), dp.normalized(),
                      3.55, dp.length + 0.12, waves=14, amp=0.025, sag=0.05,
                      mat=CORR, thickness=0.014, cols=58, rows=5,
                      name="CobertaPorxoXavola")
    _corrugated_sheet(p, p_front + np * 0.118 + Vector((0.75, 0.12, 0.0)),
                      (0.96, 0.0, 0.24), dp.normalized(), 1.65, 1.05, waves=8,
                      amp=0.02, sag=0.025, mat=RUST, thickness=0.012, cols=32,
                      rows=3, name="PedaçRovellatPorxo")
    for rx in (-1.85, -0.42, 1.02):
        p.append(beam((rx, -2.66, 2.82), (rx, -4.46, 2.30), 0.085, 0.10, WOOD_D,
                      0.01, "CaballetPorxoXavola"))
    p.append(rbox((3.62, 0.075, 0.18), (-0.45, -4.48, 2.31), WOOD_D,
                  (radians(4.0), 0.0, radians(-1.0)), bevel=0.012,
                  name="FaldóPorxoXavola"))

    def porch_tarp(u, v):
        px = -2.20 + 1.12 * u
        base, nn, _dv = _sheet_roof_point(p_wall, p_front, 0.0, 0.20 + 0.78 * v, 0.15)
        base = Vector((px, base.y, base.z))
        # no fem servir x de roof point perquè el porxo és més estret
        base.y = p_wall.y + dp.y * (0.18 + 0.82 * v)
        base.z = p_wall.z + dp.z * (0.18 + 0.82 * v) + 0.13
        base += nn * (0.03 * sin(pi * u * 3.0 + v * 2.0))
        return (base.x, base.y, base.z)

    cloth_grid(p, 12, 5, porch_tarp, TARP, thickness=0.012, name="LonaPorxo")
    # Fanal penjat.
    p.append(rod((0.28, -4.10, 2.33), (0.28, -4.10, 2.10), 0.014, IRON, 5,
                 "CadenaFanalXavola"))
    p.append(rbox((0.17, 0.17, 0.045), (0.28, -4.10, 2.08), IRON, bevel=0.01,
                  name="TapaFanalXavola"))
    p.append(rbox((0.115, 0.115, 0.20), (0.28, -4.10, 1.96), LAMP, bevel=0.012,
                  name="VidreFanalXavola"))
    p.append(rbox((0.17, 0.17, 0.035), (0.28, -4.10, 1.85), IRON, bevel=0.008,
                  name="BaseFanalXavola"))
    # Estris del porxo: caixa, galleda i un tamboret fluix.
    p.append(rbox((0.54, 0.40, 0.34), (-1.34, -2.88, 0.44), WOOD,
                  (0.0, 0.0, radians(-7.0)), bevel=0.02, name="CaixaPorxoXavola"))
    for k in range(2):
        p.append(rbox((0.56, 0.025, 0.06), (-1.34, -3.09, 0.36 + k * 0.14),
                      WOOD_D, bevel=0.006, name="LlistaCaixaPorxo"))
    p.append(L.lathe([(0.12, 0.0), (0.16, 0.03), (0.17, 0.26), (0.155, 0.28)],
                     STEEL, 12, (-1.82, -2.78, 0.25),
                     (0, 0, 0), 38.0, "GalledaPorxo"))
    p.append(rbox((0.42, 0.42, 0.05), (0.62, -2.96, 0.46), WOOD_B,
                  (0.0, 0.0, radians(5.0)), bevel=0.012, name="TamboretPorxo"))
    for sx, sy in ((0.46, -3.11), (0.78, -3.11), (0.46, -2.81), (0.78, -2.81)):
        p.append(rbox((0.055, 0.055, 0.34), (sx, sy, 0.30), WOOD_D,
                      (radians(rng.uniform(-5, 5)), radians(rng.uniform(-5, 5)), 0.0),
                      bevel=0.008, name="CamaTamboret"))

    # -----------------------------------------------------------------------
    #  Cobert lateral (magatzem obert a la dreta, +X local)
    # -----------------------------------------------------------------------
    shed_x0, shed_x1 = 4.20, 6.10
    shed_y0, shed_y1 = -0.95, 2.42
    shed_wall_top = Vector((shed_x0, (shed_y0 + shed_y1) * 0.5, 2.43))
    shed_edge_top = Vector((shed_x1, (shed_y0 + shed_y1) * 0.5, 1.94))
    ds = shed_edge_top - shed_wall_top
    ns = ds.normalized().cross(Vector((0.0, 1.0, 0.0)))
    if ns.z < 0.0:
        ns = -ns
    _corrugated_sheet(p, (shed_wall_top + shed_edge_top) * 0.5 + ns * 0.10,
                      (0.0, 1.0, 0.0), ds.normalized(), shed_y1 - shed_y0 + 0.16,
                      ds.length + 0.13, waves=15, amp=0.023, sag=0.04,
                      mat=CORR, thickness=0.014, cols=58, rows=4,
                      name="CobertaCobertLateral")
    _corrugated_sheet(p, (shed_wall_top + shed_edge_top) * 0.5 + ns * 0.125
                      + Vector((0.35, -0.85, 0.0)), (0.0, 0.97, -0.24),
                      ds.normalized(), 1.55, 1.10, waves=8, amp=0.02, sag=0.02,
                      mat=RUST, thickness=0.012, cols=30, rows=3,
                      name="PedaçCobertLateral")
    for sy in (-0.78, 0.74, 2.24):
        p.append(beam((shed_x0 + 0.02, sy, 2.42), (shed_x1 + 0.04, sy, 1.94),
                      0.085, 0.10, WOOD_D, 0.01, "CaballetCobertLateral"))
        p.append(rbox((0.16, 0.16, 1.92), (shed_x1 - 0.08, sy, 1.04),
                      WOOD_B if sy < 1.0 else WOOD,
                      (radians(rng.uniform(-2, 2)), radians(rng.uniform(-2, 2)), 0.0),
                      bevel=0.016, name="PostCobertLateral"))
        p.append(rbox((0.28, 0.28, 0.14), (shed_x1 - 0.08, sy, 0.07), CONC,
                      bevel=0.018, name="PedraPostCobertLateral"))
    p.append(rbox((0.09, shed_y1 - shed_y0, 2.18), (shed_x1 - 0.02, 0.75, 1.33),
                  WOOD_B, (0.0, 0.0, radians(-1.0)), bevel=0.014,
                  name="ParetCobertLateral"))
    p.append(beam((shed_x0 + 0.02, shed_y0 + 0.05, 2.38), (shed_x1, shed_y0 + 0.05, 1.96),
                  0.16, 0.17, WOOD_D, 0.014, "FrontissaCobertLateral"))
    p.append(beam((shed_x0 + 0.04, shed_y0 + 0.12, 2.00), (shed_x1 - 0.12, shed_y0 + 0.12, 1.97),
                  0.075, 0.08, WOOD_B, 0.01, "TravesserCobertLateral"))
    # Pila de llenya, barril, caixes i eina dins el cobert.
    for row in range(4):
        for k in range(5 - (row // 2)):
            lx = 4.55 + k * 0.20 + (0.08 if row % 2 else 0.0)
            lz = 0.22 + row * 0.155
            _log(p, (lx, 1.30 + rng.uniform(-0.10, 0.10), lz),
                 (lx + rng.uniform(-0.03, 0.03), 1.92 + rng.uniform(-0.08, 0.08), lz),
                 0.082, WOOD_B if (k + row) % 2 == 0 else WOOD, "LlenyaCobert")
    p.append(L.lathe([(0.24, 0.0), (0.295, 0.10), (0.305, 0.50), (0.285, 0.75),
                      (0.245, 0.80)], WOOD_B, 16, (5.62, -0.52, 0.13),
                     (0, 0, 0), 38.0, "BarrilCobertXavola"))
    for bz in (0.35, 0.70):
        p.append(L.torus(0.312, 0.025, (5.62, -0.52, 0.13 + bz), (0, 0, 0), RUST,
                         18, 6, "CèrcolBarrilCobert"))
    p.append(rbox((0.66, 0.52, 0.46), (4.78, 0.48, 0.40), WOOD,
                  (0.0, 0.0, radians(8.0)), bevel=0.026, name="CaixaCobertXavola"))
    p.append(rbox((0.68, 0.035, 0.07), (4.78, 0.22, 0.30), WOOD_D,
                  bevel=0.008, name="LlistaCaixaCobert"))
    p.append(rbox((0.68, 0.035, 0.07), (4.78, 0.22, 0.50), WOOD_D,
                  bevel=0.008, name="LlistaCaixaCobert2"))
    p.append(rod((4.28, -0.55, 0.34), (4.29, -0.55, 1.43), 0.026, WOOD_B, 6,
                 "MànecAixadaCobert"))
    p.append(rbox((0.20, 0.03, 0.25), (4.29, -0.55, 1.55), STEEL,
                  (radians(-10.0), 0.0, 0.0), bevel=0.01, name="FullaAixadaCobert"))
    p.append(L.torus(0.20, 0.018, (4.30, 0.45, 1.62), (radians(90.0), 0.0, 0.0),
                     ROPE, 16, 5, "RotlloCordaCobert"))

    # Estris vora la façana (fora del porxo): pneumàtic i bidó.
    p.append(L.torus(0.28, 0.095, (-3.45, -2.86, 0.16), (radians(8.0), 0.0, 0.0),
                     DARK, 18, 8, "PneumaticVellFaçana"))
    p.append(L.torus(0.17, 0.08, (-3.45, -2.86, 0.16), (radians(8.0), 0.0, 0.0),
                     DARK, 16, 7, "PneumaticVellFaçana2"))


def ra_ranch_shack():
    p = []
    rng = random.Random(741)
    _lay_house_core(p, rng)
    return finish_ground(p, "RA_RanchShack", center_xy=False)
