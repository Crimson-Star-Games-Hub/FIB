extends McpTestSuite
## Proves dels dos tipus d'NPC d'El Raso (únics amb nom i diàleg propi vs.
## genèrics «Habitant del Raso»), l'aspecte aleatori post-apocalíptic, la
## presència a l'església només a les hores de pregària, la rutina de nit a
## les cases genèriques i la retirada del rètol IGLESIA DE EL RASO.

const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const ESGLESIA_SPAWNER := "res://scripts/esglesia_spawner.gd"
const RASO_WORLD := "res://scripts/raso_world.gd"
const CommunityScript := preload("res://scripts/raso_community.gd")


## NPC lleuger per a les proves: no carrega models, prompt ni àrea de detecció.
class ScheduleNPC:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass


var _old_time := 12.0
var _old_day := 1
## Distància mínima entre els punts d'aturada de dos veïns, en metres.
const MIN_SPOT_DISTANCE := 1.0


func suite_name() -> String:
	return "raso_habitants"


func setup() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		_old_time = float(clock.get("time_of_day"))
		_old_day = int(clock.get("day"))
		clock.set_time(12.0)


func teardown() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		clock.set("day", _old_day)
		clock.set_time(_old_time)


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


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


func test_generic_habitant_profile_is_stable_random_and_post_apocalyptic() -> void:
	var a := CharacterStyleLibrary.habitant_profile(4201)
	var b := CharacterStyleLibrary.habitant_profile(4201)
	assert_eq(a, b, "El mateix habitant ha de tenir el mateix aspecte sempre")
	assert_false(a.keys().is_empty(), "El perfil genèric ha de tenir camps")

	var genders := {}
	var hairstyles := {}
	var skins := {}
	var skin_counts := {}
	var tops := {}
	var bottoms := {}
	for seed in range(100, 260):
		var p := CharacterStyleLibrary.habitant_profile(seed)
		var gender: StringName = p["gender"]
		var skin := int(p["skin_tone"])
		var hair := int(p["hair_style"])
		var top: StringName = p["top"]
		var bottom: StringName = p["bottom"]
		assert_true(gender == CharacterStyleLibrary.GENDER_MALE
			or gender == CharacterStyleLibrary.GENDER_FEMALE,
			"El gènere ha de ser home o dona")
		assert_true(CharacterStyleLibrary.allowed_hair_styles(gender).has(hair),
			"El pentinat ha de correspondre al gènere")
		if gender == CharacterStyleLibrary.GENDER_FEMALE:
			assert_eq(int(p["beard_style"]), CharacterStyleLibrary.BEARD_NONE,
				"Les dones genèriques no han de tenir barba")
		assert_true(skin >= 0 and skin < CharacterMaterialLibrary.SKIN_TONES.size(),
			"El to de pell ha d'existir")
		assert_true(ClothingLibrary.POST_APOCALYPTIC_TOPS.has(top),
			"La peça de dalt ha de ser de la pool post-apocalíptica")
		assert_true((ClothingLibrary.POST_APOCALYPTIC_BOTTOMS + ClothingLibrary.FEMALE_BOTTOMS).has(bottom),
			"La peça de baix ha de ser de la pool post-apocalíptica")
		assert_true(ClothingLibrary.is_clothing(top) and ClothingLibrary.is_clothing(bottom),
			"La roba genèrica ha d'existir a l'ItemDB")
		genders[gender] = true
		hairstyles[hair] = true
		skins[skin] = true
		skin_counts[skin] = int(skin_counts.get(skin, 0)) + 1
		tops[top] = true
		bottoms[bottom] = true
	assert_true(genders.size() >= 2, "El gènere dels habitants ha de variar")
	assert_true(hairstyles.size() >= 4, "Els pentinats dels habitants han de variar")
	assert_true(skins.size() >= 3, "Els tons de pell dels habitants han de variar")
	assert_true(tops.size() >= 3, "La roba de dalt ha de variar entre la pool")
	assert_true(bottoms.size() >= 3, "La roba de baix ha de variar entre la pool")
	assert_true(int(skin_counts.get(0, 0)) > int(skin_counts.get(1, 0)),
		"El to de pell blanc (0) ha de ser el més comú")
	for tone in skin_counts:
		if int(tone) != 0:
			assert_true(int(skin_counts[0]) > int(skin_counts[tone]),
				"Cap altre to de pell no pot superar el blanc (0)")


func test_clothing_pool_has_no_military_doctor_or_clean_clothes() -> void:
	var tops := ClothingLibrary.POST_APOCALYPTIC_TOPS
	var bottoms := ClothingLibrary.POST_APOCALYPTIC_BOTTOMS
	assert_true(tops.size() >= 4 and bottoms.size() >= 4,
		"La pool post-apocalíptica ha de tenir prou varietat")
	var forbidden: Array[StringName] = [
		&"jaqueta_militar", &"pantalons_militars", &"bata_metge", &"jaqueta_cuir_blava",
		&"camiseta_blanca", &"camisa_grisa", &"camisa_blava", &"jersei_teal",
		&"pantalons_grisos", &"pantalons_negres", &"texans_blaus", &"pantalons_curts_blaus",
	]
	for id in tops:
		assert_eq(ClothingLibrary.slot_for(id), ClothingLibrary.SLOT_TOP,
			"%s ha de ser una peça de dalt" % id)
		assert_false(ClothingLibrary.RESTRICTED_ITEMS.has(id),
			"%s no pot ser roba restringida" % id)
		assert_false(forbidden.has(id),
			"%s no pot ser roba militar, de metge ni neta" % id)
	for id in bottoms:
		assert_eq(ClothingLibrary.slot_for(id), ClothingLibrary.SLOT_BOTTOM,
			"%s ha de ser una peça de baix" % id)
		assert_false(ClothingLibrary.RESTRICTED_ITEMS.has(id),
			"%s no pot ser roba restringida" % id)
		assert_false(forbidden.has(id),
			"%s no pot ser roba militar, de metge ni neta" % id)


func test_prayer_hours_and_community_roster() -> void:
	assert_eq(CommunityScript.GENERIC_NAME, "Habitant del Raso",
		"Els genèrics s'han de dir tots Habitant del Raso")
	assert_false(CommunityScript.PRAYER_PERIODS.is_empty(),
		"Hi ha d'haver hores de pregària concretes")
	assert_true(CommunityScript.is_prayer_hour(9.5), "Al matí hi ha d'haver pregària")
	assert_true(CommunityScript.is_prayer_hour(19.0), "Al vespre hi ha d'haver pregària")
	assert_false(CommunityScript.is_prayer_hour(12.0), "Al migdia no toca pregària")
	assert_false(CommunityScript.is_prayer_hour(22.0), "De nit no toca pregària")
	assert_false(CommunityScript.is_prayer_hour(3.0), "De matinada no toca pregària")

	var church := CommunityScript.church_habitants()
	var never := CommunityScript.never_church_habitants()
	assert_true(church.size() >= 4, "Hi ha d'haver habitants que vagin a l'església")
	assert_true(never.size() >= 1,
		"Hi ha d'haver algun habitant genèric que no vagi mai a l'església")
	for raw in never:
		var cfg: Dictionary = raw as Dictionary
		assert_false(bool(cfg.get("goes_to_church", true)),
			"L'habitant que no va a l'església no pot tenir goes_to_church")
		assert_true(not cfg.has("seat"), "L'habitant que no va a l'església no ha de tenir seient")
		assert_true((cfg.get("route", []) as Array).size() >= 3,
			"L'habitant que no va a l'església ha de donar voltes pel Raso")

	var used_homes := {}
	var used_seeds := {}
	for raw in CommunityScript.HABITANTS:
		var cfg: Dictionary = raw as Dictionary
		var home_key: StringName = cfg.get("home", &"")
		assert_true(HouseRegistry.GENERIC_HOMES.has(home_key),
			"La casa genèrica '%s' ha d'existir" % home_key)
		assert_false(used_homes.has(home_key),
			"Cada habitant genèric ha de tenir una casa pròpia (%s)" % home_key)
		used_homes[home_key] = true
		assert_true(HouseRegistry.generic_home(home_key) is Vector3,
			"La casa '%s' ha de tenir un punt per dormir" % home_key)
		var seed_value := int(cfg.get("seed", 0))
		assert_false(used_seeds.has(seed_value),
			"Cada habitant genèric ha de tenir una llavor pròpia")
		used_seeds[seed_value] = true
		var spawn: Vector3 = cfg.get("spawn", Vector3.ZERO)
		assert_true(absf(spawn.x) <= 78.0 and spawn.z >= -90.0 and spawn.z <= 100.0,
			"L'habitant ha d'aparèixer dins del poble")
		assert_true((cfg.get("route", []) as Array).size() >= 2,
			"L'habitant ha de tenir una ruta de passeig")
	assert_true(used_homes.size() >= church.size() + never.size(),
		"Cal una casa genèrica per a cada habitant")

	var visitors := CommunityScript.unique_church_visitors()
	var pilar := false
	for raw in visitors:
		var v: Dictionary = raw as Dictionary
		if String(v.get("name", "")) == "Pilar":
			pilar = true
			assert_eq(String(v.get("dialogue_id", "")), "pilar",
				"La Pilar ha de conservar el seu diàleg únic")
	assert_true(pilar, "La Pilar ha de ser un dels NPC únics que van a l'església")
	assert_true(FileAccess.file_exists("res://dialogues/pilar.json"),
		"Falta el diàleg únic de la Pilar")
	assert_true(FileAccess.file_exists("res://dialogues/habitant_raso.json"),
		"Falta el diàleg genèric de l'Habitant del Raso")
	var hab_text := _dialogue_text("res://dialogues/habitant_raso.json")
	assert_true(not hab_text.is_empty(), "El diàleg de l'Habitant del Raso ha de tenir text")


func test_spawners_share_generic_identity_and_pilar_schedule() -> void:
	var raso_text := _read_text(RASO_SPAWNER)
	var church_text := _read_text(ESGLESIA_SPAWNER)
	assert_contains(raso_text, "CommunityScript.HABITANTS",
		"El Raso ha de crear els habitants genèrics del registre central")
	var spawner: Node = (load(RASO_SPAWNER) as GDScript).new()
	for sheet in spawner.call("full_roster"):
		if String(sheet["display_name"]) != CommunityScript.GENERIC_NAME:
			continue
		assert_true(HouseRegistry.generic_home(StringName(sheet["home"])) is Vector3,
			"%s ha de dormir a una casa genèrica" % sheet["id"])
		assert_false((sheet["style_profile"] as Dictionary).is_empty(),
			"%s ha de tenir aspecte aleatori estable" % sheet["id"])
	spawner.free()
	assert_contains(raso_text, "absence_hours",
		"Els habitants que van a l'església han de desaparèixer del Raso a les hores de pregària")
	assert_contains(church_text, "CommunityScript.church_habitants",
		"L'església ha de crear els mateixos habitants genèrics")
	assert_contains(church_text, "CommunityScript.unique_church_visitors",
		"L'església ha d'incloure els visitants únics com la Pilar")
	assert_contains(church_text, "presence_hours",
		"Els fidels només han de ser a l'església a les hores de pregària")

	var script = load(RASO_SPAWNER)
	assert_true(script != null, "raso_npc_spawner.gd ha de carregar")
	if script != null:
		var pilar: Dictionary = _sheets(RASO_SPAWNER)["Pilar"]
		assert_false((pilar.get("absence_hours", []) as Array).is_empty(),
			"La Pilar ha de ser fora del carrer mentre resa")
		assert_eq(String(pilar["dialogue_id"]), "pilar", "La Pilar del Raso ha de tenir el diàleg únic")
		assert_true(CommunityScript.unique_name_visits_church("Pilar"),
			"La Pilar ha de quedar marcada com a visitant de l'església")


func test_generic_houses_exist_and_extra_house_is_built() -> void:
	var homes := HouseRegistry.GENERIC_HOMES
	assert_true(homes.size() >= CommunityScript.HABITANTS.size(),
		"Hi ha d'haver prou cases genèriques per a tots els habitants")
	var built := false
	for plot in RasoHouses.PLOTS:
		built = built or plot[0] == HouseRegistry.EXTRA_GENERIC_HOUSE["center"]
	assert_true(built, "La casa genèrica nova s'ha de construir a El Raso")
	var extra: Dictionary = HouseRegistry.EXTRA_GENERIC_HOUSE
	var center: Vector3 = extra.get("center", Vector3.ZERO)
	var home: Vector3 = homes.get(&"sud_lluny", Vector3.ZERO)
	assert_true(absf(center.x - (-42.0)) < 0.01 and absf(center.z - 57.0) < 0.01,
		"La casa nova ha de ser al barri sud, a (-42, 57)")
	assert_true(home.distance_to(Vector3(center.x, home.y, center.z)) < 6.0,
		"El llit de l'habitant ha de ser a la porta de la casa nova")

	var south_room := {}
	for room in MapScreen.rooms_in_map("raso"):
		if String(room.get("name", "")) == "Barri de cases (sud)":
			south_room = room
			break
	assert_false(south_room.is_empty(), "Falta el barri sud al mapa d'El Raso")
	if not south_room.is_empty():
		assert_true(float(south_room.get("x0", 0.0)) <= center.x
			and float(south_room.get("x1", 0.0)) >= center.x,
			"El mapa ha de cobrir la casa nova del barri sud")


## Dos veïns no poden tenir assignat el mateix punt a la mateixa hora: es
## quedarien l'un dins de l'altre. Compta tots els punts d'aturada de la ruta.
func test_neighbours_never_share_a_spot_at_the_same_hour() -> void:
	var sheets := _sheets(RASO_SPAWNER)
	var people: Array = []
	for npc_name in ["Joaquín", "Toño", "Sargento"]:
		people.append({"id": npc_name, "schedule": (sheets[npc_name] as Dictionary)["schedule"]})
	people.append_array(CommunityScript.HABITANTS)
	for half_hour in range(48):
		var hour := half_hour * 0.5
		var taken: Array = []
		for person in people:
			var band := CommunityScript.band_at_hour(person["schedule"], hour)
			for spot in band.get("route", []):
				for other in taken:
					if String(other[0]) != String(person["id"]):
						assert_gt((other[1] as Vector3).distance_to(spot), MIN_SPOT_DISTANCE,
							"%s i %s comparteixen lloc a les %.1f" % [other[0], person["id"], hour])
				taken.append([person["id"], spot])


func test_npc_presence_schedule_hides_and_shows() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	var npc := ScheduleNPC.new()
	track(npc)
	npc.presence_hours = CommunityScript.PRAYER_PERIODS.duplicate(true)
	npc.patrol_route = [Vector3.ZERO]
	npc.position = Vector3(50.0, 0.0, 50.0)
	tree.root.add_child(npc)
	npc.global_position = Vector3(50.0, 0.0, 50.0)
	assert_true(npc.is_away(), "Fora de les hores de pregària l'NPC és fora de l'escena")
	assert_false(npc.visible, "L'NPC absent no s'ha de veure")
	assert_eq(npc.collision_layer, 0, "L'NPC absent no ha de tenir col·lisió")
	assert_false(npc.is_sleeping(), "Ser fora de l'escena no és estar dormint")
	assert_false(npc.is_available_for_chatter(),
		"Un NPC absent no pot participar en converses ambientals")

	clock.set_time(9.5)
	assert_false(npc.is_away(), "A l'hora de pregària l'NPC ha de ser a l'escena")
	assert_true(npc.visible, "A l'hora de pregària l'NPC s'ha de veure")
	assert_eq(npc.collision_layer, 1, "En tornar ha de recuperar la col·lisió")
	assert_true(npc.is_available_for_chatter(), "En tornar pot tornar a conversar")

	clock.set_time(12.0)
	assert_true(npc.is_away(), "En acabar la pregària ha de desaparèixer de l'escena")
	clock.set_time(19.0)
	assert_false(npc.is_away(), "Al vespre ha de tornar a aparèixer")
	clock.set_time(20.0)
	assert_true(npc.is_away(), "A les 20:00 s'acaba la pregària")
	tree.root.remove_child(npc)
	npc.queue_free()


func test_npc_absent_from_raso_at_prayer_then_goes_home_at_night() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	var npc := ScheduleNPC.new()
	track(npc)
	npc.absence_hours = CommunityScript.PRAYER_PERIODS.duplicate(true)
	npc.home_position = Vector3(0.0, 0.0, 3.0)
	npc.sleeps_at_night = true
	npc.patrol_route = [Vector3(0.0, 0.0, 0.0)]
	npc.patrol_speed = 1.0
	tree.root.add_child(npc)
	npc.global_position = Vector3(0.0, 0.0, 0.0)
	assert_false(npc.is_away(), "Al migdia l'habitant ha de ser al carrer")
	assert_true(npc.visible, "Al migdia l'habitant s'ha de veure")

	clock.set_time(9.5)
	assert_true(npc.is_away(), "A l'hora de pregària ha de ser a l'església, no al Raso")
	assert_false(npc.visible, "A l'església no s'ha de veure al carrer")

	clock.set_time(12.0)
	assert_false(npc.is_away(), "En acabar la pregària torna al carrer")
	assert_true(npc.visible, "En tornar al carrer s'ha de veure")

	clock.set_time(22.0)
	assert_true(npc.is_going_home() or npc.is_sleeping(),
		"En fer-se fosc ha d'anar a dormir a casa seva")
	for i in range(360):
		npc._physics_process(1.0 / 60.0)
	assert_true(npc.is_sleeping(), "En arribar a casa ha de quedar-se dormint")
	assert_false(npc.visible, "Dormint no s'ha de veure")
	var home_dist := Vector2(npc.global_position.x, npc.global_position.z).distance_to(
		Vector2(0.0, 3.0))
	assert_true(home_dist < 0.2, "Ha de dormir a la porta de casa seva")

	clock.set_time(12.0)
	assert_false(npc.is_sleeping(), "De matí ha de despertar")
	assert_true(npc.visible, "De matí ha de tornar a ser al carrer")
	tree.root.remove_child(npc)
	npc.queue_free()


func test_never_church_habitant_stays_in_raso_all_day() -> void:
	var never := CommunityScript.never_church_habitants()
	assert_false(never.is_empty(), "Falta un habitant que no vagi mai a l'església")
	var cfg: Dictionary = never[0] as Dictionary
	assert_false(bool(cfg.get("goes_to_church", false)),
		"L'habitant no ha de tenir horari d'església")
	# El seu nom no ha d'aparèixer a l'església.
	var esglesia := _read_text(ESGLESIA_SPAWNER)
	var habitant_id := String(cfg.get("id", ""))
	assert_false(esglesia.contains(habitant_id),
		"L'habitant que no va a l'església no ha d'aparèixer al seu spawner")


func test_npc_applies_generic_style_profile() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var profile := {}
	for seed in range(1, 60):
		var p := CharacterStyleLibrary.habitant_profile(seed)
		if p["gender"] == CharacterStyleLibrary.GENDER_FEMALE:
			profile = p
			break
	assert_false(profile.is_empty(), "Hi ha d'haver perfils femenins genèrics")
	if profile.is_empty():
		return
	var npc := NPC.new()
	track(npc)
	npc.display_name = CommunityScript.GENERIC_NAME
	npc.model_id = CommunityScript.GENERIC_MODEL
	npc.dialogue_id = CommunityScript.GENERIC_DIALOGUE
	npc.style_profile = profile
	npc.position = Vector3(40.0, 0.0, 40.0)
	tree.root.add_child(npc)
	assert_true(npc._character != null, "L'habitant genèric ha de tenir personatge modular")
	if npc._character != null:
		assert_eq(npc._character.gender, profile["gender"],
			"El cos base ha de seguir el gènere del perfil genèric")
		assert_eq(npc.top_item, profile["top"],
			"La peça de dalt ha de sortir del perfil genèric")
		assert_eq(npc.bottom_item, profile["bottom"],
			"La peça de baix ha de sortir del perfil genèric")
		assert_eq(npc._character.skin_tone, int(profile["skin_tone"]),
			"El to de pell ha de sortir del perfil genèric")
	tree.root.remove_child(npc)
	npc.queue_free()

## Fitxes que crea un spawner, indexades pel nom visible.
func _sheets(path: String) -> Dictionary:
	var spawner: Node = (load(path) as GDScript).new()
	var out := {}
	for sheet in spawner.call("full_roster"):
		out[String(sheet["display_name"])] = sheet
	spawner.free()
	return out


# --- Bancs de la plaça ----------------------------------------------------------

const SeatScript := preload("res://scripts/npc_seat.gd")
const FOUNTAIN := Vector3(0.0, 0.11, -4.0)
const TICK := 1.0 / 60.0


## Els veïns que seuen a la plaça han de mirar cap a la font.
func test_plaza_benches_face_the_fountain() -> void:
	var found := 0
	for person in CommunityScript.HABITANTS:
		for band in person["schedule"]:
			if not bool(band.get("bench", false)):
				continue
			found += 1
			var to := (FOUNTAIN - (band["position"] as Vector3)).normalized()
			assert_gt(SeatScript.forward(float(band["yaw"])).dot(to), 0.95,
				"%s ha de seure encarat a la font" % person["id"])
	assert_eq(found, 3, "Hi ha tres veïns amb banc a la plaça")


## Venint del darrere, el camí voreja el banc i hi entra pel davant.
func test_bench_is_reached_from_the_front() -> void:
	var points := SeatScript.points_around(Vector3.ZERO, 0.0, Vector3(1.0, 0.0, 8.0))
	assert_eq(points.size(), 3)
	assert_true(points[0].z < 0.0, "L'últim punt és davant del banc (-Z)")
	assert_true(points[1].x > 1.3 and points[2].x > 1.3, "Ha de vorejar-lo per fora")
	assert_true(points[2].z > 0.0)
	assert_eq(SeatScript.points_around(Vector3.ZERO, 0.0, Vector3(0.0, 0.0, -8.0)).size(), 1,
		"Venint del davant no cal vorejar res")


func test_neighbour_sits_facing_out_and_stands_up_in_front() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(18.0)
	var npc := NPC.new()
	track(npc)
	npc.model_id = &"raso_veina"
	npc.sleeps_at_night = false
	npc.schedule = [{"hours": [[17.0, 20.0]], "position": Vector3(200.0, 0.0, 200.0),
		"yaw": PI * 0.5, "route": [Vector3(200.0, 0.0, 200.0)], "pose": &"sit", "bench": true}]
	npc.position = Vector3(200.0, 0.0, 190.0)
	tree.root.add_child(npc)
	assert_true(npc._seat.is_seated(), "Si l'escena s'obre en aquesta franja, ja seu")
	assert_true(absf(npc.rotation.y - PI * 0.5) < 0.01)
	assert_true(npc._animator.pose_vertical_offset() < -0.4,
		"Hi apareix ja assegut, sense fer la transició")
	for i in range(120):
		npc._physics_process(TICK)
	assert_true(npc._seat.is_seated(), "Res no l'ha de fer aixecar")
	assert_true(Vector2(npc.global_position.x - 200.0, npc.global_position.z - 200.0).length() < 0.01,
		"Assegut no es mou del banc")
	var skeleton := npc.modular_character().skeleton()
	assert_true(absf(_bone_height(skeleton, "pelvis") - SeatScript.HIP_HEIGHT) < 0.05,
		"El maluc ha de reposar sobre el llistó del banc")
	var knee := _bone_height(skeleton, "calf_l")
	assert_gt(knee - _bone_height(skeleton, "foot_l"), 0.3,
		"Les cames han de penjar, no quedar plegades sota les cuixes")
	var height := npc.global_position.y
	npc._seat.start_seated(Vector3(200.0, 0.0, 200.0), PI * 0.5)
	assert_true(absf(npc.global_position.y - height) < 0.03, "Tornar a seure no l'ha d'enfonsar")
	npc.make_hostile()
	for i in range(60):
		npc._physics_process(TICK)
	assert_false(npc._seat.is_in_control(), "Un ensurt l'ha de fer aixecar")
	assert_true(npc.global_position.x < 199.5, "S'aixeca pel davant del banc")
	npc.queue_free()


func _bone_height(skeleton: Skeleton3D, bone: String) -> float:
	return (skeleton.global_transform
		* skeleton.get_bone_global_pose(skeleton.find_bone(bone)).origin).y
