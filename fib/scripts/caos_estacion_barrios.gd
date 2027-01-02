extends RefCounted
## **Barris de La Estación**: el Mercado Negro sota lones a ponent, els Corrales de
## la Horda al sud-oest i el mobiliari del pati de viatgers. Els Talleres i
## l'Almacén són a `caos_estacion_naves.gd`. Tots els rètols físics són en castellà.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const CAMP_FIRE := preload("res://scripts/camp_fire.gd")

const NAVES := preload("res://scripts/caos_estacion_naves.gd")

const STALL_X := -37.8
const STALLS_Z := [-14.0, -8.0, -2.0, 4.0]
const SAIL_X := Vector2(-43.6, -32.6)
const SAIL_Y := Vector2(4.5, 3.7)
const SAIL_POSTS_Z := [-17.0, -11.0, -5.0, 1.0, 7.0]

const CORRAL_Z := Vector2(34.0, 42.0)
const CORRAL_A := Vector2(-40.0, -28.0)
const CORRAL_B := Vector2(-26.0, -14.0)
const CORRAL_THICK := 0.35
const CORRAL_WALL := 1.0
const CORRAL_TOP := 3.2
## Espiral de filferro: pas entre punts, punts per volta i radi.
const WIRE_STEP := 0.032
const WIRE_SIDES := 9.0
const WIRE_RADIUS := 0.15
const BRICK := Color(0.42, 0.24, 0.13)
const COPING := Color(0.52, 0.48, 0.41)
const IRON := Color(0.24, 0.18, 0.14)
const WOOD := Color(0.33, 0.25, 0.18)

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1917


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BarriosEstacion"
	parent.add_child(root)
	await _market(root)
	await _b.respira()
	await _corrales(root)
	await _b.respira()
	await NAVES.new(_b).build(root)
	await _b.respira()
	_props(root)
	await _b.respira()


func _light(node: Node3D, name: String, pos: Vector3, color: Color, energy: float, reach: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.name = name
	lamp.position = pos
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.shadow_enabled = false
	node.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": energy, "range": reach})


# --- Mercado Negro ---------------------------------------------------------------------

func _market(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MercadoNegro"
	root.add_child(node)
	var mesh = MESH.new(node, "Mercat", MATERIALS.pieces())
	var east := Basis(Vector3.UP, PI * 0.5)
	for i in STALLS_Z.size():
		var pos := Vector3(STALL_X, 0.0, STALLS_Z[i])
		var size: Vector3 = SCRAP.stall(mesh, pos, east, SCRAP.CLOTHS[[3, 1, 2, 4][i]], _rng)
		_b.add_collision_box(node, Vector3(size.z, size.y, size.x), pos + Vector3.UP * size.y * 0.5, 0.0, "ColisioParada%d" % i)
	# Lones de la paret de darrere als pals del davant, i bombetes entre pal i pal.
	for i in SAIL_POSTS_Z.size():
		var z: float = SAIL_POSTS_Z[i]
		var foot := Vector3(SAIL_X.y, 0.0, z)
		mesh.cylinder(&"formigo", foot + Vector3.DOWN * 0.03, 0.22, 0.24, COPING, 10)
		await _b.respira()
		mesh.rod(&"xapa", foot, foot + Vector3.UP * (SAIL_Y.y + 0.12), 0.05, IRON, 7)
		await _b.respira()
		_b.add_collision_box(node, Vector3(0.3, 3.4, 0.3), foot + Vector3.UP * 1.7, 0.0, "ColisioPalMercat")
		SCRAP.cable(mesh, Vector3(SAIL_X.x, SAIL_Y.x, z), foot + Vector3.UP * SAIL_Y.y, 0.12)
		await _b.respira()
		if i == SAIL_POSTS_Z.size() - 1:
			continue
		var next: float = SAIL_POSTS_Z[i + 1]
		SCRAP.bulbs(mesh, foot + Vector3.UP * (SAIL_Y.y - 0.05), Vector3(SAIL_X.y, SAIL_Y.y - 0.05, next), 0.35)
		await _b.respira()
		if i == 2:
			continue
		SCRAP.sail(mesh, Vector3(SAIL_X.x + 0.1, SAIL_Y.x, next - 0.25), Vector3(SAIL_X.x + 0.1, SAIL_Y.x, z + 0.25),
			Vector3(SAIL_X.y - 0.1, SAIL_Y.y, next - 0.25), Vector3(SAIL_X.y - 0.1, SAIL_Y.y, z + 0.25), 0.40, SCRAP.CLOTHS[[0, 1, 5, 3][i]], i == 1)
	# Estores amb gènere a terra.
	for spec: Array in [[-33.9, -13.4, 0.2, 2], [-34.7, -1.5, -0.25, 1]]:
		var turn := Basis(Vector3.UP, spec[2])
		var c := Vector3(spec[0], 0.062, spec[1])
		mesh.box(&"tela", c, Vector3(1.5, 0.02, 2.3), SCRAP.CLOTHS[spec[3]].darkened(0.25), turn)
		for k in 12:
			var at := c + turn * Vector3((k % 3 - 1) * 0.44, 0.0, (k / 3 - 1.5) * 0.5)
			var tone := Color(0.40, 0.34, 0.24).lerp(Color(0.30, 0.36, 0.38), _rng.randf()).darkened(_rng.randf() * 0.3)
			if k % 4 == 0:
				STONE.lathe(mesh, &"menut", at, [[0.10, 0.0], [0.12, 0.10], [0.05, 0.20], [0.06, 0.28], [0.004, 0.285]], tone, 9)
				await _b.respira()
			else:
				var size := Vector3(_rng.randf_range(0.14, 0.30), _rng.randf_range(0.07, 0.20), _rng.randf_range(0.12, 0.26))
				mesh.box(&"menut", at + Vector3.UP * (size.y * 0.5 + 0.008), size, tone, turn * Basis(Vector3.UP, _rng.randf()))
	# Rètol del mercat sobre dos pals, de cara a l'andana.
	for sz: float in [-1.7, 1.7]:
		var foot := Vector3(-24.2, 0.0, -8.0 + sz)
		mesh.rod(&"xapa", foot, foot + Vector3.UP * 4.35, 0.055, IRON, 7)
		await _b.respira()
		mesh.cylinder(&"formigo", foot + Vector3.DOWN * 0.03, 0.22, 0.24, COPING, 10)
		await _b.respira()
		_b.add_collision_box(node, Vector3(0.25, 4.2, 0.25), foot + Vector3.UP * 2.1, 0.0, "ColisioPostRetolMercat")
	SCRAP.bulbs(mesh, Vector3(-24.0, 4.42, -9.7), Vector3(-24.0, 4.42, -6.3), 0.10, 0.5)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	_b.add_sign("MERCADO NEGRO", Vector3(-24.1, 3.75, -8.0), 90.0, 28, Color(0.92, 0.86, 0.7), node)
	for spec: Array in [[-33.8, 4.6, 12.0], [-41.6, -11.0, -20.0], [-32.9, -15.4, 32.0], [-41.4, -5.0, 5.0], [-41.2, 1.2, -12.0]]:
		_b.raso("crate", Vector3(spec[0], 0.0, spec[1]), spec[2], 0.95, true, "CaixaMercadoNegro", node)
	for pz: float in [-9.4, 2.6]:
		_b.raso("barrel", Vector3(-41.6, 0.0, pz), 0.0, 1.0, true, "BarrilMercadoNegro", node)
	_light(node, "LlumMercadoNegro", Vector3(-34.0, 3.0, -8.0), Color(1.0, 0.72, 0.4), 2.2, 11.0)
	await _b.respira()
	_light(node, "LlumMercadoNegroB", Vector3(-34.0, 3.0, 2.0), Color(1.0, 0.72, 0.4), 1.8, 9.0)
	await _b.respira()


# --- Corrales de la Horda --------------------------------------------------------------

func _corrales(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CorralesDeLaHorda"
	root.add_child(node)
	_pen(node, "CorralA", CORRAL_A)
	await _b.respira()
	_pen(node, "CorralB", CORRAL_B)
	await _b.respira()
	var mesh = MESH.new(node, "Portal", MATERIALS.pieces())
	for sx: float in [-0.95, 0.95]:
		mesh.rod(&"xapa", Vector3(-27.0 + sx, 0.0, 33.0), Vector3(-27.0 + sx, 4.5, 33.0), 0.06, IRON, 7)
		await _b.respira()
	for y: float in [4.05, 4.45]:
		mesh.rod(&"xapa", Vector3(-28.2, y, 33.0), Vector3(-25.8, y, 33.0), 0.045, IRON, 6)
		await _b.respira()
	mesh.commit()
	await _b.respira()
	_b.add_sign("CORRALES", Vector3(-27.0, 3.62, 32.92), 180.0, 24, Color(0.9, 0.82, 0.66), node)
	_b.camp("hanging_cage", Vector3(-20.0, 0.0, 38.6), 12.0, 1.0, false, "GabiaCorral", node)
	_b.camp("skull_pike", Vector3(-24.6, 0.0, 35.6), 20.0, 0.95, false, "EstacaCorralA", node)
	_b.camp("skull_pike", Vector3(-15.6, 0.0, 35.4), -15.0, 0.95, false, "EstacaCorralB", node)
	_b.raso("crate", Vector3(-24.6, 0.0, 40.6), 12.0, 0.95, true, "CaixaCorral", node)
	_b.raso("barrel", Vector3(-15.2, 0.0, 40.8), 0.0, 1.0, true, "BarrilCorral", node)
	_b.raso("rubble", Vector3(-41.6, 0.0, 32.4), 15.0, 0.9, false, "RunaCorral", node)
	_b.camp("fire_pit", Vector3(-27.0, 0.0, 31.3), 15.0, 0.9, false, "BraserCorral", node)
	CAMP_FIRE.add_light(node, Vector3(-27.0, 1.1, 31.3), Color(1.0, 0.5, 0.22), 2.1, 9.0, false, false, 4.2, "LlumBraserCorral")
	CAMP_FIRE.add_flame(node, Vector3(-27.0, 0.35, 31.3), 0.9, 4.2, "FlamaBraserCorral")
	CAMP_FIRE.add_particles(node, Vector3(-27.0, 0.35, 31.3), 1.0, true)
	await _b.respira()


## Corral: mur baix de maó amb albardilla, barrots, xapes lligades i cobert al fons.
func _pen(node: Node3D, name: String, x: Vector2) -> void:
	var pen := Node3D.new()
	pen.name = name
	node.add_child(pen)
	var mesh = MESH.new(pen, "Corral", MATERIALS.pieces())
	var cx := (x.x + x.y) * 0.5
	var cz := (CORRAL_Z.x + CORRAL_Z.y) * 0.5
	var width := x.y - x.x
	var depth := CORRAL_Z.y - CORRAL_Z.x
	for edge: Array in [[Vector3(cx, 0.0, CORRAL_Z.x), Vector3.FORWARD, width], [Vector3(cx, 0.0, CORRAL_Z.y), Vector3.BACK, width],
			[Vector3(x.x, 0.0, cz), Vector3.LEFT, depth], [Vector3(x.y, 0.0, cz), Vector3.RIGHT, depth]]:
		var c: Vector3 = edge[0]
		var n: Vector3 = edge[1]
		var along := Vector3.UP.cross(n)
		var length: float = edge[2]
		var half := length * 0.5
		var turn := Basis(along, Vector3.UP, n)
		var ew := absf(n.x) > 0.5
		var reach := half - (CORRAL_THICK * 0.5 if ew else -CORRAL_THICK * 0.5)
		for k: float in [1.0, -1.0]:
			STONE.wall(mesh, STONE.frame(c + n * k * CORRAL_THICK * 0.5, n * k), -reach, reach, -0.06, CORRAL_WALL, &"maons", BRICK, 0.4)
		mesh.box(&"obra", c + Vector3.UP * (CORRAL_WALL + 0.04), Vector3(reach * 2.0 + (0.12 if not ew else -0.12), 0.12, CORRAL_THICK + 0.12), COPING, turn)
		var bars := roundi(length / 0.30)
		for i in range(1, bars):
			if (i * 7 + int(length)) % 31 == 0:
				continue
			mesh.box(&"metall", c + along * (-half + length * i / bars) + Vector3.UP * (CORRAL_WALL + CORRAL_TOP) * 0.5, Vector3(0.032, CORRAL_TOP - CORRAL_WALL, 0.032), IRON, turn, true)
		for y: float in [CORRAL_WALL + 0.35, CORRAL_TOP - 0.06]:
			mesh.box(&"metall", c + Vector3.UP * y, Vector3(length, 0.06, 0.06), IRON, turn)
		# Filferro d'arç dalt de tot.
		var turns := int(length / WIRE_STEP)
		var prev := Vector3.ZERO
		for i in turns + 1:
			var a := i * TAU / WIRE_SIDES
			var p := c + along * (-half + WIRE_STEP * i) + Vector3.UP * (CORRAL_TOP + WIRE_RADIUS + WIRE_RADIUS * sin(a)) + n * WIRE_RADIUS * cos(a)
			if i > 0:
				mesh.rod(&"metall", prev, p, 0.005, IRON.lightened(0.15), 3)
			prev = p
		# Planxes lligades als barrots per fora.
		for i in 3:
			if _rng.randf() < 0.35:
				continue
			var at := c + n * 0.05 + along * (half * (-0.7 + 0.62 * i) + _rng.randf() * 0.5)
			var h := _rng.randf_range(1.0, 1.7)
			SCRAP.sheet(mesh, at + Vector3.UP * (CORRAL_WALL + 0.12 + h), at + along * _rng.randf_range(0.9, 1.5) + Vector3.UP * (CORRAL_WALL + 0.12 + h), Vector3.DOWN * h, SCRAP.SHEETS[_rng.randi() % SCRAP.SHEETS.size()])
		_b.add_collision_box(pen, Vector3(length + CORRAL_THICK, 3.0, CORRAL_THICK) if not ew else Vector3(CORRAL_THICK, 3.0, length), c + Vector3.UP * 1.5, 0.0, "ColisioCorral")
	for sx: float in [x.x, x.y]:
		for z: float in [CORRAL_Z.x, CORRAL_Z.y]:
			for k in 4:
				var n := Basis(Vector3.UP, PI * 0.5 * k).z
				STONE.wall(mesh, STONE.frame(Vector3(sx, 0.0, z) + n * 0.25, n), -0.25, 0.25, -0.06, 3.47, &"maons", BRICK.darkened(0.08), 0.6)
			mesh.box(&"obra", Vector3(sx, 3.52, z), Vector3(0.64, 0.14, 0.64), COPING)
	# Cobert de xapa al fons, amb palla i abeurador.
	var shed := CORRAL_Z.y - 0.25
	for i in 6:
		var x0 := x.x + 0.4 + (width - 0.8) * i / 6.0
		if i == 2:
			continue
		SCRAP.sheet(mesh, Vector3(x0 + (width - 0.8) / 6.0, 2.85, shed), Vector3(x0, 2.85, shed), Vector3(0.0, -0.45, -2.3), SCRAP.SHEETS[(i * 3 + 1) % SCRAP.SHEETS.size()])
	for sx: float in [x.x + 0.5, cx, x.y - 0.5]:
		mesh.rod(&"obra", Vector3(sx, 0.0, shed - 2.2), Vector3(sx, 2.38, shed - 2.2), 0.06, WOOD, 6)
	mesh.rod(&"obra", Vector3(x.x + 0.35, 2.36, shed - 2.2), Vector3(x.y - 0.35, 2.36, shed - 2.2), 0.05, WOOD, 6)
	for i in 90:
		var p := Vector3(_rng.randf_range(x.x + 0.6, x.y - 0.6), 0.03 + _rng.randf() * 0.05, shed - _rng.randf_range(0.1, 2.2))
		var a := _rng.randf() * TAU
		mesh.box(&"menut", p, Vector3(_rng.randf_range(0.25, 0.6), 0.02, 0.03), Color(0.60, 0.50, 0.28).darkened(_rng.randf() * 0.3), Basis(Vector3.UP, a) * Basis(Vector3.BACK, _rng.randf_range(-0.2, 0.2)))
	mesh.commit()


func _props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariPati"
	root.add_child(node)
	_b.raso("bus_stop", Vector3(-30.0, 0.0, -39.15), 0.0, 1.0, true, "MarquesinaEstacio", node)
	_b.raso("bench", Vector3(-9.6, 0.0, -34.9), 180.0, 1.0, true, "BancExteriorA", node)
	_b.raso("bench", Vector3(9.6, 0.0, -34.9), 180.0, 1.0, true, "BancExteriorB", node)
	_b.raso("car_wreck", Vector3(17.6, 0.0, -38.3), 97.0, 0.95, true, "CotxeEstacio", node)
	_b.raso("dumpster", Vector3(-41.0, 0.0, -19.4), 90.0, 1.0, true, "ContenidorEstacio", node)
	_b.raso("trash_bin", Vector3(-12.0, 0.0, -34.4), 0.0, 1.0, false, "PapereraEstacioA", node)
	_b.raso("trash_bag", Vector3(-40.0, 0.0, -17.9), 25.0, 1.0, false, "BossesEstacioA", node)
	_b.raso("rubble", Vector3(27.7, 0.0, -31.6), 10.0, 0.85, false, "RunaEstacioA", node)
	_b.raso("rubble", Vector3(41.4, 0.0, 32.4), -15.0, 0.95, false, "RunaEstacioB", node)
