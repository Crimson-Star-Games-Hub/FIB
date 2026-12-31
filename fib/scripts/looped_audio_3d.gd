class_name LoopedAudio3D
extends AudioStreamPlayer3D
## Bucle d'ambient 3D amb entrada i sortida suaus.
##
## Pensat per a sons continus d'escena (maquinària, generadors, brunzits) que
## s'encenen en un moment concret i han de quedar de fons. El propietari li
## assigna `stream`, `position`, `unit_size`, `max_distance` i
## `target_volume_db`, i després només crida `play_loop()` / `stop_loop()`.

## Volum de partida del *fade* d'entrada i de destí del de sortida.
const SILENT_DB := -50.0

## Volum final del bucle i durades dels *fades*.
@export var target_volume_db := -12.0
@export var fade_in_time := 2.0
@export var fade_out_time := 0.8

var _on := false
var _tween: Tween


func _ready() -> void:
	bus = &"Ambience"


## Arrenca el bucle (si ja sonava, no el reinicia) i hi entra suaument.
func play_loop() -> void:
	if _on:
		return
	_on = true
	_kill_tween()
	if not playing:
		volume_db = SILENT_DB
		play()
	_tween = create_tween()
	_tween.tween_property(self, "volume_db", target_volume_db, fade_in_time)


## Posa el bucle en marxa ja a ple volum: en entrar a un lloc on sempre sonava.
func start_now() -> void:
	_on = true
	_kill_tween()
	volume_db = target_volume_db
	if not playing:
		play()


## Apaga el bucle amb un *fade* de sortida i l'atura en acabar.
func stop_loop() -> void:
	if not _on and not playing:
		return
	_on = false
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(self, "volume_db", SILENT_DB, fade_out_time)
	_tween.tween_callback(_stop_if_idle)


## Cert mentre el bucle hauria d'estar sonant (encara que el *fade* no hagi
## acabat).
func is_looping() -> bool:
	return _on


func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()


func _stop_if_idle() -> void:
	if not _on:
		stop()
