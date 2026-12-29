@tool
extends McpTestSuite
## Zona pilot de la fase 4 gràfica: plaça i Carrer Major d'El Raso.

const PILOT := preload("res://scripts/raso_pilot_zone.gd")
const DRESSER := preload("res://scripts/raso_facade_dresser.gd")
const RASO_SCENE := "res://scenes/raso.tscn"
const NEW_MODELS := {
	"car_saloon": 15000, "car_saloon_wreck": 15000, "rubble_chunks": 9000,
	"lamp_column": 3000, "bench_iron": 6500, "bus_shelter": 6500, "manhole_frame": 1500,
	"facade_shutter": 1500, "facade_downpipe": 2000, "facade_aircon": 5000,
}
const HOUSES_IN_ZONE := 8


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


func test_only_the_pilot_zone_changes_models() -> void:
	assert_eq(PILOT.asset_for("car", 0.0, 0.0), "car_saloon", "La plaça porta el cotxe nou")
	assert_eq(PILOT.asset_for("rubble", 0.0, 46.0), "rubble_chunks", "El carrer porta la runa nova")
	for p in [Vector2(60.0, -30.0), Vector2(-61.0, 18.0), Vector2(0.0, -50.0), Vector2(0.0, 90.0)]:
		assert_eq(PILOT.asset_for("car", p.x, p.y), "car", "Fora de la zona no canvia res (%s)" % p)
	assert_eq(PILOT.asset_for("crate", 0.0, 0.0), "crate", "El que no té recanvi es queda igual")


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
			PILOT.paving(&"panot"), PILOT.street_asphalt()]:
		assert_true(wet.has(mat.shader.resource_path), "%s no es mulla" % mat.resource_name)
		for tex in ["albedo_tex", "normal_tex", "orm_tex"]:
			assert_true(mat.get_shader_parameter(tex) != null, "%s sense %s" % [mat.resource_name, tex])
	assert_true(float(RasoRoadBuilder.asphalt_material().get_shader_parameter("street_detail") \
		if RasoRoadBuilder.asphalt_material().get_shader_parameter("street_detail") != null else 0.0) == 0.0,
		"La resta de carreteres no han de portar el detall del Carrer Major")


func test_zone_is_dressed_and_old_props_are_gone() -> void:
	var inst := _raso()
	if inst == null:
		skip("No hi ha SceneTree disponible")
		return
	var facades := inst.find_children("DetallsFacana", "", true, false)
	assert_eq(facades.size(), HOUSES_IN_ZONE, "Cases vestides: %d" % facades.size())
	for facade in facades:
		for child in facade.get_children():
			if child is MeshInstance3D and (child as MeshInstance3D).mesh is ArrayMesh:
				var arrays := (child as MeshInstance3D).mesh.surface_get_arrays(0)
				assert_true(arrays[Mesh.ARRAY_INDEX] != null,
					"Una malla sense índexs desapareix en fusionar-se")
	for raw in inst.find_children("Hero_RB_*", "Node3D", true, false):
		var node := raw as Node3D
		var p := node.global_position
		if not PILOT.contains(p.x, p.z):
			continue
		for old in ["CarSedan", "CarWreck", "RubblePile", "StreetLamp", "BusStop"]:
			assert_false(String(node.name).contains(old), "Queda un %s a %s" % [old, p])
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
