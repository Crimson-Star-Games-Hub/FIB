extends SceneTree
## Eina: captura fons reals de les escenes del joc per a la pantalla de càrrega.
##
## Ús (amb finestra, no headless):
##   godot --path fib --script res://tools/capture_backgrounds.gd -- [nom_filtre]
##
## Desa PNG a `res://assets/Backgrounds/Captures/<id>.png`. Les vistes es
## defineixen a `SHOTS` (posició d'ull, objectiu i FOV). El HUD s'amaga i es
## fa servir una càmera temporal perquè les captures surtin netes.

const OUT_DIR := "res://assets/Backgrounds/Captures"
const VIEWPORT_SIZE := Vector2i(1920, 1080)
const WARMUP_FRAMES := 8
const WARMUP_SECONDS := 0.35

## Cada vista: id, escena, ull, objectiu, fov i hora del dia (per a DayNight).
const SHOTS: Array[Dictionary] = [
	{"id": "mansion_vestibul", "scene": "res://scenes/main.tscn", "eye": Vector3(0, 2.3, 24), "target": Vector3(0, 2.8, 0), "fov": 72, "hour": 9.0},
	{"id": "mansion_ball", "scene": "res://scenes/main.tscn", "eye": Vector3(21, 2.4, 24), "target": Vector3(24, 2.6, 2), "fov": 70, "hour": 9.0},
	{"id": "hospital_passadis", "scene": "res://scenes/game.tscn", "eye": Vector3(0, 2.2, 25), "target": Vector3(0, 2.0, -18), "fov": 72, "hour": 10.0},
	{"id": "hospital_recuperacio", "scene": "res://scenes/game.tscn", "eye": Vector3(-18, 1.9, 12), "target": Vector3(-19, 1.5, -3), "fov": 72, "hour": 10.0},
	{"id": "raso_placa", "scene": "res://scenes/raso.tscn", "eye": Vector3(-4, 2.2, -27), "target": Vector3(0, 3.2, 4), "fov": 72, "hour": 17.5},
	{"id": "raso_carrer_major", "scene": "res://scenes/raso.tscn", "eye": Vector3(0, 2.4, 64), "target": Vector3(0, 3.4, -18), "fov": 72, "hour": 17.5},
	{"id": "platja_cala", "scene": "res://scenes/platja_naufragi.tscn", "eye": Vector3(-2, 2.2, 10), "target": Vector3(16, 4.5, -14), "fov": 76, "hour": 17.5},
	{"id": "platja_arena", "scene": "res://scenes/platja_naufragi.tscn", "eye": Vector3(-14, 2.2, 8), "target": Vector3(14, 3.0, -24), "fov": 76, "hour": 17.5},
	{"id": "esglesia_nau", "scene": "res://scenes/esglesia.tscn", "eye": Vector3(0, 1.9, 13), "target": Vector3(0, 2.4, -10), "fov": 74, "hour": 9.0},
	{"id": "ajuntament_vestibul", "scene": "res://scenes/ajuntament.tscn", "eye": Vector3(0, 1.9, 8.5), "target": Vector3(0, 1.8, -4), "fov": 74, "hour": 9.0},
	{"id": "motel_passadis", "scene": "res://scenes/motel.tscn", "eye": Vector3(13, 1.8, 0.4), "target": Vector3(-4, 1.6, 0.0), "fov": 72, "hour": 9.0},
	{"id": "catacumbes_galeria", "scene": "res://scenes/catacumbes.tscn", "eye": Vector3(0, 1.8, 24), "target": Vector3(0, 1.6, 2), "fov": 72, "hour": 9.0},
	{"id": "clavegueram_galeria", "scene": "res://scenes/clavegueram.tscn", "eye": Vector3(0, 1.8, 27), "target": Vector3(0, 1.6, 4), "fov": 72, "hour": 9.0},
	{"id": "bunker_control", "scene": "res://scenes/bunker.tscn", "eye": Vector3(0, 2.2, -10.5), "target": Vector3(0, 2.8, -25.4), "fov": 74, "hour": 9.0},
	{"id": "fabrica_conserves", "scene": "res://scenes/fabrica_conserves.tscn", "eye": Vector3(-11, 2.2, -4), "target": Vector3(2, 1.8, 2), "fov": 72, "hour": 9.0},
]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var only := args[0] if not args.is_empty() else ""
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	if root.size != VIEWPORT_SIZE:
		root.size = VIEWPORT_SIZE
	await process_frame
	await process_frame
	var by_scene := {}
	for shot in SHOTS:
		if only.is_empty() or String(shot["id"]).contains(only):
			var sc: String = shot["scene"]
			if not by_scene.has(sc):
				by_scene[sc] = []
			by_scene[sc].append(shot)
	var saved := 0
	for sc in by_scene:
		var scn: PackedScene = load(sc) as PackedScene
		if scn == null:
			printerr("No puc carregar ", sc)
			continue
		var inst: Node = scn.instantiate()
		root.add_child(inst)
		current_scene = inst
		for i in range(WARMUP_FRAMES):
			await process_frame
		var hud := inst.get_node_or_null("HUD")
		if hud != null and hud is CanvasLayer:
			(hud as CanvasLayer).visible = false
		# El cos del jugador en primera persona no ha de sortir a les captures.
		var player := inst.get_node_or_null("Player")
		if player is Node3D:
			(player as Node3D).visible = false
		# amaga també qualsevol altra capa d'interfície del joc
		for child in inst.get_children():
			if child is CanvasLayer and child.name != "PostProcess" and child.name != "Postprocess":
				(child as CanvasLayer).visible = false
		for shot in by_scene[sc]:
			var clock := root.get_node_or_null("DayNight")
			if clock != null and clock.has_method("set_time"):
				clock.call("set_time", float(shot.get("hour", 9.0)))
			var cam := Camera3D.new()
			root.add_child(cam)
			cam.fov = float(shot.get("fov", 72.0))
			cam.near = 0.05
			cam.far = 400.0
			cam.position = shot["eye"]
			cam.look_at(shot["target"], Vector3.UP)
			cam.make_current()
			for i in range(WARMUP_FRAMES):
				await process_frame
			await create_timer(WARMUP_SECONDS).timeout
			await process_frame
			var img := root.get_texture().get_image()
			if img == null or img.is_empty():
				printerr("Captura buida: ", shot["id"])
			else:
				var path := "%s/%s.png" % [OUT_DIR, shot["id"]]
				var err := img.save_png(ProjectSettings.globalize_path(path))
				print("CAPTURE ", shot["id"], " ", img.get_size(), " err=", err)
				if err == OK:
					saved += 1
			cam.queue_free()
			await process_frame
		inst.queue_free()
		current_scene = null
		await process_frame
		await process_frame
	print("CAPTURES_FETES ", saved)
	quit(0 if saved > 0 else 1)
