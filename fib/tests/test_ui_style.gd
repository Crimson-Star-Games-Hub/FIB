@tool
extends McpTestSuite
## Estil comú de la interfície, fons 3D del menú principal i visibilitat del HUD.

const HUD_SCRIPT := "res://scripts/hud.gd"

var _hud: CanvasLayer


func suite_name() -> String:
	return "ui_style"


func setup() -> void:
	GameState.start_new_character("Prova estil", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.modal_open = false
	GameSettings.access[&"hud_always"] = false
	_hud = load(HUD_SCRIPT).new()
	(Engine.get_main_loop() as SceneTree).root.add_child(_hud)


func teardown() -> void:
	Input.action_release(&"show_hud")
	GameState.modal_open = false
	GameSettings.access[&"hud_always"] = false
	_hud.free()


## Deixa passar prou estona perquè cap bloc no quedi obert pel començament.
func _let_fade() -> void:
	for i in 60:
		_hud._view._process(0.5)


func test_theme_file_matches_its_builder() -> void:
	assert_eq(ProjectSettings.get_setting("gui/theme/custom"), UiTheme.PATH, "El projecte ha de carregar el tema comú")
	var saved := load(UiTheme.PATH) as Theme
	var fresh := UiTheme.build()
	assert_eq(saved.default_font, MenuStyle.TEXT_FONT, "El text corrent és Barlow")
	var types := Array(fresh.get_type_list())
	var saved_types := Array(saved.get_type_list())
	types.sort()
	saved_types.sort()
	assert_eq(saved_types, types, "Cal regenerar el tema: tools/build_ui_theme.gd")
	for type in types:
		for item in fresh.get_color_list(type):
			assert_eq(saved.get_color(item, type), fresh.get_color(item, type), "Color antic: %s/%s" % [type, item])
		for item in fresh.get_stylebox_list(type):
			var a := saved.get_stylebox(item, type) as StyleBoxFlat
			var b := fresh.get_stylebox(item, type) as StyleBoxFlat
			if b != null:
				assert_true(a != null and a.bg_color == b.bg_color and a.border_color == b.border_color
					and a.corner_radius_top_left == b.corner_radius_top_left, "Caixa antiga: %s/%s" % [type, item])


## Totes dues fonts han de tenir els caràcters del català i del castellà.
func test_fonts_cover_catalan_and_spanish() -> void:
	for font: Font in [MenuStyle.TITLE_FONT, MenuStyle.TEXT_FONT, MenuStyle.STRONG_FONT]:
		for letter in "ÀÈÉÍÏÒÓÚÜÇÑàèéíïòóúüçñ·":
			assert_true(font.has_char(letter.unicode_at(0)), "Falta «%s» a %s" % [letter, font.resource_path])


func test_quiet_hud_keeps_only_what_matters() -> void:
	_let_fade()
	for id in [&"life", &"level", &"quest", &"money", &"weapon", &"clock", &"help"]:
		assert_false(_hud._view.wants(id), "Sense novetats, %s s'ha d'amagar" % id)
	assert_eq(_hud._life_box.modulate.a, 0.0, "La vida plena s'esvaeix del tot")
	assert_true(_hud._view.wants(&"aim"), "El punt de mira hi és sempre")
	assert_true(_hud._view.wants(&"route"), "El rumb de la missió hi és sempre")


func test_change_wakes_its_block() -> void:
	_let_fade()
	GameState.add_vaines(5)
	assert_true(_hud._view.wants(&"money"), "Guanyar Vaines ensenya el comptador")
	assert_false(_hud._view.wants(&"weapon"), "I no desperta la resta")


func test_low_life_does_not_hide() -> void:
	GameState.take_damage(Attribute.PLOM, GameState.health.max_hp() * 0.7)
	_let_fade()
	assert_true(_hud._view.wants(&"life"), "Amb poca vida la barra es queda")


func test_open_screen_hides_all_but_life_and_key_shows_it() -> void:
	_let_fade()
	Input.action_press(&"show_hud")
	assert_true(_hud._view.wants(&"weapon"), "Mantenir la tecla ho ensenya tot")
	GameState.modal_open = true
	_hud._view._process(0.1)
	assert_false(_hud._view.wants(&"aim"), "Amb una pantalla oberta no surt res")
	assert_eq(_hud._crosshair.modulate.a, 0.0, "Ni el punt de mira")
	assert_true(_hud._view.wants(&"life"), "La vida es queda visible amb una pantalla oberta")
	_hud._view._process(0.2)
	assert_gt(_hud._life_box.modulate.a, 0.0, "I no s'esvaeix sota l'inventari")
	assert_gt(_hud._life_box.get_index(), _hud._inventory.get_index(),
		"La barra de vida va per sobre del fosc de l'inventari")


func test_always_visible_option() -> void:
	_let_fade()
	GameSettings.access[&"hud_always"] = true
	for id in [&"life", &"money", &"weapon", &"help"]:
		assert_true(_hud._view.wants(id), "Amb l'opció activa, %s no s'amaga" % id)


## L'escena del menú s'ha de poder muntar i no pot deixar llums elèctrics encesos.
func test_menu_backdrop_builds() -> void:
	var hall := MenuBackdrop.new()
	hall.build()
	track(hall)
	assert_gt(hall.find_children("*", "MeshInstance3D", true, false).size(), 20, "El vestíbul ha de tenir peces")
	assert_eq(hall.find_children("*", "Camera3D", true, false).size(), 1, "Una sola càmera")
	assert_eq(hall.find_children("*", "WorldEnvironment", true, false).size(), 1, "Un sol entorn")
	var shadows := 0
	for light in hall.find_children("*", "Light3D", true, false):
		shadows += int((light as Light3D).shadow_enabled)
	assert_true(shadows <= 4, "Com a màxim quatre llums amb ombra (pressupost de Mitjà)")

## El joc es diu Codename Iberia, però les partides segueixen on eren.
func test_new_name_keeps_old_saves() -> void:
	assert_eq(ProjectSettings.get_setting("application/config/name"), "Codename Iberia")
	assert_true(ProjectSettings.get_setting("application/config/use_custom_user_dir"), "Carpeta d'usuari fixa")
	assert_true(OS.get_user_data_dir().replace("\\", "/").ends_with("Godot/app_userdata/FIB"),
		"Les partides antigues s'han de trobar: %s" % OS.get_user_data_dir())

