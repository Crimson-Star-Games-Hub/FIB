extends OmniLight3D
## Llum de bombeta / focus ambiental amb pampallugues deterministes (Fase D).
##
## Mateix patró que `FlickeringLight` (llanterna caiguda), però per a llums
## omnidireccionals de sostre o brasers: un material emissiu opcional (la
## bombeta o el vidre) segueix la mateixa intensitat perquè el briix vagi
## d'acord amb el feix. Els llums de sostre solen fer talls secs (`deep_cuts`);
## els brasers i les espelmes fan una ondulació suau (`deep_cuts = false`).

@export var base_energy := 1.2
@export var flicker_speed := 1.0
@export var min_factor := 0.35
@export var deep_cuts := true
@export var seed_offset := 0.0
@export var lamp_material: StandardMaterial3D
@export var lamp_base_emission := 2.4

const HDR_EMISSIVES := preload("res://scripts/hdr_emissives.gd")

var _time := 0.0
var _seed := 0.0


func _ready() -> void:
	if base_energy <= 0.0:
		base_energy = light_energy
	_seed = fmod(absf(global_position.x * 1.37 + global_position.z * 2.11
		+ global_position.y * 0.73) + seed_offset, 53.0)
	light_energy = base_energy
	_apply_lens(1.0)


func _process(delta: float) -> void:
	_time += delta
	var f := FlickerPattern.factor(_time, _seed, flicker_speed, min_factor, deep_cuts)
	light_energy = base_energy * f
	_apply_lens(f)


func _apply_lens(f: float) -> void:
	if lamp_material != null:
		lamp_material.emission_energy_multiplier = clampf(
			lamp_base_emission * f * HDR_EMISSIVES.scale, 0.02, HDR_EMISSIVES.MAX_HDR_ENERGY)
