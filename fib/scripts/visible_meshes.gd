class_name VisibleMeshes
extends RefCounted
## Què es veu en un punt del món, més enllà de la col·lisió.
##
## Les rajoles, l'asfalt i els revestiments són uns centímetres per davant de la seva
## col·lisió, i la col·lisió no sap de quin material són. Aquí es busquen les malles
## visibles d'un segment i, si ja se'n tenen els triangles, el punt i el material exactes.
## Els triangles es preparen en un fil a part i d'una malla en una: cada lectura atura
## un instant la targeta gràfica. Ho fan servir `SpentCasings` i `ImpactEffects`.

const WORLD_LAYER := 1

## `SpentCasings`, `ImpactEffects` i `GroundProbe` tenen cadascun el seu
## `VisibleMeshes`, però comparteixen les mateixes malles de l'escena. Si dos
## en generaven els triangles alhora (o un els tornava a generar mentre un
## altre ja feia servir el resultat), el motor petava dins
## `intersect_segment()`: `Mesh.generate_triangle_mesh()` no suporta dues
## peticions simultànies sobre la mateixa malla. Per això la cua, la tasca i la
## memòria de triangles són compartides per totes les instàncies.
const PRUNE_INTERVAL_MSEC := 2000

## Id de malla → [WeakRef(malla), TriangleMesh].
static var _triangles: Dictionary = {}
static var _queue: Array[Mesh] = []
static var _working: Mesh
static var _task := -1
static var _users := 0
static var _last_prune_msec := 0
## Tasca d'una escena que ja s'ha tancat: quan acabi es llença el resultat.
static var _discard_working := false


func _init() -> void:
	_users += 1


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		_users -= 1
		if _users <= 0:
			_users = 0
			_release_if_unused()


## Buidia la cua i els triangles compartits quan ja no queda cap instància. Si
## hi ha una tasca en marxa no s'espera aquí (la tasca pot dependre del fil
## principal): es deixa acabar i es descarta el resultat.
static func _release_if_unused() -> void:
	if _users > 0:
		return
	clear_cache()


## Buidia tota la memòria compartida (canvi d'escena, proves o reinici). Si
## hi ha una tasca en marxa no s'espera aquí (la tasca pot dependre del fil
## principal): es deixa acabar i es descarta el resultat.
static func clear_cache() -> void:
	_queue.clear()
	_triangles.clear()
	_last_prune_msec = 0
	if _working != null:
		if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_working = null
			_task = -1
			_discard_working = false
		else:
			_discard_working = true


## Triangles d'una malla si ja estan calculats i la malla encara és la mateixa.
static func _triangles_of(mesh: Mesh) -> TriangleMesh:
	if mesh == null:
		return null
	var key := mesh.get_instance_id()
	var entry = _triangles.get(key)
	if entry == null:
		return null
	if (entry[0] as WeakRef).get_ref() != mesh:
		_triangles.erase(key)
		return null
	return entry[1] as TriangleMesh


## Guarda uns triangles fets fora de la cua (proves).
static func store_triangles(mesh: Mesh, triangles: TriangleMesh) -> void:
	if mesh == null or triangles == null:
		return
	_triangles[mesh.get_instance_id()] = [weakref(mesh), triangles]


## Treu de tant en tant les malles que ja no viuen (canvis d'escena).
static func _prune() -> void:
	var now := Time.get_ticks_msec()
	if now - _last_prune_msec < PRUNE_INTERVAL_MSEC:
		return
	_last_prune_msec = now
	for key in _triangles.keys():
		if (_triangles[key][0] as WeakRef).get_ref() == null:
			_triangles.erase(key)


## Malles visibles del món que travessa un segment, sense les que pengen de `skip`.
func between(world: World3D, from: Vector3, to: Vector3, skip: Array[Node] = []) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for id in RenderingServer.instances_cull_ray(from, to, world.scenario):
		var mesh := instance_from_id(id) as MeshInstance3D
		if mesh == null or mesh.mesh == null or mesh.layers & WORLD_LAYER == 0 \
				or mesh.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		if not skip.any(func(node: Node) -> bool:
				return is_instance_valid(node) and node.is_ancestor_of(mesh)):
			out.append(mesh)
	return out


## Posa a la cua les malles que encara no tenen triangles; les urgents, al davant.
func prepare(instances: Array[MeshInstance3D], urgent := false) -> void:
	_prune()
	for instance in instances:
		var mesh := instance.mesh
		if _triangles_of(mesh) != null or mesh == _working:
			continue
		if urgent:
			_queue.erase(mesh)
			_queue.push_front(mesh)
		elif not _queue.has(mesh):
			_queue.append(mesh)


## Construeix els triangles de la malla següent de la cua. Cal cridar-ho a cada tic.
func work() -> void:
	_prune()
	if _working != null:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		var done := _working
		_working = null
		_task = -1
		# `Mesh` es guarda el resultat: aquí ja no costa res.
		if not _discard_working:
			store_triangles(done, done.generate_triangle_mesh())
		_discard_working = false
	if not _queue.is_empty():
		_working = _queue.pop_front()
		_task = WorkerThreadPool.add_task(_build.bind(_working), false, "Triangles visibles")


## Rep la malla com a argument perquè la tasca la mantingui viva encara que l'escena
## es tanqui a mig fer.
static func _build(mesh: Mesh) -> void:
	mesh.generate_triangle_mesh()


func is_ready(mesh: Mesh) -> bool:
	return _triangles_of(mesh) != null


## Primer punt visible del segment en aquesta malla: `position`, `normal` i `material`.
## Buit si no hi toca o si encara no està preparada.
func hit(instance: MeshInstance3D, from: Vector3, to: Vector3) -> Dictionary:
	var triangles := _triangles_of(instance.mesh)
	if triangles == null:
		return {}
	var inverse := instance.global_transform.affine_inverse()
	var found := triangles.intersect_segment(inverse * from, inverse * to)
	if found.is_empty():
		return {}
	return {
		"position": instance.global_transform * (found["position"] as Vector3),
		"normal": (instance.global_basis.inverse().transposed() * (found["normal"] as Vector3)).normalized(),
		"material": instance.get_active_material(surface_of(instance.mesh, int(found["face_index"]))),
	}


## Superfície a què pertany el triangle `face`: van seguits, una superfície darrere l'altra.
static func surface_of(mesh: Mesh, face: int) -> int:
	var last := 0
	for i in range(mesh.get_surface_count()):
		var array := mesh as ArrayMesh
		if array == null:
			return 0
		var count := array.surface_get_array_index_len(i)
		if count == 0:
			count = array.surface_get_array_len(i)
		last += count / 3
		if face < last:
			return i
	return 0
