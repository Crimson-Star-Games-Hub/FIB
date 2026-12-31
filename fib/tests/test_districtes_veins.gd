@tool
extends McpTestSuite
## Unions entre districtes d'una mateixa ciutat: la porta d'un costat és la de l'altre, i el veí es munta
## des de la seva pròpia taula sense col·lisions ni llums.

const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
const AREA := preload("res://scripts/ciutats/districte_area.gd")
## Parelles que s'han de poder travessar sense tall.
const PAIRS := [
	["puerto_hundido", "puerto_hundido_cauce"], ["puerto_hundido", "puerto_hundido_dique"],
	["m_zero", "m_zero_monumental"], ["barcelona", "barcelona_port"], ["barcelona", "barcelona_vella"],
	["barcelona", "barcelona_montjuic"], ["zaragoza", "zaragoza_aljaferia"],
	["granada", "granada_vega"], ["granada", "granada_sacromonte"],
]
const GATES := ["CDE_PortaControl", "HOR_ArcoCuernos", "BCN_MurCarrer", "SCO_Garita"]


func suite_name() -> String:
	return "districtes_veins"


func _link(a: String, b: String) -> Dictionary:
	for link in UNIO.links(a):
		if link["id"] == b:
			return link
	return {}


func test_every_pair_is_joined_both_ways() -> void:
	for pair: Array in PAIRS:
		var go := _link(pair[0], pair[1])
		var back := _link(pair[1], pair[0])
		assert_false(go.is_empty(), "%s no s'uneix amb %s" % pair)
		assert_false(back.is_empty(), "%s no s'uneix amb %s" % [pair[1], pair[0]])
		if go.is_empty() or back.is_empty():
			continue
		var round_trip: Transform3D = (go["transform"] as Transform3D) * (back["transform"] as Transform3D)
		assert_true(round_trip.is_equal_approx(Transform3D.IDENTITY), "Anar i tornar de %s ha de deixar al mateix lloc" % pair[1])


func test_neighbour_lies_beyond_the_gate() -> void:
	for pair: Array in PAIRS:
		var link := _link(pair[0], pair[1])
		var lim: Array = UNIO.table(pair[1])["LIMITS"]
		var middle: Vector3 = (link["transform"] as Transform3D) * Vector3(0, 0, (lim[1] + lim[2]) * 0.5)
		assert_gt((middle - link["at"]).dot(link["out"]), 20.0, "%s ha de quedar enllà de la porta" % pair[1])


func test_gates_are_the_same_piece_on_both_sides() -> void:
	for pair: Array in PAIRS:
		var link := _link(pair[0], pair[1])
		var here := _gates(pair[0], link["at"], Transform3D.IDENTITY)
		var there := _gates(pair[1], link["at"], link["transform"])
		assert_eq(here, there, "%s i %s han de compartir la porta" % pair)


## Peces de porta a menys de 7 m del pas, amb lloc i gir arrodonits, vistes des del primer districte.
func _gates(id: String, at: Vector3, to_here: Transform3D) -> Array:
	var found := []
	for row: Array in UNIO.table(id)["PECES"]:
		var p := to_here * Vector3(row[1], row[2], row[3])
		if row[0] in GATES and Vector2(p.x - at.x, p.z - at.z).length() < 7.0:
			var front := to_here.basis * Vector3(0, 0, 1).rotated(Vector3.UP, deg_to_rad(row[4]))
			found.append("%s %.0f %.0f %.0f %.0f" % [row[0], p.x * 2.0 + 0.01, p.z * 2.0 + 0.01, front.x + 0.01, front.z + 0.01])
	found.sort()
	return found


func test_interiors_are_not_neighbours() -> void:
	for link in UNIO.links("puerto_hundido"):
		assert_false(link["id"] == "puerto_hundido_llotja", "La Llotja és un interior")


func test_rect_subtraction_keeps_the_area() -> void:
	var left := AREA.resta(Rect2(0, 0, 10, 10), Rect2(2, 3, 4, 5))
	var area := 0.0
	for r in left:
		area += r.get_area()
	assert_true(is_equal_approx(area, 80.0))


## El districte veí es munta sense crear cap jugador ni cap HUD: la resta ha de ser igual que l'escena.
func test_the_shell_matches_the_scene() -> void:
	var transit: Node = (load("res://scripts/ciutats/districte_transit.gd") as GDScript).new()
	for id: String in ["zaragoza", "barcelona_port", "m_zero"]:
		var packed := load(SceneTransitions.scene_path(id)) as PackedScene
		var whole := packed.instantiate()
		var shell: Node = transit.call("_shell", packed)
		for node in whole.get_children():
			if node.name in ["Player", "HUD"]:
				assert_false(shell.has_node(NodePath(node.name)), "%s: hi sobra %s" % [id, node.name])
				continue
			var twin := shell.get_node_or_null(NodePath(node.name))
			assert_true(twin != null, "%s: hi falta %s" % [id, node.name])
			if twin != null:
				assert_eq(twin.get_script(), node.get_script(), "%s/%s: un altre script" % [id, node.name])
		assert_eq(shell.get_script(), whole.get_script(), "%s: un altre script d'arrel" % id)
		assert_eq(shell.get_node("World").get("dades"), whole.get_node("World").get("dades"), "%s: una altra taula" % id)
		assert_eq(shell.get_node("SkyWeather").get("weather_zone"), whole.get_node("SkyWeather").get("weather_zone"), "%s: un altre temps" % id)
		whole.free()
		shell.free()
	transit.free()


## Allunyar-se d'una porta i tornar-hi de seguida muntava el districte dos cops, i es podia creuar cap al
## segon encara a mig fer.
func test_coming_back_does_not_build_twice() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var transit: Node = (load("res://scripts/ciutats/districte_transit.gd") as GDScript).new()
	tree.root.add_child(transit)
	transit.set("_id", "zaragoza")
	transit.set("_working", true)
	transit.call("_munta", "zaragoza")
	transit.set("_done", true)
	transit.set("_working", false)
	FeinaAPart._bat()
	assert_false(transit.get("_working"), "El primer muntatge ja és a punt: no se n'ha de començar un altre")
	transit.set("_id", "")
	transit.free()


## Entrant primer al metro, la ciutat del costat sortia buida: l'escena base s'havia llegit a mig compilar.
func test_the_base_scene_keeps_its_world_script() -> void:
	assert_false("preload(\"res://scenes/" in FileAccess.get_file_as_string("res://scripts/ciutats/districte_transit.gd"), "Cap escena amb `preload` aquí: es carregaria en cercle")
	var base := (load("res://scenes/maquetes/maqueta_lloc.tscn") as PackedScene).instantiate()
	assert_true(base.get_node("World").get_script() != null, "El món ha de portar el seu script")
	base.free()


## Si el món que es deixa s'allibera de seguida, el que es munta després no es pot donar per acabat.
func test_a_freed_world_is_not_taken_for_ready() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var transit: Node = (load("res://scripts/ciutats/districte_transit.gd") as GDScript).new()
	tree.root.add_child(transit)
	var world := Node3D.new()
	world.name = "World"
	var leaving: Array[Node] = [world]
	transit.call("_guarda", leaving, "zaragoza", SceneTransitions.scene_path("zaragoza"))
	transit.set("_world", null)
	world.free()
	for i in 4:
		FeinaAPart._bat()
	assert_false(transit.get("_done"), "No hi ha cap món a punt")
	transit.set("_id", "")
	transit.free()
