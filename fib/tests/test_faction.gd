@tool
extends McpTestSuite
## Alerta de facció: atacar un membre d'El Raso fa que els guàrdies de la
## facció s'hi tornin hostils només si tenen contacte visual, i que es calmín
## quan passen uns segons sense veure el jugador.

const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const AJUNTAMENT_SPAWNER := "res://scripts/ajuntament_spawner.gd"


## NPC lleuger per a les proves: no carrega models ni àrees de detecció i
## permet decidir si "veu" el jugador sense dependre del motor de física.
class FakeGuard:
	extends NPC

	var sees := false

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
	return "faction"


func setup() -> void:
	FactionAlert.reset()


func teardown() -> void:
	FactionAlert.reset()


func _spawn(faction: StringName, guard: bool, sees: bool) -> FakeGuard:
	var tree := Engine.get_main_loop() as SceneTree
	var npc := FakeGuard.new()
	track(npc)
	npc.faction = faction
	npc.faction_guard = guard
	npc.sees = sees
	npc.max_hp = 100.0
	tree.root.add_child(npc)
	return npc


## Atacar un membre de la facció posa tota la facció en alerta, però només
## s'hi tornen hostils els guàrdies que ja el veuen. Un guàrdia cec espera, i
## si més tard guanya contacte visual mentre l'alerta dura, s'hi afegeix.
func test_attack_faction_member_alerts_only_visible_guards() -> void:
	var victim := _spawn(&"raso", false, true)
	var visible_guard := _spawn(&"raso", true, true)
	var blind_guard := _spawn(&"raso", true, false)
	var other_faction_guard := _spawn(&"altres", true, true)

	victim.take_damage(Attribute.VIOLENCIA, 1.0)

	assert_true(FactionAlert.is_alerted(&"raso"), "Atacar un membre ha d'alertar la facció")
	assert_true(victim.is_hostile(), "La víctima s'ha de defensar")
	assert_true(visible_guard.is_hostile(), "El guàrdia que el veu ha d'atacar de seguida")
	assert_false(blind_guard.is_hostile(), "Un guàrdia sense contacte visual no s'ha de moure")
	assert_false(other_faction_guard.is_hostile(), "Una altra facció no s'ha de veure afectada")

	# El guàrdia cec finalment veu el jugador mentre l'alerta encara és activa.
	blind_guard.sees = true
	FactionAlert._scan_faction("raso")
	assert_true(blind_guard.is_hostile(), "En guanyar contacte visual s'ha d'unir al combat")


## Quan cap membre hostil no veu el jugador durant prou estona, la facció es
## calma: els guàrdies deixen de perseguir-lo i recuperen la patrulla.
func test_faction_calms_after_losing_sight() -> void:
	var guard := _spawn(&"raso", true, true)
	guard.patrol_route = [Vector3(1, 0, 1), Vector3(2, 0, 2)]
	FactionAlert.provoke(&"raso")

	assert_true(guard.is_hostile(), "Amb contacte visual s'ha de tornar hostil")
	assert_eq(guard.patrol_route.size(), 0, "Mentre combat no ha de patrullar")
	assert_eq(guard.collision_layer, 3, "Mentre combat ha d'estar a la capa d'enemics")

	guard.sees = false
	FactionAlert._physics_process(FactionAlert.CALM_AFTER_SECONDS + 0.5)

	assert_false(FactionAlert.is_alerted(&"raso"), "Després del temps de calma l'alerta ha de desaparèixer")
	assert_false(guard.is_hostile(), "El guàrdia ha de tornar a ser neutral")
	assert_eq(guard.collision_layer, 1, "Ha de tornar a la capa normal")
	assert_eq(guard.patrol_route.size(), 2, "Ha de recuperar la patrulla")


## L'opció «ATACAR» d'un diàleg també ha d'encendre l'alerta de la facció.
func test_dialogue_combat_provokes_faction() -> void:
	var guard := _spawn(&"raso", true, true)
	var alcalde := _spawn(&"raso", false, false)
	alcalde.dialogue_id = &"alcalde"

	alcalde._on_combat_requested(&"alcalde")

	assert_true(alcalde.is_hostile(), "L'Alcalde s'ha de tornar hostil en triar ATACAR")
	assert_true(FactionAlert.is_alerted(&"raso"), "El combat per diàleg ha d'alertar la facció")
	assert_true(guard.is_hostile(), "El guàrdia que el veu s'hi ha d'afegir")


## Un NPC sense jugador a prop no pot tenir contacte visual (no ha de petar).
func test_npc_without_player_has_no_sight() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var npc := NPC.new()
	track(npc)
	npc.faction = &"raso"
	tree.root.add_child(npc)
	assert_false(npc.has_line_of_sight_to_player(), "Sense jugador no hi ha contacte visual")


## Els spawners han de marcar els guàrdies correctes perquè el sistema genèric
## els reconegui sense codi específic per NPC.
func test_faction_spawners_tag_guards() -> void:
	var raso = load(RASO_SPAWNER)
	var ajuntament = load(AJUNTAMENT_SPAWNER)
	assert_true(raso != null and ajuntament != null, "Els spawners han de carregar")

	var raso_consts: Dictionary = raso.get_script_constant_map()
	assert_eq(String(raso_consts.get("FACTION", "")), "raso",
		"Els NPC de El Raso han de pertànyer a la facció raso")
	var sargento: Dictionary = _sheets(RASO_SPAWNER)["Sargento"]
	assert_eq(StringName(sargento["faction"]), &"raso")
	assert_true(bool(sargento.get("faction_guard", false)),
		"El Sargento ha de ser guàrdia de la facció")

	var ajuntament_consts: Dictionary = ajuntament.get_script_constant_map()
	assert_eq(String(ajuntament_consts.get("FACTION", "")), "raso",
		"L'Ajuntament també ha de ser de la facció raso")
	assert_true((ajuntament_consts.get("FACTION_GUARDS", []) as Array).has("Carlos"),
		"En Carlos ha de ser guàrdia de la facció")

## Fitxes que crea un spawner, indexades pel nom visible.
func _sheets(path: String) -> Dictionary:
	var spawner: Node = (load(path) as GDScript).new()
	var out := {}
	for sheet in spawner.call("full_roster"):
		out[String(sheet["display_name"])] = sheet
	spawner.free()
	return out
