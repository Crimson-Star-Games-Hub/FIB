@tool
extends McpTestSuite
## Ordinadors: fitxers de `terminals/`, opcions, accions de l'Inhibidor i
## pantalla retro del HUD.

const HUD_SCRIPT := "res://scripts/hud.gd"
const OPTION_KEYS := ["label", "text", "options", "action", "condition", "effects"]
## Accions que sap fer cada ordinador amb script propi.
const ACTIONS := {"inhibidor": ["estat", "encendre"]}
## Contingut de prova: carpetes, condicions, efectes i textos llargs.
const SAMPLE := {
	"title": "PROVA",
	"phosphor": "verd",
	"options": [
		{"label": "Nota", "text": ["Primer.", "Segon."], "effects": [{"flag": "prova_llegida", "value": true}]},
		{"label": "Carpeta", "options": [
			{"label": "Oculta", "text": "X", "condition": {"flag": "prova_llegida", "value": true}},
			{"label": "Dins", "text": "Y"},
		]},
		{"label": "Buida", "options": []},
	],
}

var _hud: CanvasLayer


func suite_name() -> String:
	return "terminals"


func setup() -> void:
	GameState.start_new_character("Prova ordinador", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.modal_open = false
	DialogueManager.flags.clear()
	GameSettings.access[&"reduced_motion"] = true
	_hud = load(HUD_SCRIPT).new()
	(Engine.get_main_loop() as SceneTree).root.add_child(_hud)


func teardown() -> void:
	GameSettings.access[&"reduced_motion"] = false
	GameState.modal_open = false
	DialogueManager.flags.clear()
	_hud.free()


func _spawn(terminal: ComputerTerminal) -> ComputerTerminal:
	track(terminal)
	(Engine.get_main_loop() as SceneTree).root.add_child(terminal)
	return terminal


func _sample() -> ComputerTerminal:
	var terminal := _spawn(ComputerTerminal.new())
	terminal._data = SAMPLE.duplicate(true)
	return terminal


func _labels(screen: TerminalScreen) -> Array:
	return screen._options.map(func(o: Dictionary) -> String: return o["label"])


# --- Fitxers -------------------------------------------------------------------

## Qualsevol entrada nova es revisa aquí: format, accions i lletres.
func test_every_terminal_file_is_well_written() -> void:
	var files := Array(DirAccess.get_files_at(ComputerTerminal.TERMINAL_DIR)) \
		.filter(func(f: String) -> bool: return f.ends_with(".json"))
	assert_true(files.has("inhibidor.json"), "Falta el fitxer de l'Inhibidor")
	for file: String in files:
		var id := file.get_basename()
		var data := ComputerTerminal.load_data(StringName(id))
		assert_true(data.has("title") and data.get("options") is Array,
			"%s ha de ser JSON vàlid, amb «title» i «options»" % file)
		assert_contains(["ambre", "verd"], String(data.get("phosphor", "ambre")), "%s: color desconegut" % file)
		_check_letters(file, String(data.get("title", "")))
		_check_options(file, data.get("options", []), ACTIONS.get(id, []))


func _check_options(file: String, options: Array, actions: Array) -> void:
	for option: Variant in options:
		assert_true(option is Dictionary and String((option as Dictionary).get("label", "")) != "",
			"%s: cada opció ha de tenir «label»" % file)
		var label := String(option["label"])
		var kinds := ["text", "options", "action"].filter(func(k: String) -> bool: return option.has(k))
		assert_eq(kinds.size(), 1, "%s · %s: ha de tenir «text», «options» o «action»" % [file, label])
		for key: String in option:
			assert_contains(OPTION_KEYS, key, "%s · %s: camp desconegut «%s»" % [file, label, key])
		if option.has("action"):
			assert_contains(actions, option["action"], "%s · %s: acció desconeguda" % [file, label])
		_check_letters(file, label + ComputerTerminal.entry_text(option))
		_check_options(file, option.get("options", []), actions)


func _check_letters(file: String, text: String) -> void:
	for letter in text + text.to_upper():
		assert_true(letter in "\n\t" or TerminalScreen.FONT.has_char(letter.unicode_at(0)),
			"%s: la font dels ordinadors no té la lletra «%s»" % [file, letter])


func test_font_covers_catalan_and_spanish() -> void:
	for letter in "ÀÈÉÍÏÒÓÚÜÇÑàèéíïòóúüçñ·¿¡«»—…’►↑↓←█":
		assert_true(TerminalScreen.FONT.has_char(letter.unicode_at(0)), "Falta la lletra %s" % letter)


func test_placed_computers_have_their_file() -> void:
	var ids := ["ajuntament_alcalde", "ajuntament_antesala"]
	for i in range(1, 5):
		ids.append("ajuntament_secretaria_%d" % i)
		ids.append("bunker_consola_%d" % i)
	for i in range(1, 3):
		ids.append("ajuntament_regidors_%d" % i)
	for id: String in ids:
		assert_false(ComputerTerminal.load_data(StringName(id)).is_empty(), "Falta terminals/%s.json" % id)


# --- Contingut -----------------------------------------------------------------

func test_computers_with_nothing_written_are_not_usable() -> void:
	var holder := Node3D.new()
	track(holder)
	assert_eq(ComputerTerminal.attach(holder, &"no_existeix", Vector3.ZERO, 0.0), null)
	assert_false(ComputerTerminal._has_content([{"label": "Buida", "options": []}]),
		"Una carpeta buida no és contingut")
	var empty := _spawn(ComputerTerminal.new())
	empty._player_nearby = true
	assert_false(empty.is_usable())
	assert_eq(empty.interaction_score(null), -1.0)


func test_conditions_and_empty_folders_hide_options() -> void:
	var terminal := _sample()
	assert_eq(terminal.visible_options(terminal.options()).size(), 2, "La carpeta buida no surt")
	var folder: Array = SAMPLE["options"][1]["options"]
	assert_eq(terminal.visible_options(folder).size(), 1)
	var result := terminal.choose(SAMPLE["options"][0])
	assert_eq(result["text"], "Primer.\n\nSegon.")
	assert_eq(terminal.visible_options(folder).size(), 2, "Llegir la nota desbloqueja l'altra")


func test_the_monitor_is_not_read_from_behind() -> void:
	var terminal := _sample()
	terminal.front_only = true
	var viewer := Node3D.new()
	track(viewer)
	(Engine.get_main_loop() as SceneTree).root.add_child(viewer)
	viewer.position = Vector3(0.0, 0.0, 1.0)
	assert_true(terminal._is_in_front(viewer))
	viewer.position.z = -1.0
	assert_false(terminal._is_in_front(viewer))


# --- Pantalla ------------------------------------------------------------------

func test_screen_opens_folders_and_goes_back() -> void:
	var screen: TerminalScreen = _hud._terminal
	assert_true(_hud.open_terminal(_sample()))
	assert_true(screen.visible and GameState.has_modal(&"terminal"))
	assert_eq(_labels(screen), ["Nota", "Carpeta"])
	screen._activate(1)
	assert_eq(_labels(screen), ["Dins"])
	assert_eq(screen._header.text, "PROVA ► CARPETA")
	screen._activate(0)
	assert_eq(screen._text.text, "Y")
	screen._go_back()
	screen._go_back()
	assert_eq(_labels(screen), ["Nota", "Carpeta"])
	assert_eq(screen._selected, 1, "En tornar, continua a la carpeta on era")
	screen._activate(screen._options.size())
	assert_false(screen.visible, "L'última fila surt de l'ordinador")
	assert_false(GameState.modal_open)


func test_keyboard_drives_the_screen() -> void:
	var screen: TerminalScreen = _hud._terminal
	_hud.open_terminal(_sample())
	for action in ["ui_down", "ui_accept"]:
		_press(screen, action)
	assert_eq(_labels(screen), ["Dins"], "Avall i Intro obren la carpeta")
	_press(screen, "interact")
	assert_eq(screen._mode, TerminalScreen.Mode.TEXT)
	for i in 3:
		assert_true(screen.visible)
		_press(screen, "ui_cancel")
	assert_false(screen.visible, "Esc torna enrere i, a l'inici, tanca")


func _press(screen: TerminalScreen, action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	screen._unhandled_input(event)


func test_typing_can_be_skipped() -> void:
	GameSettings.access[&"reduced_motion"] = false
	var screen: TerminalScreen = _hud._terminal
	_hud.open_terminal(_sample())
	assert_eq(screen._mode, TerminalScreen.Mode.BOOT)
	screen._accept()
	assert_eq(screen._mode, TerminalScreen.Mode.MENU, "L'engegada es pot saltar")
	screen._activate(0)
	assert_eq(screen._text.visible_characters, 0)
	screen._accept()
	assert_eq(screen._text.visible_characters, -1, "El primer cop acaba el text")
	assert_eq(screen._mode, TerminalScreen.Mode.TEXT)


# --- Inhibidor -----------------------------------------------------------------

func test_inhibitor_needs_the_password_and_turns_on() -> void:
	var terminal := _spawn(InhibitorTerminal.new()) as InhibitorTerminal
	var fired := [0]
	terminal.activated.connect(func() -> void: fired[0] += 1)
	var screen: TerminalScreen = _hud._terminal
	terminal.interact()
	assert_true(screen.visible, "L'ordinador de l'Inhibidor obre la pantalla")
	var turn_on := _labels(screen).find("Encendre l'Inhibidor")
	assert_true(turn_on >= 0)
	screen._activate(turn_on)
	assert_contains(screen._text.text, "Accés denegat")
	assert_false(bool(DialogueManager.get_flag("tt_inhib_dialeg", false)))
	screen._go_back()
	GameState.add_item(ItemDB.paper_contrasenya(), 1)
	screen._activate(turn_on)
	assert_contains(screen._text.text, "L'Inhibidor s'ha encès.")
	assert_true(bool(DialogueManager.get_flag("tt_inhib_dialeg", false)))
	assert_eq(fired[0], 1)
	assert_eq(screen._material.get_shader_parameter("phosphor"), ComputerTerminal.PHOSPHOR_GREEN)
	screen._go_back()
	assert_eq(_labels(screen).find("Encendre l'Inhibidor"), -1, "Un cop encès, l'opció desapareix")


func test_destroyed_inhibitor_does_not_answer() -> void:
	var terminal := _spawn(InhibitorTerminal.new())
	DialogueManager.set_flag("inhibidor_destruit", true)
	terminal.interact()
	assert_false(_hud._terminal.visible)


func test_sabotage_only_answers_with_the_contract() -> void:
	var node := _spawn(load("res://scripts/inhibitor_sabotage.gd").new())
	assert_false(node.is_usable(), "Sense el contracte no surt l'opció de rebentar-lo")
