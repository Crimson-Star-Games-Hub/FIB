"""Genera les armes del joc amb UV i textures PBR pròpies.

Aquí hi ha les set armes originals; les basades en armes reals són a
`weapons_pistols.py`, `weapons_rifles.py` i `weapons_blades.py`.

Ús (Blender 5.x, sense finestra):
  blender -b --factory-startup --python build_weapons.py -- <arma|all> [opcions]

  --preview=DIR   només desa renders de revisió (sense coure ni exportar)
  --size=2048     mida de les textures cuites
  --split=1       separa les peces mòbils d'un GLB ja cuit, sense tornar a coure

Sortides, relatives a aquest fitxer:
  ../hero_extra/HE_*.glb                    malla amb un sol material
  ../hero_extra/weapon_textures/HE_*.webp   albedo, normal, ORM i emissió

Contracte d'orientació de `HeroWeaponLibrary`: les armes de foc apunten a
Blender +Y (Godot -Z), les cos a cos creixen a +Z (Godot +Y) i l'empunyadura és
a l'origen.
"""
import math
import os
import sys

import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import weapon_lib as W
import weapon_magazines as M
import weapons_blades
import weapons_optics
import weapons_pistols
import weapons_rifles
from weapon_lib import (
    prism, box, rect, ngon, lathe, tube, spline, Loft, cylinder_loft, helix, ring, screw,
    hexbolt, weld, text, cut, place, mirror_x, orient, superellipse,
)

OUT = os.path.normpath(os.path.join(HERE, "..", "hero_extra"))
TEXTURES = os.path.join(OUT, "weapon_textures")


# =============================================================================
#  Pistola de Plom: pistola de servei pavonada amb cues de llautó i noguera
# =============================================================================

def pistola_plom():
    # Corredora: costats plans, llom arrodonit i un graó art decó a cada costat.
    slide = prism("slide", [
        (-0.0120, 0.0305), (0.0120, 0.0305), (0.0120, 0.0560, 0.002), (0.0088, 0.0600, 0.002),
        (0.0060, 0.0665, 0.004), (-0.0060, 0.0665, 0.004), (-0.0088, 0.0600, 0.002),
        (-0.0120, 0.0560, 0.002)], "y", -0.034, 0.158, "blued", bevel=0.0007)
    cutters = [box("port", (0.020, 0.036, 0.022), (0.0095, 0.071, 0.0630), "blued")]
    for sx in (-1, 1):
        for k in range(9):
            cutters.append(box("serr", (0.0022, 0.0017, 0.034), (sx * 0.0121, -0.0275 + k * 0.0034, 0.046),
                               "blued", rot=(-12, 0, 0)))
        for k in range(5):
            cutters.append(box("serrf", (0.0018, 0.0015, 0.030), (sx * 0.0121, 0.124 + k * 0.0034, 0.044),
                               "blued", rot=(-12, 0, 0)))
        # Canal on va encastat el filet de llautó.
        cutters.append(box("inlay", (0.0012, 0.112, 0.0016), (sx * 0.0120, 0.062, 0.0355), "blued"))
        # Morro rebaixat.
        cutters.append(place(box("nose", (0.006, 0.030, 0.05), (0, 0, 0), "blued"),
                             (sx * 0.0152, 0.156, 0.048), (0, 0, sx * 14)))
    cut(slide, *cutters)
    for sx in (-1, 1):
        box("filet", (0.0010, 0.1112, 0.0010), (sx * 0.0117, 0.062, 0.0355), "brass")
    # Canó amb recambra visible per la finestra d'expulsió i ànima foradada.
    box("hood", (0.0150, 0.0335, 0.0085), (0.0005, 0.0705, 0.0555), "steel", bevel=0.0012)
    lathe("barrel", [(0, 0.10), (0.0072, 0.10), (0.0072, 0.1622), (0.0064, 0.1632), (0.0050, 0.1632),
                     (0.0046, 0.1620), (0.0046, 0.125), (0, 0.125)], "steel", (0, 0, 0.0500))
    lathe("bushing", [(0, 0.150), (0.0098, 0.150), (0.0098, 0.1588), (0.0088, 0.1600), (0, 0.1600)],
          "blued_dark", (0, 0, 0.0500))
    lathe("plug", [(0, 0.150), (0.0050, 0.150), (0.0050, 0.1584), (0.0042, 0.1592), (0.0022, 0.1592),
                   (0.0020, 0.157), (0, 0.157)], "steel_dark", (0, 0, 0.0362), segs=24)
    box("extractor", (0.0012, 0.036, 0.0030), (0.0120, 0.032, 0.0545), "steel_dark", bevel=0.0004)

    # Armadura en una sola peça: guardapols, guardamà, puny i cua de castor.
    frame = prism("frame", [
        (0.1500, 0.0312), (0.1500, 0.0225, 0.003), (0.1430, 0.0165, 0.004), (0.0890, 0.0130, 0.004),
        (0.0855, -0.0120, 0.012), (0.0560, -0.0245, 0.012), (0.0290, -0.0205, 0.007),
        (0.0165, -0.0150, 0.004), (-0.0080, -0.0980, 0.002), (-0.0530, -0.0935, 0.003),
        (-0.0400, -0.0400, 0.030), (-0.0330, -0.0020, 0.012), (-0.0560, 0.0150, 0.004),
        (-0.0600, 0.0215, 0.002), (-0.0450, 0.0300, 0.006), (-0.0330, 0.0312)],
        "x", -0.0100, 0.0100, "blued_dark", bevel=0.0016, segs=3, seg=7)
    hole = prism("guard", [
        (0.0815, 0.0085, 0.004), (0.0800, -0.0095, 0.009), (0.0550, -0.0195, 0.010),
        (0.0300, -0.0150, 0.006), (0.0225, 0.0085, 0.004)], "x", -0.03, 0.03, "blued_dark")
    cut(frame, hole)
    box("rail", (0.0225, 0.176, 0.0050), (0, 0.060, 0.0295), "blued_dark", bevel=0.0006)
    for k in range(8):  # estries del front del puny
        t = k / 7.0
        box("strap", (0.0125, 0.0014, 0.0016), (0, 0.0075 - 0.0148 * t, -0.040 - 0.0500 * t),
            "blued_dark", bevel=0.0004, rot=(-16, 0, 0))

    # Gallet corbat i alleugerit.
    trig = prism("trigger", [
        (0.0390, 0.0110), (0.0480, 0.0110), (0.0500, 0.0000, 0.008), (0.0530, -0.0130, 0.0015),
        (0.0495, -0.0140, 0.0015), (0.0440, -0.0040, 0.010)], "x", -0.0036, 0.0036, "steel", bevel=0.0009)
    cut(trig, prism("th", ngon(16, 0.0017, center=(0.0460, 0.0035)), "x", -0.01, 0.01, "steel"))
    # Martell de rodeta amb l'esperó estriat.
    ham = prism("hammer", [
        (-0.0300, 0.0290), (-0.0350, 0.0470, 0.004), (-0.0420, 0.0600, 0.003), (-0.0550, 0.0640, 0.002),
        (-0.0560, 0.0600, 0.0015), (-0.0480, 0.0530, 0.004), (-0.0430, 0.0420, 0.006),
        (-0.0400, 0.0290)], "x", -0.0040, 0.0040, "steel_dark", bevel=0.0008)
    cut(ham, prism("hh", ngon(20, 0.0026, center=(-0.0425, 0.0545)), "x", -0.02, 0.02, "steel_dark"),
        *[box("hs", (0.02, 0.0007, 0.0014), (0, -0.0500 - 0.0016 * k, 0.0632 + 0.0004 * k), "steel_dark",
              rot=(20, 0, 0)) for k in range(3)])

    # Galtes de noguera quadrillada amb medalló de llautó.
    outer = [(0.0135, -0.0120, 0.005), (-0.0095, -0.0915, 0.005), (-0.0478, -0.0880, 0.004),
             (-0.0355, -0.0400, 0.030), (-0.0275, -0.0060, 0.004), (-0.0150, -0.0020, 0.006)]
    inner = [(0.0085, -0.0190, 0.004), (-0.0110, -0.0855, 0.004), (-0.0435, -0.0825, 0.003),
             (-0.0315, -0.0400, 0.030), (-0.0240, -0.0120, 0.004)]
    for sx in (-1, 1):
        lo, hi = sorted((sx * 0.0085, sx * 0.0146))
        prism("panel", outer, "x", lo, hi, "walnut", bevel=0.0026, segs=4, seg=6)
        lo, hi = sorted((sx * 0.0130, sx * 0.0158))
        prism("check", inner, "x", lo, hi, "walnut_checker", bevel=0.0011, segs=2, seg=5)
        n = (sx, 0, 0)
        orient(lathe("medal", [(0, -0.002), (0.0062, -0.002), (0.0062, 0.0007), (0.0055, 0.0011),
                               (0.0050, 0.0006), (0, 0.0006)], "brass", axis="z", segs=32),
               (sx * 0.0158, -0.0175, -0.0420), n)
        # Raig art decó de vuit puntes al medalló.
        star = []
        for k in range(16):
            r = 0.0043 if k % 2 == 0 else 0.0016
            star.append((r * math.cos(math.tau * k / 16), r * math.sin(math.tau * k / 16)))
        orient(prism("star", star, "z", -0.001, 0.0003, "blued_dark"), (sx * 0.0164, -0.0175, -0.0420), n)
        screw((sx * 0.0158, -0.0085, -0.0225), n, 0.0030, "steel", spin=35 * sx)
        screw((sx * 0.0158, -0.0268, -0.0765), n, 0.0030, "steel", spin=-20 * sx)

    # Carregador, retenidors, segur i passadors.
    prism("mag", [(-0.0060, -0.0965), (-0.0085, -0.1030, 0.002), (-0.0575, -0.0985, 0.002),
                  (-0.0545, -0.0920)], "x", -0.0088, 0.0088, "steel_dark", bevel=0.0010)
    prism("stop", [(0.0540, 0.0250, 0.002), (0.0540, 0.0330, 0.002), (0.0230, 0.0330, 0.002),
                   (0.0150, 0.0280, 0.002), (0.0150, 0.0240, 0.002), (0.0400, 0.0262, 0.004)],
          "x", -0.0142, -0.0098, "blued_dark", bevel=0.0006)
    for k in range(4):
        box("stopg", (0.0018, 0.0010, 0.0044), (-0.0145, 0.0165 + k * 0.0020, 0.0272), "steel_dark", bevel=0.0003)
    prism("safety", [(-0.0290, 0.0215, 0.002), (-0.0290, 0.0300, 0.002), (-0.0140, 0.0290, 0.002),
                     (-0.0040, 0.0265, 0.0015), (-0.0040, 0.0225, 0.0015), (-0.0180, 0.0210, 0.003)],
          "x", -0.0136, -0.0098, "blued_dark", bevel=0.0007)
    for y, z, r in ((0.0540, 0.0255, 0.0030), (-0.0240, 0.0250, 0.0024), (0.0380, 0.0140, 0.0018),
                    (-0.0330, 0.0120, 0.0018)):
        for sx in (-1, 1):
            orient(lathe("pin", [(0, -0.004), (r, -0.004), (r, 0.0005), (r * 0.7, 0.0009), (0, 0.0009)],
                         "steel", axis="z", segs=20), (sx * 0.0112 if z > 0.022 else sx * 0.0100, y, z), (sx, 0, 0))
    orient(lathe("magrel", [(0, -0.003), (0.0042, -0.003), (0.0042, 0.0016), (0.0034, 0.0022), (0, 0.0018)],
                 "steel_dark", axis="z", segs=24), (-0.0100, 0.0135, -0.0060), (-1, 0, 0))

    # Mires de cua d'oreneta amb punts de llautó.
    rear = prism("rear", [(-0.0085, 0.0650), (0.0085, 0.0650), (0.0070, 0.0725, 0.0008),
                          (-0.0070, 0.0725, 0.0008)], "y", -0.0270, -0.0160, "blued_dark", bevel=0.0005)
    cut(rear, box("notch", (0.0032, 0.03, 0.0052), (0, -0.0215, 0.0722), "blued_dark"))
    for sx in (-1, 1):
        orient(lathe("dot", [(0, -0.001), (0.0011, -0.001), (0.0011, 0.0002), (0, 0.0003)], "brass", axis="z",
                     segs=14), (sx * 0.0043, -0.0270, 0.0698), (0, -1, 0))
    prism("front", [(0.1360, 0.0655), (0.1405, 0.0722, 0.0008), (0.1445, 0.0722, 0.0008),
                    (0.1500, 0.0655)], "x", -0.0015, 0.0015, "blued_dark", bevel=0.0004)
    orient(lathe("dotf", [(0, -0.002), (0.0010, -0.002), (0.0010, 0.0004), (0, 0.0007)], "brass", axis="z",
                 segs=14), (0, 0.1396, 0.0704), (0, -1, 0.65))
    # Anella de fiador.
    tube("loop", spline([(-0.0045, -0.0500, -0.0905), (-0.0055, -0.0560, -0.0930), (0, -0.0610, -0.0945),
                         (0.0055, -0.0560, -0.0930), (0.0045, -0.0500, -0.0905)], 6), 0.0013, "steel_dark", segs=10)
    # Marques del fabricant i número de sèrie.
    text("PLOMO  9 mm", 0.0066, (-0.01195, 0.066, 0.0455), (90, -90, 0), "steel")
    text("Nº 0473", 0.0042, (0.01005, 0.112, 0.0225), (90, 90, 0), "steel")


# =============================================================================
#  Pistola cassolana: canonada, xapa soldada, molla i cinta
# =============================================================================

def pistola_casolana():
    z0 = 0.0430
    # Canó: canonada d'aigua amb rosca als extrems i ànima foradada.
    lathe("pipe", [(0, -0.030), (0.0118, -0.030), (0.0118, 0.1960), (0.0108, 0.1975), (0.0082, 0.1975),
                   (0.0078, 0.1960), (0.0078, 0.130), (0, 0.130)], "rusty_barrel", (0, 0, z0))
    helix("thread", (0, 0.1500, z0), (0, 0.1920, z0), 0.0116, 0.0009, 19, "steel_dark", steps=20, segs=5)
    # Maniguet hexagonal i femella de bloqueig.
    prism("coupling", ngon(6, 0.0182, math.pi / 6, (0, z0)), "y", 0.1180, 0.1480, "galvanized", bevel=0.0014)
    for y in (0.1180, 0.1480):
        lathe("collar", [(0, -0.0016), (0.0148, -0.0016), (0.0152, 0), (0.0148, 0.0016), (0, 0.0016)],
              "galvanized", (0, y, z0))
    prism("nut", ngon(6, 0.0170, 0.2, (0, z0)), "y", 0.1590, 0.1660, "rusty", bevel=0.0012)
    # Tap del darrere amb el percussor i la molla a la vista.
    lathe("cap", [(0, -0.0560), (0.0125, -0.0560), (0.0155, -0.0530), (0.0155, -0.0330), (0.0140, -0.0310),
                  (0, -0.0310)], "galvanized", (0, 0, z0))
    for k in range(18):
        a = math.tau * k / 18
        box("knurl", (0.0020, 0.0170, 0.0014), (math.cos(a) * 0.0154, -0.0435, z0 + math.sin(a) * 0.0154),
            "galvanized", bevel=0.0004, rot=(0, -math.degrees(a) + 90, 0))
    lathe("striker", [(0, -0.0860), (0.0062, -0.0860), (0.0070, -0.0845), (0.0070, -0.0800), (0.0032, -0.0785),
                      (0.0032, -0.0500), (0, -0.0500)], "steel", (0, 0, z0))
    helix("spring", (0, -0.0785, z0), (0, -0.0560, z0), 0.0052, 0.0009, 6, "steel", ends=0.8)

    # Caixa de mecanismes: xapa plegada, amb la ranura del forrellat i soldadures.
    body = prism("body", rect(-0.0175, 0.0175, 0.0175, 0.0615, 0.0045), "y", -0.0340, 0.0780, "steel_dark",
                 bevel=0.0009)
    cut(body, box("slot", (0.020, 0.0400, 0.0085), (0.0160, 0.0220, 0.0480), "steel_dark"),
        box("slot2", (0.020, 0.0090, 0.0170), (0.0160, 0.0065, 0.0520), "steel_dark"))
    lathe("bolt", [(0, 0.000), (0.0090, 0.000), (0.0090, 0.0460), (0, 0.0460)], "steel", (0.0052, 0, 0.0475))
    tube("handle", spline([(0.008, 0.0290, 0.048), (0.024, 0.0285, 0.0465), (0.0310, 0.0260, 0.0420)], 6),
         0.0031, "steel", segs=14)
    lathe("knob", [(0, -0.0068), (0.0040, -0.0060), (0.0068, -0.0020), (0.0068, 0.0020), (0.0040, 0.0060),
                   (0, 0.0068)], "brass", (0.0335, 0.0252, 0.0400), axis="z", segs=24)
    for sx in (-1, 1):
        weld([(sx * 0.0168, -0.0300, 0.0605), (sx * 0.0172, 0.0745, 0.0605)], 0.0021)
    weld([(0.0125 * math.cos(a), 0.0785, z0 + 0.0125 * math.sin(a)) for a in
          [math.tau * k / 24 for k in range(25)]], 0.0026)
    # Pedaç de xapa cargolat de qualsevol manera.
    place(box("patch", (0.0018, 0.0440, 0.0230), (0, 0, 0), "rusty", bevel=0.0005),
          (-0.0181, 0.0370, 0.0410), (7, 0, 0))
    for y, z, s in ((0.0200, 0.0330, 10), (0.0540, 0.0360, 70), (0.0195, 0.0480, -35), (0.0530, 0.0505, 25)):
        screw((-0.0190, y, z), (-1, 0, 0), 0.0029, "brass" if s == 70 else "steel", spin=s)
    text("NO TOCAR", 0.0056, (-0.01905, 0.0370, 0.0420), (97, -90, 0), "steel")
    for y, z in ((-0.0230, 0.0300), (0.0680, 0.0290)):
        hexbolt((0.0175, y, z), (1, 0, 0), 0.0048, 0.0034, "galvanized", spin=y * 900, washer="steel")

    # Puny: fusta desbastada, passamà d'acer i cinta de tela.
    grip = Loft([((0, -0.0080, 0.0230), 0.0140, 0.0215, 4.0), ((0, -0.0130, 0.0020), 0.0145, 0.0200, 3.4),
                 ((0, -0.0200, -0.0250), 0.0155, 0.0205, 3.0), ((0, -0.0280, -0.0560), 0.0160, 0.0215, 3.0),
                 ((0, -0.0360, -0.0860), 0.0165, 0.0235, 3.2)])
    grip.mesh("grip", "pine_rough", bevel=0.0016)
    grip.wrap("tape", "cloth_tape", 0.40, 0.90, 5.4, thick=0.0013, wobble=0.16)
    # Cap de cinta que penja.
    tube("tail", spline([grip.at(0.86, 3.6, 0.0008), (-0.0165, -0.0560, -0.0860), (-0.0185, -0.0600, -0.0990)], 6),
         0.0052, "cloth_tape", segs=8, flat=0.13)
    prism("tang", [(-0.0310, 0.0190), (-0.0360, -0.0050, 0.01), (-0.0445, -0.0350, 0.01), (-0.0470, -0.0345),
                   (-0.0390, -0.0040, 0.01), (-0.0345, 0.0210)], "x", -0.0070, 0.0070, "steel_dark", bevel=0.0005)
    screw((0, -0.0405, -0.0130), (0, -1, 0.25), 0.0030, "steel", spin=15)
    for sx in (-1, 1):
        hexbolt((sx * 0.0143, -0.0125, 0.0070), (sx, 0, 0), 0.0052, 0.0036, "steel", spin=12 * sx, washer="galvanized")

    # Guardamà de passamà doblegat i gallet fet d'un clau.
    tube("guard", spline([(0, 0.0640, 0.0190), (0, 0.0655, 0.0020), (0, 0.0590, -0.0150), (0, 0.0400, -0.0215),
                          (0, 0.0200, -0.0205), (0, 0.0020, -0.0165)], 7), 0.0062, "steel_dark", segs=10,
         flat=0.22)
    tube("trigger", spline([(0, 0.0300, 0.0220), (0, 0.0330, 0.0060), (0, 0.0330, -0.0040), (0, 0.0395, -0.0125)],
                           6), 0.0026, "steel", segs=12)
    helix("tspring", (0, 0.0330, 0.0030), (0, 0.0585, 0.0070), 0.0026, 0.0006, 9, "steel", steps=14, segs=6, ends=0.5)

    # Brides de mànega amb el seu cargol sense fi.
    for y, spin in ((0.0935, 40), (0.1085, 200)):
        lathe("clamp", [(0.0112, -0.0042), (0.0127, -0.0042), (0.0127, 0.0042), (0.0112, 0.0042)], "steel",
              (0, y, z0), segs=32)
        a = math.radians(spin)
        c = Vector((math.cos(a) * 0.0152, y, z0 + math.sin(a) * 0.0152))
        t = Vector((-math.sin(a), 0, math.cos(a)))
        orient(prism("wormbox", rect(-0.0034, 0.0034, -0.0052, 0.0052, 0.001), "z", -0.0055, 0.0055, "steel",
                     bevel=0.0007), c, t)
        orient(lathe("worm", [(0, -0.0088), (0.0024, -0.0088), (0.0024, 0.0086), (0.0036, 0.0086),
                              (0.0036, 0.0118), (0, 0.0118)], "steel", axis="z", segs=16), c, t)
    # Filferro de coure recargolat.
    helix("wire", (0, 0.1680, z0), (0, 0.1790, z0), 0.0126, 0.0010, 5.5, "copper", steps=26, segs=8)
    tube("twist", spline([(0.0110, 0.1735, z0 + 0.0060), (0.0165, 0.1745, z0 + 0.0085),
                          (0.0190, 0.1770, z0 + 0.0060)], 6), 0.0014, "copper", segs=8)
    # Mires: una femella soldada i un clau.
    n = prism("rearnut", ngon(6, 0.0062, 0), "y", -0.0030, 0.0030, "galvanized", bevel=0.0006)
    cut(n, prism("nh", ngon(20, 0.0034), "y", -0.02, 0.02, "galvanized"))
    place(n, (0, -0.0180, 0.0660))
    weld([(-0.0050, -0.0180, 0.0612), (0.0050, -0.0180, 0.0612)], 0.0018)
    place(lathe("nail", [(0, 0), (0.0013, 0), (0.0013, 0.0110), (0.0030, 0.0114), (0.0030, 0.0124), (0, 0.0124)],
                "steel", axis="z", segs=16), (0, 0.1840, z0 + 0.0110), (6, 0, 0))
    weld([(-0.0030, 0.1840, z0 + 0.0118), (0.0030, 0.1840, z0 + 0.0118)], 0.0016)


# =============================================================================
#  Escopeta retallada: dos canons, martells vistos i puny serrat
# =============================================================================

def escopeta_rovell():
    zb, xb = 0.0480, 0.0158
    for sx in (-1, 1):
        # La recambra és oberta per darrere: es veu quan els canons basculen.
        lathe("barrel", [(0, 0.110), (0.0104, 0.110), (0.0104, 0.032), (0.0114, 0.030), (0.0172, 0.030), (0.0168, 0.085), (0.0150, 0.170), (0.0143, 0.4400),
                         (0.0140, 0.4412), (0.0117, 0.4408), (0.0114, 0.4395), (0.0114, 0.330), (0, 0.330)],
              "rusty_barrel", (sx * xb, 0, zb), segs=36)
    # Banda superior estriada, banda inferior i punt de mira.
    prism("rib", [(-0.0052, zb + 0.0060), (0.0052, zb + 0.0060), (0.0040, zb + 0.0166, 0.0006),
                  (-0.0040, zb + 0.0166, 0.0006)], "y", 0.036, 0.4385, "rusty_barrel", bevel=0.0004)
    prism("rib2", rect(-0.0050, 0.0050, zb - 0.0130, zb - 0.0050, 0.001), "y", 0.036, 0.4380, "rusty_barrel")
    lathe("bead", [(0, -0.0010), (0.0016, -0.0010), (0.0016, 0.0010), (0.0027, 0.0018), (0.0030, 0.0036),
                   (0.0020, 0.0056), (0, 0.0062)], "brass", (0, 0.4300, zb + 0.0166), axis="z", segs=20)
    # Bàscula amb els costats abombats i les orelles darrere dels canons.
    rec = prism("receiver", [
        (0.0480, 0.0120, 0.003), (0.0480, 0.0420), (0.0320, 0.0600, 0.004), (0.0060, 0.0680, 0.006),
        (-0.0200, 0.0610, 0.010), (-0.0480, 0.0480, 0.006), (-0.0560, 0.0350, 0.006),
        (-0.0480, 0.0150, 0.008), (-0.0200, 0.0080, 0.006)], "x", -0.0262, 0.0262, "rusty",
        bevel=0.0040, segs=4, seg=6)
    cut(rec, *[box("line", (0.0014, 0.0900, 0.0012), (sx * 0.0264, 0.000, 0.0125), "rusty") for sx in (-1, 1)])
    for sx in (-1, 1):
        lathe("fence", [(0, 0.0060), (0.0120, 0.0090), (0.0172, 0.0180), (0.0180, 0.0320), (0.0174, 0.0375),
                        (0, 0.0375)], "rusty", (sx * xb, 0, zb), segs=32)
        # Platina amb sol naixent art decó en llautó.
        plate = [(0.0390, 0.0190, 0.004), (0.0400, 0.0400, 0.006), (0.0050, 0.0480, 0.012),
                 (-0.0300, 0.0420, 0.012), (-0.0420, 0.0290, 0.004), (-0.0250, 0.0175, 0.012)]
        lo, hi = sorted((sx * 0.0240, sx * 0.0276))
        prism("plate", plate, "x", lo, hi, "steel_dark", bevel=0.0009, seg=6)
        cy, cz = 0.0020, 0.0215
        for k in range(9):
            a = math.radians(14 + 19 * k)
            r0, r1 = 0.0062, (0.0215 if k % 2 == 0 else 0.0160)
            if k in (0, 8):
                r1 = 0.0240
            mid = (r0 + r1) * 0.5
            place(prism("ray", [(-(r1 - r0) / 2, -0.0004), ((r1 - r0) / 2, -0.0010), ((r1 - r0) / 2, 0.0010),
                                (-(r1 - r0) / 2, 0.0004)], "x", -0.0009, 0.0004, "brass"),
                  (0, 0, 0), (math.degrees(a), 0, 0)).data.transform(
                W.Matrix.Translation((sx * 0.0276, cy + math.cos(a) * mid, cz + math.sin(a) * mid)))
        half = [(cy + 0.0048 * math.cos(math.pi * k / 12), cz + 0.0048 * math.sin(math.pi * k / 12))
                for k in range(13)]
        lo, hi = sorted((sx * 0.0268, sx * 0.0281))
        prism("sun", half, "x", lo, hi, "brass", bevel=0.0003)
        for y, z, s in ((0.0330, 0.0245, 20), (-0.0330, 0.0310, -40)):
            screw((sx * 0.0276, y, z), (sx, 0, 0), 0.0027, "steel", spin=s * sx)
        # Martell exterior amb esperó estriat.
        ham = prism("hammer", [
            (-0.0190, 0.0470, 0.004), (-0.0060, 0.0470, 0.004), (-0.0050, 0.0590, 0.005), (0.0050, 0.0660, 0.003),
            (0.0050, 0.0740, 0.0015), (-0.0060, 0.0740, 0.004), (-0.0130, 0.0790, 0.006), (-0.0270, 0.0850, 0.002),
            (-0.0285, 0.0815, 0.0015), (-0.0190, 0.0710, 0.008), (-0.0165, 0.0600, 0.008)],
            "x", *sorted((sx * 0.0135, sx * 0.0212)), "steel_dark", bevel=0.0011, seg=6)
        cut(ham, *[box("hs", (0.03, 0.0008, 0.0016), (sx * 0.017, -0.0205 - 0.0019 * k, 0.0835 + 0.0007 * k),
                       "steel_dark", rot=(22, 0, 0)) for k in range(4)])
        screw((sx * 0.0212, -0.0125, 0.0530), (sx, 0, 0), 0.0038, "steel", spin=60)
        box("hearm", (0.0085, 0.0130, 0.0160), (sx * 0.0180, -0.0125, 0.0480), "steel_dark", bevel=0.0016)
    # Passador de la frontissa i clau superior d'obertura.
    for sx in (-1, 1):
        orient(lathe("hinge", [(0, -0.004), (0.0060, -0.004), (0.0060, 0.0010), (0.0050, 0.0018), (0, 0.0018)],
                     "steel", axis="z", segs=28), (sx * 0.0262, 0.0420, 0.0160), (sx, 0, 0))
    place(prism("lever", [(0, 0.0090, 0.004), (0.0075, 0, 0.005), (0.0045, -0.0230, 0.006),
                          (0.0065, -0.0400, 0.005), (-0.0045, -0.0400, 0.004), (-0.0042, -0.0200, 0.006),
                          (-0.0075, 0, 0.005)], "z", 0, 0.0042, "steel_dark", bevel=0.0010),
          (0, -0.0060, 0.0655), (-17, 0, -7))
    screw((0, -0.0060, 0.0695), (0, -0.29, 1), 0.0036, "steel", spin=80)

    # Guardamà i dos gallets.
    tube("guard", spline([(0, 0.0420, 0.0125), (0, 0.0440, -0.0030), (0, 0.0330, -0.0215), (0, 0.0100, -0.0255),
                          (0, -0.0150, -0.0215), (0, -0.0380, -0.0070), (0, -0.0600, 0.0130)], 7), 0.0060,
         "steel_dark", segs=12, flat=0.30)
    for x, y in ((-0.0042, 0.0170), (0.0042, 0.0010)):
        tube("trigger", spline([(x, y, 0.0130), (x, y + 0.0015, 0.0010), (x, y + 0.0060, -0.0100),
                                (x, y + 0.0110, -0.0145)], 6),
             [0.0036, 0.0036, 0.0035, 0.0034, 0.0033, 0.0032, 0.0031, 0.0030, 0.0030, 0.0029, 0.0029, 0.0028,
              0.0028, 0.0027, 0.0026, 0.0025, 0.0024, 0.0022, 0.0018], "steel", segs=12, flat=0.7)

    # Davantera de noguera quadrillada amb punta de llautó.
    fore = Loft([((0, 0.0500, 0.0330), 0.0270, 0.0190, 2.6), ((0, 0.0900, 0.0300), 0.0295, 0.0215, 2.6),
                 ((0, 0.1500, 0.0300), 0.0290, 0.0210, 2.6), ((0, 0.2050, 0.0325), 0.0262, 0.0180, 2.6),
                 ((0, 0.2300, 0.0345), 0.0245, 0.0150, 2.6)])
    fore.mesh("fore", "walnut_y", n=44, bevel=0.0012)
    for sx in (-1, 1):
        # Pany quadrillat que segueix la corba de la fusta.
        rows = []
        for i in range(19):
            t = 0.16 + 0.60 * i / 18
            pinch = 0.10 + 0.62 * math.sin(math.pi * i / 18) ** 0.45
            row = []
            for j in range(11):
                a = 0.16 + pinch * j / 10
                lift = 0.0007 if 0 < i < 18 and 0 < j < 10 else -0.0006
                p = fore.at(t, a if sx > 0 else math.pi - a, lift)
                row.append(p)
            rows.append(row)
        _patch("check", rows, "walnut_y_checker", flip=sx < 0)
    tip = Loft([((0, 0.2270, 0.0343), 0.0251, 0.0156, 2.6), ((0, 0.2360, 0.0352), 0.0240, 0.0145, 2.6),
                ((0, 0.2440, 0.0370), 0.0200, 0.0105, 2.4)])
    tip.mesh("tip", "brass", n=36, bevel=0.0010)
    orient(lathe("escut", [(0, -0.003), (0.0072, -0.003), (0.0072, 0.0006), (0.0060, 0.0014), (0, 0.0012)], "brass",
                 axis="z", segs=28), (0, 0.1360, 0.0092), (0, 0, -1))
    screw((0, 0.1360, 0.0082), (0, 0, -1), 0.0034, "steel", spin=30)

    # Puny serrat: noguera vella, tall cru i cuir lligat amb filferro.
    grip = Loft([((0, -0.0380, 0.0320), 0.0205, 0.0190, 2.8), ((0, -0.0640, 0.0265), 0.0190, 0.0185, 2.6),
                 ((0, -0.0900, 0.0110), 0.0178, 0.0190, 2.4), ((0, -0.1090, -0.0150), 0.0178, 0.0205, 2.4),
                 ((0, -0.1200, -0.0450), 0.0188, 0.0225, 2.4), ((0, -0.1290, -0.0740), 0.0198, 0.0240, 2.5)], per=8)
    grip.mesh("grip", "walnut_y", n=40, bevel=0.0012)
    end = grip.f[-1]
    cap = lathe("sawn", [(0, -0.0020), (1.0, -0.0020), (1.0, 0.0006), (0, 0.0006)], "sawn_wood", axis="z", segs=40)
    for v in cap.data.vertices:
        a = math.atan2(v.co.y, v.co.x)
        r = min(1.0, math.hypot(v.co.x, v.co.y))
        cs, sn = math.cos(a), math.sin(a)
        p = end[0] + end[1] * r * 0.0186 * math.copysign(abs(cs) ** 0.8, cs) \
            + end[2] * r * 0.0226 * math.copysign(abs(sn) ** 0.8, sn) + end[3] * v.co.z
        v.co = p
    grip.wrap("leather", "leather", 0.52, 0.90, 5.2, thick=0.0016, wobble=0.10)
    for t in (0.505, 0.915):
        pts = [grip.at(t + 0.006 * (k / 24 - 1.0), math.tau * k / 24, 0.0014) for k in range(25 * 2 + 12)]
        tube("bind", pts, 0.0009, "copper", segs=7)
    prism("tangplate", [(-0.0440, 0.0530), (-0.0660, 0.0465, 0.01), (-0.0900, 0.0330, 0.012), (-0.0915, 0.0305),
                        (-0.0660, 0.0425, 0.01), (-0.0440, 0.0480)], "x", -0.0065, 0.0065, "steel_dark",
          bevel=0.0006)
    screw((0, -0.0750, 0.0418), (0, -0.48, 0.87), 0.0032, "steel", spin=-15)
    # Reparació: brida i filferro als canons.
    for k, y in enumerate((0.300, 0.3065, 0.313)):
        pts = []
        for i in range(49):
            a = math.tau * i / 48
            pts.append((0.0316 * math.copysign(abs(math.cos(a)) ** 0.62, math.cos(a)),
                        y + 0.0012 * math.sin(a * 1.0 + k),
                        zb + 0.0156 * math.copysign(abs(math.sin(a)) ** 0.90, math.sin(a))))
        tube("wire", pts, 0.0013, "copper", segs=8)
    tube("twist", spline([(-0.0300, 0.3060, zb + 0.004), (-0.0345, 0.3070, zb + 0.008),
                          (-0.0330, 0.3090, zb + 0.013)], 6), 0.0017, "copper", segs=8)


def _patch(name, rows, mat, flip=False):
    """Superfície oberta sobre una corba (panys quadrillats)."""
    bm = W.bmesh.new()
    vs = [[bm.verts.new(p) for p in r] for r in rows]
    for a, b in zip(vs[:-1], vs[1:]):
        for i in range(len(a) - 1):
            quad = (a[i], a[i + 1], b[i + 1], b[i])
            bm.faces.new(quad[::-1] if flip else quad)
    return W._object(name, bm, mat)


# =============================================================================
#  Barra de ferro: palanca forjada, pintura saltada i urpa
# =============================================================================

def barra_ferro():
    path = spline([(0, 0, 0.0), (0, 0, 0.040), (0, 0, 0.085), (0, 0, 0.130), (0, 0, 0.200), (0, 0, 0.300),
                   (0, 0, 0.400), (0, 0, 0.500), (0, 0, 0.590), (0.004, 0, 0.655), (0.020, 0, 0.708),
                   (0.050, 0, 0.748), (0.090, 0, 0.768), (0.130, 0, 0.766), (0.165, 0, 0.750),
                   (0.194, 0, 0.726)], 6)
    lengths = [0.0]
    for a, b in zip(path, path[1:]):
        lengths.append(lengths[-1] + (b - a).length)
    total = lengths[-1]
    n_pts = 36
    hexa = []
    for k in range(n_pts):  # hexàgon amb cantonades toves, per angle
        a = math.tau * k / n_pts
        s = (a + math.pi / 6) % (math.pi / 3) - math.pi / 6
        r = min(0.0112 / math.cos(s), 0.01280)
        hexa.append((r * math.cos(a), r * math.sin(a)))

    def lerp_keys(s, keys):
        for (s0, *v0), (s1, *v1) in zip(keys, keys[1:]):
            if s <= s1:
                k = max(0.0, (s - s0) / (s1 - s0))
                k = k * k * (3 - 2 * k)
                return [p + (q - p) * k for p, q in zip(v0, v1)]
        return list(keys[-1][1:])

    # (distància, mig gruix dins el pla del coll, mig ample Y, pes de la forma plana)
    keys = [(0.0, 0.0012, 0.0205, 1.0), (0.030, 0.0038, 0.0200, 1.0), (0.075, 0.0078, 0.0165, 0.8),
            (0.125, 0.0112, 0.0118, 0.0), (total - 0.200, 0.0112, 0.0118, 0.0),
            (total - 0.115, 0.0100, 0.0165, 0.8), (total - 0.055, 0.0068, 0.0220, 1.0),
            (total, 0.0013, 0.0225, 1.0)]

    def section(i, _n):
        hx, hy, w = lerp_keys(lengths[i], keys)
        flat = superellipse(hx, hy, 4.5, n_pts)
        return [(a[0] + (b[0] - a[0]) * w, a[1] + (b[1] - a[1]) * w) for a, b in zip(hexa, flat)]

    bar = tube("bar", path, 0.01, "paint_crowbar", section=section)
    # Osca en V de l'urpa: un ganivet que s'eixampla cap a la punta.
    d = (path[-1] - path[-8]).normalized()
    side = Vector((0, 1, 0))
    nrm = d.cross(side)
    tip = path[-1] + d * 0.012
    root = path[-1] - d * 0.068
    claw = W._rings("v", [[c + side * w * sy + nrm * h * 0.05 for sy, h in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                          for c, w in ((root, 0.0012), (root + d * 0.012, 0.0030), (tip, 0.0125))], "paint_crowbar")
    # Forat de treure claus al cisell.
    hole = prism("nail", [(-0.0052, 0.0640, 0.005), (0.0052, 0.0640, 0.005), (0.0022, 0.0400, 0.002),
                          (-0.0022, 0.0400, 0.002)], "x", -0.05, 0.05, "paint_crowbar")
    cut(bar, claw, hole)
    # Marca de forja en relleu i empunyadura de cinta vella.
    text("FORJA RASO", 0.0100, (0.01125, 0, 0.480), (90, 90, 90), "paint_crowbar", depth=0.0005)
    shaft = Loft([((0, 0, 0.150), 0.0118, 0.0118, 2.0), ((0, 0, 0.200), 0.0118, 0.0118, 2.0),
                  ((0, 0, 0.250), 0.0118, 0.0118, 2.0), ((0, 0, 0.300), 0.0118, 0.0118, 2.0)])
    shaft.wrap("tape", "cloth_tape", 0.02, 0.98, 7.5, thick=0.0013, wobble=0.14, steps=30)
    tube("tail", spline([(0.0125, 0.002, 0.292), (0.0150, 0.010, 0.300), (0.0165, 0.016, 0.292),
                         (0.0175, 0.020, 0.280)], 6), 0.0065, "cloth_tape", segs=8, flat=0.12)


# =============================================================================
#  Bat de Violència: bat de freixe esquerdat, apedaçat amb xapa i filferro
# =============================================================================

def bat_violencia():
    prof = [(0, 0), (0.0190, 0.0), (0.0232, 0.0035), (0.0240, 0.0090), (0.0215, 0.0150), (0.0165, 0.0210),
            (0.0138, 0.0300), (0.0130, 0.0500), (0.0130, 0.1200), (0.0136, 0.1900), (0.0152, 0.2600),
            (0.0182, 0.3300), (0.0225, 0.4000), (0.0268, 0.4600), (0.0296, 0.5200), (0.0308, 0.5800),
            (0.0310, 0.6300), (0.0304, 0.6600), (0.0278, 0.6760), (0.0220, 0.6850), (0.0170, 0.6835),
            (0.0120, 0.6800), (0, 0.6785)]
    fine = [(p.x, p.y) for p in spline([(r, h, 0) for r, h in prof], 3)]
    fine = [(max(r, 0.0), h) for r, h in fine]
    fine[0], fine[-1] = (0, 0), (0, 0.6785)
    bat = lathe("bat", fine, "ash_bat", axis="z", segs=48)
    # Cops: el cos deixa de ser perfectament rodó on ha picat.
    dents = [(0.4, 0.590, 0.0032, 0.030), (2.6, 0.545, 0.0024, 0.024), (4.4, 0.625, 0.0030, 0.026),
             (5.4, 0.500, 0.0020, 0.022), (1.6, 0.640, 0.0022, 0.020)]
    for v in bat.data.vertices:
        r = math.hypot(v.co.x, v.co.y)
        if r < 1e-5:
            continue
        for a, h, depth, size in dents:
            c = Vector((math.cos(a) * 0.031, math.sin(a) * 0.031, h))
            k = max(0.0, 1.0 - (v.co - c).length / size)
            v.co.x -= math.cos(a) * depth * k * k * (3 - 2 * k)
            v.co.y -= math.sin(a) * depth * k * k * (3 - 2 * k)

    def radius(h):
        for (r0, h0), (r1, h1) in zip(fine, fine[1:]):
            if h0 <= h <= h1 and h1 > h0:
                return r0 + (r1 - r0) * (h - h0) / (h1 - h0)
        return 0.03

    # Esquerda llarga amb l'estella aixecada.
    crack = []
    for i in range(23):
        h = 0.325 + 0.115 * i / 22
        a = -0.55 + 0.16 * math.sin(i * 0.9) + 0.05 * math.sin(i * 2.7) + 0.012 * i
        r = radius(h) - 0.0006
        crack.append(Vector((math.cos(a) * r, math.sin(a) * r, h)))
    blade = tube("crack", crack, [0.0004 + 0.0017 * math.sin(math.pi * i / 22) for i in range(23)], "black", segs=6)
    cut(bat, blade)

    # Mànec encintat amb un segon tros de lona.
    h = Loft([((0, 0, z), radius(z), radius(z), 2.0) for z in (0.030, 0.080, 0.140, 0.200, 0.255)])
    h.wrap("tape", "cloth_tape", 0.02, 0.98, 10.5, thick=0.0014, wobble=0.10, steps=30)
    h.wrap("tape2", "canvas_tape", 0.62, 0.90, 2.6, thick=0.0030, overlap=1.25, wobble=0.3, steps=30)
    tube("tail", spline([(0.0170, 0.003, 0.196), (0.0205, 0.010, 0.192), (0.0215, 0.015, 0.178),
                         (0.0200, 0.018, 0.166)], 6), 0.0080, "canvas_tape", segs=8, flat=0.11)
    # Abraçadora d'acer cargolada damunt de l'esquerda.
    for z, w in ((0.352, 0.0085), (0.428, 0.0085)):
        r0, r1 = radius(z - w), radius(z + w)
        lathe("band", [(r0 - 0.002, z - w), (r0 + 0.0016, z - w), (r1 + 0.0016, z + w), (r1 - 0.002, z + w)],
              "rusty", axis="z", segs=40, bevel=0.0004)
        for a in (0.35, 1.9, 3.5, 5.1):
            r = radius(z) + 0.0017
            screw((math.cos(a) * r, math.sin(a) * r, z), (math.cos(a), math.sin(a), -0.1), 0.0033, "steel",
                  spin=a * 77)
    # Lligada de filferro entre les dues abraçadores.
    pts = []
    for i in range(24 * 7 + 1):
        a = math.tau * i / 24
        z = 0.378 + 0.024 * i / (24 * 7)
        r = radius(z) + 0.0009
        pts.append((math.cos(a) * r, math.sin(a) * r, z))
    tube("wire", pts, 0.0013, "copper", segs=8)
    tube("twist", spline([(radius(0.40) + 0.001, 0, 0.402), (radius(0.40) + 0.006, 0.003, 0.405),
                          (radius(0.40) + 0.008, 0.005, 0.399)], 6), 0.0017, "copper", segs=8)
    # Osques de recompte tallades a la vora del cop.
    marks = []
    for k in range(5):
        a = 2.9 + (0.085 * k if k < 4 else 0.13)
        z = 0.470
        r = radius(z)
        o = box("tally", (0.004, 0.0016, 0.022), (0, 0, 0), "black",
                rot=(0 if k < 4 else 62, 0, 0))
        o.data.transform(W.Matrix.Rotation(a, 4, "Z") @ W.Matrix.Translation((r + 0.0006, 0, z)))
        marks.append(o)
    cut(bat, *marks)


# =============================================================================
#  Arc Voltage: bobina de Tesla de mà, xassís pintat i manòmetre
# =============================================================================

def arc_voltage():
    z0 = 0.0480
    # Xassís esglaonat amb aletes de refrigeració art decó.
    chassis = prism("chassis", [
        (-0.0200, 0.0120, 0.003), (0.0200, 0.0120, 0.003), (0.0270, 0.0220, 0.003), (0.0270, 0.0600, 0.003),
        (0.0190, 0.0720, 0.003), (-0.0190, 0.0720, 0.003), (-0.0270, 0.0600, 0.003), (-0.0270, 0.0220, 0.003)],
        "y", -0.0650, 0.1950, "paint_green", bevel=0.0016, segs=3)
    cutters = []
    for sx in (-1, 1):
        for k in range(7):
            cutters.append(box("vent", (0.0090, 0.0050, 0.0260 - 0.0020 * k), (sx * 0.0270, 0.0800 + k * 0.0125, 0.0410),
                               "paint_green"))
    cut(chassis, *cutters)
    for sx in (-1, 1):
        box("glowback", (0.0010, 0.0900, 0.0270), (sx * 0.0229, 0.1175, 0.0410), "copper")
        for y, z in ((-0.0540, 0.0530), (-0.0540, 0.0290), (0.1840, 0.0530), (0.1840, 0.0290), (0.0560, 0.0530)):
            screw((sx * 0.0270, y, z), (sx, 0, 0), 0.0030, "brass", spin=y * 1500 * sx)
        # Filet de llautó triple, com una façana.
        for k in range(3):
            box("trim", (0.0012, 0.0900 - k * 0.0180, 0.0014), (sx * 0.0270, 0.0010 - k * 0.0090, 0.0268 + k * 0.0032),
                "brass", bevel=0.0003)
    for k in range(6):
        w = 0.0150 - 0.0010 * k
        prism("fin", [(-w, 0.0700), (w, 0.0700), (w - 0.0025, 0.0810 - k * 0.0006, 0.002),
                      (-w + 0.0025, 0.0810 - k * 0.0006, 0.002)], "y", 0.0820 + k * 0.0165, 0.0860 + k * 0.0165,
              "steel_dark", bevel=0.0006)

    # Manòmetre inclinat cap al jugador, amb esfera il·luminada.
    gy, gz = -0.0230, 0.0800
    nrm = Vector((-0.20, -0.72, 0.66)).normalized()
    orient(lathe("gbody", [(0, -0.0240), (0.0150, -0.0240), (0.0190, -0.0120), (0.0200, 0.0000), (0.0200, 0.0050),
                           (0.0185, 0.0066), (0.0168, 0.0066), (0.0164, 0.0034), (0, 0.0034)], "brass", axis="z",
                 segs=48), (0, gy, gz), nrm)
    orient(lathe("dial", [(0, 0.0020), (0.0163, 0.0020), (0.0163, 0.0037), (0, 0.0037)], "dial", axis="z", segs=40),
           (0, gy, gz), nrm)
    for k in range(11):
        a = math.radians(-215 + 25 * k)
        big = k % 5 == 0
        tick = box("tick", (0.0034 if big else 0.0022, 0.0011 if big else 0.0007, 0.0005), (0.0134, 0, 0.0039),
                   "black")
        tick.data.transform(W.Matrix.Rotation(a, 4, "Z"))
        orient(tick, (0, gy, gz), nrm)
    ndl = prism("needle", [(-0.0035, -0.0008), (0.0125, -0.0002), (0.0125, 0.0002), (-0.0035, 0.0008)], "z", 0.0040,
                0.0046, "black")
    ndl.data.transform(W.Matrix.Rotation(math.radians(38), 4, "Z"))
    orient(ndl, (0, gy, gz), nrm)
    orient(lathe("hub", [(0, 0.0030), (0.0019, 0.0030), (0.0019, 0.0052), (0, 0.0056)], "brass", axis="z", segs=18),
           (0, gy, gz), nrm)
    # Interruptors de palanca.
    for x, tilt in ((-0.0105, 24), (0.0105, -24)):
        lathe("swbase", [(0, -0.002), (0.0052, -0.002), (0.0052, 0.0014), (0.0036, 0.0030), (0, 0.0030)], "steel",
              (x, 0.0420, 0.0720), axis="z", segs=6)
        place(lathe("sw", [(0, 0), (0.0012, 0), (0.0021, 0.0110), (0.0014, 0.0126), (0, 0.0128)], "steel", axis="z",
                    segs=16), (x, 0.0420, 0.0742), (tilt, 0, 0))

    # Emissor: tub de descàrrega dins d'una gàbia, amb aïllants i bobina.
    lathe("neck", [(0, 0.1880), (0.0240, 0.1880), (0.0240, 0.1990), (0.0205, 0.2040), (0.0205, 0.2100),
                   (0.0170, 0.2130), (0, 0.2130)], "brass", (0, 0, z0), segs=40)
    ins = [(0, 0.2100)]
    for k in range(5):  # aïllant ceràmic de faldilles
        y = 0.2120 + k * 0.0090
        r = 0.0235 - 0.0012 * k
        ins += [(0.0140, y), (r - 0.0020, y + 0.0014), (r, y + 0.0030), (r - 0.0016, y + 0.0048), (0.0140, y + 0.0062)]
    ins += [(0.0140, 0.2600), (0, 0.2600)]
    lathe("insul", ins, "ceramic", (0, 0, z0), segs=40)
    lathe("tube", [(0, 0.2560), (0.0092, 0.2560), (0.0092, 0.4280), (0, 0.4280)], "plasma", (0, 0, z0), segs=28)
    for y in (0.2620, 0.4180):
        lathe("collar", [(0, y - 0.0030), (0.0180, y - 0.0030), (0.0195, y - 0.0014), (0.0195, y + 0.0050),
                         (0.0170, y + 0.0070), (0, y + 0.0070)], "brass", (0, 0, z0), segs=36)
    helix("coil", (0, 0.2740, z0), (0, 0.4120, z0), 0.0158, 0.0024, 13, "copper", steps=30, segs=10, ends=0.5)
    for k in range(3):
        a = math.radians(90 + 120 * k)
        c = Vector((math.cos(a) * 0.0215, 0, z0 + math.sin(a) * 0.0215))
        lathe("rod", [(0, 0.2560), (0.0019, 0.2560), (0.0019, 0.4300), (0, 0.4300)], "steel", tuple(c), segs=14)
        for y in (0.2640, 0.4200):
            box("lug", (0.0070, 0.0060, 0.0090), (c.x * 0.93, y, z0 + (c.z - z0) * 0.93), "brass", bevel=0.0010,
                rot=(0, 90 - math.degrees(a), 0))
        lathe("rodnut", [(0, 0.4280), (0.0036, 0.4280), (0.0036, 0.4320), (0.0020, 0.4345), (0, 0.4345)], "brass",
              tuple(c), segs=6)
    lathe("insul2", [(0, 0.4240), (0.0150, 0.4240), (0.0185, 0.4275), (0.0150, 0.4315), (0.0170, 0.4350),
                     (0.0135, 0.4390), (0.0150, 0.4425), (0.0105, 0.4465), (0, 0.4465)], "ceramic", (0, 0, z0), segs=36)
    # Banyes d'escala de Jacob acabades en esferes.
    for sx in (-1, 1):
        horn = spline([(sx * 0.0040, 0.4400, z0), (sx * 0.0060, 0.4640, z0), (sx * 0.0125, 0.5000, z0),
                       (sx * 0.0260, 0.5400, z0), (sx * 0.0350, 0.5560, z0)], 7)
        tube("horn", horn, [0.0038 - 0.0014 * i / (len(horn) - 1) for i in range(len(horn))], "copper", segs=14)
        lathe("ball", [(0.0066 * math.sin(math.pi * k / 12), -0.0066 * math.cos(math.pi * k / 12)) for k in range(13)],
              "steel", (sx * 0.0372, 0.5595, z0), segs=24)
    lathe("point", [(0, 0.4440), (0.0045, 0.4440), (0.0045, 0.4560), (0.0008, 0.4800), (0, 0.4800)], "plasma",
          (0, 0, z0), segs=18)

    # Bateries sota el xassís, amb borns i brides.
    for sx in (-1, 1):
        lathe("battery", [(0, 0.0560), (0.0130, 0.0560), (0.0150, 0.0580), (0.0150, 0.1700), (0.0130, 0.1720),
                          (0, 0.1720)], "paint_black", (sx * 0.0160, 0, -0.0010), segs=32)
        for y in (0.0600, 0.1640):
            lathe("bcap", [(0, -0.0035), (0.0157, -0.0035), (0.0157, 0.0035), (0, 0.0035)], "brass",
                  (sx * 0.0160, y, -0.0010), segs=32, bevel=0.0006)
        lathe("term", [(0, 0.1710), (0.0045, 0.1710), (0.0045, 0.1770), (0.0030, 0.1785), (0, 0.1785)], "brass",
              (sx * 0.0160, 0, -0.0010), segs=6)
        # Cables que pugen dels borns al coll de l'emissor.
        tube("cable", spline([(sx * 0.0160, 0.1760, -0.0010), (sx * 0.0190, 0.1960, -0.0030),
                              (sx * 0.0260, 0.2120, 0.0130), (sx * 0.0250, 0.2160, 0.0330),
                              (sx * 0.0190, 0.2060, 0.0440)], 8), 0.0030, "rubber", segs=12)
    tube("cable2", spline([(-0.0265, -0.0300, 0.0330), (-0.0370, -0.0220, 0.0330), (-0.0400, 0.0100, 0.0220),
                           (-0.0350, 0.0400, 0.0050), (-0.0240, 0.0580, 0.0000)], 9), 0.0028, "rubber", segs=12)
    orient(lathe("gland", [(0, -0.003), (0.0055, -0.003), (0.0055, 0.0040), (0.0040, 0.0064), (0, 0.0064)], "brass",
                 axis="z", segs=18), (-0.0270, -0.0300, 0.0330), (-1, 0.1, 0))
    for y in (0.0850, 0.1400):
        prism("strap", rect(-0.0335, 0.0335, -0.0185, 0.0190, 0.0150), "y", y - 0.0050, y + 0.0050, "steel_dark",
              bevel=0.0006, seg=8)
        for sx in (-1, 1):
            hexbolt((sx * 0.0335, y, 0.0040), (sx, 0, 0), 0.0036, 0.0026, "steel", spin=y * 999)

    # Empunyadura de goma amb solcs, gallet i guardamà.
    grip = Loft([((0, -0.0230, 0.0180), 0.0150, 0.0230, 3.0), ((0, -0.0290, -0.0030), 0.0150, 0.0200, 2.8),
                 ((0, -0.0380, -0.0320), 0.0160, 0.0205, 2.6), ((0, -0.0470, -0.0610), 0.0160, 0.0210, 2.6),
                 ((0, -0.0560, -0.0880), 0.0172, 0.0235, 2.8)])
    grip.mesh("grip", "rubber", n=36, bevel=0.0020)
    for k in range(9):
        t = 0.34 + k * 0.062
        # Costelles que envolten el davant i els costats, no pas el dors.
        pts = [grip.at(t, math.radians(a), 0.0004) for a in range(-30, 211, 12)]
        tube("ribg", pts, 0.0012, "rubber", segs=8)
    base = grip.f[-1]
    orient(lathe("gbase", [(0, -0.002), (0.0150, -0.002), (0.0150, 0.0030), (0.0130, 0.0044), (0, 0.0044)], "brass",
                 axis="z", segs=32), base[0], base[3])
    tube("guard", spline([(0, 0.0420, 0.0130), (0, 0.0440, -0.0020), (0, 0.0360, -0.0190), (0, 0.0150, -0.0240),
                          (0, -0.0050, -0.0215), (0, -0.0200, -0.0170)], 7), 0.0058, "steel_dark", segs=12, flat=0.30)
    prism("trigger", [(0.0040, 0.0140), (0.0130, 0.0140), (0.0150, 0.0010, 0.008), (0.0190, -0.0130, 0.0015),
                             (0.0155, -0.0140, 0.0015), (0.0095, -0.0030, 0.010)], "x", -0.0040, 0.0040, "brass",
                 bevel=0.0010)

    # Culata curta de tub amb recolzador encoixinat.
    for z in (0.0560, 0.0300):
        tube("stock", spline([(0, -0.0600, z), (0, -0.1000, z - 0.002), (0, -0.1500, z - 0.010),
                              (0, -0.1850, z - 0.014)], 6), 0.0062, "steel_dark", segs=16)
        lathe("socket", [(0, -0.0700), (0.0092, -0.0700), (0.0092, -0.0640), (0, -0.0640)], "brass", (0, 0, z), segs=24,
              bevel=0.0008)
    pad = Loft([((0, -0.1880, 0.0560), 0.0165, 0.0085, 3.0), ((0, -0.1900, 0.0380), 0.0185, 0.0100, 3.0),
                ((0, -0.1890, 0.0120), 0.0185, 0.0100, 3.0), ((0, -0.1860, -0.0080), 0.0165, 0.0085, 3.0)])
    pad.mesh("pad", "leather", n=30, bevel=0.0030)
    box("padplate", (0.0300, 0.0040, 0.0600), (0, -0.1795, 0.0240), "steel_dark", bevel=0.0010)
    text("PELIGRO  6000 V", 0.0062, (-0.02715, 0.0010, 0.0480), (90, -90, 0), "brass", depth=0.00035)
    text("TESLA-RASO  Mod. 3", 0.0052, (0.02715, 0.0010, 0.0480), (90, 90, 0), "brass", depth=0.00035)


# =============================================================================
#  Quitapenas: rodó corrugat amb un cargol lligat a la punta
# =============================================================================

def quitapenas():
    path = spline([(0, 0, 0.0), (0.001, 0, 0.150), (0.004, 0.002, 0.300), (0.003, 0, 0.450), (0.004, 0, 0.600),
                   (0.006, 0, 0.690), (0.016, 0.006, 0.760), (0.034, 0.014, 0.815), (0.050, 0.020, 0.850)], 8)
    n = len(path)
    radii = [0.0125 if i < n - 9 else 0.0125 - 0.0118 * ((i - (n - 9)) / 8.0) ** 1.3 for i in range(n)]
    tube("rebar", path, radii, "rebar", segs=24)
    # Corruga: costelles inclinades a banda i banda i dos nervis llargs.
    fr = W.frames(path)

    def at(z):
        for a, b in zip(fr, fr[1:]):
            if a[0].z <= z <= b[0].z:
                return a[0].lerp(b[0], (z - a[0].z) / max(b[0].z - a[0].z, 1e-9))
        return fr[-1][0]
    for k in range(33):
        z = 0.262 + k * 0.0145
        if 0.640 < z < 0.735:
            continue
        c = at(z)
        for side in (0, 1):
            pts = []
            for j in range(9):
                a = math.pi * side + math.radians(16 + 148 * j / 8)
                lift = math.sin(math.pi * j / 8) ** 0.5
                pts.append(c + Vector((math.cos(a) * (0.0119 + 0.0010 * lift), math.sin(a) * (0.0119 + 0.0010 * lift),
                                       0.0050 * (j / 8 - 0.5) * (1 if side else -1))))
            tube("rib", pts, 0.0014, "rebar", segs=6)
    for sx in (-1, 1):
        tube("nerve", [p + Vector((sx * 0.0122, 0, 0)) for p in path[4:-14]], 0.0013, "rebar", segs=6)

    # Cargol gros travessat: cap hexagonal, volandera, rosca i femella.
    zc = 0.7050
    cx = at(zc).x
    parts = []
    parts.append(lathe("shank", [(0, -0.0560), (0.0070, -0.0560), (0.0078, -0.0540), (0.0078, 0.0850),
                                 (0, 0.0850)], "steel", axis="x", segs=24))
    head = prism("head", ngon(6, 0.0165), "x", 0.0560, 0.0670, "steel", bevel=0.0014)
    parts.append(head)
    parts.append(lathe("washer", [(0, 0.0530), (0.0195, 0.0530), (0.0195, 0.0556), (0, 0.0556)], "rusty", axis="x",
                       segs=32, bevel=0.0004))
    parts.append(prism("nut", ngon(6, 0.0158, 0.35), "x", -0.0340, -0.0225, "rusty", bevel=0.0013))
    parts.append(helix("thread", (-0.0550, 0, 0), (0.0100, 0, 0), 0.0076, 0.0011, 26, "steel", steps=20, segs=5))
    # Es talla la tija que sobresortiria del cap.
    cut(parts[0], box("trim", (0.05, 0.05, 0.05), (0.0900, 0, 0), "steel"))
    for p in parts:
        place(p, (cx, 0.0125, zc), (0, 6, 0))

    # Lligada de corda en creu, amb nus i caps esfilagarsats.
    def loop(z, tilt, r, turns, pitch, phase):
        pts = []
        for i in range(int(turns * 22) + 1):
            a = phase + math.tau * i / 22
            c = at(z)
            bulge = 0.0110 * max(0.0, math.sin(a)) ** 2  # passa per sobre del cargol
            pts.append(Vector((c.x + math.cos(a) * r, c.y + math.sin(a) * (r + bulge),
                               z + math.cos(a) * tilt + pitch * i / 22)))
        return pts
    tube("ropeA", loop(0.6700, 0.004, 0.0162, 4.2, 0.0066, 0.3), 0.0033, "rope", segs=9)
    tube("ropeB", loop(0.7190, 0.004, 0.0162, 3.2, 0.0066, 1.1), 0.0033, "rope", segs=9)
    tube("ropeC", loop(0.7050, 0.030, 0.0190, 2.0, 0.0030, 0.0), 0.0033, "rope", segs=9)
    tube("ropeD", loop(0.7050, -0.030, 0.0205, 2.0, 0.0030, 0.5), 0.0033, "rope", segs=9)
    knot = Vector((cx - 0.0100, 0.0310, 0.6800))
    tube("knot", spline([knot + Vector(p) for p in ((-0.006, 0, 0.004), (0.004, 0.005, 0.006), (0.006, 0.002, -0.004),
                                                    (-0.004, 0.005, -0.005), (-0.005, 0.002, 0.005))], 7), 0.0034,
         "rope", segs=9)
    for d in ((-0.010, 0.012, -0.040), (0.008, 0.014, -0.030)):
        tube("tail", spline([knot, knot + Vector((d[0] * 0.5, d[1], d[2] * 0.3)), knot + Vector(d)], 7),
             0.0030, "rope", segs=9)
        for j in range(5):
            e = knot + Vector(d)
            tube("fray", spline([e - Vector((0, 0, -0.002)), e + Vector((0.003 * math.cos(j * 1.3), 0.003 * math.sin(j * 1.3),
                                 -0.007)), e + Vector((0.005 * math.cos(j * 1.3), 0.005 * math.sin(j * 1.3), -0.012))], 3),
                 0.0008, "rope", segs=5)

    # Mànec: lona a sota, cuir a sobre i volandera de pom soldada.
    h = Loft([((0, 0, 0.012), 0.0140, 0.0140, 2.0), ((0.0004, 0, 0.080), 0.0142, 0.0142, 2.0),
              ((0.0014, 0.0004, 0.160), 0.0142, 0.0142, 2.0), ((0.0032, 0.0012, 0.245), 0.0138, 0.0138, 2.0)])
    h.mesh("under", "canvas_tape", n=28)
    h.wrap("wrap", "leather", 0.04, 0.95, 9.5, thick=0.0017, wobble=0.12, steps=30)
    for t in (0.055, 0.945):
        pts = [h.at(t + 0.004 * k / 26, math.tau * k / 26, 0.0022) for k in range(26 * 3)]
        tube("bind", pts, 0.0010, "copper", segs=7)
    lathe("pommel", [(0, 0.0), (0.0200, 0.0), (0.0205, 0.0006), (0.0205, 0.0044), (0.0200, 0.0050), (0, 0.0050)],
          "steel_dark", axis="z", segs=36)
    weld([(0.0142 * math.cos(math.tau * k / 24), 0.0142 * math.sin(math.tau * k / 24), 0.0062) for k in range(25)],
         0.0024)


# =============================================================================

WEAPONS = {
    # id: (constructor, nom, creix amunt, emissió)
    "pistola_plom": (pistola_plom, "HE_PistolaPlom", False, False),
    "pistola_casolana": (pistola_casolana, "HE_PistolaCasolana", False, False),
    "escopeta_rovell": (escopeta_rovell, "HE_EscopetaRovell", False, False),
    "barra_ferro": (barra_ferro, "HE_BarraFerro", True, False),
    "bat_violencia": (bat_violencia, "HE_BatViolencia", True, False),
    "arc_voltage": (arc_voltage, "HE_ArcVoltage", False, True),
    "quitapenas": (quitapenas, "HE_Quitapenas", True, False),
    "glock_17": (weapons_pistols.glock_17, "HE_Glock17", False, False),
    "colt_1911": (weapons_pistols.colt_1911, "HE_Colt1911", False, False),
    "colt_python": (weapons_pistols.colt_python, "HE_ColtPython", False, False),
    "taser_x26": (weapons_pistols.taser_x26, "HE_TaserX26", False, True),
    "uzi": (weapons_pistols.uzi, "HE_Uzi", False, False),
    "mp5": (weapons_pistols.mp5, "HE_MP5", False, False),
    "ak47": (weapons_rifles.ak47, "HE_AK47", False, False),
    "m4a1": (weapons_rifles.m4a1, "HE_M4A1", False, False),
    "cetme_c": (weapons_rifles.cetme_c, "HE_CetmeC", False, False),
    "mauser_m43": (weapons_rifles.mauser_m43, "HE_MauserM43", False, False),
    "dragunov_svd": (weapons_rifles.dragunov_svd, "HE_DragunovSVD", False, False),
    "winchester_94": (weapons_rifles.winchester_94, "HE_Winchester94", False, False),
    "remington_870": (weapons_rifles.remington_870, "HE_Remington870", False, False),
    "matxet": (weapons_blades.matxet, "HE_Matxet", True, False),
    "katana": (weapons_blades.katana, "HE_Katana", True, False),
    "municio": (M.ammo, "HE_Municio", False, False),
    "mires": (weapons_optics.optics, "HE_Mires", False, False),
}


def run(key, opts):
    fn, name, tall, emissive = WEAPONS[key]
    W.reset()
    fn()
    M.tag(key)
    obj = W.finish(name)
    print("[arma] %s: %d triangles, %s" % (name, len(obj.data.polygons),
                                           tuple(round(d, 3) for d in obj.dimensions)))
    if "preview" in opts:
        os.makedirs(opts["preview"], exist_ok=True)
        up = "X" if tall else "Z"
        views = {"a": (1, -0.12, 0.22), "b": (-1, -0.45, 0.45)} if not tall else \
            {"a": (0.15, -1, 0.1), "b": (0.9, 0.5, 0.25)}
        for tag, view in views.items():
            W.preview(obj, os.path.join(opts["preview"], "%s_%s.png" % (key, tag)), view, up=up,
                      zoom=float(opts.get("zoom", 1)))
        return
    path = os.path.join(OUT, name + ".glb")

    def prepare(parts):
        if key == "mires":
            weapons_optics.recenter(parts)
        for part in parts:
            if part.name == M.MAGAZINE:
                M.add_hidden_body(key, part)

    if "split" in opts:
        body, done = M.split(key, path)
        W.export(body, path, prepare, done)
        return
    size = int(opts.get("size", 2048))
    W.unwrap(obj, size)
    W.bake(obj, TEXTURES, size, emissive)
    W.export(obj, path, prepare)
    print("[arma] %s exportada" % name)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["all"]
    options = dict(a[2:].split("=", 1) for a in args if a.startswith("--"))
    which = [a for a in args if not a.startswith("--")] or ["all"]
    for weapon in (WEAPONS if which == ["all"] else which):
        run(weapon, options)
