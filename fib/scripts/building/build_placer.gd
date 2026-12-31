class_name BuildPlacer
extends RefCounted
## Decideix on va una peça segons on mira el jugador i si hi cap. Tot són
## càlculs en coordenades de la zona, sense física: el resultat no depèn de si
## les col·lisions ja s'han actualitzat.

## Fins on es pot posar una peça (m, en horitzontal per a les de terra).
const REACH := 5.0
const AIR_REACH := 2.2
const GRID := 0.1
## Les peces d'estructura van sempre a la quadrícula: així encaixen.
const STRUCT_GRID := 0.25
const STRUCT_KIT := &"struct"
## Dues peces d'estructura es poden trepitjar això (el gruix d'un envà) per fer
## cantonada; la que va de través puja un pèl perquè els caps no parpellegin.
const JOINT_DEPTH := 0.16
const JOINT_LIFT := 0.0015
const YAW_STEP := PI / 12.0
## Una superfície aguanta coses si mira prou amunt.
const TOP_NORMAL := 0.7
const WALL_GAP := 0.003
const EDGE_TOLERANCE := 0.02
## Separació entre catifes encavalcades perquè no parpellegin.
const FLAT_LIFT := 0.004
const PLAYER_RADIUS := 0.32
const PLAYER_HEIGHT := 1.7


## Peça que mira el raig (en coordenades de la zona) o null.
static func pick(zone: BuildZone, origin: Vector3, direction: Vector3) -> BuildPiece:
	var hit := _nearest_piece(zone, origin, direction, [], true)
	if hit.is_empty() or float(hit["distance"]) > REACH:
		return null
	return hit["piece"]


## Lloc proposat per a la peça: {"xform": Transform3D, "support": int}.
## `ignore` són els `uid` que no compten (la peça que s'està movent).
static func propose(zone: BuildZone, id: StringName, origin: Vector3, direction: Vector3,
		yaw: float, snap: bool, ignore: Array = []) -> Dictionary:
	match BuildCatalog.entry(id)["mount"]:
		BuildCatalog.MOUNT_WALL:
			return _on_wall(zone, id, origin, direction, snap, ignore)
		BuildCatalog.MOUNT_CEILING:
			return _on_ceiling(zone, id, origin, direction, yaw, snap)
	return _on_floor(zone, id, origin, direction, yaw, snap, ignore)


static func _on_floor(zone: BuildZone, id: StringName, origin: Vector3, direction: Vector3,
		yaw: float, snap: bool, ignore: Array) -> Dictionary:
	var shape := BuildShape.of(id)
	var room := zone.bounds()
	var point := origin + direction * _exit_distance(room, origin, direction)
	var support := 0
	var hit := _nearest_piece(zone, origin, direction, ignore, false)
	if not hit.is_empty() and float(hit["distance"]) < origin.distance_to(point):
		point = hit["position"]
		if (hit["normal"] as Vector3).y >= TOP_NORMAL:
			support = (hit["piece"] as BuildPiece).uid
	if support == 0:
		point.y = 0.0
	var flat := Vector2(point.x - origin.x, point.z - origin.z)
	if flat.length() > REACH:
		flat = flat.normalized() * REACH
		point = Vector3(origin.x + flat.x, 0.0, origin.z + flat.y)
		support = 0

	var basis := Basis(Vector3.UP, yaw)
	var center := shape.aabb.get_center()
	var pos := point - basis * Vector3(center.x, shape.aabb.position.y, center.z)
	var is_struct: bool = BuildCatalog.entry(id)["kit"] == STRUCT_KIT
	if snap or is_struct:
		var step := STRUCT_GRID if is_struct else GRID
		pos.x = snappedf(pos.x, step)
		pos.z = snappedf(pos.z, step)
	var xform := _clamp_inside(Transform3D(basis, pos), shape.aabb, room, false)
	if is_struct and absf(sin(yaw)) > 0.5:
		xform.origin.y += JOINT_LIFT
	if shape.is_flat() and support == 0:
		xform.origin.y += FLAT_LIFT * _flats_under(zone, shape, xform, ignore)
	return {"xform": xform, "support": support}


static func _on_wall(zone: BuildZone, id: StringName, origin: Vector3, direction: Vector3,
		snap: bool, ignore: Array) -> Dictionary:
	var shape := BuildShape.of(id)
	var room := zone.bounds()
	var hit := _wall_hit(room, origin, direction)
	var support := 0
	# Els envans que ha construït el jugador també són parets.
	var piece_hit := _nearest_piece(zone, origin, direction, ignore, false)
	if not piece_hit.is_empty() and float(piece_hit["distance"]) < float(hit["distance"]):
		var piece: BuildPiece = piece_hit["piece"]
		var normal: Vector3 = piece_hit["normal"]
		if BuildCatalog.entry(piece.id)["kit"] == STRUCT_KIT and absf(normal.y) < 0.3:
			var across := piece.basis.z
			across *= signf(across.dot(normal))
			var local := piece.transform.affine_inverse() * (piece_hit["position"] as Vector3)
			# La cara del davant de l'envà, i no el fons d'una junta.
			var box := piece.shape().aabb
			local.z = box.end.z if across.dot(piece.basis.z) > 0.0 else box.position.z
			hit = {"position": piece.transform * local, "normal": across, "distance": 0.0}
			support = piece.uid

	var front := int(BuildCatalog.entry(id)["front"])
	var n: Vector3 = hit["normal"]
	var basis := Basis(Vector3.UP, atan2(n.x, n.z) + (0.0 if front > 0 else PI))
	var target: Vector3 = hit["position"]
	if snap:
		var along := n.cross(Vector3.UP)
		var offset := target.dot(along)
		target += along * (snappedf(offset, GRID) - offset)
		target.y = snappedf(target.y, GRID)
	var center := shape.aabb.get_center()
	var back := shape.aabb.position.z if front > 0 else shape.aabb.end.z
	var pos := target + n * WALL_GAP - basis * Vector3(center.x, center.y, back)
	return {"xform": _clamp_inside(Transform3D(basis, pos), shape.aabb, room, true), "support": support}


static func _on_ceiling(zone: BuildZone, id: StringName, origin: Vector3, direction: Vector3,
		yaw: float, snap: bool) -> Dictionary:
	var shape := BuildShape.of(id)
	var room := zone.bounds()
	var travel := AIR_REACH
	if direction.y > 0.05:
		travel = minf((room.end.y - origin.y) / direction.y, REACH)
	var point := origin + direction * travel
	var basis := Basis(Vector3.UP, yaw)
	var center := shape.aabb.get_center()
	var pos := Vector3(point.x, room.end.y, point.z) - basis * Vector3(center.x, shape.aabb.end.y, center.z)
	if snap:
		pos.x = snappedf(pos.x, GRID)
		pos.z = snappedf(pos.z, GRID)
	return {"xform": _clamp_inside(Transform3D(basis, pos), shape.aabb, room, false), "support": 0}


## Per què la peça no pot anar aquí ("" si hi cap).
static func problem(zone: BuildZone, id: StringName, xform: Transform3D, support: int,
		player: Vector3, ignore: Array = []) -> String:
	var shape := BuildShape.of(id)
	if shape.is_empty():
		return "Aquesta peça no es pot construir"
	if not zone.bounds().grow(EDGE_TOLERANCE).encloses(xform * shape.aabb):
		return "No hi cap"
	for item in zone.clear_boxes:
		if shape.is_flat() and bool(item["flat_ok"]):
			continue
		if shape.touches_box(xform, item["box"]):
			return "Ha de quedar lliure"
	for other in zone.pieces():
		var piece := other as BuildPiece
		if piece.uid == support or ignore.has(piece.uid):
			continue
		if shape.overlaps(xform, piece.shape(), piece.transform) and not _is_joint(id, xform, piece):
			return "Topa amb: %s" % BuildCatalog.entry(piece.id).get("name", "")
	if _traps_player(shape, xform, player):
		return "Hi ets tu al mig"
	return ""


## Cert si dues peces d'estructura només es toquen pel cantell.
static func _is_joint(id: StringName, xform: Transform3D, other: BuildPiece) -> bool:
	if BuildCatalog.entry(id)["kit"] != STRUCT_KIT or BuildCatalog.entry(other.id)["kit"] != STRUCT_KIT:
		return false
	var shared := (xform * BuildShape.of(id).aabb).intersection(other.transform * other.shape().aabb)
	return shared.size.x <= JOINT_DEPTH and shared.size.z <= JOINT_DEPTH


static func _traps_player(shape: BuildShape, xform: Transform3D, player: Vector3) -> bool:
	if shape.is_flat() or not PropCollision.is_solid_size(shape.aabb.size):
		return false
	var feet := xform.affine_inverse() * player
	var box := AABB(feet - Vector3(PLAYER_RADIUS, -0.05, PLAYER_RADIUS),
		Vector3(PLAYER_RADIUS * 2.0, PLAYER_HEIGHT, PLAYER_RADIUS * 2.0))
	return box.intersects(shape.aabb)


## Empeny la peça cap a dins si toca una paret: així llisca arran de mur.
static func _clamp_inside(xform: Transform3D, box: AABB, room: AABB, vertical: bool) -> Transform3D:
	var world := xform * box
	for axis in [0, 1, 2]:
		if axis == 1 and not vertical:
			continue
		if world.position[axis] < room.position[axis]:
			xform.origin[axis] += room.position[axis] - world.position[axis]
		elif world.end[axis] > room.end[axis]:
			xform.origin[axis] -= world.end[axis] - room.end[axis]
	return xform


static func _flats_under(zone: BuildZone, shape: BuildShape, xform: Transform3D, ignore: Array) -> int:
	var count := 0
	var mine := (xform * shape.aabb).grow(FLAT_LIFT * 8.0)
	for other in zone.pieces():
		var piece := other as BuildPiece
		if not ignore.has(piece.uid) and piece.shape().is_flat() \
				and mine.intersects(piece.transform * piece.shape().aabb):
			count += 1
	return count


## Distància fins a la cara de la sala per on surt el raig.
static func _exit_distance(room: AABB, origin: Vector3, direction: Vector3) -> float:
	var best := INF
	for axis in [0, 1, 2]:
		if absf(direction[axis]) < 0.00001:
			continue
		var edge: float = room.end[axis] if direction[axis] > 0.0 else room.position[axis]
		best = minf(best, maxf(0.0, (edge - origin[axis]) / direction[axis]))
	return best if best < INF else 0.0


## Paret de la sala cap on mira el jugador, encara que miri a terra o al sostre.
static func _wall_hit(room: AABB, origin: Vector3, direction: Vector3) -> Dictionary:
	var best := INF
	var normal := Vector3.BACK
	for axis in [0, 2]:
		if absf(direction[axis]) < 0.00001:
			continue
		var edge: float = room.end[axis] if direction[axis] > 0.0 else room.position[axis]
		var travel := maxf(0.0, (edge - origin[axis]) / direction[axis])
		if travel < best:
			best = travel
			normal = Vector3.ZERO
			normal[axis] = -signf(direction[axis])
	if best == INF:
		best = 0.0
	var position := origin + direction * best
	position.y = clampf(position.y, room.position.y, room.end.y)
	return {"position": position, "normal": normal, "distance": best}


## Primera peça que toca el raig. Les planes només compten si `with_flat`.
static func _nearest_piece(zone: BuildZone, origin: Vector3, direction: Vector3,
		ignore: Array, with_flat: bool) -> Dictionary:
	var best := {}
	for other in zone.pieces():
		var piece := other as BuildPiece
		if ignore.has(piece.uid) or (not with_flat and piece.shape().is_flat()):
			continue
		var to_piece := piece.transform.affine_inverse()
		var hit := piece.shape().ray(to_piece * origin, to_piece.basis * direction)
		if hit.is_empty() or (not best.is_empty() and float(hit["distance"]) >= float(best["distance"])):
			continue
		hit["position"] = piece.transform * (hit["position"] as Vector3)
		hit["normal"] = piece.basis * (hit["normal"] as Vector3)
		hit["piece"] = piece
		best = hit
	return best
