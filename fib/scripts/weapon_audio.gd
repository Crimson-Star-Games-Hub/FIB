class_name WeaponAudio
extends Node3D
## Reproductor dels sons de les armes.
##
## Es crea com a fill de la càmera del jugador, però és un `Node3D` genèric:
## també es pot penjar d'un NPC o d'un enemic quan disparin. Fa servir un petit
## conjunt de veus `AudioStreamPlayer3D` perquè el tret, la recàrrega i el
## llançament puguin sonar alhora o encavalcar-se sense tallar-se.
##
## Les rutes dels sons viuen a `WeaponSoundLibrary`; aquí només es reprodueixen.

const WeaponSoundLibraryScript := preload("res://scripts/weapon_sound_library.gd")

## Nombre màxim de sons simultanis. Amb les armes ràpides, els trossos llargs
## dels trets s'encavalquen; quan no queda cap veu lliure se'n recicla la més
## antiga perquè el tret nou sempre se senti.
const VOICE_COUNT := 6
## Volum comú dels sons de les armes (dB).
const VOLUME_DB := -4.0
## Mida d'unitat i abast: el jugador els sent a ple volum i els NPCs llunyans
## s'atenuen amb la distància.
const UNIT_SIZE := 12.0
const MAX_DISTANCE := 110.0

var _voices: Array[AudioStreamPlayer3D] = []
var _next_voice := 0


## Crea les veus de so la primera vegada que cal reproduir res. Així el node es
## pot instanciar i provar sense dependre de `_ready()`.
func _ensure_voices() -> void:
	if not _voices.is_empty():
		return
	for i in range(VOICE_COUNT):
		var voice := AudioStreamPlayer3D.new()
		voice.name = "WeaponVoice%d" % i
		voice.bus = &"SFX"
		voice.volume_db = VOLUME_DB
		voice.unit_size = UNIT_SIZE
		voice.max_distance = MAX_DISTANCE
		voice.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		voice.panning_strength = 1.2
		add_child(voice)
		_voices.append(voice)


## Reprodueix el so d'atac de l'arma. Retorna cert si hi havia un so.
func play_attack(weapon: ItemDef) -> bool:
	return _play(WeaponSoundLibraryScript.attack_stream(weapon))


## Reprodueix el so de recàrrega de l'arma. Retorna cert si hi havia un so.
func play_reload(weapon: ItemDef) -> bool:
	return _play(WeaponSoundLibraryScript.reload_stream(weapon))


## Atura el so de recàrrega de l'arma (canvi d'arma o final de la recàrrega),
## perquè un clip més llarg que el temps de recàrrega no quedi sonant de més.
func stop_reload(weapon: ItemDef) -> void:
	var stream := WeaponSoundLibraryScript.reload_stream(weapon)
	if stream == null:
		return
	for voice in _voices:
		if voice.stream == stream and voice.playing:
			voice.stop()


func _play(stream: AudioStream) -> bool:
	if stream == null:
		return false
	_ensure_voices()
	var voice := _free_voice()
	voice.stream = stream
	voice.play()
	return true


## Tria una veu lliure o, si totes estan sonant, la següent en torn (la més
## antiga), de manera que un tret nou no es quedi mai sense so.
func _free_voice() -> AudioStreamPlayer3D:
	for i in range(_voices.size()):
		var index := (_next_voice + i) % _voices.size()
		if not _voices[index].playing:
			_next_voice = (index + 1) % _voices.size()
			return _voices[index]
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % _voices.size()
	return voice
