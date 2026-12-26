extends RefCounted
## **Edifici i accés de La Estación**: dues ales de maó amb formigó i finestres
## d'arc, pas central cobert amb el rètol `ESTACIÓN`, torre del rellotge i
## tanca nord amb el trigger de tornada a l'Ensanche.

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const WING_CENTER_X := 16.0
const WING_Z := -28.0
const WING_SIZE := Vector3(20.0, 9.0, 10.0)
const BUILDING_FRONT_Z := -33.0
const NORTH_WALL_Z := -41.0
const EXIT_TRIGGER_Z := -42.5
const EXIT_ARRIVAL := &"caos_ensanche_from_estacion"

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EdificioEstacion"
	parent.add_child(root)
	_build_wings(root)
	_build_central_passage(root)
	_build_clock_tower(root)
	_build_north_fence_and_trigger(root)


func _build_wings(root: Node3D) -> void:
	var brick: Material = _b.mat("brick_soot")
	var concrete: Material = _b.mat("concrete_soot")
	var stone_dark: Material = _b.mat("limestone_dark")
	for side: float in [-1.0, 1.0]:
		var cx := side * WING_CENTER_X
		_b.add_mesh_box(WING_SIZE, Vector3(cx, WING_SIZE.y * 0.5, WING_Z), brick,
			Vector3.ZERO, root)
		_b.add_collision_box(root, WING_SIZE, Vector3(cx, WING_SIZE.y * 0.5, WING_Z),
			0.0, "ColisioAlaEstacion")
		_b.add_mesh_box(Vector3(WING_SIZE.x + 0.4, 0.5, WING_SIZE.z + 0.4),
			Vector3(cx, WING_SIZE.y + 0.25, WING_Z), concrete, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(WING_SIZE.x + 0.2, 1.15, WING_SIZE.z + 0.2),
			Vector3(cx, 0.575, WING_Z), stone_dark, Vector3.ZERO, root)
		# Façana nord (local +Z = nord amb yaw 180).
		var fac: Node3D = _b.facade(root, Vector3(cx, 0.0, BUILDING_FRONT_Z), 180.0,
			"FacanaAlaEstacion")
		_b.add_cornice(fac, 0.0, 8.5, WING_SIZE.x + 0.4, 0.45, concrete, 0.2)
		for wx: float in [-7.4, -3.7, 0.0, 3.7, 7.4]:
			_b.add_arched_opening(fac, wx, 2.3, 1.45, 2.8, concrete, _b.mat("charcoal"), 0.14)
			_b.add_arched_opening(fac, wx, 6.0, 1.3, 1.9, concrete, _b.mat("charcoal"), 0.14)
		for px: float in [-9.4, -5.5, -1.85, 1.85, 5.5, 9.4]:
			_b.add_mesh_box(Vector3(0.38, 7.3, 0.32),
				Vector3(px, 4.55, 0.24), concrete, Vector3.ZERO, fac)
		# Rètol lateral de servei a la façana nord.
		_b.add_sign("ANDÉN 1" if side < 0.0 else "SALIDA",
			Vector3(side * 16.0, 5.2, BUILDING_FRONT_Z - 0.05), PI, 22,
			Color(0.92, 0.88, 0.74), root)


func _build_central_passage(root: Node3D) -> void:
	var brick: Material = _b.mat("brick_soot")
	var concrete: Material = _b.mat("concrete_soot")
	var steel: Material = _b.mat("steel")
	var soot: Material = _b.mat("soot")
	# Sostre del pas central entre les dues ales (deixa 7,2 m lliures).
	var passage_w := 12.0
	var passage_h := 7.2
	_b.add_mesh_box(Vector3(passage_w, 1.8, WING_SIZE.z + 0.6),
		Vector3(0.0, passage_h + 0.9, WING_Z), concrete, Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(passage_w + 0.6, 0.35, WING_SIZE.z + 0.9),
		Vector3(0.0, passage_h + 0.35, WING_Z), brick, Vector3.ZERO, root)
	# Bigues de ferro vistes sota el pas.
	for pz: float in [-31.5, -28.0, -24.5]:
		_b.add_mesh_box(Vector3(passage_w - 0.4, 0.3, 0.35),
			Vector3(0.0, passage_h - 0.2, pz), steel, Vector3.ZERO, root)
	# Pilars de pedra a les cantonades del pas (nord i sud).
	for sx: float in [-1.0, 1.0]:
		for pz: float in [BUILDING_FRONT_Z - 0.2, -23.2]:
			_b.add_mesh_box(Vector3(0.9, 7.3, 0.9),
				Vector3(sx * 5.6, 3.65, pz), brick, Vector3.ZERO, root)
			_b.add_mesh_box(Vector3(1.15, 0.45, 1.15),
				Vector3(sx * 5.6, 0.225, pz), concrete, Vector3.ZERO, root)
			_b.add_collision_box(root, Vector3(1.0, 7.3, 1.0),
				Vector3(sx * 5.6, 3.65, pz), 0.0, "ColisioPilarEstacion")
	# Rètol principal ESTACIÓN i fals llum sota la biga.
	_b.add_sign("ESTACIÓN", Vector3(0.0, 8.15, BUILDING_FRONT_Z - 0.07), PI, 40,
		Color(0.95, 0.9, 0.76), root)
	for sx: float in [-2.0, 2.0]:
		_b.add_mesh_box(Vector3(0.55, 0.18, 0.35),
			Vector3(sx, passage_h - 0.55, BUILDING_FRONT_Z - 0.55), _b.mat("signal_amber"),
			Vector3.ZERO, root)
	# Terra del passadís / llinda fosca d'accés.
	_b.add_mesh_box(Vector3(passage_w, 0.04, WING_SIZE.z), Vector3(0.0, 0.02, WING_Z),
		soot, Vector3.ZERO, root)


func _build_clock_tower(root: Node3D) -> void:
	var brick: Material = _b.mat("brick_soot")
	var concrete: Material = _b.mat("concrete_soot")
	var soot: Material = _b.mat("soot")
	var pale: Material = _b.mat("concrete_light")
	_b.add_mesh_box(Vector3(7.5, 4.4, 5.6), Vector3(0.0, 10.2, -29.4), brick,
		Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(8.3, 0.45, 6.4), Vector3(0.0, 12.55, -29.4), concrete,
		Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(5.4, 1.0, 4.2), Vector3(0.0, 13.2, -29.4), concrete,
		Vector3.ZERO, root)
	# Esfera del rellotge (disc fosc amb aro clar) mirant al nord.
	var disc := MeshInstance3D.new()
	disc.mesh = MeshFactory.cylinder(1.18, 0.14, 28)
	disc.material_override = soot
	disc.position = Vector3(0.0, 10.35, -32.22)
	disc.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	root.add_child(disc)
	var rim := MeshInstance3D.new()
	rim.mesh = MeshFactory.torus(1.0, 1.28, 32, 8)
	rim.material_override = pale
	rim.position = Vector3(0.0, 10.35, -32.25)
	rim.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	root.add_child(rim)
	# Agulles fixes a les 10:10.
	_b.add_mesh_box(Vector3(0.09, 0.72, 0.06), Vector3(0.0, 10.58, -32.32), pale,
		Vector3(0.0, 0.0, -0.52), root)
	_b.add_mesh_box(Vector3(0.08, 0.92, 0.06), Vector3(0.28, 10.28, -32.33), pale,
		Vector3(0.0, 0.0, 1.22), root)


func _build_north_fence_and_trigger(root: Node3D) -> void:
	var brick: Material = _b.mat("brick_soot")
	var concrete: Material = _b.mat("concrete_soot")
	var steel: Material = _b.mat("steel")
	var gate_half := 4.6
	for side: float in [-1.0, 1.0]:
		var x0 := gate_half
		var x1 := 44.0
		var width := x1 - x0
		var cx := (x0 + x1) * 0.5 * side
		_b.add_mesh_box(Vector3(width, 2.8, 0.5), Vector3(cx, 1.4, NORTH_WALL_Z), brick,
			Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(width + 0.1, 0.32, 0.7),
			Vector3(cx, 2.96, NORTH_WALL_Z), concrete, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(width, 3.1, 0.6),
			Vector3(cx, 1.55, NORTH_WALL_Z), 0.0, "ColisioTancaNordEstacion")
		# Tanca de ferro damunt del mur.
		for i in range(int(width / 2.4)):
			var fx := x0 + float(i) * 2.4
			_b.add_mesh_cylinder(0.04, 1.1,
				Vector3(side * fx, 3.65, NORTH_WALL_Z), steel, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(width, 0.08, 0.08),
			Vector3(cx, 4.15, NORTH_WALL_Z), steel, Vector3.ZERO, root)
		var px := side * gate_half
		_b.add_mesh_box(Vector3(1.1, 4.7, 1.1), Vector3(px, 2.35, NORTH_WALL_Z), brick,
			Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(1.35, 0.35, 1.35), Vector3(px, 0.175, NORTH_WALL_Z),
			concrete, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(1.2, 4.7, 1.2),
			Vector3(px, 2.35, NORTH_WALL_Z), 0.0, "ColisioPilarNordEstacion")
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElEnsanche"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_ensanche")
	trigger.transition_title = "EL ENSANCHE"
	trigger.arrival_id = EXIT_ARRIVAL
	trigger.size = Vector3(8.0, 4.0, 1.5)
	trigger.position = Vector3(0.0, 2.0, EXIT_TRIGGER_Z)
	root.add_child(trigger)
