class_name PlatjaForest
extends RefCounted
## Vegetació de la **Platja del Naufragi**: reutilitza els arbres realistes
## del bosc perimetral d'El Raso (`RasoForest.forest_lod_meshes()`: pi
## mediterrani, alzina, xiprer i matoll) repartits amb `ChunkedMultiMesh` en
## lots amb LOD i ombra pròpia. Substitueix els antics pins low-poly del kit
## de la platja.
##
## Els arbres de dins la cala són a les vores de la sorra, amb col·lisió de
## tronc; els del darrere dels penya-segats (fora de la zona jugable) només
## coronen el paisatge per sobre de les crestes.

const RASO_FOREST := preload("res://scripts/raso_forest.gd")
const CHUNKED_MULTIMESH := preload("res://scripts/chunked_multimesh.gd")

const SEED := 20261222

# --- LODs (mateixos rangs que el bosc del Camp dels Vàndalos) ---------------
const TREE_CHUNK_SIZE := 32.0
const TREE_LOD0_END := 44.0
const TREE_LOD1_BEGIN := 36.0
const TREE_LOD1_END := 82.0
const TREE_LOD2_BEGIN := 74.0
const BUSH_CHUNK_SIZE := 28.0
const BUSH_LOD0_END := 27.0
const BUSH_LOD1_BEGIN := 21.0
const BUSH_LOD1_END := 64.0

## Arbres accessibles a les vores de la cala: [espècie, posició, escala, gir, col·lisió].
const COVE_TREES := [
	# Vora oest.
	[&"pine", Vector3(-42.0, 0.0, -10.5), 1.12, 0.4, true],
	[&"oak", Vector3(-39.2, 0.0, -4.0), 0.96, 1.7, true],
	[&"pine", Vector3(-42.0, 0.0, 4.5), 1.04, 3.0, true],
	[&"cypress", Vector3(-38.6, 0.0, 8.4), 0.94, 0.8, true],
	# Vora est.
	[&"pine", Vector3(38.6, 0.0, -11.0), 1.10, 2.2, true],
	[&"oak", Vector3(40.8, 0.0, -5.0), 0.95, 0.3, true],
	[&"cypress", Vector3(39.4, 0.0, 2.0), 0.93, 1.1, true],
	[&"pine", Vector3(42.0, 0.0, 8.2), 1.04, 4.0, true],
	[&"oak", Vector3(36.2, 0.0, 8.6), 0.88, 2.8, true],
]

## Arbres fora de la zona jugable, darrere dels penya-segats del camí: coronen
## la serralada sense tocar cap roca ni envair el congost.
const BACKDROP_TREES := [
	# Banda oest.
	[&"pine", Vector3(-18.5, 0.0, 70.0), 1.28, 0.3],
	[&"oak", Vector3(-17.5, 0.0, 59.5), 1.18, 1.6],
	[&"pine", Vector3(-21.0, 0.0, 50.0), 1.30, 2.7],
	[&"cypress", Vector3(-19.0, 0.0, 42.0), 1.16, 0.9],
	[&"pine", Vector3(-20.5, 0.0, 33.5), 1.26, 4.1],
	[&"oak", Vector3(-21.0, 0.0, 27.5), 1.12, 5.0],
	[&"pine", Vector3(-25.0, 0.0, 62.5), 1.22, 1.2],
	[&"oak", Vector3(-27.0, 0.0, 45.0), 1.22, 3.3],
	[&"pine", Vector3(-26.0, 0.0, 30.0), 1.24, 0.6],
	# Banda est.
	[&"pine", Vector3(19.0, 0.0, 71.0), 1.26, 2.0],
	[&"oak", Vector3(23.0, 0.0, 61.0), 1.16, 4.4],
	[&"pine", Vector3(28.0, 0.0, 51.0), 1.30, 1.1],
	[&"cypress", Vector3(30.5, 0.0, 42.0), 1.16, 3.6],
	[&"pine", Vector3(28.0, 0.0, 34.5), 1.26, 0.2],
	[&"oak", Vector3(23.5, 0.0, 28.0), 1.12, 2.5],
	[&"pine", Vector3(26.5, 0.0, 67.5), 1.22, 5.1],
	[&"oak", Vector3(35.0, 0.0, 51.5), 1.20, 0.7],
	[&"pine", Vector3(36.0, 0.0, 35.0), 1.22, 3.0],
	[&"cypress", Vector3(39.0, 0.0, 27.5), 1.10, 1.4],
	# Darrere del revolt del camí, passada la sortida.
	[&"pine", Vector3(18.6, 0.0, 86.0), 1.52, 0.8],
	[&"oak", Vector3(15.4, 0.0, 95.0), 1.44, 2.2],
	[&"pine", Vector3(8.8, 0.0, 103.0), 1.56, 3.7],
	[&"pine", Vector3(0.6, 0.0, 109.5), 1.50, 5.4],
	[&"oak", Vector3(-8.0, 0.0, 114.6), 1.42, 1.0],
]

## Matolls del sotabosc de la cala: [posició, escala, gir].
const COVE_BUSHES := [
	[Vector3(-41.0, 0.0, -8.0), 1.15, 20.0],
	[Vector3(-38.4, 0.0, -6.4), 0.95, 130.0],
	[Vector3(-40.6, 0.0, 0.6), 1.25, 250.0],
	[Vector3(-37.2, 0.0, 6.2), 1.05, 75.0],
	[Vector3(-34.0, 0.0, 9.8), 1.10, 310.0],
	[Vector3(-40.2, 0.0, 9.2), 0.90, 45.0],
	[Vector3(40.4, 0.0, 9.4), 1.10, 180.0],
	[Vector3(35.2, 0.0, 7.2), 1.00, 290.0],
	[Vector3(42.0, 0.0, -1.4), 1.20, 110.0],
	[Vector3(36.6, 0.0, -2.4), 0.95, 230.0],
	[Vector3(40.6, 0.0, -8.6), 1.10, 15.0],
	[Vector3(34.8, 0.0, -7.0), 0.90, 160.0],
	[Vector3(-29.0, 0.0, 9.4), 1.05, 60.0],
	[Vector3(-20.0, 0.0, 9.0), 0.95, 200.0],
	[Vector3(-8.6, 0.0, 9.6), 1.00, 340.0],
	[Vector3(17.6, 0.0, 9.2), 0.95, 85.0],
	[Vector3(25.0, 0.0, 8.6), 1.05, 255.0],
	[Vector3(32.6, 0.0, 9.4), 0.90, 10.0],
]

var _rng := RandomNumberGenerator.new()
var _lods: Dictionary = {}
var _tree_count := 0
var _bush_count := 0


func _init() -> void:
	_rng.seed = SEED


func build(parent: Node3D) -> void:
	var forest := Node3D.new()
	forest.name = "BoscPlatja"
	parent.add_child(forest)
	var rf = RASO_FOREST.new(parent)
	_lods = rf.forest_lod_meshes()
	_build_trees(forest)
	_build_bushes(forest)


# ============================================================================
#  Arbres
# ============================================================================

func _build_trees(forest: Node3D) -> void:
	var entries := {&"pine": [], &"oak": [], &"cypress": []}
	var colliders: Array[Transform3D] = []
	for spec in COVE_TREES:
		var pos: Vector3 = spec[1]
		var xf := _tree_transform(pos.x, pos.z, float(spec[2]), float(spec[3]))
		_add_tree_entry(entries, spec[0], xf)
		if bool(spec[4]):
			colliders.append(xf)
	for spec in BACKDROP_TREES:
		var pos: Vector3 = spec[1]
		var xf := _tree_transform(pos.x, pos.z, float(spec[2]), float(spec[3]))
		_add_tree_entry(entries, spec[0], xf)
	_tree_count = COVE_TREES.size() + BACKDROP_TREES.size()
	var collision_root := Node3D.new()
	collision_root.name = "ColisionsTroncs"
	forest.add_child(collision_root)
	for species in entries.keys():
		var lods: Array = _lods.get(species, [])
		if lods.size() < 3:
			continue
		var levels := [
			{"mesh": lods[0], "suffix": "Proper", "range_begin": 0.0,
				"range_end": TREE_LOD0_END,
				"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
			{"mesh": lods[1], "suffix": "Mig", "range_begin": TREE_LOD1_BEGIN,
				"range_end": TREE_LOD1_END,
				"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
			{"mesh": lods[2], "suffix": "Llunya", "range_begin": TREE_LOD2_BEGIN,
				"range_end": 0.0,
				"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
			{"mesh": lods[2], "suffix": "Ombra", "range_begin": 0.0,
				"range_end": TREE_LOD0_END,
				"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY},
		]
		var batch: Array = entries[species]
		CHUNKED_MULTIMESH.build(forest, "Arbres_%s" % String(species), batch,
			TREE_CHUNK_SIZE, levels)
	for xf in colliders:
		_add_trunk_collider(collision_root, xf)


func _tree_transform(x: float, z: float, scale_f: float, yaw: float) -> Transform3D:
	var basis := Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3.ONE * scale_f)
	basis = basis * Basis.from_euler(Vector3(
		deg_to_rad(_rng.randf_range(-2.0, 2.0)), 0.0,
		deg_to_rad(_rng.randf_range(-2.0, 2.0))))
	return Transform3D(basis, Vector3(x, PlatjaTerrain.rest(x, z, 0.3) if z < 14.0 else 0.0, z))


func _add_tree_entry(entries: Dictionary, species: StringName, xf: Transform3D) -> void:
	var tint := _rng.randf_range(0.82, 1.08)
	var warm := _rng.randf_range(-0.04, 0.05)
	var col := Color(tint + warm, tint, tint - warm * 0.6, 1.0)
	(entries[species] as Array).append([xf, col])


## Col·lisió cilíndrica del tronc (mateix radi i alçada que `CampForest`).
func _add_trunk_collider(parent: Node3D, xf: Transform3D) -> void:
	var body := StaticBody3D.new()
	body.name = "Tronc"
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	var radius := clampf(0.23 * xf.basis.get_scale().x, 0.2, 0.42)
	body.position = Vector3(xf.origin.x, xf.origin.y + 1.5, xf.origin.z)
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = 3.0
	shape.shape = cyl
	body.add_child(shape)


# ============================================================================
#  Matolls
# ============================================================================

func _build_bushes(forest: Node3D) -> void:
	var lods: Array = _lods.get(&"bush", [])
	if lods.size() < 2:
		return
	var entries: Array = []
	for spec in COVE_BUSHES:
		var pos: Vector3 = spec[0]
		pos.y += PlatjaTerrain.rest(pos.x, pos.z, 0.3)
		var sc := float(spec[1])
		var basis := Basis.from_euler(Vector3(0.0, deg_to_rad(float(spec[2])), 0.0)) \
			.scaled(Vector3.ONE * sc)
		var g := _rng.randf_range(0.8, 1.1)
		entries.append([Transform3D(basis, pos), Color(g, g, g * 0.92, 1.0)])
	_bush_count = entries.size()
	var levels := [
		{"mesh": lods[0], "suffix": "Proper", "range_begin": 0.0,
			"range_end": BUSH_LOD0_END,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
		{"mesh": lods[1], "suffix": "Llunya", "range_begin": BUSH_LOD1_BEGIN,
			"range_end": BUSH_LOD1_END,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_OFF},
	]
	CHUNKED_MULTIMESH.build(forest, "Matolls", entries, BUSH_CHUNK_SIZE, levels)
