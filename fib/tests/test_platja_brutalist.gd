@tool
extends McpTestSuite
## Proves del kit Brutalista/Racionalista de la **Platja del Naufragi**:
## 34 models GLB fets a Blender, materials PBR, arquitectura costanera i
## substitució dels packs retro i dels blocs procedurals.

const REQUIRED_ALIASES := [
	&"ship", &"container_blue", &"container_orange", &"container_green",
	&"container_white", &"lighthouse", &"coast_station", &"jetty_slab",
	&"jetty_broken", &"breakwater", &"seawall", &"guardrail", &"fita",
	&"lifeboat", &"crate", &"crate_open", &"barrel_blue", &"barrel_rust",
	&"pallet", &"rope_coil", &"campfire", &"scav_tent", &"drift_log_a",
	&"drift_log_b", &"hull_plate", &"buoy", &"pine_a", &"pine_b", &"shrub",
	&"dune_grass", &"dune_a", &"dune_b", &"rubble", &"kelp",
]

const PLATJA_MATERIALS := [
	"MAT_CoastConcrete", "MAT_CoastConcreteDark", "MAT_CoastSand",
	"MAT_Seaweed", "MAT_ShipHull", "MAT_ShipRed", "MAT_ShipDeck",
	"MAT_ShipWhite", "MAT_ShipVoid", "MAT_ContainerFrame",
	"MAT_ContainerBlue", "MAT_ContainerOrange", "MAT_ContainerGreen",
	"MAT_ContainerWhite", "MAT_BoatOrange", "MAT_MooringRope", "MAT_Tarp",
	"MAT_DriftWood", "MAT_DriftWoodDark", "MAT_PineBark", "MAT_PineNeedles",
	"MAT_DuneGrass",
]
const SPECIAL_MATERIALS := [
	"MAT_BeaconLamp", "MAT_PorchLamp", "MAT_CampfireFlame", "MAT_Ember",
]
const COAST_PBR := [&"coast_sand", &"coast_sand_wet", &"coast_gravel"]


func suite_name() -> String:
	return "platja_brutalist"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_platja(alias: StringName) -> Node3D:
	var path := MansionAssets.platja_path_for(String(alias))
	assert_true(ResourceLoader.exists(path), "Falta el GLB %s" % path)
	var ps := load(path) as PackedScene
	assert_true(ps != null, "No es pot carregar %s" % path)
	var inst := ps.instantiate() as Node3D
	assert_true(inst != null, "No s'ha pogut instanciar %s" % path)
	return inst


func _aabb(node: Node3D) -> AABB:
	var boxes: Array[AABB] = []
	MansionAssets._collect_aabbs(node, Transform3D.IDENTITY, boxes)
	assert_gt(boxes.size(), 0, "L'asset %s ha de tenir malla" % node.name)
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for c in node.get_children():
		_collect_meshes(c, out)


func test_platja_scene_uses_brutalist_kit_without_packs() -> void:
	var scene_text := _read_text("res://scenes/platja_naufragi.tscn")
	assert_contains(scene_text, "res://scripts/platja_naufragi_world.gd", "Falta el món")
	assert_false(scene_text.contains("pack_prop_dresser.gd"), "La platja no ha de portar PackPropDresser")
	var world_text := _read_text("res://scripts/platja_naufragi_world.gd")
	assert_contains(world_text, "PlatjaShellScript", "El món ha de delegar l'obra civil a PlatjaShell")
	assert_contains(world_text, "naufragi_builder.gd", "El buc ha de viure al seu mòdul")
	assert_contains(world_text, "platja_dresser.gd", "La decoració ha de viure al seu mòdul")
	assert_false(world_text.contains("assets/Production"), "El món no ha de referenciar assets/Production")
	var shell_text := _read_text("res://scripts/platja_shell.gd")
	for expected in ["spawn_platja", "build_lighthouse", "build_coast_station",
			"build_seawall", "build_breakwater", "build_jetty",
			"build_path_rails", "build_fita", "FitaDeLaPlatja"]:
		assert_contains(shell_text, expected, "Falta '%s' a PlatjaShell" % expected)
	assert_false(shell_text.contains("assets/Production"), "PlatjaShell no ha de referenciar assets/Production")
	var builder_text := _read_text("res://scripts/platja_builder.gd")
	assert_contains(builder_text, "sea_water.gdshader", "El mar ha de fer servir el shader d'aigua")
	assert_contains(builder_text, "PBR_LIBRARY", "La sorra i la grava han de ser PBR")
	assert_false(builder_text.contains("make_metal(HULL"), "Fora la paleta procedural del buc")
	var dresser_text := _read_text("res://scripts/platja_dresser.gd")
	for expected in ["scav_tent", "lifeboat", "hull_plate",
			"drift_log_a", "drift_log_b", "dune_grass", "kelp", "PlatjaTerrain.rest"]:
		assert_contains(dresser_text, expected, "Falta '%s' al dresser" % expected)
	for expected in ["camp_fire.gd", "platja_forest.gd"]:
		assert_contains(dresser_text, expected, "El dresser ha de reutilitzar '%s'" % expected)
	assert_false(dresser_text.contains("\"pine_a\"") or dresser_text.contains("\"pine_b\""),
		"Els pins low-poly no s'han de fer servir a la platja")
	assert_false(dresser_text.contains("assets/Production"), "El dresser no ha de referenciar assets/Production")
	for path in ["res://scripts/platja_naufragi_world.gd", "res://scripts/platja_dresser.gd",
			"res://scripts/naufragi_builder.gd", "res://scripts/platja_shell.gd"]:
		assert_false(_read_text(path).contains("retro_nature_pack"),
			"%s encara referencia retro_nature_pack" % path)


func test_platja_all_assets_exist_with_materials_and_vertex_masks() -> void:
	assert_eq(MansionAssets.PLATJA_MODELS.size(), REQUIRED_ALIASES.size(),
		"El kit de la platja ha de registrar tots els models")
	for alias in REQUIRED_ALIASES:
		assert_true(MansionAssets.PLATJA_MODELS.has(alias), "Àlies platja '%s' registrat" % alias)
		var inst := _load_platja(alias)
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		assert_gt(meshes.size(), 0, "%s ha de tenir una malla" % alias)
		var surfaces := 0
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				surfaces += 1
				var mat := mi.mesh.surface_get_material(s)
				assert_true(mat != null, "%s superfície %d sense material" % [alias, s])
				var mat_name := String(mat.resource_name)
				assert_true(mat_name.begins_with("MAT_"), "%s: material MAT_* (trobat %s)" % [alias, mat_name])
				assert_true(HeroMaterialLibrary.get_material(mat_name) != null,
					"%s: material hero '%s' inexistent" % [alias, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex de desgast" % [alias, s])
		assert_gt(surfaces, 0, "%s ha de tenir superfícies" % alias)
		var box := _aabb(inst)
		assert_gt(box.size.y, 0.05, "%s ha de tenir gruix real" % alias)
		inst.free()


func test_platja_assets_real_world_scale_and_origins() -> void:
	var checks := {
		&"ship": {"size": Vector3(10.2, 22.2, 47.5), "tol": 1.8, "min_y": -2.0},
		&"container_blue": {"size": Vector3(6.22, 2.53, 2.48), "tol": 0.25, "min_y": 0.0},
		&"lighthouse": {"size": Vector3(9.85, 22.28, 7.10), "tol": 0.8, "min_y": 0.0},
		&"seawall": {"size": Vector3(6.04, 2.36, 1.44), "tol": 0.25, "min_y": 0.0},
		&"fita": {"size": Vector3(1.05, 1.88, 0.75), "tol": 0.12, "min_y": 0.0},
		&"lifeboat": {"size": Vector3(2.10, 1.08, 5.43), "tol": 0.25, "min_y": 0.0},
		&"crate": {"size": Vector3(0.95, 0.92, 0.79), "tol": 0.12, "min_y": 0.0},
		&"barrel_rust": {"size": Vector3(0.63, 0.93, 0.63), "tol": 0.1, "min_y": 0.0},
		&"scav_tent": {"size": Vector3(5.36, 2.66, 5.20), "tol": 0.5, "min_y": 0.0},
	}
	for alias in checks.keys():
		var inst := _load_platja(alias)
		var box := _aabb(inst)
		var spec: Dictionary = checks[alias]
		var exp: Vector3 = spec["size"]
		var tol: float = spec["tol"]
		assert_true(absf(box.size.x - exp.x) <= tol, "%s X %.2f vs %.2f" % [alias, box.size.x, exp.x])
		assert_true(absf(box.size.y - exp.y) <= tol, "%s Y %.2f vs %.2f" % [alias, box.size.y, exp.y])
		assert_true(absf(box.size.z - exp.z) <= tol, "%s Z %.2f vs %.2f" % [alias, box.size.z, exp.z])
		assert_true(absf(box.position.y - float(spec["min_y"])) <= 0.06,
			"%s origen Y %.3f vs %.3f" % [alias, box.position.y, float(spec["min_y"])])
		inst.free()
	# El far i la caseta són edificis alts; el moll té l'origen a la coberta.
	var station := _load_platja(&"coast_station")
	var sbox := _aabb(station)
	assert_true(sbox.size.x >= 7.0 and sbox.size.y >= 3.6, "La caseta ha de ser un edifici real")
	assert_true(absf(sbox.position.y) <= 0.06, "La caseta ha de reposar a Y=0")
	station.free()
	var jetty := _load_platja(&"jetty_slab")
	var jbox := _aabb(jetty)
	assert_true(absf(jbox.end.y - 1.2) <= 0.5, "El moll ha de tenir la coberta a prop de Y=0")
	assert_true(jbox.position.y <= -1.5, "El moll ha de baixar piles fins al fons")
	jetty.free()
	var pine := _load_platja(&"pine_a")
	var pbox := _aabb(pine)
	assert_true(pbox.size.y >= 7.5, "El pi ha de fer com a mínim 7,5 m")
	assert_true(absf(pbox.position.y) <= 0.06, "El pi ha de reposar a Y=0")
	pine.free()
	var dune := _load_platja(&"dune_b")
	var dbox := _aabb(dune)
	assert_true(dbox.size.y <= 0.8 and dbox.size.x >= 3.0, "La duna ha de ser baixa i ampla")
	assert_true(absf(dbox.position.y) <= 0.06, "La duna ha de reposar a Y=0")
	dune.free()


func test_platja_materials_and_shaders_present() -> void:
	for mat_name in PLATJA_MATERIALS:
		assert_true(HeroMaterialLibrary.DEFS.has(mat_name), "Falta el material '%s'" % mat_name)
		var m := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m is ShaderMaterial, "'%s' ha de ser ShaderMaterial" % mat_name)
		if m is ShaderMaterial:
			assert_true((m as ShaderMaterial).get_shader_parameter("albedo_tex") != null, "'%s' sense albedo" % mat_name)
	for mat_name in SPECIAL_MATERIALS:
		var m2 := HeroMaterialLibrary.get_material(mat_name)
		assert_true(m2 is StandardMaterial3D, "'%s' ha de ser StandardMaterial3D" % mat_name)
		if m2 is StandardMaterial3D:
			var sm := m2 as StandardMaterial3D
			assert_true(sm.emission_enabled, "'%s' ha de tenir emissió" % mat_name)
	for id in COAST_PBR:
		assert_true(PbrMaterialLibrary.has_textures(id), "Falta la textura PBR '%s'" % id)
		assert_true(PbrMaterialLibrary.MATERIALS.has(id), "Falta el material PBR '%s'" % id)
	# La sorra ha de ser fotogrametria real de platja (Poly Haven CC0), no
	# l'antic estuc tintat `ground080`.
	for id in [&"coast_sand", &"coast_sand_wet"]:
		var spec: Dictionary = PbrMaterialLibrary.MATERIALS[id]
		assert_eq(String(spec.get("source", "")), "polyhaven",
			"'%s' ha de venir d'una textura escanejada de Poly Haven" % id)
		var folder := String(spec.get("folder", ""))
		assert_true(folder.begins_with("coast_sand_"), "'%s' ha de fer servir una sorra de costa" % id)
		for suffix in ["diff", "nor_gl", "arm"]:
			var tex_path := "res://assets/polyhaven/%s/textures/%s_%s_2k.jpg" % [folder, folder, suffix]
			assert_true(ResourceLoader.exists(tex_path), "Falta la textura escanejada %s" % tex_path)
		var sand_mat := PbrMaterialLibrary.make(id)
		assert_true(sand_mat.albedo_texture != null and
			sand_mat.albedo_texture.resource_path.contains(folder),
			"'%s' ha de carregar l'albedo escanejat de %s" % [id, folder])
		assert_true(sand_mat.normal_texture != null and sand_mat.roughness_texture != null,
			"'%s' ha de tenir normal i ORM de la textura escanejada" % id)
	assert_eq(String(PbrMaterialLibrary.MATERIALS[&"coast_sand"].get("folder", "")),
		"coast_sand_02", "La sorra seca ha de ser la sorra gruixuda de platja")
	assert_eq(String(PbrMaterialLibrary.MATERIALS[&"coast_sand_wet"].get("folder", "")),
		"coast_sand_01", "La sorra humida ha de ser la sorra humida de platja")
	assert_true(FileAccess.file_exists("res://shaders/sea_water.gdshader"), "Falta el shader del mar")
	var world_text := _read_text("res://scripts/platja_naufragi_world.gd")
	assert_contains(world_text, "PlaneMesh", "El mar ha de ser una superfície amb onades")
	var shader_text := _read_text("res://shaders/sea_water.gdshader")
	assert_contains(shader_text, "foam", "El mar ha de tenir escuma a la vorera")
	assert_contains(shader_text, "fres", "El mar ha de tenir fresnel de posta de sol")
	assert_contains(shader_text, "hint_screen_texture", "El mar ha de refringir la escena per pantalla")
	assert_contains(shader_text, "hint_depth_texture", "La refracció ha de llegir la profunditat")
	assert_contains(shader_text, "refraction_strength", "Falta el control de refracció")
	assert_contains(shader_text, "absorption", "El mar ha de tenir absorció submarina")
	assert_contains(shader_text, "caustic", "El fons marí ha de rebre càustiques subtils")


func test_platja_map_and_cliffs_document_the_new_structures() -> void:
	var names: Array = []
	for room in MapScreen.rooms_in_map("platja_naufragi"):
		names.append(String(room.name))
	for expected in ["Embarcador", "Caseta de la costa", "Far", "Naufragi", "Cala del Naufragi"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa de la platja" % expected)
	var cliffs := _read_text("res://scripts/platja_cliffs.gd")
	assert_false(cliffs.contains("solid_box"),
		"Els penya-segats no han de fer servir cap caixa massissa (banc pla enorme)")
	assert_contains(cliffs, "_build_promontory", "Falta el promontori del far")
	assert_contains(cliffs, "rock_face_01", "Falta la cara de penya-segat escanejada")
