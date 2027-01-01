class_name CoveredCar
extends StrandedVehicle
## El cotxe tapat d'en Paco (missió «Sota la lona»): un vehicle espatllat que, a més, té una lona al damunt.
## El diàleg narrat `cotxe_lona` és on s'aixeca i on es munten les peces.

const UNCOVERED_FLAG := "cotxe_destapat"
const COVERED_MODEL := "RV_CarCovered"
## La lona es va fer per a un cotxe més gros.
const COVERED_SCALE := 0.95


func _init() -> void:
	setup(VehicleCatalog.UTILITARI)
	name = "CotxeTapat"
	look_center = Vector3(0.0, 0.7, 0.0)
	look_half = Vector3(0.6, 0.45, 1.6)
	prompt_height = 1.7
	reach = 3.4


func _ready() -> void:
	super()
	DialogueManager.flag_changed.connect(_on_flag_changed)


func _on_flag_changed(flag: String, _value: Variant) -> void:
	if flag == UNCOVERED_FLAG:
		_refresh()


func _is_uncovered() -> bool:
	return bool(DialogueManager.get_flag(UNCOVERED_FLAG, false))


func _label() -> String:
	return "Mirar el cotxe [E]" if _is_uncovered() else "Mirar sota la lona [E]"


func _model_name() -> String:
	return super() if _is_uncovered() else COVERED_MODEL


func _model_scale() -> float:
	return 1.0 if _is_uncovered() else COVERED_SCALE
