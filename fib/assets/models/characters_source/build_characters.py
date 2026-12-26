"""Genera els personatges modulars de qualitat de FIB amb Blender + MPFB2 + MakeHuman.

Aquest script substitueix l'antic generador paramètric de maniquins primitius
(Fase E) per un pipeline amb bases humanes realistes de MakeHuman/MPFB2:
  - cossos masculí i femení amb esquelet de joc (`game_engine`, 52 ossos),
    pell, ulls, celles, pestanyes, 9 pentinats, 2 barbes (homes) i sabates,
    amb trets facials i siluetes diferenciats per gènere;
  - roba interior (samarreta de tirants i calçotets) generada sobre la malla
    del cos, amb costures suavitzades i projecció BVH;
  - 16 peces de roba modulars per a cada gènere: peces bàsiques gastades,
    variants trencades/post-apocalíptiques, uniforme militar camuflat, cuir
    blau fosc, bata de metge i abric desgastat, amb textures PBR i tints;
  - animacions Idle i Walk incrustades al cos base, amb poses naturals i les
    mans separades del cos i de la roba.

Requisits previs (vegeu README.md de characters_source):
  1. Blender 5.2 amb l'extensió MPFB2 instal·lada i activada.
  2. Els asset packs de MakeHuman a `FIB_MH_ASSETS` (per defecte
     `assets/models/characters_source/makehuman_assets`, o una ruta externa):
     makehuman_system_assets (CC0), shirts01 (CC0), pants01 (CC0),
     shirts02 (CC-BY), pants02 (CC-BY), bodyparts05 (CC0).
  3. Les textures optimitzades a `opt_textures/` (es generen amb
     `prepare_makehuman_textures.py`, que necessita Python + Pillow).

Ús:
  blender -b --python build_characters.py
  FIB_TARGET=base_male,base_female blender -b --python build_characters.py
"""
import bpy
import bmesh
import importlib
import json
import math
import os
import random
import sys
import tempfile
import time
from mathutils import Quaternion, Vector
from mathutils.bvhtree import BVHTree

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "characters"))
TEX_DIR = os.path.join(SOURCE_DIR, "opt_textures")
MH_ASSETS = os.environ.get(
    "FIB_MH_ASSETS",
    os.path.join(SOURCE_DIR, "makehuman_assets"),
)
TARGET_FILTER = [t.strip() for t in os.environ.get("FIB_TARGET", "").split(",") if t.strip()]
COVERAGE_DIR = os.environ.get("FIB_COVERAGE_DIR", tempfile.gettempdir())
BODY_HIDE_INSET = 0.018

# ---------------------------------------------------------------------------
#  Catàleg de roba (els noms de fitxer coincideixen amb ModularCharacter)
# ---------------------------------------------------------------------------
# `offset`: separació mínima (m) de la peça respecte del cos. Les peces de
# dalt es posen per fora de les de baix (12-14 mm contra 6-7 mm) perquè la
# cintura dels pantalons no traspassi mai un jersei o una camisa en animar-se.
# `asset`: mateix `.mhclo` per als dos gèneres o diccionari `{male, female}`.
# `tear`: retocs de geometria post-apocalíptics (forats, vores esquinçades,
# genolls estripats, vores de folre) fets amb bmesh abans de la projecció BVH.
# `shorts`: retall a l'alçada del genoll dels pantalons de càrrega.
GARMENTS = {
    "top_tshirt": {"asset": ("clothes", "toigo_basic_tucked_t-shirt.mhclo"), "offset": 0.0160},
    "top_shirt": {"asset": ("clothes", "elvs_male_shirt_untucked_bd1.mhclo"), "offset": 0.0170},
    "top_jacket": {"asset": ("clothes", "elvs_hooded_sweat_jacket1.mhclo"), "offset": 0.0200},
    "top_turtleneck": {"asset": ("clothes", "mindfront_knitted_sweater_01.mhclo"), "offset": 0.0160},
    "bottom_trousers": {"asset": ("clothes", "elvs_male_trouser.mhclo"), "offset": 0.0060},
    "bottom_jeans": {"asset": ("clothes", "elvs_jeans_straight_leg.mhclo"), "offset": 0.0060},
    "bottom_workpants": {"asset": ("clothes", "cortu_cargo_pants.mhclo"), "offset": 0.0070},
    "bottom_shorts": {"asset": ("clothes", "cortu_cargo_pants.mhclo"), "offset": 0.0060, "shorts": True},
    # Variants post-apocaliptiques i peces de rol
    "top_tshirt_torn": {
        "asset": {
            "male": ("clothes", "elvs_crude_t-shirt_male.mhclo"),
            "female": ("clothes", "joepal_crude_t-shirt_female.mhclo"),
        },
        "offset": 0.0160, "tear": "tshirt", "subsurf": 2,
    },
    "top_shirt_torn": {"asset": ("clothes", "elvs_male_shirt_untucked_bd1.mhclo"), "offset": 0.0170, "tear": "shirt"},
    "top_militar": {"asset": ("clothes", "elvs_hooded_sweat_jacket1.mhclo"), "offset": 0.0200},
    "top_leather": {"asset": ("clothes", "elvs_male_shirt_untucked_bd1.mhclo"), "offset": 0.0180},
    "top_doctor_coat": {
        "asset": ("clothes", "mindfront_cardigan_long_open_front.mhclo"), "offset": 0.0220,
        "inner": {
            "asset": {
                "male": ("clothes", "elvs_crude_t-shirt_male.mhclo"),
                "female": ("clothes", "joepal_crude_t-shirt_female.mhclo"),
            },
            "offset": 0.0120,
        },
    },
    "top_coat_worn": {
        "asset": ("clothes", "mindfront_cardigan_long_open_front.mhclo"), "offset": 0.0220,
        "tear": "coat",
        "inner": {
            "asset": {
                "male": ("clothes", "elvs_crude_t-shirt_male.mhclo"),
                "female": ("clothes", "joepal_crude_t-shirt_female.mhclo"),
            },
            "offset": 0.0120,
        },
    },
    "bottom_jeans_torn": {"asset": ("clothes", "elvs_jeans_straight_leg.mhclo"), "offset": 0.0060, "tear": "jeans"},
    "bottom_militar": {"asset": ("clothes", "cortu_cargo_pants.mhclo"), "offset": 0.0070},
    # Quarta passada: mes varietat de roba (tex per genere si el model difereix)
    "top_sweater": {
        "asset": {
            "male": ("clothes", "mindfront_knitted_sweater_02.mhclo"),
            "female": ("clothes", "janexx_old_female_sweater.mhclo"),
        },
        "tex": {"male": "top_sweater_male", "female": "top_sweater_female"},
        "offset": 0.0170,
    },
    "top_boho": {
        "asset": {
            "male": ("clothes", "elvs_male_boho_top1.mhclo"),
            "female": ("clothes", "punkduck_lace_up_blouse.mhclo"),
        },
        "tex": {"male": "top_boho_male", "female": "top_boho_female"},
        "offset": 0.0180,
    },
    "top_suit": {
        "asset": {
            "male": ("clothes", "toigo_male_suit_3.mhclo"),
            "female": ("clothes", "toigo_female_suit.mhclo"),
        },
        "tex": {"male": "top_suit_male", "female": "top_suit_female"},
        "offset": 0.0110, "cut_lower": True, "preserve_layers": True, "decimate": 0.55,
    },
    "top_fisherman": {"asset": ("clothes", "toigo_fisherman_sweater.mhclo"), "offset": 0.0170},
    "bottom_trousers_alt": {
        "asset": {
            "male": ("clothes", "mindfront_male_trousers_2.mhclo"),
            "female": ("clothes", "mindfront_female_trousers_1.mhclo"),
        },
        "tex": {"male": "bottom_trousers_alt_male", "female": "bottom_trousers_alt_female"},
        "offset": 0.0065,
    },
    "bottom_jeans_alt": {
        "asset": {
            "male": ("clothes", "punkduck_male_classic_jeans.mhclo"),
            "female": ("clothes", "punkduck_female_tight_jeans.mhclo"),
        },
        "tex": {"male": "bottom_jeans_alt_male", "female": "bottom_jeans_alt_female"},
        "offset": 0.0060,
    },
    "bottom_shorts_jeans": {"asset": ("clothes", "cortu_jeans_shorts.mhclo"), "offset": 0.0060},
}
# Els baixos es comprimeixen a la cintura (fins a `BOTTOM_WAIST_MAX`) perquè
# qualsevol peça de dalt (mínim 16 mm) quedi sempre per fora sense traspassos.
BOTTOM_WAIST_MAX = 0.0095

# Trets de modelatge MakeHuman per reforçar el dimorfisme sexual i la varietat
# de rostres (aplicats abans d'ajustar-hi cabells, ulls, celles i barbes).
MALE_TARGETS = [
    ("head-square", 0.45), ("head-rectangular", 0.30),
    ("chin-width-incr", 0.45), ("chin-bones-incr", 0.35),
    ("chin-prominent-incr", 0.30),
    ("l-cheek-bones-incr", 0.35), ("r-cheek-bones-incr", 0.35),
    ("nose-scale-horiz-incr", 0.25),
    ("eyebrows-angle-down", 0.20),
    ("torso-vshape-incr", 0.55), ("torso-muscle-pectoral-incr", 0.45),
    ("torso-muscle-dorsi-incr", 0.35), ("measure-shoulder-dist-incr", 0.50),
    ("measure-waist-circ-decr", 0.25), ("measure-hips-circ-decr", 0.15),
    ("neck-scale-horiz-incr", 0.40), ("measure-neck-circ-incr", 0.30),
    ("l-upperarm-muscle-incr", 0.45), ("r-upperarm-muscle-incr", 0.45),
    ("l-upperarm-shoulder-muscle-incr", 0.35), ("r-upperarm-shoulder-muscle-incr", 0.35),
    ("l-upperleg-muscle-incr", 0.25), ("r-upperleg-muscle-incr", 0.25),
]
FEMALE_TARGETS = [
    ("head-oval", 0.40),
    ("chin-width-decr", 0.40), ("chin-bones-decr", 0.35),
    ("chin-prominent-decr", 0.20), ("nose-scale-horiz-decr", 0.20),
    ("l-cheek-volume-incr", 0.25), ("r-cheek-volume-incr", 0.25),
    ("mouth-lowerlip-volume-incr", 0.28), ("mouth-upperlip-volume-incr", 0.18),
    ("l-eye-scale-incr", 0.18), ("r-eye-scale-incr", 0.18),
    ("eyebrows-angle-up", 0.10),
    ("measure-waist-circ-decr", 0.35), ("measure-hips-circ-incr", 0.45),
    ("measure-bust-circ-incr", 0.22), ("measure-shoulder-dist-decr", 0.30),
    ("torso-vshape-decr", 0.25), ("measure-underbust-circ-decr", 0.20),
    ("neck-scale-horiz-decr", 0.35), ("buttocks-volume-incr", 0.20),
    ("l-upperarm-muscle-decr", 0.20), ("r-upperarm-muscle-decr", 0.20),
]

# Pentinats (índex = posició a `CharacterStyleLibrary.HAIR_NODE_NAMES`):
#   0 HairShort (short04)     1 HairShortAlt (short02)  2 HairMilitary (short01
#   retallat arran de crani)  3 HairAfro (afro01)        4 HairLong (long01)
#   5 HairBob (bob01)         6 HairBobSilver (bob02)    7 HairPonytail
#   8 HairBraid (braid01)     9 HairSwept             10 HairCrest
#  11 HairUndercut            12 HairUpdo              13 HairWavyBob
#  14 HairBangsBob            15 HairBraidBun          16 HairHazel.
# Els tres primers valors són (rol, fitxer .mhclo, subsurf); els pentinats
# nous dels packs hair02 (CC-BY) ja tenen prou densitat i no se subdivideixen,
# perquè els GLB de personatges continuen per sota de 100 MB.
HAIR_ASSETS = [
    ("HairShort", "short04.mhclo", True),
    ("HairShortAlt", "short02.mhclo", True),
    ("HairMilitary", "short01.mhclo", True),
    ("HairAfro", "afro01.mhclo", True),
    ("HairLong", "long01.mhclo", True),
    ("HairBob", "bob01.mhclo", True),
    ("HairBobSilver", "bob02.mhclo", True),
    ("HairPonytail", "ponytail01.mhclo", True),
    ("HairBraid", "braid01.mhclo", True),
    ("HairSwept", "elvs_grump_hair.mhclo", False),
    ("HairCrest", "elvs_maxwell_hair.mhclo", False),
    ("HairUndercut", "elvs_keylth_hair.mhclo", False),
    ("HairUpdo", "elvs_50s_updo.mhclo", False),
    ("HairWavyBob", "elvs_wavy_bob.mhclo", False),
    ("HairBangsBob", "elvs_witchy_lil_bob.mhclo", False),
    ("HairBraidBun", "elvs_braid_bun.mhclo", False),
    ("HairHazel", "elvs_hazel_hair.mhclo", False),
]
## Decimació (COLLAPSE) dels pentinats nous amb més geometria per mantenir
## el pressupost de triangles i el límit de 100 MB dels GLB.
HAIR_DECIMATE = {
    "HairSwept": 0.45,
    "HairBraidBun": 0.35,
}

# Textures optimitzades per a la base (dins opt_textures/)
BASE_MATERIALS = {
    "Body": ("CH_Skin", "skin_fallback.jpg", "skin_fallback_normal.jpg", False, 0.56),
    "Shoes": ("CH_Shoes", "shoes_diffuse.jpg", "shoes_normal.jpg", False, 0.48),
    "Eyes": ("CH_Eyes", "eyes_brown.png", None, False, 0.08),
    "Eyebrows": ("CH_Eyebrows", "eyebrows.png", None, True, 0.82),
    "Eyelashes": ("CH_Eyelashes", "eyelashes.png", None, True, 0.82),
    "HairShort": ("CH_HairShort", "hair_short.png", None, True, 0.56),
    "HairShortAlt": ("CH_HairShortAlt", "hair_short_alt.png", None, True, 0.56),
    "HairMilitary": ("CH_HairMilitary", "hair_military.png", None, True, 0.56),
    "HairAfro": ("CH_HairAfro", "hair_afro.png", None, True, 0.56),
    "HairLong": ("CH_HairLong", "hair_long.png", None, True, 0.56),
    "HairBob": ("CH_HairBob", "hair_bob.png", None, True, 0.56),
    "HairBobSilver": ("CH_HairBobSilver", "hair_bob_silver.png", None, True, 0.56),
    "HairPonytail": ("CH_HairPonytail", "hair_ponytail.png", None, True, 0.56),
    "HairBraid": ("CH_HairBraid", "hair_braid.png", None, True, 0.56),
    "HairSwept": ("CH_HairSwept", "hair_swept.png", None, True, 0.56),
    "HairCrest": ("CH_HairCrest", "hair_crest.png", None, True, 0.56),
    "HairUndercut": ("CH_HairUndercut", "hair_undercut.png", None, True, 0.56),
    "HairUpdo": ("CH_HairUpdo", "hair_updo.png", None, True, 0.56),
    "HairWavyBob": ("CH_HairWavyBob", "hair_wavy_bob.png", None, True, 0.56),
    "HairBangsBob": ("CH_HairBangsBob", "hair_bangs_bob.png", None, True, 0.56),
    "HairBraidBun": ("CH_HairBraidBun", "hair_braid_bun.png", None, True, 0.56),
    "HairHazel": ("CH_HairHazel", "hair_hazel.png", None, True, 0.56),
    "BeardScruffy": ("CH_BeardScruffy", "beard_scruffy.png", None, True, 0.82),
    "BeardFull": ("CH_BeardFull", "beard_full.png", None, True, 0.82),
}
UNDERWEAR_TOP_COLOR = (0.82, 0.81, 0.77, 1.0)
UNDERWEAR_BOTTOM_COLOR = (0.12, 0.14, 0.19, 1.0)

# ---------------------------------------------------------------------------
#  MPFB (extensió de Blender)
# ---------------------------------------------------------------------------
_MPFB = {}


def init_mpfb():
    if _MPFB:
        return _MPFB
    try:
        addon = bpy.context.preferences.addons.get("bl_ext.user_default.mpfb")
        if addon is None:
            bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
            addon = bpy.context.preferences.addons.get("bl_ext.user_default.mpfb")
        prefs = addon.preferences
        prefs.mpfb_second_root = MH_ASSETS
        prefs.mh_user_data = MH_ASSETS
    except Exception as exc:
        print("MPFB prefs warning:", exc)
    mods = {}
    for mod in list(sys.modules.keys()):
        if "mpfb.services." in mod or "mpfb.entities." in mod:
            mods[mod] = sys.modules[mod]
    def svc(suffix, key):
        for name in list(sys.modules.keys()):
            if name.endswith("mpfb.services." + suffix) or name.endswith("mpfb.entities." + suffix):
                obj = getattr(importlib.import_module(name), key, None)
                if obj is not None:
                    return obj
        raise RuntimeError("No s'ha trobat el mòdul MPFB " + suffix)
    loc = svc("locationservice", "LocationService")
    loc.update_second_root()
    loc.update_mh_data()
    _MPFB["HumanService"] = svc("humanservice", "HumanService")
    _MPFB["AssetService"] = svc("assetservice", "AssetService")
    _MPFB["TargetService"] = svc("targetservice", "TargetService")
    _MPFB["HumanObjectProperties"] = svc("objectproperties", "HumanObjectProperties")
    _MPFB["ExportService"] = svc("exportservice", "ExportService")
    return _MPFB


def purge_scene():
    if bpy.context.object and bpy.context.object.mode != "OBJECT":
        try:
            bpy.ops.object.mode_set(mode="OBJECT")
        except Exception:
            pass
    for obj in list(bpy.data.objects):
        try:
            bpy.data.objects.remove(obj, do_unlink=True)
        except Exception:
            pass
    for coll in (bpy.data.meshes, bpy.data.armatures, bpy.data.materials, bpy.data.images,
                 bpy.data.actions, bpy.data.node_groups, bpy.data.curves):
        for block in list(coll):
            try:
                if block.users == 0 or coll in (bpy.data.actions, bpy.data.materials, bpy.data.images):
                    coll.remove(block)
            except Exception:
                pass


def select_only(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def find_asset(subdir, filename):
    mp = init_mpfb()
    path = mp["AssetService"].find_asset_absolute_path(filename, asset_subdir=subdir)
    if path is None:
        raise RuntimeError("Falta l'asset MakeHuman %s/%s dins %s" % (subdir, filename, MH_ASSETS))
    return path


def create_human(gender):
    mp = init_mpfb()
    base = mp["HumanService"].create_human()
    props = mp["HumanObjectProperties"]
    def setp(key, value):
        try:
            props.set_value(key, float(value), entity_reference=base)
        except Exception as exc:
            print("prop warning", key, exc)
    setp("african", 0.0)
    setp("asian", 0.0)
    setp("caucasian", 1.0)
    setp("gender", 1.0 if gender == "male" else 0.0)
    if gender == "male":
        setp("age", 0.57)
        setp("height", 0.53)
        setp("weight", 0.52)
        setp("muscle", 0.62)
        setp("proportions", 0.50)
    else:
        setp("age", 0.50)
        setp("height", 0.49)
        setp("weight", 0.46)
        setp("muscle", 0.40)
        setp("proportions", 0.50)
    mp["TargetService"].reapply_macro_details(base)
    apply_model_targets(base, MALE_TARGETS if gender == "male" else FEMALE_TARGETS)
    rig = mp["HumanService"].add_builtin_rig(base, "game_engine")
    return base, rig


def apply_model_targets(base, specs):
    """Aplica targets de modelatge MakeHuman (silueta i trets facials)."""
    mp = init_mpfb()
    ts = mp["TargetService"]
    applied = 0
    for name, weight in specs:
        try:
            path = ts.target_full_path(name)
        except Exception as exc:
            print("  target lookup warning", name, exc)
            path = None
        if not path or not os.path.exists(path):
            print("  target missing", name, path)
            continue
        try:
            ts.load_target(base, path, weight=weight)
            applied += 1
        except Exception as exc:
            print("  target warning", name, exc)
    print("  targets applied", applied, "of", len(specs))


def add_mhclo(base, subdir, filename, asset_type):
    mp = init_mpfb()
    path = find_asset(subdir, filename)
    return mp["HumanService"].add_mhclo_asset(
        path, base, asset_type=asset_type, material_type="GAMEENGINE"
    )


# ---------------------------------------------------------------------------
#  Materials PBR personalitzats (Principled BSDF -> glTF)
# ---------------------------------------------------------------------------
def _load_image(path, non_color=False):
    img = bpy.data.images.load(path, check_existing=True)
    if non_color:
        try:
            img.colorspace_settings.name = "Non-Color"
        except Exception:
            pass
    return img


def make_texture_material(name, diff_file, normal_file=None, alpha=False,
                          color=(1.0, 1.0, 1.0), roughness=0.7, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (color[0], color[1], color[2], 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    if diff_file:
        dpath = os.path.join(TEX_DIR, diff_file)
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = _load_image(dpath, non_color=False)
        tex.interpolation = "Linear"
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
        if alpha:
            nt.links.new(tex.outputs["Alpha"], bsdf.inputs["Alpha"])
            try:
                mat.blend_method = "CLIP"
            except Exception:
                pass
            try:
                mat.shadow_method = "CLIP"
            except Exception:
                pass
    if normal_file:
        npath = os.path.join(TEX_DIR, normal_file)
        ntex = nt.nodes.new("ShaderNodeTexImage")
        ntex.image = _load_image(npath, non_color=True)
        ntex.interpolation = "Linear"
        nmap = nt.nodes.new("ShaderNodeNormalMap")
        nmap.inputs["Strength"].default_value = 1.0
        nt.links.new(ntex.outputs["Color"], nmap.inputs["Color"])
        nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


def make_plain_material(name, color, roughness=0.85):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = color
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = 0.0
    return mat


def assign_material(obj, mat):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for p in obj.data.polygons:
        p.material_index = 0
        p.use_smooth = True


def bvh_from_mesh(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bvh = BVHTree.FromBMesh(bm)
    bm.free()
    return bvh


## Empeny cap enfora els vèrtexs d'una peça que quedin a menys de `offset`
## de la superfície del cos (segons la normal del cos). Així evitem que la pell
## travessi la roba o els cabells independentment de les normals de la peça.
def push_mesh_outside(obj, bvh, offset):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.ensure_lookup_table()
    pushed = 0
    for v in bm.verts:
        loc, nrm, _idx, _dist = bvh.find_nearest(v.co)
        if loc is None:
            continue
        signed = (v.co - loc).dot(nrm)
        if signed < offset:
            v.co = loc + nrm * offset
            pushed += 1
    bm.normal_update()
    bm.to_mesh(obj.data)
    bm.free()
    return pushed


def push_mesh_outside_keep_layers(obj, bvh, offset):
    """Com `push_mesh_outside`, però desplaça tota la peça el mateix delta:
    així les capes internes (camisa i corbata d'un vestit) conserven la
    separació respecte de la jaqueta en lloc de col·lapsar-se al mateix pla."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.ensure_lookup_table()
    info = []
    min_signed = 1e9
    for v in bm.verts:
        loc, nrm, _idx, _dist = bvh.find_nearest(v.co)
        if loc is None:
            info.append(None)
            continue
        signed = (v.co - loc).dot(nrm)
        info.append((loc.copy(), nrm.copy(), signed))
        if signed < min_signed:
            min_signed = signed
    delta = max(0.0, offset - min_signed) if min_signed < 1e8 else 0.0
    moved = 0
    if delta > 0.0:
        for v, rec in zip(bm.verts, info):
            if rec is None:
                continue
            loc, nrm, signed = rec
            v.co = loc + nrm * (signed + delta)
            moved += 1
    bm.normal_update()
    bm.to_mesh(obj.data)
    bm.free()
    return moved


def decimate_mesh(obj, ratio):
    select_only(obj)
    mod = obj.modifiers.new("Decimate", "DECIMATE")
    mod.decimate_type = "COLLAPSE"
    mod.ratio = max(0.1, min(1.0, ratio))
    try:
        bpy.ops.object.modifier_apply(modifier=mod.name)
    except Exception as exc:
        print("decimate warning", obj.name, exc)
        try:
            obj.modifiers.remove(mod)
        except Exception:
            pass


def coverage_path(gender):
    return os.path.join(COVERAGE_DIR, "fib_char_coverage_%s.json" % gender)


## Marca quins vèrtexs del cos queden coberts per una o més peces (rajos cap
## enfora des de la pell fins a la roba). Aquests vèrtexs es col·lapsaran cap
## endins amb una shape key perquè la pell no traspassi mai la roba en animar-se.
def compute_garment_coverage(base, garments):
    if not isinstance(garments, (list, tuple)):
        garments = [garments]
    gbvhs = [bvh_from_mesh(g) for g in garments if g is not None]
    bm = bmesh.new()
    bm.from_mesh(base.data)
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    bm.normal_update()
    covered = []
    for v in bm.verts:
        n = v.normal.copy()
        origin = v.co + n * 0.0015
        hit_any = False
        for gbvh in gbvhs:
            hit = gbvh.ray_cast(origin, n, 0.12)
            if hit[0] is None:
                continue
            # Només compte si el raig travessa la roba de dins cap enfora
            # (normal de la roba alineada amb la del cos); evita que la
            # barbeta o el coll marquin roba llunyana en baixar el raig.
            hnr = hit[1]
            if hnr is not None and hnr.dot(n) > 0.12:
                hit_any = True
                break
        if hit_any:
            covered.append(v.index)
    bm.free()
    return covered


def save_coverage(gender, key, covered):
    p = coverage_path(gender)
    data = {}
    if os.path.exists(p):
        try:
            data = json.load(open(p, "r", encoding="utf-8"))
        except Exception:
            data = {}
    data[key] = covered
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, "w", encoding="utf-8") as f:
        json.dump(data, f)


# ---------------------------------------------------------------------------
#  Neteja de modificadors, helpers i shape keys
# ---------------------------------------------------------------------------
def apply_non_armature_modifiers(obj, allow_subsurf=True, subsurf_level=1):
    select_only(obj)
    for mod in list(obj.modifiers):
        if mod.type == "ARMATURE":
            continue
        if mod.type == "MASK":
            obj.modifiers.remove(mod)
            continue
        if mod.type == "SUBSURF":
            if not allow_subsurf:
                obj.modifiers.remove(mod)
                continue
            mod.levels = subsurf_level
            mod.render_levels = subsurf_level
        try:
            bpy.ops.object.modifier_apply(modifier=mod.name)
        except Exception as exc:
            print("modifier apply warning", obj.name, mod.name, exc)
            try:
                obj.modifiers.remove(mod)
            except Exception:
                pass
    if obj.data.shape_keys:
        try:
            select_only(obj)
            bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
        except Exception as exc:
            print("shapekey remove warning", obj.name, exc)


def cleanup_body(base, keep_delete_prefix="Delete.shoes"):
    mp = init_mpfb()
    # Les màscares `Delete.*` de MakeHuman amaguen el cos sota una peça. Per a
    # la roba modular NO les volem (cal poder treure la roba i recuperar el cos
    # sencer); només conservem la de les sabates, que són part fixa de la base.
    for mod in list(base.modifiers):
        if mod.type == "MASK":
            vg = mod.vertex_group or ""
            is_delete = mod.name.startswith("Delete") or vg.startswith("Delete")
            if is_delete and not (vg.startswith(keep_delete_prefix) or mod.name.startswith(keep_delete_prefix)):
                base.modifiers.remove(mod)
    select_only(base)
    mp["ExportService"].bake_modifiers_remove_helpers(
        base, bake_masks=True, bake_subdiv=False, remove_helpers=True, also_proxy=False
    )
    select_only(base)
    if base.data.shape_keys:
        try:
            bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
        except Exception as exc:
            print("body shapekey warning", exc)
    for mod in list(base.modifiers):
        if mod.type == "ARMATURE":
            continue
        if mod.type == "MASK":
            base.modifiers.remove(mod)
        else:
            try:
                bpy.ops.object.modifier_apply(modifier=mod.name)
            except Exception as exc:
                print("body modifier warning", mod.name, exc)


# ---------------------------------------------------------------------------
#  Roba interior generada sobre el cos (samarreta de tirants + calçotets)
# ---------------------------------------------------------------------------
def build_underwear(base, rig):
    arm_prefixes = ("upperarm_", "lowerarm_", "hand_", "index_", "middle_",
                    "pinky_", "ring_", "thumb_")
    arm_groups = {g.index for g in base.vertex_groups if g.name.startswith(arm_prefixes)}
    bvh = bvh_from_mesh(base)
    # Referències anatòmiques de l'esquelet (les mides varien segons gènere/edat)
    head_head = rig.data.bones["head"].head_local
    neck_head = rig.data.bones["neck_01"].head_local
    pelvis = rig.data.bones["pelvis"]
    thigh = rig.data.bones["thigh_l"]
    s = head_head.z / 1.638
    neck_z = neck_head.z
    waist_z = pelvis.tail_local.z
    hip_z = thigh.head_local.z
    top_min = waist_z - 0.045 * s
    top_max = neck_z - 0.045 * s
    bottom_max = waist_z - 0.028 * s
    bottom_min = hip_z - 0.182 * s
    neck_center_y = neck_head.y - 0.005 * s

    def make_shell(name, mode):
        obj = base.copy()
        obj.data = base.data.copy()
        obj.name = name
        obj.data.name = name
        bpy.context.scene.collection.objects.link(obj)
        obj.parent = rig
        for mod in list(obj.modifiers):
            if mod.type != "ARMATURE":
                obj.modifiers.remove(mod)
        select_only(obj)
        sub = obj.modifiers.new("Subdiv", "SUBSURF")
        sub.levels = 1
        sub.render_levels = 1
        bpy.ops.object.modifier_apply(modifier=sub.name)

        bm = bmesh.new()
        bm.from_mesh(obj.data)
        dl = bm.verts.layers.deform.verify()

        def arm_w(v):
            w = 0.0
            d = v[dl]
            for gi in arm_groups:
                if gi in d:
                    w += d[gi]
            return w

        def keep_face(f):
            c = f.calc_center_median()
            aw = sum(arm_w(v) for v in f.verts) / max(1, len(f.verts))
            if mode == "top":
                if not (top_min <= c.z <= top_max):
                    return False
                if abs(c.x) > 0.225 * s or aw > 0.32:
                    return False
                if c.z > neck_z - 0.12 * s:
                    r = math.sqrt(c.x * c.x + ((c.y - neck_center_y) / 1.15) ** 2)
                    if r < 0.062 * s:
                        return False
                return True
            else:
                if not (bottom_min <= c.z <= bottom_max):
                    return False
                if c.z > waist_z - 0.05 * s and aw > 0.05:
                    return False
                return True

        del_faces = [f for f in bm.faces if not keep_face(f)]
        bmesh.ops.delete(bm, geom=del_faces, context="FACES")
        loose = [v for v in bm.verts if not v.link_faces]
        if loose:
            bmesh.ops.delete(bm, geom=loose, context="VERTS")
        boundary = [v for v in bm.verts if v.is_boundary]
        for _ in range(26):
            new_pos = {}
            for v in boundary:
                nb = [e.other_vert(v) for e in v.link_edges if e.is_boundary]
                if len(nb) >= 2:
                    avg = sum((x.co for x in nb), Vector((0, 0, 0))) / len(nb)
                    new_pos[v] = v.co.lerp(avg, 0.55)
            for v, p in new_pos.items():
                v.co = p
        offset = (0.0032 if mode == "top" else 0.0028) * max(0.75, min(1.15, s))
        for v in bm.verts:
            loc, nrm, _idx, _dist = bvh.find_nearest(v.co)
            if loc is not None:
                v.co = loc + nrm * offset
        bm.normal_update()
        bm.to_mesh(obj.data)
        bm.free()
        sol = obj.modifiers.new("Solidify", "SOLIDIFY")
        sol.thickness = 0.0028 * max(0.75, min(1.15, s))
        sol.offset = -1.0
        select_only(obj)
        bpy.ops.object.modifier_apply(modifier=sol.name)
        for p in obj.data.polygons:
            p.use_smooth = True
        return obj

    top = make_shell("UnderwearTop", "top")
    bottom = make_shell("UnderwearBottom", "bottom")
    return top, bottom


# ---------------------------------------------------------------------------
#  Animacions Idle i Walk (rig game_engine de MPFB)
# ---------------------------------------------------------------------------
# Les poses es calculen amb quaternions en l'espai de l'armadura i es passen
# a l'espai local de cada os. Els angles dels braços són diferents per gènere
# perquè la fesomia de MakeHuman també ho és: les dones tenen els malucs amples
# i les espatlles estretes, i els homes al revés. Amb aquests valors les mans
# pengen relaxades al costat de les cuixes, separades del cos i de la roba
# (fins i tot de la jaqueta amb caputxa i de l'abric llarg), i els colzes
# queden fluixos. Cal mantenir aquest marge perquè cap mà ni braç no traspassi
# el cos, els pantalons o les jaquetes.
IDLE_ARM_POSE = {
    "female": {"arm_down": 0.34, "fore_lat": 0.06, "elbow": 0.35, "arm_fwd": 0.02},
    "male": {"arm_down": 0.50, "fore_lat": 0.04, "elbow": 0.44, "arm_fwd": 0.05},
}
WALK_ARM_POSE = {
    "female": {"arm_down": 0.28, "fore_lat": 0.02, "elbow": 0.35, "arm_fwd": 0.03},
    "male": {"arm_down": 0.46, "fore_lat": 0.02, "elbow": 0.44, "arm_fwd": 0.06},
}
WALK_LEG_SWING = 0.50
WALK_ARM_SWING = 0.34
WALK_ELBOW_MOD = 0.10
# Relaxació natural dels dits: la malla MakeHuman porta els dits oberts i
# rectes; un plegat suau dels artells evita l'aspecte de titella. L'eix de
# plegat s'ha calculat sobre la pose de repòs (A-pose) de cada mà.
FINGER_CURL = (0.22, 0.30, 0.20)
FINGER_CURL_SCALE = {"index": 0.92, "middle": 1.0, "ring": 1.06, "pinky": 1.14}
THUMB_CURL = (0.10, 0.16, 0.12)
FINGER_CURL_AXIS = {
    "l": Vector((0.41, 0.65, -0.65)).normalized(),
    "r": Vector((0.41, -0.65, 0.65)).normalized(),
}


def _rotx(a):
    return Quaternion((1, 0, 0), a)


def _roty(a):
    return Quaternion((0, 1, 0), a)


def _rotz(a):
    return Quaternion((0, 0, 1), a)


def _set_bone_rot(pb, q_arm):
    pb.rotation_mode = "QUATERNION"
    qr = pb.bone.matrix_local.to_quaternion()
    pb.rotation_quaternion = qr.inverted() @ q_arm @ qr


def _set_bone_loc(pb, v_arm):
    qr = pb.bone.matrix_local.to_quaternion()
    pb.location = qr.inverted() @ Vector(v_arm)


def _reset_pose(rig):
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)


def _curl_fingers(pb, side, strength=1.0):
    axis = FINGER_CURL_AXIS[side]
    for name, scale in FINGER_CURL_SCALE.items():
        for joint, angle in enumerate(FINGER_CURL, start=1):
            bn = "%s_%02d_%s" % (name, joint, side)
            if bn in pb:
                _set_bone_rot(pb[bn], Quaternion(axis, angle * scale * strength))
    for joint, angle in enumerate(THUMB_CURL, start=1):
        bn = "thumb_%02d_%s" % (joint, side)
        if bn in pb:
            _set_bone_rot(pb[bn], Quaternion(axis, angle * strength))


def _pose_walk(rig, ph, gender):
    _reset_pose(rig)
    pb = rig.pose.bones
    p = WALK_ARM_POSE[gender]
    s = math.sin(ph)
    c = math.cos(ph)
    # Cames: el pas alterna deixa una cama endavant i l'altra enrere, amb el
    # genoll de la cama que passa doblegat.
    th_l = -WALK_LEG_SWING * s
    th_r = WALK_LEG_SWING * s
    kn_l = 0.10 + 0.72 * max(0.0, c) ** 1.3
    kn_r = 0.10 + 0.72 * max(0.0, -c) ** 1.3
    _set_bone_rot(pb["thigh_l"], _rotx(th_l) @ _roty(-0.03))
    _set_bone_rot(pb["thigh_r"], _rotx(th_r) @ _roty(0.03))
    _set_bone_rot(pb["calf_l"], _rotx(kn_l))
    _set_bone_rot(pb["calf_r"], _rotx(kn_r))
    _set_bone_rot(pb["foot_l"], _rotx(-th_l * 0.55 - kn_l * 0.35))
    _set_bone_rot(pb["foot_r"], _rotx(-th_r * 0.55 - kn_r * 0.35))
    # Maluc, columna i cap amb una contra-rotació suau.
    yaw = -0.09 * s
    _set_bone_rot(pb["pelvis"], _rotz(yaw) @ _rotx(0.025))
    _set_bone_rot(pb["spine_01"], _rotz(-yaw * 0.5) @ _rotx(0.025))
    _set_bone_rot(pb["spine_02"], _rotz(-yaw * 0.6) @ _rotx(0.02))
    _set_bone_rot(pb["spine_03"], _rotz(-yaw * 0.5))
    _set_bone_rot(pb["neck_01"], _rotz(yaw * 0.4) @ _rotx(-0.02))
    _set_bone_rot(pb["head"], _rotz(yaw * 0.4) @ _rotx(-0.025))
    # Braços: balanceig oposat a les cames, amb el colze una mica més plegat
    # quan el braç va endavant. L'obertura lateral evita que les mans passin
    # per dins dels malucs o de la roba en qualsevol fase del cicle.
    _set_bone_rot(pb["clavicle_l"], _roty(-0.02) @ _rotx(-0.015 * s))
    _set_bone_rot(pb["clavicle_r"], _roty(0.02) @ _rotx(0.015 * s))
    _set_bone_rot(pb["upperarm_l"], _rotx(p["arm_fwd"] + WALK_ARM_SWING * s) @ _roty(p["arm_down"]))
    _set_bone_rot(pb["upperarm_r"], _rotx(p["arm_fwd"] - WALK_ARM_SWING * s) @ _roty(-p["arm_down"]))
    _set_bone_rot(pb["lowerarm_l"], _roty(p["fore_lat"]) @ _rotx(p["elbow"] - WALK_ELBOW_MOD * max(0.0, -s)))
    _set_bone_rot(pb["lowerarm_r"], _roty(-p["fore_lat"]) @ _rotx(p["elbow"] - WALK_ELBOW_MOD * max(0.0, s)))
    _set_bone_rot(pb["hand_l"], _rotx(0.02) @ _roty(-0.10))
    _set_bone_rot(pb["hand_r"], _rotx(0.02) @ _roty(0.10))
    _curl_fingers(pb, "l", 1.0)
    _curl_fingers(pb, "r", 1.05)
    bob = -0.018 * abs(c) + 0.004
    side = 0.012 * s
    _set_bone_loc(pb["pelvis"], (side, 0.0, bob))


def _pose_idle(rig, ph, gender):
    _reset_pose(rig)
    pb = rig.pose.bones
    p = IDLE_ARM_POSE[gender]
    s = math.sin(ph)
    s2 = math.sin(2.0 * ph + 0.6)
    # Part inferior estàtica: lleuger contrapposto amb el pes a l'esquerra i
    # el genoll dret relaxat. Els peus queden clavats a terra i no llisquen.
    _set_bone_loc(pb["pelvis"], (0.008, 0.0, -0.004))
    _set_bone_rot(pb["pelvis"], _rotz(0.03) @ _roty(-0.018) @ _rotx(0.015))
    _set_bone_rot(pb["thigh_l"], _roty(0.012) @ _rotx(0.015))
    _set_bone_rot(pb["thigh_r"], _roty(0.016) @ _rotx(-0.045))
    _set_bone_rot(pb["calf_l"], _rotx(0.01))
    _set_bone_rot(pb["calf_r"], _rotx(0.10))
    _set_bone_rot(pb["foot_l"], _roty(-0.012) @ _rotx(-0.025))
    _set_bone_rot(pb["foot_r"], _roty(-0.016) @ _rotx(-0.055))
    # Part superior: respiració i balanceig molt subtils (bucle de 3 s).
    _set_bone_rot(pb["spine_01"], _rotz(-0.012 * s) @ _roty(0.010) @ _rotx(0.012 + 0.004 * s))
    _set_bone_rot(pb["spine_02"], _rotz(-0.010 * s) @ _roty(0.008 + 0.006 * s) @ _rotx(0.006 + 0.007 * s))
    _set_bone_rot(pb["spine_03"], _rotz(-0.008 * s) @ _roty(0.004 + 0.004 * s) @ _rotx(-0.006 + 0.006 * s))
    _set_bone_rot(pb["neck_01"], _rotz(0.020 * s) @ _roty(-0.006 * s) @ _rotx(-0.010 * s))
    _set_bone_rot(pb["head"], _rotz(0.03 * s + 0.025) @ _roty(0.014 + 0.010 * s2) @ _rotx(-0.022 - 0.010 * s))
    # Braços relaxats, una mica separats del cos i amb els colzes fluixos.
    _set_bone_rot(pb["clavicle_l"], _roty(-0.025) @ _rotx(-0.008 * s))
    _set_bone_rot(pb["clavicle_r"], _roty(0.025) @ _rotx(0.008 * s))
    _set_bone_rot(pb["upperarm_l"], _rotx(p["arm_fwd"] + 0.012 * s) @ _roty(p["arm_down"] + 0.015 + 0.010 * s))
    _set_bone_rot(pb["upperarm_r"], _rotx(p["arm_fwd"] - 0.012 * s) @ _roty(-(p["arm_down"] + 0.015 - 0.010 * s)))
    _set_bone_rot(pb["lowerarm_l"], _roty(p["fore_lat"] + 0.008 * s) @ _rotx(p["elbow"] + 0.025 * s))
    _set_bone_rot(pb["lowerarm_r"], _roty(-(p["fore_lat"] + 0.008 * s)) @ _rotx(p["elbow"] + 0.060 + 0.025 * s))
    _set_bone_rot(pb["hand_l"], _rotx(0.02) @ _roty(-0.10))
    _set_bone_rot(pb["hand_r"], _rotx(0.02) @ _roty(0.10))
    _curl_fingers(pb, "l", 1.0)
    _curl_fingers(pb, "r", 1.05)


def create_action(rig, name, frames, pose_fn, period, gender):
    if rig.animation_data is None:
        rig.animation_data_create()
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    bones = [pb for pb in rig.pose.bones]
    for fr in frames:
        ph = 2.0 * math.pi * (fr - 1) / float(period)
        pose_fn(rig, ph, gender)
        for pb in bones:
            pb.keyframe_insert("rotation_quaternion", frame=fr)
        rig.pose.bones["pelvis"].keyframe_insert("location", frame=fr)
    return act


def add_animations(rig, gender):
    scene = bpy.context.scene
    scene.render.fps = 30
    create_action(rig, "Walk", list(range(1, 32, 2)), _pose_walk, 30, gender)
    # Clau cada 3 fotogrames i última clau al 91 (= frame 1) perquè el bucle de
    # 3 s tanqui exacte.
    create_action(rig, "Idle", list(range(1, 92, 3)), _pose_idle, 90, gender)
    rig.animation_data.action = bpy.data.actions["Idle"]
    scene.frame_start = 1
    scene.frame_end = 91
    scene.frame_set(1)
# ---------------------------------------------------------------------------
#  Exportació
# ---------------------------------------------------------------------------
def export_glb(path, animations=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    kwargs = dict(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_yup=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_animations=animations,
        export_skins=True,
        export_def_bones=False,
        export_optimize_animation_size=False,
    )
    if animations:
        kwargs["export_animation_mode"] = "ACTIONS"
        kwargs["export_nla_strips"] = False
    try:
        bpy.ops.export_scene.gltf(**kwargs)
    except TypeError as exc:
        print("export kwargs retry:", exc)
        for k in ("export_animation_mode", "export_nla_strips", "export_optimize_animation_size", "export_def_bones"):
            kwargs.pop(k, None)
        bpy.ops.export_scene.gltf(**kwargs)
    print("EXPORTED", path, os.path.getsize(path) // 1024, "KB")


# ---------------------------------------------------------------------------
#  Construcció de la base (cos + roba interior + cap + pentinats + sabates)
# ---------------------------------------------------------------------------
def shrink_hair_for_military(obj):
    """Retalla el cabell curt01 cap al crani per obtenir un tall militar."""
    verts = obj.data.vertices
    if not len(verts):
        return
    xs = [v.co.x for v in verts]
    ys = [v.co.y for v in verts]
    zs = [v.co.z for v in verts]
    cx = (min(xs) + max(xs)) * 0.5
    cy = (min(ys) + max(ys)) * 0.5
    cz = (min(zs) + max(zs)) * 0.5
    for v in verts:
        v.co.x = cx + (v.co.x - cx) * 0.82
        v.co.y = cy + (v.co.y - cy) * 0.84
        v.co.z = cz + (v.co.z - cz) * 0.93
    obj.data.update()


def build_base(gender):
    purge_scene()
    mp = init_mpfb()
    base, rig = create_human(gender)
    rig.name = "Armature"
    rig.data.name = "Armature"

    eyes = add_mhclo(base, "eyes", "low-poly.mhclo", "Eyes")
    brows = add_mhclo(base, "eyebrows", "eyebrow001.mhclo", "Eyebrows")
    lashes = add_mhclo(base, "eyelashes", "eyelashes01.mhclo", "Eyelashes")
    hairs = []
    for role, fname, _smooth in HAIR_ASSETS:
        obj = add_mhclo(base, "hair", fname, "Hair")
        hairs.append((role, obj))
    beards = []
    if gender == "male":
        # Les barbes són "roba" per a MPFB2; només existeixen al cos masculí.
        beards.append(("BeardScruffy", add_mhclo(base, "clothes", "wdg_scruffy_beard.mhclo", "Clothes")))
        beards.append(("BeardFull", add_mhclo(base, "clothes", "grinsegold_beard_sigmund_wip.mhclo", "Clothes")))
    shoes = add_mhclo(base, "clothes", "shoes03.mhclo", "Clothes")

    cleanup_body(base)
    base_bvh = bvh_from_mesh(base)
    ut, ub = build_underwear(base, rig)
    # Les altres malles: suavitzem la roba, els cabells i les sabates; ulls,
    # celles, pestanyes i barbes conserven la seua densitat original.
    others = [
        ("Shoes", shoes, True),
        ("Eyes", eyes, False),
        ("Eyebrows", brows, False),
        ("Eyelashes", lashes, False),
    ]
    hair_smooth = {role: smooth for role, _fname, smooth in HAIR_ASSETS}
    for role, obj in hairs:
        others.append((role, obj, bool(hair_smooth.get(role, True))))
    for role, obj in beards:
        others.append((role, obj, False))
    mesh_map = {"Body": base, "UnderwearTop": ut, "UnderwearBottom": ub}
    for role, obj, smooth in others:
        if obj is None:
            print("WARN missing asset object", role)
            continue
        apply_non_armature_modifiers(obj, allow_subsurf=smooth, subsurf_level=1)
        if role in HAIR_DECIMATE:
            decimate_mesh(obj, float(HAIR_DECIMATE[role]))
        if role == "HairMilitary":
            shrink_hair_for_military(obj)
            pushed = push_mesh_outside(obj, base_bvh, 0.0050)
            print("  hair pushed", role, pushed)
        elif role.startswith("Hair"):
            # Allunya els cabells de la pell (sense superar el crani) perquè
            # les targetes de cabell no quedin dins del cap.
            pushed = push_mesh_outside(obj, base_bvh, 0.0080)
            print("  hair pushed", role, pushed)
        obj.name = role
        obj.data.name = role
        mesh_map[role] = obj
    base.name = "Body"
    base.data.name = "Body"

    # Materials
    for role, obj in mesh_map.items():
        if role not in BASE_MATERIALS or obj is None:
            continue
        mname, diff, nrm, alpha, rough = BASE_MATERIALS[role]
        mat = make_texture_material(mname, diff, nrm, alpha=alpha, roughness=rough)
        assign_material(obj, mat)
    assign_material(mesh_map["UnderwearTop"], make_plain_material("CH_UnderwearTop", UNDERWEAR_TOP_COLOR))
    assign_material(mesh_map["UnderwearBottom"], make_plain_material("CH_UnderwearBottom", UNDERWEAR_BOTTOM_COLOR))

    # Shape keys "Hide_<garment>" per amagar la pell sota la roba activa.
    cp = coverage_path(gender)
    coverage = {}
    if os.path.exists(cp):
        try:
            coverage = json.load(open(cp, "r", encoding="utf-8"))
        except Exception as exc:
            print("coverage warning", exc)
    if coverage:
        bm_basis = bmesh.new()
        bm_basis.from_mesh(base.data)
        bm_basis.verts.ensure_lookup_table()
        bm_basis.normal_update()
        basis_co = [v.co.copy() for v in bm_basis.verts]
        basis_nrm = [v.normal.copy() for v in bm_basis.verts]
        bm_basis.free()
        base.shape_key_add(name="Basis", from_mix=False)
        for key in GARMENTS:
            if key not in coverage:
                continue
            sk = base.shape_key_add(name="Hide_" + key, from_mix=True)
            for vi in coverage[key]:
                if 0 <= int(vi) < len(basis_co):
                    sk.data[int(vi)].co = basis_co[int(vi)] - basis_nrm[int(vi)] * BODY_HIDE_INSET
            sk.value = 0.0
        print("  coverage shape keys", sorted(k for k in coverage if k in GARMENTS),
              [len(coverage[k]) for k in sorted(k for k in coverage if k in GARMENTS)])
    add_animations(rig, gender)
    path = os.path.join(OUT_DIR, "base_%s.glb" % gender)
    export_glb(path, animations=True)
    return path


# ---------------------------------------------------------------------------
#  Retocs de forma de la roba (forats, estrips, vores esquinçades, curts)
# ---------------------------------------------------------------------------
def _seed_noise(x, seed):
    """Soroll determinista i suau per a vores irregulars (0..1)."""
    a = math.sin(x * 41.3 + seed * 1.731) * 0.60
    b = math.sin(x * 97.1 + seed * 0.913) * 0.40
    return 0.5 + 0.5 * (a + b)


def _delete_faces(bm, condition):
    faces = [f for f in bm.faces if condition(f.calc_center_median())]
    if faces:
        bmesh.ops.delete(bm, geom=faces, context="FACES")
    loose = [v for v in bm.verts if not v.link_faces]
    if loose:
        bmesh.ops.delete(bm, geom=loose, context="VERTS")
    return len(faces)


def _smooth_cut_boundary(bm, cut_z, tol, iters=8):
    boundary = [v for v in bm.verts if v.is_boundary and abs(v.co.z - cut_z) < tol]
    if not boundary:
        return
    bset = set(boundary)
    for _ in range(iters):
        new_pos = {}
        for v in boundary:
            nbs = [e.other_vert(v) for e in v.link_edges
                   if e.is_boundary and e.other_vert(v) in bset]
            if len(nbs) >= 2:
                avg = sum((n.co for n in nbs), Vector((0, 0, 0))) / len(nbs)
                new_pos[v] = v.co.lerp(avg, 0.55)
        for v, p in new_pos.items():
            v.co = p
    for v in boundary:
        v.co.z = cut_z


def _subdivide_faces(bm, predicate, cuts=1):
    """Subdivideix només les cares d'una zona (per estrips amb vores fines
    sense multiplicar els polígons de tota la peça)."""
    faces = [f for f in bm.faces if predicate(f.calc_center_median())]
    if not faces:
        return
    edges = set()
    for f in faces:
        for e in f.edges:
            edges.add(e)
    bmesh.ops.subdivide_edges(bm, edges=list(edges), cuts=cuts, use_grid_fill=True)
    bm.faces.ensure_lookup_table()
    bm.verts.ensure_lookup_table()


def _smooth_boundary_loops(bm, iters=7, factor=0.45):
    """Arrodoneix totes les vores obertes (forats, estrips i faldons)."""
    boundary = [v for v in bm.verts if v.is_boundary]
    if not boundary:
        return
    for _ in range(iters):
        new_pos = {}
        for v in boundary:
            nbs = [e.other_vert(v) for e in v.link_edges if e.is_boundary]
            if len(nbs) >= 2:
                avg = sum((n.co for n in nbs), Vector((0, 0, 0))) / len(nbs)
                new_pos[v] = v.co.lerp(avg, factor)
            elif len(nbs) == 1:
                new_pos[v] = v.co.lerp(nbs[0].co, factor * 0.35)
        for v, p in new_pos.items():
            v.co = p


def _front_sign(rig):
    foot = rig.data.bones["foot_l"]
    return -1.0 if foot.tail_local.y < foot.head_local.y else 1.0


def _add_holes(bm, count, rad_min, rad_max, seed, s, x_limit, top_margin, bottom_margin):
    """Forats ovalats i irregulars de mida i posició deterministes."""
    centers = [f.calc_center_median() for f in bm.faces]
    if not centers:
        return
    zs = [c.z for c in centers]
    zmin, zmax = min(zs), max(zs)
    candidates = [c for c in centers
                  if abs(c.x) <= x_limit * s
                  and zmin + bottom_margin * s <= c.z <= zmax - top_margin * s]
    rng = random.Random(seed)
    holes = []
    tries = 0
    while len(holes) < count and candidates and tries < count * 40:
        tries += 1
        c = rng.choice(candidates)
        if all((c - h[0]).length > (0.070 * s) for h in holes):
            holes.append((c.copy(), rng.uniform(rad_min, rad_max) * s))
    if not holes:
        return
    _subdivide_faces(bm, lambda c: any((c - p).length < r * 1.75 for p, r in holes))

    def cond(c):
        for p, r in holes:
            wob = 0.80 + 0.34 * _seed_noise(c.z * 70.0 + c.y * 31.0, seed)
            if (c - p).length < r * wob:
                return True
        return False

    _delete_faces(bm, cond)
    bm.faces.ensure_lookup_table()
    bm.verts.ensure_lookup_table()


def _tear_sleeve(bm, seed, s, keep_fraction=0.55):
    """Estrip la meitat inferior de la màniga d'un costat (màniga curta)."""
    xs = [v.co.x for v in bm.verts]
    if not xs:
        return
    extreme = min(xs) if abs(min(xs)) >= abs(max(xs)) else max(xs)
    side = -1.0 if extreme < 0.0 else 1.0
    abs_ext = abs(extreme)
    x_thr = abs_ext - 0.115 * s
    side_centers = [f.calc_center_median() for f in bm.faces
                    if f.calc_center_median().x * side > x_thr
                    and f.calc_center_median().z > 0.0]
    if not side_centers:
        return
    zs = [c.z for c in side_centers]
    zlo, zhi = min(zs), max(zs)
    span = max(zhi - zlo, 1e-4)
    _subdivide_faces(bm, lambda c: c.x * side > x_thr - 0.03 * s and c.z > 0.0)

    def cond(c):
        if c.x * side <= x_thr:
            return False
        t = (c.z - zlo) / span
        thr = keep_fraction + 0.18 * (_seed_noise(c.y * 55.0, seed) - 0.5)
        return t < thr

    _delete_faces(bm, cond)


def _ragged_hem(bm, seed, s, min_notch, max_notch, x_limit=0.22):
    """Vora inferior esfilagarsada en esborrar miques de la faldilla/cintura."""
    torso = [f.calc_center_median() for f in bm.faces
             if abs(f.calc_center_median().x) < x_limit * s]
    if not torso:
        return
    zmin = min(c.z for c in torso)
    _subdivide_faces(bm, lambda c: abs(c.x) < x_limit * s and c.z < zmin + max_notch * s * 1.8)

    def cond(c):
        if abs(c.x) >= x_limit * s:
            return False
        notch = min_notch + (max_notch - min_notch) * _seed_noise(c.x * 48.0, seed)
        return c.z < zmin + notch * s

    _delete_faces(bm, cond)


def _tear_jeans(bm, rig, s, seed):
    knee_l = rig.data.bones["calf_l"].head_local
    knee_r = rig.data.bones["calf_r"].head_local
    front = _front_sign(rig)
    # Estrips horitzontals i allargats (com texans trencats de veritat), no
    # forats rodons: diversos talls de mida diferent als genolls i la cuixa.
    rips = [
        (knee_l.x, knee_l.z + 0.045 * s, 0.072 * s, 0.022 * s),
        (knee_l.x - 0.018 * s, knee_l.z + 0.005 * s, 0.042 * s, 0.017 * s),
        (knee_r.x, knee_r.z + 0.030 * s, 0.062 * s, 0.020 * s),
        (knee_r.x + 0.014 * s, knee_r.z + 0.225 * s, 0.052 * s, 0.016 * s),
        (knee_l.x + 0.010 * s, knee_l.z + 0.175 * s, 0.032 * s, 0.013 * s),
    ]
    _subdivide_faces(bm, lambda c: c.y * front > 0.005 * s and any(
        ((c.x - xc) / (rx * 1.55)) ** 2 + ((c.z - zc) / (rz * 1.75)) ** 2 < 1.0
        for xc, zc, rx, rz in rips))

    def cond(c):
        if c.y * front < 0.010 * s:
            return False
        for xc, zc, rx, rz in rips:
            wob = 0.84 + 0.28 * _seed_noise(c.z * 65.0 + c.x * 27.0, seed)
            if ((c.x - xc) / rx) ** 2 + ((c.z - zc) / rz) ** 2 < wob:
                return True
        return False

    _delete_faces(bm, cond)


def apply_garment_shape(obj, key, spec, rig, gender):
    """Aplica forats/estrips, retalls o talls a la malla."""
    tear = spec.get("tear")
    shorts = bool(spec.get("shorts"))
    cut_lower = bool(spec.get("cut_lower"))
    if not tear and not shorts and not cut_lower:
        return
    s = rig.data.bones["head"].head_local.z / 1.638
    seed = sum(ord(c) * (i + 3) for i, c in enumerate(key)) + (0 if gender == "male" else 37)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.ensure_lookup_table()
    bm.faces.ensure_lookup_table()
    if shorts:
        knee_z = (rig.data.bones["calf_l"].head_local.z + rig.data.bones["calf_r"].head_local.z) * 0.5
        cut_z = knee_z + 0.040 * s
        removed = _delete_faces(bm, lambda c: c.z < cut_z)
        _smooth_cut_boundary(bm, cut_z, 0.09 * s)
        print("  shorts cut", key, gender, "removed", removed, "z", round(cut_z, 3))
    elif cut_lower:
        # Els vestits sencers (jaqueta + pantalons) es retallen a l'alçada del
        # maluc perquè la peça de dalt sigui només la jaqueta i es pugui
        # combinar amb qualsevol pantaló del catàleg.
        hip_z = rig.data.bones["thigh_l"].head_local.z
        cut_z = hip_z - 0.035 * s
        removed = _delete_faces(bm, lambda c: c.z < cut_z)
        _smooth_boundary_loops(bm, 4, 0.35)
        print("  lower cut", key, gender, "removed", removed, "z", round(cut_z, 3))
    elif tear == "tshirt":
        _add_holes(bm, 7, 0.012, 0.023, seed, s, 0.42, 0.14, 0.07)
        _tear_sleeve(bm, seed + 11, s, 0.55)
        _ragged_hem(bm, seed + 23, s, 0.008, 0.030)
        _smooth_boundary_loops(bm, 8, 0.45)
    elif tear == "shirt":
        _add_holes(bm, 6, 0.011, 0.022, seed, s, 0.42, 0.14, 0.10)
        _tear_sleeve(bm, seed + 13, s, 0.72)
        _ragged_hem(bm, seed + 29, s, 0.010, 0.046)
        _smooth_boundary_loops(bm, 8, 0.45)
    elif tear == "coat":
        _add_holes(bm, 4, 0.012, 0.022, seed, s, 0.44, 0.18, 0.16)
        _ragged_hem(bm, seed + 31, s, 0.018, 0.100, 0.26)
        _smooth_boundary_loops(bm, 9, 0.45)
    elif tear == "jeans":
        _tear_jeans(bm, rig, s, seed)
        _ragged_hem(bm, seed + 37, s, 0.008, 0.028, 0.24)
        _smooth_boundary_loops(bm, 8, 0.45)
    bm.normal_update()
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def garment_asset_for(gender, key):
    asset = GARMENTS[key]["asset"]
    if isinstance(asset, dict):
        return asset[gender]
    return asset


def garment_texture_key_for(gender, key):
    tex = GARMENTS[key].get("tex")
    if isinstance(tex, dict):
        return tex[gender]
    return key


## Comprimeix la part alta dels pantalons (cintura, passador, botons i plecs)
## perquè no pugui traspassar cap peça de dalt, que sempre queda més enfora.
def clamp_garment_to_body(garment, base_bvh, rig, offset):
    s = rig.data.bones["head"].head_local.z / 1.638
    hip_z = rig.data.bones["thigh_l"].head_local.z
    max_out = max(BOTTOM_WAIST_MAX, offset + 0.002)
    bm = bmesh.new()
    bm.from_mesh(garment.data)
    bm.verts.ensure_lookup_table()
    bm.normal_update()
    changed = 0
    for v in bm.verts:
        if v.co.z < hip_z - 0.06 * s:
            continue
        t = max(0.0, min(1.0, (v.co.z - (hip_z - 0.06 * s)) / (0.07 * s)))
        limit = 0.032 * (1.0 - t) + max_out * t
        loc, nrm, _idx, _dist = base_bvh.find_nearest(v.co)
        if loc is None:
            continue
        signed = (v.co - loc).dot(nrm)
        if signed > limit:
            v.co = loc + nrm * limit
            changed += 1
    bm.normal_update()
    bm.to_mesh(garment.data)
    bm.free()
    garment.data.update()
    return changed


# ---------------------------------------------------------------------------
#  Construcció d'una peça de roba per a un gènere
# ---------------------------------------------------------------------------
def build_garment(gender, key):
    purge_scene()
    subdir, fname = garment_asset_for(gender, key)
    spec = GARMENTS[key]
    offset = float(spec["offset"])
    base, rig = create_human(gender)
    rig.name = "Armature"
    rig.data.name = "Armature"
    # Afegim també les sabates (encara que no s'exportin) perquè el cos tingui
    # exactament els mateixos vèrtexs que la base (amb els peus sota les botes
    # eliminats) i els índexs de cobertura coincideixin.
    add_mhclo(base, "clothes", "shoes03.mhclo", "Clothes")
    garment = add_mhclo(base, subdir, fname, "Clothes")
    if garment is None:
        raise RuntimeError("No s'ha pogut afegir la roba %s" % key)
    inner = None
    inner_spec = spec.get("inner")
    if inner_spec:
        inner_asset = inner_spec["asset"]
        if isinstance(inner_asset, dict):
            inner_asset = inner_asset[gender]
        inner = add_mhclo(base, inner_asset[0], inner_asset[1], "Clothes")
    # Netegem el cos (no s'exporta) per obtenir una superfície de referència
    # neta i la BVH; així podem separar la roba de la pell de manera robusta.
    cleanup_body(base)
    base_bvh = bvh_from_mesh(base)
    # Netegem la peça: fora màscares i subdivisió (2 a les estripades perquè
    # les vores quedin fines i orgàniques, 1 a la resta).
    subsurf_level = int(spec.get("subsurf", 1))
    apply_non_armature_modifiers(garment, allow_subsurf=True, subsurf_level=subsurf_level)
    if spec.get("decimate"):
        decimate_mesh(garment, float(spec["decimate"]))
    apply_garment_shape(garment, key, spec, rig, gender)
    if spec.get("preserve_layers"):
        pushed = push_mesh_outside_keep_layers(garment, base_bvh, offset)
    else:
        pushed = push_mesh_outside(garment, base_bvh, offset)
    if key.startswith("bottom_"):
        clamped = clamp_garment_to_body(garment, base_bvh, rig, offset)
        print("  bottom waist clamped", key, gender, clamped)
    if inner is not None:
        apply_non_armature_modifiers(inner, allow_subsurf=True, subsurf_level=1)
        push_mesh_outside(inner, base_bvh, float(inner_spec.get("offset", 0.012)))
        inner.name = "InnerShirt"
        inner.data.name = "InnerShirt"
        inner_mat = make_texture_material(
            "CH_Inner", key + "_inner_diff.jpg", key + "_inner_norm.jpg", alpha=False, roughness=0.86
        )
        assign_material(inner, inner_mat)
    cov_objs = [garment] + ([inner] if inner is not None else [])
    cov = compute_garment_coverage(base, cov_objs)
    save_coverage(gender, key, cov)
    print("  garment pushed", key, gender, pushed, "covered", len(cov), "offset", offset)
    garment.name = "Garment"
    garment.data.name = "Garment"
    # Material CH_Garment amb textura i mapa de normals incrustats
    tex_key = garment_texture_key_for(gender, key)
    mat = make_texture_material(
        "CH_Garment", tex_key + "_diff.jpg", tex_key + "_norm.jpg", alpha=False, roughness=0.86
    )
    assign_material(garment, mat)
    # Elimina el cos i qualsevol altre objecte: només exportem esquelet + peces
    keep = {rig, garment}
    if inner is not None:
        keep.add(inner)
    for obj in list(bpy.data.objects):
        if obj not in keep:
            try:
                bpy.data.objects.remove(obj, do_unlink=True)
            except Exception:
                pass
    # Assegura que les peces són filles de l'armadura i que l'armature modifier apunta a rig
    for piece in keep:
        if piece == rig:
            continue
        piece.parent = rig
        for mod in piece.modifiers:
            if mod.type == "ARMATURE":
                mod.object = rig
    path = os.path.join(OUT_DIR, "garments", gender, key + ".glb")
    export_glb(path, animations=False)
    return path


def _wanted(target):
    return (not TARGET_FILTER) or (target in TARGET_FILTER)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    init_mpfb()
    t0 = time.time()
    # Les peces de roba es construeixen primer perquè calculen les màscares de
    # cobertura del cos; després les bases hi afegeixen les shape keys.
    for gender in ("male", "female"):
        if not TARGET_FILTER or any(t.startswith(gender + "_") for t in TARGET_FILTER):
            try:
                os.remove(coverage_path(gender))
            except FileNotFoundError:
                pass
    for gender in ("male", "female"):
        for key in GARMENTS:
            tname = "%s_%s" % (gender, key)
            if _wanted(tname):
                print("=== BUILD", tname)
                build_garment(gender, key)
    for gender in ("male", "female"):
        tname = "base_" + gender
        if _wanted(tname):
            print("=== BUILD", tname)
            build_base(gender)
    print("CHARACTERS DONE in %.1fs" % (time.time() - t0))


if __name__ == "__main__":
    main()
