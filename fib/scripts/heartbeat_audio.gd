class_name HeartbeatAudio
extends AudioStreamPlayer
## Batec del cor quan el jugador està a punt de morir. És un reproductor 2D
## (no posicional) amb bucle; el volum i el to pugen a mesura que baixa la salut.

const PATH := "res://assets/Production/500-game-sound-effects/09_human_nonverbal/heartbeat_48kHz_16bit_1.48s_01_s38.wav"
const THRESHOLD := 0.35
const SILENT_DB := -60.0
const MIN_DB := -24.0
const MAX_DB := -8.0

var _ratio := 1.0


func _ready() -> void:
	bus = &"SFX"
	stream = load(PATH) as AudioStream
	if stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	volume_db = SILENT_DB
	process_mode = Node.PROCESS_MODE_PAUSABLE


## Actualitza el batec segons la salut restant (0..1).
func set_health_ratio(ratio: float) -> void:
	_ratio = clampf(ratio, 0.0, 1.0)
	if _ratio > THRESHOLD:
		if playing:
			stop()
		return
	var intensity := clampf((THRESHOLD - _ratio) / THRESHOLD, 0.0, 1.0)
	volume_db = lerpf(MIN_DB, MAX_DB, intensity)
	pitch_scale = lerpf(0.94, 1.16, intensity)
	if not playing and is_inside_tree():
		play()
