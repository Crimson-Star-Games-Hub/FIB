class_name MaquetaCheck
extends RefCounted
## Comprovacions d'una maqueta sense haver-la de mirar: posicions, col·lisions i camins a peu.
## Les fan servir `tests/audit_maquetes.gd` i `tests/test_maquetes.gd`. Cada defecte és una
## línia que comença amb una paraula en majúscules:
##   FALTA       el nom de la peça no existeix
##   FLOTA       la peça és més amunt que el terra que té a sota
##   ENTERRADA   hi ha una terrassa més alta dins la petjada de la peça
##   ENCAVALCADA dues peces es fiquen l'una dins l'altra més de MIN_BITE
##   FORA        la peça surt dels LIMITS (si és de fons, poseu-hi {"fons": true})
##   TANCADA     no s'arriba a peu a cap porta de la peça des de l'ARRIBADA
##   VORA        el jugador arriba caminant o nedant als LIMITS sense que res visible l'aturi
##   INACCESSIBLE no s'arriba a peu a un dels punts de PASSOS

const FLOAT_GAP := 0.3
const BURIED := 0.35
const MIN_BITE := 0.35
const DOOR_OUT := 1.3
const REACH := 1.7
const PASS_REACH := 0.8
const NAV_CELL := 0.2
## Cada quants metres es mira la vora, i a quina distància de LIMITS ja seria un mur invisible.
const EDGE_STEP := 1.0
const EDGE_INSET := 0.95
## Distància màxima d'un punt de sortida al terreny caminable.
const GATE_REACH := 2.0
## Marge per donar per bona una sortida que es travessa i una porta que s'obre amb [E] (`SceneDoor.REACH_MARGIN`).
const EXIT_REACH := 1.5
const DOOR_REACH := 2.0
## Amplada del replà de fang que envolta una casa inundada.
const SILT_REACH := 5.0
const SEED_REACH := 3.0
## Una porta més amunt que això sobre el terra (pas de ronda, càpsula) no s'ha de poder tocar des de baix.
const HIGH_DOOR := 2.5
## Peces fetes per encaixar en una altra al mateix origen, o per posar-hi al damunt.
const TOGETHER := [
	["BCN_TempleInacabat", "BCN_TempleCimbori"],
	["GRX_SalaConsejo", "GRX_SalaConsejoCupula"], ["GRX_SalaConsejo", "GRX_SalaConsejoEstrado"],
	["GRX_SalaConsejoCupula", "GRX_SalaConsejoEstrado"], ["GRX_PalacioCarlosV", "GRX_PatioCarlosV"],
	["GRX_Carmen", "GRX_CarmenJardin"], ["GRX_TorreMuralla", "GRX_MuroTapial"], ["GRX_TorreMuralla", "GRX_MuroVidrio"],
	["TEC_TramRail", "TEC_CapsulaTransport"], ["ZGZ_Pilar", "ZGZ_PilarTorre"],
	["ZGZ_Assemblea", "ZGZ_Hemicicle"], ["ZGZ_Assemblea", "ZGZ_Estrada"], ["ZGZ_Hemicicle", "ZGZ_Hemicicle"],
	["ZGZ_Hemicicle", "ZGZ_Estrada"], ["MZ_BordeCrater", "MZ_BordeCrater"], ["MZ_BordeCrater", "MZ_SueloVitrificado"],
	["BCN_XamfraModernista", "BCN_FacanaRenda"], ["BCN_XamfraModernista", "BCN_FacanaRegia"],
	["BCN_XamfraModernista", "BCN_FacanaDarrere"], ["BCN_XamfraVagons", "BCN_FacanaRenda"],
	["BCN_TunelCorba", "BCN_TunelCorba"], ["BCN_TunelCorba", "BCN_TunelMetro"],
	["BCN_XamfraVagons", "BCN_FacanaRegia"], ["BCN_PontIlles", "BCN_FacanaRenda"], ["BCN_PontIlles", "BCN_FacanaRegia"],
	["MZ_TunelCurva", "MZ_TunelCurva"], ["MZ_TunelCurva", "MZ_TunelCerrado"],
	["MZ_TunelCurva", "MZ_TunelMetro"], ["MZ_TunelCurva", "MZ_TunelPuerta"], ["MZ_TunelCerrado", "MZ_DerrumbeMetro"],
	["MZ_PlazaFachada", "MZ_PlazaGradas"], ["MZ_PlazaGradas", "MZ_PlazaGradas"], ["MZ_SalaTrono", "MZ_PlazaGradas"],
	# Hospital de Terrassa: el cos d'entrada es clava dins de l'ala avançada, com el de debò.
	["HUT_Podi", "HUT_Tram"], ["HUT_Podi", "HUT_TramVell"], ["HUT_Podi", "HUT_Escala"],
	# Hospital genèric: unions de cantonada i de ràfec (vegeu el README del kit).
	["HOS_Facana", "HOS_Facana"], ["HOS_FacanaVella", "HOS_FacanaVella"], ["HOS_Facana", "HOS_FacanaVella"],
	["HOS_Facana", "HOS_Cantonada"], ["HOS_FacanaVella", "HOS_Cantonada"],
	["HOS_Facana", "HOS_Coberta"], ["HOS_Facana", "HOS_CobertaTecnica"],
	["HOS_FacanaVella", "HOS_Coberta"], ["HOS_FacanaVella", "HOS_CobertaTecnica"],
	["HOS_Entrada", "HOS_Coberta"], ["HOS_Entrada", "HOS_CobertaTecnica"],
	["HOS_Cantonada", "HOS_Coberta"], ["HOS_Cantonada", "HOS_CobertaTecnica"],
]

## Principi del nom de les peces que no són del Kit Ciudad: la reserva i El Raso.
const OTHER_KITS: Array[String] = ["RV_", "RB_"]

var defectes := PackedStringArray()
var portes := 0
var triangles := 0
## Terreny on s'arriba caminant des de l'arribada, vist des de dalt.
var abast: Array[PackedVector2Array] = []


## `world` és un `maqueta_world.gd` ja a l'arbre i amb `fusiona = false`.
func run(world: Node3D) -> PackedStringArray:
	var placed: Array = world.get("posades")
	_names(world)
	_ground(world, placed)
	_limits(world, placed)
	_overlaps(placed)
	_doors(world, placed)
	for p: Dictionary in placed:
		triangles += int(CityKit.catalog().get(p["nom"], {}).get("tris", 0))
	return defectes


## Carrega la maqueta d'una ciutat sense jugador, cel ni fusió de malles.
static func open_world(city: String, parent: Node) -> Node3D:
	var scene := (load("res://scenes/maquetes/%s.tscn" % city) as PackedScene).instantiate()
	var world: Node3D = scene.get_node("World")
	scene.remove_child(world)
	scene.free()
	world.set("fusiona", false)
	parent.add_child(world)
	return world


## Totes les ciutats que tenen escena.
static func cities() -> PackedStringArray:
	var out := PackedStringArray()
	for file in DirAccess.get_files_at("res://scenes/maquetes"):
		if file.ends_with(".tscn") and not file.begins_with("maqueta_"):
			out.append(file.get_basename())
	return out


func _bad(kind: String, text: String) -> void:
	defectes.append("%s %s" % [kind, text])


func _tag(p: Dictionary) -> String:
	var at: Vector3 = p["node"].position
	return "%s (%.1f, %.2f, %.1f)" % [p["nom"], at.x, at.y, at.z]


static func _other_kit(nom: String) -> bool:
	return OTHER_KITS.any(func(prefix: String) -> bool: return nom.begins_with(prefix))


func _names(world: Node) -> void:
	for key: String in ["PECES", "TIRES", "RODES"]:
		for row: Array in world.call("taula", key, []):
			if not _other_kit(row[0]) and not CityKit.catalog().has(row[0]):
				_bad("FALTA", row[0])


## Petjada de les col·lisions (o del model, si no en té), ja girada.
func _boxes(p: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var xf := _flat(p)
	for raw: Array in CityKit.catalog().get(p["nom"], {}).get("solids", []):
		var local := Transform3D(Basis(Vector3.UP, deg_to_rad(raw[6])), Vector3(raw[0], raw[1], raw[2]))
		out.append({"xf": xf * local, "half": Vector3(raw[3], raw[4], raw[5]) * 0.5})
	return out


## On és la peça segons la taula, sense el relleu del terreny.
static func _flat(p: Dictionary) -> Transform3D:
	var xf: Transform3D = p["node"].transform
	xf.origin.y -= float(p.get("puja", 0.0))
	return xf


func _ground(world: Node, placed: Array) -> void:
	var grounds: Array = world.call("taula", "TERRES", [])
	for p: Dictionary in placed:
		if p["fons"] or _other_kit(p["nom"]):
			continue
		var y := _flat(p).origin.y
		var under := -INF
		for box in _boxes(p):
			var c: Vector3 = box["xf"].origin
			var foot: float = c.y - box["half"].y
			for g: Array in grounds:
				if c.x < g[0] or c.x > g[1] or c.z < g[2] or c.z > g[3]:
					continue
				if g[4] <= foot + BURIED:
					under = maxf(under, g[4])
				elif not p["clavada"] and g[4] > y + BURIED and g[6] < c.y + box["half"].y and g[4] > c.y:
					_bad("ENTERRADA", "%s sota el terra de cota %.2f" % [_tag(p), g[4]])
					under = y
					break
		if p["clavada"] or under == -INF or y - under <= FLOAT_GAP or _rests(p, placed):
			continue
		_bad("FLOTA", "%s a %.2f m del terra" % [_tag(p), y - under])


## Si la peça reposa sobre una altra (un remat sobre una casa, una càpsula sobre el rail).
func _rests(p: Dictionary, placed: Array) -> bool:
	var at := _flat(p).origin
	for q: Dictionary in placed:
		if q == p or _other_kit(q["nom"]):
			continue
		var local: Vector3 = _flat(q).affine_inverse() * at
		if CityKit.bounds(q["nom"]).grow(0.4).has_point(local):
			return true
	return false


func _limits(world: Node, placed: Array) -> void:
	var lim: Array = world.call("taula", "LIMITS", [])
	if lim.is_empty():
		return
	for p: Dictionary in placed:
		var at: Vector3 = p["node"].position
		if not p["fons"] and (absf(at.x) > lim[0] + 8.0 or at.z < lim[1] - 8.0 or at.z > lim[2] + 8.0):
			_bad("FORA", _tag(p))


func _overlaps(placed: Array) -> void:
	var data: Array = []
	for p: Dictionary in placed:
		if p["fons"] or _other_kit(p["nom"]):
			continue
		data.append([p, _boxes(p), _flat(p) * CityKit.bounds(p["nom"])])
	for i in data.size():
		for j in range(i + 1, data.size()):
			var a: Dictionary = data[i][0]
			var b: Dictionary = data[j][0]
			if not (data[i][2] as AABB).intersects(data[j][2]) or [a["nom"], b["nom"]] in TOGETHER or [b["nom"], a["nom"]] in TOGETHER:
				continue
			var bite := 0.0
			for ba: Dictionary in data[i][1]:
				for bb: Dictionary in data[j][1]:
					bite = maxf(bite, _bite(ba, bb))
			if bite > MIN_BITE:
				_bad("ENCAVALCADA", "%s amb %s: %.2f m" % [_tag(a), _tag(b), bite])


## Quant es fiquen dues caixes que només giren sobre Y (eixos separadors en planta).
func _bite(a: Dictionary, b: Dictionary) -> float:
	var xa: Transform3D = a["xf"]
	var xb: Transform3D = b["xf"]
	var d := xb.origin - xa.origin
	var best: float = a["half"].y + b["half"].y - absf(d.y)
	if best <= 0.0:
		return 0.0
	for axis: Vector3 in [xa.basis.x, xa.basis.z, xb.basis.x, xb.basis.z]:
		var reach := 0.0
		for box: Dictionary in [a, b]:
			var bs: Basis = box["xf"].basis
			reach += absf(axis.dot(bs.x)) * box["half"].x + absf(axis.dot(bs.z)) * box["half"].z
		best = minf(best, reach - absf(axis.dot(d)))
		if best <= 0.0:
			return 0.0
	return best


## Cota de la terra més alta que hi ha sota un punt.
func _ground_at(world: Node, at: Vector3) -> float:
	var best := -INF
	for g: Array in world.call("taula", "TERRES", []):
		if at.x >= g[0] and at.x <= g[1] and at.z >= g[2] and at.z <= g[3] and g[4] <= at.y + 0.5:
			best = maxf(best, g[4])
	return best


## Malla de navegació amb les col·lisions reals i camí de l'arribada a cada porta.
func _doors(world: Node3D, placed: Array) -> void:
	var start: Array = world.call("taula", "ARRIBADA", [])
	if start.is_empty():
		_bad("FALTA", "ARRIBADA")
		return
	var nav := NavigationMesh.new()
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.cell_size = NAV_CELL
	nav.cell_height = 0.1
	nav.agent_radius = 0.4
	nav.agent_height = 1.8
	nav.agent_max_climb = 0.6  # STEP_UP_HEIGHT del jugador
	nav.agent_max_slope = 46.0
	var lim: Array = world.call("taula", "LIMITS", [60.0, -60.0, 60.0])
	# Fins on para la xarxa invisible del darrere del perímetre, que no s'hauria de poder tocar mai.
	var net := float(world.call("vora"))
	lim = [lim[0] + net, lim[1] - net, lim[2] + net]
	# Un metre més enllà: si no, la vora del càlcul faria de paret.
	nav.filter_baking_aabb = AABB(Vector3(-lim[0] - 1.0, -12, lim[1] - 1.0), Vector3(lim[0] * 2.0 + 2.0, 40, lim[2] - lim[1] + 2.0))
	var source := NavigationMeshSourceGeometryData3D.new()
	# Els murs invisibles no compten: la vora l'ha de tancar alguna cosa que es vegi.
	var hidden := world.get_node_or_null("Limits")
	if hidden != null:
		world.remove_child(hidden)
	var closed := _close_exits(world)
	NavigationServer3D.parse_source_geometry_data(nav, source, world)
	closed.free()
	if hidden != null:
		world.add_child(hidden)
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	var map := NavigationServer3D.map_create()
	NavigationServer3D.map_set_cell_size(map, NAV_CELL)
	NavigationServer3D.map_set_cell_height(map, 0.1)
	var region := NavigationServer3D.region_create()
	NavigationServer3D.map_set_use_async_iterations(map, false)
	NavigationServer3D.region_set_use_async_iterations(region, false)
	NavigationServer3D.region_set_map(region, map)
	NavigationServer3D.region_set_navigation_mesh(region, nav)
	NavigationServer3D.map_set_active(map, true)
	NavigationServer3D.map_force_update(map)
	var from: Vector3 = world.call("puja", Vector3(start[0], start[1], start[2]))
	var good := 0
	for p: Dictionary in placed:
		if p["fons"]:
			continue
		var doors := CityKit.anchors(p["nom"], "door")
		if doors.is_empty():
			continue
		var open := 0
		var low := 0
		for door in doors:
			var out := Basis(Vector3.UP, deg_to_rad(door["yaw"])) * Vector3(0, 0, DOOR_OUT)
			var goal: Vector3 = (p["node"].transform as Transform3D) * (Vector3(door["position"]) + out)
			var low_goal := goal - Vector3.UP * float(p.get("puja", 0.0))
			if low_goal.y - _ground_at(world, low_goal) > HIGH_DOOR:
				continue
			low += 1
			var path := NavigationServer3D.map_get_path(map, from, goal, true)
			if not path.is_empty() and path[path.size() - 1].distance_to(goal) <= REACH or _by_swimming(world, goal):
				open += 1
		good += open
		# Una porta de la ciutat dona a fora: aquí la tapa `_close_exits` i la comprova `_exits`.
		if low > 0 and open == 0 and not _is_gate(world, p["node"].position):
			_bad("TANCADA", _tag(p))
	portes = good
	for at: Array in world.call("taula", "PASSOS", []):
		var goal: Vector3 = world.call("puja", Vector3(at[0], at[1], at[2]))
		var path := NavigationServer3D.map_get_path(map, from, goal, true)
		if path.is_empty() or path[path.size() - 1].distance_to(goal) > PASS_REACH:
			_bad("INACCESSIBLE", "el pas %s" % goal)
	_edges(world, nav, from, lim)
	_exits(world)
	NavigationServer3D.free_rid(region)
	NavigationServer3D.free_rid(map)


func _is_gate(world: Node3D, at: Vector3) -> bool:
	return world.call("taula", "SORTIDES", []).any(func(e: Array) -> bool: return Vector2(e[3] - at.x, e[5] - at.z).length() < GATE_REACH)


## Una casa que sura o té els peus a l'aigua: s'hi arriba nedant i s'hi puja agafant-se a la vora. Al voltant
## de les que toquen fons el fang fa un replà, on ja s'hi fa peu.
func _by_swimming(world: Node3D, goal: Vector3) -> bool:
	var relleu: CiutatRelleu = world.get("relleu")
	if relleu == null or not relleu.has_bed:
		return false
	for w: Array in world.call("taula", "AIGUA", []):
		if w[5] != "mar" or goal.y - float(w[4]) >= WaterLevel.CLIMB_OUT - WaterLevel.SWIM_DEPTH:
			continue
		var sea := Rect2(w[0], w[2], w[1] - w[0], w[3] - w[2])
		for k in 9:
			var p := Vector2(goal.x, goal.z) + (Vector2.ZERO if k == 0 else Vector2.from_angle(TAU * k / 8.0) * SILT_REACH)
			if sea.has_point(p) and float(w[4]) - relleu.fons(p.x, p.y) > WaterLevel.SWIM_DEPTH:
				return true
	return false


## A cada sortida s'hi ha de poder arribar.
func _exits(world: Node3D) -> void:
	for e: Array in world.call("taula", "SORTIDES", []):
		var at := Vector2(e[3], e[5])
		var far := DOOR_REACH if _is_door(e) else EXIT_REACH
		var half := Vector2(float(e[6]) * 0.5 + far, float(e[7]) * 0.5 + far)
		var zone := PackedVector2Array([at - half, at + Vector2(half.x, -half.y), at + half, at + Vector2(-half.x, half.y)])
		var close := abast.any(func(shape: PackedVector2Array) -> bool: return not Geometry2D.intersect_polygons(shape, zone).is_empty())
		if not close:
			_bad("TANCADA", "la sortida %s (%.0f, %.0f)" % [e[2] if e[2] != "" else e[0], at.x, at.y])


## Porta que s'obre amb [E] des de fora: no s'hi ha de passar, només acostar-s'hi.
func _is_door(e: Array) -> bool:
	return e.size() > 8 and e[8] == "porta"


## Tapa les sortides mentre es calcula el terreny: qui les travessa ja és a un altre lloc.
func _close_exits(world: Node3D) -> Node3D:
	var all := Node3D.new()
	world.add_child(all)
	for e: Array in world.call("taula", "SORTIDES", []):
		if _is_door(e):
			continue
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var wide: bool = float(e[6]) >= float(e[7])
		box.size = Vector3(float(e[6]) + 0.8, 4.0, 0.4) if wide else Vector3(0.4, 4.0, float(e[7]) + 0.8)
		shape.shape = box
		body.add_child(shape)
		body.position = Vector3(e[3], float(e[4]) + 2.0, e[5])
		all.add_child(body)
	return all


## Trossos del terreny on s'arriba caminant des d'algun dels punts, vistos des de dalt.
func _reachable(nav: NavigationMesh, seeds: Array[Vector3]) -> Array[PackedVector2Array]:
	var points := nav.get_vertices()
	var neighbours := {}
	for i in nav.get_polygon_count():
		var poly := nav.get_polygon(i)
		for k in poly.size():
			var a := poly[k]
			var b := poly[(k + 1) % poly.size()]
			(neighbours.get_or_add(Vector2i(mini(a, b), maxi(a, b)), []) as Array).append(i)
	var queue: Array[int] = []
	for seed in seeds:
		var best := -1
		var near := SEED_REACH
		for i in nav.get_polygon_count():
			var poly := nav.get_polygon(i)
			for k in range(2, poly.size()):
				var d := Geometry3D.get_closest_point_to_segment(seed, points[poly[k]], (points[poly[0]] + points[poly[k - 1]]) * 0.5).distance_to(seed)
				if d < near or (absf(points[poly[k]].y - seed.y) < 1.2 and Geometry2D.point_is_inside_triangle(Vector2(seed.x, seed.z),
						_flat2(points[poly[0]]), _flat2(points[poly[k - 1]]), _flat2(points[poly[k]]))):
					near = minf(near, d)
					best = i
		if best >= 0:
			queue.append(best)
	var seen := {}
	for i in queue:
		seen[i] = true
	var out: Array[PackedVector2Array] = []
	while not queue.is_empty():
		var i: int = queue.pop_back()
		var poly := nav.get_polygon(i)
		var shape := PackedVector2Array()
		for k in poly.size():
			shape.append(_flat2(points[poly[k]]))
			var edge := Vector2i(mini(poly[k], poly[(k + 1) % poly.size()]), maxi(poly[k], poly[(k + 1) % poly.size()]))
			for other: int in neighbours[edge]:
				if not seen.has(other):
					seen[other] = true
					queue.append(other)
		out.append(shape)
	return out


static func _flat2(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


## Cap tram de LIMITS no ha de ser accessible, fora de les portes: allà hi ha un mur que no es veu.
func _edges(world: Node3D, nav: NavigationMesh, from: Vector3, lim: Array) -> void:
	var exits: Array = world.call("taula", "SORTIDES", [])
	# Un cap de carretera també és una sortida, encara que no en sigui cap fila.
	var roads: Array = world.call("taula", "CAPS_OBERTS", [])
	var seeds: Array[Vector3] = [from]
	# Des de l'aigua es neda a tot arreu: un punt del fons ja val per a tot el que està inundat.
	var relleu: CiutatRelleu = world.get("relleu")
	var wet := relleu != null and relleu.has_bed
	if wet:
		for w: Array in world.call("taula", "AIGUA", []):
			var r := Rect2(w[0], w[2], w[1] - w[0], w[3] - w[2]).intersection(Rect2(-lim[0], lim[1], lim[0] * 2.0, lim[2] - lim[1]))
			if r.has_area():
				var c := r.get_center()
				seeds.append(Vector3(c.x, relleu.fons(c.x, c.y), c.y))
	abast = _reachable(nav, seeds)
	for side in 4:
		var along: float = float(lim[2]) - float(lim[1]) if side < 2 else float(lim[0]) * 2.0
		var open := []
		for k in int(along / EDGE_STEP):
			var t := (k + 0.5) * EDGE_STEP
			var p: Vector2 = [Vector2(-lim[0] + EDGE_INSET, lim[1] + t), Vector2(lim[0] - EDGE_INSET, lim[1] + t),
				Vector2(-lim[0] + t, lim[1] + EDGE_INSET), Vector2(-lim[0] + t, lim[2] - EDGE_INSET)][side]
			var leak := false
			if not exits.any(func(e: Array) -> bool: return Rect2(e[3] - e[6] * 0.5, e[5] - e[7] * 0.5, e[6], e[7]).grow(2.4).has_point(p)) \
					and not roads.any(func(r: Rect2) -> bool: return r.has_point(p)):
				leak = abast.any(func(shape: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(p, shape))
			if leak and (open.is_empty() or t - open[-1][1] > EDGE_STEP * 1.5):
				open.append([t, t])
			elif leak:
				open[-1][1] = t
		for o: Array in open:
			var a: float = o[0] + (float(lim[1]) if side < 2 else -float(lim[0]))
			var b: float = o[1] + (float(lim[1]) if side < 2 else -float(lim[0]))
			_bad("VORA", "%s oberta de %s %.0f a %.0f" % [["ponent", "llevant", "nord", "sud"][side], "z" if side < 2 else "x", a, b])
