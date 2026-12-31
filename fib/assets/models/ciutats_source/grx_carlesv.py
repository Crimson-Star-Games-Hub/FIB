"""Granada: palau de Carles V, quadrat per fora i rodó per dins.

Són dues peces amb el mateix origen, perquè una de sola no cabria al pressupost: el cos
(`GRX_PalacioCarlosV`) i el pati (`GRX_PatioCarlosV`). Es col·loquen al mateix punt.
"""
from grx_parts import *  # noqa: F401,F403

SAND, DARKS = "MAT_KcLimestone", "MAT_KcLimestoneDark"
W, H, ZF, R0, R1 = 15.0, 11.4, 5.7, 7.8, 10.2
PW, PH = 2.6, 4.0



@asset("GRX_PalacioCarlosV", "Palau quadrat de pati rodó", "edifici", "granada", budget=26000)
def palau_carles():
    """Cos de 30 × 30 m: carreus encoixinats a baix i pilastres a dalt. S'hi travessa de sud a nord; el pati és `GRX_PatioCarlosV`."""
    zf, pw, ph = ZF, PW, PH
    bay = [3.0 + 4.0 * i for i in range(4)]
    for face in "snew":
        ns = face in "sn"
        for z0, z1, hole in ((0.0, zf, [rect_hole(0, 0, pw, ph)] if ns else []), (zf, H, [])):
            add(wall(face, -W + (0 if ns else 0.4), W - (0 if ns else 0.4), z0, z1, W - 0.5, W, DARKS if z0 == 0 else SAND, hole, None, 0.0))
        lower, upper, frames, panes, blocks, bars = [], [], [], [], [], []
        for s in (-1, 1):
            for i in range(len(bay) - 1):
                u = s * (bay[i] + bay[i + 1]) / 2
                lower.append((u, 2.15, 1.75, 2.0))
                lower.append((u, 4.35, 1.35, 1.35))
                panes += [(u, W + 0.02, 2.15, 1.20, 0.04, 1.50), (u, W + 0.02, zf + 2.35, 1.10, 0.04, 2.10)]
                # Marc de la finestra de baix, amb llinda i ampit
                frames += [(u + q * 0.72, W + 0.08, 2.15, 0.26, 0.20, 1.60) for q in (-1, 1)] + [(u, W + 0.10, 3.03, 1.90, 0.26, 0.22), (u, W + 0.10, 1.28, 1.90, 0.26, 0.20)]
                oculus(face, u, W + 0.01, 4.35, 0.46, DARKS, GLASS, 0.15, 10, lite=True)
                upper += [(u + q * 0.66, W + 0.07, zf + 2.35, 0.20, 0.18, 2.16) for q in (-1, 1)] + [(u, W + 0.08, zf + 3.52, 1.66, 0.22, 0.20), (u, W + 0.10, zf + 1.20, 1.70, 0.26, 0.16)]
                ped(face, u, W, zf + 3.68, 1.75, 0.42, 0.24, SAND, i % 2 == 1)
                oculus(face, u, W, zf + 4.72, 0.30, SAND, GLASS, 0.10, 8, lite=True)
                bars += [(u + k * 0.28, W + 0.06, 2.15, 0.03, 0.04, 1.46) for k in (-1, 0, 1)]
            for i, u in enumerate(bay):
                u = min(u, W - 0.36)
                pil(face, s * u, W, zf + 0.62, H - 0.62, 0.52, 0.16, SAND, 0.42, 0.24)
                upper.append((s * u, W + 0.12, zf + 0.42, 0.80, 0.30, 0.44))
                # Pilastra encoixinada de baix
                blocks += [(s * u, W + 0.10, 0.72 + 0.85 * (k + 0.5), 0.78, 0.26, 0.80) for k in range(5)]
        many(face, frames, DARKS, 0.94)
        many(face, panes, GLASS)
        many(face, bars, IRON)
        many(face, upper, SAND, 0.94)
        many(face, blocks, DARKS, 0.80)
        gaps = lower + [(0, 2.6, 5.6, 5.4)]
        for s in (-1, 1):
            for i in range(len(bay) - 1):
                a, b = sorted((s * (bay[i] + 0.39), s * (min(bay[i + 1], W - 0.36) - 0.39)))
                rustic(face, a, b, W, 0.72, 4.96, 0.85, 1.48, 0.13, DARKS, gaps, 0.70, bond=False)
        # Sòcol amb banc, entaulament entre plantes i cornisa gran
        for s in (-1, 1):
            f(face, s * (W + 2.72) / 2, W + 0.20, 0.35, W - 2.72 + (0.40 if ns else 0.0), 0.44, 0.70, DARKS, 0.0)
        for z, prof, m in ((4.98, ((0.10, 0.0), (0.12, 0.30), (0.22, 0.36), (0.30, 0.50), (0.44, 0.58), (0.44, 0.70), (0.10, 0.74)), DARKS), (H - 0.62, ((0.10, 0.0), (0.12, 0.42), (0.26, 0.52), (0.36, 0.66), (0.62, 0.78), (0.66, 0.96), (0.10, 1.02)), SAND)):
            moulding(face, -W, W, W, z, prof, m, True)
        many(face, [(-W + 0.45 + (2 * W - 0.9) * i / 21, W + 0.24, H - 0.04, 0.34, 0.26, 0.16) for i in range(22)], SAND)
        # Portada de marbre: columnes aparellades, frontó i finestra d'arc a dalt
        for s in (-1, 1):
            f(face, s * 2.06, W + 0.42, 0.55, 1.32, 0.86, 1.10, MARBLE, 0.0)
            for u in (1.74, 2.38):
                x, y, _ = place(face, s * u, W + 0.44, 0)
                lite_column(x, y, 1.10, 4.55, 0.21, MARBLE, 8)
                lite_column(x, y, zf + 0.72, H - 0.85, 0.18, MARBLE, 8)
            f(face, s * 2.06, W + 0.40, zf + 0.42, 1.24, 0.78, 0.60, MARBLE, 0.0)
            f(face, s * 1.42, W + 0.08, ph / 2 + 0.06, 0.24, 0.24, ph + 0.10, MARBLE, 0.0)
            solid((1.32, 0.86, 5.0) if ns else (0.86, 1.32, 5.0), place(face, s * 2.06, W + 0.42, 2.5))
        f(face, 0, W + 0.36, 4.78, 5.5, 0.86, 0.46, MARBLE, 0.0)
        f(face, 0, W + 0.44, 5.06, 5.8, 1.10, 0.14, MARBLE, 0.0)
        f(face, 0, W + 0.08, 4.26, 3.1, 0.24, 0.42, MARBLE, 0.0)
        ped(face, 0, W + 0.42, 5.16, 3.0, 0.78, 0.40, MARBLE)
        f(face, 0, W + 0.22, H - 0.66, 5.4, 0.92, 0.42, MARBLE, 0.0)
        z = zf + 0.95
        f(face, 0, W + 0.02, z + 1.55, 1.70, 0.05, 3.1, GLASS, 0.0)
        c = arch_panel(face, 0, z, 2.3, 3.75, z + 2.35, "mig", W - 0.02, W + 0.22, MARBLE, 1.7, 10)
        arch_band(face, c, W + 0.22, 0.16, 0.06, SAND)
        many(face, [(0, W + 0.06, z + 1.2, 0.07, 0.06, 2.4), (0, W + 0.06, z + 2.35, 1.7, 0.06, 0.07), (0, W + 0.06, z + 1.15, 1.7, 0.06, 0.06)], WOODDARK)
        if not ns:
            leaf(face, 0, W + 0.02, 0.0, pw + 0.02, ph, WOODDARK, "plafons", BRASS)
        anchor("door", place(face, 0, W + 0.45, 0), {"s": 0, "e": 90, "n": 180, "w": -90}[face], pw, ph)
    # Passadissos i volum massís entre el quadrat i el cercle
    for s in (-1, 1):
        for q in (-1, 1):
            f("e", s * (W + R1 - 0.6) / 2, q * (pw / 2 + 0.10), ph / 2, W - R1 + 0.5, 0.20, ph, SAND, 0.0)
            solid((W - pw / 2, W - R1, H), (q * (W + pw / 2) / 2, s * (W + R1) / 2, H / 2))
        f("s", 0, -s * (W + R1 - 0.6) / 2, ph + 0.10, pw + 0.4, W - R1 + 0.5, 0.20, SAND, 0.0)
        f("s", 0, -s * (W + R1 + 0.1) / 2, 0.055, pw, W - R1 - 0.1, 0.11, ALAB, 0.0)
        solid((pw, W - R1, 0.11), (0, s * (W + R1) / 2, 0.055))
        solid((pw, W - R1, H - ph), (0, s * (W + R1) / 2, (H + ph) / 2))
        solid((W - R1, 2 * R1, H), (s * (W + R1) / 2, 0, H / 2))
        star_lamp((0, s * 12.6, ph - 0.62), 0.18, rod=0.35)
    # Coberta: vessant de fora, vessant de dins i un terrat pla al voltant de l'ull del pati
    out_, top_, in_ = ([(-k, -k, z), (k, -k, z), (k, k, z), (-k, k, z)] for k, z in ((W + 0.42, H + 0.30), (W - 2.4, H + 1.45), (W - 4.6, H + 0.02)))
    for i in range(4):
        j = (i + 1) % 4
        roof_plane(out_[i], out_[j], top_[i], top_[j], 0.62, 1, under=None, amp=0.09, fine=2)
        roof_plane(in_[i], in_[j], top_[i], top_[j], 0.62, 1, under=None, amp=0.09, lip=False, fine=2)
        add(bar3(top_[i], top_[j], 0.22, 0.16, ROOF, 0.0))
        for q in (out_, in_):
            add(bar3([v + (0.12 if k == 2 else 0) for k, v in enumerate(q[i])], [v + (0.08 if k == 2 else 0) for k, v in enumerate(top_[i])], 0.24, 0.16, ROOF, 0.0))
    k, w, r, faces = 48, W - 4.5, R0 - 0.62, []
    dirs = [(cos(tau * i / k + pi / 4), sin(tau * i / k + pi / 4)) for i in range(k + 1)]
    edge = [(w / max(abs(c), abs(s)) * c, w / max(abs(c), abs(s)) * s, H + 0.05) for c, s in dirs]
    for i in range(k):
        (a, b), (c, d) = dirs[i], dirs[i + 1]
        faces += [(edge[i], edge[i + 1], (r * c, r * d, H + 0.05), (r * a, r * b, H + 0.05)), ((r * a, r * b, H + 0.05), (r * c, r * d, H + 0.05), (r * c, r * d, H - 0.84), (r * a, r * b, H - 0.84))]
    one_sided(faces, ALAB, "Terrat", 0)


@asset("GRX_PatioCarlosV", "Pati rodó del palau quadrat", "edifici", "granada", budget=24000)
def pati_carles():
    """Pati de 16 m de diàmetre amb dues galeries de 24 columnes; encaixa dins de `GRX_PalacioCarlosV`, al mateix origen."""
    pw, ph, zf, n = PW, PH, ZF, 48
    gate = (n // 4 - 1, n // 4, 3 * n // 4 - 1, 3 * n // 4)

    def ring_wall(r, z0, z1, mat, skip=(), out=False):
        faces = []
        for i in range(n):
            if i not in skip:
                a0, a1 = tau * i / n, tau * (i + 1) / n
                q = [(r * cos(a), r * sin(a), z) for a, z in ((a1, z0), (a0, z0), (a0, z1), (a1, z1))]
                faces.append(q[::-1] if out else q)
        one_sided(faces, mat, "Anell")

    def annulus(prof, mat, z):
        # `turn` hi posaria tapes: es fa per seccions radials
        L._shade(add(closed_loft([[(r * cos(tau * i / n), r * sin(tau * i / n), z + h) for r, h in prof] for i in range(n)], "Anell", mat)), 30.0)
    for r, out in ((R1, False), (R1 + 0.30, True)):
        ring_wall(r, 0, ph, SAND, gate, out)
        ring_wall(r, ph, 10.62, SAND, (), out)
    for s in (-1, 1):
        for q in (-1, 1):
            f("e", s * (R1 + 0.13), q * (pw / 2 + 0.08), ph / 2, 0.36, 0.20, ph, SAND, 0.0)
        f("s", 0, -s * (R1 + 0.13), ph + 0.09, pw + 0.3, 0.38, 0.20, SAND, 0.0)
    annulus(((R0 - 0.30, 0.0), (R0 + 0.30, 0.0), (R0 + 0.30, 0.62), (R0 - 0.50, 0.62), (R0 - 0.50, 0.52), (R0 - 0.34, 0.42), (R0 - 0.30, 0.30)), SAND, 4.42)
    annulus(((R0 - 0.26, 0.0), (R0 + 0.26, 0.0), (R0 + 0.26, 0.60), (R0 - 0.60, 0.60), (R0 - 0.60, 0.48), (R0 - 0.34, 0.36), (R0 - 0.26, 0.28)), SAND, 9.98)
    # Volta anular de baix, forjat de dalt i sostre de la galeria alta
    vault = [(R0 + 0.28, 4.95), (R0 + 0.9, 5.36), (R0 + 1.5, 5.48), (R0 + 2.0, 5.36), (R1 + 0.02, 4.95)]
    one_sided([[(r * cos(tau * j / n), r * sin(tau * j / n), z) for (r, z), j in ((p, i), (q, i), (q, i + 1), (p, i + 1))] for i in range(n) for p, q in zip(vault, vault[1:])], ALAB, "Volta", -1)
    annulus(((R0 - 0.36, 0.0), (R1 + 0.05, 0.0), (R1 + 0.05, 0.12), (R0 - 0.36, 0.12)), ALAB, 5.55)
    annulus(((R0 + 0.1, 0.0), (R1 + 0.32, 0.0), (R1 + 0.32, 0.12), (R0 + 0.1, 0.12)), WOODDARK, 10.5)
    # 24 columnes per planta, amb l'intercolumni a l'eix de les portes
    m = 24
    for i in range(m):
        a = tau * (i + 0.5) / m
        x, y = R0 * cos(a), R0 * sin(a)
        lite_column(x, y, 0.12, 4.44, 0.29, MARBLE, 9)
        lite_column(x, y, 6.45, 10.0, 0.21, MARBLE, 7)
        solid((0.58, 0.58, 4.4), (x, y, 2.3))
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            f("s", 0, R0, 6.05, 0.55, 0.40, 0.80, SAND, 0.0)
            if i not in (5, 6, 17, 18):
                pil("n", 0, -R1, 0.12, 4.95, 0.42, 0.14, ALAB)
            pil("n", 0, -R1, 5.68, 10.5, 0.36, 0.12, ALAB)
            # Triglif sobre cada columna
            many("n", [(k * 0.13, -R0 + 0.31, 4.60, 0.08, 0.05, 0.26) for k in (-1, 0, 1)], DARKS)
        b = tau * i / m
        if i not in (6, 18):
            solid((2.75, 0.5, 10.0), ((R1 + 0.22) * cos(b), (R1 + 0.22) * sin(b), 5.0), b * 180 / pi + 90)
        with group((0, 0, 0), (0, 0, b + pi / 2)):
            f("s", 0, R0, 6.38, 1.50, 0.30, 0.14, SAND, 0.0)
            f("s", 0, R0, 5.72, 1.50, 0.30, 0.10, SAND, 0.0)
            for k in (-1, 0, 1):
                turn([(0.09, 0), (0.05, 0.08), (0.10, 0.22), (0.05, 0.44), (0.08, 0.56)], SAND, (k * 0.40, -R0, 5.76), segs=5)
            if i not in (6, 18):
                if i % 2:
                    f("n", 0, -R1 + 0.03, 1.37, 1.10, 0.06, 2.5, WOODDARK, 0.0)
                    many("n", [(q * 0.27, -R1 + 0.07, 1.37 + k * 0.80, 0.42, 0.06, 0.66) for q in (-1, 1) for k in (-1, 0, 1)], WOODDARK, 0.8)
                    many("n", [(q * 0.66, -R1 + 0.06, 1.38, 0.22, 0.16, 2.6) for q in (-1, 1)] + [(0, -R1 + 0.08, 2.78, 1.70, 0.22, 0.22)], ALAB)
                else:
                    # Fornícula rodona amb un estel
                    oculus("n", 0, -R1, 2.7, 0.50, ALAB, DARKS, 0.12, 14)
                    star_plate("n", 0, -R1 + 0.02, 2.7, 0.24, 0.05, TURQ if i % 4 == 0 else BRASS)
    # Terra: disc empedrat amb un estel de llautó encastat; el fan servir per a les assemblees
    turn([(0, 0.0), (R1 + 0.05, 0.0), (R1 + 0.05, 0.12), (0, 0.12)], ALAB, segs=n, angle=30)
    turn([(R0 - 0.75, 0.10), (R0 - 0.75, 0.135), (0, 0.135)], DARKS, segs=n, angle=30)
    for i in range(16):
        a = tau * i / 16
        add(bar3((2.6 * cos(a), 2.6 * sin(a), 0.135), ((R0 - 0.7) * cos(a), (R0 - 0.7) * sin(a), 0.135), 0.03, 0.18, ALAB, 0.0))
    star_floor(0, 0, 0.14, 2.9, MARBLE, 0.0)
    star_floor(0, 0, 0.16, 1.9, TURQ, 0.012, turn_=0)
    star_floor(0, 0, 0.172, 0.9, BRASS, 0.012)
    solid((2 * R1, 2 * R1 * 0.40, 0.12), (0, 0, 0.06))
    solid((2 * R1 * 0.70, 2 * R1 * 0.72, 0.12), (0, 0, 0.055))
    solid((pw, 2 * R1, 0.12), (0, 0, 0.05))
    # Bancs de marbre en semicercle
    for i in (1, 3, 5, 7, 9, 11, 13, 15):
        a = tau * i / 16
        with group((4.6 * cos(a), 4.6 * sin(a), 0.13), (0, 0, a + pi / 2)):
            f("s", 0, 0, 0.42, 1.7, 0.42, 0.10, MARBLE, 0.0)
            for q in (-1, 1):
                f("s", q * 0.6, 0, 0.18, 0.22, 0.34, 0.38, ALAB, 0.02)
        solid((1.7, 0.42, 0.5), (4.6 * cos(a), 4.6 * sin(a), 0.36), a * 180 / pi + 90)
    anchor("npc", (0, 2.0, 0.17))
    anchor("light", (0, 0, 3.5))
