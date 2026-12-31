class_name DistrictShadows
extends RefCounted
## Ajunta **les ombres** de tot un districte en unes poques malles invisibles.
##
## Per projectar ombra tant és de quin material sigui una peça, però el motor fa
## una crida de dibuix per material i per passada: quatre talls de sol i sis
## cares de cada foguera multipliquen cada lot del `StaticBatcher`. Aquí es copien
## els triangles que ja feien ombra a una malla per cel·la, només amb posicions i
## en mode «només ombra», i les peces originals deixen de projectar-ne. El que
## es veu no canvia.
##
## Queden fora, i segueixen fent la seva ombra: el que té script o esquelet, les
## fulles retallades, el que mou el vent, els vidres i el que es veu només de prop.
##
## Es crida després de `StaticBatcher.bake_deferred()`. És diferent de `ShadowProxy`,
## que simplifica l'ombra peça per peça: aquí s'ajunten totes, i per això el
## fusionador no el fa servir als districtes que ja passen per aquí (`covers()`).

const NODE_NAME := "OmbresConjuntes"
## Marca del món que ajunta les ombres.
const JOIN_META := &"fib_joined_shadows"
## Costat de cada cel·la: el sol i els llums descarten les que no toquen. Les
## peces de doble cara són poques i van en cel·les el doble de grans.
const CELL := 16.0
## Triangles amb què fa l'ombra cada superfície d'un prop pesat.
const SIMPLE_TRIS := 1200
const SIMPLE_ANGLE := 60.0
const SHADOW_REACH := 20.0
const LIGHT_REACH := 70.0
const FADE := 5.0
## Fotogrames d'espera: primer s'han de fusionar els lots i muntar el decorat.
const WAIT_FRAMES := 3

enum Kind { SKIP, ONE_SIDED, TWO_SIDED }

static var _shader_kinds: Dictionary = {}
static var _materials: Dictionary = {}


## Ho deixa programat per a `world` i, si n'hi ha, per als seus germans `siblings`.
static func build_deferred(world: Node3D, siblings: Array[String] = []) -> void:
	world.set_meta(JOIN_META, true)
	var tree := world.get_tree()
	for i in WAIT_FRAMES:
		await tree.process_frame
		if not is_instance_valid(world) or not world.is_inside_tree():
			return
	var roots: Array[Node] = [world]
	for id in siblings:
		var node := world.get_parent().get_node_or_null(id)
		if node != null:
			roots.append(node)
	build(world, roots)


## Com `build`, a trossos: `pause` cedeix el fotograma entre peces i entre cel·les.
static func build_in_slices(world: Node3D, pause: Callable) -> void:
	world.set_meta(JOIN_META, true)
	await world.get_tree().process_frame
	var pieces: Array[MeshInstance3D] = []
	_collect(world, pieces)
	var cells: Dictionary = {}
	var simple: Dictionary = {}
	var to_local := world.global_transform.affine_inverse()
	for mi in pieces:
		if not is_instance_valid(mi):
			return
		_add_piece(mi, to_local * mi.global_transform, cells, simple)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		await pause.call()
	var holder := Node3D.new()
	holder.name = NODE_NAME
	world.add_child(holder)
	for key: Vector3i in cells:
		_commit_cell(holder, cells[key], key)
		await pause.call()


## Cert si `node` és dins d'un món que ajuntarà totes les ombres.
static func covers(node: Node) -> bool:
	while node != null:
		if node.has_meta(JOIN_META):
			return true
		node = node.get_parent()
	return false


## De lluny, l'ombra d'una foguera o d'un focus no es nota i costa d'una a sis
## passades de tot el que té a prop: s'apaga a `shadow_reach` metres i el llum,
## molt més enllà.
static func limit_light(light: Light3D, shadow_reach := SHADOW_REACH) -> void:
	light.distance_fade_enabled = true
	light.distance_fade_shadow = shadow_reach
	light.distance_fade_begin = LIGHT_REACH
	light.distance_fade_length = FADE


## Construeix les malles d'ombra sota `parent`. Retorna quantes n'ha fet.
static func build(parent: Node3D, roots: Array[Node]) -> int:
	var pieces: Array[MeshInstance3D] = []
	for root in roots:
		_collect(root, pieces)
	var cells: Dictionary = {}
	var simple: Dictionary = {}
	var to_local := parent.global_transform.affine_inverse()
	for mi in pieces:
		_add_piece(mi, to_local * mi.global_transform, cells, simple)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if cells.is_empty():
		return 0
	var holder := Node3D.new()
	holder.name = NODE_NAME
	parent.add_child(holder)
	for key: Vector3i in cells:
		_commit_cell(holder, cells[key], key)
	return cells.size()


static func _commit_cell(holder: Node3D, parts: Array, key: Vector3i) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var points := PackedVector3Array()
	for part: PackedVector3Array in parts:
		points.append_array(part)
	arrays[Mesh.ARRAY_VERTEX] = points
	var st := SurfaceTool.new()
	st.create_from_arrays(arrays)
	st.index()
	var out := MeshInstance3D.new()
	out.name = "Ombra%d" % holder.get_child_count()
	out.mesh = st.commit()
	out.material_override = _material(key.z)
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	holder.add_child(out)


static func _collect(node: Node, pieces: Array[MeshInstance3D]) -> void:
	for child in node.get_children():
		if child.get_script() != null or child.is_queued_for_deletion():
			continue
		# Els grups que es fusionen a part també hi entren; la resta de nodes
		# protegits canvien de material en joc.
		if child.has_meta(StaticBatcher.KEEP_META) and not child.has_meta(StaticBatcher.BATCH_META):
			continue
		if child is Node3D and not (child as Node3D).visible:
			continue
		if child is MeshInstance3D and accepts(child as MeshInstance3D):
			pieces.append(child as MeshInstance3D)
		_collect(child, pieces)


## Cert si l'ombra d'aquesta peça es pot copiar sense que es noti.
static func accepts(mi: MeshInstance3D) -> bool:
	if mi.mesh == null or mi.skin != null or mi.get_blend_shape_count() > 0:
		return false
	if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON or StaticBatcher.has_visibility_range(mi):
		return false
	for s in mi.mesh.get_surface_count():
		if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return false
		if kind_of(mi.get_active_material(s)) == Kind.SKIP:
			return false
	return mi.mesh.get_surface_count() > 0


static func kind_of(mat: Material) -> Kind:
	if mat is BaseMaterial3D:
		var base := mat as BaseMaterial3D
		if base.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or base.grow \
				or base.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED or base.cull_mode == BaseMaterial3D.CULL_FRONT:
			return Kind.SKIP
		return Kind.TWO_SIDED if base.cull_mode == BaseMaterial3D.CULL_DISABLED else Kind.ONE_SIDED
	if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null:
		var shader := (mat as ShaderMaterial).shader
		if not _shader_kinds.has(shader):
			_shader_kinds[shader] = _kind_of_code(shader.code)
		return _shader_kinds[shader]
	return Kind.SKIP


## Un shader que retalla o mou vèrtexs ha de fer ell mateix la seva ombra.
static func _kind_of_code(code: String) -> Kind:
	var moves := RegEx.create_from_string("\\b(VERTEX(\\.\\w+)?|POSITION)\\s*[-+*/]?=[^=]")
	if code.contains("discard") or code.contains("ALPHA") or code.contains("cull_front") or moves.search(code) != null:
		return Kind.SKIP
	return Kind.TWO_SIDED if code.contains("cull_disabled") else Kind.ONE_SIDED


static func _add_piece(mi: MeshInstance3D, xform: Transform3D, cells: Dictionary, simple: Dictionary) -> void:
	var mesh := mi.mesh
	var single := StaticBatcher.is_heavy_mesh(mesh) and not String(mi.name).begins_with("StaticBatch")
	for s in mesh.get_surface_count():
		var kind := kind_of(mi.get_active_material(s))
		var points: PackedVector3Array
		if single:
			var id := "%d|%d" % [mesh.get_instance_id(), s]
			if not simple.has(id):
				simple[id] = _simplified(mesh, s)
			points = xform * (simple[id] as PackedVector3Array)
		else:
			points = xform * _triangles(mesh.surface_get_arrays(s))
		if xform.basis.determinant() < 0.0:
			points.reverse()
		_split(points, kind, cells)


## Triangles solts d'una superfície, tres punts cada un.
static func _triangles(arrays: Array) -> PackedVector3Array:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices: Variant = arrays[Mesh.ARRAY_INDEX]
	if indices == null or (indices as PackedInt32Array).is_empty():
		return verts
	return _pick(verts, indices)


static func _pick(verts: PackedVector3Array, indices: PackedInt32Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(indices.size())
	for i in indices.size():
		out[i] = verts[indices[i]]
	return out


## Superfície d'un prop pesat, reduïda a `SIMPLE_TRIS` triangles si es pot.
static func _simplified(mesh: Mesh, surface: int) -> PackedVector3Array:
	var arrays := mesh.surface_get_arrays(surface)
	if (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 <= SIMPLE_TRIS:
		return _triangles(arrays)
	var importer := ImporterMesh.new()
	importer.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays)
	importer.generate_lods(SIMPLE_ANGLE, 0.0, [])
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for lod in importer.get_surface_lod_count(0):
		if indices.size() / 3 <= SIMPLE_TRIS:
			break
		indices = importer.get_surface_lod_indices(0, lod)
	return _pick(arrays[Mesh.ARRAY_VERTEX], indices)


## Reparteix els triangles per cel·les. Si la peça hi cap sencera, va de cop.
static func _split(points: PackedVector3Array, kind: Kind, cells: Dictionary) -> void:
	if points.is_empty():
		return
	var low := points[0]
	var high := points[0]
	for p in points:
		low = low.min(p)
		high = high.max(p)
	var first := _cell(low, kind)
	if first == _cell(high, kind) or high.x - low.x < CELL * 0.5 and high.z - low.z < CELL * 0.5:
		_store(cells, _cell((low + high) * 0.5, kind), points)
		return
	var parts: Dictionary = {}
	for i in range(0, points.size(), 3):
		var key := _cell((points[i] + points[i + 1] + points[i + 2]) / 3.0, kind)
		if not parts.has(key):
			parts[key] = []
		(parts[key] as Array).append(i)
	for key: Vector3i in parts:
		var out := PackedVector3Array()
		for i: int in parts[key]:
			out.append(points[i])
			out.append(points[i + 1])
			out.append(points[i + 2])
		_store(cells, key, out)


## Cada cel·la guarda una llista de trossos: els `Packed*Array` d'un diccionari
## es copien en modificar-los.
static func _store(cells: Dictionary, key: Vector3i, points: PackedVector3Array) -> void:
	if not cells.has(key):
		cells[key] = []
	(cells[key] as Array).append(points)


static func _cell(p: Vector3, kind: Kind) -> Vector3i:
	var side := CELL * 2.0 if kind == Kind.TWO_SIDED else CELL
	return Vector3i(floori(p.x / side), floori(p.z / side), kind)


static func _material(kind: int) -> StandardMaterial3D:
	if not _materials.has(kind):
		var mat := StandardMaterial3D.new()
		mat.resource_name = "MAT_NomesOmbra%d" % kind
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED if kind == Kind.TWO_SIDED else BaseMaterial3D.CULL_BACK
		_materials[kind] = mat
	return _materials[kind]
