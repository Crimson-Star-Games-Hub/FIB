# ATENCIÓ: generador antic. La mansió es refeu amb furniture_source/furn_deco*.py
# i raso_brutalist_source/pilot_mansion_inside.py / pilot_deco_kit.py.
"""Assets hero Art Deco d'Iberia per a la mansió (lot 1: arquitectura i banquet)."""
import sys
import math
import importlib
from math import radians, sin, cos, pi, tau
from mathutils import Vector

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import box, bar3, lathe, fluted_shaft, cylinder, torus, sphere, prism_xz, prism_xy, frustum, chamfered_frustum, sunburst, join, export_asset, finish_asset


# ---------------------------------------------------------------------------
# 1. Columna art deco 11 m
# ---------------------------------------------------------------------------
def build_column():
    p = []
    # Basament escalonat
    p.append(box((2.4, 2.4, 0.22), (0, 0, 0.11), mat_name="MAT_StoneDark", bevel=0.025))
    p.append(box((2.12, 2.12, 0.18), (0, 0, 0.31), mat_name="MAT_BrassAged", bevel=0.02))
    p.append(box((1.92, 1.92, 0.20), (0, 0, 0.50), mat_name="MAT_MarbleDark", bevel=0.02))
    p.append(lathe([(0.88, 0.60), (0.88, 0.66), (0.80, 0.70), (0.80, 0.76), (0.72, 0.79)],
                   mat_name="MAT_MarbleDark", segments=36))
    p.append(torus(0.70, 0.048, (0, 0, 0.775), mat_name="MAT_Brass", major_seg=36, minor_seg=8))
    # Fust estriat
    p.append(fluted_shaft(0.80, 8.40, 0.68, 0.60, flutes=20, depth=0.034,
                          mat_name="MAT_MarbleDark", steps=16, name="Fust"))
    p.append(torus(0.615, 0.055, (0, 0, 8.38), mat_name="MAT_Brass", major_seg=36, minor_seg=8))
    # Capitell escalonat
    p.append(box((1.72, 1.72, 0.20), (0, 0, 8.52), mat_name="MAT_MarbleDark", bevel=0.02))
    p.append(box((2.06, 2.06, 0.16), (0, 0, 8.70), mat_name="MAT_Brass", bevel=0.018))
    p.append(box((1.58, 1.58, 0.26), (0, 0, 8.91), mat_name="MAT_MarbleDark", bevel=0.02))
    p.append(box((1.32, 1.32, 0.22), (0, 0, 9.15), mat_name="MAT_Brass", bevel=0.018))
    # Llanterna daurada
    p.append(box((0.66, 0.66, 0.76), (0, 0, 9.67), mat_name="MAT_Glow", bevel=0.025))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.09, 0.09, 0.82), (sx * 0.36, sy * 0.36, 9.67), mat_name="MAT_Brass", bevel=0.01))
    p.append(torus(0.47, 0.035, (0, 0, 9.30), mat_name="MAT_Brass", major_seg=28, minor_seg=6))
    p.append(box((1.0, 1.0, 0.12), (0, 0, 10.12), mat_name="MAT_Brass", bevel=0.015))
    p.append(box((0.74, 0.74, 0.13), (0, 0, 10.245), mat_name="MAT_MarbleDark", bevel=0.015))
    p.append(frustum(0.62, 0.62, 0.06, 0.06, 10.31, 11.0, mat_name="MAT_Brass", bevel=0.012))
    return finish_asset(p, "AD_Column_11m")


# ---------------------------------------------------------------------------
# 2. Monument obelisc central
# ---------------------------------------------------------------------------
def build_monument():
    p = []
    tiers = [(8.5, 0.38, 0.19, "MAT_StoneDark"), (6.5, 0.38, 0.57, "MAT_StoneDark"),
             (4.5, 0.38, 0.95, "MAT_MarbleDark")]
    for w, h, zc, m in tiers:
        p.append(box((w, w, h), (0, 0, zc), mat_name=m, bevel=0.025))
        top = zc + h * 0.5
        # Marc daurat perimetral a la grada
        off = w * 0.5 - 0.16
        for s in (-1, 1):
            p.append(box((w - 0.28, 0.07, 0.055), (0, s * off, top + 0.02), mat_name="MAT_Brass", bevel=0.008))
            p.append(box((0.07, w - 0.28, 0.055), (s * off, 0, top + 0.02), mat_name="MAT_Brass", bevel=0.008))
    # Pedestal
    p.append(box((2.55, 2.55, 0.18), (0, 0, 1.23), mat_name="MAT_BrassAged", bevel=0.02))
    p.append(box((2.38, 2.38, 0.56), (0, 0, 1.60), mat_name="MAT_MarbleDark", bevel=0.022))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.28, 0.28, 0.62), (sx * 1.12, sy * 1.12, 1.60), mat_name="MAT_BrassAged", bevel=0.018))
    p.append(box((2.62, 2.62, 0.12), (0, 0, 1.94), mat_name="MAT_Brass", bevel=0.015))
    p.append(box((2.1, 2.1, 0.14), (0, 0, 2.05), mat_name="MAT_MarbleDark", bevel=0.015))

    # Obelisc amb arestes xamfrades
    z0, z1 = 2.12, 10.15
    w0, w1 = 1.46, 0.98
    p.append(chamfered_frustum(w0, w0, w1, w1, z0, z1, chamfer=0.11,
                               mat_name="MAT_MarbleDark", bevel=0.012))
    def hw(z):
        t = (z - z0) / (z1 - z0)
        return (w0 + (w1 - w0) * t) * 0.5
    # Bagues horitzontals de llautó
    for zb in (4.1, 6.55, 9.0):
        wb = hw(zb) * 2.0 + 0.07
        p.append(box((wb, wb, 0.15), (0, 0, zb), mat_name="MAT_Brass", bevel=0.015))
    # Cares: slot lluminós central i dues incrustacions de llautó
    for face in ("+X", "-X", "+Y", "-Y"):
        def fpos(lat, z, out=0.012):
            h = hw(z) + out
            if face == "+X":
                return (h, lat, z)
            if face == "-X":
                return (-h, lat, z)
            if face == "+Y":
                return (lat, h, z)
            return (lat, -h, z)
        p.append(bar3(fpos(0, 2.45), fpos(0, 10.0), 0.11, 0.05, "MAT_Glow", 0.008, "Slot"))
        for lat in (-0.30, 0.30):
            p.append(bar3(fpos(lat, 2.45), fpos(lat, 9.9), 0.045, 0.045, "MAT_Brass", 0.006, "Inlay"))
        for lat in (-0.17, 0.17):
            p.append(bar3(fpos(lat, 2.5), fpos(lat, 4.35), 0.03, 0.035, "MAT_BrassAged", 0.005, "InlayShort"))
            p.append(bar3(fpos(lat, 8.75), fpos(lat, 9.9), 0.03, 0.035, "MAT_BrassAged", 0.005, "InlayShort"))

    # Capitell i coronament
    p.append(box((1.34, 1.34, 0.22), (0, 0, 10.26), mat_name="MAT_MarbleDark", bevel=0.02))
    p.append(box((1.66, 1.66, 0.20), (0, 0, 10.47), mat_name="MAT_Brass", bevel=0.018))
    p.append(box((1.22, 1.22, 0.26), (0, 0, 10.70), mat_name="MAT_MarbleDark", bevel=0.02))
    p.append(box((0.94, 0.94, 0.14), (0, 0, 10.90), mat_name="MAT_Brass", bevel=0.015))
    # Plafó emissiu sota la punta
    p.append(box((0.62, 0.62, 0.18), (0, 0, 11.03), mat_name="MAT_Glow", bevel=0.015))
    # Punta piramidal (frustum fins a punta)
    p.append(frustum(0.96, 0.96, 0.06, 0.06, 11.10, 12.35, mat_name="MAT_Brass", bevel=0.012))
    p.append(sphere(0.085, (0, 0, 12.30), mat_name="MAT_Glow", segments=16, rings=8))
    return finish_asset(p, "AD_Monument")


# ---------------------------------------------------------------------------
# 3. Aranya de sostre
# ---------------------------------------------------------------------------
def build_chandelier():
    p = []
    # Roseta i tija
    p.append(lathe([(0.0, 0.0), (0.40, 0.0), (0.40, -0.05), (0.30, -0.09), (0.18, -0.09),
                    (0.13, -0.18), (0.08, -0.34), (0.0, -0.36)], mat_name="MAT_Brass", segments=28))
    p.append(cylinder(0.032, 1.55, (0, 0, -1.08), mat_name="MAT_Brass", segments=16))
    for k in range(7):
        z = -0.46 - k * 0.15
        rot = (pi * 0.5, 0, pi * 0.5 if k % 2 else 0.0)
        p.append(torus(0.045, 0.013, (0, 0, z), rot=rot, mat_name="MAT_BrassAged", major_seg=16, minor_seg=6))
    # Cos central escalonat
    p.append(lathe([(0.06, -1.22), (0.18, -1.36), (0.26, -1.52), (0.20, -1.66),
                    (0.13, -1.78), (0.17, -1.95), (0.22, -2.08), (0.14, -2.24),
                    (0.19, -2.36), (0.10, -2.48), (0.04, -2.56), (0.0, -2.64)],
                   mat_name="MAT_Brass", segments=24))
    for z in (-1.52, -2.08, -2.36):
        p.append(torus(0.215 if z != -2.08 else 0.185, 0.024, (0, 0, z), mat_name="MAT_BrassAged", major_seg=24, minor_seg=6))

    # Corona superior
    r1, zr1 = 1.25, -1.55
    p.append(torus(r1, 0.058, (0, 0, zr1), mat_name="MAT_Brass", major_seg=48, minor_seg=8))
    p.append(torus(r1 + 0.04, 0.022, (0, 0, zr1 - 0.09), mat_name="MAT_BrassAged", major_seg=48, minor_seg=6))
    for i in range(12):
        a = tau * i / 12.0
        p.append(bar3((cos(a) * 0.18, sin(a) * 0.18, zr1), (cos(a) * (r1 - 0.03), sin(a) * (r1 - 0.03), zr1),
                      0.05, 0.035, "MAT_Brass", 0.006, "Radi"))
    # 10 llums a la corona superior
    for i in range(10):
        a = tau * i / 10.0 + tau * 0.05
        cx, cy = cos(a) * r1, sin(a) * r1
        p.append(lathe([(0.03, zr1 - 0.04), (0.10, zr1 - 0.02), (0.13, zr1 + 0.07), (0.09, zr1 + 0.16),
                        (0.045, zr1 + 0.19)], mat_name="MAT_Brass", segments=16,
                       loc=(cx, cy, 0)))
        p.append(cylinder(0.028, 0.22, (cx, cy, zr1 + 0.29), mat_name="MAT_BrassAged", segments=12))
        p.append(sphere(0.145, (cx, cy, zr1 + 0.49), mat_name="MAT_GlassFrosted", segments=18, rings=10))
        p.append(sphere(0.16, (cx, cy, zr1 + 0.49), mat_name="MAT_Brass", scale=(0.10, 0.10, 0.90), segments=12, rings=6))

    # Corona inferior
    r2, zr2 = 0.72, -2.05
    p.append(torus(r2, 0.048, (0, 0, zr2), mat_name="MAT_Brass", major_seg=36, minor_seg=8))
    for i in range(6):
        a = tau * i / 6.0 + tau / 12.0
        p.append(bar3((cos(a) * 0.14, sin(a) * 0.14, zr2), (cos(a) * (r2 - 0.02), sin(a) * (r2 - 0.02), zr2),
                      0.045, 0.03, "MAT_Brass", 0.006, "Radi"))
        cx, cy = cos(a) * r2, sin(a) * r2
        p.append(lathe([(0.025, zr2 - 0.02), (0.085, zr2 + 0.02), (0.10, zr2 + 0.09), (0.05, zr2 + 0.15)],
                       mat_name="MAT_Brass", segments=14, loc=(cx, cy, 0)))
        p.append(sphere(0.115, (cx, cy, zr2 + 0.27), mat_name="MAT_GlassFrosted", segments=16, rings=8))
    p.append(sphere(0.075, (0, 0, -2.63), mat_name="MAT_Glow", segments=16, rings=8))
    return finish_asset(p, "AD_Chandelier")


# ---------------------------------------------------------------------------
# 4. Aplic de paret en ventall
# ---------------------------------------------------------------------------
def build_sconce():
    p = []
    # Placa de paret escalonada (y negatiu = cap a l'estada)
    p.append(box((0.44, 0.07, 0.34), (0, -0.035, -0.34), mat_name="MAT_MarbleDark", bevel=0.012))
    p.append(box((0.56, 0.07, 0.32), (0, -0.035, 0.0), mat_name="MAT_MarbleDark", bevel=0.012))
    p.append(box((0.34, 0.07, 0.30), (0, -0.035, 0.31), mat_name="MAT_MarbleDark", bevel=0.012))
    # Marc de llautó a la placa
    for z, w in ((-0.515, 0.48), (-0.165, 0.48), (-0.165, 0.60), (0.165, 0.60),
                 (0.165, 0.38), (0.465, 0.38)):
        p.append(box((w, 0.045, 0.045), (0, -0.082, z), mat_name="MAT_Brass", bevel=0.008))
    for z in (-0.34, 0.0, 0.31):
        p.append(box((0.045, 0.045, 0.30), (-0.245 if z < -0.2 else (-0.30 if z < 0.1 else -0.18), -0.082, z),
                     mat_name="MAT_Brass", bevel=0.008))
        p.append(box((0.045, 0.045, 0.30), (0.245 if z < -0.2 else (0.30 if z < 0.1 else 0.18), -0.082, z),
                     mat_name="MAT_Brass", bevel=0.008))
    # Braç i copa
    p.append(box((0.11, 0.26, 0.10), (0, -0.22, -0.11), mat_name="MAT_BrassAged", bevel=0.015))
    p.append(box((0.17, 0.07, 0.17), (0, -0.335, -0.11), mat_name="MAT_Brass", bevel=0.012))
    p.append(lathe([(0.035, -0.10), (0.11, -0.10), (0.15, -0.04), (0.17, 0.05), (0.145, 0.09)],
                   mat_name="MAT_Brass", segments=20, loc=(0, -0.34, 0.0)))
    # Esfera de vidre glaçat i bulb
    p.append(sphere(0.155, (0, -0.34, 0.13), mat_name="MAT_GlassFrosted", segments=20, rings=12))
    p.append(sphere(0.085, (0, -0.34, 0.13), mat_name="MAT_Glow", segments=14, rings=8))
    # Ventall: vidre glaçat + nervis de llautó
    arc = []
    n = 13
    span = radians(150.0)
    for i in range(n):
        ang = -span * 0.5 + span * float(i) / float(n - 1)
        arc.append((sin(ang) * 0.56, 0.06 + cos(ang) * 0.56))
    fan_pts = [(0.0, 0.06)] + arc
    p.append(prism_xz(fan_pts, 0.022, y=-0.35, mat_name="MAT_GlassFrosted", bevel=0.006))
    for i, (ax, az) in enumerate(arc):
        p.append(bar3((0, -0.365, 0.06), (ax, -0.365, az), 0.024, 0.032, "MAT_Brass", 0.004, "Nervi"))
        if i > 0:
            px, pz = arc[i - 1]
            p.append(bar3((px, -0.365, pz), (ax, -0.365, az), 0.032, 0.034, "MAT_Brass", 0.004, "Arc"))
    p.append(cylinder(0.085, 0.065, (0, -0.37, 0.06), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass", segments=20))
    # Remat escalonat superior
    p.append(box((0.16, 0.055, 0.055), (0, -0.085, 0.50), mat_name="MAT_Brass", bevel=0.008))
    p.append(box((0.08, 0.055, 0.09), (0, -0.085, 0.565), mat_name="MAT_Brass", bevel=0.008))
    return finish_asset(p, "AD_WallSconce")


# ---------------------------------------------------------------------------
# 5. Relleu de paret amb sol radiant
# ---------------------------------------------------------------------------
def build_wall_relief():
    p = []
    W, H = 2.6, 3.4
    p.append(box((W, 0.10, H), (0, -0.05, 0), mat_name="MAT_MarbleDark", bevel=0.018))
    # Marc exterior
    p.append(box((W + 0.24, 0.20, 0.22), (0, -0.11, H * 0.5), mat_name="MAT_BrassAged", bevel=0.018))
    p.append(box((W + 0.24, 0.20, 0.22), (0, -0.11, -H * 0.5), mat_name="MAT_BrassAged", bevel=0.018))
    p.append(box((0.22, 0.20, H - 0.22), (-W * 0.5, -0.11, 0), mat_name="MAT_BrassAged", bevel=0.018))
    p.append(box((0.22, 0.20, H - 0.22), (W * 0.5, -0.11, 0), mat_name="MAT_BrassAged", bevel=0.018))
    # Cantonades escalonades
    for sx in (-1, 1):
        for sz in (-1, 1):
            cx, cz = sx * (W * 0.5 + 0.02), sz * (H * 0.5)
            p.append(box((0.44, 0.24, 0.16), (cx, -0.13, cz), mat_name="MAT_Brass", bevel=0.014))
            p.append(box((0.30, 0.27, 0.12), (cx, -0.145, cz - sz * 0.10), mat_name="MAT_Brass", bevel=0.012))
            p.append(box((0.16, 0.30, 0.08), (cx, -0.16, cz - sz * 0.18), mat_name="MAT_MarbleDark", bevel=0.01))
    # Filet interior
    for sz in (-1, 1):
        p.append(box((W - 0.36, 0.05, 0.045), (0, -0.125, sz * (H * 0.5 - 0.22)), mat_name="MAT_Brass", bevel=0.007))
    for sx in (-1, 1):
        p.append(box((0.045, 0.05, H - 0.46), (sx * (W * 0.5 - 0.20), -0.125, 0), mat_name="MAT_Brass", bevel=0.007))
    # Sol radiant
    cz = 0.42
    p.extend(sunburst(0.0, cz, -0.155, 0.36, 0.98, 0.70, rays=15, half_width=0.052,
                      depth=0.05, mat_name="MAT_Brass", name="Raig"))
    p.append(cylinder(0.36, 0.07, (0, -0.155, cz), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass", segments=32))
    p.append(torus(0.45, 0.028, (0, -0.16, cz), rot=(pi * 0.5, 0, 0), mat_name="MAT_BrassAged", major_seg=36, minor_seg=8))
    p.append(torus(0.54, 0.018, (0, -0.145, cz), rot=(pi * 0.5, 0, 0), mat_name="MAT_Glow", major_seg=36, minor_seg=6))
    # Motiu inferior: gratacels escalonats
    for w, z in ((1.72, -0.42), (1.32, -0.58), (0.94, -0.74), (0.56, -0.90)):
        p.append(box((w, 0.055, 0.075), (0, -0.145, z), mat_name="MAT_Brass", bevel=0.01))
    p.append(prism_xz([(0, -1.28), (0.16, -1.08), (0, -0.88), (-0.16, -1.08)], 0.05, y=-0.155,
                      mat_name="MAT_Glow", bevel=0.008))
    for sx in (-1, 1):
        p.append(box((0.06, 0.05, 0.92), (sx * 0.98, -0.135, -0.86), mat_name="MAT_BrassAged", bevel=0.008))
        p.append(box((0.10, 0.055, 0.07), (sx * 0.98, -0.14, -0.38), mat_name="MAT_Brass", bevel=0.008))
    return finish_asset(p, "AD_WallRelief")


# ---------------------------------------------------------------------------
# 6. Taula de banquet modular (4 m x 3 m)
# ---------------------------------------------------------------------------
def build_table():
    p = []
    LEN, WID = 4.0, 3.0
    top = 0.88
    p.append(box((LEN, WID, 0.085), (0, 0, top - 0.0425), mat_name="MAT_MarbleDark", bevel=0.018))
    # Motllura perimetral de llautó
    for sy in (-1, 1):
        p.append(box((LEN + 0.05, 0.065, 0.075), (0, sy * (WID * 0.5), top - 0.095), mat_name="MAT_Brass", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.065, WID - 0.04, 0.075), (sx * (LEN * 0.5), 0, top - 0.095), mat_name="MAT_Brass", bevel=0.01))
    # Incrustació perimetral al pla de la taula
    iz = top + 0.008
    for sy in (-1, 1):
        p.append(box((LEN - 0.36, 0.026, 0.018), (0, sy * (WID * 0.5 - 0.16), iz), mat_name="MAT_Brass", bevel=0.004))
    for sx in (-1, 1):
        p.append(box((0.026, WID - 0.36, 0.018), (sx * (LEN * 0.5 - 0.16), 0, iz), mat_name="MAT_Brass", bevel=0.004))
    # Medallons rombals i filets centrals
    for x in (-1.25, 0.0, 1.25):
        p.append(box((0.30, 0.30, 0.016), (x, 0, iz), rot=(0, 0, pi * 0.25), mat_name="MAT_Brass", bevel=0.005))
        p.append(box((0.16, 0.16, 0.018), (x, 0, iz + 0.004), rot=(0, 0, pi * 0.25), mat_name="MAT_MarbleCream", bevel=0.004))
    for x in (-0.62, 0.62):
        p.append(box((0.34, 0.025, 0.014), (x, 0, iz), mat_name="MAT_Brass", bevel=0.004))
    for sy in (-1, 1):
        for x in (-0.62, 0.62):
            p.append(box((0.20, 0.018, 0.014), (x, sy * 0.86, iz), mat_name="MAT_BrassAged", bevel=0.004))
    # Faixa sota el sobre
    for sy in (-1, 1):
        p.append(box((LEN - 0.28, 0.10, 0.15), (0, sy * (WID * 0.5 - 0.16), top - 0.20), mat_name="MAT_Wood", bevel=0.012))
        for i in range(15):
            x = -1.70 + i * (3.40 / 14.0)
            p.append(box((0.026, 0.026, 0.115), (x, sy * (WID * 0.5 - 0.105), top - 0.20),
                         mat_name="MAT_BrassAged" if i % 2 == 0 else "MAT_WoodWarm", bevel=0.004))
    for sx in (-1, 1):
        p.append(box((0.10, WID - 0.44, 0.15), (sx * (LEN * 0.5 - 0.16), 0, top - 0.20), mat_name="MAT_Wood", bevel=0.012))
    # Potes escalonades
    for sx in (-1, 1):
        for sy in (-1, 1):
            lx, ly = sx * 1.70, sy * 1.22
            p.append(box((0.26, 0.26, 0.085), (lx, ly, 0.0425), mat_name="MAT_Brass", bevel=0.012))
            p.append(box((0.22, 0.22, 0.055), (lx, ly, 0.11), mat_name="MAT_BrassAged", bevel=0.01))
            p.append(box((0.185, 0.185, 0.46), (lx, ly, 0.37), mat_name="MAT_Wood", bevel=0.014))
            for k in range(4):
                ang = k * pi * 0.5
                p.append(box((0.03, 0.03, 0.40), (lx + cos(ang) * 0.085, ly + sin(ang) * 0.085, 0.37),
                             mat_name="MAT_BrassAged", bevel=0.006))
            p.append(box((0.23, 0.23, 0.06), (lx, ly, 0.63), mat_name="MAT_Brass", bevel=0.01))
            p.append(box((0.25, 0.25, 0.08), (lx, ly, 0.70), mat_name="MAT_BrassAged", bevel=0.01))
            p.append(box((0.20, 0.20, 0.055), (lx, ly, 0.757), mat_name="MAT_Wood", bevel=0.008))
    # Travessers
    p.append(box((LEN - 0.55, 0.10, 0.085), (0, 0, 0.23), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((LEN - 0.85, 0.028, 0.022), (0, -0.055, 0.23), mat_name="MAT_Brass", bevel=0.004))
    for sx in (-1, 1):
        p.append(box((0.085, WID - 0.85, 0.08), (sx * 1.70, 0, 0.23), mat_name="MAT_Wood", bevel=0.01))
        p.append(cylinder(0.10, 0.06, (sx * 1.70, 0, 0.23), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass", segments=20))
    return finish_asset(p, "AD_BanquetTable4m")


# ---------------------------------------------------------------------------
# 7. Cadira de banquet Art Deco
# ---------------------------------------------------------------------------
def build_chair():
    p = []
    seat_top = 0.465
    # Potes davanteres i sabates de llautó
    for sx in (-1, 1):
        p.append(frustum(0.048, 0.048, 0.036, 0.036, 0.06, 0.43, mat_name="MAT_Wood",
                         loc=(sx * 0.205, -0.205, 0), bevel=0.008))
        p.append(box((0.052, 0.052, 0.07), (sx * 0.205, -0.205, 0.035), mat_name="MAT_Brass", bevel=0.008))
        # Potes del darrere que pugen fins al respatller
        p.append(box((0.045, 0.05, 0.88), (sx * 0.205, 0.215, 0.46), rot=(radians(-3.0), 0, 0),
                     mat_name="MAT_Wood", bevel=0.009))
        p.append(box((0.052, 0.052, 0.07), (sx * 0.205, 0.232, 0.035), mat_name="MAT_Brass", bevel=0.008))
    # Seient
    p.append(box((0.47, 0.48, 0.06), (0, 0.0, 0.43), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((0.455, 0.46, 0.085), (0, -0.01, seat_top), mat_name="MAT_LeatherGreen", bevel=0.028, segs=2))
    p.append(box((0.475, 0.022, 0.025), (0, -0.245, 0.435), mat_name="MAT_Brass", bevel=0.005))
    # Respatller: 3 canals encoixinats
    for cx in (-0.135, 0.0, 0.135):
        p.append(box((0.132, 0.07, 0.375), (cx, 0.195, 0.69), mat_name="MAT_LeatherGreen", bevel=0.028, segs=2))
    p.append(box((0.47, 0.045, 0.07), (0, 0.225, 0.50), mat_name="MAT_Wood", bevel=0.01))
    # Coronament escalonat
    p.append(box((0.48, 0.055, 0.07), (0, 0.235, 0.885), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((0.31, 0.055, 0.06), (0, 0.235, 0.94), mat_name="MAT_Wood", bevel=0.01))
    p.append(box((0.18, 0.06, 0.045), (0, 0.235, 0.988), mat_name="MAT_Brass", bevel=0.009))
    # Medalló radiant al coronament
    p.append(cylinder(0.05, 0.03, (0, 0.198, 0.945), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass", segments=18))
    for i in range(5):
        ang = radians(-60 + i * 30)
        p.append(bar3((0, 0.20, 0.945), (sin(ang) * 0.09, 0.20, 0.945 + cos(ang) * 0.09),
                      0.018, 0.022, "MAT_Brass", 0.004, "RaigCadira"))
    # Travessers
    p.append(cylinder(0.016, 0.41, (0, -0.205, 0.17), rot=(0, pi * 0.5, 0), mat_name="MAT_Brass", segments=14))
    for sx in (-1, 1):
        p.append(box((0.026, 0.37, 0.03), (sx * 0.205, 0.005, 0.17), mat_name="MAT_Wood", bevel=0.006))
    return finish_asset(p, "AD_DiningChair")


# ---------------------------------------------------------------------------
# 8. Canelobre de tres braços
# ---------------------------------------------------------------------------
def build_candelabra():
    p = []
    p.append(box((0.26, 0.20, 0.035), (0, 0, 0.0175), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((0.20, 0.15, 0.03), (0, 0, 0.05), mat_name="MAT_Brass", bevel=0.007))
    p.append(lathe([(0.065, 0.065), (0.045, 0.085), (0.032, 0.14), (0.05, 0.165), (0.055, 0.19),
                    (0.028, 0.215), (0.026, 0.32), (0.048, 0.34), (0.06, 0.365), (0.03, 0.385)],
                   mat_name="MAT_Brass", segments=20))
    cups = [(0.0, 0.0, 0.40), (-0.20, 0.0, 0.385), (0.20, 0.0, 0.385)]
    for x in (-1, 1):
        p.append(bar3((x * 0.04, 0, 0.31), (x * 0.16, 0, 0.255), 0.022, 0.026, "MAT_Brass", 0.005, "Brac"))
        p.append(bar3((x * 0.16, 0, 0.255), (x * 0.215, 0, 0.31), 0.022, 0.026, "MAT_Brass", 0.005, "Brac"))
        p.append(bar3((x * 0.215, 0, 0.31), (x * 0.20, 0, 0.37), 0.022, 0.026, "MAT_Brass", 0.005, "Brac"))
        p.append(sphere(0.028, (x * 0.16, 0, 0.255), mat_name="MAT_Brass", segments=10, rings=6))
    for cx, cy, cz in cups:
        p.append(lathe([(0.025, 0.0), (0.075, 0.0), (0.085, 0.025), (0.055, 0.05), (0.032, 0.055)],
                       mat_name="MAT_Brass", segments=16, loc=(cx, cy, cz)))
        p.append(cylinder(0.026, 0.16, (cx, cy, cz + 0.13), mat_name="MAT_Ceramic", segments=14))
        p.append(sphere(0.024, (cx, cy, cz + 0.245), mat_name="MAT_Glow", scale=(0.75, 0.75, 1.5), segments=10, rings=6))
    return finish_asset(p, "AD_Candelabra")


BUILDERS = [
    ("AD_Column_11m", build_column),
    ("AD_Monument", build_monument),
    ("AD_Chandelier", build_chandelier),
    ("AD_WallSconce", build_sconce),
    ("AD_WallRelief", build_wall_relief),
    ("AD_BanquetTable4m", build_table),
    ("AD_DiningChair", build_chair),
    ("AD_Candelabra", build_candelabra),
]


def run(restart=True):
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    objs = []
    for name, fn in BUILDERS:
        print("=== BUILD", name)
        objs.append(fn())
    return objs
