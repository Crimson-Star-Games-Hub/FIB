"""Peces de la zona pilot d'El Raso (plaça i carrer major).

Ús, des de l'arrel del projecte:
    blender --background --python assets/models/raso_brutalist_source/build_raso_pilot.py [-- NOM ...]
"""
import os
import sys

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "mansion_hero_source"))
sys.path.append(os.path.join(HERE, "..", "furniture_source"))
import mansion_builder_lib as L  # noqa: E402

L.ROOT = os.path.normpath(os.path.join(HERE, "..", "raso_brutalist"))
L.RESOLVE_COPLANAR_DEFAULT = True
for _name, _color, _rough, _metal in (
        ("MAT_CarPaint", (0.35, 0.33, 0.27, 1), 0.5, 0.0), ("MAT_CarChrome", (0.3, 0.28, 0.25, 1), 0.4, 1.0),
        ("MAT_CarGlass", (0.1, 0.12, 0.12, 1), 0.2, 0.0), ("MAT_CarLens", (0.6, 0.6, 0.55, 1), 0.2, 0.0),
        ("MAT_CarAmber", (0.5, 0.2, 0.03, 1), 0.4, 0.0), ("MAT_CarTail", (0.3, 0.02, 0.02, 1), 0.4, 0.0),
        ("MAT_CarSeat", (0.12, 0.06, 0.04, 1), 0.7, 0.0), ("MAT_CarSteel", (0.12, 0.08, 0.06, 1), 0.7, 0.6),
        ("MAT_Rubber", (0.02, 0.02, 0.02, 1), 0.9, 0.0), ("MAT_Charcoal", (0.012, 0.012, 0.014, 1), 0.85, 0.0),
        ("MAT_Iron", (0.03, 0.03, 0.04, 1), 0.6, 0.85), ("MAT_Rust", (0.19, 0.09, 0.045, 1), 0.8, 0.25),
        ("MAT_SignWhite", (0.55, 0.53, 0.44, 1), 0.45, 0.0), ("MAT_Steel", (0.18, 0.2, 0.23, 1), 0.34, 1.0),
        ("MAT_ConcreteRaw", (0.3, 0.3, 0.28, 1), 0.88, 0.0), ("MAT_ConcreteDark", (0.13, 0.135, 0.13, 1), 0.92, 0.0),
        ("MAT_BrickRaw", (0.15, 0.055, 0.032, 1), 0.9, 0.0), ("MAT_WoodWarm", (0.2, 0.11, 0.055, 1), 0.55, 0.0),
        ("MAT_LampWarm", (0.85, 0.55, 0.25, 1), 0.3, 0.0), ("MAT_PaintedMetal", (0.022, 0.028, 0.027, 1), 0.42, 0.65),
        ("MAT_GlassWindow", (0.035, 0.055, 0.065, 1), 0.1, 0.35), ("MAT_PaintOchre", (0.32, 0.2, 0.05, 1), 0.56, 0.05),
        ("MAT_PaintTeal", (0.03, 0.095, 0.105, 1), 0.52, 0.05), ("MAT_Dust", (0.25, 0.22, 0.17, 1), 0.95, 0.0),
        ("MAT_LampPaint", (0.1, 0.12, 0.1, 1), 0.6, 0.3), ("MAT_ShelterRoof", (0.3, 0.25, 0.12, 1), 0.6, 0.0),
        ("MAT_ShelterPoster", (0.4, 0.37, 0.3, 1), 0.85, 0.0), ("MAT_ShutterWood", (0.2, 0.16, 0.1, 1), 0.8, 0.0),
        ("MAT_DownpipeZinc", (0.2, 0.2, 0.2, 1), 0.6, 0.5), ("MAT_BarkDead", (0.2, 0.18, 0.15, 1), 0.95, 0.0),
        ("MAT_FountainStone", (0.4, 0.36, 0.28, 1), 0.85, 0.0), ("MAT_PoleWood", (0.09, 0.07, 0.05, 1), 0.9, 0.0),
        ("MAT_RuinBrick", (0.25, 0.12, 0.08, 1), 0.94, 0.0), ("MAT_RuinPlaster", (0.45, 0.4, 0.31, 1), 0.92, 0.0), ("MAT_HospitalWhite", (0.6, 0.6, 0.56, 1), 0.4, 0.0),
        ("MAT_ChurchWall", (0.6, 0.56, 0.47, 1), 0.92, 0.0), ("MAT_MotelWall", (0.6, 0.53, 0.41, 1), 0.92, 0.0),
        ("MAT_MotelAccent", (0.05, 0.13, 0.13, 1), 0.8, 0.0), ("MAT_HospitalTile", (0.2, 0.28, 0.24, 1), 0.45, 0.0),
        ("MAT_FrameWhite", (0.6, 0.57, 0.48, 1), 0.6, 0.0), ("MAT_TrimConcrete", (0.25, 0.24, 0.2, 1), 0.88, 0.0), ("MAT_RoofTile", (0.25, 0.07, 0.03, 1), 0.9, 0.0),
        ("MAT_StainedBlue", (0.01, 0.02, 0.07, 1), 0.2, 0.0), ("MAT_StainedAmber", (0.12, 0.04, 0.005, 1), 0.2, 0.0),
        ("MAT_PaintRed", (0.4, 0.02, 0.015, 1), 0.5, 0.0), ("MAT_TowerBrick", (0.25, 0.12, 0.08, 1), 0.92, 0.0), ("MAT_ChurchBronze", (0.35, 0.15, 0.03, 1), 0.4, 0.94),
        ("MAT_BoardConcrete", (0.28, 0.25, 0.19, 1), 0.88, 0.0), ("MAT_AsphaltRoof", (0.02, 0.02, 0.02, 1), 0.92, 0.0),
        ("MAT_HouseJoinery", (0.04, 0.12, 0.11, 1), 0.7, 0.0), ("MAT_DoorPaint", (0.09, 0.04, 0.02, 1), 0.7, 0.0), ("MAT_CivicBrick", (0.3, 0.13, 0.08, 1), 0.9, 0.0), ("MAT_SheetRusty", (0.18, 0.11, 0.07, 1), 0.8, 0.3), ("MAT_CanvasTarp", (0.4, 0.36, 0.28, 1), 0.9, 0.0),
        ("MAT_YardPaint", (0.05, 0.1, 0.06, 1), 0.7, 0.3), ("MAT_AwningCream", (0.5, 0.45, 0.35, 1), 0.95, 0.0), ("MAT_AwningGreen", (0.12, 0.22, 0.17, 1), 0.95, 0.0), ("MAT_SackCloth", (0.3, 0.23, 0.14, 1), 0.95, 0.0), ("MAT_ColdLight", (0.8, 0.85, 0.85, 1), 0.3, 0.0), ("MAT_GlassDirty", (0.05, 0.07, 0.05, 1), 0.2, 0.0),
        ("MAT_FruitRed", (0.35, 0.03, 0.01, 1), 0.4, 0.0), ("MAT_FruitGreen", (0.12, 0.2, 0.05, 1), 0.6, 0.0), ("MAT_FruitOrange", (0.5, 0.17, 0.02, 1), 0.5, 0.0), ("MAT_FruitEarth", (0.2, 0.13, 0.07, 1), 0.9, 0.0),
        ("MAT_InnerWall", (0.55, 0.5, 0.4, 1), 0.92, 0.0), ("MAT_InnerDado", (0.2, 0.28, 0.24, 1), 0.5, 0.0),
        ("MAT_InnerTrim", (0.15, 0.08, 0.05, 1), 0.7, 0.0), ("MAT_InnerKitchenTile", (0.6, 0.58, 0.5, 1), 0.3, 0.0),
        ("MAT_InnerBeam", (0.1, 0.065, 0.04, 1), 0.85, 0.0), ("MAT_InnerVault", (0.6, 0.56, 0.47, 1), 0.92, 0.0),
        ("MAT_InnerFrame", (0.14, 0.09, 0.05, 1), 0.7, 0.0), ("MAT_InnerWindow", (0.5, 0.6, 0.65, 1), 0.2, 0.0),
        ("MAT_InnerSoot", (0.02, 0.018, 0.015, 1), 0.95, 0.0), ("MAT_InnerHearthBrick", (0.2, 0.09, 0.055, 1), 0.9, 0.0),
        ("MAT_PaintRedFaded", (0.22, 0.02, 0.012, 1), 0.56, 0.0)):
    L.MATERIALS[_name] = (_color, _rough, _metal)

class _Neutral(dict):
    """Color aproximat per als materials que només es defineixen a Godot."""

    def __missing__(self, key):
        return ((0.35, 0.32, 0.27, 1), 0.7, 0.0)

    def __contains__(self, key):
        return True


L.MATERIALS = _Neutral(L.MATERIALS)

import pilot_car  # noqa: E402
import pilot_props  # noqa: E402
import pilot_buildings  # noqa: E402
import pilot_hospital  # noqa: E402
import pilot_houses  # noqa: E402
import pilot_doors  # noqa: E402
import pilot_factories  # noqa: E402
import pilot_town_hall  # noqa: E402
import pilot_street  # noqa: E402
import pilot_yard  # noqa: E402
import pilot_market  # noqa: E402
import pilot_interiors  # noqa: E402
import pilot_church_inside  # noqa: E402
import pilot_town_hall_inside  # noqa: E402
import pilot_motel_inside  # noqa: E402
import pilot_mansion_inside  # noqa: E402
import pilot_factory_inside  # noqa: E402
import pilot_catacumbes_inside  # noqa: E402
import pilot_ship  # noqa: E402
import pilot_coast  # noqa: E402
import pilot_sewer_inside  # noqa: E402
import pilot_bunker_inside  # noqa: E402

ASSETS = {
    "RB_CarSaloon": lambda: pilot_car.build("RB_CarSaloon"),
    "RB_CarSaloonWreck": lambda: pilot_car.build("RB_CarSaloonWreck", wrecked=True),
}
ASSETS.update(pilot_props.ASSETS)
ASSETS.update(pilot_street.ASSETS)
ASSETS.update(pilot_buildings.ASSETS)
ASSETS.update(pilot_hospital.ASSETS)
ASSETS.update(pilot_houses.ASSETS)
ASSETS.update(pilot_doors.ASSETS)
ASSETS.update(pilot_factories.ASSETS)
ASSETS.update(pilot_town_hall.ASSETS)
ASSETS.update(pilot_yard.ASSETS)
ASSETS.update(pilot_market.ASSETS)
ASSETS.update(pilot_interiors.ASSETS)
ASSETS.update(pilot_church_inside.ASSETS)
ASSETS.update(pilot_town_hall_inside.ASSETS)
ASSETS.update(pilot_motel_inside.ASSETS)
ASSETS.update(pilot_mansion_inside.ASSETS)
ASSETS.update(pilot_factory_inside.ASSETS)
ASSETS.update(pilot_catacumbes_inside.ASSETS)
ASSETS.update(pilot_ship.ASSETS)
ASSETS.update(pilot_coast.ASSETS)
ASSETS.update(pilot_sewer_inside.ASSETS)
ASSETS.update(pilot_bunker_inside.ASSETS)

FOLDERS = {"AD_": "mansion_hero", "FB_": "factories_brutalist", "CT_": "catacumbes_brutalist", "PB_": "platja_brutalist",
           "CV_": "clavegueram_brutalist", "BK_": "bunker_brutalist"}

wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(ASSETS)
_defaults = (L.AO_MIN_VALUE, L.RESOLVE_COPLANAR_DEFAULT)
for asset in wanted:
    L.AO_MIN_VALUE, L.RESOLVE_COPLANAR_DEFAULT = _defaults
    L.ROOT = os.path.normpath(os.path.join(HERE, "..", FOLDERS.get(asset[:3], "raso_brutalist")))
    L.new_scene()
    obj = ASSETS[asset]()
    print("PILOT", asset, len(obj.data.loop_triangles) or sum(len(p.vertices) - 2 for p in obj.data.polygons),
          "tris", [round(v, 2) for v in obj.dimensions])
