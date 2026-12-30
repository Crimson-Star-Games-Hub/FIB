extends Node3D
## **Platja del Naufragi**: la cala on va encallar el CSCL Europa, el vaixell
## mercant de la Companyia Trans-Iberiana on viatjava el protagonista.
##
## L'escena inclou el **camí d'aproximació** des d'El Raso (un corriol entre
## penya-segats que baixa fins a la sorra) i la cala amb el buc encallat, el far,
## la casa de la Confraria, l'embarcador de fusta i el
## campament dels saquejadors. Els assets són models GLB fets a Blender i es
## munten amb `MansionAssets.spawn_platja` des de `platja_shell.gd`,
## `naufragi_builder.gd` i `platja_dresser.gd`; el relleu és de `platja_terrain.gd`.

const PlatjaBuilderScript := preload("res://scripts/platja_builder.gd")
const NaufragiBuilderScript := preload("res://scripts/naufragi_builder.gd")
const PlatjaDresserScript := preload("res://scripts/platja_dresser.gd")
const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const PlatjaCliffsScript := preload("res://scripts/platja_cliffs.gd")
const PlatjaShellScript := preload("res://scripts/platja_shell.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

# --- Camí d'aproximació -----------------------------------------------------
const PATH_HALF_WIDTH := PlatjaTerrain.PATH_HALF_WIDTH
const PATH_POINTS := PlatjaTerrain.PATH_POINTS
const EXIT_TRIGGER_POSITION := Vector3(0.0, 5.4, 77.2)
const EXIT_TRIGGER_SIZE := Vector3(9.0, 5.0, 2.0)

# --- Vaixell i cala ---------------------------------------------------------
const WRECK_ORIGIN := PlatjaTerrain.WRECK_ORIGIN
const WRECK_YAW := PlatjaTerrain.WRECK_YAW
const WRECK_ROLL := 0.09
const LIGHTHOUSE_POS := Vector3(-38.0, 0.10, -28.0)
const SEA_SURFACE_Y := -0.32
const BACK_WALL_Z := 83.0
const SEA_SIZE := Vector2(600.0, 320.0)
const SEA_CENTER_Z := -170.0
const SEA_SUBDIV := Vector2i(128, 72)

var _b
var _shell
var _sea_mat: ShaderMaterial


func _ready() -> void:
	_b = PlatjaBuilderScript.new(self)
	_shell = PlatjaShellScript.new(_b)
	_sea_mat = _b.mat("sea") as ShaderMaterial
	_build_ground()
	_build_sea()
	_build_path()
	_build_exit()
	_build_cliffs()
	_build_wreck()
	_build_lighthouse()
	_build_infrastructure()
	_build_dresser()
	_build_lights()
	StaticBatcherScript.bake_deferred(self)


func _process(_delta: float) -> void:
	_b.process_flicker()


# ============================================================================
#  Terra i aigua
# ============================================================================

func _build_ground() -> void:
	PlatjaTerrain.new().build(self)


func _build_sea() -> void:
	var sea := Node3D.new()
	sea.name = "Mar"
	add_child(sea)
	# Superfície d'aigua amb shader d'onades, fresnel i escuma.
	var plane := PlaneMesh.new()
	plane.size = SEA_SIZE
	plane.subdivide_width = SEA_SUBDIV.x
	plane.subdivide_depth = SEA_SUBDIV.y
	var mi := MeshInstance3D.new()
	mi.name = "SuperficieMar"
	mi.mesh = plane
	mi.material_override = _sea_mat
	mi.add_to_group(&"horizon_haze")
	mi.position = Vector3(0.0, SEA_SURFACE_Y, SEA_CENTER_Z)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.add_child(mi)


# ============================================================================
#  Camí d'aproximació entre penyasegats
# ============================================================================

## El camí forma part del mateix terreny: aquí només hi van les baranes.
func _build_path() -> void:
	_shell.build_path_rails(self, PATH_POINTS, PATH_HALF_WIDTH)


# ============================================================================
#  Penya-segats, promontori del far i tancament del món
# ============================================================================

func _build_cliffs() -> void:
	PlatjaCliffsScript.new(_b).build(self, PATH_POINTS, PATH_HALF_WIDTH,
		LIGHTHOUSE_POS, BACK_WALL_Z)


# ============================================================================
#  El buc encallat
# ============================================================================

func _build_wreck() -> void:
	var wreck := Node3D.new()
	wreck.name = "Naufragi"
	add_child(wreck)
	var builder = NaufragiBuilderScript.new(_b)
	builder.build(wreck, WRECK_ORIGIN, WRECK_YAW, WRECK_ROLL)


# ============================================================================
#  Far i obra civil Brutalista (delegats a PlatjaShell)
# ============================================================================

func _build_lighthouse() -> void:
	_shell.build_lighthouse(self, LIGHTHOUSE_POS)


func _build_infrastructure() -> void:
	_shell.build_infrastructure(self)


# ============================================================================
#  Sortida automàtica cap a El Raso
# ============================================================================

func _build_exit() -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElRaso"
	trigger.scene_path = SceneTransitionsScript.scene_path("raso")
	trigger.transition_title = "EL RASO"
	trigger.arrival_id = &"raso_from_platja_naufragi"
	trigger.size = EXIT_TRIGGER_SIZE
	trigger.position = EXIT_TRIGGER_POSITION
	add_child(trigger)
	# El fons del congost el tanca `PlatjaCliffs` amb rocs escanejats.


# ============================================================================
#  Decoració i llums
# ============================================================================

func _build_dresser() -> void:
	var dresser = PlatjaDresserScript.new(_b)
	dresser.dress(self)


func _build_lights() -> void:
	# Llum freda que arriba del mar i omple la cala.
	_b.add_light(Vector3(0.0, 12.0, -34.0), Color(0.42, 0.56, 0.72), 0.8, 48.0,
		self, false)
	# Llums de rebot del congost: la posta de sol no hi arriba i el camí
	# quedaria massa fosc.
	for spec in [
		[Vector3(0.0, 4.8, 70.0), 0.9],
		[Vector3(8.0, 4.2, 48.0), 0.9],
		[Vector3(4.0, 3.0, 28.0), 0.8],
	]:
		_b.add_light(spec[0], Color(1.0, 0.72, 0.48), float(spec[1]), 14.0,
			self, false)
	# Càlida del camí, perquè no quedi cec de nit.
	_b.add_light(Vector3(2.0, 5.6, 70.0), Color(1.0, 0.70, 0.40), 1.0, 14.0,
		self, true)
