class_name RestBed
extends Node3D
## Llit on el jugador pot dormir [E]. Obre el diàleg `llit`, que ofereix fins
## quan. No té malla pròpia: es posa sobre la peça hero del llit.

const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
const DIALOGUE_ID := &"llit"
const LOOK_MIN_DOT := 0.75
const REACH := 2.2
## Alçada del matalàs, on s'ha de mirar.
const MATTRESS_Y := 0.6

var _player_nearby := false
var _prompt: Label3D


func _ready() -> void:
	add_to_group("interaction_targets")
	_prompt = Label3D.new()
	_prompt.text = "Dormir [E]"
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position.y = MATTRESS_Y + 0.6
	_prompt.visible = false
	add_child(_prompt)
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = REACH
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_set_nearby.bind(true))
	area.body_exited.connect(_set_nearby.bind(false))
	add_child(area)


func _set_nearby(body: Node3D, nearby: bool) -> void:
	if body.is_in_group("player"):
		_player_nearby = nearby
		_prompt.visible = nearby


func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby:
		return -1.0
	var dot := InteractionAimScript.dot_to(cam, global_position + Vector3.UP * MATTRESS_Y)
	return dot if dot >= LOOK_MIN_DOT else -1.0


func interact() -> void:
	if Rest.is_safe(get_tree()):
		DialogueManager.start_dialogue(DIALOGUE_ID, "")
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.show_feedback("AMB PERILL A PROP NO ES POT DORMIR")
