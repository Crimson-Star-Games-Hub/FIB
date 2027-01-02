extends Node3D
## Balisa de recollida de la Guàrdia Atlàntica: un reflector sobre trípode que apunta al cel, un llum vermell que
## fa pampallugues i un xiulet que se sent de tota la cala. És el que la Salma sent des de la torre, i el que porta
## el jugador fins a l'escorta. Calla quan l'android que la guarda ja no és viu.

const SOUND := preload("res://assets/Sounds/Ambiance/guerra/guardia_balisa.wav")
const CampFire := preload("res://scripts/camp_fire.gd")
const PERIOD := 2.6
const FLASH := 0.35
## L'avís visual surt un cop de cada tants xiulets, i només si hi ets prou a prop per sentir-los.
const CUE_EVERY := 5
const HEARD_AT := 45.0
const LAMP := Vector3(0.0, 1.75, 0.0)
const RED := Color(1.0, 0.12, 0.06)
const RED_ENERGY := 5.0
const BEAM_ENERGY := 9.0
## El llum es veu de tota la cala: l'halo no es fa més petit del que cal per distingir-lo de lluny.
const HALO_SIZE := 1.9

var guard: Node3D
var _left := 0.6
var _beeps := 0
var _red: OmniLight3D
var _beam: SpotLight3D
var _halo: Sprite3D
var _audio: AudioStreamPlayer3D


func _ready() -> void:
	var tripod := ReservaAssets.spawn(self, "RV_SearchlightTripod", Vector3.ZERO, 25.0, 1.0, false)
	if tripod != null:
		PropCollision.add_for_prop(tripod, MansionAssets.local_aabb(tripod.get_child(0)), "RV_SearchlightTripod")
	_red = OmniLight3D.new()
	_red.position = LAMP + Vector3.UP * 0.15
	_red.light_color = RED
	_red.light_energy = 0.0
	_red.omni_range = 11.0
	DistrictShadows.limit_light(_red)
	add_child(_red)
	_halo = Sprite3D.new()
	_halo.texture = CampFire._texture()
	_halo.pixel_size = HALO_SIZE / float(_halo.texture.get_width())
	_halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_halo.shaded = false
	_halo.modulate = RED
	_halo.position = _red.position
	_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_halo)
	_beam = SpotLight3D.new()
	_beam.position = LAMP
	_beam.rotation_degrees.x = 90.0
	_beam.light_color = Color(1.0, 0.72, 0.62)
	_beam.light_energy = BEAM_ENERGY
	_beam.light_volumetric_fog_energy = 3.0
	_beam.spot_range = 40.0
	_beam.spot_angle = 5.0
	add_child(_beam)
	_audio = AudioStreamPlayer3D.new()
	_audio.stream = SOUND
	_audio.bus = &"SFX"
	_audio.unit_size = 9.0
	_audio.max_distance = 70.0
	_audio.position = LAMP
	add_child(_audio)


func is_on() -> bool:
	return is_instance_valid(guard) and not bool(guard.get("_dead"))


func _process(delta: float) -> void:
	if not is_on():
		_red.visible = false
		_halo.visible = false
		_beam.visible = false
		set_process(false)
		return
	_left -= delta
	# Amb moviment reduït el llum es queda encès: res de pampallugues.
	var lit: bool = _left > PERIOD - FLASH or GameSettings.access[&"reduced_motion"]
	_red.light_energy = RED_ENERGY if lit else 0.0
	_halo.visible = lit
	if _left <= 0.0:
		_left = PERIOD
		_beep()


func _beep() -> void:
	_audio.play()
	_beeps += 1
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if _beeps % CUE_EVERY == 1 and player != null and player.global_position.distance_to(global_position) < HEARD_AT:
		SoundCues.notify(self, "XIULET D'UNA BALISA", global_position + LAMP)
