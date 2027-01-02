class_name NorthWall
extends Node3D
## El tros de muralla nord que la Horda esbotza per baixar a les comportes: dos trams de `CDE_Mur` a cada mur.
## Mentre el Control Norte aguanta són sencers; després hi ha un pas de quatre metres amb runa a banda i banda.

const SEGMENT := "CDE_Mur"
const LINES: Array[float] = [-87.0, -72.0]
const SEGMENTS: Array[float] = [-44.0, -48.0]
## Runa als brancals: [posició respecte de la línia, gir en graus].
const DEBRIS: Array = [[Vector3(-49.2, 4.97, 0.0), 82.0], [Vector3(-42.8, 4.97, 0.2), 100.0], [Vector3(-49.0, 4.97, 2.0), 20.0]]
const FUSE := 3.2
const BLAST_DAMAGE := 60.0
const BLAST_RADIUS := 5.0

var _whole: Node3D


func _ready() -> void:
	name = "MurNord"
	if EbreFront.control_fallen(DialogueManager.flags):
		_rubble()
		return
	_whole = Node3D.new()
	_whole.name = "Sencer"
	add_child(_whole)
	for z in LINES:
		for x in SEGMENTS:
			CityKit.spawn(_whole, SEGMENT, Vector3(x, 5.0, z), 180.0, true)


func is_open() -> bool:
	return _whole == null


## Les càrregues de la Horda: una per mur.
func blow() -> void:
	if is_open():
		return
	for z in LINES:
		WarShell.drop(self, Vector3(-46.0, 5.0, z), FUSE, BLAST_DAMAGE, BLAST_RADIUS)
	get_tree().create_timer(FUSE, false).timeout.connect(open)


func open() -> void:
	if is_open():
		return
	_whole.queue_free()
	_whole = null
	_rubble()


func _rubble() -> void:
	for z in LINES:
		for row: Array in DEBRIS:
			ReservaAssets.spawn(self, "RV_RubbleMedium", (row[0] as Vector3) + Vector3(0.0, 0.0, z), row[1], 1.0, true)
