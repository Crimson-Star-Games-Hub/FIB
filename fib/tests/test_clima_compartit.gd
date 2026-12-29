@tool
extends McpTestSuite
## Clima compartit reutilitzable (El Raso, Platja del Naufragi i Ciudad Caos):
## pluja, llamps, vent, boira que entra, bassals, materials humits amb
## `hero_pbr.gdshader`, estrelles/lluna i núvols. Verifica també que el mòdul
## `SkyWeather` es pugui muntar en una escena nova amb `climate_enabled`.

const SKY_WEATHER := "res://scripts/sky_weather.gd"
const SkyWeatherScript := preload("res://scripts/sky_weather.gd")
const HERO_PBR := "res://shaders/hero_pbr.gdshader"
const DAY_NIGHT := "res://scripts/day_night.gd"

var _old_time := 12.0
var _old_day := 1


func suite_name() -> String:
	return "clima_compartit"


func setup() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		_old_time = float(clock.get("time_of_day"))
		_old_day = int(clock.get("day"))
		clock.set_time(12.0)
		clock.set_weather_darkness(0.0)


func teardown() -> void:
	var clock := _clock()
	if clock != null:
		clock.set("day", _old_day)
		clock.set_time(_old_time)
		clock.set_weather_darkness(0.0)


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func _make_climate_scene(zone := "raso") -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var root_node := Node3D.new()
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.volumetric_fog_enabled = true
	var sky := Sky.new()
	var pano := PanoramaSkyMaterial.new()
	pano.panorama = load(SkyLibrary.DAY_PANORAMA) as Texture2D
	sky.sky_material = pano
	env.sky = sky
	world_env.environment = env
	root_node.add_child(world_env)
	var sun := DirectionalLight3D.new()
	root_node.add_child(sun)
	# Una malla amb material hero_pbr per comprovar que el clima el mulla.
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	var sm := ShaderMaterial.new()
	sm.shader = load(HERO_PBR) as Shader
	mesh.material_override = sm
	root_node.add_child(mesh)
	var weather = SkyWeatherScript.new()
	weather.climate_enabled = true
	weather.auto_weather = true
	weather.weather_zone = zone
	weather.puddle_positions = [Vector3(2.0, 0.05, 2.0), Vector3(-3.0, 0.05, 1.0)]
	root_node.add_child(weather)
	tree.root.add_child(root_node)
	track(root_node)
	return {"root": root_node, "env": env, "weather": weather,
		"sun": sun, "material": sm}


func test_climate_shader_script_and_scenes_are_reusable() -> void:
	var shader := _text("res://shaders/hero_pbr_body.gdshaderinc")
	assert_contains(shader, "uniform float weather_wetness",
		"hero_pbr.gdshader ha de tenir la humitat del clima")
	assert_contains(shader, "weather_wetness *", "La humitat del clima ha d'afectar el material")
	var script := _text(SKY_WEATHER)
	for marker in ["climate_enabled", "auto_weather", "weather_zone", "scheduled_storm",
			"scheduled_fog", "_setup_puddles", "_setup_fog_bank", "_collect_wet_materials",
			"weather_wetness", "wind_strength()", "fog_bank_level()", "puddle_count()",
			"wetness()", "set_weather("]:
		assert_contains(script, marker, "Falta '%s' al sistema de clima" % marker)
	var raso := _text("res://scenes/raso.tscn")
	assert_contains(raso, "climate_enabled = true", "El Raso ha d'activar el clima compartit")
	assert_contains(raso, "auto_weather = true", "El Raso ha de tenir cicle de clima")
	assert_contains(raso, 'weather_zone = "raso"', "El Raso ha de declarar la seva zona de clima")
	assert_false(raso.contains("rain_enabled = true"),
		"El Raso no ha de forçar pluja permanent (el cicle la porta)")
	var platja := _text("res://scenes/platja_naufragi.tscn")
	assert_contains(platja, "rain_enabled = true", "La platja manté la tempesta forçada")
	assert_contains(platja, "climate_enabled = true", "La platja comparteix les capes del clima")
	assert_contains(platja, 'weather_zone = "platja"', "La platja ha de declarar la seva zona")
	# Funcions pures del calendari compartit.
	assert_eq(SkyWeatherScript.scheduled_storm(12.0), 0.0, "A migdia no hi ha tempesta programada")
	assert_true(SkyWeatherScript.scheduled_storm(20.0) > 0.5,
		"Al vespre hi ha tempesta programada")
	assert_eq(SkyWeatherScript.scheduled_storm(23.0), 0.0, "A la nit tardana la tempesta s'atura")
	assert_true(SkyWeatherScript.scheduled_fog(6.5, 0.0) > 0.5,
		"La boira entra a l'alba")
	assert_true(SkyWeatherScript.scheduled_fog(20.0, SkyWeatherScript.STORM_STRENGTH) > 0.35,
		"La tempesta també porta boira")


func test_climate_builds_rain_fog_puddles_wind_and_wets_materials() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	clock.day = 1
	var data := _make_climate_scene("raso")
	var weather = data["weather"]
	var material: ShaderMaterial = data["material"]
	assert_true(weather.rain_particles() != null,
		"El clima compartit ha de muntar l'emissor de pluja encara que no plogui")
	assert_true(weather.fog_bank() != null, "El clima ha de muntar el volum de boira que entra")
	assert_eq(weather.puddle_count(), 2, "Els bassals han de sortir de les posicions donades")
	var particles = weather.rain_particles()
	assert_false(particles.emitting, "A migdia sense tempesta no plou")
	weather._process(0.016)
	assert_eq(weather.weather_mode(), &"clear", "A migdia el clima és clar")
	# Forçar tempesta i deixar que les capes convergeixin.
	weather.set_weather(&"storm", 1.0)
	for i in range(240):
		weather._process(1.0 / 60.0)
	assert_true(weather.storm_strength_applied() > 0.5, "La tempesta manual ha de pujar")
	assert_eq(weather.weather_mode(), &"storm", "El mode de clima ha de ser tempesta")
	assert_true(particles.emitting, "Amb tempesta la pluja ha d'emetre")
	assert_true(weather.rain_player() != null and weather.rain_player().playing,
		"Amb tempesta ha de sonar la pluja")
	assert_true(weather.wind_strength() > SkyWeatherScript.WIND_BASE_STRENGTH + 0.1,
		"Amb tempesta el vent ha de bufar més fort")
	assert_true(weather.wind_vector().length() > 0.2, "El vector de vent ha de ser no nul")
	var pm := particles.process_material as ParticleProcessMaterial
	assert_true(pm != null and absf(pm.direction.x) > 0.02,
		"El vent ha d'inclinar la pluja")
	assert_true(weather.wetness() > 0.4, "La pluja ha de mullar l'escena")
	var wet_param = material.get_shader_parameter("weather_wetness")
	assert_true(wet_param != null and float(wet_param) > 0.3,
		"Els materials hero_pbr s'han de mullar amb el clima")
	assert_true(weather.is_puddle_wet(), "Amb pluja els bassals han d'aparèixer")
	var puddles: Node = weather.get_node_or_null("Bassals")
	assert_true(puddles != null and puddles.get_child_count() == 2,
		"Els bassals han de ser nodes MeshInstance3D sota Bassals")
	if puddles != null and puddles.get_child_count() > 0:
		var puddle := puddles.get_child(0) as MeshInstance3D
		assert_true(puddle != null and puddle.visible, "El bassal ha de ser visible amb pluja")
	# Tornar a clar: la humitat baixa a poc a poc i els bassals s'assequen.
	weather.set_weather(&"clear", 0.0)
	for i in range(3600):
		weather._process(1.0 / 60.0)
	assert_true(weather.storm_strength_applied() < 0.05, "En tornar a clar s'atura la tempesta")
	assert_true(weather.wetness() < 0.5, "El terra s'asseca gradualment")
	# Boira programada a l'alba.
	clock.set_time(6.5)
	weather.clear_weather_override()
	for i in range(300):
		weather._process(1.0 / 30.0)
	assert_true(weather.fog_bank_level() > 0.15, "A l'alba ha d'entrar la boira")
	assert_true(weather.fog_bank_density() > 0.0, "La boira que entra ha de tenir densitat")
	var bank: FogVolume = weather.fog_bank()
	assert_true(bank != null and bank.visible, "El volum de boira ha de ser visible")
	# El cel ja porta estrelles/lluna i núvols del shader de Fase 2.
	var sky_mat = weather.sky_material()
	assert_true(sky_mat != null, "El cel dinàmic ha d'estar instal·lat")
	if sky_mat != null:
		clock.set_time(22.0)
		weather._process(0.016)
		assert_true(float(sky_mat.get_shader_parameter("night_factor")) >= 0.99,
			"De nit el cel ha de rebre el factor de nit per estrelles i lluna")
		var off = weather.cloud_offset()
		weather._process(1.0)
		assert_true(weather.cloud_offset().x > off.x, "Els núvols s'han de moure amb el vent")
