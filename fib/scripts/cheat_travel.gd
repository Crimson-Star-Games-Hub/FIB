class_name CheatTravel
extends VBoxContainer
## Bloc «Llocs i viatges» del menú de trampes: viatge lliure des del mapa, descobrir tots els llocs, saltar a
## qualsevol escena i tenir el cotxe aquí mateix amb el dipòsit ple.

## Text per a la línia d'estat del menú.
signal said(text: String)
## S'està a punt de canviar d'escena: el menú s'ha de tancar.
signal leaving

const Registry := preload("res://scripts/locations/location_registry.gd")
## Distància (m) del jugador a què apareix el cotxe.
const CAR_DISTANCE := 3.6

var _free: CheckButton
var _places: OptionButton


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
	_places = OptionButton.new()
	_places.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_places.clip_text = true
	MenuStyle.style_button(_places, 15)
	for def in FreeTravel.scenes():
		_places.add_item(FreeTravel.scene_name(def))
		_places.set_item_metadata(_places.item_count - 1, def.id)
	second.add_child(_places)
	_action(second, "ANAR-HI", _on_go)
	_action(second, "COTXE AQUÍ, PLE", _on_car)
	sync()


func sync() -> void:
	if _free != null:
		_free.set_pressed_no_signal(GameState.cheat_free_travel)


func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	return row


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


## Porta l'utilitari davant del jugador, encara que no el tingui.
func _on_car() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or GameState.current_provincial_location() == &"":
		said.emit("Aquí no hi pot haver el cotxe: ves a El Raso o a l'entrada d'una capital")
		return
	var id := VehicleCatalog.UTILITARI
	var place: String = Registry.by_scene(get_tree().current_scene.scene_file_path).id
	var at := player.global_position - player.global_basis.z * CAR_DISTANCE
	var yaw := player.rotation.y + PI * 0.5
	if not GameState.vehicles.grant(id, place, at, yaw):
		GameState.vehicles.park(id, place, at, yaw)
	GameState.vehicles.add_litres(id, float(VehicleCatalog.TYPES[id]["tank"]))
	said.emit("Tens l'utilitari al davant, amb el dipòsit ple")
