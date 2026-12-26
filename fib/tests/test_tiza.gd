@tool
extends McpTestSuite
## Proves dels efectes de la Dosi de Tiza: dues fases (eufòria i baixada),
## multiplicadors de moviment/atac cos a cos/recàrrega, visió borrosa
## intermitent, cancel·lació de la baixada en tornar-se a drogar, HUD, guardat
## i reinici amb personatge nou.

const TizaEffectsScript := preload("res://scripts/tiza_effects.gd")


func suite_name() -> String:
	return "tiza"


func setup() -> void:
	GameState.start_new_character("Prova Tiza", GameState.GENDER_MALE, {})
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 100.0
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func _give(id: StringName, count: int) -> void:
	var def := ItemDB.by_id(id)
	assert_true(def != null, "L'objecte %s ha d'existir" % id)
	if def != null:
		GameState.inventory.force_add_item(def, count)


func _near(a: float, b: float, eps: float = 0.001) -> bool:
	return absf(a - b) <= eps


# --- Objecte i consum --------------------------------------------------------

func test_tiza_is_a_usable_consumable() -> void:
	var def := ItemDB.tiza()
	assert_true(def != null, "La Tiza ha d'existir")
	if def == null:
		return
	assert_eq(def.id, &"tiza")
	assert_eq(def.category, ItemDef.Category.CONSUMABLE,
		"La Tiza s'ha de poder usar des de l'inventari")
	assert_true(def.is_consumable(), "La Tiza ha de ser un consumible")
	assert_true(def.is_stackable(), "Les dosis de Tiza s'apilen")
	assert_eq(def.heal_amount, 0.0, "La Tiza no cura PV")
	assert_true(def.icon != null, "La Tiza ha de tenir icona")
	assert_contains(def.description, "baixada", "La descripció ha d'explicar la baixada")


func test_consuming_tiza_starts_high_phase_and_removes_one() -> void:
	_give(&"tiza", 2)
	var phases: Array[int] = []
	var capture := func(phase: int) -> void:
		phases.append(phase)
	GameState.tiza_phase_changed.connect(capture)
	var healed := GameState.use_item(&"tiza")
	GameState.tiza_phase_changed.disconnect(capture)
	assert_eq(healed, 0.0, "Usar Tiza no cura PV")
	assert_eq(GameState.inventory.count_of(&"tiza"), 1, "S'ha de consumir una dosi")
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.HIGH,
		"Consumir Tiza ha d'iniciar l'eufòria")
	assert_true(_near(GameState.tiza_time_left(), TizaEffectsScript.HIGH_DURATION),
		"L'eufòria ha de durar els segons configurats")
	assert_true(phases.has(TizaEffectsScript.Phase.HIGH),
		"El senyal de canvi de fase ha d'avisar de l'eufòria")
	assert_true(GameState.tiza_move_speed_multiplier() > 1.0,
		"L'eufòria ha d'augmentar la velocitat de moviment")
	assert_true(GameState.tiza_melee_speed_multiplier() > 1.0,
		"L'eufòria ha d'accelerar l'atac cos a cos")
	assert_true(GameState.tiza_reload_speed_multiplier() > 1.0,
		"L'eufòria ha d'accelerar la recàrrega")
	assert_eq(GameState.tiza_blur_strength(), 0.0,
		"Durant l'eufòria la vista no ha de ser borrosa")


func test_high_phase_falls_to_crash_and_then_ends() -> void:
	_give(&"tiza", 1)
	GameState.use_item(&"tiza")
	var phases: Array[int] = []
	var capture := func(phase: int) -> void:
		phases.append(phase)
	GameState.tiza_phase_changed.connect(capture)
	GameState.advance_tiza_effects(TizaEffectsScript.HIGH_DURATION - 1.0)
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.HIGH,
		"Abans que acabi el temps encara és eufòria")
	GameState.advance_tiza_effects(2.0)
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.CRASH,
		"En acabar l'eufòria comença la baixada")
	assert_true(_near(GameState.tiza_time_left(), TizaEffectsScript.CRASH_DURATION - 1.0),
		"La baixada ha de durar els segons configurats")
	assert_true(GameState.tiza_move_speed_multiplier() < 1.0,
		"La baixada ha de frenar el moviment")
	assert_true(GameState.tiza_melee_speed_multiplier() < 1.0,
		"La baixada ha d'alentir l'atac cos a cos")
	assert_true(GameState.tiza_reload_speed_multiplier() < 1.0,
		"La baixada ha d'alentir la recàrrega")
	GameState.advance_tiza_effects(TizaEffectsScript.CRASH_DURATION)
	GameState.tiza_phase_changed.disconnect(capture)
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.NONE,
		"En acabar la baixada l'efecte desapareix")
	assert_eq(GameState.tiza_move_speed_multiplier(), 1.0)
	assert_eq(GameState.tiza_melee_speed_multiplier(), 1.0)
	assert_eq(GameState.tiza_reload_speed_multiplier(), 1.0)
	assert_true(phases.has(TizaEffectsScript.Phase.CRASH), "S'ha d'avisar de la baixada")
	assert_true(phases.has(TizaEffectsScript.Phase.NONE), "S'ha d'avisar del final de l'efecte")


func test_redosing_during_crash_cancels_negative_effects() -> void:
	_give(&"tiza", 2)
	GameState.use_item(&"tiza")
	GameState.advance_tiza_effects(TizaEffectsScript.HIGH_DURATION)
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.CRASH)
	# Avancem fins al mig d'un episodi borrós de la baixada.
	GameState.advance_tiza_effects(
		TizaEffectsScript.BLUR_PULSE_START + TizaEffectsScript.BLUR_PULSE_DURATION * 0.5
	)
	assert_true(GameState.tiza_blur_strength() > 0.0,
		"Durant la baixada hi ha d'haver estones de vista borrosa")
	assert_true(GameState.tiza_move_speed_multiplier() < 1.0)
	assert_eq(GameState.inventory.count_of(&"tiza"), 1)

	assert_eq(GameState.use_item(&"tiza"), 0.0)
	assert_eq(GameState.inventory.count_of(&"tiza"), 0,
		"Tornar-se a drogar gasta una altra dosi")
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.HIGH,
		"Tornar-se a drogar cancel·la la baixada i torna a l'eufòria")
	assert_true(_near(GameState.tiza_time_left(), TizaEffectsScript.HIGH_DURATION),
		"L'eufòria torna a durar el màxim")
	assert_true(GameState.tiza_move_speed_multiplier() > 1.0,
		"Els efectes negatius queden cancel·lats")
	assert_eq(GameState.tiza_blur_strength(), 0.0,
		"La vista torna a ser nítida en cancel·lar la baixada")


func test_blur_appears_in_short_pulses_only_during_crash() -> void:
	_give(&"tiza", 1)
	GameState.use_item(&"tiza")
	assert_eq(GameState.tiza_blur_strength(), 0.0)
	GameState.advance_tiza_effects(TizaEffectsScript.HIGH_DURATION)
	assert_true(_near(GameState.tiza_time_left(), TizaEffectsScript.CRASH_DURATION))
	# Just a l'inici de la baixada encara no toca l'episodi borrós.
	assert_eq(GameState.tiza_blur_strength(), 0.0,
		"A l'inici de la baixada la vista encara és nítida")
	GameState.advance_tiza_effects(
		TizaEffectsScript.BLUR_PULSE_START + TizaEffectsScript.BLUR_PULSE_DURATION * 0.5
	)
	var peak := GameState.tiza_blur_strength()
	assert_true(peak > 0.0, "Hi ha d'haver un episodi borrós")
	assert_true(peak <= TizaEffectsScript.BLUR_MAX_STRENGTH + 0.001,
		"El borrós de la Tiza ha de ser lleuger, no el de l'alcohol")
	# Passat l'episodi torna a ser nítida fins al següent cicle.
	GameState.advance_tiza_effects(TizaEffectsScript.BLUR_PULSE_DURATION * 0.5 + 0.1)
	assert_eq(GameState.tiza_blur_strength(), 0.0,
		"El borrós ha de desaparèixer entre episodis")
	# Al cicle següent torna a aparèixer.
	var until_next_peak := TizaEffectsScript.BLUR_INTERVAL \
		+ TizaEffectsScript.BLUR_PULSE_DURATION * 0.5 \
		- TizaEffectsScript.BLUR_PULSE_DURATION - 0.1
	GameState.advance_tiza_effects(until_next_peak)
	assert_true(GameState.tiza_blur_strength() > 0.0,
		"El borrós ha de tornar de tant en quant")


# --- Integració amb el jugador ----------------------------------------------

func test_player_uses_tiza_multipliers_for_movement_melee_and_reload() -> void:
	var player = load("res://scripts/player.gd").new()
	var bat := ItemDB.bat_violencia()
	var pistol := ItemDB.pistola_plom()
	var base_walk: float = player._move_speed_value(false)
	var base_bat: float = player._attack_cooldown_for(bat)
	var base_pistol_cd: float = player._attack_cooldown_for(pistol)
	var base_reload: float = player._reload_duration_for(pistol)

	_give(&"tiza", 2)
	GameState.use_item(&"tiza")
	assert_true(player._move_speed_value(false) > base_walk,
		"L'eufòria ha de moure el jugador més de pressa")
	assert_true(player._attack_cooldown_for(bat) < base_bat,
		"L'eufòria ha de reduir el temps entre cops cos a cos")
	assert_true(player._reload_duration_for(pistol) < base_reload,
		"L'eufòria ha de reduir la recàrrega de les armes a distància")
	assert_true(_near(player._attack_cooldown_for(pistol), base_pistol_cd),
		"L'eufòria no ha de canviar la cadència de tir a distància, només la recàrrega")
	assert_true(_near(player._reload_duration_for(pistol),
		pistol.reload_time / TizaEffectsScript.HIGH_RELOAD_SPEED_MULT))

	GameState.advance_tiza_effects(TizaEffectsScript.HIGH_DURATION)
	assert_true(player._move_speed_value(false) < base_walk,
		"La baixada ha de frenar el moviment")
	assert_true(player._attack_cooldown_for(bat) > base_bat,
		"La baixada ha d'allargar el temps entre cops")
	assert_true(player._reload_duration_for(pistol) > base_reload,
		"La baixada ha d'allargar la recàrrega")

	GameState.use_item(&"tiza")
	assert_true(player._move_speed_value(false) > base_walk,
		"Tornar-se a drogar recupera els bonus")
	player.free()


# --- HUD, guardat i reinici --------------------------------------------------

func test_hud_shows_tiza_status_and_blur_pulse() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	tree.root.add_child(hud)
	track(hud)
	_give(&"tiza", 1)
	GameState.use_item(&"tiza")
	hud._refresh_tiza_visuals()
	assert_true(hud._tiza_label.visible, "El HUD ha de mostrar l'estat de la Tiza")
	assert_contains(hud._tiza_label.text, "EUFÒRIA")
	assert_false(hud._blur_rect.visible, "Durant l'eufòria no hi ha borrós")

	GameState.advance_tiza_effects(TizaEffectsScript.HIGH_DURATION)
	hud._refresh_tiza_visuals()
	assert_contains(hud._tiza_label.text, "BAIXADA",
		"El HUD ha de mostrar la baixada")
	assert_false(hud._blur_rect.visible,
		"La vista encara no és borrosa just en començar la baixada")
	GameState.advance_tiza_effects(
		TizaEffectsScript.BLUR_PULSE_START + TizaEffectsScript.BLUR_PULSE_DURATION * 0.5
	)
	hud._refresh_tiza_visuals()
	assert_true(hud._blur_rect.visible, "Durant l'episodi borrós s'ha de mostrar el shader")
	var amount: float = hud._blur_mat.get_shader_parameter("blur_amount")
	assert_true(amount > 0.0 and amount <= TizaEffectsScript.BLUR_MAX_STRENGTH + 0.001,
		"El borrós de la Tiza ha de ser lleuger")

	GameState.advance_tiza_effects(TizaEffectsScript.CRASH_DURATION)
	hud._refresh_tiza_visuals()
	assert_false(hud._tiza_label.visible, "En acabar l'efecte l'indicador s'amaga")
	assert_false(hud._blur_rect.visible, "En acabar l'efecte el borrós s'amaga")
	tree.root.remove_child(hud)
	hud.queue_free()


func test_tiza_state_is_saved_and_restored_with_the_character() -> void:
	_give(&"tiza", 1)
	GameState.use_item(&"tiza")
	GameState.advance_tiza_effects(45.0)
	var data := GameState.to_save_data()
	GameState.start_new_character("Altre", GameState.GENDER_FEMALE, {})
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.NONE,
		"Un personatge nou comença sense efectes de Tiza")
	assert_true(GameState.restore_from_save_data(data), "S'ha de poder carregar la partida")
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.HIGH,
		"La fase de la Tiza s'ha de restaurar")
	assert_true(_near(GameState.tiza_time_left(),
		TizaEffectsScript.HIGH_DURATION - 45.0, 0.01),
		"El temps restant de la Tiza s'ha de restaurar")


func test_new_character_and_loading_tip_are_wired() -> void:
	_give(&"tiza", 1)
	GameState.use_item(&"tiza")
	GameState.clear_dead_enemies()
	assert_eq(GameState.tiza_phase(), TizaEffectsScript.Phase.NONE,
		"Netejar l'estat de món reinicia també els efectes de la Tiza")
	var loading_text := FileAccess.get_file_as_string("res://scripts/loading_screen.gd")
	assert_contains(loading_text, "TIZA", "La pantalla de càrrega ha de tenir un consell sobre la Tiza")
