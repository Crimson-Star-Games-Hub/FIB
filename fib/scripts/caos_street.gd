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
## Fanal de ferro colat.
const LANTERN_HEIGHT := 3.5
const IRON := Color(0.11, 0.13, 0.12)
const WARM := Color(1.0, 0.72, 0.42)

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


## Fanal fernandí: peu de ferro colat, dos braços amb fanalet i un al cap.
func _lantern(node: Node3D, mesh, pos: Vector3, turn: float, energy: float, reach: float) -> void:
	var h := LANTERN_HEIGHT
	_turned(mesh, pos, [[0.26, -0.03], [0.26, 0.10], [0.20, 0.16], [0.17, 0.55], [0.21, 0.62], [0.13, 0.72], [0.075, 1.0], [0.10, 1.06], [0.065, 1.14],
		[0.05, h - 0.75], [0.09, h - 0.68], [0.05, h - 0.58], [0.05, h - 0.02], [0.10, h]])
	var side := Basis(Vector3.UP, turn).x
	for s: float in [-1.0, 1.0]:
		var prev := pos + Vector3.UP * (h - 0.95)
		for i in 5:
			var t := (i + 1) / 5.0
			var p := pos + side * s * 0.62 * t + Vector3.UP * (h - 0.95 + 0.34 * sin(t * PI * 0.5) * (1.0 if t < 1.0 else 0.92))
			mesh.rod(&"metall", prev, p, 0.022, IRON, 6)
			prev = p
		_lamp(mesh, prev)
	_lamp(mesh, pos + Vector3.UP * h)
	var light := OmniLight3D.new()
	light.name = "LlumFanal"
	light.position = pos + Vector3.UP * (h + 0.35)
	light.light_color = WARM
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	node.add_child(light)
	_b.night_lights.append({"light": light, "energy": energy, "range": reach})
	_b.add_collision_box(node, Vector3(0.42, h, 0.42), pos + Vector3.UP * h * 0.5, 0.0, "ColisioFanal")


## Fanalet de quatre vidres amb caputxó.
func _lamp(mesh, foot: Vector3) -> void:
	var rings: Array = []
	for p: Vector2 in [Vector2(0.085, 0.05), Vector2(0.15, 0.42)]:
		rings.append([foot + Vector3(-p.x, p.y, -p.x), foot + Vector3(-p.x, p.y, p.x), foot + Vector3(p.x, p.y, p.x), foot + Vector3(p.x, p.y, -p.x)])
	mesh.loft(&"llum", rings, Color.WHITE, true, false)
	for k in 4:
		mesh.rod(&"metall", rings[0][k], rings[1][k], 0.014, IRON, 4)
	_turned(mesh, foot, [[0.05, 0.0], [0.13, 0.03], [0.13, 0.06], [0.05, 0.07]], 8)
	_turned(mesh, foot, [[0.23, 0.40], [0.24, 0.44], [0.13, 0.60], [0.05, 0.66], [0.07, 0.71], [0.004, 0.82]], 8)


func _turned(mesh, base: Vector3, profile: Array, sides := 10) -> void:
	mesh.loft(&"metall", profile.map(func(p: Array) -> Array: return mesh.ring(base + Vector3.UP * float(p[1]), p[0], sides)), IRON)
