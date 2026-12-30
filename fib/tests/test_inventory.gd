@tool
extends McpTestSuite
## Tests del sistema d'inventari, objectes, Vaines i preus del Mercat negre.


func suite_name() -> String:
	return "inventory"


# --- Objectes (ItemDef) ------------------------------------------------------

func test_item_def_fields_and_helpers() -> void:
	var w: ItemDef = ItemDB.pistola_plom()
	assert_eq(w.id, &"pistola_plom")
	assert_eq(w.category, ItemDef.Category.WEAPON)
	assert_true(w.is_weapon())
	assert_false(w.is_stackable(), "Les armes no llançables són úniques (max_stack 1)")
	assert_eq(w.damage_type, Attribute.PLOM)
	assert_eq(w.total_weight(3), w.weight * 3.0)

	var med: ItemDef = ItemDB.banda_medicinal()
	assert_true(med.is_consumable())
	assert_true(med.is_stackable(), "Els consumibles s'apilen")
	assert_gt(med.heal_amount, 0.0)


func test_first_aid_kit_stats_icons_and_heal() -> void:
	var kit: ItemDef = ItemDB.kit_primers_auxilis()
	assert_eq(kit.id, &"kit_primers_auxilis")
	assert_eq(kit.display_name, "Kit de primers auxilis")
	assert_true(kit.is_consumable())
	assert_true(kit.is_stackable(), "El kit de primers auxilis s'apila")
	assert_eq(kit.heal_amount, 80.0, "El kit ha de curar 80 PV")
	assert_eq(kit.base_value, 100, "El kit ha de valer 100 Vaines")
	assert_true(kit.icon != null, "El kit ha de tenir icona")
	var banda: ItemDef = ItemDB.banda_medicinal()
	assert_true(banda.icon != null, "La banda ha de tenir icona")
	assert_true(kit.icon.resource_path.ends_with("FirstAid1.png"),
		"L'antiga icona de les bandes passa al kit de primers auxilis")
	assert_true(banda.icon.resource_path.ends_with("Sheet1.png"),
		"Les bandes passen a la icona Sheet1 de Doomsday")
	assert_eq(ItemDB.by_id(&"medkit").id, &"kit_primers_auxilis",
		"L'àlies medkit ha d'apuntar al kit de primers auxilis")
	var gs := _make_state()
	gs.stats.set_attribute(Attribute.MEDICINA, 0)
	gs.stats.set_attribute(Attribute.SUPERVIVENCIA, 100)
	gs.health.revive(1.0)
	gs.health.set_current_hp(10.0)
	gs.inventory.add_item(kit, 1)
	var healed := gs.use_item(kit)
	assert_true(absf(healed - 80.0) < 0.01, "Usar el kit ha de curar 80 PV")
	assert_eq(gs.inventory.count_of(kit), 0, "Usar el kit el consumeix")


func test_iron_bar_is_a_basic_violence_weapon() -> void:
	var bar: ItemDef = ItemDB.barra_ferro()
	assert_eq(bar.id, &"barra_ferro")
	assert_eq(bar.display_name, "Barra de ferro")
	assert_eq(bar.category, ItemDef.Category.WEAPON)
	assert_eq(bar.damage_type, Attribute.VIOLENCIA)
	assert_true(Combat.is_melee(bar), "La barra de ferro és una arma cos a cos")
	assert_true(bar.base_damage > Combat.UNARMED_BASE_DAMAGE,
		"La barra de ferro fa una mica més de mal que els punys")
	assert_true(bar.base_damage < ItemDB.bat_violencia().base_damage,
		"La barra de ferro és molt més dèbil que el bat")
	assert_true(bar.icon != null, "La barra de ferro ha de tenir icona")
	assert_true(ItemDB.by_id(&"barra_ferro") != null, "Es pot buscar per id")


func test_sample_db_covers_all_damage_types() -> void:
	var seen: Dictionary = {}
	for item in ItemDB.all():
		if item.is_weapon():
			seen[item.damage_type] = true
	for t in Attribute.DAMAGE_TYPES:
		assert_true(seen.has(t), "Hi ha una arma de tipus %s" % t)


func test_all_items_have_icon() -> void:
	for item in ItemDB.all():
		assert_true(item.icon != null, "%s ha de tenir icona" % item.id)


func test_loot_items_have_value_and_icon() -> void:
	for id in [&"ferralla", &"cargols", &"municio_escopeta", &"bateria", &"plastic", &"cuir"]:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "Existeix l'objecte %s" % id)
		assert_gt(def.base_value, 0, "%s val Vaines" % id)
		assert_true(def.is_stackable(), "%s s'apila" % id)
		assert_true(def.icon != null, "%s té icona" % id)


func test_loot_pool_entries_resolve() -> void:
	var pool := ItemDB.loot_pool()
	assert_gt(pool.size(), 0, "La pool de botí no és buida")
	for id in pool:
		assert_true(ItemDB.by_id(id) != null, "La pool referencia %s" % id)


func test_ciutat_loot_pool_is_only_useless_junk() -> void:
	var pool := ItemDB.ciutat_loot_pool()
	assert_gt(pool.size(), 0, "La brossa de la ciutat ha de tenir objectes")
	for id in pool:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "Existeix l'objecte de brossa %s" % id)
		if def == null:
			continue
		assert_eq(def.category, ItemDef.Category.JUNK,
			"%s ha de ser ferralla/brossa" % id)
		assert_true(def.base_value <= 1,
			"%s no pot valer gairebé res" % id)
		assert_true(def.icon != null, "%s ha de tenir icona" % id)
		assert_true(def.is_stackable(), "%s s'ha de poder apilar" % id)
		assert_false(def.is_consumable(), "%s no pot ser un consumible" % id)
		assert_eq(def.heal_amount, 0.0, "%s no pot curar" % id)


func test_plaza_loot_container_kinds_use_city_junk() -> void:
	var pool := ItemDB.ciutat_loot_pool()
	var kinds := [
		LootContainer.Kind.PAPERERA,
		LootContainer.Kind.CONTENIDOR,
		LootContainer.Kind.MALETER,
		LootContainer.Kind.BOSSABROSSA,
	]
	for kind in kinds:
		var c: LootContainer = LootContainer.new()
		track(c)
		c.kind = kind
		c.empty_chance = 0.0
		c.loot_table = pool
		c.min_items = 1
		c.max_items = 1
		c.count_min = 1
		c.count_max = 2
		c.roll_loot()
		var entries := c.loot_entries()
		assert_gt(entries.size(), 0, "El contenidor %s ha de poder tenir brossa" % kind)
		for entry in entries:
			assert_true(pool.has(entry.id),
				"El contenidor %s només pot donar brossa de la ciutat" % kind)


func test_loot_container_can_be_empty() -> void:
	var c: LootContainer = LootContainer.new()
	track(c)
	c.empty_chance = 1.0
	c.roll_loot()
	assert_true(c.has_rolled(), "El botí s'ha tirat")
	assert_true(c.loot_entries().is_empty(), "Amb empty_chance 1.0 sempre és buit")


func test_loot_container_rolls_from_table() -> void:
	var c: LootContainer = LootContainer.new()
	track(c)
	c.empty_chance = 0.0
	c.min_items = 2
	c.max_items = 2
	c.count_min = 1
	c.count_max = 3
	c.loot_table = ItemDB.loot_pool()
	c.roll_loot()
	var entries := c.loot_entries()
	assert_gt(entries.size(), 0, "Amb empty_chance 0.0 sempre hi ha botí")
	assert_true(entries.size() <= 2, "No supera max_items")
	for entry in entries:
		assert_true(ItemDB.by_id(entry.id) != null, "El botí és un objecte vàlid")
		assert_true(int(entry.count) >= 1, "El botí té almenys 1 unitat")


# --- Afegir i agrupar --------------------------------------------------------

func test_add_and_stack_items() -> void:
	var inv: Inventory = Inventory.new()
	var ammo: ItemDef = ItemDB.municio_plom()
	assert_true(inv.add_item(ammo, 50))
	assert_eq(inv.count_of(ammo), 50)
	assert_eq(inv.slot_count(), 1, "S'ha d'agrupar en una sola pila")
	inv.add_item(ammo, 30)
	assert_eq(inv.count_of(ammo), 80)
	assert_eq(inv.slot_count(), 1, "Continua en la mateixa pila sense límit de quantitat")


func test_stackables_have_no_limit_in_a_single_row() -> void:
	var inv: Inventory = Inventory.new()
	inv.max_weight = 1000000.0
	var med: ItemDef = ItemDB.banda_medicinal()
	assert_true(med.is_stackable(), "La banda medicinal és apilable")
	assert_true(med.is_unlimited_stack(), "La seva pila no té límit de quantitat")
	inv.add_item(med, 8)
	inv.add_item(med, 6)
	assert_eq(inv.count_of(med), 14)
	assert_eq(inv.slot_count(), 1, "Totes les unitats van a la mateixa fila")
	inv.add_item(med, 50000)
	assert_eq(inv.count_of(med), 50014)
	assert_eq(inv.slot_count(), 1, "Una quantitat enorme continua ocupant una sola fila")
	assert_eq(int(inv.stack_at(0).get("count", 0)), 50014)
	inv.add_item(ItemDB.municio_plom(), 123456)
	assert_eq(inv.count_of(ItemDB.municio_plom()), 123456)
	assert_eq(inv.slot_count(), 2, "Un altre objecte apilable té la seva pròpia fila")


func test_unique_items_do_not_stack() -> void:
	var inv: Inventory = Inventory.new()
	inv.max_weight = 1000000.0
	var gun: ItemDef = ItemDB.pistola_plom()  # max_stack 1
	inv.add_item(gun, 3)
	assert_eq(inv.count_of(gun), 3)
	assert_eq(inv.slot_count(), 3, "Cada arma única ocupa la seva pila")
	var armor := ItemDB.sant_crist_del_raso()
	assert_false(armor.is_stackable(), "Les armadures no s'apilen")
	inv.add_item(armor, 2)
	assert_eq(inv.count_of(armor), 2)
	assert_eq(inv.slot_count(), 5, "Cada armadura ocupa la seva pròpia pila")


func test_weapons_and_armor_never_stack_even_if_requested() -> void:
	var fake_weapon := ItemDef.create(
		&"prova_arma", "Prova arma", ItemDef.Category.WEAPON, 1.0, 1, 99
	)
	assert_eq(fake_weapon.max_stack, 1, "Una arma no llançable sempre és única")
	assert_false(fake_weapon.is_stackable())
	var fake_armor := ItemDef.create(
		&"prova_armadura", "Prova armadura", ItemDef.Category.ARMOR, 1.0, 1, 99
	)
	assert_eq(fake_armor.max_stack, 1, "Una armadura sempre és única")
	assert_false(fake_armor.is_stackable())
	assert_true(ItemDB.quitapenas().is_stackable(),
		"La Quitapenas llançable es continua podent apilar")


# --- Pes i capacitat ---------------------------------------------------------

func test_weight_limit_enforced() -> void:
	var inv: Inventory = Inventory.new()
	inv.max_weight = 10.0
	var gun: ItemDef = ItemDB.pistola_plom()  # pes 2
	assert_true(inv.add_item(gun, 4))   # 8 <= 10
	assert_false(inv.add_item(gun, 2), "No caben 4 més (superaria 10)")
	assert_eq(inv.count_of(gun), 4, "L'addició ha de ser atòmica (tot o res)")
	assert_true(inv.total_weight() <= inv.max_weight)


func test_carry_capacity_scales_with_violencia() -> void:
	var gs: GameState = load("res://scripts/game_state.gd").new()
	# Simula l'init manual (fora de l'arbre no crida _ready automàticament).
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	var base := gs.carry_capacity()
	gs.stats.set_attribute(Attribute.VIOLENCIA, 50)
	assert_gt(gs.carry_capacity(), base, "Més força bruta → més capacitat")
	track(gs)


# --- Eliminar -----------------------------------------------------------------

func test_remove_items_across_stacks() -> void:
	var inv: Inventory = Inventory.new()
	var med: ItemDef = ItemDB.banda_medicinal()
	inv.add_item(med, 14)  # una sola pila sense límit
	assert_true(inv.remove_item(med, 12))
	assert_eq(inv.count_of(med), 2)
	assert_true(inv.remove_item(med, 2))
	assert_eq(inv.count_of(med), 0)
	assert_eq(inv.slot_count(), 0, "Les piles buides s'eliminen")


func test_remove_more_than_owned_fails() -> void:
	var inv: Inventory = Inventory.new()
	inv.add_item(ItemDB.ferro_vell(), 3)
	assert_false(inv.remove_item(ItemDB.ferro_vell(), 5))
	assert_eq(inv.count_of(ItemDB.ferro_vell()), 3, "No s'elimina res si no n'hi ha prou")


# --- Vaines -------------------------------------------------------------------

func test_vaines_add_and_spend() -> void:
	var inv: Inventory = Inventory.new()
	inv.add_vaines(100)
	assert_eq(inv.vaines, 100)
	assert_true(inv.spend_vaines(40))
	assert_eq(inv.vaines, 60)
	assert_false(inv.spend_vaines(100), "No es gasten més Vaines de les que hi ha")
	assert_eq(inv.vaines, 60)


# --- Mercat negre (preus) ----------------------------------------------------

func test_market_prices_improve_with_mercat_negre() -> void:
	var base := 100
	var poor := Market.buy_price(base, 0)     # Mercat negre 0
	var rich := Market.buy_price(base, 100)   # Mercat negre 100
	assert_gt(poor, base, "Comprar sempre costa més del valor base")
	assert_true(rich < poor, "Amb més Mercat negre es compra més barat")

	var sell_poor := Market.sell_price(base, 0)
	var sell_rich := Market.sell_price(base, 100)
	assert_gt(sell_rich, sell_poor, "Amb més Mercat negre es ven més car")
	assert_gt(sell_poor, 0, "Vendre sempre alguna cosa et paga")


func test_market_prices_stay_sane() -> void:
	# El preu de compra mai és 0 i el de venda mai és negatiu.
	for m in [0, 25, 50, 100]:
		assert_gt(Market.buy_price(1, m), 0, "El preu de compra és >= 1")
		assert_true(Market.sell_price(1, m) >= 0, "El preu de venda no és negatiu")


func test_market_buy_always_above_sell() -> void:
	# Invariant fonamental: comprar sempre costa més que vendre, per a tota
	# mena de valors i de Mercat negre. L'única excepció són els objectes d'1
	# Vaina, on tots dos preus poden ser 1: mai no es paguen a 0.
	for base in [1, 2, 3, 8, 25, 80, 140, 260]:
		for m in [0, 10, 25, 50, 75, 100]:
			var buy := Market.buy_price(base, m)
			var sell := Market.sell_price(base, m)
			assert_true(buy > sell or (buy == 1 and sell == 1),
				"buy > sell per a base %d i mercat %d" % [base, m])


# --- Transaccions de compra/venda (GameState) --------------------------------

func _make_state() -> GameState:
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	track(gs)
	return gs


func test_buy_item_spends_vaines_and_adds() -> void:
	var gs := _make_state()
	var gun: ItemDef = ItemDB.pistola_plom()
	gs.add_vaines(1000)
	var cost := gs.buy_price(gun)
	assert_true(gs.buy_item(gun, 1))
	assert_eq(gs.inventory.vaines, 1000 - cost)
	assert_true(gs.has_item(gun))


func test_buy_item_fails_without_funds() -> void:
	var gs := _make_state()
	var gun: ItemDef = ItemDB.arc_voltage()
	gs.add_vaines(1)
	assert_false(gs.buy_item(gun, 1), "No es pot comprar sense prou Vaines")
	assert_false(gs.has_item(gun))


func test_sell_item_removes_and_pays() -> void:
	var gs := _make_state()
	var med: ItemDef = ItemDB.banda_medicinal()
	gs.inventory.add_item(med, 5)
	var before := gs.inventory.vaines
	var income := gs.sell_price(med) * 5
	assert_true(gs.sell_item(med, 5))
	assert_eq(gs.inventory.vaines, before + income)
	assert_false(gs.has_item(med))


func test_market_negre_raises_sell_income() -> void:
	var poor := _make_state()
	var rich := _make_state()
	rich.stats.set_attribute(Attribute.MERCAT_NEGRE, 100)
	var item: ItemDef = ItemDB.ferro_vell()
	assert_gt(rich.sell_price(item), poor.sell_price(item),
		"El Mercat negre augmenta el que et paguen")
	assert_true(rich.buy_price(item) < poor.buy_price(item),
		"El Mercat negre redueix el que pagues")
