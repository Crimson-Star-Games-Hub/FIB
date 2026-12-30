extends RefCounted
## **Portal del Casco Viejo** (accés sud des d'El Arrabal): mur de pedra amb
## arc i rètol `CASCO VIEJO`, sortida automàtica cap a El Arrabal i el carreró
## tallat cap a l'Ensanche (Fase 3) a l'oest.

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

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
const ENSANCHE_X := -42.6
const ENSANCHE_Z := -3.0

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PortalDelCasco"
	parent.add_child(root)
	_build_gate(root)
	_build_ensanche_blockade(root)
	_build_exit_trigger(root)


func _build_gate(root: Node3D) -> void:
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var brick: Material = _b.mat("brick")
	# Pilars i biga de l'arc.
	for side: float in [-1.0, 1.0]:
		var px := side * ARCH_HALF_SPAN
		_b.add_mesh_box(Vector3(1.25, 5.8, 1.5), Vector3(px, 2.9, ARCH_Z),
			stone, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(1.55, 0.5, 1.8), Vector3(px, 0.27, ARCH_Z),
			stone_dark, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(1.55, 0.45, 1.8), Vector3(px, 5.75, ARCH_Z),
			stone_dark, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(1.4, 6.0, 1.65),
			Vector3(px, 3.0, ARCH_Z), 0.0, "ColisioPilarPortal")
	_b.add_mesh_box(Vector3(ARCH_HALF_SPAN * 2.0 + 1.4, 1.1, 1.7),
		Vector3(0.0, 6.05, ARCH_Z), stone, Vector3.ZERO, root)
	_b.add_sign("CASCO VIEJO", Vector3(0.0, 5.95, ARCH_Z + 0.92), 0.0, 42,
		Color(0.93, 0.85, 0.66), root)
	# Murs de pedra a banda i banda fins als límits del districte.
	var gate_half := ARCH_HALF_SPAN + 0.62
	for side: float in [-1.0, 1.0]:
		var x0 := gate_half
		var x1 := WALL_HALF_X
		var width := x1 - x0
		var cx := (x0 + x1) * 0.5 * side
		_b.add_mesh_box(Vector3(width, WALL_HEIGHT, WALL_DEPTH),
			Vector3(cx, WALL_HEIGHT * 0.5 + 0.02, ARCH_Z + 0.55),
			stone, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(width - 0.1, 0.55, WALL_DEPTH + 0.12),
			Vector3(cx, 0.31, ARCH_Z + 0.55), brick, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(width - 0.1, 0.22, WALL_DEPTH + 0.3),
			Vector3(cx, WALL_HEIGHT + 0.13, ARCH_Z + 0.55), stone_dark, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(width, WALL_HEIGHT + 0.2, WALL_DEPTH + 0.2),
			Vector3(cx, (WALL_HEIGHT + 0.2) * 0.5, ARCH_Z + 0.55), 0.0, "ColisioMurCasco")
		# Mènsules / pilastres adossades.
		var count := maxi(1, int(floor(width / 10.0)))
		for i in range(count + 1):
			var px := (x0 + width * float(i) / float(maxi(1, count))) * side
			_b.add_mesh_box(Vector3(0.7, WALL_HEIGHT + 0.1, 0.85),
				Vector3(px, (WALL_HEIGHT + 0.1) * 0.5, ARCH_Z + 0.42),
				stone_dark, Vector3.ZERO, root)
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


func _build_ensanche_blockade(root: Node3D) -> void:
	# Portal obert de ponent cap a l'Ensanche (Fase 3): arc de pedra i trigger
	# de sortida. El node conserva el nom històric `PasoAlEnsanche`.
	var node := Node3D.new()
	node.name = "PasoAlEnsanche"
	root.add_child(node)
	var portal_x := -42.3
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	for sz: float in [-7.7, 1.7]:
		_b.add_mesh_box(Vector3(1.1, 5.4, 1.1),
			Vector3(portal_x, 2.7, sz), stone, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(1.4, 0.45, 1.4),
			Vector3(portal_x, 0.225, sz), stone_dark, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(1.35, 0.4, 1.35),
			Vector3(portal_x, 5.35, sz), stone_dark, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(1.2, 5.5, 1.2),
			Vector3(portal_x, 2.75, sz), 0.0, "ColisioPilarEnsanche")
	_b.add_mesh_box(Vector3(1.25, 0.9, 11.0),
		Vector3(portal_x, 5.75, -3.0), stone, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(1.45, 0.24, 11.3),
		Vector3(portal_x, 6.3, -3.0), stone_dark, Vector3.ZERO, node)
	_b.add_sign("ENSANCHE", Vector3(portal_x + 0.69, 5.72, -3.0), 90.0, 30,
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
