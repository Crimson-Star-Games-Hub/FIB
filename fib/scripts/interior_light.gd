class_name InteriorLight
extends RefCounted
## Dona forma a la llum dels interiors. Els llums de farciment dels mons tenen
## molt d'abast, cap ombra i gairebé no perden força amb la distància: sumats,
## deixen les sales planes. Aquí passen a caure com una làmpada de debò, amb una
## taca clara a prop i foscor entre làmpades, sense afegir-ne cap ni fer cap
## ombra més. `GameSettings` ho aplica en carregar cada escena.

## A partir d'aquest abast (m), un llum sense ombra es considera de farciment.
const FILL_MIN_RANGE := 13.0
const FILL_ATTENUATION := 1.7
## Compensa la caiguda nova: a uns 5 m la llum queda igual que abans.
const FILL_GAIN := 3.0
const DONE_META := &"fib_interior_light"


static func apply(root: Node) -> int:
	var changed := 0
	for node in root.find_children("*", "OmniLight3D", true, false):
		var light := node as OmniLight3D
		if light.has_meta(DONE_META) or not is_fill(light):
			continue
		light.set_meta(DONE_META, true)
		light.light_energy *= FILL_GAIN
		light.omni_attenuation = FILL_ATTENUATION
		changed += 1
	return changed


static func is_fill(light: OmniLight3D) -> bool:
	return not light.shadow_enabled and light.omni_range >= FILL_MIN_RANGE \
		and light.omni_attenuation < FILL_ATTENUATION
