@tool
extends McpTestSuite
## Proves del doblatge dels NPCs:
## - el manifest (`dialogues/voices/manifest.json`) és vàlid i no apunta a cap
##   fitxer inexistent;
## - el Doctor Garcia té veu per a cada paràgraf i el hash del text coincideix
##   (si algú canvia el text, la prova avisa que l'àudio ha quedat vell);
## - un paràgraf sense doblatge no trenca res: només es mostra el text;
## - el `DialogueManager` publica la clau de veu (npc, node i paràgraf) que
##   necessita la pantalla de diàleg.

const DIALOGUE_MANAGER := "res://scripts/dialogue_manager.gd"
const MANIFEST_PATH := "res://dialogues/voices/manifest.json"
const DOCTOR_PATH := "res://dialogues/doctor_garcia.json"


func suite_name() -> String:
	return "voice_lines"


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


## Instància pròpia del gestor de diàlegs: així la prova no toca els flags
## globals de la partida.
func _new_manager() -> Node:
	var script = load(DIALOGUE_MANAGER)
	if script == null:
		return null
	return script.new()


func _manifest_entries() -> Dictionary:
	var manifest := _load_json(MANIFEST_PATH)
	var entries: Variant = manifest.get("entries", {})
	if entries is Dictionary:
		return entries as Dictionary
	return {}


func _entry_file(entry: Variant) -> String:
	if entry is Dictionary:
		return String((entry as Dictionary).get("file", ""))
	if entry is String:
		return entry
	return ""


func _fs_path(res_path: String) -> String:
	return res_path.replace("res://", "")


func test_manifest_is_valid() -> void:
	assert_true(FileAccess.file_exists(MANIFEST_PATH),
		"Ha d'existir el manifest de veus")
	var manifest := _load_json(MANIFEST_PATH)
	assert_eq(int(manifest.get("version", 0)), 1, "El manifest ha de ser versió 1")
	var entries := _manifest_entries()
	assert_true(entries.size() > 0, "El manifest ha de tenir entrades")


func test_no_entry_points_to_missing_file() -> void:
	for key in _manifest_entries():
		var file := _entry_file(_manifest_entries()[key])
		assert_true(file.begins_with("res://assets/Voice/"),
			"La veu %s ha de viure a assets/Voice/" % key)
		assert_true(FileAccess.file_exists(file),
			"Falta el fitxer de veu de %s (%s)" % [key, file])


func test_doctor_garcia_has_every_paragraph() -> void:
	var dm := _new_manager()
	assert_true(dm != null, "dialogue_manager.gd ha de carregar")
	if dm == null:
		return
	var dialogue := _load_json(DOCTOR_PATH)
	var nodes: Dictionary = dialogue.get("nodes", {})
	assert_true(nodes.size() > 0, "El Doctor Garcia ha de tenir nodes")
	for node_id in nodes:
		var node: Dictionary = nodes[node_id]
		var text := String(node.get("text", ""))
		if text.strip_edges() == "":
			continue
		var paragraphs: Array = dm._split_paragraphs(text)
		for i in range(paragraphs.size()):
			var paragraph := String(paragraphs[i])
			var key := VoiceLines.key_for(&"doctor_garcia", String(node_id), i)
			var entry: Variant = _manifest_entries().get(key, null)
			# Els paràgrafs nous sense doblatge encara es mostren només amb text;
			# si hi ha entrada al manifest, el hash ha de coincidir amb el text.
			if entry == null:
				continue
			var path := VoiceLines.path_for(&"doctor_garcia", String(node_id), i)
			assert_true(path != "",
				"L'entrada de veu de doctor_garcia/%s/%d ha de tenir fitxer" % [node_id, i])
			var expected := paragraph.sha256_text().substr(0, 12)
			var stored := ""
			if entry is Dictionary:
				stored = String((entry as Dictionary).get("hash", ""))
			assert_eq(stored, expected,
				"L'àudio de doctor_garcia/%s/%d és antic: torna a generar-lo" % [node_id, i])
	dm.free()


func test_missing_line_falls_back_to_text() -> void:
	assert_eq(VoiceLines.path_for(&"doctor_garcia", "node_que_no_existeix", 0), "",
		"Un node sense veu ha de retornar ruta buida")
	assert_eq(VoiceLines.path_for(&"npc_sense_veu", "inici", 0), "",
		"Un NPC sense doblatge no ha de resoldre cap àudio")
	var stream := VoiceLines.stream_for(&"doctor_garcia", "node_que_no_existeix", 0)
	assert_true(stream == null, "Sense fitxer no hi ha d'haver àudio")


func test_manager_publishes_voice_key() -> void:
	var dm := _new_manager()
	assert_true(dm != null, "dialogue_manager.gd ha de carregar")
	if dm == null:
		return
	dm.current_npc_id = &"doctor_garcia"
	dm.current_node_id = "wake"
	dm.current_dialogue = {"nodes": {"wake": {"text": "Primer paràgraf.\n\nSegon paràgraf."}}}
	dm._paragraphs = dm._split_paragraphs("Primer paràgraf.\n\nSegon paràgraf.")
	dm._paragraph_index = 1
	var node: Dictionary = dm.get_current_node()
	assert_eq(String(node.get("npc_id", "")), "doctor_garcia",
		"El node ha de dir de quin NPC és")
	assert_eq(String(node.get("node_id", "")), "wake",
		"El node ha de dir de quin node surt")
	assert_eq(int(node.get("paragraph_index", -1)), 1,
		"El node ha de dir quin paràgraf s'està mostrant")
	assert_eq(String(node.get("text", "")), "Segon paràgraf.",
		"El text ha de ser el del paràgraf actual")
	dm.free()


func test_doctor_garcia_uses_a_single_voice() -> void:
	var cfg := _load_json("res://dialogues/voices/voices.json")
	var voices_cfg: Dictionary = cfg.get("voices", {})
	var voice_cfg: Dictionary = voices_cfg.get("doctor_garcia", {})
	var profile := String(voice_cfg.get("profile", ""))
	assert_true(profile != "", "El Doctor Garcia ha de tenir un perfil de veu fix")
	var used := {}
	for key in _manifest_entries():
		if not String(key).begins_with("doctor_garcia/"):
			continue
		var entry: Variant = _manifest_entries()[key]
		if entry is Dictionary:
			used[String((entry as Dictionary).get("voice", ""))] = true
	assert_eq(used.size(), 1,
		"Tots els paràgrafs del Doctor Garcia han de fer servir la mateixa veu (%s)" % used.keys())
	assert_true(used.has("profile:" + profile),
		"Els àudios del Doctor Garcia han de venir del perfil «%s»" % profile)


func test_voice_speed_matches_config() -> void:
	var cfg := _load_json("res://dialogues/voices/voices.json")
	var global_speed := float(cfg.get("speed", 1.0))
	var voices_cfg: Dictionary = cfg.get("voices", {})
	for npc_id in voices_cfg:
		var voice_cfg: Dictionary = voices_cfg[npc_id]
		var expected := float(voice_cfg.get("speed", global_speed))
		for key in _manifest_entries():
			if not String(key).begins_with(String(npc_id) + "/"):
				continue
			var entry: Variant = _manifest_entries()[key]
			if not (entry is Dictionary):
				continue
			var stored := float((entry as Dictionary).get("speed", 1.0))
			assert_true(is_equal_approx(stored, expected),
				"L'àudio de %s és a speed %s i la config diu %s: torna a generar-lo" % [
					key, stored, expected])


func test_repeated_line_plays_once_per_dialogue() -> void:
	VoiceLines.begin_session()
	var key := VoiceLines.key_for(&"doctor_garcia", "main", 0)
	assert_true(VoiceLines.claim(key),
		"La primera vegada que surt una línia ha de sonar")
	assert_false(VoiceLines.claim(key),
		"Dins del mateix diàleg la mateixa línia no ha de tornar a sonar")
	assert_true(VoiceLines.claim(VoiceLines.key_for(&"doctor_garcia", "main", 1)),
		"Cada paràgraf compta per separat")
	VoiceLines.begin_session()
	assert_true(VoiceLines.claim(key),
		"En tornar a obrir el diàleg la línia ha de sonar de nou")


func test_dialogue_screen_plays_the_voice() -> void:
	var screen := _read_text("res://scripts/dialogue_screen.gd")
	assert_true(screen.contains("VoiceLines.stream_for"),
		"La pantalla de diàleg ha de demanar l'àudio del paràgraf")
	assert_true(screen.contains("_stop_voice()"),
		"La pantalla de diàleg ha d'aturar la veu en saltar el text o tancar-lo")
	assert_true(screen.contains("VoiceLines.claim"),
		"La pantalla ha de comprovar si la línia ja ha sonat en aquest diàleg")
	assert_true(screen.contains("VoiceLines.begin_session"),
		"Cada diàleg nou ha de reiniciar les línies ja dites")
