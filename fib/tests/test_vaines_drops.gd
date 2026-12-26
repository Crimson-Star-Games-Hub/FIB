@tool
extends McpTestSuite
## Proves de les Vaines com a objecte de botí: els humans no paguen Vaines
## directament en morir, sinó que en deixen un objecte `vaines` al cadàver
## (4-15 els normals, 250 l'Alcalde); en agafar-lo s'afegeix directament al
## saldo sense passar per l'inventari. Els gossos no en porten mai.

const NPC_SCRIPT := "res://scripts/npc.gd"
const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const ITEM_DB := "res://scripts/item_db.gd"
const ITEM_PICKUP := "res://scripts/item_pickup.gd"
const LOOT_SCREEN := "res://scripts/loot_screen.gd"
const AJUNTAMENT_SPAWNER := "res://scripts/ajuntament_spawner.gd"
const ENEMY_SPAWNER := "res://scripts/enemy_spawner.gd"
const DOG_SPAWNER := "res://scripts/mutant_dog_spawner.gd"


func suite_name() -> String:
	return "vaines_drops"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()


func teardown() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _vaines_in_entries(entries: Array) -> int:
	for e in entries:
		if e is Dictionary and StringName((e as Dictionary).get("id", &"")) == ItemDB.VAINES_ITEM_ID:
			return int((e as Dictionary).get("count", 0))
	return -1


func test_vaines_item_is_direct_currency_and_not_random_loot() -> void:
	var def := ItemDB.by_id(&"vaines")
	assert_true(def != null, "ItemDB ha de definir l'objecte vaines")
	if def == null:
		return
	assert_true(def.is_currency(), "L'objecte vaines ha de ser moneda directa")
	assert_eq(String(def.id), String(ItemDB.VAINES_ITEM_ID), "L'id ha de ser el registrat a ItemDB")
	assert_eq(def.weight, 0.0, "Les Vaines no han de pesar res")
	assert_true(def.max_stack == ItemDef.UNLIMITED_STACK, "Les Vaines han de ser apilables")
	assert_true(def.icon != null, "Les Vaines han de tenir icona")
	assert_contains(def.description.to_lower(), "directament",
		"La descripció ha d'explicar que se sumen directament al saldo")
	var pool := ItemDB.loot_pool()
	assert_false(pool.has(ItemDB.VAINES_ITEM_ID),
		"Les Vaines no han de sortir a la pool de botí aleatori genèrica")
	var db_src := _read_text(ITEM_DB)
	assert_contains(db_src, "func is_vaines_item", "ItemDB ha de tenir un helper per identificar l'objecte vaines")
	assert_contains(_read_text("res://scripts/item_def.gd"), "is_currency",
		"ItemDef ha de distingir la moneda directa")


func test_normal_human_corpse_has_small_vaines_between_4_and_15() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	npc.model_id = &"vip_magnat"
	npc.display_name = "Veí de prova"
	tree.root.add_child(npc)
	track(npc)
	npc.global_position = Vector3(120.0, 0.0, 120.0)
	npc.die(false)
	var corpse := npc.corpse_loot()
	assert_true(corpse != null, "L'humà ha de deixar cadàver saquejable")
	if corpse == null:
		return
	var amount := _vaines_in_entries(corpse.loot_entries())
	assert_true(amount >= 4 and amount <= 15,
		"Un humà normal ha de portar entre 4 i 15 Vaines (trobat %d)" % amount)
	assert_eq(GameState.inventory.vaines, 0, "Matar un humà no ha de pagar Vaines directament")
	assert_eq(GameState.inventory.count_of(ItemDB.VAINES_ITEM_ID), 0,
		"Les Vaines no entren a l'inventari en matar-lo")


func test_mayor_corpse_has_250_vaines() -> void:
	var spawner_src := _read_text(AJUNTAMENT_SPAWNER)
	assert_contains(spawner_src, "MAYOR_VAINES_DROP := 250", "L'Alcalde ha de portar 250 Vaines")
	assert_contains(spawner_src, "npc.vaines_drop = MAYOR_VAINES_DROP",
		"El spawner de l'Ajuntament ha d'assignar les 250 Vaines a l'Alcalde")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	npc.model_id = &"vip_magnat"
	npc.display_name = "Alcalde"
	npc.vaines_drop = 250
	tree.root.add_child(npc)
	track(npc)
	npc.global_position = Vector3(125.0, 0.0, 125.0)
	npc.die(false)
	var corpse := npc.corpse_loot()
	assert_true(corpse != null, "L'Alcalde ha de deixar cadàver saquejable")
	if corpse != null:
		assert_eq(_vaines_in_entries(corpse.loot_entries()), 250,
			"El cadàver de l'Alcalde ha de portar 250 Vaines")
	assert_eq(GameState.inventory.vaines, 0, "L'Alcalde tampoc no paga en morir")


func test_enemy_death_moves_vaines_to_corpse_without_direct_payment() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var before := GameState.inventory.vaines
	var enemy := Enemy.new()
	enemy.setup("Sentinella de prova", 20.0, 0.0, Attribute.ROVELL, 0, 9)
	tree.root.add_child(enemy)
	track(enemy)
	enemy.global_position = Vector3(130.0, 0.0, 130.0)
	enemy.take_damage(Attribute.ROVELL, 999.0)
	enemy.become_corpse()
	assert_eq(GameState.inventory.vaines, before,
		"Una mort enemiga no ha d'ingressar Vaines directament")
	var corpse := enemy.corpse_loot()
	assert_true(corpse != null, "L'enemic ha de deixar cadàver saquejable")
	if corpse != null:
		assert_eq(_vaines_in_entries(corpse.loot_entries()), 9,
			"El cadàver ha de portar les 9 Vaines com a objecte")
	var spawner_src := _read_text(ENEMY_SPAWNER)
	# Les sentinelles normals també han de dur quantitats petites (4-15).
	for v in [6, 8, 10, 12, 4]:
		assert_contains(spawner_src, ", %d]," % v, "Les Vaines de les sentinelles han de ser 4-15")


func test_taking_vaines_from_corpse_adds_to_balance_directly() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	GameState.inventory.clear(true)
	var container := LootContainer.new()
	container.kind = LootContainer.Kind.CAIXA
	container.persist_state = false
	container.empty_chance = 0.0
	container.hide_visual = true
	container.initial_entries = [{"id": ItemDB.VAINES_ITEM_ID, "count": 12}]
	tree.root.add_child(container)
	track(container)
	var screen := LootScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open_for(container)
	var old_max := GameState.inventory.max_weight
	# Fins i tot amb l'inventari sense capacitat, les Vaines s'han de poder agafar.
	GameState.inventory.max_weight = 0.0
	var moved: int = screen._transfer_source_to_inventory(0, -1)
	GameState.inventory.max_weight = old_max
	assert_eq(moved, 12, "S'han d'agafar les 12 Vaines")
	assert_eq(GameState.inventory.vaines, 12, "Les Vaines s'han de sumar directament al saldo")
	assert_eq(GameState.inventory.count_of(ItemDB.VAINES_ITEM_ID), 0,
		"L'objecte vaines no ha d'ocupar cap espai a l'inventari")
	assert_eq(container.loot_entries().size(), 0, "Les Vaines han de desaparèixer del cadàver/contenidor")
	# Agafar només una part també ha de sumar només aquella part.
	container.loot_put({"id": ItemDB.VAINES_ITEM_ID, "count": 5})
	screen._refresh()
	var partial: int = screen._transfer_source_to_inventory(0, 2)
	assert_eq(partial, 2, "S'han d'agafar 2 Vaines de les 5")
	assert_eq(GameState.inventory.vaines, 14, "El saldo ha de pujar només en 2")
	assert_eq(_vaines_in_entries(container.loot_entries()), 3, "N'han de quedar 3 al cadàver")
	screen.queue_free()


func test_vaines_pickup_adds_directly_to_balance() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	GameState.inventory.clear(true)
	var pickup := ItemPickup.new()
	pickup.item_id = ItemDB.VAINES_ITEM_ID
	pickup.count = 7
	tree.root.add_child(pickup)
	track(pickup)
	assert_contains(_read_text(ITEM_PICKUP), "_collect_currency",
		"ItemPickup ha de tenir una recollida específica per a Vaines")
	assert_contains(_read_text(ITEM_PICKUP), "ItemPickupVisualsScript",
		"ItemPickup ha de carregar els models de Blender")
	pickup._interact()
	assert_eq(GameState.inventory.vaines, 7, "Agafar 7 Vaines del terra ha de sumar 7 al saldo")
	assert_eq(GameState.inventory.count_of(ItemDB.VAINES_ITEM_ID), 0,
		"Les Vaines recollides del terra no han d'anar a l'inventari")


func test_dog_corpse_never_contains_vaines() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dog := MutantDog.new()
	dog.setup("Gos mutant", 20.0, 0.0, Attribute.VIOLENCIA, 0, 15)
	tree.root.add_child(dog)
	track(dog)
	dog.global_position = Vector3(135.0, 0.0, 135.0)
	dog.take_damage(Attribute.VIOLENCIA, 999.0)
	dog.become_corpse()
	var corpse := dog.corpse_loot()
	assert_true(corpse != null, "El gos ha de deixar cadàver")
	if corpse != null:
		assert_eq(_vaines_in_entries(corpse.loot_entries()), -1,
			"El cadàver d'un gos no ha de contenir cap objecte vaines")
	var dog_src := _read_text("res://scripts/mutant_dog.gd")
	assert_contains(dog_src, "p_xp, 0, resistances",
		"Els gossos han de continuar forçant 0 Vaines amb super.setup")
	assert_contains(_read_text(DOG_SPAWNER), "Attribute.VIOLENCIA, 25, 0",
		"El spawner de gossos ha de crear-los amb 0 Vaines")
