@tool
extends McpTestSuite
## Llum d'exterior segons l'hora, cel alineat amb el sol i llum d'interiors.

const OPEN_AIR_SCENES := ["raso", "platja_naufragi", "camp_vandals", "caos_arrabal",
	"caos_casco", "caos_ensanche", "caos_estacion"]
const SKY_SHADER := "res://shaders/sky_weather.gdshader"


func suite_name() -> String:
	return "outdoor_light"


func test_sun_rises_in_the_east_and_sets_in_the_west() -> void:
	assert_gt(OutdoorLight.sun_direction(8.0).x, 0.3, "Al matí el sol ha de ser a l'est")
	assert_true(OutdoorLight.sun_direction(18.0).x < -0.3, "A la tarda ha de ser a l'oest")
	assert_gt(OutdoorLight.sun_direction(13.0).z, 0.3, "Al migdia ha de ser al sud")
	assert_gt(OutdoorLight.sun_elevation(13.0), OutdoorLight.sun_elevation(8.0),
		"El sol ha de ser més alt al migdia")
	assert_false(OutdoorLight.is_sun_up(22.0), "A les 22:00 no hi ha sol")


func test_light_fades_before_swapping_sun_and_moon() -> void:
	for hour in [OutdoorLight.SUNRISE, OutdoorLight.SUNSET]:
		for h in [hour - 0.004, hour + 0.004]:
			assert_true(OutdoorLight.light_energy(h) < 0.05,
				"A les %.2f la llum ha de ser quasi zero perquè no es vegi el salt" % h)
	assert_gt(OutdoorLight.light_energy(13.0), OutdoorLight.light_energy(23.0) * 3.0,
		"El sol ha de ser molt més fort que la lluna")
	assert_gt(OutdoorLight.light_color(6.8).r - OutdoorLight.light_color(6.8).b,
		OutdoorLight.light_color(13.0).r - OutdoorLight.light_color(13.0).b,
		"El sol baix ha de ser més càlid que el del migdia")


func test_light_never_comes_from_below() -> void:
	for i in 96:
		var hour := i * 0.25
		assert_true(OutdoorLight.light_direction(hour).y >= -0.0001,
			"A les %.2f la llum no pot venir de sota terra" % hour)
		assert_true((-OutdoorLight.light_basis(hour).z).dot(
			OutdoorLight.light_direction(hour)) < -0.99,
			"A les %.2f la llum ha d'apuntar al contrari del sol" % hour)


func test_open_air_scenes_are_marked() -> void:
	for id in OPEN_AIR_SCENES:
		assert_contains(FileAccess.get_file_as_string("res://scenes/%s.tscn" % id),
			"open_air = true", "%s ha de ser a l'aire lliure" % id)
	for id in ["main", "game", "ajuntament"]:
		assert_false(FileAccess.get_file_as_string("res://scenes/%s.tscn" % id)
			.contains("open_air = true"), "%s és un interior" % id)


func test_sky_does_not_rebuild_every_reflection_each_frame() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := Node3D.new()
	track(root)
	var world_env := WorldEnvironment.new()
	world_env.environment = Environment.new()
	world_env.environment.sky = SkyLibrary.get_sky("dusk")
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	root.add_child(sun)
	var weather := SkyWeather.new()
	weather.open_air = true
	root.add_child(weather)
	tree.root.add_child(root)
	assert_eq(world_env.environment.sky.process_mode, Sky.PROCESS_MODE_INCREMENTAL,
		"El cel animat no pot anar en mode de qualitat: costa 12 ms per fotograma")
	assert_true(sun.has_meta(GameSettings.OPEN_AIR_META), "El sol d'exterior ha de quedar marcat")
	var mat: ShaderMaterial = weather.sky_material()
	for param in ["panorama_dusk", "dusk_factor", "sun_direction", "ground_color"]:
		assert_true(mat.get_shader_parameter(param) != null, "Falta '%s' al cel" % param)


func test_storm_covers_the_sky() -> void:
	var code := FileAccess.get_file_as_string(SKY_SHADER)
	var threshold := code.get_slice("STORM_CLOUD_THRESHOLD = ", 1).get_slice(";", 0).to_float()
	assert_true(threshold < 0.2, "Amb tempesta el llindar dels núvols ha de ser baix: %.2f" % threshold)


func test_interior_fill_lights_get_a_real_falloff_once() -> void:
	var root := Node3D.new()
	track(root)
	var fill := _omni(root, 19.0, false)
	var small := _omni(root, 6.0, false)
	var shadowed := _omni(root, 19.0, true)
	assert_eq(InteriorLight.apply(root), 1, "Només ha de canviar el llum de farciment")
	var energy := fill.light_energy
	assert_true(is_equal_approx(fill.omni_attenuation, InteriorLight.FILL_ATTENUATION))
	assert_eq(small.omni_attenuation, 1.0, "Els llums petits no s'han de tocar")
	assert_eq(shadowed.omni_attenuation, 1.0, "Els llums amb ombra no s'han de tocar")
	assert_eq(InteriorLight.apply(root), 0, "Canviar de qualitat no ho pot aplicar dos cops")
	assert_eq(fill.light_energy, energy)


func test_dark_interiors_have_a_light_at_every_visible_lamp() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var embassy: Node3D = load("res://scripts/caos_embajada_world.gd").new()
	track(embassy)
	tree.root.add_child(embassy)
	assert_eq(embassy.find_children("LlumColumnaEmbajada*", "OmniLight3D", true, false).size()
		+ embassy.find_children("@OmniLight3D*", "OmniLight3D", true, false).filter(
			func(l: OmniLight3D) -> bool: return is_equal_approx(l.position.y, embassy.COLUMN_LANTERN_Y)).size(),
		embassy.COLUMNS.size(), "Cada llanterna de columna ha de fer llum")
	for mesh in embassy.find_child("AranyaEmbajadaA", true, false).find_children(
			"*", "GeometryInstance3D", true, false):
		assert_eq(mesh.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
			"L'aranya no pot tapar la seva pròpia llum")
	var warehouse: Node3D = load("res://scripts/caos_almacen_world.gd").new()
	track(warehouse)
	tree.root.add_child(warehouse)
	for light in warehouse._flicker_lights:
		assert_eq(light.base_energy, warehouse.LAMP_ENERGY,
			"El parpelleig ha de partir de la força nova del llum")


func _omni(parent: Node, distance: float, shadow: bool) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.omni_range = distance
	light.omni_attenuation = 1.0
	light.shadow_enabled = shadow
	parent.add_child(light)
	return light


## Cinc fluorescents seguits, triplicats per `InteriorLight`, cremaven el
## passadís d'urgències (sumaven 23): tots plegats no poden passar d'aquí.
const MAX_CORRIDOR_ENERGY := 8.0


func test_hospital_corridor_lamps_do_not_burn_out() -> void:
	var world := Node3D.new()
	track(world)
	var shell := HospitalShell.new(world, [], [])
	shell.build_lights()
	var corridor: Array[float] = []
	for node in world.find_children("*", "OmniLight3D", true, false):
		var lamp := node as OmniLight3D
		if absf(lamp.position.x) < HospitalFinishes.CORRIDOR_HALF and lamp.omni_range == 19.0:
			corridor.append(lamp.light_energy)
	assert_eq(corridor.size(), 5, "El passadís té cinc fluorescents")
	var total := 0.0
	for energy in corridor:
		total += energy
	assert_true(total <= MAX_CORRIDOR_ENERGY, "Massa llum al passadís: %.1f" % total)


## L'església és en penombra: l'altar ha de manar sobre els llums que omplen la nau.
func test_church_altar_outshines_the_nave() -> void:
	var world := Node3D.new()
	track(world)
	(Engine.get_main_loop() as SceneTree).root.add_child(world)
	var shell = load("res://scripts/church_shell.gd").new(world, [], [])
	shell.build_lights()
	InteriorLight.apply(world)
	var nave := 0.0
	var altar := 0.0
	for node in world.find_children("*", "Light3D", true, false):
		var light := node as Light3D
		if light is OmniLight3D and (light as OmniLight3D).omni_range >= InteriorLight.FILL_MIN_RANGE:
			nave = maxf(nave, light.light_energy)
		elif light is SpotLight3D and light.shadow_enabled:
			altar = light.light_energy
	assert_gt(nave, 0.0, "La nau ha de tenir llums penjats")
	assert_gt(altar, nave * 2.0, "L'altar ha de destacar sobre la nau")
