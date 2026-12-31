"""Full de contactes d'uns quants assets de la reserva, amb els colors aproximats de Godot.

    blender --background --python preview_reserva.py -- SORTIDA.png RV_A RV_B[@angle[@zoom]] ...

Cada peça surt de tres quarts per davant i per darrere. `@angle` (graus, 0 = de cara) deixa
una sola vista gran; `@zoom` > 1 s'hi acosta.
"""
import glob
import math
import os
import re
import sys

import bpy
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "..", "reserva"))
SCRIPTS = os.path.normpath(os.path.join(HERE, "..", "..", "..", "scripts"))
TEXTURES = os.path.normpath(os.path.join(HERE, "..", "..", "materials", "reserva"))
TILE = 440


def srgb(c):
    return tuple((x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4) for x in c[:3])


def palette():
    """Llegeix color, rugositat i metall de les taules GDScript."""
    out = {}
    num = r"\s*([\d.]+)\s*"
    col = r"Color\(" + num + "," + num + "," + num + r"(?:," + num + r")?\)"
    for file, prefix in (("furniture_material_library.gd", "MAT_Fn"), ("reserva_material_library.gd", "MAT_Rv")):
        text = open(os.path.join(SCRIPTS, file), encoding="utf-8").read()
        for m in re.finditer(r'"(\w+)": \["\w+", ' + col + r", ([\d.]+), ([\d.]+)", text):
            g = m.groups()
            out[prefix + g[0]] = (srgb([float(x) for x in g[1:4]]), float(g[5]), float(g[6]), 1.0, 0.0)
        for m in re.finditer(r'"(\w+)": ' + col, text):
            g = m.groups()
            out.setdefault(prefix + g[0], (srgb([float(x) for x in g[1:4]]), 0.12, 0.0, float(g[4] or 1), 0.0))
        for m in re.finditer(r'"(\w+)": \[' + col + r", ([\d.]+)\]", text):
            g = m.groups()
            car = g[0].startswith("Car")
            out.setdefault(prefix + g[0], (srgb([float(x) for x in g[1:4]]), 0.45, 0.0, 1.0, 0.0 if car else float(g[5])))
    for file in ("hero_material_library.gd", "raso_material_library.gd"):
        text = open(os.path.join(SCRIPTS, file), encoding="utf-8").read()
        for m in re.finditer(r'"(MAT_\w+)": \{(.*?)\n\t\}', text, re.S):
            body = m.group(2)
            tint = re.search(r'"tint": ' + col, body)
            if tint:
                r = re.search(r'"roughness": ([\d.]+)', body)
                k = re.search(r'"metallic": ([\d.]+)', body)
                out[m.group(1)] = (srgb([float(x) * 0.8 for x in tint.groups()[:3]]), float(r.group(1)) if r else 0.6, float(k.group(1)) if k else 0.0, 1.0, 0.0)
        for m in re.finditer(r'"(MAT_CarPaint\w*)": \[' + col, text):
            out[m.group(1)] = (srgb([float(x) for x in m.groups()[1:4]]), 0.45, 0.0, 1.0, 0.0)
    out["MAT_CarGlass"] = ((0.05, 0.06, 0.05), 0.1, 0.0, 0.6, 0.0)
    return out


def dress(mat, colors, unknown):
    name = mat.name.split(".")[0]
    mat.use_nodes = True
    tree = mat.node_tree
    bsdf = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    for link in list(tree.links):
        if link.to_node == bsdf and link.to_socket.name in ("Base Color", "Alpha"):
            tree.links.remove(link)
    if name.startswith("MAT_RvTex"):
        hits = glob.glob(os.path.join(TEXTURES, name.split("_", 2)[2] + ".*g"))
        if hits:
            img = tree.nodes.new("ShaderNodeTexImage")
            img.image = bpy.data.images.load(hits[0], check_existing=True)
            tree.links.new(img.outputs["Color"], bsdf.inputs["Base Color"])
            tree.links.new(img.outputs["Alpha"], bsdf.inputs["Alpha"])
            if name.startswith("MAT_RvTexGlow"):
                tree.links.new(img.outputs["Color"], bsdf.inputs["Emission Color"])
                bsdf.inputs["Emission Strength"].default_value = 1.5
            return
    if name not in colors:
        unknown.add(name)
    c, rough, metal, alpha, glow = colors.get(name, ((0.9, 0.0, 0.9), 0.5, 0.0, 1.0, 0.0))
    bsdf.inputs["Base Color"].default_value = (*c, 1)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = min(metal, 0.75)
    bsdf.inputs["Alpha"].default_value = alpha
    if glow:
        bsdf.inputs["Emission Color"].default_value = (*c, 1)
        bsdf.inputs["Emission Strength"].default_value = glow


def main():
    args = sys.argv[sys.argv.index("--") + 1:]
    target, items = args[0], args[1:]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    # Cycles amb pocs raigs: arrenca més de pressa que EEVEE, que ha de compilar shaders.
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 8
    scene.cycles.use_denoising = True
    scene.cycles.max_bounces = 3
    scene.view_settings.view_transform = "Standard"
    scene.render.image_settings.file_format = "PNG"
    world = bpy.data.worlds.new("Cel")
    scene.world = world
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.42, 0.45, 0.50, 1)
    bg.inputs[1].default_value = 0.75
    for energy, rot in ((3.2, (0.75, 0.1, 0.6)), (1.0, (1.0, 0, -2.2))):
        sun = bpy.data.objects.new("Sol", bpy.data.lights.new("Sol", "SUN"))
        sun.data.energy, sun.rotation_euler = energy, rot
        sun.data.angle = 0.1
        scene.collection.objects.link(sun)
    floor = bpy.data.meshes.new("Terra")
    floor.from_pydata([(-60, -60, 0), (60, -60, 0), (60, 60, 0), (-60, 60, 0)], [], [(0, 1, 2, 3)])
    ground = bpy.data.objects.new("Terra", floor)
    gm = bpy.data.materials.new("TerraPreview")
    gm.use_nodes = True
    next(n for n in gm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.20, 0.20, 0.19, 1)
    floor.materials.append(gm)
    scene.collection.objects.link(ground)
    cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    cam.data.lens = 60
    scene.collection.objects.link(cam)
    scene.camera = cam
    colors, unknown = palette(), set()
    single = len(items) == 1
    tiles = []
    for item in items:
        parts = item.split("@")
        name = parts[0]
        angles = [float(parts[1])] if len(parts) > 1 and parts[1] else [32.0, 212.0]
        zoom = float(parts[2]) if len(parts) > 2 else 1.0
        path = glob.glob(os.path.join(OUT, "*", name + ".glb"))
        if not path:
            print("PREVIEW falta", name)
            continue
        before = set(bpy.data.objects)
        bpy.ops.import_scene.gltf(filepath=path[0])
        new = [o for o in bpy.data.objects if o not in before]
        for mat in bpy.data.materials:
            if mat.name.startswith("MAT_"):
                dress(mat, colors, unknown)
        bpy.context.view_layer.update()
        pts = [o.matrix_world @ Vector(c) for o in new if o.type == "MESH" for c in o.bound_box]
        lo = Vector([min(p[i] for p in pts) for i in range(3)])
        hi = Vector([max(p[i] for p in pts) for i in range(3)])
        mid, radius = (lo + hi) / 2, (hi - lo).length / 2
        ground.location.z = lo.z - 0.001
        size = TILE * 2 if single and len(angles) == 1 else TILE
        scene.render.resolution_x = scene.render.resolution_y = size
        for a in angles:
            t = math.radians(a)
            d = Vector((math.sin(t), -math.cos(t), 0.42)).normalized()
            cam.location = mid + d * radius * 3.55 / zoom
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            cam.data.clip_start, cam.data.clip_end = radius * 0.02, radius * 40 + 100
            tmp = "%s.%d.tmp.png" % (target, len(tiles))
            scene.render.filepath = tmp
            bpy.ops.render.render(write_still=True)
            img = bpy.data.images.load(tmp)
            px = np.empty(size * size * 4, dtype=np.float32)
            img.pixels.foreach_get(px)
            tiles.append(px.reshape(size, size, 4))
            bpy.data.images.remove(img)
            os.remove(tmp)
        for o in new:
            bpy.data.objects.remove(o, do_unlink=True)
        for mat in list(bpy.data.materials):
            if mat.name.startswith("MAT_"):
                bpy.data.materials.remove(mat)
    if not tiles:
        sys.exit(1)
    size = max(t.shape[0] for t in tiles)
    cols = min(4, len(tiles))
    rows = (len(tiles) + cols - 1) // cols
    sheet = np.ones((rows * size, cols * size, 4), dtype=np.float32)
    for i, t in enumerate(tiles):
        r, c = rows - 1 - i // cols, i % cols
        sheet[r * size:r * size + t.shape[0], c * size:c * size + t.shape[1]] = t
    out = bpy.data.images.new("Full", cols * size, rows * size)
    out.pixels.foreach_set(sheet.ravel())
    out.filepath_raw = target
    out.file_format = "PNG"
    out.save()
    print("PREVIEW", target, "| ordre (esq->dreta, dalt->baix):", " ".join(items))
    if unknown:
        print("PREVIEW materials DESCONEGUTS (surten magenta):", " ".join(sorted(unknown)))


main()
