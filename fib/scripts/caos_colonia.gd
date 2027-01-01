extends RefCounted
## **La Colonia**: el jardí tancat dels rics. Tàpia de pedra amb llautó, reixa
## daurada sempre oberta, passeig polit, font que encara raja, tarongers regats i
## llum càlida que no parpelleja. A l'altra banda de la tàpia hi ha els blocs.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const PLANTS := preload("res://scripts/caos_plants.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const WALL_Z := -20.7
const WALL_X := -11.6
const WALL_X0 := -31.0
const WALL_BACK := -28.0
const GATE := [-26.4, -22.2]
const FOUNTAIN := Vector3(-26.5, 0.0, -27.4)
const TREES := [
	[-38.5, -24.2], [-38.5, -30.6], [-32.5, -24.2], [-32.5, -30.6],
	[-20.5, -24.2], [-20.5, -30.6], [-15.6, -30.6], [-15.6, -23.4],
]
const WALL_HEIGHT := 2.6
const WALL_THICK := 0.40
const PIER := 0.9
const PIER_HEIGHT := 4.6
const PIER_EVERY := 4.8
const BASIN_RADIUS := 2.4
const STONE := Color(0.80, 0.75, 0.64)
const WHITE := Color.WHITE
const WARM := Color(1.0, 0.78, 0.50)
const LAMPS := [[-29.6, -23.4], [-23.4, -23.4], [-17.0, -26.8], [-36.0, -27.4]]
const LAMP_ENERGY := 2.4
const LAMP_RANGE := 9.0

var _b
var _mesh
var _node: Node3D
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1931


func build(root: Node3D) -> void:
	_node = Node3D.new()
	_node.name = "LaColonia"
	root.add_child(_node)
	_mesh = MESH.new(_node, "Jardi", MATERIALS.pieces())
	_walls()
	await _b.respira()
	_gate()
	_fountain()
	await _b.respira()
	for spec: Array in TREES:
		await _b.respira()
		_tree(Vector3(float(spec[0]), 0.0, float(spec[1])))
	for spec: Array in LAMPS:
		_lamp(Vector3(float(spec[0]), 0.0, float(spec[1])))
	_furniture()
	await _b.respira()
	_mesh.commit()


## Tram de tàpia de `from` a `to` amb sòcol de granit i coronament de llautó.
func _wall(from: Vector3, to: Vector3, height: float) -> void:
	var dir := (to - from).normalized()
	var length := from.distance_to(to)
	var basis := Basis(dir, Vector3.UP, dir.cross(Vector3.UP))
	var c := (from + to) * 0.5
	_mesh.box(&"obra", c + Vector3.UP * (height * 0.5 - 0.03), Vector3(length, height + 0.06, WALL_THICK), STONE, basis)
	_mesh.box(&"granit", c + Vector3.UP * 0.20, Vector3(length + 0.04, 0.54, WALL_THICK + 0.10), WHITE, basis)
	_mesh.box(&"obra", c + Vector3.UP * (height + 0.05), Vector3(length + 0.03, 0.14, WALL_THICK + 0.19), STONE.lightened(0.08), basis)
	_mesh.box(&"llauto", c + Vector3.UP * (height - 0.14), Vector3(length + 0.02, 0.06, WALL_THICK + 0.05), WHITE, basis)
	_b.add_collision_box(_node, Vector3(absf(dir.x) * length + WALL_THICK, height, absf(dir.z) * length + WALL_THICK) \
		- Vector3(absf(dir.x), 0.0, absf(dir.z)) * WALL_THICK, c + Vector3.UP * height * 0.5, 0.0, "ColisioTapia")
	var count := maxi(1, roundi(length / PIER_EVERY))
	for i in count:
		var p := from.lerp(to, (i + 0.5) / count)
		for s: float in [-1.0, 1.0]:
			_mesh.box(&"obra", p + basis.z * s * (WALL_THICK * 0.5 + 0.03) + Vector3.UP * (height * 0.5 + 0.10), Vector3(0.62, height + 0.16, 0.12), STONE.lightened(0.05), basis)
			for k in 3:
				_mesh.box(&"llauto", p + basis.x * (k - 1) * 0.15 + basis.z * s * (WALL_THICK * 0.5 + 0.09) + Vector3.UP * (height * 0.62),
					Vector3(0.045, 1.2 - 0.3 * absi(k - 1), 0.035), WHITE, basis)


func _walls() -> void:
	_wall(Vector3(WALL_X0, 0, WALL_Z), Vector3(WALL_X, 0, WALL_Z), WALL_HEIGHT)
	_wall(Vector3(WALL_X, 0, WALL_BACK), Vector3(WALL_X, 0, GATE[0]), WALL_HEIGHT - 0.03)
	_wall(Vector3(WALL_X, 0, GATE[1]), Vector3(WALL_X, 0, WALL_Z + 0.2), WALL_HEIGHT - 0.03)
	_wall(Vector3(WALL_X - 2.3, 0, WALL_BACK - 0.1), Vector3(WALL_X + 0.1, 0, WALL_BACK - 0.1), WALL_HEIGHT - 0.06)
	# La buguenvíl·lea vessa cap al carrer pobre: se la veu des de la plaça.
	for span: Array in [[-29.5, -24.5], [-18.5, -13.5]]:
		PLANTS.bougainvillea(_mesh, Vector3(span[0], WALL_HEIGHT + 0.1, WALL_Z + 0.2),
			Vector3(span[1], WALL_HEIGHT + 0.1, WALL_Z + 0.2), Vector3.BACK, 1.7, _rng)


func _gate() -> void:
	for z: float in GATE:
		var p := Vector3(WALL_X, 0.0, z)
		_mesh.box(&"obra", p + Vector3.UP * (PIER_HEIGHT * 0.5 - 0.03), Vector3(PIER, PIER_HEIGHT + 0.06, PIER), STONE)
		_mesh.box(&"granit", p + Vector3.UP * 0.39, Vector3(PIER + 0.12, 0.92, PIER + 0.12), WHITE)
		for i in 3:
			_mesh.box(&"obra", p + Vector3.UP * (PIER_HEIGHT + 0.12 + 0.24 * i), Vector3(PIER + 0.22 - 0.28 * i, 0.26, PIER + 0.22 - 0.28 * i), STONE.lightened(0.08))
		_mesh.box(&"llauto", p + Vector3.UP * (PIER_HEIGHT - 0.22), Vector3(PIER + 0.06, 0.10, PIER + 0.06), WHITE)
		for s: float in [-1.0, 1.0]:
			for k in 3:
				_mesh.box(&"llauto", p + Vector3(s * (PIER * 0.5 + 0.02), 2.6, (k - 1) * 0.2), Vector3(0.05, 2.6 - 0.5 * absi(k - 1), 0.07), WHITE)
		_b.add_collision_box(_node, Vector3(PIER, PIER_HEIGHT, PIER), p + Vector3.UP * PIER_HEIGHT * 0.5, 0.0, "ColisioPilarColonia")
	var mid := Vector3(WALL_X, 0.0, (GATE[0] + GATE[1]) * 0.5)
	var width: float = GATE[1] - GATE[0] - PIER
	# Llinda de ferro daurat amb el nom i raigs de sol.
	_mesh.box(&"llauto", mid + Vector3.UP * 3.60, Vector3(0.12, 0.10, width + 0.02), WHITE)
	_mesh.box(&"llauto", mid + Vector3.UP * 4.10, Vector3(0.12, 0.08, width + 0.02), WHITE)
	_mesh.box(&"granit", mid + Vector3.UP * 3.85, Vector3(0.08, 0.42, width - 0.02), WHITE)
	for s: float in [-1.0, 1.0]:
		var basis := Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0))
		SIGNS.place(_node, null, "LA COLONIA", mid + Vector3(s * 0.045, 3.85, 0.0), basis, width - 0.2, 0.01)
	for i in 9:
		var a := PI * (i + 0.5) / 9.0
		_mesh.rod(&"llauto", mid + Vector3(0.0, 4.13, 0.0), mid + Vector3(0.0, 4.13 + sin(a) * 0.85, cos(a) * 1.35), 0.022, WHITE, 5)
	# Dues fulles obertes cap endins, arrambades als pilars.
	for s: float in [-1.0, 1.0]:
		var z: float = (GATE[0] if s < 0.0 else GATE[1]) - s * 0.36
		var x0 := WALL_X - PIER * 0.5 - 0.04
		_mesh.box(&"llauto", Vector3(x0 - 0.80, 0.16, z), Vector3(1.6, 0.10, 0.06), WHITE)
		_mesh.box(&"llauto", Vector3(x0 - 0.80, 1.10, z), Vector3(1.6, 0.07, 0.06), WHITE)
		_mesh.box(&"llauto", Vector3(x0 - 0.80, 3.10, z), Vector3(1.6, 0.08, 0.06), WHITE)
		for i in 11:
			var h := 3.0 + 0.45 * sin(PI * (i + 0.5) / 11.0)
			_mesh.box(&"llauto", Vector3(x0 - 0.04 - 0.152 * i, h * 0.5 + 0.08, z), Vector3(0.028, h, 0.028), WHITE)
		_b.add_collision_box(_node, Vector3(1.64, 3.2, 0.12), Vector3(x0 - 0.80, 1.6, z), 0.0, "ColisioReixaColonia")


func _lathe(key: StringName, base: Vector3, profile: Array, color: Color, sides := 28) -> void:
	var rings: Array = []
	for p: Array in profile:
		rings.append(_mesh.ring(base + Vector3.UP * float(p[1]), float(p[0]), sides))
	_mesh.loft(key, rings, color)


func _fountain() -> void:
	var r := BASIN_RADIUS
	_lathe(&"granit", FOUNTAIN, [[r + 0.02, -0.05], [r + 0.02, 0.20]], WHITE)
	_lathe(&"obra", FOUNTAIN, [[r + 0.10, 0.18], [r - 0.10, 0.24], [r - 0.12, 0.44], [r + 0.08, 0.54], [r + 0.10, 0.62],
		[r - 0.30, 0.63], [r - 0.34, 0.30]], STONE)
	_lathe(&"llauto", FOUNTAIN, [[r + 0.125, 0.55], [r + 0.125, 0.59]], WHITE)
	_lathe(&"obra", FOUNTAIN, [[0.60, 0.10], [0.50, 0.62], [0.26, 0.80], [0.22, 1.30], [0.40, 1.42], [1.15, 1.62], [1.20, 1.70],
		[1.08, 1.70], [0.30, 1.56]], STONE)
	_lathe(&"obra", FOUNTAIN, [[0.20, 1.50], [0.14, 2.15], [0.55, 2.34], [0.58, 2.40], [0.48, 2.40], [0.10, 2.32]], STONE)
	_lathe(&"llauto", FOUNTAIN, [[0.09, 2.30], [0.05, 2.62], [0.002, 2.66]], WHITE, 10)
	for level: Array in [[r - 0.31, 0.50], [1.09, 1.665], [0.49, 2.375]]:
		var disc := MeshInstance3D.new()
		disc.name = "AiguaFont"
		var plate := CylinderMesh.new()
		plate.top_radius = level[0]
		plate.bottom_radius = level[0]
		plate.height = 0.02
		plate.radial_segments = 28
		plate.rings = 0
		disc.mesh = plate
		disc.material_override = _water()
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		disc.position = FOUNTAIN + Vector3.UP * float(level[1])
		_node.add_child(disc)
	_jet(1.12, 1.70, 220)
	_jet(0.52, 2.40, 90)
	_b.add_cylinder_collision(_node, FOUNTAIN, r, 1.0, "ColisioFontColonia")


func _water() -> StandardMaterial3D:
	var mat: StandardMaterial3D = MATERIALS.PBR.make(&"concrete_dark")
	mat.albedo_color = Color(0.16, 0.30, 0.30)
	mat.roughness = 0.06
	mat.metallic_specular = 0.8
	mat.uv1_scale = Vector3.ONE * 2.0
	mat.resource_name = "MAT_CaosAigua"
	return mat


## Cortina d'aigua que cau de la vora d'un plat.
func _jet(radius: float, y: float, amount: int) -> void:
	var p := GPUParticles3D.new()
	p.name = "RaigFont"
	p.amount = amount
	p.lifetime = 0.5
	p.preprocess = 1.0
	p.position = FOUNTAIN + Vector3.UP * y
	p.visibility_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4))
	p.visibility_range_end = 45.0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	process.emission_ring_axis = Vector3.UP
	process.emission_ring_radius = radius
	process.emission_ring_inner_radius = radius - 0.03
	process.emission_ring_height = 0.02
	process.direction = Vector3.DOWN
	process.spread = 6.0
	process.initial_velocity_min = 0.1
	process.initial_velocity_max = 0.35
	process.gravity = Vector3(0.0, -8.5, 0.0)
	p.process_material = process
	var drop := QuadMesh.new()
	drop.size = Vector2(0.022, 0.17)
	var mat := StandardMaterial3D.new()
	mat.resource_name = "MAT_CaosGotes"
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_color = Color(0.80, 0.90, 0.92, 0.34)
	mat.roughness = 0.1
	drop.material = mat
	p.draw_pass_1 = drop
	_node.add_child(p)


## Taronger dins d'un escocell quadrat de granit.
func _tree(pos: Vector3) -> void:
	for k in 4:
		var turn := Basis(Vector3.UP, PI * 0.5 * k)
		_mesh.box(&"granit", pos + turn * Vector3(0.08, 0.09, 0.72), Vector3(1.44, 0.26, 0.16), WHITE, turn)
	_mesh.box(&"obra", pos + Vector3.UP * 0.05, Vector3(1.36, 0.14, 1.36), Color(0.20, 0.14, 0.09))
	PLANTS.orange_tree(_mesh, pos + Vector3.UP * 0.08, 1.30, _rng)
	_b.add_collision_box(_node, Vector3(0.5, 2.0, 0.5), pos + Vector3.UP, 0.0, "ColisioArbre")


func _lamp(pos: Vector3) -> void:
	_mesh.cylinder(&"granit", pos + Vector3.DOWN * 0.05, 0.20, 0.45, WHITE, 8, 0.15)
	_mesh.cylinder(&"llauto", pos + Vector3.UP * 0.38, 0.055, 2.40, WHITE, 8, 0.04)
	_mesh.box(&"llauto", pos + Vector3.UP * 2.80, Vector3(0.34, 0.06, 0.34), WHITE)
	_mesh.box(&"llum", pos + Vector3.UP * 3.05, Vector3(0.24, 0.46, 0.24), WHITE)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_mesh.box(&"llauto", pos + Vector3(sx * 0.135, 3.05, sz * 0.135), Vector3(0.03, 0.48, 0.03), WHITE)
	for i in 3:
		_mesh.box(&"llauto", pos + Vector3.UP * (3.31 + 0.07 * i), Vector3(0.36 - 0.11 * i, 0.075, 0.36 - 0.11 * i), WHITE)
	var light := OmniLight3D.new()
	light.name = "FanalColonia"
	light.position = pos + Vector3.UP * 3.65
	light.light_color = WARM
	light.light_energy = LAMP_ENERGY
	light.omni_range = LAMP_RANGE
	light.shadow_enabled = false
	_node.add_child(light)
	_b.night_lights.append({"light": light, "energy": LAMP_ENERGY, "range": LAMP_RANGE})
	_b.add_collision_box(_node, Vector3(0.4, 3.0, 0.4), pos + Vector3.UP * 1.5, 0.0, "ColisioFanalColonia")


func _furniture() -> void:
	# Bancs de marbre i bardisses retallades al peu dels edificis.
	for x: float in [-30.5, -22.5]:
		_mesh.box(&"granit", Vector3(x, 0.20, -31.4), Vector3(1.7, 0.50, 0.42), WHITE)
		_mesh.box(&"obra", Vector3(x, 0.49, -31.4), Vector3(1.9, 0.09, 0.56), STONE.lightened(0.1))
		_b.add_collision_box(_node, Vector3(1.9, 0.54, 0.56), Vector3(x, 0.27, -31.4), 0.0, "ColisioBancColonia")
	for span: Array in [[-30.4, -27.6], [-25.2, -14.2]]:
		var width: float = span[1] - span[0]
		var c := Vector3((span[0] + span[1]) * 0.5, 0.0, WALL_Z - 0.62)
		_mesh.box(&"granit", c + Vector3.UP * 0.12, Vector3(width, 0.34, 0.66), WHITE)
		PLANTS.hedge(_mesh, AABB(c + Vector3(-width * 0.5 + 0.08, 0.28, -0.25), Vector3(width - 0.16, 0.62, 0.50)), _rng)
		_b.add_collision_box(_node, Vector3(width, 0.95, 0.66), c + Vector3.UP * 0.47, 0.0, "ColisioBardissa")
