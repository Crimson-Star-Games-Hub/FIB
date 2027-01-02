# ATENCIÓ: generador antic. No s'ha de tornar a executar per als models refets;
# només en queda BK_ControlTerminal (vegeu furniture_source/README.md).
"""KIT BRUTALISTA DEL BÚNKER SECRET DE L'INHIBIDOR (generació amb Blender).

Instal·lació militar racionalista: formigó vist, acer pintat olive, armariets,
taules de control, servidors, generadors, conductes i la màquina de l'Inhibidor
de Drons. 29 assets paramètrics amb origen a la base o al punt de muntatge.

Execució:  blender --background --python build_bunker_assets.py
"""
import os
import sys
import bmesh
from math import radians, sin, cos, pi, tau

HERE = os.path.dirname(os.path.abspath(__file__))
COMMON = os.path.join(os.path.dirname(HERE), "brutalist_source_common")
if COMMON not in sys.path:
    sys.path.insert(0, COMMON)
import brutalist_asset_lib as B
import mansion_builder_lib as L
from mansion_builder_lib import (
    box, bar3, lathe, cylinder, torus, sphere, prism_xz, prism_xy,
    frustum, chamfered_frustum, finish_asset,
)

cyl_between = B.cyl_between

BUNKER_ROOT = os.path.join(os.path.dirname(HERE), "bunker_brutalist")
os.makedirs(BUNKER_ROOT, exist_ok=True)
L.ROOT = BUNKER_ROOT

MATS = {
    "conc": "MAT_ConcreteRaw",
    "wet": "MAT_WetConcrete",
    "dark": "MAT_ConcreteDark",
    "white": "MAT_HospitalWhite",
    "steel": "MAT_Steel",
    "iron": "MAT_Iron",
    "rust": "MAT_Rust",
    "yellow": "MAT_HazardYellow",
    "black": "MAT_BlackPaint",
    "green": "MAT_MilitaryGreen",
    "sewer": "MAT_SewerGreen",
    "gun": "MAT_Gunmetal",
    "rubber": "MAT_Rubber",
    "canvas": "MAT_Canvas",
    "chrome": "MAT_Chrome",
    "glass": "MAT_GlassDirty",
    "paper": "MAT_Paper",
    "wood": "MAT_Plywood",
    "amber": "MAT_AmberLight",
    "greenl": "MAT_GreenLight",
    "red": "MAT_RedLight",
    "cold": "MAT_ColdLight",
    "screen_a": "MAT_ScreenAmber",
    "screen_g": "MAT_ScreenGreen",
    "term_scr": "MAT_TerminalScreen",
    "term_lamp": "MAT_TerminalLamp",
    "iband": "MAT_InhibitorBand",
    "ipanel": "MAT_InhibitorPanel",
    "icore": "MAT_InhibitorCore",
}


# ---------------------------------------------------------------------------
# 1. Taulell de seguretat (recepció del vestíbul)
# ---------------------------------------------------------------------------
def bk_security_desk():
    p = []
    # Sòcols de formigó i panell frontal
    for sx in (-1.36, 1.36):
        p.append(box((0.44, 0.88, 0.94), (sx, 0, 0.47), mat_name=MATS["conc"], bevel=0.03))
    p.append(box((2.30, 0.16, 0.82), (0, -0.36, 0.52), mat_name=MATS["conc"], bevel=0.03))
    p.append(box((2.70, 0.05, 0.16), (0, -0.46, 0.12), mat_name=MATS["iron"], bevel=0.012))
    p.append(box((2.34, 0.05, 0.10), (0, -0.46, 0.84), mat_name=MATS["steel"], bevel=0.012))
    # Sobre d'acer i taulell de treball
    p.append(box((3.16, 1.00, 0.075), (0, 0, 1.01), mat_name=MATS["steel"], bevel=0.022))
    p.append(box((2.90, 0.46, 0.04), (0, 0.15, 0.95), mat_name=MATS["wood"], bevel=0.012))
    p.append(box((2.80, 0.06, 0.62), (0, 0.40, 0.62), mat_name=MATS["green"], bevel=0.02))
    # Mampara de vidre brut amb muntants (deixa un pas central)
    for x in (-1.48, -0.24, 0.34, 1.48):
        p.append(box((0.06, 0.08, 0.78), (x, -0.30, 1.42), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((3.02, 0.07, 0.07), (0, -0.30, 1.82), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((3.02, 0.05, 0.05), (0, -0.30, 1.04), mat_name=MATS["steel"], bevel=0.01))
    p.append(box((1.18, 0.022, 0.72), (-0.86, -0.30, 1.43), mat_name=MATS["glass"], bevel=0.004))
    p.append(box((1.08, 0.022, 0.72), (0.91, -0.30, 1.43), mat_name=MATS["glass"], bevel=0.004))
    # Buidor de documents i interruptor
    p.append(box((0.50, 0.28, 0.035), (0.05, -0.22, 1.06), mat_name=MATS["iron"], bevel=0.012))
    p.append(box((0.42, 0.20, 0.02), (0.05, -0.22, 1.045), mat_name=MATS["yellow"], bevel=0.006))
    p.append(box((0.14, 0.18, 0.10), (0.05, -0.02, 1.10), mat_name=MATS["green"], bevel=0.02))
    p.append(cylinder(0.04, 0.05, (0.05, -0.05, 1.17), mat_name=MATS["red"], segments=12))
    # Monitor del guàrdia (darrere), teclat, telèfon i paperassa
    p.append(box((0.50, 0.10, 0.38), (-0.78, 0.18, 1.26), mat_name=MATS["iron"], bevel=0.025))
    p.append(box((0.43, 0.03, 0.30), (-0.78, 0.123, 1.26), mat_name=MATS["screen_g"], bevel=0.008))
    p.append(cylinder(0.035, 0.12, (-0.78, 0.18, 1.04), mat_name=MATS["steel"], segments=10))
    p.append(box((0.48, 0.16, 0.025), (-0.70, 0.02, 1.06), mat_name=MATS["black"], bevel=0.008))
    p.append(box((0.34, 0.28, 0.06), (0.95, 0.05, 1.08), rot=(0, 0, 0.18),
                 mat_name=MATS["green"], bevel=0.02))
    p.append(cyl_between((0.95, 0.16, 1.10), (0.95, 0.28, 1.34), 0.02, MATS["rubber"], 10))
    p.append(box((0.30, 0.24, 0.02), (-1.15, 0.05, 1.06), rot=(0, 0, -0.12),
                 mat_name=MATS["paper"], bevel=0.004))
    p.append(box((0.24, 0.20, 0.02), (-1.10, 0.04, 1.08), rot=(0, 0, 0.06),
                 mat_name=MATS["paper"], bevel=0.004))
    # Franges de perill al frontal i molles
    p.extend(B.hazard_stripes((0, -0.445, 0.30), 2.0, 0.14, 0.02, 9))
    p.append(box((0.60, 0.03, 0.22), (0.92, -0.442, 0.54), mat_name=MATS["black"], bevel=0.006))
    p.append(box((0.42, 0.03, 0.10), (-0.78, -0.445, 0.68), mat_name=MATS["rust"], bevel=0.008))
    return finish_asset(p, "BK_SecurityDesk")


# ---------------------------------------------------------------------------
# 2. Armariet metàl·lic
# ---------------------------------------------------------------------------
def bk_locker():
    p = []
    p.append(box((0.54, 0.56, 0.08), (0, 0, 0.04), mat_name=MATS["iron"], bevel=0.015))
    p.append(box((0.52, 0.52, 1.98), (0, 0, 1.07), mat_name=MATS["green"], bevel=0.025))
    p.append(box((0.56, 0.56, 0.055), (0, 0, 2.07), mat_name=MATS["steel"], bevel=0.015))
    # Porta amb plafó rebaixat
    p.append(box((0.46, 0.035, 1.84), (0, -0.268, 1.07), mat_name=MATS["green"], bevel=0.015))
    p.append(box((0.38, 0.02, 1.70), (0, -0.292, 1.07), mat_name=MATS["green"], bevel=0.01))
    # Reixes de ventilació superior i inferior
    for z0 in (1.78, 0.34):
        for i in range(4):
            p.append(box((0.28, 0.025, 0.028), (0, -0.305, z0 + i * 0.05),
                         mat_name=MATS["black"], bevel=0.004))
    # Pany, frontissa i xapa
    p.append(box((0.055, 0.05, 0.16), (0.17, -0.31, 1.06), mat_name=MATS["steel"], bevel=0.012))
    p.append(cylinder(0.022, 0.06, (0.17, -0.33, 1.02), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["chrome"], segments=10))
    for sz in (0.38, 1.05, 1.74):
        p.append(box((0.045, 0.045, 0.14), (-0.235, -0.295, sz), mat_name=MATS["iron"], bevel=0.01))
    p.append(box((0.20, 0.02, 0.10), (-0.05, -0.307, 1.50), mat_name=MATS["yellow"], bevel=0.004))
    p.append(box((0.13, 0.02, 0.04), (-0.05, -0.31, 1.50), mat_name=MATS["black"], bevel=0.002))
    p.append(box((0.46, 0.02, 0.14), (0, -0.287, 0.14), mat_name=MATS["rust"], bevel=0.006))
    return finish_asset(p, "BK_Locker")


# ---------------------------------------------------------------------------
# 3. Armer de paret/sòl
# ---------------------------------------------------------------------------
def bk_weapon_rack():
    p = []
    p.append(box((1.66, 0.48, 0.09), (0, 0, 0.045), mat_name=MATS["iron"], bevel=0.015))
    p.append(box((1.54, 0.06, 1.68), (0, 0.20, 0.92), mat_name=MATS["green"], bevel=0.02))
    for sx in (-0.74, 0.74):
        p.append(box((0.08, 0.42, 1.62), (sx, 0.0, 0.90), mat_name=MATS["green"], bevel=0.018))
        p.append(box((0.12, 0.44, 0.07), (sx, 0.0, 1.74), mat_name=MATS["steel"], bevel=0.012))
    # Prestatge superior i barra de bloqueig
    p.append(box((1.50, 0.40, 0.05), (0, 0.0, 1.46), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((1.46, 0.055, 0.055), (0, -0.225, 1.06), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((0.14, 0.08, 0.16), (0, -0.245, 1.06), mat_name=MATS["yellow"], bevel=0.015))
    p.append(B.ring_in_plane((0, -0.30, 1.02), (0, 1, 0), 0.05, 0.014, MATS["chrome"], 14))
    # Quatre fusells en posició vertical
    for i, fx in enumerate((-0.52, -0.17, 0.18, 0.53)):
        p.append(box((0.075, 0.06, 0.30), (fx, -0.10, 0.40), mat_name=MATS["wood"], bevel=0.018))
        p.append(box((0.095, 0.075, 0.24), (fx, -0.10, 0.66), mat_name=MATS["gun"], bevel=0.012))
        p.append(box((0.05, 0.13, 0.15), (fx, -0.055, 0.60), mat_name=MATS["gun"], bevel=0.01))
        p.append(box((0.04, 0.045, 0.40), (fx, -0.10, 0.97), mat_name=MATS["gun"], bevel=0.008))
        p.append(cylinder(0.022, 0.10, (fx, -0.10, 1.20), mat_name=MATS["steel"], segments=10))
        if i % 2 == 0:
            p.append(box((0.055, 0.065, 0.20), (fx, -0.10, 0.84), mat_name=MATS["gun"], bevel=0.012))
    # Caixes de munició al prestatge
    for i in range(3):
        p.append(box((0.34, 0.24, 0.14), (-0.46 + i * 0.42, 0.02, 1.56),
                     mat_name=MATS["green"], bevel=0.02))
        p.append(box((0.30, 0.02, 0.05), (-0.46 + i * 0.42, -0.105, 1.56),
                     mat_name=MATS["yellow"], bevel=0.004))
    p.extend(B.hazard_stripes((0, -0.235, 0.20), 1.30, 0.10, 0.02, 7))
    return finish_asset(p, "BK_WeaponRack")


# ---------------------------------------------------------------------------
# 4. Consola d'operador
# ---------------------------------------------------------------------------
def bk_console():
    p = []
    p.append(box((2.10, 0.72, 0.12), (0, 0, 0.06), mat_name=MATS["dark"], bevel=0.02))
    for sx in (-0.96, 0.96):
        p.append(box((0.10, 0.66, 0.78), (sx, 0, 0.48), mat_name=MATS["steel"], bevel=0.015))
    # Armari inferior amb portes
    p.append(box((1.84, 0.62, 0.68), (0, 0.0, 0.50), mat_name=MATS["green"], bevel=0.025))
    for i in range(3):
        cx = -0.60 + i * 0.60
        p.append(box((0.54, 0.03, 0.54), (cx, -0.325, 0.50), mat_name=MATS["green"], bevel=0.015))
        p.append(box((0.18, 0.03, 0.03), (cx + 0.12, -0.348, 0.56), mat_name=MATS["chrome"], bevel=0.006))
        for z in (0.32, 0.68):
            p.append(box((0.05, 0.03, 0.07), (cx - 0.22, -0.34, z), mat_name=MATS["iron"], bevel=0.008))
    # Tauler de comandament inclinat i respatller d'instruments
    p.append(box((2.36, 0.88, 0.08), (0, -0.02, 0.96), rot=(radians(4), 0, 0),
                 mat_name=MATS["steel"], bevel=0.02))
    p.append(box((2.28, 0.28, 0.56), (0, 0.28, 1.22), mat_name=MATS["green"], bevel=0.025))
    p.append(box((2.16, 0.04, 0.46), (0, 0.125, 1.23), mat_name=MATS["iron"], bevel=0.012))
    # Pantalles i instruments al respatller
    for i, sx in enumerate((-0.72, 0.0, 0.72)):
        if i == 1:
            p.append(box((0.52, 0.075, 0.38), (sx, 0.155, 1.27), mat_name=MATS["iron"], bevel=0.02))
            p.append(box((0.44, 0.025, 0.30), (sx, 0.112, 1.27), mat_name=MATS["screen_a"], bevel=0.006))
        else:
            p.append(box((0.56, 0.06, 0.36), (sx, 0.155, 1.26), mat_name=MATS["gun"], bevel=0.02))
            for k in range(3):
                p.append(cylinder(0.075, 0.045, (sx - 0.17 + k * 0.17, 0.115, 1.27),
                                  rot=(pi * 0.5, 0, 0), mat_name=MATS["chrome"], segments=16))
                p.append(cylinder(0.060, 0.02, (sx - 0.17 + k * 0.17, 0.088, 1.27),
                                  rot=(pi * 0.5, 0, 0), mat_name=MATS["paper"], segments=14))
                p.append(box((0.008, 0.01, 0.06), (sx - 0.17 + k * 0.17, 0.074, 1.28),
                             rot=(0, 0, -0.4 + k * 0.45), mat_name=MATS["black"], bevel=0.001))
            p.append(box((0.38, 0.03, 0.06), (sx, 0.10, 1.03), mat_name=MATS["yellow"], bevel=0.008))
    # Teclat, ratolí, botons i palanques
    p.append(box((0.62, 0.22, 0.035), (-0.42, -0.16, 1.02), mat_name=MATS["black"], bevel=0.01))
    for r in range(3):
        p.append(box((0.54, 0.04, 0.012), (-0.42, -0.23 + r * 0.06, 1.04),
                     mat_name=MATS["iron"], bevel=0.002))
    p.append(box((0.14, 0.18, 0.04), (0.12, -0.10, 1.03), mat_name=MATS["green"], bevel=0.02))
    for i in range(5):
        mat = MATS["amber"] if i % 2 == 0 else MATS["red"]
        p.append(box((0.08, 0.06, 0.045), (0.38 + (i % 3) * 0.13, -0.22 + (i // 3) * 0.13, 1.06),
                     mat_name=mat, bevel=0.008))
    for i in range(3):
        p.append(bar3((0.74 + i * 0.09, -0.10, 1.00), (0.76 + i * 0.09, -0.22, 1.16),
                      0.025, 0.025, MATS["chrome"], 0.006, "Palanca"))
        p.append(sphere(0.035, (0.76 + i * 0.09, -0.22, 1.17), mat_name=MATS["black"], segments=12, rings=6))
    # Franges de perill, cablejat i molles
    p.extend(B.hazard_stripes((0, -0.335, 0.84), 2.30, 0.07, 0.025, 11))
    for i in range(4):
        cx = -0.9 + i * 0.6
        cur = [(cx, 0.32, 0.28), (cx + 0.1, 0.48, 0.14), (cx + 0.3, 0.52, 0.10), (cx + 0.5, 0.48, 0.06)]
        for k in range(3):
            p.append(B.cyl_between(cur[k], cur[k + 1], 0.035, MATS["rubber"], 10))
    p.append(box((0.90, 0.02, 0.14), (-0.52, -0.348, 0.24), mat_name=MATS["rust"], bevel=0.005))
    return finish_asset(p, "BK_Console")


# ---------------------------------------------------------------------------
# 5. Cadira d'operador giratòria
# ---------------------------------------------------------------------------
def bk_operator_chair():
    p = []
    for i in range(5):
        a = tau * i / 5.0 + 0.2
        tip = (cos(a) * 0.27, sin(a) * 0.27, 0.08)
        p.append(bar3((0, 0, 0.10), tip, 0.04, 0.04, MATS["gun"], 0.008, "RadiCadira"))
        p.extend(B.caster((tip[0], tip[1], 0.05), 0.05, 0.035, MATS["rubber"], MATS["steel"]))
    p.append(cylinder(0.04, 0.34, (0, 0, 0.28), mat_name=MATS["steel"], segments=16))
    p.append(cylinder(0.07, 0.06, (0, 0, 0.44), mat_name=MATS["iron"], segments=16))
    # Seient i respatller encoixinats
    p.append(box((0.48, 0.46, 0.09), (0, -0.02, 0.52), mat_name=MATS["rubber"], bevel=0.035, segs=2))
    p.append(box((0.46, 0.44, 0.035), (0, -0.02, 0.47), mat_name=MATS["steel"], bevel=0.015))
    p.append(bar3((0, 0.18, 0.50), (0, 0.24, 0.68), 0.05, 0.05, MATS["steel"], 0.008, "SuportEsquena"))
    p.append(box((0.44, 0.08, 0.44), (0, 0.25, 0.86), rot=(radians(-8), 0, 0),
                 mat_name=MATS["rubber"], bevel=0.035, segs=2))
    p.append(box((0.48, 0.035, 0.46), (0, 0.295, 0.86), rot=(radians(-8), 0, 0),
                 mat_name=MATS["green"], bevel=0.012))
    # Reposabraços
    for sx in (-0.28, 0.28):
        p.append(bar3((sx, 0.04, 0.50), (sx, 0.02, 0.72), 0.035, 0.035, MATS["steel"], 0.007, "Brac"))
        p.append(box((0.07, 0.30, 0.045), (sx, -0.06, 0.74), mat_name=MATS["rubber"], bevel=0.015))
        p.append(bar3((sx, 0.10, 0.72), (sx, 0.22, 0.86), 0.03, 0.03, MATS["steel"], 0.006, "Brac2"))
    p.append(box((0.30, 0.04, 0.05), (0, 0.22, 0.86), mat_name=MATS["green"], bevel=0.01))
    return finish_asset(p, "BK_OperatorChair")


# ---------------------------------------------------------------------------
# 6. Rack de servidors
# ---------------------------------------------------------------------------
def bk_server_rack():
    p = []
    p.append(box((0.68, 0.68, 0.08), (0, 0, 0.04), mat_name=MATS["iron"], bevel=0.012))
    p.append(box((0.64, 0.62, 2.02), (0, 0.04, 1.09), mat_name=MATS["gun"], bevel=0.025))
    p.append(box((0.68, 0.66, 0.06), (0, 0.04, 2.13), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((0.58, 0.03, 1.88), (0, -0.275, 1.09), mat_name=MATS["black"], bevel=0.008))
    # Unitats de servidor
    for i in range(10):
        z = 0.29 + i * 0.165
        p.append(box((0.54, 0.035, 0.125), (0, -0.295, z), mat_name=MATS["green"] if i % 3 else MATS["gun"],
                     bevel=0.008))
        for k in range(4):
            p.append(box((0.055, 0.015, 0.07), (-0.20 + k * 0.085, -0.318, z),
                         mat_name=MATS["black"], bevel=0.002))
        # LEDs d'estat
        for k in range(3):
            led = MATS["greenl"] if (i + k) % 4 else (MATS["amber"] if (i + k) % 3 else MATS["red"])
            p.append(box((0.022, 0.015, 0.022), (0.19 + k * 0.035, -0.319, z + 0.025),
                         mat_name=led, bevel=0.001))
        p.append(box((0.03, 0.025, 0.07), (0.26, -0.318, z), mat_name=MATS["chrome"], bevel=0.004))
    # Laterals, ventilació i cablejat posterior
    for sx in (-0.33, 0.33):
        for z in (0.55, 1.15, 1.75):
            p.append(box((0.025, 0.34, 0.28), (sx, 0.04, z), mat_name=MATS["black"], bevel=0.004))
    p.append(cylinder(0.18, 0.05, (0, 0.04, 2.16), mat_name=MATS["steel"], segments=20))
    p.append(cylinder(0.12, 0.06, (0, 0.04, 2.17), mat_name=MATS["black"], segments=16))
    for i in range(6):
        p.append(B.cyl_between((-0.20 + i * 0.08, 0.38, 0.30),
                               (-0.24 + i * 0.08, 0.43, 2.05), 0.025, MATS["rubber"], 8))
    p.append(box((0.50, 0.02, 0.10), (0, -0.322, 2.02), mat_name=MATS["yellow"], bevel=0.004))
    p.append(box((0.36, 0.02, 0.06), (0, -0.324, 2.02), mat_name=MATS["black"], bevel=0.002))
    p.append(box((0.42, 0.03, 0.16), (0.06, -0.32, 0.14), mat_name=MATS["rust"], bevel=0.006))
    return finish_asset(p, "BK_ServerRack")


# ---------------------------------------------------------------------------
# 7. Tauler d'estat de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def bk_status_board():
    p = []
    p.append(box((2.44, 0.10, 1.38), (0, -0.05, 0), mat_name=MATS["steel"], bevel=0.022))
    p.append(box((2.28, 0.045, 1.22), (0, -0.115, 0), mat_name=MATS["green"], bevel=0.015))
    # Graella de rails i llums d'estat
    for r in range(5):
        z = -0.44 + r * 0.22
        p.append(box((2.08, 0.035, 0.045), (0, -0.15, z), mat_name=MATS["gun"], bevel=0.008))
        for i in range(10):
            x = -0.90 + i * 0.20
            mat = MATS["greenl"] if (i + r * 3) % 5 < 2 else (
                MATS["amber"] if (i + r) % 4 == 0 else MATS["red"])
            p.append(box((0.055, 0.03, 0.035), (x, -0.178, z + 0.04), mat_name=mat, bevel=0.006))
            p.append(box((0.08, 0.025, 0.05), (x, -0.172, z - 0.04), mat_name=MATS["paper"], bevel=0.004))
    # Línies de mapa i marcadors
    for i in range(4):
        p.append(box((0.022, 0.03, 0.92), (-0.70 + i * 0.46, -0.166, 0.02), mat_name=MATS["yellow"], bevel=0.003))
    for i in range(3):
        p.append(box((1.9, 0.03, 0.02), (0, -0.168, -0.26 + i * 0.26), mat_name=MATS["yellow"], bevel=0.003))
    # Buidor inferior, canal de cables i cargols
    p.append(box((2.20, 0.16, 0.06), (0, -0.17, -0.72), mat_name=MATS["gun"], bevel=0.015))
    for sx in (-0.7, 0.0, 0.7):
        p.append(cylinder(0.032, 0.20, (sx, -0.19, -0.72), rot=(0, pi * 0.5, 0),
                          mat_name=MATS["paper"], segments=10))
    p.extend(B.hazard_stripes((0, -0.132, 0.62), 2.26, 0.06, 0.02, 11))
    for sx in (-1.13, 1.13):
        for sz in (-0.59, 0.59):
            p.append(cylinder(0.022, 0.025, (sx, -0.115, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=MATS["rust"], segments=8))
    for sx in (-0.8, 0.8):
        p.append(B.cyl_between((sx, -0.05, 0.68), (sx, -0.05, 0.95), 0.055, MATS["steel"], 12))
        p.extend(B.flange((sx, -0.05, 0.92), (0, 0, 1), 0.085, 0.04, MATS["iron"], 4, 0.014))
    return finish_asset(p, "BK_StatusBoard")


# ---------------------------------------------------------------------------
# 8. Màquina de l'Inhibidor de Drons (hero)
# ---------------------------------------------------------------------------
def bk_inhibitor_machine():
    p = []
    # Basament escalonat de formigó i bancada
    p.append(box((5.20, 1.96, 0.22), (0, 0, 0.11), mat_name=MATS["conc"], bevel=0.035))
    p.append(box((4.86, 1.70, 0.11), (0, 0, 0.27), mat_name=MATS["steel"], bevel=0.02))
    p.extend(B.hazard_stripes((0, -0.995, 0.13), 4.3, 0.10, 0.03, 17))
    p.extend(B.hazard_stripes((0, 0.995, 0.13), 4.3, 0.10, 0.03, 17))
    for sx in (-2.38, 2.38):
        for sy in (-0.72, 0.72):
            p.append(cylinder(0.075, 0.06, (sx, sy, 0.33), mat_name=MATS["rust"], segments=12))
    # Nucli central: pedestal, columna emissiva i gàbia de nervis
    p.append(cylinder(0.92, 0.26, (0, 0, 0.46), mat_name=MATS["iron"], segments=28, bevel=0.025))
    p.append(cylinder(0.62, 0.20, (0, 0, 0.64), mat_name=MATS["green"], segments=28, bevel=0.02))
    p.append(cylinder(0.34, 1.90, (0, 0, 1.66), mat_name=MATS["icore"], segments=28, bevel=0.02))
    for sx in (-0.17, 0.0, 0.17):
        p.append(box((0.025, 0.035, 1.78), (sx, -0.345, 1.66), mat_name=MATS["yellow"], bevel=0.004))
    for i in range(8):
        a = tau * i / 8.0
        x = cos(a) * 0.69
        y = sin(a) * 0.69
        p.append(box((0.14, 0.17, 2.02), (x, y, 1.66), rot=(0, 0, a + pi * 0.5),
                     mat_name=MATS["gun"] if i % 2 == 0 else MATS["rust"], bevel=0.02))
    for z in (0.94, 1.33, 1.72, 2.11, 2.50):
        p.append(B.ring_in_plane((0, 0, z), (0, 0, 1), 0.80, 0.082, MATS["iband"], 28, 10))
    # Corona superior
    p.append(cylinder(0.86, 0.16, (0, 0, 2.70), mat_name=MATS["green"], segments=28, bevel=0.02))
    p.append(lathe([(0.82, 2.78), (0.66, 2.92), (0.34, 3.01), (0.0, 3.04)],
                   mat_name=MATS["green"], segments=28, loc=(0, 0, 0)))
    p.append(cylinder(0.20, 0.12, (0, 0, 3.01), mat_name=MATS["amber"], segments=18))
    p.append(B.ring_in_plane((0, 0, 2.78), (0, 0, 1), 0.84, 0.035, MATS["steel"], 28))
    # Bateries laterals de condensadors
    for sx in (-2.02, 2.02):
        p.append(box((1.10, 1.46, 0.24), (sx, 0, 0.12), mat_name=MATS["conc"], bevel=0.025))
        p.append(box((0.94, 1.12, 2.14), (sx, 0, 1.31), mat_name=MATS["green"], bevel=0.04))
        p.append(box((0.98, 1.16, 0.12), (sx, 0, 2.42), mat_name=MATS["steel"], bevel=0.02))
        p.append(box((0.74, 0.05, 1.66), (sx, -0.575, 1.30), mat_name=MATS["iron"], bevel=0.018))
        for z in (0.68, 1.24, 1.80):
            p.append(box((0.58, 0.035, 0.15), (sx, -0.607, z), mat_name=MATS["ipanel"], bevel=0.012))
            p.append(box((0.66, 0.025, 0.04), (sx, -0.60, z + 0.11), mat_name=MATS["steel"], bevel=0.008))
        p.extend(B.hazard_stripes((sx, -0.585, 0.38), 0.82, 0.12, 0.03, 7))
        # Aletes de refrigeració a la cara exterior
        outer = sx + (0.53 if sx > 0 else -0.53)
        for i in range(9):
            p.append(box((0.10, 0.055, 1.52), (outer, -0.44 + i * 0.11, 1.28),
                         mat_name=MATS["gun"], bevel=0.012))
        # Braços de subjecció al nucli
        for z in (1.10, 2.02):
            p.append(box((1.10, 0.30, 0.20), (sx * 0.62, 0, z), mat_name=MATS["iron"], bevel=0.02))
            p.append(box((0.80, 0.10, 0.08), (sx * 0.62, 0, z + 0.10), mat_name=MATS["steel"], bevel=0.012))
        # Fanals d'alerta i conductes posteriors
        p.append(cylinder(0.11, 0.12, (sx, 0.32, 2.54), mat_name=MATS["red"], segments=16))
        p.append(cylinder(0.14, 0.06, (sx, 0.32, 2.46), mat_name=MATS["iron"], segments=16))
        p.append(cyl_between((sx, 0.42, 2.38), (sx, 0.72, 2.25), 0.10, MATS["steel"], 16))
        p.append(cyl_between((sx, 0.72, 2.25), (sx, 0.78, 0.35), 0.10, MATS["rust"], 16))
        p.append(cyl_between((sx * 0.74, -0.18, 0.62), (sx * 0.98, -0.55, 0.34), 0.075, MATS["rubber"], 14))
    # Conductes d'enllaç entre bateries i nucli
    for sy in (-0.28, 0.22):
        for z in (0.76, 2.20):
            p.append(cyl_between((-1.55, sy, z), (1.55, sy, z), 0.07,
                                 MATS["rubber"] if sy < 0 else MATS["rust"], 14))
    # Panell frontal de control
    p.append(box((2.50, 0.44, 0.56), (0, -0.94, 0.60), mat_name=MATS["green"], bevel=0.035))
    p.append(box((2.38, 0.50, 0.08), (0, -0.90, 0.93), rot=(radians(10), 0, 0),
                 mat_name=MATS["steel"], bevel=0.02))
    p.append(box((2.15, 0.06, 0.36), (0, -1.16, 0.63), mat_name=MATS["iron"], bevel=0.015))
    for sx in (-0.78, -0.26, 0.26, 0.78):
        p.append(cylinder(0.085, 0.045, (sx, -1.195, 0.64), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["chrome"], segments=16))
        p.append(cylinder(0.068, 0.02, (sx, -1.222, 0.64), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["icore"] if abs(sx) < 0.5 else MATS["paper"], segments=14))
        p.append(box((0.008, 0.01, 0.07), (sx, -1.236, 0.65), rot=(0, 0, 0.45 if sx > 0 else -0.45),
                     mat_name=MATS["black"], bevel=0.001))
    p.extend(B.hazard_stripes((0, -1.17, 0.34), 2.20, 0.11, 0.03, 11))
    for sx in (-0.55, 0.55):
        p.append(cyl_between((sx, -0.92, 0.30), (sx - (0.1 if sx < 0 else -0.1), -1.05, 0.12),
                             0.08, MATS["rubber"], 12))
    p.append(box((0.90, 0.03, 0.18), (-1.62, -1.03, 0.56), mat_name=MATS["rust"], bevel=0.008))
    return finish_asset(p, "BK_InhibitorMachine")


# ---------------------------------------------------------------------------
# 9. Generador dièsel sobre bancada
# ---------------------------------------------------------------------------
def bk_generator_unit():
    p = []
    # Bancada d'acer i travesses
    p.append(box((3.04, 1.14, 0.14), (0, 0, 0.07), mat_name=MATS["iron"], bevel=0.02))
    for sx in (-1.30, 1.30):
        for sy in (-0.40, 0.40):
            p.append(box((0.22, 0.20, 0.12), (sx, sy, 0.20), mat_name=MATS["steel"], bevel=0.015))
    # Motor: bloc, culata i carter
    p.append(box((1.42, 0.82, 0.74), (-0.34, 0, 0.80), mat_name=MATS["green"], bevel=0.035))
    p.append(box((1.28, 0.56, 0.18), (-0.34, 0, 1.24), mat_name=MATS["gun"], bevel=0.03))
    p.append(box((1.20, 0.44, 0.06), (-0.34, 0, 1.35), mat_name=MATS["steel"], bevel=0.015))
    for i in range(6):
        p.append(cylinder(0.055, 0.03, (-0.80 + i * 0.185, -0.24, 1.38),
                          mat_name=MATS["chrome"], segments=10))
        p.append(cylinder(0.055, 0.03, (-0.80 + i * 0.185, 0.24, 1.38),
                          mat_name=MATS["chrome"], segments=10))
    p.append(box((1.30, 0.86, 0.16), (-0.34, 0, 0.44), mat_name=MATS["green"], bevel=0.03))
    # Alternador a l'esquerra
    p.append(cylinder(0.29, 0.58, (-1.20, 0, 0.76), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["gun"], segments=24, bevel=0.025))
    for i in range(5):
        p.append(cylinder(0.315, 0.03, (-1.42 + i * 0.11, 0, 0.76), rot=(0, pi * 0.5, 0),
                          mat_name=MATS["green"], segments=20))
    p.append(box((0.24, 0.38, 0.32), (-0.88, 0, 0.76), mat_name=MATS["iron"], bevel=0.025))
    # Radiador a la dreta amb reixeta i ventilador
    p.append(box((0.20, 0.96, 1.04), (1.22, 0, 0.84), mat_name=MATS["gun"], bevel=0.025))
    for i in range(9):
        p.append(box((0.035, 0.88, 0.045), (1.335, 0, 0.39 + i * 0.11),
                     mat_name=MATS["iron"], bevel=0.006))
    p.append(B.ring_in_plane((1.35, 0, 0.84), (1, 0, 0), 0.34, 0.04, MATS["green"], 24))
    p.append(cylinder(0.12, 0.10, (1.31, 0, 0.84), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["steel"], segments=16))
    for i in range(5):
        a = tau * i / 5.0
        p.append(box((0.035, 0.28, 0.13), (1.29, cos(a) * 0.20, 0.84 + sin(a) * 0.20),
                     rot=(a, 0, 0), mat_name=MATS["steel"], bevel=0.01))
    p.append(box((0.24, 0.14, 0.26), (1.22, -0.50, 1.18), mat_name=MATS["green"], bevel=0.02))
    # Filtre d'aire, col·lector d'escapament i xemeneia
    p.append(cylinder(0.16, 0.50, (0.47, 0.34, 1.16), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["green"], segments=20, bevel=0.02))
    p.append(box((0.10, 0.12, 0.26), (0.25, 0.34, 1.16), mat_name=MATS["iron"], bevel=0.02))
    p.append(cylinder(0.075, 1.32, (0.50, -0.42, 1.28), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["rust"], segments=16))
    p.append(cyl_between((0.50, -0.42, 1.32), (0.50, -0.32, 1.68), 0.075, MATS["rust"], 16))
    p.append(cyl_between((0.50, -0.32, 1.68), (-0.50, -0.32, 1.68), 0.075, MATS["rust"], 16))
    p.append(cylinder(0.085, 0.92, (-0.50, -0.32, 2.12), mat_name=MATS["rust"], segments=16))
    p.append(cylinder(0.12, 0.42, (-0.50, -0.32, 1.78), mat_name=MATS["steel"], segments=16))
    p.append(lathe([(0.12, 0.0), (0.14, 0.05), (0.05, 0.12), (0.0, 0.14)],
                   mat_name=MATS["iron"], segments=16, loc=(-0.50, -0.32, 2.56)))
    # Dipòsit de combustible integrat, bateria i filtres
    p.append(box((1.92, 0.94, 0.22), (-0.40, 0, 0.31), mat_name=MATS["green"], bevel=0.025))
    p.append(cylinder(0.06, 0.08, (-1.12, -0.30, 0.45), mat_name=MATS["steel"], segments=12))
    p.append(box((0.42, 0.24, 0.28), (-1.14, -0.44, 0.64), mat_name=MATS["black"], bevel=0.02))
    p.append(cylinder(0.025, 0.08, (-1.22, -0.44, 0.80), mat_name=MATS["red"], segments=10))
    p.append(cylinder(0.025, 0.08, (-1.06, -0.44, 0.80), mat_name=MATS["steel"], segments=10))
    for i in range(2):
        p.append(cylinder(0.075, 0.30, (-0.55 + i * 0.26, -0.49, 0.72),
                          rot=(pi * 0.5, 0, 0), mat_name=MATS["amber"] if i == 0 else MATS["green"], segments=16))
    # Quadre de control frontal
    p.append(box((0.56, 0.16, 0.56), (0.30, -0.59, 1.02), mat_name=MATS["green"], bevel=0.025))
    p.append(box((0.46, 0.03, 0.44), (0.30, -0.685, 1.02), mat_name=MATS["iron"], bevel=0.012))
    p.append(box((0.26, 0.02, 0.16), (0.22, -0.707, 1.11), mat_name=MATS["screen_a"], bevel=0.006))
    for i in range(4):
        p.append(cylinder(0.028, 0.035, (0.18 + (i % 2) * 0.12, -0.708, 1.00 - (i // 2) * 0.11),
                          rot=(pi * 0.5, 0, 0), mat_name=MATS["amber"] if i % 2 else MATS["chrome"], segments=10))
    for i in range(3):
        p.append(box((0.04, 0.03, 0.09), (0.36 + i * 0.05, -0.71, 0.88), mat_name=MATS["black"], bevel=0.006))
    p.extend(B.hazard_stripes((0, -0.565, 0.22), 1.9, 0.10, 0.03, 9))
    p.append(box((0.90, 0.025, 0.20), (0.80, -0.575, 0.52), mat_name=MATS["rust"], bevel=0.008))
    return finish_asset(p, "BK_GeneratorUnit")


# ---------------------------------------------------------------------------
# 10. Dipòsit de combustible horitzontal
# ---------------------------------------------------------------------------
def bk_fuel_tank():
    p = []
    # Suports i falques
    for sx in (-0.76, 0.76):
        p.append(box((0.30, 0.94, 0.34), (sx, 0, 0.17), mat_name=MATS["conc"], bevel=0.02))
        p.append(box((0.22, 0.80, 0.10), (sx, 0, 0.38), mat_name=MATS["iron"], bevel=0.015))
        p.append(B.ring_in_plane((sx, 0, 0.86), (1, 0, 0), 0.555, 0.032, MATS["steel"], 28, 8))
    # Cilindre i casquets
    p.append(cylinder(0.54, 2.30, (0, 0, 0.86), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["green"], segments=28, bevel=0.02))
    for sx in (-1.15, 1.15):
        p.append(sphere(0.54, (sx, 0, 0.86), mat_name=MATS["green"], scale=(0.30, 1, 1),
                        segments=24, rings=12))
        p.append(B.ring_in_plane((sx, 0, 0.86), (1, 0, 0), 0.545, 0.028, MATS["steel"], 28))
    for sx in (-0.38, 0.38):
        p.append(B.ring_in_plane((sx, 0, 0.86), (1, 0, 0), 0.55, 0.026, MATS["steel"], 28))
    # Boca d'home superior amb brida i cargols
    p.append(cylinder(0.25, 0.10, (0, 0, 1.43), mat_name=MATS["green"], segments=20))
    p.append(cylinder(0.29, 0.05, (0, 0, 1.50), mat_name=MATS["steel"], segments=24, bevel=0.012))
    p.extend(B.bolt_circle((0, 0, 1.53), (0, 0, 1), 0.25, 8, 0.025, 0.035, MATS["chrome"]))
    p.append(box((0.22, 0.06, 0.04), (0, 0, 1.56), mat_name=MATS["iron"], bevel=0.008))
    # Indicador de nivell frontal
    p.append(box((0.20, 0.08, 0.82), (0.55, -0.52, 0.92), mat_name=MATS["steel"], bevel=0.015))
    p.append(cylinder(0.045, 0.74, (0.55, -0.57, 0.92), mat_name=MATS["glass"], segments=14))
    for i in range(6):
        p.append(box((0.14, 0.02, 0.03), (0.55, -0.585, 0.56 + i * 0.14),
                     mat_name=MATS["yellow"] if i % 2 == 0 else MATS["black"], bevel=0.004))
    # Vàlvula de buidatge, tub i volant
    p.append(cyl_between((-0.55, -0.42, 0.56), (-0.55, -0.68, 0.56), 0.095, MATS["rust"], 16))
    p.extend(B.flange((-0.55, -0.68, 0.56), (0, 1, 0), 0.16, 0.06, MATS["steel"], 8))
    p.append(box((0.28, 0.24, 0.26), (-0.55, -0.62, 0.56), mat_name=MATS["green"], bevel=0.03))
    p.append(cyl_between((-0.55, -0.72, 0.56), (-0.55, -0.86, 0.56), 0.035, MATS["chrome"], 10))
    p.extend(B.handwheel((-0.55, -0.90, 0.56), (0, 1, 0), 0.19, MATS["yellow"], spokes=5))
    # Etiqueta de perill i molles
    p.append(box((0.46, 0.03, 0.30), (0.0, -0.51, 1.04), mat_name=MATS["yellow"], bevel=0.012))
    p.append(box((0.36, 0.02, 0.20), (0.0, -0.53, 1.04), mat_name=MATS["black"], bevel=0.006))
    p.append(prism_xz([(-0.10, 0.0), (0.10, 0.0), (0.0, 0.16)], 0.02, y=-0.545,
                      mat_name=MATS["yellow"], bevel=0.003, loc=(0.0, 0, 0.98)))
    p.append(cyl_between((-1.12, 0.18, 0.40), (-1.30, 0.30, 0.10), 0.06, MATS["rubber"], 12))
    p.append(box((0.70, 0.03, 0.18), (0.72, -0.46, 0.42), mat_name=MATS["rust"], bevel=0.008))
    return finish_asset(p, "BK_FuelTank")


# ---------------------------------------------------------------------------
# 11. Barril de combustible
# ---------------------------------------------------------------------------
def bk_fuel_barrel():
    p = B.barrel_parts(body_mat=MATS["green"], band_mat=MATS["yellow"],
                       cap_mat=MATS["gun"], hazard=True)
    p.append(box((0.22, 0.02, 0.16), (0.0, -0.297, 0.70), mat_name=MATS["yellow"], bevel=0.004))
    p.append(box((0.14, 0.02, 0.07), (0.0, -0.30, 0.72), mat_name=MATS["black"], bevel=0.003))
    return finish_asset(p, "BK_FuelBarrel")


# ---------------------------------------------------------------------------
# 12. Prestatgeria metàl·lica de magatzem
# ---------------------------------------------------------------------------
def bk_storage_rack():
    p = []
    # Muntants i travesses
    for sx in (-0.96, 0.96):
        for sy in (-0.27, 0.27):
            p.append(box((0.07, 0.07, 2.22), (sx, sy, 1.11), mat_name=MATS["steel"], bevel=0.012))
            p.append(box((0.11, 0.11, 0.04), (sx, sy, 0.02), mat_name=MATS["iron"], bevel=0.008))
    for z in (0.16, 0.72, 1.28, 1.82, 2.18):
        p.append(box((1.96, 0.60, 0.05), (0, 0, z), mat_name=MATS["green"], bevel=0.012))
        p.append(box((1.96, 0.04, 0.07), (0, -0.29, z - 0.02), mat_name=MATS["steel"], bevel=0.008))
        p.append(box((1.96, 0.04, 0.07), (0, 0.29, z - 0.02), mat_name=MATS["steel"], bevel=0.008))
    for sx in (-0.96, 0.96):
        for k in range(2):
            p.append(bar3((sx, 0.285, 0.20 + k * 1.0), (sx, 0.285, 1.15 + k * 1.0),
                          0.035, 0.025, MATS["iron"], 0.005, "Creuer"))
    # Contingut: caixes, bidons i eines
    p.append(box((0.62, 0.44, 0.36), (-0.56, 0.0, 0.38), mat_name=MATS["wood"], bevel=0.02))
    p.append(box((0.58, 0.40, 0.06), (-0.56, 0.0, 0.59), mat_name=MATS["iron"], bevel=0.01))
    p.append(box((0.20, 0.32, 0.40), (0.28, 0.02, 0.40), mat_name=MATS["green"], bevel=0.025))
    p.append(box((0.16, 0.06, 0.12), (0.28, -0.12, 0.64), mat_name=MATS["iron"], bevel=0.015))
    p.append(cylinder(0.045, 0.07, (0.34, 0.05, 0.63), mat_name=MATS["yellow"], segments=12))
    p.append(box((0.38, 0.36, 0.26), (0.62, 0.0, 0.33), mat_name=MATS["green"], bevel=0.02))
    p.append(box((0.30, 0.02, 0.08), (0.62, -0.185, 0.36), mat_name=MATS["yellow"], bevel=0.004))
    # Segon nivell: maletins i capses
    p.append(box((0.56, 0.44, 0.30), (-0.56, 0.0, 0.90), mat_name=MATS["green"], bevel=0.025))
    p.append(box((0.44, 0.30, 0.04), (-0.56, 0.0, 1.07), mat_name=MATS["iron"], bevel=0.012))
    p.append(box((0.34, 0.30, 0.24), (-0.56, 0.0, 1.20), mat_name=MATS["gun"], bevel=0.02))
    p.append(box((0.52, 0.38, 0.30), (0.28, 0.0, 0.90), mat_name=MATS["wood"], bevel=0.02))
    p.append(box((0.42, 0.34, 0.26), (0.68, 0.0, 0.88), mat_name=MATS["canvas"], bevel=0.035, segs=2))
    p.append(B.ring_in_plane((0.68, 0.0, 1.03), (0, 0, 1), 0.13, 0.035, MATS["rubber"], 18))
    # Tercer nivell: capses de municions i casc
    for i in range(3):
        p.append(box((0.46, 0.32, 0.22), (-0.62 + i * 0.56, 0.0, 1.42), mat_name=MATS["green"], bevel=0.02))
        p.append(box((0.40, 0.02, 0.07), (-0.62 + i * 0.56, -0.165, 1.42), mat_name=MATS["yellow"], bevel=0.004))
    for i in range(2):
        p.append(box((0.48, 0.34, 0.24), (-0.46 + i * 0.86, 0.0, 1.95), mat_name=MATS["canvas"], bevel=0.03))
    p.append(box((0.32, 0.30, 0.16), (0.58, 0.0, 1.92), mat_name=MATS["gun"], bevel=0.025))
    p.append(cylinder(0.02, 0.10, (0.58, -0.15, 1.94), rot=(pi * 0.5, 0, 0), mat_name=MATS["chrome"], segments=8))
    p.append(box((0.46, 0.02, 0.12), (-0.40, -0.31, 0.74), mat_name=MATS["paper"], bevel=0.004))
    p.append(box((0.28, 0.02, 0.06), (-0.40, -0.315, 0.75), mat_name=MATS["black"], bevel=0.002))
    return finish_asset(p, "BK_StorageRack")


# ---------------------------------------------------------------------------
# 13. Caixa de subministrament militar
# ---------------------------------------------------------------------------
def bk_supply_crate():
    p = []
    p.append(box((0.92, 0.58, 0.48), (0, 0, 0.27), mat_name=MATS["wood"], bevel=0.02))
    p.append(box((0.95, 0.61, 0.06), (0, 0, 0.54), mat_name=MATS["green"], bevel=0.015))
    for sx in (-0.43, 0.43):
        for sy in (-0.26, 0.26):
            for z in (0.09, 0.50):
                p.append(box((0.11, 0.11, 0.09), (sx, sy, z), mat_name=MATS["iron"], bevel=0.015))
    for sx in (-0.24, 0.24):
        p.append(box((0.06, 0.61, 0.50), (sx, 0, 0.28), mat_name=MATS["steel"], bevel=0.008))
    for sx in (-0.28, 0.28):
        p.append(box((0.12, 0.04, 0.11), (sx, -0.305, 0.46), mat_name=MATS["chrome"], bevel=0.01))
    for sx in (-0.47, 0.47):
        p.append(bar3((sx, -0.12, 0.40), (sx + (0.06 if sx > 0 else -0.06), 0.0, 0.46),
                      0.04, 0.035, MATS["steel"], 0.008, "NansaCapsa"))
    p.append(box((0.28, 0.02, 0.16), (0.16, -0.302, 0.26), mat_name=MATS["green"], bevel=0.004))
    p.append(box((0.20, 0.02, 0.05), (0.16, -0.31, 0.29), mat_name=MATS["yellow"], bevel=0.003))
    p.append(box((0.10, 0.02, 0.14), (0.16, -0.31, 0.23), mat_name=MATS["paper"], bevel=0.003))
    p.append(box((0.20, 0.02, 0.05), (-0.26, -0.30, 0.12), mat_name=MATS["white"], bevel=0.003))
    return finish_asset(p, "BK_SupplyCrate")


# ---------------------------------------------------------------------------
# 14. Caixa de municions d'acer
# ---------------------------------------------------------------------------
def bk_ammo_crate():
    p = []
    p.append(box((0.52, 0.28, 0.28), (0, 0, 0.15), mat_name=MATS["green"], bevel=0.02))
    p.append(box((0.55, 0.31, 0.055), (0, 0, 0.31), mat_name=MATS["green"], bevel=0.015))
    p.append(box((0.50, 0.26, 0.025), (0, 0, 0.345), mat_name=MATS["gun"], bevel=0.008))
    # Nansa superior, frontisses i tancaments
    p.append(bar3((-0.12, 0, 0.37), (-0.12, 0, 0.42), 0.035, 0.035, MATS["steel"], 0.006, "Nansa"))
    p.append(bar3((0.12, 0, 0.37), (0.12, 0, 0.42), 0.035, 0.035, MATS["steel"], 0.006, "Nansa"))
    p.append(cyl_between((-0.12, 0, 0.42), (0.12, 0, 0.42), 0.025, MATS["steel"], 12))
    for sx in (-0.17, 0.17):
        p.append(box((0.075, 0.05, 0.10), (sx, -0.155, 0.27), mat_name=MATS["chrome"], bevel=0.01))
        p.append(box((0.09, 0.045, 0.045), (sx, -0.165, 0.23), mat_name=MATS["steel"], bevel=0.008))
        p.append(box((0.08, 0.045, 0.06), (sx, 0.15, 0.31), mat_name=MATS["iron"], bevel=0.01))
    p.append(box((0.50, 0.02, 0.07), (0, -0.146, 0.15), mat_name=MATS["yellow"], bevel=0.004))
    p.append(box((0.44, 0.012, 0.03), (0, -0.158, 0.15), mat_name=MATS["black"], bevel=0.002))
    p.append(box((0.18, 0.02, 0.10), (-0.13, -0.148, 0.295), mat_name=MATS["paper"], bevel=0.004))
    p.append(box((0.24, 0.02, 0.08), (0.10, -0.15, 0.25), mat_name=MATS["black"], bevel=0.004))
    return finish_asset(p, "BK_AmmoCrate")


# ---------------------------------------------------------------------------
# 15. Banc d'acer i formigó del vestíbul
# ---------------------------------------------------------------------------
def bk_bench():
    p = []
    for sx in (-0.78, 0.78):
        p.append(box((0.18, 0.48, 0.42), (sx, 0.0, 0.21), mat_name=MATS["conc"], bevel=0.025))
        p.append(box((0.12, 0.50, 0.06), (sx, 0.0, 0.45), mat_name=MATS["steel"], bevel=0.012))
        p.append(box((0.08, 0.08, 0.48), (sx, 0.24, 0.70), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((1.86, 0.08, 0.07), (0, 0.02, 0.42), mat_name=MATS["steel"], bevel=0.012))
    for i in range(3):
        p.append(box((1.82, 0.15, 0.045), (0, -0.17 + i * 0.17, 0.51), mat_name=MATS["green"], bevel=0.015))
    for i in range(2):
        p.append(box((1.78, 0.05, 0.11), (0, 0.27, 0.70 + i * 0.15), mat_name=MATS["green"], bevel=0.015))
    p.append(cyl_between((-0.78, 0.27, 0.94), (0.78, 0.27, 0.94), 0.035, MATS["steel"], 14))
    p.append(box((1.80, 0.05, 0.06), (0, -0.33, 0.11), mat_name=MATS["rust"], bevel=0.008))
    return finish_asset(p, "BK_Bench")


# ---------------------------------------------------------------------------
# 16. Ràdio de comunicacions de sobretaula
# ---------------------------------------------------------------------------
def bk_radio_unit():
    p = []
    p.append(box((0.62, 0.36, 0.30), (0, 0, 0.16), mat_name=MATS["green"], bevel=0.025))
    p.append(box((0.58, 0.04, 0.26), (0, -0.185, 0.16), mat_name=MATS["iron"], bevel=0.015))
    # Altaveu
    p.append(cylinder(0.11, 0.035, (-0.15, -0.21, 0.16), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["black"], segments=20))
    p.append(B.ring_in_plane((-0.15, -0.23, 0.16), (0, 1, 0), 0.11, 0.018, MATS["steel"], 20))
    for i in range(4):
        p.append(box((0.16, 0.015, 0.016), (-0.15, -0.232, 0.10 + i * 0.04),
                     mat_name=MATS["iron"], bevel=0.003))
    # Dial, botons i interruptors
    p.append(box((0.22, 0.025, 0.12), (0.16, -0.21, 0.21), mat_name=MATS["screen_a"], bevel=0.006))
    for i in range(3):
        p.append(cylinder(0.028, 0.04, (0.08 + i * 0.08, -0.22, 0.10), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["chrome"], segments=12))
    for i in range(2):
        p.append(box((0.05, 0.035, 0.06), (0.05 + i * 0.08, -0.215, 0.25),
                     mat_name=MATS["amber"] if i == 0 else MATS["red"], bevel=0.008))
    # Micròfon amb cable espiral i antena
    p.append(box((0.08, 0.09, 0.24), (-0.36, -0.12, 0.18), mat_name=MATS["black"], bevel=0.025))
    p.append(cylinder(0.055, 0.07, (-0.36, -0.12, 0.33), mat_name=MATS["gun"], segments=14))
    for i in range(5):
        p.append(B.ring_in_plane((-0.32 + i * 0.03, -0.15, -0.02), (1, 0, 0), 0.035, 0.008,
                                 MATS["rubber"], 10, 6))
    p.append(cylinder(0.035, 0.08, (0.24, 0.08, 0.35), mat_name=MATS["steel"], segments=12))
    p.append(cyl_between((0.24, 0.08, 0.38), (0.24, 0.08, 0.96), 0.012, MATS["gun"], 8))
    p.append(sphere(0.02, (0.24, 0.08, 0.97), mat_name=MATS["steel"], segments=10, rings=5))
    p.append(box((0.30, 0.02, 0.06), (0.16, -0.21, 0.05), mat_name=MATS["yellow"], bevel=0.004))
    p.append(box((0.22, 0.02, 0.03), (0.16, -0.213, 0.05), mat_name=MATS["black"], bevel=0.002))
    return finish_asset(p, "BK_RadioUnit")


# ---------------------------------------------------------------------------
# 17. Quadre elèctric de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def bk_power_box():
    p = []
    p.append(box((0.86, 0.28, 1.15), (0, -0.14, 0), mat_name=MATS["green"], bevel=0.025))
    p.append(box((0.90, 0.06, 1.19), (0, -0.04, 0), mat_name=MATS["iron"], bevel=0.015))
    for sx in (-0.21, 0.21):
        p.append(box((0.39, 0.035, 1.02), (sx, -0.29, 0), mat_name=MATS["green"], bevel=0.015))
        p.append(box((0.07, 0.045, 0.16), (sx + 0.13, -0.31, 0.05), mat_name=MATS["chrome"], bevel=0.01))
        for sz in (-0.36, 0.36):
            p.append(box((0.05, 0.04, 0.10), (sx - 0.155, -0.30, sz), mat_name=MATS["iron"], bevel=0.008))
        for row in range(4):
            for k in range(3):
                p.append(box((0.07, 0.03, 0.09), (sx - 0.10 + k * 0.10, -0.315, -0.28 + row * 0.15),
                             mat_name=MATS["black"], bevel=0.008))
                p.append(box((0.035, 0.04, 0.035), (sx - 0.10 + k * 0.10, -0.328, -0.28 + row * 0.15),
                             mat_name=MATS["steel"], bevel=0.006))
    p.append(prism_xz([(-0.09, 0.0), (0.09, 0.0), (0.0, 0.16)], 0.025, y=-0.34,
                      mat_name=MATS["yellow"], bevel=0.004, loc=(0, 0, 0.26)))
    p.append(prism_xz([(-0.055, 0.03), (0.055, 0.03), (0.0, 0.12)], 0.015, y=-0.36,
                      mat_name=MATS["black"], bevel=0.002, loc=(0, 0, 0.26)))
    for sx, mat in ((-0.10, MATS["greenl"]), (0.0, MATS["amber"]), (0.10, MATS["red"])):
        p.append(cylinder(0.032, 0.04, (sx, -0.325, 0.48), rot=(pi * 0.5, 0, 0),
                          mat_name=mat, segments=12))
    for sx in (-0.24, 0.24):
        p.append(cyl_between((sx, -0.10, 0.57), (sx, -0.10, 0.86), 0.05, MATS["steel"], 12))
        p.extend(B.flange((sx, -0.10, 0.84), (0, 0, 1), 0.075, 0.035, MATS["iron"], 4, 0.013))
        p.append(cyl_between((sx, -0.10, -0.57), (sx, -0.10, -0.88), 0.05, MATS["steel"], 12))
        p.extend(B.flange((sx, -0.10, -0.86), (0, 0, 1), 0.075, 0.035, MATS["iron"], 4, 0.013))
    p.append(box((0.34, 0.02, 0.12), (0, -0.29, -0.50), mat_name=MATS["yellow"], bevel=0.004))
    p.append(box((0.24, 0.02, 0.06), (0, -0.30, -0.50), mat_name=MATS["black"], bevel=0.002))
    return finish_asset(p, "BK_PowerBox")


# ---------------------------------------------------------------------------
# 18. Llum de sostre industrial (origen al sostre, baixa cap a -Z)
# ---------------------------------------------------------------------------
def bk_ceiling_lamp():
    p = []
    p.append(box((1.36, 0.30, 0.12), (0, 0, -0.06), mat_name=MATS["gun"], bevel=0.02))
    p.append(box((1.40, 0.34, 0.04), (0, 0, -0.01), mat_name=MATS["steel"], bevel=0.012))
    for sx in (-0.60, 0.60):
        p.append(box((0.10, 0.22, 0.12), (sx, 0, 0.04), mat_name=MATS["iron"], bevel=0.015))
    for sy in (-0.075, 0.075):
        p.append(cylinder(0.038, 1.18, (0, sy, -0.16), rot=(0, pi * 0.5, 0),
                          mat_name=MATS["amber"], segments=14))
        for sx in (-0.60, 0.60):
            p.append(cylinder(0.055, 0.06, (sx, sy, -0.16), rot=(0, pi * 0.5, 0),
                              mat_name=MATS["steel"], segments=14))
    # Gàbia protectora de barres
    for sx in (-0.55, -0.33, -0.11, 0.11, 0.33, 0.55):
        p.append(bar3((sx, -0.16, -0.10), (sx, -0.14, -0.25), 0.016, 0.016, MATS["steel"], 0.003, "Reixa"))
        p.append(bar3((sx, 0.16, -0.10), (sx, 0.14, -0.25), 0.016, 0.016, MATS["steel"], 0.003, "Reixa"))
        p.append(box((0.018, 0.30, 0.018), (sx, 0, -0.25), mat_name=MATS["steel"], bevel=0.003))
    for sy in (-0.14, 0.14):
        p.append(box((1.14, 0.02, 0.02), (0, sy, -0.25), mat_name=MATS["steel"], bevel=0.004))
    p.append(box((0.34, 0.04, 0.06), (0.48, -0.17, -0.06), mat_name=MATS["yellow"], bevel=0.006))
    p.append(cylinder(0.04, 0.18, (-0.5, 0.10, 0.08), mat_name=MATS["rust"], segments=12))
    return finish_asset(p, "BK_CeilingLamp")


# ---------------------------------------------------------------------------
# 19. Llum d'emergència de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def bk_emergency_light():
    p = []
    p.append(box((0.64, 0.06, 0.32), (0, -0.03, 0), mat_name=MATS["iron"], bevel=0.018))
    p.append(box((0.54, 0.10, 0.24), (0, -0.10, 0), mat_name=MATS["gun"], bevel=0.02))
    for sx in (-0.17, 0.17):
        p.append(cylinder(0.095, 0.16, (sx, -0.19, 0.02), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["amber"] if sx < 0 else MATS["red"], segments=18))
        p.append(cylinder(0.105, 0.04, (sx, -0.27, 0.02), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["steel"], segments=18))
        p.append(B.ring_in_plane((sx, -0.28, 0.02), (0, 1, 0), 0.105, 0.016, MATS["steel"], 20))
        for dz in (-0.06, 0.0, 0.06):
            p.append(box((0.03, 0.025, 0.03), (sx, -0.295, 0.02 + dz),
                         mat_name=MATS["iron"], bevel=0.004))
    p.append(box((0.10, 0.035, 0.09), (0, -0.17, -0.08), mat_name=MATS["greenl"], bevel=0.01))
    p.append(cylinder(0.035, 0.16, (0.24, -0.03, 0.22), mat_name=MATS["steel"], segments=10))
    for sx in (-0.26, 0.26):
        for sz in (-0.12, 0.12):
            p.append(cylinder(0.02, 0.025, (sx, -0.07, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=MATS["chrome"], segments=8))
    p.append(box((0.28, 0.02, 0.06), (0, -0.155, -0.11), mat_name=MATS["yellow"], bevel=0.004))
    return finish_asset(p, "BK_EmergencyLight")


# ---------------------------------------------------------------------------
# 20. Ventilador de conducte (origen al pla de muntatge, front -Y)
# ---------------------------------------------------------------------------
def bk_ventilation_fan():
    p = []
    for sz in (-0.50, 0.50):
        p.append(box((1.06, 0.20, 0.10), (0, -0.10, sz), mat_name=MATS["gun"], bevel=0.018))
    for sx in (-0.48, 0.48):
        p.append(box((0.10, 0.20, 1.10), (sx, -0.10, 0), mat_name=MATS["gun"], bevel=0.018))
    for sx in (-0.48, 0.48):
        for sz in (-0.50, 0.50):
            p.append(box((0.16, 0.10, 0.16), (sx, -0.17, sz), mat_name=MATS["steel"], bevel=0.015))
            p.append(cylinder(0.028, 0.03, (sx, -0.235, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=MATS["rust"], segments=8))
    p.append(cylinder(0.44, 0.34, (0, -0.18, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["dark"], segments=28))
    p.append(B.ring_in_plane((0, -0.37, 0), (0, 1, 0), 0.45, 0.06, MATS["green"], 28))
    p.append(cylinder(0.13, 0.18, (0, -0.27, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["steel"], segments=18, bevel=0.02))
    for i in range(6):
        a = tau * i / 6.0
        px = cos(a) * 0.26
        pz = sin(a) * 0.26
        p.append(box((0.28, 0.035, 0.13), (px, -0.26, pz),
                     rot=(0.35, a + pi * 0.5, 0.45), mat_name=MATS["steel"], bevel=0.01))
    for dx in (-0.28, 0.0, 0.28):
        p.append(box((0.035, 0.035, 0.94), (dx, -0.45, 0), mat_name=MATS["rust"], bevel=0.006))
    for dz in (-0.28, 0.0, 0.28):
        p.append(box((0.94, 0.035, 0.035), (0, -0.465, dz), mat_name=MATS["rust"], bevel=0.006))
    p.append(B.ring_in_plane((0, -0.475, 0), (0, 1, 0), 0.34, 0.02, MATS["iron"], 24))
    p.extend(B.hazard_stripes((0, -0.205, -0.58), 0.76, 0.10, 0.02, 6))
    return finish_asset(p, "BK_VentilationFan")


# ---------------------------------------------------------------------------
# 21. Tram de conducte de ventilació (origen a la línia central; suports amunt)
# ---------------------------------------------------------------------------
def bk_vent_duct():
    p = []
    p.append(box((2.40, 0.52, 0.34), (0, 0, 0), mat_name=MATS["steel"], bevel=0.025))
    for sx in (-1.21, 1.21):
        p.append(box((0.06, 0.58, 0.40), (sx, 0, 0), mat_name=MATS["iron"], bevel=0.015))
        for sy in (-0.24, 0.24):
            for sz in (-0.16, 0.16):
                p.append(cylinder(0.022, 0.035, (sx, sy, sz), rot=(0, pi * 0.5, 0),
                                  mat_name=MATS["rust"], segments=8))
    for sx in (-0.60, 0.0, 0.60):
        p.append(box((0.045, 0.56, 0.38), (sx, 0, 0), mat_name=MATS["steel"], bevel=0.012))
    for sx in (-0.80, 0.80):
        for sy in (-0.20, 0.20):
            p.append(box((0.035, 0.035, 0.32), (sx, sy, 0.32), mat_name=MATS["iron"], bevel=0.006))
        p.append(box((0.06, 0.52, 0.04), (sx, 0, 0.47), mat_name=MATS["iron"], bevel=0.008))
    p.extend(B.hazard_stripes((0.0, -0.27, 0.0), 0.66, 0.16, 0.02, 6))
    p.append(box((0.42, 0.02, 0.14), (0.0, -0.268, -0.18), mat_name=MATS["yellow"], bevel=0.005))
    p.append(box((0.30, 0.02, 0.07), (0.0, -0.278, -0.18), mat_name=MATS["black"], bevel=0.003))
    p.append(box((0.80, 0.03, 0.16), (-0.40, 0.265, 0.0), mat_name=MATS["rust"], bevel=0.008))
    return finish_asset(p, "BK_VentDuct")


# ---------------------------------------------------------------------------
# 22. Escala d'acer del búnker
# ---------------------------------------------------------------------------
def bk_ladder():
    p = B.ladder_parts(height=3.20, rail_mat=MATS["steel"], rung_mat=MATS["rust"], width=0.44)
    for sx in (-0.22, 0.22):
        p.append(box((0.12, 0.12, 0.04), (sx, 0, 0.02), mat_name=MATS["iron"], bevel=0.008))
    p.extend(B.hazard_stripes((0, -0.055, 1.25), 0.40, 0.10, 0.02, 4))
    return finish_asset(p, "BK_Ladder")


# ---------------------------------------------------------------------------
# 23. Safata de cables del búnker (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def bk_cable_tray():
    p = B.cable_tray_parts(length=2.2, steel=MATS["steel"],
                           cables=(MATS["rubber"], MATS["rust"], MATS["rubber"]))
    return finish_asset(p, "BK_CableTray")


# ---------------------------------------------------------------------------
# 24. Canonades de paret del búnker (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def bk_wall_pipe():
    p = B.wall_pipe_parts(length=2.4, pipe_a=MATS["rust"], pipe_b=MATS["steel"],
                          bracket=MATS["gun"], wheel_mat=MATS["yellow"])
    return finish_asset(p, "BK_WallPipe")


# ---------------------------------------------------------------------------
# 25. Runa de formigó del búnker
# ---------------------------------------------------------------------------
def bk_rubble_pile():
    p = B.rubble_parts(seed=89, count=11, mats=(MATS["conc"], MATS["dark"], MATS["wet"]),
                       rebar_mat=MATS["rust"], size_scale=0.82)
    return finish_asset(p, "BK_RubblePile")


# ---------------------------------------------------------------------------
# 26. Terminal de control de l'Inhibidor (interactiu, hero)
# ---------------------------------------------------------------------------
def bk_control_terminal():
    p = []
    p.append(box((1.52, 0.64, 0.10), (0, 0, 0.05), mat_name=MATS["dark"], bevel=0.02))
    for sx in (-0.62, 0.62):
        p.append(box((0.12, 0.56, 0.08), (sx, 0, 0.14), mat_name=MATS["steel"], bevel=0.015))
    p.append(box((0.96, 0.48, 0.74), (0, 0.02, 0.52), mat_name=MATS["green"], bevel=0.035))
    p.append(box((0.86, 0.035, 0.62), (0, -0.225, 0.52), mat_name=MATS["green"], bevel=0.018))
    p.append(box((0.74, 0.02, 0.48), (0, -0.246, 0.52), mat_name=MATS["green"], bevel=0.01))
    for z in (0.20, 0.84):
        p.append(box((0.05, 0.04, 0.08), (-0.38, -0.255, z), mat_name=MATS["iron"], bevel=0.008))
    p.append(box((0.18, 0.035, 0.03), (0.24, -0.262, 0.64), mat_name=MATS["chrome"], bevel=0.006))
    p.extend(B.hazard_stripes((0, -0.25, 0.20), 0.86, 0.09, 0.025, 7))
    # Taula, monitor i teclat
    p.append(box((1.66, 0.78, 0.075), (0, -0.02, 0.97), rot=(radians(4), 0, 0),
                 mat_name=MATS["steel"], bevel=0.02))
    p.append(box((0.86, 0.30, 0.62), (0, 0.10, 1.30), mat_name=MATS["iron"], bevel=0.035))
    p.append(box((0.78, 0.07, 0.54), (0, -0.062, 1.30), mat_name=MATS["gun"], bevel=0.02))
    p.append(box((0.68, 0.03, 0.44), (0, -0.102, 1.30), mat_name=MATS["term_scr"], bevel=0.01))
    p.append(box((0.28, 0.22, 0.10), (0, 0.10, 1.01), mat_name=MATS["iron"], bevel=0.02))
    for i in range(3):
        p.append(box((0.68, 0.025, 0.02), (0, -0.104, 1.14 + i * 0.16),
                     mat_name=MATS["amber"], bevel=0.002))
    p.append(box((0.78, 0.24, 0.03), (0, -0.23, 1.02), mat_name=MATS["black"], bevel=0.01))
    for r in range(3):
        p.append(box((0.68, 0.045, 0.012), (0, -0.29 + r * 0.06, 1.04),
                     mat_name=MATS["iron"], bevel=0.002))
    p.append(box((0.16, 0.18, 0.035), (0.52, -0.20, 1.03), mat_name=MATS["green"], bevel=0.015))
    # Llum d'estat i pilot
    p.append(box((0.12, 0.08, 0.09), (0.66, -0.18, 1.10), mat_name=MATS["iron"], bevel=0.015))
    p.append(cylinder(0.036, 0.09, (0.66, -0.24, 1.10), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["term_lamp"], segments=14))
    p.append(box((0.14, 0.10, 0.06), (-0.62, -0.25, 1.02), mat_name=MATS["green"], bevel=0.015))
    p.append(box((0.10, 0.02, 0.04), (-0.62, -0.305, 1.02), mat_name=MATS["amber"], bevel=0.006))
    # Cables i canonades posteriors
    for sx in (-0.28, 0.0, 0.28):
        p.append(cyl_between((sx, 0.28, 0.82), (sx * 1.2, 0.47, 0.48), 0.035, MATS["rubber"], 10))
        p.append(cyl_between((sx * 1.2, 0.47, 0.48), (sx * 1.35, 0.50, 0.10), 0.035, MATS["rubber"], 10))
    for sx in (-0.72, 0.72):
        p.append(cyl_between((sx, 0.20, 0.96), (sx, 0.20, 1.08), 0.04, MATS["steel"], 10))
    p.append(box((0.28, 0.025, 0.20), (0.0, -0.256, 0.36), mat_name=MATS["paper"], bevel=0.004))
    p.append(box((0.20, 0.02, 0.05), (0.0, -0.262, 0.39), mat_name=MATS["black"], bevel=0.002))
    return finish_asset(p, "BK_ControlTerminal")


# ---------------------------------------------------------------------------
# 27. Placa de senyal de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def bk_sign_plate():
    p = B.sign_plate_parts(width=1.0, height=0.5, plate=MATS["black"],
                           border=MATS["yellow"], rivet=MATS["steel"])
    return finish_asset(p, "BK_SignPlate")


BUILDERS = [
    ("BK_SecurityDesk", bk_security_desk),
    ("BK_Locker", bk_locker),
    ("BK_WeaponRack", bk_weapon_rack),
    ("BK_Console", bk_console),
    ("BK_OperatorChair", bk_operator_chair),
    ("BK_ServerRack", bk_server_rack),
    ("BK_StatusBoard", bk_status_board),
    ("BK_InhibitorMachine", bk_inhibitor_machine),
    ("BK_GeneratorUnit", bk_generator_unit),
    ("BK_FuelTank", bk_fuel_tank),
    ("BK_FuelBarrel", bk_fuel_barrel),
    ("BK_StorageRack", bk_storage_rack),
    ("BK_SupplyCrate", bk_supply_crate),
    ("BK_AmmoCrate", bk_ammo_crate),
    ("BK_Bench", bk_bench),
    ("BK_RadioUnit", bk_radio_unit),
    ("BK_PowerBox", bk_power_box),
    ("BK_CeilingLamp", bk_ceiling_lamp),
    ("BK_EmergencyLight", bk_emergency_light),
    ("BK_VentilationFan", bk_ventilation_fan),
    ("BK_VentDuct", bk_vent_duct),
    ("BK_Ladder", bk_ladder),
    ("BK_CableTray", bk_cable_tray),
    ("BK_WallPipe", bk_wall_pipe),
    ("BK_RubblePile", bk_rubble_pile),
    ("BK_ControlTerminal", bk_control_terminal),
    ("BK_SignPlate", bk_sign_plate),
]


def validate_mesh(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
    non_manifold = sum(1 for e in bm.edges if len(e.link_faces) != 2)
    degenerate = sum(1 for f in bm.faces if f.calc_area() < 1e-7)
    volume = bm.calc_volume(signed=True)
    bm.free()
    return ngons, non_manifold, degenerate, volume


def run():
    import bpy
    L.new_scene()
    objs = []
    report = []
    for name, fn in BUILDERS:
        print("=== BUILD", name)
        obj = fn()
        objs.append(obj)
        ng, nm, dg, vol = validate_mesh(obj)
        report.append((name, ng, nm, dg, vol))
        print("VALID %s | ngons=%d nonmanifold=%d degenerate=%d vol=%.4f" % (name, ng, nm, dg, vol))
    try:
        L.arrange_showroom(objs, spacing_x=4.5, cols=6, spacing_y=4.5)
        blend_path = os.path.join(HERE, "bunker_brutalist_source.blend")
        bpy.ops.wm.save_as_mainfile(filepath=blend_path)
        bak = blend_path + "1"
        if os.path.exists(bak):
            os.remove(bak)
    except Exception as exc:
        print("WARN no s'ha pogut desar el .blend:", exc)
    bad = [r for r in report if r[1] or r[2] or r[3] or r[4] <= 0.0]
    print("=== BUNKER KIT: %d assets, %d amb incidències ===" % (len(report), len(bad)))
    for r in bad:
        print("INCIDENCIA", r)
    return report


if __name__ == "__main__":
    run()
