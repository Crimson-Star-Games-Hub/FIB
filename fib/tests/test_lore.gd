@tool
extends McpTestSuite
## Proves del canon d'El Raso i de les regles de diàleg:
## - cap NPC viu no recorda el món anterior a l'Apocalipsi;
## - el lore només surt darrere de preguntes opcionals;
## - les branques de lore respecten el canon (Vàndalos, Alcalde i Carlos);
## - la guia de diàlegs existeix i està indexada.

const GUIDE_PATH := "res://documentation/FIB/Guia de diàlegs i lore.md"
const INDEX_PATH := "res://documentation/FIB/Inici.md"

## Diàlegs del joc principal (post-apocalíptics). Els de la mansió queden fora
## perquè la missió del Banquet passa abans del col·lapse.
const POST_APOCALYPSE := [
	"alcalde", "carlos", "doctor_garcia", "capella", "feligres",
	"habitant_raso", "pilar",
	"sargento", "guarda_ajuntament", "raso_vei", "raso_pescador",
	"raso_saunquejador", "raso_treballador", "raso_jove", "raso_guarda",
	"elias", "jonatan", "maria_motel",
]

## Fitxers que tenen una branca opcional `passat` sobre la història d'El Raso.
const LORE_FILES := [
	"raso_vei", "raso_pescador", "raso_saunquejador", "raso_treballador",
	"raso_jove", "sargento", "guarda_ajuntament", "capella", "feligres",
	"habitant_raso", "pilar", "carlos",
]

## Frases que delaten un record personal del món anterior a l'Apocalipsi.
const BANNED_LIVING_MEMORY := [
	"ordenat molt abans",
	"abans que el món s'enfonsés",
	"la meva mare me'n parlava",
	"quan teníem vertibirds",
	"abans hi havia policies",
	"des que va caure el virus",
]


func suite_name() -> String:
	return "lore"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_dialogue(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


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


func test_all_dialogues_are_valid_json() -> void:
	var paths := _dialogue_paths()
	assert_true(paths.size() >= 20, "Hi ha d'haver un bon grapat de diàlegs")
	for path in paths:
		var parsed: Variant = JSON.parse_string(_read_text(path))
		assert_true(parsed is Dictionary, "JSON invàlid a " + path)
		if parsed is Dictionary:
			var dlg: Dictionary = parsed as Dictionary
			# Les converses ambientals tenen un format propi (conversations).
			if dlg.has("conversations"):
				continue
			assert_true(String(dlg.get("npc_id", "")) != "",
				"Falta npc_id a " + path)
			assert_true(String(dlg.get("start_node", "")) != "",
				"Falta start_node a " + path)


func test_no_personal_pre_apocalypse_memories() -> void:
	for id in POST_APOCALYPSE:
		var path := "res://dialogues/%s.json" % id
		var text := _read_text(path).to_lower()
		assert_true(text != "", "Falta el diàleg " + path)
		for banned in BANNED_LIVING_MEMORY:
			assert_false(text.contains(banned),
				"%s fa parlar un NPC com si hagués viscut abans de l'Apocalipsi: «%s»" % [path, banned])


func test_doctor_history_explains_the_vandal_takeover() -> void:
	var dlg := _load_dialogue("res://dialogues/doctor_garcia.json")
	var nodes: Dictionary = dlg.get("nodes", {})
	assert_has_key(nodes, "historia", "El metge ha de poder explicar la història del Raso")
	var text := String((nodes.get("historia", {}) as Dictionary).get("text", ""))
	assert_contains(text, "Vàndalos", "La història ha de parlar dels Vàndalos")
	assert_contains(text, "Alcalde", "La història ha de parlar de l'Alcalde")
	assert_contains(text, "Carlos", "La història ha de dir que en Carlos hi va tenir un paper")
	assert_contains(text, "Ningú", "Ningú no ha de saber qui són l'Alcalde i en Carlos")
	assert_contains(text, "afores", "Els Vàndalos supervivents han de fugir a les afores")


func test_lore_branches_follow_the_canon() -> void:
	for id in LORE_FILES:
		var dlg := _load_dialogue("res://dialogues/%s.json" % id)
		var nodes: Dictionary = dlg.get("nodes", {})
		assert_has_key(nodes, "passat", "Falta la branca opcional 'passat' a " + id)
		var text := String((nodes.get("passat", {}) as Dictionary).get("text", ""))
		assert_contains(text, "Vàndalos", "La branca 'passat' de %s ha de parlar dels Vàndalos" % id)
		assert_contains(text, "Alcalde", "La branca 'passat' de %s ha de parlar de l'Alcalde" % id)
		assert_contains(text, "Carlos", "La branca 'passat' de %s ha de parlar d'en Carlos" % id)


func test_lore_is_only_behind_optional_questions() -> void:
	for id in LORE_FILES:
		var dlg := _load_dialogue("res://dialogues/%s.json" % id)
		var nodes: Dictionary = dlg.get("nodes", {})
		var start_id := String(dlg.get("start_node", ""))
		var start_node: Dictionary = nodes.get(start_id, {}) as Dictionary
		var start_text := String(start_node.get("text", ""))
		assert_false(start_text.to_lower().contains("vàndal"),
			"El lore no pot sortir a la salutació de " + id)
		assert_false(start_text.contains("Carlos"),
			"El lore no pot sortir a la salutació de " + id)
		var found := false
		for raw in start_node.get("choices", []):
			if not (raw is Dictionary):
				continue
			var choice: Dictionary = raw as Dictionary
			if str(choice.get("next", "")) != "passat":
				continue
			found = true
			assert_contains(str(choice.get("label", "")), "?",
				"La pregunta de lore de %s ha de ser una pregunta explícita" % id)
		assert_true(found, "La branca 'passat' de %s ha de ser opcional" % id)


func test_guide_documents_the_rules_and_is_indexed() -> void:
	assert_true(FileAccess.file_exists(GUIDE_PATH),
		"Ha d'existir la Guia de diàlegs i lore")
	var guide := _read_text(GUIDE_PATH)
	assert_contains(guide, "150", "La guia ha d'explicar que l'Apocalipsi fa ~150 anys")
	assert_contains(guide, "lore dump", "La guia ha de prohibir el lore dump")
	assert_contains(guide, "Vàndalos", "La guia ha de recollir el canon dels Vàndalos")
	assert_contains(guide, "Carlos", "La guia ha de recollir el paper d'en Carlos")
	assert_contains(guide, "opcional", "La guia ha d'explicar que el lore va darrere de preguntes")

	var index := _read_text(INDEX_PATH)
	assert_contains(index, "Guia de diàlegs i lore",
		"La guia ha d'estar enllaçada a Inici.md")
