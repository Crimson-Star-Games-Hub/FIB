extends SceneTree
## Captura imatges de l'escena principal per revisar visualment els assets.
## Ús: godot --path . --script res://tests/capture.gd
## (no --headless: cal renderitzar). Genera captura_*.png a res://.


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	await _shot("front", Vector3(0.0, 12.0, 75.0), Vector3(0.0, 6.0, 0.0))
	await _shot("vestibul", Vector3(0.0, 5.0, 32.0), Vector3(0.0, 2.0, 8.0))
	await _shot("banquet", Vector3(-32.0, 5.0, 32.0), Vector3(-21.0, 1.0, 10.0))
	await _shot("kitchen", Vector3(-16.0, 4.0, -40.0), Vector3(-16.0, 2.0, -16.0))
	await _shot("office", Vector3(-12.0, 10.0, -20.0), Vector3(-20.0, 7.5, -24.0))
	await _shot("gasolinera", Vector3(-30.0, 8.0, 70.0), Vector3(-58.0, 2.0, 40.0))

	print("CAPTURES FETES")
	quit(0)


func _shot(name: String, from: Vector3, to: Vector3) -> void:
	var cam := Camera3D.new()
	cam.fov = 70
	root.add_child(cam)
	cam.position = from
	cam.look_at(to)
	cam.make_current()
	await create_timer(1.0).timeout
	var img := root.get_texture().get_image()
	img.save_png("res://captura_%s.png" % name)
	cam.queue_free()
	await process_frame
