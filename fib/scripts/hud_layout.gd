class_name HudLayout
extends RefCounted
## Construeix els blocs del HUD i els deixa a les variables de `hud.gd`, que és
## qui els actualitza. Quan es veu cada bloc ho decideix `HudVisibility`.
##
## A dalt a l'esquerra, la missió; a dalt a la dreta, les Vaines i el pes; a baix
## a l'esquerra, la vida; a baix al mig, el nivell; a baix a la dreta, l'arma i,
## a sobre, l'hora i els estats passatgers.

const MARGIN := 48.0
const TRACKER_WIDTH := 460.0
const BAR_WIDTH := 300.0
const SIDE_WIDTH := 340.0
const LIFE_COLOR := Color(0.91, 0.84, 0.68)
const SOFT := Color(0.9, 0.85, 0.75, 0.82)
## Bales que queden (en part del carregador) perquè el comptador no s'amagui.
const LOW_AMMO := 0.34
const LOW_LIFE := 0.5
const HotbarBarScript := preload("res://scripts/hotbar_bar.gd")


static func build(hud: CanvasLayer) -> void:
	_build_life(hud)
	_build_level(hud)
	_build_hotbar(hud)
	_build_tracker(hud)
	_build_money(hud)
	_build_weapon(hud)
	_build_status(hud)
	_build_center(hud)
	_build_help(hud)
	_build_subtitle(hud)
	_build_visibility(hud)


## Columna ancorada a un racó: `corner` és (0|0,5|1, 0|1) i `grow` diu cap on creix.
static func _column(hud: CanvasLayer, corner: Vector2, offset: Vector2, width: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	box.anchor_left = corner.x
	box.anchor_right = corner.x
	box.anchor_top = corner.y
	box.anchor_bottom = corner.y
	box.custom_minimum_size = Vector2(width, 0)
	box.offset_left = offset.x - width * corner.x
	box.offset_right = box.offset_left + width
	box.offset_top = offset.y
	box.offset_bottom = offset.y
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN if corner.y > 0.5 else Control.GROW_DIRECTION_END
	hud.add_child(box)
	return box


static func _text(parent: Node, size: int, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var label := MenuStyle.label("", size, color)
	label.horizontal_alignment = align
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", MenuStyle.STRONG_FONT)
	label.add_theme_color_override("font_outline_color", Color(MenuStyle.INK, 0.72))
	label.add_theme_constant_override("outline_size", 5)
	parent.add_child(label)
	return label


static func _build_life(hud: CanvasLayer) -> void:
	var box := _column(hud, Vector2(0, 1), Vector2(MARGIN, -MARGIN), BAR_WIDTH)
	hud._life_box = box
	hud._hp_label = _text(box, 26, LIFE_COLOR)
	hud._hp_bar = MenuStyle.bar(Vector2(BAR_WIDTH, 9), LIFE_COLOR)
	box.add_child(hud._hp_bar)
	box.add_child(StaminaBar.new())


static func _build_level(hud: CanvasLayer) -> void:
	var center := HORIZONTAL_ALIGNMENT_CENTER
	var box := _column(hud, Vector2(0.5, 1), Vector2(0, -MARGIN), 360.0)
	hud._xp_box = box
	hud._points_label = _text(box, 18, MenuStyle.GOLD, center)
	hud._level_label = _text(box, 18, MenuStyle.TEXT, center)
	hud._xp_bar = MenuStyle.bar(Vector2(360, 5), MenuStyle.GOLD)
	box.add_child(hud._xp_bar)
	box.visible = not GameState.first_mission


## Barra de les ranures ràpides 1-9, just a sobre del nivell.
static func _build_hotbar(hud: CanvasLayer) -> void:
	var box := _column(hud, Vector2(0.5, 1), Vector2(0, -104), 380.0)
	box.name = "RanuresRapides"
	hud._hotbar_box = box
	hud._hotbar_bar = HotbarBarScript.new()
	box.add_child(hud._hotbar_bar)


## Missió activa: el rumb a dalt, sempre a la vista; a sota, els passos.
static func _build_tracker(hud: CanvasLayer) -> void:
	var box := _column(hud, Vector2.ZERO, Vector2(MARGIN, MARGIN - 8.0), TRACKER_WIDTH)
	box.name = "TrackerMissio"
	box.add_theme_constant_override("separation", 5)
	hud._quest_box = box
	hud._waypoint_label = _text(box, 19, MenuStyle.GOLD)
	hud._quest_label = _text(box, 17, SOFT)
	hud._deadline_label = _text(box, 16, SOFT)
	hud._pinned_label = _text(box, 16, SOFT)
	hud._pinned_label.visible = false
	for label: Label in [hud._waypoint_label, hud._quest_label, hud._deadline_label, hud._pinned_label]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


static func _build_money(hud: CanvasLayer) -> void:
	var right := HORIZONTAL_ALIGNMENT_RIGHT
	var box := _column(hud, Vector2(1, 0), Vector2(-MARGIN, MARGIN - 8.0), 260.0)
	hud._money_box = box
	hud._vaines_label = _text(box, 22, MenuStyle.GOLD, right)
	hud._weight_label = _text(box, 16, SOFT, right)
	box.visible = not GameState.first_mission


static func _build_weapon(hud: CanvasLayer) -> void:
	var right := HORIZONTAL_ALIGNMENT_RIGHT
	var box := _column(hud, Vector2.ONE, Vector2(-MARGIN, -MARGIN), SIDE_WIDTH)
	hud._equip_box = box
	hud._ammo_label = _text(box, 34, LIFE_COLOR, right)
	hud._ammo_label.visible = false
	hud._equip_label = _text(box, 17, SOFT, right)
	hud._protection_label = _text(box, 15, SOFT, right)
	hud._protection_label.visible = false
	box.visible = not GameState.first_mission


## Hora, llanterna i efecte de la Tiza, a sobre de l'arma.
static func _build_status(hud: CanvasLayer) -> void:
	var right := HORIZONTAL_ALIGNMENT_RIGHT
	var box := _column(hud, Vector2.ONE, Vector2(-MARGIN, -MARGIN - 128.0), SIDE_WIDTH)
	hud._tiza_label = _text(box, 17, MenuStyle.GOLD, right)
	hud._tiza_label.visible = false
	hud._flashlight_label = _text(box, 16, SOFT, right)
	hud._flashlight_label.text = "◉ LLANTERNA"
	hud._flashlight_label.visible = GameState.flashlight_on
	hud._clock_label = _text(box, 16, SOFT, right)


static func _build_center(hud: CanvasLayer) -> void:
	hud._crosshair = HudCrosshair.new()
	hud.add_child(hud._crosshair)
	# Avisos: icona i text junts, prou amunt per no tapar el que es mira.
	var row := HBoxContainer.new()
	row.name = "Avisos"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.anchor_left = 0.5
	row.anchor_right = 0.5
	row.anchor_top = 0.27
	row.anchor_bottom = 0.27
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hud.add_child(row)
	hud._feedback_icon = _text(row, 22, MenuStyle.GOLD)
	hud._feedback = _text(row, 22, MenuStyle.GOLD)
	# Estat furtiu, sota el punt de mira: només surt ajupit.
	var stealth := StealthIndicator.new()
	stealth.set_anchors_preset(Control.PRESET_CENTER)
	stealth.position = Vector2(-100, 20)
	stealth.custom_minimum_size = Vector2(200, 0)
	hud._stealth_label = stealth
	hud.add_child(stealth)


## Recordatori de tecles. El text el posa `hud.gd` segons el dispositiu.
static func _build_help(hud: CanvasLayer) -> void:
	var box := _column(hud, Vector2(0.5, 0), Vector2(0, MARGIN - 8.0), 980.0)
	hud._help_box = box
	hud._hint_label = _text(box, 16, SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	hud._hint_label.name = "AjudaControls"
	hud._hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Comentaris dels NPC i veus de l'entorn, a la part baixa.
static func _build_subtitle(hud: CanvasLayer) -> void:
	var line := _text(hud, 18, Color(0.95, 0.9, 0.8), HORIZONTAL_ALIGNMENT_CENTER)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	line.offset_left = -340.0
	line.offset_right = 340.0
	line.offset_bottom = -140.0
	line.offset_top = -170.0
	line.grow_vertical = Control.GROW_DIRECTION_BEGIN
	line.modulate.a = 0.0
	hud._subtitle = line


static func _build_visibility(hud: CanvasLayer) -> void:
	var view := HudVisibility.new()
	hud._view = view
	hud.add_child(view)
	view.add_block(&"life", [hud._life_box], func() -> bool:
		return GameState.health.current_hp() <= GameState.health.max_hp() * LOW_LIFE \
			or GameState.stamina.ratio() < 1.0)
	view.add_block(&"level", [hud._xp_box])
	view.add_block(&"route", [hud._waypoint_label], func() -> bool: return true)
	view.add_block(&"quest", [hud._quest_label, hud._deadline_label, hud._pinned_label])
	view.add_block(&"money", [hud._money_box], func() -> bool:
		return GameState.inventory.total_weight() > GameState.inventory.max_weight * 0.9)
	view.add_block(&"weapon", [hud._equip_box], hud._weapon_needs_eyes)
	view.add_block(&"hotbar", [hud._hotbar_box], func() -> bool:
		return not GameState.first_mission and GameState.has_hotbar_assignments())
	view.add_block(&"clock", [hud._clock_label, hud._flashlight_label])
	view.add_block(&"tiza", [hud._tiza_label], func() -> bool: return true)
	view.add_block(&"help", [hud._help_box])
	view.add_block(&"aim", [hud._crosshair], func() -> bool: return true)
