"""Estàtues esculpides amb `sdf_sculpt.py`: cada funció torna una malla sola, a l'origen i mirant a -Y.

Es fan una vegada i es col·loquen amb `posa()`. Cap peça no hi ha de posar boles ni tubs pel seu compte:
si falta un animal o una figura, s'afegeix aquí.
"""
from random import Random
from math import atan2
from sdf_sculpt import *


def posa(obj, loc, yaw=0.0, s=1.0, tilt=0.0):
    obj.location, obj.rotation_euler, obj.scale = loc, (tilt, 0, yaw), (s, s, s)
    return obj


def twin(obj):
    """Còpia d'una estàtua ja feta, per posar-la en un altre lloc."""
    out = obj.copy()
    out.data = obj.data.copy()
    bpy.context.scene.collection.objects.link(out)
    return out


def _lock(s, root, flow, ln, r, curl=0.0, k=0.010, lift=0.010):
    """Ble de cabell: surt de la pell, la segueix cap a `flow` i acaba en punta."""
    n = s.normal(root)
    d = (flow - n * flow.dot(n))
    if d.length < 1e-4:
        return
    d.normalize()
    side = n.cross(d)
    pts, rr = [], []
    for i in range(4):
        t = i / 3
        p = root + d * ln * t + side * curl * ln * sin(t * 2.6) + n * (lift * sin(t * pi) + 0.004 - 0.016 * t)
        # Es torna a enganxar a la pell perquè no quedi a l'aire.
        h = s.at(p)
        if h > lift * 1.6:
            p = p - s.normal(p) * (h - lift * 1.2)
        pts.append(p)
        rr.append(r * (0.55, 1.0, 0.72, 0.16)[i])
    s.path(pts, rr, k, smooth=3)


def _locks(s, rows, seed):
    """Files de blens: (centre, eix de mirada, obertura, direcció, quants, llarg, gruix)."""
    rng = Random(seed)
    for origin, dirs, flow, ln, r in rows:
        for d in dirs:
            p = s.skin(Vector(origin) + Vector(d) * 1.2, -Vector(d), 1.4)
            if p is not None:
                _lock(s, p, flow(p) if callable(flow) else Vector(flow), ln * rng.uniform(0.75, 1.2), r * rng.uniform(0.85, 1.15), rng.uniform(-0.28, 0.28))


def _paw(s, x, y, z, w=1.0, toes=4, yaw=0.0):
    """Grapa amb els dits separats i les ungles."""
    for q in (1,):
        s.ell((x, y - 0.015, z + 0.055), (0.072 * w, 0.080 * w, 0.062), k=0.03)
    for i in range(toes):
        u = (i - (toes - 1) / 2) / (toes / 2)
        tx, ty = x + u * 0.062 * w, y - 0.070 * w + 0.022 * abs(u)
        s.ell((tx, ty, z + 0.040), (0.023 * w, 0.046 * w, 0.036), k=0.012)
        s.path([(tx, ty - 0.036, z + 0.040), (tx, ty - 0.062, z + 0.022)], (0.010, 0.003), k=0.006)
        if i:
            m = x + ((i - 0.5) - (toes - 1) / 2) / (toes / 2) * 0.062 * w
            s.path([(m, ty - 0.05, z + 0.075), (m, ty + 0.035, z + 0.092)], (0.006, 0.003), k=0.010, cut=True)


def _eye(s, x, y, z, r, brow=1.0, k=0.008):
    """Ull amb conca, globus i parpelles, als dos costats."""
    s.ell((x, y, z), (r * 1.5, r * 1.3, r * 1.05), k=0.012, cut=True, mirror=True)
    s.ell((x * 0.93, y + r * 0.45, z), (r * 0.98, r * 1.05, r * 0.98), k=0.002, mirror=True)
    s.path([(x - r * 1.5, y - r * 0.45, z - r * 0.1), (x - r * 0.1, y - r * 0.75, z + r * 0.85), (x + r * 1.45, y + r * 0.45, z + r * 0.1)], (r * 0.20, r * 0.34, r * 0.18), k=k, mirror=True)
    s.path([(x - r * 1.4, y - r * 0.45, z - r * 0.2), (x, y - r * 0.55, z - r * 0.85), (x + r * 1.4, y + r * 0.45, z)], (r * 0.14, r * 0.22, r * 0.14), k=k, mirror=True)


def lion(mat, tris=11000, step=1.0):
    """Lleó plantat de 2,1 m de llarg i 1,5 d'alt, amb la grenya en blens i la boca entreoberta. `step` avança l'esquerra."""
    s = Sculpt((-0.50, -1.50, 0.0), (0.50, 1.32, 1.72), 0.0115)
    s.k = 0.07
    # Tronc: caixa del pit, ventre recollit i gropa
    s.ell((0, -0.30, 0.88), (0.215, 0.44, 0.285), (0.06, 0, 0))
    s.cap((0, -0.02, 0.86), (0, 0.50, 0.90), 0.205, 0.170, 0.12)
    s.ell((0, 0.62, 0.90), (0.185, 0.27, 0.225), (-0.1, 0, 0), 0.10)
    s.path([(0, -0.55, 1.08), (0, -0.20, 1.075), (0, 0.22, 1.02), (0, 0.55, 1.06), (0, 0.82, 0.98)], (0.10, 0.10, 0.085, 0.095, 0.06), 0.09)
    s.ell((0, -0.62, 0.86), (0.19, 0.20, 0.27), None, 0.10)
    s.path([(0.10, 0.30, 0.71), (0.165, 0.42, 0.80)], (0.05, 0.03), 0.05, mirror=True)     # plec de l'engonal
    # Potes del davant
    for q, dy in ((1, -0.15 * step), (-1, 0.10 * step)):
        s.ell((q * 0.185, -0.48, 0.90), (0.085, 0.17, 0.235), (0.30, 0, 0), 0.05)
        s.ell((q * 0.215, -0.56, 0.78), (0.070, 0.105, 0.13), (-0.2, 0, 0), 0.045)
        el = (q * 0.195, -0.385 + dy * 0.25, 0.585)
        wr = (q * 0.180, -0.46 + dy, 0.215)
        s.path([(q * 0.20, -0.52, 0.76), el], (0.125, 0.100), 0.05)
        s.ell((el[0], el[1] + 0.045, el[2] + 0.02), (0.045, 0.05, 0.065), None, 0.035)
        s.path([el, (q * 0.190, (el[1] + wr[1]) / 2 - 0.018, 0.42), wr], (0.104, 0.092, 0.068), 0.03)
        s.path([(q * 0.235, el[1] - 0.02, 0.55), (q * 0.222, el[1] + dy * 0.3 - 0.02, 0.38)], (0.030, 0.012), 0.025)
        s.ell((wr[0], wr[1] - 0.008, wr[2]), (0.074, 0.072, 0.060), None, 0.025)
        s.cap(wr, (wr[0], wr[1] - 0.030, 0.075), 0.068, 0.072, 0.03)
        _paw(s, wr[0], wr[1] - 0.065, 0.0, 1.45)
    # Potes del darrere
    for q, dy in ((1, 0.13 * step), (-1, -0.10 * step)):
        s.ell((q * 0.160, 0.64, 0.78), (0.095, 0.205, 0.265), (0.28, 0, 0), 0.06)
        kn = (q * 0.190, 0.47 + dy * 0.35, 0.555)
        hk = (q * 0.172, 0.80 + dy, 0.335)
        s.path([(q * 0.180, 0.60, 0.74), kn], (0.160, 0.108), 0.06)
        s.ell((kn[0], kn[1] - 0.018, kn[2]), (0.056, 0.050, 0.062), None, 0.035)
        s.path([kn, (q * 0.184, (kn[1] + hk[1]) / 2 + 0.03, 0.455), hk], (0.104, 0.094, 0.056), 0.035)
        s.path([(q * 0.172, 0.80, 0.66), (q * 0.172, hk[1] + 0.025, 0.46), (hk[0], hk[1] + 0.035, hk[2] + 0.02)], (0.045, 0.022, 0.026), 0.03)
        s.ell((hk[0], hk[1] + 0.022, hk[2]), (0.050, 0.052, 0.056), None, 0.022)
        s.cap(hk, (hk[0], hk[1] - 0.075, 0.085), 0.056, 0.064, 0.025)
        _paw(s, hk[0], hk[1] - 0.125, 0.0, 1.35)
    # Cua amb floc
    s.path([(0, 0.86, 0.98), (0.02, 1.02, 0.88), (0.07, 1.10, 0.62), (0.11, 1.10, 0.38), (0.15, 1.17, 0.24)], (0.052, 0.036, 0.027, 0.024, 0.026), 0.04)
    for i in range(7):
        a = tau * i / 7
        s.path([(0.13 + 0.018 * cos(a), 1.13 + 0.018 * sin(a), 0.33), (0.155 + 0.045 * cos(a), 1.175 + 0.045 * sin(a), 0.22), (0.185 + 0.012 * cos(a), 1.235 + 0.012 * sin(a), 0.115)], (0.014, 0.022, 0.005), 0.012)
    # Coll i volum de la grenya
    s.cap((0, -0.52, 1.02), (0, -0.90, 1.24), 0.215, 0.175, 0.10)
    s.ell((0, -0.78, 1.17), (0.270, 0.235, 0.335), (0.25, 0, 0), 0.06)
    s.ell((0, -0.70, 0.90), (0.215, 0.185, 0.290), (-0.1, 0, 0), 0.07)
    s.ell((0, -0.50, 1.10), (0.200, 0.290, 0.150), (-0.05, 0, 0), 0.07)
    # Blens: del clatell i de la cara cap enrere i avall, per files que se solapen
    flow = lambda p: Vector((p.x * 0.9, 0.62 if p.z > 0.95 else 0.18, -0.55 - 0.7 * max(0.0, 1.15 - p.z)))
    rows = []
    for j, y in enumerate((-0.28, -0.38, -0.48, -0.58, -0.68, -0.78, -0.87)):
        n = 15 if y > -0.5 else 19
        low = -0.15 if y > -0.45 else -0.95
        rows.append(((0, y, 1.06), [(cos(a), 0.0, sin(a)) for a in [low + (pi - 2 * low) * (i + 0.5 * (j % 2)) / n for i in range(n + 1)]], flow, 0.20, 0.030))
    for j, z in enumerate((0.66, 0.76, 0.86, 0.96, 1.05)):       # davantera del pit
        rows.append(((0, -0.66, z), [(sin(a), -cos(a), 0.0) for a in [-1.25 + 2.5 * (i + 0.5 * (j % 2)) / 9 for i in range(10)]], lambda p: Vector((p.x * 0.5, -0.05, -1.0)), 0.17, 0.027))
    _locks(s, rows, 7)
    # Cap: crani ample, musell curt i quadrat, galtes i barra. `m` escurça el musell sense tocar-ne les peces
    m = lambda y: -1.06 + (y + 1.06) * 0.66
    s.ell((0, -0.995, 1.325), (0.142, 0.150, 0.135), (0.15, 0, 0), 0.05)
    s.ell((0.088, -1.040, 1.262), (0.064, 0.088, 0.074), (0, 0, 0.3), 0.04, mirror=True)
    s.cap((0, -1.06, 1.330), (0, m(-1.27), 1.292), 0.068, 0.056, 0.045)
    s.ell((0.045, m(-1.245), 1.228), (0.055, 0.066, 0.060), (0, 0, 0.15), 0.022, mirror=True)
    s.ell((0, m(-1.19), 1.235), (0.085, 0.085, 0.060), None, 0.035)
    s.path([(0.0, -1.04, 1.150), (0, m(-1.17), 1.128), (0, m(-1.26), 1.138)], (0.082, 0.064, 0.050), 0.03)
    s.path([(0.098, -1.01, 1.180), (0.062, m(-1.17), 1.138), (0, m(-1.28), 1.140)], (0.034, 0.028, 0.024), 0.025, mirror=True)
    s.ell((0, m(-1.22), 1.176), (0.074, 0.092, 0.019), (0.10, 0, 0), 0.008, cut=True)       # boca
    for x, y, z, ln in ((0.043, m(-1.315), 1.206, -0.044), (0.036, m(-1.29), 1.150, 0.036)):       # ullals
        s.path([(x, y, z), (x * 0.97, y - 0.004, z + ln)], (0.012, 0.004), 0.004, mirror=True)
    s.path([(0.033, m(-1.325), 1.318), (0, m(-1.345), 1.322)], (0.021, 0.025), 0.014, mirror=True)      # nas
    s.cap((0, m(-1.35), 1.302), (0, m(-1.335), 1.245), 0.016, 0.009, 0.012)
    s.path([(0, m(-1.385), 1.280), (0, m(-1.36), 1.205)], (0.007, 0.007), 0.006, cut=True)
    s.ell((0.026, m(-1.37), 1.308), (0.013, 0.016, 0.008), (0, 0, -0.5), 0.005, cut=True, mirror=True)
    s.path([(0.018, -1.120, 1.418), (0.066, -1.132, 1.400), (0.118, -1.065, 1.370)], (0.026, 0.032, 0.020), 0.022, mirror=True)       # celles
    s.path([(0.026, -1.130, 1.365), (0.030, m(-1.25), 1.332)], (0.019, 0.014), 0.02, mirror=True)
    s.path([(0, -1.00, 1.468), (0, -1.128, 1.408)], (0.010, 0.008), 0.018, cut=True)
    _eye(s, 0.070, -1.128, 1.348, 0.0215)
    for i in range(4):      # solcs dels bigotis
        for j in range(3):
            s.ell((0.084 + 0.004 * j, m(-1.285) + 0.018 * i, 1.216 + 0.017 * j), (0.004, 0.004, 0.004), None, 0.007, cut=True, mirror=True)
    # Orelles i grenya que emmarca la cara
    s.ell((0.128, -0.960, 1.455), (0.052, 0.030, 0.056), (-0.2, 0.45, 0.35), 0.022, mirror=True)
    s.ell((0.133, -0.992, 1.457), (0.033, 0.022, 0.037), (-0.2, 0.45, 0.35), 0.010, cut=True, mirror=True)
    for ring, (rad, y, ln, n) in enumerate(((0.150, -1.005, 0.17, 21), (0.185, -0.945, 0.19, 23), (0.225, -0.880, 0.20, 25))):
        for i in range(n):
            a = tau * (i + 0.5 * (ring % 2)) / n
            if ring == 0 and sin(a) < -0.75:
                continue
            p = Vector((rad * 0.96 * cos(a), y, 1.285 + rad * 1.02 * sin(a)))
            d = Vector((cos(a), 0.75, sin(a) - 0.30)).normalized()
            w = Vector((-sin(a), 0, cos(a))) * 0.05 * (1 if (i + ring) % 3 else -1)
            s.path([p, p + d * ln * 0.45 + w * 0.6, p + d * ln * 0.8 + w + Vector((0, 0.03, -0.03)), p + d * ln + Vector((0, 0.06, -0.075))], (0.024, 0.035, 0.022, 0.006), 0.012, smooth=3)
    for j, (y, z, ln) in enumerate(((-1.10, 1.10, 0.12), (-1.03, 1.06, 0.19), (-0.97, 1.03, 0.22))):      # barba
        for i in range(5 + j):
            x = (i - (4 + j) / 2) * 0.034
            s.path([(x, y + 0.5 * abs(x), z), (x * 1.15, y - 0.012 + 0.5 * abs(x), z - ln * 0.5), (x * 0.9 + 0.012 * (-1) ** i, y + 0.045 + 0.4 * abs(x), z - ln)], (0.022, 0.025, 0.006), 0.012)
    s.plane_cut(0.0)
    # Cos més curt: el bronze clàssic és compacte
    obj = s.mesh("Lleo", mat, tris, focus=[((0, -1.14, 1.27), 0.24)])
    for v in obj.data.vertices:
        v.co.y = -0.5 + (v.co.y + 0.5) * 0.88 if v.co.y > -0.5 else v.co.y
    return obj


# --- Cavall encabritat -------------------------------------------------------------------------

def _hoof(s, top, tip, r):
    """Travador i peülla: `top` és el menudillo i `tip` la punta de la peülla."""
    a, b = Vector(top), Vector(tip)
    d = (b - a).normalized()
    m = a.lerp(b, 0.50)
    s.ell(a, (r * 1.05, r * 1.15, r * 1.15), k=0.02)
    s.path([a, m], (r * 0.80, r * 0.95), k=0.02)
    s.path([m + d * 0.012, b], (r * 1.22, r * 1.55), k=0.006)
    s.path([m + d * 0.008 + Vector((-r, 0, 0)), m + d * 0.008 + Vector((r, 0, 0))], (r * 0.75, r * 0.75), k=0.012)


def horse(mat, rear=0.80, turn_=0.25, lead=1, tris=9000):
    """Cavall encabritat `rear` radiants, 1,6 m de creu. `turn_` gira el coll i `lead` diu quina pota va al davant."""
    s = Sculpt((-0.75, -1.75, 0.0), (0.75, 1.55, 2.95), 0.0145)
    hip = Vector((0, 0.55, 1.10))
    body = Matrix.Translation(hip) @ Matrix.Rotation(-rear, 4, "X") @ Matrix.Translation(-hip)
    s.M, s.k = body, 0.09
    # Tronc
    s.ell((0, 0.02, 1.16), (0.262, 0.56, 0.285), (-0.05, 0, 0))
    s.ell((0, -0.46, 1.15), (0.225, 0.27, 0.315), (0.2, 0, 0))
    s.ell((0.075, -0.64, 1.06), (0.115, 0.115, 0.165), None, 0.05, mirror=True)
    s.ell((0.085, 0.56, 1.22), (0.180, 0.31, 0.250), (-0.2, 0, 0), 0.07, mirror=True)
    s.path([(0, -0.50, 1.44), (0, -0.20, 1.44), (0, 0.15, 1.40), (0, 0.45, 1.47), (0, 0.72, 1.36)], (0.07, 0.06, 0.06, 0.07, 0.06), 0.09)
    s.ell((0.175, -0.42, 1.16), (0.085, 0.16, 0.285), (0.45, 0, 0), 0.05, mirror=True)
    s.path([(0.17, 0.30, 0.94), (0.20, 0.22, 1.10)], (0.05, 0.03), 0.06, mirror=True)
    # Coll i cap girats
    piv = Vector((0, -0.55, 1.35))
    s.M = body @ Matrix.Translation(piv) @ Matrix.Rotation(turn_, 4, "Z") @ Matrix.Rotation(rear * 0.55, 4, "X") @ Matrix.Translation(-piv)
    s.path([(0, -0.44, 1.24), (0, -0.70, 1.50), (0, -0.86, 1.76), (0, -0.96, 1.93)], (0.235, 0.180, 0.135, 0.105), 0.08, flat=(0, 0.78))
    s.path([(0, -0.34, 1.46), (0, -0.56, 1.70), (0, -0.76, 1.92), (0, -0.92, 2.01)], (0.07, 0.07, 0.06, 0.05), 0.06)
    s.path([(0.080, -0.60, 1.26), (0.090, -0.82, 1.55), (0.065, -0.96, 1.80)], (0.050, 0.038, 0.025), 0.05, mirror=True)
    s.path([(0, -0.96, 1.955), (0, -1.10, 1.83), (0, -1.255, 1.62), (0, -1.335, 1.48)], (0.098, 0.100, 0.066, 0.056), 0.05, flat=(0, 0.86))
    s.ell((0.052, -1.00, 1.800), (0.050, 0.105, 0.120), (0.55, 0, 0), 0.03, mirror=True)     # galta
    s.path([(0.030, -1.02, 1.70), (0.024, -1.20, 1.52), (0, -1.275, 1.435)], (0.046, 0.032, 0.034), 0.03, mirror=True)
    s.path([(0, -1.255, 1.425), (0.035, -1.265, 1.465), (0.046, -1.215, 1.535)], (0.008, 0.008, 0.006), 0.006, cut=True, mirror=True)
    s.ell((0.040, -1.335, 1.500), (0.022, 0.034, 0.032), (0.5, 0, -0.3), 0.018, mirror=True)
    s.ell((0.055, -1.358, 1.500), (0.014, 0.018, 0.021), (0.5, 0, -0.3), 0.006, cut=True, mirror=True)
    s.path([(0.060, -1.06, 1.925), (0.090, -1.115, 1.885), (0.083, -1.155, 1.835)], (0.018, 0.024, 0.014), 0.018, mirror=True)
    _eye(s, 0.083, -1.115, 1.855, 0.0225)
    face = s.M @ Vector((0, -1.16, 1.74))
    s.path([(0.076, -1.16, 1.78), (0.058, -1.27, 1.60)], (0.016, 0.009), 0.022, mirror=True)      # cresta facial
    s.path([(0.052, -0.925, 2.02), (0.072, -0.925, 2.09), (0.066, -0.945, 2.165)], (0.027, 0.032, 0.007), 0.02, mirror=True)
    s.path([(0.060, -0.955, 2.06), (0.071, -0.968, 2.12)], (0.014, 0.006), 0.008, cut=True, mirror=True)
    # Brida
    for a, b, c in (((0, -1.305, 1.63), (0.078, -1.215, 1.585), (0.02, -1.105, 1.555)), ((0, -1.085, 1.965), (0.095, -1.035, 1.93), (0.075, -0.93, 1.80))):
        s.path([a, b, c], (0.011, 0.011, 0.011), 0.008, mirror=True)
    s.path([(0.083, -1.215, 1.585), (0.105, -1.04, 1.91)], (0.010, 0.010), 0.008, mirror=True)
    s.ell((0.084, -1.215, 1.578), (0.016, 0.022, 0.022), None, 0.006, mirror=True)
    # Crinera que vola cap enrere, per les dues bandes
    rng = Random(int(turn_ * 100) + 5)
    for i in range(15):
        t = i / 14
        p = Vector((0, -0.97, 2.03)).lerp(Vector((0, -0.36, 1.50)), t) + Vector((0, 0.03 * sin(t * pi), 0.10 * sin(t * pi)))
        for side in (-1, 1):
            w, ln = rng.uniform(-0.05, 0.05), rng.uniform(0.20, 0.30)
            s.path([p, p + Vector((side * 0.085, 0.05, 0.02)), p + Vector((side * 0.135, 0.14 + w, -ln * 0.45)), p + Vector((side * (0.15 + w * 0.4), 0.26 + w, -ln * 0.75))], (0.024, 0.033, 0.024, 0.005), 0.014, smooth=3)
    for i in range(3):
        x = (i - 1) * 0.03
        s.path([(x, -0.98, 2.04), (x * 1.3, -1.08, 2.00), (x * 1.6, -1.13, 1.89)], (0.018, 0.022, 0.005), 0.012)
    # Potes del davant, plegades
    s.M = body
    for q in (1, -1):
        up = 1.0 if q == lead else 0.0
        sh, el = (q * 0.185, -0.50, 1.02), (q * 0.175, -0.53, 0.90)
        kn = (q * 0.170, -0.90 - 0.10 * up, 0.90 + 0.16 * up)
        ft = (q * 0.165, -0.86 - 0.24 * up, 0.55 + 0.20 * up)
        tip = (q * 0.165, ft[1] + 0.13 - 0.02 * up, ft[2] - 0.125)
        s.path([sh, el], (0.125, 0.105), 0.06)
        s.path([el, (q * 0.178, (el[1] + kn[1]) / 2, (el[2] + kn[2]) / 2 - 0.01), kn], (0.108, 0.080, 0.054), 0.04)
        s.ell(kn, (0.056, 0.062, 0.064), None, 0.02)
        s.path([kn, ft], (0.042, 0.035), 0.02, flat=(0, 0.85))
        s.path([(kn[0], kn[1] + 0.03, kn[2] - 0.05), (ft[0], ft[1] + 0.03, ft[2] + 0.03)], (0.017, 0.017), 0.015)
        _hoof(s, ft, tip, 0.041)
    # Cua: manyoc de blens que cau i s'arrossega
    root = Vector((0, 0.86, 1.32))
    for i in range(16):
        a, r = tau * i / 16, 0.055 if i % 2 else 0.028
        o = Vector((r * cos(a), r * 0.6 * sin(a), 0))
        s.M = Matrix.Identity(4)
        p0 = body @ (root + o * 0.5)
        s.path([p0, p0 + Vector((o.x, 0.15, 0.03)) + o, p0 + Vector((o.x * 2.6, 0.29 + o.y, -0.22)), p0 + Vector((o.x * 3.2 + 0.05 * sin(i * 2.1), 0.33 + o.y * 2, -0.50 - 0.10 * (i % 3))), p0 + Vector((o.x * 2.2, 0.42 + 0.03 * (i % 4), -0.70 - 0.07 * (i % 3)))], (0.035, 0.046, 0.046, 0.036, 0.005), 0.02)
    # Potes del darrere, que aguanten el pes: van en coordenades del món
    for q in (1, -1):
        dy = 0.13 * q * lead
        top = body @ Vector((q * 0.16, 0.50, 1.10))
        st = Vector((q * 0.205, top.y - 0.22 + dy * 0.3, 0.84))
        hk = Vector((q * 0.175, top.y + 0.17 + dy, 0.50))
        ft = Vector((q * 0.170, hk.y - 0.14, 0.155))
        s.path([top, st], (0.205, 0.125), 0.08)
        s.path([(q * 0.175, top.y + 0.13, 1.02), (q * 0.185, (st.y + hk.y) / 2 + 0.07, 0.72)], (0.125, 0.075), 0.07)
        s.path([st, st.lerp(hk, 0.55) + Vector((0, 0.03, 0)), hk], (0.120, 0.088, 0.056), 0.05)
        s.path([(hk.x, hk.y + 0.055, hk.z + 0.045), (hk.x, st.lerp(hk, 0.5).y + 0.10, 0.69)], (0.026, 0.030), 0.03)
        s.ell((hk.x, hk.y + 0.030, hk.z + 0.010), (0.052, 0.066, 0.070), (0.3, 0, 0), 0.025)
        s.path([hk, ft], (0.050, 0.041), 0.025, flat=(0, 0.85))
        s.path([(hk.x, hk.y + 0.045, hk.z - 0.05), (ft.x, ft.y + 0.035, ft.z + 0.03)], (0.020, 0.019), 0.015)
        _hoof(s, ft, (ft.x, ft.y - 0.095, 0.062), 0.045)
    s.M = Matrix.Identity(4)
    s.plane_cut(0.0)
    return s.mesh("Cavall", mat, tris, focus=[(face, 0.30)])


# --- Victòria alada -----------------------------------------------------------------------------

def _hand(s, p, d, r=0.034):
    """Mà tancada."""
    p, d = Vector(p), Vector(d).normalized()
    s.ell(p, (r * 0.95, r * 1.15, r * 1.15), k=0.014)
    for i in range(4):
        o = Vector((0, 0, (i - 1.5) * r * 0.55))
        s.path([p + o + d * r * 0.5 + Vector((-r * 0.7, 0, 0)), p + o + d * r * 1.15, p + o + d * r * 0.5 + Vector((r * 0.7, 0, 0))], (r * 0.27,) * 3, 0.006, smooth=3)


def victory(mat, wings=(-1,), tris=9000):
    """Victòria d'1,85 m amb peple i cabell recollit; duu les regnes. `wings`: costats on encara té ala."""
    s = Sculpt((-1.60, -0.75, 0.0), (1.60 if 1 in wings else 0.6, 0.75, 2.75), 0.0095)
    s.k = 0.05
    # Cos sota la roba
    s.ell((0, 0.00, 1.33), (0.150, 0.105, 0.150))
    s.ell((0, 0.01, 1.15), (0.112, 0.085, 0.120))
    s.ell((0, 0.02, 0.98), (0.160, 0.125, 0.140))
    s.ell((0.068, -0.082, 1.335), (0.062, 0.056, 0.064), None, 0.035, mirror=True)
    s.path([(0.07, 0.01, 1.455), (0.165, 0.01, 1.425)], (0.050, 0.055), 0.05, mirror=True)
    s.path([(0, 0.015, 1.42), (0, -0.005, 1.55)], (0.056, 0.048), 0.035)
    # Peple: faldilla que s'eixampla i plecs verticals
    s.path([(0, 0.02, 0.95), (0, 0.02, 0.50), (0, 0.03, 0.05)], (0.150, 0.190, 0.235), 0.07)
    s.path([(0.07, -0.05, 0.92), (0.085, -0.16, 0.55), (0.08, -0.13, 0.10)], (0.095, 0.082, 0.085), 0.06)        # cama avançada
    for i in range(26):
        a = tau * i / 26 + 0.05 * sin(i * 5.0)
        w = 1.0 + 0.10 * sin(i * 3.7)
        c, q = cos(a), sin(a)
        s.path([(0.135 * c, 0.02 + 0.105 * q, 1.03), (0.175 * c, 0.02 + 0.150 * q, 0.72), (0.215 * c * w, 0.02 + 0.200 * q * w, 0.36), (0.268 * c * w, 0.03 + 0.255 * q * w, 0.0)], (0.010, 0.021, 0.027, 0.034), 0.018)
    for i in range(22):     # vol de la túnica per damunt del cinyell
        a = tau * i / 22
        c, q = cos(a), sin(a)
        s.path([(0.118 * c, 0.01 + 0.090 * q, 1.17), (0.160 * c, 0.01 + 0.125 * q, 1.06), (0.182 * c, 0.015 + 0.145 * q, 0.93 + 0.03 * sin(i * 2.3))], (0.008, 0.021, 0.020), 0.014)
    for i in range(18):
        a = tau * i / 18
        s.path([(0.118 * cos(a), 0.01 + 0.092 * sin(a), 1.172), (0.118 * cos(a + tau / 18), 0.01 + 0.092 * sin(a + tau / 18), 1.172)], (0.014, 0.014), 0.008)
    for i in range(6):      # plecs del pit, en V
        t = i / 5
        s.path([(0.135 - 0.03 * t, -0.03, 1.45), (0.07 - 0.02 * t, -0.125 + 0.01 * t, 1.33 - 0.03 * t), (0.0, -0.100, 1.30 - 0.10 * t)], (0.008, 0.010, 0.007), 0.012, mirror=True)
    s.ell((0.135, 0.0, 1.465), (0.024, 0.030, 0.018), None, 0.008, mirror=True)      # fíbules
    # Braços cap endavant
    for q, hand, elb in ((-1, (-0.20, -0.46, 1.27), (-0.29, -0.16, 1.17)), (1, (0.22, -0.44, 1.36), (0.31, -0.15, 1.20))):
        s.path([(q * 0.185, 0.01, 1.42), elb], (0.056, 0.043), 0.04)
        s.ell((q * 0.19, 0.0, 1.425), (0.062, 0.062, 0.062), None, 0.04)
        s.path([elb, Vector(elb).lerp(Vector(hand), 0.35), hand], (0.043, 0.041, 0.026), 0.02)
        s.path([Vector(elb).lerp(Vector(hand), 0.80) + Vector((0, 0, 0.0)), Vector(elb).lerp(Vector(hand), 0.86)], (0.036, 0.036), 0.006)
        _hand(s, Vector(hand) + Vector((0, -0.035, 0.005)), (0, -1, 0))
    # Cap
    s.ell((0, -0.005, 1.690), (0.076, 0.096, 0.092), None, 0.03)
    s.path([(0, -0.030, 1.645), (0, -0.062, 1.598)], (0.060, 0.034), 0.03)
    s.path([(0.060, -0.01, 1.628), (0.030, -0.065, 1.594)], (0.020, 0.018), 0.025, mirror=True)
    s.path([(0, -0.094, 1.703), (0, -0.117, 1.655)], (0.009, 0.0135), 0.012)
    s.ell((0.010, -0.108, 1.650), (0.008, 0.009, 0.006), None, 0.006, mirror=True)
    s.path([(0.006, -0.098, 1.714), (0.048, -0.080, 1.712)], (0.0085, 0.006), 0.012, mirror=True)
    _eye(s, 0.031, -0.082, 1.692, 0.0105, k=0.004)
    s.path([(0.022, -0.090, 1.626), (0, -0.103, 1.630)], (0.006, 0.0085), 0.004, mirror=True)
    s.path([(0.017, -0.089, 1.611), (0, -0.099, 1.609)], (0.0065, 0.0095), 0.004, mirror=True)
    s.ell((0, -0.078, 1.585), (0.020, 0.018, 0.016), None, 0.015)
    s.ell((0, 0.012, 1.722), (0.083, 0.098, 0.082), None, 0.01)
    # Cabell: clenxa, ones cap enrere, monyo i diadema de llorer
    for i in range(9):
        t = i / 8
        x0 = 0.008 + 0.075 * t
        s.path([(x0, -0.072 + 0.055 * t * t, 1.772 - 0.060 * t * t), (x0 + 0.014, 0.020, 1.770 - 0.090 * t), (0.020 + 0.012 * t, 0.098, 1.700 - 0.05 * t)], (0.013, 0.017, 0.012), 0.009, mirror=True)
    s.ell((0, 0.125, 1.695), (0.046, 0.046, 0.046), None, 0.015)
    for i in range(6):
        a = tau * i / 6
        s.path([(0.018 * cos(a), 0.165, 1.695 + 0.018 * sin(a)), (0.048 * cos(a + 0.5), 0.130, 1.695 + 0.048 * sin(a + 0.5))], (0.008, 0.012), 0.006)
    for i in range(8):
        t = i / 7
        p = Vector((0.014 + 0.066 * t, -0.090 + 0.090 * t, 1.752 - 0.012 * t))
        s.path([p, p + Vector((0.006, 0.000, 0.012)), p + Vector((0.006, 0.018, 0.024))], (0.004, 0.0095, 0.002), 0.004, mirror=True)
    # Ales: os i tres fileres de plomes planes amb el raquis marcat
    for q in wings:
        bone = [Vector((q * 0.08, 0.10, 1.38)), Vector((q * 0.34, 0.20, 1.62)), Vector((q * 0.60, 0.25, 1.98)), Vector((q * 0.72, 0.24, 2.38))]
        at = lambda t: bone[min(2, int(t * 3))].lerp(bone[min(2, int(t * 3)) + 1], t * 3 - min(2, int(t * 3)))
        for n, ln, w, back in ((13, 0.92, 0.050, 0.028), (12, 0.56, 0.046, 0.0), (11, 0.28, 0.040, -0.026)):
            for i in range(n):
                t = (i + 0.35) / n
                p = at(t)
                a = -1.45 + 2.15 * t ** 1.3
                d = Vector((q * cos(a), 0.10, sin(a)))
                k = ln * (0.62 + 0.55 * t)
                e = p + d * k + Vector((0, back, 0))
                bend = Vector((0, 0, -0.07 * k))
                m = p.lerp(e, 0.5) - bend + Vector((0, back, 0))
                s.path([p, m, p.lerp(e, 0.86), e], (w * 0.75, w * 1.02, w * 0.86, w * 0.25), 0.006, flat=(1, 0.24), smooth=3)
                s.path([p, m + Vector((0, -0.011, 0)), p.lerp(e, 0.9) + Vector((0, -0.008, 0))], (0.009, 0.007, 0.003), 0.004, smooth=3)
        s.path(bone, (0.050, 0.060, 0.050, 0.022), 0.03)
        for i in range(16):     # plomissol de l'espatlla
            p = at((i + 0.5) / 16)
            s.path([p + Vector((0, -0.035, 0.02)), p + Vector((q * 0.03, -0.045, -0.04)), p + Vector((q * 0.05, -0.030, -0.09))], (0.020, 0.026, 0.006), 0.008, smooth=3)
    s.plane_cut(0.0)
    return s.mesh("Victoria", mat, tris, focus=[((0, -0.03, 1.68), 0.13)])


# --- Toro ----------------------------------------------------------------------------------------

def bull(mat, tris=8000):
    """Toro de lídia d'1,9 m de llarg, plantat amb el cap baix; les banyes van a part, d'os."""
    s = Sculpt((-0.50, -1.35, 0.0), (0.50, 1.20, 1.55), 0.0120)
    s.k = 0.08
    s.ell((0, -0.28, 0.92), (0.255, 0.42, 0.330), (0.08, 0, 0))
    s.ell((0, 0.20, 0.88), (0.225, 0.46, 0.270), (-0.03, 0, 0), 0.10)
    s.ell((0.065, 0.58, 0.93), (0.150, 0.25, 0.235), (-0.15, 0, 0), 0.07, mirror=True)
    s.path([(0, -0.72, 1.16), (0, -0.50, 1.27), (0, -0.18, 1.20), (0, 0.25, 1.10), (0, 0.60, 1.13), (0, 0.80, 1.05)], (0.130, 0.165, 0.11, 0.075, 0.075, 0.05), 0.10)      # morrillo i llom
    s.ell((0.175, -0.40, 0.90), (0.095, 0.17, 0.270), (0.35, 0, 0), 0.05, mirror=True)
    s.ell((0, -0.62, 0.84), (0.175, 0.19, 0.235), None, 0.07)
    s.path([(0, -0.80, 0.80), (0, -0.70, 0.62), (0, -0.45, 0.58)], (0.055, 0.050, 0.05), 0.07, flat=(0, 0.6))      # papada
    s.path([(0, -0.62, 1.10), (0, -0.84, 1.06), (0, -0.98, 1.00)], (0.215, 0.180, 0.130), 0.08)
    for i in range(7):      # arrugues del coll
        y = -0.60 - 0.045 * i
        s.path([(0.02, y, 1.300 - 0.030 * i), (0.180 - 0.006 * i, y + 0.02, 1.10 - 0.012 * i), (0.10, y + 0.05, 0.84)], (0.004, 0.009, 0.003), 0.030, mirror=True)
    # Cap
    s.path([(0, -0.95, 1.045), (0, -1.07, 0.900), (0, -1.165, 0.745)], (0.130, 0.110, 0.078), 0.05, flat=(0, 0.95))
    s.ell((0.055, -1.000, 0.875), (0.058, 0.095, 0.105), (0.5, 0, 0), 0.035, mirror=True)
    s.ell((0, -1.165, 0.725), (0.082, 0.060, 0.056), (0.5, 0, 0), 0.03)
    s.ell((0.046, -1.215, 0.742), (0.017, 0.016, 0.014), (0.5, 0, -0.5), 0.008, cut=True, mirror=True)
    s.path([(0, -1.175, 0.672), (0.050, -1.135, 0.690), (0.068, -1.075, 0.735)], (0.007, 0.007, 0.004), 0.006, cut=True, mirror=True)
    s.path([(0.060, -1.055, 1.045), (0.112, -1.045, 1.015), (0.116, -1.085, 0.965)], (0.022, 0.026, 0.014), 0.02, mirror=True)
    _eye(s, 0.107, -1.058, 0.985, 0.0205)
    rng = Random(3)
    for i in range(26):     # rínxols del front
        x, t = rng.uniform(-0.085, 0.085), rng.uniform(0, 1)
        p = s.skin((x, -1.4, 1.13 - 0.17 * t), (0, 1, 0), 0.8)
        if p is not None:
            _lock(s, p, Vector((x * 3, 0, -0.6)), 0.055, 0.015, rng.choice((-0.7, 0.7)), 0.006)
    s.path([(0.105, -0.935, 1.105), (0.165, -0.945, 1.125)], (0.046, 0.041), 0.03, mirror=True)        # arrel de la banya
    s.path([(0.120, -0.900, 1.045), (0.205, -0.880, 1.035), (0.275, -0.895, 0.990)], (0.025, 0.046, 0.010), 0.02, mirror=True, flat=(2, 0.55))
    # Potes
    for q in (1, -1):
        dy = -0.05 * q
        el, kn, ft = (q * 0.165, -0.42 + dy * 0.3, 0.68), (q * 0.158, -0.45 + dy, 0.385), (q * 0.158, -0.43 + dy, 0.130)
        s.path([(q * 0.17, -0.44, 0.80), el], (0.125, 0.100), 0.06)
        s.path([el, kn], (0.096, 0.056), 0.04)
        s.ell(kn, (0.055, 0.060, 0.060), None, 0.02)
        s.path([kn, ft], (0.043, 0.038), 0.02)
        s.ell(ft, (0.046, 0.050, 0.044), None, 0.02)
        for c in (-1, 1):
            s.path([(ft[0] + c * 0.020, ft[1] - 0.006, 0.090), (ft[0] + c * 0.026, ft[1] - 0.038, 0.030)], (0.026, 0.034), 0.006)
        st, hk, hf = (q * 0.170, 0.44 + dy * 0.4, 0.665), (q * 0.150, 0.70 - dy, 0.420), (q * 0.150, 0.655 - dy, 0.135)
        s.path([(q * 0.14, 0.58, 0.90), st], (0.195, 0.120), 0.07)
        s.path([(q * 0.14, 0.72, 0.82), (q * 0.15, 0.68 - dy * 0.5, 0.58)], (0.100, 0.055), 0.06)
        s.path([st, hk], (0.112, 0.055), 0.05)
        s.ell((hk[0], hk[1] + 0.018, hk[2] + 0.005), (0.048, 0.060, 0.064), (0.3, 0, 0), 0.02)
        s.path([hk, hf], (0.047, 0.039), 0.02)
        s.ell(hf, (0.046, 0.050, 0.044), None, 0.02)
        for c in (-1, 1):
            s.path([(hf[0] + c * 0.020, hf[1] - 0.006, 0.090), (hf[0] + c * 0.026, hf[1] - 0.038, 0.030)], (0.026, 0.034), 0.006)
    s.path([(0, 0.20, 0.64), (0, 0.34, 0.66)], (0.045, 0.055), 0.06)
    s.ell((0.032, 0.60, 0.585), (0.038, 0.042, 0.065), None, 0.02, mirror=True)
    s.path([(0, 0.78, 1.06), (0, 0.905, 1.00), (0.02, 0.915, 0.70), (0.03, 0.90, 0.45)], (0.045, 0.030, 0.019, 0.019), 0.03)
    for i in range(8):
        a = tau * i / 8
        s.path([(0.03 + 0.012 * cos(a), 0.90 + 0.012 * sin(a), 0.46), (0.032 + 0.036 * cos(a), 0.905 + 0.036 * sin(a), 0.33), (0.035 + 0.014 * cos(a), 0.91 + 0.014 * sin(a), 0.19 + 0.02 * (i % 3))], (0.012, 0.018, 0.004), 0.008)
    s.plane_cut(0.0)
    return s.mesh("Toro", mat, tris, focus=[((0, -1.08, 0.90), 0.24)])


# --- Relleus de bronze ---------------------------------------------------------------------------

def relief_panel(mat, w=1.5, h=1.55, seed=0, tris=2400):
    """Plafó historiat: gent vestida que arriba o s'acomiada, amb una nau o un pendó al fons. Pla XZ, sobresurt cap a -Y."""
    s = Sculpt((-w / 2 - 0.02, -0.20, -0.02), (w / 2 + 0.02, 0.06, h + 0.02), 0.0115)
    rng = Random(seed)
    s.ell((0, 0.62, h / 2), (w * 3.0, 0.62, h * 3.0), k=0.0)
    z0 = 0.06
    s.path([(-w / 2, -0.03, z0 * 0.4), (w / 2, -0.03, z0 * 0.4)], (0.05, 0.05), 0.02)
    if seed % 2 == 0:       # nau: buc, pal i vela inflada
        x = rng.uniform(-0.12, 0.12)
        s.path([(x - 0.58, 0, 0.98), (x - 0.30, -0.01, 0.84), (x + 0.20, -0.01, 0.84), (x + 0.56, 0, 1.02)], (0.03, 0.055, 0.055, 0.03), 0.02)
        s.path([(x, 0, 0.85), (x, 0, h - 0.06)], (0.014, 0.010), 0.01)
        for k in range(5):
            u = (k - 2) / 2
            s.path([(x + u * 0.30, 0, h - 0.16), (x + u * 0.33 + 0.02, -0.028, h - 0.29), (x + u * 0.31, 0, h - 0.40)], (0.04, 0.062, 0.04), 0.03)
        s.path([(x - 0.38, -0.005, h - 0.14), (x + 0.38, -0.005, h - 0.14)], (0.012, 0.012), 0.008)
    else:                   # pendons i llances
        for k in range(6):
            x = -w * 0.42 + w * 0.84 * k / 5
            s.path([(x, -0.005, 0.7), (x + 0.03, -0.005, h - 0.05 - 0.06 * (k % 2))], (0.011, 0.009), 0.008)
            if k in (1, 4):
                for j in range(3):
                    s.path([(x + 0.03, -0.008, h - 0.12 - 0.09 * j), (x + 0.14, -0.022, h - 0.15 - 0.09 * j), (x + 0.24, -0.006, h - 0.12 - 0.09 * j)], (0.04, 0.045, 0.02), 0.015)
    n = 5
    for i in range(n):
        x = -w * 0.38 + w * 0.76 * i / (n - 1) + rng.uniform(-0.03, 0.03)
        kneel = i == (seed % 3) + 1
        t = (0.74 if kneel else 1.0) * rng.uniform(0.93, 1.03) * h * 0.66
        face = -1 if x > 0 else 1
        y = -0.045 - 0.02 * (i % 2)
        s.path([(x - face * (0.10 if kneel else 0.0), y, z0), (x, y - 0.01, z0 + t * 0.45), (x + face * 0.02, y - 0.01, z0 + t * 0.74)], (0.105, 0.085, 0.072), 0.03, flat=(1, 0.75))
        s.path([(x - 0.085, y, z0 + t * 0.77), (x + 0.085, y, z0 + t * 0.77)], (0.042, 0.042), 0.03)
        s.path([(x, y - 0.01, z0 + t * 0.76), (x + face * 0.02, y - 0.02, z0 + t * 0.90)], (0.034, 0.030), 0.02)
        s.ell((x + face * 0.025, y - 0.030, z0 + t * 0.925), (0.052, 0.056, 0.068), None, 0.015)
        s.path([(x + face * 0.055, y - 0.045, z0 + t * 0.94), (x + face * 0.078, y - 0.040, z0 + t * 0.91)], (0.008, 0.010), 0.008)
        s.path([(x - 0.045, y - 0.01, z0 + t * 0.965), (x + 0.050, y - 0.015, z0 + t * 0.975)], (0.030, 0.026), 0.012)
        for k in range(5):  # plecs
            u = (k - 2) / 2
            s.path([(x + u * 0.05, y - 0.055, z0 + t * 0.66), (x + u * 0.07 + 0.01 * sin(k + i), y - 0.072, z0 + t * 0.35), (x + u * 0.10, y - 0.070, z0)], (0.007, 0.014, 0.017), 0.010)
        hand = Vector((x + face * rng.uniform(0.15, 0.21), y - 0.035, z0 + t * rng.uniform(0.56, 0.84)))
        s.path([(x + face * 0.085, y - 0.02, z0 + t * 0.76), (x + face * 0.11, y - 0.06, z0 + t * 0.62), hand], (0.032, 0.028, 0.018), 0.016)
        s.ell(hand, (0.022, 0.022, 0.022), None, 0.01)
    return s.mesh("Relleu", mat, tris)
