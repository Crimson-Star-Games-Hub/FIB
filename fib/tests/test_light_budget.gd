@tool
extends McpTestSuite
## Proves del pressupost de llums, dels props petits llunyans i de l'escalat.

func suite_name() -> String:
	return "light_budget"


func _world() -> Node3D:
	var root := Node3D.new()
	track(root)
	(Engine.get_main_loop() as SceneTree).root.add_child(root)
	return root


func _light(root: Node, energy: float, shadow: bool) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.omni_range = 10.0
	light.light_energy = energy
	light.shadow_enabled = shadow
	root.add_child(light)
	return light


func test_only_strongest_lights_keep_shadow() -> void:
	var root := _world()
	var weak := _light(root, 1.0, true)
	var strong := _light(root, 5.0, true)
	var plain := _light(root, 9.0, false)
	LightBudget.apply(root, 35.0, 1)
	assert_true(strong.shadow_enabled, "La llum més intensa conserva l'ombra")
	assert_false(weak.shadow_enabled, "La resta la perd a presets baixos")
	assert_false(plain.shadow_enabled, "Mai no s'afegeixen ombres noves")
	LightBudget.apply(root, 80.0, 16)
	assert_true(weak.shadow_enabled, "En pujar de preset es recupera l'ombra original")
	assert_false(plain.shadow_enabled)
	assert_eq(plain.distance_fade_begin, 90.0, "L'esvaïment segueix el preset nou")


func test_player_lights_and_own_fades_are_respected() -> void:
	var root := _world()
	var player := Node3D.new()
	player.add_to_group("player")
	root.add_child(player)
	var torch := _light(player, 0.1, true)
	var own := _light(root, 1.0, false)
	own.distance_fade_enabled = true
	own.distance_fade_begin = 7.0
	LightBudget.apply(root, 25.0, 0)
	assert_true(torch.shadow_enabled, "La llanterna sempre fa ombra")
	assert_false(torch.distance_fade_enabled)
	assert_eq(own.distance_fade_begin, 7.0, "No es trepitja un esvaïment propi")


func test_small_props_hide_far_away() -> void:
	var root := _world()
	var pieces: Array[MeshInstance3D] = []
	for edge in [0.3, 3.0]:
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.box(Vector3.ONE * edge)
		root.add_child(mi)
		pieces.append(mi)
	StaticBatcher.apply_small_prop_range(root)
	assert_true(absf(pieces[0].visibility_range_end - 24.0) < 0.1, "0,3 m s'amaga a 24 m")
	assert_eq(pieces[1].visibility_range_end, 0.0, "Un prop gran es veu sempre")


func test_upscale_mode_overrides_preset() -> void:
	var gs = load("res://scripts/game_settings.gd").new()
	gs.auto_save = false
	var viewport := SubViewport.new()
	track(viewport)
	var ultra: Dictionary = GameSettings.quality_preset_data(GameSettings.QUALITY_ULTRA)
	gs._apply_upscaler(viewport, ultra)
	assert_true(viewport.use_taa, "Ultra automàtic: natiu amb TAA")
	gs.upscale_mode = GameSettings.UPSCALE_PERFORMANCE
	gs._apply_upscaler(viewport, ultra)
	assert_eq(viewport.scaling_3d_mode, Viewport.SCALING_3D_MODE_FSR2)
	assert_eq(viewport.scaling_3d_scale, 0.5)
	assert_false(viewport.use_taa, "FSR2 i TAA no poden conviure")
	gs.free()


## Amb més llums dels que admet el `VoxelGI`, la claror canviava segons l'ordre de càrrega.
func test_global_illumination_always_takes_the_same_lights() -> void:
	var root := _world()
	var weak := _light(root, 0.1, false)
	for i in LightBudget.MAX_GI_LIGHTS:
		_light(root, 2.0, false)
	LightBudget.apply(root, 35.0, 4)
	assert_eq(weak.light_bake_mode, Light3D.BAKE_DISABLED, "El llum que sobra és el més feble")
	var used := 0
	for light in root.get_children():
		used += int((light as Light3D).light_bake_mode != Light3D.BAKE_DISABLED)
	assert_eq(used, LightBudget.MAX_GI_LIGHTS)
