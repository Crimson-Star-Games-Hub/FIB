@tool
extends McpTestSuite
## Cares: parpelleig, boca en parlar, roba interior i color de la pell.

const BASES := ["res://assets/models/characters/base_male.glb", "res://assets/models/characters/base_female.glb"]
## Més enllà d'això (en metres, sense comptar l'alçada) la cara deixa de ser
## plausible: galtes foradades, pòmuls com boles o mandíbules de bloc.
const FACE_LIMIT := 0.011
## Dues formes que no se separin ni això semblen la mateixa cara.
const FACE_DIFFERENCE := 0.002
const FACE_SEEDS := 12
## Es mira un de cada tants punts: els desplaçaments són suaus.
const FACE_STEP := 5


func suite_name() -> String:
	return "character_face"


func _shape_offset(mesh: ArrayMesh, shape: String) -> Array:
	var index := -1
	for i in range(mesh.get_blend_shape_count()):
		if String(mesh.get_blend_shape_name(i)) == shape:
			index = i
	if index < 0:
		return [0, 0.0]
	var base: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var moved: PackedVector3Array = mesh.surface_get_blend_shape_arrays(0)[index][Mesh.ARRAY_VERTEX]
	var relative := mesh.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_RELATIVE
	var count := 0
	var most := 0.0
	for i in range(base.size()):
		var offset := moved[i].length() if relative else moved[i].distance_to(base[i])
		if offset > 0.0005:
			count += 1
		most = maxf(most, offset)
	return [count, most]


func test_base_models_have_expressions() -> void:
	for path in BASES:
		var root := (load(path) as PackedScene).instantiate()
		var body := root.find_child("Body", true, false) as MeshInstance3D
		for shape in ["Blink", "Talk", "Hide_UnderwearTop", "Hide_UnderwearBottom"]:
			var offset := _shape_offset(body.mesh, shape)
			assert_gt(offset[0], 50, "%s: '%s' ha de moure la pell" % [path, shape])
			assert_true(offset[1] < 0.02, "%s: '%s' mou %.3f m, massa" % [path, shape, offset[1]])
		var lashes := root.find_child("Eyelashes", true, false) as MeshInstance3D
		assert_gt(_shape_offset(lashes.mesh, "Blink")[0], 10, "Les pestanyes baixen amb la parpella")
		assert_true(CharacterFace.new(root).has_expressions())
		root.free()


## Desplaçaments de cada forma i tret, només als punts que alguna forma mou.
func _face_offsets(mesh: ArrayMesh) -> Dictionary:
	var base: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var targets := mesh.surface_get_blend_shape_arrays(0)
	var relative := mesh.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_RELATIVE
	var full := {}
	for i in range(mesh.get_blend_shape_count()):
		var key := String(mesh.get_blend_shape_name(i))
		if CharacterStyleLibrary.FACE_NODE_NAMES.has(key) or CharacterStyleLibrary.FACE_TRAIT_NAMES.has(key):
			full[key] = targets[i][Mesh.ARRAY_VERTEX]
	var out := {}
	for key: String in full:
		out[key] = PackedVector3Array()
	for v in range(0, base.size(), FACE_STEP):
		var moves := false
		for key: String in full:
			moves = moves or (full[key][v] if relative else full[key][v] - base[v]).length() > 0.0003
		if moves:
			for key: String in full:
				out[key].append(full[key][v] if relative else full[key][v] - base[v])
	return out


func test_no_combination_of_shape_age_and_traits_is_grotesque() -> void:
	for path: String in BASES:
		var root := (load(path) as PackedScene).instantiate()
		var offsets := _face_offsets((root.find_child("Body", true, false) as MeshInstance3D).mesh)
		root.free()
		assert_eq(offsets.size(), CharacterStyleLibrary.FACE_NODE_NAMES.size() + CharacterStyleLibrary.FACE_TRAIT_NAMES.size())
		for shape: String in CharacterStyleLibrary.FACE_NODE_NAMES:
			var most := 0.0
			for run in range(FACE_SEEDS * CharacterLooks.AGE_WEIGHTS.size()):
				var weights := CharacterLooks.trait_weights(run, run % CharacterLooks.AGE_WEIGHTS.size())
				weights[shape] = ModularCharacter.FACE_SHAPE_STRENGTH
				for v in range(offsets[shape].size()):
					var sum := Vector3.ZERO
					for key: String in weights:
						sum += offsets[key][v] * float(weights[key])
					most = maxf(most, Vector2(sum.x, sum.z).length())
			assert_true(most < FACE_LIMIT, "%s: '%s' arriba a deformar %.1f mm" % [path, shape, most * 1000.0])


func test_every_face_shape_is_a_different_face() -> void:
	for path: String in BASES:
		var root := (load(path) as PackedScene).instantiate()
		var offsets := _face_offsets((root.find_child("Body", true, false) as MeshInstance3D).mesh)
		root.free()
		var names := CharacterStyleLibrary.FACE_NODE_NAMES
		for a in range(names.size()):
			for b in range(a):
				var most := 0.0
				for v in range(offsets[names[a]].size()):
					most = maxf(most, offsets[names[a]][v].distance_to(offsets[names[b]][v]))
				assert_gt(most, FACE_DIFFERENCE, "%s: '%s' i '%s' gairebé són iguals" % [path, names[a], names[b]])


func test_beards_follow_the_jaw() -> void:
	var root := (load(BASES[0]) as PackedScene).instantiate()
	for beard in ["BeardFull", "BeardScruffy"]:
		var node := root.find_child(beard, true, false) as MeshInstance3D
		assert_gt(_shape_offset(node.mesh, "Talk")[0], 500, "'%s' es mou amb la boca" % beard)
	root.free()


func test_everyone_blinks_and_only_speakers_move_the_mouth() -> void:
	var root := (load(BASES[1]) as PackedScene).instantiate()
	var face := CharacterFace.new(root)
	var blinks := 0
	var closed := false
	for i in range(30 * 60):
		face.update(1.0 / 60.0, false)
		var now := face.value_of(CharacterFace.BLINK) > 0.7
		if now and not closed:
			blinks += 1
		closed = now
		assert_eq(face.value_of(CharacterFace.TALK), 0.0)
	assert_true(blinks >= 4 and blinks <= 25, "%d parpelleigs en 30 s" % blinks)
	var widest := 0.0
	for i in range(180):
		face.update(1.0 / 60.0, true)
		widest = maxf(widest, face.value_of(CharacterFace.TALK))
	assert_gt(widest, 0.25, "En parlar obre la boca")
	for i in range(30):
		face.update(1.0 / 60.0, false)
	assert_true(face.value_of(CharacterFace.TALK) < 0.001, "En callar la tanca")
	face.update(0.1, true, true)
	assert_eq(face.value_of(CharacterFace.BLINK), CharacterFace.DEAD_LIDS, "Un mort no parla")
	assert_eq(face.value_of(CharacterFace.TALK), 0.0)
	root.free()


func test_static_corpses_freeze_face_and_process() -> void:
	var character := ModularCharacter.new()
	character.setup({"gender": "home"})
	character.freeze_as_dead()
	assert_false(character.is_processing(), "Un cadàver estàtic no s'ha de processar")
	var body := character.find_child("Body", true, false) as MeshInstance3D
	var blink := -1
	for i in range(body.mesh.get_blend_shape_count()):
		if String(body.mesh.get_blend_shape_name(i)) == CharacterFace.BLINK:
			blink = i
	assert_true(blink >= 0, "El cos ha de tenir la forma Blink")
	var lids: float = body.get_blend_shape_value(blink)
	assert_true(absf(lids - CharacterFace.DEAD_LIDS) < 0.001,
		"Els ulls del cadàver queden mig tancats (%.3f)" % lids)
	character.free()


func test_mouth_pauses_between_phrases() -> void:
	var shut := 0
	for i in range(600):
		var open := CharacterFace.mouth_at(i / 30.0)
		assert_true(open >= 0.0 and open <= CharacterFace.MOUTH_OPEN)
		if open < 0.02:
			shut += 1
	assert_gt(shut, 30, "Hi ha pauses")


func test_skin_is_hidden_under_the_underwear() -> void:
	var character := ModularCharacter.new()
	character.setup({"gender": "home"})
	var body := character.find_child("Body", true, false) as MeshInstance3D
	var index := -1
	for i in range(body.mesh.get_blend_shape_count()):
		if String(body.mesh.get_blend_shape_name(i)) == "Hide_UnderwearTop":
			index = i
	assert_eq(body.get_blend_shape_value(index), 1.0, "En roba interior, la pell s'enfonsa")
	character.set_top_item(&"samarreta_cotton" if ItemDB.by_id(&"samarreta_cotton") != null else _any_top())
	assert_eq(body.get_blend_shape_value(index), 0.0, "Vestit, mana la peça de sobre")
	character.free()


func _any_top() -> StringName:
	for def in ItemDB.all():
		if String(def.outfit_mesh).begins_with("top_"):
			return def.id
	return &""


## Cap pell real no reflecteix més de la meitat de la llum: per sobre es crema al sol.
func test_skin_tones_are_plausible() -> void:
	var before := INF
	for target in CharacterMaterialLibrary.SKIN_TARGET:
		assert_true(target.x < 0.55 and target.x > target.y and target.y > target.z)
		assert_true(target.x < before, "De més clara a més fosca")
		before = target.x
	for key in CharacterMaterialLibrary.SKIN_MEAN:
		assert_eq(CharacterMaterialLibrary.SKIN_MEAN[key].size(), CharacterMaterialLibrary.SKIN_TARGET.size())


func test_speech_lasts_as_long_as_the_line() -> void:
	var Interaction := load("res://scripts/npc_interaction.gd")
	assert_eq(Interaction.talk_time(""), Interaction.TALK_MIN)
	assert_gt(Interaction.talk_time("a".repeat(120)), Interaction.talk_time("a".repeat(40)))
	assert_eq(Interaction.talk_time("a".repeat(2000)), Interaction.TALK_MAX)
