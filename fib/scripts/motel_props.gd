class_name MotelProps
extends RefCounted
## Mobiliari, portes, rètols i llums de l'interior del Motel. Treballa sobre un
## `MotelBuilder` (materials PBR i primitives) i les constants de `MotelLayout`.
## La recepció i el passadís fan servir les peces hero de Blender del kit
## `assets/models/raso_brutalist/` (`RasoAssets`) i, per a la màquina
## expenedora i el carro de neteja, els assets del kit de l'hospital.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")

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
const ROOMS := MotelLayout.ROOMS
const UPPER_ROOMS := MotelLayout.UPPER_ROOMS
const UPPER_FLOOR_Y := MotelLayout.UPPER_FLOOR_Y
const UPPER_FLOOR_H := MotelLayout.UPPER_FLOOR_H
const UPPER_BALCONY_DOOR_Z := MotelLayout.UPPER_BALCONY_DOOR_Z

const LAMP_COLOR := Color(1.0, 0.80, 0.56)
const LOBBY_LAMP_ENERGY := 3.4
const ROOM_LAMP_ENERGY := 2.4
const SCONCE_ENERGY := 2.2
const SCONCE_RANGE := 7.5

## Cares vistes de les parets i cota del cel ras, des del terra de cada planta.
const CORRIDOR_FACE := 2.85
const OUTER_FACE := 13.85
const WEST_FACE := -17.85
const CEILING := 3.90
const UPPER_CEILING := 3.52

## Panys de paret plena del passadís per als aplics (`x`, `side`: +1 sud,
## -1 nord). Queden centrats entre portes i rètols, mai damunt d'un cartell
## ni d'un tauló d'anuncis.
const CORRIDOR_SCONCE_BAYS: Array = [
	{"x": -4.475, "side": -1},
	{"x": 1.0, "side": 1},
	{"x": 8.0, "side": -1},
	{"x": 13.475, "side": 1},
]

var b: MotelBuilder


func _init(builder: MotelBuilder) -> void:
	b = builder


# --- Wrappers cap al builder ------------------------------------------------

func _mat(name: String) -> Material:
	return b.mat(name)


func _mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	return b.mesh_box(size, pos, mat, rot, parent)


func _mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material,
		rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	return b.mesh_cylinder(radius, height, pos, mat, rot, parent)


func _add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node = null, flicker := false) -> OmniLight3D:
	return b.add_light(pos, color, energy, light_range, parent, flicker)


func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, scale_f := 1.0,
		collide := false, parent: Node = null) -> Node3D:
	var target: Node = parent if parent != null else b.scene_root
	return RASO_ASSETS.spawn(target, asset, pos, yaw_deg, scale_f, collide)


# ============================================================================
#  Recepció
# ============================================================================

func build_reception(root: Node) -> void:
	# Paret de llistons darrere el taulell i els dos pilars: els dibuixa el model
	# de la planta, aquí només tenen el cos.
	b.solid(Vector3(7.2, FLOOR_H, 0.18), Vector3(-11.5, FLOOR_H * 0.5, -6.8), root)
	for z in [8.6, -8.6]:
		b.solid(Vector3(0.62, FLOOR_H, 0.62), Vector3(-15.5, FLOOR_H * 0.5, z), root)
	_hero("motel_desk", Vector3(-11.5, 0.0, -5.0), 0.0, 1.0, true, root)
	_hero("key_board", Vector3(-11.5, 2.04, -6.69), 0.0, 1.0, false, root)

	# Racó d'espera al voltant de la tauleta. Tots els seients miren cap a +Z.
	_mesh_box(Vector3(6.4, 0.02, 6.0), Vector3(-11.4, 0.014, 2.6), _mat("carpet"),
		Vector3.ZERO, root)
	_hero("sofa", Vector3(-12.0, 0.0, 4.5), 180.0, 1.0, true, root)
	_hero("armchair", Vector3(-9.4, 0.0, 2.6), -90.0, 1.0, true, root)
	_hero("armchair", Vector3(-12.0, 0.0, 0.7), 8.0, 1.0, true, root)
	_hero("coffee_table", Vector3(-12.0, 0.0, 2.55), 0.0, 1.0, true, root)
	_hero("motel_floor_lamp", Vector3(-13.75, 0.0, 4.7), 0.0, 1.0, true, root)

	_hero("plant", Vector3(-7.2, 0.0, -8.8), 0.0, 1.0, false, root)
	_hero("plant", Vector3(-16.9, 0.0, 12.9), 70.0, 1.0, false, root)
	_hero("luggage_cart", Vector3(-15.0, 0.0, 6.6), 12.0, 1.0, true, root)
	_hero("motel_tv", Vector3(-6.55, 0.0, 4.9), -90.0, 1.0, true, root)
	MANSION_ASSETS.spawn_hospital(root, "vending", Vector3(-6.75, 0.0, 10.0),
		-90.0, 1.0, true, "MaquinaExpenedora")


# ============================================================================
#  Passadís i replà de dalt
# ============================================================================

func build_corridor(root: Node, base_y: float = 0.0) -> void:
	# Taulers d'anuncis de paret a les dues bandes del passadís.
	_hero("motel_notice_board", Vector3(-4.9, base_y + 1.75, CORRIDOR_FACE), 180.0, 1.0, false, root)
	_hero("motel_notice_board", Vector3(13.6, base_y + 1.75, -CORRIDOR_FACE), 0.0, 1.0, false, root)
	# Màquina de gel (peça hero) i carro de neteja de l'hospital.
	_hero("ice_machine", Vector3(14.15, base_y, -2.3), 0.0, 1.0, true, root)
	MANSION_ASSETS.spawn_hospital(root, "cleaning_cart", Vector3(14.0, base_y, 2.2),
		180.0, 1.0, true, "CarroNeteja")


## Replà de la planta alta (sobre la recepció): saleta i llums, sense tapar el
## buit de l'escala ni la porta del balcó.
func build_upper_landing(root: Node) -> void:
	var y := UPPER_FLOOR_Y
	_hero("sofa", Vector3(-12.0, y, 4.6), 180.0, 1.0, true, root)
	_hero("coffee_table", Vector3(-12.0, y, 2.7), 0.0, 1.0, true, root)
	_hero("armchair", Vector3(-9.6, y, 3.2), -90.0, 1.0, true, root)
	_hero("motel_floor_lamp", Vector3(-10.2, y, 5.0), 40.0, 1.0, true, root)
	_hero("motel_tv", Vector3(-6.65, y, 4.9), -90.0, 1.0, true, root)
	_hero("plant", Vector3(-7.2, y, -8.8), 0.0, 1.0, false, root)
	_hero("motel_notice_board", Vector3(-8.0, y + 1.75, -OUTER_FACE), 0.0, 1.0, false, root)
	for sz in [-8.5, 8.5]:
		_add_wall_sconce(Vector3(WEST_FACE, y + 2.0, sz), PI * 0.5, root)
	_hero("ceiling_lamp", Vector3(-12.0, y + UPPER_CEILING, 2.5), 0.0, 1.0, false, root)
	_add_light(Vector3(-12.0, y + 2.75, 2.5), LAMP_COLOR, 2.4, 13.0, root)


# ============================================================================
#  Portes, rètols i llums
# ============================================================================

func build_doors(root: Node) -> void:
	# Porta de sortida al carrer (oest).
	var exit_door = DOOR_SCRIPT.new()
	exit_door.width = 1.8
	exit_door.height = 2.6
	exit_door.position = Vector3(X0 + 0.02, 1.3, 0.0)
	exit_door.rotation.y = PI * 0.5
	exit_door.prompt_text = "Sortir al carrer [E]"
	exit_door.scene_path = SceneTransitionsScript.scene_path("raso")
	exit_door.transition_title = "EL RASO"
	exit_door.arrival_id = &"raso_from_motel"
	root.add_child(exit_door)

	# Portes de les sis habitacions de baix.
	_build_room_doors(ROOMS, root, 0.0)
	# Porta única de la planta alta cap al balcó exterior (accés ràpid per
	# l'escala exterior) i portes de les sis habitacions de dalt.
	var balcony_door = DOOR_SCRIPT.new()
	balcony_door.name = "PortaBalcoPlantaAlta"
	balcony_door.width = 1.2
	balcony_door.height = DOOR_H
	balcony_door.position = Vector3(X0 + 0.02, UPPER_FLOOR_Y + DOOR_H * 0.5,
		UPPER_BALCONY_DOOR_Z)
	balcony_door.rotation.y = PI * 0.5
	balcony_door.prompt_text = "Sortir al balcó [E]"
	balcony_door.scene_path = SceneTransitionsScript.scene_path("raso")
	balcony_door.transition_title = "EL RASO"
	balcony_door.arrival_id = &"raso_from_motel_upper"
	balcony_door.lock = MotelLocks.for_balcony()
	root.add_child(balcony_door)
	_build_room_doors(UPPER_ROOMS, root, UPPER_FLOOR_Y)


func _build_room_doors(rooms: Array, root: Node, base_y: float) -> void:
	for room in rooms:
		var num := int(room["num"])
		var side := int(room["side"])
		var cx := ROOM_CENTERS[(num - 1) % 3]
		var door = DOOR_SCRIPT.new()
		door.name = "PortaHabitacio%d" % num
		door.width = 1.1
		door.height = DOOR_H
		door.position = Vector3(cx, base_y + DOOR_H * 0.5, float(side) * CORRIDOR_Z)
		door.open_angle = -float(side) * PI * 0.5
		door.prompt_text = "Habitació %d [E]" % num
		door.lock = MotelLocks.for_room(num)
		door.lock_inside = float(side)
		root.add_child(door)


func build_signs(root: Node) -> void:
	_add_sign("RECEPCIÓN", Vector3(-11.5, 3.02, -6.68), 0.0, 34, root)
	for room in ROOMS:
		var num := int(room["num"])
		var side := int(room["side"])
		var cx := ROOM_CENTERS[(num - 1) % 3]
		var z := (CORRIDOR_FACE - 0.01) if side > 0 else (-CORRIDOR_FACE + 0.01)
		var yaw := PI if side > 0 else 0.0
		_add_sign("HABITACIÓN %d" % num, Vector3(cx, 2.78, z), yaw, 20, root)
	# "NO MOLESTAR" al costat de la porta de l'habitació 3, cap al passadís.
	_add_sign("NO MOLESTAR", Vector3(10.0, 1.7, CORRIDOR_FACE - 0.01), PI, 15, root)
	# Planta alta: rètol del replà i de les habitacions 7..12.
	_add_sign("PLANTA ALTA", Vector3(CORRIDOR_X0 - 0.22, UPPER_FLOOR_Y + 3.25, 0.0),
		-PI * 0.5, 19, root)
	for room in UPPER_ROOMS:
		var num := int(room["num"])
		var side := int(room["side"])
		var cx := ROOM_CENTERS[(num - 1) % 3]
		var z := (CORRIDOR_FACE - 0.01) if side > 0 else (-CORRIDOR_FACE + 0.01)
		var yaw := PI if side > 0 else 0.0
		_add_sign("HABITACIÓN %d" % num,
			Vector3(cx, UPPER_FLOOR_Y + (UPPER_FLOOR_H - 0.82), z), yaw, 20, root)


func _add_sign(text: String, pos: Vector3, yaw: float, size: int, parent: Node) -> void:
	# Placa d'acer amb text clar.
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	var char_w := float(size) * 0.012 * 0.62
	var w := maxf(1.1, float(text.length()) * char_w + 0.4)
	var h := maxf(0.42, float(size) * 0.012 * 1.35 + 0.18)
	_mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0.025), _mat("metal"),
		Vector3.ZERO, root)
	_mesh_box(Vector3(w - 0.04, 0.05, 0.02), Vector3(0, h * 0.5 - 0.045, 0.062),
		_mat("white"), Vector3.ZERO, root)
	_mesh_box(Vector3(w - 0.04, 0.05, 0.02), Vector3(0, -h * 0.5 + 0.045, 0.062),
		_mat("white"), Vector3.ZERO, root)
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0, 0, 0.078),
			SignLibrary.style_for_motel(text), {"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = 0.012
	label.modulate = Color(0.90, 0.88, 0.80)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0, 0, 0.075)
	root.add_child(label)


func build_lights(root: Node, base_y: float = 0.0, rooms: Array = []) -> void:
	if rooms.is_empty():
		rooms = ROOMS
	var ceiling := CEILING if base_y == 0.0 else UPPER_CEILING
	if base_y == 0.0:
		# Recepció: llums de sostre d'opalina i aplics de paret.
		_hero("ceiling_lamp", Vector3(-11.5, CEILING, 0.0), 0.0, 1.35, false, root)
		_hero("ceiling_lamp", Vector3(-12.0, CEILING, 5.0), 0.0, 1.0, false, root)
		_add_light(Vector3(-11.5, 3.05, 0.0), LAMP_COLOR, 3.0, 15.0, root)
		_add_light(Vector3(-12.0, 3.05, 5.0), LAMP_COLOR, LOBBY_LAMP_ENERGY, 12.0, root)
		for sz in [-8.5, 8.5]:
			_add_wall_sconce(Vector3(WEST_FACE, 2.0, sz), PI * 0.5, root)
		# Neó vermell sobre el taulell de recepció (tub emissor + llum).
		_mesh_box(Vector3(2.6, 0.07, 0.06), Vector3(-11.5, 3.52, -6.62), _mat("neon"),
			Vector3.ZERO, root)
		_add_light(Vector3(-11.5, 3.0, -6.3), MotelBuilder.RED_NEON, 1.1, 6.0, root)
	# Passadís: aplics als panys de paret plena entre portes i rètols.
	for bay in CORRIDOR_SCONCE_BAYS:
		var x := float(bay["x"])
		var side := int(bay["side"])
		var z := CORRIDOR_FACE if side > 0 else -CORRIDOR_FACE
		var yaw := PI if side > 0 else 0.0
		_add_wall_sconce(Vector3(x, base_y + 2.0, z), yaw, root)
	# Llum de sostre de cada habitació (a més de la tauleta i la finestra).
	for room in rooms:
		var num := int(room["num"])
		var cx := (float(room["x0"]) + float(room["x1"])) * 0.5
		var side := int(room["side"])
		var cz := (CORRIDOR_Z + Z1) * 0.5 if side > 0 else (-CORRIDOR_Z + Z0) * 0.5
		_hero("ceiling_lamp", Vector3(cx, base_y + ceiling, cz),
			0.0, 1.0, false, root)
		_add_light(Vector3(cx, base_y + ceiling - 0.85, cz),
			LAMP_COLOR, ROOM_LAMP_ENERGY, 9.0, root, num == 3)
	if base_y == 0.0:
		# Llum vermella intermitent extra a l'habitació d'en Jonatan (el llum
		# de sostre ja és al bucle de les habitacions: no se n'ha de duplicar).
		_add_light(Vector3(11.5, 3.2, 8.5), Color(1.0, 0.42, 0.28), 1.4, 6.0, root, true)


func _add_wall_sconce(pos: Vector3, yaw: float, parent: Node) -> void:
	# Aplic de paret d'opalina (peça hero RB_MotelWallSconce) amb llum real.
	var lamp := _hero("sconce", pos, rad_to_deg(yaw), 1.0, false, parent)
	if lamp != null:
		_add_light(Vector3(0.0, 0.16, 0.36), LAMP_COLOR, SCONCE_ENERGY, SCONCE_RANGE, lamp)
