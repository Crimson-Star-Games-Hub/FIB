extends SceneTree
## Genera els sons propis de Ciudad Caos (`assets/Sounds/Ambiance/caos/`).
##
## Fa la mateixa feina que `make_hub_sounds.py` per a El Raso, però amb el mateix
## Godot perquè no calgui cap altre programa. Tot és síntesi: PCM mono de 16 bits
## a 22.050 Hz. Els bucles es creuen de la cua a l'inici perquè no facin clic.
##   caos_city_day / caos_city_night  llit de la ciutat, de dia i de nit
##   caos_generator                   grup electrogen petit
##   caos_fountain                    font que raja
##   caos_crowd                       gent parlant lluny
##   caos_pigeons                     coloms
##   caos_bell                        una batallada (no és bucle)
##
## Ús: godot --headless --path fib --script res://tools/make_caos_sounds.gd
## i després `--import`.

const OUT := "res://assets/Sounds/Ambiance/caos/"
const RATE := 22050
const CROSSFADE := 0.8
## Nivell mitjà (RMS) comú: el volum de cada punt el decideix la fitxa del lloc.
const LOOP_RMS := 0.11
const PEAK := 0.9

var _rng := RandomNumberGenerator.new()


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	_save("caos_city_day", _loop(_city(16.0, 0.55, 0.5, 9101)))
	_save("caos_city_night", _loop(_city(16.0, 0.12, 0.22, 9102)))
	_save("caos_generator", _loop(_generator(4.8)))
	_save("caos_fountain", _loop(_fountain(7.8)))
	_save("caos_crowd", _loop(_crowd(9.8, 13, 9105)))
	_save("caos_pigeons", _loop(_pigeons(10.8)))
	_save("caos_bell", _peak(_bell(7.0), 0.7))
	quit()


# --- Sortida ------------------------------------------------------------------

## Creua la cua amb l'inici i iguala el nivell.
func _loop(samples: PackedFloat32Array) -> PackedFloat32Array:
	var fade := int(CROSSFADE * RATE)
	var frames := samples.size() - fade
	var out := samples.slice(0, frames)
	for i in fade:
		var t := float(i) / float(fade)
		# Creuament de potència constant: el soroll no perd volum a la costura.
		out[i] = samples[frames + i] * cos(t * PI * 0.5) + samples[i] * sin(t * PI * 0.5)
	var mean := 0.0
	for v in out:
		mean += v
	mean /= float(frames)
	var sum := 0.0
	var top := 0.0
	for i in frames:
		out[i] -= mean
		sum += out[i] * out[i]
		top = maxf(top, absf(out[i]))
	var gain := minf(LOOP_RMS / sqrt(sum / float(frames)), PEAK / top)
	for i in frames:
		out[i] *= gain
	return out


func _peak(samples: PackedFloat32Array, level: float) -> PackedFloat32Array:
	var top := 0.0001
	for v in samples:
		top = maxf(top, absf(v))
	for i in samples.size():
		samples[i] *= level / top
	return samples


func _save(file_name: String, samples: PackedFloat32Array) -> void:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	var error := wav.save_to_wav(OUT + file_name + ".wav")
	print("GEN %s %.2f s (%s)" % [file_name, float(samples.size()) / RATE, error_string(error)])


func _empty(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(seconds * RATE))
	return out


# --- Peces de síntesi ---------------------------------------------------------

## Soroll filtrat entre dues freqüències, amb ràfegues lentes.
func _add_noise(out: PackedFloat32Array, low_hz: float, high_hz: float, level: float, gust: float) -> void:
	var a_high := 1.0 - exp(-TAU * high_hz / RATE)
	var a_low := 1.0 - exp(-TAU * low_hz / RATE)
	var h1 := 0.0
	var h2 := 0.0
	var l := 0.0
	var phase := _rng.randf() * TAU
	for i in out.size():
		h1 += a_high * (_rng.randf_range(-1.0, 1.0) - h1)
		h2 += a_high * (h1 - h2)
		l += a_low * (h2 - l)
		var t := float(i) / RATE
		var wave := 0.5 + 0.5 * sin(TAU * 0.11 * t + phase) * sin(TAU * 0.047 * t + phase * 2.0)
		out[i] += (h2 - l) * level * (1.0 - gust + gust * wave)


## Una veu: polsos de glotis per dues ressonàncies, amb síl·labes i pauses.
func _add_voice(out: PackedFloat32Array, pitch: float, level: float) -> void:
	var pos := int(_rng.randf() * 1.5 * RATE)
	while pos < out.size():
		for word in _rng.randi_range(3, 9):
			var frames := int(_rng.randf_range(0.10, 0.22) * RATE)
			var f0 := pitch * _rng.randf_range(0.88, 1.16)
			var f1 := _rng.randf_range(320.0, 760.0)
			var f2 := _rng.randf_range(950.0, 1900.0)
			var r := 0.972
			var c1 := 2.0 * r * cos(TAU * f1 / RATE)
			var c2 := 2.0 * r * cos(TAU * f2 / RATE)
			var a1 := 0.0
			var a2 := 0.0
			var b1 := 0.0
			var b2 := 0.0
			var phase := 0.0
			for k in frames:
				var idx := pos + k
				if idx >= out.size():
					break
				phase += f0 / RATE
				var pulse := 0.0
				if phase >= 1.0:
					phase -= 1.0
					pulse = 1.0
				pulse += _rng.randf_range(-0.04, 0.04)
				var y1 := pulse + c1 * a1 - r * r * a2
				a2 = a1
				a1 = y1
				var y2 := pulse + c2 * b1 - r * r * b2
				b2 = b1
				b1 = y2
				out[idx] += (y1 + 0.5 * y2) * sin(PI * float(k) / float(frames)) * level
			pos += frames + int(_rng.randf_range(0.0, 0.05) * RATE)
		pos += int(_rng.randf_range(0.5, 2.4) * RATE)


## Treu aguts: el so arriba de lluny o de darrere d'una paret.
func _muffle(out: PackedFloat32Array, hz: float) -> void:
	var a := 1.0 - exp(-TAU * hz / RATE)
	var y1 := 0.0
	var y2 := 0.0
	for i in out.size():
		y1 += a * (out[i] - y1)
		y2 += a * (y1 - y2)
		out[i] = y2


# --- Sons ---------------------------------------------------------------------

## Remor de ciutat: aire entre blocs, motors llunyans i un fil de veus.
func _city(seconds: float, voices: float, motors: float, seed_value: int) -> PackedFloat32Array:
	_rng.seed = seed_value
	var out := _empty(seconds)
	for v in 5:
		_add_voice(out, _rng.randf_range(95.0, 210.0), 0.02 * voices)
	_muffle(out, 700.0)
	_add_noise(out, 45.0, 260.0, 1.6, 0.55)
	_add_noise(out, 320.0, 1100.0, 0.16, 0.8)
	for m in 3:
		var hz := _rng.randf_range(38.0, 62.0)
		var phase := _rng.randf() * TAU
		var beat := _rng.randf_range(0.05, 0.13)
		for i in out.size():
			var t := float(i) / RATE
			var swell := 0.55 + 0.45 * sin(TAU * beat * t + phase)
			out[i] += (sin(TAU * hz * t) + 0.5 * sin(TAU * hz * 2.01 * t + phase)) * 0.022 * motors * swell
	return out


## Motor d'un cilindre: explosions a ritme gairebé constant dins d'una caixa.
func _generator(seconds: float) -> PackedFloat32Array:
	_rng.seed = 9103
	var out := _empty(seconds)
	var next := 0.0
	while next < seconds:
		var start := int(next * RATE)
		var force := _rng.randf_range(0.8, 1.0)
		for k in int(0.075 * RATE):
			if start + k >= out.size():
				break
			var t := float(k) / RATE
			out[start + k] += force * (exp(-t * 62.0) * sin(TAU * 92.0 * t)
				+ 0.5 * exp(-t * 110.0) * sin(TAU * 236.0 * t)
				+ 0.18 * exp(-t * 160.0) * _rng.randf_range(-1.0, 1.0))
		next += _rng.randf_range(0.0385, 0.0415)
	_add_noise(out, 300.0, 1500.0, 0.12, 0.0)
	_muffle(out, 2600.0)
	return out


## Raig d'aigua caient a la pica i gotes soltes.
func _fountain(seconds: float) -> PackedFloat32Array:
	_rng.seed = 9104
	var out := _empty(seconds)
	_add_noise(out, 900.0, 5200.0, 0.5, 0.18)
	_add_noise(out, 260.0, 900.0, 0.35, 0.25)
	for drop in int(seconds * 34.0):
		var start := int(_rng.randf() * out.size())
		var hz := _rng.randf_range(520.0, 1700.0)
		var level := _rng.randf_range(0.02, 0.10)
		var frames := int(_rng.randf_range(0.018, 0.05) * RATE)
		for k in frames:
			if start + k >= out.size():
				break
			var t := float(k) / RATE
			out[start + k] += level * sin(TAU * (hz + 5200.0 * t) * t) * sin(PI * float(k) / float(frames))
	return out


func _crowd(seconds: float, voices: int, seed_value: int) -> PackedFloat32Array:
	_rng.seed = seed_value
	var out := _empty(seconds)
	for v in voices:
		_add_voice(out, _rng.randf_range(92.0, 225.0), _rng.randf_range(0.010, 0.026))
	_add_noise(out, 120.0, 700.0, 0.10, 0.3)
	_muffle(out, 1500.0)
	return out


## Parrup: to greu que puja i baixa, amb tremolor de gola.
func _pigeons(seconds: float) -> PackedFloat32Array:
	_rng.seed = 9106
	var out := _empty(seconds)
	for bird in 4:
		var pos := _rng.randf_range(0.0, 2.2)
		var base := _rng.randf_range(270.0, 360.0)
		var level := _rng.randf_range(0.35, 1.0)
		while pos < seconds:
			for part: Array in [[0.0, 0.16, 0.7], [0.22, 0.62, 1.0], [0.92, 0.2, 0.55]]:
				var start := int((pos + float(part[0])) * RATE)
				var frames := int(float(part[1]) * RATE)
				var phase := 0.0
				for k in frames:
					if start + k >= out.size():
						break
					var x := float(k) / float(frames)
					phase += TAU * base * (0.92 + 0.22 * sin(PI * x)) / RATE
					var throat := 0.7 + 0.3 * sin(TAU * 24.0 * float(k) / RATE)
					out[start + k] += level * float(part[2]) * throat * sin(PI * x) \
						* (sin(phase) + 0.12 * sin(phase * 2.0)) * 0.3
			pos += _rng.randf_range(1.9, 4.6)
	_add_noise(out, 400.0, 1800.0, 0.02, 0.5)
	return out


## Campana de bronze: parcials de campana de veritat (retruny, fonamental,
## tercera menor, quinta i nominal), cadascun amb la seva durada.
func _bell(seconds: float) -> PackedFloat32Array:
	_rng.seed = 9107
	var out := _empty(seconds)
	var base := 262.0
	for p: Array in [[0.5, 0.75, 0.55], [1.0, 0.8, 0.8], [1.19, 0.7, 1.0], [1.5, 0.35, 1.3],
			[2.0, 0.9, 1.2], [2.51, 0.35, 2.2], [3.01, 0.3, 2.8], [4.17, 0.2, 4.5], [5.43, 0.12, 7.0]]:
		var hz := base * float(p[0])
		var phase := _rng.randf() * TAU
		for i in out.size():
			var t := float(i) / RATE
			# Cada parcial és doble, amb un batec lent, com en una campana gastada.
			out[i] += float(p[1]) * exp(-t * float(p[2])) \
				* (sin(TAU * hz * t + phase) + 0.6 * sin(TAU * (hz * 1.0025) * t))
	for k in int(0.03 * RATE):
		out[k] += _rng.randf_range(-1.0, 1.0) * exp(-float(k) / RATE * 160.0) * 1.2
	# Entrada i sortida netes.
	for k in 40:
		out[k] *= float(k) / 40.0
	var tail := int(0.6 * RATE)
	for k in tail:
		out[out.size() - tail + k] *= 1.0 - float(k) / float(tail)
	return out
