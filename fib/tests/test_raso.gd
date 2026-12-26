@tool
extends McpTestSuite
## Tests de El Raso (poble exterior), de la porta de sortida de l'hospital i de
## la pantalla de càrrega.

const RASO_SCENE := "res://scenes/raso.tscn"
const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_SCENE_SCRIPT := "res://scripts/raso_scene.gd"
const CLAVEGUERAM_SCENE := "res://scenes/clavegueram.tscn"
const CLAVEGUERAM_WORLD := "res://scripts/clavegueram_world.gd"
const CLAVEGUERAM_SCENE_SCRIPT := "res://scripts/clavegueram_scene.gd"
const GAME_WORLD := "res://scripts/game_world.gd"
const GAME_STATE := "res://scripts/game_state.gd"
const LOADING_SCREEN := "res://scripts/loading_screen.gd"
const DOOR := "res://scripts/door.gd"
const RASO_NPC_SPAWNER := "res://scripts/raso_npc_spawner.gd"


func suite_name() -> String:
	return "raso"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_raso_scene_exists_and_has_world() -> void:
	assert_true(ResourceLoader.exists(RASO_SCENE), "raso.tscn ha d'existir")
	var text := _read_text(RASO_SCENE)
	assert_contains(text, "res://scripts/raso_world.gd", "El món de El Raso ha de generar-se per codi")
	assert_contains(text, "res://scripts/raso_scene.gd", "L'escena ha de tenir el seu script de preparació")
	assert_contains(text, "res://scripts/hud.gd", "El jugador ha de tenir el HUD del joc")
	assert_contains(text, "[node name=\"Player\"", "Hi ha d'haver un jugador a El Raso")
	assert_true(ResourceLoader.exists(RASO_SCENE_SCRIPT), "raso_scene.gd ha d'existir")


func test_raso_has_all_important_exteriors() -> void:
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "HOSPITAL GENERAL", "Falta l'exterior de l'Hospital General")
	assert_contains(text, "Ajuntament", "Falta l'exterior de l'Ajuntament")
	assert_contains(text, "Esglesia", "Falta l'exterior de l'església")
	assert_contains(text, "MOTEL", "Falta el motel")
	assert_contains(text, "Mercat", "Falta el mercat (antiga gasolinera)")
	assert_contains(text, "PLAZA MAYOR", "Falta la plaça")
	assert_contains(text, "Cases", "Hi ha d'haver cases")
	assert_contains(text, "només es generen els **exteriors**", "El món només ha de generar exteriors")
	# Estil: Brutalista/Racionalista amb assets hero de Blender.
	assert_contains(text, "Brutalista/Racionalista", "L'estil ha de ser Brutalista/Racionalista")
	assert_contains(text, "formigó vist", "L'arquitectura ha de ser de formigó vist")
	assert_contains(text, "raso_brutalist", "El món ha de fer servir el kit de Blender d'El Raso")
	assert_contains(text, "RasoAssets", "El món ha de carregar els assets hero amb RasoAssets")
	assert_contains(text, "GASOLINERA_SCRIPT", "La gasolinera ha de viure al seu mòdul")
	assert_contains(text, "raso_gasolinera.gd", "El mòdul de la gasolinera ha d'existir")
	assert_contains(text, "motel_block", "El motel exterior ha de ser una peça hero")


func test_raso_has_generic_townsfolk() -> void:
	var scene := _read_text(RASO_SCENE)
	assert_contains(scene, "res://scripts/raso_npc_spawner.gd",
		"El Raso ha de tenir un spawner d'NPCs genèrics")
	assert_contains(scene, "[node name=\"NPCSpawner\"",
		"Falta el node NPCSpawner a l'escena de El Raso")
	assert_true(ResourceLoader.exists(RASO_NPC_SPAWNER), "raso_npc_spawner.gd ha d'existir")
	var script = load(RASO_NPC_SPAWNER)
	if script == null:
		assert_true(false, "El spawner d'NPCs de El Raso s'ha de poder carregar")
		return
	var constants: Dictionary = script.get_script_constant_map()
	var npcs: Array = constants.get("NPCS", [])
	assert_true(npcs.size() >= 6, "Hi ha d'haver una colla d'NPCs repartits pel poble")

	var used_dialogues := {}
	var patrollers := 0
	for raw in npcs:
		var cfg: Array = raw as Array
		assert_eq(cfg.size(), 8, "Cada NPC ha de declarar nom, model, diàleg, posició, gir, ruta, velocitat i espera")
		if cfg.size() != 8:
			continue
		var npc_name := String(cfg[0])
		var model_id := String(cfg[1])
		assert_true(NPC.MODELS.has(model_id), "Falta el model '%s' a NPC.MODELS" % model_id)
		var model_path := String(NPC.MODELS.get(model_id, ""))
		assert_true(FileAccess.file_exists(model_path), "No existeix el model %s" % model_path)
		assert_true(ResourceLoader.exists(model_path), "El model %s no s'ha pogut importar" % model_path)

		var dialogue_id := String(cfg[2])
		var dialogue_path := "res://dialogues/%s.json" % dialogue_id
		assert_true(FileAccess.file_exists(dialogue_path), "Falta el diàleg de %s" % npc_name)
		var parsed: Variant = JSON.parse_string(_read_text(dialogue_path))
		assert_true(parsed is Dictionary, "El diàleg de %s ha de ser JSON vàlid" % npc_name)
		if parsed is Dictionary:
			var dlg: Dictionary = parsed as Dictionary
			assert_eq(String(dlg.get("npc_id", "")), dialogue_id,
				"El camp npc_id ha de coincidir amb el fitxer de %s" % npc_name)
			var nodes: Variant = dlg.get("nodes", {})
			assert_true(nodes is Dictionary and not (nodes as Dictionary).is_empty(),
				"El diàleg de %s ha de tenir nodes" % npc_name)
			assert_true(String(dlg.get("start_node", "")) != "",
				"El diàleg de %s ha de declarar start_node" % npc_name)
		used_dialogues[dialogue_id] = true

		var pos: Vector3 = cfg[3]
		assert_true(absf(pos.x) <= 78.0 and pos.z >= -90.0 and pos.z <= 100.0,
			"L'NPC %s ha de quedar dins dels límits del poble" % npc_name)
		var route: Array = cfg[5]
		assert_true(route.size() >= 1, "L'NPC %s ha de tenir almenys un punt de ruta" % npc_name)
		if route.size() >= 2 and float(cfg[6]) > 0.0:
			patrollers += 1

	assert_true(patrollers >= 5, "La majoria d'NPCs han de caminar pel poble")
	assert_true(used_dialogues.size() >= 4,
		"Hi ha d'haver diàlegs genèrics per arquetip (no un de sol per a tothom)")


func test_plaza_is_full_of_useless_loot() -> void:
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "_build_plaza_loot", "La plaça ha de tenir brossa per saquejar")
	assert_contains(text, "PLAZA_LOOT_DRESSER.new()", "La brossa ha de viure al mòdul de la plaça")
	assert_contains(text, "Callable(self, \"_build_car\")",
		"Els maleters han de reutilitzar el constructor de cotxes")

	var dresser := _read_text("res://scripts/plaza_loot_dresser.gd")
	assert_true(not dresser.is_empty(), "plaza_loot_dresser.gd ha d'existir")
	for expected in [
		"LootContainer.Kind.PAPERERA", "LootContainer.Kind.CONTENIDOR",
		"LootContainer.Kind.MALETER", "LootContainer.Kind.BOSSABROSSA",
		"ItemPickup.new()", "ItemDB.ciutat_loot_pool()",
		"CAR_SPECS", "BIN_SPECS", "DUMPSTER_SPECS", "BAG_SPECS",
		"LITTER_SPECS", "EMPTY_CHANCE_BIN", "EMPTY_CHANCE_TRUNK",
	]:
		assert_contains(dresser, expected, "Falta '%s' al mòdul de brossa" % expected)
	assert_false(dresser.contains("ItemDB.loot_pool()"),
		"La plaça no pot repartir el loot útil de la pool general")

	var pickup := _read_text("res://scripts/item_pickup.gd")
	assert_contains(pickup, "ItemPickupVisualsScript", "Els pickups han de carregar els models de Blender")
	var visuals := _read_text("res://scripts/item_pickup_visuals.gd")
	for item in ["ampolla_buida", "llauna_rovellada", "paper_vell",
			"drap_brut", "pila_esgotada", "tassa_trencada"]:
		assert_contains(visuals, item, "Falta el model de terra de %s" % item)


func test_raso_has_three_almost_identical_factories() -> void:
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "_build_factories", "El polígon industrial ha de generar-se")
	assert_contains(text, "for i in range(FACTORY_XS.size())",
		"Les tres fàbriques han de sortir del mateix constructor")
	assert_contains(text, "_build_factory(", "Hi ha d'haver un constructor de fàbrica")
	assert_contains(text, "FACTORY_W := 30.0", "Les naus han de compartir amplada")
	assert_contains(text, "FACTORY_D := 20.0", "Les naus han de compartir fondària")
	assert_contains(text, "FACTORY_H := 12.0", "Les naus han de compartir alçada")
	assert_contains(text, "CONSERVAS DEL MAR", "Falta la primera fàbrica")
	assert_contains(text, "HIERROS DEL MAR", "Falta la segona fàbrica")
	assert_contains(text, "TEXTILES RUIZ", "Falta la tercera fàbrica")
	assert_contains(text, "FACTORY_NAMES", "Les naus han de numerar-se")
	assert_contains(text, "PoligonIndustrial", "Falta el polígon industrial")
	assert_contains(text, "FACTORY_Z := 90.0", "Les fàbriques han de ser al sud del poble")
	assert_contains(text, "Esplanada", "Hi ha d'haver una esplanada davant de les naus")


func test_welcome_sign_is_supported() -> void:
	var script = load(RASO_WORLD)
	if script == null:
		assert_true(false, "El món de El Raso s'ha de poder carregar")
		return
	var constants: Dictionary = script.get_script_constant_map()
	var sign_size: Vector3 = constants.get("WELCOME_SIGN_SIZE", Vector3.ZERO)
	var post_x: float = float(constants.get("WELCOME_SIGN_POST_X", 0.0))
	assert_true(sign_size.x > 0.0 and sign_size.y > 0.0,
		"El rètol de benvinguda ha de tenir un tauler")
	assert_true(post_x > 0.0 and post_x < sign_size.x * 0.5,
		"Els pals del rètol han de quedar sota el tauler, no fora (rectangle flotant)")
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "WELCOME_SIGN_POST_HEIGHT",
		"Els pals han de pujar fins al tauler")
	assert_contains(text, "-WELCOME_SIGN_SIZE.z * 0.5 - 0.06",
		"El rètol s'ha de muntar a la cara del tauler que mira al poble")
	assert_contains(text, "0.0, 1.0, false, ruins)",
		"El rètol no pot portar la col·lisió AABB completa del GLB")
	assert_contains(text, "_add_welcome_sign_collision(ruins)",
		"El rètol ha de tenir col·lisió explícita per suports i tram superior")


func test_welcome_sign_keeps_central_passage_clear() -> void:
	var script = load(RASO_WORLD)
	if script == null:
		assert_true(false, "El món de El Raso s'ha de poder carregar")
		return
	var world = script.new()
	var parent := Node3D.new()
	world._add_welcome_sign_collision(parent)
	var boxes: Array[AABB] = []
	for child in parent.get_children():
		if not (child is StaticBody3D):
			continue
		var body := child as StaticBody3D
		for sub in body.get_children():
			if sub is CollisionShape3D and (sub as CollisionShape3D).shape is BoxShape3D:
				var cs := sub as CollisionShape3D
				var size: Vector3 = (cs.shape as BoxShape3D).size
				var center := body.position + cs.position
				boxes.append(AABB(center - size * 0.5, size))
	assert_eq(boxes.size(), 5, "El rètol ha de tenir 5 col·lisions: 2 pals, tram superior i 2 blocs")
	var base: Vector3 = world._g(Vector3(0.0, 0.0, 70.0))
	var passage := AABB(base + Vector3(-1.5, 0.2, -2.0), Vector3(3.0, 1.6, 4.0))
	var left_post := false
	var right_post := false
	var upper_beam := false
	for box in boxes:
		assert_false(box.intersects(passage),
			"Cap col·lisió del rètol no ha de tapar el pas central")
		var center := box.get_center()
		if center.y > base.y + 1.0 and box.position.x < base.x - 3.5 \
				and box.end.x > base.x - 4.4:
			left_post = true
		if center.y > base.y + 1.0 and box.position.x < base.x + 4.4 \
				and box.end.x > base.x + 3.5:
			right_post = true
		if box.position.y >= base.y + 2.8 and box.end.y > base.y + 4.5 \
				and box.position.x < base.x and box.end.x > base.x:
			upper_beam = true
	assert_true(left_post, "Ha de quedar col·lisió al suport esquerre")
	assert_true(right_post, "Ha de quedar col·lisió al suport dret")
	assert_true(upper_beam, "Ha de quedar col·lisió al tram superior del rètol")
	world.free()
	parent.free()


func test_manhole_leads_to_sewer_interior() -> void:
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "TapaClavegueram", "Falta la tapa de clavegueram")
	assert_contains(text, "manhole_door.gd", "La tapa ha de ser una porta especial")
	assert_contains(text, "res://scenes/clavegueram.tscn",
		"La tapa ha de carregar l'interior del clavegueram")
	assert_contains(text, "Baixar al clavegueram [E]", "Falta el prompt de la tapa")
	assert_contains(text, "clavegueram_entry_from_raso", "En baixar s'ha de col·locar a l'entrada")
	assert_true(ResourceLoader.exists(CLAVEGUERAM_SCENE),
		"clavegueram.tscn ha d'existir")
	assert_true(ResourceLoader.exists(CLAVEGUERAM_WORLD),
		"clavegueram_world.gd ha d'existir")
	assert_true(ResourceLoader.exists(CLAVEGUERAM_SCENE_SCRIPT),
		"clavegueram_scene.gd ha d'existir")

	var scene_text := _read_text(CLAVEGUERAM_SCENE)
	assert_contains(scene_text, "res://scripts/clavegueram_world.gd",
		"El clavegueram ha de generar-se per codi")
	assert_contains(scene_text, "res://scripts/clavegueram_scene.gd",
		"El clavegueram ha de tenir script d'escena")
	assert_contains(scene_text, "res://scenes/post_process.tscn",
		"El clavegueram ha de complir l'estàndard visual")
	assert_contains(scene_text, "[node name=\"Player\"",
		"Hi ha d'haver un jugador al clavegueram")

	var world := _read_text(CLAVEGUERAM_WORLD)
	assert_contains(world, "GaleriaBombes", "Falta la galeria de bombes")
	assert_contains(world, "res://scenes/raso.tscn",
		"El clavegueram ha de tenir una porta de tornada a El Raso")
	assert_contains(world, "raso_entry_from_clavegueram",
		"En tornar ha de col·locar el jugador a la tapa")

	var scene_script := _read_text(CLAVEGUERAM_SCENE_SCRIPT)
	assert_contains(scene_script, "clavegueram_entry_from_raso",
		"L'escena ha de preparar l'entrada des del carrer")

	var raso_scene := _read_text(RASO_SCENE_SCRIPT)
	assert_contains(raso_scene, "raso_entry_from_clavegueram",
		"El Raso ha de col·locar el jugador en tornar del clavegueram")
	assert_contains(raso_scene, "SEWER_EXIT_POSITION", "Falta la posició de sortida de la tapa")

	var game_state := _read_text(GAME_STATE)
	assert_contains(game_state, "clavegueram_entry_from_raso",
		"GameState ha de tenir el flag d'entrada al clavegueram")
	assert_contains(game_state, "raso_entry_from_clavegueram",
		"GameState ha de tenir el flag de tornada a El Raso")


func test_hospital_exit_door_leads_to_raso() -> void:
	var text := _read_text(GAME_WORLD)
	assert_contains(text, "res://scenes/raso.tscn", "La porta de sortida ha de carregar El Raso")
	assert_contains(text, "Sortir a El Raso [E]", "La porta ha de mostrar el prompt de sortida")
	assert_contains(text, "EXIT_GAP", "La façana sud ha de tenir una obertura per a la porta")
	assert_contains(text, "SALIDA", "El rètol SALIDA ha de continuar damunt de la porta")
	# La porta de tornada de El Raso carrega l'interior de l'hospital.
	var raso := _read_text(RASO_WORLD)
	assert_contains(raso, "res://scenes/game.tscn", "La porta de l'hospital ha de carregar l'interior")
	assert_contains(raso, "hospital_entry_from_raso", "En tornar ha de col·locar el jugador a l'entrada")


func test_raso_map_matches_scene() -> void:
	assert_eq(MapScreen.map_id_for_scene("res://scenes/raso.tscn"), "raso")
	var rooms := MapScreen.rooms_in_map("raso")
	assert_false(rooms.is_empty(), "El Raso ha de tenir sales al mapa")
	var names: Array = []
	for r in rooms:
		names.append(String(r.name))
	for expected in ["Hospital General", "Aparcament de l'Hospital", "Plaça Major",
			"Església", "Ajuntament", "Motel", "Mercat (antiga gasolinera)",
			"Carrer Major", "Barri de cases (oest)", "Esplanada industrial",
			"Fàbrica Conserves del Mar", "Fàbrica Hierros del Mar",
			"Fàbrica Textiles Ruiz"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa de El Raso" % expected)


func test_raso_perimeter_softens_world_edge() -> void:
	var world := _read_text(RASO_WORLD)
	assert_contains(world, "raso_perimeter.gd",
		"El Raso ha de tenir un mòdul de perímetre per suavitzar el límit de l'escena")
	assert_contains(world, "PERIMETER_SCRIPT.new(self).build()",
		"El perímetre s'ha de construir en muntar el món")

	var perimeter := _read_text("res://scripts/raso_perimeter.gd")
	assert_true(not perimeter.is_empty(), "raso_perimeter.gd ha d'existir")
	for expected in [
		"FaldoDeTerra",  # terra que continua cap a l'horitzó
		"BoiraPerimetre",  # pantalles de boira del perímetre
		"GradientTexture2D",  # degradat vertical de la boira
		"RASO_FOREST",  # bosc perimetral dens
		"raso_forest.gd",  # mòdul del bosc i la carretera
		"GATE_Z",  # perllongació del camí del Naufragi
	]:
		assert_contains(perimeter, expected, "Falta '%s' al mòdul de perímetre" % expected)
	assert_false(perimeter.contains("Forest Model Pack"),
		"El bosc perimetral ja no ha de fer servir els arbres low-poly del pack antic")
	assert_false(perimeter.contains("TREE_ASSET"),
		"El perímetre ha d'usar el bosc realista de raso_forest.gd")


func test_raso_terrain_has_relief() -> void:
	var terrain_path := "res://scripts/raso_terrain.gd"
	assert_true(ResourceLoader.exists(terrain_path), "raso_terrain.gd ha d'existir")

	var world := _read_text(RASO_WORLD)
	assert_contains(world, "raso_terrain.gd", "El món ha de generar el terreny amb desnivells")
	assert_contains(world, "_road_follow", "Les carreteres han de seguir el relleu")
	assert_contains(world, "_sloped_box", "Les carreteres han de ser rampes inclinades, no esglaons")
	assert_contains(world, "hospital.position.y = TERRAIN_SCRIPT.height",
		"L'hospital s'ha d'encaixar al terreny")
	var scene_script := _read_text(RASO_SCENE_SCRIPT)
	assert_contains(scene_script, "_snap_player_to_terrain",
		"El jugador s'ha d'encaixar al terreny")

	var terrain := _read_text(terrain_path)
	for expected in ["FEATURE_PLATFORMS", "ConcavePolygonShape3D", "generate_normals",
			"_platform_height", "_rect_distance"]:
		assert_contains(terrain, expected, "Falta '%s' al mòdul de terreny" % expected)

	# El relleu ha de ser determinista: pla al centre, turó suau a l'hospital i
	# al motel, i els edificis veïns a pla (res de quedar enterrats al pendent).
	var script = load(terrain_path)
	if script == null:
		assert_true(false, "raso_terrain.gd s'ha de poder carregar")
		return
	assert_true(absf(script.height(0.0, 0.0)) < 0.001, "El centre del poble ha de quedar pla")
	assert_true(script.height(-6.0, -84.0) > 0.5, "L'hospital ha de ser en un turó suau")
	assert_true(script.height(-6.0, -64.0) > 0.5,
		"El pàrquing de l'hospital ha de reposar pla sobre la seva plataforma")
	# El motel i la piscina han de reposar directament al terra pla: abans eren
	# damunt d'una plataforma de 0,5 m que els feia semblar flotants.
	assert_true(absf(script.height(46.0, 3.0)) < 0.001,
		"El motel ha de reposar a pla, no sobre una plataforma flotant")
	assert_true(absf(script.height(45.0, 20.0)) < 0.001,
		"La piscina ha de reposar a pla, no sobre una plataforma flotant")
	assert_true(absf(script.height(0.0, -6.0)) < 0.001,
		"El pendent de l'hospital no ha d'arribar a la plaça")
	# L'església i l'Ajuntament han de quedar a pla (abans quedaven enterrats
	# al turó de l'hospital).
	assert_true(absf(script.height(-28.0, -42.0)) < 0.001,
		"L'església ha de reposar en terreny pla")
	assert_true(absf(script.height(19.0, -42.0)) < 0.001,
		"L'Ajuntament ha de reposar en terreny pla")


func test_hospital_is_set_back_with_parking_and_low_wall() -> void:
	var world := _read_text(RASO_WORLD)
	assert_contains(world, "const HOSPITAL_CZ := -84.0",
		"L'hospital s'ha d'endarrerir per deixar lloc al pàrquing")
	assert_contains(world, "AparcamentHospital", "Falta el pàrquing de l'hospital")
	assert_contains(world, "MurAparcament", "Falta el mur que separa el pàrquing del poble")
	assert_contains(world, "_build_hospital_parking", "El pàrquing ha de tenir un constructor propi")
	assert_contains(world, "const ROAD_Z0 := -56.0",
		"La carretera ha d'acabar al pàrquing, no a la façana de l'hospital")
	assert_contains(world, "PARKING_GATE_HALF",
		"El mur del pàrquing ha de deixar una obertura per al carrer")
	# El mur oest també té una obertura per on entra la carretera del bosc fins
	# a la rotonda del porxo de l'Hospital General.
	assert_contains(world, "PARKING_WEST_GATE_Z0",
		"El mur oest del pàrquing ha de deixar pas a la carretera del bosc")
	assert_contains(world, "_parking_side_wall(wall, west_x, front_z, PARKING_WEST_GATE_Z0)",
		"El tram nord del mur oest ha d'aturar-se a l'obertura de la carretera")
	assert_contains(world, "_parking_side_wall(wall, west_x, PARKING_WEST_GATE_Z1, south_z)",
		"El tram sud del mur oest ha de començar després de l'obertura de la carretera")
	var raso_consts: Dictionary = load(RASO_WORLD).get_script_constant_map()
	var gate_z0 := float(raso_consts.get("PARKING_WEST_GATE_Z0", 0.0))
	var gate_z1 := float(raso_consts.get("PARKING_WEST_GATE_Z1", 0.0))
	assert_true(gate_z0 < -66.5 and gate_z1 > -58.5 and gate_z1 - gate_z0 >= 8.0,
		"L'obertura oest ha de cobrir tota l'amplada de la carretera (%.1f..%.1f)" % [
			gate_z0, gate_z1])
	# La carretera i les voreres s'aturen a les vores de la plaça perquè el seu
	# paviment propi no quedi superposat. El tram del nord és el passeig
	# peatonal (`raso_promenade.gd`), sense cap asfalt.
	assert_contains(world, "PROMENADE_SCRIPT.new(self).build(roads)",
		"El tram del pàrquing a la plaça ha de ser el passeig peatonal")
	assert_false(world.contains("_road_follow(roads, Vector3(0, 0, ROAD_Z0), Vector3(0, 0, PLAZA_Z0)"),
		"El tram del pàrquing a la plaça ja no pot ser una carretera d'asfalt")
	assert_contains(world, "Vector3(0, 0, MAIN_STREET_ROAD_START_Z), Vector3(0, 0, ROAD_Z1)",
		"El Carrer Major sud ha de començar a la T de l'enllaç oest")
	var terrain = load("res://scripts/raso_terrain.gd")
	if terrain == null:
		assert_true(false, "raso_terrain.gd s'ha de poder carregar")
		return
	assert_true(absf(terrain.height(-6.0, -72.0) - 0.8) < 0.001,
		"El pàrquing ha de quedar a la mateixa alçada plana que l'hospital")
	assert_true(absf(terrain.height(-6.0, -56.0) - 0.8) < 0.001,
		"El final de la carretera ha de quedar enrasat amb el pàrquing")


func test_motel_stairs_clear_the_balcony() -> void:
	var world := _read_text(RASO_WORLD)
	assert_contains(world, "fora del voladís del balcó",
		"L'escala del motel ha d'estar fora del balcó")
	var script = load(RASO_WORLD)
	if script == null:
		assert_true(false, "El món de El Raso s'ha de poder carregar")
		return
	var constants: Dictionary = script.get_script_constant_map()
	var cz: float = float(constants.get("MOTEL_CZ", 0.0))
	var d: float = float(constants.get("MOTEL_D", 0.0))
	var steps: int = int(constants.get("MOTEL_STAIR_STEPS", 0))
	var depth: float = float(constants.get("MOTEL_STAIR_DEPTH", 0.0))
	var offset: float = float(constants.get("MOTEL_STAIR_SOUTH_OFFSET", 0.0))
	assert_true(steps > 0 and depth > 0.0, "L'escala del motel ha de tenir graons")
	# El balcó arriba a centre + (d + 1) / 2. El graó més alt ha de començar
	# més al sud que aquesta vora perquè el jugador no quedi tapat.
	var balcony_south := cz + (d + 1.0) * 0.5
	var top_step_north := cz + d * 0.5 + offset - float(steps - 1) * depth - depth * 0.5
	assert_true(top_step_north >= balcony_south,
		"El graó més alt ha de quedar fora del balcó, no a sota")


func test_clavegueram_map_matches_scene() -> void:
	assert_eq(MapScreen.map_id_for_scene("res://scenes/clavegueram.tscn"), "clavegueram")
	var rooms := MapScreen.rooms_in_map("clavegueram")
	assert_false(rooms.is_empty(), "El clavegueram ha de tenir zones al mapa")
	var names: Array = []
	for r in rooms:
		names.append(String(r.name))
	for expected in ["Boca del clavegueram", "Galeria principal nord",
			"Galeria principal sud", "Galeria de bombes (est)",
			"Túnel de ventilació", "Galeria oest (enderroc)"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa del clavegueram" % expected)


func test_loading_screen_has_backgrounds_and_tips() -> void:
	var text := _read_text(LOADING_SCREEN)
	assert_contains(text, "MECHANIC_TIPS", "La pantalla de càrrega ha de tenir consells de mecàniques")
	assert_contains(text, "Backgrounds/Captures", "Ha de poder usar les captures reals del joc")
	assert_false(text.contains("CyberCity Backgrounds"), "No ha de tornar als fons externs CyberCity")
	assert_false(text.contains("Doomsday Backgrounds"), "No ha de tornar als fons externs Doomsday")
	assert_contains(text, "change_scene_to", "Ha de poder canviar d'escena amb càrrega")
	assert_contains(text, "PORTES", "Hi ha d'haver un consell de portes")
	assert_contains(text, "MAPA", "Hi ha d'haver un consell del mapa")
	assert_contains(text, "CLAVEGUERAM", "Hi ha d'haver un consell del clavegueram")
	var script = load(LOADING_SCREEN)
	assert_true(script != null, "El script de càrrega s'ha de poder carregar")
	if script != null:
		var constants: Dictionary = script.get_script_constant_map()
		var tips: Array = constants.get("MECHANIC_TIPS", [])
		assert_true(tips.size() >= 5, "Hi ha d'haver diversos consells")


func test_loading_screen_fades_from_black() -> void:
	var text := _read_text(LOADING_SCREEN)
	assert_contains(text, "FADE_IN_TIME", "La cortina ha d'entrar amb una fosa des de negre")
	assert_contains(text, "FADE_OUT_TIME", "La cortina ha de sortir amb una fosa")
	assert_contains(text, "_fade_in_from_black", "La fosa s'ha d'iniciar en obrir la cortina")
	assert_contains(text, "\"Fosa\"", "Hi ha d'haver una capa negra que tapi el món")


func test_door_supports_scene_transitions() -> void:
	var text := _read_text(DOOR)
	assert_contains(text, "scene_path", "La porta ha de suportar canvis d'escena")
	assert_contains(text, "placeholder_message", "La porta ha de suportar interiors pendents")
	assert_contains(text, "LoadingScreen.change_scene_to", "La porta ha d'usar la pantalla de càrrega")
	assert_contains(text, "arrival_flag", "La porta ha de poder activar un flag d'arribada")
	var door = preload(DOOR).new()
	track(door)
	assert_eq(door.scene_path, "", "Per defecte no canvia d'escena")
	assert_eq(door.placeholder_message, "", "Per defecte no és un placeholder")
