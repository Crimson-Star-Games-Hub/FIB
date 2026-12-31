class_name BuildStation
extends Node3D
## Carro d'eines d'una zona de construcció: s'hi interactua per començar a
## construir. És l'única entrada amb comandament, que no té cap botó lliure.

const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
const REACH := 2.2
const LOOK_MIN_DOT := 0.8
const LOOK_Y := 0.7
const PROMPT_Y := 1.35

var zone: BuildZone
var _player_nearby := false
var _prompt: Label3D


static func create(parent: Node, target: BuildZone, pos: Vector3, yaw_deg: float) -> BuildStation:
	var station := BuildStation.new()
	station.name = "CarroConstruccio"
	station.zone = target
	station.position = pos
	station.rotation_degrees.y = yaw_deg
	station.set_meta(StaticBatcher.KEEP_META, true)
	parent.add_child(station)
	return station


func _ready() -> void:
	add_to_group("interaction_targets")
	var model := BrutalistAssets.spawn_clavegueram(self, "tool_cart", Vector3.ZERO, 0.0, 1.0, true)
	if model != null:
		# Aquí el carro és per construir: no s'hi busca botí.
		for loot in model.find_children("*", "LootContainer", false, false):
			loot.free()
	_prompt = Label3D.new()
	_prompt.text = "Construir [E]"
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position.y = PROMPT_Y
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
	if not _player_nearby or GameState.build_mode:
		return -1.0
	var dot := InteractionAimScript.dot_to(cam, to_global(Vector3.UP * LOOK_Y))
	return dot if dot >= LOOK_MIN_DOT else -1.0


func interact() -> void:
	if zone != null and zone.mode != null:
		zone.mode.enter()
