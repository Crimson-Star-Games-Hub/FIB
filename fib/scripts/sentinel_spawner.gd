extends Node3D
## Posa les **sentinelles** (`Sentinel`) que guarden un lloc. Mateix patró que
## `mutant_dog_spawner.gd`: una llista per zona, ids persistents i, si ja són
## mortes, el cadàver allà on van caure.
##
## Les rutes van per passadissos lliures; si es mou mobiliari, cal revisar-les.

@export var zone: StringName = &"fabrica_hierros"

const ZONES := {
	# Hierros del Mar encara té corrent i qui la guarda. Tres màquines: el
	# passadís del nord, la nau de la forja i el tall de ferro.
	"fabrica_hierros": [
		{"patrol": [Vector3(-3.0, 0.0, -2.8), Vector3(-11.0, 0.0, -2.8), Vector3(4.0, 0.0, -2.8)]},
		{"patrol": [Vector3(5.6, 0.0, 2.4), Vector3(-1.0, 0.0, 1.2), Vector3(5.8, 0.0, 3.6)]},
		{"patrol": [Vector3(10.0, 0.0, -6.4), Vector3(12.0, 0.0, -6.4)]},
	],
	# L'Almacén: la Horda n'hi té una perquè ningú no s'acosti a la gàbia.
	"caos_almacen": [
		{"patrol": [Vector3(0.0, 0.0, 6.2), Vector3(0.0, 0.0, 3.0), Vector3(-2.2, 0.0, 5.6)],
			"sight": 9.0},
	],
}


static func persistent_ids(for_zone: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for i in range((ZONES.get(String(for_zone), []) as Array).size()):
		out.append(StringName("sentinella_%s_%d" % [for_zone, i]))
	return out


func _ready() -> void:
	var ids := persistent_ids(zone)
	for i in range(ids.size()):
		spawn(self, ZONES[String(zone)][i], i, ids[i])


## Posa a `parent` la sentinella d'una fitxa de `ZONES`, viva o morta segons la partida. També la fan servir
## les escenes de carretera (`road_encounter.gd`).
static func spawn(parent: Node3D, entry: Dictionary, index: int, id: StringName) -> Sentinel:
	var sentinel := Sentinel.new()
	sentinel.name = "Sentinella%d" % index
	sentinel.persistent_id = id
	var record: Dictionary = GameState.get_dead_enemy(id)
	if record.is_empty():
		for point in entry["patrol"]:
			sentinel.patrol_points.append(point)
		sentinel.position = sentinel.patrol_points[0]
		sentinel.aggro_range = float(entry.get("sight", Sentinel.SIGHT_RANGE))
	else:
		sentinel.spawn_as_corpse = true
		sentinel.position = record.get("position", Vector3.ZERO)
		sentinel.rotation.y = float(record.get("yaw", 0.0))
	parent.add_child(sentinel)
	return sentinel
