@tool
extends McpTestSuite
## Guàrdies: qui vigila un lloc planta cara i porta arma; no fuig.

const RosterSpawner := preload("res://scripts/npc_roster_spawner.gd")
const GUARD_NAMES: Array[String] = ["Guàrdia de la CdE", "Vigilante de Carreteres"]
const SPAWNERS: Array[String] = [
	"res://scripts/zaragoza_asamblea_spawner.gd", "res://scripts/raso_npc_spawner.gd",
]


func suite_name() -> String:
	return "guards"


func test_guards_have_the_role_and_a_weapon() -> void:
	var found := 0
	for path in SPAWNERS:
		var spawner = track(Node3D.new())
		spawner.set_script(load(path))
		for sheet in spawner.full_roster():
			if not String(sheet.get("display_name", "")) in GUARD_NAMES:
				continue
			found += 1
			assert_true(bool(sheet.get("faction_guard", false)),
				"%s ha de ser guàrdia" % sheet["display_name"])
			assert_true(ItemDB.by_id(sheet.get("combat_weapon", &"")) != null,
				"%s ha de portar arma" % sheet["display_name"])
			assert_false(StringName(sheet.get("faction", &"")).is_empty(),
				"%s ha de tenir facció: si no, ningú l'avisa" % sheet["display_name"])
	assert_eq(found, 3, "Dos guàrdies a l'Assemblea de Zaragoza i un a la carretera")


func test_a_guard_does_not_flee() -> void:
	var npc := NPC.new()
	npc.display_name = "Guàrdia de la CdE"
	npc.faction = &"confederacio_ebre"
	npc.faction_guard = true
	track(npc)
	(Engine.get_main_loop() as SceneTree).root.add_child(npc)
	npc.flee_from_threat(Vector3(1, 0, 0))
	assert_false(npc.is_fleeing(), "Un guàrdia fa front")
