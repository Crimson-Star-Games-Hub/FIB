extends RefCounted
## Ciutat llunyana de les maquetes: cases d'una sola malla (parets i teulades, amb les finestres, els
## balcons i la brutícia dibuixats per `far_facade.gdshader`) repartides fora del forat on hi ha les peces de veritat. Són cares: no s'hi arriba mai.
##
##   {"pas": 15.0, "radi": 210.0, "mida": [8, 13], "alt": [6, 10], "planta": 3.0, "plana": false,
##    "buit": 0.2, "paret": "MAT_...", "teulada": "MAT_...", "marge": 12.0,
##    "sense": [[x0, x1, z0, z1], ...], "y": 0.0}

const FACADE := preload("res://shaders/far_facade.gdshader")
const ROOF_RISE := 0.28
const EAVE := 0.35
## Part de les cases del fons que ja no tenen teulada, i trams de paret amb alçada pròpia per costat.
const RUIN_SHARE := 0.42
const RUIN_STEPS := 4
const WALL_THICK := 0.35
## Alçada a partir de la qual un bloc del fons és gairebé sempre ruïna, i quant més.
const TALL := 16.0
const TALL_RUIN := 1.9
## Casetó d'escala dels terrats: mida i alçada.
const HUT := Vector3(3.4, 2.5, 2.8)


static func build(parent: Node3D, cfg: Dictionary, hole: Array) -> void:
	place(parent, cfg, shape(cfg, hole), "Ciutat")


## Triangles de les cases del fons: [parets, teulades]. Només dades: serveix en un altre fil.
static func shape(cfg: Dictionary, hole: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1905
	var walls := SurfaceTool.new()
	var roofs := SurfaceTool.new()
	for st: SurfaceTool in [walls, roofs]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step: float = cfg.get("pas", 15.0)
	var radius: float = cfg.get("radi", 210.0)
	var margin: float = cfg.get("marge", 12.0)
	var closed: Array = cfg.get("sense", []).duplicate()
	closed.append([hole[0] - margin, hole[1] + margin, hole[2] - margin, hole[3] + margin])
	var n := int(radius / step)
	for ix in range(-n, n + 1):
		for iz in range(-n, n + 1):
			var at := Vector3(ix * step + rng.randf_range(-1.5, 1.5), cfg.get("y", 0.0) - 0.4, iz * step + rng.randf_range(-1.5, 1.5))
			var wide: Array = cfg.get("mida", [8.0, 13.0])
			var tall: Array = cfg.get("alt", [6.0, 10.0])
			var size := Vector3(rng.randf_range(wide[0], wide[1]), rng.randf_range(tall[0], tall[1]), rng.randf_range(wide[0], wide[1]))
			var skip := rng.randf() < float(cfg.get("buit", 0.2))
			if skip or Vector2(at.x, at.z).length() > radius or _inside(at, closed):
				continue
			# Un bloc alt i sencer, a contrallum, és una capsa: la majoria han perdut els pisos de dalt.
			var share := float(cfg.get("ruina", RUIN_SHARE)) * (TALL_RUIN if size.y > TALL else 1.0)
			if rng.randf() < share:
				_ruin(walls, Transform3D(Basis(), at), size, cfg, rng)
			else:
				_house(walls, roofs, Transform3D(Basis(), at), size, cfg, rng.randf())
				if cfg.get("plana", false):
					var off := Vector3(rng.randf_range(-0.28, 0.28) * size.x, size.y, rng.randf_range(-0.28, 0.28) * size.z)
					_house(walls, roofs, Transform3D(Basis(), at + off), HUT * rng.randf_range(0.8, 1.3), cfg, rng.randf())
	return [_arrays(walls), _arrays(roofs)]


## Posa el que ha calculat `shape` o `shape_masses`.
static func place(parent: Node3D, cfg: Dictionary, shapes: Array, prefix: String) -> void:
	_commit(parent, shapes[0], _facade(cfg), prefix + "Parets")
	_commit(parent, shapes[1], CityMaterialLibrary.get_material(cfg["teulada"]), prefix + "Teulades")


## La façana fa servir les textures i el desgast del material de paret de la ciutat.
static func _facade(cfg: Dictionary) -> Material:
	var source := CityMaterialLibrary.get_material(cfg["paret"]) as ShaderMaterial
	if source == null:
		return CityMaterialLibrary.get_material(cfg["paret"])
	var mat := ShaderMaterial.new()
	mat.shader = FACADE
	mat.resource_name = "FacanaLlunyana"
	var coat := float(source.get_shader_parameter("layer_amount") if source.get_shader_parameter("layer_amount") != null else 0.0) > 0.3
	var keys := {"albedo_tex": "albedo_tex", "normal_tex": "normal_tex", "tint": "tint", "uv_scale": "uv_scale", "decay": "decay"}
	if coat:
		keys = {"albedo_tex": "layer_albedo", "normal_tex": "layer_normal", "tint": "layer_tint", "uv_scale": "layer_scale", "decay": "decay",
			"under_tex": "albedo_tex", "under_tint": "tint", "under_scale": "uv_scale"}
	for key: String in keys:
		var value: Variant = source.get_shader_parameter(keys[key])
		if value != null:
			mat.set_shader_parameter(key, value)
	mat.set_shader_parameter("has_under", coat)
	mat.set_shader_parameter("decay_mask", CityMaterialLibrary.DECAY_MASK)
	mat.set_shader_parameter("floor_h", float(cfg.get("planta", 3.0)))
	mat.set_shader_parameter("bay", float(cfg.get("pany", 2.8)))
	return mat


static func _inside(at: Vector3, rects: Array) -> bool:
	return rects.any(func(r: Array) -> bool: return at.x > r[0] and at.x < r[1] and at.z > r[2] and at.z < r[3])


static func _house(walls: SurfaceTool, roofs: SurfaceTool, at: Transform3D, size: Vector3,
		cfg: Dictionary, seed: float) -> void:
	var hx := size.x * 0.5
	var hz := size.z * 0.5
	var ring := [Vector3(-hx, 0, hz), Vector3(hx, 0, hz), Vector3(hx, 0, -hz), Vector3(-hx, 0, -hz)]
	var up := Vector3.UP * size.y
	for i in 4:
		var a: Vector3 = at * ring[i]
		var b: Vector3 = at * ring[(i + 1) % 4]
		_wall(walls, a, b, size.y, size.y, Color(seed, 0.0, 0.0))
	if cfg.get("plana", false):
		_quad(roofs, at * (ring[0] + up), at * (ring[1] + up), at * (ring[2] + up), at * (ring[3] + up))
		return
	var rise := Vector3.UP * minf(hx, hz) * 2.0 * ROOF_RISE
	var half := maxf(hx - hz, 0.0)
	var halfz := maxf(hz - hx, 0.0)
	var r0 := at * (up + rise + Vector3(-half, 0, halfz))
	var r1 := at * (up + rise + Vector3(half, 0, -halfz))
	var e: Array = ring.map(func(p: Vector3) -> Vector3: return at * (up + p + Vector3(signf(p.x), 0, signf(p.z)) * EAVE))
	if hx >= hz:
		_quad(roofs, e[0], e[1], r1, r0)
		_quad(roofs, e[2], e[3], r0, r1)
		_tri(roofs, e[1], e[2], r1)
		_tri(roofs, e[3], e[0], r0)
	else:
		_quad(roofs, e[1], e[2], r1, r0)
		_quad(roofs, e[3], e[0], r0, r1)
		_tri(roofs, e[0], e[1], r0)
		_tri(roofs, e[2], e[3], r1)


## Pany de paret amb les dades que demana `far_facade.gdshader`. `from` són els metres de façana que hi ha abans.
static func _wall(st: SurfaceTool, a: Vector3, b: Vector3, h0: float, h1: float, tag: Color, from := 0.0, whole := 0.0, full := 0.0) -> void:
	var long := a.distance_to(b)
	var normal := (b - a).cross(Vector3.UP).normalized()
	var corners := [[a, 0.0, 0.0], [b, long, 0.0], [b, long, h1], [a, 0.0, h0]]
	for k: int in [0, 2, 1, 0, 3, 2]:
		var c: Array = corners[k]
		st.set_normal(normal)
		st.set_color(tag)
		st.set_uv(Vector2(from + float(c[1]), c[2]))
		st.set_uv2(Vector2(whole if whole > 0.0 else long, full if full > 0.0 else maxf(h0, h1)))
		st.add_vertex((c[0] as Vector3) + Vector3.UP * float(c[2]))


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st, a, b, c)
	_tri(st, a, c, d)


## Cara vista des del costat on a, b i c van en sentit antihorari.
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.set_normal((b - a).cross(c - a).normalized())
	# Ni sostres ni talls de mur no porten finestres.
	st.set_color(Color(0.5, 1.0, 1.0))
	st.set_uv2(Vector2(1.0, 100.0))
	for p: Vector3 in [a, c, b]:
		st.set_uv(Vector2(p.x + p.z, p.y + 4.0))
		st.add_vertex(p)


## Un barri tot de teulada plana, o sense finestres, deixa eines buides.
static func _arrays(st: SurfaceTool) -> Array:
	var points: Variant = st.commit_to_arrays()[Mesh.ARRAY_VERTEX]
	if points == null or (points as PackedVector3Array).is_empty():
		return []
	st.generate_tangents()
	return st.commit_to_arrays()


static func _commit(parent: Node3D, arrays: Array, material: Material, node_name: String) -> void:
	if arrays.is_empty():
		return
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta(&"static_batcher_keep", true)
	parent.add_child(mi)


## Casa esfondrada: cada costat puja a trams d'alçada diferent, sense teulada i amb algun forjat a mitges.
static func _ruin(walls: SurfaceTool, at: Transform3D, size: Vector3, cfg: Dictionary, rng: RandomNumberGenerator) -> void:
	var seed := rng.randf()
	var hx := size.x * 0.5
	var hz := size.z * 0.5
	var ring := [Vector3(-hx, 0, hz), Vector3(hx, 0, hz), Vector3(hx, 0, -hz), Vector3(-hx, 0, -hz)]
	var level: float = cfg.get("planta", 3.0)
	var worst := rng.randi_range(0, 3)
	for i in 4:
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % 4]
		var inward := Vector3(-(b - a).z, 0, (b - a).x).normalized() * -WALL_THICK
		for k in RUIN_STEPS:
			var p := a.lerp(b, float(k) / RUIN_STEPS)
			var q := a.lerp(b, float(k + 1) / RUIN_STEPS)
			var share := rng.randf_range(0.12, 0.5) if i == worst else rng.randf_range(0.5, 1.0)
			var h0 := size.y * share
			var h1 := maxf(h0 - rng.randf_range(0.0, level * 0.7), 0.8)
			var up0 := Vector3.UP * h0
			var up1 := Vector3.UP * h1
			_wall(walls, at * p, at * q, h0, h1, Color(seed, 1.0, 0.0), a.distance_to(p), a.distance_to(b), size.y)
			_quad(walls, at * (q + inward), at * (p + inward), at * (p + inward + up0), at * (q + inward + up1))
			_quad(walls, at * (p + up0), at * (q + up1), at * (q + inward + up1), at * (p + inward + up0))
			for side: Array in [[p, up0], [q, up1]]:
				_quad(walls, at * side[0], at * (side[0] + inward), at * (side[0] + inward + side[1]), at * (side[0] + side[1]))
				_quad(walls, at * (side[0] + inward), at * side[0], at * (side[0] + side[1]), at * (side[0] + inward + side[1]))
	for k in range(1, int(size.y * 0.6 / level) + 1):
		var y := Vector3.UP * level * k
		var cut := rng.randf_range(-0.3, 0.8)
		var slab := [Vector3(-hx, 0, hz), Vector3(hx * cut, 0, hz), Vector3(hx * cut * 0.5, 0, -hz), Vector3(-hx, 0, -hz)]
		_quad(walls, at * (slab[0] + y), at * (slab[1] + y), at * (slab[2] + y), at * (slab[3] + y))
		_quad(walls, at * (slab[3] + y), at * (slab[2] + y), at * (slab[1] + y), at * (slab[0] + y))


## Edificis d'un districte veí massa lluny per posar-hi el model: volums al seu lloc i de la seva mida.
static func masses(parent: Node3D, items: Array[Dictionary], cfg: Dictionary) -> void:
	place(parent, cfg, shape_masses(items, cfg), "Masses")


static func shape_masses(items: Array[Dictionary], cfg: Dictionary) -> Array:
	var walls := SurfaceTool.new()
	var roofs := SurfaceTool.new()
	for st: SurfaceTool in [walls, roofs]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for item in items:
		var box: AABB = item["box"]
		var center := Vector3(box.get_center().x, box.position.y, box.get_center().z)
		var at := Transform3D(Basis(Vector3.UP, deg_to_rad(item["gir"])), item["at"]).translated_local(center)
		_house(walls, roofs, at, box.size * Vector3(0.94, 0.92, 0.94), cfg, fposmod(at.origin.x * 0.37 + at.origin.z * 0.61, 1.0))
	return [_arrays(walls), _arrays(roofs)]
