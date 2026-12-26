extends Node
## Gestor de missions (quests) del joc.
##
## Carrega les missions des de fitxers JSON (`res://quests/{id}.json`, fàcils
## d'editar manualment), en segueix l'estat (disponible, activa, completada o
## fallida) i el progrés de cada objectiu, i dona les recompenses (XP, Vaines
## i objectes) en completar-les.
##
## Cada missió pot viure en el seu propi directori: `load_quests(dir)` carrega
## les missions d'un directori concret (per exemple, les de la introducció a
## `res://quests/introduccio/`).
##
## Tipus d'objectiu suportats:
##   - "flag":  espera que un flag de missió (del DialogueManager) tingui un valor.
##   - "item":  posseir una quantitat d'un objecte (es recomprova amb l'inventari).
##   - "enemy": eliminar una quantitat d'enemics d'un tipus.
##   - "area":  arribar a una zona (notificat per un QuestTrigger).
##   - "vaines": posseir una quantitat de Vaines (es recomprova amb l'inventari).
##   - "faction_allies": tenir `count` faccions del grup `target` ("main",
##     "secondary" o "all") amb una relació mínima de `min_relation` (50 per
##     defecte).

signal quest_started(quest_id: StringName)
signal quest_updated(quest_id: StringName)
signal objective_progress_changed(quest_id: StringName, objective_id: String, progress: int, required: int)
signal quest_completed(quest_id: StringName)
signal quest_failed(quest_id: StringName)
## La missió ja està resolta però la recompensa encara no s'ha cobrat: cal
## parlar amb la persona que la paga (una sola vegada).
signal quest_reward_ready(quest_id: StringName)
## S'ha cobrat la recompensa pendent d'una missió.
signal quest_reward_claimed(quest_id: StringName)
## Avís contextual de missió per al HUD (fites, assalts, terminis, camins
## trencats...). `kind` és una clau de l'estil de notificació del HUD.
signal quest_notice(quest_id: StringName, message: String, kind: String)
signal quest_log_changed

const QUEST_DIR := "res://quests/"
const ItemPickupScript := preload("res://scripts/item_pickup.gd")
const SUCCESSION_QUEST := &"successio"
const SUCCESSION_DEATH_FLAGS: Array[String] = [
	"carlos_mort", "andres_mort", "garcia_mort", "javier_mort",
]
const ANARCHY_FLAG := "anarquia_raso"
## Relació mínima per defecte dels objectius `faction_allies`.
const DEFAULT_FACTION_RELATION := 50
## Hores de joc que té un dia (per convertir `deadline_days` en hores).
const HOURS_PER_DAY := 24.0

enum Status { AVAILABLE, ACTIVE, COMPLETED, FAILED }

## Referències als singletons, injectables per a les proves. Si són null es
## resolen des de l'arbre (autoloads).
var game_state: GameState = null
var dialogue_manager: DialogueManager = null
## Rellotge global injectable per a les proves. Si és null es resol l'autoload
## `DayNight`. Només cal que exposi `day`, `time_of_day` i `total_hours()`.
var clock: Node = null

var _quests: Dictionary = {}      # id (StringName) -> definició (Dictionary)
var _status: Dictionary = {}      # id -> Status (int)
var _progress: Dictionary = {}    # id -> { objective_id (String): int }
## Data límit de les missions amb `deadline_days`: id -> hora total del joc
## (dies transcorreguts × 24 + hora). Es buida en completar o fallar.
var _deadlines: Dictionary = {}
## Missions amb termini que encara esperen el flag d'inici (`deadline_start_flag`)
## o un rellotge disponible. En complir-se el flag s'arma la data límit.
var _deadline_pending: Dictionary = {}
## Recompenses completades però encara no cobrades (id -> true). Les recompenses
## de missió no s'apliquen mai en completar-la: el diàleg de qui paga ha de
## cridar `claim_reward()` per fer-ho, així els objectes i els doblers no
## apareixen "teletransportats" a l'inventari.
var _pending_rewards: Dictionary = {}
var _claimed_rewards: Dictionary = {}  # id -> true (per no pagar dues vegades)
## Últim llindar d'avís de termini emès per missió (5, 3 o 1 dies restants).
var _deadline_warned_stage: Dictionary = {}
const SUCCESSION_ALERT_DAYS: Array[int] = [5, 3, 1]


func _ready() -> void:
	_connect_events()
	load_quests()


# --- Càrrega i registre -------------------------------------------------------

## Carrega totes les missions del directori indicat (per defecte
## `res://quests/`, el del joc principal) i les auto-inicia.
## Retorna el nombre de missions carregades.
func load_quests(dir_path: String = QUEST_DIR) -> int:
	# En crear un personatge nou, GameState substitueix inventari i relacions:
	# cal tornar a enllaçar els senyals amb els objectes actuals.
	_connect_events()
	_quests.clear()
	_status.clear()
	_progress.clear()
	_deadlines.clear()
	_deadline_pending.clear()
	_pending_rewards.clear()
	_claimed_rewards.clear()
	_deadline_warned_stage.clear()
	var count := 0
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_warning("QuestManager: no existeix el directori %s" % dir_path)
		return 0
	dir.list_dir_begin()
	var fname := dir.get_next()
	while fname != "":
		if fname.ends_with(".json"):
			var qid := StringName(fname.get_basename())
			if _load_quest(qid, dir_path):
				count += 1
		fname = dir.get_next()
	dir.list_dir_end()
	# Només s'auto-inicia la primera missió (ordre alfabètic) que ho permeti:
	# només hi pot haver una missió activa a la vegada. La resta queden
	# disponibles perquè el jugador les seleccioni des del diari de missions.
	# Una missió amb `"auto_start": false` es queda disponible fins que el
	# contingut (per exemple, un diàleg) la iniciï explícitament.
	var sorted_ids: Array = _quests.keys()
	sorted_ids.sort()
	for qid in sorted_ids:
		if not bool((_quests[qid] as Dictionary).get("auto_start", true)):
			continue
		start_quest(qid)
		break
	_start_flag_quests()
	return count


## Carrega una única missió des d'un fitxer JSON sense esborrar les que ja
## estan registrades. S'usa per a missions d'una zona concreta que només calen
## quan el jugador hi entra (per exemple, el rescat del Motel de El Raso).
## Retorna cert si s'ha carregat.
func load_quest_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_warning("QuestManager: no existeix %s" % path)
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_warning("QuestManager: no s'ha pogut obrir %s" % path)
		return false
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_warning("QuestManager: JSON invàlid a %s" % path)
		return false
	var def := parsed as Dictionary
	if not def.has("id"):
		def["id"] = path.get_file().get_basename()
	# Si la missió ja existeix (per exemple, en carregar una partida dins del
	# Motel), no la tornem a registrar: això en resetejaria l'estat i el progrés.
	if _quests.has(StringName(String(def.get("id", "")))):
		return true
	return register_quest(def)


## Carrega i activa la missió inicial de l'origen triat a la creació. La
## missió viu a `res://quests/origens/` i no forma part del lot de missions
## generals, perquè només n'hi ha d'haver una segons l'origen.
func start_origin_quest(origin_id: StringName) -> bool:
	_connect_events()
	var quest_id := Origin.quest_id(origin_id)
	if quest_id.is_empty():
		return false
	if not _quests.has(quest_id):
		var path := Origin.quest_file(origin_id)
		if path.is_empty() or not load_quest_file(path):
			return false
	return start_quest(quest_id)


## Carrega una missió des del fitxer JSON del directori indicat. Retorna cert
## si ha reeixit.
func _load_quest(quest_id: StringName, dir_path: String = QUEST_DIR) -> bool:
	var path := dir_path + String(quest_id) + ".json"
	if not FileAccess.file_exists(path):
		push_warning("QuestManager: no existeix %s" % path)
		return false
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_warning("QuestManager: no s'ha pogut obrir %s" % path)
		return false
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_warning("QuestManager: JSON invàlid a %s" % path)
		return false
	var def := parsed as Dictionary
	if not def.has("id"):
		def["id"] = String(quest_id)
	return register_quest(def)


## Registra una missió definida per un diccionari (la mateixa estructura que
## el JSON). Útil per a proves i per definir missions per codi.
func register_quest(def: Dictionary) -> bool:
	var qid := StringName(String(def.get("id", "")))
	if qid.is_empty():
		return false
	def["id"] = String(qid)
	_quests[qid] = def
	_status[qid] = Status.AVAILABLE
	_progress[qid] = {}
	_deadlines.erase(qid)
	_deadline_pending.erase(qid)
	_pending_rewards.erase(qid)
	_claimed_rewards.erase(qid)
	_deadline_warned_stage.erase(qid)
	_arm_absolute_deadline(qid)
	return true


# --- Flux de missió -----------------------------------------------------------

## Inicia una missió (estat ACTIVE). Si ja ho era, no fa res. Retorna cert si
## s'ha iniciat (o ja estava activa).
##
## Només hi pot haver una missió activa a la vegada: en activar-ne una, les
## altres que estiguessin actives passen a AVAILABLE (el seu progrés es
## conserva). Així el jugador "selecciona" la missió que segueix al HUD.
func start_quest(quest_id: StringName) -> bool:
	if not _quests.has(quest_id):
		return false
	# Desactiva les altres missions actives (preservant el seu progrés).
	for other in _quests:
		if other != quest_id and _status.get(other, Status.AVAILABLE) == Status.ACTIVE:
			_status[other] = Status.AVAILABLE
	if _status[quest_id] == Status.ACTIVE:
		quest_log_changed.emit()
		return true
	_status[quest_id] = Status.ACTIVE
	# Conserva el progrés previ si n'hi havia; si no, crea'l buit.
	if not _progress.has(quest_id) or not (_progress[quest_id] is Dictionary):
		_progress[quest_id] = {}
	# Sembra els objectius que l'estat actual ja satisfà (flags, objectes).
	_sync_state_objectives(quest_id)
	_arm_deadline(quest_id)
	_maybe_emit_deadline_warning(quest_id)
	quest_started.emit(quest_id)
	quest_log_changed.emit()
	_check_completion(quest_id)
	return true


## Marca una missió com a completada. La recompensa **no** s'aplica aquí: queda
## pendent fins que el diàleg de qui l'ha d'entregar crida `claim_reward()`.
## Així el botí no apareix per art de màgia a l'inventari en resoldre la feina.
func complete_quest(quest_id: StringName) -> bool:
	# Una missió fallida no es pot ressuscitar: si el termini ha vençut o el
	# contingut l'ha donada per perduda, no s'ha de poder cobrar la recompensa.
	if not _quests.has(quest_id) \
			or _status[quest_id] == Status.COMPLETED \
			or _status[quest_id] == Status.FAILED:
		return false
	_status[quest_id] = Status.COMPLETED
	_deadlines.erase(quest_id)
	_deadline_pending.erase(quest_id)
	if _has_reward_payload(quest_id) and not bool(_claimed_rewards.get(quest_id, false)):
		_pending_rewards[quest_id] = true
		quest_reward_ready.emit(quest_id)
	quest_completed.emit(quest_id)
	quest_log_changed.emit()
	return true


## Cobra la recompensa pendent d'una missió. Retorna cert només la primera
## vegada; les crides posteriors no tornen a pagar res.
func claim_reward(quest_id: StringName) -> bool:
	return bool(claim_reward_with_report(quest_id).get("claimed", false))


## Igual que `claim_reward`, però retorna també el detall del que s'ha donat
## (`kind` i quantitat/nom) perquè el diàleg pugui avisar el jugador del que
## ha rebut. Format: `{"claimed": bool, "rewards": Array}`.
func claim_reward_with_report(quest_id: StringName) -> Dictionary:
	if not bool(_pending_rewards.get(quest_id, false)):
		return {"claimed": false, "rewards": []}
	if bool(_claimed_rewards.get(quest_id, false)):
		_pending_rewards.erase(quest_id)
		return {"claimed": false, "rewards": []}
	_pending_rewards.erase(quest_id)
	_claimed_rewards[quest_id] = true
	var granted := _grant_rewards(quest_id)
	quest_reward_claimed.emit(quest_id)
	quest_log_changed.emit()
	return {"claimed": true, "rewards": granted}


## Cert si la missió està completada però la seva recompensa encara no s'ha
## cobrat parlant amb qui l'ha d'entregar.
func has_pending_reward(quest_id: StringName) -> bool:
	return bool(_pending_rewards.get(quest_id, false))


## Cert si la recompensa d'aquesta missió ja s'ha cobrat.
func is_reward_claimed(quest_id: StringName) -> bool:
	return bool(_claimed_rewards.get(quest_id, false))


## Ids de les missions amb recompensa pendent.
func get_pending_rewards() -> Array:
	return _pending_rewards.keys()


## Id de l'NPC que paga la missió (buit si no n'hi ha cap definit).
func reward_giver(quest_id: StringName) -> StringName:
	var variant := _resolve_reward_variant(quest_id)
	if not variant.is_empty() and variant.has("reward_giver"):
		return StringName(String(variant.get("reward_giver", "")))
	return StringName(String(get_quest(quest_id).get("reward_giver", "")))


## Nom visible de qui paga la missió (si no se n'ha definit cap, l'id).
func reward_giver_name(quest_id: StringName) -> String:
	var variant := _resolve_reward_variant(quest_id)
	if not variant.is_empty() and variant.has("reward_giver_name"):
		var variant_visible := String(variant.get("reward_giver_name", ""))
		if not variant_visible.is_empty():
			return variant_visible
	var def := get_quest(quest_id)
	var visible := String(def.get("reward_giver_name", ""))
	if not visible.is_empty():
		return visible
	return String(reward_giver(quest_id))


## Retorna la primera variant de recompensa la condició de la qual es compleix
## (per a missions amb recompenses diferents segons el camí triat). Buit si la
## missió no en té cap o cap condició no es compleix.
func _resolve_reward_variant(quest_id: StringName) -> Dictionary:
	var raw_variants: Variant = get_quest(quest_id).get("reward_variants", [])
	if not (raw_variants is Array):
		return {}
	for raw in (raw_variants as Array):
		if not (raw is Dictionary):
			continue
		var variant: Dictionary = raw as Dictionary
		if _condition_met(variant.get("condition", null)):
			return variant
	return {}


## Marca una missió com a fallida.
func fail_quest(quest_id: StringName) -> bool:
	if not _quests.has(quest_id) or _status[quest_id] == Status.COMPLETED:
		return false
	_status[quest_id] = Status.FAILED
	_deadlines.erase(quest_id)
	_deadline_pending.erase(quest_id)
	# Si fracassa la missió de l'Alcalde, el contracte del clavegueram queda
	# sense validesa: desapareix del món i també de l'inventari si ja s'havia
	# recollit.
	if quest_id == &"despertar":
		var gs := _game_state()
		if gs != null and gs.has_method("remove_item"):
			while bool(gs.call("has_item", &"nota_contracte", 1)):
				if not bool(gs.call("remove_item", &"nota_contracte", 1)):
					break
	quest_failed.emit(quest_id)
	quest_log_changed.emit()
	return true


## Comprova si alguna missió activa ha superat el seu termini. Es crida quan
## canvia l'hora del joc (i des de les proves). `now_hours` és opcional: si no
## s'indica, es llegeix del rellotge global.
func check_deadlines(now_hours: float = -1.0) -> void:
	var now := now_hours if now_hours >= 0.0 else _now_hours()
	if now < 0.0:
		return
	var expired: Array = []
	for qid in _quests:
		# El termini corre encara que el jugador estigui seguint una altra
		# missió: només s'atura en completar-la o fallar-la.
		var status := int(_status.get(qid, Status.AVAILABLE))
		if status == Status.COMPLETED or status == Status.FAILED:
			continue
		if not _deadlines.has(qid):
			continue
		if now + 0.0001 >= float(_deadlines[qid]):
			expired.append(qid)
	for qid in expired:
		_expire_quest(qid)


## Dies de joc que queden per al termini d'una missió, arrodonits cap amunt.
## Retorna -1 si la missió no té termini o encara no s'ha activat (per exemple,
## si el compte enrere espera un flag com `parlar_amb_alcalde`).
func deadline_remaining_days(quest_id: StringName) -> int:
	if not _deadlines.has(quest_id):
		return -1
	var now := _now_hours()
	if now < 0.0:
		return -1
	var hours_left := float(_deadlines[quest_id]) - now
	if hours_left <= 0.0:
		return 0
	return int(ceil(hours_left / HOURS_PER_DAY))


## Hora total del joc en què venç la missió (-1 si no té data límit armada).
func deadline_hours(quest_id: StringName) -> float:
	if not _deadlines.has(quest_id):
		return -1.0
	return float(_deadlines[quest_id])


## Pista contextual del termini d'una missió, sense ensenyar mai l'hora exacta
## ni la data límit. Retorna buit si la missió no té cap termini.
func deadline_hint(quest_id: StringName) -> String:
	if _deadlines.has(quest_id):
		var now := _now_hours()
		if now < 0.0:
			return ""
		var hours_left := float(_deadlines[quest_id]) - now
		if hours_left <= 0.0:
			return "El termini està a punt de vèncer."
		if hours_left <= 8.0:
			return "Queda molt poc temps."
		if hours_left <= 24.0:
			return "Et queda menys d'un dia."
		var days := int(ceil(hours_left / HOURS_PER_DAY))
		if days <= 2:
			return "Queda un parell de dies."
		if days <= 4:
			return "Queden pocs dies."
		if days <= 7:
			return "Queda prop d'una setmana."
		return "Encara tens marge."
	if _deadline_pending.has(quest_id):
		return "El termini encara no ha començat a comptar."
	return ""


## Esborra totes les missions i el seu progrés.
func reset_quests() -> void:
	_quests.clear()
	_status.clear()
	_progress.clear()
	_deadlines.clear()
	_deadline_pending.clear()
	_pending_rewards.clear()
	_claimed_rewards.clear()
	_deadline_warned_stage.clear()
	quest_log_changed.emit()


# --- Guardat i càrrega --------------------------------------------------------

## Estat serialitzable de les missions: definicions carregades, estats, progrés,
## terminis i recompenses pendents/cobrades. Les definicions petites es guarden
## amb la partida perquè una càrrega dins del Motel no depengui d'haver passat
## abans per la seva escena.
func to_save_data() -> Dictionary:
	var quests := {}
	for qid in _quests.keys():
		quests[String(qid)] = (_quests[qid] as Dictionary).duplicate(true)
	var status := {}
	for qid in _status.keys():
		status[String(qid)] = int(_status[qid])
	var progress := {}
	for qid in _progress.keys():
		var entry: Dictionary = _progress[qid]
		var objectives := {}
		for oid in entry.keys():
			objectives[String(oid)] = int(entry[oid])
		progress[String(qid)] = objectives
	var deadlines := {}
	for qid in _deadlines.keys():
		deadlines[String(qid)] = float(_deadlines[qid])
	var deadline_pending := {}
	for qid in _deadline_pending.keys():
		deadline_pending[String(qid)] = true
	var pending_rewards := {}
	for qid in _pending_rewards.keys():
		pending_rewards[String(qid)] = true
	var claimed_rewards := {}
	for qid in _claimed_rewards.keys():
		claimed_rewards[String(qid)] = true
	return {
		"quests": quests,
		"status": status,
		"progress": progress,
		"deadlines": deadlines,
		"deadline_pending": deadline_pending,
		"pending_rewards": pending_rewards,
		"claimed_rewards": claimed_rewards,
	}


## Restaura les missions desades. No auto-inicia cap missió: l'estat ACTIVE ve
## del guardat. Retorna cert si hi havia dades vàlides.
func restore_from_save_data(data: Dictionary) -> bool:
	if not data.has("quests"):
		return false
	reset_quests()
	var quests: Dictionary = data.get("quests", {})
	for key in quests.keys():
		var def = quests[key]
		if def is Dictionary:
			register_quest(def)
	_status.clear()
	var status: Dictionary = data.get("status", {})
	for key in status.keys():
		var qid := StringName(String(key))
		if _quests.has(qid):
			_status[qid] = clampi(int(status[key]), Status.AVAILABLE, Status.FAILED)
	var progress: Dictionary = data.get("progress", {})
	for key in progress.keys():
		var qid := StringName(String(key))
		if not _quests.has(qid) or not (progress[key] is Dictionary):
			continue
		var entry: Dictionary = {}
		for oid in (progress[key] as Dictionary).keys():
			entry[String(oid)] = int((progress[key] as Dictionary)[oid])
		_progress[qid] = entry
	_deadlines.clear()
	var deadlines: Dictionary = data.get("deadlines", {})
	for key in deadlines.keys():
		_deadlines[StringName(String(key))] = float(deadlines[key])
	_deadline_pending.clear()
	var deadline_pending: Dictionary = data.get("deadline_pending", {})
	for key in deadline_pending.keys():
		_deadline_pending[StringName(String(key))] = true
	_pending_rewards.clear()
	var pending_rewards: Dictionary = data.get("pending_rewards", {})
	for key in pending_rewards.keys():
		_pending_rewards[StringName(String(key))] = true
	_claimed_rewards.clear()
	var claimed_rewards: Dictionary = data.get("claimed_rewards", {})
	for key in claimed_rewards.keys():
		_claimed_rewards[StringName(String(key))] = true
	_connect_events()
	_start_flag_quests()
	quest_log_changed.emit()
	return true


# --- Esdeveniments d'objectiu -------------------------------------------------

## Notifica que un flag de missió ha canviat (des del DialogueManager).
func notify_flag(flag: String, value: Variant) -> void:
	for qid in _quests:
		if _status[qid] != Status.ACTIVE:
			continue
		for obj in _objectives(qid):
			if String(obj.get("type", "")) != "flag":
				continue
			if String(obj.get("target", "")) != flag:
				continue
			var expected: Variant = obj.get("value", true)
			_set_progress(qid, String(obj.get("id", "")), 1 if value == expected else 0)


## Notifica que s'ha eliminat un enemic d'un tipus concret.
func notify_enemy_killed(enemy_id: StringName) -> void:
	for qid in _quests:
		if _status[qid] != Status.ACTIVE:
			continue
		for obj in _objectives(qid):
			if String(obj.get("type", "")) != "enemy":
				continue
			if StringName(String(obj.get("target", ""))) != enemy_id:
				continue
			var oid := String(obj.get("id", ""))
			var required := objective_required(qid, oid)
			_set_progress(qid, oid, mini(objective_progress(qid, oid) + 1, required))


## Notifica que s'ha arribat a una zona (objectiu d'un sol cop).
func notify_area(area_id: StringName) -> void:
	for qid in _quests:
		if _status[qid] != Status.ACTIVE:
			continue
		for obj in _objectives(qid):
			if String(obj.get("type", "")) != "area":
				continue
			if StringName(String(obj.get("target", ""))) != area_id:
				continue
			_set_progress(qid, String(obj.get("id", "")), 1)


# --- Consultes ----------------------------------------------------------------

## Totes les ids de missió carregades.
func get_quests() -> Array:
	return _quests.keys()


## La definició d'una missió ({} si no existeix).
func get_quest(quest_id: StringName) -> Dictionary:
	return _quests.get(quest_id, {}) as Dictionary


## L'estat d'una missió (Status). Per defecte AVAILABLE.
func get_status(quest_id: StringName) -> int:
	return int(_status.get(quest_id, Status.AVAILABLE))


func is_active(quest_id: StringName) -> bool:
	return get_status(quest_id) == Status.ACTIVE


## Àlies de compatibilitat per a "activa/seguiment".
func is_tracked(quest_id: StringName) -> bool:
	return is_active(quest_id)

func is_selected(quest_id: StringName) -> bool:
	return is_active(quest_id)

func is_followed(quest_id: StringName) -> bool:
	return is_active(quest_id)

func is_current(quest_id: StringName) -> bool:
	return is_active(quest_id)


func is_active_mission(quest_id: StringName) -> bool:
	return is_active(quest_id)

func is_tracked_mission(quest_id: StringName) -> bool:
	return is_active(quest_id)


func has_active_quest() -> bool:
	return not get_active_quest().is_empty()

func has_tracked_quest() -> bool:
	return not get_active_quest().is_empty()

func has_active() -> bool:
	return not get_active_quest().is_empty()


## Activa o desactiva una missió (amb booleà opcional).
func set_active(quest_id: StringName, active: bool = true) -> bool:
	if active:
		return start_quest(quest_id)
	untrack_quest(quest_id)
	return true

func set_tracked(quest_id: StringName, tracked: bool = true) -> bool:
	return set_active(quest_id, tracked)

func set_selected(quest_id: StringName, selected: bool = true) -> bool:
	return set_active(quest_id, selected)

func set_followed(quest_id: StringName, followed: bool = true) -> bool:
	return set_active(quest_id, followed)


func is_completed(quest_id: StringName) -> bool:
	return get_status(quest_id) == Status.COMPLETED


func is_failed(quest_id: StringName) -> bool:
	return get_status(quest_id) == Status.FAILED


## Ids de les missions actives.
func get_active_quests() -> Array:
	var out: Array = []
	for qid in _quests:
		if _status[qid] == Status.ACTIVE:
			out.append(qid)
	return out


## Ids de les missions completades.
func get_completed_quests() -> Array:
	var out: Array = []
	for qid in _quests:
		if _status[qid] == Status.COMPLETED:
			out.append(qid)
	return out


## Ids de les missions fallides.
func get_failed_quests() -> Array:
	var out: Array = []
	for qid in _quests:
		if _status[qid] == Status.FAILED:
			out.append(qid)
	return out


## Nom visible d'una missió.
func quest_name(quest_id: StringName) -> String:
	return String(get_quest(quest_id).get("name", String(quest_id)))


## Descripció d'una missió.
func quest_description(quest_id: StringName) -> String:
	return String(get_quest(quest_id).get("description", ""))


## Flags que poden desencadenar l'inici automàtic d'una missió
## (`start_on_flag` simple o llista, i `start_on_flags`).
func _start_gate_flags(quest_id: StringName) -> Array:
	var def := get_quest(quest_id)
	var flags: Array = []
	if def.has("start_on_flag"):
		var raw: Variant = def.get("start_on_flag")
		if raw is Array:
			flags.append_array(raw as Array)
		else:
			flags.append(raw)
	if def.has("start_on_flags") and def.get("start_on_flags") is Array:
		flags.append_array(def.get("start_on_flags") as Array)
	return flags


## Cert mentre una missió amb `start_on_flag`/`start_on_flags` encara no té cap
## dels flags desencadenants actiu. Aquestes missions no existeixen per al
## jugador fins llavors: no es llisten com a disponibles ni es poden seguir des
## del diari (p. ex. la Successió abans que l'Alcalde marxi o mori).
func is_start_gated(quest_id: StringName) -> bool:
	var flags := _start_gate_flags(quest_id)
	if flags.is_empty():
		return false
	var dm := _dialogue_manager()
	if dm == null:
		return true
	for raw_flag in flags:
		if _flag_is_truthy(dm.get_flag(String(raw_flag), false)):
			return false
	return true


## Cert si la missió s'ha de mostrar com a disponible al diari de missions.
func is_quest_available_in_log(quest_id: StringName) -> bool:
	return get_status(quest_id) == Status.AVAILABLE and not is_start_gated(quest_id)


## Id de la missió activa (la que es segueix al HUD). Cadena buida si no n'hi
## ha cap. Només n'hi ha una a la vegada.
func get_active_quest() -> StringName:
	for qid in _quests:
		if _status.get(qid, Status.AVAILABLE) == Status.ACTIVE:
			return qid
	return &""


func get_active_quest_id() -> StringName:
	return get_active_quest()

func get_tracked_quest_id() -> StringName:
	return get_active_quest()

func get_current_quest_id() -> StringName:
	return get_active_quest()


## Alias de `get_active_quest()` (singular) per compatibilitat amb diferents
## noms d'API.
func get_tracked_quest() -> StringName:
	return get_active_quest()

func get_current_quest() -> StringName:
	return get_active_quest()

func get_selected_quest() -> StringName:
	return get_active_quest()

func get_followed_quest() -> StringName:
	return get_active_quest()


## Àlies curts de lectura.
func get_active() -> StringName:
	return get_active_quest()

func get_tracked() -> StringName:
	return get_active_quest()

func get_current() -> StringName:
	return get_active_quest()

func get_selected() -> StringName:
	return get_active_quest()

func get_followed() -> StringName:
	return get_active_quest()


## Àlies addicionals amb "mission" en lloc de "quest" (i alguns en català).
func get_active_mission() -> StringName:
	return get_active_quest()

func get_tracked_mission() -> StringName:
	return get_active_quest()

func get_current_mission() -> StringName:
	return get_active_quest()

func set_active_mission(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func activate_mission(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func track_mission(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func select_mission(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func clear_active_mission() -> void:
	clear_active_quest()

func activar_missio(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func missio_activa() -> StringName:
	return get_active_quest()


## Selecciona una missió com a activa (només una a la vegada). És un àlies de
## `start_quest`: en activar-ne una, les altres actives es desactiven (el seu
## progrés es conserva).
func set_active_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func activate_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func track_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func select_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func set_tracked_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func set_current_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func follow_quest(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func make_active(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func set_quest_active(quest_id: StringName, active: bool = true) -> bool:
	if active:
		return start_quest(quest_id)
	untrack_quest(quest_id)
	return true

func activate(quest_id: StringName) -> bool:
	return start_quest(quest_id)


## Àlies curts (sol verb).
func track(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func untrack(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)

func select(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func deselect(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)

func follow(quest_id: StringName) -> bool:
	return start_quest(quest_id)

func unfollow(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)


## Desactiva la missió activa (o una de concreta). El seu progrés es conserva.
func clear_active_quest() -> void:
	for qid in _quests:
		if _status.get(qid, Status.AVAILABLE) == Status.ACTIVE:
			_status[qid] = Status.AVAILABLE
	quest_log_changed.emit()


func clear_active() -> void:
	clear_active_quest()

func clear_tracked() -> void:
	clear_active_quest()

func clear_current() -> void:
	clear_active_quest()

func clear_selected() -> void:
	clear_active_quest()

func clear_followed() -> void:
	clear_active_quest()

func clear_selected_quest() -> void:
	clear_active_quest()

func clear_tracked_quest() -> void:
	clear_active_quest()

func clear_current_quest() -> void:
	clear_active_quest()

func untrack_quest(quest_id: StringName = &"") -> void:
	if quest_id.is_empty():
		clear_active_quest()
		return
	if _quests.has(quest_id) and _status.get(quest_id, Status.AVAILABLE) == Status.ACTIVE:
		_status[quest_id] = Status.AVAILABLE
		quest_log_changed.emit()

func deselect_quest(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)

func unfollow_quest(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)

func deactivate_quest(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)

func deactivate(quest_id: StringName = &"") -> void:
	untrack_quest(quest_id)


## Propietats de conveniència (lectura/assignació) per a la missió activa.
var active_quest: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)

var tracked_quest: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)

var current_quest: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)

var selected_quest: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)

var followed_quest: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)


var active_mission: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)

var tracked_mission: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)


var active_quest_id: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)


var active: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)

var tracked: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)


## Propietat de conveniència que retorna la llista d'actives (0 o 1 element).
var active_quests: Array:
	get:
		return get_active_quests()

var tracked_quest_id: StringName:
	get:
		return get_active_quest()
	set(value):
		if value.is_empty():
			clear_active_quest()
		else:
			set_active_quest(value)


## Cert si un objectiu és opcional (`optional: true`). Els opcionals es mostren
## i es poden completar, però no compten per donar la missió per completada.
func objective_optional(quest_id: StringName, objective_id: String) -> bool:
	for obj in _objectives(quest_id):
		if String(obj.get("id", "")) == objective_id:
			return bool(obj.get("optional", false))
	return false


## Cert si un objectiu s'ha de mostrar al HUD i al diari. Un objectiu sense
## `show_if` sempre és visible; amb `show_if`, només quan la condició (del
## mateix format que les condicions de diàleg) es compleix. Així una missió pot
## revelar els objectius per etapes sense haver-ne de crear una de nova.
func objective_visible(quest_id: StringName, objective_id: String) -> bool:
	for obj in _objectives(quest_id):
		if String(obj.get("id", "")) != objective_id:
			continue
		if not obj.has("show_if"):
			return true
		return _condition_met(obj.get("show_if"))
	return true


## Objectius d'una missió (Array de Dictionary).
func get_objectives(quest_id: StringName) -> Array:
	var raw: Array = get_quest(quest_id).get("objectives", [])
	var out: Array = []
	for obj in raw:
		if obj is Dictionary:
			out.append(obj)
	return out


## Progrés actual d'un objectiu.
func objective_progress(quest_id: StringName, objective_id: String) -> int:
	return int(_progress.get(quest_id, {}).get(objective_id, 0))


## Quantitat requerida d'un objectiu (mínim 1).
func objective_required(quest_id: StringName, objective_id: String) -> int:
	for obj in _objectives(quest_id):
		if String(obj.get("id", "")) == objective_id:
			return maxi(1, int(obj.get("count", 1)))
	return 1


# --- Internes -----------------------------------------------------------------

## Connecta el gestor a les fonts d'esdeveniments (GameState i DialogueManager).
func _connect_events() -> void:
	var gs := _game_state()
	if gs != null and gs.inventory != null:
		if not gs.inventory.contents_changed.is_connected(_on_inventory_changed):
			gs.inventory.contents_changed.connect(_on_inventory_changed)
		if not gs.inventory.vaines_changed.is_connected(_on_vaines_changed):
			gs.inventory.vaines_changed.connect(_on_vaines_changed)
	if gs != null and gs.relations != null:
		if not gs.relations.relation_changed.is_connected(_on_faction_relation_changed):
			gs.relations.relation_changed.connect(_on_faction_relation_changed)
	var dm := _dialogue_manager()
	if dm != null and not dm.flag_changed.is_connected(_on_flag_changed):
		dm.flag_changed.connect(_on_flag_changed)
	var day_night := _clock()
	if day_night != null and day_night.has_signal("hour_changed") \
			and not day_night.hour_changed.is_connected(_on_clock_hour_changed):
		day_night.hour_changed.connect(_on_clock_hour_changed)


func _on_flag_changed(flag: String, value: Variant) -> void:
	notify_flag(flag, value)
	# Un termini pot dependre d'un flag (per exemple, comptar els dies només
	# quan el jugador accepta l'encàrrec). En activar-se, s'arma el compte.
	if _flag_is_truthy(value):
		for qid in _deadline_pending.keys():
			_arm_deadline(qid)
		# Només les missions el flag d'inici de les quals és el que ha canviat:
		# així una missió que el jugador ha deixat AVAILABLE (per seguir-ne una
		# altra) no es torna a activar sola per un flag qualsevol.
		_start_flag_quests(flag)
	if flag in SUCCESSION_DEATH_FLAGS and _flag_is_truthy(value):
		_handle_succession_death_flag(flag)
	elif flag == "assalt_camp_guanyat" and _flag_is_truthy(value):
		# Destruir el camp invalida també el camí del Doctor Garcia.
		_check_succession_candidate_lost()
	# Els canvis de flag també poden alterar els `show_if` dels objectius (per
	# exemple, el camí triat a Successió): refresquem el HUD i el diari.
	if not _quests.is_empty():
		quest_log_changed.emit()


## Interpreta el valor d'un flag com a cert/fals sense el constructor `bool()`,
## que en GDScript no accepta strings (p. ex. `govern_raso = "carlos"`).
static func _flag_is_truthy(value: Variant) -> bool:
	if value is bool:
		return value as bool
	if value is String:
		return not (value as String).is_empty()
	if value is StringName:
		return not (value as StringName).is_empty()
	if value is int or value is float:
		return float(value) != 0.0
	return value != null


## Arrenca les missions disponibles que declaren `start_on_flag` (o
## `start_on_flags`: qualsevol de la llista) i les quals el flag ja és cert.
## És el mecanisme genèric per obrir una missió quan canvia l'estat del món
## sense haver-la de lligar a un diàleg concret.
func _start_flag_quests(trigger_flag: String = "") -> void:
	var dm := _dialogue_manager()
	if dm == null:
		return
	for qid in _quests.keys():
		if _status.get(qid, Status.AVAILABLE) != Status.AVAILABLE:
			continue
		var flags := _start_gate_flags(qid)
		for raw_flag in flags:
			var flag_name := String(raw_flag)
			if trigger_flag != "" and flag_name != trigger_flag:
				continue
			if _flag_is_truthy(dm.get_flag(flag_name, false)):
				start_quest(qid)
				break


func _on_clock_hour_changed(_hour: int, _day: int) -> void:
	check_deadlines()
	for qid in _deadlines.keys():
		_maybe_emit_deadline_warning(qid)


func _on_inventory_changed() -> void:
	var gs := _game_state()
	if gs == null:
		return
	for qid in _quests:
		if _status[qid] != Status.ACTIVE:
			continue
		for obj in _objectives(qid):
			if String(obj.get("type", "")) != "item":
				continue
			var item_id := StringName(String(obj.get("target", "")))
			var oid := String(obj.get("id", ""))
			var required := objective_required(qid, oid)
			_set_progress(qid, oid, mini(gs.inventory.count_of(item_id), required))


func _on_vaines_changed(_amount: int) -> void:
	var gs := _game_state()
	if gs == null or gs.inventory == null:
		return
	for qid in _quests:
		if _status[qid] != Status.ACTIVE:
			continue
		for obj in _objectives(qid):
			if String(obj.get("type", "")) != "vaines":
				continue
			var oid := String(obj.get("id", ""))
			var required := objective_required(qid, oid)
			_set_progress(qid, oid, mini(gs.inventory.vaines, required))


func _on_faction_relation_changed(_faction: StringName, _value: int) -> void:
	for qid in _quests:
		if _status[qid] != Status.ACTIVE:
			continue
		for obj in _objectives(qid):
			if String(obj.get("type", "")) != "faction_allies":
				continue
			var oid := String(obj.get("id", ""))
			var required := objective_required(qid, oid)
			_set_progress(qid, oid, mini(_count_faction_allies(obj), required))


## Nombre de faccions del grup de l'objectiu que superen la relació mínima.
func _count_faction_allies(obj: Dictionary) -> int:
	var gs := _game_state()
	if gs == null or gs.relations == null:
		return 0
	var group: Array = []
	match String(obj.get("target", "all")):
		"main":
			group = Faction.MAIN
		"secondary":
			group = Faction.SECONDARY
		_:
			group = Faction.ALL
	var min_relation := int(obj.get("min_relation", DEFAULT_FACTION_RELATION))
	var count := 0
	for faction in group:
		if gs.relations.get_relation(StringName(faction)) >= min_relation:
			count += 1
	return count


## Arma un termini absolut de calendari (`deadline_day` + `deadline_hour`).
## No depèn de quan comença la missió ni de si el jugador la segueix: la data
## es compta des de l'inici de la partida. `deadline_day` comença a l'1.
func _arm_absolute_deadline(quest_id: StringName) -> void:
	var def := get_quest(quest_id)
	var day := float(def.get("deadline_day", 0.0))
	if day <= 0.0:
		return
	var hour := clampf(float(def.get("deadline_hour", 0.0)), 0.0, HOURS_PER_DAY)
	_deadlines[quest_id] = (day - 1.0) * HOURS_PER_DAY + hour


## Arma el termini relatiu d'una missió (`deadline_days`) si ja s'ha complert
## el flag d'inici (`deadline_start_flag`). No rearma una missió que ja el té.
func _arm_deadline(quest_id: StringName) -> void:
	if _deadlines.has(quest_id) or not _quests.has(quest_id):
		return
	var def := get_quest(quest_id)
	var days := float(def.get("deadline_days", 0.0))
	if days <= 0.0:
		return
	var start_flag := String(def.get("deadline_start_flag", ""))
	if not start_flag.is_empty():
		var dm := _dialogue_manager()
		if dm == null or not bool(dm.get_flag(start_flag, false)):
			# Encara no ha començat: es reintentarà quan canviï el flag.
			_deadline_pending[quest_id] = true
			return
	var now := _now_hours()
	if now < 0.0:
		_deadline_pending[quest_id] = true
		return
	_deadline_pending.erase(quest_id)
	_deadlines[quest_id] = now + days * HOURS_PER_DAY


## Marca una missió com a fallida pel pas del temps i aplica les conseqüències
## declarades al JSON (`on_fail_effects`). No es dona cap recompensa.
func _expire_quest(quest_id: StringName) -> void:
	if not fail_quest(quest_id):
		return
	var def := get_quest(quest_id)
	_apply_quest_effects(def.get("on_fail_effects", []))
	if quest_id == SUCCESSION_QUEST:
		_on_succession_timeout()


## Gestiona la mort d'un dels quatre candidats de Successió: si el candidat
## triat era ell, es netegen els assalts en curs; si ja són tots quatre morts,
## la missió fracassa i El Raso cau en anarquia.
func _handle_succession_death_flag(flag: String) -> void:
	var dm := _dialogue_manager()
	if dm == null:
		return
	if flag == "carlos_mort" \
			and _flag_is_truthy(dm.get_flag("assalt_camp_en_curs", false)) \
			and not _flag_is_truthy(dm.get_flag("assalt_camp_guanyat", false)):
		dm.set_flag("assalt_camp_en_curs", false)
	if flag == "javier_mort" \
			and _flag_is_truthy(dm.get_flag("assalt_ajuntament_en_curs", false)) \
			and not _flag_is_truthy(dm.get_flag("assalt_ajuntament_guanyat", false)):
		dm.set_flag("assalt_ajuntament_en_curs", false)
	if _all_succession_candidates_dead(dm):
		_trigger_succession_anarchy()
		return
	_check_succession_candidate_lost()


## Si el camí triat queda invalidat (mort del candidat o d'un ajudant
## imprescindible, com en Javier per al Doctor Garcia), desfà el compromís i
## avisa el jugador perquè pugui triar un altre successor.
func _check_succession_candidate_lost() -> void:
	if not _quests.has(SUCCESSION_QUEST):
		return
	var st := int(_status.get(SUCCESSION_QUEST, Status.AVAILABLE))
	if st == Status.COMPLETED or st == Status.FAILED:
		return
	var dm := _dialogue_manager()
	if dm == null:
		return
	if not _flag_is_truthy(dm.get_flag("successio_decidida", false)):
		return
	var candidate := String(dm.get_flag("successio_candidat", ""))
	if candidate.is_empty():
		return
	var reason := ""
	match candidate:
		"carlos":
			if _flag_is_truthy(dm.get_flag("carlos_mort", false)):
				reason = "EN CARLOS HA CAIGUT · Tria un altre successor"
		"andres":
			if _flag_is_truthy(dm.get_flag("andres_mort", false)):
				reason = "EL RECTOR ANDRÉS HA CAIGUT · Tria un altre successor"
		"garcia":
			if _flag_is_truthy(dm.get_flag("garcia_mort", false)) \
					or _flag_is_truthy(dm.get_flag("javier_mort", false)) \
					or _flag_is_truthy(dm.get_flag("assalt_camp_guanyat", false)):
				reason = "EL CAMÍ DEL DOCTOR GARCIA S'HA TREN CAT · Tria un altre successor"
		"vandalo":
			if _flag_is_truthy(dm.get_flag("javier_mort", false)):
				reason = "JAVIER HA CAIGUT · Tria un altre successor"
	if reason.is_empty():
		return
	dm.set_flag("successio_decidida", false)
	dm.set_flag("successio_candidat", "")
	dm.set_flag("assalt_camp_en_curs", false)
	dm.set_flag("assalt_ajuntament_en_curs", false)
	quest_notice.emit(SUCCESSION_QUEST, reason, "warning")
	quest_log_changed.emit()


## Emet un avís únic quan una missió amb termini creua els llindars de 5, 3 o
## 1 dies restants. També activa els flags d'alerta perquè el món hi reaccioni.
func _maybe_emit_deadline_warning(quest_id: StringName) -> void:
	if not _deadlines.has(quest_id):
		return
	var remaining := deadline_remaining_days(quest_id)
	if remaining < 0:
		return
	var threshold := 0
	for i in range(SUCCESSION_ALERT_DAYS.size() - 1, -1, -1):
		var days := SUCCESSION_ALERT_DAYS[i]
		if remaining <= days:
			threshold = days
			break
	if threshold == 0:
		return
	var warned := int(_deadline_warned_stage.get(quest_id, 0))
	if warned != 0 and threshold >= warned:
		return
	_deadline_warned_stage[quest_id] = threshold
	if quest_id == SUCCESSION_QUEST:
		var dm := _dialogue_manager()
		if dm != null:
			dm.set_flag("successio_alerta_%d" % threshold, true)
		var message := "EL RASO S'IMPATIENTA · Queden 5 dies per triar successor"
		var kind := "quest"
		if threshold == 3:
			message = "EL RASO ES TRENCA · Queden 3 dies per triar successor"
		elif threshold == 1:
			message = "ÚLTIM DIA · El Raso no esperarà més enllà d'avui"
			kind = "warning"
		quest_notice.emit(quest_id, message, kind)


func _all_succession_candidates_dead(dm: Node) -> bool:
	if dm == null:
		return false
	for flag in SUCCESSION_DEATH_FLAGS:
		if not _flag_is_truthy(dm.get_flag(flag, false)):
			return false
	return true


## El Raso sense cap dels quatre candidats: la Successió fracassa i tothom es
## torna hostil contra el jugador (`anarquia_raso`).
func _trigger_succession_anarchy() -> void:
	var dm := _dialogue_manager()
	if dm == null:
		return
	if _flag_is_truthy(dm.get_flag(ANARCHY_FLAG, false)):
		return
	if _quests.has(SUCCESSION_QUEST):
		var st := int(_status.get(SUCCESSION_QUEST, Status.AVAILABLE))
		if st != Status.COMPLETED and st != Status.FAILED:
			fail_quest(SUCCESSION_QUEST)
	dm.set_flag("assalt_camp_en_curs", false)
	dm.set_flag("assalt_ajuntament_en_curs", false)
	dm.set_flag(ANARCHY_FLAG, true)
	dm.set_flag("govern_raso", "")
	dm.set_flag("successio_final", "anarquia")
	if dm.has_method("request_epilogue"):
		dm.call("request_epilogue", &"anarquia")


## Termini de set dies esgotat: la missió ja és FAILED. Si en Carlos és viu,
## pren el poder pel seu compte, elimina els Vàndalos i tanca la Successió
## sense recompensa per al jugador. Si és mort, El Raso cau en anarquia.
func _on_succession_timeout() -> void:
	var dm := _dialogue_manager()
	if dm == null:
		return
	if _flag_is_truthy(dm.get_flag(ANARCHY_FLAG, false)):
		return
	if _carlos_is_dead(dm):
		_trigger_succession_anarchy()
		return
	dm.set_flag("assalt_camp_en_curs", false)
	dm.set_flag("assalt_camp_guanyat", true)
	dm.set_flag("javier_mort", true)
	dm.set_flag("vandal_vigilant_mort", true)
	dm.set_flag("vandal_bruto_mort", true)
	dm.set_flag("vandal_quimic_mort", true)
	dm.set_flag("govern_raso", "carlos")
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_resolta", true)
	dm.set_flag("successio_final", "carlos_auto")
	if dm.has_method("request_epilogue"):
		dm.call("request_epilogue", &"carlos_auto")


func _carlos_is_dead(dm: Node) -> bool:
	if dm != null and _flag_is_truthy(dm.get_flag("carlos_mort", false)):
		return true
	var gs := _game_state()
	if gs != null and gs.has_method("is_enemy_dead"):
		return bool(gs.call("is_enemy_dead", &"ajuntament_carlos"))
	return false


## Aplica efectes de diàleg (flags, objectes...) des del gestor de missions.
func _apply_quest_effects(effects: Variant) -> void:
	var dm := _dialogue_manager()
	if dm == null or not dm.has_method("apply_effects"):
		return
	dm.apply_effects(effects)


## Hora total del joc: dies transcorreguts × 24 + hora actual. -1 si no hi ha
## rellotge disponible (per exemple, en una prova sense `DayNight`).
func _now_hours() -> float:
	var day_night := _clock()
	if day_night == null:
		return -1.0
	if day_night.has_method("total_hours"):
		return float(day_night.call("total_hours"))
	var day_value: Variant = day_night.get("day")
	var time_value: Variant = day_night.get("time_of_day")
	if day_value == null or time_value == null:
		return -1.0
	return (float(int(day_value)) - 1.0) * HOURS_PER_DAY + float(time_value)


## Rellotge global (injectable per a les proves).
func _clock() -> Node:
	if clock != null and is_instance_valid(clock):
		return clock
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


## Sembra el progrés dels objectius que depenen de l'estat actual (silenciós).
func _sync_state_objectives(quest_id: StringName) -> void:
	var gs := _game_state()
	var dm := _dialogue_manager()
	for obj in _objectives(quest_id):
		var oid := String(obj.get("id", ""))
		match String(obj.get("type", "")):
			"flag":
				var expected: Variant = obj.get("value", true)
				var current: Variant = dm.get_flag(String(obj.get("target", ""))) if dm != null else false
				_set_progress(quest_id, oid, 1 if current == expected else 0, true)
			"item":
				if gs != null:
					var required := objective_required(quest_id, oid)
					var held := gs.inventory.count_of(StringName(String(obj.get("target", ""))))
					_set_progress(quest_id, oid, mini(held, required), true)
			"vaines":
				if gs != null and gs.inventory != null:
					var required_vaines := objective_required(quest_id, oid)
					_set_progress(quest_id, oid, mini(gs.inventory.vaines, required_vaines), true)
			"faction_allies":
				var required_factions := objective_required(quest_id, oid)
				_set_progress(quest_id, oid, mini(_count_faction_allies(obj), required_factions), true)
			_:
				pass


func _objectives(quest_id: StringName) -> Array:
	return get_objectives(quest_id)


## Avalua una condició de visibilitat amb el mateix motor que els diàlegs.
func _condition_met(cond: Variant) -> bool:
	if cond == null:
		return true
	var dm := _dialogue_manager()
	if dm == null:
		return false
	return dm.check_condition(cond)


## Defineix el progrés d'un objectiu (retallat a [0, required]). Emet senyals i
## comprova la completació llevat que sigui silenciós.
func _set_progress(quest_id: StringName, objective_id: String, value: int, silent := false) -> void:
	if not _quests.has(quest_id):
		return
	var prog: Dictionary = _progress[quest_id]
	var required := objective_required(quest_id, objective_id)
	var clamped := clampi(value, 0, required)
	var previous := int(prog.get(objective_id, 0))
	if previous == clamped:
		return
	prog[objective_id] = clamped
	if silent:
		return
	objective_progress_changed.emit(quest_id, objective_id, clamped, required)
	quest_updated.emit(quest_id)
	if quest_id == SUCCESSION_QUEST and clamped >= required and previous < required:
		_emit_succession_objective_notice(objective_id)
	quest_log_changed.emit()
	_check_completion(quest_id)


## Avís contextual en completar una fita important de Successió. Els objectius
## de retorn final no fan toast perquè ja surt el de missió completada.
func _emit_succession_objective_notice(objective_id: String) -> void:
	var final_objectives := [
		"triar_successor", "carlos_tornar", "andres_tornar",
		"garcia_tornar", "vandalo_tornar",
	]
	if objective_id in final_objectives:
		return
	var message := ""
	match objective_id:
		"carlos_assaltar_camp":
			message = "ASSALT SUPERAT: El camp dels Vàndalos ha caigut"
		"vandalo_assaltar":
			message = "ASSALT SUPERAT: L'Ajuntament és teu"
		"carlos_parlar_sargento", "garcia_parlar_sargento":
			message = "SUPORT ACONSEGUIT: Sargento"
		"andres_parlar_pilar":
			message = "SUPORT ACONSEGUIT: Pilar"
		"andres_acte":
			message = "LA CONGREGACIÓ HA PARLAT"
		"andres_parlar_sargento":
			message = "SUPORT ACONSEGUIT: La guàrdia del Sargento"
		"andres_parlar_carlos":
			message = "EN CARLOS HA CEDIT"
		"andres_parlar_javier":
			message = "EL CAMP DELS VÀNDALOS DEIXA LES ARMIES"
		"andres_convencer_garcia":
			message = "SUPORT OPCIONAL: El Doctor Garcia avala l'amnistia"
		"garcia_parlar_carlos":
			message = "LA GUÀRDIA S'HA SUMAT AL CONSELL"
		"vandalo_convencer_garcia":
			message = "SUPORT OPCIONAL: El Doctor Garcia ajudarà els ferits"
		_:
			message = "OBJECTIU COMPLETAT: " + _objective_description(SUCCESSION_QUEST, objective_id)
	if not message.is_empty():
		var kind := "quest"
		if objective_id == "vandalo_convencer_garcia" or objective_id == "andres_convencer_garcia":
			kind = "reward"
		quest_notice.emit(SUCCESSION_QUEST, message, kind)


func _objective_description(quest_id: StringName, objective_id: String) -> String:
	for obj in _objectives(quest_id):
		if String((obj as Dictionary).get("id", "")) == objective_id:
			return String((obj as Dictionary).get("description", ""))
	return objective_id


## Si tots els objectius estan satisfets, completa la missió.
func _check_completion(quest_id: StringName) -> void:
	if _status[quest_id] != Status.ACTIVE:
		return
	for obj in _objectives(quest_id):
		if bool(obj.get("optional", false)) or bool(obj.get("non_blocking", false)):
			continue
		var oid := String(obj.get("id", ""))
		if objective_progress(quest_id, oid) < objective_required(quest_id, oid):
			return
	complete_quest(quest_id)


## Cert si una definició de recompenses (XP, Vaines o objectes) té contingut.
func _rewards_have_payload(rewards: Variant) -> bool:
	if not (rewards is Dictionary):
		return false
	var r: Dictionary = rewards as Dictionary
	if int(r.get("xp", 0)) > 0:
		return true
	if int(r.get("vaines", 0)) > 0:
		return true
	var items: Variant = r.get("items", [])
	return items is Array and not (items as Array).is_empty()


## Cert si la definició de la missió té alguna recompensa real (XP, Vaines o
## objectes), sigui la recompensa per defecte o qualsevol de les variants.
## Les missions amb recompenses buides no generen cap pendent.
func _has_reward_payload(quest_id: StringName) -> bool:
	var def := get_quest(quest_id)
	if _rewards_have_payload(def.get("rewards", {})):
		return true
	var raw_variants: Variant = def.get("reward_variants", [])
	if raw_variants is Array:
		for raw in (raw_variants as Array):
			if raw is Dictionary and _rewards_have_payload((raw as Dictionary).get("rewards", {})):
				return true
	return false


## Dona les recompenses d'una missió (XP, Vaines i objectes) al GameState.
## Retorna el detall del que s'ha donat realment per poder avisar el jugador.
func _grant_rewards(quest_id: StringName) -> Array:
	var granted: Array = []
	var rewards: Variant = get_quest(quest_id).get("rewards", {})
	var variant := _resolve_reward_variant(quest_id)
	if not variant.is_empty() and variant.has("rewards"):
		rewards = variant.get("rewards", {})
	if not (rewards is Dictionary):
		return granted
	var reward_dict: Dictionary = rewards as Dictionary
	var gs := _game_state()
	if gs == null:
		return granted
	if reward_dict.has("xp"):
		var xp_gain := int(reward_dict["xp"])
		gs.gain_xp(xp_gain)
		if xp_gain > 0:
			granted.append({"kind": "xp", "amount": xp_gain})
	if reward_dict.has("vaines"):
		var vaines_gain := int(reward_dict["vaines"])
		gs.add_vaines(vaines_gain)
		if vaines_gain > 0:
			granted.append({"kind": "vaines", "amount": vaines_gain})
	if reward_dict.has("items") and reward_dict["items"] is Array:
		for entry in (reward_dict["items"] as Array):
			if not (entry is Dictionary):
				continue
			var def := ItemDB.by_id(StringName(String(entry.get("id", ""))))
			if def == null:
				continue
			var count := int(entry.get("count", 1))
			if gs.add_item(def, count):
				granted.append({
					"kind": "item",
					"id": String(def.id),
					"name": def.display_name,
					"count": count,
				})
			else:
				# Si el jugador va massa carregat, la recompensa no es perd:
				# cau a terra davant seu perquè la pugui recollir.
				_drop_reward_near_player(def.id, count)
	return granted


## Deixa a terra una recompensa que no ha cabut a l'inventari.
func _drop_reward_near_player(item_id: StringName, count: int) -> void:
	if item_id == &"" or count <= 0:
		return
	var tree := get_tree() if is_inside_tree() else null
	if tree == null:
		return
	var player := tree.get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var parent: Node = tree.current_scene if tree.current_scene != null else tree.root
	var forward := -player.global_transform.basis.z
	var drop_pos := player.global_position + forward * 1.2 + Vector3.UP * 0.2
	ItemPickupScript.spawn_drop(parent, drop_pos, item_id, count)


func _game_state() -> GameState:
	if game_state != null and is_instance_valid(game_state):
		return game_state
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState") as GameState


func _dialogue_manager() -> DialogueManager:
	if dialogue_manager != null and is_instance_valid(dialogue_manager):
		return dialogue_manager
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager") as DialogueManager
