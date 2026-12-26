class_name ClavegueramShell
extends RefCounted
## Arquitectura Brutalista/Racionalista del clavegueram de El Raso: galeria de
## formigó vist amb bigues i encavallades de sostre, pilastres rítmiques,
## sòcols pintats, juntes d'expansió i canonades vistes. Substitueix l'antiga
## volta de canó de totxo per un llenguatge d'enginyeria civil funcional,
## conservant exactament les coordenades de sales, portes i gossos.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

const MAIN_HALF := 5.0
const MAIN_Z0 := -30.0
const MAIN_Z1 := 32.0
const WALL_T := 0.5
const CEIL_H := 4.42
const WALK_H := 0.28
const BRANCH_HALF := 4.0
const BRANCH_LEN := 21.0
const BRANCH_CEIL_H := 4.26
const BRANCH_WALK_H := 0.22
const DOOR_Z := 31.66
const BEAM_STEP := 4.5

# Obertures de les sales laterals d'exploració (amplies des de la galeria
# principal). Les sales les construeix `clavegueram_chambers.gd`.
const EAST_DOOR_Z0 := 17.0
const EAST_DOOR_Z1 := 20.0
const WEST_DOOR_Z0 := 8.5
const WEST_DOOR_Z1 := 11.5
const NORTH_DOOR_X0 := -1.5
const NORTH_DOOR_X1 := 1.5
const SIDE_DOOR_H := 2.8

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()
var _wall_seq := 0

var concrete_mat: StandardMaterial3D
var concrete_dark_mat: StandardMaterial3D
var concrete_wet_mat: StandardMaterial3D
var paint_green_mat: StandardMaterial3D
var hazard_yellow_mat: StandardMaterial3D
var rust_mat: StandardMaterial3D
var metal_mat: StandardMaterial3D
var steel_dark_mat: StandardMaterial3D
var iron_mat: StandardMaterial3D
var slime_mat: StandardMaterial3D
var dark_mat: StandardMaterial3D
var water_mat: StandardMaterial3D


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_rng.seed = 20261218
	_create_materials()


func _create_materials() -> void:
	concrete_mat = PBR_LIBRARY.make(&"concrete")
	concrete_mat.albedo_color = Color(0.44, 0.45, 0.42)
	concrete_dark_mat = PBR_LIBRARY.make(&"concrete_dark")
	concrete_dark_mat.albedo_color = Color(0.23, 0.25, 0.23)
	concrete_wet_mat = PBR_LIBRARY.make(&"concrete")
	concrete_wet_mat.albedo_color = Color(0.27, 0.31, 0.28)
	concrete_wet_mat.roughness = 0.62
	concrete_wet_mat.clearcoat_enabled = true
	concrete_wet_mat.clearcoat = 0.22
	concrete_wet_mat.clearcoat_roughness = 0.18
	paint_green_mat = PBR_LIBRARY.make(&"paint_green")
	paint_green_mat.albedo_color = Color(0.22, 0.34, 0.29)
	paint_green_mat.uv1_scale = Vector3(0.6, 0.6, 0.6)
	hazard_yellow_mat = PBR_LIBRARY.make(&"paint_white")
	hazard_yellow_mat.albedo_color = Color(0.72, 0.55, 0.16)
	hazard_yellow_mat.roughness = 0.6
	hazard_yellow_mat.uv1_scale = Vector3(0.9, 0.9, 0.9)
	rust_mat = PBR_LIBRARY.make(&"rust")
	metal_mat = MaterialFactory.make_metal(Color(0.25, 0.28, 0.29), 0.45, 43)
	steel_dark_mat = MaterialFactory.make_metal(Color(0.09, 0.10, 0.11), 0.52, 44)
	iron_mat = MaterialFactory.make_metal(Color(0.055, 0.06, 0.065), 0.68, 45)
	slime_mat = MaterialFactory.make_material(Color(0.16, 0.24, 0.11), 0.62, 0.0, 0.8, 3.0, 46)
	slime_mat.clearcoat_enabled = true
	slime_mat.clearcoat = 0.4
	slime_mat.clearcoat_roughness = 0.14
	dark_mat = MaterialFactory.make_material(Color(0.03, 0.035, 0.035), 0.88, 0.0, 0.4, 1.5, 47)
	water_mat = MaterialFactory.make_material(Color(0.09, 0.15, 0.12), 0.14, 0.1, 0.3, 2.0, 48)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_mat.albedo_color = Color(0.09, 0.15, 0.12, 0.74)
	water_mat.emission_enabled = true
	water_mat.emission = Color(0.04, 0.10, 0.07)
	water_mat.emission_energy_multiplier = 0.3


# ============================================================================
#  Primitives i col·lisió (mateix patró que HospitalShell)
# ============================================================================

func mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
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


func mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material,
		rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.cylinder(radius, height, 18)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else _world
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_cylinder(target as Node3D, radius, height, pos, rot)
	return instance


func solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> StaticBody3D:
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


# ============================================================================
#  Galeria principal
# ============================================================================

func build_main_gallery() -> Node3D:
	var root := Node3D.new()
	root.name = "GaleriaPrincipal"
	_world.add_child(root)
	var z_mid := (MAIN_Z0 + MAIN_Z1) * 0.5
	var length := MAIN_Z1 - MAIN_Z0
	var top := CEIL_H + 0.45

	# Solera de formigó i voreres laterals.
	solid_box(Vector3(10.0, 0.4, length - 0.1), Vector3(0, -0.2, z_mid), concrete_dark_mat, Vector3.ZERO, root)
	# Voreres laterals (lleugerament separades de la cara del mur).
	for sx in [-3.45, 3.45]:
		solid_box(Vector3(2.58, WALK_H, length), Vector3(sx, WALK_H * 0.5, z_mid),
			concrete_wet_mat, Vector3.ZERO, root)
		# Cantell de vorera amb xamfrà
		mesh_box(Vector3(0.10, 0.05, length), Vector3(signf(sx) * 2.15, 0.10, z_mid),
			concrete_dark_mat, Vector3.ZERO, root)
	# Aigua bruta al canal central i film de molsa a les vores.
	mesh_box(Vector3(4.10, 0.05, length - 1.0), Vector3(0, 0.05, z_mid),
		water_mat, Vector3.ZERO, root)
	for sx in [-2.02, 2.02]:
		mesh_box(Vector3(0.16, 0.018, length - 1.4), Vector3(sx, 0.072, z_mid),
			slime_mat, Vector3.ZERO, root)
	for i in range(26):
		var z := _rng.randf_range(MAIN_Z0 + 1.0, MAIN_Z1 - 1.0)
		var side := -1.0 if i % 2 == 0 else 1.0
		var wx := side * _rng.randf_range(2.35, 4.5)
		var size := Vector3(_rng.randf_range(0.25, 0.9), 0.014, _rng.randf_range(0.4, 1.5))
		mesh_box(size, Vector3(wx, WALK_H + 0.007 + float(i) * 0.0007, z), slime_mat,
			Vector3(0, _rng.randf_range(-0.25, 0.25), 0), root)
	for i in range(10):
		var z := _rng.randf_range(MAIN_Z0 + 2.0, MAIN_Z1 - 2.0)
		var px := _rng.randf_range(-1.6, 1.6)
		mesh_box(Vector3(_rng.randf_range(0.3, 0.9), 0.012, _rng.randf_range(0.5, 1.4)),
			Vector3(px, 0.082, z), dark_mat, Vector3.ZERO, root)

	# Murs laterals de formigó amb les obertures de les galeries secundàries i
	# de les sales d'exploració.
	# Oest: galeria Z -22..-14 i magatzem de neteja Z 8,5..11,5.
	# Est: galeria de bombes Z -4..4 i sala de manteniment Z 17..20.
	_build_wall_x(root, -5.0, MAIN_Z0, -22.0, top, concrete_mat)
	_build_wall_x(root, -5.0, -14.0, WEST_DOOR_Z0, top, concrete_mat)
	_build_wall_x(root, -5.0, WEST_DOOR_Z1, MAIN_Z1, top, concrete_mat)
	_build_wall_x(root, 5.0, MAIN_Z0, -4.0, top, concrete_mat)
	_build_wall_x(root, 5.0, 4.0, EAST_DOOR_Z0, top, concrete_mat)
	_build_wall_x(root, 5.0, EAST_DOOR_Z1, MAIN_Z1, top, concrete_mat)
	# Llindes sobre les portes de les sales laterals.
	_door_header_x(root, -5.0, WEST_DOOR_Z0, WEST_DOOR_Z1, top)
	_door_header_x(root, 5.0, EAST_DOOR_Z0, EAST_DOOR_Z1, top)
	# Tancament sud i tancament nord amb l'obertura de la sala de decantació.
	wall_box(root, Vector3(10.5, top, WALL_T), Vector3(0, 0, MAIN_Z1 + 0.2))
	var north_seg_l := NORTH_DOOR_X0 - (-5.25)
	var north_seg_r := 5.25 - NORTH_DOOR_X1
	wall_box(root, Vector3(north_seg_l, top, WALL_T),
		Vector3(-5.25 + north_seg_l * 0.5, 0, MAIN_Z0 - 0.2))
	wall_box(root, Vector3(north_seg_r, top, WALL_T),
		Vector3(5.25 - north_seg_r * 0.5, 0, MAIN_Z0 - 0.2))
	_door_header_z(root, MAIN_Z0 - 0.2, NORTH_DOOR_X0, NORTH_DOOR_X1, top)

	# Llosa de sostre i bigues transversals que formen cassetons.
	solid_box(Vector3(10.0, 0.5, length + 1.0), Vector3(0, CEIL_H + 0.25, z_mid),
		concrete_dark_mat, Vector3.ZERO, root)
	var z_beam := -28.0
	while z_beam <= 30.6:
		mesh_box(Vector3(9.46, 0.34, 0.36), Vector3(0, CEIL_H - 0.14, z_beam),
			concrete_mat, Vector3.ZERO, root)
		z_beam += BEAM_STEP
	# Bigues longitudinals de vora i encavallades xamfrades als angles.
	for sx in [-4.52, 4.52]:
		mesh_box(Vector3(0.44, 0.34, length - 0.2), Vector3(sx, CEIL_H - 0.11, z_mid),
			concrete_mat, Vector3.ZERO, root)
	for sx in [-1.55, 1.55]:
		mesh_box(Vector3(0.22, 0.20, length - 0.2), Vector3(sx, CEIL_H - 0.10, z_mid),
			concrete_dark_mat, Vector3.ZERO, root)
	for sx in [-4.64, 4.64]:
		mesh_box(Vector3(0.42, 0.42, length - 0.2), Vector3(sx, CEIL_H - 0.14, z_mid),
			concrete_dark_mat, Vector3(0, 0, PI * 0.25), root)

	# Pilastres, sòcols pintats, línia de seguretat, juntes i forats de tirant.
	var west_segs := [[MAIN_Z0, -22.0], [-14.0, WEST_DOOR_Z0], [WEST_DOOR_Z1, MAIN_Z1]]
	var east_segs := [[MAIN_Z0, -4.0], [4.0, EAST_DOOR_Z0], [EAST_DOOR_Z1, MAIN_Z1]]
	_wall_finish(root, -5.0, west_segs, 1.0, WALK_H)
	_wall_finish(root, 5.0, east_segs, -1.0, WALK_H)
	# Canonades vistes a cada tram de paret.
	for side in [-1.0, 1.0]:
		var segs: Array = west_segs if side < 0.0 else east_segs
		for seg in segs:
			_wall_pipes(root, side * 4.58, float(seg[0]) + 0.35, float(seg[1]) - 0.35,
				[CEIL_H - 0.62, CEIL_H - 0.84], [0.10, 0.062])
	return root


## Llinda de formigó sobre una obertura de paret a X constant.
func _door_header_x(parent: Node3D, x: float, z0: float, z1: float, top: float) -> void:
	var h := top - SIDE_DOOR_H
	solid_box(Vector3(WALL_T, h, z1 - z0),
		Vector3(x, SIDE_DOOR_H + h * 0.5, (z0 + z1) * 0.5),
		concrete_mat, Vector3.ZERO, parent)


## Llinda de formigó sobre una obertura de paret a Z constant.
func _door_header_z(parent: Node3D, z: float, x0: float, x1: float, top: float) -> void:
	var h := top - SIDE_DOOR_H
	solid_box(Vector3(x1 - x0, h, WALL_T),
		Vector3((x0 + x1) * 0.5, SIDE_DOOR_H + h * 0.5, z),
		concrete_mat, Vector3.ZERO, parent)


func _build_wall_x(parent: Node3D, x: float, z0: float, z1: float, height: float,
		mat: Material) -> StaticBody3D:
	return wall_box(parent, Vector3(WALL_T, height, z1 - z0),
		Vector3(x, 0.0, (z0 + z1) * 0.5), mat)


## Paret amb cares superior i inferior desfasades unes micres respecte les del
## costat, perquè les trobades de cantonada no quedin coplanars.
func wall_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material = null) -> StaticBody3D:
	var m: Material = mat if mat != null else concrete_mat
	var bottom := -0.06 + float(_wall_seq % 37) * 0.002
	var top := size.y + float(_wall_seq % 43) * 0.0015
	_wall_seq += 1
	return solid_box(Vector3(size.x, top - bottom, size.z),
		Vector3(pos.x, (top + bottom) * 0.5, pos.z), m, Vector3.ZERO, parent)


## Posa pilastres, sòcol pintat, línia groga, juntes verticals i forats de
## tirant al llarg d'un tram de paret ( `face_sign` apunta cap a dins ).
func _wall_finish(parent: Node3D, wall_x: float, segments: Array, face_sign: float,
		walk_h: float) -> void:
	var inner_face := wall_x + face_sign * (WALL_T * 0.5)
	var inner_x := inner_face + face_sign * 0.016
	var rib_x := inner_face + face_sign * 0.11
	var hole_x := inner_face + face_sign * 0.026
	var ceil_h := CEIL_H if absf(wall_x) > 4.9 and absf(wall_x) < 5.1 and walk_h > 0.25 \
		else BRANCH_CEIL_H
	for seg in segments:
		var z0 := float(seg[0])
		var z1 := float(seg[1])
		var zc := (z0 + z1) * 0.5
		var len := z1 - z0
		if len <= 0.1:
			continue
		# Sòcol de pintura industrial
		mesh_box(Vector3(0.03, 1.02, len - 0.04), Vector3(inner_x, walk_h + 0.52, zc),
			paint_green_mat, Vector3.ZERO, parent)
		# Línia groga de seguretat i juntes de formigonat
		mesh_box(Vector3(0.026, 0.055, len - 0.04), Vector3(inner_x + face_sign * 0.004,
			walk_h + 1.08, zc), hazard_yellow_mat, Vector3.ZERO, parent)
		# Pilastres rítmics
		var z := z0 + 1.45
		while z < z1 - 0.7:
			mesh_box(Vector3(0.22, ceil_h - walk_h, 0.36),
				Vector3(rib_x, walk_h + (ceil_h - walk_h) * 0.5, z),
				concrete_mat, Vector3.ZERO, parent)
			# Junta vertical fosca sobre el pilastre
			mesh_box(Vector3(0.02, ceil_h - 1.46, 0.05),
				Vector3(rib_x + face_sign * 0.116, 1.4 + (ceil_h - 1.46) * 0.5, z),
				dark_mat, Vector3.ZERO, parent)
			z += BEAM_STEP
		# Forats de tirant del formigó (dues fileres)
		for row_y in [walk_h + 0.32, ceil_h - 1.05]:
			var hy := float(row_y)
			var hz := z0 + 0.9
			while hz < z1 - 0.4:
				mesh_box(Vector3(0.018, 0.045, 0.045), Vector3(hole_x, hy, hz),
					dark_mat, Vector3.ZERO, parent)
				hz += 1.5


func _wall_pipes(parent: Node3D, x: float, z0: float, z1: float,
		ys: Array, radii: Array) -> void:
	var zc := (z0 + z1) * 0.5
	var len := z1 - z0
	for i in range(ys.size()):
		var y := float(ys[i])
		var r := float(radii[i])
		mesh_cylinder(r, len, Vector3(x, y, zc), rust_mat if i == 0 else metal_mat,
			Vector3(PI * 0.5, 0, 0), parent)
		# Brides i abraçadores
		var z := z0 + 0.5 + float(i) * 0.12
		while z < z1 - 0.4:
			mesh_cylinder(r * 1.42, 0.10, Vector3(x, y, z), steel_dark_mat,
				Vector3(PI * 0.5, 0, 0), parent)
			mesh_box(Vector3(0.26, 0.07, 0.07), Vector3(x + signf(x) * 0.08, y, z),
				iron_mat, Vector3.ZERO, parent)
			z += BEAM_STEP * 0.5


# ============================================================================
#  Galeries secundàries (bombes a l'est, enderroc a l'oest)
# ============================================================================

func build_branches() -> Node3D:
	var branches := Node3D.new()
	branches.name = "Galeries"
	_world.add_child(branches)
	_build_branch("GaleriaBombes", Vector3(MAIN_HALF, 0.0, 0.0), PI * 0.5, branches)
	_build_branch("GaleriaOest", Vector3(-MAIN_HALF, 0.0, -18.0), -PI * 0.5, branches)
	return branches


func _build_branch(branch_name: String, root_pos: Vector3, yaw: float,
		parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = branch_name
	root.position = root_pos
	root.rotation.y = yaw
	parent.add_child(root)
	var top := BRANCH_CEIL_H + 0.45
	var floor_len := BRANCH_LEN + 0.4
	var zc := floor_len * 0.5

	solid_box(Vector3(7.5, 0.4, floor_len), Vector3(0, -0.2, zc), concrete_dark_mat,
		Vector3.ZERO, root)
	# Murs laterals (local X ±4) i tancament del fons (local Z 21.2).
	for sx in [-4.0, 4.0]:
		wall_box(root, Vector3(WALL_T, top, floor_len), Vector3(sx, 0, zc))
	wall_box(root, Vector3(8.5, top, WALL_T), Vector3(0, 0, BRANCH_LEN + 0.2))
	# Sostre de formigó, bigues i encavallades.
	solid_box(Vector3(7.5, 0.5, floor_len), Vector3(0, BRANCH_CEIL_H + 0.25, zc),
		concrete_dark_mat, Vector3.ZERO, root)
	for bz in [2.5, 6.5, 10.5, 14.5, 18.5]:
		mesh_box(Vector3(7.46, 0.30, 0.34), Vector3(0, BRANCH_CEIL_H - 0.12, float(bz)),
			concrete_mat, Vector3.ZERO, root)
	for sx in [-3.58, 3.58]:
		mesh_box(Vector3(0.40, 0.30, floor_len - 0.2), Vector3(sx, BRANCH_CEIL_H - 0.09, zc),
			concrete_mat, Vector3.ZERO, root)
	for sx in [-3.66, 3.66]:
		mesh_box(Vector3(0.36, 0.36, floor_len - 0.2), Vector3(sx, BRANCH_CEIL_H - 0.12, zc),
			concrete_dark_mat, Vector3(0, 0, PI * 0.25), root)
	# Voreres i canal.
	for sx in [-2.675, 2.675]:
		solid_box(Vector3(2.13, BRANCH_WALK_H, floor_len), Vector3(sx, BRANCH_WALK_H * 0.5, zc),
			concrete_wet_mat, Vector3.ZERO, root)
		mesh_box(Vector3(0.08, 0.045, floor_len), Vector3(signf(sx) * 1.60, 0.08, zc),
			concrete_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(3.10, 0.05, BRANCH_LEN - 0.6), Vector3(0, 0.045, zc),
		water_mat, Vector3.ZERO, root)
	for sx in [-1.52, 1.52]:
		mesh_box(Vector3(0.14, 0.018, BRANCH_LEN - 0.8), Vector3(sx, 0.068, zc),
			slime_mat, Vector3.ZERO, root)
	for i in range(12):
		var lx := (-1.0 if i % 2 == 0 else 1.0) * _rng.randf_range(1.8, 3.4)
		var lz := _rng.randf_range(1.0, BRANCH_LEN - 1.0)
		mesh_box(Vector3(_rng.randf_range(0.24, 0.7), 0.012, _rng.randf_range(0.3, 1.0)),
			Vector3(lx, BRANCH_WALK_H + 0.007 + float(i) * 0.0007, lz), slime_mat, Vector3.ZERO, root)

	# Acabats de paret de la galeria (local X ±4).
	_branch_wall_finish(root, -4.0, 1.0)
	_branch_wall_finish(root, 4.0, -1.0)
	for side in [-1.0, 1.0]:
		_wall_pipes_branch(root, side * 3.58, 0.35, BRANCH_LEN - 0.2,
			[BRANCH_CEIL_H - 0.55, BRANCH_CEIL_H - 0.77], [0.095, 0.058])
	return root


func _branch_wall_finish(root: Node3D, wall_x: float, face_sign: float) -> void:
	var inner_face := wall_x + face_sign * (WALL_T * 0.5)
	var inner_x := inner_face + face_sign * 0.016
	var rib_x := inner_face + face_sign * 0.11
	var hole_x := inner_face + face_sign * 0.026
	var len := BRANCH_LEN + 0.15
	var zc := len * 0.5
	mesh_box(Vector3(0.03, 1.02, len - 0.1), Vector3(inner_x, BRANCH_WALK_H + 0.52, zc),
		paint_green_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.026, 0.055, len - 0.1), Vector3(inner_x + face_sign * 0.004,
		BRANCH_WALK_H + 1.08, zc), hazard_yellow_mat, Vector3.ZERO, root)
	for z in [2.0, 6.0, 10.0, 14.0, 18.0]:
		mesh_box(Vector3(0.22, BRANCH_CEIL_H - BRANCH_WALK_H, 0.36),
			Vector3(rib_x, BRANCH_WALK_H + (BRANCH_CEIL_H - BRANCH_WALK_H) * 0.5, float(z)),
			concrete_mat, Vector3.ZERO, root)
		mesh_box(Vector3(0.02, BRANCH_CEIL_H - 1.46, 0.05),
			Vector3(rib_x + face_sign * 0.116, 1.4 + (BRANCH_CEIL_H - 1.46) * 0.5, float(z)),
			dark_mat, Vector3.ZERO, root)
	for hy in [BRANCH_WALK_H + 0.32, BRANCH_CEIL_H - 0.95]:
		var hz := 0.9
		while hz < BRANCH_LEN:
			mesh_box(Vector3(0.018, 0.045, 0.045), Vector3(hole_x, float(hy), hz),
				dark_mat, Vector3.ZERO, root)
			hz += 1.5


func _wall_pipes_branch(root: Node3D, x: float, z0: float, z1: float,
		ys: Array, radii: Array) -> void:
	var zc := (z0 + z1) * 0.5
	var len := z1 - z0
	for i in range(ys.size()):
		var y := float(ys[i])
		var r := float(radii[i])
		mesh_cylinder(r, len, Vector3(x, y, zc), rust_mat if i == 0 else metal_mat,
			Vector3(PI * 0.5, 0, 0), root)
		var z := z0 + 0.55 + float(i) * 0.12
		while z < z1 - 0.3:
			mesh_cylinder(r * 1.42, 0.10, Vector3(x, y, z), steel_dark_mat,
				Vector3(PI * 0.5, 0, 0), root)
			mesh_box(Vector3(0.24, 0.065, 0.065), Vector3(x + signf(x) * 0.08, y, z),
				iron_mat, Vector3.ZERO, root)
			z += 2.25


## Plataforma de la sala de bombes (coordenades locals de GaleriaBombes).
func build_pump_platform(branch: Node3D) -> void:
	solid_box(Vector3(7.4, 0.295, 6.0), Vector3(0, 0.1525, 17.4), concrete_wet_mat,
		Vector3.ZERO, branch)
	# Graó xamfrat d'accés i junta perimetral
	mesh_box(Vector3(7.42, 0.05, 0.16), Vector3(0, 0.275, 14.42), concrete_dark_mat,
		Vector3.ZERO, branch)
	mesh_box(Vector3(7.16, 0.02, 5.76), Vector3(0, 0.307, 17.4), concrete_dark_mat,
		Vector3.ZERO, branch)
	# Desguàs central de la plataforma
	mesh_box(Vector3(0.55, 0.015, 0.55), Vector3(0.0, 0.312, 19.7), dark_mat,
		Vector3.ZERO, branch)
