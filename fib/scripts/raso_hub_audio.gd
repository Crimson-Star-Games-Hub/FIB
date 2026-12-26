class_name RasoHubAudio
extends Node3D
## Identitat sonora d'El Raso: capes posicionals i ambientals del hub.
##
## Cada capa és un `LoopedAudio3D` al bus `Ambience` amb el seu punt d'origen
## i la seva franja horària:
##   - `neon`: brunzit elèctric del rètol de neó del MOTEL (capvespre i nit);
##   - `market_chatter`: xerrameca del mercat de la vella gasolinera (obert);
##   - `radio`: una ràdio vella que fuig d'una finestra del barri oest (vespre);
##   - `wires`: vent xiulant entre els cables elèctrics (sempre);
##   - `birds`: ocells de dia a la Plaça Major (matí i tarda).
##
## Els fluxos surten de `AmbienceSoundLibrary.POSITIONAL_LOOPS` (sons propis
## generats amb `tools/make_hub_sounds.py`) i el mòdul es crea des de
## `raso_world.gd` amb el nom `AudioHubRaso`.

const CommunityScript := preload("res://scripts/raso_community.gd")
const LoopedAudio3D_SCRIPT := preload("res://scripts/looped_audio_3d.gd")

## [clau, nom del node, posició, volum dB, unit_size, max_distance, franja]
const LAYERS: Array = [
	[&"neon", "NeonMotel", Vector3(38.6, 11.0, 1.0), -14.0, 4.5, 30.0, [[18.0, 6.0]]],
	[&"market_chatter", "XerramecaMercat", Vector3(42.0, 2.2, 36.0), -17.0, 5.0, 30.0,
		CommunityScript.MARKET_HOURS],
	[&"radio", "RadioFinestra", Vector3(-38.7, 2.1, 1.5), -20.0, 2.0, 16.0, [[17.0, 23.5]]],
	[&"wires", "VentCables", Vector3(0.0, 6.5, 12.0), -20.0, 7.0, 46.0, []],
	[&"birds", "Ocells", Vector3(2.0, 4.5, -4.0), -19.0, 5.0, 32.0, [[6.0, 19.0]]],
]

var _players: Dictionary = {}
var _active: Dictionary = {}
var _hour := 12.0
var _built := false


func _ready() -> void:
	if not _built:
		build()
	var clock := _day_night()
	if clock != null and clock.has_signal("hour_changed"):
		if not clock.hour_changed.is_connected(_on_hour_changed):
			clock.hour_changed.connect(_on_hour_changed)


func _day_night() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func build() -> void:
	if _built:
		return
	_built = true
	for raw in LAYERS:
		var spec: Array = raw as Array
		var key := StringName(spec[0])
		var player := LoopedAudio3D_SCRIPT.new()
		player.name = String(spec[1])
		player.position = spec[2]
		player.bus = &"Ambience"
		player.target_volume_db = float(spec[3])
		player.fade_in_time = 2.2
		player.fade_out_time = 1.6
		player.unit_size = float(spec[4])
		player.max_distance = float(spec[5])
		player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		var stream := AmbienceSoundLibrary.positional_loop_stream(key)
		player.stream = stream
		add_child(player)
		_players[key] = player
		_active[key] = false
	var clock := _day_night()
	if clock != null:
		_hour = float(clock.get("time_of_day"))
	_apply_hour(_hour, false)


func _on_hour_changed(hour: int, _day: int) -> void:
	_apply_hour(float(hour), true)


## Franja en què està activa una capa (buit = sempre activa).
static func layer_hours(key: StringName) -> Array:
	for raw in LAYERS:
		var spec: Array = raw as Array
		if StringName(spec[0]) == key:
			return spec[6] as Array
	return []


static func layer_active_at_hour(key: StringName, hour: float) -> bool:
	var ranges := layer_hours(key)
	if ranges.is_empty():
		return true
	return CommunityScript.is_in_hours(hour, ranges)


func _apply_hour(hour: float, animate := true) -> void:
	_hour = fposmod(hour, 24.0)
	for raw in LAYERS:
		var key := StringName((raw as Array)[0])
		var active := layer_active_at_hour(key, _hour)
		_active[key] = active
		var player = _players.get(key)
		if player == null:
			continue
		if active:
			if animate:
				player.play_loop()
			elif not player.playing:
				# En arrencar l'escena les capes actives ja són en marxa sense
				# esperar el fade (evita silencis llargs en entrar de dia).
				player.volume_db = player.target_volume_db
				player.play()
				player.set("_on", true)
		elif animate:
			player.stop_loop()


func layer_count() -> int:
	return _players.size()


func is_layer_active(key: StringName) -> bool:
	return bool(_active.get(key, false))


func layer_player(key: StringName) -> LoopedAudio3D:
	return _players.get(key) as LoopedAudio3D


func active_layer_keys() -> Array:
	var out: Array = []
	for key in _active:
		if bool(_active[key]):
			out.append(key)
	return out


func current_hour() -> float:
	return _hour
