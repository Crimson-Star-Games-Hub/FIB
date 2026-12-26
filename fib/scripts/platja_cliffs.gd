extends RefCounted
## Penya-segats i muntanyes perimetrals de la **Platja del Naufragi**.
##
## Tot el relleu que tanca la cala, el congost del camí, el promontori del far
## i el fons del camí es construeix amb els **rocs escanejats de Poly Haven**
## (`rock_model.gd`: cares de penya-segat `rock_face_01` i blocs `rock_07` /
## `boulder_01`), apilats en filades superposades i escalonades perquè formin
## una serralada contínua. Cada filada té alçada, fondària, gir i escala
## variables perquè el perfil sigui irregular, i les crestes es coronen amb
## agulles de `rock_07` inclinades. No hi ha cap caixa massissa ni cap banc
## pla: qualsevol buit entre blocs el tapen les filades del darrere, i cada
## bloc porta la seva pròpia col·lisió.

const ROCK_MODEL := preload("res://scripts/rock_model.gd")

# --- Models de roc escanejats (CC0, Poly Haven) -------------------------------
const FACE_ID := "rock_face_01"
const BOULDER_ID := "boulder_01"
const ROCK_ID := "rock_07"

## Tints fixos per estrats (base humida, cos mitjà, cims assolellats i roca
## mullada del mar). Són pocs i constants perquè `rock_model.gd` comparteixi
## els materials tintats i el fusionador els pugui agrupar.
const TINT_WET := Color(0.58, 0.60, 0.63)
const TINT_LOW := Color(0.76, 0.72, 0.67)
const TINT_MID := Color(0.93, 0.88, 0.81)
const TINT_HIGH := Color(1.05, 0.99, 0.91)

# --- Amplada i profunditat del model `rock_face_01` (en unitats del GLTF) ----
const FACE_X_MIN := -2.1336
const FACE_X_MAX := 2.8199
const FACE_Z_MIN := -3.4660
const FACE_Z_MAX := 0.3613
const FACE_HEIGHT := 3.5297

# --- Geometria de la cala -----------------------------------------------------
const COVE_X := 45.5
const COVE_Z0 := -25.0
const COVE_Z1 := 14.5
const SOUTH_Z := 13.2
const SOUTH_OPEN_EAST := 1.5
const SOUTH_OPEN_WEST := -5.5
const SOUTH_OPEN_MARGIN := 1.0
const SOUTH_END_X := 47.5
const PATH_WALL_MARGIN := 1.0
const GORGE_END_Z := 13.2

# --- Alçades, escales i solapaments de les filades ----------------------------
const LOWER_Y := -0.35
const LOWER_SCALE := Vector2(2.7, 3.3)
const LOWER_SPACING := 0.66
const LOWER_RECESS := Vector2(0.0, 0.6)
const LOWER_HEIGHT_JITTER := 0.30
const LOWER_YAW_JITTER := 0.13
const UPPER_Y := 0.85
const UPPER_SCALE := Vector2(2.6, 3.2)
const UPPER_SPACING := 0.72
const UPPER_RECESS := 2.6
const UPPER_EXTRA_RECESS := Vector2(0.0, 0.8)
const UPPER_HEIGHT_JITTER := 0.35
const UPPER_YAW_JITTER := 0.18
const CREST_Y := 2.85
const CREST_SCALE := Vector2(2.4, 3.0)
const CREST_SPACING := 0.88
const CREST_RECESS := 6.2
const CREST_EXTRA_RECESS := Vector2(0.0, 1.0)
const CREST_HEIGHT_JITTER := 0.45
const CREST_YAW_JITTER := 0.22
const GORGE_LOWER_Y := -0.25
const GORGE_LOWER_SCALE := Vector2(2.4, 2.95)
const GORGE_LOWER_SPACING := 0.66
const GORGE_LOWER_RECESS := Vector2(0.0, 0.5)
const GORGE_LOWER_HEIGHT_JITTER := 0.28
const GORGE_LOWER_YAW_JITTER := 0.12
const GORGE_UPPER_Y := 1.3
const GORGE_UPPER_SCALE := Vector2(2.35, 2.95)
const GORGE_UPPER_SPACING := 0.74
const GORGE_UPPER_RECESS := 2.8
const GORGE_UPPER_EXTRA_RECESS := Vector2(0.0, 0.7)
const GORGE_UPPER_HEIGHT_JITTER := 0.36
const GORGE_UPPER_YAW_JITTER := 0.17
const BACK_LOWER_Y := -0.3
const BACK_LOWER_SCALE := Vector2(2.7, 3.3)
const BACK_LOWER_SPACING := 0.67
const BACK_LOWER_RECESS := Vector2(0.0, 0.8)
const BACK_LOWER_HEIGHT_JITTER := 0.32
const BACK_LOWER_YAW_JITTER := 0.14
const BACK_UPPER_Y := 0.75
const BACK_UPPER_SCALE := Vector2(2.6, 3.2)
const BACK_UPPER_SPACING := 0.72
const BACK_UPPER_RECESS := 2.6
const BACK_UPPER_EXTRA_RECESS := Vector2(0.0, 1.2)
const BACK_UPPER_HEIGHT_JITTER := 0.38
const BACK_UPPER_YAW_JITTER := 0.18
const BACK_CREST_Y := 2.0
const BACK_CREST_SCALE := Vector2(2.4, 3.0)
const BACK_CREST_SPACING := 0.88
const BACK_CREST_RECESS := 5.8
const BACK_CREST_EXTRA_RECESS := Vector2(0.0, 1.2)
const BACK_CREST_HEIGHT_JITTER := 0.45
const BACK_CREST_YAW_JITTER := 0.22

const FACE_TILT_JITTER := 0.012


var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 20261220


## Munta tots els penya-segats sota un node `PenyaSegats` i els retorna.
func build(parent: Node3D, path_points: Array, path_half_width: float,
		lighthouse_pos: Vector3, back_wall_z: float) -> Node3D:
	var cliffs := Node3D.new()
	cliffs.name = "PenyaSegats"
	parent.add_child(cliffs)
	_build_cove(cliffs)
	_build_south(cliffs)
	_build_gorge(cliffs, path_points, path_half_width)
	_build_promontory(cliffs, lighthouse_pos)
	_build_back_talus(cliffs, back_wall_z)
	return cliffs


# ============================================================================
#  Cala: penya-segats est i oest
# ============================================================================

func _build_cove(parent: Node3D) -> void:
	for side: float in [-1.0, 1.0]:
		var inward := Vector3(-side, 0.0, 0.0)
		var wall_x := side * COVE_X
		# Tres filades escalonades cap enrere: peu, cos i cresta.
		_row_line(parent,
			Vector3(wall_x, LOWER_Y, COVE_Z0),
			Vector3(wall_x, LOWER_Y, COVE_Z1), inward,
			LOWER_SCALE.x, LOWER_SCALE.y, TINT_LOW, LOWER_SPACING,
			LOWER_RECESS, LOWER_HEIGHT_JITTER, LOWER_YAW_JITTER)
		var upper_x := wall_x + side * UPPER_RECESS
		_row_line(parent,
			Vector3(upper_x, UPPER_Y, COVE_Z0),
			Vector3(upper_x, UPPER_Y, COVE_Z1), inward,
			UPPER_SCALE.x, UPPER_SCALE.y, TINT_MID, UPPER_SPACING,
			UPPER_EXTRA_RECESS, UPPER_HEIGHT_JITTER, UPPER_YAW_JITTER)
		var crest_x := wall_x + side * CREST_RECESS
		_row_line(parent,
			Vector3(crest_x, CREST_Y, COVE_Z0 + 1.0),
			Vector3(crest_x, CREST_Y, COVE_Z1 - 1.0), inward,
			CREST_SCALE.x, CREST_SCALE.y, TINT_HIGH, CREST_SPACING,
			CREST_EXTRA_RECESS, CREST_HEIGHT_JITTER, CREST_YAW_JITTER)
	# Blocs aïllats al peu de la paret per trencar la línia recta.
	for spec in [
		[Vector3(-42.4, -0.15, -17.0), 10.5, 25.0, TINT_LOW],
		[Vector3(-42.8, -0.2, -6.5), 8.5, 140.0, TINT_MID],
		[Vector3(-42.2, -0.15, 5.5), 11.0, 265.0, TINT_LOW],
		[Vector3(42.6, -0.15, -16.0), 9.5, 70.0, TINT_LOW],
		[Vector3(42.9, -0.2, -4.0), 11.0, 200.0, TINT_MID],
		[Vector3(42.4, -0.15, 7.0), 8.5, 315.0, TINT_LOW],
	]:
		_spawn_small_rock(parent, spec[0], float(spec[1]), deg_to_rad(float(spec[2])),
			spec[3] as Color, true)


# ============================================================================
#  Tancament sud (deixa l'obertura del camí)
# ============================================================================

func _build_south(parent: Node3D) -> void:
	var inward := Vector3(0.0, 0.0, -1.0)
	var outward := Vector3(0.0, 0.0, 1.0)
	var east_a := Vector3(SOUTH_OPEN_EAST + SOUTH_OPEN_MARGIN, LOWER_Y, SOUTH_Z)
	var east_b := Vector3(SOUTH_END_X, LOWER_Y, SOUTH_Z)
	var west_a := Vector3(SOUTH_OPEN_WEST - SOUTH_OPEN_MARGIN, LOWER_Y, SOUTH_Z)
	var west_b := Vector3(-SOUTH_END_X, LOWER_Y, SOUTH_Z)
	for pair in [[east_a, east_b], [west_a, west_b]]:
		var a: Vector3 = pair[0]
		var b: Vector3 = pair[1]
		_row_line(parent, a, b, inward,
			LOWER_SCALE.x, LOWER_SCALE.y, TINT_LOW, LOWER_SPACING,
			LOWER_RECESS, LOWER_HEIGHT_JITTER, LOWER_YAW_JITTER)
		var upper_a := a + outward * UPPER_RECESS
		var upper_b := b + outward * UPPER_RECESS
		_row_line(parent,
			Vector3(upper_a.x, UPPER_Y, upper_a.z),
			Vector3(upper_b.x, UPPER_Y, upper_b.z), inward,
			UPPER_SCALE.x, UPPER_SCALE.y, TINT_MID, UPPER_SPACING,
			UPPER_EXTRA_RECESS, UPPER_HEIGHT_JITTER, UPPER_YAW_JITTER)
		var crest_a := a + outward * CREST_RECESS
		var crest_b := b + outward * CREST_RECESS
		_row_line(parent,
			Vector3(crest_a.x, CREST_Y, crest_a.z),
			Vector3(crest_b.x, CREST_Y, crest_b.z), inward,
			CREST_SCALE.x, CREST_SCALE.y, TINT_HIGH, CREST_SPACING,
			CREST_EXTRA_RECESS, CREST_HEIGHT_JITTER, CREST_YAW_JITTER)


# ============================================================================
#  Congost: parets que flanquegen el camí que baixa
# ============================================================================

func _build_gorge(parent: Node3D, path_points: Array, half_width: float) -> void:
	var points := _gorge_path_points(path_points)
	if points.size() < 2:
		return
	var wall_dist := half_width + PATH_WALL_MARGIN
	for side: float in [-1.0, 1.0]:
		_row_curve_path(parent, points, side, wall_dist,
			GORGE_LOWER_Y, GORGE_LOWER_SCALE.x, GORGE_LOWER_SCALE.y,
			TINT_LOW, GORGE_LOWER_SPACING, GORGE_LOWER_RECESS,
			GORGE_LOWER_HEIGHT_JITTER, GORGE_LOWER_YAW_JITTER)
		_row_curve_path(parent, points, side, wall_dist + GORGE_UPPER_RECESS,
			GORGE_UPPER_Y, GORGE_UPPER_SCALE.x, GORGE_UPPER_SCALE.y,
			TINT_MID, GORGE_UPPER_SPACING, GORGE_UPPER_EXTRA_RECESS,
			GORGE_UPPER_HEIGHT_JITTER, GORGE_UPPER_YAW_JITTER)


## Retalla el camí a `GORGE_END_Z` perquè les parets del congost s'acabin
## dins la boca de la cala (darrere del tancament sud) i no envaeixin la sorra
## on són les restes del campament.
func _gorge_path_points(path_points: Array) -> Array:
	var out: Array = []
	for i in range(path_points.size()):
		var p: Vector3 = path_points[i]
		if p.z <= GORGE_END_Z + 0.001:
			if i > 0 and not out.is_empty():
				var prev: Vector3 = path_points[i - 1]
				if prev.z > GORGE_END_Z + 0.001:
					var t := (prev.z - GORGE_END_Z) / maxf(prev.z - p.z, 0.001)
					out.append(prev.lerp(p, clampf(t, 0.0, 1.0)))
			break
		out.append(p)
	return out


# ============================================================================
#  Promontori del far
# ============================================================================

func _build_promontory(parent: Node3D, lighthouse_pos: Vector3) -> void:
	var cx := lighthouse_pos.x
	var cz := lighthouse_pos.z - 2.2
	# Blocs grans al centre, just per sota de la base del far (topall < 0,10 m
	# perquè la roca no envaeixi l'AABB del far i el sòcol quedi recolzat).
	_spawn_small_rock(parent, Vector3(cx, -3.48, cz), 24.0, 0.4, TINT_LOW, false)
	# Corona de blocs baixos que fa de plataforma rocosa (sense cilindre),
	# prou enfora del far per no envair-ne el volum.
	for i in range(10):
		var a := TAU * float(i) / 10.0 + 0.2
		var px := cx + cos(a) * 7.6
		var pz := cz + sin(a) * 6.8
		if pz > lighthouse_pos.z + 0.4 and absf(px - lighthouse_pos.x) < 4.2:
			continue
		if Vector2(px, pz).distance_to(Vector2(-33.5, -25.0)) < 5.0:
			continue
		_spawn_small_rock(parent, Vector3(px, -1.65, pz), _rng.randf_range(9.0, 13.0),
			a + 0.5, TINT_LOW, true)
	# Blocs secundaris i roca mullada dins l'aigua.
	for i in range(5):
		var a := TAU * float(i) / 5.0 + 0.55
		var px := cx + cos(a) * 8.4
		var pz := cz + sin(a) * 7.4
		if pz > lighthouse_pos.z + 0.4 and absf(px - lighthouse_pos.x) < 4.4:
			continue
		if Vector2(px, pz).distance_to(Vector2(-33.5, -25.0)) < 5.4:
			continue
		_spawn_boulder(parent, Vector3(px, -0.85, pz), _rng.randf_range(1.3, 1.75),
			a, TINT_LOW)
	for i in range(8):
		var a := TAU * float(i) / 8.0 + 0.15
		if sin(a) > 0.35 and absf(cos(a)) < 0.55:
			continue
		var px := cx + cos(a) * 9.4
		var pz := cz + sin(a) * 8.4
		if Vector2(px, pz).distance_to(Vector2(-33.5, -25.0)) < 4.8:
			continue
		_spawn_small_rock(parent, Vector3(px, -1.35, pz),
			_rng.randf_range(8.0, 12.0), a + 0.7, TINT_WET, true)


# ============================================================================
#  Tancament posterior del camí (darrere del portal de sortida)
# ============================================================================

func _build_back_talus(parent: Node3D, back_wall_z: float) -> void:
	var line_z := minf(back_wall_z - 2.0, 81.0)
	var inward := Vector3(0.0, 0.0, -1.0)
	var half := 28.0
	_row_line(parent, Vector3(-half, BACK_LOWER_Y, line_z),
		Vector3(half, BACK_LOWER_Y, line_z), inward,
		BACK_LOWER_SCALE.x, BACK_LOWER_SCALE.y, TINT_LOW, BACK_LOWER_SPACING,
		BACK_LOWER_RECESS, BACK_LOWER_HEIGHT_JITTER, BACK_LOWER_YAW_JITTER)
	_row_line(parent, Vector3(-half, BACK_UPPER_Y, line_z + BACK_UPPER_RECESS),
		Vector3(half, BACK_UPPER_Y, line_z + BACK_UPPER_RECESS), inward,
		BACK_UPPER_SCALE.x, BACK_UPPER_SCALE.y, TINT_MID, BACK_UPPER_SPACING,
		BACK_UPPER_EXTRA_RECESS, BACK_UPPER_HEIGHT_JITTER, BACK_UPPER_YAW_JITTER)
	_row_line(parent, Vector3(-half + 3.0, BACK_CREST_Y, line_z + BACK_CREST_RECESS),
		Vector3(half - 3.0, BACK_CREST_Y, line_z + BACK_CREST_RECESS), inward,
		BACK_CREST_SCALE.x, BACK_CREST_SCALE.y, TINT_HIGH, BACK_CREST_SPACING,
		BACK_CREST_EXTRA_RECESS, BACK_CREST_HEIGHT_JITTER, BACK_CREST_YAW_JITTER)
	# Rocs que tanquen les cantonades del darrere del portal.
	for spec in [
		[Vector3(-7.0, -0.2, line_z - 1.2), 13.0, 30.0],
		[Vector3(7.2, -0.2, line_z - 1.1), 12.0, 200.0],
		[Vector3(-12.5, -0.4, line_z - 0.6), 16.0, 110.0],
		[Vector3(12.8, -0.4, line_z - 0.5), 15.0, 300.0],
	]:
		_spawn_small_rock(parent, spec[0], float(spec[1]), deg_to_rad(float(spec[2])),
			TINT_LOW, true)


# ============================================================================
#  Filades de rocs escanejats
# ============================================================================

## Filada recta entre `a` i `b`. Les roques s'encavalquen perquè no quedi cap
## forat i la primera i l'última queden retallades exactament als extrems.
## `recess` és el marge de fondària (positiu cap endins de la muntanya,
## negatiu cap al camí) que pot variar cada bloc per trencar la línia recta.
func _row_line(parent: Node3D, a: Vector3, b: Vector3, inward: Vector3,
		scale_min: float, scale_max: float, tint: Color, spacing_factor: float,
		recess: Vector2, height_jitter: float, yaw_jitter: float) -> void:
	var delta := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var length := delta.length()
	if length < 0.2:
		return
	var tangent := delta / length
	var prev_right := -INF
	var first := true
	for _i in range(180):
		var scale_f := _rng.randf_range(scale_min, scale_max)
		var yaw := atan2(inward.x, inward.z) + _rng.randf_range(-yaw_jitter, yaw_jitter)
		var metrics := _face_metrics(scale_f, yaw, tangent, inward)
		var lo: float = metrics["lo"]
		var hi: float = metrics["hi"]
		var s_center := 0.0
		var ends_here := false
		if first:
			s_center = -lo
			first = false
		else:
			var width := hi - lo
			var overlap := width * (1.0 - spacing_factor)
			s_center = prev_right - overlap - lo
			if s_center + hi > length:
				s_center = length - hi
				ends_here = true
		var t := clampf(s_center / length, 0.0, 1.0)
		var base := Vector3(lerpf(a.x, b.x, t), lerpf(a.y, b.y, t),
			lerpf(a.z, b.z, t))
		base.y += _rng.randf_range(-height_jitter, height_jitter)
		base -= inward * _rng.randf_range(recess.x, recess.y)
		_spawn_face(parent, base, inward, scale_f, yaw, tint, metrics)
		prev_right = s_center + hi
		if ends_here or prev_right >= length - 0.05:
			break


## Filada que segueix una polilínia de camí (congost) desplaçada `wall_dist`
## cap a fora. `side` és -1 o +1 respecte del vector lateral del camí.
func _row_curve_path(parent: Node3D, points: Array, side: float,
		wall_dist: float, base_y: float, scale_min: float, scale_max: float,
		tint: Color, spacing_factor: float, recess: Vector2,
		height_jitter: float, yaw_jitter: float) -> void:
	var lengths: Array[float] = []
	var total := 0.0
	for i in range(points.size() - 1):
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var seg := Vector2(b.x - a.x, b.z - a.z).length()
		lengths.append(seg)
		total += seg
	if total < 0.5:
		return
	var prev_right := -INF
	var first := true
	for _i in range(320):
		var scale_f := _rng.randf_range(scale_min, scale_max)
		var yaw_jitter_rad := _rng.randf_range(-yaw_jitter, yaw_jitter)
		var center_d := 0.0 if first else prev_right
		var pose := {}
		var metrics := {}
		var yaw := 0.0
		var ends_here := false
		# Punt fix: el centre de la roca depèn de l'amplada (que depèn de la
		# tangent al centre), i la tangent depèn del centre. Iterem fins que
		# convergeixi perquè la roca no quedi desplaçada als revolts.
		for _pass in range(5):
			pose = _path_pose(points, lengths, center_d, side, wall_dist, base_y)
			var inward: Vector3 = pose["inward"]
			var tangent: Vector3 = pose["tangent"]
			yaw = atan2(inward.x, inward.z) + yaw_jitter_rad
			metrics = _face_metrics(scale_f, yaw, tangent, inward)
			var width := float(metrics["hi"]) - float(metrics["lo"])
			var left_target := 0.0
			if not first:
				left_target = prev_right - width * (1.0 - spacing_factor)
			var next_d := left_target - float(metrics["lo"])
			if absf(next_d - center_d) < 0.02:
				center_d = next_d
				break
			center_d = next_d
		pose = _path_pose(points, lengths, center_d, side, wall_dist, base_y)
		var inward_c: Vector3 = pose["inward"]
		var tangent_c: Vector3 = pose["tangent"]
		yaw = atan2(inward_c.x, inward_c.z) + yaw_jitter_rad
		metrics = _face_metrics(scale_f, yaw, tangent_c, inward_c)
		if not first and center_d + float(metrics["hi"]) > total:
			center_d = total - float(metrics["hi"])
			pose = _path_pose(points, lengths, center_d, side, wall_dist, base_y)
			inward_c = pose["inward"]
			tangent_c = pose["tangent"]
			yaw = atan2(inward_c.x, inward_c.z) + yaw_jitter_rad
			metrics = _face_metrics(scale_f, yaw, tangent_c, inward_c)
			ends_here = true
		var base: Vector3 = pose["pos"]
		var inward_final: Vector3 = inward_c
		base += inward_final * _rng.randf_range(-recess.y, -recess.x)
		base.y += _rng.randf_range(-height_jitter, height_jitter)
		_spawn_face(parent, base, inward_final, scale_f, yaw, tint, metrics)
		prev_right = center_d + float(metrics["hi"])
		first = false
		if ends_here or prev_right >= total - 0.05:
			break


## Punt desplaçat lateralment del camí a distància `dist`, amb la tangent i
## la normal cap endins (del mur cap al camí).
func _path_pose(points: Array, lengths: Array[float], dist: float, side: float,
		wall_dist: float, base_y: float) -> Dictionary:
	var remaining := clampf(dist, 0.0, 1e9)
	var seg_index := 0
	for i in range(lengths.size()):
		if remaining <= lengths[i] or i == lengths.size() - 1:
			seg_index = i
			break
		remaining -= lengths[i]
	var a: Vector3 = points[seg_index]
	var b: Vector3 = points[seg_index + 1]
	var seg_len := maxf(lengths[seg_index], 0.001)
	var t := clampf(remaining / seg_len, 0.0, 1.0)
	var tangent := Vector3((b.x - a.x) / seg_len, 0.0, (b.z - a.z) / seg_len)
	var side_vec := Vector3(tangent.z, 0.0, -tangent.x)
	var cx := lerpf(a.x, b.x, t)
	var cz := lerpf(a.z, b.z, t)
	var pos := Vector3(cx + side_vec.x * side * wall_dist, base_y,
		cz + side_vec.z * side * wall_dist)
	return {
		"pos": pos,
		"tangent": tangent,
		"inward": -side_vec * side,
	}


# ============================================================================
#  Col·locació d'una roca escanejada
# ============================================================================

## Extents horitzontals d'una `rock_face_01` orientada amb `yaw`, projectats
## sobre la tangent de la filada i sobre la normal cap endins.
func _face_metrics(scale_f: float, yaw: float, tangent: Vector3,
		inward: Vector3) -> Dictionary:
	var cy := cos(yaw)
	var sy := sin(yaw)
	var lo := INF
	var hi := -INF
	var max_in := -INF
	for cx: float in [FACE_X_MIN, FACE_X_MAX]:
		for cz: float in [FACE_Z_MIN, FACE_Z_MAX]:
			var wx := (cx * cy + cz * sy) * scale_f
			var wz := (-cx * sy + cz * cy) * scale_f
			var along := wx * tangent.x + wz * tangent.z
			lo = minf(lo, along)
			hi = maxf(hi, along)
			max_in = maxf(max_in, wx * inward.x + wz * inward.z)
	return {"lo": lo, "hi": hi, "max_in": max_in}


func _spawn_face(parent: Node3D, base: Vector3, inward: Vector3, scale_f: float,
		yaw: float, tint: Color, metrics: Dictionary) -> Node3D:
	var max_in: float = metrics["max_in"]
	var origin := base - inward * max_in
	# Petita inclinació perquè cap bloc no quedi perfectament vertical.
	var tilt := Vector3(_rng.randf_range(-FACE_TILT_JITTER, FACE_TILT_JITTER), 0.0,
		_rng.randf_range(-FACE_TILT_JITTER, FACE_TILT_JITTER))
	var node := ROCK_MODEL.spawn(parent, FACE_ID, Vector3(origin.x, base.y, origin.z),
		scale_f, yaw, tilt, true, tint)
	if node == null:
		_b.boulder(base, Vector3(FACE_HEIGHT * 0.8 * scale_f,
			FACE_HEIGHT * 0.9 * scale_f, 3.0 * scale_f), yaw, parent, "rock_dark")
	return node


func _spawn_small_rock(parent: Node3D, pos: Vector3, scale_f: float, yaw: float,
		tint: Color, collide: bool) -> Node3D:
	var node := ROCK_MODEL.spawn(parent, ROCK_ID, pos, scale_f, yaw, Vector3.ZERO,
		collide, tint)
	if node == null:
		_b.boulder(pos, Vector3(0.32 * scale_f, 0.15 * scale_f, 0.32 * scale_f),
			yaw, parent, "rock_dark")
	return node


func _spawn_boulder(parent: Node3D, pos: Vector3, scale_f: float, yaw: float,
		tint: Color) -> Node3D:
	var node := ROCK_MODEL.spawn(parent, BOULDER_ID, pos, scale_f, yaw,
		Vector3.ZERO, true, tint)
	if node == null:
		_b.boulder(pos, Vector3(2.0, 1.8, 2.0) * scale_f, yaw, parent, "rock_dark")
	return node
