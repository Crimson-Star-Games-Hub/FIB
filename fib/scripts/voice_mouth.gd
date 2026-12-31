class_name VoiceMouth
extends RefCounted
## Obertura de la boca segons la veu que sona pel bus `Voice`.
##
## Un analitzador d'espectre separa les vocals (boca oberta) de les esses i les
## efes (boca gairebé tancada). Va abans del volum del bus: baixar la veu a la
## configuració no tanca la boca.

const BUS := &"Voice"
const VOWEL_LOW := 220.0
const VOWEL_HIGH := 1400.0
const HISS_LOW := 4500.0
const HISS_HIGH := 9500.0
## Per sota d'això és silenci o soroll de fons.
const FLOOR := 0.0012
## El nivell de referència s'adapta a cada veu i baixa a poc a poc.
const PEAK_MIN := 0.006
const PEAK_DECAY := 0.35

static var _player: AudioStreamPlayer
static var _peak := PEAK_MIN
static var _last_ms := 0


## Reproductor que se segueix a partir d'ara.
static func follow(player: AudioStreamPlayer) -> void:
	_player = player
	_peak = PEAK_MIN
	_analyzer()


## Cert si sona una veu que es pot seguir. Amb el bus silenciat no hi ha senyal.
static func is_playing() -> bool:
	return is_instance_valid(_player) and _player.playing \
		and not AudioServer.is_bus_mute(AudioServer.get_bus_index(BUS))


## Obertura actual, de 0 a 1.
static func level() -> float:
	var analyzer := _analyzer()
	if analyzer == null or not is_playing():
		return 0.0
	var vowel := analyzer.get_magnitude_for_frequency_range(VOWEL_LOW, VOWEL_HIGH).length()
	var hiss := analyzer.get_magnitude_for_frequency_range(HISS_LOW, HISS_HIGH).length()
	var now := Time.get_ticks_msec()
	var elapsed := clampf((now - _last_ms) / 1000.0, 0.0, 0.1)
	_last_ms = now
	_peak = maxf(maxf(_peak * exp(-PEAK_DECAY * elapsed), vowel), PEAK_MIN)
	return openness(vowel, hiss, _peak)


static func openness(vowel: float, hiss: float, peak: float) -> float:
	if vowel < FLOOR:
		return 0.0
	var open := pow(clampf(vowel / maxf(peak, PEAK_MIN), 0.0, 1.0), 0.7)
	return open * (1.0 - 0.7 * smoothstep(0.6, 2.0, hiss / vowel))


static func _analyzer() -> AudioEffectSpectrumAnalyzerInstance:
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0:
		return null
	for i in range(AudioServer.get_bus_effect_count(bus)):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectSpectrumAnalyzer:
			return AudioServer.get_bus_effect_instance(bus, i) as AudioEffectSpectrumAnalyzerInstance
	var effect := AudioEffectSpectrumAnalyzer.new()
	effect.buffer_length = 0.1
	effect.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
	AudioServer.add_bus_effect(bus, effect)
	return AudioServer.get_bus_effect_instance(bus, AudioServer.get_bus_effect_count(bus) - 1) \
		as AudioEffectSpectrumAnalyzerInstance
