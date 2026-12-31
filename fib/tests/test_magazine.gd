@tool
extends McpTestSuite
## Tests del carregador de les armes de foc: cada pistola/escopeta té una
## capacitat pròpia, el combat gasta bales, la [R] recarrega amb un temps i el
## HUD en mostra l'estat. Les variants de fabricació conserven el carregador.

const WEAPON_IDS: Array[StringName] = [
	&"pistola_plom",
	&"escopeta_rovell",
	&"bat_violencia",
	&"barra_ferro",
	&"arc_voltage",
	&"pistola_casolana",
	&"quitapenas",
]


func suite_name() -> String:
	return "magazine"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.reset_magazines()
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


# --- Dades de les armes ------------------------------------------------------

func test_firearms_have_a_magazine() -> void:
	var pistol := ItemDB.pistola_plom()
	var homemade := ItemDB.pistola_casolana()
	var shotgun := ItemDB.escopeta_rovell()
	assert_eq(pistol.magazine_size, 12, "La pistola de Plom té 12 bales")
	assert_eq(homemade.magazine_size, 5, "La pistola cassolana té 5 bales")
	assert_eq(shotgun.magazine_size, 6, "L'escopeta té 6 cartutxos")
	for def in [pistol, homemade, shotgun]:
		assert_true(def.has_magazine(), "%s ha de fer servir carregador" % def.id)
		assert_true(def.reload_time > 0.0, "%s ha de trigar a recarregar" % def.id)


func test_non_firearms_have_no_magazine() -> void:
	for id in WEAPON_IDS:
		var def := ItemDB.by_id(id)
		if def == null or def.magazine_size > 0:
			continue
		assert_false(def.has_magazine(), "%s no ha de fer servir carregador" % id)
		assert_eq(def.magazine_text(0), "—", "%s no mostra bales" % id)
	for item in ItemDB.all():
		if item.is_weapon():
			continue
		assert_eq(item.magazine_size, 0, "%s no pot tenir carregador" % item.id)


func test_reload_time_grows_with_the_caliber() -> void:
	var pistol := ItemDB.pistola_plom()
	var homemade := ItemDB.pistola_casolana()
	var shotgun := ItemDB.escopeta_rovell()
	assert_true(
		shotgun.reload_time > pistol.reload_time,
		"L'escopeta triga més a recarregar que la pistola"
	)
	assert_true(
		homemade.reload_time > pistol.reload_time,
		"La pistola cassolana triga més que la de Plom"
	)


func test_item_def_clamps_magazine_values() -> void:
	var def := ItemDef.create(
		&"arma_de_prova", "Arma de prova", ItemDef.Category.WEAPON,
		1.0, 1, 1, Attribute.PLOM, 1.0, 0.0, "", null, 10.0, false,
		0.0, 1.0, 0.0, -3, -1.0
	)
	assert_eq(def.magazine_size, 0, "Un carregador negatiu es limita a 0")
	assert_eq(def.reload_time, 0.0, "Un temps de recàrrega negatiu es limita a 0")
	assert_false(def.has_magazine(), "Sense bales no hi ha carregador")


# --- Estat del carregador ----------------------------------------------------

func test_magazine_starts_full_and_spends_rounds() -> void:
	var pistol := ItemDB.pistola_plom()
	assert_eq(GameState.rounds_in_magazine(pistol), 12, "L'arma comença carregada")
	assert_true(GameState.consume_round(pistol), "Amb bales es pot disparar")
	assert_eq(GameState.rounds_in_magazine(pistol), 11, "Cada tret gasta una bala")
	assert_true(GameState.consume_round(pistol))
	assert_true(GameState.consume_round(pistol))
	assert_eq(GameState.rounds_in_magazine(pistol), 9)
	GameState.fill_magazine(pistol)
	assert_eq(GameState.rounds_in_magazine(pistol), 12, "Recarregar omple el carregador")


func test_empty_magazine_blocks_shots() -> void:
	var homemade := ItemDB.pistola_casolana()
	for i in range(homemade.magazine_size):
		assert_true(GameState.consume_round(homemade), "Queden bales (%d)" % i)
	assert_eq(GameState.rounds_in_magazine(homemade), 0, "El carregador queda buit")
	assert_false(GameState.consume_round(homemade), "Amb el carregador buit no es dispara")
	assert_eq(GameState.rounds_in_magazine(homemade), 0)


func test_each_weapon_has_its_own_magazine() -> void:
	var pistol := ItemDB.pistola_plom()
	var homemade := ItemDB.pistola_casolana()
	GameState.consume_round(pistol)
	assert_eq(GameState.rounds_in_magazine(pistol), 11)
	assert_eq(
		GameState.rounds_in_magazine(homemade), 5,
		"Gastar bales d'una arma no afecta les altres"
	)


func test_two_pistols_do_not_share_the_magazine() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.add_item(pistol, 1)
	GameState.inventory.add_item(pistol, 1)
	var first := GameState.inventory.uid_at(0)
	var second := GameState.inventory.uid_at(1)
	assert_true(GameState.equip(pistol, first))
	for i in range(5):
		GameState.consume_round(pistol)
	assert_eq(GameState.rounds_in_magazine(pistol), 7)
	assert_true(GameState.equip(pistol, second))
	assert_eq(GameState.rounds_in_magazine(pistol), 12, "L'altra pistola segueix carregada")
	assert_eq(GameState.rounds_in_magazine(pistol, first), 7, "La primera recorda les seves bales")
	# Es desa i es recupera per exemplar.
	var data := JSON.parse_string(JSON.stringify(GameState.to_save_data())) as Dictionary
	GameState.reset_magazines()
	GameState.restore_from_save_data(data)
	assert_eq(GameState.rounds_in_magazine(pistol, first), 7, "El carregador es desa amb l'arma")
	assert_eq(GameState.rounds_in_magazine(pistol, second), 12)


## Deixar una arma buida i tornar-la a agafar no la pot recarregar gratis.
func test_dropping_a_weapon_does_not_refill_it() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.add_item(pistol, 1)
	assert_true(GameState.equip(pistol))
	for i in range(12):
		GameState.consume_round(pistol)
	GameState.inventory.remove_item(pistol, 1)
	GameState.inventory.add_item(pistol, 1)
	assert_true(GameState.equip(pistol))
	assert_eq(GameState.rounds_in_magazine(pistol), 0, "L'arma torna tan buida com va marxar")
	GameState.inventory.add_item(pistol, 1)
	assert_eq(GameState.rounds_in_magazine(pistol, GameState.inventory.uid_at(1)), 12,
		"Una pistola diferent arriba carregada")


func test_old_saves_keep_the_magazine() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.add_item(pistol, 1)
	var store := MagazineStore.new()
	store.restore({"pistola_plom": 4}, GameState.inventory)
	assert_eq(store.rounds(pistol, GameState.inventory.uid_at(0)), 4)


func test_reload_waits_while_a_menu_is_open() -> void:
	var player = preload("res://scripts/player.gd").new()
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.add_item(pistol, 1)
	GameState.inventory.add_item(ItemDB.municio_plom(), 20)
	assert_true(GameState.equip(pistol.id))
	GameState.consume_round(pistol)
	player._try_reload()
	GameState.push_modal(&"prova")
	player._update_reload(10.0)
	assert_true(player._reloading, "Amb l'inventari obert no s'acaba de recarregar")
	assert_eq(GameState.rounds_in_magazine(pistol), 11)
	GameState.clear_modals()
	player._update_reload(10.0)
	assert_eq(GameState.rounds_in_magazine(pistol), 12, "En tancar-lo, continua")
	player.free()


func test_reset_magazines_refills_everything() -> void:
	var pistol := ItemDB.pistola_plom()
	GameState.consume_round(pistol)
	GameState.consume_round(pistol)
	GameState.reset_magazines()
	assert_eq(
		GameState.rounds_in_magazine(pistol), 12,
		"Un personatge nou torna a trobar les armes carregades"
	)


func test_equipping_a_firearm_notifies_the_hud() -> void:
	var seen: Array = []
	var capture := func(current: int, maximum: int) -> void:
		seen.append([current, maximum])
	GameState.ammo_changed.connect(capture)
	GameState.inventory.add_item(ItemDB.pistola_plom(), 1)
	assert_true(GameState.equip(&"pistola_plom"), "La pistola s'ha d'equipar")
	GameState.ammo_changed.disconnect(capture)
	assert_false(seen.is_empty(), "Equipar una arma de foc ha d'avisar el HUD")
	if not seen.is_empty():
		assert_eq(seen[-1], [12, 12], "El HUD ha de rebre bales actuals i màxim")


# --- Fabricació i interfície -------------------------------------------------

func test_crafting_keeps_the_magazine() -> void:
	var base := ItemDB.pistola_plom()
	var variant := Crafting.make_modified_def(base, [&"mira_pistola"])
	assert_true(variant != null, "La millora ha de generar una variant")
	if variant != null:
		assert_eq(variant.magazine_size, base.magazine_size,
			"La variant conserva la capacitat del carregador")
		assert_true(
			absf(variant.reload_time - base.reload_time) < 0.0001,
			"La variant conserva el temps de recàrrega"
		)
		var copy := Crafting._copy_def(variant)
		assert_eq(copy.magazine_size, base.magazine_size,
			"Les còpies conserven el carregador")
		assert_true(absf(copy.reload_time - base.reload_time) < 0.0001)


func test_player_reload_takes_time() -> void:
	var player = preload("res://scripts/player.gd").new()
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.add_item(pistol, 1)
	GameState.inventory.add_item(ItemDB.municio_plom(), 20)
	assert_true(GameState.equip(pistol.id), "La pistola s'ha d'equipar")
	assert_true(GameState.consume_round(pistol), "Un tret abans de recarregar")
	assert_eq(GameState.rounds_in_magazine(pistol), 11)
	player._try_reload()
	assert_true(player._reloading, "Amb el carregador a mitges s'ha de recarregar")
	assert_true(player._reload_timer > 0.0, "La recàrrega ha de durar un temps")
	# A mig camí encara no hi ha bales noves.
	player._update_reload(player._reload_timer * 0.5)
	assert_true(player._reloading, "A mig camí encara s'està recarregant")
	assert_eq(GameState.rounds_in_magazine(pistol), 11, "No s'omple fins al final")
	player._update_reload(5.0)
	assert_false(player._reloading, "En acabar el temps la recàrrega s'atura")
	assert_eq(GameState.rounds_in_magazine(pistol), 12, "El carregador queda ple")
	# Amb el carregador ple no es pot tornar a recarregar.
	player._try_reload()
	assert_false(player._reloading, "Amb el carregador ple no cal recarregar")
	player.free()


func test_changing_weapon_cancels_the_reload() -> void:
	var player = preload("res://scripts/player.gd").new()
	var pistol := ItemDB.pistola_plom()
	var homemade := ItemDB.pistola_casolana()
	GameState.inventory.add_item(pistol, 1)
	GameState.inventory.add_item(homemade, 1)
	GameState.inventory.add_item(ItemDB.municio_plom(), 20)
	assert_true(GameState.equip(pistol.id))
	GameState.consume_round(pistol)
	player._try_reload()
	assert_true(player._reloading)
	# El senyal `equipment_changed` crida aquest mètode al jugador real.
	player._on_equipment_changed(GameState.SLOT_WEAPON, homemade.id)
	assert_false(player._reloading, "Canviar d'arma cancel·la la recàrrega")
	player._update_reload(5.0)
	assert_eq(
		GameState.rounds_in_magazine(pistol), 11,
		"Una recàrrega cancel·lada no omple el carregador"
	)
	player.free()


func test_player_reloads_with_r_and_hud_shows_the_rounds() -> void:
	var player_text := _read_text("res://scripts/player.gd")
	assert_contains(player_text, "consume_round", "El jugador gasta bales en disparar")
	assert_contains(player_text, "_try_reload", "El jugador ha de poder recarregar")
	assert_contains(player_text, "reload_from_inventory", "Recarregar omple el carregador")
	assert_contains(player_text, "\"reload\"", "La recàrrega ha de ser una acció d'entrada")
	var project := _read_text("res://project.godot")
	assert_contains(project, "reload={", "L'InputMap ha de definir l'acció reload")
	var hud_text := _read_text("res://scripts/hud.gd")
	assert_contains(hud_text, "spare_rounds", "El HUD ha de mostrar les bales que queden")
	assert_contains(hud_text, "RECARREGANT", "El HUD ha d'avisar mentre es recarrega")
	assert_contains(hud_text, "ammo_changed", "El HUD escolta els canvis de carregador")
	var inventory_text := _read_text("res://scripts/inventory_screen.gd")
	assert_contains(inventory_text, "Carregador:", "L'inventari mostra el carregador")


# --- Munició real ------------------------------------------------------------

func test_reload_spends_the_ammo_you_carry() -> void:
	var player = preload("res://scripts/player.gd").new()
	var pistol := ItemDB.pistola_plom()
	GameState.inventory.add_item(pistol, 1)
	GameState.inventory.add_item(ItemDB.municio_plom(), 5)
	assert_true(GameState.equip(pistol))
	for i in range(8):
		GameState.consume_round(pistol)
	player._try_reload()
	player._update_reload(10.0)
	assert_eq(GameState.rounds_in_magazine(pistol), 9, "4 que quedaven + 5 de la motxilla")
	assert_eq(GameState.spare_rounds(pistol), 0, "Les bales surten de la motxilla")
	var warned := [false]
	var on_out := func() -> void: warned[0] = true
	GameState.out_of_ammo.connect(on_out)
	player._try_reload()
	GameState.out_of_ammo.disconnect(on_out)
	assert_false(player._reloading, "Sense bales no es pot recarregar")
	assert_true(warned[0], "S'ha d'avisar que no queda munició")
	player.free()


func test_each_firearm_uses_its_own_ammo() -> void:
	assert_eq(Combat.ammo_id(ItemDB.pistola_plom()), &"municio_plom")
	assert_eq(Combat.ammo_id(ItemDB.pistola_casolana()), &"municio_plom")
	assert_eq(Combat.ammo_id(ItemDB.escopeta_rovell()), &"municio_escopeta")
	assert_eq(Combat.ammo_id(ItemDB.bat_violencia()), &"")
	var variant := Crafting.make_modified_def(ItemDB.pistola_plom(), [&"mira_pistola"])
	assert_eq(Combat.ammo_id(variant), &"municio_plom", "Una millora no canvia el calibre")


## Amb munició real n'hi ha d'haver prou: qui ven bales n'ha de tenir com a
## mínim per a un parell de carregadors, i el botí les dona a grapats.
func test_there_is_enough_ammo_in_the_world() -> void:
	for vendor in ShopManager.VENDORS.keys():
		var catalog: Dictionary = ShopManager.VENDORS[vendor]["catalog"]
		if catalog.has("municio_plom"):
			assert_true(int(catalog["municio_plom"]) >= 24, "%s ven poques bales" % vendor)
		if catalog.has("municio_escopeta"):
			assert_true(int(catalog["municio_escopeta"]) >= 12, "%s ven pocs cartutxos" % vendor)
	var entries := LootContainer.generate_entries([&"municio_plom"], 1, 1, 1, 1)
	assert_eq(int(entries[0]["count"]), 4, "Les bales es troben a grapats")


func test_the_arc_spends_batteries() -> void:
	GameState.stats.set_attribute(Attribute.VOLTAGE, 0)
	var player = preload("res://scripts/player.gd").new()
	var arc := ItemDB.arc_voltage()
	GameState.inventory.add_item(arc, 1)
	GameState.inventory.add_item(ItemDB.bateria(), 3)
	assert_true(GameState.equip(arc))
	assert_eq(Combat.ammo_id(arc), &"bateria", "L'arc gasta bateries")
	assert_eq(GameState.rounds_in_magazine(arc), 8)
	assert_eq(GameState.spare_rounds(arc), 12, "Cada bateria dona quatre trets")
	for i in range(3):
		assert_true(GameState.consume_round(arc))
	player._try_reload()
	assert_false(player._reloading, "Una bateria que no hi cap sencera no es gasta")
	GameState.consume_round(arc)
	player._try_reload()
	player._update_reload(10.0)
	assert_eq(GameState.rounds_in_magazine(arc), 8, "Amb quatre trets de menys, n'hi va una")
	assert_eq(GameState.inventory.count_of(&"bateria"), 2)
	for i in range(8):
		GameState.consume_round(arc)
	assert_false(GameState.consume_round(arc), "Descarregat, no dispara")
	player._try_reload()
	player._update_reload(10.0)
	assert_eq(GameState.rounds_in_magazine(arc), 8)
	assert_eq(GameState.inventory.count_of(&"bateria"), 0, "Buit, se n'enduu dues")
	var variant := Crafting.make_modified_def(arc, [&"bobina_sobrecarrega"])
	assert_eq(Combat.ammo_id(variant), &"bateria", "La bobina no en canvia la munició")
	assert_eq(variant.magazine_size, 8)
	player.free()
