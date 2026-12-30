@tool
extends McpTestSuite
## Interiors d'El Raso: acabats de les cases dels veïns i de l'hospital.

const TILE_SHADER := "res://shaders/interior_tiles.gdshader"


func suite_name() -> String:
	return "raso_interiors"


func _meshes(node: Node) -> Array:
	return node.find_children("*", "MeshInstance3D", true, false)


func test_every_house_has_its_own_finishes() -> void:
	var seen := {}
	for raw in HouseRegistry.house_ids():
		var id := String(raw)
		assert_true(CasaRasoFinishes.HOUSES.has(id), "Falten els acabats de la casa '%s'" % id)
		var key := str(CasaRasoFinishes.finish_for(StringName(id)))
		assert_false(seen.has(key), "Dues cases no poden tenir els mateixos acabats (%s)" % id)
		seen[key] = true


func test_house_shell_covers_every_surface_and_fits_the_room() -> void:
	var holder := Node3D.new()
	track(holder)
	var node: Node3D = RasoAssets.spawn(holder, "house_interior", Vector3.ZERO)
	assert_true(node != null, "Ha d'existir RB_HouseInterior")
	if node == null:
		return
	var materials := CasaRasoFinishes.shell_materials(&"pilar")
	CasaRasoFinishes.apply(node, materials)
	var tris := 0
	for mi: MeshInstance3D in _meshes(node):
		for s in range(mi.mesh.get_surface_count()):
			tris += (mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			var mat := mi.get_active_material(s)
			assert_true(mat != null, "Superfície %d sense material" % s)
			if mat is StandardMaterial3D and not (mat as StandardMaterial3D).emission_enabled:
				assert_true((mat as StandardMaterial3D).albedo_texture != null, "Cap color pla a la closca")
	assert_gt(tris, 3000, "La closca ha de tenir bigues, voltes i finestres modelades")
	assert_true(tris < 12000, "La closca ha de ser lleugera (%d triangles)" % tris)


func test_house_furniture_keeps_clear_of_hearth_and_window() -> void:
	var wardrobe := CasaRasoLayout.WARDROBE_POS.z
	assert_true(wardrobe - 0.67 > -1.83, "L'armari no ha de tapar la finestra de l'est")
	assert_true(wardrobe + 0.67 < CasaRasoShell.HEARTH_Z - CasaRasoShell.HEARTH_SIZE.z * 0.5,
		"L'armari no ha d'envair la llar de foc")


func test_hospital_floor_covers_building_without_overlap() -> void:
	var root := Node3D.new()
	track(root)
	HospitalFinishes.build_floor(root, Vector2(64.0, 56.0))
	var sheets: Array = []
	var area := 0.0
	for mi: MeshInstance3D in _meshes(root):
		var size := (mi.mesh as PlaneMesh).size
		sheets.append(Rect2(Vector2(mi.position.x, mi.position.z) - size * 0.5, size))
		area += size.x * size.y
		assert_eq((mi.material_override as ShaderMaterial).shader.resource_path, TILE_SHADER, "Terra amb el shader de rajoles")
	assert_true(absf(area - 64.0 * 56.0) < 0.1, "El terra ha de cobrir tota la planta")
	for i in range(sheets.size()):
		for j in range(i + 1, sheets.size()):
			assert_false((sheets[i] as Rect2).grow(-0.001).intersects(sheets[j]), "Dues làmines de terra no es poden trepitjar")


func test_hospital_ceiling_leaves_stairs_and_lifts_open() -> void:
	var root := Node3D.new()
	track(root)
	var stairs: Rect2 = HospitalCore.STAIR_OPENING
	HospitalFinishes.build_ceiling(root, Vector2(31.9, 27.9), stairs, StandardMaterial3D.new())
	var ceiling := root.get_node_or_null("CelRas") as MeshInstance3D
	assert_true(ceiling != null, "Ha d'existir el cel ras")
	if ceiling == null:
		return
	var verts: PackedVector3Array = ceiling.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = ceiling.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	var inside := 0
	var up := 0
	for i in range(0, verts.size(), 3):
		var c := (verts[i] + verts[i + 1] + verts[i + 2]) / 3.0
		if stairs.has_point(Vector2(c.x, c.z)) or HospitalFinishes.LIFT_RECT.has_point(Vector2(c.x, c.z)):
			inside += 1
		if normals[i].y > -0.9:
			up += 1
	assert_eq(inside, 0, "Cap placa no pot tapar l'escala ni els ascensors")
	assert_eq(up, 0, "Les plaques han de mirar avall")
	assert_gt(verts.size(), 6000, "El cel ras ha de cobrir la planta")
	assert_true(HospitalFinishes.CEILING_Y > 5.7, "El cel ras ha de quedar per sobre de les finestres")


func test_hospital_curtains_are_pleated_and_opaque() -> void:
	var mesh := HospitalFinishes.curtain_mesh(1.2, 2.4, 3)
	assert_gt(mesh.get_aabb().size.z, 0.05, "La cortina ha de tenir plecs reals")
	assert_true(mesh.get_aabb().size.z < 0.25, "La cortina no ha d'envair la sala")
	var cloth := HospitalFinishes.curtain_cloth()
	assert_eq(cloth.transparency, BaseMaterial3D.TRANSPARENCY_DISABLED, "Roba opaca, no plàstic transparent")
	assert_true(cloth.albedo_texture != null and cloth.normal_enabled, "Roba amb textura PBR")


func test_hospital_walls_have_tiled_dado() -> void:
	var world := Node3D.new()
	track(world)
	var shell := HospitalShell.new(world, [], [])
	shell.build_interior_walls()
	var dados := 0
	for mi: MeshInstance3D in _meshes(world):
		if mi.material_override == shell._dado_mat:
			dados += 1
			var size := mi.get_aabb().size
			assert_gt(minf(size.x, size.z), HospitalShell.WALL_T, "El sòcol ha de sobresortir del mur")
			assert_true(size.y <= HospitalFinishes.DADO_H + 0.02, "El sòcol no pot passar del llistó")
	assert_gt(dados, 15, "Tots els trams de paret interior han de tenir sòcol")
