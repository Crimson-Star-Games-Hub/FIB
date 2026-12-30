@tool
extends McpTestSuite
## Tests del sistema de talents: registre de 11 talents bàsics lligats a les 11
## habilitats, punts de talent en nivells primers, aprenentatge, efectes i
## integració amb combat, salut, durabilitat, detecció, diàleg i mercat.

const GAME_STATE_SCRIPT := "res://scripts/game_state.gd"
const NPC_SCRIPT := "res://scripts/npc.gd"

## Jugador fals per provar la detecció sense muntar l'escena.
class CrouchDummy:
	extends Node3D
	var crouched := false

	func is_crouching() -> bool:
		return crouched


func suite_name() -> String:
	return "talents"


func setup() -> void:
	# Reiniciem només l'estat del personatge (sense tocar el rellotge ni les
	# botigues) perquè cada prova comenci net i els tests no emetin senyals
	# innecessaris al HUD d'una escena que no existeix.
	GameState._reset_character_state()
	GameState._connect_signals()
	GameState.first_mission = false
	GameState.modal_open = false
	GameState.blocking = false


func teardown() -> void:
	GameState.blocking = false
	GameState.modal_open = false


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _learn(talent_id: StringName, points: int = 1) -> bool:
	GameState.stats.talent_points = points
	return GameState.learn_talent(talent_id)


# --- Registre -----------------------------------------------------------------

func test_registry_covers_all_abilities_with_basic_talent() -> void:
	for ability in Attribute.ALL:
		var talents := Talent.for_ability(ability)
		assert_true(talents.size() >= 1,
			"%s ha de tenir com a mínim un talent" % Attribute.display_name(ability))
		var basics := 0
		for id in talents:
			assert_true(Talent.is_valid(id), "El talent %s ha d'estar registrat" % id)
			assert_eq(Talent.ability_of(id), ability,
				"El talent %s ha de penjar de %s" % [id, ability])
			assert_true(not Talent.display_name(id).is_empty(), "Falta el nom de %s" % id)
			assert_true(not Talent.description(id).is_empty(), "Falta la descripció de %s" % id)
			assert_true(Talent.cost(id) >= 1, "El talent %s ha de costar com a mínim 1 punt" % id)
			if Talent.is_basic(id):
				basics += 1
				assert_eq(Talent.min_ability(id), 0, "Un talent bàsic no pot exigir habilitat")
				assert_eq(Talent.cost(id), 1, "Un talent bàsic ha de costar 1 punt")
		assert_true(basics >= 1,
			"%s ha de tenir com a mínim un talent bàsic" % Attribute.display_name(ability))
	# Tots els talents d'ALL han de quedar coberts per alguna habilitat.
	var grouped := 0
	for ability in Attribute.ALL:
		grouped += Talent.for_ability(ability).size()
	assert_eq(grouped, Talent.ALL.size(), "Tots els talents d'ALL han d'anar lligats a una habilitat")
	for id in Talent.BASIC:
		assert_true(Talent.is_basic(id), "%s de BASIC ha de ser un talent bàsic" % id)
		assert_true(Talent.ALL.has(id), "%s de BASIC ha de ser a ALL" % id)


func test_user_requested_ability_links() -> void:
	assert_eq(Talent.ability_of(Talent.SOBRECARREGA), Attribute.VOLTAGE,
		"Sobrecàrrega ha d'anar lligat a Voltage")
	assert_eq(Talent.ability_of(Talent.AILLAMENT), Attribute.ELECTRONICA,
		"Aïllament ha d'anar lligat a Electrònica")


# --- Punts de talent ----------------------------------------------------------

func test_talent_levels_are_one_and_primes() -> void:
	for level in [1, 2, 3, 5, 7, 11, 13, 17, 19, 23, 29]:
		assert_true(CharacterStats.is_talent_level(level), "El nivell %d és primer" % level)
	for level in [0, 4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22, 24, 25, 26, 27, 28, 30]:
		assert_false(CharacterStats.is_talent_level(level), "El nivell %d no és primer" % level)


func test_talent_points_for_level_counts_primes() -> void:
	assert_eq(CharacterStats.talent_points_for_level(1), 1)
	assert_eq(CharacterStats.talent_points_for_level(3), 3)
	assert_eq(CharacterStats.talent_points_for_level(7), 5)
	assert_eq(CharacterStats.talent_points_for_level(11), 6)


func test_new_character_starts_with_point_and_prime_levels_award_more() -> void:
	var stats := CharacterStats.new()
	assert_eq(stats.talent_points, 1, "El nivell 1 dóna el punt inicial")
	var expected := [2, 3, 3, 4]
	for i in expected.size():
		stats.gain_xp(stats.xp_to_next_level())
		assert_eq(stats.talent_points, expected[i],
			"En arribar al nivell %d els punts de talent han de ser %d" % [i + 2, expected[i]])


func test_spending_and_learning_talent() -> void:
	var stats := CharacterStats.new()
	assert_true(stats.spend_talent_points(1), "Hi ha d'haver un punt per gastar")
	assert_eq(stats.talent_points, 0)
	assert_false(stats.spend_talent_points(1), "No es pot gastar un punt que no hi és")


func test_learn_talent_spends_point_and_cannot_repeat() -> void:
	assert_true(_learn(Talent.TIRADOR), "Amb 1 punt i Plom 0 s'ha de poder aprendre Tirador")
	assert_true(GameState.has_talent(Talent.TIRADOR))
	assert_eq(GameState.stats.talent_points, 0, "Aprendre consumeix el punt")
	assert_false(GameState.can_learn_talent(Talent.TIRADOR), "No es pot aprendre dues vegades")
	assert_false(GameState.learn_talent(Talent.TIRADOR), "Repetir el talent ha de fallar")
	assert_false(GameState.learn_talent(&"talent_inexistent"), "Un talent desconegut no és vàlid")


func test_new_character_resets_talents() -> void:
	assert_true(_learn(Talent.PELL_DURA))
	GameState.start_new_character("Altre", GameState.GENDER_MALE, {})
	assert_false(GameState.has_talent(Talent.PELL_DURA), "Un personatge nou no conserva talents")
	assert_eq(GameState.stats.talent_points, 1, "Torna a tenir el punt inicial")


# --- Efectes ------------------------------------------------------------------

func test_pell_dura_increases_max_hp() -> void:
	var before := GameState.health.max_hp()
	assert_true(_learn(Talent.PELL_DURA))
	assert_true(absf(GameState.health.max_hp() - (before + Talent.MAX_HP_BONUS)) < 0.001,
		"Pell dura ha d'afegir 10 PV màxims")
	assert_true(absf(GameState.health.current_hp() - GameState.health.max_hp()) < 0.001,
		"Els PV actuals han de pujar amb el màxim")


func test_offensive_talents_scale_damage() -> void:
	GameState.stats.talent_points = 3
	assert_true(GameState.learn_talent(Talent.TIRADOR))
	assert_true(GameState.learn_talent(Talent.POLVORA_BRUTA))
	assert_true(GameState.learn_talent(Talent.SOBRECARREGA))
	assert_true(absf(GameState.attack_talent_multiplier(Attribute.PLOM) - 1.1) < 0.001)
	assert_true(absf(GameState.attack_talent_multiplier(Attribute.ROVELL) - 1.1) < 0.001)
	assert_true(absf(GameState.attack_talent_multiplier(Attribute.VOLTAGE) - 1.1) < 0.001)
	assert_eq(GameState.attack_talent_multiplier(Attribute.VIOLENCIA), 1.0,
		"La Violència no té talent ofensiu bàsic")


func test_aillament_reduces_voltage_damage() -> void:
	GameState.stats.set_attribute(Attribute.VOLTAGE, 0)
	assert_true(_learn(Talent.AILLAMENT))
	var applied := GameState.take_damage(Attribute.VOLTAGE, 100.0)
	assert_true(absf(applied - 85.0) < 0.001,
		"Aïllament ha de reduir un 15% el mal de Voltage")


func test_guardia_ferma_reduces_ranged_damage_while_blocking() -> void:
	for attr in Attribute.DAMAGE_TYPES:
		GameState.stats.set_attribute(attr, 0)
	assert_true(_learn(Talent.GUARDIA_FERMA))
	GameState.blocking = true
	GameState.stamina.reset()
	var ranged := GameState.take_damage(Attribute.PLOM, 100.0)
	assert_true(absf(ranged - 75.0) < 0.001,
		"Bloquejant amb Guàrdia ferma, un tret de Plom ha de fer un 25% menys")
	assert_eq(GameState.take_damage(Attribute.VIOLENCIA, 100.0), 0.0,
		"El bloqueig continua aturant del tot els cops cos a cos")
	GameState.blocking = false


func test_last_stand_once_per_day() -> void:
	for attr in Attribute.DAMAGE_TYPES:
		GameState.stats.set_attribute(attr, 0)
	assert_true(_learn(Talent.ULTIM_ALE))
	var triggered: Array[StringName] = []
	var cb := func(id: StringName) -> void: triggered.append(id)
	GameState.talent_triggered.connect(cb)

	GameState.health.revive(0.01)
	GameState.take_damage(Attribute.VIOLENCIA, 100.0)
	assert_true(GameState.health.current_hp() >= 1.0, "Últim alè ha de deixar almenys 1 PV")
	assert_true(triggered.has(Talent.ULTIM_ALE), "Cal avisar que s'ha activat Últim alè")

	GameState.health.revive(1.0)
	GameState.take_damage(Attribute.VIOLENCIA, 1000.0)
	assert_true(GameState.is_dead(), "Últim alè només es pot usar un cop per dia")
	GameState.talent_triggered.disconnect(cb)


func test_manteniment_reduces_weapon_wear() -> void:
	var weapon := ItemDB.pistola_plom()
	GameState.inventory.force_add_item(weapon, 1)
	assert_true(_learn(Talent.MANTENIMENT))
	var before := GameState.inventory.durability_of(weapon)
	var after := WeaponDurability.wear_on_hit(weapon, GameState.wear_talent_multiplier())
	var expected := WeaponDurability.wear_cost(weapon) * (1.0 - Talent.WEAR_REDUCTION)
	assert_true(absf((before - after) - expected) < 0.001,
		"Manteniment ha de reduir un 15% el desgast de l'arma")


func test_regateig_improves_prices() -> void:
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	var def := ItemDB.pistola_plom()
	var buy_before := GameState.buy_price(def)
	var sell_before := GameState.sell_price(def)
	assert_true(_learn(Talent.REGATEIG))
	assert_true(GameState.buy_price(def) < buy_before, "Regateig ha de fer comprar més barat")
	assert_true(GameState.sell_price(def) > sell_before, "Regateig ha de fer vendre més car")
	assert_true(absf(GameState.market_buy_multiplier() - 0.95) < 0.001)
	assert_true(absf(GameState.market_sell_multiplier() - 1.05) < 0.001)


func test_veu_ferma_adds_authority_only_in_dialogue() -> void:
	GameState.stats.set_attribute(Attribute.AUTORITAT, 0)
	assert_true(_learn(Talent.VEU_FERMA))
	assert_eq(GameState.get_attribute(Attribute.AUTORITAT), 0,
		"Veu ferma no ha de modificar l'atribut real")
	assert_eq(GameState.get_dialogue_attribute(Attribute.AUTORITAT),
		Talent.AUTHORITY_DIALOGUE_BONUS, "En diàleg ha de sumar 10 d'Autoritat")
	assert_true(DialogueManager.check_condition({"attr": "autoritat", "min": 10}),
		"El control de diàleg de 10 d'Autoritat ha de passar")
	assert_false(DialogueManager.check_condition({"attr": "autoritat", "min": 11}),
		"El control de 11 encara ha de fallar")


func test_pas_silencios_reduces_crouched_detection() -> void:
	var dummy := CrouchDummy.new()
	track(dummy)
	dummy.crouched = true
	var enemy := Enemy.new()
	enemy.aggro_range = 10.0
	enemy._player = dummy
	Engine.get_main_loop().root.add_child(enemy)
	track(enemy)
	assert_true(_learn(Talent.PAS_SILENCIOS))
	var expected := 10.0 * Enemy.CROUCH_AGGRO_MULT * Talent.CROUCH_DETECTION_MULT
	assert_true(absf(enemy.effective_aggro_range() - expected) < 0.001,
		"Pas silenciós ha de reduir un 15% més la detecció ajupit")
	assert_contains(_read_text("res://scripts/npc_hostility.gd"), "crouch_sight_factor",
		"Els NPC també han d'aplicar Pas silenciós")


# --- Interfície ---------------------------------------------------------------

func test_character_tab_shows_only_active_talents() -> void:
	var screen := CharacterScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open()
	assert_eq(screen._active_tab, CharacterScreen.TAB_CHARACTER,
		"En obrir amb C s'ha de veure la pestanya PERSONATGE")
	assert_true(screen._tab_pages[CharacterScreen.TAB_CHARACTER].visible)
	assert_false(screen._tab_pages[CharacterScreen.TAB_TALENTS].visible)
	assert_true(screen._active_talents_empty.visible,
		"Sense talents apresos s'ha d'avisar que no n'hi ha cap d'actiu")
	for talent_id in Talent.ALL:
		assert_false(screen._active_talent_rows[talent_id].visible,
			"Un talent no après no ha de sortir com a actiu")
	GameState.stats.talent_points = 1
	screen._on_learn_talent(Talent.TIRADOR)
	assert_true(screen._active_talent_rows[Talent.TIRADOR].visible,
		"El talent après ha de sortir a la llista de talents actius")
	assert_false(screen._active_talents_empty.visible,
		"Amb un talent actiu ja no s'ha de mostrar el missatge buit")
	assert_false(screen._active_talent_rows[Talent.PELL_DURA].visible,
		"Només han de sortir els talents apresos")
	screen.set_tab(CharacterScreen.TAB_TALENTS)
	assert_true(screen._tab_pages[CharacterScreen.TAB_TALENTS].visible)
	assert_false(screen._tab_pages[CharacterScreen.TAB_CHARACTER].visible)
	screen.close()
	screen.open()
	assert_eq(screen._active_tab, CharacterScreen.TAB_CHARACTER,
		"En tornar a obrir C s'ha de tornar a la pestanya PERSONATGE")


func test_talent_tab_lists_all_talents_by_ability_and_can_learn() -> void:
	var screen := CharacterScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open()
	assert_true(screen._tab_buttons.has(CharacterScreen.TAB_CHARACTER), "Falta la pestanya PERSONATGE")
	assert_true(screen._tab_buttons.has(CharacterScreen.TAB_TALENTS), "Falta la pestanya TALENTS")
	assert_true(screen._talent_points_label != null, "Falta l'indicador de punts de talent")
	assert_eq(screen._talent_buttons.size(), Talent.ALL.size(),
		"La pestanya TALENTS ha de mostrar tots els talents")
	assert_eq(screen._talents_panel.ability_blocks.size(), Attribute.ALL.size(),
		"Hi ha d'haver un bloc per cadascuna de les 11 habilitats")
	for ability in Attribute.ALL:
		var block: Control = screen._talents_panel.ability_blocks[ability]
		assert_eq(screen._talents_panel.ability_value_labels[ability].text,
			str(GameState.get_attribute(ability)),
			"El bloc de %s ha de mostrar el valor actual de l'habilitat" % Attribute.display_name(ability))
		for talent_id in Talent.for_ability(ability):
			assert_true(block.find_child("Talent_" + String(talent_id), true, false) != null,
				"El talent %s ha d'anar dins del bloc de %s" % [talent_id, ability])

	screen.set_tab(CharacterScreen.TAB_TALENTS)
	GameState.stats.talent_points = 1
	screen._on_learn_talent(Talent.TIRADOR)
	assert_true(GameState.has_talent(Talent.TIRADOR), "El botó de talent ha d'aprendre'l")
	var btn: Button = screen._talent_buttons[Talent.TIRADOR]
	assert_eq(btn.text, "APRÈS", "El botó ha de quedar marcat com après")
	assert_true(btn.disabled, "Un talent après no es pot tornar a comprar")
	assert_eq(screen._talent_points_label.text, "PUNTS DE TALENT: 0",
		"Els punts de talent s'han d'actualitzar en aprendre'l")

	# El botó real de la pestanya TALENTS aprèn el talent i refresca la fitxa.
	GameState.stats.talent_points = 1
	screen._refresh()
	var pell_dura: Button = screen._talent_buttons[Talent.PELL_DURA]
	assert_false(pell_dura.disabled, "Amb punts, el botó APRENDRE ha d'estar actiu")
	pell_dura.pressed.emit()
	assert_true(GameState.has_talent(Talent.PELL_DURA), "Prémer APRENDRE ha d'aprendre el talent")
	assert_true(screen._active_talent_rows[Talent.PELL_DURA].visible,
		"El talent après també ha de sortir a la llista de talents actius")


func test_loading_screen_has_talent_tip() -> void:
	var found := false
	for tip in LoadingScreen.MECHANIC_TIPS:
		if String(tip).begins_with("TALENTS"):
			found = true
	assert_true(found, "La pantalla de càrrega ha de tenir un consell de talents")


func test_game_state_source_has_talent_signal() -> void:
	assert_contains(_read_text(GAME_STATE_SCRIPT), "signal talent_points_changed",
		"GameState ha de reemetre els canvis de punts de talent")


# --- Talents avançats i repartir-los de nou ----------------------------------

func _learn_advanced(id: StringName) -> void:
	GameState.stats.set_attribute(Talent.ability_of(id), Talent.ADVANCED_MIN)
	assert_true(_learn(id), "S'ha de poder aprendre %s" % id)


func test_every_ability_has_an_advanced_talent_that_asks_for_skill() -> void:
	for id in Talent.ADVANCED:
		GameState.stats.set_attribute(Talent.ability_of(id), Talent.ADVANCED_MIN - 1)
		assert_false(_learn(id), "%s demana habilitat" % id)
	for ability in Attribute.ALL:
		assert_eq(Talent.for_ability(ability).size(), 2, String(ability))


func test_advanced_talents_change_the_numbers() -> void:
	GameState.inventory.force_add_item(ItemDB.quitapenas(), 20)
	var cases := {
		Talent.SOLDADURA_FINA: func() -> float: return Crafting.recipe_output_count(&"bateria"),
		Talent.MA_RAPIDA: func() -> float: return -_player()._reload_duration_for(ItemDB.pistola_plom()),
		Talent.BONA_BENA: func() -> float: return GameState.healing_talent_multiplier(),
		Talent.ESTOMAC_DE_FERRO: func() -> float: return GameState.food_heal(ItemDB.filets()),
		Talent.ALE_LLARG: func() -> float: return -_player().heavy_cost(),
		Talent.A_CREMAROBA: func() -> float: return PlayerAttack.talent_power(Attribute.ROVELL, false, 3.0),
		Talent.CONDENSADOR: func() -> float: return GameState.free_shot_chance(ItemDB.arc_voltage()),
		Talent.COP_A_L_OMBRA: func() -> float: return PlayerAttack.talent_power(Attribute.PLOM, true, 3.0),
		Talent.CONTACTES: func() -> float:
			return ShopManager.sell_total(&"gasolinera", &"quitapenas", 20),
	}
	for id in cases:
		GameState.stats.set_attribute(Talent.ability_of(id), Talent.ADVANCED_MIN)
		var before: float = cases[id].call()
		_learn_advanced(id)
		assert_gt(float(cases[id].call()), before, "%s s'ha de notar" % id)
	assert_eq(PlayerAttack.talent_power(Attribute.ROVELL, false, 9.0), 1.0, "De lluny no")
	assert_eq(PlayerAttack.talent_power(Attribute.PLOM, false, 3.0), 1.0, "Sense sorpresa no")


func test_presence_scares_more() -> void:
	assert_false(Intimidation.new().try_intimidate(20, true, 0.2))
	_learn_advanced(Talent.PRESENCIA)
	assert_true(Intimidation.new().try_intimidate(20, true, 0.2))


func test_steady_hand_narrows_lead_weapons() -> void:
	var player = _player()
	var attack: PlayerAttack = PlayerAttack.new(player, null)
	var before := attack._spread(ItemDB.pistola_plom())
	var shotgun := attack._spread(ItemDB.escopeta_rovell())
	_learn_advanced(Talent.POLS_FERM)
	assert_true(attack._spread(ItemDB.pistola_plom()) < before)
	assert_eq(attack._spread(ItemDB.escopeta_rovell()), shotgun)


func test_respec_returns_the_points_for_a_price() -> void:
	assert_true(_learn(Talent.PELL_DURA))
	var hp := GameState.health.max_hp()
	GameState.inventory.spend_vaines(GameState.inventory.vaines)
	assert_false(GameState.respec_talents(), "Sense Vaines no")
	GameState.inventory.add_vaines(GameState.respec_cost())
	assert_true(GameState.respec_talents())
	assert_eq(GameState.inventory.vaines, 0)
	assert_eq(GameState.stats.talent_points, 1)
	assert_true(GameState.health.max_hp() < hp, "L'efecte també se'n va")
	assert_false(GameState.has_talent(Talent.PELL_DURA))
	assert_false(GameState.can_respec_talents(), "Sense talents no hi ha res a repartir")


func _player() -> Node:
	var player: Node = track(load("res://scripts/player.gd").new())
	return player
