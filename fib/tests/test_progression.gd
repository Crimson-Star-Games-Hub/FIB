@tool
extends McpTestSuite
## L'experiència d'una partida: objectius de missió, llocs, converses i lluita.
## Un personatge que ho fa tot ha d'arribar al nivell 7 i no passar del 10.
## (Abans era 8: els descobriments donaven 140 XP i pujar de nivell era massa
## fàcil; ara en donen 14 —140 / 10— i la partida completa en fa ~4.400.)

const TARGET_MIN := 7
const TARGET_MAX := 10
## Millores de final de partida i nivell amb què un especialista ja les ha de poder fer.
const LATE_GAME_MODS: Array[StringName] = [&"mira_variable", &"mira_nocturna", &"mira_termica"]
const LATE_GAME_LEVEL := 15
## Camins de la Successió: només se'n pot fer un.
const PATHS := ["carlos_", "andres_", "garcia_", "vandalo_"]
## Diàlegs de la introducció (un altre personatge) i de proves.
const INTRO_DIALOGUES := ["cambrer", "guarda", "guarda_vip", "innkeeper", "mercader",
	"mutant", "viatger", "vip_directora", "vip_magnat", "guarda_despatx", "cuiner"]
const QUEST_FILES := ["res://quests/despertar.json", "res://quests/successio.json",
	"res://quests/motel/rescat_motel.json"]

var _qm: Node
var _first_mission: bool


func suite_name() -> String:
	return "progression"


func setup() -> void:
	_first_mission = GameState.first_mission
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.first_mission = false
	GameState.stats.set_attribute(Attribute.ASTUCIA, 0)
	_qm = load("res://scripts/quest_manager.gd").new()
	_qm.game_state = GameState
	track(_qm)


func teardown() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.first_mission = _first_mission


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _objective_xp(quest: Dictionary, path: String) -> int:
	var total := 0
	for obj in quest["objectives"]:
		var other_path := false
		for prefix in PATHS:
			if prefix != path and String(obj["id"]).begins_with(prefix):
				other_path = true
		if not other_path:
			total += int(obj.get("xp", 0))
	return total


## Experiència de les converses: la meitat dels controls (no tothom els pot
## superar) i cap de les respostes que en donen poca.
func _dialogue_xp() -> int:
	var total := 0
	for file in DirAccess.get_files_at("res://dialogues/"):
		if not file.ends_with(".json") or file.get_basename() in INTRO_DIALOGUES:
			continue
		for node in (_json("res://dialogues/" + file).get("nodes", {}) as Dictionary).values():
			for choice in (node as Dictionary).get("choices", []):
				if (choice as Dictionary).has("check"):
					total += XpRewards.for_check(choice["check"])
	return total / 2


func _dog_xp() -> int:
	var total := 0
	for zone in load("res://scripts/mutant_dog_spawner.gd").ZONES.values():
		for dog in zone:
			total += 35 if dog["rabid"] else 25
	for zone in load("res://scripts/sentinel_spawner.gd").ZONES.values():
		total += zone.size() * Sentinel.XP
	return total


func _level_after(xp: int) -> int:
	var stats := CharacterStats.new()
	stats.gain_xp(xp)
	return stats.level


func test_a_full_playthrough_reaches_level_seven() -> void:
	var places := 0
	for scene in ZoneRegistry.TITLES:
		if scene != ZoneRegistry.HOUSE_SCENE and scene != "res://scenes/main.tscn":
			places += 1
	var shared := places * XpRewards.DISCOVERY + _dialogue_xp() + _dog_xp() + 400
	for path in QUEST_FILES:
		if path != "res://quests/successio.json":
			shared += _objective_xp(_json(path), "")
	# Els encàrrecs secundaris: es compta que se'n fan la meitat.
	var errands := 0
	for file in DirAccess.get_files_at("res://quests/"):
		if file.ends_with(".json") and not QUEST_FILES.has("res://quests/" + file):
			errands += _objective_xp(_json("res://quests/" + file), "")
	assert_gt(errands, 0)
	shared += errands / 2
	for path in PATHS:
		var succession := _objective_xp(_json("res://quests/successio.json"), path)
		var total := shared + succession + 150
		var level := _level_after(total)
		assert_true(level >= TARGET_MIN and level <= TARGET_MAX,
			"El camí %s dona %d XP: nivell %d" % [path, total, level])


func test_every_main_quest_teaches_something() -> void:
	var files: Array = QUEST_FILES.duplicate()
	for file in DirAccess.get_files_at("res://quests/origens/"):
		if file.ends_with(".json"):
			files.append("res://quests/origens/" + file)
	for path in files:
		assert_gt(_objective_xp(_json(path), ""), 0, "%s no dona experiència" % path)


func test_an_objective_pays_only_once() -> void:
	_qm.register_quest({"id": "prova", "objectives": [
		{"id": "diners", "type": "vaines", "count": 10, "xp": 40},
		{"id": "mai", "type": "flag", "target": "no_passara"},
	]})
	_qm.start_quest(&"prova")
	_qm._set_progress(&"prova", "diners", 10)
	assert_eq(GameState.stats.xp, 40)
	_qm._set_progress(&"prova", "diners", 0)
	_qm._set_progress(&"prova", "diners", 10)
	assert_eq(GameState.stats.xp, 40, "Gastar i tornar a guanyar no dona més experiència")
	var data: Dictionary = _qm.to_save_data()
	_qm.restore_from_save_data(data)
	_qm._set_progress(&"prova", "diners", 0)
	_qm._set_progress(&"prova", "diners", 10)
	assert_eq(GameState.stats.xp, 40, "En carregar tampoc")


func test_discovering_a_place_gives_xp_once() -> void:
	GameState.mark_zone_visited("res://scenes/hospital_de_prova.tscn")
	assert_eq(XpRewards.DISCOVERY, 14, "Descobrir un lloc dona 14 XP (140 / 10)")
	assert_eq(GameState.stats.level, 1, "Descobrir un lloc sol no ha de pujar de nivell")
	assert_eq(GameState.stats.xp, 14)
	assert_eq(GameState.stats.xp + _spent_xp(), XpRewards.DISCOVERY)
	GameState.mark_zone_visited("res://scenes/hospital_de_prova.tscn")
	GameState.mark_zone_visited(ZoneRegistry.HOUSE_SCENE + ":remedios")
	assert_eq(GameState.stats.xp + _spent_xp(), XpRewards.DISCOVERY, "Ni repetit ni per cada casa")


func _spent_xp() -> int:
	var spent := 0
	for level in range(1, GameState.stats.level):
		spent += CharacterStats.new(level).xp_to_next_level()
	return spent


func test_a_passed_check_gives_xp_once() -> void:
	var dm: Node = load("res://scripts/dialogue_manager.gd").new()
	track(dm)
	Engine.get_main_loop().root.add_child(dm)
	GameState.stats.set_attribute(Attribute.AUTORITAT, 10)
	var choice := {"label": "Convèncer", "check": {"attr": "autoritat", "min": 10}, "next": null}
	dm.resolve_choice(choice)
	assert_eq(GameState.stats.xp, XpRewards.CHECK_BASE + 10 * XpRewards.CHECK_PER_POINT)
	dm.resolve_choice(choice)
	assert_eq(GameState.stats.xp, XpRewards.CHECK_BASE + 10 * XpRewards.CHECK_PER_POINT)
	GameState.stats.set_attribute(Attribute.AUTORITAT, 0)
	dm.resolve_choice({"label": "Fallar", "check": {"attr": "autoritat", "min": 10}})
	assert_eq(GameState.stats.xp, XpRewards.CHECK_BASE + 10 * XpRewards.CHECK_PER_POINT,
		"Un control fallat no ensenya res")


## Tot el que es pot fer al banc ha de ser a l'abast de qui s'hi especialitza.
func test_every_recipe_is_within_reach() -> void:
	var stats := CharacterStats.new(TARGET_MIN)
	var best := CharacterStats.CREATION_MAX \
		+ (TARGET_MIN - 1) * stats.points_for_level_up()
	for id in Crafting.recipe_ids():
		assert_true(int(Crafting.recipe(id)["skill_required"]) <= best, "Recepta %s" % id)
	for id in Crafting.mod_ids():
		if not LATE_GAME_MODS.has(id):
			assert_true(int(Crafting.mod(id)["skill_required"]) <= best, "Millora %s" % id)


## Les mires amb visió especial són per a després de la història: demanen més del que
## dona el nivell habitual, però mai més del que pot arribar a tenir una habilitat.
func test_special_sights_wait_for_the_late_game() -> void:
	var stats := CharacterStats.new(1)
	for id in LATE_GAME_MODS:
		var required := int(Crafting.mod(id)["skill_required"])
		var level := 1 + ceili((required - CharacterStats.CREATION_MAX) / float(stats.points_for_level_up()))
		assert_true(level > TARGET_MAX, "%s no ha de ser a l'abast a mitja partida" % id)
		assert_true(level <= LATE_GAME_LEVEL, "%s demana massa nivells" % id)
