extends "res://scripts/district_world.gd"
## Món exterior d'**El Ensanche** (Ciudad Caos), Fase 3. Orquestra:
##   - `caos_ensanche_terrain.gd`: avingudes i places de formigó amb solars.
##   - `caos_ensanche_gate.gd`: portal de ponent `ENSANCHE` (des del Casco) i
##     pas tallat cap a La Estación (Fase 4).
##   - `caos_ensanche_plaza.gd`: Plaza de la Reconstrucción, monument inacabat,
##     grua torre aturada, generador i tanques.
##   - `caos_ensanche_embajada_ext.gd`: Embaixada de la Confederació de l'Ebre
##     (Art Deco negre i daurat) amb porta funcional.
##   - `caos_ensanche_barrios.gd`: Casa de Canvi de los Barons, Delegació del
##     Tecnat i mobiliari urbà.
##   - `caos_ensanche_blocks.gd`: edificis (avinguda, blocs populars, La
##     Colonia, torre de formigó), tramvia i skyline.
##   - `EnsancheSpawner` (node germà): cambista, técnica, capatàs i dos guàrdies.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba des del
## Casco pel portal de ponent a (-37,5, 0,2, 0,0) mirant a l'est (yaw -PI/2).

const BUILDER_SCRIPT := preload("res://scripts/caos_ensanche_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_ensanche_terrain.gd")
const GATE_SCRIPT := preload("res://scripts/caos_ensanche_gate.gd")
const PLAZA_SCRIPT := preload("res://scripts/caos_ensanche_plaza.gd")
const EMBAJADA_SCRIPT := preload("res://scripts/caos_ensanche_embajada_ext.gd")
const BARRIOS_SCRIPT := preload("res://scripts/caos_ensanche_barrios.gd")
const BLOCKS_SCRIPT := preload("res://scripts/caos_ensanche_blocks.gd")
const QUEST_TRIGGER := preload("res://scripts/quest_trigger.gd")
const TRAVEL_LANDMARK := preload("res://scripts/travel_landmark.gd")
## Les delegacions que descobreixen una altra ciutat: el Tecnat, Granada; l'Embaixada, Zaragoza.
const CITY_LANDMARKS := {
	&"granada": ["FitaViatgeGranada", Vector3(30.0, 1.5, -20.0)],
	&"zaragoza": ["FitaViatgeZaragoza", Vector3(0.0, 1.5, -21.0)],
}
const DistrictShadowsScript := preload("res://scripts/district_shadows.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const BOUND_HALF_X := 44.0
const BOUND_Z0 := -44.0
const BOUND_Z1 := 44.0
const BOUND_HEIGHT := 10.0


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	TERRAIN_SCRIPT.new().build(self)
	GATE_SCRIPT.new(_b).build(self)
	PLAZA_SCRIPT.new(_b).build(self)
	EMBAJADA_SCRIPT.new(_b).build(self)
	BARRIOS_SCRIPT.new(_b).build(self)
	BLOCKS_SCRIPT.new(_b).build(self)
	_build_bounds(BOUND_HALF_X, BOUND_Z0, BOUND_Z1, BOUND_HEIGHT)
	_build_embassy_trigger()
	_build_city_landmarks()
	_apply_night_lights()
	StaticBatcherScript.bake_deferred(self)
	DistrictShadowsScript.build_deferred(self, ["HeroDressing"])


func _build_city_landmarks() -> void:
	for city: StringName in CITY_LANDMARKS:
		var landmark = TRAVEL_LANDMARK.new()
		landmark.name = CITY_LANDMARKS[city][0]
		landmark.location_id = city
		landmark.radius = 5.0
		landmark.position = CITY_LANDMARKS[city][1]
		add_child(landmark)


func _build_embassy_trigger() -> void:
	var trigger = QUEST_TRIGGER.new()
	trigger.name = "AreaEmbaixada"
	trigger.area_id = &"embaixada_cde_ciudad_caos"
	trigger.radius = 5.0
	trigger.position = Vector3(0.0, 1.5, -19.0)
	add_child(trigger)
