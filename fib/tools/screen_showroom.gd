extends SceneTree
## Fotografia cada model amb pantalla (`AnimatedScreens.SCREENS`) en dos moments, per
## comprovar que la imatge es mou, cap a on mira i com encaixa al seu marc.
##
##   godot --path fib --resolution 640x480 --script res://tools/screen_showroom.gd \
##     -- --sortida=C:/captures [--tria=BH_WallTV,RB_MotelTV]

const COLUMNS := 4
## Segons entre les dues fotos de cada model.
const PAUSE := 0.35
const MARGIN := 1.25
const KIT_FOLDERS := ["ajuntament_brutalist", "bunker_brutalist", "hospital_brutalist", "raso_brutalist", "hero_extra"]

var _camera: Camera3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSettings").auto_save = false
	# Es carrega en marxa: en compilar aquest fitxer encara no hi ha els autoloads.
	var screens: GDScript = load("res://scripts/animated_screens.gd")
	_stage()
	var picked := _arg("tria", ",".join(screens.SCREENS.keys())).split(",", false)
	var shots: Array[Image] = []
	for id in picked:
		var inst := _make(id)
		root.add_child(inst)
		if screens.attach(inst) == 0:
			push_warning("%s no té cap pantalla" % id)
		for face: MeshInstance3D in inst.find_children(screens.NODE_NAME + "*", "MeshInstance3D", true, false):
			_frame(face)
			for i in 2:
				await create_timer(PAUSE).timeout
				await RenderingServer.frame_post_draw
				var shot := root.get_texture().get_image()
				shot.convert(Image.FORMAT_RGB8)
				shots.append(shot)
		inst.free()
		print("FOTO %s" % id)
	_join(shots).save_jpg(_arg("sortida", "user://") + "/pantalles.jpg", 0.9)
	quit(0)


func _make(id: String) -> Node3D:
	if id.begins_with("RV_"):
		var inst: Node3D = load("res://scripts/reserva_assets.gd").make(id)
		for old in inst.find_children("Pantalla*", "MeshInstance3D", true, false):
			old.free()
		return inst
	for folder: String in KIT_FOLDERS:
		var path := "res://assets/models/%s/%s.glb" % [folder, id]
		if ResourceLoader.exists(path):
			var inst := (load(path) as PackedScene).instantiate() as Node3D
			load("res://scripts/brutalist_assets.gd").apply_brutalist_materials(inst)
			return inst
	return Node3D.new()


## Enquadra la pantalla de cara, una mica de costat perquè se'n vegi el relleu.
func _frame(face: MeshInstance3D) -> void:
	var box := face.global_transform * face.mesh.get_aabb()
	var normal: Vector3 = face.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL][0]
	var facing := (face.global_basis * normal).normalized()
	var side := facing.rotated(Vector3.UP, 0.32)
	var reach := maxf(box.size.length(), 0.05) * MARGIN
	_camera.near = reach * 0.05
	_camera.position = box.get_center() + (side + Vector3.UP * 0.12).normalized() * reach * 1.3
	_camera.look_at(box.get_center())


func _join(shots: Array[Image]) -> Image:
	var size := shots[0].get_size()
	var sheet := Image.create(size.x * COLUMNS, size.y * ceili(float(shots.size()) / COLUMNS), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, size), Vector2i(i % COLUMNS, i / COLUMNS) * size)
	return sheet


func _stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.10, 0.11, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.83, 0.92)
	env.ambient_light_energy = 0.30
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.glow_enabled = true
	env.glow_intensity = 0.4
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.05
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 38, 0)
	sun.light_energy = 0.5
	root.add_child(sun)
	_camera = Camera3D.new()
	_camera.fov = 38.0
	root.add_child(_camera)
	_camera.make_current()


func _arg(key: String, fallback: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return fallback
