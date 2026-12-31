extends Node3D
## Base dels districtes exteriors (Ciudad Caos i els que vinguin).
##
## Aporta el que tots repetien: els llums que s'encenen de nit segons
## `DayNight` i les quatre parets invisibles que tanquen el món. El món concret
## només crea `_b` (el seu builder, amb `night_lights` i
## `add_collision_box()`) i crida els seus mòduls al `_ready`.

const CITY_LANDMARK_RADIUS := 5.0
const NIGHT_FACTOR_STEP := 0.002
const NIGHT_START := 0.08
const NIGHT_RANGE := 0.55
const NIGHT_VISIBLE_LEVEL := 0.02
const DEFAULT_NIGHT_ENERGY := 2.0
const BOUND_THICK := 1.0

var _b
var _night_factor := 0.0


func _process(_delta: float) -> void:
	_apply_night_lights()


func _apply_night_lights() -> void:
	if _b == null:
		return
	var factor := 0.0
	var clock := get_node_or_null("/root/DayNight")
	if clock != null and clock.has_method("night_factor"):
		factor = float(clock.call("night_factor"))
	if absf(factor - _night_factor) < NIGHT_FACTOR_STEP:
		return
	_night_factor = factor
	var level := clampf((factor - NIGHT_START) / NIGHT_RANGE, 0.0, 1.0)
	for entry in _b.night_lights:
		var light := entry.get("light") as OmniLight3D
		if light == null or not is_instance_valid(light):
			continue
		light.light_energy = float(entry.get("energy", DEFAULT_NIGHT_ENERGY)) * level
		light.visible = level > NIGHT_VISIBLE_LEVEL


## Tanca el districte amb quatre col·lisions: X en ±`half_x` i Z entre `z0` i `z1`.
func _build_bounds(half_x: float, z0: float, z1: float, height: float) -> void:
	var bounds := Node3D.new()
	bounds.name = "Limits"
	add_child(bounds)
	var cz := (z0 + z1) * 0.5
	for x: float in [-half_x, half_x]:
		_b.add_collision_box(bounds, Vector3(BOUND_THICK, height, z1 - z0),
			Vector3(x, height * 0.5, cz), 0.0, "LimitX")
	for z: float in [z0, z1]:
		_b.add_collision_box(bounds, Vector3(half_x * 2.0, height, BOUND_THICK),
			Vector3(0.0, height * 0.5, z), 0.0, "LimitZ")


## Fites que descobreixen una altra ciutat al mapa global: `{ciutat: [nom del node, posició]}`.
func _build_city_landmarks(cities: Dictionary) -> void:
	for city: StringName in cities:
		var landmark := (load("res://scripts/travel_landmark.gd") as GDScript).new() as Node3D
		landmark.name = cities[city][0]
		landmark.set("location_id", city)
		landmark.set("radius", CITY_LANDMARK_RADIUS)
		landmark.position = cities[city][1]
		add_child(landmark)
