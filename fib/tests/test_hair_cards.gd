@tool
extends McpTestSuite
## Pentinats de targetes generats per `characters_source/hair/build_hair.py`:
## pressupost, dades per vèrtex, esquelet i que res no quedi lluny del cap.

const BASES := {
	"res://assets/models/characters/base_female.glb": CharacterStyleLibrary.FEMALE_HAIR_STYLES,
	"res://assets/models/characters/base_male.glb": CharacterStyleLibrary.MALE_HAIR_STYLES,
}
const MAX_TRIANGLES := 26000
const MIN_TRIANGLES := 3000
## Marge al voltant del cap i les espatlles on pot arribar el cabell (m).
const REACH := 0.75
## Un bigoti sol en té prou amb pocs pèls.
const MIN_BEARD_TRIANGLES := 700


func suite_name() -> String:
	return "hair_cards"


func _hairs(path: String) -> Array[MeshInstance3D]:
	var root: Node = (load(path) as PackedScene).instantiate()
	track(root)
	var out: Array[MeshInstance3D] = []
	for node in root.find_children("Hair*", "MeshInstance3D", true, false):
		out.append(node as MeshInstance3D)
	return out


func test_every_style_exists_within_budget() -> void:
	for path in BASES:
		var hairs := _hairs(path)
		assert_eq(hairs.size(), (BASES[path] as Array).size(), "%s: falten pentinats" % path)
		for hair in hairs:
			var tris: int = (hair.mesh as ArrayMesh).surface_get_array_index_len(0) / 3
			assert_true(tris >= MIN_TRIANGLES and tris <= MAX_TRIANGLES,
				"%s té %d triangles" % [hair.name, tris])
			assert_true(hair.skin != null, "%s ha d'anar lligat a l'esquelet" % hair.name)


func test_cards_carry_colour_and_stay_near_the_head() -> void:
	for path in BASES:
		for hair in _hairs(path):
			var arrays := hair.mesh.surface_get_arrays(0)
			assert_true(arrays[Mesh.ARRAY_COLOR] != null, "%s: sense to per ble" % hair.name)
			assert_true(arrays[Mesh.ARRAY_TANGENT] != null, "%s: sense tangents la brillantor no segueix el ble" % hair.name)
			var box := hair.mesh.get_aabb()
			assert_true(box.size.length() < REACH * 1.4, "%s: hi ha blens escapats (%s)" % [hair.name, box.size])
			assert_true(absf(box.get_center().x) < 0.06, "%s: descentrat" % hair.name)


func test_all_styles_share_one_atlas() -> void:
	for node in CharacterStyleLibrary.HAIR_NODE_NAMES:
		assert_eq(CharacterMaterialLibrary.HAIR_TEXTURE_FILES[node], CharacterMaterialLibrary.HAIR_CARDS)
	for suffix in ["", "_n"]:
		var tex := load("%s/%s%s.png" % [CharacterMaterialLibrary.HAIR_NORMAL_DIR, CharacterMaterialLibrary.HAIR_CARDS, suffix]) as Texture2D
		assert_true(tex != null and tex.get_width() == 1024, "Falta l'atles%s" % suffix)
		assert_true(tex.get_image().has_mipmaps(), "Sense mipmaps el cabell espurneja de lluny")


func test_beards_are_cards_that_follow_every_face() -> void:
	var root: Node = (load("res://assets/models/characters/base_male.glb") as PackedScene).instantiate()
	track(root)
	for beard_name in CharacterStyleLibrary.BEARD_NODE_NAMES:
		assert_eq(CharacterMaterialLibrary.HAIR_TEXTURE_FILES[beard_name], CharacterMaterialLibrary.HAIR_CARDS)
		var beard := root.find_child(beard_name, true, false) as MeshInstance3D
		var mesh := beard.mesh as ArrayMesh
		var tris: int = mesh.surface_get_array_index_len(0) / 3
		assert_true(tris >= MIN_BEARD_TRIANGLES and tris < 6000, "%s té %d triangles" % [beard_name, tris])
		# Les formes i els trets de la cara, i `Talk`, que segueix la mandíbula.
		assert_eq(mesh.get_blend_shape_count(), CharacterStyleLibrary.FACE_NODE_NAMES.size() + CharacterStyleLibrary.FACE_TRAIT_NAMES.size() + 1)
		assert_true(mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] != null, "%s: sense to per ble" % beard_name)
		assert_true(mesh.get_aabb().size.x < 0.20, "%s: hi ha pèls escapats" % beard_name)


func test_no_leftover_hair_textures() -> void:
	var files := DirAccess.get_files_at(CharacterMaterialLibrary.HAIR_NORMAL_DIR)
	for file in files:
		if file.ends_with(".png"):
			assert_true(file.begins_with(CharacterMaterialLibrary.HAIR_CARDS) or file.begins_with("eyebrows"),
				"%s no el fa servir ningú" % file)


func test_hair_keeps_its_shape_at_distance() -> void:
	var who := ModularCharacter.new()
	track(who)
	who.setup({"gender": &"dona", "hair_style": 3})
	var seen := 0
	for node in who.find_children("Hair*", "MeshInstance3D", true, false):
		assert_eq((node as MeshInstance3D).lod_bias, CharacterLooks.HAIR_LOD_BIAS)
		seen += int((node as MeshInstance3D).visible)
	assert_eq(seen, 1, "Només es veu el pentinat triat")
