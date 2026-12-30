extends McpTestSuite
## Proves de la quarta passada de roba dels personatges modulars:
##   - 7 malles noves (4 de dalt i 3 de baix) amb GLB per als dos gèneres,
##     esquelet compartit, textura difusa i mapa de normals incrustats;
##   - 11 objectes nous al catàleg `ClothingLibrary` amb protecció coherent
##     amb el sistema d'armadures, tints i conjunts de rol;
##   - acabats de teixit i cuir amb rim/sheen i normals més marcades;
##   - textures de teixit amb trama, camuflatge fi, bata i abric renovats;
##   - estrips amb subdivisió local i vores suavitzades, i vestit retallat
##     en capes perquè es pugui combinar amb qualsevol pantaló.

const CHARS_DIR := "res://assets/models/characters"
const TEX_DIR := "res://assets/models/characters_source/opt_textures"
const BUILD_SCRIPT := "res://assets/models/characters_source/build_characters.py"
const TEX_SCRIPT := "res://assets/models/characters_source/prepare_makehuman_textures.py"

const NEW_GARMENTS := {
	&"top_sweater": "top_sweater.glb",
	&"top_boho": "top_boho.glb",
	&"top_suit": "top_suit.glb",
	&"top_fisherman": "top_fisherman.glb",
	&"bottom_trousers_alt": "bottom_trousers_alt.glb",
	&"bottom_jeans_alt": "bottom_jeans_alt.glb",
	&"bottom_shorts_jeans": "bottom_shorts_jeans.glb",
}

const NEW_ITEMS := [
	&"jaqueta_vestir", &"jersei_llana", &"jersei_pescador", &"brusa_cordons",
	&"jersei_brut", &"camisa_rustica", &"pantalons_foscos", &"pantalons_bruts",
	&"texans_clàssics", &"texans_gastats", &"pantalons_curts_texans",
]

const NEW_TEXTURE_KEYS := [
	"top_sweater_male", "top_sweater_female", "top_boho_male", "top_boho_female",
	"top_suit_male", "top_suit_female", "top_fisherman",
	"bottom_trousers_alt_male", "bottom_trousers_alt_female",
	"bottom_jeans_alt_male", "bottom_jeans_alt_female", "bottom_shorts_jeans",
]


func suite_name() -> String:
	return "character_clothing"


func setup() -> void:
	GameState.start_new_character("Prova Roba", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.modal_open = false


func teardown() -> void:
	GameState.modal_open = false


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _collect(node: Node, out: Array) -> void:
	out.append(node)
	for c in node.get_children():
		_collect(c, out)


func _find_mesh(node: Node, wanted: String) -> MeshInstance3D:
	if node is MeshInstance3D and String((node as Node).name) == wanted:
		return node as MeshInstance3D
	for c in node.get_children():
		var r := _find_mesh(c, wanted)
		if r != null:
			return r
	return null


func _find_skel(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for c in node.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null


func _blend_index(mesh: Mesh, shape_name: String) -> int:
	for i in range(mesh.get_blend_shape_count()):
		if String(mesh.get_blend_shape_name(i)) == shape_name:
			return i
	return -1


# ============================================================================
#  Malles noves
# ============================================================================

func test_new_garment_glbs_exist_with_skeleton_textures_and_normals() -> void:
	for mesh_key in NEW_GARMENTS.keys():
		assert_true(ModularCharacter.GARMENT_PATHS.has(mesh_key),
			"ModularCharacter ha de registrar la malla nova %s" % mesh_key)
		assert_eq(String(ModularCharacter.GARMENT_PATHS.get(mesh_key, "")),
			String(NEW_GARMENTS[mesh_key]), "El fitxer de %s ha de coincidir amb el catàleg" % mesh_key)
		for g in ["male", "female"]:
			var path := "%s/garments/%s/%s" % [CHARS_DIR, g, String(NEW_GARMENTS[mesh_key])]
			assert_true(ResourceLoader.exists(path), "Falta la peça nova %s" % path)
			var ps := load(path) as PackedScene
			assert_true(ps != null, "%s ha de carregar com a escena" % path)
			if ps == null:
				continue
			var inst := ps.instantiate()
			var skel := _find_skel(inst)
			assert_true(skel != null, "%s ha de portar esquelet" % path)
			if skel != null:
				assert_gt(skel.get_bone_count(), 45, "%s ha de compartir l'esquelet del cos" % path)
			var garment := _find_mesh(inst, "Garment")
			assert_true(garment != null, "%s ha de contenir la malla Garment" % path)
			if garment != null and garment.mesh != null:
				assert_true(garment.skin != null, "%s s'ha de deformar amb l'esquelet" % path)
				var mat := garment.mesh.surface_get_material(0) as BaseMaterial3D
				assert_true(mat != null, "%s ha de tenir material PBR del GLB" % path)
				if mat != null:
					assert_true(mat.albedo_texture != null,
						"%s ha de portar la difusa incrustada" % path)
					assert_true(mat.normal_texture != null,
						"%s ha de portar el mapa de normals incrustat" % path)
			inst.free()


# ============================================================================
#  Catàleg, rols i protecció
# ============================================================================

func test_new_items_are_valid_and_respect_armor_rules() -> void:
	for id in NEW_ITEMS:
		var def := ItemDB.by_id(id)
		assert_true(def != null and def.is_clothing(), "La peça nova %s ha d'existir a l'ItemDB" % id)
		if def == null:
			continue
		assert_true(def.equip_slot == GameState.SLOT_TOP or def.equip_slot == GameState.SLOT_BOTTOM,
			"%s ha d'anar a una ranura de roba" % id)
		assert_true(ModularCharacter.GARMENT_PATHS.has(def.outfit_mesh),
			"La malla de %s ha d'estar registrada" % id)
		assert_true(def.icon != null, "%s ha de tenir icona" % id)
		assert_true(def.has_protection(), "%s ha de protegir contra algun tipus de mal" % id)
		var plom := Armor.effective_percent(def, Attribute.PLOM)
		var rovell := Armor.effective_percent(def, Attribute.ROVELL)
		assert_true(rovell > plom, "%s: el Rovell (%d%%) ha de superar el Plom (%d%%)" % [id, rovell, plom])
		for dtype in Attribute.DAMAGE_TYPES:
			var pct := Armor.effective_percent(def, dtype)
			assert_true(pct >= 0 and pct <= 5,
				"%s: la peça d'inici ha d'estar entre 0%% i 5%% de %s" % [id, Attribute.display_name(dtype)])
	# L'americana i la jaqueta de vestir fan servir la jaqueta del vestit retallat.
	assert_eq(ItemDB.by_id(&"americana_negra").outfit_mesh, &"top_suit")
	assert_eq(ItemDB.by_id(&"jaqueta_vestir").outfit_mesh, &"top_suit")
	assert_eq(ItemDB.by_id(&"jersei_llana").outfit_mesh, &"top_sweater")
	assert_eq(ItemDB.by_id(&"jersei_brut").outfit_mesh, &"top_sweater")
	assert_eq(ItemDB.by_id(&"camisa_rustica").outfit_mesh, &"top_boho")
	assert_eq(ItemDB.by_id(&"pantalons_foscos").outfit_mesh, &"bottom_trousers_alt")
	assert_eq(ItemDB.by_id(&"texans_clàssics").outfit_mesh, &"bottom_jeans_alt")
	assert_eq(ItemDB.by_id(&"pantalons_curts_texans").outfit_mesh, &"bottom_shorts_jeans")


func test_role_outfits_and_post_apocalyptic_pool_include_new_clothes() -> void:
	var director := ClothingLibrary.default_outfit("vip_directora", "mansion")
	assert_eq(StringName(director["top"]), &"jaqueta_vestir")
	assert_eq(StringName(director["bottom"]), &"pantalons_foscos")
	var empresari := ClothingLibrary.default_outfit("empresari", "ajuntament")
	assert_eq(StringName(empresari["top"]), &"jaqueta_vestir")
	var quimic := ClothingLibrary.default_outfit("vandalo_quimic", "camp_vandals")
	assert_eq(StringName(quimic["top"]), &"camisa_rustica")
	assert_eq(StringName(quimic["bottom"]), &"texans_gastats")
	# La pool post-apocalíptica inclou les peces gastades noves i cap de restringida.
	for id in [&"jersei_brut", &"camisa_rustica"]:
		assert_true(ClothingLibrary.POST_APOCALYPTIC_TOPS.has(id),
			"%s ha de sortir a la pool post-apocalíptica" % id)
	for id in [&"pantalons_bruts", &"texans_gastats"]:
		assert_true(ClothingLibrary.POST_APOCALYPTIC_BOTTOMS.has(id),
			"%s ha de sortir a la pool post-apocalíptica" % id)
	assert_false(ClothingLibrary.POST_APOCALYPTIC_BOTTOMS.has(&"pantalons_curts_texans"),
		"Els pantalons curts texans no han de sortir a l'atzar amb túniques llargues")
	for id in ClothingLibrary.POST_APOCALYPTIC_TOPS + ClothingLibrary.POST_APOCALYPTIC_BOTTOMS:
		assert_true(ClothingLibrary.is_clothing(id), "La peça %s de la pool ha d'existir" % id)
		assert_false(ClothingLibrary.RESTRICTED_ITEMS.has(id),
			"%s no pot ser restringida a la pool genèrica" % id)
	# Tots els conjunts de rol continuen sent vàlids.
	for role in ClothingLibrary.ROLE_OUTFITS.keys():
		var outfit := ClothingLibrary.default_outfit(String(role), "raso")
		assert_true(ClothingLibrary.is_clothing(StringName(outfit["top"])),
			"El rol %s ha de tenir una peça de dalt vàlida" % role)
		assert_true(ClothingLibrary.is_clothing(StringName(outfit["bottom"])),
			"El rol %s ha de tenir una peça de baix vàlida" % role)


func test_modular_character_wears_new_clothes_with_coverage_for_both_genders() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(tree != null)
	if tree == null:
		return
	for entry in [
		[&"home", &"jaqueta_vestir", &"pantalons_foscos", "top_suit", "bottom_trousers_alt"],
		[&"dona", &"brusa_cordons", &"texans_clàssics", "top_boho", "bottom_jeans_alt"],
	]:
		var gender: StringName = entry[0]
		var top_id: StringName = entry[1]
		var bottom_id: StringName = entry[2]
		var top_key: String = entry[3]
		var bottom_key: String = entry[4]
		var ch := ModularCharacter.new()
		tree.root.add_child(ch)
		track(ch)
		ch.setup({
			"gender": gender, "skin_tone": 0, "hair_style": 0, "hair_tone": 1,
			"top": top_id, "bottom": bottom_id, "zone": "raso",
		})
		assert_true(ch.is_wearing_top() and ch.is_wearing_bottom(),
			"%s ha de portar el conjunt nou" % gender)
		var body := _find_mesh(ch, "Body")
		assert_true(body != null and body.mesh != null)
		if body != null and body.mesh != null:
			var idx_top := _blend_index(body.mesh, "Hide_" + top_key)
			var idx_bottom := _blend_index(body.mesh, "Hide_" + bottom_key)
			assert_true(idx_top >= 0 and idx_bottom >= 0,
				"El cos ha de tenir les shape keys Hide_%s i Hide_%s" % [top_key, bottom_key])
			if idx_top >= 0:
				assert_true(body.get_blend_shape_value(idx_top) > 0.99,
					"La cobertura Hide_%s s'ha d'activar" % top_key)
			if idx_bottom >= 0:
				assert_true(body.get_blend_shape_value(idx_bottom) > 0.99,
					"La cobertura Hide_%s s'ha d'activar" % bottom_key)
		var garment := _find_mesh(ch.garment_node(ModularCharacter.SLOT_TOP), "Garment")
		assert_true(garment != null)
		if garment != null:
			var mat := garment.get_surface_override_material(0) as ShaderMaterial
			assert_true(mat != null, "La roba nova ha de portar material tintat")
			if mat != null:
				assert_true(mat.get_shader_parameter("albedo_tex") != null and mat.get_shader_parameter("normal_tex") != null,
					"La roba nova ha de conservar textura i normals")
				assert_true(mat.get_shader_parameter("weave_tex") != null
					and float(mat.get_shader_parameter("weave_scale")) > 1.0,
					"El teixit fi ha d'anar repetit a mida real")
		# Canviar a una altra peça nova actualitza la cobertura i la malla.
		ch.set_top_item(&"jersei_brut")
		ch.set_bottom_item(&"texans_gastats")
		assert_eq(ch.top_item, &"jersei_brut")
		assert_eq(ch.bottom_item, &"texans_gastats")
		if body != null and body.mesh != null:
			var idx_sw := _blend_index(body.mesh, "Hide_top_sweater")
			var idx_je := _blend_index(body.mesh, "Hide_bottom_jeans_alt")
			assert_true(idx_sw >= 0 and idx_je >= 0)
			if idx_sw >= 0:
				assert_true(body.get_blend_shape_value(idx_sw) > 0.99)
			if idx_je >= 0:
				assert_true(body.get_blend_shape_value(idx_je) > 0.99)
		ch.queue_free()


# ============================================================================
#  Materials i textures
# ============================================================================

func test_cloth_and_leather_materials_have_richer_finish() -> void:
	var pack := load("%s/garments/male/top_leather.glb" % CHARS_DIR) as PackedScene
	assert_true(pack != null)
	if pack == null:
		return
	var inst := pack.instantiate()
	var gmi := _find_mesh(inst, "Garment")
	assert_true(gmi != null)
	if gmi != null:
		var src := gmi.mesh.surface_get_material(0)
		var cloth_mat := CharacterMaterialLibrary.tint_garment(src, Color.WHITE, &"cloth") as ShaderMaterial
		var leather_mat := CharacterMaterialLibrary.tint_garment(src, Color.WHITE, &"leather") as ShaderMaterial
		assert_true(cloth_mat != null and leather_mat != null)
		if cloth_mat != null and leather_mat != null:
			assert_true(float(cloth_mat.get_shader_parameter("sheen")) > 0.0,
				"El teixit ha de tenir una mica de borrissol a la vora")
			assert_true(cloth_mat.get_shader_parameter("weave_tex") != leather_mat.get_shader_parameter("weave_tex"),
				"Teixit i cuir han de tenir un relleu fi diferent")
			assert_true(float(leather_mat.get_shader_parameter("coat")) > 0.0,
				"El cuir ha de portar una capa de clearcoat")
			assert_true(float(leather_mat.get_shader_parameter("roughness")) < 0.7
				and float(cloth_mat.get_shader_parameter("roughness")) > 0.7)
			assert_true((cloth_mat.get_shader_parameter("tint") as Color).is_equal_approx(Color.WHITE))
	inst.free()


func test_new_and_improved_textures_exist() -> void:
	for key in NEW_TEXTURE_KEYS:
		for suffix in ["_diff.jpg", "_norm.jpg"]:
			var path := "%s/%s%s" % [TEX_DIR, key, suffix]
			assert_true(FileAccess.file_exists(path), "Falta la textura nova %s" % path)
	for key in ["top_militar", "bottom_militar", "top_leather", "top_doctor_coat", "top_coat_worn",
			"top_shirt", "bottom_jeans", "top_coat_worn_inner"]:
		for suffix in ["_diff.jpg", "_norm.jpg"]:
			var path := "%s/%s%s" % [TEX_DIR, key, suffix]
			assert_true(FileAccess.file_exists(path), "Falta la textura renovada %s" % path)
	var tex_src := _text(TEX_SCRIPT)
	for marker in ["weave_field", "add_weave_normal", "camo_layers", "make_doctor_coat", "make_worn_coat"]:
		assert_contains(tex_src, marker, "El generador de textures ha de contenir %s" % marker)
	var build_src := _text(BUILD_SCRIPT)
	for marker in ["_subdivide_faces", "_smooth_boundary_loops", "preserve_layers", "cut_lower", "decimate_mesh"]:
		assert_contains(build_src, marker, "El generador de roba ha de contenir %s" % marker)
