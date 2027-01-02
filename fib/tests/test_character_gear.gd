@tool
extends McpTestSuite
## Equipament que es veu a sobre (armadures, cascos, màscares), roba nova,
## complexions i varietat dels NPCs.

const NEW_GARMENTS: Array[StringName] = [
	&"top_tank", &"top_vest", &"top_hoodie", &"top_trench", &"bottom_skirt", &"bottom_overalls", &"bottom_tucked",
]
const MAX_GEAR_TRIANGLES := 20000
const MAX_JACKET_TRIANGLES := 24000
const PEOPLE := 80
## Gruix màxim del cabell sota un barret, al cim del cap (metres).
const HAIR_UNDER_HAT := 0.006


func suite_name() -> String:
	return "character_gear"


func setup() -> void:
	GameState.start_new_character("Prova Equip", GameState.GENDER_MALE, {})
	GameState.inventory.max_weight = 200.0


func _character(opts: Dictionary) -> ModularCharacter:
	var who := ModularCharacter.new()
	track(who)
	who.setup(opts)
	return who


func _triangles(node: Node) -> int:
	var total := 0
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		for i in range(mi.mesh.get_surface_count()):
			total += (mi.mesh as ArrayMesh).surface_get_array_index_len(i) / 3
	return total


func test_every_gear_item_is_complete_and_balanced() -> void:
	for id: StringName in GearLibrary.ITEMS:
		var def := ItemDB.by_id(id)
		assert_true(def != null and def.effective_slot() in GearLibrary.SLOTS, "%s ha de tenir ranura" % id)
		assert_true(def.icon != null, "%s necessita icona (tools/render_item_icons.gd)" % id)
		assert_true(def.has_protection(), "%s ha de protegir d'alguna cosa" % id)
		for dtype in Attribute.DAMAGE_TYPES:
			assert_true(Armor.effective_percent(def, dtype) <= 15, "%s protegeix massa" % id)


func test_gear_models_exist_for_both_bodies_within_budget() -> void:
	for id: StringName in GearLibrary.ITEMS:
		for gender in [&"home", &"dona"]:
			var node := CharacterGear.instance_for(id, gender)
			assert_true(node != null, "%s: falta el model de %s" % [id, gender])
			if node == null:
				continue
			track(node)
			assert_true(_triangles(node) <= MAX_GEAR_TRIANGLES, "%s té massa triangles" % id)
			for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
				assert_true(mi.skin != null, "%s ha de seguir l'esquelet" % id)
				assert_true(mi.get_surface_override_material(0) is ShaderMaterial, "%s sense material" % id)


func test_new_garments_exist_for_both_bodies() -> void:
	for key in NEW_GARMENTS:
		for folder in ["male", "female"]:
			var path := "%s/%s/%s" % ["res://assets/models/characters/garments", folder, ModularCharacter.GARMENT_PATHS[key]]
			assert_true(ResourceLoader.exists(path), "Falta %s" % path)
			var node := (load(path) as PackedScene).instantiate()
			track(node)
			assert_true(node.find_child("Garment*", true, false) is MeshInstance3D, "%s: sense malla Garment" % path)
			assert_true(_triangles(node) <= MAX_GEAR_TRIANGLES, "%s té massa triangles" % path)
	for id in ClothingLibrary.item_ids():
		assert_true(ItemDB.by_id(id).icon != null, "%s necessita icona" % id)


## Sense la distància a la vora (UV2) no hi ha costures, cantells gastats ni
## rovell als junts, i les peces tornen a semblar de plastilina.
func test_armor_plates_know_where_their_edges_are() -> void:
	for id: StringName in GearLibrary.ITEMS:
		if GearLibrary.ITEMS[id]["slot"] != GearLibrary.SLOT_ARMOR:
			continue
		for gender in [&"home", &"dona"]:
			var node := CharacterGear.instance_for(id, gender)
			track(node)
			for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
				assert_true(_reaches_edge(mi.mesh), "%s (%s): cap vèrtex no sap on és la vora" % [id, gender])


func _reaches_edge(mesh: Mesh) -> bool:
	for i in range(mesh.get_surface_count()):
		var edge = mesh.surface_get_arrays(i)[Mesh.ARRAY_TEX_UV2]
		if edge != null:
			for uv: Vector2 in edge:
				if maxf(uv.x, uv.y) > 0.95:
					return true
	return false


func test_hard_materials_have_their_own_fine_relief() -> void:
	for fabric: String in CharacterFabrics.TABLE:
		var spec: Dictionary = CharacterFabrics.TABLE[fabric]
		if spec.get("soft", false):
			continue
		var mat := CharacterFabrics.material(fabric)
		assert_true(mat.get_shader_parameter("detail_tex") is Texture2D, "%s: falta el relleu fi" % fabric)
		if spec.has("detail"):
			assert_true(CharacterFabrics.DETAIL_METERS.has(spec["detail"]), "%s: família desconeguda" % fabric)
			assert_gt(float(mat.get_shader_parameter("detail_strength")), 0.0, "%s quedaria llis" % fabric)


## La caçadora de l'Alcalde és cuir d'equipament, no una textura pintada.
func test_the_leather_jacket_is_real_leather_for_both_bodies() -> void:
	for folder in ["male", "female"]:
		var path := "res://assets/models/characters/garments/%s/%s" % [folder, ModularCharacter.GARMENT_PATHS[&"top_leather"]]
		var node := (load(path) as PackedScene).instantiate()
		track(node)
		var mesh := (node.find_child("Garment*", true, false) as MeshInstance3D).mesh
		assert_true(_triangles(node) <= MAX_JACKET_TRIANGLES, "%s té massa triangles" % path)
		assert_true(_reaches_edge(mesh), "%s: sense costures" % path)
		for i in range(mesh.get_surface_count()):
			assert_true(CharacterFabrics.is_fabric(mesh.surface_get_material(i)), "%s: material %d sense teixit" % [path, i])


func test_gear_can_be_put_on_and_taken_off() -> void:
	var who := _character({"gender": &"home", "armor": &"armilla_antibales", "head": &"casc_militar"})
	assert_eq(who.gear.size(), 2)
	assert_true(who.find_child("Gear_armor", false, false) != null)
	who.set_gear_item(&"head", &"")
	assert_false(who.gear.has(&"head"))
	who.set_gear_item(&"armor", &"cuirassa_cuir")
	assert_eq(who.gear[&"armor"], &"cuirassa_cuir")
	who.setup({"gender": &"home"})
	assert_true(who.gear.is_empty(), "Tornar a muntar el personatge no conserva l'equipament vell")


func test_a_relic_without_model_stays_invisible() -> void:
	var who := _character({"gender": &"home", "armor": &"sant_crist_del_raso"})
	assert_true(who.gear.is_empty())


func test_masks_hide_the_beard_and_hats_press_the_hair() -> void:
	var who := _character({"gender": &"home", "hair_style": 1, "beard_style": CharacterStyleLibrary.BEARD_FULL})
	var beard := who.find_child("BeardFull", true, false) as MeshInstance3D
	var hair := who.find_child("HairShortAlt", true, false) as MeshInstance3D
	assert_true(beard.visible)
	who.set_gear_item(&"face", &"mascara_gas")
	assert_false(beard.visible, "La barba travessaria la màscara")
	who.set_gear_item(&"head", &"gorra_llana")
	var low := hair.find_blend_shape_by_name(CharacterGear.HAT_LOW)
	var high := hair.find_blend_shape_by_name(CharacterGear.HAT_HIGH)
	assert_eq(hair.get_blend_shape_value(low), 1.0, "La gorra de llana arriba al clatell")
	who.set_gear_item(&"head", &"barret_palla")
	assert_eq(hair.get_blend_shape_value(low), 0.0)
	assert_eq(hair.get_blend_shape_value(high), 1.0)
	who.set_gear_item(&"face", &"")
	who.set_gear_item(&"head", &"")
	assert_true(beard.visible, "En treure's la màscara la barba torna")
	assert_eq(hair.get_blend_shape_value(high), 0.0, "Sense barret el cabell recupera el volum")


## El cabell de damunt de la vora ha de cabre dins la copa, sense tallar-lo.
func test_every_hair_style_fits_under_every_hat() -> void:
	for path in ["res://assets/models/characters/base_male.glb", "res://assets/models/characters/base_female.glb"]:
		var root := (load(path) as PackedScene).instantiate()
		track(root)
		var body: PackedVector3Array = (root.find_child("Body", true, false) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var top := 0.0
		for v in body:
			top = maxf(top, v.y)
		var styles := 0
		for hair_name in CharacterStyleLibrary.HAIR_NODE_NAMES:
			var hair := root.find_child(hair_name, true, false) as MeshInstance3D
			if hair == null:
				continue
			styles += 1
			for key in [CharacterGear.HAT_HIGH, CharacterGear.HAT_LOW]:
				var shape := hair.find_blend_shape_by_name(key)
				assert_true(shape >= 0, "%s no s'adapta als barrets (hair/under_hat.py)" % hair_name)
				if shape < 0:
					continue
				var worn: PackedVector3Array = hair.mesh.surface_get_blend_shape_arrays(0)[shape][Mesh.ARRAY_VERTEX]
				if (hair.mesh as ArrayMesh).blend_shape_mode == Mesh.BLEND_SHAPE_MODE_RELATIVE:
					var rest: PackedVector3Array = hair.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
					for i in range(worn.size()):
						worn[i] += rest[i]
				var highest := 0.0
				for v in worn:
					highest = maxf(highest, v.y)
				assert_true(highest < top + HAIR_UNDER_HAT, "%s (%s): surt %.1f mm per sobre del cap" % [hair_name, key, (highest - top) * 1000.0])
		assert_gt(styles, 10)


func test_player_equips_head_face_and_armor_together() -> void:
	for id: StringName in [&"casc_militar", &"mascara_gas", &"armilla_antibales"]:
		var def := ItemDB.by_id(id)
		GameState.inventory.force_add_item(def, 1)
		assert_true(GameState.equip(def), "S'ha de poder equipar %s" % id)
	assert_eq(GameState.equipped_id(GameState.SLOT_HEAD), &"casc_militar")
	assert_eq(GameState.equipped_id(GameState.SLOT_FACE), &"mascara_gas")
	assert_eq(GameState.armor_protection_percent(Attribute.PLOM), 20, "14 + 6 + 0")
	GameState.start_new_character("Un altre", GameState.GENDER_MALE, {})
	assert_true(GameState.equipped_id(GameState.SLOT_HEAD).is_empty(), "Un personatge nou comença sense casc")


func test_build_changes_width_but_not_the_shared_skin() -> void:
	var normal := _character({"gender": &"home", "build": 0})
	var broad := _character({"gender": &"home", "build": 3})
	var twin := _character({"gender": &"home", "build": 3})
	var a := (normal.find_child("Body", true, false) as MeshInstance3D).skin
	var b := (broad.find_child("Body", true, false) as MeshInstance3D).skin
	assert_true(a != b, "La complexió ha de canviar l'enllaç de la pell")
	assert_eq(b, (twin.find_child("Body", true, false) as MeshInstance3D).skin, "Dues persones iguals comparteixen recurs")


func test_appearance_keeps_traits_and_build_when_saved() -> void:
	GameState.start_new_character("Trets", GameState.GENDER_FEMALE, {}, &"", &"", {"face_traits": 5, "build": 2, "hair_style": 28})
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_data()))
	GameState.start_new_character("Buit", GameState.GENDER_MALE, {})
	assert_true(GameState.restore_from_save_data(data))
	assert_eq(GameState.character_face_traits, 5)
	assert_eq(GameState.character_build, 2)
	assert_eq(GameState.character_hair_style, 28)


func test_old_saves_get_a_neutral_face() -> void:
	var clean := CharacterStyleLibrary.sanitize_appearance({"skin_tone": 1, "face_shape": 2}, &"home")
	assert_eq(clean["face_traits"], 0)
	assert_eq(clean["build"], CharacterBuild.NORMAL)


func test_townspeople_are_varied_and_stable() -> void:
	var hair := {}
	var beards := {}
	var builds := {}
	var traits := {}
	var tops := {}
	var hats := 0
	for i in PEOPLE:
		var p := CharacterStyleLibrary.habitant_profile(i)
		assert_eq(str(p), str(CharacterStyleLibrary.habitant_profile(i)), "La mateixa persona surt sempre igual")
		hair[p["hair_style"]] = true
		beards[p["beard_style"]] = true
		builds[p["build"]] = true
		traits[p["face_traits"]] = true
		tops[p["top"]] = true
		hats += int(not StringName(p["head"]).is_empty())
		assert_true(StringName(p["armor"]).is_empty(), "Un veí del carrer no va amb armadura")
	assert_true(hair.size() >= 20, "Només %d pentinats entre %d persones" % [hair.size(), PEOPLE])
	assert_true(beards.size() >= 5, "Només %d barbes" % beards.size())
	assert_eq(builds.size(), CharacterBuild.NAMES.size())
	assert_eq(traits.size(), PEOPLE, "No hi ha d'haver dues cares iguals")
	assert_true(tops.size() >= 9)
	assert_true(hats > PEOPLE / 6 and hats < PEOPLE / 2, "%d barrets" % hats)


func test_people_who_share_a_role_do_not_share_a_face() -> void:
	var faces := {}
	for i in 12:
		var p := CharacterVariety.personalise(CharacterStyleLibrary.profile_for("guarda"), "guarda", i * 31)
		faces["%d|%d|%d" % [p["face_shape"], p["skin_tone"], p["face_traits"]]] = true
		assert_eq(p["top"], &"jaqueta_militar", "L'uniforme no canvia")
		assert_eq(p["armor"], &"armilla_antibales")
	assert_eq(faces.size(), 12)


func test_roles_only_use_known_gear() -> void:
	for role: String in CharacterVariety.ROLES:
		for key: String in CharacterVariety.GEAR_KEYS:
			var value: Variant = CharacterVariety.ROLES[role].get(key, &"")
			for id: StringName in (value if value is Array else [value]):
				assert_true(id.is_empty() or GearLibrary.ITEMS.get(id, {}).get("slot") == StringName(key), "%s: %s" % [role, id])


func test_worn_armor_protects_an_npc() -> void:
	var npc := NPC.new()
	track(npc)
	var before := npc.armor_protection_percent(Attribute.PLOM)
	npc.gear_items = {&"armor": &"armilla_antibales"}
	assert_eq(npc.armor_protection_percent(Attribute.PLOM), before + 14)
