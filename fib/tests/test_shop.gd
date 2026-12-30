@tool
extends McpTestSuite
## Tests de la botiga de compra i venda: preus (Mercat negre + preus especials),
## estoc limitat, venda que s'afegeix a l'estoc, reset diari i transaccions.

const VENDOR := &"gasolinera"
const SHOP_MANAGER_PATH := "res://scripts/shop_manager.gd"


func suite_name() -> String:
	return "shop"


func setup() -> void:
	# Estat net per a cada test: inventari i Vaines buits, Mercat negre a 0 i
	# l'estoc dels venedors restaurat al catàleg base.
	GameState.inventory.clear(true)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	ShopManager.reset_all_stock()
	ShopManager.last_reset_day = ShopManager.current_day()


func _sm() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("ShopManager")


# --- Definicions dels venedors -------------------------------------------------

func test_vendor_definition_makes_sense() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	assert_true(sm.has_vendor(VENDOR), "Hi ha d'haver el venedor de la gasolinera")
	assert_true(not sm.vendor_name(VENDOR).is_empty(), "El venedor ha de tenir nom")

	var def: Dictionary = sm.vendor_def(VENDOR)
	var catalog: Dictionary = def.get("catalog", {})
	assert_true(not catalog.is_empty(), "El catàleg no pot ser buit")
	for item_id in catalog.keys():
		var item := ItemDB.by_id(StringName(item_id))
		assert_true(item != null, "L'objecte del catàleg %s existeix" % item_id)
		if item == null:
			continue
		assert_gt(item.base_value, 0,
			"El que ven %s ha de tenir valor (coherent amb una gasolinera)" % item_id)


func test_vendor_overrides_have_notes() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	var overrides: Dictionary = sm.vendor_def(VENDOR).get("overrides", {})
	for item_id in overrides.keys():
		var ov: Dictionary = overrides[item_id]
		assert_true(not String(ov.get("note", "")).is_empty(),
			"El preu especial de %s s'ha d'indicar amb una nota" % item_id)
		assert_true(ov.has("buy_mult") or ov.has("sell_mult"),
			"El preu especial de %s ha de tenir algun multiplicador" % item_id)


# --- Preus ---------------------------------------------------------------------

func test_shop_buy_always_above_sell() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	# Tots els objectes del catàleg, amb i sense Mercat negre, mantenen
	# compra > venda.
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	for item_id in sm.vendor_def(VENDOR).get("catalog", {}).keys():
		assert_gt(sm.buy_price(VENDOR, StringName(item_id)),
			sm.sell_price(VENDOR, StringName(item_id)),
			"compra > venda per a %s" % item_id)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 100)
	for item_id in sm.vendor_def(VENDOR).get("catalog", {}).keys():
		var buy: int = sm.buy_price(VENDOR, StringName(item_id))
		var sell: int = sm.sell_price(VENDOR, StringName(item_id))
		assert_true(buy > sell or (buy == 1 and sell == 1),
			"compra > venda (Mercat negre 100) per a %s" % item_id)


## Una arma gastada val menys, i recomprar-la no la repara.
func test_worn_weapon_keeps_its_condition_in_the_shop() -> void:
	var gun := ItemDB.by_id(&"pistola_plom")
	GameState.add_vaines(100000)
	GameState.inventory.add_item(gun, 1, 5.0)
	var new_price: int = ShopManager.sell_price(VENDOR, gun.id)
	var before := GameState.inventory.vaines
	assert_true(ShopManager.sell_to_vendor(VENDOR, gun.id))
	var income := GameState.inventory.vaines - before
	assert_true(income > 0 and income < new_price / 2, "Gastada %d, nova %d" % [income, new_price])
	before = GameState.inventory.vaines
	assert_true(ShopManager.buy_from_vendor(VENDOR, gun.id))
	assert_gt(before - GameState.inventory.vaines, income, "No s'hi guanya res revenent")
	assert_eq(GameState.inventory.durability_of(gun.id), 5.0, "Ha de tornar igual de gastada")
	assert_eq(ShopManager.worn_units(VENDOR, gun.id).size(), 0)


## Amb dues armes iguals es ven primer la gastada, i el total és el que es paga.
func test_selling_one_of_two_weapons_takes_the_worn_one() -> void:
	var gun := ItemDB.by_id(&"pistola_plom")
	GameState.inventory.add_item(gun, 1, 5.0)
	GameState.inventory.add_item(gun, 1)
	var quote: int = ShopManager.sell_total(VENDOR, gun.id, 1)
	assert_true(ShopManager.sell_to_vendor(VENDOR, gun.id))
	assert_eq(GameState.inventory.vaines, quote)
	assert_eq(GameState.inventory.durability_of(gun.id), gun.max_durability, "Es queda la bona")
	quote = ShopManager.sell_total(VENDOR, gun.id, 1)
	assert_true(ShopManager.sell_to_vendor(VENDOR, gun.id))
	assert_eq(ShopManager.worn_units(VENDOR, gun.id), [5.0, gun.max_durability])
	assert_eq(ShopManager.buy_total(VENDOR, gun.id, 2),
		ShopManager.buy_price(VENDOR, gun.id, 5.0) + ShopManager.buy_price(VENDOR, gun.id))


## Millorar el Mercat negre no pot deixar sense preu un objecte barat.
func test_cheap_items_never_sell_for_zero() -> void:
	for vendor_id in ShopManager.VENDORS:
		for mercat in [0, 1, 3, 25, 100]:
			GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, mercat)
			assert_gt(ShopManager.sell_price(StringName(vendor_id), &"municio_plom"), 0,
				"%s amb Mercat negre %d" % [vendor_id, mercat])
			assert_gt(GameState.sell_price(ItemDB.by_id(&"municio_plom")), 0)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)


func test_black_market_improves_shop_prices() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	var buy_poor: int = sm.buy_price(VENDOR, &"bateria")
	var sell_poor: int = sm.sell_price(VENDOR, &"bateria")
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 100)
	var buy_rich: int = sm.buy_price(VENDOR, &"bateria")
	var sell_rich: int = sm.sell_price(VENDOR, &"bateria")
	assert_true(buy_rich < buy_poor, "Amb més Mercat negre es compra més barat")
	assert_gt(sell_rich, sell_poor, "Amb més Mercat negre es ven més car")


func test_override_changes_price_and_is_flagged() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	# La bateria té preu especial: el venedor la valora i la paga més bé.
	assert_true(not sm.override_note(VENDOR, &"bateria").is_empty(),
		"La bateria ha de tenir una nota de preu especial")
	var ov: Dictionary = sm.override(VENDOR, &"bateria")
	assert_gt(float(ov.get("sell_mult", 1.0)), 1.0,
		"El venedor valora les bateries: et paga més")


# --- Estoc i transaccions ------------------------------------------------------

func test_stock_is_limited() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	var initial: int = sm.stock_of(VENDOR, &"bateria")
	assert_gt(initial, 0, "La bateria ha de tenir estoc inicial")
	GameState.add_vaines(100000)
	assert_false(sm.can_buy(VENDOR, &"bateria", initial + 1),
		"No es pot comprar més del que hi ha a l'estoc")
	assert_true(sm.can_buy(VENDOR, &"bateria", initial),
		"Es pot comprar exactament l'estoc disponible")


func test_buying_reduces_stock_and_moves_items() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	var before: int = sm.stock_of(VENDOR, &"bateria")
	GameState.add_vaines(100000)
	var price: int = sm.buy_price(VENDOR, &"bateria")
	assert_true(sm.buy_from_vendor(VENDOR, &"bateria", 1))
	assert_eq(sm.stock_of(VENDOR, &"bateria"), before - 1,
		"Comprar ha de reduir l'estoc del venedor")
	assert_true(GameState.has_item(&"bateria"), "L'objecte passa a l'inventari")
	assert_eq(GameState.inventory.vaines, 100000 - price,
		"Es descompten les Vaines del preu")


func test_selling_adds_to_vendor_stock() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	# El jugador porta bateries extres i les ven: passen a l'estoc del venedor.
	GameState.add_item(ItemDB.bateria(), 5)
	var before: int = sm.stock_of(VENDOR, &"bateria")
	var vaines_before := GameState.inventory.vaines
	var price: int = sm.sell_price(VENDOR, &"bateria")
	assert_true(sm.sell_to_vendor(VENDOR, &"bateria", 2))
	assert_eq(sm.stock_of(VENDOR, &"bateria"), before + 2,
		"El que li vens s'afegeix al seu estoc de venda")
	assert_eq(GameState.inventory.count_of(&"bateria"), 3,
		"Et queden les unitats que no has venut")
	assert_eq(GameState.inventory.vaines, vaines_before + price * 2,
		"Et paga les Vaines del preu de venda")


func test_cannot_sell_without_stock() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	assert_false(sm.sell_to_vendor(VENDOR, &"bateria", 1),
		"Sense bateries a l'inventari no se'n poden vendre")


func test_daily_reset_restores_stock() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	var base: int = sm.stock_of(VENDOR, &"bateria")
	GameState.add_vaines(100000)
	sm.buy_from_vendor(VENDOR, &"bateria", 1)
	assert_eq(sm.stock_of(VENDOR, &"bateria"), base - 1)
	# En canviar de dia, l'estoc torna al catàleg base.
	sm.last_reset_day = sm.current_day() - 1
	sm._reset_if_new_day()
	assert_eq(sm.stock_of(VENDOR, &"bateria"), base,
		"El reset diari ha de restaurar l'estoc base")


func test_reset_all_stock_clears_sold_items() -> void:
	var sm := _sm()
	if sm == null:
		skip("No hi ha l'autoload ShopManager")
		return
	# Un objecte que el venedor no té al catàleg (vi blanc) s'afegeix al seu
	# estoc en vendre-l'hi, però desapareix amb el reset del dia.
	GameState.add_item(ItemDB.vi_blanc(), 1)
	assert_eq(sm.stock_of(VENDOR, &"vi_blanc"), 0, "El vi blanc no és al catàleg")
	assert_true(sm.sell_to_vendor(VENDOR, &"vi_blanc", 1))
	assert_gt(sm.stock_of(VENDOR, &"vi_blanc"), 0,
		"Després de vendre-l'hi, el vi blanc és a l'estoc")
	sm.reset_all_stock()
	assert_eq(sm.stock_of(VENDOR, &"vi_blanc"), 0,
		"El reset del dia treu de l'estoc el que no és del catàleg")


# --- Integració amb el diàleg --------------------------------------------------

func test_dialogue_opens_gasolinera_shop() -> void:
	var path := "res://dialogues/raso_pescador.json"
	assert_true(FileAccess.file_exists(path), "El diàleg del pescador ha d'existir")
	var f := FileAccess.open(path, FileAccess.READ)
	assert_true(f != null, "El diàleg s'ha de poder obrir")
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	assert_true(parsed is Dictionary, "El JSON del diàleg ha de ser vàlid")
	var found_vendor := ""
	var nodes: Dictionary = (parsed as Dictionary).get("nodes", {})
	for node_id in nodes.keys():
		var node: Dictionary = nodes[node_id]
		for choice in node.get("choices", []):
			if String(choice.get("action", "")) == "open_shop":
				found_vendor = String(choice.get("vendor", choice.get("shop", "")))
	assert_eq(found_vendor, "gasolinera",
		"El diàleg ha d'obrir la botiga de la gasolinera")


func test_pescador_can_still_trade_after_mayor_leaves() -> void:
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	assert_true(dm.start_dialogue(&"raso_pescador", "Pescador"),
		"El diàleg del pescador ha de carregar")
	assert_eq(dm.current_node_id, "alcalde_marxat",
		"Amb l'Alcalde marxat, el pescador ha de començar per alcalde_marxat")
	while dm.has_pending_paragraphs():
		dm.advance()
	var choices: Array = dm.get_available_choices()
	var shop_index := -1
	for i in range(choices.size()):
		if String((choices[i] as Dictionary).get("next", "")) == "comerc":
			shop_index = i
			break
	assert_true(shop_index >= 0,
		"Després de la marxa de l'Alcalde, el pescador ha d'oferir una opció cap a comercial")
	if shop_index >= 0:
		dm.select_choice(shop_index)
		assert_eq(dm.current_node_id, "comerc",
			"L'opció de comerç ha de portar al node comercial")
		while dm.has_pending_paragraphs():
			dm.advance()
		var shop_choice_found := false
		for c in dm.get_available_choices():
			var choice: Dictionary = c as Dictionary
			if String(choice.get("action", "")) == "open_shop" \
					and String(choice.get("vendor", "")) == "gasolinera":
				shop_choice_found = true
		assert_true(shop_choice_found,
			"El node comercial ha de mantenir l'acció open_shop amb vendor gasolinera")
	dm.end_dialogue()


## Comprar a un venedor per revendre a un altre no pot ser mai un negoci.
func test_no_vendor_pays_more_than_another_asks() -> void:
	for skill in [0, 30, 100]:
		GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, skill)
		for seller in ShopManager.VENDORS:
			var goods: Array = ShopManager.VENDORS[seller]["catalog"].keys() \
				+ ShopManager.VENDORS[seller].get("special", {}).keys()
			for item_id in goods:
				var cost: int = ShopManager.buy_price(StringName(seller), StringName(item_id))
				for buyer in ShopManager.VENDORS:
					var income: int = ShopManager.sell_price(StringName(buyer), StringName(item_id))
					assert_true(income <= cost, "%s: %s → %s (%d per %d)" % [
						item_id, seller, buyer, cost, income])


func test_selling_a_lot_lowers_the_price_until_tomorrow() -> void:
	ShopManager.reset_all_stock()
	GameState.inventory.clear(true)
	GameState.inventory.force_add_item(ItemDB.quitapenas(), 20)
	var first: int = ShopManager.sell_price(VENDOR, &"quitapenas")
	var quote: int = ShopManager.sell_total(VENDOR, &"quitapenas", 20)
	assert_gt(quote, first * 10, "Es paguen totes, no només una")
	assert_true(quote < first * 20, "L'últim es paga menys que el primer")
	var before: int = GameState.inventory.vaines
	assert_true(ShopManager.sell_to_vendor(VENDOR, &"quitapenas", 20))
	assert_eq(GameState.inventory.vaines - before, quote, "Es cobra el que s'havia dit")
	assert_eq(GameState.inventory.count_of(&"quitapenas"), 0, "I se'n van totes")
	assert_true(ShopManager.sell_price(VENDOR, &"quitapenas") < first)
	ShopManager.reset_all_stock()
	assert_eq(ShopManager.sell_price(VENDOR, &"quitapenas"), first, "L'endemà torna a pagar igual")


## Qui coneix el Mercat negre veu mercaderia que els altres no.
func test_black_market_shows_special_goods() -> void:
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	ShopManager.reset_all_stock()
	assert_eq(ShopManager.stock_of(&"estacion", &"pistola_plom"), 0)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 30)
	ShopManager.reset_all_stock()
	for vendor_id in ShopManager.VENDORS:
		for item_id in ShopManager.VENDORS[vendor_id].get("special", {}):
			assert_true(ItemDB.by_id(StringName(item_id)) != null, "Existeix %s" % item_id)
			assert_gt(ShopManager.stock_of(StringName(vendor_id), StringName(item_id)), 0, item_id)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	ShopManager.reset_all_stock()
