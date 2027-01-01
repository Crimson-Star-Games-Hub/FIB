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
