"""M-Zero, fites de pedra: Puerta de Alcalá i cantonada amb cúpula."""
from mz_parts import *  # noqa: F401,F403
from mz_parts import CORNICE, STRING, L, P

GOLD_ = "MAT_KcGoldDirty"


def trophy(x, y, z, s=1.0, mat=PALE, seed=0):
    """Trofeu militar de pedra: cuirassa i casc amb plomall sobre escuts, i un ventall de llances i banderes."""
    parts = [L.sphere(0.27, (0, 0, 0.72), mat_name=mat, scale=(1.05, 0.72, 1.15), segments=12, rings=8), L.cylinder(0.26, 0.42, (0, 0, 0.36), segments=10, mat_name=mat, bevel=0.0),
             L.sphere(0.16, (0, -0.02, 1.16), mat_name=mat, scale=(1, 1.15, 1.1), segments=10, rings=8), tube([(0, -0.16, 1.26), (0, 0.0, 1.42), (0, 0.20, 1.22), (0, 0.24, 1.0)], 0.055, mat, 3, 6, 0.04)]
    for q in (-1, 1):
        parts.append(L.sphere(0.13, (q * 0.27, 0, 0.90), mat_name=mat, segments=8, rings=6))
        parts.append(L.sphere(0.34, (q * 0.42, -0.10, 0.30), mat_name=mat, scale=(0.78, 0.30, 1.0), segments=12, rings=8))
        for a, l in ((0.42, 1.75), (0.85, 1.55), (1.25, 1.2)):
            tip = Vector((q * sin(a) * l, 0.16, 0.15 + cos(a) * l))
            root = Vector((0, 0.12, 0.15))
            parts.append(bar3(tuple(root), tuple(tip), 0.055, 0.055, mat, 0.0))
            mid = root.lerp(tip, 0.72)
            down = Vector((q * 0.05, 0, -0.42))
            quad = [tip.lerp(root, 0.06), mid, mid + down * 0.7, tip.lerp(root, 0.06) + down]
            parts.append(loft([[p + Vector((0, d, 0)) for p in quad] for d in (-0.045, 0.045)], "Bandera", mat))
    sculpt(parts, mat, (x, y, z), 0.0, s, 700, 0.030)


@asset("MZ_PuertaAlcala", "Puerta de Alcalá", "edifici", "madrid", budget=26000)
def puerta_alcala():
    """A dos terços de la real (27 × 14,6 m): tres passos d'arc i dos de llinda, transitables. L'àtic i les columnes miren a -Y; a l'altra cara hi ha pilastres."""
    D, H = 1.75, 8.3
    arcs, doors, w, zs = (-5.7, 0.0, 5.7), (-10.7, 10.7), 3.3, 4.75
    holes = [arc_hole(u, zs, w) for u in arcs] + [rect_hole(u, 0, 2.3, 3.9) for u in doors]
    X = 13.2
    add(wall("s", -X, X, 0, H, -D, D, GRANITE, holes, None, 0.0))
    for u in arcs:
        arched("s", u, zs, w, -D + 0.004, D - 0.004, GRANITE)
        for face in "sn":
            archivolt(face, u, zs, w, D, 0.42, 0.09, PALE, n=10)
            # Cap de lleó de la clau
            k = place(face, u, D + 0.17, zs + w / 2 + 0.34)
            ball(0.25, k, PALE, (1, 0.7, 1.05), 8)
            ball(0.13, place(face, u, D + 0.33, zs + w / 2 + 0.26), PALE, (1, 0.8, 0.8), 6)
            for q in (-1, 1):
                f(face, u + q * (w / 2 - 0.02), D - 0.02, zs / 2 - 0.1, 0.30, 0.22, zs - 0.2, PALE, 0.0)
    for u in doors:
        for face in "sn":
            for q in (-1, 1):
                f(face, u + q * 1.30, D, 1.98, 0.32, 0.18, 3.96, PALE, 0.0)
            f(face, u, D + 0.02, 4.08, 3.1, 0.26, 0.34, PALE, 0.0)
            f(face, u, D + 0.10, 4.32, 3.4, 0.46, 0.14, PALE, 0.0)
            # Cornucòpies sobre la llinda
            f(face, u, D + 0.012, 5.55, 2.5, 0.06, 1.75, PALE, 0.0)
            for q in (-1, 1):
                add(tube([place(face, u + q * a, D + 0.10, z) for a, z in ((0.15, 4.95), (0.55, 5.05), (0.92, 5.40), (0.95, 5.85), (0.72, 6.05))], 0.05, PALE, 1, 6, 0.19))
                ball(0.17, place(face, u + q * 0.68, D + 0.14, 6.12), PALE, (1, 0.8, 0.9), 6)
            volute(face, u - 0.2, D + 0.05, 5.6, 0.24, 1, PALE)
            volute(face, u + 0.2, D + 0.05, 5.6, 0.24, -1, PALE)
            f(face, u, D + 0.03, 7.0, 2.5, 0.12, 0.55, PALE, 0.0)
    # Sòcols, columnes jòniques a la cara noble i pilastres a tots dos costats
    posts = (-12.6, -8.75, -7.95, -3.35, -2.35, 2.35, 3.35, 7.95, 8.75, 12.6)
    zt = 7.35
    fallen = 9
    for i, u in enumerate(posts):
        out = 0.62
        f("s", u, D + out / 2, 0.60, 1.02 if i not in (1, 2, 7, 8) else 0.80, out + 0.52, 1.20, GRANITE, 0.0)
        f("s", u, D + out / 2, 1.23, 1.10 if i not in (1, 2, 7, 8) else 0.80, out + 0.62, 0.12, PALE, 0.0)
        solid((0.9, out + 0.5, 1.2), (u, -D - out / 2, 0.6))
        if i == fallen:
            turn([(0, 0), (0.50, 0), (0.52, 0.05), (0.42, 0.13), (0.45, 0.22), (0.37, 0.28), (0.365, 1.55), (0.20, 1.72), (0.05, 1.60), (0, 1.66)], PALE, (u, -D - out, 1.28), segs=16)
        else:
            ionic(u, -D - out + 0.02, 1.28, zt, 0.37, PALE, 10)
        f("s", u, D + 0.03, (1.2 + zt) / 2, 0.66, 0.14, zt - 1.2, PALE, 0.0)
        boxes("n", [(u, D + 0.10, zt / 2, 0.62, 0.24, zt), (u, D + 0.14, 0.45, 0.80, 0.34, 0.9), (u, D + 0.14, zt - 0.10, 0.84, 0.36, 0.20), (u, D + 0.12, zt - 0.34, 0.74, 0.30, 0.10)], PALE)
        # L'entaulament es trenca sobre cada columna
        f("s", u, D + 0.36, zt + 0.33, 0.84, 0.86, 0.66, PALE, 0.0)
        f("n", u, D + 0.10, zt + 0.33, 0.84, 0.36, 0.66, PALE, 0.0)
    # Tambor caigut de la columna que falta
    with group((13.55, -4.0, 0.36), (0, pi / 2, 0.5)):
        turn([(0, -1.0), (0.36, -1.0), (0.355, 0.7), (0.22, 0.86), (0, 0.8)], PALE, segs=14)
    solid((1.9, 0.7, 0.7), (13.45, -4.0, 0.35), 28)
    debris(12.7, -3.6, 1.0, 0.22, 4, 8, (PALE, GRANITE), collide=False)
    # Entaulament i cornisa que volta tot el cos
    f("s", 0, 0, zt + 0.40, 2 * X + 0.12, 2 * D + 0.14, 0.62, PALE, 0.0)
    ring_ = [(-X - 0.05, -D - 0.40), (X + 0.05, -D - 0.40), (X + 0.05, D + 0.12), (-X - 0.05, D + 0.12)]
    belt(ring_, zt + 0.70, ((0.02, 0.0), (0.10, 0.08), (0.12, 0.18), (0.42, 0.24), (0.46, 0.38), (0.40, 0.46)), PALE)
    prism([(-X - 0.02, -D - 0.36), (X + 0.02, -D - 0.36), (X + 0.02, D + 0.09), (-X - 0.02, D + 0.09)], zt + 0.55, zt + 1.12, PALE)
    for face in "sn":
        dentils(face, -X, X, D + (0.40 if face == "s" else 0.12), zt + 0.80, PALE, 0.17, 0.20, 0.15, 0.13)
    # Balustrada baixa dels costats amb els trofeus
    top = zt + 1.12
    for face, o in (("s", D + 0.20), ("n", D - 0.02)):
        for a, b, miss in ((-X, -5.05, ()), (5.05, X, (3, 4, 5, 9))):
            f(face, (a + b) / 2, o - 0.12, top + 0.30, b - a, 0.34, 0.60, PALE, 0.0)
            f(face, (a + b) / 2, o - 0.12, top + 0.64, b - a + 0.1, 0.46, 0.10, PALE, 0.0)
            boxes(face, [(a + (b - a) * (i + 0.5) / 5, o + 0.06, top + 0.30, (b - a) / 5 - 0.35, 0.05, 0.34) for i in range(5)], GRANITE)
    for i, u in enumerate((-12.4, -8.35, 8.35)):
        f("s", u, 0.9, top + 0.50, 1.5, 1.0, 1.06, PALE, 0.0)
        trophy(u, -0.95, top + 1.0, 1.15, PALE, i)
    for q in (-1, 1):
        f("s", q * X, 0, top + 0.33, 0.34, 2 * D, 0.62, PALE, 0.0)
    # Àtic central: cos amb la làpida, frontó corb partit i escut reial amb dues figures
    AW, zA = 4.7, top + 2.75
    f("s", 0, 0, (top + zA) / 2 - 0.05, 2 * AW, 2 * D - 0.3, zA - top + 0.10, PALE, 0.02)
    for face, o in (("s", D - 0.15), ("n", D - 0.15)):
        f(face, 0, o + 0.03, top + 1.42, 5.1, 0.10, 1.75, GRANITE, 0.012)
        moulding(face, -2.7, 2.7, o, top + 2.32, STRING, PALE)
        for q in (-1, 1):
            f(face, q * 3.65, o + 0.08, top + 1.38, 1.15, 0.24, 2.55, PALE, 0.0)
            f(face, q * 3.65, o + 0.20, top + 1.35, 0.72, 0.05, 1.75, GRANITE, 0.01)
        yaw = 0 if face == "s" else pi
        for k, (line, hh) in enumerate(() if face == "n" else (("REGE CAROLO III", 0.40), ("ANNO", 0.28), ("MDCCLXXVIII", 0.36))):
            text(line, place(face, 0, o + 0.09, top + 1.70 - 0.52 * k), hh, GOLD_, 0.05, (pi / 2, 0, yaw), res=1)
    belt([(-AW, -D + 0.15), (AW, -D + 0.15), (AW, D - 0.15), (-AW, D - 0.15)], zA - 0.06, ((0.02, 0.0), (0.12, 0.08), (0.30, 0.14), (0.34, 0.26), (0.28, 0.32)), PALE)
    f("s", 0, 0, zA + 0.13, 2 * AW + 0.4, 2 * D, 0.26, PALE, 0.0)
    for face in "sn":
        pediment(face, 0, D - 0.45, zA + 0.30, 7.2, 1.75, PALE)
    f("s", 0, 0, zA + 0.75, 3.8, 2 * D - 1.0, 1.0, PALE, 0.0)
    f("s", 0, 0, zA + 1.35, 1.9, 2 * D - 1.0, 1.0, PALE, 0.0)
    for face in "sn":
        shield(face, 0, D - 0.42, zA + 1.05, 1.0, PALE) if face == "s" else f(face, 0, D - 0.40, zA + 0.95, 1.1, 0.10, 0.9, PALE, 0.0)
    f("s", 0, 0, zA + 2.05, 1.5, 1.6, 0.42, PALE, 0.02)
    shield("s", 0, 0.30, zA + 2.95, 1.05, PALE)
    f("s", 0, 0.12, zA + 3.00, 0.95, 0.42, 1.7, PALE, 0.02)
    for q, pose in ((-1, "ala"), (1, "lanza")):
        parts = human(PALE, pose)
        sculpt(parts, PALE, (q * 1.45, -0.55, zA + 1.12), -q * 0.35, 0.92, 1000, 0.034)
        f("s", q * 1.45, 0.50, zA + 0.95, 0.95, 0.9, 0.42, PALE, 0.02)
    # Brancals transitables i volum de dalt
    solid((2 * X, 2 * D, 2.0), (0, 0, 7.3 + 0.1))
    solid((2 * AW, 2 * D - 0.4, 2.9), (0, 0, top + 1.35))
    solid((2 * X, 2 * D, H - 6.45 - 0.0), (0, 0, (H + 6.45) / 2))
    for u in doors:
        solid((2.3, 2 * D, H - 3.9), (u, 0, (H + 3.9) / 2))
    at = -X
    for a, b in sorted([(u - w / 2, u + w / 2) for u in arcs] + [(u - 1.15, u + 1.15) for u in doors]) + [(X, X)]:
        solid((a - at, 2 * D, H), ((a + at) / 2, 0, H / 2))
        at = b
    # Rastre de la Horda: la marca al pas del mig, un cable i foc sota els arcs dels costats
    bull_mark("s", 5.7 - 2.85, D + 0.075, 5.75, 1.0, RED, 0.008, 0.10)
    for u in (-5.7, 5.7):
        chain((u - 1.66, 0, 4.6), (u + 1.66, 0, 4.6), 0.62, 0.48, CAST)
        turn([(0, 0), (0.10, 0), (0.30, 0.14), (0.34, 0.24), (0, 0.18)], CAST, (u, 0, 3.72), segs=10)
        chain((u, 0, 4.06), (u, 0, 3.80), 0.0, 0.13, CAST)
        flames(u, 0, 3.88, 0.26, 0.5, 7, int(u))


# --- Cantonada amb cúpula ----------------------------------------------------------------

@asset("MZ_EdificioCupula", "Edifici de cantonada amb cúpula", "edifici", "madrid", budget=26000)
def edificio_cupula():
    """Proa entre dos carrers a 60°, amb la punta a -Y: tambor de columnes, cúpula de pissarra i garlandes daurades i una figura alada. 17 × 18 m de planta i 29 m d'alt."""
    pb, fl, n = 4.6, 3.3, 3
    H = pb + fl * n + 0.5
    r, cy = 3.1, -4.6                  # radi i centre de la proa
    a = radians(60)                     # direcció dels costats respecte de l'eix X
    side = 13.0
    left0 = Vector((-r * sin(a), cy - r * cos(a)))
    right0 = Vector((r * sin(a), cy - r * cos(a)))
    left1, right1 = left0 + Vector((-cos(a), sin(a))) * side, right0 + Vector((cos(a), sin(a))) * side
    plan = [tuple(left1), tuple(left0)] + [(r * sin(t), cy - r * cos(t)) for t in [-a + 2 * a * i / 8 for i in range(1, 8)]] + [tuple(right0), tuple(right1), (right1.x - 1.0, right1.y + 1.8), (left1.x + 1.0, left1.y + 1.8)]
    prism(grow(plan, -0.45), 0, H - 0.1, BRICK)
    prism(grow(plan, -0.1), H - 0.35, H + 0.02, LEAD)
    # Façanes dels dos carrers
    us = bays(-side / 2, side / 2, 5)
    for s, (p0, p1) in ((-1, (left1, left0)), (1, (right0, right1))):
        with on(p0, p1) as w:
            e = side / 2
            shops = [rect_hole(u, 0.05, 1.75, 3.5) for u in us]
            pierced("s", -e, e, 0, pb, 0, GRANITE, shops, 0.45, DARK)
            wins = grid_holes(us, pb, n, 1.25, 2.15, fl, 0.45)
            pierced("s", -e, e, pb, H, 0, PALE, wins, 0.45)
            ok = ruin_windows("s", wins, 0, 3 + s, 0.45, 0.24)
            lights("s", ok, 0, 0.45, FRAME, 2, 1)
            rusticated("s", -e, e, 0, 0.55, pb - 0.35, GRANITE, 0.56, 0.09, shops, 3)
            boxes("s", [(q, 0.06, 0.28, side / 5 - 1.75, 0.24, 0.55) for q in [-e + side / 5 * i for i in range(1, 5)]], GRANITE)
            for i, u in enumerate(us):
                if (i + s) % 3 == 0:
                    f("s", u, -0.30, 1.75, 1.72, 0.05, 3.4, SHEET, 0.0)
                    daub("s", [(u - 0.5, 2.4), (u, 1.7), (u + 0.6, 1.5)], 0.28, -0.262, RED)
                elif (i + s) % 3 == 1:
                    lights("s", [shops[i]], 0, 0.45, FRAME, 2, 2)
                f("s", u, 0.10, 3.85, 0.42, 0.34, 0.62, PALE, 0.0)
            moulding("s", -e, e, 0.0, pb - 0.32, CORNICE, PALE)
            # Pilastres gegants, frontonets i balcons del pis noble
            for i in range(6):
                u = -e + side * i / 5
                u = max(-e + 0.36, min(e - 0.36, u))
                boxes("s", [(u, 0.06, (pb + H - 0.4) / 2, 0.56, 0.18, H - 0.4 - pb), (u, 0.09, pb + 0.35, 0.68, 0.26, 0.7), (u, 0.10, H - 0.52, 0.72, 0.28, 0.16), (u, 0.09, H - 0.80, 0.62, 0.24, 0.34), (u, 0.07, H - 1.12, 0.64, 0.20, 0.07)], PALE)
            for i, u in enumerate(us):
                f("s", u, 0.06, pb + 2.86, 1.85, 0.22, 0.12, PALE, 0.0)
                add(flat("s", [(u - 0.92, pb + 2.92), (u + 0.92, pb + 2.92), (u, pb + 3.36)], -0.02, 0.14, PALE, "Frontonet"))
                f("s", u, 0.03, pb + fl + 2.75, 1.65, 0.12, 0.16, PALE, 0.0)
                f("s", u, 0.03, pb + 2 * fl + 2.75, 1.65, 0.12, 0.16, PALE, 0.0)
                if i != 2:
                    f("s", u, 0.26, pb + 0.32, 1.95, 0.62, 0.14, PALE, 0.0)
                    bars([[(u - 0.92, 0.0, pb + 1.30), (u - 0.92, -0.52, pb + 1.30), (u + 0.92, -0.52, pb + 1.30), (u + 0.92, 0.0, pb + 1.30)]], 0.05, IRON)
                    boxes("s", [(u - 0.90 + 0.30 * k, 0.52, pb + 0.84, 0.025, 0.025, 0.92) for k in range(7)], IRON)
            boxes("s", [(u, 0.05, pb + fl * k + 0.30, 1.6, 0.18, 0.14) for k in (1, 2) for u in us], PALE)
            w.solid((side, 3.0, H), (0, 1.5, H / 2))
            w.anchor("sign", (0, -0.2, pb - 0.6))
            dentils("s", -e, e, 0.10, H - 0.06, PALE, 0.18, 0.24, 0.20, 0.20)
            balustrada("s", -e + 0.1, e - 0.1, 0.20, H + 0.40, 0.95, 0.52, PALE, (4, 5, 11) if s > 0 else (15, 16, 17, 18), 0.27)
    # Proa: porta, parells de columnes i finestres altes
    pts = [(r * sin(t), cy - r * cos(t)) for t in [-a + 2 * a * i / 5 for i in range(6)]]
    for i, (p0, p1) in enumerate(zip(pts, pts[1:])):
        with on(p0, p1) as w:
            e = w.len / 2
            low = [rect_hole(0, 0.0 if i == 2 else 1.0, 0.92, 2.85 if i == 2 else 1.9)]
            pierced("s", -e, e, 0, pb, 0, GRANITE, low, 0.35, DARK)
            hi = [rect_hole(0, pb + 0.55, 0.86, 2.3), rect_hole(0, pb + fl + 0.5, 0.86, 2.2), rect_hole(0, pb + 2 * fl + 0.5, 0.86, 2.0)]
            pierced("s", -e, e, pb, H, 0, PALE, hi, 0.35)
            lights("s", hi, 0, 0.35, FRAME, 2, 2)
            for h_ in hi:
                f("s", 0, 0.05, h_[1] + h_[3] / 2 + 0.12, 1.1, 0.16, 0.18, PALE, 0.0)
            f("s", 0, 0.05, 0.5, w.len, 0.16, 1.0, GRANITE, 0.0) if i != 2 else leaf("s", 0, -0.24, 0.05, 0.9, 2.75, JOINERY, "plafons", GOLD_)
            if i == 2:
                w.anchor("door", (0, 0, 0), 0, 0.92, 2.8)
    for i in range(6):
        t = (-a + 2 * a * i / 5) * (1.3 if i in (2, 3) else 1.0)      # el parell del mig deixa lloc a la porta
        x, y = (r + 0.42) * sin(t), cy - (r + 0.42) * cos(t)
        turn([(0.42, 0), (0.42, 0.9), (0.34, 1.0), (0.34, pb - 0.45), (0.44, pb - 0.35)], GRANITE, (x, y, 0), segs=10)
        solid((0.8, 0.8, H), (x, y, H / 2), degrees(t))
        ionic(x, y, pb + 0.02, H - 0.40, 0.29, PALE, 10, yaw=t, collide=False)
        f_ = Vector((sin(t), -cos(t)))
        with group((x + f_.x * -0.1, y + f_.y * -0.1, H + 0.42), (0, 0, t)):
            add(L.box((0.66, 0.8, 0.5), (0, 0, 0.20), mat_name=PALE, bevel=0.0))
    for q in (0, 45, 90, 135):               # la proa és rodona: vuit cares, no una capsa que surti a la vorera
        solid((2 * r, 0.83 * r, H), (0, cy, H / 2), q)
    # Entaulament general
    front = plan[:10]
    path = [(p[0], p[1]) for p in front]
    prow = [((r + 0.75) * sin(t), cy - (r + 0.75) * cos(t)) for t in [-a * 0.93 + 2 * a * 0.93 * i / 10 for i in range(11)]]
    prism(prow + [(r * 0.7, cy + 1.0), (-r * 0.7, cy + 1.0)], H - 0.42, H + 0.0, PALE)
    prism([(p[0] * 1.09, cy + (p[1] - cy) * 1.09) for p in prow] + [(r * 0.8, cy + 1.0), (-r * 0.8, cy + 1.0)], H + 0.0, H + 0.22, PALE)
    prow_low = [((r + 0.78) * sin(t), cy - (r + 0.78) * cos(t)) for t in [-a * 0.93 + 2 * a * 0.93 * i / 10 for i in range(11)]]
    prism(prow_low + [(r * 0.7, cy + 1.0), (-r * 0.7, cy + 1.0)], pb - 0.36, pb + 0.04, PALE)
    for s, (p0, p1) in ((-1, (left1, left0)), (1, (right0, right1))):
        with on(p0, p1) as w:
            moulding("s", -side / 2, side / 2, 0.02, H + 0.02, CORNICE, PALE)
    # Esquena: mitgera arrebossada amb finestres, baixant i xapa
    bk = [(right1.x - 1.0, right1.y + 1.8), (left1.x + 1.0, left1.y + 1.8)]
    with on(*bk) as w:
        e = w.len / 2
        holes = grid_holes(bays(-e + 0.6, e - 0.6, 4), pb, n, 1.0, 1.6, fl, 0.9)
        gate = [rect_hole(-1.2, 0, 1.3, 2.4)]
        pierced("s", -e, e, 0, H, -0.02, BRICK, gate + holes, 0.35, DARK)
        ok = ruin_windows("s", holes, -0.02, 11, 0.35, 0.45)
        lights("s", ok, -0.02, 0.35, FRAME, 2, 1)
        sills("s", holes, -0.02, GRANITE)
        leaf("s", -1.2, -0.25, 0, 1.28, 2.38, SHEET, "xapa")
        w.anchor("door", (-1.2, 0, 0), 0, 1.3, 2.4)
        f("s", 0, 0.03, H + 0.35, w.len, 0.40, 0.9, BRICK, 0.0)
        f("s", 0, 0.03, H + 0.82, w.len + 0.1, 0.5, 0.08, PALE, 0.0)
        add(tube([(e - 0.8, -0.12, H + 0.2), (e - 0.8, -0.12, 0.1)], 0.06, LEAD, 1, 8))
        w.solid((w.len, 4.0, H), (0, 2.0, H / 2))
        scrap(3.2, 2.2, (2.6, -0.05, 2.4), TIN, (0.02, 0.05, 0), 6)
    # Tambor, cúpula i figura
    z = H + 0.2
    turn([(0, 0), (r + 0.25, 0), (r + 0.25, 0.55), (r - 0.15, 0.62), (r - 0.15, 0.7), (0, 0.7)], PALE, (0, cy, z), segs=28)
    turn([(0, 0), (r - 0.55, 0), (r - 0.55, 2.5), (0, 2.5)], PALE, (0, cy, z + 0.6), segs=24)
    for i in range(12):
        t = tau * i / 12
        with group((0, cy, z + 0.68), (0, 0, t)):
            f("s", 0, r - 0.56, 1.22, 0.62, 0.05, 1.55, DARK if i % 4 else SHEET, 0.0)
            c = [(u, 1.75 + v) for u, v in arc_curve("mig", 0.62, 4)]
            arch_band("s", c, r - 0.55, 0.12, 0.08, PALE, feet=1.2)
        with group((0, cy, 0), (0, 0, t + tau / 24)):
            turn([(0, 0), (0.17, 0), (0.17, 0.12), (0.18, 2.25), (0, 2.25)], PALE, (0, -r + 0.30, z + 0.62), segs=8)
    turn([(r - 0.7, 0), (r + 0.02, 0), (r + 0.06, 0.12), (r + 0.26, 0.22), (r + 0.26, 0.36), (r + 0.05, 0.44), (0, 0.44)], PALE, (0, cy, z + 2.85), segs=28)
    zd, rd, hd = z + 3.27, r - 0.12, 4.0
    dome(0, cy, zd, rd, hd, SLATE, 28, 8, GOLD_, 0.17, 1.0, 0.0, 8)
    for i in range(8):           # garlandes i ulls de bou daurats
        t = tau * (i + 0.5) / 8

        def on_dome(da, k):
            q = pi / 2 * k
            rr = rd * cos(q) + 0.05
            return (rr * sin(t + da), cy - rr * cos(t + da), zd + hd * sin(q))
        add(tube([on_dome((j / 6 - 0.5) * 0.70, 0.50 - 0.17 * sin(pi * j / 6)) for j in range(7)], 0.085, GOLD_, 1, 5))
        c = Vector(on_dome(0, 0.20))
        ring(0.26, 0.085, c, GOLD_, (pi / 2 - 0.22, 0, t), 10, 4)
        cyl(0.24, 0.10, c, DARK, (pi / 2 - 0.22, 0, t), 10)
        ball(0.10, on_dome(0, 0.62), GOLD_, segs=6)
    turn([(0, 0), (0.95, 0), (1.0, 0.12), (0.72, 0.30), (0.62, 0.55), (0.62, 0.95), (0.80, 1.05), (0.80, 1.18), (0.35, 1.45), (0, 1.5)], GOLD_, (0, cy, zd + hd - 0.38), segs=16)
    zf = zd + hd + 1.08
    sculpt(human("MAT_KcCopperGreen", "ala") + wing(-1, "MAT_KcCopperGreen") + wing(1, "MAT_KcCopperGreen", 1.0), "MAT_KcCopperGreen", (0, cy, zf - 0.05), 0, 1.45, 2300, 0.030)
    for q in (0, 45, 90, 135):
        solid((2 * r - 0.2, 0.8 * r, 7.3), (0, cy, z + 3.65), q)
    # Terrat: badalot, xemeneies i el lloc de guaita dels saquejadors
    f("s", 0.5, -4.2, H + 1.3, 3.4, 2.6, 2.6, BRICK, 0.0)
    f("s", 0.5, -4.2, H + 2.66, 3.7, 2.9, 0.14, LEAD, 0.0)
    f("s", 0.9, -2.88, H + 1.05, 0.95, 0.06, 2.0, SHEET, 0.0)
    for x, y, h in ((-4.6, 5.6, 1.7), (5.2, 5.9, 2.1), (3.6, 2.4, 1.3)):
        f("s", x, -y, H + h / 2, 0.9, 0.6, h, BRICK, 0.0)
        f("s", x, -y, H + h + 0.05, 1.05, 0.75, 0.10, PALE, 0.0)
        for q in (-0.22, 0.22):
            cyl(0.11, 0.42, (x + q, y, H + h + 0.28), ROOF, segs=6)
    for s, x in ((-1, -2.9), (1, -0.9)):
        add(bar3((x, 1.0, H), (x + 0.1, 1.0, H + 2.4 + 0.2 * s), 0.10, 0.10, PLANKG, 0.0))
    hang([(-2.95, 0.98, H + 2.15), (-1.9, 0.95, H + 2.0), (-0.85, 0.98, H + 2.5)], 1.7, CAPOTE, folds=3, seed=3, torn=0.3, nv=4)
