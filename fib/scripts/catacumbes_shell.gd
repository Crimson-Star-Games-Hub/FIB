class_name CatacumbesShell
extends "res://scripts/world_builder.gd"
## Arquitectura Brutalista/Racionalista de les Catacumbes de l'Església de
## El Raso: formigó vist amb juntes d'encofrat i forats de tirant, pilastres,
## sostres de cassetons amb bigues, conductes i canonades exposades, sòcol humit
## i graella de nínxols. Substitueix la pedra i la volta de canó antigues.

const PBR := preload("res://scripts/pbr_material_library.gd")

const X_HALF := 13.0
const Z0 := -21.0
const Z1 := 29.0
const GALLERY_HALF := 3.0
const GALLERY_Z0 := -8.0
const GALLERY_Z1 := 20.0
const ENTRY_Z1 := 28.0
const WALL_T := 0.5
const GALLERY_H := 4.6
const CHAMBER_H := 3.6
const ENTRY_H := 4.2
const ENTRY_Z_WALL := ENTRY_Z1 + 0.3
const ENTRY_WALL_FRONT := ENTRY_Z_WALL - WALL_T * 0.5
## Alçada de l'aterrissament de l'escala (i del llindar de la porta).
const ENTRY_TOP_H := 0.64
const ENTRY_RISER := 0.16
const ENTRY_TREAD_DEPTH := 0.62
const ENTRY_LANDING_DEPTH := 0.75
const ENTRY_DOOR_H := 2.8
const ENTRY_STAIR_HALF_W := 1.4
const MARTYRS_H := 5.0
const MARTYRS_Z0 := -20.0
const MARTYRS_Z1 := -8.0

var rng := RandomNumberGenerator.new()
var _floor_patch_rects: Array = []
var _wall_seq := 0

var _concrete_mat: StandardMaterial3D
var _concrete_light_mat: StandardMaterial3D
var _concrete_dark_mat: StandardMaterial3D
var _wet_mat: StandardMaterial3D
var _stone_mat: StandardMaterial3D
var _bronze_mat: StandardMaterial3D
var _iron_mat: StandardMaterial3D
var _steel_dark_mat: StandardMaterial3D
var _rust_mat: StandardMaterial3D
var _oak_mat: StandardMaterial3D
var _dark_mat: StandardMaterial3D
var _glass_mat: StandardMaterial3D
var _moss_mat: StandardMaterial3D
var _puddle_mat: StandardMaterial3D
var _warm_light_mat: StandardMaterial3D
var _cold_light_mat: StandardMaterial3D
var _lime_mat: StandardMaterial3D
var _mould_mat: StandardMaterial3D
var _rust_wash_mat: StandardMaterial3D
var _wax_mat: StandardMaterial3D


func _init(root: Node3D = null) -> void:
	super._init(root)
	rng.seed = 20261221
	_create_materials()


func _create_materials() -> void:
	_concrete_mat = PBR.make(&"concrete")
	_concrete_mat.albedo_color = Color(0.50, 0.49, 0.45)
	_concrete_light_mat = PBR.make(&"concrete")
	_concrete_light_mat.albedo_color = Color(0.64, 0.62, 0.56)
	_concrete_dark_mat = PBR.make(&"concrete_dark")
	_concrete_dark_mat.albedo_color = Color(0.24, 0.25, 0.24)
	_wet_mat = PBR.make(&"concrete_dark")
	_wet_mat.albedo_color = Color(0.17, 0.20, 0.18)
	_wet_mat.roughness = 0.56
	_wet_mat.clearcoat_enabled = true
	_wet_mat.clearcoat = 0.28
	_wet_mat.clearcoat_roughness = 0.2
	_stone_mat = PBR.make(&"stone")
	_stone_mat.albedo_color = Color(0.58, 0.55, 0.48)
	_oak_mat = PBR.make(&"church_oak")
	_rust_mat = PBR.make(&"rust")
	_bronze_mat = MaterialFactory.make_metal(Color(0.34, 0.25, 0.10), 0.42, 71)
	_iron_mat = MaterialFactory.make_metal(Color(0.06, 0.065, 0.07), 0.66, 72)
	_steel_dark_mat = MaterialFactory.make_metal(Color(0.10, 0.11, 0.12), 0.52, 79)
	_dark_mat = MaterialFactory.make_material(Color(0.02, 0.022, 0.022), 0.86, 0.0, 0.3, 1.0, 73)
	_glass_mat = MaterialFactory.make_glass(Color(0.20, 0.28, 0.27, 0.45), 74)
	_moss_mat = MaterialFactory.make_material(Color(0.10, 0.16, 0.08), 0.95, 0.0, 0.8, 2.8, 75)
	_puddle_mat = MaterialFactory.make_material(Color(0.035, 0.05, 0.045), 0.08, 0.0, 0.2, 1.0, 76)
	_puddle_mat.clearcoat_enabled = true
	_puddle_mat.clearcoat = 0.8
	_warm_light_mat = emissive(Color(1.0, 0.68, 0.32), 2.2, 77)
	_cold_light_mat = emissive(Color(0.66, 0.78, 0.80), 1.8, 78)
	# Materials de desgast humit de les catacumbes
	_lime_mat = MaterialFactory.make_material(Color(0.58, 0.56, 0.48), 0.95, 0.0, 0.85, 2.8, 80)
	_mould_mat = MaterialFactory.make_material(Color(0.065, 0.105, 0.055), 0.96, 0.0, 1.0, 3.0, 81)
	_rust_wash_mat = MaterialFactory.make_material(Color(0.30, 0.14, 0.065), 0.92, 0.0, 0.9, 2.6, 82)
	_wax_mat = MaterialFactory.make_material(Color(0.78, 0.72, 0.56), 0.72, 0.0, 0.4, 1.8, 83)
	mats["oak"] = _oak_mat
	mats["iron"] = _iron_mat
	mats["concrete_dark"] = _concrete_dark_mat


func build_all() -> void:
	build_floor()
	build_walls()
	build_ceilings()
	build_entry()
	build_wall_details()


# ============================================================================
#  Terra de formigó amb juntes, desguàs, tolls i molsa
# ============================================================================

func build_floor() -> void:
	var root := _node("Terra")
	var floor_body := solid_box(Vector3(X_HALF * 2.0 + 1.0, 0.4, Z1 - Z0 + 1.0),
		Vector3(0.0, -0.2, (Z0 + Z1) * 0.5), _concrete_dark_mat, Vector3.ZERO, root)
	floor_body.name = "Llosa"
	# Juntes de dilatació cada 2 m, a alçades lleugerament diferents perquè els
	# creuaments no comparteixin cares.
	for zi in range(-10, 14):
		var z := float(zi) * 2.0 + 1.0
		if z < Z0 + 0.5 or z > Z1 - 0.5:
			continue
		mesh_box(Vector3(X_HALF * 2.0 - 0.6, 0.010, 0.035),
			Vector3(0.0, 0.009, z), _wet_mat, Vector3.ZERO, root)
	for xi in range(-6, 7):
		var x := float(xi) * 2.0
		mesh_box(Vector3(0.035, 0.009, Z1 - Z0 - 1.0),
			Vector3(x, 0.0125, (Z0 + Z1) * 0.5), _wet_mat, Vector3.ZERO, root)
	# Esquerdes i pegats de formigó més clar/fosc, sense que es trepitgin.
	for i in range(18):
		var p := Vector3(rng.randf_range(-11.5, 11.5), 0.007, rng.randf_range(-19.0, 26.0))
		var size := Vector3(rng.randf_range(0.8, 2.6), 0.012, rng.randf_range(0.6, 1.9))
		var yaw := rng.randf_range(0.0, TAU)
		var ca := absf(cos(yaw))
		var sa := absf(sin(yaw))
		var hu := ca * size.x * 0.5 + sa * size.z * 0.5
		var hv := sa * size.x * 0.5 + ca * size.z * 0.5
		var clash := false
		for q in _floor_patch_rects:
			if absf(p.x - float(q[0])) < hu + float(q[2]) and absf(p.z - float(q[1])) < hv + float(q[3]):
				clash = true
				break
		if clash:
			continue
		_floor_patch_rects.append([p.x, p.z, hu, hv])
		var m: StandardMaterial3D = _concrete_mat if i % 2 == 0 else _wet_mat
		mesh_box(size, p, m, Vector3(0.0, yaw, 0.0), root)
	# Canal de desguàs de la galeria amb reixa de ferro al costat est.
	var drain_z0 := -7.0
	for i in range(24):
		var lz := drain_z0 + float(i) * 1.1
		mesh_box(Vector3(0.34, 0.012, 0.96), Vector3(2.38, 0.009, lz), _iron_mat, Vector3.ZERO, root)
		for k in range(4):
			mesh_box(Vector3(0.24, 0.01, 0.035), Vector3(2.38, 0.022, lz - 0.30 + float(k) * 0.20),
				_dark_mat, Vector3.ZERO, root)
	# Bassals humits i molsa als racons i vores.
	for spec in [
		[Vector3(-2.0, 0.0, 8.0), Vector3(1.8, 0.02, 1.2)],
		[Vector3(2.2, 0.0, 15.0), Vector3(1.5, 0.02, 1.0)],
		[Vector3(-6.0, 0.0, 6.5), Vector3(2.0, 0.02, 1.2)],
		[Vector3(6.5, 0.0, 7.0), Vector3(1.8, 0.02, 1.1)],
		[Vector3(0.0, 0.0, -14.0), Vector3(2.2, 0.02, 1.4)],
		[Vector3(0.0, 0.0, 24.0), Vector3(2.4, 0.02, 1.6)],
	]:
		mesh_box(spec[1], spec[0] + Vector3(0, 0.01, 0), _puddle_mat, Vector3.ZERO, root)
	for spec in [
		[Vector3(-2.55, 0.0, 11.0), Vector3(0.7, 0.016, 1.8)],
		[Vector3(2.55, 0.0, -4.0), Vector3(0.6, 0.016, 2.0)],
		[Vector3(-12.4, 0.0, 8.0), Vector3(0.9, 0.016, 2.6)],
		[Vector3(12.3, 0.0, 10.5), Vector3(0.9, 0.016, 2.2)],
	]:
		mesh_box(spec[1], spec[0] + Vector3(0, 0.012, 0), _moss_mat,
			Vector3(0.0, rng.randf_range(0.0, TAU), 0.0), root)


# ============================================================================
#  Murs de formigó vist
# ============================================================================

## Paret amb cares superior i inferior desfasades unes micres respecte les del
## costat, perquè les trobades de cantonada no quedin coplanars.
func wall_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> StaticBody3D:
	var base_y := pos.y
	var bottom := base_y + (-0.06 if base_y <= 0.001 else -0.002) \
		+ float(_wall_seq % 37) * 0.002
	var top := base_y + size.y + float(_wall_seq % 43) * 0.0015
	_wall_seq += 1
	return solid_box(Vector3(size.x, top - bottom, size.z),
		Vector3(pos.x, (top + bottom) * 0.5, pos.z), mat, Vector3.ZERO, parent)


func build_walls() -> void:
	var root := _node("Murs")
	# Galeria central: dos trams a cada costat deixant l'obertura z 4..8 cap a
	# les cambres laterals.
	for sx in [-GALLERY_HALF - WALL_T * 0.5, GALLERY_HALF + WALL_T * 0.5]:
		wall_box(root, Vector3(WALL_T, GALLERY_H, 12.0), Vector3(sx, 0, -2.0), _concrete_mat)
		wall_box(root, Vector3(WALL_T, GALLERY_H, 12.0), Vector3(sx, 0, 14.0), _concrete_mat)
		# Llinda sobre l'obertura cap a les cambres (de l'alçada de la cambra
		# fins al sostre de la galeria, no a terra).
		wall_box(root, Vector3(WALL_T, GALLERY_H - CHAMBER_H, 4.0),
			Vector3(sx, CHAMBER_H, 6.0), _concrete_mat)
	# Murs de l'escala d'entrada.
	for sx in [-GALLERY_HALF - WALL_T * 0.5, GALLERY_HALF + WALL_T * 0.5]:
		wall_box(root, Vector3(WALL_T, ENTRY_H, 8.0), Vector3(sx, 0, 24.0), _concrete_mat)
	# Paret sud amb la porta de tornada a l'església.
	_wall_with_door(root, ENTRY_Z_WALL, 0.0, 2.2, ENTRY_DOOR_H, ENTRY_H, ENTRY_TOP_H)
	# Paret nord de la galeria amb l'obertura central cap als màrtirs.
	wall_box(root, Vector3(5.5, MARTYRS_H, WALL_T),
		Vector3(-5.75, 0, MARTYRS_Z1 - WALL_T * 0.5 + 0.25), _concrete_mat)
	wall_box(root, Vector3(5.5, MARTYRS_H, WALL_T),
		Vector3(5.75, 0, MARTYRS_Z1 - WALL_T * 0.5 + 0.25), _concrete_mat)
	# Llinda de l'obertura cap als màrtirs: penja de dalt (3,4 a 5,0 m).
	wall_box(root, Vector3(6.0, MARTYRS_H - 3.4, WALL_T),
		Vector3(0.0, 3.4, MARTYRS_Z1 + 0.0), _concrete_dark_mat)
	# Cambres laterals (cripta i osari): parets nord/sud, fons i sostre.
	for side in [-1.0, 1.0]:
		var cx: float = side * 8.25
		wall_box(root, Vector3(9.5, CHAMBER_H, WALL_T), Vector3(cx, 0, 1.75), _concrete_mat)
		wall_box(root, Vector3(9.5, CHAMBER_H, WALL_T), Vector3(cx, 0, 12.25), _concrete_mat)
		wall_box(root, Vector3(WALL_T, CHAMBER_H, 10.5),
			Vector3(side * (X_HALF + WALL_T * 0.5), 0, 7.0), _concrete_mat)
		# Llinda de formigó sobre l'obertura des de la galeria (x=±3.25, z 4..8).
		# Ja queda dins del tram de mur de la galeria.
	# Cambra dels màrtirs: parets laterals, fons i façana amb obertura.
	for sx in [-(8.0 + WALL_T * 0.5), 8.0 + WALL_T * 0.5]:
		wall_box(root, Vector3(WALL_T, MARTYRS_H, 12.5), Vector3(sx, 0, -14.0), _concrete_mat)
	wall_box(root, Vector3(17.0, MARTYRS_H, WALL_T), Vector3(0.0, 0, MARTYRS_Z0 - 0.25), _concrete_mat)
	# Sòcol de formigó humit a la galeria, aturat als brancals de les
	# obertures (Z 4..8) perquè no tanqui el pas a la cripta ni a l'osari.
	for sx in [-GALLERY_HALF + 0.04, GALLERY_HALF - 0.04]:
		for seg in [Vector2(-8.0, 4.0), Vector2(8.0, 20.0)]:
			var seg_len: float = float(seg.y) - float(seg.x)
			mesh_box(Vector3(0.08, 0.95, seg_len),
				Vector3(sx, 0.477, (float(seg.x) + float(seg.y)) * 0.5), _wet_mat,
				Vector3.ZERO, root)


func _wall_with_door(parent: Node3D, z: float, door_x: float, door_w: float,
		door_h: float, wall_h: float, door_bottom := 0.0) -> void:
	var left_w := door_x - door_w * 0.5 + 3.5
	var right_x := door_x + door_w * 0.5
	var right_w := 3.5 - right_x
	wall_box(parent, Vector3(left_w, wall_h, WALL_T),
		Vector3(-3.5 + left_w * 0.5, 0, z), _concrete_mat)
	wall_box(parent, Vector3(right_w, wall_h, WALL_T),
		Vector3(right_x + right_w * 0.5, 0, z), _concrete_mat)
	if door_bottom > 0.0:
		wall_box(parent, Vector3(door_w, door_bottom, WALL_T),
			Vector3(door_x, 0, z), _concrete_mat)
	var lintel_h := wall_h - door_bottom - door_h
	if lintel_h > 0.0:
		wall_box(parent, Vector3(door_w, lintel_h, WALL_T),
			Vector3(door_x, door_bottom + door_h, z), _concrete_dark_mat)


# ============================================================================
#  Sostres de cassetons amb bigues, conductes i canonades
# ============================================================================

func build_ceilings() -> void:
	var root := _node("Sostres")
	# Galeria: llosa a 4,6 m amb bigues en cassetó.
	solid_box(Vector3(7.6, 0.40, 28.4), Vector3(0.0, GALLERY_H + 0.20, 6.0),
		_concrete_mat, Vector3.ZERO, root)
	for z in [-6.0, -2.0, 2.0, 6.0, 10.0, 14.0, 18.0]:
		mesh_box(Vector3(6.8, 0.28, 0.34), Vector3(0.0, GALLERY_H - 0.11, z),
			_concrete_light_mat, Vector3.ZERO, root)
	for sx in [-1.35, 1.35]:
		mesh_box(Vector3(0.30, 0.24, 28.0), Vector3(sx, GALLERY_H - 0.06, 6.0),
			_concrete_dark_mat, Vector3.ZERO, root)
	# Entrada: llosa a 4,2 m i biga de pas.
	solid_box(Vector3(7.6, 0.40, 8.8), Vector3(0.0, ENTRY_H + 0.20, 24.1),
		_concrete_mat, Vector3.ZERO, root)
	mesh_box(Vector3(7.4, 0.60, 0.40), Vector3(0.0, ENTRY_H + 0.18, 20.1),
		_concrete_dark_mat, Vector3.ZERO, root)
	for z in [21.6, 23.4, 25.2, 27.0]:
		mesh_box(Vector3(6.6, 0.26, 0.30), Vector3(0.0, ENTRY_H - 0.13, z),
			_concrete_light_mat, Vector3.ZERO, root)
	# Cambres laterals: llosa a 3,6 m amb bigues.
	for side in [-1.0, 1.0]:
		solid_box(Vector3(10.8, 0.40, 11.2), Vector3(side * 8.2, CHAMBER_H + 0.20, 7.0),
			_concrete_mat, Vector3.ZERO, root)
		for z in [3.6, 7.0, 10.4]:
			mesh_box(Vector3(10.2, 0.24, 0.30), Vector3(side * 8.1, CHAMBER_H - 0.09, z),
				_concrete_light_mat, Vector3.ZERO, root)
		for z in [5.0, 8.8]:
			mesh_box(Vector3(10.0, 0.18, 0.24), Vector3(side * 8.1, CHAMBER_H - 0.03, z),
				_concrete_dark_mat, Vector3.ZERO, root)
	# Cambra dels màrtirs: llosa a 5,0 m amb bigues en cassetó.
	solid_box(Vector3(17.4, 0.40, 13.0), Vector3(0.0, MARTYRS_H + 0.20, -14.0),
		_concrete_mat, Vector3.ZERO, root)
	for z in [-18.5, -15.5, -12.5, -9.5]:
		mesh_box(Vector3(16.6, 0.30, 0.36), Vector3(0.0, MARTYRS_H - 0.12, z),
			_concrete_light_mat, Vector3.ZERO, root)
	for sx in [-4.0, 0.0, 4.0]:
		mesh_box(Vector3(0.32, 0.24, 12.5), Vector3(sx, MARTYRS_H - 0.06, -14.0),
			_concrete_dark_mat, Vector3.ZERO, root)
	# Conductes galvanitzats, safates i canonades penjades a la galeria i als màrtirs.
	mesh_box(Vector3(0.42, 0.30, 23.0), Vector3(-2.1, GALLERY_H - 0.48, 6.5),
		_steel_dark_mat, Vector3.ZERO, root)
	for z in range(-6, 19, 4):
		mesh_box(Vector3(0.46, 0.36, 0.07), Vector3(-2.1, GALLERY_H - 0.48, float(z)),
			_iron_mat, Vector3.ZERO, root)
		mesh_box(Vector3(0.06, 0.26, 0.06), Vector3(-2.1, GALLERY_H - 0.16, float(z)),
			_iron_mat, Vector3.ZERO, root)
	mesh_cylinder(0.075, 23.0, Vector3(2.05, GALLERY_H - 0.36, 6.5), _rust_mat,
		Vector3(PI * 0.5, 0.0, 0.0), root)
	mesh_cylinder(0.05, 23.0, Vector3(2.22, GALLERY_H - 0.34, 6.5), _iron_mat,
		Vector3(PI * 0.5, 0.0, 0.0), root)
	for z in range(-6, 19, 4):
		mesh_box(Vector3(0.44, 0.05, 0.08), Vector3(2.14, GALLERY_H - 0.22, float(z)),
			_iron_mat, Vector3.ZERO, root)
	mesh_box(Vector3(1.2, 0.34, 10.8), Vector3(5.2, MARTYRS_H - 0.52, -14.0),
		_steel_dark_mat, Vector3.ZERO, root)
	for z in [-18.0, -14.0, -10.0]:
		mesh_box(Vector3(1.26, 0.40, 0.07), Vector3(5.2, MARTYRS_H - 0.52, z),
			_iron_mat, Vector3.ZERO, root)
	mesh_cylinder(0.08, 11.5, Vector3(-5.6, MARTYRS_H - 0.36, -14.0), _rust_mat,
		Vector3(PI * 0.5, 0.0, 0.0), root)
	# Reixes de ventilació i llums lineals encastats a la galeria.
	for pos in [Vector3(0.0, GALLERY_H - 0.03, -3.0), Vector3(0.0, GALLERY_H - 0.03, 9.0)]:
		mesh_box(Vector3(1.5, 0.03, 0.34), pos, _iron_mat, Vector3.ZERO, root)
		for i in range(5):
			mesh_box(Vector3(1.3, 0.02, 0.035), pos + Vector3(0, -0.02, -0.12 + float(i) * 0.06),
				_dark_mat, Vector3.ZERO, root)
	# Canalització encastada a l'entrada.
	mesh_box(Vector3(0.30, 0.24, 8.0), Vector3(1.9, ENTRY_H - 0.40, 24.0),
		_steel_dark_mat, Vector3.ZERO, root)
	mesh_cylinder(0.06, 8.0, Vector3(-1.9, ENTRY_H - 0.34, 24.0), _rust_mat,
		Vector3(PI * 0.5, 0.0, 0.0), root)


# ============================================================================
#  Escala d'entrada i portal de formigó cap a l'església
# ============================================================================

func build_entry() -> void:
	var root := _node("Entrada")
	# Graons de formigó que PUJEN cap a la porta de l'església: el primer
	# esglaó és a la galeria i l'aterrissament queda arran de la porta.
	var landing_z0 := ENTRY_WALL_FRONT - ENTRY_LANDING_DEPTH
	var landing := solid_box(Vector3(ENTRY_STAIR_HALF_W * 2.0, ENTRY_TOP_H, ENTRY_LANDING_DEPTH),
		Vector3(0.0, ENTRY_TOP_H * 0.5, landing_z0 + ENTRY_LANDING_DEPTH * 0.5),
		_concrete_light_mat, Vector3.ZERO, root)
	landing.name = "Repla"
	var risers := int(round(ENTRY_TOP_H / ENTRY_RISER)) - 1
	for i in range(risers):
		var h := float(i + 1) * ENTRY_RISER
		var z1 := landing_z0 - float(risers - 1 - i) * ENTRY_TREAD_DEPTH
		var z0 := z1 - ENTRY_TREAD_DEPTH
		var step := solid_box(Vector3(ENTRY_STAIR_HALF_W * 2.0, h, ENTRY_TREAD_DEPTH),
			Vector3(0.0, h * 0.5, (z0 + z1) * 0.5), _concrete_light_mat,
			Vector3.ZERO, root)
		step.name = "Grao_%d" % i
	# Murets laterals de l'escala.
	var stair_z0 := landing_z0 - float(risers) * ENTRY_TREAD_DEPTH
	var stair_len := ENTRY_WALL_FRONT - stair_z0
	for sx in [-1.5, 1.5]:
		solid_box(Vector3(0.20, 0.70, stair_len),
			Vector3(sx, 0.35, (stair_z0 + ENTRY_WALL_FRONT) * 0.5),
			_concrete_dark_mat, Vector3.ZERO, root)
	# Marc de formigó de la porta, recolzat a l'aterrissament.
	var door_mid_y := ENTRY_TOP_H + ENTRY_DOOR_H * 0.5
	var frame_z := ENTRY_Z1 - 0.12
	for sx in [-1.25, 1.25]:
		solid_box(Vector3(0.30, ENTRY_DOOR_H, 0.30),
			Vector3(sx, door_mid_y, frame_z),
			_concrete_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(2.80, 0.30, 0.30),
		Vector3(0.0, ENTRY_TOP_H + ENTRY_DOOR_H + 0.15, frame_z),
		_concrete_dark_mat, Vector3.ZERO, root)
	# Fons fosc darrere la porta (dins l'obertura, no tapat pel mur).
	mesh_box(Vector3(2.24, ENTRY_DOOR_H + 0.04, 0.06),
		Vector3(0.0, door_mid_y, ENTRY_Z_WALL - 0.18), _dark_mat,
		Vector3.ZERO, root)
	# Placa de bronze amb l'any de consagració i creu, sobre el mur.
	var plaque_z := ENTRY_WALL_FRONT - 0.015
	mesh_box(Vector3(0.62, 0.20, 0.04), Vector3(0.0, 3.90, plaque_z),
		_bronze_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.10, 0.16, 0.02), Vector3(-0.21, 3.90, plaque_z - 0.029),
		_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.03, 0.10, 0.02), Vector3(-0.21, 3.90, plaque_z - 0.039),
		_bronze_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.08, 0.03, 0.02), Vector3(-0.21, 3.92, plaque_z - 0.039),
		_bronze_mat, Vector3.ZERO, root)
	# Bancs de pedra a banda i banda de l'entrada.
	for sx in [-2.45, 2.45]:
		mesh_box(Vector3(0.62, 0.10, 1.8), Vector3(sx, 0.42, 22.4), _stone_mat,
			Vector3.ZERO, root)
		for sz in [21.7, 23.1]:
			mesh_box(Vector3(0.52, 0.38, 0.32), Vector3(sx, 0.19, sz),
				_concrete_dark_mat, Vector3.ZERO, root)
	# Llum freda encastada a la llinda de l'entrada.
	mesh_box(Vector3(1.1, 0.06, 0.16), Vector3(0.0, 4.08, 21.2),
		_cold_light_mat, Vector3.ZERO, root)


# ============================================================================
#  Detalls de paret: encofrat, tirants, pilastres, humitats i canonades
# ============================================================================

func build_wall_details() -> void:
	var root := _node("DetallsParets")
	# Galeria: cares interiors dels murs oest (-3) i est (+3), amb les
	# obertures z 4..8 respectades per trams.
	for side in [-1.0, 1.0]:
		for seg in [Vector2(-8.0, 4.0), Vector2(8.0, 20.0)]:
			_wall_face_x(float(side) * GALLERY_HALF, seg.x, seg.y, -float(side),
				GALLERY_H, root)
		# Pilastres encastades entre nínxol i nínxol (`CatacumbesProps.build_niches`).
		for z in [-4.25, -0.75, 2.6, 10.0, 13.5, 16.5]:
			mesh_box(Vector3(0.19, GALLERY_H - 0.004, 0.40),
				Vector3(float(side) * (GALLERY_HALF - 0.085), 0.004 + (GALLERY_H - 0.004) * 0.5, z),
				_concrete_light_mat, Vector3.ZERO, root)
			mesh_box(Vector3(0.24, 0.22, 0.46), Vector3(float(side) * (GALLERY_HALF - 0.095), 0.11, z),
				_concrete_dark_mat, Vector3.ZERO, root)
	# Entrada: cares interiors dels murets i de la façana sud (a banda i banda
	# de la porta, mirant cap a l'interior de l'entrada).
	for side in [-1.0, 1.0]:
		_wall_face_x(float(side) * GALLERY_HALF, 20.0, 28.0, -float(side), ENTRY_H, root)
	_wall_face_z(ENTRY_WALL_FRONT, -(GALLERY_HALF - 0.024), -1.1, -1.0, ENTRY_H, root)
	_wall_face_z(ENTRY_WALL_FRONT, 1.1, GALLERY_HALF - 0.024, -1.0, ENTRY_H, root)
	# Cripta i osari: cares interiors.
	for side in [-1.0, 1.0]:
		var outer_x: float = float(side) * X_HALF
		_wall_face_x(outer_x, 2.0, 12.0, -float(side), CHAMBER_H, root)
		_wall_face_z(2.0, float(side) * (GALLERY_HALF + WALL_T),
			float(side) * X_HALF, 1.0, CHAMBER_H, root)
		_wall_face_z(12.0, float(side) * (GALLERY_HALF + WALL_T),
			float(side) * X_HALF, -1.0, CHAMBER_H, root)
	# Cambra dels màrtirs: fons, laterals i façana (a banda i banda de l'obertura).
	_wall_face_z(MARTYRS_Z0, -8.0, 8.0, 1.0, MARTYRS_H, root)
	for side in [-1.0, 1.0]:
		_wall_face_x(float(side) * 8.0, MARTYRS_Z0, MARTYRS_Z1, -float(side), MARTYRS_H, root)
		_wall_face_z(MARTYRS_Z1, float(side) * 3.0, float(side) * 8.0, -1.0, MARTYRS_H, root)
	# Humitats i filtracions que baixen del sostre.
	for spec in [
		[Vector3(-2.98, 2.9, 12.0), Vector3(0.02, 2.6, 1.4)],
		[Vector3(2.98, 3.1, -4.0), Vector3(0.02, 2.2, 1.8)],
		[Vector3(-12.98, 2.2, 8.2), Vector3(0.02, 2.2, 1.6)],
		[Vector3(12.98, 2.3, 3.6), Vector3(0.02, 2.0, 1.4)],
		[Vector3(4.8, 3.6, -19.98), Vector3(1.8, 2.4, 0.02)],
		[Vector3(-5.2, 3.4, -19.98), Vector3(1.4, 2.0, 0.02)],
	]:
		mesh_box(spec[1], spec[0], _wet_mat, Vector3.ZERO, root)
	# Canonades i safates encastades en algunes parets.
	for z in [1.0, 15.0]:
		mesh_cylinder(0.065, 10.0, Vector3(-2.92, 3.7, z + 1.5), _rust_mat,
			Vector3(PI * 0.5, 0.0, 0.0), root)
		for k in range(4):
			mesh_box(Vector3(0.18, 0.24, 0.06), Vector3(-2.96, 3.7, z + float(k) * 2.6),
				_iron_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.16, 0.20, 7.0), Vector3(12.93, 3.12, 6.0), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(0.18, 0.18, 12.4), Vector3(0.0, 4.55, -14.0), _iron_mat, Vector3.ZERO, root)


## Crea les juntes horitzontals d'encofrat, els forats de tirant i les
## humitats baixes d'una cara de mur orientada a X.
func _wall_face_x(x: float, z0: float, z1: float, inward: float, height: float,
		parent: Node3D) -> void:
	var a := minf(z0, z1)
	var b := maxf(z0, z1)
	var length := b - a
	if length <= 0.2:
		return
	var mid := (a + b) * 0.5
	var fx := x + inward * 0.012
	mesh_box(Vector3(0.024, 0.85, length), Vector3(fx, 0.426, mid), _wet_mat, Vector3.ZERO, parent)
	mesh_box(Vector3(0.034, 0.06, length), Vector3(fx + inward * 0.008, 0.883, mid),
		_concrete_dark_mat, Vector3.ZERO, parent)
	var levels := int(height / 0.95)
	for k in range(1, levels + 1):
		var y := 0.95 * float(k)
		if y > height - 0.25:
			break
		mesh_box(Vector3(0.018, 0.03, length), Vector3(x + inward * 0.008, y, mid),
			_concrete_dark_mat, Vector3.ZERO, parent)
	# Forats de tirant alterns.
	var count := int(length / 1.45)
	for k in range(count + 1):
		var z := a + 0.6 + float(k) * 1.45
		if z > b - 0.4:
			break
		for sy in [1.45, 2.75]:
			if sy > height - 0.4:
				continue
			mesh_cylinder(0.055, 0.03, Vector3(x + inward * 0.016, sy, z), _dark_mat,
				Vector3(0.0, 0.0, PI * 0.5), parent)


## Igual que `_wall_face_x` però per a una cara de mur orientada a Z.
func _wall_face_z(z: float, x0: float, x1: float, inward: float, height: float,
		parent: Node3D) -> void:
	var a := minf(x0, x1)
	var b := maxf(x0, x1)
	var length := b - a
	if length <= 0.2:
		return
	var mid := (a + b) * 0.5
	var fz := z + inward * 0.012
	mesh_box(Vector3(length, 0.85, 0.024), Vector3(mid, 0.430, fz), _wet_mat, Vector3.ZERO, parent)
	mesh_box(Vector3(length, 0.06, 0.034), Vector3(mid, 0.886, fz + inward * 0.008),
		_concrete_dark_mat, Vector3.ZERO, parent)
	var levels := int(height / 0.95)
	for k in range(1, levels + 1):
		var y := 0.95 * float(k) + 0.002
		if y > height - 0.25:
			break
		mesh_box(Vector3(length, 0.03, 0.018), Vector3(mid, y, z + inward * 0.008),
			_concrete_dark_mat, Vector3.ZERO, parent)
	var count := int(length / 1.45)
	for k in range(count + 1):
		var x := a + 0.6 + float(k) * 1.45
		if x > b - 0.4:
			break
		for sy in [1.45, 2.75]:
			if sy > height - 0.4:
				continue
			mesh_cylinder(0.055, 0.03, Vector3(x, sy, z + inward * 0.016), _dark_mat,
				Vector3(PI * 0.5, 0.0, 0.0), parent)


func _node(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	scene_root.add_child(node)
	return node
