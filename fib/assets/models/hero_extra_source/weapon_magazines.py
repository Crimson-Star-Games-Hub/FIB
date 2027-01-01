"""Peces mòbils de les armes (carregador, corredora, forrellat...) i munició solta.

`build_weapons.py` marca les peces en muntar l'arma i `weapon_lib.export` els
exporta com a objecte a part, amb el mateix material i les mateixes textures.

Per partir un GLB ja cuit sense tornar a coure res:
  blender -b --factory-startup --python build_weapons.py -- <arma...> --split=1
"""
import math

import bmesh
import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree

import weapon_lib as W
from weapon_lib import box, lathe

MAGAZINE = "Magazine"
CYLINDER = "Cylinder"   # tambor del revòlver, que s'obre cap a l'esquerra
# Noms de peça i regió (y mín, y màx, z màx) que formen el carregador.
PARTS = {
    "pistola_plom": (("mag",), (-.08, .0, -.08)),
    "glock_17": (("mag",), (-.08, .01, -.08)),
    "colt_1911": (("mag",), (-.08, .01, -.08)),
    "uzi": (("mag", "foot", "wit"), (-.03, .03, -.06)),
    "mp5": (("mag", "rib", "foot"), (.08, .16, .03)),
    "ak47": (("mag", "rib", "foot"), (.07, .20, .03)),
    "m4a1": (("mag", "rib", "foot"), (.07, .17, .02)),
    "cetme_c": (("mag", "rib", "foot"), (.08, .17, .02)),
    "dragunov_svd": (("mag", "rib", "foot"), (.08, .17, .03)),
    "colt_python": (("cyl", "round"), (.01, .07, .07)),
    "taser_x26": (("cart", "door", "clip", "contact", "probe"), (.09, .14, .07)),
}
# Mecanismes que `WeaponMechanism` mou al joc: noms exactes de cada peça.
MECHANISMS = {
    "pistola_plom": {"Slide": "slide filet filet.001 bushing plug extractor rear dot dot.001 front dotf text",
                     "Hammer": "hammer"},
    "glock_17": {"Slide": "slide rod extractor plate rear front text text.001"},
    "colt_1911": {"Slide": "slide bushing rod rear front text", "Hammer": "hammer"},
    "colt_python": {"Hammer": "hammer"},
    "pistola_casolana": {"Bolt": "bolt handle knob"},
    "uzi": {"Bolt": "bolt", "Handle": "knob"},
    "mp5": {"Bolt": "bolt", "Handle": "cock"},
    "ak47": {"Bolt": "carrier charge"},
    "m4a1": {"Bolt": "bolt"},
    "cetme_c": {"Bolt": "bolt", "Handle": "cock"},
    # La PSO-1 surt a part perquè al banc es pugui canviar per una altra mira.
    "dragunov_svd": {"Bolt": "carrier charge",
                     "Optic": "scope lensf eyecup lensr turret turret.001 mount saddle screw text"},
    "mauser_m43": {"Bolt": "rod.001 bh knob", "Sleeve": "claw shroud rod.002 safety"},
    "winchester_94": {"Lever": "guard guard.001", "Bolt": "bolt", "Hammer": "hammer"},
    "remington_870": {"Pump": "pump bar bar.001", "Bolt": "bolt"},
    "escopeta_rovell": {"Barrels": "barrel barrel.001 rib rib2 bead fore check check.001 tip escut screw.007 "
                                   "wire wire.001 wire.002 twist"},
}
# Tram que va dins del puny i no es veu amb l'arma muntada: (y, z) de baix i de
# dalt, mig ample i mig fons.
HIDDEN_BODY = {
    "pistola_plom": ((-.0290, -.0930), (-.0120, -.0200), .0068, .0140),
    "glock_17": ((-.0225, -.0830), (-.0070, -.0150), .0085, .0145),
    "colt_1911": ((-.0205, -.0840), (-.0080, -.0150), .0066, .0145),
    "uzi": ((.0, -.0720), (.0, -.0150), .0100, .0155),
}


def tag(key):
    """Marca les peces mòbils de l'arma acabada de muntar."""
    by_name = {obj.name: obj for obj in W.PARTS}
    for piece, parts in MECHANISMS.get(key, {}).items():
        for part in parts.split():
            by_name[part]["piece"] = piece
    if key not in PARTS:
        return
    names, (y0, y1, z1) = PARTS[key]
    for obj in W.PARTS:
        if obj.name.split(".")[0] not in names:
            continue
        ys = [v.co.y for v in obj.data.vertices]
        if min(ys) >= y0 and max(ys) <= y1 and max(v.co.z for v in obj.data.vertices) <= z1:
            obj["piece"] = CYLINDER if key == "colt_python" else MAGAZINE


def split(key, path):
    """Parteix el GLB cuit comparant-lo amb la geometria marcada. Si ja s'havia
    partit, només en treu les peces noves. Retorna (cos, peces ja partides)."""
    tagged = bpy.context.view_layer.objects.active
    me = tagged.data
    piece = me.attributes["piece"].data
    kd = KDTree(len(me.polygons))
    for p in me.polygons:
        kd.insert(tagged.matrix_world @ p.center, p.index)
    kd.balance()
    name = tagged.name
    bpy.data.objects.remove(tagged)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.selected_objects if o.type == "MESH"]
    obj = next(o for o in meshes if o.name.split(".")[0] == name)
    done = [o for o in meshes if o != obj]
    old = {W.PIECES.index(o.name) + 1 for o in done}
    attr = obj.data.attributes.new("piece", "INT", "FACE")
    worst, count = 0.0, 0
    for p in obj.data.polygons:
        _co, index, dist = kd.find(obj.matrix_world @ p.center)
        # Les cares planes del cos poden sortir triangulades diferent segons la
        # versió de Blender: només compta l'error de les peces que se separen.
        if piece[index].value > 0:
            worst = max(worst, dist)
        attr.data[p.index].value = piece[index].value
        count += piece[index].value > 0
    expected = sum(d.value > 0 and d.value not in old for d in piece)
    print("[peces] %s: %d de %d triangles, error %.6f m" % (name, count, expected, worst))
    if worst > 1e-4 or count != expected:
        raise RuntimeError("La malla cuita no correspon al constructor")
    obj.name = name
    return obj, done


def add_hidden_body(key, mag):
    """Afegeix el cos que va dins del puny. Agafa un bocí llis de la textura."""
    if key not in HIDDEN_BODY:
        return
    low, top, hx, hy = HIDDEN_BODY[key]
    low, top = (Vector((0, *p)) for p in (low, top))
    bm = bmesh.new()
    bm.from_mesh(mag.data)
    uv = bm.loops.layers.uv.active
    big = max(bm.faces, key=lambda f: f.calc_area())
    center = sum((l[uv].uv for l in big.loops), Vector((0, 0))) / len(big.loops)
    up = (top - low).normalized()
    side = Vector((1, 0, 0))
    front = up.cross(side)
    outline = W.superellipse(hx, hy, 6.0, 24)
    rings = []
    for along, scale in ((0.0, 1.0), (0.94, 1.0), (1.0, 0.86)):
        c = low.lerp(top, along)
        rings.append([bm.verts.new(c + side * p[0] * scale + front * p[1] * scale) for p in outline])
    faces = []
    for a, b in zip(rings, rings[1:]):
        for i in range(len(a)):
            j = (i + 1) % len(a)
            faces.append(bm.faces.new((a[i], a[j], b[j], b[i])))
    faces.append(bm.faces.new(rings[-1]))
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    for f in faces:
        f.smooth = len(f.verts) == 4
        for l in f.loops:
            l[uv].uv = center + Vector((l.vert.co.y, l.vert.co.z)) * 0.02
    bmesh.ops.triangulate(bm, faces=faces)
    bm.to_mesh(mag.data)
    bm.free()


# --- Munició solta ----------------------------------------------------------

def _round(r, case, total, loc=(0, 0, 0), neck=None, shotgun=False):
    """Cartutx centrat a `loc`, amb la punta endavant (+Y)."""
    y = -total * 0.5
    parts = []
    if shotgun:
        parts.append(lathe("case", [(0, y), (r * 1.10, y), (r * 1.10, y + .0022), (r, y + .0030), (r, y + .0160),
                                    (0, y + .0160)], "brass", loc, segs=32))
        parts.append(lathe("hull", [(0, y + .0150), (r * .97, y + .0150), (r * .97, y + total - .0030),
                                    (r * .86, y + total), (r * .30, y + total - .0030), (0, y + total - .0030)],
                           "paint_red", loc, segs=32))
    else:
        n = neck or r
        shoulder = y + case * (0.76 if neck else 0.97)
        parts.append(lathe("case", [(0, y), (r * 1.02, y), (r * 1.02, y + .0012), (r * .88, y + .0020), (r * .88, y + .0030),
                                    (r, y + .0040), (r * .97, shoulder), (n * 1.06, shoulder + (.0050 if neck else .0004)),
                                    (n * 1.06, y + case), (0, y + case)], "brass", loc, segs=28))
        tip = total - case
        parts.append(lathe("bullet", [(0, y + case - .001), (n * .97, y + case - .001), (n * .97, y + case + tip * .25),
                                      (n * .74, y + case + tip * .62), (n * .34, y + case + tip * .92), (0, y + total)],
                           "copper", loc, segs=28))
    parts.append(lathe("primer", [(0, y - .0003), (r * .42, y - .0003), (r * .42, y + .001), (0, y + .001)],
                       "steel", loc, segs=20))
    return parts


def _spent(r, case, neck=None):
    """Beina buida centrada a l'origen, amb la boca oberta endavant (+Y)."""
    y = -case * 0.5
    n = neck or r * .97
    shoulder = y + case * (0.76 if neck else 0.90)
    lathe("case", [(0, y), (r * 1.02, y), (r * 1.02, y + .0012), (r * .88, y + .0020), (r * .88, y + .0030),
                   (r, y + .0040), (r * .97, shoulder), (n, shoulder + (.0050 if neck else .0004)), (n, y + case),
                   (n * .86, y + case), (n * .86, shoulder), (0, shoulder)], "brass", segs=18)
    lathe("primer", [(0, y - .0003), (r * .42, y - .0003), (r * .42, y + .001), (0, y + .001)], "steel", segs=12)


def _spent_shell(r, total):
    """Cartutx de postes buit: la boca de plàstic queda oberta."""
    y = -total * 0.5
    lathe("case", [(0, y), (r * 1.10, y), (r * 1.10, y + .0022), (r, y + .0030), (r, y + .0160), (0, y + .0160)],
          "brass", segs=22)
    lathe("hull", [(0, y + .0150), (r * .97, y + .0150), (r * .97, y + total - .0040), (r * 1.02, y + total),
                   (r * .86, y + total), (r * .84, y + total - .0200), (0, y + total - .0200)], "paint_red", segs=22)
    lathe("primer", [(0, y - .0003), (r * .42, y - .0003), (r * .42, y + .001), (0, y + .001)], "steel", segs=12)


def ammo():
    """Una peça per tipus, totes centrades a l'origen (es couen juntes)."""
    def group(piece, build):
        before = len(W.PARTS)
        build()
        for obj in W.PARTS[before:]:
            obj["piece"] = piece

    def speedloader():
        for k in range(6):
            a = math.tau * k / 6
            _round(.0048, .0290, .0390, (math.cos(a) * .0118, .0060, math.sin(a) * .0118))
        lathe("disc", [(0, -.0210), (.0172, -.0210), (.0180, -.0200), (.0180, -.0110), (.0170, -.0100), (0, -.0100)],
              "polymer", segs=48)
        lathe("knob", [(0, -.0370), (.0070, -.0370), (.0080, -.0355), (.0080, -.0240), (.0045, -.0220), (.0045, -.0190),
                       (0, -.0190)], "steel_dark", segs=32)

    def clip():
        for k in range(5):
            _round(.0058, .0560, .0800, (0, 0, (k - 2) * .0122), neck=.0042)
        box("strip", (.0136, .0070, .0660), (0, -.0375, 0), "steel_dark", bevel=.0012)

    group("Cartutx9", lambda: _round(.0049, .0190, .0290))
    group("Cartutx3030", lambda: _round(.0056, .0510, .0640, neck=.0042))
    group("CartutxPostes", lambda: _round(.0098, .0, .0650, shotgun=True))
    group("CarregadorRapid", speedloader)
    group("Pinta", clip)
    group("Beina9", lambda: _spent(.0049, .0190))
    group("BeinaFusell", lambda: _spent(.0058, .0520, neck=.0042))
    group("BeinaPostes", lambda: _spent_shell(.0098, .0620))
