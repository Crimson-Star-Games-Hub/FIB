extends Node3D
## Món exterior d'**El Casco Viejo** (Ciudad Caos). Orquestra els mòduls:
##   - `caos_casco_terrain.gd`: esplanada de pedra enllosada i terra PBR.
##   - `caos_casco_gate.gd`: portal sud `CASCO VIEJO`, sortida a El Arrabal i
##     carreró tallat cap a l'Ensanche.
##   - `caos_casco_cathedral.gd`: catedral de Santa María en ruïnes, font de la
##     plaça del Cardenal i Palacio Episcopal.
##   - `caos_casco_barrios.gd`: Hospital de la Caridad, recinte d'El Coso,
##     Barrio de las Adoberías amb la casa segura de Terra Lliure, cases,
##     skyline i mobiliari urbà.
##   - `CascoSpawner` (node germà): Rocío (Terra Lliure), el germà Damián
##     (Purgatorio) i Doña Carmen.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba pel portal
## sud a (0, 0.2, 38.0) mirant al nord (yaw 0).

const BUILDER_SCRIPT := preload("res://scripts/caos_casco_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_casco_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_casco_gate.gd")
const CATHEDRAL_SCRIPT := preload("res://scripts/caos_casco_cathedral.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_casco_barrios.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -42.0
const BOUND_Z1 := 44.0
const BOUND_HEIGHT := 7.0
const BOUND_THICK := 1.0

var _b
var _night_factor := 0.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	TERRAIN_SCRIPT.new().build(self)
	GATE_SCRIPT.new(_b).build(self)
	CATHEDRAL_SCRIPT.new(_b).build(self)
	BARRIOS_SCRIPT.new(_b).build(self)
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
	var cz := (BOUND_Z0 + BOUND_Z1) * 0.5
	var depth := BOUND_Z1 - BOUND_Z0
	var width := BOUND_HALF_X * 2.0
	for x: float in [-BOUND_HALF_X, BOUND_HALF_X]:
		_b.add_collision_box(bounds, Vector3(BOUND_THICK, BOUND_HEIGHT, depth),
			Vector3(x, BOUND_HEIGHT * 0.5, cz), 0.0, "LimitX")
	for z: float in [BOUND_Z0, BOUND_Z1]:
		_b.add_collision_box(bounds, Vector3(width, BOUND_HEIGHT, BOUND_THICK),
			Vector3(0.0, BOUND_HEIGHT * 0.5, z), 0.0, "LimitZ")
