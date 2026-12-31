extends Node
## Cicle global de dia i nit (autoload `DayNight`).
##
## Temps del joc: **1 minut real = 1 hora del joc**, de manera que un dia
## sencer dura **24 minuts reals**. El rellotge és persistent entre escenes
## (autoload) i es reinicia en crear un personatge nou.
##
## A més del rellotge, aquest node adapta la il·luminació de l'escena actual:
## el sol perd força i es torna blavós, l'ambient i la boira s'enfosqueixen i
## el cel de nit es tenyeix de blau fosc. Cada escena guarda el seu aspecte de
## dia com a referència, així que els interiors mantenen la seva llum pròpia
## però també noten la nit.
##
## Els NPC hi consulten `is_night()` (o el senyal `phase_changed`) per anar a
## dormir i tornar a aparèixer de matí.

## Una hora del joc ha durat un minut real.
const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

const REAL_SECONDS_PER_HOUR := 60.0
const HOURS_PER_DAY := 24.0
const SECONDS_PER_DAY := HOURS_PER_DAY * REAL_SECONDS_PER_HOUR

## Hora inicial de cada partida nova (matí).
const START_HOUR := 8.0
## Franja nocturna: dels 20:00 fins a les 6:00.
const NIGHT_START := 20.0
const NIGHT_END := 6.0
## Hores de crepuscle suau entre el dia i la nit (i viceversa).
const TWILIGHT_HOURS := 1.5

# Aspecte de la nit. El sol es queda com una lluna tènue i blavosa.
const NIGHT_SUN_COLOR := Color(0.45, 0.55, 0.85)
const NIGHT_SUN_ENERGY := 0.08
const NIGHT_AMBIENT_COLOR := Color(0.16, 0.20, 0.34)
const NIGHT_AMBIENT_FACTOR := 0.22
const NIGHT_FOG_COLOR := Color(0.06, 0.08, 0.14)
const NIGHT_FOG_DENSITY_FACTOR := 1.6
const NIGHT_SKY_TOP := Color(0.005, 0.008, 0.03)
const NIGHT_SKY_HORIZON := Color(0.03, 0.04, 0.08)
const NIGHT_GROUND_BOTTOM := Color(0.003, 0.003, 0.008)
const NIGHT_GROUND_HORIZON := Color(0.02, 0.02, 0.04)

## Cels HDRI (PanoramaSkyMaterial): de nit s'intercanvia el panorama pel de nit
## (`SkyLibrary.night_panorama()`) i s'abaixa una mica l'energia del cel.
const NIGHT_PANO_ENERGY_FACTOR := 0.85
const NIGHT_PANO_BG_FACTOR := 0.75

## Tempesta (`SkyWeather` amb pluja): el sol i l'ambient s'apaguen una mica i
## la boira s'espesseix. El cel i els núvols els controla el shader del clima.
const STORM_SUN_FACTOR := 0.52
const STORM_SUN_COLOR := Color(0.62, 0.68, 0.78)
const STORM_AMBIENT_FACTOR := 0.68
const STORM_AMBIENT_COLOR := Color(0.34, 0.38, 0.44)
const STORM_FOG_COLOR := Color(0.28, 0.31, 0.36)
const STORM_FOG_DENSITY_FACTOR := 1.55

## Cada quantes hores del joc es mou el sol (0,05 graus: no es veu el salt).
const SUN_STEP_HOURS := 0.0035
## Malles (pantalles de boira, mar) que han de seguir el color de la calitja.
const HORIZON_HAZE_GROUP := &"horizon_haze"

## Escena que no és joc (el menú no ha d'avançar el rellotge).
const MENU_SCENE := LocationRegistryScript.MAIN_MENU_SCENE

signal hour_changed(hour: int, day: int)
signal phase_changed(is_night: bool)
## El jugador ha esperat o dormit: les hores han passat de cop i cadascú ha de
## ser ja on li toca, en lloc de començar a caminar-hi ara.
signal time_skipped(hours: float)

## Hora actual del joc dins del dia [0, 24).
var time_of_day := START_HOUR
## Dia de partida (comença a l'1).
var day := 1
## Foscor de tempesta (0 = temps clar, 1 = tempesta plena). La fixa `SkyWeather`
## a l'escena que en tingui (ara la Platja del Naufragi); els interiors queden a 0.
var weather_darkness := 0.0

var _was_night := false
var _scene: Node = null
var _sun: DirectionalLight3D = null
var _env: Environment = null
var _sky_mat: ProceduralSkyMaterial = null
var _pano_mat: PanoramaSkyMaterial = null
var _base_pano_energy := 1.0
var _base_pano_texture: Texture2D = null
var _night_pano: Texture2D = null
var _night_pano_checked := false
var _base_sun_energy := 1.0
var _base_sun_color := Color.WHITE
var _base_ambient_energy := 1.0
var _base_ambient_color := Color.WHITE
var _base_fog_color := Color.WHITE
var _base_fog_density := 0.0
var _base_background_energy := 1.0
var _base_sky_top := Color.WHITE
var _base_sky_horizon := Color.WHITE
var _base_ground_bottom := Color.WHITE
var _base_ground_horizon := Color.WHITE
## Últim factor de nit aplicat, per no reescriure propietats cada fotograma.
var _applied_night := -1.0
var _applied_weather := -1.0
## Cert quan l'escena porta el cel personalitzat de `SkyWeather`.
var _custom_sky := false
## Cert a les escenes a l'aire lliure (`SkyWeather.open_air`).
var _open_air := false
var _applied_hour := -1.0
## Valors originals de cada escena (ruta → aspecte diürn). Els recursos
## d'`Environment` es comparteixen entre instàncies, així que no podem prendre
## la nit d'una visita anterior com a referència de dia.
var _scene_bases: Dictionary = {}


func _ready() -> void:
	# El temps del món s'atura amb el menú de pausa, com la resta del joc.
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_was_night = is_night()
	set_process(true)


func _process(delta: float) -> void:
	_refresh_scene()
	if _is_gameplay_scene():
		advance_seconds(delta)
	_apply_lighting()


## Avança el rellotge els segons reals indicats (també s'usa als tests).
func advance_seconds(seconds: float) -> void:
	if seconds <= 0.0:
		return
	var previous_hour := int(floor(time_of_day))
	time_of_day += seconds / REAL_SECONDS_PER_HOUR
	while time_of_day >= HOURS_PER_DAY:
		time_of_day -= HOURS_PER_DAY
		day += 1
	var current_hour := int(floor(time_of_day))
	if current_hour != previous_hour:
		hour_changed.emit(current_hour, day)
	var night := is_night()
	if night != _was_night:
		_was_night = night
		phase_changed.emit(night)


## Avança el rellotge un nombre d'hores del joc (també s'usa al menú de trampes).
func advance_hours(hours: float) -> void:
	if hours <= 0.0:
		return
	advance_seconds(hours * REAL_SECONDS_PER_HOUR)


## Espera `hours` hores del joc de cop (dormir, esperar que es faci fosc).
func skip_hours(hours: float) -> void:
	if hours <= 0.0:
		return
	advance_hours(hours)
	_applied_night = -1.0
	_apply_lighting()
	time_skipped.emit(hours)


## Hores que falten fins a la pròxima vegada que siguin les `hour`.
func hours_until(hour: float) -> float:
	return fposmod(hour - time_of_day, HOURS_PER_DAY)


## Fixa l'hora del dia (útil per provar el cicle o per a esdeveniments).
func set_time(hour: float) -> void:
	var previous_night := _was_night
	time_of_day = fposmod(hour, HOURS_PER_DAY)
	_was_night = is_night()
	_applied_night = -1.0
	_applied_weather = -1.0
	hour_changed.emit(int(floor(time_of_day)), day)
	if _was_night != previous_night:
		phase_changed.emit(_was_night)
	_apply_lighting()


## Torna el rellotge al matí de l'inici de partida.
func reset() -> void:
	var previous_night := _was_night
	time_of_day = START_HOUR
	day = 1
	_was_night = is_night()
	_applied_night = -1.0
	_applied_weather = -1.0
	hour_changed.emit(int(floor(time_of_day)), day)
	if _was_night != previous_night:
		phase_changed.emit(_was_night)
	if is_inside_tree():
		_refresh_scene()
		_apply_lighting()


## Hora total transcorreguda des de l'inici de la partida. Serveix per comptar
## terminis de missió sense dependre de l'hora del dia: dia 1 a les 08:00 = 8.
func total_hours() -> float:
	return float(day - 1) * HOURS_PER_DAY + time_of_day


## Cert de nit (20:00–6:00). És el senyal que fan servir els NPC per dormir.
func is_night() -> bool:
	return time_of_day >= NIGHT_START or time_of_day < NIGHT_END


## Factor suau de nit: 0 = ple dia, 1 = nit tancada. Inclou el crepuscle.
func night_factor() -> float:
	return night_factor_at(time_of_day)


## Fixa la foscor extra de tempesta (0..1). Ho fa `SkyWeather`; no és estat
## persistent de la partida sinó una propietat de l'escena actual.
func set_weather_darkness(value: float) -> void:
	var clamped := clampf(value, 0.0, 1.0)
	if absf(clamped - weather_darkness) < 0.0001:
		return
	weather_darkness = clamped
	_applied_weather = -1.0


## Factor de nit per a una hora concreta (funció pura, fàcil de provar).
static func night_factor_at(hour: float) -> float:
	var h := fposmod(hour, 24.0)
	if h >= NIGHT_START or h < NIGHT_END:
		return 1.0
	if h < NIGHT_END + TWILIGHT_HOURS:
		return 1.0 - smoothstep(NIGHT_END, NIGHT_END + TWILIGHT_HOURS, h)
	if h > NIGHT_START - TWILIGHT_HOURS:
		return smoothstep(NIGHT_START - TWILIGHT_HOURS, NIGHT_START, h)
	return 0.0


## Text del rellotge per al HUD: "DIA 1 · 08:00".
func clock_text() -> String:
	var hour := int(floor(time_of_day))
	var minute := int(floor((time_of_day - float(hour)) * 60.0))
	return "DIA %d · %02d:%02d" % [day, hour, minute]


func _is_gameplay_scene() -> bool:
	var tree := get_tree()
	if tree == null or tree.current_scene == null:
		return false
	var path := tree.current_scene.scene_file_path
	return not path.is_empty() and path != MENU_SCENE


# ============================================================================
#  Il·luminació de l'escena actual
# ============================================================================

## L'arrel de l'escena és la mateixa, però hi penja un altre lloc (`districte_transit.gd`).
func scene_swapped() -> void:
	_scene = null
	_refresh_scene()


## Detecta si hem canviat d'escena per tornar a llegir-ne la il·luminació base.
func _refresh_scene() -> void:
	var tree := get_tree()
	var current: Node = tree.current_scene if tree != null else null
	if current == _scene:
		return
	_scene = current
	_sun = null
	_env = null
	_sky_mat = null
	_pano_mat = null
	_custom_sky = false
	_open_air = false
	_applied_hour = -1.0
	_base_pano_texture = null
	_applied_night = -1.0
	_applied_weather = -1.0
	if current == null:
		return
	var weather_node := _weather_of(current)
	if weather_node == null:
		weather_darkness = 0.0
	else:
		_open_air = bool(weather_node.get("open_air"))
	_sun = _find_sun(current)
	var world_env := _find_world_environment(current)
	if world_env != null:
		_env = world_env.environment
	if _env != null and _env.sky != null and _env.sky.sky_material is ProceduralSkyMaterial:
		_sky_mat = _env.sky.sky_material as ProceduralSkyMaterial
	elif _env != null and _env.sky != null and _env.sky.sky_material is ShaderMaterial:
		# `SkyWeather` ja ha instal·lat el cel amb estrelles, lluna i núvols.
		_custom_sky = true
	elif _env != null and _env.sky != null and _env.sky.sky_material is PanoramaSkyMaterial:
		# El recurs `.tres` del cel és compartit entre escenes: en fem una còpia
		# per escena per poder-hi intercanviar el panorama de dia/nit sense
		# contaminar les altres.
		var sky_copy: Sky = _env.sky.duplicate()
		if sky_copy != null and sky_copy.sky_material is PanoramaSkyMaterial:
			var pano_copy: PanoramaSkyMaterial = (sky_copy.sky_material as PanoramaSkyMaterial).duplicate()
			sky_copy.sky_material = pano_copy
			_env.sky = sky_copy
			_pano_mat = pano_copy
			_base_pano_energy = pano_copy.energy_multiplier
			_base_pano_texture = pano_copy.panorama
	var path := current.scene_file_path
	var saved: Dictionary = _scene_bases.get(path, {})
	if saved.is_empty():
		if _env != null:
			_base_ambient_energy = _env.ambient_light_energy
			_base_ambient_color = _env.ambient_light_color
			_base_fog_color = _env.fog_light_color
			_base_fog_density = _env.fog_density
			_base_background_energy = _env.background_energy_multiplier
		if _sky_mat != null:
			_base_sky_top = _sky_mat.sky_top_color
			_base_sky_horizon = _sky_mat.sky_horizon_color
			_base_ground_bottom = _sky_mat.ground_bottom_color
			_base_ground_horizon = _sky_mat.ground_horizon_color
		if _sun != null:
			_base_sun_energy = _sun.light_energy
			_base_sun_color = _sun.light_color
		_scene_bases[path] = {
			"ambient_energy": _base_ambient_energy,
			"ambient_color": _base_ambient_color,
			"fog_color": _base_fog_color,
			"fog_density": _base_fog_density,
			"background_energy": _base_background_energy,
			"sky_top": _base_sky_top,
			"sky_horizon": _base_sky_horizon,
			"ground_bottom": _base_ground_bottom,
			"ground_horizon": _base_ground_horizon,
			"sun_energy": _base_sun_energy,
			"sun_color": _base_sun_color,
		}
	else:
		_base_ambient_energy = saved.get("ambient_energy", _base_ambient_energy)
		_base_ambient_color = saved.get("ambient_color", _base_ambient_color)
		_base_fog_color = saved.get("fog_color", _base_fog_color)
		_base_fog_density = saved.get("fog_density", _base_fog_density)
		_base_background_energy = saved.get("background_energy", _base_background_energy)
		_base_sky_top = saved.get("sky_top", _base_sky_top)
		_base_sky_horizon = saved.get("sky_horizon", _base_sky_horizon)
		_base_ground_bottom = saved.get("ground_bottom", _base_ground_bottom)
		_base_ground_horizon = saved.get("ground_horizon", _base_ground_horizon)
		_base_sun_energy = saved.get("sun_energy", _base_sun_energy)
		_base_sun_color = saved.get("sun_color", _base_sun_color)


func _weather_of(current: Node) -> Node:
	if current == null or not is_inside_tree():
		return null
	for node in get_tree().get_nodes_in_group("sky_weather"):
		if node == current or current.is_ancestor_of(node):
			return node
	return null


func _find_sun(node: Node) -> DirectionalLight3D:
	if node is SubViewport:
		return null  # aparadors de la interfície: tenen món propi
	if node is DirectionalLight3D:
		return node as DirectionalLight3D
	for child in node.get_children():
		var found := _find_sun(child)
		if found != null:
			return found
	return null


func _find_world_environment(node: Node) -> WorldEnvironment:
	if node is SubViewport:
		return null  # aparadors de la interfície: tenen món propi
	if node is WorldEnvironment:
		return node as WorldEnvironment
	for child in node.get_children():
		var found := _find_world_environment(child)
		if found != null:
			return found
	return null


## Exteriors: tot surt de l'hora (`OutdoorLight`) i l'escena només hi posa el
## matís del seu sol.
func _apply_open_air(night: float, weather: float) -> void:
	var hour := time_of_day
	if _sun != null:
		_sun.light_energy = OutdoorLight.light_energy(hour) \
			* lerpf(1.0, OutdoorLight.STORM_SUN, weather)
		_sun.light_color = OutdoorLight.light_color(hour, _base_sun_color) \
			.lerp(STORM_SUN_COLOR, weather * 0.5)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_sky_contribution = lerpf(OutdoorLight.AMBIENT_SKY_SHARE,
		OutdoorLight.AMBIENT_SKY_SHARE_NIGHT, night)
	_env.ambient_light_color = OutdoorLight.FILL_DAY.lerp(OutdoorLight.FILL_NIGHT, night)
	_env.ambient_light_energy = OutdoorLight.AMBIENT_ENERGY \
		* lerpf(1.0, lerpf(STORM_AMBIENT_FACTOR, 1.0, night), weather)
	var haze := OutdoorLight.haze_color(hour, night) \
		.lerp(STORM_FOG_COLOR * lerpf(1.0, 0.2, night), weather * 0.7)
	_env.fog_light_color = haze
	_env.fog_density = OutdoorLight.HAZE_DENSITY * lerpf(1.0, NIGHT_FOG_DENSITY_FACTOR, night) \
		* lerpf(1.0, STORM_FOG_DENSITY_FACTOR, weather)
	_env.fog_aerial_perspective = OutdoorLight.HAZE_AERIAL
	_env.fog_sun_scatter = OutdoorLight.HAZE_SUN_SCATTER
	_env.fog_sky_affect = OutdoorLight.HAZE_SKY_AFFECT
	_env.fog_height = OutdoorLight.HAZE_HEIGHT
	_env.fog_height_density = OutdoorLight.HAZE_HEIGHT_DENSITY
	_env.volumetric_fog_density = OutdoorLight.VOLUMETRIC_DENSITY
	_env.volumetric_fog_albedo = haze
	for node in get_tree().get_nodes_in_group(HORIZON_HAZE_GROUP):
		var material := (node as GeometryInstance3D).material_override
		if material is BaseMaterial3D:
			(material as BaseMaterial3D).albedo_color = haze
		elif material is ShaderMaterial:
			(material as ShaderMaterial).set_shader_parameter("sky_color", haze)


## Aplica el factor de nit actual a les llums i l'ambient de l'escena.
func _apply_lighting() -> void:
	var night := night_factor()
	var weather := weather_darkness
	if _custom_sky and absf(time_of_day - _applied_hour) >= SUN_STEP_HOURS:
		_applied_hour = time_of_day
		_applied_night = -1.0
		if _sun != null:
			_sun.basis = OutdoorLight.light_basis(time_of_day)
	if absf(night - _applied_night) < 0.002 \
			and absf(weather - _applied_weather) < 0.002:
		return
	_applied_night = night
	_applied_weather = weather
	if _open_air and _env != null:
		_apply_open_air(night, weather)
		return
	if _sun != null:
		_sun.light_energy = lerpf(_base_sun_energy, NIGHT_SUN_ENERGY, night) \
			* lerpf(1.0, STORM_SUN_FACTOR, weather)
		_sun.light_color = _base_sun_color.lerp(NIGHT_SUN_COLOR, night) \
			.lerp(STORM_SUN_COLOR, weather * 0.5)
	if _env != null:
		_env.ambient_light_energy = lerpf(
			_base_ambient_energy, _base_ambient_energy * NIGHT_AMBIENT_FACTOR, night) \
			* lerpf(1.0, STORM_AMBIENT_FACTOR, weather)
		_env.ambient_light_color = _base_ambient_color.lerp(NIGHT_AMBIENT_COLOR, night) \
			.lerp(STORM_AMBIENT_COLOR, weather * 0.5)
		_env.fog_light_color = _base_fog_color.lerp(NIGHT_FOG_COLOR, night) \
			.lerp(STORM_FOG_COLOR, weather * 0.5)
		_env.fog_density = _base_fog_density * lerpf(1.0, NIGHT_FOG_DENSITY_FACTOR, night) \
			* lerpf(1.0, STORM_FOG_DENSITY_FACTOR, weather)
		if _pano_mat != null or _custom_sky:
			_env.background_energy_multiplier = _base_background_energy \
				* lerpf(1.0, NIGHT_PANO_BG_FACTOR, night)
		else:
			_env.background_energy_multiplier = _base_background_energy * lerpf(1.0, 0.25, night)
	if _pano_mat != null:
		_pano_mat.energy_multiplier = _base_pano_energy * lerpf(1.0, NIGHT_PANO_ENERGY_FACTOR, night)
		if not _night_pano_checked:
			_night_pano_checked = true
			_night_pano = SkyLibrary.night_panorama()
		if _night_pano != null and _base_pano_texture != null \
				and not SkyLibrary.is_night_panorama(_base_pano_texture):
			var want: Texture2D = _night_pano if night >= 0.5 else _base_pano_texture
			if _pano_mat.panorama != want:
				_pano_mat.panorama = want
	if _sky_mat != null:
		_sky_mat.sky_top_color = _base_sky_top.lerp(NIGHT_SKY_TOP, night)
		_sky_mat.sky_horizon_color = _base_sky_horizon.lerp(NIGHT_SKY_HORIZON, night)
		_sky_mat.ground_bottom_color = _base_ground_bottom.lerp(NIGHT_GROUND_BOTTOM, night)
		_sky_mat.ground_horizon_color = _base_ground_horizon.lerp(NIGHT_GROUND_HORIZON, night)
