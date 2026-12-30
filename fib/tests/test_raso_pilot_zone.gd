@tool
extends McpTestSuite
## Models, terres i vegetació nous d'El Raso (fase 4 gràfica).

const PILOT := preload("res://scripts/raso_pilot_zone.gd")
const DRESSER := preload("res://scripts/raso_facade_dresser.gd")
const RASO_SCENE := "res://scenes/raso.tscn"
const NEW_MODELS := {
	"car_saloon": 15000, "car_saloon_wreck": 15000, "rubble_chunks": 9000,
	"lamp_column": 3000, "bench_iron": 6500, "bus_shelter": 6500, "manhole_frame": 1500,
	"facade_shutter": 1500, "facade_downpipe": 2000, "facade_aircon": 5000,
	"dead_tree_oak": 8000, "dead_tree_olive": 8000, "fountain_stone": 13000,
	"power_pole_wood": 5000, "ruin_wall": 12000,
}
const HOUSES := 15
const OLD_PROPS: Array[String] = ["CarSedan", "CarWreck", "RubblePile", "StreetLamp", "BusStop",
	"PlazaFountain", "PowerPole", "DeadTree"]


func suite_name() -> String:
	return "raso_pilot_zone"


func _raso() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		return null
	var inst := (load(RASO_SCENE) as PackedScene).instantiate()
	tree.root.add_child(inst)
	track(inst)
	return inst


func test_every_replacement_is_a_new_model() -> void:
	for old in PILOT.REPLACEMENTS:
		assert_true(NEW_MODELS.has(PILOT.asset_for(old)), "%s no té recanvi amb pressupost" % old)
	assert_eq(PILOT.asset_for("crate"), "crate", "El que no té recanvi es queda igual")
	var kinds := {}
	for x in range(-30, 31, 6):
		var tree: Array = PILOT.dead_tree_for(Vector3(float(x), 0.0, 4.0))
		kinds[tree[0]] = true
		assert_true(NEW_MODELS.has(tree[0]), "Arbre desconegut: %s" % tree[0])
	assert_eq(kinds.size(), PILOT.DEAD_TREES.size(), "S'han de veure totes les espècies")


func test_new_models_load_within_budget_and_with_materials() -> void:
	for alias in NEW_MODELS:
		var node := RasoAssets.spawn(track_root(), alias, Vector3.ZERO)
		assert_true(node != null, "No es pot carregar %s" % alias)
		if node == null:
			continue
		var tris := 0
		for raw in node.find_children("*", "MeshInstance3D", true, false):
			var mi := raw as MeshInstance3D
			for i in range(mi.mesh.get_surface_count()):
				tris += (mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
				assert_true(mi.get_surface_override_material(i) != null,
					"%s: el material %s no és a la biblioteca" % [
						alias, mi.mesh.surface_get_material(i).resource_name])
		assert_gt(tris, 100, "%s no té malla" % alias)
		assert_true(tris <= int(NEW_MODELS[alias]), "%s té %d triangles" % [alias, tris])


func track_root() -> Node3D:
	var root := Node3D.new()
	track(root)
	return root


func test_ground_shaders_get_wet_with_the_rain() -> void:
	var wet: Array = load("res://scripts/sky_weather.gd").WET_SHADERS
	for mat: ShaderMaterial in [PILOT.paving(&"slabs"), PILOT.paving(&"setts"),
			PILOT.paving(&"panot"), PILOT.paving(&"pads"),
			PILOT.street_asphalt(), RasoRoadBuilder.asphalt_material()]:
		assert_true(wet.has(mat.shader.resource_path), "%s no es mulla" % mat.resource_name)
		for tex in ["albedo_tex", "normal_tex", "orm_tex"]:
			assert_true(mat.get_shader_parameter(tex) != null, "%s sense %s" % [mat.resource_name, tex])
	assert_true(RasoRoadBuilder.asphalt_material().get_shader_parameter("street_marks") == null,
		"El pas de vianants només va al Carrer Major")


func test_zone_is_dressed_and_old_props_are_gone() -> void:
	var inst := _raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var facades := inst.find_children("DetallsFacana", "", true, false)
	assert_eq(facades.size(), HOUSES, "Cases vestides: %d" % facades.size())
	for facade in facades:
		for child in facade.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).mesh is ArrayMesh:
				var arrays := (child as MeshInstance3D).mesh.surface_get_arrays(0)
				assert_true(arrays[Mesh.ARRAY_INDEX] != null,
					"Una malla sense índexs desapareix en fusionar-se")
	for raw in inst.find_children("Hero_RB_*", "Node3D", true, false):
		var node := raw as Node3D
		for old in OLD_PROPS:
			assert_false(node.name.trim_prefix("Hero_RB_").rstrip("0123456789") == old,
				"Queda un %s a %s" % [old, node.global_position])
	assert_true(inst.find_child("CablesElectrics", true, false) != null, "Falten els cables")


func test_cars_keep_their_colour() -> void:
	var seen := {}
	for p in [Vector3(-22.0, 0.1, 12.0), Vector3(23.0, 0.1, 12.0), Vector3(-23.0, 0.1, -18.0),
			Vector3(22.0, 0.1, -19.0), Vector3(-3.0, 0.0, 8.0), Vector3(-4.0, 0.0, 60.0)]:
		var names: Array[String] = []
		for k in range(2):
			var car := RasoAssets.spawn(track_root(), "car_saloon", Vector3.ZERO)
			PILOT.paint_car(car, p)
			for raw in car.find_children("*", "MeshInstance3D", true, false):
				var mi := raw as MeshInstance3D
				for i in range(mi.mesh.get_surface_count()):
					if mi.mesh.surface_get_material(i).resource_name == "MAT_CarPaint":
						names.append(mi.get_surface_override_material(i).resource_name)
		assert_true(names.size() >= 2 and names[0] == names[-1], "El color ha de ser estable a %s" % p)
		seen[names[0]] = true
	assert_gt(seen.size(), 2, "Els cotxes han de tenir colors variats")


func test_grass_grows_only_on_free_ground() -> void:
	var inst := _raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var world := inst.get_node("World") as Node3D
	var yards := RasoYards.new(world)
	yards._read_blocked()
	assert_gt(yards._blocked.size(), 60, "S'han de llegir els edificis i el mobiliari")
	# Sense pantalla el MultiMesh no torna les posicions: es revisa la llista.
	var plants := yards._entries()
	assert_gt(plants.size(), 200, "Hi ha poca herba (%d)" % plants.size())
	for plant in plants:
		var p: Vector3 = (plant[0] as Transform3D).origin
		assert_true(yards._wall_distance(Vector2(p.x, p.z)) > 0.0, "Herba dins d'una peça a %s" % p)
	var lots := inst.find_children("Herba_*", "MultiMeshInstance3D", true, false)
	assert_gt(lots.size(), 0, "L'herba ha de ser al món")
	for lot in lots:
		assert_gt((lot as MultiMeshInstance3D).visibility_range_end, 0.0, "L'herba ha de desaparèixer de lluny")


func test_ruined_walls_block_the_way() -> void:
	var inst := _raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var yards := RasoYards.new(inst.get_node("World"))
	yards._read_blocked()
	var walls := inst.find_children("Hero_RB_RuinWall*", "Node3D", true, false)
	assert_gt(walls.size(), 6, "Falten tàpies en ruïnes")
	for wall in walls:
		var p := (wall as Node3D).global_position
		assert_true(yards._wall_distance(Vector2(p.x, p.z)) <= 0.0, "La tàpia de %s es travessa" % p)


## Els camins de les dues portes: cara de dalt sencera i amb la normal amunt.
func test_gate_roads_have_no_holes() -> void:
	var inst := _raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var width := {"VoralsCiutat": 8.0, "AsfaltCiutat": 5.6, "VoralsDeGrava": 6.3, "TerraDelCami": 4.4}
	for node_name in width:
		var mi := inst.find_child(node_name, true, false) as MeshInstance3D
		assert_true(mi != null, "Falta %s" % node_name)
		if mi == null:
			continue
		var arrays := mi.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var signed_area := 0.0
		for i in range(0, verts.size(), 3):
			if normals[i].y > 0.9:
				signed_area += (verts[i + 2] - verts[i]).cross(verts[i + 1] - verts[i]).y * 0.5
		var box := mi.mesh.get_aabb().size
		assert_gt(signed_area, box.x * float(width[node_name]) * 0.97, "%s té forats" % node_name)
