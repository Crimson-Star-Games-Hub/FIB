class_name DroneDialogueTopic
extends RefCounted
## Tema compartit de **sorolls estranys i coses voladores**.
##
## Quan el jugador ha vist un dron, ja ha parlat amb l'Alcalde i l'Inhibidor
## encara no està actiu, els NPC amb `drone_topic` al seu JSON reben una
## pregunta comuna al node inicial. La resposta depèn de la categoria:
## `ignorant`, `ha_sentit` o `evasiu`. Les línies concretes de cada NPC es
## poden sobreescriure a `lines` del fitxer compartit.
##
## `DialogueManager.start_dialogue()` crida `merge()` abans de mostrar el
## primer node. La lògica viu aquí per no engrandir més el gestor de diàlegs.

const TOPIC_PATH := "res://dialogues/topics/drons_sorolls.json"
const RESPONSE_NODE := "__drons_sorolls_resposta"

## Caché del fitxer compartit (es llegeix un sol cop per sessió).
static var _cache: Dictionary = {}


## Carrega (i memoritza) el tema compartit.
static func load_topic() -> Dictionary:
	if not _cache.is_empty():
		return _cache
	if not FileAccess.file_exists(TOPIC_PATH):
		return {}
	var f := FileAccess.open(TOPIC_PATH, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		_cache = parsed as Dictionary
	return _cache


## Afegeix al node inicial del diàleg la pregunta sobre sorolls estranys i la
## resposta que li toca segons `drone_topic`. La pregunta s'amaga si el jugador
## no ha vist cap dron, no ha parlat amb l'Alcalde, ja ha activat l'Inhibidor,
## l'Alcalde ja li ha demanat que ho deixi estar o ja ha preguntat a aquest
## mateix NPC.
static func merge(dlg: Dictionary, start_node: String, npc_id: String, npc_name: String) -> void:
	var category := String(dlg.get("drone_topic", ""))
	if category.is_empty():
		return
	var nodes: Dictionary = dlg.get("nodes", {})
	var start: Dictionary = nodes.get(start_node, {})
	if start.is_empty() or bool(start.get("no_drone_topic", false)):
		return
	var topic := load_topic()
	if topic.is_empty():
		return
	var categories: Dictionary = topic.get("categories", {})
	var template: Dictionary = categories.get(category, {})
	if template.is_empty():
		return

	var asked_flag := "drons_preguntat_" + npc_id
	var all_conditions: Array = []
	var requires: Variant = topic.get("requires", [])
	if requires is Array:
		all_conditions = (requires as Array).duplicate(true)
	all_conditions.append({"flag": asked_flag, "value": false})

	var start_choices: Array = start.get("choices", [])
	start_choices.append({
		"label": String(topic.get("question", "Has sentit res estrany últimament?")),
		"next": RESPONSE_NODE,
		"condition": {"all": all_conditions},
		"effects": [
			{"flag": "preguntes_drons", "value": true},
			{"flag": "alcalde_drons_pendent", "value": true},
			{"flag": asked_flag, "value": true},
		],
	})
	start["choices"] = start_choices
	nodes[start_node] = start

	var response: Dictionary = template.duplicate(true)
	response["speaker"] = npc_name
	var custom_lines: Dictionary = topic.get("lines", {})
	if custom_lines.has(npc_id):
		response["text"] = String(custom_lines[npc_id])
	var return_to_start := bool(template.get("return_to_start", true))
	var response_choices: Array = response.get("choices", [])
	for choice in response_choices:
		if choice is Dictionary:
			(choice as Dictionary)["next"] = start_node if return_to_start else null
	response["choices"] = response_choices
	nodes[RESPONSE_NODE] = response
	dlg["nodes"] = nodes
