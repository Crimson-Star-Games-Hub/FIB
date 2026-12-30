class_name AjuntamentShell
extends RefCounted
## Arquitectura Brutalista/Racionalista de l'Ajuntament de El Raso: formigó
## vist, graella estructural funcional, finestres fondes amb persianes, cel ras
## amb nervis i serveis exposats, terratzo gastat, escala de formigó amb barana
## d'acer i roure, atri amb lluerna i senyalització institucional d'acer.

const HALF_X := 10.0
const HALF_Z := 9.0
const FLOORS := 4
const FLOOR_H := 3.8
const ROOF_Y := FLOORS * FLOOR_H
const WALL_H := FLOOR_H - 0.24
const WALL_T := 0.25
const DOOR_H := 2.6
# Marc de porta d'acer: solapa 1,2 cm l'obertura perquè el mur i el sòcol
# quedin dins del volum del marc (sense cares coplanars) i no parpellegin.
const DOOR_FRAME_W := 0.16
const DOOR_FRAME_DEPTH := 0.06
const DOOR_FRAME_OVERLAP := 0.012
const DOOR_FRAME_BOTTOM := 0.020
const DOOR_FRAME_HEAD_Y := DOOR_H - 0.010
const DOOR_FRAME_PLINTH_Y := 0.076

# Cara superior de les rajoles de terratzo respecte del terra de la planta (y
# de la llosa): les rajoles es col·loquen de y a y + FLOOR_TILE_TOP. Les
# catifes i altres peces de terra s'hi han de recolzar per sobre amb marge.
const FLOOR_TILE_TOP := 0.024

const ATRIUM_X0 := -3.0
const ATRIUM_X1 := 3.0
const ATRIUM_Z0 := -4.0
const ATRIUM_Z1 := 4.0

const STAIR_X0 := -9.9
const STAIR_X1 := -5.9
const STAIR_Z0 := -4.4
const STAIR_Z1 := 0.6
const STAIR_STEPS := 10
const STAIR_RISE := FLOOR_H / float(STAIR_STEPS)

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array

# Materials PBR (textures CC0 d'AmbientCG) i vidres/llums de MaterialFactory.
var _concrete_mat: StandardMaterial3D
var _concrete_light_mat: StandardMaterial3D
var _concrete_dark_mat: StandardMaterial3D
var _terrazzo_mat: StandardMaterial3D
var _terrazzo_alt_mat: StandardMaterial3D
var _olive_mat: StandardMaterial3D
var _ochre_mat: StandardMaterial3D
var _cream_mat: StandardMaterial3D
var _wood_mat: StandardMaterial3D
var _plywood_mat: StandardMaterial3D
var _metal_mat: StandardMaterial3D
var _steel_dark_mat: StandardMaterial3D
var _iron_mat: StandardMaterial3D
var _rust_mat: StandardMaterial3D
var _glass_mat: ShaderMaterial
var _dark_mat: StandardMaterial3D
var _paper_mat: StandardMaterial3D
var _red_mat: StandardMaterial3D
var _cold_light_mat: StandardMaterial3D
var _warm_light_mat: StandardMaterial3D


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_create_materials()


func _create_materials() -> void:
	_concrete_mat = PBR_LIBRARY.make(&"concrete")
	_concrete_mat.albedo_color = Color(0.47, 0.46, 0.42)
	_concrete_light_mat = PBR_LIBRARY.make(&"concrete")
	_concrete_light_mat.albedo_color = Color(0.63, 0.60, 0.53)
	_concrete_dark_mat = PBR_LIBRARY.make(&"concrete_dark")
	_concrete_dark_mat.albedo_color = Color(0.22, 0.23, 0.22)
	_terrazzo_mat = PBR_LIBRARY.make(&"marble")
	_terrazzo_mat.albedo_color = Color(0.44, 0.40, 0.33)
	_terrazzo_mat.roughness = 0.9
	_terrazzo_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	_terrazzo_alt_mat = PBR_LIBRARY.make(&"marble")
	_terrazzo_alt_mat.albedo_color = Color(0.34, 0.32, 0.27)
	_terrazzo_alt_mat.roughness = 0.95
	_terrazzo_alt_mat.uv1_scale = Vector3(0.62, 0.62, 0.62)
	_olive_mat = PBR_LIBRARY.make(&"paint_green")
	_olive_mat.albedo_color = Color(0.23, 0.32, 0.22)
	_olive_mat.roughness = 1.0
	_ochre_mat = PBR_LIBRARY.make(&"paint_white")
	_ochre_mat.albedo_color = Color(0.56, 0.41, 0.17)
	_ochre_mat.roughness = 1.0
	_cream_mat = PBR_LIBRARY.make(&"paint_white")
	_cream_mat.albedo_color = Color(0.74, 0.70, 0.58)
	_wood_mat = PBR_LIBRARY.make(&"wood")
	_wood_mat.albedo_color = PBR_LIBRARY.tint_for(&"wood", Color(0.34, 0.23, 0.14))
	_plywood_mat = PBR_LIBRARY.make(&"plywood")
	_rust_mat = PBR_LIBRARY.make(&"rust")
	_metal_mat = MaterialFactory.make_metal(Color(0.30, 0.33, 0.34), 0.45, 73)
	_steel_dark_mat = MaterialFactory.make_metal(Color(0.10, 0.11, 0.12), 0.52, 74)
	_iron_mat = MaterialFactory.make_metal(Color(0.06, 0.065, 0.07), 0.68, 75)
	_glass_mat = MaterialFactory.make_glass(Color(0.24, 0.31, 0.30, 0.5), 78)
	_dark_mat = MaterialFactory.make_material(Color(0.035, 0.04, 0.04), 0.85, 0.0, 0.3, 1.0, 84)
	_paper_mat = MaterialFactory.make_material(Color(0.66, 0.63, 0.52), 0.9, 0.0, 0.2, 1.0, 82)
	_red_mat = MaterialFactory.make_material(Color(0.48, 0.075, 0.055), 0.5, 0.0, 0.3, 1.5, 87)
	_cold_light_mat = MaterialFactory.make_material(Color(0.70, 0.80, 0.76), 0.3, 0.0, 0.3, 1.0, 90)
	_cold_light_mat.emission_enabled = true
	_cold_light_mat.emission = Color(0.80, 0.90, 0.86)
	_cold_light_mat.emission_energy_multiplier = 2.4
	_warm_light_mat = MaterialFactory.make_material(Color(0.96, 0.78, 0.50), 0.3, 0.0, 0.3, 1.0, 91)
	_warm_light_mat.emission_enabled = true
	_warm_light_mat.emission = Color(1.0, 0.80, 0.52)
	_warm_light_mat.emission_energy_multiplier = 2.4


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


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


# ============================================================================
#  Terra de terratzo i rajoles
# ============================================================================

func build_floor() -> void:
	var body := StaticBody3D.new()
	body.name = "Terra"
	_world.add_child(body)
	mesh_box(Vector3(21.0, 0.4, 19.0), Vector3(0, -0.2, 0), _concrete_dark_mat, Vector3.ZERO, body)
	add_collision(body, Vector3(21.0, 0.4, 19.0), Vector3(0, -0.2, 0))


func build_tiles() -> void:
	var tiles := _group("Rajoles")
	tile_rect(-HALF_X, HALF_X, -HALF_Z, HALF_Z, 0.0, 11, tiles)
	# Juntes, clavegueres, reixetes i taques d'ús a la planta baixa.
	for pos in [Vector3(0, 0.03, -6.2), Vector3(4.6, 0.03, 6.4), Vector3(-4.5, 0.03, 5.8), Vector3(8.6, 0.03, 0.0)]:
		mesh_box(Vector3(0.42, 0.008, 0.42), pos, _metal_mat, Vector3.ZERO, tiles)
		for i in range(4):
			mesh_box(Vector3(0.34, 0.004, 0.028), pos + Vector3(0, 0.006, -0.12 + i * 0.08), _steel_dark_mat, Vector3.ZERO, tiles)
	for spec in [
		[Vector3(-3.6, 0.028, 1.8), Vector3(1.8, 0.004, 1.1), 0.4],
		[Vector3(4.9, 0.028, -5.6), Vector3(2.2, 0.004, 1.4), 1.3],
		[Vector3(-6.8, 0.028, 6.3), Vector3(1.5, 0.004, 2.0), 2.2],
	]:
		mesh_box(spec[1], spec[0], _concrete_dark_mat, Vector3(0, float(spec[2]), 0), tiles)
	# Safates i registres de terra
	for pos in [Vector3(-8.8, 0.03, 3.6), Vector3(4.0, 0.03, -3.0), Vector3(7.8, 0.03, 2.6)]:
		mesh_box(Vector3(0.55, 0.01, 0.30), pos, _steel_dark_mat, Vector3.ZERO, tiles)
		mesh_box(Vector3(0.45, 0.004, 0.20), pos + Vector3(0, 0.008, 0), _metal_mat, Vector3.ZERO, tiles)


func tile_rect(x0: float, x1: float, z0: float, z1: float, y: float,
		seed: int, parent: Node3D) -> void:
	var w := x1 - x0
	var d := z1 - z0
	if w <= 0.05 or d <= 0.05:
		return
	var nx := maxi(1, int(round(w / 2.0)))
	var nz := maxi(1, int(round(d / 2.0)))
	var tw := w / float(nx)
	var td := d / float(nz)
	for ix in range(nx):
		for iz in range(nz):
			var x := x0 + tw * (float(ix) + 0.5)
			var z := z0 + td * (float(iz) + 0.5)
			if (ix * 7 + iz * 13 + seed) % 29 == 0:
				# Rajola faltant o malmesa: es veu el morter de formigó.
				mesh_box(Vector3(tw - 0.10, 0.012, td - 0.10), Vector3(x, y + 0.006, z),
					_concrete_light_mat, Vector3.ZERO, parent)
				continue
			var mat := _terrazzo_mat if (ix + iz + seed) % 2 == 0 else _terrazzo_alt_mat
			mesh_box(Vector3(tw - 0.055, FLOOR_TILE_TOP, td - 0.055), Vector3(x, y + FLOOR_TILE_TOP * 0.5, z),
				mat, Vector3.ZERO, parent)


# ============================================================================
#  Murs
# ============================================================================

func build_outer_walls() -> void:
	var walls := _group("Murs exteriors")
	# Parets laterals entre les cares interiors de nord i sud (sense solapar-se).
	wall_along_z(-HALF_X - 0.2, -HALF_Z, HALF_Z, [], 0.0, ROOF_Y, 0.4, DOOR_H, _concrete_mat, walls)
	wall_along_z(HALF_X + 0.2, -HALF_Z, HALF_Z, [], 0.0, ROOF_Y, 0.4, DOOR_H, _concrete_mat, walls)
	wall_along_x(-HALF_Z - 0.2, -HALF_X - 0.4, HALF_X + 0.4, [], 0.0, ROOF_Y, 0.4, DOOR_H, _concrete_mat, walls)
	wall_along_x(HALF_Z + 0.2, -HALF_X - 0.4, HALF_X + 0.4, [Vector2(-1.5, 1.5)], 0.0, ROOF_Y, 0.4, DOOR_H, _concrete_mat, walls)


func build_interior_walls() -> void:
	var walls := _group("Parets interiors")
	for f in range(FLOORS):
		var y := float(f) * FLOOR_H
		var openings_north: Array
		var openings_south: Array
		var openings_east: Array
		match f:
			0:
				openings_north = [[-1.5, 1.5], [6.0, 8.0]]
				openings_south = [[-2.0, 2.0]]
				openings_east = [[-1.5, 1.5]]
			1:
				openings_north = [[-5.5, -3.5], [5.0, 7.0]]
				openings_south = [[-5.5, -3.5], [5.0, 7.0]]
				openings_east = []
			2:
				openings_north = [[-5.5, -3.5], [5.0, 7.0]]
				openings_south = [[-5.5, -3.5], [5.0, 7.0]]
				openings_east = []
			_:
				openings_north = [[5.0, 7.0]]
				openings_south = [[-5.5, -3.5], [5.0, 7.0]]
				openings_east = []
		# El formigó de les parets interiors és una mica més clar que el dels nervis.
		wall_along_x(ATRIUM_Z0, STAIR_X1, HALF_X, _openings(openings_north), y, WALL_H, WALL_T, DOOR_H, _concrete_light_mat, walls)
		wall_along_x(ATRIUM_Z1, -HALF_X, HALF_X, _openings(openings_south), y, WALL_H, WALL_T, DOOR_H, _concrete_light_mat, walls)
		wall_along_z(ATRIUM_X1, ATRIUM_Z0, ATRIUM_Z1, _openings(openings_east), y, WALL_H, WALL_T, DOOR_H, _concrete_light_mat, walls)
		for o in openings_north:
			_door_frame_x(ATRIUM_Z0, float(o[0]), float(o[1]), y, walls)
		for o in openings_south:
			_door_frame_x(ATRIUM_Z1, float(o[0]), float(o[1]), y, walls)
		for o in openings_east:
			_door_frame_z(ATRIUM_X1, float(o[0]), float(o[1]), y, walls)
		# Pilars encastats als encontres de murs, planta a planta.
		for corner in [Vector2(ATRIUM_X1, ATRIUM_Z0), Vector2(ATRIUM_X1, ATRIUM_Z1),
				Vector2(STAIR_X1, ATRIUM_Z0), Vector2(STAIR_X1, ATRIUM_Z1)]:
			mesh_box(Vector3(0.36, WALL_H, 0.36), Vector3(corner.x, y + WALL_H * 0.5, corner.y),
				_concrete_mat, Vector3.ZERO, walls)
			mesh_box(Vector3(0.42, 0.12, 0.42), Vector3(corner.x, y + 1.25, corner.y),
				_concrete_dark_mat, Vector3.ZERO, walls)
			mesh_box(Vector3(0.42, 0.12, 0.42), Vector3(corner.x, y + WALL_H - 0.2, corner.y),
				_concrete_dark_mat, Vector3.ZERO, walls)


func _openings(list: Array) -> Array:
	var out: Array = []
	for o in list:
		out.append(Vector2(float(o[0]), float(o[1])))
	out.sort_custom(func(a, b): return a.x < b.x)
	return out


func wall_along_x(z: float, x0: float, x1: float, gaps: Array, y_base: float,
		height: float, thickness: float, door_h: float, mat: Material, parent: Node3D) -> void:
	for seg in segments(x0, x1, gaps):
		var length: float = seg.y - seg.x
		if length <= 0.01:
			continue
		add_wall_box(parent, (seg.x + seg.y) * 0.5, y_base + height * 0.5, z,
			Vector3(length, height, thickness), mat)
	for gap in gaps:
		var gs: float = maxf(x0, gap.x)
		var ge: float = minf(x1, gap.y)
		if ge <= gs:
			continue
		var h := height - door_h
		if h > 0.01:
			add_wall_box(parent, (gs + ge) * 0.5, y_base + door_h + h * 0.5, z,
				Vector3(ge - gs, h, thickness), mat)


func wall_along_z(x: float, z0: float, z1: float, gaps: Array, y_base: float,
		height: float, thickness: float, door_h: float, mat: Material, parent: Node3D) -> void:
	for seg in segments(z0, z1, gaps):
		var length: float = seg.y - seg.x
		if length <= 0.01:
			continue
		add_wall_box(parent, x, y_base + height * 0.5, (seg.x + seg.y) * 0.5,
			Vector3(thickness, height, length), mat)
	for gap in gaps:
		var gs: float = maxf(z0, gap.x)
		var ge: float = minf(z1, gap.y)
		if ge <= gs:
			continue
		var h := height - door_h
		if h > 0.01:
			add_wall_box(parent, x, y_base + door_h + h * 0.5, (gs + ge) * 0.5,
				Vector3(thickness, h, ge - gs), mat)


func add_wall_box(parent: Node3D, x: float, y: float, z: float, size: Vector3, mat: Material) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(x, y, z)
	parent.add_child(body)
	mesh_box(size, Vector3.ZERO, mat, Vector3.ZERO, body)
	add_collision(body, size)


func segments(a: float, b: float, gaps: Array) -> Array:
	var out: Array = []
	var sorted := gaps.duplicate()
	sorted.sort_custom(func(p, q): return p.x < q.x)
	var cursor := a
	for gap in sorted:
		var gs: float = maxf(a, gap.x)
		var ge: float = minf(b, gap.y)
		if ge <= cursor:
			continue
		if gs > cursor:
			out.append(Vector2(cursor, gs))
		cursor = maxf(cursor, ge)
	if cursor < b:
		out.append(Vector2(cursor, b))
	return out


func in_gaps(value: float, gaps: Array, margin := 0.35) -> bool:
	for gap in gaps:
		if value > gap.x - margin and value < gap.y + margin:
			return true
	return false


# ============================================================================
#  Forjats, nervis i coberta
# ============================================================================

func build_upper_slabs() -> void:
	var slabs := _group("Forjats")
	for f in range(1, FLOORS):
		var y := float(f) * FLOOR_H
		_slab(-HALF_X, HALF_X, -HALF_Z, ATRIUM_Z0, y, 0.24, 20 + f, slabs)
		_slab(-HALF_X, HALF_X, ATRIUM_Z1, HALF_Z, y, 0.24, 30 + f, slabs)
		_slab(ATRIUM_X1, HALF_X, ATRIUM_Z0, ATRIUM_Z1, y, 0.24, 40 + f, slabs)
		_slab(STAIR_X1, ATRIUM_X0, ATRIUM_Z0, ATRIUM_Z1, y, 0.24, 50 + f, slabs)
		_slab(-HALF_X, STAIR_X1, STAIR_Z1, ATRIUM_Z1, y, 0.24, 60 + f, slabs)
	# Coberta massissa de formigó al voltant de la lluerna de l'atri.
	_slab(-HALF_X, HALF_X, -HALF_Z, ATRIUM_Z0, ROOF_Y, 0.30, 0, slabs)
	_slab(-HALF_X, HALF_X, ATRIUM_Z1, HALF_Z, ROOF_Y, 0.30, 0, slabs)
	_slab(ATRIUM_X1, HALF_X, ATRIUM_Z0, ATRIUM_Z1, ROOF_Y, 0.30, 0, slabs)
	_slab(-HALF_X, ATRIUM_X0, ATRIUM_Z0, ATRIUM_Z1, ROOF_Y, 0.30, 0, slabs)
	# Serveis exposats (conductes, safates i canonades) sota cada forjat.
	for f in range(FLOORS):
		var ceil_y := float(f + 1) * FLOOR_H - 0.24
		if f == FLOORS - 1:
			ceil_y = ROOF_Y - 0.30
		_build_services(f, ceil_y, slabs)


func _slab(x0: float, x1: float, z0: float, z1: float, y: float, thickness: float,
		tile_seed: int, parent: Node3D, beams := true) -> void:
	if x1 - x0 <= 0.01 or z1 - z0 <= 0.01:
		return
	_solid_slab(Vector3(x1 - x0, thickness, z1 - z0),
		Vector3((x0 + x1) * 0.5, y - thickness * 0.5, (z0 + z1) * 0.5), parent)
	if tile_seed > 0:
		tile_rect(x0, x1, z0, z1, y, tile_seed, parent)
	if beams:
		_ceiling_beams(x0, x1, z0, z1, y - thickness, parent)


func _solid_slab(size: Vector3, pos: Vector3, parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)
	mesh_box(size, Vector3.ZERO, _concrete_mat, Vector3.ZERO, body)
	add_collision(body, size)


func _ceiling_beams(x0: float, x1: float, z0: float, z1: float, ceil_y: float, parent: Node3D) -> void:
	var w := x1 - x0
	var d := z1 - z0
	var z := z0 + 1.25
	while z < z1 - 0.45:
		mesh_box(Vector3(w, 0.18, 0.16), Vector3((x0 + x1) * 0.5, ceil_y - 0.09, z),
			_concrete_light_mat, Vector3.ZERO, parent)
		z += 2.0
	var x := x0 + 2.1
	while x < x1 - 0.45:
		mesh_box(Vector3(0.14, 0.12, d), Vector3(x, ceil_y - 0.06, (z0 + z1) * 0.5),
			_concrete_dark_mat, Vector3.ZERO, parent)
		x += 2.5


func _build_services(f: int, ceil_y: float, parent: Node3D) -> void:
	var tag := "Planta%d" % f
	var root := Node3D.new()
	root.name = "Serveis_" + tag
	parent.add_child(root)
	# Conductes rectangulars d'acer galvanitzat penjats de tirants.
	for z in [-8.25, 8.25]:
		mesh_box(Vector3(18.0, 0.32, 0.62), Vector3(0, ceil_y - 0.42, z), _metal_mat, Vector3.ZERO, root)
		for x in range(-8, 9, 4):
			mesh_box(Vector3(0.05, 0.34, 0.05), Vector3(float(x), ceil_y - 0.17, z), _steel_dark_mat, Vector3.ZERO, root)
			mesh_box(Vector3(0.70, 0.04, 0.05), Vector3(float(x), ceil_y - 0.25, z), _steel_dark_mat, Vector3.ZERO, root)
		mesh_box(Vector3(1.1, 0.42, 0.70), Vector3(-3.0, ceil_y - 0.42, z), _steel_dark_mat, Vector3.ZERO, root)
		mesh_box(Vector3(1.1, 0.42, 0.70), Vector3(6.0, ceil_y - 0.42, z), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.62, 0.30, 7.2), Vector3(9.05, ceil_y - 0.40, 0), _metal_mat, Vector3.ZERO, root)
	for z in [-3.0, -1.0, 1.0, 3.0]:
		mesh_box(Vector3(0.72, 0.28, 0.05), Vector3(9.05, ceil_y - 0.14, z), _steel_dark_mat, Vector3.ZERO, root)
	# Canonades oxidades i safata de cables amb abraçadores penjades del forjat.
	mesh_cylinder(0.075, 17.0, Vector3(0, ceil_y - 0.36, -7.55), _rust_mat, Vector3(0, 0, deg_to_rad(90.0)), root)
	mesh_cylinder(0.06, 17.0, Vector3(0, ceil_y - 0.34, 7.55), _rust_mat, Vector3(0, 0, deg_to_rad(90.0)), root)
	mesh_cylinder(0.05, 7.0, Vector3(8.55, ceil_y - 0.33, 0), _rust_mat, Vector3(deg_to_rad(90.0), 0, 0), root)
	for px in range(-8, 9, 4):
		for pz in [-7.55, 7.55]:
			mesh_box(Vector3(0.06, 0.30, 0.22), Vector3(float(px), ceil_y - 0.15, pz), _steel_dark_mat, Vector3.ZERO, root)
	for pz in [-3.0, -1.0, 1.0, 3.0]:
		mesh_box(Vector3(0.20, 0.30, 0.06), Vector3(8.55, ceil_y - 0.15, pz), _steel_dark_mat, Vector3.ZERO, root)
	for z in [-8.25, 8.25]:
		for px in range(-8, 9, 4):
			mesh_box(Vector3(0.05, 0.30, 0.40), Vector3(float(px), ceil_y - 0.15, z), _steel_dark_mat, Vector3.ZERO, root)
	for z in [-7.9, 7.9]:
		mesh_box(Vector3(17.0, 0.06, 0.36), Vector3(0, ceil_y - 0.28, z), _steel_dark_mat, Vector3.ZERO, root)
	# Descàrregues verticals i caixes de derivació a les cantonades.
	for spec in [[Vector3(-9.72, 0.0, -8.7), 0.0], [Vector3(9.72, 0.0, 8.7), 0.0],
			[Vector3(2.72, 0.0, -3.7), 0.0], [Vector3(-5.62, 0.0, 3.72), 0.0]]:
		var bx: float = spec[0].x
		var bz: float = spec[0].z
		mesh_box(Vector3(0.06, 3.0, 0.06), Vector3(bx, ceil_y - 1.5, bz), _steel_dark_mat, Vector3.ZERO, root)
		mesh_box(Vector3(0.26, 0.30, 0.10), Vector3(bx, ceil_y - 1.2, bz), _metal_mat, Vector3.ZERO, root)


# ============================================================================
#  Escala de formigó i baranes
# ============================================================================

func build_stairs() -> void:
	var stairs := _group("Escala")
	var x_center := (STAIR_X0 + STAIR_X1) * 0.5
	var width := STAIR_X1 - STAIR_X0
	var run := STAIR_Z1 - STAIR_Z0
	var slope := atan(FLOOR_H / run)
	# El darrer esglaó és la llosa del replà: només construïm els graons reals
	# (STAIR_STEPS - 1) i tanquem el front amb un riser encastat a la llosa.
	var step_count := STAIR_STEPS - 1
	var last_top := STAIR_RISE * float(step_count)
	var riser_thick := 0.16
	# Els stringers queden sota l'aresta inferior dels graons (sense travessar
	# els graons ni el replà) i s'encasten dins la llosa pels dos extrems.
	var stringer_h := 0.40
	var stringer_len := sqrt(run * run + FLOOR_H * FLOOR_H)
	var stringer_z := (STAIR_Z0 + STAIR_Z1) * 0.5
	var soffit_slope := STAIR_RISE / 0.5
	var stringer_y := (soffit_slope * (0.5 - stringer_z)) - (stringer_h * 0.5) / cos(slope)
	for f in range(FLOORS - 1):
		var base_y := float(f) * FLOOR_H
		for i in range(step_count):
			var h := STAIR_RISE * float(i + 1)
			var z := 0.25 - 0.5 * float(i)
			_solid_step(Vector3(width, STAIR_RISE, 0.5), Vector3(x_center, base_y + h - STAIR_RISE * 0.5, z), stairs)
			# Graó de terratzo amb nas d'acer i faixa ocra cada tres graons.
			mesh_box(Vector3(width - 0.08, 0.012, 0.52), Vector3(x_center, base_y + h + 0.006, z),
				_terrazzo_mat, Vector3.ZERO, stairs)
			mesh_box(Vector3(width - 0.12, 0.008, 0.045), Vector3(x_center, base_y + h + 0.016, z + 0.235),
				_steel_dark_mat, Vector3.ZERO, stairs)
			if i % 3 == 0:
				mesh_box(Vector3(width - 0.4, 0.006, 0.06), Vector3(x_center, base_y + h + 0.016, z + 0.16),
					_ochre_mat, Vector3.ZERO, stairs)
		# Riser final: tancat entre el darrer graó i la llosa, 6 mm per sota
		# de la cara superior del formigó i encastat 13 cm dins la llosa.
		var riser_bottom := base_y + last_top - 0.02
		var riser_top := base_y + FLOOR_H - 0.006
		_solid_step(Vector3(width, riser_top - riser_bottom, riser_thick),
			Vector3(x_center, (riser_bottom + riser_top) * 0.5, ATRIUM_Z0 - 0.05), stairs)
		for sx in [STAIR_X0 + 0.12, STAIR_X1 - 0.12]:
			mesh_box(Vector3(0.22, stringer_h, stringer_len),
				Vector3(sx, base_y + stringer_y, stringer_z),
				_concrete_dark_mat, Vector3(slope, 0.0, 0.0), stairs)
		# Barrera invisible al costat est del tram (la barana és decorativa).
		var side_guard := StaticBody3D.new()
		side_guard.position = Vector3(STAIR_X1 - 0.05, base_y + FLOOR_H * 0.5 + 0.55, -2.0)
		side_guard.rotation.x = slope
		stairs.add_child(side_guard)
		add_collision(side_guard, Vector3(0.12, 1.2, 6.4))
		# Barana d'acer amb passamà de roure encastat a la caixa de l'escala.
		for i in range(STAIR_STEPS):
			var h2 := STAIR_RISE * float(i + 1)
			var z2 := 0.25 - 0.5 * float(i)
			mesh_box(Vector3(0.045, 0.95, 0.045), Vector3(STAIR_X1 + 0.06, base_y + h2 + 0.475, z2),
				_steel_dark_mat, Vector3.ZERO, stairs)
		var rail_len := sqrt(5.0 * 5.0 + FLOOR_H * FLOOR_H)
		mesh_box(Vector3(0.075, 0.075, rail_len), Vector3(STAIR_X1 + 0.06, base_y + FLOOR_H * 0.5 + 1.0, -2.0),
			_wood_mat, Vector3(slope, 0.0, 0.0), stairs)
		mesh_box(Vector3(0.05, 0.05, rail_len), Vector3(STAIR_X1 + 0.06, base_y + FLOOR_H * 0.5 + 0.55, -2.0),
			_steel_dark_mat, Vector3(slope, 0.0, 0.0), stairs)
	# Sòcol lateral de formigó a la caixa de l'escala.
	var side := StaticBody3D.new()
	side.position = Vector3(STAIR_X0 - 0.05, FLOOR_H * 1.5, -1.9)
	stairs.add_child(side)
	mesh_box(Vector3(0.25, FLOOR_H * 3.0, 5.0), Vector3.ZERO, _concrete_mat, Vector3.ZERO, side)
	add_collision(side, Vector3(0.25, FLOOR_H * 3.0, 5.0))


func _solid_step(size: Vector3, pos: Vector3, parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)
	mesh_box(size, Vector3.ZERO, _concrete_mat, Vector3.ZERO, body)
	add_collision(body, size)


func build_railings() -> void:
	var rails := _group("Baranes")
	for f in range(1, FLOORS):
		var y := float(f) * FLOOR_H
		var x := ATRIUM_X0
		# Sòcol de formigó i barana d'acer amb passamà de roure.
		mesh_box(Vector3(0.16, 0.14, 8.0), Vector3(x, y + 0.07, 0.0), _concrete_dark_mat, Vector3.ZERO, rails)
		mesh_box(Vector3(0.05, 0.05, 8.0), Vector3(x, y + 0.22, 0.0), _steel_dark_mat, Vector3.ZERO, rails)
		var z := -3.5
		while z <= 3.51:
			mesh_box(Vector3(0.045, 0.92, 0.045), Vector3(x, y + 0.60, z), _steel_dark_mat, Vector3.ZERO, rails)
			z += 1.0
		z = -3.25
		while z <= 3.26:
			mesh_box(Vector3(0.022, 0.72, 0.022), Vector3(x, y + 0.60, z), _steel_dark_mat, Vector3.ZERO, rails)
			z += 0.25
		mesh_box(Vector3(0.08, 0.07, 8.0), Vector3(x, y + 1.02, 0.0), _steel_dark_mat, Vector3.ZERO, rails)
		mesh_box(Vector3(0.12, 0.04, 8.0), Vector3(x, y + 1.075, 0.0), _wood_mat, Vector3.ZERO, rails)
		# Barrera invisible perquè no es pugui travessar la barana de l'atri.
		var void_guard := StaticBody3D.new()
		void_guard.position = Vector3(x, y + 0.55, 0.0)
		rails.add_child(void_guard)
		add_collision(void_guard, Vector3(0.12, 1.1, 8.0))
		# La boca nord del forat de l'escala queda oberta cap al tram inferior.


# ============================================================================
#  Finestres fondes amb persianes
# ============================================================================

func build_windows() -> void:
	var windows := _group("Finestres")
	for f in range(FLOORS):
		var y := float(f) * FLOOR_H + 1.85
		for x in [-7.0, -3.5, 3.5, 7.0]:
			window(Vector3(x, y, -HALF_Z + 0.07), 0.0, windows)
			if absf(x) > 3.0:
				window(Vector3(x, y, HALF_Z - 0.07), PI, windows)
		for z in [-6.5, -2.0, 2.0, 6.5]:
			window(Vector3(-HALF_X + 0.07, y, z), PI * 0.5, windows)
			window(Vector3(HALF_X - 0.07, y, z), -PI * 0.5, windows)


func window(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var win := Node3D.new()
	win.position = pos
	win.rotation.y = yaw
	parent.add_child(win)
	# Marc profund de formigó
	mesh_box(Vector3(2.16, 0.24, 0.34), Vector3(0, 1.28, 0.17), _concrete_dark_mat, Vector3.ZERO, win)
	mesh_box(Vector3(2.22, 0.20, 0.48), Vector3(0, -1.29, 0.24), _concrete_light_mat, Vector3.ZERO, win)
	for sx in [-0.96, 0.96]:
		mesh_box(Vector3(0.28, 2.86, 0.34), Vector3(sx, 0, 0.17), _concrete_dark_mat, Vector3.ZERO, win)
	# Fusteria d'acer i vidre brut amb fons fosc
	mesh_box(Vector3(1.60, 2.32, 0.03), Vector3(0, 0, 0.055), _dark_mat, Vector3.ZERO, win)
	mesh_box(Vector3(1.56, 2.28, 0.024), Vector3(0, 0, 0.10), _glass_mat, Vector3.ZERO, win)
	for sx in [-0.80, 0.80]:
		mesh_box(Vector3(0.06, 2.34, 0.08), Vector3(sx, 0, 0.12), _steel_dark_mat, Vector3.ZERO, win)
	for sy in [-1.15, 1.15, 0.35]:
		mesh_box(Vector3(1.64, 0.055, 0.07), Vector3(0, sy, 0.12), _steel_dark_mat, Vector3.ZERO, win)
	for sx in [-0.27, 0.27]:
		mesh_box(Vector3(0.045, 2.34, 0.06), Vector3(sx, 0, 0.12), _steel_dark_mat, Vector3.ZERO, win)
	# Persianes, taulons i brutícia segons la finestra
	var hash := int(absf(pos.x * 3.0 + pos.z * 7.0 + pos.y * 2.0)) % 5
	if hash != 3:
		var slats := 7 if hash != 0 else 11
		for i in range(slats):
			mesh_box(Vector3(1.50, 0.028, 0.075), Vector3(0, 1.05 - float(i) * 0.085, 0.16),
				_cream_mat, Vector3(deg_to_rad(28.0), 0, 0), win)
	elif hash == 2:
		mesh_box(Vector3(1.48, 0.22, 0.04), Vector3(0.0, -0.42, 0.15),
			_plywood_mat, Vector3(0, 0, deg_to_rad(-6.0)), win)
		mesh_box(Vector3(1.38, 0.20, 0.04), Vector3(0.05, 0.44, 0.15),
			_plywood_mat, Vector3(0, 0, deg_to_rad(5.0)), win)
	mesh_box(Vector3(1.50, 0.03, 0.05), Vector3(0, -1.21, 0.30), _rust_mat, Vector3.ZERO, win)


# ============================================================================
#  Marcs de porta i detalls de paret
# ============================================================================

func _door_frame_x(z: float, x0: float, x1: float, y: float, parent: Node3D) -> void:
	var frame := Node3D.new()
	frame.name = "MarcPorta"
	parent.add_child(frame)
	var board_w := DOOR_FRAME_W
	var depth := DOOR_FRAME_DEPTH
	var face_off := WALL_T * 0.5 + 0.02
	var side_h := DOOR_FRAME_HEAD_Y - DOOR_FRAME_BOTTOM
	var side_y := (DOOR_FRAME_HEAD_Y + DOOR_FRAME_BOTTOM) * 0.5
	var lintel_w := (x1 - x0) + (board_w - DOOR_FRAME_OVERLAP) * 2.0
	for side in [-1.0, 1.0]:
		var zf := z + float(side) * face_off
		for x in [x0 - board_w * 0.5 + DOOR_FRAME_OVERLAP, x1 + board_w * 0.5 - DOOR_FRAME_OVERLAP]:
			mesh_box(Vector3(board_w, side_h, depth), Vector3(x, y + side_y, zf),
				_steel_dark_mat, Vector3.ZERO, frame)
			mesh_box(Vector3(0.22, 0.10, 0.09), Vector3(x, y + DOOR_FRAME_PLINTH_Y, zf),
				_metal_mat, Vector3.ZERO, frame)
		mesh_box(Vector3(lintel_w, 0.17, 0.065),
			Vector3((x0 + x1) * 0.5, y + DOOR_FRAME_HEAD_Y + 0.085, zf),
			_steel_dark_mat, Vector3.ZERO, frame)
	mesh_box(Vector3(x1 - x0 + 0.1, 0.012, 0.18), Vector3((x0 + x1) * 0.5, y + 0.032, z),
		_metal_mat, Vector3.ZERO, frame)


func _door_frame_z(x: float, z0: float, z1: float, y: float, parent: Node3D) -> void:
	var frame := Node3D.new()
	frame.name = "MarcPorta"
	parent.add_child(frame)
	var board_w := DOOR_FRAME_W
	var depth := DOOR_FRAME_DEPTH
	var face_off := WALL_T * 0.5 + 0.02
	var side_h := DOOR_FRAME_HEAD_Y - DOOR_FRAME_BOTTOM
	var side_y := (DOOR_FRAME_HEAD_Y + DOOR_FRAME_BOTTOM) * 0.5
	var lintel_w := (z1 - z0) + (board_w - DOOR_FRAME_OVERLAP) * 2.0
	for side in [-1.0, 1.0]:
		var xf := x + float(side) * face_off
		for z in [z0 - board_w * 0.5 + DOOR_FRAME_OVERLAP, z1 + board_w * 0.5 - DOOR_FRAME_OVERLAP]:
			mesh_box(Vector3(depth, side_h, board_w), Vector3(xf, y + side_y, z),
				_steel_dark_mat, Vector3.ZERO, frame)
			mesh_box(Vector3(0.09, 0.10, 0.22), Vector3(xf, y + DOOR_FRAME_PLINTH_Y, z),
				_metal_mat, Vector3.ZERO, frame)
		mesh_box(Vector3(0.065, 0.17, lintel_w),
			Vector3(xf, y + DOOR_FRAME_HEAD_Y + 0.085, (z0 + z1) * 0.5),
			_steel_dark_mat, Vector3.ZERO, frame)
	mesh_box(Vector3(0.18, 0.012, z1 - z0 + 0.1), Vector3(x, y + 0.032, (z0 + z1) * 0.5),
		_metal_mat, Vector3.ZERO, frame)


func build_wall_details() -> void:
	var details := _group("Detalls de paret")
	# Sòcol pintat verd oliva als murs interiors, amb pintura escrostonada.
	for f in range(FLOORS):
		var y := float(f) * FLOOR_H
		var on := _openings([[ -1.5, 1.5], [6.0, 8.0]] if f == 0 else [[-5.5, -3.5], [5.0, 7.0]])
		var os := _openings([[-2.0, 2.0]] if f == 0 else [[-5.5, -3.5], [5.0, 7.0]])
		var oe := _openings([[-1.5, 1.5]] if f == 0 else [])
		wainscot_x(ATRIUM_Z0, STAIR_X1, HALF_X, on, y, details)
		wainscot_x(ATRIUM_Z1, -HALF_X, HALF_X, os, y, details)
		wainscot_z(ATRIUM_X1, ATRIUM_Z0, ATRIUM_Z1, oe, y, details)
		# Encofrats de formigó (línies i forats de tirant) a les cares interiors.
		formwork_x(ATRIUM_Z0, STAIR_X1, HALF_X, on, y, details)
		formwork_x(ATRIUM_Z1, -HALF_X, HALF_X, os, y, details)
		formwork_z(ATRIUM_X1, ATRIUM_Z0, ATRIUM_Z1, oe, y, details)
	# Sòcol perimetral de formigó a les parets exteriors.
	for spec in [
		[Vector3(19.9, 0.14, 0.04), Vector3(0, 0.07, -HALF_Z + 0.025)],
		[Vector3(19.9, 0.14, 0.04), Vector3(0, 0.07, HALF_Z - 0.025)],
		[Vector3(0.04, 0.14, 17.9), Vector3(-HALF_X + 0.025, 0.07, 0)],
		[Vector3(0.04, 0.14, 17.9), Vector3(HALF_X - 0.025, 0.07, 0)],
	]:
		mesh_box(spec[0], spec[1], _concrete_dark_mat, Vector3.ZERO, details)
	# Peces d'acer i pintura ocra a l'atri: faixa de planta i portes.
	# La faixa d'acer acompanya les baranes de les galeries (plantes 1..3):
	# a la planta baixa no hi ha barana i la faixa quedaria flotant a l'aire.
	for f in range(1, FLOORS):
		var y := float(f) * FLOOR_H
		# Franges horitzontals d'acer als ampits de la galeria.
		mesh_box(Vector3(0.04, 0.16, 7.8), Vector3(ATRIUM_X0 + 0.085, y + 1.06, 0.0), _metal_mat, Vector3.ZERO, details)
	# Conductes i canonades encastats a les parets, extintors i boques d'incendi.
	for spec in [
		[Vector3(-9.96, 2.95, -6.5), Vector3(0.07, 0.07, 8.4)],
		[Vector3(9.96, 2.75, 2.0), Vector3(0.07, 0.07, 10.0)],
		[Vector3(-7.0, 3.1, -8.96), Vector3(5.0, 0.07, 0.07)],
		[Vector3(5.0, 3.0, 8.96), Vector3(8.0, 0.07, 0.07)],
	]:
		mesh_box(spec[1], spec[0], _rust_mat, Vector3.ZERO, details)
	# Esquerdes, taques d'humitat i formigó despellofat
	for spec in [
		[Vector3(-9.97, 2.6, 4.6), Vector3(0.02, 1.6, 1.8), _concrete_light_mat],
		[Vector3(9.97, 3.2, -5.5), Vector3(0.02, 1.4, 2.0), _concrete_dark_mat],
		[Vector3(-2.2, 2.4, -8.97), Vector3(1.4, 1.2, 0.02), _concrete_light_mat],
		[Vector3(4.6, 2.2, 8.97), Vector3(1.8, 1.4, 0.02), _concrete_dark_mat],
		[Vector3(7.0, float(FLOOR_H) * 2.0 + 2.6, -8.97), Vector3(1.6, 1.0, 0.02), _concrete_dark_mat],
		[Vector3(2.87, float(FLOOR_H) * 3.0 + 2.0, 2.0), Vector3(0.02, 1.4, 1.5), _concrete_light_mat],
	]:
		mesh_box(spec[1], spec[0], spec[2], Vector3.ZERO, details)
	# Extintors encastats uns 2 cm a la paret (la placa del darrere no flota).
	# El de la planta primera va a la paret sud del despatx de regidors, que
	# és accessible: abans penjava a la cara oest del mur x=3, sobre el buit de
	# l'atri, on no s'hi pot arribar.
	wall_extinguisher(Vector3(-10.02, 1.1, 1.0), PI * 0.5, details)
	wall_extinguisher(Vector3(4.5, 1.1, 9.02), PI, details)
	wall_extinguisher(Vector3(8.2, float(FLOOR_H) + 1.1, 3.895), PI, details)
	# Tauler elèctric i boques d'incendi encastades
	mesh_box(Vector3(0.86, 1.10, 0.14), Vector3(-9.94, 1.75, 7.6), _metal_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.98, 1.24, 0.08), Vector3(-9.97, 1.75, 7.6), _steel_dark_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.20, 0.24, 0.025), Vector3(-9.87, 2.02, 7.6), _red_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.14, 0.18, 0.03), Vector3(-9.865, 1.60, 7.6), _dark_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.72, 0.82, 0.16), Vector3(9.93, float(FLOOR_H) + 1.5, -7.0), _red_mat, Vector3.ZERO, details)
	mesh_box(Vector3(0.58, 0.52, 0.03), Vector3(9.86, float(FLOOR_H) + 1.56, -7.0), _glass_mat, Vector3.ZERO, details)


func wainscot_x(z: float, x0: float, x1: float, gaps: Array, y: float, parent: Node3D) -> void:
	for seg in segments(x0, x1, gaps):
		var length: float = seg.y - seg.x
		if length <= 0.02:
			continue
		var mid: float = (seg.x + seg.y) * 0.5
		for side in [-1.0, 1.0]:
			var zf := z + float(side) * (WALL_T * 0.5 + 0.012)
			mesh_box(Vector3(length, 1.10, 0.024), Vector3(mid, y + 0.56, zf), _olive_mat, Vector3.ZERO, parent)
			mesh_box(Vector3(length, 0.055, 0.045), Vector3(mid, y + 1.14, zf + float(side) * 0.008),
				_steel_dark_mat, Vector3.ZERO, parent)
			mesh_box(Vector3(length, 0.05, 0.035), Vector3(mid, y + 0.03, zf), _concrete_dark_mat, Vector3.ZERO, parent)
			if length > 1.8:
				for c in range(maxi(1, int(length / 2.6))):
					var cx: float = seg.x + (float(c) + 0.5) * length / float(maxi(1, int(length / 2.6)))
					mesh_box(Vector3(0.42, 0.32, 0.012), Vector3(cx, y + 0.55, zf + float(side) * 0.014),
						_concrete_light_mat, Vector3.ZERO, parent)


func wainscot_z(x: float, z0: float, z1: float, gaps: Array, y: float, parent: Node3D) -> void:
	for seg in segments(z0, z1, gaps):
		var length: float = seg.y - seg.x
		if length <= 0.02:
			continue
		var mid: float = (seg.x + seg.y) * 0.5
		for side in [-1.0, 1.0]:
			var xf := x + float(side) * (WALL_T * 0.5 + 0.012)
			mesh_box(Vector3(0.024, 1.10, length), Vector3(xf, y + 0.56, mid), _olive_mat, Vector3.ZERO, parent)
			mesh_box(Vector3(0.045, 0.055, length), Vector3(xf + float(side) * 0.008, y + 1.14, mid),
				_steel_dark_mat, Vector3.ZERO, parent)
			mesh_box(Vector3(0.035, 0.05, length), Vector3(xf, y + 0.03, mid), _concrete_dark_mat, Vector3.ZERO, parent)
			if length > 1.8:
				for c in range(maxi(1, int(length / 2.6))):
					var cz: float = seg.x + (float(c) + 0.5) * length / float(maxi(1, int(length / 2.6)))
					mesh_box(Vector3(0.012, 0.32, 0.42), Vector3(xf + float(side) * 0.014, y + 0.55, cz),
						_concrete_light_mat, Vector3.ZERO, parent)


func formwork_x(z: float, x0: float, x1: float, gaps: Array, y: float, parent: Node3D) -> void:
	for level in [1.45, 2.55]:
		for side in [-1.0, 1.0]:
			var zf := z + float(side) * (WALL_T * 0.5 + 0.028)
			for seg in segments(x0, x1, gaps):
				var length: float = seg.y - seg.x
				if length <= 0.3:
					continue
				mesh_box(Vector3(length, 0.018, 0.012), Vector3((seg.x + seg.y) * 0.5, y + float(level), zf),
					_concrete_dark_mat, Vector3.ZERO, parent)
				var count := int(length / 1.4)
				for i in range(count + 1):
					var hx: float = seg.x + 0.35 + float(i) * 1.4
					if hx > seg.y - 0.2:
						break
					mesh_cylinder(0.028, 0.018, Vector3(hx, y + float(level), zf + float(side) * 0.008),
						_dark_mat, Vector3(PI * 0.5, 0, 0), parent)


func formwork_z(x: float, z0: float, z1: float, gaps: Array, y: float, parent: Node3D) -> void:
	for level in [1.45, 2.55]:
		for side in [-1.0, 1.0]:
			var xf := x + float(side) * (WALL_T * 0.5 + 0.028)
			for seg in segments(z0, z1, gaps):
				var length: float = seg.y - seg.x
				if length <= 0.3:
					continue
				mesh_box(Vector3(0.012, 0.018, length), Vector3(xf, y + float(level), (seg.x + seg.y) * 0.5),
					_concrete_dark_mat, Vector3.ZERO, parent)
				var count := int(length / 1.4)
				for i in range(count + 1):
					var hz: float = seg.x + 0.35 + float(i) * 1.4
					if hz > seg.y - 0.2:
						break
					mesh_cylinder(0.028, 0.018, Vector3(xf + float(side) * 0.008, y + float(level), hz),
						_dark_mat, Vector3(0, 0, PI * 0.5), parent)


func wall_extinguisher(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Extintor"
	root.set_meta(&"fib_wall_extinguisher", true)
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(Vector3(0.30, 0.08, 0.12), Vector3(0, 0.26, 0.06), _steel_dark_mat, Vector3.ZERO, root)
	mesh_cylinder(0.11, 0.55, Vector3(0, 0, 0.2), _red_mat, Vector3.ZERO, root)
	mesh_cylinder(0.035, 0.12, Vector3(0, 0.33, 0.2), _dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.06, 0.28, 0.04), Vector3(0.11, 0.2, 0.24), _dark_mat,
		Vector3(0, 0, deg_to_rad(-20.0)), root)


# ============================================================================
#  Lluerna, il·luminació i rètols
# ============================================================================

func build_skylight() -> void:
	var sky := _group("Lluerna")
	# Claraboia de vidre amb graella d'acer i oculus de formigó.
	mesh_box(Vector3(ATRIUM_X1 - ATRIUM_X0, 0.05, ATRIUM_Z1 - ATRIUM_Z0),
		Vector3(0, ROOF_Y + 0.04, 0), _glass_mat, Vector3.ZERO, sky)
	for x in [-3.0, -1.5, 0.0, 1.5, 3.0]:
		mesh_box(Vector3(0.10, 0.18, ATRIUM_Z1 - ATRIUM_Z0), Vector3(x, ROOF_Y + 0.02, 0),
			_steel_dark_mat, Vector3.ZERO, sky)
	for z in [-4.0, -2.4, -0.8, 0.8, 2.4, 4.0]:
		mesh_box(Vector3(ATRIUM_X1 - ATRIUM_X0, 0.16, 0.09), Vector3(0, ROOF_Y + 0.02, z),
			_steel_dark_mat, Vector3.ZERO, sky)
	# Corretja perimetral de formigó
	for spec in [
		[Vector3(6.7, 0.38, 0.30), Vector3(0, ROOF_Y - 0.05, ATRIUM_Z0 - 0.15)],
		[Vector3(6.7, 0.38, 0.30), Vector3(0, ROOF_Y - 0.05, ATRIUM_Z1 + 0.15)],
		[Vector3(0.30, 0.38, 8.3), Vector3(ATRIUM_X0 - 0.15, ROOF_Y - 0.05, 0)],
		[Vector3(0.30, 0.38, 8.3), Vector3(ATRIUM_X1 + 0.15, ROOF_Y - 0.05, 0)],
	]:
		mesh_box(spec[0], spec[1], _concrete_dark_mat, Vector3.ZERO, sky)
	# Llum d'atri penjada: anell d'acer amb tubs fluorescents
	var ring_y := ROOF_Y - 3.1
	for i in range(16):
		var a := TAU * float(i) / 16.0
		var a2 := TAU * float(i + 1) / 16.0
		var p0 := Vector3(cos(a) * 1.45, ring_y, sin(a) * 1.45)
		var p1 := Vector3(cos(a2) * 1.45, ring_y, sin(a2) * 1.45)
		var mid := (p0 + p1) * 0.5
		var seg_len := p0.distance_to(p1) + 0.04
		var yaw := atan2(p1.x - p0.x, p1.z - p0.z)
		mesh_box(Vector3(0.10, 0.10, seg_len), mid, _steel_dark_mat, Vector3(0, yaw, 0), sky)
		var mid_in := Vector3(mid.x * 0.94, mid.y, mid.z * 0.94)
		mid_in.y -= 0.06
		mesh_box(Vector3(0.06, 0.05, seg_len - 0.10), mid_in, _cold_light_mat, Vector3(0, yaw, 0), sky)
	for i in range(4):
		var a := TAU * float(i) / 4.0 + PI * 0.25
		var p := Vector3(cos(a) * 1.45, (ring_y + ROOF_Y) * 0.5, sin(a) * 1.45)
		mesh_box(Vector3(0.04, ROOF_Y - ring_y, 0.04), p, _steel_dark_mat, Vector3.ZERO, sky)
	# Llum càlida que cau per l'atri des de la lluerna.
	var atrium := OmniLight3D.new()
	atrium.position = Vector3(0, ring_y - 0.3, 0)
	atrium.light_color = Color(1.0, 0.86, 0.64)
	atrium.light_energy = 2.4
	atrium.omni_range = 26.0
	atrium.shadow_enabled = true
	sky.add_child(atrium)
	var daylight := OmniLight3D.new()
	daylight.position = Vector3(0, ROOF_Y - 1.0, 0)
	daylight.light_color = Color(0.86, 0.91, 0.95)
	daylight.light_energy = 1.4
	daylight.omni_range = 20.0
	sky.add_child(daylight)


func build_lights() -> void:
	var lights := _group("Llums")
	for f in range(FLOORS):
		var y := float(f) * FLOOR_H
		var ceil_y := y + (WALL_H if f < FLOORS - 1 else WALL_H - 0.06)
		var fy := ceil_y - 0.34
		var specs := [
			[Vector3(-5.6, fy, -6.5), Color(1.0, 0.84, 0.60), 2.8, false],
			[Vector3(5.6, fy, -6.5), Color(1.0, 0.84, 0.60), 2.8, false],
			[Vector3(-5.6, fy, 6.5), Color(1.0, 0.84, 0.60), 2.8, false],
			[Vector3(5.6, fy, 6.5), Color(1.0, 0.84, 0.60), 2.8, false],
			[Vector3(6.5, fy, 0.0), Color(0.86, 0.91, 0.86), 2.6, false],
			[Vector3(-4.45, fy, 1.8), Color(1.0, 0.82, 0.58), 2.4, false],
		]
		# Alguns fluorescents estan fosos: deixen la sala mig a les fosques.
		if f == 1:
			specs[2][3] = true
		if f == 2:
			specs[4][3] = true
		if f == 3:
			specs[0][1] = Color(1.0, 0.78, 0.48)
		for spec in specs:
			var pos: Vector3 = spec[0]
			var dead := bool(spec[3])
			for sx in [-0.62, 0.62]:
				mesh_box(Vector3(0.035, ceil_y - pos.y + 0.02, 0.035), Vector3(pos.x + sx, (ceil_y + pos.y) * 0.5, pos.z),
					_steel_dark_mat, Vector3.ZERO, lights)
			mesh_box(Vector3(1.56, 0.08, 0.26), pos, _metal_mat, Vector3.ZERO, lights)
			mesh_box(Vector3(1.42, 0.05, 0.15), pos + Vector3(0, -0.055, 0),
				_dark_mat if dead else _warm_light_mat, Vector3.ZERO, lights)
			if dead:
				continue
			var light := OmniLight3D.new()
			light.position = pos + Vector3(0, -0.32, 0)
			light.light_color = spec[1]
			light.light_energy = float(spec[2])
			light.omni_range = 12.5
			light.shadow_enabled = false
			lights.add_child(light)
			if (f == 1 and pos.z < 0.0) or (f == 2 and pos.x > 0.0 and absf(pos.z) < 1.0):
				_flicker_lights.append(light)
				_flicker_base.append(float(spec[2]))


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
	var style := "civic"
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
	mesh_box(Vector3(2.3, 0.04, 0.02), Vector3(0, 0.18, 0.085), _ochre_mat, Vector3.ZERO, root)
	mesh_box(Vector3(2.3, 0.04, 0.02), Vector3(0, -0.18, 0.085), _ochre_mat, Vector3.ZERO, root)
	if SignLibrary.make_face(root, text, Vector2(2.4, 0.5), Vector3(0, 0, 0.09),
			"civic_way", {"name": "CaraFletxa"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = 44
	label.modulate = Color(0.88, 0.86, 0.76)
	label.position = Vector3(0, 0, 0.09)
	label.pixel_size = 0.006
	root.add_child(label)
