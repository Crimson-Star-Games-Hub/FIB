class_name RestBed
extends LookTarget
## Llit on el jugador pot dormir [E]. Obre el diàleg `llit`, que ofereix fins
## quan. No té malla pròpia: es posa sobre la peça hero del llit.

const DIALOGUE_ID := &"llit"
## Alçada del matalàs, on s'ha de mirar.
const MATTRESS_Y := 0.6


func _init() -> void:
	prompt = "Dormir [E]"
	look_center.y = MATTRESS_Y
	prompt_height = MATTRESS_Y + 0.6


func interact() -> void:
	if Rest.is_safe(get_tree()):
		DialogueManager.start_dialogue(DIALOGUE_ID, "")
	else:
		say("AMB PERILL A PROP NO ES POT DORMIR")
