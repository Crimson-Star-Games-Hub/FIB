extends McpTestSuite
## Proves de la Fase E de qualitat d'assets:
##   - paleta de 6 colors per zona aplicada a llums, decals i tints de roba;
##   - `assets/Test` renombrat a `assets/Production` i packs antics retirats;
##   - fons de càrrega només amb captures reals del joc;
##   - armes unificades als models HERO de Blender;
##   - personatges modulars realistes de MakeHuman/MPFB2 + Blender (cos base en
##     roba interior + peces de dalt i de baix intercanviables, cobertura del
##     cos amb shape keys i animacions), equipament del jugador i roba al cadàver.

const CAPTURES_DIR := "res://assets/Backgrounds/Captures"
const CHARS_DIR := "res://assets/models/characters"
const BUILD_SCRIPT := "res://assets/models/characters_source/build_characters.py"
const BASE_FILES := ["base_male.glb", "base_female.glb"]
## Cobertures pròpies, sense peça de MakeHuman al darrere (`cloth/cover_shapes.py`).
const OWN_COVERS := ["Hide_top_tank"]
## Blink, Talk, Hide_UnderwearTop i Hide_UnderwearBottom (`add_face_expressions.py`).
const EXPRESSION_SHAPES := 4
const GARMENT_FILES := {
	&"top_tshirt": "top_tshirt.glb", &"top_shirt": "top_shirt.glb",
	&"top_jacket": "top_jacket.glb", &"top_turtleneck": "top_turtleneck.glb",
	&"bottom_trousers": "bottom_trousers.glb", &"bottom_jeans": "bottom_jeans.glb",
	&"bottom_workpants": "bottom_workpants.glb", &"bottom_shorts": "bottom_shorts.glb",
	&"top_tshirt_torn": "top_tshirt_torn.glb", &"top_shirt_torn": "top_shirt_torn.glb",
	&"top_militar": "top_militar.glb", &"top_leather": "top_leather.glb",
	&"top_doctor_coat": "top_doctor_coat.glb", &"top_coat_worn": "top_coat_worn.glb",
	&"bottom_jeans_torn": "bottom_jeans_torn.glb", &"bottom_militar": "bottom_militar.glb",
	&"top_sweater": "top_sweater.glb", &"top_boho": "top_boho.glb",
	&"top_suit": "top_suit.glb", &"top_fisherman": "top_fisherman.glb",
	&"bottom_trousers_alt": "bottom_trousers_alt.glb", &"bottom_jeans_alt": "bottom_jeans_alt.glb",
	&"bottom_shorts_jeans": "bottom_shorts_jeans.glb",
}


func suite_name() -> String:
	return "asset_phase_e"


func setup() -> void:
	GameState.start_new_character("Prova E", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.modal_open = false
	GameState.inventory.max_weight = 100.0


func teardown() -> void:
	GameState.modal_open = false


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _dir_exists(path: String) -> bool:
	return DirAccess.open(path) != null


func _collect_descendants(node: Node, out: Array) -> void:
	out.append(node)
	for c in node.get_children():
		_collect_descendants(c, out)


func _find_skel(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for c in node.get_children():
		var s := _find_skel(c)
		if s != null:
			return s
	return null


func _find_anim(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var a := _find_anim(c)
		if a != null:
			return a
	return null


# ============================================================================
#  Paleta de zona (6 colors) aplicada a llums, decals i tints
# ============================================================================

func test_zone_palettes_have_six_colors_and_are_distinct() -> void:
	var zones := ZonePalette.zone_names()
	assert_eq(zones.size(), 44, "Hi ha d'haver paletes per a les 44 zones (disset són de les cinc ciutats)")
	var primaries: Dictionary = {}
	for z in zones:
		var p := ZonePalette.palette(z)
		assert_eq(p.size(), 6, "La paleta de '%s' ha de tenir 6 colors" % z)
		assert_eq(ZonePalette.colors(z).size(), 6, "colors('%s') ha de retornar 6 colors" % z)
		for role in ZonePalette.ROLE_KEYS:
			assert_has_key(p, role, "Falta el rol '%s' a la paleta de '%s'" % [role, z])
			assert_true(p[role] is Color, "El color '%s' de '%s' ha de ser Color" % [role, z])
		primaries[(p["primary"] as Color).to_html(false)] = true
	assert_gt(primaries.size(), 8, "Les zones han de tenir primaris propis i no un de sol")
	# Els llums de zona hereten la paleta (no són iguals entre zones).
	assert_ne(
		ZonePalette.lamp_color("mansion", "warm").to_html(false),
		ZonePalette.lamp_color("bunker", "warm").to_html(false),
		"El llum càlid de la mansió i el búnquer ha de ser diferent"
	)
	assert_ne(
		ZonePalette.lamp_color("hospital", "cold").to_html(false),
		ZonePalette.lamp_color("platja", "cold").to_html(false),
		"El llum fred de l'hospital i la platja ha de ser diferent"
	)
	assert_ne(
		ZonePalette.lamp_glow("clavegueram", "red").to_html(false),
		ZonePalette.lamp_glow("bunker", "red").to_html(false),
		"El halo vermell ha de variar amb l'accent de cada zona"
	)


func test_palette_tints_decals_and_clothes() -> void:
	var base := Color(0.50, 0.50, 0.50, 0.70)
	var tinted := ZonePalette.decal_tint("hospital", "damp_stain", base)
	assert_true(is_equal_approx(tinted.a, base.a), "El tint del decal ha de conservar l'alfa")
	assert_ne(tinted.to_html(false), base.to_html(false), "La zona ha de tenyir el decal")
	var other := ZonePalette.decal_tint("mansion", "damp_stain", base)
	assert_ne(other.to_html(false), tinted.to_html(false), "Dues zones han de tenyir diferent")
	var poster := ZonePalette.decal_tint("ajuntament", "poster_mercado", base)
	assert_ne(poster.to_html(false), base.to_html(false), "Els cartells també reben la paleta")
	var outfit := ZonePalette.outfit_tint("motel", Color.WHITE)
	assert_ne(outfit.to_html(false), Color.WHITE.to_html(false), "La roba rep el tint de la zona")
	# El codi ha de fer servir la paleta a llums, decals i roba.
	var ambient := _text("res://scripts/ambient_life.gd")
	assert_contains(ambient, "ZonePalette.lamp_color(", "AmbientLife ha d'agafar el color del llum de la paleta")
	assert_contains(ambient, "ZonePalette.lamp_glow(", "AmbientLife ha d'agafar el halo de la paleta")
	var decal := _text("res://scripts/decal_pass.gd")
	assert_contains(decal, "ZonePalette.decal_tint(", "DecalPass ha d'aplicar la paleta als decals")
	assert_contains(decal, "_tint_opts(", "Els decals han de passar el tint de zona")
	var modular := _text("res://scripts/modular_character.gd")
	assert_contains(modular, "ZonePalette.outfit_tint(", "La roba modular ha d'aplicar la paleta de la zona")


# ============================================================================
#  Renombrat d'assets/Test a assets/Production i retirada de packs antics
# ============================================================================

func test_assets_test_renamed_to_production_and_old_packs_removed() -> void:
	assert_true(_dir_exists("res://assets/Production"), "Ha d'existir assets/Production")
	assert_false(_dir_exists("res://assets/Test"), "No ha de quedar assets/Test")
	assert_true(_dir_exists("res://assets/Production/500-game-sound-effects"),
		"Els efectes de so s'han de conservar dins assets/Production")
	assert_true(_dir_exists("res://assets/Production/Forest Model Pack"),
		"El pack del bosc s'ha de conservar dins assets/Production")
	assert_false(_dir_exists("res://assets/Production/Characters_psx_1.2"),
		"Els personatges PSX antics no han de quedar a Production")
	assert_false(_dir_exists("res://assets/Production/NewCharacters"),
		"Els personatges Quaternius antics no han de quedar a Production")
	assert_false(_dir_exists("res://assets/PSX Mega Pack"),
		"El PSX Mega Pack antic s'ha de retirar en unificar armes i NPCs")
	# Cap script viu no ha de referenciar les rutes antigues.
	var dir := DirAccess.open("res://scripts")
	assert_true(dir != null, "Ha d'existir la carpeta de scripts")
	if dir == null:
		return
	for fn in dir.get_files():
		if not fn.ends_with(".gd"):
			continue
		var src := _text("res://scripts/" + fn)
		assert_false(src.contains("res://assets/Test/"), "%s encara referencia assets/Test" % fn)
		assert_false(src.contains("res://assets/PSX Mega Pack/"),
			"%s encara referencia el PSX Mega Pack" % fn)
		assert_false(src.contains("Characters_psx_1.2"), "%s encara referencia els personatges PSX" % fn)
		assert_false(src.contains("assets/Production/NewCharacters"), "%s encara referencia NewCharacters" % fn)


func test_loading_backgrounds_are_only_real_captures() -> void:
	assert_true(_dir_exists(CAPTURES_DIR), "Ha d'existir la carpeta de captures reals")
	var dir := DirAccess.open(CAPTURES_DIR)
	assert_true(dir != null)
	if dir == null:
		return
	var count := 0
	for fn in dir.get_files():
		if not fn.ends_with(".png"):
			continue
		count += 1
		var tex := load(CAPTURES_DIR + "/" + fn) as Texture2D
		assert_true(tex != null, "La captura %s ha de carregar" % fn)
		if tex != null:
			assert_eq(tex.get_size(), Vector2(1920, 1080), "La captura %s ha de ser 1920x1080" % fn)
	assert_gt(count, 10, "Hi ha d'haver més de 10 captures reals de fons")
	var bg := DirAccess.open("res://assets/Backgrounds")
	assert_true(bg != null)
	if bg != null:
		var dirs: Array = []
		for d in bg.get_directories():
			dirs.append(d)
		assert_eq(dirs.size(), 1, "Backgrounds només ha de contenir una carpeta (les captures reals)")
		assert_true(dirs.has("Captures"), "La carpeta de fons ha de ser Captures")
	var loading := _text("res://scripts/loading_screen.gd")
	assert_contains(loading, "res://assets/Backgrounds/Captures", "La càrrega ha d'usar les captures")
	assert_false(loading.contains("CyberCity Backgrounds"), "No hi ha d'haver CyberCity")
	assert_false(loading.contains("Doomsday Backgrounds"), "No hi ha d'haver Doomsday")


# ============================================================================
#  Armes unificades (HERO de Blender)
# ============================================================================

func test_all_weapon_models_are_blender_hero() -> void:
	var ids := WeaponModelLibrary.model_ids()
	assert_eq(ids.size(), 7 + WeaponCatalog.ids().size(), "Totes les armes han de tenir model HERO")
	var hero_ids := HeroWeaponLibrary.model_ids()
	assert_eq(hero_ids.size(), 7 + WeaponCatalog.ids().size(),
		"HeroWeaponLibrary ha de registrar les originals i les del catàleg")
	for id in ids:
		assert_true(HeroWeaponLibrary.has_model(id), "HeroWeaponLibrary ha de tenir '%s'" % id)
		var path: String = WeaponModelLibrary.model_path(id)
		assert_true(path.begins_with("res://assets/models/hero_extra/"),
			"El model de '%s' ha de ser HERO de Blender: %s" % [id, path])
		assert_true(path.ends_with(".glb"), "El model de '%s' ha de ser GLB" % id)
		assert_true(ResourceLoader.exists(path), "Falta el GLB de '%s'" % path)
		var node := WeaponModelLibrary.make(id)
		assert_true(node != null, "El model de '%s' ha de carregar" % id)
		if node != null:
			var meshes: Array = []
			_collect_descendants(node, meshes)
			var has_mesh := false
			for m in meshes:
				if m is MeshInstance3D:
					has_mesh = true
			assert_true(has_mesh, "El model de '%s' ha de tenir malla" % id)
			node.free()
	var item_pickup := _text("res://scripts/item_pickup.gd")
	assert_contains(item_pickup, "WeaponModelLibraryScript.make", "El pickup ha d'usar el registre d'armes")
	var viewmodel := _text("res://scripts/weapon_viewmodel.gd")
	assert_contains(viewmodel, "HeroWeaponLibraryScript.make", "El viewmodel ha de preferir HeroWeaponLibrary")


# ============================================================================
#  Personatges modulars de Blender
# ============================================================================

func test_modular_asset_files_and_skeleton() -> void:
	assert_true(FileAccess.file_exists(BUILD_SCRIPT), "Ha d'existir l'script de Blender dels personatges")
	for extra in [
		"res://assets/models/characters_source/prepare_makehuman_textures.py",
		"res://assets/models/characters_source/postprocess_glb.py",
	]:
		assert_true(FileAccess.file_exists(extra), "Ha d'existir l'auxiliar de personatges %s" % extra)
	var build_src := _text(BUILD_SCRIPT)
	assert_contains(build_src, "MPFB", "El generador ha de fer servir MPFB2")
	assert_contains(build_src, "MakeHuman", "El generador ha de fer servir assets de MakeHuman")
	var required_bones := [
		"pelvis", "spine_03", "neck_01", "head", "clavicle_l", "upperarm_l",
		"lowerarm_l", "hand_l", "thigh_l", "calf_l", "foot_l",
	]
	for fn in BASE_FILES:
		var path: String = CHARS_DIR + "/" + String(fn)
		assert_true(ResourceLoader.exists(path), "Falta el cos base %s" % path)
		var ps := load(path) as PackedScene
		assert_true(ps != null, "%s ha de ser una escena" % path)
		if ps == null:
			continue
		var inst := ps.instantiate()
		var skel := _find_skel(inst)
		assert_true(skel != null, "%s ha de tenir Skeleton3D" % fn)
		if skel != null:
			assert_gt(skel.get_bone_count(), 45, "%s ha de tenir l'esquelet de joc complet" % fn)
			for bn in required_bones:
				assert_true(skel.find_bone(bn) != -1, "%s ha de tenir l'os %s" % [fn, bn])
		var anim := _find_anim(inst)
		assert_true(anim != null, "%s ha de tenir AnimationPlayer" % fn)
		if anim != null:
			assert_true(anim.has_animation("Idle"), "%s ha de tenir el clip Idle" % fn)
			assert_true(anim.has_animation("Walk"), "%s ha de tenir el clip Walk" % fn)
		var nodes: Array = []
		_collect_descendants(inst, nodes)
		var mesh_names: Array = []
		var body_mi: MeshInstance3D = null
		for n in nodes:
			if n is MeshInstance3D:
				var node_name := String((n as Node).name)
				mesh_names.append(node_name)
				var mi := n as MeshInstance3D
				assert_true(mi.skin != null, "La malla %s ha d'anar lligada a l'esquelet" % node_name)
				if node_name == "Body":
					body_mi = mi
		var expected_meshes: Array = ["Body", "UnderwearTop", "UnderwearBottom", "Shoes", "Eyes",
			"Eyebrows", "Eyelashes"]
		for style in (CharacterStyleLibrary.MALE_HAIR_STYLES if fn == "base_male.glb" else CharacterStyleLibrary.FEMALE_HAIR_STYLES):
			expected_meshes.append(CharacterStyleLibrary.HAIR_NODE_NAMES[style])
		if fn == "base_male.glb":
			for beard_name in CharacterStyleLibrary.BEARD_NODE_NAMES:
				expected_meshes.append(beard_name)
		for needed in expected_meshes:
			assert_true(mesh_names.has(needed), "%s ha de contenir la malla %s" % [fn, needed])
		if fn == "base_female.glb":
			for beard_name in CharacterStyleLibrary.BEARD_NODE_NAMES:
				assert_false(mesh_names.has(beard_name),
					"La base femenina no ha de portar la barba %s" % beard_name)
		assert_true(body_mi != null, "%s ha de tenir el cos Body" % fn)
		if body_mi != null and body_mi.mesh != null:
			assert_eq(body_mi.mesh.get_blend_shape_count(),
				GARMENT_FILES.size() + OWN_COVERS.size() + CharacterStyleLibrary.FACE_NODE_NAMES.size() + CharacterStyleLibrary.FACE_TRAIT_NAMES.size() + EXPRESSION_SHAPES,
				"%s ha de portar les shape keys de cobertura de roba, les de forma de la cara i les d'expressió" % fn)
			var shape_names: Array = []
			for i in range(body_mi.mesh.get_blend_shape_count()):
				shape_names.append(String(body_mi.mesh.get_blend_shape_name(i)))
			for gk in GARMENT_FILES.keys():
				assert_true(shape_names.has("Hide_" + String(gk)),
					"%s ha de tenir la shape key Hide_%s" % [fn, gk])
			for face_key in CharacterStyleLibrary.FACE_NODE_NAMES:
				assert_true(shape_names.has(face_key),
					"%s ha de tenir la shape key de cara %s" % [fn, face_key])
		inst.free()
	for g in ["male", "female"]:
		for mesh_key in GARMENT_FILES.keys():
			var path: String = CHARS_DIR + "/garments/%s/%s" % [g, String(GARMENT_FILES[mesh_key])]
			assert_true(ResourceLoader.exists(path), "Falta la peça de roba %s" % path)
			var ps := load(path) as PackedScene
			assert_true(ps != null)
			if ps == null:
				continue
			var inst := ps.instantiate()
			var skel := _find_skel(inst)
			assert_true(skel != null, "%s ha de portar esquelet" % path)
			if skel != null:
				assert_gt(skel.get_bone_count(), 45, "%s ha de compartir l'esquelet del cos" % path)
			var nodes: Array = []
			_collect_descendants(inst, nodes)
			var found := false
			for n in nodes:
				if n is MeshInstance3D:
					var mi := n as MeshInstance3D
					if String((n as Node).name) == "Garment":
						found = true
						assert_true(mi.skin != null, "La roba s'ha de deformar amb l'esquelet")
						var mat := mi.mesh.surface_get_material(0)
						assert_true(mat is BaseMaterial3D, "La roba ha de tenir material PBR del GLB")
						# Les peces de patró propi (`FAB_*`) prenen la textura de CharacterFabrics.
						if mat is BaseMaterial3D and not CharacterFabrics.is_fabric(mat):
							assert_true((mat as BaseMaterial3D).albedo_texture != null,
								"La roba %s ha de portar textura de teixit incrustada" % path)
							assert_true((mat as BaseMaterial3D).normal_texture != null,
								"La roba %s ha de portar mapa de normals incrustat" % path)
			assert_true(found, "%s ha de contenir la malla Garment" % path)
			inst.free()


func test_clothing_catalog_combines_any_top_with_any_bottom() -> void:
	var top_ids := ClothingLibrary.ids_for_slot(ClothingLibrary.SLOT_TOP)
	var bottom_ids := ClothingLibrary.ids_for_slot(ClothingLibrary.SLOT_BOTTOM)
	assert_gt(top_ids.size(), 3, "Calen prou peces de dalt per combinar")
	assert_gt(bottom_ids.size(), 3, "Calen prou peces de baix per combinar")
	var mesh_keys_top: Dictionary = {}
	var mesh_keys_bottom: Dictionary = {}
	for id in top_ids:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "La peça de dalt %s ha d'existir a l'ItemDB" % id)
		if def == null:
			continue
		assert_true(def.is_clothing(), "%s ha de ser roba modular" % id)
		assert_eq(def.category, ItemDef.Category.ARMOR, "%s ha de ser categoritzada com a roba" % id)
		assert_eq(def.equip_slot, GameState.SLOT_TOP, "%s ha d'anar a la ranura top" % id)
		assert_true(ModularCharacter.GARMENT_PATHS.has(def.outfit_mesh), "Malla de %s no registrada" % id)
		assert_true(def.icon != null, "%s ha de tenir icona" % id)
		mesh_keys_top[def.outfit_mesh] = true
		assert_eq(ClothingLibrary.slot_for(id), ClothingLibrary.SLOT_TOP)
	for id in bottom_ids:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "La peça de baix %s ha d'existir a l'ItemDB" % id)
		if def == null:
			continue
		assert_true(def.is_clothing(), "%s ha de ser roba modular" % id)
		assert_eq(def.equip_slot, GameState.SLOT_BOTTOM, "%s ha d'anar a la ranura bottom" % id)
		assert_true(ModularCharacter.GARMENT_PATHS.has(def.outfit_mesh), "Malla de %s no registrada" % id)
		assert_true(def.icon != null, "%s ha de tenir icona" % id)
		mesh_keys_bottom[def.outfit_mesh] = true
		assert_eq(ClothingLibrary.slot_for(id), ClothingLibrary.SLOT_BOTTOM)
	# Tots els talls de malla (18 de dalt i 12 de baix) han de ser presents i
	# qualsevol combinació és vàlida perquè comparteixen esquelet.
	assert_eq(mesh_keys_top.size(), 18, "Hi ha d'haver 18 talls de peça de dalt")
	assert_eq(mesh_keys_bottom.size(), 12, "Hi ha d'haver 12 talls de peça de baix")
	assert_gt(top_ids.size() * bottom_ids.size(), 100, "Han de sortir moltes combinacions possibles")


func test_modular_character_swaps_any_combination_and_leaves_underwear() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null)
	if tree == null:
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	var outfit := ClothingLibrary.default_outfit("vip_magnat", "mansion")
	ch.setup({
		"gender": &"home", "skin_tone": 2, "hair_style": 1, "hair_tone": 0,
		"top": outfit["top"], "bottom": outfit["bottom"], "zone": "mansion",
	})
	assert_true(ch.skeleton() != null, "El personatge ha de tenir esquelet")
	var anim := ch.animation_player()
	assert_true(anim != null, "El personatge ha de tenir AnimationPlayer")
	if anim != null:
		assert_true(anim.has_animation("Idle") and anim.has_animation("Walk"),
			"Els clips Idle/Walk han d'estar al cos base")
	assert_true(ch.is_wearing_top() and ch.is_wearing_bottom(), "Ha de començar amb dalt i baix")
	assert_true(ch.garment_node(ModularCharacter.SLOT_TOP) != null, "Node de roba de dalt")
	assert_true(ch.garment_node(ModularCharacter.SLOT_BOTTOM) != null, "Node de roba de baix")
	# Tots els talls de dalt × tots els talls de baix.
	var top_rep: Array[StringName] = []
	var bottom_rep: Array[StringName] = []
	var seen_top: Dictionary = {}
	var seen_bottom: Dictionary = {}
	for id in ClothingLibrary.ids_for_slot(ClothingLibrary.SLOT_TOP):
		var mv := ItemDB.by_id(id).outfit_mesh
		if not seen_top.has(mv):
			seen_top[mv] = true
			top_rep.append(id)
	for id in ClothingLibrary.ids_for_slot(ClothingLibrary.SLOT_BOTTOM):
		var mv := ItemDB.by_id(id).outfit_mesh
		if not seen_bottom.has(mv):
			seen_bottom[mv] = true
			bottom_rep.append(id)
	for ti in top_rep:
		for bi in bottom_rep:
			ch.set_top_item(ti)
			ch.set_bottom_item(bi)
			assert_eq(ch.top_item, ti, "La peça de dalt ha de canviar a %s" % ti)
			assert_eq(ch.bottom_item, bi, "La peça de baix ha de canviar a %s" % bi)
			assert_true(ch.is_wearing_top() and ch.is_wearing_bottom(),
				"La combinació %s + %s ha de ser vàlida" % [ti, bi])
			assert_true(ch.garment_node(ModularCharacter.SLOT_TOP) != null, "Malla de dalt present")
			assert_true(ch.garment_node(ModularCharacter.SLOT_BOTTOM) != null, "Malla de baix present")
			for slot in [ModularCharacter.SLOT_TOP, ModularCharacter.SLOT_BOTTOM]:
				assert_true(_follows_body(ch, ch.garment_node(slot)),
					"La roba ha de seguir l'esquelet del cos (%s + %s)" % [ti, bi])
	# Treure la roba deixa el personatge en roba interior (cos + calçotets).
	ch.remove_top()
	assert_false(ch.is_wearing_top(), "Sense peça de dalt no ha de portar res a dalt")
	assert_true(ch.top_item.is_empty())
	assert_true(ch.garment_node(ModularCharacter.SLOT_TOP) == null)
	assert_true(ch.is_wearing_bottom(), "La peça de baix ha de continuar posada")
	ch.remove_bottom()
	assert_false(ch.is_wearing_bottom(), "Sense peça de baix ha de quedar en roba interior")
	assert_true(ch.garment_node(ModularCharacter.SLOT_BOTTOM) == null)
	var nodes: Array = []
	_collect_descendants(ch, nodes)
	var has_underwear := false
	for n in nodes:
		if n is MeshInstance3D and String((n as Node).name) == "UnderwearBottom":
			has_underwear = true
	assert_true(has_underwear, "El cos base amb roba interior ha de continuar visible")
	# També ha de funcionar amb el cos femení.
	ch.setup({"gender": &"dona", "top": &"camisa_blava", "bottom": &"texans_blaus", "hair_style": 2})
	assert_true(ch.skeleton() != null and ch.is_wearing_top() and ch.is_wearing_bottom(),
		"El cos femení també ha de suportar roba modular")


# ============================================================================
#  Equipament del jugador (dalt + baix simultanis, qualsevol combinació)
# ============================================================================

func test_player_equips_top_and_bottom_simultaneously_and_swaps() -> void:
	var top1 := ItemDB.by_id(&"camiseta_blanca")
	var top2 := ItemDB.by_id(&"jaqueta_marro")
	var bottom1 := ItemDB.by_id(&"pantalons_grisos")
	var bottom2 := ItemDB.by_id(&"texans_blaus")
	for d in [top1, top2, bottom1, bottom2]:
		assert_true(GameState.inventory.add_item(d, 1), "S'ha de poder afegir %s a l'inventari" % d.display_name)
	assert_true(GameState.slot_for_def(top1) == GameState.SLOT_TOP, "La peça de dalt ha d'anar a top")
	assert_true(GameState.slot_for_def(bottom1) == GameState.SLOT_BOTTOM, "La peça de baix ha d'anar a bottom")
	assert_true(GameState.is_equipable(top1) and GameState.is_equipable(bottom1))
	assert_true(GameState.equip(top1), "S'ha de poder equipar la camiseta")
	assert_true(GameState.equip(bottom1), "S'ha de poder equipar els pantalons alhora")
	assert_eq(GameState.equipped_id(GameState.SLOT_TOP), top1.id)
	assert_eq(GameState.equipped_id(GameState.SLOT_BOTTOM), bottom1.id)
	assert_true(GameState.equipped_id(GameState.SLOT_WEAPON).is_empty(), "La roba no ha d'ocupar la ranura d'arma")
	assert_true(GameState.is_equipped(top1) and GameState.is_equipped(bottom1))
	# Canviar només la peça de dalt sense tocar la de baix.
	assert_true(GameState.equip(top2), "S'ha de poder canviar la peça de dalt")
	assert_eq(GameState.equipped_id(GameState.SLOT_TOP), top2.id)
	assert_eq(GameState.equipped_id(GameState.SLOT_BOTTOM), bottom1.id, "El pantaló s'ha de mantenir")
	# Combinació creuada: qualsevol dalt amb qualsevol baix.
	assert_true(GameState.equip(bottom2))
	assert_eq(GameState.equipped_id(GameState.SLOT_TOP), top2.id)
	assert_eq(GameState.equipped_id(GameState.SLOT_BOTTOM), bottom2.id)
	# Guardat i càrrega conserven les dues peces de roba.
	var data := GameState.to_save_data()
	GameState.start_new_character("Altre", GameState.GENDER_FEMALE, {})
	assert_true(GameState.equipped_id(GameState.SLOT_TOP).is_empty()
		and GameState.equipped_id(GameState.SLOT_BOTTOM).is_empty(),
		"Un personatge nou comença sense roba equipada")
	assert_true(GameState.restore_from_save_data(data), "La càrrega ha de funcionar")
	assert_eq(GameState.equipped_id(GameState.SLOT_TOP), top2.id, "El guardat conserva la peça de dalt")
	assert_eq(GameState.equipped_id(GameState.SLOT_BOTTOM), bottom2.id, "El guardat conserva la peça de baix")
	# Desequipar una ranura no toca l'altra.
	assert_eq(GameState.unequip(GameState.SLOT_TOP), top2.id)
	assert_eq(GameState.equipped_id(GameState.SLOT_TOP), &"")
	assert_eq(GameState.equipped_id(GameState.SLOT_BOTTOM), bottom2.id)


func test_npc_default_outfits_and_zone_tints_are_valid() -> void:
	var roles := ["vip_magnat", "cambrer", "cuiner", "guarda", "metge", "capella", "mutant", "obrer"]
	var top_ids := ClothingLibrary.ids_for_slot(ClothingLibrary.SLOT_TOP)
	var bottom_ids := ClothingLibrary.ids_for_slot(ClothingLibrary.SLOT_BOTTOM)
	for role in roles:
		var outfit := ClothingLibrary.default_outfit(role, "motel")
		var top := StringName(outfit.get("top", &""))
		var bottom := StringName(outfit.get("bottom", &""))
		assert_true(top_ids.has(top), "El rol %s ha de tenir una peça de dalt del catàleg" % role)
		assert_true(bottom_ids.has(bottom), "El rol %s ha de tenir una peça de baix del catàleg" % role)
		assert_true(ClothingLibrary.is_clothing(top) and ClothingLibrary.is_clothing(bottom),
			"El conjunt de %s ha d'existir a l'ItemDB" % role)
	# Els rols sense conjunt fix són deterministes i qualsevol dalt amb qualsevol baix és vàlid.
	var a := ClothingLibrary.default_outfit("visitant_anonim", "platja")
	var b := ClothingLibrary.default_outfit("visitant_anonim", "platja")
	assert_eq(a.get("top"), b.get("top"), "El conjunt per defecte ha de ser estable")
	assert_eq(a.get("bottom"), b.get("bottom"), "El conjunt per defecte ha de ser estable")
	assert_true(top_ids.has(StringName(a.get("top", &""))) and bottom_ids.has(StringName(a.get("bottom", &""))))
	# El mateix objecte rep tints diferents segons la zona (paleta aplicada a la roba).
	var tint_a := ClothingLibrary.zone_tint(&"camiseta_blanca", "mansion")
	var tint_b := ClothingLibrary.zone_tint(&"camiseta_blanca", "platja")
	assert_ne(tint_a.to_html(false), tint_b.to_html(false),
		"La paleta de zona ha de tenyir la roba de manera diferent")
	assert_true(tint_a.a > 0.99 and tint_b.a > 0.99, "El tint de la roba ha de ser opac")


# ============================================================================
#  Roba al cadàver: en agafar-la, desapareix del cos
# ============================================================================

func test_npc_corpse_releases_worn_clothes_and_strips_body() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null)
	if tree == null:
		return
	var npc := NPC.new()
	npc.model_id = &"vip_magnat"
	npc.display_name = "Convidat d'assaig"
	npc.top_item = &"jaqueta_marro"
	npc.bottom_item = &"texans_blaus"
	tree.root.add_child(npc)
	track(npc)
	npc.global_position = Vector3(120.0, 0.0, 120.0)
	assert_true(npc.modular_character() != null, "L'NPC ha de portar personatge modular")
	assert_true(npc.modular_character().is_wearing_top() and npc.modular_character().is_wearing_bottom())
	npc.die(false)
	var corpse := npc.corpse_loot()
	assert_true(corpse != null)
	if corpse == null:
		return
	var entries := corpse.loot_entries()
	var top_idx := -1
	var bottom_idx := -1
	for i in range(entries.size()):
		if StringName(entries[i].id) == &"jaqueta_marro":
			top_idx = i
		elif StringName(entries[i].id) == &"texans_blaus":
			bottom_idx = i
	assert_true(top_idx != -1, "La jaqueta que porta l'NPC ha de ser al cadàver")
	assert_true(bottom_idx != -1, "Els texans que porta l'NPC han de ser al cadàver")
	if top_idx == -1 or bottom_idx == -1:
		return
	# Agafar la peça de dalt: el cos es queda amb la de baix.
	var taken_top := corpse.loot_take_at(top_idx, 1)
	assert_eq(StringName(taken_top.get("id", &"")), &"jaqueta_marro", "S'ha d'agafar la jaqueta")
	assert_false(npc.modular_character().is_wearing_top(), "La jaqueta ha de desaparèixer del cadàver")
	assert_true(npc.modular_character().is_wearing_bottom(), "Els texans s'hi han de quedar")
	# Tornar-la a deixar al cadàver la torna a posar al cos.
	assert_true(corpse.loot_put(taken_top), "S'ha de poder deixar la roba al cadàver")
	assert_true(npc.modular_character().is_wearing_top(), "La jaqueta ha de tornar al cos")
	# Agafar totes dues peces deixa el cadàver en roba interior.
	var entries2 := corpse.loot_entries()
	for i in range(entries2.size()):
		if StringName(entries2[i].id) == &"jaqueta_marro" or StringName(entries2[i].id) == &"texans_blaus":
			corpse.loot_take_at(i, 1)
			break
	var entries3 := corpse.loot_entries()
	for i in range(entries3.size()):
		if StringName(entries3[i].id) == &"jaqueta_marro" or StringName(entries3[i].id) == &"texans_blaus":
			corpse.loot_take_at(i, 1)
			break
	assert_false(npc.modular_character().is_wearing_top(), "Sense roba presa, el cadàver queda en roba interior")
	assert_false(npc.modular_character().is_wearing_bottom(), "També sense pantalons")
	var nodes: Array = []
	_collect_descendants(npc.modular_character(), nodes)
	var base_body := false
	for n in nodes:
		if n is MeshInstance3D and String((n as Node).name) == "Body":
			base_body = true
	assert_true(base_body, "El cos base del cadàver ha de romandre visible")
	tree.root.remove_child(npc)
	npc.queue_free()


## Un cadàver persistent conserva la roba treta entre escenes: en reconstruir-se
## el model no torna a portar les peces que ja no són al botí (i sí les que
## s'hi hagin tornat a deixar).
func test_persistent_corpse_keeps_clothes_stripped_after_reload() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs: Node = tree.root.get_node_or_null("GameState")
	if gs == null:
		skip("No hi ha GameState disponible")
		return
	var pid := &"test_corpse_strip_persist"
	var key := "corpse_%s" % String(pid)
	var had_dead: bool = gs.dead_enemies.has(String(pid))
	var old_dead: Variant = gs.dead_enemies.get(String(pid), null)
	var had_loot: bool = gs.looted_items.has(key)
	var old_loot: Variant = gs.looted_items.get(key, null)
	gs.dead_enemies.erase(String(pid))
	gs.looted_items.erase(key)

	var npc := NPC.new()
	npc.model_id = &"vip_magnat"
	npc.display_name = "Convidat persistent"
	npc.persistent_id = pid
	npc.top_item = &"jaqueta_marro"
	npc.bottom_item = &"texans_blaus"
	npc.position = Vector3(130.0, 0.0, 130.0)
	track(npc)
	tree.root.add_child(npc)
	npc.die(false)
	var corpse := npc.corpse_loot()
	assert_true(corpse != null, "El cadàver persistent ha de tenir botí")
	if corpse == null:
		return
	var entries := corpse.loot_entries()
	for i in range(entries.size()):
		if StringName(entries[i].id) == &"jaqueta_marro":
			corpse.loot_take_at(i, 1)
			break
	assert_false(npc.modular_character().is_wearing_top(), "La jaqueta surt del cadàver")
	tree.root.remove_child(npc)
	npc.queue_free()

	var revived := NPC.new()
	revived.model_id = &"vip_magnat"
	revived.display_name = "Convidat persistent"
	revived.persistent_id = pid
	revived.top_item = &"jaqueta_marro"
	revived.bottom_item = &"texans_blaus"
	revived.spawn_as_corpse = true
	revived.position = Vector3(130.0, 0.0, 130.0)
	track(revived)
	tree.root.add_child(revived)
	assert_true(revived.is_dead(), "El cadàver s'ha de reconstruir mort")
	assert_true(revived.modular_character() != null, "Cal el personatge modular del cadàver")
	if revived.modular_character() != null:
		assert_false(revived.modular_character().is_wearing_top(),
			"La roba ja presa no ha de tornar aparèixer al model del cadàver")
		assert_true(revived.modular_character().is_wearing_bottom(),
			"La roba que queda al botí s'ha de continuar veient")
	var revived_corpse := revived.corpse_loot()
	assert_true(revived_corpse != null, "El cadàver reconstruït ha de conservar el botí")
	if revived_corpse != null:
		for entry in revived_corpse.loot_entries():
			assert_ne(StringName(entry.id), &"jaqueta_marro",
				"La jaqueta presa no pot tornar a estar al botí del cadàver")
		# Tornar a deixar la roba al cadàver la torna a mostrar al cos.
		assert_true(revived_corpse.loot_put({"id": &"jaqueta_marro", "count": 1}),
			"S'ha de poder tornar a deixar la jaqueta al cadàver")
		assert_true(revived.modular_character().is_wearing_top(),
			"La roba tornada a deixar s'ha de veure al cadàver")
	tree.root.remove_child(revived)
	revived.queue_free()

	var revived_again := NPC.new()
	revived_again.model_id = &"vip_magnat"
	revived_again.display_name = "Convidat persistent"
	revived_again.persistent_id = pid
	revived_again.top_item = &"jaqueta_marro"
	revived_again.bottom_item = &"texans_blaus"
	revived_again.spawn_as_corpse = true
	revived_again.position = Vector3(130.0, 0.0, 130.0)
	track(revived_again)
	tree.root.add_child(revived_again)
	assert_true(revived_again.modular_character().is_wearing_top(),
		"La roba deixada al cadàver s'ha de mantenir al model en recarregar")
	tree.root.remove_child(revived_again)
	revived_again.queue_free()

	gs.dead_enemies.erase(String(pid))
	gs.looted_items.erase(key)
	if had_dead:
		gs.dead_enemies[String(pid)] = old_dead
	if had_loot:
		gs.looted_items[key] = old_loot


# ============================================================================
#  Previsualització del jugador a la pantalla de personatge
# ============================================================================

func test_character_screen_preview_shows_equipped_modular_clothes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null)
	if tree == null:
		return
	var screen := CharacterScreen.new()
	tree.root.add_child(screen)
	track(screen)
	assert_true(screen._preview != null, "La pantalla de personatge ha de tenir previsualització 3D")
	if screen._preview == null:
		return
	var top := ItemDB.by_id(&"camisa_blava")
	var bottom := ItemDB.by_id(&"pantalons_feina")
	assert_true(GameState.force_add_item(top, 1))
	assert_true(GameState.force_add_item(bottom, 1))
	assert_true(GameState.equip(top))
	assert_true(GameState.equip(bottom))
	screen.open()
	var pc := screen._preview.preview_character()
	assert_true(pc != null, "La previsualització ha de contenir un ModularCharacter")
	if pc != null:
		assert_true(pc.is_wearing_top(), "La previsualització ha de mostrar la camisa equipada")
		assert_true(pc.is_wearing_bottom(), "La previsualització ha de mostrar els pantalons equipats")
		assert_eq(pc.top_item, top.id)
		assert_eq(pc.bottom_item, bottom.id)
		assert_true(pc._animation_player != null, "El personatge de la previsualització s'ha d'animar")
		# Canviar la roba equipada actualitza la previsualització en directe.
		var top2 := ItemDB.by_id(&"americana_negra")
		assert_true(GameState.force_add_item(top2, 1))
		assert_true(GameState.equip(top2))
		assert_eq(pc.top_item, top2.id, "El canvi de roba ha d'actualitzar la previsualització")
		screen.close()

# ============================================================================
#  Personatges realistes: pell, ulls, cabells, roba amb textures incrustades
# ============================================================================

func _blend_index(mesh: Mesh, shape_name: String) -> int:
	for i in range(mesh.get_blend_shape_count()):
		if String(mesh.get_blend_shape_name(i)) == shape_name:
			return i
	return -1


func _find_mesh(node: Node, wanted: String) -> MeshInstance3D:
	if node is MeshInstance3D and String((node as Node).name) == wanted:
		return node as MeshInstance3D
	for c in node.get_children():
		var r := _find_mesh(c, wanted)
		if r != null:
			return r
	return null


func test_realistic_skin_variants_and_material_overrides() -> void:
	var skin_count := CharacterMaterialLibrary.SKIN_TONES.size()
	assert_eq(skin_count, 6, "Hi ha d'haver 6 tons de pell MakeHuman per gènere")
	for gender in [&"home", &"dona"]:
		var folder := "female" if gender == &"dona" else "male"
		var prefix := "f" if gender == &"dona" else "m"
		for i in range(skin_count):
			var diffuse_path := "res://assets/models/characters/skins/%s/%s_%d.jpg" % [folder, prefix, i]
			var normal_path := "res://assets/models/characters/skins/%s/%s_%d_n.jpg" % [folder, prefix, i]
			assert_true(ResourceLoader.exists(diffuse_path), "Falta la textura de pell %s" % diffuse_path)
			assert_true(ResourceLoader.exists(normal_path), "Falta el mapa de normals %s" % normal_path)
			var mat := CharacterMaterialLibrary.skin(i, gender) as ShaderMaterial
			assert_true(mat != null, "CharacterMaterialLibrary.skin(%d, %s) ha de retornar material" % [i, gender])
			if mat != null:
				var skin_tex := mat.get_shader_parameter("albedo_tex") as Texture2D
				assert_true(skin_tex != null, "La pell %d (%s) ha de tenir textura difusa" % [i, gender])
				assert_contains(skin_tex.resource_path, diffuse_path,
					"La pell %d (%s) ha de fer servir el rostre del seu gènere" % [i, gender])
				assert_true(mat.get_shader_parameter("normal_tex") != null,
					"La pell %d (%s) ha de tenir mapa de normals actiu" % [i, gender])
				var rough := float(mat.get_shader_parameter("roughness"))
				assert_true(rough > 0.4 and rough < 0.7, "La pell ha de ser rugosa de manera natural")
	assert_ne(
		((CharacterMaterialLibrary.skin(0, &"home") as ShaderMaterial).get_shader_parameter("albedo_tex") as Texture2D).resource_path,
		((CharacterMaterialLibrary.skin(0, &"dona") as ShaderMaterial).get_shader_parameter("albedo_tex") as Texture2D).resource_path,
		"Homes i dones han de tenir textures de pell (rostres) diferents"
	)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 2, "hair_style": 0, "hair_tone": 1,
		"top": &"camiseta_blanca", "bottom": &"texans_blaus", "zone": "",
	})
	var body := _find_mesh(ch, "Body")
	assert_true(body != null, "El personatge ha de tenir el node Body")
	if body != null:
		var bmat := body.get_surface_override_material(0) as ShaderMaterial
		assert_true(bmat != null, "El cos ha de portar material de pell realista")
		if bmat != null:
			assert_contains((bmat.get_shader_parameter("albedo_tex") as Texture2D).resource_path, "skins/male/m_2.jpg",
				"El cos masculí ha d'usar la textura de pell masculina del to triat")
			assert_true(bmat.get_shader_parameter("normal_tex") != null, "El cos ha de portar el mapa de normals de pell")
	var hair := _find_mesh(ch, "HairShort")
	assert_true(hair != null, "El pentinat curt ha de ser present")
	if hair != null:
		var hmat := hair.get_surface_override_material(0) as ShaderMaterial
		assert_true(hmat != null, "El cabell ha de portar material de tint real derivat del GLB")
		if hmat != null:
			var hair_tex := hmat.get_shader_parameter("albedo_tex") as Texture2D
			if hair_tex == null:
				hair_tex = hmat.get_shader_parameter("source_tex") as Texture2D
			assert_true(hair_tex != null, "El cabell ha de conservar la textura del GLB")
			assert_true(float(hmat.get_shader_parameter("alpha_threshold")) <= 0.1,
				"El llindar de retall del cabell ha de ser baix per no fer calbes")
	var brows := _find_mesh(ch, "Eyebrows")
	if brows != null:
		var brow_mat := brows.get_surface_override_material(0) as ShaderMaterial
		if brow_mat != null:
			assert_true(brow_mat.get_shader_parameter("source_tex") != null,
				"Les celles han de conservar la textura del GLB")
			assert_true(float(brow_mat.get_shader_parameter("alpha_threshold")) >= 0.05,
				"Les celles han de retallar l'alfa")
	var top_node := ch.garment_node(ModularCharacter.SLOT_TOP)
	assert_true(top_node != null, "La peça de dalt ha d'existir")
	if top_node != null:
		var gmi := _find_mesh(top_node, "Garment")
		assert_true(gmi != null, "La peça de dalt ha de tenir la malla Garment")
		if gmi != null:
			var gmat := gmi.get_surface_override_material(0) as ShaderMaterial
			assert_true(gmat != null, "La peça de dalt ha de portar el material tintat")
			if gmat != null:
				assert_true(gmat.get_shader_parameter("albedo_tex") != null, "La roba ha de conservar la textura del teixit")
				assert_true(gmat.get_shader_parameter("normal_tex") != null, "La roba ha de conservar el mapa de normals")
				assert_true((gmat.get_shader_parameter("tint") as Color).is_equal_approx(ItemDB.by_id(&"camiseta_blanca").outfit_tint),
					"El material de la roba ha de portar el tint de l'objecte")


func test_body_coverage_shape_keys_and_underwear_visibility() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 0, "hair_style": 0, "hair_tone": 0,
		"top": &"camiseta_blanca", "bottom": &"texans_blaus", "zone": "",
	})
	var body := _find_mesh(ch, "Body")
	var top_u := _find_mesh(ch, "UnderwearTop")
	var bottom_u := _find_mesh(ch, "UnderwearBottom")
	assert_true(body != null and top_u != null and bottom_u != null, "Falten malles del cos base")
	if body == null or top_u == null or bottom_u == null:
		return
	var mesh := body.mesh
	assert_true(mesh != null, "El cos ha de tenir malla")
	if mesh == null:
		return
	var idx_hide_top := _blend_index(mesh, "Hide_top_tshirt")
	var idx_hide_jeans := _blend_index(mesh, "Hide_bottom_jeans")
	var idx_hide_shirt := _blend_index(mesh, "Hide_top_shirt")
	assert_true(idx_hide_top >= 0 and idx_hide_jeans >= 0 and idx_hide_shirt >= 0,
		"El cos ha de tenir les shape keys de cobertura Hide_*")
	assert_true(body.get_blend_shape_value(idx_hide_top) > 0.99,
		"En portar camiseta, la pell sota la camiseta ha d'estar col·lapsada")
	assert_true(body.get_blend_shape_value(idx_hide_jeans) > 0.99,
		"En portar texans, la pell sota els texans ha d'estar col·lapsada")
	assert_true(body.get_blend_shape_value(idx_hide_shirt) < 0.01,
		"Una shape key de roba no equipada no s'ha d'activar")
	assert_false(top_u.visible, "La roba interior de dalt no es veu sota la camiseta")
	assert_false(bottom_u.visible, "La roba interior de baix no es veu sota els texans")
	ch.remove_top()
	assert_true(top_u.visible, "En treure la peça de dalt ha de sortir la roba interior de dalt")
	assert_false(bottom_u.visible, "Els texans continuen tapant la roba interior de baix")
	assert_true(body.get_blend_shape_value(idx_hide_top) < 0.01,
		"En treure la camiseta s'ha de restaurar la pell del tors")
	assert_true(body.get_blend_shape_value(idx_hide_jeans) > 0.99,
		"Els texans encara han de cobrir les cames")
	ch.remove_bottom()
	assert_true(top_u.visible and bottom_u.visible,
		"En roba interior s'han de veure totes dues peces")
	assert_true(body.get_blend_shape_value(idx_hide_jeans) < 0.01,
		"En treure els texans s'ha de restaurar la pell de les cames")
	ch.set_top_item(&"camisa_blava")
	assert_true(body.get_blend_shape_value(_blend_index(mesh, "Hide_top_shirt")) > 0.99,
		"Canviar de roba ha d'activar la cobertura de la peça nova")
	assert_true(body.get_blend_shape_value(idx_hide_top) < 0.01, "L'antiga cobertura s'ha de desactivar")


func _scan_character_files(dir_path: String, out: Array) -> void:
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	for fn in d.get_files():
		out.append(dir_path + "/" + String(fn))
	for sub in d.get_directories():
		_scan_character_files(dir_path + "/" + String(sub), out)


func test_character_glbs_are_self_contained_and_compact() -> void:
	var files: Array = []
	_scan_character_files(CHARS_DIR, files)
	var arm_bytes := 0
	var glb_count := 0
	var total_bytes := 0
	for f in files:
		var path := String(f)
		if path.contains("/skins/"):
			continue
		if path.ends_with(".glb"):
			glb_count += 1
			var fh := FileAccess.open(path, FileAccess.READ)
			if fh != null:
				# Els braços en primera persona tenen un pressupost a part.
				if path.get_file().begins_with("fp_arms_"):
					arm_bytes += fh.get_length()
				else:
					total_bytes += fh.get_length()
				fh.close()
			assert_true(path.ends_with(".glb"), "Només han de quedar GLB dins characters")
		elif path.ends_with(".glb.import"):
			var txt := _text(path)
			assert_contains(txt, "gltf/embedded_image_handling=2",
				"%s ha d'incrustar les textures (Basis Universal) i no extreure-les" % path)
		else:
			assert_true(false, "Fitxer generat no desitjat dins characters: %s" % path)
	assert_true(arm_bytes < 5 * 1024 * 1024, "Els braços en primera persona han de fer menys de 5 MB")
	assert_eq(glb_count, 104, "Hi ha d'haver 2 bases, 2 braços en primera persona, 60 peces de roba i 40 d'equipament")
	# 5 MB més des que les armadures porten cantells, reblons i corretges modelats.
	assert_true(total_bytes < 120 * 1024 * 1024,
		"Els GLB de personatges han de ser compactes (<120 MB); fan %.1f MB" % (total_bytes / 1048576.0))


func test_idle_and_walk_animations_move_skeleton_and_clothes_follow() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 0, "hair_style": 0, "hair_tone": 0,
		"top": &"camiseta_blanca", "bottom": &"texans_blaus", "zone": "",
	})
	var ap := ch.animation_player()
	var skel := ch.skeleton()
	assert_true(ap != null and skel != null, "Cal AnimationPlayer i esquelet")
	if ap == null or skel == null:
		return
	assert_eq(ap.get_animation("Walk").loop_mode, Animation.LOOP_LINEAR,
		"El clip Walk ha de ser en bucle")
	assert_eq(ap.get_animation("Idle").loop_mode, Animation.LOOP_LINEAR,
		"El clip Idle ha de ser en bucle")
	var thigh := skel.find_bone("thigh_l")
	var arm := skel.find_bone("upperarm_l")
	assert_true(thigh != -1 and arm != -1, "Calen ossos de cama i braç")
	ap.play("Walk")
	ap.seek(0.10, true)
	var thigh_a := skel.get_bone_pose_rotation(thigh)
	var arm_a := skel.get_bone_pose_rotation(arm)
	ap.seek(0.40, true)
	var thigh_b := skel.get_bone_pose_rotation(thigh)
	var arm_b := skel.get_bone_pose_rotation(arm)
	assert_gt(thigh_a.angle_to(thigh_b), 0.12, "La marxa ha de balancejar les cames")
	assert_gt(arm_a.angle_to(arm_b), 0.08, "La marxa ha de balancejar els braços")
	for slot in [ModularCharacter.SLOT_TOP, ModularCharacter.SLOT_BOTTOM]:
		assert_true(_follows_body(ch, ch.garment_node(slot)),
			"La roba ha de seguir exactament la pose del cos")


## Cert si totes les malles de la peça fan servir l'esquelet del cos.
func _follows_body(ch: ModularCharacter, garment: Node) -> bool:
	if garment == null:
		return false
	var meshes := garment.find_children("*", "MeshInstance3D", true, false)
	for m in meshes:
		if (m as MeshInstance3D).get_node_or_null((m as MeshInstance3D).skeleton) != ch.skeleton():
			return false
	return not meshes.is_empty()


## La roba només pot compartir l'esquelet del cos si els ossos són els mateixos,
## en el mateix ordre i amb el mateix repòs. Si s'exporta una peça nova amb un
## esquelet diferent, ha de fallar aquí i no deformar-se al joc.
func test_garment_skeletons_match_body() -> void:
	for sex in ["male", "female"]:
		var dir := "res://assets/models/characters/garments/%s/" % sex
		var base := (load("res://assets/models/characters/base_%s.glb" % sex) as PackedScene).instantiate()
		var body := base.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		for file in ModularCharacter.GARMENT_PATHS.values():
			var garment := (load(dir + String(file)) as PackedScene).instantiate()
			var skel := garment.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
			var same := skel.get_bone_count() == body.get_bone_count()
			for i in range(body.get_bone_count() if same else 0):
				same = same and skel.get_bone_name(i) == body.get_bone_name(i) \
					and skel.get_bone_parent(i) == body.get_bone_parent(i) \
					and skel.get_bone_rest(i).is_equal_approx(body.get_bone_rest(i))
			assert_true(same, "L'esquelet de %s/%s ha de ser igual que el del cos" % [sex, file])
			garment.free()
		base.free()


func test_idle_and_walk_keep_hands_outside_body() -> void:
	# Les mans han de quedar laterals respecte del centre del cos durant tot
	# el cicle d'Idle i de Walk: si el canell s'apropa al maluc, la mà s'incrusta
	# dins de la cuixa, dels pantalons o de la jaqueta.
	const MIN_HAND_OFFSET := 0.24
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	for gender in [&"dona", &"home"]:
		var ch := ModularCharacter.new()
		tree.root.add_child(ch)
		track(ch)
		ch.setup({"gender": gender, "skin_tone": 0, "hair_style": 0, "hair_tone": 0, "zone": ""})
		var ap := ch.animation_player()
		var skel := ch.skeleton()
		assert_true(ap != null and skel != null, "Cal AnimationPlayer i esquelet")
		if ap == null or skel == null:
			continue
		var hand_l := skel.find_bone("hand_l")
		var hand_r := skel.find_bone("hand_r")
		var pelvis := skel.find_bone("pelvis")
		assert_true(hand_l != -1 and hand_r != -1 and pelvis != -1, "Calen els ossos hand_l, hand_r i pelvis")
		if hand_l == -1 or hand_r == -1 or pelvis == -1:
			continue
		for clip in ["Idle", "Walk"]:
			ap.play(clip)
			var dur: float = ap.get_animation(clip).length
			for step in range(8):
				ap.seek(dur * float(step) / 8.0, true)
				skel.force_update_all_bone_transforms()
				var cx: float = (skel.global_transform * skel.get_bone_global_pose(pelvis).origin).x
				var lx: float = (skel.global_transform * skel.get_bone_global_pose(hand_l).origin).x
				var rx: float = (skel.global_transform * skel.get_bone_global_pose(hand_r).origin).x
				assert_true(lx - cx >= MIN_HAND_OFFSET,
					"%s %s: el canell esquerre queda dins del cos (offset %.3f m)" % [gender, clip, lx - cx])
				assert_true(cx - rx >= MIN_HAND_OFFSET,
					"%s %s: el canell dret queda dins del cos (offset %.3f m)" % [gender, clip, cx - rx])


# ============================================================================
#  Aspecte per rol: dimorfisme, pentinats, barbes i roba de rol
# ============================================================================

func test_role_profiles_are_gender_coherent_and_assign_role_outfits() -> void:
	# El Doctor Garcia ha de ser un home amb bata de metge i rostre masculí.
	var doctor := CharacterStyleLibrary.profile_for("doctor_garcia", "hospital")
	assert_eq(doctor["gender"], CharacterStyleLibrary.GENDER_MALE, "El Doctor Garcia ha de ser home")
	assert_eq(doctor["top"], &"bata_metge", "El Doctor Garcia ha de portar bata de metge")
	assert_eq(ItemDB.by_id(doctor["top"]).outfit_mesh, &"top_doctor_coat")
	assert_true(doctor["hair_style"] == 0 or doctor["hair_style"] == 1 or doctor["hair_style"] == 2,
		"El Doctor Garcia ha de portar un pentinat masculí (curt/militar)")
	assert_true(doctor["beard_style"] != CharacterStyleLibrary.BEARD_NONE,
		"El Doctor Garcia ha de tenir barba per marcar el rostre masculí")

	# L'Alcalde: home, tall militar i caçadora de cuir blau fosc.
	var alcalde := CharacterStyleLibrary.profile_for("alcalde", "ajuntament")
	assert_eq(alcalde["gender"], CharacterStyleLibrary.GENDER_MALE, "L'Alcalde ha de ser home")
	assert_eq(alcalde["hair_style"], CharacterStyleLibrary.HAIR_NODE_NAMES.find("HairMilitary"),
		"L'Alcalde ha de dur el tall de cabell militar")
	assert_eq(alcalde["top"], &"jaqueta_cuir_blava", "L'Alcalde ha de dur la caçadora de cuir blava")
	var leather_def := ItemDB.by_id(alcalde["top"])
	assert_true(leather_def != null, "La caçadora de cuir blava ha d'existir a l'ItemDB")
	if leather_def != null:
		assert_eq(leather_def.outfit_mesh, &"top_leather")
		assert_eq(leather_def.outfit_finish, &"leather", "La caçadora ha de tenir acabat de cuir")
		assert_true(leather_def.outfit_tint.is_equal_approx(Color.WHITE),
			"La textura blava del cuir ja ve pintada al GLB")
	assert_eq(alcalde["bottom"], &"pantalons_negres", "L'Alcalde ha de dur pantalons negres")

	# Tots els guardaespatlles de l'Alcalde (i el sargento) van amb uniforme militar.
	for role in ["guarda_vip", "guarda_despatx", "guarda", "carlos", "guarda_ajuntament", "sargento"]:
		var guard := CharacterStyleLibrary.profile_for(role, "ajuntament")
		assert_eq(guard["gender"], CharacterStyleLibrary.GENDER_MALE, "%s ha de ser home" % role)
		assert_eq(guard["top"], &"jaqueta_militar", "%s ha de dur jaqueta militar" % role)
		assert_eq(guard["bottom"], &"pantalons_militars", "%s ha de dur pantalons militars" % role)
		assert_eq(guard["hair_style"], CharacterStyleLibrary.HAIR_NODE_NAMES.find("HairMilitary"),
			"%s ha de dur tall militar" % role)
		assert_true(guard["hair_style"] in CharacterStyleLibrary.MALE_HAIR_STYLES,
			"%s no pot dur un pentinat femení" % role)

	# Cap home no rep pentinats femenins; cap dona no rep barba.
	var female_only: Array[int] = [4, 5, 6, 7, 8]
	var male_only: Array[int] = [0, 1, 2]
	for role in ["vip_magnat", "cambrer", "cuiner", "mutant", "captaire", "obrer", "doctor_garcia", "alcalde"]:
		var p := CharacterStyleLibrary.profile_for(role, "raso", false)
		assert_true(p["hair_style"] in CharacterStyleLibrary.MALE_HAIR_STYLES,
			"El rol %s ha de tindre un pentinat de la llista masculina" % role)
		for s in female_only:
			assert_false(p["hair_style"] == s, "El rol masculí %s no pot dur el pentinat femení %d" % [role, s])
		assert_true(p["beard_style"] >= 0 and p["beard_style"] <= CharacterStyleLibrary.BEARD_NODE_NAMES.size())
	for role in ["vip_directora", "infermera", "cuiner", "mercader", "raso_veina", "maria"]:
		var p := CharacterStyleLibrary.profile_for(role, "raso", true)
		assert_eq(p["gender"], CharacterStyleLibrary.GENDER_FEMALE, "El rol %s ha de ser dona" % role)
		assert_eq(p["beard_style"], CharacterStyleLibrary.BEARD_NONE, "La dona %s no ha de tenir barba" % role)
		assert_true(p["hair_style"] in CharacterStyleLibrary.FEMALE_HAIR_STYLES,
			"La dona %s ha de dur un pentinat de la llista femenina" % role)
		for s in male_only:
			assert_false(p["hair_style"] == s, "La dona %s no pot dur el pentinat masculí %d" % [role, s])
	var player_f := CharacterStyleLibrary.player_profile(&"dona", "Prova dona")
	assert_eq(player_f["beard_style"], 0, "El personatge jugador femení no pot tenir barba")
	assert_true(player_f["hair_style"] in CharacterStyleLibrary.FEMALE_HAIR_STYLES)
	var player_m := CharacterStyleLibrary.player_profile(&"home", "Prova home")
	assert_true(player_m["hair_style"] in CharacterStyleLibrary.MALE_HAIR_STYLES)
	for s in female_only:
		assert_false(player_m["hair_style"] == s, "El jugador masculí no pot dur pentinats femenins")


func test_new_clothing_items_materials_and_inner_shirts() -> void:
	for id in [&"camiseta_estripada", &"camisa_estripada", &"abric_desgastat",
			&"jaqueta_militar", &"jaqueta_cuir_blava", &"bata_metge",
			&"texans_estripats", &"pantalons_militars"]:
		var def := ItemDB.by_id(id)
		assert_true(def != null and def.is_clothing(), "La peça nova %s ha d'existir a l'ItemDB" % id)
		if def != null:
			assert_true(ModularCharacter.GARMENT_PATHS.has(def.outfit_mesh),
				"La malla de %s ha d'estar registrada" % id)
			assert_true(def.icon != null, "La peça %s ha de tenir icona" % id)
	# Les peces de rol reservades no surten als conjunts aleatoris de vianants.
	for id in ClothingLibrary.RESTRICTED_ITEMS:
		var restricted := false
		for role in ["visitant_anonim", "obrer", "cambrer"]:
			var outfit := ClothingLibrary.default_outfit(role, "raso")
			if StringName(outfit["top"]) == id or StringName(outfit["bottom"]) == id:
				restricted = true
		assert_false(restricted, "La peça reservada %s no ha de sortir a l'atzar" % id)
	# L'acabat de cuir ha de ser més brillant que el de teixit sobre la mateixa peça.
	var leather_pack := load("res://assets/models/characters/garments/male/top_coat_worn.glb") as PackedScene
	assert_true(leather_pack != null)
	if leather_pack != null:
		var inst := leather_pack.instantiate()
		var gmi := _find_mesh(inst, "Garment")
		assert_true(gmi != null)
		if gmi != null:
			var src := gmi.mesh.surface_get_material(0)
			var cloth_mat := CharacterMaterialLibrary.tint_garment(src, Color.WHITE, &"cloth") as ShaderMaterial
			var leather_mat := CharacterMaterialLibrary.tint_garment(src, Color.WHITE, &"leather") as ShaderMaterial
			assert_true(cloth_mat != null and leather_mat != null)
			if cloth_mat != null and leather_mat != null:
				assert_true(float(leather_mat.get_shader_parameter("roughness")) < float(cloth_mat.get_shader_parameter("roughness")),
					"El cuir ha de tindre menys rugositat que el teixit")
				assert_true(float(leather_mat.get_shader_parameter("roughness")) < 0.7, "El cuir no pot quedar mat com el teixit")
		inst.free()
	# Els abrics oberts porten una samarreta interior incrustada per no ensenyar la pell.
	for key in ["top_doctor_coat", "top_coat_worn"]:
		for g in ["male", "female"]:
			var path := "res://assets/models/characters/garments/%s/%s.glb" % [g, key]
			var ps := load(path) as PackedScene
			assert_true(ps != null, "Falta l'abric %s" % path)
			if ps == null:
				continue
			var inst := ps.instantiate()
			var inner := _find_mesh(inst, "InnerShirt")
			assert_true(inner != null, "%s ha de tindre samarreta interior" % path)
			if inner != null and inner.mesh != null:
				var imat := inner.mesh.surface_get_material(0) as BaseMaterial3D
				assert_true(imat != null and imat.albedo_texture != null and imat.normal_texture != null,
					"La samarreta interior de %s ha de tindre textura i normals" % path)
			inst.free()
	# Una peça a tot color (tint blanc) no rep el tint de la zona.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 1, "hair_style": 0, "beard_style": 2,
		"top": &"bata_metge", "bottom": &"pantalons_grisos", "zone": "hospital",
	})
	var coat := ch.garment_node(ModularCharacter.SLOT_TOP)
	assert_true(coat != null)
	if coat != null:
		var cmesh := _find_mesh(coat, "Garment")
		assert_true(cmesh != null)
		if cmesh != null:
			var cmat := cmesh.get_surface_override_material(0) as ShaderMaterial
			assert_true(cmat != null and (cmat.get_shader_parameter("tint") as Color).is_equal_approx(Color.WHITE),
				"La bata blanca a tot color no ha de rebre el tint de la zona")


func test_beards_and_military_hair_visibility() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var ch := ModularCharacter.new()
	tree.root.add_child(ch)
	track(ch)
	ch.setup({
		"gender": &"home", "skin_tone": 1, "hair_style": 2, "hair_tone": 1,
		"beard_style": 1, "top": &"jaqueta_militar", "bottom": &"pantalons_militars", "zone": "",
	})
	var mil := _find_mesh(ch, "HairMilitary")
	var short_a := _find_mesh(ch, "HairShort")
	var scruffy := _find_mesh(ch, "BeardScruffy")
	var full := _find_mesh(ch, "BeardFull")
	assert_true(mil != null and short_a != null, "La base masculina ha de tindre tots els pentinats")
	assert_true(scruffy != null and full != null, "La base masculina ha de tindre les dues barbes")
	if mil != null and short_a != null:
		assert_true(mil.visible, "El pentinat militar triat s'ha de veure")
		assert_false(short_a.visible, "Els altres pentinats no s'han de veure")
		assert_eq(mil.get_surface_override_material(0) != null, true)
	if scruffy != null and full != null:
		assert_true(scruffy.visible, "La barba curta triada s'ha de veure")
		assert_false(full.visible, "La barba plena no s'ha de veure si es porta la curta")
	# La dona no pot ensenyar barba encara que s'hi demani.
	var ch2 := ModularCharacter.new()
	tree.root.add_child(ch2)
	track(ch2)
	ch2.setup({
		"gender": &"dona", "skin_tone": 0, "hair_style": 5, "hair_tone": 1,
		"beard_style": 2, "top": &"camisa_blava", "bottom": &"texans_blaus", "zone": "",
	})
	assert_eq(_find_mesh(ch2, "BeardScruffy"), null, "La base femenina no ha de tindre barba")
	assert_eq(_find_mesh(ch2, "BeardFull"), null, "La base femenina no ha de tindre barba plena")
	var bob := _find_mesh(ch2, "HairBob")
	assert_true(bob != null and bob.visible, "El pentinat bob triat s'ha de veure")
	var body := _find_mesh(ch2, "Body")
	if body != null:
		var bmat := body.get_surface_override_material(0) as ShaderMaterial
		if bmat != null:
			assert_contains((bmat.get_shader_parameter("albedo_tex") as Texture2D).resource_path, "skins/female/f_0.jpg",
				"La dona ha de fer servir la pell femenina")
