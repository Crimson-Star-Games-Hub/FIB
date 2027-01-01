extends Node3D
## Zona Cero: el pla de vidre on el Purgatorio fa les penitències. Vegeu
## [[Missions principals]].

const GLASS := Vector3(0.0, 0.15, -37.5)

var a_poc_a_poc := false
var terreny: Node


func _ready() -> void:
	DialoguePoint.place(self, GLASS, "[E] Mirar el pla de vidre", &"zona_cero_genolls",
		{"flag": "penitencia_iniciada", "value": true}, Vector3(0.0, 0.4, 0.0))
