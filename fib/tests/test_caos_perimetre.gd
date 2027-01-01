extends McpTestSuite
## El límit de cada districte de Ciudad Caos s'ha de veure: sense la caixa invisible no se'n pot sortir, i
## els passadissos cap al districte del costat són oberts (`caos_tapies.gd`, `caos_pas.gd`).

const UNIONS := preload("res://scripts/caos_unions.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
const DISTRICTES := ["caos_arrabal", "caos_casco", "caos_ensanche", "caos_estacion"]
const CELL := 0.25
## Les façanes del voltant són uns metres més enllà del límit del plànol.
const MARGE := 5.0
## Mitja amplada del tros de passadís que surt del límit.
const PAS_HALF := 5.2


func suite_name() -> String:
	return "caos_perimetre"


## Els dos costats d'un pas han d'encaixar: se surt per on s'entra, i amb pantalla de càrrega també s'hi arriba.
func test_cada_pas_te_la_seva_tornada() -> void:
	for id: String in UNIONS.PASSOS:
		for pas: Dictionary in UNIONS.PASSOS[id]:
			var back := UNIONS.tornada(id, pas)
			assert_false(back.is_empty(), "%s → %s no té tornada" % [id, pas["a"]])
			assert_true(Registry.by_id(pas["a"]).arrivals.has(pas["arrival"]), "Falta l'arribada %s" % pas["arrival"])


func test_no_es_pot_sortir_del_districte() -> void:
	for id: String in DISTRICTES:
		var script: GDScript = load("res://scripts/%s_world.gd" % id)
		var k := script.get_script_constant_map()
		var world: Node3D = script.new()
		Engine.get_main_loop().root.add_child(world)
		var hidden := world.get_node("Limits")
		world.remove_child(hidden)
		hidden.free()
		var inner := Rect2(-k["BOUND_HALF_X"] - MARGE, k["BOUND_Z0"] - MARGE, (k["BOUND_HALF_X"] + MARGE) * 2.0, k["BOUND_Z1"] - k["BOUND_Z0"] + MARGE * 2.0)
		var abast := _abast(world, id, inner.grow(20.0))
		assert_true(abast.size() > 100, "%s té terra per trepitjar" % id)
		var fora: Array[String] = []
		for poly: PackedVector2Array in abast:
			var c := Vector2.ZERO
			for p in poly:
				c += p / poly.size()
			if not inner.has_point(c) and not _al_pas(id, c) and not _a_la_carretera(id, c):
				fora.append(str(c.round()))
		assert_true(fora.is_empty(), "%s: es pot sortir per %s" % [id, str(fora.slice(0, 4))])
		for pas: Dictionary in UNIONS.PASSOS[id]:
			var at := Vector2(pas["at"].x, pas["at"].z)
			assert_true(abast.any(func(poly: PackedVector2Array) -> bool: return Geometry2D.is_point_in_polygon(at, poly)),
				"%s: s'arriba al mig del pas cap a %s" % [id, pas["a"]])
		world.free()


func _al_pas(id: String, p: Vector2) -> bool:
	return (UNIONS.PASSOS[id] as Array).any(func(pas: Dictionary) -> bool:
		var along := Vector2(pas["cap"].x, pas["cap"].z)
		return absf((p - Vector2(pas["at"].x, pas["at"].z)).dot(along.orthogonal())) < PAS_HALF)


## Passat el pòrtic de l'entrada ja s'ha trepitjat la sortida, que ocupa tot l'ample entre les dues ales.
func _a_la_carretera(id: String, p: Vector2) -> bool:
	return id == "caos_arrabal" and p.y > (load("res://scripts/caos_arrabal_gate.gd") as GDScript).get_script_constant_map()["TRIGGER_Z"]


func _abast(world: Node3D, id: String, area: Rect2) -> Array:
	var nav := NavigationMesh.new()
	nav.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nav.cell_size = CELL
	nav.cell_height = 0.1
	nav.agent_radius = 0.5
	nav.agent_height = 1.8
	nav.agent_max_climb = 0.6
	nav.filter_baking_aabb = AABB(Vector3(area.position.x, -8.0, area.position.y), Vector3(area.size.x, 30.0, area.size.y))
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nav, source, world)
	NavigationServer3D.bake_from_source_geometry_data(nav, source)
	var seeds: Array[Vector3] = []
	for arrival: Dictionary in Registry.by_id(id).arrivals.values():
		seeds.append(arrival["position"])
	return MaquetaCheck.new()._reachable(nav, seeds)


func test_la_sortida_de_la_carretera_ocupa_tot_el_portic() -> void:
	var gate := (load("res://scripts/caos_arrabal_gate.gd") as GDScript).get_script_constant_map()
	var wing: float = (load("res://scripts/caos_tapies.gd") as GDScript).get_script_constant_map()["FILES"]["caos_arrabal"][1][0].x
	assert_true(wing - float(gate["TRIGGER_SIZE"].x) * 0.5 < 0.35, "no hi ha lloc per passar pel costat de la sortida")
