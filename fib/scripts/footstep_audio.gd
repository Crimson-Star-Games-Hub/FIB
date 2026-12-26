class_name FootstepAudio
extends Node
## Passos del jugador. Calcula el ritme segons la velocitat i la postura, tria la
## superfície (metadada `surface` del terra o mapa per escena) i demana el so a
## `AudioDirector`. També reprodueix salt i aterratge.

const WALK_INTERVAL := 0.46
const SPRINT_INTERVAL := 0.30
const CROUCH_INTERVAL := 0.66
const MIN_SPEED := 0.6

## Superfície per defecte de cada escena. Si el terra té la metadada `surface`,
## aquesta té prioritat. Les escenes que no hi són usen `concrete`.
const SCENE_SURFACES := {
	"res://scenes/main.tscn": &"wood",
	"res://scenes/game.tscn": &"concrete",
	"res://scenes/raso.tscn": &"concrete",
	"res://scenes/platja_naufragi.tscn": &"sand",
	"res://scenes/camp_vandals.tscn": &"sand",
	"res://scenes/esglesia.tscn": &"stone",
	"res://scenes/catacumbes.tscn": &"stone",
	"res://scenes/clavegueram.tscn": &"stone",
	"res://scenes/bunker.tscn": &"metal",
	"res://scenes/ajuntament.tscn": &"stone",
	"res://scenes/motel.tscn": &"carpet",
	"res://scenes/casa_raso.tscn": &"wood",
	"res://scenes/fabrica_conserves.tscn": &"metal",
	"res://scenes/fabrica_hierros.tscn": &"metal",
	"res://scenes/fabrica_textiles.tscn": &"wood",
}

var _timer := 0.0
var _player: Node3D


func _ready() -> void:
	_player = get_parent() as Node3D
	_timer = WALK_INTERVAL * 0.5


## Avança el temporitzador de passos. Es pot cridar cada fotograma de física.
func update_steps(delta: float, speed: float, sprinting: bool, crouching: bool, on_floor: bool) -> void:
	if not on_floor or speed < MIN_SPEED:
		_timer = minf(_timer, 0.08)
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = interval_for(speed, sprinting, crouching) * randf_range(0.92, 1.08)
	var audio := _audio()
	if audio != null:
		audio.call("play_footstep", current_surface(), sprinting, crouching)


## Interval entre passes segons la velocitat i la postura.
static func interval_for(speed: float, sprinting: bool, crouching: bool) -> float:
	if crouching:
		return CROUCH_INTERVAL
	if sprinting:
		return SPRINT_INTERVAL
	var t := clampf(speed / 5.0, 0.65, 1.35)
	return WALK_INTERVAL * t


## Superfície del terra sota el jugador. La metadada `surface` del collider
## mana; si no n'hi ha, es tria pel nom de l'escena actual.
func current_surface() -> StringName:
	if _player != null and _player.is_inside_tree():
		var space := _player.get_world_3d().direct_space_state
		var from := _player.global_position + Vector3(0.0, 0.2, 0.0)
		var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.8)
		var exclude: Array[RID] = []
		if _player is CollisionObject3D:
			exclude.append((_player as CollisionObject3D).get_rid())
		query.exclude = exclude
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			var collider = hit.get("collider")
			if collider != null and collider.has_meta("surface"):
				return StringName(String(collider.get_meta("surface")))
	return surface_for_scene(_current_scene_path())


static func surface_for_scene(scene_path: String) -> StringName:
	var surface: StringName = SCENE_SURFACES.get(scene_path, &"concrete")
	return surface


func play_jump() -> void:
	var audio := _audio()
	if audio != null:
		audio.call("play_jump", current_surface())


func play_landing() -> void:
	var audio := _audio()
	if audio != null:
		audio.call("play_landing")


func _current_scene_path() -> String:
	if not is_inside_tree():
		return ""
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return ""
	return tree.current_scene.scene_file_path


func _audio() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("AudioDirector")
