class_name CampForest
extends RefCounted
## Bosc dens que envolta el **Camp dels Vàndalos** i deixa un passadís al camí
## de terra. Reutilitza els models LOD realistes del bosc perimetral d'El Raso
## (`RasoForest.forest_lod_meshes()`: pi, alzina, xiprer i matoll) i els
## reparteix amb `ChunkedMultiMesh` en lots espacials amb LOD i ombra pròpia.
##
## Fora del bosc no hi ha res sòlid: el jugador només pot caminar pel camí i
## per la clariana, i els troncs propers tenen col·lisió de cilindre.

const RASO_FOREST := preload("res://scripts/raso_forest.gd")
const CHUNKED_MULTIMESH := preload("res://scripts/chunked_multimesh.gd")
const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")

# --- Repartiment -------------------------------------------------------------
const SEED := 20261221
const TREE_TARGET := 228
const BUSH_TARGET := 300
const TREE_MIN_DIST := 2.25
const BUSH_MIN_DIST := 1.15
## Bosc passada la sortida: només es veu, i no porta col·lisions.
const BEYOND_TREES := 210
const BEYOND_BUSHES := 170
const BEYOND_TREE_CLEAR := 1.9
## Límit exterior del bosc (marge respecte de les cotes del terreny).
const EDGE_MARGIN := 2.2
## L'anell exterior de filferro i la palissada no poden quedar dins d'arbres.
const RING_CENTER := Vector2(0.0, -10.0)
const RING_PAD_RX := 31.0
const RING_PAD_RZ := 30.0
const TREE_PATH_CLEAR := 3.2
const BUSH_PATH_CLEAR := 1.4

# --- LODs --------------------------------------------------------------------
const TREE_CHUNK_SIZE := 32.0
const TREE_LOD0_END := 44.0
const TREE_LOD1_BEGIN := 36.0
const TREE_LOD1_END := 82.0
const TREE_LOD2_BEGIN := 74.0
const BUSH_CHUNK_SIZE := 28.0
const BUSH_LOD0_END := 27.0
const BUSH_LOD1_BEGIN := 21.0
const BUSH_LOD1_END := 64.0

## Arbres d'accent que emmarquen la clariana des de fora del filferro.
const ACCENT_TREES := [
	[&"pine", Vector3(33.0, 0.0, 10.0), 1.42, 0.4],
	[&"oak", Vector3(-33.5, 0.0, 5.0), 1.35, 1.8],
	[&"cypress", Vector3(-32.0, 0.0, -24.0), 1.28, 0.2],
	[&"pine", Vector3(29.5, 0.0, -35.0), 1.38, 2.6],
	[&"oak", Vector3(7.0, 0.0, -45.5), 1.32, 4.4],
	[&"pine", Vector3(-15.0, 0.0, 38.0), 1.45, 5.0],
	[&"oak", Vector3(17.0, 0.0, 33.0), 1.25, 3.1],
	[&"pine", Vector3(-19.0, 0.0, 47.0), 1.3, 0.9],
]

var _w: Node3D
var _rng := RandomNumberGenerator.new()
var _placed: Array[Vector2] = []
var _lods: Dictionary = {}
var _tree_count := 0
var _bush_count := 0


func _init(world: Node3D) -> void:
	_w = world
	_rng.seed = SEED


func build(parent: Node3D) -> void:
	var forest := Node3D.new()
	forest.name = "Bosc"
	parent.add_child(forest)
	var rf = RASO_FOREST.new(_w)
	_lods = rf.forest_lod_meshes()
	_build_trees(forest)
	_build_bushes(forest)
	_build_dead_trees(forest)
	_build_beyond(forest)


# ============================================================================
#  Arbres
# ============================================================================

func _build_trees(forest: Node3D) -> void:
	var entries := {&"pine": [], &"oak": [], &"cypress": []}
	for spec in ACCENT_TREES:
		var pos: Vector3 = spec[1]
		_add_tree(entries, spec[0], pos.x, pos.z, float(spec[2]), float(spec[3]), true)
	var placed := 0
	var attempts := 0
	while placed < TREE_TARGET and attempts < TREE_TARGET * 18:
		attempts += 1
		var x := _rng.randf_range(-TERRAIN_SCRIPT.HALF_X + EDGE_MARGIN,
			TERRAIN_SCRIPT.HALF_X - EDGE_MARGIN)
		var z := _rng.randf_range(TERRAIN_SCRIPT.Z0 + EDGE_MARGIN,
			TERRAIN_SCRIPT.Z1 - EDGE_MARGIN)
		if not _tree_allowed(x, z):
			continue
		if _too_close(x, z, TREE_MIN_DIST):
			continue
		var species := _pick_species()
		_add_tree(entries, species, x, z, _rng.randf_range(0.82, 1.34), _rng.randf_range(0.0, TAU))
		placed += 1
	_tree_count = placed + ACCENT_TREES.size()
	var collisions := Node3D.new()
	collisions.name = "ColisionsTroncs"
	forest.add_child(collisions)
	for species in entries.keys():
		var lods: Array = _lods.get(species, [])
		if lods.size() < 3:
			continue
		var batch: Array = entries[species]
		CHUNKED_MULTIMESH.build(forest, "Arbres_%s" % String(species), batch,
			TREE_CHUNK_SIZE, _tree_levels(lods))
		for entry in batch:
			var xf: Transform3D = entry[0]
			_add_trunk_collider(collisions, xf)


func _add_tree(entries: Dictionary, species: StringName, x: float, z: float,
		scale_f: float, yaw: float, accent := false) -> void:
	var y: float = TERRAIN_SCRIPT.height(x, z)
	var basis := Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3.ONE * scale_f)
	# Petita inclinació perquè cap arbre no quedi exactament vertical.
	basis = basis * Basis.from_euler(Vector3(deg_to_rad(_rng.randf_range(-2.0, 2.0)), 0.0,
		deg_to_rad(_rng.randf_range(-2.0, 2.0))))
	var xf := Transform3D(basis, Vector3(x, y, z))
	var tint := _rng.randf_range(0.82, 1.08)
	var warm := _rng.randf_range(-0.04, 0.05)
	var col := Color(tint + warm, tint, tint - warm * 0.6, 1.0)
	(entries[species] as Array).append([xf, col])
	_placed.append(Vector2(x, z))
	if accent:
		_tree_count += 1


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


func _pick_species() -> StringName:
	var roll := _rng.randf()
	if roll < 0.46:
		return &"pine"
	if roll < 0.84:
		return &"oak"
	return &"cypress"


# ============================================================================
#  Matolls i arbres morts
# ============================================================================

func _build_bushes(forest: Node3D) -> void:
	var lods: Array = _lods.get(&"bush", [])
	if lods.size() < 2:
		return
	var entries: Array = []
	var placed := 0
	var attempts := 0
	while placed < BUSH_TARGET and attempts < BUSH_TARGET * 16:
		attempts += 1
		var x := _rng.randf_range(-TERRAIN_SCRIPT.HALF_X + EDGE_MARGIN * 0.6,
			TERRAIN_SCRIPT.HALF_X - EDGE_MARGIN * 0.6)
		var z := _rng.randf_range(TERRAIN_SCRIPT.Z0 + EDGE_MARGIN * 0.6,
			TERRAIN_SCRIPT.Z1 - EDGE_MARGIN * 0.6)
		if not _bush_allowed(x, z):
			continue
		if _too_close(x, z, BUSH_MIN_DIST):
			continue
		entries.append(_bush_entry(x, z))
		placed += 1
	_bush_count = placed
	CHUNKED_MULTIMESH.build(forest, "Matolls", entries, BUSH_CHUNK_SIZE, _bush_levels(lods))


func _bush_entry(x: float, z: float) -> Array:
	var y: float = TERRAIN_SCRIPT.height(x, z)
	var sc := _rng.randf_range(0.8, 1.65)
	var basis := Basis.from_euler(Vector3(0.0, _rng.randf_range(0.0, TAU), 0.0)).scaled(Vector3.ONE * sc)
	var g := _rng.randf_range(0.8, 1.1)
	return [Transform3D(basis, Vector3(x, y, z)), Color(g, g, g * 0.92, 1.0)]


func _build_dead_trees(forest: Node3D) -> void:
	var specs := [
		[Vector3(-12.5, 0.0, 36.0), 30.0, 1.15],
		[Vector3(11.0, 0.0, 41.0), 140.0, 1.25],
		[Vector3(9.5, 0.0, 25.5), 260.0, 1.0],
		[Vector3(-10.5, 0.0, 21.5), 75.0, 0.95],
		[Vector3(32.5, 0.0, -4.0), 190.0, 1.2],
		[Vector3(-31.0, 0.0, -9.0), 320.0, 1.15],
		[Vector3(-28.0, 0.0, -34.0), 15.0, 1.1],
		[Vector3(13.0, 0.0, -39.0), 220.0, 1.2],
	]
	var dead := Node3D.new()
	dead.name = "ArbresMorts"
	forest.add_child(dead)
	for spec in specs:
		var pos: Vector3 = spec[0]
		var gy: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
		RasoAssets.spawn(dead, "dead_tree", Vector3(pos.x, gy, pos.z), float(spec[1]),
			float(spec[2]), true, "ArbreMort")


# ============================================================================
#  Passada la sortida
# ============================================================================

## El camí segueix més enllà del trigger, i el bosc també: arbres i matolls a
## banda i banda perquè el revolt es perdi entre els troncs i no es vegi cap vora.
func _build_beyond(forest: Node3D) -> void:
	var entries := {&"pine": [], &"oak": [], &"cypress": []}
	for i in range(BEYOND_TREES * 14):
		var p := _beyond_spot(BEYOND_TREE_CLEAR, TREE_MIN_DIST)
		if p != Vector2.INF:
			_add_tree(entries, _pick_species(), p.x, p.y, _rng.randf_range(0.9, 1.4),
				_rng.randf_range(0.0, TAU), true)
			if entries[&"pine"].size() + entries[&"oak"].size() + entries[&"cypress"].size() >= BEYOND_TREES:
				break
	for species in entries.keys():
		var lods: Array = _lods.get(species, [])
		if lods.size() >= 3:
			CHUNKED_MULTIMESH.build(forest, "MesEnlla_%s" % String(species), entries[species],
				TREE_CHUNK_SIZE, _tree_levels(lods))
	var bush_lods: Array = _lods.get(&"bush", [])
	if bush_lods.size() < 2:
		return
	var bushes: Array = []
	for i in range(BEYOND_BUSHES * 6):
		var p := _beyond_spot(0.7, BUSH_MIN_DIST)
		if p != Vector2.INF and bushes.size() < BEYOND_BUSHES:
			bushes.append(_bush_entry(p.x, p.y))
	_bush_count += bushes.size()
	CHUNKED_MULTIMESH.build(forest, "MesEnllaMatolls", bushes, BUSH_CHUNK_SIZE,
		_bush_levels(bush_lods))


## Punt lliure a l'atzar del terreny de fora, o `Vector2.INF` si no n'ha trobat.
func _beyond_spot(path_clear: float, min_dist: float) -> Vector2:
	var area: Rect2 = TERRAIN_SCRIPT.BEYOND_AREA.grow(-0.8)
	var x := _rng.randf_range(area.position.x, area.end.x)
	var z := _rng.randf_range(area.position.y, area.end.y)
	if TERRAIN_SCRIPT.distance_to_path(x, z) < TERRAIN_SCRIPT.PATH_HALF_WIDTH + path_clear \
			or _too_close(x, z, min_dist):
		return Vector2.INF
	return Vector2(x, z)


func _tree_levels(lods: Array) -> Array:
	var off := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return [
		{"mesh": lods[0], "suffix": "Proper", "range_begin": 0.0,
			"range_end": TREE_LOD0_END, "cast_shadow": off},
		{"mesh": lods[1], "suffix": "Mig", "range_begin": TREE_LOD1_BEGIN,
			"range_end": TREE_LOD1_END, "cast_shadow": off},
		{"mesh": lods[2], "suffix": "Llunya", "range_begin": TREE_LOD2_BEGIN,
			"range_end": 0.0, "cast_shadow": off},
		{"mesh": lods[2], "suffix": "Ombra", "range_begin": 0.0, "range_end": TREE_LOD0_END,
			"cast_shadow": GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY},
	]


func _bush_levels(lods: Array) -> Array:
	var off := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return [
		{"mesh": lods[0], "suffix": "Proper", "range_begin": 0.0,
			"range_end": BUSH_LOD0_END, "cast_shadow": off},
		{"mesh": lods[1], "suffix": "Llunya", "range_begin": BUSH_LOD1_BEGIN,
			"range_end": BUSH_LOD1_END, "cast_shadow": off},
	]


# ============================================================================
#  Regles de col·locació
# ============================================================================

func _inside_padded_ring(x: float, z: float) -> bool:
	var dx := (x - RING_CENTER.x) / RING_PAD_RX
	var dz := (z - RING_CENTER.y) / RING_PAD_RZ
	return dx * dx + dz * dz < 1.0


func _tree_allowed(x: float, z: float) -> bool:
	if _inside_padded_ring(x, z):
		return false
	if TERRAIN_SCRIPT.distance_to_path(x, z) < TERRAIN_SCRIPT.PATH_HALF_WIDTH + TREE_PATH_CLEAR:
		return false
	return TERRAIN_SCRIPT.clearing_weight(x, z) <= 0.0


func _bush_allowed(x: float, z: float) -> bool:
	if _inside_padded_ring(x, z):
		return false
	if TERRAIN_SCRIPT.distance_to_path(x, z) < TERRAIN_SCRIPT.PATH_HALF_WIDTH + BUSH_PATH_CLEAR:
		return false
	return TERRAIN_SCRIPT.clearing_weight(x, z) <= 0.0


func _too_close(x: float, z: float, min_dist: float) -> bool:
	var p := Vector2(x, z)
	var min_sq := min_dist * min_dist
	# Els accents i els arbres ja col·locats compten perquè cap no es travessi.
	for q in _placed:
		if q.distance_squared_to(p) < min_sq:
			return true
	return false
