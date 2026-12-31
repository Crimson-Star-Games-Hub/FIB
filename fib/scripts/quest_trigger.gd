class_name QuestTrigger
extends Area3D
## Zona que, en entrar-hi el jugador, notifica el QuestManager que s'ha
## arribat a una àrea (objectiu de tipus "area"). D'un sol ús: un cop
## notificat, es desactiva per no tornar a saltar.

@export var area_id: StringName = &""
@export var radius: float = 3.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1  # detecta el jugador (capa 1)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if area_id.is_empty() or not body.is_in_group("player"):
		return
	var qm := _quest_manager()
	if qm != null:
		qm.notify_area(area_id)
	set_deferred("monitoring", false)  # d'un sol ús


func _quest_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("QuestManager")
