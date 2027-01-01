extends Node3D
## Montjuïc a la gesta de Barcelona: mentre no es recuperen, el control de la
## pujada i la torre del telefèric són d'uns assaltants que paren camions.
## Un cop cobrada la gesta, hi ha guarnició confederada. Vegeu [[Missions principals]].

const DONE_FLAG := "gesta_barcelona_feta"
const SKIRMISHES: Array[Dictionary] = [
	{"id": "montjuic_control", "arma": "gesta_barcelona_iniciada", "guanyada": "montjuic_control_net", "enemics": [
		{"kind": &"vandalo", "ruta": [Vector3(0.0, 0.1, 40.5), Vector3(-5.0, 0.1, 37.0)]},
		{"kind": &"vandalo", "ruta": [Vector3(4.0, 0.1, 47.5), Vector3(-3.0, 0.1, 47.5)], "gir": PI},
		{"kind": &"vandalo", "ruta": [Vector3(7.0, 0.1, 40.0)], "gir": PI * 0.5}]},
	{"id": "montjuic_torre", "arma": "gesta_barcelona_iniciada", "guanyada": "montjuic_torre_neta", "enemics": [
		{"kind": &"vandalo", "ruta": [Vector3(38.0, 0.1, 42.5), Vector3(31.0, 0.1, 42.0)]},
		{"kind": &"vandalo", "ruta": [Vector3(36.0, 0.1, 50.0)], "gir": PI},
		{"kind": &"vandalo", "ruta": [Vector3(40.0, 0.1, 55.0), Vector3(32.0, 0.1, 55.0)]}]},
]

var a_poc_a_poc := false
var terreny: Node


func _ready() -> void:
	if bool(DialogueManager.get_flag(DONE_FLAG, false)):
		GestaGarrison.place(self, "montjuic_gesta_guarda", [[Vector3(0.0, 0.2, 41.0), 0.0], [Vector3(38.0, 0.2, 49.0), 1.5]], terreny)
		return
	for sheet in SKIRMISHES:
		WarSkirmish.place(self, sheet, terreny)
