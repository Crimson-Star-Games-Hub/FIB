@tool
extends McpTestSuite
## Tests de la pantalla del personatge (tecla C): registre de faccions,
## relacions persistents a GameState, repartiment de punts amb el ratolí i
## obertura des del HUD.

const HUD_SCRIPT := "res://scripts/hud.gd"


func suite_name() -> String:
	return "personatge"


func setup() -> void:
	# Cada prova comença amb un personatge net i amb el joc principal actiu
	# (primera missió desactivada, que és quan la pantalla C es pot obrir).
	GameState.start_new_character("Prova", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.modal_open = false


func teardown() -> void:
	GameState.modal_open = false


func _make_screen() -> CharacterScreen:
	var screen := CharacterScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	return screen


# --- Registre de faccions -----------------------------------------------------

func test_faction_registry_is_complete() -> void:
	assert_eq(Faction.ALL.size(), 10, "Hi ha d'haver 10 faccions")
	assert_eq(Faction.MAIN.size(), 3, "Hi ha d'haver 3 faccions principals")
	assert_eq(Faction.SECONDARY.size(), 4, "Hi ha d'haver 4 faccions secundàries")
	assert_eq(Faction.LOCAL.size(), 3, "I la gent dels 3 llocs habitats")
	assert_eq(Faction.MAIN.size() + Faction.SECONDARY.size() + Faction.LOCAL.size(),
		Faction.ALL.size(), "Principals, secundàries i locals han de cobrir totes les faccions")
	for faction in Faction.ALL:
		assert_true(Faction.display_name(faction) != "", "Falta el nom de %s" % faction)
		assert_true(Faction.description(faction) != "", "Falta la descripció de %s" % faction)
		assert_true(Faction.default_relation(faction) >= Faction.MIN_RELATION,
			"La relació inicial de %s no pot ser menor que -100" % faction)
		assert_true(Faction.default_relation(faction) <= Faction.MAX_RELATION,
			"La relació inicial de %s no pot ser major que +100" % faction)


func test_all_factions_start_neutral_except_guard() -> void:
	for faction in Faction.ALL:
		var expected := -100 if faction == Faction.GUARDIA_ATLANTICA else 0
		assert_eq(Faction.default_relation(faction), expected,
			"La relació inicial de %s és incorrecta" % Faction.display_name(faction))
	assert_eq(Faction.relation_label(0), "NEUTRAL")
	assert_eq(Faction.relation_label(-100), "ENEMIC")
	assert_eq(Faction.relation_label(100), "ALIAT")


func test_relations_are_clamped_and_emit_signal() -> void:
	var relations := FactionRelations.new()
	var seen: Array = []
	var on_change := func(faction: StringName, value: int) -> void:
		seen.append([faction, value])
	relations.relation_changed.connect(on_change)

	assert_eq(relations.get_relation(Faction.CONFEDERACIO_EBRE), 0)
	assert_eq(relations.add_relation(Faction.CONFEDERACIO_EBRE, 25), 25)
	assert_eq(relations.get_relation(Faction.CONFEDERACIO_EBRE), 25)
	assert_eq(relations.set_relation(Faction.CONFEDERACIO_EBRE, 500), 100,
		"La relació no pot superar +100")
	assert_eq(relations.add_relation(Faction.CONFEDERACIO_EBRE, 50), 0,
		"Ja és al màxim i no s'hi pot sumar res")
	assert_eq(relations.set_relation(Faction.CONFEDERACIO_EBRE, -500), -100,
		"La relació no pot baixar de -100")
	assert_eq(relations.set_relation(&"inexistent", 10), 0,
		"Una facció desconeguda no s'ha de poder modificar")
	assert_eq(seen.size(), 3, "Cada canvi real ha d'emetre un senyal")
	relations.relation_changed.disconnect(on_change)


# --- GameState -----------------------------------------------------------------

func test_game_state_exposes_relations_and_resets_them() -> void:
	assert_eq(GameState.get_faction_relation(Faction.GUARDIA_ATLANTICA), -100,
		"La Guàrdia Atlàntica ha de començar enemiga")
	assert_eq(GameState.get_faction_relation(Faction.JESUITES), 0)
	assert_eq(GameState.change_faction_relation(Faction.GUARDIA_ATLANTICA, 30), 30)
	assert_eq(GameState.get_faction_relation(Faction.GUARDIA_ATLANTICA), -70)
	assert_eq(GameState.set_faction_relation(Faction.GUARDIA_ATLANTICA, 999), 100)

	GameState.start_new_character("Nova", GameState.GENDER_FEMALE, {})
	assert_eq(GameState.get_faction_relation(Faction.GUARDIA_ATLANTICA), -100,
		"Un personatge nou ha de reiniciar la relació amb la Guàrdia Atlàntica")
	assert_eq(GameState.get_faction_relation(Faction.SEGONA_GRAN_HORDA), 0,
		"La resta de faccions han de tornar a 0")


# --- Pantalla ------------------------------------------------------------------

func test_character_screen_builds_all_rows() -> void:
	var screen := _make_screen()
	assert_eq(screen._attr_values.size(), Attribute.ALL.size(),
		"Hi ha d'haver una fila per a cada atribut")
	assert_eq(screen._attr_buttons.size(), Attribute.ALL.size(),
		"Hi ha d'haver un botó [+] per a cada atribut")
	assert_eq(screen._faction_values.size(), Faction.ALL.size(),
		"Hi ha d'haver una fila per a cada facció")
	assert_true(screen._points_label != null, "Falta l'indicador de punts disponibles")
	screen.open()
	assert_true(screen.visible, "La pantalla s'ha d'obrir")


func test_clicking_plus_allocates_points() -> void:
	var screen := _make_screen()
	GameState.stats.unspent_points = 3
	screen.open()
	var before := GameState.get_attribute(Attribute.PLOM)
	assert_false(screen._attr_buttons[Attribute.PLOM].disabled,
		"Amb punts disponibles el botó [+] ha d'estar actiu")

	screen._on_allocate(Attribute.PLOM)
	assert_eq(GameState.get_attribute(Attribute.PLOM), before + 1,
		"El clic a [+] ha de sumar un punt")
	assert_eq(screen._attr_values[Attribute.PLOM].text, str(before + 1),
		"La fila s'ha d'actualitzar a l'instant")
	assert_eq(GameState.stats.unspent_points, 2)

	screen._on_allocate(Attribute.PLOM)
	screen._on_allocate(Attribute.PLOM)
	assert_eq(GameState.stats.unspent_points, 0)
	assert_true(screen._attr_buttons[Attribute.PLOM].disabled,
		"Sense punts, el botó [+] ha d'estar inhabilitat")
	assert_true(screen._attr_buttons[Attribute.MEDICINA].disabled,
		"Els altres botons també s'han d'inhabilitar")


func test_character_screen_shows_faction_relations() -> void:
	var screen := _make_screen()
	screen.open()
	assert_eq(screen._faction_values[Faction.GUARDIA_ATLANTICA].text, "-100",
		"La Guàrdia Atlàntica s'ha de mostrar a -100")
	assert_eq(screen._faction_labels[Faction.GUARDIA_ATLANTICA].text, "ENEMIC")
	assert_eq(screen._faction_values[Faction.TERRA_LLIURE].text, "0")
	GameState.set_faction_relation(Faction.TERRA_LLIURE, 45)
	assert_eq(screen._faction_values[Faction.TERRA_LLIURE].text, "+45",
		"La pantalla ha de reaccionar al canvi de relació")
	assert_eq(screen._faction_labels[Faction.TERRA_LLIURE].text, "DE CONFIANÇA")


func test_hud_opens_character_screen_with_c() -> void:
	var text := _read_text(HUD_SCRIPT)
	assert_contains(text, "KEY_C", "El HUD ha de respondre a la tecla C")
	assert_contains(text, "C: personatge", "El recordatori de tecles ha de mostrar C")
	assert_contains(text, "CharacterScreen", "El HUD ha de crear la pantalla del personatge")

	var hud: CanvasLayer = load(HUD_SCRIPT).new()
	Engine.get_main_loop().root.add_child(hud)
	track(hud)
	assert_true(hud._character != null, "Cal una instància de CharacterScreen")
	hud._toggle_character()
	assert_true(hud._character.visible, "La tecla C ha d'obrir la pantalla")
	assert_true(GameState.modal_open, "Mentre la pantalla és oberta el joc ha d'estar en modal")
	hud._toggle_character()
	assert_false(hud._character.visible, "Tornar a prémer C l'ha de tancar")
	assert_false(GameState.modal_open, "En tancar s'ha d'alliberar el mode modal")


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text
