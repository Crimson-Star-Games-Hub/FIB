extends SceneTree
## Fulls de mostra del kit de reserva amb els materials reals del joc: una foto
## de cada peça, enquadrada sola, muntades de 5 en 5.
##
##   godot --path fib --resolution 480x400 --script res://tools/reserva_showroom.gd \
##     -- --sortida=C:/captures --tria=vehicles,RV_ButaneOrange [--angle=30] [--files=4]

const ROOT := "res://assets/models/reserva/"
const COLUMNS := 5
const FRAMES_PER_SHOT := 3

## Es carreguen en marxa: en compilar aquest fitxer encara no hi ha els autoloads.
var _assets: GDScript
var _mansion: GDScript
var _camera: Camera3D
var _floor: MeshInstance3D


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.get_node("GameSettings").auto_save = false
	var out_dir := _arg("sortida", "")
	var rows := int(_arg("files", "4"))
	_assets = load("res://scripts/reserva_assets.gd")
	_mansion = load("res://scripts/mansion_assets.gd")
	_stage()
	for word in _arg("tria", "").split(",", false):
		var ids: PackedStringArray = PackedStringArray([word]) if _assets.catalog().has(word) else _pieces(word)
		var shots: Array[Image] = []
		for i in ids.size():
			shots.append(await _shoot(ids[i], float(_arg("angle", "30"))))
			if shots.size() == COLUMNS * rows or i == ids.size() - 1:
				var sheet := i / (COLUMNS * rows)
				var path := "%s/godot_%s_%d.jpg" % [out_dir, word, sheet]
				_join(shots).save_jpg(path, 0.88)
				print("FULL %s: %s" % [path, " ".join(ids.slice(sheet * COLUMNS * rows, i + 1))])
				shots.clear()
	quit(0)


func _shoot(id: String, angle: float) -> Image:
	var inst: Node3D = _assets.make(id)
	if inst == null:
		return Image.create(480, 400, false, Image.FORMAT_RGB8)
	root.add_child(inst)
	var box: AABB = _mansion.local_aabb(inst)
	var mid := box.get_center()
	var radius := maxf(box.size.length() * 0.5, 0.02)
	_floor.position = Vector3(mid.x, box.position.y - 0.002, mid.z)
	# Els vehicles tenen el davant cap a -Z; la resta de peces, cap a +Z.
	var yaw := deg_to_rad(angle + (180.0 if String(_assets.catalog()[id].familia).begins_with("vehicles") else 0.0))
	var dir := Vector3(sin(yaw), 0.42, cos(yaw)).normalized()
	_camera.position = mid + dir * radius * 3.3
	_camera.near = maxf(radius * 0.05, 0.005)
	_camera.look_at(mid)
	for i in FRAMES_PER_SHOT:
		await process_frame
	await RenderingServer.frame_post_draw
	var shot := root.get_texture().get_image()
	shot.convert(Image.FORMAT_RGB8)
	inst.free()
	return shot


func _join(shots: Array[Image]) -> Image:
	var size := shots[0].get_size()
	var cols := mini(COLUMNS, shots.size())
	var sheet := Image.create(size.x * cols, size.y * ceili(float(shots.size()) / cols), false, Image.FORMAT_RGB8)
	for i in shots.size():
		sheet.blit_rect(shots[i], Rect2i(Vector2i.ZERO, size), Vector2i(i % cols, i / cols) * size)
	return sheet


func _stage() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.36, 0.38, 0.41)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.83, 0.92)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ssao_enabled = true
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	root.add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 38, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 60.0
	root.add_child(sun)
	_floor = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	_floor.mesh = plane
	_floor.material_override = PbrMaterialLibrary.make(&"concrete")
	root.add_child(_floor)
	_camera = Camera3D.new()
	_camera.fov = 38.0
	_camera.far = 400.0
	root.add_child(_camera)
	_camera.make_current()


func _arg(key: String, fallback: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return fallback


## Una peça pel nom, una família sencera o les peces amb aquesta etiqueta.
func _pieces(word: String) -> PackedStringArray:
	if _assets.catalog().has(word):
		return PackedStringArray([word])
	var ids: PackedStringArray = _assets.find(word)
	if not _assets.families().has(word):
		return ids
	return PackedStringArray(Array(ids).filter(func(id: String) -> bool: return _assets.catalog()[id].familia == word))
