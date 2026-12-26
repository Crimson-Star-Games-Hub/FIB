extends Node3D
## **Interior del Motel de El Raso**: dues plantes. La planta baixa té la
## recepció, el passadís central i sis habitacions (3..6); la planta alta té un
## replà sobre la recepció (amb l'escala interior i la porta única del balcó),
## el passadís alt i sis habitacions més (7..12). S'hi entra per la porta de la
## façana oest del motel exterior (`scenes/raso.tscn`) o, per l'accés ràpid de
## l'escala exterior, per la porta del balcó de la planta alta.
##
## Aquest script només orquestra l'escena i construeix l'estructura de la
## planta baixa (terres, forjat amb el buit de l'escala, parets, obertures i
## juntes de formigó); la planta alta viu a `scripts/motel_upper_floor.gd`. El
## mobiliari, les portes, els rètols i els llums viuen a `scripts/motel_props.gd`
## (recepció, replà i passadissos) i `scripts/motel_room_props.gd` (habitacions);
## els materials i primitives a `scripts/motel_builder.gd`. Les mides i les
## habitacions són a `scripts/motel_layout.gd`, compartides amb el mapa.
##
## Estil: **Brutalista/Racionalista** — formigó vist, juntes de forjat i
## regles d'acer, cel ras amb bigues i serveis exposats, catifes fosques i
## llums càlids industrials. Els mobles són peces hero de Blender del kit
## `assets/models/raso_brutalist/` (`RasoAssets`).
##
## L'**habitació 3** (ala sud, al fons) és la de la missió: en Jonatan hi reté la
## María. La porta té `lock_flag = "motel_encarrec_acceptat"`: només s'obre quan
## el jugador accepta l'encàrrec de l'Elías.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. L'entrada és a l'oest
## (X = −18, Z = 0) i el passadís va cap a l'est.

const MotelBuilderScript := preload("res://scripts/motel_builder.gd")
const MotelPropsScript := preload("res://scripts/motel_props.gd")
const MotelRoomPropsScript := preload("res://scripts/motel_room_props.gd")
const MotelUpperFloorScript := preload("res://scripts/motel_upper_floor.gd")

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
const ROOMS: Array = MotelLayout.ROOMS
const UPPER_ROOMS: Array = MotelLayout.UPPER_ROOMS
const UPPER_FLOOR_Y := MotelLayout.UPPER_FLOOR_Y
const UPPER_FLOOR_H := MotelLayout.UPPER_FLOOR_H

var _builder: MotelBuilder
var _props: MotelProps
var _room_props: MotelRoomProps
var _upper


func _ready() -> void:
	_builder = MotelBuilderScript.new(self, ROOMS + UPPER_ROOMS)
	_props = MotelPropsScript.new(_builder)
	_room_props = MotelRoomPropsScript.new(_builder)
	_upper = MotelUpperFloorScript.new(_builder)
	_build_shell()
	_upper.build(self)
	var furniture := Node3D.new()
	furniture.name = "Mobiliari"
	add_child(furniture)
	_props.build_reception(furniture)
	_props.build_corridor(furniture)
	_props.build_upper_landing(furniture)
	_props.build_corridor(furniture, UPPER_FLOOR_Y, UPPER_FLOOR_H)
	for room in ROOMS:
		_room_props.build_room(room, furniture)
	for room in UPPER_ROOMS:
		_room_props.build_room(room, furniture, UPPER_FLOOR_Y, true)
	_room_props.build_jonatan_room_extra(furniture)
	_props.build_doors(furniture)
	_props.build_signs(furniture)
	_props.build_lights(furniture)
	_props.build_lights(furniture, UPPER_FLOOR_Y, UPPER_FLOOR_H, UPPER_ROOMS)
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	if _builder != null:
		_builder.process_flicker()


# --- Wrappers cap al builder per a l'estructura ------------------------------

func _mat(name: String) -> Material:
	return _builder.mat(name)


func _mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	return _builder.mesh_box(size, pos, mat, rot, parent)


func _solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> StaticBody3D:
	return _builder.solid_box(size, pos, mat, rot, parent)


func _add_trim(pos: Vector3, size: Vector3, parent: Node) -> void:
	# Regle d'acer / junta de formigó (substitueix les antigues motllures daurades).
	_mesh_box(size, pos, _mat("trim"), Vector3.ZERO, parent)


# ============================================================================
#  Estructura
# ============================================================================

func _build_shell() -> void:
	var root := Node3D.new()
	root.name = "Estructura"
	add_child(root)

	# Solera de formigó polit i forjat entre plantes (4,0..4,4) amb el buit de
	# l'escala al racó nord-oest (X -18..-11,9, Z -14..-11,25).
	_solid_box(Vector3(33.4, 0.4, 28.4), Vector3(-1.5, -0.2, 0), _mat("floor"),
		Vector3.ZERO, root)
	var slab_y := FLOOR_H + 0.2
	var hole_z1 := MotelLayout.STAIR_HOLE_Z1
	var hole_x1 := MotelLayout.STAIR_HOLE_X1
	# Peça sud (cobreix tota l'amplada a partir de la vora sud del buit).
	_solid_box(Vector3(33.4, 0.4, 14.2 - hole_z1),
		Vector3(-1.5, slab_y, (hole_z1 + 14.2) * 0.5), _mat("ceiling"),
		Vector3.ZERO, root)
	# Peça nord-est (a l'est del buit, fins a la paret est).
	_solid_box(Vector3(15.2 - hole_x1, 0.4, hole_z1 + 14.2),
		Vector3((hole_x1 + 15.2) * 0.5, slab_y, (-14.2 + hole_z1) * 0.5),
		_mat("ceiling"), Vector3.ZERO, root)

	# Parets exteriors de formigó vist. Oest amb l'obertura de l'entrada (Z −0.9..0.9).
	_solid_box(Vector3(WALL_T, FLOOR_H, 13.1), Vector3(X0, FLOOR_H * 0.5, -7.45),
		_mat("wall"), Vector3.ZERO, root)
	_solid_box(Vector3(WALL_T, FLOOR_H, 13.1), Vector3(X0, FLOOR_H * 0.5, 7.45),
		_mat("wall"), Vector3.ZERO, root)
	_solid_box(Vector3(WALL_T, 1.4, 1.8), Vector3(X0, 3.3, 0), _mat("wall"),
		Vector3.ZERO, root)
	_solid_box(Vector3(WALL_T, FLOOR_H, 28.0), Vector3(X1, FLOOR_H * 0.5, 0),
		_mat("wall"), Vector3.ZERO, root)
	_solid_box(Vector3(X1 - X0 - WALL_T, FLOOR_H, WALL_T), Vector3(-1.5, FLOOR_H * 0.5, Z0),
		_mat("wall"), Vector3.ZERO, root)
	_solid_box(Vector3(X1 - X0 - WALL_T, FLOOR_H, WALL_T), Vector3(-1.5, FLOOR_H * 0.5, Z1),
		_mat("wall"), Vector3.ZERO, root)

	# Paret que separa la recepció del passadís, amb l'obertura central.
	_solid_box(Vector3(WALL_T, FLOOR_H, 10.85), Vector3(CORRIDOR_X0, FLOOR_H * 0.5, -8.425),
		_mat("panel"), Vector3.ZERO, root)
	_solid_box(Vector3(WALL_T, FLOOR_H, 10.85), Vector3(CORRIDOR_X0, FLOOR_H * 0.5, 8.425),
		_mat("panel"), Vector3.ZERO, root)
	_solid_box(Vector3(WALL_T, 0.8, 6.0), Vector3(CORRIDOR_X0, 3.6, 0), _mat("panel"),
		Vector3.ZERO, root)

	# Parets del passadís amb les obertures de les habitacions.
	_build_corridor_wall(CORRIDOR_Z, 1, root)
	_build_corridor_wall(-CORRIDOR_Z, -1, root)

	# Separacions entre habitacions.
	for x in [1.0, 8.0]:
		for side_value in [-1.0, 1.0]:
			var side := float(side_value)
			var z0: float = side * (CORRIDOR_Z + WALL_T * 0.5)
			var z1: float = side * (Z1 - WALL_T * 0.5)
			_solid_box(Vector3(WALL_T, FLOOR_H, absf(z1 - z0)),
				Vector3(float(x), FLOOR_H * 0.5, (z0 + z1) * 0.5), _mat("wall"),
				Vector3.ZERO, root)

	# Juntes de forjat i regles d'acer de la recepció i del passadís. Les baixes
	# (0,95 m) es parteixen al voltant de les portes: si travessessin l'obertura
	# quedarien flotant en obrir la porta. Les altes (3,15 m) passen per sobre
	# de les llindes i poden anar senceres.
	var entrance_gap: Array = [Vector2(-1.05, 1.05)]
	_add_trim_run_z(X0 + 0.18, 0.95, -13.8, 13.8, entrance_gap, root)
	_add_trim_run_z(X0 + 0.18, 3.15, -13.8, 13.8, [], root)
	var room_gaps: Array = []
	for cx in ROOM_CENTERS:
		room_gaps.append(Vector2(cx - DOOR_W * 0.5 - 0.05, cx + DOOR_W * 0.5 + 0.05))
	for z in [CORRIDOR_Z - 0.18, -CORRIDOR_Z + 0.18]:
		_add_trim_run_x(z, 0.95, -5.8, 14.8, room_gaps, root)
		_add_trim_run_x(z, 3.15, -5.8, 14.8, [], root)

	# Bigues de formigó vistes sota la llosa del sostre (el cap entra dins la
	# llosa i a cotes diferents perquè no coincideixi amb les parets ni entre elles).
	# La biga de X = -14 es parteix al voltant del buit de l'escala per no
	# travessar-lo i deixar pas lliure al cap del jugador.
	for x in [-14.0, -8.0, -2.0, 4.0, 10.0]:
		if is_equal_approx(float(x), -14.0):
			var beam_len := 14.0 - hole_z1
			_mesh_box(Vector3(0.34, 0.38, beam_len),
				Vector3(float(x), FLOOR_H - 0.16, (hole_z1 + 14.0) * 0.5),
				_mat("panel"), Vector3.ZERO, root)
		else:
			_mesh_box(Vector3(0.34, 0.38, 28.0), Vector3(float(x), FLOOR_H - 0.16, 0.0),
				_mat("panel"), Vector3.ZERO, root)
	for z in [-11.0, -7.0, 7.0, 11.0]:
		_mesh_box(Vector3(33.0, 0.32, 0.30), Vector3(-1.5, FLOOR_H - 0.11, float(z)),
			_mat("panel"), Vector3.ZERO, root)
	# Serveis exposats del passadís: conducte d'acer, safata de cables i canonada.
	_mesh_box(Vector3(19.5, 0.30, 0.42), Vector3(4.3, FLOOR_H - 0.52, -2.55),
		_mat("metal"), Vector3.ZERO, root)
	for x in [-4.0, 0.0, 4.0, 8.0, 12.0]:
		_mesh_box(Vector3(0.06, 0.34, 0.06), Vector3(float(x), FLOOR_H - 0.18, -2.55),
			_mat("steel_dark"), Vector3.ZERO, root)
	_mesh_box(Vector3(19.5, 0.07, 0.36), Vector3(4.3, FLOOR_H - 0.50, 2.55),
		_mat("steel_dark"), Vector3.ZERO, root)
	_mesh_box(Vector3(19.5, 0.05, 0.05), Vector3(4.3, FLOOR_H - 0.36, 2.15),
		_mat("rust"), Vector3.ZERO, root)
	# Faixa de pintura industrial esgotada a la paret del passadís. Es parteix
	# al voltant de les obertures de les habitacions (igual que les regles) per
	# no travessar cap porta.
	for z in [CORRIDOR_Z - 0.17, -CORRIDOR_Z + 0.17]:
		for seg in MeshFactory.segments_outside(-5.8, 14.8, room_gaps):
			var length := seg.y - seg.x
			if length <= 0.01:
				continue
			_mesh_box(Vector3(length, 0.16, 0.03),
				Vector3((seg.x + seg.y) * 0.5, 1.52, float(z)),
				_mat("rust"), Vector3.ZERO, root)


## Regle d'acer / junta al llarg de l'eix X (z fixa), partida als trams que
## queden fora de les obertures de `gaps`.
func _add_trim_run_x(z: float, y: float, x0: float, x1: float, gaps: Array,
		parent: Node) -> void:
	for seg in MeshFactory.segments_outside(x0, x1, gaps):
		var length := seg.y - seg.x
		if length <= 0.01:
			continue
		_add_trim(Vector3((seg.x + seg.y) * 0.5, y, z), Vector3(length, 0.06, 0.06),
			parent)


## Regle d'acer / junta al llarg de l'eix Z (x fixa), partida als trams que
## queden fora de les obertures de `gaps`.
func _add_trim_run_z(x: float, y: float, z0: float, z1: float, gaps: Array,
		parent: Node) -> void:
	for seg in MeshFactory.segments_outside(z0, z1, gaps):
		var length := seg.y - seg.x
		if length <= 0.01:
			continue
		_add_trim(Vector3(x, y, (seg.x + seg.y) * 0.5), Vector3(0.06, 0.06, length),
			parent)


func _build_corridor_wall(z: float, side: int, parent: Node3D) -> void:
	var segments := [[-5.85, -3.1], [-1.9, 3.9], [5.1, 10.9], [12.1, 14.85]]
	for seg in segments:
		_solid_box(Vector3(seg[1] - seg[0], FLOOR_H, WALL_T),
			Vector3((seg[0] + seg[1]) * 0.5, FLOOR_H * 0.5, z), _mat("panel"),
			Vector3.ZERO, parent)
	for cx in ROOM_CENTERS:
		# Llinda sobre la porta.
		_solid_box(Vector3(DOOR_W, FLOOR_H - DOOR_H, WALL_T),
			Vector3(cx, (FLOOR_H + DOOR_H) * 0.5, z), _mat("panel"),
			Vector3.ZERO, parent)
		# Marc d'acer a la cara del passadís.
		var face_z := z - float(side) * (WALL_T * 0.5 + 0.03)
		for sx in [-DOOR_W * 0.5, DOOR_W * 0.5]:
			_add_trim(Vector3(cx + sx, DOOR_H * 0.5, face_z),
				Vector3(0.06, DOOR_H + 0.08, 0.06), parent)
		_add_trim(Vector3(cx, DOOR_H + 0.04, face_z),
			Vector3(DOOR_W + 0.12, 0.06, 0.04), parent)
