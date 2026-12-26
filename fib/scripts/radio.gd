extends Node
## Ràdio global del joc (autoload `Radio`).
##
## Gestiona la música de fons de les emissores de ràdio. Ara mateix només hi ha
## **Senyal Extranya**, però el registre `STATIONS` està preparat per afegir-n'hi
## més sense tocar la resta del sistema.
##
## - La música **no sona al menú ni a la introducció**: només arrenca quan el
##   jugador crea un personatge (`GameState.start_new_character()`).
## - En acabar una cançó, en tria una altra a l'atzar entre les que estan
##   activades per a l'emissora, evitant repetir la que acaba de sonar.
## - El volum surt de `GameSettings.music_volume` (cursor de les opcions).
## - Les cançons activades/desactivades es desen a `user://radio.cfg`, de manera
##   que les cançons noves que s'afegeixin al directori surten activades per
##   defecte.

signal station_changed(station_id: StringName)
## Canvia la cançó actual (`path` buit quan s'atura la ràdio).
signal song_changed(path: String, title: String)
signal playback_changed(playing: bool)
## Ha canviat la tria de cançons d'una emissora.
signal selection_changed(station_id: StringName)

## Registre central d'emissores. Per afegir-ne una de nova, només cal una
## entrada amb el nom visible i la carpeta que conté els àudios.
const STATIONS: Dictionary = {
	&"senyal_extranya": {
		"name": "Senyal Extranya",
		"folder": "res://assets/Music/Senyal Extranya",
	},
	&"anys_daurats": {
		"name": "Anys Daurats",
		"folder": "res://assets/Music/Anys Daurats",
	},
}

const DEFAULT_STATION: StringName = &"senyal_extranya"
const SETTINGS_PATH := "user://radio.cfg"
const SECTION := "radio"
const AUDIO_EXTENSIONS: Array[String] = [".mp3", ".ogg", ".wav"]

## Fosa d'entrada de cada cançó (no hi ha tall sec entre pistes).
const FADE_IN_TIME := 0.6
const SILENT_DB := -80.0
const MIN_AUDIBLE_VOLUME := 0.001
const DEFAULT_MUSIC_VOLUME := 0.7
## Factor de volum aplicat a la música mentre dura un diàleg amb un NPC
## (la ràdio sona més fluixa perquè la veu i el text es puguin seguir).
const DIALOGUE_VOLUME_SCALE := 0.35
## Factor de volum aplicat a la música mentre hi ha un esdeveniment ambiental
## que ha de destacar (per exemple, el pas d'un dron). És més suau que el
## ducking de diàleg perquè el món no quedi en silenci.
const AMBIENT_VOLUME_SCALE := 0.5
const AMBIENT_FADE_TIME := 0.8

## Cert (per defecte) = cada canvi de selecció es desa sol a SETTINGS_PATH.
## Els tests el posen a false per no tocar l'arxiu real.
var auto_save := true

var current_station: StringName = DEFAULT_STATION

var _player: AudioStreamPlayer
var _started := false
var _current_path := ""
var _fade_tween: Tween
## Cert mentre hi ha un diàleg amb un NPC obert: baixa el volum de la música.
var _dialogue_active := false
## Cert mentre hi ha un esdeveniment ambiental que ha de destacar.
var _ambient_active := false
## Emissora -> Array[String] amb les rutes de les cançons desactivades.
var _disabled: Dictionary = {}
## Emissora -> Array[String] amb totes les cançons trobades al disc.
var _song_cache: Dictionary = {}

## Propietats públiques (àlies) per indicar que hi ha un diàleg obert.
var dialogue_active: bool:
	get:
		return _dialogue_active
	set(value):
		_set_dialogue_active(value)

var in_dialogue: bool:
	get:
		return _dialogue_active
	set(value):
		_set_dialogue_active(value)


func _ready() -> void:
	# La ràdio ha de continuar sonant amb el joc en pausa (menú de pausa).
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_player()
	load_selection()
	if GameSettings != null:
		GameSettings.settings_changed.connect(_apply_volume)
	_apply_volume()
	_connect_dialogue_manager()


# --- API d'emissora ----------------------------------------------------------

## Identificadors de totes les emissores registrades.
func station_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for key in STATIONS.keys():
		ids.append(StringName(key))
	return ids


## Nom visible d'una emissora.
func station_name(station_id: StringName = &"") -> String:
	var id := _sanitize_station(station_id)
	return String((STATIONS[id] as Dictionary).get("name", "Ràdio"))


## Canvia d'emissora. Si la ràdio estava sonant, continua amb la nova.
func set_station(station_id: StringName) -> void:
	var id := _sanitize_station(station_id)
	if id == current_station:
		return
	current_station = id
	_current_path = ""
	_stop_player()
	if auto_save:
		save_selection()
	station_changed.emit(id)
	if _started:
		play_next()


# --- Cançons -----------------------------------------------------------------

## Totes les cançons d'una emissora, ordenades pel nom del fitxer.
func station_songs(station_id: StringName = &"") -> Array[String]:
	var id := _sanitize_station(station_id)
	var result: Array[String] = []
	if _song_cache.has(id):
		for path in _song_cache[id]:
			result.append(String(path))
		return result
	var folder := String((STATIONS[id] as Dictionary).get("folder", ""))
	if folder.is_empty():
		return result
	for entry in ResourceLoader.list_directory(folder):
		var lower := entry.to_lower()
		for ext in AUDIO_EXTENSIONS:
			if lower.ends_with(ext):
				result.append(folder.path_join(entry))
				break
	result.sort()
	_song_cache[id] = result
	var copy: Array[String] = []
	for path in result:
		copy.append(path)
	return copy


## Rutes de les cançons desactivades d'una emissora.
func disabled_songs(station_id: StringName = &"") -> Array[String]:
	var id := _sanitize_station(station_id)
	var result: Array[String] = []
	var raw = _disabled.get(id, [])
	if raw is Array or raw is PackedStringArray:
		for path in raw:
			result.append(String(path))
	return result


## Cert si la cançó pot sonar a l'emissora indicada.
func is_song_enabled(path: String, station_id: StringName = &"") -> bool:
	var id := _sanitize_station(station_id)
	if not station_songs(id).has(path):
		return false
	return not disabled_songs(id).has(path)


## Rutes de les cançons que poden sonar a l'emissora indicada.
func enabled_songs(station_id: StringName = &"") -> Array[String]:
	var id := _sanitize_station(station_id)
	var off := disabled_songs(id)
	var result: Array[String] = []
	for path in station_songs(id):
		if not off.has(path):
			result.append(path)
	return result


## Activa o desactiva una cançó concreta. Desa la tria si `auto_save` és cert.
func set_song_enabled(path: String, enabled: bool, station_id: StringName = &"") -> void:
	var id := _sanitize_station(station_id)
	if not station_songs(id).has(path):
		return
	var list := disabled_songs(id)
	var changed := false
	if enabled and list.has(path):
		list.erase(path)
		changed = true
	elif not enabled and not list.has(path):
		list.append(path)
		changed = true
	if not changed:
		return
	_disabled[id] = list
	if auto_save:
		save_selection()
	selection_changed.emit(id)
	_after_selection_change(id)


## Activa o desactiva totes les cançons d'una emissora de cop.
func set_all_songs_enabled(enabled: bool, station_id: StringName = &"") -> void:
	var id := _sanitize_station(station_id)
	var list: Array[String] = []
	if not enabled:
		for path in station_songs(id):
			list.append(path)
	_disabled[id] = list
	if auto_save:
		save_selection()
	selection_changed.emit(id)
	_after_selection_change(id)


## Títol llegible d'una cançó (nom del fitxer sense extensió).
static func song_title(path: String) -> String:
	return path.get_file().get_basename()


## Tria una cançó a l'atzar entre les activades. `exclude` evita repetir la que
## acaba de sonar tret que només n'hi hagi una d'activada.
func pick_random_song(exclude: String = "", station_id: StringName = &"") -> String:
	var enabled := enabled_songs(station_id)
	if enabled.is_empty():
		return ""
	var candidates: Array[String] = []
	for path in enabled:
		if path != exclude:
			candidates.append(path)
	if candidates.is_empty():
		candidates = enabled
	return candidates[randi() % candidates.size()]


# --- Reproducció -------------------------------------------------------------

## Arrenca la música (si no sonava ja). La crida `GameState` en crear personatge.
func start() -> void:
	_started = true
	# En mode headless (proves automatitzades) no es reprodueix àudio real: el
	# driver és mut i arrencar pistes només deixaria recursos oberts en sortir.
	if DisplayServer.get_name() == "headless":
		return
	if _player == null:
		_build_player()
	if _player != null and _player.playing:
		return
	play_next()


## Atura la música (menú principal, introducció o sortida de la partida).
func stop() -> void:
	_started = false
	_current_path = ""
	_ambient_active = false
	_stop_player()
	song_changed.emit("", "")
	playback_changed.emit(false)


## Toca la següent cançó aleatòria. Sense efecte si la ràdio no està activa.
func play_next(exclude: String = "") -> void:
	if not _started:
		return
	var next := pick_random_song(exclude, current_station)
	if next.is_empty():
		stop_playback_only()
		return
	_play_song(next)


## Ruta de la cançó actual (buida si no en sona cap).
func current_song_path() -> String:
	return _current_path


## Títol de la cançó actual (buit si no en sona cap).
func current_song_title() -> String:
	return song_title(_current_path) if not _current_path.is_empty() else ""


## Cert mentre la ràdio reprodueix música.
func is_playing() -> bool:
	return _player != null and _player.playing


# --- Persistència de la selecció --------------------------------------------

## Desa la tria de cançons a `path` (per defecte l'arxiu de l'usuari).
func save_selection(path: String = SETTINGS_PATH) -> Error:
	var cfg := ConfigFile.new()
	for id in STATIONS.keys():
		var stored: Array = []
		for song in disabled_songs(StringName(id)):
			stored.append(song)
		cfg.set_value(SECTION, "disabled_" + String(id), stored)
	cfg.set_value(SECTION, "station", String(current_station))
	return cfg.save(path)


## Carrega la tria de cançons des de `path`. Si no existeix, tot queda activat.
func load_selection(path: String = SETTINGS_PATH) -> Error:
	_disabled.clear()
	for id in STATIONS.keys():
		var empty: Array[String] = []
		_disabled[id] = empty
	var cfg := ConfigFile.new()
	var err := cfg.load(path)
	if err != OK:
		return err
	for id in STATIONS.keys():
		var raw = cfg.get_value(SECTION, "disabled_" + String(id), [])
		var list: Array[String] = []
		if raw is Array or raw is PackedStringArray:
			for song in raw:
				list.append(String(song))
		_disabled[id] = list
	var station_raw := String(cfg.get_value(SECTION, "station", String(current_station)))
	current_station = _sanitize_station(StringName(station_raw))
	return OK


# --- Diàleg (ducking de la música) ------------------------------------------

## Activa o desactiva la reducció de volum de la música mentre dura un diàleg
## amb un NPC. Idempotent: si l'estat no canvia, no fa res.
func set_dialogue_active(active: bool) -> void:
	_set_dialogue_active(active)


## Àlies de `set_dialogue_active` (nom alternatiu).
func set_in_dialogue(active: bool) -> void:
	_set_dialogue_active(active)


## Àlies de `set_dialogue_active` (nom alternatiu).
func set_dialogue_mode(active: bool) -> void:
	_set_dialogue_active(active)


## Marca que hi ha un diàleg obert (baixa la música).
func duck_for_dialogue() -> void:
	_set_dialogue_active(true)


## Marca que el diàleg s'ha tancat (restaura la música).
func unduck_dialogue() -> void:
	_set_dialogue_active(false)


## Àlies breu.
func duck() -> void:
	_set_dialogue_active(true)


## Àlies breu.
func unduck() -> void:
	_set_dialogue_active(false)


func is_dialogue_active() -> bool:
	return _dialogue_active


func is_ducked() -> bool:
	return _dialogue_active


# --- Ambient (ducking suau) --------------------------------------------------

## Activa o desactiva la reducció suau de la música mentre hi ha un so o un
## esdeveniment ambiental que ha de destacar. Idempotent.
func set_ambient_active(active: bool) -> void:
	_set_ambient_active(active)


## Àlies de `set_ambient_active`.
func duck_for_ambient() -> void:
	_set_ambient_active(true)


## Àlies de `set_ambient_active`.
func unduck_ambient() -> void:
	_set_ambient_active(false)


func is_ambient_active() -> bool:
	return _ambient_active


func is_ambient_ducked() -> bool:
	return _ambient_active


func _set_ambient_active(active: bool) -> void:
	if _ambient_active == active:
		return
	_ambient_active = active
	if _player != null:
		_fade_volume(_target_db(), AMBIENT_FADE_TIME)


func _set_dialogue_active(active: bool) -> void:
	if _dialogue_active == active:
		return
	_dialogue_active = active
	if _player != null:
		if _fade_tween != null and _fade_tween.is_valid():
			_fade_tween.kill()
		_player.volume_db = _target_db()


func _connect_dialogue_manager() -> void:
	var tree := get_tree()
	if tree == null:
		return
	var dm := tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		return
	if dm.has_signal("dialogue_started") and not dm.dialogue_started.is_connected(_on_dm_started):
		dm.dialogue_started.connect(_on_dm_started)
	if dm.has_signal("dialogue_ended") and not dm.dialogue_ended.is_connected(_on_dm_ended):
		dm.dialogue_ended.connect(_on_dm_ended)


func _on_dm_started(_npc_id: Variant = null, _npc_name: Variant = null) -> void:
	_set_dialogue_active(true)


func _on_dm_ended() -> void:
	_set_dialogue_active(false)


# --- Internals ---------------------------------------------------------------

func _sanitize_station(station_id: StringName) -> StringName:
	if not station_id.is_empty() and STATIONS.has(station_id):
		return station_id
	if STATIONS.has(DEFAULT_STATION):
		return DEFAULT_STATION
	return StringName(STATIONS.keys()[0])


func _build_player() -> void:
	if _player != null:
		return
	_player = AudioStreamPlayer.new()
	_player.name = "MusicPlayer"
	_player.bus = &"Music"
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_player.finished.connect(_on_song_finished)
	add_child(_player)


func _play_song(path: String) -> void:
	if _player == null:
		_build_player()
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("Ràdio: no s'ha pogut carregar la cançó " + path)
		stop_playback_only()
		return
	# Les pistes han de sonar senceres una vegada i deixar pas a la següent.
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = false
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	_current_path = path
	_player.stream = stream
	_player.volume_db = SILENT_DB
	_player.play()
	_fade_volume(_target_db(), FADE_IN_TIME)
	song_changed.emit(path, song_title(path))
	playback_changed.emit(true)


func _on_song_finished() -> void:
	if not _started:
		return
	var previous := _current_path
	play_next(previous)


## Atura la reproducció però deixa la ràdio activa (per exemple, si l'usuari
## ha desactivat totes les cançons i després n'activa alguna).
func stop_playback_only() -> void:
	_current_path = ""
	_stop_player()
	song_changed.emit("", "")
	playback_changed.emit(false)


func _stop_player() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	if _player != null and _player.playing:
		_player.stop()
	if _player != null:
		_player.volume_db = _target_db()


func _after_selection_change(station_id: StringName) -> void:
	if station_id != current_station or not _started:
		return
	if enabled_songs(station_id).is_empty():
		stop_playback_only()
	elif _player != null and not _player.playing:
		play_next()


func _target_db() -> float:
	var volume := 1.0
	if _dialogue_active:
		volume *= DIALOGUE_VOLUME_SCALE
	elif _ambient_active:
		volume *= AMBIENT_VOLUME_SCALE
	if volume <= MIN_AUDIBLE_VOLUME:
		return SILENT_DB
	return linear_to_db(volume)


func _apply_volume() -> void:
	if _player == null:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_player.volume_db = _target_db()


func _fade_volume(to_db: float, duration: float) -> void:
	if _player == null:
		return
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_player, "volume_db", to_db, duration)
