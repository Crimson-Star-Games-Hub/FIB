class_name CheatTravel
extends VBoxContainer
## Bloc «Llocs i viatges» del menú de trampes: viatge lliure des del mapa, descobrir tots els llocs, saltar a
## qualsevol escena, tenir qualsevol vehicle aquí mateix amb el dipòsit ple, engegar el tren, trobar l'Alcalde a
## Granada i triar què passarà al pròxim viatge.

## Text per a la línia d'estat del menú.
signal said(text: String)
## S'està a punt de canviar d'escena: el menú s'ha de tancar.
signal leaving

const GranadaSpawner := preload("res://scripts/granada_spawner.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
## Distància (m) del jugador a què apareix el cotxe.
const CAR_DISTANCE := 3.6

var _free: CheckButton
var _places: OptionButton
var _vehicles: OptionButton
var _events: OptionButton


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	add_child(MenuStyle.label("LLOCS I VIATGES", 17, MenuStyle.GOLD))
	var first := _row()
	_free = CheckButton.new()
	_free.text = "Viatge lliure des del mapa [M]"
	_free.add_theme_font_size_override("font_size", 16)
	_free.toggled.connect(_on_free_toggled)
	_free.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	first.add_child(_free)
	_action(first, "DESBLOQUEJAR TOTS ELS LLOCS", _on_discover_all)
	var second := _row()
	_places = _picker(second)
	for def in FreeTravel.scenes():
		_places.add_item(FreeTravel.scene_name(def))
		_places.set_item_metadata(_places.item_count - 1, def.id)
	_action(second, "ANAR-HI", _on_go)
	var third := _row()
	_vehicles = _picker(third)
	for id: StringName in VehicleCatalog.TYPES:
		_vehicles.add_item(VehicleCatalog.display_name(id))
		_vehicles.set_item_metadata(_vehicles.item_count - 1, id)
	_action(third, "VEHICLE AQUÍ, PLE", _on_car)
	_action(third, "ENGEGAR EL TREN", _on_train)
	_action(third, "L'ALCALDE A GRANADA", _on_mayor)
	_events = _picker(_row())
	_events.add_item("Pròxim viatge: el que toqui per sorteig")
	for id: String in TravelEvents.all():
		_events.add_item("Pròxim viatge: " + TravelEvents.title(id))
		_events.set_item_metadata(_events.item_count - 1, id)
	_events.item_selected.connect(_on_event)
	sync()


func sync() -> void:
	if _free != null:
		_free.set_pressed_no_signal(GameState.cheat_free_travel)
		for i in _events.item_count:
			if String(_events.get_item_metadata(i) if i > 0 else "") == GameState.road.forced:
				_events.select(i)


func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	return row


func _picker(row: Control) -> OptionButton:
	var out := OptionButton.new()
	out.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	out.clip_text = true
	MenuStyle.style_button(out, 15)
	row.add_child(out)
	return out


func _action(row: Control, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	MenuStyle.style_button(button, 15)
	button.pressed.connect(action)
	row.add_child(button)


func _on_free_toggled(on: bool) -> void:
	GameState.cheat_free_travel = on
	said.emit("Viatge lliure " + ("ACTIVAT: tria qualsevol lloc al mapa" if on else "desactivat"))


func _on_discover_all() -> void:
	var fresh := FreeTravel.discover_all()
	said.emit("Ja els tenies tots" if fresh == 0 else "+%d llocs al mapa" % fresh)


func _on_go() -> void:
	var trip := FreeTravel.to_scene(String(_places.get_selected_metadata()))
	if not trip["ok"]:
		said.emit(trip["reason"])
		return
	leaving.emit()
	GameState.modal_open = true
	LoadingScreen.change_scene_to(String(trip["scene_path"]), String(trip["title"]))


func _on_event(index: int) -> void:
	GameState.road.forced = String(_events.get_item_metadata(index)) if index > 0 else ""
	said.emit("Al pròxim viatge passarà el que toqui" if index == 0 else "Tria un destí al mapa [M] o amb el cotxe")


## El tren de La Estación a Puerto Hundido, sense fer la missió.
func _on_train() -> void:
	DialogueManager.set_flag(TrainLine.RUNNING, true)
	GameState.discover_provincial_location(&"puerto_hundido")
	said.emit("El tren ja va: s'hi puja a La Estación (Ciudad Caos) i a Puerto Hundido")


## Posa l'Alcalde a Granada sense fer-lo marxar d'El Raso (això obriria la Successió).
func _on_mayor() -> void:
	DialogueManager.set_flag(GranadaSpawner.FORCED_FLAG, true)
	GameState.discover_provincial_location(&"granada")
	said.emit("L'Alcalde seu davant del Consell, a dalt de tot de Granada")


## Porta el vehicle triat davant del jugador, encara que no el tingui.
func _on_car() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or GameState.current_provincial_location() == &"":
		said.emit("Aquí no hi pot haver cap vehicle: ves a El Raso o a l'entrada d'una capital")
		return
	var id: StringName = _vehicles.get_selected_metadata()
	var place: String = Registry.by_scene(get_tree().current_scene.scene_file_path).id
	var at := player.global_position - player.global_basis.z * CAR_DISTANCE
	var yaw := player.rotation.y + PI * 0.5
	if not GameState.vehicles.grant(id, place, at, yaw):
		GameState.vehicles.park(id, place, at, yaw)
	GameState.vehicles.add_litres(id, float(VehicleCatalog.TYPES[id]["tank"]))
	said.emit("%s: el tens al davant, amb el dipòsit ple" % VehicleCatalog.display_name(id))
