class_name RoadEnd
extends Area3D
## Un cap de l'escena de carretera. A peu se'n surt caminant: pel nord es continua (encara que quedi algú
## viu) i pel sud es fa mitja volta. Amb vehicle o amb la caravana cal tornar-hi.

const HEIGHT := 6.0
const DEPTH := 2.0
const BEHIND := {
	Journey.VEHICLE: "EL COTXE S'HA QUEDAT ENRERE",
	Journey.CARAVAN: "EL CAMIÓ S'HA QUEDAT ENRERE",
}

var encounter: RoadEncounter
var north := false


func setup(z: float, width: float, for_encounter: RoadEncounter) -> void:
	name = "CapNord" if z < 0.0 else "CapSud"
	north = z < 0.0
	encounter = for_encounter
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(width, HEIGHT, DEPTH)
	shape.shape = box
	add_child(shape)
	position = Vector3(0.0, HEIGHT * 0.5 - 0.5, z)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	var journey := GameState.road.journey
	if not body.is_in_group("player") or GameState.modal_open or GameState.is_dead() or journey == null:
		return
	if journey.kind() != Journey.WALK:
		get_tree().call_group("hud", "show_feedback", BEHIND[journey.kind()], "system")
	elif north:
		get_tree().call_group("hud", "leave_road", "next" if encounter.is_clear() else "next_pass")
	else:
		get_tree().call_group("hud", "open_roadside", encounter.is_clear())
