class_name SkyWeather
extends Node3D
## Cel dinàmic i clima lleuger (Fase 2 · efectes visuals extra).
##
## Substitueix el `PanoramaSkyMaterial` de l'escena per un `ShaderMaterial`
## (`shaders/sky_weather.gdshader`) que conserva l'HDRI de dia/capvespre i el
## de nit, i hi afegeix **estrelles i lluna** de nit, **núvols lents** de dia i
## llamps. Amb `rain_enabled` munta a més la **pluja** de la Platja del
## Naufragi: partícules que segueixen el jugador, llums de llamp amb tro i un
## llit de so de pluja procedural al bus `Ambience`.
##
## És reutilitzable: les escenes exteriors amb cel HDRI hi afegeixen un node
## amb aquest script. `DayNight` continua manant sobre el sol, l'ambient i la
## boira; aquest mòdul li comunica la foscor de tempesta amb
## `set_weather_darkness()` perquè no lluitin pel mateix `Environment`.

## Shaders amb el paràmetre `weather_wetness`.
const WET_SHADERS: Array[String] = ["res://shaders/hero_pbr.gdshader",
	"res://shaders/hero_pbr_simple.gdshader", "res://shaders/road_asphalt.gdshader",
	"res://shaders/ground_blend.gdshader", "res://shaders/paving.gdshader",
	"res://shaders/car_paint.gdshader"]
const SKY_SHADER := preload("res://shaders/sky_weather.gdshader")
const DayNightScript := preload("res://scripts/day_night.gd")

## Si és cert, a més del cel munta pluja, llamps i so de tempesta.
@export var rain_enabled := false
## Cobertura de núvols en temps clar (0..1). La tempesta la puja sola.
@export var cloud_cover := 0.52
## Escena a l'aire lliure: el sol, l'ambient i la boira surten de
## `OutdoorLight` segons l'hora, en lloc dels valors fixos de l'`Environment`.
@export var open_air := false
## Clima compartit (El Raso, Platja del Naufragi i Ciudad Caos): munta totes
## les capes reutilitzables (pluja, llamps, vent, boira que entra, bassals i
## materials mullats) i les governa amb `auto_weather` o `set_weather()`.
@export var climate_enabled := false
## Si és cert, el clima segueix un calendari diari determinista: tempesta al
## vespre (19:00–22:00) i boira que entra a l'alba. `rain_enabled` hi té
## prioritat i força tempesta contínua (Platja del Naufragi).
@export var auto_weather := false
## Zona per triar els llocs dels bassals (`raso`, `platja`, `ciudad_caos`).
@export var weather_zone := ""
## Capes opcionals del clima compartit.
@export var puddles_enabled := true
@export var fog_bank_enabled := true
@export var wet_materials_enabled := true
## Posicions explícites dels bassals (si és buit, es trien per `weather_zone`).
@export var puddle_positions: Array = []

const STORM_STRENGTH := 0.85
const SCHEDULED_STORM_START := 19.0
const SCHEDULED_STORM_END := 22.0
const WIND_BASE_STRENGTH := 0.26
const WIND_MAX_STRENGTH := 1.0
const FOG_DAWN_PEAK := 6.5
const FOG_DUSK_PEAK := 21.5
const FOG_BANK_SPEED := 0.018
const FOG_BANK_DENSITY := 0.045
const PUDDLE_WET_THRESHOLD := 0.12
const WET_MATERIALS_GAIN := 1.0
const PUDDLE_ZONE_SITES := {
	"raso": [
		Vector3(-9.0, 0.17, 1.0), Vector3(8.5, 0.17, 4.0),
		Vector3(-16.0, 0.17, -17.0), Vector3(15.0, 0.17, -18.0),
		Vector3(2.0, 0.14, 46.0), Vector3(42.0, 0.16, 34.0),
	],
	"platja": [
		Vector3(-8.0, 0.04, 9.0), Vector3(7.0, 0.04, 7.0),
		Vector3(17.0, 0.04, 6.0), Vector3(-3.0, 0.08, 15.0),
		Vector3(12.0, 0.04, 2.0), Vector3(-14.0, 0.05, 4.0),
	],
	"ciudad_caos": [
		Vector3(-10.0, 0.05, 16.0), Vector3(2.0, 0.05, 28.0),
		Vector3(-18.0, 0.05, 6.0), Vector3(24.0, 0.05, 4.0),
		Vector3(16.0, 0.05, -12.0), Vector3(0.0, 0.05, 38.0),
	],
	"casco": [
		Vector3(-8.0, 0.05, 12.0), Vector3(0.0, 0.05, 30.0),
		Vector3(14.0, 0.05, 5.0), Vector3(-18.0, 0.05, -18.0),
		Vector3(21.0, 0.05, -10.0), Vector3(-28.0, 0.05, 22.0),
	],
	"ensanche": [
		Vector3(-24.0, 0.05, 1.5), Vector3(-6.0, 0.05, 6.0),
		Vector3(7.0, 0.05, 11.0), Vector3(20.0, 0.05, -11.0),
		Vector3(0.0, 0.05, 27.0), Vector3(-12.0, 0.05, -18.0),
	],
	"estacion": [
		Vector3(-6.0, 0.05, 3.0), Vector3(8.0, 0.05, 5.0),
		Vector3(-2.0, 0.05, 19.0), Vector3(12.0, 0.05, 31.0),
		Vector3(24.0, 0.05, 30.0), Vector3(-20.0, 0.05, 31.0),
	],
	"": [
		Vector3(-6.0, 0.04, -4.0), Vector3(5.0, 0.04, 2.0),
		Vector3(10.0, 0.04, -8.0), Vector3(-12.0, 0.04, 6.0),
	],
}
const CLOUD_DRIFT := Vector2(0.0045, 0.0012)
const RAIN_HEIGHT := 9.0
const RAIN_BOX_EXTENTS := Vector3(13.0, 0.35, 13.0)
const RAIN_LIFETIME := 0.62
const RAIN_AMOUNT_BY_PRESET := [700, 1100, 1600, 2000]
const RAIN_STREAK_SIZE := Vector2(0.017, 0.5)
const RAIN_BUS := &"Ambience"
const RAIN_VOLUME_DB := -19.0
const THUNDER_VOLUME_DB := -6.0
const LIGHTNING_FIRST_DELAY := 4.0
const LIGHTNING_MIN_INTERVAL := 8.0
const LIGHTNING_MAX_INTERVAL := 19.0
const LIGHTNING_FLASH_DURATION := 0.6
const LIGHTNING_LIGHT_ENERGY := 3.6
const LIGHTNING_LIGHT_COLOR := Color(0.72, 0.82, 1.0)
const THUNDER_DELAY_MIN := 0.5
const THUNDER_DELAY_MAX := 2.3
const THUNDER_DURATION := 3.8
const AUDIO_SAMPLE_RATE := 22050
const RAIN_AUDIO_DURATION := 4.0
const DEFAULT_RAIN_ORIGIN := Vector3(0.0, 0.0, 12.0)

static var _rain_stream_cache: AudioStreamWAV
static var _thunder_stream_cache: AudioStreamWAV

var _env: Environment
var _sky_mat: ShaderMaterial
var _base_sky_energy := 1.0
var _sun: DirectionalLight3D
var _base_sun_color := Color(0.95, 0.9, 0.85)
var _night_pano: Texture2D
var _cloud_offset := Vector2.ZERO
var _night_factor := 0.0
var _storm := 0.0
var _time := 0.0
var _rng := RandomNumberGenerator.new()
var _rain: GPUParticles3D
var _rain_player: AudioStreamPlayer
var _thunder_player: AudioStreamPlayer
var _lightning_light: DirectionalLight3D
var _lightning_timer := LIGHTNING_FIRST_DELAY
var _flash_elapsed := -1.0
var _flash := 0.0
var _thunder_delay := -1.0
var _lightning_count := 0

# --- Clima compartit: vent, boira, bassals i materials mullats ----------------
var _wind_strength := WIND_BASE_STRENGTH
var _wind_phase := 0.0
var _wind_direction := Vector3(0.86, 0.0, 0.51).normalized()
var _fog_level := 0.0
var _fog_bank: FogVolume
var _fog_material: FogMaterial
var _puddles_root: Node3D
var _puddle_mat: StandardMaterial3D
var _puddle_nodes: Array[MeshInstance3D] = []
var _wetness := 0.0
var _wet_materials: Array[ShaderMaterial] = []
var _wet_collect_timer := 0.0
var _manual_weather := &""
var _manual_intensity := -1.0


func _ready() -> void:
	add_to_group("sky_weather")
	_rng.seed = 20261222
	_storm = STORM_STRENGTH if rain_enabled else 0.0
	_setup_sky()
	if rain_enabled or climate_enabled:
		_setup_rain()
		_setup_lightning()
		_setup_audio()
	if climate_enabled or rain_enabled:
		_setup_puddles()
		_setup_fog_bank()
		_collect_wet_materials()
	_apply_frame(0.0)
	set_process(true)


## Programa diari de tempesta (funció pura): del vespre a la nit. Serveix per
## al calendari `auto_weather` d'El Raso i de Ciudad Caos.
static func scheduled_storm(total_hours: float) -> float:
	var h := fposmod(total_hours, 24.0)
	if h < SCHEDULED_STORM_START or h >= SCHEDULED_STORM_END:
		return 0.0
	var ramp_in := smoothstep(SCHEDULED_STORM_START, SCHEDULED_STORM_START + 0.8, h)
	var ramp_out := 1.0 - smoothstep(SCHEDULED_STORM_END - 0.8, SCHEDULED_STORM_END, h)
	return STORM_STRENGTH * ramp_in * ramp_out


## Boira que entra a l'alba i al capvespre (funció pura) i es reforça amb la
## tempesta. El valor és 0..1.
static func scheduled_fog(hour: float, storm: float) -> float:
	var h := fposmod(hour, 24.0)
	var dawn := exp(-pow((h - FOG_DAWN_PEAK) / 1.35, 2.0)) * 0.85
	var dusk := exp(-pow((h - FOG_DUSK_PEAK) / 1.25, 2.0)) * 0.75
	return clampf(maxf(dawn, dusk) * (1.0 - 0.55 * storm) + storm * 0.55, 0.0, 1.0)


## Força un estat de clima manual (`clear`, `fog`, `rain` o `storm`).
func set_weather(mode: StringName, intensity: float = 1.0) -> void:
	_manual_weather = mode
	_manual_intensity = clampf(intensity, 0.0, 1.0)
	if mode == &"clear":
		_manual_intensity = 0.0


func clear_weather_override() -> void:
	_manual_weather = &""
	_manual_intensity = -1.0


func weather_mode() -> StringName:
	if _manual_weather != &"":
		return _manual_weather
	if _storm > 0.25:
		return &"storm" if _storm >= 0.6 else &"rain"
	if _fog_level > 0.35:
		return &"fog"
	return &"clear"


func _exit_tree() -> void:
	var clock := get_node_or_null("/root/DayNight")
	if clock != null and clock.has_method("set_weather_darkness"):
		clock.set_weather_darkness(0.0)


func _process(delta: float) -> void:
	_time += delta
	_apply_frame(delta)


# ============================================================================
#  Muntatge
# ============================================================================

func _setup_sky() -> void:
	var parent := get_parent()
	_env = _find_environment(parent)
	if _env == null or _env.sky == null:
		return
	_sun = _find_sun(parent)
	if _sun != null:
		_base_sun_color = _sun.light_color
		if open_air:
			_sun.set_meta(GameSettings.OPEN_AIR_META, true)
	var src_sky := _env.sky
	var src_mat := src_sky.sky_material
	if src_mat is ShaderMaterial \
			and (src_mat as ShaderMaterial).shader == SKY_SHADER:
		_sky_mat = src_mat as ShaderMaterial
		return
	if not (src_mat is PanoramaSkyMaterial):
		return
	var pano := src_mat as PanoramaSkyMaterial
	_base_sky_energy = pano.energy_multiplier
	if pano.panorama == null:
		return
	_night_pano = SkyLibrary.night_panorama()
	var sky_copy := src_sky.duplicate() as Sky
	if sky_copy == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = SKY_SHADER
	mat.set_shader_parameter("panorama_day", load(SkyLibrary.DAY_PANORAMA))
	mat.set_shader_parameter("panorama_dusk", load(SkyLibrary.DUSK_PANORAMA))
	mat.set_shader_parameter("panorama_night",
		_night_pano if _night_pano != null else pano.panorama)
	mat.set_shader_parameter("cloud_offset", _cloud_offset)
	mat.set_shader_parameter("cloud_coverage", cloud_cover)
	sky_copy.sky_material = mat
	# Els núvols canvien cada fotograma: en mode de qualitat Godot refaria tots
	# els reflexos cada cop (12 ms a 1080p en una GPU integrada).
	sky_copy.radiance_size = Sky.RADIANCE_SIZE_256
	sky_copy.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	_env.sky = sky_copy
	_sky_mat = mat


func _setup_rain() -> void:
	var preset := 2
	var settings := get_node_or_null("/root/GameSettings")
	if settings != null:
		preset = clampi(int(settings.quality_preset), 0, RAIN_AMOUNT_BY_PRESET.size() - 1)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = RAIN_BOX_EXTENTS
	pm.direction = Vector3(0.14, -1.0, 0.07)
	pm.spread = 2.5
	pm.initial_velocity_min = 21.0
	pm.initial_velocity_max = 29.0
	pm.gravity = Vector3(0.4, -3.5, 0.15)
	pm.scale_min = 0.7
	pm.scale_max = 1.25
	pm.color = Color(0.74, 0.82, 0.94, 0.55)
	var quad := QuadMesh.new()
	quad.size = RAIN_STREAK_SIZE
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _make_rain_streak_texture()
	mat.albedo_color = Color(0.74, 0.82, 0.94, 0.55)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_receive_shadows = true
	quad.material = mat
	_rain = GPUParticles3D.new()
	_rain.name = "Pluja"
	_rain.top_level = true
	_rain.amount = int(RAIN_AMOUNT_BY_PRESET[preset])
	_rain.lifetime = RAIN_LIFETIME
	_rain.preprocess = 0.6
	_rain.local_coords = true
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rain.visibility_aabb = AABB(
		Vector3(-RAIN_BOX_EXTENTS.x * 1.6, -RAIN_HEIGHT - 7.0, -RAIN_BOX_EXTENTS.z * 1.6),
		Vector3(RAIN_BOX_EXTENTS.x * 3.2, RAIN_HEIGHT + 11.0, RAIN_BOX_EXTENTS.z * 3.2))
	_rain.process_material = pm
	_rain.draw_pass_1 = quad
	_rain.emitting = rain_enabled
	add_child(_rain)
	_follow_player()


func _setup_lightning() -> void:
	_lightning_light = DirectionalLight3D.new()
	_lightning_light.name = "Llamp"
	_lightning_light.rotation_degrees = Vector3(-58.0, -34.0, 0.0)
	_lightning_light.light_color = LIGHTNING_LIGHT_COLOR
	_lightning_light.light_energy = 0.0
	_lightning_light.shadow_enabled = false
	_lightning_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_lightning_light.visible = false
	add_child(_lightning_light)
	_lightning_timer = _rng.randf_range(LIGHTNING_FIRST_DELAY, LIGHTNING_FIRST_DELAY + 3.0)


func _setup_audio() -> void:
	_rain_player = AudioStreamPlayer.new()
	_rain_player.name = "SoPluja"
	_rain_player.stream = rain_stream()
	_rain_player.bus = RAIN_BUS
	_rain_player.volume_db = RAIN_VOLUME_DB
	_rain_player.autoplay = rain_enabled
	add_child(_rain_player)
	_thunder_player = AudioStreamPlayer.new()
	_thunder_player.name = "SoTro"
	_thunder_player.stream = thunder_stream()
	_thunder_player.bus = RAIN_BUS
	_thunder_player.volume_db = THUNDER_VOLUME_DB
	add_child(_thunder_player)


## Bassals: discs irregulars amb material humit (rugositat baixa i reflexos)
## que apareixen quan plou o el terra és humit. Els punts surten de la zona.
func _setup_puddles() -> void:
	if not puddles_enabled:
		return
	_puddles_root = Node3D.new()
	_puddles_root.name = "Bassals"
	add_child(_puddles_root)
	_puddle_mat = StandardMaterial3D.new()
	_puddle_mat.resource_name = "MAT_BassalAigua"
	_puddle_mat.albedo_color = Color(0.09, 0.12, 0.15, 0.72)
	_puddle_mat.roughness = 0.06
	_puddle_mat.metallic = 0.32
	_puddle_mat.metallic_specular = 0.75
	_puddle_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_puddle_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_puddle_mat.disable_receive_shadows = true
	# Textura de rugositat procedural (soroll) perquè la llum no sigui plana.
	var noise := FastNoiseLite.new()
	noise.seed = 20261222
	noise.frequency = 0.035
	var nt := NoiseTexture2D.new()
	nt.width = 64
	nt.height = 64
	nt.noise = noise
	_puddle_mat.roughness_texture = nt
	var sites: Array = puddle_positions if not puddle_positions.is_empty() \
		else (PUDDLE_ZONE_SITES.get(weather_zone, PUDDLE_ZONE_SITES[""]) as Array)
	var idx := 0
	for raw in sites:
		var p: Vector3 = raw as Vector3
		var mesh := CylinderMesh.new()
		var r := 0.95 + float((idx * 37) % 5) * 0.18
		mesh.top_radius = r
		mesh.bottom_radius = r * 0.92
		mesh.height = 0.014
		mesh.radial_segments = 18
		mesh.rings = 1
		var mi := MeshInstance3D.new()
		mi.name = "Bassa%d" % idx
		mi.mesh = mesh
		mi.material_override = _puddle_mat
		mi.position = p
		mi.scale = Vector3(1.25 + float((idx * 3) % 4) * 0.14,
			1.0, 0.82 + float((idx * 5) % 3) * 0.16)
		mi.rotation.y = float(idx) * 0.7
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		_puddles_root.add_child(mi)
		_puddle_nodes.append(mi)
		idx += 1
	call_deferred("_settle_puddles")


func _settle_puddles() -> void:
	if _puddle_nodes.is_empty() or not is_inside_tree():
		return
	for i in range(2):
		await get_tree().physics_frame
	if not is_inside_tree():
		return
	var world := get_world_3d()
	if world == null:
		return
	var space := world.direct_space_state
	if space == null:
		return
	for mi in _puddle_nodes:
		if not is_instance_valid(mi):
			continue
		var gp := mi.global_position
		var from := gp + Vector3(0.0, 4.0, 0.0)
		var query := PhysicsRayQueryParameters3D.create(from, gp + Vector3(0.0, -1.2, 0.0))
		query.collision_mask = 1
		var hit := space.intersect_ray(query)
		if not hit.is_empty():
			var y: float = (hit["position"] as Vector3).y + 0.02
			mi.global_position.y = y


## Boira que entra: un volum de boira gran que travessa el món amb el vent i
## augmenta la densitat a l'alba, al capvespre i durant la tempesta.
func _setup_fog_bank() -> void:
	if not fog_bank_enabled:
		return
	_fog_material = FogMaterial.new()
	_fog_material.density = FOG_BANK_DENSITY * 0.01
	_fog_material.albedo = Color(0.72, 0.74, 0.78)
	_fog_material.edge_fade = 0.35
	_fog_material.height_falloff = 0.55
	_fog_bank = FogVolume.new()
	_fog_bank.name = "BoiraQueEntra"
	_fog_bank.size = Vector3(110.0, 12.0, 110.0)
	_fog_bank.material = _fog_material
	_fog_bank.position = Vector3(0.0, 5.0, 0.0)
	_fog_bank.set_meta(&"fib_light_shaft", true)
	add_child(_fog_bank)


## Recull els materials `hero_pbr.gdshader` de l'escena per mullar-los amb el
## clima (es torna a intentar periòdicament si l'escena encara s'està muntant).
func _collect_wet_materials() -> void:
	if not wet_materials_enabled or not (climate_enabled or rain_enabled):
		return
	var root := get_parent()
	if root == null:
		return
	var found: Dictionary = {}
	_collect_wet_materials_in(root, found)
	_wet_materials.clear()
	for key in found:
		_wet_materials.append(found[key] as ShaderMaterial)


func _collect_wet_materials_in(node: Node, found: Dictionary) -> void:
	if node == null:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mats: Array = [mi.material_override, mi.get_surface_override_material(s),
					mi.mesh.surface_get_material(s)]
				for raw in mats:
					if raw is ShaderMaterial:
						var sm := raw as ShaderMaterial
						if sm.shader != null and WET_SHADERS.has(sm.shader.resource_path):
							found[sm.get_instance_id()] = sm
							# La fusió encara no s'ha fet: hi entra també la variant de veta.
							var grain := WoodGrain.material_for(sm)
							found[grain.get_instance_id()] = grain
	for child in node.get_children():
		if child != self:
			_collect_wet_materials_in(child, found)


func _setup_puddle_material_wetness() -> void:
	if _puddle_mat == null:
		return
	_puddle_mat.roughness = lerpf(0.28, 0.04, _wetness)
	_puddle_mat.albedo_color.a = lerpf(0.26, 0.78, _wetness)


func _apply_wind_and_fog(delta: float, hour: float) -> void:
	var storm_target := _current_storm_target(hour)
	_wind_phase += delta * (0.55 + storm_target * 0.85)
	var wind_target := lerpf(WIND_BASE_STRENGTH, WIND_MAX_STRENGTH, _storm)
	wind_target *= 0.82 + 0.18 * sin(_wind_phase * 1.7)
	_wind_strength = move_toward(_wind_strength, wind_target, delta * 0.35)
	if _rain != null:
		var pm := _rain.process_material as ParticleProcessMaterial
		if pm != null:
			var slant := _wind_direction * _wind_strength * 0.45
			pm.direction = Vector3(slant.x, -1.0, slant.z).normalized()
			pm.gravity = Vector3(slant.x * 2.0, -3.5, slant.z * 2.0)
	var fog_target := 0.0
	if _manual_weather == &"fog":
		fog_target = _manual_intensity
	elif _manual_weather == &"":
		var fh := hour
		if auto_weather or rain_enabled:
			fog_target = scheduled_fog(fh, _storm)
		else:
			fog_target = _storm * 0.5
	_fog_level = move_toward(_fog_level, clampf(fog_target, 0.0, 1.0), delta * 0.12)
	if _fog_material != null:
		_fog_material.density = maxf(_fog_level, 0.01) * FOG_BANK_DENSITY
	if _fog_bank != null:
		var phase := fposmod(_time * FOG_BANK_SPEED, 1.0)
		var travel := lerpf(-58.0, 58.0, phase)
		_fog_bank.position = Vector3(_wind_direction.x * travel, 5.0,
			_wind_direction.z * travel)
		_fog_bank.visible = _fog_level > 0.01


func _current_storm_target(hour: float) -> float:
	if rain_enabled:
		return STORM_STRENGTH
	if _manual_weather != &"":
		if _manual_weather == &"rain" or _manual_weather == &"storm":
			return STORM_STRENGTH * maxf(0.25, _manual_intensity)
		return 0.0
	if auto_weather:
		var clock := get_node_or_null("/root/DayNight")
		var total := float(clock.call("total_hours")) if clock != null and clock.has_method("total_hours") else hour
		return scheduled_storm(total)
	return 0.0


func _apply_wetness(delta: float) -> void:
	var target := clampf(_storm / maxf(0.01, STORM_STRENGTH), 0.0, 1.0)
	# El terra queda humit una estona després de parar de ploure.
	if target > _wetness:
		_wetness = move_toward(_wetness, target, delta * 0.35)
	else:
		_wetness = move_toward(_wetness, target * 0.55, delta * 0.06)
	for raw in _wet_materials:
		var sm := raw as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("weather_wetness", clampf(_wetness * WET_MATERIALS_GAIN, 0.0, 1.0))
	for mi in _puddle_nodes:
		if is_instance_valid(mi):
			mi.visible = _wetness > PUDDLE_WET_THRESHOLD
	_setup_puddle_material_wetness()


func _make_rain_streak_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.18, 0.82, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 0), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0),
	])
	var tex := GradientTexture2D.new()
	tex.width = 4
	tex.height = 32
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.gradient = g
	return tex


# ============================================================================
#  Actualització per fotograma
# ============================================================================

func _apply_frame(delta: float) -> void:
	var clock := get_node_or_null("/root/DayNight")
	if clock != null and clock.has_method("night_factor"):
		_night_factor = clampf(float(clock.night_factor()), 0.0, 1.0)
	else:
		_night_factor = 0.0
	var hour := 12.0
	if clock != null:
		hour = float(clock.get("time_of_day"))
	var storm_target := _current_storm_target(hour)
	var was_inactive := _storm <= 0.04
	_storm = move_toward(_storm, storm_target, delta * 0.25)
	if was_inactive and _storm > 0.04:
		# La pluja acaba d'arrencar: refresca els materials batxejats/creats
		# després de l'arrencada per mullar-los tots.
		_collect_wet_materials()
	_wind_strength = move_toward(_wind_strength,
		lerpf(WIND_BASE_STRENGTH, WIND_MAX_STRENGTH, _storm), delta * 0.35)
	_cloud_offset += CLOUD_DRIFT * delta * (1.0 + _wind_strength * 1.8)
	if _sky_mat != null:
		_apply_sky_uniforms(hour)
	if clock != null and clock.has_method("set_weather_darkness"):
		clock.set_weather_darkness(_storm)
	if _rain != null:
		_follow_player()
		_apply_wind_and_fog(delta, hour)
		_rain.emitting = _storm > 0.04
		if _rain_player != null:
			var want_rain := _storm > 0.04
			if want_rain and not _rain_player.playing:
				_rain_player.play()
			elif not want_rain and _rain_player.playing:
				_rain_player.stop()
			_rain_player.volume_db = lerpf(-40.0, RAIN_VOLUME_DB,
				clampf(_storm / maxf(0.01, STORM_STRENGTH), 0.0, 1.0))
		_update_lightning(delta)
	elif climate_enabled or rain_enabled:
		_apply_wind_and_fog(delta, hour)
	_apply_wetness(delta)
	if _wet_materials.is_empty() and climate_enabled and delta > 0.0:
		_wet_collect_timer -= delta
		if _wet_collect_timer <= 0.0:
			_wet_collect_timer = 2.0
			_collect_wet_materials()


func _apply_sky_uniforms(hour: float) -> void:
	var night := _night_factor
	var sun_color := OutdoorLight.light_color(hour, _base_sun_color)
	var lit := sun_color.lerp(Color(0.92, 0.94, 0.98), 0.45)
	var cloud_lit := lit.lerp(Color(0.12, 0.16, 0.26), night)
	cloud_lit = cloud_lit.lerp(Color(0.22, 0.25, 0.31), _storm * 0.8)
	var cloud_dark := Color(0.30, 0.33, 0.40).lerp(Color(0.035, 0.045, 0.08), night)
	cloud_dark = cloud_dark.lerp(Color(0.10, 0.12, 0.16), _storm * 0.7)
	_sky_mat.set_shader_parameter("cloud_offset", _cloud_offset)
	_sky_mat.set_shader_parameter("cloud_coverage", cloud_cover)
	_sky_mat.set_shader_parameter("cloud_lit_color", cloud_lit)
	_sky_mat.set_shader_parameter("cloud_dark_color", cloud_dark)
	_sky_mat.set_shader_parameter("night_factor", night)
	_sky_mat.set_shader_parameter("sky_energy",
		_base_sky_energy * OutdoorLight.sky_energy(hour, night))
	_sky_mat.set_shader_parameter("dusk_factor", OutdoorLight.dusk_factor(hour))
	_sky_mat.set_shader_parameter("sun_direction", OutdoorLight.sun_direction(hour))
	_sky_mat.set_shader_parameter("sun_color", sun_color)
	_sky_mat.set_shader_parameter("sun_visible", 1.0 if OutdoorLight.is_sun_up(hour) else 0.0)
	_sky_mat.set_shader_parameter("moon_direction", OutdoorLight.MOON_DIRECTION)
	var ground := OutdoorLight.ground_color(hour, _base_sun_color) * lerpf(1.0, 0.4, _storm)
	_sky_mat.set_shader_parameter("ground_color", Vector3(ground.r, ground.g, ground.b))
	_sky_mat.set_shader_parameter("storm_strength", _storm)
	_sky_mat.set_shader_parameter("flash", _flash)


func _follow_player() -> void:
	if _rain == null:
		return
	var target := DEFAULT_RAIN_ORIGIN
	var tree := get_tree()
	if tree != null:
		var player := tree.get_first_node_in_group("player") as Node3D
		if player != null:
			target = player.global_position
	_rain.global_position = target + Vector3(0.0, RAIN_HEIGHT, 0.0)


func _update_lightning(delta: float) -> void:
	if _storm > 0.1 or rain_enabled:
		if _lightning_timer > 0.0:
			_lightning_timer -= delta
			if _lightning_timer <= 0.0:
				trigger_lightning()
	else:
		_lightning_timer = LIGHTNING_FIRST_DELAY
	if _flash_elapsed >= 0.0:
		_flash_elapsed += delta
		_flash = flash_curve(_flash_elapsed)
		if _flash_elapsed >= LIGHTNING_FLASH_DURATION:
			_flash_elapsed = -1.0
			_flash = 0.0
	else:
		_flash = 0.0
	if _sky_mat != null:
		_sky_mat.set_shader_parameter("flash", _flash)
	if _lightning_light != null:
		_lightning_light.visible = _flash > 0.002
		_lightning_light.light_energy = _flash * LIGHTNING_LIGHT_ENERGY
	if _thunder_delay >= 0.0:
		_thunder_delay -= delta
		if _thunder_delay <= 0.0:
			_thunder_delay = -1.0
			if _thunder_player != null:
				_thunder_player.play()


## Dispara un llampec (també l'usen les proves i es pot lligar a esdeveniments).
func trigger_lightning() -> void:
	_lightning_count += 1
	_flash_elapsed = 0.0
	_flash = 1.0
	_lightning_timer = _rng.randf_range(LIGHTNING_MIN_INTERVAL, LIGHTNING_MAX_INTERVAL)
	_thunder_delay = _rng.randf_range(THUNDER_DELAY_MIN, THUNDER_DELAY_MAX)
	if _sky_mat != null:
		_sky_mat.set_shader_parameter("flash", 1.0)
	if _lightning_light != null:
		_lightning_light.visible = true
		_lightning_light.light_energy = LIGHTNING_LIGHT_ENERGY


## Corba del llamp: doble flaix curt amb cua de fosa (funció pura).
static func flash_curve(elapsed: float) -> float:
	if elapsed < 0.0 or elapsed >= LIGHTNING_FLASH_DURATION:
		return 0.0
	var first := exp(-elapsed * 13.0)
	var second := 0.0
	if elapsed >= 0.17:
		second = 0.55 * exp(-(elapsed - 0.17) * 20.0)
	var fade := clampf((LIGHTNING_FLASH_DURATION - elapsed) / 0.14, 0.0, 1.0)
	return clampf((first + second) * fade, 0.0, 1.0)


# ============================================================================
#  So procedural (sense assets externs)
# ============================================================================

## Llit de pluja: soroll d'alta freqüència amb un lent rumb greu, en bucle
## perfecte (la cua es creua amb l'inici).
static func rain_stream() -> AudioStreamWAV:
	if _rain_stream_cache != null:
		return _rain_stream_cache
	var frames := int(round(RAIN_AUDIO_DURATION * float(AUDIO_SAMPLE_RATE)))
	var fade := int(0.35 * float(AUDIO_SAMPLE_RATE))
	var total := frames + fade
	var raw := PackedFloat32Array()
	raw.resize(total)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7311
	var low := 0.0
	var low2 := 0.0
	for i in range(total):
		var white := rng.randf_range(-1.0, 1.0)
		low += 0.22 * (white - low)
		low2 += 0.04 * (low - low2)
		var hiss := white - low * 0.8
		var mod := 0.82 + 0.18 * sin(float(i) / float(AUDIO_SAMPLE_RATE) * TAU * 0.7)
		raw[i] = clampf((hiss * 0.28 + low * 0.55 - low2 * 0.2) * mod, -1.0, 1.0)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for i in range(frames):
		var v := raw[i]
		if i < fade:
			v = lerpf(raw[frames + i], raw[i], float(i) / float(fade))
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = AUDIO_SAMPLE_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = frames
	wav.data = data
	_rain_stream_cache = wav
	return wav


## Tro llunyà: esclat sec i rumor greu que s'apaga, d'un sol cop.
static func thunder_stream() -> AudioStreamWAV:
	if _thunder_stream_cache != null:
		return _thunder_stream_cache
	var frames := int(round(THUNDER_DURATION * float(AUDIO_SAMPLE_RATE)))
	var data := PackedByteArray()
	data.resize(frames * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9917
	var low := 0.0
	for i in range(frames):
		var t := float(i) / float(AUDIO_SAMPLE_RATE)
		var white := rng.randf_range(-1.0, 1.0)
		low += 0.035 * (white - low)
		var attack := 1.0 - exp(-t * 28.0)
		var decay := exp(-t * 1.15)
		var swell := 0.65 + 0.35 * sin(t * TAU * 1.3 + 0.4) * exp(-t * 0.6)
		var crack := white * exp(-t * 22.0) * 0.32
		var sub := sin(TAU * (42.0 + 8.0 * sin(t * 2.0)) * t) * 0.22 * decay
		var tail := clampf((THUNDER_DURATION - t) / 0.4, 0.0, 1.0)
		var v := clampf((low * 4.5 * decay * swell + crack + sub) * 0.8, -1.0, 1.0) * tail
		data.encode_s16(i * 2, int(v * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = AUDIO_SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	_thunder_stream_cache = wav
	return wav


# ============================================================================
#  Consultes per a proves i diagnòstic
# ============================================================================

func is_sky_ready() -> bool:
	return _sky_mat != null


func sky_material() -> ShaderMaterial:
	return _sky_mat


func rain_particles() -> GPUParticles3D:
	return _rain


func rain_player() -> AudioStreamPlayer:
	return _rain_player


func thunder_player() -> AudioStreamPlayer:
	return _thunder_player


func lightning_count() -> int:
	return _lightning_count


func flash_strength() -> float:
	return _flash


func cloud_offset() -> Vector2:
	return _cloud_offset


func night_factor_applied() -> float:
	return _night_factor


func storm_strength_applied() -> float:
	return _storm


## Força de vent actual (0..1) i vector amb direcció.
func wind_strength() -> float:
	return _wind_strength


func wind_vector() -> Vector3:
	return _wind_direction * _wind_strength


## Boira que entra: nivell 0..1, densitat del volum i node FogVolume.
func fog_bank_level() -> float:
	return _fog_level


func fog_bank_density() -> float:
	return _fog_material.density if _fog_material != null else 0.0


func fog_bank() -> FogVolume:
	return _fog_bank


## Humitat de l'escena (0..1): mulla els materials `hero_pbr` i els bassals.
func wetness() -> float:
	return _wetness


func puddle_count() -> int:
	return _puddle_nodes.size()


func is_puddle_wet() -> bool:
	return _wetness > PUDDLE_WET_THRESHOLD


func wet_material_count() -> int:
	return _wet_materials.size()


static func _find_environment(node: Node) -> Environment:
	if node == null:
		return null
	if node is WorldEnvironment:
		return (node as WorldEnvironment).environment
	for child in node.get_children():
		var env := _find_environment(child)
		if env != null:
			return env
	return null


static func _find_sun(node: Node) -> DirectionalLight3D:
	if node == null:
		return null
	if node is DirectionalLight3D:
		return node as DirectionalLight3D
	for child in node.get_children():
		var sun := _find_sun(child)
		if sun != null:
			return sun
	return null
