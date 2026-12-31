class_name AmbienceSoundLibrary
extends RefCounted
## Registre únic dels sons d'ambient del món.
##
## Agrupa les rutes dels efectes d'ambient que fan servir diversos sistemes:
## les portes, el brunzit de l'Inhibidor i el bucle de córrer. Així les
## rutes no queden escampades pels constructors d'escenes i, quan se n'afegeix
## un de nou, només cal tocar aquest fitxer.
##
## Els MP3 d'importació no porten bucle activat; `loop_stream()` l'activa en
## carregar els bucles llargs (brunzit i córrer).

const AMBIENCE_DIR := "res://assets/Sounds/Ambiance/"
const SFX_ROOT := "res://assets/Production/500-game-sound-effects/"

## Portes de fusta: dos sons diferents perquè no totes grinyolin igual.
const WOOD_DOOR_OPEN_PATHS: Array[String] = [
	AMBIENCE_DIR + "open_door_wood.mp3",
	AMBIENCE_DIR + "open_door_wood_creaking.mp3",
]
## Porta metàl·lica: un sol so, per a portes de clavegueram, naus i búnker.
const METAL_DOOR_OPEN_PATH := AMBIENCE_DIR + "open_door_metal.mp3"
const WOOD_DOOR_CLOSE_PATHS: Array[String] = [
	SFX_ROOT + "11_doors_locks/door_close_48kHz_16bit_0.46s_03_s41.wav",
	SFX_ROOT + "11_doors_locks/door_close_48kHz_16bit_0.59s_02_s41.wav",
	SFX_ROOT + "11_doors_locks/door_close_48kHz_16bit_0.92s_01_s41.wav",
]
const METAL_DOOR_CLOSE_PATH := SFX_ROOT + "10_impacts_materials/metal_heavy_48kHz_16bit_0.36s_02_s12.wav"
## Brunzit continu de l'Inhibidor al búnker.
const BUNKER_BUZZ_PATH := AMBIENCE_DIR + "ominous_buzzing_continuous_sound.mp3"
## Bucle de passos de cursa del jugador.
const RUNNING_LOOP_PATH := AMBIENCE_DIR + "running_loop.mp3"

## --- Fase D: bucles posicionals lligats als focus (posició 3D) ---------------
## Tots surten del pack CC0 de 500 efectes o d'Ambience. `loop_stream()` ara
## també activa el bucle dels WAV (abans només MP3/OGG).
const POS_WATER_LOOP := SFX_ROOT + "14_water_mud_slime/loop_water_loop_48kHz_16bit_6.37s_01_s49.wav"
const POS_DRIP_LOOP := SFX_ROOT + "14_water_mud_slime/loop_bubbles_loop_48kHz_16bit_4.41s_02_s53.wav"
const POS_STEAM_LOOP := SFX_ROOT + "14_water_mud_slime/water_boiling_loop_48kHz_16bit_4.49s_01_s52.wav"
const POS_FIRE_LOOP := SFX_ROOT + "15_nature_weather/fire_loop_48kHz_16bit_29.26s_01_s28.wav"
const POS_INSECTS_LOOP := SFX_ROOT + "15_nature_weather/cicada_48kHz_16bit_7.38s_01_s17.wav"
const POS_CRICKETS_LOOP := SFX_ROOT + "15_nature_weather/crickets_48kHz_16bit_5.14s_02_s17.wav"
const POS_WIND_LOOP := SFX_ROOT + "16_ambiences/forest_48kHz_16bit_30s_01_s29.wav"
const POS_HUM_LOOP := SFX_ROOT + "17_machinery_technology/computer_noise_48kHz_16bit_5s_01_s15.wav"
const POS_MACHINE_LOOP := SFX_ROOT + "17_machinery_technology/engine_circular_48kHz_16bit_5s_01_s15.wav"

## --- Identitat sonora d'El Raso (bucles propis generats amb `make_hub_sounds.py`) ---
const HUB_AUDIO_DIR := AMBIENCE_DIR + "hub/"
const POS_NEON_LOOP := HUB_AUDIO_DIR + "hub_neon_hum.wav"
const POS_MARKET_CHATTER_LOOP := HUB_AUDIO_DIR + "hub_market_chatter.wav"
const POS_RADIO_WINDOW_LOOP := HUB_AUDIO_DIR + "hub_radio_window.wav"
const POS_WIRES_LOOP := HUB_AUDIO_DIR + "hub_wind_wires.wav"
const POS_BIRDS_LOOP := HUB_AUDIO_DIR + "hub_birds.wav"

## --- Ciudad Caos (sons propis generats amb `make_caos_sounds.gd`) ---
const CAOS_AUDIO_DIR := AMBIENCE_DIR + "caos/"
const CITY_DAY_BED := CAOS_AUDIO_DIR + "caos_city_day.wav"
const CITY_NIGHT_BED := CAOS_AUDIO_DIR + "caos_city_night.wav"

## Registre únic àlies -> ruta dels bucles posicionals d'ambient (Fase D).
const POSITIONAL_LOOPS := {
	&"water": POS_WATER_LOOP,
	&"drip": POS_DRIP_LOOP,
	&"steam": POS_STEAM_LOOP,
	&"fire": POS_FIRE_LOOP,
	&"insects": POS_INSECTS_LOOP,
	&"crickets": POS_CRICKETS_LOOP,
	&"wind": POS_WIND_LOOP,
	&"hum": POS_HUM_LOOP,
	&"machine": POS_MACHINE_LOOP,
	&"neon": POS_NEON_LOOP,
	&"market_chatter": POS_MARKET_CHATTER_LOOP,
	&"radio": POS_RADIO_WINDOW_LOOP,
	&"wires": POS_WIRES_LOOP,
	&"birds": POS_BIRDS_LOOP,
	&"generator": CAOS_AUDIO_DIR + "caos_generator.wav",
	&"fountain": CAOS_AUDIO_DIR + "caos_fountain.wav",
	&"crowd": CAOS_AUDIO_DIR + "caos_crowd.wav",
	&"pigeons": CAOS_AUDIO_DIR + "caos_pigeons.wav",
}

## Sons solts d'ambient (`ZoneAudio.calls`): àlies -> variants.
const CALLS := {
	&"bell": [CAOS_AUDIO_DIR + "caos_bell.wav"],
	&"dog": [AMBIENCE_DIR + "dragon-studio-dog-howl-636728.mp3"],
	&"raven": [SFX_ROOT + "15_nature_weather/raven_48kHz_16bit_2.06s_02_s29.wav"],
	&"hammer": [
		SFX_ROOT + "20_tools_household/metal_hammer_hit_48kHz_16bit_1.62s_01_s32.wav",
		SFX_ROOT + "20_tools_household/metal_hammer_hit_48kHz_16bit_1.47s_02_s32.wav",
	],
	&"iron": [
		SFX_ROOT + "11_doors_locks/creak_48kHz_16bit_0.65s_01_s14.wav",
		SFX_ROOT + "11_doors_locks/creak_48kHz_16bit_0.83s_02_s14.wav",
	],
	&"sheet": [
		SFX_ROOT + "10_impacts_materials/metal_heavy_48kHz_16bit_0.36s_02_s12.wav",
		SFX_ROOT + "10_impacts_materials/impact_metal_light_48kHz_16bit_0.35s_01_s12.wav",
	],
	&"cloth": [
		SFX_ROOT + "03_movement_cloth_gear/cloth_48kHz_16bit_1.55s_01_s26.wav",
		SFX_ROOT + "03_movement_cloth_gear/cloth_48kHz_16bit_1.75s_03_s26.wav",
	],
	&"plates": [
		SFX_ROOT + "20_tools_household/impact_plate_light_48kHz_16bit_0.54s_01_s12.wav",
		SFX_ROOT + "20_tools_household/impact_plate_light_48kHz_16bit_0.65s_02_s12.wav",
	],
	&"cough": [
		SFX_ROOT + "09_human_nonverbal/cough_48kHz_16bit_1.07s_01_s27.wav",
		SFX_ROOT + "09_human_nonverbal/cough_48kHz_16bit_1.38s_02_s27.wav",
	],
	&"chain": [
		SFX_ROOT + "03_movement_cloth_gear/chainmail_48kHz_16bit_0.51s_01_s35.wav",
		SFX_ROOT + "03_movement_cloth_gear/chainmail_48kHz_16bit_0.54s_02_s35.wav",
	],
	&"drop": [
		SFX_ROOT + "14_water_mud_slime/water_drop_48kHz_16bit_0.39s_02_s32.wav",
		SFX_ROOT + "14_water_mud_slime/water_drop_48kHz_16bit_0.59s_03_s32.wav",
	],
}

static var _streams: Dictionary = {}


## Ruta del so d'obrir una porta segons el material.
static func door_open_path(metal: bool) -> String:
	return METAL_DOOR_OPEN_PATH if metal else wood_door_open_path()


## Ruta d'un dels dos sons de porta de fusta, triat a l'atzar.
static func wood_door_open_path(rng: RandomNumberGenerator = null) -> String:
	if WOOD_DOOR_OPEN_PATHS.is_empty():
		return ""
	var index := 0
	if rng != null:
		index = rng.randi_range(0, WOOD_DOOR_OPEN_PATHS.size() - 1)
	else:
		index = randi() % WOOD_DOOR_OPEN_PATHS.size()
	return WOOD_DOOR_OPEN_PATHS[index]


## Flux del so d'obrir una porta. Les portes de fusta alternen els dos sons.
static func door_open_stream(metal: bool, rng: RandomNumberGenerator = null) -> AudioStream:
	if metal:
		return stream_for_path(METAL_DOOR_OPEN_PATH)
	return stream_for_path(wood_door_open_path(rng))


## Flux del so de tancar una porta.
static func door_close_stream(metal: bool, rng: RandomNumberGenerator = null) -> AudioStream:
	if metal:
		return stream_for_path(METAL_DOOR_CLOSE_PATH)
	var index := 0
	if rng != null:
		index = rng.randi_range(0, WOOD_DOOR_CLOSE_PATHS.size() - 1)
	else:
		index = randi() % WOOD_DOOR_CLOSE_PATHS.size()
	return stream_for_path(WOOD_DOOR_CLOSE_PATHS[index])


## Flux del brunzit de l'Inhibidor, amb bucle activat.
static func bunker_buzz_stream() -> AudioStream:
	return loop_stream(BUNKER_BUZZ_PATH)


## Flux dels passos de cursa, amb bucle activat.
static func running_stream() -> AudioStream:
	return loop_stream(RUNNING_LOOP_PATH)


## Flux d'un bucle posicional d'ambient (Fase D) per àlies: `water`, `drip`,
## `steam`, `fire`, `insects`, `crickets`, `wind`, `hum` o `machine`.
static func positional_loop_stream(key: StringName) -> AudioStream:
	var path: String = POSITIONAL_LOOPS.get(key, "")
	if path.is_empty():
		return null
	return loop_stream(path)


## Ruta registrada d'un bucle posicional (per proves i documentació).
static func positional_loop_path(key: StringName) -> String:
	return String(POSITIONAL_LOOPS.get(key, ""))


## Una variant a l'atzar d'un so solt de `CALLS`.
static func call_stream(key: StringName, rng: RandomNumberGenerator) -> AudioStream:
	var paths: Array = CALLS.get(key, [])
	if paths.is_empty():
		return null
	return stream_for_path(String(paths[rng.randi_range(0, paths.size() - 1)]))


## Carrega (i recorda) un flux d'àudio. Retorna `null` si la ruta és buida o
## el recurs no existeix.
static func stream_for_path(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if _streams.has(path):
		return _streams[path] as AudioStream
	var stream := load(path) as AudioStream
	_streams[path] = stream
	return stream


## Carrega un flux i n'activa el bucle si el format ho permet (MP3, OGG i WAV).
static func loop_stream(path: String) -> AudioStream:
	var stream := stream_for_path(path)
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = maxi(1, int(wav.get_length() * float(wav.mix_rate)))
	return stream


## Buida la caché de fluxos. Els tests la fan servir en acabar per no deixar
## recursos retinguts fins al tancament del procés.
static func clear_cache() -> void:
	_streams.clear()
