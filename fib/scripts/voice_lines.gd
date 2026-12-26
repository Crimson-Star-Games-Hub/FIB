class_name VoiceLines
extends RefCounted
## Veu dels NPCs: resol quin fitxer d'àudio correspon a cada paràgraf de diàleg.
##
## Els àudios els genera `tools/voice_gen.py` amb l'API de VoiceStudio a partir
## de `dialogues/*.json` i els registra a `dialogues/voices/manifest.json`:
##
## ```json
## {"version": 1, "entries": {
##   "doctor_garcia/wake/0": {"file": "res://assets/Voice/doctor_garcia/wake__0.mp3", …}
## }}
## ```
##
## La clau és `npc/node/paràgraf`, exactament la partició que fa
## `DialogueManager._split_paragraphs()`. Si un paràgraf no té entrada (o el
## fitxer no s'ha importat), el joc funciona igual: només es mostra el text.

const MANIFEST_PATH := "res://dialogues/voices/manifest.json"

## Claus del manifest carregat (`""` → encara no s'ha llegit el fitxer).
static var _entries: Dictionary = {}
static var _manifest_loaded := false
## Àudio ja carregat, per no tornar a obrir el mateix fitxer a cada línia.
static var _streams: Dictionary = {}
## Claus que ja han sonat dins del diàleg obert ara mateix. Quan el diàleg
## torna a passar per un node ja vist, el text es mostra però la veu no repeteix.
static var _played: Dictionary = {}


## Comença un diàleg: a partir d'aquí cada línia pot tornar a sonar un cop.
static func begin_session() -> void:
	_played.clear()


## Retorna `true` la primera vegada que es demana una línia dins del diàleg
## actual i la marca com a dita. Les vegades següents retorna `false`, així
## que la veu no es repeteix si el diàleg torna a un node ja visitat.
static func claim(key: String) -> bool:
	if key == "" or _played.has(key):
		return false
	_played[key] = true
	return true


## Clau d'un paràgraf dins del manifest.
static func key_for(npc_id: StringName, node_id: String, paragraph_index: int) -> String:
	return "%s/%s/%d" % [String(npc_id), node_id, paragraph_index]


## Carrega (una sola vegada) el manifest i en retorna les entrades.
static func entries(force_reload := false) -> Dictionary:
	if _manifest_loaded and not force_reload:
		return _entries
	_manifest_loaded = true
	_entries = {}
	if not FileAccess.file_exists(MANIFEST_PATH):
		return _entries
	var f := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if f == null:
		push_warning("VoiceLines: no s'ha pogut obrir %s" % MANIFEST_PATH)
		return _entries
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		push_warning("VoiceLines: manifest invàlid a %s" % MANIFEST_PATH)
		return _entries
	var raw: Variant = (parsed as Dictionary).get("entries", {})
	if raw is Dictionary:
		_entries = raw as Dictionary
	return _entries


## Ruta `res://` de l'àudio d'un paràgraf, o `""` si no n'hi ha.
static func path_for(npc_id: StringName, node_id: String, paragraph_index: int) -> String:
	var entry: Variant = entries().get(key_for(npc_id, node_id, paragraph_index), null)
	if entry is Dictionary:
		var file := String((entry as Dictionary).get("file", ""))
		if file != "":
			return file
	elif entry is String:
		# Format antic (clau → ruta directa), per si algú edita el manifest a mà.
		return String(entry)
	return ""


## Àudio d'un paràgraf a punt per reproduir, o `null` si aquell paràgraf encara
## no té doblatge. Els àudios es queden a la memòria cau mentre duri la partida.
static func stream_for(npc_id: StringName, node_id: String, paragraph_index: int) -> AudioStream:
	var path := path_for(npc_id, node_id, paragraph_index)
	if path == "":
		return null
	if _streams.has(path):
		return _streams[path] as AudioStream
	if not ResourceLoader.exists(path):
		# Encara no importat (acabat de generar) o exportat sense l'àudio.
		return null
	var stream := load(path) as AudioStream
	if stream != null:
		_streams[path] = stream
	return stream


## Buidat de memòria cau (proves i recàrrega en calent dels àudios).
static func clear_cache() -> void:
	_entries = {}
	_streams = {}
	_played = {}
	_manifest_loaded = false
