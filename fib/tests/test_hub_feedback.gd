@tool
extends McpTestSuite
## Hub local (tools/dialogue_editor.py) i feedback in-game [F8]: l'acció
## existeix a l'InputMap, la pantalla construeix entrades vàlides per al hub
## i la safata local es pot escriure i rellegir. El contracte HTTP (POST
## /api/feedback) el cobreix el `--self-test` i la prova manual del hub.

const FeedbackScreenScript := preload("res://scripts/feedback_screen.gd")
const HUD_SCRIPT := "res://scripts/hud.gd"
const INBOX_TMP := "res://tools/tmp_hub_inbox_test.jsonl"


func suite_name() -> String:
	return "hub_feedback"


func test_toggle_feedback_action_is_f8() -> void:
	assert_true(InputMap.has_action("toggle_feedback"), "Falta l'acció toggle_feedback a project.godot")
	var found := false
	for event in InputMap.action_get_events("toggle_feedback"):
		if event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_F8:
			found = true
	assert_true(found, "toggle_feedback ha de ser la tecla F8")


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


func test_hud_opens_the_feedback_screen() -> void:
	var hud_text := _read_text(HUD_SCRIPT)
	assert_contains(hud_text, "toggle_feedback", "El HUD ha d'escoltar l'acció toggle_feedback")
	assert_contains(hud_text, "FeedbackScreenScript", "El HUD ha de crear la pantalla de feedback")
	assert_contains(hud_text, "_toggle_feedback", "El HUD ha d'obrir/tancar la pantalla amb una funció pròpia")


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text
