class_name ZoneTitleOverlay
extends Control
## Títol de zona emergent: surt una sola vegada per zona (i partida) en entrar
## a l'escena, amb una fosa curta d'entrada, una pausa i una fosa de sortida.
##
## Viu dins del HUD (capa 10) per sota dels modals i no intercepta el ratolí ni
## bloqueja el joc. L'estat de zones visitades és a `GameState.visited_zones`
## i es desa amb la partida. Els títols surten de `ZoneRegistry`.

const ZoneRegistryScript := preload("res://scripts/zone_registry.gd")

const FADE_IN_TIME := 0.45
const HOLD_TIME := 2.2
const FADE_OUT_TIME := 0.75
const TOTAL_TIME := FADE_IN_TIME + HOLD_TIME + FADE_OUT_TIME
const GOLD := Color(0.83, 0.65, 0.25)
const CREAM := Color(0.95, 0.88, 0.7)
const INK := Color(0.02, 0.02, 0.025)

var _box: VBoxContainer
var _title: Label
var _elapsed := 0.0
var _alive := false


func _init() -> void:
	name = "TitolZona"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	modulate.a = 0.0
	set_process(false)
	_build_ui()


func _build_ui() -> void:
	_box = VBoxContainer.new()
	_box.name = "CaixaTitol"
	_box.anchor_left = 0.5
	_box.anchor_right = 0.5
	_box.anchor_top = 0.63
	_box.anchor_bottom = 0.63
	_box.offset_left = -480.0
	_box.offset_right = 480.0
	_box.offset_top = -78.0
	_box.offset_bottom = 78.0
	_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_box.add_theme_constant_override("separation", 8)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)

	var top := ColorRect.new()
	top.name = "FiletSuperior"
	top.custom_minimum_size = Vector2(220.0, 2.0)
	top.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.9)
	top.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(top)

	_title = Label.new()
	_title.name = "NomZona"
	_title.text = ""
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.add_theme_font_override("font", MenuStyle.TITLE_FONT)
	_title.add_theme_font_size_override("font_size", 52)
	_title.add_theme_color_override("font_color", CREAM)
	_title.add_theme_color_override("font_outline_color", INK)
	_title.add_theme_constant_override("outline_size", 7)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_title)

	var bottom := ColorRect.new()
	bottom.name = "FiletInferior"
	bottom.custom_minimum_size = Vector2(220.0, 2.0)
	bottom.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.9)
	bottom.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(bottom)


func title_text() -> String:
	return _title.text if _title != null else ""


## Mostra el títol d'una escena si encara no s'havia visitat. Marca la zona com
## a visitada a `GameState`. Retorna cert si s'ha mostrat.
func try_show_scene(scene_path: String, house_id: StringName = &"") -> bool:
	var title := ZoneRegistryScript.title_for_scene(scene_path, house_id)
	if title.is_empty():
		return false
	var key := ZoneRegistryScript.zone_key(scene_path, house_id)
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("has_visited_zone"):
		if bool(gs.call("has_visited_zone", key)):
			return false
		gs.call("mark_zone_visited", key)
	elif gs != null:
		var visited: Variant = gs.get("visited_zones")
		if visited is Dictionary:
			if (visited as Dictionary).has(key):
				return false
			(visited as Dictionary)[key] = true
	display_title(title)
	return true


## Mostra un títol sense comprovar les zones visitades (per a proves i eines).
func display_title(title: String) -> void:
	if _title == null:
		return
	_title.text = title
	_elapsed = 0.0
	_alive = true
	visible = true
	modulate.a = 0.0
	set_process(true)


func is_playing() -> bool:
	return _alive


func _process(delta: float) -> void:
	if not _alive:
		return
	_elapsed += delta
	var alpha := 1.0
	if _elapsed < FADE_IN_TIME:
		alpha = smoothstep(0.0, 1.0, _elapsed / FADE_IN_TIME)
	elif _elapsed > FADE_IN_TIME + HOLD_TIME:
		var t := (_elapsed - FADE_IN_TIME - HOLD_TIME) / FADE_OUT_TIME
		alpha = 1.0 - smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	modulate.a = clampf(alpha, 0.0, 1.0)
	if _elapsed >= TOTAL_TIME:
		_alive = false
		visible = false
		modulate.a = 0.0
		set_process(false)
