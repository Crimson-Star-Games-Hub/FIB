class_name CatacumbesWear
extends RefCounted
## Desgast de les catacumbes amb decals de `DecalDresser`: humitat que regalima
## de les voltes, floridura arran de terra i esquerdes; i
## engrunes de pedra (`CT_FloorChips`) a les vores.

const ASSETS := preload("res://scripts/catacumbes_assets.gd")
const LIME := Color(0.78, 0.74, 0.62)
const MOULD := Color(0.10, 0.125, 0.06)

var _world: Node3D
var _root: Node3D
var _rng := RandomNumberGenerator.new()


func _init(world: Node3D, _shell: CatacumbesShell) -> void:
	_world = world
	_rng.seed = 20261219


func build(parent: Node3D) -> void:
	_root = Node3D.new()
	_root.name = "Desgast"
	parent.add_child(_root)
	_streaks()
	_mould()
	_floor()


func _wall(kind: String, pos: Vector3, normal: Vector3, size: Vector2, opts := {}) -> void:
	_root.add_child(DecalDresser.make_wall(kind, pos, normal, size, 0.0, opts))


## Calç i aigua que baixen de l'arrencada de la volta, entre nínxol i nínxol.
func _streaks() -> void:
	for spec in [[Vector3(-3.0, 2.2, -0.2), Vector3.RIGHT], [Vector3(3.0, 2.3, 10.9), Vector3.LEFT], [Vector3(3.0, 2.2, -4.9), Vector3.LEFT],
			[Vector3(-3.0, 2.2, 17.0), Vector3.RIGHT], [Vector3(-13.0, 2.1, 8.5), Vector3.RIGHT], [Vector3(-6.4, 2.1, 12.0), Vector3.FORWARD],
			[Vector3(6.0, 2.1, 2.0), Vector3.BACK], [Vector3(13.0, 2.2, 5.5), Vector3.LEFT], [Vector3(-1.5, 2.9, -20.0), Vector3.BACK],
			[Vector3(4.5, 2.6, -20.0), Vector3.BACK], [Vector3(-8.0, 2.3, -9.4), Vector3.RIGHT], [Vector3(8.0, 2.3, -17.2), Vector3.LEFT], [Vector3(-3.0, 2.0, 25.4), Vector3.RIGHT]]:
		_wall("damp_streak", spec[0], spec[1], Vector2(_rng.randf_range(0.7, 1.1), _rng.randf_range(1.8, 2.4)),
			{"tint": LIME if _rng.randf() < 0.4 else Color(0.34, 0.30, 0.22), "mix": 0.7})


func _mould() -> void:
	for spec in [[Vector3(-3.0, 0.35, 13.4), Vector3.RIGHT], [Vector3(3.0, 0.35, 0.2), Vector3.LEFT], [Vector3(-13.0, 0.35, 5.6), Vector3.RIGHT],
			[Vector3(9.0, 0.35, 12.0), Vector3.FORWARD], [Vector3(13.0, 0.35, 8.6), Vector3.LEFT], [Vector3(-8.0, 0.4, -13.4), Vector3.RIGHT], [Vector3(4.6, 0.4, -20.0), Vector3.BACK]]:
		_wall("moss_patch", spec[0], spec[1], Vector2(_rng.randf_range(1.4, 2.3), _rng.randf_range(0.7, 1.0)), {"tint": MOULD, "mix": 0.55})


func _floor() -> void:
	for spec in [[Vector3(-2.3, 0.0, 14.8), 2.2], [Vector3(2.4, 0.0, 6.4), 2.0], [Vector3(-12.0, 0.0, 3.0), 2.4], [Vector3(12.2, 0.0, 11.2), 2.4], [Vector3(-6.8, 0.0, -19.0), 2.6], [Vector3(6.9, 0.0, -11.2), 2.2], [Vector3(2.3, 0.0, 26.4), 1.8]]:
		var s: float = spec[1]
		_root.add_child(DecalDresser.make_floor("moss_patch", spec[0], Vector2(s, s * 0.8), _rng.randf_range(0.0, TAU), {"tint": MOULD, "mix": 0.5}))
	# Engrunes, sempre arran de mur i fora del pas
	for pos in [Vector3(-2.35, 0.0, -3.2), Vector3(2.4, 0.0, 14.9), Vector3(-2.4, 0.0, 12.2), Vector3(2.4, 0.0, -2.6), Vector3(-12.2, 0.0, 11.2), Vector3(-5.2, 0.0, 11.4),
			Vector3(12.2, 0.0, 6.2), Vector3(8.4, 0.0, 2.7), Vector3(-7.2, 0.0, -13.6), Vector3(5.0, 0.0, -19.3), Vector3(-3.9, 0.0, -8.9), Vector3(-2.4, 0.0, 25.2)]:
		var chips := ASSETS.spawn(_root, "floor_chips", pos, _rng.randf_range(0.0, 360.0), _rng.randf_range(0.8, 1.05))
		if chips != null:
			chips.remove_meta(&"fib_asset")
