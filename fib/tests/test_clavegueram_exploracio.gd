@tool
extends McpTestSuite
## Proves del nou recorregut d'exploració i combat del clavegueram i del
## búnker: sales laterals amb botí bàsic, poques bales de pistola, cadàvers a
## mig menjar amb la nota del Contracte GA 01502, gossos intercalats i gossos
## rabiosos al búnker.

const SPAWNER := "res://scripts/mutant_dog_spawner.gd"
const ITEM_DB := "res://scripts/item_db.gd"
const ITEM_PICKUP := "res://scripts/item_pickup.gd"
const SEWER_WORLD := "res://scripts/clavegueram_world.gd"
const SEWER_SHELL := "res://scripts/clavegueram_shell.gd"
const SEWER_CHAMBERS := "res://scripts/clavegueram_chambers.gd"
const SEWER_ENCOUNTERS := "res://scripts/clavegueram_encounters.gd"
const BUNKER_WORLD := "res://scripts/bunker_world.gd"
const BUNKER_PROPS := "res://scripts/bunker_props.gd"
const TO_DO := "res://documentation/FIB/TO DO.md"

const CONTRACT_TEXT := "Contracte GA 01502. Destrueix la màquina del Búnker subterrani al Raso. Recompensa: 500 vaines."


func suite_name() -> String:
	return "clavegueram_exploracio"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_note_item_exists_with_exact_contract_text_and_is_readable() -> void:
	var note := ItemDB.by_id(&"nota_contracte")
	assert_true(note != null, "Ha d'existir l'objecte nota_contracte")
	if note == null:
		return
	assert_eq(note.description, CONTRACT_TEXT, "El text del contracte ha de ser exacte")
	assert_true(note.display_name.contains("GA 01502"), "El nom ha d'identificar el contracte")
	var db := _read_text(ITEM_DB)
	assert_contains(db, "nota_contracte", "Cal registrar nota_contracte a ItemDB")
	assert_contains(db, "basic_loot_pool", "Cal una pool de botí bàsic per a l'exploració")
	var pool := ItemDB.basic_loot_pool()
	assert_true(not pool.is_empty(), "La pool de botí bàsic no pot ser buida")
	for id in pool:
		assert_false(String(id) == "municio_plom" or String(id) == "municio_escopeta",
			"El botí bàsic no ha de contenir municions: %s" % String(id))
	var pickup := _read_text(ITEM_PICKUP)
	assert_contains(pickup, "ItemPickupVisualsScript", "ItemPickup ha de carregar els models de Blender")
	assert_contains(pickup, "show_subtitle", "En agafar la nota n'ha de mostrar el text")
	var visuals := _read_text("res://scripts/item_pickup_visuals.gd")
	assert_contains(visuals, "nota_contracte", "ItemPickup ha de saber dibuixar la nota")
	assert_contains(visuals, "contract_note", "Cal un model propi de paper per a la nota")
	var assets := _read_text("res://scripts/item_pickup_assets.gd")
	assert_contains(assets, "PK_ContractNote", "La nota ha de ser un GLB de Blender")


func test_sewer_adds_exploration_rooms_with_basic_loot_and_pistol_ammo() -> void:
	var world := _read_text(SEWER_WORLD)
	assert_contains(world, "ClavegueramChambersScript", "El món ha de construir les sales laterals")
	assert_contains(world, "ClavegueramEncountersScript", "El món ha de vestir les sales i la zona de combat")
	assert_contains(world, "_chambers.build()", "Cal construir les sales d'exploració")
	assert_contains(world, "_encounters.build()", "Cal vestir les sales d'exploració")
	var chambers := _read_text(SEWER_CHAMBERS)
	for room_name in ["SalaManteniment", "MagatzemNeteja", "SalaDecantacio"]:
		assert_contains(chambers, room_name, "Falta la sala d'exploració %s" % room_name)
	var shell := _read_text(SEWER_SHELL)
	assert_contains(shell, "EAST_DOOR_Z0", "Cal l'obertura de la sala de manteniment a la paret est")
	assert_contains(shell, "WEST_DOOR_Z0", "Cal l'obertura del magatzem de neteja a la paret oest")
	assert_contains(shell, "NORTH_DOOR_X0", "Cal l'obertura de la sala de decantació al fons nord")
	var encounters := _read_text(SEWER_ENCOUNTERS)
	assert_contains(encounters, "ItemDB.basic_loot_pool()", "Les sales han de donar botí bàsic")
	assert_contains(encounters, "municio_plom", "Hi ha d'haver poques bales de pistola")
	assert_contains(encounters, "AMMO_MANTENIMENT", "Les bales de pistola han de ser poques i comptades")
	var loot_calls := encounters.count("_make_loot(")
	assert_true(loot_calls >= 7, "Calen contenidors repartits per les sales (trobats %d)" % loot_calls)
	assert_contains(encounters, "\"MANTENIMIENTO\"", "El rètol físic de la sala ha de ser en castellà")
	assert_contains(encounters, "\"LIMPIEZA\"", "El rètol físic del magatzem ha de ser en castellà")
	assert_contains(encounters, "\"DECANTACIÓN\"", "El rètol físic de la sala nord ha de ser en castellà")


func test_sewer_has_half_eaten_corpses_and_contract_note_before_bunker() -> void:
	var encounters := _read_text(SEWER_ENCOUNTERS)
	assert_contains(encounters, "_build_pump_combat_zone", "Cal una zona de combat al camí del búnker")
	assert_contains(encounters, "ZonaCadavers", "Els cadàvers a mig menjar han de ser-hi")
	assert_true(encounters.count("_build_corpse(root") >= 2, "Hi ha d'haver un parell de cadàvers")
	assert_contains(encounters, "missing_leg", "Els cadàvers han de semblar menjats")
	assert_contains(encounters, "NotaContracteGA01502", "Cal una nota recollible als cadàvers")
	assert_contains(encounters, "&\"nota_contracte\"", "La nota ha de ser l'objecte del contracte")
	# La nota ha de ser abans de la plataforma de les bombes i de la porta del búnker.
	assert_true(encounters.contains("Vector3(2.12, BRANCH_WALK_H + 0.008, 11.55)"),
		"La nota ha de reposar a la vorera, a la mà del cadàver")
	# Els cadàvers reutilitzen els personatges modulars reals del joc (no caixes).
	assert_contains(encounters, "ClavegueramCorpsesScript", "Els cadàvers han de delegar en el mòdul de cadàvers")
	var corpses := _read_text("res://scripts/clavegueram_corpses.gd")
	assert_contains(corpses, "ModularCharacter", "Els cadàvers han de fer servir els personatges modulars del joc")
	assert_contains(corpses, "camiseta_estripada", "El cadàver masculí ha de dur roba estripada")
	assert_contains(corpses, "camisa_estripada", "El cadàver femení ha de dur roba estripada")
	assert_contains(corpses, "texans_estripats", "Els pantalons han de ser estripats")
	assert_contains(corpses, "animation_player()", "Cal aturar l'animació Idle perquè el cos quedi quiet")
	assert_contains(corpses, "freeze_as_dead()", "Cal congelar la cara i el processament perquè no parpellegin")
	assert_contains(corpses, "_build_blood_pool", "Els cadàvers han de tenir bassal de sang PBR")


func test_south_gallery_has_no_middle_door_and_exit_uses_ladder_and_hatch() -> void:
	var world := _read_text(SEWER_WORLD)
	var props := _read_text("res://scripts/clavegueram_props.gd")
	# Fora la comporta CV_SluiceGate que semblava una porta al mig de la galeria.
	assert_false(props.contains("\"sluice_gate\""),
		"La galeria sud no ha de tenir cap comporta/porta al mig del canal")
	assert_false(world.contains("PortaSortidaElRaso"),
		"El clavegueram no ha de tenir cap porta blindada de sortida")
	assert_contains(world, "LADDER_HATCH_DOOR_SCRIPT", "La sortida ha de ser l'escala de gat i la tapa")
	assert_contains(world, "EscalaSortidaElRaso", "Cal un node interactiu a l'escala de gat")
	assert_true(world.contains("Vector3(3.40, 2.30, 27.5)"),
		"L'àrea de sortida ha de coincidir amb l'escala i la tapa de la boca")
	assert_false(props.contains("build_exit_portal"),
		"No s'ha de construir cap portal de formigó per a una porta blindada")
	assert_contains(props, "\"ladder\"", "L'escala de gat ha de continuar sent el model hero del món")
	assert_contains(props, "\"hatch_cover\"", "La tapa rodona ha de continuar sent el model hero del món")
	assert_eq(SceneTransitions.arrival(&"clavegueram_from_raso").get("position"), Vector3(2.55, 0.5, 27.5),
		"En entrar-hi des del carrer, el jugador ha d'aparèixer al peu de l'escala")
	var ladder := _read_text("res://scripts/ladder_hatch_door.gd")
	assert_contains(ladder, "extends Door", "L'escala ha de reutilitzar la detecció i la transició de Door")
	assert_contains(ladder, "func _build_visual() -> void:", "No ha de dibuixar cap porta")
	assert_contains(ladder, "func _begin_transition() -> void:", "Ha de conservar la transició amb pantalla de càrrega")
	var links := SceneTransitions.portal_links()
	var found := false
	for link in links:
		if String((link as Dictionary).get("id", "")) == "raso_clavegueram":
			var b: Dictionary = (link as Dictionary).get("b", {}) as Dictionary
			assert_true(absf(float(b.get("x", 0.0)) - 3.4) < 0.01, "El portal del mapa ha de ser a l'escala (X)")
			assert_true(absf(float(b.get("z", 0.0)) - 27.5) < 0.01, "El portal del mapa ha de ser a l'escala (Z)")
			found = true
	assert_true(found, "Ha d'existir l'enllaç raso_clavegueram")


func test_dogs_interleave_exploration_and_combat_and_bunker_has_rabid_dogs() -> void:
	var script = load(SPAWNER)
	assert_true(script != null, "El spawner de gossos ha de carregar")
	if script == null:
		return
	var constants: Dictionary = script.get_script_constant_map()
	var zones: Dictionary = constants.get("ZONES", {})
	var sewer: Array = zones.get("clavegueram", [])
	assert_eq(sewer.size(), 4, "El clavegueram ha de tenir 2 gossos d'exploració i 2 de combat")
	var sewer_rabid := 0
	var sewer_exploration := 0
	var sewer_combat := 0
	for entry in sewer:
		if not (entry is Dictionary):
			continue
		var pos: Vector3 = (entry as Dictionary).get("pos", Vector3.ZERO) as Vector3
		if bool((entry as Dictionary).get("rabid", false)):
			sewer_rabid += 1
		# Els gossos de la zona de combat són a la galeria de bombes (X > 15).
		if pos.x > 15.0:
			sewer_combat += 1
		else:
			sewer_exploration += 1
	assert_eq(sewer_rabid, 0, "Al clavegueram no hi ha d'haver gossos rabiosos")
	assert_eq(sewer_exploration, 2, "Hi ha d'haver dos gossos a l'exploració del clavegueram")
	assert_eq(sewer_combat, 2, "Hi ha d'haver dos gossos a la zona dels cadàvers")
	var bunker: Array = zones.get("bunker", [])
	assert_eq(bunker.size(), 7, "El búnker ha de tenir 7 gossos: 1 al vestíbul i 2 a cada altra sala")
	var bunker_normal := 0
	var bunker_rabid := 0
	for entry in bunker:
		assert_true(entry is Dictionary, "Cada gos del búnker ha de ser una entrada vàlida")
		if not (entry is Dictionary):
			continue
		if bool((entry as Dictionary).get("rabid", false)):
			bunker_rabid += 1
		else:
			bunker_normal += 1
	assert_eq(bunker_normal, 6, "El búnker ha de tenir sis gossos normals")
	assert_eq(bunker_rabid, 1, "Només hi ha d'haver un gos rabiós al búnker")
	var spawner_src := _read_text(SPAWNER)
	assert_contains(spawner_src, "Gos rabiós", "Els gossos del búnker han de tenir nom propi")
	assert_contains(spawner_src, "dog.chase_speed = RABID_CHASE_SPEED", "Els gossos rabiosos han de ser més ràpids")
	assert_contains(spawner_src, "dog.chase_speed = DOG_CHASE_SPEED", "Els gossos normals tenen velocitat pròpia")


func test_bunker_adds_exploration_loot_containers() -> void:
	var world := _read_text(BUNKER_WORLD)
	assert_contains(world, "_props.build_loot()", "El búnker ha de construir els contenidors de botí")
	var props := _read_text(BUNKER_PROPS)
	assert_contains(props, "func build_loot()", "Cal un mòdul de botí del búnker")
	assert_contains(props, "bunker_vestibul_caixa", "Cal botí a la caixa del vestíbul")
	assert_contains(props, "bunker_magatzem_caixa_1", "Cal botí al magatzem")
	assert_contains(props, "bunker_magatzem_municio", "Cal una caixa de munició al magatzem")
	assert_contains(props, "ItemDB.basic_loot_pool()", "El búnker també ha de tenir botí bàsic")


func test_map_includes_the_new_sewer_rooms() -> void:
	var rooms := MapScreen.rooms_in_map("clavegueram")
	var names: Array = []
	for r in rooms:
		names.append(String(r.name))
	for expected in ["Sala de manteniment", "Magatzem de neteja", "Sala de decantació"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa del clavegueram" % expected)
	var bounds := MapScreen.bounds_for_map("clavegueram")
	assert_true(float(bounds.get("z0", 0.0)) <= -37.0,
		"El mapa ha de cobrir la sala de decantació (Z -36)")


func test_todo_records_the_future_contract_mission() -> void:
	var todo := _read_text(TO_DO)
	assert_contains(todo, "Contracte GA 01502", "El TO DO ha de recollir la missió futura del contracte")
	assert_contains(todo, "500 vaines", "El TO DO ha de recordar la recompensa de 500 vaines")
	assert_contains(todo, "Alcalde", "El TO DO ha de recordar l'enemistat permanent amb l'Alcalde")
