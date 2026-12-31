@tool
extends McpTestSuite
## Beines: quan surten de cada arma i com cauen i s'aturen a terra.

const Casings := preload("res://scripts/spent_casings.gd")
const Mechanism := preload("res://scripts/weapon_mechanism.gd")
const Arms := preload("res://scripts/first_person_arms.gd")
const POSE := Transform3D(Basis.IDENTITY, Vector3(0.2, -0.24, -0.42))
const STEP := 0.01
## Lluny de qualsevol altra prova que tingui col·lisions.
const FAR := Vector3(4000.0, 500.0, 0.0)

var _out: Array[int] = []


func suite_name() -> String:
	return "spent_casings"


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _make(id: StringName) -> FirstPersonArms:
	var arms := Arms.new()
	_root().add_child(arms)
	_equip(arms, id)
	_out = []
	arms.casing_ejected.connect(func(_id: StringName, _frame: Transform3D, index: int) -> void:
		_out.append(index))
	return arms


func _equip(arms: FirstPersonArms, id: StringName) -> void:
	var model := HeroWeaponLibrary.make(id)
	arms.add_child(model)
	arms.refresh_look()
	arms.set_weapon(id, model)
	arms.follow(POSE, 0.0)


func _run(arms: FirstPersonArms, seconds: float) -> void:
	for i in range(int(seconds / STEP)):
		arms.follow(POSE, STEP)


func test_every_mechanism_has_a_port_and_a_model() -> void:
	for id in Mechanism.PARTS:
		assert_true(Casings.PORTS.has(id), "'%s' no sap per on treu la beina" % id)
		assert_false(Casings._piece(Casings.PORTS[id][0]).is_empty(), "Falta la beina de '%s'" % id)
	for id in Mechanism.KEEPS_SPENT:
		assert_eq((Casings.CHAMBERS[id] as Array).size(), Mechanism.KEEPS_SPENT[id], "Recambres de '%s'" % id)


func test_each_shot_ejects_one_casing() -> void:
	for id in Mechanism.PARTS:
		if Mechanism.KEEPS_SPENT.has(id):
			continue
		var arms := _make(id)
		arms.fire(1.2, false)
		assert_eq(_out.size(), 0, "'%s' encara és tancada" % id)
		_run(arms, 1.4)
		assert_eq(_out.size(), 1, "'%s' ha de treure una beina" % id)
		arms.free()


## Encara que el joc vagi a batzegades, no se'n perd ni se'n repeteix cap.
func test_automatic_fire_at_low_frame_rate() -> void:
	var arms := _make(&"uzi")
	for i in range(10):
		arms.fire(0.08, false)
		arms.follow(POSE, 0.02)
	_run(arms, 0.3)
	assert_eq(_out.size(), 10, "Deu trets, deu beines")
	arms.free()


func test_bolt_action_ejects_when_the_bolt_opens() -> void:
	var arms := _make(&"mauser_m43")
	arms.fire(5.0, false)
	_run(arms, Mechanism.MANUAL[&"mauser_m43"][0])
	assert_eq(_out.size(), 0, "Amb el forrellat tancat no en surt cap")
	_run(arms, 1.0)
	assert_eq(_out.size(), 1, "En obrir-lo, sí")
	arms.free()


func test_revolver_and_shotgun_drop_them_on_reload() -> void:
	for id in Mechanism.KEEPS_SPENT:
		var arms := _make(id)
		for i in range(2):
			arms.fire(0.4, false)
			_run(arms, 0.4)
		assert_eq(_out.size(), 0, "'%s' les guarda a dins" % id)
		_equip(arms, &"ak47")
		_equip(arms, id)
		arms.play_reload(1.0)
		_run(arms, 1.2)
		assert_eq(_out, [0, 1] as Array[int], "'%s' deixa caure les dues gastades" % id)
		arms.play_reload(1.0)
		_run(arms, 1.2)
		assert_eq(_out.size(), 2, "'%s' no les torna a treure" % id)
		arms.free()


func test_casing_lands_rests_and_disappears() -> void:
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(40.0, 1.0, 40.0)
	ground.add_child(shape)
	_root().add_child(ground)
	ground.global_position = FAR + Vector3.DOWN * 0.5
	var casings := Casings.new()
	_root().add_child(casings)
	casings.set_physics_process(false)
	ground.force_update_transform()
	PhysicsServer3D.body_set_state(ground.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, ground.global_transform)
	# Paviment que es veu quatre centímetres per sobre de la col·lisió, com a l'hospital.
	var tiles := MeshInstance3D.new()
	tiles.mesh = BoxMesh.new()
	(tiles.mesh as BoxMesh).size = Vector3(40.0, 0.04, 40.0)
	# Sense pantalla, el servidor de render no sap la mida de les malles.
	tiles.custom_aabb = tiles.mesh.get_aabb()
	ground.add_child(tiles)
	tiles.position = Vector3.UP * 0.52
	tiles.force_update_transform()
	var eye := FAR + Vector3.UP * 1.6
	casings.eject(&"ak47", Transform3D(Basis.IDENTITY, eye), eye)
	var casing := casings._casings[0]
	for i in range(int(Casings.MAX_FALL_TIME * 60.0)):
		casings._physics_process(1.0 / 60.0)
	# Els triangles del terra es preparen en un altre fil: se n'espera el resultat.
	for i in range(200):
		if not casing["unsure"]:
			break
		OS.delay_msec(5)
		casings._physics_process(0.0)
	var node: MeshInstance3D = casing["node"]
	assert_eq(casings.count(), 1, "La beina ha de seguir a terra")
	assert_true(absf(node.global_position.y - FAR.y - 0.04 - casing["radius"]) < 0.003,
		"Ha de quedar sobre el paviment que es veu (%.4f)" % (node.global_position.y - FAR.y))
	assert_true(absf(node.global_basis.z.normalized().y) < 0.02, "Ha de quedar ajaguda")
	assert_gt(node.global_position.x, FAR.x + 0.3, "Ha de saltar cap a la dreta")
	for i in range(int(Casings.LIFETIME * 10.0) + 5):
		casings._physics_process(0.1)
	assert_eq(casings.count(), 0, "Al cap d'una estona desapareix")
	casings.free()
	ground.free()


func test_casings_are_capped() -> void:
	var casings := Casings.new()
	_root().add_child(casings)
	for i in range(Casings.MAX_CASINGS + 10):
		casings.eject(&"uzi", Transform3D(Basis.IDENTITY, FAR), FAR)
	assert_eq(casings.count(), Casings.MAX_CASINGS, "No se n'acumulen més del límit")
	casings.free()


## El terra de sota el jugador es prepara sol, abans de cap tret, i d'una malla en una.
func test_floor_is_prepared_before_the_first_shot() -> void:
	var player := CharacterBody3D.new()
	_root().add_child(player)
	player.global_position = FAR
	var tiles: Array[MeshInstance3D] = []
	for i in range(3):
		var tile := MeshInstance3D.new()
		tile.mesh = BoxMesh.new()
		tile.custom_aabb = AABB(Vector3(-3.0, -0.1, -3.0), Vector3(6.0, 0.2, 6.0))
		_root().add_child(tile)
		tile.global_position = FAR
		tile.force_update_transform()
		tiles.append(tile)
	var casings := Casings.new()
	casings.body = player
	_root().add_child(casings)
	casings.set_physics_process(false)
	casings._physics_process(0.01)
	assert_eq(casings._visible._queue.size(), 2, "N'hi ha d'haver una en marxa i dues que esperen")
	for i in range(200):
		casings._physics_process(0.0)
		# La memòria de triangles és de tot el joc: comptar-ne tres podia incloure
		# malles d'una altra prova i plegar abans d'hora.
		if tiles.all(func(tile: MeshInstance3D) -> bool: return casings._visible.is_ready(tile.mesh)):
			break
		# El fil demana les dades al servidor de render, que al joc l'atén a cada fotograma.
		RenderingServer.force_sync()
		OS.delay_msec(5)
	for tile in tiles:
		assert_true(casings._visible.is_ready(tile.mesh), "El terra ha d'estar a punt")
	for node: Node in [casings, player] + tiles:
		node.free()


## Tancar l'escena amb una malla a mig preparar no pot fer petar el joc.
func test_leaving_while_the_floor_is_being_prepared() -> void:
	for i in range(20):
		var tile := MeshInstance3D.new()
		tile.mesh = BoxMesh.new()
		var casings := Casings.new()
		_root().add_child(casings)
		casings._visible.prepare([tile] as Array[MeshInstance3D])
		casings._visible.work()
		casings.free()
		tile.free()
	RenderingServer.force_sync()
	OS.delay_msec(50)
	RenderingServer.force_sync()
	assert_true(true, "No ha petat")
