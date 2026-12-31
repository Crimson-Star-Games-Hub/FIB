class_name TrainCar
extends LookTarget
## El tren de `TrainLine` aturat en una parada: el cotxe de segona de La Estación, més curt i amb un motor muntat
## al balconet del davant. [E] hi puja: obre el mapa amb l'altra punta de la línia. Fins que no funciona, a
## La Estación hi és aturat, i a l'altra punta només hi ha la via.

const WAGONS := preload("res://scripts/caos_estacion_wagons.gd")
const TRACKS := preload("res://scripts/caos_estacion_tracks.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const STONE := preload("res://scripts/caos_stonework.gd")

const LENGTH := 10.2
const BAYS := 6
const PAINT := Color(0.36, 0.12, 0.09)
const HOOD := Color(0.20, 0.21, 0.19)
const LAMP_COLOR := Color(1.0, 0.80, 0.52)
const LAMP_RANGE := 14.0
## Pont de fusta: cada quants metres hi ha un cavallet i fins on baixen els pals.
const BENT_EVERY := 4.1
const PILE_DEPTH := 1.4
const HALF_DECK := 1.7
## Passarel·la de l'arc al cotxe, en coordenades locals.
const PLANK_X := -1.75
const PLANK_Z := Vector2(-2.92, -1.46)
## Es recolza sobre la vora del moll, que és a la cota de les travesses.
const PLANK_TOP := 0.025
const PLANK_WIDTH := 1.5
const TIMBER := Color(0.30, 0.24, 0.18)

var _stop: Dictionary
var _car: Node3D


func setup(stop: Dictionary) -> void:
	_stop = stop
	name = "Tren"
	position = stop["position"]
	rotation.y = stop["yaw"]
	prompt = "Pujar al tren [E]"
	look_center = Vector3(0.0, 2.1, 0.0)
	look_half = Vector3(LENGTH * 0.5, 1.6, 1.3)
	prompt_height = 2.4
	reach = LENGTH * 0.5 + 1.8
	min_dot = 0.8


func _ready() -> void:
	super()
	if _stop.has("trestle"):
		_build_trestle(_stop["trestle"])
	DialogueManager.flag_changed.connect(_on_flag)
	_refresh()


func _on_flag(flag: String, _value: Variant) -> void:
	if flag == TrainLine.RUNNING:
		_refresh()


func _refresh() -> void:
	if _car != null:
		remove_child(_car)
		_car.queue_free()
		_car = null
	var running := TrainLine.is_running()
	_prompt.text = prompt if running else "Mirar el motor [E]"
	# Fora de La Estación, fins que no va no hi ha res a mirar.
	if running or not _stop.has("trestle"):
		_build_car(running)


func interaction_score(cam: Camera3D) -> float:
	return super(cam) if _car != null else -1.0


func _set_nearby(body: Node3D, nearby: bool) -> void:
	super(body, nearby and _car != null)


func interact() -> void:
	if TrainLine.is_running():
		# Qui hi puja ja sap on va.
		GameState.discover_provincial_location(TrainLine.other_end(GameState.current_provincial_location()))
		get_tree().call_group("hud", "open_train_map")
	else:
		say("El motor és fred i li falten peces. El Chapista, als tallers, en deu saber alguna cosa.")


# --- El cotxe ------------------------------------------------------------------------

func _build_car(running: bool) -> void:
	_car = WAGONS.new().coach(self, "Automotor", Vector3.ZERO, LENGTH, PAINT, BAYS, "")
	_car.set_meta(StaticBatcher.DYNAMIC_META, true)
	var mesh = MESH.new(_car, "Motor", MATERIALS.pieces())
	var front := -LENGTH * 0.5
	var deck: float = WAGONS.FLOOR + 0.07
	# Capó del motor, dins de la barana del balconet, amb la reixa al davant.
	mesh.box(&"xapa", Vector3(front + 0.50, deck + 0.42, 0.0), Vector3(0.62, 0.84, 1.30), HOOD)
	mesh.box(&"xapa", Vector3(front + 0.50, deck + 0.87, 0.0), Vector3(0.54, 0.08, 1.16), HOOD.lightened(0.08))
	for k in 7:
		mesh.box(&"metall", Vector3(front + 0.175, deck + 0.42, 0.17 * (k - 3)), Vector3(0.03, 0.66, 0.05), WAGONS.IRON.lightened(0.18))
	# Tub d'escapament fins per sobre de la coberta.
	mesh.rod(&"xapa", Vector3(front + 0.62, deck + 0.80, 0.78), Vector3(front + 0.62, 4.45, 0.78), 0.055, WAGONS.RUST, 10)
	mesh.rod(&"xapa", Vector3(front + 0.62, 4.40, 0.78), Vector3(front + 0.80, 4.66, 0.78), 0.060, WAGONS.RUST.darkened(0.2), 10)
	# Para-xocs de ferralla en falca, a ran de via.
	for k in 7:
		var z := 0.34 * (k - 3)
		mesh.rod(&"xapa", Vector3(front - 0.06, 0.86, z * 0.9), Vector3(front - 0.62 + absf(z) * 0.32, 0.27, z), 0.032, WAGONS.RUST.lightened(0.04 * (k % 3)), 6)
	mesh.rod(&"xapa", Vector3(front - 0.60, 0.27, 0.0), Vector3(front - 0.30, 0.27, 1.02), 0.036, WAGONS.RUST, 6)
	mesh.rod(&"xapa", Vector3(front - 0.60, 0.27, 0.0), Vector3(front - 0.30, 0.27, -1.02), 0.036, WAGONS.RUST, 6)
	# Far sobre la barana.
	var lamp := Vector3(front - 0.02, deck + 1.20, 0.0)
	STONE.spin(mesh, &"metall", lamp, Vector3.LEFT, [[0.004, -0.20], [0.12, -0.17], [0.19, 0.0], [0.20, 0.04], [0.17, 0.05]], WAGONS.IRON.lightened(0.1), 16)
	mesh.box(&"metall", lamp + Vector3(0.0, -0.20, 0.0), Vector3(0.08, 0.12, 0.10), WAGONS.IRON)
	mesh.commit()
	_add_lens(lamp + Vector3.LEFT * 0.035, running)


func _add_lens(at: Vector3, lit: bool) -> void:
	var lens := MeshInstance3D.new()
	lens.name = "Far"
	var disc := CylinderMesh.new()
	disc.top_radius = 0.165
	disc.bottom_radius = 0.165
	disc.height = 0.012
	lens.mesh = disc
	lens.position = at
	lens.rotation.z = PI * 0.5
	var glass := StandardMaterial3D.new()
	glass.resource_name = "MAT_TrenFar"
	glass.albedo_color = LAMP_COLOR.darkened(0.35)
	glass.roughness = 0.2
	glass.emission_enabled = lit
	glass.emission = LAMP_COLOR
	glass.emission_energy_multiplier = 2.2
	lens.material_override = glass
	_car.add_child(lens)
	if lit:
		var beam := SpotLight3D.new()
		beam.position = at + Vector3.LEFT * 0.1
		beam.rotation = Vector3(-0.10, PI * 0.5, 0.0)
		beam.light_color = LAMP_COLOR
		beam.light_energy = 2.0
		beam.spot_range = LAMP_RANGE
		beam.spot_angle = 26.0
		_car.add_child(beam)


# --- La via sobre l'aigua ----------------------------------------------------------------

## Pont de cavallets de `span.x` a `span.y` (X local), amb la via a sobre i una passarel·la fins al cotxe.
func _build_trestle(span: Vector2) -> void:
	var mesh = MESH.new(self, "PontDeFusta", MATERIALS.pieces())
	var rng := RandomNumberGenerator.new()
	rng.seed = 45
	var middle := (span.x + span.y) * 0.5
	var length := span.y - span.x
	for s: float in [-1.0, 1.0]:
		mesh.box(&"obra", Vector3(middle, -0.20, s * TRACKS.GAUGE), Vector3(length, 0.26, 0.24), TIMBER.darkened(0.25))
		var at: float = s * TRACKS.GAUGE
		mesh.box(&"xapa", Vector3(middle, TRACKS.RAIL_TOP - 0.020, at), Vector3(length, 0.034, 0.072), TRACKS.RUST)
		mesh.box(&"xapa", Vector3(middle, TRACKS.RAIL_TOP - 0.060, at), Vector3(length - 0.03, 0.06, 0.022), TRACKS.RUST.darkened(0.2))
		mesh.box(&"metall", Vector3(middle, TRACKS.RAIL_TOP - 0.001, at), Vector3(length - 0.02, 0.008, 0.046), TRACKS.SHINE)
	for i in int(length / TRACKS.SLEEPER_EVERY):
		var x: float = span.x + TRACKS.SLEEPER_EVERY * (i + 0.5)
		mesh.box(&"obra", Vector3(x, 0.0, rng.randf_range(-0.06, 0.06)), Vector3(0.24, 0.14, HALF_DECK * 2.0 - 0.6), TIMBER.darkened(rng.randf() * 0.35), Basis(Vector3.UP, rng.randf_range(-0.03, 0.03)))
	for i in int(length / BENT_EVERY) + 1:
		var x := minf(span.x + 0.5 + BENT_EVERY * i, span.y - 0.5)
		mesh.box(&"obra", Vector3(x, -0.44, 0.0), Vector3(0.28, 0.24, 2.9), TIMBER)
		for z: float in [-1.05, 0.0, 1.05]:
			mesh.rod(&"obra", Vector3(x, -0.40, z), Vector3(x + rng.randf_range(-0.05, 0.05), -PILE_DEPTH, z * 1.16), 0.15, TIMBER.darkened(0.2 + rng.randf() * 0.2), 9)
	_build_plank(mesh, rng)
	mesh.commit()


func _build_plank(mesh, rng: RandomNumberGenerator) -> void:
	var depth := PLANK_Z.y - PLANK_Z.x
	var middle := (PLANK_Z.x + PLANK_Z.y) * 0.5
	var board := PLANK_WIDTH / 6.0
	for i in 6:
		mesh.box(&"obra", Vector3(PLANK_X + (i - 2.5) * board, PLANK_TOP - 0.03 - rng.randf() * 0.008, middle), Vector3(board - 0.02, 0.06, depth - rng.randf() * 0.05), TIMBER.lightened(0.12 * rng.randf()))
	for z: float in [-2.2, -1.7]:
		mesh.box(&"obra", Vector3(PLANK_X, PLANK_TOP - 0.12, z), Vector3(PLANK_WIDTH + 0.1, 0.12, 0.12), TIMBER.darkened(0.2))
		for s: float in [-1.0, 1.0]:
			mesh.rod(&"obra", Vector3(PLANK_X + s * 0.68, -0.12, z), Vector3(PLANK_X + s * 0.72, -PILE_DEPTH, z), 0.07, TIMBER.darkened(0.3), 8)
	var body := StaticBody3D.new()
	body.name = "ColisioPassarella"
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(PLANK_WIDTH, 0.2, depth)
	shape.position = Vector3(PLANK_X, PLANK_TOP - 0.1, middle)
	body.add_child(shape)
	add_child(body)
