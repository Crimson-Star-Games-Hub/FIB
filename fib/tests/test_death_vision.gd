@tool
extends McpTestSuite
## Tests de l'efecte de visió de mort (desenfocament i visió doble) del HUD.

const SHADER_PATH := "res://shaders/death_vision.gdshader"
const HUD_SCRIPT := "res://scripts/hud.gd"


func suite_name() -> String:
	return "death_vision"


func test_shader_exists() -> void:
	assert_true(ResourceLoader.exists(SHADER_PATH), "Ha d'existir el shader de visió de mort")
	var shader: Shader = load(SHADER_PATH)
	assert_true(shader != null, "El shader s'ha de poder carregar")


func test_hud_toggles_vision_layer() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var hud: CanvasLayer = load(HUD_SCRIPT).new()
	tree.root.add_child(hud)
	track(hud)
	assert_true(hud.has_method("set_death_vision"), "El HUD ha de controlar la visió de mort")
	hud.set_death_vision(0.5)
	assert_true(hud._vision_layer.visible, "Amb intensitat la capa es mostra")
	assert_eq(hud._vision_layer.layer, 9, "La distorsió va per sota del HUD")
	var strength: float = hud._vision_material.get_shader_parameter("strength")
	assert_true(absf(strength - 0.5) < 0.001, "S'ha d'aplicar la intensitat al shader")
	hud.set_death_vision(0.0)
	assert_false(hud._vision_layer.visible, "Sense intensitat la capa s'amaga")
	tree.root.remove_child(hud)
	hud.queue_free()
