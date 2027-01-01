@tool
extends McpTestSuite
## Aspecte físic dels personatges: edat (arrugues, cabell i barba blancs o
## grisos), cicatrius, formes de cara amb shape keys, colors de cabell/barba,
## perfils d'NPC (Carlos, Alcalde i Pilar grans) i el pas de creació d'aspecte.

const GAME_STATE_SCRIPT := "res://scripts/game_state.gd"
const BASE_MALE := "res://assets/models/characters/base_male.glb"
const BASE_FEMALE := "res://assets/models/characters/base_female.glb"
const SKINS_DIR := "res://assets/models/characters/skins"
## Zona de la cara a la textura de pell (reduïda a 512 px) i llindars de les arrugues.
const FACE_UV := Rect2i(280, 0, 232, 420)
const PAINTED_LINE := 0.13
const PAINTED_MAX := 40


func suite_name() -> String:
	return "character_appearance"


func _find_mesh(node: Node, wanted: String) -> MeshInstance3D:
	if node is MeshInstance3D and String((node as Node).name) == wanted:
		return node as MeshInstance3D
	for c in node.get_children():
		var r := _find_mesh(c, wanted)
		if r != null:
			return r
	return null


func _blend_index(mesh: Mesh, wanted: String) -> int:
	for i in range(mesh.get_blend_shape_count()):
		if String(mesh.get_blend_shape_name(i)) == wanted:
			return i
	return -1


func _find_button(node: Node, btn_name: String) -> Button:
	for child in node.get_children():
		if child is Button and child.name == btn_name:
			return child as Button
		var found := _find_button(child, btn_name)
		if found != null:
			return found
	return null


func test_face_shape_morphs_exist_in_base_glbs() -> void:
	for path in [BASE_MALE, BASE_FEMALE]:
		var packed := load(path) as PackedScene
		assert_true(packed != null, "S'ha de poder carregar %s" % path)
		if packed == null:
			continue
		var inst := packed.instantiate()
		var body := _find_mesh(inst, "Body")
		assert_true(body != null, "%s ha de tenir Body" % path)
		if body != null and body.mesh != null:
			var names: Array = []
			for i in range(body.mesh.get_blend_shape_count()):
				names.append(String(body.mesh.get_blend_shape_name(i)))
			for face_name in CharacterStyleLibrary.FACE_NODE_NAMES:
				assert_true(names.has(face_name), "%s ha de tenir la shape key %s" % [path, face_name])
		if path == BASE_MALE:
			for beard_name in CharacterStyleLibrary.BEARD_NODE_NAMES:
				var beard := _find_mesh(inst, beard_name)
				assert_true(beard != null, "La barba %s ha d'existir" % beard_name)
				if beard != null and beard.mesh != null:
					for face_name in CharacterStyleLibrary.FACE_NODE_NAMES:
						assert_true(_blend_index(beard.mesh, face_name) >= 0,
							"La barba %s ha de seguir la forma de la cara (%s)" % [beard_name, face_name])
		inst.free()


func test_modular_character_applies_age_scar_face_shape_and_colors() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 0, "hair_style": 2, "hair_tone": 0,
		"beard_style": CharacterStyleLibrary.BEARD_FULL, "beard_tone": 5,
		"face_shape": 3, "age": CharacterStyleLibrary.AGE_OLD,
		"scar": CharacterStyleLibrary.SCAR_CHEEK,
		# Vestit: la roba no pot posar a zero la forma de cara.
		"top": &"camisa_blava", "bottom": &"texans_blaus",
	})
	assert_eq(ch.age, CharacterStyleLibrary.AGE_OLD)
	assert_eq(ch.face_shape, 3)
	assert_eq(ch.scar, CharacterStyleLibrary.SCAR_CHEEK)
	assert_eq(ch.beard_tone, 5)
	var body := _find_mesh(ch, "Body")
	assert_true(body != null, "El cos ha d'existir")
	if body != null and body.mesh != null:
		var sharp := _blend_index(body.mesh, CharacterStyleLibrary.FACE_NODE_NAMES[3])
		var oval := _blend_index(body.mesh, CharacterStyleLibrary.FACE_NODE_NAMES[0])
		assert_true(sharp >= 0 and oval >= 0, "El cos ha de tenir les shape keys de cara")
		if sharp >= 0 and oval >= 0:
			assert_true(is_equal_approx(body.get_blend_shape_value(sharp), ModularCharacter.FACE_SHAPE_STRENGTH),
				"La forma de cara triada (punxaguda) s'ha d'activar")
			assert_true(body.get_blend_shape_value(oval) < 0.01,
				"Només s'ha d'activar una forma de cara")
		var bmat := body.get_surface_override_material(0)
		assert_true(bmat is ShaderMaterial, "La pell amb cicatriu ha de fer servir el shader de pell")
		if bmat is ShaderMaterial:
			var scar_tex: Texture2D = (bmat as ShaderMaterial).get_shader_parameter("scar_tex")
			assert_true(scar_tex != null and scar_tex.resource_path.contains("scar_cheek"),
				"El shader ha de rebre la textura de la cicatriu de la galta")
	var beard := _find_mesh(ch, "BeardFull")
	assert_true(beard != null, "La barba plena ha de existir")
	if beard != null and beard.mesh != null:
		var bsharp := _blend_index(beard.mesh, CharacterStyleLibrary.FACE_NODE_NAMES[3])
		if bsharp >= 0:
			assert_true(is_equal_approx(beard.get_blend_shape_value(bsharp), ModularCharacter.FACE_SHAPE_STRENGTH),
				"La barba ha de seguir la forma de la cara")
		var beard_mat := beard.get_surface_override_material(0) as ShaderMaterial
		assert_true(beard_mat != null, "La barba ha de portar el material de tint real")
		if beard_mat != null:
			var btone: Color = beard_mat.get_shader_parameter("hair_tone")
			assert_true(btone.is_equal_approx(CharacterMaterialLibrary.hair_tint(5).darkened(0.10)),
				"La barba ha de tenir el seu propi to (gris) independent del cabell")
	var hair := _find_mesh(ch, "HairMilitary")
	if hair != null:
		var hair_mat := hair.get_surface_override_material(0) as ShaderMaterial
		assert_true(hair_mat != null, "El cabell ha de portar el material de tint real")
		if hair_mat != null:
			var htone: Color = hair_mat.get_shader_parameter("hair_tone")
			assert_true(htone.is_equal_approx(CharacterMaterialLibrary.hair_tint(0)),
				"El cabell ha de ser blanc amb el to 0")
			assert_true(bool(hair_mat.get_shader_parameter("use_normal")),
				"El cabell ha de fer servir el mapa de normals dels brins")
			assert_true(hair_mat.get_shader_parameter("normal_tex") != null,
				"El cabell ha de rebre la textura de normals generada")

	var ch2 := ModularCharacter.new()
	tree.root.add_child(ch2)
	track(ch2)
	ch2.setup({"gender": &"home", "skin_tone": 0, "hair_style": 0,
		"age": CharacterStyleLibrary.AGE_OLD, "scar": CharacterStyleLibrary.SCAR_NONE})
	var body2 := _find_mesh(ch2, "Body")
	if body2 != null:
		var old_mat := body2.get_surface_override_material(0) as ShaderMaterial
		assert_true(old_mat != null and not bool(old_mat.get_shader_parameter("use_scar")),
			"Sense cicatriu no s'activa la capa de cicatriu")
		if old_mat != null:
			assert_true((old_mat.get_shader_parameter("albedo_tex") as Texture2D).resource_path.contains("m_0_old.jpg"),
				"Un personatge gran ha de fer servir la textura de pell envellida")
			assert_true(old_mat.get_shader_parameter("normal_tex") != null and
				(old_mat.get_shader_parameter("normal_tex") as Texture2D).resource_path.contains("m_0_old_n.jpg"),
				"La textura envellida ha de portar el seu mapa de normals")

	var ch3 := ModularCharacter.new()
	tree.root.add_child(ch3)
	track(ch3)
	ch3.setup({"gender": &"dona", "skin_tone": 0, "hair_style": 5,
		"age": CharacterStyleLibrary.AGE_OLD, "scar": CharacterStyleLibrary.SCAR_NONE})
	var body3 := _find_mesh(ch3, "Body")
	if body3 != null:
		var old_f := body3.get_surface_override_material(0) as ShaderMaterial
		if old_f != null:
			assert_true((old_f.get_shader_parameter("albedo_tex") as Texture2D).resource_path.contains("f_0_old.jpg"),
				"La dona gran ha de fer servir la textura envellida femenina")

	var ch4 := ModularCharacter.new()
	tree.root.add_child(ch4)
	track(ch4)
	ch4.setup({"gender": &"home", "skin_tone": 0, "hair_style": 0,
		"age": CharacterStyleLibrary.AGE_ADULT, "scar": CharacterStyleLibrary.SCAR_NONE})
	var body4 := _find_mesh(ch4, "Body")
	if body4 != null:
		var young_mat := body4.get_surface_override_material(0) as ShaderMaterial
		if young_mat != null:
			assert_true((young_mat.get_shader_parameter("albedo_tex") as Texture2D).resource_path.ends_with("m_0.jpg"),
				"Un personatge adult sense edat gran ha de fer servir la pell normal")


## Cap arruga no ha de semblar una ratlla pintada: compara la pell gran amb la
## jove i compta els punts molt més foscos que la pell de banda i banda.
func test_wrinkles_look_like_folds_not_painted_lines() -> void:
	for gender in ["male", "female"]:
		# El to 5 porta les mateixes arrugues, però de tan fosc el soroll del JPEG les tapa.
		for tone in range(5):
			var path := "%s/%s/%s_%d" % [SKINS_DIR, gender, "m" if gender == "male" else "f", tone]
			var young := _skin_luminance(path + ".jpg")
			var old := _skin_luminance(path + "_old.jpg")
			var ratio := PackedFloat32Array()
			ratio.resize(young.size())
			for i in range(young.size()):
				ratio[i] = float(old[i]) / maxf(float(young[i]), 1.0)
			var painted := 0
			for y in range(12, FACE_UV.size.y - 12):
				for x in range(12, FACE_UV.size.x - 12):
					var i := y * FACE_UV.size.x + x
					var across := minf(ratio[i - 4], ratio[i + 4])
					var along := minf(ratio[i - 4 * FACE_UV.size.x], ratio[i + 4 * FACE_UV.size.x])
					if maxf(across, along) - ratio[i] > PAINTED_LINE:
						painted += 1
			assert_true(painted < PAINTED_MAX, "%s_old: %d punts de ratlla pintada" % [path.get_file(), painted])


func _skin_luminance(path: String) -> PackedByteArray:
	# El fitxer font i no la textura importada: la compressió hi posa soroll.
	var image := Image.new()
	assert_eq(image.load_jpg_from_buffer(FileAccess.get_file_as_bytes(path)), OK, path)
	image.resize(1024, 1024, Image.INTERPOLATE_BILINEAR)
	image.resize(512, 512, Image.INTERPOLATE_BILINEAR)
	image.convert(Image.FORMAT_L8)
	return image.get_region(FACE_UV).get_data()


func test_aging_and_scar_assets_exist_and_profiles_are_old() -> void:
	assert_true(ResourceLoader.exists("res://shaders/character_skin.gdshader"),
		"Ha d'existir el shader de pell amb cicatrius")
	assert_true(ResourceLoader.exists("res://shaders/character_hair.gdshader"),
		"Ha d'existir el shader de cabell amb tint real i relleu de brins")
	for gender in ["male", "female"]:
		var prefix := "m" if gender == "male" else "f"
		for tone in range(6):
			for suffix in ["_old.jpg", "_old_n.jpg"]:
				var path := "%s/%s/%s_%d%s" % [SKINS_DIR, gender, prefix, tone, suffix]
				assert_true(ResourceLoader.exists(path), "Falta la textura envellida %s" % path)
		for scar_key in ["cheek", "brow", "chin"]:
			for suffix in [".png", "_n.png"]:
				var spath := "%s/%s/scar_%s%s" % [SKINS_DIR, gender, scar_key, suffix]
				assert_true(ResourceLoader.exists(spath), "Falta la textura de cicatriu %s" % spath)
	for hair_normal in CharacterMaterialLibrary.HAIR_TEXTURE_FILES.values():
		var npath := "%s/hair/%s_n.png" % [SKINS_DIR, String(hair_normal)]
		assert_true(ResourceLoader.exists(npath), "Falta el mapa de normals de cabell %s" % npath)
	assert_eq(CharacterStyleLibrary.SKIN_TONE_NAMES.size(), CharacterMaterialLibrary.SKIN_TONES.size(),
		"Hi ha d'haver un nom per a cada to de pell")
	assert_eq(CharacterStyleLibrary.SKIN_TONE_NAMES[5], "Molt fosca",
		"Els tons de pell han d'anar de clar a fosc")

	var alcalde := CharacterStyleLibrary.profile_for("alcalde", "ajuntament")
	assert_eq(int(alcalde["age"]), CharacterStyleLibrary.AGE_OLD, "L'Alcalde ha de ser gran")
	assert_eq(int(alcalde["hair_tone"]), 0, "L'Alcalde ha de tenir el cabell blanc")
	assert_true(CharacterStyleLibrary.FACE_SHAPES.has(
		CharacterStyleLibrary.FACE_SHAPES[int(alcalde["face_shape"])]),
		"L'Alcalde ha de tenir una forma de cara vàlida")

	var carlos := CharacterStyleLibrary.profile_for("carlos", "ajuntament")
	assert_eq(int(carlos["age"]), CharacterStyleLibrary.AGE_OLD, "En Carlos ha de ser gran")
	assert_true(int(carlos["hair_tone"]) in [0, 5], "En Carlos ha de tenir el cabell blanc o gris")
	assert_true(int(carlos["beard_tone"]) in [0, 5], "La barba d'en Carlos ha de ser blanca o grisa")
	assert_true(int(carlos["beard_style"]) != CharacterStyleLibrary.BEARD_NONE,
		"En Carlos ha de dur barba")
	assert_true(int(carlos["scar"]) != CharacterStyleLibrary.SCAR_NONE,
		"En Carlos ha de tenir alguna cicatriu")
	assert_true(CharacterStyleLibrary.FACE_SHAPES.has(
		CharacterStyleLibrary.FACE_SHAPES[int(carlos["face_shape"])]),
		"En Carlos ha de tenir una forma de cara vàlida")

	var pilar := CharacterStyleLibrary.profile_for("pilar", "raso")
	assert_eq(pilar["gender"], CharacterStyleLibrary.GENDER_FEMALE, "La Pilar és una dona")
	assert_eq(int(pilar["age"]), CharacterStyleLibrary.AGE_OLD, "La Pilar ha de ser gran")
	assert_true(int(pilar["hair_tone"]) in [0, 5], "La Pilar ha de tenir el cabell blanc o gris")
	assert_eq(int(pilar["beard_style"]), CharacterStyleLibrary.BEARD_NONE, "La Pilar no té barba")
	assert_true(CharacterStyleLibrary.allowed_hair_styles(CharacterStyleLibrary.GENDER_FEMALE)
		.has(int(pilar["hair_style"])), "El pentinat de la Pilar ha de ser femení")

	var face_shapes := {}
	var ages := {}
	var old_with_light_hair := 0
	var old_count := 0
	var scar_count := 0
	for seed in range(1, 241):
		var p := CharacterStyleLibrary.habitant_profile(seed)
		assert_true(p.has("face_shape") and p.has("age") and p.has("scar") and p.has("beard_tone"),
			"El perfil genèric ha de tenir forma de cara, edat, cicatriu i to de barba")
		var face := int(p["face_shape"])
		var age := int(p["age"])
		var scar := int(p["scar"])
		assert_true(face >= 0 and face < CharacterStyleLibrary.FACE_SHAPES.size(),
			"La forma de cara genèrica ha d'existir")
		assert_true(age >= CharacterStyleLibrary.AGE_YOUNG and age <= CharacterStyleLibrary.AGE_OLD,
			"L'edat genèrica ha d'estar en rang")
		assert_true(scar >= 0 and scar < CharacterStyleLibrary.SCAR_NAMES.size(),
			"La cicatriu genèrica ha d'existir")
		face_shapes[face] = true
		ages[age] = true
		if scar != CharacterStyleLibrary.SCAR_NONE:
			scar_count += 1
		if age == CharacterStyleLibrary.AGE_OLD:
			old_count += 1
			if int(p["hair_tone"]) in [0, 5] and int(p["beard_tone"]) in [0, 5]:
				old_with_light_hair += 1
	assert_true(face_shapes.size() >= 4, "Els habitants han de tenir formes de cara variades")
	assert_true(ages.has(CharacterStyleLibrary.AGE_OLD), "Hi ha d'haver habitants grans")
	assert_true(ages.has(CharacterStyleLibrary.AGE_ADULT) or ages.has(CharacterStyleLibrary.AGE_YOUNG),
		"Hi ha d'haver habitants no tan grans")
	assert_true(old_count > 0 and old_with_light_hair == old_count,
		"Els habitants grans han de dur el cabell i la barba blancs o grisos")
	assert_true(scar_count > 0, "Alguns habitants han de tenir cicatrius")

	# Tots els rols han de retornar els camps nous correctament.
	for role in ["vip_magnat", "guarda", "cambrer", "cuiner", "metge", "mutant",
			"raso_veina", "habitant_raso", "vandalo_lider"]:
		for female in [false, true]:
			var p := CharacterStyleLibrary.profile_for(role, "raso", female)
			assert_true(int(p["face_shape"]) >= 0 and
				int(p["face_shape"]) < CharacterStyleLibrary.FACE_SHAPES.size())
			assert_true(int(p["age"]) >= 0 and int(p["age"]) <= 2)
			assert_true(int(p["scar"]) >= 0 and int(p["scar"]) < CharacterStyleLibrary.SCAR_NAMES.size())
			assert_true(int(p["beard_tone"]) >= 0 and
				int(p["beard_tone"]) < CharacterMaterialLibrary.HAIR_TONES.size())
			if p["gender"] == CharacterStyleLibrary.GENDER_FEMALE:
				assert_eq(int(p["beard_style"]), CharacterStyleLibrary.BEARD_NONE)


func test_appearance_panel_controls_and_gender_rules() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var panel := CharacterAppearancePanel.new()
	tree.root.add_child(panel)
	track(panel)
	var changes: Array = []
	panel.appearance_changed.connect(func(a: Dictionary) -> void: changes.append(a))
	assert_true(panel.preview() != null, "El panell ha de tenir previsualització 3D")
	var start := panel.appearance()
	assert_eq(int(start["age"]), CharacterStyleLibrary.AGE_ADULT)
	assert_eq(int(start["skin_tone"]), 0)

	var next_skin := _find_button(panel, "Seguent_pell")
	var prev_skin := _find_button(panel, "Anterior_pell")
	assert_true(next_skin != null and prev_skin != null, "Hi ha d'haver fletxes per al to de pell")
	next_skin.pressed.emit()
	assert_eq(panel.skin_tone(), 1, "La fletxa següent avança el to de pell")
	prev_skin.pressed.emit()
	assert_eq(panel.skin_tone(), 0, "La fletxa anterior torna enrere")

	var next_face := _find_button(panel, "Seguent_cara")
	assert_true(next_face != null, "Hi ha d'haver fletxes per a la forma de la cara")
	next_face.pressed.emit()
	assert_eq(panel.face_shape(), 1, "Es pot canviar la forma de la cara")
	panel.set_face_shape(99)
	assert_eq(panel.face_shape(), 99 % CharacterStyleLibrary.FACE_SHAPES.size(),
		"Una forma de cara fora de rang dona la volta")

	panel.set_hair_tone(4)
	panel.set_beard_tone(2)
	panel.set_age(CharacterStyleLibrary.AGE_OLD)
	assert_eq(panel.age(), CharacterStyleLibrary.AGE_OLD)
	assert_eq(panel.hair_tone(), 0, "En fer-se gran el cabell passa a blanc")
	assert_eq(panel.beard_tone(), 0, "En fer-se gran la barba passa a blanca")
	# Si es canvia el color mentre és gran, en tornar a adult es recupera el d'abans.
	panel.set_hair_tone(5)
	panel.set_beard_tone(5)
	panel.set_age(CharacterStyleLibrary.AGE_ADULT)
	assert_eq(panel.age(), CharacterStyleLibrary.AGE_ADULT)
	assert_eq(panel.hair_tone(), 4, "En tornar a adult s'ha de recuperar el color de cabell anterior")
	assert_eq(panel.beard_tone(), 2, "En tornar a adult s'ha de recuperar el color de barba anterior")

	panel.set_hair_style(CharacterStyleLibrary.default_hair_style(CharacterStyleLibrary.GENDER_MALE))
	panel.set_gender(CharacterStyleLibrary.GENDER_FEMALE)
	assert_eq(panel.beard_style(), CharacterStyleLibrary.BEARD_NONE,
		"Les dones no poden tenir barba")
	var barba_next := _find_button(panel, "Seguent_barba")
	assert_true(barba_next != null and barba_next.disabled,
		"Les fletxes de barba han de quedar desactivades per a les dones")
	panel.set_beard_style(CharacterStyleLibrary.BEARD_FULL)
	assert_eq(panel.beard_style(), CharacterStyleLibrary.BEARD_NONE,
		"Ni tan sols demanant-ho una dona no rep barba")
	assert_true(CharacterStyleLibrary.allowed_hair_styles(CharacterStyleLibrary.GENDER_FEMALE)
		.has(panel.hair_style()), "El pentinat ha de passar a un de femení")

	panel.set_gender(CharacterStyleLibrary.GENDER_MALE)
	assert_true(CharacterStyleLibrary.allowed_hair_styles(CharacterStyleLibrary.GENDER_MALE)
		.has(panel.hair_style()), "En tornar a home el pentinat ha de ser masculí")
	panel.set_beard_style(CharacterStyleLibrary.BEARD_FULL)
	assert_eq(panel.beard_style(), CharacterStyleLibrary.BEARD_FULL)
	panel.set_beard_tone(5)
	assert_eq(panel.beard_tone(), 5)
	panel.set_scar(CharacterStyleLibrary.SCAR_BROW)
	assert_eq(panel.scar(), CharacterStyleLibrary.SCAR_BROW)
	panel.set_skin_tone(CharacterStyleLibrary.SKIN_TONE_NAMES.size() + 1)
	assert_eq(panel.skin_tone(), 1, "El to de pell fora de rang dona la volta")
	assert_true(changes.size() > 5, "Cada canvi ha d'emetre appearance_changed")

	var loaded := panel.appearance()
	panel.reset_for_gender(CharacterStyleLibrary.GENDER_FEMALE)
	assert_eq(int(panel.appearance()["skin_tone"]), 0, "Reiniciar torna als valors per defecte")
	var preview_char := panel.preview().preview_character()
	if preview_char != null:
		assert_eq(preview_char.gender, CharacterStyleLibrary.GENDER_FEMALE,
			"La previsualització ha de seguir el gènere del panell")
	panel.set_appearance(loaded, CharacterStyleLibrary.GENDER_MALE)
	var preview_char2 := panel.preview().preview_character()
	if preview_char2 != null:
		assert_eq(preview_char2.face_shape, int(loaded["face_shape"]),
			"La previsualització ha de seguir la forma de cara triada")
		assert_eq(preview_char2.scar, int(loaded["scar"]),
			"La previsualització ha de seguir la cicatriu triada")


func test_game_state_persists_appearance() -> void:
	var gs: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs)
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	var look := {
		"skin_tone": 4, "hair_style": 6, "hair_tone": 0,
		"beard_style": CharacterStyleLibrary.BEARD_FULL, "beard_tone": 5,
		"face_shape": 3, "age": CharacterStyleLibrary.AGE_OLD,
		"scar": CharacterStyleLibrary.SCAR_CHEEK,
	}
	gs.start_new_character("Pilar", GameState.GENDER_FEMALE, {}, &"", &"", look)
	assert_eq(gs.character_skin_tone, 4)
	assert_eq(gs.character_hair_style, 6)
	assert_eq(gs.character_hair_tone, 0)
	assert_eq(gs.character_beard_style, CharacterStyleLibrary.BEARD_NONE,
		"Una dona no pot guardar barba")
	assert_eq(gs.character_beard_tone, 5)
	assert_eq(gs.character_face_shape, 3)
	assert_eq(gs.character_age, CharacterStyleLibrary.AGE_OLD)
	assert_eq(gs.character_scar, CharacterStyleLibrary.SCAR_CHEEK)
	var profile := gs.character_appearance_profile()
	assert_eq(int(profile["age"]), CharacterStyleLibrary.AGE_OLD)
	assert_eq(int(profile["face_shape"]), 3)
	var data := gs.to_save_data()
	var saved_char: Dictionary = data["character"]
	for key in ["skin_tone", "hair_style", "hair_tone", "beard_style", "beard_tone",
			"face_shape", "age", "scar", "face_traits", "build"]:
		assert_true(saved_char.has(key), "El guardat ha de incloure %s" % key)

	var gs2: GameState = load(GAME_STATE_SCRIPT).new()
	track(gs2)
	gs2.stats = CharacterStats.new()
	gs2.health = Health.new()
	gs2.health.setup(gs2.stats)
	gs2.inventory = Inventory.new()
	assert_true(gs2.restore_from_save_data(data), "S'ha de poder restaurar el guardat")
	assert_eq(gs2.character_skin_tone, 4)
	assert_eq(gs2.character_hair_style, 6)
	assert_eq(gs2.character_face_shape, 3)
	assert_eq(gs2.character_age, CharacterStyleLibrary.AGE_OLD)
	assert_eq(gs2.character_scar, CharacterStyleLibrary.SCAR_CHEEK)

	# Un personatge nou sense aspecte explícit rep el perfil determinista del nom.
	gs.start_new_character("Altre", GameState.GENDER_MALE, {})
	var expected := CharacterStyleLibrary.sanitize_appearance(
		CharacterStyleLibrary.player_profile(GameState.GENDER_MALE, "Altre|"), GameState.GENDER_MALE)
	var got := gs.character_appearance_profile()
	for key in ["skin_tone", "hair_style", "hair_tone", "beard_style", "beard_tone",
			"face_shape", "age", "scar", "face_traits", "build"]:
		assert_eq(int(got[key]), int(expected[key]),
			"El perfil per defecte del jugador ha de coincidir en %s" % key)


func test_preview_reflects_chosen_appearance() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var preview := CharacterPreview.new()
	tree.root.add_child(preview)
	track(preview)
	preview.set_portrait(true)
	var look := {
		"gender": &"dona", "skin_tone": 1, "hair_style": 6, "hair_tone": 0,
		"beard_style": 0, "beard_tone": 0, "face_shape": 4,
		"age": CharacterStyleLibrary.AGE_OLD, "scar": CharacterStyleLibrary.SCAR_NONE,
	}
	preview.show_profile(look, &"camiseta_blanca", &"texans_blaus")
	var ch := preview.preview_character()
	assert_true(ch != null and ch._built, "La previsualització ha de construir el personatge")
	if ch != null:
		assert_eq(ch.gender, &"dona")
		assert_eq(ch.skin_tone, 1)
		assert_eq(ch.hair_style, 6)
		assert_eq(ch.hair_tone, 0)
		assert_eq(ch.face_shape, 4)
		assert_eq(ch.age, CharacterStyleLibrary.AGE_OLD)
		assert_true(ch.is_wearing_top() and ch.is_wearing_bottom(),
			"La previsualització ha de mostrar roba")
		preview.show_profile({
			"gender": &"home", "skin_tone": 0, "hair_style": 2, "hair_tone": 5,
			"beard_style": 1, "beard_tone": 5, "face_shape": 2,
			"age": CharacterStyleLibrary.AGE_OLD, "scar": CharacterStyleLibrary.SCAR_CHEEK,
		}, &"camiseta_blanca", &"texans_blaus")
		assert_eq(ch.gender, &"home")
		assert_eq(ch.face_shape, 2)
		assert_eq(ch.scar, CharacterStyleLibrary.SCAR_CHEEK)
		assert_eq(ch.beard_tone, 5)


func test_pilar_npc_uses_old_profile_and_new_fields() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Pilar"
	npc.model_id = &"pilar"
	npc.dialogue_id = &"pilar"
	npc.position = Vector3(30.0, 0.0, 30.0)
	tree.root.add_child(npc)
	var ch := npc._character
	assert_true(ch != null, "La Pilar ha de tenir personatge modular")
	if ch != null:
		var profile := CharacterStyleLibrary.profile_for("pilar", "raso")
		assert_eq(ch.gender, CharacterStyleLibrary.GENDER_FEMALE)
		assert_eq(ch.age, CharacterStyleLibrary.AGE_OLD,
			"La Pilar ha de ser gran")
		assert_eq(ch.hair_tone, int(profile["hair_tone"]))
		assert_eq(ch.face_shape, int(profile["face_shape"]))
		assert_eq(ch.scar, int(profile["scar"]))
		assert_eq(ch.hair_style, CharacterStyleLibrary.HAIR_NODE_NAMES.find("HairUpdo"),
			"La Pilar ha de dur el cabell blanc recollit (HairUpdo)")
	tree.root.remove_child(npc)
	npc.queue_free()


func test_new_hair_styles_are_available_for_creation_and_npcs() -> void:
	assert_eq(CharacterStyleLibrary.HAIR_NODE_NAMES.size(),
		CharacterStyleLibrary.HAIR_STYLE_NAMES.size(),
		"Hi ha d'haver un nom visible per a cada node de cabell")
	var nodes := CharacterStyleLibrary.HAIR_NODE_NAMES
	for node in ["HairSwept", "HairCrest", "HairUndercut", "HairUpdo",
			"HairWavyBob", "HairBangsBob", "HairBraidBun", "HairHazel"]:
		var idx := nodes.find(node)
		assert_true(idx >= 9, "El pentinat nou %s ha d'estar afegit després dels 9 existents" % node)
		assert_true(CharacterMaterialLibrary.HAIR_TEXTURE_FILES.has(node),
			"El pentinat %s ha de tenir textura PBR mapejada" % node)
		assert_eq(CharacterMaterialLibrary.HAIR_TEXTURE_FILES[node], CharacterMaterialLibrary.HAIR_CARDS,
			"El pentinat %s ha de fer servir l'atles de blens" % node)
		var tex := String(CharacterMaterialLibrary.HAIR_TEXTURE_FILES[node])
		assert_true(ResourceLoader.exists("%s/hair/%s_n.png" % [SKINS_DIR, tex]),
			"El pentinat %s ha de tenir mapa de normals de brins" % node)
	var male_new: Array[int] = [9, 10, 11]
	var female_new: Array[int] = [12, 13, 14, 15, 16]
	for i in male_new:
		assert_true(CharacterStyleLibrary.MALE_HAIR_STYLES.has(i),
			"El pentinat masculí nou %d ha d'estar disponible per a homes" % i)
		assert_false(CharacterStyleLibrary.FEMALE_HAIR_STYLES.has(i),
			"El pentinat masculí nou %d no ha de sortir a la llista femenina" % i)
	for i in female_new:
		assert_true(CharacterStyleLibrary.FEMALE_HAIR_STYLES.has(i),
			"El pentinat femení nou %d ha d'estar disponible per a dones" % i)
		assert_false(CharacterStyleLibrary.MALE_HAIR_STYLES.has(i),
			"El pentinat femení nou %d no ha de sortir a la llista masculina" % i)
	assert_eq(CharacterStyleLibrary.HAIR_STYLE_NAMES[10], "Cresta")
	assert_eq(CharacterStyleLibrary.HAIR_STYLE_NAMES[12], "Recollit")

	# Els perfils genèrics (NPCs) també fan servir els pentinats nous de manera
	# estable i respectant el gènere.
	var new_styles_seen := {}
	for seed in range(1, 400):
		var p := CharacterStyleLibrary.habitant_profile(seed)
		var style := int(p["hair_style"])
		var gender: StringName = p["gender"]
		assert_true(CharacterStyleLibrary.allowed_hair_styles(gender).has(style),
			"El pentinat genèric %d ha de ser permès per al gènere %s" % [style, String(gender)])
		assert_eq(style, int(CharacterStyleLibrary.habitant_profile(seed)["hair_style"]),
			"El pentinat genèric ha de ser estable per al mateix seed")
		if male_new.has(style) or female_new.has(style):
			new_styles_seen[style] = true
	assert_true(new_styles_seen.size() >= 4,
		"Els habitants genèrics han de poder dur pentinats nous")

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 1, "hair_style": 10, "hair_tone": 5,
		"beard_style": 0, "face_shape": 0, "age": 1, "scar": 0,
	})
	var crest := _find_mesh(ch, "HairCrest")
	var swept := _find_mesh(ch, "HairSwept")
	assert_true(crest != null, "La base masculina ha de tenir la malla HairCrest")
	if crest != null:
		assert_true(crest.visible, "El pentinat Cresta triat s'ha de veure")
		var cmat := crest.get_surface_override_material(0) as ShaderMaterial
		assert_true(cmat != null, "El pentinat nou ha de portar el shader de tint de cabell")
		if cmat != null:
			var tone: Color = cmat.get_shader_parameter("hair_tone")
			assert_true(tone.is_equal_approx(CharacterMaterialLibrary.hair_tint(5)),
				"El pentinat nou ha de respectar el to de cabell triat")
			assert_true(bool(cmat.get_shader_parameter("use_normal")),
				"El pentinat nou ha d'usar el mapa de normals de brins")
			assert_true(cmat.get_shader_parameter("normal_tex") != null,
				"El pentinat nou ha de rebre la textura de normals generada")
			assert_true(cmat.get_shader_parameter("source_tex") != null,
				"El pentinat nou ha de conservar la textura incrustada del GLB")
	if swept != null:
		assert_false(swept.visible, "Només el pentinat triat ha de ser visible")

	var ch2 := ModularCharacter.new()
	tree.root.add_child(ch2)
	track(ch2)
	ch2.setup({
		"gender": &"dona", "skin_tone": 0, "hair_style": 15, "hair_tone": 1,
		"beard_style": 0, "face_shape": 0, "age": 1, "scar": 0,
	})
	var bun := _find_mesh(ch2, "HairBraidBun")
	var bangs := _find_mesh(ch2, "HairBangsBob")
	assert_true(bun != null, "La base femenina ha de tenir el monyo trenat HairBraidBun")
	if bun != null:
		assert_true(bun.visible, "El monyo trenat triat s'ha de veure")
		var bmat := bun.get_surface_override_material(0) as ShaderMaterial
		assert_true(bmat != null, "El monyo trenat ha de portar el shader de tint de cabell")
		if bmat != null:
			var tone2: Color = bmat.get_shader_parameter("hair_tone")
			assert_true(tone2.is_equal_approx(CharacterMaterialLibrary.hair_tint(1)),
				"El monyo trenat ha de respectar el to de cabell triat")
			assert_true(bmat.get_shader_parameter("normal_tex") != null,
				"El monyo trenat ha de rebre la textura de normals generada")
	if bangs != null:
		assert_false(bangs.visible, "Els altres pentinats no s'han de veure")

	# El panell de creació permet triar els pentinats nous i mostra el seu nom.
	var panel := CharacterAppearancePanel.new()
	tree.root.add_child(panel)
	track(panel)
	panel.set_hair_style(10)
	assert_eq(panel.hair_style(), 10, "El panell ha d'acceptar la Cresta masculina")
	var label := panel._value_labels.get("cabell") as Label
	assert_true(label != null and label.text == "Cresta",
		"El panell ha de mostrar el nom del pentinat masculí nou")
	panel.set_gender(CharacterStyleLibrary.GENDER_FEMALE)
	panel.set_hair_style(15)
	assert_eq(panel.hair_style(), 15, "El panell ha d'acceptar el monyo trenat femení")
	if label != null:
		assert_eq(label.text, "Monyo trenat",
			"El panell ha de mostrar el nom del pentinat femení nou")


func test_eyes_are_not_red_and_match_the_look() -> void:
	for tone in CharacterMaterialLibrary.EYE_TONES:
		assert_true(tone.srgb_to_linear().r < tone.srgb_to_linear().g * 3.0, "Cap iris no pot ser vermell")
	for skin_tone in [3, 4, 5]:
		for hair_tone in 6:
			assert_eq(CharacterMaterialLibrary.eye_tone_for(skin_tone, hair_tone, 2), 0,
				"Les pells fosques porten ulls foscos")
	assert_eq(CharacterMaterialLibrary.eye_tone_for(0, 3, 1), CharacterMaterialLibrary.eye_tone_for(0, 3, 5),
		"El ros clar porta sempre el mateix color d'ulls")
	var ch := ModularCharacter.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(ch)
	track(ch)
	ch.setup({"gender": &"dona", "skin_tone": 0, "hair_tone": 4})
	var mat := _find_mesh(ch, "Eyes").get_surface_override_material(0) as ShaderMaterial
	assert_true(mat != null, "Els ulls han de fer servir el shader d'ulls")
	if mat != null:
		assert_eq(mat.get_shader_parameter("iris_color"), CharacterMaterialLibrary.EYE_TONES[3])


func test_skin_reflectance_is_physical_and_ordered() -> void:
	var last := 1.0
	for i in CharacterMaterialLibrary.SKIN_TONES.size():
		var mat := CharacterMaterialLibrary.skin(i) as ShaderMaterial
		var img := (mat.get_shader_parameter("albedo_tex") as Texture2D).get_image()
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGB8)
		img.resize(32, 32, Image.INTERPOLATE_LANCZOS)
		var mean: Vector3 = mat.get_shader_parameter("mean")
		var target: Vector3 = mat.get_shader_parameter("target")
		var contrast: float = mat.get_shader_parameter("contrast")
		var sum := 0.0
		for y in 32:
			for x in 32:
				# El mateix càlcul que fa `character_skin.gdshader`.
				var c := img.get_pixel(x, y).srgb_to_linear()
				sum += Color(target.x * pow(c.r / mean.x, contrast), target.y * pow(c.g / mean.y, contrast),
					target.z * pow(c.b / mean.z, contrast)).get_luminance()
		var seen := sum / 1024.0
		assert_true(seen > 0.03 and seen < 0.45, "La pell %d ha de reflectir com la real (%.2f)" % [i, seen])
		assert_true(seen < last, "Cada to ha de ser més fosc que l'anterior")
		last = seen
