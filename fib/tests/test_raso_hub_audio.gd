@tool
extends McpTestSuite
## Identitat sonora del hub d'El Raso: capes posicionals/ambientals (neó del
## motel, xerrameca del mercat, ràdio d'una finestra, vent als cables i
## ocells), els seus bucles propis i la configuració de veu del repartiment.

const HUB_AUDIO := "res://scripts/raso_hub_audio.gd"
const HubAudioScript := preload("res://scripts/raso_hub_audio.gd")
const Lib := preload("res://scripts/ambience_sound_library.gd")
const KEYS: Array[StringName] = [&"neon", &"market_chatter", &"radio", &"wires", &"birds"]


func suite_name() -> String:
	return "raso_hub_audio"


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func _read_json(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(text)
	return parsed as Dictionary if parsed is Dictionary else {}


func test_hub_positional_loops_exist_and_are_looped() -> void:
	for key in KEYS:
		assert_true(Lib.POSITIONAL_LOOPS.has(key), "Falta el bucle del hub '%s'" % key)
		var path := Lib.positional_loop_path(key)
		assert_true(path.begins_with("res://assets/Sounds/Ambiance/hub/"),
			"El so '%s' ha de ser propi del hub (%s)" % [key, path])
		assert_true(ResourceLoader.exists(path), "Falta el fitxer de so '%s'" % path)
		var stream := Lib.positional_loop_stream(key)
		assert_true(stream != null, "El bucle '%s' ha de carregar" % key)
		if stream is AudioStreamWAV:
			var wav := stream as AudioStreamWAV
			assert_eq(wav.loop_mode, AudioStreamWAV.LOOP_FORWARD,
				"El so '%s' ha de quedar en bucle" % key)
			assert_true(wav.data.size() > 20000, "El so '%s' ha de tenir prou mostres" % key)


func test_hub_audio_module_layers_follow_schedule() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	var hub = HubAudioScript.new()
	track(hub)
	tree.root.add_child(hub)
	assert_eq(hub.layer_count(), 5, "Hi ha d'haver cinc capes sonores al hub")
	for key in KEYS:
		var player = hub.layer_player(key)
		assert_true(player != null, "Falta el reproductor de '%s'" % key)
		if player != null:
			assert_eq(player.bus, &"Ambience", "La capa '%s' ha de sonar al bus Ambience" % key)
			assert_true(player.stream != null, "La capa '%s' ha de tenir flux" % key)
	# Migdia: mercat, cables i ocells; sense neó ni ràdio de vespre.
	hub._apply_hour(12.0, false)
	assert_true(hub.is_layer_active(&"market_chatter"), "Al migdia hi ha xerrameca de mercat")
	assert_true(hub.is_layer_active(&"birds"), "De dia hi ha ocells")
	assert_true(hub.is_layer_active(&"wires"), "El vent als cables sona sempre")
	assert_false(hub.is_layer_active(&"neon"), "De dia el neó del motel està apagat")
	assert_false(hub.is_layer_active(&"radio"), "La ràdio de la finestra és de vespre")
	# Vespre: neó i ràdio encesos, mercat tancat, ocells callats.
	hub._apply_hour(20.0, false)
	assert_true(hub.is_layer_active(&"neon"), "Al vespre brunzeix el neó del motel")
	assert_true(hub.is_layer_active(&"radio"), "Al vespre sona la ràdio d'una finestra")
	assert_false(hub.is_layer_active(&"market_chatter"), "A les 20:00 el mercat ja ha tancat")
	assert_false(hub.is_layer_active(&"birds"), "De nit els ocells no canten")
	# Les posicions han de ser al poble (motel, mercat, barri, plaça).
	var neon = hub.layer_player(&"neon")
	assert_true(neon != null and neon.position.distance_to(Vector3(46.0, 8.0, 3.0)) < 16.0,
		"El neó ha de sonar al MOTEL")
	var market = hub.layer_player(&"market_chatter")
	assert_true(market != null and market.position.distance_to(Vector3(42.0, 2.0, 36.0)) < 10.0,
		"La xerrameca ha de sonar al mercat")
	tree.root.remove_child(hub)
	hub.queue_free()


func test_raso_world_builds_hub_audio_and_cast_voices_configured() -> void:
	var world_text := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	assert_contains(world_text, "raso_hub_audio.gd", "El món ha de carregar el mòdul de so del hub")
	assert_contains(world_text, "AudioHubRaso", "El món ha de crear el node AudioHubRaso")
	assert_true(FileAccess.file_exists(HUB_AUDIO), "Ha d'existir raso_hub_audio.gd")
	var voices := _read_json("res://dialogues/voices/voices.json").get("voices", {}) as Dictionary
	for npc_id in ["sargento", "pilar", "alcalde", "carlos", "capella", "raso_vei",
			"raso_pescador", "raso_saunquejador", "raso_treballador", "raso_jove",
			"habitant_raso", "vandal_lider", "vandal_guarda", "elias", "jonatan",
			"maria_motel", "guarda", "raso_guarda"]:
		assert_true(voices.has(npc_id),
			"Cal un perfil de veu configurat per a '%s'" % npc_id)
		var cfg: Dictionary = voices.get(npc_id, {}) as Dictionary
		assert_true(String(cfg.get("profile", "")).begins_with("FIB "),
			"El perfil de veu de '%s' ha de tenir nom FIB" % npc_id)
		assert_true(int(cfg.get("seed", 0)) > 0,
			"El perfil de veu de '%s' ha de tenir una llavor" % npc_id)
