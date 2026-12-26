extends RefCounted
## **Control de la Carretera de El Arrabal**: l'entrada sud del districte.
## Un pòrtic de formigó amb el rètol CIUDAD CAOS, tanca lateral i la sortida
## a peu cap a El Raso. La fita `FitaViatgeCiutat` descobreix Ciudad Caos al
## mapa provincial en arribar.
##
## Coordenades: el carrer d'accés va de Z 46 a Z 22 per X = 0; el jugador
## apareix a (0, 0.2, 40.5) mirant cap al nord (yaw 0).

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const TRAVEL_LANDMARK_SCRIPT := preload("res://scripts/travel_landmark.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const ARCH_Z := 42.4
const ARCH_HALF_SPAN := 5.6
const ARCH_POST_SIZE := Vector3(0.7, 5.0, 0.7)
const ARCH_BEAM_SIZE := Vector3(12.6, 0.8, 0.78)
const ARCH_BEAM_Y := 5.35
const ARCH_SIGN_Y := 5.35
const WALL_HEIGHT := 2.7
const WALL_DEPTH := 0.4
const WALL_HALF_X := 44.0
const WALL_Z := 43.4
const TRIGGER_Z := 45.2
const TRIGGER_SIZE := Vector3(10.0, 4.0, 1.6)
const TRIGGER_TITLE := "EL RASO"
const TRIGGER_ARRIVAL := &"raso_from_ciudad_caos"
const LANDMARK_POS := Vector3(0.0, 1.6, 38.2)

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "ControlDeLaCarretera"
	parent.add_child(root)
	_build_arch(root)
	_build_wall(root)
	_build_exit_trigger(root)
	_build_landmark(root)


func _build_arch(root: Node3D) -> void:
	var concrete: Material = _b.mat("concrete_raw")
	var concrete_light: Material = _b.mat("concrete")
	for side: float in [-1.0, 1.0]:
		var px := side * ARCH_HALF_SPAN
		_b.add_mesh_box(ARCH_POST_SIZE, Vector3(px, ARCH_POST_SIZE.y * 0.5, ARCH_Z),
			concrete, Vector3.ZERO, root)
		_b.add_collision_box(root,
			Vector3(ARCH_POST_SIZE.x + 0.12, ARCH_POST_SIZE.y, ARCH_POST_SIZE.z + 0.12),
			Vector3(px, ARCH_POST_SIZE.y * 0.5, ARCH_Z), 0.0, "ColisioPilar")
		# Placa de pedra a la base de cada pilar.
		_b.add_mesh_box(Vector3(0.92, 0.5, 0.92), Vector3(px, 0.255, ARCH_Z),
			concrete_light, Vector3.ZERO, root)
	_b.add_mesh_box(ARCH_BEAM_SIZE, Vector3(0.0, ARCH_BEAM_Y, ARCH_Z),
		concrete, Vector3.ZERO, root)
	# Rètol gran a la cara nord (la que veu qui és a dins d'El Arrabal).
	_b.add_sign("CIUDAD CAOS", Vector3(0.0, ARCH_SIGN_Y, ARCH_Z - 0.44), PI, 46,
		Color(0.92, 0.84, 0.62), root)
	# Rètol de benvinguda a la cara sud (la que es veu des de la carretera).
	_b.add_sign("ARRABAL", Vector3(0.0, ARCH_SIGN_Y, ARCH_Z + 0.44), 0.0, 28,
		Color(0.82, 0.74, 0.56), root)
	# Llum càlid sota el pòrtic, encès de nit.
	var lamp := OmniLight3D.new()
	lamp.name = "LlumPorticArrabal"
	lamp.position = Vector3(0.0, 4.6, ARCH_Z - 0.4)
	lamp.light_color = Color(1.0, 0.72, 0.4)
	lamp.light_energy = 2.1
	lamp.omni_range = 13.0
	lamp.shadow_enabled = false
	root.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.1, "range": 13.0})


func _build_wall(root: Node3D) -> void:
	# Tanca baixa de formigó a banda i banda del pòrtic, amb una capa de
	# totxo vell i pilastres perquè no sembli una tanca de caixa.
	var concrete: Material = _b.mat("concrete_raw")
	var brick: Material = _b.mat("brick")
	var gate_half := ARCH_HALF_SPAN + 0.6
	for side: float in [-1.0, 1.0]:
		var x0 := gate_half
		var x1 := WALL_HALF_X
		var cx := (x0 + x1) * 0.5 * side
		var width := x1 - x0
		_b.add_mesh_box(Vector3(width, WALL_HEIGHT, WALL_DEPTH),
			Vector3(cx, WALL_HEIGHT * 0.5, WALL_Z), concrete, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(width - 0.06, 0.44, WALL_DEPTH + 0.12),
			Vector3(cx, 0.23, WALL_Z), brick, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(width - 0.4, 0.18, WALL_DEPTH + 0.2),
			Vector3(cx, WALL_HEIGHT + 0.10, WALL_Z), concrete, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(width, WALL_HEIGHT + 0.2, WALL_DEPTH + 0.2),
			Vector3(cx, (WALL_HEIGHT + 0.2) * 0.5, WALL_Z), 0.0, "ColisioMur")
		# Pilastres cada ~9 m.
		var count := maxi(1, int(floor(width / 9.0)))
		for i in range(count + 1):
			var px := (x0 + (width * float(i) / float(maxi(1, count)))) * side
			_b.add_mesh_box(Vector3(0.62, WALL_HEIGHT + 0.35, 0.62),
				Vector3(px, (WALL_HEIGHT + 0.35) * 0.5 - 0.02, WALL_Z), concrete,
				Vector3.ZERO, root)


func _build_exit_trigger(root: Node3D) -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElRaso"
	trigger.scene_path = SceneTransitionsScript.scene_path("raso")
	trigger.transition_title = TRIGGER_TITLE
	trigger.arrival_id = TRIGGER_ARRIVAL
	trigger.size = TRIGGER_SIZE
	trigger.position = Vector3(0.0, TRIGGER_SIZE.y * 0.5, TRIGGER_Z)
	root.add_child(trigger)


func _build_landmark(root: Node3D) -> void:
	var landmark = TRAVEL_LANDMARK_SCRIPT.new()
	landmark.name = "FitaViatgeCiutat"
	landmark.location_id = &"ciudad_caos"
	landmark.radius = 6.0
	landmark.position = LANDMARK_POS
	root.add_child(landmark)
