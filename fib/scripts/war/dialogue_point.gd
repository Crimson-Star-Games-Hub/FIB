class_name DialoguePoint
extends LookTarget
## Una cosa del món que s'examina amb [E] i obre un diàleg narrat: un quadre de
## maniobra, un rastre, un sac obert. Hi és només mentre es compleix
## `condition` (el mateix format que als diàlegs), i es torna a mirar cada cop
## que canvia un flag.

var dialogue_id: StringName = &""
var condition: Dictionary = {}


static func place(parent: Node3D, at: Vector3, text: String, dialogue: StringName,
		p_condition := {}, look := Vector3(0.0, 0.9, 0.0)) -> DialoguePoint:
	var out := DialoguePoint.new()
	out.name = "Punt_%s" % dialogue
	out.prompt = text
	out.dialogue_id = dialogue
	out.condition = p_condition
	out.position = at
	out.look_center = look
	out.look_half = Vector3(0.3, 0.3, 0.3)
	out.prompt_height = look.y + 0.55
	parent.add_child(out)
	return out


func _ready() -> void:
	super()
	DialogueManager.flag_changed.connect(_on_flag_changed)
	_refresh()


func _on_flag_changed(_flag: String, _value: Variant) -> void:
	_refresh()


func _refresh() -> void:
	visible = condition.is_empty() or DialogueManager.check_condition(condition)


func interaction_score(cam: Camera3D) -> float:
	return super(cam) if visible else -1.0


func interact() -> void:
	if visible:
		DialogueManager.start_dialogue(dialogue_id, "")
