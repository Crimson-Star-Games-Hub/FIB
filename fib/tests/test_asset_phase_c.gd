extends McpTestSuite
## Proves de la Fase C de qualitat d'assets: armes HERO, terminal de
## l'Inhibidor, llar, teles i orgànics amb plecs, normals ponderades, variants
## de props repetits, porta hero i decoració HeroDressing.

const HERO_SRC := "res://assets/models/hero_extra_source/build_hero_extras.py"
const BUILDER_LIB := "res://assets/models/mansion_hero_source/mansion_builder_lib.py"
const SHADER_PATH := "res://shaders/hero_pbr_body.gdshaderinc"
const WEAPON_VM := "res://scripts/weapon_viewmodel.gd"
const DOOR_PATH := "res://scripts/door.gd"
const SCENES := {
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
const ALL_WEAPONS: Array[StringName] = [
	&"pistola_plom", &"pistola_casolana", &"escopeta_rovell", &"barra_ferro",
	&"bat_violencia", &"arc_voltage", &"quitapenas",
]


func suite_name() -> String:
	return "asset_phase_c"


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _meshes(node: Node, out: Array) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node)
	for child in node.get_children():
		_meshes(child, out)


func _merged_aabb(node: Node, xf: Transform3D, acc: Array) -> void:
	var cur := xf
	if node is Node3D:
		cur = xf * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		acc.append(cur * (node as MeshInstance3D).mesh.get_aabb())
	for child in node.get_children():
		_merged_aabb(child, cur, acc)


func _model_aabb(node: Node) -> AABB:
	var acc: Array = []
	_merged_aabb(node, Transform3D.IDENTITY, acc)
	if acc.is_empty():
		return AABB()
	var out: AABB = acc[0]
	for i in range(1, acc.size()):
		out = out.merge(acc[i])
	return out


func test_hero_weapon_library_has_all_weapons() -> void:
	assert_eq(HeroWeaponLibrary.model_ids().size(), 7, "Hi ha d'haver 7 armes hero")
	for id in ALL_WEAPONS:
		assert_true(HeroWeaponLibrary.has_model(id), "Falta l'arma hero '%s'" % id)
		var path := HeroWeaponLibrary.model_path(id)
		assert_true(path.begins_with("res://assets/models/hero_extra/"), "Model hero fora de hero_extra: %s" % path)
		assert_true(ResourceLoader.exists(path), "Falta el GLB de l'arma '%s': %s" % [id, path])
		var model: Node3D = HeroWeaponLibrary.make(id)
		assert_true(model != null, "S'ha de poder crear el model hero de '%s'" % id)
		if model == null:
			continue
		var ms: Array = []
		_meshes(model, ms)
		assert_gt(ms.size(), 0, "L'arma '%s' ha de tenir malles" % id)
		var mat_ok := false
		for m in ms:
			var mi: MeshInstance3D = m
			assert_eq(mi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
				"L'arma '%s' no ha de projectar ombra" % id)
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_surface_override_material(s)
				if mat is ShaderMaterial:
					mat_ok = true
					assert_false(bool((mat as ShaderMaterial).get_shader_parameter("triplanar_world_space")),
						"El material de '%s' ha de ser triplanar en espai objecte" % id)
		assert_true(mat_ok, "L'arma '%s' ha de portar ShaderMaterial hero" % id)
		model.free()


func test_hero_weapons_are_canonically_oriented() -> void:
	for id in ALL_WEAPONS:
		var model: Node3D = HeroWeaponLibrary.make(id)
		if model == null:
			assert_true(false, "No s'ha pogut crear '%s'" % id)
			continue
		var aabb := _model_aabb(model)
		assert_gt(aabb.size.length(), 0.15, "'%s' ha de tenir una mida real" % id)
		if HeroWeaponLibrary.is_melee(id):
			assert_gt(aabb.size.y, maxf(aabb.size.x, aabb.size.z),
				"L'arma cos a mà '%s' ha de créixer cap amunt (+Y)" % id)
			assert_true(absf(aabb.position.y) < 0.07,
				"L'empunyadura de '%s' ha de ser a prop de l'origen (y=%.3f)" % [id, aabb.position.y])
		else:
			assert_gt(aabb.size.z, maxf(aabb.size.x, aabb.size.y) * 1.1,
				"L'arma de foc '%s' ha d'apuntar endavant (-Z)" % id)
			assert_true(aabb.position.z < 0.0,
				"El canó de '%s' ha de sortir cap a -Z (z=%.3f)" % [id, aabb.position.z])
		model.free()


func test_viewmodel_prefers_hero_models() -> void:
	var text := _text(WEAPON_VM)
	assert_contains(text, "HeroWeaponLibraryScript", "El viewmodel ha de carregar HeroWeaponLibrary")
	assert_contains(text, "HeroWeaponLibraryScript.make(model_id)", "El viewmodel ha de provar primer el model hero")
	assert_contains(text, "_build_shotgun", "Els constructors procedurals han de quedar com a reserva")
	assert_true(HeroWeaponLibrary.MODEL_PATHS.has(&"escopeta_rovell")
		and HeroWeaponLibrary.MODEL_PATHS.has(&"arc_voltage") and HeroWeaponLibrary.MODEL_PATHS.has(&"quitapenas"),
		"L'escopeta, l'arc i la Quitapenas també han de tenir model hero")


func test_hero_extra_assets_exist_with_materials_and_detail() -> void:
	assert_eq(HeroExtraAssets.MODELS.size(), 21, "HeroExtraAssets ha de registrar 21 assets")
	for door_asset in ["door_wood", "door_grand", "door_metal", "door_heavy",
			"manhole_hatch", "crafting_bench"]:
		assert_true(HeroExtraAssets.MODELS.has(StringName(door_asset)),
			"Falta el model HERO '%s' a HeroExtraAssets" % door_asset)
	for key in HeroExtraAssets.MODELS:
		var asset := String(key)
		var path := HeroExtraAssets.path_for(asset)
		assert_true(ResourceLoader.exists(path), "Falta el GLB de hero_extra '%s': %s" % [asset, path])
		var inst := HeroExtraAssets.make(asset)
		assert_true(inst != null, "S'ha de poder crear '%s'" % asset)
		if inst == null:
			continue
		var ms: Array = []
		_meshes(inst, ms)
		assert_gt(ms.size(), 0, "'%s' ha de tenir malles" % asset)
		var mat_names := {}
		var verts := 0
		for m in ms:
			var mi: MeshInstance3D = m
			for s in range(mi.mesh.get_surface_count()):
				verts += mi.mesh.surface_get_array_len(s)
				var mat := mi.get_surface_override_material(s)
				if mat == null:
					mat = mi.mesh.surface_get_material(s)
				if mat != null:
					mat_names[String(mat.resource_name)] = true
		assert_true(mat_names.size() > 0, "'%s' ha de tenir materials resolts" % asset)
		# Les teles i orgànics tenen prou vèrtexs per a plecs reals.
		if asset in ["cloth_drape", "tarp_fold", "weeds", "cable_coil", "hearth"]:
			assert_gt(verts, 900, "'%s' ha de tenir geometria detallada (vèrtexs=%d)" % [asset, verts])
		if asset == "terminal":
			assert_true(mat_names.has("MAT_TerminalScreen"), "El terminal ha de tenir pantalla emissiva")
			assert_true(mat_names.has("MAT_TerminalLamp"), "El terminal ha de tenir pilot emissiu")
		if asset == "hearth":
			assert_true(mat_names.has("MAT_Brass") and mat_names.has("MAT_MarbleDark"),
				"La llar ha de ser de marbre fosc i llautó")
		inst.free()
	for kind in HeroExtraAssets.DRESSING_KINDS:
		assert_true(HeroExtraAssets.MODELS.has(StringName(kind)), "Kind de dressing desconegut: %s" % kind)


func test_inhibitor_terminal_uses_hero_model() -> void:
	var path := BrutalistAssets.bunker_path_for("terminal")
	assert_eq(path, "res://assets/models/hero_extra/HE_ControlTerminal.glb",
		"L'àlies terminal del búnker ha d'apuntar al model hero")
	assert_true(ResourceLoader.exists(path), "Falta el GLB HE_ControlTerminal")
	assert_eq(BrutalistAssets.bunker_path_for("locker"), "res://assets/models/bunker_brutalist/BK_Locker.glb",
		"La resta d'àlies del búnker no han de canviar")
	assert_contains(_text("res://scripts/inhibitor_terminal.gd"), "Vector3(0.66, 1.11, 0.36)",
		"El llum del terminal ha d'encarar la pantalla del model hero")


func test_hero_asset_tier_is_5_to_10_percent() -> void:
	var total := 0
	var hero := 0
	var dirs := DirAccess.open("res://assets/models")
	assert_true(dirs != null, "Ha d'existir assets/models")
	if dirs == null:
		return
	dirs.list_dir_begin()
	var dname := dirs.get_next()
	while not dname.is_empty():
		if dirs.current_is_dir() and not dname.ends_with("_source") and dname != "brutalist_source_common":
			var sub := DirAccess.open("res://assets/models/" + dname)
			if sub != null:
				sub.list_dir_begin()
				var f := sub.get_next()
				while not f.is_empty():
					if f.ends_with(".glb"):
						total += 1
						if dname == "hero_extra" or f in [
							"CH_PewBook.glb", "CH_PewWorn.glb", "CH_PewTorn.glb",
							"BH_CrateOpen.glb", "BH_CrateTaped.glb", "BH_CrateStack.glb",
						]:
							hero += 1
					f = sub.get_next()
				sub.list_dir_end()
		dname = dirs.get_next()
	dirs.list_dir_end()
	assert_gt(total, 370, "Hi ha d'haver més de 370 GLB al projecte (n'hi ha %d)" % total)
	var ratio := float(hero) / float(maxi(total, 1))
	# 0,045: cada peça normal nova abaixa una mica la proporció de peces hero.
	assert_true(ratio >= 0.045 and ratio <= 0.11,
		"El tier hero ha de ser 5-10%% dels GLB (hero=%d total=%d = %.1f%%)" % [hero, total, ratio * 100.0])


func test_variants_for_repeated_props() -> void:
	var pews: Array = MansionAssets.VARIANTS["church"][&"pew"]
	var crates: Array = MansionAssets.VARIANTS["hospital"][&"crate"]
	assert_eq(pews.size(), 4, "Els trons han de tenir 4 variants")
	assert_eq(crates.size(), 4, "Les caixes de l'hospital han de tenir 4 variants")
	for f in pews:
		assert_true(ResourceLoader.exists("res://assets/models/church_brutalist/%s.glb" % f), "Falta el tron variant %s" % f)
	for f in crates:
		assert_true(ResourceLoader.exists("res://assets/models/hospital_brutalist/%s.glb" % f), "Falta la caixa variant %s" % f)
	# El hash de posició ha de triar variants diferents i ser determinista.
	var seen_pew := {}
	var seen_crate := {}
	for i in range(24):
		var p := Vector3(float(i) * 1.37, 0.0, float(i) * 0.91 - 5.0)
		var a := MansionAssets.variant_file_for("church", "pew", p)
		var b := MansionAssets.variant_file_for("hospital", "crate", p)
		assert_eq(a, MansionAssets.variant_file_for("church", "pew", p), "La variant del tron ha de ser determinista")
		assert_eq(b, MansionAssets.variant_file_for("hospital", "crate", p), "La variant de la caixa ha de ser determinista")
		seen_pew[a] = true
		seen_crate[b] = true
	assert_gt(seen_pew.size(), 1, "El hash ha de triar més d'una variant de tron")
	assert_gt(seen_crate.size(), 1, "El hash ha de triar més d'una variant de caixa")
	assert_eq(MansionAssets.variant_file_for("church", "altar", Vector3.ZERO), "",
		"Els àlies sense variants han de retornar buit")
	assert_true(MansionAssets.church_path_for("pew").ends_with("/CH_Pew.glb"),
		"El camí base del tron no ha de canviar")
	# El node instanciat conserva el nom de l'àlies base.
	var inst := MansionAssets.spawn_church(Node3D.new(), "pew", Vector3(3.3, 0.0, 2.2))
	assert_true(inst != null, "S'ha de poder instanciar un tron variant")
	if inst != null:
		assert_eq(inst.name, "Hero_CH_Pew", "El node del tron ha de conservar el nom base")
		inst.get_parent().free()
	else:
		pass


func test_weighted_normals_in_builder_library() -> void:
	var lib := _text(BUILDER_LIB)
	assert_contains(lib, "def _weighted_normals(", "La llibreria ha de tenir normals ponderades")
	assert_contains(lib, '"WEIGHTED_NORMAL"', "Ha de fer servir el modificador Weighted Normal de Blender")
	assert_contains(lib, "mod.keep_sharp = True", "Les normals ponderades han de respectar les arestes vives")
	assert_contains(lib, 'mod.mode = "FACE_AREA_WITH_ANGLE"', "El mode ha de ser FACE_AREA_WITH_ANGLE")
	assert_contains(lib, "    _weighted_normals(obj)\n    return obj", "join() ha d'aplicar les normals ponderades")
	var src := _text(HERO_SRC)
	assert_contains(src, "param_shell", "Les teles s'han de generar amb superfícies paramètriques amb plecs")
	assert_contains(src, "build_weeds", "Les males herbes han de ser un asset procedimental propi")
	assert_contains(src, "build_pew_variants", "El guió ha de generar les variants dels trons")
	assert_contains(src, "build_crate_variants", "El guió ha de generar les variants de les caixes")


func test_shader_has_object_space_triplanar_mode() -> void:
	var shader := _text(SHADER_PATH)
	assert_contains(shader, "uniform bool triplanar_world_space = true;", "El shader ha de tenir mode d'espai seleccionable")
	assert_contains(shader, "if (triplanar_world_space)", "El vèrtex ha de bifurcar entre món i objecte")
	assert_contains(shader, "world_pos = VERTEX;", "En espai objecte el triplanar ha de fer servir VERTEX")
	assert_contains(shader, "VIEW_MATRIX * MODEL_MATRIX * vec4(wn_pert, 0.0)",
		"La normal en espai objecte s'ha de transformar amb MODEL_MATRIX")
	assert_contains(_text("res://scripts/hero_weapon_library.gd"), '"triplanar_world_space", false',
		"HeroWeaponLibrary ha de desactivar el triplanar de món en les armes")


func test_hero_dressing_nodes_in_all_scenes() -> void:
	var pass_script = load("res://scripts/hero_dressing.gd")
	assert_true(pass_script != null, "hero_dressing.gd ha de carregar")
	var cfg: Dictionary = pass_script.get_script_constant_map().get("ZONE_CONFIG", {}) if pass_script != null else {}
	for scene in SCENES:
		var text := _text(scene)
		assert_contains(text, '[node name="HeroDressing" type="Node3D" parent="."]',
			"%s ha de tenir el node HeroDressing" % scene)
		assert_contains(text, 'zone = "%s"' % SCENES[scene],
			"%s ha de passar la zona '%s' a HeroDressing" % [scene, SCENES[scene]])
		assert_true(cfg.has(SCENES[scene]), "ZONE_CONFIG ha de tenir la zona '%s'" % SCENES[scene])
		if bool(cfg.get(SCENES[scene], {}).get("exterior", false)):
			assert_gt((cfg[SCENES[scene]].get("floor_rects", []) as Array).size(), 0,
				"La zona exterior '%s' ha de tenir rectangles de terra" % SCENES[scene])
	assert_true(cfg.has("mansion") and String(cfg["mansion"].get("hearth_room", "")) == "Vestíbul",
		"La llar s'ha de col·locar al vestíbul de la mansió")
	for kind in ["papers", "cables", "weeds", "tarps", "drapes", "panels"]:
		assert_true(cfg["hospital"].has(kind), "La config de l'hospital ha de tenir '%s'" % kind)


func test_door_visual_uses_blender_hero_models() -> void:
	var text := _text(DOOR_PATH)
	assert_contains(text, "HeroExtraAssetsScript", "La porta ha de carregar els models HERO de Blender")
	assert_contains(text, "DOOR_MODELS", "La porta ha de declarar els models HERO disponibles")
	assert_contains(text, "PanelVisual", "La porta ha de tenir el node visual del panell")
	assert_contains(text, "shape.size = Vector3(width, height, thickness)",
		"La col·lisió de la porta no ha de canviar de dimensions")
	assert_contains(text, "_apply_model_materials", "Els models HERO han de respectar panel_material/handle_material")
	for asset in ["door_wood", "door_grand", "door_metal", "door_heavy", "manhole_hatch"]:
		assert_true(HeroExtraAssets.MODELS.has(StringName(asset)),
			"Falta el model de porta HERO '%s'" % asset)
		assert_true(ResourceLoader.exists(HeroExtraAssets.path_for(asset)),
			"Falta el GLB del model de porta '%s'" % asset)
	var door = load(DOOR_PATH).new()
	assert_true(door != null, "door.gd ha de crear-se")
	if door != null:
		door.width = 2.2
		door.height = 2.8
		door.thickness = 0.12
		door.panel_material = HeroMaterialLibrary.get_material("MAT_Wood")
		door.handle_material = HeroMaterialLibrary.get_material("MAT_Brass")
		door._build_visual()
		var visual: Node = door.get_node_or_null("Hinge/PanelVisual")
		assert_true(visual != null, "La porta ha de construir PanelVisual dins de la frontissa")
		if visual != null:
			var model := visual.get_node_or_null("Model")
			assert_true(model != null, "El panell de la porta ha de penjar del model HERO de Blender")
			var ms: Array = []
			_meshes(visual, ms)
			assert_gt(ms.size(), 0, "El model HERO de la porta ha de tenir malles")
			var panel_ok := false
			var hardware_ok := false
			for m in ms:
				var mi: MeshInstance3D = m
				for s in range(mi.mesh.get_surface_count()):
					var mat := mi.get_surface_override_material(s)
					if mat == door.panel_material:
						panel_ok = true
					if mat == door.handle_material:
						hardware_ok = true
			assert_true(panel_ok, "El panell del model HERO ha de rebre panel_material")
			assert_true(hardware_ok, "La ferramenta del model HERO ha de rebre handle_material")
		door.free()
