class_name RoadBoarding
extends LookTarget
## Cabina del camió de la caravana en una escorta: [E] per seguir el viatge o fer-lo recular.

var encounter: RoadEncounter
var truck: RoadTruck


func _ready() -> void:
	prompt = "Pujar al camió [E]"
	look_center = Vector3(0.0, 1.6, 1.0)
	look_half = Vector3(1.2, 1.0, 2.8)
	prompt_height = 3.0
	reach = 5.0
	super()


func interact() -> void:
	if not truck.is_dead():
		get_tree().call_group("hud", "open_roadside", encounter.is_clear())
