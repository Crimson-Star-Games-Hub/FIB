@tool
extends McpTestSuite
## Tests de l'església catòlica de El Raso: escena interior, altar, rector i
## congregació, porta de les catacumbes, mapa i transicions.

const ESGLESIA_SCENE := "res://scenes/esglesia.tscn"
const ESGLESIA_WORLD := "res://scripts/esglesia_world.gd"
const ESGLESIA_SCENE_SCRIPT := "res://scripts/esglesia_scene.gd"
const ESGLESIA_SPAWNER := "res://scripts/esglesia_spawner.gd"
const CommunityScript := preload("res://scripts/raso_community.gd")
const CATACUMBES_SCENE := "res://scenes/catacumbes.tscn"
const CATACUMBES_WORLD := "res://scripts/catacumbes_world.gd"
const CATACUMBES_SCENE_SCRIPT := "res://scripts/catacumbes_scene.gd"
const RASO_WORLD := "res://scripts/raso_world.gd"
const LOADING_SCREEN := "res://scripts/loading_screen.gd"
const DOOR := "res://scripts/door.gd"
const GAME_STATE := "res://scripts/game_state.gd"
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")


func suite_name() -> String:
	return "esglesia"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _dialogue_text(path: String) -> String:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	if not (parsed is Dictionary):
		return ""
	var nodes: Dictionary = (parsed as Dictionary).get("nodes", {})
	var out := ""
	for key in nodes:
		var node: Dictionary = nodes[key]
		out += String(node.get("text", "")) + "\n"
	return out


func test_scenes_exist_and_follow_visual_standard() -> void:
	assert_true(ResourceLoader.exists(ESGLESIA_SCENE), "esglesia.tscn ha d'existir")
	assert_true(ResourceLoader.exists(CATACUMBES_SCENE), "catacumbes.tscn ha d'existir")
	assert_true(ResourceLoader.exists(ESGLESIA_WORLD), "esglesia_world.gd ha d'existir")
	assert_true(ResourceLoader.exists(CATACUMBES_WORLD), "catacumbes_world.gd ha d'existir")
	assert_true(ResourceLoader.exists(ESGLESIA_SCENE_SCRIPT), "esglesia_scene.gd ha d'existir")
	assert_true(ResourceLoader.exists(CATACUMBES_SCENE_SCRIPT), "catacumbes_scene.gd ha d'existir")
	assert_true(ResourceLoader.exists(ESGLESIA_SPAWNER), "esglesia_spawner.gd ha d'existir")

	for path in [ESGLESIA_SCENE, CATACUMBES_SCENE]:
		var text := _read_text(path)
		assert_contains(text, "res://scenes/post_process.tscn",
			"%s ha de tenir el post-processat de la vinyeta" % path)
		assert_contains(text, "WorldEnvironment", "%s ha de tenir entorn 3D" % path)
		assert_contains(text, "tonemap_mode = 3", "%s ha d'usar ACES" % path)
		assert_contains(text, "glow_enabled = true", "%s ha de tenir glow" % path)
		assert_contains(text, "ssao_enabled = true", "%s ha de tenir SSAO" % path)
		assert_contains(text, "volumetric_fog_enabled = true",
			"%s ha de tenir boira volumètrica" % path)
		assert_contains(text, "[node name=\"Player\"", "%s ha de tenir jugador" % path)

	var church_scene := _read_text(ESGLESIA_SCENE)
	assert_contains(church_scene, "res://scripts/esglesia_world.gd",
		"El món de l'església ha de generar-se per codi")
	assert_contains(church_scene, "res://scripts/esglesia_spawner.gd",
		"L'església ha de tenir el spawner del rector i la congregació")
	assert_contains(church_scene, "res://scripts/hud.gd", "La nau ha de tenir HUD")

	var crypt_scene := _read_text(CATACUMBES_SCENE)
	assert_contains(crypt_scene, "res://scripts/catacumbes_world.gd",
		"Les catacumbes han de generar-se per codi")
	assert_contains(crypt_scene, "res://scripts/hud.gd", "Les catacumbes han de tenir HUD")


func test_raso_church_door_leads_inside() -> void:
	var text := _read_text(RASO_WORLD)
	assert_contains(text, "PortaEsglesia", "Falta la porta de l'església al carrer")
	assert_contains(text, "SceneTransitionsScript.scene_path(\"esglesia\")",
		"La porta ha de carregar l'interior registrat a SceneTransitions")
	assert_contains(text, "Entrar a l'església [E]", "Falta el prompt d'entrada")
	assert_contains(text, "esglesia_from_raso", "Falta l'arribada a l'interior")
	assert_false(text.contains("L'església està tancada"),
		"L'església ja no pot ser un placeholder sense interior")


func test_church_has_nave_altar_and_catacomb_door() -> void:
	var text := _read_text(ESGLESIA_WORLD)
	assert_contains(text, "Brutalista", "L'església ha de ser Brutalista/Racionalista")
	assert_contains(text, "ChurchShellScript", "El món ha de delegar l'arquitectura a ChurchShell")
	assert_contains(text, "ChurchPropsScript", "El món ha de delegar el mobiliari a ChurchProps")
	assert_contains(text, "_build_arcades", "Falta l'arcada/pòrtic de la nau")
	assert_contains(text, "_build_apse", "Falta el presbiteri")
	assert_contains(text, "_build_furniture", "Falta el mobiliari (bancs, confessionaris...)")
	assert_false(text.contains("barrel_vault"), "L'església ja no ha de fer servir la volta de canó antiga")
	assert_contains(text, "catacumbes", "Falta la porta de les catacumbes")
	assert_contains(text, "Baixar a les catacumbes [E]", "Falta el prompt de les catacumbes")
	assert_contains(text, "catacumbes_from_esglesia", "Falta l'arribada a les catacumbes")
	assert_contains(text, "Sortir a El Raso [E]", "Falta la porta de tornada al poble")
	assert_contains(text, "raso_from_esglesia", "Falta l'arribada a El Raso")
	var shell := _read_text("res://scripts/church_shell.gd")
	assert_contains(shell, "formigó", "L'arquitectura ha de ser de formigó vist")
	assert_contains(shell, "claraboia", "La nau ha de tenir claraboia lineal")
	assert_contains(shell, "_glass_red_mat", "Falten els vitralls de colors")
	assert_contains(shell, "oculus", "Falta l'oculus racionalista")
	assert_contains(shell, "SANCTUARY_H", "Falta la plataforma del presbiteri")
	assert_false(shell.contains("make_gold"), "Fora els daurats Art Deco de l'església")
	var props := _read_text("res://scripts/church_props.gd")
	assert_contains(props, "spawn_church", "El mobiliari ha de venir del kit Brutalista de Blender")
	assert_contains(props, "\"pew\"", "Falten els bancs de roure")
	assert_contains(props, "\"confessional\"", "Falten els confessionaris")
	assert_contains(props, "\"candelabra\"", "Falten els canelobres")
	assert_contains(props, "\"votive_rack\"", "Falten els ciris votius")


func test_catacombs_have_crypt_ossuary_and_exit() -> void:
	var text := _read_text(CATACUMBES_WORLD)
	assert_contains(text, "CatacumbesShellScript",
		"El món ha de delegar l'arquitectura Brutalista a CatacumbesShell")
	assert_contains(text, "CatacumbesPropsScript",
		"El món ha de delegar el mobiliari a CatacumbesProps")
	assert_contains(text, "PortaSortidaEsglesia", "Falta la porta de tornada a l'església")
	assert_contains(text, "Pujar a l'església [E]", "Falta el prompt de sortida")
	assert_contains(text, "esglesia_from_catacumbes", "Falta l'arribada a l'església")
	assert_false(text.contains("barrel_vault"),
		"Les catacumbes ja no han de fer servir la volta de canó antiga")
	var shell := _read_text("res://scripts/catacumbes_shell.gd")
	assert_contains(shell, "formigó", "L'arquitectura ha de ser de formigó vist")
	assert_contains(shell, "cassetons", "Els sostres han de tenir bigues en cassetó")
	assert_contains(shell, "_wall_face_x", "Falten les juntes d'encofrat i els tirants")
	var props := _read_text("res://scripts/catacumbes_props.gd")
	assert_contains(props, "build_niches", "Falten els nínxols (loculi)")
	assert_contains(props, "build_crypt", "Falta la cripta dels capellans")
	assert_contains(props, "build_ossuary", "Falta l'osari")
	assert_contains(props, "build_martyrs_chamber", "Falta la cambra dels màrtirs")
	assert_contains(props, "sarcophagus", "Falten els sarcòfags de Blender")
	assert_contains(props, "ossuary_pile", "Falten les piles d'ossos de Blender")
	assert_contains(props, "altar_reliquary", "Falta l'altar-reliquiari de Blender")
	assert_contains(props, "spawn_church", "Els crucifixos i canelobres reutilitzen l'església")

	var scene_script := _read_text(CATACUMBES_SCENE_SCRIPT)
	assert_contains(scene_script, "catacumbes_visitades",
		"Baixar a les catacumbes ha de quedar registrat per al rector")
	assert_contains(scene_script, "extends \"res://scripts/location_scene.gd\"",
		"L'escena ha d'aplicar l'arribada pendent")


func test_priest_and_congregation_are_catholic() -> void:
	var text := _read_text(ESGLESIA_SPAWNER)
	assert_contains(text, "Rector Andrés", "Falta el capellà catòlic")
	assert_contains(text, "\"capella\"", "El capellà ha de tenir el seu model")
	assert_contains(text, "raso_community.gd", "L'església ha de compartir la comunitat del Raso")
	assert_contains(text, "PRAYER_PERIODS", "Els fidels només han de venir a les hores de pregària")
	assert_contains(text, "CommunityScript.habitant_sheet", "Els habitants genèrics han de tenir aspecte aleatori")
	assert_contains(text, "presence_hours", "La presència a l'església ha de dependre de l'horari")
	assert_false(text.contains("Feligresa de negre"),
		"Fora els feligresos semi-únics: ara són habitants genèrics")
	assert_false(text.contains("Dona del rosari"),
		"Fora els feligresos semi-únics: ara són habitants genèrics")
	assert_contains(text, "sleeps_at_night = false",
		"Els fidels no dormen a l'església: se'n van segons l'horari")

	var church := CommunityScript.church_habitants()
	assert_true(church.size() >= 4,
		"Hi ha d'haver una colla d'habitants genèrics que vagin a resar")
	var seeds := {}
	for raw in church:
		var cfg: Dictionary = raw as Dictionary
		assert_true(bool(cfg.get("goes_to_church", false)),
			"Els fidels de l'església han de ser habitants que hi van")
		assert_true(not cfg.has("name"),
			"Els fidels genèrics no poden tenir un nom propi")
		var seat: Vector3 = cfg.get("seat", Vector3.ZERO)
		assert_true(seat.x >= -8.0 and seat.x <= 8.0 and seat.z >= -16.0 and seat.z <= 16.0,
			"El seient de l'habitant ha de ser dins de l'església")
		seeds[int(cfg.get("seed", 0))] = true
	assert_eq(seeds.size(), church.size(),
		"Cada habitant genèric ha de tenir una llavor d'aspecte pròpia")
	assert_true(NPC.MODELS.has("habitant_raso"), "Falta el model de l'habitant genèric")
	assert_true(ResourceLoader.exists(NPC.model_path_for(&"habitant_raso")),
		"El model de l'habitant genèric ha de carregar")
	var habitant_text := _dialogue_text("res://dialogues/habitant_raso.json")
	assert_true(not habitant_text.is_empty(), "El diàleg genèric de l'habitant ha de tenir text")
	assert_contains(habitant_text, "Raso", "L'habitant ha de parlar del Raso")

	# La Pilar és única del Raso i també va a l'església.
	var visitors := CommunityScript.unique_church_visitors()
	var pilar_found := false
	for raw in visitors:
		var v: Dictionary = raw as Dictionary
		if String(v.get("name", "")) == "Pilar":
			pilar_found = true
			assert_eq(String(v.get("dialogue_id", "")), "pilar",
				"La Pilar ha de mantenir el seu diàleg únic a l'església")
			var seat: Vector3 = v.get("seat", Vector3.ZERO)
			assert_true(seat.x >= -8.0 and seat.x <= 8.0 and seat.z >= -16.0 and seat.z <= 16.0,
				"El seient de la Pilar ha de ser dins de l'església")
	assert_true(pilar_found, "La Pilar ha de ser una visitant única de l'església")
	assert_true(FileAccess.file_exists("res://dialogues/pilar.json"),
		"Falta el diàleg únic de la Pilar")

	# El capellà també ha de tenir model i diàleg catòlic.
	assert_true(NPC.MODELS.has("capella"), "Falta el model del capellà")
	assert_true(FileAccess.file_exists("res://dialogues/capella.json"),
		"Falta el diàleg del capellà")
	var priest_text := _dialogue_text("res://dialogues/capella.json")
	assert_true(not priest_text.is_empty(), "El diàleg del capellà ha de tenir text")
	assert_contains(priest_text, "catòlica", "El capellà s'ha de presentar com a catòlic")
	assert_contains(priest_text, "Déu", "El capellà ha de parlar de Déu")
	assert_contains(priest_text, "missa", "El capellà ha de parlar de la missa")
	assert_contains(priest_text, "confessió", "El capellà ha de poder confessar")
	assert_contains(priest_text, "catacumbes", "El capellà ha de parlar de les catacumbes")


func test_church_has_no_iglesia_sign() -> void:
	var shell := _read_text("res://scripts/church_shell.gd")
	assert_false(shell.contains("IGLESIA DE EL RASO"),
		"No cal cartell d'Iglesia del Raso: el temple ja és evident")


func test_map_and_transitions_include_church_and_catacombs() -> void:
	assert_eq(MapScreen.map_id_for_scene("res://scenes/esglesia.tscn"), "esglesia")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/catacumbes.tscn"), "catacumbes")
	assert_eq(SceneTransitionsScript.scene_path("esglesia"), "res://scenes/esglesia.tscn")
	assert_eq(SceneTransitionsScript.scene_path("catacumbes"), "res://scenes/catacumbes.tscn")

	var church_names: Array = []
	for r in MapScreen.rooms_in_map("esglesia"):
		church_names.append(String(r.name))
	for expected in ["Entrada", "Nau central", "Presbiteri", "Nau lateral oest",
			"Nau lateral est", "Capella del Santíssim", "Sagristia"]:
		assert_true(church_names.has(expected), "Falta '%s' al mapa de l'església" % expected)

	var crypt_names: Array = []
	for r in MapScreen.rooms_in_map("catacumbes"):
		crypt_names.append(String(r.name))
	for expected in ["Escala de l'església", "Galeria central",
			"Cripta dels capellans", "Osari", "Cambra dels màrtirs"]:
		assert_true(crypt_names.has(expected), "Falta '%s' al mapa de les catacumbes" % expected)

	for arrival_id in ["esglesia_from_raso", "raso_from_esglesia",
			"catacumbes_from_esglesia", "esglesia_from_catacumbes"]:
		var arrival := SceneTransitionsScript.arrival(StringName(arrival_id))
		assert_false(arrival.is_empty(), "Falta l'arribada '%s' a la taula" % arrival_id)
		assert_true(String(arrival.get("scene", "")) != "",
			"L'arribada '%s' ha de declarar escena" % arrival_id)


func test_transitions_use_pending_arrival_not_new_booleans() -> void:
	var door_text := _read_text(DOOR)
	assert_contains(door_text, "arrival_id", "La porta ha de suportar arribades de la taula")
	assert_contains(door_text, "set_pending_arrival", "La porta ha de desar l'arribada pendent")

	var state_text := _read_text(GAME_STATE)
	assert_contains(state_text, "pending_arrival", "GameState ha de tenir una arribada pendent")
	assert_contains(state_text, "set_pending_arrival", "Falta el setter de l'arribada")
	assert_contains(state_text, "take_pending_arrival", "Falta el consum de l'arribada")

	assert_contains(_read_text("res://scripts/raso_scene.gd"), "location_scene.gd",
		"El Raso ha d'heretar l'escena base")
	assert_contains(_read_text("res://scripts/location_scene.gd"), "SceneTransitionsScript.apply_pending_arrival",
		"L'escena base ha d'aplicar les arribades de la taula")


func test_loading_screen_teaches_the_new_zone() -> void:
	var script = load(LOADING_SCREEN)
	if script == null:
		assert_true(false, "La pantalla de càrrega s'ha de poder carregar")
		return
	var constants: Dictionary = script.get_script_constant_map()
	var tips: Array = constants.get("MECHANIC_TIPS", [])
	var joined := ""
	for tip in tips:
		joined += String(tip) + "\n"
	assert_contains(joined, "ESGLÉSIA", "Falta un consell de l'església")
	assert_contains(joined, "CATACUMBES", "Falta un consell de les catacumbes")


## Cada fidel seu dins d'un banc real de la nau, no a l'aire ni al passadís.
func test_congregation_sits_on_real_pews() -> void:
	var root := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(root)
	track(root)
	var world: Node3D = load(ESGLESIA_WORLD).new()
	root.add_child(world)
	var pews: Array[Vector3] = []
	for node in world.find_children("*", "Node3D", true, false):
		if node.has_meta("fib_asset") and not node.find_children("CH_Pew*", "", true, false).is_empty():
			pews.append((node as Node3D).global_position)
	assert_true(pews.size() >= 8, "La nau ha de tenir els seus bancs")
	var seats: Array = CommunityScript.unique_church_visitors() + CommunityScript.church_habitants()
	for person in seats:
		var seat: Vector3 = person["seat"]
		var on_pew := false
		for pew in pews:
			on_pew = on_pew or (absf(seat.x - pew.x) < 1.25 and absf(seat.z - pew.z) < 0.1)
		assert_true(on_pew, "%s ha de seure en un banc" % person["id"])
	root.queue_free()
