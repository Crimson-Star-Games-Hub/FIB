extends "res://scripts/district_world.gd"
## Món exterior d'**El Ensanche** (Ciudad Caos), Fase 3. Orquestra:
##   - `caos_ensanche_terrain.gd`: avingudes i places de formigó amb solars.
##   - `caos_ensanche_gate.gd`: portal de ponent `ENSANCHE` (des del Casco) i
##     pas tallat cap a La Estación (Fase 4).
##   - `caos_ensanche_plaza.gd`: Plaza de la Reconstrucción, monument inacabat,
##     grua torre aturada, generador i tanques.
##   - `caos_ensanche_barrios.gd`: Casa de Canvi de los Barons, Delegació del
##     Tecnat i mobiliari urbà.
##   - `caos_ensanche_blocks.gd`: edificis (casino en ruïnes, avinguda, blocs populars, La
##     Colonia, torre de formigó), tramvia i skyline.
##   - `EnsancheSpawner` (node germà): cambista, técnica i capatàs.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba des del
## Casco pel portal de ponent a (-37,5, 0,2, 0,0) mirant a l'est (yaw -PI/2).

const BUILDER_SCRIPT := preload("res://scripts/caos_ensanche_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_ensanche_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_ensanche_gate.gd")
const PLAZA_SCRIPT := preload("res://scripts/caos_ensanche_plaza.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_ensanche_barrios.gd")
const BLOCKS_SCRIPT := preload("res://scripts/caos_ensanche_blocks.gd")
## La Delegació del Tecnat descobreix Granada.
const CITY_LANDMARKS := {
	&"granada": ["FitaViatgeGranada", Vector3(30.0, 1.5, -20.0)],
}

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -44.0
const BOUND_Z1 := 44.0
const BOUND_HEIGHT := 10.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_bounds(BOUND_HALF_X + NET, BOUND_Z0 - NET, BOUND_Z1 + NET, BOUND_HEIGHT)
	_build_city_landmarks(CITY_LANDMARKS)
	_munta_districte("caos_ensanche", [TERRAIN_SCRIPT.new(), GATE_SCRIPT.new(_b), PLAZA_SCRIPT.new(_b), BARRIOS_SCRIPT.new(_b), BLOCKS_SCRIPT.new(_b)])
