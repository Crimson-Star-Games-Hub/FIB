class_name DecalDresser
extends RefCounted
## Ajudants per crear nodes `Decal` amb la mida, orientació, tint i foses
## correctes a partir del registre `DecalLibrary`.
##
## Els decals projecten al llarg del seu eix local Y: per a un terra n'hi ha
## prou amb Y = amunt; per a una paret el Y local apunta cap a l'interior de
## la sala (la normal de la paret) i el pla X/Z s'orienta amb X cap a la dreta
## de qui mira la paret i Z cap avall, de manera que regalims, cartells i
## pintades surten drets i no del revés.

const DEFAULT_DEPTH := 0.55
const WALL_DEPTH := 0.45
const FLOOR_FADE := 0.22
const WALL_FADE := 0.1
const NORMAL_FADE := 0.45
const DISTANCE_FADE_BEGIN := 26.0
const DISTANCE_FADE_LENGTH := 10.0
## Capa visual 2 per als props decoratius mòbils (cortines, herbes, papers...):
## els `Decal` no hi projecten, així cap cartell no s'imprimeix sobre una tela.
const DECOR_SKIP_LAYER := 1 << 1
const DECAL_CULL_MASK := 0xFFFFF & ~DECOR_SKIP_LAYER


## Decal pla sobre un terra. `rot_y` gira la textura dins del pla.
static func make_floor(kind: String, pos: Vector3, size: Vector2, rot_y: float = 0.0,
		opts: Dictionary = {}) -> Decal:
	var basis := Basis(Vector3.UP, rot_y)
	return _make(kind, pos, basis, size, DEFAULT_DEPTH, FLOOR_FADE, opts)


## Decals de paret orientats de manera que el text es llegeixi dret des de la
## sala: l'eix local X (horitzontal de la textura) mira a la dreta de qui
## s'encara a la paret i el local Z (vertical de la textura) cap avall.
## El decal projecta al llarg del local Y, que és la normal cap a l'interior.
static func wall_basis(normal: Vector3) -> Basis:
	var n := Vector3(normal.x, 0.0, normal.z).normalized()
	if n.length_squared() < 0.5:
		n = Vector3.BACK
	var right := Vector3.UP.cross(n).normalized()
	return Basis(right, n, Vector3.DOWN)


static func make_wall(kind: String, pos: Vector3, normal: Vector3, size: Vector2,
		roll: float = 0.0, opts: Dictionary = {}) -> Decal:
	var n := Vector3(normal.x, 0.0, normal.z).normalized()
	if n.length_squared() < 0.5:
		n = Vector3.BACK
	var basis := wall_basis(n)
	if absf(roll) > 0.0001:
		basis = basis.rotated(n, roll)
	return _make(kind, pos, basis, size, WALL_DEPTH, WALL_FADE, opts)


static func _make(kind: String, pos: Vector3, basis: Basis, size: Vector2,
		depth: float, fade: float, opts: Dictionary) -> Decal:
	var spec := DecalLibrary.spec(kind)
	var d := Decal.new()
	d.name = "Decal_%s" % kind
	var tex := DecalLibrary.texture(kind)
	if tex != null:
		d.texture_albedo = tex
	d.modulate = opts.get("tint", spec.get("tint", Color.WHITE))
	d.albedo_mix = float(opts.get("mix", spec.get("mix", 0.8)))
	d.size = Vector3(size.x, depth, size.y)
	d.transform = Transform3D(basis, pos)
	d.cull_mask = DECAL_CULL_MASK
	d.upper_fade = fade
	d.lower_fade = fade
	d.normal_fade = NORMAL_FADE
	d.distance_fade_enabled = true
	d.distance_fade_begin = DISTANCE_FADE_BEGIN
	d.distance_fade_length = DISTANCE_FADE_LENGTH
	return d


## Mida aleatòria dins del rang del tipus de decal, amb un factor d'escala.
static func random_size(kind: String, rng: RandomNumberGenerator, scale: float = 1.0) -> Vector2:
	var spec := DecalLibrary.spec(kind)
	if spec.is_empty():
		return Vector2(1.0, 1.0)
	var wr: Array = spec.get("w", [1.0, 1.0])
	var hr: Array = spec.get("h", [1.0, 1.0])
	var w := rng.randf_range(float(wr[0]), float(wr[1])) * scale
	var h := rng.randf_range(float(hr[0]), float(hr[1])) * scale
	return Vector2(w, h)
