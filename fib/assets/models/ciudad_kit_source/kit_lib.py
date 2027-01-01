"""Base del Kit Ciudad: registre de peces, col·lisions, ancoratges i exportació.

Davant de cada peça cap a -Y (Godot +Z), base a z = 0, metres. Les peces de façana
i de paret tenen l'origen al pla de paret.

Reutilitza els ajudants de façana, teulada i atrezzo d'El Raso i els dels mobles:
tots afegeixen a la mateixa llista `P`, i es poden barrejar en una sola peça.
"""
import json
import os
import sys
from math import cos, pi, radians, sin, tau  # noqa: F401
from random import Random  # noqa: F401

import bmesh
import bpy
from mathutils import Matrix, Vector  # noqa: F401
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
for _dir in ("", "../mansion_hero_source", "../furniture_source", "../raso_brutalist_source"):
    _path = os.path.normpath(os.path.join(HERE, _dir))
    if _path not in sys.path:
        sys.path.append(_path)
import mansion_builder_lib as L  # noqa: E402

MODELS = os.path.normpath(os.path.join(HERE, ".."))
# Prefix de les peces -> carpeta del kit. Ha de quadrar amb `CityKit.KITS`.
KITS = {"KC_": "ciudad_kit"}
KITS.update({p + "_": "ciutats/" + p.lower() for p in ("CDE", "HOR", "TEC", "SCO", "GRX", "VLC", "MZ", "ZGZ", "BCN")})
KITS.update({"HUT_": "hospital_universitari", "HOS_": "hospital_generic"})


def out_for(name):
    """Carpeta on va una peça segons el seu prefix."""
    return os.path.join(MODELS, *KITS[name.split("_")[0] + "_"].split("/"))


L.ROOT = out_for("KC_")
L.RESOLVE_COPLANAR_DEFAULT = False


class _Approx(dict):
    """A Blender només cal un color qualsevol; el material bo és el de Godot."""

    def __missing__(self, key):
        return ((0.35, 0.32, 0.27, 1), 0.7, 0.0)

    def __contains__(self, key):
        return True

    def get(self, key, default=None):
        return self[key]


L.MATERIALS = _Approx(L.MATERIALS)


def _fast_bevel(obj, width, segs):
    """El mateix bisell que el modificador, però amb bmesh: un edifici té centenars de
    caixes i cada operador de Blender torna a avaluar tota l'escena."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    edges = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0.0) > radians(25.0)]
    bmesh.ops.bevel(bm, geom=edges, offset=width, offset_type="OFFSET", segments=segs, profile=0.5,
                    affect="EDGES", clamp_overlap=True)
    bm.to_mesh(obj.data)
    bm.free()


def _fast_finish(obj, mat_name, bevel=0.0, segs=2, angle=35.0, name=None):
    if name:
        obj.name = name
    if bevel > 0.0:
        co = [v.co for v in obj.data.vertices]
        small = min(max(c[k] for c in co) - min(c[k] for c in co) for k in range(3))
        _fast_bevel(obj, min(bevel, max(0.0005, small * 0.45)), segs)
    L._shade(obj, angle)
    L._assign(obj, mat_name)
    L._link_to_export(obj)
    return obj


def _fast_box(size, loc=(0, 0, 0), rot=(0, 0, 0), mat_name="MAT_Stone", bevel=0.02, segs=2, angle=32.0, name="Box"):
    x, y, z = (s / 2 for s in size)
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata([(-x, -y, -z), (x, -y, -z), (x, y, -z), (-x, y, -z), (-x, -y, z), (x, -y, z), (x, y, z), (-x, y, z)], [],
                     [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
    obj = bpy.data.objects.new(name, mesh)
    obj.location, obj.rotation_euler = loc, rot
    bpy.context.scene.collection.objects.link(obj)
    return _fast_finish(obj, mat_name, bevel, segs, angle, name)


# Abans d'importar els altres mòduls, que agafen `box` pel nom.
L.box, L._finish_part = _fast_box, _fast_finish

import coplanar  # noqa: E402
import furn_lib  # noqa: E402
import pilot_facade  # noqa: E402
from furn_lib import (P, add, ball, bar, box, cushion, cyl, group, picture, pipe, ring, sheet, turn)  # noqa: E402,F401
from mansion_builder_lib import bar3, prism_xy, prism_xz  # noqa: E402,F401
from pilot_car import catmull, loft, new_object  # noqa: E402,F401
from pilot_facade import (arch, blind, fbox, flat, grille, place, railing, shutters, wall, window)  # noqa: E402,F401
from pilot_props import chunk, mound, tube  # noqa: E402,F401
from pilot_roof import chimney, gable_x, gable_y, hip, ridge, tiles, verge  # noqa: E402,F401

CATALOG = {}
_solids, _anchors = [], []


def asset(name, title, group, style, prop=False, budget=15000):
    """Registra una peça. `group`: edifici, ruina, modul, carrer, vehicle, infra, natura o interior.

    `style`: casco, ensanche, estacion, arrabal, rural, militar, comu, o el d'un kit de ciutat o
    de facció (cde, horda, tecnat, sindicat, granada, valencia, madrid, zaragoza, barcelona, terrassa). `prop`: peça
    petita (oclusió més marcada). La funció modela directament sobre `P`.
    """
    def deco(fn):
        assert name.split("_")[0] + "_" in KITS, name
        assert name not in CATALOG, "Nom repetit: " + name
        CATALOG[name] = {"fn": fn, "title": title, "group": group, "style": style, "prop": prop,
                         "budget": budget, "module": fn.__module__}
        return fn
    return deco


def solid(size, loc, yaw=0.0):
    """Caixa de col·lisió: mides i centre en coordenades de Blender, gir en graus."""
    _solids.append([round(v, 3) for v in (loc[0], loc[2], -loc[1], size[0], size[2], size[1], yaw)])


def anchor(kind, loc, yaw=0.0, w=0.0, h=0.0):
    """Punt útil per a Godot: `door` (amb ample i alt), `light`, `sign`, `smoke`, `npc`, `climb`, `balcony`, `rail`.

    `yaw` en graus: 0 mira al davant de la peça.
    """
    _anchors.append([kind] + [round(v, 3) for v in (loc[0], loc[2], -loc[1], yaw, w, h)])


def grow(k):
    """Engrandeix tot el que porta fet la peça, amb col·lisions i ancoratges. El que ha de quedar a mida de persona
    (llums, focs, lones) s'hi afegeix després."""
    for obj in P:
        obj.data.transform(Matrix.Scale(k, 4) @ obj.matrix_basis)
        obj.matrix_basis = Matrix.Identity(4)
    for s in _solids:
        s[:6] = [round(v * k, 3) for v in s[:6]]
    for a in _anchors:
        a[1:4] = [round(v * k, 3) for v in a[1:4]]
        a[5:7] = [round(v * k, 3) for v in a[5:7]]


def text(string, loc, height, mat, depth=0.02, rot=(pi / 2, 0, 0), align="CENTER", res=2, squeeze=1.0, font=None):
    """Lletres de volum (rètols, en castellà fora de Catalunya i València). Miren a -Y; `loc` és el centre de la base.

    `font`: fitxer de `assets/fonts/`; sense, la lletra de Blender."""
    curve = bpy.data.curves.new("Lletres", "FONT")
    curve.body, curve.align_x, curve.size = string, align, height / 0.69
    curve.extrude, curve.resolution_u = depth / 2, max(res, 2)  # amb menys, la O surt un rombe
    if font:
        curve.font = bpy.data.fonts.load(os.path.join(MODELS, "..", "fonts", font), check_existing=True)
    obj = bpy.data.objects.new("Lletres", curve)
    bpy.context.scene.collection.objects.link(obj)
    obj.location, obj.rotation_euler, obj.scale = loc, rot, (squeeze, 1, 1)
    bpy.context.view_layer.update()
    mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    out = bpy.data.objects.new("Lletres", mesh)
    out.matrix_world = obj.matrix_world.copy()
    bpy.data.objects.remove(obj)
    bpy.context.scene.collection.objects.link(out)
    # Tapes i costats surten sense soldar, i en unir la peça se'n podrien girar les cares de davant.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0002)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    out["lletres"] = True
    L._shade(out, 30.0)
    L._assign(out, mat)
    return add(out)


def corrugated(w, h, loc, mat, rot=(0, 0, 0), pitch=0.076, amp=0.009, rows=1, bend=0.0, thick=0.0015, seed=0):
    """Planxa ondulada dreta (pla XZ, mira a -Y), centrada a `loc`. `bend` la guerxa."""
    rng = Random(seed)
    a, b = rng.uniform(-1, 1), rng.uniform(-1, 1)
    n = max(4, int(w / pitch * 4))

    def fn(u, v):
        warp = bend * (a * (u - 0.5) * (v - 0.5) * 4 + b * sin(pi * u) * (v - 0.5))
        return ((u - 0.5) * w, amp * sin(tau * u * w / pitch) + warp, (v - 0.5) * h)
    obj = sheet(fn, n, rows, thick, mat, 60.0)
    obj.location, obj.rotation_euler = loc, rot
    bpy.context.view_layer.update()
    return obj


TOUCH = 0.02


def loose_parts(parts):
    """Grups de peces que no toquen ni el terra ni la massa principal: [(mínim, màxim)]."""
    bpy.context.view_layer.update()
    data = []
    for part in parts:
        co = [part.matrix_world @ v.co for v in part.data.vertices]
        lo, hi = [min(c[k] for c in co) for k in range(3)], [max(c[k] for c in co) for k in range(3)]
        data.append((lo, hi, co, BVHTree.FromPolygons(co, [q.vertices[:] for q in part.data.polygons])))
    boss = list(range(len(data)))

    def find(i):
        while boss[i] != i:
            boss[i] = boss[boss[i]]
            i = boss[i]
        return i

    def near(a, b):
        if a[3].overlap(b[3]):
            return True
        return any(q[3].find_nearest(v, TOUCH)[0] is not None for p, q in ((a, b), (b, a)) for v in p[2][::max(1, len(p[2]) // 400)])
    order = sorted(range(len(data)), key=lambda i: data[i][0][0])
    for n, i in enumerate(order):
        a = data[i]
        for j in order[n + 1:]:
            b = data[j]
            if b[0][0] > a[1][0] + TOUCH:
                break
            if all(b[0][k] <= a[1][k] + TOUCH and a[0][k] <= b[1][k] + TOUCH for k in (1, 2)) and find(i) != find(j) and near(a, b):
                boss[find(i)] = find(j)
    groups = {}
    for i, d in enumerate(data):
        g = groups.setdefault(find(i), [list(d[0]), list(d[1])])
        for k in range(3):
            g[0][k], g[1][k] = min(g[0][k], d[0][k]), max(g[1][k], d[1][k])
    main = max(groups.values(), key=lambda g: sum((g[1][k] - g[0][k]) ** 2 for k in range(3)))
    return [g for g in groups.values() if g is not main and g[0][2] > 0.03]


def _unstack(parts, gap):
    # Molts rètols perden la cara de darrere per estalviar triangles: són malles obertes, i
    # sense dir cap on miren `L.join` en giraria algunes.
    for part in parts:
        if part.get("lletres") and part.data.attributes.get(L.FACING) is None:
            layer = part.data.attributes.new(L.FACING, "FLOAT_VECTOR", "FACE")
            for i, poly in enumerate(part.data.polygons):
                layer.data[i].vector = poly.normal
    left = coplanar.separate(parts, gap)
    if left:
        print("AVIS: %d parelles de peces encara comparteixen pla" % left)


def build(name):
    """Modela, exporta el GLB i torna l'entrada del catàleg."""
    spec = CATALOG[name]
    L.new_scene()
    L.ROOT = out_for(name)
    os.makedirs(os.path.join(L.ROOT, "catalog"), exist_ok=True)
    furn_lib.start()
    _solids.clear()
    _anchors.clear()
    L.AO_MIN_VALUE = 0.55 if spec["prop"] else 0.68
    spec["fn"]()
    for lo, hi in loose_parts(P)[:8]:
        print("AVIS %s: peça solta entre (%.2f, %.2f, %.2f) i (%.2f, %.2f, %.2f)" % (name, *lo, *hi))
    obj = pilot_facade.finish(list(P), name, 0.002 if spec["prop"] else 0.004, _unstack)
    tris = sum(len(q.vertices) - 2 for q in obj.data.polygons)
    co = [v.co for v in obj.data.vertices]
    lo, hi = [min(c[k] for c in co) for k in range(3)], [max(c[k] for c in co) for k in range(3)]
    mats = len({q.material_index for q in obj.data.polygons})
    if tris > spec["budget"]:
        print("AVIS %s: %d triangles (pressupost %d)" % (name, tris, spec["budget"]))
    if lo[2] < -1.0:
        print("AVIS %s: baixa fins a z = %.2f" % (name, lo[2]))
    for s in _solids:
        for k, c, half in ((0, s[0], s[3] / 2), (2, s[1], s[4] / 2), (1, -s[2], s[5] / 2)):
            if s[6] % 180 == 0 and (c - half < lo[k] - 0.05 or c + half > hi[k] + 0.05):
                print("AVIS %s: una col·lisió surt del model per l'eix %s: %s" % (name, "xyz"[k], s))
    if not _solids:
        print("AVIS %s: sense col·lisions" % name)
    print("KIT %s | %d tris | %d materials | %.2f x %.2f x %.2f m" % (name, tris, mats, *(hi[k] - lo[k] for k in range(3))))
    return {"title": spec["title"], "group": spec["group"], "style": spec["style"], "tris": tris,
            "min": [round(lo[0], 3), round(lo[2], 3), round(-hi[1], 3)],
            "size": [round(hi[0] - lo[0], 3), round(hi[2] - lo[2], 3), round(hi[1] - lo[1], 3)],
            "solids": list(map(list, _solids)), "anchors": list(map(list, _anchors))}


def save_catalog(module, entries):
    """Actualitza `<kit>/catalog/<mòdul>.json` amb les peces refetes."""
    path = os.path.join(out_for(next(iter(entries))), "catalog", module + ".json")
    data = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}
    data.update(entries)
    data = {k: data[k] for k in sorted(data) if k in CATALOG}
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("{\n" + ",\n".join("%s: %s" % (json.dumps(k), json.dumps(v, ensure_ascii=False)) for k, v in data.items()) + "\n}\n")
