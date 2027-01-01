@tool
extends McpTestSuite
## Diàleg amb càmera al personatge i inventari amb l'objecte en 3D.


func suite_name() -> String:
	return "dialogue_inventory_view"


func test_shot_puts_head_above_the_panel() -> void:
	var head := Vector3(2.0, 1.6, -3.0)
	var shot := DialogueCamera.shot_for(head, Vector3(2.0, 1.7, 1.0))
	assert_true(shot.origin.distance_to(head) < DialogueCamera.SHOT_DISTANCE + 0.3, "s'acosta a qui parla")
	var local := shot.affine_inverse() * head
	assert_true(local.z < 0.0, "el cap és davant de la càmera")
	assert_true(local.y > 0.0, "el cap queda a la meitat de dalt, lliure del panell")


func test_shot_never_gets_too_close_to_the_head() -> void:
	var head := Vector3(0.0, 1.6, 0.0)
	for gap in [0.2, 0.9]:
		var shot := DialogueCamera.shot_for(head, Vector3(0.0, 1.6, gap))
		assert_true(shot.origin.distance_to(head) >= DialogueCamera.MIN_DISTANCE,
				"amb el jugador a %s m, el pla no s'enganxa a la cara" % gap)
	var on_top := DialogueCamera.shot_for(head, head)
	assert_true(on_top.is_finite(), "sense direcció, el pla continua sent vàlid")
	assert_true(on_top.origin.distance_to(head) >= DialogueCamera.MIN_DISTANCE,
			"ni damunt del cap s'hi acosta massa")


func test_camera_without_speaker_does_nothing() -> void:
	var camera := DialogueCamera.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(camera)
	assert_false(camera.frame_speaker(&"ningu", "Ningú"), "sense NPC no hi ha pla")
	assert_false(camera.is_framing(), "i la càmera del jugador es queda")
	camera.release()
	camera.free()


func test_every_item_has_model_and_icon() -> void:
	for def in ItemDB.all():
		assert_true(def.icon != null, "%s té icona" % def.id)
		var model := ItemModel.make(def)
		assert_true(model != null, "%s té model propi" % def.id)
		if model != null:
			assert_true(ItemModel.bounds(model).size.length() > 0.01, "%s té volum" % def.id)
			model.free()


func test_icons_belong_to_one_family() -> void:
	for def in ItemDB.all():
		if def.icon == null:
			continue
		var folder := def.icon.resource_path.get_base_dir().get_file()
		assert_true(folder in ["Items", "Weapons"], "%s fa servir una icona del model (%s)" % [def.id, folder])


func test_preview_renders_only_with_a_model() -> void:
	var preview := ItemPreview.new()
	preview.size = Vector2(300, 200)
	(Engine.get_main_loop() as SceneTree).root.add_child(preview)
	assert_true(preview.show_item(ItemDB.by_id(&"formatge")), "el formatge es veu en 3D")
	assert_eq(preview.viewport().render_target_update_mode, SubViewport.UPDATE_ALWAYS)
	assert_false(preview.show_item(null), "sense objecte no hi ha model")
	assert_eq(preview.viewport().render_target_update_mode, SubViewport.UPDATE_DISABLED)
	preview.free()


## Els ajustos de qualitat hi posaven la boira del món i la roba sortia blava.
func test_world_quality_skips_interface_viewports() -> void:
	var scene := Node3D.new()
	var preview := ItemPreview.new()
	scene.add_child(preview)
	GameSettings._apply_quality_node(scene, {"volumetric_fog": true, "glow_enabled": true})
	for node in preview.viewport().get_children():
		if node is WorldEnvironment:
			assert_false((node as WorldEnvironment).environment.volumetric_fog_enabled, "l'aparador no té boira")
	scene.free()
