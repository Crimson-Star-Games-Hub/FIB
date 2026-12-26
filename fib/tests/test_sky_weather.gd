@tool
extends McpTestSuite
## Efectes visuals extra de la Fase 2: cel dinàmic (`SkyWeather` +
## `sky_weather.gdshader`) amb estrelles i lluna de nit i núvols lents de dia,
## i pluja amb llamps i tro a la Platja del Naufragi.

const SKY_WEATHER := "res://scripts/sky_weather.gd"
const SkyWeatherScript := preload("res://scripts/sky_weather.gd")
const SKY_SHADER := "res://shaders/sky_weather.gdshader"
const DAY_NIGHT := "res://scripts/day_night.gd"
const SCENES := [
	"res://scenes/main.tscn",
	"res://scenes/game.tscn",
	"res://scenes/raso.tscn",
	"res://scenes/platja_naufragi.tscn",
	"res://scenes/camp_vandals.tscn",
	"res://scenes/ajuntament.tscn",
]
const PLATJA := "res://scenes/platja_naufragi.tscn"


func suite_name() -> String:
	return "sky_weather"


func setup() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		clock.set_time(12.0)
		clock.set_weather_darkness(0.0)


func teardown() -> void:
	var clock := _clock()
	if clock != null:
		clock.set_time(12.0)
		clock.set_weather_darkness(0.0)


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _make_scene(with_rain: bool) -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var root_node := Node3D.new()
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var pano_mat := PanoramaSkyMaterial.new()
	pano_mat.panorama = load(SkyLibrary.DAY_PANORAMA) as Texture2D
	pano_mat.energy_multiplier = 1.0
	sky.sky_material = pano_mat
	env.sky = sky
	world_env.environment = env
	root_node.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.8, 0.6)
	root_node.add_child(sun)
	var weather = SkyWeatherScript.new()
	weather.rain_enabled = with_rain
	root_node.add_child(weather)
	tree.root.add_child(root_node)
	track(root_node)
	return {
		"root": root_node,
		"env": env,
		"original_sky": sky,
		"original_mat": pano_mat,
		"weather": weather,
		"sun": sun,
	}


func test_shader_has_stars_moon_clouds_and_lightning() -> void:
	assert_true(FileAccess.file_exists(SKY_SHADER), "Ha d'existir el shader del cel dinàmic")
	assert_true(ResourceLoader.exists(SKY_WEATHER), "Ha d'existir l'script SkyWeather")
	var shader := _text(SKY_SHADER)
	for marker in [
		"shader_type sky;", "panorama_day", "panorama_night", "star_layer",
		"moon_direction", "moon_radius", "cloud_offset", "cloud_coverage",
		"storm_strength", "flash", "night_factor", "COLOR = col;",
	]:
		assert_contains(shader, marker, "Falta '%s' al shader del cel" % marker)


func test_exterior_scenes_instal_sky_weather_and_only_beach_rains() -> void:
	for path in SCENES:
		var text := _text(path)
		assert_contains(text, "scripts/sky_weather.gd",
			"%s ha de tenir el mòdul SkyWeather" % path)
		assert_contains(text, "[node name=\"SkyWeather\"",
			"%s ha de declarar el node SkyWeather" % path)
		if path == PLATJA:
			assert_contains(text, "rain_enabled = true",
				"La platja ha d'activar la pluja")
		else:
			assert_false(text.contains("rain_enabled = true"),
				"%s no ha d'activar la pluja" % path)


func test_sky_replacement_keeps_hdri_and_drives_day_night_uniforms() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	var data := _make_scene(false)
	var env: Environment = data["env"]
	var weather = data["weather"]
	var original_sky: Sky = data["original_sky"]
	assert_true(weather.is_sky_ready(), "El cel dinàmic s'ha d'instal·lar")
	var mat = weather.sky_material()
	assert_true(mat != null, "Hi ha d'haver un ShaderMaterial de cel")
	assert_true(env.sky != original_sky,
		"SkyWeather ha de clonar el Sky per no mutar el recurs compartit")
	assert_true(original_sky.sky_material is PanoramaSkyMaterial,
		"El recurs original ha de quedar intacte")
	assert_eq(mat.get_shader_parameter("panorama_day"), load(SkyLibrary.DAY_PANORAMA),
		"El panorama de dia/capvespre ha de ser l'HDRI original")
	assert_eq(mat.get_shader_parameter("panorama_night"), SkyLibrary.night_panorama(),
		"El panorama de nit ha de sortir de SkyLibrary")

	clock.set_time(12.0)
	weather._process(0.016)
	assert_true(weather.night_factor_applied() <= 0.01, "Al migdia no hi ha d'haver nit")
	assert_true(float(mat.get_shader_parameter("night_factor")) <= 0.01,
		"El shader ha de rebre night_factor 0 de dia")
	var off0 = weather.cloud_offset()
	weather._process(1.0)
	assert_true(weather.cloud_offset().x > off0.x,
		"Els núvols han de derivar lentament amb el temps")

	clock.set_time(22.0)
	weather._process(0.016)
	assert_true(weather.night_factor_applied() >= 0.99,
		"A les 22:00 el factor de nit ha de ser 1")
	assert_true(float(mat.get_shader_parameter("night_factor")) >= 0.99,
		"El shader ha de rebre night_factor 1 de nit")
	assert_true(weather.rain_particles() == null,
		"Sense pluja no s'han de crear partícules de pluja")


func test_rain_lightning_thunder_and_storm_darkness() -> void:
	var clock := _clock()
	if clock == null:
		skip("No hi ha DayNight")
		return
	var data := _make_scene(true)
	var weather = data["weather"]
	var particles = weather.rain_particles()
	assert_true(particles != null, "La pluja ha de crear un emissor de partícules")
	if particles != null:
		assert_gt(particles.amount, 100, "Hi ha d'haver prou gotes de pluja")
		assert_true(particles.emitting, "La pluja ha d'estar emetent")
		var pm := particles.process_material as ParticleProcessMaterial
		assert_true(pm != null, "Les gotes han de tenir ParticleProcessMaterial")
		if pm != null:
			assert_true(pm.direction.y < -0.5, "La pluja ha de caure cap avall")
		var quad := particles.draw_pass_1 as QuadMesh
		assert_true(quad != null, "Cada gota ha de ser un quad allargat")
		if quad != null:
			assert_gt(quad.size.y, quad.size.x, "La gota ha de ser un traç vertical")
			var pmat := quad.material as StandardMaterial3D
			assert_true(pmat != null, "La gota ha de tenir material PBR/estàndard")
			if pmat != null:
				assert_eq(pmat.billboard_mode, BaseMaterial3D.BILLBOARD_FIXED_Y,
					"Els traços de pluja han de mirar a càmera mantenint la vertical")

	weather._process(0.0)
	assert_true(absf(clock.weather_darkness - SkyWeatherScript.STORM_STRENGTH) < 0.01,
		"La pluja ha de comunicar la foscor de tempesta a DayNight")
	var light := weather.get_node_or_null("Llamp") as DirectionalLight3D
	assert_true(light != null, "Hi ha d'haver una llum direccional per al llamp")

	var before = weather.lightning_count()
	weather.trigger_lightning()
	assert_eq(weather.lightning_count(), before + 1, "El llampec ha de comptar-se")
	assert_true(weather.flash_strength() >= 0.99, "El llampec ha d'encendre el flaix")
	if light != null:
		assert_true(light.visible and light.light_energy > 1.0,
			"El llampec ha d'il·luminar l'escena")
	assert_true(SkyWeatherScript.flash_curve(0.0) >= 0.99, "La corba del llamp comença a fons")
	assert_gt(SkyWeatherScript.flash_curve(0.2), 0.0, "El llamp té un segon pols")
	assert_eq(SkyWeatherScript.flash_curve(SkyWeatherScript.LIGHTNING_FLASH_DURATION), 0.0,
		"El llamp s'ha d'apagar del tot")
	weather._process(SkyWeatherScript.LIGHTNING_FLASH_DURATION + 0.05)
	assert_true(weather.flash_strength() <= 0.001, "En acabar el llamp el flaix és zero")
	if light != null:
		assert_false(light.visible, "La llum del llamp s'ha d'amagar en acabar")

	var rain_player = weather.rain_player()
	assert_true(rain_player != null and rain_player.stream is AudioStreamWAV,
		"La pluja ha de tenir un llit de so procedural")
	if rain_player != null:
		assert_eq(rain_player.bus, &"Ambience", "La pluja ha de sonar al bus Ambience")
		var wav := rain_player.stream as AudioStreamWAV
		assert_eq(wav.loop_mode, AudioStreamWAV.LOOP_FORWARD, "El so de pluja ha de fer bucle")
		assert_gt(wav.data.size(), 1000, "El so de pluja ha de tenir mostres reals")
	var thunder_player = weather.thunder_player()
	assert_true(thunder_player != null and thunder_player.stream is AudioStreamWAV,
		"El tro ha de ser un so procedural propi")
	if thunder_player != null:
		var twav := thunder_player.stream as AudioStreamWAV
		assert_gt(twav.data.size(), 1000, "El tro ha de tenir mostres reals")


func test_day_night_weather_darkness_changes_lighting() -> void:
	var script = load(DAY_NIGHT)
	assert_true(script != null, "day_night.gd ha de carregar")
	if script == null:
		return
	var dn = script.new()
	track(dn)
	var light := DirectionalLight3D.new()
	track(light)
	light.light_energy = 2.0
	light.light_color = Color(1.0, 0.8, 0.55)
	var env := Environment.new()
	track(env)
	env.ambient_light_energy = 1.0
	env.ambient_light_color = Color(0.6, 0.55, 0.45)
	env.fog_light_color = Color(0.55, 0.42, 0.3)
	env.fog_density = 0.004
	env.background_energy_multiplier = 1.0
	var sun_script = dn.get_script()
	var bases: Dictionary = sun_script.get_script_constant_map()
	assert_true(bases.has("STORM_SUN_FACTOR"), "DayNight ha de tenir constants de tempesta")
	dn._sun = light
	dn._env = env
	dn._base_sun_energy = 2.0
	dn._base_sun_color = Color(1.0, 0.8, 0.55)
	dn._base_ambient_energy = 1.0
	dn._base_ambient_color = Color(0.6, 0.55, 0.45)
	dn._base_fog_color = Color(0.55, 0.42, 0.3)
	dn._base_fog_density = 0.004
	dn._base_background_energy = 1.0
	dn.time_of_day = 12.0
	dn.weather_darkness = 0.0
	dn._applied_night = -1.0
	dn._applied_weather = -1.0
	dn._apply_lighting()
	var clear_sun := light.light_energy
	var clear_ambient := env.ambient_light_energy
	var clear_fog := env.fog_density
	dn.set_weather_darkness(1.0)
	dn._apply_lighting()
	assert_true(light.light_energy < clear_sun, "La tempesta ha d'abaixar el sol")
	assert_true(env.ambient_light_energy < clear_ambient,
		"La tempesta ha d'abaixar l'ambient")
	assert_true(env.fog_density > clear_fog, "La tempesta ha d'espessir la boira")
	dn.set_weather_darkness(0.0)
	dn._apply_lighting()
	assert_true(absf(light.light_energy - clear_sun) < 0.001,
		"En calmar la tempesta s'ha de recuperar el sol")
	assert_true(absf(env.fog_density - clear_fog) < 0.00001,
		"En calmar la tempesta s'ha de recuperar la boira")
