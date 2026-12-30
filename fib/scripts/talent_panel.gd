class_name TalentPanel
extends VBoxContainer
## Pestanya dedicada als talents dins de la pantalla del personatge (tecla C).
##
## Mostra tots els talents de `Talent.ALL` agrupats per l'habilitat (atribut) a
## la qual fan referència, amb el valor actual de cada habilitat. Cada habilitat
## té el seu bloc perquè s'hi puguin anar afegint talents (la idea és d'uns 5
## per habilitat) sense canviar la interfície.
##
## Aquesta peça només pinta i emet `learn_requested`; qui gasta els punts i
## aplica l'aprenentatge és `CharacterScreen` a través de `GameState`.

signal learn_requested(talent_id: StringName)
signal respec_requested()

const TEXT_SOFT := Color(0.9, 0.85, 0.75)

## Grups d'habilitats, en l'ordre de les columnes de la pestanya.
const GROUPS := [
	["PERÍCIA", Attribute.SKILL_ATTRIBUTES],
	["COMBAT", Attribute.COMBAT_ATTRIBUTES],
	["SOCIAL", Attribute.SOCIAL_ATTRIBUTES],
]

## Botons i etiquetes per id de talent (els tests i `CharacterScreen` els consulten).
var talent_buttons: Dictionary = {}
var respec_button: Button
var talent_name_labels: Dictionary = {}
var talent_status_labels: Dictionary = {}
## Bloc (PanelContainer) de cada habilitat, per id d'atribut.
var ability_blocks: Dictionary = {}
## Etiqueta amb el valor actual de cada habilitat.
var ability_value_labels: Dictionary = {}


func _init() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 8)
	_build_ui()


## Text d'ajuda complet d'un talent (descripció, habilitat, mínim i cost).
static func talent_tooltip(talent_id: StringName) -> String:
	var ability := Talent.ability_of(talent_id)
	var min_value := Talent.min_ability(talent_id)
	return "%s\n\nHabilitat: %s (mínim %d)\nCost: %d punt%s" % [
		Talent.description(talent_id),
		Attribute.display_name(ability),
		min_value,
		Talent.cost(talent_id),
		"" if Talent.cost(talent_id) == 1 else "s",
	]


## Refresca valors d'habilitat i estats dels botons a partir de `GameState`.
func refresh(stats: CharacterStats = null) -> void:
	if stats == null:
		stats = GameState.stats
	if stats == null:
		return
	for ability in Attribute.ALL:
		if not ability_value_labels.has(ability):
			continue
		var value_label: Label = ability_value_labels[ability]
		var value := stats.get_attribute(ability)
		value_label.text = str(value)
		value_label.add_theme_color_override(
			"font_color", MenuStyle.GOLD if value > 0 else MenuStyle.GOLD_DIM
		)
	respec_button.text = "REPARTIR DE NOU · ⟡ %d" % GameState.respec_cost()
	respec_button.disabled = not GameState.can_respec_talents()
	for talent_id in Talent.ALL:
		if not talent_buttons.has(talent_id):
			continue
		var learned := GameState.has_talent(talent_id)
		var talent_btn: Button = talent_buttons[talent_id]
		talent_btn.disabled = not GameState.can_learn_talent(talent_id)
		talent_btn.text = "APRÈS" if learned else "APRENDRE"
		var name_label: Label = talent_name_labels[talent_id]
		name_label.add_theme_color_override("font_color", MenuStyle.GOLD if learned else TEXT_SOFT)
		var status_label: Label = talent_status_labels[talent_id]
		status_label.add_theme_color_override(
			"font_color", MenuStyle.GOLD if learned else MenuStyle.GOLD_DIM
		)


# --- Construcció de la interfície -------------------------------------------

func _build_ui() -> void:
	var hint := MenuStyle.label(
		"Els talents estan agrupats per l'habilitat a la qual pertanyen. Cada talent té un mínim d'habilitat i un cost en punts; els punts s'obtenen en els nivells primers (1, 2, 3, 5, 7, 11...).",
		11,
		MenuStyle.GOLD_DIM
	)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(hint)
	respec_button = Button.new()
	respec_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	respec_button.tooltip_text = "Desaprèn tots els talents i en recupera els punts. No es pot fer en ple combat."
	MenuStyle.style_compact_button(respec_button, 11)
	respec_button.pressed.connect(func() -> void: respec_requested.emit())
	add_child(respec_button)

	var scroll := ScrollContainer.new()
	scroll.name = "LlistaTalentsPerHabilitat"
	scroll.custom_minimum_size = Vector2(0, 400)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var columns := HBoxContainer.new()
	columns.name = "ColumnesHabilitats"
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 14)
	scroll.add_child(columns)
	for group in GROUPS:
		columns.add_child(_build_group_column(group))


func _build_group_column(group: Array) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	col.add_child(MenuStyle.label(String(group[0]), 12, MenuStyle.GOLD_DIM))
	for attr in group[1] as Array:
		col.add_child(_build_ability_block(attr as StringName))
	return col


func _build_ability_block(ability: StringName) -> PanelContainer:
	var block := PanelContainer.new()
	block.name = "Habilitat_" + String(ability)
	block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	block.tooltip_text = Attribute.description(ability)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.075, 0.065, 0.85)
	style.border_color = MenuStyle.GOLD_DIM.darkened(0.35)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	block.add_theme_stylebox_override("panel", style)

	var content := VBoxContainer.new()
	content.name = "Contingut"
	content.add_theme_constant_override("separation", 3)
	block.add_child(content)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	var name_label := MenuStyle.label(Attribute.display_name(ability), 14, MenuStyle.GOLD)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.tooltip_text = Attribute.description(ability)
	head.add_child(name_label)
	var value_label := MenuStyle.label("0", 14, MenuStyle.GOLD_DIM)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.tooltip_text = "Valor actual de l'habilitat"
	head.add_child(value_label)
	content.add_child(head)
	ability_value_labels[ability] = value_label

	var talents := Talent.for_ability(ability)
	if talents.is_empty():
		content.add_child(MenuStyle.label("Cap talent disponible.", 11, MenuStyle.GOLD_DIM))
	for talent_id in talents:
		content.add_child(_build_talent_row(talent_id))

	ability_blocks[ability] = block
	return block


func _build_talent_row(talent_id: StringName) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Talent_" + String(talent_id)
	row.add_theme_constant_override("separation", 6)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	var min_value := Talent.min_ability(talent_id)
	var title := Talent.display_name(talent_id)
	if min_value > 0:
		title += " (mín. %d)" % min_value
	var name_label := MenuStyle.label(title, 13, TEXT_SOFT)
	name_label.tooltip_text = talent_tooltip(talent_id)
	info.add_child(name_label)
	var status_label := MenuStyle.label(Talent.description(talent_id), 10, MenuStyle.GOLD_DIM)
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.tooltip_text = talent_tooltip(talent_id)
	info.add_child(status_label)
	row.add_child(info)

	var btn := Button.new()
	btn.text = "APRENDRE"
	btn.custom_minimum_size = Vector2(82, 24)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.tooltip_text = talent_tooltip(talent_id)
	MenuStyle.style_compact_button(btn, 11)
	btn.pressed.connect(_on_talent_pressed.bind(talent_id))
	row.add_child(btn)

	talent_buttons[talent_id] = btn
	talent_name_labels[talent_id] = name_label
	talent_status_labels[talent_id] = status_label
	return row


func _on_talent_pressed(talent_id: StringName) -> void:
	learn_requested.emit(talent_id)
