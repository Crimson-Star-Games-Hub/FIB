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
##   INACCESSIBLE no s'arriba a peu a un dels punts de PASSOS

const FLOAT_GAP := 0.3
const BURIED := 0.35
const MIN_BITE := 0.35
const DOOR_OUT := 1.3
const REACH := 1.7
const PASS_REACH := 0.8
const NAV_CELL := 0.2
## Una porta més amunt que això sobre el terra (pas de ronda, càpsula) no s'ha de poder tocar des de baix.
const HIGH_DOOR := 2.5
## Peces fetes per encaixar en una altra al mateix origen, o per posar-hi al damunt.
const TOGETHER := [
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
]

## Principi del nom de les peces que no són del Kit Ciudad: la reserva i El Raso.
const OTHER_KITS: Array[String] = ["RV_", "RB_"]

var defectes := PackedStringArray()
var portes := 0
var triangles := 0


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
	var xf: Transform3D = p["node"].transform
	for raw: Array in CityKit.catalog().get(p["nom"], {}).get("solids", []):
		var local := Transform3D(Basis(Vector3.UP, deg_to_rad(raw[6])), Vector3(raw[0], raw[1], raw[2]))
		out.append({"xf": xf * local, "half": Vector3(raw[3], raw[4], raw[5]) * 0.5})
	return out


func _ground(world: Node, placed: Array) -> void:
	var grounds: Array = world.call("taula", "TERRES", [])
	for p: Dictionary in placed:
		if p["fons"] or _other_kit(p["nom"]):
			continue
		var y: float = p["node"].position.y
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
	var at: Vector3 = p["node"].position
	for q: Dictionary in placed:
		if q == p or _other_kit(q["nom"]):
			continue
		var local: Vector3 = (q["node"].transform as Transform3D).affine_inverse() * at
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
		data.append([p, _boxes(p), (p["node"].transform as Transform3D) * CityKit.bounds(p["nom"])])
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
	nav.filter_baking_aabb = AABB(Vector3(-lim[0], -12, lim[1]), Vector3(lim[0] * 2.0, 40, lim[2] - lim[1]))
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav, source, world)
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
	var from := Vector3(start[0], start[1], start[2])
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
			if goal.y - _ground_at(world, goal) > HIGH_DOOR:
				continue
			low += 1
			var path := NavigationServer3D.map_get_path(map, from, goal, true)
			if not path.is_empty() and path[path.size() - 1].distance_to(goal) <= REACH:
				open += 1
		good += open
		if low > 0 and open == 0:
			_bad("TANCADA", _tag(p))
	portes = good
	for at: Array in world.call("taula", "PASSOS", []):
		var goal := Vector3(at[0], at[1], at[2])
		var path := NavigationServer3D.map_get_path(map, from, goal, true)
		if path.is_empty() or path[path.size() - 1].distance_to(goal) > PASS_REACH:
			_bad("INACCESSIBLE", "el pas %s" % goal)
	NavigationServer3D.free_rid(region)
	NavigationServer3D.free_rid(map)
