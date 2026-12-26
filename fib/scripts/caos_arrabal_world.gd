extends Node3D
## Món exterior d'**El Arrabal** (Ciudad Caos): el primer districte de la
## ciutat. Aquest script només orquestra els mòduls:
##   - `caos_arrabal_terrain.gd`: esplanada plana amb asfalt i terra PBR.
##   - `caos_arrabal_gate.gd`: pòrtic d'entrada, tanca sud, sortida a El Raso i
##     fita del mapa provincial.
##   - `caos_arrabal_market.gd`: Mercado de la Chapa (marquesina, parades i
##     foguera).
##   - `caos_arrabal_buildings.gd`: Cobertizo amb banc de fabricació, Posada,
##     Barracas del Barranco, cases del perímetre, pas tallat al Casco Viejo i
##     skyline de fons.
##   - `ArrabalSpawner` (node germà): Mateo, la Encarna, la Tomasa i veïns.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba pel sud
## a (0, 0.2, 40.5) mirant al nord (yaw 0).

const BUILDER_SCRIPT := preload("res://scripts/caos_arrabal_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_arrabal_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_arrabal_gate.gd")
const MARKET_SCRIPT := preload("res://scripts/caos_arrabal_market.gd")
const BUILDINGS_SCRIPT := preload("res://scripts/caos_arrabal_buildings.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -38.0
const BOUND_Z1 := 46.0
const BOUND_HEIGHT := 6.0
const BOUND_THICK := 1.0

var _b
var _night_factor := 0.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	TERRAIN_SCRIPT.new().build(self)
	GATE_SCRIPT.new(_b).build(self)
	MARKET_SCRIPT.new(_b).build(self)
	BUILDINGS_SCRIPT.new(_b).build(self)
	_build_bounds()
	_apply_night_lights()
	StaticBatcherScript.bake_deferred(self)


func _process(_delta: float) -> void:
	_apply_night_lights()


func _apply_night_lights() -> void:
	if _b == null:
		return
	var factor := 0.0
	var clock := get_node_or_null("/root/DayNight")
	if clock != null and clock.has_method("night_factor"):
		factor = float(clock.call("night_factor"))
	if absf(factor - _night_factor) < 0.002:
		return
	_night_factor = factor
	var level := clampf((factor - 0.08) / 0.55, 0.0, 1.0)
	for entry in _b.night_lights:
		var light := entry.get("light") as OmniLight3D
		if light == null or not is_instance_valid(light):
			continue
		light.light_energy = float(entry.get("energy", 2.0)) * level
		light.visible = level > 0.02


func _build_bounds() -> void:
	var bounds := Node3D.new()
	bounds.name = "Limits"
	add_child(bounds)
	var cx := 0.0
	var cz := (BOUND_Z0 + BOUND_Z1) * 0.5
	var depth := BOUND_Z1 - BOUND_Z0
	var width := BOUND_HALF_X * 2.0
	for x: float in [-BOUND_HALF_X, BOUND_HALF_X]:
		_b.add_collision_box(bounds, Vector3(BOUND_THICK, BOUND_HEIGHT, depth),
			Vector3(x, BOUND_HEIGHT * 0.5, cz), 0.0, "LimitX")
	for z: float in [BOUND_Z0, BOUND_Z1]:
		_b.add_collision_box(bounds, Vector3(width, BOUND_HEIGHT, BOUND_THICK),
			Vector3(cx, BOUND_HEIGHT * 0.5, z), 0.0, "LimitZ")
