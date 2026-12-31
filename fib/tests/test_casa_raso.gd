@tool
extends McpTestSuite
## Tests de les **cases dels veïns de El Raso**: registre central, portes amb
## propietari, estat de casa barrada, testimonis, diàlegs d'intrusió i mapa de
## l'interior reutilitzable.

const HOUSE_REGISTRY := "res://scripts/house_registry.gd"
const HOUSE_DOOR := "res://scripts/house_door.gd"
const CASA_SCENE := "res://scenes/casa_raso.tscn"
const CASA_WORLD := "res://scripts/casa_raso_world.gd"
const CASA_PROPS := "res://scripts/casa_raso_props.gd"
const CASA_LAYOUT := "res://scripts/casa_raso_layout.gd"
const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const SCENE_TRANSITIONS := "res://scripts/scene_transitions.gd"


func suite_name() -> String:
	return "casa_raso"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func _parsed(path: String) -> Dictionary:
	var raw: Variant = JSON.parse_string(_read_text(path))
	return raw as Dictionary if raw is Dictionary else {}


func test_registry_has_six_owned_houses() -> void:
	assert_true(ResourceLoader.exists(HOUSE_REGISTRY), "Ha d'existir house_registry.gd")
	var ids: Array = HouseRegistry.house_ids()
	assert_eq(ids.size(), 6, "Hi ha d'haver sis cases amb propietari")
	var owners: Dictionary = {}
	for raw_id in ids:
		var id := StringName(String(raw_id))
		var house := HouseRegistry.get_house(id)
		assert_false(house.is_empty(), "La casa '%s' ha de tenir dades" % id)
		var owner := HouseRegistry.owner_name(id)
		assert_true(not owner.is_empty(), "La casa '%s' ha de tenir propietari" % id)
		assert_false(owners.has(owner), "El propietari '%s' no pot tenir dues cases" % owner)
		owners[owner] = true
		assert_true(NPC.MODELS.has(String(house.get("owner_model", ""))),
			"Falta el model del propietari de '%s' a NPC.MODELS" % id)
		var dialogue := "res://dialogues/%s.json" % String(house.get("owner_dialogue", ""))
		assert_true(FileAccess.file_exists(dialogue),
			"Falta el diàleg del propietari de '%s'" % id)
		assert_true(not HouseRegistry.interior_title(id).is_empty(),
			"La casa '%s' ha de tenir títol" % id)
		assert_true(not HouseRegistry.map_name(id).is_empty(),
			"La casa '%s' ha de tenir nom de mapa" % id)
		var home: Variant = HouseRegistry.home_door(id)
		assert_true(home is Vector3,
			"La casa '%s' ha de tenir una porta on anar a dormir" % id)


func test_owned_doors_are_inside_the_village() -> void:
	var ids: Array = HouseRegistry.house_ids()
	for raw_id in ids:
		var id := StringName(String(raw_id))
		var house := HouseRegistry.get_house(id)
		var door: Vector3 = house.get("door", Vector3.ZERO)
		var outside: Vector3 = house.get("outside", Vector3.ZERO)
		var home: Vector3 = house.get("home", Vector3.ZERO)
		assert_true(absf(door.x) <= 78.0 and door.z >= -90.0 and door.z <= 100.0,
			"La porta de '%s' ha de quedar dins del poble" % id)
		assert_true(absf(outside.x) <= 78.0 and outside.z >= -90.0 and outside.z <= 100.0,
			"La sortida de '%s' ha de quedar dins del poble" % id)
		# La sortida i el punt de dormir són a prop de la porta, a l'exterior.
		var flat := Vector2(outside.x - door.x, outside.z - door.z)
		assert_true(flat.length() > 0.2 and flat.length() < 1.5,
			"La sortida de '%s' ha de ser just fora de la porta" % id)
		var home_flat := Vector2(home.x - door.x, home.z - door.z)
		assert_true(home_flat.length() < 1.5,
			"El llit de l'NPC de '%s' ha de ser a la porta" % id)


func test_spawner_homes_point_at_registry_doors() -> void:
	var script = load(RASO_SPAWNER)
	assert_true(script != null, "raso_npc_spawner.gd ha de carregar")
	if script == null:
		return
	var sheets := _sheets(RASO_SPAWNER)
	var homes := {}
	for npc_name in sheets:
		var home := StringName((sheets[npc_name] as Dictionary).get("home", &""))
		if HouseRegistry.has_house(home):
			homes[npc_name] = home
	assert_eq(homes.size(), HouseRegistry.house_ids().size(),
		"Cada casa amb propietari ha de tenir un veí assignat")
	for npc_name in homes:
		var id: StringName = homes[npc_name]
		assert_true(HouseRegistry.has_house(id),
			"El veí '%s' ha d'apuntar a una casa del registre" % npc_name)

	for id in HouseRegistry.house_ids():
		assert_true(homes.values().has(id), "La casa '%s' ha de tenir propietari al carrer" % id)


func test_exterior_builds_owned_house_doors() -> void:
	# Les cases de l'exterior es construeixen a `raso_houses.gd`.
	var text := _read_text("res://scripts/raso_houses.gd")
	assert_contains(text, "HOUSE_DOOR_SCRIPT", "El món ha de fer servir portes amb propietari")
	assert_contains(text, "HOUSE_DOOR_SCRIPT.new()", "Les cases dels veïns han de tenir porta funcional")
	assert_contains(text, "_owned_door", "Hi ha d'haver un constructor de porta de casa")
	assert_contains(text, "HouseRegistry.get_house", "El món ha de llegir el registre de cases")
	assert_contains(text, "SceneTransitions.scene_path(\"casa_raso\")",
		"La porta ha de carregar l'escena reutilitzable")
	assert_contains(text, "_sealed_door",
		"Les cases sense interior han de tenir la porta tapiada amb taulons")
	assert_false(text.contains("interior encara no"),
		"No hi ha d'haver cap missatge emergent d'interior no accessible")
	assert_false(text.contains("_door_placeholder"),
		"Les cases sense interior ja no fan servir portes placeholder")
	assert_true(not text.contains("spec.get(\"plate\""),
		"Les cases dels veïns no han de portar cap rètol amb el nom a la façana")
	for raw_id in HouseRegistry.house_ids():
		assert_contains(text, "&\"%s\", " % String(raw_id),
			"Falta la casa '%s' a la construcció del barri" % String(raw_id))


func test_one_reusable_house_scene() -> void:
	assert_true(ResourceLoader.exists(CASA_SCENE), "Ha d'existir scenes/casa_raso.tscn")
	var text := _read_text(CASA_SCENE)
	assert_contains(text, "res://scripts/casa_raso_scene.gd", "Falta el director de la casa")
	assert_contains(text, "res://scripts/casa_raso_world.gd", "Falta el constructor del món")
	assert_contains(text, "res://scripts/casa_raso_props.gd", "Falta el mobiliari")
	assert_contains(text, "[node name=\"Player\"", "La casa ha de tenir el jugador")
	assert_true(ResourceLoader.exists(CASA_WORLD), "casa_raso_world.gd ha d'existir")
	assert_true(ResourceLoader.exists(CASA_PROPS), "casa_raso_props.gd ha d'existir")
	assert_true(ResourceLoader.exists(CASA_LAYOUT), "casa_raso_layout.gd ha d'existir")
	# Només hi ha d'haver una escena de casa reutilitzable, no sis duplicades.
	var dir := DirAccess.open("res://scenes")
	var found := 0
	if dir != null:
		dir.list_dir_begin()
		var fname := dir.get_next()
		while not fname.is_empty():
			if fname.begins_with("casa_") and fname.ends_with(".tscn"):
				found += 1
			fname = dir.get_next()
	assert_eq(found, 1, "Les sis cases han de compartir una sola escena")
	var props := _read_text(CASA_PROPS)
	assert_contains(props, "persistent_id", "El botí de cada casa ha de tenir id propi")
	assert_contains(props, "casa_%s_armari", "L'armari ha d'incloure l'id de la casa")


func test_intrusion_dialogues_are_valid() -> void:
	var base := "res://dialogues/%s.json"
	var expected := {
		"casa_intrusio": -1,
		"casa_intrusio_reincident": -1,
		"casa_intrusio_suborn_25": 25,
		"casa_intrusio_suborn_40": 40,
		"casa_intrusio_suborn_60": 60,
	}
	for id in expected:
		var path := String(base) % String(id)
		assert_true(FileAccess.file_exists(path), "Falta el diàleg %s" % id)
		var dlg := _parsed(path)
		assert_false(dlg.is_empty(), "El diàleg %s ha de ser JSON vàlid" % id)
		assert_eq(String(dlg.get("npc_id", "")), String(id),
			"El camp npc_id de %s ha de coincidir" % id)
		var nodes: Dictionary = dlg.get("nodes", {})
		assert_true(nodes.has("inici"), "El diàleg %s ha de tenir node 'inici'" % id)
		var choices: Array = (nodes.get("inici", {}) as Dictionary).get("choices", [])
		var actions: Array = []
		var spend := 0
		for c in choices:
			if not (c is Dictionary):
				continue
			actions.append(String(c.get("action", "")))
			for e in c.get("effects", []):
				if e is Dictionary and e.has("spend_vaines"):
					spend = int(e.get("spend_vaines", 0))
		assert_true(actions.has("leave_house"),
			"El diàleg %s ha de permetre sortir de la casa" % id)
		assert_true(actions.has("combat"),
			"El diàleg %s ha de permetre enfrontar-s'hi" % id)
		var price: int = expected[id]
		if price > 0:
			assert_eq(spend, price, "El suborn de %s ha de costar %d Vaines" % [id, price])
			assert_true(nodes.has("suborn"), "Falta el node de suborn a %s" % id)
		else:
			assert_eq(spend, 0, "%s no ha de tenir suborn" % id)


func test_registry_dialogue_selection() -> void:
	assert_eq(String(HouseRegistry.intrusion_dialogue(&"joaquin", false)),
		"casa_intrusio_suborn_25")
	assert_eq(String(HouseRegistry.intrusion_dialogue(&"roque", false)),
		"casa_intrusio_suborn_40")
	assert_eq(String(HouseRegistry.intrusion_dialogue(&"tono", false)),
		"casa_intrusio_suborn_60")
	assert_eq(String(HouseRegistry.intrusion_dialogue(&"pilar", false)),
		"casa_intrusio")
	assert_eq(String(HouseRegistry.intrusion_dialogue(&"pilar", true)),
		"casa_intrusio_reincident")
	assert_true(HouseRegistry.is_bribable(&"joaquin"), "En Joaquín accepta suborn")
	assert_true(not HouseRegistry.is_bribable(&"remedios"), "La Remedios no accepta suborn")
	assert_eq(HouseRegistry.bribe_price(&"roque"), 40)


func test_barred_house_lasts_one_game_day() -> void:
	var clock := _clock()
	var old_day := 1
	var old_barred: Dictionary = GameState.barred_houses.duplicate(true)
	if clock != null:
		old_day = int(clock.get("day"))
		clock.set("day", 5)
	GameState.bar_house(&"pilar")
	assert_true(GameState.is_house_barred(&"pilar"),
		"La casa barrada avui ha de quedar tancada")
	if clock != null:
		clock.set("day", 6)
	assert_true(not GameState.is_house_barred(&"pilar"),
		"L'endemà la porta ha de tornar a obrir-se")
	GameState.barred_houses = old_barred
	if clock != null:
		clock.set("day", old_day)


func test_witnesses_are_consumed_once() -> void:
	var old: Array = GameState.house_witnesses.duplicate(true)
	GameState.set_house_witnesses([{"name": "Pilar", "delay": 4.0}])
	assert_eq(GameState.take_house_witnesses().size(), 1,
		"Els testimonis s'han de poder consumir")
	assert_eq(GameState.take_house_witnesses().size(), 0,
		"Els testimonis no s'han de repetir a cada fotograma")
	GameState.house_witnesses = old


func test_witness_delay_depends_on_distance() -> void:
	var door = load(HOUSE_DOOR)
	assert_true(door != null, "house_door.gd ha de carregar")
	if door == null:
		return
	var near: float = door.witness_delay(0.0)
	var mid: float = door.witness_delay(12.0)
	var far: float = door.witness_delay(100.0)
	assert_true(near >= 1.5, "El retard mínim ha de ser d'almenys 1,5 s")
	assert_true(mid > near, "Com més lluny et veu, més tarda a arribar")
	assert_true(far > mid, "Un testimoni llunyà no pot arribar abans que un de prop")
	assert_true(far <= 30.0, "El retard ha d'estar limitat per no fer esperar mitja hora")


func test_house_door_reports_barred_state() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var d = load(HOUSE_DOOR).new()
	track(d)
	d.house_id = &"pilar"
	d.owner_name = "Pilar"
	tree.root.add_child(d)
	var old_barred: Dictionary = GameState.barred_houses.duplicate(true)
	var clock := _clock()
	var old_day := 1
	if clock != null:
		old_day = int(clock.get("day"))
	GameState.barred_houses.clear()
	assert_true(not d._entry_blocked(), "Sense barrar, la porta s'ha de poder usar")
	GameState.bar_house(&"pilar")
	assert_true(d._entry_blocked(), "La porta barrada no s'ha de poder usar")
	assert_eq(d._entry_blocked_prompt(), "Barrada [E]")
	assert_true(d._entry_blocked_message().contains("Pilar"),
		"El missatge ha de dir qui ha barrat la porta")
	GameState.barred_houses = old_barred
	if clock != null:
		clock.set("day", old_day)
	tree.root.remove_child(d)
	d.queue_free()


func test_house_arrivals_and_map() -> void:
	var st = load(SCENE_TRANSITIONS)
	assert_true(st != null, "scene_transitions.gd ha de carregar")
	if st == null:
		return
	assert_eq(st.scene_path("casa_raso"), CASA_SCENE,
		"La casa ha d'estar registrada a SceneTransitions")
	for raw_id in HouseRegistry.house_ids():
		var id := String(raw_id)
		var arrival: Dictionary = st.arrival(StringName("raso_from_casa_" + id))
		assert_false(arrival.is_empty(), "Falta l'arribada de tornada de '%s'" % id)
		assert_eq(String(arrival.get("scene", "")), "raso",
			"La sortida de '%s' ha de tornar a El Raso" % id)
		var outside: Vector3 = HouseRegistry.get_house(StringName(id)).get("outside", Vector3.ZERO)
		var arrival_pos: Vector3 = arrival.get("position", Vector3.ZERO)
		assert_true(arrival_pos.distance_to(outside) < 0.01,
			"L'arribada de '%s' ha de ser davant de la porta" % id)

	assert_eq(MapScreen.map_id_for_scene(CASA_SCENE), "casa_raso",
		"El mapa ha de reconèixer l'escena de la casa")
	var def: Dictionary = MapScreen.map_definition("casa_raso")
	assert_false(def.is_empty(), "El mapa ha de tenir una entrada per a les cases")
	assert_eq((def.get("rooms", []) as Array).size(), 3,
		"La casa ha de tenir tres zones al mapa")
	assert_eq(String(def.get("scene", "")), CASA_SCENE,
		"El mapa de la casa ha d'apuntar a l'escena reutilitzable")


func test_layout_and_loot_ids_are_consistent() -> void:
	var layout = load(CASA_LAYOUT)
	assert_true(layout != null, "casa_raso_layout.gd ha de carregar")
	if layout == null:
		return
	var constants: Dictionary = layout.get_script_constant_map()
	var bounds: Dictionary = constants.get("BOUNDS", {})
	assert_true(float(bounds.get("x0", 0.0)) < float(bounds.get("x1", 0.0)))
	assert_true(float(bounds.get("z0", 0.0)) < float(bounds.get("z1", 0.0)))
	var rooms: Array = constants.get("ROOMS", [])
	var names: Dictionary = {}
	for r in rooms:
		var room: Dictionary = r as Dictionary
		var name := String(room.get("name", ""))
		assert_true(not name.is_empty(), "Tota zona de la casa ha de tenir nom")
		assert_false(names.has(name), "El nom de zona '%s' ha de ser únic" % name)
		names[name] = true
		assert_true(float(room.x0) >= float(bounds.x0) and float(room.x1) <= float(bounds.x1),
			"La zona '%s' ha de quedar dins dels límits X" % name)
		assert_true(float(room.z0) >= float(bounds.z0) and float(room.z1) <= float(bounds.z1),
			"La zona '%s' ha de quedar dins dels límits Z" % name)

	var ids: Dictionary = {}
	for raw_id in HouseRegistry.house_ids():
		var id := String(raw_id)
		for suffix in ["armari", "caixa"]:
			var loot_id := "casa_%s_%s" % [id, suffix]
			assert_false(ids.has(loot_id), "L'id de botí '%s' ha de ser únic" % loot_id)
			ids[loot_id] = true

## Fitxes que crea un spawner, indexades pel nom visible.
func _sheets(path: String) -> Dictionary:
	var spawner: Node = (load(path) as GDScript).new()
	var out := {}
	for sheet in spawner.call("full_roster"):
		out[String(sheet["display_name"])] = sheet
	spawner.free()
	return out
