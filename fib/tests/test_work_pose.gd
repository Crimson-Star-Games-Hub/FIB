@tool
extends McpTestSuite
## Postura de treball d'El Raso (`CharacterAnimator.POSE_WORK`): les mans
## treballen juntes davant del cos a l'alçada de la cintura, amb els dits
## mig plegats, sense creuar-se ni quedar penjant, i el cap s'aixeca a la
## pausa del cicle per mirar el client.


func suite_name() -> String:
	return "work_pose"


func test_work_pose_hands_together_and_periodic_look_up() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Treballador"
	npc.model_id = &"raso_treballador"
	npc.dialogue_id = &"raso_treballador"
	npc.sleeps_at_night = false
	npc.patrol_route = []
	tree.root.add_child(npc)
	var animator = npc.animator()
	assert_true(animator != null, "Cal un CharacterAnimator")
	if animator == null:
		return
	var skel: Skeleton3D = npc.modular_character().skeleton()
	var hand_l := _bone(skel, "hand_l")
	var hand_r := _bone(skel, "hand_r")
	var tip_l := _bone(skel, "index_03_l")
	var tip_r := _bone(skel, "index_03_r")
	var finger_l := _bone(skel, "index_01_l")
	var head := _bone(skel, "head")
	assert_true(hand_l >= 0 and hand_r >= 0 and tip_l >= 0 and tip_r >= 0,
		"Calen els ossos de mans i dits")
	assert_true(finger_l >= 0 and head >= 0, "Calen l'os del dit i el cap")
	if hand_l < 0 or hand_r < 0 or tip_l < 0 or tip_r < 0 or finger_l < 0 or head < 0:
		tree.root.remove_child(npc)
		npc.queue_free()
		return
	var idle_finger: Quaternion = skel.get_bone_pose_rotation(finger_l)
	animator.set_pose(&"work")
	animator.advance(1.0)
	var min_tip := 99.0
	var min_hand := 99.0
	var min_y := 99.0
	var max_y := -99.0
	var min_z := 99.0
	var max_z := -99.0
	var min_left_x := 99.0
	var max_right_x := -99.0
	var head_down_pitch := 0.0
	var head_up_pitch := -99.0
	var max_right_move := 0.0
	var start_right := Vector3.ZERO
	for step in range(151):
		var t := step * 0.05
		animator.set("_time", t)
		animator.apply_to(skel)
		skel.force_update_all_bone_transforms()
		var hl: Vector3 = skel.get_bone_global_pose(hand_l).origin
		var hr: Vector3 = skel.get_bone_global_pose(hand_r).origin
		var tl: Vector3 = skel.get_bone_global_pose(tip_l).origin
		var tr: Vector3 = skel.get_bone_global_pose(tip_r).origin
		min_tip = minf(min_tip, tl.distance_to(tr))
		min_hand = minf(min_hand, hl.distance_to(hr))
		for p in [hl, hr, tl, tr]:
			min_y = minf(min_y, (p as Vector3).y)
			max_y = maxf(max_y, (p as Vector3).y)
			min_z = minf(min_z, (p as Vector3).z)
			max_z = maxf(max_z, (p as Vector3).z)
		min_left_x = minf(min_left_x, hl.x)
		max_right_x = maxf(max_right_x, hr.x)
		if step == 0:
			start_right = hr
		max_right_move = maxf(max_right_move, hr.distance_to(start_right))
		var fwd: Vector3 = skel.get_bone_global_pose(head).basis * Vector3(0.0, 0.0, 1.0)
		var pitch := asin(clampf(fwd.y, -1.0, 1.0))
		if is_equal_approx(t, 1.0):
			head_down_pitch = pitch
		if is_equal_approx(t, 5.6):
			head_up_pitch = pitch
	# Les mans queden a davant del tors i a l'alçada de la cintura, no penjant
	# ni enlaire com un espantaocells.
	assert_true(min_z > 0.20, "Les mans de treball van endavant del tors (z mínim %.2f)" % min_z)
	assert_true(min_y > 0.95 and max_y < 1.30,
		"Les mans treballen a l'alçada de la cintura (y %.2f..%.2f)" % [min_y, max_y])
	# Cada mà queda al seu costat del cos i els dits no es creuen ni s'encavalquen.
	assert_true(max_right_x < -0.05, "La mà dreta no creua el centre del cos")
	assert_true(min_left_x > 0.05, "La mà esquerra no creua el centre del cos")
	assert_true(min_hand > 0.18, "Les mans no es toquen (separació mínima %.2f m)" % min_hand)
	assert_true(min_tip > 0.07, "Els dits de les dues mans no s'encavalquen (%.2f m)" % min_tip)
	# El gest de treball es mou i els dits queden mig plegats.
	assert_true(max_right_move > 0.04,
		"La mà dreta treballa amb un moviment visible (%.2f m)" % max_right_move)
	assert_true(max_y - min_y > 0.04 or max_z - min_z > 0.04,
		"Les mans recorren un espai de treball suficient")
	var work_finger: Quaternion = skel.get_bone_pose_rotation(finger_l)
	assert_true(idle_finger.angle_to(work_finger) > 0.20,
		"Treballant, els dits es pleguen lleugerament")
	# A la pausa del cicle el cap s'aixeca per mirar endavant.
	assert_true(head_down_pitch < -0.25,
		"Treballant, el cap mira avall cap a les mans (%.2f rad)" % head_down_pitch)
	assert_true(head_up_pitch > -0.05,
		"A la pausa, el cap s'aixeca (%.2f rad)" % head_up_pitch)
	# En deixar la postura, els dits es destensen suaument fins al repòs.
	animator.set_pose(&"")
	_step(animator, 1.0, skel)
	var rest_finger: Quaternion = skel.get_bone_pose_rotation(finger_l)
	assert_true(rest_finger.angle_to(idle_finger) < 0.05,
		"En deixar de treballar els dits tornen al repòs")
	tree.root.remove_child(npc)
	npc.queue_free()


func _bone(skel: Skeleton3D, bone_name: String) -> int:
	if skel == null:
		return -1
	for i in range(skel.get_bone_count()):
		if skel.get_bone_name(i) == bone_name:
			return i
	return -1


func _step(animator, seconds: float, skel: Skeleton3D) -> void:
	var steps := maxi(1, int(ceil(seconds * 60.0)))
	for i in range(steps):
		animator.advance(1.0 / 60.0)
	animator.apply_to(skel)
