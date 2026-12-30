extends RefCounted
## **Terra dels carrers de Ciudad Caos 2.0**: calçada, voreres, places, vores i
## escocells. Cada districte n'hereta i hi posa les seves mides
## (`caos_ensanche_street.gd`, `caos_arrabal_street.gd`).
##
## Tot són làmines a cotes diferents sobre el terreny pla, sense col·lisió pròpia:
## l'altura on trepitja la gent no canvia.

const PILOT := preload("res://scripts/raso_pilot_zone.gd")
const ROADS := preload("res://scripts/raso_road_builder.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const PLANTS := preload("res://scripts/caos_plants.gd")

## Cota de cada paviment. Els bassals de `SkyWeather` van a 5 cm.
const Y := {&"asfalt": 0.012, &"pista": 0.020, &"plaza": 0.028, &"passeig": 0.032, &"llambordins": 0.036, &"vorera": 0.044}
const KERB := Vector2(0.16, 0.052)
const KERB_COLOR := Color(0.56, 0.53, 0.47)
const TREE_BODY := 0.44

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder


## Malla dels paviments, amb un material per tipus.
func _ground_mesh(node: Node3D, extra: Dictionary = {}):
	var mats := MATERIALS.pieces().duplicate()
	mats[&"asfalt"] = ROADS.asphalt_material()
	mats[&"vorera"] = PILOT.paving(&"panot")
	mats[&"plaza"] = PILOT.paving(&"slabs")
	mats[&"llambordins"] = PILOT.paving(&"setts")
	mats.merge(extra, true)
	return MESH.new(node, "Terra", mats)


func _lay(mesh, surfaces: Array, kerbs: Array) -> void:
	for s: Array in surfaces:
		_plate(mesh, s[0], s[1], s[2], s[3], s[4])
	for k: Array in kerbs:
		var c := Vector3((k[0] + k[2]) * 0.5, KERB.y * 0.5 - 0.03, (k[1] + k[3]) * 0.5)
		mesh.box(&"formigo", c, Vector3(maxf(absf(k[2] - k[0]), KERB.x), KERB.y + 0.06, maxf(absf(k[3] - k[1]), KERB.x)), KERB_COLOR)


func _plate(mesh, kind: StringName, x0: float, z0: float, x1: float, z1: float) -> void:
	var y: float = Y[kind]
	mesh.quad(kind, Vector3(x0, y, z1), Vector3(x1, y, z1), Vector3(x1, y, z0), Vector3(x0, y, z0), Color.WHITE)


## Escocell: marc de pedra i terra.
func _pit(mesh, x: float, z: float) -> void:
	for k in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * k)
		mesh.box(&"formigo", Vector3(x, 0.02, z) + turn * Vector3(0.05, 0.0, 0.58), Vector3(1.16, 0.10, 0.10), KERB_COLOR, turn)
	mesh.box(&"obra", Vector3(x, 0.005, z), Vector3(1.08, 0.10, 1.08), Color(0.25, 0.19, 0.13))


func _trunk(node: Node3D, x: float, z: float) -> void:
	_b.add_collision_box(node, Vector3(TREE_BODY, 2.4, TREE_BODY), Vector3(x, 1.2, z), 0.0, "ColisioArbre")
