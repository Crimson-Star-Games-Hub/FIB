extends RefCounted
## **Edificis d'El Arrabal**: el Cobertizo (taller i banc de fabricació), la
## Posada del nord-est, les Barracas del Barranco a llevant i el pas al Casco
## Viejo. Els blocs que tanquen el barri i l'skyline són a `caos_arrabal_blocks.gd`.
##
## El Cobertizo i la Posada són baixos del kit de façanes (`plinth()`), sota el
## seu bloc. Les tendes surten dels kits del Camp i de la Platja. Totes les peces tenen col·lisió explícita per AABB
## perquè el jugador no pugui travessar-les.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const RASO_MATS := preload("res://scripts/raso_material_library.gd")
const DETAIL := preload("res://scripts/caos_facade_detail.gd")
const LOOKS := preload("res://scripts/caos_arrabal_looks.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const YARD := preload("res://scripts/caos_arrabal_yard.gd")
const CRAFTING_BENCH_SCRIPT := preload("res://scripts/crafting_bench.gd")
const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const COBERTIZO_POS := Vector3(-38.0, 0.0, 4.5)
const POSADA_POS := Vector3(16.0, 0.0, -21.5)
const POSADA_COUNTER_POS := Vector3(16.0, 0.0, -14.65)
const POSADA_NPC_POS := Vector3(16.0, 0.0, -15.72)
## Volums dels dos locals, arrambats sota els blocs.
const COBERTIZO_BOX := AABB(Vector3(-44.4, 0.0, -1.4), Vector3(11.6, 5.55, 11.8))
const POSADA_BOX := AABB(Vector3(10.0, 0.0, -34.4), Vector3(12.0, 5.45, 17.35))
const BENCH_POS := Vector3(-31.3, 0.0, 4.5)
const HUT_A_POS := Vector3(38.5, 0.0, 10.5)
const HUT_B_POS := Vector3(29.5, 0.0, 20.5)
const SOUTH_WALL_Z := 43.4

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = DETAIL.new(builder, LOOKS.LOOKS)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EdificisArrabal"
	parent.add_child(root)
	_build_cobertizo(root)
	_build_posada(root)
	_build_barracas(root)
	_build_casco_portal(root)
	_build_street_props(root)


# ============================================================================
#  Cobertizo (taller) i banc de fabricació
# ============================================================================

func _build_cobertizo(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "Cobertizo"
	root.add_child(node)
	_kit.plinth(node, "CobertizoModel", COBERTIZO_BOX, "e")
	_b.add_sign("COBERTIZO", Vector3(COBERTIZO_BOX.end.x + 0.08, 3.62, COBERTIZO_POS.z),
		90.0, 32, Color(0.94, 0.86, 0.68), node)
	# Banc de fabricació funcional davant la façana.
	var bench = CRAFTING_BENCH_SCRIPT.new()
	bench.name = "BancFabricacio"
	bench.position = BENCH_POS
	bench.rotation.y = PI * 0.5
	node.add_child(bench)
	# Coberta de lona sobre el banc, lligada a la paret.
	var canvas := RASO_MATS.get_material("MAT_CanvasTarp")
	if canvas != null:
		_b.add_mesh_box(Vector3(1.9, 0.06, 3.0), Vector3(BENCH_POS.x + 0.15, 2.85, BENCH_POS.z),
			canvas, Vector3(0.0, 0.0, deg_to_rad(-6.0)), node)
	# Els pals arriben a terra: els del davant són més curts, com la lona.
	for sz: float in [-1.35, 1.35]:
		_b.add_mesh_box(Vector3(0.08, 2.76, 0.08),
			Vector3(BENCH_POS.x + 1.05, 1.38, BENCH_POS.z + sz), _b.mat("steel"),
			Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.08, 2.9, 0.08),
			Vector3(BENCH_POS.x - 0.7, 1.45, BENCH_POS.z + sz), _b.mat("steel"),
			Vector3.ZERO, node)
	# Contenidor i estris del taller, fora del pas i del banc.
	_b.raso("container", Vector3(-39.4, 0.0, 14.2), 0.0, 1.0, true, "ContenidorCobertizo", node)
	_b.raso("crate", Vector3(-31.4, 0.0, 11.6), 18.0, 0.95, true, "CaixaCobertizo", node)
	_b.raso("crate", Vector3(-30.2, 0.0, 12.1), -22.0, 0.85, true, "CaixaCobertizo2", node)
	_b.raso("barrel", Vector3(-32.4, 0.0, -2.8), 0.0, 1.0, true, "BarrilCobertizo", node)
	_b.raso("barrel", Vector3(-33.4, 0.0, -3.0), 40.0, 1.0, true, "BarrilCobertizo2", node)
	_b.raso("dumpster", Vector3(-29.8, 0.0, 17.2), 90.0, 1.0, true, "ContenidorsCobertizo", node)


# ============================================================================
#  Posada del nord-est
# ============================================================================

func _build_posada(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "Posada"
	root.add_child(node)
	_kit.plinth(node, "PosadaModel", POSADA_BOX, "swe")
	_b.add_sign("POSADA", Vector3(POSADA_POS.x, 3.75, POSADA_BOX.end.z + 0.08),
		0.0, 36, Color(0.94, 0.84, 0.62), node)
	# Taulell exterior reutilitzat del motel.
	_b.raso("motel_desk", POSADA_COUNTER_POS, 0.0, 1.0, true, "TaulellPosada", node)
	# Toldilla de xapa sobre el taulell, clavada a la façana.
	var mesh = DETAIL.MESH.new(node, "ToldillaPosada", DETAIL.MATERIALS.pieces())
	var rng := RandomNumberGenerator.new()
	rng.seed = 1973
	var low := Vector3(POSADA_POS.x - 3.75, 3.06, POSADA_POS.z + 8.35)
	var run := Vector3(0.0, 0.34, -3.85)
	SCRAP.patchwork(mesh, low, Vector3.RIGHT * 7.5, run, rng)
	for x: float in [0.2, 1.97, 3.75, 5.53, 7.3]:
		mesh.rod(&"obra", low + Vector3(x, -0.06, 0.0), low + run + Vector3(x, -0.06, 0.0), 0.045, SCRAP.WOOD, 4)
	mesh.rod(&"obra", low + Vector3(0.0, -0.13, -0.35), low + Vector3(7.5, -0.13, -0.35), 0.055, SCRAP.WOOD, 4)
	SCRAP.bulbs(mesh, low + Vector3(0.1, -0.16, -0.2), low + Vector3(7.4, -0.16, -0.2), 0.12, 1.1)
	mesh.commit()
	for sx: float in [-3.55, 3.55]:
		var px := POSADA_POS.x + sx
		var pz := POSADA_POS.z + 8.0
		_b.add_mesh_box(Vector3(0.14, 3.0, 0.14), Vector3(px, 1.5, pz),
			_b.mat("wood_dark"), Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.2, 3.0, 0.2), Vector3(px, 1.5, pz), 0.0,
			"ColisioPostToldilla")
	# Bancs i barrils a la vora, fora del pas central.
	_b.raso("bench", Vector3(10.6, 0.0, -13.1), -90.0, 1.0, true, "BancPosadaOest", node)
	_b.raso("bench", Vector3(21.4, 0.0, -13.1), 90.0, 1.0, true, "BancPosadaEst", node)
	_b.raso("barrel", Vector3(24.3, 0.0, -19.6), 0.0, 1.0, true, "BarrilPosada", node)
	_b.raso("crate", Vector3(8.6, 0.0, -20.8), 12.0, 0.95, true, "CaixaPosada", node)
	# Porta lateral posterior (visual): una planxa de fusta al costat est.
	_b.raso("barrel", Vector3(8.4, 0.0, -17.5), 30.0, 1.0, true, "BarrilPosada2", node)


# ============================================================================
#  Barracas del Barranco
# ============================================================================

func _build_barracas(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "BarracasDelBarranco"
	root.add_child(node)
	# Tendes de retalls: reutilitzen els kits del Camp i de la Platja.
	_b.platja("scav_tent", Vector3(23.0, 0.0, 1.5), 20.0, 1.05, true, "TendaArrabalA", node)
	_b.platja("scav_tent", Vector3(21.5, 0.0, 11.5), 110.0, 1.05, true, "TendaArrabalB", node)
	_b.platja("scav_tent", Vector3(32.0, 0.0, -8.0), 255.0, 1.05, true, "TendaArrabalC", node)
	# Tenda del camp amb col·lisió explícita.
	_b.camp("tent", Vector3(31.8, 0.0, 4.0), -50.0, 1.0, false, "TendaArrabalD", node)
	_b.add_collision_box(node, Vector3(4.2, 1.9, 3.2), Vector3(31.8, 0.95, 4.0),
		deg_to_rad(-50.0), "ColisioTendaD")
	_b.camp("tent", Vector3(23.2, 0.0, 19.0), 200.0, 1.0, false, "TendaArrabalE", node)
	_b.add_collision_box(node, Vector3(4.2, 1.9, 3.2), Vector3(23.2, 0.95, 19.0),
		deg_to_rad(200.0), "ColisioTendaE")
	_build_shack(node, "BarracaXapaA", HUT_A_POS, Vector3(4.0, 2.5, 3.2), 0.0,
		Vector3(0.06, 1.9, 0.9), true)
	_build_shack(node, "BarracaXapaB", HUT_B_POS, Vector3(3.6, 2.3, 2.8), 0.0,
		Vector3(0.9, 1.85, 0.06), false)
	# Ferralla, caixes i un cotxe sinistrat entre les barraques.
	_b.raso("car_wreck", Vector3(37.5, 0.0, 17.0), -22.0, 1.0, true, "CotxeBarracas", node)
	_b.raso("dumpster", Vector3(26.8, 0.0, 8.6), 0.0, 1.0, true, "ContenidorBarracas", node)
	_b.raso("rubble", Vector3(41.8, 0.0, 5.2), 20.0, 0.9, false, "RunaBarracas", node)
	_b.raso("rubble", Vector3(17.2, 0.0, 21.2), -30.0, 0.9, false, "RunaBarracas2", node)
	_b.raso("crate", Vector3(25.8, 0.0, -3.6), 22.0, 0.9, true, "CaixaBarracas", node)
	_b.raso("crate", Vector3(26.8, 0.0, -4.4), -14.0, 0.9, true, "CaixaBarracas2", node)
	_b.raso("barrel", Vector3(18.4, 0.0, 6.2), 0.0, 1.0, true, "BarrilBarracas", node)
	_b.raso("barrel", Vector3(35.8, 0.0, 9.2), 45.0, 1.0, true, "BarrilBarracas2", node)
	_b.camp("scrap_barrier", Vector3(18.0, 0.0, 16.8), 90.0, 1.0, true, "BarreraBarracas", node)


func _build_shack(parent: Node3D, node_name: String, pos: Vector3, size: Vector3,
		yaw_deg: float, door_size: Vector3, door_from_south: bool) -> void:
	var shack := Node3D.new()
	shack.name = node_name
	shack.position = pos
	shack.rotation_degrees.y = yaw_deg
	parent.add_child(shack)
	var body_mat: Material = _b.mat("corrugated")
	_b.add_mesh_box(size, Vector3(0.0, size.y * 0.5, 0.0), body_mat, Vector3.ZERO, shack)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(node_name)
	YARD.clad_shack(shack, size, rng)
	# Porta de fusta en una cara (nord o sud), per fora de les planxes.
	var door_mat: Material = _b.mat("wood_dark")
	var door_off := size.z * 0.5 + 0.11
	if door_from_south:
		_b.add_mesh_box(door_size, Vector3(0.0, door_size.y * 0.5, -door_off),
			door_mat, Vector3.ZERO, shack)
	else:
		_b.add_mesh_box(door_size, Vector3(0.0, door_size.y * 0.5, door_off),
			door_mat, Vector3.ZERO, shack)
	_b.add_collision_box(parent, size + Vector3(0.2, 0.2, 0.2),
		pos + Vector3(0.0, (size.y + 0.2) * 0.5, 0.0), deg_to_rad(yaw_deg),
		"Colisio" + node_name)


# ============================================================================
#  Portal del Casco Viejo (nord, obert a la Fase 2)
# ============================================================================

func _build_casco_portal(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PortalAlCascoViejo"
	root.add_child(node)
	var portal_z := -35.6
	var board: Material = _b.mat("board")
	var concrete: Material = _b.mat("concrete_raw")
	var wood: Material = _b.mat("wood_dark")
	# Murs laterals que tanquen el pas de vianants excepte l'arc central.
	for spec in [[-12.6, -3.92], [3.92, 12.2]]:
		var x0 := float(spec[0])
		var x1 := float(spec[1])
		var width := x1 - x0
		var cx := (x0 + x1) * 0.5
		_b.add_mesh_box(Vector3(width, 3.2, 0.8), Vector3(cx, 1.6, portal_z), board,
			Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(width, 3.2, 0.85), Vector3(cx, 1.6, portal_z),
			0.0, "ColisioMurCasco")
	# Tanca de xapa darrere la posada, unint el mur amb la casa del nord-est.
	_b.add_mesh_box(Vector3(9.9, 2.8, 0.3), Vector3(17.45, 1.41, portal_z),
		_b.mat("corrugated"), Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(10.0, 2.9, 0.4), Vector3(17.45, 1.45, portal_z),
		0.0, "ColisioTancaPosada")
	for fx: float in [13.0, 16.0, 19.0, 22.0]:
		_b.add_mesh_box(Vector3(0.16, 3.0, 0.16), Vector3(fx, 1.5, portal_z + 0.35),
			wood, Vector3.ZERO, node)
	# Pòrtic del Casco: dos pilars, biga i rètol.
	for side: float in [-1.0, 1.0]:
		var px := side * 3.5
		_b.add_mesh_box(Vector3(0.78, 4.6, 0.88), Vector3(px, 2.3, portal_z),
			concrete, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.9, 4.6, 0.95), Vector3(px, 2.3, portal_z),
			0.0, "ColisioPilarCasco")
	_b.add_mesh_box(Vector3(8.0, 0.85, 0.95), Vector3(0.0, 4.85, portal_z),
		board, Vector3.ZERO, node)
	_b.add_sign("CASCO VIEJO", Vector3(0.0, 4.88, portal_z + 0.55), 0.0, 32,
		Color(0.92, 0.84, 0.64), node)
	var lamp := OmniLight3D.new()
	lamp.name = "LlumPortalCasco"
	lamp.position = Vector3(0.0, 4.25, portal_z + 0.7)
	lamp.light_color = Color(1.0, 0.72, 0.42)
	lamp.light_energy = 2.0
	lamp.omni_range = 10.5
	lamp.shadow_enabled = false
	node.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.0, "range": 10.5})
	# Sortida automàtica cap al Casco Viejo.
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaCascoViejo"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_casco")
	trigger.transition_title = "CASCO VIEJO"
	trigger.arrival_id = &"caos_casco_from_arrabal"
	trigger.size = Vector3(5.9, 4.0, 2.0)
	trigger.position = Vector3(0.0, 2.0, -37.2)
	node.add_child(trigger)
	# Runa a banda i banda de l'arc, enfora del pas i dels murs.
	_b.raso("rubble", Vector3(-10.4, 0.0, -31.4), 15.0, 0.85, false, "RunaPortalCascoA", node)
	_b.raso("rubble", Vector3(7.9, 0.0, -32.4), -20.0, 0.85, false, "RunaPortalCascoB", node)


# ============================================================================
#  Mobiliari urbà, fanals i brossa
# ============================================================================

func _build_street_props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariArrabal"
	root.add_child(node)
	# Fanals de sodi al llarg del carrer d'accés i de la plaça.
	_b.column_lamp(Vector3(8.2, 0.0, 31.0), 180.0, 2.3, 12.0, node)
	_b.column_lamp(Vector3(-8.4, 0.0, 22.6), 0.0, 2.2, 12.0, node)
	_b.column_lamp(Vector3(8.6, 0.0, -10.6), 180.0, 2.1, 11.0, node)
	_b.column_lamp(Vector3(20.0, 0.0, -11.0), 0.0, 2.0, 11.0, node)
	_b.column_lamp(Vector3(15.4, 0.0, 9.0), 0.0, 2.0, 11.0, node)
	_b.column_lamp(Vector3(-27.8, 0.0, 17.6), 0.0, 1.9, 10.5, node)
	# Pals elèctrics i cablejat aeri de la ciutat.
	var poles := 0
	for spec in [[Vector3(10.4, 0.0, 35.0), 0.0], [Vector3(-28.6, 0.0, -4.2), 0.0],
			[Vector3(26.6, 0.0, -6.6), 0.0]]:
		var p: Vector3 = spec[0]
		_b.raso("power_pole", p, float(spec[1]), 1.0, false, "PalElectric%d" % poles, node)
		poles += 1
		_b.add_collision_box(node, Vector3(0.42, 8.0, 0.42), p + Vector3(0.0, 4.0, 0.0),
			0.0, "ColisioPal")
	# Brossa i contenidors saquejables.
	_b.raso("dumpster", Vector3(11.4, 0.0, 23.8), 0.0, 1.0, true, "ContenidorCarrer", node)
	_b.raso("trash_bin", Vector3(10.6, 0.0, 26.2), 0.0, 1.0, false, "PapereraCarrer", node)
	_b.raso("trash_bag", Vector3(11.9, 0.0, 25.1), 25.0, 1.0, false, "BossesCarrer", node)
	_b.raso("trash_bin", Vector3(-8.6, 0.0, 14.4), 0.0, 1.0, false, "PapereraPlaça", node)
	_b.raso("trash_bag", Vector3(-25.9, 0.0, 12.4), -15.0, 1.0, false, "BossesPlaça", node)
	_b.raso("trash_bin", Vector3(22.8, 0.0, -12.4), 0.0, 1.0, false, "PapereraPosada", node)
	_b.raso("trash_bag", Vector3(-3.2, 0.0, 20.6), 40.0, 1.0, false, "BossesAccés", node)
	_b.raso("bench", Vector3(8.6, 0.0, 36.4), -90.0, 1.0, true, "BancControl", node)
	_b.raso("dead_tree", Vector3(-27.0, 0.0, -12.0), 10.0, 0.9, false, "ArbreMortPlaça", node)
	_b.raso("dead_tree", Vector3(12.8, 0.0, 29.6), 65.0, 0.85, false, "ArbreMortCarrer", node)
	# Cotxe abandonat a l'entrada i runa escampada.
	_b.raso("car_wreck", Vector3(5.4, 0.0, 26.6), 78.0, 1.0, true, "CotxeAccés", node)
	_b.raso("rubble", Vector3(-9.2, 0.0, 37.0), 15.0, 0.9, false, "RunaControl", node)
	_b.raso("rubble", Vector3(-31.0, 0.0, -29.6), -15.0, 1.1, false, "RunaOest", node)
