extends RefCounted
## **Portal del Casco Viejo** (accés sud des d'El Arrabal): mur de pedra amb
## arc i rètol `CASCO VIEJO`, sortida automàtica cap a El Arrabal i el carreró
## tallat cap a l'Ensanche (Fase 3) a l'oest.

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const PLANTS := preload("res://scripts/caos_plants.gd")

const ARCH_Z := 40.2
const ARCH_HALF_SPAN := 4.6
const WALL_HALF_X := 44.0
const WALL_HEIGHT := 4.2
const WALL_DEPTH := 1.0
## Es torna a El Arrabal per la riba sud, passat el pont (`caos_river.gd`).
const TRIGGER_Z := 90.9
const TRIGGER_SIZE := Vector3(13.6, 4.0, 1.6)
const TRIGGER_TITLE := "EL ARRABAL"
const TRIGGER_ARRIVAL := &"caos_arrabal_from_casco"
const ENSANCHE_Z := -3.0
## Davant del portal sud, just per davant de les cases de la Calle Mayor.
const GATE_FRONT := 41.35
const GATE_DEPTH := 1.10
const GATE_HALF := 5.3
## Obertura: amplada, alçada i fletxa de l'arc.
const GATE_OPENING := Vector3(7.8, 5.6, 2.5)
const BUTTRESS_EVERY := 6.4
## Merlets: cada quants metres i alçada.
const MERLON := Vector2(1.28, 0.72)
## Buguenvíl·lees que pengen de la muralla: [x, llargada, caiguda].
const BOUGAINVILLEA := [[-13.5, 4.2, 2.4], [-31.0, 5.5, 2.8], [10.6, 3.4, 2.0], [24.5, 6.0, 2.7]]
const STONE_COLOR := Color(0.70, 0.61, 0.46)
const STONE_DARK := Color(0.54, 0.47, 0.36)
const PALE := Color(0.78, 0.71, 0.57)

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1266


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PortalDelCasco"
	parent.add_child(root)
	_build_gate(root)
	_build_ensanche_blockade(root)
	_build_exit_trigger(root)


func _build_gate(root: Node3D) -> void:
	var mesh = MESH.new(root, "Muralla", MATERIALS.pieces())
	var f := STONE.frame(Vector3(0.0, 0.0, GATE_FRONT), Vector3.BACK)
	arch(mesh, f, GATE_HALF, GATE_OPENING, 7.1, GATE_DEPTH)
	for side: float in [-1.0, 1.0]:
		_b.add_collision_box(root, Vector3(1.4, 6.0, 1.65),
			Vector3(side * ARCH_HALF_SPAN, 3.0, GATE_FRONT - 0.8), 0.0, "ColisioPilarPortal")
	_b.add_sign("CASCO VIEJO", Vector3(0.0, 6.50, GATE_FRONT + 0.09), 0.0, 42,
		Color(0.93, 0.85, 0.66), root)
	# Muralla de carreu amb merlets, fins als límits del districte.
	for side: float in [-1.0, 1.0]:
		_rampart(mesh, side)
		var width := WALL_HALF_X - GATE_HALF
		_b.add_collision_box(root, Vector3(width, WALL_HEIGHT + 0.2, WALL_DEPTH + 0.2),
			Vector3(side * (GATE_HALF + width * 0.5), (WALL_HEIGHT + 0.2) * 0.5, ARCH_Z + 0.55), 0.0, "ColisioMurCasco")
	mesh.commit()
	# Llum càlid sota l'arc.
	var lamp := OmniLight3D.new()
	lamp.name = "LlumPortalCasco"
	lamp.position = Vector3(0.0, 4.9, ARCH_Z + 1.4)
	lamp.light_color = Color(1.0, 0.72, 0.42)
	lamp.light_energy = 2.1
	lamp.omni_range = 14.0
	lamp.shadow_enabled = false
	root.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.1, "range": 14.0})


## Portal de carreu amb un arc de debò, cornisa i gerros. `f` és el pla del davant.
static func arch(mesh, f: Transform3D, half: float, opening: Vector3, top: float, depth: float) -> void:
	var hole := STONE.opening(0.0, opening.x, -0.05, opening.y + 0.05, opening.z, 18)
	STONE.pierced_wall(mesh, f, -half, half, -0.05, top, hole, &"carreu", STONE_COLOR, depth, STONE_COLOR.darkened(0.18), 0.6)
	var back := STONE.frame(f * Vector3(0.0, 0.0, -depth), -f.basis.z)
	STONE.pierced_wall(mesh, back, -half, half, -0.05, top, hole, &"carreu", STONE_COLOR, 0.02, STONE_COLOR.darkened(0.18), 0.6)
	for s: float in [-1.0, 1.0]:
		var end := STONE.frame(f * Vector3(s * half, 0.0, -depth * 0.5), f.basis.x * s)
		STONE.wall(mesh, end, -depth * 0.5, depth * 0.5, -0.05, top, &"carreu", STONE_COLOR, 0.6)
		STONE.box(mesh, &"obra", f, Vector3(s * (half + opening.x * 0.5) * 0.5, 0.35, -depth * 0.5), Vector3(half - opening.x * 0.5 + 0.02, 0.84, depth + 0.22), STONE_DARK)
		STONE.box(mesh, &"obra", f, Vector3(s * (half + opening.x * 0.5) * 0.5, opening.y - opening.z, -depth * 0.5), Vector3(half - opening.x * 0.5 + 0.04, 0.24, depth + 0.18), PALE)
		STONE.lathe(mesh, &"obra", f * Vector3(s * (half - 0.45), top + 0.52, -depth * 0.5), [[0.32, 0.0], [0.32, 0.18], [0.13, 0.32], [0.33, 0.72], [0.33, 0.86], [0.10, 1.15], [0.004, 1.35]], PALE, 12)
	for face: Transform3D in [f, back]:
		STONE.trail(mesh, &"obra", face, hole, 0.42, -0.002, 0.12, PALE)
		STONE.box(mesh, &"obra", face, Vector3(0.0, opening.y + 0.10, 0.04), Vector3(0.52, 0.64, 0.28), PALE)
		STONE.sweep(mesh, &"obra", face, STONE.straight(-half - 0.1, half + 0.1), top - 0.02, STONE.cornice(0.55, 0.34), PALE)
	STONE.box(mesh, &"obra", f, Vector3(0.0, top + 0.46, -depth * 0.5), Vector3(half * 2.0, 0.10, depth), STONE_DARK)


func _rampart(mesh, side: float) -> void:
	var length := WALL_HALF_X - GATE_HALF
	var f := STONE.frame(Vector3(side * (GATE_HALF + length * 0.5), 0.0, ARCH_Z + 0.55 + WALL_DEPTH * 0.5), Vector3.BACK)
	var half := length * 0.5
	STONE.wall(mesh, f, -half, half, -0.05, WALL_HEIGHT, &"carreu", STONE_COLOR.darkened(0.08), 0.7)
	STONE.wall(mesh, STONE.frame(f * Vector3(0.0, 0.0, -WALL_DEPTH), Vector3.FORWARD), -half, half, -0.05, WALL_HEIGHT, &"carreu", STONE_COLOR.darkened(0.08), 0.7)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-half, half), -0.05, STONE.band(0.85, 0.16), STONE_DARK)
	STONE.box(mesh, &"obra", f, Vector3(0.0, WALL_HEIGHT + 0.08, -WALL_DEPTH * 0.5), Vector3(length - 0.04, 0.20, WALL_DEPTH + 0.24), PALE.darkened(0.08))
	for i in int(length / BUTTRESS_EVERY) + 1:
		STONE.box(mesh, &"obra", f, Vector3(-half + 1.2 + BUTTRESS_EVERY * i, WALL_HEIGHT * 0.5, 0.12), Vector3(0.95, WALL_HEIGHT + 0.06, 0.40), STONE_DARK.lightened(0.06))
	for i in int(length / MERLON.x):
		if _rng.randf() < 0.22:
			continue
		var h := MERLON.y * (1.0 if _rng.randf() < 0.8 else 0.5)
		STONE.box(mesh, &"obra", f, Vector3(-half + MERLON.x * (i + 0.5), WALL_HEIGHT + 0.16 + h * 0.5, -0.24), Vector3(0.68, h + 0.04, 0.44), STONE_COLOR)
	for spot: Array in BOUGAINVILLEA:
		if signf(spot[0]) == side:
			PLANTS.bougainvillea(mesh, Vector3(spot[0], WALL_HEIGHT + 0.2, f.origin.z + 0.08), Vector3(spot[0] + spot[1], WALL_HEIGHT + 0.2, f.origin.z + 0.08), Vector3.BACK, spot[2], _rng)


func _build_ensanche_blockade(root: Node3D) -> void:
	# Portal obert de ponent cap a l'Ensanche (Fase 3): arc de pedra i trigger
	# de sortida. El node conserva el nom històric `PasoAlEnsanche`.
	var node := Node3D.new()
	node.name = "PasoAlEnsanche"
	root.add_child(node)
	var portal_x := -42.3
	var mesh = MESH.new(node, "PortalEnsanche", MATERIALS.pieces())
	arch(mesh, STONE.frame(Vector3(portal_x + 0.55, 0.0, ENSANCHE_Z), Vector3.RIGHT), 5.25, Vector3(8.2, 5.1, 2.4), 6.5, 1.1)
	mesh.commit()
	for sz: float in [-7.7, 1.7]:
		_b.add_collision_box(node, Vector3(1.2, 5.5, 1.2),
			Vector3(portal_x, 2.75, sz), 0.0, "ColisioPilarEnsanche")
	_b.add_sign("ENSANCHE", Vector3(portal_x + 0.64, 5.92, ENSANCHE_Z), 90.0, 30,
		Color(0.9, 0.86, 0.72), node)
	for sz: float in [-3.9, -2.1]:
		var lamp := OmniLight3D.new()
		lamp.name = "LlumPortalEnsanche"
		lamp.position = Vector3(portal_x + 0.8, 4.5, sz)
		lamp.light_color = Color(1.0, 0.72, 0.42)
		lamp.light_energy = 1.9
		lamp.omni_range = 10.5
		lamp.shadow_enabled = false
		node.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 1.9, "range": 10.5})
	# Runa enfora del pas.
	_b.raso("rubble", Vector3(-39.4, 0.0, -10.4), 20.0, 0.85, false, "RunaEnsancheA", node)
	_b.raso("rubble", Vector3(-39.4, 0.0, 4.4), -15.0, 0.85, false, "RunaEnsancheB", node)
	# Trigger de sortida cap a El Ensanche.
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaEnsanche"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_ensanche")
	trigger.transition_title = "EL ENSANCHE"
	trigger.arrival_id = &"caos_ensanche_from_casco"
	trigger.size = Vector3(1.4, 4.0, 8.0)
	trigger.position = Vector3(-43.0, 2.0, -3.0)
	node.add_child(trigger)


func _build_exit_trigger(root: Node3D) -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElArrabal"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_arrabal")
	trigger.transition_title = TRIGGER_TITLE
	trigger.arrival_id = TRIGGER_ARRIVAL
	trigger.size = TRIGGER_SIZE
	trigger.position = Vector3(0.0, TRIGGER_SIZE.y * 0.5, TRIGGER_Z)
	root.add_child(trigger)
