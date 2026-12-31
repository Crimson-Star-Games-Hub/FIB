extends "res://scripts/district_world.gd"
## Món exterior de **La Estación** (Ciudad Caos), Orquestra:
##   - `caos_estacion_terrain.gd`: formigó gastat i terra seca.
##   - `caos_estacion_edificio.gd`: façana ocre amb balustrada i frontó
##     de rellotge, i tanca nord amb trigger a l'Ensanche. El pas central és a
##     `caos_estacion_vestibul.gd`.
##   - `caos_estacion_canopy.gd`: andana, marquesina de ferro, coberta parcial,
##     fanals penjats i mobiliari.
##   - `caos_estacion_tracks.gd`: quatre vies, pas de vianants, semàfors i
##     boca del soterrament; els vagons, a `caos_estacion_wagons.gd`.
##   - `caos_estacion_barrios.gd`: Mercado Negro i Corrales de la Horda; Talleres i
##     Almacén són a `caos_estacion_naves.gd`.
##   - `caos_estacion_blocks.gd`: blocs populars, dipòsit (`caos_estacion_tank.gd`),
##     tàpia, carrers (`caos_estacion_street.gd`), horta i skyline.
##   - `EstacionSpawner` (node germà): Corralero, Matón, La Sombra, El Chapista,
##     Nadia i el Prisionero dels corrals.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba des de
## l'Ensanche a (0, 0,2, −38,2) mirant al sud (yaw PI).

const BUILDER_SCRIPT := preload("res://scripts/caos_estacion_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_estacion_terrain.gd")
const EDIFICIO_SCRIPT := preload("res://scripts/caos_estacion_edificio.gd")
const CANOPY_SCRIPT := preload("res://scripts/caos_estacion_canopy.gd")
const TRACKS_SCRIPT := preload("res://scripts/caos_estacion_tracks.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_estacion_barrios.gd")
const BLOCKS_SCRIPT := preload("res://scripts/caos_estacion_blocks.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")
const DistrictShadowsScript := preload("res://scripts/district_shadows.gd")

## A les vies de llevant es descobreix Puerto Hundido i als corrals de la Horda, M-Zero.
const CITY_LANDMARKS := {
	&"puerto_hundido": ["FitaViatgePuertoHundido", Vector3(38.0, 1.5, 6.0)],
	&"m_zero": ["FitaViatgeMZero", Vector3(-9.0, 1.5, 33.0)],
}

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -44.0
const BOUND_Z1 := 44.0
const BOUND_HEIGHT := 10.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	TERRAIN_SCRIPT.new().build(self)
	EDIFICIO_SCRIPT.new(_b).build(self)
	CANOPY_SCRIPT.new(_b).build(self)
	TRACKS_SCRIPT.new(_b).build(self)
	BARRIOS_SCRIPT.new(_b).build(self)
	BLOCKS_SCRIPT.new(_b).build(self)
	_build_bounds(BOUND_HALF_X, BOUND_Z0, BOUND_Z1, BOUND_HEIGHT)
	_build_city_landmarks(CITY_LANDMARKS)
	_apply_night_lights()
	StaticBatcherScript.bake_deferred(self)
	DistrictShadowsScript.build_deferred(self, ["HeroDressing"])
