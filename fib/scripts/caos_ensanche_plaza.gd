extends RefCounted
## **Plaza de la Reconstrucción** d'El Ensanche: la gran plaça dura amb l'obra
## aturada al centre. Monument inacabat amb formigó i ferros, grua torre morta,
## bastida, generador, tanques, runa i fanals freds de sodi.

const CRANE_BASE := Vector3(-9.5, 0.0, -8.0)
const MONUMENT_RADIUS := 3.2
const GENERATOR_POS := Vector3(8.5, 0.0, 9.0)
const LAMP_WORK_POS := Vector3(0.0, 6.4, 0.0)

const LAMPS := [
	[-16.4, -14.0, 20.0], [16.4, -14.0, -20.0],
	[-16.4, 14.0, 160.0], [16.4, 14.0, -160.0],
	[-27.5, 6.2, 0.0], [-27.5, -6.2, 0.0],
]

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PlazaDeLaReconstruccion"
	parent.add_child(root)
	_build_monument(root)
	await _b.respira()
	_build_crane(root)
	await _b.respira()
	_build_site_equipment(root)
	await _b.respira()
	_build_lamps(root)
	await _b.respira()


func _build_monument(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MonumentoInacabado"
	root.add_child(node)
	var concrete: Material = _b.mat("concrete_cold")
	var concrete_dark: Material = _b.mat("limestone_dark")
	var concrete_pale: Material = _b.mat("concrete_pale")
	var rust: Material = _b.mat("rust")
	# Graó circular i pedestal octogonal inacabat.
	_b.add_mesh_cylinder(MONUMENT_RADIUS + 0.8, 0.35, Vector3(0.0, 0.175, 0.0),
		concrete_dark, Vector3.ZERO, node)
	_b.add_mesh_cylinder(MONUMENT_RADIUS, 0.4, Vector3(0.0, 0.55, 0.0),
		concrete, Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(6.6, 1.0, 6.6), Vector3(0.0, 0.5, 0.0), 0.0,
		"ColisioMonument")
	# Nucli del monument a mig fer, amb arestes trencades.
	_b.add_mesh_box(Vector3(3.6, 2.2, 3.2), Vector3(0.0, 1.85, 0.0), concrete_pale,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(3.0, 1.4, 2.6), Vector3(-0.2, 3.5, 0.1), concrete,
		Vector3(0.0, 8.0, 0.0), node)
	_b.add_mesh_box(Vector3(1.6, 1.8, 1.4), Vector3(-0.35, 4.9, 0.1), concrete_pale,
		Vector3(0.0, 8.0, -3.0), node)
	# Ferros de reforç sortint del formigó.
	for i in range(9):
		var a := float(i) * 0.7
		var px := cos(a) * (0.9 + 0.25 * float(i % 3))
		var pz := sin(a) * (0.9 + 0.2 * float(i % 2))
		var h := 1.4 + float(i % 4) * 0.45
		_b.add_mesh_cylinder(0.035, h, Vector3(px, 2.9 + h * 0.5, pz), rust,
			Vector3(0.12 * float(i % 3), 0.0, 0.09 * float(i % 2)), node)
	# Bastida de tubs d'acer a la cara sud del monument.
	var steel: Material = _b.mat("steel_cold")
	var wood: Material = _b.mat("wood")
	for side: float in [-1.0, 1.0]:
		for zz: float in [2.1, 3.1]:
			_b.add_mesh_cylinder(0.055, 4.4,
				Vector3(side * 2.1, 2.2, zz), steel, Vector3.ZERO, node)
	for level_y: float in [1.4, 2.9, 4.2]:
		_b.add_mesh_box(Vector3(4.4, 0.08, 0.08),
			Vector3(0.0, level_y, 2.15), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(4.4, 0.08, 0.08),
			Vector3(0.0, level_y, 3.05), steel, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(4.2, 0.06, 0.9), Vector3(0.0, 2.95, 2.65), wood,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(4.2, 0.06, 0.9), Vector3(0.0, 4.25, 2.65), wood,
		Vector3.ZERO, node)
	# Blocs de formigó i bigues abandonades a la vora de l'obra.
	_b.add_mesh_box(Vector3(2.4, 0.5, 0.7), Vector3(4.6, 0.25, 2.8), concrete,
		Vector3(0.0, 0.35, 0.0), node)
	_b.add_mesh_box(Vector3(2.0, 0.45, 0.65), Vector3(5.0, 0.72, 2.5), concrete_pale,
		Vector3(0.0, 0.55, 0.0), node)
	_b.add_collision_box(node, Vector3(3.0, 1.1, 1.8), Vector3(4.8, 0.55, 2.6), 0.0,
		"ColisioBlocsObra")


func _build_crane(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "GruaTorreAturada"
	root.add_child(node)
	var steel: Material = _b.mat("steel_cold")
	var rust: Material = _b.mat("rust")
	var concrete: Material = _b.mat("concrete_cold")
	var cx := CRANE_BASE.x
	var cz := CRANE_BASE.z
	# Sabata de formigó i contrapès.
	_b.add_mesh_box(Vector3(3.4, 0.8, 3.4), Vector3(cx, 0.4, cz), concrete, Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(3.6, 1.0, 3.6), Vector3(cx, 0.5, cz), 0.0,
		"ColisioBaseGrua")
	# Torre de gelosia: quatre muntants i travesses.
	var mast_h := 22.0
	var half := 0.75
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(0.14, mast_h, 0.14),
				Vector3(cx + sx * half, 0.8 + mast_h * 0.5, cz + sz * half), steel,
				Vector3.ZERO, node)
	var levels := 8
	for i in range(levels):
		var y := 2.6 + float(i) * 2.5
		# Travesses entre els muntants (acaben a la cara interior dels posts).
		_b.add_mesh_box(Vector3(half * 2.0 - 0.14, 0.09, 0.09),
			Vector3(cx, y, cz - half), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(half * 2.0 - 0.14, 0.09, 0.09),
			Vector3(cx, y, cz + half), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.09, 0.09, half * 2.0 - 0.14),
			Vector3(cx + half, y, cz), steel, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.09, 0.09, half * 2.0 - 0.14),
			Vector3(cx - half, y, cz), steel, Vector3.ZERO, node)
	# Braç horitzontal i contrabraç.
	var jib_y := mast_h + 0.8
	_b.add_mesh_box(Vector3(18.0, 0.65, 0.7), Vector3(cx + 5.2, jib_y, cz), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(5.0, 0.55, 0.65), Vector3(cx - 4.4, jib_y, cz), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(2.0, 0.8, 0.8), Vector3(cx, jib_y + 0.4, cz), steel,
		Vector3.ZERO, node)
	# Contrapesos.
	for i in range(3):
		_b.add_mesh_box(Vector3(0.7, 0.6, 1.1),
			Vector3(cx - 5.6 - float(i) * 0.75, jib_y - 0.48, cz), concrete,
			Vector3.ZERO, node)
	# Tirants inclinats fins al capdamunt de la torre.
	_b.add_mesh_box(Vector3(9.6, 0.08, 0.08),
		Vector3(cx + 4.3, jib_y + 1.0, cz), steel, Vector3(0.0, 0.0, 0.23), node)
	_b.add_mesh_box(Vector3(5.2, 0.08, 0.08),
		Vector3(cx - 2.3, jib_y + 1.0, cz), steel, Vector3(0.0, 0.0, -0.35), node)
	# Capçal de la torre i llum vermella de balisa.
	_b.add_mesh_box(Vector3(1.8, 0.5, 1.8), Vector3(cx, mast_h + 0.95, cz), steel,
		Vector3.ZERO, node)
	var beacon := OmniLight3D.new()
	beacon.name = "LlumBalisaGrua"
	beacon.position = Vector3(cx, mast_h + 1.5, cz)
	beacon.light_color = Color(1.0, 0.22, 0.14)
	beacon.light_energy = 2.6
	beacon.omni_range = 12.0
	beacon.shadow_enabled = false
	node.add_child(beacon)
	_b.night_lights.append({"light": beacon, "energy": 2.6, "range": 12.0})
	_b.add_mesh_box(Vector3(0.16, 0.5, 0.16), Vector3(cx, mast_h + 1.3, cz),
		_b.mat("red_lamp"), Vector3.ZERO, node)
	# Cable i ganxo buit penjant del braç.
	var hook_x := cx + 10.6
	_b.add_mesh_cylinder(0.025, 6.2, Vector3(hook_x, jib_y - 3.1, cz), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.35, 0.45, 0.35), Vector3(hook_x, jib_y - 6.25, cz),
		rust, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.55, 0.14, 0.14), Vector3(hook_x, jib_y - 6.55, cz),
		steel, Vector3.ZERO, node)


func _build_site_equipment(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "EquipamentObra"
	root.add_child(node)
	# Generador del búnker reutilitzat com a grup electrogen d'obra.
	_b.brutalist("generator", GENERATOR_POS, 25.0, 1.0, true, "GeneradorObra", node)
	_b.add_mesh_box(Vector3(0.12, 2.6, 0.12),
		Vector3(GENERATOR_POS.x, 3.9, GENERATOR_POS.z), _b.mat("steel_cold"),
		Vector3.ZERO, node)
	var work := OmniLight3D.new()
	work.name = "FocObra"
	work.position = LAMP_WORK_POS
	work.light_color = Color(0.86, 0.92, 1.0)
	work.light_energy = 4.0
	work.omni_range = 22.0
	work.shadow_enabled = true
	work.shadow_blur = 1.6
	DistrictShadows.limit_light(work)
	node.add_child(work)
	_b.night_lights.append({"light": work, "energy": 4.0, "range": 22.0})
	# Barreres, tanques i materials d'obra al voltant de la plaça.
	_b.camp("scrap_barrier", Vector3(-7.2, 0.0, 6.2), 35.0, 1.0, true, "TanacaObraA", node)
	_b.camp("scrap_barrier", Vector3(7.2, 0.0, -8.8), -30.0, 1.0, true, "TanacaObraB", node)
	_b.camp("palisade_wall", Vector3(12.6, 0.0, -8.8), 15.0, 0.95, true,
		"TancaObraNord", node)
	_b.camp("palisade_wall", Vector3(-8.8, 0.0, 9.8), -12.0, 0.95, true,
		"TancaObraSud", node)
	_b.raso("crate", Vector3(4.4, 0.0, 10.8), 12.0, 0.95, true, "CaixaObraA", node)
	_b.raso("crate", Vector3(5.2, 0.0, 11.6), -20.0, 0.9, true, "CaixaObraB", node)
	_b.raso("barrel", Vector3(3.5, 0.0, 11.8), 0.0, 1.0, true, "BarrilObra", node)
	_b.raso("rubble", Vector3(-4.4, 0.0, -6.4), 25.0, 0.9, false, "RunaObraA", node)
	_b.raso("rubble", Vector3(11.4, 0.0, 4.4), -15.0, 0.85, false, "RunaObraB", node)
	_b.raso("rubble", Vector3(-13.4, 0.0, 3.2), 40.0, 0.9, false, "RunaObraC", node)
	# Caseta de obra de xapa i bigues abandonades.
	_b.raso("container", Vector3(-14.6, 0.0, 10.0), 10.0, 1.0, true, "ContenidorObra", node)
	_b.raso("car_wreck", Vector3(-3.8, 0.0, 13.2), 28.0, 0.95, true, "CotxeObra", node)
	for i in range(4):
		_b.add_mesh_box(Vector3(4.4, 0.16, 0.16),
			Vector3(9.6 - float(i) * 0.2, 0.17 + float(i) * 0.17, -2.8 - float(i) * 0.3),
			_b.mat("rust"), Vector3(0.0, 0.22 * float(i), 0.04), node)


func _build_lamps(root: Node3D) -> void:
	for i in range(LAMPS.size()):
		var spec: Array = LAMPS[i]
		_b.street_lamp(Vector3(float(spec[0]), 0.0, float(spec[1])), float(spec[2]),
			2.0, 12.0, root)
	# Fanal extra a l'avinguda de ponent.
	_b.street_lamp(Vector3(-35.0, 0.0, 4.4), 90.0, 1.9, 11.0, root)
