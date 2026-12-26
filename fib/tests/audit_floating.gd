extends SceneTree
## Eina de diagnòstic: comprova que les malles del món que no toquen el terra
## estiguin recolzades en una altra malla (parets, sostre, mobles) i que les
## sales estiguin tancades per parets i sostre.
## Ús: godot --headless --path . --script res://tests/audit_floating.gd


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed: PackedScene = load("res://scenes/game.tscn")
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	var world := scene.get_node_or_null("World")
	if world == null:
		print("No World")
		quit(1)
		return
	var boxes: Array = []
	_collect(world, boxes)
	print("Malles: ", boxes.size())
	var floating: Array = []
	for i in range(boxes.size()):
		var a: AABB = boxes[i][0]
		if a.position.y <= 0.04:
			continue
		var supported := false
		for j in range(boxes.size()):
			if i == j:
				continue
			var b: AABB = boxes[j][0]
			if a.intersects(b):
				supported = true
				break
			# Tolerància de contacte (petites juntes de 2 cm).
			var expanded := b.grow(0.03)
			if expanded.intersects(a):
				supported = true
				break
		if not supported:
			floating.append([boxes[i][1], a])
	print("Possibles flotants: ", floating.size())
	for item in floating:
		printerr("FLOTANT: %s  minY=%.3f  aabb=%s" % [item[0], item[1].position.y, str(item[1])])
	var leaks := _check_enclosure(scene)
	quit(0 if floating.is_empty() and leaks == 0 else 1)


func _check_enclosure(scene: Node) -> int:
	var n3 := scene as Node3D
	if n3 == null:
		return 1
	var space := n3.get_world_3d().direct_space_state
	var centres := [
		Vector3(-20, 1.6, 4), Vector3(-20, 1.6, 20), Vector3(18, 1.6, 10),
		Vector3(14, 1.6, 22), Vector3(24, 1.6, -16), Vector3(0, 1.6, 0),
		Vector3(-20, 1.6, -20), Vector3(26, 1.6, 20),
	]
	var leaks := 0
	for c in centres:
		var dirs := [
			Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK,
			Vector3.LEFT, Vector3.RIGHT,
			Vector3(1, 0, 1).normalized(), Vector3(-1, 0, 1).normalized(),
			Vector3(1, 0, -1).normalized(), Vector3(-1, 0, -1).normalized(),
		]
		for d in dirs:
			var query := PhysicsRayQueryParameters3D.create(c, c + d * 60.0, 1)
			var hit := space.intersect_ray(query)
			if hit.is_empty():
				printerr("FORAT: des de %s cap a %s no hi ha cap col·lisió" % [str(c), str(d)])
				leaks += 1
	print("Forats detectats: ", leaks)
	return leaks


func _collect(node: Node, out: Array) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var world_aabb: AABB = mi.global_transform * mi.get_aabb()
			var path := str(mi.get_path())
			out.append([world_aabb, path])
	for child in node.get_children():
		_collect(child, out)

