extends Node
## Ambient de fons per zona (autoload `AmbientDirector`).
##
## Manté un llit sonor continu amb dos reproductors encreuats perquè canviar
## d'escena o de dia a nit no faci un tall sec. Els clips surten de
## `assets/Sounds/Ambiance/` i del pack CC0 de 500 efectes.

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")
const SFX_ROOT := "res://assets/Production/500-game-sound-effects/"
const INTERIOR := "res://assets/Sounds/Ambiance/creepy_ambiance.mp3"
const NIGHT := "res://assets/Sounds/Ambiance/creepy_ambiance_night_in_a_forest.mp3"
const EXTERIOR := SFX_ROOT + "16_ambiences/desert_48kHz_16bit_35.81s_01_s29.wav"
const FACTORY := SFX_ROOT + "17_machinery_technology/engine_circular_48kHz_16bit_5s_01_s15.wav"
const BUNKER := SFX_ROOT + "17_machinery_technology/computer_noise_48kHz_16bit_5s_01_s15.wav"
const CITY_DAY := AmbienceSoundLibrary.CITY_DAY_BED
const CITY_NIGHT := AmbienceSoundLibrary.CITY_NIGHT_BED
const MAIN_MENU := LocationRegistryScript.MAIN_MENU_SCENE

const TARGET_DB := -21.0
const SILENT_DB := -45.0
const FADE_TIME := 1.6
const CHECK_INTERVAL := 0.4

var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _active_a := true
var _current_path := ""
var _scene_path := ""
var _check_timer := 0.0
var _zone_gain_db := 0.0
var _fade: Tween
var _gain_fade: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_a = _make_player("AmbientA")
	_b = _make_player("AmbientB")
	var clock := get_node_or_null("/root/DayNight")
	if clock != null and clock.has_signal("phase_changed") \
			and not clock.is_connected("phase_changed", Callable(self, "_on_phase_changed")):
		clock.connect("phase_changed", Callable(self, "_on_phase_changed"))


func _process(delta: float) -> void:
	_check_timer -= delta
	if _check_timer > 0.0:
		return
	_check_timer = CHECK_INTERVAL
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return
	var scene_path := tree.current_scene.scene_file_path
	if scene_path != _scene_path:
		_scene_path = scene_path
		_apply_track()


func _on_phase_changed(_night: bool) -> void:
	_apply_track()


## Abaixa (o torna a pujar, amb 0) el llit de fons mentre el jugador és en un
## recinte silenciós. El crida `ZoneAudio`.
func set_zone_gain(db: float) -> void:
	_zone_gain_db = db
	if _fade == null or not _fade.is_running():
		_apply_zone_gain()


func bed_db() -> float:
	return TARGET_DB + _zone_gain_db


func _apply_zone_gain() -> void:
	var player := _a if _active_a else _b
	if player == null or not player.playing:
		return
	if _gain_fade != null:
		_gain_fade.kill()
	_gain_fade = create_tween()
	_gain_fade.tween_property(player, "volume_db", bed_db(), FADE_TIME)


func _track_for(scene_path: String) -> String:
	if scene_path.is_empty() or scene_path == MAIN_MENU:
		return ""
	var def := LocationRegistryScript.by_scene(scene_path)
	var clock := get_node_or_null("/root/DayNight")
	var night: bool = clock != null and clock.is_night()
	match def.ambience if def != null else &"interior":
		&"exterior":
			return NIGHT if night else EXTERIOR
		&"city":
			return CITY_NIGHT if night else CITY_DAY
		&"bunker":
			return BUNKER
		&"factory":
			return FACTORY
	return INTERIOR


func _apply_track() -> void:
	var track := _track_for(_scene_path)
	if track == _current_path:
		return
	_current_path = track
	if track.is_empty():
		_fade_out_all()
		return
	var incoming := _b if _active_a else _a
	var outgoing := _a if _active_a else _b
	incoming.stream = _stream(track)
	incoming.volume_db = SILENT_DB
	incoming.play()
	if _gain_fade != null:
		_gain_fade.kill()
	_fade = create_tween().set_parallel(true)
	_fade.tween_property(incoming, "volume_db", bed_db(), FADE_TIME)
	_fade.tween_property(outgoing, "volume_db", SILENT_DB, FADE_TIME)
	_fade.chain().tween_callback(outgoing.stop)
	# Si pel camí ha canviat el recinte, el volum s'acaba d'ajustar en arribar.
	_fade.chain().tween_callback(_apply_zone_gain)
	_active_a = not _active_a


func _fade_out_all() -> void:
	for player in [_a, _b]:
		if player == null or not player.playing:
			continue
		var tween := create_tween()
		tween.tween_property(player, "volume_db", SILENT_DB, FADE_TIME)
		tween.tween_callback(func() -> void: player.stop())


func _make_player(node_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = node_name
	player.bus = &"Ambience"
	player.volume_db = SILENT_DB
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(player)
	return player


func _stream(path: String) -> AudioStream:
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("AmbientDirector: no s'ha pogut carregar " + path)
		return null
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return stream
