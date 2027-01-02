extends SceneTree
## Auditoria de z-fighting (conflictes de textures per cares coplanars).
##
## Instancia cada escena 3D, recull els triangles abans del StaticBatcher i
## detecta triangles coplanars que es trepitgen amb la mateixa normal (cares
## visibles des del mateix costat). Els vidres i materials translúcids queden
## fora perquè tenen el seu propi ordre de pintat.
##
## Ús: godot --headless --path . --script res://tests/audit_zfight.gd [filtre]
## Exemple: ... -- game.tscn   (només l'Hospital Central)
## Per anar més de pressa, en parts alhora: ... -- 0/8, 1/8, etc.
##
## Els conflictes es compten en dos grups: **visibles** (materials diferents que
## `SurfaceLift` no separa, i que fan parpellejar la textura) i la resta: mateix
## material, separats pel material o cara avall arran de terra.
## Els grups surten per malla i material, amb els visibles primer.
## Sortida: una línia per escena amb el recompte i els grups principals.

const SCENES := [
	["Carretera", "res://scenes/carretera.tscn"],
	["Venta del Contador", "res://scenes/venta_contador.tscn"],
	["mansion", "res://scenes/main.tscn"],
	["hospital", "res://scenes/game.tscn"],
	["El Raso", "res://scenes/raso.tscn"],
	["clavegueram", "res://scenes/clavegueram.tscn"],
	["bunker", "res://scenes/bunker.tscn"],
	["ajuntament", "res://scenes/ajuntament.tscn"],
	["motel", "res://scenes/motel.tscn"],
	["esglesia", "res://scenes/esglesia.tscn"],
	["catacumbes", "res://scenes/catacumbes.tscn"],
	["fabrica_conserves", "res://scenes/fabrica_conserves.tscn"],
	["fabrica_hierros", "res://scenes/fabrica_hierros.tscn"],
	["fabrica_textils", "res://scenes/fabrica_textiles.tscn"],
	["platja", "res://scenes/platja_naufragi.tscn"],
	["camp", "res://scenes/camp_vandals.tscn"],
	["casa Raso", "res://scenes/casa_raso.tscn"],
	["caos_arrabal", "res://scenes/caos_arrabal.tscn"],
	["caos_casco", "res://scenes/caos_casco.tscn"],
	["caos_caridad", "res://scenes/caos_caridad.tscn"],
	["caos_coso", "res://scenes/caos_coso.tscn"],
	["caos_ensanche", "res://scenes/caos_ensanche.tscn"],
	["caos_estacion", "res://scenes/caos_estacion.tscn"],
	["caos_almacen", "res://scenes/caos_almacen.tscn"],
]
const EXCLUDE_NAMES := [
	"Player", "HUD", "PostProcess", "NPCs", "NPCSpawner", "GossosMutants",
	"MutantDogSpawner", "Sentinelles", "WeaponViewmodel", "Sunlight", "Moonlight",
	"ArrabalSpawner", "CascoSpawner", "EnsancheSpawner", "EstacionSpawner", "DroneFlyby",
]
const PLANE_EPS := 0.0006
const OVERLAP_EPS := 0.0015
const TOP_GROUPS := 200
## Una cara que mira avall arran de terra no la veu mai ningú. El producte vectorial dels triangles de
## Godot (en sentit horari) surt al revés que la normal: el signe positiu és el que mira avall.
const HIDDEN_BELOW := 0.1
## Ni la que té un terra o un sobre just a sota (la base d'un moble a la planta de dalt).
const COVER_GAP := 0.03
const SAME_TONE := 0.03
## El vidre és transparent: no escriu profunditat i no pot parpellejar.
const GLASS_SHADER := preload("res://shaders/glass.gdshader")

var _total := 0
var _visible := 0
var _pairs := {}
var _digits := RegEx.create_from_string("[@0-9]+")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var filter := ""
	if OS.get_cmdline_user_args().size() > 0:
		filter = OS.get_cmdline_user_args()[0]
	var share := PackedStringArray(["0", "1"])
	if filter.contains("/") and filter.get_slice("/", 0).is_valid_int():
		share = filter.split("/")
		filter = ""
	var index := -1
	for entry in SCENES + _maquetes():
		index += 1
		if index % int(share[1]) != int(share[0]):
			continue
		var label: String = entry[0]
		var path: String = entry[1]
		if filter != "" and not (path.contains(filter) or label.contains(filter)):
			continue
		if not ResourceLoader.exists(path):
			continue
		var packed: PackedScene = load(path)
		if packed == null:
			continue
		var scene: Node = packed.instantiate()
		root.add_child(scene)
		var start := Time.get_ticks_msec()
		var planes := {}
		_collect(scene, planes)
		var groups := {}
		var count := _check_planes(planes, groups)
		var ms := Time.get_ticks_msec() - start
		var seen := 0
		for k in groups:
			if bool(groups[k]["visible"]):
				seen += int(groups[k]["n"])
		_visible += seen
		print("=== ZFIGHT %s: %d triangles axis-aligned, %d conflictes, %d visibles (%d ms)" % [
			label, _count_tris(planes), count, seen, ms])
		if planes.is_empty():
			printerr("BUIDA %s: no s'hi ha pogut comprovar res" % label)
			_visible += 1
		var keys := groups.keys()
		keys.sort_custom(func(a, b):
			if groups[a]["visible"] != groups[b]["visible"]:
				return bool(groups[a]["visible"])
			return int(groups[a]["n"]) > int(groups[b]["n"]))
		var kk := 0
		for k in keys:
			if kk >= TOP_GROUPS:
				break
			var g: Dictionary = groups[k]
			var desc := ""
			var shown := 0
			for s in g["samples"]:
				if shown >= 3:
					break
				desc += " | %s" % String(s)
				shown += 1
			print("%s %4d | %s%s" % ["VISIBLE" if bool(g["visible"]) else "GRUP", int(g["n"]), String(k), desc])
			kk += 1
		_total += count
		root.remove_child(scene)
		scene.queue_free()
		await process_frame
	for pair: String in _pairs:
		print("PARELLA ", pair)
	print("=== TOTAL CONFLICTES COPLANARS: %d · VISIBLES: %d ===" % [_total, _visible])
	quit(0)


## Les maquetes de ciutat no són al joc, però han de complir el mateix.
func _maquetes() -> Array:
	var out := []
	for file in DirAccess.get_files_at("res://scenes/maquetes"):
		if file.ends_with(".tscn") and not file.begins_with("maqueta_"):
			out.append(["maqueta_" + file.get_basename(), "res://scenes/maquetes/" + file])
	return out


func _count_tris(planes: Dictionary) -> int:
	var n := 0
	for k in planes:
		n += (planes[k] as Array).size()
	return n


func _collect(node: Node, planes: Dictionary) -> void:
	if String(node.name) in EXCLUDE_NAMES:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree() and mi.mesh.get_surface_count() > 0:
			_collect_mesh(mi, planes)
	for c in node.get_children():
		_collect(c, planes)


func _mat_tag(mi: MeshInstance3D, s: int) -> String:
	var mat: Material = null
	if mi.material_override != null:
		mat = mi.material_override
	else:
		mat = mi.get_surface_override_material(s)
		if mat == null:
			mat = mi.mesh.surface_get_material(s)
	if mat == null:
		return "null"
	var rn := String(mat.resource_name)
	if rn != "":
		return rn
	if mat is StandardMaterial3D:
		var sm := mat as StandardMaterial3D
		return "col#%02x%02x%02x" % [
			int(clampf(sm.albedo_color.r, 0, 1) * 255.0),
			int(clampf(sm.albedo_color.g, 0, 1) * 255.0),
			int(clampf(sm.albedo_color.b, 0, 1) * 255.0),
		]
	return str(mat.get_class())


func _group_tag(mi: MeshInstance3D) -> String:
	var n: Node = mi.get_parent()
	while n != null:
		var nm := String(n.name)
		if nm.begins_with("@"):
			n = n.get_parent()
			continue
		if n is StaticBody3D:
			n = n.get_parent()
			continue
		if nm == "World" or nm == "Props" or nm == "Mobiliari" or nm == "Els Props":
			n = n.get_parent()
			continue
		break
	if n == null:
		return "?"
	return str(n.get_path()).replace("/root/", "")


func _collect_mesh(mi: MeshInstance3D, planes: Dictionary) -> void:
	var mesh := mi.mesh
	var xf := mi.global_transform
	var gtag := _group_tag(mi)
	for s in range(mesh.get_surface_count()):
		var mat: Material = null
		if mi.material_override != null:
			mat = mi.material_override
		else:
			mat = mi.get_surface_override_material(s)
			if mat == null:
				mat = mesh.surface_get_material(s)
		if mat is BaseMaterial3D:
			var bm := mat as BaseMaterial3D
			if bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
		elif mat is ShaderMaterial and (mat as ShaderMaterial).shader == GLASS_SHADER:
			continue
		var arrays := mesh.surface_get_arrays(s)
		if arrays == null or arrays.size() < Mesh.ARRAY_MAX:
			continue
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if verts.is_empty() or verts.size() < 3:
			continue
		var indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX] != null:
			indices = arrays[Mesh.ARRAY_INDEX]
		var tri_count := (indices.size() / 3) if indices.size() > 0 else (verts.size() / 3)
		var mat_name := _mat_tag(mi, s)
		# Amb el color al vèrtex, dues peces del mateix material també parpellegen.
		var colors := PackedColorArray()
		if mat is BaseMaterial3D and (mat as BaseMaterial3D).vertex_color_use_as_albedo \
				and arrays[Mesh.ARRAY_COLOR] != null:
			colors = arrays[Mesh.ARRAY_COLOR]
		for t in range(tri_count):
			var ia: int = indices[t * 3] if indices.size() > 0 else t * 3
			var ib: int = indices[t * 3 + 1] if indices.size() > 0 else t * 3 + 1
			var ic: int = indices[t * 3 + 2] if indices.size() > 0 else t * 3 + 2
			var a := xf * verts[ia]
			var b := xf * verts[ib]
			var c := xf * verts[ic]
			var n := (b - a).cross(c - a)
			if n.length_squared() < 1e-12:
				continue
			n = n.normalized()
			var axis := 0
			if absf(n.y) > absf(n.x) and absf(n.y) >= absf(n.z):
				axis = 1
			elif absf(n.z) > absf(n.x) and absf(n.z) > absf(n.y):
				axis = 2
			var normal_comp := n[axis]
			if absf(normal_comp) < 0.9995:
				continue
			var sign := 1 if normal_comp > 0.0 else -1
			var coord: float = a[axis]
			if absf(b[axis] - coord) > 0.002 or absf(c[axis] - coord) > 0.002:
				continue
			var key := "%d_%d_%d" % [axis, sign, int(round(coord / PLANE_EPS))]
			var u_axis := 1 if axis == 0 else 0
			var v_axis := 2 if axis != 2 else 1
			var p0 := Vector2(a[u_axis], a[v_axis])
			var p1 := Vector2(b[u_axis], b[v_axis])
			var p2 := Vector2(c[u_axis], c[v_axis])
			var minu := minf(p0.x, minf(p1.x, p2.x))
			var maxu := maxf(p0.x, maxf(p1.x, p2.x))
			var minv := minf(p0.y, minf(p1.y, p2.y))
			var maxv := maxf(p0.y, maxf(p1.y, p2.y))
			if not planes.has(key):
				planes[key] = []
			planes[key].append([
				p0, p1, p2, minu, maxu, minv, maxv, gtag,
				mat_name if colors.is_empty() else "%s#%s" % [mat_name, colors[ia].to_html(false)],
				snappedf(coord, 0.001), axis, mi, str(mi.name),
				SurfaceLift.of(mat), axis == 1 and sign > 0 and coord < HIDDEN_BELOW, axis == 1 and sign > 0,
				String(mat.get_meta(SurfaceLift.META_ID, "")) if mat != null else "",
			])


func _check_planes(planes: Dictionary, groups: Dictionary) -> int:
	var total := 0
	for key in planes:
		var tris: Array = planes[key]
		var n := tris.size()
		if n < 2:
			continue
		tris.sort_custom(func(p, q): return float(p[3]) < float(q[3]))
		for i in range(n):
			var a: Array = tris[i]
			for j in range(i + 1, n):
				var b: Array = tris[j]
				if float(b[3]) >= float(a[4]) - OVERLAP_EPS:
					break
				if float(b[6]) <= float(a[5]) + OVERLAP_EPS or float(b[5]) >= float(a[6]) - OVERLAP_EPS:
					continue
				var ov := _tri_overlap(a, b)
				if ov.x > OVERLAP_EPS:
					total += 1
					_note_pair(String(a[16]), String(b[16]))
					var tag_a := _short_tag(a)
					var tag_b := _short_tag(b)
					if tag_b < tag_a:
						var swap := tag_a
						tag_a = tag_b
						tag_b = swap
					var gk := tag_a + " X " + tag_b
					if String(a[8]) != String(b[8]) and not _is_visible(a, b):
						gk += " (separats)"
					var seen := _is_visible(a, b)
					if seen and bool(a[15]) and _is_covered(planes, _sample_point(a, b, 1)):
						seen = false
						gk += " (tapats)"
					if not groups.has(gk):
						groups[gk] = {"n": 0, "samples": [], "visible": seen}
					groups[gk]["n"] = int(groups[gk]["n"]) + 1
					var samples: Array = groups[gk]["samples"]
					if samples.size() < 3:
						var pos := _sample_point(a, b, int(a[10]))
						samples.append("ax%d p=%.3f at=(%.2f,%.2f,%.2f) ov=%.3f %s<>%s" % [
							int(a[10]), float(a[9]), pos.x, pos.y, pos.z, ov.x,
							String(a[12]), String(b[12])])
	return total


## Materials de la mateixa família que comparteixen pla en algun lloc: necessiten torns diferents.
func _note_pair(a: String, b: String) -> void:
	if a != b and a != "" and b != "" and a.get_slice("/", 0) == b.get_slice("/", 0):
		_pairs["%s|%s" % ([a, b] if a < b else [b, a])] = true


## Malla i material sense els números que hi posa Godot, perquè totes les còpies
## d'una mateixa peça quedin en un sol grup.
func _short_tag(tri: Array) -> String:
	var path := String(tri[7]).get_slice("/", maxi(0, String(tri[7]).get_slice_count("/") - 1))
	return "%s·%s[%s]" % [_digits.sub(path, "", true), _digits.sub(String(tri[12]), "", true), String(tri[8])]


## Hi ha alguna cara que mira amunt just a sota del punt?
func _is_covered(planes: Dictionary, at: Vector3) -> bool:
	var top := int(round(at.y / PLANE_EPS))
	for step in range(top - int(COVER_GAP / PLANE_EPS), top + 2):
		for tri: Array in planes.get("1_-1_%d" % step, []):
			if at.x >= float(tri[3]) and at.x <= float(tri[4]) and at.z >= float(tri[5]) and at.z <= float(tri[6]) \
					and Geometry2D.point_is_inside_triangle(Vector2(at.x, at.z), tri[0], tri[1], tri[2]):
				return true
	return false


## Mateix material i un to gairebé igual ("nom#color"): el parpelleig no es distingeix.
func _same_look(a: String, b: String) -> bool:
	if a == b:
		return true
	if not a.contains("#") or a.get_slice("#", 0) != b.get_slice("#", 0):
		return false
	var x := Color.html(a.get_slice("#", 1))
	var y := Color.html(b.get_slice("#", 1))
	return maxf(absf(x.r - y.r), maxf(absf(x.g - y.g), absf(x.b - y.b))) < SAME_TONE


func _is_visible(a: Array, b: Array) -> bool:
	return not _same_look(String(a[8]), String(b[8])) and not bool(a[14]) \
		and absf(float(a[13]) - float(b[13])) < SurfaceLift.MIN_SEPARATION


func _tri_overlap(a: Array, b: Array) -> Vector2:
	var axes: Array = []
	for tri in [a, b]:
		for k in range(3):
			var e: Vector2 = tri[(k + 1) % 3] - tri[k]
			var nrm := Vector2(-e.y, e.x)
			if nrm.length_squared() > 1e-12:
				axes.append(nrm.normalized())
	var min_ov := 1e9
	for ax in axes:
		var a0: Vector2 = a[0]
		var a1: Vector2 = a[1]
		var a2: Vector2 = a[2]
		var b0: Vector2 = b[0]
		var b1: Vector2 = b[1]
		var b2: Vector2 = b[2]
		var amin: float = minf(a0.dot(ax), minf(a1.dot(ax), a2.dot(ax)))
		var amax: float = maxf(a0.dot(ax), maxf(a1.dot(ax), a2.dot(ax)))
		var bmin: float = minf(b0.dot(ax), minf(b1.dot(ax), b2.dot(ax)))
		var bmax: float = maxf(b0.dot(ax), maxf(b1.dot(ax), b2.dot(ax)))
		var ov: float = minf(amax, bmax) - maxf(amin, bmin)
		if ov <= 0.0:
			return Vector2.ZERO
		min_ov = minf(min_ov, ov)
	return Vector2(min_ov, 0.0)


func _sample_point(a: Array, b: Array, axis: int) -> Vector3:
	# Centre de la intersecció aproximat: mitjana dels 6 vèrtexs no és exacte,
	# però serveix per localitzar la zona. Retornem el punt mitjà de les àrees.
	var cu := 0.0
	var cv := 0.0
	for p in [a[0], a[1], a[2], b[0], b[1], b[2]]:
		cu += p.x
		cv += p.y
	cu /= 6.0
	cv /= 6.0
	var coord: float = float(a[9])
	if axis == 0:
		return Vector3(coord, cu, cv)
	if axis == 1:
		return Vector3(cu, coord, cv)
	return Vector3(cu, cv, coord)
