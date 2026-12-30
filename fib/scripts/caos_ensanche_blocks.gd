extends RefCounted
## **Bloques del Ensanche**: blocs de formigó inacabats de la reconstrucció
## fallida, amb forjats, pilars, nuclis massissos, coronacions obertes amb
## ferros, passarel·les i un skyline de fons. Totes les peces tenen col·lisió
## AABB explícita i materials PBR de `caos_ensanche_builder.gd`.

const BLOCKS := [
	["BlocNoroestA", -34.0, -25.0, 14.0, 20.0, 4, "concrete_cold"],
	["BlocNoroestB", -21.5, -36.0, 8.0, 11.0, 5, "concrete_pale"],
	["BlocSudOestA", -30.0, 28.0, 20.0, 16.0, 4, "concrete_cold"],
	["BlocSudOestB", -12.0, 31.0, 10.0, 16.0, 3, "concrete_pale"],
	["BlocSudEstA", 28.0, 28.0, 18.0, 16.0, 5, "concrete_cold"],
	["BlocSudEstB", 14.0, 34.0, 8.0, 12.0, 3, "concrete_pale"],
	["TorreInacabadaEst", 46.0, -34.0, 10.0, 12.0, 7, "concrete_cold"],
]

const BACKDROP := [
	["house_2f", -51.0, -30.0, 90.0],
	["house_2f", -51.0, 30.0, 90.0],
	["house_2f", 51.0, 30.0, -90.0],
	["house_2f", 51.0, -10.0, -90.0],
	["factory_ruined", 0.0, -55.0, 0.0],
]

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BloquesDelEnsanche"
	parent.add_child(root)
	for spec in BLOCKS:
		var arr: Array = spec
		_build_block(root, String(arr[0]), float(arr[1]), float(arr[2]),
			float(arr[3]), float(arr[4]), int(arr[5]), String(arr[6]))
	_build_skybridge(root)
	_build_backdrop(root)


func _build_block(parent: Node3D, nm: String, cx: float, cz: float, w: float,
		d: float, floors: int, mat_name: String) -> void:
	var node := Node3D.new()
	node.name = nm
	parent.add_child(node)
	var core_mat: Material = _b.mat(mat_name)
	var pale: Material = _b.mat("concrete_pale")
	var dark: Material = _b.mat("concrete_dark")
	var steel: Material = _b.mat("steel_cold")
	var rust: Material = _b.mat("rust")
	var floor_h := 3.1
	var h := float(floors) * floor_h
	_b.add_collision_box(node, Vector3(w, h, d), Vector3(cx, h * 0.5, cz), 0.0,
		"ColisioBlocEnsanche")
	# Nucli massís interior (deixa el darrer pis com a estructura oberta).
	var core_h := h - 2.4
	if core_h > 2.0:
		_b.add_mesh_box(Vector3(w - 1.5, core_h, d - 1.5),
			Vector3(cx, core_h * 0.5 - 0.04, cz), core_mat, Vector3.ZERO, node)
	# Forjats intermedis.
	for f in range(1, floors):
		var sy := float(f) * floor_h
		_b.add_mesh_box(Vector3(w + 0.35, 0.28, d + 0.35),
			Vector3(cx, sy - 0.14, cz), pale, Vector3.ZERO, node)
	# Pilars perimetrals fins a la coronació oberta.
	var cols_x := [-w * 0.5 + 0.35, -w * 0.12, w * 0.12, w * 0.5 - 0.35]
	var cols_z := [-d * 0.5 + 0.35, d * 0.5 - 0.35]
	for px in cols_x:
		for pz in cols_z:
			_b.add_mesh_box(Vector3(0.5, h - 0.1, 0.5),
				Vector3(cx + float(px), (h - 0.1) * 0.5 + 0.05, cz + float(pz)),
				pale, Vector3.ZERO, node)
	# Bigues de la coronació oberta (alçades diferents per no coincidir cares).
	_b.add_mesh_box(Vector3(w + 0.3, 0.32, 0.45),
		Vector3(cx, h - 0.18, cz - d * 0.5 + 0.35), pale, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(w + 0.3, 0.32, 0.45),
		Vector3(cx, h - 0.18, cz + d * 0.5 - 0.35), pale, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.45, 0.22, d + 0.3),
		Vector3(cx - w * 0.5 + 0.35, h - 0.23, cz), pale, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.45, 0.22, d + 0.3),
		Vector3(cx + w * 0.5 - 0.35, h - 0.23, cz), pale, Vector3.ZERO, node)
	# Ferros de reforç a la coronació.
	for i in range(4):
		var rx := cx - w * 0.3 + float(i) * w * 0.2
		var rh := 0.6 + float(i % 3) * 0.35
		_b.add_mesh_cylinder(0.04, rh, Vector3(rx, h + rh * 0.5, cz + d * 0.5 - 0.35),
			rust, Vector3.ZERO, node)
	# Façana: finestres fosques, xapa i alguna planta tapiada.
	var south_z := cz + d * 0.5 - 0.74
	for f in range(1, min(floors, 4)):
		var wy := float(f) * floor_h + 1.55
		if wy + 0.68 > core_h:
			continue  # planta oberta: no hi ha paret on posar-les
		for wx in [-w * 0.32, 0.0, w * 0.32]:
			_b.add_mesh_box(Vector3(1.5, 1.35, 0.12),
				Vector3(cx + float(wx), wy, south_z + 0.02), dark, Vector3.ZERO, node)
	# Xapa i tancaments de ocupació a la planta baixa.
	_b.add_mesh_box(Vector3(w * 0.45, 2.1, 0.12),
		Vector3(cx - w * 0.18, 1.15, south_z + 0.08), _b.mat("corrugated"),
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(w * 0.22, 1.2, 0.12),
		Vector3(cx + w * 0.28, 2.1, south_z + 0.08), _b.mat("corrugated"),
		Vector3(0.0, 0.0, 0.04), node)
	# Canaló / conducte metàl·lic exterior.
	_b.add_mesh_cylinder(0.09, h - 1.0,
		Vector3(cx + w * 0.5 - 0.65, (h - 1.0) * 0.5 + 0.2, cz + d * 0.5 - 0.15),
		steel, Vector3.ZERO, node)


func _build_skybridge(root: Node3D) -> void:
	# Passarel·la de xapa entre els dos blocs del sud-oest.
	var node := Node3D.new()
	node.name = "PassarelaSudOest"
	root.add_child(node)
	_b.add_mesh_box(Vector3(3.4, 0.28, 2.2), Vector3(-18.5, 6.33, 26.5),
		_b.mat("concrete_cold"), Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(3.2, 0.08, 0.14), Vector3(-18.5, 7.35, 25.45),
		_b.mat("steel_cold"), Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(3.2, 0.08, 0.14), Vector3(-18.5, 7.35, 27.55),
		_b.mat("steel_cold"), Vector3.ZERO, node)
	for sx: float in [-1.5, -0.5, 0.5, 1.5]:
		for sz: float in [-0.95, 0.95]:
			_b.add_mesh_box(Vector3(0.08, 0.9, 0.08),
				Vector3(-18.5 + sx, 6.88, 26.5 + sz), _b.mat("steel_cold"),
				Vector3.ZERO, node)


func _build_backdrop(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "FonsEnsanche"
	root.add_child(node)
	for raw in BACKDROP:
		var spec: Array = raw
		_b.raso(String(spec[0]), Vector3(float(spec[1]), 0.0, float(spec[2])),
			float(spec[3]), 1.0, false, "FonsEnsanche", node)
