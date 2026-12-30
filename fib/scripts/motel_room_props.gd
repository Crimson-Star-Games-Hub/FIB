class_name MotelRoomProps
extends RefCounted
## Mobiliari de les sis habitacions del Motel: llits, tauletes amb llum,
## finestres, quadres i escriptoris són peces hero de Blender del kit
## `assets/models/raso_brutalist/` (`RasoAssets`); els armaris de botí
## (`LootContainer`), les sales trencades/desordenades i els detalls narratius
## de l'habitació d'en Jonatan es mantenen com a peces funcionals/pròpies.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")

const JONATAN_ROOM := 3
const FLOOR_H := MotelLayout.FLOOR_H
const Z0 := MotelLayout.Z0
const Z1 := MotelLayout.Z1
const CORRIDOR_Z := MotelLayout.CORRIDOR_Z
## Distància des de la porta de l'habitació fins al centre del matalàs de les
## sales trencades: prou lluny perquè la fulla oberta no hi toqui.
const BROKEN_ROOM_OFFSET := 2.45

var b: MotelBuilder


func _init(builder: MotelBuilder) -> void:
	b = builder


func _mat(name: String) -> Material:
	return b.mat(name)


func _mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	return b.mesh_box(size, pos, mat, rot, parent)


func _mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material,
		rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	return b.mesh_cylinder(radius, height, pos, mat, rot, parent)


func _solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO,
		parent: Node = null) -> StaticBody3D:
	return b.solid_box(size, pos, mat, rot, parent)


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
	var x0 := float(room["x0"])
	var x1 := float(room["x1"])
	var side := int(room["side"])
	var cx := (x0 + x1) * 0.5
	var z_out := Z1 if side > 0 else Z0
	var z_in := CORRIDOR_Z if side > 0 else -CORRIDOR_Z
	var bed_z := z_out - float(side) * 1.55
	var bed_yaw := PI if side > 0 else 0.0
	var room_root := Node3D.new()
	room_root.name = "Habitacio%d" % num
	root.add_child(room_root)

	# Llit doble d'acer i roba (hero) amb la manta del color de l'habitació.
	_hero("bed", Vector3(cx - 0.45, base_y, bed_z), rad_to_deg(bed_yaw), 1.0, true,
		room_root)
	# A les sales trencades no s'hi pot dormir, ni a la d'en Jonatan.
	if String(room["variant"]) != "broken" and num != JONATAN_ROOM:
		var bed := RestBed.new()
		bed.name = "Llit%d" % num
		bed.position = Vector3(cx - 0.45, base_y, bed_z)
		room_root.add_child(bed)
	# Tauleta de nit amb llum de taula incorporada (hero).
	var stand := _hero("nightstand", Vector3(cx + 1.15, base_y, bed_z),
		rad_to_deg(bed_yaw), 1.0, true, room_root)
	if stand != null:
		_add_light(Vector3(0.0, 1.25, 0.0), Color(1.0, 0.68, 0.36), 2.2, 8.0,
			stand, num == 3)
	# Finestra de cinta amb marc de formigó i cortines (hero). A la planta alta
	# queda a l'alçada de les finestres de la façana (5,9 m des del terra).
	var window_y := base_y + (1.95 if upper else 2.2)
	_build_window(Vector3(cx, window_y, z_out - float(side) * 0.18), side, room_root)
	# Radiador de ferro colat sota la finestra.
	_hero("motel_radiator", Vector3(cx - 0.08, base_y, z_out - float(side) * 0.32),
		0.0, 1.0, true, room_root)
	_build_room_rug(Vector3(cx, base_y + 0.02, z_in + float(side) * 2.4), room_root)

	# Quadre abstracte a la paret lateral (alterna el costat segons l'habitació).
	var painting_x := (x1 - 0.2) if num % 2 == 0 else (x0 + 0.2)
	var painting_yaw := -PI * 0.5 if num % 2 == 0 else PI * 0.5
	_build_painting(Vector3(painting_x, base_y + 2.25, (z_in + z_out) * 0.5),
		painting_yaw, room_root)

	# Variants de mobiliari.
	match String(room["variant"]):
		"desk":
			_build_desk(Vector3(cx + 1.5, base_y, z_in + float(side) * 1.4), room_root)
			_hero("motel_luggage_rack", Vector3(x0 + 0.85, base_y, z_in + float(side) * 0.85),
				0.0, 1.0, false, room_root)
			_hero("motel_tv", Vector3(x1 - 0.55, base_y, z_in + float(side) * 2.5),
				-90.0, 1.0, true, room_root)
		"wardrobe":
			_build_wardrobe(Vector3(cx + 2.2, base_y, z_in + float(side) * 0.65), side, room_root)
			_hero("motel_luggage_rack", Vector3(x0 + 0.85, base_y, z_in + float(side) * 0.85),
				0.0, 1.0, false, room_root)
		"broken":
			_build_broken_room(Vector3(cx, base_y, z_in + float(side) * BROKEN_ROOM_OFFSET), room_root)
		"messy":
			_build_messy_room(Vector3(cx, base_y, z_in + float(side) * 1.8), room_root)
			_hero("motel_luggage_rack", Vector3(x0 + 0.85, base_y, z_in + float(side) * 0.85),
				0.0, 1.0, false, room_root)
			_hero("motel_tv", Vector3(x0 + 0.75, base_y, z_in + float(side) * 3.2),
				90.0, 1.0, true, room_root)


func _build_window(pos: Vector3, side: int, parent: Node) -> void:
	# La peça hero RB_MotelWindow porta marc de formigó, perfils d'acer, vidre
	# fosc i cortines a la cara +Z local: es gira segons el costat de l'habitació
	# perquè les cortines mirin cap endins.
	var room_yaw := 180.0 if side > 0 else 0.0
	_hero("window", pos, room_yaw, 1.0, false, parent)
	_add_light(pos + Vector3(0.0, 0.2, float(side) * 0.55), MotelBuilder.MOON,
		0.65, 5.5, parent)


func _build_room_rug(pos: Vector3, parent: Node) -> void:
	_mesh_box(Vector3(2.4, 0.02, 1.6), pos, _mat("carpet_dark"), Vector3.ZERO, parent)
	for sx in [-1.15, 1.15]:
		_mesh_box(Vector3(0.06, 0.025, 1.55), Vector3(pos.x + sx, pos.y + 0.005, pos.z),
			_mat("trim"), Vector3.ZERO, parent)


func _build_painting(pos: Vector3, yaw: float, parent: Node) -> void:
	_hero("painting", pos, rad_to_deg(yaw), 1.0, false, parent)


func _build_desk(pos: Vector3, parent: Node) -> void:
	# Escriptori d'acer i fusta amb cadira encaixada (peça hero RB_MotelDesk).
	_hero("desk", pos, 0.0, 1.0, true, parent)


func _build_wardrobe(pos: Vector3, side: int, parent: Node) -> void:
	# Armari de motel fet a Blender (RB_MotelWardrobe); el catàleg de props
	# saquejables hi adjunta el LootContainer invisible amb el seu botí.
	_hero("motel_wardrobe", pos, 0.0 if side > 0 else 180.0, 1.0, true, parent)


func _build_broken_room(pos: Vector3, parent: Node) -> void:
	# Matalàs al terra, diaris i una cadira trencada.
	var by := pos.y
	_mesh_box(Vector3(1.5, 0.18, 2.0), Vector3(pos.x, by + 0.09, pos.z), _mat("mattress"),
		Vector3(0, 0.35, 0), parent)
	for i in range(6):
		_mesh_box(Vector3(0.28, 0.01, 0.38), Vector3(pos.x - 1.2 + float(i) * 0.5, by + 0.02,
			pos.z + 1.2 + float(i % 2) * 0.3), _mat("white"), Vector3(0, float(i), 0), parent)
	_mesh_box(Vector3(0.5, 0.06, 0.5), Vector3(pos.x + 1.4, by + 0.1, pos.z - 0.4),
		_mat("wood_dark"), Vector3(0.5, 0.4, 0.6), parent)


func _build_messy_room(pos: Vector3, parent: Node) -> void:
	# L'habitació d'en Jonatan: ampolles, papers, taula i cadira bolcada.
	var by := pos.y
	for i in range(9):
		var a := float(i) * 1.13
		_mesh_cylinder(0.035, 0.28, Vector3(pos.x + cos(a) * 1.5, by + 0.14,
			pos.z + sin(a) * 1.1), _mat("glass_dirty"), Vector3(0, a, 1.2), parent)
	_mesh_box(Vector3(0.7, 0.05, 0.5), Vector3(pos.x - 1.0, by + 0.03, pos.z + 0.8),
		_mat("white"), Vector3(0, 0.7, 0), parent)
	_solid_box(Vector3(1.0, 0.08, 0.8), Vector3(pos.x + 1.1, by + 0.62, pos.z + 0.4),
		_mat("wood_dark"), Vector3.ZERO, parent)
	for sx in [-0.4, 0.4]:
		_mesh_box(Vector3(0.06, 0.6, 0.06), Vector3(pos.x + 1.1 + sx, by + 0.3, pos.z + 0.4),
			_mat("wood_dark"), Vector3.ZERO, parent)
	_mesh_box(Vector3(0.5, 0.06, 0.5), Vector3(pos.x - 0.9, by + 0.1, pos.z - 0.2),
		_mat("wood"), Vector3(0.7, 0.5, 0.8), parent)
	_mesh_box(Vector3(0.9, 0.015, 0.6), Vector3(pos.x + 0.9, by + 0.02, pos.z - 0.6),
		_mat("stain"), Vector3(0, 0.4, 0), parent)


func build_jonatan_room_extra(root: Node) -> void:
	# Detalls narratius de l'habitació 3, a part del mobiliari genèric.
	var room_root := Node3D.new()
	room_root.name = "HabitacioJonatanDetalls"
	root.add_child(room_root)
	_mesh_box(Vector3(0.06, 1.2, 0.9), Vector3(8.22, 2.3, 8.5), _mat("glass_dirty"),
		Vector3.ZERO, room_root)
	for i in range(4):
		_mesh_box(Vector3(0.01, 0.35, 0.03), Vector3(8.16, 1.9 + float(i) * 0.25, 8.2 + float(i) * 0.18),
			_mat("white"), Vector3(0, 0.3, 0.2 * float(i)), room_root)
	_mesh_cylinder(0.03, 1.6, Vector3(11.0, 0.06, 7.3), _mat("wood"),
		Vector3(PI * 0.5, 0.4, 0), room_root)
	_mesh_box(Vector3(0.8, 0.03, 0.6), Vector3(12.2, 0.03, 7.0), _mat("velvet"),
		Vector3(0, 0.6, 0), room_root)
