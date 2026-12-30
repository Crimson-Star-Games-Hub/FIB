extends RefCounted
## **Embaixada de la Confederació de l'Ebre** (antic Casino de Murcia): l'única
## illa Art Deco de Ciudad Caos, negra i daurada. Façana procedural amb marbre
## negre i clar, llautó, laca, vitralls daurats, sol ixent sobre el portal,
## torre esglaonada i porta funcional cap a `caos_embajada.tscn`.

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const BODY_CENTER := Vector3(0.0, 6.0, -35.0)
const BODY_SIZE := Vector3(28.0, 12.0, 14.0)
const FORE_Z := -28.0
const DOOR_POS := Vector3(0.0, 1.85, -27.78)
const GOLD_LIGHT := Color(1.0, 0.78, 0.42)

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EmbaixadaDeLaCdE"
	parent.add_child(root)
	_build_body(root)
	_build_facade(root)
	_build_door_and_lights(root)
	_build_forecourt(root)


func _build_body(root: Node3D) -> void:
	var marble: Material = _b.mat("deco_marble")
	var light: Material = _b.mat("deco_marble_light")
	var gold: Material = _b.mat("deco_gold")
	_b.add_mesh_box(BODY_SIZE, BODY_CENTER, marble, Vector3.ZERO, root)
	_b.add_collision_box(root, BODY_SIZE, BODY_CENTER, 0.0, "ColisioEmbaixada")
	# Torre escalonada Art Deco (retranquejada respecte de la façana).
	_b.add_mesh_box(Vector3(16.0, 8.0, 10.0), Vector3(0.0, 16.0, -35.0), light,
		Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(9.0, 4.0, 7.0), Vector3(0.0, 22.0, -35.0), marble,
		Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(9.8, 0.45, 7.8), Vector3(0.0, 20.15, -35.0), gold,
		Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(10.0, 0.35, 8.0), Vector3(0.0, 24.15, -35.0), gold,
		Vector3.ZERO, root)
	for i in range(5):
		var x := -6.0 + float(i) * 3.0
		_b.add_mesh_box(Vector3(0.36, 7.0, 0.35), Vector3(x, 16.0, -29.9), gold,
			Vector3.ZERO, root)
	# Aletes laterals escalonades de la torre.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(2.4, 3.4, 6.0),
			Vector3(side * 9.2, 13.3, -33.5), marble, Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(2.6, 0.3, 6.2),
			Vector3(side * 9.2, 15.1, -33.5), gold, Vector3.ZERO, root)


func _build_facade(root: Node3D) -> void:
	var fac: Node3D = _b.facade(root, Vector3(0.0, 0.0, FORE_Z), 0.0, "FacanaEmbaixada")
	var marble: Material = _b.mat("deco_marble")
	var light: Material = _b.mat("deco_marble_light")
	var gold: Material = _b.mat("deco_gold")
	var dark: Material = _b.mat("charcoal")
	var glass: Material = _b.mat("glass")
	# Banda superior de marbre clar i cornises daurades.
	_b.add_mesh_box(Vector3(27.0, 7.0, 0.28), Vector3(0.0, 8.5, 0.06), light,
		Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(28.6, 0.58, 0.78), Vector3(0.0, 5.02, 0.26), gold,
		Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(29.0, 0.68, 1.05), Vector3(0.0, 12.02, 0.36), gold,
		Vector3.ZERO, fac)
	# Pilastres i aletes verticals daurats.
	for px: float in [-12.4, -9.8, -6.2, -2.8, 2.8, 6.2, 9.8, 12.4]:
		_b.add_mesh_box(Vector3(0.34, 11.1, 0.58), Vector3(px, 6.05, 0.27), gold,
			Vector3.ZERO, fac)
	# Portal i marc daurat.
	_b.add_mesh_box(Vector3(3.7, 4.9, 0.14), Vector3(0.0, 2.45, 0.09), dark,
		Vector3.ZERO, fac)
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.52, 4.7, 0.56),
			Vector3(side * 2.08, 2.35, 0.34), gold, Vector3.ZERO, fac)
		_b.add_mesh_box(Vector3(0.8, 0.28, 0.72),
			Vector3(side * 2.08, 0.24, 0.36), gold, Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(5.25, 0.42, 0.86), Vector3(0.0, 4.55, 0.42), gold,
		Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(4.35, 0.24, 0.66), Vector3(0.0, 4.94, 0.36), gold,
		Vector3.ZERO, fac)
	# Finestres/vitralls laterals (vidre fosc amb marc daurat).
	for wx: float in [-8.2, -4.7, 4.7, 8.2]:
		_b.add_mesh_box(Vector3(1.15, 4.4, 0.12), Vector3(wx, 3.1, 0.1), glass,
			Vector3.ZERO, fac)
		for sx: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(0.14, 4.7, 0.18),
				Vector3(wx + sx * 0.64, 3.1, 0.13), gold, Vector3.ZERO, fac)
		for sy: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(1.42, 0.14, 0.18),
				Vector3(wx, 3.1 + sy * 2.35, 0.13), gold, Vector3.ZERO, fac)
		_b.add_mesh_box(Vector3(0.1, 4.4, 0.18), Vector3(wx, 3.1, 0.16), gold,
			Vector3.ZERO, fac)
		_b.add_mesh_box(Vector3(1.15, 0.1, 0.18), Vector3(wx, 3.1, 0.16), gold,
			Vector3.ZERO, fac)
	# Vitralls estrets de la banda superior.
	for wx: float in [-8.2, -4.6, 4.6, 8.2]:
		_b.add_mesh_box(Vector3(0.62, 4.3, 0.1), Vector3(wx, 8.4, 0.2), dark,
			Vector3.ZERO, fac)
		for sx: float in [-1.0, 1.0]:
			_b.add_mesh_box(Vector3(0.12, 4.55, 0.16),
				Vector3(wx + sx * 0.38, 8.4, 0.23), gold, Vector3.ZERO, fac)
		_b.add_mesh_box(Vector3(0.88, 0.12, 0.16), Vector3(wx, 10.72, 0.23), gold,
			Vector3.ZERO, fac)
		_b.add_mesh_box(Vector3(0.88, 0.12, 0.16), Vector3(wx, 6.08, 0.23), gold,
			Vector3.ZERO, fac)
	# Sol ixent daurat sobre el portal.
	_build_sunburst(fac, Vector3(0.0, 8.55, 0.34), gold)
	# Rètol físic en castellà.
	_b.add_sign("EMBAJADA DE LA CONFEDERACIÓN DEL EBRO", Vector3(0.0, 5.58, 0.42),
		0.0, 18, Color(0.96, 0.88, 0.66), fac)
	# Aletes/baix relleu daurat als laterals.
	for side: float in [-1.0, 1.0]:
		for i in range(3):
			_b.add_mesh_box(Vector3(0.14, 1.4, 0.16),
				Vector3(side * (10.2 + float(i) * 0.62), 8.4, 0.26), gold,
				Vector3(0.0, 0.0, side * 0.5), fac)
	# Placa de marbre fosc sota el rètol no: la mateixa banda clara ja fa de fons.


func _build_sunburst(parent: Node3D, center: Vector3, gold: Material) -> void:
	var disc := MeshInstance3D.new()
	disc.mesh = MeshFactory.cylinder(0.62, 0.14, 24)
	disc.material_override = gold
	disc.position = center
	disc.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	parent.add_child(disc)
	var ring := MeshInstance3D.new()
	ring.mesh = MeshFactory.torus(0.92, 1.12, 36, 8)
	ring.material_override = gold
	ring.position = center + Vector3(0.0, 0.0, 0.05)
	ring.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	parent.add_child(ring)
	for i in range(12):
		var a := TAU * float(i) / 12.0
		var p := center + Vector3(cos(a) * 1.72, sin(a) * 1.72, 0.0)
		_b.add_mesh_box(Vector3(1.18, 0.11, 0.12), p, gold,
			Vector3(0.0, 0.0, a), parent)


func _build_door_and_lights(root: Node3D) -> void:
	var door = DOOR_SCRIPT.new()
	door.name = "PortaEmbajada"
	door.width = 2.6
	door.height = 3.6
	door.position = DOOR_POS
	door.panel_material = _b.mat("deco_lacquer")
	door.handle_material = _b.mat("deco_gold")
	door.scene_path = SceneTransitionsScript.scene_path("caos_embajada")
	door.transition_title = "EMBAJADA DE LA CONFEDERACIÓN DEL EBRO"
	door.arrival_id = &"caos_embajada_from_ensanche"
	door.prompt_text = "Entrar a l'Embaixada [E]"
	door.faction = Faction.CONFEDERACIO_EBRE
	root.add_child(door)
	# Llums daurats estables (no depenen de la nit).
	var gold_glow: Material = _b.mat("deco_gold_glow")
	for sx: float in [-3.3, 3.3]:
		_b.add_mesh_box(Vector3(0.26, 0.62, 0.2),
			Vector3(sx, 3.2, FORE_Z + 0.09), gold_glow, Vector3.ZERO, root)
		var light := OmniLight3D.new()
		light.name = "LlumDauradaEmbajada"
		light.position = Vector3(sx, 3.2, FORE_Z + 1.05)
		light.light_color = GOLD_LIGHT
		light.light_energy = 2.2
		light.omni_range = 12.5
		light.shadow_enabled = false
		root.add_child(light)
	# Dos fanals daurats baixos flanquejant els graons.
	for sx: float in [-6.6, 6.6]:
		_b.add_mesh_box(Vector3(0.35, 2.2, 0.35),
			Vector3(sx, 1.1, FORE_Z + 1.0), _b.mat("deco_lacquer"), Vector3.ZERO, root)
		_b.add_mesh_box(Vector3(0.5, 0.5, 0.5),
			Vector3(sx, 2.45, FORE_Z + 1.0), gold_glow, Vector3.ZERO, root)
		_b.add_collision_box(root, Vector3(0.5, 2.7, 0.5),
			Vector3(sx, 1.35, FORE_Z + 1.0), 0.0, "ColisioFanalEmbajada")


func _build_forecourt(root: Node3D) -> void:
	var light_marble: Material = _b.mat("deco_marble_light")
	var gold: Material = _b.mat("deco_gold")
	# Graons amples i catifa daurada cap al portal.
	for i in range(4):
		var top := 0.13 - float(i) * 0.022
		_b.add_mesh_box(Vector3(12.5 - float(i) * 1.6, 0.16, 0.74),
			Vector3(0.0, top - 0.08, FORE_Z + 1.0 + float(i) * 0.76), light_marble,
			Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(0.68, 0.018, 4.2), Vector3(0.0, 0.012, FORE_Z + 5.9),
		_b.mat("deco_velvet"), Vector3.ZERO, root)
	# Rètol daurat de marbre a la plaça? No: el rètol principal ja és a la façana.
