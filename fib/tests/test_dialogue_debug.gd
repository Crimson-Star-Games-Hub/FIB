@tool
extends McpTestSuite
## Tests del visor de diàlegs en mode debug: catàleg d'NPCs llegit dels JSON,
## nodes en ordre del fitxer, navegació, cerca i obertura des del menú de
## trampes (F1) sense tocar la lògica dels diàlegs ni l'estat de la partida.

const DEBUG_SCREEN := "res://scripts/dialogue_debug_screen.gd"
const CHEAT_MENU := "res://scripts/cheat_menu.gd"
const DIALOGUE_MANAGER := "res://scripts/dialogue_manager.gd"


func suite_name() -> String:
	return "dialogue_debug"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _make_screen(tree: SceneTree):
	var screen = load(DEBUG_SCREEN).new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	return screen


## El visor llegeix els fitxers directament: no passa pel DialogueManager ni
## executa efectes ni flags, i la lògica dels diàlegs no s'hi referencia.
func test_debug_viewer_is_isolated_from_dialogue_logic() -> void:
	var text := _read_text(DEBUG_SCREEN)
	assert_true(text != "", "Ha d'existir scripts/dialogue_debug_screen.gd")
	assert_contains(text, "res://dialogues/", "El visor ha de llegir els JSON de diàlegs")
	assert_contains(text, "JSON.parse_string", "Ha de llegir els JSON directament")
	assert_false(text.contains("DialogueManager."),
		"El mode debug no ha de passar pel DialogueManager")
	assert_false(text.contains("/root/DialogueManager"),
		"El mode debug no ha de buscar l'autoload DialogueManager")
	assert_false(text.contains("start_dialogue"),
		"El mode debug no ha d'iniciar diàlegs reals")
	assert_false(text.contains("apply_effects"),
		"El mode debug no ha d'executar efectes")
	assert_false(text.contains("set_flag"),
		"El mode debug no ha de tocar flags")
	var dm_text := _read_text(DIALOGUE_MANAGER)
	assert_false(dm_text.contains("dialogue_debug"),
		"La lògica dels diàlegs no s'ha de modificar per al mode debug")
	assert_false(dm_text.contains("debug_screen"),
		"La lògica dels diàlegs no s'ha de modificar per al mode debug")


## El catàleg llista els diàlegs d'NPC amb format estàndard i exclou les
## converses ambientals i l'acte públic, que no són diàlegs d'un NPC.
func test_catalog_lists_npc_dialogues_and_filters() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var screen = _make_screen(tree)
	var ids: Array = []
	for raw in screen._entries:
		ids.append(String((raw as Dictionary).get("id", "")))
	assert_true(ids.size() >= 50, "Ha de llistar tots els NPCs amb diàleg")
	assert_true(ids.has("raso_pescador"), "Hi ha de ser el Pescador de El Raso")
	assert_true(ids.has("capella"), "Hi ha de ser el Rector Andrés")
	assert_true(ids.has("doctor_garcia"), "Hi ha de ser el Doctor Garcia")
	assert_false(ids.has("converses_npc"),
		"Les converses ambientals no són el diàleg d'un NPC")
	assert_false(ids.has("acte_public_andres"),
		"L'acte públic no és un diàleg modal d'NPC")

	# La cerca troba pel nom ignorant majúscules i accents.
	screen._search.text = "rector"
	screen._on_search_changed("rector")
	var found_capella := false
	for raw in screen._npc_buttons:
		var btn: Button = raw as Button
		if String(btn.get_meta("npc_id", "")) == "capella":
			found_capella = true
	assert_true(found_capella, "La cerca per «rector» ha de trobar el Rector Andrés")

	# També troba per id.
	screen._search.text = "raso_pescador"
	screen._on_search_changed("raso_pescador")
	assert_eq(screen._npc_buttons.size(), 1,
		"La cerca per id ha de deixar només el Pescador")
	var only: Button = screen._npc_buttons[0] as Button
	assert_eq(String(only.get_meta("npc_id", "")), "raso_pescador",
		"El resultat de la cerca per id ha de ser el Pescador")

	screen._search.text = ""
	screen._on_search_changed("")
	assert_eq(screen._npc_buttons.size(), screen._entries.size(),
		"Sense cerca han de sortir tots els NPCs")


## El filtre per estat de revisió (`_review` del JSON) només deixa els NPCs
## d'aquell estat, es pot tornar a «tots» i l'estat es veu a la capçalera.
func test_review_filter_keeps_only_matching_states() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var screen = _make_screen(tree)
	var state_by_id := {}
	for raw in screen._entries:
		var entry: Dictionary = raw as Dictionary
		assert_true(entry.has("review_state"),
			"Cada entrada del catàleg ha de dur l'estat de revisió")
		state_by_id[String(entry.get("id", ""))] = String(entry.get("review_state", "pending"))

	for wanted in ["pending", "reviewed"]:
		screen.set_review_filter(wanted)
		assert_eq(screen._review_filter, wanted, "El filtre ha de quedar «%s»" % wanted)
		for raw in screen._npc_buttons:
			var btn: Button = raw as Button
			var npc_id := String(btn.get_meta("npc_id", ""))
			assert_eq(String(state_by_id.get(npc_id, "?")), wanted,
				"Amb el filtre «%s» no hi ha d'haver NPCs d'un altre estat" % wanted)

	screen.set_review_filter("all")
	assert_eq(screen._npc_buttons.size(), screen._entries.size(),
		"Amb el filtre «all» han de sortir tots els NPCs")

	assert_true(screen.select_npc("raso_pescador"), "S'ha de poder seleccionar el Pescador")
	var pescador_state := String(state_by_id.get("raso_pescador", "pending"))
	var meta_text := String(screen._header_meta.text)
	assert_contains(meta_text, "revisió: %s" % pescador_state,
		"La capçalera ha de mostrar l'estat de revisió del Pescador")


## Els nodes es mostren en l'ordre del JSON i es poden recórrer amb anterior i
## següent, aturant-se als extrems.
func test_nodes_follow_script_order_and_navigate() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var screen = _make_screen(tree)
	assert_true(screen.select_npc("raso_pescador"),
		"S'ha de poder seleccionar el Pescador")
	var expected := ["alcalde_marxat", "successio_opina", "greeting",
		"passat", "comerc", "peix", "costa", "poble", "cala"]
	assert_eq(screen._node_ids.size(), expected.size(),
		"El Pescador ha de tenir els nodes del fitxer")
	for i in range(expected.size()):
		assert_eq(String(screen._node_ids[i]), String(expected[i]),
			"El node %d ha de seguir l'ordre del JSON" % i)

	assert_eq(screen.current_node_id(), "alcalde_marxat",
		"Ha de començar pel primer node del fitxer")
	var first_text: String = screen.current_view_text()
	assert_contains(first_text, "NODE 1 / 9", "Ha de mostrar la posició del node")
	assert_contains(first_text, "alcalde_marxat", "Ha de mostrar l'id del node")
	assert_contains(first_text, "PESCADOR", "Ha de mostrar el parlant")
	assert_contains(first_text, "No entenc què li ha passat a l'Alcalde",
		"Ha de mostrar el text del node")

	assert_true(screen.step_node(1), "Ha de poder avançar al node següent")
	assert_eq(screen.current_node_id(), "successio_opina",
		"El segon node ha de ser el següent del fitxer")
	assert_contains(screen.current_view_text(), "NODE 2 / 9",
		"Ha d'actualitzar la posició en avançar")
	assert_true(screen.step_node(-1), "Ha de poder tornar al node anterior")
	assert_eq(screen.current_node_id(), "alcalde_marxat",
		"L'anterior ha de tornar al primer node")
	assert_false(screen.step_node(-1), "No ha de poder anar abans del primer node")
	while screen.step_node(1):
		pass
	assert_eq(screen.current_node_id(), "cala",
		"L'últim node ha de ser l'últim del fitxer")
	assert_false(screen.step_node(1), "No ha de poder anar més enllà de l'últim")
	assert_true(screen._next_button.disabled,
		"El botó SEGÜENT ha de quedar desactivat a l'últim node")

	# Les fletxes també naveguen quan no s'escriu al cercador.
	var right := InputEventKey.new()
	right.keycode = KEY_RIGHT
	right.pressed = true
	assert_true(screen._handle_key_event(right), "La fletxa dreta ha de navegar")
	assert_eq(screen.current_node_id(), "cala",
		"La fletxa dreta no ha de passar de l'últim node")
	var left := InputEventKey.new()
	left.keycode = KEY_LEFT
	left.pressed = true
	assert_true(screen._handle_key_event(left), "La fletxa esquerra ha de navegar")
	assert_eq(screen.current_node_id(), "poble",
		"La fletxa esquerra ha de tornar al node anterior")


## El visor mostra variants de text, checks, condicions i efectes sense
## avaluar-los ni canviar cap flag.
func test_variants_and_script_details_are_shown_read_only() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var screen = _make_screen(tree)
	var flags_before: Dictionary = DialogueManager.flags.duplicate(true)
	var xp_before := GameState.stats.xp
	var vaines_before := GameState.inventory.vaines

	assert_true(screen.select_npc("capella"), "S'ha de poder obrir el Rector")
	var nodes: Dictionary = screen._dialogue.get("nodes", {})
	var variant_index := -1
	for i in range(screen._node_ids.size()):
		var node: Dictionary = nodes.get(String(screen._node_ids[i]), {})
		if node.has("text_variants"):
			variant_index = i
			break
	assert_true(variant_index >= 0, "El Rector ha de tenir algun node amb text_variants")
	screen._node_index = variant_index
	screen._render_node()
	var variant_text: String = screen.current_view_text()
	assert_contains(variant_text, "TEXT BASE", "Ha de mostrar el text base de la variant")
	assert_contains(variant_text, "VARIANT SI:", "Ha de mostrar la condició de la variant")

	# Recórrer tots els nodes de dos NPCs no ha de tocar l'estat de la partida.
	while screen.step_node(1):
		pass
	assert_true(screen.select_npc("doctor_garcia"), "S'ha de poder obrir el Doctor Garcia")
	screen.step_node(1)
	screen.step_node(-1)

	assert_eq(DialogueManager.flags, flags_before,
		"El mode debug no ha de modificar cap flag de diàleg")
	assert_eq(GameState.stats.xp, xp_before,
		"El mode debug no ha de donar XP")
	assert_eq(GameState.inventory.vaines, vaines_before,
		"El mode debug no ha de tocar les Vaines")

	# Amb els detalls desactivats no s'amaguen ni el text ni les respostes.
	screen._details_check.button_pressed = false
	screen._render_node()
	var clean_text: String = screen.current_view_text()
	assert_false(clean_text.contains("VARIANT SI:"),
		"Amb els detalls desactivats no ha de sortir el resum de condicions")
	assert_true(clean_text.length() > 0,
		"Amb els detalls desactivats encara s'ha de veure el diàleg")


## El menú de trampes (F1) obre el visor; Esc torna a les trampes i F1 tanca
## també el visor.
func test_cheat_menu_opens_debug_viewer_and_handles_close() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var menu_text := _read_text(CHEAT_MENU)
	assert_contains(menu_text, "DIÀLEGS (DEBUG)",
		"El menú de trampes ha de tenir el botó del mode debug de diàlegs")
	assert_contains(menu_text, "DialogueDebugScreenScript",
		"El menú de trampes ha de carregar el visor de diàlegs")
	var menu = load(CHEAT_MENU).new()
	tree.root.add_child(menu)
	track(menu)
	menu.open()
	menu._on_open_dialogue_debug()
	assert_true(menu._dialogue_debug != null and menu._dialogue_debug.visible,
		"El botó ha d'obrir el visor de diàlegs")
	assert_true(menu.visible, "El menú de trampes ha de continuar obert darrere")

	assert_true(menu._dialogue_debug.select_npc("raso_pescador"),
		"S'ha de poder triar un NPC des del menú")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	assert_true(menu._dialogue_debug._handle_key_event(esc),
		"Esc l'ha de gestionar el visor")
	assert_false(menu._dialogue_debug.visible,
		"Esc ha de tornar al menú de trampes")
	assert_true(menu.visible, "Esc al visor no ha de tancar el menú de trampes")

	menu._on_open_dialogue_debug()
	assert_true(menu._dialogue_debug.visible, "S'ha de poder tornar a obrir el visor")
	# Si el HUD tanca el modal de trampes directament (visible = false), el
	# visor també s'ha d'amagar perquè no reaparegui en el proper F1.
	menu.visible = false
	assert_false(menu._dialogue_debug.visible,
		"En amagar el menú de trampes s'ha d'amagar també el visor")
	menu.visible = true
	menu._on_open_dialogue_debug()
	assert_true(menu._dialogue_debug.visible, "El visor ha de tornar a obrir-se net")
	var f1 := InputEventKey.new()
	f1.keycode = KEY_F1
	f1.pressed = true
	menu._unhandled_input(f1)
	assert_false(menu.visible, "F1 ha de tancar el menú de trampes")
	assert_false(menu._dialogue_debug.visible,
		"En tancar el menú de trampes també s'ha de tancar el visor")
