class_name RasoRoadBuilder
extends RefCounted
## Construcció unificada de les calçades d'El Raso: cintes contínues
## (`SurfaceTool`) que segueixen el relleu, amb el mateix material PBR
## (`asphalt026c`) i projecció triplanar en coordenades de món perquè totes
## les carreteres del poble i del bosc tinguin exactament la mateixa textura,
## densitat i to. També genera làmines planes a partir de polgons (per
## retallar les llosanes de formigó de l'esplanada al pas de la carretera).

const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

const ROAD_TOP_OFFSET := 0.06
const SHOULDER_TOP_OFFSET := 0.042
const ROAD_BOTTOM_OFFSET := -0.015
const UV_SCALE := 0.14
const PAINT_OFFSET := 0.003

static var _asphalt_material: StandardMaterial3D
static var _gravel_material: StandardMaterial3D


## Material únic d'asfalt per a totes les carreteres d'El Raso. Reaprofita
## l'asfalt PBR del bosc (`forest_asphalt`) i el passa a triplanar de món
## perquè les caixes de carrer i les cintes del bosc no tinguin costures.
static func asphalt_material() -> Material:
	if _asphalt_material == null:
		var base := PBR_LIBRARY.make(&"forest_asphalt")
		var mat := base.duplicate() as StandardMaterial3D
		if mat != null:
			mat.resource_name = "MAT_RasoRoadAsphalt"
			mat.albedo_color = Color(0.022, 0.024, 0.027)
			mat.uv1_world_triplanar = true
			mat.uv1_triplanar_sharpness = 1.0
			mat.uv1_scale = Vector3.ONE * UV_SCALE
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			# Asfalt mat: sense lluentor especular que, amb el sol baix, feia
			# que unes orientacions semblessin de formigó i d'altres fosques.
			mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			_asphalt_material = mat
		else:
			_asphalt_material = base
	return _asphalt_material


static func gravel_material() -> Material:
	if _gravel_material == null:
		var base := PBR_LIBRARY.make(&"forest_gravel")
		var mat := base.duplicate() as StandardMaterial3D
		if mat != null:
			mat.resource_name = "MAT_RasoRoadGravel"
			mat.uv1_world_triplanar = true
			mat.uv1_triplanar_sharpness = 1.0
			mat.uv1_scale = Vector3.ONE * UV_SCALE
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			_gravel_material = mat
		else:
			_gravel_material = base
	return _gravel_material


static func terrain_normal(x: float, z: float) -> Vector3:
	var e := 0.5
	var hx := TERRAIN_SCRIPT.height(x + e, z) - TERRAIN_SCRIPT.height(x - e, z)
	var hz := TERRAIN_SCRIPT.height(x, z + e) - TERRAIN_SCRIPT.height(x, z - e)
	return Vector3(-hx, 2.0 * e, -hz).normalized()


static func ground_point(p: Vector2, offset: float) -> Vector3:
	return Vector3(p.x, TERRAIN_SCRIPT.ground_y(p.x, p.y) + offset, p.y)


static func path_tangent(pts: Array[Vector2], i: int) -> Vector2:
	var prev := pts[maxi(i - 1, 0)]
	var nxt := pts[mini(i + 1, pts.size() - 1)]
	var d := nxt - prev
	if d.length_squared() < 0.0001:
		return Vector2(0.0, 1.0)
	return d.normalized()


static func path_right(dir: Vector2) -> Vector2:
	return Vector2(dir.y, -dir.x).normalized()


static func path_cumulative(pts: Array[Vector2]) -> PackedFloat32Array:
	var cum := PackedFloat32Array()
	cum.resize(pts.size())
	if pts.is_empty():
		return cum
	cum[0] = 0.0
	for i in range(1, pts.size()):
		cum[i] = cum[i - 1] + pts[i - 1].distance_to(pts[i])
	return cum


static func path_sample(pts: Array[Vector2], cum: PackedFloat32Array, s: float) -> Dictionary:
	if pts.size() < 2 or cum.size() < 2:
		return {"pos": Vector2.ZERO, "dir": Vector2(0.0, 1.0)}
	var total := cum[cum.size() - 1]
	var d := clampf(s, 0.0, total)
	var idx := 0
	while idx < cum.size() - 2 and cum[idx + 1] < d:
		idx += 1
	var seg := cum[idx + 1] - cum[idx]
	var t := 0.0 if seg <= 0.0001 else clampf((d - cum[idx]) / seg, 0.0, 1.0)
	var p := pts[idx].lerp(pts[idx + 1], t)
	var tangent := (pts[idx + 1] - pts[idx]).normalized()
	return {"pos": p, "dir": tangent}


static func path_prefix_x(pts: Array[Vector2], max_x: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in pts:
		if p.x <= max_x:
			out.append(p)
		else:
			if not out.is_empty():
				var prev := out[out.size() - 1]
				var t := clampf((max_x - prev.x) / maxf(p.x - prev.x, 0.0001), 0.0, 1.0)
				out.append(prev.lerp(p, t))
			break
	return out


## Prefix d'una polilínia fins a una coordenada Z (el recorregut ha de tenir la
## Z creixent). Serveix per aturar els vorals de grava abans d'entrar al poble.
static func path_prefix_z(pts: Array[Vector2], max_z: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for p in pts:
		if p.y <= max_z:
			out.append(p)
		else:
			if not out.is_empty():
				var prev := out[out.size() - 1]
				var t := clampf((max_z - prev.y) / maxf(p.y - prev.y, 0.0001), 0.0, 1.0)
				out.append(prev.lerp(p, t))
			break
	return out


static func build_ribbon(parent: Node3D, node_name: String, pts: Array[Vector2],
		left_off: float, right_off: float, top_offset: float, mat: Material,
		cap_ends: bool = false) -> MeshInstance3D:
	if pts.size() < 2:
		return null
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(pts.size() - 1):
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var d0 := path_tangent(pts, i)
		var d1 := path_tangent(pts, i + 1)
		var r0 := path_right(d0)
		var r1 := path_right(d1)
		var a := p0 + r0 * left_off
		var b := p0 + r0 * right_off
		var c := p1 + r1 * right_off
		var d := p1 + r1 * left_off
		var at := ground_point(a, top_offset)
		var bt := ground_point(b, top_offset)
		var ct := ground_point(c, top_offset)
		var dt := ground_point(d, top_offset)
		var ab := ground_point(a, ROAD_BOTTOM_OFFSET)
		var bb := ground_point(b, ROAD_BOTTOM_OFFSET)
		var cb := ground_point(c, ROAD_BOTTOM_OFFSET)
		var db := ground_point(d, ROAD_BOTTOM_OFFSET)
		var mid := (p0 + p1) * 0.5
		var up := terrain_normal(mid.x, mid.y)
		var side_l := Vector3(-r0.x, 0.0, -r0.y)
		var side_r := Vector3(r1.x, 0.0, r1.y)
		_ribbon_quad(st, at, bt, ct, dt, up)
		_ribbon_quad(st, at, dt, db, ab, side_l)
		_ribbon_quad(st, bt, bb, cb, ct, side_r)
	if cap_ends:
		# Tanca els dos extrems amb una cara vertical perquè les cintes de
		# vorera i vora no quedin buides quan s'acaben contra un altre paviment.
		_add_ribbon_end_cap(st, pts[0], path_tangent(pts, 0), left_off, right_off,
			top_offset, false)
		_add_ribbon_end_cap(st, pts[pts.size() - 1],
			path_tangent(pts, pts.size() - 1), left_off, right_off, top_offset, true)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := st.commit()
	if mesh == null:
		return null
	mi.material_override = mat
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _add_ribbon_end_cap(st: SurfaceTool, p: Vector2, tangent: Vector2,
		left_off: float, right_off: float, top_offset: float,
		facing_forward: bool) -> void:
	var right := path_right(tangent)
	var a := p + right * left_off
	var b := p + right * right_off
	var at := ground_point(a, top_offset)
	var bt := ground_point(b, top_offset)
	var ab := ground_point(a, ROAD_BOTTOM_OFFSET)
	var bb := ground_point(b, ROAD_BOTTOM_OFFSET)
	var dir := tangent if facing_forward else -tangent
	var normal := Vector3(dir.x, 0.0, dir.y).normalized()
	if facing_forward:
		_ribbon_quad(st, at, ab, bb, bt, normal)
	else:
		_ribbon_quad(st, at, bt, bb, ab, normal)


static func place_box(parent: Node3D, pos2: Vector2, dir2: Vector2, yaw_offset: float,
		size: Vector3, mat: Material, top_offset: float = ROAD_TOP_OFFSET) -> MeshInstance3D:
	var dir := dir2.rotated(yaw_offset)
	var up := terrain_normal(pos2.x, pos2.y)
	var fwd := Vector3(dir.x, 0.0, dir.y)
	fwd = (fwd - up * fwd.dot(up)).normalized()
	var right := up.cross(fwd).normalized()
	fwd = right.cross(up).normalized()
	var origin := Vector3(pos2.x,
		TERRAIN_SCRIPT.ground_y(pos2.x, pos2.y) + top_offset + PAINT_OFFSET, pos2.y)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.material_override = mat
	mi.transform = Transform3D(Basis(right, up, fwd), origin)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func place_mark(parent: Node3D, pts: Array[Vector2], cum: PackedFloat32Array,
		s: float, lateral: float, size: Vector3, mat: Material) -> MeshInstance3D:
	var sample := path_sample(pts, cum, s)
	var pos: Vector2 = sample["pos"]
	var dir: Vector2 = sample["dir"]
	return place_box(parent, pos + path_right(dir) * lateral, dir, 0.0, size, mat)


## Polígon tancat que envolta una cinta de carretera (per retallar llosanes).
static func ribbon_polygon(pts: Array[Vector2], half_width: float) -> PackedVector2Array:
	var left: Array[Vector2] = []
	var right: Array[Vector2] = []
	for i in range(pts.size()):
		var t := path_tangent(pts, i)
		var r := path_right(t)
		left.append(pts[i] - r * half_width)
		right.append(pts[i] + r * half_width)
	var poly := PackedVector2Array()
	for p in left:
		poly.append(p)
	for i in range(right.size() - 1, -1, -1):
		poly.append(right[i])
	return poly


## Construeix una o més làmines planes (amb gruix) a partir de polígons en XZ.
## Els vèrtexs es posen en coordenades de món perquè el material PBR triplanar
## mantingui la mateixa densitat que als carrers.
static func build_slab_polygons(parent: Node3D, node_name: String, polygons: Array,
		top_y: float, bottom_y: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var added := false
	for raw in polygons:
		var poly: PackedVector2Array = raw
		if poly.size() < 3:
			continue
		var tri := Geometry2D.triangulate_polygon(poly)
		if tri.is_empty():
			continue
		added = true
		for k in range(0, tri.size(), 3):
			var p0 := poly[tri[k]]
			var p1 := poly[tri[k + 1]]
			var p2 := poly[tri[k + 2]]
			var v0 := Vector3(p0.x, top_y, p0.y)
			var v1 := Vector3(p1.x, top_y, p1.y)
			var v2 := Vector3(p2.x, top_y, p2.y)
			# Assegura la cara de dalt cap amunt (cross.y > 0).
			if (v1 - v0).cross(v2 - v0).y < 0.0:
				var tmp := v1
				v1 = v2
				v2 = tmp
			_ribbon_vertex(st, v0, Vector2(v0.x, v0.z) * UV_SCALE, Vector3.UP)
			_ribbon_vertex(st, v1, Vector2(v1.x, v1.z) * UV_SCALE, Vector3.UP)
			_ribbon_vertex(st, v2, Vector2(v2.x, v2.z) * UV_SCALE, Vector3.UP)
		var area2 := 0.0
		for i in range(poly.size()):
			var a := poly[i]
			var b := poly[(i + 1) % poly.size()]
			area2 += a.x * b.y - b.x * a.y
		for i in range(poly.size()):
			var a2 := poly[i]
			var b2 := poly[(i + 1) % poly.size()]
			var d2 := b2 - a2
			if d2.length_squared() < 0.000001:
				continue
			var n2 := Vector2(d2.y, -d2.x) if area2 >= 0.0 else Vector2(-d2.y, d2.x)
			var normal := Vector3(n2.x, 0.0, n2.y).normalized()
			var at := Vector3(a2.x, top_y, a2.y)
			var bt := Vector3(b2.x, top_y, b2.y)
			var ab := Vector3(a2.x, bottom_y, a2.y)
			var bb := Vector3(b2.x, bottom_y, b2.y)
			_ribbon_quad(st, at, bt, bb, ab, normal)
	if not added:
		st.commit()
		return null
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := st.commit()
	if mesh == null:
		return null
	var mat_dup := mat.duplicate() as StandardMaterial3D
	if mat_dup != null:
		mat_dup.cull_mode = BaseMaterial3D.CULL_DISABLED
		mi.material_override = mat_dup
	else:
		mi.material_override = mat
	mi.mesh = mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _ribbon_vertex(st: SurfaceTool, pos: Vector3, uv: Vector2, normal: Vector3) -> void:
	st.set_normal(normal)
	st.set_uv(uv)
	st.add_vertex(pos)


static func _ribbon_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3) -> void:
	var uvs := [Vector2(a.x, a.z) * UV_SCALE, Vector2(b.x, b.z) * UV_SCALE,
		Vector2(c.x, c.z) * UV_SCALE, Vector2(d.x, d.z) * UV_SCALE]
	var pts := [a, b, c, d]
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_normal(normal)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])
