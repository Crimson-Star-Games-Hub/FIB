class_name CatacumbesWear
extends RefCounted
## Segona passada de **desgast i humitat** de les catacumbes: regalims de calç
## i aigua des de les lloses, floridura als sòcols, esquerdes fines, humitats
## als cassetons, molsa i bassals a terra, engrunes de pedra i cera fosa sota
## les espelmes. Són decals i peces primes PBR sense col·lisió sobre
## `CatacumbesShell`.

const GalleryH := CatacumbesShell.GALLERY_H
const ChamberH := CatacumbesShell.CHAMBER_H
const EntryH := CatacumbesShell.ENTRY_H
const MartyrsH := CatacumbesShell.MARTYRS_H
const GALLERY_HALF := CatacumbesShell.GALLERY_HALF
const X_HALF := CatacumbesShell.X_HALF

var _world: Node3D
var _shell: CatacumbesShell
var _rng := RandomNumberGenerator.new()
var _root: Node3D
var _placed_decals: Array = []


func _init(world: Node3D, shell: CatacumbesShell) -> void:
	_world = world
	_shell = shell
	_rng.seed = 20261219


func build(parent: Node3D) -> void:
	_root = Node3D.new()
	_root.name = "Desgast"
	parent.add_child(_root)
	_gallery_wear()
	_chamber_wear("cripta", -13.0, 2.0, 12.0, ChamberH, true, false)
	_chamber_wear("osari", 13.0, 2.0, 12.0, ChamberH, false, false)
	_martyrs_wear()
	_entry_wear()
	_floor_wear()
	_wax_drips()


# ============================================================================
#  Decals de paret
# ============================================================================

## Decal pla sobre una cara de paret. `axis` "x" (paret a x=face, avança en Z)
## o "z" (paret a z=face, avança en X). `inward` mira cap a l'interior.
func _wall_decal(axis: String, face: float, inward: float, along: float, y: float,
		length: float, height: float, thickness: float, mat: Material, rot_along := 0.0) -> void:
	var ca := absf(cos(rot_along))
	var sa := absf(sin(rot_along))
	var half_u := ca * length * 0.5 + sa * height * 0.5 + 0.008
	var half_v := sa * length * 0.5 + ca * height * 0.5 + 0.008
	var key := "%s_%.3f" % [axis, face]
	for d in _placed_decals:
		if String(d["key"]) != key:
			continue
		if absf(float(d["u"]) - along) < half_u + float(d["hu"]) \
				and absf(float(d["v"]) - y) < half_v + float(d["hv"]):
			return
	_placed_decals.append({"key": key, "u": along, "v": y, "hu": half_u, "hv": half_v})
	var c := face + inward * (thickness * 0.5 - 0.003)
	if axis == "x":
		_shell.mesh_box(Vector3(thickness, height, length), Vector3(c, y, along), mat,
			Vector3(rot_along, 0.0, 0.0), _root)
	else:
		_shell.mesh_box(Vector3(length, height, thickness), Vector3(along, y, c), mat,
			Vector3(0.0, 0.0, rot_along), _root)


func _streak(walls: Array, count: int, y_min: float, y_max: float, lime_weight := 0.65) -> void:
	# walls: [[axis, face, inward, a0, a1], ...]
	for i in range(count):
		var w: Array = walls[_rng.randi_range(0, walls.size() - 1)]
		var thickness := 0.008
		var width := _rng.randf_range(0.05, 0.15)
		var length := minf(_rng.randf_range(0.45, 1.65), maxf(0.25, y_max - y_min - 0.03))
		var along := _rng.randf_range(float(w[3]) + width + 0.1, float(w[4]) - width - 0.1)
		var y_top := _rng.randf_range(minf(y_min + length, y_max), y_max)
		var mat: Material = _shell._lime_mat if _rng.randf() < lime_weight else _shell._wet_mat
		_wall_decal(String(w[0]), float(w[1]), float(w[2]), along, y_top - length * 0.5,
			width, length, thickness, mat)
		# Fil més prim que allarga el regalim.
		var tw := width * _rng.randf_range(0.25, 0.45)
		var tl := _rng.randf_range(0.25, 0.65)
		_wall_decal(String(w[0]), float(w[1]), float(w[2]), along + _rng.randf_range(-0.03, 0.03),
			y_top - length - tl * 0.35, tw, tl, thickness, mat)


func _mould_patches(walls: Array, count: int, max_y := 0.55) -> void:
	for i in range(count):
		var w: Array = walls[_rng.randi_range(0, walls.size() - 1)]
		var length := _rng.randf_range(0.35, 0.95)
		var height := _rng.randf_range(0.14, 0.38)
		var along := _rng.randf_range(float(w[3]) + length * 0.5 + 0.08, float(w[4]) - length * 0.5 - 0.08)
		var y := height * 0.5 + _rng.randf_range(0.02, max_y)
		var mat: Material = _shell._mould_mat if i % 2 == 0 else _shell._wet_mat
		_wall_decal(String(w[0]), float(w[1]), float(w[2]), along, y, length, height, 0.008,
			mat, _rng.randf_range(-0.15, 0.15))


func _cracks(walls: Array, count: int, y_min: float, y_max: float) -> void:
	for i in range(count):
		var w: Array = walls[_rng.randi_range(0, walls.size() - 1)]
		var seg_len := _rng.randf_range(0.25, 0.55)
		var along := _rng.randf_range(float(w[3]) + 0.3, float(w[4]) - 0.3)
		var y := _rng.randf_range(y_min, y_max)
		_wall_decal(String(w[0]), float(w[1]), float(w[2]), along, y, 0.016, seg_len, 0.008,
			_shell._dark_mat, _rng.randf_range(-0.4, 0.4))
		_wall_decal(String(w[0]), float(w[1]), float(w[2]),
			along + _rng.randf_range(-0.07, 0.07), y + seg_len * 0.42,
			0.013, seg_len * 0.6, 0.008, _shell._dark_mat, _rng.randf_range(0.25, 0.7))


# ============================================================================
#  Galeria, cambres, màrtirs i entrada
# ============================================================================

func _gallery_wear() -> void:
	var west_wall := ["x", -GALLERY_HALF, 1.0, -8.4, 3.4]
	var west_wall_2 := ["x", -GALLERY_HALF, 1.0, 8.6, 20.0]
	var east_wall := ["x", GALLERY_HALF, -1.0, -8.4, 3.4]
	var east_wall_2 := ["x", GALLERY_HALF, -1.0, 8.6, 20.0]
	var walls := [west_wall, west_wall_2, east_wall, east_wall_2]
	# Regalims de calç i aigua a la franja alta de la galeria (per sobre els nínxols).
	_streak(walls, 18, GalleryH - 1.65, GalleryH - 0.04, 0.68)
	# Regalims més curts que s'escolen per damunt la fila superior de nínxols.
	for i in range(8):
		var w: Array = walls[_rng.randi_range(0, walls.size() - 1)]
		var l := _rng.randf_range(0.25, 0.55)
		_wall_decal(String(w[0]), float(w[1]), float(w[2]),
			_rng.randf_range(float(w[3]) + 0.2, float(w[4]) - 0.2), 3.08 + l * 0.5,
			_rng.randf_range(0.05, 0.11), l, 0.008, _shell._lime_mat)
	_mould_patches(walls, 14, 0.30)
	_cracks(walls, 5, 3.15, GalleryH - 0.8)
	# Humitats a la llosa de la galeria (cara inferior Y = 4,6).
	var ceil_spots := [
		[Vector3(-2.0, GalleryH - 0.012, -5.0), Vector3(1.4, 0.016, 1.6), 0.2],
		[Vector3(1.8, GalleryH - 0.012, -1.2), Vector3(1.1, 0.016, 1.4), -0.3],
		[Vector3(-1.6, GalleryH - 0.012, 6.4), Vector3(1.7, 0.016, 1.2), 0.1],
		[Vector3(1.7, GalleryH - 0.012, 11.5), Vector3(1.0, 0.016, 1.6), 0.4],
		[Vector3(-1.9, GalleryH - 0.012, 16.2), Vector3(1.5, 0.016, 1.3), -0.2],
	]
	for spec in ceil_spots:
		var pos: Vector3 = spec[0]
		_shell.mesh_box(spec[1], pos, _shell._wet_mat, Vector3(0.0, float(spec[2]), 0.0), _root)
		_shell.mesh_box(Vector3(float(spec[1].x) * 0.55, 0.014, float(spec[1].z) * 0.55),
			pos + Vector3(0.25, -0.004, -0.1), _shell._moss_mat, Vector3.ZERO, _root)
	# Regalims de rovell sota els suports de canonades i safates.
	for z in [-4.0, 4.0]:
		_wall_decal("x", GALLERY_HALF, -1.0, float(z) + 0.85, 3.55, 0.07, 1.35, 0.008,
			_shell._rust_wash_mat)
		_wall_decal("x", -GALLERY_HALF, 1.0, float(z) - 0.75, 3.6, 0.06, 1.2, 0.008,
			_shell._rust_wash_mat)


func _chamber_wear(_tag: String, outer_x: float, z_north: float, z_south: float,
		height: float, west_side: bool, _east_side: bool) -> void:
	var side_inward := 1.0 if west_side else -1.0
	var north_wall := ["z", z_north, 1.0, 3.4, float(int(absf(outer_x)))]
	var south_wall := ["z", z_south, -1.0, 3.4, float(int(absf(outer_x)))]
	var outer_wall := ["x", outer_x, side_inward, z_north + 0.3, z_south - 0.3]
	var walls := [north_wall, south_wall, outer_wall]
	_streak(walls, 8, height - 1.35, height - 0.04, 0.6)
	_mould_patches(walls, 8, 0.25)
	_cracks(walls, 3, 3.05, height - 0.6)
	for spec in [
		[Vector3((3.0 + outer_x) * 0.5 + 1.2, height - 0.012, z_north + 2.2), Vector3(1.4, 0.016, 1.2)],
		[Vector3((3.0 + outer_x) * 0.5 - 1.4, height - 0.012, z_south - 2.4), Vector3(1.6, 0.016, 1.1)],
		[Vector3((3.0 + outer_x) * 0.5 + 0.4, height - 0.012, (z_north + z_south) * 0.5), Vector3(1.2, 0.016, 1.5)],
	]:
		_shell.mesh_box(spec[1], spec[0], _shell._wet_mat, Vector3.ZERO, _root)


func _martyrs_wear() -> void:
	var walls := [
		["z", -20.0, 1.0, -7.6, 7.6],
		["x", -8.0, 1.0, -19.6, -8.4],
		["x", 8.0, -1.0, -19.6, -8.4],
	]
	# Grans regalims darrere l'altar i pels laterals.
	_streak(walls, 20, MartyrsH - 1.9, MartyrsH - 0.05, 0.72)
	_mould_patches(walls, 12, 0.35)
	_cracks(walls, 6, 3.1, MartyrsH - 0.7)
	for spec in [
		[Vector3(-4.4, MartyrsH - 0.012, -12.6), Vector3(1.8, 0.016, 1.5)],
		[Vector3(4.2, MartyrsH - 0.012, -15.8), Vector3(1.5, 0.016, 1.7)],
		[Vector3(0.2, MartyrsH - 0.012, -9.6), Vector3(1.4, 0.016, 1.3)],
		[Vector3(-2.8, MartyrsH - 0.012, -18.2), Vector3(1.6, 0.016, 1.2)],
	]:
		_shell.mesh_box(spec[1], spec[0], _shell._wet_mat, Vector3.ZERO, _root)
	# Dues esquerdes grans a la paret del fons, a banda i banda del crucifix.
	_wall_decal("z", -20.0, 1.0, -2.6, 3.9, 0.025, 1.3, 0.008, _shell._dark_mat, 0.18)
	_wall_decal("z", -20.0, 1.0, 2.5, 3.5, 0.022, 1.0, 0.008, _shell._dark_mat, -0.25)


func _entry_wear() -> void:
	var walls := [
		["x", -GALLERY_HALF, 1.0, 20.4, 27.6],
		["x", GALLERY_HALF, -1.0, 20.4, 27.6],
	]
	_streak(walls, 7, EntryH - 1.3, EntryH - 0.05, 0.55)
	_mould_patches(walls, 5, 0.25)
	_cracks(walls, 2, 2.3, EntryH - 0.6)
	_shell.mesh_box(Vector3(1.5, 0.016, 1.2), Vector3(-1.8, EntryH - 0.012, 23.2),
		_shell._wet_mat, Vector3.ZERO, _root)
	_shell.mesh_box(Vector3(1.2, 0.016, 1.4), Vector3(1.9, EntryH - 0.012, 26.0),
		_shell._wet_mat, Vector3.ZERO, _root)


# ============================================================================
#  Terra: molsa, bassals, pedruscall i ossos petits
# ============================================================================

func _floor_wear() -> void:
	# Molsa a les vores de la galeria, cambres i màrtirs.
	var moss_spots := [
		[Vector3(-2.55, 0.0, 2.2), Vector3(0.55, 0.016, 1.6)],
		[Vector3(2.55, 0.0, 7.2), Vector3(0.50, 0.016, 1.9)],
		[Vector3(-2.50, 0.0, 12.4), Vector3(0.45, 0.016, 1.3)],
		[Vector3(2.55, 0.0, 17.0), Vector3(0.55, 0.016, 1.5)],
		[Vector3(-12.6, 0.0, 3.0), Vector3(0.6, 0.016, 1.8)],
		[Vector3(12.6, 0.0, 10.8), Vector3(0.7, 0.016, 1.6)],
		[Vector3(-7.4, 0.0, -19.4), Vector3(1.4, 0.016, 0.65)],
		[Vector3(7.4, 0.0, -8.7), Vector3(0.8, 0.016, 0.55)],
		[Vector3(-7.4, 0.0, -8.7), Vector3(0.9, 0.016, 0.55)],
		[Vector3(2.55, 0.0, 25.0), Vector3(0.5, 0.016, 1.6)],
	]
	for s in moss_spots:
		_shell.mesh_box(s[1], s[0] + Vector3(0.0, 0.014, 0.0), _shell._moss_mat,
			Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)
	# Bassals i fang.
	var puddles := [
		[Vector3(-1.4, 0.0, 10.6), Vector3(1.3, 0.012, 0.8)],
		[Vector3(1.1, 0.0, -1.4), Vector3(1.0, 0.012, 1.1)],
		[Vector3(-0.6, 0.0, 20.8), Vector3(1.5, 0.012, 0.9)],
		[Vector3(0.4, 0.0, 26.0), Vector3(1.1, 0.012, 0.7)],
		[Vector3(-9.5, 0.0, 6.2), Vector3(1.4, 0.012, 0.9)],
		[Vector3(9.8, 0.0, 4.2), Vector3(1.5, 0.012, 1.0)],
		[Vector3(6.8, 0.0, 8.8), Vector3(1.3, 0.012, 0.8)],
		[Vector3(-2.6, 0.0, -13.4), Vector3(1.5, 0.012, 0.9)],
		[Vector3(3.2, 0.0, -8.8), Vector3(1.2, 0.012, 0.8)],
		[Vector3(0.9, 0.0, 5.2), Vector3(0.9, 0.012, 1.2)],
	]
	for p in puddles:
		_shell.mesh_box(p[1], p[0] + Vector3(0.0, 0.012, 0.0), _shell._puddle_mat,
			Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)
	# Engrunes de pedra, formigó i os a les vores.
	var chip_spots: Array = []
	for i in range(24):
		chip_spots.append(Vector3(_rng.randf_range(-2.7, 2.7), 0.0, _rng.randf_range(-7.4, 19.4)))
	for i in range(8):
		chip_spots.append(Vector3(_rng.randf_range(-12.4, -3.6), 0.0, _rng.randf_range(2.6, 8.0)))
		chip_spots.append(Vector3(_rng.randf_range(3.6, 12.4), 0.0, _rng.randf_range(2.6, 11.4)))
	for i in range(8):
		chip_spots.append(Vector3(_rng.randf_range(-7.4, 7.4), 0.0, _rng.randf_range(-19.4, -8.8)))
	for pos in chip_spots:
		var sx := _rng.randf_range(0.06, 0.22)
		var sy := _rng.randf_range(0.025, 0.075)
		var sz := _rng.randf_range(0.05, 0.18)
		var mat: Material = [_shell._concrete_light_mat, _shell._concrete_dark_mat,
			_shell._stone_mat, _shell._wet_mat, _shell._concrete_mat][_rng.randi_range(0, 4)]
		_shell.mesh_box(Vector3(sx, sy, sz), Vector3(pos.x, sy * 0.5 + 0.004, pos.z),
			mat, Vector3(0.0, _rng.randf_range(0.0, TAU), _rng.randf_range(-0.15, 0.15)), _root)


# ============================================================================
#  Cera fosa sota els focus d'espelmes
# ============================================================================

func _wax_drips() -> void:
	var spots := [
		Vector3(-9.3, 0.0, 11.05), Vector3(-6.7, 0.0, 11.05),
		Vector3(-1.35, 0.0, -14.95), Vector3(1.35, 0.0, -14.95),
		Vector3(-4.2, 0.0, -15.1), Vector3(4.2, 0.0, -15.1),
		Vector3(-2.45, 0.0, -7.0), Vector3(2.45, 0.0, -6.0),
		Vector3(-2.45, 0.0, 1.0), Vector3(2.45, 0.0, 2.0),
		Vector3(-2.45, 0.0, 10.0), Vector3(2.45, 0.0, 11.0),
		Vector3(-2.45, 0.0, 17.0), Vector3(2.45, 0.0, 18.0),
		Vector3(6.4, 0.0, 7.0), Vector3(10.9, 0.0, 8.7),
	]
	for i in range(spots.size()):
		var pos: Vector3 = spots[i]
		# Petit bassal de cera i gotes a la vora.
		_shell.mesh_cylinder(0.13 + float(i % 3) * 0.03, 0.012,
			pos + Vector3(_rng.randf_range(-0.12, 0.12), 0.012, _rng.randf_range(-0.1, 0.1)),
			_shell._wax_mat, Vector3.ZERO, _root)
		for k in range(2):
			var off := Vector3(_rng.randf_range(-0.32, 0.32), 0.011, _rng.randf_range(-0.28, 0.28))
			_shell.mesh_box(Vector3(_rng.randf_range(0.04, 0.10), 0.012, _rng.randf_range(0.03, 0.08)),
				pos + off + Vector3(0.0, 0.006, 0.0), _shell._wax_mat,
				Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)
