@tool
extends McpTestSuite
## Proves d'un layout de carreteres realista a El Raso: la xarxa de carreteres
## forma un recorregut continu de l'exterior nord a l'exterior sud, cap asfalt
## no entra dins cap edifici, els antics carrers transversals han desaparegut
## i l'accés a la platja és un camí de vianants de grava.

const RASO_SCENE := "res://scenes/raso.tscn"
const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_FOREST := "res://scripts/raso_forest.gd"
const BEACH_GATE := "res://scripts/raso_beach_gate.gd"

## Empremtes dels edificis d'El Raso (XZ) que cap asfalt no pot trepitjar.
const BUILDINGS := [
	["Hospital General", Rect2(-36.0, -96.0, 60.0, 24.0)],
	["Església", Rect2(-36.0, -52.0, 16.0, 20.0)],
	["Ajuntament", Rect2(8.0, -52.0, 22.0, 20.0)],
	["Motel", Rect2(36.0, -9.0, 20.0, 24.0)],
	["Mercat (gasolinera)", Rect2(30.0, 26.0, 28.0, 24.0)],
	["Casa ranchera", Rect2(60.0, 6.0, 22.0, 48.0)],
	["Casa aïllada oest", Rect2(-59.0, -49.0, 10.0, 10.0)],
	["Casa aïllada est", Rect2(37.0, -57.0, 10.0, 10.0)],
	["Fàbrica Conserves", Rect2(-59.0, 80.0, 30.0, 20.0)],
	["Fàbrica Hierros", Rect2(-15.0, 80.0, 30.0, 20.0)],
	["Fàbrica Textiles", Rect2(29.0, 80.0, 30.0, 20.0)],
]


func suite_name() -> String:
	return "raso_roads"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _building_rects() -> Array:
	var out: Array = []
	for raw in BUILDINGS:
		out.append([String(raw[0]), raw[1] as Rect2])
	# Barri oest: 6 cases adossades centrades a X -44, Z -24 + 12 i.
	for i in range(6):
		var z := -24.0 + float(i) * 12.0
		out.append(["Casa oest %d" % i, Rect2(-49.0, z - 5.0, 10.0, 10.0)])
	# Barri sud: 4 cases + la casa genèrica extra.
	for x in [-30.0, -18.0, 18.0, 30.0]:
		out.append(["Casa sud %.0f" % x, Rect2(x - 5.0, 52.0, 10.0, 10.0)])
	out.append(["Casa genèrica sud", Rect2(-47.0, 52.0, 10.0, 10.0)])
	# Barri est: 2 cases.
	for i in range(2):
		var z := 56.0 + float(i) * 12.0
		out.append(["Casa est %d" % i, Rect2(39.0, z - 5.0, 10.0, 10.0)])
	return out


func _is_asphalt(mi: MeshInstance3D) -> bool:
	return mi.material_override in [RasoRoadBuilder.asphalt_material(), RasoPilotZone.street_asphalt()]


func _collect_asphalt(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and _is_asphalt(mi):
			out.append(mi)
	for c in node.get_children():
		_collect_asphalt(c, out)


func _collect_meshes_named(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes_named(c, out)


func _mesh_triangles(mi: MeshInstance3D) -> Array:
	var tris: Array = []
	var xf := mi.global_transform
	for s in range(mi.mesh.get_surface_count()):
		var arrays := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if verts == null or verts.is_empty():
			continue
		var idx = arrays[Mesh.ARRAY_INDEX]
		if idx != null and (idx as PackedInt32Array).size() >= 3:
			var indices: PackedInt32Array = idx
			for k in range(0, indices.size() - 2, 3):
				tris.append([
					xf * verts[indices[k]], xf * verts[indices[k + 1]],
					xf * verts[indices[k + 2]]])
		else:
			for k in range(0, verts.size() - 2, 3):
				tris.append([xf * verts[k], xf * verts[k + 1], xf * verts[k + 2]])
	return tris


func _tri_hits_rect(a: Vector2, b: Vector2, c: Vector2, rect: Rect2) -> bool:
	var r := rect.grow(-0.05)
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return false
	var tri := PackedVector2Array([a, b, c])
	for p in [a, b, c]:
		if r.has_point(p):
			return true
	var corners := [
		r.position, Vector2(r.end.x, r.position.y),
		r.end, Vector2(r.position.x, r.end.y),
	]
	for corner in corners:
		if Geometry2D.is_point_in_polygon(corner, tri):
			return true
	var edges := [
		[a, b], [b, c], [c, a],
	]
	var rect_edges := [
		[corners[0], corners[1]], [corners[1], corners[2]],
		[corners[2], corners[3]], [corners[3], corners[0]],
	]
	for te in edges:
		for re in rect_edges:
			if Geometry2D.segment_intersects_segment(te[0], te[1], re[0], re[1]) != null:
				return true
	return false


func _instantiate_raso() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		return null
	var packed := load(RASO_SCENE) as PackedScene
	if packed == null:
		return null
	var inst := packed.instantiate()
	tree.root.add_child(inst)
	track(inst)
	return inst


func test_road_network_connects_north_and_south_exteriors() -> void:
	var world_text := _read_text(RASO_WORLD)
	var forest_text := _read_text(RASO_FOREST)
	assert_contains(forest_text, "const ROAD_LINE_X := -70.0",
		"La carretera del nord ha de baixar per ponent (X -70)")
	assert_contains(forest_text, "const ROAD_JOIN_Z := -62.5",
		"La carretera del nord ha d'enllaçar amb el poble a Z -62,5")
	assert_contains(world_text, "const WEST_LINK_START_Z := -62.5",
		"L'enllaç oest ha de començar a la unió amb la carretera del nord")
	assert_contains(world_text, "const WEST_LINK_END_Z := 46.5",
		"L'enllaç oest ha d'entrar al Carrer Major a Z 46,5")
	assert_contains(world_text, "const ROAD_Z1 := 76.0",
		"El Carrer Major sud ha d'acabar 4 m abans de les fàbriques")
	assert_contains(world_text, "AsfaltAccesAparcament",
		"Falta l'accés rodat del creuament al pàrquing")
	assert_false(world_text.contains("_road_follow(roads, Vector3(-66, 0, 32)"),
		"El carrer transversal sud (Z 32) ha de desaparèixer")
	assert_false(world_text.contains("CROSS_ROAD_Z"),
		"El carrer transversal de l'església ha de desaparèixer")
	var inst := _instantiate_raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var north := inst.get_node_or_null("World/Perimetre/AsfaltDelBosc") as MeshInstance3D
	var south := inst.get_node_or_null("World/Perimetre/AsfaltDelSud") as MeshInstance3D
	var west := inst.get_node_or_null("World/Carreteres/AsfaltEnllacOest") as MeshInstance3D
	var factory := inst.get_node_or_null("World/Carreteres/AsfaltEnllacFabricas") as MeshInstance3D
	var access := inst.get_node_or_null("World/Carreteres/AsfaltAccesAparcament") as MeshInstance3D
	assert_true(north != null and south != null and west != null and factory != null and access != null,
		"Han d'existir les carreteres del nord, del sud, els enllaços i l'accés al pàrquing")
	if north == null or south == null or west == null or factory == null or access == null:
		return
	var nb := north.mesh.get_aabb()
	var sb := south.mesh.get_aabb()
	var wb := west.mesh.get_aabb()
	var fb := factory.mesh.get_aabb()
	var ab := access.mesh.get_aabb()
	# Nord → enllaç oest: les vores Z coincideixen a -62,5 i comparteixen X -74..-66.
	assert_true(nb.position.z <= -194.0 and absf(nb.end.z - (-62.5)) < 0.15,
		"La carretera del nord ha d'acabar a Z -62,5 (Z %.1f..%.1f)" % [nb.position.z, nb.end.z])
	assert_true(absf(wb.position.z - nb.end.z) < 0.15,
		"L'enllaç oest ha de continuar la carretera del nord sense forat (Z %.2f vs %.2f)" % [
			wb.position.z, nb.end.z])
	assert_true(wb.position.x <= nb.position.x + 0.1 and wb.position.x >= nb.position.x - 0.1,
		"El tronc de l'enllaç oest ha de coincidir amb la carretera del nord")
	# Accés al pàrquing: surt de la vora est del tronc (X -66) i arriba a X -24.
	assert_true(absf(ab.position.x - (-66.0)) < 0.2 and absf(ab.end.x - (-24.0)) < 0.2,
		"L'accés al pàrquing ha d'anar de X -66 a X -24 (X %.1f..%.1f)" % [ab.position.x, ab.end.x])
	assert_true(ab.position.z <= -66.2 and ab.end.z >= -58.8,
		"L'accés al pàrquing ha de passar per l'obertura del mur oest (Z %.1f..%.1f)" % [
			ab.position.z, ab.end.z])
	assert_true(fb.position.x <= 7.7 and fb.end.x >= 27.8
		and fb.position.z <= 68.2 and fb.end.z >= 103.8,
		"La branca de les fàbriques ha d'anar del Carrer Major a Z 104 (X %.1f..%.1f, Z %.1f..%.1f)" % [
			fb.position.x, fb.end.x, fb.position.z, fb.end.z])
	# A Z 104 la branca ha de tenir exactament la mateixa amplada i posició
	# que la carretera del sud (X 20..28, centre 24).
	var fverts: PackedVector3Array = factory.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var end_min_x := INF
	var end_max_x := -INF
	for v in fverts:
		if v.z >= 103.5:
			end_min_x = minf(end_min_x, v.x)
			end_max_x = maxf(end_max_x, v.x)
	var sverts_tmp: PackedVector3Array = south.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var south_min_x := INF
	var south_max_x := -INF
	for v in sverts_tmp:
		if v.z <= 105.0:
			south_min_x = minf(south_min_x, v.x)
			south_max_x = maxf(south_max_x, v.x)
	assert_true(end_min_x < INF and absf(end_min_x - south_min_x) < 0.4
		and absf(end_max_x - south_max_x) < 0.4 and absf(fb.end.z - sb.position.z) < 0.2,
		"La branca de les fàbriques ha d'enllaçar amb la carretera del sud a Z 104 (X %.1f..%.1f vs %.1f..%.1f)" % [
			end_min_x, end_max_x, south_min_x, south_max_x])
	assert_true(sb.position.z >= 103.8 and sb.end.z >= 205.0,
		"La carretera del sud ha d'arribar fins a la boira")
	var main_west := inst.get_node_or_null("World/Carreteres/AsfaltEnllacOest") as MeshInstance3D
	assert_true(main_west != null and absf(wb.end.x - (-7.5)) < 0.25,
		"L'enllaç oest ha d'acabar a la vora oest del Carrer Major (X -7.5)")
	# El Carrer Major nord-sud continua des de la T de l'enllaç oest fins a la
	# branca de les fàbriques, sense acabar en cul-de-sac contra la plaça.
	assert_contains(world_text, "Vector3(0, 0, MAIN_STREET_ROAD_START_Z), Vector3(0, 0, ROAD_Z1)",
		"El Carrer Major sud ha d'arrencar de la T de l'enllaç oest")
	assert_contains(world_text, "const MAIN_STREET_START_Z := 42.5",
		"El Carrer Major asfaltat ha de començar a Z 42,5, després del Passeig del Sud")
	# L'accés al pàrquing ha de tocar la llosa del pàrquing de l'hospital.
	var lot := inst.get_node_or_null("World/HospitalGeneral/AparcamentHospital") as Node3D
	assert_true(lot != null, "Falta el pàrquing de l'hospital")
	if lot != null:
		var lot_box := AABB()
		var lot_ready := false
		for c in lot.get_children():
			if c is MeshInstance3D:
				var mi := c as MeshInstance3D
				if mi.mesh != null:
					var box := (mi.global_transform * mi.mesh.get_aabb())
					if not lot_ready:
						lot_box = box
						lot_ready = true
		assert_true(lot_ready and absf(lot_box.position.x - ab.end.x) < 0.2,
			"L'accés al pàrquing ha de tocar la llosa del pàrquing (X %.2f vs %.2f)" % [
				ab.end.x, lot_box.position.x])
	# Voreres de l'enllaç oest perquè el vial no toqui directament les cases.
	assert_true(inst.get_node_or_null("World/Carreteres/VoreraOestEnllac") != null
		and inst.get_node_or_null("World/Carreteres/VoreraEstEnllac") != null,
		"L'enllaç oest ha de tenir les dues voreres")


func test_no_asphalt_crosses_any_building() -> void:
	var inst := _instantiate_raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var asphalt_meshes: Array[MeshInstance3D] = []
	_collect_asphalt(inst.get_node("World/Carreteres"), asphalt_meshes)
	_collect_asphalt(inst.get_node("World/Perimetre"), asphalt_meshes)
	assert_gt(asphalt_meshes.size(), 15, "S'han de poder analitzar les calçades d'El Raso")
	var buildings := _building_rects()
	var hits := 0
	for mi in asphalt_meshes:
		for tri in _mesh_triangles(mi):
			var a: Vector2 = Vector2((tri[0] as Vector3).x, (tri[0] as Vector3).z)
			var b: Vector2 = Vector2((tri[1] as Vector3).x, (tri[1] as Vector3).z)
			var c: Vector2 = Vector2((tri[2] as Vector3).x, (tri[2] as Vector3).z)
			# Descarta costats verticals (els vèrtexs tenen la mateixa XZ).
			var area := absf((b - a).cross(c - a))
			if area < 0.0001:
				continue
			for raw in buildings:
				var rect: Rect2 = raw[1] as Rect2
				if _tri_hits_rect(a, b, c, rect):
					hits += 1
					printerr("ASFALT DINS EDIFICI: %s a (%.1f, %.1f)-(%.1f, %.1f)-(%.1f, %.1f)" % [
						String(raw[0]), a.x, a.y, b.x, b.y, c.x, c.y])
					break
	assert_eq(hits, 0, "Cap triangle d'asfalt no pot quedar dins d'un edifici")


func test_sidewalks_curbs_and_water_passes() -> void:
	var details := load("res://scripts/raso_street_details.gd")
	assert_true(details != null, "Falta raso_street_details.gd")
	if details == null:
		return
	var consts: Dictionary = details.get_script_constant_map()
	var walk_top := float(consts.get("SIDEWALK_TOP_OFFSET", 0.0))
	var curb_top := float(consts.get("CURB_TOP_OFFSET", 0.0))
	assert_true(walk_top >= 0.16, "La vorera s'ha d'alçar prou per damunt de l'asfalt (%.2f)" % walk_top)
	assert_true(curb_top > walk_top, "La vora ha d'anar una mica més alta que la vorera")
	var inst := _instantiate_raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var roads := inst.get_node_or_null("World/Carreteres") as Node3D
	assert_true(roads != null, "Falta el node Carreteres")
	if roads == null:
		return
	# Vores i voreres de l'enllaç oest.
	for node_name in ["VoreraOestEnllac", "VoreraEstEnllac", "VoraOestEnllac", "VoraEstEnllac"]:
		var mi := roads.get_node_or_null(node_name) as MeshInstance3D
		assert_true(mi != null, "Falta la peça '%s' de l'enllaç oest" % node_name)
		if mi != null:
			var two_sided := false
			if mi.material_override is ShaderMaterial:
				two_sided = (mi.material_override as ShaderMaterial).shader.code.contains("cull_disabled")
			elif mi.material_override is StandardMaterial3D:
				two_sided = (mi.material_override as StandardMaterial3D).cull_mode == BaseMaterial3D.CULL_DISABLED
			assert_true(two_sided,
				"'%s' ha de ser visible pels dos costats de la cinta" % node_name)
			var top := mi.mesh.get_aabb().end.y
			if node_name.begins_with("Vorera"):
				assert_true(absf(top - walk_top) < 0.03,
					"%s ha de quedar a l'alçada de vorera (%.3f vs %.3f)" % [node_name, top, walk_top])
			else:
				assert_true(absf(top - curb_top) < 0.03,
					"%s ha de quedar a l'alçada de vora (%.3f vs %.3f)" % [node_name, top, curb_top])
	# Vores i voreres del Carrer Major sud, sota VoresPrincipal.
	var main_edges := roads.get_node_or_null("VoresPrincipal") as Node3D
	assert_true(main_edges != null, "Falta el node VoresPrincipal")
	if main_edges != null:
		var edge_count := 0
		var max_top := -INF
		var min_top := INF
		for c in main_edges.get_children():
			if c is MeshInstance3D:
				var mi := c as MeshInstance3D
				if mi.mesh == null:
					continue
				var box := mi.global_transform * mi.mesh.get_aabb()
				edge_count += 1
				max_top = maxf(max_top, box.end.y)
				min_top = minf(min_top, box.end.y)
		assert_gt(edge_count, 4, "El Carrer Major ha de tenir voreres i vores en trams")
		assert_true(max_top > 0.19, "La vora del Carrer Major ha d'arribar a 0,20 m (top %.3f)" % max_top)
		assert_true(min_top > 0.16, "La vorera del Carrer Major ha de quedar alçada (top %.3f)" % min_top)
	# Passos d'aigua i reixes als dos extrems del Carrer Major sud.
	var drains := roads.get_node_or_null("PassosDAigua") as Node3D
	assert_true(drains != null, "Falta el node PassosDAigua")
	if drains != null:
		assert_eq(drains.get_child_count(), 2, "Hi ha d'haver un pas d'aigua a cada extrem del carrer")
		for drain_name in ["PasAiguaNord", "PasAiguaSud"]:
			var drain := drains.get_node_or_null(drain_name) as Node3D
			assert_true(drain != null, "Falta el pas d'aigua '%s'" % drain_name)
			if drain == null:
				continue
			var canal := drain.get_node_or_null("Canal") as MeshInstance3D
			assert_true(canal != null, "'%s' ha de tenir un canal" % drain_name)
			if canal != null:
				var top := (canal.global_transform * canal.mesh.get_aabb()).end.y
				assert_true(top > 0.061 and top < 0.068,
					"El canal de '%s' ha de quedar arran d'asfalt però per damunt seu (%.3f)" % [drain_name, top])
				var cz := canal.global_position.z
				if drain_name == "PasAiguaNord":
					assert_true(cz > 42.5 and cz < 46.0,
						"El pas d'aigua nord ha de ser a prop de l'inici del carrer (Z %.1f)" % cz)
				else:
					assert_true(cz > 72.0 and cz < 76.0,
						"El pas d'aigua sud ha de ser a prop del final del carrer (Z %.1f)" % cz)
			assert_true(drain.get_node_or_null("ForatReixa") != null,
				"'%s' ha de tenir la reixa del desaigüe" % drain_name)
			var bars := 0
			for c in drain.get_children():
				if String(c.name).begins_with("BarrotReixa"):
					bars += 1
			assert_true(bars >= 4, "'%s' ha de tenir barrots a la reixa (%d)" % [drain_name, bars])


func test_west_link_sidewalk_ends_close_against_main_paving() -> void:
	var details := _read_text("res://scripts/raso_street_details.gd")
	for marker in ["WEST_LINK_SOUTH_END_X", "WEST_LINK_NORTH_END_X", "PAVING_JOINT_CLEARANCE"]:
		assert_contains(details, marker, "Falta '%s' al tancament de les voreres de l'enllaç" % marker)
	assert_contains(details, "WEST_LINK_CURB_TOP, curb_mat, true)",
		"Les vores de l'enllaç han de tancar els extrems")
	assert_contains(details, "WEST_LINK_SIDEWALK_TOP, walk_mat, true)",
		"Les voreres de l'enllaç han de tancar els extrems")
	for marker in ["cap_ends: bool = false", "_add_ribbon_end_cap"]:
		assert_contains(_read_text("res://scripts/raso_road_builder.gd"), marker,
			"Falta el tancament d'extrems de les cintes (%s)" % marker)
	var inst := _instantiate_raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var roads := inst.get_node_or_null("World/Carreteres") as Node3D
	assert_true(roads != null, "Falta el node Carreteres")
	if roads == null:
		return
	var expected := {
		"VoreraOestEnllac": -10.2, "VoraOestEnllac": -10.2,
		"VoreraEstEnllac": -10.0, "VoraEstEnllac": -10.0,
	}
	for node_name in expected.keys():
		var mi := roads.get_node_or_null(String(node_name)) as MeshInstance3D
		assert_true(mi != null, "Falta la peça '%s' de l'enllaç oest" % node_name)
		if mi == null:
			continue
		var end_x := float(expected[node_name])
		var aabb := mi.global_transform * mi.mesh.get_aabb()
		assert_true(absf(aabb.end.x - end_x) < 0.04,
			"%s ha d'acabar a X %.1f contra el paviment (acaba a %.2f)" % [
				node_name, end_x, aabb.end.x])
		assert_true(_has_vertical_end_cap(mi, aabb.end.x),
			"%s ha de tenir la cara final tancada a X %.2f (sense buit)" % [
				node_name, aabb.end.x])


func _has_vertical_end_cap(mi: MeshInstance3D, end_x: float) -> bool:
	for tri in _mesh_triangles(mi):
		var a: Vector3 = tri[0]
		var b: Vector3 = tri[1]
		var c: Vector3 = tri[2]
		if absf(a.x - end_x) > 0.02 or absf(b.x - end_x) > 0.02 \
				or absf(c.x - end_x) > 0.02:
			continue
		var min_y := minf(a.y, minf(b.y, c.y))
		var max_y := maxf(a.y, maxf(b.y, c.y))
		var min_z := minf(a.z, minf(b.z, c.z))
		var max_z := maxf(a.z, maxf(b.z, c.z))
		if max_y - min_y > 0.08 and max_z - min_z > 0.05:
			return true
	return false


func test_removed_roads_are_pedestrian_and_beach_path_is_gravel() -> void:
	var gate_text := _read_text(BEACH_GATE)
	assert_false(gate_text.contains("_w._mat(\"asphalt\")"),
		"El portal de la platja no pot construir asfalt")
	assert_contains(gate_text, "PBR_LIBRARY.make(&\"camp_path\")",
		"El camí fins al portal de la platja ha de ser de terra/grava de vianants")
	var inst := _instantiate_raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	# Cap asfalt a l'antic carrer de l'església ni a la zona del portal.
	var asphalt_meshes: Array[MeshInstance3D] = []
	_collect_asphalt(inst.get_node("World/Carreteres"), asphalt_meshes)
	var west_corridor := Rect2(-65.0, -37.0, 30.0, 12.0)
	var east_corridor := Rect2(34.0, -37.0, 45.0, 12.0)
	var boulevard := Rect2(-10.5, 22.0, 21.0, 20.5)
	var bloquejats := 0
	for mi in asphalt_meshes:
		for tri in _mesh_triangles(mi):
			var a := Vector2((tri[0] as Vector3).x, (tri[0] as Vector3).z)
			var b := Vector2((tri[1] as Vector3).x, (tri[1] as Vector3).z)
			var c := Vector2((tri[2] as Vector3).x, (tri[2] as Vector3).z)
			if absf((b - a).cross(c - a)) < 0.0001:
				continue
			if _tri_hits_rect(a, b, c, west_corridor) \
					or _tri_hits_rect(a, b, c, east_corridor) \
					or _tri_hits_rect(a, b, c, boulevard):
				bloquejats += 1
	assert_eq(bloquejats, 0,
		"Encara hi ha asfalt a l'antic carrer de l'església, al camí de la platja o al Passeig del Sud")
	# El camí de la platja és una cinta de grava que arriba fins a la boira.
	var gate := inst.get_node_or_null("World/PortalDeLaPlatja") as Node3D
	assert_true(gate != null, "Falta el node del camí de la platja")
	if gate != null:
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes_named(gate, meshes)
		var found_gravel := false
		for mi in meshes:
			var mat := mi.material_override as StandardMaterial3D
			if mat != null and mat.albedo_texture != null \
					and mat.albedo_texture.resource_path.contains("gravel043"):
				found_gravel = true
				var aabb := mi.mesh.get_aabb()
				assert_true(aabb.size.x >= 120.0,
					"El camí de grava ha d'unir la plaça amb la boira (X %.1f)" % aabb.size.x)
				assert_true(aabb.end.x >= 155.0,
					"El camí de grava ha de continuar fins a la boira (X %.1f)" % aabb.end.x)
				assert_true(aabb.position.x <= 35.0,
					"El camí de grava ha de néixer a la vora de la plaça (X %.1f)" % aabb.position.x)
		assert_true(found_gravel, "El camí fins a la platja ha de portar grava PBR")
		assert_true(gate.get_node_or_null("SortidaPlatjaNaufragi") != null,
			"Falta la sortida automàtica dins del camí")
	var perimeter := _read_text("res://scripts/raso_perimeter.gd")
	assert_false(perimeter.contains("_build_naufragi_track"),
		"El perímetre no ha de posar plaques de sorra rectangulars al camí de la platja")
	# L'ala oest del passeig ocupa l'antic carrer i és de llosanes de formigó.
	var prom := inst.get_node_or_null("World/Carreteres/PasseigPeatonal") as Node3D
	assert_true(prom != null, "Falta el passeig peatonal")
	if prom != null:
		var tiles := prom.get_node_or_null("Llosanes") as Node3D
		assert_true(tiles != null, "Falten les llosanes del passeig")
		if tiles != null:
			var west_tiles := 0
			for c in tiles.get_children():
				if c is MeshInstance3D:
					var mi := c as MeshInstance3D
					assert_false(_is_asphalt(mi), "Les llosanes del passeig no poden ser d'asfalt")
					if mi.position.x < -36.0:
						west_tiles += 1
			assert_gt(west_tiles, 50,
				"L'ala oest del passeig ha de cobrir l'antic carrer de l'església amb llosanes")
