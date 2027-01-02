@tool
extends McpTestSuite
## Hub local (tools/dialogue_editor.py) i feedback in-game [F8]/[F9]: l'acció
## existeix a l'InputMap, la pantalla construeix entrades vàlides per al hub
## i la safata local es pot escriure i rellegir. El contracte HTTP (POST
## /api/feedback) el cobreix el `--self-test` i la prova manual del hub.

const FeedbackScreenScript := preload("res://scripts/feedback_screen.gd")
const HUD_SCRIPT := "res://scripts/hud.gd"
const INBOX_TMP := "res://tools/tmp_hub_inbox_test.jsonl"


func suite_name() -> String:
	return "hub_feedback"


func test_toggle_feedback_action_is_f8_and_f9() -> void:
	assert_true(InputMap.has_action("toggle_feedback"), "Falta l'acció toggle_feedback a project.godot")
	# F8: fora de l'editor. F9: dins de l'editor, perquè F8 és la drecera
	# «Stop Scene» de Godot i atura el joc abans que l'arribi a veure.
	var found_f8 := false
	var found_f9 := false
	for event in InputMap.action_get_events("toggle_feedback"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F8:
			found_f8 = true
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F9:
			found_f9 = true
	assert_true(found_f8, "toggle_feedback ha de ser la tecla F8 (joc exportat/standalone)")
	assert_true(found_f9, "toggle_feedback ha de ser també la tecla F9 (jugant des de l'editor: F8 atura l'escena)")


## Una acció de l'InputMap es menja la tecla abans que hi arribin les de prova del HUD.
func test_the_hud_test_keys_are_not_taken_by_an_action() -> void:
	var find := RegEx.create_from_string("(?m)^\\t+KEY_(F\\d+):")
	var keys: Array = find.search_all(FileAccess.get_file_as_string("res://scripts/hud.gd")).map(
		func(found: RegExMatch) -> int: return OS.find_keycode_from_string(found.get_string(1)))
	assert_true(KEY_F6 in keys, "F6 ha de donar experiència")
	for action in InputMap.get_actions():
		if action.begins_with("ui_") or action.begins_with("spatial_editor"):
			continue
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				assert_false((event as InputEventKey).physical_keycode in keys, "%s fa servir una tecla de prova" % action)


func test_build_entry_is_valid_for_the_hub() -> void:
	var ctx := {"escena": "Raso", "posicio": "1.0, 2.0, 3.0"}
	var entry: Dictionary = FeedbackScreenScript.build_entry("  La porta no s'obre.  ", "bug", ctx)
	assert_eq(String(entry["text"]), "La porta no s'obre.")
	assert_eq(String(entry["kind"]), "bug")
	assert_eq(String(entry["status"]), "nou")
	assert_true(String(entry["id"]) != "", "L'entrada necessita id (per fondre la safata sense duplicats)")
	assert_eq((entry["context"] as Dictionary)["escena"], "Raso")
	var bad_kind: Dictionary = FeedbackScreenScript.build_entry("x", "inventat", ctx)
	assert_eq(String(bad_kind["kind"]), "altre", "Un tipus desconegut ha de caure a «altre»")


func test_inbox_roundtrip() -> void:
	var path := INBOX_TMP
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var entry: Dictionary = FeedbackScreenScript.build_entry("Provant la safata", "idea", {})
	assert_true(FeedbackScreenScript.append_inbox(entry, path))
	var f := FileAccess.open(path, FileAccess.READ)
	assert_true(f != null, "La safata temporal s'ha de poder rellegir")
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	assert_true(parsed is Dictionary, "La línia de la safata ha de ser JSON")
	assert_eq(String((parsed as Dictionary)["text"]), "Provant la safata")
	DirAccess.remove_absolute(path)


func test_screen_not_ready_does_not_crash() -> void:
	# Fora de l'arbre (_ready no ha corregut, _text/_kind són nuls): obrir,
	# construir l'entrada i prémer els botons no han de fer saltar errors.
	var screen = FeedbackScreenScript.new()
	track(screen)
	assert_true(screen.get("_text") == null, "Fora de l'arbre la UI encara no existeix")
	screen.open()
	var entry: Dictionary = screen._current_entry()
	assert_eq(String(entry["text"]), "")
	assert_eq(String(entry["kind"]), "altre")
	screen._on_send_pressed()
	screen._on_inbox_pressed()
	screen._save_to_inbox("prova")
	assert_true(screen.get("_pending_entry").is_empty(), "Sense entrada, no s'ha de desar res a la safata")


func test_screen_in_tree_opens_closes_and_reopens() -> void:
	var screen = FeedbackScreenScript.new()
	track(screen)
	(Engine.get_main_loop() as SceneTree).root.add_child(screen)
	assert_true(not screen.visible, "Ha de néixer amagada")
	screen.open()
	assert_true(screen.visible, "open() l'ha de mostrar")
	screen._text.text = "La porta no s'obre · çà étest — amb accents"
	screen._close()
	assert_true(not screen.visible, "_close() l'ha d'amagar")
	screen.open()
	assert_true(screen.visible, "La segona obertura (tornar a prémer F8) ha de funcionar")
	screen._close()


func test_hud_opens_the_feedback_screen() -> void:
	var hud_text := _read_text(HUD_SCRIPT)
	assert_contains(hud_text, "toggle_feedback", "El HUD ha d'escoltar l'acció toggle_feedback")
	assert_contains(hud_text, "FeedbackScreenScript", "El HUD ha de crear la pantalla de feedback")
	assert_contains(hud_text, "_toggle_feedback", "El HUD ha d'obrir/tancar la pantalla amb una funció pròpia")
	assert_contains(hud_text, "_feedback_screen == null", "_toggle_feedback ha de tolerar la pantalla sense crear (F8 no ha de petar)")


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text
