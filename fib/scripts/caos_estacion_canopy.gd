extends RefCounted
## **Marquesina i andana de La Estación 2.0**: columnes de ferro colat amb mènsules
## corbes, encavallades, coberta de xapa amb claraboies i trams caiguts, faldó de
## fusta retallada, rellotge de dues cares i equipatge oblidat.

const FLICKER_OMNI := preload("res://scripts/flickering_omni.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")
const BUILDING := preload("res://scripts/caos_estacion_edificio.gd")

const PLATFORM_TOP := 0.03
const COLUMNS_X := [-30.0, -18.0, -6.0, 6.0, 18.0, 30.0]
const COL_Z := [-6.0, 4.0]
const COL_H := 5.6
const EAVE_Z := Vector2(-8.0, 6.0)
const RIDGE_Z := -1.0
const EAVE_Y := 6.0
const RIDGE_Y := 7.2
const END_X := 30.8
const SHEET := 0.98
const VALANCE := 0.46
const PLANK := 0.24

const IRON := Color(0.19, 0.30, 0.24)
const IRON_DARK := Color(0.13, 0.19, 0.16)
const ZINC := Color(0.47, 0.48, 0.46)
const RUST := Color(0.42, 0.23, 0.13)
const PALE := Color(0.72, 0.68, 0.56)
const LAMP_X := [-18.0, -6.0, 6.0, 18.0]
const LAMP_COLOR := Color(1.0, 0.82, 0.60)
## Maletes i baguls: [x, z, gir, llavor].
const LUGGAGE := [[-13.0, -5.6, 0.3, 1], [9.0, -2.6, -0.5, 2], [21.0, -5.4, 1.2, 3], [-24.8, 2.4, 0.1, 4]]
const LEATHER: Array[Color] = [Color(0.36, 0.20, 0.11), Color(0.24, 0.15, 0.10), Color(0.46, 0.33, 0.20), Color(0.20, 0.26, 0.24)]

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1903


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "MarquesinaAnden"
	parent.add_child(root)
	var mesh = MESH.new(root, "Marquesina", MATERIALS.pieces())
	_columns(root, mesh)
	await _b.respira()
	_frame(mesh)
	await _b.respira()
	_roof(mesh)
	await _b.respira()
	_valance(mesh)
	await _b.respira()
	_lamps(root, mesh)
	await _b.respira()
	_furniture(root, mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	_props(root)
	await _b.respira()


static func roof_y(z: float) -> float:
	if z <= RIDGE_Z:
		return lerpf(EAVE_Y, RIDGE_Y, inverse_lerp(EAVE_Z.x, RIDGE_Z, z))
	return lerpf(RIDGE_Y, EAVE_Y, inverse_lerp(RIDGE_Z, EAVE_Z.y, z))


func _columns(root: Node3D, mesh) -> void:
	for x: float in COLUMNS_X:
		for z: float in COL_Z:
			var p := Vector3(x, 0.0, z)
			mesh.box(&"formigo", p + Vector3.UP * 0.13, Vector3(0.74, 0.40, 0.74), Color(0.52, 0.49, 0.43))
			STONE.lathe(mesh, &"xapa", p, [[0.30, 0.30], [0.30, 0.44], [0.20, 0.52], [0.21, 1.10], [0.25, 1.16], [0.25, 1.24], [0.15, 1.34],
				[0.12, 4.30], [0.18, 4.36], [0.18, 4.46], [0.13, 4.54], [0.15, 4.95], [0.27, 5.20], [0.27, 5.32]], IRON, 12)
			# Estries del fust.
			for k in 8:
				var a := TAU * k / 8.0
				mesh.rod(&"metall", p + Vector3(cos(a) * 0.146, 1.40, sin(a) * 0.146), p + Vector3(cos(a) * 0.118, 4.28, sin(a) * 0.118), 0.018, IRON_DARK, 3)
			for dir: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
				_bracket(mesh, p + Vector3.UP * 4.42, dir)
			_b.add_collision_box(root, Vector3(0.55, COL_H, 0.55), p + Vector3.UP * COL_H * 0.5, 0.0, "ColisioColumnaMarquesina")


## Mènsula de quart de cercle amb una anella al carcanyol.
static func _bracket(mesh, foot: Vector3, dir: Vector3) -> void:
	var reach := 1.18
	var prev := foot + dir * 0.13
	for i in 7:
		var a := PI * 0.5 * (i + 1) / 7.0
		var next := foot + dir * (0.13 + reach * (1.0 - cos(a))) + Vector3.UP * reach * sin(a) * 0.95
		mesh.rod(&"metall", prev, next, 0.034, IRON, 5)
		prev = next
	var c := foot + dir * 0.42 + Vector3.UP * 0.80
	for i in 10:
		var a := TAU * i / 10.0
		var b := TAU * (i + 1) / 10.0
		mesh.rod(&"metall", c + (dir * cos(a) + Vector3.UP * sin(a)) * 0.20, c + (dir * cos(b) + Vector3.UP * sin(b)) * 0.20, 0.018, IRON_DARK, 4)


func _frame(mesh) -> void:
	for z: float in COL_Z:
		SCRAP.truss(mesh, Vector3(-END_X, 5.36, z), Vector3(END_X, 5.36, z), 0.46, IRON)
	for x: float in COLUMNS_X:
		var tie := Vector3(x, COL_H - 0.02, 0.0)
		mesh.rod(&"xapa", tie + Vector3(0, 0, EAVE_Z.x), tie + Vector3(0, 0, EAVE_Z.y), 0.045, IRON, 6)
		for half: Array in [[EAVE_Z.x, RIDGE_Z], [EAVE_Z.y, RIDGE_Z]]:
			mesh.rod(&"xapa", Vector3(x, EAVE_Y - 0.14, half[0]), Vector3(x, RIDGE_Y - 0.14, half[1]), 0.05, IRON, 6)
			for t: float in [0.35, 0.68]:
				var z := lerpf(half[0], half[1], t)
				mesh.rod(&"metall", Vector3(x, COL_H, z), Vector3(x, roof_y(z) - 0.14, z), 0.022, IRON_DARK, 4)
				mesh.rod(&"metall", Vector3(x, COL_H, z), Vector3(x, roof_y(lerpf(z, half[1], 0.45)) - 0.14, lerpf(z, half[1], 0.45)), 0.018, IRON_DARK, 4)
		mesh.rod(&"xapa", Vector3(x, COL_H, RIDGE_Z), Vector3(x, RIDGE_Y - 0.12, RIDGE_Z), 0.04, IRON, 5)
	for z: float in [-7.9, -5.6, -3.3, -1.0, 1.3, 3.6, 5.9]:
		mesh.box(&"xapa", Vector3(0.0, roof_y(z) - 0.075, z), Vector3(END_X * 2.0 - 0.06, 0.09, 0.07), IRON_DARK)


## Xapa ondulada per fulls. Cada tram perd els que diu `_missing`, i una filera és de vidre.
func _roof(mesh) -> void:
	var count := roundi(END_X * 2.0 / SHEET)
	var w := END_X * 2.0 / count
	for side in 2:
		var eave := EAVE_Z.x - 0.12 if side == 0 else EAVE_Z.y + 0.12
		var run := Vector3(0.0, EAVE_Y - RIDGE_Y, eave - RIDGE_Z)
		for i in count:
			var x0 := -END_X + w * i
			for row in 2:
				var lift := Vector3.UP * (0.012 * float(i % 2) + (0.0 if row == 1 else 0.035))
				if _missing(x0 + w * 0.5, side, row):
					continue
				var from := Vector3(x0, RIDGE_Y, RIDGE_Z) + run * 0.5 * row + lift
				var a := from if side == 0 else from + Vector3.RIGHT * w
				var b := from + Vector3.RIGHT * w if side == 0 else from
				if i % 6 == 3:
					for turn: Array in [[a, b], [b, a]]:
						mesh.quad(&"vidre", turn[0], turn[1], turn[1] + run * 0.5, turn[0] + run * 0.5, Color.WHITE)
					continue
				var tone := ZINC.lerp(RUST, clampf(_rng.randf() * 1.3 - 0.35, 0.0, 0.85)).darkened(_rng.randf() * 0.12)
				SCRAP.sheet(mesh, a, b, run * (0.5 if row == 1 else 0.53), tone)
	mesh.rod(&"xapa", Vector3(-END_X, RIDGE_Y + 0.05, RIDGE_Z), Vector3(END_X, RIDGE_Y + 0.05, RIDGE_Z), 0.09, ZINC.darkened(0.2), 7)


## Dos forats grans, on hi va caure alguna cosa, i fulls solts que falten.
func _missing(x: float, side: int, row: int) -> bool:
	var loose := _rng.randf() < 0.07
	if side == 1 and x > -5.5 and x < 3.5:
		return row == 1 or x > -3.0
	if side == 0 and x > 13.5 and x < 19.0:
		return row == 0 or x < 17.0
	return loose


## Faldó de posts retallats a les dues vores llargues i als capçals.
func _valance(mesh) -> void:
	for z: float in [EAVE_Z.x - 0.10, EAVE_Z.y + 0.10]:
		var count := roundi(END_X * 2.0 / PLANK)
		for i in count:
			if _rng.randf() < 0.10:
				continue
			_plank(mesh, Vector3(-END_X + PLANK * (i + 0.5), EAVE_Y - 0.02, z), Vector3.RIGHT, VALANCE * (1.0 if i % 2 == 0 else 0.86))
		mesh.box(&"xapa", Vector3(0.0, EAVE_Y - 0.06, z), Vector3(END_X * 2.0, 0.12, 0.09), IRON)
	for x: float in [-END_X, END_X]:
		var count := roundi((EAVE_Z.y - EAVE_Z.x) / PLANK)
		for i in count:
			var z := EAVE_Z.x + PLANK * (i + 0.5)
			if _rng.randf() > 0.12:
				_plank(mesh, Vector3(x, roof_y(z) - 0.02, z), Vector3.BACK, VALANCE + 0.10)


static func _plank(mesh, top: Vector3, along: Vector3, h: float) -> void:
	var hw := along * (PLANK * 0.5 - 0.012)
	var low := top + Vector3.DOWN * h
	var tip := low + Vector3.DOWN * 0.11
	mesh.quad(&"tela", low - hw, low + hw, top + hw, top - hw, PALE)
	mesh.quad(&"tela", tip, tip, low + hw, low - hw, PALE.darkened(0.08), Vector2.ZERO, Vector2.ONE, Vector2.ZERO, along.cross(Vector3.UP))


func _lamps(root: Node3D, mesh) -> void:
	for i in LAMP_X.size():
		var p := Vector3(LAMP_X[i], 0.0, -1.6)
		mesh.rod(&"metall", p + Vector3.UP * COL_H, p + Vector3.UP * 5.02, 0.022, IRON_DARK, 5)
		STONE.lathe(mesh, &"xapa", p, [[0.52, 4.72], [0.50, 4.76], [0.34, 4.86], [0.10, 4.93], [0.08, 5.06], [0.004, 5.07]], IRON_DARK, 16)
		STONE.lathe(mesh, &"obra", p, [[0.09, 4.92], [0.33, 4.845], [0.50, 4.745]], Color(0.80, 0.78, 0.70), 16)
		STONE.lathe(mesh, &"llum", p, [[0.004, 4.68], [0.08, 4.74], [0.06, 4.86]], Color.WHITE, 10)
		var light := FLICKER_OMNI.new()
		light.name = "LlumMarquesina%d" % i
		light.position = p + Vector3.UP * 4.55
		light.light_color = LAMP_COLOR
		light.light_energy = 2.2
		light.omni_range = 13.0
		light.shadow_enabled = i == 1
		light.shadow_blur = 1.8
		light.base_energy = 2.2
		light.flicker_speed = 0.9
		light.min_factor = 0.86
		light.seed_offset = float(i) * 1.3
		root.add_child(light)
		_b.night_lights.append({"light": light, "energy": 2.2, "range": 13.0})


func _furniture(root: Node3D, mesh) -> void:
	# Rellotge penjat, amb una esfera cap a cada capçal de l'andana.
	var c := Vector3(0.0, 4.55, 1.2)
	mesh.rod(&"metall", c + Vector3.UP * 0.6, Vector3(c.x, 5.98, c.z), 0.03, IRON_DARK, 6)
	for x: float in [1.0, -1.0]:
		BUILDING.clock(mesh, c + Vector3.RIGHT * x * 0.05, Basis(Vector3(0, 0, -x), Vector3.UP, Vector3(x, 0, 0)), 0.46)
	for x: float in [-13.0, 13.0]:
		SIGNS.blade(root, mesh, "VÍA 1", Vector3(x, 4.65, 4.0), Basis.IDENTITY, 0.80)
		SIGNS.blade(root, mesh, "VÍA 2", Vector3(x, 3.75, 4.0), Basis.IDENTITY, 0.80)
		mesh.rod(&"metall", Vector3(x, 5.05, 4.0), Vector3(x, 5.38, 4.0), 0.02, IRON_DARK, 5)
	# Nom de l'estació sobre dos peus de ferro.
	for x: float in [-11.6, 11.6]:
		for s: float in [-1.0, 1.0]:
			var foot := Vector3(x + s * 1.75, 0.0, 6.0)
			mesh.rod(&"xapa", foot, foot + Vector3.UP * 2.75, 0.05, IRON, 7)
			STONE.lathe(mesh, &"xapa", foot + Vector3.UP * 2.75, [[0.07, 0.0], [0.10, 0.07], [0.004, 0.16]], IRON, 7)
			_b.add_collision_box(root, Vector3(0.2, 2.7, 0.2), foot + Vector3.UP * 1.35, 0.0, "ColisioPeuRetol")
		for n: float in [1.0, -1.0]:
			SIGNS.place(root, mesh if n > 0.0 else null, "MURCIA DEL CARMEN", Vector3(x, 2.28, 6.0), Basis(Vector3.UP, 0.0 if n > 0.0 else PI), 3.3, 0.07)
	for item: Array in LUGGAGE:
		_luggage(root, mesh, Vector3(item[0], 0.0, item[1]), item[2], item[3])


## Pila de maletes i un bagul, amb cantoneres i nanses.
func _luggage(root: Node3D, mesh, pos: Vector3, turn: float, index: int) -> void:
	var basis := Basis(Vector3.UP, turn)
	var y := 0.0
	for k in 3:
		var size := Vector3(1.05 - 0.17 * k, 0.50 if k == 0 else 0.24, 0.58 - 0.05 * k)
		var tilt := basis * Basis(Vector3.UP, 0.22 * (k * ((index % 2) * 2 - 1)))
		var c := pos + Vector3.UP * (y + size.y * 0.5)
		var tone: Color = LEATHER[(index + k) % LEATHER.size()]
		mesh.box(&"obra", c, size, tone, tilt)
		for s: float in [-0.32, 0.32]:
			mesh.box(&"metall", c + tilt.x * size.x * s, Vector3(0.05, size.y + 0.02, size.z + 0.02), tone.darkened(0.4), tilt)
		mesh.box(&"metall", c + tilt.z * (size.z * 0.5 + 0.025), Vector3(0.20, 0.035, 0.04), tone.darkened(0.5), tilt)
		y += size.y + 0.002
	_b.add_collision_box(root, Vector3(1.0, 1.0, 0.6), pos + Vector3.UP * 0.5, turn, "ColisioEquipatge")


func _props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariAnden"
	root.add_child(node)
	for spec: Array in [["BancAndenA", -21.5, -4.0, 0.0], ["BancAndenB", -15.6, 1.4, 180.0], ["BancAndenC", 15.4, 1.8, 180.0], ["BancAndenD", 8.6, -5.6, 0.0]]:
		_b.raso("bench", Vector3(spec[1], PLATFORM_TOP, spec[2]), spec[3], 1.0, true, spec[0], node)
	_b.raso("trash_bin", Vector3(-10.4, PLATFORM_TOP, -5.4), 0.0, 1.0, false, "PapereraAnden", node)
	_b.raso("trash_bag", Vector3(-9.4, PLATFORM_TOP, -5.8), 20.0, 1.0, false, "BossesAnden", node)
	_b.raso("rubble", Vector3(-27.6, 0.0, 1.8), 25.0, 0.9, false, "RunaAnden", node)
	_b.raso("rubble", Vector3(23.0, 0.0, 2.2), -15.0, 0.9, false, "RunaAnden2", node)
	_b.raso("rubble", Vector3(-1.4, 0.0, 3.0), 60.0, 0.8, false, "RunaAnden3", node)
