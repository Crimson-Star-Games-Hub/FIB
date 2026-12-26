class_name CasaRasoShell
extends RefCounted
## Arquitectura Brutalista/Racionalista de l'**interior reutilitzable de les
## cases de El Raso**: formigó vist amb línies d'encofrat, sòcol de pintura
## d'un sol to escrostonat, terrazzo de formigó, llosa amb bigues i serveis
## exposats (conducte, canonades, safata de cables), finestres de marc profund
## d'acer i llums funcionals.
##
## La planta no canvia: X −7,2..+7,2, Z −6,2..+6,2, alçada 3,4, sense parets
## interiors, perquè el testimoni que entra darrere del jugador pugui caminar
## en línia recta fins a ell. Substitueix l'antic estil de fusta i guix daurat
## de `casa_raso_world.gd`.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")

const WALL_H := CasaRasoLayout.FLOOR_H
const X0 := CasaRasoLayout.X0
const X1 := CasaRasoLayout.X1
const Z0 := CasaRasoLayout.Z0
const Z1 := CasaRasoLayout.Z1
const T := CasaRasoLayout.WALL_T
const DOOR_W := CasaRasoLayout.DOOR_W
const DOOR_H := CasaRasoLayout.DOOR_H
const INNER_X0 := X0 + T * 0.5
const INNER_X1 := X1 - T * 0.5
const INNER_Z0 := Z0 + T * 0.5
const INNER_Z1 := Z1 - T * 0.5
const TILE_STEP := 1.0
const TILE_SIZE := 0.97
const TILE_TOP := 0.022
const WAINSCOT_H := 1.05

## Slots segurs per als danys de paret de Blender (allunyats de portes,
## finestres, quadres, rellotge, cistella i mobles alts).
const PEEL_SLOTS := [
	{"pos": Vector3(4.15, 1.55, INNER_Z0 + 0.012), "yaw": 0.0},
	{"pos": Vector3(-5.95, 2.15, INNER_Z1 - 0.012), "yaw": 180.0},
	{"pos": Vector3(INNER_X1 - 0.012, 2.2, 2.45), "yaw": -90.0},
	{"pos": Vector3(INNER_X0 + 0.012, 2.15, 4.4), "yaw": 90.0},
	{"pos": Vector3(0.85, 2.62, INNER_Z0 + 0.012), "yaw": 0.0},
	{"pos": Vector3(5.95, 1.7, INNER_Z1 - 0.012), "yaw": 180.0},
]
const CRACK_SLOTS := [
	{"pos": Vector3(-2.93, 2.45, INNER_Z0 + 0.012), "yaw": 0.0},
	{"pos": Vector3(4.95, 2.15, INNER_Z1 - 0.012), "yaw": 180.0},
	{"pos": Vector3(INNER_X1 - 0.012, 2.35, -4.95), "yaw": -90.0},
	{"pos": Vector3(INNER_X0 + 0.012, 2.2, 4.4), "yaw": 90.0},
	{"pos": Vector3(1.85, 2.55, INNER_Z1 - 0.012), "yaw": 180.0},
]
const BRICK_SLOTS := [
	{"pos": Vector3(-5.95, 1.55, INNER_Z1 - 0.012), "yaw": 180.0},
	{"pos": Vector3(INNER_X1 - 0.012, 1.6, -4.95), "yaw": -90.0},
	{"pos": Vector3(4.15, 1.55, INNER_Z0 + 0.012), "yaw": 0.0},
	{"pos": Vector3(INNER_X0 + 0.012, 1.55, 4.4), "yaw": 90.0},
]
const MOLD_SLOTS := [
	{"pos": Vector3(INNER_X0 + 0.012, 2.95, -5.3), "yaw": 90.0},
	{"pos": Vector3(INNER_X1 - 0.012, 2.95, -5.3), "yaw": -90.0},
	{"pos": Vector3(5.95, 2.95, INNER_Z1 - 0.012), "yaw": 180.0},
	{"pos": Vector3(INNER_X1 - 0.012, 2.9, 5.4), "yaw": -90.0},
]
const RUBBLE_SLOTS := [
	Vector3(-5.5, TILE_TOP, -5.5), Vector3(0.5, TILE_TOP, -5.5),
	Vector3(3.5, TILE_TOP, -5.5), Vector3(1.5, TILE_TOP, -4.5),
	Vector3(-5.5, TILE_TOP, 4.5), Vector3(5.5, TILE_TOP, 4.5),
	Vector3(1.5, TILE_TOP, 4.5),
]

var _world: Node3D
var _house_id: StringName
var _b: CasaRasoBuilder
var _flicker_lights: Array
var _flicker_base: Array
var _rng := RandomNumberGenerator.new()
var _wear_profile: Dictionary
var _wear_level := 0.5
var _house_index := 0


func _init(world: Node3D, house_id: StringName, builder: CasaRasoBuilder,
		flicker_lights: Array, flicker_base: Array) -> void:
	_world = world
	_house_id = house_id
	_b = builder
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_wear_profile = CasaRasoWear.profile(house_id)
	_wear_level = CasaRasoWear.level(house_id)
	_house_index = maxi(0, HouseRegistry.house_ids().find(String(house_id)))
	_rng.seed = 20261219 + int(house_id.hash() & 0xFFFF)


func _mat(name: String) -> Material:
	return _b.mat(name)


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


func _box(size: Vector3, pos: Vector3, mat_name: String, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	return _b.mesh_box(size, pos, _mat(mat_name), rot, parent)


# ============================================================================
#  Terra de terrazzo de formigó
# ============================================================================

func build_floor() -> void:
	var root := _group("Terra")
	# Solera de formigó amb col·lisió a Y=0.
	var slab_size := Vector3(X1 - X0, 0.4, Z1 - Z0)
	_b.solid_box(slab_size, Vector3(0, -0.2, 0), _mat("concrete_dark"), Vector3.ZERO, root)
	var nx := 14
	var nz := 12
	for ix in range(nx):
		for iz in range(nz):
			if (ix * 7 + iz * 13) % 43 == 0:
				continue  # rajola faltant: queda la solera de formigó
			var x := -6.5 + float(ix) * TILE_STEP
			var z := -5.5 + float(iz) * TILE_STEP
			var mat_name := "floor" if ((ix * 3 + iz * 5) % 7) < 4 else "floor_alt"
			var y := 0.011
			var rot := Vector3.ZERO
			if (ix * 5 + iz * 11) % 37 == 0:
				rot = Vector3(deg_to_rad(1.0), deg_to_rad(1.8), deg_to_rad(-0.7))
				y = 0.016
			_box(Vector3(TILE_SIZE, 0.022, TILE_SIZE), Vector3(x, y, z), mat_name, rot, root)
	# Juntes de dilatació i esquerdes fines sobre el paviment.
	for spec in [
		[Vector3(-1.4, 0.024, 2.0), 1.9, 12.0], [Vector3(2.4, 0.024, -2.9), 1.5, -18.0],
		[Vector3(4.6, 0.024, 3.2), 1.2, 7.0], [Vector3(-4.9, 0.024, -4.4), 1.4, -24.0],
	]:
		_box(Vector3(float(spec[1]), 0.006, 0.022), spec[0], "dark",
			Vector3(0, deg_to_rad(float(spec[2])), 0), root)
	# Taques d'humitat i brutícia seca arran de parets (més segons el desgast).
	for spec in [
		[Vector3(-5.9, TILE_TOP + 0.003, 4.8), Vector3(1.3, 0.006, 0.8), 20.0],
		[Vector3(1.1, TILE_TOP + 0.003, -5.4), Vector3(1.6, 0.006, 0.7), -8.0],
		[Vector3(5.9, TILE_TOP + 0.003, -0.2), Vector3(0.9, 0.006, 1.4), 32.0],
	]:
		_box(spec[1], spec[0], "concrete_dark", Vector3(0, deg_to_rad(float(spec[2])), 0), root)
	for i in range(int(round(_wear_level * 5.0))):
		var stain_x := _rng.randf_range(-5.8, 5.8)
		var stain_z := _rng.randf_range(-5.0, 5.0)
		if absf(stain_x) < 1.2 and stain_z > 0.0:
			continue
		_box(Vector3(_rng.randf_range(0.7, 1.5), 0.006, _rng.randf_range(0.5, 1.0)),
			Vector3(stain_x, TILE_TOP + 0.003, stain_z), "concrete_dark",
			Vector3(0, _rng.randf_range(0.0, TAU), 0), root)
		if _wear_profile.get("damp", false) and i % 2 == 0:
			_box(Vector3(0.9, 0.005, 0.55), Vector3(stain_x + 0.4, TILE_TOP + 0.006, stain_z - 0.2),
				"concrete_dark", Vector3(0, _rng.randf_range(0.0, TAU), 0), root)
	# Papers i fulls escampats.
	for i in range(12 + int(round(_wear_level * 6.0))):
		var x := _rng.randf_range(-6.0, 6.0)
		var z := _rng.randf_range(-5.2, 5.2)
		if absf(x) < 0.9 and z > 0.0:
			continue
		_box(Vector3(_rng.randf_range(0.20, 0.29), 0.006, _rng.randf_range(0.28, 0.38)),
			Vector3(x, TILE_TOP + 0.004, z), "paper", Vector3(0, _rng.randf_range(0.0, TAU), 0), root)
	# Desguàs de terra a la cuina.
	_box(Vector3(0.42, 0.012, 0.42), Vector3(-5.7, TILE_TOP + 0.004, -3.1), "steel", Vector3.ZERO, root)
	for i in range(3):
		_box(Vector3(0.34, 0.008, 0.026), Vector3(-5.7, TILE_TOP + 0.012, -3.22 + float(i) * 0.12), "dark", Vector3.ZERO, root)


# ============================================================================
#  Parets de formigó vist, sòcol pintat i pilastres
# ============================================================================

func build_walls() -> void:
	var root := _group("Murs")
	var width := X1 - X0
	var depth := Z1 - Z0
	# Parets exteriors (nord, oest, est).
	_b.solid_box(Vector3(width, WALL_H, T), Vector3(0, WALL_H * 0.5, Z0), _mat("concrete"), Vector3.ZERO, root)
	_b.solid_box(Vector3(T, WALL_H, depth), Vector3(X0, WALL_H * 0.5, 0), _mat("concrete"), Vector3.ZERO, root)
	_b.solid_box(Vector3(T, WALL_H, depth), Vector3(X1, WALL_H * 0.5, 0), _mat("concrete"), Vector3.ZERO, root)
	# Paret sud amb l'obertura de la porta.
	var side_len := (width - DOOR_W) * 0.5
	for sx in [-1.0, 1.0]:
		var x := float(sx) * (DOOR_W * 0.5 + side_len * 0.5)
		_b.solid_box(Vector3(side_len, WALL_H, T), Vector3(x, WALL_H * 0.5, Z1),
			_mat("concrete"), Vector3.ZERO, root)
	_b.solid_box(Vector3(DOOR_W, WALL_H - DOOR_H, T),
		Vector3(0.0, (WALL_H + DOOR_H) * 0.5, Z1), _mat("concrete"), Vector3.ZERO, root)
	# Marc de formigó vist de la porta (brancals, llinda i marxapeu).
	var door_face := INNER_Z1
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.16, DOOR_H + 0.14, 0.18),
			Vector3(float(sx) * (DOOR_W * 0.5 + 0.06), (DOOR_H + 0.14) * 0.5, door_face - 0.02),
			"concrete_dark", Vector3.ZERO, root)
	_box(Vector3(DOOR_W + 0.38, 0.18, 0.18), Vector3(0.0, DOOR_H + 0.10, door_face - 0.02),
		"concrete_dark", Vector3.ZERO, root)
	_box(Vector3(DOOR_W + 0.30, 0.035, 0.20), Vector3(0.0, 0.018, door_face - 0.03),
		"steel", Vector3.ZERO, root)
	# Fons fosc darrere l'escletxa de la porta.
	_box(Vector3(DOOR_W + 0.45, DOOR_H + 0.35, 0.06), Vector3(0.0, (DOOR_H + 0.35) * 0.5, Z1 + T * 0.5 + 0.02),
		"dark", Vector3.ZERO, root)

	# Sòcol de pintura d'un sol to, escrostonat, amb remat d'acer.
	_wainscot_z(INNER_Z0 + 0.018, INNER_X0, INNER_X1, [], 1.0, root)
	_wainscot_z(INNER_Z1 - 0.018, INNER_X0, INNER_X1,
		[Vector2(-DOOR_W * 0.5 - 0.14, DOOR_W * 0.5 + 0.14)], -1.0, root)
	_wainscot_x(INNER_X0 + 0.018, INNER_Z0, INNER_Z1, [], 1.0, root)
	_wainscot_x(INNER_X1 - 0.018, INNER_Z0, INNER_Z1, [], -1.0, root)

	# Pilastres de formigó a les cantonades i dos nervis a mig mur.
	var pil := 0.34
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var px := INNER_X0 + pil * 0.5 if sx < 0 else INNER_X1 - pil * 0.5
			var pz := INNER_Z0 + pil * 0.5 if sz < 0 else INNER_Z1 - pil * 0.5
			# Els cantons sud queden partits per la porta? No: són a la cantonada.
			_box(Vector3(pil, WALL_H, pil), Vector3(px, WALL_H * 0.5, pz), "concrete_dark", Vector3.ZERO, root)
			_box(Vector3(pil + 0.05, 0.16, pil + 0.05), Vector3(px, 0.08, pz), "steel", Vector3.ZERO, root)
	_box(Vector3(0.30, WALL_H, 0.20), Vector3(0.0, WALL_H * 0.5, INNER_Z0 + 0.10), "concrete", Vector3.ZERO, root)
	_box(Vector3(0.20, WALL_H, 0.26), Vector3(INNER_X0 + 0.10, WALL_H * 0.5, 3.0), "concrete", Vector3.ZERO, root)
	_box(Vector3(0.20, WALL_H, 0.26), Vector3(INNER_X1 - 0.10, WALL_H * 0.5, 1.2), "concrete", Vector3.ZERO, root)

	# Línies horitzontals d'encofrat i forats de tirants.
	for y in [1.55, 2.10, 2.65]:
		_box(Vector3(INNER_X1 - INNER_X0 - 0.9, 0.022, 0.014),
			Vector3(0.0, y, INNER_Z0 + 0.010), "concrete_dark", Vector3.ZERO, root)
		_box(Vector3(INNER_X1 - INNER_X0 - 0.9, 0.022, 0.014),
			Vector3(0.0, y, INNER_Z1 - 0.010), "concrete_dark", Vector3.ZERO, root)
		_box(Vector3(0.014, 0.022, INNER_Z1 - INNER_Z0 - 0.9),
			Vector3(INNER_X0 + 0.010, y, 0.0), "concrete_dark", Vector3.ZERO, root)
		_box(Vector3(0.014, 0.022, INNER_Z1 - INNER_Z0 - 0.9),
			Vector3(INNER_X1 - 0.010, y, 0.0), "concrete_dark", Vector3.ZERO, root)
	for ty in [1.82, 2.48]:
		for tx in [-4.8, -3.2, -1.6, 1.6, 3.2, 4.8]:
			_box(Vector3(0.035, 0.035, 0.014), Vector3(tx, ty, INNER_Z0 + 0.010), "concrete_dark", Vector3.ZERO, root)
			_box(Vector3(0.035, 0.035, 0.014), Vector3(tx, ty, INNER_Z1 - 0.010), "concrete_dark", Vector3.ZERO, root)
		for tz in [-4.2, -2.8, -0.6, 0.8, 2.2, 4.4]:
			_box(Vector3(0.014, 0.035, 0.035), Vector3(INNER_X0 + 0.010, ty, tz), "concrete_dark", Vector3.ZERO, root)
			_box(Vector3(0.014, 0.035, 0.035), Vector3(INNER_X1 - 0.010, ty, tz), "concrete_dark", Vector3.ZERO, root)

	# Formigó despellofat, humitats i esquerdes.
	for spec in [
		[Vector3(-5.2, 2.2, INNER_Z0 + 0.012), Vector3(1.5, 0.9, 0.014)],
		[Vector3(4.9, 1.75, INNER_Z0 + 0.012), Vector3(1.2, 0.7, 0.014)],
		[Vector3(INNER_X0 + 0.012, 2.3, -4.6), Vector3(0.014, 1.0, 1.4)],
		[Vector3(INNER_X1 - 0.012, 2.0, 4.9), Vector3(0.014, 0.8, 1.1)],
	]:
		_box(spec[1], spec[0], "concrete_light", Vector3.ZERO, root)
	for spec in [
		[Vector3(-2.2, 2.6, INNER_Z0 + 0.014), Vector3(1.8, 1.2, 0.012)],
		[Vector3(INNER_X1 - 0.014, 2.55, -0.4), Vector3(0.012, 1.3, 1.7)],
		[Vector3(INNER_X0 + 0.014, 1.6, 0.6), Vector3(0.012, 0.9, 1.3)],
	]:
		_box(spec[1], spec[0], "concrete_dark", Vector3.ZERO, root)
	for spec in [
		[Vector3(-3.4, 2.15, INNER_Z0 + 0.020), 0.028, 1.25, 14.0],
		[Vector3(2.3, 2.6, INNER_Z0 + 0.020), 0.024, 0.9, -22.0],
		[Vector3(INNER_X0 + 0.020, 2.1, 1.6), 0.024, 1.1, 9.0],
		[Vector3(INNER_X1 - 0.020, 2.9, -4.9), 0.028, 1.3, -12.0],
	]:
		var is_x_wall := absf(spec[0].x) > 6.9
		if is_x_wall:
			_box(Vector3(0.014, float(spec[2]), float(spec[1])), spec[0], "dark",
				Vector3(deg_to_rad(float(spec[3])), 0, 0), root)
		else:
			_box(Vector3(float(spec[1]), float(spec[2]), 0.014), spec[0], "dark",
				Vector3(0, 0, deg_to_rad(float(spec[3]))), root)


func _wainscot_z(z: float, x0: float, x1: float, gaps: Array, inward: float, parent: Node3D) -> void:
	for seg in MeshFactory.segments_outside(x0, x1, gaps):
		var length := seg.y - seg.x
		if length <= 0.05:
			continue
		var mid := (seg.x + seg.y) * 0.5
		_box(Vector3(length, WAINSCOT_H, 0.026), Vector3(mid, WAINSCOT_H * 0.5, z), "accent", Vector3.ZERO, parent)
		_box(Vector3(length, 0.045, 0.045), Vector3(mid, WAINSCOT_H + 0.02, z + inward * 0.012), "steel", Vector3.ZERO, parent)
		var chips := maxi(1, int(length / lerpf(2.6, 1.0, _wear_level)))
		for c in range(chips):
			var cx := seg.x + (float(c) + 0.5) * length / float(chips)
			var cw := (0.38 + 0.14 * float(c % 2)) * (0.85 + _wear_level * 0.45)
			var ch := (0.26 + 0.10 * float((c + 1) % 2)) * (0.85 + _wear_level * 0.5)
			var cy := clampf(0.42 + 0.12 * float(c % 2) + (_rng.randf_range(-0.12, 0.12) * _wear_level), 0.2, WAINSCOT_H - 0.15)
			_box(Vector3(cw, ch, 0.014), Vector3(clampf(cx, seg.x + cw * 0.5, seg.y - cw * 0.5), cy, z + inward * 0.014),
				"concrete_light", Vector3.ZERO, parent)
			# Segona escrostonada més petita en cases molt gastades.
			if _wear_level > 0.65 and c % 2 == 0:
				var sx2 := clampf(cx + cw * 0.45, seg.x + 0.15, seg.y - 0.15)
				_box(Vector3(0.20 + _wear_level * 0.12, 0.16 + _wear_level * 0.1, 0.014),
					Vector3(sx2, 0.26 + 0.14 * float((c + 1) % 2), z + inward * 0.016),
					"concrete", Vector3.ZERO, parent)


func _wainscot_x(x: float, z0: float, z1: float, gaps: Array, inward: float, parent: Node3D) -> void:
	for seg in MeshFactory.segments_outside(z0, z1, gaps):
		var length := seg.y - seg.x
		if length <= 0.05:
			continue
		var mid := (seg.x + seg.y) * 0.5
		_box(Vector3(0.026, WAINSCOT_H, length), Vector3(x, WAINSCOT_H * 0.5, mid), "accent", Vector3.ZERO, parent)
		_box(Vector3(0.045, 0.045, length), Vector3(x + inward * 0.012, WAINSCOT_H + 0.02, mid), "steel", Vector3.ZERO, parent)
		var chips := maxi(1, int(length / lerpf(2.7, 1.1, _wear_level)))
		for c in range(chips):
			var cz := seg.x + (float(c) + 0.5) * length / float(chips)
			var cw := (0.38 + 0.14 * float(c % 2)) * (0.85 + _wear_level * 0.45)
			var ch := (0.26 + 0.10 * float((c + 1) % 2)) * (0.85 + _wear_level * 0.5)
			var cy := clampf(0.42 + 0.12 * float(c % 2) + (_rng.randf_range(-0.12, 0.12) * _wear_level), 0.2, WAINSCOT_H - 0.15)
			_box(Vector3(0.014, ch, cw), Vector3(x + inward * 0.014, cy, clampf(cz, seg.x + cw * 0.5, seg.y - cw * 0.5)),
				"concrete_light", Vector3.ZERO, parent)
			if _wear_level > 0.65 and c % 2 == 0:
				var sz2 := clampf(cz + cw * 0.45, seg.x + 0.15, seg.y - 0.15)
				_box(Vector3(0.014, 0.16 + _wear_level * 0.1, 0.20 + _wear_level * 0.12),
					Vector3(x + inward * 0.016, 0.26 + 0.14 * float((c + 1) % 2), sz2),
					"concrete", Vector3.ZERO, parent)


# ============================================================================
#  Sostre amb bigues i serveis exposats
# ============================================================================

func build_ceiling() -> void:
	var root := _group("Sostre")
	_box(Vector3(X1 - X0, 0.35, Z1 - Z0), Vector3(0, WALL_H + 0.175, 0), "ceiling", Vector3.ZERO, root)
	# Bigues de formigó encreuades.
	for z in [-4.4, -1.5, 1.4, 4.3]:
		_box(Vector3(X1 - X0 - 0.2, 0.24, 0.28), Vector3(0, WALL_H - 0.12, z), "concrete", Vector3.ZERO, root)
	_box(Vector3(0.26, 0.18, Z1 - Z0 - 0.2), Vector3(0, WALL_H - 0.09, 0), "concrete_dark", Vector3.ZERO, root)
	# Conducte rectangular d'acer galvanitzat amb juntes i tirants.
	var duct_x := 2.7
	_box(Vector3(0.62, 0.28, 10.8), Vector3(duct_x, WALL_H - 0.38, 0.0), "steel", Vector3.ZERO, root)
	for i in range(6):
		var z := -4.5 + float(i) * 1.8
		_box(Vector3(0.68, 0.32, 0.045), Vector3(duct_x, WALL_H - 0.38, z), "steel", Vector3.ZERO, root)
		_box(Vector3(0.035, 0.36, 0.035), Vector3(duct_x, WALL_H - 0.18, z), "concrete_dark", Vector3.ZERO, root)
	# Canonada oxidada i clips.
	var pipe_x := -5.75
	_b.mesh_cylinder(0.055, 11.6, Vector3(pipe_x, WALL_H - 0.27, 0.0), _mat("rust"),
		Vector3(PI * 0.5, 0, 0), root)
	for z in [-4.8, -2.4, 0.0, 2.4, 4.8]:
		_box(Vector3(0.22, 0.045, 0.05), Vector3(pipe_x, WALL_H - 0.27, z), "steel", Vector3.ZERO, root)
		_box(Vector3(0.035, 0.26, 0.035), Vector3(pipe_x, WALL_H - 0.13, z), "steel", Vector3.ZERO, root)
	# Safata de cables i cables.
	var tray_z := 0.15
	var tray_cx := -1.1
	_box(Vector3(8.2, 0.05, 0.32), Vector3(tray_cx, WALL_H - 0.31, tray_z), "steel", Vector3.ZERO, root)
	for x in [-4.8, -2.4, 0.0, 2.4]:
		_box(Vector3(0.035, 0.34, 0.035), Vector3(x, WALL_H - 0.16, tray_z), "steel", Vector3.ZERO, root)
	for dz in [-0.09, 0.0, 0.09]:
		_b.mesh_cylinder(0.017, 8.0, Vector3(tray_cx, WALL_H - 0.295, tray_z + dz),
			_mat("dark" if dz != 0.0 else "rust"), Vector3(0, 0, PI * 0.5), root)
	# Reixes de ventilació, taques d'humitat i guix caigut.
	for pos in [Vector3(-2.4, WALL_H - 0.018, 4.9), Vector3(4.9, WALL_H - 0.018, -3.6)]:
		_box(Vector3(0.55, 0.035, 0.55), pos, "steel", Vector3.ZERO, root)
		for i in range(4):
			_box(Vector3(0.45, 0.012, 0.03), pos + Vector3(0, -0.022, -0.18 + float(i) * 0.12),
				"dark", Vector3.ZERO, root)
	for spec in [
		[Vector3(-4.2, WALL_H - 0.008, -3.2), Vector3(1.8, 0.016, 1.3), 12.0],
		[Vector3(4.3, WALL_H - 0.008, 3.0), Vector3(1.2, 0.016, 1.9), -18.0],
	]:
		_box(spec[1], spec[0], "concrete_dark", Vector3(0, deg_to_rad(float(spec[2])), 0), root)
	_box(Vector3(1.4, 0.018, 0.8), Vector3(-1.0, WALL_H - 0.010, -4.9), "concrete_light",
		Vector3(0, deg_to_rad(8.0), 0), root)


# ============================================================================
#  Finestres racionalistes de marc profund
# ============================================================================

func build_windows() -> void:
	var root := _group("Finestres")
	_window(Vector3(INNER_X0 + 0.012, 1.78, 1.7), PI * 0.5, 1.55, 1.2, _wear_level >= 0.75, root)
	_window(Vector3(INNER_X1 - 0.012, 1.78, -2.6), -PI * 0.5, 1.55, 1.2, true, root)
	_window(Vector3(5.35, 2.42, INNER_Z0 + 0.012), 0.0, 1.70, 0.55, false, root)


# ============================================================================
#  Danys de paret i runa de Blender segons el perfil de desgast de la casa
# ============================================================================

func build_damage() -> void:
	var root := _group("Danys")
	var peels := int(_wear_profile.get("peels", 0))
	for i in range(peels):
		var slot: Dictionary = PEEL_SLOTS[(i + _house_index) % PEEL_SLOTS.size()]
		MANSION_ASSETS.spawn_casa(root, "wall_peel", slot["pos"], float(slot["yaw"]))
	var cracks := int(_wear_profile.get("cracks", 0))
	for i in range(cracks):
		var slot: Dictionary = CRACK_SLOTS[(i + _house_index + 2) % CRACK_SLOTS.size()]
		MANSION_ASSETS.spawn_casa(root, "wall_crack", slot["pos"], float(slot["yaw"]))
	var bricks := int(_wear_profile.get("bricks", 0))
	for i in range(bricks):
		var slot: Dictionary = BRICK_SLOTS[(i + _house_index) % BRICK_SLOTS.size()]
		MANSION_ASSETS.spawn_casa(root, "wall_brick", slot["pos"], float(slot["yaw"]))
	var molds := int(_wear_profile.get("molds", 0))
	for i in range(molds):
		var slot: Dictionary = MOLD_SLOTS[(i + _house_index) % MOLD_SLOTS.size()]
		MANSION_ASSETS.spawn_casa(root, "wall_mold", slot["pos"], float(slot["yaw"]))
	var rubble := int(_wear_profile.get("rubble", 0))
	for i in range(rubble):
		var pos: Vector3 = RUBBLE_SLOTS[(i * 2 + _house_index) % RUBBLE_SLOTS.size()]
		var yaw := float((_house_index * 47 + i * 73) % 360)
		MANSION_ASSETS.spawn_casa(root, "plaster_rubble", pos, yaw)
	if bool(_wear_profile.get("bottle_broken", false)):
		MANSION_ASSETS.spawn_casa(root, "bottle_broken", Vector3(-5.5, TILE_TOP, -1.5), 40.0)


func _window(pos: Vector3, yaw: float, w: float, h: float, boarded: bool, parent: Node3D) -> void:
	var win := Node3D.new()
	win.position = pos
	win.rotation.y = yaw
	parent.add_child(win)
	# Marc de formigó prefabricat: llinda, ampit i brancals.
	_box(Vector3(w + 0.36, 0.18, 0.16), Vector3(0, h * 0.5 + 0.09, 0.05), "concrete_dark", Vector3.ZERO, win)
	_box(Vector3(w + 0.46, 0.13, 0.26), Vector3(0, -h * 0.5 - 0.065, 0.10), "concrete_light", Vector3.ZERO, win)
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.18, h + 0.18, 0.16), Vector3(float(sx) * (w * 0.5 + 0.09), 0, 0.05),
			"concrete_dark", Vector3.ZERO, win)
	# Perfils i muntants d'acer.
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.055, h, 0.07), Vector3(float(sx) * (w * 0.5 - 0.028), 0, 0.035),
			"steel", Vector3.ZERO, win)
	for sy in [-1.0, 1.0]:
		_box(Vector3(w, 0.055, 0.07), Vector3(0, float(sy) * (h * 0.5 - 0.028), 0.035),
			"steel", Vector3.ZERO, win)
	_box(Vector3(0.045, h, 0.065), Vector3(0, 0, 0.035), "steel", Vector3.ZERO, win)
	if h > 0.8:
		_box(Vector3(w, 0.045, 0.065), Vector3(0, 0.08, 0.035), "steel", Vector3.ZERO, win)
	# Vidre brut fosc.
	_box(Vector3(w - 0.09, h - 0.09, 0.02), Vector3(0, 0, 0.026), "glass", Vector3.ZERO, win)
	if boarded:
		_box(Vector3(w + 0.12, 0.20, 0.045), Vector3(0, 0.22, 0.10), "plywood",
			Vector3(0, 0, deg_to_rad(-8.0)), win)
		_box(Vector3(w + 0.12, 0.18, 0.045), Vector3(0, -0.28, 0.10), "plywood",
			Vector3(0, 0, deg_to_rad(6.0)), win)


# ============================================================================
#  Detalls de paret: instal·lacions, radiador, penja-robes
# ============================================================================

func build_wall_details() -> void:
	var root := _group("Detalls de paret")
	# Conducte encastat a la paret nord (sobre la cuina) i caixa de fusibles al sud.
	_box(Vector3(4.4, 0.05, 0.05), Vector3(-4.3, 2.85, INNER_Z0 + 0.04), "rust", Vector3.ZERO, root)
	for cx in [-5.8, -4.6, -3.4, -2.2]:
		_box(Vector3(0.06, 0.10, 0.07), Vector3(cx, 2.85, INNER_Z0 + 0.04), "steel", Vector3.ZERO, root)
	_box(Vector3(0.42, 0.55, 0.13), Vector3(2.65, 1.62, INNER_Z1 - 0.075), "concrete_dark", Vector3.ZERO, root)
	_box(Vector3(0.34, 0.14, 0.02), Vector3(2.65, 1.74, INNER_Z1 - 0.148), "steel", Vector3.ZERO, root)
	for i in range(3):
		_box(Vector3(0.045, 0.11, 0.03), Vector3(2.53 + float(i) * 0.12, 1.48, INNER_Z1 - 0.155), "dark", Vector3.ZERO, root)
	_box(Vector3(0.045, 1.55, 0.045), Vector3(2.84, 2.68, INNER_Z1 - 0.045), "steel", Vector3.ZERO, root)
	_box(Vector3(0.045, 0.045, 2.1), Vector3(2.84, 3.08, INNER_Z1 - 0.045), "steel", Vector3.ZERO, root)
	# Radiador de ferro a la paret sud, a l'esquerra de la porta.
	var rad_x := -2.7
	var rad_z := INNER_Z1 - 0.11
	for i in range(8):
		_box(Vector3(0.06, 0.58, 0.11), Vector3(rad_x - 0.35 + float(i) * 0.10, 0.55, rad_z),
			"steel", Vector3.ZERO, root)
	_box(Vector3(0.95, 0.06, 0.07), Vector3(rad_x, 0.85, rad_z), "steel", Vector3.ZERO, root)
	_box(Vector3(0.95, 0.06, 0.07), Vector3(rad_x, 0.25, rad_z), "steel", Vector3.ZERO, root)
	_box(Vector3(0.07, 0.50, 0.07), Vector3(rad_x - 0.46, 0.40, rad_z), "rust", Vector3.ZERO, root)
	_box(Vector3(0.07, 0.50, 0.07), Vector3(rad_x + 0.46, 0.40, rad_z), "rust", Vector3.ZERO, root)
	# Penja-robes d'acer a la paret est, prop de la porta.
	var hook_z := 5.1
	_box(Vector3(0.035, 0.14, 0.92), Vector3(INNER_X1 - 0.0175, 1.72, hook_z), "plywood", Vector3.ZERO, root)
	for i in range(4):
		var hz := hook_z - 0.33 + float(i) * 0.22
		_box(Vector3(0.11, 0.035, 0.035), Vector3(INNER_X1 - 0.11, 1.70, hz), "steel", Vector3.ZERO, root)
		_box(Vector3(0.035, 0.09, 0.035), Vector3(INNER_X1 - 0.16, 1.75, hz), "steel", Vector3.ZERO, root)
	# Presa de corrent i interruptor d'acer prop de la porta.
	_box(Vector3(0.12, 0.18, 0.035), Vector3(1.35, 1.30, INNER_Z1 - 0.04), "concrete_light", Vector3.ZERO, root)
	_box(Vector3(0.055, 0.075, 0.02), Vector3(1.35, 1.32, INNER_Z1 - 0.065), "dark", Vector3.ZERO, root)


# ============================================================================
#  Il·luminació: llumers industrials i llum freda de finestres
# ============================================================================

func build_lights() -> void:
	var root := _group("Llums")
	# Penjant del menjador (opus blanc amb cúpula d'acer).
	var pendant_pos := Vector3(-1.0, 2.95, 2.6)
	_b.mesh_cylinder(0.02, 0.45, Vector3(pendant_pos.x, 3.18, pendant_pos.z), _mat("steel"), Vector3.ZERO, root)
	_b.mesh_cylinder(0.19, 0.15, Vector3(pendant_pos.x, 2.98, pendant_pos.z), _mat("steel"), Vector3.ZERO, root)
	_b.mesh_cylinder(0.155, 0.035, Vector3(pendant_pos.x, 2.90, pendant_pos.z), _mat("lamp"), Vector3.ZERO, root)
	_add_light(pendant_pos, Color(1.0, 0.76, 0.52), 2.7, 9.5, root, false)
	# Fluorescent lineal de la cuina (intermitent).
	var kitchen_pos := Vector3(-3.9, 3.12, -2.5)
	_box(Vector3(1.35, 0.075, 0.19), kitchen_pos + Vector3(0, 0.05, 0), "steel", Vector3.ZERO, root)
	_box(Vector3(1.22, 0.03, 0.085), kitchen_pos + Vector3(0, 0.005, 0), "lamp_cool", Vector3.ZERO, root)
	for sx in [-0.55, 0.55]:
		_box(Vector3(0.03, 0.26, 0.03), Vector3(kitchen_pos.x + sx, 3.27, kitchen_pos.z), "steel", Vector3.ZERO, root)
	_add_light(kitchen_pos, Color(0.80, 0.90, 0.86), 2.0, 8.5, root, true)
	# Plafó rodó de l'habitació.
	var bed_pos := Vector3(4.5, 3.31, -3.5)
	_b.mesh_cylinder(0.21, 0.075, bed_pos + Vector3(0, 0.06, 0), _mat("steel"), Vector3.ZERO, root)
	_b.mesh_cylinder(0.17, 0.035, bed_pos + Vector3(0, 0.02, 0), _mat("lamp"), Vector3.ZERO, root)
	_add_light(bed_pos + Vector3(0, -0.2, 0), Color(1.0, 0.79, 0.56), 2.2, 8.5, root, false)
	# Llum freda que entra per les finestres.
	_add_light(Vector3(INNER_X0 + 1.0, 1.9, 1.7), Color(0.62, 0.74, 0.92), 0.7, 5.5, root, false)
	_add_light(Vector3(INNER_X1 - 1.0, 1.9, -2.6), Color(0.62, 0.74, 0.92), 0.6, 5.0, root, false)
	_add_light(Vector3(5.35, 2.3, INNER_Z0 + 1.0), Color(0.62, 0.74, 0.92), 0.45, 4.5, root, false)


func _add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node3D, flicker: bool) -> OmniLight3D:
	var light := _b.add_light(pos, color, energy, light_range, parent, flicker)
	_flicker_lights.append_array(_b.flicker_lights)
	_flicker_base.append_array(_b.flicker_base)
	_b.flicker_lights.clear()
	_b.flicker_base.clear()
	return light
