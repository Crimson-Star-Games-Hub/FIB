extends Node3D
## Món del **Camp dels Vàndalos**: una clariana amagada al bosc d'El Raso on
## queden quatre vàndalos (el vigilant de la torre, el líder, el brètol del clos
## i el químic del tugurio).
##
## Aquest script només orquestra els mòduls:
##   - `camp_terrain.gd` — relleu, clariana i camí de terra (3 superfícies PBR).
##   - `camp_forest.gd` — bosc dens amb LODs, matolls i arbres morts.
##   - `camp_perimeter.gd` — palissada, doble filferro, porta, torre i torxes.
##   - `camp_interior.gd` — foguera, tendes, laboratori, clos, líder i gàbia.
##   - `camp_dresser.gd` — càscares de drogues, fang, roderes i decals.
##   - `camp_spawner.gd` (node germà `VandalSpawner`) — els quatre NPCs.
##
## Coordenades: X cap a l'est, Z cap al sud, Y amunt. El jugador arriba pel sud
## (z ≈ 51), camina cap al nord entre els arbres i troba la porta a z ≈ 12.

const BUILDER_SCRIPT := preload("res://scripts/camp_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const FOREST_SCRIPT := preload("res://scripts/camp_forest.gd")
const PERIMETER_SCRIPT := preload("res://scripts/camp_perimeter.gd")
const INTERIOR_SCRIPT := preload("res://scripts/camp_interior.gd")
const DRESSER_SCRIPT := preload("res://scripts/camp_dresser.gd")
const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")
const GATE_SCRIPT := preload("res://scripts/camp_gate.gd")
const TRAVEL_LANDMARK_SCRIPT := preload("res://scripts/travel_landmark.gd")

# --- Sortida automàtica cap a El Raso (sud del camí) ------------------------
const EXIT_TRIGGER_POS := Vector3(-2.8, 2.0, 54.85)
const EXIT_TRIGGER_SIZE := Vector3(7.0, 4.2, 2.0)
const EXIT_TITLE := "EL RASO"
const EXIT_ARRIVAL := &"raso_from_camp_vandals"

# --- Murs invisibles de límit, darrere del bosc ----------------
const BOUND_HEIGHT := 24.0
const BOUND_THICK := 1.0

var _b
var _terrain
var _perimeter
var _interior
var _dresser


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_terrain = TERRAIN_SCRIPT.new()
	_perimeter = PERIMETER_SCRIPT.new(_b)
	_interior = INTERIOR_SCRIPT.new(_b)
	_dresser = DRESSER_SCRIPT.new()
	_terrain.build(self)
	FOREST_SCRIPT.new(self).build(self)
	_perimeter.build(self)
	_interior.build(_b, self)
	_dresser.build(_b, self)
	_build_exit()
	_build_camp_gate()
	_build_travel_landmark()
	_build_bounds()
	StaticBatcherScript.bake_deferred(self)


func _process(_delta: float) -> void:
	_b.process_flicker()


# ============================================================================
#  Sortida i límits
# ============================================================================

func _build_exit() -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElRaso"
	trigger.scene_path = SceneTransitionsScript.scene_path("raso")
	trigger.transition_title = EXIT_TITLE
	trigger.arrival_id = EXIT_ARRIVAL
	trigger.size = EXIT_TRIGGER_SIZE
	var gy: float = TERRAIN_SCRIPT.height(EXIT_TRIGGER_POS.x, EXIT_TRIGGER_POS.z)
	trigger.position = Vector3(EXIT_TRIGGER_POS.x, gy + EXIT_TRIGGER_SIZE.y * 0.5, EXIT_TRIGGER_POS.z)
	add_child(trigger)
	# Dues estaques de fusta marquen el final del camí (darrere del trigger).
	for sx: float in [-3.7, 3.5]:
		var px: float = EXIT_TRIGGER_POS.x + sx
		var py: float = TERRAIN_SCRIPT.height(px, 55.2)
		_b.camp("skull_pike", Vector3(px, py, 55.2), 180.0, 0.95, false, "EstacaSortida")


## Porta de fusta de doble fulla: el vigilant de la torre l'obre amb
## `camp_permis_pas` (o durant l'assalt al camp). Sense permís queda tancada
## i, en apropar-s'hi el jugador, el vigilant hi parla automàticament.
func _build_camp_gate() -> void:
	var gate = GATE_SCRIPT.new()
	gate.name = "PortaCamp"
	var gy: float = TERRAIN_SCRIPT.height(0.0, PERIMETER_SCRIPT.GATE_Z)
	gate.position = Vector3(0.0, gy, PERIMETER_SCRIPT.GATE_Z)
	add_child(gate)


## Fita física del mapa provincial: en arribar a la porta del campament es
## descobreix el Campament Vándalo i s'obre la ruta des d'El Raso.
func _build_travel_landmark() -> void:
	var landmark = TRAVEL_LANDMARK_SCRIPT.new()
	landmark.name = "FitaViatgeCamp"
	landmark.location_id = &"camp_vandals"
	landmark.radius = 5.5
	var gate_z := float(PERIMETER_SCRIPT.GATE_Z)
	var gy: float = TERRAIN_SCRIPT.height(0.0, gate_z + 1.5)
	landmark.position = Vector3(0.0, gy + 1.5, gate_z + 1.5)
	add_child(landmark)


func _build_bounds() -> void:
	var bounds := Node3D.new()
	bounds.name = "Limits"
	add_child(bounds)
	# Quatre murs invisibles a les cotes del terreny, ocults pel bosc i la boira.
	var cx := (TERRAIN_SCRIPT.HALF_X + -TERRAIN_SCRIPT.HALF_X) * 0.5
	var cz := (TERRAIN_SCRIPT.Z0 + TERRAIN_SCRIPT.Z1) * 0.5
	var depth := TERRAIN_SCRIPT.Z1 - TERRAIN_SCRIPT.Z0
	var width := TERRAIN_SCRIPT.HALF_X * 2.0
	for x in [-TERRAIN_SCRIPT.HALF_X, TERRAIN_SCRIPT.HALF_X]:
		_b.add_box_collision(bounds, Vector3(BOUND_THICK, BOUND_HEIGHT, depth),
			Vector3(x, BOUND_HEIGHT * 0.5, cz), 0.0, "LimitX")
	for z in [TERRAIN_SCRIPT.Z0, TERRAIN_SCRIPT.Z1]:
		_b.add_box_collision(bounds, Vector3(width, BOUND_HEIGHT, BOUND_THICK),
			Vector3(cx, BOUND_HEIGHT * 0.5, z), 0.0, "LimitZ")
