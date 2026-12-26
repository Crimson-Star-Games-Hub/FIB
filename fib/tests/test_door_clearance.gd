@tool
extends McpTestSuite
## Cap porta interactiva no pot encastar-se a la paret, al marc ni a un prop
## en obrir-se: es posen totes en la posició oberta i es comprova que les
## caixes de col·lisió de les fulles no trepitgen cap cos estàtic del món.

const SCENES := [
	["hospital", "res://scenes/game.tscn"],
	["mansió", "res://scenes/main.tscn"],
	["motel", "res://scenes/motel.tscn"],
	["búnker", "res://scenes/bunker.tscn"],
]


func suite_name() -> String:
	return "door_clearance"


func test_open_doors_do_not_intersect_world_colliders() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	for entry in SCENES:
		var label := String(entry[0])
		var path := String(entry[1])
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate()
		tree.root.add_child(inst)
		var doors: Array = []
		_collect_doors(inst, doors)
		assert_gt(doors.size(), 0, "No hi ha cap porta interactiva a %s" % label)
		var colliders: Array = []
		_collect_static_shapes(inst, colliders)
		var conflicts: Array = []
		for d in doors:
			var leaf_shapes := _open_leaf_shapes(d)
			for raw_col in leaf_shapes:
				var col := raw_col as CollisionShape3D
				if col == null or col.shape == null:
					continue
				var box_size := _shape_size(col.shape)
				if box_size == Vector3.ZERO:
					continue
				var leaf_aabb := _world_aabb(col.global_transform, box_size)
				for other in colliders:
					var other_node := other["node"] as Node
					if d.is_ancestor_of(other_node) or other_node.is_ancestor_of(d):
						continue
					var inter: AABB = leaf_aabb.intersection(other["aabb"])
					if inter.size.x > 0.01 and inter.size.y > 0.01 and inter.size.z > 0.01:
						var vol := inter.size.x * inter.size.y * inter.size.z
						if vol > 0.001:
							conflicts.append("%s: %s toca %s" % [
								label, String(inst.get_path_to(d)), String(other["path"])])
		assert_eq(conflicts.size(), 0,
			"Una porta oberta no pot encastar-se al món: %s" % ", ".join(conflicts.slice(0, 4)))
		tree.root.remove_child(inst)
		inst.free()


func _open_leaf_shapes(d: Node) -> Array:
	var fname := _script_file(d)
	if fname == "door.gd":
		if not String(d.get("scene_path")).is_empty() \
				or not String(d.get("placeholder_message")).is_empty():
			return []
		d.set("_open", true)
		var hinge := d.get("_hinge") as Node3D
		if hinge == null:
			return []
		hinge.rotation.y = float(d.get("open_angle"))
		var hinge_right := d.get("_hinge_right") as Node3D
		if bool(d.get("_is_double")) and hinge_right != null:
			hinge_right.rotation.y = -float(d.get("open_angle"))
		return d.get("_open_col_shapes")
	if fname == "bunker_security_door.gd":
		d.set("_open", true)
		var hl := d.get("_hinge_left") as Node3D
		var hr := d.get("_hinge_right") as Node3D
		if hl == null or hr == null:
			return []
		hl.rotation.y = float(d.get("open_angle"))
		hr.rotation.y = -float(d.get("open_angle"))
		return d.get("_open_col_shapes")
	return []


func _script_file(node: Node) -> String:
	var s = node.get_script()
	if s == null:
		return ""
	return String(s.resource_path).get_file()


func _collect_doors(node: Node, out: Array) -> void:
	var fname := _script_file(node)
	if fname == "door.gd" or fname == "bunker_security_door.gd":
		out.append(node)
	for c in node.get_children():
		_collect_doors(c, out)


func _collect_static_shapes(node: Node, out: Array) -> void:
	if node is StaticBody3D:
		for c in node.get_children():
			if c is CollisionShape3D:
				var col := c as CollisionShape3D
				if col.disabled:
					continue
				var size := _shape_size(col.shape)
				if size != Vector3.ZERO:
					out.append({
						"node": c,
						"path": String(col.get_path()),
						"aabb": _world_aabb(col.global_transform, size),
					})
	for c in node.get_children():
		_collect_static_shapes(c, out)


func _shape_size(shape: Shape3D) -> Vector3:
	if shape is BoxShape3D:
		return (shape as BoxShape3D).size
	if shape is CylinderShape3D:
		var cyl := shape as CylinderShape3D
		return Vector3(cyl.radius * 2.0, cyl.height, cyl.radius * 2.0)
	if shape is SphereShape3D:
		var r := (shape as SphereShape3D).radius * 2.0
		return Vector3(r, r, r)
	if shape is CapsuleShape3D:
		var cap := shape as CapsuleShape3D
		return Vector3(cap.radius * 2.0, cap.height, cap.radius * 2.0)
	return Vector3.ZERO


func _world_aabb(xf: Transform3D, size: Vector3) -> AABB:
	var h := size * 0.5
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for k in range(8):
		var p := Vector3(h.x if (k & 1) != 0 else -h.x,
			h.y if (k & 2) != 0 else -h.y,
			h.z if (k & 4) != 0 else -h.z)
		var w := xf * p
		mn = mn.min(w)
		mx = mx.max(w)
	return AABB(mn, mx - mn)
