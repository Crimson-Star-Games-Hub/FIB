@tool
extends McpTestSuite
## Tests del guardat complet: personatge, inventari, variants d'arma, missions,
## flags, botiga, rellotge i fitxers de ranura.

const TEST_DIR := "user://test_partides_save"
const SaveSlotsScreenScript := preload("res://scripts/save_slots_screen.gd")

var _prev_save_dir := ""


func suite_name() -> String:
	return "save_game"


func setup() -> void:
	_prev_save_dir = SaveGame.save_dir
	SaveGame.save_dir = TEST_DIR
	_clear_saves()
	GameState.start_new_character("Tester", GameState.GENDER_MALE, {}, &"", &"")
	GameState.first_mission = false
	GameState.woke_up = true
	GameState.inventory.add_vaines(100)
	DialogueManager.flags.clear()
	QuestManager.reset_quests()


func teardown() -> void:
	_clear_saves()
	SaveGame.save_dir = _prev_save_dir
	GameState.start_intro_character()
	DialogueManager.flags.clear()
	QuestManager.reset_quests()
	ShopManager.reset_all_stock()


func _clear_saves() -> void:
	for slot_id in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot_id)


func test_character_inventory_and_health_roundtrip() -> void:
	var pistol := ItemDB.pistola_plom()
	assert_true(GameState.force_add_item(pistol, 1))
	assert_true(GameState.equip(pistol))
	GameState.inventory.set_durability_at(0, 42.0)
	GameState.stats.xp = 55
	GameState.take_damage(Attribute.PLOM, 20.0)
	var hp_before := GameState.health.current_hp()
	var data := GameState.to_save_data()

	GameState.start_new_character("Altre", GameState.GENDER_FEMALE, {}, &"", &"")
	assert_true(GameState.restore_from_save_data(data))
	assert_eq(GameState.character_name, "Tester")
	assert_eq(GameState.stats.xp, 55)
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), pistol.id)
	assert_eq(GameState.inventory.count_of(pistol.id), 1)
	assert_true(absf(GameState.inventory.durability_of(pistol.id) - 42.0) < 0.01)
	assert_true(absf(GameState.health.current_hp() - hp_before) < 0.01)
	assert_eq(GameState.inventory.vaines, 100)


func test_duplicate_weapon_equipped_stack_roundtrip() -> void:
	var bar := ItemDB.barra_ferro()
	assert_true(GameState.force_add_item(bar, 1))
	GameState.inventory.set_durability_at(0, 0.0)
	assert_true(GameState.force_add_item(bar, 1))
	var fresh_uid := GameState.inventory.uid_at(1)
	assert_true(GameState.equip(bar, fresh_uid))
	var data := GameState.to_save_data()

	GameState.start_new_character("Altre", GameState.GENDER_FEMALE, {}, &"", &"")
	assert_true(GameState.restore_from_save_data(data))
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), bar.id)
	assert_eq(GameState.equipped_weapon_uid(), fresh_uid,
		"El guardat ha de conservar quin exemplar exacte estava equipat")
	assert_eq(GameState.equipped_weapon_durability(), bar.max_durability,
		"L'arma equipada restaurada ha de ser la sana, no la trencada")
	assert_false(WeaponDurability.is_broken(bar),
		"Després de carregar, l'arma nova ha de poder atacar")


func test_modified_weapon_variant_is_rebuilt() -> void:
	var variant := Crafting.make_modified_def(ItemDB.pistola_plom(), [&"mira_pistola"])
	assert_true(variant != null)
	assert_true(GameState.force_add_item(variant, 1))
	assert_true(GameState.equip(variant))
	var base_damage := ItemDB.pistola_plom().base_damage
	var data := SaveGame.build_save_data()

	GameState.start_new_character("Altre", GameState.GENDER_MALE, {}, &"", &"")
	assert_true(SaveGame._restore_data(data))
	var restored := ItemDB.by_id(variant.id)
	assert_true(restored != null, "La variant s'ha de registrar en carregar")
	assert_true(restored.mods.has(&"mira_pistola"))
	assert_true(restored.base_damage > base_damage)
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), variant.id)


func test_quests_flags_clock_and_shop_roundtrip() -> void:
	QuestManager.reset_quests()
	QuestManager.register_quest({
		"id": "test_save",
		"name": "Test de guardat",
		"auto_start": false,
		"objectives": [
			{"id": "pendent", "description": "No es compleix", "type": "flag", "target": "mai", "value": true},
		],
		"rewards": {},
	})
	assert_true(QuestManager.start_quest(&"test_save"))
	DialogueManager.flags["flag_test"] = true
	DayNight.day = 3
	DayNight.set_time(21.5)
	ShopManager.stock = {"gasolinera": {"banda_medicinal": 1}}
	ShopManager.worn_stock = {"gasolinera": {"pistola_plom": [5.0]}}
	ShopManager.last_reset_day = 3
	var data := SaveGame.build_save_data()

	QuestManager.reset_quests()
	DialogueManager.flags.clear()
	DayNight.day = 1
	DayNight.set_time(8.0)
	ShopManager.stock.clear()
	ShopManager.worn_stock.clear()
	assert_true(SaveGame._restore_data(data))
	assert_true(QuestManager.is_active(&"test_save"))
	assert_true(bool(DialogueManager.flags.get("flag_test", false)))
	assert_eq(DayNight.day, 3)
	assert_true(absf(DayNight.time_of_day - 21.5) < 0.01)
	assert_eq(ShopManager.stock_of(&"gasolinera", &"banda_medicinal"), 1)
	assert_eq(ShopManager.worn_units(&"gasolinera", &"pistola_plom"), [5.0],
		"L'estat de les armes venudes s'ha de desar")


## El compte enrere d'un dia per a la sortida de l'Alcalde es conserva en
## guardar/carregar i només venç quan el rellotge supera el termini desat.
func test_mayor_departure_countdown_survives_save_and_load() -> void:
	DayNight.set("day", 1)
	DayNight.set_time(8.0)
	DialogueManager.set_flag("alcalde_sortida_pendent", true)
	var deadline := float(DialogueManager.get_flag("alcalde_sortida_objectiu_h", -1.0))
	assert_true(absf(deadline - 32.0) < 0.01,
		"El termini de sortida ha de ser a les 32 hores (8 + 24)")
	DayNight.advance_hours(10.0)
	var data := SaveGame.build_save_data()

	DialogueManager.reset_mayor_departure()
	DayNight.set("day", 1)
	DayNight.set_time(8.0)
	assert_true(SaveGame._restore_data(data))
	assert_true(bool(DialogueManager.get_flag("alcalde_sortida_pendent", false)),
		"Guardar i carregar ha de conservar la sortida pendent")
	assert_true(absf(float(DialogueManager.get_flag("alcalde_sortida_objectiu_h", -1.0)) - deadline) < 0.01,
		"Guardar i carregar ha de conservar l'hora objectiu del compte enrere")
	assert_false(bool(DialogueManager.get_flag("alcalde_marxat", false)),
		"Carregar abans del termini no ha de fer marxar l'Alcalde")
	DayNight.advance_hours(13.0)
	assert_false(bool(DialogueManager.get_flag("alcalde_marxat", false)),
		"Encara falta una hora per complir el dia de joc")
	DayNight.advance_hours(1.0)
	assert_true(bool(DialogueManager.get_flag("alcalde_marxat", false)),
		"En carregar i arribar a l'hora objectiu, l'Alcalde marxa")


## Crear un personatge nou reinicia el compte enrere de sortida de l'Alcalde.
func test_new_character_resets_mayor_departure_countdown() -> void:
	DayNight.set("day", 1)
	DayNight.set_time(8.0)
	DialogueManager.set_flag("alcalde_sortida_pendent", true)
	assert_true(DialogueManager.flags.has("alcalde_sortida_objectiu_h"),
		"El pendent ha d'armar el termini abans de reiniciar")
	GameState.start_new_character("Nou Reset", GameState.GENDER_MALE, {}, &"", &"")
	assert_false(DialogueManager.flags.has("alcalde_sortida_pendent"),
		"Un personatge nou no ha d'heretar la sortida pendent")
	assert_false(DialogueManager.flags.has("alcalde_sortida_objectiu_h"),
		"Un personatge nou no ha d'heretar el termini de sortida")
	assert_false(DialogueManager.flags.has("alcalde_marxat"),
		"Un personatge nou no ha d'heretar la marxa de l'Alcalde")


func test_save_read_and_delete_slot() -> void:
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	assert_true(SaveGame.slot_exists(&"slot_1"))
	assert_true(SaveGame.has_any_save())
	var info := SaveGame.slot_info(&"slot_1")
	assert_true(bool(info.get("exists", false)))
	assert_eq(String(info.get("name", "")), "Tester")
	assert_eq(int(info.get("level", 0)), GameState.stats.level)
	var data := SaveGame.read_slot(&"slot_1")
	assert_false(data.is_empty())
	SaveGame.delete_slot(&"slot_1")
	assert_false(SaveGame.slot_exists(&"slot_1"))


func test_corrupt_slot_is_rejected() -> void:
	assert_true(SaveGame.ensure_save_dir())
	var path := SaveGame.slot_path(&"slot_1")
	var file := FileAccess.open(path, FileAccess.WRITE)
	assert_true(file != null)
	file.store_string("{ no és json")
	file.close()
	assert_true(SaveGame.read_slot(&"slot_1").is_empty())
	assert_false(SaveGame.load_slot(&"slot_1"))


func _damage_slot(slot_id: StringName) -> void:
	var file := FileAccess.open(SaveGame.slot_path(slot_id), FileAccess.WRITE)
	file.store_string("{ \"game\": tallat")
	file.close()


## Una partida malmesa es recupera des de la còpia que es desa cada vegada.
func test_damaged_slot_falls_back_to_backup() -> void:
	GameState.stats.xp = 11
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	GameState.stats.xp = 22
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	assert_false(bool(SaveGame.slot_info(&"slot_1").get("recovered", true)))
	_damage_slot(&"slot_1")
	var data := SaveGame.read_slot(&"slot_1")
	assert_false(data.is_empty(), "S'ha de llegir la còpia de seguretat")
	assert_eq(int(data.game.stats.xp), 11, "La còpia és la partida anterior")
	assert_true(bool(SaveGame.slot_info(&"slot_1").get("recovered", false)),
		"La pantalla de partides ha de poder avisar")


## Desar damunt d'una partida malmesa no pot trepitjar l'última còpia bona.
func test_saving_over_a_damaged_slot_keeps_the_good_backup() -> void:
	GameState.stats.xp = 11
	SaveGame.save_to_slot(&"slot_1")
	GameState.stats.xp = 22
	SaveGame.save_to_slot(&"slot_1")
	_damage_slot(&"slot_1")
	GameState.stats.xp = 33
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	assert_eq(int(SaveGame.read_slot(&"slot_1").game.stats.xp), 33)
	_damage_slot(&"slot_1")
	assert_eq(int(SaveGame.read_slot(&"slot_1").game.stats.xp), 11)


## Si el joc s'atura entre esborrar l'antiga i posar la nova, queda la còpia.
func test_missing_slot_with_backup_still_exists() -> void:
	SaveGame.save_to_slot(&"slot_1")
	SaveGame.save_to_slot(&"slot_1")
	DirAccess.remove_absolute(SaveGame.slot_path(&"slot_1"))
	assert_true(SaveGame.slot_exists(&"slot_1"))
	assert_false(SaveGame.read_slot(&"slot_1").is_empty())


func _new_character(nom: String) -> String:
	GameState.start_new_character(nom, GameState.GENDER_MALE)
	GameState.first_mission = false
	GameState.woke_up = true
	return GameState.character_uid


func _autosave_names() -> Array:
	return SaveGame.AUTO_SLOTS.map(func(id): return SaveGame.slot_info(id).get("name", ""))


## Començar un personatge nou no esborra l'autoguardat de l'anterior.
func test_each_character_keeps_its_own_autosave() -> void:
	_new_character("Anna")
	assert_true(SaveGame.autosave_now(true))
	var anna := SaveGame.read_slot(&"autosave")
	_new_character("Biel")
	assert_true(SaveGame.autosave_now(true))
	assert_eq(_autosave_names(), ["Biel", "Anna", ""])
	assert_true(SaveGame.autosave_now(true))
	assert_eq(_autosave_names(), ["Biel", "Anna", ""], "El mateix personatge no ocupa dues ranures")
	assert_true(GameState.restore_from_save_data(anna.game))
	assert_true(SaveGame.autosave_now(true))
	assert_eq(_autosave_names(), ["Anna", "Biel", ""], "Tornar a l'Anna no ha de duplicar-la")


func test_oldest_character_autosave_is_the_one_replaced() -> void:
	for nom in ["Anna", "Biel", "Carla", "Dídac"]:
		_new_character(nom)
		assert_true(SaveGame.autosave_now(true))
	assert_eq(_autosave_names(), ["Dídac", "Carla", "Biel"])


## Dos personatges amb el mateix nom són personatges diferents.
func test_same_name_does_not_mix_autosaves() -> void:
	var first := _new_character("Tester")
	SaveGame.autosave_now(true)
	var second := _new_character("Tester")
	SaveGame.autosave_now(true)
	assert_ne(first, second)
	assert_eq(_autosave_names(), ["Tester", "Tester", ""])
	assert_eq(SaveGame.latest_slot(first), &"autosave_2",
		"Després de morir s'ha de carregar la partida del personatge propi")


func test_pending_spawn_applies_position_and_pitch() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var body := Node3D.new()
	body.name = "JugadorTest"
	body.add_to_group("player")
	var head := Node3D.new()
	head.name = "Head"
	body.add_child(head)
	tree.root.add_child(body)
	track(body)
	SaveGame._pending_spawn = {
		"position": [3.0, 1.0, 4.0],
		"yaw": 1.25,
		"pitch": 0.3,
	}
	SaveGame._apply_pending_spawn(body)
	assert_true(body.global_position.is_equal_approx(Vector3(3.0, 1.0, 4.0)))
	assert_true(absf(body.rotation.y - 1.25) < 0.001)
	assert_true(absf(head.rotation.x - 0.3) < 0.001)
	SaveGame._pending_spawn = {}


func test_save_slots_screen_lists_four_rows() -> void:
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	var tree := Engine.get_main_loop() as SceneTree
	var screen = SaveSlotsScreenScript.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open(SaveSlotsScreenScript.MODE_LOAD)
	assert_true(screen.visible)
	assert_true(screen._list.get_node_or_null("autosave") != null)
	assert_true(screen._list.get_node_or_null("slot_1") != null)
	assert_true(screen._list.get_node_or_null("slot_2") != null)
	assert_true(screen._list.get_node_or_null("slot_3") != null)
	screen._close()
	assert_false(screen.visible)
