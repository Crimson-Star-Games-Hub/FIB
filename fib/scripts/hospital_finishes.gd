class_name HospitalFinishes
extends RefCounted
## Acabats de l'interior de l'Hospital Central: terratzo i vinil del terra,
## pintura que salta, sòcol de rajola vidrada, cel ras de plaques i cortines.
## La planta i les col·lisions segueixen sent de `HospitalShell`.

const DADO_H := 1.25
## Cel ras: alçada, mida de la placa i part de plaques que han caigut.
const CEILING_Y := 5.88
const PANEL := 1.2
const MISSING := 0.13
const TILTED := 0.035
const FLOOR_Y := 0.042
## Mitja amplada del passadís, que té el terra de vinil a escacs.
const CORRIDOR_HALF := 7.9
## Caixa dels ascensors, que puja a través del cel ras.
const LIFT_RECT := Rect2(6.7, 0.4, 2.6, 6.7)


static func wall_paint() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_HospitalPaint", {
		"layer": "plaster001", "layer_amount": 0.84, "layer_tint": Color(0.68, 0.70, 0.61), "layer_scale": 0.36,
		"folder": "concrete034", "tint": Color(0.50, 0.46, 0.39), "roughness": 0.84, "uv_scale": 0.45, "normal": 1.0,
		"edge_strength": 0.0, "streak_noise": true, "streak": 0.38, "grime_color": Color(0.13, 0.115, 0.085),
		"grime_amount": 0.55, "variation": 0.14, "low_damp": 0.12})


static func dado_tiles() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("concrete036", Vector2(0.15, 0.15),
		[Color(0.40, 0.49, 0.43), Color(0.40, 0.49, 0.43), Color(0.12, 0.20, 0.17)],
		{"grain_amount": 0.12, "gloss": 0.85, "wear": 0.2, "cap_height": DADO_H, "cap_size": 0.10,
		"dirt_amount": 0.62, "broken_amount": 0.016})


static func terrazzo() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("terrazzo005", Vector2(0.40, 0.40),
		[Color(0.41, 0.385, 0.33), Color(0.41, 0.385, 0.33), Color(0.41, 0.385, 0.33)],
		{"grain_amount": 0.85, "tex_scale": 1.1, "gloss": 0.66, "wear": 0.55, "dirt_amount": 0.62,
		"broken_amount": 0.010, "puddle_amount": 0.55})


static func corridor_vinyl() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("terrazzo005", Vector2(0.40, 0.40),
		[Color(0.47, 0.445, 0.38), Color(0.20, 0.26, 0.235), Color(0.20, 0.26, 0.235)],
		{"pattern": 4, "grain_amount": 0.55, "tex_scale": 1.1, "gloss": 0.70, "wear": 0.65,
		"dirt_amount": 0.60, "broken_amount": 0.012, "puddle_amount": 0.55})


static func ceiling_panels() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("plaster001", Vector2(0.60, 0.60),
		[Color(0.68, 0.67, 0.61), Color(0.68, 0.67, 0.61), Color(0.68, 0.67, 0.61)],
		{"joint": 0.009, "joint_color": Color(0.42, 0.43, 0.41), "grain_amount": 0.35, "tex_scale": 1.6,
		"gloss": 0.05, "wear": 0.0, "dirt_amount": 0.62, "dirt_color": Color(0.27, 0.19, 0.10), "broken_amount": 0.0})


## Terra: dues làmines a la mateixa cota que no es trepitgen (passadís i ales).
static func build_floor(parent: Node3D, size: Vector2) -> void:
	var side := (size.x * 0.5 - CORRIDOR_HALF)
	var wing := terrazzo()
	_sheet(parent, Vector2(CORRIDOR_HALF * 2.0, size.y), 0.0, corridor_vinyl(), "TerraPassadis")
	for s in [-1.0, 1.0]:
		_sheet(parent, Vector2(side, size.y), float(s) * (CORRIDOR_HALF + side * 0.5), wing, "TerraAla")


static func _sheet(parent: Node3D, size: Vector2, x: float, mat: Material, node_name: String) -> void:
	var plane := PlaneMesh.new()
	plane.size = size
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = plane
	mi.position = Vector3(x, FLOOR_Y, 0)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


## Cel ras de plaques amb perfils vistos. On han caigut es veuen els conductes
## i la llosa. `opening` és el forat de la caixa d'escales.
static func build_ceiling(parent: Node3D, half: Vector2, opening: Rect2, metal: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261230
	var noise := FastNoiseLite.new()
	noise.seed = 71
	noise.frequency = 0.085
	var panels := SurfaceTool.new()
	panels.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rails := SurfaceTool.new()
	rails.begin(Mesh.PRIMITIVE_TRIANGLES)
	var holes := [opening.grow(0.12), LIFT_RECT]
	var nx := int(ceil(half.x / PANEL))
	var nz := int(ceil(half.y / PANEL))
	for ix in range(-nx, nx):
		for iz in range(-nz, nz):
			var rect := Rect2(ix * PANEL, iz * PANEL, PANEL, PANEL)
			if holes.any(func(h): return h.intersects(rect)):
				_rim(panels, rect, holes)
				continue
			var center := rect.get_center()
			var n := noise.get_noise_2d(center.x, center.y) * 0.5 + 0.5
			if rng.randf() < MISSING * smoothstep(0.46, 0.66, n) * 5.0:
				continue
			var tilt := Vector2.ZERO
			if rng.randf() < TILTED:
				tilt = Vector2(rng.randf_range(0.04, 0.22), 0.0) if rng.randf() < 0.5 else Vector2(0.0, rng.randf_range(0.04, 0.22))
			_panel(panels, rect, tilt)
	for i in range(-nx, nx + 1):
		_rail(rails, Vector3(i * PANEL, CEILING_Y - 0.004, 0), Vector3(0.028, 0.035, half.y * 2.0), holes)
	for i in range(-nz, nz + 1):
		_rail(rails, Vector3(0, CEILING_Y - 0.002, i * PANEL), Vector3(half.x * 2.0, 0.033, 0.026), holes)
	_commit(parent, panels, ceiling_panels(), "CelRas")
	_commit(parent, rails, metal, "PerfilsCelRas")


static func _commit(parent: Node3D, st: SurfaceTool, mat: Material, node_name: String) -> void:
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta(&"fib_envelope", true)
	parent.add_child(mi)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	for v in [a, b, c, a, c, d]:
		st.set_uv(Vector2(v.x, v.z))
		st.add_vertex(v)


## Placa mirant avall; si ha cedit, una vora penja del perfil.
static func _panel(st: SurfaceTool, r: Rect2, tilt: Vector2) -> void:
	var y := CEILING_Y + 0.008
	_quad(st, Vector3(r.position.x, y, r.position.y), Vector3(r.position.x, y - tilt.y, r.end.y),
		Vector3(r.end.x, y - tilt.x - tilt.y, r.end.y), Vector3(r.end.x, y - tilt.x, r.position.y))


## Tros de placa retallada arran d'un forat.
static func _rim(st: SurfaceTool, r: Rect2, holes: Array) -> void:
	for hole: Rect2 in holes:
		if not hole.intersects(r):
			continue
		var x0 := maxf(r.position.x, hole.position.x)
		var x1 := minf(r.end.x, hole.end.x)
		for part in [Rect2(r.position.x, r.position.y, x0 - r.position.x, r.size.y),
				Rect2(x1, r.position.y, r.end.x - x1, r.size.y),
				Rect2(x0, r.position.y, x1 - x0, hole.position.y - r.position.y),
				Rect2(x0, hole.end.y, x1 - x0, r.end.y - hole.end.y)]:
			if part.size.x > 0.01 and part.size.y > 0.01:
				_panel(st, part, Vector2.ZERO)
		return


static func _rail(st: SurfaceTool, pos: Vector3, size: Vector3, holes: Array) -> void:
	var along_x := size.x > size.z
	var gaps: Array = []
	for hole: Rect2 in holes:
		if along_x and pos.z > hole.position.y and pos.z < hole.end.y:
			gaps.append(Vector2(hole.position.x, hole.end.x))
		elif not along_x and pos.x > hole.position.x and pos.x < hole.end.x:
			gaps.append(Vector2(hole.position.y, hole.end.y))
	var half := (size.x if along_x else size.z) * 0.5
	gaps.sort_custom(func(a, b): return a.x < b.x)
	for seg in MeshFactory.segments_outside(-half, half, gaps):
		var lo := pos - size * 0.5
		var hi := pos + size * 0.5
		if along_x:
			lo.x = seg.x
			hi.x = seg.y
		else:
			lo.z = seg.x
			hi.z = seg.y
		_quad(st, Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, lo.y, lo.z))
		if along_x:
			_quad(st, Vector3(lo.x, hi.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(lo.x, lo.y, hi.z))
			_quad(st, Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z))
		else:
			_quad(st, Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z))
			_quad(st, Vector3(lo.x, hi.y, lo.z), Vector3(lo.x, hi.y, hi.z), Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, lo.y, lo.z))


## Roba de les cortines: opaca, de dues cares i amb la trama del teixit.
static func curtain_cloth() -> StandardMaterial3D:
	var mat := MaterialFactory.make_fabric(Color(0.46, 0.60, 0.52), 46)
	mat.resource_name = "MAT_HospitalCurtain"
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.backlight_enabled = true
	mat.backlight = Color(0.16, 0.20, 0.17)
	return mat


## Cortina recollida en plecs, amb la vora de baix esfilagarsada.
static func curtain_mesh(width: float, height: float, seed_value: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var phase := rng.randf_range(0.0, TAU)
	var folds := maxf(3.0, width / 0.17)
	var cols := int(folds * 6.0)
	var rows := 6
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(rows + 1):
		var v := float(row) / rows
		for col in range(cols + 1):
			var u := float(col) / cols
			var a := u * folds * TAU + phase
			var depth := (0.028 + 0.030 * v) * (sin(a) + 0.35 * sin(a * 0.43 + 1.7))
			var x := (u - 0.5) * width * (1.0 - 0.05 * v) + 0.012 * v * sin(a * 0.5)
			var hem := 0.05 * sin(u * 9.0 + phase) * v if row == rows else 0.0
			st.set_uv(Vector2(u * width * 1.5, v * height))
			st.add_vertex(Vector3(x, -v * height + hem, depth))
	for row in range(rows):
		for col in range(cols):
			var i := row * (cols + 1) + col
			for k in [i, i + 1, i + cols + 1, i + 1, i + cols + 2, i + cols + 1]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()
