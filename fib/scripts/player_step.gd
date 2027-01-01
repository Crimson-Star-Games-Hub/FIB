class_name PlayerStep
extends RefCounted
## Troba l'esglaó que hi ha davant d'un cos que camina i en mesura l'alçada.
##
## Abans es buscava amb un raig a 15 cm del terra: un graó de 12 cm passava per sota del
## raig, i la càpsula tampoc no hi pujava sola (el contacte fa més de 45°). Ara es mou la
## càpsula sencera: cap graó, per baix que sigui, no obliga a saltar.

## Distància endavant on es busca l'obstacle.
const LOOK := 0.22
## Per sota d'això la càpsula ja hi puja sola.
const MIN_HEIGHT := 0.03
## Inclinació màxima del pla de dalt de l'esglaó (component vertical de la normal).
const FLAT := 0.7
## Marge per quedar just per sobre del graó.
const CLEARANCE := 0.03
## Mig pas amb què es mira si el terra fa un salt: una rampa de 45° no arriba a `MIN_HEIGHT`.
const EDGE := 0.012


## Alçada que ha de pujar `body` per superar l'esglaó que té en direcció `dir`, o 0 si
## no n'hi ha cap, si és més alt que `max_height` o si a dalt no hi cap.
static func height(body: CharacterBody3D, dir: Vector3, max_height: float) -> float:
	var fwd := Vector3(dir.x, 0.0, dir.z).normalized()
	if fwd == Vector3.ZERO:
		return 0.0
	var from := body.global_transform
	var hit := KinematicCollision3D.new()
	if not body.test_move(from, fwd * LOOK, hit):
		return 0.0
	# Una rampa que es pot caminar no és cap esglaó. Però la càpsula toca un graó de menys de 10 cm
	# amb la mateixa inclinació que una rampa: si el terra hi fa un salt, és un graó.
	if hit.get_normal().angle_to(Vector3.UP) <= body.floor_max_angle and not _jumps(body, hit.get_position(), fwd, max_height):
		return 0.0
	if hit.get_collider() is CharacterBody3D:
		return 0.0
	var up := Vector3.UP * (max_height + CLEARANCE)
	if body.test_move(from, up):
		return 0.0
	var high := from.translated(up)
	if body.test_move(high, fwd * LOOK):
		return 0.0
	var top := _top(body, hit.get_position(), fwd, max_height)
	return top + CLEARANCE if top > MIN_HEIGHT else 0.0


## Diu si el terra puja de cop al punt de contacte.
static func _jumps(body: CharacterBody3D, contact: Vector3, fwd: Vector3, max_height: float) -> bool:
	var before := _ground(body, contact - fwd * EDGE, max_height)
	var after := _ground(body, contact + fwd * EDGE, max_height)
	return not before.is_empty() and not after.is_empty() and float(after["position"].y) - float(before["position"].y) > MIN_HEIGHT


static func _ground(body: CharacterBody3D, at: Vector3, max_height: float) -> Dictionary:
	var foot := body.global_position.y
	var ray := PhysicsRayQueryParameters3D.create(
		Vector3(at.x, foot + max_height + CLEARANCE, at.z), Vector3(at.x, foot - 0.1, at.z),
		body.collision_mask, [body.get_rid()])
	return body.get_world_3d().direct_space_state.intersect_ray(ray)


## Alçada del pla de dalt, mesurada una mica més enllà del punt de contacte.
static func _top(body: CharacterBody3D, contact: Vector3, fwd: Vector3, max_height: float) -> float:
	for reach: float in [0.03, 0.10, 0.2]:
		var hit := _ground(body, contact + fwd * reach, max_height)
		if not hit.is_empty() and (hit["normal"] as Vector3).y >= FLAT:
			return (hit["position"] as Vector3).y - body.global_position.y
	return 0.0
