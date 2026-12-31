extends Node
## Director d'efectes de so (autoload `AudioDirector`).
##
## Centralitza els one-shots de so del joc en pools de reproductors 2D i 3D,
## evita crear un `AudioStreamPlayer` per cada efecte i enruta cada família al
## bus correcte: UI, SFX o Ambience. Els clips surten del pack CC0
## `assets/Production/500-game-sound-effects/` i de `assets/Sounds/`.

const SFX_ROOT := "res://assets/Production/500-game-sound-effects/"
## Xiulets dels ordinadors, generats amb `tools/make_terminal_assets.gd`.
const TERMINAL_ROOT := "res://assets/ui/terminal/"

const UI_PATHS := {
	"hover": SFX_ROOT + "01_ui_interface/hover_48kHz_16bit_0.06s_02_s16.wav",
	"click": SFX_ROOT + "01_ui_interface/click_48kHz_16bit_0.11s_01_s18.wav",
	"confirm": SFX_ROOT + "01_ui_interface/confirm_48kHz_16bit_0.29s_01_s13.wav",
	"error": SFX_ROOT + "01_ui_interface/error_48kHz_16bit_0.16s_01_s13.wav",
	"save": SFX_ROOT + "01_ui_interface/save_48kHz_16bit_3.43s_01_s18.wav",
	"load": SFX_ROOT + "01_ui_interface/load_48kHz_16bit_1.72s_01_s18.wav",
	"level_up": SFX_ROOT + "01_ui_interface/power_up_48kHz_16bit_0.61s_01_s11.wav",
	"hit": SFX_ROOT + "10_impacts_materials/impact_generic_light_48kHz_16bit_0.12s_02_s12.wav",
	"crit": SFX_ROOT + "10_impacts_materials/impact_bell_heavy_48kHz_16bit_0.7s_03_s12.wav",
	"empty": SFX_ROOT + "05_combat_ranged/empty_weapon_48kHz_16bit_0.1s_01_s30.wav",
	"broken": SFX_ROOT + "10_impacts_materials/metal_heavy_48kHz_16bit_0.36s_02_s12.wav",
	"death": SFX_ROOT + "01_ui_interface/game_over_48kHz_16bit_2.4s_01_s29.wav",
	"terminal_on": TERMINAL_ROOT + "terminal_on.wav",
	"terminal_key": TERMINAL_ROOT + "terminal_key.wav",
	"terminal_ok": TERMINAL_ROOT + "terminal_ok.wav",
	"terminal_error": TERMINAL_ROOT + "terminal_error.wav",
}

const FOOTSTEP_PATHS := {
	"wood": [
		SFX_ROOT + "02_footsteps/wood_48kHz_16bit_0.25s_01_s12.wav",
		SFX_ROOT + "02_footsteps/wood_48kHz_16bit_0.25s_02_s12.wav",
		SFX_ROOT + "02_footsteps/wood_48kHz_16bit_0.25s_03_s12.wav",
		SFX_ROOT + "02_footsteps/wood_48kHz_16bit_0.25s_04_s12.wav",
	],
	"concrete": [
		SFX_ROOT + "02_footsteps/concrete_48kHz_16bit_0.11s_01_s12.wav",
		SFX_ROOT + "02_footsteps/concrete_48kHz_16bit_0.11s_02_s12.wav",
		SFX_ROOT + "02_footsteps/concrete_48kHz_16bit_0.11s_03_s12.wav",
		SFX_ROOT + "02_footsteps/concrete_48kHz_16bit_0.11s_04_s12.wav",
	],
	"stone": [
		SFX_ROOT + "02_footsteps/stone_48kHz_16bit_0.29s_01_s31.wav",
		SFX_ROOT + "02_footsteps/hard_footstep_48kHz_16bit_0.49s_02_s27.wav",
		SFX_ROOT + "02_footsteps/hard_footstep_48kHz_16bit_0.58s_01_s27.wav",
	],
	"carpet": [
		SFX_ROOT + "02_footsteps/carpet_48kHz_16bit_0.14s_01_s12.wav",
		SFX_ROOT + "02_footsteps/carpet_48kHz_16bit_0.14s_02_s12.wav",
		SFX_ROOT + "02_footsteps/carpet_48kHz_16bit_0.14s_03_s12.wav",
	],
	"sand": [
		SFX_ROOT + "02_footsteps/sand_48kHz_16bit_0.3s_03_s03.wav",
		SFX_ROOT + "02_footsteps/sand_48kHz_16bit_0.32s_02_s03.wav",
		SFX_ROOT + "02_footsteps/sand_48kHz_16bit_0.41s_04_s03.wav",
		SFX_ROOT + "02_footsteps/sand_48kHz_16bit_0.44s_01_s03.wav",
	],
	"gravel": [
		SFX_ROOT + "02_footsteps/gravel_48kHz_16bit_0.7s_01_s31.wav",
		SFX_ROOT + "02_footsteps/s_walking_on_snow_covered_gravel_48kHz_16bit_0.48s_01_s02.wav",
	],
	"metal": [
		SFX_ROOT + "02_footsteps/hard_footstep_48kHz_16bit_0.49s_02_s27.wav",
		SFX_ROOT + "02_footsteps/hard_footstep_48kHz_16bit_0.58s_01_s27.wav",
	],
	"grass": [
		SFX_ROOT + "02_footsteps/grass_48kHz_16bit_0.67s_02_s12.wav",
		SFX_ROOT + "02_footsteps/grass_48kHz_16bit_0.69s_03_s12.wav",
		SFX_ROOT + "02_footsteps/grassy_footstep_48kHz_16bit_0.41s_01_s27.wav",
	],
}

const MOVEMENT_PATHS := {
	"land": SFX_ROOT + "03_movement_cloth_gear/jump_land_48kHz_16bit_0.41s_01_s21.wav",
}

## Enlairament del jugador: foley real compost (botí, roba, equip i bufit suau)
## amb una capa de fregament pròpia de cada superfície. Els WAV es generen amb
## `tools/make_movement_sounds.py` a partir de gravacions CC0 del pack.
const MOVEMENT_ROOT := "res://assets/Sounds/Movement/"
const JUMP_PATHS := {
	"concrete": MOVEMENT_ROOT + "jump_concrete.wav",
	"stone": MOVEMENT_ROOT + "jump_stone.wav",
	"wood": MOVEMENT_ROOT + "jump_wood.wav",
	"metal": MOVEMENT_ROOT + "jump_metal.wav",
	"carpet": MOVEMENT_ROOT + "jump_carpet.wav",
	"sand": MOVEMENT_ROOT + "jump_sand.wav",
	"gravel": MOVEMENT_ROOT + "jump_gravel.wav",
	"grass": MOVEMENT_ROOT + "jump_grass.wav",
}
const DEFAULT_JUMP_SURFACE := "concrete"
const JUMP_VOLUME_DB := -11.0

const COMBAT_PATHS := {
	"flesh": SFX_ROOT + "10_impacts_materials/impact_meat_48kHz_16bit_0.5s_01_s44.wav",
	"metal": SFX_ROOT + "10_impacts_materials/impact_metal_48kHz_16bit_0.48s_01_s44.wav",
	"wood": SFX_ROOT + "10_impacts_materials/impact_wood_48kHz_16bit_0.45s_01_s44.wav",
	"stone": SFX_ROOT + "10_impacts_materials/stone_48kHz_16bit_0.5s_01_s44.wav",
	"glass": SFX_ROOT + "10_impacts_materials/impact_glass_medium_48kHz_16bit_0.54s_01_s12.wav",
	"enemy_death": SFX_ROOT + "08_creatures_monsters/creature_death_48kHz_16bit_1.06s_01_s56.wav",
	"creature_hurt": SFX_ROOT + "08_creatures_monsters/creature_hurt_48kHz_16bit_0.47s_04_s57.wav",
	"dog_roar": SFX_ROOT + "08_creatures_monsters/roar_48kHz_16bit_0.64s_01_s56.wav",
	"dog_hurt": "res://assets/Sounds/Ambiance/dragon-studio-dog-howl-636728.mp3",
	"robot_hurt": SFX_ROOT + "10_impacts_materials/impact_metal_light_48kHz_16bit_0.25s_02_s12.wav",
	"robot_death": SFX_ROOT + "17_machinery_technology/robot_48kHz_16bit_0.81s_01_s27.wav",
	"player_hurt": SFX_ROOT + "09_human_nonverbal/freakedbreath_48kHz_16bit_1.24s_01_s27.wav",
	"heartbeat": SFX_ROOT + "09_human_nonverbal/heartbeat_48kHz_16bit_1.48s_01_s38.wav",
	"pickup": SFX_ROOT + "12_items_inventory/item_48kHz_16bit_0.34s_03_s56.wav",
	"loot": SFX_ROOT + "12_items_inventory/item_wood_48kHz_16bit_0.49s_01_s56.wav",
}

const UI_VOICE_COUNT := 6
const SFX_2D_VOICE_COUNT := 10
const SFX_3D_VOICE_COUNT := 16
const UI_VOLUME_DB := -13.0
const FOOTSTEP_VOLUME_DB := -17.0
const IMPACT_VOLUME_DB := -7.0
const HURT_VOLUME_DB := -11.0
const DOG_HURT_VOLUME_DB := -9.0
const DOG_HURT_VOLUME_SPREAD_DB := 2.0
const DOG_HURT_PITCH_MIN := 0.9
const DOG_HURT_PITCH_MAX := 1.12
const DOG_HURT_MAX_START_OFFSET := 0.08
## Gruny tènue quan el gos sent alguna cosa però encara no veu el jugador
## (mateix clip de rugit, més greu i fluix per sonar com un avís d'alerta).
const DOG_ALERT_VOLUME_DB := -19.0
const DOG_ALERT_PITCH_MIN := 0.70
const DOG_ALERT_PITCH_MAX := 0.82
const DOG_ALERT_UNIT_SIZE := 9.0

var _ui_players: Array[AudioStreamPlayer] = []
var _2d_players: Array[AudioStreamPlayer] = []
var _3d_players: Array[AudioStreamPlayer3D] = []
var _ui_next := 0
var _2d_next := 0
var _3d_next := 0
var _cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_pools()


func _ensure_pools() -> void:
	for i in range(UI_VOICE_COUNT):
		var player := AudioStreamPlayer.new()
		player.name = "UIVoice%d" % i
		player.bus = &"UI"
		player.volume_db = UI_VOLUME_DB
		add_child(player)
		_ui_players.append(player)
	for i in range(SFX_2D_VOICE_COUNT):
		var player := AudioStreamPlayer.new()
		player.name = "SFX2D%d" % i
		player.bus = &"SFX"
		add_child(player)
		_2d_players.append(player)
	for i in range(SFX_3D_VOICE_COUNT):
		var player := AudioStreamPlayer3D.new()
		player.name = "SFX3D%d" % i
		player.bus = &"SFX"
		player.unit_size = 8.0
		player.max_distance = 55.0
		player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(player)
		_3d_players.append(player)


# --- API pública ---------------------------------------------------------------

## So de la interfície. `kind` és una clau de `UI_PATHS`.
func play_ui(kind: StringName, volume_offset_db := 0.0, pitch := 1.0) -> bool:
	var path := String(UI_PATHS.get(String(kind), ""))
	if path.is_empty():
		return false
	var stream := _stream(path)
	if stream == null:
		return false
	var player := _free_ui()
	player.stream = stream
	player.volume_db = UI_VOLUME_DB + volume_offset_db
	player.pitch_scale = clampf(pitch, 0.5, 2.0)
	player.play()
	return true


## One-shot no posicional (passos, mal del jugador, etc.).
func play_2d(path: String, volume_db := -10.0, pitch := 1.0) -> bool:
	var stream := _stream(path)
	if stream == null:
		return false
	var player := _free_2d()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch, 0.5, 2.0)
	player.play()
	return true


## One-shot situat al món (impactes, enemics, portes...).
func play_3d(path: String, position: Vector3, volume_db := -8.0, pitch := 1.0, unit_size := 8.0, from_position := 0.0) -> bool:
	var stream := _stream(path)
	if stream == null:
		return false
	var player := _free_3d()
	player.stream = stream
	player.global_position = position
	player.volume_db = volume_db
	player.pitch_scale = clampf(pitch, 0.5, 2.0)
	player.unit_size = unit_size
	player.play(maxf(0.0, from_position))
	return true


## Passos del jugador. Tria un clip de la superfície i varia el to perquè no
## soni exactament igual a cada passa.
func play_footstep(surface: StringName, sprinting := false, crouching := false) -> bool:
	var key := String(surface)
	var paths: Array = FOOTSTEP_PATHS.get(key, FOOTSTEP_PATHS["stone"])
	if paths.is_empty():
		return false
	var path := String(paths[randi() % paths.size()])
	var pitch := randf_range(0.93, 1.07)
	var volume := FOOTSTEP_VOLUME_DB
	if sprinting:
		pitch += 0.04
		volume += 2.0
	elif crouching:
		volume -= 5.0
	return play_2d(path, volume, pitch)


## So d'enlairament segons la superfície que es trepitja (foley real compost).
func play_jump(surface: StringName = &"") -> bool:
	var key := String(surface)
	var path := String(JUMP_PATHS.get(key, JUMP_PATHS[DEFAULT_JUMP_SURFACE]))
	return play_2d(path, JUMP_VOLUME_DB, randf_range(0.95, 1.05))


func play_landing() -> bool:
	return play_2d(String(MOVEMENT_PATHS["land"]), -13.0, randf_range(0.92, 1.02))


func play_impact(material: StringName, position: Vector3) -> bool:
	var path := String(COMBAT_PATHS.get(String(material), COMBAT_PATHS["flesh"]))
	return play_3d(path, position, IMPACT_VOLUME_DB, randf_range(0.9, 1.1))


func play_enemy_hurt(position: Vector3, robot := false) -> bool:
	var path: String = String(COMBAT_PATHS["robot_hurt"] if robot else COMBAT_PATHS["creature_hurt"])
	return play_3d(path, position, -10.0, randf_range(0.9, 1.1))


func play_enemy_death(position: Vector3, robot := false) -> bool:
	var path: String = String(COMBAT_PATHS["robot_death"] if robot else COMBAT_PATHS["enemy_death"])
	return play_3d(path, position, -8.0, randf_range(0.9, 1.05))


## Rugit del gos mutant en iniciar una mossegada.
func play_dog_attack(position: Vector3) -> bool:
	return play_3d(String(COMBAT_PATHS["dog_roar"]), position, -10.0, randf_range(1.08, 1.24), 7.0)


## Gruny d'alerta del gos mutant quan ha sentit el jugador però encara no el veu.
func play_dog_alert(position: Vector3) -> bool:
	return play_3d(String(COMBAT_PATHS["dog_roar"]), position,
		DOG_ALERT_VOLUME_DB,
		randf_range(DOG_ALERT_PITCH_MIN, DOG_ALERT_PITCH_MAX),
		DOG_ALERT_UNIT_SIZE)


## Variació aleatòria de to, volum i punt d'entrada perquè cada cop que es
## colpeja un gos soni diferent sense allargar el clip des del principi.
func dog_hurt_variation() -> Dictionary:
	return {
		"pitch": randf_range(DOG_HURT_PITCH_MIN, DOG_HURT_PITCH_MAX),
		"volume_db": DOG_HURT_VOLUME_DB + randf_range(-DOG_HURT_VOLUME_SPREAD_DB, DOG_HURT_VOLUME_SPREAD_DB),
		"from_position": randf_range(0.0, DOG_HURT_MAX_START_OFFSET),
	}


## Udol del gos mutant en rebre un cop (clip propi, amb variació per impacte).
func play_dog_hurt(position: Vector3) -> bool:
	var variation := dog_hurt_variation()
	return play_3d(
		String(COMBAT_PATHS["dog_hurt"]),
		position,
		float(variation["volume_db"]),
		float(variation["pitch"]),
		7.0,
		float(variation["from_position"]),
	)


func play_player_hurt() -> bool:
	return play_2d(String(COMBAT_PATHS["player_hurt"]), HURT_VOLUME_DB, randf_range(0.95, 1.05))


func play_pickup() -> bool:
	return play_2d(String(COMBAT_PATHS["pickup"]), -12.0, randf_range(0.95, 1.05))


func play_loot(position: Vector3) -> bool:
	return play_3d(String(COMBAT_PATHS["loot"]), position, -12.0, randf_range(0.9, 1.1))


# --- Internals -----------------------------------------------------------------

func _stream(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path] as AudioStream
	var stream := load(path) as AudioStream
	if stream == null:
		push_warning("AudioDirector: no s'ha pogut carregar " + path)
		_cache[path] = null
		return null
	_cache[path] = stream
	return stream


func _free_ui() -> AudioStreamPlayer:
	for i in range(_ui_players.size()):
		var index := (_ui_next + i) % _ui_players.size()
		if not _ui_players[index].playing:
			_ui_next = (index + 1) % _ui_players.size()
			return _ui_players[index]
	var player := _ui_players[_ui_next]
	_ui_next = (_ui_next + 1) % _ui_players.size()
	return player


func _free_2d() -> AudioStreamPlayer:
	for i in range(_2d_players.size()):
		var index := (_2d_next + i) % _2d_players.size()
		if not _2d_players[index].playing:
			_2d_next = (index + 1) % _2d_players.size()
			return _2d_players[index]
	var player := _2d_players[_2d_next]
	_2d_next = (_2d_next + 1) % _2d_players.size()
	return player


func _free_3d() -> AudioStreamPlayer3D:
	for i in range(_3d_players.size()):
		var index := (_3d_next + i) % _3d_players.size()
		if not _3d_players[index].playing:
			_3d_next = (index + 1) % _3d_players.size()
			return _3d_players[index]
	var player := _3d_players[_3d_next]
	_3d_next = (_3d_next + 1) % _3d_players.size()
	return player
