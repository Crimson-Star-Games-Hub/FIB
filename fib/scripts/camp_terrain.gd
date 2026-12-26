class_name CampTerrain
extends RefCounted
## Terreny i traçat del **Camp dels Vàndalos**.
##
## El món és una clariana oval al mig del bosc (centre 0, −9; radis 25 m)
## envoltada de turons baixos que tanquen l'horitzó. El camí de terra ve del
## sud, serpenteja entre els arbres, creua la porta de la palissada (z ≈ 14)
## i arriba fins al clos del líder. Aquest mòdul és l'única font de veritat
## de les cotes (`height`) i del traçat (`PATH_POINTS`): el fan servir el
## terreny, el bosc, el camí, la palissada, els props i les proves.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

# --- Límits del món ---------------------------------------------------------
const HALF_X := 44.0
const Z0 := -55.0
const Z1 := 56.0
## Cel·la del terreny (1 m): la clariana és prou gran perquè la vora orgànica
## no faci escalons; el camí de terra és una cinta contínua a part.
const CELL := 1.0
const PATH_SPLINE_STEPS := 8
const PATH_TOP_OFFSET := 0.032
const PATH_EDGE_OFFSET := 0.011
const PATH_SHOULDER := 0.24
const PATH_NOISE_A := 0.15
const PATH_NOISE_B := 0.08

# --- Traçat del camí de terra (sud -> nord, dins la clariana) ---------------
const PATH_POINTS := [
	Vector2(-2.4, 55.5), Vector2(-3.2, 51.0), Vector2(1.6, 47.0),
	Vector2(4.4, 42.0), Vector2(3.2, 36.8), Vector2(-2.4, 32.4),
	Vector2(-5.0, 27.0), Vector2(-3.6, 22.0), Vector2(-0.8, 18.0),
	Vector2(0.0, 14.0), Vector2(0.0, 9.0), Vector2(-2.0, 3.2),
	Vector2(-3.2, -3.2), Vector2(-2.2, -9.0), Vector2(0.0, -15.0),
	Vector2(0.0, -20.5),
]
const PATH_HALF_WIDTH := 2.35
## El camí s'eixampla una mica en entrar a la clariana i a la zona del clos.
const PATH_WIDEN_Z0 := 16.0
const PATH_WIDEN_EXTRA := 0.9

# --- Clariana i relleu ------------------------------------------------------
const CLEARING_CENTER := Vector2(0.0, -9.0)
const CLEARING_RADIUS := Vector2(25.0, 25.0)
const CLEARING_EDGE_NOISE := 0.055
const RIM_START := 11.0
const RIM_HEIGHT := 2.9
const RIM_SOUTH_CORRIDOR := 0.14
const RIM_CORRIDOR_HALF := 7.5
const BOUND_HALF_X := 43.2
const BOUND_Z_MIN := -54.2
const BOUND_Z_MAX := 55.6


static func height(x: float, z: float) -> float:
	# Corona de turons baixos a mesura que ens acostem als límits del mapa.
	var ex := clampf((absf(x) - 35.0) / 9.0, 0.0, 1.0)
	var en := clampf((-z - 45.0) / 9.0, 0.0, 1.0)
	var es := clampf((z - 43.0) / 11.0, 0.0, 1.0)
	if absf(x) < RIM_CORRIDOR_HALF:
		var corridor := smoothstep(2.4, RIM_CORRIDOR_HALF, absf(x))
		es *= lerpf(RIM_SOUTH_CORRIDOR, 1.0, corridor)
	var rim := smoothstep(0.0, 1.0, maxf(ex, maxf(en, es)))
	var base := 0.16 * sin(x * 0.16 + 0.8) * cos(z * 0.12) \
		+ 0.07 * sin((x - z) * 0.27)
	var flat := maxf(clearing_weight(x, z), path_weight(x, z))
	base *= lerpf(1.0, 0.22, flat)
	return base + rim * rim * RIM_HEIGHT


static func clearing_weight(x: float, z: float) -> float:
	var dx := (x - CLEARING_CENTER.x) / CLEARING_RADIUS.x
	var dz := (z - CLEARING_CENTER.y) / CLEARING_RADIUS.y
	var a := atan2(dz, dx)
	var wob := CLEARING_EDGE_NOISE * (sin(a * 3.0 + 0.5) * 0.65 + sin(a * 5.0 - 1.1) * 0.35)
	var d := sqrt(dx * dx + dz * dz) + wob
	return clampf((1.0 - d) / 0.10, 0.0, 1.0)


static func path_weight(x: float, z: float) -> float:
	var d := distance_to_path(x, z)
	var w := path_half_width_at(z)
	return clampf((w + 0.35 - d) / 0.7, 0.0, 1.0)


## Amplada mínima (sense el soroll de vora) del camí segons la Z.
static func path_half_width_at(z: float) -> float:
	# Dins la clariana el camí és una pista de terra més ampla.
	var t := clampf((PATH_WIDEN_Z0 - z) / 8.0, 0.0, 1.0)
	return PATH_HALF_WIDTH + PATH_WIDEN_EXTRA * smoothstep(0.0, 1.0, t)


static func distance_to_path(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best := INF
	for i in range(PATH_POINTS.size() - 1):
		var a: Vector2 = PATH_POINTS[i]
		var b: Vector2 = PATH_POINTS[i + 1]
		var ab := b - a
		var len_sq := ab.length_squared()
		var t := 0.0 if len_sq < 0.000001 else clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best


static func path_point_at(z: float) -> Vector2:
	# Retorna el punt del camí amb la Z demanada (interpolació lineal).
	for i in range(PATH_POINTS.size() - 1):
		var a: Vector2 = PATH_POINTS[i]
		var b: Vector2 = PATH_POINTS[i + 1]
		if (z <= a.y and z >= b.y) or (z >= a.y and z <= b.y):
			var t := 0.0 if absf(a.y - b.y) < 0.0001 else (z - a.y) / (b.y - a.y)
			return a.lerp(b, clampf(t, 0.0, 1.0))
	return PATH_POINTS[0]


static func is_on_path(x: float, z: float, margin: float = 0.0) -> bool:
	return distance_to_path(x, z) <= path_half_width_at(z) + margin


## Munta la malla del terreny amb tres superfícies (bosc, clariana i camí) i
## la seva col·lisió trimesh. Retorna el node `Terreny`.
func build(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Terreny"
	parent.add_child(root)

	var mats := {
		"forest": PBR_LIBRARY.make(&"camp_forest_soil"),
		"clearing": PBR_LIBRARY.make(&"camp_clearing"),
	}
	var st := {}
	for key in mats:
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		st[key] = s
	var faces := PackedVector3Array()
	var cols := int(round((HALF_X * 2.0) / CELL))
	var rows := int(round((Z1 - Z0) / CELL))
	for iz in range(rows):
		var za := Z0 + float(iz) * CELL
		var zb := za + CELL
		for ix in range(cols):
			var xa := -HALF_X + float(ix) * CELL
			var xb := xa + CELL
			var cx := (xa + xb) * 0.5
			var cz := (za + zb) * 0.5
			var v00 := Vector3(xa, height(xa, za), za)
			var v10 := Vector3(xb, height(xb, za), za)
			var v01 := Vector3(xa, height(xa, zb), zb)
			var v11 := Vector3(xb, height(xb, zb), zb)
			var key := _surface_key(cx, cz)
			var surface: SurfaceTool = st[key]
			_add_tri(surface, faces, v00, v10, v11)
			_add_tri(surface, faces, v00, v11, v01)

	var mesh := ArrayMesh.new()
	for key in ["forest", "clearing"]:
		var surface: SurfaceTool = st[key]
		surface.generate_normals()
		surface.generate_tangents()
		var before := mesh.get_surface_count()
		surface.commit(mesh)
		if mesh.get_surface_count() > before:
			mesh.surface_set_material(mesh.get_surface_count() - 1, mats[key])
	var mi := MeshInstance3D.new()
	mi.name = "MallaTerreny"
	mi.mesh = mesh
	root.add_child(mi)
	_build_path_ribbon(root, PBR_LIBRARY.make(&"camp_path"))

	var body := StaticBody3D.new()
	body.name = "ColisioTerreny"
	root.add_child(body)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	return root


## Cinta contínua del camí de terra: interpolació Catmull-Rom pels punts del
## traçat, vores laterals amb soroll suau i llengües exteriors que baixen fins
## al terreny. Així el camí té una vora orgànica i no pas escalons de graella.
func _build_path_ribbon(root: Node3D, mat: Material) -> void:
	var samples := _spline_samples()
	if samples.size() < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cum := 0.0
	var prev_center: Vector2 = samples[0]
	# Cinc carrils per secció: llengua exterior, espatlla, centre, espatlla i
	# llengua exterior. Les llengües baixen gairebé fins al nivell del terreny.
	var lanes := [-1.0, -0.9, 0.0, 0.9, 1.0]
	var heights := [PATH_EDGE_OFFSET, PATH_TOP_OFFSET - 0.004, PATH_TOP_OFFSET,
		PATH_TOP_OFFSET - 0.004, PATH_EDGE_OFFSET]
	var rows: Array = []
	for i in range(samples.size()):
		var p: Vector2 = samples[i]
		cum += p.distance_to(prev_center)
		prev_center = p
		var a: Vector2 = samples[maxi(i - 1, 0)]
		var b: Vector2 = samples[mini(i + 1, samples.size() - 1)]
		var dir := (b - a)
		if dir.length_squared() < 0.0001:
			dir = Vector2(0.0, -1.0)
		dir = dir.normalized()
		var side := Vector2(-dir.y, dir.x)
		var half := path_half_width_at(p.y) + PATH_NOISE_A * sin(cum * 0.55) \
			+ PATH_NOISE_B * sin(cum * 1.37 + 1.7)
		var edge_left := half + 0.05 * sin(cum * 0.9 + 0.6) + PATH_SHOULDER
		var edge_right := half + 0.05 * sin(cum * 1.1 - 0.9) + PATH_SHOULDER
		var row: Array[Vector3] = []
		for k in range(lanes.size()):
			var f: float = lanes[k]
			var lateral := f * (edge_left if f < 0.0 else edge_right)
			# Els carrils interiors no arriben a la llengua exterior.
			if absf(f) < 0.5:
				lateral = 0.0
			elif absf(f) < 0.95:
				lateral = signf(f) * (half - 0.06)
			var q := p + side * lateral
			var y: float = height(q.x, q.y) + float(heights[k])
			row.append(Vector3(q.x, y, q.y))
		rows.append(row)
	for i in range(rows.size() - 1):
		var ra: Array = rows[i]
		var rb: Array = rows[i + 1]
		for k in range(lanes.size() - 1):
			var a0: Vector3 = ra[k]
			var a1: Vector3 = ra[k + 1]
			var b0: Vector3 = rb[k]
			var b1: Vector3 = rb[k + 1]
			for tri in [[a0, b0, b1], [a0, b1, a1]]:
				_ribbon_tri(st, tri[0], tri[1], tri[2])
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "CamiDeTerra"
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)


static func _spline_samples() -> Array[Vector2]:
	var out: Array[Vector2] = []
	var n := PATH_POINTS.size()
	for i in range(n - 1):
		var p0: Vector2 = PATH_POINTS[maxi(i - 1, 0)]
		var p1: Vector2 = PATH_POINTS[i]
		var p2: Vector2 = PATH_POINTS[i + 1]
		var p3: Vector2 = PATH_POINTS[mini(i + 2, n - 1)]
		for k in range(PATH_SPLINE_STEPS):
			var t := float(k) / float(PATH_SPLINE_STEPS)
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t
				+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
				+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(PATH_POINTS[n - 1])
	return out


static func _ribbon_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for p in [a, b, c]:
		st.set_uv(Vector2(p.x, p.z) * 0.25)
		st.add_vertex(p)


static func _surface_key(x: float, z: float) -> String:
	# La clariana té una vora irregular (soroll per trencar l'el·lipse).
	var cw := clearing_weight(x, z)
	var n := 0.06 * sin(x * 0.7 + 0.3) * cos(z * 0.6 - 0.4)
	if cw + n > 0.5:
		return "clearing"
	return "forest"


static func _add_tri(surface: SurfaceTool, faces: PackedVector3Array,
		a: Vector3, b: Vector3, c: Vector3) -> void:
	surface.set_uv(Vector2(a.x, a.z) * 0.2)
	surface.add_vertex(a)
	surface.set_uv(Vector2(b.x, b.z) * 0.2)
	surface.add_vertex(b)
	surface.set_uv(Vector2(c.x, c.z) * 0.2)
	surface.add_vertex(c)
	faces.append(a)
	faces.append(b)
	faces.append(c)
