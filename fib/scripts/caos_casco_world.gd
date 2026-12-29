extends "res://scripts/district_world.gd"
## Món exterior d'**El Casco Viejo** (Ciudad Caos). Orquestra els mòduls:
##   - `caos_casco_terrain.gd`: esplanada de pedra enllosada i terra PBR.
##   - `caos_casco_gate.gd`: portal sud `CASCO VIEJO`, sortida a El Arrabal i
##     carreró tallat cap a l'Ensanche.
##   - `caos_casco_cathedral.gd`: catedral de Santa María en ruïnes, font de la
##     plaça del Cardenal i Palacio Episcopal.
##   - `caos_casco_barrios.gd`: Hospital de la Caridad, recinte d'El Coso,
##     Barrio de las Adoberías amb la casa segura de Terra Lliure, cases,
##     skyline i mobiliari urbà.
##   - `CascoSpawner` (node germà): Rocío (Terra Lliure), el germà Damián
##     (Purgatorio) i Doña Carmen.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba pel portal
## sud a (0, 0.2, 38.0) mirant al nord (yaw 0).

const BUILDER_SCRIPT := preload("res://scripts/caos_casco_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_casco_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_casco_gate.gd")
const CATHEDRAL_SCRIPT := preload("res://scripts/caos_casco_cathedral.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_casco_barrios.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -42.0
const BOUND_Z1 := 44.0
const BOUND_HEIGHT := 7.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	TERRAIN_SCRIPT.new().build(self)
	GATE_SCRIPT.new(_b).build(self)
	CATHEDRAL_SCRIPT.new(_b).build(self)
	BARRIOS_SCRIPT.new(_b).build(self)
	_build_bounds(BOUND_HALF_X, BOUND_Z0, BOUND_Z1, BOUND_HEIGHT)
	_apply_night_lights()
	StaticBatcherScript.bake_deferred(self)
