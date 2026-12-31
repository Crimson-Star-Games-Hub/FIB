@tool
extends McpTestSuite
## So propi de cada lloc (`ZoneAudio` + camp `soundscape` de la fitxa): que les
## dades de Ciudad Caos siguin bones, que l'horari funcioni, que la campana
## toqui a l'hora i que La Colonia calli la remor de la ciutat.

const REGISTRY := preload("res://scripts/locations/location_registry.gd")
const DISTRICTS := ["caos_arrabal", "caos_casco", "caos_ensanche", "caos_estacion"]
## Veus alhora per districte: prou per sentir-hi vida sense carregar el mesclador.
const MAX_LOOPS := 12
const MAX_CALLS := 8


func suite_name() -> String:
	return "zone_audio"


func _soundscape(id: String) -> Dictionary:
	return REGISTRY.by_id(id).soundscape


func _build(id: String) -> ZoneAudio:
	var audio := ZoneAudio.new()
	audio.setup(_soundscape(id))
	track(audio)
	(Engine.get_main_loop() as SceneTree).root.add_child(audio)
	return audio


func test_districts_have_their_own_sound() -> void:
	var tables := {}
	for id: String in DISTRICTS:
		assert_eq(REGISTRY.by_id(id).ambience, &"city", "%s ha de tenir el llit de ciutat" % id)
		var sound := _soundscape(id)
		var kinds: Array = []
		for spec: Array in sound["loops"]:
			kinds.append(spec[0])
		assert_between(id, kinds.size(), 6, MAX_LOOPS)
		assert_between(id, (sound["calls"] as Array).size(), 3, MAX_CALLS)
		kinds.sort()
		assert_false(tables.has(kinds), "%s sona igual que un altre barri" % id)
		tables[kinds] = true
		assert_false(REGISTRY.by_id(id).ambient_life.has("audio_focus"),
			"%s no pot tenir els sons en dos llocs" % id)


func assert_between(label: String, value: int, low: int, high: int) -> void:
	assert_true(value >= low and value <= high, "%s: %d fora de %d..%d" % [label, value, low, high])


func test_sound_tables_are_valid() -> void:
	for id: String in MapScreen.map_ids():
		var sound := _soundscape(id)
		if sound.is_empty():
			continue
		var bounds: Dictionary = REGISTRY.by_id(id).map["bounds"]
		var names := {}
		for group: String in ["loops", "calls", "chimes"]:
			for spec: Array in sound.get(group, []):
				var label := "%s/%s" % [id, spec[1]]
				assert_false(names.has(spec[1]), "%s és repetit" % label)
				names[spec[1]] = true
				var pos: Vector3 = spec[2]
				assert_true(pos.x >= float(bounds["x0"]) and pos.x <= float(bounds["x1"])
					and pos.z >= float(bounds["z0"]) and pos.z <= float(bounds["z1"]), "%s és fora del lloc" % label)
				assert_true(float(spec[3]) < 0.0 and float(spec[4]) < float(spec[5]), "%s: volum o abast" % label)
				if group == "loops":
					assert_true(AmbienceSoundLibrary.positional_loop_stream(spec[0]) != null, "%s: bucle desconegut" % label)
				else:
					var paths: Array = AmbienceSoundLibrary.CALLS.get(spec[0], [])
					assert_gt(paths.size(), 0, "%s: so desconegut" % label)
					for path: String in paths:
						assert_true(ResourceLoader.exists(path), "Falta %s" % path)
				if group == "calls":
					assert_true(float(spec[7][0]) >= 2.0 and float(spec[7][1]) > float(spec[7][0]), "%s: espera" % label)
					assert_true(float(spec[8][0]) >= 0.35 and float(spec[8][1]) <= 1.3, "%s: to" % label)


func test_layers_follow_the_clock() -> void:
	var casco := _build("caos_casco")
	casco._apply_hour(12.0, false)
	assert_true(casco.is_layer_active(&"ColomsPlaza"), "De dia hi ha coloms")
	assert_false(casco.is_layer_active(&"GrillsRibera"), "De dia no hi ha grills")
	assert_true(casco.is_layer_active(&"SeguraPonent"), "El riu sona sempre")
	assert_true(casco.layer_player(&"SeguraPonent").playing, "El bucle ha d'estar en marxa")
	casco._apply_hour(22.0, false)
	assert_false(casco.is_layer_active(&"ColomsPlaza"), "De nit els coloms callen")
	assert_true(casco.is_layer_active(&"GraderiaCoso"), "Al vespre hi ha gent a El Coso")
	assert_true(casco.is_layer_active(&"GrillsRibera"), "De nit canten els grills")


func test_bell_rings_only_at_its_hours() -> void:
	var casco := _build("caos_casco")
	var bell: AudioStreamPlayer3D = casco.get_node("CampanaCatedral")
	casco._on_hour_changed(9, 1)
	assert_true(bell.stream == null, "A les nou no toca")
	casco._on_hour_changed(12, 1)
	assert_true(bell.stream != null and bell.max_polyphony > 1, "Al migdia toca, i els tocs s'encavalquen")


func test_colonia_is_quiet() -> void:
	var ensanche := _build("caos_ensanche")
	assert_true(ensanche.quiet_db_at(Vector3(-26.0, 1.7, -24.0)) < -6.0, "Dins de la reixa calla la ciutat")
	assert_eq(ensanche.quiet_db_at(Vector3(0.0, 1.7, 0.0)), 0.0, "A la plaça la ciutat sona sencera")
	var base := AmbientDirector.bed_db()
	ensanche._set_quiet(-11.0)
	assert_eq(AmbientDirector.bed_db(), base - 11.0, "El llit de fons ha de baixar")
	ensanche.get_parent().remove_child(ensanche)
	assert_eq(AmbientDirector.bed_db(), base, "En marxar, el llit torna al seu nivell")


func test_city_bed_changes_at_night() -> void:
	var clock := (Engine.get_main_loop() as SceneTree).root.get_node("DayNight")
	var before := float(clock.time_of_day)
	var scene := SceneTransitions.scene_path("caos_arrabal")
	clock.set_time(12.0)
	assert_eq(AmbientDirector._track_for(scene), AmbientDirector.CITY_DAY)
	clock.set_time(23.5)
	assert_eq(AmbientDirector._track_for(scene), AmbientDirector.CITY_NIGHT)
	clock.set_time(before)
	for path in [AmbientDirector.CITY_DAY, AmbientDirector.CITY_NIGHT]:
		assert_true(ResourceLoader.exists(path), "Falta %s" % path)


func test_scene_builds_the_soundscape() -> void:
	assert_contains(FileAccess.get_file_as_string("res://scripts/location_scene.gd"), "ZoneAudio.new()")
	for id: String in DISTRICTS:
		var state := (load(SceneTransitions.scene_path(id)) as PackedScene).get_state()
		var script: Script = null
		for i in state.get_node_property_count(0):
			if state.get_node_property_name(0, i) == &"script":
				script = state.get_node_property_value(0, i)
		while script != null and script.resource_path != "res://scripts/location_scene.gd":
			script = script.get_base_script()
		assert_true(script != null, "%s no hereta de l'escena base" % id)
