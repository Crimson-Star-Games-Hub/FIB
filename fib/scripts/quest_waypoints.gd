class_name QuestWaypoints
extends RefCounted
## Registre central de waypoints de missió (coordenades del món i mapa on
## viuen). No és estat persistent: els marcadors visibles es deriven de les
## missions actives i dels objectius ja descoberts (`objective_visible`), de
## manera que es guarden amb la mateixa partida que el progrés de la missió.
##
## Cada clau exterior és l'id de la missió i la interior l'id de l'objectiu.
## `map` coincideix amb les claus de `MapScreen.MAPS`; `floor` és la planta del
## mapa i `x`/`z` són coordenades del món de l'escena (1 unitat = 1 metre).

const WAYPOINTS := {
	"despertar": {
		"parlar_amb_alcalde": {"map": "ajuntament", "floor": 3, "x": 2.0, "z": -8.35, "label": "Alcalde"},
		"activar_inhibidor": {"map": "bunker", "floor": 0, "x": 0.0, "z": -20.0, "label": "Sala de control"},
		"tornar_alcalde": {"map": "ajuntament", "floor": 3, "x": 2.0, "z": -8.35, "label": "Alcalde"},
	},
	"rescat_motel": {
		"parlar_elias": {"map": "motel", "floor": 0, "x": -12.0, "z": 0.0, "label": "Recepció"},
		"resoldre": {"map": "motel", "floor": 0, "x": 11.5, "z": 8.5, "label": "Habitació 3"},
	},
	"cambra_freda": {
		"bateries": {"map": "fabrica_conserves", "floor": 0, "x": -5.5, "z": -2.2, "label": "Nuria"},
	},
	"reliquiari_martirs": {
		"tornar": {"map": "esglesia", "floor": 0, "x": 0.0, "z": -14.4, "label": "Rector Andrés"},
	},
	"sota_lona": {
		"bateria": {"map": "raso", "floor": 0, "x": 73.0, "z": 28.9, "label": "Cotxe d'en Paco"},
		"corretja": {"map": "raso", "floor": 0, "x": 73.0, "z": 28.9, "label": "Cotxe d'en Paco"},
		"combustible": {"map": "raso", "floor": 0, "x": 73.0, "z": 28.9, "label": "Cotxe d'en Paco"},
		"claus": {"map": "raso", "floor": 0, "x": 67.65, "z": 23.2, "label": "Paco"},
	},
	"remeis_arrabal": {
		"recollir": {"map": "caos_caridad", "floor": 0, "x": 3.7, "z": 1.7, "label": "Hermana Ángeles"},
		"tornar": {"map": "caos_arrabal", "floor": 0, "x": -22.8, "z": 18.8, "label": "La Tomasa"},
	},
	"porta_oberta": {
		"alliberar": {"map": "caos_almacen", "floor": 0, "x": 9.0, "z": 5.6, "label": "Gàbia"},
	},
	"ulls_de_sentinella": {
		"nuclis": {"map": "caos_ensanche", "floor": 0, "x": 30.0, "z": -19.6, "label": "Ingeniera Salma"},
	},
	"registre_de_noms": {
		"registre": {"map": "caos_estacion", "floor": 0, "x": -11.6, "z": 32.0, "label": "Nadia"},
	},
	"contracte_ga": {
		"destruir": {"map": "bunker", "floor": 0, "x": 0.0, "z": -24.0, "label": "Inhibidor"},
	},
	"riba_nord": {
		"control": {"map": "zaragoza", "floor": 0, "x": 46.0, "z": -62.0, "label": "Control Norte",
			"variants": {"marxa_costat_horda": {"x": 46.0, "z": -80.0, "label": "Control Norte"}}},
		"informar": {"map": "zaragoza", "floor": 0, "x": -36.0, "z": 4.5, "label": "Capitana Gascón",
			"variants": {"marxa_costat_horda": {"x": 50.6, "z": -131.0, "label": "Capatàs Rejón"}}},
	},
	"marxa_ebre": {
		"triar_costat": {"map": "zaragoza_asamblea", "floor": 0, "x": 1.4, "z": 0.2, "label": "Delegada Clara"},
		"escaramussa": {"map": "zaragoza", "floor": 0, "x": 46.0, "z": -26.0, "label": "Puente de Piedra"},
		"subministrar": {"map": "zaragoza", "floor": 0, "x": -36.0, "z": 4.5, "label": "Capitana Gascón",
			"variants": {"marxa_costat_horda": {"x": 50.6, "z": -95.0, "label": "Capatàs Rejón"}}},
	},
	"batalla_presa": {
		"vencer": {"map": "zaragoza", "floor": 0, "x": -28.2, "z": 2.0, "label": "Sala de turbines"},
		"raid_polvora": {"map": "zaragoza", "floor": 0, "x": 8.0, "z": -96.6, "label": "Pólvora de la Horda"},
		"raid_metge": {"map": "zaragoza", "floor": 0, "x": 8.0, "z": -117.2, "label": "Metge de la Horda"},
		"raid_aigua": {"map": "zaragoza", "floor": 0, "x": -51.6, "z": -112.4, "label": "Aigua de la Horda"},
		"decidir": {"map": "zaragoza", "floor": 0, "x": -35.6, "z": -1.3, "label": "Quadre general"},
	},
	"gesta_puerto": {
		"netejar_cauce": {"map": "puerto_hundido_cauce", "floor": 0, "x": 0.0, "z": 10.0, "label": "Pas del Cauce"},
		"assegurar_dique": {"map": "puerto_hundido_dique", "floor": 0, "x": 6.0, "z": -39.0, "label": "Control del Dique"},
	},
	"gesta_barcelona": {
		"ocupar_control": {"map": "barcelona_montjuic", "floor": 0, "x": 0.0, "z": 43.0, "label": "Control de Montjuïc"},
		"ocupar_torre": {"map": "barcelona_montjuic", "floor": 0, "x": 38.0, "z": 48.0, "label": "Torre del Telefèric"},
	},
	"gesta_terra": {
		"proves_campus": {"map": "hospital_universitari", "floor": 0, "x": -38.6, "z": 15.6, "label": "Armari del transformador"},
		"proves_magatzem": {"map": "hospital_universitari", "floor": 0, "x": -29.0, "z": -9.1, "label": "Magatzem de servei"},
		"decidir": {"map": "zaragoza_asamblea", "floor": 0, "x": 1.4, "z": 0.2, "label": "Delegada Clara"},
	},
	"preparacio_cde": {
		"parlar_clara": {"map": "zaragoza_asamblea", "floor": 0, "x": 1.4, "z": 0.2, "label": "Delegada Clara"},
		"mirar_comportes": {"map": "zaragoza", "floor": 0, "x": -46.7, "z": -4.2, "label": "Quadre de les comportes"},
		"mirar_sala": {"map": "zaragoza", "floor": 0, "x": -35.6, "z": -1.3, "label": "Quadre general"},
		"informar": {"map": "zaragoza_asamblea", "floor": 0, "x": 1.4, "z": 0.2, "label": "Delegada Clara"},
	},
	"gesta_horda": {
		"entrar_arena": {"map": "m_zero_monumental", "floor": 0, "x": 0.0, "z": -24.0, "label": "La Arena"},
		"portar_nuclis": {"map": "m_zero_monumental", "floor": 0, "x": -8.0, "z": 30.0, "label": "Cacic Brama"},
	},
	"penitencia_horda": {
		"baixar_zona_cero": {"map": "m_zero", "floor": 0, "x": 0.0, "z": -37.5, "label": "Zona Cero"},
	},
	"estela_peca": {
		"parlar_salma": {"map": "caos_ensanche", "floor": 0, "x": 30.0, "z": -19.6, "label": "Ingeniera Salma"},
		"detectar_estela": {"map": "platja_naufragi", "floor": 0, "x": -9.0, "z": -9.0, "label": "Punt de recollida"},
		"recuperar_peca": {"map": "platja_naufragi", "floor": 0, "x": -9.0, "z": -9.0, "label": "Punt de recollida"},
	},
	"rastre_alcalde": {
		"trobar_cos": {"map": "venta_contador", "floor": 0, "x": 17.5, "z": 3.9, "label": "Porta de la venta"},
		"agafar_itinerari": {"map": "venta_contador", "floor": 0, "x": 17.5, "z": 3.9, "label": "Porta de la venta"},
	},
	"financament_empresa": {
		"puja_segona_planta": {"map": "mansion", "floor": 1, "x": 0.0, "z": -6.5, "label": "Galeria nord"},
		"convencer_guarda": {"map": "mansion", "floor": 1, "x": -17.5, "z": -20.5, "label": "Despatx VIP"},
		"parlar_president": {"map": "mansion", "floor": 1, "x": -18.5, "z": -20.5, "label": "Despatx privat"},
		"tornar_planta_baixa": {"map": "mansion", "floor": 0, "x": 0.0, "z": -3.0, "label": "Escala"},
	},
	"successio": {
		"parlar_carlos": {"map": "ajuntament", "floor": 3, "x": -7.9, "z": -4.7, "label": "Carlos"},
		"parlar_andres": {"map": "esglesia", "floor": 0, "x": 0.0, "z": -14.4, "label": "Rector Andrés"},
		"parlar_garcia": {"map": "hospital", "floor": 0, "x": -18.0, "z": 4.2, "label": "Doctor Garcia"},
		"parlar_lider": {"map": "camp_vandals", "floor": 0, "x": -0.5, "z": -24.95, "label": "Javier"},
		"carlos_parlar_sargento": {"map": "raso", "floor": 0, "x": 16.5, "z": -29.5, "label": "Sargento"},
		"carlos_ordenar_assalt": {"map": "ajuntament", "floor": 3, "x": -7.9, "z": -4.7, "label": "Carlos"},
		"carlos_assaltar_camp": {"map": "camp_vandals", "floor": 0, "x": 0.0, "z": 12.0, "label": "Camp dels Vàndalos"},
		"carlos_tornar": {"map": "ajuntament", "floor": 3, "x": -7.9, "z": -4.7, "label": "Carlos"},
		"andres_parlar_pilar": {"map": "raso", "floor": 0, "x": -8.8, "z": 49.8, "label": "Pilar"},
		"andres_acte": {"map": "esglesia", "floor": 0, "x": 0.0, "z": -14.4, "label": "Rector Andrés"},
		"andres_parlar_sargento": {"map": "raso", "floor": 0, "x": 16.5, "z": -29.5, "label": "Sargento"},
		"andres_parlar_carlos": {"map": "ajuntament", "floor": 3, "x": -7.9, "z": -4.7, "label": "Carlos"},
		"andres_parlar_javier": {"map": "camp_vandals", "floor": 0, "x": -0.5, "z": -24.95, "label": "Javier"},
		"andres_convencer_garcia": {"map": "hospital", "floor": 0, "x": -18.0, "z": 4.2, "label": "Doctor Garcia"},
		"andres_tornar": {"map": "esglesia", "floor": 0, "x": 0.0, "z": -14.4, "label": "Rector Andrés"},
		"garcia_parlar_javier": {"map": "camp_vandals", "floor": 0, "x": -0.5, "z": -24.95, "label": "Javier"},
		"garcia_parlar_sargento": {"map": "raso", "floor": 0, "x": 16.5, "z": -29.5, "label": "Sargento"},
		"garcia_parlar_carlos": {"map": "ajuntament", "floor": 3, "x": -7.9, "z": -4.7, "label": "Carlos"},
		"garcia_confirmar_javier": {"map": "camp_vandals", "floor": 0, "x": -0.5, "z": -24.95, "label": "Javier"},
		"garcia_tornar": {"map": "hospital", "floor": 0, "x": -18.0, "z": 4.2, "label": "Doctor Garcia"},
		"vandalo_parlar_javier": {"map": "camp_vandals", "floor": 0, "x": -0.5, "z": -24.95, "label": "Javier"},
		"vandalo_assaltar": {"map": "ajuntament", "floor": 3, "x": 2.0, "z": -8.0, "label": "Despatx de l'Alcalde"},
		"vandalo_tornar": {"map": "ajuntament", "floor": 3, "x": 2.0, "z": -8.0, "label": "Javier"},
		"vandalo_convencer_garcia": {"map": "hospital", "floor": 0, "x": -18.0, "z": 4.2, "label": "Doctor Garcia"},
	},
}

## Fletxes per a vuit sectors des del davant del jugador (0 = endavant).
const ARROWS: Array[String] = ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖"]

# Cost dels salts entre escenes o plantes dins del calculador de ruta (metres
# equivalents) perquè el camí prefereixi sempre el pas més curt raonable.
const ROUTE_PORTAL_COST := 1.0
const ROUTE_STAIR_COST := 0.5
const ROUTE_INF := 1.0e12


## Primer pas per anar cap a un waypoint des de la posició actual: si és a la
## mateixa planta i mapa, el mateix objectiu; si és en una altra planta o
## escena, el portal o escala següent del camí (vegeu `SceneTransitions` i
## `MapScreen`). Retorna `kind = objective|portal|stairs` amb la coordenada on
## ha de mirar la fletxa, o buit si no hi ha cap ruta coneguda.
static func guidance_for(waypoint: Dictionary, current_map: String,
		current_floor: int, from_x: float, from_z: float) -> Dictionary:
	if waypoint.is_empty() or current_map.is_empty():
		return {}
	var target_map := String(waypoint.get("map", ""))
	var target_floor := int(waypoint.get("floor", 0))
	if not MapScreen.MAPS.has(current_map) or not MapScreen.MAPS.has(target_map):
		return {}
	if target_map == current_map and target_floor == current_floor:
		return {
			"kind": "objective",
			"map": target_map,
			"floor": target_floor,
			"x": float(waypoint.get("x", 0.0)),
			"z": float(waypoint.get("z", 0.0)),
			"label": String(waypoint.get("label", "Objectiu")),
		}
	var graph := _build_route_nodes(waypoint)
	var nodes: Array = graph["nodes"]
	var explicit: Array = graph["explicit"]
	var target_index := int(graph["target_index"])
	var count := nodes.size()
	var adj: Array = []
	for i in range(count):
		adj.append([])
	for edge in explicit:
		var ia := int(edge[0])
		var ib := int(edge[1])
		var cost := float(edge[2])
		adj[ia].append({"to": ib, "cost": cost})
		adj[ib].append({"to": ia, "cost": cost})
	# Dins d'un mateix mapa i planta es pot caminar directament entre dos nodes.
	for i in range(count):
		var ni: Dictionary = nodes[i]
		for j in range(i + 1, count):
			var nj: Dictionary = nodes[j]
			if String(ni.get("map", "")) != String(nj.get("map", "")):
				continue
			if int(ni.get("floor", 0)) != int(nj.get("floor", 0)):
				continue
			var dx := float(nj.get("x", 0.0)) - float(ni.get("x", 0.0))
			var dz := float(nj.get("z", 0.0)) - float(ni.get("z", 0.0))
			var walk := sqrt(dx * dx + dz * dz)
			adj[i].append({"to": j, "cost": walk})
			adj[j].append({"to": i, "cost": walk})
	# Dijkstra des del jugador: qualsevol node del mapa i planta actuals hi és
	# accessible caminant; la resta només per portals o escales.
	var dist: Array = []
	var prev: Array = []
	var visited: Array = []
	for i in range(count):
		dist.append(ROUTE_INF)
		prev.append(-1)
		visited.append(false)
		var n: Dictionary = nodes[i]
		if String(n.get("map", "")) == current_map and int(n.get("floor", 0)) == current_floor:
			var dx := float(n.get("x", 0.0)) - from_x
			var dz := float(n.get("z", 0.0)) - from_z
			var d := sqrt(dx * dx + dz * dz)
			if d < float(dist[i]):
				dist[i] = d
				prev[i] = -2
	for _step in range(count):
		var u := -1
		var best := ROUTE_INF
		for i in range(count):
			if not bool(visited[i]) and float(dist[i]) < best:
				best = float(dist[i])
				u = i
		if u == -1:
			break
		visited[u] = true
		for edge in adj[u]:
			var v := int(edge.get("to", -1))
			if v < 0 or bool(visited[v]):
				continue
			var nd := best + float(edge.get("cost", 0.0))
			if nd < float(dist[v]) - 0.0001:
				dist[v] = nd
				prev[v] = u
	if float(dist[target_index]) >= ROUTE_INF * 0.5:
		return {}
	var path: Array = []
	var cur := target_index
	while cur >= 0:
		path.push_front(cur)
		var p := int(prev[cur])
		if p == -2:
			break
		if p < 0:
			return {}
		cur = p
	var first: Dictionary = (nodes[int(path[0])] as Dictionary).duplicate()
	var kind := String(first.get("kind", "objective"))
	var label := String(first.get("label", ""))
	if kind == "stairs" and path.size() > 1:
		var next_floor := int((nodes[int(path[1])] as Dictionary).get("floor", current_floor))
		label = "Escala ↑" if next_floor > current_floor else "Escala ↓"
	return {
		"kind": kind,
		"map": String(first.get("map", "")),
		"floor": int(first.get("floor", 0)),
		"x": float(first.get("x", 0.0)),
		"z": float(first.get("z", 0.0)),
		"label": label,
	}


static func _build_route_nodes(target: Dictionary) -> Dictionary:
	var nodes: Array = []
	var explicit: Array = []
	for link in SceneTransitions.portal_links():
		var link_dict: Dictionary = link
		var a: Dictionary = (link_dict.get("a", {}) as Dictionary).duplicate()
		a["kind"] = "portal"
		var ia := nodes.size()
		nodes.append(a)
		var b: Dictionary = (link_dict.get("b", {}) as Dictionary).duplicate()
		b["kind"] = "portal"
		var ib := nodes.size()
		nodes.append(b)
		explicit.append([ia, ib, ROUTE_PORTAL_COST])
	# Escales: un node per planta i aresta entre plantes consecutives.
	for map_id in MapScreen.MAPS.keys():
		var stairs: Array = MapScreen.map_definition(String(map_id)).get("stairs", [])
		if stairs.is_empty():
			continue
		var by_floor := {}
		for s in stairs:
			if not (s is Dictionary):
				continue
			var stair: Dictionary = s
			var floor := int(stair.get("floor", 0))
			var x0 := float(stair.get("x0", 0.0))
			var x1 := float(stair.get("x1", 0.0))
			var z0 := float(stair.get("z0", 0.0))
			var z1 := float(stair.get("z1", 0.0))
			var idx := nodes.size()
			nodes.append({
				"kind": "stairs",
				"map": String(map_id),
				"floor": floor,
				"x": (x0 + x1) * 0.5,
				"z": (z0 + z1) * 0.5,
				"label": "Escala",
			})
			by_floor[floor] = idx
		var floors: Array = by_floor.keys()
		floors.sort()
		for k in range(floors.size() - 1):
			var f0 := int(floors[k])
			var f1 := int(floors[k + 1])
			if f1 == f0 + 1:
				explicit.append([int(by_floor[f0]), int(by_floor[f1]), ROUTE_STAIR_COST])
	var target_index := nodes.size()
	nodes.append({
		"kind": "objective",
		"map": String(target.get("map", "")),
		"floor": int(target.get("floor", 0)),
		"x": float(target.get("x", 0.0)),
		"z": float(target.get("z", 0.0)),
		"label": String(target.get("label", "Objectiu")),
	})
	return {"nodes": nodes, "explicit": explicit, "target_index": target_index}


## Definició d'un waypoint per a un objectiu concret (buit si no en té).
static func for_objective(quest_id: StringName, objective_id: String) -> Dictionary:
	var quest_key := String(quest_id)
	if not WAYPOINTS.has(quest_key):
		return {}
	var objectives: Dictionary = WAYPOINTS[quest_key]
	if not objectives.has(objective_id):
		return {}
	var entry: Dictionary = objectives[objective_id]
	var out := entry.duplicate(true)
	# El mateix objectiu pot ser en un altre lloc segons el bàndol: `variants` va per flag.
	out.erase("variants")
	var variants: Dictionary = entry.get("variants", {})
	for flag: String in variants:
		if _flag_is_on(flag):
			out.merge(variants[flag], true)
	out["quest_id"] = quest_id
	out["objective_id"] = objective_id
	return out


## Waypoints pendents i descoberts d'una missió activa, en l'ordre dels
## objectius. El primer pendent porta `primary = true`.
static func pending_for(quest_id: StringName, qm = null) -> Array:
	var out: Array = []
	if quest_id.is_empty():
		return out
	var manager: Variant = qm if qm != null else _default_manager()
	if manager == null:
		return out
	if not bool(manager.call("is_active", quest_id)):
		return out
	var objectives: Array = manager.call("get_objectives", quest_id)
	for obj in objectives:
		if not (obj is Dictionary):
			continue
		var oid := String((obj as Dictionary).get("id", ""))
		if not bool(manager.call("objective_visible", quest_id, oid)):
			continue
		var required := int(manager.call("objective_required", quest_id, oid))
		var progress := int(manager.call("objective_progress", quest_id, oid))
		if progress >= required:
			continue
		var wp := for_objective(quest_id, oid)
		if wp.is_empty():
			continue
		wp["description"] = String((obj as Dictionary).get("description", ""))
		wp["primary"] = out.is_empty()
		out.append(wp)
	return out


## Waypoint principal (primer objectiu pendent descobert amb coordenades).
static func primary_for(quest_id: StringName, qm = null) -> Dictionary:
	var list := pending_for(quest_id, qm)
	if list.is_empty():
		return {}
	return list[0]


## Marcadors d'una missió per dibuixar al mapa local d'una planta concreta.
static func markers_for_map(quest_id: StringName, map_id: String, floor: int, qm = null) -> Array:
	var out: Array = []
	for wp in pending_for(quest_id, qm):
		if String(wp.get("map", "")) != map_id:
			continue
		if int(wp.get("floor", 0)) != floor:
			continue
		out.append(wp)
	return out


## Llocs del mapa provincial on la missió té objectius pendents.
static func locations_for(quest_id: StringName, qm = null) -> Array[StringName]:
	var out: Array[StringName] = []
	for wp in pending_for(quest_id, qm):
		var place := ProvincialMapData.location_for_map_id(String(wp.get("map", "")))
		if place != &"" and not place in out:
			out.append(place)
	return out


## Distància (en metres del món) i adreça relativa cap al waypoint.
## `yaw` és `rotation.y` del jugador; l'angle retornat és 0 endavant, positiu
## cap a la dreta; `arrow` és una de les vuit fletxes de `ARROWS`.
static func relative_direction(from_x: float, from_z: float, yaw: float,
		to_x: float, to_z: float) -> Dictionary:
	var dx := to_x - from_x
	var dz := to_z - from_z
	var distance := sqrt(dx * dx + dz * dz)
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var right := Vector2(cos(yaw), -sin(yaw))
	var delta := Vector2(dx, dz)
	var angle := atan2(delta.dot(right), delta.dot(forward))
	var sector := wrapi(int(roundf(angle / (PI * 0.25))), 0, 8)
	return {
		"distance": distance,
		"angle": angle,
		"sector": sector,
		"arrow": ARROWS[sector],
	}


static func format_distance(meters: float) -> String:
	if meters >= 1000.0:
		return "%.1f km" % (meters / 1000.0)
	return "%d m" % roundi(maxf(0.0, meters))


## Coordenades del waypoint dins dels límits del mapa? Cert si el registre és
## coherent (l'usen les proves i evita marcadors fora del plànol).
static func is_inside_map_bounds(waypoint: Dictionary) -> bool:
	var map_id := String(waypoint.get("map", ""))
	if not MapScreen.MAPS.has(map_id):
		return false
	var bounds := MapScreen.bounds_for_map(map_id)
	var x := float(waypoint.get("x", 0.0))
	var z := float(waypoint.get("z", 0.0))
	if x < float(bounds.x0) or x > float(bounds.x1):
		return false
	if z < float(bounds.z0) or z > float(bounds.z1):
		return false
	var floors := MapScreen.floor_names_for_map(map_id)
	var floor := int(waypoint.get("floor", 0))
	return floor >= 0 and floor < floors.size()


static func _default_manager() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("QuestManager")


static func _flag_is_on(flag: String) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var dialogue := tree.root.get_node_or_null("DialogueManager") if tree != null else null
	return dialogue != null and bool(dialogue.call("get_flag", flag, false))
