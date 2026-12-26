class_name RunAudio
extends AudioStreamPlayer
## Bucle de passos de cursa del jugador.
##
## És un reproductor **no posicional** (el so neix del propi personatge) amb una
## entrada i una sortida suaus perquè no cliqui en començar o aturar-se. El pot
## fer servir qualsevol actor que camini: només cal cridar `set_running(true)`
## mentre corri i `set_running(false)` quan s'aturi.

const AmbienceSoundLibraryScript := preload("res://scripts/ambience_sound_library.gd")

## Volum de repòs del bucle i volum silenciós per fer el *fade*.
const VOLUME_DB := -9.0
const SILENT_DB := -45.0
const FADE_IN := 0.18
const FADE_OUT := 0.22

var _on := false
var _tween: Tween


func _ready() -> void:
	bus = &"SFX"
	stream = AmbienceSoundLibraryScript.running_stream()
	volume_db = SILENT_DB


## Encén o apaga el bucle. Cridar-lo cada fotograma és segur: només actua quan
## l'estat canvia.
func set_running(on: bool) -> void:
	if on == _on:
		return
	_on = on
	_kill_tween()
	if on:
		if not playing:
			volume_db = SILENT_DB
			play()
		_tween = create_tween()
		_tween.tween_property(self, "volume_db", VOLUME_DB, FADE_IN)
	else:
		_tween = create_tween()
		_tween.tween_property(self, "volume_db", SILENT_DB, FADE_OUT)
		_tween.tween_callback(_stop_if_idle)


## Cert mentre el bucle hauria d'estar sonant (encara que el *fade* no hagi
## acabat).
func is_running() -> bool:
	return _on


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()


func _stop_if_idle() -> void:
	if not _on:
		stop()
