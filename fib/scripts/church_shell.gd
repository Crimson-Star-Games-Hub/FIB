class_name ChurchShell
extends RefCounted
## Arquitectura Brutalista/Racionalista de l'Església de El Raso: caixa de
## formigó vist amb nau alta, naus laterals baixes, pòrtics de formigó,
## claraboia lineal, vitralls estrets de colors, oculus i detalls de desgast.
## Substitueix el vocabulari de pedra, volta de canó i arcs de `esglesia_world.gd`.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")

const X_HALF := 12.0
const NAVE_HALF := 8.0
const Z0 := -16.0
const Z1 := 16.0
const WALL_T := 0.5
const AISLE_H := 5.2
const NAVE_H := 10.6
const DOOR_H := 3.35
const SANCTUARY_Z := -10.0
const SANCTUARY_H := 0.60
const SANCTUARY_HALF := 5.6
const CATACOMB_DOOR_X := 4.0
const FLOOR_SIZE := Vector2(24.5, 32.5)
const TILE_STEP := 2.0
const STATION_Z := [-9.15, -6.1, -3.05, 0.0, 3.05, 6.1, 9.15]
const CLERESTORY_Z := [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]

## Posició dels elements penjats i de paret (compartida amb `ChurchProps`).
const PENDANTS := [
	Vector3(-2.6, NAVE_H, -5.5), Vector3(2.6, NAVE_H, -5.5),
	Vector3(-2.6, NAVE_H, 2.0), Vector3(2.6, NAVE_H, 2.0),
	Vector3(-2.6, NAVE_H, 9.5), Vector3(2.6, NAVE_H, 9.5),
]
const SANCTUARY_LAMP_POS := Vector3(0.0, NAVE_H, -14.8)
## [posició de muntatge, gir en graus]
const SCONCES := [
	[Vector3(-7.67, 2.85, -8.0), 90.0], [Vector3(-7.67, 2.85, -4.0), 90.0],
	[Vector3(-7.67, 2.85, 0.0), 90.0], [Vector3(-7.67, 2.85, 4.0), 90.0],
	[Vector3(-7.67, 2.85, 8.0), 90.0],
	[Vector3(7.67, 2.85, -8.0), -90.0], [Vector3(7.67, 2.85, -4.0), -90.0],
	[Vector3(7.67, 2.85, 0.0), -90.0], [Vector3(7.67, 2.85, 4.0), -90.0],
	[Vector3(7.67, 2.85, 8.0), -90.0],
	[Vector3(-2.9, 3.35, -15.78), 0.0], [Vector3(2.9, 3.35, -15.78), 0.0],
	[Vector3(-3.4, 3.25, 15.78), 180.0], [Vector3(3.4, 3.25, 15.78), 180.0],
	[Vector3(-11.78, 2.75, -13.0), 90.0],
	[Vector3(9.6, 2.55, -15.78), 0.0],
	[Vector3(-11.78, 2.85, 10.75), 90.0],
	[Vector3(11.78, 2.85, 10.75), -90.0],
	[Vector3(-8.28, 2.80, 10.55), -90.0],
	[Vector3(8.28, 2.80, 10.55), 90.0],
]

var _world: Node3D
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()

var _concrete_mat: StandardMaterial3D
var _concrete_dark_mat: StandardMaterial3D
var _concrete_light_mat: StandardMaterial3D
var _terrazzo_mat: StandardMaterial3D
var _terrazzo_dark_mat: StandardMaterial3D
var _runner_mat: StandardMaterial3D
var _oak_mat: StandardMaterial3D
var _oak_worn_mat: StandardMaterial3D
var _bronze_mat: StandardMaterial3D
var _steel_dark_mat: StandardMaterial3D
var _iron_mat: StandardMaterial3D
var _rust_mat: StandardMaterial3D
var _dark_mat: StandardMaterial3D
var _moss_mat: StandardMaterial3D
var _floor_patch_mat: StandardMaterial3D
var _plaster_mat: StandardMaterial3D
var _water_mat: Material
var _glass_blue_mat: StandardMaterial3D
var _glass_amber_mat: StandardMaterial3D
var _glass_red_mat: StandardMaterial3D
var _sky_glass_mat: StandardMaterial3D
var _lamp_warm_mat: StandardMaterial3D
var _flame_mat: StandardMaterial3D
var _exit_mat: StandardMaterial3D


func _init(world: Node3D, flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_rng.seed = 20261219
	_create_materials()


func _create_materials() -> void:
	_concrete_mat = PBR_LIBRARY.make(&"concrete")
	_concrete_mat.albedo_color = Color(0.50, 0.49, 0.45)
	_concrete_dark_mat = PBR_LIBRARY.make(&"concrete_dark")
	_concrete_dark_mat.albedo_color = Color(0.25, 0.25, 0.23)
	_concrete_light_mat = PBR_LIBRARY.make(&"paint_white")
	_concrete_light_mat.albedo_color = Color(0.60, 0.59, 0.53)
	_terrazzo_mat = PBR_LIBRARY.make(&"church_terrazzo")
	_terrazzo_dark_mat = PBR_LIBRARY.make(&"church_terrazzo_dark")
	_runner_mat = PBR_LIBRARY.make(&"church_runner")
	_oak_mat = PBR_LIBRARY.make(&"church_oak")
	_oak_worn_mat = PBR_LIBRARY.make(&"wood")
	_oak_worn_mat.albedo_color = PBR_LIBRARY.tint_for(&"wood", Color(0.36, 0.24, 0.14))
	_bronze_mat = PBR_LIBRARY.make(&"church_bronze")
	_steel_dark_mat = PBR_LIBRARY.make(&"steel")
	_steel_dark_mat.albedo_color = PBR_LIBRARY.tint_for(&"steel", Color(0.18, 0.20, 0.22))
	_iron_mat = MaterialFactory.make_metal(Color(0.06, 0.065, 0.07), 0.68, 45)
	_rust_mat = PBR_LIBRARY.make(&"rust")
	_dark_mat = MaterialFactory.make_material(Color(0.03, 0.032, 0.032), 0.88, 0.0, 0.3, 1.0, 54)
	_moss_mat = PBR_LIBRARY.make(&"paint_green")
	_moss_mat.albedo_color = Color(0.16, 0.22, 0.12)
	_floor_patch_mat = PBR_LIBRARY.make(&"concrete")
	_floor_patch_mat.albedo_color = Color(0.35, 0.34, 0.31)
	_plaster_mat = PBR_LIBRARY.make(&"paint_white")
	_plaster_mat.albedo_color = Color(0.54, 0.52, 0.46)
	_water_mat = HeroMaterialLibrary.get_material("MAT_ChurchWater")
	_glass_blue_mat = _stained_glass(Color(0.10, 0.24, 0.62), 1.25, 3061)
	_glass_amber_mat = _stained_glass(Color(0.86, 0.52, 0.16), 1.15, 3062)
	_glass_red_mat = _stained_glass(Color(0.78, 0.10, 0.07), 1.35, 3063)
	_sky_glass_mat = _stained_glass(Color(0.62, 0.70, 0.82), 1.30, 3064)
	_lamp_warm_mat = HeroMaterialLibrary.get_material("MAT_ChurchLampWarm")
	_flame_mat = HeroMaterialLibrary.get_material("MAT_ChurchFlame")
	_exit_mat = MaterialFactory.make_material(Color(0.55, 0.08, 0.06), 0.35, 0.0, 0.3, 1.0, 3065)
	_exit_mat.emission_enabled = true
	_exit_mat.emission = Color(0.95, 0.16, 0.10)
	_exit_mat.emission_energy_multiplier = 2.2


func _stained_glass(color: Color, energy: float, seed: int) -> StandardMaterial3D:
	var m := MaterialFactory.make_material(color.darkened(0.35), 0.2, 0.06, 0.2, 1.4, seed)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	m.clearcoat_enabled = true
	m.clearcoat = 0.35
	m.clearcoat_roughness = 0.12
	return m


# ============================================================================
#  Primitives i col·lisió
# ============================================================================

func mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	(parent if parent != null else _world).add_child(mi)
	return mi


func mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(radius, height, 24)
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	(parent if parent != null else _world).add_child(mi)
	return mi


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
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = pos
	parent.add_child(col)


func _node(node_name: String) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	_world.add_child(n)
	return n


# ============================================================================
#  Terra de terratzo, catifa i humitats
# ============================================================================

func build_floor() -> void:
	var body := StaticBody3D.new()
	body.name = "Terra"
	_world.add_child(body)
	mesh_box(Vector3(FLOOR_SIZE.x, 0.40, FLOOR_SIZE.y), Vector3(0, -0.23, 0),
		_concrete_dark_mat, Vector3.ZERO, body)
	add_collision(body, Vector3(FLOOR_SIZE.x, 0.40, FLOOR_SIZE.y), Vector3(0, -0.20, 0))
	var tiles := _node("Lloses")
	for ix in range(12):
		for iz in range(16):
			var x := -11.0 + float(ix) * TILE_STEP
			var z := -15.0 + float(iz) * TILE_STEP
			var mat: Material = _terrazzo_dark_mat if absf(x) < 2.0 else _terrazzo_mat
			if (ix * 7 + iz * 13) % 37 == 0:
				mat = _floor_patch_mat
			mesh_box(Vector3(1.94, 0.036, 1.94), Vector3(x, -0.018, z), mat, Vector3.ZERO, tiles)
	# Catifa d'entrada fins als graons del presbiteri i franges de bronze.
	mesh_box(Vector3(2.2, 0.022, 23.3), Vector3(0, 0.011, 2.85), _runner_mat, Vector3.ZERO, tiles)
	for sx in [-2.0, 2.0]:
		mesh_box(Vector3(0.04, 0.008, 23.0), Vector3(sx, 0.004, 2.9), _bronze_mat, Vector3.ZERO, tiles)
	# Molsa a les cantonades humides i bassal sota la teulada de la nau est.
	for spec in [
		[Vector3(-11.0, 0.004, -14.9), Vector3(1.4, 0.008, 1.0)],
		[Vector3(11.0, 0.004, 14.9), Vector3(1.3, 0.008, 1.0)],
		[Vector3(10.3, 0.008, -3.2), Vector3(1.25, 0.012, 0.95)],
	]:
		var ppos: Vector3 = spec[0]
		var psize: Vector3 = spec[1]
		var mat2: Material = _water_mat if ppos.x > 0.0 and ppos.z < 0.0 else _moss_mat
		mesh_box(psize, ppos, mat2, Vector3.ZERO, tiles)


# ============================================================================
#  Murs exteriors de formigó
# ============================================================================

func build_outer_walls() -> void:
	var walls := _node("Murs exteriors")
	for sx in [-X_HALF, X_HALF]:
		solid_box(Vector3(WALL_T, AISLE_H, Z1 - Z0 + 0.5),
			Vector3(sx, AISLE_H * 0.5, 0), _concrete_mat, Vector3.ZERO, walls)
	# Façana sud (Z=16): obertura de la porta a El Raso.
	for sx in [-10.0, 10.0]:
		solid_box(Vector3(3.5, AISLE_H, WALL_T), Vector3(sx, AISLE_H * 0.5, Z1),
			_concrete_mat, Vector3.ZERO, walls)
	for sx in [-4.85, 4.85]:
		solid_box(Vector3(6.8, NAVE_H, WALL_T), Vector3(sx, NAVE_H * 0.5, Z1),
			_concrete_mat, Vector3.ZERO, walls)
	solid_box(Vector3(2.9, NAVE_H - DOOR_H, WALL_T),
		Vector3(0, DOOR_H + (NAVE_H - DOOR_H) * 0.5, Z1), _concrete_mat, Vector3.ZERO, walls)
	# Façana nord (Z=-16): obertura de les catacumbes a X=4, sobre la plataforma.
	for sx in [-10.0, 10.0]:
		solid_box(Vector3(3.5, AISLE_H, WALL_T), Vector3(sx, AISLE_H * 0.5, Z0),
			_concrete_mat, Vector3.ZERO, walls)
	solid_box(Vector3(11.1, NAVE_H, WALL_T), Vector3(-2.7, NAVE_H * 0.5, Z0),
		_concrete_mat, Vector3.ZERO, walls)
	solid_box(Vector3(3.1, NAVE_H, WALL_T), Vector3(6.7, NAVE_H * 0.5, Z0),
		_concrete_mat, Vector3.ZERO, walls)
	solid_box(Vector3(2.3, SANCTUARY_H, WALL_T), Vector3(CATACOMB_DOOR_X, SANCTUARY_H * 0.5, Z0),
		_concrete_mat, Vector3.ZERO, walls)
	var top_y := SANCTUARY_H + 2.7
	solid_box(Vector3(2.3, NAVE_H - top_y, WALL_T), Vector3(CATACOMB_DOOR_X, top_y + (NAVE_H - top_y) * 0.5, Z0),
		_concrete_mat, Vector3.ZERO, walls)


# ============================================================================
#  Pòrtics de formigó, murs de les sales laterals i claristori
# ============================================================================

func build_arcades() -> void:
	var arcs := _node("Arcades")
	for sx in [-NAVE_HALF, NAVE_HALF]:
		for z in [-8.0, -4.0, 0.0, 4.0, 8.0]:
			var col_h := AISLE_H + 0.1 - 0.16
			solid_box(Vector3(0.72, col_h, 0.72), Vector3(sx, 0.16 + col_h * 0.5, z),
				_concrete_mat, Vector3.ZERO, arcs)
			mesh_box(Vector3(0.86, 0.16, 0.86), Vector3(sx, 0.08, z), _concrete_dark_mat, Vector3.ZERO, arcs)
			mesh_box(Vector3(0.88, 0.16, 0.88), Vector3(sx, AISLE_H - 0.07, z), _concrete_dark_mat, Vector3.ZERO, arcs)
			var face_x: float = float(sx) - signf(float(sx)) * 0.365
			mesh_box(Vector3(0.02, 3.7, 0.30), Vector3(face_x, 2.45, z), _concrete_dark_mat, Vector3.ZERO, arcs)
		# Biga longitudinal que coronen els pòrtics.
		solid_box(Vector3(0.56, 0.45, 20.0), Vector3(sx, AISLE_H - 0.225, 0.0),
			_concrete_dark_mat, Vector3.ZERO, arcs)
		# Mur de claristori (de 5,2 a 10,6 m) en tota la llargada, encastat dins
		# les façanes perquè les cares dels extrems no coincideixin amb les exteriors.
		solid_box(Vector3(WALL_T - 0.02, NAVE_H - AISLE_H, Z1 - Z0 - WALL_T),
			Vector3(sx, (NAVE_H + AISLE_H) * 0.5, 0), _concrete_mat, Vector3.ZERO, arcs)
	# Murs baixos de la capella (oest) i la sagristia (est). El sostre dels
	# laterals baixa fins a 5,2 m: els murs hi entren 2 cm per no compartir el pla
	# superior amb les bigues.
	var low_bot := -0.05
	var low_top := AISLE_H + 0.02
	var low_h := low_top - low_bot
	var low_cy := (low_top + low_bot) * 0.5
	var low_t := WALL_T + 0.02
	for sx in [-NAVE_HALF, NAVE_HALF]:
		solid_box(Vector3(low_t, low_h, 5.56), Vector3(sx, low_cy, -13.03),
			_concrete_mat, Vector3.ZERO, arcs)
		# Costat sud: passadís lateral cap als confessionaris, amb obertura.
		solid_box(Vector3(low_t, low_h, 1.65), Vector3(sx, low_cy, 10.575),
			_concrete_mat, Vector3.ZERO, arcs)
		solid_box(Vector3(low_t, low_h, 1.78), Vector3(sx, low_cy, 14.89),
			_concrete_mat, Vector3.ZERO, arcs)
		solid_box(Vector3(low_t, low_h - 3.3, 2.6), Vector3(sx, 3.3 + (low_h - 3.3) * 0.5 - 0.05, 12.7),
			_concrete_mat, Vector3.ZERO, arcs)
	# Tancament Z=-10 de la capella i la sagristia, amb portes obertes.
	for sx in [-1.0, 1.0]:
		var cx: float = sx * 10.0
		solid_box(Vector3(1.1, low_h, WALL_T), Vector3(sx * 8.55, low_cy, -10.0),
			_concrete_mat, Vector3.ZERO, arcs)
		solid_box(Vector3(0.85, low_h, WALL_T), Vector3(sx * 11.325, low_cy, -10.0),
			_concrete_mat, Vector3.ZERO, arcs)
		solid_box(Vector3(1.8, low_h - 2.8, WALL_T), Vector3(cx, 2.8 + (low_h - 2.8) * 0.5 - 0.05, -10.0),
			_concrete_mat, Vector3.ZERO, arcs)


func build_roofs() -> void:
	var roofs := _node("Sostres")
	# Llosana de les naus laterals (a 5,2 m).
	for sx in [-10.0, 10.0]:
		solid_box(Vector3(4.46, 0.32, Z1 - Z0 - WALL_T + 0.04), Vector3(sx, AISLE_H + 0.14, 0),
			_concrete_dark_mat, Vector3.ZERO, roofs)
	# Llosana de la nau central (a 10,6 m).
	solid_box(Vector3(16.9, 0.45, Z1 - Z0 - WALL_T + 0.04), Vector3(0, NAVE_H + 0.225, 0),
		_concrete_mat, Vector3.ZERO, roofs)
	# Nervis transversals de formigó (cassetons).
	for z in [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]:
		mesh_box(Vector3(15.5, 0.56, 0.50), Vector3(0, NAVE_H - 0.26, z),
			_concrete_light_mat, Vector3.ZERO, roofs)
	for sx in [-7.45, 7.45]:
		mesh_box(Vector3(0.42, 0.52, 31.4), Vector3(sx, NAVE_H - 0.26, 0),
			_concrete_dark_mat, Vector3.ZERO, roofs)
	for sx in [-1.45, 1.45]:
		mesh_box(Vector3(0.26, 0.44, 30.4), Vector3(sx, NAVE_H - 0.22, 0),
			_concrete_dark_mat, Vector3.ZERO, roofs)
	# Claraboia lineal central: vidre fred entre bigues, amb muntants d'acer.
	mesh_box(Vector3(2.4, 0.04, 28.4), Vector3(0, NAVE_H - 0.02, 0),
		_sky_glass_mat, Vector3.ZERO, roofs)
	for i in range(15):
		var mz := -14.0 + float(i) * 2.0
		mesh_box(Vector3(2.34, 0.05, 0.06), Vector3(0, NAVE_H - 0.05, mz),
			_steel_dark_mat, Vector3.ZERO, roofs)
	# Conductes penjats i safates de cables.
	for sx in [-6.2, 6.2]:
		mesh_cylinder(0.075, 31.0, Vector3(sx, NAVE_H - 0.42, 0), _rust_mat if sx < 0.0 else _steel_dark_mat,
			Vector3(PI * 0.5, 0, 0), roofs)
		for z in range(-14, 15, 4):
			mesh_box(Vector3(0.05, 0.50, 0.05), Vector3(sx, NAVE_H - 0.26, float(z)),
				_steel_dark_mat, Vector3.ZERO, roofs)
			mesh_box(Vector3(0.24, 0.05, 0.08), Vector3(sx, NAVE_H - 0.44, float(z)),
				_steel_dark_mat, Vector3.ZERO, roofs)
	for x in [-4.0, 4.0]:
		mesh_box(Vector3(0.42, 0.07, 31.0), Vector3(x, NAVE_H - 0.62, 0), _steel_dark_mat, Vector3.ZERO, roofs)
		for z in range(-14, 15, 4):
			mesh_box(Vector3(0.05, 0.42, 0.05), Vector3(x, NAVE_H - 0.41, float(z)),
				_steel_dark_mat, Vector3.ZERO, roofs)


func build_sanctuary() -> void:
	var root := _node("Presbiteri")
	solid_box(Vector3(SANCTUARY_HALF * 2.0, SANCTUARY_H, 5.75),
		Vector3(0, SANCTUARY_H * 0.5, -12.875), _terrazzo_dark_mat, Vector3.ZERO, root)
	for i in range(3):
		var h := 0.15 * float(i + 1)
		var z := -9.10 - float(i) * 0.36
		solid_box(Vector3(11.0, h, 0.36), Vector3(0, h * 0.5, z),
			_terrazzo_dark_mat, Vector3.ZERO, root)
	# Sòcol de bronze a la vora de la plataforma.
	mesh_box(Vector3(11.0, 0.035, 0.04), Vector3(0, SANCTUARY_H - 0.018, -10.02),
		_bronze_mat, Vector3.ZERO, root)
	# Rerecor de formigó darrere del crucifix.
	mesh_box(Vector3(3.6, 5.6, 0.14), Vector3(0, 6.35, -15.68), _concrete_dark_mat, Vector3.ZERO, root)
	for sx in [-1.85, 1.85]:
		mesh_box(Vector3(0.28, 5.9, 0.30), Vector3(sx, 6.35, -15.61), _concrete_mat, Vector3.ZERO, root)
	mesh_box(Vector3(4.0, 0.30, 0.36), Vector3(0, 9.30, -15.59), _concrete_mat, Vector3.ZERO, root)


# ============================================================================
#  Vitralls, claristori i oculus
# ============================================================================

func build_windows() -> void:
	var root := _node("Vitralls")
	for side in [-1, 1]:
		for z in STATION_Z:
			_side_window(float(side), float(z), root)
		for z in CLERESTORY_Z:
			_clerestory_slot(float(side), float(z), root)
	_oculus(root)


func _side_window(side: float, z: float, parent: Node3D) -> void:
	var x_frame := side * (X_HALF - 0.30)
	var x_glass := side * (X_HALF - 0.38)
	mesh_box(Vector3(0.14, 2.10, 0.72), Vector3(x_frame, 3.85, z), _concrete_dark_mat, Vector3.ZERO, parent)
	mesh_box(Vector3(0.26, 0.08, 0.86), Vector3(side * (X_HALF - 0.38), 2.80, z), _concrete_light_mat, Vector3.ZERO, parent)
	var mats := [_glass_blue_mat, _glass_amber_mat, _glass_red_mat]
	var pick := int(absf(z * 3.0)) % 3
	for i in range(3):
		mesh_box(Vector3(0.05, 0.60, 0.48), Vector3(x_glass, 3.18 + float(i) * 0.67, z),
			mats[(pick + i) % 3], Vector3.ZERO, parent)
	for sy in [3.44, 4.12]:
		mesh_box(Vector3(0.08, 0.04, 0.60), Vector3(side * (X_HALF - 0.345), sy, z),
			_steel_dark_mat, Vector3.ZERO, parent)
	for sz in [-0.33, 0.33]:
		mesh_box(Vector3(0.12, 1.98, 0.07), Vector3(side * (X_HALF - 0.34), 3.85, z + sz),
			_steel_dark_mat, Vector3.ZERO, parent)


func _clerestory_slot(side: float, z: float, parent: Node3D) -> void:
	var x_frame := side * (NAVE_HALF - 0.30)
	var x_glass := side * (NAVE_HALF - 0.37)
	mesh_box(Vector3(0.14, 2.96, 0.82), Vector3(x_frame, 7.35, z), _concrete_dark_mat, Vector3.ZERO, parent)
	var mats := [_glass_blue_mat, _glass_amber_mat, _glass_blue_mat, _glass_red_mat]
	for i in range(4):
		mesh_box(Vector3(0.05, 0.64, 0.54), Vector3(x_glass, 6.36 + float(i) * 0.66, z),
			mats[(i + int(absf(z))) % 4], Vector3.ZERO, parent)
	for sy in [6.70, 7.36, 8.02]:
		mesh_box(Vector3(0.08, 0.045, 0.64), Vector3(side * (NAVE_HALF - 0.345), sy, z),
			_steel_dark_mat, Vector3.ZERO, parent)
	for sz in [-0.38, 0.38]:
		mesh_box(Vector3(0.12, 2.86, 0.07), Vector3(side * (NAVE_HALF - 0.34), 7.35, z + sz),
			_steel_dark_mat, Vector3.ZERO, parent)


func _oculus(parent: Node3D) -> void:
	var cy := 8.2
	var cz := 15.70
	mesh_cylinder(1.66, 0.14, Vector3(0, cy, cz), _concrete_dark_mat, Vector3(PI * 0.5, 0, 0), parent)
	mesh_cylinder(1.44, 0.04, Vector3(0, cy, 15.615), _concrete_light_mat, Vector3(PI * 0.5, 0, 0), parent)
	mesh_cylinder(1.32, 0.03, Vector3(0, cy, 15.60), _glass_blue_mat, Vector3(PI * 0.5, 0, 0), parent)
	var mats := [_glass_amber_mat, _glass_red_mat, _glass_blue_mat, _glass_amber_mat]
	for i in range(8):
		var a := TAU * float(i) / 8.0
		mesh_box(Vector3(0.46, 0.32, 0.025), Vector3(cos(a) * 0.88, cy + sin(a) * 0.88, 15.578),
			mats[i % 4], Vector3(0, 0, a), parent)
	for i in range(8):
		var a2 := TAU * (float(i) + 0.5) / 8.0
		mesh_box(Vector3(0.045, 1.04, 0.03), Vector3(cos(a2) * 0.72, cy + sin(a2) * 0.72, 15.565),
			_bronze_mat, Vector3(0, 0, a2 - PI * 0.5), parent)
	mesh_cylinder(0.20, 0.09, Vector3(0, cy, 15.555), _bronze_mat, Vector3(PI * 0.5, 0, 0), parent)
	mesh_box(Vector3(0.08, 2.62, 0.035), Vector3(0, cy, 15.555), _bronze_mat, Vector3.ZERO, parent)
	mesh_box(Vector3(2.62, 0.08, 0.035), Vector3(0, cy, 15.575), _bronze_mat, Vector3.ZERO, parent)


# ============================================================================
#  Detalls de paret, rètols i desgast
# ============================================================================

func build_details() -> void:
	var d := _node("Detalls")
	# Línies d'encofrat i juntes verticals a les parets laterals.
	for side in [-1, 1]:
		for y in [2.65, 4.15]:
			mesh_box(Vector3(0.02, 0.025, 31.4), Vector3(side * (X_HALF - 0.267), y, 0),
				_concrete_dark_mat, Vector3.ZERO, d)
		for z in [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]:
			mesh_box(Vector3(0.02, 4.95, 0.025), Vector3(side * (X_HALF - 0.255), 2.6, z),
				_concrete_dark_mat, Vector3.ZERO, d)
		for y in [5.95, 8.75]:
			mesh_box(Vector3(0.02, 0.025, 31.4), Vector3(side * (NAVE_HALF - 0.267), y, 0),
				_concrete_dark_mat, Vector3.ZERO, d)
	# Pegats de guix caigut, humitats i esquerdes.
	for spec in [
		[Vector3(-11.73, 1.4, 11.6), Vector3(0.03, 1.4, 1.8), 90.0, true],
		[Vector3(11.73, 2.2, -11.8), Vector3(0.03, 1.6, 2.2), -90.0, false],
		[Vector3(5.2, 4.8, 15.73), Vector3(2.4, 1.2, 0.03), 180.0, true],
		[Vector3(-5.8, 2.0, -15.73), Vector3(1.8, 1.1, 0.03), 0.0, false],
		[Vector3(7.72, 3.0, 11.8), Vector3(0.03, 1.5, 1.8), -90.0, true],
		[Vector3(-7.72, 6.4, -13.8), Vector3(0.03, 1.5, 1.6), 90.0, false],
	]:
		var ppos: Vector3 = spec[0]
		var psize: Vector3 = spec[1]
		var m: Material = _concrete_light_mat if bool(spec[3]) else _plaster_mat
		mesh_box(psize, ppos, m, Vector3.ZERO, d)
	for spec in [
		[Vector3(-9.0, 3.0, 15.72), 2.6, 180.0], [Vector3(8.4, 5.0, -15.72), 2.0, 0.0],
		[Vector3(-11.73, 3.4, -5.0), 2.8, 90.0], [Vector3(11.73, 2.8, 4.0), 2.4, -90.0],
		[Vector3(7.73, 4.4, -7.4), 2.0, -90.0],
	]:
		var cpos: Vector3 = spec[0]
		mesh_box(Vector3(0.03, float(spec[1]), 0.025), cpos, _dark_mat,
			Vector3(0, float(spec[2]), 0), d)
	# Taques d'humitat a la llosana i a les parets.
	for spec in [
		[Vector3(-10.0, 5.175, -6.0), Vector3(2.2, 0.02, 1.6)],
		[Vector3(10.0, 5.175, 8.0), Vector3(1.8, 0.02, 2.2)],
		[Vector3(0.0, 10.58, -10.4), Vector3(1.6, 0.02, 2.2)],
	]:
		var hpos: Vector3 = spec[0]
		var hsize: Vector3 = spec[1]
		mesh_box(hsize, hpos, _concrete_dark_mat, Vector3.ZERO, d)
	# Rètols de placa d'acer (en castellà, com a la resta d'El Raso).
	# No hi ha rètol amb el nom de l'església: el temple és evident per si sol.
	add_wall_label("CAPILLA DEL SANTÍSIMO", Vector3(-10.0, 3.35, -9.73), 0.0, 18)
	add_wall_label("SACRISTÍA", Vector3(10.0, 3.35, -9.73), 0.0, 20)
	add_wall_label("CATACUMBAS", Vector3(CATACOMB_DOOR_X, 3.75, -15.73), 0.0, 22, Color(0.82, 0.62, 0.36))


func add_wall_label(text: String, pos: Vector3, yaw: float, size: int,
		color := Color(0.86, 0.84, 0.74)) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	_world.add_child(root)
	var char_w := float(size) * 0.012 * 0.50
	var w := maxf(1.2, float(text.length()) * char_w + 0.5)
	var h := maxf(0.45, float(size) * 0.012 * 1.35 + 0.22)
	mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0.02), _steel_dark_mat, Vector3.ZERO, root)
	mesh_box(Vector3(w - 0.10, h - 0.10, 0.02), Vector3(0, 0, 0.055), _dark_mat, Vector3.ZERO, root)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			mesh_cylinder(0.03, 0.025, Vector3(sx * (w * 0.5 - 0.10), sy * (h * 0.5 - 0.10), 0.065),
				_bronze_mat, Vector3(PI * 0.5, 0, 0), root)
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0, 0, 0.079), "church",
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


# ============================================================================
#  Il·luminació: claraboia freda, llums penjats càlids, aplics i altar
# ============================================================================

func build_lights() -> void:
	var lights := _node("Llums")
	for p in PENDANTS:
		var pos: Vector3 = p
		var lamp := OmniLight3D.new()
		lamp.position = pos + Vector3(0, -3.55, 0)
		lamp.light_color = Color(1.0, 0.78, 0.52)
		lamp.light_energy = 2.7
		lamp.omni_range = 16.0
		lamp.omni_attenuation = 1.1
		lights.add_child(lamp)
	for spec in SCONCES:
		var spos: Vector3 = spec[0]
		var syaw := deg_to_rad(float(spec[1]))
		var front := Vector3(sin(syaw), 0, cos(syaw))
		var s := OmniLight3D.new()
		s.position = spos + front * 0.24
		s.light_color = Color(1.0, 0.74, 0.45)
		s.light_energy = 1.0
		s.omni_range = 5.8
		s.omni_attenuation = 1.4
		lights.add_child(s)
	# Oculus: feix fred des del sud cap a la nau.
	var rose := SpotLight3D.new()
	rose.position = Vector3(0, 8.1, 14.9)
	rose.rotation.x = -0.34
	rose.light_color = Color(0.62, 0.74, 1.0)
	rose.light_energy = 4.6
	rose.spot_range = 28.0
	rose.spot_angle = 25.0
	rose.spot_angle_attenuation = 1.1
	rose.light_volumetric_fog_energy = 2.2
	LIGHT_PROJECTOR.apply(rose, &"rose")
	lights.add_child(rose)
	# Claraboia: quatre focus freds cap avall.
	for z in [-9.0, -3.0, 3.0, 9.0]:
		var sky := SpotLight3D.new()
		sky.position = Vector3(0, NAVE_H - 0.55, z)
		sky.rotation.x = -PI * 0.5
		sky.light_color = Color(0.72, 0.80, 0.90)
		sky.light_energy = 2.0
		sky.spot_range = 17.0
		sky.spot_angle = 36.0
		sky.spot_angle_attenuation = 1.2
		sky.light_volumetric_fog_energy = 1.2
		LIGHT_PROJECTOR.apply(sky, &"skylight")
		lights.add_child(sky)
	# Vitralls del claristori: quatre feixos laterals.
	for spec in [
		[Vector3(-7.2, 7.35, -6.0), Vector3(0.8, 0.4, -6.0)],
		[Vector3(7.2, 7.35, -6.0), Vector3(-0.8, 0.4, -6.0)],
		[Vector3(-7.2, 7.35, 6.0), Vector3(0.8, 0.4, 6.0)],
		[Vector3(7.2, 7.35, 6.0), Vector3(-0.8, 0.4, 6.0)],
	]:
		var from: Vector3 = spec[0]
		var target: Vector3 = spec[1]
		var shaft := SpotLight3D.new()
		shaft.position = from
		shaft.light_color = Color(0.66, 0.78, 0.96)
		shaft.light_energy = 2.4
		shaft.spot_range = 16.0
		shaft.spot_angle = 18.0
		shaft.spot_angle_attenuation = 1.4
		shaft.light_volumetric_fog_energy = 1.8
		LIGHT_PROJECTOR.apply(shaft, &"stained")
		lights.add_child(shaft)
		shaft.look_at(target, Vector3.UP)
	# Focus càlid sobre l'altar (amb ombra).
	var altar_spot := SpotLight3D.new()
	altar_spot.position = Vector3(0, 9.6, -10.4)
	altar_spot.light_color = Color(1.0, 0.84, 0.62)
	altar_spot.light_energy = 8.0
	altar_spot.spot_range = 18.0
	altar_spot.spot_angle = 28.0
	altar_spot.spot_angle_attenuation = 1.0
	altar_spot.light_volumetric_fog_energy = 2.0
	altar_spot.shadow_enabled = true
	LIGHT_PROJECTOR.apply(altar_spot, &"barn")
	lights.add_child(altar_spot)
	altar_spot.look_at(Vector3(0, 1.2, -12.9), Vector3.UP)
	# Cera de l'altar i llàntia vermella del Santíssim (parpelleig suau).
	var candle_fill := OmniLight3D.new()
	candle_fill.position = Vector3(0, 3.3, -12.9)
	candle_fill.light_color = Color(1.0, 0.68, 0.36)
	candle_fill.light_energy = 1.8
	candle_fill.omni_range = 9.0
	lights.add_child(candle_fill)
	_flicker_lights.append(candle_fill)
	_flicker_base.append(1.8)
	var sanctuary_light := OmniLight3D.new()
	sanctuary_light.position = SANCTUARY_LAMP_POS + Vector3(0, -6.36, 0)
	sanctuary_light.light_color = Color(1.0, 0.16, 0.09)
	sanctuary_light.light_energy = 1.5
	sanctuary_light.omni_range = 7.5
	lights.add_child(sanctuary_light)
	_flicker_lights.append(sanctuary_light)
	_flicker_base.append(1.5)
	# Llum tènue de l'entrada.
	var entry := OmniLight3D.new()
	entry.position = Vector3(0, 3.9, 14.5)
	entry.light_color = Color(1.0, 0.72, 0.42)
	entry.light_energy = 1.1
	entry.omni_range = 7.0
	lights.add_child(entry)
	_flicker_lights.append(entry)
	_flicker_base.append(1.1)
	# Ompliment càlid de la capella i la sagristia.
	for spec in [
		[Vector3(-10.0, 3.1, -13.0), 1.9],
		[Vector3(9.9, 2.4, -12.4), 2.5],
	]:
		var fp: Vector3 = spec[0]
		var fill := OmniLight3D.new()
		fill.position = fp
		fill.light_color = Color(1.0, 0.80, 0.54)
		fill.light_energy = float(spec[1])
		fill.omni_range = 7.2
		fill.omni_attenuation = 1.2
		lights.add_child(fill)
