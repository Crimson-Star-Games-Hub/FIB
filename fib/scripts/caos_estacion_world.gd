extends "res://scripts/district_world.gd"
## Món exterior de **La Estación** (Ciudad Caos), Fase 4. Orquestra:
##   - `caos_estacion_terrain.gd`: formigó fosc i terra bruta.
##   - `caos_estacion_edificio.gd`: edifici de l'estació amb ales de maó, pas
##     central `ESTACIÓN`, torre del rellotge i tanca nord amb trigger a l'Ensanche.
##   - `caos_estacion_canopy.gd`: andana, marquesina de ferro, coberta parcial,
##     fanals penjats i mobiliari.
##   - `caos_estacion_tracks.gd`: quatre vies, pas de vianants, vagons i senyals.
##   - `caos_estacion_barrios.gd`: Mercado Negro, Talleres amb banc de fabricació,
##     Corrales de la Horda, Almacén exterior i skyline.
##   - `caos_estacion_blocks.gd`: blocs populars, dipòsit, horta i skyline.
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
	_apply_night_lights()
	StaticBatcherScript.bake_deferred(self)
