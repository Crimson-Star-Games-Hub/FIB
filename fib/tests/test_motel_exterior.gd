@tool
extends McpTestSuite
## Regressió de l'exterior del Motel de El Raso: escala exterior pujable,
## portes no encastades a l'estructura, i piscina amb tanca sòlida i porta
## d'entrada transitable.

const RASO_SCENE := "res://scenes/raso.tscn"
const RASO_WORLD := "res://scripts/raso_world.gd"


func suite_name() -> String:
	return "motel_exterior"


func test_raso_motel_exterior_stairs_doors_and_pool_fence() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ps := load(RASO_SCENE) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % RASO_SCENE)
	if ps == null:
		return
	var consts: Dictionary = load(RASO_WORLD).get_script_constant_map()
	var inst := ps.instantiate()
	tree.root.add_child(inst)
	track(inst)
	var motel := _find_node(inst, "Motel") as Node3D
	assert_true(motel != null, "Falta el node Motel a El Raso")
	if motel == null:
		return

	_check_stairs(motel, consts)
	_check_doors(motel, consts)
	_check_pool_fence(motel, consts)
	_check_stair_railings(motel, consts)
	_check_motel_sign(motel, consts)


func _check_stairs(motel: Node3D, consts: Dictionary) -> void:
	var stairs := motel.get_node_or_null("EscalaExterior") as Node3D
	assert_true(stairs != null, "Falta el node EscalaExterior al Motel")
	if stairs == null:
		return
	var cx: float = float(consts.get("MOTEL_CX", 46.0))
	var cz: float = float(consts.get("MOTEL_CZ", 3.0))
	var w: float = float(consts.get("MOTEL_W", 20.0))
	var d: float = float(consts.get("MOTEL_D", 24.0))
	var steps: int = int(consts.get("MOTEL_STAIR_STEPS", 9))
	var rise: float = float(consts.get("MOTEL_STAIR_RISE", 0.45))
	var depth: float = float(consts.get("MOTEL_STAIR_DEPTH", 0.45))
	var offset: float = float(consts.get("MOTEL_STAIR_SOUTH_OFFSET", 4.6))
	var width: float = float(consts.get("MOTEL_STAIR_WIDTH", 1.4))
	var inset: float = float(consts.get("MOTEL_STAIR_INSET_X", 1.0))
	var first_top: float = float(consts.get("MOTEL_FIRST_STEP_TOP", 0.28))
	var balcony_top: float = float(consts.get("MOTEL_BALCONY_TOP_Y", 4.31))
	var stair_x: float = (cx - w * 0.5) - inset
	var boxes := _collision_boxes(stairs)
	for i in range(steps):
		var top := first_top + float(i) * rise
		var zc := cz + d * 0.5 + offset - float(i) * depth
		var found := false
		for raw in boxes:
			var box: AABB = raw
			if absf(box.end.y - top) > 0.04:
				continue
			if box.position.x > stair_x - width * 0.5 + 0.02 \
					or box.end.x < stair_x + width * 0.5 - 0.02:
				continue
			if box.position.z > zc - depth * 0.5 + 0.02 \
					or box.end.z < zc + depth * 0.5 - 0.02:
				continue
			found = true
			if i > 0:
				# El graó ha d'arribar per sota del raig de detecció d'esglaons
				# (alçada dels peus + 0,15 m); una llosa flotant el deixa passar
				# per sota i el jugador queda encallat.
				var low_ray_y := top - rise + 0.15
				assert_true(box.position.y <= low_ray_y + 0.001,
					"El graó %d és una llosa flotant: el raig de pujada passaria per sota" % i)
			break
		assert_true(found, "Falta la col·lisió sòlida del graó %d de l'escala exterior" % i)
	var landing_top := -INF
	for raw in boxes:
		var box: AABB = raw
		var bc := box.get_center()
		if absf(bc.x - stair_x) < 0.1 \
				and absf(bc.z - (cz + d * 0.5 + offset - float(steps - 1) * depth - 0.35)) < 0.8:
			landing_top = maxf(landing_top, box.end.y)
	assert_true(absf(landing_top - balcony_top) < 0.05,
		"El replà de l'escala ha d'enllaçar a la cota del balcó (%.2f)" % landing_top)


func _check_doors(motel: Node3D, consts: Dictionary) -> void:
	var cx: float = float(consts.get("MOTEL_CX", 46.0))
	var w: float = float(consts.get("MOTEL_W", 20.0))
	var front_x := cx - w * 0.5
	# El portal de formigó del GLB sobresurt 0,14 m de la façana; la porta ha de
	# quedar per davant seu, no encastada dins del portal.
	var portal_face_x := front_x - 0.14
	for door_name in ["PortaMotelPlantaBaixa", "PortaMotelPlantaAlta"]:
		var door := _find_node(motel, door_name) as Door
		assert_true(door != null, "Falta la porta funcional %s" % door_name)
		if door == null:
			continue
		var thickness: float = float(door.thickness)
		assert_true(door.global_position.x + thickness * 0.5 < portal_face_x - 0.005,
			"%s està encastada a l'estructura: darrere el pla exterior del portal" % door_name)


func _check_motel_sign(motel: Node3D, consts: Dictionary) -> void:
	var sign := _find_node(motel, "Hero_RB_MotelSign") as Node3D
	assert_true(sign != null, "Falta el rètol Googie RB_MotelSign al terrat del Motel")
	if sign == null:
		return
	var cx: float = float(consts.get("MOTEL_CX", 46.0))
	var base_y: float = float(consts.get("MOTEL_SIGN_BASE_Y", 8.10))
	var x_offset: float = float(consts.get("MOTEL_SIGN_X_OFFSET", -7.0))
	assert_true(absf(sign.global_position.y - base_y) < 0.1,
		"El rètol s'ha de recolzar a la coberta del Motel (y=%.2f)" % sign.global_position.y)
	assert_true(absf(sign.global_position.x - (cx + x_offset)) < 0.1
			and sign.global_position.x <= cx - 5.0,
		"El rètol s'ha de desplaçar cap a la façana oest (x=%.2f)" % sign.global_position.x)
	# El pla del rètol (ample local X) ha de ser perpendicular a la façana
	# oest: la seva normal local Z no pot tenir component X.
	var n := sign.global_transform.basis.z.normalized()
	assert_true(absf(n.x) < 0.1 and absf(n.z) > 0.9,
		"El rètol ha de quedar perpendicular a la façana oest (normal %s)" % str(n))


func _check_pool_fence(motel: Node3D, consts: Dictionary) -> void:
	var fence := motel.get_node_or_null("TancaPiscina") as Node3D
	assert_true(fence != null, "Falta la tanca de la piscina del Motel")
	if fence == null:
		return
	var hx: float = float(consts.get("MOTEL_POOL_FENCE_HALF_X", 8.0))
	var z0: float = float(consts.get("MOTEL_POOL_FENCE_Z0", -6.4))
	var z1: float = float(consts.get("MOTEL_POOL_FENCE_Z1", 5.0))
	var gate_half: float = float(consts.get("MOTEL_POOL_GATE_HALF", 0.8))
	var gate_z: float = float(consts.get("MOTEL_POOL_GATE_Z", -1.0))
	var origin := fence.global_position
	var boxes := _collision_boxes(fence)
	# Cada costat del recinte ha de tenir col·lisió sòlida; les barres visuals
	# primes no generaven col·lisió i es podia travessar la tanca.
	var samples := {
		"nord": origin + Vector3(0.0, 0.5, z0),
		"sud": origin + Vector3(0.0, 0.5, z1),
		"est": origin + Vector3(hx, 0.5, (z0 + z1) * 0.5),
		"oest nord": origin + Vector3(-hx, 0.5, gate_z - gate_half - 1.0),
		"oest sud": origin + Vector3(-hx, 0.5, gate_z + gate_half + 1.0),
	}
	for key in samples:
		assert_true(_covered(boxes, samples[key] as Vector3),
			"La tanca de la piscina no té col·lisió al costat %s" % key)
	assert_true(fence.get_node_or_null("PortaPiscinaOberta") != null,
		"Falta la porta d'entrada oberta de la piscina")
	# L'obertura de la porta (costat oest, centrada) ha de deixar pas a la
	# càpsula del jugador (radi 0,35 m): provem el carril lliure central.
	for off in [-0.4, -0.2, 0.0, 0.2, 0.4]:
		var p := origin + Vector3(-hx, 0.5, gate_z + float(off))
		assert_false(_covered(boxes, p),
			"La porta de la piscina queda tapada per una col·lisió a z=%.2f" % p.z)
	assert_true(gate_half >= 0.6, "L'obertura de la piscina ha de deixar pas còmode")


func _check_stair_railings(motel: Node3D, consts: Dictionary) -> void:
	var stairs := motel.get_node_or_null("EscalaExterior") as Node3D
	assert_true(stairs != null, "Falta el node EscalaExterior al Motel")
	if stairs == null:
		return
	var rail_root := stairs.get_node_or_null("BaranesEscala") as Node3D
	assert_true(rail_root != null, "Falta el node BaranesEscala dins de l'escala exterior")
	if rail_root == null:
		return
	var width: float = float(consts.get("MOTEL_STAIR_WIDTH", 1.4))
	var supports: Array = []
	var rails: Array = []
	for node in stairs.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var box: AABB = mi.global_transform * mi.get_aabb()
		if _is_descendant(mi, rail_root):
			rails.append([box, String(mi.get_path())])
		else:
			supports.append([box, String(mi.get_path())])
	assert_gt(supports.size(), 5, "L'escala ha de tenir graons i replà")
	assert_gt(rails.size(), 8, "Falta la barana d'acer de l'escala exterior")
	var min_x := INF
	var max_x := -INF
	for r in rails:
		var c := (r[0] as AABB).get_center()
		min_x = minf(min_x, c.x)
		max_x = maxf(max_x, c.x)
	assert_true(max_x - min_x > width * 0.8,
		"La barana ha de muntar-se a les dues bandes de l'escala (x %.2f..%.2f)" % [min_x, max_x])
	# Grafs de contacte: totes les peces de la barana han de penjar (directament
	# o a través d'un pal) d'algun graó o del replà; cap peça no pot flotar.
	var all: Array = supports + rails
	var reachable := {}
	var queue: Array = []
	for i in range(supports.size()):
		reachable[i] = true
		queue.append(i)
	while not queue.is_empty():
		var idx: int = int(queue.pop_back())
		var box: AABB = all[idx][0]
		for j in range(all.size()):
			if reachable.has(j):
				continue
			if box.grow(0.06).intersects(all[j][0] as AABB):
				reachable[j] = true
				queue.append(j)
	for i in range(supports.size(), rails.size() + supports.size()):
		assert_true(reachable.has(i),
			"Peça de barana flotant (no toca cap graó, replà ni pal): %s" % String(all[i][1]))


func _is_descendant(node: Node, ancestor: Node) -> bool:
	var current := node
	while current != null:
		if current == ancestor:
			return true
		current = current.get_parent()
	return false


func _covered(boxes: Array, p: Vector3) -> bool:
	for raw in boxes:
		var box: AABB = raw
		if box.size.y < 1.0:
			continue
		if p.x >= box.position.x - 0.001 and p.x <= box.end.x + 0.001 \
				and p.z >= box.position.z - 0.001 and p.z <= box.end.z + 0.001 \
				and p.y >= box.position.y - 0.001 and p.y <= box.end.y + 0.001:
			return true
	return false


func _collision_boxes(root: Node) -> Array:
	var out: Array = []
	for n in root.find_children("*", "CollisionShape3D", true, false):
		var cs := n as CollisionShape3D
		if not (cs.shape is BoxShape3D):
			continue
		var size := (cs.shape as BoxShape3D).size
		var xf := cs.global_transform
		var box := AABB()
		var any := false
		for i in range(8):
			var corner := Vector3(
				size.x * 0.5 * (1.0 if (i & 1) != 0 else -1.0),
				size.y * 0.5 * (1.0 if (i & 2) != 0 else -1.0),
				size.z * 0.5 * (1.0 if (i & 4) != 0 else -1.0))
			var p := xf * corner
			if not any:
				box = AABB(p, Vector3.ZERO)
				any = true
			else:
				box = box.expand(p)
		if any:
			out.append(box)
	return out


func _find_node(node: Node, target: String) -> Node:
	if String(node.name) == target:
		return node
	for child in node.get_children():
		var found := _find_node(child, target)
		if found != null:
			return found
	return null
