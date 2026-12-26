class_name MapScreen
extends Control
## Mapa del joc, commutat amb la tecla M.
##
## El mapa local és **sempre el de l'escena on som**: la mansió de la
## introducció (`scenes/main.tscn`), l'Hospital Central del joc principal
## (`scenes/game.tscn`), el poble exterior de El Raso (`scenes/raso.tscn`),
## l'interior de l'Ajuntament (`scenes/ajuntament.tscn`), el clavegueram
## (`scenes/clavegueram.tscn`), el búnker de l'Inhibidor
## (`scenes/bunker.tscn`), l'interior del Motel de El Raso
## (`scenes/motel.tscn`), l'església catòlica (`scenes/esglesia.tscn`), les
## seves catacumbes (`scenes/catacumbes.tscn`) o una de les tres fàbriques del
## polígon (`scenes/fabrica_*.tscn`).
## En obrir-se selecciona automàticament el mapa segons
## `SceneTree.current_scene`; no es pot ensenyar el mapa d'una altra zona.
##
## IMPORTANT: si es fa un canvi **estructural** a una escena (sales noves,
## parets que divideixen espais, canvis de planta, escales...), cal actualitzar
## la definició corresponent de `MAPS`. Els canvis petits de decoració o afegir
## un moble no calen reflectir-se al mapa.
##
## Les definicions dels mapes (`MAPS`, `kind`, `desc`) viuen a
## `scripts/map_data.gd`, el dibuix del plànol a `scripts/map_canvas.gd` + `scripts/map_decor.gd`
## i la paleta a `scripts/map_style.gd`.
##
## Nivell global: encara no disponible. El provincial és una vista pròpia
## (`ProvincialMap`) amb les tres ubicacions descobertes i el viatge ràpid.

signal closed

const PROVINCIAL_MAP_SCRIPT := preload("res://scripts/provincial_map.gd")
const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)

const MapDataScript := preload("res://scripts/map_data.gd")
const MapStyleScript := preload("res://scripts/map_style.gd")
const MapCanvasScript := preload("res://scripts/map_canvas.gd")
const MapCanvas := MapCanvasScript

# Controls del plànol local (comandament i teclat).
const GAMEPAD_DEADZONE := 0.25
const GAMEPAD_PAN_SPEED := 520.0
const GAMEPAD_ZOOM_SPEED := 1.8
const KEY_PAN_SPEED := 420.0
const GAMEPAD_RECENTER_BUTTON := JOY_BUTTON_Y

# Àlies de les dades del mapa (les definicions viuen a `scripts/map_data.gd`).
const DEFAULT_MAP := MapDataScript.DEFAULT_MAP
const FLOOR_Y_LIMIT := MapDataScript.FLOOR_Y_LIMIT
const MANSION_ROOMS := MapDataScript.MANSION_ROOMS
const MANSION_VOID := MapDataScript.MANSION_VOID
const MANSION_STAIRS := MapDataScript.MANSION_STAIRS
const HOSPITAL_ROOMS := MapDataScript.HOSPITAL_ROOMS
const HOSPITAL_STAIRS := MapDataScript.HOSPITAL_STAIRS
const RASO_ROOMS := MapDataScript.RASO_ROOMS
const CAMP_VANDALS_ROOMS := MapDataScript.CAMP_VANDALS_ROOMS
const CLAVEGUERAM_ROOMS := MapDataScript.CLAVEGUERAM_ROOMS
const BUNKER_ROOMS := MapDataScript.BUNKER_ROOMS
const MOTEL_ROOMS := MapDataScript.MOTEL_ROOMS
const MOTEL_VOID := MapDataScript.MOTEL_VOID
const MOTEL_STAIRS := MapDataScript.MOTEL_STAIRS
const ESGLESIA_ROOMS := MapDataScript.ESGLESIA_ROOMS
const CATACUMBES_ROOMS := MapDataScript.CATACUMBES_ROOMS
const FACTORY_CONSERVES_ROOMS := MapDataScript.FACTORY_CONSERVES_ROOMS
const FACTORY_HIERROS_ROOMS := MapDataScript.FACTORY_HIERROS_ROOMS
const FACTORY_TEXTILES_ROOMS := MapDataScript.FACTORY_TEXTILES_ROOMS
const CASA_RASO_ROOMS := MapDataScript.CASA_RASO_ROOMS
const AJUNTAMENT_ROOMS := MapDataScript.AJUNTAMENT_ROOMS
const AJUNTAMENT_VOID := MapDataScript.AJUNTAMENT_VOID
const AJUNTAMENT_STAIRS := MapDataScript.AJUNTAMENT_STAIRS
const PLATJA_ROOMS := MapDataScript.PLATJA_ROOMS
const CAOS_ARRABAL_ROOMS := MapDataScript.CAOS_ARRABAL_ROOMS
const CAOS_CASCO_ROOMS := MapDataScript.CAOS_CASCO_ROOMS
const CAOS_CARIDAD_ROOMS := MapDataScript.CAOS_CARIDAD_ROOMS
const CAOS_COSO_ROOMS := MapDataScript.CAOS_COSO_ROOMS
const CAOS_ENSANCHE_ROOMS := MapDataScript.CAOS_ENSANCHE_ROOMS
const CAOS_EMBAJADA_ROOMS := MapDataScript.CAOS_EMBAJADA_ROOMS
const CAOS_ESTACION_ROOMS := MapDataScript.CAOS_ESTACION_ROOMS
const CAOS_ALMACEN_ROOMS := MapDataScript.CAOS_ALMACEN_ROOMS
const MAPS := MapDataScript.MAPS
const ROOMS := MANSION_ROOMS


var _active_map := DEFAULT_MAP
var _floor := 0
var _view_mode := "local"
var _panel: PanelContainer
var _canvas: MapCanvas
var _map_label: Label
var _where_label: Label
var _btn_global: Button
var _btn_provincial: Button
var _btn_local: Button
var _btn_floor0: Button
var _btn_floor1: Button
var _floor_buttons: Array[Button] = []
var _floor_single: Label
var _cycle_hint: Label
var _floor_row: HBoxContainer
var _canvas_toolbar: HBoxContainer
var _btn_zoom_out: Button
var _btn_zoom_in: Button
var _btn_recenter: Button
var _objective_label: Label
var _map_row: HBoxContainer
var _sidebar: PanelContainer
var _poi_list: VBoxContainer
var _poi_buttons: Array[Button] = []
var _exit_buttons: Array[Button] = []
var _exploration_label: Label
var _exits: Array = []
var _local_hints: VBoxContainer
var _provincial_map: Control
var _provincial_panel: VBoxContainer
var _prov_title: Label
var _prov_status: Label
var _prov_travel_button: Button
var _prov_rations_label: Label
var _prov_selected: StringName = &""
var _prov_feedback := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_fit_panel_size()
	if not resized.is_connected(_fit_panel_size):
		resized.connect(_fit_panel_size)
	_active_map = _resolve_map_id()
	_floor = 0
	_refresh()


## Comandament i teclat amb el mapa local obert: palanca esquerra (o fletxes /
## WASD) desplaça la vista, palanca dreta apropa o allunya, i Y recentra en el
## jugador.
func _process(delta: float) -> void:
	if not visible or _view_mode != "local" or _canvas == null:
		return
	var pan_vec := Vector2.ZERO
	var joy_pan := Vector2(
		Input.get_joy_axis(0, JOY_AXIS_LEFT_X),
		Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	var joy_len := joy_pan.length()
	if joy_len > GAMEPAD_DEADZONE:
		var strength := clampf((joy_len - GAMEPAD_DEADZONE) / (1.0 - GAMEPAD_DEADZONE), 0.0, 1.0)
		pan_vec += joy_pan / joy_len * strength * GAMEPAD_PAN_SPEED * delta
	var key_pan := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		key_pan.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		key_pan.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		key_pan.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		key_pan.y += 1.0
	if key_pan != Vector2.ZERO:
		pan_vec += key_pan.normalized() * KEY_PAN_SPEED * delta
	if pan_vec != Vector2.ZERO:
		_canvas.pan_by_screen(pan_vec)
	var joy_zoom := -Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	if absf(joy_zoom) > GAMEPAD_DEADZONE:
		var z_strength := clampf((absf(joy_zoom) - GAMEPAD_DEADZONE) / (1.0 - GAMEPAD_DEADZONE), 0.0, 1.0)
		_canvas.zoom_by(exp(signf(joy_zoom) * z_strength * GAMEPAD_ZOOM_SPEED * delta))
	if Input.is_joy_button_pressed(0, GAMEPAD_RECENTER_BUTTON):
		_canvas.recenter()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M or event.keycode == KEY_ESCAPE:
			_close()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_TAB:
			if _view_mode == "provincial":
				_cycle_provincial_selection()
			else:
				_cycle_floor()
			get_viewport().set_input_as_handled()
		elif _view_mode == "provincial" \
				and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
			_on_travel_pressed()
			get_viewport().set_input_as_handled()


func open() -> void:
	_active_map = _resolve_map_id()
	_floor = _player_floor_for(_active_map)
	_view_mode = "local"
	_prov_feedback = ""
	visible = true
	_refresh()
	_canvas.reset_view()
	get_viewport().gui_release_focus()


func _close() -> void:
	visible = false
	closed.emit()


# --- Selecció de mapa i planta ------------------------------------------------

## Retorna l'identificador de mapa que correspon a l'escena actual.
func _resolve_map_id() -> String:
	var tree := get_tree()
	if tree == null:
		return DEFAULT_MAP
	var scene := tree.current_scene
	if scene == null:
		return DEFAULT_MAP
	return map_id_for_scene(scene.scene_file_path)


func _player_floor_for(map_id: String) -> int:
	var floors := floor_names_for_map(map_id)
	if floors.size() <= 1:
		return 0
	var p := _player()
	if p == null:
		return 0
	return floor_for_map_y(map_id, p.global_position.y)


func _set_floor(n: int) -> void:
	var floors := floor_names_for_map(_active_map)
	_floor = clampi(n, 0, floors.size() - 1)
	if _canvas != null:
		_canvas.recenter()
	_refresh()


## Una escala amb destí (`to`) demana canviar a aquella planta.
func _on_stairs_activated(stair: Dictionary) -> void:
	if _view_mode != "local" or not stair.has("to"):
		return
	var target := int(stair.get("to", _floor))
	var floors := floor_names_for_map(_active_map)
	if target == _floor or target < 0 or target >= floors.size():
		return
	_set_floor(target)


func _on_zoom_in_pressed() -> void:
	if _canvas != null:
		_canvas.zoom_in()


func _on_zoom_out_pressed() -> void:
	if _canvas != null:
		_canvas.zoom_out()


func _on_recenter_pressed() -> void:
	if _canvas != null:
		_canvas.recenter()


func _cycle_floor() -> void:
	var floors := floor_names_for_map(_active_map)
	if floors.size() > 1:
		_set_floor((_floor + 1) % floors.size())


func _on_floor_button(index: int) -> void:
	_set_floor(index)


# --- Nivell provincial --------------------------------------------------------

## Canvia entre el plànol local de l'escena i el mapa provincial.
func _set_view_mode(mode: String) -> void:
	if mode != "local" and mode != "provincial":
		return
	_view_mode = mode
	_prov_feedback = ""
	if _canvas != null:
		_canvas.clear_hover_pointer()
	if mode == "provincial":
		var gs := get_node_or_null("/root/GameState")
		var current: StringName = &""
		if gs != null and gs.has_method("current_provincial_location"):
			current = StringName(gs.call("current_provincial_location"))
		if not ProvincialMapDataScript.has_location(_prov_selected):
			_prov_selected = current if ProvincialMapDataScript.has_location(current) \
				else ProvincialMapDataScript.STARTING_LOCATION
	_refresh()


func _cycle_provincial_selection() -> void:
	var order := ProvincialMapDataScript.ORDER
	if order.is_empty():
		return
	var index := order.find(_prov_selected)
	_prov_selected = order[(index + 1) % order.size()] if index >= 0 else order[0]
	_prov_feedback = ""
	_refresh()


func _on_provincial_location_selected(location_id: StringName) -> void:
	if not ProvincialMapDataScript.has_location(location_id):
		return
	_prov_selected = location_id
	_prov_feedback = ""
	_refresh()


## Text compacte per als botons de planta. Amb dues plantes es mantenen els
## noms complets; amb tres o quatre (l'ajuntament) s'escurça perquè tots els
## botons càpiguen a la fila sense eixamplar el panell.
func _floor_button_text(floors: Array, index: int) -> String:
	if floors.size() <= 2:
		return String(floors[index])
	if index == 0:
		return "BAIXA"
	return "PLANTA %d" % index


# --- Consultes (també usades pels tests) --------------------------------------
# Les dades i la lògica de consulta viuen a `scripts/map_data.gd`; aquí es
# mantenen aquests embolcalls per comoditat de la interfície i dels tests.

static func map_ids() -> Array:
	return MapDataScript.map_ids()


static func map_definition(map_id: String) -> Dictionary:
	return MapDataScript.map_definition(map_id)


static func map_id_for_scene(scene_path: String) -> String:
	return MapDataScript.map_id_for_scene(scene_path)


static func floor_names_for_map(map_id: String) -> Array:
	return MapDataScript.floor_names_for_map(map_id)


static func rooms_in_map(map_id: String) -> Array:
	return MapDataScript.rooms_in_map(map_id)


static func rooms_for_map(map_id: String, floor: int) -> Array:
	return MapDataScript.rooms_for_map(map_id, floor)


static func room_label(room: Dictionary) -> String:
	return MapDataScript.room_label(room)


static func room_desc(room: Dictionary) -> String:
	return MapDataScript.room_desc(room)


static func room_kind(room: Dictionary) -> String:
	return MapDataScript.room_kind(room)


static func stairs_for_map(map_id: String, floor: int) -> Array:
	return MapDataScript.stairs_for_map(map_id, floor)


static func void_for_map(map_id: String, floor: int) -> Dictionary:
	return MapDataScript.void_for_map(map_id, floor)


static func void_label_for_map(map_id: String) -> String:
	return MapDataScript.void_label_for_map(map_id)


static func bounds_for_map(map_id: String) -> Dictionary:
	return MapDataScript.bounds_for_map(map_id)


static func floor_for_y(y: float) -> int:
	return MapDataScript.floor_for_y(y)


static func floor_for_map_y(map_id: String, y: float) -> int:
	return MapDataScript.floor_for_map_y(map_id, y)


static func rooms_for_floor(floor: int) -> Array:
	return MapDataScript.rooms_for_floor(floor)


static func stairs_for_floor(floor: int) -> Array:
	return MapDataScript.stairs_for_floor(floor)


# --- Construcció de la interfície ---------------------------------------------

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	# Marc doble art decó: vora daurada exterior i filet fi interior.
	var panel := PanelContainer.new()
	_panel = panel
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var outer_style := StyleBoxFlat.new()
	outer_style.bg_color = Color(0.075, 0.068, 0.056, 0.98)
	outer_style.border_color = GOLD
	outer_style.set_border_width_all(2)
	outer_style.set_corner_radius_all(2)
	outer_style.shadow_color = Color(0, 0, 0, 0.55)
	outer_style.shadow_size = 18
	outer_style.shadow_offset = Vector2(0, 6)
	outer_style.content_margin_left = 7
	outer_style.content_margin_right = 7
	outer_style.content_margin_top = 7
	outer_style.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", outer_style)
	center.add_child(panel)

	var inner := PanelContainer.new()
	var inner_style := StyleBoxFlat.new()
	inner_style.bg_color = Color(0.052, 0.048, 0.042, 0.98)
	inner_style.border_color = GOLD_DIM
	inner_style.set_border_width_all(1)
	inner_style.set_corner_radius_all(1)
	inner_style.content_margin_left = 26
	inner_style.content_margin_right = 26
	inner_style.content_margin_top = 16
	inner_style.content_margin_bottom = 16
	inner.add_theme_stylebox_override("panel", inner_style)
	panel.add_child(inner)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	inner.add_child(root)

	# Capçalera.
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := _make_label("MAPA", 30, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_where_label = _make_label("", 15, TEXT_SOFT)
	_where_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_where_label)
	_map_label = _make_label("", 16, GOLD_DIM)
	_map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_map_label)
	header.add_child(_make_label("  [M] tancar", 13, GOLD_DIM))

	root.add_child(_separator())

	# Nivells de mapa (només el global queda pendent).
	var levels := HBoxContainer.new()
	levels.add_theme_constant_override("separation", 8)
	root.add_child(levels)
	_btn_global = _make_tab_button("GLOBAL")
	_btn_provincial = _make_tab_button("PROVINCIAL")
	_btn_local = _make_tab_button("LOCAL")
	_btn_global.disabled = true
	_btn_global.tooltip_text = "Mapa global: no disponible encara."
	levels.add_child(_btn_global)
	levels.add_child(_btn_provincial)
	levels.add_child(_btn_local)
	_btn_provincial.pressed.connect(_set_view_mode.bind("provincial"))
	_btn_local.pressed.connect(_set_view_mode.bind("local"))

	# Selector de planta (només al plànol local).
	var floor_row := HBoxContainer.new()
	floor_row.add_theme_constant_override("separation", 8)
	root.add_child(floor_row)
	_floor_row = floor_row
	floor_row.add_child(_make_label("Planta:", 15, TEXT_SOFT))
	# Fins a quatre plantes (l'ajuntament en té quatre); els mapes amb menys
	# plantes amaguen els botons sobrants.
	for i in range(4):
		var b := _make_tab_button("PLANTA")
		b.pressed.connect(_on_floor_button.bind(i))
		floor_row.add_child(b)
		_floor_buttons.append(b)
		if i == 0:
			_btn_floor0 = b
		elif i == 1:
			_btn_floor1 = b
	_floor_single = _make_label("", 15, GOLD)
	_floor_single.visible = false
	floor_row.add_child(_floor_single)
	var cycle_hint := _make_label("[Tab] canvia de planta", 13, GOLD_DIM)
	cycle_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cycle_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	floor_row.add_child(cycle_hint)
	_cycle_hint = cycle_hint

	# Barra d'eines del plànol local: zoom, recentrar i pistes d'interacció.
	_canvas_toolbar = HBoxContainer.new()
	_canvas_toolbar.add_theme_constant_override("separation", 8)
	root.add_child(_canvas_toolbar)
	_btn_zoom_out = _make_compact_button("−")
	_btn_zoom_out.custom_minimum_size = Vector2(40, 28)
	_btn_zoom_out.tooltip_text = "Allunyar el plànol"
	_btn_zoom_out.pressed.connect(_on_zoom_out_pressed)
	_canvas_toolbar.add_child(_btn_zoom_out)
	_btn_zoom_in = _make_compact_button("+")
	_btn_zoom_in.custom_minimum_size = Vector2(40, 28)
	_btn_zoom_in.tooltip_text = "Apropar el plànol"
	_btn_zoom_in.pressed.connect(_on_zoom_in_pressed)
	_canvas_toolbar.add_child(_btn_zoom_in)
	_btn_recenter = _make_compact_button("RECENTRAR")
	_btn_recenter.custom_minimum_size = Vector2(112, 28)
	_btn_recenter.tooltip_text = "Tornar a centrar el plànol en el jugador"
	_btn_recenter.pressed.connect(_on_recenter_pressed)
	_canvas_toolbar.add_child(_btn_recenter)
	_objective_label = _make_label("", 13, GOLD)
	_objective_label.tooltip_text = "Objectiu seguit a la mateixa planta"
	_canvas_toolbar.add_child(_objective_label)
	var toolbar_hint := _make_label(
		"Arrossega: mou   ·   Clic: centra   ·   Escala: canvia de planta   ·   Y: recentra",
		12, GOLD_DIM)
	toolbar_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_canvas_toolbar.add_child(toolbar_hint)

	# Plànol + llista lateral de punts d'interès i sortides.
	_map_row = HBoxContainer.new()
	_map_row.add_theme_constant_override("separation", 12)
	_map_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_map_row)

	_canvas = MapCanvas.new()
	_canvas.custom_minimum_size = Vector2(0, 300)
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Captura el ratolí per arrossegar, fer zoom, clicar zones i mostrar rètols.
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.clip_contents = true
	_canvas.stairs_activated.connect(_on_stairs_activated)
	_map_row.add_child(_canvas)

	_sidebar = PanelContainer.new()
	_sidebar.custom_minimum_size = Vector2(238, 0)
	_sidebar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sidebar_style := StyleBoxFlat.new()
	sidebar_style.bg_color = Color(0.045, 0.041, 0.036, 0.96)
	sidebar_style.border_color = GOLD_DIM
	sidebar_style.set_border_width_all(1)
	sidebar_style.set_corner_radius_all(1)
	sidebar_style.content_margin_left = 12
	sidebar_style.content_margin_right = 10
	sidebar_style.content_margin_top = 10
	sidebar_style.content_margin_bottom = 10
	_sidebar.add_theme_stylebox_override("panel", sidebar_style)
	_map_row.add_child(_sidebar)
	var sidebar_box := VBoxContainer.new()
	sidebar_box.add_theme_constant_override("separation", 6)
	_sidebar.add_child(sidebar_box)
	sidebar_box.add_child(_make_label("PUNTS D'INTERÈS", 13, GOLD))
	_exploration_label = _make_label("Explorat: 0 / 0 zones", 11, TEXT_SOFT.darkened(0.28))
	sidebar_box.add_child(_exploration_label)
	var side_rule := HSeparator.new()
	side_rule.modulate = GOLD_DIM
	sidebar_box.add_child(side_rule)
	var poi_scroll := ScrollContainer.new()
	poi_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	poi_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sidebar_box.add_child(poi_scroll)
	_poi_list = VBoxContainer.new()
	_poi_list.add_theme_constant_override("separation", 4)
	_poi_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	poi_scroll.add_child(_poi_list)

	# Plànol provincial (substitueix el local quan es tria la pestanya PROVINCIAL).
	_provincial_map = PROVINCIAL_MAP_SCRIPT.new()
	_provincial_map.custom_minimum_size = Vector2(0, 360)
	_provincial_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_provincial_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_provincial_map.visible = false
	_provincial_map.connect("location_selected", _on_provincial_location_selected)
	root.add_child(_provincial_map)

	_local_hints = VBoxContainer.new()
	_local_hints.add_theme_constant_override("separation", 4)
	root.add_child(_local_hints)
	_local_hints.add_child(_make_label(
		"● Tu   ·   ▲ Mirada   ·   Roda: zoom   ·   [Tab] planta",
		13, GOLD_DIM
	))

	var legend := HBoxContainer.new()
	_local_hints.add_child(legend)
	var legend_pos := _make_label(
		"● = la teva posició   ·   ◆ = objectiu   ·   Posa el ratolí sobre una zona per veure'n la descripció",
		12, GOLD_DIM)
	legend_pos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	legend.add_child(legend_pos)
	legend.add_child(_make_label("[Roda del ratolí] allunyar el plànol", 12, GOLD_DIM))

	# Informació i acció del mapa provincial.
	var prov_panel := VBoxContainer.new()
	prov_panel.add_theme_constant_override("separation", 6)
	prov_panel.visible = false
	root.add_child(prov_panel)
	_provincial_panel = prov_panel
	var prov_header := HBoxContainer.new()
	prov_panel.add_child(prov_header)
	_prov_title = _make_label("", 18, GOLD)
	_prov_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prov_header.add_child(_prov_title)
	_prov_rations_label = _make_label("", 13, GOLD_DIM)
	prov_header.add_child(_prov_rations_label)
	_prov_status = _make_label("", 13, TEXT_SOFT)
	_prov_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prov_status.custom_minimum_size = Vector2(0, 42)
	_prov_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prov_panel.add_child(_prov_status)
	var prov_actions := HBoxContainer.new()
	prov_actions.add_theme_constant_override("separation", 10)
	prov_panel.add_child(prov_actions)
	_prov_travel_button = _make_tab_button("VIATJAR")
	_prov_travel_button.custom_minimum_size = Vector2(240, 0)
	_prov_travel_button.pressed.connect(_on_travel_pressed)
	prov_actions.add_child(_prov_travel_button)
	var prov_hint := _make_label(
		"Clic a un lloc per seleccionar-lo   ·   [Tab] canvia de lloc   ·   [Enter] viatjar",
		12, GOLD_DIM)
	prov_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prov_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	prov_actions.add_child(prov_hint)


## El plànol ocupa la major part de la pantalla, però s'adapta a la finestra.
func _fit_panel_size() -> void:
	if _panel == null:
		return
	var vp := get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(1280, 720)
	_panel.custom_minimum_size = Vector2(
		clampf(vp.x * 0.80, 820.0, 1320.0),
		clampf(vp.y * 0.88, 580.0, 940.0))


func _make_tab_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_button(b, 16)
	b.add_theme_color_override("font_disabled_color", Color(0.35, 0.30, 0.22))
	return b


func _make_compact_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_compact_button(b, 14)
	return b


# --- Actualització ------------------------------------------------------------

func _refresh() -> void:
	var detected := _resolve_map_id()
	if detected != _active_map:
		_active_map = detected
		_floor = 0
		if _canvas != null:
			_canvas.recenter()

	if _view_mode == "provincial":
		_map_label.text = "· MAPA PROVINCIAL"
		_where_label.text = ""
		_objective_label.text = ""
		_btn_local.modulate = Color(1, 1, 1)
		_btn_provincial.modulate = Color(1.4, 1.2, 0.8)
		_floor_row.visible = false
		_canvas_toolbar.visible = false
		_map_row.visible = false
		_canvas.visible = false
		_local_hints.visible = false
		_provincial_panel.visible = true
		_provincial_map.visible = true
		_refresh_provincial()
		return

	_btn_local.modulate = Color(1.4, 1.2, 0.8)
	_btn_provincial.modulate = Color(1, 1, 1)
	_floor_row.visible = true
	_canvas_toolbar.visible = true
	_map_row.visible = true
	_canvas.visible = true
	_local_hints.visible = true
	_provincial_panel.visible = false
	_provincial_map.visible = false

	var floors := floor_names_for_map(_active_map)
	_floor = clampi(_floor, 0, floors.size() - 1)
	var def := map_definition(_active_map)
	_map_label.text = "· " + _map_title(def)
	for i in range(_floor_buttons.size()):
		var b: Button = _floor_buttons[i]
		b.visible = floors.size() > 1 and i < floors.size()
		if i < floors.size():
			b.text = _floor_button_text(floors, i)
		b.modulate = Color(1.4, 1.2, 0.8) if _floor == i else Color(1, 1, 1)
	_floor_single.visible = floors.size() <= 1
	_floor_single.text = String(floors[0]) if not floors.is_empty() else ""
	_cycle_hint.visible = floors.size() > 1

	var p := _player()
	var p_floor := _player_floor_for(_active_map)
	var has_player := false
	var p_xz := Vector2.ZERO
	if p != null:
		has_player = true
		p_xz = Vector2(p.global_position.x, p.global_position.z)

	_canvas.set_bounds(bounds_for_map(_active_map))
	_canvas.rooms = rooms_for_map(_active_map, _floor)
	_canvas.stairs = stairs_for_map(_active_map, _floor)
	_canvas.void_rect = void_for_map(_active_map, _floor)
	_canvas.void_label = void_label_for_map(_active_map)
	_canvas.floor = _floor
	_canvas.floor_label = String(floors[_floor]) if _floor >= 0 and _floor < floors.size() else ""
	_canvas.has_player = has_player and p_floor == _floor
	_canvas.player_xz = p_xz
	if p != null:
		_canvas.player_yaw = p.rotation.y
	# Silueta molt tènue de les plantes adjacents (per orientar-se).
	var ghost_rooms: Array = []
	for f in range(floors.size()):
		if f == _floor or absi(f - _floor) > 1:
			continue
		for r in rooms_for_map(_active_map, f):
			if r is Dictionary:
				ghost_rooms.append(r)
	_canvas.ghost_rooms = ghost_rooms
	# Portes de sortida cap a altres escenes en aquesta planta.
	_exits = _exits_for_map(_active_map, _floor)
	_canvas.exits = _exits
	# Zona on és el jugador, al capçal (només si és en aquesta planta).
	_where_label.text = ""
	var here: Dictionary = {}
	if _canvas.has_player:
		here = _room_at_point(_canvas.rooms, p_xz)
		if not here.is_empty():
			_where_label.text = "Ets a: " + String(here.get("name", ""))
	# Exploració: la zona on és el jugador sempre queda descoberta; la resta
	# surten en silueta amb «?» fins que les visita (ho va marcant el HUD).
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("discover_map_room_at") and p != null:
		gs.call("discover_map_room_at", _active_map, p_floor,
			p.global_position.x, p.global_position.z)
	elif gs != null and gs.has_method("mark_map_room_discovered") and not here.is_empty():
		gs.call("mark_map_room_discovered", _active_map, String(here.get("name", "")))
	var discovered: Dictionary = {}
	var exploration_on := gs != null and gs.has_method("discovered_rooms_for_map")
	if exploration_on:
		discovered = gs.call("discovered_rooms_for_map", _active_map)
	_canvas.exploration_active = exploration_on
	_canvas.discovered_rooms = discovered
	var explored_count := 0
	for r in _canvas.rooms:
		if not (r is Dictionary):
			continue
		if not exploration_on or discovered.has(String(r.get("name", ""))):
			explored_count += 1
	if _exploration_label != null:
		_exploration_label.text = "Explorat: %d / %d zones" % [explored_count, _canvas.rooms.size()]
	# Marcadors dels objectius descoberts de la missió que se segueix.
	var markers: Array = []
	var qm := get_node_or_null("/root/QuestManager")
	if qm != null and qm.has_method("get_tracked_quest_id"):
		var qid: StringName = qm.call("get_tracked_quest_id")
		if not qid.is_empty():
			markers = QuestWaypoints.markers_for_map(qid, _active_map, _floor, qm)
	_canvas.markers = markers  # El plànol els dibuixa amb MapCanvas._draw_markers().
	_objective_label.text = ""
	if _canvas.has_player and not markers.is_empty():
		_objective_label.text = _objective_summary(p_xz, markers)
	if _canvas.has_player:
		_canvas.focus_xz = p_xz
	else:
		var b := bounds_for_map(_active_map)
		_canvas.focus_xz = Vector2(
			(float(b.x0) + float(b.x1)) * 0.5,
			(float(b.z0) + float(b.z1)) * 0.5)
	_populate_sidebar(_canvas.rooms, _exits, discovered, _canvas.exploration_active)
	_canvas.refresh_hover()
	_canvas.queue_redraw()


## Portes de sortida cap a altres escenes per a un mapa i una planta, a partir
## de `SceneTransitions.portal_links()`.
func _exits_for_map(map_id: String, floor_idx: int) -> Array:
	var out: Array = []
	var seen: Dictionary = {}
	for link in SceneTransitionsScript.portal_links():
		if not (link is Dictionary):
			continue
		var sides: Array = [link.get("a", {}), link.get("b", {})]
		for i in range(sides.size()):
			var side: Dictionary = sides[i]
			var other: Dictionary = sides[1 - i]
			if String(side.get("map", "")) != map_id or int(side.get("floor", 0)) != floor_idx:
				continue
			var x := float(side.get("x", 0.0))
			var z := float(side.get("z", 0.0))
			var label := String(side.get("label", "Sortida"))
			var to_map := String(other.get("map", ""))
			var key := "%s|%.1f|%.1f|%s" % [label, x, z, to_map]
			if seen.has(key):
				continue
			seen[key] = true
			var to_title := String(map_definition(to_map).get("name", other.get("label", "")))
			var exit_desc := "Porta de sortida cap a una altra zona."
			if not to_title.is_empty():
				exit_desc = "Porta de sortida cap a %s." % to_title
			out.append({
				"x": x, "z": z, "label": label, "to_map": to_map,
				"to_label": String(other.get("label", "")),
				"desc": exit_desc,
			})
	return out


## Omple la llista lateral amb els punts d'interès de la planta i les sortides.
## Amb `exploration` actiu només hi surten les zones ja descobertes.
func _populate_sidebar(rooms: Array, exits: Array, discovered: Dictionary = {},
		exploration: bool = false) -> void:
	if _poi_list == null:
		return
	for child in _poi_list.get_children():
		_poi_list.remove_child(child)
		child.queue_free()
	_poi_buttons.clear()
	_exit_buttons.clear()
	var entries: Array = []
	for r in rooms:
		if not (r is Dictionary):
			continue
		var label := MapScreen.room_label(r)
		if label.is_empty():
			continue
		if exploration and not discovered.has(String(r.get("name", ""))):
			continue
		entries.append({"text": label, "room": r})
	entries.sort_custom(func(a, b): return String(a.text).naturalnocasecmp_to(String(b.text)) < 0)
	for entry in entries:
		var room: Dictionary = entry["room"]
		var b := _make_sidebar_button(String(entry["text"]), MapDataScript.room_desc(room))
		b.pressed.connect(_on_poi_pressed.bind(room))
		_poi_list.add_child(b)
		_poi_buttons.append(b)
	if exits.is_empty():
		return
	var exit_header := _make_label("SORTIDES", 12, GOLD_DIM)
	_poi_list.add_child(exit_header)
	for raw in exits:
		if not (raw is Dictionary):
			continue
		var exit: Dictionary = raw
		var eb := _make_sidebar_button("→ " + String(exit.get("label", "Sortida")),
			String(exit.get("desc", "")))
		eb.pressed.connect(_on_exit_pressed.bind(exit))
		_poi_list.add_child(eb)
		_exit_buttons.append(eb)


func _make_sidebar_button(text: String, tip: String) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.custom_minimum_size = Vector2(0, 26)
	MenuStyle.style_compact_button(b, 12)
	return b


func _on_poi_pressed(room: Dictionary) -> void:
	if _canvas == null or room.is_empty():
		return
	_canvas.focus_on_xz(
		(float(room.x0) + float(room.x1)) * 0.5,
		(float(room.z0) + float(room.z1)) * 0.5)


func _on_exit_pressed(exit: Dictionary) -> void:
	if _canvas == null or exit.is_empty():
		return
	_canvas.focus_on_xz(float(exit.get("x", 0.0)), float(exit.get("z", 0.0)))


## Resum de l'objectiu seguit per al plànol: «Objectiu: <nom> · <distància> <rumb>».
static func _objective_summary(player_xz: Vector2, markers: Array) -> String:
	var target: Dictionary = {}
	for raw in markers:
		if not (raw is Dictionary):
			continue
		if bool(raw.get("primary", false)):
			target = raw
			break
		if target.is_empty():
			target = raw
	if target.is_empty():
		return ""
	var tx := float(target.get("x", 0.0))
	var tz := float(target.get("z", 0.0))
	var dist := Vector2(tx - player_xz.x, tz - player_xz.y).length()
	var label := String(target.get("label", "Objectiu"))
	if label.is_empty():
		label = "Objectiu"
	return "Objectiu: %s · %s %s" % [
		label, QuestWaypoints.format_distance(dist),
		_compass_rumb(player_xz.x, player_xz.y, tx, tz)]


## Rumb cardinal en un pla amb el nord a dalt (-Z): N, NE, E, SE, S, SO, O, NO.
static func _compass_rumb(from_x: float, from_z: float, to_x: float, to_z: float) -> String:
	var dx := to_x - from_x
	var dz := to_z - from_z
	if is_zero_approx(dx) and is_zero_approx(dz):
		return "aquí"
	var angle := atan2(dx, -dz)
	var sector := wrapi(int(roundf(angle / (PI * 0.25))), 0, 8)
	return ["N", "NE", "E", "SE", "S", "SO", "O", "NO"][sector]


## Sala o zona que conté un punt (X, Z) de la planta donada.
func _room_at_point(rooms: Array, point: Vector2) -> Dictionary:
	for r in rooms:
		if not (r is Dictionary):
			continue
		if point.x >= float(r.x0) and point.x <= float(r.x1) \
				and point.y >= float(r.z0) and point.y <= float(r.z1):
			return r
	return {}


# --- Mapa provincial: estat i viatge ràpid ------------------------------------

func _refresh_provincial() -> void:
	var gs := get_node_or_null("/root/GameState")
	var current: StringName = &""
	var discovered: Dictionary = {}
	var routes: Dictionary = {}
	if gs != null:
		if gs.has_method("current_provincial_location"):
			current = StringName(gs.call("current_provincial_location"))
		if gs.has_method("provincial_discovered_locations"):
			discovered = gs.call("provincial_discovered_locations")
		if gs.has_method("provincial_unlocked_routes"):
			routes = gs.call("provincial_unlocked_routes")
	if not ProvincialMapDataScript.has_location(_prov_selected):
		_prov_selected = current if ProvincialMapDataScript.has_location(current) \
			else ProvincialMapDataScript.STARTING_LOCATION
	_provincial_map.call("set_state", current, discovered, routes, _prov_selected)
	_update_provincial_info(gs, current)


func _update_provincial_info(gs: Node, current: StringName) -> void:
	var data := ProvincialMapDataScript.location(_prov_selected)
	var title_name := String(data.get("full_name", data.get("name", "")))
	_prov_title.text = title_name.to_upper()
	var ration_count := 0
	if gs != null:
		var inv = gs.get("inventory")
		if inv != null and inv.has_method("count_of"):
			ration_count = int(inv.call("count_of", ProvincialMapDataScript.RATION_ID))
	_prov_rations_label.text = "RACIONS: %d" % ration_count

	var discovered := false
	if gs != null and gs.has_method("is_provincial_location_discovered"):
		discovered = bool(gs.call("is_provincial_location_discovered", _prov_selected))
	var can_go := false
	var travel_text := "VIATJAR"
	var lines := PackedStringArray()
	lines.append(String(data.get("description", "")))
	if current == _prov_selected and current != &"":
		lines.append("Ets aquí. Tria una altra ubicació per viatjar.")
		travel_text = "ETS AQUÍ"
	elif not discovered:
		var hint := String(data.get("discover_hint", ""))
		lines.append(("Per descobrir. " + hint).strip_edges())
		travel_text = "RUTA TANCADA"
	elif gs != null and gs.has_method("evaluate_fast_travel"):
		var check: Dictionary = gs.call("evaluate_fast_travel", current, _prov_selected)
		if bool(check.get("ok", false)):
			can_go = true
			var cost := int(check.get("cost", 0))
			var cost_text := "1 ració" if cost == 1 else "%d racions" % cost
			travel_text = "VIATJAR · %s" % cost_text
			lines.append("Viatge des de %s · Cost: %s." % [
				ProvincialMapDataScript.display_name(current), cost_text])
		else:
			lines.append(String(check.get("reason", "No es pot viatjar.")))
	if not _prov_feedback.is_empty():
		lines.append(_prov_feedback)
	_prov_status.text = "\n".join(lines)
	_prov_travel_button.text = travel_text
	_prov_travel_button.disabled = not can_go


## Executa el viatge seleccionat: GameState comprova i gasta les racions,
## desa l'arribada pendent i aquí es carrega l'escena amb la pantalla de càrrega.
func _on_travel_pressed() -> void:
	if _view_mode != "provincial":
		return
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return
	var current: StringName = &""
	if gs.has_method("current_provincial_location"):
		current = StringName(gs.call("current_provincial_location"))
	var result: Dictionary = gs.call("try_fast_travel", _prov_selected, current)
	if not bool(result.get("ok", false)):
		_prov_feedback = String(result.get("reason", "No s'ha pogut iniciar el viatge."))
		_refresh()
		return
	var scene_path := String(result.get("scene_path", ""))
	var title := String(result.get("title", ""))
	_close()
	var loading := get_node_or_null("/root/LoadingScreen")
	if loading != null and loading.has_method("change_scene_to") and not scene_path.is_empty():
		loading.call("change_scene_to", scene_path, title)


## Títol del mapa. Les cases comparteixen escena, així que el nom surt de la
## casa activa (`HouseRegistry`) en lloc del nom fix de `MAPS`.
func _map_title(def: Dictionary) -> String:
	if _active_map != "casa_raso":
		return String(def.get("name", ""))
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		var id: StringName = gs.get("current_house")
		if HouseRegistry.has_house(id):
			return HouseRegistry.map_name(id)
	return String(def.get("name", "Casa de El Raso"))


func _player() -> Node3D:
	var tree := get_tree()
	if tree == null:
		return null
	var nodes := tree.get_nodes_in_group("player")
	if nodes.is_empty():
		return null
	return nodes[0]


# --- Utilitats ----------------------------------------------------------------

func _make_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 3)
	return l


func _separator() -> Control:
	var sep := HSeparator.new()
	sep.modulate = GOLD_DIM
	return sep
