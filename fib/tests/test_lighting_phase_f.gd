extends McpTestSuite
## Proves de la Fase F (il·luminació avançada):
##   - presets de qualitat amb SSR actiu a Alt i calibratge de bloom/HDR;
##   - materials emissius HDR escalats sense acumulació;
##   - projectors procedurals i assignació a tots els llums focals;
##   - VoxelGI cuit als mons estàtics, FogVolumes per als feixos de llum i
##     nodes `AdvancedLighting` a les escenes.

const AdvancedLightingScript := preload("res://scripts/advanced_lighting.gd")
const ProjectorLibrary := preload("res://scripts/light_projector_library.gd")
const HdrScript := preload("res://scripts/hdr_emissives.gd")

const SCENES := {
	"ajuntament": "ajuntament", "bunker": "bunker", "camp_vandals": "camp_vandals",
	"casa_raso": "casa_raso", "catacumbes": "catacumbes",
	"clavegueram": "clavegueram", "esglesia": "esglesia",
	"fabrica_conserves": "fabrica_conserves", "fabrica_hierros": "fabrica_hierros",
	"fabrica_textiles": "fabrica_textiles", "game": "hospital", "main": "mansion",
	"motel": "motel", "platja_naufragi": "platja", "raso": "raso",
	"caos_caridad": "caos_caridad", "caos_coso": "caos_coso",
	"caos_almacen": "caos_almacen",
}


func suite_name() -> String:
	return "lighting_phase_f"


func setup() -> void:
	GameSettings.auto_save = false
	GameSettings.quality_preset = GameSettings.DEFAULT_QUALITY_PRESET
	HdrScript.scale = 1.0


func teardown() -> void:
	GameSettings.quality_preset = GameSettings.DEFAULT_QUALITY_PRESET
	HdrScript.scale = 1.0


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _count_descendants(node: Node, type_name: String) -> int:
	return node.find_children("*", type_name, true, false).size()


# ============================================================================
#  Presets de qualitat, SSR i calibratge HDR/bloom
# ============================================================================

func test_alt_preset_enables_ssr_and_calibrates_bloom() -> void:
	var low := GameSettings.quality_preset_data(GameSettings.QUALITY_LOW)
	var medium := GameSettings.quality_preset_data(GameSettings.QUALITY_MEDIUM)
	var high := GameSettings.quality_preset_data(GameSettings.QUALITY_HIGH)
	var ultra := GameSettings.quality_preset_data(GameSettings.QUALITY_ULTRA)
	assert_false(bool(low.ssr), "Baix no ha d'activar SSR")
	assert_false(bool(medium.ssr), "Mitjà no ha d'activar SSR")
	assert_true(bool(high.ssr), "Alt ha d'activar SSR per a terres molls i marbre")
	assert_true(bool(ultra.ssr), "Ultra ha d'activar SSR")
	assert_true(int(high.ssr_max_steps) >= 24, "Alt ha de tenir prou passos de SSR")
	assert_true(int(high.ssr_max_steps) < int(ultra.ssr_max_steps),
		"Ultra ha de tenir més passos de SSR que Alt")
	for preset in [low, medium, high, ultra]:
		assert_true(bool(preset.get("glow_enabled", false)), "Tots els presets han de calibrar el bloom")
		assert_true(float(preset.get("glow_hdr_threshold", 0.0)) >= 1.0,
			"El llindar HDR no ha de baixar d'1.0 (evita cremar blancs)")
		assert_true(float(preset.get("glow_bloom", 1.0)) <= 0.1,
			"El bloom ha de quedar contingut (<= 0.1)")
		assert_true(float(preset.get("emissive_scale", 0.0)) > 0.0,
			"Hauria d'haver un multiplicador d'emissius HDR")
	assert_true(float(low.glow_intensity) < float(medium.glow_intensity))
	assert_true(float(medium.glow_intensity) < float(high.glow_intensity))
	assert_true(float(high.glow_intensity) < float(ultra.glow_intensity))
	assert_true(float(low.glow_hdr_threshold) > float(high.glow_hdr_threshold))
	assert_true(float(low.emissive_scale) < float(high.emissive_scale))
	assert_false(bool(low.gi), "Baix no ha de carregar el cost del VoxelGI")
	assert_true(bool(high.gi), "Alt ha d'activar el VoxelGI")


func test_quality_application_sets_ssr_bloom_gi_and_emissives() -> void:
	var root := Node3D.new()
	track(root)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	root.add_child(world)
	var vgi := VoxelGI.new()
	root.add_child(vgi)
	var fog := FogVolume.new()
	root.add_child(fog)
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.5, 0.2)
	mat.emission_energy_multiplier = 2.4
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.material_override = mat
	root.add_child(mesh)

	GameSettings.quality_preset = GameSettings.QUALITY_LOW
	GameSettings.apply_quality_to_scene(root)
	assert_false(env.ssr_enabled, "Baix no ha de tenir SSR")
	assert_false(vgi.visible, "Baix ha d'amagar el VoxelGI")
	assert_false(fog.visible, "Sense boira volumètrica els FogVolume no es veuen")
	assert_true(absf(mat.emission_energy_multiplier - 2.4 * 0.82) < 0.001,
		"Baix ha d'escalar els emissius HDR")
	assert_true(absf(env.glow_intensity - float(GameSettings.quality_preset_data(
		GameSettings.QUALITY_LOW).glow_intensity)) < 0.001)

	GameSettings.quality_preset = GameSettings.QUALITY_HIGH
	GameSettings.apply_quality_to_scene(root)
	assert_true(env.ssr_enabled, "Alt ha d'activar SSR encara que l'escena vingui amb ssr=false")
	assert_eq(env.ssr_max_steps, 28, "Alt ha d'aplicar el calibratge de passos de SSR")
	assert_true(vgi.visible, "Alt ha de mostrar el VoxelGI")
	assert_true(fog.visible, "Alt ha de mostrar els FogVolume")
	assert_true(absf(mat.emission_energy_multiplier - 2.4) < 0.001,
		"Alt ha de deixar l'emissió HDR al valor base")
	assert_true(absf(env.glow_hdr_threshold - 1.15) < 0.001)
	assert_true(absf(env.glow_bloom - 0.055) < 0.001)

	GameSettings.quality_preset = GameSettings.QUALITY_ULTRA
	GameSettings.apply_quality_to_scene(root)
	assert_eq(env.ssr_max_steps, 56, "Ultra ha d'aplicar 56 passos de SSR")
	assert_true(absf(env.glow_hdr_threshold - 1.05) < 0.001)
	# Tornar a Baix no ha d'acumular el factor sobre el material.
	GameSettings.quality_preset = GameSettings.QUALITY_LOW
	GameSettings.apply_quality_to_scene(root)
	assert_true(absf(mat.emission_energy_multiplier - 2.4 * 0.82) < 0.001,
		"El calibratge HDR no s'ha d'acumular entre canvis de preset")


func test_hdr_emissives_calibrate_materials_without_touching_non_emissive() -> void:
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.4, 0.1)
	mat.emission_energy_multiplier = 3.0
	assert_true(HdrScript.calibrate_material(mat, 0.5), "Ha de calibrar el material emissiu")
	assert_true(absf(mat.emission_energy_multiplier - 1.5) < 0.001)
	assert_true(HdrScript.calibrate_material(mat, 1.25), "Ha de recalibrar des de la base")
	assert_true(absf(mat.emission_energy_multiplier - 3.75) < 0.001)
	var plain := StandardMaterial3D.new()
	plain.albedo_color = Color(0.2, 0.3, 0.4)
	assert_false(HdrScript.calibrate_material(plain, 0.5),
		"Un material sense emissió no s'ha de tocar")
	# El límit HDR ha d'evitar valors desmesurats.
	var hot := StandardMaterial3D.new()
	hot.emission_enabled = true
	hot.emission = Color.WHITE
	hot.emission_energy_multiplier = 5.0
	HdrScript.calibrate_material(hot, 4.0)
	assert_true(hot.emission_energy_multiplier <= HdrScript.MAX_HDR_ENERGY + 0.001,
		"El calibratge HDR ha de respectar el límit de seguretat")


func test_hdr_emissives_calibrate_multimesh_without_invalid_property() -> void:
	var mat := StandardMaterial3D.new()
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.6, 0.2)
	mat.emission_energy_multiplier = 2.0
	var quad := QuadMesh.new()
	quad.material = mat
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad
	multimesh.instance_count = 1
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = multimesh
	# Abans es llegia `MultiMesh.material_override`, que no existeix i llançava un
	# error d'accés en propietat en recórrer l'escena.
	assert_eq(HdrScript.calibrate_scene(mmi, 0.5), 1,
		"Ha de calibrar el material emissiu de la malla del MultiMesh sense errors")
	assert_true(absf(mat.emission_energy_multiplier - 1.0) < 0.001)
	mmi.free()


# ============================================================================
#  Projectors (light_projector)
# ============================================================================

func test_light_projector_library_generates_distinct_cookie_masks() -> void:
	var kinds := ProjectorLibrary.kinds()
	assert_true(kinds.size() >= 16, "Hi ha d'haver un projector per cada tipus de llum focal")
	var signatures := {}
	for kind in kinds:
		assert_true(ProjectorLibrary.has_kind(kind), "El tipus %s ha d'existir" % kind)
		var tex: Texture2D = ProjectorLibrary.make(kind)
		assert_true(tex != null, "El projector %s ha de generar una textura" % kind)
		if tex == null:
			continue
		assert_eq(tex.get_width(), ProjectorLibrary.DEFAULT_SIZE, "Mida del projector %s" % kind)
		assert_eq(tex.get_height(), ProjectorLibrary.DEFAULT_SIZE, "Mida del projector %s" % kind)
		assert_true(ProjectorLibrary.make(kind) == tex, "El projector %s ha d'estar a la memòria cau" % kind)
		var img := tex.get_image()
		var bright := 0
		var dark := 0
		var total := 0.0
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var v := img.get_pixel(x, y).r
				total += v
				if v > 0.55:
					bright += 1
				elif v < 0.12:
					dark += 1
		var sampled := float((img.get_width() / 4) * (img.get_height() / 4))
		assert_true(total / sampled > 0.04, "El projector %s ha de tenir llum" % kind)
		assert_true(bright > 0, "El projector %s ha de tenir zones il·luminades" % kind)
		assert_true(dark > 0, "El projector %s ha de tenir màscara fosca (pètals, barrots...)" % kind)
		signatures[img.get_data().hex_encode().sha256_text()] = true
	assert_true(signatures.size() >= kinds.size() - 1,
		"Els projectors han de ser màscares diferents entre si")
	# Àlies de compatibilitat per tipus inexistents.
	assert_true(ProjectorLibrary.make(&"no_existeix") != null,
		"Un tipus desconegut ha de caure a una màscara segura")


func test_projector_apply_sets_texture_and_metadata() -> void:
	var light := SpotLight3D.new()
	var tex := ProjectorLibrary.apply(light, &"rose")
	assert_true(tex != null, "apply() ha de retornar la textura")
	assert_true(light.light_projector == tex, "El llum ha de rebre el projector")
	assert_eq(ProjectorLibrary.kind_of(light), &"rose", "El tipus ha de quedar registrat")
	ProjectorLibrary.apply(light, &"no_existeix")
	assert_eq(ProjectorLibrary.kind_of(light), &"flashlight",
		"Un tipus desconegut ha de caure a flashlight")
	light.free()


# ============================================================================
#  AdvancedLighting: config, VoxelGI cuit, FogVolumes i escenes
# ============================================================================

func test_scenes_declare_advanced_lighting_node() -> void:
	for scene_name in SCENES:
		var zone: String = SCENES[scene_name]
		var text := _text("res://scenes/%s.tscn" % scene_name)
		assert_contains(text, "scripts/advanced_lighting.gd",
			"%s ha de declarar el node AdvancedLighting" % scene_name)
		assert_contains(text, 'name="AdvancedLighting"', "Falta el node a %s" % scene_name)
		assert_contains(text, 'zone = "%s"' % zone, "Zona incorrecta a %s" % scene_name)
		assert_true(AdvancedLightingScript.zones().has(zone),
			"AdvancedLighting ha de tenir configuració per a %s" % zone)
	for zone in AdvancedLightingScript.zones():
		# El camp dels Vàndalos no porta feixos: eren caixes sobre les flames
		# que es veien com un requadre taronja; la resplendor va als focals.
		if zone == "camp_vandals":
			assert_eq(AdvancedLightingScript.shaft_count_for(zone), 0,
				"El camp no ha de tenir FogVolumes sobre les fogueres i torxes")
			continue
		assert_true(AdvancedLightingScript.shaft_count_for(zone) > 0,
			"La zona %s ha de tenir almenys un feix de llum (FogVolume)" % zone)


func test_voxel_gi_baked_data_covers_static_interiors() -> void:
	var gi_zones: Array = AdvancedLightingScript.gi_zones()
	assert_eq(gi_zones.size(), 15, "Hi ha d'haver 15 interiors estàtics amb VoxelGI cuit")
	for zone in gi_zones:
		var path: String = AdvancedLightingScript.gi_data_path(String(zone))
		assert_true(FileAccess.file_exists(path), "Falta la GI cuita de %s (%s)" % [zone, path])
		var data := load(path) as VoxelGIData
		assert_true(data != null, "La GI de %s ha de ser un VoxelGIData vàlid" % zone)
		if data != null:
			assert_true(data.interior, "La GI de %s ha de ser interior" % zone)
			assert_true(data.use_two_bounces, "La GI de %s ha de tenir dos rebots" % zone)
		var cfg: Dictionary = AdvancedLightingScript.GI_CONFIG[zone]
		assert_true(int(cfg.get("subdiv", -1)) >= 0 and int(cfg.get("subdiv", 0)) <= 3)
		var size: Vector3 = cfg["size"]
		assert_true(size.x > 5.0 and size.y > 2.0 and size.z > 5.0,
			"La caixa de VoxelGI de %s ha de ser prou gran" % zone)
	# Els exteriors no porten VoxelGI (el sol és dinàmic i el volum és enorme).
	assert_false(AdvancedLightingScript.gi_zones().has("raso"))
	assert_false(AdvancedLightingScript.gi_zones().has("platja"))


func test_bake_tool_exists() -> void:
	assert_true(FileAccess.file_exists("res://tools/bake_voxel_gi.gd"),
		"Ha d'existir l'eina de cuit VoxelGI")
	var tool_script := load("res://tools/bake_voxel_gi.gd")
	assert_true(tool_script != null, "bake_voxel_gi.gd ha de compilar")
	var text := _text("res://tools/bake_voxel_gi.gd")
	assert_contains(text, "VoxelGI", "L'eina ha de fer servir VoxelGI")
	assert_contains(text, "bake(", "L'eina ha de cridar bake()")
	assert_contains(text, "--headless", "L'eina ha d'avisar que cal GPU (sense --headless)")
	assert_true(FileAccess.file_exists("res://assets/lighting/README.md"),
		"Ha d'existir la documentació del cuit de GI")


func test_scene_builds_voxel_gi_fog_shafts_and_projectors() -> void:
	var cases := {
		"main": "mansion", "esglesia": "esglesia", "game": "hospital",
		"fabrica_conserves": "fabrica_conserves", "platja_naufragi": "platja",
		"motel": "motel",
		"caos_caridad": "caos_caridad", "caos_coso": "caos_coso",
		"caos_almacen": "caos_almacen",
	}
	for scene_name in cases:
		var zone: String = cases[scene_name]
		var packed := load("res://scenes/%s.tscn" % scene_name) as PackedScene
		assert_true(packed != null, "Ha de carregar %s.tscn" % scene_name)
		if packed == null:
			continue
		var inst := packed.instantiate()
		Engine.get_main_loop().root.add_child(inst)
		var lighting := inst.get_node_or_null("AdvancedLighting")
		assert_true(lighting != null, "%s ha de tenir el node AdvancedLighting" % scene_name)
		if lighting != null:
			assert_true(lighting.has_meta(&"fib_lighting_built"),
				"AdvancedLighting de %s ha de construir-se a _ready" % scene_name)
		var shafts := inst.find_children("*", "FogVolume", true, false)
		assert_true(shafts.size() >= AdvancedLightingScript.shaft_count_for(zone),
			"%s ha de tenir almenys %d FogVolumes (té %d)" % [
				scene_name, AdvancedLightingScript.shaft_count_for(zone), shafts.size()])
		for f in shafts:
			var fog := f as FogVolume
			assert_true(fog.material is FogMaterial, "El FogVolume de %s ha de tenir FogMaterial" % scene_name)
			if fog.material is FogMaterial:
				assert_true((fog.material as FogMaterial).density > 0.0,
					"El FogMaterial de %s ha de tenir densitat positiva" % scene_name)
			assert_true(fog.has_meta(&"fib_light_shaft"),
				"Cada feix de %s ha d'estar marcat com a light_shaft" % scene_name)
		if AdvancedLightingScript.gi_zones().has(zone):
			var vgis := inst.find_children("*", "VoxelGI", true, false)
			assert_eq(vgis.size(), 1, "%s ha de tenir exactament un VoxelGI" % scene_name)
			if vgis.size() == 1:
				var vgi := vgis[0] as VoxelGI
				assert_true(vgi.data != null, "El VoxelGI de %s ha de carregar dades cuites" % scene_name)
				var cfg: Dictionary = AdvancedLightingScript.GI_CONFIG[zone]
				assert_true(vgi.size.is_equal_approx(cfg["size"]),
					"La mida del VoxelGI de %s ha de coincidir amb la del cuit" % scene_name)
				assert_true(vgi.position.is_equal_approx(cfg["pos"]),
					"La posició del VoxelGI de %s ha de coincidir amb la del cuit" % scene_name)
		else:
			assert_eq(inst.find_children("*", "VoxelGI", true, false).size(), 0,
				"%s és exterior i no ha de portar VoxelGI" % scene_name)
		# Tots els llums focals (SpotLight3D) del món han de dur projector.
		var spots := inst.find_children("*", "SpotLight3D", true, false)
		assert_true(spots.size() >= 1, "%s ha de tenir llums focals" % scene_name)
		for s in spots:
			var spot := s as SpotLight3D
			assert_true(spot.light_projector != null,
				"El llum focal %s de %s ha de tenir light_projector" % [spot.name, scene_name])
			assert_true(ProjectorLibrary.kind_of(spot) != &"",
				"El llum focal %s de %s ha de registrar el tipus de projector" % [spot.name, scene_name])
		inst.free()


func test_church_and_lighthouse_have_specific_projectors() -> void:
	# Església: el rosetó i els vitralls han de projectar els seus gobos.
	var church := (load("res://scenes/esglesia.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(church)
	var kinds := {}
	for s in church.find_children("*", "SpotLight3D", true, false):
		kinds[ProjectorLibrary.kind_of(s as SpotLight3D)] = true
	for expected in [&"rose", &"stained", &"skylight", &"barn"]:
		assert_true(kinds.has(expected),
			"L'església ha de projectar el projector %s" % expected)
	church.free()

	# Far de la platja: focus amb projector de lent de Fresnel i feix gruixut.
	var beach := (load("res://scenes/platja_naufragi.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(beach)
	var far := beach.find_child("FocalFar", true, false) as SpotLight3D
	assert_true(far != null, "La platja ha de tenir el focus del far")
	if far != null:
		assert_eq(ProjectorLibrary.kind_of(far), &"lighthouse",
			"El far ha de fer servir el projector lighthouse")
		assert_true(far.spot_range >= 60.0, "El feix del far ha d'arribar lluny")
		var shafts := beach.find_children("*", "FogVolume", true, false)
		assert_true(shafts.size() >= 1, "El far ha de tenir FogVolume")
		# La foguera no en porta cap: la caixa es veia com un requadre taronja.
		for f in shafts:
			var fog := f as FogVolume
			assert_false(fog.position.is_equal_approx(Vector3(4.8, 0.7, 4.0)),
				"La foguera de la platja no ha de tenir cap FogVolume al damunt")
	beach.free()


func test_scene_fog_shafts_use_zone_palette() -> void:
	var mansion := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(mansion)
	var shafts := mansion.find_children("*", "FogVolume", true, false)
	assert_true(shafts.size() >= 1)
	if shafts.size() >= 1:
		var fog := shafts[0] as FogVolume
		var mat := fog.material as FogMaterial
		var expected := ZonePalette.color("mansion", "light")
		assert_true(mat.albedo.is_equal_approx(expected),
			"El primer feix de la mansió ha d'usar el color 'light' de la paleta de zona")
	mansion.free()
