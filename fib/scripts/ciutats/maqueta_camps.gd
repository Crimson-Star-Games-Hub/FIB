extends RefCounted
## Camps de conreu de les ciutats de taula: terra llaurada a solcs i plantes en filera.
##
##   CAMPS := [[x0, x1, z0, z1, conreu], ...]   conreu: "col", "blat", "faves" o "guaret" (llaurat i prou)
##
## Els solcs van al llarg de X. Els camps de dins de LIMITS deixen lliure el voltant de cada arbre o
## objecte que hi ha; els de fora són el que es veu quan s'acaba la zona, i serveixen perquè no s'acabi
## de cop. Cap planta no té col·lisió.

const FURROW := 0.9
const RIDGE := 0.15
const SEGMENT := 3.0
const SINK := 0.05
## Espai lliure al voltant de cada peça que toca a terra.
const CLEAR := 0.45
const CHUNK := 22.0
const NEAR := 42.0
const FAR := 190.0
const SOIL := "MAT_KcEarth"
## Conreu: separació dins la filera, mida mínima i màxima, i peces del dibuix.
const CROPS := {
	"col": {"pas": 0.52, "mida": [0.75, 1.2], "buits": 0.07},
	"blat": {"pas": 0.34, "mida": [0.85, 1.15], "buits": 0.03},
	"faves": {"pas": 0.42, "mida": [0.7, 1.2], "buits": 0.06},
}

static var _meshes: Dictionary = {}


static func build(world: Node3D, rows: Array) -> void:
	if rows.is_empty():
		return
	var limits: Array = world.call("taula", "LIMITS", [0.0, 0.0, 0.0])
	var taken := _taken(world)
	var soil := SurfaceTool.new()
	soil.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plants: Dictionary = {}
	for i in rows.size():
		var row: Array = rows[i]
		var rng := RandomNumberGenerator.new()
		rng.seed = 700 + i
		var outside: bool = row[0] >= limits[0] or row[1] <= -limits[0] or row[2] >= limits[2] or row[3] <= limits[1]
		_soil(soil, world, row, rng, outside)
		if row[4] != "guaret":
			if not plants.has(row[4]):
				plants[row[4]] = []
			_sow(plants[row[4]], world, row, rng, taken, outside)
	soil.generate_normals()
	soil.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "Solcs"
	mi.mesh = soil.commit()
	mi.material_override = CityMaterialLibrary.get_material(SOIL)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(mi)
	for crop: String in plants:
		ChunkedMultiMesh.build(world, "Conreu_" + crop, plants[crop], CHUNK, [
			{"mesh": plant(crop, false), "suffix": "", "range_end": NEAR, "cast_shadow": true},
			{"mesh": plant(crop, true), "suffix": "_lluny", "range_begin": NEAR, "range_end": FAR, "cast_shadow": false}])


static func _taken(world: Node3D) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for piece: Dictionary in world.get("posades"):
		if piece["fons"] or String(piece["nom"]).begins_with("RV_"):
			continue
		for solid: Array in CityKit.catalog().get(piece["nom"], {}).get("solids", []):
			if float(solid[1]) - float(solid[4]) * 0.5 > 0.4:
				continue
			var half := Vector3(solid[3], solid[4], solid[5]) * 0.5
			var local := Transform3D(Basis(Vector3.UP, deg_to_rad(solid[6])), Vector3(solid[0], solid[1], solid[2]))
			var box: AABB = (piece["node"] as Node3D).transform * local * AABB(-half, half * 2.0)
			out.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z).grow(CLEAR))
	return out


static func _base(world: Node3D, x: float, z: float, outside: bool) -> float:
	var lift := float(world.call("puja", Vector3(x, 0.0, z)).y)
	return lift + (float((world.call("taula", "FONS", {}) as Dictionary).get("y", 0.0)) - 0.04 if outside else 0.0)


## Una franja per solc: cavalló arrodonit amb la vora trencada.
static func _soil(st: SurfaceTool, world: Node3D, row: Array, rng: RandomNumberGenerator, outside: bool) -> void:
	var lines := maxi(1, int((float(row[3]) - float(row[2])) / FURROW))
	var steps := maxi(1, int(ceilf((float(row[1]) - float(row[0])) / SEGMENT)))
	var deep := (float(row[3]) - float(row[2])) / lines
	var profile := [0.0, 0.28, 0.5, 0.72]
	var rise := [0.0, 0.82, 1.0, 0.82]
	var total := lines * 4 + 1
	var grid: Array[PackedVector3Array] = []
	for i in steps + 1:
		var x := lerpf(row[0], row[1], float(i) / steps)
		var line := PackedVector3Array()
		for k in total:
			var z := float(row[2]) + (floorf(k / 4.0) + float(profile[k % 4])) * deep
			var edge := i == 0 or i == steps or k == 0 or k == total - 1
			var y := -SINK if edge else 0.02 + RIDGE * float(rise[k % 4]) * rng.randf_range(0.7, 1.15)
			line.append(Vector3(x, _base(world, x, z, outside) + y, z + (0.0 if edge else rng.randf_range(-0.05, 0.05))))
		grid.append(line)
	for i in steps:
		for k in total - 1:
			for p: Vector3 in [grid[i][k], grid[i + 1][k], grid[i + 1][k + 1], grid[i][k], grid[i + 1][k + 1], grid[i][k + 1]]:
				st.set_uv(Vector2(p.x, p.z))
				st.set_smooth_group(0)
				st.add_vertex(p)


static func _sow(out: Array, world: Node3D, row: Array, rng: RandomNumberGenerator, taken: Array[Rect2], outside: bool) -> void:
	var crop: Dictionary = CROPS[row[4]]
	var lines := maxi(1, int((float(row[3]) - float(row[2])) / FURROW))
	var deep := (float(row[3]) - float(row[2])) / lines
	for k in lines:
		var z := float(row[2]) + (k + 0.5) * deep
		var x := float(row[0]) + 0.6
		while x < float(row[1]) - 0.6:
			var at := Vector2(x + rng.randf_range(-0.07, 0.07), z + rng.randf_range(-0.07, 0.07))
			x += float(crop["pas"])
			if rng.randf() < float(crop["buits"]) or (not outside and taken.any(func(r: Rect2) -> bool: return r.has_point(at))):
				continue
			var size := rng.randf_range(crop["mida"][0], crop["mida"][1])
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.9, 1.1), size))
			out.append([Transform3D(basis, Vector3(at.x, _base(world, at.x, at.y, outside) + RIDGE * 0.85, at.y)), Color.WHITE])


# --- Dibuix de cada planta ----------------------------------------------------------------------

static func plant(crop: String, simple: bool) -> ArrayMesh:
	var key := crop + str(simple)
	if not _meshes.has(key):
		var rng := RandomNumberGenerator.new()
		rng.seed = crop.hash()
		var tools := {}
		match crop:
			"col": _cabbage(tools, rng, simple)
			"blat": _wheat(tools, rng, simple)
			_: _beans(tools, rng, simple)
		var mesh := ArrayMesh.new()
		for material: String in tools:
			var st: SurfaceTool = tools[material]
			st.index()
			st.generate_tangents()
			st.commit(mesh)
			mesh.surface_set_material(mesh.get_surface_count() - 1, CityMaterialLibrary.get_material(material))
		_meshes[key] = mesh
	return _meshes[key]


static func _tool(tools: Dictionary, material: String) -> SurfaceTool:
	if not tools.has(material):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[material] = st
	return tools[material]


## Fulla corba per les dues cares: `spine` són els punts del nervi i `wide` l'amplada a cada un.
static func _leaf(st: SurfaceTool, spine: Array, wide: Array, side: Vector3, cup := 0.0) -> void:
	for face in 2:
		for i in spine.size() - 1:
			var a: Vector3 = spine[i]
			var b: Vector3 = spine[i + 1]
			var up := (b - a).cross(side).normalized()
			for s: float in [-1.0, 1.0]:
				var q := [a, a + side * s * wide[i] + up * cup * wide[i], b + side * s * wide[i + 1] + up * cup * wide[i + 1], b]
				var order := [0, 1, 2, 0, 2, 3] if (s > 0.0) == (face == 0) else [0, 2, 1, 0, 3, 2]
				# Normals cap amunt: una mata s'il·lumina com un volum, no com un full.
				var n := (up * (1.0 if up.y > 0.0 else -1.0) + Vector3.UP * 0.8 + side * s * 0.35).normalized()
				for k: int in order:
					st.set_normal(n)
					st.set_uv(Vector2((q[k] as Vector3).x, (q[k] as Vector3).z) * 2.0)
					st.add_vertex(q[k])


static func _cabbage(tools: Dictionary, rng: RandomNumberGenerator, simple: bool) -> void:
	var rings := [[5, 0.25, 0.10, 0.15], [4, 0.13, 0.16, 0.13]] if simple else [[7, 0.27, 0.07, 0.11], [6, 0.20, 0.15, 0.11], [5, 0.11, 0.20, 0.09]]
	for r in rings.size():
		var ring: Array = rings[r]
		for i in int(ring[0]):
			var a := TAU * (i + 0.5 * (r % 2)) / float(ring[0]) + rng.randf_range(-0.15, 0.15)
			var d := Vector3(cos(a), 0, sin(a))
			var h: float = ring[2] * rng.randf_range(0.85, 1.2)
			var far: float = ring[1]
			_leaf(_tool(tools, "MAT_KcLeafLight" if r > 0 else "MAT_KcLeaf"),
				[Vector3(0, 0.0, 0), d * far * 0.55 + Vector3.UP * h * 0.85, d * far + Vector3.UP * h * (0.75 if r == 0 else 1.15)],
				[0.02, float(ring[3]), float(ring[3]) * 0.45], d.cross(Vector3.UP), 0.35)


static func _wheat(tools: Dictionary, rng: RandomNumberGenerator, simple: bool) -> void:
	for i in (6 if simple else 17):
		var a := rng.randf() * TAU
		var foot := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.0, 0.17)
		var lean := Vector3(cos(a + 0.6), 0, sin(a + 0.6)) * rng.randf_range(0.03, 0.14)
		var tall := rng.randf_range(0.55, 0.85)
		var wide := 0.034 if simple else 0.011
		var side := Vector3(cos(a * 3.0), 0, sin(a * 3.0))
		_leaf(_tool(tools, "MAT_KcLeafLight"), [foot, foot + lean * 0.4 + Vector3.UP * tall * 0.6, foot + lean + Vector3.UP * tall], [wide, wide, wide * 0.6], side)
		if i % 2 == 0 or simple:
			var top := foot + lean + Vector3.UP * tall
			_leaf(_tool(tools, "MAT_KcDryLeaf"), [top, top + lean * 0.25 + Vector3.UP * 0.06, top + lean * 0.6 + Vector3.UP * 0.12], [wide * 0.8, wide * 1.7, 0.002], side)


static func _beans(tools: Dictionary, rng: RandomNumberGenerator, simple: bool) -> void:
	for i in (3 if simple else 5):
		var a := TAU * i / 5.0 + rng.randf()
		var out := Vector3(cos(a), 0, sin(a))
		var tall := rng.randf_range(0.42, 0.68)
		var top := out * 0.14 + Vector3.UP * tall
		_leaf(_tool(tools, "MAT_KcLeaf"), [Vector3.ZERO, out * 0.05 + Vector3.UP * tall * 0.5, top], [0.014, 0.012, 0.006], out.cross(Vector3.UP))
		for k in (3 if simple else 6):
			var t := (k + 1.0) / (4.0 if simple else 7.0)
			var b := a + k * 2.4
			var d := Vector3(cos(b), 0, sin(b))
			var from := out * 0.14 * t + Vector3.UP * tall * t
			var big := (0.085 if simple else 0.062) * (1.15 - 0.5 * t)
			_leaf(_tool(tools, "MAT_KcLeafLight" if k % 2 else "MAT_KcLeaf"), [from, from + d * 0.09 + Vector3.UP * 0.035, from + d * 0.19 + Vector3.UP * 0.005], [0.008, big, 0.006], d.cross(Vector3.UP), 0.2)
