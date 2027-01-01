extends RefCounted
## **Riu Segura** al sud d'El Casco Viejo: un fil d'aigua verda al fons d'un llit de
## grava, entre murs de carreu amb barana de ferro. El pont i la capella són a
## `caos_river_bridge.gd`.
##
## Els ampits tenen una col·lisió alta perquè ningú no caigui al llit, d'on no es
## pot sortir.

const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const BRIDGE := preload("res://scripts/caos_river_bridge.gd")
const PBR := preload("res://scripts/pbr_material_library.gd")
const WATER_SHADER := preload("res://shaders/river_water.gdshader")

## Marges del riu. El terreny del Casco s'atura aquí (`caos_casco_terrain.gd`).
const Z0 := 50.0
const Z1 := 78.0
const HALF_X := 260.0
const BED_Y := -4.4
const WATER_Y := -4.05
const PARAPET_HEIGHT := 1.05
const PARAPET_THICK := 0.45
const BARRIER_HEIGHT := 3.4
const BARRIER_HALF_X := 46.0

## El mur surt una mica del marge, per no compartir pla amb el terreny ni el pont.
const WALL_OUT := 0.05
const WALL_COLOR := Color(0.64, 0.57, 0.45)
const PALE := Color(0.74, 0.68, 0.56)
const MUD := Color(0.36, 0.31, 0.22)
## Ampit de pedra baix i barana de ferro al damunt, fins on arriba la vista.
const PLINTH := 0.42
const POST_EVERY := 4.0
const BAR_EVERY := 0.21
const RAIL_HALF_X := 62.0
const IRON := Color(0.13, 0.16, 0.14)
## Perfil del llit de nord a sud: [z, y].
const BED := [[50.1, -3.35], [53.5, -3.7], [59.5, -4.0], [62.2, -4.45], [71.6, -4.45], [73.6, -3.95], [77.9, -3.45]]
const WATER_Z := Vector2(60.4, 73.2)
## Canyissars: [x, z, radi].
const REEDS := [
	[-52.0, 60.4, 3.0], [-41.0, 73.4, 2.6], [-31.0, 60.0, 3.2], [-22.0, 59.0, 2.0], [-14.0, 74.0, 2.8], [-9.0, 60.2, 1.8],
	[9.6, 73.8, 2.0], [17.0, 59.6, 3.4], [25.0, 74.2, 2.4], [36.0, 73.6, 3.0], [44.0, 60.0, 2.8], [55.0, 74.0, 3.0],
]
const REED_DENSITY := 9.0
const REED_COLOR := Color(0.42, 0.43, 0.20)
const DRY_COLOR := Color(0.62, 0.50, 0.28)

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1741


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "RioSegura"
	parent.add_child(root)
	_channel(root)
	await _b.respira()
	_banks(root)
	await _b.respira()
	await BRIDGE.new(_b).build(root)
	await _b.respira()


func _channel(root: Node3D) -> void:
	var bed := PBR.make(&"forest_gravel")
	bed.uv1_world_triplanar = true
	var water := ShaderMaterial.new()
	water.shader = WATER_SHADER
	water.resource_name = "AiguaSegura"
	var mats := MATERIALS.pieces().duplicate()
	mats[&"grava"] = bed
	mats[&"aigua"] = water
	var mesh = MESH.new(root, "Llit", mats)
	for i in BED.size() - 1:
		var p: Array = BED[i]
		var q: Array = BED[i + 1]
		mesh.quad(&"grava", Vector3(-HALF_X, q[1], q[0]), Vector3(HALF_X, q[1], q[0]), Vector3(HALF_X, p[1], p[0]), Vector3(-HALF_X, p[1], p[0]), Color.WHITE)
	mesh.quad(&"aigua", Vector3(-HALF_X, WATER_Y, WATER_Z.y), Vector3(HALF_X, WATER_Y, WATER_Z.y), Vector3(HALF_X, WATER_Y, WATER_Z.x), Vector3(-HALF_X, WATER_Y, WATER_Z.x), Color.WHITE)
	# Pedres i un carro abandonat al llit.
	for i in 46:
		var z := _rng.randf_range(51.5, 60.0) if i % 2 == 0 else _rng.randf_range(73.4, 77.0)
		var size := Vector3(_rng.randf_range(0.2, 0.9), _rng.randf_range(0.2, 0.5), _rng.randf_range(0.2, 0.7))
		mesh.box(&"menut", Vector3(_rng.randf_range(-58.0, 58.0), bed_height(z) + size.y * 0.22, z), size, MUD.lightened(_rng.randf() * 0.25),
			Basis.from_euler(Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf() * TAU, _rng.randf_range(-0.4, 0.4))))
	for spec: Array in REEDS:
		_reeds(mesh, Vector2(spec[0], spec[1]), spec[2])
	mesh.commit()


## Alçada del llit a la cota `z`.
static func bed_height(z: float) -> float:
	for i in BED.size() - 1:
		if z <= float(BED[i + 1][0]):
			return lerpf(BED[i][1], BED[i + 1][1], clampf(inverse_lerp(float(BED[i][0]), float(BED[i + 1][0]), z), 0.0, 1.0))
	return BED[-1][1]


## Mata de canyes: fulles llargues que s'obren i algun plomall sec.
func _reeds(mesh, c: Vector2, radius: float) -> void:
	for i in int(radius * radius * REED_DENSITY):
		var a := _rng.randf() * TAU
		var r := radius * sqrt(_rng.randf())
		var x := c.x + cos(a) * r * 1.5
		var z := c.y + sin(a) * r * 0.55
		var foot := Vector3(x, bed_height(z) - 0.05, z)
		var h := _rng.randf_range(1.5, 3.1) * (1.0 - 0.3 * r / radius)
		var lean := Vector3(_rng.randf_range(-0.45, 0.45), 0.0, _rng.randf_range(-0.45, 0.45)) * h * 0.5
		var side := Vector3(cos(a), 0.0, -sin(a)) * _rng.randf_range(0.03, 0.055)
		var mid := foot + Vector3.UP * h * 0.6 + lean * 0.3
		var tip := foot + Vector3.UP * h + lean
		var color := (REED_COLOR if _rng.randf() < 0.7 else DRY_COLOR).darkened(_rng.randf() * 0.3)
		var up := Vector3.UP
		mesh.quad(&"tela", foot - side, foot + side, mid + side, mid - side, color.darkened(0.25), Vector2.ZERO, Vector2.ONE, Vector2.ZERO, up)
		mesh.quad(&"tela", mid - side, mid + side, tip + side * 0.1, tip - side * 0.1, color, Vector2.ZERO, Vector2.ONE, Vector2.ZERO, up)


func _banks(root: Node3D) -> void:
	var mesh = MESH.new(root, "Murs", MATERIALS.pieces())
	for side: float in [-1.0, 1.0]:
		var f := STONE.frame(Vector3(0.0, 0.0, Z0 + WALL_OUT if side < 0.0 else Z1 - WALL_OUT), Vector3(0.0, 0.0, -side))
		var edge_z := Z0 - PARAPET_THICK * 0.5 if side < 0.0 else Z1 + PARAPET_THICK * 0.5
		STONE.wall(mesh, f, -HALF_X, HALF_X, BED_Y, 0.02, &"carreu", WALL_COLOR, 0.2)
		STONE.box(mesh, &"obra", f, Vector3(0.0, -0.16, 0.06), Vector3(HALF_X * 2.0 - 0.04, 0.24, 0.24), PALE)
		# Contraforts i boques de claveguera al mur.
		for i in 15:
			var x := -56.0 + 8.0 * i
			if absf(x) < BRIDGE.HALF_WIDTH + 1.5:
				continue
			STONE.box(mesh, &"obra", f, Vector3(x, (BED_Y - 0.3) * 0.5, 0.16), Vector3(0.9, -BED_Y - 0.3, 0.44), WALL_COLOR.darkened(0.12))
			if i % 4 == 1:
				var mouth := STONE.opening(x + 4.0, 1.5, -3.5, 1.5, 0.75, 10)
				STONE.fill(mesh, &"obra", f, mouth, 0.02, Color(0.04, 0.04, 0.035))
				STONE.trail(mesh, &"obra", f, mouth, 0.26, -0.1, 0.20, PALE)
		for sx: float in [-1.0, 1.0]:
			_parapet(mesh, sx, edge_z)
			var reach := BARRIER_HALF_X - BRIDGE.HALF_WIDTH
			_b.add_collision_box(root, Vector3(reach, BARRIER_HEIGHT, PARAPET_THICK),
				Vector3(sx * (BRIDGE.HALF_WIDTH + reach * 0.5), BARRIER_HEIGHT * 0.5, edge_z), 0.0, "ColisioAmpitRiu")
	mesh.commit()


## Ampit de pedra, pilars i barana, del pont cap enfora.
func _parapet(mesh, sx: float, z: float) -> void:
	var x0 := BRIDGE.HALF_WIDTH + 0.10
	var f := STONE.frame(Vector3(0.0, 0.0, z), Vector3.BACK)
	var full := HALF_X - x0
	STONE.box(mesh, &"obra", f, Vector3(sx * (x0 + full * 0.5), PLINTH * 0.5 - 0.04, 0.0), Vector3(full, PLINTH + 0.08, PARAPET_THICK), WALL_COLOR)
	STONE.box(mesh, &"obra", f, Vector3(sx * (x0 + full * 0.5), PLINTH + 0.05, 0.0), Vector3(full - 0.02, 0.12, PARAPET_THICK + 0.12), PALE)
	rail(mesh, f, sx * x0, sx * RAIL_HALF_X, PLINTH + 0.09)


## Barana de ferro amb pilars de pedra entre dues cotes d'un marc.
static func rail(mesh, f: Transform3D, from: float, to: float, y: float) -> void:
	var length := absf(to - from)
	var posts := maxi(1, roundi(length / POST_EVERY))
	var top := PARAPET_HEIGHT + 0.06
	for i in posts + 1:
		var x := lerpf(from, to, float(i) / posts)
		STONE.box(mesh, &"obra", f, Vector3(x, y + 0.36, 0.0), Vector3(0.36, 0.76, 0.36), PALE)
		STONE.box(mesh, &"obra", f, Vector3(x, y + 0.78, 0.0), Vector3(0.46, 0.12, 0.46), PALE)
		if i == posts:
			break
		var next := lerpf(from, to, float(i + 1) / posts)
		var gap := absf(next - x) - 0.36
		var mid := (x + next) * 0.5
		for h: float in [y + 0.09, top]:
			STONE.box(mesh, &"metall", f, Vector3(mid, h, 0.0), Vector3(gap + 0.04, 0.05, 0.06), IRON)
		var bars := roundi(gap / BAR_EVERY)
		for k in bars:
			mesh.box(&"metall", f * Vector3(mid + gap * ((k + 0.5) / bars - 0.5), (y + top) * 0.5, 0.0), Vector3(0.022, top - y - 0.02, 0.022), IRON, f.basis, true)
