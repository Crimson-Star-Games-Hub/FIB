class_name WoodGrain
extends RefCounted
## Fa que la veta de la fusta segueixi cada peça.
##
## Els materials del joc es projecten en espai món, i la veta de les textures és
## horitzontal: els pals, les potes i els muntants sortien amb la veta de través.
## Aquí es separa cada peça solta de la malla (un tauló, una pota...), se'n busca
## el costat més llarg i s'hi escriuen UV en metres i tangents al llarg de la
## fibra, amb un desplaçament propi perquè dos taulons no siguin iguals.
##
## `StaticBatcher` ho aplica en fusionar i, després, a les peces que han quedat
## soltes (portes, mobles pesants). El material original no canvia: les
## peces refetes fan servir la variant que retorna `material_for`.

const WOOD_META := &"wood_grain"
const VARIANT_META := &"wood_grain_variant"
const MESH_META := "wood_grain_%d"
## Els vèrtexs a menys d'1 mm es consideren el mateix punt.
const WELD_SCALE := 1000.0
const WHOLE_META := &"wood_grain_whole"
const LOD_NORMAL_MERGE_ANGLE := 60.0


static func is_wood(mat: Material) -> bool:
	return mat != null and mat.has_meta(WOOD_META)


## Marca un material com a fusta si la seva textura ho és.
static func mark(mat: Material, folder: String) -> void:
	if folder.begins_with("wood"):
		mat.set_meta(WOOD_META, true)


## Variant que llegeix les UV al llarg de la veta. Si no és fusta, el mateix.
static func material_for(mat: Material) -> Material:
	if not is_wood(mat):
		return mat
	if mat.has_meta(VARIANT_META):
		return mat.get_meta(VARIANT_META) as Material
	var variant := mat.duplicate() as Material
	if variant is ShaderMaterial:
		(variant as ShaderMaterial).set_shader_parameter("grain_uv", true)
	elif variant is BaseMaterial3D:
		(variant as BaseMaterial3D).uv1_triplanar = false
	variant.remove_meta(WOOD_META)
	mat.set_meta(VARIANT_META, variant)
	return variant


## Malla d'una sola superfície amb la veta orientada (es desa a la font).
static func oriented(mesh: Mesh, surface: int) -> ArrayMesh:
	var key := StringName(MESH_META % surface)
	if mesh.has_meta(key):
		return mesh.get_meta(key) as ArrayMesh
	var out := _build(mesh.surface_get_arrays(surface))
	mesh.set_meta(key, out)
	return out


## Aplica la veta a les malles soltes d'un subarbre. Les còpies d'un mateix
## model continuen compartint malla i es dibuixen juntes.
static func apply_to_loose(node: Node) -> void:
	if node is MeshInstance3D:
		_apply(node as MeshInstance3D)
	for child in node.get_children():
		apply_to_loose(child)


static func _apply(mi: MeshInstance3D) -> void:
	if mi.mesh == null or mi.skin != null:
		return
	if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).get_blend_shape_count() > 0:
		return
	var wood: Array[int] = []
	for s in mi.mesh.get_surface_count():
		if is_wood(mi.get_active_material(s)):
			wood.append(s)
	if wood.is_empty():
		return
	var source := mi.mesh
	var materials: Array[Material] = []
	for s in source.get_surface_count():
		materials.append(mi.get_surface_override_material(s))
	mi.mesh = _whole(source, wood)
	for s in materials.size():
		mi.set_surface_override_material(s, materials[s])
	if mi.material_override != null:
		mi.material_override = material_for(mi.material_override)
		return
	for s in wood:
		mi.set_surface_override_material(s, material_for(mi.get_active_material(s)))


static func _whole(source: Mesh, wood: Array[int]) -> Mesh:
	var cache: Dictionary = source.get_meta(WHOLE_META, {})
	if cache.has(wood):
		return cache[wood]
	var importer := ImporterMesh.new()
	for s in source.get_surface_count():
		var arrays := source.surface_get_arrays(s)
		importer.add_surface(Mesh.PRIMITIVE_TRIANGLES,
			_grain_arrays(arrays) if s in wood else arrays, [], {}, source.surface_get_material(s))
	importer.generate_lods(LOD_NORMAL_MERGE_ANGLE, 0.0, [])
	var out := importer.get_mesh()
	cache[wood] = out
	source.set_meta(WHOLE_META, cache)
	return out


static func _build(src: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _grain_arrays(src))
	return mesh


static func _grain_arrays(src: Array) -> Array:
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
	var has_color: bool = src[Mesh.ARRAY_COLOR] != null
	var colors: PackedColorArray = src[Mesh.ARRAY_COLOR] if has_color else PackedColorArray()
	var indices := PackedInt32Array()
	if src[Mesh.ARRAY_INDEX] != null:
		indices = src[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		indices.resize(verts.size())
		for i in verts.size():
			indices[i] = i

	var piece := _pieces(verts, indices)
	var boxes := {}
	for i in verts.size():
		var id := piece[i]
		boxes[id] = (boxes[id] as AABB).expand(verts[i]) if boxes.has(id) else AABB(verts[i], Vector3.ZERO)

	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	var out_t := PackedFloat32Array()
	var out_uv := PackedVector2Array()
	var out_c := PackedColorArray()
	var out_i := PackedInt32Array()
	var made := {}
	for t in range(0, indices.size() - 2, 3):
		var ia := indices[t]
		var a := verts[ia]
		var face := (verts[indices[t + 2]] - a).cross(verts[indices[t + 1]] - a).abs()
		var id := piece[ia]
		var box: AABB = boxes[id]
		var grain := box.size.max_axis_index()
		var facing := face.max_axis_index()
		# A la testa no hi ha fibra: s'hi projecta el segon costat.
		var along := grain if grain != facing else (grain + 1) % 3
		var across := 3 - along - facing
		var shift := _shift(box)
		for k in 3:
			var i := indices[t + k]
			var made_key := i * 3 + facing
			if not made.has(made_key):
				made[made_key] = out_v.size()
				var p := verts[i]
				var n := normals[i]
				var dir := Vector3.ZERO
				dir[along] = 1.0
				var side := Vector3.ZERO
				side[across] = 1.0
				dir = (dir - n * n.dot(dir))
				dir = dir.normalized() if dir.length_squared() > 0.0001 else n.cross(side).normalized()
				out_v.append(p)
				out_n.append(n)
				out_uv.append(Vector2(p[along], p[across]) + shift)
				out_t.append_array([dir.x, dir.y, dir.z, -1.0 if n.cross(dir).dot(side) > 0.0 else 1.0])
				out_c.append(colors[i] if has_color else Color.WHITE)
			out_i.append(made[made_key])

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = out_v
	arrays[Mesh.ARRAY_NORMAL] = out_n
	arrays[Mesh.ARRAY_TANGENT] = out_t
	arrays[Mesh.ARRAY_TEX_UV] = out_uv
	arrays[Mesh.ARRAY_COLOR] = out_c
	arrays[Mesh.ARRAY_INDEX] = out_i
	return arrays


## Identificador de peça solta per vèrtex (unió de triangles que es toquen).
static func _pieces(verts: PackedVector3Array, indices: PackedInt32Array) -> PackedInt32Array:
	var parent := PackedInt32Array()
	parent.resize(verts.size())
	var seen := {}
	for i in verts.size():
		var cell := Vector3i((verts[i] * WELD_SCALE).round())
		if not seen.has(cell):
			seen[cell] = i
		parent[i] = seen[cell]
	for t in range(0, indices.size() - 2, 3):
		var ra := _root(parent, indices[t])
		var rb := _root(parent, indices[t + 1])
		parent[rb] = ra
		parent[_root(parent, indices[t + 2])] = ra
	for i in verts.size():
		parent[i] = _root(parent, i)
	return parent


static func _root(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		i = parent[i]
	return i


static func _shift(box: AABB) -> Vector2:
	var c := box.get_center()
	return Vector2(fposmod(c.x * 7.13 + c.y * 3.71 + c.z * 5.37, 1.0),
		fposmod(c.x * 2.39 + c.y * 6.17 + c.z * 9.91, 1.0)) * 3.0
