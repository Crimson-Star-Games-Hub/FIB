@tool
extends McpTestSuite
## Tests de la pantalla de creació de personatge i de l'aplicació de l'estat
## del personatge nou al GameState.

const CREATION_SCREEN := "res://scripts/character_creation_screen.gd"
const GAME_STATE_SCRIPT := "res://scripts/game_state.gd"


func suite_name() -> String:
	return "character_creation"


func _make_screen() -> CharacterCreationScreen:
	var screen: CharacterCreationScreen = load(CREATION_SCREEN).new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	return screen


## Reparteix tots els punts en rotació entre els atributs amb espai (sense
## bucle infinit si algun atribut arriba al màxim de creació).
func _spend_all_points(screen: CharacterCreationScreen) -> void:
	var guard := 0
	while screen.points_left() > 0 and guard < 200:
		for attr in Attribute.ALL:
			if screen.points_left() <= 0:
				break
			if screen.attribute_value(attr) < CharacterStats.CREATION_MAX:
				screen.add_point(attr)
		guard += 1


# --- Formulari ---------------------------------------------------------------

func test_screen_starts_hidden_and_resets_on_open() -> void:
	var screen := _make_screen()
	assert_false(screen.visible, "La pantalla ha de començar amagada")
	screen.open()
	assert_true(screen.visible, "En obrir s'ha de veure")
	assert_eq(screen.points_left(), CharacterStats.CREATION_POINTS, "Ha de repartir els punts inicials")
	for attr in Attribute.ALL:
		assert_eq(
			screen.attribute_value(attr),
			CharacterStats.CREATION_BASE,
			"%s ha de començar al valor base" % Attribute.display_name(attr)
		)
	assert_false(screen.can_confirm(), "Sense nom ni punts repartits no es pot confirmar")


func test_add_and_remove_points() -> void:
	var screen := _make_screen()
	screen.open()
	screen.add_point(Attribute.PLOM)
	assert_eq(screen.attribute_value(Attribute.PLOM), CharacterStats.CREATION_BASE + 1)
	assert_eq(screen.points_left(), CharacterStats.CREATION_POINTS - 1, "S'ha de descomptar un punt")
	screen.add_point(Attribute.PLOM, -1)
	assert_eq(screen.attribute_value(Attribute.PLOM), CharacterStats.CREATION_BASE)
	assert_eq(screen.points_left(), CharacterStats.CREATION_POINTS, "S'ha de retornar el punt")
	screen.add_point(Attribute.PLOM, -1)
	assert_eq(screen.attribute_value(Attribute.PLOM), CharacterStats.CREATION_BASE, "No pot baixar del valor base")


func test_attribute_cap_and_point_limit() -> void:
	var screen := _make_screen()
	screen.open()
	for i in range(20):
		screen.add_point(Attribute.VIOLENCIA)
	assert_eq(
		screen.attribute_value(Attribute.VIOLENCIA),
		CharacterStats.CREATION_MAX,
		"No es pot superar el màxim de creació"
	)
	assert_eq(
		screen.points_left(),
		CharacterStats.CREATION_POINTS - (CharacterStats.CREATION_MAX - CharacterStats.CREATION_BASE),
		"Només s'han de gastar els punts que permet el màxim"
	)
	# Gastem la resta i comprovem que no en podem gastar més.
	_spend_all_points(screen)
	assert_eq(screen.points_left(), 0, "No poden quedar punts negatius")
	var before := screen.attribute_value(Attribute.PLOM)
	screen.add_point(Attribute.PLOM)
	assert_eq(screen.attribute_value(Attribute.PLOM), before, "Sense punts no s'assigna res")


func test_reset_attributes_button_restores_base_values() -> void:
	var screen := _make_screen()
	screen.open()
	screen.set_character_name("Vera")
	_spend_all_points(screen)
	assert_eq(screen.points_left(), 0, "Tots els punts s'han d'haver repartit")
	var reset_btn := _find_button(screen, "ReiniciarAtributs")
	assert_true(reset_btn != null, "Hi ha d'haver un botó per reiniciar els atributs")
	if reset_btn == null:
		return
	assert_false(reset_btn.disabled, "El botó de reiniciar atributs ha d'estar actiu")
	reset_btn.pressed.emit()
	assert_eq(screen.points_left(), CharacterStats.CREATION_POINTS,
		"Reiniciar els atributs ha de recuperar tots els punts")
	for attr in Attribute.ALL:
		assert_eq(screen.attribute_value(attr), CharacterStats.CREATION_BASE,
			"%s ha de tornar al valor base" % Attribute.display_name(attr))
	assert_eq(screen._name_edit.text, "Vera", "Reiniciar els atributs no ha d'esborrar el nom")
	assert_true(screen._continue_btn.disabled,
		"Amb punts per repartir no s'ha de poder continuar")


func test_reset_appearance_button_restores_defaults_and_keeps_gender() -> void:
	var screen := _make_screen()
	screen.open()
	screen.set_character_name("Vera")
	screen.set_gender(GameState.GENDER_FEMALE)
	_spend_all_points(screen)
	screen._go_to_appearance_step()
	var panel := screen.appearance_panel()
	var female_styles := CharacterStyleLibrary.allowed_hair_styles(CharacterStyleLibrary.GENDER_FEMALE)
	panel.set_hair_style(female_styles[female_styles.size() - 1])
	panel.set_hair_tone(4)
	panel.set_beard_tone(2)
	panel.set_skin_tone(4)
	panel.set_face_shape(4)
	panel.set_age(CharacterStyleLibrary.AGE_OLD)
	panel.set_scar(CharacterStyleLibrary.SCAR_CHEEK)
	panel.set_face_traits(5)
	panel.set_build(3)
	var changed: Array = []
	panel.appearance_changed.connect(func(look: Dictionary) -> void: changed.append(look))
	var reset_btn := _find_button(screen, "ReiniciarAspecte")
	assert_true(reset_btn != null, "Hi ha d'haver un botó per reiniciar l'aspecte físic")
	if reset_btn == null:
		return
	assert_true(reset_btn.is_visible_in_tree(), "El botó de reiniciar aspecte ha de ser visible")
	reset_btn.pressed.emit()
	var expected := CharacterStyleLibrary.default_appearance(GameState.GENDER_FEMALE)
	var got := panel.appearance()
	for key in expected.keys():
		assert_eq(got[key], expected[key],
			"Reiniciar l'aspecte ha de restaurar %s" % String(key))
	assert_eq(StringName(got["gender"]), GameState.GENDER_FEMALE,
		"Reiniciar l'aspecte no ha de canviar el gènere triat")
	assert_eq(changed.size(), 1, "Reiniciar l'aspecte ha d'emetre appearance_changed una vegada")
	var preview_char := panel.preview().preview_character()
	assert_true(preview_char != null, "El retrat del personatge ha d'existir")
	if preview_char != null:
		assert_eq(preview_char.gender, GameState.GENDER_FEMALE,
			"El retrat ha de conservar el gènere triat")
		assert_eq(preview_char.skin_tone, 0, "El retrat ha de tornar al to de pell per defecte")
		assert_eq(preview_char.age, CharacterStyleLibrary.AGE_ADULT,
			"El retrat ha de tornar a l'edat per defecte")
		assert_eq(preview_char.scar, CharacterStyleLibrary.SCAR_NONE,
			"El retrat ha de treure la cicatriu en reiniciar")


func test_confirm_requires_name_points_and_origin() -> void:
	var screen := _make_screen()
	screen.open()
	screen.set_character_name("Vera")
	assert_false(screen.can_confirm(), "Encara queden punts per repartir")
	_spend_all_points(screen)
	assert_false(screen.can_confirm(), "Encara falta triar un origen")
	screen.set_origin(Origin.MERCHANT)
	assert_true(screen.can_confirm(), "Amb nom, punts i origen s'ha de poder confirmar")
	screen.set_character_name("   ")
	assert_false(screen.can_confirm(), "Un nom en blanc no és vàlid")


func test_talent_and_origin_steps_appear_after_valid_form() -> void:
	var screen := _make_screen()
	screen.open()
	assert_true(screen._form_root.visible, "El primer pas comença visible")
	assert_false(screen._talent_root.visible, "El pas de talent comença amagat")
	assert_false(screen._origin_root.visible, "El pas d'origen comença amagat")
	screen.set_character_name("Vera")
	screen._go_to_talent_step()
	assert_true(screen._form_root.visible, "Sense repartir els punts no es pot avançar")
	_spend_all_points(screen)
	(screen._continue_btn as Button).pressed.emit()
	assert_false(screen._form_root.visible, "En avançar s'amaga el formulari")
	assert_true(screen._appearance_root.visible, "Després del formulari es mostra l'aspecte físic")
	assert_false(screen._talent_root.visible, "El talent encara no es mostra")
	var appearance_continue := _find_button(screen, "ContinuarTalent")
	assert_true(appearance_continue != null, "Hi ha d'haver un botó per passar del aspecte al talent")
	appearance_continue.pressed.emit()
	assert_false(screen._appearance_root.visible, "En avançar s'amaga l'aspecte")
	assert_true(screen._talent_root.visible, "En avançar es mostra la tria de talent")
	assert_false(screen._origin_root.visible, "L'origen encara no es mostra")
	assert_eq(screen._talent_buttons.size(), Talent.BASIC.size(), "Hi ha d'haver una opció per talent bàsic")
	(screen._talent_buttons[Talent.PELL_DURA] as Button).pressed.emit()
	assert_eq(screen.selected_talent(), Talent.PELL_DURA, "El botó del talent l'ha de seleccionar")
	screen.set_talent(&"inventat")
	assert_eq(screen.selected_talent(), &"", "Un talent desconegut neteja la tria")
	(screen._talent_buttons[Talent.PELL_DURA] as Button).pressed.emit()
	var talent_continue := _find_button(screen, "ContinuarOrigen")
	assert_true(talent_continue != null, "Hi ha d'haver un botó per passar a l'origen")
	talent_continue.pressed.emit()
	assert_false(screen._talent_root.visible, "En avançar s'amaga la tria de talent")
	assert_true(screen._origin_root.visible, "Després del talent es mostra la tria d'origen")
	assert_eq(screen._origin_buttons.size(), Origin.ALL.size(), "Hi ha d'haver una opció per origen")
	(screen._origin_buttons[Origin.DIPLOMAT] as Button).pressed.emit()
	assert_eq(screen.selected_origin(), Origin.DIPLOMAT, "El botó de l'origen l'ha de seleccionar")
	var origin_back := _find_button(screen, "TornarAlTalent")
	assert_true(origin_back != null, "Hi ha d'haver un botó per tornar al talent")
	origin_back.pressed.emit()
	assert_true(screen._talent_root.visible, "Es pot tornar al talent")
	assert_false(screen._origin_root.visible)
	var talent_back := _find_button(screen, "TornarAspecte")
	assert_true(talent_back != null, "Hi ha d'haver un botó per tornar a l'aspecte")
	talent_back.pressed.emit()
	assert_true(screen._appearance_root.visible, "Es pot tornar a l'aspecte")
	assert_false(screen._talent_root.visible)
	var appearance_back := _find_button(screen, "TornarAlFormulari")
	assert_true(appearance_back != null, "Hi ha d'haver un botó per tornar al formulari")
	appearance_back.pressed.emit()
	assert_true(screen._form_root.visible, "Es pot tornar al formulari")
	assert_false(screen._appearance_root.visible)
	assert_false(screen._talent_root.visible)
	assert_false(screen._origin_root.visible)


func test_selected_choice_is_marked() -> void:
	var screen := _make_screen()
	screen.open()

	screen.set_gender(GameState.GENDER_FEMALE)
	assert_true(
		(screen._gender_female_btn as Button).text.begins_with("✓ "),
		"El gènere triat s'ha de marcar amb un ✓"
	)
	assert_false(
		(screen._gender_male_btn as Button).text.begins_with("✓ "),
		"El gènere no triat no s'ha de marcar"
	)

	screen.set_talent(Talent.PELL_DURA)
	assert_true(
		(screen._talent_buttons[Talent.PELL_DURA] as Button).text.begins_with("✓ "),
		"El talent triat s'ha de marcar amb un ✓"
	)
	for talent_id in Talent.BASIC:
		if talent_id == Talent.PELL_DURA:
			continue
		assert_false(
			(screen._talent_buttons[talent_id] as Button).text.begins_with("✓ "),
			"Només s'ha de marcar el talent triat"
		)

	screen.set_origin(Origin.SCIENTIST)
	assert_true(
		(screen._origin_buttons[Origin.SCIENTIST] as Button).text.begins_with("✓ "),
		"L'origen triat s'ha de marcar amb un ✓"
	)
	screen.set_origin(&"")
	assert_false(
		(screen._origin_buttons[Origin.SCIENTIST] as Button).text.begins_with("✓ "),
		"En netejar la tria s'ha de treure el ✓"
	)


func test_each_step_divides_content_from_actions() -> void:
	var screen := _make_screen()
	screen.open()
	for step in [screen._form_root, screen._appearance_root, screen._talent_root, screen._origin_root]:
		assert_true(
			_find_node(step, "Divisor") != null,
			"Cada pas ha de separar el contingut dels botons amb un divisor"
		)


func test_confirm_emits_character_data() -> void:
	var screen := _make_screen()
	screen.open()
	var received: Array = []
	screen.character_created.connect(func(data: Dictionary) -> void: received.append(data))
	screen.set_character_name("Vera")
	screen.set_gender(GameState.GENDER_FEMALE)
	screen.set_talent(Talent.PELL_DURA)
	screen.set_origin(Origin.SCIENTIST)
	screen.appearance_panel().set_skin_tone(3)
	screen.appearance_panel().set_hair_style(6)
	screen.appearance_panel().set_hair_tone(0)
	screen.appearance_panel().set_face_shape(3)
	screen.appearance_panel().set_age(CharacterStyleLibrary.AGE_OLD)
	screen.appearance_panel().set_scar(CharacterStyleLibrary.SCAR_CHEEK)
	screen.add_point(Attribute.MEDICINA, 3)
	# Gastem la resta en atributs concrets perquè el resultat sigui determinista.
	screen.add_point(Attribute.AUTORITAT, 4)
	screen.add_point(Attribute.ASTUCIA, 4)
	screen.add_point(Attribute.MERCAT_NEGRE, 4)
	screen.add_point(Attribute.PLOM, 5)
	assert_eq(screen.points_left(), 0, "Tots els punts s'han d'haver repartit")
	screen.confirm()
	assert_eq(received.size(), 1, "S'ha d'emetre el personatge una vegada")
	var data: Dictionary = received[0]
	assert_eq(String(data["name"]), "Vera")
	assert_eq(StringName(data["gender"]), GameState.GENDER_FEMALE)
	assert_eq(StringName(data["talent"]), Talent.PELL_DURA)
	assert_eq(StringName(data["origin"]), Origin.SCIENTIST)
	assert_eq(int(data["attributes"][Attribute.MEDICINA]), CharacterStats.CREATION_BASE + 3)
	assert_eq(int(data["attributes"].size()), Attribute.ALL.size())
	var look: Dictionary = data.get("appearance", {})
	assert_false(look.is_empty(), "S'ha d'incloure l'aspecte triat")
	assert_eq(int(look["skin_tone"]), 3)
	assert_eq(int(look["hair_style"]), 6)
	assert_eq(int(look["hair_tone"]), 0)
	assert_eq(int(look["face_shape"]), 3)
	assert_eq(int(look["age"]), CharacterStyleLibrary.AGE_OLD)
	assert_eq(int(look["scar"]), CharacterStyleLibrary.SCAR_CHEEK)
	assert_eq(int(look["beard_style"]), CharacterStyleLibrary.BEARD_NONE,
		"Una dona no pot emetre barba")


func test_gender_toggle() -> void:
	var screen := _make_screen()
	screen.open()
	screen.set_gender(GameState.GENDER_FEMALE)
	assert_eq(screen._gender, GameState.GENDER_FEMALE)
	screen.set_gender(&"invalid")
	assert_eq(screen._gender, GameState.GENDER_MALE, "Un gènere desconegut cau al valor per defecte")


# --- Cancel·lació (flux des del menú) ------------------------------------------

func test_cancel_is_disabled_by_default() -> void:
	var screen := _make_screen()
	screen.open()
	assert_false(screen.cancellable, "En morir la creació no es pot cancel·lar")
	var cancelled := [false]
	screen.cancelled.connect(func() -> void: cancelled[0] = true)
	screen.cancel()
	assert_true(screen.visible, "Sense cancel·lació permesa la pantalla segueix oberta")
	assert_false(cancelled[0])


func test_cancel_when_cancellable() -> void:
	var screen := _make_screen()
	screen.cancellable = true
	screen.open()
	var cancelled := [false]
	screen.cancelled.connect(func() -> void: cancelled[0] = true)
	screen.cancel()
	assert_false(screen.visible, "En cancel·lar s'ha d'amagar la pantalla")
	assert_true(cancelled[0], "S'ha d'emetre cancelled")


func test_escape_cancels_when_cancellable() -> void:
	var screen := _make_screen()
	screen.cancellable = true
	screen.open()
	var ev := InputEventKey.new()
	ev.pressed = true
	ev.keycode = KEY_ESCAPE
	screen._unhandled_input(ev)
	assert_false(screen.visible, "Esc ha de tancar la creació des del menú")


func test_back_button_visibility_follows_cancellable() -> void:
	var screen := _make_screen()
	var found: Button = _find_button(screen, "Tornar")
	assert_true(found != null, "Hi ha d'haver un botó Tornar")
	assert_false(found.visible, "Amagat quan la creació no és cancel·lable")
	screen.cancellable = true
	assert_true(found.visible, "Visible quan es pot cancel·lar")


func _find_node(node: Node, node_name: String) -> Node:
	for child in node.get_children():
		if child.name == node_name:
			return child
		var found := _find_node(child, node_name)
		if found != null:
			return found
	return null


func _find_button(node: Node, btn_name: String) -> Button:
	for child in node.get_children():
		if child is Button and child.name == btn_name:
			return child
		var found := _find_button(child, btn_name)
		if found != null:
			return found
	return null


# --- Aplicació al GameState ----------------------------------------------------

func test_start_new_character_resets_and_applies() -> void:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs)
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.add_vaines(999)
	gs.stats.set_attribute(Attribute.PLOM, 80)

	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {
		Attribute.MEDICINA: 4,
		Attribute.SUPERVIVENCIA: 5,
	})

	assert_eq(gs.character_name, "Vera")
	assert_eq(gs.character_gender, GameState.GENDER_FEMALE)
	assert_eq(gs.gender_display(), "Dona")
	assert_eq(gs.get_attribute(Attribute.MEDICINA), 4, "S'apliquen els punts repartits")
	assert_eq(gs.get_attribute(Attribute.SUPERVIVENCIA), 5)
	assert_eq(
		gs.get_attribute(Attribute.PLOM),
		CharacterStats.CREATION_BASE,
		"Els atributs sense punts queden al valor base"
	)
	assert_eq(gs.stats.unspent_points, 0)
	assert_eq(gs.stats.talent_points, 1, "Sense talent triat queda el punt inicial")
	assert_true(gs.learned_talents.is_empty(), "Sense talent triat no n'aprèn cap")
	assert_eq(gs.inventory.vaines, 0, "El personatge nou comença sense Vaines")
	assert_eq(gs.inventory.slot_count(), 0, "El personatge nou comença sense inventari")
	assert_eq(gs.health.current_hp(), gs.health.max_hp(), "Comença amb la salut plena")
	assert_eq(gs.health.max_hp(), 100.0 + 5.0, "Supervivència 5 suma 5 PV màxims")
	assert_eq(gs.inventory.max_weight, gs.carry_capacity())


func test_start_new_character_learns_selected_talent() -> void:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs)
	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {
		Attribute.SUPERVIVENCIA: 5,
	}, &"", Talent.PELL_DURA)

	assert_true(gs.has_talent(Talent.PELL_DURA), "El talent triat s'ha d'aprendre")
	assert_eq(gs.stats.talent_points, 0, "El talent de creació consumeix el punt inicial")
	assert_eq(
		gs.health.max_hp(),
		100.0 + 5.0 + Talent.MAX_HP_BONUS,
		"Pell dura ha de sumar els PV màxims"
	)
	assert_eq(gs.health.current_hp(), gs.health.max_hp(), "Comença amb la salut plena")

	# Un identificador desconegut no dona cap talent ni gasta el punt.
	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {}, &"", &"inventat")
	assert_false(gs.has_talent(&"inventat"))
	assert_eq(gs.stats.talent_points, 1, "Un talent invàlid deixa el punt disponible")


func test_start_new_character_defaults_and_sanitizes() -> void:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs)
	gs.start_new_character("   ", &"desconegut", {})
	assert_eq(gs.character_name, GameState.DEFAULT_CHARACTER_NAME, "Un nom buit cau al nom per defecte")
	assert_eq(gs.character_gender, GameState.GENDER_MALE, "Un gènere desconegut cau a Home")
	for attr in Attribute.ALL:
		assert_eq(
			gs.get_attribute(attr),
			CharacterStats.CREATION_BASE,
			"%s ha de començar al valor base" % Attribute.display_name(attr)
		)


func test_start_new_character_applies_origin_bonuses() -> void:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs)
	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {}, Origin.MERCHANT)
	assert_eq(gs.character_origin, Origin.MERCHANT)
	assert_eq(gs.inventory.vaines, 69, "El mercader comença amb 69 Vaines extra")
	assert_eq(gs.get_faction_relation(Faction.CONFEDERACIO_EBRE), 0)

	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {}, Origin.DIPLOMAT)
	assert_eq(gs.character_origin, Origin.DIPLOMAT)
	assert_eq(gs.inventory.vaines, 0, "Els avantatges de l'origen anterior no es conserven")
	assert_eq(
		gs.get_faction_relation(Faction.CONFEDERACIO_EBRE),
		10,
		"El diplomàtic comença amb +10 de relació amb la Confederació"
	)

	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {}, Origin.SLAVER)
	assert_eq(gs.get_faction_relation(Faction.SEGONA_GRAN_HORDA), 10)
	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {}, Origin.SCIENTIST)
	assert_eq(gs.get_faction_relation(Faction.TECNAT_AL_ANDALUS), 10)


func test_start_new_character_sanitizes_unknown_origin() -> void:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs)
	gs.start_new_character("Vera", GameState.GENDER_FEMALE, {}, &"origen_inventat")
	assert_eq(gs.character_origin, &"", "Un origen desconegut no dona avantatges")
	assert_eq(gs.inventory.vaines, 0)
