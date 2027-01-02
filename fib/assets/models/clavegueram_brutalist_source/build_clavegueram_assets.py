# ATENCIÓ: generador antic. No s'ha de tornar a executar: el kit actual surt de
# furniture_source/ i raso_brutalist_source/pilot_*.py.
"""KIT BRUTALISTA DEL CLAVEGUERAM DE EL RASO (generació amb Blender).

Interior d'enginyeria civil brutalista/racionalista: formigó vist, ressalts
estructurals, canonades vistes, vàlvules, bombes, graelles i senyalització
física de perill. 22 assets paramètrics amb origen a la base (o al punt de
muntatge a paret/sostre) i màscares de vèrtex RGB per al shader hero.

Execució:  blender --background --python build_clavegueram_assets.py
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
from mathutils import Vector

SEWER_ROOT = os.path.join(os.path.dirname(HERE), "clavegueram_brutalist")
os.makedirs(SEWER_ROOT, exist_ok=True)
L.ROOT = SEWER_ROOT

MATS = {
    "conc": "MAT_ConcreteRaw",
    "wet": "MAT_WetConcrete",
    "dark": "MAT_ConcreteDark",
    "steel": "MAT_Steel",
    "iron": "MAT_Iron",
    "rust": "MAT_Rust",
    "yellow": "MAT_HazardYellow",
    "black": "MAT_BlackPaint",
    "green": "MAT_SewerGreen",
    "slime": "MAT_Slime",
    "rubber": "MAT_Rubber",
    "chrome": "MAT_Chrome",
    "glass": "MAT_GlassDirty",
    "paper": "MAT_Paper",
    "wood": "MAT_Plywood",
    "amber": "MAT_AmberLight",
    "red": "MAT_RedLight",
    "cold": "MAT_ColdLight",
}


# ---------------------------------------------------------------------------
# 1. Comporta de retenció (sluice gate)
# ---------------------------------------------------------------------------
def cv_sluice_gate():
    p = []
    # Marc de formigó massís
    for sx in (-1.06, 1.06):
        p.append(box((0.30, 0.52, 2.80), (sx, 0, 1.40), mat_name=MATS["conc"], bevel=0.03))
        p.append(box((0.38, 0.60, 0.16), (sx, 0, 2.84), mat_name=MATS["wet"], bevel=0.02))
    p.append(box((2.42, 0.54, 0.34), (0, 0, 2.70), mat_name=MATS["conc"], bevel=0.03))
    p.append(box((1.86, 0.36, 0.18), (0, 0, 0.09), mat_name=MATS["wet"], bevel=0.02))
    # Guies i comporta d'acer
    for sx in (-0.84, 0.84):
        p.append(box((0.09, 0.14, 2.30), (sx, -0.16, 1.25), mat_name=MATS["iron"], bevel=0.01))
    p.append(box((1.68, 0.09, 2.12), (0, -0.04, 1.22), mat_name=MATS["steel"], bevel=0.016))
    for x in (-0.58, -0.20, 0.20, 0.58):
        p.append(box((0.075, 0.06, 2.00), (x, -0.115, 1.22), mat_name=MATS["iron"], bevel=0.012))
    for z in (0.35, 1.22, 2.08):
        p.append(box((1.62, 0.06, 0.075), (0, -0.12, z), mat_name=MATS["iron"], bevel=0.012))
    # Travessera superior, eix roscat i volant
    p.append(box((1.92, 0.28, 0.16), (0, -0.02, 2.48), mat_name=MATS["green"], bevel=0.02))
    p.append(cylinder(0.075, 0.46, (0, -0.04, 2.72), mat_name=MATS["steel"], segments=16, bevel=0.01))
    for z in (2.60, 2.72, 2.84):
        p.append(cylinder(0.095, 0.04, (0, -0.04, z), mat_name=MATS["chrome"], segments=14))
    p.extend(B.handwheel((0, -0.04, 2.87), (0, 0, 1), 0.30, MATS["yellow"], spokes=6))
    # Femella de brida i cargols
    p.append(box((0.30, 0.22, 0.12), (0, -0.04, 2.56), mat_name=MATS["iron"], bevel=0.015))
    p.extend(B.bolt_circle((0, 0.27, 2.70), (0, 1, 0), 0.85, 6, 0.035, 0.08, MATS["rust"]))
    # Franges de perill a la biga i molles
    p.extend(B.hazard_stripes((0, -0.285, 2.70), 1.9, 0.16, 0.025, 8))
    p.append(box((1.4, 0.04, 0.5), (0.0, -0.13, 0.35), mat_name=MATS["slime"], bevel=0.008))
    return finish_asset(p, "CV_SluiceGate")


# ---------------------------------------------------------------------------
# 2. Grup motobomba
# ---------------------------------------------------------------------------
def cv_pump_unit():
    p = []
    # Placa de formigó i bancada d'acer
    p.append(box((2.15, 1.35, 0.14), (0, 0, 0.07), mat_name=MATS["conc"], bevel=0.025))
    p.append(box((1.95, 1.08, 0.07), (0, 0, 0.175), mat_name=MATS["iron"], bevel=0.015))
    for sx in (-0.86, 0.86):
        for sy in (-0.42, 0.42):
            p.append(cylinder(0.045, 0.09, (sx, sy, 0.20), mat_name=MATS["rust"], segments=12))
    # Motor elèctric (cilindre horitzontal)
    mx, mz = 0.38, 0.68
    p.append(cylinder(0.29, 0.82, (mx, 0, mz), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["green"], segments=24, bevel=0.02))
    for i in range(8):
        x = mx - 0.32 + i * 0.09
        p.append(cylinder(0.315, 0.028, (x, 0, mz), rot=(0, pi * 0.5, 0),
                          mat_name=MATS["green"], segments=20))
    p.append(box((0.26, 0.24, 0.15), (mx - 0.10, 0, mz + 0.30), mat_name=MATS["iron"], bevel=0.02))
    p.append(box((0.14, 0.10, 0.06), (mx - 0.10, -0.02, mz + 0.41), mat_name=MATS["amber"], bevel=0.008))
    # Acoblament i carcassa de la bomba
    p.append(box((0.24, 0.36, 0.34), (-0.12, 0, mz - 0.04), mat_name=MATS["iron"], bevel=0.02))
    p.append(box((0.19, 0.22, 0.28), (-0.14, 0, mz + 0.28), mat_name=MATS["yellow"], bevel=0.015))
    cx, cz = -0.45, 0.66
    p.append(cylinder(0.42, 0.34, (cx, 0, cz), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["rust"], segments=24, bevel=0.025))
    p.append(B.ring_in_plane((cx, 0, cz), (1, 0, 0), 0.44, 0.075, MATS["steel"], 24))
    p.append(cylinder(0.22, 0.20, (cx - 0.24, 0, cz), rot=(0, pi * 0.5, 0),
                      mat_name=MATS["iron"], segments=18, bevel=0.015))
    # Boca d'aspiració frontal i impulsió vertical
    p.extend(B.flange((cx - 0.36, 0, cz), (1, 0, 0), 0.25, 0.07, MATS["steel"], 8))
    p.append(cylinder(0.16, 0.72, (cx, 0, cz + 0.62), mat_name=MATS["rust"], segments=18, bevel=0.015))
    p.extend(B.flange((cx, 0, cz + 0.90), (0, 0, 1), 0.22, 0.075, MATS["steel"], 8))
    p.append(cylinder(0.22, 0.03, (cx, 0, cz + 0.945), mat_name=MATS["dark"], segments=18))
    # Canonada de descàrrega en colze baix
    p.append(B.cyl_between((cx, 0, cz + 0.86), (cx, -0.46, cz + 0.86), 0.14, MATS["rust"], 16))
    p.extend(B.flange((cx, -0.46, cz + 0.86), (0, 1, 0), 0.20, 0.065, MATS["steel"], 8))
    # Manòmetre, petit quadre i cables
    p.append(cylinder(0.04, 0.20, (cx + 0.15, -0.40, cz + 0.95), mat_name=MATS["steel"], segments=12))
    p.append(cylinder(0.11, 0.055, (cx + 0.15, -0.40, cz + 1.09), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["chrome"], segments=18))
    p.append(cylinder(0.092, 0.02, (cx + 0.15, -0.435, cz + 1.09), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["paper"], segments=18))
    p.append(box((0.15, 0.08, 0.05), (cx + 0.15, -0.40, cz + 0.57), mat_name=MATS["iron"], bevel=0.01))
    cur = [(cx + 0.2, -0.08, 0.85), (cx + 0.55, -0.36, 0.62), (0.55, -0.5, 0.24), (0.75, -0.46, 0.18)]
    for i in range(len(cur) - 1):
        p.append(B.cyl_between(cur[i], cur[i + 1], 0.035, MATS["rubber"], segments=10))
    # Molles i desgast
    p.append(box((1.5, 0.04, 0.35), (-0.55, 0.52, 0.38), mat_name=MATS["slime"], bevel=0.01))
    p.append(box((0.55, 0.03, 0.22), (-0.40, -0.43, 0.32), mat_name=MATS["black"], bevel=0.006))
    return finish_asset(p, "CV_PumpUnit")


# ---------------------------------------------------------------------------
# 3. Peu de vàlvula amb colze i volant
# ---------------------------------------------------------------------------
def cv_valve_stand():
    p = []
    p.append(box((0.62, 0.58, 0.08), (0, 0, 0.04), mat_name=MATS["conc"], bevel=0.02))
    p.extend(B.flange((0, 0, 0.10), (0, 0, 1), 0.26, 0.08, MATS["steel"], 8))
    p.extend(B.pipe_z(0, 0, 0.10, 1.32, 0.125, MATS["rust"], flanges=(0.42, 1.0), flange_mat=MATS["iron"]))
    p.append(box((0.46, 0.46, 0.26), (0, 0, 0.78), mat_name=MATS["green"], bevel=0.035))
    p.append(box((0.18, 0.32, 0.20), (0, -0.12, 0.78), mat_name=MATS["iron"], bevel=0.02))
    # Broca lateral
    p.append(B.cyl_between((0.0, 0, 0.48), (0.46, 0, 0.48), 0.095, MATS["steel"], 16))
    p.extend(B.flange((0.46, 0, 0.48), (1, 0, 0), 0.15, 0.06, MATS["iron"], 6))
    # Eix i volant frontal
    p.append(B.cyl_between((0, -0.16, 0.78), (0, -0.36, 0.78), 0.04, MATS["chrome"], 12))
    p.extend(B.handwheel((0, -0.40, 0.78), (0, 1, 0), 0.25, MATS["yellow"], spokes=5))
    # Manòmetre superior i purga
    p.append(cylinder(0.028, 0.22, (0.20, 0, 1.26), mat_name=MATS["steel"], segments=10))
    p.append(cylinder(0.095, 0.055, (0.20, -0.04, 1.38), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["chrome"], segments=16))
    p.append(cylinder(0.078, 0.02, (0.20, -0.073, 1.38), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["paper"], segments=16))
    p.append(box((0.08, 0.005, 0.04), (0.20, -0.086, 1.39), rot=(0, 0, 0.5),
                 mat_name=MATS["red"], bevel=0.001))
    p.append(box((0.44, 0.03, 0.7), (0.0, 0.16, 0.42), mat_name=MATS["slime"], bevel=0.01))
    return finish_asset(p, "CV_ValveStand")


# ---------------------------------------------------------------------------
# 4. Col·lector de canonades amb vàlvules
# ---------------------------------------------------------------------------
def cv_pipe_manifold():
    p = []
    # Suports
    for sx in (-0.86, 0.86):
        p.append(box((0.16, 0.52, 0.07), (sx, 0, 0.035), mat_name=MATS["iron"], bevel=0.012))
        p.append(box((0.10, 0.42, 0.72), (sx, 0, 0.40), mat_name=MATS["steel"], bevel=0.015))
        p.append(box((0.18, 0.12, 0.12), (sx, 0, 0.80), mat_name=MATS["rust"], bevel=0.02))
    # Col·lector horitzontal X
    p.extend(B.pipe_x(-1.25, 1.25, 0, 0.86, 0.155, MATS["rust"],
                      flanges=(-1.06, -0.32, 0.32, 1.06), flange_mat=MATS["steel"]))
    p.append(cylinder(0.20, 0.04, (-1.26, 0, 0.86), rot=(0, pi * 0.5, 0), mat_name=MATS["dark"], segments=20))
    # Tres derivacions: dues amunt i una frontal
    for sx, val in ((-0.64, True), (0.64, False)):
        p.extend(B.pipe_z(sx, 0, 0.86, 1.42, 0.095, MATS["steel"], flanges=(1.02, 1.40), flange_mat=MATS["iron"]))
        p.extend(B.flange((sx, 0, 1.44), (0, 0, 1), 0.16, 0.05, MATS["iron"], 6))
        if val:
            p.append(box((0.26, 0.28, 0.22), (sx, 0, 1.13), mat_name=MATS["green"], bevel=0.03))
            p.append(B.cyl_between((sx, 0, 1.13), (sx, -0.30, 1.13), 0.032, MATS["chrome"], 10))
            p.extend(B.handwheel((sx, -0.34, 1.13), (0, 1, 0), 0.17, MATS["yellow"], spokes=4, tube=0.022))
    p.append(B.cyl_between((0, 0, 0.86), (0, -0.52, 0.86), 0.125, MATS["steel"], 16))
    p.extend(B.flange((0, -0.52, 0.86), (0, 1, 0), 0.20, 0.07, MATS["iron"], 8))
    p.append(cylinder(0.16, 0.03, (0, -0.565, 0.86), rot=(pi * 0.5, 0, 0), mat_name=MATS["dark"], segments=18))
    # Brida de pressió i etiqueta
    p.append(box((0.26, 0.03, 0.18), (-0.86, -0.30, 0.86), mat_name=MATS["yellow"], bevel=0.006))
    p.append(box((0.19, 0.02, 0.11), (-0.86, -0.32, 0.86), mat_name=MATS["black"], bevel=0.004))
    return finish_asset(p, "CV_PipeManifold")


# ---------------------------------------------------------------------------
# 5. Graella de desguàs
# ---------------------------------------------------------------------------
def cv_floor_grate():
    p = []
    # Marc de formigó
    for sx in (-0.60, 0.60):
        p.append(box((0.14, 1.34, 0.075), (sx, 0, 0.0375), mat_name=MATS["wet"], bevel=0.015))
    for sy in (-0.60, 0.60):
        p.append(box((1.06, 0.14, 0.075), (0, sy, 0.0375), mat_name=MATS["wet"], bevel=0.015))
    # Bastiment d'acer i barrots
    for sx in (-0.51, 0.51):
        p.append(box((0.06, 1.10, 0.075), (sx, 0, 0.062), mat_name=MATS["iron"], bevel=0.01))
    for sy in (-0.51, 0.51):
        p.append(box((1.08, 0.06, 0.075), (0, sy, 0.062), mat_name=MATS["iron"], bevel=0.01))
    for i in range(11):
        y = -0.45 + i * 0.09
        p.append(box((1.00, 0.028, 0.045), (0, y, 0.064), mat_name=MATS["rust"], bevel=0.006))
    for x in (-0.28, 0.0, 0.28):
        p.append(box((0.035, 1.00, 0.05), (x, 0, 0.058), mat_name=MATS["iron"], bevel=0.006))
    for sx in (-0.54, 0.54):
        for sy in (-0.54, 0.54):
            p.append(cylinder(0.028, 0.02, (sx, sy, 0.083), mat_name=MATS["steel"], segments=10))
    # Fons fosc humit
    p.append(box((0.96, 0.96, 0.02), (0, 0, 0.02), mat_name=MATS["black"], bevel=0.002))
    p.append(box((0.42, 0.22, 0.025), (0.1, 0.16, 0.035), mat_name=MATS["slime"], bevel=0.004))
    return finish_asset(p, "CV_FloorGrate")


# ---------------------------------------------------------------------------
# 6. Escala d'acer de gat
# ---------------------------------------------------------------------------
def cv_steel_ladder():
    p = B.ladder_parts(height=4.40, rail_mat=MATS["steel"], rung_mat=MATS["rust"])
    # Grapa de subjecció a la paret i pota inferior
    for sx in (-0.23, 0.23):
        p.append(box((0.12, 0.12, 0.04), (sx, 0, 0.02), mat_name=MATS["iron"], bevel=0.008))
    p.extend(B.hazard_stripes((0, -0.055, 1.42), 0.42, 0.10, 0.02, 4))
    return finish_asset(p, "CV_SteelLadder")


# ---------------------------------------------------------------------------
# 7. Tapa de registre de sostre (origen a la cara superior)
# ---------------------------------------------------------------------------
def cv_hatch_cover():
    p = []
    # Anell exterior encastat al sostre
    p.append(cylinder(0.78, 0.075, (0, 0, -0.0375), mat_name=MATS["iron"], segments=32, bevel=0.012))
    p.append(B.ring_in_plane((0, 0, -0.078), (0, 0, 1), 0.74, 0.045, MATS["steel"], 32))
    p.append(cylinder(0.60, 0.055, (0, 0, -0.105), mat_name=MATS["rust"], segments=28, bevel=0.012))
    # Nervis radials i anella interior
    p.append(B.ring_in_plane((0, 0, -0.135), (0, 0, 1), 0.34, 0.028, MATS["iron"], 24))
    for i in range(8):
        a = tau * i / 8.0
        p.append(bar3((cos(a) * 0.18, sin(a) * 0.18, -0.134),
                      (cos(a) * 0.56, sin(a) * 0.56, -0.134),
                      0.055, 0.03, MATS["iron"], 0.008, "NerviTapa"))
    p.extend(B.bolt_circle((0, 0, -0.128), (0, 0, 1), 0.68, 8, 0.028, 0.035, MATS["rust"]))
    # Anella de càrrega i frontissa
    p.append(B.ring_in_plane((0, 0, -0.17), (0, 1, 0), 0.085, 0.022, MATS["steel"], 16))
    p.append(box((0.26, 0.18, 0.08), (0.76, 0, -0.07), mat_name=MATS["iron"], bevel=0.015))
    p.append(cylinder(0.03, 0.14, (0.76, 0, -0.05), mat_name=MATS["chrome"], segments=10))
    # Senyal de perill a la vora
    p.extend(B.hazard_stripes((0, 0.55, -0.086), 0.62, 0.09, 0.015, 6))
    return finish_asset(p, "CV_HatchCover")


# ---------------------------------------------------------------------------
# 8. Llum de paret amb reixa (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def cv_bulkhead_light():
    p = []
    p.append(box((0.34, 0.055, 0.30), (0, -0.03, 0), mat_name=MATS["iron"], bevel=0.018))
    p.append(box((0.28, 0.08, 0.24), (0, -0.09, 0), mat_name=MATS["steel"], bevel=0.02))
    p.append(box((0.22, 0.035, 0.18), (0, -0.145, 0), mat_name=MATS["amber"], bevel=0.01))
    # Reixa de protecció
    for x in (-0.12, -0.04, 0.04, 0.12):
        p.append(box((0.018, 0.03, 0.26), (x, -0.18, 0), mat_name=MATS["iron"], bevel=0.005))
    for z in (-0.10, 0.0, 0.10):
        p.append(box((0.30, 0.03, 0.018), (0, -0.185, z), mat_name=MATS["iron"], bevel=0.005))
    # Conducció i cargols
    p.append(cylinder(0.04, 0.16, (0.13, -0.03, 0.22), mat_name=MATS["rust"], segments=12))
    p.append(cylinder(0.035, 0.08, (-0.13, -0.03, 0.20), mat_name=MATS["rust"], segments=12))
    for sx in (-0.15, 0.15):
        for sz in (-0.13, 0.13):
            p.append(cylinder(0.02, 0.025, (sx, -0.065, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=MATS["steel"], segments=8))
    p.append(box((0.12, 0.02, 0.08), (-0.02, -0.205, -0.15), mat_name=MATS["yellow"], bevel=0.004))
    return finish_asset(p, "CV_BulkheadLight")


# ---------------------------------------------------------------------------
# 9. Llum penjada industrial (origen al sostre, baixa cap a -Z)
# ---------------------------------------------------------------------------
def cv_hanging_lamp():
    p = []
    p.append(cylinder(0.12, 0.05, (0, 0, -0.025), mat_name=MATS["iron"], segments=18, bevel=0.01))
    p.append(cylinder(0.035, 0.62, (0, 0, -0.34), mat_name=MATS["steel"], segments=12))
    p.append(cylinder(0.10, 0.12, (0, 0, -0.64), mat_name=MATS["iron"], segments=16, bevel=0.015))
    # Pantalla troncocònica
    p.append(lathe([(0.08, -0.90), (0.30, -0.84), (0.34, -0.78), (0.30, -0.76),
                    (0.12, -0.60), (0.08, -0.60)], mat_name=MATS["green"], segments=24,
                   loc=(0, 0, 0)))
    p.append(torus(0.35, 0.03, (0, 0, -0.77), mat_name=MATS["steel"], major_seg=24, minor_seg=8))
    # Tub emissor
    p.append(cylinder(0.16, 0.20, (0, 0, -0.86), mat_name=MATS["amber"], segments=18, bevel=0.02))
    # Gàbia de barres
    for i in range(6):
        a = tau * i / 6.0
        x = cos(a) * 0.26
        y = sin(a) * 0.26
        p.append(bar3((x, y, -0.78), (x * 0.75, y * 0.75, -1.04), 0.02, 0.02,
                      MATS["iron"], 0.004, "Reixa"))
    p.append(B.ring_in_plane((0, 0, -0.96), (0, 0, 1), 0.24, 0.018, MATS["iron"], 20))
    p.append(B.ring_in_plane((0, 0, -1.04), (0, 0, 1), 0.20, 0.018, MATS["iron"], 20))
    p.append(box((0.30, 0.035, 0.04), (0, 0, -0.72), mat_name=MATS["rust"], bevel=0.006))
    return finish_asset(p, "CV_HangingLamp")


# ---------------------------------------------------------------------------
# 10. Quadre de control de bombes
# ---------------------------------------------------------------------------
def cv_control_cabinet():
    p = []
    p.append(box((1.28, 0.58, 0.12), (0, 0, 0.06), mat_name=MATS["conc"], bevel=0.02))
    p.append(box((1.12, 0.46, 1.66), (0, 0, 0.95), mat_name=MATS["green"], bevel=0.03))
    p.append(box((1.18, 0.50, 0.10), (0, 0, 1.82), mat_name=MATS["steel"], bevel=0.02))
    # Porta frontal amb panell rebaixat
    p.append(box((0.98, 0.035, 1.46), (0, -0.238, 0.96), mat_name=MATS["iron"], bevel=0.018))
    p.append(box((0.86, 0.022, 1.30), (0, -0.262, 0.96), mat_name=MATS["green"], bevel=0.012))
    for sz in (0.45, 1.15):
        p.append(box((0.10, 0.05, 0.22), (0.42, -0.286, sz), mat_name=MATS["steel"], bevel=0.01))
    p.append(cylinder(0.028, 0.05, (-0.47, -0.27, 0.96), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["chrome"], segments=10))
    # Tres manòmetres
    for i, sz in enumerate((1.38, 1.38, 1.38)):
        sx = -0.27 + i * 0.27
        p.append(cylinder(0.105, 0.055, (sx, -0.285, sz), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["chrome"], segments=20))
        p.append(cylinder(0.088, 0.02, (sx, -0.318, sz), rot=(pi * 0.5, 0, 0),
                          mat_name=MATS["paper"], segments=18))
        p.append(box((0.012, 0.01, 0.085), (sx, -0.332, sz + 0.01), rot=(0, 0, -0.5 + i * 0.5),
                     mat_name=MATS["black"], bevel=0.001))
        p.append(B.ring_in_plane((sx, -0.318, sz), (0, 1, 0), 0.075, 0.008, MATS["black"], 18))
    # Selectors, botons i pilots
    for row, sz in enumerate((1.06, 0.90, 0.74)):
        for i in range(5):
            sx = -0.30 + i * 0.15
            if row == 2:
                mat = MATS["amber"] if i % 2 == 0 else MATS["red"]
                p.append(cylinder(0.032, 0.035, (sx, -0.282, sz), rot=(pi * 0.5, 0, 0),
                                  mat_name=mat, segments=12))
            else:
                p.append(box((0.09, 0.045, 0.07), (sx, -0.283, sz), mat_name=MATS["black"], bevel=0.012))
                p.append(box((0.022, 0.05, 0.055), (sx, -0.307, sz), rot=(0, 0, 0.5 if i % 2 else -0.5),
                             mat_name=MATS["chrome"], bevel=0.005))
    # Franges de perill i reixetes de ventilació
    p.extend(B.hazard_stripes((0, -0.275, 1.72), 0.86, 0.10, 0.025, 8))
    for i in range(5):
        p.append(box((0.34, 0.03, 0.035), (-0.26, -0.27, 0.26 + i * 0.055),
                     mat_name=MATS["black"], bevel=0.005))
    # Canonades de cablejat a dalt i costat
    for sx in (-0.32, 0.32):
        p.append(B.cyl_between((sx, 0.10, 1.87), (sx, 0.10, 2.18), 0.05, MATS["steel"], 12))
        p.extend(B.flange((sx, 0.10, 2.15), (0, 0, 1), 0.075, 0.035, MATS["iron"], 4, 0.012))
    p.append(box((0.04, 0.20, 0.42), (0.58, -0.02, 0.85), mat_name=MATS["rust"], bevel=0.008))
    p.append(box((0.80, 0.02, 0.14), (0, -0.30, 0.18), mat_name=MATS["rust"], bevel=0.005))
    return finish_asset(p, "CV_ControlCabinet")


# ---------------------------------------------------------------------------
# 11. Caixa de derivació de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def cv_junction_box():
    p = []
    p.append(box((0.56, 0.20, 0.72), (0, -0.10, 0), mat_name=MATS["iron"], bevel=0.025))
    p.append(box((0.50, 0.035, 0.66), (0, -0.212, 0), mat_name=MATS["green"], bevel=0.018))
    p.append(box((0.42, 0.02, 0.52), (0, -0.236, 0.0), mat_name=MATS["green"], bevel=0.01))
    p.append(cylinder(0.025, 0.05, (-0.21, -0.245, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["chrome"], segments=10))
    for sz in (-0.22, 0.22):
        p.append(box((0.055, 0.04, 0.09), (0.20, -0.24, sz), mat_name=MATS["steel"], bevel=0.008))
    # Triangle de perill
    p.append(prism_xz([(-0.09, 0.14), (0.09, 0.14), (0.0, 0.30)], 0.025, y=-0.252,
                      mat_name=MATS["yellow"], bevel=0.004, loc=(0, 0, 0)))
    p.append(prism_xz([(-0.055, 0.165), (0.055, 0.165), (0.0, 0.26)], 0.015, y=-0.273,
                      mat_name=MATS["black"], bevel=0.002, loc=(0, 0, 0)))
    # Indicador i passatubs
    p.append(cylinder(0.045, 0.05, (-0.16, -0.255, -0.18), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["red"], segments=12))
    p.append(box((0.12, 0.025, 0.08), (0.10, -0.248, -0.16), mat_name=MATS["paper"], bevel=0.004))
    for sx in (-0.17, 0.17):
        p.append(B.cyl_between((sx, -0.10, 0.34), (sx, -0.10, 0.62), 0.042, MATS["rust"], 12))
        p.extend(B.flange((sx, -0.10, 0.60), (0, 0, 1), 0.065, 0.035, MATS["iron"], 4, 0.012))
        p.append(B.cyl_between((sx, -0.10, -0.34), (sx, -0.10, -0.54), 0.042, MATS["steel"], 12))
    p.append(box((0.30, 0.02, 0.18), (0, -0.03, -0.43), mat_name=MATS["rust"], bevel=0.005))
    return finish_asset(p, "CV_JunctionBox")


# ---------------------------------------------------------------------------
# 12. Carro de manteniment
# ---------------------------------------------------------------------------
def cv_tool_cart():
    p = []
    for sx in (-0.36, 0.36):
        for sy in (-0.21, 0.21):
            p.extend(B.caster((sx, sy, 0.065), 0.065, 0.045, MATS["rubber"], MATS["iron"]))
            p.append(box((0.05, 0.05, 0.22), (sx, sy, 0.22), mat_name=MATS["steel"], bevel=0.008))
    # Prestatge inferior i calaixeres
    p.append(box((0.94, 0.56, 0.055), (0, 0, 0.28), mat_name=MATS["steel"], bevel=0.012))
    p.append(box((0.98, 0.60, 0.08), (0, 0, 0.99), mat_name=MATS["iron"], bevel=0.015))
    p.append(box((0.92, 0.54, 0.58), (0, 0, 0.63), mat_name=MATS["green"], bevel=0.025))
    for i in range(3):
        p.append(box((0.84, 0.03, 0.15), (0, -0.278, 0.44 + i * 0.18),
                     mat_name=MATS["green"], bevel=0.012))
        p.append(box((0.24, 0.035, 0.025), (0, -0.302, 0.45 + i * 0.18),
                     mat_name=MATS["chrome"], bevel=0.006))
    # Nansa lateral
    for sy in (-0.22, 0.22):
        p.append(bar3((0.49, sy, 0.95), (0.62, sy, 1.06), 0.035, 0.035,
                      MATS["steel"], 0.008, "Nansa"))
    p.append(B.cyl_between((0.62, -0.24, 1.06), (0.62, 0.24, 1.06), 0.028, MATS["rubber"], 12))
    # Eines i capsa a sobre
    p.append(box((0.42, 0.26, 0.17), (-0.20, 0.04, 1.115), mat_name=MATS["red"], bevel=0.02))
    p.append(box((0.36, 0.04, 0.025), (-0.20, 0.04, 1.215), mat_name=MATS["iron"], bevel=0.008))
    p.append(B.cyl_between((0.12, -0.14, 1.04), (0.40, 0.10, 1.04), 0.022, MATS["chrome"], 10))
    p.append(box((0.11, 0.045, 0.025), (0.40, 0.10, 1.04), rot=(0, 0, 0.75),
                 mat_name=MATS["chrome"], bevel=0.006))
    p.append(B.ring_in_plane((0.18, 0.18, 1.07), (0, 0, 1), 0.13, 0.055, MATS["rubber"], 18))
    # Draps i galleda
    p.append(box((0.34, 0.28, 0.06), (0.1, 0.12, 1.055), rot=(0, 0, 0.15),
                 mat_name=MATS["rust"], bevel=0.018))
    p.append(lathe([(0.0, 0.0), (0.14, 0.0), (0.17, 0.28), (0.15, 0.28), (0.13, 0.03), (0.0, 0.03)],
                   mat_name=MATS["steel"], segments=20, loc=(-0.55, 0.10, 0.06)))
    p.append(B.ring_in_plane((-0.55, 0.10, 0.35), (0, 0, 1), 0.17, 0.018, MATS["iron"], 20))
    p.append(bar3((-0.55, -0.04, 0.34), (-0.55, 0.24, 0.34), 0.02, 0.02,
                  MATS["iron"], 0.004, "NansaGalleda"))
    return finish_asset(p, "CV_ToolCart")


# ---------------------------------------------------------------------------
# 13. Barrera de formigó brutalista
# ---------------------------------------------------------------------------
def cv_barrier():
    p = []
    p.append(box((1.80, 0.58, 0.20), (0, 0, 0.10), mat_name=MATS["wet"], bevel=0.03))
    p.append(frustum(1.80, 0.56, 1.80, 0.34, 0.20, 0.46, mat_name=MATS["conc"],
                     bevel=0.02))
    p.append(box((1.80, 0.28, 0.42), (0, 0, 0.67), mat_name=MATS["conc"], bevel=0.03))
    p.append(box((1.86, 0.32, 0.06), (0, 0, 0.90), mat_name=MATS["wet"], bevel=0.018))
    for sx in (-0.52, 0.52):
        p.append(B.ring_in_plane((sx, 0, 0.95), (0, 1, 0), 0.085, 0.024, MATS["rust"], 14))
    # Segment pintat esquinçat i impacte
    p.append(box((0.78, 0.02, 0.22), (-0.4, -0.145, 0.68), mat_name=MATS["yellow"], bevel=0.005))
    p.append(box((0.60, 0.022, 0.22), (0.42, -0.145, 0.68), mat_name=MATS["green"], bevel=0.005))
    p.append(box((0.46, 0.02, 0.18), (0.16, -0.152, 0.68), rot=(0, 0, 0.08),
                 mat_name=MATS["conc"], bevel=0.01))
    p.append(box((0.30, 0.02, 0.25), (0.78, -0.15, 0.63), mat_name=MATS["black"], bevel=0.01))
    p.append(B.cyl_between((0.9, -0.05, 0.82), (1.08, -0.12, 0.94), 0.018, MATS["rust"], 8))
    p.append(B.cyl_between((1.08, -0.12, 0.94), (1.03, -0.16, 1.02), 0.018, MATS["rust"], 8))
    return finish_asset(p, "CV_Barrier")


# ---------------------------------------------------------------------------
# 14. Barril metàl·lic
# ---------------------------------------------------------------------------
def cv_barrel():
    p = B.barrel_parts(body_mat=MATS["rust"], band_mat=MATS["yellow"],
                       cap_mat=MATS["iron"], hazard=True)
    p.append(box((0.20, 0.02, 0.16), (0.02, -0.298, 0.70), mat_name=MATS["paper"], bevel=0.004))
    p.append(box((0.12, 0.02, 0.03), (0.02, -0.302, 0.73), mat_name=MATS["black"], bevel=0.002))
    return finish_asset(p, "CV_Barrel")


# ---------------------------------------------------------------------------
# 15. Caixa de fusta reforçada
# ---------------------------------------------------------------------------
def cv_crate():
    p = []
    p.append(box((0.82, 0.64, 0.66), (0, 0, 0.34), mat_name=MATS["wood"], bevel=0.015))
    # Tancaments de fusta
    for sx in (-0.41, 0.41):
        for sy in (-0.32, 0.32):
            p.append(box((0.075, 0.075, 0.72), (sx, sy, 0.36), mat_name=MATS["rust"], bevel=0.01))
    for z in (0.08, 0.36, 0.66):
        for sy in (-0.325, 0.325):
            p.append(box((0.86, 0.035, 0.08), (0, sy, z), mat_name=MATS["rust"], bevel=0.01))
        for sx in (-0.415, 0.415):
            p.append(box((0.035, 0.68, 0.08), (sx, 0, z), mat_name=MATS["rust"], bevel=0.01))
    # Cantoneres metàl·liques i cintes d'acer
    for sx in (-0.41, 0.41):
        for sy in (-0.32, 0.32):
            for z in (0.05, 0.67):
                p.append(box((0.11, 0.11, 0.07), (sx, sy, z), mat_name=MATS["iron"], bevel=0.012))
    for sx in (-0.24, 0.24):
        p.append(box((0.055, 0.68, 0.69), (sx, 0, 0.345), mat_name=MATS["steel"], bevel=0.008))
    # Nanses, etiqueta i marques d'estiba
    for sx in (-0.45, 0.45):
        p.append(bar3((sx, -0.10, 0.56), (sx - 0.07 if sx > 0 else sx + 0.07, 0.0, 0.60),
                      0.035, 0.035, MATS["steel"], 0.006, "NansaCapsa"))
    p.append(box((0.26, 0.02, 0.18), (0.12, -0.335, 0.42), mat_name=MATS["paper"], bevel=0.004))
    p.append(box((0.13, 0.02, 0.035), (0.12, -0.338, 0.47), mat_name=MATS["black"], bevel=0.002))
    p.append(box((0.15, 0.02, 0.10), (-0.18, -0.335, 0.24), mat_name=MATS["yellow"], bevel=0.003))
    p.append(box((0.44, 0.015, 0.09), (0, -0.336, 0.62), mat_name=MATS["black"], bevel=0.004))
    return finish_asset(p, "CV_Crate")


# ---------------------------------------------------------------------------
# 16. Munt de runa amb ferros
# ---------------------------------------------------------------------------
def cv_rubble_pile():
    p = B.rubble_parts(seed=51, count=14, mats=(MATS["conc"], MATS["wet"], MATS["dark"]),
                       rebar_mat=MATS["rust"], size_scale=1.0)
    return finish_asset(p, "CV_RubblePile")


# ---------------------------------------------------------------------------
# 17. Escala limnimètrica de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def cv_depth_gauge():
    p = []
    p.append(box((0.34, 0.04, 1.46), (0, -0.035, 0), mat_name=MATS["iron"], bevel=0.015))
    p.append(box((0.26, 0.025, 1.34), (0, -0.068, 0), mat_name=MATS["paper"], bevel=0.008))
    for i in range(14):
        z = -0.58 + i * 0.09
        p.append(box((0.16 if i % 2 == 0 else 0.10, 0.012, 0.05),
                     (-0.03, -0.086, z), mat_name=MATS["black"], bevel=0.002))
    p.append(prism_xz([(-0.10, 0.0), (0.0, 0.12), (0.0, -0.12)], 0.025, y=-0.095,
                      mat_name=MATS["yellow"], bevel=0.004, loc=(0.11, 0, 0.55)))
    p.append(box((0.05, 0.015, 0.36), (-0.07, -0.09, 0.0), mat_name=MATS["green"], bevel=0.003))
    for sx in (-0.15, 0.15):
        for sz in (-0.64, 0.64):
            p.append(cylinder(0.024, 0.035, (sx, -0.055, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=MATS["rust"], segments=10))
    p.append(box((0.36, 0.02, 0.22), (0, -0.05, -0.44), mat_name=MATS["slime"], bevel=0.005))
    return finish_asset(p, "CV_DepthGauge")


# ---------------------------------------------------------------------------
# 18. Polispast de sostre (origen al sostre, baixa cap a -Z)
# ---------------------------------------------------------------------------
def cv_chain_hoist():
    p = []
    p.append(box((0.36, 0.36, 0.06), (0, 0, -0.03), mat_name=MATS["iron"], bevel=0.015))
    for sx in (-0.12, 0.12):
        for sy in (-0.12, 0.12):
            p.append(cylinder(0.028, 0.03, (sx, sy, -0.07), mat_name=MATS["steel"], segments=8))
    p.append(cylinder(0.05, 0.20, (0, 0, -0.16), mat_name=MATS["steel"], segments=12))
    # Cos del polispast (cilindre horitzontal eix Y)
    p.append(cylinder(0.17, 0.34, (0, 0, -0.44), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["green"], segments=24, bevel=0.02))
    p.append(cylinder(0.19, 0.05, (0, -0.16, -0.44), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["iron"], segments=24))
    p.append(cylinder(0.19, 0.05, (0, 0.16, -0.44), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["iron"], segments=24))
    p.append(box((0.14, 0.20, 0.12), (0, -0.05, -0.63), mat_name=MATS["iron"], bevel=0.015))
    # Cadena (baixada i bucle) i ganxo
    p.append(B.cyl_between((0, -0.06, -0.66), (0, -0.06, -1.58), 0.025, MATS["iron"], 10))
    for i in range(10):
        z = -0.74 - i * 0.085
        p.append(B.ring_in_plane((0, -0.06, z), (1 if i % 2 else 0, 0, 1 if i % 2 else 0),
                                 0.036, 0.011, MATS["steel"], 12, 6))
    p.append(B.ring_in_plane((0, -0.06, -1.68), (0, 1, 0), 0.085, 0.028, MATS["steel"], 16))
    p.append(prism_xz([(-0.055, 0.0), (0.015, 0.015), (0.03, 0.14), (-0.02, 0.07)],
                      0.05, y=-0.06 + 0.0, mat_name=MATS["yellow"], bevel=0.008, loc=(0, 0, -1.78)))
    # Bossa de cadena
    p.append(box((0.22, 0.22, 0.28), (-0.23, 0.0, -0.76), mat_name=MATS["rubber"], bevel=0.04))
    p.append(bar3((-0.36, 0.0, -1.10), (-0.22, 0.0, -0.90), 0.05, 0.05, MATS["iron"], 0.008, "SuportBossa"))
    p.append(box((0.16, 0.02, 0.10), (0.0, -0.20, -0.42), mat_name=MATS["yellow"], bevel=0.004))
    return finish_asset(p, "CV_ChainHoist")


# ---------------------------------------------------------------------------
# 19. Ventilador axial de paret (origen al pla de muntatge, front -Y)
# ---------------------------------------------------------------------------
def cv_fan_unit():
    p = []
    # Marc quadrat d'acer amb cantoneres
    for sz in (-0.52, 0.52):
        p.append(box((1.14, 0.18, 0.10), (0, -0.09, sz), mat_name=MATS["iron"], bevel=0.018))
    for sx in (-0.52, 0.52):
        p.append(box((0.10, 0.18, 1.14), (sx, -0.09, 0), mat_name=MATS["iron"], bevel=0.018))
    for sx in (-0.52, 0.52):
        for sz in (-0.52, 0.52):
            p.append(box((0.16, 0.10, 0.16), (sx, -0.16, sz), mat_name=MATS["steel"], bevel=0.015))
            p.append(cylinder(0.028, 0.03, (sx, -0.215, sz), rot=(pi * 0.5, 0, 0),
                              mat_name=MATS["rust"], segments=8))
    # Túnel circular i pales
    p.append(cylinder(0.46, 0.34, (0, -0.17, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["dark"], segments=28))
    p.append(B.ring_in_plane((0, -0.35, 0), (0, 1, 0), 0.48, 0.065, MATS["green"], 28))
    p.append(cylinder(0.14, 0.18, (0, -0.26, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["steel"], segments=18, bevel=0.02))
    for i in range(5):
        a = tau * i / 5.0 + 0.25
        px = cos(a) * 0.27
        pz = sin(a) * 0.27
        blade = box((0.30, 0.035, 0.14), (px, -0.25, pz),
                    rot=(0.35, a + pi * 0.5, 0.45), mat_name=MATS["steel"], bevel=0.01)
        p.append(blade)
    # Reixa frontal de barres
    for dx in (-0.28, 0.0, 0.28):
        p.append(box((0.035, 0.035, 0.98), (dx, -0.435, 0), mat_name=MATS["rust"], bevel=0.006))
    for dz in (-0.28, 0.0, 0.28):
        p.append(box((0.98, 0.035, 0.035), (0, -0.45, dz), mat_name=MATS["rust"], bevel=0.006))
    p.append(B.ring_in_plane((0, -0.46, 0), (0, 1, 0), 0.34, 0.02, MATS["iron"], 24))
    p.append(box((0.72, 0.02, 0.12), (0, -0.20, -0.63), mat_name=MATS["yellow"], bevel=0.005))
    return finish_asset(p, "CV_FanUnit")


# ---------------------------------------------------------------------------
# 20. Balisa d'emergència (origen al pla de muntatge, front -Y)
# ---------------------------------------------------------------------------
def cv_emergency_beacon():
    p = []
    p.append(box((0.26, 0.05, 0.26), (0, -0.03, 0), mat_name=MATS["iron"], bevel=0.015))
    p.append(cylinder(0.07, 0.16, (0, -0.12, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["steel"], segments=16))
    p.append(lathe([(0.0, 0.0), (0.10, 0.0), (0.135, 0.08), (0.115, 0.19), (0.0, 0.24)],
                   mat_name=MATS["red"], segments=20, loc=(0, -0.21, 0)))
    # Reixa i casquet
    for i in range(4):
        a = tau * i / 4.0
        x = cos(a) * 0.145
        z = sin(a) * 0.145
        p.append(bar3((x, -0.20, z), (x * 0.75, -0.43, z * 0.75), 0.018, 0.018,
                      MATS["iron"], 0.004, "ReixaBalisa"))
    p.append(B.ring_in_plane((0, -0.43, 0), (0, 1, 0), 0.10, 0.018, MATS["iron"], 16))
    p.append(cylinder(0.115, 0.035, (0, -0.44, 0), rot=(pi * 0.5, 0, 0),
                      mat_name=MATS["rust"], segments=18))
    return finish_asset(p, "CV_EmergencyBeacon")


# ---------------------------------------------------------------------------
# 21. Safata portacables de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def cv_cable_tray():
    p = B.cable_tray_parts(length=2.2, steel=MATS["steel"],
                           cables=(MATS["rubber"], MATS["rubber"], MATS["rust"]))
    return finish_asset(p, "CV_CableTray")


# ---------------------------------------------------------------------------
# 22. Feix de canonades de paret (origen al pla de paret, front -Y)
# ---------------------------------------------------------------------------
def cv_pipe_run():
    p = B.wall_pipe_parts(length=2.4, pipe_a=MATS["rust"], pipe_b=MATS["steel"],
                          bracket=MATS["iron"], wheel_mat=MATS["yellow"])
    return finish_asset(p, "CV_PipeRun")


BUILDERS = [
    ("CV_SluiceGate", cv_sluice_gate),
    ("CV_PumpUnit", cv_pump_unit),
    ("CV_ValveStand", cv_valve_stand),
    ("CV_PipeManifold", cv_pipe_manifold),
    ("CV_FloorGrate", cv_floor_grate),
    ("CV_SteelLadder", cv_steel_ladder),
    ("CV_HatchCover", cv_hatch_cover),
    ("CV_BulkheadLight", cv_bulkhead_light),
    ("CV_HangingLamp", cv_hanging_lamp),
    ("CV_ControlCabinet", cv_control_cabinet),
    ("CV_JunctionBox", cv_junction_box),
    ("CV_ToolCart", cv_tool_cart),
    ("CV_Barrier", cv_barrier),
    ("CV_Barrel", cv_barrel),
    ("CV_Crate", cv_crate),
    ("CV_RubblePile", cv_rubble_pile),
    ("CV_DepthGauge", cv_depth_gauge),
    ("CV_ChainHoist", cv_chain_hoist),
    ("CV_FanUnit", cv_fan_unit),
    ("CV_EmergencyBeacon", cv_emergency_beacon),
    ("CV_CableTray", cv_cable_tray),
    ("CV_PipeRun", cv_pipe_run),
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
    arr_name = "clavegueram_brutalist_source.blend"
    try:
        L.arrange_showroom(objs, spacing_x=4.0, cols=6, spacing_y=4.0)
        blend_path = os.path.join(HERE, arr_name)
        bpy.ops.wm.save_as_mainfile(filepath=blend_path)
        for suffix in ("1",):
            bak = blend_path + suffix
            if os.path.exists(bak):
                os.remove(bak)
    except Exception as exc:
        print("WARN no s'ha pogut desar el .blend:", exc)
    bad = [r for r in report if r[1] or r[2] or r[3] or r[4] <= 0.0]
    print("=== SEWER KIT: %d assets, %d amb incidències ===" % (len(report), len(bad)))
    for r in bad:
        print("INCIDENCIA", r)
    return report


if __name__ == "__main__":
    import bpy
    run()
