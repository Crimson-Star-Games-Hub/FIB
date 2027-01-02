extends Node3D
## L'escorta android de la recollida de la peça a la Platja del Naufragi.
##
## Només apareix un cop la Salma ha detectat l'estela (`salma_estela_fet`): l'android espera el transport cap a
## ZEM-005 rondant la balisa, a la sorra oberta de ponent del buc, i es veu de cara tan bon punt s'arriba a la
## cala. Porta la clau orbital al xassís. Si ja és mort, el cadàver queda on va caure i la balisa calla. El punt de
## recollida és el mateix de l'àrea de missió `recollida_peca` i del waypoint de `estela_peca`. Vegeu
## [[Missions principals]].

var a_poc_a_poc := false
var terreny: Node

const ANDROID_ID := &"guardia_peca"
const PICKUP_POS := Vector3(-9.0, 0.25, -9.0)
const PATROL := [
	Vector3(-9.0, 0.25, -9.0),
	Vector3(-14.5, 0.25, -10.0),
	Vector3(-5.0, 0.25, -11.5),
]
const BEACON_POS := Vector3(-10.5, 0.0, -12.6)


func _ready() -> void:
	if not bool(DialogueManager.get_flag("salma_estela_fet", false)):
		return
	# Per ruta, no per `class_name`: així funciona també sense la caché global.
	var android: Node3D = load("res://scripts/guardia_android.gd").new()
	android.name = "AndroidGuarda"
	android.persistent_id = ANDROID_ID
	var record: Dictionary = GameState.get_dead_enemy(ANDROID_ID)
	if record.is_empty():
		for point in PATROL:
			android.patrol_points.append(point)
		android.position = PICKUP_POS
	else:
		android.spawn_as_corpse = true
		android.position = record.get("position", PICKUP_POS) as Vector3
		android.rotation.y = float(record.get("yaw", 0.0))
	add_child(android)
	if terreny != null and terreny.has_method("assenta_un"):
		terreny.call("assenta_un", android)
	var beacon: Node3D = load("res://scripts/guardia_beacon.gd").new()
	beacon.name = "Balisa"
	beacon.position = BEACON_POS
	beacon.guard = android
	add_child(beacon)
