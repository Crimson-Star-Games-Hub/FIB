extends RefCounted
## **Planta alta de l'interior del Motel de El Raso**: estructura de la segona
## planta, escala interior darrere la recepcio, baranes del buit de l'escala,
## finestres interiors de la facana oest i detalls constructius.
##
## Completa el patrò de `motel_world.gd` (que construeix la planta baixa i
## delega aquí la planta alta) i treballa amb les mateixes constants de
## `MotelLayout`, el `MotelBuilder` i les peces hero de `RasoAssets`. Les
## finestres de la paret oest es col·loquen a l'interior perque coincideixin
## amb les obertures de la facana exterior (`RB_MotelBlock`): a baix a la
## recepcio i a dalt al repla de l'escala.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")

const FLOOR_H := MotelLayout.FLOOR_H
const WALL_T := MotelLayout.WALL_T
const X0 := MotelLayout.X0
const X1 := MotelLayout.X1
const Z0 := MotelLayout.Z0
const Z1 := MotelLayout.Z1
const CORRIDOR_Z := MotelLayout.CORRIDOR_Z
const CORRIDOR_X0 := MotelLayout.CORRIDOR_X0
const DOOR_W := MotelLayout.DOOR_W
const DOOR_H := MotelLayout.DOOR_H
const ROOM_CENTERS := MotelLayout.ROOM_CENTERS
const UPPER_FLOOR_Y := MotelLayout.UPPER_FLOOR_Y
const UPPER_FLOOR_H := MotelLayout.UPPER_FLOOR_H
const UPPER_ROOF_T := MotelLayout.UPPER_ROOF_T
const UPPER_BALCONY_DOOR_Z := MotelLayout.UPPER_BALCONY_DOOR_Z
const STAIR_HOLE_X0 := MotelLayout.STAIR_HOLE_X0
const STAIR_HOLE_X1 := MotelLayout.STAIR_HOLE_X1
const STAIR_HOLE_Z0 := MotelLayout.STAIR_HOLE_Z0
const STAIR_HOLE_Z1 := MotelLayout.STAIR_HOLE_Z1
const STAIR_RUN_X0 := MotelLayout.STAIR_RUN_X0
const STAIR_RUN_X1 := MotelLayout.STAIR_RUN_X1
const STAIR_Z0 := MotelLayout.STAIR_Z0
const STAIR_Z1 := MotelLayout.STAIR_Z1
const STAIR_STEPS := MotelLayout.STAIR_STEPS
const STAIR_RISE := MotelLayout.STAIR_RISE

## Alçada del passamà per damunt del repla alt.
const GUARD_H := 1.05
## Amplades de la finestra hero escalada per a la facana oest.
const WEST_WINDOW_SCALE := 0.72
const WEST_WINDOW_ZS := [-10.5, -6.5, -2.5, 2.5, 6.5, 10.5]
const UPPER_WEST_WINDOW_ZS := [-10.5, -6.5, -2.5, 2.5, 6.5]
const WALL_TOP := UPPER_FLOOR_Y + UPPER_FLOOR_H

var b: MotelBuilder


func _init(builder: MotelBuilder) -> void:
	b = builder


func _mat(name: String) -> Material:
	return b.mat(name)


func _mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	return b.mesh_box(size, pos, mat, rot, parent)


func _solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> StaticBody3D:
	return b.solid_box(size, pos, mat, rot, parent)


func _add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node = null) -> OmniLight3D:
	return b.add_light(pos, color, energy, light_range, parent, false)


func _add_trim(pos: Vector3, size: Vector3, parent: Node) -> void:
	_mesh_box(size, pos, _mat("trim"), Vector3.ZERO, parent)


# ============================================================================
#  Estructura de la planta alta
# ============================================================================

func build(parent: Node) -> void:
	var root := Node3D.new()
	root.name = "PlantaAlta"
	parent.add_child(root)
	_build_outer_walls(root)
	_build_corridor_walls(root)
	_build_room_dividers(root)
	_build_ceiling_and_beams(root)
	_build_trims(root)
	_build_stairs(root)
	_build_west_windows(root)


func _build_outer_walls(root: Node3D) -> void:
	# Els murs exteriors arrenquen sobre el forjat (4,4) i tanquen contra el
	# sostre de la planta alta (8,0); la vora del forjat queda vista com a
	# faixa de formigó entre plantes.
	var wall_h := WALL_TOP - UPPER_FLOOR_Y
	var wall_y := (WALL_TOP + UPPER_FLOOR_Y) * 0.5
	_solid_box(Vector3(X1 - X0 - WALL_T, wall_h, WALL_T),
		Vector3((X0 + X1) * 0.5, wall_y, Z0), _mat("wall"), Vector3.ZERO, root)
	_solid_box(Vector3(X1 - X0 - WALL_T, wall_h, WALL_T),
		Vector3((X0 + X1) * 0.5, wall_y, Z1), _mat("wall"), Vector3.ZERO, root)
	_solid_box(Vector3(WALL_T, wall_h, Z1 - Z0), Vector3(X1, wall_y, 0.0),
		_mat("wall"), Vector3.ZERO, root)
	# Paret oest amb l'obertura de la porta del balco (Z 9,4..10,6).
	var door_x0 := UPPER_BALCONY_DOOR_Z - DOOR_W * 0.5
	var door_x1 := UPPER_BALCONY_DOOR_Z + DOOR_W * 0.5
	var north_len := door_x0 - Z0
	_solid_box(Vector3(WALL_T, wall_h, north_len),
		Vector3(X0, wall_y, Z0 + north_len * 0.5), _mat("wall"), Vector3.ZERO, root)
	var south_len := Z1 - door_x1
	_solid_box(Vector3(WALL_T, wall_h, south_len),
		Vector3(X0, wall_y, Z1 - south_len * 0.5), _mat("wall"), Vector3.ZERO, root)
	var lintel_h := WALL_TOP - (UPPER_FLOOR_Y + DOOR_H)
	_solid_box(Vector3(WALL_T, lintel_h, DOOR_W),
		Vector3(X0, WALL_TOP - lintel_h * 0.5, UPPER_BALCONY_DOOR_Z), _mat("wall"),
		Vector3.ZERO, root)


func _build_corridor_walls(root: Node3D) -> void:
	# Paret entre el repla i el passadis, amb l'obertura central de Z -3..3.
	var wall_h := UPPER_FLOOR_H
	var wall_y := UPPER_FLOOR_Y + wall_h * 0.5
	for side in [-1.0, 1.0]:
		var s := float(side)
		_solid_box(Vector3(WALL_T, wall_h, 10.85),
			Vector3(CORRIDOR_X0, wall_y, s * 8.425), _mat("panel"), Vector3.ZERO, root)
	var opening_h := 3.0
	var lintel_h := wall_h - opening_h
	_solid_box(Vector3(WALL_T, lintel_h, 6.0),
		Vector3(CORRIDOR_X0, UPPER_FLOOR_Y + opening_h + lintel_h * 0.5, 0.0),
		_mat("panel"), Vector3.ZERO, root)
	# Parets del passadis amb les obertures de les habitacions 7..12.
	_build_upper_corridor_wall(CORRIDOR_Z, 1, root)
	_build_upper_corridor_wall(-CORRIDOR_Z, -1, root)


func _build_upper_corridor_wall(z: float, side: int, parent: Node3D) -> void:
	var segments := [[-5.85, -3.1], [-1.9, 3.9], [5.1, 10.9], [12.1, 14.85]]
	var wall_y := UPPER_FLOOR_Y + UPPER_FLOOR_H * 0.5
	for seg in segments:
		_solid_box(Vector3(seg[1] - seg[0], UPPER_FLOOR_H, WALL_T),
			Vector3((seg[0] + seg[1]) * 0.5, wall_y, z), _mat("panel"),
			Vector3.ZERO, parent)
	for cx in ROOM_CENTERS:
		var lintel_h := UPPER_FLOOR_H - DOOR_H
		_solid_box(Vector3(DOOR_W, lintel_h, WALL_T),
			Vector3(cx, UPPER_FLOOR_Y + DOOR_H + lintel_h * 0.5, z), _mat("panel"),
			Vector3.ZERO, parent)
		var face_z := z - float(side) * (WALL_T * 0.5 + 0.03)
		for sx in [-DOOR_W * 0.5, DOOR_W * 0.5]:
			_add_trim(Vector3(cx + sx, UPPER_FLOOR_Y + DOOR_H * 0.5, face_z),
				Vector3(0.06, DOOR_H + 0.08, 0.06), parent)
		_add_trim(Vector3(cx, UPPER_FLOOR_Y + DOOR_H + 0.04, face_z),
			Vector3(DOOR_W + 0.12, 0.06, 0.04), parent)


func _build_room_dividers(root: Node3D) -> void:
	var wall_y := UPPER_FLOOR_Y + UPPER_FLOOR_H * 0.5
	for x in [1.0, 8.0]:
		for side_value in [-1.0, 1.0]:
			var side := float(side_value)
			var z0: float = side * (CORRIDOR_Z + WALL_T * 0.5)
			var z1: float = side * (Z1 - WALL_T * 0.5)
			_solid_box(Vector3(WALL_T, UPPER_FLOOR_H, absf(z1 - z0)),
				Vector3(float(x), wall_y, (z0 + z1) * 0.5), _mat("wall"),
				Vector3.ZERO, root)


func _build_ceiling_and_beams(root: Node3D) -> void:
	var ceiling_y := WALL_TOP + UPPER_ROOF_T * 0.5
	_mesh_box(Vector3(33.4, UPPER_ROOF_T, 28.4), Vector3(-1.5, ceiling_y, 0.0),
		_mat("ceiling"), Vector3.ZERO, root)
	# Bigues de formigó vistes sota el sostre de la planta alta.
	for x in [-14.0, -8.0, -2.0, 4.0, 10.0]:
		_mesh_box(Vector3(0.34, 0.32, 28.0), Vector3(float(x), WALL_TOP - 0.16, 0.0),
			_mat("panel"), Vector3.ZERO, root)
	for z in [-11.0, -7.0, 7.0, 11.0]:
		_mesh_box(Vector3(33.0, 0.26, 0.30), Vector3(-1.5, WALL_TOP - 0.13, float(z)),
			_mat("panel"), Vector3.ZERO, root)
	# Serveis exposats del passadís alt.
	_mesh_box(Vector3(19.5, 0.28, 0.38), Vector3(4.3, WALL_TOP - 0.46, -2.55),
		_mat("metal"), Vector3.ZERO, root)
	_mesh_box(Vector3(19.5, 0.06, 0.34), Vector3(4.3, WALL_TOP - 0.44, 2.55),
		_mat("steel_dark"), Vector3.ZERO, root)
	# Faixa de pintura industrial esgotada a la paret del passadís alt, partida
	# a les portes de les habitacions 7..12 perquè no les travessi.
	var door_gaps: Array = []
	for cx in ROOM_CENTERS:
		door_gaps.append(Vector2(cx - DOOR_W * 0.5 - 0.05, cx + DOOR_W * 0.5 + 0.05))
	for z in [CORRIDOR_Z - 0.17, -CORRIDOR_Z + 0.17]:
		for seg in MeshFactory.segments_outside(-5.8, 14.8, door_gaps):
			var length := seg.y - seg.x
			if length <= 0.01:
				continue
			_mesh_box(Vector3(length, 0.14, 0.03),
				Vector3((seg.x + seg.y) * 0.5, UPPER_FLOOR_Y + 1.45, float(z)),
				_mat("rust"), Vector3.ZERO, root)


func _build_trims(root: Node3D) -> void:
	# Regles d'acer del repla i del passadís alt, partides a les portes.
	var door_gaps: Array = []
	for cx in ROOM_CENTERS:
		door_gaps.append(Vector2(cx - DOOR_W * 0.5 - 0.05, cx + DOOR_W * 0.5 + 0.05))
	for z in [CORRIDOR_Z - 0.18, -CORRIDOR_Z + 0.18]:
		for y in [UPPER_FLOOR_Y + 0.95, WALL_TOP - 0.38]:
			var gaps: Array = door_gaps if y < UPPER_FLOOR_Y + 1.5 else []
			for seg in MeshFactory.segments_outside(-5.8, 14.8, gaps):
				var length := seg.y - seg.x
				if length > 0.01:
					_add_trim(Vector3((seg.x + seg.y) * 0.5, y, float(z)),
						Vector3(length, 0.05, 0.05), root)
	# La paret oest no duu regla perquè hi ha les finestres interiors i la porta
	# del balcó; els marcs de les finestres ja fan de junta.


# ============================================================================
#  Escala interior i baranes
# ============================================================================

func _build_stairs(root: Node3D) -> void:
	var stairs := Node3D.new()
	stairs.name = "EscalaPlantaAlta"
	root.add_child(stairs)
	var run_x := STAIR_RUN_X0
	var z_center := (STAIR_Z0 + STAIR_Z1) * 0.5
	var width_z := STAIR_Z1 - STAIR_Z0
	# Graons massissos de formigó, de terra fins a la cota de la planta alta.
	for i in range(STAIR_STEPS):
		var top := STAIR_RISE * float(i + 1)
		var step_w := (STAIR_RUN_X1 - STAIR_RUN_X0) / float(STAIR_STEPS)
		var x_center := run_x + step_w * (float(i) + 0.5)
		_solid_box(Vector3(step_w + 0.02, top, width_z),
			Vector3(x_center, top * 0.5, z_center), _mat("floor"), Vector3.ZERO, stairs)
	# Paret sud de l'escala (separa el tram del rebedor) i barana del replà.
	var stair_len := STAIR_RUN_X1 - STAIR_RUN_X0
	var stair_wall_h := UPPER_FLOOR_Y + GUARD_H
	_solid_box(Vector3(stair_len, stair_wall_h, 0.16),
		Vector3((STAIR_RUN_X0 + STAIR_RUN_X1) * 0.5, stair_wall_h * 0.5,
			STAIR_HOLE_Z1), _mat("panel"), Vector3.ZERO, stairs)
	_add_trim(Vector3((STAIR_RUN_X0 + STAIR_RUN_X1) * 0.5, stair_wall_h + 0.01,
		STAIR_HOLE_Z1), Vector3(stair_len + 0.04, 0.08, 0.20), stairs)
	# Barana del buit sobre el replà d'entrada (Z -11,25, X -18..-16,6).
	var landing_len := STAIR_RUN_X0 - STAIR_HOLE_X0
	_solid_box(Vector3(landing_len, GUARD_H, 0.12),
		Vector3(STAIR_HOLE_X0 + landing_len * 0.5, UPPER_FLOOR_Y + GUARD_H * 0.5,
			STAIR_HOLE_Z1), _mat("panel"), Vector3.ZERO, stairs)
	for sx in [STAIR_HOLE_X0 + 0.08, STAIR_RUN_X0 - 0.08]:
		_solid_box(Vector3(0.10, GUARD_H + 0.12, 0.10),
			Vector3(sx, UPPER_FLOOR_Y + (GUARD_H + 0.12) * 0.5, STAIR_HOLE_Z1),
			_mat("trim"), Vector3.ZERO, stairs)
	_add_trim(Vector3(STAIR_HOLE_X0 + landing_len * 0.5,
		UPPER_FLOOR_Y + GUARD_H + 0.04, STAIR_HOLE_Z1),
		Vector3(landing_len + 0.1, 0.08, 0.10), stairs)


# ============================================================================
#  Finestres interiors de la facana oest
# ============================================================================

func _build_west_windows(root: Node3D) -> void:
	# Recepció (planta baixa): sis finestres a la paret oest, flanquejant la
	# porta d'entrada. Queden a la cara interior perque es vegin des de dins i
	# centrades amb les finestres de la façana exterior (1,95 m).
	for z in WEST_WINDOW_ZS:
		_add_west_window(root, float(z), 1.95)
	# Repla de la planta alta: cinc finestres i la porta del balco.
	for z in UPPER_WEST_WINDOW_ZS:
		_add_west_window(root, float(z), UPPER_FLOOR_Y + 1.95)


func _add_west_window(root: Node3D, z: float, y: float) -> void:
	var pos := Vector3(X0 + WALL_T * 0.5 + 0.04, y, z)
	RASO_ASSETS.spawn(root, "window", pos, 90.0, WEST_WINDOW_SCALE, false)
	_add_light(Vector3(pos.x + 0.55, y + 0.2, z), MotelBuilder.MOON, 0.45, 5.0, root)
