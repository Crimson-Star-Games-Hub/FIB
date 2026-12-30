@tool
extends McpTestSuite
## Els camins entre zones no es tallen al punt de sortida: segueixen, giren i
## queden lliures d'obstacles.

const FOREST := preload("res://scripts/raso_forest.gd")
const CAMP := preload("res://scripts/camp_terrain.gd")
const VANDAL_GATE := preload("res://scripts/raso_vandal_gate.gd")
const CITY_GATE := preload("res://scripts/raso_caos_gate.gd")
const ROCK := preload("res://scripts/rock_model.gd")

const MIN_BEYOND := 40.0
## Desviació lateral mínima del final respecte de la direcció de sortida.
const MIN_BEND := 12.0


func suite_name() -> String:
	return "zone_paths"


func _length(points: Array[Vector2]) -> float:
	var total := 0.0
	for i in range(points.size() - 1):
		total += points[i].distance_to(points[i + 1])
	return total


func _bend(points: Array[Vector2]) -> float:
	var dir := (points[2] - points[0]).normalized()
	return absf(dir.cross(points[points.size() - 1] - points[0]))


func _flat(points: Array) -> Array[Vector2]:
	var out: Array = []
	for p in points:
		out.append(Vector2(p.x, p.z) if p is Vector3 else p)
	return RasoExits.curve(out)


func test_every_path_goes_on_and_bends_out_of_sight() -> void:
	var paths := {
		"El Raso -> Camp": _flat(RasoExits.WEST), "El Raso -> Ciudad Caos": _flat(RasoExits.CITY),
		"Camp -> El Raso": _flat(CAMP.PATH_BEYOND), "Platja -> El Raso": _flat(PlatjaTerrain.PATH_BEYOND),
	}
	for id in paths:
		assert_gt(_length(paths[id]), MIN_BEYOND, "%s: el camí s'acaba massa aviat" % id)
		assert_gt(_bend(paths[id]), MIN_BEND, "%s: sense revolt es veu el final" % id)
	assert_gt(absf(RasoExits.beach_z(159.0) - RasoExits.beach_z(81.0)), MIN_BEND,
		"El Raso -> Platja: sense revolt es veu el final")


func test_the_new_stretch_starts_where_the_old_one_ended() -> void:
	var west: Array = VANDAL_GATE.PATH_POINTS
	assert_eq(RasoExits.WEST[0], west[west.size() - 1], "Tall al camí de ponent")
	assert_eq(RasoExits.CITY[0], Vector2(CITY_GATE.ROAD_END_X, CITY_GATE.ROAD_Z), "Tall a la carretera")
	assert_eq(CAMP.PATH_BEYOND[0], CAMP.PATH_POINTS[0], "Tall al camí del camp")
	assert_eq(PlatjaTerrain.PATH_BEYOND[0], PlatjaTerrain.PATH_POINTS[0], "Tall al camí de la platja")


func test_terrain_follows_the_paths_without_steps() -> void:
	for p in _flat(PlatjaTerrain.PATH_BEYOND):
		var y := PlatjaTerrain.height(p.x, p.y)
		assert_true(y > 3.3 and y < 5.0, "Platja: el camí s'enfonsa a %s (%.2f)" % [p, y])
	# Fins al peu de les parets de roca.
	for x in range(-5, 6):
		var step := absf(PlatjaTerrain.height(x, 78.05) - PlatjaTerrain.height(x, 77.95))
		assert_true(step < 0.12, "Platja: graó de %.2f m a la junta (x %d)" % [step, x])
	var last := CAMP.height(CAMP.PATH_BEYOND[0].x, CAMP.PATH_BEYOND[0].y)
	for p in _flat(CAMP.PATH_BEYOND):
		var y := CAMP.height(p.x, p.y)
		assert_true(absf(y - last) < 0.6, "Camp: graó al camí a %s" % p)
		assert_gt(CAMP.ground_color(p.x, p.y).r, 0.9, "Camp: el camí ha de ser de terra trepitjada")
		last = y


func test_forest_opens_the_corridors_and_is_dense_on_every_side() -> void:
	var forest = FOREST.new(null)
	for points in [RasoExits.WEST, RasoExits.CITY]:
		for p in RasoExits.curve(points):
			if absf(p.x) > RasoExits.START_X and absf(p.x) < RasoExits.OUTER_X:
				assert_true(forest._gate_clear(p.x, p.y), "Arbres al mig del camí a %s" % p)
	for x in range(86, 158, 6):
		assert_true(forest._gate_clear(x, RasoExits.beach_z(x)), "Arbres al camí de la platja (x %d)" % x)
	# La corona densa ha d'envoltar tot el poble, no només el costat de llevant.
	assert_eq(forest._rect_distance(-90.0, 0.0), forest._rect_distance(90.0, 0.0),
		"El bosc de ponent ha de ser tan dens com el de llevant")
	assert_true(forest._rect_distance(0.0, 110.0) < 5.0, "El bosc del sud també és corona propera")


## La col·lisió de les roques ha de fer la mida del model, no l'escala dos cops:
## a la platja una paret invisible tallava el camí.
func test_rock_collision_matches_the_model() -> void:
	var holder := Node3D.new()
	Engine.get_main_loop().root.add_child(holder)
	track(holder)
	for scale: float in [1.0, 3.0]:
		var rock: Node3D = ROCK.spawn(holder, "rock_face_01", Vector3.ZERO, scale)
		var size := Vector3.ZERO
		for mi: MeshInstance3D in rock.find_children("*", "MeshInstance3D", true, false):
			size = size.max((mi.global_transform * mi.get_aabb()).size)
		var shape := rock.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D
		var box := (shape.shape as BoxShape3D).size * shape.global_transform.basis.get_scale()
		assert_true(box.distance_to(size) < 0.05 * scale, "Escala %.0f: caixa %s, model %s" % [scale, box, size])


func test_mud_fades_at_the_edges() -> void:
	var holder := Node3D.new()
	track(holder)
	var centers: Array[Vector3] = []
	for i in range(12):
		centers.append(Vector3(i, 0.0, 0.0))
	for mi in [MudMarks.patch(holder, "Taca", Vector3.ZERO, Vector2(1.0, 0.6), 0.0),
			MudMarks.rut(holder, "Rodera", centers, 0.3)]:
		var arrays: Array = mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		var edge := 0.0
		for v in verts:
			edge = maxf(edge, absf(v.z))
		for i in range(verts.size()):
			if absf(verts[i].z) > edge * 0.98:
				assert_true(colors[i].a < 0.01, "%s: vora tallada en sec" % mi.name)
