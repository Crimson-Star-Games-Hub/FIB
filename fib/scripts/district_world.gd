extends Node3D
## Base dels districtes exteriors (Ciudad Caos i els que vinguin).
##
## Aporta el que tots repetien: els llums que s'encenen de nit segons
## `DayNight` i les quatre parets invisibles que tanquen el món. El món concret
## només crea `_b` (el seu builder, amb `night_lights` i
## `add_collision_box()`) i crida els seus mòduls al `_ready`.

## No s'emet mai: hi espera l'obra d'un districte que ja no cal.
signal abandonat

const CITY_LANDMARK_RADIUS := 5.0
const NIGHT_FACTOR_STEP := 0.002
const NIGHT_START := 0.08
const NIGHT_RANGE := 0.55
const NIGHT_VISIBLE_LEVEL := 0.02
const DEFAULT_NIGHT_ENERGY := 2.0
const BOUND_THICK := 1.0
## Quant se'n va la caixa invisible dels districtes de Ciudad Caos: el que atura el jugador són les façanes i
## les tàpies (`caos_tapies.gd`), i els passadissos entre districtes hi han de cabre.
const NET := 21.0
## Els límits també tanquen per sota de l'aigua, on ara es pot nedar.
const BOUND_DEPTH := 10.0
## Mil·lisegons per fotograma quan el districte es munta mentre es juga.
const SLICE_MS := 5.0

var _b
var _night_factor := 0.0
## Munta el món a trossos, uns mil·lisegons per fotograma (`districte_transit.gd`). `muntat` diu si ja hi és tot.
var per_trams := false
var muntat := false
var _slice_start := 0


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
		_b.add_collision_box(bounds, Vector3(BOUND_THICK, height + BOUND_DEPTH, z1 - z0),
			Vector3(x, (height - BOUND_DEPTH) * 0.5, cz), 0.0, "LimitX")
	for z: float in [z0, z1]:
		_b.add_collision_box(bounds, Vector3(half_x * 2.0, height + BOUND_DEPTH, BOUND_THICK),
			Vector3(0.0, (height - BOUND_DEPTH) * 0.5, z), 0.0, "LimitZ")


## Runa, brossa i herba per terra (`caos_desgast.gd`). Va després de tota la resta: cal saber on hi ha parets.
func _build_decay(id: String) -> void:
	var people: Node = null
	if get_parent() != null:
		for node in get_parent().get_children():
			if node.has_method("roster"):
				people = node
	(load("res://scripts/caos_desgast.gd") as GDScript).call("escampa", self, id, people)


## Un punt de la taula plana, posat a la cota del relleu: aquí no n'hi ha.
func puja(at: Vector3) -> Vector3:
	return at


## Fites que descobreixen una altra ciutat al mapa global: `{ciutat: [nom del node, posició]}`.
func _build_city_landmarks(cities: Dictionary) -> void:
	for city: StringName in cities:
		var landmark := (load("res://scripts/travel_landmark.gd") as GDScript).new() as Node3D
		landmark.name = cities[city][0]
		landmark.set("location_id", city)
		landmark.set("radius", CITY_LANDMARK_RADIUS)
		landmark.position = cities[city][1]
		add_child(landmark)


## Ciudad Caos: munta els mòduls d'un districte (ja creats, amb `build(pare)`), el desgast, la fusió i les ombres.
func _munta_districte(id: String, modules: Array) -> void:
	_b.pausa = _respira
	for module: Object in modules:
		await module.call("build", self)
		await _respira()
		if FeinaAPart.tancant: return
	(load("res://scripts/caos_pas.gd") as GDScript).call("build", self, _b, id)
	await _respira()
	(load("res://scripts/caos_tapies.gd") as GDScript).call("build", self, _b, id)
	await _respira()
	if FeinaAPart.tancant: return
	if per_trams:
		await _decay_in_slices(id)
		if FeinaAPart.tancant: return
	else:
		_build_decay(id)
	_apply_night_lights()
	if per_trams:
		await WorldSlices.finish(self, _respira)
		if FeinaAPart.tancant: return
	else:
		StaticBatcher.bake_deferred(self)
		DistrictShadows.build_deferred(self, ["HeroDressing"])
	muntat = true


func _decay_in_slices(id: String) -> void:
	# La gent no penja de l'escena fins que s'hi arriba, però la runa ja l'ha d'esquivar.
	var people: Object = null
	var path := "res://scripts/%s_spawner.gd" % id
	if ResourceLoader.exists(path):
		people = (load(path) as GDScript).new()
	await (load("res://scripts/caos_desgast.gd") as GDScript).call("escampa_a_trossos", self, id, people, _respira)
	if people is Node:
		(people as Node).free()


## Cedeix el fotograma si ja s'ha gastat el temps que toca.
func _respira() -> void:
	if not per_trams:
		return
	# Si s'ha marxat a mig muntar, l'obra es queda aquí i s'allibera amb el districte.
	if not is_inside_tree():
		await abandonat
	if Time.get_ticks_usec() - _slice_start > SLICE_MS * 1000.0:
		await FeinaAPart.tic(get_tree())
		_slice_start = Time.get_ticks_usec()
