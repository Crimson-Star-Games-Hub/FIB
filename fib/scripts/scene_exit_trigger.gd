extends Area3D
## **Sortida d'escena automàtica**: en lloc d'una porta que s'ha de mirar i
## prémer [E], el canvi es fa només travessant el passadís.
##
## El portal de El Raso i el capdamunt del camí de la platja el fan servir per
##què el viatge entre les dues escenes sigui continu i no demani cap acció al
## jugador. El node es col·loca amb la mida i la posició del pas; `_ready`
## crea la forma de col·lisió i connecta `body_entered`.
##
## Igual que `Door`, desa l'arribada a `GameState.pending_arrival` abans de
## carregar l'escena, de manera que la destinació col·loca el jugador amb
## `SceneTransitions.apply_pending_arrival()`.

## Escena de destí.
@export var scene_path: String = ""
## Títol que mostra la pantalla de càrrega.
@export var transition_title: String = ""
## Identificador d'arribada de `scripts/scene_transitions.gd`.
@export var arrival_id: StringName = &""
## Mida de la caixa de detecció (ample, alt, fons).
@export var size: Vector3 = Vector3(4.0, 3.0, 2.0)
## Si no és buit, la sortida només s'activa quan aquest flag de
## `DialogueManager` és cert (portes i camins que es tanquen fins a un
## esdeveniment de la història).
@export var required_flag: StringName = &""

var _busy := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if _busy or scene_path.is_empty():
		return
	if not body.is_in_group("player"):
		return
	if GameState.modal_open or GameState.is_dead():
		return
	if required_flag != &"":
		var dm := get_node_or_null("/root/DialogueManager")
		if dm == null or not bool(dm.get_flag(String(required_flag), false)):
			return
	_busy = true
	if arrival_id != &"":
		GameState.set_pending_arrival(arrival_id)
	GameState.modal_open = true
	LoadingScreen.change_scene_to(scene_path, transition_title)
