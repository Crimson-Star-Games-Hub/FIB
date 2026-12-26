@tool
extends McpTestSuite
## Tests de regressió de la pantalla de diàleg: el jugador no ha de poder
## tancar un diàleg prement Esc. La sortida ha de passar sempre per una
## resposta del diàleg (o pel botó/opció que correspongui).

const DIALOGUE_SCREEN := "res://scripts/dialogue_screen.gd"


func suite_name() -> String:
	return "dialogue_screen"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## La pantalla no ha de tenir cap branca que tanqui el diàleg amb KEY_ESCAPE.
func test_escape_does_not_close_dialogue() -> void:
	var text := _read_text(DIALOGUE_SCREEN)
	assert_true(text != "", "dialogue_screen.gd ha d'existir")
	assert_false(text.contains("KEY_ESCAPE"),
		"La pantalla de diàleg no ha de gestionar Esc per tancar-se")


## Les pistes de la interfície no han de prometre [Esc] com a sortida.
func test_hints_do_not_mention_escape() -> void:
	var text := _read_text(DIALOGUE_SCREEN)
	assert_true(text != "", "dialogue_screen.gd ha d'existir")
	assert_false(text.contains("[Esc]"),
		"Les pistes de la pantalla de diàleg no han de prometre [Esc] per sortir")


## El requisit d'un speech check s'ha de pintar en verd si es superarà i en
## vermell si fallarà, sense trencar els claudàtors literals amb el BBCode.
func test_check_requirement_is_coloured_by_result() -> void:
	var script = load(DIALOGUE_SCREEN)
	assert_true(script != null, "dialogue_screen.gd ha de carregar")
	if script == null:
		return
	var constants: Dictionary = script.get_script_constant_map()
	var pass_color := String(constants.get("CHECK_PASS_BBCODE", ""))
	var fail_color := String(constants.get("CHECK_FAIL_BBCODE", ""))
	assert_true(pass_color != "" and fail_color != "",
		"Calen colors per al requisit superat i fallat")

	var ok := String(script.format_check_label(1, "[ Autoritat 8 ] Convénce'l", true))
	var ko := String(script.format_check_label(2, "[ Autoritat 8 ] Convénce'l", false))
	assert_contains(ok, "[color=%s]" % pass_color,
		"El requisit superat ha de ser verd")
	assert_contains(ko, "[color=%s]" % fail_color,
		"El requisit fallat ha de ser vermell")
	assert_contains(ok, "[lb] Autoritat 8 ]",
		"Els claudàtors del requisit han de ser literals")
	assert_contains(ok, "Convénce'l", "La resta de l'opció s'ha de conservar")

	var screen_text := _read_text(DIALOGUE_SCREEN)
	assert_contains(screen_text, "will_pass_check",
		"La pantalla ha de consultar el resultat real del check")
	assert_contains(screen_text, "RichTextLabel",
		"El requisit acolorit necessita text amb BBCode")
