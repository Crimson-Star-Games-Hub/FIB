class_name ArtDecoVestibule
extends RefCounted
## Detalls arquitectònics del vestíbul central: sòcols, cornises, plafons,
## cassetons de sostre i medalló del terra. És un mòdul a part perquè
## `art_deco_builder.gd` no continuï creixent; totes les peces surten de
## `MeshFactory` (bisells) i dels materials PBR que li passa el builder.

const MeshFactoryScript := preload("res://scripts/mesh_factory.gd")

# Han de coincidir amb `art_deco_builder.gd`.
const F0 := 0.0
const C0 := 6.0
const C1 := 13.0
const VX0 := -14.0
const VX1 := 14.0
const VZ0 := -5.0
const VZ1 := 22.0
const WALL_T := 1.0

var _root: Node3D
var _gold: Material
var _marble: Material
var _stone: Material
var _stone_light: Material
var _glow: Material


func build(parent: Node3D, mats: Dictionary) -> void:
	_root = parent
	_gold = mats.get("gold")
	_marble = mats.get("marble")
	_stone = mats.get("stone")
	_stone_light = mats.get("stone_light", mats.get("stone"))
	_glow = mats.get("glow")
	_build_baseboards()
	_build_crowns()
	_build_wall_panels()
	_build_coffers()
	_build_floor_medallion()
	_build_floor_grime()


func _bevel(size: Vector3) -> float:
	return clampf(minf(size.x, minf(size.y, size.z)) * 0.14, 0.003, 0.035)


func _box(size: Vector3, pos: Vector3, mat: Material, parent: Node = null) -> Node3D:
	var target: Node = parent if parent != null else _root
	var root := Node3D.new()
	root.name = "DetailBox"
	root.position = pos
	target.add_child(root)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactoryScript.beveled_box(size, _bevel(size))
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(mi)
	return root


func _torus(center: Vector3, radius: float, thickness: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactoryScript.torus(radius - thickness * 0.5, radius + thickness * 0.5, 64, 6)
	mi.material_override = _gold
	mi.position = center
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)


# ============================================================================
#  Sòcols i cornises
# ============================================================================

func _build_baseboards() -> void:
	# Vestíbul: mur oest, est, nord i sud. `inward` apunta cap a l'interior.
	_baseboard_z(VX0, VZ0 + 0.8, VZ1 - 0.8, 1.0)
	_baseboard_z(VX1, VZ0 + 0.8, VZ1 - 0.8, -1.0)
	_baseboard_x(VZ0, VX0 + 0.8, VX1 - 0.8, 1.0)
	# El mur sud té l'obertura central de la porta: el sòcol no hi pot passar
	# per sobre o quedaria un graó fals a l'entrada.
	_baseboard_x(VZ1, VX0 + 0.8, -8.0, -1.0)
	_baseboard_x(VZ1, 8.0, VX1 - 0.8, -1.0)


func _baseboard_z(x: float, z0: float, z1: float, inward: float) -> void:
	var face := x + inward * (WALL_T * 0.5)
	var length := z1 - z0
	if length <= 0.1:
		return
	# Dues peces escalonades: sòcol baix i motllura superior.
	_box(Vector3(0.10, 0.22, length), Vector3(face + inward * 0.05, F0 + 0.11, (z0 + z1) * 0.5), _stone)
	_box(Vector3(0.18, 0.08, length + 0.04), Vector3(face + inward * 0.09, F0 + 0.26, (z0 + z1) * 0.5), _gold)


func _baseboard_x(z: float, x0: float, x1: float, inward: float) -> void:
	var face := z + inward * (WALL_T * 0.5)
	var length := x1 - x0
	if length <= 0.1:
		return
	_box(Vector3(length, 0.22, 0.10), Vector3((x0 + x1) * 0.5, F0 + 0.11, face + inward * 0.05), _stone)
	_box(Vector3(length + 0.04, 0.08, 0.18), Vector3((x0 + x1) * 0.5, F0 + 0.26, face + inward * 0.09), _gold)


func _build_crowns() -> void:
	# Cornisa al nivell del sostre de la planta baixa (la galeria continua a dalt).
	_crown_z(VX0, VZ0 + 0.8, VZ1 - 0.8, 1.0)
	_crown_z(VX1, VZ0 + 0.8, VZ1 - 0.8, -1.0)
	_crown_x(VZ0, VX0 + 0.8, VX1 - 0.8, 1.0)
	_crown_x(VZ1, VX0 + 0.8, VX1 - 0.8, -1.0)


func _crown_z(x: float, z0: float, z1: float, inward: float) -> void:
	var face := x + inward * (WALL_T * 0.5)
	var length := z1 - z0
	if length <= 0.1:
		return
	_box(Vector3(0.26, 0.14, length), Vector3(face + inward * 0.12, C0 - 0.42, (z0 + z1) * 0.5), _stone)
	_box(Vector3(0.34, 0.10, length + 0.06), Vector3(face + inward * 0.16, C0 - 0.30, (z0 + z1) * 0.5), _gold)
	_box(Vector3(0.18, 0.10, length + 0.12), Vector3(face + inward * 0.08, C0 - 0.21, (z0 + z1) * 0.5), _stone)


func _crown_x(z: float, x0: float, x1: float, inward: float) -> void:
	var face := z + inward * (WALL_T * 0.5)
	var length := x1 - x0
	if length <= 0.1:
		return
	_box(Vector3(length, 0.14, 0.26), Vector3((x0 + x1) * 0.5, C0 - 0.42, face + inward * 0.12), _stone)
	_box(Vector3(length + 0.06, 0.10, 0.34), Vector3((x0 + x1) * 0.5, C0 - 0.30, face + inward * 0.16), _gold)
	_box(Vector3(length + 0.12, 0.10, 0.18), Vector3((x0 + x1) * 0.5, C0 - 0.21, face + inward * 0.08), _stone)


# ============================================================================
#  Plafons de paret
# ============================================================================

func _build_wall_panels() -> void:
	# Costat oest del vestíbul (fora de les obertures de les arcades).
	_panels_on_z(VX0, 1.0, [-5.0, -1.5], 2.6, 2.9)
	_panels_on_z(VX0, 1.0, [3.5, 11.0], 2.6, 2.9)
	_panels_on_z(VX0, 1.0, [16.0, 22.0], 2.6, 2.9)
	# Costat est.
	_panels_on_z(VX1, -1.0, [-5.0, -1.5], 2.6, 2.9)
	_panels_on_z(VX1, -1.0, [3.5, 11.0], 2.6, 2.9)
	_panels_on_z(VX1, -1.0, [16.0, 22.0], 2.6, 2.9)
	# Mur sud, a banda i banda de la porta principal.
	_panels_on_x(VZ1, -1.0, [-14.0, -8.0], 2.6, 2.9)
	_panels_on_x(VZ1, -1.0, [8.0, 14.0], 2.6, 2.9)
	# Mur nord, per sobre del nivell de l'escala.
	_panels_on_x(VZ0, 1.0, [-13.0, -2.0], 4.4, 2.4)
	_panels_on_x(VZ0, 1.0, [2.0, 13.0], 4.4, 2.4)


func _panels_on_z(x: float, inward: float, seg: Array, y_center: float, height: float) -> void:
	var z0: float = seg[0]
	var z1: float = seg[1]
	var length := z1 - z0
	if length < 2.0:
		return
	var count := maxi(1, int(length / 4.0))
	var step := length / float(count)
	for i in range(count):
		var center := z0 + step * (float(i) + 0.5)
		_panel_z(x, center, inward, minf(step - 0.6, 3.4), height, y_center)


func _panels_on_x(z: float, inward: float, seg: Array, y_center: float, height: float) -> void:
	var x0: float = seg[0]
	var x1: float = seg[1]
	var length := x1 - x0
	if length < 2.0:
		return
	var count := maxi(1, int(length / 4.0))
	var step := length / float(count)
	for i in range(count):
		var center := x0 + step * (float(i) + 0.5)
		_panel_x(z, center, inward, minf(step - 0.6, 3.4), height, y_center)


func _panel_z(x: float, z_center: float, inward: float, width: float, height: float, y_center: float) -> void:
	var face := x + inward * (WALL_T * 0.5)
	# Fons del plafó, lleugerament enfonsat respecte de la paret.
	_box(Vector3(0.04, height, width), Vector3(face + inward * 0.02, y_center, z_center), _stone_light)
	# Inset fosc de marbre dins del plafó clar: dóna profunditat i evita
	# l'aspecte de "poster en blanc".
	_box(Vector3(0.02, height * 0.82, width * 0.82), Vector3(face + inward * 0.045, y_center, z_center), _marble)
	# Filet vertical daurat dins de l'inset.
	_box(Vector3(0.02, height * 0.60, 0.035), Vector3(face + inward * 0.05, y_center, z_center), _gold)
	# Marc daurat: llistons prims que dibuixen el rectangle.
	var fx := face + inward * 0.05
	_box(Vector3(0.035, 0.055, width + 0.12), Vector3(fx, y_center + height * 0.5, z_center), _gold)
	_box(Vector3(0.035, 0.055, width + 0.12), Vector3(fx, y_center - height * 0.5, z_center), _gold)
	_box(Vector3(0.035, height + 0.12, 0.055), Vector3(fx, y_center, z_center - width * 0.5), _gold)
	_box(Vector3(0.035, height + 0.12, 0.055), Vector3(fx, y_center, z_center + width * 0.5), _gold)
	# Detall central: un petit rombe daurat.
	_box(Vector3(0.03, 0.18, 0.18), Vector3(fx, y_center, z_center), _gold)


func _panel_x(z: float, x_center: float, inward: float, width: float, height: float, y_center: float) -> void:
	var face := z + inward * (WALL_T * 0.5)
	_box(Vector3(width, height, 0.04), Vector3(x_center, y_center, face + inward * 0.02), _stone_light)
	_box(Vector3(width * 0.82, height * 0.82, 0.02), Vector3(x_center, y_center, face + inward * 0.045), _marble)
	_box(Vector3(0.035, height * 0.60, 0.02), Vector3(x_center, y_center, face + inward * 0.05), _gold)
	var fz := face + inward * 0.05
	_box(Vector3(width + 0.12, 0.055, 0.035), Vector3(x_center, y_center + height * 0.5, fz), _gold)
	_box(Vector3(width + 0.12, 0.055, 0.035), Vector3(x_center, y_center - height * 0.5, fz), _gold)
	_box(Vector3(0.055, height + 0.12, 0.035), Vector3(x_center - width * 0.5, y_center, fz), _gold)
	_box(Vector3(0.055, height + 0.12, 0.035), Vector3(x_center + width * 0.5, y_center, fz), _gold)
	_box(Vector3(0.18, 0.18, 0.03), Vector3(x_center, y_center, fz), _gold)


# ============================================================================
#  Cassetons del sostre
# ============================================================================

func _build_coffers() -> void:
	var step := 4.0
	var x := VX0 + 2.0
	var ix := 0
	while x <= VX1 - 2.0:
		var z := VZ0 + 2.0
		var iz := 0
		while z <= VZ1 - 2.0:
			_coffer(Vector3(x, C1, z))
			# Un punt de llum encastat a cada segon cassetó, sense omplir-ho tot.
			if (ix + iz) % 2 == 0:
				_box(Vector3(0.42, 0.035, 0.42), Vector3(x, C1 - 0.13, z), _glow)
			z += step
			iz += 1
		x += step
		ix += 1


func _coffer(center: Vector3) -> void:
	var y := C1 - 0.08
	# Marc daurat: quatre llistons.
	_box(Vector3(3.6, 0.12, 0.16), Vector3(center.x, y, center.z - 1.72), _gold)
	_box(Vector3(3.6, 0.12, 0.16), Vector3(center.x, y, center.z + 1.72), _gold)
	_box(Vector3(0.16, 0.12, 3.6), Vector3(center.x - 1.72, y, center.z), _gold)
	_box(Vector3(0.16, 0.12, 3.6), Vector3(center.x + 1.72, y, center.z), _gold)
	# Fons enfonsat.
	_box(Vector3(3.25, 0.07, 3.25), Vector3(center.x, C1 - 0.16, center.z), _stone)
	# Filet interior daurat.
	_box(Vector3(3.0, 0.035, 0.05), Vector3(center.x, C1 - 0.205, center.z - 1.5), _gold)
	_box(Vector3(3.0, 0.035, 0.05), Vector3(center.x, C1 - 0.205, center.z + 1.5), _gold)
	_box(Vector3(0.05, 0.035, 3.0), Vector3(center.x - 1.5, C1 - 0.205, center.z), _gold)
	_box(Vector3(0.05, 0.035, 3.0), Vector3(center.x + 1.5, C1 - 0.205, center.z), _gold)


# ============================================================================
#  Medalló del terra
# ============================================================================

func _build_floor_medallion() -> void:
	var center := Vector3(0.0, 0.0, 9.0)
	# Anells concèntrics daurats enrasats amb el marbre (gruix màxim 14 mm,
	# per sota de les catifes): abans eren tubs de 6 cm que travessaven els props.
	_torus(center, 4.9, 0.012)
	_torus(center, 6.1, 0.014)
	_torus(center, 7.4, 0.010)
	# Raiigs radials (12) que surten de l'anell interior cap al perímetre.
	for i in range(12):
		var pivot := Node3D.new()
		pivot.position = center
		pivot.rotation.y = TAU * float(i) / 12.0
		_root.add_child(pivot)
		_box(Vector3(0.09, 0.006, 4.1), Vector3(0.0, 0.0005, -6.45), _gold, pivot)


## Taques subtils de brutícia al marbre (decalcs) perquè el terra no sigui
## perfectament uniforme. La textura es genera amb soroll i alfa.
func _build_floor_grime() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 20261105
	noise.frequency = 0.022
	noise.fractal_octaves = 4
	noise.fractal_lacunarity = 2.1
	var tex := NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	tex.noise = noise
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([
		Color(0.04, 0.035, 0.03, 0.0),
		Color(0.04, 0.035, 0.03, 0.0),
		Color(0.04, 0.035, 0.03, 0.42),
	])
	tex.color_ramp = grad
	for p in [
		Vector3(8.0, 0.9, 16.0), Vector3(-7.5, 0.9, 4.0),
		Vector3(10.5, 0.9, 2.0), Vector3(-10.0, 0.9, 18.0),
		Vector3(0.0, 0.9, 19.5),
	]:
		var d := Decal.new()
		d.texture_albedo = tex
		d.modulate = Color(0.55, 0.42, 0.30, 1.0)
		d.albedo_mix = 0.30
		d.size = Vector3(5.0, 2.0, 5.0)
		d.cull_mask = DecalDresser.DECAL_CULL_MASK
		d.position = p
		d.upper_fade = 0.45
		d.lower_fade = 0.45
		d.distance_fade_enabled = true
		d.distance_fade_begin = 14.0
		d.distance_fade_length = 8.0
		_root.add_child(d)
