extends RefCounted
## **Vies de La Estación 2.0**: quatre vies amb balast, travesses i carrils, pas de
## taulons, semàfors de braç, pals de telègraf, topalls a llevant i la boca del
## soterrament a ponent. Els vagons són a `caos_estacion_wagons.gd`.

const ROADS := preload("res://scripts/raso_road_builder.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const WAGONS := preload("res://scripts/caos_estacion_wagons.gd")

const TRACKS := [12.0, 17.0, 22.0, 27.0]
const TRACK_X := Vector2(-43.6, 42.6)
const CROSSING := Vector2(8.1, 30.9)
const CROSSING_HALF := 2.2
const GAUGE := 0.75
## Cotes: el jugador trepitja el pla y = 0, i res del pas en sobresurt gaire.
const BED_Y := 0.018
const BALLAST_TOP := 0.045
const SLEEPER_TOP := 0.070
const BOARD_TOP := 0.088
const RAIL_TOP := 0.110
const SLEEPER_EVERY := 0.66
const YARD := [-44.0, 8.16, 44.0, 31.0]

const RUST := Color(0.36, 0.20, 0.12)
const SHINE := Color(0.46, 0.42, 0.38)
const WOOD := Color(0.27, 0.21, 0.16)
## El balast real és pedra calcària, molt més clara que la grava dels camins.
const GRAVEL := Color(1.45, 1.30, 1.10)
const GRAVEL_SCALE := 1.7
const STEEL := Color(0.22, 0.23, 0.22)
const CONCRETE := Color(0.60, 0.57, 0.51)
const WEED: Array[Color] = [Color(0.50, 0.43, 0.21), Color(0.40, 0.37, 0.18), Color(0.58, 0.50, 0.28)]

## Boca del soterrament, contra els blocs de ponent.
## Prou enfora per tapar les torres d'escala dels darreres.
const TUNNEL_X := -41.0
const TUNNEL_DEEP := 3.05
const TUNNEL_DARK := 0.56
const TUNNEL_TOP := 5.6
const TUNNEL_Z := Vector2(9.3, 29.7)

const SIGNALS := [[-6.8, 10.2, 0.0], [6.8, 15.2, PI], [-6.8, 20.2, 0.0], [6.8, 25.2, PI]]
const POLES_X := [-37.0, -13.0, 13.0, 37.0]
const POLES_Z := 29.6

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1862


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "ViasYVagones"
	parent.add_child(root)
	_ground(root)
	await _b.respira()
	var mesh = MESH.new(root, "Vies", MATERIALS.pieces())
	for z: float in TRACKS:
		_track(mesh, z)
		await _b.respira()
		_buffer_stop(root, mesh, z)
		await _b.respira()
	_crossing(mesh)
	await _b.respira()
	_weeds(mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	_tunnel(root)
	await _b.respira()
	await WAGONS.new(_b).build(root)
	await _b.respira()
	_signals(root)
	await _b.respira()
	_telegraph(root)
	await _b.respira()
	_debris(root)
	await _b.respira()


## Balast: el pati i, a cada via, un llit més alt amb els vessants inclinats.
func _ground(root: Node3D) -> void:
	var stone := ROADS.gravel_material().duplicate() as StandardMaterial3D
	stone.resource_name = "MAT_CaosBalast"
	stone.albedo_color = GRAVEL
	stone.uv1_scale *= GRAVEL_SCALE
	stone.vertex_color_use_as_albedo = true
	var mesh = MESH.new(root, "Balast", {&"balast": stone})
	mesh.quad(&"balast", Vector3(YARD[0], BED_Y, YARD[3]), Vector3(YARD[2], BED_Y, YARD[3]), Vector3(YARD[2], BED_Y, YARD[1]), Vector3(YARD[0], BED_Y, YARD[1]), Color(0.70, 0.66, 0.60))
	for z: float in TRACKS:
		var rings: Array = []
		for x: float in [TRACK_X.x, TRACK_X.y]:
			rings.append([Vector3(x, 0.007, z - 1.75), Vector3(x, BALLAST_TOP, z - 1.35), Vector3(x, BALLAST_TOP, z + 1.35), Vector3(x, 0.007, z + 1.75)])
		mesh.loft(&"balast", rings, Color.WHITE, true, false)
	mesh.commit()


func _track(mesh, z: float) -> void:
	var count := roundi((TRACK_X.y - TRACK_X.x) / SLEEPER_EVERY)
	for i in count:
		var x := TRACK_X.x + SLEEPER_EVERY * (i + 0.5)
		if absf(x) < CROSSING_HALF + 0.05:
			continue
		var turn := Basis(Vector3.UP, _rng.randf_range(-0.03, 0.03))
		mesh.box(&"obra", Vector3(x, SLEEPER_TOP - 0.06, z + _rng.randf_range(-0.05, 0.05)), Vector3(0.24, 0.12, 2.35), WOOD.darkened(_rng.randf() * 0.35), turn)
	for s: float in [-1.0, 1.0]:
		var at := z + s * GAUGE
		var length := TRACK_X.y - TRACK_X.x
		mesh.box(&"xapa", Vector3(0.0, RAIL_TOP - 0.020, at), Vector3(length, 0.034, 0.072), RUST)
		mesh.box(&"xapa", Vector3(0.0, RAIL_TOP - 0.060, at), Vector3(length - 0.03, 0.06, 0.022), RUST.darkened(0.2))
		mesh.box(&"metall", Vector3(0.0, RAIL_TOP - 0.001, at), Vector3(length - 0.02, 0.008, 0.046), SHINE)


## Pas de vianants: taulons entre carrils, sense tapar-los.
func _crossing(mesh) -> void:
	var edges: Array = [CROSSING.x]
	for z: float in TRACKS:
		edges.append_array([z - GAUGE, z + GAUGE])
	edges.append(CROSSING.y)
	for i in edges.size() - 1:
		var z0: float = edges[i] + (0.0 if i == 0 else 0.06)
		var z1: float = edges[i + 1] - (0.0 if i == edges.size() - 2 else 0.06)
		var count := maxi(1, roundi((z1 - z0) / 0.27))
		var w := (z1 - z0) / count
		for k in count:
			var tone := WOOD.lightened(0.16).darkened(_rng.randf() * 0.34)
			mesh.box(&"obra", Vector3(_rng.randf_range(-0.06, 0.06), BOARD_TOP - 0.055 - _rng.randf() * 0.006, z0 + w * (k + 0.5)), Vector3(CROSSING_HALF * 2.0 + _rng.randf_range(-0.1, 0.1), 0.11, w - 0.018), tone)


## Topall de final de via: dos muntants, puntals i travessera pintada.
func _buffer_stop(root: Node3D, mesh, z: float) -> void:
	var x := TRACK_X.y - 1.1
	for s: float in [-1.0, 1.0]:
		var p := Vector3(x, 0.0, z + s * GAUGE)
		mesh.box(&"xapa", p + Vector3.UP * 0.72, Vector3(0.18, 1.30, 0.16), RUST)
		mesh.rod(&"xapa", p + Vector3(0.05, 1.15, 0.0), p + Vector3(1.05, 0.10, 0.0), 0.07, RUST.darkened(0.15), 6)
		STONE.spin(mesh, &"metall", p + Vector3(-0.16, 1.02, 0.0), Vector3.LEFT, [[0.07, 0.0], [0.07, 0.26], [0.21, 0.27], [0.20, 0.32], [0.004, 0.34]], STEEL, 14)
	for k in 9:
		mesh.box(&"obra", Vector3(x - 0.13, 1.02, z + 0.27 * (k - 4)), Vector3(0.12, 0.36, 0.27), Color(0.70, 0.66, 0.56) if k % 2 == 0 else Color(0.50, 0.15, 0.10))
	_b.add_collision_box(root, Vector3(1.4, 1.3, 2.5), Vector3(x + 0.35, 0.65, z), 0.0, "ColisioTopall")


## Façana de formigó del soterrament: dues boques fosques amb reixa.
func _tunnel(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "BocaSoterrament"
	root.add_child(node)
	var mesh = MESH.new(node, "Boca", MATERIALS.pieces())
	var cz := (TUNNEL_Z.x + TUNNEL_Z.y) * 0.5
	var half := (TUNNEL_Z.y - TUNNEL_Z.x) * 0.5
	var f := STONE.frame(Vector3(TUNNEL_X, 0.0, cz), Vector3.RIGHT)
	for s: float in [-1.0, 1.0]:
		var path := STONE.opening(s * 5.0, 8.3, -0.06, 4.66, 0.9, 12)
		var x0 := -half if s < 0.0 else 0.0
		STONE.pierced_wall(mesh, f, x0, x0 + half, -0.06, TUNNEL_TOP, path, &"mitgera", CONCRETE, TUNNEL_DARK + 0.05, CONCRETE.darkened(0.45), 0.15 + 0.2 * s)
		STONE.fill(mesh, &"obra", f, path, -TUNNEL_DARK, Color(0.025, 0.024, 0.022))
		STONE.trail(mesh, &"formigo", f, path, 0.36, -0.10, 0.14, CONCRETE.lightened(0.06))
		# Reixa soldada, amb un tros arrencat.
		for i in 40:
			var x := s * 5.0 + 8.0 * ((i + 0.5) / 40.0 - 0.5)
			if s > 0.0 and i > 24 and i < 31:
				continue
			var t := absf(x - s * 5.0) / 4.15
			mesh.box(&"metall", f * Vector3(x, 1.95 + 0.42 * sqrt(maxf(0.0, 1.0 - t * t)), -0.42), Vector3(0.035, 3.80 + 0.84 * sqrt(maxf(0.0, 1.0 - t * t)), 0.035), RUST, f.basis, true)
		for y: float in [0.30, 1.75, 3.20]:
			STONE.box(mesh, &"metall", f, Vector3(s * 5.0, y, -0.42), Vector3(8.26, 0.08, 0.05), RUST)
	for x: float in [-half + 0.35, 0.0, half - 0.35]:
		STONE.box(mesh, &"formigo", f, Vector3(x, TUNNEL_TOP * 0.5 - 0.05, 0.10), Vector3(0.62, TUNNEL_TOP - 0.02, 0.46), CONCRETE.darkened(0.06))
	STONE.box(mesh, &"formigo", f, Vector3(0.0, TUNNEL_TOP + 0.08, -TUNNEL_DEEP * 0.5 + 0.18), Vector3(half * 2.0 + 0.3, 0.42, TUNNEL_DEEP + 0.35), CONCRETE.lightened(0.05))
	for s: float in [-1.0, 1.0]:
		STONE.wall(mesh, STONE.frame(Vector3(TUNNEL_X - TUNNEL_DEEP * 0.5, 0.0, cz + s * half), Vector3(0.0, 0.0, s)), -TUNNEL_DEEP * 0.5, TUNNEL_DEEP * 0.5, -0.06, TUNNEL_TOP, &"mitgera", CONCRETE, 0.4)
	SIGNS.place(node, mesh, "CARTAGENA MURCIA ALBACETE", f * Vector3(0.0, 5.12, 0.38), f.basis, 5.0, 0.05)
	mesh.commit()
	_b.add_collision_box(node, Vector3(TUNNEL_DEEP + 0.3, TUNNEL_TOP, half * 2.0), Vector3(TUNNEL_X - TUNNEL_DEEP * 0.5 + 0.15, TUNNEL_TOP * 0.5, cz), 0.0, "ColisioBocaSoterrament")


## Semàfor de braç amb escala i dues llanternes. El de dalt encara crema.
func _signals(root: Node3D) -> void:
	var mesh = MESH.new(root, "Semafors", MATERIALS.pieces())
	for i in SIGNALS.size():
		var spec: Array = SIGNALS[i]
		var p := Vector3(spec[0], 0.0, spec[1])
		var turn := Basis(Vector3.UP, spec[2])
		mesh.box(&"formigo", p + Vector3.UP * 0.12, Vector3(0.62, 0.42, 0.62), CONCRETE)
		STONE.lathe(mesh, &"xapa", p, [[0.13, 0.30], [0.12, 0.42], [0.085, 0.50], [0.060, 5.10], [0.10, 5.14], [0.10, 5.22], [0.03, 5.34], [0.06, 5.46], [0.004, 5.62]], Color(0.68, 0.64, 0.55), 10)
		for s: float in [-0.13, 0.13]:
			mesh.rod(&"metall", p + turn * Vector3(s, 0.32, 0.16), p + turn * Vector3(s, 4.70, 0.16), 0.014, STEEL, 4)
		for k in 14:
			mesh.rod(&"metall", p + turn * Vector3(-0.13, 0.62 + 0.29 * k, 0.16), p + turn * Vector3(0.13, 0.62 + 0.29 * k, 0.16), 0.010, STEEL, 4)
		# Braç: aturat a mitges o caigut del tot.
		var angle: float = [0.0, 0.62, -0.95, 0.12][i]
		var arm := turn * Basis(Vector3.BACK, angle)
		var pivot := p + Vector3.UP * 4.72 + turn.z * -0.12
		mesh.box(&"obra", pivot + arm.x * 0.62, Vector3(1.24, 0.24, 0.03), Color(0.56, 0.13, 0.09), arm)
		mesh.box(&"obra", pivot + arm.x * 0.92, Vector3(0.18, 0.242, 0.036), Color(0.78, 0.75, 0.66), arm)
		var face := -turn.z
		for y: float in [4.16, 3.72]:
			var c := p + Vector3.UP * y + face * 0.17
			mesh.box(&"xapa", c, Vector3(0.28, 0.34, 0.24), STEEL.darkened(0.3), turn)
			STONE.spin(mesh, &"metall", c, face, [[0.13, 0.10], [0.13, 0.24], [0.11, 0.24], [0.10, 0.13]], STEEL.darkened(0.2), 12)
		for lamp: Array in [[4.16, "signal_red"], [3.72, "signal_amber"]]:
			_b.add_mesh_cylinder(0.098, 0.03, p + Vector3.UP * float(lamp[0]) + face * 0.30, _b.mat(lamp[1]), Vector3(PI * 0.5, spec[2], 0.0), root)
		_b.add_collision_box(root, Vector3(0.45, 3.6, 0.45), p + Vector3(0.0, 1.8, 0.0), 0.0, "ColisioSenyal")
		var light := OmniLight3D.new()
		light.name = "LlumSenyal"
		light.position = p + Vector3.UP * 4.16 + face * 0.55
		light.light_color = Color(1.0, 0.18, 0.12)
		light.light_energy = 1.3
		light.omni_range = 5.5
		light.shadow_enabled = false
		root.add_child(light)
	mesh.commit()


## Pals de telègraf amb aïlladors i els fils que encara aguanten.
func _telegraph(root: Node3D) -> void:
	var mesh = MESH.new(root, "Telegraf", MATERIALS.pieces())
	for i in POLES_X.size():
		var p := Vector3(POLES_X[i], 0.0, POLES_Z)
		mesh.cylinder(&"obra", p + Vector3.DOWN * 0.05, 0.15, 7.9, WOOD.lightened(0.08), 9, 0.10)
		for y: float in [7.35, 6.75]:
			mesh.box(&"obra", p + Vector3(0.12, y, 0.0), Vector3(0.10, 0.13, 1.90), WOOD)
			for k in 4:
				STONE.lathe(mesh, &"obra", p + Vector3(0.12, y + 0.06, 0.55 * (k - 1.5)), [[0.02, 0.0], [0.02, 0.06], [0.055, 0.07], [0.05, 0.17], [0.004, 0.20]], Color(0.66, 0.72, 0.68), 7)
		_b.add_collision_box(root, Vector3(0.34, 4.0, 0.34), p + Vector3.UP * 2.0, 0.0, "ColisioPalTelegraf")
		if i == POLES_X.size() - 1:
			continue
		var q := Vector3(POLES_X[i + 1], 0.0, POLES_Z)
		for k in 6:
			if k == 4 and i == 1:
				continue
			var off := Vector3(0.12, 7.50 if k < 4 else 6.90, 0.55 * (k % 4 - 1.5))
			SCRAP.cable(mesh, p + off, q + off, 0.55 + 0.08 * (k % 3), 0.008)
	mesh.commit()


## Mates seques entre les travesses i als marges.
func _weeds(mesh) -> void:
	for i in 420:
		var p := Vector3(_rng.randf_range(-41.0, 41.0), 0.0, _rng.randf_range(8.6, 30.6))
		if absf(p.x) < 3.2 or (absf(p.x - 28.0) < 3.0 and p.z > 28.0):
			continue
		var size := _rng.randf_range(0.14, 0.40)
		var tone := WEED[_rng.randi() % WEED.size()].darkened(_rng.randf() * 0.3)
		for k in 11:
			var a := TAU * k / 11.0 + _rng.randf()
			var out := Vector3(cos(a), 0.0, sin(a))
			var side := Vector3(-out.z, 0.0, out.x) * 0.007
			var tip := p + out * size * 0.5 + Vector3.UP * size * _rng.randf_range(0.7, 1.2)
			var mid := p + out * size * 0.16 + Vector3.UP * size * 0.55
			mesh.quad(&"tela", p - side, p + side, mid + side, mid - side, tone)
			mesh.quad(&"tela", mid - side, mid + side, tip, tip, tone.lightened(0.10))


func _debris(root: Node3D) -> void:
	_b.raso("barrel", Vector3(-39.4, 0.0, 30.4), 0.0, 1.0, true, "BarrilViesA", root)
	_b.raso("crate", Vector3(-35.8, 0.0, 30.4), 12.0, 0.95, true, "CaixaViesA", root)
	_b.raso("rubble", Vector3(-36.6, 0.0, 14.5), -20.0, 0.9, false, "RunaViesB", root)
	_b.raso("crate", Vector3(38.0, 0.0, 9.4), -15.0, 0.95, true, "CaixaViesB", root)
	_b.raso("barrel", Vector3(39.4, 0.0, 9.3), 0.0, 1.0, true, "BarrilViesB", root)
