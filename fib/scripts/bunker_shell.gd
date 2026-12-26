class_name BunkerShell
extends RefCounted
## Arquitectura Brutalista/Racionalista del búnker de l'Inhibidor: formigó
## armat vist, sostres nervats, portals amb llinda, sòcols pintats olive,
## juntes d'expansió i canonades/serveis vistos. Conserva exactament les
## coordenades de sales, portes i punts de joc de l'antic `bunker_world.gd`.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

const FLOOR_H := 3.4
const WALL_T := 0.4
const TUNNEL_Z0 := 8.2
const TUNNEL_Z1 := 16.2
const LOBBY_Z0 := -6.2
const LOBBY_Z1 := 8.2
const CORRIDOR_Z0 := -12.2
const CORRIDOR_Z1 := -6.2
const CONTROL_Z0 := -28.2
const CONTROL_Z1 := -12.2

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()
var _wall_seq := 0

var concrete_mat: StandardMaterial3D
var concrete_dark_mat: StandardMaterial3D
var concrete_wet_mat: StandardMaterial3D
var paint_olive_mat: StandardMaterial3D
var hazard_yellow_mat: StandardMaterial3D
var hazard_black_mat: StandardMaterial3D
var rust_mat: StandardMaterial3D
var metal_mat: StandardMaterial3D
var steel_dark_mat: StandardMaterial3D
var iron_mat: StandardMaterial3D
var dark_mat: StandardMaterial3D
var rubber_mat: StandardMaterial3D


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_rng.seed = 20261220
	_create_materials()


func _create_materials() -> void:
	concrete_mat = PBR_LIBRARY.make(&"concrete")
	concrete_mat.albedo_color = Color(0.42, 0.44, 0.40)
	concrete_dark_mat = PBR_LIBRARY.make(&"concrete_dark")
	concrete_dark_mat.albedo_color = Color(0.21, 0.23, 0.21)
	concrete_wet_mat = PBR_LIBRARY.make(&"concrete")
	concrete_wet_mat.albedo_color = Color(0.25, 0.28, 0.26)
	concrete_wet_mat.roughness = 0.58
	concrete_wet_mat.clearcoat_enabled = true
	concrete_wet_mat.clearcoat = 0.24
	concrete_wet_mat.clearcoat_roughness = 0.18
	paint_olive_mat = PBR_LIBRARY.make(&"paint_green")
	paint_olive_mat.albedo_color = Color(0.28, 0.36, 0.24)
	paint_olive_mat.uv1_scale = Vector3(0.6, 0.6, 0.6)
	hazard_yellow_mat = PBR_LIBRARY.make(&"paint_white")
	hazard_yellow_mat.albedo_color = Color(0.72, 0.55, 0.16)
	hazard_yellow_mat.roughness = 0.62
	hazard_black_mat = MaterialFactory.make_material(Color(0.035, 0.035, 0.032), 0.78, 0.0, 0.5, 2.0, 71)
	rust_mat = PBR_LIBRARY.make(&"rust")
	metal_mat = MaterialFactory.make_metal(Color(0.25, 0.28, 0.28), 0.45, 72)
	steel_dark_mat = MaterialFactory.make_metal(Color(0.09, 0.10, 0.11), 0.52, 73)
	iron_mat = MaterialFactory.make_metal(Color(0.055, 0.06, 0.062), 0.68, 74)
	dark_mat = MaterialFactory.make_material(Color(0.03, 0.033, 0.033), 0.88, 0.0, 0.4, 1.5, 75)
	rubber_mat = MaterialFactory.make_material(Color(0.055, 0.058, 0.055), 0.9, 0.0, 0.6, 2.2, 76)


# ============================================================================
#  Primitives i col·lisió
# ============================================================================

func mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var target: Node = parent if parent != null else _world
	target.add_child(mi)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_box(target as Node3D, size, pos, rot)
	return mi


func mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material,
		rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(radius, height, 20)
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var target: Node = parent if parent != null else _world
	target.add_child(mi)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_cylinder(target as Node3D, radius, height, pos, rot)
	return mi


func solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	(parent if parent != null else _world).add_child(body)
	mesh_box(size, Vector3.ZERO, mat, Vector3.ZERO, body)
	_add_collision(body, size)
	return body


func _add_collision(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = pos
	parent.add_child(shape)


func _slab(cx: float, cz: float, sx: float, sz: float, parent: Node3D) -> void:
	var ix := sx - WALL_T
	var iz := sz - WALL_T
	solid_box(Vector3(ix, 0.4, iz), Vector3(cx, -0.2, cz), concrete_wet_mat, Vector3.ZERO, parent)
	solid_box(Vector3(ix, 0.4, iz), Vector3(cx, FLOOR_H + 0.2, cz), concrete_dark_mat, Vector3.ZERO, parent)


func _wall_x(parent: Node3D, x: float, z0: float, z1: float, h := FLOOR_H) -> void:
	_wall_box(parent, Vector3(WALL_T, 1.0, z1 - z0), Vector3(x, 0.0, (z0 + z1) * 0.5), h, false)


func _wall_z(parent: Node3D, z: float, x0: float, x1: float, h := FLOOR_H) -> void:
	_wall_box(parent, Vector3(x1 - x0, 1.0, WALL_T), Vector3((x0 + x1) * 0.5, 0.0, z), h, true)


## Paret amb la cara superior i inferior desfasades unes micres respecte les
## del costat, perquè els encavalcaments de cantonada no quedin coplanars.
func _wall_box(parent: Node3D, sxz: Vector3, pos: Vector3, h: float, along_z: bool) -> void:
	var bottom := -0.06 + float(_wall_seq % 37) * 0.002
	var top := h + float(_wall_seq % 43) * 0.0015
	_wall_seq += 1
	var size := Vector3(sxz.x, top - bottom, sxz.z)
	var pos2 := Vector3(pos.x, (top + bottom) * 0.5, pos.z)
	solid_box(size, pos2, concrete_mat, Vector3.ZERO, parent)


func _header_z(parent: Node3D, z: float, x0: float, x1: float, bottom := 2.85) -> void:
	var h := FLOOR_H - bottom
	solid_box(Vector3(x1 - x0, h, WALL_T), Vector3((x0 + x1) * 0.5, bottom + h * 0.5, z),
		concrete_mat, Vector3.ZERO, parent)


func _header_x(parent: Node3D, x: float, z0: float, z1: float, bottom := 2.85) -> void:
	var h := FLOOR_H - bottom
	solid_box(Vector3(WALL_T, h, z1 - z0), Vector3(x, bottom + h * 0.5, (z0 + z1) * 0.5),
		concrete_mat, Vector3.ZERO, parent)


## Acabat de paret en el pla YZ (paret a X constant). `face_x` és la cara
## interior del mur i `face_sign` apunta cap a l'interior de la sala.
func _finish_wall_x(parent: Node3D, face_x: float, face_sign: float, z0: float,
		z1: float, ribs: Array = [], dado := true, beam_h := FLOOR_H) -> void:
	var len := z1 - z0
	if len <= 0.15:
		return
	var zc := (z0 + z1) * 0.5
	var px := face_x + face_sign * 0.016
	if dado:
		mesh_box(Vector3(0.03, 1.05, len - 0.04), Vector3(px, 0.525, zc),
			paint_olive_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(0.026, 0.055, len - 0.04), Vector3(face_x + face_sign * 0.020, 1.10, zc),
			hazard_yellow_mat, Vector3.ZERO, parent)
		# Juntes verticals de formigonat
		var jz := z0 + 1.6
		while jz < z1 - 0.6:
			mesh_box(Vector3(0.018, beam_h - 1.28, 0.035),
				Vector3(face_x + face_sign * 0.008, 1.25 + (beam_h - 1.28) * 0.5, jz),
				dark_mat, Vector3.ZERO, parent)
			jz += 3.2
	# Forats de tirant
	for row_y in [0.36, beam_h - 0.85]:
		var hz := z0 + 0.7
		while hz < z1 - 0.3:
			mesh_box(Vector3(0.016, 0.04, 0.04),
				Vector3(face_x + face_sign * 0.026, float(row_y), hz),
				dark_mat, Vector3.ZERO, parent)
			hz += 1.4
	for rz in ribs:
		var z := float(rz)
		if z <= z0 + 0.15 or z >= z1 - 0.15:
			continue
		mesh_box(Vector3(0.18, beam_h - 0.004, 0.30), Vector3(face_x + face_sign * 0.09, 0.004 + (beam_h - 0.004) * 0.5, z),
			concrete_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(0.018, beam_h - 1.24, 0.045),
			Vector3(face_x + face_sign * 0.188, 1.2 + (beam_h - 1.24) * 0.5, z),
			dark_mat, Vector3.ZERO, parent)


## Acabat de paret en el pla XZ (paret a Z constant).
func _finish_wall_z(parent: Node3D, face_z: float, face_sign: float, x0: float,
		x1: float, ribs: Array = [], dado := true, beam_h := FLOOR_H) -> void:
	var len := x1 - x0
	if len <= 0.15:
		return
	var xc := (x0 + x1) * 0.5
	var pz := face_z + face_sign * 0.016
	var dado_cy := 0.528
	if dado:
		mesh_box(Vector3(len - 0.04, 1.05, 0.03), Vector3(xc, dado_cy, pz),
			paint_olive_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(len - 0.04, 0.055, 0.026), Vector3(xc, 1.103, face_z + face_sign * 0.020),
			hazard_yellow_mat, Vector3.ZERO, parent)
		var jx := x0 + 1.6
		while jx < x1 - 0.6:
			mesh_box(Vector3(0.035, beam_h - 1.28, 0.018),
				Vector3(jx, 1.25 + (beam_h - 1.28) * 0.5, face_z + face_sign * 0.008),
				dark_mat, Vector3.ZERO, parent)
			jx += 3.2
	for row_y in [0.36, beam_h - 0.85]:
		var hx := x0 + 0.7
		while hx < x1 - 0.3:
			mesh_box(Vector3(0.04, 0.04, 0.016),
				Vector3(hx, float(row_y), face_z + face_sign * 0.026),
				dark_mat, Vector3.ZERO, parent)
			hx += 1.4
	for rx in ribs:
		var x := float(rx)
		if x <= x0 + 0.15 or x >= x1 - 0.15:
			continue
		mesh_box(Vector3(0.30, beam_h - 0.004, 0.18), Vector3(x, 0.004 + (beam_h - 0.004) * 0.5, face_z + face_sign * 0.09),
			concrete_mat, Vector3.ZERO, parent)
		mesh_box(Vector3(0.045, beam_h - 1.24, 0.018),
			Vector3(x, 1.2 + (beam_h - 1.24) * 0.5, face_z + face_sign * 0.188),
			dark_mat, Vector3.ZERO, parent)


func _beam_x(parent: Node3D, x0: float, x1: float, z: float, depth := 0.28,
		width := 0.30, y_top := FLOOR_H) -> void:
	var top := y_top + 0.03
	mesh_box(Vector3(x1 - x0 - 0.02, depth, width), Vector3((x0 + x1) * 0.5, top - depth * 0.5, z),
		concrete_mat, Vector3.ZERO, parent)


func _beam_z(parent: Node3D, x: float, z0: float, z1: float, depth := 0.24,
		width := 0.22, y_top := FLOOR_H) -> void:
	var top := y_top + 0.06
	mesh_box(Vector3(width, depth, z1 - z0 - 0.02), Vector3(x, top - depth * 0.5, (z0 + z1) * 0.5),
		concrete_mat, Vector3.ZERO, parent)


func _floor_joints(parent: Node3D, x0: float, x1: float, z0: float, z1: float,
		step_x := 4.0, step_z := 4.0) -> void:
	# Juntes de retracció del formigó (fils foscos enrasats per sobre del sòl).
	var x := x0 + step_x
	while x < x1 - 0.5:
		mesh_box(Vector3(0.03, 0.007, z1 - z0 - 0.3), Vector3(x, 0.0035, (z0 + z1) * 0.5),
			dark_mat, Vector3.ZERO, parent)
		x += step_x
	var z := z0 + step_z
	while z < z1 - 0.5:
		mesh_box(Vector3(x1 - x0 - 0.3, 0.008, 0.03), Vector3((x0 + x1) * 0.5, 0.0045, z),
			dark_mat, Vector3.ZERO, parent)
		z += step_z


func paint_hazard(parent: Node3D, center: Vector3, width: float, depth: float,
		cyan_along_z := false, depth_box := 0.012) -> void:
	# Placa de perill groc i negre enrasada al sòl.
	mesh_box(Vector3(width, depth_box, depth), center + Vector3(0, depth_box * 0.5 + 0.002, 0),
		hazard_black_mat, Vector3.ZERO, parent)
	var count := int(maxf(3.0, floor(width / 0.28))) if not cyan_along_z else int(maxf(3.0, floor(depth / 0.28)))
	var size := width / float(count) if not cyan_along_z else depth / float(count)
	for i in range(count):
		if i % 2 != 0:
			continue
		if cyan_along_z:
			mesh_box(Vector3(width * 0.92, depth_box + 0.004, size * 0.62),
				center + Vector3(0, depth_box * 0.5 + 0.003, -depth * 0.5 + size * (float(i) + 0.5)),
				hazard_yellow_mat, Vector3.ZERO, parent)
		else:
			mesh_box(Vector3(size * 0.62, depth_box + 0.004, depth * 0.92),
				center + Vector3(-width * 0.5 + size * (float(i) + 0.5), depth_box * 0.5 + 0.003, 0),
				hazard_yellow_mat, Vector3.ZERO, parent)


# ============================================================================
#  Túnel de ventilació
# ============================================================================

func build_tunnel() -> Node3D:
	var root := Node3D.new()
	root.name = "TunelVentilacio"
	_world.add_child(root)
	_slab(0, (TUNNEL_Z0 + TUNNEL_Z1) * 0.5, 4.4, TUNNEL_Z1 - TUNNEL_Z0, root)
	for sx in [-2.2, 2.2]:
		_wall_x(root, sx, TUNNEL_Z0, TUNNEL_Z1)
	# Paret nord amb l'obertura de la porta al clavegueram.
	for seg in [[-2.2, -1.0], [1.0, 2.2]]:
		_wall_z(root, TUNNEL_Z1, float(seg[0]), float(seg[1]))
	_header_z(root, TUNNEL_Z1, -1.0, 1.0, 2.6)
	# Acabats laterals i jambes.
	_finish_wall_x(root, -2.0, 1.0, TUNNEL_Z0 + 0.3, TUNNEL_Z1 - 0.2, [10.9, 14.4], true)
	_finish_wall_x(root, 2.0, -1.0, TUNNEL_Z0 + 0.3, TUNNEL_Z1 - 0.2, [10.9, 14.4], true)
	_finish_wall_z(root, TUNNEL_Z1 - 0.2, -1.0, -2.0, -1.0, [], true)
	_finish_wall_z(root, TUNNEL_Z1 - 0.2, -1.0, 1.0, 2.0, [], true)
	# Nervis de sostre que emmarquen el conducte de ventilació.
	for z in [9.2, 13.35, 15.15]:
		_beam_x(root, -2.0, 2.0, float(z), 0.24, 0.30)
	# Juntes del terra i franges de perill a l'entrada de la porta.
	_floor_joints(root, -2.0, 2.0, TUNNEL_Z0, TUNNEL_Z1, 4.0, 3.4)
	paint_hazard(root, Vector3(0, 0.0, 15.7), 1.9, 0.24, false)
	# Marques grogues de circulació
	for i in range(4):
		mesh_box(Vector3(0.45, 0.012, 0.16), Vector3(-1.35 + float(i) * 0.9, 0.006, 8.9),
			hazard_yellow_mat, Vector3.ZERO, root)
	return root


# ============================================================================
#  Vestíbul de seguretat
# ============================================================================

func build_lobby() -> Node3D:
	var root := Node3D.new()
	root.name = "Vestibul"
	_world.add_child(root)
	_slab(0, 1, 16.4, 14.4, root)
	# Paret nord (túnel al mig, X -2..2).
	for seg in [[-8.2, -2.2], [2.2, 8.2]]:
		_wall_z(root, LOBBY_Z1, float(seg[0]), float(seg[1]))
	_header_z(root, LOBBY_Z1, -2.0, 2.0, 2.85)
	# Paret sud (passadís al mig, X -4..4).
	for seg in [[-8.2, -4.0], [4.0, 8.2]]:
		_wall_z(root, LOBBY_Z0, float(seg[0]), float(seg[1]))
	_header_z(root, LOBBY_Z0, -4.0, 4.0, 2.90)
	# Parets est i oest (magatzem i generadors, Z -2..2).
	for sx in [-8.2, 8.2]:
		for seg in [[-6.2, -2.0], [2.0, 8.2]]:
			_wall_x(root, sx, float(seg[0]), float(seg[1]))
		_header_x(root, sx, -2.0, 2.0, 2.85)
	# Acabats de parets.
	_finish_wall_z(root, LOBBY_Z1 - 0.2, -1.0, -8.0, -2.0, [-7.5, -3.1], true)
	_finish_wall_z(root, LOBBY_Z1 - 0.2, -1.0, 2.0, 8.0, [3.1, 7.5], true)
	_finish_wall_z(root, LOBBY_Z0 + 0.2, 1.0, -8.0, -4.0, [-7.5, -4.5], true)
	_finish_wall_z(root, LOBBY_Z0 + 0.2, 1.0, 4.0, 8.0, [4.5, 7.5], true)
	_finish_wall_x(root, -8.0, 1.0, -6.0, -2.0, [-5.5], true)
	_finish_wall_x(root, -8.0, 1.0, 2.0, 8.0, [2.6, 7.4], true)
	_finish_wall_x(root, 8.0, -1.0, -6.0, -2.0, [-5.5], true)
	_finish_wall_x(root, 8.0, -1.0, 2.0, 8.0, [2.6, 7.4], true)
	# Sostre amb bigues creuades formant cassetons.
	for z in [-3.6, 0.0, 3.6]:
		_beam_x(root, -7.8, 7.8, z, 0.28, 0.30)
	for x in [-4.2, 0.0, 4.2]:
		_beam_z(root, x, -5.8, 7.8, 0.24, 0.22)
	_floor_joints(root, -8.0, 8.0, -6.0, 8.0, 4.0, 3.6)
	# Franges de perill als llindars de les obertures.
	paint_hazard(root, Vector3(0, 0.0, 7.65), 3.6, 0.22, false)
	paint_hazard(root, Vector3(0, 0.0, -5.65), 3.2, 0.22, false)
	paint_hazard(root, Vector3(-7.65, 0.0, 0), 0.22, 3.6, true)
	paint_hazard(root, Vector3(7.65, 0.0, 0), 0.22, 3.6, true)
	return root


# ============================================================================
#  Passadís de control
# ============================================================================

func build_corridor() -> Node3D:
	var root := Node3D.new()
	root.name = "PassadisControl"
	_world.add_child(root)
	_slab(0, (CORRIDOR_Z0 + CORRIDOR_Z1) * 0.5, 8.4, CORRIDOR_Z1 - CORRIDOR_Z0, root)
	for sx in [-4.2, 4.2]:
		_wall_x(root, sx, CONTROL_Z1 + WALL_T * 0.5, LOBBY_Z0 - WALL_T * 0.5)
	_finish_wall_x(root, -4.0, 1.0, CORRIDOR_Z0 + 0.35, CORRIDOR_Z1 - 0.25, [], true)
	_finish_wall_x(root, 4.0, -1.0, CORRIDOR_Z0 + 0.35, CORRIDOR_Z1 - 0.25, [], true)
	for z in [-7.4, -9.0, -10.6]:
		_beam_x(root, -3.6, 3.6, float(z), 0.24, 0.28)
	_floor_joints(root, -4.0, 4.0, CORRIDOR_Z0, CORRIDOR_Z1, 4.0, 2.4)
	# Banda de perill davant la porta de la sala de control.
	paint_hazard(root, Vector3(0, 0.0, -11.35), 6.8, 0.24, false)
	# Canonades vistes i safates travessant el passadís (a dalt, vora el sostre).
	for sx in [-3.86, 3.86]:
		mesh_cylinder(0.085, 5.6, Vector3(sx, 2.95, -9.1), rust_mat,
			Vector3(PI * 0.5, 0, 0), root)
		mesh_cylinder(0.055, 5.6, Vector3(sx, 2.74, -9.1), metal_mat,
			Vector3(PI * 0.5, 0, 0), root)
		for z in [-11.2, -7.0]:
			mesh_cylinder(0.11, 0.09, Vector3(sx, 2.95, z), steel_dark_mat,
				Vector3(PI * 0.5, 0, 0), root)
			mesh_box(Vector3(0.14, 0.07, 0.07), Vector3(sx + signf(sx) * 0.06, 2.95, z),
				iron_mat, Vector3.ZERO, root)
	# Llum de pas incrustat al sostre (caixa opaca; les llums hero són de Props).
	return root


# ============================================================================
#  Sala de control i Inhibidor
# ============================================================================

func build_control_room() -> Node3D:
	var root := Node3D.new()
	root.name = "SalaControl"
	_world.add_child(root)
	_slab(0, (CONTROL_Z0 + CONTROL_Z1) * 0.5, 28.4, CONTROL_Z1 - CONTROL_Z0, root)
	# Paret nord amb l'obertura del passadís (X -4..4).
	for seg in [[-14.2, -4.0], [4.0, 14.2]]:
		_wall_z(root, CONTROL_Z1, float(seg[0]), float(seg[1]))
	_header_z(root, CONTROL_Z1, -4.0, 4.0, 2.90)
	for sx in [-14.2, 14.2]:
		_wall_x(root, sx, CONTROL_Z0 + WALL_T * 0.5, CONTROL_Z1 - WALL_T * 0.5)
	_wall_z(root, CONTROL_Z0, -14.2, 14.2)
	# Acabats de les quatre parets.
	_finish_wall_z(root, CONTROL_Z1 - 0.2, -1.0, -14.0, -4.0, [-13.6], true)
	_finish_wall_z(root, CONTROL_Z1 - 0.2, -1.0, 4.0, 14.0, [13.6], true)
	_finish_wall_z(root, CONTROL_Z0 + 0.2, 1.0, -14.0, 14.0, [-13.6, 13.6], true)
	_finish_wall_x(root, -14.0, 1.0, CONTROL_Z0 + 0.2, CONTROL_Z1 - 0.2, [-27.6, -12.4], true)
	_finish_wall_x(root, 14.0, -1.0, CONTROL_Z0 + 0.2, CONTROL_Z1 - 0.2, [-27.6, -12.4], true)
	# Sostre nervat: bigues longitudinals i dues transversals (lliures sobre la màquina).
	for x in [-10.6, -7.0, -3.15, 3.15, 7.0, 10.6]:
		_beam_z(root, x, CONTROL_Z0 + 0.4, CONTROL_Z1 - 0.4, 0.24, 0.22)
	for z in [-14.2, -27.2]:
		_beam_x(root, -13.8, 13.8, z, 0.30, 0.26)
	_floor_joints(root, -14.0, 14.0, CONTROL_Z0 + 0.2, CONTROL_Z1 - 0.2, 4.2, 4.0)
	# Zona de perill pintada al terra al voltant de la màquina i accés.
	paint_hazard(root, Vector3(0, 0.0, -23.55), 6.2, 0.26, false)
	paint_hazard(root, Vector3(-3.9, 0.0, -25.4), 0.26, 3.4, true)
	paint_hazard(root, Vector3(3.9, 0.0, -25.4), 0.26, 3.4, true)
	paint_hazard(root, Vector3(0, 0.0, -11.65), 6.8, 0.24, false)
	# Canonades vistes a les parets laterals.
	for sx in [-14.02, 14.02]:
		var px: float = float(sx) - signf(float(sx)) * 0.17
		mesh_cylinder(0.10, 15.2, Vector3(px, 2.78, -20.2), rust_mat,
			Vector3(PI * 0.5, 0, 0), root)
		mesh_cylinder(0.065, 15.2, Vector3(px, 2.54, -20.2), metal_mat,
			Vector3(PI * 0.5, 0, 0), root)
		for z in [-26.0, -20.5, -15.0]:
			mesh_cylinder(0.13, 0.09, Vector3(px, 2.78, z), steel_dark_mat,
				Vector3(PI * 0.5, 0, 0), root)
			mesh_box(Vector3(0.16, 0.07, 0.07), Vector3(px + signf(sx) * 0.06, 2.78, z),
				iron_mat, Vector3.ZERO, root)
	return root


# ============================================================================
#  Magatzem i sala de generadors
# ============================================================================

func build_storage_room() -> Node3D:
	var root := Node3D.new()
	root.name = "Magatzem"
	_world.add_child(root)
	_slab(-13.2, 0, 10.0, 12.4, root)
	_wall_x(root, -18.2, -6.2, 6.2)
	_wall_z(root, -6.2, -18.2, -8.2)
	_wall_z(root, 6.2, -18.2, -8.2)
	_finish_wall_x(root, -18.0, 1.0, -6.0, 6.0, [-2.4, 2.4], true)
	_finish_wall_z(root, -6.0, 1.0, -18.0, -8.4, [-15.5, -10.8], true)
	_finish_wall_z(root, 6.0, -1.0, -18.0, -8.4, [-15.5, -10.8], true)
	_finish_wall_x(root, -8.4, -1.0, -6.0, -2.0, [], true)
	_finish_wall_x(root, -8.4, -1.0, 2.0, 6.0, [], true)
	for z in [-3.0, 0.0, 3.0]:
		_beam_x(root, -18.0, -8.4, z, 0.24, 0.28)
	for x in [-15.6, -10.8]:
		_beam_z(root, x, -5.9, 5.9, 0.20, 0.22)
	_floor_joints(root, -18.0, -8.4, -6.0, 6.0, 3.2, 3.0)
	paint_hazard(root, Vector3(-8.75, 0.0, 0), 0.22, 3.4, true)
	return root


func build_generator_room() -> Node3D:
	var root := Node3D.new()
	root.name = "SalaGeneradors"
	_world.add_child(root)
	_slab(13.2, 0, 10.0, 12.4, root)
	_wall_x(root, 18.2, -6.2, 6.2)
	_wall_z(root, -6.2, 8.2, 18.2)
	_wall_z(root, 6.2, 8.2, 18.2)
	_finish_wall_x(root, 18.0, -1.0, -6.0, 6.0, [-2.4, 2.4], true)
	_finish_wall_z(root, -6.0, 1.0, 8.4, 18.0, [10.9, 15.5], true)
	_finish_wall_z(root, 6.0, -1.0, 8.4, 18.0, [10.9, 15.5], true)
	_finish_wall_x(root, 8.4, 1.0, -6.0, -2.0, [], true)
	_finish_wall_x(root, 8.4, 1.0, 2.0, 6.0, [], true)
	for z in [-3.0, 0.0, 3.0]:
		_beam_x(root, 8.4, 18.0, z, 0.24, 0.28)
	for x in [10.8, 15.6]:
		_beam_z(root, x, -5.9, 5.9, 0.20, 0.22)
	_floor_joints(root, 8.4, 18.0, -6.0, 6.0, 3.2, 3.0)
	paint_hazard(root, Vector3(8.75, 0.0, 0), 0.22, 3.4, true)
	return root
