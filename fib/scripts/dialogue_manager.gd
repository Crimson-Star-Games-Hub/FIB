extends Node
## Gestor de diàlegs estil Fallout: carrega diàlegs des de fitxers JSON
## (fàcils d'editar manualment), avalua condicions per a les respostes i
## aplica efectes (XP, Vaines, objectes, flags de missió).
##
## Els diàlegs es guarden a `res://dialogues/{npc_id}.json`. Les claus i
## valors es documenten a `dialogues/exemple.json`.

signal dialogue_started(npc_id: StringName, npc_name: String)
signal dialogue_updated(node: Dictionary, available: Array)
signal dialogue_ended
signal flag_changed(flag: String, value: Variant)
## Emès quan una resposta del diàleg demana iniciar un combat (`action: "combat"`).
## El combat contra NPCs encara no està implementat; el senyal deixa el ganxo
## preparat perquè un director de combat futur el pugui escoltar.
signal combat_requested(npc_id: StringName)
## Emès quan una resposta demana obrir la botiga d'un venedor (`action:
## "open_shop"`). Porta l'id del venedor (per defecte, el `dialogue_id` de l'NPC).
signal shop_requested(vendor_id: StringName)
## Emès quan un traginer ofereix lloc a la caravana (`action: "open_caravan"`): el HUD obre el mapa.
signal caravan_requested
## Emès quan un diàleg demana mostrar una crònica/epíleg (`action: "epilogue"`).
## El HUD l'escolta i obre el text amb el lector de documents.
signal epilogue_requested(epilogue_id: StringName)
## Emès quan un diàleg dona algo al jugador (objectes, Vaines, XP o curació).
## El HUD l'escolta i mostra un avís del que s'ha rebut, també amb el diàleg
## encara obert.
signal rewards_received(rewards: Array)


## Crònica que encara no s'ha llegit. És un flag perquè no es perdi si mentrestant es canvia d'escena o
## es desa: la Successió pot vèncer amb el jugador de viatge.
const PENDING_CHRONICLE_FLAG := "cronica_pendent"


## Demana mostrar una crònica/epíleg (final d'un diàleg o termini de Successió vençut). El HUD l'obre
## quan no hi ha cap modal, sigui on sigui el jugador, i mai no el mou de lloc.
func request_epilogue(epilogue_id: StringName) -> void:
	if epilogue_id == &"":
		return
	set_flag(PENDING_CHRONICLE_FLAG, String(epilogue_id))
	epilogue_requested.emit(epilogue_id)


func pending_chronicle() -> StringName:
	return StringName(String(flags.get(PENDING_CHRONICLE_FLAG, "")))


func clear_pending_chronicle() -> void:
	flags.erase(PENDING_CHRONICLE_FLAG)


## Demana obrir la botiga d'un venedor sense passar per cap diàleg (NPCs que
## encara no tenen diàleg escrit però ja poden vendre). El HUD escolta
## `shop_requested` i obre `ShopScreen`.
func request_shop(vendor_id: StringName) -> void:
	if vendor_id == &"":
		return
	shop_requested.emit(vendor_id)
## Emès quan una resposta demana sortir d'una casa on t'han enxampat (`action:
## "leave_house"`). El director de la casa decideix on col·locar el jugador i
## si cal barrar la porta.
signal house_exit_requested

const DIALOGUE_DIR := "res://dialogues/"
## Valor reservat de `paragraph_speakers` que marca un paràgraf com a
## narració (no el diu cap personatge: la pantalla el mostra com a NARRACIÓ i
## el doblatge no li assigna la veu de l'NPC).
const NARRATOR_SPEAKER := "narrador"
## Sortida de l'Alcalde de l'Ajuntament: el flag pendent arma un termini d'un
## dia de joc complet (24 h de `DayNight`) durant el qual l'Alcalde continua al
## seu despatx. Només en complir-se el termini s'activa `alcalde_marxat`.
const MAYOR_LEAVING_FLAG := "alcalde_sortida_pendent"
const MAYOR_LEFT_FLAG := "alcalde_marxat"
const MAYOR_DEPARTURE_DEADLINE_FLAG := "alcalde_sortida_objectiu_h"
const MAYOR_DEPARTURE_HOURS := 24.0
## L'emboscada de la Venta del Contador, a mig camí de Granada: l'Alcalde hi arriba a peu al cap d'un dia i
## s'hi fa fort tota una nit contra quatre androides de la Guàrdia Atlàntica. En tomba tres; el quart el mata i
## s'endú només la peça. Vegeu [[Missions principals]].
const MAYOR_AMBUSH_FLAG := "alcalde_emboscat"
const MAYOR_AMBUSH_DEADLINE_FLAG := "alcalde_emboscada_objectiu_h"
## Vint-i-dues hores de camí (110 km) i una nit de setge.
const MAYOR_AMBUSH_HOURS := 30.0
## El jugador ja sap que a la venta ha passat alguna cosa: algú l'hi ha dit o ho ha vist. Comença `rastre_alcalde`.
const MAYOR_NEWS_FLAG := "alcalde_noticia"
const MAYOR_SEEN_FLAG := "alcalde_vist"
const MAYOR_INN := &"venta_contador"
## Cadàver persistent: assegut contra la paret de la venta, de cara a la carretera. El crea
## `venta_contador_spawner.gd`.
const MAYOR_CORPSE_ID := &"alcalde_bosc"
const MAYOR_CORPSE_POS := Vector3(17.55, 0.06, 3.9)
const MAYOR_CORPSE_YAW := PI * 0.5

## Mòdul del tema compartit dels drons. Es carrega per ruta perquè funcioni
## també en execucions headless sense la caché de classes globals de l'editor.
const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")
const DroneDialogueTopicScript := preload("res://scripts/drone_dialogue_topic.gd")

var current_npc_id: StringName = &""
var current_npc_name: String = ""
var current_dialogue: Dictionary = {}
var current_node_id: String = ""
var flags: Dictionary = {}
## Estat del joc injectable per a les proves. Si és null, es resol l'autoload
## `GameState` de l'arbre (igual que fa `QuestManager`).
var game_state: GameState = null
## Gestor de missions injectable per a les proves. Si és null, es resol
## l'autoload `QuestManager`.
var quest_manager: QuestManager = null


## Quan l'autoload arrenca, escolta el rellotge per fer efectiu el termini de
## sortida de l'Alcalde encara que el jugador sigui fora i no obri cap diàleg.
func _ready() -> void:
	_connect_day_night()


func _connect_day_night() -> void:
	var clock := _day_night()
	if clock != null and clock.has_signal("hour_changed") \
			and not clock.hour_changed.is_connected(_on_day_night_hour_changed):
		clock.hour_changed.connect(_on_day_night_hour_changed)


## Comprovació contínua per si el rellotge avança sense emetre el senyal
## horari (per exemple, un salt exacte de 24 h o una càrrega).
func _process(_delta: float) -> void:
	if bool(flags.get(MAYOR_LEAVING_FLAG, false)) \
			and not bool(flags.get(MAYOR_LEFT_FLAG, false)):
		resolve_mayor_departure()
	if bool(flags.get(MAYOR_LEFT_FLAG, false)) \
			and not bool(flags.get(MAYOR_AMBUSH_FLAG, false)):
		resolve_mayor_ambush()


func _on_day_night_hour_changed(_hour: int, _day: int) -> void:
	resolve_mayor_departure()
	resolve_mayor_ambush()


# --- Càrrega -----------------------------------------------------------------

## Carrega un diàleg des del fitxer JSON. Retorna el diccionari o {} si falla.
func load_dialogue(npc_id: StringName) -> Dictionary:
	var path := DIALOGUE_DIR + String(npc_id) + ".json"
	if not FileAccess.file_exists(path):
		push_warning("DialogueManager: no existeix %s" % path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_warning("DialogueManager: no s'ha pogut obrir %s" % path)
		return {}
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_warning("DialogueManager: JSON invàlid a %s" % path)
		return {}
	return parsed as Dictionary


# --- Flux de diàleg ----------------------------------------------------------

## Inicia un diàleg amb un NPC. Retorna cert si s'ha pogut carregar.
func start_dialogue(npc_id: StringName, npc_name: String = "") -> bool:
	# Si el termini d'un dia ja s'ha complert, la sortida es dona per feta
	# abans de resoldre el node inicial. El simple fet de ser fora de
	# l'Ajuntament no l'avança.
	resolve_mayor_departure()
	resolve_mayor_ambush()
	var dlg := load_dialogue(npc_id)
	if dlg.is_empty():
		return false
	var start_node := _resolve_start_node(dlg, String(dlg.get("start_node", "")))
	return _start_loaded_dialogue(dlg, npc_id, npc_name, start_node)


## Inicia un diàleg en un node concret, sense passar per `condition_start`.
## S'usa per encadenar una conversa ambiental amb el diàleg normal del mateix
## NPC (per exemple, després d'un discurs del Rector Andrés).
func start_dialogue_at(npc_id: StringName, npc_name: String, node_id: String) -> bool:
	var dlg := load_dialogue(npc_id)
	if dlg.is_empty() or not (dlg.get("nodes", {}) as Dictionary).has(node_id):
		return false
	return _start_loaded_dialogue(dlg, npc_id, npc_name, node_id)


## Retorna quin node inicial triaria `start_dialogue()` per a aquest NPC,
## sense obrir cap diàleg ni modificar l'estat actual.
func peek_start_node(npc_id: StringName) -> String:
	resolve_mayor_departure()
	resolve_mayor_ambush()
	var dlg := load_dialogue(npc_id)
	if dlg.is_empty():
		return ""
	return _resolve_start_node(dlg, String(dlg.get("start_node", "")))


func _start_loaded_dialogue(dlg: Dictionary, npc_id: StringName, npc_name: String,
		start_node: String) -> bool:
	current_npc_id = npc_id
	current_npc_name = npc_name if npc_name != "" else String(dlg.get("display_name", npc_id))
	current_dialogue = dlg
	current_node_id = start_node
	if current_node_id == "" or not current_dialogue.get("nodes", {}).has(current_node_id):
		push_warning("DialogueManager: node inicial no trobat a %s" % npc_id)
		return false
	# Afegeix la pregunta comuna sobre sorolls i coses voladores si l'NPC té
	# una categoria assignada i el món ho permet (vegeu `drons_sorolls.json`).
	DroneDialogueTopicScript.merge(
		current_dialogue, current_node_id, String(current_npc_id), current_npc_name)
	_merge_other_topic()
	FineDialogueTopic.merge(current_dialogue, current_node_id, String(current_npc_id),
		current_npc_name)
	# Marca que s'ha parlat amb aquest NPC (per a missions de "coneix la gent").
	set_flag("met_" + String(current_npc_id), true)
	# El President, en ser parlat, marca la missió de finançament.
	if current_npc_id == &"vip_magnat":
		set_flag("talked_president", true)
	dialogue_started.emit(current_npc_id, current_npc_name)
	# Baixa una mica la música de fons mentre dura el diàleg.
	var _radio := _radio_node()
	if _radio != null and _radio.has_method("set_dialogue_active"):
		_radio.set_dialogue_active(true)
	_load_node(current_node_id)
	return true


## Retorna el node actual (text del paràgraf actual, speaker, choices).
func get_current_node() -> Dictionary:
	if current_dialogue.is_empty() or current_node_id == "":
		return {}
	var nodes: Dictionary = current_dialogue.get("nodes", {})
	var node: Dictionary = nodes.get(current_node_id, {}) as Dictionary
	var result := node.duplicate()
	result["text"] = _current_text()
	var speaker := _current_speaker(node)
	var base_speaker := String(node.get("speaker", current_npc_name))
	result["speaker"] = "" if speaker == NARRATOR_SPEAKER else speaker
	result["narration"] = speaker == NARRATOR_SPEAKER
	# Només els paràgrafs del propi NPC tenen la seva veu al doblatge.
	result["npc_voice"] = speaker != NARRATOR_SPEAKER and speaker == base_speaker \
		and _is_base_paragraph(node)
	# Clau de la veu: quin node i quin paràgraf s'està mostrant (VoiceLines).
	result["npc_id"] = String(current_npc_id)
	result["node_id"] = current_node_id
	result["paragraph_index"] = _paragraph_index
	return result


## Retorna les respostes disponibles per al node actual (filtrades per condicions).
## Si encara hi ha paràgrafs pendents, només es mostra "Continuar..." per avançar.
func get_available_choices() -> Array:
	if current_dialogue.is_empty() or current_node_id == "":
		return []
	var nodes: Dictionary = current_dialogue.get("nodes", {})
	var node: Dictionary = nodes.get(current_node_id, {}) as Dictionary
	# Si encara hi ha paràgrafs pendents, només oferim avançar.
	if _paragraph_index < _paragraphs.size() - 1:
		return [{"label": "Continuar...", "advance": true}]
	return available_choices_for(node)


## Respostes disponibles d'un node arbitrari (filtrades per condicions), sense
## dependre del diàleg actiu. La fa servir el director de l'acte públic.
func available_choices_for(node: Dictionary) -> Array:
	var choices: Array = node.get("choices", [])
	var available: Array = []
	var ignore_attr := _cheat_pass_speech_checks()
	for c in choices:
		if not (c is Dictionary):
			continue
		if _eval_condition(c.get("condition", null), ignore_attr):
			available.append(c)
	# Si no n'hi ha cap disponible, mostrem una opció per defecte de sortida.
	if available.is_empty():
		available.append({"label": "Continuar...", "next": null})
	return available


## Selecciona una resposta (per índex a la llista filtrada). Aplica efectes i
## navega al node següent (o tanca el diàleg).
##
## Suporta "skill checks": si la resposta té el camp `check`, s'avalua la
## condició. Si passa, es navega a `next` i s'apliquen `effects`; si falla,
## es navega a `next_fail` (o a `next`) i s'apliquen `fail_effects`.
var _paragraphs: Array = []
## Parlant de cada paràgraf (buit = el `speaker` del node; `narrador` = narració).
var _paragraph_speakers: Array[String] = []
var _paragraph_index: int = 0

func _split_paragraphs(text: String) -> Array:
	var result: Array = []
	for p in text.split("\n\n"):
		var trimmed := p.strip_edges()
		if trimmed != "":
			result.append(trimmed)
	if result.is_empty():
		result.append(text.strip_edges())
	return result


## Parlant de cada paràgraf. Per defecte tots parlen amb la veu del node
## (`speaker` o el nom de l'NPC); `paragraph_speakers` permet sobreescriure'l
## per paràgraf, i el valor `narrador` marca la narració.
func _resolve_paragraph_speakers(node: Dictionary, count: int) -> Array[String]:
	var out: Array[String] = []
	var default_speaker := String(node.get("speaker", current_npc_name))
	var raw: Variant = node.get("paragraph_speakers", [])
	var overrides: Array = raw if raw is Array else []
	for i in range(count):
		var speaker := default_speaker
		if i < overrides.size() and overrides[i] != null:
			var override := String(overrides[i]).strip_edges()
			if override != "":
				speaker = override
		out.append(speaker)
	return out


## Parlant del paràgraf actual: el de `_paragraph_speakers` o el del node.
func _current_speaker(node: Dictionary) -> String:
	if _paragraph_index >= 0 and _paragraph_index < _paragraph_speakers.size():
		var speaker := _paragraph_speakers[_paragraph_index]
		if speaker != "":
			return speaker
	return String(node.get("speaker", current_npc_name))

func _load_node(node_id: String) -> void:
	current_node_id = node_id
	if not current_dialogue.get("nodes", {}).has(node_id):
		end_dialogue()
		return
	var node: Dictionary = (current_dialogue.get("nodes", {}) as Dictionary).get(node_id, {}) as Dictionary
	_paragraphs = _split_paragraphs(_resolve_node_text(node))
	_paragraph_speakers = _resolve_paragraph_speakers(node, _paragraphs.size())
	_paragraph_index = 0
	_apply_effects(node.get("effects", []))
	# Els nodes també poden declarar una acció (per exemple, `action: "combat"`
	# al node final d'una branca «ATACAR»). Abans només es llegia a les
	# respostes, i l'Alcalde no arribava a començar el combat.
	var action := String(node.get("action", ""))
	if action != "":
		_handle_action(action, node)
		return
	_emit_update()

## Retorna el text efectiu del node. Si declara `text_variants`
## (`[{condition, text}]`), s'usa el primer text la condició del qual es compleix;
## si cap no encaixa, es fa servir `text`. Així un mateix node pot canviar el
## discurs segons si un personatge és viu o mort sense duplicar la conversa.
func _resolve_node_text(node: Dictionary) -> String:
	var variants: Variant = node.get("text_variants", [])
	if variants is Array:
		for raw in (variants as Array):
			if not (raw is Dictionary):
				continue
			var variant: Dictionary = raw as Dictionary
			if _eval_condition(variant.get("condition", null)):
				return String(variant.get("text", ""))
	return String(node.get("text", ""))


## Cert si el paràgraf que es mostra és el del text original del node: el
## doblatge només està gravat per a aquest, no per a les `text_variants`.
func _is_base_paragraph(node: Dictionary) -> bool:
	var base := _split_paragraphs(String(node.get("text", "")))
	return _paragraph_index < base.size() and base[_paragraph_index] == _current_text()


func _current_text() -> String:
	if _paragraphs.is_empty():
		return ""
	if _paragraph_index < 0 or _paragraph_index >= _paragraphs.size():
		_paragraph_index = _paragraphs.size() - 1
	return String(_paragraphs[_paragraph_index])

func has_pending_paragraphs() -> bool:
	return _paragraph_index < _paragraphs.size() - 1

func advance() -> void:
	if has_pending_paragraphs():
		_paragraph_index += 1
		_emit_update()

func select_choice(index: int) -> void:
	var available := get_available_choices()
	if index < 0 or index >= available.size():
		return
	var choice: Dictionary = available[index]
	# Avanç de paràgraf (sense navegar).
	if choice.get("advance", false):
		advance()
		return
	var result := resolve_choice(choice, true)
	# Navega.
	var action := String(result.get("action", ""))
	if action != "":
		_handle_action(action, choice)
		return
	var next: Variant = result.get("next", null)
	if next == null:
		end_dialogue()
		return
	_load_node(String(next))


## Avalua una resposta (check, efectes, `next_if` i destinació) sense navegar.
## Amb `apply_effects = true` aplica també els efectes i resol `next_if` després
## d'aplicar-los, igual que fa `select_choice()`. La fa servir el director de
## l'acte públic per resoldre les decisions de la conversa ambiental.
func resolve_choice(choice: Dictionary, apply_effects_now: bool = true) -> Dictionary:
	var check: Variant = choice_check(choice)
	var success := true
	if check != null:
		success = will_pass_check(check)
	var effects: Array = []
	var next: Variant = null
	if success:
		effects = choice.get("effects", choice.get("success_effects", choice.get("pass_effects", [])))
		next = choice.get("next_success", choice.get("success_next", choice.get("next", null)))
	else:
		effects = choice.get("fail_effects", choice.get("failure_effects", choice.get("failEffects", [])))
		next = choice.get("next_fail", choice.get("next_failure", choice.get("fail_next", choice.get("next", null))))
	if apply_effects_now:
		if check != null and success:
			effects = effects + [_check_xp_effect(check, choice)]
		_apply_effects(effects)
		# Les regles `next_if` es resolen després dels efectes perquè puguin
		# consultar els flags que la mateixa resposta acaba de canviar.
		if success:
			next = _resolve_next_if(choice.get("next_if", []), next)
	return {
		"success": success,
		"effects": effects,
		"next": next,
		"action": String(choice.get("action", "")),
	}


## Convèncer algú també ensenya: experiència d'un sol cop per cada control superat.
func _check_xp_effect(check: Variant, choice: Dictionary) -> Dictionary:
	return {
		"xp": XpRewards.for_check(check),
		"once": "xp_check_%s_%s_%s" % [current_npc_id, current_node_id,
			String(choice.get("label", "")).md5_text().left(8)],
	}


## Retorna el `next` de la primera regla de `rules` (`[{condition, next}]`)
## que es compleix, o `fallback` si cap no encaixa.
func _resolve_next_if(rules: Variant, fallback: Variant) -> Variant:
	if not (rules is Array):
		return fallback
	for raw in (rules as Array):
		if not (raw is Dictionary):
			continue
		var rule: Dictionary = raw as Dictionary
		if _eval_condition(rule.get("condition", null)):
			return rule.get("next", fallback)
	return fallback


## Tanca el diàleg actual.
func end_dialogue() -> void:
	current_npc_id = &""
	current_npc_name = ""
	current_dialogue = {}
	current_node_id = ""
	_paragraphs = []
	_paragraph_speakers = []
	_paragraph_index = 0
	dialogue_ended.emit()
	# Restaura el volum de la música.
	var _radio := _radio_node()
	if _radio != null and _radio.has_method("set_dialogue_active"):
		_radio.set_dialogue_active(false)


# --- Condicions i efectes ----------------------------------------------------

## Tria un node inicial alternatiu si alguna entrada de `condition_start` ho
## demana (la condició s'avalua com qualsevol altra resposta). Útil perquè els
## NPC reaccionin a l'estat del món en tornar-hi a parlar.
func _resolve_start_node(dlg: Dictionary, default_node: String) -> String:
	var conds: Array = dlg.get("condition_start", [])
	for c in conds:
		if not (c is Dictionary):
			continue
		var cc: Dictionary = c as Dictionary
		if _eval_condition(cc.get("condition", null)):
			var node_id := String(cc.get("node", ""))
			if node_id != "" and (dlg.get("nodes", {}) as Dictionary).has(node_id):
				return node_id
	return default_node


## Avalua una condició pública (per exemple, per amagar objectius de missió
## fins que es compleixi un flag). Fa servir el mateix format que les respostes.
func check_condition(cond: Variant) -> bool:
	return _eval_condition(cond)


## Retorna si un `check` de resposta tindrà èxit amb l'estat actual, incloent-hi
## la trampa de speech checks. La pantalla de diàleg ho fa servir per pintar
## el requisit en verd o vermell.
func will_pass_check(check: Variant) -> bool:
	return _eval_condition(check, _cheat_pass_speech_checks())


## Retorna el camp `check` d'una resposta, acceptant els àlies habituals.
func choice_check(choice: Dictionary) -> Variant:
	return choice.get("check", choice.get("skill_check", choice.get("skill", choice.get("test", null))))


## Avalua una condició. Suporta: attr/min, item/min, flag/value.
## Amb `ignore_attr`, els requisits d'atribut es consideren superats (ho fa
## servir la trampa de speech checks); la resta de condicions es continuen
## aplicant.
func _eval_condition(cond: Variant, ignore_attr := false) -> bool:
	if cond == null:
		return true
	if not (cond is Dictionary):
		return true
	var c: Dictionary = cond as Dictionary
	# Disjunció (OR) de condicions.
	var or_key := ""
	if c.has("any"):
		or_key = "any"
	elif c.has("or"):
		or_key = "or"
	if or_key != "":
		var arr: Array = c.get(or_key, [])
		for sub in arr:
			if _eval_condition(sub, ignore_attr):
				return true
		return false
	# Conjunció (AND) de condicions.
	var and_key := ""
	if c.has("all"):
		and_key = "all"
	elif c.has("and"):
		and_key = "and"
	if and_key != "":
		var arr2: Array = c.get(and_key, [])
		for sub in arr2:
			if not _eval_condition(sub, ignore_attr):
				return false
		return true
	# Atribut mínim. En diàlegs, l'Autoritat efectiva pot incloure talents com
	# Veu ferma; la resta d'atributs es consulten directament.
	if c.has("attr"):
		var attr: StringName = StringName(c["attr"])
		var minv: int = int(c.get("min", 0))
		var gs := _game_state()
		if not ignore_attr and gs != null:
			var attr_value: int = int(gs.get_attribute(attr))
			if gs.has_method("get_dialogue_attribute"):
				attr_value = int(gs.get_dialogue_attribute(attr))
			if attr_value < minv:
				return false
	# Objecte mínim.
	if c.has("item"):
		var item_id: StringName = StringName(c["item"])
		var minc: int = int(c.get("min", 1))
		var gs2 := _game_state()
		if gs2 == null or not gs2.has_item(item_id, minc):
			return false
	# Objecte que el jugador NO ha de tenir (per exemple, una clau perduda).
	if c.has("lacks_item"):
		var gs_l := _game_state()
		if gs_l != null and gs_l.has_item(StringName(c["lacks_item"])):
			return false
	# Vaines mínimes (per a opcions com pagar un rescat de la butxaca).
	if c.has("vaines"):
		var min_vaines: int = int(c.get("vaines", 0))
		var gs_v := _game_state()
		if gs_v == null or gs_v.inventory == null or gs_v.inventory.vaines < min_vaines:
			return false
	# Flag de missió.
	if c.has("flag"):
		var flag: String = String(c["flag"])
		var lookup := _resolve_flag_name(flag)
		var expected: Variant = c.get("value", true)
		var current: Variant = flags.get(lookup, null)
		# Un flag inexistent es tracta com a false (per defecte).
		if current == null and expected is bool:
			current = false
		if current != expected:
			return false
	# Relació amb una facció (`{"faction": id, "min": x, "max": y}`).
	if c.has("relation"):
		var rel: Dictionary = c["relation"]
		var gs_rel := _game_state()
		var value := int(gs_rel.get_faction_relation(StringName(String(rel.get("faction", ""))))) \
			if gs_rel != null else 0
		if value < int(rel.get("min", Faction.MIN_RELATION)) \
				or value > int(rel.get("max", Faction.MAX_RELATION)):
			return false
	# Missió acabada que encara no s'ha cobrat.
	if c.has("reward_pending"):
		var qm := _quest_manager()
		if qm == null or not qm.has_pending_reward(StringName(String(c["reward_pending"]))):
			return false
	if c.has("can_rest") and Rest.is_safe(get_tree()) != bool(c["can_rest"]):
		return false
	# Ubicació on es parla (id de la fitxa de `LocationRegistry`; `value: false`, a qualsevol altre lloc).
	if c.has("scene") and (_current_location() == StringName(String(c["scene"]))) != bool(c.get("value", true)):
		return false
	# Lloc del mapa que el jugador ja coneix (`value: false`, que encara no).
	if c.has("knows"):
		var gs_map := _game_state()
		var known: bool = gs_map != null and gs_map.is_provincial_location_discovered(StringName(String(c["knows"])))
		if known != bool(c.get("value", true)):
			return false
	# Coses que només es poden fer un cop al dia (l'efecte `daily` ho apunta).
	if c.has("daily") and int(flags.get(_daily_flag(String(c["daily"])), -1)) == _current_day():
		return false
	# Fase del dia (per a esdeveniments que només passen de nit).
	if c.has("night"):
		var want_night := bool(c.get("night", true))
		var clock := _day_night()
		var is_night := clock != null and clock.has_method("is_night") \
			and bool(clock.call("is_night"))
		if is_night != want_night:
			return false
	return true


## Aplica una llista d'efectes des de fora del diàleg (per exemple, les
## conseqüències d'una missió que ha vençut el seu termini).
func apply_effects(effects: Variant) -> void:
	_apply_effects(effects)


## Executa una acció de resposta (`epilogue`, `combat`, `open_shop`...) des de
## fora d'un diàleg modal, per a les converses ambientals.
func handle_external_action(action: String, choice: Dictionary = {}) -> void:
	_handle_action(action, choice)


func _current_location() -> StringName:
	var tree := get_tree() if is_inside_tree() else null
	if tree == null or tree.current_scene == null:
		return &""
	var location := LocationRegistryScript.by_scene(tree.current_scene.scene_file_path)
	return location.id if location != null else &""


## Afegeix al node inicial l'opció `other_topic` del diàleg (una o una llista): qui està ficat en una missió no
## perd les converses de sempre.
func _merge_other_topic() -> void:
	var raw: Variant = current_dialogue.get("other_topic", [])
	var topics: Array = raw if raw is Array else [raw]
	var start: Dictionary = (current_dialogue.get("nodes", {}) as Dictionary) \
		.get(current_node_id, {})
	if start.is_empty():
		return
	for topic: Dictionary in topics:
		if topic.is_empty() or current_node_id == String(topic.get("next", "")):
			continue
		var choices: Array = start.get_or_add("choices", [])
		choices.insert(maxi(0, choices.size() - 1), topic.duplicate(true))


## Facció de la persona amb qui s'està parlant (buit si no en té).
func _speaker_faction() -> StringName:
	if current_npc_id == &"" or not is_inside_tree():
		return &""
	for node in get_tree().get_nodes_in_group("npcs"):
		if node is NPC and (node as NPC).dialogue_id == current_npc_id:
			return (node as NPC).faction
	return &""


func _daily_flag(key: String) -> String:
	return "dia_" + key


func _current_day() -> int:
	var clock := _day_night()
	return int(clock.get("day")) if clock != null else 1


## Aplica una llista d'efectes.
func _apply_effects(effects: Variant) -> void:
	if not (effects is Array):
		return
	var gs := _game_state()
	var rewards: Array = []
	var vaines_total := 0
	var xp_total := 0
	var healed_total := 0.0
	for e in (effects as Array):
		if not (e is Dictionary):
			continue
		var eff: Dictionary = e as Dictionary
		# `once`: nom d'un flag que fa que l'efecte només s'apliqui el primer cop,
		# perquè repetir la conversa no doni la recompensa sense límit.
		if eff.has("once"):
			if bool(get_flag(String(eff["once"]), false)):
				continue
			set_flag(String(eff["once"]), true)
		if eff.has("xp") and gs != null:
			var xp_gain := int(eff["xp"])
			gs.gain_xp(xp_gain)
			if xp_gain > 0:
				xp_total += xp_gain
		if eff.has("vaines") and gs != null:
			var vaines_gain := int(eff["vaines"])
			gs.add_vaines(vaines_gain)
			if vaines_gain > 0:
				vaines_total += vaines_gain
		if eff.has("spend_vaines") and gs != null and gs.inventory != null:
			# Despesa explícita (pagar un rescat, subornar algú...). No deixa
			# el saldo en negatiu: si no hi ha prou diners, no es cobra res.
			gs.inventory.spend_vaines(int(eff["spend_vaines"]))
		if eff.has("faction_relation") and gs != null:
			var rel: Variant = eff["faction_relation"]
			if rel is Dictionary:
				var fac := StringName(String((rel as Dictionary).get("faction", "")))
				var delta := int((rel as Dictionary).get("delta", 0))
				# `cap`: sostre del que es pot guanyar per aquesta via (un donatiu
				# no compra una aliança; més amunt, només amb fets).
				if (rel as Dictionary).has("cap") and delta > 0:
					delta = clampi(int((rel as Dictionary)["cap"]) \
						- gs.get_faction_relation(fac), 0, delta)
				if not fac.is_empty() and delta != 0:
					gs.change_faction_relation(fac, delta)
		if eff.has("forgive_crimes") and gs != null:
			gs.crimes.forgive(StringName(String(eff["forgive_crimes"])))
		if eff.has("daily"):
			set_flag(_daily_flag(String(eff["daily"])), _current_day())
		if eff.has("heal") and gs != null:
			var healed := float(gs.heal(float(eff["heal"])))
			if healed > 0.0:
				healed_total += healed
		if eff.has("set_time"):
			# Espera fins a aquella hora (per exemple, la nit d'un assalt). El
			# temps sempre va endavant: si ja ha passat, és la de l'endemà.
			var clock := _day_night()
			if clock != null:
				clock.skip_hours(clock.hours_until(float(eff["set_time"])))
		if eff.has("rest"):
			Rest.sleep_until(get_tree(), float(eff["rest"]))
		if eff.has("ordeal") and gs != null:
			Rest.endure(get_tree(), float(eff["ordeal"]["hours"]), float(eff["ordeal"]["hp"]))
		if eff.has("unequip_weapon") and gs != null:
			# El guàrdia obliga a deixar l'arma abans d'entrar: la desem
			# (l'objecte continua a l'inventari, però no es pot fer servir).
			gs.unequip(GameState.SLOT_WEAPON)
		if eff.has("item") and gs != null:
			var item_id: StringName = StringName(eff["item"])
			var cnt: int = int(eff.get("count", 1))
			var def := ItemDB.by_id(item_id)
			if def != null:
				_append_reward(rewards, ItemPickup.give_or_drop(gs, def, cnt))
		if eff.has("take_item") and gs != null:
			# El jugador lliura un objecte. L'opció ha de demanar que el tingui.
			gs.remove_item(StringName(String(eff["take_item"])), int(eff.get("count", 1)))
		if eff.has("flag"):
			set_flag(String(eff["flag"]), eff.get("value", true))
		if eff.has("start_quest"):
			var qm_start := _quest_manager()
			if qm_start != null:
				qm_start.start_quest(StringName(String(eff["start_quest"])))
		if eff.has("complete_quest"):
			var qm := _quest_manager()
			if qm != null:
				qm.complete_quest(StringName(String(eff["complete_quest"])))
		if eff.has("claim_quest_reward"):
			# Cobra la recompensa pendent quan l'NPC que paga la missió la
			# dona explícitament en el diàleg (mai en completar l'objectiu).
			var qm_claim := _quest_manager()
			if qm_claim != null:
				var quest_id := StringName(String(eff["claim_quest_reward"]))
				var report: Dictionary = {}
				if qm_claim.has_method("claim_reward_with_report"):
					report = qm_claim.call("claim_reward_with_report", quest_id)
				elif qm_claim.has_method("claim_reward"):
					qm_claim.claim_reward(quest_id)
				if not (report.get("rewards", []) as Array).is_empty():
					CrimeWatch.report_favour(_speaker_faction())
				for reward in report.get("rewards", []):
					if reward is Dictionary:
						_append_reward(rewards, (reward as Dictionary).duplicate())
		if eff.has("discover_location") and gs != null:
			gs.discover_provincial_location(StringName(String(eff["discover_location"])), current_npc_name)
		if eff.has("give_vehicle") and gs != null:
			gs.vehicles.give(StringName(String(eff["give_vehicle"])))
		if eff.has("epilogue"):
			request_epilogue(StringName(String(eff["epilogue"])))
	if vaines_total > 0:
		_append_reward(rewards, {"kind": "vaines", "amount": vaines_total})
	if xp_total > 0:
		_append_reward(rewards, {"kind": "xp", "amount": xp_total})
	if healed_total > 0.0:
		_append_reward(rewards, {"kind": "heal", "amount": roundi(healed_total)})
	if not rewards.is_empty():
		rewards_received.emit(rewards)


## Afegeix una entrada a l'avís de recepció, fusionant-ne de repetides del
## mateix tipus (objectes iguals o sumes de Vaines/XP/PV).
func _append_reward(rewards: Array, entry: Dictionary) -> void:
	var kind := String(entry.get("kind", ""))
	for existing in rewards:
		if not (existing is Dictionary):
			continue
		var prev: Dictionary = existing as Dictionary
		if String(prev.get("kind", "")) != kind:
			continue
		if kind == "item" and String(prev.get("id", "")) == String(entry.get("id", "")):
			prev["count"] = int(prev.get("count", 1)) + int(entry.get("count", 1))
			return
		if kind == "vaines" or kind == "xp" or kind == "heal":
			prev["amount"] = int(prev.get("amount", 0)) + int(entry.get("amount", 0))
			return
	rewards.append(entry)


## Gestiona accions especials (open_shop, combat, end...).
func _handle_action(action: String, choice: Dictionary = {}) -> void:
	match action:
		"end":
			end_dialogue()
		"open_shop":
			# Obre la botiga del venedor. Tanca el diàleg abans d'avisar perquè
			# la pantalla de diàleg es reculli i la botiga agafi el control.
			var vendor := StringName(choice.get("vendor", choice.get("shop", current_npc_id)))
			end_dialogue()
			shop_requested.emit(vendor)
		"open_caravan":
			end_dialogue()
			caravan_requested.emit()
		"combat":
			# Tanquem el diàleg i avisem que comença l'enfrontament. Cal guardar
			# l'id abans d'end_dialogue(), que el neteja.
			var npc_id := current_npc_id
			end_dialogue()
			combat_requested.emit(npc_id)
		"leave_house":
			# Sortir d'una casa on el propietari t'ha enxampat. El director de
			# l'escena de la casa escolta el senyal i fa la transició al carrer;
			# el DialogueManager no ha de conèixer cap escena concreta.
			end_dialogue()
			house_exit_requested.emit()
		"epilogue":
			# Mostra la crònica del nou govern (el HUD la pinta amb NoteReader).
			var epilogue_id := StringName(String(choice.get("epilogue", "")))
			end_dialogue()
			request_epilogue(epilogue_id)
		_:
			end_dialogue()


func _emit_update() -> void:
	dialogue_updated.emit(get_current_node(), get_available_choices())


# --- Accés segur al GameState -------------------------------------------------

## Cert si la trampa de speech checks està activa a `GameState`.
func _cheat_pass_speech_checks() -> bool:
	var gs := _game_state()
	return gs != null and bool(gs.get("cheat_pass_speech_checks"))


func _game_state() -> Node:
	if game_state != null and is_instance_valid(game_state):
		return game_state
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")


func _radio_node() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("Radio")


func _day_night() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


## Accés segur al QuestManager (per a efectes `complete_quest`).
func _quest_manager() -> Node:
	if quest_manager != null and is_instance_valid(quest_manager):
		return quest_manager
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("QuestManager")


# --- Gestió de flags ----------------------------------------------------------

## Arma el termini d'un dia de joc complet si la sortida de l'Alcalde és
## pendent i encara no té data objectiu. No allarga un termini ja armat.
func _ensure_mayor_departure_deadline() -> void:
	if bool(get_flag(MAYOR_LEFT_FLAG, false)):
		return
	if flags.has(MAYOR_DEPARTURE_DEADLINE_FLAG):
		return
	var clock := _day_night()
	if clock == null or not clock.has_method("total_hours"):
		return
	var deadline := float(clock.call("total_hours")) + MAYOR_DEPARTURE_HOURS
	set_flag(MAYOR_DEPARTURE_DEADLINE_FLAG, deadline)


## Comprova si ha vençut el termini de sortida de l'Alcalde. Si és així,
## activa `alcalde_marxat` (el que inicia la Successió i fa que no es torni a
## crear). Si encara no ha passat un dia des que es va posar pendent, no fa res.
func resolve_mayor_departure() -> bool:
	if bool(get_flag(MAYOR_LEFT_FLAG, false)):
		return true
	if not bool(get_flag(MAYOR_LEAVING_FLAG, false)):
		return false
	_ensure_mayor_departure_deadline()
	var clock := _day_night()
	if clock == null or not clock.has_method("total_hours"):
		return false
	var raw_deadline: Variant = flags.get(MAYOR_DEPARTURE_DEADLINE_FLAG, null)
	if raw_deadline == null:
		return false
	var now := float(clock.call("total_hours"))
	if now >= float(raw_deadline) - 0.0001:
		set_flag(MAYOR_LEFT_FLAG, true)
		# L'emboscada ve després, enmig del trajecte: si s'arma ara perquè no
		# depengui que cap codi posterior recordi quan va marxar.
		if not flags.has(MAYOR_AMBUSH_DEADLINE_FLAG):
			set_flag(MAYOR_AMBUSH_DEADLINE_FLAG,
				float(raw_deadline) + MAYOR_AMBUSH_HOURS)
		return true
	return false


## Comprova si ha arribat l'hora de l'emboscada. Sempre és la mateixa: els androides de la Guàrdia, immunes a
## l'Inhibidor, el maten a la Venta del Contador i s'enduen només la peça; el cos es queda on ha caigut. Ningú no
## n'avisa el jugador: la notícia baixa amb la gent del camí (`MAYOR_NEWS_FLAG`). Si l'Alcalde ha mort abans a
## El Raso (`alcalde_mort`), a la venta no hi passa res.
func resolve_mayor_ambush() -> bool:
	if bool(get_flag(MAYOR_AMBUSH_FLAG, false)):
		_move_old_corpse()
		return true
	if not bool(get_flag(MAYOR_LEFT_FLAG, false)):
		return false
	if bool(get_flag("alcalde_mort", false)):
		return false
	var clock := _day_night()
	if clock == null or not clock.has_method("total_hours"):
		return false
	var now := float(clock.call("total_hours"))
	# Partides desades d'abans d'aquesta mecànica: ja havia marxat però el
	# termini de l'emboscada no es va armar mai. Se li'n dona un de curt.
	if not flags.has(MAYOR_AMBUSH_DEADLINE_FLAG):
		set_flag(MAYOR_AMBUSH_DEADLINE_FLAG, now + MAYOR_AMBUSH_HOURS)
		return false
	if now < float(flags[MAYOR_AMBUSH_DEADLINE_FLAG]) - 0.0001:
		return false
	# Davant del jugador no pot aparèixer un setge ja acabat: passarà quan se'n vagi.
	if _current_location() == MAYOR_INN:
		return false
	set_flag(MAYOR_AMBUSH_FLAG, true)
	_leave_mayor_corpse()
	return true


func _leave_mayor_corpse() -> void:
	var gs := _game_state()
	if gs != null and gs.has_method("mark_enemy_dead"):
		gs.call("mark_enemy_dead", MAYOR_CORPSE_ID, MAYOR_CORPSE_POS, MAYOR_CORPSE_YAW,
			SceneTransitions.scene_path(String(MAYOR_INN)))


## Partides desades quan l'Alcalde moria a la sortida d'El Raso: el cos passa a la venta i, si encara el buscaven,
## ja saben on és.
func _move_old_corpse() -> void:
	var gs := _game_state()
	if gs == null or not gs.has_method("get_dead_enemy"):
		return
	var record: Dictionary = gs.call("get_dead_enemy", MAYOR_CORPSE_ID)
	if String(record.get("scene", "")) != SceneTransitions.scene_path("raso"):
		return
	_leave_mayor_corpse()
	gs.call("discover_provincial_location", MAYOR_INN)
	set_flag(MAYOR_NEWS_FLAG, true)


## Reinicia el compte enrere de sortida de l'Alcalde (personatge nou o neteja).
func reset_mayor_departure() -> void:
	flags.erase(MAYOR_LEAVING_FLAG)
	flags.erase(MAYOR_LEFT_FLAG)
	flags.erase(MAYOR_DEPARTURE_DEADLINE_FLAG)
	flags.erase(MAYOR_AMBUSH_FLAG)
	flags.erase(MAYOR_AMBUSH_DEADLINE_FLAG)


## Defineix un flag de missió.
func set_flag(flag: String, value: Variant = true) -> void:
	flags[flag] = value
	flag_changed.emit(flag, value)
	# Alias de compatibilitat amb els noms originals del segon diàleg.
	var alias := ""
	if flag == "parlar_amb_alcalde" or flag == "talked_president":
		alias = "talked_president" if flag == "parlar_amb_alcalde" else "parlar_amb_alcalde"
	elif flag == "tt_doctor_dona_coses" or flag == "doctor_garcia_gave_things":
		alias = "doctor_garcia_gave_things" if flag == "tt_doctor_dona_coses" else "tt_doctor_dona_coses"
	if alias != "":
		flags[alias] = value
		flag_changed.emit(alias, value)
	# Qui sap la notícia sap on ha passat, l'hi digui qui l'hi digui.
	if flag == MAYOR_NEWS_FLAG and bool(value):
		var gs := _game_state()
		if gs != null and gs.has_method("discover_provincial_location"):
			gs.call("discover_provincial_location", MAYOR_INN)
	if flag == MAYOR_LEAVING_FLAG:
		if bool(value):
			_ensure_mayor_departure_deadline()
		else:
			flags.erase(MAYOR_DEPARTURE_DEADLINE_FLAG)


## Llegeix un flag de missió.
func get_flag(flag: String, default_value: Variant = false) -> Variant:
	var lookup := _resolve_flag_name(flag)
	return flags.get(lookup, default_value)


## Resol un nom de flag al seu alias existent (compatibilitat de noms).
func _resolve_flag_name(flag: String) -> String:
	var candidates: Array = [flag]
	match flag:
		"parlar_amb_alcalde", "talked_president":
			candidates = ["talked_president", "parlar_amb_alcalde"]
		"tt_doctor_dona_coses", "doctor_garcia_gave_things":
			candidates = ["doctor_garcia_gave_things", "tt_doctor_dona_coses"]
	for c in candidates:
		if flags.has(c):
			return String(c)
	return flag
