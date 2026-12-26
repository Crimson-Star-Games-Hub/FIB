extends RefCounted
## **Andana i marquesina de La Estación**: plataforma de formigó amb línia groga,
## marquesina de ferro amb encavallades, coberta parcial de xapa i vidre trencat,
## columnes, fanals penjats, bancs i càrrega abandonada.

const FLICKER_OMNI := preload("res://scripts/flickering_omni.gd")

const PLATFORM_Z_CENTER := -6.0
const PLATFORM_DEPTH := 28.0
const PLATFORM_TOP := 0.04
const CANOPY_COLS_X := [-30.0, -18.0, -6.0, 6.0, 18.0, 30.0]
const COL_Z_NORTH := -6.0
const COL_Z_SOUTH := 4.0
const COL_H := 5.6
const EAVE_Z_NORTH := -8.0
const EAVE_Z_SOUTH := 6.0
const RIDGE_Z := -1.0
const EAVE_Y := 6.0
const RIDGE_Y := 7.2

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "MarquesinaAnden"
	parent.add_child(root)
	_build_platform(root)
	_build_columns(root)
	_build_roof_structure(root)
	_build_roof_panels(root)
	_build_hanging_lamps(root)
	_build_platform_props(root)


func _build_platform(root: Node3D) -> void:
	var concrete: Material = _b.mat("concrete_soot")
	var ochre: Material = _b.mat("ochre")
	var soot: Material = _b.mat("soot")
	_b.add_mesh_box(Vector3(68.0, 0.08, PLATFORM_DEPTH),
		Vector3(0.0, PLATFORM_TOP - 0.04, PLATFORM_Z_CENTER), concrete, Vector3.ZERO, root)
	# Línia groga de seguretat a la vora sud de l'andana.
	_b.add_mesh_box(Vector3(64.0, 0.025, 0.22), Vector3(0.0, PLATFORM_TOP + 0.012, 6.9),
		ochre, Vector3.ZERO, root)
	# Vora de pedra i recés fosc cap a les vies.
	_b.add_mesh_box(Vector3(68.0, 0.22, 0.35), Vector3(0.0, 0.05, 8.15), soot,
		Vector3.ZERO, root)


func _build_columns(root: Node3D) -> void:
	var steel: Material = _b.mat("steel")
	var verdigris: Material = _b.mat("verdigris")
	var concrete: Material = _b.mat("limestone_dark")
	for cx in CANOPY_COLS_X:
		for cz in [COL_Z_NORTH, COL_Z_SOUTH]:
			var p := Vector3(float(cx), 0.0, float(cz))
			_b.add_mesh_box(Vector3(0.68, 0.32, 0.68), p + Vector3(0.0, 0.16, 0.0),
				concrete, Vector3.ZERO, root)
			_b.add_mesh_cylinder(0.18, COL_H - 0.3,
				p + Vector3(0.0, 0.32 + (COL_H - 0.3) * 0.5, 0.0),
				verdigris if int(absf(float(cx))) % 12 == 0 else steel, Vector3.ZERO, root)
			_b.add_mesh_box(Vector3(0.46, 0.3, 0.46), p + Vector3(0.0, COL_H - 0.02, 0.0),
				steel, Vector3.ZERO, root)
			_b.add_collision_box(root, Vector3(0.55, COL_H, 0.55),
				p + Vector3(0.0, COL_H * 0.5, 0.0), 0.0, "ColisioColumnaMarquesina")
		# Mènsules cap a la biga de la coberta.
		for cz in [COL_Z_NORTH, COL_Z_SOUTH]:
			var dir := -1.0 if float(cz) < 0.0 else 1.0
			_b.add_mesh_box(Vector3(0.14, 0.14, 1.3),
				Vector3(float(cx), COL_H - 0.4, float(cz) + dir * 0.6), steel,
				Vector3(dir * 0.45, 0.0, 0.0), root)


func _build_roof_structure(root: Node3D) -> void:
	var steel: Material = _b.mat("steel")
	var verdigris: Material = _b.mat("verdigris")
	var slope_len := sqrt(7.0 * 7.0 + 1.2 * 1.2)
	var slope_ang := atan2(1.2, 7.0)
	for cx in CANOPY_COLS_X:
		# Encavallada: dues bigues inclinades i post central.
		var x := float(cx)
		_b.add_mesh_box(Vector3(0.2, 0.2, slope_len),
			Vector3(x, (EAVE_Y + RIDGE_Y) * 0.5, (EAVE_Z_NORTH + RIDGE_Z) * 0.5),
			steel, Vector3(-slope_ang, 0.0, 0.0), root)
		_b.add_mesh_box(Vector3(0.2, 0.2, slope_len),
			Vector3(x, (EAVE_Y + RIDGE_Y) * 0.5, (EAVE_Z_SOUTH + RIDGE_Z) * 0.5),
			steel, Vector3(slope_ang, 0.0, 0.0), root)
		_b.add_mesh_box(Vector3(0.16, 1.6, 0.16),
			Vector3(x, COL_H + 0.8, RIDGE_Z), verdigris, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(0.16, 0.16, 14.0),
			Vector3(x, COL_H, RIDGE_Z), steel, Vector3.ZERO, root)
	# Corretges longitudinals a les dues vessants.
	for pz: float in [-7.5, -5.2, -3.0, -1.0, 1.2, 3.6, 5.5]:
		var y := _roof_y(float(pz))
		_b.add_mesh_box(Vector3(60.0, 0.14, 0.14), Vector3(0.0, y - 0.12, float(pz)),
			steel, Vector3.ZERO, root)
	# Tirants creuats en alguns trams.
	for i in range(0, CANOPY_COLS_X.size() - 1, 2):
		var x0 := float(CANOPY_COLS_X[i])
		var x1 := float(CANOPY_COLS_X[i + 1])
		var mid := (x0 + x1) * 0.5
		_b.add_mesh_box(Vector3(sqrt(pow(x1 - x0, 2.0) + 16.0), 0.09, 0.09),
			Vector3(mid, COL_H + 0.35, RIDGE_Z), steel,
			Vector3(0.0, 0.0, atan2(4.0, x1 - x0)), root)


func _roof_y(z: float) -> float:
	if z <= RIDGE_Z:
		return EAVE_Y + (z - EAVE_Z_NORTH) / (RIDGE_Z - EAVE_Z_NORTH) * (RIDGE_Y - EAVE_Y)
	return RIDGE_Y + (z - RIDGE_Z) / (EAVE_Z_SOUTH - RIDGE_Z) * (EAVE_Y - RIDGE_Y)


func _build_roof_panels(root: Node3D) -> void:
	var corrugated: Material = _b.mat("corrugated")
	var verdigris: Material = _b.mat("verdigris")
	var glass: Material = _b.mat("glass")
	var slope_len := sqrt(7.0 * 7.0 + 1.2 * 1.2)
	var slope_ang := atan2(1.2, 7.0)
	# Coberta parcial: alguns trams de xapa i d'altres de vidre brut; la resta
	# queda esbotzada per veure-hi el cel.
	var north_panels := {0: corrugated, 2: glass, 4: verdigris}
	var south_panels := {0: verdigris, 1: corrugated, 3: glass, 4: corrugated}
	for i in range(CANOPY_COLS_X.size() - 1):
		var x0 := float(CANOPY_COLS_X[i])
		var x1 := float(CANOPY_COLS_X[i + 1])
		var mid := (x0 + x1) * 0.5
		var width := x1 - x0 - 0.55
		if north_panels.has(i):
			_b.add_mesh_box(Vector3(width, 0.09, slope_len + 0.25),
				Vector3(mid, (EAVE_Y + RIDGE_Y) * 0.5 + 0.12,
					(EAVE_Z_NORTH + RIDGE_Z) * 0.5),
				north_panels[i] as Material, Vector3(-slope_ang, 0.0, 0.0), root)
		if south_panels.has(i):
			_b.add_mesh_box(Vector3(width, 0.09, slope_len + 0.25),
				Vector3(mid, (EAVE_Y + RIDGE_Y) * 0.5 + 0.12,
					(EAVE_Z_SOUTH + RIDGE_Z) * 0.5),
				south_panels[i] as Material, Vector3(slope_ang, 0.0, 0.0), root)


func _build_hanging_lamps(root: Node3D) -> void:
	var steel: Material = _b.mat("steel")
	var shade: Material = _b.mat("soot")
	var bulb: Material = _b.mat("cold_lamp")
	var positions := [Vector3(-18.0, 0.0, -1.6), Vector3(-6.0, 0.0, -1.6),
		Vector3(6.0, 0.0, -1.6), Vector3(18.0, 0.0, -1.6)]
	for i in range(positions.size()):
		var p: Vector3 = positions[i]
		var rod_len := 1.55
		_b.add_mesh_cylinder(0.045, rod_len, p + Vector3(0.0, 5.95, 0.0), steel,
			Vector3.ZERO, root)
		_b.add_mesh_cylinder(0.6, 0.36, p + Vector3(0.0, 5.05, 0.0), shade,
			Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(0.28, 0.16, 0.28), p + Vector3(0.0, 4.82, 0.0), bulb,
			Vector3.ZERO, root)
		var light := FLICKER_OMNI.new()
		light.name = "LlumMarquesina%d" % i
		light.position = p + Vector3(0.0, 4.7, 0.0)
		light.light_color = Color(0.76, 0.86, 1.0)
		light.light_energy = 2.4
		light.omni_range = 14.0
		light.shadow_enabled = i == 1
		light.shadow_blur = 1.8
		light.base_energy = 2.4
		light.flicker_speed = 0.9
		light.min_factor = 0.86
		light.seed_offset = float(i) * 1.3
		root.add_child(light)
		_b.night_lights.append({"light": light, "energy": 2.4, "range": 14.0})


func _build_platform_props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariAnden"
	root.add_child(node)
	_b.raso("bench", Vector3(-23.5, PLATFORM_TOP, -4.0), 90.0, 1.0, true,
		"BancAndenA", node)
	_b.raso("bench", Vector3(-14.8, PLATFORM_TOP, -4.0), 90.0, 1.0, true,
		"BancAndenB", node)
	_b.raso("bench", Vector3(16.2, PLATFORM_TOP, 1.8), -90.0, 1.0, true,
		"BancAndenC", node)
	_b.raso("trash_bin", Vector3(-11.2, PLATFORM_TOP, -5.4), 0.0, 1.0, false,
		"PapereraAnden", node)
	_b.raso("trash_bag", Vector3(-10.2, PLATFORM_TOP, -5.8), 20.0, 1.0, false,
		"BossesAnden", node)
	_b.raso("crate", Vector3(10.4, PLATFORM_TOP, -5.2), 15.0, 0.95, true,
		"CaixaAndenA", node)
	_b.raso("crate", Vector3(11.4, PLATFORM_TOP, -4.4), -12.0, 0.9, true,
		"CaixaAndenB", node)
	_b.raso("barrel", Vector3(12.3, PLATFORM_TOP, -5.0), 0.0, 1.0, true,
		"BarrilAnden", node)
	_b.raso("rubble", Vector3(-27.6, 0.0, 1.8), 25.0, 0.9, false, "RunaAnden", node)
	_b.raso("rubble", Vector3(21.4, 0.0, 3.0), -15.0, 0.9, false, "RunaAnden2", node)
