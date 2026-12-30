@tool
extends McpTestSuite
## Proves de la fase 4: presets de qualitat, aplicació runtime a Environment/
## DirectionalLight3D, SDFGI desactivat i eines d'auditoria/benchmark.

const BENCHMARK_PATH := "res://tools/benchmark.gd"
const GPU_BENCHMARK_PATH := "res://tools/benchmark_gpu.gd"
const AUDIT_PATH := "res://tools/audit_assets.gd"
const EXPORT_PRESET_PATH := "res://export_presets.cfg"
var _save_autosave := true


func suite_name() -> String:
	return "phase4_performance"


func setup() -> void:
	_save_autosave = GameSettings.auto_save
	GameSettings.auto_save = false
	GameSettings.quality_preset = GameSettings.DEFAULT_QUALITY_PRESET


func teardown() -> void:
	GameSettings.quality_preset = GameSettings.DEFAULT_QUALITY_PRESET
	GameSettings.auto_save = _save_autosave


func test_quality_presets_are_ordered() -> void:
	var low := GameSettings.quality_preset_data(GameSettings.QUALITY_LOW)
	var medium := GameSettings.quality_preset_data(GameSettings.QUALITY_MEDIUM)
	var high := GameSettings.quality_preset_data(GameSettings.QUALITY_HIGH)
	var ultra := GameSettings.quality_preset_data(GameSettings.QUALITY_ULTRA)
	assert_true(float(low.render_scale) < float(medium.render_scale),
		"El preset Baix ha de renderitzar a menys escala")
	assert_true(float(medium.render_scale) < float(high.render_scale),
		"El preset Mitjà ha de renderitzar a menys escala que Alt")
	assert_false(bool(low.ssao), "Baix no ha de pagar SSAO")
	assert_true(bool(high.ssao), "Alt ha d'activar SSAO")
	assert_true(bool(medium.ssao), "Mitjà ha d'activar SSAO")
	assert_false(bool(high.ssil), "Alt no ha de pagar SSIL (reservat a Ultra)")
	assert_true(bool(ultra.ssil), "Ultra ha d'activar SSIL")
	assert_eq(int(high.msaa_3d), 0, "Alt ha d'usar TAA sense MSAA redundant")
	for preset in [low, medium, high]:
		assert_eq(int(preset.upscaler), GameSettings.UPSCALER_FSR2,
			"%s ha d'escalar amb FSR2" % preset.name)
		assert_false(bool(preset.use_taa), "%s: l'FSR2 no es pot combinar amb TAA" % preset.name)
	assert_true(bool(ultra.use_taa), "Ultra va a resolució nativa i necessita TAA")
	assert_true(float(low.mesh_lod_threshold) > float(high.mesh_lod_threshold),
		"Baix ha de reduir abans el detall de les malles")
	assert_eq(int(medium.msaa_3d), 0, "Mitjà no ha de pagar MSAA amb FXAA")
	assert_true(bool(high.ssr), "Alt ha d'activar SSR per a terres molls i marbre (Fase F)")
	assert_true(bool(ultra.ssr), "Ultra ha d'activar SSR")
	assert_true(int(high.ssr_max_steps) < int(ultra.ssr_max_steps),
		"Alt ha de fer servir menys passos de SSR que Ultra")
	assert_false(bool(medium.ssr), "Mitjà no ha de pagar SSR")
	assert_false(bool(low.gi), "Baix no ha de pagar VoxelGI")
	assert_false(bool(medium.gi), "Mitjà no ha de pagar VoxelGI")
	assert_true(bool(high.gi), "Alt ha d'activar el VoxelGI cuit")
	assert_true(bool(ultra.gi), "Ultra ha d'activar el VoxelGI cuit")
	assert_true(float(low.glow_intensity) < float(medium.glow_intensity),
		"El bloom ha de créixer de Baix a Mitjà")
	assert_true(float(medium.glow_intensity) < float(high.glow_intensity),
		"El bloom ha de créixer de Mitjà a Alt")
	assert_true(float(high.glow_intensity) < float(ultra.glow_intensity),
		"El bloom ha de créixer d'Alt a Ultra")
	assert_true(float(low.glow_hdr_threshold) > float(high.glow_hdr_threshold),
		"El llindar HDR ha de baixar a més qualitat")
	assert_true(float(low.emissive_scale) < float(high.emissive_scale),
		"Els emissius HDR han de calibrar-se més fluix a Baix")
	assert_true(float(high.shadow_distance) < float(ultra.shadow_distance),
		"Ultra ha de veure més lluny les ombres")
	assert_eq(GameSettings.quality_preset_name(GameSettings.QUALITY_LOW), "Baix")
	assert_eq(GameSettings.quality_preset_name(GameSettings.QUALITY_ULTRA), "Ultra")


func test_quality_applies_and_forces_sdfgi_off() -> void:
	var root := Node3D.new()
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	root.add_child(world)
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	GameSettings.quality_preset = GameSettings.QUALITY_LOW
	GameSettings.apply_quality_to_scene(root)
	assert_false(env.ssao_enabled, "Baix ha de desactivar SSAO")
	assert_false(env.ssil_enabled, "Baix ha de desactivar SSIL")
	assert_false(env.ssr_enabled, "Baix ha de desactivar SSR")
	assert_false(env.volumetric_fog_enabled, "Baix ha de desactivar la boira volumètrica")
	assert_false(env.sdfgi_enabled, "SDFGI sempre ha d'estar desactivat")
	assert_true(env.glow_enabled, "El bloom ha d'estar calibrat també a Baix")
	assert_true(absf(env.glow_intensity - float(GameSettings.quality_preset_data(
		GameSettings.QUALITY_LOW).glow_intensity)) < 0.001,
		"Baix ha d'aplicar la seva intensitat de bloom")
	assert_eq(sun.directional_shadow_max_distance, 25.0,
		"Baix ha d'usar 25 m d'ombres")
	GameSettings.quality_preset = GameSettings.QUALITY_HIGH
	GameSettings.apply_quality_to_scene(root)
	assert_true(env.ssao_enabled, "Alt ha de mantenir SSAO")
	assert_false(env.ssil_enabled, "Alt no ha de pagar SSIL")
	assert_true(env.ssr_enabled, "Alt ha d'activar SSR (Fase F)")
	assert_eq(env.ssr_max_steps, 28, "Alt ha d'aplicar 28 passos de SSR")
	assert_true(absf(env.glow_hdr_threshold - 1.15) < 0.001,
		"Alt ha d'aplicar el llindar HDR calibrat")
	assert_true(env.volumetric_fog_enabled, "Alt ha de mantenir la boira volumètrica")
	assert_eq(sun.directional_shadow_max_distance, 45.0,
		"Alt ha d'usar 45 m d'ombres")
	GameSettings.quality_preset = GameSettings.QUALITY_ULTRA
	GameSettings.apply_quality_to_scene(root)
	assert_true(env.ssao_enabled, "Ultra ha d'activar SSAO")
	assert_true(env.ssil_enabled, "Ultra ha d'activar SSIL")
	assert_true(env.ssr_enabled, "Ultra ha d'activar SSR")
	assert_eq(env.ssr_max_steps, 56, "Ultra ha d'aplicar 56 passos de SSR")
	assert_true(env.volumetric_fog_enabled, "Ultra ha d'activar la boira volumètrica")
	assert_false(env.sdfgi_enabled, "SDFGI ha de continuar desactivat a Ultra")
	assert_eq(sun.directional_shadow_max_distance, 60.0,
		"Ultra ha d'usar 60 m d'ombres")
	root.free()


func test_first_run_preset_depends_on_gpu() -> void:
	assert_eq(GameSettings.recommended_quality_preset(
		RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU), GameSettings.QUALITY_MEDIUM,
		"Una gràfica integrada ha de començar a Mitjà")
	assert_eq(GameSettings.recommended_quality_preset(
		RenderingDevice.DEVICE_TYPE_DISCRETE_GPU), GameSettings.DEFAULT_QUALITY_PRESET,
		"Una gràfica dedicada ha de començar al valor per defecte")


func test_windows_uses_vulkan() -> void:
	# Amb D3D12 les fulles amb retall alfa pengen la GPU a les Intel Arc.
	assert_eq(String(ProjectSettings.get_setting(
		"rendering/rendering_device/driver.windows")), "vulkan",
		"Windows ha d'usar Vulkan (la platja penja la GPU amb D3D12)")


func test_foliage_and_character_textures_are_compressed() -> void:
	for root_dir in ["res://assets/models/raso_forest/textures",
			"res://assets/models/characters/skins/male",
			"res://assets/models/characters/skins/female",
			"res://assets/models/characters/skins/hair"]:
		var checked := 0
		for file in DirAccess.get_files_at(root_dir):
			if not file.ends_with(".import"):
				continue
			var cfg := ConfigFile.new()
			assert_eq(cfg.load(root_dir + "/" + file), OK)
			assert_eq(int(cfg.get_value("params", "compress/mode", 0)), 2,
				"%s ha d'usar compressió de VRAM" % file)
			assert_true(bool(cfg.get_value("params", "mipmaps/generate", false)),
				"%s ha de tenir mipmaps" % file)
			checked += 1
		assert_true(checked > 0, "%s ha de tenir textures" % root_dir)


func test_sdfgi_is_disabled_in_static_worlds() -> void:
	for path in ["res://scenes/game.tscn", "res://scenes/ajuntament.tscn"]:
		var text := FileAccess.get_file_as_string(path)
		assert_true(text != "", "%s ha d'existir" % path)
		assert_false(text.contains("sdfgi_enabled = true"),
			"%s no ha de pagar SDFGI dinàmic" % path)
		assert_true(text.contains("sdfgi_enabled = false"),
			"%s ha de desactivar SDFGI explícitament" % path)


func test_performance_tools_exist() -> void:
	assert_true(FileAccess.file_exists(BENCHMARK_PATH), "ha d'existir tools/benchmark.gd")
	assert_true(FileAccess.file_exists(AUDIT_PATH), "ha d'existir tools/audit_assets.gd")
	assert_true(load(BENCHMARK_PATH) != null, "benchmark.gd ha de compilar")
	assert_true(load(GPU_BENCHMARK_PATH) != null, "benchmark_gpu.gd ha de compilar")
	assert_true(load(AUDIT_PATH) != null, "audit_assets.gd ha de compilar")


func test_export_preset_has_no_obsolete_excludes() -> void:
	assert_true(FileAccess.file_exists(EXPORT_PRESET_PATH),
		"ha d'existir export_presets.cfg")
	var cfg := ConfigFile.new()
	var err := cfg.load(EXPORT_PRESET_PATH)
	assert_eq(err, OK, "export_presets.cfg ha de ser un ConfigFile vàlid")
	var exclude := String(cfg.get_value("preset.0", "exclude_filter", ""))
	assert_false(exclude.contains("assets/Production/FBX"),
		"El pack FBX ja s'ha esborrat: el filtre seria obsolet")
	assert_false(exclude.contains("assets/Production/pbr_textures"),
		"Les textures PBR ja s'han esborrat: el filtre seria obsolet")
	assert_false(exclude.contains("assets/Production/Pizzeria"),
		"El pack Pizzeria ja s'ha esborrat: el filtre seria obsolet")
