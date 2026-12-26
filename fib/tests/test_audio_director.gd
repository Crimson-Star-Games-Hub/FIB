@tool
extends McpTestSuite
## Tests de la capa d'àudio i del feedback de moviment: rutes del pack CC0,
## busos, superfícies de passos i director d'ambient.

const FootstepAudioScript := preload("res://scripts/footstep_audio.gd")
const DamageIndicatorScript := preload("res://scripts/damage_indicator.gd")


func suite_name() -> String:
	return "audio_director"


func test_autoloads_and_buses_exist() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree.root.get_node_or_null("AudioDirector") != null)
	assert_true(tree.root.get_node_or_null("AmbientDirector") != null)
	for bus_name in ["Master", "Music", "SFX", "Voice", "Ambience", "UI"]:
		assert_true(AudioServer.get_bus_index(bus_name) >= 0, "Falta el bus %s" % bus_name)


func test_registered_paths_exist() -> void:
	for path in AudioDirector.UI_PATHS.values():
		assert_true(ResourceLoader.exists(String(path)), "Falta el so d'UI %s" % path)
	for path in AudioDirector.MOVEMENT_PATHS.values():
		assert_true(ResourceLoader.exists(String(path)), "Falta el so de moviment %s" % path)
	for path in AudioDirector.JUMP_PATHS.values():
		assert_true(ResourceLoader.exists(String(path)), "Falta el so de salt %s" % path)
	for surface in AudioDirector.FOOTSTEP_PATHS.keys():
		assert_true(AudioDirector.JUMP_PATHS.has(surface), "El salt no té variant per a la superfície %s" % surface)
	for path in AudioDirector.COMBAT_PATHS.values():
		assert_true(ResourceLoader.exists(String(path)), "Falta el so de combat %s" % path)
	for surface in AudioDirector.FOOTSTEP_PATHS.keys():
		var paths: Array = AudioDirector.FOOTSTEP_PATHS[surface]
		assert_true(paths.size() > 0, "La superfície %s no té passos" % surface)
		for path in paths:
			assert_true(ResourceLoader.exists(String(path)), "Falta el pas %s" % path)


func test_footstep_surfaces_and_cadence() -> void:
	assert_eq(FootstepAudioScript.surface_for_scene("res://scenes/platja_naufragi.tscn"), &"sand")
	assert_eq(FootstepAudioScript.surface_for_scene("res://scenes/garage.tscn"), &"concrete")
	assert_true(FootstepAudioScript.interval_for(5.0, false, false) > 0.3)
	assert_true(FootstepAudioScript.interval_for(8.5, true, false) < FootstepAudioScript.interval_for(5.0, false, false))
	assert_true(FootstepAudioScript.interval_for(2.6, false, true) > FootstepAudioScript.interval_for(5.0, false, false))


func test_ambient_track_for_known_scenes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var ambient := tree.root.get_node_or_null("AmbientDirector")
	assert_true(ambient != null)
	assert_true(String(ambient.call("_track_for", "res://scenes/raso.tscn")).length() > 0)
	assert_true(String(ambient.call("_track_for", "res://scenes/game.tscn")).length() > 0)
	assert_eq(String(ambient.call("_track_for", "res://scenes/main_menu.tscn")), "")


func test_director_can_play_registered_sounds() -> void:
	assert_true(AudioDirector.play_ui(&"click"))
	assert_true(AudioDirector.play_footstep(&"wood"))
	assert_true(AudioDirector.play_jump())
	for surface in AudioDirector.FOOTSTEP_PATHS.keys():
		assert_true(AudioDirector.play_jump(surface), "No sona el salt sobre %s" % surface)
	assert_true(AudioDirector.play_landing())


func test_jump_uses_real_foley_per_surface() -> void:
	var footstep_script := FileAccess.get_file_as_string("res://scripts/footstep_audio.gd")
	assert_contains(footstep_script, "play_jump\", current_surface()")
	var seen := {}
	var saw_long_clip := false
	for surface in AudioDirector.JUMP_PATHS.keys():
		var path := String(AudioDirector.JUMP_PATHS[surface])
		assert_true(path.begins_with(AudioDirector.MOVEMENT_ROOT), "El salt de %s ha de ser un WAV propi" % surface)
		assert_false(path.contains("_s30.wav"), "El salt de %s no pot tornar al clip retro de 8 bits" % surface)
		assert_false(seen.has(path), "La superfície %s comparteix clip de salt" % surface)
		seen[path] = true
		var stream := load(path) as AudioStream
		assert_true(stream != null, "No s'ha pogut carregar el salt %s" % path)
		if stream != null:
			var length := stream.get_length()
			assert_true(length > 0.25 and length < 0.6, "Durada del salt de %s fora de rang: %.3f s" % [surface, length])
			if length > 0.3:
				saw_long_clip = true
	assert_true(saw_long_clip, "Els salts han de ser enlairaments compostos, no talls curts")
	assert_true(AudioDirector.JUMP_VOLUME_DB < 0.0)


func test_dog_hurt_has_own_sound_and_varies_each_hit() -> void:
	assert_true(AudioDirector.COMBAT_PATHS.has("dog_hurt"), "El gos ha de tenir un so propi en rebre mal")
	assert_true(ResourceLoader.exists(String(AudioDirector.COMBAT_PATHS["dog_hurt"])))
	var pitches := {}
	var volumes := {}
	var offsets := {}
	for i in range(16):
		var variation: Dictionary = AudioDirector.dog_hurt_variation()
		var pitch := float(variation["pitch"])
		var volume := float(variation["volume_db"])
		var offset := float(variation["from_position"])
		assert_true(pitch >= AudioDirector.DOG_HURT_PITCH_MIN and pitch <= AudioDirector.DOG_HURT_PITCH_MAX)
		assert_true(volume >= AudioDirector.DOG_HURT_VOLUME_DB - AudioDirector.DOG_HURT_VOLUME_SPREAD_DB)
		assert_true(volume <= AudioDirector.DOG_HURT_VOLUME_DB + AudioDirector.DOG_HURT_VOLUME_SPREAD_DB)
		assert_true(offset >= 0.0 and offset <= AudioDirector.DOG_HURT_MAX_START_OFFSET)
		pitches[snappedf(pitch, 0.001)] = true
		volumes[snappedf(volume, 0.001)] = true
		offsets[snappedf(offset, 0.001)] = true
	assert_gt(pitches.size(), 1, "El to del gos ha de variar entre cops")
	assert_gt(volumes.size(), 1, "El volum del gos ha de variar entre cops")
	assert_gt(offsets.size(), 1, "El punt d'entrada del clip ha de variar entre cops")
	assert_true(AudioDirector.play_dog_hurt(Vector3.ZERO))
	var dog_script := FileAccess.get_file_as_string("res://scripts/mutant_dog.gd")
	assert_contains(dog_script, "play_dog_hurt")


func test_damage_indicator_can_be_created() -> void:
	var indicator := DamageIndicatorScript.new()
	indicator.name = "DamageTest"
	Engine.get_main_loop().root.add_child(indicator)
	track(indicator)
	indicator.show_damage(0.5, 1.0)
	assert_true(indicator.visible)
