"""Braços del jugador per a la vista en primera persona.

Retalla els braços del cos MakeHuman del joc (`base_male.glb` i
`base_female.glb`), els subdivideix i en conserva l'esquelet, els pesos, els UV i
les shape keys `Hide_top_*`. Així serveixen els mateixos tons de pell
(`CharacterMaterialLibrary.skin`) i les mànigues de la roba equipada.

Ús (Blender 5.x, sense finestra):
  blender -b --factory-startup --python build_fp_arms.py

Sortida: ../characters/fp_arms_male.glb i ../characters/fp_arms_female.glb
"""
import os

import bpy
import bmesh

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "..", "characters"))
ARM_PREFIXES = ("upperarm_", "lowerarm_", "hand_", "thumb_", "index_", "middle_", "ring_", "pinky_")
KEEP_KEYS = "Hide_top_"
# Fracció del braç superior que se suprimeix: l'espatlla no es veu mai.
UPPER_CUT = 0.04


def build(gender):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, "base_%s.glb" % gender))
    body = bpy.data.objects["Body"]
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    for o in list(bpy.data.objects):
        if o not in (body, rig):
            bpy.data.objects.remove(o)
    rig.animation_data_clear()
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act)
    for pb in rig.pose.bones:
        pb.matrix_basis.identity()

    # El cos importat ve triangulat i partit per les costures d'UV.
    arm = {g.index for g in body.vertex_groups if g.name.startswith(ARM_PREFIXES)}
    bm = bmesh.new()
    bm.from_mesh(body.data)
    deform = bm.verts.layers.deform.active
    upper = {}
    for side in "lr":
        bone = rig.data.bones["upperarm_" + side]
        axis = bone.tail_local - bone.head_local
        upper[side] = (bone.head_local.copy(), axis / axis.length_squared,
                       body.vertex_groups["upperarm_" + side].index)

    def outside(v):
        if sum(w for g, w in v[deform].items() if g in arm) < 0.5:
            return True
        head, axis, _g = upper["l" if v.co.x > 0 else "r"]
        return (v.co - head).dot(axis) < UPPER_CUT

    bmesh.ops.delete(bm, geom=[v for v in bm.verts if outside(v)], context="VERTS")
    # Els ossos del tronc no es mouen amb el braç: el seu pes passa al braç superior.
    for v in bm.verts:
        weights = v[deform]
        extra = 0.0
        for g in [g for g in weights.keys() if g not in arm]:
            extra += weights[g]
            del weights[g]
        if extra > 0.0:
            g = upper["l" if v.co.x > 0 else "r"][2]
            weights[g] = weights.get(g, 0.0) + extra
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.join_triangles(
        bm, faces=bm.faces, angle_face_threshold=0.9, angle_shape_threshold=0.9,
        cmp_uvs=True)
    bm.to_mesh(body.data)
    bm.free()

    # El modificador no es pot aplicar amb shape keys: se subdivideix cada forma
    # per separat i es tornen a muntar sobre la mateixa topologia.
    names = [k.name for k in body.data.shape_keys.key_blocks if k.name.startswith(KEEP_KEYS)]
    source = {k.name: [d.co.copy() for d in k.data] for k in body.data.shape_keys.key_blocks}
    body.shape_key_clear()
    mod = body.modifiers.new("sub", "SUBSURF")
    mod.levels = 1
    rig_mod = next(m for m in body.modifiers if m.type == "ARMATURE")
    rig_mod.show_viewport = False

    def subdivided(coords):
        for v, co in zip(body.data.vertices, coords):
            v.co = co
        body.data.update()
        dg = bpy.context.evaluated_depsgraph_get()
        dg.update()
        return bpy.data.meshes.new_from_object(body.evaluated_get(dg), depsgraph=dg)

    base = [v.co.copy() for v in body.data.vertices]
    mesh = subdivided(base)
    shapes = {}
    for name in names:
        m = subdivided(source[name])
        shapes[name] = [v.co.copy() for v in m.vertices]
        bpy.data.meshes.remove(m)
    body.modifiers.remove(mod)
    body.data = mesh
    body.shape_key_add(name="Basis")
    for name, coords in shapes.items():
        if max((c - v.co).length for c, v in zip(coords, mesh.vertices)) < 1e-4:
            continue  # peça sense mànigues: no amaga res del braç
        key = body.shape_key_add(name=name)
        for d, c in zip(key.data, coords):
            d.co = c
        key.value = 0.0
    rig_mod.show_viewport = True
    body.name = "Arms"
    mesh.name = "Arms"
    # Sense imatges: el material el posa CharacterMaterialLibrary.
    mat = bpy.data.materials.new("CH_Skin")
    mesh.materials.clear()
    mesh.materials.append(mat)
    for p in mesh.polygons:
        p.use_smooth = True
    path = os.path.join(OUT, "fp_arms_%s.glb" % gender)
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", export_animations=False, export_morph=True,
        export_morph_normal=False, export_skins=True, export_yup=True)
    print("[fp_arms]", gender, len(mesh.vertices), "vertexs", len(mesh.shape_keys.key_blocks) - 1,
          "formes", round(os.path.getsize(path) / 1e6, 2), "MB")


for g in ("male", "female"):
    build(g)
