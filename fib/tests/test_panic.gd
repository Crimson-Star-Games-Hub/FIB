@tool
extends McpTestSuite
## Pànic dels NPCs neutrals: quan el jugador ataca algú, els neutrals de la
## zona fugen i s'amaguen, mentre que els guàrdies queden fora del pànic i
## responen amb l'alerta de facció.


## NPC lleuger per a les proves: sense models, prompts ni àrea de detecció.
class FakeNpc:
	extends NPC

	## Resultat simulat del raig de visió cap al jugador.
	var sees := true

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass

	func has_line_of_sight_to_player() -> bool:
		return sees

	func sees_player() -> bool:
		return sees


func suite_name() -> String:
	return "panic"


func setup() -> void:
	NpcPanic.reset()
	FactionAlert.reset()


func teardown() -> void:
	NpcPanic.reset()
	FactionAlert.reset()


func _spawn(display: String, pos: Vector3, faction := &"", guard := false) -> FakeNpc:
	var tree := Engine.get_main_loop() as SceneTree
	var npc := FakeNpc.new()
	track(npc)
	npc.display_name = display
	npc.dialogue_id = &"cambrer"
	npc.faction = faction
	npc.faction_guard = guard
	npc.position = pos
	tree.root.add_child(npc)
	return npc


func _player_at(pos: Vector3) -> Node3D:
	var tree := Engine.get_main_loop() as SceneTree
	var player := Node3D.new()
	track(player)
	player.add_to_group("player")
	player.position = pos
	tree.root.add_child(player)
	return player


## Atacar un neutral fa fugir els altres neutrals de la zona, però no els
## guàrdies ni els que són massa lluny.
func test_attack_makes_nearby_neutrals_flee() -> void:
	_player_at(Vector3.ZERO)
	var victim := _spawn("Víctima", Vector3(0, 0, 0))
	var bystander := _spawn("Veí", Vector3(3, 0, 0))
	var guard := _spawn("Guàrdia", Vector3(4, 0, 0), &"raso", true)
	var far_npc := _spawn("Llunyà", Vector3(80, 0, 0))

	victim.take_damage(Attribute.VIOLENCIA, 10.0)

	assert_true(victim.is_hostile(), "La víctima s'ha de defensar com abans")
	assert_false(victim.is_fleeing(), "La víctima no ha de fugir: planta cara")
	assert_true(bystander.is_fleeing(), "Un neutral a prop ha de fugir")
	assert_false(bystander.is_available_for_chatter(), "Un fugitiu no pot conversar")
	assert_false(guard.is_fleeing(), "Els guàrdies no s'amaguen")
	assert_false(far_npc.is_fleeing(), "Els NPC fora de la zona no han de reaccionar")
	assert_true(NpcPanic.pending_comments() > 0, "Els fugitius han de comentar la por")


## La fuga allunya l'NPC; quan perd de vista el jugador s'amaga, i quan el
## perill marxa torna a la rutina.
func test_flee_moves_away_and_hides() -> void:
	var player := _player_at(Vector3(0, 0, 3))
	var npc := _spawn("Fugitiu", Vector3(0, 0, 0))
	npc.patrol_route = [Vector3(0, 0, 0), Vector3(0, 0, 4)]
	npc.flee_from_threat(player.position)
	assert_true(npc.is_fleeing(), "Cal començar a fugir")
	var start := npc.global_position
	for i in range(60):
		npc._physics_process(1.0 / 60.0)
	var moved := Vector2(
		npc.global_position.x - start.x, npc.global_position.z - start.z
	).length()
	assert_true(moved > 0.5, "El fugitiu s'ha d'allunyar del perill")
	assert_false(npc.is_hiding(), "Mentre veu el jugador encara ha de córrer")

	# Ja no el veu: es para i s'amaga.
	npc.sees = false
	npc._physics_process(1.0 / 60.0)
	assert_true(npc.is_hiding(), "En perdre de vista el jugador s'ha d'amagar")

	# El jugador se'n va: després del temps de gràcia recupera la rutina.
	player.global_position = Vector3(100, 0, 100)
	for i in range(200):
		npc._physics_process(1.0 / 60.0)
	assert_false(npc.is_fleeing(), "Sense perill ha de deixar de fugir")
	assert_false(npc.is_hiding(), "I sortir de l'amagatall")
	assert_eq(npc.patrol_route.size(), 2, "Ha de conservar la patrulla")


## El pànic no ha de trencar el brot del virus: qui ja corre sense rumb no
## entra al mode de fugida.
func test_fear_does_not_override_outbreak_panic() -> void:
	var npc := _spawn("Convidat", Vector3.ZERO)
	npc.panic_wander(Vector3.ZERO, 4.0, 5.0)
	assert_true(npc.is_panicking(), "Cal estar en pànic del brot")
	npc.flee_from_threat(Vector3(2, 0, 0))
	assert_true(npc.is_panicking(), "El brot segueix manant")
	assert_false(npc.is_fleeing(), "No s'ha de convertir en fuga d'agressió")


## Un NPC marcat com a immune al pànic (per exemple, el pagador d'una missió)
## no fuig ni s'amaga encara que hi hagi una agressió a prop: sempre es pot parlar.
func test_panic_immune_npc_does_not_flee() -> void:
	_player_at(Vector3.ZERO)
	var victim := _spawn("Víctima", Vector3.ZERO)
	var essential := _spawn("Essencial", Vector3(2, 0, 0))
	essential.panic_immune = true

	victim.take_damage(Attribute.VIOLENCIA, 10.0)

	assert_true(victim.is_hostile(), "La víctima s'ha de defensar")
	assert_false(essential.is_fleeing(), "Un NPC immune al pànic no ha de fugir")
	essential.flee_from_threat(Vector3(1, 0, 0))
	assert_false(essential.is_fleeing(),
		"Ni tan sols una crida directa a fugir no l'ha de fer amagar")


## Atacar un guàrdia tampoc no ha de fer fugir la resta de guàrdies.
func test_guards_never_hide() -> void:
	_player_at(Vector3.ZERO)
	var victim_guard := _spawn("Guàrdia atacat", Vector3.ZERO, &"raso", true)
	var other_guard := _spawn("Guàrdia veí", Vector3(2, 0, 0), &"raso", true)
	var bystander := _spawn("Veí", Vector3(3, 0, 0), &"raso")

	victim_guard.take_damage(Attribute.VIOLENCIA, 10.0)

	assert_false(victim_guard.is_fleeing(), "El guàrdia atacat no fuig")
	assert_false(other_guard.is_fleeing(), "Cap guàrdia no fuig")
	assert_true(bystander.is_fleeing(), "Els neutrals de la facció sí que fugen")
