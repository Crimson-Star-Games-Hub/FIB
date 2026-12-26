extends SpotLight3D
## Focus (per exemple la llanterna caiguda que il·lumina una nota) amb
## pampallugues irregulars deterministes: ones suaus combinades amb talls
## curts de contacte. El material emissiu de la lent, si s'assigna, segueix
## la mateixa intensitat perquè el briix sigui coherent amb el feix.

@export var base_energy := 3.2
@export var flicker_speed := 1.0
@export var min_factor := 0.16
@export var lens_material: StandardMaterial3D
@export var lens_base_emission := 3.0

const HDR_EMISSIVES := preload("res://scripts/hdr_emissives.gd")

var _time := 0.0
var _seed := 0.0


func _ready() -> void:
	if base_energy <= 0.0:
		base_energy = light_energy
	_seed = fmod(absf(global_position.x * 1.37 + global_position.z * 2.11), 17.0)
	light_energy = base_energy
	_apply_lens(1.0)


func _process(delta: float) -> void:
	_time += delta * flicker_speed
	var t := _time + _seed
	var smooth := sin(t * 9.3) * 0.28 + sin(t * 21.7 + 1.3) * 0.18 \
		+ sin(t * 37.1 + 0.4) * 0.10
	var factor := clampf(0.72 + smooth, min_factor, 1.0)
	# Talls curts i irregulars, com una llanterna amb mal contacte.
	var step := floorf(t * 7.0)
	var noise := absf(sin(step * 12.9898 + _seed * 4.1414) * 43758.5453)
	noise -= floorf(noise)
	if noise < 0.18:
		factor *= lerpf(0.22, 0.72, noise / 0.18)
	light_energy = base_energy * factor
	_apply_lens(factor)


func _apply_lens(factor: float) -> void:
	if lens_material != null:
		lens_material.emission_energy_multiplier = clampf(
			lens_base_emission * factor * HDR_EMISSIVES.scale, 0.02, HDR_EMISSIVES.MAX_HDR_ENERGY)
