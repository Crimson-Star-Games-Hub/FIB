extends RefCounted
## Ciutat llunyana de les maquetes: cases d'una sola malla (parets, teulades i finestres)
## repartides fora del forat on hi ha les peces de veritat. Són cares: no s'hi arriba mai.
##
##   {"pas": 15.0, "radi": 210.0, "mida": [8, 13], "alt": [6, 10], "planta": 3.0, "plana": false,
##    "buit": 0.2, "paret": "MAT_...", "teulada": "MAT_...", "marge": 12.0,
##    "sense": [[x0, x1, z0, z1], ...], "y": 0.0}

const WINDOW := Vector2(0.9, 1.3)
const WINDOW_STEP := 3.0
const WINDOW_OUT := 0.04
const WINDOW_RADIUS := 130.0
const ROOF_RISE := 0.28
const EAVE := 0.35
## Part de les cases del fons que ja no tenen teulada, i trams de paret amb alçada pròpia per costat.
const RUIN_SHARE := 0.42
const RUIN_STEPS := 4
const WALL_THICK := 0.35


static func build(parent: Node3D, cfg: Dictionary, hole: Array) -> void:
	place(parent, cfg, shape(cfg, hole), "Ciutat")


## Triangles de les cases del fons: [parets, teulades, finestres]. Només dades: serveix en un altre fil.
static func shape(cfg: Dictionary, hole: Array) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1905
	var walls := SurfaceTool.new()
	var roofs := SurfaceTool.new()
	var panes := SurfaceTool.new()
	for st: SurfaceTool in [walls, roofs, panes]:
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
			var near := Vector2(at.x, at.z).length() < WINDOW_RADIUS
			if rng.randf() < float(cfg.get("ruina", RUIN_SHARE)):
				_ruin(walls, panes, Transform3D(Basis(), at), size, cfg, near, rng)
			else:
				_house(walls, roofs, panes, Transform3D(Basis(), at), size, cfg, near)
	return [_arrays(walls), _arrays(roofs), _arrays(panes)]


## Posa el que ha calculat `shape` o `shape_masses`.
static func place(parent: Node3D, cfg: Dictionary, shapes: Array, prefix: String) -> void:
	_commit(parent, shapes[0], cfg["paret"], prefix + "Parets")
	_commit(parent, shapes[1], cfg["teulada"], prefix + "Teulades")
	_commit(parent, shapes[2], "MAT_KcMetalBlack", prefix + "Finestres")


static func _inside(at: Vector3, rects: Array) -> bool:
	return rects.any(func(r: Array) -> bool: return at.x > r[0] and at.x < r[1] and at.z > r[2] and at.z < r[3])


static func _house(walls: SurfaceTool, roofs: SurfaceTool, panes: SurfaceTool, at: Transform3D, size: Vector3,
		cfg: Dictionary, windows: bool) -> void:
	var hx := size.x * 0.5
	var hz := size.z * 0.5
	var ring := [Vector3(-hx, 0, hz), Vector3(hx, 0, hz), Vector3(hx, 0, -hz), Vector3(-hx, 0, -hz)]
	var up := Vector3.UP * size.y
	for i in 4:
		var a: Vector3 = at * ring[i]
		var b: Vector3 = at * ring[(i + 1) % 4]
		_quad(walls, a, b, b + up, a + up)
		if windows:
			_windows(panes, a, b, size.y, cfg.get("planta", 3.0))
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


static func _windows(st: SurfaceTool, a: Vector3, b: Vector3, height: float, floor_h: float) -> void:
	var along := (b - a).normalized()
	var out := along.cross(Vector3.UP) * WINDOW_OUT
	var count := int(a.distance_to(b) / WINDOW_STEP)
	for f in int(height / floor_h):
		for k in count:
			var p := a + along * ((k + 0.5) * a.distance_to(b) / count - WINDOW.x * 0.5) + Vector3.UP * (f * floor_h + 1.3) + out
			_quad(st, p, p + along * WINDOW.x, p + along * WINDOW.x + Vector3.UP * WINDOW.y, p + Vector3.UP * WINDOW.y)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	_tri(st, a, b, c)
	_tri(st, a, c, d)


## Cara vista des del costat on a, b i c van en sentit antihorari.
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.set_normal((b - a).cross(c - a).normalized())
	for p: Vector3 in [a, c, b]:
		st.set_uv(Vector2(p.x + p.z, p.y))
		st.add_vertex(p)


## Un barri tot de teulada plana, o sense finestres, deixa eines buides.
static func _arrays(st: SurfaceTool) -> Array:
	var points: Variant = st.commit_to_arrays()[Mesh.ARRAY_VERTEX]
	if points == null or (points as PackedVector3Array).is_empty():
		return []
	st.generate_tangents()
	return st.commit_to_arrays()


static func _commit(parent: Node3D, arrays: Array, material: String, node_name: String) -> void:
	if arrays.is_empty():
		return
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = CityMaterialLibrary.get_material(material)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta(&"static_batcher_keep", true)
	parent.add_child(mi)


## Casa esfondrada: cada costat puja a trams d'alçada diferent, sense teulada i amb algun forjat a mitges.
static func _ruin(walls: SurfaceTool, panes: SurfaceTool, at: Transform3D, size: Vector3, cfg: Dictionary,
		windows: bool, rng: RandomNumberGenerator) -> void:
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
			_quad(walls, at * p, at * q, at * (q + up1), at * (p + up0))
			_quad(walls, at * (q + inward), at * (p + inward), at * (p + inward + up0), at * (q + inward + up1))
			_quad(walls, at * (p + up0), at * (q + up1), at * (q + inward + up1), at * (p + inward + up0))
			for side: Array in [[p, up0], [q, up1]]:
				_quad(walls, at * side[0], at * (side[0] + inward), at * (side[0] + inward + side[1]), at * (side[0] + side[1]))
				_quad(walls, at * (side[0] + inward), at * side[0], at * (side[0] + side[1]), at * (side[0] + inward + side[1]))
			if windows:
				_windows(panes, at * p, at * q, h1, level)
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
	var panes := SurfaceTool.new()
	for st: SurfaceTool in [walls, roofs, panes]:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for item in items:
		var box: AABB = item["box"]
		var center := Vector3(box.get_center().x, box.position.y, box.get_center().z)
		var at := Transform3D(Basis(Vector3.UP, deg_to_rad(item["gir"])), item["at"]).translated_local(center)
		_house(walls, roofs, panes, at, box.size * Vector3(0.94, 0.92, 0.94), cfg, true)
	return [_arrays(walls), _arrays(roofs), _arrays(panes)]
