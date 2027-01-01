extends "res://scripts/npc_roster_spawner.gd"
## Gent de **Puerto Hundido · El Cabanyal**. La Remei porta barca, en Ximo ven taronges i l'Amparo sala peix.
##
## L'Amparo i en Vicent, el canyisser d'El Cauce (`puerto_cauce_spawner.gd`), treballen d'amagat per a la Segona
## Gran Horda, i és l'única presència que hi té: cap bandera, cap campament i cap facció a la fitxa. Es descobreix
## parlant amb uns i altres; si s'explica a la Delegada Clara, a Zaragoza, se'ls enduen.

## El jugador ho ha explicat a la Confederació.
const DENOUNCED_FLAG := "puerto_agents_denunciats"
const DECK := 0.65


static func agents_hi_son() -> bool:
	return not bool(DialogueManager.get_flag(DENOUNCED_FLAG, false))


func persistent_prefix() -> String:
	return "puerto"


func defaults() -> Dictionary:
	return {"faction": &"", "sleeps_at_night": false, "detection_radius": 4.0}


func roster() -> Array:
	var out: Array = [
		{
			"id": "Remei", "display_name": "Remei",
			"model_id": &"puerto_barquera", "dialogue_id": &"puerto_barquera",
			"position": Vector3(-4.7, DECK, 33.4), "yaw": -PI * 0.78,
		},
		{
			"id": "Ximo", "display_name": "Ximo",
			"model_id": &"puerto_paradista", "dialogue_id": &"puerto_paradista",
			"position": Vector3(-2.7, DECK, 11.4), "yaw": -PI * 0.5,
		},
	]
	if agents_hi_son():
		out.append({
			"id": "Amparo", "display_name": "Amparo",
			"model_id": &"puerto_salaonera", "dialogue_id": &"puerto_salaonera",
			"position": Vector3(-34.6, DECK, 24.0), "yaw": -PI * 0.5,
		})
	return out
