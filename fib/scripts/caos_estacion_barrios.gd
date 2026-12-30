extends RefCounted
## **Barris de La Estación**: Mercado Negro a ponent, Talleres amb banc de
## fabricació a llevant, Corrales de la Horda al sud-oest, Almacén de la
## Estación al sud-est i skyline industrial de fons. Tots els rètols físics
## són en castellà.

const CRAFTING_BENCH_SCRIPT := preload("res://scripts/crafting_bench.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const WAREHOUSE_CENTER := Vector3(28.0, 0.0, 37.5)
const WAREHOUSE_SIZE := Vector3(20.0, 7.2, 11.0)
const WAREHOUSE_DOOR_POS := Vector3(28.0, 1.6, 31.84)
const BENCH_POS := Vector3(36.2, 0.0, -8.0)
const CORRAL_NORTH_Z := 34.0
const CORRAL_SOUTH_Z := 42.0
const CORRAL_A_X0 := -40.0
const CORRAL_A_X1 := -28.0
const CORRAL_B_X0 := -26.0
const CORRAL_B_X1 := -14.0

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BarriosEstacion"
	parent.add_child(root)
	_build_mercado(root)
	_build_talleres(root)
	_build_corrales(root)
	_build_almacen(root)
	_build_backdrop_and_props(root)


# ============================================================================
#  Mercado Negro (ponent)
# ============================================================================

func _build_mercado(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MercadoNegro"
	root.add_child(node)
	var steel: Material = _b.mat("steel")
	var wood: Material = _b.mat("wood_dark")
	# Parades de contraban al llarg de la paret de ponent.
	for i in range(4):
		var pz := -14.0 + float(i) * 6.0
		_b.raso("market_stall", Vector3(-37.6, 0.0, pz), 90.0, 1.0, true,
			"ParadaMercadoNegro%d" % i, node)
	_b.raso("market_shelf", Vector3(-41.0, 0.0, -4.0), 0.0, 1.0, true,
		"PrestatgeMercadoNegroA", node)
	_b.raso("market_shelf", Vector3(-41.0, 0.0, 1.5), 0.0, 1.0, true,
		"PrestatgeMercadoNegroB", node)
	for spec in [[-33.8, 4.2, 12.0], [-31.8, -0.8, -20.0], [-32.8, -15.2, 32.0],
			[-35.8, -10.4, 5.0], [-30.8, -1.0, -12.0]]:
		_b.raso("crate", Vector3(float(spec[0]), 0.0, float(spec[1])),
			float(spec[2]), 0.95, true, "CaixaMercadoNegro", node)
	for pz in [-13.0, -6.6, 0.8, 3.4]:
		_b.raso("barrel", Vector3(-34.2, 0.0, pz), 0.0, 1.0, true,
			"BarrilMercadoNegro", node)
	_b.raso("rubble", Vector3(-29.6, 0.0, -17.0), -15.0, 0.85, false,
		"RunaMercadoNegroB", node)
	# Rètol MERCADO NEGRO mirant a l'andana (est).
	for sz: float in [-1.5, 1.5]:
		_b.add_mesh_box(Vector3(0.14, 4.2, 0.14),
			Vector3(-24.2, 2.1, -8.0 + sz), steel, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.22, 4.2, 0.22),
			Vector3(-24.2, 2.1, -8.0 + sz), 0.0, "ColisioPostRetolMercat")
	_b.add_sign("MERCADO NEGRO", Vector3(-24.1, 3.85, -8.0), 90.0, 24,
		Color(0.92, 0.86, 0.7), node)
	# Fanal de sodi propi del mercat.
	_b.add_mesh_box(Vector3(0.28, 0.35, 0.28), Vector3(-25.0, 3.9, -1.17),
		wood, Vector3.ZERO, node)
	var lamp := OmniLight3D.new()
	lamp.name = "LlumMercadoNegro"
	lamp.position = Vector3(-25.0, 3.7, -1.4)
	lamp.light_color = Color(1.0, 0.72, 0.4)
	lamp.light_energy = 2.2
	lamp.omni_range = 12.0
	lamp.shadow_enabled = false
	node.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.2, "range": 12.0})


# ============================================================================
#  Talleres (llevant) amb banc de fabricació
# ============================================================================

func _build_talleres(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TalleresEstacion"
	root.add_child(node)
	var brick: Material = _b.mat("brick_soot")
	var steel: Material = _b.mat("steel")
	var verdigris: Material = _b.mat("verdigris")
	var corrugated: Material = _b.mat("corrugated")
	var concrete: Material = _b.mat("concrete_soot")
	# Nau oberta per ponent: paret del fons, laterals, pilars i coberta de xapa.
	_b.add_mesh_box(Vector3(0.5, 4.8, 12.6), Vector3(41.0, 2.4, -8.0), brick,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(0.5, 4.8, 12.6), Vector3(41.0, 2.4, -8.0),
		0.0, "ColisioFonsTallers")
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(14.0, 4.8, 0.45), Vector3(34.0, 2.4, -8.0 + side * 6.2),
			brick, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(14.0, 4.8, 0.5),
			Vector3(34.0, 2.4, -8.0 + side * 6.2), 0.0, "ColisioLateralTallers")
	for px: float in [27.2, 34.0, 40.6]:
		for pz: float in [-14.0, -2.0]:
			_b.add_mesh_cylinder(0.16, 4.7, Vector3(px, 2.35, pz), verdigris,
				Vector3.ZERO, node)
			_b.add_collision_box(node, Vector3(0.42, 4.7, 0.42),
				Vector3(px, 2.35, pz), 0.0, "ColisioPilarTallers")
	_b.add_mesh_box(Vector3(14.8, 0.28, 13.0), Vector3(34.0, 5.95, -8.0),
		corrugated, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.35, 0.45, 12.6), Vector3(27.0, 4.55, -8.0), concrete,
		Vector3.ZERO, node)
	_b.add_sign("TALLERES", Vector3(26.78, 4.55, -8.0), -90.0, 24,
		Color(0.92, 0.86, 0.72), node)
	# Banc de fabricació funcional (orientat cap a l'oest, mirant a l'entrada).
	var bench = CRAFTING_BENCH_SCRIPT.new()
	bench.name = "BancFabricacioEstacion"
	bench.position = BENCH_POS
	bench.rotation.y = -PI * 0.5
	node.add_child(bench)
	# Eines i estoc del taller.
	_b.factory("workbench", Vector3(39.6, 0.0, -10.6), 90.0, 0.9, true,
		"BancTaller", node)
	_b.factory("office_desk", Vector3(39.7, 0.0, -3.6), 90.0, 0.95, true,
		"EscriptoriTaller", node)
	_b.factory("pallet_crates", Vector3(29.2, 0.0, -12.4), 15.0, 1.0, true,
		"PaletTaller", node)
	_b.brutalist("storage_rack", Vector3(39.8, 0.0, -6.6), 90.0, 1.0, true,
		"PrestatgeTaller", node)
	_b.brutalist("generator", Vector3(30.0, 0.0, -3.2), 20.0, 0.9, true,
		"GeneradorTaller", node)
	_b.raso("barrel", Vector3(32.6, 0.0, -4.8), 0.0, 1.0, true, "BarrilTaller", node)
	_b.raso("crate", Vector3(38.2, 0.0, -13.0), 18.0, 0.95, true, "CaixaTaller", node)
	_b.factory("hand_truck", Vector3(29.0, 0.0, -6.2), 115.0, 1.0, true,
		"CarretoTaller", node)
	# Llum de treball freda.
	var lamp := OmniLight3D.new()
	lamp.name = "LlumTallers"
	lamp.position = Vector3(34.0, 4.6, -8.0)
	lamp.light_color = Color(0.78, 0.88, 1.0)
	lamp.light_energy = 2.8
	lamp.omni_range = 14.0
	lamp.shadow_enabled = true
	lamp.shadow_blur = 1.6
	node.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.8, "range": 14.0})


# ============================================================================
#  Corrales de la Horda (sud-oest)
# ============================================================================

func _build_corrales(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CorralesDeLaHorda"
	root.add_child(node)
	_build_pen(node, "CorralA", CORRAL_A_X0, CORRAL_A_X1, true)
	_build_pen(node, "CorralB", CORRAL_B_X0, CORRAL_B_X1, false)
	var steel: Material = _b.mat("steel")
	var dark: Material = _b.mat("soot")
	# Càbies, estaques i fita de la Horda al corral B.
	_b.camp("hanging_cage", Vector3(-20.0, 0.0, 38.6), 12.0, 1.0, false,
		"GabiaCorral", node)
	_b.camp("skull_pike", Vector3(-24.2, 0.0, 35.0), 20.0, 0.95, false,
		"EstacaCorralA", node)
	_b.camp("skull_pike", Vector3(-16.4, 0.0, 35.2), -15.0, 0.95, false,
		"EstacaCorralB", node)
	_b.raso("crate", Vector3(-24.6, 0.0, 40.6), 12.0, 0.95, true, "CaixaCorral", node)
	_b.raso("barrel", Vector3(-15.2, 0.0, 40.8), 0.0, 1.0, true, "BarrilCorral", node)
	_b.raso("rubble", Vector3(-40.8, 0.0, 31.6), 15.0, 0.9, false, "RunaCorral", node)
	# Rètol CORRALES sobre el passadís entre els dos corrals.
	for sx: float in [-0.95, 0.95]:
		_b.add_mesh_box(Vector3(0.14, 4.2, 0.14),
			Vector3(-27.0 + sx, 2.1, 33.0), steel, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(2.6, 0.18, 0.18), Vector3(-27.0, 4.2, 33.0), steel,
		Vector3.ZERO, node)
	_b.add_sign("CORRALES", Vector3(-27.0, 3.75, 32.86), PI, 22, Color(0.9, 0.82, 0.66),
		node)
	# Braser de la Horda a l'entrada del passadís.
	_b.camp("fire_pit", Vector3(-27.0, 0.0, 31.3), 15.0, 0.9, false, "BraserCorral", node)
	var lamp := OmniLight3D.new()
	lamp.name = "LlumBraserCorral"
	lamp.position = Vector3(-27.0, 1.1, 31.3)
	lamp.light_color = Color(1.0, 0.5, 0.22)
	lamp.light_energy = 2.1
	lamp.omni_range = 9.0
	lamp.shadow_enabled = false
	node.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.1, "range": 9.0})


func _build_pen(node: Node3D, nm: String, x0: float, x1: float, _with_prisoner: bool) -> void:
	var pen := Node3D.new()
	pen.name = nm
	node.add_child(pen)
	var brick: Material = _b.mat("brick_soot")
	var steel: Material = _b.mat("steel")
	var cx := (x0 + x1) * 0.5
	var width := x1 - x0
	var depth := CORRAL_SOUTH_Z - CORRAL_NORTH_Z
	var cz := (CORRAL_NORTH_Z + CORRAL_SOUTH_Z) * 0.5
	# Murs baixos de maó.
	for edge in [[cx, CORRAL_NORTH_Z, width + 0.35, 0.35],
			[cx, CORRAL_SOUTH_Z, width + 0.35, 0.35],
			[x0, cz, 0.35, depth], [x1, cz, 0.35, depth]]:
		_b.add_mesh_box(Vector3(float(edge[2]), 1.0, float(edge[3])),
			Vector3(float(edge[0]), 0.5, float(edge[1])), brick, Vector3.ZERO, pen)
		_b.add_collision_box(pen, Vector3(float(edge[2]), 3.0, float(edge[3])),
			Vector3(float(edge[0]), 1.5, float(edge[1])), 0.0, "ColisioCorral")
	# Reixa de ferro per sobre dels murs.
	var step := 0.55
	var nx := int(floor(width / step))
	for i in range(1, nx):
		var bx := x0 + float(i) * step
		for bz: float in [CORRAL_NORTH_Z, CORRAL_SOUTH_Z]:
			_b.add_mesh_cylinder(0.035, 2.2, Vector3(bx, 2.1, bz), steel,
				Vector3.ZERO, pen)
	for i in range(1, int(floor(depth / step)) + 1):
		var bz2 := CORRAL_NORTH_Z + float(i) * step
		for bx2: float in [x0, x1]:
			_b.add_mesh_cylinder(0.035, 2.2, Vector3(bx2, 2.1, bz2), steel,
				Vector3.ZERO, pen)
	for edge in [[cx, CORRAL_NORTH_Z, width], [cx, CORRAL_SOUTH_Z, width]]:
		_b.add_mesh_box(Vector3(float(edge[2]), 0.09, 0.09),
			Vector3(float(edge[0]), 3.2, float(edge[1])), steel, Vector3.ZERO, pen)
	for edge in [[x0, cz, depth], [x1, cz, depth]]:
		_b.add_mesh_box(Vector3(0.09, 0.09, float(edge[2])),
			Vector3(float(edge[0]), 3.2, float(edge[1])), steel, Vector3.ZERO, pen)


# ============================================================================
#  Almacén de la Estación (sud-est)
# ============================================================================

func _build_almacen(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "AlmacenExterior"
	root.add_child(node)
	var brick: Material = _b.mat("brick_soot")
	var concrete: Material = _b.mat("concrete_soot")
	var corrugated: Material = _b.mat("corrugated")
	var rust: Material = _b.mat("rust")
	var dark: Material = _b.mat("charcoal")
	_b.add_mesh_box(WAREHOUSE_SIZE, WAREHOUSE_CENTER + Vector3(0.0, WAREHOUSE_SIZE.y * 0.5, 0.0),
		brick, Vector3.ZERO, node)
	_b.add_collision_box(node, WAREHOUSE_SIZE,
		WAREHOUSE_CENTER + Vector3(0.0, WAREHOUSE_SIZE.y * 0.5, 0.0), 0.0,
		"ColisioAlmacenExterior")
	_b.add_mesh_box(Vector3(WAREHOUSE_SIZE.x + 0.8, 0.45, WAREHOUSE_SIZE.z + 0.8),
		Vector3(WAREHOUSE_CENTER.x, WAREHOUSE_SIZE.y + 0.22, WAREHOUSE_CENTER.z),
		corrugated, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(WAREHOUSE_SIZE.x + 0.3, 0.9, WAREHOUSE_SIZE.z + 0.3),
		Vector3(WAREHOUSE_CENTER.x, 0.45, WAREHOUSE_CENTER.z), concrete, Vector3.ZERO, node)
	# Façana nord (z = 32) amb porta funcional i rètol ALMACÉN.
	var fac: Node3D = _b.facade(node, Vector3(WAREHOUSE_CENTER.x, 0.0, 32.0), PI,
		"FacanaAlmacen")
	_b.add_mesh_box(Vector3(3.2, 4.0, 0.16), Vector3(0.0, 2.0, 0.09), dark,
		Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(18.0, 0.35, 0.4), Vector3(0.0, 6.35, 0.2), concrete,
		Vector3.ZERO, fac)
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.45, 4.6, 0.5),
			Vector3(side * 1.95, 2.3, 0.25), concrete, Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(4.4, 0.45, 0.5), Vector3(0.0, 4.55, 0.25), concrete,
		Vector3.ZERO, fac)
	_b.add_sign("ALMACÉN", Vector3(0.0, 5.3, 0.32), 0.0, 30, Color(0.94, 0.88, 0.72),
		fac)
	for sx: float in [-6.8, 6.8]:
		_b.add_mesh_box(Vector3(2.2, 1.1, 0.14), Vector3(sx, 5.2, 0.1), dark,
			Vector3.ZERO, fac)
		_b.add_mesh_box(Vector3(2.4, 0.14, 0.2), Vector3(sx, 4.6, 0.12), rust,
			Vector3.ZERO, fac)
	var door = DOOR_SCRIPT.new()
	door.name = "PortaAlmacen"
	door.width = 2.8
	door.height = 3.2
	door.position = WAREHOUSE_DOOR_POS
	door.panel_material = rust
	door.metal_door = true
	door.scene_path = SceneTransitionsScript.scene_path("caos_almacen")
	door.transition_title = "ALMACÉN DE LA ESTACIÓN"
	door.arrival_id = &"caos_almacen_from_estacion"
	door.prompt_text = "Entrar a l'Almacén [E]"
	node.add_child(door)
	# Plataforma de càrrega a ponent i caixes fora.
	_b.add_mesh_box(Vector3(2.6, 0.9, 6.0), Vector3(17.0, 0.45, 36.5), concrete,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(2.6, 0.9, 6.0), Vector3(17.0, 0.45, 36.5), 0.0,
		"ColisioMollAlmacen")
	_b.raso("crate", Vector3(22.2, 0.0, 30.8), 15.0, 0.95, true, "CaixaAlmacenA", node)
	_b.raso("crate", Vector3(23.0, 0.0, 30.0), -18.0, 0.9, true, "CaixaAlmacenB", node)
	_b.raso("barrel", Vector3(20.8, 0.0, 30.6), 0.0, 1.0, true, "BarrilAlmacen", node)
	_b.factory("pallet_crates", Vector3(33.2, 0.0, 30.6), 5.0, 1.0, true,
		"PaletAlmacen", node)
	# Llums de moll a banda i banda de la porta.
	for sx: float in [-3.2, 3.2]:
		_b.add_mesh_box(Vector3(0.28, 0.42, 0.24),
			Vector3(28.0 + sx, 3.5, 31.89), _b.mat("signal_amber"), Vector3.ZERO, node)
		var lamp := OmniLight3D.new()
		lamp.name = "LlumMollAlmacen"
		lamp.position = Vector3(28.0 + sx, 3.45, 31.2)
		lamp.light_color = Color(1.0, 0.72, 0.4)
		lamp.light_energy = 2.0
		lamp.omni_range = 9.0
		lamp.shadow_enabled = false
		node.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 2.0, "range": 9.0})


func _build_backdrop_and_props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "FonsEstacion"
	root.add_child(node)
	# Fanals i brossa exterior fora de les zones de pas.
	_b.street_lamp(Vector3(-20.0, 0.0, -20.5), 180.0, 1.9, 11.0, root)
	_b.street_lamp(Vector3(20.0, 0.0, -20.5), 0.0, 1.9, 11.0, root)
	_b.street_lamp(Vector3(8.2, 0.0, 30.8), -90.0, 1.8, 10.0, root)
	_b.street_lamp(Vector3(-8.2, 0.0, 30.8), 90.0, 1.8, 10.0, root)
	_b.raso("bus_stop", Vector3(-40.8, 0.0, -21.0), 90.0, 1.0, true, "MarquesinaEstacio", root)
	_b.raso("bench", Vector3(-35.4, 0.0, -21.2), 90.0, 1.0, true, "BancExteriorA", root)
	_b.raso("bench", Vector3(35.4, 0.0, -21.2), -90.0, 1.0, true, "BancExteriorB", root)
	_b.raso("car_wreck", Vector3(15.0, 0.0, -20.0), 28.0, 0.95, true, "CotxeEstacio", root)
	_b.raso("dumpster", Vector3(-41.0, 0.0, -17.0), 90.0, 1.0, true, "ContenidorEstacio", root)
	_b.raso("trash_bin", Vector3(-9.2, 0.0, -21.2), 0.0, 1.0, false, "PapereraEstacioA", root)
	_b.raso("trash_bag", Vector3(-11.6, 0.0, -21.6), 25.0, 1.0, false, "BossesEstacioA", root)
	_b.raso("rubble", Vector3(8.8, 0.0, -21.2), 10.0, 0.95, false, "RunaEstacioA", root)
	_b.raso("rubble", Vector3(40.4, 0.0, 30.6), -15.0, 0.95, false, "RunaEstacioB", root)
	_b.raso("rubble", Vector3(-42.4, 0.0, 16.0), 25.0, 0.9, false, "RunaEstacioC", root)
