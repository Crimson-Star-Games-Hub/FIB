extends McpTestSuite
## Proves de la capa de presentació d'assets (Fase A de qualitat d'assets):
## cels HDRI, sondes de reflexos, oclusió ambiental cuita als GLB, caricatura
## del shader i fons de càrrega amb captures reals del joc.

const HDRI_ROOT := "res://assets/materials/hdri/"
const CAPTURES_DIR := "res://assets/Backgrounds/Captures"
const CAPTURE_TOOL := "res://tools/capture_backgrounds.gd"
const SHADER_PATH := "res://shaders/hero_pbr_body.gdshaderinc"
const DAY_NIGHT_PATH := "res://scripts/day_night.gd"
const LOADING_SCREEN_PATH := "res://scripts/loading_screen.gd"


func suite_name() -> String:
	return "asset_presentation"


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh(child)
		if found != null:
			return found
	return null


func test_hdri_skies_load_with_panorama() -> void:
	assert_eq(SkyLibrary.PRESETS.size(), 3, "Hi ha d'haver tres cels HDRI (dia, capvespre i nit)")
	for preset in SkyLibrary.PRESETS:
		var sky := SkyLibrary.get_sky(preset)
		assert_true(sky != null, "Ha de carregar el cel '%s'" % preset)
		if sky == null:
			continue
		var mat := sky.sky_material as PanoramaSkyMaterial
		assert_true(mat != null, "'%s' ha de ser un PanoramaSkyMaterial" % preset)
		if mat != null:
			assert_true(mat.panorama != null, "'%s' ha de tenir panorama HDRI" % preset)
			assert_gt(sky.radiance_size, 3, "Les reflexos del cel han de tenir prou resolució")
	var night := SkyLibrary.night_panorama()
	assert_true(night != null, "Hi ha d'haver panorama nocturn per a DayNight")
	var day := SkyLibrary.get_sky("day")
	var dusk := SkyLibrary.get_sky("dusk")
	assert_true(day != null and dusk != null, "Falten els cels de dia o capvespre")
	if day != null and dusk != null and night != null:
		assert_ne((day.sky_material as PanoramaSkyMaterial).panorama,
			(dusk.sky_material as PanoramaSkyMaterial).panorama,
			"Els cels de dia i capvespre han de ser HDRIs diferents")
		assert_false(SkyLibrary.is_night_panorama(
			(day.sky_material as PanoramaSkyMaterial).panorama),
			"El cel de dia no és el de nit")
	for path in ["sky_day.tres", "sky_dusk.tres", "sky_night.tres", "README.md"]:
		assert_true(FileAccess.file_exists(HDRI_ROOT + path), "Falta %s a la carpeta HDRI" % path)


func test_sky_scenes_reference_hdri() -> void:
	var expected := {
		"res://scenes/main.tscn": "sky_dusk.tres",
		"res://scenes/game.tscn": "sky_day.tres",
		"res://scenes/raso.tscn": "sky_dusk.tres",
		"res://scenes/platja_naufragi.tscn": "sky_dusk.tres",
		"res://scenes/camp_vandals.tscn": "sky_dusk.tres",
		"res://scenes/ajuntament.tscn": "sky_dusk.tres",
	}
	for path in expected:
		var text := _text(path)
		assert_contains(text, "assets/materials/hdri/" + expected[path],
			"%s ha de fer servir el HDRI %s" % [path, expected[path]])
		assert_false(text.contains("ProceduralSkyMaterial"),
			"%s no ha de tornar al cel procedural pla" % path)


func test_interior_environments_reflect_hdri_sky() -> void:
	for path in [
		"res://scenes/esglesia.tscn", "res://scenes/motel.tscn",
		"res://scenes/casa_raso.tscn", "res://scenes/catacumbes.tscn",
		"res://scenes/clavegueram.tscn", "res://scenes/bunker.tscn",
		"res://scenes/fabrica_conserves.tscn", "res://scenes/fabrica_hierros.tscn",
		"res://scenes/fabrica_textiles.tscn",
	]:
		var text := _text(path)
		assert_contains(text, "assets/materials/hdri/sky_", "%s ha de tenir cel HDRI de reflex" % path)
		assert_contains(text, "reflected_light_source = 1",
			"%s ha de reflectir el cel (reflected_light_source = 1)" % path)
		# Als tèxtils falta una dent de la coberta: el cel s'hi ha de veure.
		assert_contains(text, "background_mode = 2" if path.contains("textiles") else "background_mode = 1",
			"%s ha de mantenir el fons tancat (color) per no ensenyar el cel" % path)


func test_reflection_probes_present_in_key_scenes() -> void:
	var expected := {
		"res://scenes/main.tscn": 3,
		"res://scenes/game.tscn": 3,
		"res://scenes/esglesia.tscn": 1,
		"res://scenes/ajuntament.tscn": 2,
		"res://scenes/raso.tscn": 1,
		"res://scenes/platja_naufragi.tscn": 1,
		"res://scenes/camp_vandals.tscn": 1,
	}
	for path in expected:
		var text := _text(path)
		var count := text.count('[node name="Probe')
		assert_eq(count, int(expected[path]), "%s ha de tenir %d sondes de reflexos" % [path, int(expected[path])])
		assert_contains(text, 'type="ReflectionProbe"', "%s ha de declarar ReflectionProbe" % path)
		assert_contains(text, "box_projection = true", "Les sondes de %s han de projectar caixa" % path)
		assert_contains(text, "size = Vector3(", "Les sondes de %s han de tenir mida" % path)


func test_glb_has_baked_vertex_ao() -> void:
	for glb in [
		"res://assets/models/mansion_hero/AD_BanquetTable4m.glb",
		"res://assets/models/platja_brutalist/PB_CSCLEuropa.glb",
		"res://assets/models/raso_brutalist/RB_TownHall.glb",
		"res://assets/models/factories_brutalist/FB_BarRack.glb",
	]:
		var packed := load(glb) as PackedScene
		assert_true(packed != null, "Ha de carregar %s" % glb)
		if packed == null:
			continue
		var inst: Node = packed.instantiate()
		var mi := _find_mesh(inst)
		assert_true(mi != null, "%s ha de tenir una malla" % glb)
		if mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			# Totes les superfícies: quina és la primera depèn de l'ordre dels materials.
			var colors := PackedColorArray()
			for s in mi.mesh.get_surface_count():
				colors.append_array(mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_COLOR])
			assert_gt(colors.size(), 0, "%s ha de portar color de vèrtex amb AO" % glb)
			var min_ao := 1.0
			var avg_ao := 0.0
			for c in colors:
				min_ao = minf(min_ao, c.a)
				avg_ao += c.a
			if colors.size() > 0:
				avg_ao /= float(colors.size())
			assert_true(min_ao < 0.9, "%s ha de tenir cavitats amb AO < 0.9 (min=%.3f)" % [glb, min_ao])
			assert_true(min_ao >= 0.1, "%s no ha de quedar negre del tot (min=%.3f)" % [glb, min_ao])
			assert_true(avg_ao < 0.95 and avg_ao > 0.2,
				"%s ha de tenir un AO mitjà raonable (avg=%.3f)" % [glb, avg_ao])
		inst.free()


func test_hero_shader_uses_baked_ao() -> void:
	var shader := _text(SHADER_PATH)
	assert_contains(shader, "varying float ao_baked;", "El shader ha de rebre l'AO cuita")
	assert_contains(shader, "ao_baked = COLOR.a;", "L'AO ha de venir del canal alfa del color de vèrtex")
	assert_contains(shader, "AO = ao_c;", "El shader ha d'aplicar l'AO a la il·luminació ambiental")
	assert_contains(shader, "uniform float ao_strength", "L'AO ha de ser regulable")
	assert_contains(shader, "uniform float ao_cavity_dark", "Les cavitats han d'enfosquir l'albedo")


func test_day_night_swaps_panorama_sky() -> void:
	var script = load(DAY_NIGHT_PATH)
	assert_true(script != null, "day_night.gd ha de carregar")
	if script == null:
		return
	var dn = script.new()
	track(dn)
	var day_sky: Sky = SkyLibrary.get_sky("day")
	assert_true(day_sky != null, "Falta el cel de dia")
	if day_sky == null:
		return
	var mat := (day_sky.sky_material as PanoramaSkyMaterial).duplicate() as PanoramaSkyMaterial
	var day_pano := mat.panorama
	dn._pano_mat = mat
	dn._base_pano_energy = mat.energy_multiplier
	dn._base_pano_texture = day_pano
	dn._env = Environment.new()
	dn.time_of_day = 22.0
	dn._applied_night = -1.0
	dn._apply_lighting()
	assert_true(mat.panorama == SkyLibrary.night_panorama(),
		"De nit el cel HDRI ha de passar al panorama nocturn")
	assert_true(mat.energy_multiplier < dn._base_pano_energy,
		"De nit l'energia del cel HDRI ha de baixar")
	dn.time_of_day = 12.0
	dn._applied_night = -1.0
	dn._apply_lighting()
	assert_true(mat.panorama == day_pano, "De dia el cel HDRI ha de tornar al panorama original")


func test_loading_screen_uses_real_game_captures() -> void:
	var loading := _text(LOADING_SCREEN_PATH)
	assert_contains(loading, "assets/Backgrounds/Captures",
		"La pantalla de càrrega ha de fer servir les captures reals del joc")
	assert_false(loading.contains("CyberCity Backgrounds"), "No ha de quedar cap referència a CyberCity")
	assert_false(loading.contains("Doomsday Backgrounds"), "No ha de quedar cap referència a Doomsday")
	assert_true(FileAccess.file_exists(CAPTURE_TOOL), "Ha d'existir l'eina de captures")
	var dir := DirAccess.open(CAPTURES_DIR)
	assert_true(dir != null, "Ha d'existir la carpeta de captures")
	if dir == null:
		return
	var count := 0
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if fname.to_lower().ends_with(".png"):
			count += 1
		fname = dir.get_next()
	dir.list_dir_end()
	assert_true(count >= 10, "Hi ha d'haver almenys 10 captures reals (n'hi ha %d)" % count)
	var sample := CAPTURES_DIR + "/mansion_ball.png"
	assert_true(FileAccess.file_exists(sample), "Falta la captura de mostra de la mansió")
	if FileAccess.file_exists(sample):
		var tex := load(sample) as Texture2D
		assert_true(tex != null, "La captura ha de ser una textura vàlida")
		if tex != null:
			assert_true(tex.get_width() >= 1600 and tex.get_height() >= 900,
				"La captura ha de tenir prou resolució per a la pantalla de càrrega")
