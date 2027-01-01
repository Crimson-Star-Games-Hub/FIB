class_name StrandedVehicle
extends LookTarget
## Vehicle espatllat que el jugador pot fer seu muntant-hi peces. [E] obre el diàleg narrat del camp
## `found.dialogue` del catàleg, que acaba amb l'efecte `give_vehicle`; aleshores `VehicleYard`, que és qui
## els crea, hi posa el de veritat al mateix lloc.

const LOOK_MARGIN := 0.2

var vehicle: StringName
var _model: Node3D


func setup(id: StringName) -> void:
	vehicle = id
	name = "Espatllat_%s" % id
	var found: Dictionary = VehicleCatalog.TYPES[id]["found"]
	position = found["position"]
	rotation.y = found["yaw"]
	var half := _size_of(String(VehicleCatalog.TYPES[id]["model"])) * 0.5
	look_center = Vector3(0.0, half.y, 0.0)
	look_half = half - Vector3.ONE * LOOK_MARGIN
	prompt_height = half.y * 2.0 + 0.25
	reach = half.z + 1.6


func _ready() -> void:
	super()
	GameState.vehicles.moved.connect(_refresh)
	_refresh()


func _refresh() -> void:
	if _model != null:
		remove_child(_model)
		_model.queue_free()
		_model = null
	if GameState.vehicles.has(vehicle):
		queue_free()
		return
	_prompt.text = _label()
	_model = ReservaAssets.spawn(self, _model_name(), Vector3.ZERO, 0.0, _model_scale(), true)
	_model.set_meta(StaticBatcher.DYNAMIC_META, true)


func _label() -> String:
	return "Mirar el motor [E]"


func _model_name() -> String:
	return String(VehicleCatalog.TYPES[vehicle]["model"])


func _model_scale() -> float:
	return 1.0


func interact() -> void:
	DialogueManager.start_dialogue(StringName(String(VehicleCatalog.TYPES[vehicle]["found"]["dialogue"])), "")


static func _size_of(model: String) -> Vector3:
	var size: Array = ReservaAssets.catalog()[model]["mida"]
	return Vector3(size[0], size[1], size[2])
