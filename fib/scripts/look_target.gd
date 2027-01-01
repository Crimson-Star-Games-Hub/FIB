class_name LookTarget
extends Node3D
## Punt del món que s'activa mirant-lo de prop i prement [E]: rètol flotant, àrea de detecció i puntuació per
## a `InteractionManager`. Qui n'hereta només ha d'omplir els camps abans d'entrar a l'arbre i escriure
## `interact()`. El fan servir els llits i els vehicles.

const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
const PROMPT_COLOR := Color(0.83, 0.65, 0.25)
const PROMPT_SIZE := 22

var prompt := ""
## Centre del que s'ha de mirar i mitja mida, en coordenades locals. Mida zero: un sol punt.
var look_center := Vector3.ZERO
var look_half := Vector3.ZERO
## Alçada del rètol.
var prompt_height := 1.2
## Distància a què ja es pot activar.
var reach := 2.2
var min_dot := 0.75

var _player_nearby := false
var _prompt: Label3D


func _ready() -> void:
	add_to_group("interaction_targets")
	_prompt = Label3D.new()
	_prompt.text = prompt
	_prompt.font_size = PROMPT_SIZE
	_prompt.modulate = PROMPT_COLOR
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(look_center.x, prompt_height, look_center.z)
	_prompt.visible = false
	add_child(_prompt)
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	area.position = Vector3(look_center.x, 0.0, look_center.z)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = reach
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
	var counts := Vector3i.ONE if look_half == Vector3.ZERO else Vector3i(3, 3, 5)
	var dot := InteractionAimScript.best_grid_dot(cam, global_transform, look_center - look_half, look_center + look_half, counts)
	return dot if dot >= min_dot else -1.0


func interact() -> void:
	pass


## Avís curt al HUD.
func say(text: String, kind := "system") -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)
