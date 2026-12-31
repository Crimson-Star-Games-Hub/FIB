"""Pick-ups i camions lleugers dels anys 50-80, sense marques."""
from math import cos, pi, radians, sin, tau

import mansion_builder_lib as L
from furn_lib import add, bar, carton, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from res_furgonetes_lib import (CHROME, DARK, GLASS, IRON, RUBBER, STEEL, axle, box, bumper, cab_body, crate, carve, dash, drum, handle, headlamp, hinge,
                                lettering, lever, made, mirror, one_material, plate, sack, seats, tail, underbody, van_body, wheel, wiper)

FAMILY = "vehicles"
RUST, PINE, GREYWOOD, ALU = "MAT_Rust", "MAT_FnPine", "MAT_RvWoodGrey", "MAT_RvAluminium"

# --- Pick-up dels seixanta ----------------------------------------------------
PICK = {
    "ends": (0.02, 2.42),
    "half": [(0.0, 0.90), (0.9, 0.905), (1.9, 0.90), (2.42, 0.865)],
    "fender": [(0.0, 1.04), (1.1, 1.03), (1.9, 0.99), (2.42, 0.95)],
    "hood": [(0.0, 1.06), (1.15, 1.10), (1.9, 1.055), (2.42, 0.975)],
    "hood_w": [(0.0, 0.70), (1.1, 0.66), (2.42, 0.60)],
    "sill": [(0.0, 0.40), (1.2, 0.40), (2.0, 0.46), (2.42, 0.52)],
    "cab": {"z": (1.02, 1.64), "front": (1.10, 0.74), "rear": (0.07, 0.17), "half": (0.835, 0.70), "power": 0.24, "floor": 0.48},
}
PAX_F, PAX_R, PR = 1.72, -1.32, 0.355


def _pick_cab(paint, s=PICK, flat=(0, 0), dead=False):
    b = cab_body(s, paint)
    low = b.lower
    y0 = s["cab"]["rear"][0]
    b.window("F", [(-0.69, 1.12), (0.69, 1.12), (0.60, 1.59), (-0.60, 1.59)], 0.07)
    b.window("B", [(-0.56, 1.16), (0.56, 1.16), (0.52, 1.55), (-0.52, 1.55)], 0.07)
    for f in "RL":
        b.window(f, [(y0 + 0.17, 1.10), (0.92, 1.10), (0.70, 1.58), (y0 + 0.21, 1.58)], 0.06)
        low.groove(f, [(0.12, 1.00), (0.12, 0.47), (1.08, 0.47), (1.13, 1.00)], 0.05, False)
        low.trim(f, [(0.06, 0.86), (2.28, 0.83)] if f == "L" else [(2.28, 0.83), (0.06, 0.86)], 0.011, 0.010, CHROME, 0.0)
    return b, low


def pickup_front(low, lamps=0.66):
    """Morro: boca de graella encastada amb lames i fars dobles."""
    y = low.at("F", 0, 0.78)[0].y
    low.tools.append(L.box((1.52, 0.20, 0.24), (0, y + 0.03, 0.775), mat_name=low.paint, bevel=0.0))
    low.finish()
    box((1.56, 0.03, 0.28), (0, y - 0.078, 0.775), DARK, 0.0)
    for i in range(5):
        box((1.06, 0.035, 0.014), (0, y - 0.035, 0.688 + i * 0.043), CHROME, 0.004)
    for x in (-0.35, 0.0, 0.35):
        box((0.016, 0.03, 0.235), (x, y - 0.045, 0.775), CHROME, 0.003)
    path = [(-0.765, 0.65), (0.765, 0.65), (0.765, 0.90), (-0.765, 0.90)]
    low.trim("F", path, 0.013, 0.013, CHROME, 0.03, True)
    for s in (-1, 1):
        box((0.225, 0.03, 0.225), (s * 0.645, y - 0.05, 0.775), "MAT_CarSteel", 0.006)
        headlamp((s * 0.645, y - 0.025, 0.775), 0.083)
        box((0.15, 0.03, 0.05), low.on("F", s * 0.62, 0.585, 0.004), "MAT_CarAmber", 0.01)
    return y


def pickup_bed(paint, y0=-2.45, y1=-0.05, half=0.895, z0=0.45, top=1.04, gate=0.0, floor=0.66):
    """Caixa de xapa amb passos de roda, vora girada i portella."""
    t = 0.045
    out = [(half - 0.05, z0), (half - 0.012, z0 + 0.05), (half, z0 + 0.25), (half + 0.004, 0.80), (half, 0.90), (half - 0.012, top - 0.035), (half - 0.012, top),
           (half - 0.03, top + 0.012), (half - 0.095, top + 0.008), (half - 0.10, top - 0.012), (half - t - 0.02, top - 0.03), (half - t - 0.02, floor)]
    sec = [(x, z) for x, z in out] + [(-x, z) for x, z in reversed(out)]
    n = 12
    shell = loft([[(x, y0 + (y1 - y0) * i / n, z) for x, z in sec] for i in range(n + 1)], "Caixa", paint)
    tools = []
    for s in (-1, 1):
        tools.append(L.cylinder(0.42, 0.36, (s * (half + 0.02), PAX_R, PR + 0.03), (0, pi / 2, 0), mat_name=paint, segments=40, bevel=0.0))
        tools.append(L.box((0.02, 0.012, 1.0), (s * (half + 0.002), y0 + 0.10, 0.8), mat_name=paint, bevel=0.0))
    carve(shell, tools)
    one_material(shell)
    L._shade(shell, 32)
    add(shell)
    for s in (-1, 1):
        # Guardafang interior de la caixa i vora del pas de roda.
        arc = [radians(-2 + 184 * i / 14) for i in range(15)]
        sec2 = [(half - 0.05, 0.42), (half - 0.05, 0.435), (half - 0.29, 0.435), (half - 0.29, 0.05), (half - 0.275, 0.05), (half - 0.275, 0.42)]
        tub = loft([[(s * x, PAX_R + r * cos(a), PR + 0.03 + r * sin(a)) for x, r in sec2] for a in arc], "Tub", paint)
        L._shade(tub, 35)
        add(tub)
        lip = loft([[(s * (half + dx), PAX_R + (0.42 + dr) * cos(a), PR + 0.03 + (0.42 + dr) * sin(a)) for dx, dr in ((-0.03, -0.002), (0.012, -0.004), (0.016, 0.012), (0.008, 0.032), (-0.03, 0.036))] for a in arc], "Arc", paint)
        L._shade(lip, 60)
        add(lip)
        box((0.075, 0.035, 0.20), (s * (half - 0.055), y0 - 0.008, 0.80), CHROME, 0.008)
        box((0.058, 0.04, 0.13), (s * (half - 0.055), y0 - 0.014, 0.775), "MAT_CarTail", 0.010)
        box((0.058, 0.04, 0.045), (s * (half - 0.055), y0 - 0.014, 0.872), "MAT_CarAmber", 0.010)
    # Paret del davant i nervis del terra.
    w = 2 * (half - 0.066)
    box((w + 0.03, 0.03, top - floor + 0.0), (0, y1 - 0.02, (top + floor) / 2 - 0.004), paint, 0.006)
    for i in range(9):
        box((0.055, y1 - y0 - 0.12, 0.012), (-0.52 + i * 0.13, (y0 + y1) / 2 + 0.01, floor + 0.004), paint, 0.005)
    # Portella: abatuda `gate` radians.
    gw = 2 * (half - 0.115)
    with group((0, y0 + 0.028, floor + 0.012), (gate, 0, 0)):
        h = top - floor - 0.02
        box((gw, 0.035, h), (0, 0, h / 2), paint, 0.010)
        for z in (0.045, h - 0.045):
            box((gw - 0.06, 0.012, 0.03), (0, -0.021, z), paint, 0.005)
        for i in range(5):
            box((0.03, 0.012, h - 0.13), (-gw / 2 + 0.10 + i * (gw - 0.2) / 4, -0.0205, h / 2), paint, 0.005)
        box((0.20, 0.022, 0.05), (0, -0.026, h - 0.10), CHROME, 0.008)
    if gate > 1:
        for s in (-1, 1):
            pipe([(s * (gw / 2 + 0.005), y0 + 0.03, top - 0.06), (s * (gw / 2 - 0.01), y0 - 0.32, floor + 0.05)], 0.006, IRON, 0, 6, 1)


def pickup(paint="MAT_RvCarRed", gate=0.0, flat=(0, 0, 0, 0)):
    b, low = _pick_cab(paint)
    low.arch(PAX_F, PR + 0.03, 0.42, 0.44, 0.30)
    low.groove("T", [(-0.66, 2.30), (-0.69, 1.16), (0.69, 1.16), (0.66, 2.30)], 0.05, False)
    y = pickup_front(low)
    b.finish()
    for f, s in (("R", 1), ("L", -1)):
        handle(low, f, 0.26, 0.93)
        mirror(low, f, 1.02, 0.985, 0.14, 0.20)
        box((0.12, 0.90, 0.035), (s * 0.82, 0.62, 0.40), DARK, 0.01)
    for x in (-0.44, 0.16):
        wiper(b, x, 1.115, x + 0.28, 1.30)
    bumper(y + 0.06, 0.50, 0.90, True, CHROME, 0.075, 0.30, 0.05)
    plate((0, y + 0.145, 0.50))
    # Preses d'aire del capó.
    for i in range(5):
        box((0.34, 0.012, 0.012), (0, 1.22 + i * 0.030, low.at("T", 0, 1.22 + i * 0.03)[0].z + 0.002), DARK, 0.002)
    pickup_bed(paint, gate=gate)
    bumper(-2.50, 0.50, 0.86, False, CHROME, 0.06, 0.10, 0.02)
    plate((0.52, -2.548, 0.50), False, 0.34)
    underbody(-2.35, 2.1, 0.46, half=0.36)
    axle(PAX_F, PR, 0.68, False)
    axle(PAX_R, PR, 0.68)
    for i, (s, yy) in enumerate(((-1, PAX_F), (1, PAX_F), (-1, PAX_R), (1, PAX_R))):
        wheel(s * 0.775, yy, PR, 0.19, flat=flat[i] == 1, bare=flat[i] == 2)
    cushion((1.42, 0.50, 0.16), (0, 0.50, 0.80), "MAT_CarSeat", 0.15, (radians(4), 0, 0), 0.05, 0.005, 9, None, 1, 0.02)
    cushion((1.42, 0.50, 0.13), (0, 0.24, 1.08), "MAT_CarSeat", 0.18, (radians(77), 0, 0), 0.05, 0.005, 9, None, 2)
    box((1.36, 0.46, 0.24), (0, 0.48, 0.61), DARK, 0.01)
    dash(0.90, 0.98, 0.74, -0.40, 0.205, 40, DARK, RUBBER, 0.22)
    lever(0.0, 0.92, 0.50, 0.42)
    return b


def pickup_loaded():
    pickup("MAT_CarPaintBlue", gate=radians(88), flat=(0, 1, 0, 0))
    z = 0.672
    # Bidons, sacs, roda i somier lligats.
    drum(-0.46, -0.42, z, 0.27, 0.80, "MAT_FnRust")
    drum(0.12, -0.38, z, 0.27, 0.80, "MAT_RvPaintNavy")
    crate((0.52, 0.44, 0.40), (0.50, -0.95, z), 0.10, lid=True)
    sack(-0.18, -1.12, z, 0.2, seed=1)
    sack(-0.22, -1.42, z, -0.15, seed=2)
    sack(-0.20, -1.26, z + 0.185, 0.05, seed=3)
    carton((0.46, 0.38, 0.32), (0.30, -1.75, z), 0.3, seed=4)
    with group((-0.38, -2.02, z + 0.095), (radians(4), 0, 0)):
        turn([(0.185, 0.075), (0.262, 0.094), (0.305, 0.055), (0.299, 0.0), (0.305, -0.055), (0.262, -0.094), (0.185, -0.075), (0.185, 0.075)], RUBBER, segs=26)
    # Tauló que sobresurt per darrere i corda.
    for i, x in enumerate((0.60, 0.70)):
        with group((x, -1.65, z + 0.05 + 0.04 * i), (radians(-1.5 - i), 0, radians(2 + 3 * i))):
            box((0.16, 2.1, 0.032), (0, 0, 0), GREYWOOD, 0.004)
    pipe([(-0.80, -1.25, 1.06), (-0.52, -1.25, 1.10), (-0.20, -1.26, 1.085), (0.10, -1.24, 1.05), (0.32, -1.10, 1.105), (0.62, -1.05, 1.105), (0.80, -1.10, 1.06)], 0.009, "MAT_RvRope", 0.08, 7, 3)


# --- Camioneta de morro rodó amb caixa de fusta -------------------------------
FARM = {
    "ends": (0.42, 2.70),
    "half": [(0.42, 0.80), (1.10, 0.82), (1.45, 0.93), (2.2, 0.94), (2.70, 0.86)],
    "fender": [(0.42, 1.14), (1.2, 1.12), (1.65, 1.02), (2.1, 1.01), (2.45, 0.93), (2.70, 0.78)],
    "hood": [(0.42, 1.17), (1.38, 1.27), (2.1, 1.22), (2.45, 1.15), (2.70, 1.02)],
    "hood_w": [(0.42, 0.68), (1.3, 0.60), (2.1, 0.42), (2.70, 0.30)],
    "sill": [(0.42, 0.52), (1.4, 0.52), (2.2, 0.56), (2.70, 0.62)],
    "cab": {"z": (1.12, 1.80), "front": (1.33, 1.12), "rear": (0.46, 0.55), "half": (0.755, 0.655), "power": 0.36, "floor": 0.60, "dome": 1.25},
}
FAX_F, FAX_R, FR = 2.05, -1.35, 0.39


def farm_truck(paint="MAT_CarPaintGreen"):
    b = cab_body(FARM, paint)
    low = b.lower
    for s in (-1, 1):
        w = [(0.03, 1.29), (0.58, 1.29), (0.52, 1.70), (0.03, 1.70)]
        b.window("F", [(s * x, z) for x, z in (w if s > 0 else w[::-1])], 0.06)
    b.window("B", [(-0.40, 1.32), (0.40, 1.32), (0.36, 1.64), (-0.36, 1.64)], 0.10)
    for f in "RL":
        b.window(f, [(0.68, 1.22), (1.20, 1.22), (1.06, 1.70), (0.71, 1.70)], 0.07)
        low.groove(f, [(0.56, 1.10), (0.56, 0.60), (1.24, 0.60), (1.27, 1.10)], 0.06, False)
        for i in range(5):
            y = 1.62 + i * 0.075
            low.trim(f, [(y, 1.085), (y + 0.05, 1.165)] if f == "L" else [(y + 0.05, 1.165), (y, 1.085)], 0.008, 0.012, paint, 0.0)
    low.arch(FAX_F, FR + 0.03, 0.455, 0.56, 0.34)
    low.finish()
    b.finish()
    # Graella vertical de cascada i fars sobre els parafangs.
    y = low.at("F", 0, 0.85)[0].y
    for i in range(-4, 5):
        x = i * 0.052
        zt = 1.06 - 0.9 * x * x * 1.6
        pts = [(x, 0.68), (x, 0.80), (x, 0.92), (x, zt - 0.06), (x, zt - 0.02)]
        low.trim("F", pts, 0.012, 0.022, CHROME, 0.0)
    low.trim("F", [(-0.26, 0.665), (0.26, 0.665), (0.25, 0.92), (0.10, 1.035), (-0.10, 1.035), (-0.25, 0.92)], 0.010, 0.012, CHROME, 0.06, True)
    low.trim("T", [(0, 1.45), (0, 2.58)], 0.012, 0.014, CHROME, 0.0)
    for s in (-1, 1):
        p = low.on("F", s * 0.64, 0.80, 0.0)
        turn([(0.03, -0.20), (0.075, -0.13), (0.108, -0.04), (0.118, 0.03), (0, 0.03)], paint, (p.x, p.y + 0.02, p.z + 0.02), (radians(-90), 0, 0), 26)
        headlamp((p.x, p.y + 0.06, p.z + 0.02), 0.098)
        f = "R" if s > 0 else "L"
        handle(low, f, 0.68, 1.02)
        mirror(low, f, 1.24, 1.08, 0.24, 0.24, IRON, True)
        hinge(low, f, 1.285, 0.72)
        hinge(low, f, 1.285, 1.02)
        box((0.20, 0.72, 0.03), (s * 0.80, 0.93, 0.50), DARK, 0.01)
        wiper(b, s * 0.10, 1.275, s * 0.32, 1.45)
    bumper(y + 0.07, 0.56, 0.96, True, paint, 0.075, 0.16, 0.05)
    # Davantal de xapa entre els parafangs i el para-xocs.
    rows = [(x, low.at("F", x, 0.70)[0].y - 0.012) for x in [-0.80 + 0.16 * i for i in range(11)]]
    apron = loft([[(x, q - 0.03, 0.50), (x, q - 0.022, 0.50), (x, q + 0.004, 0.60), (x, q, 0.71), (x, q - 0.03, 0.71)] for x, q in rows], "Davantal", paint)
    L._shade(apron, 40)
    add(apron)
    plate((0, y + 0.155, 0.56))
    cushion((1.18, 0.44, 0.15), (0, 0.86, 0.93), "MAT_FnLeather", 0.15, (radians(4), 0, 0), 0.05, 0.005, 8, None, 1, 0.02)
    cushion((1.18, 0.50, 0.12), (0, 0.63, 1.22), "MAT_FnLeather", 0.18, (radians(78), 0, 0), 0.05, 0.005, 8, None, 2)
    box((1.16, 0.42, 0.27), (0, 0.85, 0.725), DARK, 0.01)
    dash(1.14, 1.11, 0.62, -0.32, 0.205, 40, DARK, RUBBER, 0.20)
    wood_bed()
    underbody(-2.55, 2.45, 0.62, half=0.36)
    axle(FAX_F, FR, 0.70, False)
    axle(FAX_R, FR, 0.72)
    for s in (-1, 1):
        wheel(s * 0.80, FAX_F, FR, 0.19, cap=None, flat=s > 0)
        wheel(s * 0.86, FAX_R, FR, 0.18, cap=None, dual=True)
        box((0.16, 0.05, 0.09), (s * 0.62, -2.63, 0.66), DARK, 0.008)
        box((0.09, 0.05, 0.075), (s * 0.645, -2.642, 0.66), "MAT_CarTail", 0.012)
        box((0.045, 0.05, 0.075), (s * 0.565, -2.642, 0.66), "MAT_CarAmber", 0.010)
        # Guardafangs de xapa del darrere.
        arc = [radians(18 + 144 * i / 12) for i in range(13)]
        g = loft([[(s * x, FAX_R + r * cos(a), FR + r * sin(a)) for x, r in ((0.60, 0.46), (0.97, 0.46), (0.985, 0.44), (0.978, 0.436), (0.965, 0.452), (0.60, 0.452))] for a in arc], "Guardafang", DARK)
        L._shade(g, 40)
        add(g)
    box((1.55, 0.05, 0.10), (0, -2.60, 0.665), DARK, 0.008)
    for s in (-1, 1):
        box((0.07, 0.10, 0.20), (s * 0.36, -2.575, 0.74), DARK, 0.006)
    # Dipòsit de gasoil al costat.
    turn([(0, -0.30), (0.13, -0.30), (0.15, -0.28), (0.15, 0.28), (0.13, 0.30), (0, 0.30)], STEEL, (0.62, -0.25, 0.62), (pi / 2, 0, 0), 20)
    plate((0, -2.65, 0.66), False, 0.36)


def wood_bed(y0=-2.62, y1=0.32, half=1.0, z=0.90):
    """Caixa de posts amb baranes de muntants i llistons, desgastada."""
    for x in (-0.36, 0.36):
        box((0.09, y1 - y0 - 0.02, 0.12), (x, (y0 + y1) / 2, z - 0.165), GREYWOOD, 0.006)
    for i in range(6):
        box((2 * half - 0.05, 0.08, 0.075), (0, y0 + 0.15 + i * (y1 - y0 - 0.3) / 5, z - 0.068), GREYWOOD, 0.005)
    n = 11
    for i in range(n):
        w = 2 * half / n
        cut_ = 0.05 * ((i * 7) % 3) / 3
        box((w - 0.008, y1 - y0 - cut_, 0.032), (-half + w * (i + 0.5), (y0 + y1) / 2 + cut_ / 2, z - 0.014 + 0.002 * ((i * 5) % 3)), GREYWOOD, 0.003)
    for s in (-1, 1):
        box((0.012, y1 - y0 + 0.01, 0.07), (s * (half + 0.007), (y0 + y1) / 2, z - 0.03), IRON, 0.003)
    # Baranes: muntants amb estrep de ferro i quatre llistons.
    rails = (0.10, 0.27, 0.44, 0.62)
    m = 6
    for s in (-1, 1):
        for i in range(m):
            y = y0 + 0.10 + i * (y1 - y0 - 0.20) / (m - 1)
            box((0.045, 0.07, 0.80), (s * (half - 0.03), y, z + 0.36), PINE, 0.005)
            box((0.012, 0.09, 0.05), (s * (half + 0.018), y, z - 0.03), IRON, 0.003)
        for k, h in enumerate(rails):
            if s > 0 and k == 2:
                # Un llistó trencat i penjant d'un clau.
                box((0.022, 1.35, 0.115), (s * (half - 0.066), y0 + 0.75, z + h), PINE, 0.004)
                with group((s * (half - 0.068), y1 - 0.12, z + h), (radians(13), 0, 0)):
                    box((0.022, 1.15, 0.11), (0, -0.55, 0), PINE, 0.004)
                continue
            box((0.022, y1 - y0 - 0.02, 0.12), (s * (half - 0.066), (y0 + y1) / 2, z + h), PINE, 0.004)
            for i in range(m):
                cyl(0.009, 0.01, (s * (half - 0.080), y0 + 0.10 + i * (y1 - y0 - 0.20) / (m - 1), z + h), IRON, (0, pi / 2, 0), 6)
    for y, up in ((y1 - 0.03, True), (y0 + 0.03, False)):
        for x in (-0.86, -0.30, 0.30, 0.86):
            box((0.07, 0.045, 0.98 if up else 0.62), (x, y, z + (0.45 if up else 0.30)), PINE, 0.005)
        for k, h in enumerate(rails + (0.80,) if up else rails[:3]):
            box((2 * half - 0.15, 0.022, 0.12), (0, y - 0.036 if up else y + 0.036, z + h), PINE, 0.004)


def farm_loaded():
    farm_truck("MAT_CarPaintRed")
    z = 0.905
    for i in range(4):
        for k in range(2):
            hay(-0.42 + 0.86 * k, 0.0 - i * 0.56, z, i * 3 + k)
    for i in range(3):
        hay(-0.36 + 0.02 * i, -0.02 - i * 0.60, z + 0.40, 20 + i, pi / 2 if i == 1 else 0.05)
    hay(0.46, -0.55, z + 0.40, 31, 0.1)


def hay(x, y, z, seed, rot=0.0):
    """Bala de palla lligada amb dues cordes."""
    with group((x, y, z), (0, 0, rot)):
        cushion((0.82, 0.50, 0.39), (0, 0, 0.197), "MAT_RvStraw", 0.06, r=0.05, wrinkle=0.022, n=9, seed=seed)
        for s in (-0.2, 0.2):
            pipe([(s, -0.262, 0.03), (s, -0.262, 0.37), (s, -0.20, 0.408), (s, 0.20, 0.408), (s, 0.262, 0.37), (s, 0.262, 0.03)], 0.005, "MAT_RvRope", 0.04, 5, 2)


# --- Camió petit de cabina avançada -------------------------------------------
COE = {
    "sill": 0.56, "roof": 2.14, "roof_r": (0.20, 0.16), "crown": 0.04, "round": (0.17, 0.09), "bow": (0.09, 0.0),
    "half": [(0.56, 0.90), (0.80, 0.94), (1.25, 0.94), (2.14, 0.84)],
    "front": [(0.56, 2.42), (0.75, 2.47), (1.25, 2.46), (1.36, 2.42), (2.0, 2.17), (2.14, 2.06)],
    "rear": [(0.56, 0.72), (2.14, 0.74)], "levels": [1.25, 1.31, 1.36],
}
CAX_F, CAX_R, CR = 1.62, -1.55, 0.385


def box_truck(paint="MAT_RvCarWhite", accent="MAT_RvCarNavy", word="MUDANZAS", second="Guardamuebles", door=0.55):
    b = van_body(COE, paint)
    b.window("F", [(-0.79, 1.36), (0.79, 1.36), (0.71, 1.98), (-0.71, 1.98)], 0.08)
    b.window("B", [(-0.30, 1.50), (0.30, 1.50), (0.30, 1.80), (-0.30, 1.80)], 0.05)
    d = [(1.00, 0.95), (1.16, 1.02), (1.95, 1.02), (2.17, 1.02), (2.14, 1.34), (1.86, 2.02), (1.00, 2.02)]
    for f in "RL":
        b.window(f, [(1.08, 1.34), (2.04, 1.34), (1.81, 1.94), (1.08, 1.94)], 0.06)
        b.groove(f, d, 0.05)
    b.arch(CAX_F, CR + 0.03, 0.46, COE["sill"], 0.34)
    b.finish()
    # Graella negra ampla i fars.
    for i in range(6):
        b.trim("F", [(-0.50, 0.86 + i * 0.045), (0.50, 0.86 + i * 0.045)], 0.014, 0.014, DARK, 0.0)
    b.trim("F", [(-0.53, 0.83), (0.53, 0.83), (0.53, 1.12), (-0.53, 1.12)], 0.009, 0.018, CHROME, 0.04, True)
    b.trim("F", [(-0.86, 1.245), (0.86, 1.245)], 0.030, 0.008, accent, 0.0)
    for f in "RL":
        b.trim(f, [(2.27, 1.245), (0.82, 1.245)] if f == "R" else [(0.82, 1.245), (2.27, 1.245)], 0.030, 0.008, accent, 0.0)
    for s in (-1, 1):
        headlamp(b.on("F", s * 0.68, 0.95, 0.008), 0.095)
        box((0.13, 0.03, 0.05), b.on("F", s * 0.68, 0.77, 0.006), "MAT_CarAmber", 0.01)
        f = "R" if s > 0 else "L"
        handle(b, f, 1.12, 1.15)
        mirror(b, f, 2.12, 1.30, 0.22, 0.30, IRON, True)
        for z in (1.08, 1.32):
            hinge(b, f, 2.185, z)
        box((0.16, 0.34, 0.025), (s * 0.82, 0.98, 0.50), DARK, 0.006)
        wiper(b, s * 0.62 - 0.30, 1.325, s * 0.62 - 0.02, 1.55)
    bumper(2.45, 0.58, 0.95, True, "MAT_RvCarGrey", 0.085, 0.22, 0.06)
    plate((0, 2.545, 0.58))
    seats(1.42, 1.04, 0.52, (-0.46, 0.46), "MAT_CarSeat", 0.58)
    box((1.62, 0.72, 0.34), (0, 1.50, 0.80), DARK, 0.03)
    dash(2.10, 1.20, 0.80, -0.46, 0.22, 66, DARK, RUBBER, 0.26)
    cargo_box(b, paint, accent, word, second, door)
    underbody(-2.75, 2.1, 0.60, half=0.38)
    axle(CAX_F, CR, 0.70, False)
    axle(CAX_R, CR, 0.75)
    for s in (-1, 1):
        wheel(s * 0.80, CAX_F, CR, 0.19, cap=None)
        wheel(s * 0.90, CAX_R, CR, 0.18, cap=None, dual=True, flat=s < 0)
        # Faldó de goma darrere les rodes i caixa d'eines.
        box((0.44, 0.008, 0.36), (s * 0.78, CAX_R - 0.50, 0.50), RUBBER, 0.0, (radians(-3), 0, 0))
    box((0.34, 0.62, 0.30), (0.80, -0.35, 0.56), "MAT_RvCarGrey", 0.015)
    turn([(0, -0.36), (0.17, -0.36), (0.20, -0.33), (0.20, 0.33), (0.17, 0.36), (0, 0.36)], STEEL, (-0.78, -0.35, 0.57), (pi / 2, 0, 0), 22)


def cargo_box(b, paint, accent, word, second, door):
    """Caixa de xapa amb cantoneres, nervis i persiana mig oberta darrere."""
    y0, y1, hw, z0, z1 = -2.86, 0.62, 1.05, 0.80, 2.72
    t = 0.035
    panel = [(-hw, z0), (hw, z0), (hw, z1 - 0.05), (hw - 0.015, z1 - 0.015), (hw - 0.05, z1), (0, z1 + 0.02), (-hw + 0.05, z1), (-hw + 0.015, z1 - 0.015), (-hw, z1 - 0.05)]
    shell = loft([[(x, y, z) for x, z in panel] for y in (y0, (y0 + y1) / 2, y1)], "Caixa", paint)
    tool = L.box((2 * hw - 2 * t, y1 - y0, z1 - z0 - 2 * t), (0, (y0 + y1) / 2 - t, (z0 + z1) / 2 + 0.006), mat_name=paint, bevel=0.0)
    carve(shell, [tool])
    one_material(shell)
    L._shade(shell, 32)
    add(shell)
    for s in (-1, 1):
        # Cantoneres d'alumini i nervis en omega.
        box((0.05, y1 - y0 + 0.03, 0.05), (s * (hw - 0.012), (y0 + y1) / 2, z1 - 0.018), ALU, 0.012)
        box((0.03, y1 - y0 + 0.02, 0.09), (s * (hw - 0.002), (y0 + y1) / 2, z0 + 0.035), ALU, 0.008)
        for y in (y0 + 0.02, y1 - 0.02):
            box((0.055, 0.06, z1 - z0 - 0.02), (s * (hw - 0.014), y, (z0 + z1) / 2), ALU, 0.012)
        for i in range(8):
            y = y0 + 0.42 + i * (y1 - y0 - 0.84) / 7
            if s < 0 and 1 <= i <= 6:
                continue
            box((0.02, 0.05, z1 - z0 - 0.18), (s * (hw + 0.006), y, (z0 + z1) / 2 + 0.01), paint, 0.007)
        for y in (y0 + 0.10, y1 - 0.10):
            box((0.02, 0.05, 0.035), (s * (hw + 0.012), y, z0 + 0.16), "MAT_CarAmber", 0.006)
        box((0.10, 0.03, 0.11), (s * (hw - 0.12), y0 - 0.022, z0 - 0.09), "MAT_CarTail", 0.012)
        box((0.10, 0.03, 0.06), (s * (hw - 0.24), y0 - 0.022, z0 - 0.09), "MAT_CarAmber", 0.012)
    box((2 * hw - 0.08, 0.03, 0.20), (0, y0 + 0.01, z0 - 0.09), DARK, 0.006)
    for x in (-0.6, -0.2, 0.2, 0.6):
        box((0.02, 0.02, z1 - z0 - 0.2), (x, y1 + 0.006, (z0 + z1) / 2), paint, 0.006)
    # Persiana de lames articulades, oberta `door`.
    slat, w = 0.105, 2 * hw - 2 * t - 0.05
    top, bottom = z1 - t - 0.03, z0 + t + 0.02 + (z1 - z0 - 0.15) * door
    k = 0
    z = bottom
    while z + slat < top:
        box((w, 0.022, slat - 0.004), (0, y0 + 0.055, z + slat / 2), accent if k == 0 else paint, 0.007, segs=1)
        z += slat
        k += 1
    for s in (-1, 1):
        box((0.04, 0.05, z1 - z0 - 0.09), (s * (w / 2 + 0.008), y0 + 0.058, (z0 + z1) / 2), ALU, 0.004)
        pipe([(s * 0.14, y0 + 0.046, bottom + 0.05), (s * 0.14, y0 + 0.010, bottom + 0.05), (s * 0.05, y0 + 0.010, bottom + 0.05)], 0.008, IRON, 0.015, 7, 3)
    pipe([(0.55, y0 + 0.04, bottom + 0.03), (0.56, y0 + 0.02, bottom - 0.25), (0.55, y0 + 0.03, bottom - 0.45)], 0.006, "MAT_RvRope", 0.05, 6, 3)
    # Rètol pintat al costat llis i a la visera.
    from res_furgonetes import _plane
    b.trees = [_plane(-hw)]
    ym = (y0 + y1) / 2
    box((0.008, 2.75, 0.10), (-hw - 0.001, ym, 1.36), accent, 0.0)
    lettering(b, word, "L", ym, 1.92, 0.46, accent, 0.002)
    lettering(b, second, "L", ym, 1.56, 0.20, accent, 0.002)
    # Càrrega: mobles embalats i cartons.
    f = z0 + t + 0.008
    box((2 * hw - 0.10, y1 - y0 - 0.12, 0.012), (0, ym, f - 0.003), PINE, 0.0)
    if door > 0.2:
        carton((0.60, 0.50, 0.50), (-0.62, -2.10, f + 0.004), 0.05, seed=1)
        carton((0.50, 0.42, 0.40), (-0.60, -2.08, f + 0.51), -0.1, seed=2)
        carton((0.55, 0.45, 0.45), (0.05, -1.95, f + 0.004), 0.12, seed=3)
        with group((0.66, -1.80, f + 0.62), (0, 0, 0.08)):
            cushion((0.42, 0.78, 1.22), (0, 0, 0), "MAT_FnBlanketWard", 0.0, r=0.05, wrinkle=0.012, n=8, seed=5)
            for z in (-0.3, 0.3):
                pipe([(-0.22, -0.40, z), (0.22, -0.40, z), (0.22, 0.40, z), (-0.22, 0.40, z), (-0.22, -0.39, z)], 0.007, "MAT_RvRope", 0.04, 6, 2)


ASSETS = made({
    "RV_PickupOld": (pickup, "Pick-up dels seixanta amb la caixa buida", "terra", ["carrer", "camp", "carretera", "vehicle"]),
    "RV_PickupLoaded": (pickup_loaded, "Pick-up amb la portella abatuda, bidons, sacs, roda i taulons", "terra", ["camp", "carretera", "vàndals", "botí", "vehicle"]),
    "RV_TruckWoodBed": (farm_truck, "Camioneta dels cinquanta amb caixa de fusta i baranes", "terra", ["camp", "mercat", "poble", "vehicle"]),
    "RV_TruckHay": (farm_loaded, "Camioneta de caixa de fusta carregada de bales de palla", "terra", ["camp", "ramaderia", "vehicle"]),
    "RV_TruckBox": (box_truck, "Camió petit de mudances amb la persiana mig oberta", "terra", ["carrer", "poble", "fàbrica", "botí", "vehicle"]),
})
