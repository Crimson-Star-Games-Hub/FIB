# ATENCIÓ: generador antic. Només és vàlid per als danys de paret i la runa de
# guix; no s'ha de tornar a executar per a la resta (vegeu furniture_source/README.md).
"""Kit Brutalista/Racionalista per a les cases dels veïns d'El Raso.

Reutilitza `mansion_builder_lib` (bisells dirigits, torns, barres, màscares de
vèrtex i exportació GLB). Blender Z amunt, front cap a -Y (Godot +Z).
Origen a la base per a peces de terra; a la paret (y=0) per a peces de paret i
façana.
"""
import sys
import importlib
from math import radians, sin, cos, pi, tau

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere, prism_xz,
                                 prism_xy, frustum, join, finish_asset)

ROOT = r"F:\FIB\fib\assets\models\casa_brutalist"
L.ROOT = ROOT

L.MATERIALS.update({
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_HospitalWhite": ((0.60, 0.60, 0.54, 1.0), 0.58, 0.0),
    "MAT_HospitalGreen": ((0.15, 0.30, 0.23, 1.0), 0.52, 0.0),
    "MAT_LaminateTeal": ((0.10, 0.27, 0.26, 1.0), 0.34, 0.0),
    "MAT_EnamelWhite": ((0.64, 0.64, 0.58, 1.0), 0.26, 0.15),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Mattress": ((0.42, 0.43, 0.36, 1.0), 0.94, 0.0),
    "MAT_Curtain": ((0.20, 0.36, 0.31, 1.0), 0.95, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.9, 0.0),
    "MAT_GlassWindow": ((0.035, 0.055, 0.065, 1.0), 0.10, 0.35),
    "MAT_ColdLight": ((0.68, 0.80, 0.76, 1.0), 0.25, 0.0),
    "MAT_Mold": ((0.07, 0.10, 0.07, 1.0), 0.96, 0.0),
    "MAT_BrickRaw": ((0.36, 0.15, 0.09, 1.0), 0.88, 0.0),
    "MAT_FormicaCream": ((0.70, 0.66, 0.55, 1.0), 0.34, 0.0),
    "MAT_FormicaOchre": ((0.58, 0.38, 0.14, 1.0), 0.38, 0.0),
    "MAT_LeafGreen": ((0.10, 0.22, 0.08, 1.0), 0.55, 0.0),
    "MAT_BallOrange": ((0.52, 0.20, 0.07, 1.0), 0.78, 0.0),
    "MAT_Cardboard": ((0.42, 0.30, 0.17, 1.0), 0.92, 0.0),
})


def legs4(p, hx, hy, z0, z1, s=0.04, mat="MAT_Steel", bevel=0.008, cap="MAT_Iron"):
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((s, s, z1 - z0), (sx * hx, sy * hy, (z0 + z1) * 0.5),
                         mat_name=mat, bevel=bevel))
            if cap:
                p.append(box((s + 0.015, s + 0.015, 0.02), (sx * hx, sy * hy, z0 + 0.01),
                             mat_name=cap, bevel=0.004))


# ---------------------------------------------------------------------------
# 1. Taula de menjador
# ---------------------------------------------------------------------------
def cb_dining_table():
    p = []
    # Sobre de formica crem amb cantell de fusta
    p.append(box((1.50, 0.85, 0.04), (0, 0, 0.735), mat_name="MAT_FormicaCream", bevel=0.018))
    p.append(box((1.46, 0.81, 0.022), (0, 0, 0.706), mat_name="MAT_Wood", bevel=0.008))
    # Marc sota el sobre
    for sy in (-1, 1):
        p.append(box((1.34, 0.055, 0.075), (0, sy * 0.34, 0.655), mat_name="MAT_Wood", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.055, 0.68, 0.075), (sx * 0.64, 0, 0.655), mat_name="MAT_Wood", bevel=0.01))
    # Potes d'acer tubular amb travessers
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(cylinder(0.022, 0.70, (sx * 0.64, sy * 0.34, 0.35), mat_name="MAT_Steel", segments=12))
            p.append(cylinder(0.028, 0.02, (sx * 0.64, sy * 0.34, 0.01), mat_name="MAT_Iron", segments=12))
        p.append(bar3((sx * 0.64, -0.34, 0.18), (sx * 0.64, 0.34, 0.18), 0.026, 0.026, "MAT_Steel", 0.006, "Travesser"))
    p.append(bar3((-0.64, 0, 0.18), (0.64, 0, 0.18), 0.026, 0.026, "MAT_Steel", 0.006, "Travesser"))
    # Petita gerra i una revista sobre la taula
    p.append(lathe([(0.0, 0.0), (0.045, 0.0), (0.055, 0.08), (0.04, 0.18), (0.045, 0.22), (0.03, 0.25), (0.0, 0.25)],
                   mat_name="MAT_Ceramic", segments=16, loc=(0.28, 0.10, 0.755)))
    p.append(box((0.24, 0.31, 0.012), (-0.30, -0.06, 0.762), rot=(0, 0, radians(18)),
                 mat_name="MAT_Paper", bevel=0.003))
    return finish_asset(p, "CB_DiningTable")


# ---------------------------------------------------------------------------
# 2. Cadira de tub d'acer i contraxapat
# ---------------------------------------------------------------------------
def cb_chair():
    p = []
    # Seient de contraxapat motllurat
    p.append(box((0.43, 0.42, 0.028), (0, -0.02, 0.455), rot=(radians(-3), 0, 0),
                 mat_name="MAT_Plywood", bevel=0.012))
    # Respatller inclinat
    p.append(box((0.42, 0.026, 0.22), (0, 0.22, 0.70), rot=(radians(-12), 0, 0),
                 mat_name="MAT_Plywood", bevel=0.012))
    # Bastidor tubular
    for sx in (-1, 1):
        x = sx * 0.205
        p.append(bar3((x, -0.20, 0.02), (x, -0.17, 0.44), 0.026, 0.026, "MAT_Steel", 0.006, "Pota"))
        p.append(bar3((x, 0.19, 0.02), (x, 0.17, 0.44), 0.026, 0.026, "MAT_Steel", 0.006, "Pota"))
        p.append(bar3((x, 0.17, 0.44), (x, 0.27, 0.80), 0.026, 0.026, "MAT_Steel", 0.006, "Respatller"))
        p.append(box((0.035, 0.035, 0.016), (x, -0.20, 0.008), mat_name="MAT_Iron", bevel=0.004))
        p.append(box((0.035, 0.035, 0.016), (x, 0.19, 0.008), mat_name="MAT_Iron", bevel=0.004))
    p.append(bar3((-0.205, -0.165, 0.43), (0.205, -0.165, 0.43), 0.024, 0.024, "MAT_Steel", 0.006, "Travesser"))
    p.append(bar3((-0.205, 0.17, 0.43), (0.205, 0.17, 0.43), 0.024, 0.024, "MAT_Steel", 0.006, "Travesser"))
    p.append(bar3((-0.205, -0.19, 0.24), (0.205, -0.19, 0.24), 0.02, 0.02, "MAT_Steel", 0.005, "Travesser"))
    p.append(bar3((-0.19, 0.255, 0.79), (0.19, 0.255, 0.79), 0.024, 0.024, "MAT_Steel", 0.006, "Travesser"))
    return finish_asset(p, "CB_Chair")


# ---------------------------------------------------------------------------
# 3. Aparador
# ---------------------------------------------------------------------------
def cb_sideboard():
    p = []
    p.append(box((1.72, 0.44, 0.045), (0, 0, 0.745), mat_name="MAT_Wood", bevel=0.018))
    p.append(box((1.68, 0.42, 0.52), (0, 0, 0.47), mat_name="MAT_Wood", bevel=0.018))
    # Portes de contraxapat amb tiradors d'acer
    for i in range(3):
        cx = -0.55 + i * 0.55
        p.append(box((0.52, 0.025, 0.46), (cx, -0.22, 0.47), mat_name="MAT_Plywood", bevel=0.012))
        p.append(box((0.16, 0.022, 0.022), (cx, -0.245, 0.60), mat_name="MAT_Steel", bevel=0.006))
    # Potes còniques inclinades
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(bar3((sx * 0.72, sy * 0.15, 0.0), (sx * 0.74, sy * 0.13, 0.22),
                          0.035, 0.035, "MAT_Wood", 0.008, "Pota"))
            p.append(cylinder(0.024, 0.02, (sx * 0.72, sy * 0.15, 0.01), mat_name="MAT_Iron", segments=10))
    return finish_asset(p, "CB_Sideboard")


# ---------------------------------------------------------------------------
# 4. Ràdio de sobretaula
# ---------------------------------------------------------------------------
def cb_radio():
    p = []
    p.append(box((0.42, 0.16, 0.25), (0, 0, 0.145), mat_name="MAT_Wood", bevel=0.025))
    # Reixeta de l'altaveu (fusta + llistons)
    p.append(box((0.23, 0.02, 0.19), (-0.075, -0.078, 0.15), mat_name="MAT_Linen", bevel=0.008))
    for i in range(5):
        p.append(box((0.22, 0.016, 0.012), (-0.075, -0.092, 0.075 + i * 0.037),
                     mat_name="MAT_Wood", bevel=0.004))
    # Dial i botons
    p.append(box((0.13, 0.02, 0.075), (0.105, -0.082, 0.205), mat_name="MAT_Paper", bevel=0.008))
    p.append(box((0.012, 0.012, 0.07), (0.085, -0.095, 0.205), mat_name="MAT_FormicaOchre", bevel=0.002))
    for i in range(2):
        p.append(cylinder(0.021, 0.03, (0.065 + i * 0.09, -0.09, 0.10), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Chrome", segments=12))
    # Potes i nansa superior
    for sx in (-1, 1):
        p.append(cylinder(0.012, 0.025, (sx * 0.16, -0.05, 0.012), mat_name="MAT_Iron", segments=10))
        p.append(cylinder(0.012, 0.025, (sx * 0.16, 0.05, 0.012), mat_name="MAT_Iron", segments=10))
    p.append(box((0.16, 0.02, 0.025), (0, 0, 0.275), mat_name="MAT_Iron", bevel=0.006))
    # Antena telescòpica
    p.append(bar3((0.17, 0.05, 0.27), (0.26, 0.08, 0.55), 0.008, 0.008, "MAT_Chrome", 0.002, "Antena"))
    return finish_asset(p, "CB_Radio")


# ---------------------------------------------------------------------------
# 5. Mòdul baix de cuina
# ---------------------------------------------------------------------------
def _kitchen_base_parts(counter_mat="MAT_FormicaCream"):
    p = []
    p.append(box((1.16, 0.52, 0.10), (0, 0.02, 0.05), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((1.20, 0.58, 0.72), (0, 0, 0.46), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((1.24, 0.62, 0.04), (0, 0, 0.86), mat_name=counter_mat, bevel=0.012))
    p.append(box((1.24, 0.02, 0.05), (0, -0.31, 0.855), mat_name="MAT_Steel", bevel=0.006))
    for i in range(2):
        cx = -0.30 + i * 0.60
        p.append(box((0.57, 0.024, 0.62), (cx, -0.30, 0.46), mat_name="MAT_FormicaCream", bevel=0.012))
        p.append(box((0.025, 0.028, 0.16), (cx + (0.22 if i == 0 else -0.22), -0.322, 0.55),
                     mat_name="MAT_Steel", bevel=0.006))
    return p


def cb_kitchen_base():
    p = _kitchen_base_parts()
    return finish_asset(p, "CB_KitchenBase")


# ---------------------------------------------------------------------------
# 6. Mòdul de pica
# ---------------------------------------------------------------------------
def cb_kitchen_sink():
    p = _kitchen_base_parts(counter_mat="MAT_Steel")
    # Pica encastada: vora d'acer, cubeta fosca, fons
    p.append(box((0.72, 0.46, 0.012), (0.0, -0.02, 0.882), mat_name="MAT_Iron", bevel=0.004))
    for sy in (-0.24, 0.20):
        p.append(box((0.76, 0.03, 0.016), (0, sy, 0.886), mat_name="MAT_Chrome", bevel=0.004))
    for sx in (-0.365, 0.365):
        p.append(box((0.03, 0.46, 0.016), (sx, -0.02, 0.886), mat_name="MAT_Chrome", bevel=0.004))
    # Aixeta de coll de cigne
    p.append(cylinder(0.022, 0.26, (0.50, 0.20, 1.00), mat_name="MAT_Chrome", segments=14))
    p.append(bar3((0.50, 0.20, 1.12), (0.50, 0.15, 1.20), 0.036, 0.036, "MAT_Chrome", 0.008, "Aixeta"))
    p.append(bar3((0.50, 0.15, 1.20), (0.50, 0.02, 1.20), 0.036, 0.036, "MAT_Chrome", 0.008, "Aixeta"))
    p.append(bar3((0.50, 0.02, 1.20), (0.50, 0.0, 1.12), 0.036, 0.036, "MAT_Chrome", 0.008, "Aixeta"))
    p.append(box((0.06, 0.10, 0.03), (0.37, 0.20, 0.99), mat_name="MAT_Chrome", bevel=0.01))
    # Sabó i fregall
    p.append(lathe([(0.0, 0.0), (0.032, 0.0), (0.036, 0.12), (0.02, 0.17), (0.0, 0.17)],
                   mat_name="MAT_EnamelWhite", segments=14, loc=(-0.52, -0.10, 0.88)))
    p.append(box((0.11, 0.07, 0.03), (-0.40, -0.20, 0.895), mat_name="MAT_Linen", bevel=0.012))
    return finish_asset(p, "CB_KitchenSink")


# ---------------------------------------------------------------------------
# 7. Cuina econòmica amb forn
# ---------------------------------------------------------------------------
def cb_kitchen_stove():
    p = []
    p.append(box((0.58, 0.56, 0.08), (0, 0.02, 0.04), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.62, 0.60, 0.80), (0, 0, 0.48), mat_name="MAT_EnamelWhite", bevel=0.018))
    p.append(box((0.64, 0.62, 0.035), (0, 0, 0.895), mat_name="MAT_Steel", bevel=0.012))
    # Porta del forn amb vidre brut i nansa
    p.append(box((0.52, 0.022, 0.46), (0, -0.30, 0.40), mat_name="MAT_HospitalWhite", bevel=0.012))
    p.append(box((0.36, 0.016, 0.25), (0, -0.315, 0.42), mat_name="MAT_GlassDirty", bevel=0.005))
    p.append(box((0.48, 0.03, 0.03), (0, -0.345, 0.67), mat_name="MAT_Chrome", bevel=0.008))
    for sx in (-1, 1):
        p.append(box((0.03, 0.05, 0.03), (sx * 0.22, -0.33, 0.67), mat_name="MAT_Chrome", bevel=0.008))
    # Graella superior de ferro amb quatre fogons
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(cylinder(0.085, 0.025, (sx * 0.15, sy * 0.14, 0.925), mat_name="MAT_Iron", segments=18))
            p.append(torus(0.07, 0.012, (sx * 0.15, sy * 0.14, 0.945), mat_name="MAT_Rust",
                           major_seg=18, minor_seg=6))
    # Comandaments frontals
    for i in range(4):
        p.append(cylinder(0.024, 0.03, (-0.21 + i * 0.14, -0.305, 0.78), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Iron", segments=12))
    # Ronya a la base
    p.append(box((0.56, 0.015, 0.11), (0, -0.30, 0.155), mat_name="MAT_Rust", bevel=0.004))
    return finish_asset(p, "CB_KitchenStove")


# ---------------------------------------------------------------------------
# 8. Armari alt de paret
# ---------------------------------------------------------------------------
def cb_wall_cabinet():
    p = []
    p.append(box((1.20, 0.34, 0.68), (0, -0.17, 0.35), mat_name="MAT_Plywood", bevel=0.012))
    for i in range(2):
        cx = -0.30 + i * 0.60
        p.append(box((0.57, 0.024, 0.62), (cx, -0.345, 0.35), mat_name="MAT_FormicaCream", bevel=0.012))
        p.append(box((0.025, 0.026, 0.15), (cx + (0.22 if i == 0 else -0.22), -0.365, 0.22),
                     mat_name="MAT_Steel", bevel=0.006))
    # Llum sota l'armari
    p.append(box((0.90, 0.05, 0.025), (0, -0.26, 0.02), mat_name="MAT_Glow", bevel=0.006))
    return finish_asset(p, "CB_WallCabinet")


# ---------------------------------------------------------------------------
# 9. Nevera
# ---------------------------------------------------------------------------
def cb_fridge():
    p = []
    p.append(box((0.58, 0.56, 0.08), (0, 0.02, 0.04), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.66, 0.64, 1.62), (0, 0, 0.90), mat_name="MAT_EnamelWhite", bevel=0.055, segs=3))
    # Separació congelador i porta
    p.append(box((0.64, 0.015, 0.018), (0, -0.322, 1.25), mat_name="MAT_Iron", bevel=0.004))
    # Nanses cromades
    p.append(box((0.035, 0.055, 0.30), (0.24, -0.36, 1.44), mat_name="MAT_Chrome", bevel=0.012))
    p.append(box((0.035, 0.055, 0.52), (0.24, -0.36, 0.98), mat_name="MAT_Chrome", bevel=0.012))
    # Graella del compressor
    for i in range(4):
        p.append(box((0.46, 0.02, 0.018), (0, -0.325, 0.17 + i * 0.042), mat_name="MAT_Iron", bevel=0.004))
    # Ronya a la base i un imant
    p.append(box((0.62, 0.015, 0.12), (0, -0.32, 0.09), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.10, 0.012, 0.08), (-0.16, -0.326, 1.05), rot=(0, 0, radians(8)),
                 mat_name="MAT_FormicaOchre", bevel=0.003))
    # Frontissa superior
    for sx in (-1, 1):
        p.append(cylinder(0.022, 0.10, (sx * 0.30, -0.30, 1.70), mat_name="MAT_Steel", segments=10))
    return finish_asset(p, "CB_Fridge")


# ---------------------------------------------------------------------------
# 10. Llit individual d'acer i contraxapat
# ---------------------------------------------------------------------------
def cb_bed():
    p = []
    # Bastidor d'acer tubular
    for sx in (-1, 1):
        x = sx * 0.46
        for sy in (-0.94, 0.94):
            p.append(box((0.045, 0.045, 0.38 if sy < 0 else 0.92), (x, sy, 0.19 if sy < 0 else 0.46),
                         mat_name="MAT_Steel", bevel=0.008))
            p.append(box((0.07, 0.07, 0.018), (x, sy, 0.009), mat_name="MAT_Iron", bevel=0.004))
        p.append(box((0.04, 1.90, 0.04), (x, 0, 0.34), mat_name="MAT_Steel", bevel=0.008))
    # Capçal alt i peus (contraxapat dins marc d'acer)
    p.append(box((0.88, 0.035, 0.46), (0, 0.945, 0.66), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((0.92, 0.04, 0.04), (0, 0.95, 0.93), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.88, 0.035, 0.26), (0, -0.945, 0.45), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((0.92, 0.04, 0.04), (0, -0.95, 0.60), mat_name="MAT_Steel", bevel=0.008))
    for x in (-0.20, 0.0, 0.20):
        p.append(box((0.025, 0.04, 0.86), (x, 0.968, 0.48), mat_name="MAT_Steel", bevel=0.006))
    # Esterilla de llistons de fusta
    for i in range(7):
        p.append(box((0.86, 0.115, 0.022), (0, -0.72 + i * 0.24, 0.385), mat_name="MAT_Plywood", bevel=0.005))
    # Matalàs, coixí i manta plegada
    p.append(box((0.88, 1.92, 0.16), (0, 0, 0.49), mat_name="MAT_Mattress", bevel=0.045, segs=2))
    p.append(box((0.52, 0.34, 0.105), (0, 0.70, 0.605), rot=(radians(-5), 0, 0),
                 mat_name="MAT_Linen", bevel=0.04, segs=2))
    p.append(box((0.90, 1.12, 0.045), (0, -0.36, 0.585), mat_name="MAT_Curtain", bevel=0.02, segs=2))
    p.append(box((0.90, 0.18, 0.075), (0, 0.22, 0.605), rot=(radians(-8), 0, 0),
                 mat_name="MAT_Curtain", bevel=0.02, segs=2))
    p.append(box((0.30, 0.22, 0.05), (0.22, -0.82, 0.625), rot=(0, 0, radians(7)),
                 mat_name="MAT_Linen", bevel=0.015))
    # Caixa de fusta sota el llit
    p.append(box((0.68, 0.52, 0.20), (0, -0.25, 0.20), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((0.20, 0.02, 0.05), (0, -0.515, 0.22), mat_name="MAT_Steel", bevel=0.006))
    return finish_asset(p, "CB_Bed")


# ---------------------------------------------------------------------------
# 11. Tauleta de nit
# ---------------------------------------------------------------------------
def cb_nightstand():
    p = []
    legs4(p, 0.18, 0.16, 0.0, 0.30, 0.03, "MAT_Steel")
    p.append(box((0.46, 0.40, 0.03), (0, 0, 0.535), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((0.42, 0.36, 0.21), (0, 0, 0.405), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((0.36, 0.022, 0.17), (0, -0.19, 0.405), mat_name="MAT_FormicaOchre", bevel=0.008))
    p.append(box((0.14, 0.024, 0.022), (0, -0.21, 0.44), mat_name="MAT_Steel", bevel=0.006))
    # Prestatge inferior
    p.append(box((0.40, 0.34, 0.022), (0, 0, 0.17), mat_name="MAT_Plywood", bevel=0.006))
    p.append(box((0.24, 0.20, 0.035), (0, 0, 0.20), rot=(0, 0, radians(10)), mat_name="MAT_Paper", bevel=0.006))
    return finish_asset(p, "CB_Nightstand")


# ---------------------------------------------------------------------------
# 12. Llum de taula
# ---------------------------------------------------------------------------
def cb_table_lamp():
    p = []
    p.append(lathe([(0.0, 0.0), (0.085, 0.0), (0.095, 0.03), (0.06, 0.10), (0.03, 0.16), (0.0, 0.16)],
                   mat_name="MAT_Ceramic", segments=20))
    p.append(cylinder(0.012, 0.24, (0, 0, 0.26), mat_name="MAT_Chrome", segments=12))
    # Pantalla troncocònica de tela amb llum càlida a sota
    p.append(lathe([(0.16, 0.34), (0.12, 0.64), (0.115, 0.64), (0.155, 0.34)],
                   mat_name="MAT_Linen", segments=24))
    p.append(lathe([(0.0, 0.325), (0.150, 0.325), (0.150, 0.336), (0.0, 0.336)],
                   mat_name="MAT_Glow", segments=20))
    p.append(sphere(0.036, (0, 0, 0.325), mat_name="MAT_Glow", scale=(1.0, 1.0, 1.25), segments=12, rings=8))
    # Interruptor i cable
    p.append(bar3((-0.03, 0.02, 0.04), (-0.12, 0.10, 0.01), 0.012, 0.012, "MAT_Iron", 0.003, "Cable"))
    return finish_asset(p, "CB_TableLamp")


# ---------------------------------------------------------------------------
# 13. Armari de dues portes
# ---------------------------------------------------------------------------
def cb_wardrobe():
    p = []
    p.append(box((1.06, 0.50, 0.10), (0, 0.02, 0.05), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((1.15, 0.56, 1.86), (0, 0, 1.03), mat_name="MAT_Wood", bevel=0.018))
    p.append(box((1.19, 0.60, 0.045), (0, 0, 1.98), mat_name="MAT_Wood", bevel=0.014))
    # Porta esquerra tancada, dreta entreoberta amb interior fosc i roba
    p.append(box((0.53, 0.025, 1.74), (-0.275, -0.29, 1.02), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((0.022, 0.03, 0.24), (-0.06, -0.312, 1.06), mat_name="MAT_Steel", bevel=0.006))
    # Interior fosc
    p.append(box((0.50, 0.50, 1.72), (0.30, 0.01, 1.02), mat_name="MAT_ConcreteDark", bevel=0.004))
    # Porta dreta girant cap enfora des de la frontissa dreta
    hinge_x, hinge_y = 0.545, -0.295
    ang = radians(-16.0)
    dx, dy = -0.53, 0.0
    cx = hinge_x + cos(ang) * dx - sin(ang) * dy - 0.24
    cy = hinge_y + sin(ang) * dx + cos(ang) * dy
    p.append(box((0.53, 0.025, 1.74), (cx, cy, 1.02), rot=(0, 0, ang), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((0.022, 0.03, 0.24), (cx - 0.20, cy - 0.03, 1.06), rot=(0, 0, ang),
                 mat_name="MAT_Steel", bevel=0.006))
    # Barra de penjar i tres peces de roba
    p.append(cylinder(0.016, 0.86, (0.30, -0.10, 1.62), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome", segments=10))
    for i, m in enumerate(("MAT_FabricBurgundy", "MAT_HospitalGreen", "MAT_Linen")):
        p.append(bar3((0.14 + i * 0.15, -0.10, 1.60), (0.14 + i * 0.15, -0.10, 1.24),
                      0.34, 0.045, m, 0.02, "Roba"))
        p.append(bar3((0.14 + i * 0.15, -0.11, 1.60), (0.14 + i * 0.15, -0.10, 1.49),
                      0.03, 0.025, "MAT_Iron", 0.008, "Penja"))
    # Caixa i sabates al fons
    p.append(box((0.40, 0.34, 0.26), (0.30, 0.06, 0.23), mat_name="MAT_Plywood", bevel=0.012))
    return finish_asset(p, "CB_Wardrobe")


# ---------------------------------------------------------------------------
# 14. Prestatgeria amb llibres
# ---------------------------------------------------------------------------
def cb_shelf():
    p = []
    for sx in (-1, 1):
        p.append(box((0.04, 0.30, 1.85), (sx * 0.58, 0, 0.925), mat_name="MAT_Steel", bevel=0.008))
        for sy in (-1, 1):
            p.append(box((0.05, 0.05, 0.02), (sx * 0.58, sy * 0.13, 0.01), mat_name="MAT_Iron", bevel=0.004))
    for z in (0.15, 0.56, 0.97, 1.38, 1.79):
        p.append(box((1.18, 0.32, 0.035), (0, 0, z), mat_name="MAT_Plywood", bevel=0.008))
    # Creus i travessers posterior
    p.append(box((1.14, 0.025, 0.025), (0, 0.15, 0.36), mat_name="MAT_Steel", bevel=0.005))
    # Llibres i objectes per prestatges
    book_mats = ("MAT_Leather", "MAT_FabricBurgundy", "MAT_HospitalGreen", "MAT_FormicaOchre",
                 "MAT_Linen", "MAT_LaminateTeal")
    levels = [(0.1675, 0.38, -0.42, 18), (0.5775, 0.34, -0.46, 12), (0.9875, 0.36, 0.12, 0),
              (1.3975, 0.32, -0.2, 8), (1.8075, 0.30, -0.44, 10)]
    for li, (z, hmax, x0, count) in enumerate(levels):
        x = x0
        for i in range(count):
            w = 0.035 + ((i * 7 + li * 3) % 5) * 0.008
            h = hmax * (0.72 + ((i * 5 + li) % 4) * 0.09)
            d = 0.20 + ((i + li) % 3) * 0.02
            m = book_mats[(i * 3 + li) % len(book_mats)]
            tilt = radians(((i * 11 + li) % 7) - 3)
            if i > 0 and (i + li) % 7 == 0:
                x += 0.05
                continue
            p.append(box((w, d, h), (x + w * 0.5, -0.02, z + h * 0.5), rot=(0, tilt, 0),
                         mat_name=m, bevel=0.006, segs=1))
            p.append(box((w * 0.86, 0.012, 0.03), (x + w * 0.5, -d * 0.5 - 0.02, z + h * 0.72),
                         mat_name="MAT_Paper", bevel=0.0))
            x += w + 0.006
    # Caixa i gerra a la part baixa
    p.append(box((0.32, 0.26, 0.22), (0.34, -0.01, 0.275), mat_name="MAT_Cardboard", bevel=0.015))
    p.append(lathe([(0.0, 0.0), (0.075, 0.0), (0.09, 0.10), (0.065, 0.22), (0.045, 0.26), (0.0, 0.26)],
                   mat_name="MAT_Ceramic", segments=18, loc=(-0.36, 0.02, 1.412)))
    p.append(box((0.22, 0.16, 0.20), (-0.30, 0.0, 1.925), rot=(0, 0, radians(-8)),
                 mat_name="MAT_FormicaOchre", bevel=0.01))
    return finish_asset(p, "CB_Shelf")


# ---------------------------------------------------------------------------
# 15. Prestatge de paret
# ---------------------------------------------------------------------------
def cb_wall_shelf():
    p = []
    p.append(box((0.90, 0.24, 0.035), (0, -0.12, 0.0), mat_name="MAT_Plywood", bevel=0.008))
    for sx in (-1, 1):
        p.append(prism_xz([(sx * 0.34, -0.0175), (sx * 0.42, -0.0175), (sx * 0.42, -0.22)],
                          0.02, y=-0.10, mat_name="MAT_Steel", bevel=0.004))
        p.append(box((0.03, 0.03, 0.05), (sx * 0.38, -0.02, -0.0425), mat_name="MAT_Steel", bevel=0.006))
    # Llibres i pot sobre el prestatge
    p.append(box((0.055, 0.17, 0.22), (-0.29, -0.07, 0.1275), mat_name="MAT_FabricBurgundy", bevel=0.006))
    p.append(box((0.045, 0.16, 0.20), (-0.225, -0.07, 0.1175), mat_name="MAT_HospitalGreen", bevel=0.006))
    p.append(box((0.05, 0.17, 0.18), (-0.165, -0.07, 0.1075), mat_name="MAT_FormicaOchre", bevel=0.006))
    p.append(lathe([(0.0, 0.0), (0.055, 0.0), (0.07, 0.09), (0.05, 0.17), (0.03, 0.19), (0.0, 0.19)],
                   mat_name="MAT_Ceramic", segments=16, loc=(0.26, -0.06, 0.0175)))
    return finish_asset(p, "CB_WallShelf")


# ---------------------------------------------------------------------------
# 16. Sofà de tres places
# ---------------------------------------------------------------------------
def cb_sofa():
    p = []
    # Potes d'acer
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.055, 0.055, 0.14), (sx * 0.86, sy * 0.31, 0.07), mat_name="MAT_Steel", bevel=0.01))
    # Base, braços i respatller
    p.append(box((1.90, 0.76, 0.20), (0, 0, 0.24), mat_name="MAT_FabricBurgundy", bevel=0.04, segs=2))
    for sx in (-1, 1):
        p.append(box((0.18, 0.82, 0.42), (sx * 0.93, 0, 0.45), mat_name="MAT_FabricBurgundy", bevel=0.05, segs=2))
        p.append(box((0.16, 0.76, 0.16), (sx * 0.93, -0.01, 0.70), mat_name="MAT_Leather", bevel=0.045, segs=2))
    p.append(box((1.68, 0.18, 0.48), (0, 0.34, 0.58), mat_name="MAT_FabricBurgundy", bevel=0.05, segs=2))
    # Tres seients i tres coixins
    for i in range(3):
        cx = -0.56 + i * 0.56
        p.append(box((0.54, 0.60, 0.15), (cx, -0.07, 0.42), mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
        p.append(box((0.52, 0.16, 0.38), (cx, 0.21, 0.68), rot=(radians(-10), 0, 0),
                     mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
    # Coixí decoratiu
    p.append(box((0.36, 0.13, 0.34), (0.58, 0.08, 0.66), rot=(radians(-14), 0, radians(8)),
                 mat_name="MAT_FormicaOchre", bevel=0.04, segs=2))
    p.append(box((0.34, 0.12, 0.32), (-0.62, 0.10, 0.64), rot=(radians(-12), 0, radians(-9)),
                 mat_name="MAT_Linen", bevel=0.04, segs=2))
    return finish_asset(p, "CB_Sofa")


# ---------------------------------------------------------------------------
# 17. Butaca
# ---------------------------------------------------------------------------
def cb_armchair():
    p = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.05, 0.05, 0.15), (sx * 0.33, sy * 0.28, 0.075), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.72, 0.70, 0.20), (0, 0, 0.25), mat_name="MAT_FabricBurgundy", bevel=0.04, segs=2))
    for sx in (-1, 1):
        p.append(box((0.16, 0.76, 0.38), (sx * 0.38, 0, 0.46), mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
        p.append(box((0.14, 0.70, 0.14), (sx * 0.38, 0, 0.68), mat_name="MAT_Leather", bevel=0.04, segs=2))
    p.append(box((0.62, 0.17, 0.46), (0, 0.29, 0.58), mat_name="MAT_FabricBurgundy", bevel=0.05, segs=2))
    p.append(box((0.54, 0.56, 0.15), (0, -0.06, 0.43), mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
    p.append(box((0.50, 0.15, 0.36), (0, 0.17, 0.68), rot=(radians(-10), 0, 0),
                 mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
    return finish_asset(p, "CB_Armchair")


# ---------------------------------------------------------------------------
# 18. Taula de centre
# ---------------------------------------------------------------------------
def cb_coffee_table():
    p = []
    p.append(box((1.02, 0.55, 0.035), (0, 0, 0.395), mat_name="MAT_Wood", bevel=0.014))
    p.append(box((0.92, 0.46, 0.025), (0, 0, 0.16), mat_name="MAT_Plywood", bevel=0.01))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.035, 0.035, 0.38), (sx * 0.46, sy * 0.23, 0.19), mat_name="MAT_Steel", bevel=0.008))
    # Revista i tassa
    p.append(box((0.25, 0.32, 0.015), (-0.18, 0.02, 0.42), rot=(0, 0, radians(12)),
                 mat_name="MAT_Paper", bevel=0.003))
    p.append(lathe([(0.0, 0.0), (0.035, 0.0), (0.04, 0.06), (0.032, 0.06), (0.028, 0.01), (0.0, 0.01)],
                   mat_name="MAT_Ceramic", segments=16, loc=(0.20, -0.10, 0.413)))
    return finish_asset(p, "CB_CoffeeTable")


# ---------------------------------------------------------------------------
# 19. Catifa geomètrica
# ---------------------------------------------------------------------------
def cb_rug():
    p = []
    p.append(box((2.60, 1.70, 0.012), (0, 0, 0.006), mat_name="MAT_Linen", bevel=0.004, segs=1))
    # Faixes i blocs geomètrics (racionalisme), sense bisell per estalviar triangles.
    p.append(box((2.44, 0.10, 0.004), (0, -0.68, 0.014), mat_name="MAT_FabricBurgundy", bevel=0.0))
    p.append(box((2.44, 0.10, 0.004), (0, 0.68, 0.014), mat_name="MAT_FabricBurgundy", bevel=0.0))
    p.append(box((0.42, 1.32, 0.004), (-0.86, 0, 0.014), mat_name="MAT_FormicaOchre", bevel=0.0))
    p.append(box((0.42, 1.32, 0.004), (0.86, 0, 0.014), mat_name="MAT_FormicaOchre", bevel=0.0))
    p.append(box((0.30, 1.32, 0.004), (-0.20, 0, 0.014), mat_name="MAT_LaminateTeal", bevel=0.0))
    p.append(box((0.58, 0.50, 0.004), (0.32, 0.20, 0.014), mat_name="MAT_FabricBurgundy", bevel=0.0))
    p.append(box((0.58, 0.42, 0.004), (-0.18, -0.24, 0.016), mat_name="MAT_ConcreteDark", bevel=0.0))
    # Serrats a les vores
    for sy in (-1, 1):
        for i in range(16):
            x = -1.15 + i * 0.153
            p.append(box((0.032, 0.055, 0.005), (x, sy * 0.875, 0.005), mat_name="MAT_Linen", bevel=0.0))
    return finish_asset(p, "CB_Rug")


# ---------------------------------------------------------------------------
# 20-22. Quadres geomètrics
# ---------------------------------------------------------------------------
def cb_painting_a():
    p = []
    # Marc de fusta i tela
    p.append(box((0.98, 0.045, 0.78), (0, -0.024, 0), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((0.88, 0.012, 0.68), (0, -0.048, 0), mat_name="MAT_Linen", bevel=0.002))
    # Composició abstracta
    p.append(box((0.34, 0.012, 0.46), (-0.23, -0.056, 0.08), mat_name="MAT_FormicaOchre", bevel=0.002))
    p.append(box((0.34, 0.012, 0.30), (0.20, -0.056, -0.15), mat_name="MAT_LaminateTeal", bevel=0.002))
    p.append(box((0.22, 0.012, 0.22), (0.20, -0.058, 0.16), mat_name="MAT_FabricBurgundy", bevel=0.002))
    p.append(box((0.52, 0.012, 0.06), (0.06, -0.060, -0.24), mat_name="MAT_ConcreteDark", bevel=0.002))
    p.append(box((0.06, 0.012, 0.50), (-0.02, -0.058, 0.04), mat_name="MAT_Paper", bevel=0.002))
    p.append(cylinder(0.15, 0.014, (0.0, -0.060, 0.02), rot=(pi * 0.5, 0, 0), mat_name="MAT_FormicaCream", segments=24))
    p.append(cylinder(0.075, 0.016, (0.0, -0.063, 0.02), rot=(pi * 0.5, 0, 0), mat_name="MAT_Rust", segments=20))
    return finish_asset(p, "CB_PaintingA")


def cb_painting_b():
    p = []
    p.append(box((0.70, 0.045, 0.96), (0, -0.024, 0), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((0.60, 0.012, 0.86), (0, -0.048, 0), mat_name="MAT_FormicaCream", bevel=0.002))
    p.append(box((0.24, 0.012, 0.76), (-0.16, -0.056, 0.0), mat_name="MAT_ConcreteDark", bevel=0.002))
    p.append(box((0.24, 0.012, 0.42), (0.16, -0.056, -0.19), mat_name="MAT_LaminateTeal", bevel=0.002))
    p.append(box((0.24, 0.012, 0.26), (0.16, -0.056, 0.25), mat_name="MAT_FormicaOchre", bevel=0.002))
    p.append(cylinder(0.13, 0.014, (0.02, -0.058, 0.12), rot=(pi * 0.5, 0, 0), mat_name="MAT_Paper", segments=24))
    p.append(box((0.46, 0.012, 0.035), (0.05, -0.060, -0.02), mat_name="MAT_FabricBurgundy", bevel=0.002))
    return finish_asset(p, "CB_PaintingB")


def cb_painting_c():
    p = []
    p.append(box((0.62, 0.045, 0.80), (0, -0.024, 0), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.52, 0.012, 0.70), (0, -0.048, 0), mat_name="MAT_Linen", bevel=0.002))
    p.append(box((0.52, 0.012, 0.22), (0, -0.056, -0.24), mat_name="MAT_HospitalGreen", bevel=0.002))
    p.append(box((0.52, 0.012, 0.08), (0, -0.058, 0.20), mat_name="MAT_Rust", bevel=0.002))
    p.append(cylinder(0.16, 0.014, (-0.08, -0.056, 0.02), rot=(pi * 0.5, 0, 0), mat_name="MAT_FormicaOchre", segments=24))
    p.append(box((0.20, 0.012, 0.34), (0.15, -0.058, 0.03), mat_name="MAT_ConcreteDark", bevel=0.002))
    return finish_asset(p, "CB_PaintingC")


# ---------------------------------------------------------------------------
# 23. Rellotge de paret industrial
# ---------------------------------------------------------------------------
def cb_wall_clock():
    p = []
    p.append(cylinder(0.20, 0.045, (0, -0.0225, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=32))
    p.append(cylinder(0.175, 0.02, (0, -0.048, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Paper", segments=32))
    # Marques de les hores
    for i in range(12):
        a = tau * i / 12.0
        r = 0.145
        p.append(box((0.014, 0.014, 0.055 if i % 3 == 0 else 0.032),
                     (sin(a) * r, -0.06, cos(a) * r), rot=(0, a, 0), mat_name="MAT_Iron", bevel=0.002))
    # Agulles a les 10:10
    p.append(box((0.018, 0.016, 0.105), (sin(radians(-60)) * 0.05, -0.064, cos(radians(-60)) * 0.05),
                 rot=(0, radians(-60), 0), mat_name="MAT_Iron", bevel=0.003))
    p.append(box((0.014, 0.016, 0.145), (sin(radians(60)) * 0.07, -0.066, cos(radians(60)) * 0.07),
                 rot=(0, radians(60), 0), mat_name="MAT_Iron", bevel=0.003))
    p.append(cylinder(0.018, 0.02, (0, -0.07, 0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Chrome", segments=12))
    return finish_asset(p, "CB_WallClock")


# ---------------------------------------------------------------------------
# 24. Mirall de paret amb prestatge
# ---------------------------------------------------------------------------
def cb_mirror():
    p = []
    p.append(box((0.60, 0.035, 0.80), (0, -0.018, 0.0), mat_name="MAT_Wood", bevel=0.01))
    p.append(box((0.50, 0.012, 0.70), (0, -0.038, 0.0), mat_name="MAT_Mirror", bevel=0.002))
    p.append(box((0.64, 0.12, 0.025), (0, -0.075, -0.43), mat_name="MAT_Plywood", bevel=0.008))
    p.append(lathe([(0.0, 0.0), (0.04, 0.0), (0.05, 0.08), (0.025, 0.14), (0.0, 0.14)],
                   mat_name="MAT_EnamelWhite", segments=14, loc=(-0.18, -0.07, -0.4175)))
    p.append(box((0.09, 0.06, 0.035), (0.10, -0.07, -0.40), mat_name="MAT_Linen", bevel=0.012))
    return finish_asset(p, "CB_Mirror")


# ---------------------------------------------------------------------------
# 25. Planta en test de formigó
# ---------------------------------------------------------------------------
def cb_plant():
    p = []
    p.append(lathe([(0.0, 0.0), (0.14, 0.0), (0.18, 0.08), (0.20, 0.36), (0.185, 0.36),
                    (0.17, 0.32), (0.0, 0.32)], mat_name="MAT_ConcreteRaw", segments=24))
    p.append(cylinder(0.17, 0.02, (0, 0, 0.325), mat_name="MAT_ConcreteDark", segments=20))
    # Fulles de sansevieria en ventall
    specs = [
        (0.92, 0.046, 0.10, 0), (1.05, 0.05, 0.16, 55), (0.84, 0.044, 0.12, 110),
        (0.98, 0.048, 0.20, 165), (0.78, 0.042, 0.14, 220), (0.88, 0.046, 0.18, 275),
        (0.62, 0.038, 0.26, 35), (0.58, 0.038, 0.30, 145), (0.54, 0.036, 0.28, 250),
        (0.42, 0.032, 0.34, 195),
    ]
    for h, w, tilt, spin in specs:
        r = radians(spin)
        bx, by = cos(r) * 0.045, sin(r) * 0.045
        pts = [(-w * 0.45, 0.0), (-w, h * 0.28), (-w * 0.75, h * 0.72), (0.0, h),
               (w * 0.75, h * 0.72), (w, h * 0.28), (w * 0.45, 0.0)]
        p.append(prism_xz(pts, 0.016, y=0.0, mat_name="MAT_LeafGreen", bevel=0.004,
                          loc=(bx, by, 0.33), rot=(0, radians(tilt), r), name="Fulla", angle=40.0))
    # Fulla seca caiguda al terra del test
    p.append(prism_xz([(-0.05, 0.0), (-0.04, 0.18), (0.0, 0.26), (0.04, 0.18), (0.05, 0.0)],
                      0.012, y=0.0, mat_name="MAT_FormicaOchre", bevel=0.003,
                      loc=(0.10, -0.12, 0.335), rot=(radians(78), radians(18), radians(30)), name="FullaSeca"))
    return finish_asset(p, "CB_Plant")


# ---------------------------------------------------------------------------
# 26. Estora de rebedor
# ---------------------------------------------------------------------------
def cb_doormat():
    p = []
    p.append(box((1.10, 0.65, 0.018), (0, 0, 0.009), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((1.02, 0.57, 0.012), (0, 0, 0.022), mat_name="MAT_Linen", bevel=0.004))
    for i in range(9):
        p.append(box((0.92, 0.028, 0.008), (0, -0.24 + i * 0.06, 0.030), mat_name="MAT_Plywood", bevel=0.002))
    p.append(box((0.34, 0.07, 0.008), (0, 0.0, 0.034), mat_name="MAT_HospitalGreen", bevel=0.002))
    return finish_asset(p, "CB_Doormat")


# ---------------------------------------------------------------------------
# 27. Caixa de fusta
# ---------------------------------------------------------------------------
def cb_crate():
    p = []
    # Llistons inferiors i posts
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.055, 0.055, 0.46), (sx * 0.39, sy * 0.24, 0.23), mat_name="MAT_Wood", bevel=0.008))
    for sy in (-1, 1):
        for k in range(3):
            p.append(box((0.84, 0.022, 0.115), (0, sy * 0.255, 0.075 + k * 0.155),
                         mat_name="MAT_Plywood", bevel=0.008))
    for sx in (-1, 1):
        for k in range(3):
            p.append(box((0.022, 0.48, 0.115), (sx * 0.415, 0, 0.075 + k * 0.155),
                         mat_name="MAT_Plywood", bevel=0.008))
    p.append(box((0.82, 0.50, 0.022), (0, 0, 0.035), mat_name="MAT_Plywood", bevel=0.006))
    # Tapa amb llistons
    p.append(box((0.86, 0.52, 0.03), (0, 0, 0.475), mat_name="MAT_Plywood", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.07, 0.54, 0.022), (sx * 0.30, 0, 0.50), mat_name="MAT_Wood", bevel=0.006))
    # Cantoneres i nanses de corda
    for sx in (-1, 1):
        p.append(box((0.06, 0.56, 0.05), (sx * 0.40, 0, 0.47), mat_name="MAT_Rust", bevel=0.008))
        p.append(bar3((sx * 0.43, -0.10, 0.34), (sx * 0.47, -0.06, 0.40), 0.022, 0.022, "MAT_Paper", 0.006, "Nansa"))
        p.append(bar3((sx * 0.43, 0.10, 0.34), (sx * 0.47, 0.06, 0.40), 0.022, 0.022, "MAT_Paper", 0.006, "Nansa"))
        p.append(bar3((sx * 0.47, -0.06, 0.40), (sx * 0.47, 0.06, 0.40), 0.022, 0.022, "MAT_Paper", 0.006, "Nansa"))
    # Faixa pintada
    p.append(box((0.46, 0.012, 0.075), (0, -0.27, 0.30), mat_name="MAT_HospitalGreen", bevel=0.003))
    return finish_asset(p, "CB_Crate")


# ---------------------------------------------------------------------------
# 28. Caixa d'eines
# ---------------------------------------------------------------------------
def cb_toolbox():
    p = []
    p.append(box((0.55, 0.27, 0.20), (0, 0, 0.12), mat_name="MAT_HospitalGreen", bevel=0.018))
    p.append(box((0.57, 0.29, 0.055), (0, 0, 0.245), mat_name="MAT_HospitalGreen", bevel=0.016))
    # Frontissa i tancador
    p.append(cylinder(0.015, 0.52, (0, 0.145, 0.22), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=10))
    p.append(box((0.07, 0.02, 0.08), (0, -0.15, 0.19), mat_name="MAT_Steel", bevel=0.006))
    # Nansa plegable
    for sx in (-1, 1):
        p.append(bar3((sx * 0.14, 0, 0.27), (sx * 0.10, 0, 0.36), 0.022, 0.022, "MAT_Steel", 0.006, "Nansa"))
    p.append(cylinder(0.022, 0.22, (0, 0, 0.36), rot=(0, pi * 0.5, 0), mat_name="MAT_Plywood", segments=12))
    # Ronya i cops
    p.append(box((0.50, 0.015, 0.06), (0, -0.138, 0.06), mat_name="MAT_Rust", bevel=0.004))
    # Eines a sobre la tapa (clau anglesa, tornavís, martell)
    p.append(box((0.26, 0.035, 0.016), (0.02, -0.03, 0.285), rot=(0, 0, radians(22)), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.10, 0.07, 0.022), (0.13, -0.07, 0.288), rot=(0, 0, radians(22)), mat_name="MAT_Steel", bevel=0.004))
    p.append(cylinder(0.016, 0.19, (-0.12, 0.04, 0.285), rot=(pi * 0.5, 0, radians(55)), mat_name="MAT_Rust", segments=10))
    p.append(cylinder(0.011, 0.10, (0.06, 0.05, 0.285), rot=(pi * 0.5, 0, radians(-35)), mat_name="MAT_Chrome", segments=10))
    return finish_asset(p, "CB_Toolbox")


# ---------------------------------------------------------------------------
# 29. Eines soltes
# ---------------------------------------------------------------------------
def cb_tools():
    p = []
    # Martell
    p.append(bar3((-0.22, 0.02, 0.025), (0.12, 0.02, 0.025), 0.032, 0.032, "MAT_Plywood", 0.008, "Mànec"))
    p.append(box((0.055, 0.14, 0.055), (0.14, 0.02, 0.03), rot=(0, 0, radians(12)), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.045, 0.05, 0.045), (0.14, -0.055, 0.03), rot=(0, 0, radians(12)), mat_name="MAT_Iron", bevel=0.01))
    # Clau anglesa
    p.append(box((0.30, 0.04, 0.016), (-0.02, -0.14, 0.016), rot=(0, 0, radians(-14)), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.075, 0.085, 0.02), (-0.17, -0.10, 0.018), rot=(0, 0, radians(-14)), mat_name="MAT_Steel", bevel=0.006))
    p.append(box((0.055, 0.06, 0.02), (0.14, -0.18, 0.018), rot=(0, 0, radians(-14)), mat_name="MAT_Steel", bevel=0.006))
    # Tornavís
    p.append(cylinder(0.016, 0.12, (0.04, 0.14, 0.022), rot=(pi * 0.5, 0, radians(68)), mat_name="MAT_FormicaOchre", segments=12))
    p.append(cylinder(0.008, 0.16, (-0.08, 0.18, 0.014), rot=(pi * 0.5, 0, radians(68)), mat_name="MAT_Chrome", segments=10))
    # Cinta mètrica enrotllada
    p.append(torus(0.075, 0.022, (0.24, 0.13, 0.025), mat_name="MAT_FormicaOchre", major_seg=20, minor_seg=8))
    return finish_asset(p, "CB_Tools")


# ---------------------------------------------------------------------------
# 30. Caixa de cartró
# ---------------------------------------------------------------------------
def cb_cardboard_box():
    p = []
    p.append(box((0.50, 0.38, 0.34), (0, 0, 0.17), mat_name="MAT_Cardboard", bevel=0.012))
    # Solapes obertes
    p.append(box((0.25, 0.38, 0.012), (-0.13, 0, 0.385), rot=(0, radians(-38), 0),
                 mat_name="MAT_Cardboard", bevel=0.004))
    p.append(box((0.25, 0.38, 0.012), (0.13, 0, 0.385), rot=(0, radians(32), 0),
                 mat_name="MAT_Cardboard", bevel=0.004))
    p.append(box((0.50, 0.18, 0.012), (0, -0.19, 0.38), rot=(radians(14), 0, 0),
                 mat_name="MAT_Cardboard", bevel=0.004))
    p.append(box((0.50, 0.18, 0.012), (0, 0.19, 0.375), rot=(radians(-10), 0, 0),
                 mat_name="MAT_Cardboard", bevel=0.004))
    # Cinta d'embalar i etiqueta
    p.append(box((0.08, 0.385, 0.008), (0, 0, 0.345), mat_name="MAT_FormicaCream", bevel=0.002))
    p.append(box((0.16, 0.012, 0.11), (0.08, -0.196, 0.20), mat_name="MAT_Paper", bevel=0.003))
    p.append(box((0.11, 0.014, 0.025), (0.08, -0.20, 0.22), mat_name="MAT_HospitalGreen", bevel=0.002))
    return finish_asset(p, "CB_CardboardBox")


# ---------------------------------------------------------------------------
# 31. Ampolla de vidre
# ---------------------------------------------------------------------------
def cb_bottle():
    p = []
    p.append(lathe([(0.0, 0.0), (0.036, 0.0), (0.039, 0.02), (0.039, 0.17), (0.028, 0.22),
                    (0.015, 0.25), (0.015, 0.295), (0.0, 0.295)],
                   mat_name="MAT_GlassDirty", segments=18))
    p.append(cylinder(0.040, 0.085, (0, 0, 0.10), mat_name="MAT_Paper", segments=18))
    p.append(cylinder(0.018, 0.024, (0, 0, 0.30), mat_name="MAT_Steel", segments=12))
    return finish_asset(p, "CB_Bottle")


# ---------------------------------------------------------------------------
# 32. Cubell de metall
# ---------------------------------------------------------------------------
def cb_bucket():
    p = []
    p.append(lathe([(0.0, 0.0), (0.115, 0.0), (0.15, 0.29), (0.158, 0.30), (0.146, 0.30),
                    (0.11, 0.02), (0.0, 0.02)], mat_name="MAT_Steel", segments=24))
    p.append(torus(0.152, 0.012, (0, 0, 0.295), mat_name="MAT_Steel", major_seg=24, minor_seg=6))
    p.append(torus(0.118, 0.008, (0, 0, 0.03), mat_name="MAT_Rust", major_seg=24, minor_seg=6))
    # Nansa d'aram
    p.append(bar3((-0.15, 0, 0.29), (-0.10, 0.10, 0.40), 0.012, 0.012, "MAT_Chrome", 0.003, "Nansa"))
    p.append(bar3((-0.10, 0.10, 0.40), (0.05, 0.12, 0.42), 0.012, 0.012, "MAT_Chrome", 0.003, "Nansa"))
    p.append(bar3((0.05, 0.12, 0.42), (0.15, 0, 0.29), 0.012, 0.012, "MAT_Chrome", 0.003, "Nansa"))
    return finish_asset(p, "CB_Bucket")


# ---------------------------------------------------------------------------
# 33. Pilota de bàsquet
# ---------------------------------------------------------------------------
def cb_basketball():
    p = []
    p.append(sphere(0.12, (0, 0, 0.12), mat_name="MAT_BallOrange", segments=24, rings=14))
    for rot in ((0, 0, 0), (pi * 0.5, 0, 0), (0, pi * 0.5, 0)):
        p.append(torus(0.121, 0.004, (0, 0, 0.12), rot=rot, mat_name="MAT_Iron", major_seg=28, minor_seg=5))
    return finish_asset(p, "CB_Basketball")


# ---------------------------------------------------------------------------
# 34. Cistella de bàsquet de paret
# ---------------------------------------------------------------------------
def cb_basket_hoop():
    p = []
    # Tauler de contraxapat pintat amb marc
    p.append(box((0.95, 0.035, 0.62), (0, -0.02, 0), mat_name="MAT_FormicaCream", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.05, 0.045, 0.64), (sx * 0.455, -0.024, 0), mat_name="MAT_FormicaOchre", bevel=0.008))
    for sz in (-1, 1):
        p.append(box((0.90, 0.045, 0.05), (0, -0.024, sz * 0.285), mat_name="MAT_FormicaOchre", bevel=0.008))
    p.append(box((0.40, 0.012, 0.30), (0, -0.044, -0.09), mat_name="MAT_HospitalGreen", bevel=0.002))
    p.append(box((0.40, 0.012, 0.04), (0, -0.048, -0.24), mat_name="MAT_FormicaCream", bevel=0.002))
    # Suport d'acer
    p.append(box((0.14, 0.10, 0.42), (0, -0.08, -0.02), mat_name="MAT_Steel", bevel=0.01))
    p.append(bar3((0, -0.12, -0.18), (0, -0.46, -0.20), 0.05, 0.05, "MAT_Steel", 0.008, "Brac"))
    # Aro i xarxa
    p.append(torus(0.23, 0.018, (0, -0.50, -0.20), mat_name="MAT_Rust", major_seg=28, minor_seg=8))
    for i in range(10):
        a = tau * i / 10.0
        p0 = (cos(a) * 0.225, -0.50 + sin(a) * 0.225, -0.20)
        p1 = (cos(a + 0.35) * 0.14, -0.50 + sin(a + 0.35) * 0.14, -0.48)
        p.append(bar3(p0, p1, 0.01, 0.01, "MAT_Linen", 0.002, "Xarxa"))
        p2 = (cos(a + 0.70) * 0.09, -0.50 + sin(a + 0.70) * 0.09, -0.62)
        p.append(bar3(p1, p2, 0.01, 0.01, "MAT_Linen", 0.002, "Xarxa"))
    p.append(torus(0.145, 0.012, (0, -0.50, -0.48), mat_name="MAT_Linen", major_seg=20, minor_seg=5))
    return finish_asset(p, "CB_BasketHoop")


# ---------------------------------------------------------------------------
# 35. Xarxa de pescador enrotllada
# ---------------------------------------------------------------------------
def cb_fish_net():
    p = []
    # Munt de xarxa (anells i malla)
    p.append(torus(0.26, 0.045, (0, 0, 0.075), mat_name="MAT_Paper", major_seg=24, minor_seg=8))
    p.append(torus(0.18, 0.038, (0.04, 0.02, 0.14), rot=(radians(12), 0, 0), mat_name="MAT_Plywood",
                   major_seg=22, minor_seg=8))
    p.append(torus(0.11, 0.032, (-0.06, 0.04, 0.19), rot=(radians(-8), 0, 0), mat_name="MAT_Paper",
                   major_seg=20, minor_seg=8))
    for i in range(7):
        a = radians(i * 26.0 - 40.0)
        p.append(bar3((cos(a) * 0.25, sin(a) * 0.25, 0.08), (cos(a + 1.1) * 0.12, sin(a + 1.1) * 0.12, 0.21),
                      0.016, 0.016, "MAT_Plywood", 0.003, "Filar"))
    # Flotadors
    for x, m in ((-0.23, "MAT_FormicaOchre"), (0.20, "MAT_EnamelWhite"), (0.02, "MAT_FormicaOchre")):
        p.append(sphere(0.06, (x, -0.16, 0.06), mat_name=m, scale=(1.25, 1.0, 0.85), segments=14, rings=8))
    return finish_asset(p, "CB_FishNet")


# ---------------------------------------------------------------------------
# 36. Tassa
# ---------------------------------------------------------------------------
def cb_cup():
    p = []
    p.append(lathe([(0.0, 0.0), (0.032, 0.0), (0.04, 0.01), (0.045, 0.085), (0.038, 0.085),
                    (0.033, 0.018), (0.0, 0.018)], mat_name="MAT_Ceramic", segments=18))
    p.append(torus(0.026, 0.007, (0.05, 0, 0.045), rot=(pi * 0.5, 0, 0), mat_name="MAT_Ceramic",
                   major_seg=14, minor_seg=6))
    return finish_asset(p, "CB_Cup")


# ---------------------------------------------------------------------------
# 37. Olla
# ---------------------------------------------------------------------------
def cb_pot():
    p = []
    p.append(lathe([(0.0, 0.0), (0.125, 0.0), (0.135, 0.02), (0.135, 0.19), (0.125, 0.19),
                    (0.122, 0.02), (0.0, 0.02)], mat_name="MAT_Steel", segments=24))
    p.append(lathe([(0.0, 0.0), (0.138, 0.0), (0.145, 0.02), (0.05, 0.045), (0.0, 0.05)],
                   mat_name="MAT_Steel", segments=24, loc=(0, 0, 0.19)))
    p.append(cylinder(0.03, 0.045, (0, 0, 0.26), mat_name="MAT_Iron", segments=14))
    for sx in (-1, 1):
        p.append(box((0.055, 0.03, 0.03), (sx * 0.155, 0, 0.145), mat_name="MAT_Iron", bevel=0.01))
    return finish_asset(p, "CB_Pot")


# ---------------------------------------------------------------------------
# 38. Paella
# ---------------------------------------------------------------------------
def cb_pan():
    p = []
    p.append(lathe([(0.0, 0.0), (0.125, 0.0), (0.145, 0.03), (0.148, 0.05), (0.138, 0.05),
                    (0.133, 0.032), (0.12, 0.012), (0.0, 0.012)], mat_name="MAT_Iron", segments=24))
    p.append(bar3((0.14, 0, 0.055), (0.44, 0, 0.075), 0.035, 0.022, "MAT_Iron", 0.008, "Mànec"))
    p.append(cylinder(0.012, 0.05, (0.45, 0, 0.10), mat_name="MAT_Rust", segments=8))
    return finish_asset(p, "CB_Pan")


# ---------------------------------------------------------------------------
# 39. Pila de llibres
# ---------------------------------------------------------------------------
def cb_books():
    p = []
    specs = [
        ("MAT_FabricBurgundy", 0.28, 0.20, 0.045, 0.025, 4),
        ("MAT_HospitalGreen", 0.25, 0.18, 0.040, -0.035, -8),
        ("MAT_FormicaOchre", 0.22, 0.16, 0.035, 0.030, 12),
        ("MAT_Linen", 0.19, 0.14, 0.030, -0.015, -3),
    ]
    z = 0.0
    for m, w, d, h, ox, yaw in specs:
        p.append(box((w, d, h), (ox, 0.01, z + h * 0.5), rot=(0, 0, radians(yaw)),
                     mat_name=m, bevel=0.008))
        p.append(box((w - 0.02, d - 0.015, h * 0.25), (ox, 0.01, z + h * 0.55),
                     mat_name="MAT_Paper", bevel=0.003))
        z += h
    return finish_asset(p, "CB_Books")
# ---------------------------------------------------------------------------
# 40. Taula de menjador envellida
# ---------------------------------------------------------------------------
def cb_dining_table_worn():
    p = []
    p.append(box((1.50, 0.85, 0.04), (0, 0, 0.735), mat_name="MAT_FormicaCream", bevel=0.018))
    p.append(box((1.46, 0.81, 0.022), (0, 0, 0.706), mat_name="MAT_Wood", bevel=0.008))
    # Cantell de fusta partit i escantonat, amb formica aixecada en un racó.
    p.append(box((0.44, 0.04, 0.022), (-0.50, -0.425, 0.735), mat_name="MAT_Wood", bevel=0.006))
    p.append(box((0.40, 0.04, 0.022), (0.48, -0.425, 0.735), mat_name="MAT_Wood", bevel=0.006))
    p.append(box((0.30, 0.036, 0.022), (0.18, -0.425, 0.733), mat_name="MAT_Wood", bevel=0.006))
    p.append(prism_xy([(-0.10, 0.0), (0.08, 0.0), (0.06, -0.10), (-0.04, -0.07)], 0.753, 0.760,
                      mat_name="MAT_Wood", bevel=0.002, loc=(-0.66, -0.34, 0)))
    p.append(prism_xy([(0.0, 0.0), (0.10, -0.01), (0.06, 0.07)], 0.753, 0.757,
                      mat_name="MAT_Wood", bevel=0.002, loc=(-0.58, -0.36, 0)))
    # Marc sota el sobre i potes (una de reparada amb fusta i cinta).
    for sy in (-1, 1):
        p.append(box((1.34, 0.055, 0.075), (0, sy * 0.34, 0.655), mat_name="MAT_Wood", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.055, 0.68, 0.075), (sx * 0.64, 0, 0.655), mat_name="MAT_Wood", bevel=0.01))
    for sx in (-1, 1):
        for sy in (-1, 1):
            if sx > 0 and sy > 0:
                # Pota doblegada i feta servir amb un llistó clavat.
                p.append(bar3((0.66, 0.34, 0.70), (0.74, 0.40, 0.0), 0.042, 0.042, "MAT_Steel", 0.008, "Pota"))
                p.append(bar3((0.60, 0.36, 0.02), (0.84, 0.36, 0.02), 0.06, 0.045, "MAT_Plywood", 0.008, "Fèrula"))
                p.append(box((0.08, 0.07, 0.012), (0.67, 0.37, 0.25), rot=(0, 0, radians(8)), mat_name="MAT_Paper", bevel=0.002))
                p.append(box((0.08, 0.07, 0.012), (0.71, 0.38, 0.12), rot=(0, 0, radians(8)), mat_name="MAT_Paper", bevel=0.002))
            else:
                p.append(cylinder(0.022, 0.70, (sx * 0.64, sy * 0.34, 0.35), mat_name="MAT_Steel", segments=12))
                p.append(cylinder(0.028, 0.02, (sx * 0.64, sy * 0.34, 0.01), mat_name="MAT_Iron", segments=12))
        p.append(bar3((sx * 0.64, -0.34, 0.18), (sx * 0.64, 0.34, 0.18), 0.026, 0.026, "MAT_Steel", 0.006, "Travesser"))
    p.append(bar3((-0.64, 0, 0.18), (0.64, 0, 0.18), 0.026, 0.026, "MAT_Steel", 0.006, "Travesser"))
    # Anelles de got, ratllades i brutícia a la formica.
    for cx, cy, rr in ((-0.18, -0.10, 0.050), (0.22, 0.16, 0.038), (-0.40, 0.22, 0.032)):
        p.append(torus(rr, 0.0035, (cx, cy, 0.756), mat_name="MAT_Rust", major_seg=20, minor_seg=5))
    p.append(cylinder(0.045, 0.002, (0.18, -0.18, 0.7555), mat_name="MAT_Rust", segments=18))
    for spec in [((0.30, 0.006, 0.003), (-0.20, 0.10, 0.756), 24.0),
                 ((0.22, 0.006, 0.003), (0.30, -0.20, 0.756), -35.0),
                 ((0.16, 0.005, 0.003), (-0.48, -0.10, 0.756), 12.0)]:
        p.append(box(spec[0], spec[1], rot=(0, 0, radians(spec[2])), mat_name="MAT_ConcreteDark", bevel=0.001))
    for spec in [(0.55, -0.18), (-0.35, -0.28)]:
        p.append(box((0.26, 0.16, 0.005), (spec[0], spec[1], 0.7565), rot=(0, 0, radians(14)),
                     mat_name="MAT_Rust", bevel=0.001))
    return finish_asset(p, "CB_DiningTableWorn")


# ---------------------------------------------------------------------------
# 41. Cadira espatllada a terra
# ---------------------------------------------------------------------------
def _floor_box(p, size, x, y, mat_name, yaw=0.0, rx=0.0, ry=0.0, bevel=0.01, lift=0.0):
    rot = (rx, ry, yaw)
    ca, sa = cos(rx), sin(rx)
    cb_, sb = cos(ry), sin(ry)
    cc, sc = cos(yaw), sin(yaw)
    # Matriu Rz * Ry * Rx (Blender XYZ Euler) per calcular l'extensió en Z.
    r20 = -sb
    r21 = cb_ * sa
    r22 = cb_ * ca
    hz = abs(r20) * size[0] * 0.5 + abs(r21) * size[1] * 0.5 + abs(r22) * size[2] * 0.5
    p.append(box(size, (x, y, hz + lift), rot=rot, mat_name=mat_name, bevel=bevel))


def cb_chair_broken():
    p = []
    # Seient partit en dues meitats, una de tombada i l'altra enlairada.
    _floor_box(p, (0.21, 0.40, 0.028), -0.11, -0.10, "MAT_Plywood", yaw=radians(-14), rx=radians(10), ry=radians(6), lift=0.05)
    _floor_box(p, (0.20, 0.39, 0.028), 0.14, -0.06, "MAT_Plywood", yaw=radians(18), rx=radians(-6), ry=radians(-10), lift=0.02)
    # Respatller desclavat a terra.
    _floor_box(p, (0.42, 0.026, 0.22), 0.02, 0.18, "MAT_Plywood", yaw=radians(-24), rx=radians(78), bevel=0.01, lift=0.01)
    # Bastidor de tubs: dues potes senceres i una de trencada en dos trossos.
    p.append(bar3((-0.20, -0.30, 0.02), (-0.15, -0.06, 0.32), 0.026, 0.026, "MAT_Steel", 0.006, "Pota"))
    p.append(bar3((-0.20, 0.10, 0.25), (-0.12, 0.26, 0.03), 0.026, 0.026, "MAT_Steel", 0.006, "Pota"))
    p.append(bar3((0.17, -0.25, 0.04), (0.16, -0.12, 0.14), 0.026, 0.026, "MAT_Steel", 0.006, "PotaTrencada"))
    p.append(bar3((0.19, 0.02, 0.42), (0.36, 0.24, 0.38), 0.026, 0.026, "MAT_Steel", 0.006, "PotaVoladora"))
    p.append(bar3((-0.19, 0.04, 0.34), (0.15, 0.05, 0.40), 0.024, 0.024, "MAT_Steel", 0.006, "Travesser"))
    # Ascles i cargols solts.
    _floor_box(p, (0.12, 0.03, 0.012), -0.28, 0.12, "MAT_Wood", yaw=radians(35), bevel=0.003)
    _floor_box(p, (0.09, 0.025, 0.01), 0.30, -0.18, "MAT_Wood", yaw=radians(-20), bevel=0.003)
    _floor_box(p, (0.07, 0.02, 0.01), -0.02, -0.32, "MAT_Wood", yaw=radians(50), bevel=0.003)
    for x, y in ((0.22, 0.10), (-0.24, -0.18), (0.05, -0.28)):
        p.append(cylinder(0.008, 0.045, (x, y, 0.024), rot=(pi * 0.5, 0, radians(20)), mat_name="MAT_Rust", segments=8))
    return finish_asset(p, "CB_ChairBroken")


# ---------------------------------------------------------------------------
# 42. Sofà gastat i apedaçat
# ---------------------------------------------------------------------------
def cb_sofa_worn():
    p = []
    # Potes: tres d'acer i una substituïda per dos tascons de fusta.
    for sx in (-1, 1):
        for sy in (-1, 1):
            if sx < 0 and sy < 0:
                p.append(box((0.12, 0.12, 0.065), (sx * 0.86, sy * 0.31, 0.0325), mat_name="MAT_Plywood", bevel=0.01))
                p.append(box((0.10, 0.10, 0.065), (sx * 0.86, sy * 0.31, 0.0975), rot=(0, 0, radians(8)),
                             mat_name="MAT_Wood", bevel=0.01))
            else:
                p.append(box((0.055, 0.055, 0.14), (sx * 0.86, sy * 0.31, 0.07), mat_name="MAT_Steel", bevel=0.01))
    # Base i braços, amb el braç esquerre esquinçat.
    p.append(box((1.90, 0.76, 0.20), (0, 0, 0.24), mat_name="MAT_FabricBurgundy", bevel=0.04, segs=2))
    p.append(box((0.18, 0.82, 0.42), (0.93, 0, 0.45), mat_name="MAT_FabricBurgundy", bevel=0.05, segs=2))
    p.append(box((0.16, 0.76, 0.16), (0.93, -0.01, 0.70), mat_name="MAT_Leather", bevel=0.045, segs=2))
    p.append(box((0.18, 0.82, 0.36), (-0.93, 0, 0.42), mat_name="MAT_FabricBurgundy", bevel=0.04, segs=2))
    p.append(box((0.10, 0.50, 0.09), (-0.90, -0.04, 0.68), rot=(radians(-5), 0, radians(-8)),
                 mat_name="MAT_FabricBurgundy", bevel=0.035, segs=2))
    p.append(box((0.13, 0.20, 0.07), (-0.90, 0.22, 0.665), rot=(radians(8), 0, radians(10)),
                 mat_name="MAT_Mattress", bevel=0.02, segs=2))
    p.append(box((0.13, 0.16, 0.06), (-0.90, -0.27, 0.67), rot=(radians(6), 0, radians(-12)),
                 mat_name="MAT_Mattress", bevel=0.02, segs=2))
    # Respatller i seients: el central enfonsat, l'esquerre amb esquinç i cinta.
    p.append(box((1.68, 0.18, 0.48), (0, 0.34, 0.58), mat_name="MAT_FabricBurgundy", bevel=0.05, segs=2))
    for i in range(3):
        cx = -0.56 + i * 0.56
        if i == 1:
            p.append(box((0.54, 0.60, 0.13), (cx, -0.06, 0.385), rot=(radians(4), 0, radians(-3)),
                         mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
            p.append(box((0.30, 0.028, 0.06), (cx - 0.10, 0.16, 0.40), rot=(radians(10), 0, 0),
                         mat_name="MAT_Mattress", bevel=0.012))
        elif i == 0:
            p.append(box((0.54, 0.60, 0.15), (cx, -0.07, 0.42), rot=(radians(-2), 0, radians(2)),
                         mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
            # Esquinç amb escuma a la vista i cinta d'embalar creuada.
            p.append(box((0.22, 0.20, 0.05), (cx - 0.10, -0.22, 0.485), mat_name="MAT_Mattress", bevel=0.015))
            p.append(box((0.06, 0.24, 0.015), (cx - 0.10, -0.20, 0.512), rot=(0, 0, radians(12)),
                         mat_name="MAT_Paper", bevel=0.003))
            p.append(box((0.20, 0.06, 0.015), (cx - 0.10, -0.20, 0.514), rot=(0, 0, radians(-9)),
                         mat_name="MAT_Paper", bevel=0.003))
        else:
            p.append(box((0.54, 0.60, 0.15), (cx, -0.08, 0.41), rot=(radians(2), 0, radians(-4)),
                         mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
        p.append(box((0.52, 0.16, 0.38), (cx, 0.21, 0.68), rot=(radians(-10), 0, radians(-3 + i * 3)),
                     mat_name="MAT_FabricBurgundy", bevel=0.045, segs=2))
    # Manta apedaçada tirada sobre el seient dret.
    p.append(box((0.58, 0.52, 0.035), (0.62, -0.08, 0.50), mat_name="MAT_Linen", bevel=0.015, segs=2))
    p.append(box((0.52, 0.16, 0.25), (0.62, -0.36, 0.39), rot=(radians(18), 0, 0), mat_name="MAT_Linen", bevel=0.02, segs=2))
    p.append(box((0.18, 0.18, 0.036), (0.48, -0.10, 0.505), rot=(0, 0, radians(8)), mat_name="MAT_Curtain", bevel=0.012))
    # Taca i brutícia al seient dret.
    p.append(box((0.22, 0.16, 0.006), (0.55, -0.22, 0.49), rot=(0, 0, radians(18)), mat_name="MAT_Rust", bevel=0.002))
    return finish_asset(p, "CB_SofaWorn")


# ---------------------------------------------------------------------------
# 43. Cuina econòmica bruta amb forn entreobert
# ---------------------------------------------------------------------------
def cb_kitchen_stove_dirty():
    p = []
    p.append(box((0.58, 0.56, 0.08), (0, 0.02, 0.04), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.62, 0.60, 0.80), (0, 0, 0.48), mat_name="MAT_EnamelWhite", bevel=0.018))
    p.append(box((0.64, 0.62, 0.035), (0, 0, 0.895), mat_name="MAT_Steel", bevel=0.012))
    # Forat fosc del forn i porta entreoberta amb la nansa.
    p.append(box((0.50, 0.025, 0.44), (0, -0.298, 0.40), mat_name="MAT_ConcreteDark", bevel=0.008))
    ang = radians(14.0)
    hy, hz = -0.30, 0.17
    dy, dz = -0.027, 0.23
    dcy = hy + dy * cos(ang) - dz * sin(ang)
    dcz = hz + dy * sin(ang) + dz * cos(ang)
    p.append(box((0.52, 0.022, 0.46), (0, dcy, dcz), rot=(ang, 0, 0),
                 mat_name="MAT_HospitalWhite", bevel=0.012))
    p.append(box((0.36, 0.016, 0.24), (0, dcy - 0.015, dcz + 0.02), rot=(ang, 0, 0),
                 mat_name="MAT_GlassDirty", bevel=0.005))
    hy2, hz2 = -0.045, 0.50
    hcy = hy + hy2 * cos(ang) - hz2 * sin(ang)
    hcz = hz + hy2 * sin(ang) + hz2 * cos(ang)
    p.append(box((0.48, 0.03, 0.03), (0, hcy, hcz), rot=(ang, 0, 0), mat_name="MAT_Chrome", bevel=0.008))
    for sx in (-1, 1):
        sy2 = sx * 0.22
        scy = hy + sy2 * 0 - 0.055 * cos(ang) - hz2 * sin(ang) * 0
        # Suports laterals de la nansa
        p.append(box((0.03, 0.055, 0.03), (sy2, hcy + 0.015, hcz), rot=(ang, 0, 0),
                     mat_name="MAT_Chrome", bevel=0.008))
    # Graella de fogons i una taca de cremat.
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(cylinder(0.085, 0.025, (sx * 0.15, sy * 0.14, 0.925), mat_name="MAT_Iron", segments=18))
            p.append(torus(0.07, 0.012, (sx * 0.15, sy * 0.14, 0.945), mat_name="MAT_Rust",
                           major_seg=18, minor_seg=6))
    p.append(torus(0.05, 0.008, (-0.15, 0.14, 0.958), mat_name="MAT_ConcreteDark", major_seg=18, minor_seg=5))
    p.append(cylinder(0.043, 0.003, (-0.15, 0.14, 0.955), mat_name="MAT_Rust", segments=16))
    # Només tres comandaments (un s'ha perdut) i d'un altre se n'ha anat el mànec.
    for i, x in enumerate((-0.21, -0.07, 0.21)):
        p.append(cylinder(0.024, 0.03, (x, -0.305, 0.78), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Iron", segments=12))
        if i == 1:
            p.append(box((0.05, 0.05, 0.02), (x, -0.325, 0.78), rot=(pi * 0.5, 0, 0),
                         mat_name="MAT_Rust", bevel=0.004))
    # Ronya, greix i un drap penjat a la nansa.
    p.append(box((0.56, 0.015, 0.11), (0, -0.30, 0.155), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.03, 0.035, 0.52), (0.305, -0.21, 0.48), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.26, 0.02, 0.24), (0.10, hcy - 0.022, hcz - 0.14), rot=(radians(4), 0, radians(5)),
                 mat_name="MAT_Linen", bevel=0.012))
    p.append(box((0.20, 0.028, 0.05), (0.10, hcy - 0.022, hcz - 0.01), rot=(radians(4), 0, radians(5)),
                 mat_name="MAT_Linen", bevel=0.01))
    p.append(box((0.23, 0.24, 0.006), (0.20, -0.18, 0.914), rot=(0, 0, radians(24)),
                 mat_name="MAT_Rust", bevel=0.002))
    return finish_asset(p, "CB_KitchenStoveDirty")


# ---------------------------------------------------------------------------
# 44. Mòdul baix de cuina amb una porta penjant
# ---------------------------------------------------------------------------
def cb_kitchen_base_worn():
    p = []
    p.append(box((1.16, 0.52, 0.10), (0, 0.02, 0.05), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((1.20, 0.58, 0.72), (0, 0, 0.46), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((1.24, 0.62, 0.04), (0, 0, 0.86), mat_name="MAT_FormicaCream", bevel=0.012))
    p.append(box((1.24, 0.02, 0.05), (0, -0.31, 0.855), mat_name="MAT_Steel", bevel=0.006))
    # Cantell del taulell escantonat i aixecat.
    p.append(box((0.22, 0.035, 0.012), (-0.53, -0.318, 0.872), rot=(0, 0, radians(-4)),
                 mat_name="MAT_Wood", bevel=0.004))
    p.append(prism_xz([(-0.63, 0.88), (-0.52, 0.88), (-0.58, 0.905)], 0.008,
                      y=-0.31, mat_name="MAT_Wood", bevel=0.002))
    # Porta esquerra oberta del tot: cavitat fosca amb prestatge i dues llaunes.
    p.append(box((0.55, 0.022, 0.60), (-0.30, -0.296, 0.46), mat_name="MAT_ConcreteDark", bevel=0.008))
    p.append(box((0.52, 0.10, 0.028), (-0.30, -0.33, 0.52), mat_name="MAT_Plywood", bevel=0.006))
    p.append(cylinder(0.032, 0.10, (-0.42, -0.34, 0.585), mat_name="MAT_Rust", segments=14))
    p.append(cylinder(0.03, 0.085, (-0.32, -0.345, 0.577), mat_name="MAT_Steel", segments=14))
    p.append(box((0.26, 0.025, 0.30), (-0.36, -0.30, 0.145), mat_name="MAT_FabricBurgundy", bevel=0.02, segs=2))
    # Porta esquerra caiguda de gairel·la cap enfora, amb una frontissa solta.
    p.append(box((0.57, 0.024, 0.62), (-0.34, -0.355, 0.42), rot=(radians(9), radians(-12), radians(0)),
                 mat_name="MAT_FormicaCream", bevel=0.012))
    p.append(box((0.025, 0.028, 0.16), (-0.56, -0.375, 0.52), rot=(radians(9), radians(-12), 0),
                 mat_name="MAT_Steel", bevel=0.006))
    p.append(cylinder(0.018, 0.09, (-0.595, -0.30, 0.19), mat_name="MAT_Rust", segments=10))
    # Porta dreta: li falta el tirador i té la formica pelada a baix.
    p.append(box((0.57, 0.024, 0.62), (0.30, -0.30, 0.46), mat_name="MAT_FormicaCream", bevel=0.012))
    p.append(box((0.20, 0.012, 0.16), (0.40, -0.315, 0.22), mat_name="MAT_Wood", bevel=0.004))
    p.append(box((0.20, 0.016, 0.05), (0.38, -0.318, 0.66), mat_name="MAT_Wood", bevel=0.004))
    # Rieres de brutícia i rovell.
    p.append(box((0.03, 0.02, 0.42), (-0.12, -0.302, 0.40), mat_name="MAT_Rust", bevel=0.003))
    p.append(box((0.18, 0.012, 0.24), (0.14, -0.314, 0.30), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.24, 0.012, 0.10), (0.35, -0.314, 0.16), mat_name="MAT_ConcreteDark", bevel=0.004))
    return finish_asset(p, "CB_KitchenBaseWorn")


# ---------------------------------------------------------------------------
# 45. Nevera vella amb la porta de baix entreoberta
# ---------------------------------------------------------------------------
def cb_fridge_broken():
    p = []
    p.append(box((0.58, 0.56, 0.08), (0, 0.02, 0.04), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.66, 0.64, 1.62), (0, 0, 0.90), mat_name="MAT_EnamelWhite", bevel=0.055, segs=3))
    # Cavitat bruta de la nevera amb prestatges i floridures.
    p.append(box((0.54, 0.022, 0.72), (0.0, -0.324, 0.88), mat_name="MAT_ConcreteDark", bevel=0.008))
    for z in (0.72, 0.96, 1.16):
        p.append(box((0.50, 0.05, 0.022), (0.0, -0.335, z), mat_name="MAT_Steel", bevel=0.005))
    for spec in [((-0.15, -0.34, 0.76), 0.09, 0.05), ((0.18, -0.34, 1.04), 0.07, 0.06), ((0.02, -0.34, 0.60), 0.11, 0.04)]:
        p.append(sphere(spec[1], spec[0], mat_name="MAT_Mold", scale=(1.0, 0.12, 0.7), segments=12, rings=6))
    p.append(box((0.30, 0.018, 0.05), (0.04, -0.338, 1.18), rot=(0, 0, radians(7)),
                 mat_name="MAT_Paper", bevel=0.01))
    # Porta de baix girada cap enfora (frontissa esquerra).
    ang = radians(-24.0)
    px, py = -0.32, -0.335
    dx, dy = 0.32, -0.035
    dcx = px + dx * cos(ang) - dy * sin(ang)
    dcy = py + dx * sin(ang) + dy * cos(ang)
    p.append(box((0.65, 0.05, 0.74), (dcx, dcy, 0.88), rot=(0, 0, ang),
                 mat_name="MAT_EnamelWhite", bevel=0.03, segs=2))
    # Junta groga i tirador trencat a terra.
    p.append(box((0.60, 0.035, 0.025), (dcx + 0.01, dcy - 0.015, 0.53), rot=(0, 0, ang),
                 mat_name="MAT_Rust", bevel=0.008))
    p.append(cylinder(0.018, 0.21, (dcx + 0.25, dcy - 0.02, 0.98), rot=(0, pi * 0.5, ang),
                      mat_name="MAT_Chrome", segments=10))
    p.append(cylinder(0.014, 0.18, (-0.15, -0.50, 0.02), rot=(0, pi * 0.5, radians(38)),
                      mat_name="MAT_Chrome", segments=10))
    # Porta del congelador (sencera) amb bonys i rovell.
    p.append(box((0.64, 0.015, 0.018), (0, -0.322, 1.25), mat_name="MAT_Iron", bevel=0.004))
    p.append(box((0.035, 0.055, 0.28), (0.24, -0.36, 1.45), mat_name="MAT_Chrome", bevel=0.012))
    p.append(box((0.16, 0.012, 0.10), (-0.16, -0.328, 1.52), rot=(0, 0, radians(-10)),
                 mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.12, 0.012, 0.08), (0.08, -0.328, 1.38), mat_name="MAT_Rust", bevel=0.004))
    for i in range(4):
        p.append(box((0.46, 0.02, 0.018), (0, -0.325, 0.17 + i * 0.042), mat_name="MAT_Iron", bevel=0.004))
    p.append(box((0.62, 0.015, 0.12), (0, -0.32, 0.09), mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.10, 0.012, 0.08), (0.30, -0.29, 1.68), rot=(0, 0, radians(12)),
                 mat_name="MAT_FormicaOchre", bevel=0.003))
    p.append(cylinder(0.022, 0.10, (-0.30, -0.30, 1.70), mat_name="MAT_Steel", segments=10))
    return finish_asset(p, "CB_FridgeBroken")


# ---------------------------------------------------------------------------
# 46-49. Danys de paret i runa (peces de paret amb origen al pla del mur)
# ---------------------------------------------------------------------------
def _irregular(rx, rz, n, seed, stretch=1.0):
    pts = []
    for i in range(n):
        a = tau * float(i) / float(n)
        k = 0.72 + 0.34 * abs(sin(a * 3.0 + seed)) + 0.18 * cos(a * 2.0 + seed * 1.7)
        pts.append((cos(a) * rx * k, sin(a) * rz * k * stretch))
    return pts


def cb_wall_peel():
    p = []
    # Crostes de guix al voltant i formigó nu al centre.
    p.append(prism_xz(_irregular(0.68, 0.46, 10, 0.7), 0.016, y=-0.008,
                      mat_name="MAT_HospitalWhite", bevel=0.005, name="Guix"))
    p.append(prism_xz(_irregular(0.36, 0.30, 8, 2.4), 0.016, y=-0.008,
                      mat_name="MAT_HospitalWhite", bevel=0.005, loc=(0.34, 0, 0.13), name="Guix2"))
    p.append(prism_xz(_irregular(0.30, 0.24, 8, 4.1), 0.016, y=-0.008,
                      mat_name="MAT_HospitalWhite", bevel=0.005, loc=(-0.36, 0, -0.12), name="Guix3"))
    p.append(prism_xz(_irregular(0.46, 0.32, 10, 1.4), 0.014, y=-0.021,
                      mat_name="MAT_ConcreteRaw", bevel=0.004, name="Formigo"))
    p.append(prism_xz(_irregular(0.18, 0.13, 8, 3.3), 0.012, y=-0.031,
                      mat_name="MAT_ConcreteDark", bevel=0.003, loc=(-0.12, 0, 0.05), name="FormigoFosc"))
    p.append(prism_xz(_irregular(0.14, 0.10, 7, 5.2), 0.012, y=-0.031,
                      mat_name="MAT_ConcreteDark", bevel=0.003, loc=(0.22, 0, -0.14), name="FormigoFosc2"))
    p.append(box((0.62, 0.010, 0.022), (0.02, -0.030, 0.14), mat_name="MAT_ConcreteDark", bevel=0.002))
    # Làmines de pintura que es desprenen a la vora.
    for spec in [(-0.56, 0.26, 0.16, 0.10, 32.0), (0.48, -0.20, 0.14, 0.09, -24.0),
                 (-0.18, -0.36, 0.13, 0.08, 12.0), (0.10, 0.40, 0.12, 0.07, -40.0),
                 (0.62, 0.20, 0.10, 0.07, 68.0), (-0.60, -0.10, 0.12, 0.06, 84.0)]:
        p.append(prism_xz([(0.0, 0.0), (spec[2], 0.0), (spec[2] * 0.55, spec[3])], 0.008,
                          y=-0.020, mat_name="MAT_HospitalWhite", bevel=0.002,
                          loc=(spec[0], 0, spec[1]), rot=(0, radians(spec[4]), 0)))
    return finish_asset(p, "CB_WallPeel")


def cb_wall_mold():
    p = []
    blobs = [(0.0, 0.0, 0.30, 0.22, 0.28), (0.24, 0.10, 0.24, 0.18, 1.2),
             (-0.22, -0.10, 0.25, 0.17, 2.1), (0.05, -0.17, 0.18, 0.13, 0.7),
             (-0.05, 0.19, 0.20, 0.12, 3.0), (0.36, -0.08, 0.14, 0.11, 4.4),
             (-0.34, 0.14, 0.13, 0.10, 1.8)]
    for i, (x, z, rx, rz, ph) in enumerate(blobs):
        a = ph
        p.append(sphere(1.0, (x, -0.008, z), mat_name="MAT_Mold",
                        scale=(rx, 0.010, rz), segments=18, rings=8))
    for x, z, w, h in [(-0.12, 0.20, 0.025, 0.34), (0.15, 0.18, 0.018, 0.28), (0.28, -0.12, 0.02, 0.22)]:
        p.append(prism_xz([(-w * 0.5, 0), (w * 0.5, 0), (w * 0.25, -h), (-w * 0.2, -h * 0.9)], 0.008,
                          y=-0.006, mat_name="MAT_Mold", bevel=0.002, loc=(x, 0, z)))
    for x, z, r in ((0.02, -0.02, 0.08), (-0.20, 0.12, 0.05), (0.26, 0.08, 0.06), (-0.05, -0.20, 0.04)):
        p.append(sphere(r, (x, -0.018, z), mat_name="MAT_ConcreteDark", scale=(1.1, 0.05, 0.9),
                        segments=12, rings=6))
    return finish_asset(p, "CB_WallMold")


def cb_wall_brick_patch():
    p = []
    # Crosta de guix trencada i llit de morter amb maons a la vista.
    p.append(prism_xz(_irregular(0.64, 0.48, 10, 1.2), 0.016, y=-0.008,
                      mat_name="MAT_HospitalWhite", bevel=0.005, name="Guix"))
    p.append(box((0.94, 0.012, 0.64), (0, -0.014, 0), mat_name="MAT_ConcreteDark", bevel=0.004))
    bw, bh, gap = 0.205, 0.095, 0.014
    for row in range(5):
        z = -0.238 + row * (bh + gap)
        offset = (bw + gap) * 0.5 if row % 2 == 1 else 0.0
        for col in range(4):
            x = -0.34 + col * (bw + gap) + offset
            if abs(x) > 0.40:
                continue
            if row == 3 and col == 1:
                continue  # maó caigut: es veu el morter fosc
            if (row * 4 + col) % 7 == 3:
                p.append(box((bw, 0.032, bh), (x + 0.015, -0.036, z), rot=(0, 0, radians(4)),
                             mat_name="MAT_Rust", bevel=0.01))
            else:
                p.append(box((bw, 0.036, bh), (x, -0.034, z), mat_name="MAT_BrickRaw", bevel=0.012))
    # Ferros de reforç doblegats al buit i esquerdes al guix.
    p.append(bar3((-0.02, -0.030, -0.045), (0.18, -0.030, -0.02), 0.018, 0.018, "MAT_Rust", 0.004, "Ferro"))
    p.append(bar3((0.18, -0.030, -0.02), (0.24, -0.030, -0.10), 0.018, 0.018, "MAT_Rust", 0.004, "Ferro"))
    for spec in [(-0.58, 0.26, 0.16, 0.10, 28.0), (0.58, -0.22, 0.14, 0.09, -30.0),
                 (0.0, 0.47, 0.16, 0.07, 6.0), (-0.50, -0.28, 0.12, 0.07, 55.0)]:
        p.append(prism_xz([(0.0, 0.0), (spec[2], 0.0), (spec[2] * 0.5, spec[3])], 0.008,
                          y=-0.020, mat_name="MAT_HospitalWhite", bevel=0.002,
                          loc=(spec[0], 0, spec[1]), rot=(0, radians(spec[4]), 0)))
    for spec in [(-0.54, 0.26, 0.36, 28.0), (0.56, 0.24, 0.30, -38.0), (0.0, -0.46, 0.42, 8.0)]:
        p.append(box((spec[2], 0.010, 0.013), (spec[0], -0.019, spec[1]),
                     rot=(0, radians(spec[3]), 0), mat_name="MAT_ConcreteDark", bevel=0.002))
    return finish_asset(p, "CB_WallBrickPatch")


def cb_wall_crack():
    p = []
    main = [(-0.30, 0.78), (-0.16, 0.52), (-0.24, 0.34), (-0.05, 0.12),
            (-0.12, -0.05), (0.12, -0.30), (0.04, -0.52), (0.24, -0.78)]
    branch = [(0.02, -0.36), (0.30, -0.44), (0.48, -0.64)]
    branch2 = [(-0.16, 0.50), (-0.44, 0.36), (-0.58, 0.14)]
    for poly, w in ((main, 0.020), (branch, 0.014), (branch2, 0.012)):
        for i in range(len(poly) - 1):
            x0, z0 = poly[i]
            x1, z1 = poly[i + 1]
            p.append(bar3((x0, -0.008, z0), (x1, -0.008, z1), w, 0.012,
                          "MAT_ConcreteDark", 0.002, "Esquerda"))
    # Formigó despellofat i làmines a la vora de l'esquerda.
    for spec in [(-0.02, 0.25, 0.24, 0.15, 0.9), (0.06, -0.26, 0.22, 0.13, 2.0), (-0.22, 0.46, 0.16, 0.10, 3.1)]:
        p.append(prism_xz(_irregular(spec[2], spec[3], 7, spec[4]), 0.010, y=-0.012,
                          mat_name="MAT_HospitalWhite", bevel=0.003, loc=(spec[0], 0, spec[1])))
        p.append(prism_xz(_irregular(spec[2] * 0.60, spec[3] * 0.58, 7, spec[4] + 1.0), 0.010, y=-0.018,
                          mat_name="MAT_ConcreteRaw", bevel=0.003, loc=(spec[0], 0, spec[1])))
    for spec in [(-0.34, 0.62, 0.12, 0.08, 20.0), (0.20, -0.10, 0.10, 0.06, -35.0), (0.12, 0.05, 0.13, 0.07, 15.0)]:
        p.append(prism_xz([(0.0, 0.0), (spec[2], 0.0), (spec[2] * 0.5, spec[3])], 0.007,
                          y=-0.010, mat_name="MAT_HospitalWhite", bevel=0.002,
                          loc=(spec[0], 0, spec[1]), rot=(0, radians(spec[4]), 0)))
    return finish_asset(p, "CB_WallCrack")


def cb_plaster_rubble():
    p = []
    p.append(cylinder(0.33, 0.012, (0.0, 0.0, 0.006), mat_name="MAT_ConcreteDark", segments=18))
    p.append(cylinder(0.20, 0.010, (0.22, 0.10, 0.005), mat_name="MAT_ConcreteDark", segments=16))
    chunks = [
        ((0.22, 0.15, 0.035), -0.10, -0.04, 0.0, "MAT_HospitalWhite", 0.02),
        ((0.16, 0.12, 0.04), 0.14, 0.08, radians(26), "MAT_HospitalWhite", 0.0),
        ((0.13, 0.10, 0.03), -0.16, 0.12, radians(-32), "MAT_ConcreteRaw", 0.0),
        ((0.10, 0.08, 0.035), 0.06, -0.16, radians(55), "MAT_HospitalWhite", 0.0),
        ((0.09, 0.07, 0.025), 0.24, -0.09, radians(-15), "MAT_HospitalWhite", 0.0),
        ((0.08, 0.06, 0.025), -0.05, 0.21, radians(70), "MAT_ConcreteRaw", 0.0),
        ((0.07, 0.05, 0.02), -0.24, -0.14, radians(12), "MAT_HospitalWhite", 0.0),
    ]
    for size, x, y, yaw, m, lift in chunks:
        _floor_box(p, size, x, y, m, yaw=yaw, rx=radians(7 if lift == 0.0 else 0), bevel=0.012, lift=lift + 0.008)
    # Una llosa més gran recolzada sobre els trossos.
    _floor_box(p, (0.28, 0.20, 0.04), 0.02, 0.06, "MAT_HospitalWhite", yaw=radians(18), rx=radians(10), ry=radians(8), bevel=0.014, lift=0.065)
    for x, y, s in ((0.30, 0.18, 0.035), (-0.30, 0.04, 0.03), (0.10, -0.26, 0.03), (-0.18, -0.24, 0.025)):
        _floor_box(p, (s, s * 0.8, 0.012), x, y, "MAT_HospitalWhite", yaw=radians(x * 90), bevel=0.003, lift=0.002)
    return finish_asset(p, "CB_PlasterRubble")


# ---------------------------------------------------------------------------
# 50. Ampolla trencada i vidres
# ---------------------------------------------------------------------------
def cb_bottle_broken():
    p = []
    # Cul d'ampolla amb la vora trencada.
    p.append(lathe([(0.0, 0.0), (0.036, 0.0), (0.039, 0.02), (0.039, 0.105), (0.036, 0.11),
                    (0.0, 0.105)], mat_name="MAT_GlassDirty", segments=18))
    for a in (0.3, 1.4, 2.6, 3.9, 5.1):
        cx, cy = cos(a) * 0.033, sin(a) * 0.033
        p.append(prism_xz([(-0.018, 0.0), (0.018, 0.0), (0.0, 0.045)], 0.008,
                          y=-0.0, mat_name="MAT_GlassDirty", bevel=0.002,
                          loc=(cx, cy, 0.102), rot=(0, 0, a)))
    p.append(lathe([(0.0, 0.0), (0.0395, 0.0), (0.0395, 0.055), (0.0, 0.055)],
                   mat_name="MAT_Paper", segments=18, loc=(0.0, 0.0, 0.045)))
    # Coll i tap solts i esquerdills a terra.
    p.append(cylinder(0.018, 0.024, (0.19, 0.10, 0.012), mat_name="MAT_Steel", segments=12))
    p.append(bar3((-0.02, 0.02, 0.014), (0.14, 0.18, 0.014), 0.026, 0.022, "MAT_GlassDirty", 0.004, "Coll"))
    shards = [(0.02, 0.10, 0.07), (0.12, -0.06, 0.09), (-0.09, -0.12, 0.08),
              (0.17, 0.04, 0.05), (-0.16, 0.10, 0.06), (0.10, 0.02, 0.04)]
    for i, (x, y, h) in enumerate(shards):
        pts = [(0.0, 0.0), (h, 0.01), (h * 0.4, h * 0.55)]
        p.append(prism_xy(pts, 0.0, 0.008, mat_name="MAT_GlassDirty", bevel=0.002,
                          loc=(x, y, 0.0), rot=(0, 0, i * 0.8)))
    p.append(box((0.09, 0.05, 0.005), (-0.10, 0.16, 0.006), rot=(0, 0, radians(24)),
                 mat_name="MAT_Paper", bevel=0.002))
    return finish_asset(p, "CB_BottleBroken")





BUILDERS = [
    ("CB_DiningTable", cb_dining_table),
    ("CB_Chair", cb_chair),
    ("CB_Sideboard", cb_sideboard),
    ("CB_Radio", cb_radio),
    ("CB_KitchenBase", cb_kitchen_base),
    ("CB_KitchenSink", cb_kitchen_sink),
    ("CB_KitchenStove", cb_kitchen_stove),
    ("CB_WallCabinet", cb_wall_cabinet),
    ("CB_Fridge", cb_fridge),
    ("CB_Bed", cb_bed),
    ("CB_Nightstand", cb_nightstand),
    ("CB_TableLamp", cb_table_lamp),
    ("CB_Wardrobe", cb_wardrobe),
    ("CB_Shelf", cb_shelf),
    ("CB_WallShelf", cb_wall_shelf),
    ("CB_Sofa", cb_sofa),
    ("CB_Armchair", cb_armchair),
    ("CB_CoffeeTable", cb_coffee_table),
    ("CB_Rug", cb_rug),
    ("CB_PaintingA", cb_painting_a),
    ("CB_PaintingB", cb_painting_b),
    ("CB_PaintingC", cb_painting_c),
    ("CB_WallClock", cb_wall_clock),
    ("CB_Mirror", cb_mirror),
    ("CB_Plant", cb_plant),
    ("CB_Doormat", cb_doormat),
    ("CB_Crate", cb_crate),
    ("CB_Toolbox", cb_toolbox),
    ("CB_Tools", cb_tools),
    ("CB_CardboardBox", cb_cardboard_box),
    ("CB_Bottle", cb_bottle),
    ("CB_Bucket", cb_bucket),
    ("CB_Basketball", cb_basketball),
    ("CB_BasketHoop", cb_basket_hoop),
    ("CB_FishNet", cb_fish_net),
    ("CB_Cup", cb_cup),
    ("CB_Pot", cb_pot),
    ("CB_Pan", cb_pan),
    ("CB_Books", cb_books),
    ("CB_DiningTableWorn", cb_dining_table_worn),
    ("CB_ChairBroken", cb_chair_broken),
    ("CB_SofaWorn", cb_sofa_worn),
    ("CB_KitchenStoveDirty", cb_kitchen_stove_dirty),
    ("CB_KitchenBaseWorn", cb_kitchen_base_worn),
    ("CB_FridgeBroken", cb_fridge_broken),
    ("CB_WallPeel", cb_wall_peel),
    ("CB_WallMold", cb_wall_mold),
    ("CB_WallBrickPatch", cb_wall_brick_patch),
    ("CB_WallCrack", cb_wall_crack),
    ("CB_PlasterRubble", cb_plaster_rubble),
    ("CB_BottleBroken", cb_bottle_broken),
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


def arrange(objs, spacing_x=3.6, spacing_y=3.8, cols=7):
    for i, obj in enumerate(objs):
        obj.location.x = (i % cols) * spacing_x
        obj.location.y = (i // cols) * spacing_y
        obj.location.z = 0.0
