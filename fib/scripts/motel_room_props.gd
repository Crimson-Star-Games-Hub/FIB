class_name MotelRoomProps
extends RefCounted
## Mobiliari de les habitacions del Motel: els mobles són peces hero de Blender
## (`RB_Motel*`, `RasoAssets`) i algunes del kit de les cases; el catàleg de botí
## (`LootPropCatalog`) converteix els armaris i les tauletes en contenidors.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")

## L'habitació d'en Jonatan: no s'hi pot dormir.
const JONATAN_ROOM := 3
const Z1 := MotelLayout.Z1
const CORRIDOR_Z := MotelLayout.CORRIDOR_Z
## Distància des de la porta de l'habitació fins al centre del matalàs de les
## sales trencades: prou lluny perquè la fulla oberta no hi toqui.
const BROKEN_ROOM_OFFSET := 2.45
## Centre de la finestra des del terra de cada planta.
const WINDOW_Y := 2.2
const WINDOW_Y_UPPER := 1.95
const HALF_T := MotelLayout.WALL_T * 0.5
const TALLY_MARKS := 9

var b: MotelBuilder


func _init(builder: MotelBuilder) -> void:
	b = builder


func _add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node = null, flicker := false) -> OmniLight3D:
	return b.add_light(pos, color, energy, light_range, parent, flicker)


func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, scale_f := 1.0,
		collide := false, parent: Node = null) -> Node3D:
	var target: Node = parent if parent != null else b.scene_root
	return RASO_ASSETS.spawn(target, asset, pos, yaw_deg, scale_f, collide)


# ============================================================================
#  Habitacions
# ============================================================================

func build_room(room: Dictionary, root: Node, base_y: float = 0.0, upper: bool = false) -> void:
	var num := int(room["num"])
	var x0 := float(room["x0"]) + HALF_T
	var x1 := float(room["x1"]) - HALF_T
	var side := float(room["side"])
	var cx := (x0 + x1) * 0.5
	var variant := String(room["variant"])
	# Cares interiors de la paret de la finestra i de la del passadís.
	var z_out := side * (Z1 - HALF_T)
	var z_in := side * (CORRIDOR_Z + HALF_T)
	var bed_z := z_out - side * 1.40
	var bed_yaw := 180.0 if side > 0.0 else 0.0
	var room_root := Node3D.new()
	room_root.name = "Habitacio%d" % num
	root.add_child(room_root)
	var window_y := base_y + (WINDOW_Y_UPPER if upper else WINDOW_Y)
	var window := _build_window(Vector3(cx, window_y, z_out), side, room_root)
	var radiator := _hero("motel_radiator", Vector3(cx - 0.08, base_y, z_out - side * 0.17),
		0.0, 1.0, true, room_root)
	if num == MotelLayout.BUILD_ROOM:
		MotelBuildRoom.build(room, room_root, [window, radiator])
		return

	# Llit de matrimoni amb el cobrellit del color de l'habitació.
	var bed := _hero("bed", Vector3(cx - 0.45, base_y, bed_z), bed_yaw, 1.0, true, room_root)
	CasaRasoFinishes.apply(bed, {"MAT_FnSpread": b.mat("bed_%d" % num)})
	# A les sales trencades no s'hi pot dormir, ni a la d'en Jonatan.
	if variant != "broken" and num != JONATAN_ROOM:
		var rest := RestBed.new()
		rest.name = "Llit%d" % num
		rest.position = Vector3(cx - 0.45, base_y, bed_z)
		room_root.add_child(rest)
	# Tauleta de nit amb el llum de ceràmica incorporat.
	var stand := _hero("nightstand", Vector3(cx + 1.05, base_y, z_out - side * 0.62),
		bed_yaw, 1.0, true, room_root)
	if stand != null:
		_add_light(Vector3(-0.13, 1.15, 0.10), Color(1.0, 0.72, 0.42), 2.0, 7.0, stand, num == 3)
	if variant in ["desk", "wardrobe"]:
		MANSION_ASSETS.spawn_casa(room_root, "rug", Vector3(cx - 0.2, base_y, (z_in + z_out) * 0.5 - side * 0.4), 90.0)

	# Quadre a la paret lateral (alterna el costat segons l'habitació) i, a
	# l'altre costat, el racó de lectura.
	var wall := -1.0 if num % 2 == 1 else 1.0
	var wall_x := x0 if wall < 0.0 else x1
	_hero("painting" if num % 3 != 0 else "motel_painting_b",
		Vector3(wall_x, base_y + 1.95, (z_in + z_out) * 0.5), -wall * 90.0, 1.0, false, room_root)
	if variant != "messy":
		_hero("armchair", Vector3(cx + 2.45, base_y, z_out - side * 2.35),
			-90.0 + side * 25.0, 1.0, true, room_root)
		_hero("motel_floor_lamp", Vector3(cx + 2.95, base_y, z_out - side * 0.75),
			0.0, 1.0, true, room_root)

	match variant:
		"desk":
			_hero("desk", Vector3(wall_x - wall * 0.60, base_y, (z_in + z_out) * 0.5), -wall * 90.0,
				1.0, true, room_root)
			_hero("motel_tv", Vector3(x1 - 0.45, base_y, z_in + side * 2.6), -90.0, 1.0, true, room_root)
			_luggage_rack(x0, z_in, side, base_y, room_root)
		"wardrobe":
			# El catàleg de props saquejables hi adjunta el LootContainer invisible.
			_hero("motel_wardrobe", Vector3(cx + 2.2, base_y, z_in + side * 0.38),
				0.0 if side > 0.0 else 180.0, 1.0, true, room_root)
			_luggage_rack(x0, z_in, side, base_y, room_root)
		"broken":
			_hero("motel_mattress", Vector3(cx, base_y, z_in + side * BROKEN_ROOM_OFFSET),
				0.0 if side > 0.0 else 180.0, 1.0, false, room_root)
			MANSION_ASSETS.spawn_casa(room_root, "chair_broken",
				Vector3(x0 + 0.8, base_y, z_in + side * 0.9), 35.0)
		"messy":
			_build_messy_room(Vector3(cx, base_y, z_in + side * 1.8), room_root)
			_luggage_rack(x0, z_in, side, base_y, room_root)
			_hero("motel_tv", Vector3(x0 + 0.45, base_y, z_in + side * 3.0), 90.0, 1.0, true, room_root)


func _luggage_rack(x0: float, z_in: float, side: float, base_y: float, parent: Node) -> void:
	_hero("motel_luggage_rack", Vector3(x0 + 0.60, base_y, z_in + side * 0.55),
		0.0 if side > 0.0 else 180.0, 1.0, false, parent)


func _build_window(pos: Vector3, side: float, parent: Node) -> Node3D:
	# L'origen de RB_MotelWindow és la cara de la paret i les cortines miren cap
	# a +Z local: es gira segons el costat de l'habitació.
	var window := _hero("window", pos, 180.0 if side > 0.0 else 0.0, 1.0, false, parent)
	MotelFinishes.embed(window)
	CasaRasoFinishes.apply(window, {"MAT_InnerWindow": b.mat("window")})
	_add_light(pos + Vector3(0.0, 0.1, -side * 0.6), MotelBuilder.window_color(),
		MotelBuilder.window_energy(0.8), 6.0, parent)
	return window


## L'habitació d'en Jonatan: taula amb ampolles i cartes, cadira trencada i
## vidres per terra.
func _build_messy_room(pos: Vector3, parent: Node) -> void:
	_hero("motel_mess_table", pos + Vector3(1.35, 0.0, 0.5), 8.0, 1.0, true, parent)
	MANSION_ASSETS.spawn_casa(parent, "chair_broken", pos + Vector3(-1.1, 0.0, -0.3), 70.0)
	for item in [["bottle_broken", 0.25, -0.5, 20.0], ["bottle", 2.35, 1.2, 0.0],
			["bottle", 2.5, 0.95, 40.0], ["cardboard_box", 2.6, -0.4, 14.0]]:
		MANSION_ASSETS.spawn_casa(parent, item[0], pos + Vector3(item[1], 0.0, item[2]), item[3])


## Detalls narratius de l'habitació 3, a part del mobiliari genèric.
func build_jonatan_room_extra(root: Node) -> void:
	var room_root := Node3D.new()
	room_root.name = "HabitacioJonatanDetalls"
	root.add_child(room_root)
	MANSION_ASSETS.spawn_casa(room_root, "mirror", Vector3(8.15, 1.55, 10.4), 90.0)
	# Ratlles de guix: els dies que fa que l'espera dura.
	for i in range(TALLY_MARKS):
		b.mesh_box(Vector3(0.004, 0.20 + 0.02 * float(i % 3), 0.014),
			Vector3(8.152, 1.45, 7.0 + 0.055 * float(i)), b.mat("white"),
			Vector3(0.10 * float(i % 4) - 0.12, 0.0, 0.0), room_root)
