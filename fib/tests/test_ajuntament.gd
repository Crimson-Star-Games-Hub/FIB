@tool
extends McpTestSuite
## Tests de l'interior de l'Ajuntament de El Raso: escena, quatre plantes,
## escala, porta de la façana, mapa i els NPCs (Alcalde, Carlos i els guàrdies).

const AJUNTAMENT_SCENE := "res://scenes/ajuntament.tscn"
const AJUNTAMENT_WORLD := "res://scripts/ajuntament_world.gd"
const AJUNTAMENT_SCENE_SCRIPT := "res://scripts/location_scene.gd"
const AJUNTAMENT_SPAWNER := "res://scripts/ajuntament_spawner.gd"
const ALCALDE_DIALOGUE := "res://dialogues/alcalde.json"
const RASO_WORLD := "res://scripts/raso_world.gd"


## NPC lleuger per provar l'activació de flags persistents sense carregar
## models ni àrees de detecció.
class FakeGuard:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass

	# Evita que les proves toquin l'estat global de missions al començar un
	# combat; només ens interessa el flag persistent d'agressió.
	func make_hostile(_unaware := false) -> void:
		_hostile = true
		_awareness.begin_combat()


## HUD fals per comprovar si un NPC ha disparat el subtítol d'aproximació.
class FakeHud:
	extends Node

	var last_speaker := ""
	var last_text := ""

	func show_subtitle(speaker: String, text: String, _duration: float) -> void:
		last_speaker = speaker
		last_text = text


## Spawner buit per provar el gestor de victòria sense carregar tots els NPCs.
class StubAjuntamentSpawner:
	extends "res://scripts/ajuntament_spawner.gd"

	func _ready() -> void:
		pass


func suite_name() -> String:
	return "ajuntament"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_scene_exists_and_has_world() -> void:
	assert_true(ResourceLoader.exists(AJUNTAMENT_SCENE), "ajuntament.tscn ha d'existir")
	var text := _read_text(AJUNTAMENT_SCENE)
	assert_contains(text, "res://scripts/ajuntament_world.gd", "El món ha de generar-se per codi")
	assert_contains(text, "res://scripts/location_scene.gd", "L'escena ha de tenir script de preparació")
	assert_contains(text, "res://scripts/ajuntament_spawner.gd", "Hi ha d'haver el spawner dels NPCs")
	assert_contains(text, "res://scripts/hud.gd", "El jugador ha de tenir el HUD")
	assert_contains(text, "[node name=\"Player\"", "Hi ha d'haver un jugador")
	assert_contains(text, "PostProcess", "Ha de tenir el post-processat de la vinyeta")
	assert_true(ResourceLoader.exists(AJUNTAMENT_SCENE_SCRIPT), "location_scene.gd ha d'existir")
	assert_true(ResourceLoader.exists(AJUNTAMENT_SPAWNER), "ajuntament_spawner.gd ha d'existir")


const AJUNTAMENT_SHELL := "res://scripts/ajuntament_shell.gd"
const AJUNTAMENT_PROPS := "res://scripts/ajuntament_props.gd"


func test_world_has_four_floors_rooms_and_stairs() -> void:
	var world_text := _read_text(AJUNTAMENT_WORLD)
	var shell_text := _read_text(AJUNTAMENT_SHELL)
	var props_text := _read_text(AJUNTAMENT_PROPS)
	assert_contains(world_text, "res://scripts/ajuntament_shell.gd",
		"El món ha de delegar l'arquitectura a AjuntamentShell")
	assert_contains(world_text, "res://scripts/ajuntament_props.gd",
		"El món ha de delegar el mobiliari a AjuntamentProps")
	assert_contains(shell_text, "const FLOORS := 4", "L'edifici ha de tenir quatre plantes")
	assert_contains(shell_text, "ATRIUM_X0", "Hi ha d'haver l'atri central")
	assert_contains(shell_text, "STAIR_STEPS", "Hi ha d'haver l'escala")
	assert_contains(shell_text, "for f in range(FLOORS - 1)", "L'escala ha de connectar les quatre plantes")
	assert_contains(shell_text, "0.25 - 0.5", "Els graons han de pujar cap al nord des del replà")
	assert_contains(world_text, "SALON DE PLENOS", "Falta la sala de plens")
	assert_contains(world_text, "OFICINA DE REGISTRO", "Falta l'oficina de registre")
	assert_contains(world_text, "PLANTA SEGUNDA", "Falta la segona planta")
	assert_contains(world_text, "PLANTA TERCERA", "Falta la tercera planta")
	assert_contains(world_text, "DESPACHO DEL ALCALDE", "Falta el despatx de l'Alcalde")
	assert_contains(world_text, "PLANTA BAJA", "Falta la planta baixa")
	# El mobiliari de les quatre plantes ha de ser del kit Brutalista.
	for asset in ["registry", "podium", "emblem", "display_case", "drafting_table",
			"mayor_desk", "safe", "library_table", "bookshelf", "sideboard"]:
		assert_contains(props_text, '"%s"' % asset, "Falta l'asset '%s' a l'Ajuntament" % asset)


## L'escala arriba al replà sense que el darrer graó ni els stringers
## travessin les rajoles: cada tram té els graons tancats (sense obertures
## sota els graons) i la cara final és un riser encastat a la llosa.
func test_staircase_meets_landing_without_pokethrough_or_gaps() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var world := Node3D.new()
	tree.root.add_child(world)
	track(world)
	var shell := AjuntamentShell.new(world, [], [])
	shell.build_stairs()
	var stairs := world.get_node_or_null("Escala") as Node3D
	assert_true(stairs != null, "Cal el grup Escala")
	if stairs == null:
		return
	var width := AjuntamentShell.STAIR_X1 - AjuntamentShell.STAIR_X0
	var box_count := 0
	var steps_by_floor := {}
	var checked_vertices := 0
	# Els graons que es trepitgen són caixes de col·lisió de tota l'amplada.
	for raw in stairs.find_children("*", "CollisionShape3D", true, false):
		var size := ((raw as CollisionShape3D).shape as BoxShape3D).size
		if size.x < width - 0.05 or size.y > 1.0:
			continue
		box_count += 1
		var center := (raw as Node3D).global_position
		var f: int = clampi(int(floor((center.y + 0.01) / AjuntamentShell.FLOOR_H)), 0, AjuntamentShell.FLOORS - 2)
		if not steps_by_floor.has(f):
			steps_by_floor[f] = []
		steps_by_floor[f].append(Vector2(center.y - size.y * 0.5, center.y + size.y * 0.5))
	for raw in _stair_meshes(world):
		var mi := raw as MeshInstance3D
		for surface in range(mi.mesh.get_surface_count()):
			# La barana sí que puja per sobre del replà: només es miren graons i obra.
			var source := mi.mesh.surface_get_material(surface)
			if source == null or not source.resource_name in ["MAT_HallMarble", "MAT_HallTile", "MAT_HallWall", "MAT_HallCeiling"]:
				continue
			var verts: PackedVector3Array = mi.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
			for v in verts:
				var p: Vector3 = mi.global_transform * v
				if p.x < AjuntamentShell.STAIR_X0 - 0.001 or p.x > AjuntamentShell.STAIR_X1 + 0.001:
					continue
				checked_vertices += 1
				for k in range(1, AjuntamentShell.FLOORS):
					var landing_y: float = float(k) * AjuntamentShell.FLOOR_H
					if p.z <= AjuntamentShell.ATRIUM_Z0 + 0.02 \
							and p.y > landing_y + AjuntamentShell.FLOOR_TILE_TOP + 0.004 and p.y < landing_y + 0.5:
						assert_false(true, "La geometria de l'escala arriba a y=%.3f sobre el replà %.2f (z=%.3f)" % [p.y, landing_y, p.z])
						return
	assert_true(checked_vertices > 0, "Cal comprovar vèrtexs de l'escala")
	assert_eq(box_count, (AjuntamentShell.FLOORS - 1) * AjuntamentShell.STAIR_STEPS,
		"Cada tram ha de tenir %d caixes sòlides (9 graons + riser final)" % AjuntamentShell.STAIR_STEPS)
	for f in range(AjuntamentShell.FLOORS - 1):
		var spans: Array = steps_by_floor.get(f, [])
		var step_tops: Array = []
		for span in spans:
			if absf(float(span.y) - float(span.x) - AjuntamentShell.STAIR_RISE) < 0.003:
				step_tops.append(span)
		step_tops.sort_custom(func(a, b): return float(a.y) < float(b.y))
		assert_eq(step_tops.size(), AjuntamentShell.STAIR_STEPS - 1,
			"El tram %d ha de tenir %d graons" % [f, AjuntamentShell.STAIR_STEPS - 1])
		if step_tops.size() != AjuntamentShell.STAIR_STEPS - 1:
			continue
		var base_y := float(f) * AjuntamentShell.FLOOR_H
		assert_true(absf(float(step_tops[0].x) - base_y) < 0.003,
			"El primer graó del tram %d ha de recolzar a la planta" % f)
		for i in range(1, step_tops.size()):
			assert_true(absf(float(step_tops[i].x) - float(step_tops[i - 1].y)) < 0.003,
				"No hi pot haver forat entre els graons %d i %d" % [i - 1, i])


func _stair_meshes(node: Node) -> Array:
	var out: Array = []
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node)
	for child in node.get_children():
		out.append_array(_stair_meshes(child))
	return out


## En guanyar l'assalt de l'Ajuntament, el Sargento també queda mort de manera
## persistent (flag `sargento_mort` i cadàver a El Raso) sense sobreescriure
## una mort anterior.
func test_assault_victory_kills_sargento_persistently() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	var gs: Node = tree.root.get_node_or_null("GameState")
	if dm == null or gs == null:
		skip("No hi ha DialogueManager o GameState")
		return
	var src := _read_text(AJUNTAMENT_SPAWNER)
	assert_contains(src, "encounter.victory.connect(_on_assault_victory_sargento)",
		"L'assalt de l'Ajuntament ha de connectar la mort del Sargento")
	var old_flag: Variant = dm.get_flag("sargento_mort", false)
	var had_dead: bool = gs.dead_enemies.has("sargento")
	var old_record: Variant = gs.dead_enemies.get("sargento", null)
	dm.set_flag("sargento_mort", false)
	gs.dead_enemies.erase("sargento")
	var spawner := StubAjuntamentSpawner.new()
	track(spawner)
	tree.root.add_child(spawner)
	spawner._on_assault_victory_sargento(null)
	assert_true(bool(dm.get_flag("sargento_mort", false)),
		"Guanyar l'assalt ha d'activar el flag sargento_mort")
	var record: Dictionary = gs.call("get_dead_enemy", &"sargento")
	assert_false(record.is_empty(), "El Sargento ha de quedar com a mort persistent")
	if not record.is_empty():
		assert_eq(String(record.get("scene", "")), "res://scenes/raso.tscn",
			"El cadàver del Sargento ha de pertànyer a l'escena d'El Raso")
		var pos := record.get("position", Vector3.ZERO) as Vector3
		assert_true(pos.distance_to(Vector3(16.5, 0.1, -27.6)) < 0.01,
			"El Sargento ha de caure al seu lloc de la façana de l'Ajuntament")
		# Una segona victòria no ha de sobreescriure una posició de mort anterior.
		record["position"] = Vector3(1.0, 2.0, 3.0)
		spawner._on_assault_victory_sargento(null)
		var record2: Dictionary = gs.call("get_dead_enemy", &"sargento")
		assert_true((record2.get("position", Vector3.ZERO) as Vector3).distance_to(Vector3(1.0, 2.0, 3.0)) < 0.01,
			"Si el Sargento ja havia mort abans, no s'ha de moure el seu cadàver")
	gs.dead_enemies.erase("sargento")
	if had_dead:
		gs.dead_enemies["sargento"] = old_record
	dm.set_flag("sargento_mort", old_flag)


func test_npcs_are_created_with_dialogue() -> void:
	var text := _read_text(AJUNTAMENT_SPAWNER)
	assert_contains(text, "Alcalde", "Hi ha d'haver l'Alcalde")
	assert_contains(text, "Carlos", "Hi ha d'haver en Carlos")
	assert_contains(text, "TOP_FLOOR_Y := 11.4", "Els NPCs de dalt han de ser a la planta de dalt de tot")
	assert_contains(text, "Vector3(2.0, TOP_FLOOR_Y, -8.35)", "L'Alcalde ha de ser darrere del despatx")
	assert_contains(text, "Vector3(-7.9, TOP_FLOOR_Y, -4.7)", "En Carlos ha de custodiar l'escala")
	assert_contains(text, "L'Alcalde t'està esperant.", "En Carlos ha d'avisar que l'Alcalde espera")
	assert_contains(text, "model_id", "Cada NPC ha de tenir el seu model propi")
	assert_contains(text, "\"Alcalde\": &\"alcalde\"", "L'Alcalde ha de tenir el diàleg assignat")
	assert_contains(text, "\"Carlos\": &\"carlos\"", "En Carlos ha de tenir diàleg")
	assert_contains(text, "alcalde_atacat", "Atacar l'Alcalde o els seus guàrdies ha de quedar registrat")
	assert_contains(text, "sargento_enfrontat", "L'enfrontament amb el sergent ha de persistir")
	assert_contains(text, "Guàrdia del vestíbul", "Hi ha d'haver un guàrdia a la planta baixa")
	assert_contains(text, "Guàrdia del despatx", "Hi ha d'haver un guàrdia a l'entrada del despatx")
	# Amb dialogue_id buit, l'NPC no ha de mostrar el prompt de parlar.
	var npc_text := _read_text("res://scripts/npc.gd")
	assert_contains(npc_text, "not dialogue_id.is_empty()", "Sense diàleg no s'ha de mostrar «Parlar»")
	assert_contains(_read_text("res://scripts/npc_hostility.gd"), "func set_attack_flag", "Atacar un NPC ha de poder activar un flag persistent")


func test_carlos_dialogue_and_stair_warning() -> void:
	var path := "res://dialogues/carlos.json"
	assert_true(FileAccess.file_exists(path), "Ha d'existir el diàleg d'en Carlos")
	var parsed: Variant = JSON.parse_string(_read_text(path))
	assert_true(parsed is Dictionary, "El diàleg d'en Carlos ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var dlg: Dictionary = parsed as Dictionary
	assert_eq(String(dlg.get("display_name", "")), "Carlos")
	var nodes: Dictionary = dlg.get("nodes", {})
	assert_has_key(nodes, "esperant", "Cal el node on Carlos avisa que l'Alcalde espera")
	assert_contains(String((nodes.get("esperant", {}) as Dictionary).get("text", "")),
		"L'Alcalde t'està esperant.", "Carlos ha de dir que l'Alcalde espera")


func test_carlos_warning_only_while_climbing() -> void:
	var text := _read_text(AJUNTAMENT_SPAWNER)
	assert_contains(text, "CARLOS_PROXIMITY_MAX_HEIGHT", "L'avís d'en Carlos ha de tenir un límit vertical")
	assert_contains(text, "proximity_max_height_diff", "El spawner ha de configurar el límit vertical de l'NPC")
	var npc_text := _read_text("res://scripts/npc.gd")
	assert_contains(_read_text("res://scripts/npc_interaction.gd"), "func _proximity_height_ok", "L'NPC ha de comprovar l'alçada del jugador")
	assert_contains(npc_text, "_interaction.maybe_say_proximity_line()", "La frase s'ha de comprovar mentre el jugador és a prop")

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var hud := FakeHud.new()
	track(hud)
	hud.add_to_group("hud")
	tree.root.add_child(hud)
	var npc := FakeGuard.new()
	track(npc)
	npc.proximity_line = "L'Alcalde t'està esperant."
	npc.proximity_speaker = "Carlos"
	npc.proximity_max_height_diff = 2.4
	tree.root.add_child(npc)
	npc.global_position = Vector3(-7.9, 11.4, -4.7)
	var player := Node3D.new()
	track(player)
	tree.root.add_child(player)
	npc._player = player
	npc._player_nearby = true

	# El jugador és al replà de la planta de sota: encara no ha de dir res.
	player.global_position = Vector3(-7.9, 7.6, -4.7)
	npc._interaction.maybe_say_proximity_line()
	assert_eq(hud.last_text, "", "No ha de parlar des d'una planta inferior")
	assert_false(npc._interaction._proximity_line_spoken, "L'avís no s'ha de gastar abans d'hora")

	# Pujant el darrer tram, ja és prou a prop en vertical.
	player.global_position = Vector3(-7.9, 9.5, -2.0)
	npc._interaction.maybe_say_proximity_line()
	assert_eq(hud.last_text, "L'Alcalde t'està esperant.",
		"En pujar el darrer tram ha de dir que l'Alcalde espera")
	assert_eq(hud.last_speaker, "Carlos", "El subtítol l'ha de signar en Carlos")
	assert_true(npc._interaction._proximity_line_spoken, "L'avís ja s'ha d'haver gastat")


func test_sargento_weapon_gate() -> void:
	var path := "res://dialogues/sargento.json"
	assert_true(FileAccess.file_exists(path), "Ha d'existir el diàleg del sergent")
	var parsed: Variant = JSON.parse_string(_read_text(path))
	assert_true(parsed is Dictionary, "El diàleg del sergent ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var dlg: Dictionary = parsed as Dictionary
	var nodes: Dictionary = dlg.get("nodes", {})
	assert_has_key(nodes, "control_armes", "Cal el node de control d'armes")
	var control: Dictionary = nodes.get("control_armes", {})
	assert_contains(String(control.get("text", "")), "Deixa l'arma",
		"El sergent ha d'obligar a deixar l'arma")
	var choices: Array = control.get("choices", [])
	var has_disarm := false
	var has_fight := false
	for c in choices:
		if not (c is Dictionary):
			continue
		var choice: Dictionary = c as Dictionary
		for e in choice.get("effects", []):
			if e is Dictionary and bool((e as Dictionary).get("unequip_weapon", false)):
				has_disarm = true
		if String(choice.get("action", "")) == "combat":
			has_fight = true
	assert_true(has_disarm, "Hi ha d'haver una opció per deixar les armes")
	assert_true(has_fight, "Negar-s'hi ha de començar el combat")
	# La porta de la façana ha de fer servir aquest control.
	var raso := _read_text(RASO_WORLD)
	assert_contains(raso, "armed_gate_flag = &\"alcalde_atacat\"",
		"La porta ha de bloquejar l'entrada si hi ha hagut agressió")
	assert_contains(raso, "gate_dialogue_id = &\"sargento\"",
		"La porta ha de llançar el diàleg del sergent")
	var door_text := _read_text("res://scripts/door.gd")
	assert_contains(door_text, "func _armed_gate_blocks", "La porta ha de tenir el control d'armes")
	assert_contains(door_text, "func _challenge_gate", "La porta ha de poder cridar el guàrdia")
	var dm_text := _read_text("res://scripts/dialogue_manager.gd")
	assert_contains(dm_text, "unequip_weapon", "El diàleg ha de poder desequipar l'arma")


## Atacar l'Alcalde o un dels seus guàrdies activa el flag persistent que el
## sergent consulta a la porta de l'Ajuntament.
func test_attacking_mayor_guard_sets_persistent_flag() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	dm.set_flag("alcalde_atacat", false)
	var guard := FakeGuard.new()
	track(guard)
	guard.attack_flag = &"alcalde_atacat"
	guard.max_hp = 100.0
	tree.root.add_child(guard)
	guard.take_damage(Attribute.VIOLENCIA, 1.0)
	assert_true(bool(dm.get_flag("alcalde_atacat", false)),
		"Atacar un guàrdia de l'Alcalde ha d'activar el flag persistent")
	dm.set_flag("alcalde_atacat", false)
	# Triar l'opció «ATACAR» d'un diàleg també compta com una agressió.
	guard.dialogue_id = &"alcalde"
	dm.combat_requested.emit(&"alcalde")
	assert_true(bool(dm.get_flag("alcalde_atacat", false)),
		"L'opció ATACAR d'un diàleg ha d'activar el flag persistent")
	dm.set_flag("alcalde_atacat", false)
	tree.root.remove_child(guard)
	guard.queue_free()


## Pegar a un veí del poble no tanca la missió principal; fer-ho a un home de
## l'Alcalde sí, i el jugador n'ha de saber el motiu.
func test_only_the_mayors_people_fail_the_main_quest() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var saved: Dictionary = QuestManager.to_save_data()
	var flag_before: Variant = DialogueManager.get_flag("alcalde_atacat", false)
	QuestManager.reset_quests()
	QuestManager.load_quest_file("res://quests/despertar.json")
	QuestManager.start_quest(&"despertar")
	var notices: Array = []
	var listener := func(_qid, message, _kind): notices.append(String(message))
	QuestManager.quest_notice.connect(listener)
	var npcs: Array = []
	for flag in [&"", &"alcalde_atacat"]:
		var npc := FakeGuard.new()
		track(npc)
		npc.faction = &"raso"
		npc.attack_flag = flag
		npc.max_hp = 100.0
		tree.root.add_child(npc)
		npcs.append(npc)
	npcs[0].take_damage(Attribute.VIOLENCIA, 1.0)
	npcs[0]._hostile = false
	npcs[0]._hostility.make_hostile()
	assert_true(QuestManager.is_active(&"despertar"), "Un veí qualsevol no és clau")
	npcs[1].take_damage(Attribute.VIOLENCIA, 1.0)
	npcs[1].take_damage(Attribute.VIOLENCIA, 1.0)
	assert_true(QuestManager.is_failed(&"despertar"))
	assert_eq(notices.size(), 1, "Un sol avís, encara que hi hagi més cops")
	if not notices.is_empty():
		assert_contains(notices[0], "ALCALDE")
	QuestManager.quest_notice.disconnect(listener)
	for npc in npcs:
		tree.root.remove_child(npc)
		npc.queue_free()
	DialogueManager.set_flag("alcalde_atacat", flag_before)
	QuestManager.restore_from_save_data(saved)


## L'opció «ATACAR» de l'Alcalde navega al node `atacar`, que té l'acció
## `combat` a nivell de node. Ha de començar el combat i comptar com a agressió.
func test_alcalde_attack_node_starts_combat() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	dm.set_flag("alcalde_atacat", false)
	var alcalde := FakeGuard.new()
	track(alcalde)
	alcalde.dialogue_id = &"alcalde"
	alcalde.attack_flag = &"alcalde_atacat"
	alcalde.max_hp = 160.0
	tree.root.add_child(alcalde)
	var ok: bool = dm.start_dialogue(&"alcalde", "Alcalde")
	assert_true(ok, "El diàleg de l'Alcalde ha de carregar")
	if ok:
		dm._load_node("atacar")
		assert_true(bool(dm.get_flag("alcalde_atacat", false)),
			"Triar ATACAR ha d'activar el flag persistent d'agressió")
		assert_true(alcalde.is_hostile(), "L'Alcalde ha de tornar-se hostil")
	dm.end_dialogue()
	dm.set_flag("alcalde_atacat", false)
	dm.set_flag("alcalde_combat", false)
	dm.set_flag("met_alcalde", false)
	tree.root.remove_child(alcalde)
	alcalde.queue_free()


## El diàleg del sergent ha de poder desequipar l'arma i la porta ha de deixar
## de bloquejar l'entrada quan el jugador va desarmat.
func test_disarm_effect_and_door_gate() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs: Node = tree.root.get_node_or_null("GameState")
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	var def := ItemDB.by_id(&"pistol1")
	if gs == null or dm == null or def == null:
		skip("Falten GameState, DialogueManager o l'objecte de prova")
		return
	var previous: StringName = gs.equipped_id(GameState.SLOT_WEAPON)
	var had_item: bool = gs.has_item(def.id)
	gs.add_item(def, 1)
	gs.equip(def)
	assert_true(gs.equipped_weapon() != null, "El jugador ha de començar armat")

	var gate := Door.new()
	track(gate)
	gate.armed_gate_flag = &"alcalde_atacat"
	gate.armed_gate_bypass_flag = &"sargento_enfrontat"
	tree.root.add_child(gate)
	dm.set_flag("alcalde_atacat", true)
	dm.set_flag("sargento_enfrontat", false)
	assert_true(gate._armed_gate_blocks(), "Amb arma i agressió prèvia la porta ha de bloquejar")
	dm._apply_effects([{"unequip_weapon": true}])
	assert_true(gs.equipped_weapon() == null, "El diàleg ha de desequipar l'arma")
	assert_false(gate._armed_gate_blocks(), "Desarmat, la porta ha de deixar passar")
	gs.equip(def)
	dm.set_flag("sargento_enfrontat", true)
	assert_false(gate._armed_gate_blocks(), "Si el sergent ja és hostil, la porta no ha de bloquejar")

	tree.root.remove_child(gate)
	gate.queue_free()
	dm.set_flag("alcalde_atacat", false)
	dm.set_flag("sargento_enfrontat", false)
	if not had_item:
		gs.remove_item(def.id, 1)
	if not previous.is_empty():
		gs.equip(previous)


func test_alcalde_dialogue_content() -> void:
	assert_true(FileAccess.file_exists(ALCALDE_DIALOGUE), "Ha d'existir el diàleg de l'Alcalde")
	var parsed: Variant = JSON.parse_string(_read_text(ALCALDE_DIALOGUE))
	assert_true(parsed is Dictionary, "El diàleg de l'Alcalde ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var dlg: Dictionary = parsed as Dictionary
	assert_eq(String(dlg.get("display_name", "")), "Alcalde")
	var nodes: Dictionary = dlg.get("nodes", {})
	assert_has_key(nodes, "primer", "Cal el primer diàleg de l'Alcalde")
	assert_has_key(nodes, "tornada_si", "Cal la branca de retorn amb la missió feta")
	assert_has_key(nodes, "recompensa", "Cal la recompensa de l'Alcalde")
	assert_has_key(nodes, "post", "Cal el diàleg posterior a la recompensa")
	var primer: Dictionary = nodes.get("primer", {})
	assert_contains(String(primer.get("text", "")), "nàufrag", "L'Alcalde ha de rebre el nàufrag")
	var recompensa: Dictionary = nodes.get("recompensa", {})
	var effects: Array = recompensa.get("effects", [])
	var has_pistol := false
	var has_ammo := false
	var has_quest := false
	for e in effects:
		if not (e is Dictionary):
			continue
		if String(e.get("item", "")) == "pistol1":
			has_pistol = true
		if String(e.get("item", "")) == "ammo_small" and int(e.get("count", 0)) == 40:
			has_ammo = true
		if String(e.get("complete_quest", "")) == "despertar":
			has_quest = true
	assert_true(has_pistol, "La recompensa ha d'incloure la pistola")
	assert_true(has_ammo, "La recompensa ha d'incloure 40 bales")
	assert_true(has_quest, "La recompensa ha de completar la missió «despertar»")
	var accepta: Dictionary = nodes.get("accepta", {})
	var accept_effects: Array = accepta.get("effects", [])
	var has_start := false
	var has_paper := false
	for e in accept_effects:
		if not (e is Dictionary):
			continue
		if String(e.get("start_quest", "")) == "despertar":
			has_start = true
		if String(e.get("item", "")) == "paper_contrasenya":
			has_paper = true
	assert_true(has_start, "En acceptar cal iniciar la missió despertar")
	assert_true(has_paper, "En acceptar cal donar el paper de la contrasenya")


## Quan el termini de la missió venç o l'Alcalde s'acomiada, ha de desaparèixer
## de l'Ajuntament al cap d'un dia de joc complet, i en Carlos ha d'explicar-ho.
func test_mayor_departure_and_carlos_report() -> void:
	var spawner := _read_text(AJUNTAMENT_SPAWNER)
	for token in [
		"alcalde_marxat", "alcalde_sortida_pendent", "alcalde_guardia_enviat",
		"quest_failed", "resolve_mayor_departure", "L'Alcalde ha marxat.",
	]:
		assert_contains(spawner, token, "El spawner ha de gestionar la sortida de l'Alcalde: " + token)
	assert_false(spawner.contains("func _exit_tree"),
		"Sortir de l'Ajuntament no ha de fer marxar l'Alcalde abans del termini")
	assert_contains(spawner, "npc_name == \"Alcalde\" and mayor_left",
		"L'Alcalde no s'ha de tornar a crear quan alcalde_marxat és actiu")
	var dm_text := _read_text("res://scripts/dialogue_manager.gd")
	for token in ["resolve_mayor_departure", "alcalde_sortida_objectiu_h",
			"total_hours", "hour_changed"]:
		assert_contains(dm_text, token,
			"DialogueManager ha de centralitzar el termini de sortida: " + token)
	assert_false(dm_text.contains("_commit_mayor_departure_if_outside"),
		"La sortida no es pot donar per feta només per ser fora de l'Ajuntament")

	var alcalde_parsed: Variant = JSON.parse_string(_read_text(ALCALDE_DIALOGUE))
	assert_true(alcalde_parsed is Dictionary, "El diàleg de l'Alcalde ha de ser un JSON vàlid")
	if alcalde_parsed is Dictionary:
		var nodes: Dictionary = (alcalde_parsed as Dictionary).get("nodes", {})
		assert_has_key(nodes, "massa_tard", "Cal una branca per quan la missió ha vençut")
		var comiat: Dictionary = nodes.get("comiat", {}) as Dictionary
		var comiat_effects: Array = comiat.get("effects", [])
		var pending := false
		for e in comiat_effects:
			if e is Dictionary and String((e as Dictionary).get("flag", "")) == "alcalde_sortida_pendent":
				pending = true
		assert_true(pending, "En acomiadar-se, l'Alcalde ha de quedar pendent de marxar")

	var carlos_raw := _read_text("res://dialogues/carlos.json")
	var carlos_parsed: Variant = JSON.parse_string(carlos_raw)
	assert_true(carlos_parsed is Dictionary, "El diàleg d'en Carlos ha de ser un JSON vàlid")
	if carlos_parsed is Dictionary:
		var dlg: Dictionary = carlos_parsed as Dictionary
		var cnodes: Dictionary = dlg.get("nodes", {})
		assert_has_key(cnodes, "marxat_fi", "Carlos ha d'informar que l'Alcalde ha marxat")
		assert_has_key(cnodes, "marxat_decebut", "Carlos ha de dir que l'Alcalde estava decebut")
		assert_has_key(cnodes, "revelacio", "Carlos ha de poder revelar el que sabia amb un speech check")
		var fi_text := String((cnodes.get("marxat_fi", {}) as Dictionary).get("text", ""))
		var decebut_text := String((cnodes.get("marxat_decebut", {}) as Dictionary).get("text", ""))
		var revelacio_text := String((cnodes.get("revelacio", {}) as Dictionary).get("text", ""))
		assert_contains(fi_text, "ha marxat", "En èxit, Carlos ha de dir que l'Alcalde ha marxat")
		assert_contains(decebut_text, "ha marxat", "En fracàs, Carlos ha de dir que l'Alcalde ha marxat")
		assert_contains(decebut_text, "molt decebut", "En fracàs, Carlos ha de dir que estava molt decebut")
		assert_false(carlos_raw.to_lower().contains("inhibidor"),
			"Carlos no ha de parlar de l'Inhibidor: és informació confidencial")
		assert_contains(revelacio_text, "foraster", "La revelació ha de parlar d'un foraster")
		assert_contains(revelacio_text, "missió", "La revelació ha de parlar d'una missió desconeguda")
		assert_contains(revelacio_text, "summa importància",
			"Carlos ha de dir que la missió era important per a l'Alcalde")
		var decebut: Dictionary = cnodes.get("marxat_decebut", {}) as Dictionary
		var has_authority_check := false
		for c in decebut.get("choices", []):
			if not (c is Dictionary):
				continue
			var choice: Dictionary = c as Dictionary
			var check: Dictionary = choice.get("check", {}) as Dictionary
			if String(check.get("attr", "")) == "autoritat" \
					and int(check.get("min", 0)) == 10 \
					and String(choice.get("next", "")) == "revelacio":
				has_authority_check = true
		assert_true(has_authority_check,
			"Cal una opció d'Autoritat 10 que porti a la revelació d'en Carlos")
		var conds: Array = dlg.get("condition_start", [])
		var has_left_condition := false
		for c in conds:
			if c is Dictionary and String(((c as Dictionary).get("condition", {}) as Dictionary).get("flag", "")) == "alcalde_marxat":
				has_left_condition = true
		assert_true(has_left_condition, "Carlos ha de canviar el diàleg quan l'Alcalde ha marxat")


## La resta d'NPCs que parlaven de l'Alcalde han de tenir una branca per quan
## ja ha marxat, perquè no continuïn dient que els espera a dalt.
func test_npcs_stop_saying_the_mayor_is_waiting() -> void:
	for path in [
		"res://dialogues/guarda_ajuntament.json",
		"res://dialogues/sargento.json",
		"res://dialogues/doctor_garcia.json",
		"res://dialogues/raso_vei.json",
		"res://dialogues/raso_pescador.json",
		"res://dialogues/raso_saunquejador.json",
		"res://dialogues/raso_treballador.json",
		"res://dialogues/raso_jove.json",
	]:
		var text := _read_text(path)
		assert_true(text.contains("\"condition_start\""),
			"Falta la branca condicional a " + path)
		assert_contains(text, "alcalde_marxat",
			"Falta la reacció a la marxa de l'Alcalde a " + path)
	# El Sargento ja no ha de dir que l'Alcalde espera quan deixa passar algú.
	var sargento := _read_text("res://dialogues/sargento.json")
	assert_false(sargento.contains("L'Alcalde t'espera a dalt de tot"),
		"El Sargento no pot dir que l'Alcalde espera si pot haver marxat")


## Si el termini ha vençut, l'Alcalde no dona res: el diàleg ha d'anar a la
## branca de massa tard encara que el jugador tingui l'Inhibidor actiu.
func test_alcalde_timeout_branch_does_not_reward() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	var gs: Node = tree.root.get_node_or_null("GameState")
	if dm == null or gs == null:
		skip("Falten DialogueManager o GameState")
		return
	dm.set_flag("alcalde_guardia_enviat", true)
	dm.set_flag("alcalde_primer_contacte", true)
	dm.set_flag("tt_inhib_dialeg", true)
	dm.set_flag("tt_inhib_ja_parlat", false)
	var vaines_before: int = gs.inventory.vaines
	assert_true(dm.start_dialogue(&"alcalde", "Alcalde"), "El diàleg ha de carregar")
	assert_eq(dm.current_node_id, "massa_tard",
		"Amb el termini vençut l'Alcalde ha de tancar el tracte")
	assert_eq(gs.inventory.vaines, vaines_before, "No s'ha de pagar cap recompensa")
	dm.end_dialogue()
	dm.set_flag("alcalde_guardia_enviat", false)
	dm.set_flag("alcalde_primer_contacte", false)
	dm.set_flag("tt_inhib_dialeg", false)
	dm.set_flag("tt_inhib_ja_parlat", false)


func test_npc_models_exist() -> void:
	for id in ["alcalde", "carlos"]:
		var path: String = NPC.model_path_for(StringName(id))
		assert_true(path.ends_with(".glb"), "El rol " + id + " ha de mapejar a un GLB modular")
		assert_true(NPC.cached_model(path) != null, "El model de " + id + " ha de carregar")


func test_town_hall_door_leads_inside_and_back() -> void:
	var raso := _read_text(RASO_WORLD)
	assert_contains(raso, "scene_path(\"ajuntament\")", "La porta de la façana ha de carregar l'interior")
	assert_contains(raso, "arrival_id = &\"ajuntament_from_raso\"", "Ha de declarar d'arribada a l'ajuntament")
	assert_contains(raso, "Entrar a l'Ajuntament [E]", "La porta ha de mostrar el prompt d'entrada")

	var hall := _read_text(AJUNTAMENT_WORLD)
	assert_contains(hall, "scene_path(\"raso\")", "La porta de sortida ha de tornar a El Raso")
	assert_contains(hall, "arrival_id = &\"raso_from_ajuntament\"", "Ha de declarar la tornada a El Raso")
	assert_contains(hall, "Sortir a El Raso [E]", "La porta ha de mostrar el prompt de sortida")

	assert_eq(SceneTransitions.arrival(&"raso_from_ajuntament").get("position"), Vector3(19.0, 0.2, -30.0),
		"En tornar, ha de col·locar el jugador davant de l'ajuntament")
	assert_eq(SceneTransitions.arrival(&"ajuntament_from_raso").get("position"), Vector3(0.0, 0.2, 7.2),
		"En entrar, ha de col·locar el jugador al vestíbul")


func test_visual_fixes_for_flags_signs_tiles_and_galleries() -> void:
	var world_text := _read_text(AJUNTAMENT_WORLD)
	var scene_text := _read_text(AJUNTAMENT_SCENE)
	var shell_text := _read_text(AJUNTAMENT_SHELL)
	var props_text := _read_text(AJUNTAMENT_PROPS)
	var build_text := _read_text("res://assets/models/ajuntament_brutalist_source/build_ajuntament_assets.py")
	# Fora els packs i l'Art Deco: només kit Brutalista fet a Blender.
	assert_false(scene_text.contains("pack_prop_dresser.gd"),
		"ajuntament.tscn no ha de portar PackPropDresser")
	assert_false(world_text.contains("make_gold"), "Fora els daurats Art Deco de l'Ajuntament")
	assert_false(shell_text.contains("make_gold"), "AjuntamentShell no ha de crear or Art Deco")
	assert_contains(shell_text, "TownHallFinishes", "L'arquitectura ha de fer servir els acabats de l'ajuntament")
	assert_contains(props_text, "spawn_ajuntament", "El mobiliari ha de venir del kit de Blender")
	assert_contains(world_text, "static_batcher.gd", "El món ha d'usar el fusionador")
	assert_contains(world_text, "bake_deferred(self)", "El món ha de fusionar la seva geometria")
	# Bandera: la tela és una malla subdividida i esquinçada (forat i estrips),
	# no tres caixes rígides encavalcades.
	assert_contains(build_text, "AH_FlagCloth", "La bandera ha de portar una tela subdividida pròpia")
	assert_false(build_text.contains("tres franges adjacents sense encavalcar-se"),
		"La bandera ja no pot ser de tres caixes planes")
	assert_contains(props_text, "func _flag", "El mobiliari ha de crear els banderins amb el seu helper animat")
	assert_eq(props_text.count("_flag(Vector3("), 4, "Les quatre banderes interiors han d'onejar")
	# Rètols de planta en paret sòlida del replà, no sobre la finestra de l'oest.
	assert_contains(world_text, "PLANTA PRIMERA\", Vector3(-7.9, AjuntamentShell.FLOOR_H + 2.4, 3.86)",
		"El rètol de planta ha d'anar a la paret sud del replà")
	assert_false(world_text.contains("PLANTA PRIMERA\", Vector3(-9.86"),
		"El rètol de planta no ha d'estar sobre la finestra de la paret oest")
	# Cada paviment va d'envà a envà i no es surt del replà de l'escala.
	assert_contains(shell_text, "tile_rect(-HALF_X, STAIR_X1, STAIR_Z1, ATRIUM_Z1", "Les rajoles no s'han de sortir del replà")
	# Galeries: el mobiliari va arraconat contra la barana i mirant cap al passadís.
	assert_contains(props_text, "Vector3(-3.42, y, 1.9), -90.0, true",
		"Els bancs no han d'estar al mig del pas ni mirar la barana")
	assert_contains(props_text, "Vector3(-3.62, y, -1.5), 0.0, true",
		"Les plantes han d'anar arraconades")
	# Mobles grans amb col·lisió automàtica.
	for asset in ["bench", "chair", "desk", "mayor_desk", "sofa", "bookshelf"]:
		assert_true(props_text.contains('_hero("%s"' % asset),
			"El mobiliari '%s' ha de col·locar-se amb _hero" % asset)
	# Retrat de l'Alcalde en el tram de paret sense finestra entre x=-2,4 i 2,4.
	assert_contains(props_text, "_hero(\"portrait\", Vector3(0.0, y + 2.2, -8.99), 0.0)",
		"El retrat de l'Alcalde ha d'anar entre finestres")
	# El llum de peu de l'Alcalde i la caixa forta són assets de terra (origen a Y=0).
	assert_contains(props_text, "_hero(\"floor_lamp\", Vector3(9.3, y, -8.45), 0.0, false)",
		"El llum de peu ha de reposar a terra")
	assert_contains(props_text, "_hero(\"safe\", Vector3(-9.25, y, -8.45), 0.0, true)",
		"La caixa forta ha de reposar a terra")
	# Cadires de secretaria encarades al despatx (yaw 0 = cap al sud, cap al front de l'escriptori).
	assert_contains(props_text, "_hero(\"chair\", Vector3(dx, y, -7.33), 0.0, true)",
		"Les cadires de secretaria han de mirar el despatx")


## Crea un DialogueManager de prova dins de l'arbre perquè connecti amb
## DayNight sense tocar l'autoload global ni disparar la Successió global.
func _make_isolated_dialogue_manager(tree: SceneTree) -> Node:
	var dm: Node = load("res://scripts/dialogue_manager.gd").new()
	dm.name = "TestMayorDialogueManager"
	tree.root.add_child(dm)
	track(dm)
	return dm


func _dispose_dialogue_manager(tree: SceneTree, dm: Node) -> void:
	if dm == null or not is_instance_valid(dm):
		return
	dm.reset_mayor_departure()
	var parent := dm.get_parent()
	if parent != null:
		parent.remove_child(dm)
	dm.free()


## Pendent + menys de 24 hores de joc encara no fa marxar l'Alcalde; en
## complir-les, `alcalde_marxat` s'activa sol des del rellotge.
func test_mayor_departure_waits_one_full_game_day() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var clock: Node = tree.root.get_node_or_null("DayNight")
	if clock == null:
		skip("No hi ha DayNight")
		return
	var old_day := int(clock.get("day"))
	var old_hour := float(clock.get("time_of_day"))
	var dm := _make_isolated_dialogue_manager(tree)
	clock.set("day", 1)
	clock.call("set_time", 8.0)
	dm.set_flag("alcalde_sortida_pendent", true)
	var deadline := float(dm.get_flag("alcalde_sortida_objectiu_h", -1.0))
	assert_true(absf(deadline - 32.0) < 0.01,
		"El termini de sortida ha de ser 24 h després del pendent (8 + 24 = 32)")
	clock.call("advance_hours", 23.0)
	assert_false(bool(dm.get_flag("alcalde_marxat", false)),
		"Amb 23 hores de joc l'Alcalde encara no ha de marxar")
	assert_true(bool(dm.get_flag("alcalde_sortida_pendent", false)),
		"La sortida continua pendent fins a completar el dia")
	assert_false(bool(dm.call("resolve_mayor_departure")),
		"Resoldre el termini abans d'hora no ha de marcar la marxa")
	clock.call("advance_hours", 1.0)
	assert_true(bool(dm.get_flag("alcalde_marxat", false)),
		"En complir les 24 hores el rellotge ha d'activar alcalde_marxat")
	_dispose_dialogue_manager(tree, dm)
	clock.set("day", old_day)
	clock.call("set_time", old_hour)


## El venciment s'activa sense obrir cap diàleg ni ser dins l'Ajuntament.
func test_mayor_departure_expires_without_dialogue_or_scene() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var clock: Node = tree.root.get_node_or_null("DayNight")
	if clock == null:
		skip("No hi ha DayNight")
		return
	var old_day := int(clock.get("day"))
	var old_hour := float(clock.get("time_of_day"))
	var dm := _make_isolated_dialogue_manager(tree)
	clock.set("day", 1)
	clock.call("set_time", 8.0)
	dm.set_flag("alcalde_sortida_pendent", true)
	clock.call("advance_hours", 12.5)
	assert_false(bool(dm.get_flag("alcalde_marxat", false)),
		"Mig dia després encara no marxa")
	clock.call("advance_hours", 11.5)
	assert_true(bool(dm.get_flag("alcalde_marxat", false)),
		"Les 24 hores el fan marxar encara que el jugador sigui fora i no parli amb ningú")
	_dispose_dialogue_manager(tree, dm)
	clock.set("day", old_day)
	clock.call("set_time", old_hour)


## Sortir de l'Ajuntament abans del termini no fa marxar l'Alcalde: en tornar
## hi continua, i el diàleg el resol normalment.
func test_leaving_town_hall_before_deadline_keeps_mayor() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var clock: Node = tree.root.get_node_or_null("DayNight")
	if clock == null:
		skip("No hi ha DayNight")
		return
	var old_day := int(clock.get("day"))
	var old_hour := float(clock.get("time_of_day"))
	var dm := _make_isolated_dialogue_manager(tree)
	clock.set("day", 1)
	clock.call("set_time", 8.0)
	dm.set_flag("alcalde_sortida_pendent", true)
	var spawner := StubAjuntamentSpawner.new()
	track(spawner)
	tree.root.add_child(spawner)
	assert_false(bool(spawner._resolve_mayor_departure(dm)),
		"El spawner no ha de resoldre la marxa si encara no ha passat un dia")
	assert_false(bool(dm.get_flag("alcalde_marxat", false)),
		"Sortir de l'Ajuntament no ha de marcar alcalde_marxat abans d'hora")
	assert_true(bool(dm.start_dialogue(&"alcalde", "Alcalde")),
		"El diàleg de l'Alcalde ha de continuar podent-se obrir")
	assert_false(bool(dm.get_flag("alcalde_marxat", false)),
		"Obrir un diàleg fora de l'Ajuntament no ha d'avançar la sortida")
	dm.end_dialogue()
	clock.call("advance_hours", 23.0)
	assert_false(bool(spawner._resolve_mayor_departure(dm)),
		"Després de 23 hores encara s'ha de quedar a l'Ajuntament")
	assert_true(bool(dm.start_dialogue(&"alcalde", "Alcalde")),
		"En tornar abans del termini, l'Alcalde encara hi és")
	dm.end_dialogue()
	_dispose_dialogue_manager(tree, dm)
	tree.root.remove_child(spawner)
	spawner.free()
	clock.set("day", old_day)
	clock.call("set_time", old_hour)


## El camí de venciment del termini de `despertar` també aplica el retard
## d'un dia: posa pendent, arma el termini i no mata la presència fins passades
## les 24 hores.
func test_mayor_timeout_failure_also_waits_a_day() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var clock: Node = tree.root.get_node_or_null("DayNight")
	if clock == null:
		skip("No hi ha DayNight")
		return
	var old_day := int(clock.get("day"))
	var old_hour := float(clock.get("time_of_day"))
	var parsed: Variant = JSON.parse_string(_read_text("res://quests/despertar.json"))
	assert_true(parsed is Dictionary, "despertar.json ha de ser un JSON vàlid")
	if not (parsed is Dictionary):
		return
	var dm := _make_isolated_dialogue_manager(tree)
	clock.set("day", 1)
	clock.call("set_time", 8.0)
	dm.apply_effects((parsed as Dictionary).get("on_fail_effects", []))
	assert_true(bool(dm.get_flag("alcalde_guardia_enviat", false)),
		"El venciment ha d'activar el guarda enviat")
	assert_true(bool(dm.get_flag("alcalde_sortida_pendent", false)),
		"El venciment també ha de deixar la sortida pendent")
	var deadline := float(dm.get_flag("alcalde_sortida_objectiu_h", -1.0))
	assert_true(absf(deadline - 32.0) < 0.01,
		"El venciment del termini ha d'armar 24 hores addicionals")
	assert_false(bool(dm.get_flag("alcalde_marxat", false)),
		"En el moment del venciment l'Alcalde encara no ha marxat")
	clock.call("advance_hours", 23.0)
	assert_false(bool(dm.get_flag("alcalde_marxat", false)),
		"El venciment de la missió no ha d'avançar la sortida del tot")
	clock.call("advance_hours", 1.0)
	assert_true(bool(dm.get_flag("alcalde_marxat", false)),
		"Passat el dia des del venciment, l'Alcalde marxa")
	_dispose_dialogue_manager(tree, dm)
	clock.set("day", old_day)
	clock.call("set_time", old_hour)


func test_map_matches_four_floors() -> void:
	assert_eq(MapScreen.map_id_for_scene(AJUNTAMENT_SCENE), "ajuntament")
	var floors := MapScreen.floor_names_for_map("ajuntament")
	assert_eq(floors.size(), 4, "L'ajuntament ha de tenir quatre plantes al mapa")
	for f in range(floors.size()):
		assert_false(MapScreen.rooms_for_map("ajuntament", f).is_empty(),
			"La planta %d ha de tenir sales" % f)
	for f in range(1, 4):
		assert_false(MapScreen.void_for_map("ajuntament", f).is_empty(),
			"La planta %d ha de mostrar l'atri buit" % f)
	assert_eq(MapScreen.floor_for_map_y("ajuntament", 0.0), 0)
	assert_eq(MapScreen.floor_for_map_y("ajuntament", 3.7), 0)
	assert_eq(MapScreen.floor_for_map_y("ajuntament", 3.8), 1)
	assert_eq(MapScreen.floor_for_map_y("ajuntament", 7.6), 2)
	assert_eq(MapScreen.floor_for_map_y("ajuntament", 11.4), 3)
	var names: Array = []
	for r in MapScreen.rooms_in_map("ajuntament"):
		names.append(String(r.name))
	for expected in ["Vestíbul", "Sala de plens", "Secretaria", "Biblioteca municipal",
			"Despatx de l'Alcalde", "Antesala de l'Alcalde"]:
		assert_true(names.has(expected), "Falta la sala '%s' al mapa" % expected)


## Un guàrdia de la planta de dalt no pot atacar el jugador que és a baix a
## través del forjat; a la mateixa planta i a l'abast, l'atac sí que connecta.
func test_upper_floor_npc_cannot_attack_through_floor() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return
	var previous_ratio := gs.health.current_hp() / maxf(gs.health.max_hp(), 1.0)
	var previous_blocking := gs.blocking
	var previous_invincible := gs.cheat_invincible
	var previous_modal := gs.modal_open
	gs.blocking = false
	gs.cheat_invincible = false
	gs.modal_open = false
	gs.health.revive(1.0)

	var player := Node3D.new()
	player.add_to_group("player")
	track(player)
	tree.root.add_child(player)
	player.global_position = Vector3(6.0, 0.2, -4.7)

	# Forjat de la planta tercera (cara superior a y = 11,4).
	var slab := StaticBody3D.new()
	track(slab)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(12.0, 0.24, 12.0)
	shape.shape = box
	slab.add_child(shape)
	slab.position = Vector3(6.0, 11.28, -4.7)
	tree.root.add_child(slab)

	var npc := FakeGuard.new()
	track(npc)
	npc.display_name = "Guàrdia del despatx"
	npc.max_hp = 100.0
	npc.attack_damage = 50.0
	npc.attack_range = 1.7
	npc.attack_cooldown = 1.0
	npc.chase_speed = 2.6
	npc.position = Vector3(6.0, 11.4, -4.7)
	tree.root.add_child(npc)
	npc.make_hostile()
	var hp_before := gs.health.current_hp()
	for i in range(5):
		npc._hostility.hostile_tick(0.1)
	assert_false(npc._hostility._same_floor(player),
		"El jugador de la planta baixa no és a la mateixa planta que el guàrdia")
	assert_true(gs.health.current_hp() >= hp_before - 0.001,
		"El guàrdia de dalt no pot fer mal al jugador de baix a través del forjat")

	player.global_position = Vector3(6.0, 11.4, -3.5)
	npc._hostility.combat_target = null
	npc._hostility._combat_target_timer = 0.0
	npc._hostility.npc_attack_timer = 0.0
	var hp_before_hit := gs.health.current_hp()
	# El cop s'anuncia: el mal arriba quan l'animació connecta.
	for i in range(80):
		npc._hostility.hostile_tick(0.016)
	assert_true(gs.health.current_hp() < hp_before_hit,
		"A la mateixa planta i a l'abast, l'atac del guàrdia ha de fer mal")

	gs.blocking = previous_blocking
	gs.cheat_invincible = previous_invincible
	gs.modal_open = previous_modal
	gs.health.revive(previous_ratio)
	tree.root.remove_child(npc)
	npc.queue_free()
	tree.root.remove_child(slab)
	slab.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
