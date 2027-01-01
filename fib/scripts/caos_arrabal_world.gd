extends "res://scripts/district_world.gd"
## Món exterior d'**El Arrabal** (Ciudad Caos): el primer districte de la
## ciutat. Aquest script només orquestra els mòduls:
##   - `caos_arrabal_terrain.gd`: esplanada plana amb asfalt i terra PBR.
##   - `caos_arrabal_gate.gd`: pòrtic d'entrada, tanca sud, sortida a El Raso i
##     fita del mapa provincial.
##   - `caos_arrabal_market.gd`: Mercado de la Chapa (marquesina, parades i
##     foguera).
##   - `caos_arrabal_buildings.gd`: Cobertizo amb banc de fabricació, Posada,
##     Barracas del Barranco, cases del perímetre, pas tallat al Casco Viejo i
##     skyline de fons.
##   - `caos_arrabal_blocks.gd`: blocs brutalistes, palmeres i skyline.
##   - `ArrabalSpawner` (node germà): Mateo, la Encarna, la Tomasa i veïns.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba pel sud
## a (0, 0.2, 40.5) mirant al nord (yaw 0).

const BUILDER_SCRIPT := preload("res://scripts/caos_arrabal_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_arrabal_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_arrabal_gate.gd")
const MARKET_SCRIPT := preload("res://scripts/caos_arrabal_market.gd")
const BUILDINGS_SCRIPT := preload("res://scripts/caos_arrabal_buildings.gd")
const BLOCKS_SCRIPT := preload("res://scripts/caos_arrabal_blocks.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -38.0
const BOUND_Z1 := 46.0
const BOUND_HEIGHT := 6.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_bounds(BOUND_HALF_X + NET, BOUND_Z0 - NET, BOUND_Z1 + NET, BOUND_HEIGHT)
	_munta_districte("caos_arrabal", [TERRAIN_SCRIPT.new(), GATE_SCRIPT.new(_b), MARKET_SCRIPT.new(_b), BUILDINGS_SCRIPT.new(_b), BLOCKS_SCRIPT.new(_b)])
