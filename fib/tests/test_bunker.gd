@tool
extends McpTestSuite
## Tests del búnker secret de l'Inhibidor, del túnel de ventilació del
## clavegueram, de la missió despertar, dels gossos mutants i del combat d'NPCs.

const BUNKER_SCENE := "res://scenes/bunker.tscn"
const BUNKER_WORLD := "res://scripts/bunker_world.gd"
const BUNKER_SCENE_SCRIPT := "res://scripts/location_scene.gd"
const BUNKER_TERMINAL := "res://scripts/inhibitor_terminal.gd"
const DOG_SCRIPT := "res://scripts/mutant_dog.gd"
const DOG_SPAWNER := "res://scripts/mutant_dog_spawner.gd"
const QUEST := "res://quests/despertar.json"
const CLAVEGUERAM_WORLD := "res://scripts/clavegueram_world.gd"
const CLAVEGUERAM_SCENE := "res://scenes/clavegueram.tscn"
const NPC_SCRIPT := "res://scripts/npc.gd"
const PLAYER_SCRIPT := "res://scripts/player.gd"


## Gos que compta les mossegades en lloc de treure salut.
class CountingDog:
	extends MutantDog
	var bites := 0

	func _deal_damage_to_player() -> void:
		bites += 1


func suite_name() -> String:
	return "bunker"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_bunker_scene_exists_and_has_world() -> void:
	assert_true(ResourceLoader.exists(BUNKER_SCENE), "bunker.tscn ha d'existir")
	var text := _read_text(BUNKER_SCENE)
	assert_contains(text, "res://scripts/bunker_world.gd", "El búnker ha de generar-se per codi")
	assert_contains(text, "res://scripts/location_scene.gd", "El búnker ha de tenir script d'escena")
	assert_contains(text, "res://scripts/hud.gd", "El jugador ha de tenir el HUD")
	assert_contains(text, "res://scenes/post_process.tscn", "El búnker ha de complir l'estàndard visual")
	assert_contains(text, "[node name=\"Player\"", "Hi ha d'haver un jugador al búnker")
	assert_contains(text, "res://scripts/mutant_dog_spawner.gd", "Hi ha d'haver el spawner de gossos")
	assert_contains(text, "zone = &\"bunker\"", "Els gossos del búnker han de tenir la seva zona")
	assert_true(ResourceLoader.exists(BUNKER_WORLD), "bunker_world.gd ha d'existir")
	assert_true(ResourceLoader.exists(BUNKER_SCENE_SCRIPT), "location_scene.gd ha d'existir")


func test_bunker_world_has_control_room_and_inhibitor() -> void:
	var text := _read_text(BUNKER_WORLD)
	assert_contains(text, "inhibitor_machine", "Ha d'existir la màquina de l'Inhibidor")
	assert_false(text.contains("_build_inhibitor_label"), "El rètol de la màquina de l'Inhibidor s'ha eliminat")
	assert_false(text.contains("INHIBIDOR DE DRONES"), "No ha de quedar cap rètol de l'Inhibidor amb el nom dels drons")
	assert_contains(text, "SalaControl", "Hi ha d'haver la sala de control")
	assert_contains(text, "Vestibul", "Hi ha d'haver el vestíbul")
	assert_contains(text, "Magatzem", "Hi ha d'haver el magatzem")
	assert_contains(text, "SalaGeneradors", "Hi ha d'haver la sala de generadors")
	assert_contains(text, "TERMINAL_SCRIPT", "La sala de control ha de crear l'ordinador")
	assert_contains(text, "scene_path(\"clavegueram\")", "La porta ha de tornar al clavegueram")
	assert_contains(text, "clavegueram_from_bunker", "En tornar ha de declarar l'arribada d'entrada al clavegueram")


func test_sewer_connects_to_bunker_through_ventilation_tunnel() -> void:
	var text := _read_text(CLAVEGUERAM_WORLD)
	assert_contains(text, "PortaBunker", "Falta la porta del túnel de ventilació")
	assert_contains(text, "scene_path(\"bunker\")", "El túnel ha de carregar el búnker")
	assert_contains(text, "bunker_from_clavegueram", "En entrar ha de declarar l'arribada del búnker")
	assert_contains(text, "Entrar al túnel de ventilació [E]", "Falta el prompt del túnel")
	var scene := _read_text(CLAVEGUERAM_SCENE)
	assert_contains(scene, "mutant_dog_spawner.gd", "El clavegueram ha de tenir gossos mutants")
	assert_contains(scene, "zone = &\"clavegueram\"", "Els gossos del clavegueram han de tenir la seva zona")


func test_quest_despertar_is_available_and_completed_by_dialogue() -> void:
	assert_true(FileAccess.file_exists(QUEST), "Ha d'existir quests/despertar.json")
	var parsed: Variant = JSON.parse_string(_read_text(QUEST))
	assert_true(parsed is Dictionary, "La missió ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var quest: Dictionary = parsed as Dictionary
	assert_eq(String(quest.get("id", "")), "despertar")
	assert_false(bool(quest.get("auto_start", true)), "La missió no s'auto-inicia: la inicia el Doctor Garcia")
	var objectives: Array = quest.get("objectives", [])
	assert_eq(objectives.size(), 3, "Calen els tres passos: Alcalde, Inhibidor i tornada")
	var targets: Array = []
	for obj in objectives:
		if obj is Dictionary:
			targets.append(String(obj.get("target", "")))
	assert_true(targets.has("parlar_amb_alcalde"), "Cal un objectiu per anar a parlar amb l'Alcalde")
	assert_true(targets.has("tt_inhib_dialeg"), "Cal un objectiu per activar l'Inhibidor")
	assert_true(targets.has("tt_inhib_ja_parlat"), "Cal un objectiu per tornar a l'Alcalde")
	# El primer pas és parlar amb l'Alcalde; l'Inhibidor no es revela fins llavors.
	var first_obj: Dictionary = objectives[0] as Dictionary
	assert_eq(String(first_obj.get("target", "")), "parlar_amb_alcalde",
		"El primer objectiu ha de ser parlar amb l'Alcalde")
	var inhib_obj: Dictionary = objectives[1] as Dictionary
	var inhib_show: Dictionary = inhib_obj.get("show_if", {}) as Dictionary
	assert_eq(String(inhib_show.get("flag", "")), "parlar_amb_alcalde",
		"L'objectiu de l'Inhibidor ha d'esperar que es parli amb l'Alcalde")
	var tornar_obj: Dictionary = objectives[2] as Dictionary
	var tornar_show: Dictionary = tornar_obj.get("show_if", {}) as Dictionary
	assert_eq(String(tornar_show.get("flag", "")), "tt_inhib_dialeg",
		"L'objectiu de tornar ha d'esperar que l'Inhibidor estigui actiu")
	# El termini és absolut des de l'inici de la partida: sempre acaba el dia 4
	# a les 8:00. Si venç, la missió fracassa; l'Alcalde hi envia un guarda.
	assert_eq(int(quest.get("deadline_day", 0)), 4,
		"La missió de l'Alcalde ha de caducar el dia 4")
	assert_eq(float(quest.get("deadline_hour", 0.0)), 8.0,
		"La missió de l'Alcalde ha de caducar a les 8:00")
	var fail_effects: Array = quest.get("on_fail_effects", [])
	var has_guard := false
	var has_inhibitor := false
	var has_pending := false
	for e in fail_effects:
		if not (e is Dictionary):
			continue
		var eff: Dictionary = e as Dictionary
		if String(eff.get("flag", "")) == "alcalde_guardia_enviat":
			has_guard = true
		if String(eff.get("flag", "")) == "tt_inhib_dialeg":
			has_inhibitor = true
		if String(eff.get("flag", "")) == "alcalde_sortida_pendent":
			has_pending = true
	assert_true(has_guard, "En fracassar ha de quedar registrat que l'Alcalde hi envia un guarda")
	assert_true(has_inhibitor, "En fracassar el guarda ha d'haver activat l'Inhibidor")
	assert_true(has_pending, "En fracassar l'Alcalde ha de quedar pendent de marxar")
	var doctor := _read_text("res://dialogues/doctor_garcia.json")
	assert_contains(doctor, "\"start_quest\": \"despertar\"", "El Doctor Garcia ha d'iniciar la missió")
	var dialogue := _read_text("res://dialogues/alcalde.json")
	assert_contains(dialogue, "\"start_quest\": \"despertar\"", "El diàleg ha d'iniciar la missió")
	assert_contains(dialogue, "\"complete_quest\": \"despertar\"", "El diàleg ha de completar la missió")


func test_inhibitor_machine_and_terminal_have_physical_collision() -> void:
	var props_text := _read_text("res://scripts/bunker_props.gd")
	assert_contains(props_text,
		'_hero(root, "inhibitor", Vector3(0.0, 0.0, -25.4), 0.0, 1.0, true)',
		"La màquina de l'Inhibidor ha de tenir col·lisió")
	var terminal_text := _read_text(BUNKER_TERMINAL)
	assert_contains(terminal_text, '1.0, true, "OrdinadorHero"',
		"L'ordinador de l'Inhibidor ha de tenir col·lisió")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var terminal = preload("res://scripts/inhibitor_terminal.gd").new()
	track(terminal)
	tree.root.add_child(terminal)
	assert_true(_has_active_static_collision(terminal),
		"L'ordinador de l'Inhibidor ha de bloquejar el pas")
	var holder := Node3D.new()
	track(holder)
	tree.root.add_child(holder)
	var machine := BrutalistAssets.spawn_bunker(holder, "inhibitor", Vector3.ZERO,
		0.0, 1.0, true)
	assert_true(machine != null, "S'ha de poder instanciar la màquina de l'Inhibidor")
	assert_true(_has_active_static_collision(holder),
		"La màquina de l'Inhibidor ha de bloquejar el pas")


func _has_active_static_collision(node: Node) -> bool:
	for raw in node.find_children("*", "CollisionShape3D", true, false):
		var col := raw as CollisionShape3D
		if col == null or col.disabled or col.shape == null:
			continue
		if col.get_parent() is StaticBody3D:
			return true
	return false


func test_inhibitor_terminal_requires_password_paper() -> void:
	var text := _read_text(BUNKER_TERMINAL)
	assert_contains(text, "paper_contrasenya", "L'ordinador ha de demanar el paper de la contrasenya")
	assert_contains(text, "tt_inhib_dialeg", "En activar-lo ha de marcar la missió com a feta")
	assert_contains(text, "INHIBIDOR ACTIVAT", "Ha de mostrar el feedback d'activació")
	assert_false(text.contains("INHIBIDOR DE DRONS"), "El terminal no ha de nomenar els drons")
	assert_false(text.contains("Inhibidor de Drons"), "El terminal ha de dir només «Inhibidor»")
	var item_db := _read_text("res://scripts/item_db.gd")
	assert_contains(item_db, "paper_contrasenya", "Cal definir l'objecte del paper")
	assert_true(ItemDB.paper_contrasenya().icon != null, "El paper ha de tenir icona")


func test_inhibitor_is_named_plainly_without_spoiling_drones() -> void:
	for path in [BUNKER_TERMINAL, "res://scripts/loading_screen.gd",
			"res://quests/despertar.json", "res://dialogues/alcalde.json"]:
		var text := _read_text(path)
		assert_false(text.to_lower().contains("inhibidor de drons"),
			"%s no ha de dir «Inhibidor de Drons»: el jugador encara no coneix els drons" % path)
	var terminal := _read_text(BUNKER_TERMINAL)
	assert_contains(terminal, "L'Inhibidor ja està en marxa.", "El terminal ha de nomenar-lo només «Inhibidor»")
	assert_contains(terminal, "L'Inhibidor s'ha encès.", "L'encesa també ha de dir només «Inhibidor»")
	assert_contains(_read_text(QUEST), "Activa l'Inhibidor al búnker",
		"L'objectiu de la missió ha de dir només «Inhibidor»")
	assert_contains(_read_text("res://scripts/loading_screen.gd"), "búnker de l'Inhibidor",
		"El consell de càrrega ha de dir només «Inhibidor»")
	assert_contains(_read_text("res://dialogues/alcalde.json"), "encenguis l'Inhibidor.",
		"L'Alcalde ha de dir només «Inhibidor»")


func test_bunker_dogs_are_staggered_by_room_and_stealth_is_possible() -> void:
	var script = load(DOG_SPAWNER)
	assert_true(script != null, "El spawner de gossos ha de carregar")
	if script == null:
		return
	var constants: Dictionary = script.get_script_constant_map()
	var zones: Dictionary = constants.get("ZONES", {})
	var bunker: Array = zones.get("bunker", [])
	assert_eq(bunker.size(), 7, "El búnker ha de tenir 7 gossos: 1 al vestíbul i 2 a cada altra sala")
	var normal := 0
	var rabid := 0
	var rooms := {"vestibul": 0, "magatzem": 0, "generadors": 0, "control": 0}
	for entry in bunker:
		assert_true(entry is Dictionary, "Cada gos del búnker ha de ser una entrada vàlida")
		if not (entry is Dictionary):
			continue
		var e: Dictionary = entry as Dictionary
		assert_true(e.has("aggro_range"),
			"Cada gos del búnker ha de tenir una percepció pròpia")
		assert_false(e.has("leash_range"),
			"Els gossos no s'han de deslligar ni tornar a l'origen quan el jugador recula")
		assert_true(float(e.get("aggro_range", 99.0)) <= 12.0,
			"La percepció dels gossos del búnker ha de ser curta per poder passar-hi ajupit")
		var patrol: Array = e.get("patrol", []) as Array
		assert_true(patrol.size() >= 2, "Cada gos del búnker ha de patrullar entre punts")
		var pos: Vector3 = e.get("pos", Vector3.ZERO) as Vector3
		if patrol.size() >= 1:
			assert_true((patrol[0] as Vector3).distance_to(pos) < 0.05,
				"La patrulla de cada gos ha de començar a la seva posició inicial")
		if bool(e.get("rabid", false)):
			rabid += 1
		else:
			normal += 1
		if pos.x < -8.0:
			rooms["magatzem"] = int(rooms["magatzem"]) + 1
		elif pos.x > 8.0:
			rooms["generadors"] = int(rooms["generadors"]) + 1
		elif pos.z < -12.0:
			rooms["control"] = int(rooms["control"]) + 1
		else:
			rooms["vestibul"] = int(rooms["vestibul"]) + 1
	assert_eq(normal, 6, "El búnker ha de tenir sis gossos normals")
	assert_eq(rabid, 1, "Només hi ha d'haver un gos rabiós, a la sala de control")
	assert_eq(int(rooms["vestibul"]), 1, "El vestíbul ha de tenir un sol gos")
	assert_eq(int(rooms["magatzem"]), 2, "El magatzem ha de tenir dos gossos")
	assert_eq(int(rooms["generadors"]), 2, "La sala de generadors ha de tenir dos gossos")
	assert_eq(int(rooms["control"]), 2, "La sala de control ha de tenir dos gossos")
	var spawner := _read_text(DOG_SPAWNER)
	assert_contains(spawner, "aggro_needs_sight = true", "Els gossos del búnker han de necessitar línia de visió")
	assert_false(spawner.contains("leash_range"), "Els gossos del búnker no han de tenir lligam de retorn a l'origen")
	var enemy := _read_text("res://scripts/enemy.gd")
	assert_contains(enemy, "has_line_of_sight_to_player", "Els enemics han de poder detectar només amb línia de visió")
	assert_contains(enemy, "separation_from_others", "Els perseguidors s'han de separar per no apilar-se")
	assert_contains(enemy, "SEPARATION_RADIUS", "La separació ha de tenir un radi definit")
	assert_contains(enemy, "Perception", "Els gossos han de patrullar i quedar en alerta en sentir el jugador")
	assert_contains(spawner, "dog.patrol_points.append", "El spawner ha de carregar els punts de patrulla")
	assert_contains(spawner, "dog.hearing_range", "El spawner ha de configurar l'oïda dels gossos")


func test_dog_line_of_sight_pursuit_and_separation() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3.ZERO

	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 2.0, 0.6)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0.0, 1.0, -2.0)
	tree.root.add_child(wall)

	var dog := MutantDog.new()
	dog.setup("Gos de prova", 50.0, 1.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.aggro_range = 10.0
	dog.attack_range = 1.8
	dog.position = Vector3(0.0, 0.0, -4.0)
	dog.rotation.y = PI  # de cara al jugador
	tree.root.add_child(dog)
	for i in range(40):
		dog._physics_process(1.0 / 60.0)
	assert_false(dog.has_line_of_sight_to_player(), "Una paret ha de tallar la línia de visió del gos")
	assert_false(dog.is_in_combat(), "El gos no ha de detectar el jugador a través d'una paret")
	assert_true(dog.global_position.distance_to(Vector3(0.0, 0.0, -4.0)) < 0.2,
		"El gos no s'ha de moure si no ha detectat el jugador")

	tree.root.remove_child(wall)
	wall.queue_free()
	for i in range(30):
		dog._physics_process(1.0 / 60.0)
	assert_true(dog.is_in_combat(), "Sense obstacle al mig, el gos ha de detectar el jugador")
	assert_true(dog.global_position.distance_to(Vector3(0.0, 0.0, -4.0)) > 0.2,
		"Un cop detectat, el gos ha d'avançar cap al jugador")

	# Un cop detectat, si el jugador recula i s'allunya molt, el gos l'ha de
	# continuar perseguint: no ha de plegar ni tornar al seu punt d'origen.
	player.global_position = Vector3(0.0, 0.0, 15.0)
	dog._physics_process(1.0 / 60.0)
	assert_true(dog.is_in_combat(),
		"El gos ha de seguir atacant encara que el jugador reculi fins a la porta del búnker")
	var dist_before := dog.global_position.distance_to(player.global_position)
	for i in range(60):
		dog._physics_process(1.0 / 60.0)
	var dist_after := dog.global_position.distance_to(player.global_position)
	assert_true(dog.is_in_combat(), "El gos no ha de perdre l'objectiu per distància un cop detectat")
	assert_true(dist_after < dist_before - 2.0,
		"El gos ha de continuar avançant cap al jugador que recula (%.2f -> %.2f)" % [dist_before, dist_after])

	# Separació: dos gossos junts es repelen horitzontalment.
	var other := MutantDog.new()
	other.setup("Gos veí", 50.0, 1.0, Attribute.VIOLENCIA, 0, 0)
	other.position = dog.global_position + Vector3(0.8, 0.0, 0.0)
	tree.root.add_child(other)
	var push := dog.separation_from_others()
	assert_true(push.length() > 0.05, "Dos gossos a prop s'han d'empènyer per no apilar-se")
	assert_true(push.x < 0.0, "L'empenta ha d'allunyar el gos del veí")

	tree.root.remove_child(other)
	other.queue_free()
	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	GameState.modal_open = previous_modal


## Un gos en persecució no pot mossegar el jugador a través d'una porta de
## vidre tancada: l'atac cos a cos exigeix línia de visió lliure (el cos de
## col·lisió de la porta blindada tapa tot el pas).
func test_mutant_dog_cannot_bite_through_closed_glass_door() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var player := Node3D.new()
	player.add_to_group("player")
	track(player)
	tree.root.add_child(player)
	player.global_position = Vector3(0.0, 0.0, 0.7)

	var door := StaticBody3D.new()
	track(door)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.0, 2.6, 0.12)
	shape.shape = box
	door.add_child(shape)
	door.position = Vector3(0.0, 1.3, 0.0)
	tree.root.add_child(door)

	var dog := MutantDog.new()
	dog.setup("Gos de prova", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.attack_range = 2.0
	dog.attack_cooldown = 1.0
	dog.aggro_needs_sight = false
	dog._perception.enter_combat(player.global_position)
	dog.position = Vector3(0.0, 0.0, -0.8)
	tree.root.add_child(dog)
	track(dog)
	for i in range(10):
		dog._physics_process(1.0 / 60.0)
	assert_false(dog.has_line_of_sight_to_player(),
		"La porta de vidre tancada ha de tallar la línia de visió del gos")
	assert_eq(dog._attack_timer, 0.0,
		"El gos no ha de mossegar el jugador a través de la porta de vidre")

	tree.root.remove_child(door)
	door.queue_free()
	dog._attack_timer = 0.0
	for i in range(3):
		dog._physics_process(1.0 / 60.0)
	assert_true(dog._attack_timer > 0.0,
		"Amb el pas lliure, el gos ha de poder mossegar el jugador")
	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	GameState.modal_open = previous_modal


func test_mutant_dogs_are_hostile_and_chase() -> void:
	var text := _read_text(DOG_SCRIPT)
	assert_contains(text, "extends Enemy", "Els gossos han de reutilitzar el sistema d'enemics")
	assert_contains(text, "_build_visuals", "Han de tenir silueta pròpia")
	var enemy := _read_text("res://scripts/enemy.gd")
	assert_contains(enemy, "chase_speed", "Els enemics han de poder perseguir")
	assert_contains(enemy, "aggro_range", "Els gossos han de tenir radi de percepció")
	var spawner := _read_text(DOG_SPAWNER)
	assert_contains(spawner, "gos_mutant", "Els gossos han de tenir un enemy_id propi")
	assert_contains(spawner, "chase_speed = DOG_CHASE_SPEED", "Els gossos han de perseguir el jugador")
	assert_contains(spawner, "\"clavegueram\"", "Hi ha d'haver gossos al clavegueram")
	assert_contains(spawner, "\"bunker\"", "Hi ha d'haver gossos al búnker")
	assert_contains(enemy, "ChaseNavigation", "Els enemics que persegueixen han de reutilitzar la navegació compartida")
	assert_contains(enemy, "_nav.update_stuck", "Un enemic encallat ha de rodejar o recular")


## Un gos darrere d'una paret o caixa ha de rodejar-la i arribar al jugador;
## abans es quedava empès contra l'obstacle indefinidament.
func test_mutant_dog_rounds_obstacles_without_getting_stuck() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3(0, 0, 0)

	# Paret ampla (4 m) entre el gos i el jugador: la ruta directa queda
	# tapada i cal rodejar-la per un costat.
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 2.0, 0.8)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 1, -3)
	tree.root.add_child(wall)

	var dog := MutantDog.new()
	track(dog)
	dog.setup("Gos de prova", 50.0, 1.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.aggro_range = 20.0
	dog.attack_range = 1.8
	tree.root.add_child(dog)
	# Aquesta prova comprova el rodeig un cop el gos ja ha detectat el jugador;
	# la detecció amb línia de visió es prova a `test_dog_line_of_sight_pursuit_and_separation`.
	dog.aggro_needs_sight = false
	dog.global_position = Vector3(0, 0, -6)

	var max_side := 0.0
	var clipped := false
	for i in range(900):  # 15 s de simulació
		dog._physics_process(1.0 / 60.0)
		var pos := dog.global_position
		max_side = maxf(max_side, absf(pos.x))
		if absf(pos.x) < 1.2 and pos.z > -3.3 and pos.z < -2.7:
			clipped = true
	var dist := Vector2(
		dog.global_position.x - player.global_position.x,
		dog.global_position.z - player.global_position.z
	).length()
	assert_false(clipped, "El gos no ha de travessar la paret")
	assert_true(max_side > 1.0, "El gos ha de desviar-se lateralment per rodejar la paret")
	assert_true(dist < 2.5, "El gos ha d'acabar a l'abast del jugador (dist %.2f)" % dist)

	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(wall)
	wall.queue_free()
	tree.root.remove_child(player)
	player.queue_free()


## El gos ha de pujar el graó de 0,30 m de la plataforma de les bombes (i les
## voreres de 0,22 m) quan el jugador hi és a sobre, en lloc de quedar-s'hi
## encallat contra el cantell.
func test_mutant_dog_climbs_pump_gallery_platform_step() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3(0, 0.30, 4.0)

	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(12.0, 0.4, 20.0)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	floor_body.position = Vector3(0, -0.2, 0)
	tree.root.add_child(floor_body)

	# Plataforma de la sala de bombes: 0,30 m de alt, cantell a Z = 2.
	var platform := StaticBody3D.new()
	var platform_shape := CollisionShape3D.new()
	var platform_box := BoxShape3D.new()
	platform_box.size = Vector3(8.0, 0.30, 6.0)
	platform_shape.shape = platform_box
	platform.add_child(platform_shape)
	platform.position = Vector3(0, 0.15, 5.0)
	tree.root.add_child(platform)

	var dog := MutantDog.new()
	track(dog)
	dog.setup("Gos de prova", 50.0, 1.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.aggro_range = 20.0
	dog.attack_range = 1.8
	tree.root.add_child(dog)
	dog.global_position = Vector3(0, 0, -2)
	dog.rotation.y = PI  # de cara al jugador

	for i in range(600):  # 10 s de simulació
		dog._physics_process(1.0 / 60.0)
	var dist := Vector2(
		dog.global_position.x - player.global_position.x,
		dog.global_position.z - player.global_position.z
	).length()
	assert_true(dog.global_position.y >= 0.25,
		"El gos ha de pujar la plataforma de 0,30 m (y=%.2f)" % dog.global_position.y)
	assert_true(dist < 2.5, "El gos ha d'arribar a l'abast del jugador a la plataforma (dist %.2f)" % dist)

	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(platform)
	platform.queue_free()
	tree.root.remove_child(floor_body)
	floor_body.queue_free()
	tree.root.remove_child(player)
	player.queue_free()


## Dos gossos han de pujar la plataforma encara que el jugador l'esperi just al
## cantell: abans s'aturaven a mossegar des de baix (distància horitzontal dins
## de l'abast) i es quedaven encallats contra el graó.
func test_mutant_dogs_climb_platform_when_player_waits_at_edge() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3(0.0, 0.30, 2.70)

	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(16.0, 0.4, 20.0)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	floor_body.position = Vector3(0, -0.2, 0)
	tree.root.add_child(floor_body)

	var platform := StaticBody3D.new()
	var platform_shape := CollisionShape3D.new()
	var platform_box := BoxShape3D.new()
	platform_box.size = Vector3(8.0, 0.30, 6.0)
	platform_shape.shape = platform_box
	platform.add_child(platform_shape)
	platform.position = Vector3(0, 0.15, 5.0)
	tree.root.add_child(platform)

	var dogs: Array[MutantDog] = []
	for i in range(2):
		var dog := MutantDog.new()
		track(dog)
		dog.setup("Gos de prova", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
		dog.chase_speed = 6.2
		dog.aggro_range = 20.0
		dog.attack_range = 1.8
		dog.aggro_needs_sight = false
		tree.root.add_child(dog)
		dog.global_position = Vector3(-0.7 + 1.4 * float(i), 0.0, 0.2 + 0.4 * float(i))
		dog.rotation.y = PI  # de cara al jugador
		dogs.append(dog)

	for i in range(420):  # 7 s de simulació
		for dog in dogs:
			dog._physics_process(1.0 / 60.0)
	for dog in dogs:
		assert_true(dog.global_position.y >= 0.25,
			"El gos ha de pujar la plataforma tot i el jugador al cantell (y=%.2f, z=%.2f)" % [
				dog.global_position.y, dog.global_position.z])
		var dist := Vector2(
			dog.global_position.x - player.global_position.x,
			dog.global_position.z - player.global_position.z
		).length()
		assert_true(dist < 2.0, "El gos ha d'arribar a prop del jugador a dalt (dist %.2f)" % dist)

	for dog in dogs:
		tree.root.remove_child(dog)
		dog.queue_free()
	tree.root.remove_child(platform)
	platform.queue_free()
	tree.root.remove_child(floor_body)
	floor_body.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	GameState.modal_open = previous_modal


## El gos ha de poder enfilar-se a la vorera de la galeria de bombes (0,22 m)
## amb el jugador a sobre ni que la seva càpsula li impedeixi arribar-hi: el
## collider del gos és més llarg que el radi del jugador.
func test_mutant_dog_climbs_gallery_walkway_with_player_capsule() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(16.0, 0.4, 20.0)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	floor_body.position = Vector3(0, -0.2, 0)
	tree.root.add_child(floor_body)

	# Vorera elevada 0,22 m al costat del canal (cantell a X = 1,60).
	var walkway := StaticBody3D.new()
	var walk_shape := CollisionShape3D.new()
	var walk_box := BoxShape3D.new()
	walk_box.size = Vector3(4.0, 0.22, 12.0)
	walk_shape.shape = walk_box
	walkway.add_child(walk_shape)
	walkway.position = Vector3(3.60, 0.11, 0.0)
	tree.root.add_child(walkway)

	# Jugador real amb càpsula (PhysicsBody) damunt la vorera.
	var player := StaticBody3D.new()
	player.add_to_group("player")
	var player_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.35
	capsule.height = 1.7
	player_shape.shape = capsule
	player_shape.position = Vector3(0.0, 0.85, 0.0)
	player.add_child(player_shape)
	tree.root.add_child(player)
	player.global_position = Vector3(2.55, 0.22, -1.0)

	var dog := MutantDog.new()
	track(dog)
	dog.setup("Gos de prova", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 6.2
	dog.aggro_range = 20.0
	dog.attack_range = 1.8
	dog.aggro_needs_sight = false
	tree.root.add_child(dog)
	dog.global_position = Vector3(0.8, 0.0, 0.5)

	for i in range(480):  # 8 s de simulació
		dog._physics_process(1.0 / 60.0)
	var dist := Vector2(
		dog.global_position.x - player.global_position.x,
		dog.global_position.z - player.global_position.z
	).length()
	assert_true(dog.global_position.y >= 0.18,
		"El gos ha de pujar la vorera de 0,22 m (y=%.2f, x=%.2f)" % [
			dog.global_position.y, dog.global_position.x])
	assert_true(dist < 2.2, "El gos ha d'arribar al jugador a la vorera (dist %.2f)" % dist)

	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	tree.root.remove_child(walkway)
	walkway.queue_free()
	tree.root.remove_child(floor_body)
	floor_body.queue_free()
	GameState.modal_open = previous_modal


## Pujar a una taula o a un cotxe no ha de fer intocable el jugador; una planta
## per sobre, sí.
func test_mutant_dog_bites_player_standing_on_furniture() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	for height in [0.8, 1.2, 3.0]:
		var floor_body := StaticBody3D.new()
		var floor_shape := CollisionShape3D.new()
		floor_shape.shape = BoxShape3D.new()
		(floor_shape.shape as BoxShape3D).size = Vector3(20.0, 0.4, 20.0)
		floor_body.add_child(floor_shape)
		floor_body.position = Vector3(0.0, -0.2, 0.0)
		tree.root.add_child(floor_body)
		var table := StaticBody3D.new()
		var table_shape := CollisionShape3D.new()
		table_shape.shape = BoxShape3D.new()
		(table_shape.shape as BoxShape3D).size = Vector3(1.0, height, 1.0)
		table.add_child(table_shape)
		table.position = Vector3(0.0, height * 0.5, 0.0)
		tree.root.add_child(table)
		var player := Node3D.new()
		player.add_to_group("player")
		tree.root.add_child(player)
		player.global_position = Vector3(0.0, height, 0.0)
		var dog := CountingDog.new()
		track(dog)
		dog.setup("Gos de prova", 50.0, 9.0, Attribute.VIOLENCIA, 0, 0)
		dog.chase_speed = 6.2
		dog.aggro_range = 20.0
		dog.attack_range = 1.8
		dog.aggro_needs_sight = false
		tree.root.add_child(dog)
		dog.global_position = Vector3(0.0, 0.0, 4.0)
		for i in range(600):
			dog._physics_process(1.0 / 60.0)
		if height < 2.0:
			assert_gt(dog.bites, 2, "A %.1f m d'alçada el gos ha de mossegar" % height)
		else:
			assert_eq(dog.bites, 0, "A %.1f m el gos no hi arriba" % height)
		for node in [dog, player, table, floor_body]:
			tree.root.remove_child(node)
			node.queue_free()
	GameState.modal_open = previous_modal


## El bigoti de pujada ha de trobar la cara de la plataforma quan el gos hi
## arriba en diagonal (més enllà dels 0,86 m de l'antic abast) i deixar-lo a
## dalt, no just al cantell.
func test_mutant_dog_step_probe_reaches_diagonal_platform_lip() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var platform := StaticBody3D.new()
	var platform_shape := CollisionShape3D.new()
	var platform_box := BoxShape3D.new()
	platform_box.size = Vector3(8.0, 0.30, 6.0)
	platform_shape.shape = platform_box
	platform.add_child(platform_shape)
	platform.position = Vector3(0, 0.15, 5.0)
	tree.root.add_child(platform)

	var dog := MutantDog.new()
	track(dog)
	dog.setup("Gos de prova", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	tree.root.add_child(dog)
	dog.global_position = Vector3(-0.74, 0.0, 1.16)
	var diagonal := Vector3(0.74, 0.0, 2.93).normalized()
	var stepped: bool = dog._try_step_up(diagonal)
	assert_true(stepped, "El bigoti de pujada ha de detectar el cantell en diagonal")
	assert_true(dog.global_position.y >= 0.25,
		"El gos ha de quedar-se a dalt de la plataforma (y=%.2f)" % dog.global_position.y)

	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(platform)
	platform.queue_free()


## Si el cos no avança (cantonada), el temporitzador d'encallament ha de
## disparar un rodeig i, després de diversos intents, una reculada.
func test_mutant_dog_detour_when_wedged() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dog := MutantDog.new()
	track(dog)
	tree.root.add_child(dog)
	dog.global_position = Vector3.ZERO
	dog._sync_nav()
	var desired := Vector3(0, 0, 1)
	for i in range(40):  # més de STUCK_TIME a 60 Hz
		dog._nav.update_stuck(1.0 / 60.0, Vector3.ZERO, desired * 3.2)
	assert_true(dog._nav.detour_timer > 0.0, "Encallat ha d'engegar un rodeig")
	var angle := rad_to_deg(absf(desired.angle_to(dog._nav.detour_dir)))
	assert_true(angle > 50.0 and angle < 120.0, "El rodeig ha de ser lateral (angle %.0f)" % angle)
	# Tres intents seguits sense sortir: reculada (direcció oposada).
	dog._nav.detour_attempts = 2
	dog._nav.start_detour(desired)
	angle = rad_to_deg(absf(desired.angle_to(dog._nav.detour_dir)))
	assert_true(angle > 120.0, "Després de diversos rodeigs ha de recular (angle %.0f)" % angle)
	tree.root.remove_child(dog)
	dog.queue_free()


func test_alcalde_npc_combat_is_wired() -> void:
	var npc := _read_text(NPC_SCRIPT)
	assert_contains(npc, "combat_requested", "L'NPC ha d'escoltar l'ordre de combat del diàleg")
	assert_contains(npc, "func make_hostile", "L'NPC ha de poder tornar-se hostil")
	assert_contains(npc, "func take_damage", "L'NPC ha de rebre mal")
	assert_contains(npc, "_hostility.hostile_tick", "L'NPC ha de perseguir i atacar el jugador")
	assert_contains(npc, "ChaseNavigation", "Un NPC hostil ha de rodejar obstacles com els enemics")
	var player := _read_text(PLAYER_SCRIPT)
	assert_contains(player, "has_method(\"take_damage\")", "El jugador ha de poder fer mal a NPCs hostils")
	var dialogue := _read_text("res://dialogues/alcalde.json")
	assert_contains(dialogue, "\"action\": \"combat\"", "L'opció d'atacar ha de demanar combat")


func test_bunker_map_matches_scene() -> void:
	assert_eq(MapScreen.map_id_for_scene(BUNKER_SCENE), "bunker")
	var rooms := MapScreen.rooms_in_map("bunker")
	assert_false(rooms.is_empty(), "El búnker ha de tenir zones al mapa")
	var names: Array = []
	for r in rooms:
		names.append(String(r.name))
	for expected in ["Túnel de ventilació", "Vestíbul de seguretat", "Passadís de control",
			"Sala de control", "Magatzem", "Sala de generadors"]:
		assert_true(names.has(expected), "Falta la zona '%s' al mapa del búnker" % expected)


func test_bunker_arrivals_are_declared() -> void:
	assert_eq(SceneTransitions.arrival(&"bunker_from_clavegueram").get("scene"), "bunker",
		"Falta l'arribada al búnker")
	assert_eq(SceneTransitions.arrival(&"clavegueram_from_bunker").get("scene"), "clavegueram",
		"Falta la tornada al clavegueram")


func test_dead_dogs_persist_between_scene_visits() -> void:
	var gs := _read_text("res://scripts/game_state.gd")
	assert_contains(gs, "dead_enemies", "GameState ha de guardar els enemics morts")
	assert_contains(gs, "mark_enemy_dead", "Cal poder marcar un enemic com a mort")
	assert_contains(gs, "get_dead_enemy", "Cal poder recuperar la posició del cadàver")
	var enemy := _read_text("res://scripts/enemy.gd")
	assert_contains(enemy, "persistent_id", "Els enemics persistents han de tenir id")
	assert_contains(enemy, "_persist_death", "En morir cal desar la posició")
	assert_contains(enemy, "become_corpse", "Cal poder reconstruir el cadàver")
	var spawner := _read_text(DOG_SPAWNER)
	assert_contains(spawner, "get_dead_enemy", "El spawner ha de consultar els gossos morts")
	assert_contains(spawner, "_spawn_corpse", "El spawner ha de recrear el cadàver")
	assert_contains(spawner, "spawn_as_corpse", "El cadàver s'ha de crear sense IA")


func test_enemy_health_bar_has_two_clear_layers() -> void:
	var enemy := _read_text("res://scripts/enemy.gd")
	assert_contains(enemy, "_bar_back", "Cal la capa de fons de la barra")
	assert_contains(enemy, "_bar_fill", "Cal la capa daurada de la barra")
	assert_contains(enemy, "Color(0.06, 0.06, 0.07, 1.0)", "El fons ha de ser opac per no barrejar colors")
	assert_contains(enemy, "m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED", "Les capes de la barra han de ser opaques")
	assert_contains(enemy, "_bar_fill.position.z = -0.012", "El farciment ha d'anar per davant per evitar z-fighting")
