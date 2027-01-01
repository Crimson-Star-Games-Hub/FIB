extends Node3D
## El Dique de Puerto Hundido: la colla que hi desembarca barcasses robades
## (gesta de la Confederació), la guarnició que la substitueix i l'enviat de la
## Guàrdia Atlàntica.
##
## L'enviat només hi és un cop El Cambista ha obert la cita (`cambista_cita_guarda`),
## vora el vaixell encallat. Si el jugador ja li ha lliurat la peça, continua
## al moll amb un text curt. Vegeu [[Missions principals]].

var a_poc_a_poc := false
var terreny: Node

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")
const ENVOY_POS := Vector3(10.0, 0.8, -26.0)

## Passada la reixa, entre les bombes i el dic sec: qui entra pel Cabanyal o ve
## de Barcelona els veu abans que ells no el tinguin a tret.
const RAIDERS := [
	{"kind": &"horda", "ruta": [Vector3(2.0, 0.6, -40.0), Vector3(-4.0, 0.6, -40.0)]},
	{"kind": &"portuari", "ruta": [Vector3(10.0, 0.6, -38.0)], "gir": PI},
	{"kind": &"horda", "ruta": [Vector3(4.0, 0.6, -36.0), Vector3(12.0, 0.6, -34.0)]},
	{"kind": &"portuari", "ruta": [Vector3(20.0, 0.6, -38.0)], "gir": PI * 0.5},
]
## Els que no hi són si ja ningú no els avisa de quina barcassa va plena.
const WARNED := 1
const CABANYAL := preload("res://scripts/puerto_hundido_spawner.gd")


## La colla que té el Dique. L'Amparo i en Vicent els avisen; sense ells, en són menys.
static func skirmish() -> Dictionary:
	return {"id": "dique", "arma": "gesta_puerto_iniciada", "guanyada": "dique_control_net",
		"enemics": RAIDERS.slice(0, RAIDERS.size() if CABANYAL.agents_hi_son() else RAIDERS.size() - WARNED)}


func _ready() -> void:
	if bool(DialogueManager.get_flag("gesta_puerto_feta", false)):
		GestaGarrison.place(self, "puerto_gesta_guarda", [[Vector3(3.5, 0.8, -58.0), PI], [Vector3(8.0, 0.8, -58.0), PI]], terreny)
	else:
		WarSkirmish.place(self, skirmish(), terreny)
	if not bool(DialogueManager.get_flag("cambista_cita_guarda", false)):
		return
	var sheet := {
		"id": "OficialGuarda",
		"display_name": "Oficial de les illes",
		"model_id": &"oficial_illes",
		"dialogue_id": &"guardia_enviat",
		"position": ENVOY_POS, "yaw": PI,
		"faction": &"",
		"persistent_id": &"guardia_enviat",
		"death_flag": &"guardia_enviat_mort",
	}
	var npc: NPC = NpcFactoryScript.spawn(self, sheet)
	if terreny != null and npc != null and terreny.has_method("assenta_un"):
		terreny.call("assenta_un", npc)
