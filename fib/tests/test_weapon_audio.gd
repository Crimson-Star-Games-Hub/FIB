@tool
extends McpTestSuite
## Tests dels sons de les armes: cada arma té un tret propi, les armes de foc
## tenen una recàrrega pròpia i el jugador connecta el reproductor als atacs,
## recàrregues i llançaments. Cap arma no comparteix el so d'atac amb una altra.

const Lib := preload("res://scripts/weapon_sound_library.gd")
const AudioScript := preload("res://scripts/weapon_audio.gd")
const PLAYER_PATH := "res://scripts/player.gd"


func suite_name() -> String:
	return "weapon_audio"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.reset_magazines()
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func suite_teardown() -> void:
	Lib.clear_cache()


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## Totes les armes base de l'ItemDB han de tenir un so d'atac que existeixi al
## disc i es pugui carregar.
func test_every_weapon_has_a_playable_attack_sound() -> void:
	for def in ItemDB.all():
		if not def.is_weapon():
			continue
		var path := Lib.attack_path(def)
		assert_false(path.is_empty(), "L'arma '%s' ha de tenir so d'atac" % def.id)
		if path.is_empty():
			continue
		assert_true(ResourceLoader.exists(path), "Falta el so d'atac de '%s': %s" % [def.id, path])
		assert_true(Lib.attack_stream(def) != null, "El so de '%s' s'ha de poder carregar" % def.id)


## Cap arma no pot repetir el so d'atac d'una altra.
func test_attack_sounds_are_unique_per_weapon() -> void:
	var seen := {}
	for def in ItemDB.all():
		if not def.is_weapon():
			continue
		var path := Lib.attack_path(def)
		assert_false(seen.has(path), "El so '%s' el comparteixen '%s' i '%s'" % [
			path, seen.get(path, ""), def.id
		])
		seen[path] = def.id


## Les armes amb carregador tenen una recàrrega pròpia; les que no en tenen no
## poden sonar cap recàrrega. Els sons tampoc no es repeteixen.
func test_reload_sounds_follow_the_magazine() -> void:
	var seen := {}
	for def in ItemDB.all():
		if not def.is_weapon():
			continue
		var path := Lib.reload_path(def)
		if not def.has_magazine():
			assert_true(path.is_empty(), "'%s' no té carregador i no ha de tenir so de recàrrega" % def.id)
			continue
		assert_false(path.is_empty(), "L'arma de foc '%s' ha de tenir so de recàrrega" % def.id)
		if path.is_empty():
			continue
		assert_true(ResourceLoader.exists(path), "Falta el so de recàrrega de '%s': %s" % [def.id, path])
		assert_true(Lib.reload_stream(def) != null, "La recàrrega de '%s' s'ha de poder carregar" % def.id)
		assert_false(seen.has(path), "El so de recàrrega '%s' el comparteixen '%s' i '%s'" % [
			path, seen.get(path, ""), def.id
		])
		seen[path] = def.id


## Les variants modificades conserven el so de l'arma original, com el model.
func test_crafted_variants_keep_the_base_sound() -> void:
	var base := ItemDB.pistola_plom()
	var variant := Crafting.make_modified_def(base, [&"mira_pistola"])
	assert_true(variant != null, "La millora ha de generar una variant")
	if variant == null:
		return
	assert_eq(variant.model_id(), base.id, "La variant ha de conservar l'id de model")
	assert_eq(
		Lib.attack_path(variant), Lib.attack_path(base),
		"La variant ha de fer sonar el mateix tret que l'arma base"
	)
	assert_eq(
		Lib.reload_path(variant), Lib.reload_path(base),
		"La variant ha de fer sonar la mateixa recàrrega que l'arma base"
	)


## El reproductor ha de tenir veus i poder encuar els sons registrats sense
## dependre de l'arbre d'escena (els tests el creen fora de l'arbre).
func test_audio_player_accepts_registered_sounds() -> void:
	var audio = AudioScript.new()
	track(audio)
	# Els reproductors només poden sonar dins de l'arbre; el test l'hi penja per
	# validar el camí real de reproducció.
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.root.add_child(audio)
	assert_true(audio.play_attack(ItemDB.pistola_plom()), "La pistola ha de sonar en atacar")
	assert_true(audio.play_reload(ItemDB.pistola_plom()), "La pistola ha de sonar en recarregar")
	assert_false(audio.play_attack(null), "Sense arma no hi ha so d'atac")


## El jugador ha de connectar el reproductor als tres moments del combat.
func test_player_wires_attack_reload_and_throw() -> void:
	var text := _read_text(PLAYER_PATH)
	assert_contains(text, "WeaponAudioScript", "El jugador ha de carregar el reproductor de l'arma")
	assert_contains(text, "_weapon_audio.play_attack(weapon)", "Atacar ha de reproduir el so de l'arma")
	assert_contains(text, "_weapon_audio.play_reload(weapon)", "Recarregar ha de reproduir el seu so")
	assert_contains(text, "_weapon_audio.stop_reload(weapon)", "En acabar o cancel·lar la recàrrega cal aturar el so")
	assert_contains(text, '"WeaponAudio"', "El reproductor s'ha de penjar de la càmera del jugador")
