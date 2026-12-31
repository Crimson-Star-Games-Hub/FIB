class_name MenuBackdrop
extends Node3D
## Escena 3D en viu darrere del menú principal: el vestíbul de la mansió de la
## introducció un segle i mig després, a les fosques, amb la lluna entrant pel
## finestral i una aranya caiguda.
##
## Fa servir els models i els acabats de la mansió, sense col·lisions ni NPCs.
## Els fitxers es carreguen en un altre fil perquè el menú respongui de seguida;
## `ready_to_show` avisa quan ja es pot descobrir.

signal ready_to_show

const SHELL: Array[String] = ["shell_hall", "shell_stairs", "shell_gallery"]
const PROPS: Array[String] = ["monument", "column", "chandelier", "candelabra", "planter"]
const COLUMNS := [
	Vector3(-11, 0, 0.5), Vector3(11, 0, 0.5), Vector3(-11, 0, 17.5), Vector3(11, 0, 17.5),
	Vector3(-6, 0, 20.2), Vector3(6, 0, 20.2),
]
const FIRST_FLOOR := 7.0
const CEILING := 13.0

const CAMERA_POS := Vector3(-2.3, 1.65, 24.3)
const CAMERA_TARGET := Vector3(-5.0, 3.9, 0.0)
const CAMERA_FOV := 56.0
## Balanceig lent i desplaçament amb el ratolí (metres).
const DRIFT := Vector3(0.22, 0.06, 0.0)
const DRIFT_SPEED := 0.11
const PARALLAX := Vector2(0.32, 0.14)
const PARALLAX_SPEED := 2.2

const MOON_COLOR := Color(0.74, 0.83, 1.0)
const CANDLE_COLOR := Color(1.0, 0.62, 0.28)
const FLICKER := preload("res://scripts/flickering_omni.gd")
const POST_PROCESS := preload("res://scenes/post_process.tscn")

var _pending: Array[String] = []
var _camera: Camera3D
var _time := 0.0
var _look := Vector2.ZERO
var _built := false


func _ready() -> void:
	name = "Vestibul"
	for alias in SHELL + PROPS:
		_request(MansionAssets.path_for(alias))


func _request(path: String) -> void:
	if ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path) == OK:
		_pending.append(path)


func _process(delta: float) -> void:
	if not _built:
		_wait_for_models()
		return
	_time += delta
	_move_camera(delta)


func _wait_for_models() -> void:
	for path in _pending:
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
	build()


## Munta el vestíbul. Les proves el criden directament, sense esperar el fil.
func build() -> void:
	if _built:
		return
	_built = true
	# Es recullen aquí perquè `MansionAssets` els trobi ja a la memòria.
	var loaded: Array[Resource] = []
	for path in _pending:
		loaded.append(ResourceLoader.load_threaded_get(path))
	_pending.clear()
	_build_shell()
	_build_props()
	_build_lights()
	_build_camera()
	add_child(POST_PROCESS.instantiate())
	GameSettings.apply_quality_to_scene(self)
	# Dos fotogrames perquè els shaders ja estiguin compilats en descobrir-lo.
	if is_inside_tree():
		await get_tree().process_frame
		await get_tree().process_frame
	ready_to_show.emit()


func _build_shell() -> void:
	for alias in SHELL:
		var piece := MansionAssets.spawn(self, alias, Vector3.ZERO)
		if piece != null:
			MansionFinishes.apply(piece)
	CasaRasoFinishes.pave(self, -13.5, 13.5, -4.5, 21.5, 0.0, MansionFinishes.marble(
		Rect2(-13.5, -4.5, 27, 26), 1.7, 0.9, Vector3(0, 9, 7.4), {"gloss": 0.5}))
	CasaRasoFinishes.pave(self, -13.5, 13.5, 21.5, 27.5, 0.0, MansionFinishes.marble(
		Rect2(-13.5, 21.5, 27, 6), 1.2, 0.5, Vector3.ZERO, {"gloss": 0.5}))


func _build_props() -> void:
	MansionAssets.spawn(self, "monument", Vector3(0, 0, 9))
	for pos: Vector3 in COLUMNS:
		MansionAssets.spawn(self, "column", pos)
	MansionAssets.spawn(self, "chandelier", Vector3(6, CEILING, 6))
	# L'altra aranya ha caigut: queda tombada sobre els vidres i la runa.
	var fallen := MansionAssets.spawn(self, "chandelier", Vector3(-6.1, 2.05, 9.4), 24.0)
	if fallen != null:
		fallen.rotation_degrees.z = 63.0
	RasoAssets.spawn(self, "rubble_chunks", Vector3(-6.6, 0, 9.0), 30.0)
	RasoAssets.spawn(self, "rubble_chunks", Vector3(8.4, 0, 12.0), 140.0)
	RasoAssets.spawn(self, "rubble", Vector3(-10.4, 0, 5.4), 80.0, 0.7)
	for spot in [[-4.2, 13.6, 20.0], [3.4, 14.8, 200.0], [-8.8, 14.4, 90.0], [6.6, 9.6, 310.0]]:
		HeroExtraAssets.spawn(self, "paper_scatter", Vector3(spot[0], 0.004, spot[1]), spot[2])
	for spot in [[-10.9, 11.2, 0.0, 1.0], [-7.6, 7.6, 70.0, 0.8], [9.6, 10.6, 140.0, 1.1], [-3.0, 5.0, 200.0, 0.7]]:
		HeroExtraAssets.spawn(self, "weeds", Vector3(spot[0], 0, spot[1]), spot[2], spot[3])


func _build_lights() -> void:
	_put_out_lamps()
	_build_window_mask()
	var moon := SpotLight3D.new()
	moon.name = "Lluna"
	moon.light_color = MOON_COLOR
	moon.light_energy = 26.0
	moon.light_volumetric_fog_energy = 1.7
	moon.spot_range = 62.0
	moon.spot_angle = 16.0
	moon.spot_attenuation = 0.4
	moon.shadow_enabled = true
	moon.shadow_blur = 1.4
	add_child(moon)
	moon.look_at_from_position(Vector3(8, 20.2, 52), Vector3(-1.5, 2.35, 6))
	# Resplendor freda que torna del terra il·luminat.
	_glow(Vector3(-3, 5.5, 4), MOON_COLOR, 0.8, 17.0)
	# Algú hi ha encès espelmes fa poc, al peu del monument.
	for spot in [Vector3(-2.35, 0.62, 11.3), Vector3(2.3, 0.62, 11.2)]:
		MansionAssets.spawn(self, "candelabra", spot)
		_candle(spot + Vector3(0, 0.62, 0.1), 2.3, 8.5)
	_candle(Vector3(0, 8.6, -5.2), 1.6, 9.0)

	var dust := AmbientLife.new()
	add_child(dust)
	dust._soft_tex = dust._make_soft_texture()
	dust._add_dust(Vector3(-2.5, 3.2, 14.5), Vector3(4.0, 2.6, 4.0), AmbientLife.MAX_DUST_AMOUNT)

	var world := WorldEnvironment.new()
	world.name = "WorldEnvironment"
	world.environment = _environment()
	add_child(world)


## Fa un segle i mig que no hi ha corrent: s'apaga tot el vidre que emetia llum,
## menys les flames dels canelobres (que es posen després).
func _put_out_lamps() -> void:
	var dark := {}
	for node in find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		for i in mesh.mesh.get_surface_count() if mesh.mesh != null else 0:
			var lit := mesh.get_active_material(i) as BaseMaterial3D
			if lit == null or not lit.emission_enabled:
				continue
			if not dark.has(lit):
				var off := lit.duplicate() as BaseMaterial3D
				off.emission_enabled = false
				off.albedo_color = lit.albedo_color.darkened(0.35)
				dark[lit] = off
			mesh.set_surface_override_material(i, dark[lit])


## El mur sud amb el finestral, només com a ombra: és el que retalla la lluna.
func _build_window_mask() -> void:
	var z := 28.2
	for piece in [
		# Mur per sota, per sobre i als costats de l'obertura de 16 × 4 m.
		[Vector3(0, 3.5, z), Vector3(60, 9, 0.6)], [Vector3(0, 20, z), Vector3(60, 16, 0.6)],
		[Vector3(-19, 10, z), Vector3(22, 6, 0.6)], [Vector3(19, 10, z), Vector3(22, 6, 0.6)],
		# Muntants i travesser.
		[Vector3(-3.84, 10, z), Vector3(0.22, 4, 0.2)], [Vector3(0, 10, z), Vector3(0.4, 4, 0.2)],
		[Vector3(3.84, 10, z), Vector3(0.22, 4, 0.2)], [Vector3(0, 10.5, z), Vector3(16, 0.24, 0.2)],
	]:
		var shape := BoxMesh.new()
		shape.size = piece[1]
		var mask := MeshInstance3D.new()
		mask.mesh = shape
		mask.position = piece[0]
		mask.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		add_child(mask)


func _glow(pos: Vector3, color: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.light_specular = 0.0
	light.light_volumetric_fog_energy = 0.0
	add_child(light)


func _candle(pos: Vector3, energy: float, reach: float) -> void:
	var light: OmniLight3D = FLICKER.new()
	light.position = pos
	light.light_color = CANDLE_COLOR
	light.set("base_energy", energy)
	light.set("deep_cuts", false)
	light.set("min_factor", 0.72)
	light.omni_range = reach
	light.omni_attenuation = 1.3
	add_child(light)


func _environment() -> Environment:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.03, 0.05)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.36, 0.44, 0.62)
	env.ambient_light_energy = 0.16
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.1
	env.tonemap_white = 6.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.94
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.1
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.6
	env.ssr_enabled = true
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.058, 0.075)
	env.fog_density = 0.006
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.011
	env.volumetric_fog_albedo = Color(0.72, 0.78, 0.9)
	env.volumetric_fog_length = 42.0
	return env


func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.fov = CAMERA_FOV
	_camera.far = 90.0
	add_child(_camera)
	_camera.look_at_from_position(CAMERA_POS, CAMERA_TARGET)
	_camera.make_current()


func _move_camera(delta: float) -> void:
	if GameSettings.access[&"reduced_motion"]:
		_camera.position = CAMERA_POS
		return
	var viewport := get_viewport()
	var half := viewport.get_visible_rect().size * 0.5
	var mouse := ((viewport.get_mouse_position() - half) / half).clampf(-1.0, 1.0)
	_look = _look.lerp(mouse, 1.0 - exp(-PARALLAX_SPEED * delta))
	var sway := Vector3(sin(_time * TAU * DRIFT_SPEED), sin(_time * TAU * DRIFT_SPEED * 0.63), 0.0) * DRIFT
	_camera.look_at_from_position(
		CAMERA_POS + sway + Vector3(_look.x * PARALLAX.x, -_look.y * PARALLAX.y, 0.0), CAMERA_TARGET)
