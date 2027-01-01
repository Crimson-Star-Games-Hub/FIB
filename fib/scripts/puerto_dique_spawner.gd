extends Node3D
## L'enviat de la Guàrdia Atlàntica al Dique de Puerto Hundido.
##
## Només hi és un cop El Cambista ha obert la cita (`cambista_cita_guarda`),
## vora el vaixell encallat. Si el jugador ja li ha lliurat la peça, continua
## al moll amb un text curt. Vegeu [[Missions principals]].

var a_poc_a_poc := false
var terreny: Node

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")
const ENVOY_POS := Vector3(10.0, 0.8, -26.0)


func _ready() -> void:
	# Conseqüència de la gesta: Puerto assegurat, el control és confederat.
	if bool(DialogueManager.get_flag("gesta_puerto_feta", false)):
		for i in range(2):
			var guard: NPC = NpcFactoryScript.spawn(self, {
				"id": "GuardaDique%d" % i, "display_name": "Guàrdia de la CdE",
				"model_id": &"guarda", "dialogue_id": &"",
				"faction": &"confederacio_ebre",
				"persistent_id": StringName("puerto_gesta_guarda_%d" % i),
				"death_flag": StringName("puerto_gesta_guarda_%d_mort" % i),
				"position": Vector3(3.5 + float(i) * 4.5, 0.8, -58.0), "yaw": PI,
				"sleeps_at_night": false, "faction_guard": true,
				"combat_weapon": &"pistola_plom",
			})
			if terreny != null and guard != null and terreny.has_method("assenta_un"):
				terreny.call("assenta_un", guard)
	if not bool(DialogueManager.get_flag("cambista_cita_guarda", false)):
		return
	var sheet := {
		"id": "OficialGuarda",
		"display_name": "Oficial de la Guàrdia Atlàntica",
		"model_id": &"guarda",
		"dialogue_id": &"guardia_enviat",
		"position": ENVOY_POS, "yaw": PI,
		"faction": &"",
		"persistent_id": &"guardia_enviat",
		"death_flag": &"guardia_enviat_mort",
	}
	var npc: NPC = NpcFactoryScript.spawn(self, sheet)
	if terreny != null and npc != null and terreny.has_method("assenta_un"):
		terreny.call("assenta_un", npc)
