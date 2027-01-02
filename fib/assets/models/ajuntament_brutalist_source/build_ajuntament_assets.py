# ATENCIÓ: generador antic. No s'ha de tornar a executar sencer: el kit actual
# surt de furniture_source/ i raso_brutalist_source/pilot_*.py.
"""Kit d'assets Brutalista/Racionalista de l'Ajuntament de El Raso.

Reutilitza `mansion_builder_lib` (bisells dirigits, torns, barres, màscares de
vèrtex i exportació GLB) amb una paleta cívica de formigó, terratzo, roure fosc,
xapa pintada i metall. Conveni: Blender Z amunt, front cap a -Y (glTF -> Godot
+Z); origen a la base per als objectes de terra i al centre de la cara del darrere
per als de paret.
"""
import sys
import importlib
import bpy
import bmesh
from math import radians, sin, cos, pi, tau, exp

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere, prism_xz,
                                 prism_xy, frustum, join, finish_asset)

AJ_ROOT = r"F:\FIB\fib\assets\models\ajuntament_brutalist"
L.ROOT = AJ_ROOT

L.MATERIALS.update({
    # Paleta Brutalista cívica (les textures reals arriben de HeroMaterialLibrary).
    "MAT_CivicTerrazzo": ((0.34, 0.31, 0.26, 1.0), 0.42, 0.0),
    "MAT_CivicConcreteWarm": ((0.36, 0.34, 0.29, 1.0), 0.88, 0.0),
    "MAT_CivicOchre": ((0.42, 0.29, 0.09, 1.0), 0.62, 0.0),
    "MAT_CivicOlive": ((0.13, 0.19, 0.12, 1.0), 0.58, 0.0),
    "MAT_CivicCream": ((0.62, 0.57, 0.46, 1.0), 0.34, 0.05),
    "MAT_CivicWood": ((0.19, 0.12, 0.065, 1.0), 0.50, 0.0),
    "MAT_CivicLeather": ((0.16, 0.065, 0.035, 1.0), 0.50, 0.0),
    "MAT_CivicFabric": ((0.22, 0.21, 0.17, 1.0), 0.94, 0.0),
    "MAT_CivicRed": ((0.28, 0.045, 0.035, 1.0), 0.86, 0.0),
    "MAT_CivicYellow": ((0.48, 0.35, 0.07, 1.0), 0.86, 0.0),
    "MAT_CivicLeaf": ((0.10, 0.23, 0.10, 1.0), 0.70, 0.0),
    # Paleta compartida amb l'hospital.
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_HospitalWhite": ((0.60, 0.60, 0.54, 1.0), 0.58, 0.0),
    "MAT_HospitalGreen": ((0.15, 0.30, 0.23, 1.0), 0.52, 0.0),
    "MAT_EnamelWhite": ((0.64, 0.64, 0.58, 1.0), 0.26, 0.15),
    "MAT_Steel": ((0.34, 0.37, 0.41, 1.0), 0.33, 1.0),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.90, 0.0),
    "MAT_Stone": ((0.48, 0.46, 0.41, 1.0), 0.86, 0.0),
    "MAT_GlassDirty": ((0.16, 0.20, 0.19, 1.0), 0.10, 0.0),
    "MAT_GlassWindow": ((0.035, 0.055, 0.065, 1.0), 0.10, 0.35),
    "MAT_ScreenGreen": ((0.08, 0.26, 0.20, 1.0), 0.2, 0.0),
    "MAT_ScreenAmber": ((0.28, 0.17, 0.05, 1.0), 0.2, 0.0),
    "MAT_RedLight": ((0.60, 0.05, 0.03, 1.0), 0.35, 0.0),
    "MAT_ColdLight": ((0.68, 0.80, 0.76, 1.0), 0.25, 0.0),
    "MAT_WarmLight": ((0.95, 0.72, 0.40, 1.0), 0.25, 0.0),
})
L.MATERIALS["MAT_Iron"] = ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85)


def caster(loc, radius=0.05, width=0.04):
    x, y, z = loc
    p = [
        cylinder(radius, width, (x, y, z), (0, pi * 0.5, 0), "MAT_Iron", segments=16, bevel=0.006),
        cylinder(radius * 0.42, width + 0.02, (x, y, z), (0, pi * 0.5, 0), "MAT_Rust", segments=12),
        box((0.035, width + 0.025, radius * 1.5), (x, y, z + radius * 1.4), mat_name="MAT_Steel", bevel=0.006),
    ]
    return p


def gooseneck_mic(base, height=0.32, lean=(0.10, -0.06)):
    """Micròfon de coll d'oca amb base de disc."""
    bx, by, bz = base
    p = [
        cylinder(0.055, 0.025, (bx, by, bz + 0.0125), mat_name="MAT_Iron", segments=14, bevel=0.004),
        cylinder(0.014, height * 0.55, (bx, by, bz + 0.025 + height * 0.275), mat_name="MAT_Steel", segments=8),
        bar3((bx, by, bz + 0.025 + height * 0.55),
             (bx + lean[0], by + lean[1], bz + height), 0.018, 0.018, "MAT_Steel", 0.003, "MicColl"),
        cylinder(0.026, 0.065, (bx + lean[0] * 1.12, by + lean[1] * 1.12, bz + height + 0.012),
                 rot=(radians(65), 0, 0), mat_name="MAT_Iron", segments=12, bevel=0.008),
    ]
    return p


def leaf_blade(base, length, width, tilt_deg, yaw_deg, mat="MAT_CivicLeaf"):
    """Fulla afilada en el pla XZ local, inclinada i girada al voltant de Z."""
    w = width
    pts = [(0.0, 0.0), (w * 0.42, length * 0.22), (w * 0.48, length * 0.55),
           (w * 0.26, length * 0.86), (0.0, length), (-w * 0.26, length * 0.86),
           (-w * 0.48, length * 0.55), (-w * 0.42, length * 0.22)]
    return prism_xz(pts, 0.016, y=0.0, mat_name=mat, bevel=0.004,
                    loc=base, rot=(radians(tilt_deg), 0.0, radians(yaw_deg)), name="Fulla")


# ---------------------------------------------------------------------------
# 1. Taulell d'informació (3,6 m)
# ---------------------------------------------------------------------------
def ah_reception_counter():
    p = []
    p.append(box((3.44, 0.78, 0.10), (0, 0, 0.05), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(box((3.52, 0.84, 0.84), (0, 0, 0.52), mat_name="MAT_ConcreteRaw", bevel=0.022))
    for sx in (-1, 1):
        p.append(box((0.20, 0.90, 0.96), (sx * 1.68, 0, 0.50), mat_name="MAT_ConcreteDark", bevel=0.016))
    # Front de llistons de roure i faixa ocra
    for i in range(6):
        cx = -1.25 + i * 0.50
        p.append(box((0.45, 0.03, 0.56), (cx, -0.43, 0.53), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((3.30, 0.015, 0.07), (0, -0.425, 0.86), mat_name="MAT_CivicOchre", bevel=0.004))
    p.append(box((3.36, 0.02, 0.035), (0, -0.435, 0.15), mat_name="MAT_Steel", bevel=0.006))
    # Sobre de terratzo i cantell d'acer
    p.append(box((3.60, 0.90, 0.07), (0, 0, 0.985), mat_name="MAT_CivicTerrazzo", bevel=0.018))
    p.append(box((3.60, 0.025, 0.035), (0, -0.438, 0.985), mat_name="MAT_Steel", bevel=0.006))
    # Mampara de vidre brut amb muntants d'acer i pas central lliure
    for x in (-1.72, -0.60, 0.60, 1.72):
        p.append(box((0.04, 0.04, 0.58), (x, -0.18, 1.31), mat_name="MAT_Steel", bevel=0.009))
    p.append(box((3.48, 0.04, 0.04), (0, -0.18, 1.60), mat_name="MAT_Steel", bevel=0.009))
    for x in (-1.16, 1.16):
        p.append(box((1.06, 0.02, 0.46), (x, -0.18, 1.32), mat_name="MAT_GlassDirty", bevel=0.003))
    # Taulell interior del personal: monitor CRT, teclat i safata
    p.append(box((3.20, 0.34, 0.04), (0, 0.23, 1.06), mat_name="MAT_Plywood", bevel=0.01))
    p.append(box((0.44, 0.10, 0.34), (-0.95, 0.20, 1.27), mat_name="MAT_CivicCream", bevel=0.02))
    p.append(box((0.36, 0.02, 0.26), (-0.95, 0.145, 1.28), mat_name="MAT_ScreenAmber", bevel=0.004))
    p.append(box((0.42, 0.16, 0.03), (-0.95, 0.06, 1.095), mat_name="MAT_CivicCream", bevel=0.008))
    p.append(box((0.34, 0.26, 0.02), (0.70, -0.02, 1.03), rot=(0, 0, radians(8)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.30, 0.22, 0.02), (0.62, 0.0, 1.05), rot=(0, 0, radians(-5)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.24, 0.18, 0.025), (-0.40, -0.08, 1.035), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((3.40, 0.02, 0.10), (0, 0.432, 0.12), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "AH_ReceptionCounter")


# ---------------------------------------------------------------------------
# 2. Taulell de registre (5,2 m, quatre finestres)
# ---------------------------------------------------------------------------
def ah_registry_counter():
    p = []
    p.append(box((5.00, 0.86, 0.10), (0, 0, 0.05), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(box((5.12, 0.92, 0.86), (0, 0, 0.53), mat_name="MAT_ConcreteRaw", bevel=0.022))
    for sx in (-1, 1):
        # Els pilastres laterals sobreïxen del cos i queden 2 cm endins del
        # sobre de terratzo: així cap cara exterior coincideix amb el cos, els
        # llistons de fusta ni el terratzo (sense z-fighting).
        p.append(box((0.26, 0.96, 1.00), (sx * 2.45, 0, 0.52), mat_name="MAT_ConcreteDark", bevel=0.016))
    for i in range(5):
        cx = -2.0 + i * 1.0
        p.append(box((0.86, 0.03, 0.62), (cx, -0.475, 0.54), mat_name="MAT_CivicWood", bevel=0.012))
        p.append(box((0.04, 0.02, 0.16), (cx + 0.36, -0.495, 0.55), mat_name="MAT_Steel", bevel=0.005))
    p.append(box((4.80, 0.015, 0.06), (0, -0.47, 0.88), mat_name="MAT_CivicOchre", bevel=0.004))
    p.append(box((5.00, 0.02, 0.04), (0, -0.482, 0.14), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((5.20, 0.98, 0.07), (0, 0, 1.025), mat_name="MAT_CivicTerrazzo", bevel=0.018))
    # Filet d'acer 3 cm més curt que el sobre a cada extrem perquè les cares
    # laterals no comparteixin pla amb les del terratzo.
    p.append(box((5.14, 0.028, 0.035), (0, -0.478, 1.025), mat_name="MAT_Steel", bevel=0.006))
    # Mampara de vidre amb quatre finestres i pas central
    for x in (-2.46, -1.48, -0.50, 0.50, 1.48, 2.46):
        p.append(box((0.04, 0.04, 0.58), (x, -0.26, 1.35), mat_name="MAT_Steel", bevel=0.009))
    p.append(box((4.96, 0.04, 0.04), (0, -0.26, 1.64), mat_name="MAT_Steel", bevel=0.009))
    for x in (-1.97, -0.99, 0.99, 1.97):
        p.append(box((0.90, 0.02, 0.47), (x, -0.26, 1.36), mat_name="MAT_GlassDirty", bevel=0.003))
    # Taulell interior i dos llocs de treball
    p.append(box((4.80, 0.38, 0.04), (0, 0.25, 1.10), mat_name="MAT_Plywood", bevel=0.01))
    for x in (-1.2, 0.35):
        p.append(box((0.44, 0.10, 0.34), (x, 0.20, 1.31), mat_name="MAT_CivicCream", bevel=0.02))
        p.append(box((0.36, 0.02, 0.26), (x, 0.145, 1.32), mat_name="MAT_ScreenAmber", bevel=0.004))
        p.append(box((0.42, 0.16, 0.03), (x, 0.05, 1.135), mat_name="MAT_CivicCream", bevel=0.008))
    for i in range(3):
        p.append(box((0.32, 0.24, 0.022), (1.55, 0.02, 1.085 + i * 0.026),
                     rot=(0, 0, radians(-4 + i * 4)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.42, 0.28, 0.18), (-0.25, 0.10, 1.20), mat_name="MAT_CivicOlive", bevel=0.012))
    p.append(box((0.34, 0.22, 0.012), (-0.25, 0.02, 1.295), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((5.00, 0.02, 0.10), (0, 0.472, 0.12), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "AH_RegistryCounter")


# ---------------------------------------------------------------------------
# 3. Escriptori de funcionari (2,3 m)
# ---------------------------------------------------------------------------
def ah_office_desk():
    p = []
    # Bastidor d'acer i potes patí
    for sx in (-1.05, 1.05):
        for sy in (-0.40, 0.40):
            p.append(box((0.06, 0.06, 0.70), (sx, sy, 0.37), mat_name="MAT_Steel", bevel=0.01))
        p.append(box((0.07, 0.92, 0.05), (sx, 0, 0.025), mat_name="MAT_Iron", bevel=0.008))
        p.append(box((0.06, 0.86, 0.06), (sx, 0, 0.68), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.06, 0.05, 0.06), (0, 0.40, 0.68), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.30, 1.00, 0.055), (0, 0, 0.7475), mat_name="MAT_CivicWood", bevel=0.016))
    # Panell frontal ocra (cost visitant -Y)
    p.append(box((1.82, 0.035, 0.40), (0, -0.36, 0.54), mat_name="MAT_CivicOchre", bevel=0.01))
    p.append(box((1.86, 0.045, 0.035), (0, -0.36, 0.755), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((1.86, 0.045, 0.035), (0, -0.36, 0.33), mat_name="MAT_Steel", bevel=0.006))
    # Calaixera penjada a la dreta
    p.append(box((0.44, 0.62, 0.48), (0.78, 0.03, 0.47), mat_name="MAT_CivicOlive", bevel=0.015))
    for i in range(3):
        z = 0.64 - i * 0.17
        p.append(box((0.38, 0.025, 0.135), (0.78, -0.295, z), mat_name="MAT_CivicCream", bevel=0.008))
        p.append(box((0.14, 0.03, 0.022), (0.78, -0.315, z + 0.01), mat_name="MAT_Steel", bevel=0.005))
    p.append(cylinder(0.035, 0.02, (0.25, 0.0, 0.775), mat_name="MAT_Iron", segments=14))
    # Carpeta i fulls

    p.append(box((0.42, 0.30, 0.025), (-0.55, 0.12, 0.787), rot=(0, 0, radians(-6)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.32, 0.24, 0.015), (-0.50, 0.10, 0.807), rot=(0, 0, radians(4)), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((0.50, 0.04, 0.03), (0.72, 0.38, 0.14), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "AH_OfficeDesk")


# ---------------------------------------------------------------------------
# 4. Escriptori presidencial de l'Alcalde (2,8 m)
# ---------------------------------------------------------------------------
def ah_mayor_desk():
    p = []
    for sx in (-1.04, 1.04):
        p.append(box((0.48, 1.08, 0.07), (sx, 0, 0.035), mat_name="MAT_ConcreteDark", bevel=0.012))
        p.append(box((0.42, 1.02, 0.66), (sx, 0, 0.39), mat_name="MAT_CivicConcreteWarm", bevel=0.02))
        # Llistons de roure a la cara visitant (-Y)
        for k in range(3):
            p.append(box((0.07, 0.025, 0.50), (sx - 0.11 + k * 0.11, -0.522, 0.40),
                         mat_name="MAT_CivicWood", bevel=0.008))
        # Calaixos a la cara del personal (+Y) de la cònsol dreta
        if sx > 0:
            for i in range(3):
                z = 0.56 - i * 0.17
                p.append(box((0.34, 0.025, 0.135), (sx, 0.522, z), mat_name="MAT_CivicCream", bevel=0.008))
                p.append(box((0.12, 0.03, 0.02), (sx, 0.542, z + 0.01), mat_name="MAT_Steel", bevel=0.005))
    # Panell central de fusta amb relleu institucional
    p.append(box((1.86, 0.07, 0.60), (0, -0.42, 0.43), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((1.10, 0.03, 0.30), (0, -0.462, 0.45), mat_name="MAT_CivicOchre", bevel=0.01))
    for k in range(3):
        p.append(box((0.72 - k * 0.14, 0.025, 0.045), (0, -0.482, 0.54 - k * 0.09),
                     mat_name="MAT_Steel", bevel=0.006))
    # Sobre amb tapet de cuir i filets d'acer
    p.append(box((2.80, 1.15, 0.07), (0, 0, 0.785), mat_name="MAT_CivicWood", bevel=0.018))
    p.append(box((1.28, 0.64, 0.014), (0, 0, 0.827), mat_name="MAT_CivicLeather", bevel=0.01))
    for sy in (-1, 1):
        p.append(box((1.38, 0.022, 0.008), (0, sy * 0.34, 0.834), mat_name="MAT_Steel", bevel=0.003))
    for sx in (-1, 1):
        p.append(box((0.022, 0.70, 0.008), (sx * 0.70, 0, 0.834), mat_name="MAT_Steel", bevel=0.003))
    # Portaplomes, carpeta i telèfon
    p.append(box((0.26, 0.16, 0.025), (-0.92, 0.05, 0.838), mat_name="MAT_CivicWood", bevel=0.008))
    p.append(box((0.40, 0.30, 0.022), (0.55, -0.12, 0.842), rot=(0, 0, radians(-5)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.20, 0.22, 0.07), (0.95, 0.28, 0.855), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((0.24, 0.08, 0.05), (0.95, 0.28, 0.91), mat_name="MAT_Iron", bevel=0.012))
    return finish_asset(p, "AH_MayorDesk")


# ---------------------------------------------------------------------------
# 5. Taula de dibuix (urbanisme)
# ---------------------------------------------------------------------------
def ah_drafting_table():
    p = []
    for sx in (-1.02, 1.02):
        for sy in (-0.48, 0.48):
            p.append(box((0.07, 0.07, 0.80), (sx, sy, 0.42), mat_name="MAT_Steel", bevel=0.01))
            p.append(box((0.12, 0.12, 0.025), (sx, sy, 0.0125), mat_name="MAT_Iron", bevel=0.006))
        p.append(box((0.06, 1.06, 0.06), (sx, 0, 0.36), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.02, 0.07, 0.06), (0, -0.48, 0.36), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.02, 0.07, 0.06), (0, 0.48, 0.36), mat_name="MAT_Steel", bevel=0.008))
    tilt = radians(-9.0)
    p.append(box((2.40, 1.35, 0.06), (0, 0, 0.86), rot=(tilt, 0, 0), mat_name="MAT_CivicWood", bevel=0.016))
    # Llibreta de dibuix i papers
    p.append(box((1.58, 0.96, 0.01), (-0.25, 0.0, 0.898), rot=(tilt, 0, 0), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((0.42, 0.58, 0.012), (0.78, -0.10, 0.902), rot=(tilt, 0, radians(8)), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((1.58, 0.04, 0.025), (-0.25, -0.38, 0.94), rot=(tilt, 0, 0), mat_name="MAT_Steel", bevel=0.006))
    # Regle paral·lela i rotllo de plànols
    p.append(cylinder(0.045, 1.62, (-0.25, 0.56, 0.97), rot=(0, pi * 0.5, 0), mat_name="MAT_Paper", segments=16))
    p.append(cylinder(0.03, 0.55, (1.05, -0.42, 0.93), rot=(radians(90), 0, radians(24)), mat_name="MAT_Paper", segments=14))
    # Llum de dibuix articulat
    p.append(box((0.18, 0.14, 0.03), (-1.02, 0.44, 0.94), rot=(tilt, 0, 0), mat_name="MAT_Iron", bevel=0.008))
    p.append(bar3((-1.02, 0.44, 0.95), (-1.05, 0.28, 1.22), 0.035, 0.035, "MAT_Steel", 0.008, "BracLlum"))
    p.append(bar3((-1.05, 0.28, 1.22), (-0.82, 0.02, 1.18), 0.035, 0.035, "MAT_Steel", 0.008, "BracLlum"))
    p.append(box((0.34, 0.15, 0.08), (-0.78, 0.0, 1.15), rot=(0, 0, radians(-18)), mat_name="MAT_CivicOlive", bevel=0.02))
    p.append(box((0.28, 0.11, 0.015), (-0.78, 0.0, 1.108), rot=(0, 0, radians(-18)), mat_name="MAT_WarmLight", bevel=0.004))
    return finish_asset(p, "AH_DraftingTable")


# ---------------------------------------------------------------------------
# 6. Ordinador CRT d'oficina
# ---------------------------------------------------------------------------
def ah_crt_computer():
    p = []
    # Torre
    p.append(box((0.20, 0.48, 0.42), (-0.34, 0.02, 0.21), mat_name="MAT_CivicCream", bevel=0.015))
    p.append(box((0.17, 0.02, 0.06), (-0.34, -0.225, 0.33), mat_name="MAT_ConcreteDark", bevel=0.006))
    p.append(box((0.17, 0.02, 0.05), (-0.34, -0.225, 0.24), mat_name="MAT_ConcreteDark", bevel=0.006))
    p.append(box((0.06, 0.02, 0.03), (-0.30, -0.238, 0.16), mat_name="MAT_ScreenAmber", bevel=0.004))
    # Monitor CRT amb panxa escalonada
    p.append(box((0.32, 0.18, 0.14), (0.11, -0.03, 0.09), mat_name="MAT_CivicCream", bevel=0.012))
    p.append(box((0.44, 0.24, 0.36), (0.11, -0.11, 0.29), mat_name="MAT_CivicCream", bevel=0.02))
    p.append(box((0.36, 0.03, 0.27), (0.11, -0.238, 0.30), mat_name="MAT_ConcreteDark", bevel=0.008))
    p.append(box((0.32, 0.02, 0.23), (0.11, -0.252, 0.30), mat_name="MAT_ScreenAmber", bevel=0.01))
    p.append(box((0.30, 0.16, 0.30), (0.11, 0.06, 0.29), mat_name="MAT_CivicCream", bevel=0.02))
    for i in range(5):
        p.append(box((0.26, 0.012, 0.012), (0.11, 0.145, 0.21 + i * 0.04), mat_name="MAT_ConcreteDark", bevel=0.002))
    # Teclat
    p.append(box((0.52, 0.18, 0.035), (0.11, -0.32, 0.0175), rot=(0, 0, radians(-3)), mat_name="MAT_CivicCream", bevel=0.01))
    for r in range(4):
        p.append(box((0.46, 0.022, 0.012), (0.11, -0.33 + r * 0.04, 0.038), rot=(0, 0, radians(-3)),
                     mat_name="MAT_ConcreteDark", bevel=0.002))
    p.append(box((0.03, 0.14, 0.012), (0.35, 0.05, 0.006), mat_name="MAT_Iron", bevel=0.003))
    return finish_asset(p, "AH_CRTComputer")


# ---------------------------------------------------------------------------
# 7. Cadira apilable de funcionari
# ---------------------------------------------------------------------------
def ah_chair():
    p = []
    for sx in (-1, 1):
        x = sx * 0.245
        p.append(bar3((x, -0.235, 0.05), (x, -0.235, 0.43), 0.035, 0.035, "MAT_Steel", 0.008, "Pota"))
        p.append(bar3((x, -0.235, 0.43), (x, 0.21, 0.43), 0.035, 0.035, "MAT_Steel", 0.008, "Seient"))
        p.append(bar3((x, 0.21, 0.41), (x, 0.25, 0.86), 0.035, 0.035, "MAT_Steel", 0.008, "Esquena"))
        p.append(box((0.07, 0.46, 0.025), (x, -0.01, 0.0125), mat_name="MAT_Iron", bevel=0.006))
    p.append(bar3((-0.245, 0.18, 0.43), (0.245, 0.18, 0.43), 0.03, 0.03, "MAT_Steel", 0.007, "Travesser"))
    p.append(bar3((-0.245, -0.22, 0.14), (0.245, -0.22, 0.14), 0.03, 0.03, "MAT_Steel", 0.007, "Travesser"))
    # Seient i respatller de fusta motllurada amb coixí de roba
    p.append(box((0.50, 0.46, 0.05), (0, 0.0, 0.455), mat_name="MAT_CivicWood", bevel=0.02))
    p.append(box((0.44, 0.40, 0.035), (0, 0.0, 0.495), mat_name="MAT_CivicFabric", bevel=0.018))
    p.append(box((0.48, 0.045, 0.30), (0, 0.235, 0.73), rot=(radians(8), 0, 0), mat_name="MAT_CivicWood", bevel=0.02))
    p.append(box((0.42, 0.03, 0.24), (0, 0.208, 0.73), rot=(radians(8), 0, 0), mat_name="MAT_CivicFabric", bevel=0.014))
    p.append(box((0.52, 0.03, 0.03), (0, 0.255, 0.855), rot=(radians(8), 0, 0), mat_name="MAT_Steel", bevel=0.006))
    return finish_asset(p, "AH_Chair")


# ---------------------------------------------------------------------------
# 8. Butaca presidencial de l'Alcalde
# ---------------------------------------------------------------------------
def ah_mayor_chair():
    p = []
    for i in range(5):
        a = tau * i / 5.0
        tip = (cos(a) * 0.30, sin(a) * 0.30, 0.085)
        p.extend(caster((tip[0], tip[1], 0.05), 0.045, 0.035))
        p.append(bar3((0, 0, 0.16), tip, 0.035, 0.035, "MAT_Steel", 0.008, "Brac"))
    p.append(cylinder(0.045, 0.30, (0, 0, 0.33), mat_name="MAT_Chrome", segments=18, bevel=0.008))
    p.append(cylinder(0.075, 0.05, (0, 0, 0.20), mat_name="MAT_Steel", segments=18, bevel=0.01))
    p.append(box((0.64, 0.60, 0.05), (0, 0, 0.49), mat_name="MAT_CivicWood", bevel=0.02))
    p.append(box((0.60, 0.55, 0.13), (0, -0.01, 0.57), mat_name="MAT_CivicLeather", bevel=0.04, segs=2))
    # Respatller alt de cuir amb botons i carcassa de fusta
    p.append(box((0.60, 0.12, 0.64), (0, 0.235, 0.91), rot=(radians(7), 0, 0), mat_name="MAT_CivicLeather", bevel=0.045, segs=2))
    p.append(box((0.66, 0.045, 0.70), (0, 0.30, 0.90), rot=(radians(7), 0, 0), mat_name="MAT_CivicWood", bevel=0.02))
    for i in range(3):
        p.append(cylinder(0.022, 0.018, (-0.16 + i * 0.16, 0.162, 0.92), rot=(radians(83), 0, 0),
                          mat_name="MAT_Steel", segments=10))
    for i in range(2):
        p.append(box((0.50, 0.012, 0.016), (0, 0.184, 0.82 + i * 0.20), rot=(radians(7), 0, 0),
                     mat_name="MAT_CivicWood", bevel=0.003))
    p.append(bar3((0, 0.28, 0.52), (0, 0.34, 0.86), 0.05, 0.04, "MAT_Steel", 0.01, "Espina"))
    for sx in (-1, 1):
        x = sx * 0.32
        p.append(bar3((x, -0.02, 0.50), (x, -0.04, 0.70), 0.04, 0.04, "MAT_Steel", 0.008, "Brac"))
        p.append(box((0.07, 0.40, 0.055), (x, -0.04, 0.735), mat_name="MAT_CivicLeather", bevel=0.02))
        p.append(box((0.045, 0.36, 0.03), (x, -0.04, 0.70), mat_name="MAT_CivicWood", bevel=0.008))
    return finish_asset(p, "AH_MayorChair")


# ---------------------------------------------------------------------------
# 9. Taula modular de plens / reunions (2,875 m)
# ---------------------------------------------------------------------------
def ah_plenum_table():
    p = []
    p.append(box((2.875, 1.70, 0.065), (0, 0, 0.7475), mat_name="MAT_CivicWood", bevel=0.02))
    p.append(box((2.50, 0.34, 0.012), (0, 0, 0.784), mat_name="MAT_CivicLeather", bevel=0.006))
    for x in (-0.95, 0.95):
        p.append(box((0.32, 1.36, 0.045), (x, 0, 0.0225), mat_name="MAT_Steel", bevel=0.012))
        p.append(box((0.22, 1.22, 0.68), (x, 0, 0.36), mat_name="MAT_CivicConcreteWarm", bevel=0.02))
        p.append(box((0.28, 1.28, 0.055), (x, 0, 0.70), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((1.80, 0.10, 0.09), (0, 0, 0.66), mat_name="MAT_Steel", bevel=0.012))
    for x in (-0.70, 0.70):
        p.append(box((0.24, 0.24, 0.014), (x, 0, 0.786), mat_name="MAT_ConcreteDark", bevel=0.004))
    # Safata de documents i micròfons de coll d'oca
    p.append(box((0.34, 0.26, 0.02), (-1.18, 0.35, 0.792), rot=(0, 0, radians(6)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.30, 0.22, 0.015), (-1.14, 0.33, 0.808), rot=(0, 0, radians(-4)), mat_name="MAT_Paper", bevel=0.003))
    p.extend(gooseneck_mic((-0.70, -0.34, 0.78), 0.34, (0.08, 0.10)))
    p.extend(gooseneck_mic((0.70, 0.34, 0.78), 0.34, (-0.08, -0.10)))
    return finish_asset(p, "AH_PlenumTable")


# ---------------------------------------------------------------------------
# 10. Taula de lectura de biblioteca (2,5 m) amb llums integrats
# ---------------------------------------------------------------------------
def ah_library_table():
    p = []
    p.append(box((2.50, 1.40, 0.06), (0, 0, 0.75), mat_name="MAT_CivicWood", bevel=0.016))
    for sx in (-1.10, 1.10):
        for sy in (-0.55, 0.55):
            p.append(box((0.07, 0.07, 0.72), (sx, sy, 0.36), mat_name="MAT_Steel", bevel=0.01))
            p.append(box((0.12, 0.12, 0.025), (sx, sy, 0.0125), mat_name="MAT_Iron", bevel=0.005))
        p.append(box((0.06, 1.14, 0.06), (sx, 0, 0.66), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.20, 0.06, 0.06), (0, 0, 0.12), mat_name="MAT_Steel", bevel=0.008))
    # Barra central amb dues llums de biblioteca
    for x in (-0.88, 0.88):
        p.append(box((0.045, 0.045, 0.46), (x, 0, 1.00), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((1.92, 0.05, 0.045), (0, 0, 1.21), mat_name="MAT_Steel", bevel=0.008))
    for x in (-0.48, 0.48):
        p.append(box((0.44, 0.16, 0.09), (x, 0, 1.21), mat_name="MAT_CivicOlive", bevel=0.02))
        p.append(box((0.38, 0.12, 0.014), (x, 0, 1.158), mat_name="MAT_WarmLight", bevel=0.004))
    p.append(box((0.03, 0.03, 0.36), (-0.88, 0.05, 1.03), mat_name="MAT_Iron", bevel=0.005))
    # Llibres i papers
    p.append(box((0.36, 0.28, 0.03), (-0.62, 0.28, 0.795), rot=(0, 0, radians(8)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.30, 0.22, 0.055), (0.55, -0.26, 0.81), rot=(0, 0, radians(-12)), mat_name="MAT_CivicRed", bevel=0.008))
    p.append(box((0.28, 0.20, 0.045), (0.54, -0.25, 0.858), rot=(0, 0, radians(-3)), mat_name="MAT_CivicOlive", bevel=0.008))
    p.append(cylinder(0.03, 0.17, (0.98, 0.34, 0.80), rot=(0, pi * 0.5, 0), mat_name="MAT_CivicWood", segments=10))
    return finish_asset(p, "AH_LibraryTable")


# ---------------------------------------------------------------------------
# 11. Faristol de la sala de plens
# ---------------------------------------------------------------------------
def ah_podium():
    p = []
    p.append(box((1.10, 0.80, 0.08), (0, 0, 0.04), mat_name="MAT_ConcreteDark", bevel=0.014))
    p.append(box((1.05, 0.68, 0.95), (0, 0, 0.555), mat_name="MAT_CivicConcreteWarm", bevel=0.022))
    # Frontal de roure amb escut ocra i acer
    p.append(box((0.86, 0.035, 0.62), (0, -0.35, 0.57), mat_name="MAT_CivicWood", bevel=0.014))
    p.append(box((0.30, 0.02, 0.30), (0, -0.375, 0.62), rot=(0, radians(45), 0), mat_name="MAT_CivicOchre", bevel=0.01))
    p.append(box((0.20, 0.024, 0.20), (0, -0.382, 0.62), rot=(0, radians(45), 0), mat_name="MAT_Steel", bevel=0.008))
    for sx in (-1, 1):
        p.append(box((0.045, 0.03, 0.60), (sx * 0.39, -0.372, 0.57), mat_name="MAT_Steel", bevel=0.006))
    # Faristol inclinat
    p.append(box((1.15, 0.80, 0.06), (0, 0, 1.055), rot=(radians(-12), 0, 0), mat_name="MAT_CivicWood", bevel=0.016))
    p.append(box((1.15, 0.05, 0.05), (0, -0.40, 1.00), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.42, 0.30, 0.01), (0, 0.02, 1.095), rot=(radians(-12), 0, 0), mat_name="MAT_Paper", bevel=0.003))
    p.extend(gooseneck_mic((0.12, 0.10, 1.04), 0.40, (-0.10, -0.16)))
    p.append(box((0.16, 0.12, 0.03), (-0.38, 0.10, 1.085), rot=(radians(-12), 0, 0), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.12, 0.09, 0.014), (-0.38, 0.10, 1.105), rot=(radians(-12), 0, 0), mat_name="MAT_WarmLight", bevel=0.003))
    return finish_asset(p, "AH_Podium")


# ---------------------------------------------------------------------------
# 12. Banc públic Brutalista
# ---------------------------------------------------------------------------
def ah_bench():
    p = []
    for x in (-1.05, 1.05):
        p.append(box((0.20, 0.56, 0.06), (x, 0, 0.03), mat_name="MAT_ConcreteDark", bevel=0.01))
        p.append(box((0.16, 0.50, 0.60), (x, 0, 0.34), mat_name="MAT_CivicConcreteWarm", bevel=0.022))
        p.append(box((0.06, 0.06, 0.44), (x, 0.25, 0.55), rot=(radians(-7), 0, 0), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.14, 0.46, 0.58), (0, 0, 0.32), mat_name="MAT_CivicConcreteWarm", bevel=0.02))
    p.append(box((2.30, 0.05, 0.05), (0, -0.20, 0.42), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.30, 0.05, 0.05), (0, 0.20, 0.42), mat_name="MAT_Steel", bevel=0.008))
    for i in range(5):
        p.append(box((2.46, 0.075, 0.045), (0, -0.235 + i * 0.095, 0.485), mat_name="MAT_CivicWood", bevel=0.012))
    for z, y in ((0.67, 0.245), (0.81, 0.285)):
        p.append(box((2.46, 0.045, 0.115), (0, y, z), rot=(radians(-6), 0, 0), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((2.30, 0.04, 0.04), (0, 0.305, 0.88), rot=(radians(-6), 0, 0), mat_name="MAT_Steel", bevel=0.008))
    return finish_asset(p, "AH_Bench")


# ---------------------------------------------------------------------------
# 13. Prestatgeria / biblioteca municipal
# ---------------------------------------------------------------------------
def ah_bookshelf():
    p = []
    p.append(box((2.40, 0.03, 2.35), (0, 0.21, 1.175), mat_name="MAT_CivicOlive", bevel=0.008))
    for sx in (-1, 1):
        p.append(box((0.06, 0.45, 2.35), (sx * 1.17, 0, 1.175), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((2.40, 0.45, 0.06), (0, 0, 0.03), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((2.40, 0.45, 0.06), (0, 0, 2.32), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((2.30, 0.03, 0.10), (0, -0.205, 0.07), mat_name="MAT_Steel", bevel=0.006))
    shelf_z = [0.52, 1.00, 1.48, 1.94]
    for z in shelf_z:
        p.append(box((2.28, 0.38, 0.04), (0, -0.01, z), mat_name="MAT_CivicWood", bevel=0.008))
    # Llibres de colors variats, alguns inclinats i algun buit
    book_mats = ["MAT_CivicRed", "MAT_CivicOlive", "MAT_CivicYellow", "MAT_CivicLeather",
                 "MAT_Linen", "MAT_FabricBurgundy", "MAT_FabricEmerald", "MAT_Paper"]
    base_levels = [0.06, 0.54, 1.02, 1.50, 1.96]
    for level_i, base in enumerate(base_levels):
        x = -1.08
        b = 0
        while x < 1.02:
            step = 0.045 + 0.018 * ((b * 5 + level_i * 3) % 4)
            if (b * 7 + level_i * 11) % 9 == 0:
                x += 0.16
                b += 1
                continue
            h = 0.26 + 0.035 * ((b * 3 + level_i) % 4)
            d = 0.20 + 0.025 * ((b + level_i) % 3)
            mat = book_mats[(b * 3 + level_i * 2) % len(book_mats)]
            tilt = radians(7) if (b % 11 == 4) else 0.0
            p.append(box((step - 0.012, d, h), (x + step * 0.5, -0.05, base + h * 0.5),
                         rot=(0, tilt, 0), mat_name=mat, bevel=0.008))
            p.append(box((step - 0.03, d * 0.55, 0.035), (x + step * 0.5, -0.05, base + h * 0.72),
                         mat_name="MAT_CivicYellow" if mat != "MAT_CivicYellow" else "MAT_CivicRed", bevel=0.003))
            x += step
            b += 1
        # Un llibre ajagut al final d'algun prestatge
        if level_i % 2 == 0:
            p.append(box((0.28, 0.22, 0.055), (0.62, -0.04, base + 0.03), rot=(0, 0, radians(4)),
                         mat_name=book_mats[(level_i + 3) % len(book_mats)], bevel=0.008))
    return finish_asset(p, "AH_Bookshelf")


# ---------------------------------------------------------------------------
# 14. Arxivador metàl·lic de quatre calaixos
# ---------------------------------------------------------------------------
def ah_filing_cabinet():
    p = []
    p.append(box((0.60, 0.56, 0.07), (0, 0, 0.035), mat_name="MAT_Iron", bevel=0.01))
    p.append(box((0.64, 0.60, 1.30), (0, 0, 0.72), mat_name="MAT_CivicOlive", bevel=0.016))
    p.append(box((0.66, 0.62, 0.035), (0, 0, 1.3875), mat_name="MAT_Steel", bevel=0.01))
    for i in range(4):
        z = 0.225 + i * 0.285
        if i == 2:
            p.append(box((0.56, 0.26, 0.045), (0, -0.42, z - 0.10), mat_name="MAT_CivicOlive", bevel=0.01))
            p.append(box((0.56, 0.045, 0.25), (0, -0.54, z), mat_name="MAT_CivicOlive", bevel=0.01))
            for sx in (-0.27, 0.27):
                p.append(box((0.03, 0.26, 0.22), (sx, -0.42, z), mat_name="MAT_CivicOlive", bevel=0.005))
            for k in range(3):
                p.append(box((0.48, 0.20, 0.015), (0, -0.41, z - 0.04 + k * 0.06), mat_name="MAT_Paper", bevel=0.003))
            p.append(box((0.18, 0.03, 0.028), (0, -0.57, z + 0.02), mat_name="MAT_Chrome", bevel=0.006))
            p.append(box((0.09, 0.012, 0.05), (0, -0.566, z - 0.07), mat_name="MAT_Paper", bevel=0.002))
        else:
            p.append(box((0.56, 0.028, 0.25), (0, -0.305, z), mat_name="MAT_CivicCream", bevel=0.01))
            p.append(box((0.16, 0.03, 0.028), (0, -0.33, z + 0.02), mat_name="MAT_Chrome", bevel=0.006))
            p.append(box((0.09, 0.012, 0.05), (0, -0.322, z - 0.07), mat_name="MAT_Paper", bevel=0.002))
    for i in range(4):
        p.append(box((0.012, 0.02, 0.05), (0.322, 0, 0.25 + i * 0.28), mat_name="MAT_ConcreteDark", bevel=0.002))
    p.append(box((0.64, 0.02, 0.12), (0, -0.302, 0.14), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.02, 0.58, 0.16), (0.322, 0, 0.14), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "AH_FilingCabinet")


# ---------------------------------------------------------------------------
# 15. Vitrina d'exposicions
# ---------------------------------------------------------------------------
def ah_display_case():
    p = []
    p.append(box((2.06, 0.72, 0.07), (0, 0, 0.035), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(box((2.20, 0.80, 0.74), (0, 0, 0.43), mat_name="MAT_CivicConcreteWarm", bevel=0.022))
    p.append(box((1.92, 0.025, 0.46), (0, -0.41, 0.43), mat_name="MAT_CivicWood", bevel=0.014))
    for sx in (-1, 1):
        p.append(box((0.045, 0.03, 0.48), (sx * 0.98, -0.415, 0.43), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((2.24, 0.84, 0.06), (0, 0, 0.83), mat_name="MAT_CivicTerrazzo", bevel=0.012))
    # Urna de vidre amb estructura d'acer
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.035, 0.035, 0.96), (sx * 1.04, sy * 0.34, 1.34), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.16, 0.76, 0.045), (0, 0, 1.82), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((2.04, 0.016, 0.92), (0, -0.34, 1.34), mat_name="MAT_GlassDirty", bevel=0.003))
    p.append(box((2.04, 0.016, 0.92), (0, 0.34, 1.34), mat_name="MAT_GlassDirty", bevel=0.003))
    for sx in (-1, 1):
        p.append(box((0.016, 0.66, 0.92), (sx * 1.08, 0, 1.34), mat_name="MAT_GlassDirty", bevel=0.003))
    p.append(box((2.04, 0.66, 0.016), (0, 0, 1.78), mat_name="MAT_GlassDirty", bevel=0.003))
    # Peces exposades: gerro, llibre d'actes, maqueta i fragment de pedra
    p.append(lathe([(0.0, 0.0), (0.10, 0.0), (0.13, 0.10), (0.09, 0.28), (0.06, 0.34), (0.085, 0.40), (0.0, 0.40)],
                   mat_name="MAT_CivicCream", segments=20, loc=(-0.68, 0.02, 0.86)))
    p.append(box((0.46, 0.34, 0.045), (-0.10, -0.04, 0.882), rot=(0, 0, radians(9)), mat_name="MAT_CivicLeather", bevel=0.01))
    p.append(box((0.40, 0.28, 0.012), (-0.10, -0.04, 0.908), rot=(0, 0, radians(9)), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((0.34, 0.20, 0.12), (0.55, 0.04, 0.92), mat_name="MAT_CivicConcreteWarm", bevel=0.008))
    p.append(box((0.22, 0.14, 0.10), (0.52, 0.04, 1.03), mat_name="MAT_CivicOchre", bevel=0.006))
    p.append(box((0.14, 0.10, 0.07), (0.58, 0.02, 1.11), mat_name="MAT_CivicConcreteWarm", bevel=0.006))
    p.append(box((0.30, 0.22, 0.16), (0.88, -0.10, 0.94), rot=(0, 0, radians(14)), mat_name="MAT_Stone", bevel=0.03))
    return finish_asset(p, "AH_DisplayCase")


# ---------------------------------------------------------------------------
# 16. Tauló d'anuncis de paret (origen al centre del darrere)
# ---------------------------------------------------------------------------
def ah_notice_board():
    p = []
    p.append(box((2.40, 0.04, 1.50), (0, -0.02, 0), mat_name="MAT_CivicOlive", bevel=0.01))
    for sy in (-0.045,):
        p.append(box((2.40, 0.03, 0.07), (0, sy, 0.715), mat_name="MAT_CivicWood", bevel=0.008))
        p.append(box((2.40, 0.03, 0.07), (0, sy, -0.715), mat_name="MAT_CivicWood", bevel=0.008))
        p.append(box((0.07, 0.03, 1.50), (-1.165, sy, 0), mat_name="MAT_CivicWood", bevel=0.008))
        p.append(box((0.07, 0.03, 1.50), (1.165, sy, 0), mat_name="MAT_CivicWood", bevel=0.008))
    p.append(box((2.26, 0.025, 1.36), (0, -0.05, 0), mat_name="MAT_CivicFabric", bevel=0.006))
    # Anuncis i notes clavades
    docs = [(-0.72, 0.30, -6, "MAT_Paper"), (-0.18, 0.36, 4, "MAT_Paper"),
            (0.48, 0.28, -3, "MAT_Paper"), (0.84, 0.18, 7, "MAT_CivicOchre"),
            (-0.80, -0.28, 5, "MAT_CivicOchre"), (-0.22, -0.32, -4, "MAT_Paper"),
            (0.36, -0.26, 2, "MAT_Paper"), (0.78, -0.36, -8, "MAT_Paper")]
    for dx, dz, tilt, m in docs:
        w = 0.34 if m == "MAT_Paper" else 0.28
        h = 0.40 if m == "MAT_Paper" else 0.26
        p.append(box((w, 0.012, h), (dx, -0.072, dz), rot=(0, radians(tilt), 0), mat_name=m, bevel=0.003))
        p.append(box((w * 0.72, 0.008, 0.035), (dx, -0.064, dz + h * 0.30), rot=(0, radians(tilt), 0),
                     mat_name="MAT_ConcreteDark", bevel=0.002))
        p.append(cylinder(0.018, 0.025, (dx, -0.083, dz + h * 0.40), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Steel", segments=10))
    return finish_asset(p, "AH_NoticeBoard")


# ---------------------------------------------------------------------------
# 17. Plànol municipal emmarcat (paret)
# ---------------------------------------------------------------------------
def ah_map_board():
    p = []
    p.append(box((2.00, 0.05, 1.30), (0, -0.025, 0), mat_name="MAT_CivicWood", bevel=0.012))
    for sx in (-0.965, 0.965):
        p.append(box((0.045, 0.03, 1.30), (sx, -0.045, 0), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((1.86, 0.02, 1.16), (0, -0.058, 0), mat_name="MAT_CivicCream", bevel=0.004))
    # Riu, carrers i illes de la trama urbana
    p.append(box((1.62, 0.012, 0.075), (0, -0.072, -0.24), rot=(0, radians(-8), 0), mat_name="MAT_CivicOlive", bevel=0.004))
    for i, (x0, x1, z) in enumerate([(-0.55, 0.55, -0.10), (-0.42, 0.66, 0.10), (-0.62, 0.30, 0.30)]):
        p.append(box((x1 - x0, 0.01, 0.028), ((x0 + x1) * 0.5, -0.075, z), mat_name="MAT_ConcreteDark", bevel=0.002))
    for i in range(5):
        p.append(box((0.028, 0.01, 0.78), (-0.62 + i * 0.31, -0.075, -0.10), mat_name="MAT_ConcreteDark", bevel=0.002))
    blocks = [(-0.48, 0.40, 0.20, 0.14), (-0.18, 0.34, 0.22, 0.18), (0.16, 0.42, 0.20, 0.13),
              (0.46, 0.30, 0.16, 0.16), (-0.42, -0.02, 0.24, 0.13), (-0.10, -0.02, 0.16, 0.14),
              (0.22, 0.0, 0.22, 0.15), (0.52, -0.02, 0.14, 0.12)]
    for bx, bz, bw, bh in blocks:
        p.append(box((bw, 0.012, bh), (bx, -0.078, bz), mat_name="MAT_CivicOchre", bevel=0.004))
    p.append(box((0.32, 0.012, 0.22), (0.36, -0.08, 0.22), rot=(0, radians(10), 0), mat_name="MAT_CivicRed", bevel=0.004))
    p.append(box((0.42, 0.014, 0.045), (-0.36, -0.086, 0.48), mat_name="MAT_Paper", bevel=0.003))
    p.append(cylinder(0.032, 0.02, (0.74, -0.085, 0.45), rot=(pi * 0.5, 0, 0), mat_name="MAT_CivicRed", segments=12))
    return finish_asset(p, "AH_MapBoard")


# ---------------------------------------------------------------------------
# 18. Retrat oficial emmarcat (paret)
# ---------------------------------------------------------------------------
def ah_portrait():
    p = []
    # Marc de roure fosc amb filet d'acer
    p.append(box((1.35, 0.06, 1.80), (0, -0.03, 0), mat_name="MAT_CivicWood", bevel=0.012))
    p.append(box((1.19, 0.03, 1.64), (0, -0.065, 0), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((1.13, 0.02, 1.58), (0, -0.082, 0), mat_name="MAT_CivicOlive", bevel=0.004))
    # Fons geomètric i bust abstracte
    p.append(box((0.52, 0.016, 1.56), (-0.29, -0.094, 0), mat_name="MAT_CivicOlive", bevel=0.003))
    p.append(box((0.56, 0.018, 0.56), (0.28, -0.096, 0.48), rot=(0, radians(45), 0), mat_name="MAT_CivicOchre", bevel=0.004))
    p.append(box((0.68, 0.022, 0.34), (0, -0.105, -0.36), mat_name="MAT_ConcreteDark", bevel=0.03))
    p.append(box((0.26, 0.022, 0.32), (0, -0.11, -0.52), mat_name="MAT_CivicWood", bevel=0.008))
    p.append(box((0.12, 0.022, 0.16), (0, -0.112, -0.16), mat_name="MAT_CivicCream", bevel=0.02))
    # Cap i espatlles en relleu baix (aixafat contra el pla del quadre)
    p.append(sphere(0.16, (0, -0.124, -0.02), mat_name="MAT_CivicCream", scale=(0.95, 0.26, 1.18),
                    segments=18, rings=10))
    p.append(box((0.22, 0.022, 0.13), (-0.02, -0.128, 0.22), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(box((0.16, 0.02, 0.055), (0, -0.128, -0.80), mat_name="MAT_Steel", bevel=0.006))
    return finish_asset(p, "AH_Portrait")


# ---------------------------------------------------------------------------
# 19. Rellotge de paret (paret, centre del darrere)
# ---------------------------------------------------------------------------
def ah_wall_clock():
    p = []
    p.append(cylinder(0.36, 0.07, (0, -0.045, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=32, bevel=0.012))
    p.append(torus(0.35, 0.025, (0, -0.082, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", major_seg=32, minor_seg=8))
    p.append(cylinder(0.325, 0.025, (0, -0.088, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_CivicCream", segments=32, bevel=0.006))
    for i in range(12):
        a = tau * i / 12.0
        r = 0.255
        major = (i % 3 == 0)
        p.append(box((0.03 if major else 0.016, 0.012, 0.085 if major else 0.05),
                     (sin(a) * r, -0.107, cos(a) * r), rot=(0, a, 0),
                     mat_name="MAT_Iron", bevel=0.003))
    p.append(box((0.03, 0.014, 0.18), (0.045, -0.115, 0.075), rot=(0, radians(-32), 0), mat_name="MAT_Iron", bevel=0.004))
    p.append(box((0.026, 0.014, 0.25), (-0.05, -0.118, 0.09), rot=(0, radians(22), 0), mat_name="MAT_Iron", bevel=0.004))
    p.append(cylinder(0.035, 0.03, (0, -0.12, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=14))
    return finish_asset(p, "AH_WallClock")


# ---------------------------------------------------------------------------
# 20. Banderó institucional amb base (bandera d'Espanya)
# ---------------------------------------------------------------------------
def ah_flag_stand():
    p = []
    p.append(box((0.46, 0.46, 0.06), (0, 0, 0.03), mat_name="MAT_ConcreteDark", bevel=0.015))
    p.append(cylinder(0.13, 0.08, (0, 0, 0.10), mat_name="MAT_Steel", segments=20, bevel=0.012))
    p.append(cylinder(0.032, 0.12, (0, 0, 0.20), mat_name="MAT_Iron", segments=16))
    p.append(cylinder(0.027, 2.86, (0, 0, 1.63), mat_name="MAT_Steel", segments=16))
    p.append(sphere(0.055, (0, 0, 3.09), mat_name="MAT_Steel", segments=16, rings=8))
    p.append(cylinder(0.065, 0.035, (0, 0, 3.02), mat_name="MAT_Iron", segments=16))
    # Tela subdividida que cau cap al terra mig enrotllada al voltant del pal,
    # com una bandera interior en repòs (no hi ha vent). Cada fila de la malla
    # és un arc de tela que abraça el pal (plecs radials) i gira en espiral a
    # mesura que baixa, de manera que la bandera queda mig envoltant el màstil
    # fins a gairebé tocar la base. Conserva el forat, un estrip lateral, la
    # cantonada esquinçada i la vora inferior esfilagarsada. El pal queda a
    # l'eix Z (x = y = 0) perquè `hero_pbr.gdshader` (sway_mode = 5) ancori el
    # moviment suau a la part de dalt del drap sense fer-lo onejar.
    flag_drop = 2.58
    top_z = 2.92
    thick = 0.008
    cols = 18
    rows = 40

    def smoothstep(a, b, x):
        t = max(0.0, min(1.0, (x - a) / (b - a)))
        return t * t * (3.0 - 2.0 * t)

    def point(u, v):
        sag = 0.045 * (u ** 1.5)
        z_top = top_z - sag
        hem = 0.055 * smoothstep(0.35, 1.0, u) + 0.018 * sin(u * 13.0 + 0.4) + 0.009 * sin(u * 29.0 + 1.1)
        tatter = 0.050 * exp(-((u - 0.30) / 0.07) ** 2)
        z_bottom = top_z - flag_drop + hem - tatter
        z = z_top - v * (z_top - z_bottom)
        # Espiral d'1,3 voltes al voltant del pal, amb un vaivé perquè el drap
        # no sembli un cargol uniforme, i un arc de més de mitja volta que
        # abraça el màstil.
        center = -pi * 0.5 + 1.05 * tau * (v ** 1.12) + 0.25 * sin(v * 6.0)
        span = radians(245.0 + 30.0 * sin(v * 5.2 + 0.3) - 25.0 * smoothstep(0.75, 1.0, v))
        phi = center + (u - 0.5) * span
        base_r = 0.052 + 0.060 * smoothstep(0.0, 0.55, v) + 0.020 * smoothstep(0.85, 1.0, v)
        # El vol (u cap a 1) s'eixampla cap enfora en despenjar-se, i els plecs
        # radials de la tela plegada creixen des del capdamunt del pal.
        flap = 0.042 * (u ** 1.8) * smoothstep(0.15, 0.70, v) * (1.0 - 0.5 * smoothstep(0.85, 1.0, v))
        fold = 0.022 * sin(u * 5.0 * pi + v * 4.3 + 0.5) * smoothstep(0.02, 0.18, v)
        fold += 0.010 * sin(u * 11.0 * pi - v * 2.7) * smoothstep(0.05, 0.25, v)
        loose = 0.012 * sin(v * 11.0 + u * 2.0) * smoothstep(0.10, 0.30, v)
        r = base_r + flap + fold + loose
        return (r, phi, z)

    def alive(c, r):
        u = (float(c) + 0.5) / float(cols)
        v = (float(r) + 0.5) / float(rows)
        # Forat irregular a la meitat inferior del drap.
        if ((u - 0.62) / 0.120) ** 2 + ((v - 0.58) / 0.050) ** 2 < 1.0:
            return False
        # Estrip lateral a l'alçada del groc.
        if 0.38 <= v <= 0.52 and u > 0.94:
            return False
        # Cantonada inferior del vol estripada.
        if u > 0.88 and v > 0.91:
            return False
        # Petit estrip a la cantonada superior del vol.
        if u > 0.94 and v < 0.05:
            return False
        # Mosses irregulars a la vora inferior esfilagarsada.
        if v > 0.95 and ((0.52 < u < 0.60) or (0.14 < u < 0.21)):
            return False
        return True

    def face_mat(c, r):
        v = (float(r) + 0.5) / float(rows)
        return 0 if (v < 0.25 or v >= 0.75) else 1

    verts = []
    faces = []
    mats = []
    vid = {}

    def add_vert(layer, i, j):
        key = (layer, i, j)
        if key in vid:
            return vid[key]
        u = float(i) / float(cols)
        v = float(j) / float(rows)
        r, phi, z = point(u, v)
        r += (-thick * 0.5 if layer == 0 else thick * 0.5)
        x = r * cos(phi)
        y = r * sin(phi)
        idx = len(verts)
        verts.append((x, y, z))
        vid[key] = idx
        return idx

    for r in range(rows):
        for c in range(cols):
            if not alive(c, r):
                continue
            m = face_mat(c, r)
            f00 = add_vert(0, c, r)
            f10 = add_vert(0, c + 1, r)
            f11 = add_vert(0, c + 1, r + 1)
            f01 = add_vert(0, c, r + 1)
            b00 = add_vert(1, c, r)
            b10 = add_vert(1, c + 1, r)
            b11 = add_vert(1, c + 1, r + 1)
            b01 = add_vert(1, c, r + 1)
            faces.append((f00, f01, f11, f10))
            mats.append(m)
            faces.append((b00, b10, b11, b01))
            mats.append(m)
            # Tancament lateral a les vores de la tela (forat, estrip i vol).
            if r == 0 or not alive(c, r - 1):
                faces.append((f00, f10, b10, b00))
                mats.append(m)
            if r == rows - 1 or not alive(c, r + 1):
                faces.append((f01, b01, b11, f11))
                mats.append(m)
            if c == 0 or not alive(c - 1, r):
                faces.append((f00, b00, b01, f01))
                mats.append(m)
            if c == cols - 1 or not alive(c + 1, r):
                faces.append((f10, f11, b11, b10))
                mats.append(m)

    me = bpy.data.meshes.new("AH_FlagCloth")
    me.from_pydata(verts, [], faces)
    me.update()
    me.validate()
    cloth = bpy.data.objects.new("AH_FlagCloth", me)
    L._link_to_export(cloth)
    me.materials.append(L.mat("MAT_CivicRed"))
    me.materials.append(L.mat("MAT_CivicYellow"))
    for i, poly in enumerate(me.polygons):
        poly.material_index = mats[i]
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    L._shade(cloth, 38.0)
    p.append(cloth)
    # Cèrcols de subjecció que subjecten el drap al pal (a dalt de tot).
    for z in (top_z - 0.01, top_z - 0.09):
        p.append(torus(0.038, 0.007, (0, 0, z), mat_name="MAT_Steel",
                       major_seg=16, minor_seg=6))
    return finish_asset(p, "AH_FlagStand")


# ---------------------------------------------------------------------------
# 21. Test amb planta arquitectònica (formigó brutalista)
# ---------------------------------------------------------------------------
def ah_planter():
    p = []
    p.append(box((0.92, 0.92, 0.07), (0, 0, 0.035), mat_name="MAT_ConcreteDark", bevel=0.014))
    p.append(frustum(0.80, 0.80, 0.90, 0.90, 0.07, 0.60, mat_name="MAT_CivicConcreteWarm", bevel=0.02))
    p.append(box((0.94, 0.94, 0.055), (0, 0, 0.6275), mat_name="MAT_ConcreteDark", bevel=0.014))
    p.append(box((0.80, 0.80, 0.04), (0, 0, 0.655), mat_name="MAT_ConcreteDark", bevel=0.008))
    # Tiges i fulles amples en roseta
    p.append(cylinder(0.045, 0.50, (0.0, 0.0, 0.90), rot=(radians(4), 0, 0), mat_name="MAT_CivicWood", segments=12))
    for i in range(7):
        a = tau * i / 7.0 + 0.3
        p.append(bar3((0.0, 0.0, 0.68), (cos(a) * 0.10, sin(a) * 0.10, 1.14),
                      0.035, 0.035, "MAT_CivicWood", 0.008, "Tija"))
    leaves = []
    for i in range(7):
        yaw = 360.0 * i / 7.0 + 12.0
        leaves.append(leaf_blade((0.0, 0.0, 0.68), 0.54, 0.24, 60.0, yaw))
    for i in range(6):
        yaw = 180.0 * i / 6.0 + 38.0
        leaves.append(leaf_blade((0.0, 0.0, 0.72), 0.64, 0.22, 36.0, yaw))
    for i in range(4):
        yaw = 90.0 * i + 15.0
        leaves.append(leaf_blade((0.0, 0.0, 0.76), 0.92, 0.18, 10.0, yaw))
    p.extend(leaves)
    return finish_asset(p, "AH_Planter")


# ---------------------------------------------------------------------------
# 22. Sofà institucional de tres places
# ---------------------------------------------------------------------------
def ah_sofa():
    p = []
    for sx in (-1.02, 1.02):
        p.append(box((0.06, 0.86, 0.04), (sx, 0, 0.02), mat_name="MAT_Steel", bevel=0.008))
        for sy in (-0.36, 0.36):
            p.append(box((0.06, 0.06, 0.19), (sx, sy, 0.115), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.10, 0.82, 0.08), (0, 0, 0.24), mat_name="MAT_CivicWood", bevel=0.015))
    p.append(box((2.30, 0.14, 0.48), (0, 0.40, 0.50), mat_name="MAT_CivicLeather", bevel=0.035))
    for sx in (-1.04, 1.04):
        p.append(box((0.22, 0.92, 0.48), (sx, 0, 0.48), mat_name="MAT_CivicLeather", bevel=0.04))
        p.append(box((0.24, 0.94, 0.04), (sx, 0, 0.73), mat_name="MAT_CivicWood", bevel=0.015))
    for i in range(3):
        x = -0.62 + i * 0.62
        p.append(box((0.60, 0.64, 0.16), (x, -0.02, 0.37), mat_name="MAT_CivicLeather", bevel=0.04, segs=2))
        p.append(box((0.60, 0.15, 0.40), (x, 0.23, 0.63), rot=(radians(-8), 0, 0), mat_name="MAT_CivicLeather", bevel=0.035))
    p.append(box((0.34, 0.14, 0.30), (-0.66, 0.10, 0.62), rot=(radians(-14), 0, radians(8)), mat_name="MAT_CivicOchre", bevel=0.04))
    return finish_asset(p, "AH_Sofa")


# ---------------------------------------------------------------------------
# 23. Tauleta de centre de terratzo i acer
# ---------------------------------------------------------------------------
def ah_coffee_table():
    p = []
    p.append(box((1.60, 0.85, 0.06), (0, 0, 0.40), mat_name="MAT_CivicTerrazzo", bevel=0.018))
    p.append(box((1.44, 0.70, 0.03), (0, 0, 0.16), mat_name="MAT_CivicWood", bevel=0.01))
    for sx in (-0.70, 0.70):
        for sy in (-0.34, 0.34):
            p.append(box((0.05, 0.05, 0.37), (sx, sy, 0.185), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.05, 0.72, 0.04), (sx, 0, 0.03), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((1.40, 0.05, 0.04), (0, -0.34, 0.03), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.36, 0.26, 0.025), (-0.28, 0.06, 0.443), rot=(0, 0, radians(14)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.30, 0.22, 0.02), (-0.25, 0.04, 0.468), rot=(0, 0, radians(-6)), mat_name="MAT_Paper", bevel=0.004))
    p.append(lathe([(0.0, 0.0), (0.055, 0.0), (0.065, 0.07), (0.05, 0.11), (0.0, 0.11)],
                   mat_name="MAT_CivicCream", segments=16, loc=(0.45, -0.12, 0.43)))
    p.append(box((0.20, 0.28, 0.05), (0.52, 0.18, 0.455), rot=(0, 0, radians(-8)), mat_name="MAT_CivicOlive", bevel=0.01))
    return finish_asset(p, "AH_CoffeeTable")


# ---------------------------------------------------------------------------
# 24. Aparador baix de despatx
# ---------------------------------------------------------------------------
def ah_sideboard():
    p = []
    p.append(box((2.20, 0.46, 0.12), (0, 0, 0.06), mat_name="MAT_ConcreteDark", bevel=0.01))
    p.append(box((2.40, 0.56, 0.70), (0, 0, 0.51), mat_name="MAT_CivicWood", bevel=0.018))
    p.append(box((2.46, 0.62, 0.05), (0, 0, 0.885), mat_name="MAT_CivicTerrazzo", bevel=0.012))
    for i in range(3):
        x = -0.78 + i * 0.78
        p.append(box((0.72, 0.03, 0.58), (x, -0.295, 0.51), mat_name="MAT_CivicWood", bevel=0.012))
        p.append(box((0.035, 0.02, 0.34), (x + 0.27, -0.312, 0.51), mat_name="MAT_Steel", bevel=0.005))
        p.append(box((0.56, 0.02, 0.035), (x, -0.31, 0.25), mat_name="MAT_CivicOchre", bevel=0.004))
    p.append(box((0.42, 0.30, 0.03), (-0.62, 0.0, 0.925), rot=(0, 0, radians(-6)), mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.38, 0.26, 0.04), (-0.58, 0.0, 0.95), rot=(0, 0, radians(5)), mat_name="MAT_CivicRed", bevel=0.008))
    p.append(lathe([(0.0, 0.0), (0.10, 0.0), (0.13, 0.12), (0.10, 0.24), (0.0, 0.28)],
                   mat_name="MAT_CivicCream", segments=18, loc=(0.72, 0.02, 0.91)))
    p.append(box((0.30, 0.22, 0.02), (0.25, 0.02, 0.92), mat_name="MAT_Paper", bevel=0.003))
    return finish_asset(p, "AH_Sideboard")


# ---------------------------------------------------------------------------
# 25. Caixa forta
# ---------------------------------------------------------------------------
def ah_safe():
    p = []
    p.append(box((1.16, 0.88, 0.07), (0, 0, 0.035), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(box((1.14, 0.86, 1.26), (0, 0, 0.70), mat_name="MAT_Iron", bevel=0.02))
    p.append(box((1.20, 0.92, 0.07), (0, 0, 1.365), mat_name="MAT_Steel", bevel=0.015))
    p.append(box((1.00, 0.06, 1.10), (0, -0.44, 0.70), mat_name="MAT_Steel", bevel=0.015))
    for z in (0.34, 1.06):
        p.append(cylinder(0.05, 0.16, (-0.49, -0.44, z), mat_name="MAT_Iron", segments=14))
    p.append(cylinder(0.15, 0.055, (-0.05, -0.49, 0.80), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=24, bevel=0.008))
    p.append(cylinder(0.10, 0.035, (-0.05, -0.52, 0.80), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=20, bevel=0.006))
    p.append(cylinder(0.03, 0.04, (-0.05, -0.54, 0.80), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=12))
    p.append(cylinder(0.065, 0.07, (0.28, -0.485, 0.70), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=16))
    p.append(box((0.07, 0.06, 0.32), (0.28, -0.52, 0.66), rot=(0, radians(-18), 0), mat_name="MAT_Chrome", bevel=0.012))
    p.append(box((0.06, 0.05, 0.09), (0.36, -0.49, 0.42), mat_name="MAT_Chrome", bevel=0.008))
    p.append(box((0.72, 0.02, 0.035), (0, -0.475, 0.18), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "AH_Safe")


# ---------------------------------------------------------------------------
# 26. Llum de peu amb pantalla opal
# ---------------------------------------------------------------------------
def ah_floor_lamp():
    p = []
    p.append(cylinder(0.25, 0.06, (0, 0, 0.03), mat_name="MAT_ConcreteDark", segments=24, bevel=0.012))
    p.append(cylinder(0.12, 0.05, (0, 0, 0.075), mat_name="MAT_Steel", segments=18, bevel=0.01))
    p.append(cylinder(0.024, 1.42, (0, 0, 0.80), mat_name="MAT_Steel", segments=14))
    p.append(cylinder(0.045, 0.06, (0, 0, 1.47), mat_name="MAT_Iron", segments=16))
    p.append(cylinder(0.185, 0.34, (0, 0, 1.68), mat_name="MAT_WarmLight", segments=24))
    for i in range(4):
        a = tau * i / 4.0 + 0.4
        p.append(box((0.022, 0.022, 0.38), (cos(a) * 0.20, sin(a) * 0.20, 1.68), mat_name="MAT_Steel", bevel=0.005))
    p.append(torus(0.20, 0.016, (0, 0, 1.51), mat_name="MAT_Steel", major_seg=24, minor_seg=6))
    p.append(torus(0.20, 0.016, (0, 0, 1.85), mat_name="MAT_Steel", major_seg=24, minor_seg=6))
    p.append(cylinder(0.21, 0.035, (0, 0, 1.895), mat_name="MAT_Iron", segments=24, bevel=0.008))
    p.append(sphere(0.045, (0, 0, 1.94), mat_name="MAT_Steel", segments=14, rings=7))
    return finish_asset(p, "AH_FloorLamp")


# ---------------------------------------------------------------------------
# 27. Escut municipal en relleu brutalista (paret)
# ---------------------------------------------------------------------------
def ah_civic_emblem():
    p = []
    p.append(box((2.20, 0.06, 2.20), (0, -0.03, 0), mat_name="MAT_CivicConcreteWarm", bevel=0.02))
    for sx in (-0.95, 0.95):
        p.append(box((0.07, 0.03, 2.02), (sx, -0.065, 0), mat_name="MAT_Steel", bevel=0.008))
    for sx in (-0.98, 0.98):
        for sz in (-0.98, 0.98):
            p.append(cylinder(0.045, 0.035, (sx, -0.07, sz), rot=(pi * 0.5, 0, 0),
                              mat_name="MAT_Iron", segments=12))
    shield_border = [(-0.60, 0.62), (0.60, 0.62), (0.60, 0.04), (0.52, -0.42), (0.30, -0.76),
                     (0.0, -0.98), (-0.30, -0.76), (-0.52, -0.42), (-0.60, 0.04)]
    shield_inner = [(-0.54, 0.56), (0.54, 0.56), (0.54, 0.04), (0.46, -0.40), (0.26, -0.70),
                    (0.0, -0.90), (-0.26, -0.70), (-0.46, -0.40), (-0.54, 0.04)]
    p.append(prism_xz(shield_border, 0.035, y=-0.075, mat_name="MAT_Steel", bevel=0.008))
    p.append(prism_xz(shield_inner, 0.035, y=-0.095, mat_name="MAT_CivicOchre", bevel=0.008))
    # Corona mural de merlets
    for i in range(5):
        p.append(box((0.16, 0.06, 0.16), (-0.40 + i * 0.20, -0.08, 0.76), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.96, 0.06, 0.09), (0, -0.08, 0.68), mat_name="MAT_Steel", bevel=0.01))
    # Ones, escacat i sol
    for i in range(3):
        p.append(box((0.62 - i * 0.08, 0.025, 0.055), (0, -0.115, -0.44 - i * 0.11), mat_name="MAT_Steel", bevel=0.006))
    for i in range(4):
        for j in range(2):
            if (i + j) % 2 == 0:
                p.append(box((0.14, 0.02, 0.12), (-0.24 + i * 0.16, -0.115, 0.34 - j * 0.15),
                             mat_name="MAT_CivicOlive", bevel=0.004))
    p.append(cylinder(0.16, 0.035, (0, -0.115, 0.56), rot=(pi * 0.5, 0, 0), mat_name="MAT_CivicRed", segments=24, bevel=0.006))
    for i in range(8):
        a = tau * i / 8.0
        p.append(bar3((cos(a) * 0.20, -0.11, 0.56 + sin(a) * 0.20),
                      (cos(a) * 0.30, -0.11, 0.56 + sin(a) * 0.30), 0.035, 0.03, "MAT_Steel", 0.005, "Raig"))
    return finish_asset(p, "AH_CivicEmblem")


# ---------------------------------------------------------------------------
# 28. Paperera d'acer
# ---------------------------------------------------------------------------
def ah_bin():
    p = []
    p.append(lathe([(0.0, 0.0), (0.20, 0.0), (0.205, 0.04), (0.225, 0.04), (0.23, 0.58),
                    (0.245, 0.60), (0.245, 0.65), (0.20, 0.65), (0.20, 0.60), (0.0, 0.60)],
                   mat_name="MAT_Steel", segments=24))
    p.append(cylinder(0.20, 0.012, (0, 0, 0.61), mat_name="MAT_ConcreteDark", segments=24))
    for z in (0.12, 0.50):
        p.append(torus(0.222 if z < 0.3 else 0.234, 0.012, (0, 0, z), mat_name="MAT_Iron", major_seg=24, minor_seg=6))
    p.append(box((0.26, 0.016, 0.09), (0, -0.225, 0.36), mat_name="MAT_Iron", bevel=0.004))
    return finish_asset(p, "AH_Bin")


# ---------------------------------------------------------------------------
# 29. Catifa teixida amb sanefa i motius geomètrics (8,0 x 4,2 m)
# ---------------------------------------------------------------------------
def ah_rug():
    p = []
    p.append(box((8.0, 4.2, 0.012), (0, 0, 0.006), mat_name="MAT_CivicOlive", bevel=0.0))
    def frame_strip(w, d, inset, thick, z):
        for sy in (-1, 1):
            p.append(box((w - inset * 2.0, thick, 0.004), (0, sy * (d * 0.5 - inset - thick * 0.5), z), mat_name="MAT_CivicOchre", bevel=0.0))
        for sx in (-1, 1):
            p.append(box((thick, d - inset * 2.0, 0.004), (sx * (w * 0.5 - inset - thick * 0.5), 0, z), mat_name="MAT_CivicOchre", bevel=0.0))
    frame_strip(8.0, 4.2, 0.28, 0.20, 0.014)
    frame_strip(8.0, 4.2, 0.56, 0.07, 0.016)
    for sx in (-1, 0, 1):
        p.append(box((0.86, 0.86, 0.006), (sx * 2.35, 0, 0.018), rot=(0, 0, radians(45)), mat_name="MAT_CivicRed", bevel=0.0))
        p.append(box((0.46, 0.46, 0.006), (sx * 2.35, 0, 0.022), rot=(0, 0, radians(45)), mat_name="MAT_CivicOchre", bevel=0.0))
    for sy in (-1, 1):
        for sx in (-1, 1):
            p.append(box((0.50, 0.50, 0.006), (sx * 3.25, sy * 1.35, 0.018), rot=(0, 0, radians(45)), mat_name="MAT_CivicOchre", bevel=0.0))
    # Flecs laterals
    for sy in (-1, 1):
        for i in range(6):
            x = -2.9 + i * 1.16
            p.append(box((0.10, 0.34, 0.004), (x, sy * 1.86, 0.016), rot=(0, 0, radians(12 if i % 2 == 0 else -12)), mat_name="MAT_Paper", bevel=0.0))
    return finish_asset(p, "AH_Rug")


# ---------------------------------------------------------------------------
# 30. Llum de taula de banquer
# ---------------------------------------------------------------------------
def ah_desk_lamp():
    p = []
    p.append(box((0.26, 0.20, 0.03), (0, 0.04, 0.015), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.035, 0.035, 0.28), (0, 0.10, 0.17), mat_name="MAT_Steel", bevel=0.008))
    p.append(bar3((0, 0.10, 0.30), (0, -0.06, 0.36), 0.032, 0.032, "MAT_Steel", 0.007, "Brac"))
    p.append(bar3((0, -0.06, 0.36), (0, -0.14, 0.38), 0.032, 0.032, "MAT_Steel", 0.007, "Brac"))
    p.append(cylinder(0.085, 0.30, (0, -0.13, 0.39), rot=(0, pi * 0.5, 0), mat_name="MAT_CivicOlive", segments=20))
    p.append(cylinder(0.086, 0.03, (0, -0.13, 0.39), rot=(0, pi * 0.5, 0), mat_name="MAT_CivicOlive", segments=20))
    p.append(box((0.26, 0.12, 0.014), (0, -0.13, 0.325), mat_name="MAT_WarmLight", bevel=0.004))
    p.append(sphere(0.018, (0, -0.13, 0.48), mat_name="MAT_Steel", segments=10, rings=5))
    p.append(box((0.015, 0.015, 0.10), (0, 0.12, 0.32), rot=(radians(14), 0, 0), mat_name="MAT_Iron", bevel=0.003))
    return finish_asset(p, "AH_DeskLamp")


BUILDERS = [
    ("AH_ReceptionCounter", ah_reception_counter),
    ("AH_RegistryCounter", ah_registry_counter),
    ("AH_OfficeDesk", ah_office_desk),
    ("AH_MayorDesk", ah_mayor_desk),
    ("AH_DraftingTable", ah_drafting_table),
    ("AH_CRTComputer", ah_crt_computer),
    ("AH_Chair", ah_chair),
    ("AH_MayorChair", ah_mayor_chair),
    ("AH_PlenumTable", ah_plenum_table),
    ("AH_LibraryTable", ah_library_table),
    ("AH_Podium", ah_podium),
    ("AH_Bench", ah_bench),
    ("AH_Bookshelf", ah_bookshelf),
    ("AH_FilingCabinet", ah_filing_cabinet),
    ("AH_DisplayCase", ah_display_case),
    ("AH_NoticeBoard", ah_notice_board),
    ("AH_MapBoard", ah_map_board),
    ("AH_Portrait", ah_portrait),
    ("AH_WallClock", ah_wall_clock),
    ("AH_FlagStand", ah_flag_stand),
    ("AH_Planter", ah_planter),
    ("AH_Sofa", ah_sofa),
    ("AH_CoffeeTable", ah_coffee_table),
    ("AH_Sideboard", ah_sideboard),
    ("AH_Safe", ah_safe),
    ("AH_FloorLamp", ah_floor_lamp),
    ("AH_CivicEmblem", ah_civic_emblem),
    ("AH_Bin", ah_bin),
    ("AH_Rug", ah_rug),
    ("AH_DeskLamp", ah_desk_lamp),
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


def build_and_save():
    objs = run(restart=True)
    L.arrange_showroom(objs)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=r"F:\FIB\fib\assets\models\ajuntament_brutalist_source\ajuntament_brutalist_source.blend")
    print("TOTAL", len(objs))
