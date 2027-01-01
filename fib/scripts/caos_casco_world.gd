extends "res://scripts/district_world.gd"
## Món exterior d'**El Casco Viejo** (Ciudad Caos). Orquestra els mòduls:
##   - `caos_casco_terrain.gd`: esplanada de pedra enllosada i terra PBR.
##   - `caos_casco_gate.gd`: portal sud `CASCO VIEJO`, sortida a El Arrabal i
##     carreró tallat cap a l'Ensanche.
##   - `caos_casco_cathedral.gd`: catedral de Santa María en ruïnes, font de la
##     plaça del Cardenal i Palacio Episcopal.
##   - `caos_casco_barrios.gd`: Hospital de la Caridad, recinte d'El Coso,
##     Barrio de las Adoberías amb la casa de la curtidora, murs i
##     mobiliari urbà.
##   - `caos_casco_blocks.gd`: cases, torre de la catedral, Pasaje del Cardenal,
##     riu amb el Puente de los Peligros (`caos_river.gd`) i skyline.
##   - `CascoSpawner` (node germà): Rocío, el germà Damián
##     (Purgatorio) i Doña Carmen.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba per
## la riba sud a (0, 0.2, 86.0) i creua el pont mirant al nord (yaw 0).

const BUILDER_SCRIPT := preload("res://scripts/caos_casco_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_casco_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_casco_gate.gd")
const CATHEDRAL_SCRIPT := preload("res://scripts/caos_casco_cathedral.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_casco_barrios.gd")
const BLOCKS_SCRIPT := preload("res://scripts/caos_casco_blocks.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -42.0
const BOUND_Z1 := 92.4
const BOUND_HEIGHT := 7.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_bounds(BOUND_HALF_X + NET, BOUND_Z0 - NET, BOUND_Z1 + NET, BOUND_HEIGHT)
	_munta_districte("caos_casco", [TERRAIN_SCRIPT.new(), GATE_SCRIPT.new(_b), CATHEDRAL_SCRIPT.new(_b), BARRIOS_SCRIPT.new(_b), BLOCKS_SCRIPT.new(_b)])
