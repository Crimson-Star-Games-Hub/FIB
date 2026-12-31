"""Zaragoza, fites de pedra i totxo: Aljafería, torre mudèjar i muralla romana; i la torre de l'aigua, que és nova."""
from mathutils import noise

from kit_natura import blades

from zgz_parts import *  # noqa: F401,F403
from zgz_parts import CORNICE, STRING


def round_wall(x, y, r, z1, z0=0.0, mat=COURSE, segs=28, a0=-2.4, a1=2.4, t=0.0):
    """Paret cilíndrica oberta per darrere; els angles es compten des de -Y."""
    n = segs
    pts = [(x + r * sin(a0 + (a1 - a0) * i / n), y - r * cos(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]
    obj = add(prism_xy(pts, z0, z1, mat))
    L._shade(obj, 30.0)
    return pts


def merlon_ring(x, y, r, z, count, a0, a1, w=0.8, h=1.0, t=0.5, mat=ALAB):
    for i in range(count):
        a = a0 + (a1 - a0) * (i + 0.5) / count
        with group((x, y, 0), (0, 0, a)):
            many("s", [(0, r - t / 2, z + h / 2, w, t, h)], mat, back=True)
            add(loft([[(q * k, -r + t / 2 + p * k, zz) for q, p in ((-w / 2 - 0.04, -t / 2 - 0.04), (w / 2 + 0.04, -t / 2 - 0.04), (w / 2 + 0.04, t / 2 + 0.04), (-w / 2 - 0.04, t / 2 + 0.04))] for k, zz in ((1, z + h), (0.12, z + h + 0.34))], "Caputxa", mat))


@asset("ZGZ_Aljaferia", "Aljafería, porta i torrasses", "edifici", "zaragoza", budget=24000)
def aljaferia():
    """Porta de ferradura entre dues torrasses ultrasemicirculars, 24 × 8 m i 10,6 d'alt; pas de 2,9 × 4,3 m i adarb a 7,2 m."""
    X, T, WALK, H = 12.0, 2.4, 7.2, 8.3
    TX, R, TY, TH = 5.6, 2.9, -0.7, 9.4
    w, h, zs = 3.6, 5.2, 2.5
    plain_wall("s", -X, X, 0, WALK, -T, 0, COURSE, [rect_hole(0, 0, w, h)])
    solid((X - 1.45, T, WALK), (-(X + 1.45) / 2, T / 2, WALK / 2))
    solid((X - 1.45, T, WALK), ((X + 1.45) / 2, T / 2, WALK / 2))
    solid((2.9, T, WALK - 4.3), (0, T / 2, (WALK + 4.3) / 2))
    # Arc de ferradura amb dovelles alternes, alfís i finestres geminades a sobre
    curve = arch_panel("s", 0, 0, w, h, zs, "ferradura", -T + 0.002, -0.002, ALAB, inner=2.9, n=28)
    for face, o in (("s", 0.0), ("n", T)):
        cu = Vector((0, zs + 0.7))
        for i in range(2, 26, 1):
            a, b = Vector(curve[i]), Vector(curve[i + 1])
            k = 0.68 if i % 2 else 0.60
            pts = [a, b, b + (b - cu).normalized() * k, a + (a - cu).normalized() * k]
            add(flat(face, [tuple(p) for p in pts], o - 0.04, o + (0.09 if i % 2 else 0.05), ALAB if i % 2 else ARAG, "Dovella"))
        ribbon(face, [(-2.35, 0.0), (-2.35, 5.45), (2.35, 5.45), (2.35, 0.0)], o - 0.02, 0.28, 0.16, ALAB)
        for s in (-1, 1):
            f(face, s * 1.62, o - 0.02, zs - 0.02, 0.42, 0.34, 0.24, ALAB, 0.0)
        for s in (-1, 1):
            c = s * 0.62
            disc(face, c, o + 0.035, 5.85, 0.26, DARK, 8, 0.52)
            ribbon(face, [(c - 0.33, 5.8), (c - 0.33, 6.38)] + [(c - 0.33 * cos(pi * i / 8), 6.38 + 0.33 * sin(pi * i / 8)) for i in range(1, 8)] + [(c + 0.33, 6.38), (c + 0.33, 5.8)], o - 0.02, 0.13, 0.10, ALAB)
        f(face, 0, o + 0.06, 5.72, 2.6, 0.30, 0.14, ALAB, 0.0)
        # Carreus grans fins a mitja alçada, irregulars
        for a, b in (((-X, -8.2), (8.2, X)) if face == "s" else ((-X, -2.6), (2.6, X))):
            ashlar(flat_fn(face, o), a, b, 0, 4.2, STONES, 1.25, 0.52, 3 + int(a), out=(0.0, 0.07))
            ashlar(flat_fn(face, o), a, b, 4.2, WALK - 0.1, STONES, 1.0, 0.42, 8 + int(a), out=(-0.02, 0.05), skip=lambda u, z, r=Random(int(a * 7)): r.random() < 0.04)
    # Torrasses: 270 graus de cilindre encastat al llenç, talús i carreus
    for s in (-1, 1):
        x = s * TX
        round_wall(x, TY, R - 0.05, TH, segs=30, a0=-2.3, a1=2.3)
        skin = round_fn(x, TY, R)
        ashlar(skin, -2.2 * R, 2.2 * R, 0, 4.7, STONES, 1.25, 0.52, 20 + s, out=(0.0, 0.06))
        ashlar(skin, -2.2 * R, 2.2 * R, 4.7, TH - 0.35, STONES, 1.0, 0.45, 30 + s, out=(-0.03, 0.04), skip=lambda u, z, r=Random(5 + s): r.random() < 0.07)
        for z0, z1, g in ((0.0, 0.55, 0.28), (TH - 0.35, TH - 0.02, 0.16)):
            ks = [-2.25 + 4.5 * i / 24 for i in range(25)]
            obj = add(loft([[(x + q * sin(a), TY - q * cos(a), z) for q, z in ((R - 0.1, z0), (R + g, z0), (R + g * 0.8, z1), (R - 0.1, z1))] for a in ks], "Anell", ALAB))
            L._shade(obj, 30.0)
        for a in (-0.9, 0.0, 0.9):
            with group((x, TY, 0), (0, 0, a)):
                many("s", [(0, R + 0.03, 6.0, 0.50, 0.14, 1.70)], ALAB)
                many("s", [(0, R + 0.06, 6.0, 0.15, 0.10, 1.35)], DARK)
        merlon_ring(x, TY, R + 0.05, TH, 13, -2.75, 2.75, 0.80, 0.95)
        round_wall(x, TY, R - 0.4, TH + 0.06, TH - 0.2, ALAB, 24, -pi, pi * 0.96)
        solid((2 * R * 0.72, 2 * R, TH), (x, TY, TH / 2))
        solid((2 * R, 2 * R * 0.72, TH), (x, TY, TH / 2))
        # Focus de la CdE al cap de la torre
        flood((x - s * 0.8, TY - R + 0.62, TH + 0.02), -0.35 * s, 0.45, 1.8)
        anchor("light", (x - s * 0.8, TY - R, TH + 0.4))
    # Coronament del llenç, adarb i escala de darrere
    f("s", 0, 0.02, WALK - 0.12, 2 * X, 0.34, 0.26, ALAB, 0.0)
    for a, b in ((-X, -8.3), (-2.9, 2.9), (8.3, X)):
        f("s", (a + b) / 2, -0.28, WALK + 0.45, b - a, 0.52, 0.95, COURSE, 0.0)
        merlons("s", a + 0.1, b - 0.1, 0.0, WALK + 0.92, 0.5, 0.78, 0.62, 0.85, 0.30, ALAB)
        solid((b - a, 0.52, 1.8), ((a + b) / 2, 0.28, WALK + 0.9))
    box((2 * X, T - 0.5, 0.12), (0, 0.5 + (T - 0.5) / 2, WALK + 0.03), ALAB, 0)
    guard([(-X, T - 0.05), (X - 1.5, T - 0.05)], WALK + 0.09, GREEN, step=2.0)
    solid((2 * X - 1.5, 0.08, 1.1), (-0.75, T - 0.05, WALK + 0.6))
    box((1.45, 2.5, 0.10), (X - 0.75, T + 1.23, WALK + 0.03), GREEND, 0)
    guard([(X - 1.45, T + 2.46), (X - 0.04, T + 2.46), (X - 0.04, T)], WALK + 0.08, GREEN, step=1.4)
    guard([(X - 1.45, T + 0.05), (X - 1.45, T + 1.18)], WALK + 0.08, GREEN, step=1.4)
    solid((1.45, 2.5, 0.12), (X - 0.75, T + 1.23, WALK + 0.02))
    XA, XB, n = X - 1.5, X - 1.5 - 5.7, 21
    # Dos trams d'escala amb replà: el de fora baixa fins a mitja alçada i el de la paret arriba a terra
    for y, za, zb, xa, xb in ((T + 1.85, WALK + 0.08, WALK / 2, XA, XB), (T + 0.62, WALK / 2, 0.0, XB, XA)):
        for i in range(n - 1):
            q = (i + 1) / n
            box((0.29, 1.12, 0.05), (xa + (xb - xa) * (q - 0.5 / n), y, za + (zb - za) * q), GREEND, 0)
        for s in (-1, 1):
            add(bar3((xa, y + s * 0.58, za - 0.05), (xb, y + s * 0.58, zb - 0.05 + (0.1 if zb == 0 else 0)), 0.05, 0.26, GREEN, 0))
            for dz in (0.55, 1.05):
                add(bar3((xa, y + s * 0.58, za + dz), (xb, y + s * 0.58, zb + dz), 0.04, 0.04, GREEN, 0))
            for i in range(5):
                q = i / 4
                z = za + (zb - za) * q
                box((0.04, 0.04, 1.08), (xa + (xb - xa) * q, y + s * 0.58, z + 0.52), GREEN, 0)
        for i in range(10):
            q = (i + 0.5) / 10
            solid((0.57, 1.12, 0.36), (xa + (xb - xa) * q, y, max(0.18, za + (zb - za) * (i + 1) / 10 - 0.02)))
    box((1.3, 2.5, 0.10), (XB - 0.6, T + 1.23, WALK / 2), GREEND, 0)
    solid((1.3, 2.5, 0.12), (XB - 0.6, T + 1.23, WALK / 2 - 0.01))
    guard([(XB, T + 2.46), (XB - 1.22, T + 2.46), (XB - 1.22, T + 0.03)], WALK / 2 + 0.05, GREEN, step=1.3)
    for x, z in ((X - 0.12, WALK), (X - 1.4, WALK), (XB - 0.05, WALK / 2), (XB - 1.2, WALK / 2)):
        for y in (T + 0.12, T + 2.42):
            box((0.12, 0.12, z), (x, y, z / 2), GREEN, 0)
    # Porta d'acer oberta, barrera, rètols
    for s in (-1, 1):
        with group((s * 1.40, T + 0.05, 0), (0, 0, s * -1.35)):
            box((1.42, 0.08, 4.0), (s * -0.71, 0, 2.05), GREEN, 0)
            many("s", [(s * -0.71, 0.05, z, 1.2, 0.05, 0.10) for z in (0.5, 1.6, 2.7, 3.8)] + [(s * -0.71 + q * 0.6, 0.05, 2.05, 0.10, 0.05, 3.6) for q in (-1, 1)], GREEND)
            many("n", [(s * -0.71, 0.05, z, 1.2, 0.05, 0.10) for z in (0.5, 1.6, 2.7, 3.8)], GREEND)
    f("s", 0, 0.14, 5.10 + 0.0, 3.3, 0.06, 0.42, GREEN, 0.0)
    words("s", 0, 0.17, 4.99, "ALJAFERÍA · CUARTEL 2", 0.21, WHITE)
    for s in (-1, 1):
        sheet(lambda a, b, u=s * TX: (u + (a - 0.5) * 1.3, TY - R * cos((a - 0.5) * 1.3 / R) - 0.12 - 0.04 * b * sin(a * 9), 5.0 - 2.7 * b), 6, 6, 0.02, BANNER)
        bar((s * TX - 0.72, TY - R - 0.12, 5.02), (s * TX + 0.72, TY - R - 0.12, 5.02), 0.07, 0.07, GREEND, 0)
        for q in (-0.6, 0.6):
            bar((s * TX + q, TY - R - 0.12, 5.02), (s * TX + q, TY - R + 0.15, 5.02), 0.05, 0.05, GREEND, 0)
        emblem_cde("s", s * TX, -TY + R + 0.13, 4.15, 0.36, WHITE, 0.05)
        bulkhead("s", s * 1.98, 0.0, 3.4, 0.4)
    anchor("door", (0, 0, 0), 0, 2.9, 4.3)
    anchor("npc", (-1.9, -1.6, 0), 0)
    anchor("npc", (1.9, -1.6, 0), 0)
    anchor("sign", (0, -0.2, 5.1))


# --- Mudèjar ----------------------------------------------------------------------

def mix_arches(face, u0, u1, z0, h, n, o, mat, w=0.13, d=0.10):
    """Arcs mixtilinis entrellaçats: cada arc fa dos trams d'ample i arrenca al mig del veí."""
    p = (u1 - u0) / n

    def arch_(c, a, off):
        # Mig perfil: brancal, volta, graó recte, volta i punta
        hp = [(a, 0.0), (a, 0.42), (a * 0.93, 0.52), (a * 0.80, 0.585), (a * 0.62, 0.60), (a * 0.62, 0.70), (a * 0.54, 0.78), (a * 0.40, 0.825), (a * 0.26, 0.835), (a * 0.26, 0.92), (0.0, 1.0)]
        pts = [(c + x, z0 + h * z) for x, z in hp] + [(c - x, z0 + h * z) for x, z in reversed(hp[:-1])]
        ribbon(face, pts, o - 0.02 + off, w, d, mat)
    for i in range(n - 1):
        arch_(u0 + p * (i + 1), p, 0.012 * (i % 2))
    for s, c in ((1, u0), (-1, u1)):
        hp = [(p, 0.0), (p, 0.42), (p * 0.93, 0.52), (p * 0.80, 0.585), (p * 0.62, 0.60), (p * 0.62, 0.70), (p * 0.54, 0.78), (p * 0.40, 0.825), (p * 0.26, 0.835), (p * 0.26, 0.92), (0.03, 0.99)]
        ribbon(face, [(c + s * x, z0 + h * z) for x, z in hp], o - 0.02 + 0.012 * ((n if s < 0 else 0) + 1) % 0.024, w, d, mat)


def sebka(face, u0, u1, z0, z1, n, o, mat, w=0.12, d=0.10):
    """Xarxa de rombes de totxo en relleu."""
    p = (u1 - u0) / n
    rows = max(1, round((z1 - z0) / (p * 1.35)))
    q = (z1 - z0) / rows
    for s in (-1, 1):
        for i in range(-rows, n + rows):
            # Diagonal que puja un tram per filada, retallada al plafó
            a, b = i, i + rows
            ta, tb = max(0, -a), min(rows, n - a)
            if s < 0:
                ta, tb = max(0, i - n + 0), rows
                ta, tb = max(0, i - n), min(rows, i)
            if tb - ta < 1:
                continue
            f0 = (lambda t: a + t) if s > 0 else (lambda t: i - t)
            m = max(1, int(tb - ta))
            pts = []
            for k in range(m + 1):
                t = ta + k
                pts.append((u0 + p * f0(t), z0 + q * t))
            ribbon(face, [pts[0], pts[-1]], o - 0.02 + (0.012 if s > 0 else 0), w, d, mat)


@asset("ZGZ_TorreMudejar", "Torre mudèjar", "edifici", "zaragoza", budget=26000)
def torre_mudejar():
    """Torre campanar de 6,6 m de costat i 31 m: panys d'arcs mixtilinis entrellaçats, rombes i ceràmica verda i blanca."""
    R, H1 = 3.3, 21.6
    door = rect_hole(0, 0, 1.3, 2.9)
    slits = [rect_hole(0, 6.5, 0.4, 1.3), rect_hole(0, 12.9, 0.4, 1.3)]
    twin = [rect_hole(s * 0.95, 16.0, 1.2, 3.3) for s in (-1, 1)]
    shell(-R, R, -R, R, H1, {"s": [door] + slits + twin, "n": slits + twin, "e": slits + twin, "w": slits + twin}, t=0.7, mat=ARAG)
    B, z2, H2 = 2.55, 22.3, 27.6
    shell(-B, B, -B, B, H2, {k: [rect_hole(0, 23.4, 1.7, 3.1)] for k in "snew"}, t=0.5, z0=21.4, mat=ARAG)
    for face in "snew":
        wd = lambda k: 2 * k if face in "sn" else 2 * k - 0.02  # noqa: E731
        # Sòcol de carreu
        for a, b in (((-R - 0.12, -0.9), (0.9, R + 0.12)) if face == "s" else ((-R - (0.12 if face == "n" else -0.0), R + (0.12 if face == "n" else 0.0)),)):
            f(face, (a + b) / 2, R + 0.03, 0.85, b - a, 0.22, 1.7, COURSE, 0.0)
            f(face, (a + b) / 2, R + 0.05, 1.76, b - a, 0.30, 0.14, ALAB, 0.0)
        # Faixes de totxo: cadenats, dents de serra i esquenes de peix entre pisos
        bands = (4.15, 9.65, 14.75, 20.05)
        for z in bands:
            many(face, [(0, R + 0.07, z + dz, wd(R + 0.14), 0.16, 0.10) for dz in (-0.42, 0.42)], ARAG)
            n = 18
            step = 2 * R / n
            many(face, [(-R + step * (i + 0.5), R + 0.05, z + (0.16 if i % 2 else -0.16), step * 0.56, 0.12, 0.26) for i in range(n)], ARAG)
            many(face, [(-R + step * (i + 0.5), R + 0.01, z + (-0.16 if i % 2 else 0.16), step * 0.86, 0.03, 0.27) for i in range(n)], GLAZEG)
        # Pany baix: arcs mixtilinis entrellaçats sobre fons de ceràmica
        f(face, 0, R + 0.0, 6.9, 2 * R - 0.75, 0.03, 3.9, MUDEJAR, 0.0)
        mix_arches(face, -R + 0.45, R - 0.45, 5.05, 3.75, 6, R, ARAG)
        for i in range(7):
            u = -R + 0.45 + (2 * R - 0.9) * i / 6
            x, y, _ = place(face, u, R + 0.04, 0)
            many(face, [(u, R + 0.07, 5.0, 0.26, 0.20, 0.16)], ALAB)
        for i in range(6):
            u = -R + 0.45 + (2 * R - 0.9) * (i + 0.5) / 6
            disc(face, u, R + 0.03, 8.95, 0.17, GLAZEW if i % 2 else GLAZEG, 8)
        # Pany del mig: rombes, amb creus de ceràmica als buits
        f(face, 0, R + 0.0, 12.2, 2 * R - 0.75, 0.03, 3.9, "MAT_KcBrickIndustrial", 0.0)
        sebka(face, -R + 0.45, R - 0.45, 10.35, 14.1, 6, R, ARAG)
        many(face, [(-R + 0.45 + 0.95 * (i + (0.5 if k % 2 else 0.0)), R + 0.02, 10.35 + 0.625 * k * 1.0, 0.24, 0.05, 0.24) for k in range(1, 6) for i in range(0 if k % 2 else 1, 6)], GLAZEW)
        # Finestres bessones apuntades sota un arc cec
        for s in (-1, 1):
            c = arch_panel(face, s * 0.95, 16.0, 1.2, 3.3, 18.0, "apuntat", R - 0.698, R - 0.002, ARAG, n=12)
            arch_band(face, c, R, 0.18, 0.10, MUDEJAR, 2.0)
            disc(face, s * 0.95, R - 0.55, 16.0, 0.58, DARK, 8, 2.0)
            f(face, s * 0.95, R + 0.02, 15.92, 1.5, 0.30, 0.16, ALAB, 0.0)
            f(face, s * 2.45, R + 0.02, 17.55, 0.62, 0.05, 3.1, GLAZEG, 0.0)
            sebka(face, s * 2.45 - 0.31, s * 2.45 + 0.31, 16.05, 19.05, 1, R + 0.03, ARAG, 0.09, 0.08)
        slim = place(face, 0, R - 0.18, 0)
        turn([(0.17, 0), (0.17, 0.14), (0.10, 0.22), (0.10, 1.75), (0.20, 1.95), (0.20, 2.05)], GLAZEW, (slim[0], slim[1], 16.0), segs=10, angle=40)
        for z, u in ((6.5, 0), (12.9, 0)):
            many(face, [(u, R + 0.06, z + 0.65, 0.72, 0.16, 1.62)], ARAG)
            many(face, [(u, R + 0.10, z + 0.65, 0.36, 0.10, 1.26)], DARK)
        # Ràfec de permòdols esglaonats
        for k in range(3):
            many(face, [(0, R + 0.09 + 0.10 * k, 20.75 + 0.24 * k, wd(R + 0.18 + 0.20 * k), 0.20 + 0.20 * k, 0.10)], ARAG)
            m = 14 + k
            many(face, [(-R + 2 * R * (i + 0.5) / m, R + 0.10 + 0.10 * k, 20.87 + 0.24 * k, 0.20, 0.20 + 0.18 * k, 0.15) for i in range(m)], ARAG)
        f(face, 0, R + 0.15, 21.55, wd(R + 0.42), 0.55, 0.14, ALAB, 0.0)
        teeth(face, -R - 0.35, R + 0.35, R + 0.38, 21.6, 0.42, 0.62, 0.50, 0.70, 0.30, ARAG)
        # Cos alt: arc apuntat, faixa vidriada i merlets
        c = arch_panel(face, 0, 23.4, 1.7, 3.1, 24.95, "apuntat", B - 0.498, B - 0.002, ARAG, n=14)
        arch_band(face, c, B, 0.22, 0.12, MUDEJAR, 1.5)
        for s in (-1, 1):
            f(face, s * 1.75, B + 0.02, 24.9, 0.85, 0.06, 2.9, GLAZEG, 0.0)
            sebka(face, s * 1.75 - 0.42, s * 1.75 + 0.42, 23.5, 26.3, 2, B + 0.04, ARAG, 0.09, 0.07)
        many(face, [(0, B + 0.07, z, wd(B + 0.14), 0.18, 0.12) for z in (22.9, 26.75, 27.1)], ARAG)
        many(face, [(-B + 0.34 * (i + 0.5), B + 0.03, 26.93, 0.20, 0.07, 0.20) for i in range(15)], GLAZEW)
        f(face, 0, B + 0.12, 27.6, wd(B + 0.32), 0.5, 0.14, ALAB, 0.0)
        teeth(face, -B - 0.25, B + 0.25, B + 0.30, 27.65, 0.36, 0.52, 0.42, 0.55, 0.26, ARAG)
        f(face, 0, B - 0.1, 23.75, 1.7, 0.08, 0.08, GREEND, 0.0)
        f(face, 0, B - 0.1, 24.15, 1.7, 0.08, 0.08, GREEND, 0.0)
    # Campana, terrat i agulla vidriada
    box((2 * R - 0.6, 2 * R - 0.6, 0.2), (0, 0, 21.45), ARAG, 0)
    box((2 * B - 0.4, 2 * B - 0.4, 0.2), (0, 0, 27.55), ARAG, 0)
    box((4.4, 0.24, 0.28), (0, 0, 26.1), TIMBER, 0)
    turn([(0.58, 0), (0.55, 0.12), (0.40, 0.42), (0.32, 0.82), (0.22, 1.0), (0, 1.05)], "MAT_KcBrassPolished", (0, 0, 25.0), segs=14, angle=50)
    lozenge_dome(0, 0, 27.6, [(1.75, 0.0), (1.55, 0.55), (1.2, 1.15), (0.8, 1.75), (0.40, 2.35), (0.07, 2.9)], (GREENT, WHITET), 8)
    turn([(0, 0), (0.07, 0), (0.18, 0.15), (0.18, 0.28), (0.05, 0.42), (0.03, 1.0), (0, 1.0)], GOLD, (0, 0, 30.4), segs=8, angle=60)
    # Porta, número, llum i escala d'acer: ara és torre de guaita del barri
    curve = arch_panel("s", 0, 0, 1.3, 2.9, 1.95, "apuntat", R - 0.698, R + 0.0, ARAG, n=12)
    arch_band("s", curve, R + 0.02, 0.28, 0.14, ALAB, 1.95)
    many("s", [(0, R - 0.42, 1.4, 1.3, 0.08, 2.8)], GREEN)
    many("s", [(0, R - 0.37, z, 1.05, 0.05, 0.08) for z in (0.5, 1.3, 2.1)], GREEND)
    many("s", [(0.45, R - 0.33, 1.1, 0.05, 0.10, 0.2)], ORANGE)
    anchor("door", (0, -R, 0), 0, 1.2, 2.3)
    inventory_plate("s", 1.75, R + 0.14, 1.35, "CE-0071", 0.075)
    bulkhead("s", -1.6, R - 0.02, 2.4, 0.42)
    flood((B - 0.2, -R + 0.25, 21.52), 0.5, 0.35, 1.6)
    solid((2 * R - 0.1, 2 * R - 0.1, 0.2), (0, 0, 21.45))


@asset("ZGZ_MurallaRomana", "Muralla romana, llenç amb dues torrasses", "ruina", "zaragoza", budget=24000)
def muralla_romana():
    """Tram de 16 m de carreu escantonat amb torrasses semicirculars a x = ±4 (es pot repetir cada 16 m); fins a 7,5 m d'alt."""
    rng = Random(4)
    CORE, OLD = "MAT_KcRubblework", (ALAB,) + ("MAT_KcLimestone",) * 7 + ("MAT_KcLimestoneDark",)
    T, R = 3.0, 2.35
    knots = [(-8, 5.2), (-6.6, 5.6), (-5.4, 6.9), (-2.6, 6.6), (-1.6, 5.0), (0.2, 4.4), (1.6, 4.9), (2.6, 6.2), (4.6, 7.3), (6.2, 6.4), (8, 5.2)]

    def top(u):
        for (a, p), (b, q) in zip(knots, knots[1:]):
            if a <= u <= b:
                return p + (q - p) * (u - a) / (b - a)
        return 5.2

    def rough(x, y, k=1.0):
        """Morter i còdols rentats per la pluja: tres escales de soroll."""
        v = Vector((x, y, 3.1))
        return k * (0.30 * noise.noise(v * 0.9) + 0.17 * noise.noise(v * 2.3) + 0.08 * noise.noise(v * 5.7))

    def crest(u, y):
        """Alçada del nucli desfet; `y` va de 0 (davant) a T (dors)."""
        edge = min(1.0, (8 - abs(u)) / 0.6)
        q = min(y, T - y)
        return top(u) + 0.10 - 0.65 * max(0.0, 1 - q / 0.7) ** 2 - 0.28 * y / T + rough(u, y) * edge
    us = [-8 + 0.25 * i for i in range(65)]
    ys = [T * i / 13 for i in range(14)]
    core = [[place("s", u, 0.0, 0.0)] + [place("s", u, -y, crest(u, y)) for y in ys] + [place("s", u, -T, 0.0)] for u in us]
    L._shade(add(loft(core, "Nucli", CORE)), 55.0)
    ashlar(flat_fn("s", 0.03), -8, 8, 0, 7.0, OLD, 1.15, 0.58, 11, top=lambda u: top(u) - 0.05, out=(0.0, 0.14), gap=0.035, depth=0.4, skip=lambda u, z: abs(abs(u) - 4) < 2.2)
    ashlar(flat_fn("n", T + 0.02), -8, 8, 0, 6.6, OLD, 1.15, 0.58, 12, top=lambda u: top(u) - 0.9, out=(-0.02, 0.10), gap=0.035, skip=lambda u, z, r=Random(9): z > 1.8 and r.random() < 0.16)
    for x, h, seed in ((-4, 6.7, 5), (4, 7.1, 6)):
        def cap(u, h=h, x=x):
            return h - 0.55 * abs(sin(u * 1.1 + x)) - (0.9 if u * x < -8 else 0)
        round_wall(x, 0.2, R - 0.08, h - 0.6, mat=CORE, segs=22, a0=-1.75, a1=1.75)
        ashlar(round_fn(x, 0.2, R), -1.66 * R, 1.66 * R, 0, 7.4, OLD, 1.05, 0.58, seed, top=cap, out=(0.0, 0.12), gap=0.035, depth=0.4)
        solid((2 * R * 0.95, 1.7, h - 0.5), (x, -0.85, (h - 0.5) / 2))
        solid((R, 0.7, h - 0.5), (x, -R + 0.35 + 0.2, (h - 0.5) / 2))
        # Coronament desfet: munt de morter arrodonit, amb pocs carreus solts
        def mound(d, a, h=h, x=x):
            return h - 0.62 + 0.42 * (1 - (d / R) ** 2) + rough(x + d * cos(a), d * sin(a)) * min(1.0, (R - d) / 0.4 + 0.15)
        rings = [[(x + d * cos(a), 0.2 + d * sin(a), mound(d, a)) for a in [tau * k / 36 for k in range(36)]] for d in (R - 0.10, R - 0.35, 1.7, 1.35, 1.0, 0.65, 0.3, 0.04)]
        L._shade(add(loft([[(p[0], p[1], h - 1.2) for p in rings[0]]] + rings, "Munt", CORE)), 55.0)
        for i in range(4):
            a, q = -1.1 + 0.75 * i + rng.uniform(-0.2, 0.2), rng.uniform(1.2, R - 0.55)
            add(chunk(rng, (0.62, 0.50, 0.36), OLD[i], (x + q * sin(a), 0.2 - q * cos(a), mound(q, a - pi / 2) + 0.05), rough=0.03))
        for i in range(34):
            a, q, k = rng.uniform(0, tau), (R - 0.3) * rng.random() ** 0.5, rng.uniform(0.10, 0.21)
            add(chunk(rng, (k * 1.05, k, k * 0.8), OLD[i % 9], (x + q * cos(a), 0.2 + q * sin(a), mound(q, a) - k * 0.05)))
    for i in range(90):                                            # còdols del farciment, mig enterrats
        u, y, k = rng.uniform(-7.7, 7.7), rng.uniform(0.35, T - 0.15), rng.uniform(0.10, 0.21)
        add(chunk(rng, (k * 1.05, k, k * 0.8), OLD[i % 9], (u, y, crest(u, y) - k * 0.18)))
    for i in range(5):
        u, y = -6.8 + 3.1 * i, rng.uniform(0.9, 1.9)
        add(chunk(rng, (0.66, 0.52, 0.36), OLD[i], (u, y, crest(u, y) + 0.05), rough=0.03))
    tufts = []                                                     # herba seca arrelada al cim
    for i in range(34):
        if i % 3:
            u, y = rng.uniform(-7.6, 7.6), rng.uniform(0.3, T - 0.3)
            base = Vector((u, y, crest(u, y) - 0.02))
        else:
            x, h, a, d = (-4, 6.7, rng.uniform(pi, tau), rng.uniform(0.6, R - 0.4)) if i % 2 else (4, 7.1, rng.uniform(pi, tau), rng.uniform(0.6, R - 0.4))
            base = Vector((x + d * cos(a), 0.2 + d * sin(a), h - 0.62 + 0.42 * (1 - (d / R) ** 2) + rough(x + d * cos(a), d * sin(a)) * min(1.0, (R - d) / 0.4 + 0.15) - 0.03))
        for _ in range(9):
            q, ln = rng.uniform(0, tau), rng.uniform(0.18, 0.46)
            side, lean = Vector((-sin(q), cos(q), 0)) * 0.012, Vector((cos(q), sin(q), 0)) * ln * rng.uniform(0.15, 0.55)
            mid = base + lean * 0.35 + Vector((0, 0, ln * 0.55))
            tufts.append((base, mid - side, base + lean + Vector((0, 0, ln)), mid + side))
    blades(tufts[::2], "MAT_KcDryLeaf")
    blades(tufts[1::2], "MAT_KcLeafLight")
    # Sòcol modern i consolidació: faldó de formigó, pany refet amb la data, tirants i barana
    f("s", 0.15, 0.03, 3.05, 2.30, 0.26, 2.1, PATCH, 0.0)
    f("s", 0.15, 0.17, 3.55, 1.5, 0.02, 0.42, PATCH, 0.0)
    words("s", 0.15, 0.17, 3.45, "R-2094", 0.24, GREEND, 0.02)
    for u in (-0.75, 1.05):
        for z in (2.3, 3.75):
            turn([(0, 0), (0.17, 0), (0.17, 0.04), (0.06, 0.07), (0.05, 0.12), (0, 0.12)], GREEND, place("s", u, 0.15, z), (pi / 2, 0, 0), 8, 30)
    for s in (-1, 1):
        x = s * 4
        for z in (2.4, 4.7):                                         # cèrcols d'acer a la torrassa
            ks = [-1.50 + 3.0 * i / 18 for i in range(19)]
            obj = add(loft([[(x + q * sin(a), 0.2 - q * cos(a), z + dz) for q, dz in ((R + 0.05, -0.07), (R + 0.155, -0.07), (R + 0.155, 0.07), (R + 0.05, 0.07))] for a in ks], "Cercol", GREEND))
            L._shade(obj, 40.0)
            for q in (-1, 1):
                f("s", x + q * (R + 0.06), 0.0, z, 0.30, 0.44, 0.30, GREEN, 0.0)
        flood((x * 0.0 + s * 1.7, -1.5, 0.10), pi, 0.55, 1.4)
        anchor("light", (s * 1.7, -1.4, 0.8))
    for s in (-1, 1):
        box((0.6, 0.6, 0.14), (s * 1.7, -1.5, 0.05), CON, 0.0)
    box((0.09, 0.09, 1.15), (0.0, -1.7, 0.57), GREEN, 0)
    with group((0, -1.72, 1.2), (-0.5, 0, 0)):
        box((1.0, 0.04, 0.62), (0, 0, 0), GREEN, 0.0)
        words("s", 0, 0.022, 0.12, "MURALLA DE", 0.085, WHITE, 0.01)
        words("s", 0, 0.022, -0.01, "CAESARAUGUSTA", 0.085, WHITE, 0.01)
        words("s", 0, 0.022, -0.20, "SIGLO I · CE-0009", 0.06, WHITE, 0.01)
    anchor("sign", (0, -1.8, 1.2))
    solid((16, T, 4.6), (0, T / 2, 2.3))


# --- Torre de l'aigua -----------------------------------------------------------------

@asset("ZGZ_TorreAgua", "Torre de l'aigua", "edifici", "zaragoza", budget=22000)
def torre_agua():
    """Gota de 34 m de lamel·les d'acer girades al voltant d'un dipòsit de vidre, sobre tres peus de formigó; hi arriba una canonada a z = 6,25."""
    Z0, H, RM = 4.2, 28.6, 5.0

    def prof(t):
        # Gota dreta: panxa a un quart de l'alçada i punta llarga
        return RM * (sin(pi * min(1.0, t / 0.52) / 2) ** 0.62 if t < 0.26 else (1 - ((t - 0.26) / 0.74) ** 1.45) ** 1.02 * 0.99999) * (1.0 if t >= 0.26 else 1.0)
    kmax = sin(pi * 0.5 / 2) ** 0.62

    def rad(t):
        return max(0.05, RM * (sin(pi * (t / 0.52) / 2) / sin(pi / 4)) ** 0.62 if t < 0.26 else RM * (1 - ((t - 0.26) / 0.74) ** 1.7) ** 1.1)
    del prof, kmax
    n, m, twist = 30, 15, 1.25
    for i in range(n):
        rows = []
        for k in range(m + 1):
            t = 0.012 + 0.978 * k / m
            a = tau * i / n + twist * t
            r, z = rad(t), Z0 + H * t
            d = Vector((cos(a), sin(a), 0))
            s = Vector((-sin(a), cos(a), 0))
            wide = 0.10 + 0.36 * min(1.0, r / RM)
            # Cada lamel·la va una mica encarada, com una persiana
            e = (d * 0.80 + s * 0.60)
            q = Vector((s.x, s.y, 0)) * 0.80 - d * 0.60
            c = d * r + Vector((0, 0, z))
            rows.append([c - e * wide * 0.5 - q * 0.03, c + e * wide * 0.5 - q * 0.03, c + e * wide * 0.5 + q * 0.03, c - e * wide * 0.5 + q * 0.03])
        obj = add(loft(rows, "Lamella", WHITE if i % 3 else GREEN))
        L._shade(obj, 40.0)
    # Anells que lliguen les lamel·les
    for k in range(11):
        t = 0.05 + 0.083 * k
        r = rad(t)
        turn([(r - 0.26, -0.05), (r + 0.02, -0.05), (r + 0.02, 0.05), (r - 0.26, 0.05), (r - 0.26, -0.05)], GREEND, (0, 0, Z0 + H * t), segs=30, angle=30)
    # Dipòsit de vidre amb l'aigua a dins i columna central de formigó
    turn([(rad(0.03 + 0.62 * k / 10) * 0.80, Z0 + H * (0.03 + 0.62 * k / 10)) for k in range(11)] + [(0, Z0 + H * 0.65)], WATERG, segs=28, angle=60)
    turn([(0.62, 0), (0.62, Z0 + H * 0.93), (0, Z0 + H * 0.93)], CON, segs=14, angle=40)
    for k in range(4):
        z = Z0 + H * (0.16 + 0.13 * k)
        turn([(0.6, z - 0.08), (1.1, z), (0.6, z + 0.08)], LAMP, segs=16, angle=30)
    # Mirador: anell calat a la panxa amb barana
    zr = Z0 + H * 0.26
    turn([(RM + 0.05, -0.12), (RM + 1.15, -0.05), (RM + 1.15, 0.08), (RM - 0.1, 0.08)], CON, (0, 0, zr), segs=36, angle=30)
    for i in range(12):
        a = tau * i / 12
        d = Vector((cos(a), sin(a), 0))
        add(bar3(d * (rad(0.17) - 0.05) + Vector((0, 0, Z0 + H * 0.17)), d * (RM + 1.0) + Vector((0, 0, zr - 0.08)), 0.12, 0.16, GREEN, 0))
        add(bar3(d * (RM + 1.08) + Vector((0, 0, zr)), d * (RM + 1.08) + Vector((0, 0, zr + 1.08)), 0.05, 0.05, GREEN, 0))
    for z, r in ((1.08, 0.035), (0.58, 0.022)):
        turn([(RM + 1.08 - r, z - r), (RM + 1.08 + r, z - r), (RM + 1.08 + r, z + r), (RM + 1.08 - r, z + r), (RM + 1.08 - r, z - r)], GREEN, (0, 0, zr), segs=36, angle=30)
    # Agulla amb llum de cim
    turn([(0.34, 0), (0.34, 0.5), (0.12, 1.0), (0.05, 2.6), (0, 2.6)], WHITE, (0, 0, Z0 + H * 0.95), segs=10, angle=30)
    ball(0.16, (0, 0, Z0 + H * 0.95 + 2.65), "MAT_KcSignalRed", segs=8)
    # Peu: tres pantalles corbes, anell de càrrega, vas i vestíbul rodó amb porta
    turn([(0, 0), (6.6, 0), (6.6, 0.18), (6.3, 0.18), (6.3, 0.34), (0, 0.34)], CON, segs=40, angle=25)
    solid((13.0, 9.2, 0.18), (0, 0, 0.09))
    solid((9.2, 13.0, 0.18), (0, 0, 0.09))
    solid((12.4, 8.6, 0.16), (0, 0, 0.26))
    solid((8.6, 12.4, 0.16), (0, 0, 0.26))
    turn([(2.0, 3.6), (3.0, 3.5), (3.6, 4.3), (3.6, 4.75), (3.2, 4.95), (2.0, 4.95)], CON, segs=36, angle=30)
    for i in range(6):
        a = tau * i / 6  # la porta (-Y) queda entre dos peus
        with group((0, 0, 0), (0, 0, a)):
            add(loft([[(x, y, z) for x, y in ((p, -t), (q, -t * 0.55), (q, t * 0.55), (p, t))] for p, q, t, z in ((2.2, 5.9, 0.34, 0.3), (2.2, 5.0, 0.32, 1.6), (2.2, 4.1, 0.30, 3.0), (2.2, 3.55, 0.28, 4.4))], "Peu", CON))
        d = Vector((cos(a), sin(a), 0))
        solid((1.4, 1.4, 4.3), tuple(d * 3.2 + Vector((0, 0, 2.2))))
        solid((0.9, 0.9, 1.3), tuple(d * 5.0 + Vector((0, 0, 0.9))))
    turn([(2.35, 0.34), (2.35, 3.7)], GLASS, segs=24, angle=40)
    for z in (0.42, 2.6, 3.55):
        turn([(2.34, z - 0.06), (2.42, z - 0.06), (2.42, z + 0.06), (2.34, z + 0.06)], GREEND, segs=24, angle=30)
    for i in range(24):
        a = tau * (i + 0.5) / 24
        box((0.05, 0.05, 3.3), (2.38 * cos(a), 2.38 * sin(a), 2.0), GREEND, 0)
    solid((4.3, 4.3, 3.4), (0, 0, 2.0))
    f("s", 0, 2.45, 1.52, 1.75, 0.55, 2.36, GREEN, 0.0)
    many("s", [(s * 0.36, 2.74, 1.42, 0.66, 0.05, 2.1) for s in (-1, 1)], GLASS)
    f("s", 0, 2.62, 2.92, 2.9, 1.0, 0.16, CON, 0.0)
    words("s", 0, 3.12, 2.865, "TORRE DEL AGUA", 0.12, GREEND, 0.02)
    anchor("door", (0, -2.75, 0.34), 0, 1.4, 2.1)
    anchor("light", (0, -3.3, 2.7))
    # Alimentació: canonada que entra des de +X a la cota de l'aqüeducte
    cyl(0.55, 6.0, (4.6, 0.40, 6.25), GREEN, AXIS["x"], 22)
    flange((7.56, 0.40, 6.25), "x", 0.55, 0.08, GREEND, 14, 0.10, -1)
    flange((5.6, 0.40, 6.25), "x", 0.55, 0.10, GREEND, 10)
    box((0.5, 0.9, 5.4), (6.3, 0.40, 2.95), CON, 0.03)
    box((0.7, 1.3, 0.3), (6.3, 0.40, 5.6), CON, 0.02)
    solid((0.6, 1.2, 5.6), (6.3, 0.40, 2.9))
    pipe([(0, 0, 5.2), (0, 0, 5.9), (1.5, 0.40, 6.25), (2.2, 0.40, 6.25)], 0.5, GREEN, 0.5, 14, 3)
    solid((8.4, 8.4, 14.0), (0, 0, Z0 + 1.2 + 7.0))
    solid((4.6, 4.6, 8.0), (0, 0, Z0 + 20.0))
    anchor("light", (0, -5.8, zr + 1.2))
