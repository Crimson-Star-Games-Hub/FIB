extends SceneTree
## Icones de l'inventari per a tota la roba i l'equipament, fetes amb els models
## del joc (`assets/Icons/equipament/<id>.png`, fons transparent).
##
##   godot --path fib --resolution 320x180 --script res://tools/equipment_icons.gd -- \
##       --sortida=<carpeta> [--ids=armilla_antibales,gavardina]
##
## Després cal reimportar el projecte.

const RENDER := 512
const ICON := 160
## Marge al voltant de la peça.
const MARGIN := 1.10
const WIDE := 2.6
const CENTER := Vector3(0.0, 0.95, 0.0)
const VIEW_DIR := Vector3(0.42, 0.16, 1.0)
const SETTLE_FRAMES := 5

var _out := "user://"
var _only: PackedStringArray = []
var _view: SubViewport
var _camera: Camera3D


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--sortida="):
			_out = arg.trim_prefix("--sortida=")
		elif arg.begins_with("--ids="):
			_only = arg.trim_prefix("--ids=").split(",")
	_run.call_deferred()


func _run() -> void:
	var settings := root.get_node("GameSettings")
	settings.auto_save = false
	settings.retro_filter = false
	settings.set_quality_preset(2)
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.transparent_bg = true
	_view.msaa_3d = Viewport.MSAA_4X
	_view.size = Vector2i(RENDER, RENDER)
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_view)
	_build_light()
	_camera = Camera3D.new()
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_view.add_child(_camera)
	_camera.make_current()
	for id: StringName in ClothingLibrary.item_ids() + GearLibrary.ITEMS.keys():
		if _only.is_empty() or _only.has(String(id)):
			await _icon(id)
	quit()


func _icon(id: StringName) -> void:
	var slot := String(ItemDB.by_id(id).effective_slot())
	var character := ModularCharacter.new()
	_view.add_child(character)
	character.setup({"gender": &"home", slot: id})
	character.set_animator(load("res://scripts/character_animator.gd").new())
	# Només la peça: el cos amagat i la llum sola.
	(character.get_child(0) as Node3D).visible = false
	var wide := await _shoot(CENTER, WIDE)
	var box := wide.get_used_rect()
	if box.has_area():
		var mid := Vector2(box.get_center()) / RENDER - Vector2(0.5, 0.5)
		var aim := CENTER + (_camera.global_basis.x * mid.x - _camera.global_basis.y * mid.y) * WIDE
		var image := await _shoot(aim, WIDE * maxf(box.size.x, box.size.y) / RENDER * MARGIN)
		image.resize(ICON, ICON, Image.INTERPOLATE_LANCZOS)
		image.save_png("%s/%s.png" % [_out, id])
	character.queue_free()
	await process_frame


func _shoot(aim: Vector3, span: float) -> Image:
	_camera.size = span
	_camera.look_at_from_position(aim + VIEW_DIR.normalized() * 4.0, aim)
	for f in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	var image := _view.get_texture().get_image()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _build_light() -> void:
	var gradient := ProceduralSkyMaterial.new()
	gradient.sky_top_color = Color(0.55, 0.58, 0.62)
	gradient.sky_horizon_color = Color(0.72, 0.68, 0.62)
	gradient.ground_bottom_color = Color(0.22, 0.19, 0.16)
	var sky := Sky.new()
	sky.sky_material = gradient
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ambient_light_energy = 1.5
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	var we := WorldEnvironment.new()
	we.environment = env
	_view.add_child(we)
	for spec: Array in [[Vector3(-35, -35, 0), Color(1.0, 0.92, 0.80), 3.0], [Vector3(-20, 140, 0), Color(1.0, 0.82, 0.60), 2.4]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = spec[0]
		light.light_color = spec[1]
		light.light_energy = spec[2]
		_view.add_child(light)
