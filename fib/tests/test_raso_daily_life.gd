@tool
extends McpTestSuite
## Proves de la vida diària d'El Raso: horaris del mercat i descans de Paco,
## fanals que s'encenen de nit, finestres enceses a les cases habitades, fum
## de xemeneia als àpats, rellotge de l'ajuntament, campana de l'església i
## portes de les cases tancades tapiades amb taulons (sense text emergent).

const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_SCENE := "res://scenes/raso.tscn"
const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const RASO_RANCH := "res://scripts/raso_ranch.gd"
const DAILY_LIFE := "res://scripts/raso_daily_life.gd"
const CommunityScript := preload("res://scripts/raso_community.gd")
const DailyLifeScript := preload("res://scripts/raso_daily_life.gd")

var _old_time := 12.0
var _old_day := 1


func suite_name() -> String:
	return "raso_daily_life"


func setup() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		_old_time = float(clock.get("time_of_day"))
		_old_day = int(clock.get("day"))
		clock.set_time(12.0)


func teardown() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		clock.set("day", _old_day)
		clock.set_time(_old_time)


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_market_and_ranch_schedules() -> void:
	assert_true(CommunityScript.MARKET_HOURS.size() >= 1,
		"El mercat ha de tenir un horari definit")
	assert_true(CommunityScript.is_market_open(8.0), "El mercat obre a les 8:00")
	assert_true(CommunityScript.is_market_open(12.0), "Al migdia el mercat és obert")
	assert_true(CommunityScript.is_market_open(19.9), "El mercat és obert fins a les 20:00")
	assert_false(CommunityScript.is_market_open(7.9), "Abans de les 8:00 el mercat és tancat")
	assert_false(CommunityScript.is_market_open(20.0), "A les 20:00 el mercat tanca")
	assert_false(CommunityScript.is_market_open(2.0), "De nit el mercat és tancat")
	var spawner := _read_text(RASO_SPAWNER)
	assert_contains(spawner, "CommunityScript.MARKET_HOURS",
		"En Joaquín ha de tenir l'horari del mercat")
	assert_contains(spawner, "\"home_position\": RanchScript.PACO_HOME_POSITION, \"sleeps_at_night\": true",
		"En Paco ha de plegar de nit")
	assert_contains(spawner, "RanchScript.PACO_HOME_POSITION",
		"En Paco ha de caminar fins al porxo de la casa ranxera de nit")
	var home := RasoRanch.PACO_HOME_POSITION
	assert_true(absf(home.x) <= 78.0 and home.z >= -90.0 and home.z <= 100.0,
		"El punt de descans d'en Paco ha de ser dins dels límits del poble")
	assert_true(home.distance_to(RasoRanch.HOUSE_POSITION) < 6.0,
		"El punt de descans d'en Paco ha de ser a prop de la casa ranxera")


func test_lights_only_on_at_night() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	var life = DailyLifeScript.new()
	tree.root.add_child(life)
	track(life)
	var light := OmniLight3D.new()
	light.light_energy = 2.5
	tree.root.add_child(light)
	track(light)
	life.register_light(light, 2.5, false, true)
	assert_eq(life.light_count(), 1, "El llum s'ha de registrar")
	clock.set_time(12.0)
	life._refresh_source_state()
	life._apply_all()
	assert_true(light.light_energy <= 0.001, "De dia els fanals estan apagats")
	clock.set_time(22.0)
	life._refresh_source_state()
	life._apply_all()
	assert_true(absf(light.light_energy - 2.5) < 0.01,
		"De nit els fanals s'encenen amb la seva energia base")
	assert_true(life.lamp_night_level(0.0) <= 0.001, "Sense nit, nivell de fanal nul")
	assert_true(life.lamp_night_level(1.0) >= 0.999, "Amb nit plena, fanal encès")
	# Un llum sempre encès (balisa vermella) també funciona de dia.
	var beacon := OmniLight3D.new()
	tree.root.add_child(beacon)
	track(beacon)
	life.register_light(beacon, 0.8, false, false)
	clock.set_time(12.0)
	life._refresh_source_state()
	life._apply_all()
	assert_true(absf(beacon.light_energy - 0.8) < 0.01,
		"La balisa sempre encesa no s'ha d'apagar de dia")


func test_house_windows_and_chimney_smoke_follow_time() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	var life = DailyLifeScript.new()
	tree.root.add_child(life)
	track(life)
	life.register_house(Vector3(10.0, 0.0, 10.0), 0.0, 1, &"remedios")
	life.register_house(Vector3(-10.0, 0.0, 10.0), 0.0, 2, &"generic:oest_nord")
	life.register_house(Vector3(0.0, 0.0, 10.0), 0.0, 1, &"")
	assert_eq(life.house_count(), 2, "Les cases buides no es registren per a llums i fum")
	# Migdia: finestres apagades i sense fum.
	clock.set_time(12.0)
	life._refresh_source_state()
	life._apply_all()
	assert_eq(life.lit_window_count(), 0, "De dia les finestres estan apagades")
	assert_eq(life.smoking_house_count(), 0, "Al migdia no surt fum de xemeneia")
	# Vespre/nit: finestres enceses i fum de sopar.
	clock.set_time(21.0)
	life._refresh_source_state()
	life._apply_all()
	assert_eq(life.lit_window_count(), 6,
		"De nit s'encenen totes les finestres de les cases habitades (2 + 4)")
	assert_eq(life.smoking_house_count(), 2, "Al vespre fuma la xemeneia de les cases habitades")
	# Matí: finestres apagades però fum d'esmorzar.
	clock.set_time(7.0)
	life._refresh_source_state()
	life._apply_all()
	assert_eq(life.lit_window_count(), 0, "De matí les finestres estan apagades")
	assert_eq(life.smoking_house_count(), 2, "Al matí surt fum de xemeneia")
	# Un resident mort deixa la casa a les fosques i sense fum.
	var had_dead := GameState.dead_enemies.has("raso_remedios")
	var prev: Variant = GameState.dead_enemies.get("raso_remedios", null)
	GameState.dead_enemies["raso_remedios"] = {
		"position": Vector3.ZERO, "yaw": 0.0, "scene": "res://scenes/raso.tscn"}
	clock.set_time(21.0)
	life._refresh_source_state()
	life._apply_all()
	assert_eq(life.lit_window_count(), 4, "La casa d'un mort no encén les finestres")
	assert_eq(life.smoking_house_count(), 1, "La casa d'un mort no fa fum")
	if had_dead:
		GameState.dead_enemies["raso_remedios"] = prev
	else:
		GameState.dead_enemies.erase("raso_remedios")


func test_clock_hands_and_bell_schedule() -> void:
	var noon := DailyLifeScript.clock_rotations(12.0)
	assert_true(absf(noon.x) < 0.001 and absf(noon.y) < 0.001,
		"A les 12:00 les dues agulles apunten amunt")
	var three := DailyLifeScript.clock_rotations(3.0)
	assert_true(absf(three.x + PI * 0.5) < 0.001,
		"A les 3:00 l'agulla de les hores apunta a la dreta (sentit horari)")
	assert_true(absf(three.y) < 0.001, "A les 3:00 l'agulla dels minuts apunta amunt")
	var six_thirty := DailyLifeScript.clock_rotations(6.5)
	assert_true(absf(six_thirty.x + TAU * 6.5 / 12.0) < 0.001,
		"A les 6:30 l'agulla de les hores apunta avall (passada mitja hora)")
	assert_true(absf(six_thirty.y + PI) < 0.001,
		"A les 6:30 l'agulla dels minuts apunta avall")

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var life = DailyLifeScript.new()
	tree.root.add_child(life)
	track(life)
	life.build_town_hall_clock(Vector3(19.0, 0.0, -42.0))
	life.build_church_bell(Vector3(-28.0, 0.0, -42.0))
	assert_true(life.has_clock(), "El rellotge de l'ajuntament s'ha de construir")
	assert_true(life.get_node_or_null("CampanaEsglesia") != null,
		"La campana de l'església ha de tenir reproductor 3D")
	assert_true(life.get_node_or_null("RellotgeAjuntament/AguilaHores") != null,
		"Falta l'agulla de les hores del rellotge")
	assert_true(life.get_node_or_null("RellotgeAjuntament/AguilaMinuts") != null,
		"Falta l'agulla dels minuts del rellotge")
	life._apply_clock(3.0)
	assert_true(absf(life.clock_hour_rotation() + PI * 0.5) < 0.001,
		"L'agulla de les hores ha de girar segons l'hora")
	life._apply_clock(12.0)
	assert_true(absf(life.clock_minute_rotation()) < 0.001,
		"A les 12:00 l'agulla dels minuts ha de quedar amunt")
	assert_eq(DailyLifeScript.bell_toll_count(9), DailyLifeScript.BELL_TOLLS,
		"A l'inici de la pregària del matí la campana toca")
	assert_eq(DailyLifeScript.bell_toll_count(12), DailyLifeScript.BELL_TOLLS,
		"Al migdia la campana toca")
	assert_eq(DailyLifeScript.bell_toll_count(18), DailyLifeScript.BELL_TOLLS,
		"A l'inici de la pregària del vespre la campana toca")
	assert_eq(DailyLifeScript.bell_toll_count(10), 0,
		"A les hores normals la campana no toca")
	life._on_hour_changed(9, 3)
	assert_eq(life.pending_bell_tolls(), DailyLifeScript.BELL_TOLLS,
		"L'hora de campana ha de programar els tocs")
	life._on_hour_changed(9, 3)
	assert_eq(life.pending_bell_tolls(), DailyLifeScript.BELL_TOLLS,
		"No s'han de duplicar els tocs de la mateixa hora")
	life._update_bell(0.0)
	assert_eq(life.pending_bell_tolls(), DailyLifeScript.BELL_TOLLS - 1,
		"El primer toc ha de sonar i descomptar-se")
	var stream: AudioStreamWAV = DailyLifeScript.bell_stream()
	assert_true(stream != null and stream.data.size() > 1000,
		"El so de la campana s'ha de generar amb dades PCM")
	assert_eq(stream.format, AudioStreamWAV.FORMAT_16_BITS, "El so ha de ser PCM de 16 bits")
	assert_true(DailyLifeScript.is_smoke_hour(7.0) and DailyLifeScript.is_smoke_hour(20.0),
		"Les hores dels àpats han de fer fum")
	assert_false(DailyLifeScript.is_smoke_hour(14.0), "A mitja tarda no toca fum d'àpat")


func test_sealed_house_doors_and_daily_life_hooks_in_world() -> void:
	var text := _read_text(RASO_WORLD)
	assert_false(text.contains("interior encara no"),
		"El món no ha de tenir cap missatge d'interior no accessible")
	assert_false(text.contains("_door_placeholder"),
		"Les cases ja no han de fer servir portes placeholder")
	for marker in [
		"raso_daily_life.gd", "VidaDiaria", "_daily_life.build_town_hall_clock",
		"_daily_life.build_church_bell", "_register_night_light",
	]:
		assert_contains(text, marker, "Falta '%s' a raso_world.gd" % marker)
	var houses := _read_text("res://scripts/raso_houses.gd")
	for marker in ["_sealed_door", "_daily_life.register_house", "generic:oest_nord",
			"generic:sud_lluny"]:
		assert_contains(houses, marker, "Falta '%s' a raso_houses.gd" % marker)


func test_raso_scene_has_daily_life_runtime() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var packed := load(RASO_SCENE) as PackedScene
	if packed == null:
		assert_true(false, "No es pot carregar raso.tscn")
		return
	var scene := packed.instantiate()
	tree.root.add_child(scene)
	track(scene)
	var world := scene.get_node_or_null("World")
	assert_true(world != null, "Falta el node World a raso.tscn")
	var life := scene.get_node_or_null("World/VidaDiaria")
	assert_true(life != null, "Ha d'existir el node VidaDiaria dins del món")
	if life == null:
		return
	assert_true(int(life.call("house_count")) >= 10,
		"Les cases habitades del poble han d'estar registrades a la vida diària")
	assert_true(int(life.call("light_count")) >= 10,
		"Els fanals i llums exteriors han d'estar registrats a la vida diària")
	assert_true(bool(life.call("has_clock")), "El rellotge de l'ajuntament ha d'existir")
	assert_true(life.get_node_or_null("CampanaEsglesia") != null,
		"La campana de l'església ha d'existir a l'escena")
	var sealed := world.find_children("PortaTapiada", "Node3D", true, false)
	assert_eq(sealed.size(), 9,
		"Totes les cases sense interior han de tenir la porta tapiada (n'hi ha %d)" % sealed.size())
	var placeholder_doors := 0
	for node in world.find_children("*", "Node3D", true, false):
		var msg := String(node.get("placeholder_message")) if node.get("placeholder_message") != null else ""
		if not msg.is_empty():
			placeholder_doors += 1
	assert_eq(placeholder_doors, 0,
		"Cap porta d'El Raso no ha de mostrar el missatge d'interior no accessible")
