class_name DialogueCamera
extends Node
## Enquadra qui parla mentre dura un diàleg: s'acosta des dels ulls del jugador
## fins a un pla mitjà, amb el cap per sobre del panell, i després torna.
##
## Fa servir una càmera pròpia: la del jugador no es mou, i tot el que en
## depèn (mirada, armes, distàncies) continua igual.

## Distància del pla mitjà. Si el jugador és més a prop, la càmera no s'hi
## enganxa: mai no baixa de MIN_DISTANCE del cap, o la cara omple la pantalla.
const SHOT_DISTANCE := 1.25
const MIN_DISTANCE := 1.05
const SHOT_FOV := 42.0
## Desplaçament lateral, perquè no quedi un retrat de carnet.
const SIDE_OFFSET := 0.16
## El centre del pla queda per sota del cap: així la cara surt al terç de dalt.
const AIM_DROP := 0.2
const EYE_RISE := 0.04
const HEAD_FALLBACK := 1.6
const WALL_MARGIN := 0.18
const MOVE_TIME := 0.7
const RETURN_TIME := 0.35
## Més lluny que això, qui parla no és davant del jugador (veus, records...).
const MAX_SPEAKER_DISTANCE := 7.0

var _camera: Camera3D
var _player_camera: Camera3D
var _speaker: Node3D
var _tween: Tween
var _from := Transform3D.IDENTITY
var _from_fov := 75.0
var _blend := 0.0


func _init() -> void:
	name = "CameraDialeg"


## Comença a enquadrar l'NPC del diàleg. Retorna fals si no n'hi ha cap a prop.
func frame_speaker(npc_id: StringName, npc_name: String) -> bool:
	if not is_inside_tree():
		return false
	var current := _current_player_camera()
	if current == null:
		return false
	var speaker := find_speaker(npc_id, npc_name, current.global_position)
	if speaker == null:
		return false
	_speaker = speaker
	_player_camera = current
	if _camera == null:
		_camera = Camera3D.new()
		_camera.cull_mask = 0xFFFFF & ~WeaponViewmodel.VIEWMODEL_LAYER_BIT
		add_child(_camera)
	_camera.near = current.near
	_camera.far = current.far
	_camera.attributes = current.attributes
	_camera.environment = current.environment
	_from = current.global_transform
	_from_fov = current.fov
	_move_to(1.0, MOVE_TIME)
	_camera.make_current()
	_place()
	return true


## Torna a la vista del jugador.
func release() -> void:
	if _speaker == null and _blend <= 0.0:
		return
	_move_to(0.0, RETURN_TIME)
	if _tween != null:
		_tween.tween_callback(_finish)
	else:
		_finish()


func is_framing() -> bool:
	return _camera != null and _camera.current


func _finish() -> void:
	_speaker = null
	_blend = 0.0
	if is_instance_valid(_player_camera) and is_framing():
		_player_camera.make_current()


## Amb «Moviment reduït» el canvi de pla és un tall, sense recorregut.
func _move_to(target: float, time: float) -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	if GameSettings.access[&"reduced_motion"]:
		_blend = target
		return
	_tween = create_tween()
	_tween.tween_property(self, "_blend", target, time) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


func _process(_delta: float) -> void:
	if is_framing():
		_place()


func _place() -> void:
	if is_instance_valid(_player_camera):
		_from = _player_camera.global_transform
		_from_fov = _player_camera.fov
	if not is_instance_valid(_speaker):
		_camera.global_transform = _from
		_camera.fov = _from_fov
		return
	var shot := shot_for(head_position(_speaker), _from.origin)
	shot.origin = _clear_of_walls(head_position(_speaker), shot.origin)
	_camera.global_transform = _from.interpolate_with(shot, _blend)
	_camera.fov = lerpf(_from_fov, SHOT_FOV, _blend)


## Pla mitjà d'un cap vist des d'on és el jugador.
static func shot_for(head: Vector3, eye: Vector3) -> Transform3D:
	var away := Vector3(eye.x - head.x, 0.0, eye.z - head.z)
	var gap := away.length()
	away = away / gap if gap > 0.05 else Vector3.BACK
	var side := Vector3.UP.cross(away)
	var pos := head + away * clampf(gap, MIN_DISTANCE, SHOT_DISTANCE) \
		+ side * SIDE_OFFSET + Vector3.UP * EYE_RISE
	return Transform3D(Basis.IDENTITY, pos).looking_at(head + Vector3.DOWN * AIM_DROP, Vector3.UP)


## Si entre el cap i la càmera hi ha una paret, la càmera es queda a davant.
func _clear_of_walls(head: Vector3, pos: Vector3) -> Vector3:
	var query := PhysicsRayQueryParameters3D.create(head, pos)
	var skip: Array[RID] = []
	for body in [_speaker, get_tree().get_first_node_in_group("player")]:
		if body is CollisionObject3D:
			skip.append((body as CollisionObject3D).get_rid())
	query.exclude = skip
	var hit := _camera.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return pos
	var way := (pos - head).normalized()
	# Mai més a prop de MIN_DISTANCE del cap: una paret o un pal molt a prop
	# de qui parla no han de convertir el pla en un primeríssim pla.
	var reach := head.distance_to(hit.position) - WALL_MARGIN
	return head + way * clampf(reach, MIN_DISTANCE, head.distance_to(pos))


## L'NPC viu més proper que correspon al diàleg.
func find_speaker(npc_id: StringName, npc_name: String, near: Vector3) -> Node3D:
	var best: Node3D = null
	var best_distance := MAX_SPEAKER_DISTANCE
	for node in get_tree().get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or npc._dead or not npc.is_visible_in_tree():
			continue
		if not ((npc_id != &"" and npc.dialogue_id == npc_id)
				or (npc_name != "" and npc.display_name == npc_name)):
			continue
		var distance := npc.global_position.distance_to(near)
		if distance < best_distance:
			best = npc
			best_distance = distance
	return best


## Posició del cap: surt de l'esquelet, així també val per a qui seu.
static func head_position(speaker: Node3D) -> Vector3:
	for node in speaker.find_children("*", "Skeleton3D", true, false):
		var skeleton := node as Skeleton3D
		for i in skeleton.get_bone_count():
			if skeleton.get_bone_name(i).to_lower().ends_with("head"):
				return skeleton.global_transform * skeleton.get_bone_global_pose(i).origin \
					+ Vector3.UP * 0.08
	return speaker.global_position + Vector3.UP * HEAD_FALLBACK


func _current_player_camera() -> Camera3D:
	if is_framing() and is_instance_valid(_player_camera):
		return _player_camera
	return get_viewport().get_camera_3d()
