extends RefCounted
## **Portal de ponent d'El Ensanche** (accés des del Casco Viejo, obert a la
## Fase 3) i pas tallat cap a La Estación (Fase 4) al sud.

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const PORTAL_X := -41.2
const PORTAL_HALF_Z := 5.4
const PORTAL_HEIGHT := 5.6
const TRIGGER_X := -43.1
const TRIGGER_SIZE := Vector3(1.4, 4.0, 8.0)
const TRIGGER_TITLE := "CASCO VIEJO"
const TRIGGER_ARRIVAL := &"caos_casco_from_ensanche"
const ESTACION_Z := 41.0
const ESTACION_HALF_X := 4.4

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PortalDelEnsanche"
	parent.add_child(root)
	_build_west_portal(root)
	_build_estacion_blockade(root)
	_build_exit_trigger(root)


func _build_west_portal(root: Node3D) -> void:
	var stone_dark: Material = _b.mat("limestone_dark")
	var concrete: Material = _b.mat("concrete_cold")
	var steel: Material = _b.mat("steel_cold")
	for side: float in [-1.0, 1.0]:
		var pz := side * PORTAL_HALF_Z
		_b.add_mesh_box(Vector3(1.35, PORTAL_HEIGHT, 1.2),
			Vector3(PORTAL_X, PORTAL_HEIGHT * 0.5, pz), concrete, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(1.7, 0.5, 1.5),
			Vector3(PORTAL_X, 0.25, pz), stone_dark, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(1.65, 0.45, 1.45),
			Vector3(PORTAL_X, PORTAL_HEIGHT + 0.22, pz), stone_dark, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(1.5, PORTAL_HEIGHT, 1.4),
			Vector3(PORTAL_X, PORTAL_HEIGHT * 0.5, pz), 0.0, "ColisioPortalEnsanche")
	_b.add_mesh_box(Vector3(1.5, 0.95, PORTAL_HALF_Z * 2.0 + 1.6),
		Vector3(PORTAL_X, PORTAL_HEIGHT + 0.62, 0.0), concrete, Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(1.72, 0.24, PORTAL_HALF_Z * 2.0 + 1.9),
		Vector3(PORTAL_X, PORTAL_HEIGHT + 1.16, 0.0), stone_dark, Vector3.ZERO, root)
	# Rètol mirant a l'est (cap a dins d'El Ensanche).
	_b.add_sign("ENSANCHE", Vector3(PORTAL_X + 0.84, PORTAL_HEIGHT + 0.62, 0.0), 90.0, 32,
		Color(0.9, 0.86, 0.72), root)
	# Llums fredes de sodi als pilars.
	for side: float in [-1.0, 1.0]:
		var lamp := OmniLight3D.new()
		lamp.name = "LlumPortalEnsanche"
		lamp.position = Vector3(PORTAL_X + 0.9, 4.4, side * 4.2)
		lamp.light_color = Color(0.78, 0.86, 0.95)
		lamp.light_energy = 2.0
		lamp.omni_range = 11.5
		lamp.shadow_enabled = false
		root.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 2.0, "range": 11.5})
	# Baranes/murs baixos a banda i banda del carreró.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(2.0, 1.1, 0.3),
			Vector3(PORTAL_X - 2.0, 0.55, side * 7.0), steel, Vector3.ZERO, root)
	# Runa fora del pas.
	_b.raso("rubble", Vector3(-37.2, 0.0, 7.4), 20.0, 0.85, false, "RunaPortalEnsanche", root)
	_b.raso("rubble", Vector3(-37.4, 0.0, -7.6), -25.0, 0.85, false, "RunaPortalEnsanche2", root)


func _build_estacion_blockade(root: Node3D) -> void:
	# Portal obert cap a La Estación (Fase 4): arc amb rètol ESTACIÓN, llums i
	# trigger a tota la boca sud. El node conserva el nom `PasoALaEstacion`.
	var node := Node3D.new()
	node.name = "PasoALaEstacion"
	root.add_child(node)
	var concrete: Material = _b.mat("concrete_cold")
	var stone_dark: Material = _b.mat("limestone_dark")
	for side: float in [-1.0, 1.0]:
		var px := side * 5.2
		_b.add_mesh_box(Vector3(1.2, 5.4, 1.2),
			Vector3(px, 2.7, ESTACION_Z), concrete, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(1.5, 0.45, 1.5),
			Vector3(px, 0.225, ESTACION_Z), stone_dark, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(1.45, 0.4, 1.45),
			Vector3(px, 5.35, ESTACION_Z), stone_dark, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(1.3, 5.5, 1.3),
			Vector3(px, 2.75, ESTACION_Z), 0.0, "ColisioPilarEstacionEnsanche")
		# Tanca baixa de ferro a banda i banda de l'arc.
		for i in range(4):
			var fx := side * (6.6 + float(i) * 1.7)
			_b.add_mesh_cylinder(0.055, 1.5, Vector3(fx, 0.75, ESTACION_Z),
				_b.mat("steel_cold"), Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(5.8, 0.1, 0.1),
			Vector3(side * 8.9, 1.45, ESTACION_Z), _b.mat("steel_cold"),
			Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(12.0, 1.0, 1.3), Vector3(0.0, 5.75, ESTACION_Z),
		concrete, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(12.4, 0.24, 1.5), Vector3(0.0, 6.3, ESTACION_Z),
		stone_dark, Vector3.ZERO, node)
	_b.add_sign("ESTACIÓN", Vector3(0.0, 5.75, ESTACION_Z - 0.68), PI, 32,
		Color(0.92, 0.88, 0.76), node)
	for sx: float in [-2.4, 2.4]:
		var lamp := OmniLight3D.new()
		lamp.name = "LlumPortalEstacion"
		lamp.position = Vector3(sx, 4.5, ESTACION_Z - 0.8)
		lamp.light_color = Color(0.78, 0.86, 1.0)
		lamp.light_energy = 2.0
		lamp.omni_range = 11.0
		lamp.shadow_enabled = false
		node.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 2.0, "range": 11.0})
	# Trigger de sortida a La Estación (tota la boca sud).
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaEstacion"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_estacion")
	trigger.transition_title = "LA ESTACIÓN"
	trigger.arrival_id = &"caos_estacion_from_ensanche"
	trigger.size = Vector3(88.0, 4.0, 1.5)
	trigger.position = Vector3(0.0, 2.0, 42.75)
	node.add_child(trigger)


func _build_exit_trigger(root: Node3D) -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaCascoViejo"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_casco")
	trigger.transition_title = TRIGGER_TITLE
	trigger.arrival_id = TRIGGER_ARRIVAL
	trigger.size = TRIGGER_SIZE
	trigger.position = Vector3(TRIGGER_X, TRIGGER_SIZE.y * 0.5, 0.0)
	root.add_child(trigger)
