"""Renderitza la icona d'inventari de cada arma a partir del seu GLB ja cuit.

Mateix aire que els packs d'icones del joc: 512x512, fons transparent i l'arma
en diagonal, amb la boca o la punta cap avall a la dreta.

    blender -b --factory-startup --python build_weapon_icons.py -- <arma...>
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Euler, Matrix, Vector

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.dont_write_bytecode = True

import build_weapons as bw  # noqa: E402

MODELS = HERE.parent / "hero_extra"
OUT = HERE.parents[1] / "Icons" / "Weapons"
SIZE = 512
FILL = 0.96


def light(name, rot, energy, size, color=(1, 1, 1)):
    data = bpy.data.lights.new(name, "AREA")
    data.energy, data.size, data.color = energy, size, color
    ob = bpy.data.objects.new(name, data)
    ob.matrix_world = Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Translation((0, 0, 3))
    bpy.context.collection.objects.link(ob)


def icon(key):
    _fn, name, tall, _emissive = bw.WEAPONS[key]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    bpy.ops.import_scene.gltf(filepath=str(MODELS / (name + ".glb")))
    mesh = next(o for o in bpy.data.objects if o.type == "MESH")
    # El GLB no porta textures: es munta el material amb les cuites.
    mat = bpy.data.materials.new("icona")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")

    def tex(kind, color):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(str(MODELS / "weapon_textures" / (name + kind + ".webp")))
        n.image.colorspace_settings.name = "sRGB" if color else "Non-Color"
        return n.outputs[0]

    nt.links.new(tex("_albedo", True), bsdf.inputs["Base Color"])
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(tex("_orm", False), sep.inputs[0])
    nt.links.new(sep.outputs[1], bsdf.inputs["Roughness"])
    nt.links.new(sep.outputs[2], bsdf.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(tex("_normal", False), nm.inputs["Color"])
    nt.links.new(nm.outputs[0], bsdf.inputs["Normal"])
    mesh.data.materials.clear()
    mesh.data.materials.append(mat)

    # Vista de perfil, un pèl per sobre, amb l'arma inclinada 40 graus.
    side = Vector((1, 0, 0))
    up = Vector((0, 0, 1))
    if tall:  # Punta (+Z) cap a la dreta i tall (+Y) cap avall.
        right, up = Vector((0, 0, 1)), Vector((0, -1, 0))
    else:
        right = Vector((0, 1, 0))
    back = right.cross(up).normalized()
    view = Matrix((right, up, back)).transposed().to_4x4()
    tilt = Matrix.Rotation(math.radians(-40), 4, "Z") @ Matrix.Rotation(math.radians(14), 4, "X") \
        @ Matrix.Rotation(math.radians(-12), 4, "Y")
    mesh.matrix_world = tilt @ view.inverted() @ mesh.matrix_world
    bpy.context.view_layer.update()
    pts = [mesh.matrix_world @ v.co for v in mesh.data.vertices]
    lo = Vector(min(p[i] for p in pts) for i in range(3))
    hi = Vector(max(p[i] for p in pts) for i in range(3))
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(hi.x - lo.x, hi.y - lo.y) / FILL
    cam.location = ((lo.x + hi.x) / 2, (lo.y + hi.y) / 2, hi.z + 2)
    scene.collection.objects.link(cam)
    scene.camera = cam
    dim = 0.35 if tall else 1.0  # Les fulles polides es cremen de seguida.
    light("clau", (35, -30, 0), 80 * dim, 2.0, (1.0, 0.96, 0.90))
    light("contra", (-55, 45, 0), 75 * dim, 1.2, (0.80, 0.88, 1.0))
    light("frontal", (0, 0, 0), 20 * dim, 3.0)
    world = bpy.data.worlds.new("w")
    scene.world = world
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.55, 0.57, 0.60, 1)
    bg.inputs[1].default_value = 0.4
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 96
    scene.cycles.use_denoising = True
    scene.render.film_transparent = True
    scene.view_settings.view_transform = "Standard"
    scene.render.resolution_x = scene.render.resolution_y = SIZE
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.filepath = str(OUT / (key + ".png"))
    bpy.ops.render.render(write_still=True)
    print("[icona]", key)


OUT.mkdir(exist_ok=True)
for arma in sys.argv[sys.argv.index("--") + 1:]:
    icon(arma)
