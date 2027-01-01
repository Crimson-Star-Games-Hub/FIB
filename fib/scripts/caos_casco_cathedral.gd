extends RefCounted
## **Catedral de Santa María**: la façana barroca corba, que dona a la plaça com un
## retaule de pedra. El carrer central és còncau i s'acaba en una petxina; la banda
## dreta s'ha ensorrat i deixa veure el cel. La torre, sencera, és a
## `caos_casco_tower.gd`; la font i el Palacio Episcopal, a `caos_casco_palaces.gd`.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const PALACES := preload("res://scripts/caos_casco_palaces.gd")

const CATHEDRAL_Z := -26.5
const CATHEDRAL_SIZE := Vector3(25.0, 20.0, 14.0)

const GOLD := Color(0.67, 0.55, 0.375)
const PALE := Color(0.725, 0.63, 0.47)
const DARK := Color(0.035, 0.032, 0.030)
const WOOD := Color(0.24, 0.14, 0.08)
## Mitja amplada de la façana i del carrer central, i fondària de la corba.
const HALF := 10.2
const CENTER := 3.6
const HOLLOW := 1.3
const WING_CURVE := 0.9
const PLAN_STEPS := 34
## Cotes: sòcol, primera cornisa, segona i arrencada de la petxina.
const FOOT_Y := 1.5
const FIRST_Y := 9.2
const SECOND_Y := 16.4
const SHELL_Y := 17.6
const CROWN_Y := 23.2
const COLUMNS := [4.15, 5.25, 9.35]
## A partir d'aquí, cap a la dreta, la façana és caiguda.
const RUIN_X := 4.7
const WALL_DEPTH := 1.3

var _b
var _mesh
var _f: Transform3D
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1737


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "CatedralYPlaza"
	parent.add_child(root)
	var node := Node3D.new()
	node.name = "CatedralSantaMaria"
	root.add_child(node)
	_mesh = MESH.new(node, "Catedral", MATERIALS.pieces())
	_f = STONE.frame(Vector3(0.0, 0.0, CATHEDRAL_Z), Vector3.BACK)
	_front()
	await _b.respira()
	_columns()
	await _b.respira()
	_portal()
	await _b.respira()
	_side_streets()
	await _b.respira()
	_upper_window()
	await _b.respira()
	_shell()
	await _b.respira()
	_nave()
	await _b.respira()
	_steps_and_debris(node)
	await _b.respira()
	_mesh.commit()
	await _b.respira()
	_b.add_collision_box(node, CATHEDRAL_SIZE, Vector3(0.0, CATHEDRAL_SIZE.y * 0.5, CATHEDRAL_Z - CATHEDRAL_SIZE.z * 0.5),
		0.0, "ColisioCatedral")
	await PALACES.new(_b).build(root)
	await _b.respira()


## Planta de la façana: còncava al mig, convexa a les ales.
static func plan_z(x: float) -> float:
	var a := absf(x)
	if a < CENTER:
		return -HOLLOW * (1.0 - pow(a / CENTER, 2.0))
	return -WING_CURVE * pow((a - CENTER) / (HALF - CENTER), 2.0)


static func _plan(x0: float, x1: float, steps: int) -> Array:
	var out: Array = []
	for i in steps + 1:
		var x := lerpf(x0, x1, float(i) / steps)
		out.append(Vector3(x, 0.0, plan_z(x)))
	return out


## Coronament: volutes que baixen de l'àtic i, a la dreta, la part caiguda.
func _top(x: float) -> float:
	var a := absf(x)
	if a <= CENTER + 0.3:
		return CROWN_Y - 1.1 * pow(a / (CENTER + 0.3), 2.0)
	var t := (a - CENTER - 0.3) / (HALF - CENTER - 0.3)
	var whole := SECOND_Y + 1.2 + 3.9 * pow(1.0 - t, 2.4)
	if x < RUIN_X:
		return whole
	var fallen := (x - RUIN_X) / (HALF - RUIN_X)
	return minf(whole, 17.4 - 6.4 * pow(fallen, 0.8) + 0.55 * sin(x * 7.3) + 0.35 * sin(x * 17.0))


func _front() -> void:
	var plan := _plan(-HALF, HALF, PLAN_STEPS)
	var crown: Array = []
	for i in PLAN_STEPS:
		var p: Vector3 = plan[i]
		var q: Vector3 = plan[i + 1]
		var yp := _top(p.x)
		var yq := _top(q.x)
		STONE._skin(_mesh, _f, [p + Vector3.DOWN * 0.06, q + Vector3.DOWN * 0.06, q + Vector3.UP * yq, p + Vector3.UP * yp], &"carreu", GOLD, 0.35)
		var back := Vector3(0, 0, -WALL_DEPTH)
		_mesh.quad(&"obra", _f * (p + Vector3.UP * yp), _f * (q + Vector3.UP * yq), _f * (q + Vector3.UP * yq + back), _f * (p + Vector3.UP * yp + back), GOLD.darkened(0.15))
		_mesh.quad(&"obra", _f * (q + Vector3.UP * 11.0 + back), _f * (p + Vector3.UP * 11.0 + back), _f * (p + Vector3.UP * yp + back), _f * (q + Vector3.UP * yq + back), GOLD.darkened(0.25))
	for s: float in [-1.0, 1.0]:
		var end := STONE.frame(_f * Vector3(s * HALF, 0.0, plan_z(HALF)), Vector3(s, 0, 0))
		STONE.wall(_mesh, end, 0.0 if s < 0.0 else -0.0, WALL_DEPTH, -0.06, _top(s * HALF), &"carreu", GOLD) if s > 0.0 \
			else STONE.wall(_mesh, end, -WALL_DEPTH, 0.0, -0.06, _top(s * HALF), &"carreu", GOLD)
	STONE.sweep(_mesh, &"obra", _f, plan, -0.05, STONE.band(FOOT_Y + 0.05, 0.28), GOLD.darkened(0.14))
	STONE.sweep(_mesh, &"obra", _f, plan, FIRST_Y, STONE.cornice(1.25, 0.78), PALE)
	STONE.sweep(_mesh, &"obra", _f, _plan(-HALF, RUIN_X + 1.15, 26), SECOND_Y, STONE.cornice(1.15, 0.74), PALE)
	# Motllura del coronament, només on encara hi és.
	for i in 25:
		var x := lerpf(-HALF, RUIN_X - 0.15, i / 24.0)
		crown.append(Vector3(x, _top(x), plan_z(x)))
	STONE.trail(_mesh, &"obra", _f, crown, 0.42, -0.5, 0.42, PALE)
	# Volutes enroscades als dos costats de l'àtic.
	for s: float in [-1.0, 1.0]:
		var c := Vector3(s * (CENTER + 0.75), 0.0, 0.0)
		c.y = _top(c.x) + 0.15
		_disc(c + Vector3(0, 0, -0.35), 0.72, 0.95, PALE)
		_disc(c + Vector3(0, 0, -0.35), 0.40, 1.08, GOLD)


## Disc dret, de cara a la plaça.
func _disc(c: Vector3, radius: float, depth: float, color: Color) -> void:
	var turned := Basis(Vector3.RIGHT, PI * 0.5)
	var back := _f * c
	_mesh.loft(&"obra", [_mesh.ring(back, radius, 16, turned), _mesh.ring(back + Vector3(0, 0, depth), radius, 16, turned),
		_mesh.ring(back + Vector3(0, 0, depth), 0.001, 16, turned)], color, true, false)


func _columns() -> void:
	for x: float in COLUMNS:
		for s: float in [-1.0, 1.0]:
			var at := Vector3(x * s, 0.0, plan_z(x) + 0.42)
			# Pedestal, fust i ressalt de la cornisa.
			STONE.box(_mesh, &"obra", _f, at + Vector3(0, FOOT_Y * 0.5 + 0.16, -0.08), Vector3(1.24, FOOT_Y + 0.36, 0.98), GOLD.darkened(0.08))
			STONE.column(_mesh, _f * (at + Vector3.UP * (FOOT_Y + 0.33)), FIRST_Y - FOOT_Y - 0.33, 0.40, PALE)
			STONE.sweep(_mesh, &"obra", _f, STONE.straight(at.x - 0.62, at.x + 0.62, at.z + 0.18), FIRST_Y + 0.013, STONE.cornice(1.27, 0.55), PALE)
			var fallen := s > 0.0 and x > RUIN_X
			var foot := _f * (at + Vector3(0, FIRST_Y + 1.28, -0.10))
			if fallen and x > 9.0:
				continue
			STONE.box(_mesh, &"obra", _f, at + Vector3(0, FIRST_Y + 1.52, -0.10), Vector3(1.02, 0.56, 0.90), GOLD.darkened(0.05))
			STONE.column(_mesh, foot + Vector3.UP * 0.5, SECOND_Y - FIRST_Y - 1.78, 0.33, PALE, Basis.IDENTITY, 0.46 if fallen else 1.0)
			if fallen:
				continue
			STONE.sweep(_mesh, &"obra", _f, STONE.straight(at.x - 0.50, at.x + 0.50, at.z + 0.08), SECOND_Y + 0.011, STONE.cornice(1.17, 0.52), PALE)
			_urn(_f * (at + Vector3(0, SECOND_Y + 1.18, 0.0)), 1.9 if x < 5.0 else 1.5)


func _urn(base: Vector3, h: float) -> void:
	STONE.lathe(_mesh, &"obra", base, [[0.30, 0.0], [0.30, h * 0.12], [0.13, h * 0.20], [0.12, h * 0.28], [0.34, h * 0.50], [0.36, h * 0.60], [0.18, h * 0.68], [0.22, h * 0.73], [0.10, h * 0.86], [0.004, h]], PALE, 12)


func _portal() -> void:
	var z := -HOLLOW + 0.34
	var inner := STONE.opening(0.0, 3.3, 0.18, 5.9, 1.65, 14)
	STONE.fill(_mesh, &"obra", _f, inner, z, WOOD)
	_door_panels(0.0, 3.3, 4.2, z)
	STONE.box(_mesh, &"obra", _f, Vector3(0.0, 4.34, z + 0.08), Vector3(3.3, 0.26, 0.24), PALE)
	# Relleu del timpà: un sol de pedra.
	_disc(Vector3(0.0, 5.05, z - 0.02), 0.50, 0.16, PALE)
	for i in 9:
		var a := PI * (i + 0.5) / 9.0
		_mesh.rod(&"obra", _f * Vector3(cos(a) * 0.52, 5.0 + sin(a) * 0.52, z + 0.06), _f * Vector3(cos(a) * 1.35, 5.0 + sin(a) * 0.98, z + 0.06), 0.045, PALE, 5)
	var path := STONE.opening(0.0, 3.3, 0.0, 6.08, 1.65, 14)
	STONE.trail(_mesh, &"obra", _f, path, 0.26, -HOLLOW - 0.10, z + 0.22, PALE)
	STONE.trail(_mesh, &"obra", _f, STONE.opening(0.0, 3.82, 0.0, 6.34, 1.91, 14), 0.30, -HOLLOW - 0.12, z + 0.40, GOLD)
	STONE.trail(_mesh, &"obra", _f, STONE.opening(0.0, 4.42, 0.0, 6.64, 2.21, 14), 0.22, -HOLLOW - 0.14, z + 0.58, PALE)
	for s: float in [-1.0, 1.0]:
		var at := Vector3(2.92 * s, 0.0, plan_z(2.92) + 0.34)
		STONE.box(_mesh, &"obra", _f, at + Vector3(0, 0.85, 0), Vector3(0.80, 1.7, 0.78), GOLD.darkened(0.08))
		STONE.column(_mesh, _f * (at + Vector3.UP * 1.68), 5.2, 0.25, PALE)
		STONE.box(_mesh, &"obra", _f, at + Vector3(0, 7.08, -0.05), Vector3(0.92, 0.42, 0.92), PALE)
		# Frontó partit: dos trams corbs que s'enrosquen cap al medalló.
		var arc: Array = []
		for i in 9:
			var t := i / 8.0
			arc.append(Vector3(s * lerpf(3.3, 1.05, t), 7.32 + 1.15 * sin(t * PI * 0.62), 0.0))
		if s > 0.0:
			arc.reverse()
		STONE.trail(_mesh, &"obra", _f, arc, 0.30, -HOLLOW, z + 0.62, PALE)
	# Medalló amb la Mare de Déu.
	STONE.box(_mesh, &"obra", _f, Vector3(0, 7.35, z + 0.05), Vector3(2.0, 0.34, 0.86), PALE)
	STONE.statue(_mesh, _f * Vector3(0.0, 7.52, z + 0.16), 1.62, _f.basis, PALE.lightened(0.05))


func _door_panels(x: float, w: float, h: float, z: float) -> void:
	for s: float in [-1.0, 1.0]:
		for r in 4:
			STONE.box(_mesh, &"obra", _f, Vector3(x + s * w * 0.245, 0.25 + h * (r + 0.5) / 4.2, z + 0.02), Vector3(w * 0.37, h / 4.2 - 0.18, 0.07), WOOD.lightened(0.07))
	STONE.box(_mesh, &"metall", _f, Vector3(x, h * 0.5 + 0.15, z + 0.03), Vector3(0.07, h, 0.08), DARK)


## Els dos carrers laterals: porta petita, nínxol amb sant i, a dalt, finestra cega.
func _side_streets() -> void:
	var x := 7.3
	for s: float in [-1.0, 1.0]:
		var z := plan_z(x)
		var cx := x * s
		var door := STONE.opening(cx, 1.9, 0.18, 3.5, 0.95)
		STONE.fill(_mesh, &"obra", _f, door, z + 0.20, WOOD)
		_door_panels(cx, 1.9, 2.5, z + 0.20)
		STONE.trail(_mesh, &"obra", _f, STONE.opening(cx, 1.9, 0.0, 3.68, 0.95), 0.30, z - 0.2, z + 0.48, PALE)
		STONE.sweep(_mesh, &"obra", _f, STONE.straight(cx - 1.55, cx + 1.55, z + 0.05), 4.12, STONE.cornice(0.42, 0.50), PALE)
		_niche(cx, 5.0, z, s < 0.0)
		if s < 0.0:
			_niche(cx, 11.4, z, true)
			_disc(Vector3(cx, 15.45, z - 0.1), 0.62, 0.34, PALE)
			_disc(Vector3(cx, 15.45, z - 0.1), 0.44, 0.37, DARK)


func _niche(cx: float, y: float, z: float, whole: bool) -> void:
	var hole := STONE.opening(cx, 1.45, y, 3.3, 0.72)
	STONE.fill(_mesh, &"obra", _f, hole, z + 0.16, GOLD.darkened(0.62))
	STONE.trail(_mesh, &"obra", _f, hole, 0.24, z - 0.2, z + 0.42, PALE)
	STONE.box(_mesh, &"obra", _f, Vector3(cx, y - 0.12, z + 0.35), Vector3(2.15, 0.26, 0.92), PALE)
	STONE.statue(_mesh, _f * Vector3(cx, y + 0.02, z + 0.42), 2.45, _f.basis, PALE.lightened(0.04), not whole, -1.0 if whole else 1.0)


## Finestral del segon cos, amb els vitralls trencats i una balustrada.
func _upper_window() -> void:
	var z := -HOLLOW + 0.30
	var hole := STONE.opening(0.0, 2.9, 11.7, 4.5, 1.45, 14)
	STONE.fill(_mesh, &"obra", _f, hole, z, DARK)
	STONE.trail(_mesh, &"obra", _f, hole, 0.34, -HOLLOW - 0.16, z + 0.40, PALE)
	STONE.trail(_mesh, &"obra", _f, STONE.opening(0.0, 3.58, 11.7, 4.84, 1.79, 14), 0.20, -HOLLOW - 0.18, z + 0.22, GOLD)
	for x: float in [-0.72, 0.0, 0.72]:
		STONE.box(_mesh, &"obra", _f, Vector3(x, 13.3, z + 0.08), Vector3(0.11, 3.3, 0.14), PALE)
	STONE.box(_mesh, &"obra", _f, Vector3(0.0, 14.75, z + 0.08), Vector3(2.9, 0.12, 0.15), PALE)
	var glass := [Color(0.42, 0.12, 0.10), Color(0.14, 0.24, 0.42), Color(0.55, 0.40, 0.12), Color(0.14, 0.30, 0.20)]
	for r in 5:
		for c in 4:
			if _rng.randf() < 0.34:
				STONE.box(_mesh, &"metall", _f, Vector3(-1.08 + 0.72 * c, 12.0 + 0.58 * r, z + 0.05), Vector3(0.56, 0.50, 0.03), glass[_rng.randi() % 4])
	# Balustrada damunt de la primera cornisa.
	var rail := _plan(-CENTER + 0.2, CENTER - 0.2, 8)
	STONE.sweep(_mesh, &"obra", _f, rail, FIRST_Y + 2.12, STONE.band(0.18, 0.34), PALE)
	for i in 15:
		var x := lerpf(-CENTER + 0.4, CENTER - 0.4, i / 14.0)
		STONE.lathe(_mesh, &"obra", _f * Vector3(x, FIRST_Y + 1.24, plan_z(x) + 0.16), [[0.10, 0.0], [0.06, 0.12], [0.13, 0.34], [0.05, 0.66], [0.10, 0.90]], PALE, 7)


## Petxina que tanca el carrer central, i la creu.
func _shell() -> void:
	var r := CENTER - 0.25
	var focus := Vector3(0.0, SHELL_Y + 0.12, -HOLLOW + 0.12)
	var ribs := 22
	var prev := Vector3.ZERO
	for i in ribs + 1:
		var a := PI * i / ribs
		var bump := 0.16 if i % 2 == 0 else -0.12
		var p := Vector3(-cos(a) * r, SHELL_Y + 0.1 + sin(a) * r * 1.12, 0.12 + bump)
		if i > 0:
			_mesh.quad(&"obra", _f * focus, _f * focus, _f * p, _f * prev, PALE.darkened(0.10 if i % 2 == 0 else 0.0), Vector2.ZERO, Vector2.ONE, Vector2.ZERO,
				((p - focus).cross(prev - focus)).normalized())
		prev = p
	var rim := STONE.opening(0.0, r * 2.0, SHELL_Y - 0.1, r * 1.12 + 0.2, r * 1.12, 20)
	STONE.trail(_mesh, &"obra", _f, rim, 0.40, -0.3, 0.62, PALE)
	_disc(focus + Vector3(0, 0.45, -0.1), 0.62, 0.55, GOLD)
	var top := _f * Vector3(0.0, CROWN_Y + 0.35, -0.35)
	_mesh.box(&"obra", top + Vector3.UP * 0.35, Vector3(1.5, 0.8, 1.0), PALE)
	_mesh.box(&"obra", top + Vector3.UP * 0.95, Vector3(0.9, 0.5, 0.7), PALE)
	_mesh.box(&"metall", top + Vector3.UP * 2.35, Vector3(0.12, 2.4, 0.12), Color(0.16, 0.13, 0.11))
	_mesh.box(&"metall", top + Vector3.UP * 2.80, Vector3(1.15, 0.12, 0.10), Color(0.16, 0.13, 0.11))


## Nau, contraforts i capella lateral.
func _nave() -> void:
	var body := AABB(Vector3(-HALF + 0.3, -0.06, -40.4), Vector3(HALF * 2.0 - 0.6, 11.2, 12.5))
	var chapel := AABB(Vector3(HALF - 0.4, -0.06, -40.0), Vector3(2.6, 6.6, 12.2))
	for box: AABB in [body, chapel]:
		for side: Array in [[Vector3.RIGHT, Vector3(box.end.x, 0, box.end.z), box.size.z], [Vector3.BACK, Vector3(box.position.x, 0, box.end.z), box.size.x], [Vector3.LEFT, Vector3(box.position.x, 0, box.position.z), box.size.z]]:
			STONE.wall(_mesh, STONE.frame(side[1], side[0]), 0.0, side[2], box.position.y, box.end.y, &"carreu", GOLD.darkened(0.10))
	STONE.tile_roof(_mesh, Vector2(chapel.position.x, chapel.position.z), Vector2(chapel.end.x, chapel.end.z), chapel.end.y, 0.9, 0.3)
	var f := STONE.frame(Vector3(chapel.end.x - 1.1, 0.0, chapel.end.z), Vector3.BACK)
	STONE.window(_mesh, f, STONE.opening(0.0, 1.0, 2.6, 2.2, 0.5), 0.0, PALE, WOOD)
	# Volta caiguda: dos arcs de la nau encara drets.
	for z: float in [-30.5, -35.0]:
		var arch := STONE.frame(Vector3(0.0, 0.0, z), Vector3.BACK)
		STONE.trail(_mesh, &"obra", arch, STONE.opening(0.0, 15.0, 11.0, 6.4, 6.0, 16), 0.9, -0.5, 0.5, GOLD.darkened(0.12))
	_mesh.quad(&"obra", Vector3(body.position.x, 11.1, body.end.z), Vector3(body.end.x, 11.1, body.end.z), Vector3(body.end.x, 11.1, body.position.z), Vector3(body.position.x, 11.1, body.position.z), GOLD.darkened(0.45))


func _steps_and_debris(node: Node3D) -> void:
	for i in 3:
		var h := 0.24 - 0.075 * i
		STONE.box(_mesh, &"formigo", _f, Vector3(0.0, h * 0.5 - 0.03, 0.32 + 0.42 * i), Vector3(8.0 + 0.8 * i, h + 0.06, 0.94), GOLD.darkened(0.30))
	# Trossos de la façana caiguda, al peu de la part que falta.
	for spec: Array in [[8.4, -24.4, 0.42, 1.9, 0.5], [10.3, -23.3, 0.40, 1.5, 2.1]]:
		var c := Vector3(spec[0], float(spec[2]) * 0.92, spec[1])
		var axis := Vector3(cos(spec[4]), 0.0, sin(spec[4])) * float(spec[3]) * 0.5
		_mesh.rod(&"obra", c - axis, c + axis, spec[2], PALE.darkened(0.06), 14)
		for s: float in [-1.0, 1.0]:
			var face := c + axis * s
			_mesh.rod(&"obra", face, face + axis * s * 0.002, float(spec[2]) - 0.001, GOLD.darkened(0.2), 14)
		_b.add_collision_box(node, Vector3(spec[3], 0.84, 0.84), c, -float(spec[4]), "ColisioFustCaigut")
	for i in 26:
		var p := Vector3(_rng.randf_range(5.2, 12.2), 0.0, _rng.randf_range(-25.6, -22.6))
		var size := Vector3(_rng.randf_range(0.25, 0.8), _rng.randf_range(0.18, 0.42), _rng.randf_range(0.25, 0.6))
		_mesh.box(&"obra", p + Vector3.UP * size.y * 0.42, size, GOLD.darkened(_rng.randf_range(0.02, 0.24)),
			Basis.from_euler(Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf() * TAU, _rng.randf_range(-0.2, 0.2))))
	for spec: Array in [[-18.0, -23.0, 18.0, 1.1], [-9.4, -21.8, 45.0, 0.85]]:
		_b.raso("rubble", Vector3(spec[0], 0.0, spec[1]), spec[2], spec[3], false, "RunaCatedral", node)
