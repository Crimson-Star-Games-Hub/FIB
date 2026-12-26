@tool
extends McpTestSuite
## Tests de la Quitapenas: arma llançable de Rovell, recepta de crafteig,
## probabilitats d'impacte (25% trencada i 15% esmicolada), consum en llançar,
## recuperació al cadàver de l'enemic i connexió amb el HUD i l'acció [G].

const ITEM := &"quitapenas"
const METAL := &"ferro_vell"
const SCREWS := &"cargols"
const RECIPE := &"quitapenas"
const ProjectileScript := preload("res://scripts/quitapenas_projectile.gd")
const BreakScript := preload("res://scripts/quitapenas_break.gd")


func suite_name() -> String:
	return "quitapenas"


func setup() -> void:
	GameState.inventory.clear(true)
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)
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


func _give_materials(materials: Dictionary) -> void:
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		assert_true(def != null, "El material %s ha d'existir" % id)
		if def != null:
			GameState.inventory.force_add_item(def, int(materials[id]))


func _pickups_in(parent: Node) -> Array:
	var out: Array = []
	for child in parent.get_children():
		if child is ItemPickup:
			out.append(child)
	return out


func _new_enemy(parent: Node) -> Enemy:
	var enemy := Enemy.new()
	parent.add_child(enemy)
	enemy.setup("Dummy", 20.0, 0.0, Attribute.ROVELL, 0, 0)
	return enemy


# --- Objecte i recepta -------------------------------------------------------

func test_item_is_a_throwable_rovell_weapon() -> void:
	var def := ItemDB.quitapenas()
	assert_eq(def.id, ITEM)
	assert_eq(def.display_name, "Quitapenas")
	assert_eq(def.category, ItemDef.Category.WEAPON)
	assert_eq(def.damage_type, Attribute.ROVELL, "La Quitapenas fa mal de Rovell")
	assert_eq(def.base_damage, 7.0, "La Quitapenas ha de fer 7 de mal base")
	assert_true(def.throwable, "La Quitapenas s'ha de poder llançar")
	assert_true(def.is_durable(), "Com a arma, ha de tenir durabilitat màxima")
	assert_false(Combat.is_melee(def), "Es llança, no es juga cos a cos")
	assert_true(def.icon != null, "Ha de tenir icona")
	assert_contains(def.description, "metall", "La descripció ha de parlar del metall")
	assert_contains(def.description, "cargol", "La descripció ha de parlar del cargol")
	assert_eq(ItemDB.by_id(ITEM).id, ITEM, "ItemDB ha de resoldre la Quitapenas")
	var found := false
	for item in ItemDB.all():
		if item.id == ITEM:
			found = true
	assert_true(found, "La Quitapenas ha de ser al catàleg d'objectes")


func test_recipe_uses_one_metal_and_two_screws() -> void:
	var rec := Crafting.recipe(RECIPE)
	assert_false(rec.is_empty(), "Hi ha d'haver una recepta de Quitapenas")
	assert_true(Crafting.recipe_ids().has(RECIPE),
		"La recepta s'ha de mostrar a la pantalla de fabricació")
	assert_eq(Crafting.recipe_output(RECIPE).id, ITEM,
		"La recepta ha de produir una Quitapenas")
	var materials: Dictionary = rec.get("materials", {})
	assert_eq(int(materials.get(METAL, 0)), 1, "Necessita un tros de metall")
	assert_eq(int(materials.get(SCREWS, 0)), 2, "Necessita dos cargols")
	assert_eq(StringName(rec.get("skill", &"")), Attribute.MECANICA,
		"És una arma de Rovell: es fabrica amb Mecànica")

	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	_give_materials(materials)
	assert_true(Crafting.craft(RECIPE), "Amb Mecànica 10 i materials s'ha de poder fabricar")
	assert_eq(GameState.inventory.count_of(ITEM), 1,
		"La Quitapenas fabricada ha d'entrar a l'inventari")


# --- Probabilitats d'impacte -------------------------------------------------

func test_impact_roll_boundaries() -> void:
	# 15% esmicolada.
	assert_eq(int(Quitapenas.outcome_for_roll(0.0, 0.0).get("outcome")),
		Quitapenas.Outcome.SHATTERED, "Per sota del 15% s'esmicola")
	assert_eq(int(Quitapenas.outcome_for_roll(0.1499, 0.5).get("outcome")),
		Quitapenas.Outcome.SHATTERED, "0,1499 encara s'esmicola")
	# 25% trencada, del 15% al 40%.
	assert_eq(int(Quitapenas.outcome_for_roll(0.15, 0.5).get("outcome")),
		Quitapenas.Outcome.BROKEN, "Al 15% comença el trencament")
	assert_eq(int(Quitapenas.outcome_for_roll(0.3999, 0.5).get("outcome")),
		Quitapenas.Outcome.BROKEN, "0,3999 encara es trenca")
	# 60% intacta, del 40% al 100%.
	assert_eq(int(Quitapenas.outcome_for_roll(0.40, 0.5).get("outcome")),
		Quitapenas.Outcome.INTACT, "Al 40% l'arma queda intacta")
	assert_eq(int(Quitapenas.outcome_for_roll(0.99, 0.5).get("outcome")),
		Quitapenas.Outcome.INTACT, "0,99 queda intacta")


func test_broken_weapon_recovers_only_one_material_type() -> void:
	var screws := Quitapenas.outcome_for_roll(0.2, 0.1)
	assert_eq(int(screws.get("outcome")), Quitapenas.Outcome.BROKEN)
	assert_eq(StringName(screws.get("material")), SCREWS, "Pot tornar només cargols")
	var screw_drops: Array = Quitapenas.drop_entries(screws)
	assert_eq(screw_drops.size(), 1, "Només cau un tipus de material")
	assert_eq(StringName(screw_drops[0].get("id")), SCREWS)
	assert_eq(int(screw_drops[0].get("count")), 2, "Recupera els dos cargols de la recepta")

	var metal := Quitapenas.outcome_for_roll(0.2, 0.9)
	assert_eq(StringName(metal.get("material")), METAL, "O pot tornar només metall")
	var metal_drops: Array = Quitapenas.drop_entries(metal)
	assert_eq(StringName(metal_drops[0].get("id")), METAL)
	assert_eq(int(metal_drops[0].get("count")), 1, "Recupera el tros de metall")


func test_intact_and_shattered_drops() -> void:
	var intact := Quitapenas.outcome_for_roll(0.9, 0.5)
	var drops: Array = Quitapenas.drop_entries(intact)
	assert_eq(drops.size(), 1, "La Quitapenas intacta és un sol objecte")
	assert_eq(StringName(drops[0].get("id")), ITEM)
	assert_eq(int(drops[0].get("count")), 1)

	var shattered := Quitapenas.outcome_for_roll(0.0, 0.0)
	assert_eq(int(shattered.get("outcome")), Quitapenas.Outcome.SHATTERED)
	assert_true(Quitapenas.drop_entries(shattered).is_empty(),
		"Si s'esmicola no es recupera res")


func test_impact_probabilities_match_the_design() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261112
	var total := 20000
	var shatter := 0
	var broken := 0
	var intact := 0
	for i in range(total):
		var outcome := int(Quitapenas.roll_impact(rng).get("outcome"))
		match outcome:
			Quitapenas.Outcome.SHATTERED:
				shatter += 1
			Quitapenas.Outcome.BROKEN:
				broken += 1
			_:
				intact += 1
	var shatter_ratio := float(shatter) / float(total)
	var broken_ratio := float(broken) / float(total)
	var intact_ratio := float(intact) / float(total)
	assert_true(absf(shatter_ratio - 0.15) < 0.02,
		"L'esmicolament ha de rondar el 15%% (real: %.3f)" % shatter_ratio)
	assert_true(absf(broken_ratio - 0.25) < 0.02,
		"El trencament ha de rondar el 25%% (real: %.3f)" % broken_ratio)
	assert_true(absf(intact_ratio - 0.60) < 0.02,
		"La recuperació intacta ha de rondar el 60%% (real: %.3f)" % intact_ratio)


# --- Consum i recuperació ----------------------------------------------------

func test_renaming_a_quitapenas_keeps_it_throwable() -> void:
	GameState.inventory.force_add_item(ItemDB.quitapenas(), 1)
	var result := Crafting.rename_at(0, "La Sanguinària")
	assert_true(bool(result.get("ok", false)), "La Quitapenas s'ha de poder reanomenar")
	var renamed: ItemDef = result.get("def", null) as ItemDef
	assert_true(renamed != null, "El reanomenat ha de retornar la definició")
	if renamed != null:
		assert_true(renamed.throwable,
			"Una Quitapenas reanomenada ha de continuar sent llançable")
		assert_eq(renamed.display_name, "La Sanguinària")


func test_quitapenas_stacks_in_a_single_slot() -> void:
	assert_eq(ItemDB.quitapenas().max_stack, ItemDef.UNLIMITED_STACK,
		"La Quitapenas s'ha de poder apilar sense límit en un sol espai")
	GameState.inventory.force_add_item(ItemDB.quitapenas(), 6)
	assert_eq(GameState.inventory.count_of(ITEM), 6, "Hi ha d'haver sis Quitapenes")
	assert_eq(GameState.inventory.slot_count(), 1,
		"Les Quitapenes s'han d'apilar en un sol espai de l'inventari")
	GameState.inventory.force_add_item(ItemDB.quitapenas(), 1500)
	assert_eq(GameState.inventory.count_of(ITEM), 1506,
		"Més de 999 Quitapenes també s'apilen en una sola fila")
	assert_eq(GameState.inventory.slot_count(), 1,
		"La pila de Quitapenes no es parteix encara que superi 999")
	GameState.inventory.remove_item(ITEM, 2)
	assert_eq(GameState.inventory.count_of(ITEM), 1504)
	assert_eq(GameState.inventory.slot_count(), 1,
		"La pila ha de continuar sent un sol espai després de llançar-ne")


func test_throwing_consumes_one_item() -> void:
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	GameState.inventory.force_add_item(ItemDB.quitapenas(), 2)
	var taken := Quitapenas.take_from_inventory()
	assert_true(taken != null, "S'ha de trobar la Quitapenas a l'inventari")
	if taken != null:
		assert_eq(taken.id, ITEM)
	assert_eq(GameState.inventory.count_of(ITEM), 1, "Se'n consumeix exactament una")
	assert_eq(GameState.inventory.count_of(&"pistola_plom"), 1,
		"Les armes que no es llancen no es toquen")
	GameState.inventory.remove_item(ITEM, 1)
	assert_true(Quitapenas.find_in_inventory() == null,
		"Sense Quitapenas l'inventari no n'ofereix cap")


func test_enemy_drops_the_intact_weapon_when_it_dies() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var enemy := _new_enemy(parent)
	enemy.stick_quitapenas(Quitapenas.outcome_for_roll(0.9, 0.5))
	assert_true(enemy.has_stuck_quitapenas(), "L'arma ha de quedar clavada")
	enemy.take_damage(Attribute.ROVELL, 999.0)
	assert_false(enemy.has_stuck_quitapenas(), "En morir es resol el botí pendent")
	var pickups := _pickups_in(parent)
	assert_eq(pickups.size(), 1, "Ha de deixar un pickup al cadàver")
	if pickups.size() == 1:
		assert_eq(pickups[0].item_id, ITEM, "El pickup ha de ser la Quitapenas")


func test_enemy_drops_materials_when_the_weapon_breaks() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var enemy := _new_enemy(parent)
	var result := Quitapenas.outcome_for_roll(0.2, 0.1)
	enemy.stick_quitapenas(result)
	enemy.take_damage(Attribute.ROVELL, 999.0)
	assert_true(_pickups_in(parent).is_empty(),
		"El material no ha d'aparèixer al mateix fotograma de l'impacte")
	BreakScript.spawn_loot_now(parent, enemy.global_position, result, 0, false)
	var pickups := _pickups_in(parent)
	assert_eq(pickups.size(), 1, "Una arma trencada deixa una sola pila de material")
	if pickups.size() == 1:
		assert_eq(pickups[0].item_id, SCREWS, "En aquest cas només tornen cargols")
		assert_eq(pickups[0].count, 2)


func test_enemy_drops_nothing_when_the_weapon_shatters() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var enemy := _new_enemy(parent)
	enemy.stick_quitapenas(Quitapenas.outcome_for_roll(0.0, 0.0))
	enemy.take_damage(Attribute.ROVELL, 999.0)
	assert_true(_pickups_in(parent).is_empty(),
		"Una Quitapenas esmicolada no deixa cap objecte")


# --- Connexions de joc -------------------------------------------------------

func test_projectile_node_builds_and_can_be_launched() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var projectile := ProjectileScript.new()
	parent.add_child(projectile)
	assert_gt(projectile.get_child_count(), 0, "El projectil ha de construir el model")
	projectile.global_position = Vector3(0.0, 1.0, 0.0)
	projectile.launch(
		null, null, Vector3(0.0, 1.0, -10.0),
		Quitapenas.outcome_for_roll(0.9, 0.5), ItemDB.quitapenas()
	)
	assert_eq(projectile.weapon.id, ITEM, "El projectil ha de conservar l'arma llançada")


func test_break_effect_shows_fragments() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var effect = BreakScript.spawn(
		parent, Vector3(0.0, 1.0, 0.0),
		Quitapenas.outcome_for_roll(0.2, 0.1), false
	)
	assert_true(effect != null, "S'ha de crear l'efecte de trencament")
	if effect != null:
		assert_gt(effect.get_child_count(), 0,
			"L'efecte ha de tenir fragments visibles abans de deixar el material")


func test_intact_weapon_sticks_to_a_surface() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var normal := Vector3.BACK
	var pickup := ItemPickup.spawn_drop(
		parent, Vector3(0.0, 2.0, 0.0), ITEM, 1, 0, false, normal
	)
	assert_true(pickup != null, "L'arma intacta ha de deixar un pickup a la paret")
	if pickup == null:
		return
	assert_eq(pickup.surface_normal, normal,
		"El pickup ha de recordar la normal de la superfície")
	assert_true(absf(pickup.position.y - 2.0) < 0.01,
		"L'arma clavada no s'ha de moure al terra")


func test_picking_up_quitapenas_re_equips_it_when_hand_is_empty() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	GameState.unequip(GameState.SLOT_WEAPON)
	var parent := Node3D.new()
	tree.root.add_child(parent)
	track(parent)
	var pickup := ItemPickup.new()
	pickup.item_id = ITEM
	parent.add_child(pickup)
	pickup._grab()
	assert_eq(GameState.inventory.count_of(ITEM), 1,
		"Recollir la Quitapenas l'ha de ficar a l'inventari")
	assert_true(GameState.equipped_weapon() != null,
		"Amb la mà buida, recollir una Quitapenas l'ha d'equipar")
	if GameState.equipped_weapon() != null:
		assert_eq(GameState.equipped_weapon().id, ITEM)


func test_projectile_bounces_sticks_and_lands() -> void:
	var projectile_text := _read_text("res://scripts/quitapenas_projectile.gd")
	assert_contains(projectile_text, "class_name QuitapenasProjectile",
		"Ha d'existir el projectil visible de la Quitapenas")
	assert_contains(projectile_text, "_hit_enemy", "El projectil s'ha de clavar a l'enemic")
	assert_contains(projectile_text, "BOUNCE_DAMPING", "El projectil ha de rebotar")
	assert_contains(projectile_text, "_land", "El projectil ha de caure a terra")
	assert_contains(projectile_text, "_stick_to_surface",
		"L'arma intacta s'ha de quedar clavada a la superfície")
	assert_contains(projectile_text, "_break_on_surface",
		"L'arma trencada ha de reproduir una animació de fragments")
	assert_contains(projectile_text, "QuitapenasBreakScript",
		"El projectil ha de crear l'efecte de trencament")
	assert_contains(projectile_text, "Quitapenas.is_intact",
		"Cal distingir l'impacte intacte del trencat")
	assert_contains(projectile_text, "Quitapenas.drop_entries",
		"En aturar-se ha de deixar la recuperació al món")
	var player_text := _read_text("res://scripts/player.gd")
	assert_contains(player_text, "QuitapenasProjectile", "El jugador ha de llançar el projectil")
	assert_contains(player_text, "play_throw", "Cal una animació de llançament")


func test_impact_is_not_announced_with_text() -> void:
	var hud_text := _read_text("res://scripts/hud.gd")
	assert_true(hud_text.contains("quitapenas_impact"),
		"El HUD ha de connectar el so d'impacte de la Quitapenas")
	assert_false(hud_text.contains("QUITAPENAS CLAVAT"),
		"El resultat del roll no s'ha d'anunciar per text")
	assert_contains(hud_text, "G: llançar Quitapenas",
		"El recordatori de tecles ha de mantenir [G]")
	var game_state := _read_text("res://scripts/game_state.gd")
	assert_contains(game_state, "signal quitapenas_impact",
		"El senyal ha de connectar el so d'impacte")
	var tips := _read_text("res://scripts/loading_screen.gd")
	assert_contains(tips, "QUITAPENAS", "Cal un consell de la Quitapenas a la càrrega")


func test_todo_document_records_quitapenas_sound() -> void:
	var todo := _read_text("res://documentation/FIB/TO DO.md")
	assert_contains(todo, "Quitapenas", "El TO DO ha de recollir la Quitapenas")
	assert_contains(todo, "so d'impacte", "El TO DO ha de registrar el so d'impacte")
	var agents_path := ProjectSettings.globalize_path("res://") \
		.path_join("../AGENTS.md").simplify_path()
	var agents := _read_text(agents_path)
	assert_contains(agents, "TO DO", "La regla dels pendents ha de quedar a AGENTS.md")
