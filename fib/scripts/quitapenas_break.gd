class_name QuitapenasBreak
extends Node3D
## Animació curta de trencament de la Quitapenas.
##
## Quan el roll diu que l'arma es trenca o s'esmicola, no apareix un cargol de
## cop: primer es veuen uns quants fragments de metall i el cargol sortint
## disparats des del punt d'impacte. Al cap d'un moment els fragments es
## redueixen i, si l'impacte era un trencament, apareix el material recuperable
## a terra.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
## El projecte crida aquest script amb `preload`, de manera que no depèn del
## registre global de `class_name` (que en mode headless pot no estar generat).
const SELF_PATH := "res://scripts/quitapenas_break.gd"

const GRAVITY := 9.5
const MIN_SPEED := 1.3
const MAX_SPEED := 2.7
const SPIN_SPEED := 8.0
const SHRINK_TIME := 0.14


## Crea l'efecte en un punt del món. `with_loot` ha de ser fals quan el botí
## el gestiona un altre sistema (per exemple, l'enemic en morir).
static func spawn(
	parent: Node,
	world_pos: Vector3,
	result: Dictionary,
	with_loot: bool = true,
) -> Node3D:
	if parent == null:
		return null
	var script := load(SELF_PATH) as GDScript
	if script == null:
		return null
	var effect = script.new()
	effect.result = result.duplicate(true)
	effect.spawn_loot = with_loot
	parent.add_child(effect)
	effect.global_position = world_pos
	return effect

## Programa l'aparició del botí d'una arma trencada al cap d'un temps, sense
## necessitat de mantenir viu l'efecte de fragments (per exemple, al cadàver
## d'un enemic que ha mort just després de l'impacte).
static func schedule_loot(
	parent: Node,
	world_pos: Vector3,
	result: Dictionary,
	tree: SceneTree,
	delay: float,
	index_offset: int = 0,
) -> void:
	if parent == null or tree == null:
		return
	var timer := tree.create_timer(maxf(0.01, delay))
	# Captura l'identificador i no el node: es pot haver canviat d'escena.
	var parent_id := parent.get_instance_id()
	timer.timeout.connect(func() -> void:
		var target := instance_from_id(parent_id) as Node
		if target == null or not target.is_inside_tree():
			return
		spawn_loot_now(target, world_pos, result, index_offset)
	)


## Deixa els materials al món ara mateix. Separar-ho de `schedule_loot` permet
## provar el botí sense esperar el temporitzador.
static func spawn_loot_now(
	parent: Node,
	world_pos: Vector3,
	result: Dictionary,
	index_offset: int = 0,
	require_ground: bool = true,
) -> int:
	if parent == null:
		return index_offset
	var index := index_offset
	for entry in Quitapenas.drop_entries(result):
		ItemPickup.spawn_drop(
			parent, world_pos,
			StringName(entry.get("id", &"")),
			int(entry.get("count", 1)),
			index,
			require_ground
		)
		index += 1
	return index


var result: Dictionary = {}
var spawn_loot := true

var _elapsed := 0.0
var _loot_spawned := false
var _finished := false
var _pieces: Array[Node3D] = []
var _velocities: Array[Vector3] = []
var _spins: Array[Vector3] = []


func _ready() -> void:
	_build_pieces()


func _physics_process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta
	for i in range(_pieces.size()):
		var piece := _pieces[i]
		_velocities[i].y -= GRAVITY * delta
		piece.position += _velocities[i] * delta
		piece.rotation += _spins[i] * delta
	if not _loot_spawned and _elapsed >= Quitapenas.BREAK_LOOT_DELAY:
		_loot_spawned = true
		_spawn_loot()
	if _elapsed >= Quitapenas.BREAK_ANIM_TIME:
		_finished = true
		_shrink_and_free()


func _build_pieces() -> void:
	var rust := MaterialFactoryScript.make_material(
		Color(0.30, 0.16, 0.08), 0.88, 0.55, 0.8, 4.0, 711
	)
	var steel := MaterialFactoryScript.make_material(
		Color(0.46, 0.47, 0.49), 0.42, 0.92, 0.5, 2.2, 712
	)
	var rope := MaterialFactoryScript.make_material(
		Color(0.28, 0.20, 0.11), 0.98, 0.0, 0.9, 5.0, 713
	)

	# Dos trossos de la barra de metall.
	_add_piece(_box(Vector3(0.18, 0.035, 0.035)), rust,
		Vector3(-0.03, 0.02, 0.0), Vector3(-0.8, 0.35, 0.0))
	_add_piece(_box(Vector3(0.12, 0.030, 0.030)), rust,
		Vector3(0.04, 0.01, 0.02), Vector3(0.9, 0.25, -0.4))
	# El cargol surt disparat: no apareix quiet com un objecte de terra.
	var screw := Node3D.new()
	screw.position = Vector3(0.02, 0.03, 0.0)
	var shaft := MeshInstance3D.new()
	shaft.mesh = _cyl(0.014, 0.014, 0.17)
	shaft.rotation.z = deg_to_rad(90.0)
	shaft.material_override = steel
	screw.add_child(shaft)
	var head := MeshInstance3D.new()
	head.mesh = _cyl(0.040, 0.040, 0.030, 6)
	head.position.x = 0.09
	head.rotation.z = deg_to_rad(90.0)
	head.material_override = steel
	screw.add_child(head)
	add_child(screw)
	_pieces.append(screw)
	_velocities.append(_random_velocity())
	_spins.append(_random_spin())
	# Un tros de corda.
	_add_piece(_box(Vector3(0.07, 0.025, 0.025)), rope,
		Vector3(0.0, 0.01, -0.02), Vector3(0.3, 0.9, 0.2))


func _add_piece(
	mesh: Mesh,
	mat: Material,
	pos: Vector3,
	base_velocity: Vector3,
) -> void:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.material_override = mat
	piece.position = pos
	add_child(piece)
	_pieces.append(piece)
	_velocities.append(base_velocity + _random_velocity() * 0.25)
	_spins.append(_random_spin())


func _random_velocity() -> Vector3:
	var dir := Vector3(
		randf_range(-1.0, 1.0),
		randf_range(0.5, 1.0),
		randf_range(-1.0, 1.0)
	).normalized()
	return dir * randf_range(MIN_SPEED, MAX_SPEED)


func _random_spin() -> Vector3:
	return Vector3(
		randf_range(-SPIN_SPEED, SPIN_SPEED),
		randf_range(-SPIN_SPEED, SPIN_SPEED),
		randf_range(-SPIN_SPEED, SPIN_SPEED)
	)


## Els materials només apareixen després de veure l'esclat i sempre a terra.
func _spawn_loot() -> void:
	if not spawn_loot:
		return
	spawn_loot_now(get_parent(), global_position, result)


func _shrink_and_free() -> void:
	var tw := create_tween()
	tw.set_parallel(true)
	for piece in _pieces:
		if is_instance_valid(piece):
			tw.tween_property(piece, "scale", Vector3.ZERO, SHRINK_TIME)
	tw.chain().tween_callback(queue_free)


func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _cyl(top: float, bottom: float, height: float, segments := 16) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = segments
	return c
