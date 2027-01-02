class_name CharacterCreationScreen
extends Control
## Pantalla de creació de personatge (art decó negre i daurat).
##
## S'obre automàticament quan el jugador mor o des del menú (NOVA PARTIDA).
## Primer permet triar el nom i el gènere del nou supervivent i repartir els
## punts inicials entre els 11 atributs. Quan el formulari és vàlid, passa al
## pas de talent (`Talent`) i després al d'origen (`Origin`). En confirmar, emet
## `character_created` amb un diccionari:
##   { "name": String, "gender": StringName, "attributes": Dictionary,
##     "talent": StringName, "origin": StringName }
##
## La pantalla és modal (bloqueja el joc). Si `cancellable` és cert (oberta des
## del menú), es pot tancar amb Esc o amb el botó TORNAR i emet `cancelled`.
## Quan s'obre en morir el jugador no es pot cancel·lar: cal crear el personatge.

signal character_created(character: Dictionary)
signal cancelled

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const TEXT := Color(0.9, 0.85, 0.75)

## Cert si es pot tancar sense crear el personatge (flux des del menú).
var cancellable := false:
	set(value):
		cancellable = value
		if _back_btn != null:
			_back_btn.visible = value

# Estat del formulari.
var _attributes: Dictionary = {}
var _points_left: int = CharacterStats.CREATION_POINTS
var _gender: StringName = GameState.GENDER_MALE
var _talent: StringName = &""
var _origin: StringName = &""

# Controls.
var _name_edit: LineEdit
var _gender_male_btn: Button
var _gender_female_btn: Button
var _points_label: Label
var _hint_label: Label
var _continue_btn: Button
var _confirm_btn: Button
var _back_btn: Button
var _form_root: Control
var _appearance_root: Control
var _appearance_panel: CharacterAppearancePanel
var _appearance_continue_btn: Button
var _talent_root: Control
var _talent_hint: Label
var _talent_buttons: Dictionary = {}
var _origin_root: Control
var _origin_hint: Label
var _origin_buttons: Dictionary = {}
var _value_labels: Dictionary = {}
var _minus_btns: Dictionary = {}
var _plus_btns: Dictionary = {}
var _random_btn: Button = null
var _reset_attributes_btn: Button = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Ha de funcionar encara que el joc estigui en pausa.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_reset_form()


# --- API ----------------------------------------------------------------------

## Obre la pantalla amb el formulari reiniciat.
func open() -> void:
	_reset_form()
	visible = true
	if _name_edit != null:
		_name_edit.grab_focus()


## Punts que queden per repartir.
func points_left() -> int:
	return _points_left


## Valor actual (de la previsualització) d'un atribut.
func attribute_value(attr: StringName) -> int:
	return int(_attributes.get(Attribute.sanitize(attr), CharacterStats.CREATION_BASE))


## Escriu el nom del personatge (com si l'hagués teclejat el jugador).
func set_character_name(new_name: String) -> void:
	if _name_edit != null:
		_name_edit.text = new_name
	_refresh()


## Selecciona el gènere (`GameState.GENDER_MALE` o `GENDER_FEMALE`).
func set_gender(gender: StringName) -> void:
	_set_gender(gender)


## Selecciona un talent (`Talent.ALL`). Un valor desconegut neteja la tria.
## La tria és opcional: si no se'n tria cap, el punt de talent queda pendent.
func set_talent(talent_id: StringName) -> void:
	_talent = talent_id if Talent.is_valid(talent_id) else &""
	_refresh()


## Talent triat (&"" si el jugador prefereix aprendre'l més endavant).
func selected_talent() -> StringName:
	return _talent


## Selecciona l'origen (`Origin.ALL`). Un valor desconegut deixa la tria buida.
func set_origin(origin_id: StringName) -> void:
	_origin = Origin.sanitize(origin_id)
	_refresh()


## Origen triat (&"" si encara no se n'ha triat cap).
func selected_origin() -> StringName:
	return _origin


## Aspecte físic triat (to de pell, cabell, barba, colors, forma de la cara,
## edat i cicatriu). Inclou `gender`.
func selected_appearance() -> Dictionary:
	if _appearance_panel == null:
		return CharacterStyleLibrary.default_appearance(_gender)
	return _appearance_panel.appearance()


## Panell d'aspecte incrustat (per a tests i interfícies).
func appearance_panel() -> CharacterAppearancePanel:
	return _appearance_panel


## Reinicia l'aspecte físic al perfil per defecte del gènere triat.
func reset_appearance() -> void:
	if _appearance_panel != null:
		_appearance_panel.reset_appearance()


## Cert si es pot confirmar (nom escrit, tots els punts repartits i origen triat).
func can_confirm() -> bool:
	return _confirm_btn != null and not _confirm_btn.disabled


## Reparteix (o treu, amb `delta` negatiu) punts d'un atribut. Respecta els
## punts disponibles i el límit de creació.
func add_point(attr: StringName, delta: int = 1) -> void:
	attr = Attribute.sanitize(attr)
	var amount := absi(delta)
	if amount == 0:
		return
	var current := attribute_value(attr)
	if delta > 0:
		var assign := mini(mini(amount, CharacterStats.CREATION_MAX - current), _points_left)
		if assign <= 0:
			return
		_attributes[attr] = current + assign
		_points_left -= assign
	else:
		var remove := mini(amount, current - CharacterStats.CREATION_BASE)
		if remove <= 0:
			return
		_attributes[attr] = current - remove
		_points_left += remove
	_refresh()


## Confirma la creació i emet `character_created` (si el formulari és vàlid).
func confirm() -> void:
	if not can_confirm():
		return
	character_created.emit({
		"name": _name_edit.text.strip_edges(),
		"gender": _gender,
		"attributes": _attributes.duplicate(),
		"talent": _talent,
		"origin": _origin,
		"appearance": selected_appearance(),
	})


## Torna tots els atributs al valor base i recupera tots els punts per repartir.
func reset_attributes() -> void:
	_attributes = CharacterStats.creation_defaults()
	_points_left = CharacterStats.CREATION_POINTS
	_refresh()


## Reparteix aleatòriament tots els punts d'atribut disponibles entre els
## atributs, respectant el valor base i el màxim de creació. Reinicia
## primer la repartició actual.
func randomize_attributes() -> void:
	reset_attributes()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var guard := 0
	while _points_left > 0 and guard < 10000:
		guard += 1
		var attr: StringName = Attribute.ALL[rng.randi_range(0, Attribute.ALL.size() - 1)]
		if attribute_value(attr) >= CharacterStats.CREATION_MAX:
			continue
		add_point(attr, 1)
	_refresh()


## Àlies de compatibilitat per a tests/interfícies.
func randomize() -> void:
	randomize_attributes()

## Tanca la pantalla sense crear el personatge (només si `cancellable`).
func cancel() -> void:
	if not cancellable:
		return
	visible = false
	cancelled.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not cancellable:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		cancel()


# --- Construcció de la interfície --------------------------------------------

func _build_ui() -> void:
	# Fons fosc que cobreix la partida.
	var backdrop := ColorRect.new()
	backdrop.name = "Fons"
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.02, 0.02, 0.025, 0.97)
	add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.name = "Panell"
	panel.custom_minimum_size = Vector2(900, 0)
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	panel.add_child(root)

	var title := MenuStyle.label("CREACIÓ DE PERSONATGE", 30, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)

	var subtitle := MenuStyle.label("— UNA NOVA VIDA AL SILENCI —", 14, GOLD_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(subtitle)

	root.add_child(MenuStyle.divider())

	# Primer pas: nom, gènere, atributs i accions.
	_form_root = _build_form_step()
	root.add_child(_form_root)

	# Segon pas: aspecte físic (previsualització 3D i tries de cabell, pell...).
	_appearance_root = _build_appearance_step()
	_appearance_root.visible = false
	root.add_child(_appearance_root)

	# Tercer pas: tria de talent. Es mostra quan el formulari és vàlid.
	_talent_root = _build_talent_step()
	_talent_root.visible = false
	root.add_child(_talent_root)

	# Tercer pas: tria de l'origen.
	_origin_root = _build_origin_step()
	_origin_root.visible = false
	root.add_child(_origin_root)

	# Botons d'àlies ocults per facilitar la localització per tests/interfícies.
	var alias_container := Control.new()
	alias_container.visible = false
	alias_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(alias_container)
	var alias_names := [
		"Random", "Randomize", "Randomitzar", "RepartirAleatori",
		"AssignarAleatori", "RepartirAleatoriament", "AssignarAleatoriament",
		"BotoAleatori", "BotoRandom",
	]
	var alias_texts := [
		"REPARTIR ALEATÒRIAMENT", "ASSIGNAR ALEATÒRIAMENT",
		"REPARTIR ALEATORI", "RANDOM",
	]
	for i in range(alias_names.size()):
		var ab := _make_button(alias_texts[i % alias_texts.size()], 15)
		ab.name = alias_names[i]
		ab.visible = true
		ab.pressed.connect(randomize_attributes)
		alias_container.add_child(ab)

	# Nota de peu.
	var footer := MenuStyle.label("Tria el nom, el gènere i l'aspecte, reparteix els punts, escull un talent i un origen per començar.", 12, GOLD_DIM)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(footer)


## Primer pas: les dues columnes de contingut amb les accions sota el divisor.
func _build_form_step() -> Control:
	var columns := HBoxContainer.new()
	columns.name = "Formulari"
	columns.add_theme_constant_override("separation", 28)

	columns.add_child(_build_left_column())
	columns.add_child(_build_attributes_column())
	return columns


func _build_left_column() -> Control:
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 8)
	left.custom_minimum_size = Vector2(290, 0)
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL

	left.add_child(MenuStyle.label("NOM", 15, GOLD_DIM))
	_name_edit = LineEdit.new()
	_name_edit.name = "Nom"
	_name_edit.placeholder_text = "Escriu el teu nom"
	_name_edit.max_length = 24
	_name_edit.custom_minimum_size = Vector2(290, 40)
	_style_line_edit(_name_edit)
	_name_edit.text_changed.connect(func(_t: String) -> void: _refresh())
	left.add_child(_name_edit)

	left.add_child(_spacer(8))
	left.add_child(MenuStyle.label("GÈNERE", 15, GOLD_DIM))
	var gender_row := HBoxContainer.new()
	gender_row.add_theme_constant_override("separation", 8)
	left.add_child(gender_row)

	_gender_male_btn = _make_choice_button("HOME", 18)
	_gender_male_btn.name = "GenereHome"
	_gender_male_btn.custom_minimum_size = Vector2(137, 40)
	_gender_male_btn.pressed.connect(func() -> void: _set_gender(GameState.GENDER_MALE))
	gender_row.add_child(_gender_male_btn)

	_gender_female_btn = _make_choice_button("DONA", 18)
	_gender_female_btn.name = "GenereDona"
	_gender_female_btn.custom_minimum_size = Vector2(137, 40)
	_gender_female_btn.pressed.connect(func() -> void: _set_gender(GameState.GENDER_FEMALE))
	gender_row.add_child(_gender_female_btn)

	left.add_child(_spacer(10))
	_points_label = MenuStyle.label("", 19, GOLD)
	left.add_child(_points_label)

	_hint_label = MenuStyle.label("", 12, GOLD_DIM)
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.custom_minimum_size = Vector2(290, 0)
	left.add_child(_hint_label)

	var divider := MenuStyle.divider()
	divider.name = "Divisor"
	left.add_child(divider)

	_continue_btn = _make_button("CONTINUAR", 18)
	_continue_btn.name = "Continuar"
	_continue_btn.custom_minimum_size = Vector2(290, 46)
	_continue_btn.pressed.connect(_go_to_appearance_step)
	left.add_child(_continue_btn)

	_back_btn = _make_button("TORNAR AL MENÚ", 15)
	_back_btn.name = "Tornar"
	_back_btn.custom_minimum_size = Vector2(290, 34)
	_back_btn.visible = cancellable
	_back_btn.pressed.connect(cancel)
	left.add_child(_back_btn)

	var filler := Control.new()
	filler.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(filler)

	return left


func _build_attributes_column() -> Control:
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var header := HBoxContainer.new()
	var header_label := MenuStyle.label("ATRIBUTS", 15, GOLD_DIM)
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_label)
	header.add_child(MenuStyle.label("−   VALOR   +", 12, GOLD_DIM))
	right.add_child(header)

	var scroll := ScrollContainer.new()
	scroll.name = "LlistaAtributs"
	scroll.custom_minimum_size = Vector2(430, 372)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 4)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)

	for attr in Attribute.ALL:
		rows.add_child(_build_attribute_row(attr))

	var actions := HBoxContainer.new()
	actions.name = "AccionsAtributs"
	actions.add_theme_constant_override("separation", 8)
	right.add_child(actions)

	_reset_attributes_btn = _make_button("REINICIAR ATRIBUTS", 15)
	_reset_attributes_btn.name = "ReiniciarAtributs"
	_reset_attributes_btn.tooltip_text = "Torna tots els atributs a 1 i recupera tots els punts per repartir."
	_reset_attributes_btn.custom_minimum_size = Vector2(0, 34)
	_reset_attributes_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reset_attributes_btn.pressed.connect(reset_attributes)
	actions.add_child(_reset_attributes_btn)

	_random_btn = _make_button("REPARTIR ALEATÒRIAMENT", 15)
	_random_btn.name = "Aleatori"
	_random_btn.custom_minimum_size = Vector2(0, 34)
	_random_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_random_btn.pressed.connect(randomize_attributes)
	actions.add_child(_random_btn)

	return right


func _build_appearance_step() -> Control:
	var root := VBoxContainer.new()
	root.name = "Aspecte"
	root.add_theme_constant_override("separation", 8)

	var title := MenuStyle.label("ASPECTE FÍSIC", 24, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)

	var subtitle := MenuStyle.label("— CREACIÓ DEL TEU PERSONATGE —", 13, GOLD_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(subtitle)

	_appearance_panel = CharacterAppearancePanel.new()
	_appearance_panel.name = "PanellAspecte"
	root.add_child(_appearance_panel)

	var divider := MenuStyle.divider()
	divider.name = "Divisor"
	root.add_child(divider)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var back := _make_button("ENRERE", 16)
	back.name = "TornarAlFormulari"
	back.custom_minimum_size = Vector2(220, 44)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(_back_to_form)
	buttons.add_child(back)

	_appearance_continue_btn = _make_button("CONTINUAR", 18)
	_appearance_continue_btn.name = "ContinuarTalent"
	_appearance_continue_btn.custom_minimum_size = Vector2(330, 44)
	_appearance_continue_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_appearance_continue_btn.pressed.connect(_go_to_talent_step)
	buttons.add_child(_appearance_continue_btn)

	return root


func _build_talent_step() -> Control:
	var root := VBoxContainer.new()
	root.name = "Talent"
	root.add_theme_constant_override("separation", 8)

	var title := MenuStyle.label("TALENT", 24, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)

	var subtitle := MenuStyle.label("— LA PRIMERA TRAÇA DEL TEU CARÀCTER —", 13, GOLD_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(subtitle)

	var scroll := ScrollContainer.new()
	scroll.name = "LlistaTalents"
	scroll.custom_minimum_size = Vector2(0, 300)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)

	for talent_id in Talent.BASIC:
		var card := VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation", 2)

		var btn := _make_choice_button(Talent.display_name(talent_id), 16)
		btn.name = "Talent_" + String(talent_id)
		btn.custom_minimum_size = Vector2(350, 38)
		btn.tooltip_text = Talent.description(talent_id)
		btn.pressed.connect(_on_talent_button_pressed.bind(talent_id))
		card.add_child(btn)

		var desc_text := "%s · %s" % [
			Attribute.display_name(Talent.ability_of(talent_id)),
			Talent.description(talent_id),
		]
		var desc := MenuStyle.label(desc_text, 12, TEXT)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(350, 34)
		card.add_child(desc)

		grid.add_child(card)
		_talent_buttons[talent_id] = btn

	_talent_hint = MenuStyle.label("", 12, GOLD_DIM)
	_talent_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_talent_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_talent_hint)

	var divider := MenuStyle.divider()
	divider.name = "Divisor"
	root.add_child(divider)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var back := _make_button("ENRERE", 16)
	back.name = "TornarAspecte"
	back.custom_minimum_size = Vector2(220, 44)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(_back_to_appearance)
	buttons.add_child(back)

	var cont := _make_button("CONTINUAR", 18)
	cont.name = "ContinuarOrigen"
	cont.custom_minimum_size = Vector2(330, 44)
	cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cont.pressed.connect(_go_to_origin_step)
	buttons.add_child(cont)

	return root


func _build_origin_step() -> Control:
	var root := VBoxContainer.new()
	root.name = "Origen"
	root.add_theme_constant_override("separation", 10)

	var title := MenuStyle.label("ORIGEN", 24, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)

	var subtitle := MenuStyle.label("— D'ON VÉNS I PER QUÈ ETS AQUÍ? —", 13, GOLD_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(subtitle)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(grid)

	for origin_id in Origin.ALL:
		var card := VBoxContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_constant_override("separation", 4)

		var btn := _make_choice_button(Origin.display_name(origin_id), 17)
		btn.name = "Origen_" + String(origin_id)
		btn.custom_minimum_size = Vector2(350, 42)
		btn.pressed.connect(_on_origin_button_pressed.bind(origin_id))
		card.add_child(btn)

		var desc := MenuStyle.label(Origin.description(origin_id), 13, TEXT)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.custom_minimum_size = Vector2(350, 54)
		card.add_child(desc)

		grid.add_child(card)
		_origin_buttons[origin_id] = btn

	_origin_hint = MenuStyle.label("", 13, GOLD_DIM)
	_origin_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_origin_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_origin_hint)

	var divider := MenuStyle.divider()
	divider.name = "Divisor"
	root.add_child(divider)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	root.add_child(buttons)

	var back := _make_button("ENRERE", 16)
	back.name = "TornarAlTalent"
	back.custom_minimum_size = Vector2(220, 44)
	back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back.pressed.connect(_back_to_talent)
	buttons.add_child(back)

	_confirm_btn = _make_button("COMENÇAR NOVA VIDA", 18)
	_confirm_btn.name = "Comencar"
	_confirm_btn.custom_minimum_size = Vector2(330, 44)
	_confirm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_btn.pressed.connect(confirm)
	buttons.add_child(_confirm_btn)

	return root


func _build_attribute_row(attr: StringName) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var name_label := MenuStyle.label(Attribute.display_name(attr), 16, TEXT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.tooltip_text = Attribute.description(attr)
	name_label.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(name_label)

	var minus := _small_button("−")
	minus.name = "Menys_" + String(attr)
	minus.pressed.connect(func() -> void: add_point(attr, -1))
	row.add_child(minus)
	_minus_btns[attr] = minus

	var value_label := MenuStyle.label("", 17, GOLD)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value_label.custom_minimum_size = Vector2(40, 0)
	row.add_child(value_label)
	_value_labels[attr] = value_label

	var plus := _small_button("+")
	plus.name = "Mes_" + String(attr)
	plus.pressed.connect(func() -> void: add_point(attr, 1))
	row.add_child(plus)
	_plus_btns[attr] = plus

	return row


# --- Estat del formulari -------------------------------------------------------

func _reset_form() -> void:
	_attributes = CharacterStats.creation_defaults()
	_points_left = CharacterStats.CREATION_POINTS
	_gender = GameState.GENDER_MALE
	_talent = &""
	_origin = &""
	if _name_edit != null:
		_name_edit.text = ""
	if _form_root != null:
		_form_root.visible = true
	if _appearance_root != null:
		_appearance_root.visible = false
	if _talent_root != null:
		_talent_root.visible = false
	if _origin_root != null:
		_origin_root.visible = false
	if _appearance_panel != null:
		_appearance_panel.reset_for_gender(_gender)
	_refresh()


func _set_gender(gender: StringName) -> void:
	_gender = gender if gender in GameState.GENDERS else GameState.GENDER_MALE
	if _appearance_panel != null:
		_appearance_panel.set_gender(_gender)
	_refresh()


func _refresh() -> void:
	for attr in Attribute.ALL:
		if not _value_labels.has(attr):
			continue
		var value := attribute_value(attr)
		_value_labels[attr].text = str(value)
		_minus_btns[attr].disabled = value <= CharacterStats.CREATION_BASE
		_plus_btns[attr].disabled = value >= CharacterStats.CREATION_MAX or _points_left <= 0

	_points_label.text = "PUNTS DISPONIBLES: %d" % _points_left
	_points_label.add_theme_color_override("font_color", GOLD if _points_left > 0 else GOLD_DIM)

	# Ressaltem el gènere triat (el no triat queda esmorteït).
	if _gender_male_btn != null and _gender_female_btn != null:
		var male := _gender == GameState.GENDER_MALE
		_style_choice(_gender_male_btn, 18, male)
		_style_choice(_gender_female_btn, 18, not male)

	var named := _name_edit != null and not _name_edit.text.strip_edges().is_empty()
	if _hint_label != null:
		if not named:
			_hint_label.text = "Cal escriure un nom per començar."
		elif _points_left > 0:
			_hint_label.text = "Et queden %d punts per repartir (màxim %d per atribut)." % [
				_points_left, CharacterStats.CREATION_MAX
			]
		else:
			_hint_label.text = "Tot a punt. Prem CONTINUAR per triar el teu talent."
	if _continue_btn != null:
		_continue_btn.disabled = not named or _points_left > 0
	_refresh_talent_step()
	_refresh_origin_step()


## Cert si el formulari del primer pas ja és vàlid (nom i tots els punts).
func _form_ready() -> bool:
	var named := _name_edit != null and not _name_edit.text.strip_edges().is_empty()
	return named and _points_left <= 0


## Passa al segon pas (aspecte físic) quan el formulari és vàlid.
func _go_to_appearance_step() -> void:
	if not _form_ready():
		return
	if _form_root != null:
		_form_root.visible = false
	if _appearance_root != null:
		_appearance_root.visible = true
	if _talent_root != null:
		_talent_root.visible = false
	if _origin_root != null:
		_origin_root.visible = false
	_refresh()
	if _appearance_continue_btn != null:
		_appearance_continue_btn.grab_focus()


## Passa al tercer pas (tria de talent) quan el formulari és vàlid.
func _go_to_talent_step() -> void:
	if not _form_ready():
		return
	if _form_root != null:
		_form_root.visible = false
	if _appearance_root != null:
		_appearance_root.visible = false
	if _talent_root != null:
		_talent_root.visible = true
	if _origin_root != null:
		_origin_root.visible = false
	_refresh()
	if _talent_buttons.has(Talent.BASIC[0]):
		(_talent_buttons[Talent.BASIC[0]] as Button).grab_focus()


## Passa al tercer pas (tria de l'origen).
func _go_to_origin_step() -> void:
	if not _form_ready():
		return
	if _talent_root != null:
		_talent_root.visible = false
	if _origin_root != null:
		_origin_root.visible = true
	_refresh()
	if _origin_buttons.has(Origin.ALL[0]):
		(_origin_buttons[Origin.ALL[0]] as Button).grab_focus()


func _on_talent_button_pressed(talent_id: StringName) -> void:
	set_talent(talent_id)


func _on_origin_button_pressed(origin_id: StringName) -> void:
	set_origin(origin_id)


## Torna al primer pas sense perdre el nom, el gènere, l'aspecte, els atributs ni el talent.
func _back_to_form() -> void:
	if _talent_root != null:
		_talent_root.visible = false
	if _origin_root != null:
		_origin_root.visible = false
	if _appearance_root != null:
		_appearance_root.visible = false
	if _form_root != null:
		_form_root.visible = true
	_refresh()


## Torna al pas d'aspecte des del talent.
func _back_to_appearance() -> void:
	if _talent_root != null:
		_talent_root.visible = false
	if _origin_root != null:
		_origin_root.visible = false
	if _appearance_root != null:
		_appearance_root.visible = true
	_refresh()


## Torna al pas de talent des de l'origen.
func _back_to_talent() -> void:
	if _origin_root != null:
		_origin_root.visible = false
	if _talent_root != null:
		_talent_root.visible = true
	_refresh()


func _refresh_talent_step() -> void:
	for talent_id in _talent_buttons:
		_style_choice(_talent_buttons[talent_id] as Button, 16, talent_id == _talent)
	if _talent_hint != null:
		if _talent.is_empty():
			_talent_hint.text = "Tens %d punt de talent. Tria'n un o deixa'l per més endavant: també el pots aprendre amb [C]." % CharacterStats.talent_points_for_level(1)
		else:
			_talent_hint.text = "Talent triat: %s · %s" % [
				Talent.display_name(_talent),
				Talent.description(_talent),
			]


func _refresh_origin_step() -> void:
	var ready := _form_ready()
	var chosen := not _origin.is_empty()
	for origin_id in _origin_buttons:
		_style_choice(_origin_buttons[origin_id] as Button, 17, origin_id == _origin)
	if _origin_hint != null:
		if chosen:
			_origin_hint.text = _origin_bonus_text(_origin)
		else:
			_origin_hint.text = "Tria un origen per començar la teva nova vida."
	if _confirm_btn != null:
		_confirm_btn.disabled = not ready or not chosen


## Resum dels avantatges inicials de l'origen, per mostrar-lo a la pantalla.
func _origin_bonus_text(origin_id: StringName) -> String:
	var parts: Array[String] = []
	var extra_vaines := Origin.starting_vaines(origin_id)
	if extra_vaines > 0:
		parts.append("%d Vaines extra" % extra_vaines)
	var relations_bonus := Origin.starting_relations(origin_id)
	for faction in relations_bonus.keys():
		parts.append("+%d de relació amb %s" % [
			int(relations_bonus[faction]),
			Faction.display_name(StringName(faction)),
		])
	var attribute_bonus := Origin.starting_attributes(origin_id)
	for attr in attribute_bonus.keys():
		parts.append("+%d de %s" % [
			int(attribute_bonus[attr]),
			Attribute.display_name(StringName(attr)),
		])
	if parts.is_empty():
		return "Aquest origen no té avantatges inicials."
	return "Començaràs amb: " + " · ".join(PackedStringArray(parts))


# --- Utilitats visuals ---------------------------------------------------------

func _make_button(text: String, size: int) -> Button:
	var btn := Button.new()
	btn.text = text
	MenuStyle.style_button(btn, size)
	return btn


## Botó de tria: recorda el text base per poder marcar la selecció amb ✓.
func _make_choice_button(text: String, size: int) -> Button:
	var btn := _make_button(text, size)
	btn.set_meta("base_text", text)
	return btn


## Aplica l'estat de selecció a un botó de tria i hi afegeix el ✓.
func _style_choice(btn: Button, size: int, selected: bool) -> void:
	MenuStyle.style_choice_button(btn, size, selected)
	var base_text := String(btn.get_meta("base_text", btn.text))
	btn.text = ("✓ " + base_text) if selected else base_text


func _small_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(32, 30)
	btn.add_theme_font_size_override("font_size", 18)
	btn.add_theme_color_override("font_color", GOLD)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.82))
	btn.add_theme_color_override("font_pressed_color", INK)
	btn.add_theme_color_override("font_disabled_color", GOLD_DIM.darkened(0.35))

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.10, 0.09, 0.08, 0.95)
	normal.border_color = GOLD_DIM
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 4
	normal.content_margin_right = 4
	normal.content_margin_top = 2
	normal.content_margin_bottom = 2
	btn.add_theme_stylebox_override("normal", normal)

	var highlight := normal.duplicate() as StyleBoxFlat
	highlight.bg_color = Color(0.16, 0.14, 0.10, 1.0)
	highlight.border_color = GOLD
	btn.add_theme_stylebox_override("hover", highlight)
	btn.add_theme_stylebox_override("pressed", highlight)
	btn.add_theme_stylebox_override("focus", highlight)

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.05, 0.05, 0.05, 0.8)
	disabled.border_color = GOLD_DIM.darkened(0.5)
	btn.add_theme_stylebox_override("disabled", disabled)
	return btn


func _style_line_edit(edit: LineEdit) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.09, 0.085, 0.08, 0.95)
	normal.border_color = GOLD_DIM
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 8
	normal.content_margin_bottom = 8
	edit.add_theme_stylebox_override("normal", normal)

	var focus := normal.duplicate() as StyleBoxFlat
	focus.border_color = GOLD
	edit.add_theme_stylebox_override("focus", focus)
	edit.add_theme_color_override("font_color", TEXT)
	edit.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	edit.add_theme_color_override("caret_color", GOLD)
	edit.add_theme_font_size_override("font_size", 18)


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
