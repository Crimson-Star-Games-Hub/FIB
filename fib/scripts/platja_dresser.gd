extends RefCounted
## Decoració de la **Platja del Naufragi**: restes de la càrrega, campament
## dels saquejadors, bots i boies, troncs d'arrossegament i vegetació
## costanera. Els models de Blender del kit (`PB_*`) es carreguen amb
## `MansionAssets.spawn_platja`; els arbres i matolls reutilitzen el bosc
## d'El Raso (`PlatjaForest`), la foguera reutilitza la del Camp dels Vàndalos
## (`CampAssets` + `camp_fire.gd`) i els rocs de la sorra són `rock_07` escanejat.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const CAMP_ASSETS := preload("res://scripts/camp_assets.gd")
const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
const PLATJA_FOREST := preload("res://scripts/platja_forest.gd")
const ROCK_MODEL := preload("res://scripts/rock_model.gd")

const PLATE_POS := Vector3(-8.5, 0.0, 2.5)
const PLATE_YAW := 34.4
const PLATE_TEXT := "CSCL EUROPA"
const LIFEGUARD_POS := Vector3(-14.0, 0.0, 4.0)
const LIFEGUARD_YAW := 32.0
const CAMPFIRE_POS := Vector3(4.8, 0.02, 4.0)
const CAMPFIRE_YAW := 12.0
const CAMPFIRE_SCALE := 0.92
const PLATE_TILT_LIFT := 0.02

# --- Rocs escanejats de la sorra (tints fixos per compartir material) --------
const SAND_ROCK_TINT := Color(0.95, 0.90, 0.82)
const SAND_ROCK_DARK_TINT := Color(0.72, 0.69, 0.65)
const SAND_ROCKS := [
	[Vector3(35.0, -0.2, -4.5), 5.0, 20.0, SAND_ROCK_TINT],
	[Vector3(36.2, -0.2, 0.0), 5.5, 140.0, SAND_ROCK_DARK_TINT],
	[Vector3(38.2, -0.2, 4.6), 5.5, 265.0, SAND_ROCK_TINT],
	[Vector3(-39.0, -0.2, -7.0), 5.5, 70.0, SAND_ROCK_DARK_TINT],
	[Vector3(-35.0, -0.2, 0.0), 5.0, 200.0, SAND_ROCK_TINT],
]

## Radi de la petjada de cada model: reposa a la cota més baixa que trepitja.
const FOOTPRINT := {
	"container_orange": 2.2, "container_blue": 2.2, "container_green": 2.2, "hull_plate": 0.0,
	"lifeboat": 1.6, "drift_log_a": 1.5, "drift_log_b": 1.0, "scav_tent": 1.8, "pallet": 0.6,
	"kelp": 0.0, "dune_grass": 0.1, "buoy": 0.5,
}

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 20261115


func dress(parent: Node3D) -> void:
	_dress_wreck_debris(parent)
	_dress_camp(parent)
	_dress_beach(parent)
	_dress_forest(parent)


func _hero(parent: Node, alias: String, pos: Vector3, yaw_deg := 0.0,
		scale_f := 1.0, collide := false, node_name := "") -> Node3D:
	pos.y += PlatjaTerrain.rest(pos.x, pos.z, float(FOOTPRINT.get(alias, 0.4)) * scale_f)
	return MANSION_ASSETS.spawn_platja(parent, alias, pos, yaw_deg, scale_f,
		collide, node_name)


# ============================================================================
#  Restes del vaixell
# ============================================================================

func _dress_wreck_debris(parent: Node3D) -> void:
	# Contenidors que van caure per la borda quan el buc va encallar.
	_hero(parent, "container_orange", Vector3(10.0, 0.0, 9.0), 20.0, 1.0, true,
		"ContenidorTaronjaPlatja")
	_hero(parent, "container_blue", Vector3(23.0, 0.0, 11.0), -16.0, 1.0, true,
		"ContenidorBlauPlatja")
	_hero(parent, "container_green", Vector3(28.0, 0.0, 2.0), 63.0, 1.0, true,
		"ContenidorVerdPlatja")
	# Planxa de casc amb el nom del vaixell, mig colgada a la sorra.
	var plate := _hero(parent, "hull_plate", PLATE_POS, PLATE_YAW, 1.0, false,
		"PlanxaCSCLEuropa")
	if plate != null:
		plate.rotation.z = 0.07
		plate.position.y += PLATE_TILT_LIFT
		_b.stencil(PLATE_TEXT, Vector3(0.0, 0.25, 0.05), 0.0, 44, plate,
			Color(0.76, 0.74, 0.66), 0.011, Vector3(-PI * 0.5, 0.0, 0.0))
	# Caixes, barrils, palets i corda que la marea ha anat movent.
	for spec in [
		[Vector3(2.4, 0.0, 7.6), 25.0], [Vector3(3.9, 0.0, 8.8), -14.0],
		[Vector3(-2.0, 0.0, 2.6), 64.0],
	]:
		_hero(parent, "crate", spec[0], float(spec[1]), 1.0, true)
	_hero(parent, "crate_open", Vector3(0.8, 0.0, 5.4), 36.0, 1.0, true,
		"CaixaObertaPlatja")
	for spec in [
		[Vector3(5.6, 0.0, 9.6), 20.0, "barrel_blue"],
		[Vector3(-4.4, 0.0, 6.4), 70.0, "barrel_rust"],
		[Vector3(3.0, 0.0, 10.9), -15.0, "barrel_rust"],
	]:
		_hero(parent, String(spec[2]), spec[0], float(spec[1]), 1.0, true)
	_hero(parent, "pallet", Vector3(5.0, 0.0, 12.6), 24.0, 1.0, true, "PaletPlatja")
	_hero(parent, "crate", Vector3(5.0, 0.17, 12.6), 24.0, 0.9, true, "CaixaSobrePalet")
	_hero(parent, "rope_coil", Vector3(1.8, 0.0, 11.2), 15.0, 1.0, false)


# ============================================================================
#  Campament dels saquejadors
# ============================================================================

func _dress_camp(parent: Node3D) -> void:
	_hero(parent, "scav_tent", Vector3(9.2, 0.0, 5.4), -18.0, 1.0, false, "ToldillaSaquejadors")
	# Foguera animada reutilitzada del Camp dels Vàndalos: braser de pedres
	# `fire_pit`, llum amb pampalluga, brases/fum i flama amb shader propi.
	CAMP_ASSETS.spawn(parent, "fire_pit", CAMPFIRE_POS, CAMPFIRE_YAW,
		CAMPFIRE_SCALE, false, "FogueraSaquejadors")
	CAMP_FIRE.add_light(parent, CAMPFIRE_POS + Vector3(0.0, 1.45, 0.0),
		Color(1.0, 0.56, 0.26), 4.8, 18.0, true, false, 1.7,
		"LlumFogueraSaquejadors")
	CAMP_FIRE.add_particles(parent, CAMPFIRE_POS + Vector3(0.0, 0.2, 0.0),
		1.05, true, 26)
	CAMP_FIRE.add_flame(parent, CAMPFIRE_POS + Vector3(0.0, 0.21, 0.0),
		1.18, 3.1, "FlamaFogueraSaquejadors")
	_hero(parent, "crate", Vector3(12.4, 0.0, 2.8), 15.0, 1.0, true)
	_hero(parent, "crate_open", Vector3(6.9, 0.0, 2.1), -28.0, 1.0, true)
	_hero(parent, "barrel_blue", Vector3(3.15, 0.0, 5.75), 10.0, 1.0, true)
	_hero(parent, "barrel_rust", Vector3(6.9, 0.0, 7.4), 55.0, 1.0, true)
	_hero(parent, "pallet", Vector3(14.4, 0.0, 6.2), 20.0, 1.0, true)
	_hero(parent, "rope_coil", Vector3(2.0, 0.0, 2.0), 5.0, 1.0, false)


# ============================================================================
#  Natura de la cala: troncs, algues, bot salvavides i boia
# ============================================================================

func _dress_beach(parent: Node3D) -> void:
	# Troncs d'arrossegament (dos models de Blender).
	var logs := [
		[Vector3(-30.0, 0.0, -6.0), 40.0, "drift_log_a", 1.0],
		[Vector3(-22.0, 0.0, -9.0), 110.0, "drift_log_b", 1.0],
		[Vector3(-6.0, 0.0, -2.0), -20.0, "drift_log_a", 0.9],
		[Vector3(-12.0, 0.0, 8.0), 15.0, "drift_log_b", 1.0],
		[Vector3(4.6, 0.0, -3.5), 75.0, "drift_log_a", 1.1],
		[Vector3(27.0, 0.0, -5.0), 60.0, "drift_log_b", 1.0],
		[Vector3(26.0, 0.0, 7.0), 130.0, "drift_log_a", 0.95],
		[Vector3(33.0, 0.0, -7.0), 60.0, "drift_log_b", 1.0],
		[Vector3(-38.0, 0.0, 3.0), 95.0, "drift_log_a", 1.0],
		[Vector3(2.0, 0.0, -10.5), 10.0, "drift_log_b", 0.9],
	]
	for spec in logs:
		_hero(parent, String(spec[2]), spec[0], float(spec[1]), float(spec[3]), false)
	# Algues a la línia de la marea.
	for i in range(10):
		var x := -42.0 + float(i) * 8.6 + _rng.randf_range(-1.8, 1.8)
		var z := _rng.randf_range(-17.2, -11.8)
		_hero(parent, "kelp", Vector3(x, 0.0, z), _rng.randf_range(0.0, 360.0),
			_rng.randf_range(0.8, 1.2), false)
	# Rocs escanejats a la sorra, a prop de les vores de la cala.
	for spec in SAND_ROCKS:
		var pos: Vector3 = spec[0]
		pos.y += PlatjaTerrain.rest(pos.x, pos.z, 1.2)
		ROCK_MODEL.spawn(parent, "rock_07", pos, float(spec[1]),
			deg_to_rad(float(spec[2])), Vector3.ZERO, true, spec[3] as Color)
	# Bot salvavides mig enterrat i boia encallada.
	_hero(parent, "lifeboat", LIFEGUARD_POS, LIFEGUARD_YAW, 1.0, true, "BotSalvavides")
	parent.add_child(preload("res://scripts/platja_shell.gd").sailor_chest())
	var buoy := _hero(parent, "buoy", Vector3(-33.5, 0.0, -8.5), 45.0, 0.85, false, "BoiaNaufragada")
	if buoy != null:
		buoy.rotation = Vector3(1.15, deg_to_rad(45.0), 0.16)


# ============================================================================
#  Bosc de la cala (arbres d'El Raso) i herba de duna de Blender
# ============================================================================

func _dress_forest(parent: Node3D) -> void:
	# Pins, alzines, xiprers i matolls realistes del bosc perimetral d'El Raso.
	PLATJA_FOREST.new().build(parent)
	# Mates d'herba de duna del kit de la platja, a la vora de la sorra.
	var grass := [
		Vector3(-30.0, 0.0, 9.4), Vector3(-24.0, 0.0, 9.8), Vector3(-18.0, 0.0, 9.2),
		Vector3(-8.0, 0.0, 9.8), Vector3(4.0, 0.0, 9.4), Vector3(16.0, 0.0, 9.6),
		Vector3(26.0, 0.0, 9.3), Vector3(33.0, 0.0, 8.8), Vector3(-34.0, 0.0, -8.0),
		Vector3(32.0, 0.0, -9.0), Vector3(-28.0, 0.0, -10.5), Vector3(36.0, 0.0, -2.0),
	]
	for i in range(grass.size()):
		_hero(parent, "dune_grass", grass[i], float((i * 47) % 360),
			0.85 + 0.05 * float(i % 5), false)
