extends McpTestSuite
## Proves de la Fase B de qualitat d'assets: catàleg ampliat de textures PBR 2K,
## ORM empaquetat, shader triplanar en espai món amb detall/macro/desgast
## físic, i la passada de decals de brutícia i cartells.

const SETS_ROOT := "res://assets/materials/ambientcg/"
const DECALS_ROOT := "res://assets/materials/decals/"
const SHADER_PATH := "res://shaders/hero_pbr_body.gdshaderinc"
const PBR_BUILDER_PATH := "res://scripts/pbr_shader_material.gd"
const DECAL_PASS_PATH := "res://scripts/decal_pass.gd"

const SCENES_AND_ZONES := {
	"res://scenes/main.tscn": "mansion",
	"res://scenes/game.tscn": "hospital",
	"res://scenes/raso.tscn": "raso",
	"res://scenes/platja_naufragi.tscn": "platja",
	"res://scenes/camp_vandals.tscn": "camp_vandals",
	"res://scenes/esglesia.tscn": "esglesia",
	"res://scenes/ajuntament.tscn": "ajuntament",
	"res://scenes/motel.tscn": "motel",
	"res://scenes/casa_raso.tscn": "casa_raso",
	"res://scenes/catacumbes.tscn": "catacumbes",
	"res://scenes/clavegueram.tscn": "clavegueram",
	"res://scenes/bunker.tscn": "bunker",
	"res://scenes/fabrica_conserves.tscn": "fabrica_conserves",
	"res://scenes/fabrica_hierros.tscn": "fabrica_hierros",
	"res://scenes/fabrica_textiles.tscn": "fabrica_textiles",
}

const LIBRARY_DEFS := [
	[&"HeroMaterialLibrary", "res://scripts/hero_material_library.gd"],
	[&"BrutalistMaterialLibrary", "res://scripts/brutalist_material_library.gd"],
	[&"RasoMaterialLibrary", "res://scripts/raso_material_library.gd"],
	[&"CatacumbaMaterialLibrary", "res://scripts/catacumbes_material_library.gd"],
	[&"FactoryMaterialLibrary", "res://scripts/factory_material_library.gd"],
]


func suite_name() -> String:
	return "asset_materials"


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _set_folders() -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(SETS_ROOT)
	if dir == null:
		return out
	dir.list_dir_begin()
	var name := dir.get_next()
	while not name.is_empty():
		if dir.current_is_dir() and not name.begins_with("."):
			out.append(name)
		name = dir.get_next()
	dir.list_dir_end()
	out.sort()
	return out


func test_texture_catalogue_is_complete_and_bounded() -> void:
	var sets := _set_folders()
	assert_true(sets.size() >= 34 and sets.size() <= 65,
		"El catàleg ha de tenir entre 34 i 65 sets (n'hi ha %d)" % sets.size())
	for folder in sets:
		for slot in ["color", "normal", "orm"]:
			var path := "%s%s/%s_%s.jpg" % [SETS_ROOT, folder, folder, slot]
			if folder in ["test"]:
				continue
			assert_true(ResourceLoader.exists(path), "Falta la textura %s del set %s" % [slot, folder])
	var big := 0
	for folder in ["concrete034", "paintedplaster017", "metal009", "terrazzo005", "wood051",
			"ground080", "corrugatedsteel009", "bricks023"]:
		assert_true(sets.has(folder), "Falta el set nou '%s'" % folder)
		big += 1
	assert_eq(big, 8, "Els sets clau de la Fase B han d'existir")


func test_new_sets_have_vram_compressed_imports() -> void:
	for path in [
		"res://assets/materials/ambientcg/concrete034/concrete034_color.jpg.import",
		"res://assets/materials/ambientcg/concrete034/concrete034_normal.jpg.import",
		"res://assets/materials/ambientcg/concrete034/concrete034_orm.jpg.import",
	]:
		var imp := _text(path)
		assert_contains(imp, "compress/mode=2", "%s ha d'anar comprimit a VRAM" % path)
		assert_contains(imp, "mipmaps/generate=true", "%s ha de generar mipmaps" % path)
		assert_contains(imp, "detect_3d/compress_to=0", "%s no s'ha de reimportar sol" % path)
	assert_contains(_text("res://assets/materials/ambientcg/concrete034/concrete034_color.jpg.import"),
		"compress/high_quality=true", "L'albedo nou ha de fer servir BPTC d'alta qualitat")
	assert_contains(_text("res://assets/materials/ambientcg/concrete034/concrete034_normal.jpg.import"),
		"compress/normal_map=1", "La normal nova ha de ser tractada com a normal map")
	assert_contains(_text("res://assets/materials/ambientcg/concrete034/concrete034_orm.jpg.import"),
		"compress/normal_map=0", "L'ORM no és un normal map")


func test_all_library_folders_have_orm_and_variety() -> void:
	var all_folders := {}
	var total := 0
	for entry in LIBRARY_DEFS:
		var lib = load(entry[1])
		assert_true(lib != null, "Ha de carregar %s" % entry[0])
		if lib == null:
			continue
		var defs: Dictionary = lib.DEFS
		assert_true(defs.size() > 0, "%s ha de tenir DEFS" % entry[0])
		for mat_name in defs:
			var def: Dictionary = defs[mat_name]
			var folder := String(def.get("folder", ""))
			assert_true(folder != "", "%s/%s ha de tenir carpeta de textura" % [entry[0], mat_name])
			if folder == "":
				continue
			assert_true(ResourceLoader.exists("%s%s/%s_color.jpg" % [SETS_ROOT, folder, folder]),
				"%s/%s: falta albedo de '%s'" % [entry[0], mat_name, folder])
			assert_true(ResourceLoader.exists("%s%s/%s_normal.jpg" % [SETS_ROOT, folder, folder]),
				"%s/%s: falta normal de '%s'" % [entry[0], mat_name, folder])
			assert_true(ResourceLoader.exists("%s%s/%s_orm.jpg" % [SETS_ROOT, folder, folder]),
				"%s/%s: falta ORM de '%s'" % [entry[0], mat_name, folder])
			all_folders[folder] = int(all_folders.get(folder, 0)) + 1
			total += 1
	assert_true(all_folders.size() >= 28,
		"Els materials han de fer servir almenys 28 sets diferents (n'hi ha %d)" % all_folders.size())
	var max_count := 0
	var max_folder := ""
	for f in all_folders:
		if int(all_folders[f]) > max_count:
			max_count = int(all_folders[f])
			max_folder = String(f)
	assert_true(float(max_count) / float(max(total, 1)) <= 0.2,
		"Cap set no ha de superar el 20%% dels materials (ara '%s' és el %.0f%%)" % [
			max_folder, 100.0 * float(max_count) / float(max(total, 1))])
	assert_false(all_folders.has("plaster001") and int(all_folders["plaster001"]) > total / 4,
		"plaster001 ja no pot ser el set de gairebé tot")
	# `corrugatedsteel009` ja no cal: la xapa ondulada és geometria.
	for must in ["concrete034", "concrete036", "metal009", "metal053c", "terrazzo005",
			"paintedplaster017", "ground080", "fabric019", "wood051"]:
		assert_true(all_folders.has(must), "Cap material no fa servir el set nou '%s'" % must)


func test_shader_materials_use_orm_and_face_b_params() -> void:
	var sample := [
		[HeroMaterialLibrary, &"MAT_ConcreteRaw"], [HeroMaterialLibrary, &"MAT_Steel"],
		[HeroMaterialLibrary, &"MAT_Rust"], [HeroMaterialLibrary, &"MAT_BrickRaw"],
		[HeroMaterialLibrary, &"MAT_MarbleDark"], [BrutalistMaterialLibrary, &"MAT_WetConcrete"],
		[RasoMaterialLibrary, &"MAT_CarBlue"], [CatacumbaMaterialLibrary, &"MAT_CryptBone"],
		[FactoryMaterialLibrary, &"MAT_FactoryBelt"],
	]
	for entry in sample:
		var mat_name = entry[1]
		var m = entry[0].get_material(mat_name)
		assert_true(m is ShaderMaterial, "%s ha de ser ShaderMaterial" % mat_name)
		if not (m is ShaderMaterial):
			continue
		var sm := m as ShaderMaterial
		assert_true(sm.get_shader_parameter("use_orm") == true, "%s ha de fer servir ORM" % mat_name)
		assert_true(sm.get_shader_parameter("orm_tex") != null, "%s ha de tenir orm_tex" % mat_name)
		assert_true(sm.get_shader_parameter("rough_tex") != null, "%s ha de conservar rough_tex" % mat_name)
		for p in ["detail_scale", "detail_mix", "detail_normal", "macro_variation",
				"streak_strength", "low_damp", "rust_strength", "orm_ao", "instance_variation"]:
			assert_true(sm.get_shader_parameter(p) != null, "%s ha de tenir el paràmetre '%s'" % [mat_name, p])
		assert_true(float(sm.get_shader_parameter("detail_mix")) > 0.0, "%s ha de tenir capa de detall" % mat_name)


func test_pbr_material_library_uses_orm_channels() -> void:
	for id in PbrMaterialLibrary.ids():
		var m := PbrMaterialLibrary.make(id)
		assert_true(m != null, "PbrMaterialLibrary.make('%s') ha de retornar material" % id)
		if m == null:
			continue
		assert_true(m.albedo_texture != null, "'%s' ha de tenir albedo" % id)
		assert_true(m.normal_texture != null, "'%s' ha de tenir normal" % id)
		assert_true(m.roughness_texture != null, "'%s' ha de tenir rugositat (ORM)" % id)
		assert_true(m.metallic_texture != null, "'%s' ha de tenir metall (ORM)" % id)
		assert_true(m.ao_enabled and m.ao_texture != null, "'%s' ha de llegir l'AO de l'ORM" % id)
		assert_eq(m.roughness_texture_channel, BaseMaterial3D.TEXTURE_CHANNEL_GREEN, "'%s': ORM G=rough" % id)
		assert_eq(m.metallic_texture_channel, BaseMaterial3D.TEXTURE_CHANNEL_BLUE, "'%s': ORM B=metal" % id)
		assert_eq(m.ao_texture_channel, BaseMaterial3D.TEXTURE_CHANNEL_RED, "'%s': ORM R=AO" % id)


func test_shader_has_phase_b_features() -> void:
	var shader := _text(SHADER_PATH)
	assert_contains(shader, "world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz",
		"El triplanar ha d'anar en espai món")
	assert_contains(shader, "abs(nx.z) * wn.x", "El normal map ha de fer servir Whiteout blend")
	assert_contains(shader, "uniform sampler2D orm_tex", "El shader ha de rebre l'ORM empaquetat")
	assert_contains(shader, "tex_ao", "El shader ha de llegir l'AO de l'ORM")
	assert_contains(shader, "inst_offset", "El shader ha de desplaçar la textura per instància")
	assert_contains(shader, "inst_seed", "El shader ha de variar el to per instància")
	assert_contains(shader, "DET_ROT", "La capa de detall ha d'estar rotada")
	assert_contains(shader, "_vnoise(world_pos * macro_scale", "La macro-variació ha de ser espacial")
	assert_contains(shader, "streak_strength", "El shader ha de tenir escorrenties per gravetat")
	assert_contains(shader, "low_damp", "El shader ha de tenir humitat baixa")
	assert_contains(shader, "rust_strength", "El shader ha de tenir rovell")
	assert_contains(shader, "uniform float detail_normal", "El shader ha de tenir detall de normal")
	assert_contains(shader, "uniform float macro_variation", "El shader ha de tenir macro-variació")
	var builder := _text(PBR_BUILDER_PATH)
	assert_contains(builder, "class_name PbrShaderMaterial", "Ha d'existir el constructor únic de materials")
	for name in ["hero_material_library.gd", "brutalist_material_library.gd", "raso_material_library.gd",
			"catacumbes_material_library.gd", "factory_material_library.gd"]:
		assert_contains(_text("res://scripts/" + name), "PbrShaderMaterial.make",
			"%s ha de delegar al constructor únic PbrShaderMaterial" % name)


func test_decal_library_and_dresser() -> void:
	var kinds := DecalLibrary.kind_names()
	assert_true(kinds.size() >= 12, "Hi ha d'haver almenys 12 tipus de decal (n'hi ha %d)" % kinds.size())
	for kind in kinds:
		var spec := DecalLibrary.spec(kind)
		assert_true(spec.has("w") and spec.has("h"), "El decal '%s' ha de tenir mides" % kind)
		var tex := DecalLibrary.texture(kind)
		assert_true(tex != null, "Ha de carregar la textura del decal '%s'" % kind)
		var floor_decal := DecalDresser.make_floor(kind, Vector3.ZERO, Vector2(1, 1), 0.5)
		assert_true(floor_decal != null and floor_decal is Decal, "make_floor('%s') ha de crear un Decal" % kind)
		if tex != null:
			assert_true(floor_decal.texture_albedo == tex, "El decal '%s' ha de portar la textura" % kind)
		assert_true(floor_decal.size.x > 0.0 and floor_decal.size.y > 0.0 and floor_decal.size.z > 0.0,
			"El decal '%s' ha de tenir mida positiva" % kind)
		floor_decal.free()
		var wall_decal := DecalDresser.make_wall(kind, Vector3(1, 2, 3), Vector3(0, 0, 1), Vector2(1, 1), 0.05)
		var basis := wall_decal.transform.basis
		assert_true(basis.y.dot(Vector3(0, 0, 1)) > 0.95, "El decal de paret '%s' ha de projectar cap a la normal" % kind)
		assert_true(basis.x.dot(Vector3.RIGHT) > 0.95,
			"El decal de paret '%s' ha de tenir la dreta de la textura cap a la dreta de qui mira la paret" % kind)
		assert_true(basis.z.dot(Vector3.DOWN) > 0.95,
			"El decal de paret '%s' ha de tenir la part de baix de la textura cap avall (text dret)" % kind)
		assert_true(absf(basis.determinant() - 1.0) < 0.001, "La base del decal '%s' ha de ser ortonormal dreta" % kind)
		wall_decal.free()
	for kind in ["poster_hospital", "poster_voluntarios", "poster_mercado",
			"graffiti_no_futuro", "graffiti_resistid", "damp_stain", "damp_streak",
			"plaster_chip", "crack", "moss_patch", "rust_streak", "oil_stain", "blood_stain"]:
		assert_true(DecalLibrary.has_kind(kind), "Falta el tipus de decal '%s'" % kind)
	for f in ["damp_stain.png", "damp_streak.png", "plaster_chip.png", "crack.png", "moss_patch.png",
			"rust_streak.png", "oil_stain.png", "blood_stain.png", "poster_hospital.png",
			"poster_voluntarios.png", "poster_mercado.png", "graffiti_no_futuro.png",
			"graffiti_resistid.png"]:
		assert_true(FileAccess.file_exists(DECALS_ROOT + f), "Falta el fitxer de decal '%s'" % f)


func test_every_3d_scene_has_decal_pass() -> void:
	assert_true(ResourceLoader.exists(DECAL_PASS_PATH), "Ha d'existir scripts/decal_pass.gd")
	for scene in SCENES_AND_ZONES:
		var text := _text(scene)
		assert_contains(text, '[node name="DecalPass" type="Node3D" parent="."]',
			"%s ha de tenir el node DecalPass" % scene)
		assert_contains(text, "res://scripts/decal_pass.gd", "%s ha de carregar decal_pass.gd" % scene)
		assert_contains(text, 'zone = "%s"' % SCENES_AND_ZONES[scene],
			"%s ha de declarar la zona '%s'" % [scene, SCENES_AND_ZONES[scene]])
		var pass_script = load(DECAL_PASS_PATH)
		assert_true(pass_script != null, "decal_pass.gd ha de carregar")
		if pass_script != null:
			var consts := {"ZONE_CONFIG": pass_script.get("ZONE_CONFIG")}
			var cfg: Dictionary = consts.get("ZONE_CONFIG", {})
			assert_true(cfg.has(SCENES_AND_ZONES[scene]),
				"ZONE_CONFIG ha de tenir l'entrada '%s'" % SCENES_AND_ZONES[scene])


func test_decal_pass_rooms_come_from_map_registry() -> void:
	assert_eq(DecalPass.rooms_for("hospital"), MapScreen.rooms_in_map("hospital"),
		"Les sales de l'hospital surten de MapScreen")
	assert_eq(DecalPass.rooms_for("mansion"), MapScreen.rooms_in_map("mansion"),
		"Les sales de la mansió surten de MapScreen")
	assert_eq(DecalPass.rooms_for("esglesia"), MapScreen.rooms_in_map("esglesia"),
		"Les sales de l'església surten de MapScreen")
	var ground := DecalPass.ground_rooms("ajuntament")
	assert_gt(ground.size(), 0, "L'ajuntament ha de tenir sales de planta baixa")
	for room in ground:
		assert_eq(int(room.get("floor", 0)), 0, "Només decals a la planta baixa de l'ajuntament")
	# Cada zona interior del registre té sales o rectangles d'exterior.
	var pass_script = load(DECAL_PASS_PATH)
	var cfg: Dictionary = pass_script.get("ZONE_CONFIG")
	for zone in cfg:
		if bool(cfg[zone].get("exterior", false)):
			assert_gt((cfg[zone].get("floor_rects", []) as Array).size(), 0,
				"La zona exterior '%s' ha de tenir floor_rects" % zone)
		else:
			assert_gt(DecalPass.ground_rooms(String(zone)).size(), 0,
				"La zona interior '%s' ha de tenir sales a MapScreen" % zone)
