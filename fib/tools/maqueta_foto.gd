extends SceneTree
## Captures d'una maqueta: les `VISTES` de la seva taula i una planta vista de dalt.
##   godot --path fib --resolution 1600x900 --script res://tools/maqueta_foto.gd \
##     -- --ciutat=granada --sortida=C:/captures [--vistes=1_arribada,planta] [--hora=21]
## Per provar un punt de vista sense tocar la taula: --lliure=camX,camY,camZ,miraX,miraY,miraZ
## També escriu triangles i crides de dibuix de cada vista. Cal una finestra (no --headless).

const FOV := 68.0
const WARM_FRAMES := 45
const SETTLE_FRAMES := 14

var _args := {}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var bits := arg.trim_prefix("--").split("=", true, 1)
		_args[bits[0]] = bits[1] if bits.size() > 1 else "1"
	_run.call_deferred()


func _run() -> void:
	var settings := root.get_node("GameSettings")
	settings.auto_save = false
	settings.retro_filter = false
	var city := String(_args.get("ciutat", "granada"))
	var out := String(_args.get("sortida", "user://maquetes"))
	DirAccess.make_dir_recursive_absolute(out)
	var scene := (load("res://scenes/maquetes/%s.tscn" % city) as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene
	var world := scene.get_node("World")
	scene.get_node("HUD").visible = false
	var player := scene.get_node("Player")
	player.process_mode = Node.PROCESS_MODE_DISABLED
	player.visible = false
	for child in player.find_children("*", "CanvasLayer", true, false):
		child.visible = false
	for child in player.find_children("*", "Light3D", true, false):
		child.visible = false
	var hour: float = float(_args.get("hora", world.call("taula", "HORA", 17.0)))
	var clock := root.get_node("DayNight")
	var cam := Camera3D.new()
	cam.fov = FOV
	cam.far = 900.0
	scene.add_child(cam)
	cam.make_current()
	for i in WARM_FRAMES:
		clock.set("time_of_day", hour)
		await process_frame
	var views: Dictionary = (world.call("taula", "VISTES", {}) as Dictionary).duplicate()
	views["planta"] = []
	if _args.has("lliure"):
		views = {"lliure": Array(String(_args["lliure"]).split(",")).map(func(t: String) -> float: return float(t))}
	var wanted := String(_args.get("vistes", "")).split(",", false)
	for key: String in views:
		if not wanted.is_empty() and not wanted.has(key):
			continue
		var v: Array = views[key]
		if v.is_empty():
			var lim: Array = world.call("taula", "LIMITS", [50.0, -50.0, 50.0])
			cam.projection = Camera3D.PROJECTION_ORTHOGONAL
			cam.size = maxf(lim[2] - lim[1], lim[0] * 2.0 * 9.0 / 16.0) + 8.0
			cam.global_position = Vector3(0, 160, (lim[1] + lim[2]) * 0.5)
			cam.rotation_degrees = Vector3(-90, 0, 0)
			(scene.get_node("WorldEnvironment") as WorldEnvironment).environment.fog_enabled = false
			(scene.get_node("WorldEnvironment") as WorldEnvironment).environment.volumetric_fog_enabled = false
		else:
			cam.look_at_from_position(Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5]))
		for i in SETTLE_FRAMES:
			clock.set("time_of_day", hour)
			await process_frame
		root.get_texture().get_image().save_png(out.path_join(city + "_" + key + ".png"))
		print("%s: %d triangles, %d crides" % [key, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	quit(0)
