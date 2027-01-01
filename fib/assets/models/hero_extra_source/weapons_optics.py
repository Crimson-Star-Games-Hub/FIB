"""Mires òptiques que es collen a sobre de qualsevol arma (`WeaponOptics`).

Totes es couen juntes a `HE_Mires` i surten com una peça per mira. Cada una té la
base de la brida a Z = 0, el centre a Y = 0, l'ull cap a -Y i l'eix òptic a X = 0.
L'alçada de l'eix de cada mira ha de coincidir amb `axis` a `WeaponOptics.OPTICS`.
"""
import math

import weapon_lib as W
from weapon_lib import box, cut, hexbolt, lathe, orient, prism, rect, screw, text, tube

# Separació entre mires mentre es couen: així cap no fa ombra a una altra.
SPREAD = 0.25
AXIS = {"PuntVermell": 0.0340, "Telescopica": 0.0420, "Variable": 0.0460, "Nocturna": 0.0480, "Termica": 0.0460}


def _tube(profile, mat, z, segs=48):
    return lathe("tub", profile, mat, (0, 0, z), segs=segs)


def _clamp(y, length, mat="parkerized", half=0.0125):
    """Brida que abraça el rail, amb el cargol travesser a la dreta."""
    base = prism("brida", [(-half, 0.0), (-half * 0.80, -0.0050, 0.001), (half * 0.80, -0.0050, 0.001), (half, 0.0),
                           (half, 0.0070, 0.0015), (-half, 0.0070, 0.0015)], "y", y - length / 2, y + length / 2, mat, bevel=0.0007)
    hexbolt((half, y, 0.0020), (1, 0, 0), 0.0045, 0.0042, "steel_dark", spin=14, washer="steel")
    return base


def _mount(y, z, r, mat="parkerized"):
    """Anella partida que aguanta el tub, amb la brida a sota."""
    _clamp(y, 0.0190, mat)
    post = prism("peu", [(-0.0085, 0.0050), (0.0085, 0.0050), (0.0100, z - r * 0.35, 0.002), (-0.0100, z - r * 0.35, 0.002)],
                 "y", y - 0.0075, y + 0.0075, mat, bevel=0.0010)
    cut(post, lathe("forat", [(0, y - 0.03), (r - 0.0002, y - 0.03), (r - 0.0002, y + 0.03), (0, y + 0.03)], mat, (0, 0, z), segs=48))
    lathe("anella", [(r - 0.0004, y - 0.0080), (r + 0.0026, y - 0.0080), (r + 0.0031, y - 0.0072), (r + 0.0031, y + 0.0072),
                     (r + 0.0026, y + 0.0080), (r - 0.0004, y + 0.0080)], mat, (0, 0, z), segs=48)
    for sx in (-1, 1):
        box("orella", (0.0062, 0.0150, 0.0090), (sx * (r + 0.0034), y, z), mat, bevel=0.0010)
        for dy in (-0.0042, 0.0042):
            screw((sx * (r + 0.0040), y + dy, z + 0.0045), (0, 0, 1), 0.0019, "steel", spin=25 + 90 * dy / 0.0042)


def _turret(y, z, normal, r, off, h=0.0125, mat="steel_dark"):
    """Torreta de correcció amb la corona estriada."""
    loc = (normal[0] * off, y, z + normal[2] * off)
    orient(lathe("base", [(0, -0.003), (r * 1.14, -0.003), (r * 1.14, 0.0022), (r * 1.04, 0.0030), (0, 0.0030)], mat, axis="z",
                 segs=36), loc, normal)
    cap = lathe("torreta", [(0, 0), (r * 0.90, 0), (r * 0.90, 0.0035), (r, 0.0042), (r, h - 0.0012), (r - 0.0012, h), (0, h)],
                mat, axis="z", segs=48)
    cut(cap, *[box("estria", (0.0012, 0.0012, h), (math.cos(a) * r, math.sin(a) * r, h * 0.72), mat, rot=(0, 0, math.degrees(a)))
               for a in (math.tau * k / 20 for k in range(20))])
    orient(cap, loc, normal)


def _lens(y, z, r, way, bulge=0.0026):
    """Vidre una mica bombat, encastat a la boca del tub. `way`: +1 davant, -1 ull."""
    orient(lathe("vidre", [(0, -0.0015), (r, -0.0015), (r, 0), (r * 0.66, bulge * 0.66), (r * 0.30, bulge * 0.95), (0, bulge)],
                 "glass", axis="z", segs=40), (0, y, z), (0, way, 0))


def _eyecup(y, z, r, length=0.0230):
    """Ullera de goma, amb plecs i la boca oberta."""
    prof = [(r - 0.0030, y + 0.0060), (r + 0.0006, y + 0.0060)]
    for k in range(4):
        a = y + 0.0030 - k * length * 0.19
        prof += [(r + 0.0018 + k * 0.0004, a), (r + 0.0004 + k * 0.0004, a - length * 0.09)]
    prof += [(r + 0.0034, y - length + 0.0015), (r + 0.0030, y - length), (r + 0.0014, y - length),
             (r - 0.0014, y - length * 0.45), (r - 0.0030, y - length * 0.30)]
    return lathe("ullera", prof, "rubber", (0, 0, z), segs=48)


def punt_vermell():
    """Visor obert: caixa baixa amb l'electrònica i un marc que deixa veure a través."""
    _clamp(0, 0.0560)
    body = prism("caixa", rect(-0.0165, 0.0165, 0.0060, 0.0172, 0.0025), "y", -0.0370, 0.0340, "parkerized", bevel=0.0010)
    cut(body, *[box("canal", (0.0016, 0.0400, 0.0016), (sx * 0.0165, 0.0020, 0.0115), "parkerized") for sx in (-1, 1)])
    hood = prism("marc", [(-0.0190, 0.0150, 0.001), (0.0190, 0.0150, 0.001), (0.0190, 0.0440, 0.006), (0.0130, 0.0520, 0.006),
                          (-0.0130, 0.0520, 0.006), (-0.0190, 0.0440, 0.006)], "y", -0.0060, 0.0300, "parkerized", bevel=0.0009, seg=7)
    cut(hood, prism("finestra", [(-0.0158, 0.0178, 0.002), (0.0158, 0.0178, 0.002), (0.0158, 0.0430, 0.005), (0.0114, 0.0490, 0.005),
                                 (-0.0114, 0.0490, 0.005), (-0.0158, 0.0430, 0.005)], "y", -0.05, 0.05, "parkerized", seg=7),
        *[box("alleuger", (0.05, 0.0130, 0.0090), (0, 0.0130, 0.0330), "parkerized")])
    # Dos botons de goma cap a l'ull i la tapa de la pila a l'esquerra.
    for sx, sign in ((-1, "-"), (1, "+")):
        box("boto", (0.0100, 0.0030, 0.0056), (sx * 0.0078, -0.0372, 0.0118), "rubber", bevel=0.0012)
    orient(lathe("pila", [(0, -0.002), (0.0052, -0.002), (0.0052, 0.0030), (0.0044, 0.0038), (0, 0.0034)], "steel_dark",
                 axis="z", segs=32), (-0.0165, -0.0230, 0.0115), (-1, 0, 0))
    orient(lathe("led", [(0, -0.002), (0.0022, -0.002), (0.0022, 0.0006), (0, 0.0012)], "glass", axis="z", segs=20),
           (0, -0.0200, 0.0172), (0, 0.6, 1))
    text("P. ROJO", 0.0042, (0.01655, 0.0220, 0.0080), (90, 90, 0), "steel")


def telescopica():
    """Quatre augments: tub d'una polzada refet amb peces d'altres mires."""
    z = AXIS["Telescopica"]
    _tube([(0.0125, -0.0960), (0.0168, -0.0960), (0.0176, -0.0945), (0.0176, -0.0640), (0.0127, -0.0520), (0.0127, 0.0560),
           (0.0178, 0.0760), (0.0178, 0.1060), (0.0170, 0.1068), (0.0158, 0.1068), (0.0156, 0.0940), (0, 0.0940),
           (0, -0.0900), (0.0140, -0.0900)], "blued_dark", z)
    _tube([(0.0120, -0.0630), (0.0184, -0.0630), (0.0184, -0.0560), (0.0120, -0.0560)], "steel_dark", z)
    _lens(0.0945, z, 0.0157, 1)
    _lens(-0.0905, z, 0.0142, -1)
    _eyecup(-0.0950, z, 0.0176, 0.0180)
    _tube([(0, -0.0120), (0.0150, -0.0120), (0.0156, -0.0112), (0.0156, 0.0112), (0.0150, 0.0120), (0, 0.0120)], "blued_dark", z)
    _turret(0, z, (0, 0, 1), 0.0085, 0.0148)
    _turret(0, z, (1, 0, 0), 0.0085, 0.0148)
    _mount(-0.0360, z, 0.0127)
    _mount(0.0360, z, 0.0127)
    text("4x28", 0.0066, (0, 0.0900, z + 0.0177), (0, 0, 90), "steel")


def variable():
    """Augment variable: campana grossa, anell de zoom amb palanca i parasol."""
    z = AXIS["Variable"]
    _tube([(0.0150, -0.1120), (0.0196, -0.1120), (0.0206, -0.1100), (0.0206, -0.0780), (0.0186, -0.0760), (0, -0.0760),
           (0, -0.1060), (0.0168, -0.1060)], "parkerized", z)
    zoom = lathe("zoom", [(0.0140, -0.0765), (0.0198, -0.0765), (0.0204, -0.0755), (0.0204, -0.0575), (0.0190, -0.0560),
                          (0.0140, -0.0560)], "rubber", (0, 0, z), segs=60)
    cut(zoom, *[box("estria", (0.0016, 0.0150, 0.0016), (math.cos(a) * 0.0206, -0.0660, z + math.sin(a) * 0.0206), "rubber",
                    rot=(0, -math.degrees(a), 0)) for a in (math.tau * k / 26 for k in range(26))])
    orient(lathe("palanca", [(0, -0.002), (0.0036, -0.002), (0.0030, 0.0080), (0.0036, 0.0105), (0.0026, 0.0120), (0, 0.0120)],
                 "steel_dark", axis="z", segs=24), (-0.0190, -0.0660, z + 0.0062), (-1, 0, 0.33))
    _tube([(0, -0.0570), (0.0172, -0.0570), (0.0152, -0.0470), (0.0152, 0.0480), (0.0235, 0.0800), (0.0242, 0.0830),
           (0.0242, 0.1120), (0, 0.1120)], "parkerized", z)
    _tube([(0.0222, 0.1090), (0.0248, 0.1090), (0.0250, 0.1100), (0.0250, 0.1440), (0.0242, 0.1448), (0.0228, 0.1448),
           (0.0222, 0.1430), (0.0222, 0.1095)], "parkerized", z)
    for y in (0.1075, 0.1120):
        _tube([(0.0230, y - 0.0010), (0.0256, y - 0.0010), (0.0256, y + 0.0010), (0.0230, y + 0.0010)], "steel_dark", z)
    _lens(0.1105, z, 0.0224, 1, 0.0042)
    _lens(-0.1065, z, 0.0170, -1)
    _eyecup(-0.1110, z, 0.0206, 0.0200)
    _tube([(0, -0.0150), (0.0184, -0.0150), (0.0192, -0.0138), (0.0192, 0.0138), (0.0184, 0.0150), (0, 0.0150)], "parkerized", z)
    for n in ((0, 0, 1), (1, 0, 0), (-1, 0, 0)):
        _turret(0, z, n, 0.0112 if n[0] >= 0 else 0.0125, 0.0182, 0.0170 if n[0] >= 0 else 0.0100)
    _mount(-0.0330, z, 0.0152)
    _mount(0.0330, z, 0.0152)
    for k, mark in enumerate(("3", "6", "12")):
        a = math.radians(90 - (k - 1) * 30)
        text(mark, 0.0050, (math.cos(a) * 0.0207, -0.0860, z + math.sin(a) * 0.0207), (0, 90 - math.degrees(a), 0), "steel")
    text("3-12x44", 0.0070, (0, 0.0960, z + 0.0243), (0, 0, 90), "steel")


def nocturna():
    """Intensificador de llum: cos gruixut, il·luminador infraroig i caixa de piles."""
    z = AXIS["Nocturna"]
    _tube([(0.0160, -0.0960), (0.0215, -0.0960), (0.0225, -0.0945), (0.0225, -0.0560), (0.0262, -0.0480), (0.0270, -0.0460),
           (0.0270, 0.0240), (0.0262, 0.0260), (0.0232, 0.0330), (0.0232, 0.0420), (0.0285, 0.0500), (0.0292, 0.0520),
           (0.0292, 0.0960), (0.0282, 0.0970), (0.0262, 0.0970), (0.0256, 0.0840), (0, 0.0840), (0, -0.0900), (0.0185, -0.0900)],
          "paint_green", z, segs=56)
    for y in (-0.0420, -0.0300, -0.0180, 0.0100, 0.0200):
        _tube([(0.0255, y - 0.0016), (0.0284, y - 0.0016), (0.0288, y), (0.0284, y + 0.0016), (0.0255, y + 0.0016)], "paint_green", z)
    focus = lathe("enfoc", [(0.0250, 0.0600), (0.0306, 0.0600), (0.0312, 0.0612), (0.0312, 0.0800), (0.0306, 0.0812), (0.0250, 0.0812)],
                  "rubber", (0, 0, z), segs=60)
    cut(focus, *[box("estria", (0.0018, 0.0160, 0.0022), (math.cos(a) * 0.0314, 0.0706, z + math.sin(a) * 0.0314), "rubber",
                     rot=(0, -math.degrees(a), 0)) for a in (math.tau * k / 28 for k in range(28))])
    _lens(0.0845, z, 0.0258, 1, 0.0050)
    _lens(-0.0905, z, 0.0187, -1)
    _eyecup(-0.0945, z, 0.0225, 0.0300)
    # Il·luminador infraroig, a la dreta i una mica amunt.
    zi, xi = z + 0.0200, 0.0330
    lathe("infraroig", [(0, -0.0150), (0.0085, -0.0150), (0.0095, -0.0140), (0.0095, 0.0420), (0.0112, 0.0450), (0.0112, 0.0600),
                        (0.0104, 0.0606), (0.0094, 0.0606), (0.0090, 0.0540), (0, 0.0540)], "parkerized", (xi, 0, zi), segs=40)
    orient(lathe("vidre", [(0, -0.001), (0.0092, -0.001), (0.0092, 0), (0.0050, 0.0018), (0, 0.0024)], "glass", axis="z", segs=32),
           (xi, 0.0543, zi), (0, 1, 0))
    for y in (-0.0060, 0.0240):
        box("suport", (0.0180, 0.0090, 0.0080), (0.0225, y, zi - 0.0040), "parkerized", bevel=0.0012, rot=(0, -28, 0))
    # Caixa de piles a l'esquerra, amb la tapa de rosca i el commutador.
    prism("piles", rect(-0.0400, -0.0220, z - 0.0100, z + 0.0100, 0.0040), "y", -0.0380, 0.0220, "paint_green", bevel=0.0014)
    orient(lathe("tapa", [(0, -0.002), (0.0080, -0.002), (0.0080, 0.0050), (0.0070, 0.0060), (0, 0.0060)], "steel_dark", axis="z",
                 segs=32), (-0.0310, 0.0220, z), (0, 1, 0))
    _turret(-0.0080, z, (0, 0, 1), 0.0095, 0.0258, 0.0090)
    tube("cable", W.spline([(0.0330, -0.0140, zi), (0.0330, -0.0240, zi - 0.0010), (0.0280, -0.0340, zi - 0.0050), (0.0235, -0.0360, z + 0.0100)], 7),
         0.0018, "rubber", segs=10)
    prism("sella", [(-0.0110, 0.0050), (0.0110, 0.0050), (0.0140, z - 0.0220, 0.002), (-0.0140, z - 0.0220, 0.002)], "y", -0.0400, 0.0200,
          "parkerized", bevel=0.0012)
    _clamp(-0.0280, 0.0220)
    _clamp(0.0080, 0.0220)
    for y in (-0.0300, 0.0100):
        screw((-0.0400, y, z), (-1, 0, 0), 0.0024, "steel", spin=y * 900)
    text("VISION NOCTURNA", 0.0056, (-0.0401, -0.0100, z + 0.0055), (90, -90, 0), "steel")


def termica():
    """Càmera tèrmica: caixa de polímer, òptica de germani i teclat de goma."""
    z = AXIS["Termica"]
    body = prism("caixa", [(-0.0270, z - 0.0230, 0.004), (0.0270, z - 0.0230, 0.004), (0.0310, z - 0.0080, 0.004), (0.0310, z + 0.0160, 0.006),
                           (0.0220, z + 0.0270, 0.006), (-0.0220, z + 0.0270, 0.006), (-0.0310, z + 0.0160, 0.006), (-0.0310, z - 0.0080, 0.004)],
                 "y", -0.0560, 0.0520, "polymer", bevel=0.0022, segs=3, seg=6)
    cut(body, *[box("aleta", (0.0120, 0.0022, 0.0200), (sx * 0.0330, 0.0060 + k * 0.0055, z + 0.0040), "polymer") for sx in (-1, 1) for k in range(7)],
        box("panell", (0.0300, 0.0420, 0.0030), (0, -0.0220, z + 0.0275), "polymer"))
    _tube([(0, 0.0500), (0.0262, 0.0500), (0.0262, 0.0560), (0.0290, 0.0590), (0.0290, 0.0860), (0.0280, 0.0872), (0.0254, 0.0872),
           (0.0250, 0.0740), (0, 0.0740)], "parkerized", z + 0.0010, segs=56)
    focus = lathe("enfoc", [(0.0270, 0.0620), (0.0304, 0.0620), (0.0308, 0.0630), (0.0308, 0.0770), (0.0304, 0.0780), (0.0270, 0.0780)],
                  "rubber", (0, 0, z + 0.0010), segs=60)
    cut(focus, *[box("estria", (0.0016, 0.0120, 0.0024), (math.cos(a) * 0.0310, 0.0700, z + 0.0010 + math.sin(a) * 0.0310), "rubber",
                     rot=(0, -math.degrees(a), 0)) for a in (math.tau * k / 24 for k in range(24))])
    _lens(0.0745, z + 0.0010, 0.0252, 1, 0.0060)
    _tube([(0, -0.0540), (0.0200, -0.0540), (0.0200, -0.0800), (0.0190, -0.0810), (0.0160, -0.0810), (0.0156, -0.0760), (0, -0.0760)],
          "parkerized", z)
    _lens(-0.0765, z, 0.0158, -1)
    _eyecup(-0.0790, z, 0.0200, 0.0280)
    for k in range(3):
        box("tecla", (0.0180, 0.0078, 0.0030), (0, -0.0350 + k * 0.0125, z + 0.0268), "rubber", bevel=0.0012)
    orient(lathe("pila", [(0, -0.003), (0.0088, -0.003), (0.0088, 0.0060), (0.0078, 0.0072), (0, 0.0072)], "steel_dark", axis="z", segs=36),
           (-0.0300, -0.0380, z + 0.0030), (-1, 0, 0))
    for sx in (-1, 1):
        for y in (-0.0500, 0.0460):
            screw((sx * 0.0200, y, z + 0.0272), (0, 0, 1), 0.0022, "steel", spin=y * 1400)
    prism("sella", [(-0.0120, 0.0050), (0.0120, 0.0050), (0.0170, z - 0.0215, 0.002), (-0.0170, z - 0.0215, 0.002)], "y", -0.0360, 0.0360,
          "parkerized", bevel=0.0012)
    _clamp(-0.0220, 0.0220)
    _clamp(0.0220, 0.0220)
    text("TERMICA  38 Hz", 0.0058, (0.03105, -0.0250, z + 0.0060), (90, 90, 0), "steel")


OPTICS = {"PuntVermell": punt_vermell, "Telescopica": telescopica, "Variable": variable, "Nocturna": nocturna, "Termica": termica}


def _offset(name):
    return (list(OPTICS).index(name) - 2) * SPREAD


def optics():
    """Totes les mires, separades, cada una marcada com a peça."""
    from mathutils import Matrix
    for name, build in OPTICS.items():
        before = len(W.PARTS)
        build()
        for obj in W.PARTS[before:]:
            obj["piece"] = name
            obj.data.transform(Matrix.Translation((_offset(name), 0, 0)))


def recenter(parts):
    """Torna cada mira a l'origen un cop cuita."""
    from mathutils import Matrix
    for part in parts:
        part.data.transform(Matrix.Translation((-_offset(part.name), 0, 0)))
