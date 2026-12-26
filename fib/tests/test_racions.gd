@tool
extends McpTestSuite
## Proves de les racions de viatge: objecte apilable, menjar convertible al
## banc de fabricació, habilitat de Supervivència, conversions parcials,
## atomicitat del pes i pestanya RACIONS de la pantalla.

const FOOD_IDS: Array[StringName] = [
	&"vi_blanc", &"vi_negre", &"cervesa", &"caviar", &"filets",
	&"champagne", &"cognac", &"whiskey", &"vodka", &"xocolates",
]


func suite_name() -> String:
	return "racions"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 100.0
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func _give(id: StringName, count: int) -> void:
	var def := ItemDB.by_id(id)
	assert_true(def != null, "L'objecte %s ha d'existir" % id)
	if def != null:
		GameState.inventory.force_add_item(def, count)


func _open_screen() -> CraftingScreen:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := CraftingScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	return screen


# --- Objecte i taula de menjar ----------------------------------------------

func test_racio_definition_is_stackable_and_light() -> void:
	var def := ItemDB.racio()
	assert_true(def != null, "La ració ha d'existir a ItemDB")
	if def == null:
		return
	assert_eq(def.id, &"racio", "L'id de la ració ha de ser racio")
	assert_eq(def.max_stack, ItemDef.UNLIMITED_STACK,
		"Les racions s'apilen sense límit en una sola fila")
	assert_true(def.weight > 0.0, "La ració ha de pesar alguna cosa")
	assert_true(def.weight <= 0.1, "La ració ha de pesar relativament poc")
	assert_true(def.icon != null, "La ració ha de tenir icona")
	assert_false(def.is_food(), "Les racions no s'han de poder reconvertir")
	assert_true(ItemDB.by_id(&"racions") != null, "El plural ha de resoldre's com a racio")
	var found := false
	for item in ItemDB.all():
		if item.id == &"racio":
			found = true
			break
	assert_true(found, "La ració ha de sortir a ItemDB.all()")


func test_food_items_are_marked() -> void:
	for id in FOOD_IDS:
		var def := ItemDB.by_id(id)
		assert_true(def != null, "El menjar %s ha d'existir" % id)
		if def != null:
			assert_true(def.is_food(), "%s ha d'estar marcat com a menjar" % id)
	for id in [&"banda_medicinal", &"remei_cassola", &"tiza", &"ferralla", &"racio"]:
		var def := ItemDB.by_id(id)
		if def != null:
			assert_false(def.is_food(), "%s no és menjar convertible" % id)


func test_ration_yield_scales_with_food_value() -> void:
	assert_eq(Crafting.ration_yield_for(ItemDB.caviar()), 5,
		"El menjar més valuós ha de donar el màxim de racions")
	assert_eq(Crafting.ration_yield_for(ItemDB.xocolates()), 1,
		"El menjar barat ha de donar com a mínim una ració")
	assert_eq(Crafting.ration_yield_for(ItemDB.banda_medicinal()), 0,
		"Un remei no és menjar")
	assert_eq(Crafting.ration_yield_for(ItemDB.racio()), 0,
		"Una ració no es pot reconvertir en ella mateixa")
	for id in FOOD_IDS:
		assert_gt(Crafting.ration_yield_for(ItemDB.by_id(id)), 0,
			"El menjar %s ha de donar almenys una ració" % id)


# --- Conversió ---------------------------------------------------------------

func test_conversion_requires_survival_skill() -> void:
	_give(&"filets", 1)
	assert_eq(GameState.get_attribute(Attribute.SUPERVIVENCIA), 0,
		"La prova comença sense Supervivència")
	var check := Crafting.check_ration_at(0)
	assert_false(bool(check.get("ok", false)), "Sense Supervivència no s'ha de poder convertir")
	assert_contains(String(check.get("reason", "")), "Supervivència",
		"El motiu ha d'esmentar l'habilitat que falta")
	var result := Crafting.convert_food_at(0)
	assert_false(bool(result.get("ok", false)), "La conversió ha de fallar")
	assert_eq(GameState.inventory.count_of(&"filets"), 1, "El menjar no s'ha de perdre")
	assert_eq(GameState.inventory.count_of(&"racio"), 0, "No s'han de crear racions")

	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 10)
	check = Crafting.check_ration_at(0)
	assert_true(bool(check.get("ok", false)),
		"Amb Supervivència 10 la conversió ha d'estar disponible")


func test_conversion_consumes_food_and_adds_rations() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 10)
	_give(&"filets", 4)
	var before := GameState.inventory.total_weight()
	var yield_per_unit := Crafting.ration_yield_for(ItemDB.filets())
	var result := Crafting.convert_food_at(0)
	assert_true(bool(result.get("ok", false)), "La conversió ha de funcionar")
	assert_eq(int(result.get("count", 0)), yield_per_unit * 4,
		"Han de sortir les racions de tota la pila")
	assert_eq(GameState.inventory.count_of(&"filets"), 0, "El menjar s'ha de consumir")
	assert_eq(GameState.inventory.count_of(&"racio"), yield_per_unit * 4,
		"Les racions han d'arribar a l'inventari")
	assert_true(GameState.inventory.total_weight() < before,
		"Convertir menjar en racions ha de reduir el pes carregat")


func test_partial_conversion_leaves_the_rest_of_the_stack() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 10)
	_give(&"filets", 3)
	var yield_per_unit := Crafting.ration_yield_for(ItemDB.filets())
	var result := Crafting.convert_food_at(0, 1)
	assert_true(bool(result.get("ok", false)), "La conversió parcial ha de funcionar")
	assert_eq(GameState.inventory.count_of(&"racio"), yield_per_unit,
		"Només s'han de crear les racions de la unitat convertida")
	assert_eq(GameState.inventory.count_of(&"filets"), 2,
		"La resta de la pila s'ha de quedar a l'inventari")


func test_conversion_is_atomic_when_there_is_no_room() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 10)
	_give(&"caviar", 1)
	var weight := GameState.inventory.total_weight()
	# Les 5 racions del caviar pesen més que el caviar: amb el límit just al
	# pes actual no hi caben i la conversió ha de deixar-ho tot com era.
	GameState.inventory.max_weight = weight
	var check := Crafting.check_ration_at(0)
	assert_false(bool(check.get("ok", false)), "Si no hi caben les racions no s'ha de poder convertir")
	assert_false(bool(check.get("room_ok", true)), "El motiu ha de ser la falta d'espai")
	var result := Crafting.convert_food_at(0)
	assert_false(bool(result.get("ok", false)), "La conversió no ha de completar-se")
	assert_eq(GameState.inventory.count_of(&"caviar"), 1, "El menjar s'ha de restaurar")
	assert_eq(GameState.inventory.count_of(&"racio"), 0, "No s'han de quedar racions a mitges")


func test_rations_stack_without_limit_in_a_single_row() -> void:
	_give(&"racio", 10050)
	assert_eq(GameState.inventory.count_of(&"racio"), 10050, "S'han d'afegir totes les unitats")
	assert_eq(GameState.inventory.slot_count(), 1, "Totes les racions caben en una sola fila")
	assert_eq(int(GameState.inventory.stack_at(0).get("count", 0)), 10050,
		"La pila de racions no es parteix pel límit antic de 9999")


# --- Pantalla del banc -------------------------------------------------------

func test_screen_has_a_rations_tab_and_converts() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 10)
	_give(&"filets", 2)
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.RATIONS)
	assert_eq(screen._entries.size(), 1, "La pestanya RACIONS ha de llistar el menjar")
	if screen._entries.is_empty():
		return
	var entry: Dictionary = screen._entries[0]
	assert_eq(String(entry.get("kind", "")), "ration", "L'entrada ha de ser una conversió")
	assert_eq(StringName(entry.get("id", &"")), &"filets", "Ha de sortir el menjar de l'inventari")
	screen._selected = 0
	screen._refresh()
	assert_false(screen._action_btn.disabled, "Amb menjar i Supervivència el botó ha d'estar actiu")
	screen._perform_action()
	assert_eq(GameState.inventory.count_of(&"filets"), 0,
		"L'acció de la pantalla ha de consumir el menjar")
	assert_eq(GameState.inventory.count_of(&"racio"),
		Crafting.ration_yield_for(ItemDB.filets()) * 2,
		"L'acció de la pantalla ha de crear les racions")
