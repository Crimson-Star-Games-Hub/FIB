@tool
extends McpTestSuite
## Pantalles en moviment (`AnimatedScreens`): cada model amb pantalla ha de sortir
## encès del seu carregador, amb la imatge ben orientada i davant del vidre, i ha de
## sobreviure a la fusió de peces estàtiques.

const KITS := ["ajuntament_brutalist", "bunker_brutalist", "hospital_brutalist", "raso_brutalist", "hero_extra"]
## Peces amb el material de pantalla que no en són: vidres de forn, tubs rebentats,
## i objectes massa petits perquè s'hi vegi res.
const NOT_SCREENS := ["CB_KitchenStove", "CB_KitchenStoveDirty", "RV_TVBurst", "PK_FieldRadio"]
const SCREEN_MATERIALS := ["MAT_FnScreen", "MAT_ScreenAmber", "MAT_ScreenGreen", "MAT_TerminalScreen",
	"MAT_RvScreenGreen", "MAT_RvTexGlow_terminal_verde"]


func suite_name() -> String:
	return "animated_screens"


func _holder() -> Node3D:
	var holder := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	track(holder)
	return holder


func _path_of(id: String) -> String:
	if id.begins_with("RV_"):
		return ReservaAssets.path_for(id)
	for kit: String in KITS:
		var path := "res://assets/models/%s/%s.glb" % [kit, id]
		if ResourceLoader.exists(path):
			return path
	return ""


func _screens(root: Node) -> Array[Node]:
	return root.find_children(AnimatedScreens.NODE_NAME + "*", "MeshInstance3D", true, false)


func test_every_sheet_lights_its_screens() -> void:
	var holder := _holder()
	for id: String in AnimatedScreens.SCREENS:
		var sheet: Dictionary = AnimatedScreens.SCREENS[id]
		var scene := load(_path_of(id)) as PackedScene
		assert_true(scene != null, "%s no es troba" % id)
		if scene == null:
			continue
		var inst := scene.instantiate() as Node3D
		holder.add_child(inst)
		var wanted: int = (sheet.parts as Array).size() + (sheet.get("also_parts", []) as Array).size()
		assert_eq(AnimatedScreens.attach(inst), wanted, "%s: pantalles enceses" % id)
		for node in _screens(inst):
			_check_face(id, node as MeshInstance3D)


## UV de 0 a 1, lletres al dret i cara visible des del davant.
func _check_face(id: String, face: MeshInstance3D) -> void:
	var arrays := face.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var data: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var low := Vector2.INF
	var high := -Vector2.INF
	for uv in uvs:
		low = low.min(uv)
		high = high.max(uv)
	assert_true(low.is_equal_approx(Vector2.ZERO) and high.is_equal_approx(Vector2.ONE), "%s: UV %s-%s" % [id, low, high])
	assert_true(data[0].y > 0.5 and data[0].y < 5.0, "%s: proporció %s" % [id, data[0].y])
	var wrong := 0
	for i in range(0, indices.size(), 3):
		var a := indices[i]
		var b := indices[i + 1]
		var c := indices[i + 2]
		# A Godot la cara visible és la que gira com el rellotge.
		if (verts[c] - verts[a]).cross(verts[b] - verts[a]).dot(normals[a]) < 0.0:
			wrong += 1
		# Imatge no emmirallada: a la pantalla, x cap a la dreta i y cap avall.
		if (uvs[b] - uvs[a]).cross(uvs[c] - uvs[a]) < 0.0:
			wrong += 1
	assert_eq(wrong, 0, "%s: cares girades o imatge emmirallada" % id)
	assert_eq(face.material_override, AnimatedScreens.material(), "%s: material compartit" % id)


func test_no_model_with_a_screen_is_left_static() -> void:
	var known: Array = AnimatedScreens.SCREENS.keys() + NOT_SCREENS
	var missing: Array[String] = []
	var folders: Array[String] = ["res://assets/models/casa_brutalist/"]
	for kit: String in KITS:
		folders.append("res://assets/models/%s/" % kit)
	for family in ReservaAssets.families():
		folders.append(ReservaAssets.ROOT + family + "/")
	for folder in folders:
		for file in ResourceLoader.list_directory(folder):
			if not file.ends_with(".glb") or known.has(file.get_basename()):
				continue
			var state := (load(folder + file) as PackedScene).get_state()
			for node in state.get_node_count():
				for prop in state.get_node_property_count(node):
					var mesh := state.get_node_property_value(node, prop) as Mesh
					for i in (mesh.get_surface_count() if mesh != null else 0):
						var mat := mesh.surface_get_material(i)
						if mat != null and SCREEN_MATERIALS.has(mat.resource_name):
							missing.append(file)
	assert_true(missing.is_empty(), "Models amb pantalla sense fitxa a AnimatedScreens: %s" % [missing])


func test_loaders_turn_screens_on() -> void:
	var holder := _holder()
	var made := {
		"hospital": MansionAssets.spawn_hospital(holder, "monitor", Vector3.ZERO),
		"ajuntament": MansionAssets.spawn_ajuntament(holder, "computer", Vector3(3, 0, 0)),
		"raso": RasoAssets.spawn(holder, "motel_tv", Vector3(6, 0, 0)),
		"bunker": BrutalistAssets.spawn_bunker(holder, "security_desk", Vector3(9, 0, 0)),
		"reserva": ReservaAssets.spawn(holder, "RV_TvValve", Vector3(12, 0, 0)),
		"hero": HeroExtraAssets.spawn(holder, "terminal", Vector3(15, 0, 0)),
	}
	for kit: String in made:
		assert_eq(_screens(made[kit]).size(), 1, "%s: el carregador ha d'encendre la pantalla" % kit)


func test_batched_screens_keep_their_picture() -> void:
	var holder := _holder()
	MansionAssets.spawn_hospital(holder, "monitor", Vector3.ZERO)
	RasoAssets.spawn(holder, "motel_tv", Vector3(3, 0, 0))
	StaticBatcher.bake(holder)
	var kinds := {}
	var lots := 0
	for mi: MeshInstance3D in holder.find_children("StaticBatch*", "MeshInstance3D", true, false):
		if mi.material_override != AnimatedScreens.material():
			continue
		lots += 1
		var data: PackedVector2Array = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV2]
		for v in data:
			kinds[int(v.x)] = true
	assert_eq(lots, 1, "Totes les pantalles en una sola crida")
	assert_true(kinds.has(AnimatedScreens.Kind.VITALS) and kinds.has(AnimatedScreens.Kind.TV),
		"Cada pantalla conserva el seu tipus: %s" % [kinds.keys()])


func test_pages_fit_and_use_known_letters() -> void:
	assert_eq(ScreenPages.FONT.length(), ScreenPages.GLYPHS * 10, "Cinc columnes per lletra")
	assert_true(ScreenPages.Page.size() <= ScreenPages.MAX_PAGES, "El shader només té lloc per a %d pàgines" % ScreenPages.MAX_PAGES)
	for page: int in ScreenPages.TEXT:
		var width := ScreenPages.READOUT_COLUMNS if ScreenPages.READOUTS.has(page) else ScreenPages.COLUMNS
		for line: String in ScreenPages.TEXT[page]:
			assert_true(line.length() <= width, "Línia massa llarga: «%s»" % line)
			for letter in line:
				assert_true(letter == " " or ScreenPages.code_of(letter) != ScreenPages.FIRST_CODE, "«%s» no té dibuix" % letter)
	var rows := ScreenPages.rows_table()
	assert_eq(ScreenPages.text_texture().get_height(), rows[-1].x + rows[-1].y, "Taula de pàgines i textura quadren")


func test_inhibitor_screen_changes_alone() -> void:
	var terminal := InhibitorTerminal.new()
	track(terminal)
	(Engine.get_main_loop() as SceneTree).root.add_child(terminal)
	var own := terminal._screen
	assert_true(own != null and own != AnimatedScreens.material(), "L'ordinador necessita material propi")
	terminal._apply_active_state(false)
	assert_eq(own.get_shader_parameter("forced_page"), ScreenPages.Page.INHIBITOR_ON, "En encendre'l canvia el text")
	terminal.show_destroyed()
	assert_eq(own.get_shader_parameter("forced_page"), ScreenPages.Page.NO_REPLY, "Rebentat, no respon")
	assert_eq(AnimatedScreens.material().get_shader_parameter("forced_page"), null, "La resta de pantalles no canvien")


func test_reduced_motion_calms_the_screens() -> void:
	var was: bool = GameSettings.access[&"reduced_motion"]
	var mat := AnimatedScreens.material()
	GameSettings.access[&"reduced_motion"] = true
	AnimatedScreens.refresh_calm()
	assert_eq(mat.get_shader_parameter("calm"), 1.0, "Moviment reduït")
	GameSettings.access[&"reduced_motion"] = was
	AnimatedScreens.refresh_calm()
