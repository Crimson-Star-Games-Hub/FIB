"""Pinta el plànol de la vila, la catifa de saló i els dos retrats de l'ajuntament.

Els retrats surten d'un render del model humà del joc (MakeHuman, CC0) vestit
amb el vestit del joc, repintat amb les pinzellades de `paint_textures.py`.
Ús: blender --background --python assets/models/furniture_source/paint_town.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
for sub in (HERE, os.path.join(HERE, "..", "mansion_hero_source"), os.path.join(HERE, "..", "raso_brutalist_source")):
    sys.path.insert(0, os.path.normpath(sub))

import bpy
import numpy as np

import mansion_builder_lib as L
import paint_textures as PT
from furn_figures import body
from mathutils import Vector


def flat(name, color, rough=0.6):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    return m


def bust(who, keep, hair, coat, skin_tex, turn_):
    """Bust vestit amb el vestit del joc (`garments/*/top_suit.glb`), a punt de repintar."""
    L.new_scene()
    sc = bpy.context.scene
    parts, j = body(who, [], ("Body", "Eyes", "Eyebrows") + keep, (0.02, 0, turn_))
    n = j["neck_01"]
    sex = who.split("_")[1]
    chars = os.path.join(HERE, "..", "characters")
    skin = flat("Pell", (.5, .3, .2), .5)
    tex = skin.node_tree.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(os.path.normpath(os.path.join(chars, "skins", sex, skin_tex)))
    skin.node_tree.links.new(tex.outputs["Color"], next(q for q in skin.node_tree.nodes if q.type == "BSDF_PRINCIPLED").inputs["Base Color"])
    me = parts["Body"].data
    me.materials.clear()
    me.materials.append(skin)
    for v in me.vertices:
        if v.co.z < n.z - 0.03:
            v.co -= v.normal * 0.02
    for k in keep + ("Eyebrows",):
        m2 = parts[k].data
        if hair:
            m2.materials.clear()
            m2.materials.append(flat("Cabell", hair, .55))
    for o in parts.values():
        for p in o.data.polygons:
            p.use_smooth = True
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.normpath(os.path.join(chars, "garments", sex, "top_suit.glb")))
    for o in [q for q in bpy.data.objects if q not in before]:
        if o.type == "ARMATURE":
            if o.animation_data:
                o.animation_data_clear()
            for b in o.pose.bones:
                b.matrix_basis.identity()
        elif o.type == "MESH":
            for m in o.data.materials:
                b = next((q for q in m.node_tree.nodes if q.type == "BSDF_PRINCIPLED"), None)
                if b and b.inputs["Base Color"].links and coat:
                    src = b.inputs["Base Color"].links[0].from_socket
                    mix = m.node_tree.nodes.new("ShaderNodeMixRGB")
                    mix.blend_type, mix.inputs[0].default_value, mix.inputs[2].default_value = "MULTIPLY", 1.0, (*coat, 1)
                    m.node_tree.links.new(src, mix.inputs[1])
                    m.node_tree.links.new(mix.outputs[0], b.inputs["Base Color"])
    for loc, power, size, col in (((-1.1, -1.5, n.z + 0.9), 62, .5, (1, .86, .68)), ((1.4, -0.7, n.z + 0.1), 8, .9, (.62, .72, .9)), ((.5, 1.2, n.z + .7), 14, .5, (1, .8, .6))):
        ld = bpy.data.lights.new("Llum", "AREA")
        ld.energy, ld.size, ld.color = power, size, col
        lo = bpy.data.objects.new("Llum", ld)
        lo.location = loc
        lo.rotation_euler = (Vector((n.x, n.y, n.z + .05)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(lo)
    cd = bpy.data.cameras.new("Cam")
    cd.lens = 112
    cam = bpy.data.objects.new("Cam", cd)
    cam.location = (n.x + .10, n.y - 1.95, n.z + .08)
    cam.rotation_euler = (Vector((n.x, n.y, n.z + .015)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.collection.objects.link(cam)
    sc.camera = cam
    w = bpy.data.worlds.new("Mon")
    w.use_nodes = True
    next(q for q in w.node_tree.nodes if q.type == "BACKGROUND").inputs[0].default_value = (.03, .024, .018, 1)
    sc.world = w
    sc.render.engine = "CYCLES"
    sc.cycles.samples, sc.cycles.use_denoising = 48, True
    sc.render.resolution_x, sc.render.resolution_y, sc.render.film_transparent = 384, 512, True
    sc.render.image_settings.file_format = "PNG"
    tmp = os.path.join(bpy.app.tempdir, who + ".png")
    sc.render.filepath = tmp
    bpy.ops.render.render(write_still=True)
    im = bpy.data.images.load(tmp)
    px = np.array(im.pixels[:], np.float32).reshape(512, 384, 4)[::-1]
    idx = (np.arange(512) * 384 / 512).astype(int)
    return px[:, idx]


def oil(name, rgba, ground, rng):
    n1 = PT.noise(rng, 4)
    bg = np.array(ground)[None, None] * (.45 + 1.1 * n1 * np.exp(-((PT.X - .35) ** 2 + (PT.Y - .6) ** 2) * 2.2))[..., None]
    a = rgba[..., 3:] * np.clip((PT.Y + .12) * 2.6, 0, 1)[..., None]
    rgb, h = PT.strokes(np.clip(bg * (1 - a) + rgba[..., :3] * a, 0, 1), rng)
    PT.save(name + "_color", rgb)
    PT.save(name + "_normal", PT.normal(h, 1.4))


def plan(rng):
    """Plànol de la vila: costa, carretera, illes de cases, plaça i salines."""
    X, Y, put, soft = PT.X, PT.Y, PT.put, PT.soft
    img = np.broadcast_to(PT.C(.74, .66, .49), (PT.S, PT.S, 3)).copy()
    ink, blue, red = (.24, .20, .16), (.43, .55, .55), (.62, .25, .17)
    coast = .80 + .05 * np.sin(Y * 7) + .02 * np.sin(Y * 23)
    put(img, soft(coast - X, .003), blue)
    for k in range(1, 7):
        put(img, soft(np.abs(X - coast - .022 * k) - .0009, .002) * (1 - k * .13), (.27, .37, .40))
    r = np.deg2rad(14)
    u, v = (X - .42) * np.cos(r) + (Y - .5) * np.sin(r), -(X - .42) * np.sin(r) + (Y - .5) * np.cos(r)
    town = (np.abs(u) < .29) & (np.abs(v) < .36)
    for i in range(-6, 7):
        for j in range(-7, 8):
            if rng.random() < .16 or (i in (0,) and j in (0,)):
                continue
            cu, cv, a, b = i * .047, j * .051, .0185 * rng.uniform(.75, 1.05), .0205 * rng.uniform(.7, 1.05)
            d = np.maximum(np.abs(u - cu) - a, np.abs(v - cv) - b)
            put(img, soft(d, .002) * town, (.66, .48, .34) if rng.random() < .75 else (.55, .56, .40))
            put(img, soft(np.abs(d) - .0008, .0015) * town, ink)
    put(img, soft(np.maximum(np.abs(u) - .018, np.abs(v) - .020), .002), red)
    for f, w in ((np.abs(v + .02 + .10 * np.sin(u * 3)) - .004, 1), (np.abs(u - .31 - .05 * np.sin(v * 5)) - .004, 1)):
        put(img, soft(f, .002) * (X < coast), (.80, .72, .52))
        put(img, soft(np.abs(f) - .0007, .0015) * (X < coast), ink)
    for k in range(5):
        put(img, soft(np.abs(np.hypot((X - .08) * 1.2, Y - .95) - .07 * (k + 1)) - .0007, .0015), (.50, .36, .22))
    for k in range(4):
        put(img, soft(np.abs(PT.rect(.60 + .035 * k, .63 + .035 * k, .12, .20)) - .0008, .0015), (.27, .37, .40))
    border = np.minimum(np.minimum(X, 1 - X), np.minimum(Y, 1 - Y))
    put(img, soft(np.abs(border - .022) - .002, .002), ink)
    put(img, soft(np.abs(border - .030) - .0008, .002), ink)
    put(img, soft(PT.rect(.05, .27, .05, .17), .002), (.78, .71, .55))
    put(img, soft(np.abs(PT.rect(.05, .27, .05, .17)) - .001, .002), ink)
    for k, l in enumerate((.16, .11, .13, .09)):
        put(img, soft(PT.rect(.07, .07 + l, .142 - .022 * k, .147 - .022 * k), .002), ink)
    cx, cy = .90, .88
    for k in range(8):
        a = np.pi * k / 4
        du, dv = (X - cx) * np.cos(a) + (Y - cy) * np.sin(a), -(X - cx) * np.sin(a) + (Y - cy) * np.cos(a)
        ln = .055 if k % 2 == 0 else .032
        put(img, soft(np.maximum(np.abs(dv) - .009 * (1 - du / ln), np.maximum(-du, du - ln)), .002), ink if k % 2 == 0 else red)
    for q in (.25, .5, .75):
        for t in (X, Y):
            img *= (1 - .16 * np.exp(-((t - q) / .004) ** 2))[..., None]
    age = .80 + .30 * PT.noise(rng, 4) * (.6 + .4 * PT.noise(rng, 15))
    age *= 1 - .35 * np.exp(-border / .035)
    return np.clip(img * age[..., None], 0, 1)


def hall_rug(rng):
    """Catifa llarga de saló: sanefa de rosetes i camp atapeït de motius petits."""
    W, D = 7.96, 4.15
    ax, ay = (PT.X - .5) * W, (PT.Y - .5) * D
    x, y = np.abs(ax), np.abs(ay)
    ex, ey = W / 2 - x, D / 2 - y
    e = np.minimum(ex, ey)
    red, navy, cream, ochre, green = (.30, .065, .055), (.065, .085, .14), (.60, .52, .38), (.50, .32, .13), (.15, .21, .14)
    put = PT.put

    def soft(d):
        return PT.soft(d, .012)

    def flower(px, py, r, a, b):
        th, q = np.arctan2(py, px), np.hypot(px, py)
        return soft(q - r * (.78 + .22 * np.cos(th * 8))), soft(q - r * .42), a, b
    img = np.broadcast_to(PT.C(*red), (PT.S, PT.S, 3)).copy()
    # Camp: rosetes a portell, fulles i garlandes
    for ox, oy, big in ((0, 0, True), (.23, .20, True), (.23, 0, False), (0, .20, False)):
        px, py = (ax + ox + .23) % .46 - .23, (ay + oy + .20) % .40 - .20
        if big:
            put(img, soft(np.abs(np.abs(px) / .20 + np.abs(py) / .17 - 1) * .1 - .006), green)
            m, c, a, b = flower(px, py, .075, cream, navy)
        else:
            m, c, a, b = flower(px, py, .045, ochre, red)
        put(img, m, a)
        put(img, c, b)
        for s in (-1, 1):
            put(img, soft((np.hypot((px - s * .115) / .036, py / .014) - 1) * .02), navy if big else green)
    # Medalló central allargat
    k = np.abs(ax) / 1.35 + np.abs(ay) / .92 + .035 * np.cos(ax * 24) * np.cos(ay * 24)
    for lim, c in ((1.0, ochre), (.97, navy)):
        put(img, soft((k - lim) * .8), c)
    inside = k < .93
    px, py = (ax + .13) % .26 - .13, (ay + .12) % .24 - .12
    m, c, a, b = flower(px, py, .052, ochre, red)
    put(img, m * inside, a)
    put(img, c * inside, b)
    put(img, soft((np.abs(k - .45) - .012) * .8), cream)
    # Sanefes
    for lo, hi, c in ((.0, .05, navy), (.05, .075, cream), (.075, .15, red), (.15, .17, ochre), (.17, .52, navy), (.52, .54, ochre), (.54, .61, red), (.61, .63, cream), (.63, .65, navy)):
        put(img, (e >= lo) & (e < hi), c)
    along = np.where(ex < ey, ay, ax)
    step = np.where(ex < ey, D / 14, W / 27)
    p, q = (along + step / 2) % step - step / 2, e - .345
    band = (e > .17) & (e < .52)
    m, c, a, b = flower(p, q, .095, red, cream)
    put(img, m * band, cream)
    put(img, soft(np.hypot(p, q) - .062) * band, red)
    put(img, soft(np.hypot(p, q) - .026) * band, ochre)
    p2 = along % step - step / 2
    put(img, soft((np.hypot(p2 / .04, q / .09) - 1) * .04) * band, green)
    put(img, soft((np.abs((along % .16) - .08) + np.abs(e - .1125) - .028)), cream)
    put(img, soft((np.abs((along % .16) - .08) + np.abs(e - .575) - .028)), ochre)
    r = np.arange(PT.S)
    knots = .90 + .10 * np.sin(r * np.pi * .9)[:, None] * np.sin(r * np.pi * .9)[None, :]
    wear = np.clip((PT.noise(rng, 9) * .55 + PT.noise(rng, 26) * .45 - .52) * 3, 0, .5)
    abrash = .84 + .28 * PT.noise(rng, 12)[:, :1]
    img = img * (1 - wear[..., None]) + PT.C(.36, .30, .23) * wear[..., None]
    return np.clip(img * (.82 + .32 * PT.noise(rng, 5))[..., None] * knots[..., None] * abrash[..., None] * (.92 + .16 * rng.random((PT.S, PT.S)))[..., None], 0, 1)


def resolution(size):
    PT.S = size
    Y, X = np.mgrid[0:size, 0:size] / size
    PT.X, PT.Y = X, 1 - Y


resolution(1024)
PT.save("rug_hall_color", hall_rug(np.random.default_rng(15)))
resolution(512)
PT.save("map_plan_color", plan(np.random.default_rng(5)))
oil("portrait_a", bust("base_male", ("HairSwept", "BeardFull"), (.30, .27, .23), None, "m_1_old.jpg", .28), (.20, .15, .09), np.random.default_rng(71))
oil("portrait_b", bust("base_female", ("HairUpdo",), (.075, .045, .03), (.75, .35, .35), "f_2_old.jpg", -.25), (.11, .14, .11), np.random.default_rng(72))
print("PINTAT")
