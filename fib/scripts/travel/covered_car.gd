class_name CoveredCar
extends LookTarget
## El cotxe tapat d'en Paco (missió «Sota la lona»). [E] obre el diàleg narrat `cotxe_lona`, on s'aixeca la
## lona i es munten les peces. Quan el cotxe ja és del jugador, `VehicleYard` hi posa el de veritat.

const DIALOGUE_ID := &"cotxe_lona"
const UNCOVERED_FLAG := "cotxe_destapat"
const COVERED_MODEL := "RV_CarCovered"
## La lona es va fer per a un cotxe més gros.
const COVERED_SCALE := 0.95
const VEHICLE := VehicleCatalog.UTILITARI

var _model: Node3D


func _init() -> void:
	name = "CotxeTapat"
	var found: Dictionary = VehicleCatalog.TYPES[VEHICLE]["found"]
	position = found["position"]
	rotation.y = found["yaw"]
	look_center = Vector3(0.0, 0.7, 0.0)
	look_half = Vector3(0.6, 0.45, 1.6)
	prompt_height = 1.7
	reach = 3.4


func _ready() -> void:
	super()
	DialogueManager.flag_changed.connect(_on_flag_changed)
	GameState.vehicles.moved.connect(_refresh)
	_refresh()


func _on_flag_changed(flag: String, _value: Variant) -> void:
	if flag == UNCOVERED_FLAG:
		_refresh()


func _refresh() -> void:
	if _model != null:
		remove_child(_model)
		_model.queue_free()
		_model = null
	if GameState.vehicles.has(VEHICLE):
		queue_free()
		return
	var uncovered := bool(DialogueManager.get_flag(UNCOVERED_FLAG, false))
	_prompt.text = "Mirar el cotxe [E]" if uncovered else "Mirar sota la lona [E]"
	_model = ReservaAssets.spawn(self, String(VehicleCatalog.TYPES[VEHICLE]["model"]) if uncovered else COVERED_MODEL,
		Vector3.ZERO, 0.0, 1.0 if uncovered else COVERED_SCALE, true)
	_model.set_meta(StaticBatcher.DYNAMIC_META, true)


func interact() -> void:
	DialogueManager.start_dialogue(DIALOGUE_ID, "")
