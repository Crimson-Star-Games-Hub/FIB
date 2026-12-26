extends RefCounted
## Estat i temporitzadors dels efectes de la Dosi de Tiza.
##
## La Tiza té dues fases:
##   - HIGH (eufòria): durant uns minuts el jugador es mou més de pressa, ataca
##     més ràpid cos a cos i recarrega abans les armes a distància.
##   - CRASH (baixada): el mateix efecte passat a negatiu (més lent) i la vista
##     es torna lleugerament borrosa a estones.
## Tornar a consumir Tiza reinicia l'eufòria i cancel·la la baixada.
##
## Aquest mòdul només calcula l'estat i els multiplicadors; l'estat persistent
## viu a `GameState` i el jugador, el HUD i l'inventari hi consulten els valors.

enum Phase { NONE, HIGH, CRASH }

# --- Durades (segons) ---------------------------------------------------------
const HIGH_DURATION := 180.0
const CRASH_DURATION := 180.0

# --- Multiplicadors de les tres mecàniques afectades --------------------------
# Velocitat de moviment (es multiplica directament).
const HIGH_MOVE_MULT := 1.25
const CRASH_MOVE_MULT := 0.80
# Velocitat d'atac cos a cos (es divideix el temps entre cops).
const HIGH_MELEE_SPEED_MULT := 1.30
const CRASH_MELEE_SPEED_MULT := 0.75
# Velocitat de recàrrega de les armes a distància (es divideix el temps).
const HIGH_RELOAD_SPEED_MULT := 1.35
const CRASH_RELOAD_SPEED_MULT := 0.72

# --- Visió borrosa intermitent de la baixada ----------------------------------
## Cada quant (segons) comença un episodi de visió borrosa.
const BLUR_INTERVAL := 7.0
## Retard dins del cicle fins que apareix el borrós.
const BLUR_PULSE_START := 2.5
## Durada de cada episodi borrós.
const BLUR_PULSE_DURATION := 1.6
## Intensitat màxima del borrós (0..1; el de l'alcohol és 1.0).
const BLUR_MAX_STRENGTH := 0.32

var phase: int = Phase.NONE
var time_left: float = 0.0
## Temps transcorregut des de l'inici de la fase actual (per al ritme del borrós).
var _phase_elapsed: float = 0.0


## Torna a l'estat inicial (sense efecte).
func reset() -> void:
	phase = Phase.NONE
	time_left = 0.0
	_phase_elapsed = 0.0


## Consumeix una dosi: comença (o reinicia) l'eufòria i cancel·la la baixada.
func use() -> void:
	phase = Phase.HIGH
	time_left = HIGH_DURATION
	_phase_elapsed = 0.0


## Avança els temporitzadors. Pot encadenar HIGH → CRASH → NONE en una sola
## crida si `delta` és prou gran.
func advance(delta: float) -> void:
	if phase == Phase.NONE or delta <= 0.0:
		return
	var remaining := delta
	while remaining > 0.0 and phase != Phase.NONE:
		var step: float = minf(remaining, time_left)
		time_left -= step
		_phase_elapsed += step
		remaining -= step
		if time_left <= 0.000001:
			if phase == Phase.HIGH:
				phase = Phase.CRASH
				time_left = CRASH_DURATION
				_phase_elapsed = 0.0
			else:
				reset()


## Multiplicador de la velocitat de moviment segons la fase actual.
func move_speed_multiplier() -> float:
	match phase:
		Phase.HIGH:
			return HIGH_MOVE_MULT
		Phase.CRASH:
			return CRASH_MOVE_MULT
		_:
			return 1.0


## Multiplicador de la velocitat d'atac cos a cos segons la fase actual.
func melee_speed_multiplier() -> float:
	match phase:
		Phase.HIGH:
			return HIGH_MELEE_SPEED_MULT
		Phase.CRASH:
			return CRASH_MELEE_SPEED_MULT
		_:
			return 1.0


## Multiplicador de la velocitat de recàrrega segons la fase actual.
func reload_speed_multiplier() -> float:
	match phase:
		Phase.HIGH:
			return HIGH_RELOAD_SPEED_MULT
		Phase.CRASH:
			return CRASH_RELOAD_SPEED_MULT
		_:
			return 1.0


## Intensitat actual del borrós de la baixada (0 = nítid). Només hi ha
## episodis curts repartits periòdicament durant la fase CRASH.
func blur_strength() -> float:
	if phase != Phase.CRASH:
		return 0.0
	var cycle: float = fmod(_phase_elapsed, BLUR_INTERVAL)
	if cycle < BLUR_PULSE_START or cycle > BLUR_PULSE_START + BLUR_PULSE_DURATION:
		return 0.0
	var t: float = (cycle - BLUR_PULSE_START) / BLUR_PULSE_DURATION
	return BLUR_MAX_STRENGTH * sin(PI * t)


## Dades serialitzables per desar la partida.
func to_save_data() -> Dictionary:
	return {
		"phase": phase,
		"time_left": time_left,
		"elapsed": _phase_elapsed,
	}


## Restaura l'estat desat. Si les dades no són vàlides, queda sense efecte.
func restore_from_save_data(data: Dictionary) -> void:
	reset()
	if data.is_empty():
		return
	var saved_phase := int(data.get("phase", Phase.NONE))
	if saved_phase != Phase.HIGH and saved_phase != Phase.CRASH:
		return
	phase = saved_phase
	var duration: float = HIGH_DURATION if phase == Phase.HIGH else CRASH_DURATION
	time_left = clampf(float(data.get("time_left", duration)), 0.001, duration)
	_phase_elapsed = clampf(float(data.get("elapsed", 0.0)), 0.0, duration)
