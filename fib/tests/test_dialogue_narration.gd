@tool
extends McpTestSuite
## Proves de la narració dins dels diàlegs i de l'acte públic del Rector:
## - un node pot declarar `paragraph_speakers` perquè els paràgrafs narrats no
##   surtin amb el nom de l'NPC que obre la conversa (altres diàlegs);
## - `DialogueManager` publica `narration` i `npc_voice` per paràgraf;
## - `DialogueScreen` mostra NARRACIÓ en lloc del nom de l'NPC;
## - l'acte públic i les proclamacions del Rector Andrés ja no tenen narrador:
##   són converses ambientals amb beats de personatges reals.

const DIALOGUE_MANAGER := "res://scripts/dialogue_manager.gd"
const CAPELLA_PATH := "res://dialogues/capella.json"
const ACTE_PUBLIC_PATH := "res://dialogues/acte_public_andres.json"
const NARRATOR := "narrador"


func suite_name() -> String:
	return "dialogue_narration"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _new_manager() -> Node:
	var script = load(DIALOGUE_MANAGER)
	if script == null:
		return null
	return script.new()


func _split_paragraphs(text: String) -> Array:
	var result: Array = []
	for p in text.split("\n\n"):
		var trimmed := p.strip_edges()
		if trimmed != "":
			result.append(trimmed)
	if result.is_empty():
		result.append(text.strip_edges())
	return result


func test_manager_marks_narration_paragraphs() -> void:
	var dm := _new_manager()
	assert_true(dm != null, "dialogue_manager.gd ha de carregar")
	if dm == null:
		return
	dm.current_npc_id = &"prova"
	dm.current_npc_name = "Prova"
	dm.current_dialogue = {"nodes": {"n": {
		"speaker": "Prova",
		"text": "Us parlo a vosaltres.\n\nNarració en tercera persona.\n\nI jo també.",
		"paragraph_speakers": ["Prova", NARRATOR, "Prova"],
	}}}
	dm._load_node("n")
	var first: Dictionary = dm.get_current_node()
	assert_false(bool(first.get("narration", false)), "El primer paràgraf el diu l'NPC")
	assert_true(bool(first.get("npc_voice", false)), "El paràgraf de l'NPC porta la seva veu")
	assert_eq(String(first.get("speaker", "")), "Prova", "El parlant ha de ser l'NPC")
	dm.advance()
	var narrated: Dictionary = dm.get_current_node()
	assert_true(bool(narrated.get("narration", false)), "El paràgraf narrat s'ha de marcar com a narració")
	assert_false(bool(narrated.get("npc_voice", true)), "La narració no s'ha de doblar amb la veu de l'NPC")
	assert_eq(String(narrated.get("speaker", "x")), "", "La narració no té parlant personatge")
	dm.advance()
	var last: Dictionary = dm.get_current_node()
	assert_false(bool(last.get("narration", true)), "El tercer paràgraf torna a ser de l'NPC")
	assert_eq(String(last.get("speaker", "")), "Prova", "El tercer paràgraf torna a dir-lo l'NPC")
	dm.free()


func test_all_paragraph_speakers_are_aligned() -> void:
	var dir := DirAccess.open("res://dialogues")
	assert_true(dir != null, "Ha d'existir la carpeta de diàlegs")
	if dir == null:
		return
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(".json"):
			var dlg := _load_json("res://dialogues/" + fname)
			var nodes: Variant = dlg.get("nodes", {})
			if nodes is Dictionary:
				for node_id in nodes:
					var node: Variant = (nodes as Dictionary)[node_id]
					if not (node is Dictionary):
						continue
					var d: Dictionary = node as Dictionary
					if not d.has("paragraph_speakers"):
						continue
					var speakers: Variant = d.get("paragraph_speakers", [])
					assert_true(speakers is Array,
						"paragraph_speakers ha de ser una llista a %s/%s" % [fname, node_id])
					if not (speakers is Array):
						continue
					var paragraphs := _split_paragraphs(String(d.get("text", "")))
					assert_eq((speakers as Array).size(), paragraphs.size(),
						"Els parlants han de coincidir amb els paràgrafs a %s/%s" % [fname, node_id])
					for value in (speakers as Array):
						assert_true(value is String and String(value).strip_edges() != "",
							"Cada parlant ha de ser un text no buit a %s/%s" % [fname, node_id])
		fname = dir.get_next()
	dir.list_dir_end()


func test_capella_public_events_have_no_narrator_and_use_visual_beats() -> void:
	var public_nodes := [
		"successio_andres_acte", "successio_andres_acte_fort",
		"successio_andres_acte_sincer", "successio_andres_acte_dubte",
		"successio_andres_sense_pilar", "successio_andres_final",
		"successio_andres_final_acte", "successio_andres_final_sincer",
		"successio_andres_proclama_sense_pilar",
	]
	var dlg := _load_json(CAPELLA_PATH)
	var nodes: Dictionary = dlg.get("nodes", {})
	for node_id in public_nodes:
		var node: Dictionary = nodes.get(node_id, {}) as Dictionary
		assert_true(not node.is_empty(), "Ha d'existir el node %s" % node_id)
		assert_false(node.has("paragraph_speakers"),
			"%s no ha de repartir veus amb paragraph_speakers" % node_id)
		assert_false(String(node.get("text", "")).contains("diu una dona gran"),
			"%s no ha de portar narració dins del text" % node_id)
		assert_true(bool(node.get("ambient", false)),
			"%s ha de marcar-se com a escena ambiental" % node_id)

	var events := _load_json(ACTE_PUBLIC_PATH)
	var cast: Dictionary = events.get("cast", {}) as Dictionary
	assert_false(cast.has(NARRATOR), "El repartiment no pot tenir cap narrador")
	assert_true(cast.has("rector") and cast.has("congregacio"),
		"El repartiment ha de tenir Rector i Congregació")
	var event_nodes: Dictionary = events.get("nodes", {}) as Dictionary
	for node_id in public_nodes:
		assert_true(event_nodes.has(node_id),
			"Falta l'escena ambiental %s a acte_public_andres.json" % node_id)
		var spec: Dictionary = event_nodes.get(node_id, {}) as Dictionary
		var beats: Array = spec.get("beats", []) as Array
		assert_true(not beats.is_empty(), "%s ha de tenir beats visuals" % node_id)
		for raw_beat in beats:
			var beat: Dictionary = raw_beat as Dictionary
			var speaker := String(beat.get("speaker", ""))
			assert_true(cast.has(speaker),
				"El beat de %s parla amb un personatge del repartiment (%s)" % [node_id, speaker])
			assert_true(speaker != NARRATOR,
				"Cap beat de %s pot ser del narrador" % node_id)
			if beat.has("focus"):
				assert_true(cast.has(String(beat.get("focus", ""))),
					"El focus de %s ha de ser un personatge del repartiment" % node_id)

	# La frase de la dona gran i «I jo també» es reparteixen entre personatges reals.
	var act_beats: Array = (event_nodes.get("successio_andres_acte", {}) as Dictionary).get("beats", [])
	var woman_line := false
	for raw_beat in act_beats:
		var beat2: Dictionary = raw_beat as Dictionary
		if String(beat2.get("speaker", "")) == "dona_gran" \
				and String(beat2.get("text", "")).contains("No volem canviar un Alcalde per un rector"):
			woman_line = true
	assert_true(woman_line, "La dona gran ha de dir la seva frase com un personatge real")
	var act: Dictionary = nodes.get("successio_andres_acte", {}) as Dictionary
	assert_eq(String(act.get("text", "")), "I jo també.",
		"«I jo també» és la rèplica del Rector que obre la decisió")
	var fort: Dictionary = nodes.get("successio_andres_acte_fort", {}) as Dictionary
	assert_eq(String(fort.get("text", "")), "",
		"El resultat fort és una escena visual sense text de narrador al node")


func test_screen_displays_narration_label_and_keeps_npc_name() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := DialogueScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen._on_dialogue_started(&"capella", "Rector Andrés")
	screen._on_dialogue_updated({
		"text": "La dona gran no aparta la mirada.",
		"speaker": "",
		"narration": true,
		"npc_voice": false,
		"npc_id": "capella",
		"node_id": "n1",
		"paragraph_index": 0,
	}, [])
	assert_eq(screen._name_label.text, "NARRACIÓ",
		"El paràgraf narrat no s'ha de signar amb el nom del Rector")
	screen._on_dialogue_updated({
		"text": "I jo també.",
		"speaker": "Rector Andrés",
		"narration": false,
		"npc_voice": true,
		"npc_id": "capella",
		"node_id": "n1",
		"paragraph_index": 1,
	}, [])
	assert_eq(screen._name_label.text, "RECTOR ANDRÉS",
		"El paràgraf parlat sí que ha de mostrar el nom del Rector")
	# Sense això el modal queda obert i congela els NPC de les suites següents.
	screen._on_dialogue_ended()
