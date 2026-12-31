@tool
extends McpTestSuite
## Proves de les notes llegibles (`NoteReader`), la desaparició del contracte
## quan fracassa la missió de l'Alcalde, els gossos sense Vaines i la llanterna
## parpellejant que il·lumina la nota al clavegueram.

const ITEM_DEF := "res://scripts/item_def.gd"
const ITEM_DB := "res://scripts/item_db.gd"
const ITEM_PICKUP := "res://scripts/item_pickup.gd"
const NOTE_READER := "res://scripts/note_reader.gd"
const INVENTORY_SCREEN := "res://scripts/inventory_screen.gd"
const HUD := "res://scripts/hud.gd"
const QUEST_MANAGER := "res://scripts/quest_manager.gd"
const MUTANT_DOG := "res://scripts/mutant_dog.gd"
const SPAWNER := "res://scripts/mutant_dog_spawner.gd"
const ENCOUNTERS := "res://scripts/clavegueram_encounters.gd"
const FLICKER := "res://scripts/flickering_light.gd"
const NoteReaderScript := preload("res://scripts/note_reader.gd")
const FlickeringLightScript := preload("res://scripts/flickering_light.gd")
const CONTRACT_TEXT := "Contracte GA 01502. Destrueix la màquina del Búnker subterrani al Raso. Recompensa: 500 vaines."


func suite_name() -> String:
	return "notes_and_dogs"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()
	var dm := _autoload("DialogueManager")
	if dm != null:
		dm.set_flag("alcalde_guardia_enviat", false)
		dm.set_flag("alcalde_marxat", false)


func teardown() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()
	var dm := _autoload("DialogueManager")
	if dm != null:
		dm.set_flag("alcalde_guardia_enviat", false)
		dm.set_flag("alcalde_marxat", false)


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _autoload(name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null(name)


func _collect_meshes(node: Node, out: Array) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node)
	for c in node.get_children():
		_collect_meshes(c, out)


func test_contract_note_is_readable_and_note_reader_shows_realistic_paper() -> void:
	var note := ItemDB.by_id(&"nota_contracte")
	assert_true(note != null, "Ha d'existir la nota del contracte")
	if note == null:
		return
	assert_true(note.is_readable(), "La nota del contracte ha de ser llegible")
	var def_src := _read_text(ITEM_DEF)
	assert_contains(def_src, "readable", "ItemDef ha de tenir el camp readable")
	assert_contains(def_src, "func is_readable", "ItemDef ha de tenir is_readable()")
	var reader_src := _read_text(NOTE_READER)
	for token in ["open_note", "open_for_item", "set_document", "class PaperSheet",
			"draw_colored_polygon", "_stains", "_creases", "_specks", "torn",
			"closed"]:
		assert_contains(reader_src, token, "El lector de notes ha de ser reusable i realista: " + token)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var reader = NoteReaderScript.new()
	track(reader)
	tree.root.add_child(reader)
	assert_true(reader.open_for_item(note), "El lector ha d'acceptar un objecte llegible")
	assert_true(reader.visible, "El lector s'ha de mostrar")
	assert_eq(reader.document_title(), note.display_name, "El títol és el nom de l'objecte")
	assert_eq(reader.document_text(), CONTRACT_TEXT, "El cos ha de ser el text complet de la nota")
	var closed_count := [0]
	reader.closed.connect(func() -> void: closed_count[0] += 1)
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	reader._unhandled_input(ev)
	assert_false(reader.visible, "Esc ha de tancar el lector")
	assert_eq(closed_count[0], 1, "El lector ha d'emetre closed en tancar-se")


func test_pickup_opens_note_reader_and_inventory_has_read_action() -> void:
	var pickup_src := _read_text(ITEM_PICKUP)
	assert_contains(pickup_src, "is_readable()", "En agafar una nota s'ha de detectar que és llegible")
	assert_contains(pickup_src, "open_note", "En agafar una nota s'ha d'obrir el lector")
	var inv_src := _read_text(INVENTORY_SCREEN)
	assert_contains(inv_src, "signal note_requested", "L'inventari ha d'avisar quan es vol llegir una nota")
	assert_contains(inv_src, "Llegir  [E]", "L'inventari ha de mostrar l'acció de llegir")
	var hud_src := _read_text(HUD)
	assert_contains(hud_src, "_note_reader = NoteReaderScript.new()", "El HUD ha de tenir el lector de notes")
	assert_contains(hud_src, "func open_note", "El HUD ha d'exposar open_note")
	assert_contains(hud_src, "_on_inventory_note_requested", "El HUD ha de rebre les notes de l'inventari")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var fake_hud := FakeHud.new()
	fake_hud.add_to_group("hud")
	tree.root.add_child(fake_hud)
	track(fake_hud)
	var pickup := ItemPickup.new()
	pickup.item_id = &"nota_contracte"
	tree.root.add_child(pickup)
	track(pickup)
	assert_true(GameState.inventory.add_item(ItemDB.by_id(&"nota_contracte"), 1))
	# Cridem directament la lectura perquè el pickup ja l'ha agafat.
	pickup._def = ItemDB.by_id(&"nota_contracte")
	pickup._read_note()
	assert_eq(fake_hud.note_title, "Contracte GA 01502", "El lector ha de rebre el títol de la nota")
	assert_eq(fake_hud.note_body, CONTRACT_TEXT, "El lector ha de rebre el text complet")
	GameState.inventory.clear(true)
	fake_hud.queue_free()


func test_contract_note_vanishes_when_mayor_mission_fails() -> void:
	var encounters := _read_text(ENCOUNTERS)
	assert_contains(encounters, "vanishes_on_quest_failed", "La nota ha d'obeir la missió de l'Alcalde")
	assert_contains(encounters, "MAYOR_SENT_GUARD_FLAG", "La nota ha de vigilar el flag de termini vençut")
	var pickup_src := _read_text(ITEM_PICKUP)
	assert_contains(pickup_src, "func _should_vanish", "El pickup ha de comprovar si ha de desaparèixer")
	assert_contains(pickup_src, "is_failed", "El pickup ha de comprovar si la missió ha fracassat")
	assert_contains(pickup_src, "quest_failed", "El pickup ha de reaccionar al senyal de missió fracassada")
	var qm_src := _read_text(QUEST_MANAGER)
	assert_contains(qm_src, "nota_contracte", "En fracassar la missió de l'Alcalde s'ha de retirar la nota de l'inventari")
	assert_contains(qm_src, "\"has_item\"", "Cal comprovar quants exemplars hi ha abans de retirar-la")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm := _autoload("DialogueManager")
	if dm == null:
		skip("Falta DialogueManager")
		return
	var pickup := ItemPickup.new()
	pickup.item_id = &"nota_contracte"
	pickup.vanishes_on_quest_failed = &"despertar"
	pickup.vanishes_on_flags = ["alcalde_guardia_enviat"]
	tree.root.add_child(pickup)
	assert_true(pickup.is_inside_tree(), "La nota ha d'existir abans de fracassar la missió")
	dm.set_flag("alcalde_guardia_enviat", true)
	assert_true(pickup.is_queued_for_deletion(),
		"La nota ha de desaparèixer quan es compleix el flag de fracàs")
	if is_instance_valid(pickup) and not pickup.is_queued_for_deletion():
		pickup.queue_free()


func test_failing_mayor_quest_removes_contract_from_inventory() -> void:
	var qm_script = load(QUEST_MANAGER)
	assert_true(qm_script != null, "El gestor de missions ha de carregar")
	if qm_script == null:
		return
	var qm = qm_script.new()
	track(qm)
	qm.game_state = GameState
	qm.register_quest({"id": &"despertar", "name": "Prova", "objectives": []})
	assert_true(GameState.inventory.add_item(ItemDB.by_id(&"nota_contracte"), 1))
	assert_true(GameState.has_item(&"nota_contracte"), "La nota ha de ser a l'inventari abans del fracàs")
	assert_true(qm.fail_quest(&"despertar"), "La missió de l'Alcalde ha de poder fracassar")
	assert_false(GameState.has_item(&"nota_contracte"),
		"En fracassar la missió de l'Alcalde la nota ha de sortir de l'inventari")
	GameState.inventory.clear(true)


func test_dogs_never_reward_vaines_but_humans_still_do() -> void:
	var dog := MutantDog.new()
	dog.setup("Gos mutant", 55.0, 9.0, Attribute.VIOLENCIA, 25, 15)
	assert_eq(dog.vaines_reward, 0, "Un gos mutant no ha de donar mai Vaines")
	assert_eq(dog.xp_reward, 25, "El gos encara ha de donar XP")
	dog.setup("Gos rabiós", 68.0, 12.0, Attribute.VIOLENCIA, 35, 20)
	assert_eq(dog.vaines_reward, 0, "Un gos rabiós tampoc no ha de donar Vaines")
	assert_eq(dog.xp_reward, 35, "El gos rabiós encara ha de donar XP")
	var dog_src := _read_text(MUTANT_DOG)
	assert_contains(dog_src, "func setup", "MutantDog ha de forçar la recompensa de Vaines a zero")
	assert_contains(dog_src, "super.setup", "MutantDog ha de reutilitzar Enemy.setup")
	var spawner := _read_text(SPAWNER)
	assert_contains(spawner, "Attribute.VIOLENCIA, 35, 0", "Els gossos rabiosos s'han de crear amb 0 Vaines")
	assert_contains(spawner, "Attribute.VIOLENCIA, 25, 0", "Els gossos normals s'han de crear amb 0 Vaines")
	var enemy_src := _read_text("res://scripts/enemy.gd")
	assert_false(enemy_src.contains("gs.add_vaines(vaines_reward)"),
		"Els enemics humans tampoc no han de pagar Vaines directament en morir")
	assert_contains(enemy_src, "ItemDB.VAINES_ITEM_ID",
		"Les Vaines dels enemics humans han d'anar al cadàver com a objecte")
	dog.free()


func test_note_has_flashlight_and_crumpled_paper_on_the_floor() -> void:
	var encounters := _read_text(ENCOUNTERS)
	assert_contains(encounters, "_build_note_flashlight", "Cal una llanterna caiguda que il·lumini la nota")
	assert_contains(encounters, "LlanternaNota", "La llanterna ha de ser un node propi de l'escena")
	assert_contains(encounters, "FlickeringLightScript", "La llanterna ha de fer pampallugues")
	assert_contains(encounters, "NOTE_LIGHT_ENERGY", "L'energia de la llanterna ha d'estar a dalt del fitxer")
	assert_contains(encounters, "NOTE_LIGHT_TARGET", "El feix de la llanterna ha d'apuntar a la nota")
	var pickup_src := _read_text(ITEM_PICKUP)
	assert_contains(pickup_src, "ItemPickupVisualsScript", "El pickup ha de carregar els models de Blender")
	var visuals_src := _read_text("res://scripts/item_pickup_visuals.gd")
	assert_contains(visuals_src, "nota_contracte", "La nota ha de tenir un model visual propi")
	assert_contains(visuals_src, "contract_note", "La nota ha de mapar-se a l'asset contract_note")
	var assets_src := _read_text("res://scripts/item_pickup_assets.gd")
	assert_contains(assets_src, "PK_ContractNote", "La nota ha de ser el GLB PK_ContractNote")
	var builder_src := _read_text("res://assets/models/furniture_source/furn_pickups_papers.py")
	assert_contains(builder_src, "def contract()", "El GLB de la nota ha de sortir de Blender")
	assert_contains(builder_src, "_creased", "El paper de la nota ha de tenir plecs i arrugues reals")
	var flicker_src := _read_text(FLICKER)
	assert_contains(flicker_src, "light_energy = base_energy * factor", "El focus ha de variar la llum")
	assert_contains(flicker_src, "lens_material", "La lent emissiva ha de seguir les pampallugues")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var light = FlickeringLightScript.new()
	light.base_energy = 3.0
	light.light_energy = 3.0
	track(light)
	tree.root.add_child(light)
	var energies: Array[float] = []
	for i in range(200):
		light._process(0.05)
		energies.append(light.light_energy)
	var varied := false
	for e in energies:
		if absf(e - 3.0) > 0.02:
			varied = true
	assert_true(varied, "El focus de la llanterna ha de parpellejar")
	var seen_high := false
	var seen_low := false
	for e in energies:
		if e > 2.1:
			seen_high = true
		if e < 1.8:
			seen_low = true
	assert_true(seen_high, "La llum ha de tenir moments encesos")
	assert_true(seen_low, "La llum ha de tenir baixades o talls")
	# El pickup de la nota ha de carregar el GLB arrugat de Blender (no una caixa plana).
	var pickup := ItemPickup.new()
	pickup.item_id = &"nota_contracte"
	tree.root.add_child(pickup)
	track(pickup)
	assert_true(pickup.get_node_or_null("PickupModel") != null, "La nota ha d'instanciar el model de Blender")
	var meshes: Array = []
	_collect_meshes(pickup, meshes)
	var has_array_mesh := false
	var total_verts := 0
	for mi in meshes:
		if mi.mesh is ArrayMesh:
			has_array_mesh = true
			assert_gt(mi.mesh.get_surface_count(), 2,
				"La nota ha de tenir el full imprès, el segell de lacre i el clip")
			for s in range(mi.mesh.get_surface_count()):
				total_verts += mi.mesh.surface_get_array_len(s)
	assert_true(has_array_mesh, "La nota ha de fer servir una malla arrugada de Blender, no un cub pla")
	assert_gt(total_verts, 300, "La nota ha de tenir prou detall (plecs, brutícia, tinta, segell...)")
	pickup.queue_free()


class FakeHud extends Node:
	var note_title := ""
	var note_body := ""
	var feedback_text := ""
	var subtitles := 0

	func open_note(title: String, body: String) -> bool:
		note_title = title
		note_body = body
		return true

	func show_feedback(text: String) -> void:
		feedback_text = text

	func show_subtitle(_speaker: String, _text: String, _duration: float = 4.0) -> void:
		subtitles += 1


## Una crònica llarga ha de cabre al full, i el full a la pantalla.
func test_long_documents_fit_the_paper() -> void:
	var reader = NoteReaderScript.new()
	Engine.get_main_loop().root.add_child(reader)
	track(reader)
	reader.set_document("Nota", "Curta.")
	assert_eq(reader._paper.custom_minimum_size.y, NoteReaderScript.PAPER_SIZE.y)
	assert_eq(reader._body_label.get_theme_font_size("font_size"), NoteReaderScript.BODY_FONT_SIZE)
	reader.set_document("Crònica", "Ningú no va triar a temps, i en Carlos no va esperar cap cerimònia. ".repeat(40))
	assert_true(reader._body_label.get_theme_font_size("font_size") < NoteReaderScript.BODY_FONT_SIZE
		or reader._paper.custom_minimum_size.y > NoteReaderScript.PAPER_SIZE.y, "El text llarg no pot sortir del full")
	reader.set_document("Nota", "Curta.")
	assert_eq(reader._paper.custom_minimum_size.y, NoteReaderScript.PAPER_SIZE.y, "El full torna a la mida normal")
