class_name SpentCasings
extends Node3D
## Beines que salten de l'arma del jugador, cauen i es queden una estona a terra.
##
## El vol es calcula amb un raig per beina i fotograma en lloc de `RigidBody3D`: una
## peça de cinc mil·límetres a aquesta velocitat travessaria el terra, i amb foc
## automàtic n'hi ha moltes alhora. Les beines són peces de `HE_Municio.glb`.

const GRAVITY := 9.8
## Part de la velocitat que conserva en rebotar i en fregar.
const BOUNCE := 0.38
const FRICTION := 0.62
## Per sota d'aquesta velocitat, sobre un terra pla, s'atura.
const REST_SPEED := 0.55
const FLOOR_SLOPE := 0.6
const SPIN := 22.0
## Variació a l'atzar de la velocitat de sortida.
const SPREAD := 0.18
const SETTLE_TIME := 0.10
const LIFETIME := 25.0
const MAX_FALL_TIME := 4.0
const SHRINK_TIME := 0.4
const MAX_CASINGS := 48
const WORLD_MASK := 1
## Fins on es busca el terra visible per sobre de la col·lisió: les rajoles, les
## catifes i l'asfalt són uns centímetres més amunt.
const MAX_LIFT := 0.12
const WORLD_LAYER := 1
## Fins on es preparen, en sortir la beina, els terres de sota.
const PREPARE_DEPTH := 2.5
## Cada quant es miren els terres on és el jugador per tenir-los a punt abans de disparar.
## Cada vegada es mira un punt: sota seu i als costats, on cauen les beines.
const SCAN_TIME := 0.15
const SCAN_POINTS: Array[Vector3] = [
	Vector3.ZERO, Vector3(1.2, 0.0, 0.0), Vector3(-1.2, 0.0, 0.0),
	Vector3(0.0, 0.0, 1.2), Vector3(0.0, 0.0, -1.2),
]
## En entrar a una escena es dibuixa una beina de cada, minúscula, davant de la vista:
## així el primer tret no ha d'esperar la targeta gràfica.
const PREVIEW_TIME := 0.5
const PREVIEW_SCALE := 0.01
const PREVIEW_AT := Vector3(0.0, 0.0, -0.6)

## Per a cada arma: peça, escala, finestra d'expulsió i velocitat, en espai de l'arma
## (+X dreta, +Y amunt, -Z endavant).
const PORTS := {
	&"pistola_plom": ["Beina9", 1.0, Vector3(0.012, 0.066, -0.063), Vector3(1.5, 1.5, 0.5)],
	&"glock_17": ["Beina9", 1.0, Vector3(0.012, 0.062, -0.060), Vector3(1.5, 1.5, 0.5)],
	&"colt_1911": ["Beina9", 1.18, Vector3(0.012, 0.064, -0.062), Vector3(1.5, 1.4, 0.4)],
	&"pistola_casolana": ["Beina9", 1.0, Vector3(0.018, 0.052, -0.040), Vector3(1.1, 1.2, 0.3)],
	&"uzi": ["Beina9", 1.0, Vector3(0.022, 0.069, -0.056), Vector3(1.9, 1.2, 0.2)],
	&"mp5": ["Beina9", 1.0, Vector3(0.020, 0.064, -0.070), Vector3(2.0, 1.3, -0.7)],
	&"ak47": ["BeinaFusell", 0.80, Vector3(0.022, 0.058, -0.106), Vector3(2.3, 1.4, -0.9)],
	&"m4a1": ["BeinaFusell", 0.82, Vector3(0.022, 0.067, -0.092), Vector3(2.0, 1.2, 0.3)],
	&"cetme_c": ["BeinaFusell", 0.95, Vector3(0.024, 0.069, -0.108), Vector3(2.5, 1.4, -1.0)],
	&"dragunov_svd": ["BeinaFusell", 1.0, Vector3(0.022, 0.062, -0.120), Vector3(2.2, 1.3, -0.7)],
	&"mauser_m43": ["BeinaFusell", 1.06, Vector3(0.012, 0.082, -0.080), Vector3(1.1, 1.5, 0.3)],
	&"winchester_94": ["BeinaFusell", 0.95, Vector3(0.004, 0.084, -0.085), Vector3(0.6, 1.9, 0.4)],
	&"remington_870": ["BeinaPostes", 1.0, Vector3(0.022, 0.062, -0.120), Vector3(1.6, 0.9, 0.2)],
	# Aquestes dues guarden les beines a dins i les deixen caure en obrir-se.
	&"colt_python": ["Beina9", 1.0, Vector3(0.0, 0.0473, -0.004), Vector3(-0.1, 0.1, 0.8)],
	&"escopeta_rovell": ["BeinaPostes", 1.0, Vector3(0.0, 0.048, -0.030), Vector3(0.0, 0.5, 1.1)],
}
## Lloc de cada beina respecte de `PORTS` a les armes que n'expulsen més d'una.
const CHAMBERS := {
	&"escopeta_rovell": [Vector3(-0.0158, 0.0, 0.0), Vector3(0.0158, 0.0, 0.0)],
	&"colt_python": [
		Vector3(0.0118, 0.0, 0.0), Vector3(0.0059, 0.0102, 0.0), Vector3(-0.0059, 0.0102, 0.0),
		Vector3(-0.0118, 0.0, 0.0), Vector3(-0.0059, -0.0102, 0.0), Vector3(0.0059, -0.0102, 0.0),
	],
}

## Peça → [malla, materials]: les beines les comparteixen.
static var _pieces: Dictionary = {}

## Cos del jugador: les beines no hi xoquen i en porten la velocitat.
var body: CollisionObject3D
## Cada beina: node, velocity, axis, radius, ground, lift, unsure, age, rest_age, from, flat.
var _casings: Array[Dictionary] = []
## Malla → triangles ja preparats.
var _triangles: Dictionary = {}
## Malles que esperen torn, i la que s'està preparant amb la seva tasca. Van d'una en una:
## cada lectura atura un instant la targeta gràfica i totes alhora es notarien.
var _queue: Array[Mesh] = []
var _working: Mesh
var _task := -1
var _scan := 0.0
var _scan_point := 0


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	# Es carrega tot en entrar a l'escena: si no, el primer tret faria una batzegada.
	for id in PORTS:
		_piece(PORTS[id][0])
	if get_parent() is Camera3D:
		_preview.call_deferred()


static func _piece(piece: String) -> Array:
	if not _pieces.has(piece):
		var node := FirstPersonReload.ammo_piece(piece)
		if node == null:
			return []
		var materials: Array[Material] = []
		for i in range(node.mesh.get_surface_count()):
			materials.append(node.get_active_material(i))
		_pieces[piece] = [node.mesh, materials]
		node.free()
	return _pieces[piece]


func _preview() -> void:
	if not is_inside_tree():
		return
	for piece in _pieces:
		var node := _make(piece)
		get_parent().add_child(node)
		node.position = PREVIEW_AT
		node.scale = Vector3.ONE * PREVIEW_SCALE
		get_tree().create_timer(PREVIEW_TIME).timeout.connect(node.queue_free)


## Una beina nova, amb la malla i els materials compartits.
static func _make(piece: String) -> MeshInstance3D:
	var source := _piece(piece)
	var node := MeshInstance3D.new()
	node.mesh = source[0]
	for i in range(node.mesh.get_surface_count()):
		node.set_surface_override_material(i, source[1][i])
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


func count() -> int:
	return _casings.size()


## Treu la beina `index` de l'arma `id`. `frame` és el lloc de l'arma al món i `eye`,
## el de la vista: si l'arma travessa una paret, la beina surt per aquest costat.
func eject(id: StringName, frame: Transform3D, eye: Vector3, index := 0) -> void:
	if not PORTS.has(id):
		return
	var port: Array = PORTS[id]
	if _piece(port[0]).is_empty():
		return
	if _casings.size() >= MAX_CASINGS:
		_remove(0)
	var place: Vector3 = port[2]
	if CHAMBERS.has(id):
		place += CHAMBERS[id][index % (CHAMBERS[id] as Array).size()]
	var node := _make(port[0])
	add_child(node)
	var basis := frame.basis.orthonormalized()
	node.global_transform = Transform3D(basis.scaled(Vector3.ONE * float(port[1])), frame * place)
	var hit := _ray(eye, node.global_position)
	if not hit.is_empty():
		node.global_position = hit["position"] + hit["normal"] * 0.02
	_prepare(_meshes_between(node.global_position, node.global_position + Vector3.DOWN * PREPARE_DEPTH))
	var velocity: Vector3 = port[3]
	velocity += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * SPREAD * velocity.length()
	velocity = basis * velocity
	if body is CharacterBody3D:
		velocity += (body as CharacterBody3D).velocity
	_casings.append({
		"node": node, "velocity": velocity, "age": 0.0, "rest_age": -1.0, "lift": 0.0, "unsure": false,
		"axis": Vector3(randf_range(-0.4, 0.4), 1.0, randf_range(-0.4, 0.4)).normalized(),
		"radius": node.mesh.get_aabb().size.x * 0.5 * float(port[1]),
	})


func _physics_process(delta: float) -> void:
	_scan -= delta
	if _scan <= 0.0 and is_instance_valid(body):
		_scan = SCAN_TIME
		_scan_point = (_scan_point + 1) % SCAN_POINTS.size()
		var at := body.global_position + Vector3.UP + SCAN_POINTS[_scan_point]
		_prepare(_meshes_between(at, at + Vector3.DOWN * PREPARE_DEPTH))
	_work()
	for i in range(_casings.size() - 1, -1, -1):
		var casing := _casings[i]
		casing["age"] += delta
		if casing["rest_age"] < 0.0:
			_fly(casing, delta)
			if casing["rest_age"] < 0.0 and casing["age"] > MAX_FALL_TIME:
				_remove(i)
		else:
			casing["rest_age"] += delta
			if casing["unsure"]:
				_raise(casing)
			_lie_down(casing)
			if casing["rest_age"] > LIFETIME:
				_remove(i)


func _fly(casing: Dictionary, delta: float) -> void:
	var node: MeshInstance3D = casing["node"]
	var velocity: Vector3 = casing["velocity"] + Vector3.DOWN * GRAVITY * delta
	var from := node.global_position
	var step := velocity * delta
	node.global_basis = Basis(casing["axis"], SPIN * delta) * node.global_basis
	var reach := from + step + step.normalized() * float(casing["radius"])
	if step.y < 0.0:
		reach += Vector3.DOWN * float(casing["lift"])
	var hit := _ray(from, reach)
	if hit.is_empty():
		node.global_position = from + step
		casing["velocity"] = velocity
		return
	var normal: Vector3 = hit["normal"]
	node.global_position = hit["position"] + normal * float(casing["radius"])
	if normal.y > FLOOR_SLOPE:
		casing["ground"] = hit["position"]
		_raise(casing)
	var along := velocity.slide(normal) * FRICTION
	casing["velocity"] = along - velocity.project(normal) * BOUNCE
	casing["axis"] = (casing["axis"] as Vector3).lerp(Vector3.UP, 0.5).normalized()
	if normal.y > FLOOR_SLOPE and (casing["velocity"] as Vector3).length() < REST_SPEED:
		casing["rest_age"] = 0.0
		casing["from"] = node.global_basis.get_rotation_quaternion()
		var length := node.global_basis.z.normalized().slide(normal)
		if length.length() < 0.05:
			length = Vector3.RIGHT.slide(normal)
		casing["flat"] = Basis.looking_at(-length.normalized(), normal).get_rotation_quaternion()


## S'ajeu a terra i, quan se li acaba el temps, s'encongeix fins a desaparèixer.
func _lie_down(casing: Dictionary) -> void:
	var node: MeshInstance3D = casing["node"]
	var age: float = casing["rest_age"]
	if age > SETTLE_TIME * 2.0 and age < LIFETIME - SHRINK_TIME:
		return
	var turn := (casing["from"] as Quaternion).slerp(casing["flat"], minf(age / SETTLE_TIME, 1.0))
	var scale_now := float(casing["radius"]) * 2.0 / node.mesh.get_aabb().size.x \
		* clampf((LIFETIME - age) / SHRINK_TIME, 0.01, 1.0)
	node.global_basis = Basis(turn).scaled(Vector3.ONE * scale_now)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	if from.is_equal_approx(to):
		return {}
	var query := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	if is_instance_valid(body):
		query.exclude = [body.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


## Malles visibles del món que travessa un segment, sense les del jugador ni les beines.
func _meshes_between(from: Vector3, to: Vector3) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for id in RenderingServer.instances_cull_ray(from, to, get_world_3d().scenario):
		var mesh := instance_from_id(id) as MeshInstance3D
		if mesh == null or mesh.mesh == null or mesh.layers & WORLD_LAYER == 0 or is_ancestor_of(mesh) \
				or (is_instance_valid(body) and body.is_ancestor_of(mesh)):
			continue
		out.append(mesh)
	return out


## Posa a la cua les malles que encara no tenen triangles; les urgents, al davant.
func _prepare(instances: Array[MeshInstance3D], urgent := false) -> void:
	for instance in instances:
		var mesh := instance.mesh
		if _triangles.has(mesh) or mesh == _working:
			continue
		if urgent:
			_queue.erase(mesh)
			_queue.push_front(mesh)
		elif not _queue.has(mesh):
			_queue.append(mesh)


## Construeix en un fil a part els triangles de la malla següent de la cua: les dels
## terres són grans i, al fil principal, farien una batzegada.
func _work() -> void:
	if _working != null:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		# `Mesh` es guarda el resultat: aquí ja no costa res.
		_triangles[_working] = _working.generate_triangle_mesh()
		_working = null
	if not _queue.is_empty():
		_working = _queue.pop_front()
		_task = WorkerThreadPool.add_task(_build.bind(_working), false, "Terra de les beines")


## Rep la malla com a argument perquè la tasca la mantingui viva encara que l'escena
## es tanqui a mig fer.
static func _build(mesh: Mesh) -> void:
	mesh.generate_triangle_mesh()


## Quant sobresurt el terra que es veu per damunt de la col·lisió en aquest punt, o
## -1 si encara se n'està preparant alguna malla.
func _visible_lift(at: Vector3) -> float:
	var top := at + Vector3.UP * MAX_LIFT
	var lift := 0.0
	var instances := _meshes_between(top, at)
	_prepare(instances, true)
	for instance in instances:
		if not _triangles.has(instance.mesh):
			return -1.0
		var triangles: TriangleMesh = _triangles[instance.mesh]
		if triangles == null:
			continue
		var inverse := instance.global_transform.affine_inverse()
		var hit := triangles.intersect_segment(inverse * top, inverse * at)
		if not hit.is_empty():
			lift = maxf(lift, (instance.global_transform * (hit["position"] as Vector3)).y - at.y)
	return lift


## Puja la beina de la col·lisió (`ground`) al terra que es veu.
func _raise(casing: Dictionary) -> void:
	var lift := _visible_lift(casing["ground"])
	casing["unsure"] = lift < 0.0
	casing["lift"] = maxf(lift, 0.0)
	(casing["node"] as Node3D).global_position = casing["ground"] \
		+ Vector3.UP * (float(casing["radius"]) + float(casing["lift"]))


func _remove(index: int) -> void:
	(_casings[index]["node"] as Node).queue_free()
	_casings.remove_at(index)
