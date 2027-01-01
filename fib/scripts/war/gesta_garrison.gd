class_name GestaGarrison
extends RefCounted
## Guàrdies confederats que ocupen un lloc quan el jugador l'ha netejat i la
## Delegada ja ho sap: la prova que la gesta ha servit d'alguna cosa.

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")


## `spots`: posició i gir de cada guàrdia. `prefix` fa els identificadors estables.
static func place(parent: Node3D, prefix: String, spots: Array, terrain: Node) -> void:
	for i in spots.size():
		var guard: NPC = NpcFactoryScript.spawn(parent, {
			"id": "%s%d" % [prefix.to_pascal_case(), i], "display_name": "Guàrdia de la CdE",
			"model_id": &"guarda", "dialogue_id": &"", "faction": Faction.CONFEDERACIO_EBRE,
			"persistent_id": StringName("%s_%d" % [prefix, i]), "death_flag": StringName("%s_%d_mort" % [prefix, i]),
			"position": spots[i][0], "yaw": spots[i][1], "sleeps_at_night": false,
			"faction_guard": true, "combat_weapon": &"pistola_plom",
		})
		if guard != null and terrain != null and terrain.has_method("assenta_un"):
			terrain.call("assenta_un", guard)
