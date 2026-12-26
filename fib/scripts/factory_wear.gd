class_name FactoryWear
extends RefCounted
## Segona passada de **desgast i brutícia** de les tres fàbriques bessones:
## pintura verda escrostonada amb enguixat vist, regalims de rovell sota
## finestres i forats de tirant, humitats i floridura, tolls d'oli, vidres
## trencats a terra, engrunes de maó i, segons el tema, gel a la cambra freda,
## sutge i oli a la forja/premsa i tints i retalls tèxtils. Tot són decals i
## peces primes PBR (no generen col·lisió) per sobre de `FactoryShell`.

const WALL_T := FactoryLayout.WALL_T
const X_HALF := FactoryLayout.X_HALF
const Z_HALF := FactoryLayout.Z_HALF
const INNER_X := FactoryLayout.INNER_X
const INNER_Z := FactoryLayout.INNER_Z
const SERVICE_Z := FactoryLayout.SERVICE_Z
const OFFICE_X := FactoryLayout.OFFICE_X
const VESTIDOR_X := FactoryLayout.VESTIDOR_X

const THEME_SEEDS := {"conserves": 2101, "hierros": 2102, "textiles": 2103}

var _b: FactoryBuilder
var _theme: String
var _rng := RandomNumberGenerator.new()
var _root: Node3D
var _walls: Array = []
var _placed_decals: Array = []


func _init(builder: FactoryBuilder, theme: String) -> void:
	_b = builder
	_theme = theme
	_rng.seed = int(THEME_SEEDS.get(theme, 2100))


func build(parent: Node3D) -> void:
	_root = Node3D.new()
	_root.name = "Desgast"
	parent.add_child(_root)
	_build_wall_list()
	_paint_chips()
	_rust_streaks()
	_wall_damp_and_cracks()
	_ceiling_damp()
	_floor_stains()
	_glass_shards()
	_debris_chips()
	_theme_wear()


# ============================================================================
#  Definició de cares de paret (coordenada, normal cap a l'interior i trams)
# ============================================================================

func _build_wall_list() -> void:
	var west_face := -INNER_X
	var east_face := INNER_X
	var south_face := Z_HALF - WALL_T * 0.5
	var north_face := -Z_HALF + WALL_T * 0.5
	var hall_service_face := SERVICE_Z + WALL_T * 0.5
	var room_service_face := SERVICE_Z - WALL_T * 0.5
	var full_x := [Vector2(-INNER_X, INNER_X)]
	var full_z := [Vector2(-INNER_Z, INNER_Z)]
	var door_half := FactoryLayout.INNER_DOOR_W * 0.5 + 0.16
	var dock_half := FactoryLayout.DOCK_W * 0.5 + 0.20
	var hall_service_segs := [
		Vector2(-14.75, FactoryLayout.OFFICE_DOOR_X - door_half),
		Vector2(FactoryLayout.OFFICE_DOOR_X + door_half, FactoryLayout.VESTIDOR_DOOR_X - door_half),
		Vector2(FactoryLayout.VESTIDOR_DOOR_X + door_half, -dock_half),
		Vector2(dock_half, FactoryLayout.TECH_DOOR_X - door_half),
		Vector2(FactoryLayout.TECH_DOOR_X + door_half, 14.75),
	]
	var office_south_segs := [Vector2(-14.75, FactoryLayout.OFFICE_DOOR_X - door_half),
		Vector2(FactoryLayout.OFFICE_DOOR_X + door_half, OFFICE_X - 0.25)]
	var vest_south_segs := [Vector2(OFFICE_X + 0.25, FactoryLayout.VESTIDOR_DOOR_X - door_half),
		Vector2(FactoryLayout.VESTIDOR_DOOR_X + door_half, VESTIDOR_X - 0.25)]
	_walls = [
		{"name": "est", "axis": "x", "face": east_face, "inward": -1.0, "segs": full_z, "height": 10.0, "wainscot": true},
		{"name": "oest", "axis": "x", "face": west_face, "inward": 1.0, "segs": full_z, "height": 10.0, "wainscot": true},
		{"name": "sud", "axis": "z", "face": south_face, "inward": -1.0, "segs": full_x, "height": 10.0, "wainscot": true},
		{"name": "serveis_nau", "axis": "z", "face": hall_service_face, "inward": 1.0, "segs": hall_service_segs, "height": 10.0, "wainscot": true},
		{"name": "oficina_oest", "axis": "x", "face": west_face, "inward": 1.0, "segs": [Vector2(-9.75, -5.25)], "height": 3.6, "wainscot": false},
		{"name": "oficina_nord", "axis": "z", "face": north_face, "inward": 1.0, "segs": [Vector2(-14.75, OFFICE_X - 0.25)], "height": 3.6, "wainscot": false},
		{"name": "oficina_est", "axis": "x", "face": OFFICE_X + 0.25, "inward": -1.0, "segs": [Vector2(-9.75, -5.25)], "height": 3.6, "wainscot": false},
		{"name": "oficina_sud", "axis": "z", "face": room_service_face, "inward": -1.0, "segs": office_south_segs, "height": 3.6, "wainscot": false},
		{"name": "vestidor_oest", "axis": "x", "face": OFFICE_X - 0.25, "inward": 1.0, "segs": [Vector2(-9.75, -5.25)], "height": 3.6, "wainscot": false},
		{"name": "vestidor_nord", "axis": "z", "face": north_face, "inward": 1.0, "segs": [Vector2(OFFICE_X + 0.25, VESTIDOR_X - 0.25)], "height": 3.6, "wainscot": false},
		{"name": "vestidor_est", "axis": "x", "face": VESTIDOR_X - 0.25, "inward": -1.0, "segs": [Vector2(-9.75, -5.25)], "height": 3.6, "wainscot": false},
		{"name": "vestidor_sud", "axis": "z", "face": room_service_face, "inward": -1.0, "segs": vest_south_segs, "height": 3.6, "wainscot": false},
	]


func _wall_by_name(wall_name: String) -> Dictionary:
	for w in _walls:
		if String(w["name"]) == wall_name:
			return w
	return {}


func _pick_along(wall: Dictionary, margin: float) -> float:
	var segs: Array = wall["segs"]
	var seg: Vector2 = segs[_rng.randi_range(0, segs.size() - 1)]
	var lo: float = seg.x + margin
	var hi: float = seg.y - margin
	if hi <= lo:
		return (seg.x + seg.y) * 0.5
	return _rng.randf_range(lo, hi)


## Col·loca un decal pla sobre una cara de paret. `surface_off` separa la base
## del pla de paret (0 = formigó, 0.04 = pintura del sòcol).
func _decal(wall: Dictionary, along: float, y: float, length: float, height: float,
		thickness: float, mat_name: String, surface_off := 0.0, rot_along := 0.0) -> void:
	if wall.is_empty():
		return
	var face: float = float(wall["face"])
	var inward: float = float(wall["inward"])
	var base := face + inward * surface_off
	var front := base + inward * (thickness - 0.003)
	var ca := absf(cos(rot_along))
	var sa := absf(sin(rot_along))
	var half_u := ca * length * 0.5 + sa * height * 0.5 + 0.008
	var half_v := sa * length * 0.5 + ca * height * 0.5 + 0.008
	var wname := String(wall["name"])
	for d in _placed_decals:
		if String(d["wall"]) != wname:
			continue
		if absf(float(d["u"]) - along) < half_u + float(d["hu"]) \
				and absf(float(d["v"]) - y) < half_v + float(d["hv"]):
			return
	_placed_decals.append({
		"wall": wname, "front": front, "u": along, "v": y,
		"hu": half_u, "hv": half_v,
	})
	var c := base + inward * (thickness * 0.5 - 0.003)
	var mat: Material = _b.mat(mat_name)
	if String(wall["axis"]) == "x":
		_b.mesh_box(Vector3(thickness, height, length), Vector3(c, y, along), mat,
			Vector3(rot_along, 0.0, 0.0), _root)
	else:
		_b.mesh_box(Vector3(length, height, thickness), Vector3(along, y, c), mat,
			Vector3(0.0, 0.0, rot_along), _root)


# ============================================================================
#  Pintura verda escrostonada amb enguixat/maó vist i estelles penjant
# ============================================================================

func _paint_chips() -> void:
	for w in _walls:
		if not bool(w["wainscot"]):
			continue
		for i in range(7):
			var length := _rng.randf_range(0.16, 0.52)
			var height := _rng.randf_range(0.12, 0.34)
			var along := _pick_along(w, length * 0.5 + 0.12)
			var y := _rng.randf_range(0.08 + height * 0.5, 1.10 - height * 0.5)
			var under: String = "bare_plaster" if i % 3 != 0 else ("brick" if i % 3 == 1 else "concrete")
			_decal(w, along, y, length, height, 0.008, under, 0.04, _rng.randf_range(-0.10, 0.10))
			# Estella de pintura que encara s'aguanta en una vora.
			var sl := length * _rng.randf_range(0.35, 0.65)
			var sh := height * _rng.randf_range(0.32, 0.58)
			_decal(w, along + length * _rng.randf_range(-0.24, 0.24),
				y + height * _rng.randf_range(-0.25, 0.25), sl, sh, 0.006,
				"chipped_green", 0.046, _rng.randf_range(-0.28, 0.28))


# ============================================================================
#  Regalims de rovell i humitats baixes
# ============================================================================

func _rust_streaks() -> void:
	for w in _walls:
		if bool(w["wainscot"]):
			for i in range(6):
				var sw := _rng.randf_range(0.035, 0.085)
				var sh := _rng.randf_range(0.35, 1.35)
				var along := _pick_along(w, sw + 0.1)
				var y := _rng.randf_range(1.55 + sh * 0.5, minf(7.4, float(w["height"]) - 0.5 - sh * 0.5))
				_decal(w, along, y, sw, sh, 0.008, "rust_wash", 0.0)
				# Regalim fi que s'allarga cap avall.
				var tail := _rng.randf_range(0.25, 0.65)
				_decal(w, along + _rng.randf_range(-0.02, 0.02), y - sh * 0.5 - tail * 0.35,
					sw * 0.45, tail, 0.007, "rust_wash", 0.0)
		else:
			for i in range(2):
				var sw2 := _rng.randf_range(0.03, 0.06)
				var sh2 := _rng.randf_range(0.25, 0.7)
				var along2 := _pick_along(w, sh2 + 0.1)
				var y2 := _rng.randf_range(1.4 + sh2 * 0.5, 3.2 - sh2 * 0.5)
				_decal(w, along2, y2, sw2, sh2, 0.008, "rust_wash", 0.0)
	# Regalims sota les finestres altes (sud, est i oest).
	var south := _wall_by_name("sud")
	var east := _wall_by_name("est")
	var west := _wall_by_name("oest")
	for x in [-8.0, 0.0, 8.0]:
		for k in range(2):
			var l := _rng.randf_range(0.7, 1.6)
			_decal(south, float(x) + _rng.randf_range(-1.1, 1.1), 6.94 - l * 0.5,
				_rng.randf_range(0.04, 0.08), l, 0.008, "rust_wash", 0.0)
	for z in [-0.5, 4.8]:
		for k in range(2):
			var l2 := _rng.randf_range(0.6, 1.4)
			_decal(east, float(z) + _rng.randf_range(-1.0, 1.0), 6.66 - l2 * 0.5,
				_rng.randf_range(0.04, 0.08), l2, 0.008, "rust_wash", 0.0)
			_decal(west, float(z) + _rng.randf_range(-1.0, 1.0), 6.66 - l2 * 0.5,
				_rng.randf_range(0.04, 0.08), l2, 0.008, "rust_wash", 0.0)


func _wall_damp_and_cracks() -> void:
	for w in _walls:
		var wainscot := bool(w["wainscot"])
		var base_off := 0.041 if wainscot else 0.0
		var count := 4 if wainscot else 3
		for i in range(count):
			var length := _rng.randf_range(0.30, 0.85)
			var height := _rng.randf_range(0.16, 0.42)
			var along := _pick_along(w, length * 0.5 + 0.08)
			var y := height * 0.5 + _rng.randf_range(0.04, 0.32)
			var m: String = "mould" if i % 2 == 0 else "damp_dark"
			_decal(w, along, y, length, height, 0.008, m, base_off,
				_rng.randf_range(-0.12, 0.12))
		if not wainscot:
			# Guix despellofat i algunes esquerdes a l'oficina i al vestidor.
			for i in range(2):
				var l := _rng.randf_range(0.14, 0.32)
				var h := _rng.randf_range(0.12, 0.30)
				var along2 := _pick_along(w, l * 0.5 + 0.1)
				var y2 := _rng.randf_range(0.5, float(w["height"]) - 0.6)
				_decal(w, along2, y2, l, h, 0.007, "bare_plaster", 0.0,
					_rng.randf_range(-0.2, 0.2))
	# Esquerdes fines a les parets de la nau.
	var crack_walls := ["est", "oest", "sud", "serveis_nau"]
	for id in crack_walls:
		var w := _wall_by_name(String(id))
		for i in range(2):
			var seg_len := _rng.randf_range(0.28, 0.6)
			var along := _pick_along(w, seg_len * 0.5 + 0.2)
			var y := _rng.randf_range(1.7, 5.8)
			_decal(w, along, y, 0.018, seg_len, 0.008, "dark", 0.0,
				_rng.randf_range(-0.35, 0.35))
			_decal(w, along + _rng.randf_range(-0.08, 0.08), y + seg_len * 0.42,
				0.014, seg_len * 0.55, 0.008, "dark", 0.0,
				_rng.randf_range(0.2, 0.65))


# ============================================================================
#  Humitats als sostres tècnics de la franja de serveis (Y = 3,6)
# ============================================================================

func _ceiling_damp() -> void:
	var spots := [
		[Vector3(-12.6, 3.589, -8.4), Vector3(1.5, 0.02, 1.1), "damp_dark"],
		[Vector3(-10.3, 3.589, -6.2), Vector3(0.9, 0.02, 0.8), "mould"],
		[Vector3(-7.4, 3.589, -6.4), Vector3(1.2, 0.02, 0.9), "damp_dark"],
		[Vector3(-5.3, 3.589, -8.5), Vector3(0.8, 0.02, 1.0), "mould"],
		[Vector3(6.2, 3.589, -6.3), Vector3(1.1, 0.02, 0.8), "damp_dark"],
		[Vector3(12.6, 3.589, -8.6), Vector3(1.4, 0.02, 0.9), "mould"],
		[Vector3(13.8, 3.589, -6.1), Vector3(0.8, 0.02, 0.7), "damp_dark"],
	]
	for spec in spots:
		_b.mesh_box(spec[1], spec[0], _b.mat(String(spec[2])), Vector3.ZERO, _root)


# ============================================================================
#  Tolls, vidres trencats i engrunes
# ============================================================================

func _floor_stains() -> void:
	var stains := [
		[Vector3(-11.6, 0, 0.2), Vector3(1.5, 0.012, 0.9), "oil_stain", 0.3],
		[Vector3(-7.8, 0, 1.3), Vector3(1.1, 0.012, 0.8), "puddle", -0.2],
		[Vector3(9.2, 0, 0.4), Vector3(1.7, 0.012, 1.0), "oil_stain", 0.5],
		[Vector3(11.8, 0, 6.9), Vector3(1.2, 0.012, 1.5), "concrete_wet", 0.1],
		[Vector3(-1.8, 0, 4.8), Vector3(1.3, 0.012, 0.8), "puddle", 0.6],
		[Vector3(1.5, 0, 8.4), Vector3(1.1, 0.012, 0.9), "concrete_wet", -0.4],
		[Vector3(-9.4, 0, 8.6), Vector3(1.6, 0.012, 0.8), "oil_stain", 0.2],
		[Vector3(4.2, 0, -2.6), Vector3(0.9, 0.012, 0.7), "puddle", 0.8],
	]
	for s in stains:
		_b.floor_stain(s[0], s[1], String(s[2]), float(s[3]), _root)


func _glass_shards() -> void:
	var clusters := [
		Vector3(-8.0, 0, 9.05), Vector3(0.2, 0, 8.9), Vector3(8.1, 0, 9.1),
		Vector3(14.15, 0, -0.4), Vector3(14.2, 0, 4.7), Vector3(-14.1, 0, -0.6),
		Vector3(6.9, 0, -4.1), Vector3(-9.8, 0, -8.9),
	]
	for c in clusters:
		for i in range(2):
			var sx := _rng.randf_range(0.10, 0.26)
			var sz := _rng.randf_range(0.06, 0.15)
			var pos: Vector3 = c + Vector3(_rng.randf_range(-0.55, 0.55), 0.018 + float(i) * 0.0018,
				_rng.randf_range(-0.42, 0.42))
			_b.mesh_box(Vector3(sx, 0.012, sz), pos, _b.mat("glass"),
				Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)


func _debris_chips() -> void:
	var spots: Array = []
	# Vores de la nau (engrunes de formigó, guix i totxo).
	for i in range(10):
		var z := _rng.randf_range(-4.2, 9.2)
		spots.append(Vector3(-14.35 + _rng.randf_range(-0.15, 0.25), 0.0, z))
		spots.append(Vector3(14.35 + _rng.randf_range(-0.25, 0.15), 0.0, z))
	for i in range(6):
		var x := _rng.randf_range(-13.5, 13.5)
		spots.append(Vector3(x, 0.0, 9.35 + _rng.randf_range(-0.15, 0.2)))
	# Oficina i vestidor.
	for spec in [Vector3(-14.4, 0, -6.4), Vector3(-9.8, 0, -9.2), Vector3(-8.2, 0, -6.5),
			Vector3(-4.7, 0, -8.8), Vector3(-6.4, 0, -5.7), Vector3(-13.2, 0, -9.1)]:
		spots.append(spec)
	var spot_idx := 0
	for pos in spots:
		var sx := _rng.randf_range(0.06, 0.22)
		var sy := _rng.randf_range(0.03, 0.075)
		var sz := _rng.randf_range(0.05, 0.18)
		var m: String = ["bare_plaster", "concrete", "concrete_dark", "brick", "chipped_green"][_rng.randi_range(0, 4)]
		_b.mesh_box(Vector3(sx, sy, sz), Vector3(pos.x, sy * 0.5 + 0.004 + float(spot_idx % 9) * 0.0008, pos.z),
			_b.mat(m), Vector3(0.0, _rng.randf_range(0.0, TAU), _rng.randf_range(-0.15, 0.15)), _root)
		spot_idx += 1


# ============================================================================
#  Desgast específic de cada fàbrica
# ============================================================================

func _theme_wear() -> void:
	match _theme:
		"conserves":
			_conserves_wear()
		"hierros":
			_hierros_wear()
		"textiles":
			_textiles_wear()


func _conserves_wear() -> void:
	# Cambra freda: gel fi, humitat i regalims a les juntes, a més dels bassals.
	_b.floor_stain(Vector3(7.8, 0, -7.4), Vector3(1.1, 0.012, 0.65), "frost", 0.3, _root)
	_b.floor_stain(Vector3(12.9, 0, -6.9), Vector3(0.8, 0.012, 0.55), "frost", -0.2, _root)
	_b.floor_stain(Vector3(5.3, 0, -8.4), Vector3(0.65, 0.012, 0.45), "frost", 0.6, _root)
	_b.floor_stain(Vector3(7.0, 0, -8.2), Vector3(0.9, 0.012, 0.55), "concrete_wet", 0.2, _root)
	# Gel penjant de la llosa de la cambra freda i humitat a les cantonades.
	for spec in [
		[Vector3(6.4, 3.589, -7.6), Vector3(0.9, 0.02, 0.45), "frost"],
		[Vector3(12.2, 3.589, -6.5), Vector3(0.7, 0.02, 0.4), "concrete_wet"],
	]:
		_b.mesh_box(spec[1], spec[0], _b.mat(String(spec[2])), Vector3.ZERO, _root)
	# Gel i bassals a terra, i una caixa oberta oblidada a la cambra freda.
	for pos in [Vector3(6.0, 0.0, -6.3), Vector3(11.0, 0.0, -6.0), Vector3(13.0, 0.0, -8.4)]:
		_b.floor_stain(pos, Vector3(1.2, 0.012, 0.9), "concrete_wet", 0.3, _root)
	# Humitat a la cara interior dels panells, per davant de les juntes d'acer.
	for spec in [
		[Vector3(4.336, 2.9, -7.2), Vector3(0.012, 1.1, 0.7), "mould"],
		[Vector3(4.336, 2.7, -8.8), Vector3(0.012, 0.9, 0.6), "damp_dark"],
		[Vector3(14.664, 2.8, -8.2), Vector3(0.012, 0.9, 0.6), "mould"],
	]:
		_b.mesh_box(spec[1], spec[0], _b.mat(String(spec[2])), Vector3.ZERO, _root)
	# Tolls de salmorra i oli a la nau, a més de papers caiguts vora l'etiquetadora.
	_b.floor_stain(Vector3(12.3, 0, 3.0), Vector3(1.5, 0.012, 0.9), "concrete_wet", 0.2, _root)
	_b.floor_stain(Vector3(11.9, 0, 6.2), Vector3(1.3, 0.012, 0.8), "concrete_wet", -0.3, _root)
	_b.floor_stain(Vector3(9.4, 0, -0.8), Vector3(2.0, 0.012, 1.1), "oil_stain", 0.4, _root)
	_b.floor_stain(Vector3(5.9, 0, 1.0), Vector3(1.5, 0.012, 0.9), "oil_stain", -0.1, _root)
	_b.floor_stain(Vector3(0.4, 0, 9.1), Vector3(1.8, 0.012, 0.6), "rust_wash", 0.1, _root)
	for i in range(12):
		var p := Vector3(_rng.randf_range(7.2, 10.8), 0.01 + float(i) * 0.0008, _rng.randf_range(-4.2, -3.2))
		_b.mesh_box(Vector3(_rng.randf_range(0.14, 0.28), 0.008, _rng.randf_range(0.08, 0.16)),
			p, _b.mat("paper" if i % 2 == 0 else "cream"),
			Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)
	# Regalims de rovell a les canonades de salmorra de la paret est.
	var east := _wall_by_name("est")
	for z in [2.0, 5.2, 8.2]:
		_decal(east, z, 1.2, 0.07, 1.8, 0.008, "rust_wash", 0.0)


func _hierros_wear() -> void:
	# Sutge a la paret est i a terra al voltant de la forja.
	_b.floor_stain(Vector3(11.2, 0, 2.4), Vector3(2.0, 0.012, 2.4), "burn_mark", 0.1, _root)
	_b.floor_stain(Vector3(10.9, 0, 4.3), Vector3(1.4, 0.012, 1.2), "burn_mark", 0.4, _root)
	var east := _wall_by_name("est")
	for z in [1.2, 2.6, 3.8]:
		_decal(east, z, 4.9, 1.0, 2.2, 0.008, "burn_mark", 0.0, 0.05)
	# Oli de la premsa hidràulica aturada i rastre fins al desguàs.
	_b.floor_stain(Vector3(8.3, 0, -1.0), Vector3(2.4, 0.012, 1.9), "oil_stain", 0.2, _root)
	_b.floor_stain(Vector3(9.9, 0, -1.7), Vector3(1.4, 0.012, 0.5), "oil_stain", 0.5, _root)
	_b.floor_stain(Vector3(11.0, 0, -1.9), Vector3(0.9, 0.012, 0.35), "oil_stain", 0.1, _root)
	_b.floor_stain(Vector3(7.1, 0, 6.4), Vector3(1.3, 0.012, 0.8), "oil_stain", -0.4, _root)
	_b.floor_stain(Vector3(-8.2, 0, 2.7), Vector3(1.0, 0.012, 0.7), "burn_mark", 0.3, _root)
	# Encenalls i òxids de ferro escampats vora l'enclusa, la serra i els feixos.
	var chip_idx := 0
	for spec in [
		Vector3(-7.2, 0, 2.6), Vector3(-8.7, 0, 1.2), Vector3(7.0, 0, -5.4),
		Vector3(8.4, 0, -4.6), Vector3(11.0, 0, -4.7), Vector3(12.8, 0, -3.2),
		Vector3(-11.9, 0, 6.4), Vector3(-2.4, 0, 7.8),
	]:
		for i in range(3):
			var sx := _rng.randf_range(0.06, 0.18)
			var sz := _rng.randf_range(0.03, 0.10)
			_b.mesh_box(Vector3(sx, 0.045, sz),
				Vector3(spec.x + _rng.randf_range(-0.28, 0.28), 0.026 + float(chip_idx) * 0.00065,
					spec.z + _rng.randf_range(-0.24, 0.24)),
				_b.mat("rust" if i % 2 == 0 else "iron"),
				Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)
			chip_idx += 1
	# Regalims de rovell i sutge a les parets del taller i vora les finestres.
	var tech_east := _wall_by_name("est")
	for z in [-9.2, -8.0, -6.6]:
		_decal(tech_east, z, 2.2, 0.06, 1.5, 0.008, "rust_wash", 0.0)
	# Tela d'oli/brutícia a la cara de la premsa? taques al terra del taller.
	_b.floor_stain(Vector3(7.7, 0, -8.4), Vector3(1.8, 0.012, 0.9), "oil_stain", 0.3, _root)
	_b.floor_stain(Vector3(11.2, 0, -6.0), Vector3(1.1, 0.012, 0.8), "oil_stain", -0.2, _root)


func _textiles_wear() -> void:
	# Tints escampats a la tintoreria i rastre fins a la porta.
	_b.floor_stain(Vector3(6.2, 0, -6.9), Vector3(1.5, 0.012, 1.0), "dye_red", 0.2, _root)
	_b.floor_stain(Vector3(9.8, 0, -6.3), Vector3(1.4, 0.012, 0.9), "dye_blue", -0.3, _root)
	_b.floor_stain(Vector3(10.1, 0, -8.3), Vector3(1.1, 0.012, 0.8), "dye_red", 0.5, _root)
	_b.floor_stain(Vector3(9.4, 0, -5.6), Vector3(0.8, 0.012, 0.6), "dye_blue", 0.1, _root)
	_b.floor_stain(Vector3(8.6, 0, -4.8), Vector3(0.7, 0.012, 0.4), "dye_blue", -0.2, _root)
	_b.floor_stain(Vector3(8.2, 0, -4.2), Vector3(0.45, 0.012, 0.25), "dye_blue", 0.4, _root)
	# Humitat i floridura a la paret oest i al racó dels telers.
	_b.floor_stain(Vector3(-13.7, 0, 8.4), Vector3(1.6, 0.012, 1.1), "mould", 0.2, _root)
	_b.floor_stain(Vector3(-5.0, 0, 6.9), Vector3(1.1, 0.012, 0.8), "puddle", -0.4, _root)
	_b.floor_stain(Vector3(10.0, 0, 8.6), Vector3(1.8, 0.012, 0.9), "damp_dark", 0.1, _root)
	_b.floor_stain(Vector3(3.0, 0, -3.2), Vector3(1.3, 0.012, 0.8), "oil_stain", 0.3, _root)
	# Floridura a les parets baixes de la nau (pintura verda i formigó).
	for spec in [
		[-13.2, 0.32, 8.9, 1.1, 0.42], [12.9, 0.30, 8.6, 0.9, 0.36],
		[-11.2, 0.27, 5.6, 0.7, 0.30], [9.4, 0.30, -4.1, 1.0, 0.34],
	]:
		_decal(_wall_by_name("oest" if float(spec[0]) < 0 else "est"), float(spec[2]), float(spec[1]),
			float(spec[3]), float(spec[4]), 0.008, "mould", 0.041, _rng.randf_range(-0.2, 0.2))
	# Retalls de tela i fils escampats vora les taules de cosir, els telers i el carro.
	var scraps := [
		[Vector3(-8.6, 0, -1.6), "fabric_blue", 0.36, 0.24, 0.3],
		[Vector3(-6.1, 0, -2.8), "fabric_red", 0.42, 0.22, -0.5],
		[Vector3(1.2, 0, -1.5), "fabric_cream", 0.34, 0.20, 0.7],
		[Vector3(3.8, 0, -2.9), "fabric_blue", 0.38, 0.26, -0.2],
		[Vector3(-0.6, 0, 3.4), "fabric_cream", 0.46, 0.20, 0.4],
		[Vector3(-4.8, 0, 7.3), "fabric_red", 0.40, 0.24, -0.6],
		[Vector3(2.2, 0, 7.6), "fabric_blue", 0.32, 0.22, 0.2],
		[Vector3(7.8, 0, 3.4), "fabric_cream", 0.50, 0.26, -0.4],
		[Vector3(9.6, 0, -3.4), "fabric_red", 0.44, 0.22, 0.6],
		[Vector3(11.8, 0, 1.9), "fabric_blue", 0.36, 0.20, -0.3],
		[Vector3(-12.2, 0, -3.0), "fabric_cream", 0.42, 0.24, 0.2],
	]
	for s in scraps:
		var pos: Vector3 = s[0]
		_b.mesh_box(Vector3(float(s[2]), 0.012, float(s[3])),
			Vector3(pos.x, 0.02, pos.z), _b.mat(String(s[1])),
			Vector3(0.0, float(s[4]), 0.0), _root)
	# Fils i serrells prims.
	for i in range(10):
		var p := Vector3(_rng.randf_range(-12.5, 12.5), 0.014, _rng.randf_range(-4.2, 9.0))
		_b.mesh_box(Vector3(_rng.randf_range(0.25, 0.7), 0.01, 0.015), p,
			_b.mat(["fabric_red", "fabric_blue", "fabric_cream"][i % 3]),
			Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0), _root)
	# Regalims de tint a les parets de la sala tècnica.
	var tech_west := _wall_by_name("est")
	_decal(tech_west, -8.8, 1.8, 0.07, 1.2, 0.008, "rust_wash", 0.0)
	_decal(tech_west, -6.4, 1.6, 0.05, 1.0, 0.008, "rust_wash", 0.0)
