class_name PlayerCrouch
extends RefCounted
## Cos del jugador en ajupir-se: la càpsula de col·lisió s'abaixa (es passa per
## sota de taules i els mobles baixos tapen de debò) i no es torna a posar dret
## si hi ha un sostre massa baix a sobre.

## Alçada de la càpsula ajupit (la càmera hi queda just a dins).
const CROUCH_HEIGHT := 1.15
## Marge perquè la comprovació del sostre no compti el que només es toca.
const HEADROOM_MARGIN := 0.03

var _body: CharacterBody3D
var _shape_node: CollisionShape3D
var _capsule: CapsuleShape3D
var _stand_height := 0.0
var _low := false


func _init(body: CharacterBody3D) -> void:
	_body = body
	_shape_node = body.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if _shape_node == null or not _shape_node.shape is CapsuleShape3D:
		return
	# Còpia pròpia: el recurs de l'escena el comparteixen totes les instàncies.
	_capsule = _shape_node.shape.duplicate() as CapsuleShape3D
	_shape_node.shape = _capsule
	_stand_height = _capsule.height


## Ajusta el cos a la postura demanada. Retorna la postura real: pot continuar
## ajupit si a sobre no hi ha lloc.
func apply(wants_crouch: bool) -> bool:
	if _capsule == null:
		return wants_crouch
	if _low and not wants_crouch and not _has_headroom():
		return true
	if wants_crouch != _low:
		_low = wants_crouch
		_capsule.height = CROUCH_HEIGHT if _low else _stand_height
		# Els peus no es mouen: la càpsula s'escurça per dalt.
		_shape_node.position.y = _capsule.height * 0.5
	return _low


func _has_headroom() -> bool:
	if not _body.is_inside_tree() or _body.collision_mask == 0:
		return true
	var ball := SphereShape3D.new()
	ball.radius = _capsule.radius - HEADROOM_MARGIN
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.transform.origin = _body.global_position \
		+ Vector3.UP * (_stand_height - HEADROOM_MARGIN - ball.radius)
	query.collision_mask = _body.collision_mask
	query.exclude = [_body.get_rid()]
	for hit in _body.get_world_3d().direct_space_state.intersect_shape(query):
		# Una persona o un gos al costat no és un sostre.
		if not hit.get("collider") is CharacterBody3D:
			return false
	return true
