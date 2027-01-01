extends RefCounted
## **Naus de La Estación 2.0**: els Talleres, de maó i coberta en dents de serra,
## oberts cap a l'andana i amb el banc de fabricació; i l'Almacén, amb pilastres,
## arcs rebaixats, ràfec de maó i moll de càrrega. Tots els rètols són en castellà.

const CRAFTING_BENCH_SCRIPT := preload("res://scripts/crafting_bench.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const SIGNS := preload("res://scripts/caos_signs.gd")

const BRICK := Color(0.42, 0.24, 0.13)
const BRICK_DARK := Color(0.35, 0.20, 0.11)
const TRIM := Color(0.74, 0.68, 0.56)
const STONE_GREY := Color(0.54, 0.50, 0.43)
const IRON := Color(0.19, 0.27, 0.23)
const ZINC := Color(0.46, 0.46, 0.44)
const RUST := Color(0.42, 0.23, 0.13)
const DARK := Color(0.06, 0.055, 0.05)

## Talleres: [x0, x1] i [z0, z1] de l'interior.
const SHOP_X := Vector2(27.0, 41.2)
const SHOP_Z := Vector2(-14.4, -1.6)
const SHOP_WALL := 4.8
const SHOP_THICK := 0.45
const TEETH := 3
const TOOTH := 1.75
const BENCH_POS := Vector3(36.2, 0.0, -8.0)

const WAREHOUSE_CENTER := Vector3(28.0, 0.0, 37.5)
const WAREHOUSE_SIZE := Vector3(20.0, 7.2, 11.0)
const EAVE := 5.9
const RIDGE := 8.3
const WAREHOUSE_DOOR_POS := Vector3(28.0, 1.6, 31.84)
const DOCK := AABB(Vector3(15.7, 0.0, 33.5), Vector3(2.3, 0.9, 6.0))

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1889


## `root` és el node dels barris.
func build(root: Node3D) -> void:
	await _talleres(root)
	await _b.respira()
	await _almacen(root)
	await _b.respira()


# --- Talleres --------------------------------------------------------------------------

func _talleres(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "TalleresEstacion"
	root.add_child(node)
	var mesh = MESH.new(node, "Talleres", MATERIALS.pieces())
	var cx := (SHOP_X.x + SHOP_X.y) * 0.5
	var cz := (SHOP_Z.x + SHOP_Z.y) * 0.5
	var long := SHOP_X.y - SHOP_X.x
	var deep := SHOP_Z.y - SHOP_Z.x
	# Laterals: cara de fora amb pilastres i finestrals, cara de dins llisa.
	for s: float in [-1.0, 1.0]:
		var z := cz + s * deep * 0.5
		var f := STONE.frame(Vector3(cx, 0.0, z), Vector3(0.0, 0.0, s))
		STONE.wall(mesh, f, -long * 0.5, long * 0.5, -0.06, SHOP_WALL, &"maons", BRICK, 0.3)
		var inner := STONE.frame(Vector3(cx, 0.0, z - s * SHOP_THICK), Vector3(0.0, 0.0, -s))
		STONE.wall(mesh, inner, -long * 0.5, long * 0.5, -0.06, SHOP_WALL, &"maons", BRICK_DARK.lightened(0.10), 0.5)
		for i in 3:
			var x := (i - 1.0) * 4.6
			STONE.window(mesh, f, STONE.opening(x, 2.3, 1.55, 2.55, 0.42), 0.0, TRIM, IRON)
			await _b.respira()
			STONE.fill(mesh, &"vidre", inner, STONE.opening(-x, 2.3, 1.55, 2.55, 0.42), 0.02, Color.WHITE)
			await _b.respira()
			STONE.trail(mesh, &"metall", inner, STONE.opening(-x, 2.3, 1.55, 2.55, 0.42), 0.10, -0.03, 0.05, IRON)
			await _b.respira()
		for i in 4:
			STONE.pier(mesh, f, (i - 1.5) * 4.55, -0.06, SHOP_WALL - 0.02, 0.52, 0.17, &"maons", BRICK_DARK)
			await _b.respira()
		STONE.sweep(mesh, &"obra", f, STONE.straight(-long * 0.5 + 0.02, long * 0.5 - 0.02), SHOP_WALL - 0.10, STONE.cornice(0.34, 0.26), TRIM)
		await _b.respira()
		mesh.box(&"obra", Vector3(cx, SHOP_WALL + 0.22, z - s * SHOP_THICK * 0.5), Vector3(long - 0.05, 0.10, SHOP_THICK + 0.05), TRIM)
		# Cap del mur a la boca de la nau.
		mesh.box(&"formigo", Vector3(SHOP_X.x - 0.04, SHOP_WALL * 0.5, z - s * SHOP_THICK * 0.5), Vector3(0.40, SHOP_WALL + 0.06, SHOP_THICK + 0.12), STONE_GREY)
		_b.add_collision_box(node, Vector3(long, SHOP_WALL, SHOP_THICK + 0.1), Vector3(cx, SHOP_WALL * 0.5, z - s * SHOP_THICK * 0.5), 0.0, "ColisioLateralTallers")
	var back := STONE.frame(Vector3(SHOP_X.y - 0.25, 0.0, cz), Vector3.LEFT)
	STONE.wall(mesh, back, -deep * 0.5, deep * 0.5, -0.06, SHOP_WALL + TOOTH, &"maons", BRICK_DARK.lightened(0.10), 0.7)
	STONE.wall(mesh, STONE.frame(Vector3(SHOP_X.y, 0.0, cz), Vector3.RIGHT), -deep * 0.5, deep * 0.5, -0.06, SHOP_WALL + TOOTH, &"maons", BRICK, 0.2)
	_b.add_collision_box(node, Vector3(0.5, SHOP_WALL, deep), Vector3(SHOP_X.y - 0.1, SHOP_WALL * 0.5, cz), 0.0, "ColisioFonsTallers")
	_iron_frame(node, mesh, cz, deep)
	await _b.respira()
	_saw_roof(mesh, cx, long, deep)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	_b.add_sign("TALLERES", Vector3(SHOP_X.x - 0.34, 4.62, cz), -90.0, 40, Color(0.92, 0.86, 0.72), node)
	_workshop(node)
	await _b.respira()


## Columnes de fosa, jàssera de la boca i encavallades.
func _iron_frame(node: Node3D, mesh, cz: float, deep: float) -> void:
	for x: float in [SHOP_X.x + 0.25, 34.0]:
		for z: float in [cz - deep / 6.0, cz + deep / 6.0]:
			STONE.lathe(mesh, &"xapa", Vector3(x, 0.0, z), [[0.24, -0.02], [0.24, 0.16], [0.15, 0.24], [0.17, 0.80], [0.12, 0.88], [0.10, 3.9], [0.17, 3.98], [0.14, 4.08], [0.24, 4.34]], IRON, 12)
			_b.add_collision_box(node, Vector3(0.42, 4.5, 0.42), Vector3(x, 2.25, z), 0.0, "ColisioPilarTallers")
	for x: float in [SHOP_X.x + 0.25, 34.0]:
		for y: float in [4.36, 4.88]:
			mesh.box(&"xapa", Vector3(x, y, cz), Vector3(0.28, 0.07, deep - SHOP_THICK * 2.0), IRON)
		mesh.box(&"xapa", Vector3(x, 4.62, cz), Vector3(0.05, 0.46, deep - SHOP_THICK * 2.0 + 0.04), IRON.darkened(0.15))
	for i in TEETH - 1:
		var z := SHOP_Z.x + deep * (i + 1) / TEETH
		SCRAP.truss(mesh, Vector3(SHOP_X.x + 0.4, 4.40, z), Vector3(SHOP_X.y - 0.3, 4.40, z), 0.42, IRON)
	# Politja i corretja del vell arbre de transmissió.
	mesh.rod(&"metall", Vector3(SHOP_X.x + 0.6, 4.14, cz + 1.3), Vector3(SHOP_X.y - 0.3, 4.14, cz + 1.3), 0.045, RUST, 8)
	for x: float in [30.6, 37.4]:
		STONE.spin(mesh, &"metall", Vector3(x, 4.14, cz + 1.3), Vector3.RIGHT, [[0.10, -0.08], [0.42, -0.07], [0.42, 0.07], [0.10, 0.08]], RUST.darkened(0.2), 18)


## Tres dents: vidre al nord i xapa al sud.
func _saw_roof(mesh, cx: float, long: float, deep: float) -> void:
	var step := deep / TEETH
	var y0 := SHOP_WALL + 0.16
	var x0 := cx - long * 0.5 - 0.35
	var x1 := cx + long * 0.5 + 0.10
	for t in TEETH:
		var z0 := SHOP_Z.x + step * t
		var z1 := z0 + step
		var top := y0 + TOOTH
		# Vidriera amb muntants; uns quants vidres ja no hi són.
		var panes := 14
		for i in panes:
			var a := lerpf(x0 + 0.1, x1 - 0.1, float(i) / panes)
			var b := lerpf(x0 + 0.1, x1 - 0.1, float(i + 1) / panes)
			mesh.box(&"metall", Vector3(a, y0 + TOOTH * 0.5, z0 + 0.10), Vector3(0.06, TOOTH - 0.06, 0.09), IRON)
			if _rng.randf() < 0.22:
				continue
			mesh.quad(&"vidre", Vector3(b, y0 + 0.1, z0 + 0.10), Vector3(a, y0 + 0.1, z0 + 0.10), Vector3(a, top - 0.08, z0 + 0.10), Vector3(b, top - 0.08, z0 + 0.10), Color.WHITE)
			mesh.quad(&"vidre", Vector3(a, y0 + 0.1, z0 + 0.09), Vector3(b, y0 + 0.1, z0 + 0.09), Vector3(b, top - 0.08, z0 + 0.09), Vector3(a, top - 0.08, z0 + 0.09), Color.WHITE)
		for y: float in [y0 + 0.05, y0 + TOOTH * 0.52, top - 0.05]:
			mesh.box(&"metall", Vector3((x0 + x1) * 0.5, y, z0 + 0.10), Vector3(x1 - x0, 0.10 if y != y0 + TOOTH * 0.52 else 0.05, 0.13), IRON)
		# Vessant de xapa.
		var cols := 16
		var w := (x1 - x0) / cols
		for i in cols:
			if (t * 5 + i * 3) % 23 == 7:
				continue
			var from := Vector3(x0 + w * i, top + 0.05 + 0.012 * (i % 2), z0 - 0.06)
			SCRAP.sheet(mesh, from, from + Vector3.RIGHT * w, Vector3(0.0, -TOOTH - 0.02, step + 0.02), ZINC.lerp(RUST, clampf(_rng.randf() * 1.2 - 0.3, 0.0, 0.8)))
		# Tester de maó a la boca i al fons.
		for x: float in [SHOP_X.x + 0.02, SHOP_X.y]:
			for n: float in [-1.0, 1.0]:
				var f := STONE.frame(Vector3(x, 0.0, (z0 + z1) * 0.5), Vector3(n, 0.0, 0.0))
				var half := step * 0.5 - 0.04
				# De ponent, el sud queda a la dreta; de llevant, a l'esquerra.
				STONE._skin(mesh, f, [Vector3(-half, y0 - 0.02, 0.0), Vector3(half, y0 - 0.02, 0.0), Vector3(half, (y0 if n < 0.0 else top) - 0.01, 0.0), Vector3(-half, (top if n < 0.0 else y0) - 0.01, 0.0)], &"maons", BRICK, 0.3)


func _workshop(node: Node3D) -> void:
	# Banc de fabricació funcional, de cara a l'entrada.
	var bench = CRAFTING_BENCH_SCRIPT.new()
	bench.name = "BancFabricacioEstacion"
	bench.position = BENCH_POS
	bench.rotation.y = -PI * 0.5
	node.add_child(bench)
	_b.factory("workbench", Vector3(39.6, 0.0, -10.6), 90.0, 0.9, true, "BancTaller", node)
	_b.factory("office_desk", Vector3(39.7, 0.0, -3.6), 90.0, 0.95, true, "EscriptoriTaller", node)
	_b.factory("pallet_crates", Vector3(29.6, 0.0, -12.0), 15.0, 1.0, true, "PaletTaller", node)
	_b.brutalist("storage_rack", Vector3(39.8, 0.0, -6.6), 90.0, 1.0, true, "PrestatgeTaller", node)
	_b.brutalist("generator", Vector3(30.0, 0.0, -3.6), 20.0, 0.9, true, "GeneradorTaller", node)
	_b.raso("barrel", Vector3(32.6, 0.0, -4.0), 0.0, 1.0, true, "BarrilTaller", node)
	_b.raso("crate", Vector3(38.2, 0.0, -12.8), 18.0, 0.95, true, "CaixaTaller", node)
	_b.factory("hand_truck", Vector3(29.0, 0.0, -6.2), 115.0, 1.0, true, "CarretoTaller", node)
	var lamp := OmniLight3D.new()
	lamp.name = "LlumTallers"
	lamp.position = Vector3(34.0, 4.0, -8.0)
	lamp.light_color = Color(1.0, 0.86, 0.66)
	lamp.light_energy = 2.6
	lamp.omni_range = 14.0
	lamp.shadow_enabled = true
	lamp.shadow_blur = 1.6
	DistrictShadows.limit_light(lamp)
	node.add_child(lamp)
	_b.night_lights.append({"light": lamp, "energy": 2.6, "range": 14.0})


# --- Almacén ---------------------------------------------------------------------------

func _almacen(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "AlmacenExterior"
	root.add_child(node)
	var mesh = MESH.new(node, "Almacen", MATERIALS.pieces())
	var c := WAREHOUSE_CENTER
	var hx := WAREHOUSE_SIZE.x * 0.5
	var hz := WAREHOUSE_SIZE.z * 0.5
	for s: float in [-1.0, 1.0]:
		_long_side(node, mesh, STONE.frame(c + Vector3(0.0, 0.0, s * hz), Vector3(0.0, 0.0, s)), hx, s < 0.0)
		await _b.respira()
		_gable(node, mesh, STONE.frame(c + Vector3(s * hx, 0.0, 0.0), Vector3(s, 0.0, 0.0)), hz, s < 0.0)
		await _b.respira()
	_roof(mesh, c, hx, hz)
	await _b.respira()
	_dock(node, mesh)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	_b.add_collision_box(node, WAREHOUSE_SIZE, c + Vector3.UP * WAREHOUSE_SIZE.y * 0.5, 0.0, "ColisioAlmacenExterior")
	var door = DOOR_SCRIPT.new()
	door.name = "PortaAlmacen"
	door.width = 2.8
	door.height = 3.2
	door.position = WAREHOUSE_DOOR_POS
	door.panel_material = _b.mat("rust")
	door.metal_door = true
	door.scene_path = SceneTransitionsScript.scene_path("caos_almacen")
	door.transition_title = "ALMACÉN DE LA ESTACIÓN"
	door.arrival_id = &"caos_almacen_from_estacion"
	door.prompt_text = "Entrar a l'Almacén [E]"
	node.add_child(door)
	_b.raso("crate", Vector3(22.2, 0.0, 30.9), 15.0, 0.95, true, "CaixaAlmacenA", node)
	_b.raso("crate", Vector3(23.5, 0.0, 30.7), -18.0, 0.9, true, "CaixaAlmacenB", node)
	_b.raso("barrel", Vector3(20.8, 0.0, 30.9), 0.0, 1.0, true, "BarrilAlmacen", node)
	_b.factory("pallet_crates", Vector3(34.4, 0.0, 30.8), 5.0, 1.0, true, "PaletAlmacen", node)


func _long_side(node: Node3D, mesh, f: Transform3D, half: float, front: bool) -> void:
	STONE.wall(mesh, f, -half, half, -0.06, EAVE, &"maons", BRICK, 0.35)
	for i in 6:
		var x := lerpf(-half + 0.33, half - 0.33, i / 5.0)
		STONE.pier(mesh, f, x, -0.06, EAVE - 0.40, 0.62, 0.26, &"maons", BRICK_DARK)
	for part: Array in ([[-half - 0.02, -1.95], [1.95, half + 0.02]] if front else [[-half - 0.02, half + 0.02]]):
		STONE.sweep(mesh, &"obra", f, STONE.straight(part[0], part[1]), -0.05, STONE.band(0.95, 0.30), STONE_GREY)
	# Ràfec de maó: permòdols en dues filades.
	for k in 52:
		STONE.box(mesh, &"obra", f, Vector3(lerpf(-half + 0.14, half - 0.14, k / 51.0), EAVE - 0.30, 0.10), Vector3(0.17, 0.24, 0.30), BRICK_DARK)
	STONE.box(mesh, &"obra", f, Vector3(0.0, EAVE - 0.10, 0.10), Vector3(half * 2.0 + 0.02, 0.17, 0.44), TRIM)
	for i in 5:
		var x := (i - 2.0) * (half * 2.0 - 0.66) / 5.0
		if front and i == 2:
			continue
		if not front:
			STONE.window(mesh, f, STONE.opening(x, 1.7, 2.6, 1.9, 0.30), 0.0, TRIM, IRON)
			continue
		# Portes de càrrega tancades, amb arc rebaixat i finestra alta.
		var path := STONE.opening(x, 2.3, 0.90, 2.45, 0.32)
		STONE.fill(mesh, &"obra", f, path, 0.02, RUST.darkened(0.35))
		STONE.trail(mesh, &"obra", f, path, 0.26, -0.06, 0.13, TRIM)
		for k in 9:
			STONE.box(mesh, &"metall", f, Vector3(x + 0.25 * (k - 4), 2.03, 0.035), Vector3(0.20, 2.14, 0.04), IRON.darkened(0.06 * (k % 3)))
		STONE.window(mesh, f, STONE.opening(x, 1.7, 3.95, 1.05, 0.22), 0.0, TRIM, IRON)
	if front:
		_entrance(node, mesh, f)


func _entrance(node: Node3D, mesh, f: Transform3D) -> void:
	var path := STONE.opening(0.0, 3.1, -0.04, 3.44, 0.0)
	STONE.fill(mesh, &"obra", f, path, 0.03, DARK)
	for s: float in [-1.0, 1.0]:
		STONE.box(mesh, &"formigo", f, Vector3(s * 1.74, 1.85, 0.14), Vector3(0.40, 3.80, 0.44), TRIM)
	STONE.box(mesh, &"formigo", f, Vector3(0.0, 3.62, 0.14), Vector3(3.10, 0.34, 0.42), TRIM)
	# Marquesina de xapa amb tornapuntes.
	for x: float in [-4.6, -2.3, 2.3, 4.6]:
		mesh.rod(&"metall", f * Vector3(x, 3.30, 0.05), f * Vector3(x, 4.02, 1.70), 0.035, IRON, 6)
		mesh.rod(&"metall", f * Vector3(x, 4.42, 0.05), f * Vector3(x, 4.02, 1.95), 0.035, IRON, 6)
	for i in 10:
		var x := -4.9 + 0.98 * i
		if i == 7:
			continue
		SCRAP.sheet(mesh, f * Vector3(x, 4.50 + 0.012 * (i % 2), 0.02), f * Vector3(x + 0.98, 4.50 + 0.012 * (i % 2), 0.02), f.basis * Vector3(0.0, -0.44, 2.05), ZINC.lerp(RUST, _rng.randf() * 0.7))
	_b.add_sign("ALMACÉN", f * Vector3(0.0, 5.12, 0.20), 180.0, 44, Color(0.94, 0.88, 0.72), node)
	for s: float in [-1.0, 1.0]:
		var c := f * Vector3(s * 3.3, 3.02, 0.42)
		mesh.rod(&"metall", f * Vector3(s * 3.3, 3.12, 0.02), c + Vector3.UP * 0.16, 0.022, IRON, 5)
		STONE.lathe(mesh, &"xapa", c, [[0.24, 0.0], [0.23, 0.03], [0.09, 0.13], [0.06, 0.22], [0.004, 0.23]], IRON, 12)
		STONE.lathe(mesh, &"llum", c + Vector3.DOWN * 0.08, [[0.004, 0.0], [0.07, 0.05], [0.06, 0.12]], Color.WHITE, 8)
		var lamp := OmniLight3D.new()
		lamp.name = "LlumMollAlmacen"
		lamp.position = f * Vector3(s * 3.3, 2.85, 0.9)
		lamp.light_color = Color(1.0, 0.74, 0.44)
		lamp.light_energy = 2.0
		lamp.omni_range = 9.0
		lamp.shadow_enabled = false
		node.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 2.0, "range": 9.0})


func _gable(node: Node3D, mesh, f: Transform3D, half: float, yard: bool) -> void:
	STONE.wall(mesh, f, -half, half, -0.06, EAVE, &"maons", BRICK, 0.62)
	for s: float in [-1.0, 1.0]:
		STONE._skin(mesh, f, [Vector3(minf(0.0, s * half), EAVE, 0.0), Vector3(maxf(0.0, s * half), EAVE, 0.0),
			Vector3(maxf(0.0, s * half), RIDGE if s < 0.0 else EAVE + 0.02, 0.0), Vector3(minf(0.0, s * half), RIDGE if s > 0.0 else EAVE + 0.02, 0.0)], &"maons", BRICK, 0.62)
		STONE.pier(mesh, f, s * (half - 0.33), -0.06, EAVE - 0.05, 0.62, 0.26, &"maons", BRICK_DARK)
	STONE.trail(mesh, &"obra", f, [Vector3(-half - 0.18, EAVE - 0.05, 0.0), Vector3(0.0, RIDGE - 0.02, 0.0), Vector3(half + 0.18, EAVE - 0.05, 0.0)], 0.24, -0.30, 0.20, TRIM)
	STONE.sweep(mesh, &"obra", f, STONE.straight(-half - 0.3, half + 0.3), -0.05, STONE.band(0.95, 0.30), STONE_GREY)
	var eye: Array = []
	for i in 21:
		var a := PI - TAU * i / 20.0
		eye.append(Vector3(cos(a) * 0.70, 6.55 + sin(a) * 0.70, 0.0))
	STONE.trail(mesh, &"obra", f, eye, 0.20, -0.05, 0.14, TRIM)
	STONE.spin(mesh, &"vidre", f * Vector3(0.0, 6.55, 0.0), f.basis.z, [[0.70, 0.02], [0.002, 0.021]], Color.WHITE, 20)
	for k in 2:
		STONE.box(mesh, &"metall", f, Vector3(0.0, 6.55, 0.05), Vector3(1.38, 0.05, 0.05) if k == 0 else Vector3(0.05, 1.38, 0.052), IRON)
	SIGNS.place(node, mesh, "FERROCARRILES DE LEVANTE", f * Vector3(0.0, 5.15, 0.05), f.basis, 6.2, 0.06)
	if yard:
		var path := STONE.opening(-0.6, 2.4, 0.90, 2.7, 0.35)
		STONE.fill(mesh, &"obra", f, path, 0.02, DARK)
		STONE.trail(mesh, &"obra", f, path, 0.26, -0.06, 0.13, TRIM)
		for k in 9:
			STONE.box(mesh, &"metall", f, Vector3(-0.6 + 0.26 * (k - 4), 2.10, 0.035), Vector3(0.21, 2.30, 0.04), IRON.darkened(0.05 * (k % 3)))
		SIGNS.place(node, mesh, "TRAVESÍA DEL MUELLE", f * Vector3(3.6, 3.6, 0.05), f.basis, 1.3, 0.05)
	else:
		for s: float in [-1.0, 1.0]:
			STONE.window(mesh, f, STONE.opening(s * 2.4, 1.7, 2.3, 2.0, 0.30), 0.0, TRIM, IRON)


func _roof(mesh, c: Vector3, hx: float, hz: float) -> void:
	var cols := 21
	var w := (hx * 2.0 + 0.7) / cols
	for s: float in [-1.0, 1.0]:
		for i in cols:
			var tone := ZINC.lerp(RUST, clampf(_rng.randf() * 1.3 - 0.25, 0.0, 0.9))
			var x0 := c.x - hx - 0.35 + w * i
			var a := Vector3(x0, RIDGE + 0.26 + 0.012 * (i % 2), c.z)
			var b := a + Vector3.RIGHT * w
			SCRAP.sheet(mesh, a if s > 0.0 else b, b if s > 0.0 else a, Vector3(0.0, EAVE - RIDGE - 0.10, s * (hz + 0.42)), tone)
	mesh.rod(&"xapa", c + Vector3(-hx - 0.35, RIDGE + 0.30, 0.0), c + Vector3(hx + 0.35, RIDGE + 0.30, 0.0), 0.10, ZINC.darkened(0.2), 7)
	for k in 3:
		var p := c + Vector3((k - 1.0) * 6.0, RIDGE + 0.30, 0.0)
		STONE.lathe(mesh, &"xapa", p, [[0.20, 0.0], [0.20, 0.42], [0.40, 0.50], [0.40, 0.58], [0.004, 0.86]], ZINC.lerp(RUST, 0.4), 12)


## Moll de càrrega de pedra amb la vora de ferro i quatre esglaons.
func _dock(node: Node3D, mesh) -> void:
	var c := DOCK.get_center()
	# Malla pròpia: les caixes del moll no han de topar amb la caixa de tota la nau.
	mesh = MESH.new(node, "Moll", MATERIALS.pieces())
	mesh.box(&"obra", c + Vector3.DOWN * 0.05, DOCK.size + Vector3(-0.04, 0.0, -0.04), STONE_GREY)
	mesh.box(&"formigo", Vector3(c.x - 0.02, DOCK.end.y - 0.02, c.z), Vector3(DOCK.size.x + 0.04, 0.14, DOCK.size.z + 0.06), STONE_GREY.lightened(0.10))
	mesh.box(&"metall", Vector3(DOCK.position.x - 0.05, DOCK.end.y - 0.02, c.z), Vector3(0.05, 0.12, DOCK.size.z), RUST)
	for k in 3:
		mesh.box(&"obra", Vector3(c.x, 0.10 + 0.10 * k, DOCK.position.z - 0.85 + 0.28 * k), Vector3(1.5 - 0.012 * k, 0.22 + 0.22 * k, 0.29), STONE_GREY.darkened(0.04 * k))
	mesh.commit()
	_b.add_collision_box(node, DOCK.size, c, 0.0, "ColisioMollAlmacen")
	_b.add_collision_box(node, Vector3(1.5, 0.7, 0.9), Vector3(c.x, 0.35, DOCK.position.z - 0.45), 0.0, "ColisioEsglaonsMoll")
	_b.raso("crate", Vector3(c.x + 0.3, DOCK.end.y + 0.05, 35.0), 8.0, 0.9, false, "CaixaMollA", node)
	_b.raso("barrel", Vector3(c.x + 0.4, DOCK.end.y + 0.05, 38.6), 0.0, 1.0, false, "BarrilMoll", node)
