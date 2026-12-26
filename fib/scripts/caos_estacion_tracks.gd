extends RefCounted
## **Vies i vagons de La Estación**: quatre vies paral·leles sobre balast, rails
## d'acer, travesses de fusta, pas de vianants de taulons, vagons de càrrega
## (furgons, cisterna, plataforma i cotxe de passatgers) i senyals vermells.

const TRACKS := [12.0, 17.0, 22.0, 27.0]
const TRACK_HALF_LEN := 44.0
const CROSSING_Z0 := 8.1
const CROSSING_Z1 := 30.9

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "ViasYVagones"
	parent.add_child(root)
	_build_tracks(root)
	_build_crossing(root)
	_build_wagons(root)
	_build_signals(root)
	_build_bedside_debris(root)


func _build_tracks(root: Node3D) -> void:
	var ballast: Material = _b.mat("ballast")
	var planks: Material = _b.mat("planks")
	var steel: Material = _b.mat("rail_steel")
	for tz in TRACKS:
		var z := float(tz)
		_b.add_mesh_box(Vector3(TRACK_HALF_LEN * 2.0, 0.08, 3.2),
			Vector3(0.0, 0.04, z), ballast, Vector3.ZERO, root)
		# Travesses cada 2,4 m.
		for i in range(36):
			var x := -42.0 + float(i) * 2.4
			_b.add_mesh_box(Vector3(0.26, 0.08, 2.2),
				Vector3(x, 0.12, z), planks, Vector3.ZERO, root)
		# Dos rails d'acer.
		for side: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(TRACK_HALF_LEN * 2.0, 0.12, 0.12),
				Vector3(0.0, 0.22, z + side * 0.75), steel, Vector3.ZERO, root)


func _build_crossing(root: Node3D) -> void:
	var planks: Material = _b.mat("planks")
	var soot: Material = _b.mat("soot")
	var length := CROSSING_Z1 - CROSSING_Z0
	_b.add_mesh_box(Vector3(4.4, 0.12, length),
		Vector3(0.0, 0.25, (CROSSING_Z0 + CROSSING_Z1) * 0.5), planks, Vector3.ZERO, root)
	# Travesses de fusta transversals perquè es vegi el pas.
	for i in range(9):
		var z := CROSSING_Z0 + 0.6 + float(i) * 2.55
		_b.add_mesh_box(Vector3(4.6, 0.03, 0.18), Vector3(0.0, 0.32, z), soot,
			Vector3.ZERO, root)


func _build_wagons(root: Node3D) -> void:
	build_boxcar(root, Vector3(-27.0, 0.0, 12.0), 0.0, 10.6, _b.mat("brick_soot"),
		"FurgoVermell", false)
	build_tanker(root, Vector3(24.0, 0.0, 12.0), 180.0, 8.8, _b.mat("verdigris"),
		"CisternaVerd")
	build_flatbed(root, Vector3(-25.5, 0.0, 17.0), 0.0, 11.0,
		"PlataformaCàrrega")
	build_boxcar(root, Vector3(22.5, 0.0, 17.0), 0.0, 10.2, _b.mat("concrete_soot"),
		"CotxePassatgers", true)
	build_boxcar(root, Vector3(-30.0, 0.0, 22.0), 0.0, 10.6, _b.mat("soot"),
		"FurgoNegre", false)
	build_boxcar(root, Vector3(25.0, 0.0, 22.0), 0.0, 10.4, _b.mat("verdigris"),
		"FurgoVerd", false)
	build_flatbed(root, Vector3(-22.0, 0.0, 27.0), 0.0, 10.8,
		"PlataformaFerros")


func build_boxcar(parent: Node3D, pos: Vector3, yaw_deg: float, length: float,
		body_mat: Material, node_name: String, passenger: bool) -> void:
	var node := Node3D.new()
	node.name = node_name
	node.position = pos
	node.rotation_degrees.y = yaw_deg
	parent.add_child(node)
	var steel: Material = _b.mat("rail_steel")
	var rust: Material = _b.mat("rust")
	var dark: Material = _b.mat("charcoal")
	var glass: Material = _b.mat("glass")
	var roof_mat: Material = _b.mat("soot")
	_build_bogies(node, length)
	_b.add_mesh_box(Vector3(length, 0.38, 2.35), Vector3(0.0, 1.05, 0.0), dark,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(length - 0.4, 2.55, 2.55), Vector3(0.0, 2.35, 0.0),
		body_mat, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(length + 0.1, 0.24, 2.75), Vector3(0.0, 3.72, 0.0),
		roof_mat, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(length * 0.6, 0.16, 1.7), Vector3(0.0, 3.92, 0.0),
		roof_mat, Vector3.ZERO, node)
	# Costelles verticals i portes.
	for i in range(7):
		var rx := -length * 0.42 + float(i) * length * 0.14
		for side: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(0.16, 2.55, 0.1),
				Vector3(rx, 2.35, side * 1.3), steel, Vector3.ZERO, node)
	if passenger:
		for side: float in [-1.0, 1.0]:
			for i in range(4):
				var wx := -length * 0.32 + float(i) * length * 0.21
				_b.add_mesh_box(Vector3(1.15, 0.85, 0.08),
					Vector3(wx, 2.85, side * 1.3), glass, Vector3.ZERO, node)
				_b.add_mesh_box(Vector3(1.3, 0.1, 0.12),
					Vector3(wx, 2.38, side * 1.31), steel, Vector3.ZERO, node)
	else:
		for side: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(1.65, 2.15, 0.1),
				Vector3(side * length * 0.12, 2.3, side * 1.3), rust, Vector3.ZERO, node)
			_b.add_mesh_box(Vector3(0.1, 0.12, 0.18),
				Vector3(side * (length * 0.12 + side * 0.65), 2.3, side * 1.38), steel,
				Vector3.ZERO, node)
		# Taques de rovell i xapa a la teulada.
		for i in range(3):
			_b.add_mesh_box(Vector3(1.5, 0.06, 1.2),
				Vector3(-length * 0.25 + float(i) * length * 0.25, 3.86, 0.0), rust,
				Vector3(0.0, 0.1 * float(i), 0.04), node)
	# Topalls i enganxalls.
	_b.add_mesh_box(Vector3(0.3, 0.45, 1.6), Vector3(length * 0.5, 1.0, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.3, 0.45, 1.6), Vector3(-length * 0.5, 1.0, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(length, 3.7, 2.75), Vector3(0.0, 1.95, 0.0),
		0.0, "ColisioVago")


func build_tanker(parent: Node3D, pos: Vector3, yaw_deg: float, length: float,
		tank_mat: Material, node_name: String) -> void:
	var node := Node3D.new()
	node.name = node_name
	node.position = pos
	node.rotation_degrees.y = yaw_deg
	parent.add_child(node)
	var steel: Material = _b.mat("rail_steel")
	var rust: Material = _b.mat("rust")
	var dark: Material = _b.mat("charcoal")
	_build_bogies(node, length)
	_b.add_mesh_box(Vector3(length, 0.36, 2.3), Vector3(0.0, 1.05, 0.0), dark,
		Vector3.ZERO, node)
	# Dipòsit cilíndric horitzontal.
	var tank := MeshInstance3D.new()
	tank.mesh = MeshFactory.cylinder(1.25, length - 0.8, 24)
	tank.material_override = tank_mat
	tank.position = Vector3(0.0, 2.2, 0.0)
	tank.rotation = Vector3(0.0, 0.0, PI * 0.5)
	node.add_child(tank)
	for i in range(4):
		var rx := -length * 0.32 + float(i) * length * 0.21
		var band := MeshInstance3D.new()
		band.mesh = MeshFactory.cylinder(1.31, 0.16, 24)
		band.material_override = rust
		band.position = Vector3(rx, 2.2, 0.0)
		band.rotation = Vector3(0.0, 0.0, PI * 0.5)
		node.add_child(band)
	_b.add_mesh_box(Vector3(0.7, 0.35, 0.7), Vector3(0.0, 3.55, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.5, 0.12, 0.5), Vector3(0.0, 3.76, 0.0), rust,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.28, 0.45, 1.6), Vector3(length * 0.5, 1.0, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.28, 0.45, 1.6), Vector3(-length * 0.5, 1.0, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(length, 3.45, 2.65), Vector3(0.0, 1.75, 0.0),
		0.0, "ColisioCisterna")


func build_flatbed(parent: Node3D, pos: Vector3, yaw_deg: float, length: float,
		node_name: String) -> void:
	var node := Node3D.new()
	node.name = node_name
	node.position = pos
	node.rotation_degrees.y = yaw_deg
	parent.add_child(node)
	var steel: Material = _b.mat("rail_steel")
	var dark: Material = _b.mat("charcoal")
	var rust: Material = _b.mat("rust")
	var planks: Material = _b.mat("planks")
	_build_bogies(node, length)
	_b.add_mesh_box(Vector3(length, 0.38, 2.35), Vector3(0.0, 1.05, 0.0), dark,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(length - 0.2, 0.16, 2.45), Vector3(0.0, 1.32, 0.0),
		planks, Vector3.ZERO, node)
	for side: float in [-1.0, 1.0]:
		for i in range(5):
			var px := -length * 0.38 + float(i) * length * 0.19
			_b.add_mesh_box(Vector3(0.14, 0.85, 0.14),
				Vector3(px, 1.82, side * 1.12), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(length - 0.4, 0.12, 0.12),
			Vector3(0.0, 2.24, side * 1.12), steel, Vector3.ZERO, node)
	# Càrrega: caixes i bigues.
	for spec in [[-2.6, 2.06, 0.0], [-0.8, 2.06, 0.0], [1.4, 1.86, 0.35]]:
		_b.add_mesh_box(Vector3(1.5, 1.2, 1.5),
			Vector3(float(spec[0]), float(spec[1]), float(spec[2])), _b.mat("wood_dark"),
			Vector3(0.0, 0.12 * float(spec[0]), 0.0), node)
	for i in range(3):
		_b.add_mesh_box(Vector3(length * 0.32, 0.18, 0.2),
			Vector3(length * 0.24, 1.65 + float(i) * 0.24, -0.45 + float(i) * 0.35),
			rust, Vector3(0.0, 0.08 * float(i), 0.03), node)
	_b.add_mesh_box(Vector3(0.3, 0.45, 1.6), Vector3(length * 0.5, 1.0, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.3, 0.45, 1.6), Vector3(-length * 0.5, 1.0, 0.0), steel,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(length, 3.1, 2.65), Vector3(0.0, 1.55, 0.0),
		0.0, "ColisioPlataforma")


func _build_bogies(node: Node3D, length: float) -> void:
	var steel: Material = _b.mat("rail_steel")
	var dark: Material = _b.mat("charcoal")
	for bx: float in [-length * 0.31, length * 0.31]:
		_b.add_mesh_box(Vector3(2.2, 0.34, 2.2), Vector3(bx, 0.68, 0.0), dark,
			Vector3.ZERO, node)
		for wx: float in [bx - 0.72, bx + 0.72]:
			for side: float in [-1.0, 1.0]:
				var wheel := MeshInstance3D.new()
				wheel.mesh = MeshFactory.cylinder(0.48, 0.22, 20)
				wheel.material_override = steel
				wheel.position = Vector3(wx, 0.58, side * 0.78)
				wheel.rotation = Vector3(PI * 0.5, 0.0, 0.0)
				node.add_child(wheel)
				# Brida/ contrapès de la roda.
				_b.add_mesh_box(Vector3(0.36, 0.24, 0.2),
					Vector3(wx, 0.58, side * 0.78), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(1.8, 0.16, 0.16), Vector3(bx, 0.46, 0.86), steel,
			Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(1.8, 0.16, 0.16), Vector3(bx, 0.46, -0.86), steel,
			Vector3.ZERO, node)


func _build_signals(root: Node3D) -> void:
	var steel: Material = _b.mat("steel")
	var dark: Material = _b.mat("soot")
	var red: Material = _b.mat("signal_red")
	var amber: Material = _b.mat("signal_amber")
	var signal_specs := [[-6.8, 10.2, 0.0], [6.8, 15.2, PI], [-6.8, 20.2, 0.0],
		[6.8, 25.2, PI]]
	for spec in signal_specs:
		var p := Vector3(float(spec[0]), 0.0, float(spec[1]))
		var yaw := float(spec[2])
		_b.add_mesh_box(Vector3(0.28, 0.32, 0.28), p + Vector3(0.0, 0.16, 0.0),
			_b.mat("limestone_dark"), Vector3.ZERO, root)
		_b.add_mesh_cylinder(0.08, 3.35, p + Vector3(0.0, 1.83, 0.0), steel,
			Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(0.5, 0.95, 0.34), p + Vector3(0.0, 3.55, 0.0), dark,
			Vector3(0.0, yaw, 0.0), root)
		var face_dir := Vector3(sin(yaw), 0.0, cos(yaw)) * -0.19
		_b.add_mesh_cylinder(0.15, 0.06, p + Vector3(0.0, 3.78, 0.0) + face_dir, red,
			Vector3(PI * 0.5, yaw, 0.0), root)
		_b.add_mesh_cylinder(0.13, 0.06, p + Vector3(0.0, 3.42, 0.0) + face_dir, amber,
			Vector3(PI * 0.5, yaw, 0.0), root)
		_b.add_collision_box(root, Vector3(0.35, 3.6, 0.35), p + Vector3(0.0, 1.8, 0.0),
			0.0, "ColisioSenyal")
		var light := OmniLight3D.new()
		light.name = "LlumSenyal"
		light.position = p + Vector3(0.0, 3.8, 0.0) + face_dir * 2.0
		light.light_color = Color(1.0, 0.18, 0.12)
		light.light_energy = 1.5
		light.omni_range = 5.5
		light.shadow_enabled = false
		root.add_child(light)


func _build_bedside_debris(root: Node3D) -> void:
	# Fustes, barrils i runa fora del pas de vianants.
	_b.raso("barrel", Vector3(-38.0, 0.0, 30.0), 0.0, 1.0, true, "BarrilViesA", root)
	_b.raso("crate", Vector3(-35.8, 0.0, 30.4), 12.0, 0.95, true, "CaixaViesA", root)
	_b.raso("rubble", Vector3(36.0, 0.0, 29.2), 25.0, 0.95, false, "RunaViesA", root)
	_b.raso("rubble", Vector3(-38.2, 0.0, 9.4), -20.0, 0.9, false, "RunaViesB", root)
	_b.raso("crate", Vector3(38.0, 0.0, 10.0), -15.0, 0.95, true, "CaixaViesB", root)
	_b.raso("barrel", Vector3(39.2, 0.0, 11.0), 0.0, 1.0, true, "BarrilViesB", root)
