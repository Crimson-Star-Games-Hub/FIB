@tool
extends McpTestSuite
## Proves del passeig peatonal entre el pàrquing de l'Hospital General i la
## Plaça Major d'El Raso (`scripts/raso_promenade.gd`): paviment de llosanes
## sense asfalt, relleu, enllaç amb el pàrquing i la plaça, carrer transversal
## tallat i mobiliari de vianants.

const RASO_WORLD := "res://scripts/raso_world.gd"
const PROMENADE := "res://scripts/raso_promenade.gd"
const RASO_SCENE := "res://scenes/raso.tscn"
const TERRAIN := "res://scripts/raso_terrain.gd"


func suite_name() -> String:
	return "raso_promenade"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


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


func _mesh_world_aabb(mi: MeshInstance3D) -> AABB:
	return mi.global_transform * mi.mesh.get_aabb()


func _is_asphalt(mi: MeshInstance3D) -> bool:
	var mat := mi.material_override as StandardMaterial3D
	return mat != null and mat.albedo_texture != null \
		and mat.albedo_texture.resource_path.contains("asphalt026c")


func _asphalt_hits_rect(mi: MeshInstance3D, rect: Rect2) -> bool:
	for s in range(mi.mesh.get_surface_count()):
		var arrays := mi.mesh.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if verts == null or verts.is_empty():
			continue
		var idx = arrays[Mesh.ARRAY_INDEX]
		var xf := mi.global_transform
		if idx != null and (idx as PackedInt32Array).size() >= 3:
			var indices: PackedInt32Array = idx
			for k in range(0, indices.size() - 2, 3):
				var p0 := xf * verts[indices[k]]
				var p1 := xf * verts[indices[k + 1]]
				var p2 := xf * verts[indices[k + 2]]
				if rect.has_point(Vector2(p0.x, p0.z)) or rect.has_point(Vector2(p1.x, p1.z)) \
						or rect.has_point(Vector2(p2.x, p2.z)):
					return true
		else:
			for k in range(0, verts.size() - 2, 3):
				var p0 := xf * verts[k]
				var p1 := xf * verts[k + 1]
				var p2 := xf * verts[k + 2]
				if rect.has_point(Vector2(p0.x, p0.z)) or rect.has_point(Vector2(p1.x, p1.z)) \
						or rect.has_point(Vector2(p2.x, p2.z)):
					return true
	return false


func test_promenade_is_wired_instead_of_north_road() -> void:
	var world := _read_text(RASO_WORLD)
	assert_contains(world, "raso_promenade.gd", "Falta el mòdul del passeig peatonal")
	assert_contains(world, "PROMENADE_SCRIPT.new(self).build(roads)",
		"El passeig peatonal s'ha de construir dins de les carreteres")
	assert_false(world.contains("_road_follow(roads, Vector3(0, 0, ROAD_Z0), Vector3(0, 0, PLAZA_Z0)"),
		"No hi pot haver cap carretera d'asfalt entre el pàrquing i la plaça")
	# El cotxe que era al mig del carrer passa a la fila de places del pàrquing.
	assert_false(world.contains("_build_car(_g(Vector3(3.5, 0.0, -48.0))"),
		"El cotxe del mig del carrer ha de desaparèixer del passeig")
	assert_contains(world, "_build_car(_g(Vector3(4.5, 0.0, front_z + 3.0))",
		"El cotxe del carrer ha d'ocupar la plaça lliure del pàrquing")
	assert_contains(world, "PROMENADE_SCRIPT.contains_point(x, z, 0.8)",
		"La vegetació seca no ha de créixer damunt del paviment del passeig")
	# Els antics carrers transversals (Z −31 i Z 32) ja no són carreteres:
	# l'oest és l'ala peatonal del passeig i el sud s'ha eliminat del tot.
	assert_false(world.contains("_road_follow(roads, Vector3(-66, 0, 32)"),
		"El carrer transversal sud (Z 32) no pot continuar existint")
	assert_false(world.contains("PROMENADE_SCRIPT.CROSS_ROAD_Z"),
		"El carrer transversal de l'església no ha de creuar el passeig")
	assert_contains(world, "AsfaltAccesAparcament",
		"L'accés rodat al pàrquing ha d'enllaçar amb la carretera del nord")
	assert_contains(world, "STREET_DETAILS_SCRIPT.new(self).build(roads",
		"Els carrers han de construir vores, voreres i passos d'aigua amb RasoStreetDetails")
	var details := _read_text("res://scripts/raso_street_details.gd")
	assert_contains(details, "VoreraOestEnllac",
		"L'enllaç oest ha de tenir voreres per no tocar directament les cases")
	assert_contains(details, "CURB_TOP_OFFSET",
		"Les voreres han de quedar alçades amb una vora pròpia")
	var script := load(PROMENADE) as Script
	assert_true(script != null, "raso_promenade.gd s'ha de poder carregar")
	if script == null:
		return
	var constants := script.get_script_constant_map()
	var z_north := float(constants.get("Z_NORTH", 0.0))
	var z_south := float(constants.get("Z_SOUTH", 0.0))
	assert_true(absf(z_north - (-56.0)) < 0.01,
		"El passeig ha de començar a la vora sud del pàrquing (Z -56)")
	assert_true(absf(z_south - (-30.0)) < 0.01,
		"El passeig ha d'acabar a la vora nord de la Plaça Major (Z -30)")
	var rects: Array = constants.get("FOOTPRINT_RECTS", [])
	assert_true(rects.size() >= 4, "El paviment ha de cobrir obertura, carreró, façanes i ala oest")


func test_promenade_footprint_avoids_buildings_and_covers_route() -> void:
	var script := load(PROMENADE) as Script
	if script == null:
		assert_true(false, "raso_promenade.gd s'ha de poder carregar")
		return
	var contains: Callable = Callable(script, "contains_point")
	assert_true(bool(contains.call(0.0, -44.0)), "La ruta central entre església i Ajuntament ha de ser paviment")
	assert_true(bool(contains.call(-9.0, -55.0)), "L'obertura del pàrquing ha de tenir paviment")
	assert_true(bool(contains.call(33.0, -34.0)), "El costat est de l'Ajuntament ha de quedar pavimentat")
	assert_true(bool(contains.call(-60.0, -33.0)) and bool(contains.call(-40.0, -33.0)),
		"L'ala oest del passeig ha d'ocupar l'antic carrer de l'església")
	assert_true(bool(contains.call(0.0, 30.0)), "El Passeig del Sud ha d'unir la plaça amb el Carrer Major")
	assert_false(bool(contains.call(0.0, 44.0)), "El Passeig del Sud no pot entrar dins del Carrer Major asfaltat")
	assert_true(bool(contains.call(33.0, -31.0)) and bool(contains.call(-35.0, -31.0)),
		"La franja davant de les façanes ha d'arribar a les dues vores de la plaça")
	assert_false(bool(contains.call(0.0, -60.0)), "El pàrquing no és part del passeig")
	assert_false(bool(contains.call(-28.0, -42.0)), "El paviment no pot entrar dins l'església")
	assert_false(bool(contains.call(19.0, -42.0)), "El paviment no pot entrar dins l'Ajuntament")
	assert_false(bool(contains.call(-54.0, -44.0)), "El paviment no pot entrar dins la casa aïllada")
	assert_false(bool(contains.call(-44.0, -24.0)), "El paviment no pot entrar dins la casa del barri oest")


func test_promenade_builds_paving_furniture_and_no_asphalt() -> void:
	var inst := _instantiate_raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var prom := inst.get_node_or_null("World/Carreteres/PasseigPeatonal") as Node3D
	assert_true(prom != null, "Falta el node PasseigPeatonal dins de Carreteres")
	if prom == null:
		return
	var tiles := prom.get_node_or_null("Llosanes") as Node3D
	assert_true(tiles != null, "El passeig ha de tenir llosanes")
	var terrain = load(TERRAIN)
	var script := load(PROMENADE) as Script
	if tiles != null and terrain != null and script != null:
		assert_gt(tiles.get_child_count(), 300,
			"El paviment ha de cobrir tota la superfície amb llosanes (n'hi ha %d)" % tiles.get_child_count())
		var contains: Callable = Callable(script, "contains_point")
		var on_ramp := 0
		for c in tiles.get_children():
			if not (c is MeshInstance3D):
				continue
			var mi := c as MeshInstance3D
			assert_true(bool(contains.call(mi.position.x, mi.position.z)),
				"Hi ha una llosana fora del paviment a (%.1f, %.1f)" % [mi.position.x, mi.position.z])
			var expected_y := float(terrain.height(mi.position.x, mi.position.z)) + 0.06 - 0.0225
			assert_true(absf(mi.position.y - expected_y) < 0.03,
				"Les llosanes han de seguir el relleu del terreny a (%.1f, %.1f)" % [
					mi.position.x, mi.position.z])
			if mi.position.z > -53.0 and mi.position.z < -46.0:
				on_ramp += 1
		assert_gt(on_ramp, 20, "Les llosanes han de cobrir la rampa de l'hospital")
		# La primera fila de llosanes queda enrasada amb l'asfalt del pàrquing
		# (terreny 0,8 + 0,06 = 0,86 m) i la darrera toca la Plaça Major.
		var nearest_gate_y := INF
		for c in tiles.get_children():
			if not (c is MeshInstance3D):
				continue
			var mi := c as MeshInstance3D
			if absf(mi.position.x - 0.5) < 0.2 and absf(mi.position.z - (-55.0)) < 0.2:
				nearest_gate_y = mi.position.y + 0.0225
		assert_true(nearest_gate_y < INF and absf(nearest_gate_y - 0.86) < 0.03,
			"El passeig ha de quedar enrasat amb el pàrquing (alçada %.3f)" % nearest_gate_y)
	var bollards := prom.get_node_or_null("Bolards") as Node3D
	assert_true(bollards != null and bollards.get_child_count() >= 18,
		"Els bolards han de marcar l'entrada del pàrquing i les boques dels carrers")
	var benches := prom.get_node_or_null("Bancs") as Node3D
	assert_true(benches != null and benches.get_child_count() >= 2,
		"El passeig ha de tenir bancs de vianants")
	# Cap asfalt dins de la zona de vianants (ni el carrer Major nord ni el
	# transversal de l'església no poden traspassar el paviment). Es comproven
	# els vèrtexs reals de cada malla perquè les cintes corbes tenen AABB grans.
	var roads := inst.get_node_or_null("World/Carreteres") as Node3D
	var inner := Rect2(-19.0, -55.0, 26.0, 24.0)
	for c in roads.get_children():
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			if _is_asphalt(mi):
				assert_false(_asphalt_hits_rect(mi, inner),
					"Hi ha asfalt dins del passeig peatonal (%s)" % String(mi.name))
	# Les llosanes són de formigó, no asfalt.
	if tiles != null:
		var saw_material := false
		for c in tiles.get_children():
			if c is MeshInstance3D:
				var mi := c as MeshInstance3D
				assert_false(_is_asphalt(mi), "Les llosanes no poden ser d'asfalt")
				assert_true(mi.material_override != null,
					"Totes les llosanes han de portar un material PBR de formigó")
				saw_material = saw_material or mi.material_override != null
		assert_true(saw_material, "Les llosanes han de portar materials PBR de formigó")
