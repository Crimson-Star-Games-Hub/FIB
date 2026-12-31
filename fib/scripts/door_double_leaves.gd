extends RefCounted
## Parteix el model HERO `HE_DoorGrand` (porta doble de dues fulles) per la
## meitat central (x=0) en dues malles independents: una per a la fulla
## esquerra i una per a la dreta. Cada fulla conserva el seu material, UV i
## colors de vèrtex, de manera que `Door` la pot girar amb la seva pròpia
## frontissa. Les malles resultants es calculen un sol cop i es comparteixen
## entre totes les instàncies de `Door`.

const HeroExtraAssetsScript := preload("res://scripts/hero_extra_assets.gd")

static var _cache: Dictionary = {}


## Model d'una porta segons el kit de la seva fitxa (`Door.DOOR_MODELS`).
static func make_model(spec: Dictionary) -> Node3D:
	if spec.get("kit", &"") == &"raso":
		return RasoAssets.make(String(spec["asset"]))
	return HeroExtraAssetsScript.make(String(spec["asset"]))


## Retorna `{"left": ArrayMesh, "right": ArrayMesh}` per al model donat, o un
## diccionari buit si no s'ha pogut carregar o partir.
static func leaf_meshes(spec: Dictionary) -> Dictionary:
	var asset := String(spec["asset"])
	if _cache.has(asset):
		return _cache[asset] as Dictionary
	var model := make_model(spec)
	if model == null:
		return {}
	var out := {}
	var source := _first_mesh_instance(model)
	if source != null and source.mesh != null and source.mesh.get_surface_count() > 0:
		var src_mesh := source.mesh
		var left_mesh := ArrayMesh.new()
		var right_mesh := ArrayMesh.new()
		for s in range(src_mesh.get_surface_count()):
			var arrays := src_mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices = arrays[Mesh.ARRAY_INDEX]
			var index_count: int = indices.size() if indices != null else verts.size()
			var left_idx := PackedInt32Array()
			var right_idx := PackedInt32Array()
			var base_kept: PackedInt32Array = indices if indices != null else PackedInt32Array()
			for t in range(0, index_count - 2, 3):
				var i0: int = base_kept[t] if not base_kept.is_empty() else t
				var i1: int = base_kept[t + 1] if not base_kept.is_empty() else t + 1
				var i2: int = base_kept[t + 2] if not base_kept.is_empty() else t + 2
				var cx := (verts[i0].x + verts[i1].x + verts[i2].x) / 3.0
				if cx < 0.0:
					left_idx.append(i0)
					left_idx.append(i1)
					left_idx.append(i2)
				else:
					right_idx.append(i0)
					right_idx.append(i1)
					right_idx.append(i2)
			var src_mat := src_mesh.surface_get_material(s)
			if left_idx.size() > 0:
				_append_split_surface(left_mesh, arrays, left_idx, src_mat)
			if right_idx.size() > 0:
				_append_split_surface(right_mesh, arrays, right_idx, src_mat)
		out = {"left": left_mesh, "right": right_mesh}
	model.free()
	if not out.is_empty():
		_cache[asset] = out
	return out


static func _append_split_surface(target: ArrayMesh, arrays: Array,
		indices: PackedInt32Array, mat: Material) -> void:
	var split := _compact_split_arrays(arrays, indices)
	var surface := target.get_surface_count()
	target.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, split)
	target.surface_set_material(surface, mat)


## Copia els atributs de vèrtex de `arrays` quedant-se només amb els vèrtexs
## usats pels triangles de `indices` i els reindexa. Així cada fulla té una
## AABB ajustada al seu costat i no arrossega vèrtexs de l'altra meitat.
static func _compact_split_arrays(arrays: Array, indices: PackedInt32Array) -> Array:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var remap := {}
	var order := PackedInt32Array()
	var new_indices := PackedInt32Array()
	for old in indices:
		var mapped: int = remap.get(old, -1)
		if mapped < 0:
			mapped = order.size()
			remap[old] = mapped
			order.append(old)
		new_indices.append(mapped)
	var out: Array = []
	out.resize(Mesh.ARRAY_MAX)
	for k in range(Mesh.ARRAY_MAX):
		if k == Mesh.ARRAY_INDEX:
			continue
		var arr = arrays[k]
		if arr == null or arr.size() == 0:
			continue
		var stride := 1
		if k == Mesh.ARRAY_TANGENT or k == Mesh.ARRAY_BONES or k == Mesh.ARRAY_WEIGHTS:
			stride = 4
		if arr.size() == verts.size() * stride:
			var compact: Variant = arr.duplicate()
			compact.resize(0)
			for old in order:
				for j in range(stride):
					compact.append(arr[old * stride + j])
			out[k] = compact
		else:
			out[k] = arr
	out[Mesh.ARRAY_INDEX] = new_indices
	return out


static func _first_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _first_mesh_instance(child)
		if found != null:
			return found
	return null
