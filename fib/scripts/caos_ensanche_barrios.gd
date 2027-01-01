extends RefCounted
## **Casa de Canvi de los Barons**, **la torre de la Salma** i mobiliari urbà
## d'El Ensanche. La Casa de Canvi és un taulell exterior amb finestra enreixada
## i un petit rebedor tancat; la torre és l'obsessió personal de la Salma —una
## torre de formigó a mig fer amb antena, ràdio i generador per parlar amb el
## Tecnat—, no cap delegació oficial: el Tecnat és aïllacionista i no té seu
## enlloc més enllà de les seves fronteres.

const CASA_CENTER := Vector3(29.0, 0.0, 5.0)
const CASA_COUNTER_POS := Vector3(22.65, 0.21, 5.0)
const TORRE_CENTER := Vector3(30.0, 0.0, -28.0)
const TORRE_FRONT_Z := -23.0
const TORRE_RADIO_POS := Vector3(33.0, 0.96, -20.4)

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EdificisEnsanche"
	parent.add_child(root)
	_build_casa_de_cambio(root)
	await _b.respira()
	_build_torre_salma(root)
	await _b.respira()
	_build_street_props(root)
	await _b.respira()


# ============================================================================
#  Casa de Canvi de los Barons
# ============================================================================

func _build_casa_de_cambio(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CasaDeCambio"
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var wood: Material = _b.mat("wood_dark")
	var steel: Material = _b.mat("steel_cold")
	var roof: Material = _b.mat("concrete_cold")
	var gold: Material = _b.mat("deco_gold")
	var floor_mat: Material = _b.mat("concrete_dark")
	# Solera interior.
	_b.add_mesh_box(Vector3(12.0, 0.12, 12.0), Vector3(CASA_CENTER.x, 0.0, CASA_CENTER.z),
		floor_mat, Vector3.ZERO, node)
	# Paret del darrere (est) i laterals (nord/sud).
	_b.add_mesh_box(Vector3(0.5, 4.8, 12.5), Vector3(35.25, 2.4, 5.0), stone_dark,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(0.5, 4.8, 12.5), Vector3(35.25, 2.4, 5.0), 0.0,
		"ColisioCasaCambioEst")
	for side: float in [-1.0, 1.0]:
		var wz := 5.0 + side * 6.25
		_b.add_mesh_box(Vector3(11.75, 4.8, 0.5), Vector3(29.125, 2.4, wz), stone_dark,
			Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(11.75, 4.8, 0.5),
			Vector3(29.125, 2.4, wz), 0.0, "ColisioCasaCambioLateral")
	# Façana oest (x = 23): brancals, mur baix, llinda i finestreta de taulell.
	var fx := 23.0
	for side: float in [-1.0, 1.0]:
		var z0 := 5.0 + side * 4.85
		_b.add_mesh_box(Vector3(0.5, 4.8, 3.3), Vector3(fx, 2.4, z0), stone,
			Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.5, 4.8, 3.3), Vector3(fx, 2.4, z0),
			0.0, "ColisioCasaCambioFront")
	_b.add_mesh_box(Vector3(0.5, 1.15, 6.4), Vector3(fx, 0.575, 5.0), stone,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(0.5, 1.15, 6.4), Vector3(fx, 0.575, 5.0),
		0.0, "ColisioCasaCambioTaulell")
	_b.add_mesh_box(Vector3(0.5, 1.6, 6.4), Vector3(fx, 4.0, 5.0), stone,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(0.5, 1.6, 6.4), Vector3(fx, 4.0, 5.0),
		0.0, "ColisioCasaCambioLlinda")
	# Taulell de fusta amb vora de llautó.
	_b.add_mesh_box(Vector3(1.3, 0.12, 6.8), Vector3(22.62, 1.21, 5.0), wood,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(1.34, 0.04, 6.84), Vector3(22.62, 1.29, 5.0), gold,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(1.3, 1.3, 6.8), Vector3(22.62, 0.65, 5.0),
		0.0, "ColisioCasaCambioMostrador")
	# Reixa de ferro de la finestra.
	for i in range(13):
		var bz := 2.0 + float(i) * 0.5
		_b.add_mesh_cylinder(0.035, 1.92, Vector3(22.94, 2.24, bz), steel,
			Vector3.ZERO, node)
	for by: float in [1.62, 2.52]:
		_b.add_mesh_box(Vector3(0.08, 0.07, 6.35), Vector3(22.9, by, 5.0), steel,
			Vector3.ZERO, node)
	# Coberta.
	_b.add_mesh_box(Vector3(13.4, 0.36, 13.4), Vector3(29.0, 5.0, 5.0), roof,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.36, 0.5, 13.0), Vector3(22.7, 4.85, 5.0),
		stone_dark, Vector3.ZERO, node)
	# Rètol físic CASA DE CAMBIO mirant a l'oest (cap a la plaça).
	_b.add_sign("CASA DE CAMBIO", Vector3(22.69, 4.18, 5.0), -90.0, 28,
		Color(0.94, 0.86, 0.64), node)
	# Interior: caixa forta, prestatgeries i caixes.
	_b.add_mesh_box(Vector3(0.24, 2.5, 2.8), Vector3(34.88, 1.85, 5.0), steel,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.1, 1.4, 1.4), Vector3(34.72, 2.0, 5.0), stone_dark,
		Vector3.ZERO, node)
	_b.add_mesh_cylinder(0.3, 0.09, Vector3(34.64, 2.0, 5.0), gold,
		Vector3(0.0, 0.0, PI * 0.5), node)
	_b.add_mesh_box(Vector3(0.5, 2.2, 2.0), Vector3(34.45, 1.1, 8.8), wood,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(1.4, 1.0, 1.2), Vector3(32.6, 0.5, 2.2), wood,
		Vector3.ZERO, node)
	_b.raso("barrel", Vector3(32.8, 0.0, 9.2), 0.0, 1.0, false, "BarrilBarons", node)
	# Llum interior càlida i estable.
	_b.add_mesh_box(Vector3(0.34, 0.12, 0.34), Vector3(27.0, 4.76, 5.0),
		_b.mat("lamp"), Vector3.ZERO, node)
	var light := OmniLight3D.new()
	light.name = "LlumCasaCambio"
	light.position = Vector3(27.0, 4.2, 5.0)
	light.light_color = Color(1.0, 0.72, 0.4)
	light.light_energy = 2.0
	light.omni_range = 10.0
	light.shadow_enabled = false
	node.add_child(light)


# ============================================================================
#  La torre de la Salma (ningú no l'hi ha enviada)
# ============================================================================

func _build_torre_salma(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TorreDeLaSalma"
	root.add_child(node)
	var concrete: Material = _b.mat("concrete_cold")
	var pale: Material = _b.mat("concrete_pale")
	var steel: Material = _b.mat("steel_cold")
	var rust: Material = _b.mat("rust")
	var dark: Material = _b.mat("charcoal")
	# Cos de la torre (fins a 14 m) i estructura oberta fins a 22 m.
	_b.add_mesh_box(Vector3(10.0, 14.0, 10.0), Vector3(30.0, 7.0, -28.0), concrete,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(11.2, 20.0, 11.2), Vector3(30.0, 10.0, -28.0),
		0.0, "ColisioSalma")
	_b.add_mesh_box(Vector3(11.0, 0.32, 11.0), Vector3(30.0, 14.1, -28.0), pale,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(10.8, 0.3, 10.8), Vector3(30.0, 17.8, -28.0), pale,
		Vector3.ZERO, node)
	for sx: float in [-5.1, 5.1]:
		for sz: float in [-5.1, 5.1]:
			_b.add_mesh_box(Vector3(0.55, 8.2, 0.55),
				Vector3(30.0 + sx, 18.2, -28.0 + sz), concrete, Vector3.ZERO, node)
	# Bigues de coronació oberta i xapes.
	for sx: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.4, 0.5, 10.8), Vector3(30.0 + sx * 5.1, 22.15, -28.0),
			pale, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.12, 3.2, 4.2),
			Vector3(30.0 + sx * 5.25, 19.4, -30.4), _b.mat("corrugated"),
			Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(9.6, 2.2, 0.16), Vector3(30.0, 16.2, -22.92),
		_b.mat("corrugated"), Vector3.ZERO, node)
	# Antena i platós.
	_b.add_mesh_cylinder(0.14, 14.2, Vector3(30.0, 25.0, -28.0), steel,
		Vector3.ZERO, node)
	for i in range(4):
		var ay := 23.2 + float(i) * 2.0
		_b.add_mesh_box(Vector3(2.2 - float(i) * 0.35, 0.1, 0.1),
			Vector3(30.0, ay, -28.0), steel, Vector3.ZERO, node)
	for side: float in [-1.0, 1.0]:
		var dish := MeshInstance3D.new()
		dish.mesh = MeshFactory.torus(0.65, 0.95, 24, 8)
		dish.material_override = steel
		dish.position = Vector3(30.0 + side * 1.25, 24.0, -28.0)
		dish.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		node.add_child(dish)
	# Balisa vermella de l'antena (sempre encesa).
	_b.add_mesh_box(Vector3(0.28, 0.28, 0.28), Vector3(30.0, 32.2, -28.0),
		_b.mat("red_lamp"), Vector3.ZERO, node)
	var beacon := OmniLight3D.new()
	beacon.name = "BalisaSalma"
	beacon.position = Vector3(30.0, 32.2, -28.0)
	beacon.light_color = Color(1.0, 0.2, 0.12)
	beacon.light_energy = 3.0
	beacon.omni_range = 15.0
	beacon.shadow_enabled = false
	node.add_child(beacon)
	# Rètol del taller, pintat a mà: ningú de seriós no hi tindria una placa.
	_b.add_sign("TALLER", Vector3(30.0, 5.9, TORRE_FRONT_Z + 0.12),
		0.0, 24, Color(0.8, 0.9, 1.0), node)
	# Porta metàl·lica tancada i panell de control.
	_b.add_mesh_box(Vector3(2.4, 3.2, 0.14), Vector3(30.0, 1.6, TORRE_FRONT_Z + 0.08),
		dark, Vector3.ZERO, node)
	for sx: float in [-1.35, 1.35]:
		_b.add_mesh_box(Vector3(0.22, 3.5, 0.22),
			Vector3(30.0 + sx, 1.75, TORRE_FRONT_Z + 0.16), steel, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(2.9, 0.24, 0.24), Vector3(30.0, 3.55, TORRE_FRONT_Z + 0.16),
		steel, Vector3.ZERO, node)
	# Generador i taula amb ràdio fora de la torre.
	_b.brutalist("generator", Vector3(24.8, 0.0, -20.2), 20.0, 1.0, true,
		"GeneradorSalma", node)
	_b.add_mesh_box(Vector3(2.0, 0.12, 1.0), Vector3(TORRE_RADIO_POS.x, 0.88,
		TORRE_RADIO_POS.z), steel, Vector3.ZERO, node)
	for sx: float in [-0.85, 0.85]:
		_b.add_mesh_box(Vector3(0.1, 0.86, 0.1),
			Vector3(TORRE_RADIO_POS.x + sx, 0.43, TORRE_RADIO_POS.z), steel,
			Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(2.0, 0.98, 1.0),
		Vector3(TORRE_RADIO_POS.x, 0.49, TORRE_RADIO_POS.z), 0.0, "ColisioTaulaSalma")
	_b.brutalist("radio", TORRE_RADIO_POS, 0.0, 1.0, false, "RadioSalma", node)
	# Llums de treball fredes.
	for spec in [[30.0, 4.6, -20.8, 2.3], [25.5, 3.2, -31.5, 1.4]]:
		var light := OmniLight3D.new()
		light.name = "LlumSalma"
		light.position = Vector3(float(spec[0]), float(spec[1]), float(spec[2]))
		light.light_color = Color(0.68, 0.84, 1.0)
		light.light_energy = float(spec[3])
		light.omni_range = 11.0
		light.shadow_enabled = false
		node.add_child(light)
		_b.night_lights.append({"light": light, "energy": float(spec[3]), "range": 11.0})
	# Cables i ferros penjant de la base.
	for i in range(3):
		_b.add_mesh_cylinder(0.03, 3.4, Vector3(24.9, 8.0,
			-28.0 + float(i) * 1.3), rust, Vector3(0.05 * float(i), 0.0, 0.03), node)


# ============================================================================
#  Mobiliari urbà, runa i ocupació
# ============================================================================

func _build_street_props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariEnsanche"
	root.add_child(node)
	# Fanals freds de sodi.
	_b.street_lamp(Vector3(20.2, 0.0, 11.6), 180.0, 2.0, 11.5, node)
	_b.street_lamp(Vector3(17.8, 0.0, -13.0), 0.0, 2.0, 11.5, node)
	_b.street_lamp(Vector3(4.4, 0.0, 25.0), 180.0, 1.9, 11.0, node)
	_b.street_lamp(Vector3(-4.4, 0.0, 25.0), 0.0, 1.9, 11.0, node)
	# Vehicles abandonats i tanques fora dels eixos de pas.
	for spec in [["car_wreck", -31.0, -6.0, 8.0], ["car_wreck", 21.6, -13.0, -32.0],
			["car_wreck", -8.0, 21.6, 75.0]]:
		_b.raso(String(spec[0]), Vector3(float(spec[1]), 0.0, float(spec[2])),
			float(spec[3]), 0.96, true, "CotxeEnsanche", node)
	_b.raso("bus_stop", Vector3(-24.5, 0.0, 6.8), 90.0, 1.0, true, "MarquesinaBus", node)
	_b.raso("bench", Vector3(-20.0, 0.0, 6.4), 90.0, 1.0, true, "BancEnsancheA", node)
	_b.raso("bench", Vector3(15.4, 0.0, -1.6), 0.0, 1.0, true, "BancEnsancheB", node)
	_b.raso("trash_bin", Vector3(-20.8, 0.0, -1.8), 0.0, 1.0, false, "PapereraEnsancheA", node)
	_b.raso("trash_bag", Vector3(-21.4, 0.0, 1.2), 25.0, 1.0, false, "BossesEnsancheA", node)
	_b.raso("trash_bin", Vector3(18.4, 0.0, 2.2), 0.0, 1.0, false, "PapereraEnsancheB", node)
	_b.raso("trash_bag", Vector3(26.4, 0.0, -11.3), -20.0, 1.0, false, "BossesEnsancheB", node)
	_b.platja("scav_tent", Vector3(-16.0, 0.0, 18.4), 20.0, 1.0, true, "TendaEnsancheA", node)
	_b.platja("scav_tent", Vector3(21.5, 0.0, 16.2), -15.0, 1.0, true, "TendaEnsancheB", node)
	_b.camp("scrap_barrier", Vector3(17.6, 0.0, 7.2), 80.0, 1.05, true, "BarreraEnsancheA", node)
	_b.camp("scrap_barrier", Vector3(-17.8, 0.0, -3.4), 15.0, 1.05, true, "BarreraEnsancheB", node)
	_b.raso("rubble", Vector3(-10.0, 0.0, 15.8), 35.0, 0.9, false, "RunaEnsancheA", node)
	_b.raso("rubble", Vector3(13.4, 0.0, 10.6), -20.0, 0.9, false, "RunaEnsancheB", node)
	_b.raso("crate", Vector3(19.2, 0.0, 10.6), 22.0, 0.95, true, "CaixaEnsancheA", node)
	_b.raso("barrel", Vector3(20.1, 0.0, 10.1), 0.0, 1.0, true, "BarrilEnsancheA", node)
