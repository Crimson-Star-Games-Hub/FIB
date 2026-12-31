extends Area3D
## **Porta de camí** d'una ciutat: en lloc de portar a un lloc fix, obre el mapa global perquè
## el jugador triï on va. La posa `maqueta_world.gd` amb les files de `SORTIDES` que diuen `"mapa"`.
##
## En travessar-la fa un pas enrere: si es tanca el mapa sense viatjar, el jugador es queda a dins de
## la ciutat i la porta no es torna a disparar fins que hi torni a caminar.

const STEP_BACK := 1.6
const COOLDOWN := 0.8

@export var size := Vector3(6.0, 4.0, 1.4)

var _ready_at := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player") or GameState.modal_open or GameState.is_dead():
		return
	var now := Time.get_ticks_msec() * 0.001
	_step_back.call_deferred(body)
	if now < _ready_at:
		return
	_ready_at = now + COOLDOWN
	_open_map.call_deferred()


## Torna el jugador per on venia, que és terreny que acaba de trepitjar.
func _step_back(body: Node3D) -> void:
	var speed: Vector3 = body.get("velocity") if body.get("velocity") is Vector3 else Vector3.ZERO
	var way := Vector3(speed.x, 0.0, speed.z)
	if way.length() < 0.1:
		return
	body.global_position -= way.normalized() * STEP_BACK
	body.set("velocity", Vector3.ZERO)


func _open_map() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("open_travel_map"):
		hud.call("open_travel_map")
