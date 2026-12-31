"""M-Zero, La Monumental: la plaça de toros neomudèjar, palau i arena del Gran Matador.

**Com es tanca la plaça.** És un polígon de 48 costats (7,5° cadascun) amb el centre de l'arena a 27 m de
l'origen de cada peça, cap a +Y. `MZ_PlazaGradas` ocupa 22,5° i `MZ_PlazaFachada` 45°: una façana i
catorze trams de grades fan el cercle sencer. Per posar el tram `i`: gireu la peça i·22,5° al voltant
del centre. Radi de fora 27 m; radi de l'arena, on comença el callejón, 14,4 m.
"""
from mz_parts import *  # noqa: F401,F403
from mz_parts import CORNICE, STRING, L, P

R, SEG, WALL_H = 27.0, 7.5, 10.8
IRONW = "MAT_KcIronGreen"


def spot(r, deg, z=None):
    """Punt a radi `r` i `deg` graus del davant, amb el centre a (0, 27)."""
    a = radians(deg)
    p = (r * sin(a), R - r * cos(a))
    return p if z is None else (*p, z)


def circum(r):
    """Radi dels vèrtexs perquè el mig del costat quedi a `r`."""
    return r / cos(radians(SEG / 2))


def horseshoe(face, u, z, w, h, o, depth, mat, back=DARK, band=PALE, bw=0.14, n=12, inner=None, spring=None, door=None):
    """Arc de ferradura cec o amb fons dins d'un forat ja fet; ressegueix la corba amb una rosca."""
    inner = inner or w - 0.10 - (w * 0.06)
    zs = z + h - (inner / 2 * 1.12 * 1.444) - 0.05 if spring is None else spring
    curve = arch_panel(face, u, z, w, h, zs, "ferradura", o - depth, o - 0.004, mat, inner=inner, n=n)
    if back:
        f(face, u, o - depth + 0.03, z + h / 2, w + 0.04, 0.05, h + 0.04, back, 0.0)
    if band:
        arch_band(face, curve, o, bw, 0.05, band)
    return curve


def ring_facade(w, seed=0, door=False, h=WALL_H, patch_=False):
    """Un costat de la façana (cara 's' local): sòcol de granit, tres pisos d'arcs de ferradura i ràfec de totxo."""
    e, t = w / 2, 0.55
    low = rect_hole(0, 0 if door else 0.9, 2.3, 3.05 if door else 2.2)
    mids = [rect_hole(s * 0.82, 4.75, 1.16, 2.0) for s in (-1, 1)]
    tops = [rect_hole((i - 1) * 0.98, 8.15, 0.78, 1.45) for i in range(3)]
    add(wall("s", -e, e, 0, h, -t, 0, BRICK, [low] + mids + tops, None, 0.0))
    horseshoe("s", 0, 0 if door else 0.9, 2.3, low[3], 0, t, BRICK, None if door else SOOTY, PALE, 0.22, 14, inner=1.86 if door else 1.9)
    for i, m in enumerate(mids):
        horseshoe("s", m[0], 4.75, 1.16, 2.0, 0, t, BRICK, (GLASS, DARK)[(i + seed) % 2], PALE, 0.11, 8)
    for m in tops:
        horseshoe("s", m[0], 8.15, 0.78, 1.45, 0, t, BRICK, DARK, None, n=8)
    if patch_:
        with group((mids[0][0], -0.03, 5.6), (0.05, 0.10, 0)):
            scrap(1.5, 1.5, (0, 0, 0), SHEET, seed=seed)
    # Columneta del mig de la finestra geminada, capitell i ampit
    turn([(0, 0), (0.11, 0), (0.11, 0.08), (0.07, 0.14), (0.065, 1.05), (0.12, 1.22), (0.12, 1.30), (0, 1.30)], PALE, (0, -0.04, 4.78), segs=8)
    f("s", 0, 0.05, 4.66, 3.0, 0.24, 0.15, PALE, 0.02)
    for s in (-1, 1):
        f("s", s * 0.98, 0.035, 0.95, 1.3 if not door else 0.98 + 0.0, 0.10, 0.12, GRANITE, 0.0) if door else None
        f("s", s * (e - 0.13), 0.06, h / 2 - 0.2, 0.26, 0.16, h - 0.4, BRICK, 0.0)
        f("s", s * (0.93 + (e - 0.93) / 2 + (0.02 if door else 0)), 0.05, 0.43, e - 0.95, 0.14, 0.86, GRANITE, 0.012)
    if not door:
        f("s", 0, 0.045, 0.43, 1.92, 0.13, 0.86, GRANITE, 0.012)
    # Fris de rajola, faixes i ràfec d'esquena de totxo
    f("s", 0, 0.01, 4.12, w - 0.52, 0.03, 0.52, TILE_AZ, 0.0)
    f("s", 0, 0.01, 7.52, w - 0.52, 0.03, 0.40, "MAT_KcNasridStar", 0.0)
    boxes("s", [(0, 0.03, z, w - 0.5, 0.14, 0.09) for z in (3.80, 4.44, 7.26, 7.78)], PALE)
    dentils("s", -e, e, 0, 10.02, BRICK, 0.17, 0.17, 0.17, 0.12)
    dentils("s", -e, e, 0.10, 10.24, BRICK, 0.17, 0.17, 0.17, 0.12)
    f("s", 0, 0.10, 10.42, w, 0.42, 0.18, BRICK, 0.0)
    f("s", 0, 0.12, 10.56, w, 0.50, 0.10, PALE, 0.0)


@asset("MZ_PlazaGradas", "Plaça de toros neomudèjar, tram de grades", "edifici", "madrid", budget=22000)
def plaza_gradas():
    """Tram de 22,5° (radi de fora 27 m, el centre de l'arena a y = +27): façana, túnel de pas, onze files i galeria coberta."""
    half = 11.25
    rc = circum(R)
    # Façana de tres costats; el del mig porta el túnel
    for k in (-1, 0, 1):
        with on(spot(rc, (k - 0.5) * SEG), spot(rc, (k + 0.5) * SEG)) as w:
            ring_facade(w.len, k + 1, k == 0, patch_=k == 1)
            almenas("s", -w.len / 2, w.len / 2, 0.10, 10.60)
            if k:
                w.solid((w.len, 0.6, WALL_H), (0, 0.3, WALL_H / 2))
            else:
                w.solid((w.len, 0.6, WALL_H - 2.7), (0, 0.3, (WALL_H + 2.7) / 2))
                for s in (-1, 1):
                    w.solid(((w.len - 1.8) / 2, 0.6, 2.7), (s * (w.len + 1.8) / 4, 0.3, 1.35))
    # Graderia: perfil (radi, z); el túnel la talla per sota de la fila cinc
    n, r0, z0, dr, dz, tw, th = 11, 15.2, 1.35, 0.72, 0.42, 0.95, 2.65
    top = [(r0, z0)]
    for i in range(n):
        top += [(r0 + dr * (i + 1), z0 + dz * i), (r0 + dr * (i + 1), z0 + dz * (i + 1))]
    zt, back = z0 + dz * n, 26.45
    top += [(back, zt)]
    cut_i = next(i for i in range(n) if z0 + dz * i > th + 0.3)
    rc_ = r0 + dr * cut_i

    def edge_ring(prof, x):
        return [(x, R - (max(r * r - x * x, 0)) ** 0.5, z) for r, z in prof]

    def arc_ring(prof, deg):
        return [spot(r, deg, z) for r, z in prof]
    for s in (-1, 1):
        prof = [(r0, 0.0)] + top + [(back, 0.0)]
        rings = [edge_ring(prof, s * tw)] + [arc_ring(prof, s * d) for d in (5.6, 8.4, half)]
        L._shade(add(loft(rings, "Grades", CEMENT)), 25.0)
    mid = [(rc_, th)] + [(r, z) for r, z in top if r > rc_ + 1e-4 or (abs(r - rc_) < 1e-4 and z > th)] + [(back, th)]
    L._shade(add(loft([edge_ring(mid, x) for x in (-tw - 0.01, tw + 0.01)], "Pont", CEMENT)), 25.0)
    # Seients de granit i escala del mig
    for i in range(n):
        z = z0 + dz * (i + 1) if i < n else zt
        r1 = r0 + dr * (i + 1)
        seat = [(r1 - 0.05, z - 0.07), (r1 - 0.05, z + 0.015), (r1 + 0.42, z + 0.015), (r1 + 0.42, z - 0.07)]
        for s in (-1, 1):
            rings = [edge_ring(seat, s * (tw + 0.02))] + [arc_ring(seat, s * d) for d in (5.6, 8.4, half - 0.12)]
            L._shade(add(loft(rings, "Seient", GRANITE)), 25.0)
        if i >= cut_i:
            step = [(r1 - 0.37, z - 0.45), (r1 - 0.37, z - 0.20), (r1 + 0.02, z - 0.20), (r1 + 0.02, z - 0.45)]
            L._shade(add(loft([edge_ring(step, x) for x in (-0.55, 0.55)], "Grao", PALE)), 25.0)
    # Boca del túnel: brancals, llinda, parets i volta
    for s in (-1, 1):
        f("s", s * (tw + 0.10), -(R - r0) + 0.02, 0.66, 0.34, 0.34, 1.34, GRANITE, 0.02)
        bars([[(s * (tw + 0.10), R - r0 + 0.1, 1.33), (s * (tw + 0.10), R - r0 + 0.1, 2.25), (s * (tw + 0.10), R - rc_ - 0.1, z0 + dz * cut_i + 1.0), (s * (tw + 0.10), R - rc_ - 0.1, z0 + dz * (cut_i - 1))]], 0.05, IRONW, caps=True)
    y_cut = R - rc_
    f("s", 0, -y_cut, th + 0.18, 2 * tw + 0.5, 0.30, 0.42, GRANITE, 0.02)
    bars([[(-tw - 0.1, y_cut - 0.1, z0 + dz * cut_i + 1.0), (tw + 0.1, y_cut - 0.1, z0 + dz * cut_i + 1.0)]], 0.05, IRONW, caps=True)
    add(wall("s", -tw, tw, th - 0.55, th + 0.02, -y_cut + 0.10, -0.60, SOOTY, (), None, 0.0))
    for s in (-1, 1):
        f("s", s * (tw - 0.005), -(y_cut + 0.5) / 2, 0.55, 0.05, y_cut - 0.7, 1.1, "MAT_KcTileGreen", 0.0)
    f("s", 0, -(R - r0 + 0.5) / 2 + 0.2, 0.012, 2 * tw - 0.02, R - r0 - 0.6, 0.03, SAND, 0.0)
    cyl(0.05, 0.12, (0, 4.2, th - 0.60), WARM, segs=8)
    anchor("light", (0, 4.2, th - 0.8))
    anchor("door", (0, 0, 0), 0, 1.8, 2.4)
    # Marca de la Horda i números de tendit
    with on(spot(r0, 11.0), spot(r0, 5.0)) as w:
        f("s", 0, 0.03, 0.78, 1.45, 0.20, 0.46, PALE, 0.012)
        text("TENDIDO", (0, -0.135, 0.68), 0.22, RED, 0.03, res=1)
    with on(spot(r0, -5.0), spot(r0, -11.0)) as w:
        bull_mark("s", 0, 0.03, 0.66, 0.85, RED, 0.012, 0.12)
    # Galeria coberta: columnes de ferro, arcs de totxo i teulada cap a dins
    rg, zc, za = 23.75, zt + 2.05, zt + 3.35
    degs = [-half + 2 * half * i / 4 for i in range(5)]
    for i, d in enumerate(degs):
        if i in (0, 4):
            x, y = spot(rg, d - 0.35 * (1 if i else -1))
        else:
            x, y = spot(rg, d)
        turn([(0, 0), (0.15, 0), (0.15, 0.10), (0.08, 0.20), (0.065, 1.55), (0.10, 1.62), (0.07, 1.70), (0.17, 1.98), (0.17, 2.10), (0, 2.10)], IRONW, (x, y, zt - 0.02), segs=9, angle=40)
        solid((0.2, 0.2, 2.1), (x, y, zt + 1.05))
    cr = rg / cos(radians(half / 4))
    for a, b in zip(degs, degs[1:]):
        with on(spot(rg + 0.02, b), spot(rg + 0.02, a)) as w:
            hole = rect_hole(0, zc - 0.02, w.len - 0.28, 1.30)
            add(wall("s", -w.len / 2, w.len / 2, zc - 0.02, za + 0.35, -0.18, 0.12, BRICK, [hole], None, 0.0))
            curve = arch_panel("s", 0, zc - 0.02, w.len - 0.28, 1.30, zc + 0.02, "mig", -0.175, 0.115, BRICK, inner=w.len - 0.42, n=12)
            arch_band("s", curve, 0.12, 0.13, 0.05, PALE)
            f("s", 0, 0.13, za + 0.20, w.len - 0.02, 0.05, 0.16, TILE_AZ, 0.0)
            for t in (0.98, 0.52):
                add(bar3((-w.len / 2, 0, zt + t), (w.len / 2, 0, zt + t), 0.05, 0.05, IRONW, 0.0))
            boxes("s", [(-w.len / 2 + w.len * (i + 0.5) / 9, 0, zt + 0.5, 0.022, 0.022, 0.94) for i in range(9)], IRONW)
            w.solid((w.len, 0.15, 1.1), (0, 0, zt + 0.55))
    for a, b in ((-half, 0.0), (0.0, half)):
        eave0, eave1 = spot(rg - 0.55, b, za + 0.22), spot(rg - 0.55, a, za + 0.22)
        tiles(P, eave0, eave1, spot(26.75, b, WALL_H - 0.30), spot(26.75, a, WALL_H - 0.30), 4, 0.0, rafters=False)
    lining = [(26.28, zt - 0.02), (26.28, WALL_H - 0.45), (26.40, WALL_H - 0.45), (26.40, zt - 0.02)]
    add(loft([arc_ring(lining, d) for d in (-half, -5.6, 0, 5.6, half)], "Folre", BRICK))
    bench = [(24.9, zt - 0.02), (24.9, zt + 0.42), (back, zt + 0.42), (back, zt - 0.02)]
    L._shade(add(loft([arc_ring(bench, d) for d in (-half, -5.6, 0, 5.6, half)], "Banc", GRANITE)), 25.0)
    # Desgast i ocupació: xapa a la teulada, un capot a la barana
    x, y = spot(24.6, 6.5)
    with group((x, y, za + 0.75), (-0.264, 0, radians(6.5))):
        scrap(2.3, 1.7, (0, 0, 0), TIN, (pi / 2, 0, 0), 5, 0.05)
    with on(spot(rg, -2.0), spot(rg, -8.0)) as w:
        hang([(-1.05, -0.05, zt + 1.02), (0, -0.09, zt + 1.0), (1.05, -0.05, zt + 1.02)], 1.35, CAPOTE, folds=5, deep=0.06, seed=2)
    # Col·lisions de les files, per sectors
    for i in range(n + 1):
        ra, rb = r0 + dr * i, (r0 + dr * (i + 1) if i < n else back)
        z = z0 + dz * i
        if i < cut_i:
            for s in (-1, 1):
                a0, a1 = degrees(atan2(tw, ra)), half
                m = (a0 + a1) / 2 * s
                with on(spot((ra + rb) / 2, m - (a1 - a0) / 2), spot((ra + rb) / 2, m + (a1 - a0) / 2)) as w:
                    w.solid((w.len, rb - ra + 0.02, z), (0, 0, z / 2))
        else:
            for s in (-1, 1):
                with on(spot((ra + rb) / 2, s * half / 2 - half / 2), spot((ra + rb) / 2, s * half / 2 + half / 2)) as w:
                    w.solid((w.len, rb - ra + 0.02, z - th), (0, 0, (z + th) / 2))
    for s in (-1, 1):
        solid((2.4, 4.2, th), (s * 2.18, 2.8, th / 2))
    for k in (-1, 1):
        x, y = spot(18.5, k * 7)
        anchor("npc", (x, y, z0 + dz * 4))


@asset("MZ_PlazaFachada", "Plaça de toros neomudèjar, porta gran", "edifici", "madrid", budget=26000)
def plaza_fachada():
    """Porta gran de 45° (el centre de l'arena a y = +27): cos amb arc de ferradura gegant, dues torres hexagonals i un costat de façana per banda."""
    W, F, B, H = 4.35, 1.5, 6.4, 12.6
    rc = circum(R)
    # Costats de façana amb cos al darrere
    for s in (-1, 1):
        a, b = (15.0, 22.5) if s > 0 else (-22.5, -15.0)
        with on(spot(rc, a), spot(rc, b)) as w:
            ring_facade(w.len, 1 + s, patch_=s > 0)
            almenas("s", -w.len / 2, w.len / 2, 0.10, 10.60)
            w.solid((w.len, 3.4, WALL_H), (0, 1.7, WALL_H / 2))
        inner = [spot(rc - 0.5, a), spot(rc - 0.5, b), spot(rc - 3.6, b), spot(rc - 3.6, a)]
        prism(inner, 0, WALL_H - 0.4, BRICK)
        prism(grow(inner, -0.02), WALL_H - 0.5, WALL_H - 0.32, ASPHALT)
        with on(spot(rc - 3.6, b), spot(rc - 3.6, a)) as w:
            for z, hh in ((0.0, 2.7), (4.6, 2.2)):
                f("s", 0, 0.0, z + hh / 2, 1.9, 0.10, hh, DARK, 0.0)
                c = [(1.0 * u, z + hh * 0.62 + v) for u, v in arc_curve("ferradura", 1.7, 10)]
                arch_band("s", c, 0.03, 0.20, 0.08, PALE, feet=hh * 0.62 - 0.02)
            f("s", 0, 0.03, WALL_H - 0.55, w.len, 0.16, 0.20, PALE, 0.0)
            f("s", 0, 0.03, 4.0, w.len, 0.12, 0.12, PALE, 0.0)
    # Cos central: arc gegant davant i darrere
    big = rect_hole(0, 0, 6.3, 9.6)
    add(wall("s", -W, W, 0, H, 0.45, F, BRICK, [big], None, 0.0))
    curve = arch_panel("s", 0, 0, 6.3, 9.6, 5.35, "ferradura", 0.452, F - 0.004, BRICK, inner=5.3, n=18)
    arch_band("s", curve, F, 0.34, 0.09, PALE)
    pts = [(u * 1.13, 5.35 + 1.1 + (z - 5.35 - 1.1) * 1.13) for u, z in curve]
    arch_band("s", pts, F, 0.16, 0.05, TILE_AZ)
    for s in (-1, 1):
        f("s", s * 2.92, F - 0.01, 2.62, 0.52, 0.30, 5.24, GRANITE, 0.02)
        f("s", s * 2.92, F + 0.02, 5.20, 0.70, 0.40, 0.26, PALE, 0.02)
        f("s", s * 3.75, F + 0.03, 0.60, 1.18, 0.20, 1.20, GRANITE, 0.02)
        f("s", s * 3.72, F + 0.012, 9.25, 0.95, 0.04, 0.95, TILE_AZ, 0.0)
        shield("s", s * 3.72, F + 0.02, 9.22, 0.62, PALE)
        solid((1.55, 1.95, 8.6), (s * 3.55, -0.5, 4.3))
    # Teló de dins de l'arc: tres portes, balcó i finestra trigèmina
    gate = rect_hole(0, 0, 2.7, 3.55)
    tri = [rect_hole((i - 1) * 1.36, 4.75, 1.22, 2.55) for i in range(3)]
    add(wall("s", -3.12, 3.12, 0, 9.55, 0.0, 0.46, BRICK, [gate] + tri, None, 0.0))
    c2 = arch_panel("s", 0, 0, 2.7, 3.55, 1.72, "ferradura", 0.004, 0.455, BRICK, inner=2.2, n=16)
    arch_band("s", c2, 0.46, 0.24, 0.07, PALE)
    for t in tri:
        horseshoe("s", t[0], 4.75, 1.22, 2.55, 0.46, 0.44, BRICK, GLASS, PALE, 0.10, 12)
    for s in (-1, 1):
        turn([(0, 0), (0.13, 0), (0.13, 0.09), (0.08, 0.16), (0.075, 1.25), (0.14, 1.42), (0.14, 1.52), (0, 1.52)], PALE, (s * 0.68, -0.50, 4.80), segs=9)
        f("s", s * 2.12, 0.47, 1.45, 0.85, 0.05, 1.9, TILE_AZ, 0.0)
        f("s", s * 2.12, 0.48, 0.30, 1.05, 0.12, 0.60, GRANITE, 0.012)
    f("s", 0, 0.47, 4.10, 5.1, 0.05, 0.42, "MAT_KcNasridStar", 0.0)
    f("s", 0, 0.80, 4.58, 4.9, 0.80, 0.18, PALE, 0.02)
    boxes("s", [((i - 3) * 0.72, 0.75, 4.36, 0.16, 0.60, 0.30) for i in range(7)], PALE)
    bars([[(-2.4, -1.12, 4.67 + t), (2.4, -1.12, 4.67 + t)] for t in (0.08, 1.0)], 0.05, IRONW, caps=True)
    boxes("s", [(-2.4 + 4.8 * i / 18, 1.12, 5.19, 0.02, 0.02, 1.0) for i in range(19)], IRONW)
    for i in range(1, 8):
        a = pi * i / 8
        add(bar3((2.5 * cos(a) * 0.35, -0.49, 7.55 + 0.35 * sin(a)), (2.45 * cos(a), -0.49, 7.0 + 2.2 * sin(a)), 0.10, 0.06, PALE, 0.0))
    # Fulles de la porta gran, obertes cap a dins
    for s in (-1, 1):
        with group((s * 1.10, 0.0, 0), (0, 0, s * 1.35)):
            f("s", -s * 0.54, 0, 1.52, 1.06, 0.08, 3.0, PLANKG, 0.0)
            boxes("s", [(-s * 0.54, 0.05, z, 1.02, 0.03, 0.10) for z in (0.4, 1.5, 2.6)], CAST)
    # Pas fins a l'arena i façana del darrere
    for s in (-1, 1):
        f("s", s * (W - 1.35), -B / 2, 2.1, 2.7, B, 4.2, BRICK, 0.0)
        f("s", s * 1.655, -B / 2, 0.55, 0.04, B - 0.3, 1.1, "MAT_KcTileGreen", 0.0)
        solid((2.7, B, 4.2), (s * (W - 1.35), B / 2, 2.1))
    prism([(-W, 0.0), (W, 0.0), (W, B), (-W, B)], 4.15, H - 0.35, BRICK)
    f("s", 0, -B / 2 + 0.2, 0.012, 3.3, B + 1.2, 0.03, SAND, 0.0)
    solid((2 * W, B, H - 4.6), (0, B / 2, (H + 4.0) / 2))
    solid((2 * W, 0.6, 4.6), (0, 0.0, 6.4))
    solid((2 * W, 1.95, H - 9.0), (0, -0.5, (H + 9.0) / 2))
    anchor("door", (0, -0.5, 0), 0, 2.2, 3.4)
    # Llotja presidencial a l'esquena, sobre l'arena
    bh = [rect_hole((i - 1) * 2.1, 5.2, 1.7, 3.0) for i in range(3)]
    add(wall("n", -W, W, 4.15, 11.8, B - 0.05, B + 0.40, BRICK, bh, None, 0.0))
    f("n", 0, B + 0.17, 12.2, 2 * W, 0.44, 0.82, BRICK, 0.0)
    boxes("n", [(0, B + 0.42, z, 2 * W, 0.12, 0.10) for z in (8.86, 9.74, 11.8)], PALE)
    for h_ in bh:
        horseshoe("n", h_[0], 5.2, 1.7, 3.0, B + 0.40, 0.44, BRICK, DARK, PALE, 0.13, 14)
    f("n", 0, B + 0.85, 5.02, 6.9, 0.95, 0.20, PALE, 0.02)
    boxes("n", [((i - 3) * 1.05, B + 0.75, 4.76, 0.18, 0.72, 0.34) for i in range(7)], PALE)
    balustrada("n", -3.4, 3.4, B + 1.30, 5.12, 0.95, 0.46, PALE)
    hang([(-1.7, B + 1.36, 6.05), (0, B + 1.40, 6.02), (1.7, B + 1.36, 6.05)], 2.0, CAPOTE, (0, 1, 0), 4, 0.08, 4, 0.10, nv=4)
    f("n", 0, B + 0.41, 9.3, 7.4, 0.04, 0.7, TILE_AZ, 0.0)
    solid((6.9, 1.0, 1.2), (0, B + 0.9, 5.5))
    for s in (-1, 1):
        f("n", s * 3.0, B + 0.20, 2.1, 2.7, 0.40, 4.1, BRICK, 0.0)
        f("n", s * 3.0, B + 0.41, 0.5, 2.7, 0.06, 1.0, GRANITE, 0.0)
    anchor("npc", (0, B + 0.9, 5.13), 180)
    # Costats del cos central: faixes i arcs cecs
    for face in "ew":
        boxes(face, [((2.6 + B) / 2, W + 0.02, z, B - 2.6, 0.14, 0.10) for z in (4.4, 9.72, 10.32)], PALE)
        for y in (3.7, 5.4):
            for z in (0.0, 5.3):
                c = [(y + u, z + 2.2 + v) for u, v in arc_curve("ferradura", 1.0, 10)]
                f(face, y, W + 0.004, z + 1.75, 0.98, 0.02, 2.7, SOOTY, 0.0)
                arch_band(face, c, W, 0.14, 0.07, PALE, feet=1.75)
    # Fris, galeria alta, ràfec i coronament esglaonat
    f("s", 0, F + 0.012, 10.02, 2 * W - 0.1, 0.04, 0.50, "MAT_KcNasridStar", 0.0)
    boxes("s", [(0, F + 0.03, z, 2 * W, 0.16, 0.10) for z in (9.72, 10.32)], PALE)
    for i in range(9):
        c = [((i - 4) * 0.92 + u, 11.30 + v) for u, v in arc_curve("ferradura", 0.52, 8)]
        f("s", (i - 4) * 0.92, F + 0.004, 11.15, 0.50, 0.02, 1.0, DARK, 0.0)
        arch_band("s", c, F, 0.10, 0.07, BRICK if i % 2 else PALE, feet=0.62)
    dentils("s", -W, W, F, 12.10, BRICK, 0.15, 0.15, 0.20, 0.16)
    for face, o in (("s", F), ("n", B + 0.4)):
        f(face, 0, o - 0.1, 12.36, 2 * W + 0.3, 0.75, 0.22, PALE, 0.02)
        for i, (ww, hh) in enumerate(((2 * W, 0.75), (5.6, 0.75), (3.0, 0.7))):
            f(face, 0, o - 0.30, 12.45 + sum((0.75, 0.75, 0.7)[:i]) + hh / 2, ww, 0.5 - 0.02 * i, hh, BRICK, 0.0)
            f(face, 0, o - 0.30, 12.47 + sum((0.75, 0.75, 0.7)[:i + 1]), ww + 0.12, 0.62 - 0.02 * i, 0.09, PALE, 0.0)
        almenas(face, -W, -2.9, o - 0.12, 13.24, 0.7, 0.36)
        almenas(face, 2.9, W, o - 0.12, 13.24, 0.7, 0.36)
        c = [(u, 13.62 + v) for u, v in arc_curve("ferradura", 0.95, 12)]
        f(face, 0, o - 0.04, 13.75, 1.0, 0.03, 1.10, TILE_AZ, 0.0)
        arch_band(face, c, o - 0.05, 0.14, 0.07, PALE, feet=0.40)
    prism([(-W, -0.4), (W, -0.4), (W, B - 0.2), (-W, B - 0.2)], H - 0.4, H - 0.2, ASPHALT)
    # Capot i marca de la Horda al balcó de davant
    hang([(-1.5, -1.30, 5.72), (0, -1.32, 5.70), (1.5, -1.30, 5.72)], 1.95, CAPOTE, folds=4, deep=0.07, seed=9, torn=0.18, nv=4)
    bars([[(-1.6, -1.31, 5.72), (1.6, -1.31, 5.72)]] + [[(u, -1.10, 5.69), (u, -1.33, 5.73)] for u in (-1.2, 0, 1.2)], 0.035, CAST, caps=True)
    bull_mark("s", 0, F - 0.03, 14.98 - 0.35, 0.95, RED, 0.02)
    for s in (-1, 1):
        fire_bowl(s * 4.0, -2.75, 0.55, 0.34, 0.6, 3 + s)
        turn([(0, 0), (0.34, 0), (0.30, 0.10), (0.22, 0.55), (0, 0.60)], GRANITE, (s * 4.0, -2.75, 0), segs=8)
        solid((0.6, 0.6, 1.0), (s * 4.0, -2.75, 0.5))
        _torre(s * 5.95, -0.35, s > 0)


def _torre(x, y, broken):
    """Torre hexagonal: fust amb plafons, campanar d'arcs i torreta amb coberta; la dreta ha perdut la torreta."""
    r = 1.78
    hexa = ngon(x, y, r, 6, pi / 6 + pi / 6)
    prism(grow(hexa, 0.10), 0, 1.25, GRANITE)
    prism(hexa, 1.2, 11.3, BRICK)
    prism(grow(hexa, 0.12), 11.2, 11.45, PALE)
    prism(grow(hexa, -0.62), 11.4, 15.3, DARK)
    facing = {0: 1, 1: 1, 2: 1, 3: 1, 4: 1, 5: 1}
    for i, (a, b) in enumerate(edges(hexa)):
        with on(a, b) as w:
            e = w.len / 2
            boxes("s", [(s * (e - 0.14), 0.02, 6.2, 0.26, 0.12, 9.9) for s in (-1, 1)], BRICK)
            boxes("s", [(0, 0.03, z, w.len, 0.13, 0.12) for z in (4.35, 7.95)], PALE)
            if facing[i]:
                f("s", 0, 0.012, 9.2, 0.95, 0.04, 1.3, TILE_AZ, 0.0)
                f("s", 0, 0.012, 6.1, 0.30, 0.03, 1.7, DARK, 0.0)
                f("s", 0, 0.04, 5.18, 0.5, 0.12, 0.10, PALE, 0.0)
                f("s", 0, 0.012, 2.9, 0.95, 0.04, 1.6, SOOTY, 0.0)
            # Campanar
            hole = rect_hole(0, 11.45, 1.22, 2.75)
            add(wall("s", -e, e, 11.42, 15.35, -0.42, 0, BRICK, [hole], None, 0.0))
            curve = arch_panel("s", 0, 11.45, 1.22, 2.75, 12.95, "ferradura", -0.415, -0.004, BRICK, inner=0.98, n=8)
            arch_band("s", curve, 0, 0.12, 0.05, PALE)
            f("s", 0, 0.012, 14.62, 1.30, 0.03, 0.42, TILE_AZ, 0.0)
            boxes("s", [(0, 0.0, 11.95, 1.1, 0.05, 0.06)] + [((k - 1.5) * 0.24, 0.0, 11.7, 0.03, 0.03, 0.5) for k in range(4)], IRONW)
            dentils("s", -e, e, 0, 15.12, BRICK, 0.17, 0.17, 0.18, 0.12)
            almenas("s", -e, e, 0.10, 15.58, 0.62, 0.34, 0.30)
    prism(grow(hexa, 0.20), 15.33, 15.60, PALE)
    solid((3.1, 3.1, 15.6), (x, y, 7.8))
    small = ngon(x, y, 0.98, 6, pi / 3)
    if broken:
        # Torreta caiguda: queda l'arrencada i la Horda hi ha plantat un lloc de guaita
        for i, (a, b) in enumerate(edges(small)):
            with on(a, b) as w:
                fn, marks = jag(i + 3, 0.1, 1.0, -w.len / 2, w.len / 2, 0.24)
                add(wall("s", -w.len / 2, w.len / 2, 15.55, 15.95, -0.22, 0, BRICK, (), fn, 0.0, marks))
        for sx in (-1, 1):
            for sy in (-1, 1):
                add(bar3((x + sx * 0.62, y + sy * 0.62, 15.5), (x + sx * 0.70, y + sy * 0.70, 18.6 - 0.2 * sy), 0.10, 0.10, PLANKG, 0.0))
        plank_deck(x - 1.0, x + 1.0, y - 1.0, y + 1.0, 17.0, 6, PLANKG, 3, collide=False)
        for q, rot in ((-1, 0), (1, pi)):
            scrap(2.1, 0.95, (x, y + q * 0.80, 17.45), SHEET, (0.05 * q, 0.03, rot), 4 + q)
        with group((x, y, 18.70), (-0.14, 0.03, 0)):
            corrugated(2.5, 2.4, (0, 0, 0), TIN, (pi / 2, 0, 0), 0.16, 0.02, bend=0.05, seed=3)
        anchor("npc", (x, y, 17.0))
        return
    prism(small, 15.5, 16.0, GRANITE)
    prism(grow(small, -0.32), 15.9, 17.9, DARK)
    for a, b in edges(small):
        with on(a, b) as w:
            e = w.len / 2
            add(wall("s", -e, e, 15.95, 18.1, -0.2, 0, BRICK, [rect_hole(0, 16.05, 0.62, 1.55)], None, 0.0))
            arch_panel("s", 0, 16.05, 0.62, 1.55, 16.92, "ferradura", -0.195, -0.004, BRICK, inner=0.48, n=8)
    prism(grow(small, 0.16), 18.05, 18.22, PALE)
    L._shade(add(loft([[(*p, 18.2) for p in grow(small, 0.22)], [(*p, 18.75) for p in grow(small, -0.18)], [(x + (p[0] - x) * 0.05, y + (p[1] - y) * 0.05, 20.2) for p in small]], "Punxa", "MAT_KcScaleGreen")), 25.0)
    turn([(0, 0), (0.12, 0.06), (0.03, 0.22), (0.10, 0.34), (0.02, 0.48), (0.012, 1.0), (0, 1.0)], "MAT_KcGoldDirty", (x, y, 20.1), segs=8)


def _volta(kind, w, zs, y0, y1, t, mat, n=18):
    """Volta seguida entre `y0` i `y1`: `t` és el gruix; torna la corba."""
    curve = [(u, zs + z) for u, z in arc_curve(kind, w, n)]
    arch_band("s", curve, -y1 + 0.03, t, y1 - y0 - 0.03, mat)
    return curve


@asset("MZ_SalaTrono", "Sala del tron sota les grades, mòdul de volta", "interior", "madrid", budget=14000)
def sala_trono():
    """Tram de 4 m de llarg (en Y) i 8 m de llum (en X), 5,1 m d'alt; s'encadena per davant i per darrere, i el costat dret dona al passadís."""
    w, zs, t = 8.0, 2.7, 0.45
    door = rect_hole(0, 0, 1.7, 2.62)
    slots = [rect_hole(u, 1.55, 0.85, 1.05) for u in (-1.15, 1.15)]
    add(wall("w", -2, 2, 0, zs + 0.02, w / 2, w / 2 + t, BRICK, slots, None, 0.0))
    add(wall("e", -2, 2, 0, zs + 0.02, w / 2, w / 2 + t, BRICK, [door], None, 0.0))
    curve = _volta("carpanell", w, zs, -2, 2, 0.30, SOOTY, 22)
    # Arc toral de maó clar a l'arrencada del mòdul i nervis de dovelles
    for y, k in ((-1.62, 0.0), (1.62, 0.0)):
        arch_band("s", [(u * 0.955, zs + (z - zs) * 0.93) for u, z in curve], -y - 0.24, 0.42, 0.48, BRICK)
        for s in (-1, 1):
            f("s", s * (w / 2 - 0.13), -y, zs / 2, 0.40, 0.54, zs, BRICK, 0.0)
            f("s", s * (w / 2 - 0.15), -y, 0.30, 0.50, 0.66, 0.60, GRANITE, 0.02)
            f("s", s * (w / 2 - 0.17), -y, zs - 0.05, 0.54, 0.70, 0.20, PALE, 0.02)
    # Sòcol de rajola, motllura i llums de les espitlleres
    for face, spans in (("w", [(-1.32, 1.32)]), ("e", [(-1.32, -0.95), (0.95, 1.32)])):
        for a, b in spans:
            f(face, (a + b) / 2, w / 2 - 0.012, 0.62, b - a, 0.05, 1.24, TILE_AZ, 0.0)
            f(face, (a + b) / 2, w / 2 - 0.03, 1.28, b - a, 0.09, 0.08, PALE, 0.0)
    for u, z, a, h in slots:
        f("w", u, w / 2 + t - 0.05, z, a, 0.04, h, "MAT_KcLampSodium" if u > 0 else SHEET, 0.0)
        boxes("w", [(u + (i - 1.5) * 0.2, w / 2 + 0.16, z, 0.03, 0.03, h) for i in range(4)], CAST)
        f("w", u, w / 2 + 0.02, z - h / 2 - 0.05, a + 0.2, 0.18, 0.10, PALE, 0.0)
    anchor("light", (-w / 2 + 0.6, 1.15, 2.0))
    # Porta del passadís: arc rebaixat, brancals i cortina de capots
    c = arch_panel("e", 0, 0, 1.7, 2.62, 2.16, "escarser", w / 2 + 0.004, w / 2 + t - 0.004, BRICK, inner=1.5, n=10)
    f("e", 0, w / 2 - 0.02, 2.62, 1.9, 0.10, 0.12, PALE, 0.0)
    for s in (-1, 1):
        f("e", s * 0.86, w / 2 - 0.02, 1.2, 0.18, 0.12, 2.4, GRANITE, 0.0)
        pts = [(w / 2 - 0.14, s * 0.80, 2.50), (w / 2 - 0.16, s * 0.52, 2.48), (w / 2 - 0.14, s * 0.25, 2.50)]
        hang(pts, lambda a: 2.2, CAPOTE, (-1, 0, 0), 3, 0.05, 3 + s, 0.06, nv=5)
    bars([[(w / 2 - 0.14, -0.95, 2.52), (w / 2 - 0.14, 0.95, 2.52)]] + [[(w / 2 - 0.16, s * 0.93, 2.52), (w / 2 + 0.05, s * 0.93, 2.52)] for s in (-1, 1)], 0.035, CAST, caps=True)
    anchor("door", (w / 2, 0, 0), 90, 1.5, 2.35)
    for s in (-1, 1):
        solid((t, 1.15, zs), (w / 2 + t / 2, s * 1.425, zs / 2))
    solid((t, 4, zs), (-w / 2 - t / 2, 0, zs / 2))
    solid((2 * w / 2 + 0.6, 4, 0.5), (0, 0, zs + 2.95 - 0.25 - 0.18))
    for s in (-1, 1):
        for y in (-1.62, 1.62):
            solid((0.45, 0.6, zs), (s * (w / 2 - 0.15), y, zs / 2))
    # Terra: arena trepitjada sobre lloses i catifa del pas
    add(L.box((w, 4, 0.10), (0, 0, -0.03), mat_name=GRANITE, bevel=0.0))
    sheet(lambda u, v: ((u - 0.5) * (w - 0.7), (v - 0.5) * 4, 0.022 + 0.02 * sin(u * 13) * sin(v * pi) * sin(v * 7 + u * 4) + 0.012), 16, 8, 0.012, SAND)
    f("s", 0, 0, 0.055, 2.3, 4.0, 0.02, CAPOTE, 0.0)
    for s in (-1, 1):
        f("s", s * 1.02, 0, 0.060, 0.12, 4.0, 0.02, "MAT_KcGoldDirty", 0.0)
    solid((w, 4, 0.1), (0, 0, -0.03))
    # Llum de roda de carro amb cadenes i flama; cartells i estendards entre pilastres
    zr, top = 3.55, zs + 2.45
    ring(0.95, 0.055, (0, 0, zr), CAST, a=22, b=6)
    for i in range(3):
        a = tau * i / 3
        bars([[(0.95 * cos(a), 0.95 * sin(a), zr), (-0.95 * cos(a), -0.95 * sin(a), zr)]], 0.05, CAST)
        chain((0.95 * cos(a), 0.95 * sin(a), zr + 0.04), (0, 0, zr + 0.95), 0.0, 0.16, CAST)
    chain((0, 0, zr + 0.92), (0, 0, top + 0.05), 0.0, 0.18, CAST)
    turn([(0, 0), (0.10, 0), (0.14, 0.05), (0, 0.05)], CAST, (0, 0, zr + 0.90), segs=8)
    for i in range(6):
        a = tau * (i + 0.5) / 6
        x, y = 0.95 * cos(a), 0.95 * sin(a)
        turn([(0, 0), (0.07, 0), (0.09, 0.06), (0, 0.06)], CAST, (x, y, zr + 0.04), segs=7)
        turn([(0, 0), (0.035, 0), (0.030, 0.17), (0, 0.17)], "MAT_KcWaxCandle", (x, y, zr + 0.09), segs=7)
        turn([(0, 0), (0.022, 0.03), (0, 0.10)], "MAT_KcLampCandle", (x, y, zr + 0.255), segs=6)
    anchor("light", (0, 0, zr - 0.35))
    # Banc corregut amb un capot oblidat, brasers als peus de les pilastres i estendards
    for i in range(3):
        f("w", 0, w / 2 - 0.22 - 0.13 * i, 0.47, 2.5, 0.12, 0.05, PLANK, 0.006)
    for u in (-1.05, 0.0, 1.05):
        f("w", u, w / 2 - 0.33, 0.24, 0.10, 0.40, 0.44, PLANKG, 0.0)
    solid((0.45, 2.5, 0.5), (-w / 2 + 0.35, 0, 0.25))
    sheet(lambda a, b: (-w / 2 + 0.13 + 0.46 * b + (0.02 if b > 0.95 else 0), -0.85 + 0.8 * a + 0.05 * sin(b * 7), 0.515 + 0.012 * sin(a * 17) - (0.35 * (b - 0.88) / 0.12 if b > 0.88 else 0)), 10, 8, 0.012, CAPOTE)
    for s in (-1, 1):
        for y in (-1.62, 1.62):
            banner("w" if s < 0 else "e", y, w / 2 - 0.36, 2.42, 0.42, 1.45, "MAT_KcClothPurple" if y < 0 else CAPOTE, 2, 0.02, int(y * 3 + s), 0.0, "MAT_KcGoldDirty")
    for y in (-1.62, 1.62):
        turn([(0, 0), (0.20, 0), (0.17, 0.05), (0.05, 0.12), (0.04, 0.72), (0, 0.72)], CAST, (-w / 2 + 0.85, y, 0.02), segs=9)
        fire_bowl(-w / 2 + 0.85, y, 0.70, 0.26, 0.45, int(y * 2), n=6)
        solid((0.45, 0.45, 1.0), (-w / 2 + 0.85, y, 0.5))
    f("w", 0, w / 2 - 0.05, 2.02, 0.98, 0.04, 1.36, PLANKG, 0.006)
    f("w", 0, w / 2 - 0.072, 2.02, 0.86, 0.02, 1.24, "MAT_ShelterPoster", 0.0)


@asset("MZ_PasadizoToril", "Passadís del toril", "interior", "madrid", budget=11000)
def pasadizo_toril():
    """Tram de 4 m de llarg (en Y): 2,4 m de llum i 3,1 m d'alt, amb la porta de guillotina alçada a la boca (-Y)."""
    w, zs, t = 2.4, 1.95, 0.40
    curve = _volta("mig", w, zs, -2, 2, 0.28, SOOTY, 14)
    rng = Random(5)
    for s, face in ((-1, "w"), (1, "e")):
        hole = [rect_hole(0.6, 1.62, 0.70, 0.24)]
        add(wall(face, -2, 2, 0, zs + 0.02, w / 2, w / 2 + t, SOOTY, hole, None, 0.0))
        f(face, 0.6, w / 2 + t - 0.04, 1.74, 0.70, 0.04, 0.24, "MAT_KcLampSodium", 0.0)
        # Folre de taulons amb cantoneres, esgarrapat per les banyes
        for i in range(8):
            a = -1.75 + 0.5 * i
            hh = 1.42 + rng.uniform(-0.10, 0.06)
            add(L.box((0.06, 0.47, hh), (s * (w / 2 - 0.045), a, hh / 2 + 0.03), (0, rng.uniform(-0.01, 0.01), rng.uniform(-0.012, 0.012)), mat_name=PLANK if i % 3 else PLANKG, bevel=0.0))
        boxes(face, [(0, w / 2 - 0.10, z, 4.0, 0.05, 0.12) for z in (0.42, 1.10)], CAST)
        for i in range(5):
            y, z = rng.uniform(-1.6, 1.4), rng.uniform(0.5, 1.0)
            add(bar3((s * (w / 2 - 0.074), y, z), (s * (w / 2 - 0.074), y + rng.uniform(0.3, 0.6), z + rng.uniform(-0.2, 0.3)), 0.016, 0.018, DARK, 0.0))
        solid((t, 4, zs + 0.6), (s * (w / 2 + t / 2), 0, (zs + 0.6) / 2))
        # Brancals de la boca i guies de la porta
        f("s", s * (w / 2 - 0.09), 1.80, 1.45, 0.20, 0.42, 2.9, GRANITE, 0.02)
        ibeam((s * (w / 2 - 0.12), -2.12, 0.0), (s * (w / 2 - 0.12), -2.12, 4.35), 0.14, 0.12, "MAT_KcRailSteel", 0.018, (0, 1, 0))
        solid((0.25, 0.55, 2.9), (s * (w / 2 - 0.08), -1.85, 1.45))
    solid((w + 0.8, 4, 0.3), (0, 0, zs + w / 2 + 0.13))
    f("s", 0, 1.80, zs + w / 2 + 0.02, w + 0.3, 0.42, 0.34, GRANITE, 0.02)
    add(wall("s", -w / 2 - t - 0.03, w / 2 + t + 0.03, 0, 4.08, 1.62, 2.03, BRICK, [rect_hole(0, 0, w - 0.12, 3.12)], None, 0.0))   # testera que lliga brancals i volta
    f("s", 0, 1.82, 4.13, w + 1.05, 0.55, 0.14, PALE, 0.02)
    # Porta de guillotina penjada d'una politja
    zg = 2.28
    for i in range(5):
        f("s", -0.86 + 0.43 * i, 2.12, zg + 0.88, 0.41, 0.07, 1.72, PLANK, 0.006)
    boxes("s", [(0, 2.17, zg + z, 2.20, 0.04, 0.13) for z in (0.12, 0.88, 1.62)], CAST)
    bars([[(-0.95, -2.20, zg + 0.2), (0.95, -2.20, zg + 1.55)]], 0.08, CAST, 0.03, (0, 1, 0), caps=True)
    bull_mark("s", 0, 2.158, zg + 0.90, 1.15, RED, 0.012, 0.01)
    ibeam((-w / 2 - 0.10, -2.12, 4.42), (w / 2 + 0.10, -2.12, 4.42), 0.18, 0.14, "MAT_KcRailSteel", 0.02)
    turn([(0, -0.05), (0.17, -0.05), (0.13, 0), (0.17, 0.05), (0, 0.05)], CAST, (0, -2.12, 4.30), (0, pi / 2, 0), 12)
    chain((0, -2.29, 4.28), (0, -2.22, zg + 1.70), 0.0, 0.10, CAST)
    chain((0, -1.96, 4.28), (w / 2 - 0.3, -1.98, 3.9), 0.02, 0.10, CAST)
    anchor("door", (0, -2, 0), 0, 2.0, 2.25)
    # Terra d'arena sobre llambordes i arc de reforç a l'altre cap
    add(L.box((w, 4, 0.10), (0, 0, -0.03), mat_name=GRANITE, bevel=0.0))
    sheet(lambda u, v: ((u - 0.5) * (w - 0.1), (v - 0.5) * 4, 0.036 + 0.018 * sin(u * 9 + v * 5) * sin(v * pi)), 8, 10, 0.012, SAND)
    solid((w, 4, 0.1), (0, 0, -0.03))
    arch_band("s", [(u * 0.90, zs + (z - zs) * 0.90) for u, z in curve], -1.98, 0.20, 0.36, BRICK, feet=zs)
    # Fanal de gàbia
    turn([(0, 0), (0.06, 0), (0.075, 0.16), (0, 0.18)], WARM, (0, 0.3, zs + w / 2 - 0.40), segs=8)
    bars([[(0.085 * cos(a), 0.3 + 0.085 * sin(a), zs + w / 2 - 0.42), (0.085 * cos(a), 0.3 + 0.085 * sin(a), zs + w / 2 - 0.18), (0, 0.3, zs + w / 2 + 0.02)] for a in (0, pi / 2, pi, 3 * pi / 2)], 0.014, CAST)
    anchor("light", (0, 0.3, zs + 0.6))
