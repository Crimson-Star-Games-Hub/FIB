class_name ClavegueramChambers
extends RefCounted
## Sales laterals d'exploració del clavegueram: sala de manteniment (est),
## magatzem de neteja (oest) i sala de decantació (nord). Completen el
## recorregut no lineal amb lloc per a botí bàsic i petits encontres abans de
## la zona de combat dels cadàvers i la porta del búnker.
##
## L'arquitectura segueix el llenguatge de `ClavegueramShell` (formigó vist,
## bigues, sòcol verd, línia groga, juntes i forats de tirant) i reutilitza
## les primitives públiques del shell.

const WALL_T := 0.5
const CEIL_H := 3.6
const BEAM_STEP := 2.5

var _world: Node3D
var _shell: ClavegueramShell


func _init(world: Node3D, shell: ClavegueramShell) -> void:
	_world = world
	_shell = shell


func build() -> Dictionary:
	var out := {}
	out["SalaManteniment"] = _build_east_room()
	out["MagatzemNeteja"] = _build_west_room()
	out["SalaDecantacio"] = _build_north_room()
	return out


## Sala de manteniment a l'est de la galeria principal (X 5..13, Z 15..23).
func _build_east_room() -> Node3D:
	var x0 := 5.0
	var x1 := 13.0
	var z0 := 15.0
	var z1 := 23.0
	var floor_y := ClavegueramShell.WALK_H
	var root := _room_shell("SalaManteniment", x0, x1, z0, z1, floor_y,
		["east", "north", "south"])
	_finish_wall_x(root, x1 - WALL_T * 0.5, -1.0, z0 + WALL_T * 0.5,
		z1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_z(root, z0 + WALL_T * 0.5, 1.0, x0 + WALL_T * 0.5,
		x1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_z(root, z1 - WALL_T * 0.5, -1.0, x0 + WALL_T * 0.5,
		x1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_x(root, x0 + WALL_T * 0.5, 1.0, z0 + WALL_T * 0.5,
		ClavegueramShell.EAST_DOOR_Z0, floor_y, CEIL_H)
	_finish_wall_x(root, x0 + WALL_T * 0.5, 1.0, ClavegueramShell.EAST_DOOR_Z1,
		z1 - WALL_T * 0.5, floor_y, CEIL_H)
	_room_beams(root, x0, x1, z0, z1, floor_y, CEIL_H, true)
	return root


## Magatzem de neteja a l'oest de la galeria principal (X -13..-5, Z 6..14).
func _build_west_room() -> Node3D:
	var x0 := -13.0
	var x1 := -5.0
	var z0 := 6.0
	var z1 := 14.0
	var floor_y := ClavegueramShell.WALK_H
	var root := _room_shell("MagatzemNeteja", x0, x1, z0, z1, floor_y,
		["west", "north", "south"])
	_finish_wall_x(root, x0 + WALL_T * 0.5, 1.0, z0 + WALL_T * 0.5,
		z1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_z(root, z0 + WALL_T * 0.5, 1.0, x0 + WALL_T * 0.5,
		x1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_z(root, z1 - WALL_T * 0.5, -1.0, x0 + WALL_T * 0.5,
		x1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_x(root, x1 - WALL_T * 0.5, -1.0, z0 + WALL_T * 0.5,
		ClavegueramShell.WEST_DOOR_Z0, floor_y, CEIL_H)
	_finish_wall_x(root, x1 - WALL_T * 0.5, -1.0, ClavegueramShell.WEST_DOOR_Z1,
		z1 - WALL_T * 0.5, floor_y, CEIL_H)
	_room_beams(root, x0, x1, z0, z1, floor_y, CEIL_H, true)
	return root


## Sala de decantació al fons nord de la galeria principal (X -5..5, Z -36..-30).
func _build_north_room() -> Node3D:
	var x0 := -5.0
	var x1 := 5.0
	var z0 := -36.0
	var z1 := ClavegueramShell.MAIN_Z0
	var floor_y := 0.0
	var root := _room_shell("SalaDecantacio", x0, x1, z0, z1, floor_y,
		["north", "west", "east"], 0.0)
	_finish_wall_z(root, z0 + WALL_T * 0.5, 1.0, x0 + WALL_T * 0.5,
		x1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_x(root, x0 + WALL_T * 0.5, 1.0, z0 + WALL_T * 0.5,
		z1 - WALL_T * 0.5, floor_y, CEIL_H)
	_finish_wall_x(root, x1 - WALL_T * 0.5, -1.0, z0 + WALL_T * 0.5,
		z1 - WALL_T * 0.5, floor_y, CEIL_H)
	# Cara nord del tancament de la galeria principal, a banda i banda de la porta.
	var end_face := z1 - 0.2 - WALL_T * 0.5
	_finish_wall_z(root, end_face, -1.0, x0 + WALL_T * 0.5,
		ClavegueramShell.NORTH_DOOR_X0, floor_y, CEIL_H)
	_finish_wall_z(root, end_face, -1.0, ClavegueramShell.NORTH_DOOR_X1,
		x1 - WALL_T * 0.5, floor_y, CEIL_H)
	_room_beams(root, x0, x1, z0, z1, floor_y, CEIL_H, false)
	return root


## Construeix sòl, sostre i les parets indicades d'una sala. `x0..x1` i
## `z0..z1` són les línies centre de les parets.
func _room_shell(room_name: String, x0: float, x1: float, z0: float, z1: float,
		floor_y: float, walls: Array, z_hi_extra := WALL_T * 0.5) -> Node3D:
	var root := Node3D.new()
	root.name = room_name
	_world.add_child(root)
	var top := CEIL_H + 0.45
	var span_x := (x1 - x0) + WALL_T
	var span_z := (z1 - z0) + WALL_T * 0.5 + z_hi_extra
	var cx := (x0 + x1) * 0.5
	var cz := z0 - WALL_T * 0.5 + span_z * 0.5
	_shell.solid_box(Vector3(span_x - WALL_T * 2.0, 0.4, span_z - WALL_T * 2.0),
		Vector3(cx, floor_y - 0.2, cz), _shell.concrete_dark_mat, Vector3.ZERO, root)
	_shell.solid_box(Vector3(span_x - WALL_T * 2.0, 0.5, span_z - WALL_T * 2.0),
		Vector3(cx, CEIL_H + 0.25, cz), _shell.concrete_dark_mat, Vector3.ZERO, root)
	var wall_zc := (z0 + z1) * 0.5
	if walls.has("west"):
		_shell.wall_box(root, Vector3(WALL_T, top, z1 - z0),
			Vector3(x0, 0.0, wall_zc))
	if walls.has("east"):
		_shell.wall_box(root, Vector3(WALL_T, top, z1 - z0),
			Vector3(x1, 0.0, wall_zc))
	if walls.has("north"):
		_shell.wall_box(root, Vector3(span_x, top, WALL_T),
			Vector3(cx, 0.0, z0))
	if walls.has("south"):
		_shell.wall_box(root, Vector3(span_x, top, WALL_T),
			Vector3(cx, 0.0, z1))
	return root


## Acabat de paret a X constant: sòcol verd, línia groga, juntes, pilastres i
## forats de tirant. `face_x` és la cara interior del mur.
func _finish_wall_x(parent: Node3D, face_x: float, face_sign: float,
		z0: float, z1: float, floor_y: float, ceil_h: float) -> void:
	var len := z1 - z0
	if len <= 0.15:
		return
	var zc := (z0 + z1) * 0.5
	var px := face_x + face_sign * 0.016
	_shell.mesh_box(Vector3(0.03, 1.02, len - 0.04),
		Vector3(px, floor_y + 0.52, zc), _shell.paint_green_mat, Vector3.ZERO, parent)
	_shell.mesh_box(Vector3(0.026, 0.055, len - 0.04),
		Vector3(px + face_sign * 0.004, floor_y + 1.08, zc),
		_shell.hazard_yellow_mat, Vector3.ZERO, parent)
	var rib_z := z0 + 1.3
	while rib_z < z1 - 0.7:
		_shell.mesh_box(Vector3(0.22, ceil_h - floor_y, 0.34),
			Vector3(face_x + face_sign * 0.11, floor_y + (ceil_h - floor_y) * 0.5, rib_z),
			_shell.concrete_mat, Vector3.ZERO, parent)
		_shell.mesh_box(Vector3(0.02, ceil_h - 1.46, 0.05),
			Vector3(face_x + face_sign * 0.226, 1.4 + (ceil_h - 1.46) * 0.5, rib_z),
			_shell.dark_mat, Vector3.ZERO, parent)
		rib_z += BEAM_STEP
	for row_y in [floor_y + 0.34, ceil_h - 0.95]:
		var hz := z0 + 0.7
		while hz < z1 - 0.3:
			_shell.mesh_box(Vector3(0.018, 0.042, 0.042),
				Vector3(face_x + face_sign * 0.026, float(row_y), hz),
				_shell.dark_mat, Vector3.ZERO, parent)
			hz += 1.4


## Acabat de paret a Z constant (mateix llenguatge que `_finish_wall_x`).
func _finish_wall_z(parent: Node3D, face_z: float, face_sign: float,
		x0: float, x1: float, floor_y: float, ceil_h: float) -> void:
	var len := x1 - x0
	if len <= 0.15:
		return
	var xc := (x0 + x1) * 0.5
	var pz := face_z + face_sign * 0.016
	_shell.mesh_box(Vector3(len - 0.04, 1.02, 0.03),
		Vector3(xc, floor_y + 0.522, pz), _shell.paint_green_mat, Vector3.ZERO, parent)
	_shell.mesh_box(Vector3(len - 0.04, 0.055, 0.026),
		Vector3(xc, floor_y + 1.083, face_z + face_sign * 0.020),
		_shell.hazard_yellow_mat, Vector3.ZERO, parent)
	var rib_x := x0 + 1.3
	while rib_x < x1 - 0.7:
		_shell.mesh_box(Vector3(0.34, ceil_h - floor_y, 0.18),
			Vector3(rib_x, floor_y + (ceil_h - floor_y) * 0.5, face_z + face_sign * 0.09),
			_shell.concrete_mat, Vector3.ZERO, parent)
		_shell.mesh_box(Vector3(0.045, ceil_h - 1.46, 0.018),
			Vector3(rib_x, 1.4 + (ceil_h - 1.46) * 0.5, face_z + face_sign * 0.188),
			_shell.dark_mat, Vector3.ZERO, parent)
		rib_x += BEAM_STEP
	for row_y in [floor_y + 0.34, ceil_h - 0.95]:
		var hx := x0 + 0.7
		while hx < x1 - 0.3:
			_shell.mesh_box(Vector3(0.042, 0.042, 0.016),
				Vector3(hx, float(row_y), face_z + face_sign * 0.026),
				_shell.dark_mat, Vector3.ZERO, parent)
			hx += 1.4


## Bigues del sostre i juntes del terra de la sala.
func _room_beams(parent: Node3D, x0: float, x1: float, z0: float, z1: float,
		floor_y: float, ceil_h: float, beams_along_x: bool) -> void:
	var ix0 := x0 + WALL_T * 0.5
	var ix1 := x1 - WALL_T * 0.5
	var iz0 := z0 + WALL_T * 0.5
	var iz1 := z1 - WALL_T * 0.5
	if beams_along_x:
		var bz := iz0 + 2.0
		while bz < iz1 - 0.8:
			_shell.mesh_box(Vector3(ix1 - ix0, 0.26, 0.30),
				Vector3((ix0 + ix1) * 0.5, ceil_h - 0.13, bz),
				_shell.concrete_mat, Vector3.ZERO, parent)
			_shell.mesh_box(Vector3(0.03, 0.007, iz1 - iz0 - 0.3),
				Vector3((ix0 + ix1) * 0.5, floor_y + 0.0035, bz),
				_shell.dark_mat, Vector3.ZERO, parent)
			bz += 2.6
	else:
		var bx := ix0 + 2.5
		while bx < ix1 - 0.8:
			_shell.mesh_box(Vector3(0.30, 0.26, iz1 - iz0),
				Vector3(bx, ceil_h - 0.13, (iz0 + iz1) * 0.5),
				_shell.concrete_mat, Vector3.ZERO, parent)
			_shell.mesh_box(Vector3(0.03, 0.007, iz1 - iz0 - 0.3),
				Vector3(bx, floor_y + 0.0035, (iz0 + iz1) * 0.5),
				_shell.dark_mat, Vector3.ZERO, parent)
			bx += 2.5
	_shell.mesh_box(Vector3(ix1 - ix0 - 0.3, 0.008, 0.03),
		Vector3((ix0 + ix1) * 0.5, floor_y + 0.006, (iz0 + iz1) * 0.5),
		_shell.dark_mat, Vector3.ZERO, parent)
