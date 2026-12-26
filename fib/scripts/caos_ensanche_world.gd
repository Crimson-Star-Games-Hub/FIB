extends Node3D
## Món exterior d'**El Ensanche** (Ciudad Caos), Fase 3. Orquestra:
##   - `caos_ensanche_terrain.gd`: avingudes i places de formigó amb solars.
##   - `caos_ensanche_gate.gd`: portal de ponent `ENSANCHE` (des del Casco) i
##     pas tallat cap a La Estación (Fase 4).
##   - `caos_ensanche_plaza.gd`: Plaza de la Reconstrucción, monument inacabat,
##     grua torre aturada, generador i tanques.
##   - `caos_ensanche_embajada_ext.gd`: Embaixada de la Confederació de l'Ebre
##     (Art Deco negre i daurat) amb porta funcional.
##   - `caos_ensanche_barrios.gd`: Casa de Canvi de los Barons, Delegació del
##     Tecnat i mobiliari urbà.
##   - `caos_ensanche_blocks.gd`: bloques de formigó inacabats i skyline.
##   - `EnsancheSpawner` (node germà): cambista, técnica, capatàs i dos guàrdies.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba des del
## Casco pel portal de ponent a (-37,5, 0,2, 0,0) mirant a l'est (yaw -PI/2).

const BUILDER_SCRIPT := preload("res://scripts/caos_ensanche_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_ensanche_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_ensanche_gate.gd")
const PLAZA_SCRIPT := preload("res://scripts/caos_ensanche_plaza.gd")
const EMBAJADA_SCRIPT := preload("res://scripts/caos_ensanche_embajada_ext.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_ensanche_barrios.gd")
const BLOCKS_SCRIPT := preload("res://scripts/caos_ensanche_blocks.gd")
const QUEST_TRIGGER := preload("res://scripts/quest_trigger.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -44.0
const BOUND_Z1 := 44.0
const BOUND_HEIGHT := 10.0
const BOUND_THICK := 1.0

var _b
var _night_factor := 0.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	TERRAIN_SCRIPT.new().build(self)
	GATE_SCRIPT.new(_b).build(self)
	PLAZA_SCRIPT.new(_b).build(self)
	EMBAJADA_SCRIPT.new(_b).build(self)
	BARRIOS_SCRIPT.new(_b).build(self)
	BLOCKS_SCRIPT.new(_b).build(self)
	_build_bounds()
	_build_embassy_trigger()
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


func _build_embassy_trigger() -> void:
	var trigger = QUEST_TRIGGER.new()
	trigger.name = "AreaEmbaixada"
	trigger.area_id = &"embaixada_cde_ciudad_caos"
	trigger.radius = 5.0
	trigger.position = Vector3(0.0, 1.5, -19.0)
	add_child(trigger)
