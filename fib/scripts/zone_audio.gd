class_name ZoneAudio
extends Node3D
## So propi d'un lloc: capes i sons solts situats al món, amb el seu horari.
##
## Les dades són al camp `soundscape` de la fitxa del lloc
## (`scripts/locations/<id>.gd`) i el node el crea `location_scene.gd`:
##   - `loops`: bucles amb posició
##     `[so, nom, posició, volum dB, unit_size, max_distance, franges, to]`;
##     `so` és una clau d'`AmbienceSoundLibrary.POSITIONAL_LOOPS`.
##   - `calls`: sons solts que tornen de tant en tant
##     `[so, nom, posició, volum dB, unit_size, max_distance, franges,
##     [espera mínima, màxima], [to mínim, màxim]]`; `so` és una clau de `CALLS`.
##   - `chimes`: campanades a hores fixes
##     `[so, nom, posició, volum dB, unit_size, max_distance, {hora: tocs}]`.
##   - `quiet`: recintes on calla la remor de fons `[x0, z0, x1, z1, dB]`.
## Les franges són `[[inici, final], ...]`; buides volen dir «sempre».
##
## És ambient pur: cap d'aquests sons no informa de cap perill i per això no
## passen per `SoundCues`.

const CommunityScript := preload("res://scripts/raso_community.gd")
const LoopedAudioScript := preload("res://scripts/looped_audio_3d.gd")

const FADE_IN := 2.2
const FADE_OUT := 1.6
## Segons entre dues campanades seguides.
const CHIME_GAP := 2.8
## Cada quant es mira si el jugador és dins d'un recinte silenciós.
const QUIET_CHECK := 0.4

## [clau, nom del node, posició, volum dB, unit_size, max_distance, franges, to]
var layers: Array = []
var calls: Array = []
var chimes: Array = []
var quiet: Array = []

var _players: Dictionary = {}
var _active: Dictionary = {}
var _call_players: Array[AudioStreamPlayer3D] = []
var _call_wait: Array[float] = []
var _hour := 12.0
var _built := false
var _quiet_timer := 0.0
var _quiet_db := 0.0
var _rng := RandomNumberGenerator.new()


func setup(soundscape: Dictionary) -> void:
	layers = soundscape.get("loops", [])
	calls = soundscape.get("calls", [])
	chimes = soundscape.get("chimes", [])
	quiet = soundscape.get("quiet", [])


func _ready() -> void:
	if not _built:
		build()
	var clock := _day_night()
	if clock != null and clock.has_signal("hour_changed"):
		if not clock.hour_changed.is_connected(_on_hour_changed):
			clock.hour_changed.connect(_on_hour_changed)


func _exit_tree() -> void:
	_set_quiet(0.0)


func _day_night() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("DayNight")


## Nom amb què es demana una capa; per defecte, el del node.
func _layer_key(spec: Array) -> StringName:
	return StringName(spec[1])


func build() -> void:
	if _built:
		return
	_built = true
	_rng.randomize()
	for spec: Array in layers:
		var key := _layer_key(spec)
		var player := LoopedAudioScript.new()
		_place(player, spec)
		player.target_volume_db = float(spec[3])
		player.fade_in_time = FADE_IN
		player.fade_out_time = FADE_OUT
		player.pitch_scale = float(spec[7]) if spec.size() > 7 else 1.0
		player.stream = AmbienceSoundLibrary.positional_loop_stream(StringName(spec[0]))
		add_child(player)
		_players[key] = player
		_active[key] = false
	for spec: Array in calls + chimes:
		var player := AudioStreamPlayer3D.new()
		_place(player, spec)
		player.volume_db = float(spec[3])
		add_child(player)
		_call_players.append(player)
	for spec: Array in calls:
		_call_wait.append(_rng.randf() * float(spec[7][1]))
	var clock := _day_night()
	if clock != null:
		_hour = float(clock.get("time_of_day"))
	_apply_hour(_hour, false)
	set_process(not calls.is_empty() or not quiet.is_empty())


func _place(player: AudioStreamPlayer3D, spec: Array) -> void:
	player.name = String(spec[1])
	player.position = spec[2]
	player.bus = &"Ambience"
	player.unit_size = float(spec[4])
	player.max_distance = float(spec[5])
	player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE


# --- Horari -------------------------------------------------------------------

static func active_at(hour: float, ranges: Array) -> bool:
	return ranges.is_empty() or CommunityScript.is_in_hours(hour, ranges)


func _on_hour_changed(hour: int, _day: int) -> void:
	_apply_hour(float(hour), true)
	for i in chimes.size():
		var strokes := int((chimes[i][6] as Dictionary).get(hour, 0))
		if strokes > 0:
			_ring(_call_players[calls.size() + i], StringName(chimes[i][0]), strokes)


func _apply_hour(hour: float, animate := true) -> void:
	_hour = fposmod(hour, 24.0)
	for spec: Array in layers:
		var key := _layer_key(spec)
		var active := active_at(_hour, spec[6])
		_active[key] = active
		var player: LoopedAudio3D = _players.get(key)
		if player == null:
			continue
		if active and animate:
			player.play_loop()
		elif active:
			# En arrencar l'escena les capes actives ja són en marxa, sense
			# esperar el fade (evita silencis llargs en entrar).
			player.start_now()
		elif animate:
			player.stop_loop()


# --- Sons solts ---------------------------------------------------------------

func _process(delta: float) -> void:
	for i in calls.size():
		_call_wait[i] -= delta
		if _call_wait[i] <= 0.0:
			var spec: Array = calls[i]
			_call_wait[i] = _rng.randf_range(float(spec[7][0]), float(spec[7][1]))
			_play_call(_call_players[i], spec)
	_quiet_timer -= delta
	if _quiet_timer <= 0.0:
		_quiet_timer = QUIET_CHECK
		var camera := get_viewport().get_camera_3d()
		if camera != null:
			_set_quiet(quiet_db_at(camera.global_position))


## Toca el so si és l'hora i hi ha algú prou a prop per sentir-lo.
func _play_call(player: AudioStreamPlayer3D, spec: Array) -> void:
	if not active_at(_hour, spec[6]) or player.playing:
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null or camera.global_position.distance_to(player.global_position) > player.max_distance:
		return
	player.stream = AmbienceSoundLibrary.call_stream(StringName(spec[0]), _rng)
	player.pitch_scale = _rng.randf_range(float(spec[8][0]), float(spec[8][1]))
	player.play()


func _ring(player: AudioStreamPlayer3D, sound: StringName, strokes: int) -> void:
	player.stream = AmbienceSoundLibrary.call_stream(sound, _rng)
	player.max_polyphony = 3
	var tween := create_tween()
	for i in strokes:
		tween.tween_callback(player.play)
		tween.tween_interval(CHIME_GAP)


# --- Recintes silenciosos -----------------------------------------------------

func quiet_db_at(point: Vector3) -> float:
	for area: Array in quiet:
		if point.x >= float(area[0]) and point.x <= float(area[2]) \
				and point.z >= float(area[1]) and point.z <= float(area[3]):
			return float(area[4])
	return 0.0


func _set_quiet(db: float) -> void:
	if is_equal_approx(db, _quiet_db):
		return
	_quiet_db = db
	AmbientDirector.set_zone_gain(db)


# --- Consulta -----------------------------------------------------------------

func layer_count() -> int:
	return _players.size()


func is_layer_active(key: StringName) -> bool:
	return bool(_active.get(key, false))


func layer_player(key: StringName) -> LoopedAudio3D:
	return _players.get(key) as LoopedAudio3D


func current_hour() -> float:
	return _hour
