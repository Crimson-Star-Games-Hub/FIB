@tool
extends McpTestSuite
## Exteriors nous de l'hospital, l'església i el motel d'El Raso.

const HOSPITAL_PIECES := ["RB_HospitalTower", "RB_HospitalPorch", "RB_HospitalSign", "RB_HospitalHood"]
## Mitja amplada del pas que ha de quedar lliure davant de cada porta.
const PASSAGE_HALF := 0.45


func suite_name() -> String:
	return "raso_big_buildings"


func _raso() -> Node3D:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return null
	var inst := (load("res://scenes/raso.tscn") as PackedScene).instantiate() as Node3D
	tree.root.add_child(inst)
	track(inst)
	return inst




func _solids(node: Node, out: Array) -> void:
	if node is CollisionShape3D and (node as CollisionShape3D).shape is BoxShape3D:
		out.append(node)
	for child in node.get_children():
		if not child is Door:
			_solids(child, out)


func test_hospital_has_its_new_pieces() -> void:
	var inst := _raso()
	if inst == null:
		return
	var hospital := inst.get_node("World/HospitalGeneral")
	for piece in HOSPITAL_PIECES:
		var found := hospital.find_children("*" + piece + "*", "", true, false)
		assert_gt(found.size(), 0, "Falta %s a l'hospital" % piece)


func test_nothing_solid_blocks_the_front_doors() -> void:
	var inst := _raso()
	if inst == null:
		return
	# [edifici, porta, direcció cap enfora]
	for spec in [["HospitalGeneral", "PortaHospitalGeneral", Vector3(0, 0, 1)],
			["Esglesia", "PortaEsglesia", Vector3(0, 0, 1)],
			["Motel", "PortaMotelPlantaBaixa", Vector3(-1, 0, 0)],
			["Motel", "PortaMotelPlantaAlta", Vector3(-1, 0, 0)]]:
		var building := inst.get_node("World/" + String(spec[0]))
		var door := building.get_node(String(spec[1])) as Node3D
		var solids: Array = []
		_solids(building, solids)
		var out: Vector3 = spec[2]
		var side := out.cross(Vector3.UP)
		for step in [0.5, 1.0, 1.5, 2.0]:
			for lateral in [-PASSAGE_HALF, 0.0, PASSAGE_HALF]:
				var p: Vector3 = door.global_position + out * float(step) + side * float(lateral)
				for raw in solids:
					var shape := raw as CollisionShape3D
					var half := (shape.shape as BoxShape3D).size * 0.5
					var local := shape.global_transform.affine_inverse() * p
					assert_false(absf(local.x) < half.x and absf(local.y) < half.y and absf(local.z) < half.z,
						"%s bloquejada per %s" % [spec[1], shape.get_path()])


func test_porch_columns_are_solid() -> void:
	var inst := _raso()
	if inst == null:
		return
	var hospital := inst.get_node("World/HospitalGeneral") as Node3D
	var consts: Dictionary = load("res://scripts/raso_world.gd").get_script_constant_map()
	var front: float = float(consts["HOSPITAL_CZ"]) + float(consts["HOSPITAL_D"]) * 0.5
	var solids: Array = []
	_solids(hospital, solids)
	for out in HospitalFacade.PORCH_COLUMN_Z:
		for side: float in [-1.0, 1.0]:
			var p := hospital.global_position + Vector3(
				float(consts["HOSPITAL_CX"]) + side * HospitalFacade.PORCH_COLUMN_X, 1.0, front + out)
			var hit := false
			for raw in solids:
				var shape := raw as CollisionShape3D
				var half := (shape.shape as BoxShape3D).size * 0.5
				var local := (shape.global_transform.affine_inverse() * p).abs()
				hit = hit or (local.x < half.x and local.y < half.y and local.z < half.z)
			assert_true(hit, "El pilar del porxo a %s s'ha de poder tocar" % p)


func test_stained_glass_does_not_glow_outside() -> void:
	for mat_name in RasoMaterialLibrary.STAINED:
		var mat := RasoMaterialLibrary.get_material(mat_name)
		assert_true(mat is ShaderMaterial and mat.resource_name == mat_name,
			"%s ha de ser vidre fosc sense llum pròpia" % mat_name)
