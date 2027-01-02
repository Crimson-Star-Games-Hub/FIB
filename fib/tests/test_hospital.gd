@tool
extends McpTestSuite
## Tests de l'escena del joc principal (hospital en ruines) i del Doctor Garcia.

const GAME_SCENE := "res://scenes/game.tscn"
const DIALOGUE_PATH := "res://dialogues/doctor_garcia.json"
const WORLD_PATH := "res://scripts/game_world.gd"
const SPAWNER_PATH := "res://scripts/hospital_spawner.gd"


func suite_name() -> String:
	return "hospital"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_game_scene_has_hospital_npcs() -> void:
	assert_true(ResourceLoader.exists(GAME_SCENE), "game.tscn ha d'existir")
	var text := _read_text(GAME_SCENE)
	assert_contains(text, "res://scripts/hospital_spawner.gd", "El joc principal ha de tenir el spawner de l'hospital")
	assert_contains(text, "[node name=\"NPCs\"", "Hi ha d'haver un node NPCs a game.tscn")


func test_hospital_world_is_ruined_hospital() -> void:
	var text := _read_text(WORLD_PATH)
	assert_contains(text, "hospital", "El món ha de descriure l'hospital")
	assert_contains(text, "HOSPITAL CENTRAL", "Hi ha d'haver el rètol de l'hospital")
	assert_contains(text, "QUIRÓFANO", "Hi ha d'haver un quiròfan")
	assert_contains(text, "SALA DE RECUPERACIÓN", "Hi ha d'haver la sala de recuperació")
	assert_contains(text, "_build_ceiling", "L'hospital ha de generar un sostre complet")
	assert_contains(text, "Murs exteriors", "L'hospital ha de tenir façanes contínues")
	assert_contains(text, "Magatzems", "Hi ha d'haver magatzems detallats")
	assert_true(FileAccess.file_exists("res://tests/audit_floating.gd"), "Ha d'existir l'auditoria d'objectes flotants")


func test_hospital_west_corridor_door_gaps_do_not_cross_partition_walls() -> void:
	# La paret z=-6 separa el magatzem oest de la sala de recuperació: cap
	# buit de porta de la paret x=-8 no pot quedar a cavall seu.
	var half_wall := 0.25
	for gap in HospitalShell.GAP_X_WEST:
		var g: Vector2 = gap
		for wall_z in [-6.0, 14.0]:
			assert_true(g.y <= float(wall_z) - half_wall or g.x >= float(wall_z) + half_wall,
				"El buit de porta %s de la paret oest no pot quedar tallat per la paret z=%.1f" % [
					str(g), float(wall_z)])
	# La porta oest de la sala de recuperació donava directament a la caixa
	# d'escales: s'ha tancat amb paret sòlida (sense buit ni marc).
	assert_false(HospitalShell.GAP_X_WEST.has(Vector2(-3.0, 1.0)),
		"El buit de la sala de recuperació (z -3..1) ha de desaparèixer de GAP_X_WEST")
	for gap in HospitalShell.GAP_X_WEST:
		var g: Vector2 = gap
		assert_true(g.y <= -3.0 or g.x >= 1.0,
			"Cap buit de la paret oest no pot obrir-se a la caixa d'escales (z -3..1): %s" % str(g))
	var shell_text := _read_text("res://scripts/hospital_shell.gd")
	assert_false(shell_text.contains("Vector2(-7.0, -3.0)"),
		"El buit antic z -7..-3 no pot quedar enrere a GAP_X_WEST ni als detalls")
	assert_false(shell_text.contains("[-8.0, -7.0, -3.0]"),
		"El marc de porta antic z -7..-3 no pot quedar enrere")
	assert_false(shell_text.contains("[-8.0, -3.0, 1.0]"),
		"El marc de porta de la caixa d'escales no pot quedar enrere a build_door_frames")


func test_ground_floor_services_and_vertical_core() -> void:
	var world_text := _read_text(WORLD_PATH)
	assert_contains(world_text, "_build_ground_floor_services",
		"El món ha de construir els serveis de la planta baixa")
	assert_contains(world_text, "_build_vertical_core",
		"El món ha de construir el nucli vertical")
	assert_contains(world_text, "HospitalCoreScript.STAIR_OPENING",
		"El sostre ha de deixar el forat de l'escala")
	assert_true(FileAccess.file_exists("res://scripts/hospital_core.gd"),
		"Ha d'existir el mòdul del nucli vertical (escales i ascensors)")
	assert_true(FileAccess.file_exists("res://scripts/hospital_ground_floor.gd"),
		"Ha d'existir el mòdul dels serveis de planta baixa")
	var core_text := _read_text("res://scripts/hospital_core.gd")
	for expected in [
		"STAIR_OPENING", "STAIR_LANDING_Y", "desprendiment",
		"ESCALERA PLANTA 1", "PLANTA 1", "ASCENSOR 1",
		"ASCENSOR 2", "DirectorioPlantas", "PLANTA 2", "PLANTA 3",
	]:
		assert_contains(core_text, expected, "HospitalCore ha de contenir '%s'" % expected)
	assert_contains(core_text, "solid_box(slab_size, slab_pos",
		"L'escala ha de tenir una llossissa caiguda que tapi el pas")
	var floor_text := _read_text("res://scripts/hospital_ground_floor.gd")
	for expected in [
		"MurConsultaExterna", "ConsultaExterna", "CONSULTA EXTERNA",
		"Triage", "Farmacia", "FARMACIA",
		"BasculaConsulta", "BasculaTriage",
	]:
		assert_contains(floor_text, expected, "HospitalGroundFloor ha de contenir '%s'" % expected)
	assert_false(floor_text.contains("add_wall_label(\"TRIAGE\""),
		"El taulell de triatge no ha de portar rètol TRIAGE propi")
	assert_false(floor_text.contains("\"TRIAGE\""),
		"No ha de quedar cap rètol TRIAGE a la sala d'espera")
	# Els cartells que només descriuen un estat evident no existeixen.
	for forbidden in [
		"PELIGRO DESPRENDIMIENTO", "SIN ACCESO", "ASCENSORES FUERA DE SERVICIO",
		"CERRADA", "CERRADO",
	]:
		assert_false(core_text.contains(forbidden) or floor_text.contains(forbidden),
			"Cartell redundant retirat: '%s'" % forbidden)
	# El Doctor Garcia és a la planta baixa (y = 0).
	assert_contains(_read_text(SPAWNER_PATH), "Vector3(-18, 0, 4.2)",
		"El Doctor Garcia ha de ser a la planta baixa")
	# Comprovació dinàmica dels nodes del món.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(GAME_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar game.tscn")
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var world := inst.get_node_or_null("World")
	assert_true(world != null, "game.tscn ha de tenir el node World")
	if world != null:
		assert_true(world.get_node_or_null("NucliVertical/EscaleraPlanta1") != null,
			"Ha d'existir la caixa d'escales tallada")
		assert_true(world.get_node_or_null("NucliVertical/Ascensores") != null,
			"Ha d'existir la bateria d'ascensors espatllats")
		assert_true(world.get_node_or_null("NucliVertical/Ascensores/DirectorioPlantas") != null,
			"Els ascensors han de tenir el directori de plantes")
		assert_true(world.get_node_or_null("ServeisPlanta0/MurConsultaExterna") != null,
			"La consulta externa ha de tenir la seva paret")
		assert_true(world.get_node_or_null("ServeisPlanta0/ConsultaExterna") != null,
			"Ha d'existir la consulta externa")
		assert_true(world.get_node_or_null("ServeisPlanta0/Triage") != null,
			"Ha d'existir el triatge d'urgències")
		assert_true(world.get_node_or_null("ServeisPlanta0/Farmacia") != null,
			"Ha d'existir la farmaciola")
	var npcs := inst.get_node_or_null("NPCs")
	assert_true(npcs != null and npcs.get_child_count() > 0,
		"Els NPCs de l'hospital han d'existir")
	if npcs != null and npcs.get_child_count() > 0:
		var doctor := npcs.get_child(0) as Node3D
		assert_true(doctor != null and absf(doctor.global_position.y) < 0.25,
			"El Doctor Garcia ha de ser a la planta baixa (y=%.2f)" % (
				doctor.global_position.y if doctor != null else -1.0))


func test_hospital_layout_issues_fixed() -> void:
	var shell_text := _read_text("res://scripts/hospital_shell.gd")
	var props_text := _read_text("res://scripts/hospital_props.gd")
	var floor_text := _read_text("res://scripts/hospital_ground_floor.gd")
	# El passamans del sòcol oest s'interromp al banc del passadís.
	assert_contains(shell_text, "CORRIDOR_BENCH_RAIL_GAPS", "Cal el tram del passamans sense rail")
	assert_contains(shell_text, "Vector2(13.6, 16.4)", "El rail ha de deixar lliure el banc de z 13,6..16,4")
	assert_contains(shell_text, "for rseg in segments(seg.x, seg.y, rail_gaps):",
		"El passamans s'ha de dibuixar per trams amb els buits de rail")
	# Les taquilles no queden dins la porta de la consulta externa (z 18..22).
	assert_contains(props_text, "_hero(\"locker\", Vector3(-30.30, 0.0, 13.50)",
		"Les taquilles han d'anar a l'oest de la porta de la consulta")
	assert_contains(props_text, "_hero(\"locker\", Vector3(-29.35, 0.0, 13.50)",
		"La segona taquilla ha d'anar al costat de la primera, fora del pas")
	assert_false(props_text.contains("Vector3(-24.2, 0.0, 13.50)"),
		"Cap taquilla no pot quedar davant la porta de la consulta")
	assert_false(props_text.contains("Vector3(-23.25, 0.0, 13.50)"),
		"Cap taquilla no pot quedar dins el buit de la paret z = 14")
	# Fora el marc de porta fantasma de la recepció (paret z=14, x 18..22).
	assert_false(shell_text.contains("[14.0, 18.0, 22.0]"),
		"No hi pot haver cap marc de porta on la paret z = 14 és sòlida")
	# El tauler d'informació no pot quedar dins la finestra de cinta.
	assert_contains(props_text, "Vector3(31.74, 3.6, 9.0)",
		"El tauler d'informació s'ha de separar de la finestra")
	assert_false(props_text.contains("Vector3(31.74, 3.6, 12.0)"),
		"El tauler d'informació no pot tornar a dins la finestra")
	assert_contains(shell_text, "for z in [-18.0, -2.0, 24.0]:",
		"Les finestres laterals no poden quedar tallades per la paret z = 14")
	# La farmàcia té una sala real al darrere (mur x = 20 amb el magatzem est)
	# i el taulell de triatge es separa de la paret perquè hi càpiga el personal.
	assert_contains(floor_text, "STORAGE_WALL_X", "La farmàcia s'ha de recolzar al mur del magatzem est")
	assert_contains(floor_text, "var wall_x := STORAGE_WALL_X - 0.21",
		"La finestreta de farmàcia ha d'anar al mur x = 20, no al del passadís")
	assert_contains(floor_text, "var inward := -1.0", "La farmàcia ha de mirar cap a la sala d'espera (oest)")
	assert_contains(floor_text, "WAITING_WALL_X + 1.95",
		"El taulell de triatge s'ha de separar de la paret oest per deixar-hi el personal")
	assert_contains(floor_text, "spawn_hospital(triage, \"office_chair\"",
		"El lloc de triatge ha de tenir cadira per al personal")
	assert_false(floor_text.contains("var cz := 20.9"),
		"La farmàcia no ha de quedar a l'antiga posició del mur del passadís")


func _world_has_wall_at(world: Node3D, point: Vector3) -> bool:
	var walls := world.get_node_or_null("Murs interiors")
	if walls == null:
		return false
	for node in walls.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var box := mi.global_transform * mi.get_aabb()
		if box.grow(0.001).has_point(point):
			return true
	return false


func test_hospital_pharmacy_window_is_a_real_wall_opening() -> void:
	var shell_text := _read_text("res://scripts/hospital_shell.gd")
	var floor_text := _read_text("res://scripts/hospital_ground_floor.gd")
	assert_contains(shell_text, "PHARMACY_WINDOW_GAP", "La finestra de farmàcia ha de ser un buit del mur")
	assert_contains(shell_text, "window_gaps", "wall_x ha de poder retallar finestres")
	assert_contains(shell_text,
		"wall_x(20.0, 14.0, HALF_Z, GAP_X_ROOM, walls, h, [], [PHARMACY_WINDOW_GAP])",
		"El mur x = 20 ha d'obrir la finestra de la farmàcia")
	assert_eq(HospitalShell.PHARMACY_WINDOW_GAP, Vector4(15.05, 16.95, 0.93, 2.18),
		"El buit ha de coincidir amb el marc i la persiana")
	assert_contains(floor_text, "Vector3(0.05, 1.25, 1.90)",
		"La persiana ha de tapar exactament el forat de la finestra")
	var seed_text := _read_text(WORLD_PATH)
	assert_contains(seed_text, "_build_interior_doors",
		"El món ha de construir les portes interiors")
	# Comprovació dinàmica: el centre de la finestra no és paret, però el
	# ampit, la llinda i els brancals de formigó sí que hi són.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(GAME_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar game.tscn")
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var world := inst.get_node_or_null("World") as Node3D
	assert_true(world != null, "game.tscn ha de tenir el node World")
	if world != null:
		assert_false(_world_has_wall_at(world, Vector3(20.0, 1.55, 16.0)),
			"El centre de la finestra de la farmàcia no pot ser paret sòlida")
		assert_false(_world_has_wall_at(world, Vector3(20.15, 1.55, 16.0)),
			"El forat ha de travessar tot el gruix del mur x = 20")
		assert_true(_world_has_wall_at(world, Vector3(20.0, 0.5, 16.0)),
			"El mur sota la finestra (ampit) ha de continuar sent sòlid")
		assert_true(_world_has_wall_at(world, Vector3(20.0, 2.5, 16.0)),
			"El mur sobre la finestra (llinda) ha de continuar sent sòlid")
		assert_true(_world_has_wall_at(world, Vector3(20.0, 1.55, 15.0))
			and _world_has_wall_at(world, Vector3(20.0, 1.55, 17.0)),
			"Els brancals del forat han de ser de formigó")


func test_hospital_interior_doors_open_and_close() -> void:
	var world_text := _read_text(WORLD_PATH)
	assert_contains(world_text, "HospitalDoorsScript",
		"El món ha de carregar el mòdul de portes interiors")
	assert_true(FileAccess.file_exists("res://scripts/hospital_doors.gd"),
		"Ha d'existir el mòdul HospitalDoors")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(GAME_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar game.tscn")
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var root := inst.get_node_or_null("World/PortesInteriors")
	assert_true(root != null, "Han d'existir les portes interiors de l'hospital")
	if root == null:
		return
	var doors: Array = []
	for child in root.get_children():
		if child is Door:
			doors.append(child)
	assert_eq(doors.size(), 13, "Tots els buits interiors amb marc han de tenir porta")
	for raw in doors:
		var door := raw as Door
		assert_false(door._open, "Les portes interiors han de començar tancades")
		assert_true(door._col_shape != null and not door._col_shape.disabled,
			"Una porta tancada ha de bloquejar el pas (%s)" % door.name)
		assert_true(bool(door._style_is_double(door._resolve_door_style())),
			"Les portes amples de l'hospital han de ser dobles HERO (%s)" % door.name)
		assert_true(door.width > 2.4 and door.width < 4.8,
			"L'amplada de la porta ha de cabre dins el marc (%s: %.2f)" % [door.name, door.width])
		assert_true(door.height <= HospitalShell.DOOR_HEIGHT - 0.10,
			"L'alçada de la porta ha de quedar sota la llinda (%s: %.2f)" % [door.name, door.height])
		assert_eq(String(door.door_style), "raso_clinic",
			"La porta ha de ser la batent de clínica pintada (%s)" % door.name)
	var store := root.get_node_or_null("PortaMagatzemOest") as Door
	assert_true(store != null, "Falta la porta del magatzem oest")
	if store != null:
		assert_true(absf(store.width - (5.0 - 0.24)) < 0.001,
			"La porta del magatzem oest ha d'omplir el buit de 5 m menys el marc")
	var consulta := root.get_node_or_null("PortaConsultaExterna") as Door
	assert_true(consulta != null, "Falta la porta de la consulta externa")
	if consulta != null:
		assert_true(absf(consulta.width - (4.0 - 0.24)) < 0.001,
			"La porta de la consulta ha d'omplir el buit de 4 m menys el marc")
	# Obrir la primera porta ha de desactivar el cos tancat, deixar el gir
	# sense col·lisió i activar la de les fulles obertes en acabar.
	var first := root.get_node("PortaRecuperacioCorredor") as Door
	first._toggle()
	assert_true(first._open, "La porta s'ha de poder obrir")
	assert_true(first._col_shape.disabled, "En obrir-se la porta el pas ha de quedar lliure")
	assert_eq(first._open_col_shapes.size(), 2,
		"Una porta doble oberta ha de tenir col·lisió a les dues fulles")
	for raw_col in first._open_col_shapes:
		var col := raw_col as CollisionShape3D
		assert_true(col.disabled, "Durant el gir les fulles no poden desplaçar el jugador")
	first._on_swing_finished()
	for raw_col in first._open_col_shapes:
		var col := raw_col as CollisionShape3D
		assert_false(col.disabled, "Un cop oberta, cada fulla ha de ser sòlida")


func test_elevator_shafts_extend_deeper_into_east_wing() -> void:
	# Els ascensors no poden ser dues capses de 0,4 m de fons: la caixa travessa
	# la paret x=8 per l'obertura ELEVATOR_SHAFT_GAP i s'allarga cap a l'ala est.
	var front_inner_x := HospitalCore.ELEV_X + HospitalCore.ELEV_THICK * 0.5
	var shaft_depth := HospitalCore.ELEV_BACK_X - front_inner_x
	assert_true(shaft_depth >= 1.5,
		"La fossa dels ascensors ha de tenir prou fondària (%.2f m)" % shaft_depth)
	assert_true(HospitalCore.ELEV_BACK_X > 8.21 + 0.4,
		"El fons de la caixa ha de quedar dins l'ala est, més enllà de la paret x=8 (x=%.2f)" % HospitalCore.ELEV_BACK_X)
	assert_eq(HospitalCore.ELEV_BACK_WALL, 0.26, "La paret del fons ha de tenir gruix estructural")
	assert_eq(HospitalShell.ELEVATOR_SHAFT_GAP,
		Vector2(HospitalCore.ELEV_Z0, HospitalCore.ELEV_Z1),
		"L'obertura de la paret x=8 ha de coincidir amb la caixa dels ascensors")
	var shell_text := _read_text("res://scripts/hospital_shell.gd")
	assert_contains(shell_text, "ELEVATOR_SHAFT_GAP",
		"HospitalShell ha d'obrir la paret x=8 per on passa la caixa dels ascensors")
	assert_contains(shell_text, "wall_x(8.0, -HALF_Z, HALF_Z, GAP_X_EAST, walls, h, [ELEVATOR_SHAFT_GAP])",
		"La paret x=8 ha de deixar un buit de terra a sostre per a la caixa")
	var core_text := _read_text("res://scripts/hospital_core.gd")
	for expected in ["ELEV_BACK_PANEL", "ELEV_BACK_WALL", "outer_back_x"]:
		assert_contains(core_text, expected,
			"HospitalCore ha de construir la caixa allargada ('%s')" % expected)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(GAME_SCENE) as PackedScene
	if ps == null:
		assert_true(false, "No es pot carregar game.tscn")
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var bank := inst.get_node_or_null("World/NucliVertical/Ascensores") as Node3D
	assert_true(bank != null, "Ha d'existir la bateria d'ascensors")
	if bank != null:
		var boxes: Array[AABB] = []
		for node in bank.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			boxes.append(mi.global_transform * mi.get_aabb())
		assert_gt(boxes.size(), 0, "La caixa dels ascensors ha de tenir geometria")
		if not boxes.is_empty():
			var union := boxes[0]
			for i in range(1, boxes.size()):
				union = union.merge(boxes[i])
			var expected_outer := HospitalCore.ELEV_BACK_X + HospitalCore.ELEV_BACK_PANEL * 0.5 + HospitalCore.ELEV_BACK_WALL
			assert_true(union.end.x >= expected_outer - 0.08,
				"La caixa dels ascensors ha d'arribar fins al fons nou (x màx %.2f vs %.2f)" % [
					union.end.x, expected_outer])
			assert_true(union.end.x - front_inner_x >= 1.5,
				"La caixa dels ascensors ha de superar la fondària mínima (%.2f m)" % (
					union.end.x - front_inner_x))


func test_wake_delay_locks_player_facing_doctor() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var prev_woke := GameState.woke_up
	GameState.woke_up = false
	GameState.clear_modals()
	GameState.pending_arrival = &""
	var ps := load(GAME_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar game.tscn")
	if ps == null:
		GameState.woke_up = prev_woke
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	assert_true(GameState.has_modal(&"wake"),
		"Durant la pausa del despertar el control del jugador ha d'estar bloquejat")
	var player := tree.get_first_node_in_group("player") as Node3D
	var npcs := inst.get_node_or_null("NPCs")
	var doctor := npcs.get_child(0) as Node3D if npcs != null and npcs.get_child_count() > 0 else null
	var camera := player.get_node_or_null("Head/Camera3D") as Node3D if player != null else null
	assert_true(player != null and doctor != null and camera != null,
		"Cal jugador, càmera i Doctor Garcia a l'escena")
	if player != null and doctor != null and camera != null:
		var eye := camera.global_position
		var target := doctor.global_position + Vector3(0.0, 1.55, 0.0)
		var look := -camera.global_transform.basis.z
		var to_target := target - eye
		assert_true(to_target.length() > 0.1, "El Doctor ha de ser a davant del jugador")
		assert_true(look.normalized().dot(to_target.normalized()) > 0.99,
			"La càmera ha d'apuntar al Doctor durant la pausa del despertar (dot=%.3f)" % (
				look.normalized().dot(to_target.normalized())))
		var doctor_front := -doctor.global_transform.basis.z
		var to_player := (eye - doctor.global_position)
		to_player.y = 0.0
		assert_true(doctor_front.dot(to_player.normalized()) > 0.9,
			"El Doctor ha de mirar el jugador des del primer fotograma (dot=%.3f)" % (
				doctor_front.dot(to_player.normalized())))
	tree.root.remove_child(inst)
	inst.free()
	assert_false(GameState.has_modal(&"wake"),
		"En descarregar l'escena abans del diàleg s'ha de retirar el modal de la pausa")
	GameState.clear_modals()
	GameState.woke_up = prev_woke


func test_doctor_garcia_spawner() -> void:
	var text := _read_text(SPAWNER_PATH)
	assert_contains(text, "Doctor Garcia", "L'spawner ha de crear el Doctor Garcia")
	assert_contains(text, "doctor_garcia", "El diàleg associat ha de ser doctor_garcia")
	assert_contains(text, "\"yaw\": PI", "El Doctor Garcia ha de néixer mirant el jugador")
	var model := NPC.model_path_for(&"doctor_garcia")
	assert_true(model.ends_with("base_male.glb"), "El Doctor Garcia ha d'usar el cos modular masculí")


## Si el Doctor mor amagat (adormit a casa o absent per horari), el cadàver
## ha de quedar visible i saquejable: `hide_actor` l'amaga a ell i, per
## herència, el `CorpseLoot` fill seu.
func test_doctor_garcia_killed_hidden_leaves_visible_lootable_corpse() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null and tree.root.is_inside_tree(), "Hi ha d'haver SceneTree")
	if tree == null or not tree.root.is_inside_tree():
		return
	for mode in ["sleeping", "away"]:
		GameState.dead_enemies.erase("hospital_doctor_garcia")
		GameState.looted_items.erase("corpse_hospital_doctor_garcia")
		var spawner = load(SPAWNER_PATH).new()
		tree.root.add_child(spawner)
		track(spawner)
		var doctor: NPC = null
		for node in tree.get_nodes_in_group("npcs"):
			if node is NPC and String((node as NPC).dialogue_id) == "doctor_garcia":
				doctor = node as NPC
				break
		assert_true(doctor != null, "Hi ha d'haver el Doctor Garcia (%s)" % mode)
		if doctor == null:
			continue
		if mode == "sleeping":
			doctor._routine.sleep_at_home()
		else:
			doctor._routine.hide_actor()
			doctor._away = true
		assert_false(doctor.visible, "Amagat no es veu (%s)" % mode)
		doctor.take_damage_from(&"balles", 9999.0, &"player")
		assert_true(doctor.is_dead(), "El Doctor ha de morir (%s)" % mode)
		assert_true(doctor.visible, "El cadàver ha de quedar visible (%s)" % mode)
		assert_true(doctor.corpse_loot() != null, "El cadàver ha de tenir zona de saqueig (%s)" % mode)
		if doctor.corpse_loot() != null:
			assert_true(doctor.corpse_loot().is_visible_in_tree(),
				"La zona de saqueig ha de ser visible a l'arbre (%s)" % mode)
		assert_true(bool(DialogueManager.get_flag("garcia_mort", false)),
			"La mort ha de desar el flag garcia_mort (%s)" % mode)
		tree.root.remove_child(spawner)
		spawner.free()
		GameState.dead_enemies.erase("hospital_doctor_garcia")
		GameState.looted_items.erase("corpse_hospital_doctor_garcia")
		DialogueManager.set_flag("garcia_mort", false)


func test_doctor_garcia_dialogue_content() -> void:
	assert_true(FileAccess.file_exists(DIALOGUE_PATH), "Ha d'existir el diàleg del Doctor Garcia")
	var parsed: Variant = JSON.parse_string(_read_text(DIALOGUE_PATH))
	assert_true(parsed is Dictionary, "El diàleg ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var dlg: Dictionary = parsed as Dictionary
	assert_eq(String(dlg.get("display_name", "")), "Doctor Garcia")
	var nodes: Dictionary = dlg.get("nodes", {})
	assert_has_key(nodes, "wake", "Cal un node de despertar")
	assert_has_key(nodes, "after", "Cal un node per a les converses posteriors")
	var wake: Dictionary = nodes.get("wake", {})
	var wake_text := String(wake.get("text", ""))
	assert_contains(wake_text, "coma", "El metge ha de dir que el jugador estava en coma")
	var explicacio: Dictionary = nodes.get("explicacio", {})
	var expl_text := String(explicacio.get("text", ""))
	assert_contains(expl_text, "vaixell", "El metge ha de parlar del vaixell")
	assert_contains(expl_text, "expedició", "El jugador formava part d'una expedició")
	var seguir: Dictionary = nodes.get("seguir", {})
	var seguir_text := String(seguir.get("text", ""))
	assert_contains(seguir_text, "Alcalde", "El metge ha de parlar de l'Alcalde")
	assert_contains(seguir_text, "ajuntament", "L'Alcalde espera a l'ajuntament")
	# Si l'Alcalde ja ha marxat, el metge no pot dir que hi segueix esperant.
	assert_has_key(nodes, "marxat_decebut", "Cal una branca del metge per la marxa de l'Alcalde")
	assert_contains(_read_text(DIALOGUE_PATH), "alcalde_marxat",
		"El metge ha de reaccionar quan l'Alcalde ha marxat")


func test_doctor_rewards_are_first_aid_kits() -> void:
	var parsed: Variant = JSON.parse_string(_read_text(DIALOGUE_PATH))
	assert_true(parsed is Dictionary, "El diàleg ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var nodes: Dictionary = (parsed as Dictionary).get("nodes", {})
	var seguir: Dictionary = nodes.get("seguir", {})
	var med_check_kit := false
	for raw in seguir.get("choices", []):
		if not (raw is Dictionary):
			continue
		var choice := raw as Dictionary
		var check := choice.get("check", {}) as Dictionary
		if String(check.get("attr", "")) != "medicina":
			continue
		for eff in choice.get("effects", []):
			if eff is Dictionary and String((eff as Dictionary).get("item", "")) == "kit_primers_auxilis":
				med_check_kit = int((eff as Dictionary).get("count", 0)) == 1
	assert_true(med_check_kit,
		"L'speech check de Medicina del despertar ha de donar un kit de primers auxilis")
	var givethings: Dictionary = nodes.get("givethings_exec", {})
	var reward_kit := false
	for eff in givethings.get("effects", []):
		if eff is Dictionary and String((eff as Dictionary).get("item", "")) == "kit_primers_auxilis":
			reward_kit = int((eff as Dictionary).get("count", 0)) == 1
	assert_true(reward_kit,
		"La recompensa posterior a l'Alcalde ha de ser un kit de primers auxilis")
	assert_false(_read_text(DIALOGUE_PATH).contains("\"item\": \"medkit\""),
		"El diàleg ja no ha de donar l'antiga banda sota l'àlies medkit")


func test_hospital_loot_is_basic_loot_bandages_and_rare_kits() -> void:
	var pool := ItemDB.hospital_loot_pool()
	for id in ItemDB.basic_loot_pool():
		assert_true(pool.has(id), "El botí de l'hospital ha d'incloure el loot bàsic %s" % id)
	assert_true(pool.has(&"banda_medicinal"), "El botí de l'hospital ha d'incloure bandes medicinals")
	assert_false(pool.has(&"kit_primers_auxilis"),
		"El kit surt per substitució rara de les bandes, no directament de la pool")
	assert_false(pool.has(&"municio_plom"), "L'hospital no ha de donar municions")
	assert_false(pool.has(&"kit_reparacio"), "L'hospital no ha de donar kits de reparació")
	for asset in ["cabinet", "file_cabinet", "locker", "shelf", "crate", "med_cart"]:
		var profile := LootPropCatalog.profile_for(&"hospital", asset)
		assert_eq(String(profile.get("pool", "")), "hospital",
			"El contenidor %s de l'hospital ha de fer servir la pool hospital" % asset)
		var rare := profile.get("rare", {}) as Dictionary
		assert_true(rare.has(&"banda_medicinal"),
			"El contenidor %s ha de permetre canviar la banda per un kit" % asset)
	for asset in ["cleaning_cart", "bin"]:
		assert_eq(String(LootPropCatalog.profile_for(&"hospital", asset).get("pool", "")), "basic",
			"El contenidor %s continua amb el botí bàsic" % asset)
	assert_true(ItemDB.HOSPITAL_KIT_REPLACEMENT_CHANCE > 0.0
		and ItemDB.HOSPITAL_KIT_REPLACEMENT_CHANCE < 0.25,
		"La possibilitat de kit ha de ser petita")
	var replacements := ItemDB.hospital_loot_replacements()
	var hit: Array = [{"id": &"banda_medicinal", "count": 1}]
	LootContainer.apply_rare_replacements(
		hit, replacements, ItemDB.HOSPITAL_KIT_REPLACEMENT_CHANCE * 0.5)
	assert_eq(StringName(hit[0].get("id", &"")), &"kit_primers_auxilis",
		"Amb una tirada per sota de la probabilitat la banda esdevé kit")
	var miss: Array = [{"id": &"banda_medicinal", "count": 1}]
	LootContainer.apply_rare_replacements(miss, replacements, 0.99)
	assert_eq(StringName(miss[0].get("id", &"")), &"banda_medicinal",
		"Amb una tirada per sobre es manté la banda")
	var other: Array = [{"id": &"ferralla", "count": 2}]
	LootContainer.apply_rare_replacements(other, replacements, 0.0)
	assert_eq(StringName(other[0].get("id", &"")), &"ferralla",
		"La substitució rara només afecta les bandes")


func test_iron_bar_is_at_the_hospital_exit() -> void:
	var text := _read_text(WORLD_PATH)
	assert_contains(text, "res://scripts/item_pickup.gd",
		"L'hospital ha de poder col·locar objectes recollibles")
	assert_contains(text, "_place_item_pickup(&\"barra_ferro\"",
		"La barra de ferro ha de ser a la sortida de l'hospital")


func test_exit_door_has_a_threshold_that_covers_the_floor_gap() -> void:
	# La solera i les rajoles s'aturen 1 cm dins la cara interior del mur sud
	# (z = 27,78), però a l'obertura de sortida no hi ha mur: la franja fins a
	# la cara exterior (z = 28,21) quedava sense terra i es veia el buit.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(GAME_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar game.tscn")
	if ps == null:
		return
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var threshold := inst.get_node_or_null("World/Terra/LlindarSortida") as MeshInstance3D
	assert_true(threshold != null,
		"La porta de sortida ha de tenir un llindar que tapi el forat del terra")
	if threshold == null:
		return
	var box := threshold.global_transform * threshold.get_aabb()
	var clear_x0: float = HospitalShell.EXIT_GAP.x + 0.10
	var clear_x1: float = HospitalShell.EXIT_GAP.y - 0.10
	assert_true(box.position.x <= clear_x0 and box.end.x >= clear_x1,
		"El llindar ha de cobrir tota l'obertura entre brancals (x %.2f..%.2f)" % [
			box.position.x, box.end.x])
	var floor_edge := HospitalShell.FLOOR_SIZE.y * 0.5 - 0.22
	assert_true(box.position.z <= floor_edge and box.end.z >= HospitalShell.HALF_Z + HospitalShell.WALL_T * 0.5,
		"El llindar ha d'anar de la vora del terra (z %.2f) fins passada la cara exterior del mur (z %.2f)" % [
			floor_edge, HospitalShell.HALF_Z + HospitalShell.WALL_T * 0.5])
	assert_true(box.end.y >= HospitalFinishes.FLOOR_Y - 0.005,
		"La cara superior del llindar ha de quedar enrasada amb les rajoles (y %.3f)" % box.end.y)
	assert_true(box.position.y < 0.0,
		"El llindar ha de baixar fins a la solera perquè no quedi buit a sota")


func test_equipped_weapons_have_a_first_person_viewmodel() -> void:
	assert_true(ResourceLoader.exists("res://scripts/weapon_viewmodel.gd"),
		"Ha d'existir el model d'arma en primera persona")
	var player_text := _read_text("res://scripts/player.gd")
	assert_contains(player_text, "WeaponViewmodel", "El jugador ha de crear el model de l'arma")
	assert_contains(player_text, "play_attack", "L'atac ha d'animar el model de l'arma")
	var vm_text := _read_text("res://scripts/weapon_viewmodel.gd")
	assert_contains(vm_text, "WeaponModelLibrary", "El model ha de carregar les armes del PSX Mega Pack")
	assert_contains(vm_text, "WeaponModelLibraryScript.make", "El viewmodel ha de provar el model del pack")
	assert_contains(vm_text, "equipment_changed", "El model ha de reaccionar a l'equipament")
	assert_true(ResourceLoader.exists("res://scripts/weapon_model_library.gd"),
		"Ha d'existir la biblioteca de models d'arma del pack")
	var lib_text := _read_text("res://scripts/weapon_model_library.gd")
	assert_contains(lib_text, "barra_ferro", "La biblioteca ha de tenir el model de la barra de ferro")
