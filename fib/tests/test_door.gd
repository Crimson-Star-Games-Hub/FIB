@tool
extends McpTestSuite

func suite_name() -> String:
	return "door"


func test_instantiation() -> void:
	var d := preload("res://scripts/door.gd").new()
	track(d)
	assert_true(d != null, "Door s'ha d'instanciar")
	assert_false(d._open, "La porta ha de començar tancada")
	assert_eq(d.width, 2.0, "Amplada per defecte")
	assert_eq(d.height, 4.5, "Alçada per defecte")


func test_toggle_in_tree() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var d := preload("res://scripts/door.gd").new()
	track(d)
	d.width = 1.2
	d.height = 2.4
	tree.root.add_child(d)
	assert_false(d._col_shape.disabled, "Col·lisió activa quan tancada")
	assert_eq(d._open_col_shapes.size(), 1, "Una porta d'una fulla ha de tenir una col·lisió oberta")
	assert_true(d._open_col_shapes[0].disabled, "La col·lisió oberta comença desactivada")
	d._toggle()
	assert_true(d._open, "Porta oberta")
	assert_true(d._col_shape.disabled, "El cos tancat es desactiva en obrir-la")
	assert_true(d._open_col_shapes[0].disabled,
		"Durant el gir la fulla no ha de tenir col·lisió (no pot empènyer el jugador)")
	d._on_swing_finished()
	assert_true(not d._open_col_shapes[0].disabled,
		"Un cop oberta, la fulla ha de tenir col·lisió")
	d._toggle()
	assert_true(d._open_col_shapes[0].disabled,
		"En començar a tancar es desactiva la col·lisió de la fulla oberta")
	d._on_swing_finished()
	assert_false(d._col_shape.disabled, "En acabar de tancar es reactiva la col·lisió del pas")
	tree.root.remove_child(d)
	d.queue_free()


func test_open_leaf_stays_inside_opening_for_both_sides_and_double_doors() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	for angle in [-PI * 0.5, PI * 0.5]:
		for is_double in [false, true]:
			var d := preload("res://scripts/door.gd").new()
			track(d)
			d.width = 3.0 if is_double else 1.2
			d.height = 2.5
			d.open_angle = angle
			if is_double:
				d.door_style = &"grand"
			tree.root.add_child(d)
			assert_true(d._open_col_shapes.size() == (2 if is_double else 1),
				"La porta ha de tenir una col·lisió per fulla")
			# Tancada, cada fulla ha de quedar centrada al gruix del mur.
			for node in d.find_children("PanelVisual", "Node3D", true, false):
				var visual := node as Node3D
				var center := d.to_local(visual.global_position)
				assert_true(absf(center.z) < 0.002,
					"Tancada, la fulla ha de quedar centrada al pla del mur")
			# Posa la porta completament oberta i comprova que el gruix de cada
			# fulla queda dins l'obertura, sense envair els brancals laterals.
			d._open = true
			d._hinge.rotation.y = angle
			if d._is_double and d._hinge_right != null:
				d._hinge_right.rotation.y = -angle
			d._on_swing_finished()
			var min_x := INF
			var max_x := -INF
			var min_z := INF
			var max_z := -INF
			for raw in d._open_col_shapes:
				var col := raw as CollisionShape3D
				assert_false(col.disabled, "En acabar el gir la fulla oberta ha de ser sòlida")
				var box := col.shape as BoxShape3D
				assert_true(box != null, "La col·lisió oberta ha de ser una caixa")
				if box != null:
					var half := box.size * 0.5
					var xf: Transform3D = d.global_transform.affine_inverse() * col.global_transform
					for k in range(8):
						var corner := Vector3(
							half.x if (k & 1) != 0 else -half.x,
							half.y if (k & 2) != 0 else -half.y,
							half.z if (k & 4) != 0 else -half.z)
						var p := xf * corner
						min_x = minf(min_x, p.x)
						max_x = maxf(max_x, p.x)
						min_z = minf(min_z, p.z)
						max_z = maxf(max_z, p.z)
			assert_true(min_x >= -d.width * 0.5 - 0.002 and max_x <= d.width * 0.5 + 0.002,
				"Oberta, la fulla no pot sobreeixir pels brancals (X %.2f..%.2f, amplada %.2f)" % [
					min_x, max_x, d.width])
			if angle < 0.0:
				assert_true(min_z >= d.thickness * 0.5 - 0.002,
					"Oberta cap a +Z, la fulla ha de quedar del costat de l'habitació")
			else:
				assert_true(max_z <= -d.thickness * 0.5 + 0.002,
					"Oberta cap a -Z, la fulla ha de quedar del costat de l'habitació")
			tree.root.remove_child(d)
			d.queue_free()


func test_door_style_selection_uses_blender_models() -> void:
	var d := preload("res://scripts/door.gd").new()
	track(d)
	d.width = 1.2
	d.height = 2.3
	assert_eq(String(d._resolve_door_style()), "wood",
		"Una porta estreta de fusta ha de fer servir HE_DoorWood")
	d.width = 1.8
	d.height = 2.6
	assert_eq(String(d._resolve_door_style()), "grand",
		"Una porta ampla de fusta ha de fer servir HE_DoorGrand")
	d.metal_door = true
	d.width = 2.2
	d.height = 2.4
	assert_eq(String(d._resolve_door_style()), "metal",
		"Una porta metàl·lica normal ha de fer servir HE_DoorMetal")
	d.width = 3.6
	d.height = 3.0
	assert_eq(String(d._resolve_door_style()), "heavy",
		"Una porta metàl·lica molt ampla ha de fer servir HE_DoorHeavy")
	d.door_style = &"manhole"
	assert_eq(String(d._resolve_door_style()), "manhole",
		"La tapa de clavegueram ha de fer servir HE_ManholeHatch")


func test_transition_door_only_cracks_open() -> void:
	var d := preload("res://scripts/door.gd").new()
	track(d)
	# Una porta de fusta estreta = una sola fulla.
	d.width = 1.0
	d.height = 2.3
	assert_true(d.has_method("_begin_transition"),
		"Les portes de transició han de tenir una obertura pròpia")
	var crack: float = d._transition_crack_angle()
	assert_true(absf(crack) > 0.0, "La porta de transició s'ha d'entreobrir una mica")
	assert_true(absf(crack) < absf(d.open_angle) * 0.25,
		"No s'ha d'obrir de bat a bat: es veuria el buit del darrere")
	var gap: float = d.width * sin(absf(crack))
	assert_true(gap <= 0.07, "L'escletxa ha de ser de pocs centímetres (%.3f m)" % gap)
	# L'escletxa és en metres: no ha de créixer amb l'amplada de la porta.
	# Les portes metàl·liques amples (`heavy`) són d'una sola fulla.
	d.metal_door = true
	d.width = 3.0
	var wide_gap: float = d.width * sin(absf(d._transition_crack_angle()))
	assert_true(wide_gap <= 0.07,
		"Una porta ampla no ha de deixar una escletxa més gran (%.3f m)" % wide_gap)
	# Ha de respectar el sentit d'obertura configurat.
	d.open_angle = PI * 0.5
	assert_true(d._transition_crack_angle() > 0.0,
		"L'entreobertura ha de seguir el sentit d'obertura")
	assert_eq(d.scene_path, "", "Per defecte no és una porta de transició")


func test_double_door_cracks_open_in_the_middle() -> void:
	var d := preload("res://scripts/door.gd").new()
	track(d)
	d.width = 3.0
	d.height = 3.2
	d._build_visual()
	assert_true(d._is_double, "Una porta ampla de fusta ha de ser de doble fulla")
	assert_true(d._hinge_right != null, "La porta doble ha de tenir frontissa dreta")
	assert_true(d.get_node_or_null("Hinge/PanelVisual/Model/Leaf") != null,
		"Falta la fulla esquerra")
	assert_true(d.get_node_or_null("HingeRight/PanelVisual/Model/Leaf") != null,
		"Falta la fulla dreta")
	var crack: float = d._transition_crack_angle()
	var center_gap: float = d.width * (1.0 - cos(absf(crack)))
	assert_true(center_gap > 0.0, "Les fulles han de separar-se pel mig")
	assert_true(center_gap <= 0.07,
		"L'escletxa central ha de ser petita (%.3f m)" % center_gap)
	assert_true(d._right_leaf_angle(crack) < 0.0 if crack > 0.0 else d._right_leaf_angle(crack) > 0.0,
		"Les dues fulles han de girar en sentits oposats")
	# Cada meitat del model ha de quedar-se al seu costat del pla central.
	var left := d.get_node("Hinge/PanelVisual/Model/Leaf") as MeshInstance3D
	var right := d.get_node("HingeRight/PanelVisual/Model/Leaf") as MeshInstance3D
	var left_box := left.mesh.get_aabb()
	var right_box := right.mesh.get_aabb()
	assert_true(left_box.end.x <= 0.03, "La fulla esquerra no pot passar del centre")
	assert_true(right_box.position.x >= -0.03, "La fulla dreta no pot passar del centre")