"""Biblioteca procedural de geometria per als assets Art Deco d'Iberia.

Convencions:
- Blender Z amunt, front dels assets cap a -Y (després glTF -> Godot +Z).
- Origen a la base (z=0) o al punt de muntatge (paret/sostre), en metres.
- Malla neta: quads/triangles, normals recalculades, bisells dirigits i
  màscares de vèrtex (R=desgast d'aresta, G=brutícia baixa, B=variació,
  A=oclusió ambiental cuita amb raycast).
"""
import bpy
import bmesh
import math
import os
from math import radians, sin, cos, pi, tau
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

# Oclusió ambiental cuita al canal alfa del color de vèrtex (vegeu `vertex_masks`).
# `hero_pbr.gdshader` la llegeix com a `AO` i enfosqueix les cavitats.
AO_SAMPLES = 12          # rajos per vèrtex en hemisphere cosinus-ponderat
AO_MIN_DIST = 0.22       # distància mínima de mostreig (m)
AO_MAX_DIST = 1.10       # distància màxima de mostreig (m)
AO_SIZE_FACTOR = 0.32    # distància proporcional a la mida de l'objecte
AO_BIAS_FACTOR = 0.004   # desplaçament inicial respecte de la superfície
AO_HIT_FALLOFF = 0.55    # com s'atenua l'oclusió amb la distància del cop
AO_GAMMA = 0.85          # corba suau per no deixar les cavitats negres
AO_MIN_VALUE = 0.12      # mai completament negre

ROOT = r"F:\FIB\fib\assets\models\mansion_hero"
SRC = r"F:\FIB\fib\assets\models\mansion_hero_source"

# Nom del material -> (color base lineal aproximat, rugositat, metall)
MATERIALS = {
    "MAT_MarbleDark": ((0.030, 0.034, 0.045, 1.0), 0.24, 0.0),
    "MAT_MarbleCream": ((0.62, 0.56, 0.46, 1.0), 0.32, 0.0),
    "MAT_Brass": ((0.72, 0.48, 0.16, 1.0), 0.28, 1.0),
    "MAT_BrassAged": ((0.44, 0.29, 0.11, 1.0), 0.46, 1.0),
    "MAT_CopperPatina": ((0.20, 0.36, 0.30, 1.0), 0.62, 0.55),
    "MAT_Stone": ((0.24, 0.22, 0.19, 1.0), 0.86, 0.0),
    "MAT_StoneDark": ((0.075, 0.072, 0.07, 1.0), 0.9, 0.0),
    "MAT_Wood": ((0.055, 0.032, 0.02, 1.0), 0.48, 0.0),
    "MAT_WoodWarm": ((0.20, 0.11, 0.055, 1.0), 0.55, 0.0),
    "MAT_Leather": ((0.20, 0.055, 0.035, 1.0), 0.52, 0.0),
    "MAT_LeatherGreen": ((0.045, 0.12, 0.08, 1.0), 0.55, 0.0),
    "MAT_FabricEmerald": ((0.035, 0.115, 0.075, 1.0), 0.92, 0.0),
    "MAT_FabricBurgundy": ((0.18, 0.035, 0.045, 1.0), 0.92, 0.0),
    "MAT_Linen": ((0.52, 0.47, 0.38, 1.0), 0.95, 0.0),
    "MAT_Steel": ((0.18, 0.20, 0.23, 1.0), 0.34, 1.0),
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_PaintedMetal": ((0.022, 0.028, 0.027, 1.0), 0.42, 0.65),
    "MAT_PaintedCream": ((0.56, 0.52, 0.42, 1.0), 0.30, 0.25),
    "MAT_Ceramic": ((0.68, 0.64, 0.55, 1.0), 0.16, 0.0),
    "MAT_GlassDirty": ((0.16, 0.20, 0.19, 1.0), 0.10, 0.0),
    "MAT_GlassFrosted": ((0.72, 0.64, 0.48, 1.0), 0.28, 0.0),
    "MAT_Glow": ((1.0, 0.66, 0.28, 1.0), 0.35, 0.0),
    "MAT_Mirror": ((0.55, 0.57, 0.58, 1.0), 0.06, 1.0),
}

_STATE = {"objects": [], "collection": None}


def mat(name):
    m = bpy.data.materials.get(name)
    if m is not None:
        return m
    if name not in MATERIALS:
        raise KeyError("Material desconegut: %s" % name)
    col, rough, metal = MATERIALS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = col
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if name == "MAT_Glow":
        try:
            bsdf.inputs["Emission Color"].default_value = col
            bsdf.inputs["Emission Strength"].default_value = 3.0
        except Exception:
            pass
    if name == "MAT_GlassFrosted":
        try:
            bsdf.inputs["Transmission Weight"].default_value = 0.35
            bsdf.inputs["Emission Color"].default_value = (0.9, 0.62, 0.3, 1.0)
            bsdf.inputs["Emission Strength"].default_value = 0.6
        except Exception:
            pass
    m.diffuse_color = col
    return m


def new_scene():
    # No fem servir read_homefile: en el pont MCP el context de finestra queda
    # orfe i bpy.ops deixa de tenir active_object. Netegem la escena en lloc seu
    # (la escena prèvia s'ha desat a temp/blender_backup_abans...).
    scene = bpy.context.scene
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for coll in list(bpy.data.collections):
        bpy.data.collections.remove(coll)
    for me in list(bpy.data.meshes):
        bpy.data.meshes.remove(me)
    for m in list(bpy.data.materials):
        bpy.data.materials.remove(m)
    scene = bpy.context.scene
    scene.unit_settings.system = "METRIC"
    scene.unit_settings.scale_length = 1.0
    coll = bpy.data.collections.new("HERO_EXPORT")
    scene.collection.children.link(coll)
    _STATE["collection"] = coll
    _STATE["objects"] = []
    return scene


def ensure_collection():
    if _STATE["collection"] is None:
        coll = bpy.data.collections.get("HERO_EXPORT")
        if coll is None:
            coll = bpy.data.collections.new("HERO_EXPORT")
            bpy.context.scene.collection.children.link(coll)
        _STATE["collection"] = coll
    return _STATE["collection"]


def _link_to_export(obj):
    coll = ensure_collection()
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    coll.objects.link(obj)


def _set_active(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def _apply_mods(obj):
    _set_active(obj)
    for m in list(obj.modifiers):
        try:
            bpy.ops.object.modifier_apply(modifier=m.name)
        except Exception as exc:
            print("WARN modifier", obj.name, m.name, exc)
            obj.modifiers.remove(m)


def _weighted_normals(obj, weight=50):
    """Normals ponderades (Weighted Normal): les cares grans manen sobre els
    bisells petits, així les arestes tenen un highlight net i no embrutat.
    Es desa com a normals personalitzades de la malla (exportades al GLB)."""
    if obj is None or obj.type != "MESH":
        return
    _set_active(obj)
    mod = None
    try:
        mod = obj.modifiers.new("WeightedNormals", "WEIGHTED_NORMAL")
        mod.keep_sharp = True
        mod.weight = weight
        mod.mode = "FACE_AREA_WITH_ANGLE"
        bpy.ops.object.modifier_apply(modifier=mod.name)
    except Exception as exc:
        print("WARN weighted normals", obj.name, exc)
        try:
            if mod is not None and mod.name in obj.modifiers:
                obj.modifiers.remove(mod)
        except Exception:
            pass


def _shade(obj, angle=35.0):
    me = obj.data
    try:
        me.shade_smooth()
        me.set_sharp_from_angle(angle=radians(angle))
    except Exception:
        for p in me.polygons:
            p.use_smooth = True


def _assign(obj, mat_name):
    obj.data.materials.clear()
    obj.data.materials.append(mat(mat_name))


def _finish_part(obj, mat_name, bevel=0.0, segs=2, angle=35.0, name=None):
    if name:
        obj.name = name
    if bevel > 0.0:
        dims = obj.dimensions
        b = min(bevel, max(0.0005, min(dims) * 0.45))
        md = obj.modifiers.new("Bevell", "BEVEL")
        md.width = b
        md.segments = segs
        md.limit_method = "ANGLE"
        md.angle_limit = radians(25.0)
        _apply_mods(obj)
    _shade(obj, angle)
    _assign(obj, mat_name)
    _link_to_export(obj)
    return obj


def box(size, loc=(0, 0, 0), rot=(0, 0, 0), mat_name="MAT_Stone", bevel=0.02,
        segs=2, angle=32.0, name="Box"):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = size
    _set_active(obj)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return _finish_part(obj, mat_name, bevel, segs, angle, name)


def box_between(p0, p1, thickness, mat_name="MAT_Brass", bevel=0.01, name="Bar"):
    """Barra rectangular entre dos punts en el pla XZ (secció thickness x thickness)."""
    p0 = Vector(p0)
    p1 = Vector(p1)
    d = p1 - p0
    length = d.length
    ang = math.atan2(d.x, d.z)  # rotació al voltant de Y des de +Z
    mid = (p0 + p1) * 0.5
    return box((thickness, thickness, length), mid, (0.0, ang, 0.0), mat_name, bevel, 1, 32.0, name)


def bar3(p0, p1, width, depth, mat_name="MAT_Brass", bevel=0.008, name="Bar3"):
    """Barra 3D orientada entre dos punts amb secció width x depth."""
    p0 = Vector(p0)
    p1 = Vector(p1)
    d = p1 - p0
    length = d.length
    if length <= 1e-6:
        raise ValueError("bar3 amb longitud nul·la")
    obj = box((width, depth, length), (0, 0, 0), mat_name=mat_name, bevel=bevel, segs=1, name=name)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = d.to_track_quat("Z", "Y")
    obj.location = (p0 + p1) * 0.5
    return obj


def lathe(profile, mat_name="MAT_Brass", segments=32, loc=(0, 0, 0), rot=(0, 0, 0),
          angle=50.0, name="Lathe"):
    """Revolució d'un perfil [(radi, z), ...] de baix a dalt al voltant de Z."""
    verts = []
    rings = []
    for (r, z) in profile:
        if r <= 1e-6:
            idx = len(verts)
            verts.append((0.0, 0.0, z))
            rings.append([idx])
        else:
            ring = []
            for i in range(segments):
                a = tau * float(i) / float(segments)
                ring.append(len(verts))
                verts.append((r * cos(a), r * sin(a), z))
            rings.append(ring)
    faces = []
    for i in range(len(rings) - 1):
        a = rings[i]
        b = rings[i + 1]
        if len(a) == 1 and len(b) == 1:
            continue
        if len(a) == 1:
            for j in range(segments):
                faces.append((a[0], b[j], b[(j + 1) % segments]))
        elif len(b) == 1:
            for j in range(segments):
                faces.append((a[j], b[0], a[(j + 1) % segments]))
        else:
            for j in range(segments):
                faces.append((a[j], a[(j + 1) % segments], b[(j + 1) % segments], b[j]))
    # Tapes planes amb ventall de triangles per no deixar n-gons.
    for end_idx, zsign in ((0, -1.0), (len(profile) - 1, 1.0)):
        ring = rings[end_idx]
        if len(ring) > 1:
            r, z = profile[end_idx]
            c = len(verts)
            verts.append((0.0, 0.0, z))
            for j in range(segments):
                if zsign > 0.0:
                    faces.append((c, ring[j], ring[(j + 1) % segments]))
                else:
                    faces.append((c, ring[(j + 1) % segments], ring[j]))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = loc
    obj.rotation_euler = rot
    ensure_collection().objects.link(obj)
    _shade(obj, angle)
    _assign(obj, mat_name)
    return obj


def fluted_shaft(z0, z1, r0, r1, flutes=20, depth=0.028, mat_name="MAT_MarbleDark",
                 loc=(0, 0, 0), steps=14, segs_per_flute=8, bulge=0.025, name="FlutedShaft"):
    """Fust estriat amb envelliment suau (entasi) i canalons reals."""
    segments = flutes * segs_per_flute
    verts = []
    rings = []
    for s in range(steps + 1):
        t = float(s) / float(steps)
        z = z0 + (z1 - z0) * t
        r = (r0 + (r1 - r0) * t) * (1.0 + bulge * sin(pi * t))
        ring = []
        for i in range(segments):
            a = tau * float(i) / float(segments)
            # canaló suau amb aresta viva al llom
            groove = 0.5 - 0.5 * cos(flutes * a)
            rr = r * (1.0 - depth * (groove ** 0.8))
            ring.append(len(verts))
            verts.append((rr * cos(a), rr * sin(a), z))
        rings.append(ring)
    faces = []
    for s in range(steps):
        a = rings[s]
        b = rings[s + 1]
        for i in range(segments):
            faces.append((a[i], a[(i + 1) % segments], b[(i + 1) % segments], b[i]))
    for end_ring, z in ((rings[0], z0), (rings[-1], z1)):
        c = len(verts)
        verts.append((0.0, 0.0, z))
        for i in range(segments):
            if z == z0:
                faces.append((c, end_ring[(i + 1) % segments], end_ring[i]))
            else:
                faces.append((c, end_ring[i], end_ring[(i + 1) % segments]))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = loc
    ensure_collection().objects.link(obj)
    _shade(obj, 55.0)
    _assign(obj, mat_name)
    return obj


def cylinder(r, h, loc=(0, 0, 0), rot=(0, 0, 0), mat_name="MAT_Brass", segments=24,
             bevel=0.0, angle=45.0, name="Cylinder"):
    obj = lathe([(r, -h * 0.5), (r, h * 0.5)], mat_name, segments, loc, rot, angle, name)
    if bevel > 0.0:
        md = obj.modifiers.new("Bevell", "BEVEL")
        md.width = min(bevel, min(r, h) * 0.4)
        md.segments = 2
        md.limit_method = "ANGLE"
        md.angle_limit = radians(35.0)
        _apply_mods(obj)
        _shade(obj, angle)
    return obj


def torus(major, minor, loc=(0, 0, 0), rot=(0, 0, 0), mat_name="MAT_Brass",
          major_seg=32, minor_seg=8, name="Torus"):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor,
                                     major_segments=major_seg, minor_segments=minor_seg,
                                     location=loc, rotation=rot)
    obj = bpy.context.active_object
    obj.name = name
    _shade(obj, 60.0)
    _assign(obj, mat_name)
    _link_to_export(obj)
    return obj


def sphere(r, loc=(0, 0, 0), mat_name="MAT_Brass", scale=(1, 1, 1), segments=20,
           rings=10, name="Sphere"):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=r, location=loc)
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = scale
    _set_active(obj)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    _shade(obj, 80.0)
    _assign(obj, mat_name)
    _link_to_export(obj)
    return obj


def prism_xz(pts, depth, y=0.0, mat_name="MAT_Brass", bevel=0.0, loc=(0, 0, 0),
             rot=(0, 0, 0), name="PrismXZ", angle=35.0):
    """Prisma extruït al llarg de Y a partir d'un polígon (x, z)."""
    n = len(pts)
    verts = []
    for x, z in pts:
        verts.append((x, y - depth * 0.5, z))
    for x, z in pts:
        verts.append((x, y + depth * 0.5, z))
    cx = sum(p[0] for p in pts) / float(n)
    cz = sum(p[1] for p in pts) / float(n)
    cf = len(verts)
    verts.append((cx, y - depth * 0.5, cz))
    cb = len(verts)
    verts.append((cx, y + depth * 0.5, cz))
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, n + j, n + i))
        faces.append((cf, j, i))
        faces.append((cb, n + i, n + j))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = loc
    obj.rotation_euler = rot
    ensure_collection().objects.link(obj)
    return _finish_part(obj, mat_name, bevel, 1, angle, name)


def prism_xy(pts, z0, z1, mat_name="MAT_Brass", bevel=0.0, loc=(0, 0, 0),
             rot=(0, 0, 0), name="PrismXY", angle=35.0):
    """Prisma extruït al llarg de Z a partir d'un polígon (x, y)."""
    n = len(pts)
    verts = []
    for x, y in pts:
        verts.append((x, y, z0))
    for x, y in pts:
        verts.append((x, y, z1))
    cx = sum(p[0] for p in pts) / float(n)
    cy = sum(p[1] for p in pts) / float(n)
    cb = len(verts)
    verts.append((cx, cy, z0))
    ct = len(verts)
    verts.append((cx, cy, z1))
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, n + i, n + j, j))
        faces.append((cb, i, j))
        faces.append((ct, n + j, n + i))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = loc
    obj.rotation_euler = rot
    ensure_collection().objects.link(obj)
    return _finish_part(obj, mat_name, bevel, 1, angle, name)


def frustum(w0, d0, w1, d1, z0, z1, mat_name="MAT_MarbleDark", loc=(0, 0, 0),
            bevel=0.012, name="Frustum"):
    """Tronc de piràmide rectangular (o quadrat) amb bisell."""
    b = min(bevel, min(w0, d0, w1, d1, z1 - z0) * 0.35)
    h0x, h0y = w0 * 0.5, d0 * 0.5
    h1x, h1y = w1 * 0.5, d1 * 0.5
    verts = [(-h0x, -h0y, z0), (h0x, -h0y, z0), (h0x, h0y, z0), (-h0x, h0y, z0),
             (-h1x, -h1y, z1), (h1x, -h1y, z1), (h1x, h1y, z1), (-h1x, h1y, z1)]
    faces = [(0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7),
             (0, 3, 2, 1), (4, 5, 6, 7)]
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = loc
    ensure_collection().objects.link(obj)
    return _finish_part(obj, mat_name, b, 2, 32.0, name)


def chamfered_frustum(w0, d0, w1, d1, z0, z1, chamfer=0.12, mat_name="MAT_MarbleDark",
                      loc=(0, 0, 0), bevel=0.012, name="ChamferFrustum"):
    """Tronc de piràmide amb arestes xamfrades (perfil octogonal Art Deco)."""
    def oct_pts(w, d, c):
        hx, hy = w * 0.5, d * 0.5
        c = min(c, hx * 0.8, hy * 0.8)
        return [(-hx + c, -hy), (hx - c, -hy), (hx, -hy + c), (hx, hy - c),
                (hx - c, hy), (-hx + c, hy), (-hx, hy - c), (-hx, -hy + c)]
    p0 = oct_pts(w0, d0, chamfer)
    p1 = oct_pts(w1, d1, chamfer * (min(w1, d1) / max(w0, d0, 1e-4)))
    verts = [(x, y, z0) for x, y in p0] + [(x, y, z1) for x, y in p1]
    n = len(p0)
    faces = []
    for i in range(n):
        j = (i + 1) % n
        faces.append((i, j, n + j, n + i))
    # taps amb ventall
    c0 = len(verts); verts.append((0, 0, z0))
    c1 = len(verts); verts.append((0, 0, z1))
    for i in range(n):
        j = (i + 1) % n
        faces.append((c0, j, i))
        faces.append((c1, n + i, n + j))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    obj.location = loc
    ensure_collection().objects.link(obj)
    return _finish_part(obj, mat_name, bevel, 1, 32.0, name)


def sunburst(center_x, center_z, y, r_inner, r_long, r_short, rays=13,
             half_width=0.05, depth=0.045, mat_name="MAT_Brass", phase=0.0,
             name="Sunburst", plane_y_back=None):
    """Raigs Art Deco en el pla XZ amb extrusió a Y."""
    parts = []
    for i in range(rays):
        # angle respecte +Z (0 = amunt), de -90 a +90 graus
        frac = (float(i) / float(max(rays - 1, 1))) * 2.0 - 1.0
        ang = frac * radians(78.0) + phase
        r_len = r_long if (i % 2 == 0) else r_short
        # triangle amb base a r_inner i punta a r_len
        ux, uz = sin(ang), cos(ang)
        px, pz = cos(ang), -sin(ang)
        b0 = r_inner
        pts = [
            (center_x + ux * b0 - px * half_width, center_z + uz * b0 - pz * half_width),
            (center_x + ux * b0 + px * half_width, center_z + uz * b0 + pz * half_width),
            (center_x + ux * r_len, center_z + uz * r_len),
        ]
        parts.append(prism_xz(pts, depth, y=y, mat_name=mat_name, bevel=0.0, name=name))
    return parts


FACING = "cap_on_mira"


def join(parts, name, apply_transforms=True, triangulate_ngons=True):
    parts = [p for p in parts if p is not None]
    if not parts:
        raise RuntimeError("Cap peca per unir a %s" % name)
    for o in parts:
        _link_to_export(o)
    if len(parts) > 1:
        bpy.ops.object.select_all(action="DESELECT")
        for o in parts:
            o.select_set(True)
        active = parts[0]
        bpy.context.view_layer.objects.active = active
        bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    if obj is None or obj not in parts:
        obj = parts[0]
        _set_active(obj)
    obj.name = name
    obj.data.name = name
    if apply_transforms:
        _set_active(obj)
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    # Les làmines obertes no tenen ni dins ni fora: les que porten l'atribut
    # `FACING` (vector per cara) diuen cap on han de mirar.
    facing = bm.faces.layers.float_vector.get(FACING)
    if facing is not None:
        for f in bm.faces:
            f.normal_update()
            if f.normal.dot(f[facing]) < 0.0:
                f.normal_flip()
        bm.faces.layers.float_vector.remove(facing)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()
    _weighted_normals(obj)
    return obj


def _vertex_ao(bm, ao_dist, bias):
    """Oclusió ambiental per vèrtex: 1.0 = descobert, 0.0 = dins d'un racó fosc.

    Mostreja un hemisphere cosinus-ponderat al voltant de la normal del vèrtex
    amb un BVHTree de la mateixa malla. Els cops propers oclouen més que els
    llunyans, així que les juntes i les cavitats queden més fosques que les
    parets grans.
    """
    bvh = BVHTree.FromBMesh(bm)
    ao_vals = [1.0] * len(bm.verts)
    golden = 2.399963229728653  # angle àuric per repartir els rajos
    for i, v in enumerate(bm.verts):
        n = v.normal
        if n.length_squared < 1e-8:
            continue
        n = n.normalized()
        helper = Vector((0.0, 0.0, 1.0)) if abs(n.z) < 0.9 else Vector((1.0, 0.0, 0.0))
        tangent = n.cross(helper).normalized()
        bitangent = n.cross(tangent)
        origin = v.co + n * bias
        occ = 0.0
        for k in range(AO_SAMPLES):
            u = (float(k) + 0.5) / float(AO_SAMPLES)
            cos_t = math.sqrt(max(0.0, 1.0 - u))
            sin_t = math.sqrt(max(0.0, u))
            phi = float(k) * golden
            d = (tangent * (cos(phi) * sin_t)
                 + bitangent * (sin(phi) * sin_t)
                 + n * cos_t)
            hit = bvh.ray_cast(origin, d, ao_dist)
            if hit[0] is not None:
                occ += 1.0 - AO_HIT_FALLOFF * (hit[3] / ao_dist)
        ao = max(0.0, min(1.0, 1.0 - occ / float(AO_SAMPLES)))
        ao = max(AO_MIN_VALUE, ao ** AO_GAMMA)
        ao_vals[i] = ao
    return ao_vals


def vertex_masks(obj, edge_scale=1.0):
    me = obj.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    bm.verts.index_update()
    bm.normal_update()
    edge_val = [0.0] * len(bm.verts)
    for e in bm.edges:
        if len(e.link_faces) == 2:
            try:
                ang = e.calc_face_angle(0.0)
            except Exception:
                continue
            if ang > radians(12.0):
                val = min(1.0, (ang - radians(12.0)) / radians(55.0))
                for v in e.verts:
                    if v.index < len(edge_val):
                        edge_val[v.index] = max(edge_val[v.index], val)
    zs = [v.co.z for v in bm.verts]
    minz = min(zs)
    maxz = max(zs)
    h = max(maxz - minz, 1e-4)
    xs = [v.co.x for v in bm.verts]
    ys = [v.co.y for v in bm.verts]
    max_dim = max(max(xs) - min(xs), max(ys) - min(ys), maxz - minz)
    ao_dist = max(AO_MIN_DIST, min(AO_MAX_DIST, max_dim * AO_SIZE_FACTOR))
    bias = max(0.002, ao_dist * AO_BIAS_FACTOR)
    ao_vals = _vertex_ao(bm, ao_dist, bias)
    cols = [(0.0, 0.0, 0.5, 1.0)] * len(bm.verts)
    for v in bm.verts:
        zn = (v.co.z - minz) / h
        low = max(0.0, 1.0 - zn / 0.24)
        n1 = noise.noise(Vector((v.co.x * 1.9 + 3.1, v.co.y * 1.9 - 1.3, v.co.z * 1.9 + 7.7)))
        n2 = noise.noise(Vector((v.co.x * 0.8 - 9.0, v.co.y * 0.8 + 2.0, v.co.z * 0.8 - 4.0)))
        grime = min(1.0, max(0.0, low * 0.62 + (n1 * 0.5 + 0.5) * 0.38))
        var = min(1.0, max(0.0, 0.5 + n2 * 0.5))
        col = (min(1.0, edge_val[v.index] * edge_scale), grime, var, ao_vals[v.index])
        if v.index < len(cols):
            cols[v.index] = col
    bm.free()
    if "Col" in me.color_attributes:
        me.color_attributes.remove(me.color_attributes["Col"])
    attr = me.color_attributes.new(name="Col", type="FLOAT_COLOR", domain="POINT")
    for i, c in enumerate(cols):
        if i < len(attr.data):
            attr.data[i].color = c
    try:
        me.color_attributes.active_color = attr
    except Exception:
        pass
    try:
        me.color_attributes.render_color_index = 0
    except Exception:
        pass
    me.update()


# Si és cert, `export_asset()` separa les cares coplanars que es trepitgen
# abans d'exportar el GLB (vegeu `resolve_coplanar_faces`). Els scripts dels
# kits amb z-fighting intern l'activen; la resta de kits no en surten afectats.
RESOLVE_COPLANAR_DEFAULT = False


def _face_axis_aligned(face, eps=0.9995, plane_tol=0.002):
    """Retorna (eix, signe, coordenada) si la cara és axis-aligned, o None."""
    n = face.normal
    axis = 0
    if abs(n[1]) > abs(n[0]) and abs(n[1]) >= abs(n[2]):
        axis = 1
    elif abs(n[2]) > abs(n[0]) and abs(n[2]) > abs(n[1]):
        axis = 2
    comp = n[axis]
    if abs(comp) < eps:
        return None
    coord = face.verts[0].co[axis] if len(face.verts) > 0 else 0.0
    for v in face.verts:
        if abs(v.co[axis] - coord) > plane_tol:
            return None
    return (axis, 1 if comp > 0.0 else -1, coord)


def resolve_coplanar_faces(obj, passes=16, offset=0.0038):
    """Separa cares axis-aligned coplanars que es trepitgen (z-fighting).

    El kit es construeix apilant peces amb `box()`: finestres, marcs, rètols,
    xapes i portes sovint comparteixen el mateix pla amb un altre material.
    Aquest pas detecta les cares coplanars amb la mateixa normal el
    rectangle de les quals es solapa i allunya la més petita (normalment el
    detall: vidre, marc, xapa) uns 3,8 mm al llarg de la seva normal. Al
    final es reescala cada eix perquè l'AABB del model quedi exactament com
    abans (el desplaçament no canvia la mida ni l'origen de l'asset) i les
    cares continuen sent axis-aligned; el GLB surt sense cares coplanars.
    """
    if obj is None or obj.type != "MESH":
        return 0
    me = obj.data
    old_min = [1e9, 1e9, 1e9]
    old_max = [-1e9, -1e9, -1e9]
    for v in me.vertices:
        for k in range(3):
            c = v.co[k]
            if c < old_min[k]:
                old_min[k] = c
            if c > old_max[k]:
                old_max[k] = c
    bm = bmesh.new()
    bm.from_mesh(me)
    plane_eps = 0.0006
    overlap_eps = 0.0012
    total_moved = 0
    for _ in range(max(1, int(passes))):
        bm.faces.ensure_lookup_table()
        bm.faces.index_update()
        bm.normal_update()
        groups = {}
        info = {}
        for f in bm.faces:
            aligned = _face_axis_aligned(f)
            if aligned is None:
                continue
            axis, sign, coord = aligned
            key = (axis, sign, int(round(coord / plane_eps)))
            u_axis = 1 if axis == 0 else 0
            v_axis = 2 if axis != 2 else 1
            us = [v.co[u_axis] for v in f.verts]
            vs = [v.co[v_axis] for v in f.verts]
            box = (min(us), max(us), min(vs), max(vs))
            area = max(0.0, (box[1] - box[0]) * (box[3] - box[2]))
            info[f.index] = (axis, sign, coord, box, area)
            groups.setdefault(key, []).append(f.index)
        to_move = {}
        moved_this_pass = set()
        for key, idxs in groups.items():
            if len(idxs) < 2:
                continue
            idxs_sorted = sorted(idxs, key=lambda k: info[k][3][0])
            for i in range(len(idxs_sorted)):
                ia = idxs_sorted[i]
                if ia in moved_this_pass:
                    continue
                aa = info[ia]
                for j in range(i + 1, len(idxs_sorted)):
                    ib = idxs_sorted[j]
                    if ib in moved_this_pass:
                        continue
                    ab = info[ib]
                    # Les caixes estan ordenades per min_u: si b comença
                    # després del final d'a, la resta ja no hi tocarà.
                    if ab[3][0] >= aa[3][1] - overlap_eps:
                        break
                    if ab[3][2] >= aa[3][3] - overlap_eps \
                            or ab[3][3] <= aa[3][2] + overlap_eps:
                        continue
                    # Solapament real de bossetes 2D (suficient per a caixes).
                    if aa[3][1] - ab[3][0] <= overlap_eps:
                        continue
                    # Movem la cara més petita (el detall queda per davant).
                    target = ib if ab[4] <= aa[4] else ia
                    if target in moved_this_pass:
                        continue
                    moved_this_pass.add(target)
                    to_move[target] = info[target]
                    if target == ia:
                        break
        if not to_move:
            break
        for fidx, data in to_move.items():
            axis, sign, coord, box, area = data
            f = bm.faces[fidx]
            normal = Vector((0.0, 0.0, 0.0))
            normal[axis] = float(sign) * offset
            for v in f.verts:
                v.co += normal
            total_moved += 1
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    if total_moved > 0:
        new_min = [1e9, 1e9, 1e9]
        new_max = [-1e9, -1e9, -1e9]
        for v in me.vertices:
            for k in range(3):
                c = v.co[k]
                if c < new_min[k]:
                    new_min[k] = c
                if c > new_max[k]:
                    new_max[k] = c
        scales = [1.0, 1.0, 1.0]
        for k in range(3):
            old_span = old_max[k] - old_min[k]
            new_span = new_max[k] - new_min[k]
            if new_span > 1e-9 and old_span > 1e-9:
                scales[k] = old_span / new_span
        if any(abs(s - 1.0) > 1e-6 for s in scales):
            for v in me.vertices:
                for k in range(3):
                    v.co[k] = old_min[k] + (v.co[k] - new_min[k]) * scales[k]
    me.update()
    return total_moved


def export_asset(obj, name, masks=True, resolve_coplanar=None, edge_scale=1.0):
    if resolve_coplanar is None:
        resolve_coplanar = RESOLVE_COPLANAR_DEFAULT
    if resolve_coplanar:
        moved = resolve_coplanar_faces(obj)
        if moved:
            print("COPLANAR %s | %d cares separades" % (name, moved))
            # Les màscares (AO, arestes) s'han de recalcular amb la geometria
            # ja separada.
    if masks:
        vertex_masks(obj, edge_scale)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    path = os.path.join(ROOT, name + ".glb")
    try:
        bpy.ops.export_scene.gltf(
            filepath=path, export_format="GLB", use_selection=True,
            export_apply=True, export_yup=True, export_materials="EXPORT",
            export_vertex_color="ACTIVE", export_normals=True,
            export_cameras=False, export_lights=False,
        )
    except TypeError:
        bpy.ops.export_scene.gltf(
            filepath=path, export_format="GLB", use_selection=True,
            export_apply=True, export_yup=True, export_materials="EXPORT",
            export_normals=True,
        )
    tris = sum(max(0, len(p.vertices) - 2) for p in obj.data.polygons)
    print("EXPORT %s | polys=%d tris=%d verts=%d mats=%d size=%.2fx%.2fx%.2f" % (
        name, len(obj.data.polygons), tris, len(obj.data.vertices),
        len(obj.data.materials), obj.dimensions.x, obj.dimensions.y, obj.dimensions.z))
    _STATE["objects"].append(obj)
    return obj


def finish_asset(parts, name, resolve_coplanar=None):
    obj = join(parts, name)
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    ensure_collection().objects.link(obj)
    export_asset(obj, name, resolve_coplanar=resolve_coplanar)
    return obj


def arrange_showroom(objects, spacing_x=7.0, cols=6, spacing_y=7.0):
    for i, obj in enumerate(objects):
        obj.location.x = (i % cols) * spacing_x
        obj.location.y = (i // cols) * spacing_y
        obj.location.z = 0.0
