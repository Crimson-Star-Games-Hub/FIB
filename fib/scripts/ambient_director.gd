extends Node
## Ambient de fons per zona (autoload `AmbientDirector`).
##
## Manté un llit sonor continu amb dos reproductors encreuats perquè canviar
## d'escena o de dia a nit no faci un tall sec. Els clips surten de
## `assets/Sounds/Ambiance/` i del pack CC0 de 500 efectes.

const SFX_ROOT := "res://assets/Production/500-game-sound-effects/"
const INTERIOR := "res://assets/Sounds/Ambiance/creepy_ambiance.mp3"
const NIGHT := "res://assets/Sounds/Ambiance/creepy_ambiance_night_in_a_forest.mp3"
const EXTERIOR := SFX_ROOT + "16_ambiences/desert_48kHz_16bit_35.81s_01_s29.wav"
const FACTORY := SFX_ROOT + "17_machinery_technology/engine_circular_48kHz_16bit_5s_01_s15.wav"
const BUNKER := SFX_ROOT + "17_machinery_technology/computer_noise_48kHz_16bit_5s_01_s15.wav"
const MAIN_MENU := "res://scenes/main_menu.tscn"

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


func _track_for(scene_path: String) -> String:
	if scene_path.is_empty() or scene_path == MAIN_MENU:
		return ""
	if scene_path.ends_with("raso.tscn") or scene_path.ends_with("platja_naufragi.tscn") \
			or scene_path.ends_with("caos_arrabal.tscn") or scene_path.ends_with("caos_casco.tscn") \
			or scene_path.ends_with("caos_ensanche.tscn") or scene_path.ends_with("caos_estacion.tscn"):
		var clock := get_node_or_null("/root/DayNight")
		return NIGHT if clock != null and clock.is_night() else EXTERIOR
	if scene_path.ends_with("bunker.tscn"):
		return BUNKER
	if scene_path.ends_with("fabrica_conserves.tscn") \
			or scene_path.ends_with("fabrica_hierros.tscn") \
			or scene_path.ends_with("fabrica_textiles.tscn"):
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
	var tween := create_tween().set_parallel(true)
	tween.tween_property(incoming, "volume_db", TARGET_DB, FADE_TIME)
	tween.tween_property(outgoing, "volume_db", SILENT_DB, FADE_TIME)
	tween.chain().tween_callback(func() -> void: outgoing.stop())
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
