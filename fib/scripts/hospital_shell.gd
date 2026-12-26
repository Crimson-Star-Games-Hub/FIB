class_name HospitalShell
extends RefCounted
## Arquitectura Brutalista/Racionalista de l'Hospital Central: estructura de
## formigó vist, graella funcional, finestres de cinta, cel ras amb serveis
## exposats, sòcols de pintura hospitalària escrostonada i senyalització
## industrial. Substitueix l'antic estil Art Deco daurat de `game_world.gd`.

const FLOOR_SIZE := Vector2(64.0, 56.0)
const WALL_HEIGHT := 7.0
const DOOR_HEIGHT := 2.8
const HALF_X := 32.0
const HALF_Z := 28.0
const EXIT_GAP := Vector2(-7.2, -4.8)
const EXIT_DOOR_X := -6.0
const TILE_STEP := 2.0

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

# Gaps de les parets (coincideixen amb el plànol del mapa de l'hospital).
const GAP_X_WEST := [Vector2(-20.0, -15.0), Vector2(8.0, 12.0), Vector2(20.0, 24.0)]
## El buit de la porta de recepció sud acaba a la cara nord del mur z = 14
## (14,0 − 0,21): així la fulla oberta no s'encasta a la cantonada del mur.
const GAP_X_EAST := [Vector2(-22.0, -18.0), Vector2(-5.0, -1.0), Vector2(10.0, 13.79), Vector2(23.0, 26.0)]
## Obertura de terra a sostre a la paret x=8 per on la caixa dels ascensors
## (`HospitalCore`) s'allarga cap a l'ala est. Ha de coincidir amb ELEV_Z0..Z1.
const ELEVATOR_SHAFT_GAP := Vector2(0.5, 7.0)
const GAP_Z_SOUTH_WEST := [Vector2(-26.0, -22.0)]
const GAP_Z_SOUTH_EAST := [Vector2(12.0, 16.0)]
const GAP_Z_NORTH_WEST := [Vector2(-24.0, -20.0)]
const GAP_Z_NORTH_EAST := [Vector2(16.0, 20.0)]
const GAP_X_ROOM := [Vector2(18.0, 22.0)]
## Tram del passamans del sòcol oest on hi ha el banc del passadís: el rail
## s'interromp perquè no travessi el respatller.
const CORRIDOR_BENCH_RAIL_GAPS := [Vector2(13.6, 16.4)]
## Finestreta de la farmàcia al mur x = 20, oberta de terra a dalt del taulell:
## (z0, z1, y0, y1). El buit coincideix amb l'interior del marc de
## `HospitalGroundFloor._build_pharmacy`, i la persiana metàl·lica el tapa per
## la cara de la sala d'espera.
const PHARMACY_WINDOW_GAP := Vector4(15.05, 16.95, 0.93, 2.18)

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()

# Paleta procedural (PBR CC0 d'AmbientCG + MaterialFactory per a vidres/llums).
var _concrete_mat: StandardMaterial3D
var _concrete_light_mat: StandardMaterial3D
var _concrete_dark_mat: StandardMaterial3D
var _paint_white_mat: StandardMaterial3D
var _paint_green_mat: StandardMaterial3D
var _plywood_mat: StandardMaterial3D
var _rust_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _steel_dark_mat: StandardMaterial3D
var _iron_mat: StandardMaterial3D
var _tile_a_mat: StandardMaterial3D
var _tile_b_mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _dark_mat: StandardMaterial3D
var _paper_mat: StandardMaterial3D
var _blood_mat: StandardMaterial3D
var _paint_yellow_mat: StandardMaterial3D
var _red_paint_mat: StandardMaterial3D
var _green_paint_mat: StandardMaterial3D
var _white_mat: StandardMaterial3D
var _curtain_mat: StandardMaterial3D
var _emergency_mat: StandardMaterial3D
var _screen_mat: StandardMaterial3D
var _cold_light_mat: StandardMaterial3D
var _damp_mat: StandardMaterial3D
var _spall_mat: StandardMaterial3D
var _mold_mat: StandardMaterial3D
var _puddle_mat: StandardMaterial3D


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_rng.seed = 20261217
	_create_materials()


func _create_materials() -> void:
	_concrete_mat = PBR_LIBRARY.make(&"concrete")
	_concrete_mat.albedo_color = Color(0.50, 0.49, 0.46)
	_concrete_dark_mat = PBR_LIBRARY.make(&"concrete_dark")
	_concrete_dark_mat.albedo_color = Color(0.24, 0.25, 0.24)
	_concrete_light_mat = PBR_LIBRARY.make(&"concrete")
	_concrete_light_mat.albedo_color = Color(0.62, 0.60, 0.55)
	_paint_white_mat = PBR_LIBRARY.make(&"paint_white")
	_paint_white_mat.albedo_color = Color(0.76, 0.75, 0.68)
	_paint_green_mat = PBR_LIBRARY.make(&"paint_green")
	_paint_green_mat.albedo_color = Color(0.30, 0.45, 0.37)
	_plywood_mat = PBR_LIBRARY.make(&"plywood")
	_rust_mat = PBR_LIBRARY.make(&"rust")
	_metal_mat = MaterialFactory.make_metal(Color(0.30, 0.33, 0.34), 0.45, 43)
	_steel_dark_mat = MaterialFactory.make_metal(Color(0.10, 0.11, 0.12), 0.52, 44)
	_iron_mat = MaterialFactory.make_metal(Color(0.06, 0.065, 0.07), 0.68, 45)
	_tile_a_mat = PBR_LIBRARY.make(&"paint_green")
	_tile_a_mat.albedo_color = Color(0.40, 0.45, 0.41)
	_tile_a_mat.roughness = 1.0
	_tile_a_mat.uv1_scale = Vector3(1.4, 1.4, 1.4)
	_tile_b_mat = PBR_LIBRARY.make(&"paint_white")
	_tile_b_mat.albedo_color = Color(0.50, 0.48, 0.42)
	_tile_b_mat.roughness = 1.0
	_tile_b_mat.uv1_scale = Vector3(1.4, 1.4, 1.4)
	_glass_mat = MaterialFactory.make_glass(Color(0.25, 0.33, 0.31, 0.52), 48)
	_dark_mat = MaterialFactory.make_material(Color(0.035, 0.04, 0.04), 0.85, 0.0, 0.3, 1.0, 54)
	_paper_mat = MaterialFactory.make_material(Color(0.62, 0.60, 0.48), 0.9, 0.0, 0.2, 1.0, 52)
	_blood_mat = MaterialFactory.make_material(Color(0.20, 0.035, 0.025), 0.35, 0.0, 0.2, 1.0, 49)
	_paint_yellow_mat = MaterialFactory.make_material(Color(0.52, 0.44, 0.18), 0.8, 0.0, 0.3, 1.5, 56)
	_red_paint_mat = MaterialFactory.make_material(Color(0.48, 0.075, 0.055), 0.5, 0.0, 0.3, 1.5, 57)
	_green_paint_mat = MaterialFactory.make_material(Color(0.16, 0.34, 0.25), 0.5, 0.0, 0.3, 1.5, 58)
	_white_mat = MaterialFactory.make_material(Color(0.64, 0.64, 0.57), 0.62, 0.0, 0.4, 2.0, 50)
	_curtain_mat = MaterialFactory.make_fabric(Color(0.30, 0.47, 0.40), 46)
	_curtain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_curtain_mat.albedo_color.a = 0.78
	_emergency_mat = MaterialFactory.make_material(Color(0.85, 0.15, 0.10), 0.3, 0.0, 0.3, 1.0, 60)
	_emergency_mat.emission_enabled = true
	_emergency_mat.emission = Color(1.0, 0.14, 0.07)
	_emergency_mat.emission_energy_multiplier = 2.8
	_screen_mat = MaterialFactory.make_material(Color(0.10, 0.34, 0.27), 0.25, 0.0, 0.3, 1.0, 61)
	_screen_mat.emission_enabled = true
	_screen_mat.emission = Color(0.20, 0.78, 0.55)
	_screen_mat.emission_energy_multiplier = 1.6
	_cold_light_mat = MaterialFactory.make_material(Color(0.66, 0.78, 0.74), 0.3, 0.0, 0.3, 1.0, 62)
	_cold_light_mat.emission_enabled = true
	_cold_light_mat.emission = Color(0.74, 0.88, 0.84)
	_cold_light_mat.emission_energy_multiplier = 2.4
	# Materials de la segona passada: humitat, formigó despellofat, floridura i bassals
	_damp_mat = PBR_LIBRARY.make(&"concrete_dark")
	_damp_mat.albedo_color = Color(0.11, 0.135, 0.115)
	_damp_mat.roughness = 0.55
	_damp_mat.uv1_scale = Vector3(0.7, 0.7, 0.7)
	_damp_mat.normal_scale = 1.25
	_spall_mat = PBR_LIBRARY.make(&"concrete")
	_spall_mat.albedo_color = Color(0.55, 0.52, 0.46)
	_spall_mat.roughness = 1.0
	_spall_mat.uv1_scale = Vector3(0.85, 0.85, 0.85)
	_spall_mat.normal_scale = 1.8
	_mold_mat = MaterialFactory.make_material(Color(0.045, 0.085, 0.055), 0.86, 0.0, 0.5, 2.0, 59)
	_puddle_mat = MaterialFactory.make_material(Color(0.065, 0.085, 0.08), 0.05, 0.0, 0.1, 1.0, 70)
	_puddle_mat.metallic = 0.06
	_puddle_mat.clearcoat_enabled = true
	_puddle_mat.clearcoat = 0.85
	_puddle_mat.clearcoat_roughness = 0.04


# ============================================================================
#  Primitives i col·lisió
# ============================================================================

func mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.box(size)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else _world
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_box(target as Node3D, size, pos, rot)
	return instance


func mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.cylinder(radius, height, 20)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else _world
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_cylinder(target as Node3D, radius, height, pos, rot)
	return instance


func solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	(parent if parent != null else _world).add_child(body)
	mesh_box(size, Vector3.ZERO, mat, Vector3.ZERO, body)
	add_collision(body, size)
	return body


func add_collision(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = pos
	parent.add_child(collision)


func half_extent_y(size: Vector3, rot: Vector3) -> float:
	var b := Basis.from_euler(rot)
	return b.x.y * size.x * 0.5 + b.y.y * size.y * 0.5 + b.z.y * size.z * 0.5


func add_wall_box_x(parent: Node3D, x: float, y: float, z: float, size: Vector3, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(x, y, z)
	parent.add_child(body)
	mesh_box(size, Vector3.ZERO, mat, Vector3.ZERO, body)
	add_collision(body, size)


func add_wall_box_z(parent: Node3D, x: float, y: float, z: float, size: Vector3, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(x, y, z)
	parent.add_child(body)
	mesh_box(size, Vector3.ZERO, mat, Vector3.ZERO, body)
	add_collision(body, size)


# ============================================================================
#  Sol i rajoles de PVC hospitalari
# ============================================================================

func build_floor() -> void:
	var body := StaticBody3D.new()
	body.name = "Terra"
	_world.add_child(body)
	# La solera queda 1 cm dins de la cara interior dels murs perimetrals perquè
	# la seva cara lateral no coincideixi amb les cares dels murs (z-fighting).
	var slab := Vector3(FLOOR_SIZE.x - 0.44, 0.4, FLOOR_SIZE.y - 0.44)
	mesh_box(slab, Vector3(0, -0.2, 0), _concrete_dark_mat, Vector3.ZERO, body)
	add_collision(body, Vector3(FLOOR_SIZE.x, 0.4, FLOOR_SIZE.y), Vector3(0, -0.2, 0))


func build_tiles() -> void:
	# Rajoles de PVC verd-gris i crema, amb juntes, peces faltants i desgast.
	var tiles := Node3D.new()
	tiles.name = "Rajoles"
	_world.add_child(tiles)
	var step := TILE_STEP
	var nx := int(FLOOR_SIZE.x / step)
	var nz := int(FLOOR_SIZE.y / step)
	for ix in range(nx):
		for iz in range(nz):
			var x := -FLOOR_SIZE.x * 0.5 + step * 0.5 + float(ix) * step
			var z := -FLOOR_SIZE.y * 0.5 + step * 0.5 + float(iz) * step
			var mat: Material = _tile_a_mat if ((ix * 3 + iz * 5) % 9) < 4 else _tile_b_mat
			if (ix * 7 + iz * 13) % 37 == 0:
				# Rajola faltant: solera de formigó enrasada (sense forats foscos)
				mat = _concrete_light_mat if (ix + iz) % 2 == 0 else _concrete_mat
			var y := 0.022
			var rot := Vector3.ZERO
			if (ix * 5 + iz * 11) % 41 == 0:
				rot = Vector3(deg_to_rad(1.2), deg_to_rad(2.2), deg_to_rad(-0.8))
				y = 0.03
			mesh_box(Vector3(step - 0.035, 0.04, step - 0.035), Vector3(x, y, z), mat, rot, tiles)
	# Bassals de sang seca (discs aixafats, amb satèl·lits) sobre les rajoles.
	for spec in [
		[-4.0, -6.0, 1.25, 0.65, 0.3], [2.0, 9.0, 0.9, 1.1, 1.1],
		[-18.0, 12.0, 0.95, 0.5, 0.0], [14.0, -16.0, 1.45, 0.8, 2.2],
		[-26.0, 18.0, 0.8, 0.45, 0.8],
	]:
		blood_pool(tiles, float(spec[0]), float(spec[1]), float(spec[2]), float(spec[3]), float(spec[4]))
	# Bassalls d'aigua i taques humides sota les filtracions del sostre
	for spec in [
		[-3.8, -10.5, 1.25, 0.65, 0.4], [4.8, 13.2, 1.0, 0.8, 1.0],
		[-21.0, -18.5, 1.35, 0.9, 0.15], [27.0, 17.8, 0.95, 0.7, 0.7],
		[25.2, -10.8, 1.0, 0.7, 0.3], [-24.8, 15.2, 1.1, 0.75, 0.9],
	]:
		puddle_pool(tiles, float(spec[0]), float(spec[1]), float(spec[2]), float(spec[3]), float(spec[4]))
	# Desguassos i fletxes de senyalització pintades (grog gastat).
	for pos in [Vector3(-3, 0.05, -18), Vector3(3, 0.05, 12), Vector3(18, 0.05, 4), Vector3(-20, 0.05, 2)]:
		mesh_box(Vector3(0.55, 0.014, 0.55), pos, _dark_mat, Vector3.ZERO, tiles)
		for i in range(3):
			mesh_box(Vector3(0.5, 0.01, 0.035), pos + Vector3(0, 0.008, -0.1 + float(i) * 0.1), _metal_mat, Vector3.ZERO, tiles)
	for spec in [
		[Vector3(0, 0.05, -2), 0.0], [Vector3(0, 0.05, 17), PI],
		[Vector3(-2, 0.05, 19), PI * 0.5], [Vector3(3, 0.05, 4), -PI * 0.5],
	]:
		mesh_box(Vector3(0.9, 0.012, 0.18), spec[0], _paint_yellow_mat, Vector3(0, float(spec[1]), 0), tiles)
		mesh_box(Vector3(0.28, 0.012, 0.42), spec[0] + Vector3(0, 0.003, 0.29), _paint_yellow_mat, Vector3(0, float(spec[1]), 0), tiles)
	# Papers i deixalles planes.
	for i in range(18):
		var x := -28.0 + float((i * 13) % 53)
		var z := -24.0 + float((i * 17) % 47)
		mesh_box(Vector3(0.28, 0.012, 0.38), Vector3(x, 0.052, z), _paper_mat, Vector3(0, float(i) * 0.7, 0), tiles)


func blood_pool(parent: Node3D, x: float, z: float, rx: float, rz: float, yaw: float) -> void:
	# Cada llàgrima va a una alçada lleugerament diferent: si coincidissin en
	# el mateix pla, les cares coplanars farien z-fighting.
	for k in range(3):
		var mi := MeshInstance3D.new()
		mi.mesh = MeshFactory.cylinder(1.0, 0.006, 28)
		mi.material_override = _blood_mat
		var sc := 1.0 if k == 0 else (0.34 if k == 1 else 0.22)
		mi.scale = Vector3(rx * sc, 1.0, rz * sc)
		var off := Vector3.ZERO if k == 0 else Vector3(cos(yaw + float(k) * 2.1) * rx * 0.95, 0.0, sin(yaw + float(k) * 2.1) * rz * 0.95)
		mi.position = Vector3(x, 0.0455 + 0.0022 * float(k), z) + off
		mi.rotation.y = yaw + float(k) * 0.8
		parent.add_child(mi)


# ============================================================================
#  Parets, sostre i obertures
# ============================================================================

func build_outer_walls() -> void:
	var walls := Node3D.new()
	walls.name = "Murs exteriors"
	_world.add_child(walls)
	wall_x(-HALF_X, -HALF_Z, HALF_Z, [], walls)
	wall_x(HALF_X, -HALF_Z, HALF_Z, [], walls)
	# Els murs z acaben 2 cm més avall que els x perquè les cares superiors
	# no coincideixin en les cantonades (queden dins la llosa del sostre).
	wall_z(-HALF_Z, -HALF_X, HALF_X, [], walls, WALL_HEIGHT - 0.02)
	wall_z(HALF_Z, -HALF_X, HALF_X, [EXIT_GAP], walls, WALL_HEIGHT - 0.02)


func build_interior_walls() -> void:
	# Els murs interiors acaben 4 cm per sota dels exteriors (6.96 m): la
	# llosa del sostre (6.80–7.20) tapa igualment els dos extrems, però així
	# les cares superiors no coincideixen en el mateix pla.
	var h := WALL_HEIGHT - 0.04
	var walls := Node3D.new()
	walls.name = "Murs interiors"
	_world.add_child(walls)
	wall_x(-8.0, -HALF_Z, HALF_Z, GAP_X_WEST, walls, h)
	wall_x(8.0, -HALF_Z, HALF_Z, GAP_X_EAST, walls, h, [ELEVATOR_SHAFT_GAP])
	wall_z(-6.0, -HALF_X, -8.0, GAP_Z_NORTH_WEST, walls, h - 0.02)
	wall_z(-6.0, 8.0, HALF_X, GAP_Z_NORTH_EAST, walls, h - 0.02)
	wall_z(14.0, -HALF_X, -8.0, GAP_Z_SOUTH_WEST, walls, h - 0.02)
	wall_z(14.0, 8.0, HALF_X, GAP_Z_SOUTH_EAST, walls, h - 0.02)
	wall_x(20.0, 14.0, HALF_Z, GAP_X_ROOM, walls, h, [], [PHARMACY_WINDOW_GAP])


func wall_x(x: float, z0: float, z1: float, door_gaps: Array, parent: Node3D,
		height: float = WALL_HEIGHT, full_gaps: Array = [],
		window_gaps: Array = []) -> void:
	# `full_gaps`: buits de terra a sostre (p. ex. la caixa dels ascensors que
	# travessa la paret x=8) que no porten llinda.
	# `window_gaps`: finestres rectangulars (z0, z1, y0, y1) retallades al mur.
	var openings: Array = door_gaps.duplicate()
	openings.append_array(full_gaps)
	for seg in segments(z0, z1, openings):
		_wall_x_segment(parent, x, seg, height, window_gaps)
	for gap in door_gaps:
		var gs: float = maxf(z0, gap.x)
		var ge: float = minf(z1, gap.y)
		if ge <= gs:
			continue
		# Una porta que toqui un buit de terra a sostre només conserva la llinda
		# als trams que no queden dins del buit ple.
		for span in segments(gs, ge, full_gaps):
			var s_len: float = span.y - span.x
			if s_len <= 0.01:
				continue
			var h := height - DOOR_HEIGHT
			add_wall_box_x(parent, x, DOOR_HEIGHT + h * 0.5, (span.x + span.y) * 0.5,
				Vector3(0.42, h, s_len), _concrete_mat)


## Construeix un tram de mur x amb les finestres que hi cauen dins retallades
## en un sol buit rectangular (sòl baix, llinda i brancals de formigó).
func _wall_x_segment(parent: Node3D, x: float, seg: Vector2, height: float,
		window_gaps: Array) -> void:
	var cursor: float = seg.x
	var sorted := window_gaps.duplicate()
	sorted.sort_custom(func(a, b): return a.x < b.x)
	for raw in sorted:
		var w: Vector4 = raw
		var wz0 := w.x
		var wz1 := w.y
		var wy0 := w.z
		var wy1 := w.w
		if wz0 < seg.x - 0.01 or wz1 > seg.y + 0.01 or wz1 - wz0 <= 0.01:
			continue
		if wz0 > cursor:
			_wall_x_piece(parent, x, cursor, wz0, -0.01, height)
		_wall_x_piece(parent, x, wz0, wz1, -0.01, wy0)
		_wall_x_piece(parent, x, wz0, wz1, wy1, height)
		cursor = wz1
	if cursor < seg.y:
		_wall_x_piece(parent, x, cursor, seg.y, -0.01, height)


func _wall_x_piece(parent: Node3D, x: float, z0: float, z1: float,
		y0: float, y1: float) -> void:
	if z1 - z0 <= 0.005 or y1 - y0 <= 0.005:
		return
	add_wall_box_x(parent, x, (y0 + y1) * 0.5, (z0 + z1) * 0.5,
		Vector3(0.42, y1 - y0, z1 - z0), _concrete_mat)


func wall_z(z: float, x0: float, x1: float, door_gaps: Array, parent: Node3D,
		height: float = WALL_HEIGHT) -> void:
	for seg in segments(x0, x1, door_gaps):
		var length: float = seg.y - seg.x
		if length <= 0.01:
			continue
		add_wall_box_z(parent, (seg.x + seg.y) * 0.5, (height - 0.02) * 0.5, z,
			Vector3(length, height + 0.02, 0.42), _concrete_mat)
	for gap in door_gaps:
		var gs: float = maxf(x0, gap.x)
		var ge: float = minf(x1, gap.y)
		if ge <= gs:
			continue
		var h := height - DOOR_HEIGHT
		add_wall_box_z(parent, (gs + ge) * 0.5, DOOR_HEIGHT + h * 0.5, z, Vector3(ge - gs, h, 0.42), _concrete_mat)


func segments(a: float, b: float, gaps: Array) -> Array:
	var out: Array = []
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(p, q): return p.x < q.x)
	var cursor := a
	for gap in sorted:
		var gs: float = maxf(a, gap.x)
		var ge: float = minf(b, gap.y)
		# Un buit totalment fora del tram [a, b] no hi ha de retallar res.
		if ge <= gs or ge <= cursor:
			continue
		if gs > cursor:
			out.append(Vector2(cursor, gs))
		cursor = maxf(cursor, ge)
	if cursor < b:
		out.append(Vector2(cursor, b))
	return out


func build_ceiling(opening: Rect2 = Rect2()) -> void:
	# Llosa de formigó vist amb nervis, conductes i safates de cables exposats.
	# `opening` (coordenades de món X/Z) obre un forat per a la caixa d'escales:
	# la llosa i els serveis que hi passen es retallen al voltant.
	var ceiling := Node3D.new()
	ceiling.name = "Sostre"
	_world.add_child(ceiling)
	var sx0 := -FLOOR_SIZE.x * 0.5 + 0.15
	var sx1 := FLOOR_SIZE.x * 0.5 - 0.15
	var sz0 := -FLOOR_SIZE.y * 0.5 + 0.15
	var sz1 := FLOOR_SIZE.y * 0.5 - 0.15
	# La llosa queda 15 cm dins de la cara interior dels murs perimetrals
	# (gruix 0.42): així les seves cares laterals queden dins del mur i no
	# comparteixen pla amb les cares exteriors del mur (z-fighting).
	var cut := opening.has_area()
	var ox0 := clampf(opening.position.x, sx0, sx1) if cut else 0.0
	var ox1 := clampf(opening.end.x, sx0, sx1) if cut else 0.0
	var oz0 := clampf(opening.position.y, sz0, sz1) if cut else 0.0
	var oz1 := clampf(opening.end.y, sz0, sz1) if cut else 0.0
	if cut:
		var slab_pieces := [
			[sx0, sx1, sz0, oz0], [sx0, sx1, oz1, sz1],
			[sx0, ox0, oz0, oz1], [ox1, sx1, oz0, oz1],
		]
		for piece in slab_pieces:
			var px0: float = piece[0]
			var px1: float = piece[1]
			var pz0: float = piece[2]
			var pz1: float = piece[3]
			if px1 - px0 <= 0.01 or pz1 - pz0 <= 0.01:
				continue
			solid_box(Vector3(px1 - px0, 0.4, pz1 - pz0),
				Vector3((px0 + px1) * 0.5, WALL_HEIGHT, (pz0 + pz1) * 0.5),
				_concrete_mat, Vector3.ZERO, ceiling)
	else:
		solid_box(Vector3(FLOOR_SIZE.x - 0.30, 0.4, FLOOR_SIZE.y - 0.30), Vector3(0, WALL_HEIGHT, 0), _concrete_mat, Vector3.ZERO, ceiling)
	# Nervis de formigó en creu (waffle brutalista). Les cares superiors
	# s'enfonsen dins la llosa (6.80) amb dues cotes diferents perquè els
	# nervis no comparteixin pla en els encreuaments.
	for x in [-24.0, -16.0, -8.0, 0.0, 8.0, 16.0, 24.0]:
		mesh_box(Vector3(0.34, 0.38, FLOOR_SIZE.y - 0.8), Vector3(x, 6.65, 0), _concrete_light_mat, Vector3.ZERO, ceiling)
	for z in [-24.0, -12.0, 0.0, 12.0, 24.0]:
		if cut and float(z) > oz0 - 0.16 and float(z) < oz1 + 0.16:
			_ceiling_bar_x(ceiling, sx0 + 0.25, ox0 - 0.05, float(z), 6.67, 0.32, 0.32, _concrete_dark_mat)
			_ceiling_bar_x(ceiling, ox1 + 0.05, sx1 - 0.25, float(z), 6.67, 0.32, 0.32, _concrete_dark_mat)
		else:
			mesh_box(Vector3(FLOOR_SIZE.x - 0.8, 0.32, 0.32), Vector3(0, 6.67, z), _concrete_dark_mat, Vector3.ZERO, ceiling)
	# Conductes rectangulars d'acer galvanitzat amb tirants
	for x in [-3.4, 3.4]:
		mesh_box(Vector3(0.95, 0.38, 42.0), Vector3(x, 6.22, -1.0), _metal_mat, Vector3.ZERO, ceiling)
		for z in range(-20, 22, 4):
			mesh_box(Vector3(0.06, 0.44, 0.06), Vector3(x, 6.60, float(z)), _steel_dark_mat, Vector3.ZERO, ceiling)
			mesh_box(Vector3(1.02, 0.05, 0.08), Vector3(x, 6.43, float(z)), _steel_dark_mat, Vector3.ZERO, ceiling)
	# Canonades oxidades i safates de cables
	for x in [-6.6, 6.6]:
		if cut and float(x) > ox0 and float(x) < ox1:
			var pipe_z0 := -FLOOR_SIZE.y * 0.5 + 1.5
			var pipe_z1 := FLOOR_SIZE.y * 0.5 - 1.5
			for span in [[pipe_z0, oz0], [oz1, pipe_z1]]:
				var length: float = float(span[1]) - float(span[0])
				if length > 0.05:
					mesh_cylinder(0.085, length, Vector3(x, 6.45, (float(span[0]) + float(span[1])) * 0.5),
						_rust_mat, Vector3(deg_to_rad(90.0), 0, 0), ceiling)
		else:
			mesh_cylinder(0.085, FLOOR_SIZE.y - 3.0, Vector3(x, 6.45, 0), _rust_mat, Vector3(deg_to_rad(90.0), 0, 0), ceiling)
		for z in range(-24, 25, 6):
			if cut and float(x) > ox0 - 0.06 and float(x) < ox1 + 0.06 and float(z) > oz0 and float(z) < oz1:
				continue
			mesh_box(Vector3(0.05, 0.34, 0.05), Vector3(x, 6.62, float(z)), _steel_dark_mat, Vector3.ZERO, ceiling)
	for z in [-20.0, -8.0, 4.0, 16.0]:
		var crosses: bool = cut and z > oz0 - 1.3 and z < oz1 + 0.3
		if crosses:
			var left_end := minf(6.0, ox0)
			var right_start := maxf(-6.0, ox1)
			if left_end > -6.05:
				mesh_cylinder(0.055, left_end + 6.0, Vector3((left_end - 6.0) * 0.5, 6.38, z),
					_rust_mat, Vector3(0, 0, deg_to_rad(90.0)), ceiling)
			if 6.0 - right_start > 0.05:
				mesh_cylinder(0.055, 6.0 - right_start, Vector3((right_start + 6.0) * 0.5, 6.38, z),
					_rust_mat, Vector3(0, 0, deg_to_rad(90.0)), ceiling)
			_ceiling_bar_x(ceiling, -12.0, ox0 - 0.05, z + 1.1, 6.56, 0.07, 0.42, _steel_dark_mat)
			_ceiling_bar_x(ceiling, ox1 + 0.05, 12.0, z + 1.1, 6.56, 0.07, 0.42, _steel_dark_mat)
		else:
			mesh_cylinder(0.055, 12.0, Vector3(0, 6.38, z), _rust_mat, Vector3(0, 0, deg_to_rad(90.0)), ceiling)
			mesh_box(Vector3(24.0, 0.07, 0.42), Vector3(0, 6.56, z + 1.1), _steel_dark_mat, Vector3.ZERO, ceiling)
		for x in [-8.0, 0.0, 8.0]:
			if crosses and float(x) >= ox0 - 0.06 and float(x) <= ox1 + 0.06:
				continue
			mesh_box(Vector3(0.06, 0.28, 0.06), Vector3(x, 6.68, z + 1.1), _steel_dark_mat, Vector3.ZERO, ceiling)
	# Reixes de ventilació, detectors i ruixadors
	for pos in [Vector3(-20, 6.77, 18), Vector3(0, 6.77, 4), Vector3(18, 6.77, -18), Vector3(-18, 6.77, -18), Vector3(18, 6.77, 18)]:
		mesh_box(Vector3(1.3, 0.07, 1.3), pos, _metal_mat, Vector3.ZERO, ceiling)
		for i in range(5):
			mesh_box(Vector3(1.05, 0.02, 0.03), pos + Vector3(0, -0.05, -0.4 + float(i) * 0.2), _dark_mat, Vector3.ZERO, ceiling)
	for pos in [Vector3(-12, 6.77, -12), Vector3(12, 6.77, 10), Vector3(-12, 6.77, 20), Vector3(12, 6.77, -22)]:
		mesh_cylinder(0.12, 0.06, pos, _white_mat, Vector3.ZERO, ceiling)
	for pos in [Vector3(-24, 6.72, 4), Vector3(-18, 6.72, -22), Vector3(20, 6.72, 20), Vector3(24, 6.72, -4)]:
		mesh_cylinder(0.025, 0.16, pos, _metal_mat, Vector3.ZERO, ceiling)
	# Taques d'humitat a la llosa
	for spec in [
		[Vector3(-19, 6.79, 16), Vector3(2.6, 0.01, 1.9), _concrete_dark_mat],
		[Vector3(2, 6.79, -12), Vector3(3.0, 0.01, 2.1), _concrete_dark_mat],
		[Vector3(17, 6.79, 15), Vector3(2.0, 0.01, 2.5), _concrete_dark_mat],
		[Vector3(-3.8, 6.79, -10.5), Vector3(3.4, 0.012, 2.4), _damp_mat],
		[Vector3(4.8, 6.79, 13.2), Vector3(2.8, 0.012, 3.2), _damp_mat],
		[Vector3(-21.0, 6.79, -18.5), Vector3(4.0, 0.012, 2.8), _damp_mat],
		[Vector3(27.0, 6.79, 17.8), Vector3(2.6, 0.012, 3.0), _damp_mat],
		[Vector3(25.2, 6.79, -10.8), Vector3(3.2, 0.012, 2.4), _damp_mat],
		[Vector3(-24.8, 6.79, 15.2), Vector3(3.0, 0.012, 2.6), _damp_mat],
		[Vector3(-12.0, 6.79, 4.5), Vector3(2.2, 0.012, 1.8), _damp_mat],
		[Vector3(12.0, 6.79, -6.0), Vector3(2.6, 0.012, 1.7), _damp_mat],
	]:
		mesh_box(spec[1], spec[0], spec[2], Vector3(0, 0.2, 0), ceiling)
	# Capes interiors de floridura i formigó humit dins les taques del sostre
	for spec in [
		[Vector3(-18.4, 6.782, 16.4), Vector3(1.3, 0.008, 0.9), 0.5],
		[Vector3(2.6, 6.782, -11.5), Vector3(1.5, 0.008, 1.0), -0.4],
		[Vector3(16.4, 6.782, 15.4), Vector3(1.0, 0.008, 1.2), 0.8],
		[Vector3(-24.4, 6.782, 15.5), Vector3(1.3, 0.008, 1.1), 0.6],
		[Vector3(25.6, 6.782, -11.2), Vector3(1.4, 0.008, 0.9), -0.5],
	]:
		mesh_box(spec[1], spec[0], _mold_mat, Vector3(0, float(spec[2]), 0), ceiling)
	# Formigó despellofat i pintura que es descrosta del sostre
	for spec in [
		[Vector3(-8.5, 6.787, -14.8), Vector3(1.5, 0.012, 1.0)],
		[Vector3(4.5, 6.787, 6.2), Vector3(1.2, 0.012, 1.7)],
		[Vector3(19.5, 6.787, -19.5), Vector3(1.8, 0.012, 1.1)],
		[Vector3(-17.0, 6.787, -2.5), Vector3(1.3, 0.012, 1.4)],
	]:
		mesh_box(spec[1], spec[0], _spall_mat, Vector3(0, 0.26, 0), ceiling)
	# Regalims fins penjats de les canonades i juntes
	for spec in [
		[Vector3(-6.6, 6.25, -16.0), Vector3(0.05, 0.34, 0.05)],
		[Vector3(6.6, 6.25, 8.0), Vector3(0.05, 0.30, 0.05)],
		[Vector3(-3.4, 6.02, -4.0), Vector3(0.04, 0.26, 0.04)],
		[Vector3(3.4, 6.02, 16.0), Vector3(0.04, 0.24, 0.04)],
		[Vector3(0.0, 6.25, 2.0), Vector3(0.04, 0.28, 0.04)],
	]:
		mesh_box(spec[1], spec[0], _damp_mat, Vector3.ZERO, ceiling)


func _ceiling_bar_x(parent: Node3D, x0: float, x1: float, z: float, y: float,
		size_y: float, depth: float, mat: Material) -> void:
	if x1 - x0 <= 0.02:
		return
	mesh_box(Vector3(x1 - x0, size_y, depth), Vector3((x0 + x1) * 0.5, y, z), mat, Vector3.ZERO, parent)


func build_door_frames() -> void:
	# Marcs d'acer industrial sense decoració (només brancals i llinda).
	var frames := Node3D.new()
	frames.name = "Marques de porta"
	_world.add_child(frames)
	var x_gaps := [
		[-8.0, -20.0, -15.0], [-8.0, 8.0, 12.0], [-8.0, 20.0, 24.0],
		[8.0, -22.0, -18.0], [8.0, -5.0, -1.0], [8.0, 10.0, 13.79], [8.0, 23.0, 26.0],
		[20.0, 18.0, 22.0],
	]
	for spec in x_gaps:
		var gs: float = float(spec[1])
		var ge: float = float(spec[2])
		var x: float = float(spec[0])
		door_jamb_x(x, gs + 0.05, DOOR_HEIGHT, frames)
		door_jamb_x(x, ge - 0.05, DOOR_HEIGHT, frames)
		# La llinda és 2 cm més ampla i 4 cm més llarga que els brancals, i
		# baixa 10 cm per sota de la cara inferior del mur: així no comparteix
		# cap pla amb el mur ni amb els brancals (evita z-fighting).
		mesh_box(Vector3(0.54, 0.14, (ge - gs) + 0.08), Vector3(x, DOOR_HEIGHT - 0.03, (gs + ge) * 0.5), _steel_dark_mat, Vector3.ZERO, frames)
	var z_gaps := [
		[-6.0, -24.0, -20.0], [-6.0, 16.0, 20.0],
		[14.0, -26.0, -22.0], [14.0, 12.0, 16.0],
		[HALF_Z, EXIT_GAP.x, EXIT_GAP.y],
	]
	for spec in z_gaps:
		var z: float = float(spec[0])
		var xs: float = float(spec[1])
		var xe: float = float(spec[2])
		door_jamb_z(z, xs + 0.05, DOOR_HEIGHT, frames)
		door_jamb_z(z, xe - 0.05, DOOR_HEIGHT, frames)
		mesh_box(Vector3((xe - xs) + 0.08, 0.14, 0.54), Vector3((xs + xe) * 0.5, DOOR_HEIGHT - 0.03, z), _steel_dark_mat, Vector3.ZERO, frames)


func door_jamb_x(x: float, z: float, height: float, parent: Node3D) -> void:
	# El brancal i el peu comencen 1 cm per sobre del pla del terra (y=0) per
	# no compartir la cara inferior amb la solera; la resta queda igual.
	var h := height - 0.01
	mesh_box(Vector3(0.50, h, 0.10), Vector3(x, 0.01 + h * 0.5, z), _steel_dark_mat, Vector3.ZERO, parent)
	mesh_box(Vector3(0.56, 0.148, 0.12), Vector3(x, 0.086, z), _metal_mat, Vector3.ZERO, parent)


func door_jamb_z(z: float, x: float, height: float, parent: Node3D) -> void:
	var h := height - 0.01
	mesh_box(Vector3(0.10, h, 0.50), Vector3(x, 0.01 + h * 0.5, z), _steel_dark_mat, Vector3.ZERO, parent)
	mesh_box(Vector3(0.12, 0.148, 0.56), Vector3(x, 0.086, z), _metal_mat, Vector3.ZERO, parent)


func build_windows() -> void:
	var windows := Node3D.new()
	windows.name = "Finestres"
	_world.add_child(windows)
	for x in [-24.0, -12.0, 0.0, 10.0, 26.0]:
		window(Vector3(x, 4.2, HALF_Z - 0.22), PI, windows)
	for x in [-20.0, 0.0, 20.0]:
		window(Vector3(x, 4.2, -HALF_Z + 0.22), 0.0, windows)
	for z in [-18.0, -2.0, 24.0]:
		window(Vector3(-HALF_X + 0.22, 4.2, z), PI * 0.5, windows)
		window(Vector3(HALF_X - 0.22, 4.2, z), -PI * 0.5, windows)


func window(pos: Vector3, yaw: float, parent: Node3D) -> void:
	# Finestra de cinta racionalista: marc de formigó profund, perfils d'acer
	# i vidre brut amb algun tauló clavat.
	# Les peces del marc no es trepitgen entre elles (topalls, muntants i
	# travessers tenen gruixos i plans de z diferents) perquè no hi hagi
	# cares coplanars que facin z-fighting.
	var win := Node3D.new()
	win.position = pos
	win.rotation.y = yaw
	parent.add_child(win)
	# Marc de formigó: travessers encaixats entre els dos muntants laterals
	mesh_box(Vector3(3.44, 0.26, 0.30), Vector3(0, 1.30, 0.10), _concrete_dark_mat, Vector3.ZERO, win)
	mesh_box(Vector3(3.44, 0.24, 0.42), Vector3(0, -1.30, 0.16), _concrete_light_mat, Vector3.ZERO, win)
	for sx in [-1.86, 1.86]:
		mesh_box(Vector3(0.28, 2.86, 0.30), Vector3(sx, 0, 0.10), _concrete_dark_mat, Vector3.ZERO, win)
	# Perfils d'acer: muntants verticals (gruix z 0.07) i travessers
	# horitzontals una mica més fondos (gruix z 0.08) perquè no coincideixin
	# les cares en els encreuaments.
	for sx in [-1.66, -0.56, 0.56, 1.66]:
		mesh_box(Vector3(0.07, 2.32, 0.07), Vector3(sx, 0, 0.12), _steel_dark_mat, Vector3.ZERO, win)
	for sy in [-1.16, 0.10, 1.16]:
		mesh_box(Vector3(3.38, 0.06, 0.08), Vector3(0, sy, 0.12), _steel_dark_mat, Vector3.ZERO, win)
	# Vidre brut i taulons
	mesh_box(Vector3(3.26, 2.24, 0.024), Vector3(0, 0, 0.08), _glass_mat, Vector3.ZERO, win)
	var hash := int(absf(pos.x * 3.0 + pos.z * 7.0)) % 5
	if hash == 0:
		mesh_box(Vector3(3.5, 0.22, 0.05), Vector3(0, -0.35, 0.17), _plywood_mat, Vector3(0, 0, deg_to_rad(-7.0)), win)
		mesh_box(Vector3(3.5, 0.20, 0.05), Vector3(0, 0.42, 0.17), _plywood_mat, Vector3(0, 0, deg_to_rad(6.0)), win)
	elif hash == 2:
		mesh_box(Vector3(1.25, 0.18, 0.05), Vector3(0.2, 0.55, 0.17), _plywood_mat, Vector3(0, 0, deg_to_rad(-11.0)), win)


# ============================================================================
#  Detalls de paret: sòcol pintat, passamans d'acer, nervis i serveis
# ============================================================================

func build_wall_details() -> void:
	var details := Node3D.new()
	details.name = "Detalls de paret"
	_world.add_child(details)
	# Sòcol de pintura verda hospitalària (escrostonada) i passamans d'acer.
	# Els trams dels murs perpendiculars s'aturen a la cara interior del sòcol
	# del mur perimetral (z = ±27.74) per no encavalcar-se a les cantonades.
	# El sòcol, els reglets i els nervis de la paret est s'aturen al buit de la
	# caixa dels ascensors (ELEVATOR_SHAFT_GAP) perquè no quedin dins la fossa.
	var east_detail_gaps: Array = GAP_X_EAST.duplicate()
	east_detail_gaps.append(ELEVATOR_SHAFT_GAP)
	var wz0 := -HALF_Z + 0.34
	var wz1 := HALF_Z - 0.34
	for spec in [
		[-7.76, GAP_X_WEST, 1.0, CORRIDOR_BENCH_RAIL_GAPS],
		[7.76, east_detail_gaps, -1.0, []],
	]:
		wainscot_x(float(spec[0]), wz0, wz1, spec[1], float(spec[2]), details, spec[3])
	wainscot_z(27.76, -HALF_X, HALF_X, [EXIT_GAP], -1.0, details)
	wainscot_z(-27.76, -HALF_X, HALF_X, [], 1.0, details)
	wainscot_x(-31.76, wz0, wz1, [], 1.0, details)
	wainscot_x(31.76, wz0, wz1, [], -1.0, details)

	# Reglets horitzontals de formigó (fusta de encofrat) i juntes
	# (també retallats a les cantonades perquè no coincideixin amb els del
	# mur perimetral, que arriben fins a z = ±27.7625).
	var fz0 := -HALF_Z + 0.2375
	var fz1 := HALF_Z - 0.2375
	for spec in [
		[-7.78, GAP_X_WEST],
		[7.78, east_detail_gaps],
	]:
		formwork_lines_x(float(spec[0]), fz0, fz1, spec[1], details)
	formwork_lines_z(27.78, -HALF_X + 0.21, HALF_X - 0.21, [EXIT_GAP], details)
	formwork_lines_z(-27.78, -HALF_X + 0.21, HALF_X - 0.21, [], details)

	# Nervis estructurals de formigó a les parets del passadís
	pilasters_x(-7.79, 1.0, GAP_X_WEST, details)
	pilasters_x(7.79, -1.0, east_detail_gaps, details)

	# Guix caigut, formigó despellofat i esquerdes
	var patches := [
		[Vector3(-28, 4.0, 27.76), Vector3(2.6, 1.8, 0.03), PI],
		[Vector3(-12, 3.2, 27.76), Vector3(1.8, 2.8, 0.03), PI],
		[Vector3(8, 4.8, 27.76), Vector3(3.2, 1.4, 0.03), PI],
		[Vector3(26, 2.8, 27.76), Vector3(1.4, 2.2, 0.03), PI],
		[Vector3(-24, 3.0, -27.76), Vector3(2.2, 1.6, 0.03), 0.0],
		[Vector3(18, 4.4, -27.76), Vector3(2.8, 1.2, 0.03), 0.0],
		[Vector3(-31.76, 3.8, -14), Vector3(0.03, 2.0, 2.4), PI * 0.5],
		[Vector3(31.76, 4.2, 8), Vector3(0.03, 1.6, 2.0), -PI * 0.5],
		[Vector3(-7.76, 4.6, -16), Vector3(0.03, 1.8, 2.1), PI * 0.5],
		[Vector3(7.76, 3.4, 18), Vector3(0.03, 2.4, 1.5), -PI * 0.5],
	]
	for spec in patches:
		mesh_box(spec[1], spec[0], _spall_mat, Vector3(0, float(spec[2]), 0), details)
	# Esquerdes fines
	for spec in [
		[Vector3(-22, 2.8, 27.74), 2.8], [Vector3(4, 3.4, 27.74), 2.2],
		[Vector3(-7.74, 3.0, -10), 3.2], [Vector3(7.74, 2.4, -13.5), 2.6],
	]:
		mesh_box(Vector3(0.035, spec[1], 0.02), spec[0], _dark_mat, Vector3(0, 0, deg_to_rad(8.0)), details)
	# Taques d'humitat
	for spec in [
		[Vector3(-20, 5.2, 27.74), Vector3(1.6, 1.8, 0.02), PI],
		[Vector3(22, 4.4, 27.74), Vector3(1.2, 2.2, 0.02), PI],
		[Vector3(-7.74, 4.8, 20.0), Vector3(0.02, 1.5, 1.4), PI * 0.5],
	]:
		mesh_box(spec[1], spec[0], _concrete_dark_mat, Vector3(0, float(spec[2]), 0), details)

	# --- Segona passada: humitats, formigó escrostonat i floridura ---
	# Formigó despellofat a les parets del passadís (cares interiors a ±7.79)
	for spec in [
		[-1.0, 1.0, -23.4, 4.6, 1.9, 1.7], [-1.0, 1.0, -10.8, 2.1, 1.3, 1.2],
		[-1.0, 1.0, 5.6, 5.2, 1.5, 1.9], [-1.0, 1.0, 16.2, 3.4, 2.1, 1.4],
		[-1.0, 1.0, 25.6, 4.9, 1.4, 1.5],
		[1.0, -1.0, -25.2, 4.2, 1.8, 1.5], [1.0, -1.0, -12.3, 2.5, 1.4, 1.1],
		[1.0, -1.0, -16.8, 5.4, 1.7, 1.8], [1.0, -1.0, 18.4, 2.0, 1.6, 1.2],
		[1.0, -1.0, 27.1, 4.7, 1.2, 1.6],
	]:
		var fx: float = float(spec[0]) * 7.79
		wear_patch(details, "x", fx, float(spec[1]), float(spec[2]), float(spec[3]),
			float(spec[4]), float(spec[5]), int(absf(float(spec[2])) * 10.0))
	# Formigó despellofat a les parets exteriors
	for spec in [
		["z", -1.0, 1.0, -27.79, -18.5, 4.2, 1.9, 1.4], ["z", -1.0, 1.0, -27.79, 14.0, 2.4, 1.5, 1.2],
		["z", -1.0, 1.0, -27.79, 24.0, 5.0, 1.7, 1.6],
		["z", 1.0, -1.0, 27.79, -22.5, 3.3, 1.8, 1.5], ["z", 1.0, -1.0, 27.79, 20.0, 4.0, 1.5, 1.3],
		["x", -1.0, 1.0, -31.79, -13.0, 3.9, 2.0, 1.5], ["x", -1.0, 1.0, -31.79, 10.0, 2.6, 1.3, 1.1],
		["x", 1.0, -1.0, 31.79, 6.0, 4.5, 1.7, 1.4], ["x", 1.0, -1.0, 31.79, -18.0, 2.8, 1.4, 1.2],
	]:
		wear_patch(details, String(spec[0]), float(spec[3]), float(spec[2]),
			float(spec[4]), float(spec[5]), float(spec[6]), float(spec[7]), int(absf(float(spec[4])) * 10.0))
	# Regalims d'aigua bruta baixant de sostre, bigues i finestres
	for spec in [
		["x", -1.0, 1.0, -7.79, -24.5, 5.6, 0.22, 2.9], ["x", -1.0, 1.0, -7.79, -9.0, 5.9, 0.16, 2.1],
		["x", -1.0, 1.0, -7.79, 6.2, 5.7, 0.26, 2.6], ["x", -1.0, 1.0, -7.79, 18.0, 5.9, 0.18, 2.0],
		["x", 1.0, -1.0, 7.79, -23.8, 5.5, 0.20, 2.8], ["x", 1.0, -1.0, 7.79, -13.2, 5.9, 0.15, 2.2],
		["x", 1.0, -1.0, 7.79, 8.5, 5.6, 0.24, 2.5], ["x", 1.0, -1.0, 7.79, 20.2, 5.8, 0.18, 2.1],
		["z", -1.0, 1.0, -27.79, -14.5, 5.4, 0.22, 2.7], ["z", -1.0, 1.0, -27.79, 9.5, 5.8, 0.16, 2.0],
		["z", 1.0, -1.0, 27.79, -26.0, 5.5, 0.20, 2.6], ["z", 1.0, -1.0, 27.79, 22.0, 5.2, 0.16, 2.2],
	]:
		damp_streak(details, String(spec[0]), float(spec[3]), float(spec[2]),
			float(spec[4]), float(spec[5]), float(spec[6]), float(spec[7]))
	# Floridura i pintura verda escrostonada als sòcols
	for spec in [
		["x", -1.0, 1.0, -7.79, -22.8, 0.68, 1.15, 0.42], ["x", -1.0, 1.0, -7.79, 4.6, 0.66, 0.9, 0.34],
		["x", -1.0, 1.0, -7.79, 15.2, 0.70, 1.3, 0.40], ["x", 1.0, -1.0, 7.79, -24.6, 0.68, 1.0, 0.36],
		["x", 1.0, -1.0, 7.79, -11.4, 0.66, 1.25, 0.42], ["x", 1.0, -1.0, 7.79, -14.8, 0.70, 0.95, 0.34],
		["x", 1.0, -1.0, 7.79, 21.0, 0.67, 1.1, 0.40],
		["z", -1.0, 1.0, -27.79, -18.0, 0.68, 1.2, 0.38], ["z", -1.0, 1.0, -27.79, 12.0, 0.66, 0.9, 0.34],
		["z", 1.0, -1.0, 27.79, -23.9, 0.68, 1.05, 0.40], ["z", 1.0, -1.0, 27.79, 18.5, 0.66, 0.85, 0.36],
		["x", -1.0, 1.0, -31.79, -10.0, 0.68, 1.1, 0.42], ["x", 1.0, -1.0, 31.79, 8.5, 0.67, 1.0, 0.40],
	]:
		mold_patch(details, String(spec[0]), float(spec[3]), float(spec[2]),
			float(spec[4]), float(spec[5]), float(spec[6]), float(spec[7]))

	# Rellotges, extintors, farmaciola i desfibril·lador. Cada peça va en un
	# tram de paret lliure (fora de pilastres, portes i finestres).
	wall_clock(Vector3(-7.76, 3.2, -10.0), PI * 0.5, details)
	wall_clock(Vector3(18, 3.4, 13.76), PI, details)
	wall_extinguisher(Vector3(7.76, 1.2, -10.5), -PI * 0.5, details)
	wall_first_aid(Vector3(7.76, 1.7, 16.0), -PI * 0.5, details)
	wall_defibrillator(Vector3(7.76, 1.8, 22), -PI * 0.5, details)
	# Conductes i canonades encastats a les parets
	for spec in [
		[Vector3(-7.74, 2.95, -8), Vector3(0.07, 0.07, 34)],
		[Vector3(7.74, 2.75, 9.9), Vector3(0.07, 0.07, 30)],
		[Vector3(-31.74, 2.4, 2), Vector3(0.07, 0.07, 44)],
		[Vector3(31.74, 2.5, -4), Vector3(0.07, 0.07, 38)],
	]:
		var is_corridor_east_pipe: bool = absf(spec[0].x - 7.74) < 0.05
		if is_corridor_east_pipe:
			# La canonada del passadís est s'atura als brancals de la caixa dels
			# ascensors i no travessa la fossa.
			var pz0: float = spec[0].z - spec[1].z * 0.5
			var pz1: float = spec[0].z + spec[1].z * 0.5
			for span in [[pz0, ELEVATOR_SHAFT_GAP.x], [ELEVATOR_SHAFT_GAP.y, pz1]]:
				var slen: float = float(span[1]) - float(span[0])
				if slen <= 0.05:
					continue
				mesh_box(Vector3(spec[1].x, spec[1].y, slen),
					Vector3(spec[0].x, spec[0].y, (float(span[0]) + float(span[1])) * 0.5),
					_rust_mat, Vector3.ZERO, details)
		else:
			mesh_box(spec[1], spec[0], _rust_mat, Vector3.ZERO, details)
		for i in range(-8, 9, 4):
			var p: Vector3 = spec[0] + Vector3(0, 0, float(i) * 4.0)
			if absf(p.z) < HALF_Z - 1.0:
				mesh_box(Vector3(0.20, 0.05, 0.05), p + Vector3(0.10 if spec[0].x < 0 else -0.10, 0, 0),
					_steel_dark_mat, Vector3.ZERO, details)


func wainscot_x(x: float, z0: float, z1: float, gaps: Array, inward: float, parent: Node3D,
		rail_gaps: Array = []) -> void:
	for seg in segments(z0, z1, gaps):
		var length: float = seg.y - seg.x
		if length <= 0.01:
			continue
		var mid: float = (seg.x + seg.y) * 0.5
		mesh_box(Vector3(0.04, 1.20, length), Vector3(x, 0.65, mid), _paint_green_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(0.065, 0.06, length), Vector3(x + inward * 0.02, 1.28, mid), _steel_dark_mat, Vector3.ZERO, parent)
		# Passamans d'acer: s'interromp als trams ocupats per props alts (bancs).
		for rseg in segments(seg.x, seg.y, rail_gaps):
			var rlength: float = rseg.y - rseg.x
			if rlength <= 0.01:
				continue
			var rmid: float = (rseg.x + rseg.y) * 0.5
			mesh_box(Vector3(0.075, 0.08, rlength), Vector3(x + inward * 0.062, 0.96, rmid),
				_metal_mat, Vector3.ZERO, parent)
			var count := int(rlength / 2.2)
			for i in range(count + 1):
				var bz: float = rseg.x + 0.4 + float(i) * 2.2
				if bz > rseg.y - 0.2:
					break
				mesh_box(Vector3(0.11, 0.05, 0.08), Vector3(x + inward * 0.03, 0.96, bz),
					_steel_dark_mat, Vector3.ZERO, parent)
		# Pintura escrostonada que deixa veure el formigó
		var chips := maxi(1, int(length / 3.0))
		for c in range(chips):
			var cz: float = seg.x + (float(c) + 0.5) * length / float(chips)
			mesh_box(Vector3(0.012, 0.34 + 0.12 * float(c % 2), 0.55), Vector3(x + inward * 0.026, 0.52, cz),
				_concrete_light_mat, Vector3.ZERO, parent)


func wainscot_z(z: float, x0: float, x1: float, gaps: Array, inward: float, parent: Node3D) -> void:
	for seg in segments(x0, x1, gaps):
		var length: float = seg.y - seg.x
		if length <= 0.01:
			continue
		var mid: float = (seg.x + seg.y) * 0.5
		mesh_box(Vector3(length, 1.20, 0.04), Vector3(mid, 0.65, z), _paint_green_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(length, 0.06, 0.065), Vector3(mid, 1.28, z + inward * 0.02), _steel_dark_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(length, 0.08, 0.075), Vector3(mid, 0.96, z + inward * 0.062), _metal_mat, Vector3.ZERO, parent)
		var count := int(length / 2.2)
		for i in range(count + 1):
			var bx: float = seg.x + 0.4 + float(i) * 2.2
			if bx > seg.y - 0.2:
				break
			mesh_box(Vector3(0.08, 0.05, 0.11), Vector3(bx, 0.96, z + inward * 0.03), _steel_dark_mat, Vector3.ZERO, parent)
		var chips := maxi(1, int(length / 3.0))
		for c in range(chips):
			var cx: float = seg.x + (float(c) + 0.5) * length / float(chips)
			mesh_box(Vector3(0.55, 0.34 + 0.12 * float(c % 2), 0.012), Vector3(cx, 0.52, z + inward * 0.026),
				_concrete_light_mat, Vector3.ZERO, parent)


func formwork_lines_x(x: float, z0: float, z1: float, gaps: Array, parent: Node3D) -> void:
	# Retallem els reglets una mica abans de cada porta perquè la seva cara
	# extrem no coincideixi amb la cara del mur a l'obertura (z-fighting).
	var safe: Array = []
	for gap in gaps:
		safe.append(Vector2(gap.x - 0.12, gap.y + 0.12))
	for seg in segments(z0, z1, safe):
		var length: float = seg.y - seg.x
		if length <= 0.2:
			continue
		var mid: float = (seg.x + seg.y) * 0.5
		for k in range(3):
			mesh_box(Vector3(0.035, 0.022, length), Vector3(x, 3.05 + float(k) * 1.15, mid), _concrete_dark_mat, Vector3.ZERO, parent)


func formwork_lines_z(z: float, x0: float, x1: float, gaps: Array, parent: Node3D) -> void:
	var safe: Array = []
	for gap in gaps:
		safe.append(Vector2(gap.x - 0.12, gap.y + 0.12))
	for seg in segments(x0, x1, safe):
		var length: float = seg.y - seg.x
		if length <= 0.2:
			continue
		var mid: float = (seg.x + seg.y) * 0.5
		for k in range(3):
			mesh_box(Vector3(length, 0.022, 0.035), Vector3(mid, 3.05 + float(k) * 1.15, z), _concrete_dark_mat, Vector3.ZERO, parent)


func in_gaps(value: float, gaps: Array) -> bool:
	for gap in gaps:
		if value > gap.x - 0.6 and value < gap.y + 0.6:
			return true
	return false


func pilasters_x(x: float, inward: float, gaps: Array, parent: Node3D) -> void:
	for z in [-24.0, -18.0, -12.0, -6.0, 0.0, 6.0, 12.0, 18.0, 24.0]:
		if in_gaps(z, gaps):
			continue
		mesh_box(Vector3(0.30, WALL_HEIGHT, 0.26), Vector3(x + inward * 0.14, WALL_HEIGHT * 0.5, z), _concrete_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(0.34, 0.17, 0.30), Vector3(x + inward * 0.17, 0.095, z), _concrete_dark_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(0.34, 0.14, 0.30), Vector3(x + inward * 0.17, 2.45, z), _concrete_dark_mat, Vector3.ZERO, parent)


func wall_clock(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_cylinder(0.27, 0.06, Vector3(0, 0, 0.03), _steel_dark_mat, Vector3(PI * 0.5, 0, 0), root)
	mesh_cylinder(0.23, 0.02, Vector3(0, 0, 0.07), _white_mat, Vector3(PI * 0.5, 0, 0), root)
	mesh_box(Vector3(0.028, 0.16, 0.016), Vector3(0, 0.06, 0.092), _dark_mat, Vector3(0, 0, 0.4), root)
	mesh_box(Vector3(0.14, 0.028, 0.016), Vector3(0.06, 0, 0.088), _dark_mat, Vector3(0, 0, 0.1), root)


func wall_extinguisher(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(Vector3(0.30, 0.08, 0.12), Vector3(0, 0.26, 0.06), _steel_dark_mat, Vector3.ZERO, root)
	mesh_cylinder(0.11, 0.55, Vector3(0, 0, 0.2), _red_paint_mat, Vector3.ZERO, root)
	mesh_cylinder(0.035, 0.12, Vector3(0, 0.33, 0.2), _dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.06, 0.28, 0.04), Vector3(0.11, 0.2, 0.24), _dark_mat, Vector3(0, 0, deg_to_rad(-20.0)), root)


func wall_first_aid(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(Vector3(0.5, 0.38, 0.14), Vector3(0, 0, 0.07), _white_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.28, 0.07, 0.02), Vector3(0, 0, 0.15), _red_paint_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.07, 0.28, 0.02), Vector3(0, 0, 0.156), _red_paint_mat, Vector3.ZERO, root)


func wall_defibrillator(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(Vector3(0.52, 0.66, 0.16), Vector3(0, 0, 0.08), _paint_green_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.34, 0.22, 0.02), Vector3(0, 0.12, 0.17), _screen_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.30, 0.10, 0.02), Vector3(0, -0.17, 0.17), _paper_mat, Vector3.ZERO, root)


# ============================================================================
#  Senyalització industrial
# ============================================================================

func add_wall_label(text: String, pos: Vector3, yaw: float, size: int,
		color := Color(0.86, 0.84, 0.74)) -> void:
	# Placa d'acer fosca amb rivets i text pintat (sense daurats).
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	var char_w := float(size) * 0.012 * 0.62
	var w := maxf(1.2, float(text.length()) * char_w + 0.5)
	var h := maxf(0.5, float(size) * 0.012 * 1.35 + 0.25)
	mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0.02), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(w - 0.10, h - 0.10, 0.02), Vector3(0, 0, 0.055), _dark_mat, Vector3.ZERO, root)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			mesh_cylinder(0.03, 0.025, Vector3(sx * (w * 0.5 - 0.10), sy * (h * 0.5 - 0.10), 0.065), _metal_mat,
				Vector3(PI * 0.5, 0, 0), root)
	var style := SignLibrary.style_for_hospital(text)
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0, 0, 0.079), style,
			{"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = 0.012
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0, 0, 0.075)
	root.add_child(label)


func add_arrow_sign(pos: Vector3, yaw: float, text: String) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	mesh_box(Vector3(2.4, 0.5, 0.08), Vector3(0, 0, 0.04), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(2.3, 0.04, 0.02), Vector3(0, 0.18, 0.085), _paint_yellow_mat, Vector3.ZERO, root)
	mesh_box(Vector3(2.3, 0.04, 0.02), Vector3(0, -0.18, 0.085), _paint_yellow_mat, Vector3.ZERO, root)
	if SignLibrary.make_face(root, text, Vector2(2.4, 0.5), Vector3(0, 0, 0.09),
			"hospital_way", {"name": "CaraFletxa"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = 48
	label.modulate = Color(0.88, 0.86, 0.76)
	label.position = Vector3(0, 0, 0.09)
	label.pixel_size = 0.006
	root.add_child(label)


func add_ceiling_sign(pos: Vector3, text: String) -> void:
	for x in [-1.0, 1.0]:
		mesh_box(Vector3(0.04, WALL_HEIGHT - 0.4 - pos.y, 0.04), Vector3(pos.x + x, (WALL_HEIGHT - 0.4 + pos.y) * 0.5, pos.z),
			_steel_dark_mat, Vector3.ZERO, _world)
	mesh_box(Vector3(2.4, 0.5, 0.08), pos, _steel_dark_mat, Vector3.ZERO, _world)
	var holder := Node3D.new()
	holder.position = pos
	_world.add_child(holder)
	if SignLibrary.make_face(holder, text, Vector2(2.4, 0.5), Vector3(0, 0, 0.06),
			"hospital_ceiling", {"name": "CaraSostre"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = 44
	label.modulate = Color(0.86, 0.84, 0.72)
	label.position = pos + Vector3(0, 0, 0.06)
	label.pixel_size = 0.006
	_world.add_child(label)


func build_exit_door() -> void:
	mesh_box(Vector3(1.5, 0.16, 0.18), Vector3(EXIT_DOOR_X, DOOR_HEIGHT + 0.28, 27.68), _emergency_mat)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(EXIT_DOOR_X, DOOR_HEIGHT + 0.35, 27.0)
	lamp.light_color = Color(1.0, 0.30, 0.18)
	lamp.light_energy = 2.2
	lamp.omni_range = 8.0
	_world.add_child(lamp)
	_flicker_lights.append(lamp)
	_flicker_base.append(2.2)
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaElRaso"
	door.width = 2.2
	door.height = DOOR_HEIGHT
	door.position = Vector3(EXIT_DOOR_X, DOOR_HEIGHT * 0.5, 28.0)
	door.scene_path = "res://scenes/raso.tscn"
	door.transition_title = "EL RASO"
	door.prompt_text = "Sortir a El Raso [E]"
	_world.add_child(door)


# ============================================================================
#  Il·luminació industrial: fluorescents freds i emergències vermelles
# ============================================================================

func build_lights() -> void:
	var lights := Node3D.new()
	lights.name = "Llums"
	_world.add_child(lights)
	# Llums d'emergència vermelles (parpellejants)
	for pos in [
		Vector3(-18.0, 5.6, 2.0), Vector3(-18.0, 5.6, 18.0),
		Vector3(0.0, 5.6, -10.0), Vector3(0.0, 5.6, 14.0),
		Vector3(18.0, 5.6, 6.0), Vector3(18.0, 5.6, 22.0),
		Vector3(24.0, 5.6, -14.0), Vector3(16.0, 5.6, -24.0),
	]:
		mesh_box(Vector3(0.05, WALL_HEIGHT - pos.y, 0.05), Vector3(pos.x, (WALL_HEIGHT + pos.y) * 0.5, pos.z),
			_steel_dark_mat, Vector3.ZERO, lights)
		mesh_box(Vector3(0.30, 0.05, 0.30), Vector3(pos.x, 6.75, pos.z), _steel_dark_mat, Vector3.ZERO, lights)
		var lamp := OmniLight3D.new()
		lamp.position = pos
		lamp.light_color = Color(1.0, 0.24, 0.15)
		lamp.light_energy = 1.9
		lamp.omni_range = 15.0
		lights.add_child(lamp)
		_flicker_lights.append(lamp)
		_flicker_base.append(2.4)
		mesh_box(Vector3(0.30, 0.12, 0.30), pos, _emergency_mat, Vector3.ZERO, lights)
	# Fluorescents freds lineals amb carcassa metàl·lica i tirants
	for pos in [
		Vector3(-18.0, 5.5, 4.0), Vector3(-18.0, 5.5, 20.0),
		Vector3(0.0, 5.5, -14.0), Vector3(0.0, 5.5, 2.0), Vector3(0.0, 5.5, 20.0),
		Vector3(14.0, 5.5, 14.0), Vector3(24.0, 5.5, 22.0),
		Vector3(20.0, 5.5, -16.0), Vector3(24.0, 5.5, -2.0),
		Vector3(-18.0, 5.5, -18.0), Vector3(18.0, 5.5, -8.0),
		Vector3(12.0, 5.5, 22.0), Vector3(-20.0, 5.5, -20.0), Vector3(26.0, 5.5, 20.0),
		Vector3(-26.0, 5.5, 2.0), Vector3(-25.0, 5.5, 11.0), Vector3(-24.0, 5.5, 23.0),
		Vector3(26.0, 5.5, 4.0), Vector3(27.0, 5.5, 13.0), Vector3(10.0, 5.5, 18.0),
		Vector3(28.0, 5.5, -10.0), Vector3(12.0, 5.5, -24.0), Vector3(20.0, 5.5, -24.0),
		Vector3(0.0, 5.5, 28.0 - 4.0), Vector3(0.0, 5.5, 12.0),
	]:
		for x in [-0.65, 0.65]:
			mesh_box(Vector3(0.04, WALL_HEIGHT - pos.y, 0.04), Vector3(pos.x + x, (WALL_HEIGHT + pos.y) * 0.5, pos.z),
				_steel_dark_mat, Vector3.ZERO, lights)
		var cold := OmniLight3D.new()
		cold.position = pos
		cold.light_color = Color(0.78, 0.89, 0.85)
		cold.light_energy = 4.6
		cold.omni_range = 19.0
		cold.omni_attenuation = 1.0
		lights.add_child(cold)
		mesh_box(Vector3(1.7, 0.09, 0.26), pos, _metal_mat, Vector3.ZERO, lights)
		mesh_box(Vector3(1.55, 0.05, 0.16), pos + Vector3(0, -0.055, 0), _cold_light_mat, Vector3.ZERO, lights)
	# Focus fred del quiròfan (a part del focus quirúrgic de l'asset)
	var theatre_fill := OmniLight3D.new()
	theatre_fill.position = Vector3(20.0, 4.6, -20.0)
	theatre_fill.light_color = Color(0.74, 0.88, 0.86)
	theatre_fill.light_energy = 1.6
	theatre_fill.omni_range = 14.0
	lights.add_child(theatre_fill)


# ============================================================================
#  Segona passada: humitats, formigó escrostitzat i bassalls
# ============================================================================

func puddle_pool(parent: Node3D, x: float, z: float, rx: float, rz: float, yaw: float) -> void:
	# Aurèola humida de formigó fosc + bassall brillant amb dos satèl·lits.
	# Cada disc queda en un pla propi (2 mm de separació) per evitar z-fighting.
	for k in range(3):
		var halo := MeshInstance3D.new()
		halo.mesh = MeshFactory.cylinder(1.0, 0.0025, 30)
		halo.material_override = _damp_mat
		var sc := 1.0 if k == 0 else (0.42 if k == 1 else 0.28)
		halo.scale = Vector3(rx * 1.35 * sc, 1.0, rz * 1.35 * sc)
		var off := Vector3.ZERO if k == 0 else Vector3(cos(yaw + float(k) * 2.2) * rx * 1.05, 0.0, sin(yaw + float(k) * 2.2) * rz * 1.05)
		halo.position = Vector3(x, 0.0435 + 0.0018 * float(k), z) + off
		halo.rotation.y = yaw + float(k) * 0.7
		parent.add_child(halo)
		var water := MeshInstance3D.new()
		water.mesh = MeshFactory.cylinder(1.0, 0.003, 30)
		water.material_override = _puddle_mat
		water.scale = Vector3(rx * (0.92 if k == 0 else 0.34), 1.0, rz * (0.92 if k == 0 else 0.34))
		water.position = Vector3(x, 0.0495 + 0.0022 * float(k), z) + off * 0.95
		water.rotation.y = yaw + float(k) * 0.7
		parent.add_child(water)



func _wall_box(parent: Node3D, axis: String, face: float, inward: float, along: float, y: float,
		w: float, h: float, thickness: float, depth_offset: float, mat: Material,
		rot_deg: float = 0.0) -> void:
	# Encastrem cada capa uns mm dins del mur amb un desplaçament determinista
	# per gruix i fondària: així les cares posteriors de capes diferents no
	# comparteixen pla entre elles ni amb la cara del mur.
	var embed := 0.002 + 0.001 * float((int(round(thickness * 1000.0)) + int(round(depth_offset * 1000.0)) * 3) % 7)
	var d := depth_offset - embed
	if axis == "x":
		var pos := Vector3(face + inward * d, y, along)
		var rot := Vector3(deg_to_rad(rot_deg), 0, 0)
		mesh_box(Vector3(thickness, h, w), pos, mat, rot, parent)
	else:
		var pos2 := Vector3(along, y, face + inward * d)
		var rot2 := Vector3(0, 0, deg_to_rad(rot_deg))
		mesh_box(Vector3(w, h, thickness), pos2, mat, rot2, parent)


func wear_patch(parent: Node3D, axis: String, face: float, inward: float, along: float, y: float,
		w: float, h: float, variant: int) -> void:
	# Zona de formigó despellofat amb capes (agregat, humitat i rovell)
	_wall_box(parent, axis, face, inward, along, y, w, h, 0.03, 0.015, _spall_mat)
	_wall_box(parent, axis, face, inward, along + w * 0.10, y - h * 0.08, w * 0.56, h * 0.56, 0.04, 0.030, _concrete_light_mat)
	_wall_box(parent, axis, face, inward, along - w * 0.14, y + h * 0.12, w * 0.28, h * 0.30, 0.04, 0.038, _damp_mat)
	# Ferrícules i regalims de rovell
	for i in range(2):
		var off_a := along + (float(i) - 0.5) * w * 0.55
		var dh := h * (0.9 + 0.4 * float((variant + i) % 2))
		_wall_box(parent, axis, face, inward, off_a, y - h * 0.5 - dh * 0.5 + 0.04,
			0.045 + 0.02 * float(i), dh, 0.022, 0.011, _rust_mat)
	# Esquerdes ramificades
	var crack_ang := 14.0 if variant % 2 == 0 else -11.0
	_wall_box(parent, axis, face, inward, along + w * 0.08, y, 0.025, h * 1.35, 0.018, 0.016, _dark_mat, crack_ang)
	_wall_box(parent, axis, face, inward, along - w * 0.22, y + h * 0.28, 0.02, h * 0.55, 0.018, 0.020, _dark_mat, -crack_ang * 1.8)


func damp_streak(parent: Node3D, axis: String, face: float, inward: float, along: float, center_y: float,
		w: float, h: float) -> void:
	# El regalim no ha de traspassar la cara inferior de la llosa del sostre (6.80)
	center_y = minf(center_y, 6.78 - h * 0.5)
	_wall_box(parent, axis, face, inward, along, center_y, w, h, 0.022, 0.011, _damp_mat)
	_wall_box(parent, axis, face, inward, along + w * 0.25, center_y - h * 0.08, w * 0.45, h * 0.70, 0.026, 0.017, _concrete_dark_mat)
	_wall_box(parent, axis, face, inward, along - w * 0.20, center_y - h * 0.06, 0.035, h * 0.62, 0.028, 0.020, _rust_mat)


func mold_patch(parent: Node3D, axis: String, face: float, inward: float, along: float, y: float,
		w: float, h: float) -> void:
	# Aplicat sobre la cara exterior del sòcol pintat (a ~5 cm de la paret)
	_wall_box(parent, axis, face, inward, along, y, w, h, 0.014, 0.058, _mold_mat)
	_wall_box(parent, axis, face, inward, along + w * 0.45, y - h * 0.20, w * 0.38, h * 0.55, 0.016, 0.061, _damp_mat)
	_wall_box(parent, axis, face, inward, along - w * 0.34, y + h * 0.18, w * 0.22, h * 0.32, 0.016, 0.063, _concrete_mat)
