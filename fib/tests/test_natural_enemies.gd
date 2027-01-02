@tool
extends McpTestSuite
## Enemics naturals: guardes i soldats de la CdE i de la SGH s'ataquen entre
## ells encara que no siguin hostils al jugador, i els antics acompanyants
## tenen una immunitat curta en acabar la missió.

const STEP := 1.0 / 60.0


class BareNpc:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_name_label() -> void:
		pass

	func _build_intimidation_marker() -> void:
		pass

	func _build_detection_area() -> void:
		pass

	func _connect_day_night() -> void:
		pass

	func _spawn_corpse_loot() -> void:
		pass

	func _persist_death() -> void:
		pass


func suite_name() -> String:
	return "natural_enemies"


func setup() -> void:
	GameState.start_new_character("Prova d'enemics naturals", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.modal_open = false
	DialogueManager.flags.clear()
	FactionAlert.reset()
	NpcPanic.reset()


func teardown() -> void:
	FactionAlert.reset()
	NpcPanic.reset()


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _npc(pos: Vector3, faction: StringName = &"", guard: bool = false) -> NPC:
	var npc := BareNpc.new()
	npc.display_name = "Soldat"
	npc.faction = faction
	npc.faction_guard = guard
	npc.max_hp = 100.0
	npc.attack_damage = 10.0
	npc.attack_range = 1.7
	npc.attack_cooldown = 0.15
	npc.chase_speed = 4.0
	npc.sleeps_at_night = false
	npc.patrol_route = []
	npc.patrol_speed = 0.0
	npc.use_default_weapon = false
	npc.position = pos
	track(npc)
	_root().add_child(npc)
	return npc


func test_cde_and_sgh_are_natural_enemies() -> void:
	assert_true(Faction.are_natural_enemies(Faction.CONFEDERACIO_EBRE, Faction.SEGONA_GRAN_HORDA),
		"La CdE i la SGH han de ser enemigues naturals")
	assert_true(Faction.are_natural_enemies(Faction.SEGONA_GRAN_HORDA, Faction.CONFEDERACIO_EBRE),
		"L'enemistat natural ha de ser recíproca")
	assert_true(Faction.are_natural_enemies(&"cde", &"horda"),
		"Els equips de batalla també hi compten")
	assert_false(Faction.are_natural_enemies(Faction.CONFEDERACIO_EBRE, Faction.TECNAT_AL_ANDALUS),
		"Una facció que no és de l'altre bàndol no és enemiga natural")
	assert_false(Faction.are_natural_enemies(Faction.CONFEDERACIO_EBRE, Faction.CONFEDERACIO_EBRE),
		"El mateix bàndol no és enemic natural")
	assert_eq(Faction.war_side(Faction.CONFEDERACIO_EBRE), &"cde")
	assert_eq(Faction.war_side(Faction.SEGONA_GRAN_HORDA), &"horda")
	assert_eq(Faction.war_side(Faction.RASO), &"")


func test_only_guards_and_soldiers_of_the_two_sides_are_natural_soldiers() -> void:
	var cde := _npc(Vector3(0, 0, 0), Faction.CONFEDERACIO_EBRE, true)
	var sgh := _npc(Vector3(0, 0, 3), Faction.SEGONA_GRAN_HORDA, true)
	var civilian := _npc(Vector3(0, 0, 6), Faction.CONFEDERACIO_EBRE, false)
	var war_troop := _npc(Vector3(0, 0, 9))
	war_troop.combat_team = &"horda"
	war_troop.troop = true
	var unarmed := _npc(Vector3(0, 0, 12), Faction.SEGONA_GRAN_HORDA, true)
	unarmed.attack_damage = 0.0
	assert_true(cde.is_faction_soldier(), "Un guàrdia de la CdE ha de ser soldat natural")
	assert_true(sgh.is_faction_soldier(), "Un guàrdia de la SGH ha de ser soldat natural")
	assert_true(war_troop.is_faction_soldier(), "Una tropa de la SGH també")
	assert_false(civilian.is_faction_soldier(), "Un membre no guàrdia de la CdE no ha d'entrar al combat natural")
	assert_false(unarmed.is_faction_soldier(), "Qui no pot atacar no és un soldat natural")
	assert_true(cde.is_natural_enemy_of(sgh), "Els dos guàrdies són enemics naturals")
	assert_false(civilian.is_natural_enemy_of(sgh), "Un civil no és enemic natural")
	var cde_sheet := WarFighters.sheet(&"cde", "prova", 0, Vector3.ZERO)
	var horda_sheet := WarFighters.sheet(&"horda", "prova_h", 0, Vector3.ZERO)
	assert_eq(StringName(cde_sheet.get("combat_team", &"")), &"cde",
		"Els soldats de la CdE han de néixer amb el seu equip de guerra")
	assert_eq(StringName(horda_sheet.get("combat_team", &"")), &"horda",
		"Els soldats de la SGH han de néixer amb el seu equip de guerra")


func test_natural_enemies_fight_each_other_without_becoming_hostile_to_player() -> void:
	var cde := _npc(Vector3(0, 0, 0), Faction.CONFEDERACIO_EBRE, true)
	cde.rotation.y = PI
	var sgh := _npc(Vector3(0, 0, 1.2), Faction.SEGONA_GRAN_HORDA, true)
	sgh.rotation.y = 0.0
	cde._hostility.faction_combat_tick(STEP)
	assert_eq(cde._hostility.faction_target(), sgh, "La CdE ha de triar el soldat de la SGH proper")
	assert_true(cde._hostility.in_faction_combat(), "Ha d'entrar en combat natural")
	assert_false(cde.is_hostile(), "No s'ha de tornar hostil al jugador")
	var cde_hp := cde.health.current_hp()
	var sgh_hp := sgh.health.current_hp()
	for i in 80:
		cde._hostility.faction_combat_tick(STEP)
		sgh._hostility.faction_combat_tick(STEP)
	assert_true(sgh.health.current_hp() < sgh_hp, "La CdE ha de fer mal a la SGH")
	assert_true(cde.health.current_hp() < cde_hp, "La SGH ha de respondre i fer mal a la CdE")
	assert_false(cde.is_hostile(), "La baralla entre faccions no el fa hostil al jugador")
	assert_false(sgh.is_hostile(), "La baralla entre faccions no el fa hostil al jugador")
	assert_false(FactionAlert.is_alerted(Faction.CONFEDERACIO_EBRE), "No alerta la facció contra el jugador")
	assert_false(FactionAlert.is_alerted(Faction.SEGONA_GRAN_HORDA), "No alerta la facció contra el jugador")
	assert_eq(GameState.crimes.points(Faction.CONFEDERACIO_EBRE), 0.0, "No és cap crim del jugador")
	assert_eq(GameState.crimes.points(Faction.SEGONA_GRAN_HORDA), 0.0, "No és cap crim del jugador")


func test_a_natural_attack_engages_the_attacker_without_player_hostility() -> void:
	var cde := _npc(Vector3(0, 0, 0), Faction.CONFEDERACIO_EBRE, true)
	var sgh := _npc(Vector3(0, 0, 5), Faction.SEGONA_GRAN_HORDA, true)
	var hp := sgh.health.current_hp()
	var applied := sgh.take_damage_from(Attribute.VIOLENCIA, 12.0, Faction.CONFEDERACIO_EBRE, cde)
	assert_gt(applied, 0.0, "El cop de la CdE ha de fer mal a la SGH")
	assert_true(sgh.health.current_hp() < hp, "La SGH ha de perdre vida")
	assert_eq(sgh._hostility.faction_target(), cde, "La SGH ha de respondre contra qui l'ha atacada")
	assert_false(sgh.is_hostile(), "No s'ha de tornar hostil al jugador")
	assert_false(FactionAlert.is_alerted(Faction.SEGONA_GRAN_HORDA), "Ni alertar la facció contra el jugador")
	assert_eq(GameState.crimes.points(Faction.SEGONA_GRAN_HORDA), 0.0, "Ni comptar com a crim del jugador")
