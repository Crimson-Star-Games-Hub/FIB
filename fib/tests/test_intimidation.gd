@tool
extends McpTestSuite
## Tests de la mecànica d'Autoritat en combat: probabilitat d'intimidar,
## reducció de mal, cooldown, immunitat dels robots, final del combat i
## feedback discret.

const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const NPC_SCRIPT := "res://scripts/npc.gd"
const MARKER_SCRIPT := "res://scripts/intimidation_marker.gd"
const LOADING_SCRIPT := "res://scripts/loading_screen.gd"


func suite_name() -> String:
	return "intimidation"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _near(a: float, b: float, epsilon := 0.0001) -> bool:
	return absf(a - b) <= epsilon


## Autoritat 100 → 50% de probabilitat. La meitat restant és el cooldown.
func test_chance_is_half_the_authority() -> void:
	assert_true(_near(Intimidation.chance(0), 0.0), "Sense Autoritat no hi ha intimidació")
	assert_true(_near(Intimidation.chance(50), 0.25), "Autoritat 50 ha de ser un 25%")
	assert_true(_near(Intimidation.chance(100), 0.5), "Autoritat 100 ha de ser un 50%")
	assert_true(_near(Intimidation.chance(37), 0.185), "La probabilitat ha de ser proporcional")


## Reducció: 10% base + Autoritat/5 en punts percentuals.
func test_damage_reduction_scales_with_authority() -> void:
	assert_true(_near(Intimidation.damage_reduction(0), 0.10),
		"Sense Autoritat, la reducció base ha de ser del 10%")
	assert_true(_near(Intimidation.damage_reduction(50), 0.20),
		"Autoritat 50 ha de reduir un 20%")
	assert_true(_near(Intimidation.damage_reduction(100), 0.30),
		"Autoritat 100 ha de reduir un 30%")

	var state := Intimidation.new()
	assert_true(_near(state.damage_multiplier(100), 1.0),
		"Sense intimidació no es redueix res")
	state.try_intimidate(100, true, 0.0)
	assert_true(_near(state.damage_multiplier(100), 0.70),
		"Intimidat amb Autoritat 100, el mal ha de quedar al 70%")


## El cooldown d'1 s bloqueja els intents encara que la tirada sigui bona.
func test_attempt_has_one_second_cooldown() -> void:
	var state := Intimidation.new()
	assert_false(state.try_intimidate(100, true, 0.75),
		"Una tirada per sobre del 50% no ha d'intimidar")
	assert_true(state.cooldown_left() > 0.0, "El intent ha d'activar el cooldown")
	assert_false(state.try_intimidate(100, true, 0.0),
		"Durant el cooldown no es pot tornar a intimidar encara que surti bé")
	state.advance(0.99, true)
	assert_false(state.try_intimidate(100, true, 0.0),
		"Amb 0,99 s encara ha de faltar una mica")
	state.advance(0.02, true)
	assert_true(state.try_intimidate(100, true, 0.0),
		"Passat 1 s, el pròxim atac pot intimidar")
	assert_true(state.intimidated, "L'atacant ha de quedar intimidat")
	assert_false(state.try_intimidate(100, true, 0.0),
		"Un atacant ja intimidat no ha de tornar a tirar")


## La intimidació s'esvaeix quan el combat s'ha acabat (gràcia de 5 s).
func test_intimidation_ends_with_combat() -> void:
	var state := Intimidation.new()
	state.try_intimidate(100, true, 0.0)
	assert_true(state.intimidated, "Ha d'estar intimidat")
	assert_false(state.advance(4.9, false),
		"El combat encara no s'ha donat per acabat")
	assert_true(state.intimidated, "Fins al final del combat s'ha de mantenir")
	assert_true(state.advance(0.2, false), "Passats 5 s sense combat s'ha d'esvair")
	assert_false(state.intimidated, "Ja no ha d'estar intimidat")

	state.try_intimidate(100, true, 0.0)
	assert_false(state.advance(10.0, true),
		"Si el combat segueix viu, la intimidació no s'esvaeix")
	assert_true(state.intimidated, "En combat actiu s'ha de mantenir")


## Els robots no es deixen intimidar encara que l'Autoritat sigui màxima.
func test_robots_are_immune() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return

	var previous := gs.get_attribute(Attribute.AUTORITAT)
	gs.stats.set_attribute(Attribute.AUTORITAT, 100)

	var human := Enemy.new()
	tree.root.add_child(human)
	track(human)
	human.is_robot = false
	assert_true(human.can_be_intimidated(), "Un enemic orgànic s'ha de poder intimidar")
	assert_true(human.try_intimidate(0.0), "Amb Autoritat 100 i tirada 0 ha d'intimidar-se")
	assert_true(human.is_intimidated(), "L'enemic ha de quedar intimidat")
	assert_true(human._intimidation_marker.visible,
		"Ha d'aparèixer el galó discret sobre l'enemic")

	var robot := Enemy.new()
	tree.root.add_child(robot)
	track(robot)
	robot.is_robot = true
	assert_false(robot.can_be_intimidated(), "Un robot no es pot intimidar")
	assert_false(robot.try_intimidate(0.0), "Ni amb tirada 0 s'ha d'intimidar un robot")
	assert_false(robot.is_intimidated(), "El robot ha de quedar immune")
	assert_false(robot._intimidation_marker.visible,
		"Un robot immune no ha de mostrar cap galó")

	gs.stats.set_attribute(Attribute.AUTORITAT, previous)


## Un enemic intimidat ha d'aplicar el multiplicador de mal del 70%.
func test_enemy_reduces_damage_after_intimidation() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return

	var previous_authority := gs.get_attribute(Attribute.AUTORITAT)
	var previous_ratio := gs.health.current_hp() / maxf(gs.health.max_hp(), 1.0)
	var previous_blocking := gs.blocking
	var previous_invincible := gs.cheat_invincible
	gs.blocking = false
	gs.cheat_invincible = false
	gs.stats.set_attribute(Attribute.AUTORITAT, 100)

	var enemy := Enemy.new()
	tree.root.add_child(enemy)
	track(enemy)
	enemy.attack_type = Attribute.VIOLENCIA
	enemy.attack_damage = 100.0

	var expected_full := gs.health.compute_damage(Attribute.VIOLENCIA, 100.0)
	gs.health.revive(1.0)
	var before_full := gs.health.current_hp()
	enemy._deal_damage_to_player()
	var full_applied := before_full - gs.health.current_hp()
	assert_true(_near(full_applied, expected_full, 0.01),
		"El primer cop ha de fer el mal normal")

	enemy.reset_intimidation()
	assert_true(enemy.try_intimidate(0.0), "Cal forçar la intimidació per a la prova")
	gs.health.revive(1.0)
	var before_reduced := gs.health.current_hp()
	enemy._deal_damage_to_player()
	var reduced_applied := before_reduced - gs.health.current_hp()
	var expected_reduced := gs.health.compute_damage(Attribute.VIOLENCIA, 70.0)
	assert_true(_near(reduced_applied, expected_reduced, 0.01),
		"Amb Autoritat 100, el segon cop ha de fer un 30% menys")

	gs.stats.set_attribute(Attribute.AUTORITAT, previous_authority)
	gs.blocking = previous_blocking
	gs.cheat_invincible = previous_invincible
	gs.health.revive(previous_ratio)


## El feedback ha de ser discret i els NPCs hostils també han d'usar el sistema.
func test_discreet_feedback_and_reuse() -> void:
	assert_true(IntimidationMarker.ALPHA_MAX <= 0.5,
		"El galó ha de ser molt transparent")
	assert_true(IntimidationMarker.BOB_AMPLITUDE <= 0.05,
		"El moviment del galó ha de ser mínim")

	var enemy_text := _read_text(ENEMY_SCRIPT)
	assert_contains(enemy_text, "IntimidationMarker", "L'enemic ha de reutilitzar el galó")
	assert_contains(enemy_text, "intimidation_damage_multiplier",
		"El mal de l'enemic ha de passar pel multiplicador")
	assert_contains(enemy_text, "is_robot", "Cal poder marcar robots immunes")

	var npc_text := _read_text(NPC_SCRIPT)
	assert_contains(npc_text, "IntimidationMarker", "Els NPCs hostils també han de mostrar el galó")
	assert_contains(npc_text, "intimidation_damage_multiplier",
		"Els NPCs hostils també han de reduir el mal")

	var tips := _read_text(LOADING_SCRIPT)
	assert_contains(tips, "AUTORITAT · Amb Autoritat alta",
		"Cal un consell de la pantalla de càrrega per a la mecànica")
	assert_contains(_read_text(MARKER_SCRIPT), "look_at",
		"El galó ha de mirar la càmera perquè es vegi discretament")
