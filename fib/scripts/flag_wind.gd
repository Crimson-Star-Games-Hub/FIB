class_name FlagWind
extends RefCounted
## Fa onejar les banderes, els estendards i la roba estesa de qualsevol peça del Kit Ciudad.
##
## Els models no s'han de tocar: aquí es busquen els draps que pengen (teles primes i
## verticals), se separen de la peça en una malla pròpia i el vèrtex shader d'`hero_pbr`
## els mou. Un drap va clavat per la vora on no té plecs: la del pal (bandera, `sway_mode`
## 4) o la de dalt (estendard, `sway_mode` 1). Els emblemes que hi ha a sobre es mouen amb ell.
##
##   CityKit.paint(node, ...)
##   FlagWind.animate(node)     # després de pintar: copia el material que porta cada drap

const KEEP_META := preload("res://scripts/static_batcher.gd").KEEP_META
## Principi del nom dels materials de tela que poden fer de bandera.
const CLOTH: Array[String] = ["Cloth", "Capote", "CdeBanner", "TecBanner", "ScoStripe", "Velvet", "TexCloth"]
## Teles que no pengen d'una vora (tendes, tendals, lones, cortines): s'inflen
## suaument amb sway_mode 3, sense separar-les de la peça.
const BILLOW: Array[String] = ["Tarp", "Canvas", "SackCloth", "Hide", "Parasol", "Awning", "Canopy", "Cloth", "Ticking", "Blanket", "Linen", "Burlap", "CaosTela"]
const BILLOW_STRENGTH := 0.05
const BILLOW_SPEED := 1.42
const DONE_META := &"flagwind_done"
## Materials dels emblemes cosits o pintats a la tela.
const INK: Array[String] = ["CdeWhite", "Brass", "GlazeTurquoise", "ScoGreen", "CapoteRed", "ClothWhite", "HordeBlood", "HordeRed", "PaintWhite"]
const MIN_WIDTH := 0.35
const MIN_HEIGHT := 0.45
## Gruix màxim del drap amb els plecs, respecte de l'amplada.
const MAX_FOLD := 0.3
## Un drap més alt que això (vegades la seva amplada) és un estendard, encara que tingui plecs a dalt.
const TALL := 1.5
const JOIN := 0.03
const INK_MARGIN := 0.07
const WELD := 0.002

## Bandera de pal: [força per metre de llarg, velocitat, arrissament].
const POLE := [0.085, 1.7, 0.35]
## Estendard penjat: com que a darrere hi sol haver paret, només es mou cap enfora.
const HUNG := [0.075, 1.25, 0.3]
const SEE := 150.0

## malla -> {"rest": Mesh, "keep": [superfície original de cada superfície], "flags": [...]}, o {} si no en té cap.
static var _cache: Dictionary = {}
static var _materials: Dictionary = {}


## Separa i anima els draps de `node`. Retorna quants n'ha trobat.
static func animate(node: Node3D) -> int:
	var found := 0
	for raw in node.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		if mi.mesh is ArrayMesh and not mi.has_meta(KEEP_META) and not mi.has_meta(DONE_META):
			found += _animate_mesh(mi)
			_billow(mi)
			mi.set_meta(DONE_META, true)
	return found


## Oneja suaument les teles que no han passat la prova de drap penjat
## (carcasses de tenda, tendals horitzontals...): només canvia el material.
static func _billow(mi: MeshInstance3D) -> void:
	for i in mi.mesh.get_surface_count():
		var mat := mi.get_active_material(i) as ShaderMaterial
		if mat == null:
			continue
		var path := String(mat.shader.resource_path)
		if not ("hero_pbr" in path or "caos_tela" in path):
			continue
		var mode = mat.get_shader_parameter("sway_mode")
		if mode != null and int(mode) == 3:
			continue
		var worn := String(mat.resource_name)
		if not BILLOW.any(func(w: String) -> bool: return w in worn):
			continue
		mi.set_surface_override_material(i, _billow_material(mat))


static var _billow_cache: Dictionary = {}


static func _billow_material(mat: ShaderMaterial) -> Material:
	var key := mat.get_instance_id()
	if not _billow_cache.has(key):
		_billow_cache[key] = PbrShaderMaterial.variant(mat, {
			"sway_mode": 3, "sway_strength": BILLOW_STRENGTH, "sway_speed": BILLOW_SPEED})
	return _billow_cache[key]


static func _animate_mesh(mi: MeshInstance3D) -> int:
	var key := mi.mesh.get_rid().get_id()
	if not _cache.has(key):
		_cache[key] = _split(mi.mesh as ArrayMesh)
	var data: Dictionary = _cache[key]
	if data.is_empty():
		return 0
	var worn: Array[Material] = []
	for i in mi.mesh.get_surface_count():
		worn.append(mi.get_active_material(i))
	for flag: Dictionary in data["flags"]:
		var cloth := MeshInstance3D.new()
		cloth.name = "Drap"
		cloth.mesh = flag["mesh"]
		cloth.transform = mi.transform * (flag["xf"] as Transform3D)
		for i in (flag["from"] as Array).size():
			cloth.set_surface_override_material(i, _moving(worn[flag["from"][i]], flag))
		cloth.visibility_range_end = SEE
		cloth.set_meta(KEEP_META, true)
		mi.get_parent().add_child(cloth)
	for i in mi.mesh.get_surface_count():
		mi.set_surface_override_material(i, null)
	mi.mesh = data["rest"]
	for i in (data["keep"] as Array).size():
		mi.set_surface_override_material(i, worn[data["keep"][i]])
	return (data["flags"] as Array).size()


## Còpia del material amb el vent. Els draps de mida semblant la comparteixen.
static func _moving(mat: Material, flag: Dictionary) -> Material:
	if not mat is ShaderMaterial or not String((mat as ShaderMaterial).shader.resource_path).contains("hero_pbr"):
		return mat
	var size := snappedf(flag["size"], 0.5)
	var key := "%d|%d|%.1f" % [mat.get_instance_id(), flag["mode"], size]
	if not _materials.has(key):
		var row: Array = POLE if flag["mode"] == 4 else HUNG
		_materials[key] = PbrShaderMaterial.variant(mat as ShaderMaterial, {
			"sway_mode": flag["mode"], "sway_strength": float(row[0]) * clampf(size, 0.8, 3.0),
			"sway_speed": row[1], "sway_length": maxf(size, 0.5), "sway_flutter": row[2]})
	return _materials[key]


static func _name(mesh: ArrayMesh, surface: int) -> String:
	var mat := mesh.surface_get_material(surface)
	if mat == null:
		return ""
	var text := mat.resource_name
	for prefix: String in [CityMaterialLibrary.PREFIX, "MAT_Rv", "MAT_"]:
		text = text.trim_prefix(prefix)
	return text


static func _is(list: Array[String], text: String) -> bool:
	return list.any(func(start: String) -> bool: return text.begins_with(start))


static func _split(mesh: ArrayMesh) -> Dictionary:
	var arrays := {}
	var sheets: Array[Dictionary] = []
	for s in mesh.get_surface_count():
		if _is(CLOTH, _name(mesh, s)):
			arrays[s] = mesh.surface_get_arrays(s)
			sheets.append_array(_components(arrays[s], s))
	if sheets.is_empty():
		return {}
	var flags: Array[Dictionary] = []
	for group in _join(sheets):
		var flag := _flag(group, arrays)
		if not flag.is_empty():
			flags.append(flag)
	if flags.is_empty():
		return {}
	for s in mesh.get_surface_count():
		if not _is(INK, _name(mesh, s)):
			continue
		if not arrays.has(s):
			arrays[s] = mesh.surface_get_arrays(s)
		for part in _components(arrays[s], s):
			for flag in flags:
				if not flag["parts"].has(part) and (flag["box"] as AABB).grow(INK_MARGIN).encloses(part["box"]):
					if not _taken(flags, part):
						flag["parts"].append(part)
	return _rebuild(mesh, arrays, flags)


static func _taken(flags: Array[Dictionary], part: Dictionary) -> bool:
	for flag in flags:
		for p: Dictionary in flag["parts"]:
			if p["surface"] == part["surface"] and p["tris"][0] == part["tris"][0]:
				return true
	return false


## Trossos solts d'una superfície: [{surface, tris: [índex del primer vèrtex de cada triangle], box}].
static func _components(arrays: Array, surface: int) -> Array[Dictionary]:
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = _index(arrays)
	var parent := PackedInt32Array()
	parent.resize(points.size())
	var spots := {}
	for i in points.size():
		var spot := Vector3i((points[i] / WELD).round())
		parent[i] = spots.get_or_add(spot, i)
	for t in range(0, index.size(), 3):
		var a := _root(parent, index[t])
		for k in [1, 2]:
			var b := _root(parent, index[t + k])
			if a != b:
				parent[b] = a
	var out := {}
	for t in range(0, index.size(), 3):
		var r := _root(parent, index[t])
		if not out.has(r):
			out[r] = {"surface": surface, "tris": [], "box": AABB(points[index[t]], Vector3.ZERO)}
		(out[r]["tris"] as Array).append(t)
		for k in 3:
			out[r]["box"] = (out[r]["box"] as AABB).expand(points[index[t + k]])
	var list: Array[Dictionary] = []
	list.assign(out.values())
	return list


## Índexs d'una superfície; si no en porta, els vèrtexs van de tres en tres.
static func _index(arrays: Array) -> PackedInt32Array:
	if arrays[Mesh.ARRAY_INDEX] == null:
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array(range((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))
	return arrays[Mesh.ARRAY_INDEX]


static func _root(parent: PackedInt32Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


## Una bandera de retalls són diverses teles que es toquen.
static func _join(sheets: Array[Dictionary]) -> Array:
	var groups: Array = []
	for sheet in sheets:
		var mine: Array = [sheet]
		for g: Array in groups.duplicate():
			if g.any(func(o: Dictionary) -> bool: return (o["box"] as AABB).grow(JOIN).intersects(sheet["box"])):
				mine.append_array(g)
				groups.erase(g)
		groups.append(mine)
	return groups


## Mesura un grup de teles i, si és un drap que penja, en diu la vora clavada.
static func _flag(group: Array, arrays: Dictionary) -> Dictionary:
	var box: AABB = group[0]["box"]
	var pts := PackedVector3Array()
	for part: Dictionary in group:
		box = box.merge(part["box"])
		var v: PackedVector3Array = arrays[part["surface"]][Mesh.ARRAY_VERTEX]
		var index: PackedInt32Array = _index(arrays[part["surface"]])
		for t: int in part["tris"]:
			pts.append_array([v[index[t]], v[index[t + 1]], v[index[t + 2]]])
	if box.size.y < MIN_HEIGHT:
		return {}
	var mean := Vector3.ZERO
	for p in pts:
		mean += p / pts.size()
	var xx := 0.0
	var zz := 0.0
	var xz := 0.0
	for p in pts:
		var d := p - mean
		xx += d.x * d.x
		zz += d.z * d.z
		xz += d.x * d.z
	var turn := 0.5 * atan2(2.0 * xz, xx - zz)
	var along := Vector3(cos(turn), 0.0, sin(turn))
	var side := Vector3(-along.z, 0.0, along.x)
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p in pts:
		var q := Vector2((p - mean).dot(along), (p - mean).dot(side))
		lo = lo.min(q)
		hi = hi.max(q)
	var width := hi.x - lo.x
	var fold := hi.y - lo.y
	if width < MIN_WIDTH or fold > MAX_FOLD * width or fold > MAX_FOLD * box.size.y:
		return {}
	# La vora clavada és la que no té plecs: [esquerra, dreta, dalt].
	var span: Array[Vector2] = [Vector2(INF, -INF), Vector2(INF, -INF), Vector2(INF, -INF)]
	var low := Vector2.ZERO
	for p in pts:
		var q := Vector2((p - mean).dot(along), (p - mean).dot(side))
		for k in 3:
			var far: float = [(q.x - lo.x) / width, (hi.x - q.x) / width, (box.end.y - p.y) / box.size.y][k]
			if far < 0.12:
				span[k] = Vector2(minf(span[k].x, q.y), maxf(span[k].y, q.y))
		if p.y < box.position.y + box.size.y * 0.3:
			low += Vector2(q.y, 1.0)
	var best := 2
	for k in 2:
		if span[k].y - span[k].x < (span[best].y - span[best].x) - 0.01:
			best = k
	var top := (span[2].x + span[2].y) * 0.5
	var at := mean + side * top
	at.y = box.end.y
	if best == 2 or box.size.y > TALL * width:
		# +Z cap on surten els plecs: l'altra banda acostuma a ser paret.
		if low.y > 0.0 and low.x / low.y < top:
			side = -side
			along = -along
		return {"parts": group, "box": box, "mode": 1, "size": box.size.y,
			"xf": Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)), at)}
	at = mean + along * (lo.x if best == 0 else hi.x) + side * (span[best].x + span[best].y) * 0.5
	at.y = box.end.y
	if best == 1:
		along = -along
	return {"parts": group, "box": box, "mode": 4, "size": width,
		"xf": Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)), at)}


static func _rebuild(mesh: ArrayMesh, arrays: Dictionary, flags: Array[Dictionary]) -> Dictionary:
	var gone := {}
	for flag in flags:
		var out := ArrayMesh.new()
		var from: Array[int] = []
		var back: Transform3D = (flag["xf"] as Transform3D).affine_inverse()
		for part: Dictionary in flag["parts"]:
			var s: int = part["surface"]
			gone.get_or_add(s, {})
			for t: int in part["tris"]:
				gone[s][t] = true
		for s: int in arrays:
			var tris := PackedInt32Array()
			for part: Dictionary in flag["parts"]:
				if part["surface"] == s:
					tris.append_array(PackedInt32Array(part["tris"]))
			if tris.is_empty():
				continue
			_add(out, arrays[s], tris, back)
			out.surface_set_material(out.get_surface_count() - 1, mesh.surface_get_material(s))
			from.append(s)
		out.custom_aabb = out.get_aabb().grow(0.4)
		flag["mesh"] = out
		flag["from"] = from
		flag.erase("parts")
	# La resta conserva les superfícies que no s'han tocat, amb els seus nivells de detall.
	var rest := ArrayMesh.new()
	var keep: Array[int] = []
	var raw: Array = mesh.get("_surfaces")
	var whole: Array = []
	for s in raw.size():
		if not gone.has(s):
			whole.append(raw[s])
			keep.append(s)
	rest.set("_surfaces", whole)
	for s: int in gone:
		var index: PackedInt32Array = _index(arrays[s])
		var tris := PackedInt32Array()
		for t in range(0, index.size(), 3):
			if not gone[s].has(t):
				tris.append(t)
		if tris.is_empty():
			continue
		_add(rest, arrays[s], tris, Transform3D.IDENTITY)
		rest.surface_set_material(rest.get_surface_count() - 1, mesh.surface_get_material(s))
		keep.append(s)
	return {"rest": rest, "keep": keep, "flags": flags}


## Afegeix a `mesh` els triangles `tris` d'una superfície, moguts a `xf`.
static func _add(mesh: ArrayMesh, arrays: Array, tris: PackedInt32Array, xf: Transform3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var index: PackedInt32Array = _index(arrays)
	var c: Variant = arrays[Mesh.ARRAY_COLOR]
	var uv: Variant = arrays[Mesh.ARRAY_TEX_UV]
	for t in tris:
		for k in 3:
			var i := index[t + k]
			st.set_normal(xf.basis * n[i])
			if c != null:
				st.set_color((c as PackedColorArray)[i])
			if uv != null:
				st.set_uv((uv as PackedVector2Array)[i])
			st.add_vertex(xf * v[i])
	st.index()
	# Les banderes pintades llegeixen el dibuix per les UV i en necessiten la tangent.
	if arrays[Mesh.ARRAY_TANGENT] != null and uv != null:
		st.generate_tangents()
	st.commit(mesh)
