"""Eines de modelatge i cuita per a les armes en primera persona.

No reaprofita `mansion_builder_lib`: aquella llibreria deixa malles sense UV amb
màscares de vèrtex per al shader triplanar de l'edificació. Una arma ocupa la
pantalla sencera i necessita UV i textures pròpies cuites, on el desgast segueix
les arestes reals de cada peça.

Eixos: Blender X = Godot X, Blender +Y = Godot -Z (cap on apunta) i Blender Z =
Godot Y (amunt). Unitats en metres.
"""
import math
import os

import bpy
import bmesh
from mathutils import Matrix, Vector

from weapon_materials import make_material, output_mode

SMOOTH_ANGLE = math.radians(38.0)
PARTS = []
PIECES = []   # noms de les peces mòbils, per ordre (0 = cos de l'arma)


# --- Escena i objectes -------------------------------------------------------

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    PARTS.clear()
    PIECES.clear()


def _object(name, bm, mat, bevel=0.0, segs=2, limit=30.0):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    me.materials.append(make_material(mat))
    obj["bevel"] = bevel
    obj["segs"] = segs
    obj["limit"] = limit
    PARTS.append(obj)
    return obj


def _apply(obj):
    """Aplica els modificadors avaluant la malla (sense operadors de context)."""
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(obj.evaluated_get(dg), depsgraph=dg)
    obj.modifiers.clear()
    old = obj.data
    obj.data = me
    bpy.data.meshes.remove(old)


def cut(obj, *cutters):
    """Resta volums tancats; els ganivets desapareixen de l'arma."""
    for c in cutters:
        mod = obj.modifiers.new("cut", "BOOLEAN")
        mod.operation = "DIFFERENCE"
        mod.solver = "EXACT"
        mod.object = c
        # Les cares tallades queden amb el material de la peça.
        c.data.materials.clear()
        c.data.materials.append(obj.data.materials[0])
    _apply(obj)
    for c in cutters:
        PARTS.remove(c)
        bpy.data.objects.remove(c)
    return obj


def place(obj, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Mou i gira (graus) una peça al voltant de l'origen."""
    m = Matrix.Translation(loc)
    for axis, deg in zip("XYZ", rot):
        m = m @ Matrix.Rotation(math.radians(deg), 4, axis)
    obj.data.transform(m)
    return obj


def mirror_x(fn, *args, **kw):
    """Crida `fn(sx, ...)` per als dos costats."""
    return [fn(sx, *args, **kw) for sx in (-1.0, 1.0)]


# --- Perfils -----------------------------------------------------------------

def rounded(points, seg=5):
    """Polígon 2D amb cantonades arrodonides: (a, b) viva o (a, b, radi)."""
    out = []
    n = len(points)
    for i, p in enumerate(points):
        cur = Vector(p[:2])
        r = p[2] if len(p) > 2 else 0.0
        if r <= 0.0:
            out.append(tuple(cur))
            continue
        a = (Vector(points[i - 1][:2]) - cur)
        b = (Vector(points[(i + 1) % n][:2]) - cur)
        la, lb = a.length, b.length
        a.normalize()
        b.normalize()
        ang = a.angle(b)
        t = min(r / math.tan(ang * 0.5), la * 0.49, lb * 0.49)
        r = t * math.tan(ang * 0.5)
        center = cur + (a + b).normalized() * (r / math.sin(ang * 0.5))
        va = cur + a * t - center
        vb = cur + b * t - center
        sweep = va.angle_signed(vb)
        steps = max(2, int(round(seg * abs(sweep) / (math.pi * 0.5))) + 1)
        for k in range(steps + 1):
            # angle_signed és horari: el signe es canvia en girar.
            ang_k = -sweep * k / steps
            out.append((center.x + va.x * math.cos(ang_k) - va.y * math.sin(ang_k),
                        center.y + va.x * math.sin(ang_k) + va.y * math.cos(ang_k)))
    clean = []
    for p in out:
        if not clean or (Vector(p) - Vector(clean[-1])).length > 1e-5:
            clean.append(p)
    if (Vector(clean[0]) - Vector(clean[-1])).length <= 1e-5:
        clean.pop()
    return clean


def rect(a0, a1, b0, b1, r=0.0):
    return [(a0, b0, r), (a1, b0, r), (a1, b1, r), (a0, b1, r)]


def ngon(n, radius, phase=0.0, center=(0, 0)):
    return [(center[0] + radius * math.cos(phase + math.tau * k / n),
             center[1] + radius * math.sin(phase + math.tau * k / n)) for k in range(n)]


_AXES = {
    "x": lambda a, b, h: (h, a, b),   # perfil (y, z)
    "y": lambda a, b, h: (a, h, b),   # perfil (x, z)
    "z": lambda a, b, h: (a, b, h),   # perfil (x, y)
}


def prism(name, profile, axis, lo, hi, mat, bevel=0.0, segs=2, seg=5, limit=30.0):
    """Extrudeix un perfil 2D arrodonit al llarg d'un eix."""
    pts = rounded(profile, seg)
    f = _AXES[axis]
    bm = bmesh.new()
    a = [bm.verts.new(f(p[0], p[1], lo)) for p in pts]
    b = [bm.verts.new(f(p[0], p[1], hi)) for p in pts]
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((a[i], a[j], b[j], b[i]))
    bm.faces.new(a)
    bm.faces.new(b)
    return _object(name, bm, mat, bevel, segs, limit)


def box(name, size, loc, mat, bevel=0.0, rot=(0, 0, 0), segs=2):
    sx, sy, sz = (s * 0.5 for s in size)
    o = prism(name, rect(-sx, sx, -sy, sy), "z", -sz, sz, mat, bevel, segs)
    return place(o, loc, rot)


# --- Superfícies de revolució, tubs i lofts -----------------------------------

def _rings(name, rings, mat, cap=True, closed=False, bevel=0.0, limit=30.0):
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in ring] for ring in rings]
    n = len(rings[0])
    pairs = list(zip(vs[:-1], vs[1:]))
    if closed:
        pairs.append((vs[-1], vs[0]))
    for ra, rb in pairs:
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((ra[i], ra[j], rb[j], rb[i]))
    if cap and not closed:
        bm.faces.new(vs[0])
        bm.faces.new(vs[-1])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    return _object(name, bm, mat, bevel, 2, limit)


def lathe(name, profile, mat, loc=(0, 0, 0), axis="y", segs=32, bevel=0.0):
    """Revoluciona [(radi, alçada)...]. Per foradar, el perfil torna endins."""
    rings = []
    f = _AXES[axis]
    for r, h in profile:
        r = max(r, 0.0)
        ring = [Vector(f(r * math.cos(math.tau * k / segs),
                         r * math.sin(math.tau * k / segs), h)) + Vector(loc)
                for k in range(segs)]
        rings.append(ring)
    cap = profile[0][0] > 1e-6 or profile[-1][0] > 1e-6
    return _rings(name, rings, mat, cap=cap, bevel=bevel)


def spline(points, per=8):
    """Catmull-Rom pels punts donats."""
    p = [Vector(q) for q in points]
    p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
    out = []
    for i in range(1, len(p) - 2):
        for k in range(per):
            t = k / per
            a, b, c, d = p[i - 1], p[i], p[i + 1], p[i + 2]
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t
                              + (3 * b - a - 3 * c + d) * t ** 3))
    out.append(p[-2])
    return out


def frames(path, up=(1, 0, 0)):
    """Marcs de transport paral·lel: evita que el tub es retorci."""
    n = len(path)
    tang = [(path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized() for i in range(n)]
    u = Vector(up)
    if abs(u.normalized().dot(tang[0])) > 0.95:
        u = Vector((0, 0, 1)) if abs(tang[0].z) < 0.9 else Vector((0, 1, 0))
    u = (u - tang[0] * u.dot(tang[0])).normalized()
    out = []
    for i in range(n):
        if i:
            u = tang[i - 1].rotation_difference(tang[i]) @ u
            u = (u - tang[i] * u.dot(tang[i])).normalized()
        out.append((path[i], u, tang[i].cross(u), tang[i]))
    return out


def tube(name, path, r, mat, segs=12, up=(1, 0, 0), closed=False, flat=1.0, section=None):
    """Tub per un camí. `r` pot ser una llista; `section(i, n)` dona un perfil propi."""
    path = [Vector(p) for p in path]
    rings = []
    for i, (c, u, v, _t) in enumerate(frames(path, up)):
        rad = r[i] if isinstance(r, (list, tuple)) else r
        if section is not None:
            prof = section(i, len(path))
        else:
            prof = [(rad * math.cos(math.tau * k / segs),
                     rad * flat * math.sin(math.tau * k / segs)) for k in range(segs)]
        rings.append([c + u * a + v * b for a, b in prof])
    return _rings(name, rings, mat, closed=closed)


def superellipse(hu, hv, e=2.0, n=28):
    out = []
    for k in range(n):
        a = math.tau * k / n
        c, s = math.cos(a), math.sin(a)
        out.append((hu * math.copysign(abs(c) ** (2 / e), c),
                    hv * math.copysign(abs(s) ** (2 / e), s)))
    return out


class Loft:
    """Cos de seccions superel·líptiques; serveix també per embolicar-hi cinta.

    Cada secció és (centre, mig ample X, mig fons, exponent). Els plans de les
    seccions són perpendiculars al camí dels centres.
    """

    def __init__(self, sections, up=(1, 0, 0), per=6):
        self.c = spline([s[0] for s in sections], per)
        vals = spline([(s[1], s[2], s[3]) for s in sections], per)
        self.hu = [v[0] for v in vals]
        self.hv = [v[1] for v in vals]
        self.e = [max(1.6, v[2]) for v in vals]
        self.f = frames(self.c, up)

    def mesh(self, name, mat, n=32, bevel=0.0):
        rings = []
        for i, (c, u, v, _t) in enumerate(self.f):
            rings.append([c + u * a + v * b
                          for a, b in superellipse(self.hu[i], self.hv[i], self.e[i], n)])
        return _rings(name, rings, mat, bevel=bevel, limit=50.0)

    def at(self, t, ang, off=0.0):
        """Punt de la superfície a l'alçada t (0..1) i angle, separat `off`."""
        x = min(max(t, 0.0), 1.0) * (len(self.f) - 1)
        i = min(int(x), len(self.f) - 2)
        k = x - i
        def pt(j):
            c, u, v, _t = self.f[j]
            cs, sn = math.cos(ang), math.sin(ang)
            a = (self.hu[j] + off) * math.copysign(abs(cs) ** (2 / self.e[j]), cs)
            b = (self.hv[j] + off) * math.copysign(abs(sn) ** (2 / self.e[j]), sn)
            return c + u * a + v * b
        return pt(i).lerp(pt(i + 1), k)

    def wrap(self, name, mat, t0, t1, turns, thick=0.0012, overlap=1.18, steps=26, wobble=0.0):
        """Cinta enrotllada en hèlix, amb cada volta muntada sobre l'anterior."""
        total = int(turns * steps)
        pitch = (t1 - t0) / turns
        half = pitch * overlap * 0.5
        rings = []
        for i in range(total + 1):
            ang = math.tau * i / steps
            mid = t0 + (t1 - t0) * i / total
            mid += wobble * pitch * math.sin(ang * 0.37 + 1.3)
            lo = min(max(mid - half, 0.0), 1.0)
            hi = min(max(mid + half, 0.0), 1.0)
            # La vora de sota queda enfonsada i la de sobre, muntada.
            rings.append([self.at(lo, ang, -thick * 0.6), self.at(lo, ang, thick * 0.35),
                          self.at((lo + hi) * 0.5, ang, thick * 0.85),
                          self.at(hi, ang, thick * 1.55), self.at(hi, ang, -thick * 0.6)])
        return _rings(name, rings, mat)


def cylinder_loft(p0, p1, r0, r1=None):
    r1 = r0 if r1 is None else r1
    a, b = Vector(p0), Vector(p1)
    return Loft([(a.lerp(b, k / 3), r0 + (r1 - r0) * k / 3, r0 + (r1 - r0) * k / 3, 2.0)
                 for k in range(4)])


def helix(name, p0, p1, radius, wire, turns, mat, steps=20, segs=8, ends=0.0, radius1=None):
    """Molla o bobina entre dos punts. `ends` és el tros de volta plana a cada cap."""
    a, b = Vector(p0), Vector(p1)
    axis = (b - a).normalized()
    u = axis.orthogonal().normalized()
    v = axis.cross(u)
    total = int((turns + ends * 2) * steps)
    pts = []
    for i in range(total + 1):
        turn = i / steps
        k = min(max((turn - ends) / max(turns, 1e-6), 0.0), 1.0)
        rad = radius if radius1 is None else radius + (radius1 - radius) * k
        ang = math.tau * turn
        pts.append(a.lerp(b, k) + u * rad * math.cos(ang) + v * rad * math.sin(ang))
    return tube(name, pts, wire, mat, segs=segs)


def ring(name, center, normal, radius, wire, mat, steps=32, segs=10):
    n = Vector(normal).normalized()
    u = n.orthogonal().normalized()
    v = n.cross(u)
    c = Vector(center)
    pts = [c + u * radius * math.cos(math.tau * k / steps) + v * radius * math.sin(math.tau * k / steps)
           for k in range(steps)]
    rings = []
    for k, p in enumerate(pts):
        out = (p - c).normalized()
        rings.append([p + out * wire * math.cos(math.tau * s / segs) + n * wire * math.sin(math.tau * s / segs)
                      for s in range(segs)])
    return _rings(name, rings, mat, closed=True)


def orient(obj, loc, normal, spin=0.0):
    """Porta una peça feta sobre +Z a `loc` mirant cap a `normal`."""
    q = Vector((0, 0, 1)).rotation_difference(Vector(normal).normalized())
    m = Matrix.Translation(loc) @ q.to_matrix().to_4x4() @ Matrix.Rotation(math.radians(spin), 4, "Z")
    obj.data.transform(m)
    return obj


def screw(loc, normal, r, mat, spin=20.0, dome=0.35, segs=24):
    """Cap de cargol bombat amb ranura de debò; neix una mica enfonsat."""
    h = r * 0.55
    prof = [(0, -h), (r, -h), (r, h * 0.35), (r * 0.86, h * 0.35 + r * dome * 0.5),
            (r * 0.5, h * 0.35 + r * dome * 0.85), (0, h * 0.35 + r * dome)]
    head = lathe("screw", prof, mat, axis="z", segs=segs)
    slot = box("slot", (r * 2.4, r * 0.26, r * 0.7), (0, 0, h * 0.35 + r * dome), mat)
    cut(head, slot)
    return orient(head, loc, normal, spin)


def hexbolt(loc, normal, r, h, mat, spin=0.0, washer=None):
    out = [orient(prism("hex", ngon(6, r), "z", -h * 0.3, h, mat, bevel=r * 0.10), loc, normal, spin)]
    if washer:
        out.append(orient(lathe("washer", [(0, -h * 0.3), (r * 1.45, -h * 0.3), (r * 1.45, h * 0.2),
                                           (0, h * 0.2)], washer, axis="z", segs=24), loc, normal))
    return out


def weld(path, r, mat="weld", per=9):
    """Cordó de soldadura: tub que s'infla i es desinfla a cada gota."""
    pts = [Vector(p) for p in path]
    length = sum((b - a).length for a, b in zip(pts, pts[1:]))
    drops = max(3, int(length / (r * 1.25)))
    n = drops * 4
    out, rad = [], []
    for i in range(n + 1):
        d = length * i / n
        for a, b in zip(pts, pts[1:]):
            seg = (b - a).length
            if d <= seg + 1e-9:
                out.append(a.lerp(b, d / seg))
                break
            d -= seg
        else:
            out.append(pts[-1].copy())
        rad.append(r * (0.93 + 0.07 * abs(math.sin(math.pi * i / 4 + 0.4)))
                   * (0.95 + 0.06 * math.sin(i * 0.7)))
    return tube("weld", out, rad, mat, segs=per)


def text(body, size, loc, rot, mat, depth=0.00025):
    """Marcatge en relleu molt fi (Castellà: és un rètol físic d'El Raso)."""
    cu = bpy.data.curves.new("text", "FONT")
    cu.body = body
    cu.size = size
    cu.extrude = depth
    cu.align_x = "CENTER"
    cu.align_y = "CENTER"
    cu.resolution_u = 2
    tmp = bpy.data.objects.new("text", cu)
    bpy.context.scene.collection.objects.link(tmp)
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(dg))
    bpy.data.objects.remove(tmp)
    bm = bmesh.new()
    bm.from_mesh(me)
    bpy.data.meshes.remove(me)
    return place(_object("text", bm, mat), loc, rot)


# --- Tancament: bisells, unió, UV, cuita i exportació --------------------------

def finish(name):
    for obj in PARTS:
        if obj["bevel"] > 0.0:
            mod = obj.modifiers.new("bevel", "BEVEL")
            mod.width = obj["bevel"]
            mod.segments = obj["segs"]
            mod.limit_method = "ANGLE"
            mod.angle_limit = math.radians(obj["limit"])
            mod.use_clamp_overlap = True
            _apply(obj)
        me = obj.data
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=2e-6)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=2e-6)
        bm.to_mesh(me)
        bm.free()
        me.shade_smooth()
        me.set_sharp_from_angle(angle=SMOOTH_ANGLE)
        # Les peces mòbils (`obj["piece"]`) s'exporten com a objecte a part.
        if "piece" in obj:
            if obj["piece"] not in PIECES:
                PIECES.append(obj["piece"])
            attr = me.attributes.new("piece", "INT", "FACE")
            for d in attr.data:
                d.value = PIECES.index(obj["piece"]) + 1
    bpy.ops.object.select_all(action="DESELECT")
    for obj in PARTS:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = PARTS[0]
    bpy.ops.object.join()
    obj = bpy.context.view_layer.objects.active
    obj.name = name
    obj.data.name = name
    tri = obj.modifiers.new("tri", "TRIANGULATE")
    tri.keep_custom_normals = True
    wn = obj.modifiers.new("wn", "WEIGHTED_NORMAL")
    wn.keep_sharp = True
    _apply(obj)
    return obj


def unwrap(obj, size):
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.0,
                             area_weight=0.3, correct_aspect=True, scale_to_bounds=False)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(rotate=True, margin_method="FRACTION", margin=4.0 / size,
                            shape_method="AABB")
    bpy.ops.object.mode_set(mode="OBJECT")


def setup_cycles(samples):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.use_denoising = False
    prefs = bpy.context.preferences.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA", "HIP", "ONEAPI"):
        try:
            prefs.compute_device_type = kind
        except TypeError:
            continue
        prefs.get_devices()
        gpu = [d for d in prefs.devices if d.type == kind]
        if gpu:
            for d in prefs.devices:
                d.use = d.type == kind
            scene.cycles.device = "GPU"
            break


# Mode de cuita: (sufix, tipus de Cycles, sRGB, mostres).
BAKES = {
    "albedo": ("EMIT", True, 24),
    "orm": ("EMIT", False, 24),
    "normal": ("NORMAL", False, 16),
    "emission": ("EMIT", True, 4),
}


def bake(obj, out_dir, size, emissive=False):
    os.makedirs(out_dir, exist_ok=True)
    scene = bpy.context.scene
    for kind, (pass_type, srgb, samples) in BAKES.items():
        if kind == "emission" and not emissive:
            continue
        setup_cycles(samples)
        img = bpy.data.images.new(kind, size, size, alpha=False, float_buffer=False)
        img.colorspace_settings.name = "sRGB" if srgb else "Non-Color"
        for slot in obj.data.materials:
            output_mode(slot, kind)
            nt = slot.node_tree
            node = nt.nodes.get("BakeTarget") or nt.nodes.new("ShaderNodeTexImage")
            node.name = "BakeTarget"
            node.image = img
            nt.nodes.active = node
        scene.render.bake.margin = 8
        scene.render.bake.use_clear = True
        bpy.ops.object.bake(type=pass_type)
        img.file_format = "WEBP"
        img.filepath_raw = os.path.join(out_dir, "%s_%s.webp" % (obj.name, kind))
        img.save(quality=95)


def separate(obj):
    """Un objecte per peça mòbil. Les peces són illes: les normals no canvien."""
    attr = obj.data.attributes.get("piece")
    if attr is None:
        return [obj]
    values = {d.value for d in attr.data}
    out = []
    for value in sorted(values):
        part = obj.copy()
        part.data = obj.data.copy()
        bpy.context.scene.collection.objects.link(part)
        bm = bmesh.new()
        bm.from_mesh(part.data)
        layer = bm.faces.layers.int["piece"]
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if f[layer] != value], context="FACES")
        bm.to_mesh(part.data)
        bm.free()
        part.data.attributes.remove(part.data.attributes["piece"])
        out.append((value, part))
    name = obj.name
    bpy.data.objects.remove(obj)
    for value, part in out:
        part.name = part.data.name = name if value == 0 else PIECES[value - 1]
    return [part for _v, part in out]


def export(obj, path, prepare=None, done=()):
    """Un sol material amb nom propi: les textures les hi posa Godot. `done` són
    peces d'una partició anterior, que s'exporten tal com estan."""
    me = obj.data
    me.materials.clear()
    mat_name = "MAT_Weapon_" + obj.name   # en partir un GLB cuit ja hi és
    me.materials.append(bpy.data.materials.get(mat_name) or bpy.data.materials.new(mat_name))
    for poly in me.polygons:
        poly.material_index = 0
    parts = separate(obj)
    if prepare:
        prepare(parts)
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts + list(done):
        part.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True,
        export_apply=False, export_normals=True, export_tangents=True, export_texcoords=True,
        export_materials="EXPORT", export_animations=False, export_skins=False,
        export_morph=False)


def preview(obj, path, view=(1.0, -0.15, 0.25), up="Z", res=(1100, 619), zoom=1.0, center=None):
    """Render ràpid per revisar la forma abans de coure."""
    scene = bpy.context.scene
    setup_cycles(12)
    scene.cycles.use_denoising = True
    for m in obj.data.materials:
        output_mode(m, "render")
    pts = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    mid = sum(pts, Vector()) / 8 if center is None else Vector(center)
    world = scene.world or bpy.data.worlds.new("w")
    scene.world = world
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.32, 0.33, 0.36, 1)
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    scene.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    size = max((max(p[i] for p in pts) - min(p[i] for p in pts)) for i in range(3))
    d = Vector(view).normalized()
    height = max(p.dot(d.to_track_quat("Z", "Y") @ Vector((0, 1, 0))) for p in pts) \
        - min(p.dot(d.to_track_quat("Z", "Y") @ Vector((0, 1, 0))) for p in pts)
    cam.data.ortho_scale = max(size, 0 if up != "Z" else height * res[0] / res[1]) * 1.08 / zoom
    cam.location = mid + d * 2.0
    cam.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
    if up != "Z":  # armes altes: estirades al quadre
        q = d.to_track_quat("Z", "Y").to_matrix().to_4x4() @ Matrix.Rotation(math.pi / 2, 4, "Z")
        cam.rotation_euler = q.to_euler()
    lights = []
    for loc, energy, sz in (((1.2, 0.6, 1.4), 26, 0.5), ((-1.3, -0.8, 0.9), 14, 0.9), ((0.4, -1.5, -0.6), 6, 1.0)):
        ld = bpy.data.lights.new("l", "AREA")
        ld.energy = energy
        ld.size = sz
        lo = bpy.data.objects.new("l", ld)
        lo.location = mid + Vector(loc)
        lo.rotation_euler = Vector(loc).to_track_quat("Z", "Y").to_euler()
        scene.collection.objects.link(lo)
        lights.append(lo)
    scene.camera = cam
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.filepath = path
    scene.render.image_settings.file_format = "PNG"
    bpy.ops.render.render(write_still=True)
    for o in lights + [cam]:
        bpy.data.objects.remove(o)
