class_name FlickerPattern
extends RefCounted
## Patró determinista de pampallugues (soroll suau + talls curts) compartit
## pels focus que parpelleguen (`FlickeringLight`, `FlickeringOmni` de la
## Fase D). Mateixa fórmula que ja feia servir la llanterna caiguda.

const CUT_THRESHOLD := 0.18
const CUT_MIN := 0.22
const CUT_MAX := 0.72


## Factor 0..1 per a un instant `time`, una llavor i una velocitat donats.
static func factor(time: float, seed_value: float, speed: float = 1.0,
		min_factor: float = 0.16, deep_cuts: bool = true) -> float:
	var t := time * speed + seed_value
	var smooth := sin(t * 9.3) * 0.28 + sin(t * 21.7 + 1.3) * 0.18 \
		+ sin(t * 37.1 + 0.4) * 0.10
	var f := clampf(0.72 + smooth, min_factor, 1.0)
	if deep_cuts:
		var step := floorf(t * 7.0)
		var noise := absf(sin(step * 12.9898 + seed_value * 4.1414) * 43758.5453)
		noise -= floorf(noise)
		if noise < CUT_THRESHOLD:
			f *= lerpf(CUT_MIN, CUT_MAX, noise / CUT_THRESHOLD)
	return f
