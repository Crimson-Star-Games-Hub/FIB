@tool
extends McpTestSuite
## Workflow de revisió de diàlegs (fase 1): cada JSON de `res://dialogues/`
## porta un camp `_review` (estat, zona, origen) que NO usa el joc, el
## registre es genera amb `tools/dialogue_review.py register` i l'estructura
## (start_node, next) ha de continuar sent vàlida. L'eina completa també es
## pot passar per separat: `python3 fib/tools/dialogue_review.py check`.

const REGISTRY_PATH := "res://documentation/FIB/Registre de diàlegs.md"
const GUIDE_PATH := "res://documentation/FIB/Guia de diàlegs i lore.md"
const INDEX_PATH := "res://documentation/FIB/Inici.md"
const STATES := ["pending", "draft", "reviewed", "locked"]


func suite_name() -> String:
	return "dialogue_review"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _dialogue_paths() -> Array:
	var out: Array = []
	var dir := DirAccess.open("res://dialogues")
	if dir == null:
		return out
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if not dir.current_is_dir() and fname.ends_with(".json"):
			out.append("res://dialogues/" + fname)
		fname = dir.get_next()
	dir.list_dir_end()
	return out


func _load(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	return parsed as Dictionary if parsed is Dictionary else {}


func test_every_dialogue_has_a_review_state() -> void:
	var paths := _dialogue_paths()
	assert_true(paths.size() >= 20, "Hi ha d'haver un bon grapat de diàlegs")
	for path in paths:
		var dlg := _load(path)
		assert_true(dlg.has("_review"), "Falta `_review` a `%s` (executa dialogue_review.py seed)" % path)
		if not dlg.has("_review"):
			continue
		var rev: Dictionary = dlg["_review"]
		assert_contains(STATES, String(rev.get("state", "")),
			"Estat de revisió no vàlid a `%s`" % path)
		assert_true(String(rev.get("zone", "")).strip_edges() != "",
			"`_review.zone` buida a `%s`" % path)


func test_links_stay_valid() -> void:
	for path in _dialogue_paths():
		var dlg := _load(path)
		if dlg.has("conversations"):
			continue
		var nodes: Dictionary = dlg.get("nodes", {})
		assert_has_key(nodes, String(dlg.get("start_node", "")),
			"`start_node` inexistent a `%s`" % path)
		for node_id in nodes:
			var node: Dictionary = nodes[node_id]
			for choice in node.get("choices", []):
				if not (choice is Dictionary):
					continue
				var next_id: String = str((choice as Dictionary).get("next", ""))
				if next_id == "" or next_id == "<null>":
					continue
				assert_has_key(nodes, next_id,
					"`%s` de `%s` apunta a un node inexistent" % [path, node_id])


func test_registry_is_generated_and_complete() -> void:
	assert_true(FileAccess.file_exists(REGISTRY_PATH),
		"Falta el registre de diàlegs (executa dialogue_review.py register)")
	var registry := _read_text(REGISTRY_PATH)
	assert_contains(registry, "Pàgina generada",
		"El registre ha de dir que és generat, no editable a mà")
	for path in _dialogue_paths():
		var stem: String = (path as String).get_file().trim_suffix(".json")
		var dlg := _load(path)
		var npc_id := String(dlg.get("npc_id", stem))
		assert_contains(registry, "`%s`" % npc_id,
			"El diàleg `%s` falta al registre" % npc_id)


func test_workflow_is_documented_and_indexed() -> void:
	var guide := _read_text(GUIDE_PATH)
	assert_contains(guide, "dialogue_review.py",
		"La guia ha d'explicar l'eina de revisió de diàlegs")
	assert_contains(guide, "mark-reviewed",
		"La guia ha d'explicar com es marca un diàleg revisat")
	assert_contains(guide, "dialogue_editor.py",
		"La guia ha d'explicar l'editor local de textos")
	var index := _read_text(INDEX_PATH)
	assert_contains(index, "Registre de diàlegs",
		"El registre ha d'estar enllaçat a Inici.md")
