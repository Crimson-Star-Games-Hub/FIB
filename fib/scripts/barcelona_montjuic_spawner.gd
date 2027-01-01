extends Node3D
## Conseqüència de la gesta de Barcelona: un cop assegurat el control de
## Montjuïc, hi ha guarnició confederada al control i a la torre. Abans, la
## muntanya és buida de guàrdies formals. Vegeu [[Missions principals]].

var a_poc_a_poc := false
var terreny: Node

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")


func _ready() -> void:
	if not bool(DialogueManager.get_flag("gesta_barcelona_feta", false)):
		return
	var spots := [Vector3(0.0, 0.2, 43.0), Vector3(38.0, 0.2, 48.0)]
	for i in range(spots.size()):
		var guard: NPC = NpcFactoryScript.spawn(self, {
			"id": "GuardaMontjuic%d" % i, "display_name": "Guàrdia de la CdE",
			"model_id": &"guarda", "dialogue_id": &"",
			"faction": &"confederacio_ebre",
			"persistent_id": StringName("montjuic_gesta_guarda_%d" % i),
			"death_flag": StringName("montjuic_gesta_guarda_%d_mort" % i),
			"position": spots[i], "yaw": float(i) * 1.5,
			"sleeps_at_night": false, "faction_guard": true,
			"combat_weapon": &"pistola_plom",
		})
		if terreny != null and guard != null and terreny.has_method("assenta_un"):
			terreny.call("assenta_un", guard)
