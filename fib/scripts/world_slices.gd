class_name WorldSlices
extends RefCounted
## Fusió de malles i ombres d'un món que es munta mentre es juga (`maqueta_world.gd` amb `per_trams`).
##
## Fa el mateix que `StaticBatcher.bake` i `DistrictShadows.build`, repartit: el fil principal només
## llegeix les malles i posa els nodes, i ajuntar triangles, fer els nivells de detall i les ombres va a
## part (`FeinaAPart`). Llegir una malla atura la targeta gràfica: es llegeix cada una un sol cop i
## moltes seguides, en lloc d'unes poques a cada fotograma.

## Lectures seguides per fotograma, comptades des de la primera: aquella és la que s'espera la targeta.
const READ_MS := 4.0
const MAX_JOBS := 3
const FREE_PER_PAUSE := 60
## Grup que es fusiona a part del món, tot en un bloc (`CaosFacadeKit.merge`).
const GROUP_META := &"fib_merge_group"


## Superfície ja llegida, perquè `SurfaceTool` la pugui ajuntar des d'un altre fil.
class Lectura extends Mesh:
	var arrays: Array = []

	func _get_surface_count() -> int:
		return 1

	func _surface_get_arrays(_index: int) -> Array:
		return arrays

	func _surface_get_blend_shape_arrays(_index: int) -> Array[Array]:
		return []

	func _surface_get_array_len(_index: int) -> int:
		return (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()

	func _surface_get_array_index_len(_index: int) -> int:
		return (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size()

	func _surface_get_primitive_type(_index: int) -> int:
		return Mesh.PRIMITIVE_TRIANGLES

	func _get_blend_shape_count() -> int:
		return 0


## Superfícies llegides: "id de malla|superfície" -> Lectura.
var _read: Dictionary = {}
var _root: Node3D
var _chunk := StaticBatcher.DEFAULT_CHUNK_SIZE
var _tree: SceneTree
var _pause: Callable
var _read_start := 0
var _first := true


## Fusiona i ombreja tot `root`. `pause` cedeix el fotograma si ja s'ha gastat el temps que toca.
static func finish(root: Node3D, pause: Callable) -> void:
	var work := WorldSlices.new()
	work._root = root
	work._tree = root.get_tree()
	work._pause = pause
	root.set_meta(StaticBatcher.BATCH_META, true)
	root.set_meta(DistrictShadows.JOIN_META, true)
	var groups := root.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n.has_meta(GROUP_META))
	for group: Variant in groups:
		if is_instance_valid(group):
			(group as Node3D).set_meta(StaticBatcher.BATCH_META, true)
			work._root = group as Node3D
			work._chunk = 0.0
			await work._merge_all()
			if FeinaAPart.tancant: return
	work._root = root
	work._chunk = StaticBatcher.DEFAULT_CHUNK_SIZE
	await work._merge_all()
	if FeinaAPart.tancant: return
	await work._shadows()
	if FeinaAPart.tancant: return


func _merge_all() -> void:
	var to_root := _root.global_transform.affine_inverse()
	var buckets: Dictionary = {}
	for child in _root.get_children():
		StaticBatcher._collect_one(child, buckets, _chunk, to_root)
		await _pause.call()
		if FeinaAPart.tancant: return
	StaticBatcher._consolidate_small_materials(buckets, StaticBatcher.SMALL_MATERIAL_TRIS)
	await _pause.call()
	if FeinaAPart.tancant: return
	StaticBatcher.StaticOccluderScript.build(_root, StaticBatcher._occluder_pieces(buckets))
	await _pause.call()
	if FeinaAPart.tancant: return
	for key in buckets:
		for item: Dictionary in buckets[key]["items"]:
			await _source(item["mesh"], item["surface"])
			if FeinaAPart.tancant: return
	var jobs: Array[Dictionary] = []
	for key in buckets:
		while jobs.size() >= MAX_JOBS:
			await _harvest(jobs)
			if FeinaAPart.tancant: return
		jobs.append(_start_merge(buckets[key], to_root))
	while not jobs.is_empty():
		await _harvest(jobs)
		if FeinaAPart.tancant: return
	await _free_sources(buckets)
	if FeinaAPart.tancant: return


## Superfície de `mesh`, llegida una sola vegada i sempre amb índexs.
func _source(mesh: Mesh, surface: int) -> Lectura:
	var key := "%d|%d" % [mesh.get_instance_id(), surface]
	if not _read.has(key):
		var found := Lectura.new()
		if mesh.has_meta(StaticBatcher.ARRAYS_META):
			found.arrays = mesh.get_meta(StaticBatcher.ARRAYS_META)
			_read[key] = found
			return found
		found.arrays = mesh.surface_get_arrays(surface)
		var indices: Variant = found.arrays[Mesh.ARRAY_INDEX]
		if indices == null or (indices as PackedInt32Array).is_empty():
			var st := SurfaceTool.new()
			st.create_from_arrays(found.arrays)
			st.index()
			found.arrays = st.commit_to_arrays()
		_read[key] = found
		if _first:
			_first = false
			_read_start = Time.get_ticks_usec()
		elif Time.get_ticks_usec() - _read_start > READ_MS * 1000.0:
			await FeinaAPart.tic(_tree)
			if FeinaAPart.tancant: return null
			_first = true
	return _read[key]


func _start_merge(bucket: Dictionary, to_root: Transform3D) -> Dictionary:
	var parts: Array = []
	var recenter := Transform3D(Basis(), -(bucket["center"] as Vector3))
	for item: Dictionary in bucket["items"]:
		parts.append([_read["%d|%d" % [(item["mesh"] as Mesh).get_instance_id(), item["surface"]]], recenter * to_root * item["xform"]])
	var out: Dictionary = {}
	var tris: int = bucket["tris"]
	return {"bucket": bucket, "out": out, "id": FeinaAPart.comenca(func() -> void: _merge(parts, tris, out))}


## Fora del fil principal.
static func _merge(parts: Array, tris: int, out: Dictionary) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in parts:
		st.append_from(part[0], 0, part[1])
	if tris >= StaticBatcher.LOD_MIN_TRIS:
		st.index()
	out["arrays"] = st.commit_to_arrays()
	if tris >= StaticBatcher.LOD_MIN_TRIS:
		out["importer"] = StaticBatcher.lods_of(out["arrays"])


## Posa els lots que ja estan fets; si no n'hi ha cap, espera un fotograma.
func _harvest(jobs: Array[Dictionary]) -> void:
	var found := false
	for i in range(jobs.size() - 1, -1, -1):
		var job := jobs[i]
		if not FeinaAPart.acabada(job["id"]):
			continue
		FeinaAPart.recull(job["id"])
		jobs.remove_at(i)
		found = true
		var arrays: Array = job["out"]["arrays"]
		if arrays[Mesh.ARRAY_VERTEX] == null:
			continue
		var bucket: Dictionary = job["bucket"]
		var out := MeshInstance3D.new()
		out.name = "StaticBatch%d" % _root.get_child_count()
		out.mesh = (job["out"]["importer"] as ImporterMesh).get_mesh() if job["out"].has("importer") else _mesh_of(arrays)
		out.material_override = bucket["material"]
		out.cast_shadow = bucket["shadow"]
		out.position = bucket["center"]
		_root.add_child(out)
		var known := Lectura.new()
		known.arrays = arrays
		_read["%d|0" % out.mesh.get_instance_id()] = known
		await _pause.call()
		if FeinaAPart.tancant: return
	if not found:
		await FeinaAPart.tic(_tree)
		if FeinaAPart.tancant: return


static func _mesh_of(arrays: Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Fora les peces ja fusionades, i la política de les que queden soltes.
func _free_sources(buckets: Dictionary) -> void:
	var count := 0
	for key in buckets:
		for node in (buckets[key] as Dictionary)["nodes"]:
			if is_instance_valid(node):
				(node as Node).free()
				count += 1
				if count % FREE_PER_PAUSE == 0:
					await _pause.call()
					if FeinaAPart.tancant: return
	for child in _root.get_children():
		WoodGrain.apply_to_loose(child)
		StaticBatcher.apply_shadow_policy(child)
		await _pause.call()
		if FeinaAPart.tancant: return
	StaticBatcher.apply_small_prop_range(_root)
	await _pause.call()
	if FeinaAPart.tancant: return


func _shadows() -> void:
	var pieces: Array[MeshInstance3D] = []
	DistrictShadows._collect(_root, pieces)
	var to_local := _root.global_transform.affine_inverse()
	var parts: Array = []
	_first = true
	for mi in pieces:
		var single := DistrictShadows.is_single(mi)
		for s in mi.mesh.get_surface_count():
			var source := await _source(mi.mesh, s)
			if FeinaAPart.tancant: return
			parts.append([source, to_local * mi.global_transform, DistrictShadows.kind_of(mi.get_active_material(s)), single])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_read.clear()
	var cells: Dictionary = {}
	await FeinaAPart.fes(_tree, func() -> void: _shade(parts, cells))
	if FeinaAPart.tancant: return
	var holder := Node3D.new()
	holder.name = DistrictShadows.NODE_NAME
	_root.add_child(holder)
	for key: Vector3i in cells:
		DistrictShadows.add_cell(holder, _mesh_of(cells[key]), key)
		await _pause.call()
		if FeinaAPart.tancant: return


## Fora del fil principal: triangles de cada cel·la, ja amb índexs.
static func _shade(parts: Array, cells: Dictionary) -> void:
	var loose: Dictionary = {}
	var simple: Dictionary = {}
	for part: Array in parts:
		var arrays: Array = (part[0] as Lectura).arrays
		var points: PackedVector3Array
		if part[3]:
			if not simple.has(part[0]):
				simple[part[0]] = DistrictShadows.simplified(arrays)
			points = simple[part[0]]
		else:
			points = DistrictShadows._triangles(arrays)
		var xform: Transform3D = part[1]
		points = xform * points
		if xform.basis.determinant() < 0.0:
			points.reverse()
		DistrictShadows._split(points, part[2], loose)
	for key: Vector3i in loose:
		cells[key] = DistrictShadows.cell_arrays(loose[key])
