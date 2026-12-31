extends SceneTree
## Benchmark gràfic amb vistes fixes: mesura GPU, CPU de render, draw calls,
## triangles i memòria de vídeo, i pot desar-ne captures per comparar.
##
## Complementa `benchmark.gd` (headless, sense GPU). Cal executar-lo amb
## finestra i sense cap altre Godot obert, si no els temps no són comparables:
##   godot --path fib --resolution 1920x1080 --script res://tools/benchmark_gpu.gd \
##     -- --vistes=raso_placa,mansio --presets=1,2 --sortida=C:/captures
##
## No desa cap opció del jugador (`auto_save` desactivat).

## Cada vista: escena, posició de la càmera, punt on mira, FOV i hora del dia.
const VIEWS := {
	"raso_placa": ["res://scenes/raso.tscn", Vector3(-4, 2.2, -27), Vector3(0, 3.2, 4), 72.0, 17.5],
	"raso_carrer": ["res://scenes/raso.tscn", Vector3(0, 2.4, 64), Vector3(0, 3.4, -18), 72.0, 11.0],
	"raso_bosc": ["res://scenes/raso.tscn", Vector3(70, 2.2, 0), Vector3(120, 3.0, 10), 72.0, 11.0],
	"mansio": ["res://scenes/main.tscn", Vector3(0, 2.3, 24), Vector3(0, 2.8, 0), 72.0, 9.0],
	"hospital": ["res://scenes/game.tscn", Vector3(0, 2.2, 25), Vector3(0, 2.0, -18), 72.0, 10.0],
	"esglesia": ["res://scenes/esglesia.tscn", Vector3(0, 1.9, 13), Vector3(0, 2.4, -10), 74.0, 9.0],
	"ajuntament": ["res://scenes/ajuntament.tscn", Vector3(0, 1.7, 8), Vector3(0, 1.6, -6), 72.0, 10.0],
	"conserves": ["res://scenes/fabrica_conserves.tscn", Vector3(-13, 2, 8.5), Vector3(6, 2, -3), 72.0, 10.0],
	"hierros": ["res://scenes/fabrica_hierros.tscn", Vector3(-3, 1.8, -3.5), Vector3(10, 2, 5), 72.0, 10.0],
	"textiles": ["res://scenes/fabrica_textiles.tscn", Vector3(0, 1.7, 0), Vector3(-9, 1, 4), 72.0, 10.0],
	"catacumbes": ["res://scenes/catacumbes.tscn", Vector3(0, 1.8, 0), Vector3(0, 1.6, -10), 72.0, 10.0],
	"camp": ["res://scenes/camp_vandals.tscn", Vector3(0, 2.0, 20), Vector3(0, 2.0, -10), 72.0, 11.0],
	"motel": ["res://scenes/motel.tscn", Vector3(-7, 1.7, 7), Vector3(-15, 1.2, 0), 72.0, 10.0],
	"mercat": ["res://scenes/raso.tscn", Vector3(30, 1.7, 30), Vector3(46, 1.6, 40), 72.0, 11.0],
	"platja": ["res://scenes/platja_naufragi.tscn", Vector3(-2, 2.2, 10), Vector3(16, 4.5, -14), 76.0, 17.5],
	"ensanche": ["res://scenes/caos_ensanche.tscn", Vector3(-37.5, 1.9, 0), Vector3(10, 4.0, 0), 72.0, 11.0],
	"ensanche_placa": ["res://scenes/caos_ensanche.tscn", Vector3(-14, 1.9, 13), Vector3(20, 9.0, -6), 76.0, 11.0],
	"ensanche_colonia": ["res://scenes/caos_ensanche.tscn", Vector3(-8, 1.9, -24.5), Vector3(-40, 7.0, -26), 76.0, 11.0],
	"ensanche_sud": ["res://scenes/caos_ensanche.tscn", Vector3(0, 1.9, 36), Vector3(2, 9.0, -10), 76.0, 11.0],
	"coso": ["res://scenes/caos_coso.tscn", Vector3(0, 3.0, 9), Vector3(0, 0.5, -4), 72.0, 11.0],
	"arrabal": ["res://scenes/caos_arrabal.tscn", Vector3(0, 1.9, 40.5), Vector3(-2, 7.0, -10), 72.0, 11.0],
	"arrabal_mercat": ["res://scenes/caos_arrabal.tscn", Vector3(4, 1.9, -8), Vector3(-34, 8.0, 10), 76.0, 11.0],
	"arrabal_pati": ["res://scenes/caos_arrabal.tscn", Vector3(20, 1.9, 22), Vector3(40, 10.0, -8), 76.0, 11.0],
	"casco": ["res://scenes/caos_casco.tscn", Vector3(0, 1.9, 86), Vector3(-3, 12.0, 0), 72.0, 11.0],
	"casco_riu": ["res://scenes/caos_casco.tscn", Vector3(-24, 1.9, 80.5), Vector3(6, 2.0, 52), 76.0, 11.0],
	"casco_mayor": ["res://scenes/caos_casco.tscn", Vector3(0.5, 1.9, 38), Vector3(-2, 9.0, 0), 72.0, 11.0],
	"casco_placa": ["res://scenes/caos_casco.tscn", Vector3(7, 1.9, 11), Vector3(-9, 13.0, -28), 82.0, 11.0],
	"casco_coso": ["res://scenes/caos_casco.tscn", Vector3(4, 1.9, -5), Vector3(30, 5.0, -12), 76.0, 11.0],
	"estacion": ["res://scenes/caos_estacion.tscn", Vector3(0, 1.9, -38), Vector3(0, 7.0, -20), 76.0, 11.0],
	"estacion_sud": ["res://scenes/caos_estacion.tscn", Vector3(6, 1.9, 8), Vector3(-4, 6.0, 60), 76.0, 11.0],
	"estacion_vies": ["res://scenes/caos_estacion.tscn", Vector3(4, 1.9, 33), Vector3(-10, 9.0, 0), 76.0, 11.0],
	"granada": ["res://scenes/granada.tscn", Vector3(0, 1.9, 60), Vector3(0, 6.5, 0), 72.0, 17.4],
	"granada_avinguda": ["res://scenes/granada.tscn", Vector3(0.8, 8.1, -19.4), Vector3(-1, 9.0, -57), 72.0, 11.0],
	"granada_vela": ["res://scenes/granada.tscn", Vector3(-38, 8.1, -20), Vector3(30, 7.0, -50), 76.0, 11.0],
	"granada_vega": ["res://scenes/granada_vega.tscn", Vector3(0, 1.9, 56), Vector3(4, 4.0, -20), 72.0, 11.0],
	"granada_sacromonte": ["res://scenes/granada_sacromonte.tscn", Vector3(0, 1.9, 55), Vector3(0, 6.0, 10), 72.0, 17.4],
	"zaragoza": ["res://scenes/zaragoza.tscn", Vector3(46, 6.7, -80), Vector3(20, 14, 20), 72.0, 11.0],
	"zaragoza_plaza": ["res://scenes/zaragoza.tscn", Vector3(-22, 6.7, 60), Vector3(14, 17, 26), 72.0, 11.0],
	"zaragoza_aljaferia": ["res://scenes/zaragoza_aljaferia.tscn", Vector3(0, 1.9, 60), Vector3(0, 5, 20), 72.0, 9.5],
	"zaragoza_asamblea": ["res://scenes/zaragoza_asamblea.tscn", Vector3(0.6, 3.2, 12.6), Vector3(0, 1.8, -5), 72.0, 11.0],
	"puerto_hundido": ["res://scenes/puerto_hundido.tscn", Vector3(0, 2.3, 33), Vector3(0, 4, -40), 72.0, 9.4],
	"puerto_hundido_cauce": ["res://scenes/puerto_hundido_cauce.tscn", Vector3(0, 2.1, 58), Vector3(4, 6, -30), 72.0, 17.6],
	"puerto_hundido_dique": ["res://scenes/puerto_hundido_dique.tscn", Vector3(-10, 2.3, -20), Vector3(10, 4, 20), 72.0, 8.4],
	"puerto_hundido_llotja": ["res://scenes/puerto_hundido_llotja.tscn", Vector3(3, 2.4, 9), Vector3(-6, 3, -8), 72.0, 17.5],
	"m_zero": ["res://scenes/m_zero.tscn", Vector3(0, 1.9, 56), Vector3(0, 8, 0), 72.0, 17.7],
	"m_zero_monumental": ["res://scenes/m_zero_monumental.tscn", Vector3(0, 1.9, 56), Vector3(0, 6, 0), 72.0, 18.2],
	"m_zero_metro": ["res://scenes/m_zero_metro.tscn", Vector3(-14, 2.9, 5.6), Vector3(6, 2.4, -3), 72.0, 19.0],
	"barcelona": ["res://scenes/barcelona.tscn", Vector3(0, 1.7, 30), Vector3(0, 14, -70), 72.0, 17.2],
	"barcelona_vella": ["res://scenes/barcelona_vella.tscn", Vector3(-12, 1.9, 28), Vector3(14, 5, -4), 72.0, 16.6],
	"barcelona_port": ["res://scenes/barcelona_port.tscn", Vector3(0, 1.9, -60), Vector3(0, 8, 0), 72.0, 18.4],
	"barcelona_montjuic": ["res://scenes/barcelona_montjuic.tscn", Vector3(0, 1.9, 58), Vector3(0, 6, 0), 72.0, 9.0],
	"barcelona_metro": ["res://scenes/barcelona_metro.tscn", Vector3(49.6, 2.8, 44), Vector3(58, 2.0, 62), 72.0, 19.0],
	"clavegueram": ["res://scenes/clavegueram.tscn", Vector3(0, 1.8, 27), Vector3(0, 1.6, 4), 72.0, 9.0],
}
const LOAD_FRAMES := 10
const NEIGHBOUR_MS := 12000
const WARMUP_SECONDS := 1.5
const SAMPLE_SECONDS := 1.5
const MIN_SAMPLES := 12
const CAMERA_FAR := 400.0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var views: PackedStringArray = _arg("vistes", ",".join(VIEWS.keys())).split(",", false)
	var presets: PackedStringArray = _arg("presets", "1,2").split(",", false)
	var out_dir := _arg("sortida", "")
	var gs := root.get_node("GameSettings")
	gs.auto_save = false
	gs.retro_filter = false
	await _frames(2)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var rid := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(rid, true)
	print("[gpu] %s · %s · %s" % [RenderingServer.get_video_adapter_name(),
		RenderingServer.get_current_rendering_driver_name(), root.size])
	var loaded := ""
	var world: Node = null
	for id in views:
		if not VIEWS.has(id):
			printerr("[gpu] Vista desconeguda: ", id)
			continue
		var view: Array = VIEWS[id]
		if view[0] != loaded:
			if world != null:
				world.queue_free()
				await _frames(3)
			var start := Time.get_ticks_msec()
			world = (load(view[0]) as PackedScene).instantiate()
			root.add_child(world)
			current_scene = world
			await _frames(LOAD_FRAMES)
			print("[gpu] %s carregada en %d ms" % [view[0].get_file(), Time.get_ticks_msec() - start])
			loaded = view[0]
			_hide_interface(world)
			await _wait_neighbour()
		var clock := root.get_node_or_null("DayNight")
		if clock != null and clock.has_method("set_time"):
			clock.call("set_time", float(view[4]))
		var camera := Camera3D.new()
		root.add_child(camera)
		camera.fov = view[3]
		camera.far = CAMERA_FAR
		camera.position = view[1]
		camera.look_at(view[2])
		camera.make_current()
		for preset in presets:
			gs.set_quality_preset(int(preset))
			await create_timer(WARMUP_SECONDS).timeout
			await _sample(id, preset, rid)
			if not out_dir.is_empty():
				root.get_texture().get_image().save_png("%s/%s_p%s.png" % [out_dir, id, preset])
		camera.queue_free()
		await process_frame
	print("[gpu] FET")
	quit(0)


## El districte del costat es munta mentre es juga: aquí es mesura el lloc quan ja ha acabat.
func _wait_neighbour() -> void:
	var transit := root.get_node_or_null("DistricteTransit")
	var start := Time.get_ticks_msec()
	while transit != null and bool(transit.get("_working")) and Time.get_ticks_msec() - start < NEIGHBOUR_MS:
		await process_frame


func _sample(id: String, preset: String, rid: RID) -> void:
	var gpu: Array[float] = []
	var cpu := 0.0
	var start := Time.get_ticks_usec()
	while Time.get_ticks_usec() - start < SAMPLE_SECONDS * 1000000.0 or gpu.size() < MIN_SAMPLES:
		await process_frame
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(rid))
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(rid)
	var frame_ms := (Time.get_ticks_usec() - start) / 1000.0 / gpu.size()
	# Mediana: un pic puntual (compilació de shaders) no ha d'embrutar la mesura.
	gpu.sort()
	print("[gpu] %s p%s · %.1f FPS · %.1f ms · GPU %.1f ms · CPU %.1f ms · %d draws · %.2f Mtris · %d MB VRAM" % [
		id, preset, 1000.0 / frame_ms, frame_ms, gpu[gpu.size() / 2], cpu / gpu.size(),
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000000.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])


## Amaga HUD i jugador; conserva el post-processat, que també té cost.
func _hide_interface(world: Node) -> void:
	for child in world.get_children():
		if child is CanvasLayer and not String(child.name).begins_with("PostPro"):
			(child as CanvasLayer).visible = false
	var player := world.get_node_or_null("Player") as Node3D
	if player != null:
		player.visible = false


func _arg(key: String, fallback: String) -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--%s=" % key):
			return arg.get_slice("=", 1)
	return fallback


func _frames(count: int) -> void:
	for _i in count:
		await process_frame
