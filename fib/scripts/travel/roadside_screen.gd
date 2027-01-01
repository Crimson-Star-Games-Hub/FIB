class_name RoadsideScreen
extends Control
## Panell de la vora de la carretera: seguir el viatge si ja és lliure, fer mitja volta, obrir el maleter o
## quedar-s'hi. L'obren el cotxe, el camió i els dos caps de l'escena (`road_scene.gd`).

signal closed
## Se'n va. `exit` és una de les sortides de `Journey.EXITS`.
signal left(exit: String)
signal trunk_requested(vehicle: StringName)

const FREE_TEXT := {
	Journey.VEHICLE: "No es mou res, ni a l'asfalt ni a les mates. El cotxe encara és calent.",
	Journey.CARAVAN: "Ja no dispara ningú. El traginer compta forats a la caixa del camió i, per primera vegada, no en dona la culpa a ningú.",
	Journey.WALK: "Darrere teu no et segueix ningú. Davant, la carretera continua com si res.",
}
## En un lloc que no barra el pas (una botiga, una gasolinera).
const PLACE_TEXT := "El camí continua on el vas deixar. Aquí la gent mira qui se'n va amb la mateixa atenció que qui arriba."
const BLOCKED_TEXT := "Encara hi ha qui no et vol deixar passar."

var _panel: ChoicePanel


func _ready() -> void:
	name = "RoadsideScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	_panel = ChoicePanel.new()
	add_child(_panel)


## `free`: ja no queda cap enemic.
func open_for(free: bool) -> void:
	var journey := GameState.road.journey
	var kind := journey.kind()
	visible = true
	var free_text: String = PLACE_TEXT if TravelEvents.type_of(journey.road["event"]) == TravelEvents.PLACE else FREE_TEXT[kind]
	_panel.open("A la carretera", free_text if free else BLOCKED_TEXT)
	if free:
		_panel.add_choice("Seguir el viatge.", left.emit.bind("next"))
	else:
		_panel.add_choice(turn_label(journey), left.emit.bind("next_turn"))
	if kind == Journey.VEHICLE:
		_panel.add_choice("Obrir el maleter.", trunk_requested.emit.bind(journey.mode))
	_panel.add_choice("Quedar-t'hi.", closed.emit)
	_panel.focus_first()


## Què costa fer mitja volta: ho diu el node on porta.
static func turn_label(journey: Journey) -> String:
	var event: Dictionary = TravelEvents.all()[journey.road["event"]]
	var node: Dictionary = event["nodes"][journey.road["next_turn"]]
	return TravelEvents.choice_label({"label": "Fer mitja volta.", "effects": node.get("effects", [])})


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
	elif event is InputEventKey and event.pressed and not event.is_echo():
		get_viewport().set_input_as_handled()
		_panel.press_number(event)
