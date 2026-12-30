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

## Malla → triangles ja preparats, i malla → material de cada triangle.
var _triangles: Dictionary = {}
var _queue: Array[Mesh] = []
var _working: Mesh
var _task := -1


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
	for instance in instances:
		var mesh := instance.mesh
		if _triangles.has(mesh) or mesh == _working:
			continue
		if urgent:
			_queue.erase(mesh)
			_queue.push_front(mesh)
		elif not _queue.has(mesh):
			_queue.append(mesh)


## Construeix els triangles de la malla següent de la cua. Cal cridar-ho a cada tic.
func work() -> void:
	if _working != null:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		# `Mesh` es guarda el resultat: aquí ja no costa res.
		_triangles[_working] = _working.generate_triangle_mesh()
		_working = null
	if not _queue.is_empty():
		_working = _queue.pop_front()
		_task = WorkerThreadPool.add_task(_build.bind(_working), false, "Triangles visibles")


## Rep la malla com a argument perquè la tasca la mantingui viva encara que l'escena
## es tanqui a mig fer.
static func _build(mesh: Mesh) -> void:
	mesh.generate_triangle_mesh()


func is_ready(mesh: Mesh) -> bool:
	return _triangles.has(mesh)


## Primer punt visible del segment en aquesta malla: `position`, `normal` i `material`.
## Buit si no hi toca o si encara no està preparada.
func hit(instance: MeshInstance3D, from: Vector3, to: Vector3) -> Dictionary:
	var triangles: TriangleMesh = _triangles.get(instance.mesh)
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
