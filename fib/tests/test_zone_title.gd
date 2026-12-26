@tool
extends McpTestSuite
## Proves del títol de zona emergent: registre central de títols, aparició una
## sola vegada per zona i partida, fosa de sortida, persistència amb el guardat
## i reinici en crear un personatge nou.

const ZoneRegistryScript := preload("res://scripts/zone_registry.gd")
const ZoneTitleScript := preload("res://scripts/zone_title_overlay.gd")
const SAVE_GAME_SCRIPT := "res://scripts/save_game.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"

var _visited_backup: Dictionary = {}


func suite_name() -> String:
	return "zone_title"


func setup() -> void:
	_visited_backup = GameState.visited_zones.duplicate(true)
	GameState.visited_zones.clear()


func teardown() -> void:
	GameState.visited_zones = _visited_backup.duplicate(true)


func _scene_files() -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open("res://scenes")
	if dir == null:
		return out
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if not dir.current_is_dir() and fname.ends_with(".tscn") \
				and fname != "main_menu.tscn" and fname != "post_process.tscn" \
				and fname != "player.tscn":
			out.append("res://scenes/" + fname)
		fname = dir.get_next()
	dir.list_dir_end()
	return out


func test_registry_covers_every_3d_scene() -> void:
	var scenes := _scene_files()
	assert_true(scenes.size() >= 15, "S'han de detectar totes les escenes 3D del joc")
	for path in scenes:
		assert_true(ZoneRegistryScript.TITLES.has(path),
			"Falta el títol emergent de %s a ZoneRegistry.TITLES" % path)
		assert_true(ZoneRegistryScript.CARD_TITLES.has(path),
			"Falta el títol de targeta de %s a ZoneRegistry.CARD_TITLES" % path)
		assert_true(not ZoneRegistryScript.title_for_scene(path).is_empty(),
			"El títol de %s no pot ser buit" % path)
		assert_true(not ZoneRegistryScript.card_title(path).is_empty(),
			"El títol de targeta de %s no pot ser buit" % path)
	assert_eq(ZoneRegistryScript.title_for_scene("res://scenes/raso.tscn"), "EL RASO")
	assert_eq(ZoneRegistryScript.title_for_scene("res://scenes/game.tscn"), "HOSPITAL CENTRAL")
	assert_eq(ZoneRegistryScript.title_for_scene("res://scenes/platja_naufragi.tscn"),
		"PLATJA DEL NAUFRAGI")
	# Les cases comparteixen escena i reben el títol de la casa concreta.
	assert_eq(ZoneRegistryScript.title_for_scene("res://scenes/casa_raso.tscn", &"remedios"),
		HouseRegistry.interior_title(&"remedios"))
	assert_true(ZoneRegistryScript.zone_key("res://scenes/casa_raso.tscn", &"remedios")
		!= ZoneRegistryScript.zone_key("res://scenes/casa_raso.tscn", &"roque"),
		"Cada casa ha de tenir una clau de zona pròpia")
	var unknown := ZoneRegistryScript.card_title("res://scenes/escena_prova.tscn")
	assert_eq(unknown, "Escena Prova", "Una escena desconeguda ha de tenir un títol derivat")
	assert_eq(ZoneRegistryScript.card_title(""), "-", "Una escena buida ha de retornar '-'")


func test_save_game_uses_central_registry() -> void:
	var text := FileAccess.get_file_as_string(SAVE_GAME_SCRIPT)
	assert_contains(text, "zone_registry.gd", "SaveGame ha d'usar el registre central de zones")
	assert_contains(text, "ZoneRegistryScript.card_title(scene_path)",
		"SaveGame.zone_title ha de delegar al registre central")
	assert_eq(SaveGame.zone_title("res://scenes/camp_vandals.tscn"), "Camp dels Vàndalos")
	assert_eq(SaveGame.zone_title("res://scenes/raso.tscn"), "El Raso")


func test_overlay_shows_once_per_zone_and_fades() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var overlay = ZoneTitleScript.new()
	tree.root.add_child(overlay)
	track(overlay)
	assert_false(overlay.visible, "El títol ha de començar amagat")
	assert_true(overlay.try_show_scene("res://scenes/raso.tscn"),
		"La primera entrada a El Raso ha de mostrar el títol")
	assert_eq(overlay.title_text(), "EL RASO", "El títol emergent ha de ser EL RASO")
	assert_true(overlay.visible, "El títol s'ha de fer visible")
	assert_true(overlay.is_playing(), "El títol ha d'estar reproduint-se")
	assert_true(GameState.has_visited_zone("res://scenes/raso.tscn"),
		"La zona ha de quedar marcada com a visitada")
	# La segona entrada no el torna a mostrar.
	assert_false(overlay.try_show_scene("res://scenes/raso.tscn"),
		"El títol no s'ha de repetir en tornar a la mateixa zona")
	# Les cases: el títol surt del nom real de la casa.
	assert_true(overlay.try_show_scene("res://scenes/casa_raso.tscn", &"remedios"),
		"La primera entrada a casa de la Remedios ha de mostrar el seu títol")
	assert_eq(overlay.title_text(), HouseRegistry.interior_title(&"remedios"))
	assert_false(overlay.try_show_scene("res://scenes/casa_raso.tscn", &"remedios"),
		"El títol de la casa no s'ha de repetir")
	assert_true(overlay.try_show_scene("res://scenes/casa_raso.tscn", &"roque"),
		"Una altra casa ha de tenir el seu propi títol emergent")
	# Fosa d'entrada, pausa i fosa de sortida.
	overlay._process(0.0)
	assert_true(overlay.modulate.a <= 0.01, "El títol comença transparent")
	overlay._process(overlay.FADE_IN_TIME + 0.01)
	assert_true(overlay.modulate.a >= 0.99, "Després de la fosa d'entrada el títol és opac")
	overlay._process(overlay.HOLD_TIME + overlay.FADE_OUT_TIME + 0.05)
	assert_false(overlay.is_playing(), "El títol s'ha d'acabar tancant sol")
	assert_false(overlay.visible, "En acabar el títol ha de quedar amagat")
	assert_true(overlay.modulate.a <= 0.01, "En acabar el títol ha de quedar transparent")


func test_visited_zones_are_saved_and_reset() -> void:
	GameState.visited_zones.clear()
	GameState.mark_zone_visited("res://scenes/raso.tscn")
	GameState.mark_zone_visited("res://scenes/casa_raso.tscn:remedios")
	assert_true(GameState.has_visited_zone("res://scenes/raso.tscn"))
	assert_true(GameState.has_visited_zone("res://scenes/casa_raso.tscn:remedios"))
	var data := GameState.to_save_data()
	var world: Dictionary = data.get("world", {})
	var saved: Dictionary = world.get("visited_zones", {})
	assert_true(bool(saved.get("res://scenes/raso.tscn", false)),
		"El guardat ha d'incloure les zones visitades")
	assert_true(bool(saved.get("res://scenes/casa_raso.tscn:remedios", false)),
		"El guardat ha d'incloure les cases visitades")
	# El roundtrip complet del guardat conserva les zones visitades.
	GameState.start_new_character("Altres", GameState.GENDER_MALE, {}, &"", &"")
	assert_true(GameState.visited_zones.is_empty(),
		"Un personatge nou ha de reiniciar les zones visitades")
	assert_true(GameState.restore_from_save_data(data))
	assert_true(GameState.has_visited_zone("res://scenes/raso.tscn"),
		"Carregar la partida ha de recuperar les zones visitades")
	assert_true(GameState.has_visited_zone("res://scenes/casa_raso.tscn:remedios"),
		"Carregar la partida ha de recuperar les cases visitades")
	GameState.start_new_character("Nou", GameState.GENDER_FEMALE, {}, &"", &"")
	assert_true(GameState.visited_zones.is_empty(),
		"Crear un personatge nou ha de tornar a buidar les zones visitades")


func test_hud_embeds_zone_title_overlay() -> void:
	var text := FileAccess.get_file_as_string(HUD_SCRIPT)
	for marker in [
		"zone_title_overlay.gd", "ZoneTitleScript.new()", "_tick_zone_title(delta)",
		"_zone_title.try_show_scene(path, GameState.current_house)",
	]:
		assert_contains(text, marker, "El HUD ha d'integrar el títol de zona (%s)" % marker)
