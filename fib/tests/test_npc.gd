@tool
extends McpTestSuite
## NPC amb personatge modular realista de Blender: mapeig de rol a GLB, posa
## inicial (braços penjant) i patrulla. Els clips Idle/Walk van incrustats al cos.

const MODEL_IDS := ["vip_magnat", "vip_directora", "guarda_vip", "guarda_despatx",
	"guarda", "cambrer", "cuiner", "mutant", "mercader", "viatger"]


func suite_name() -> String:
	return "npc"


## Models modulars de Blender (Fase E): cada rol apunta a un cos base GLB i
## porta un conjunt de roba de `ClothingLibrary` (dalt + baix intercanviables).
func test_model_mapping() -> void:
	var allowed := [NPC.BASE_MALE_MODEL, NPC.FEMALE_MODEL]
	for id in MODEL_IDS:
		var path: String = NPC.model_path_for(StringName(id))
		assert_true(path.ends_with(".glb"), "El rol " + id + " ha de mapejar a un GLB modular")
		assert_true(allowed.has(path), "El model de " + id + " ha de ser un dels cossos base")
		var ps := NPC.cached_model(path)
		assert_true(ps != null, "El model de " + id + " ha de carregar (" + path + ")")
		var outfit := ClothingLibrary.default_outfit(id, "hospital")
		assert_true(ClothingLibrary.is_clothing(StringName(outfit["top"])),
			"El rol %s ha de tenir una peça de dalt vàlida" % id)
		assert_true(ClothingLibrary.is_clothing(StringName(outfit["bottom"])),
			"El rol %s ha de tenir una peça de baix vàlida" % id)
		assert_eq(ClothingLibrary.slot_for(StringName(outfit["top"])), ClothingLibrary.SLOT_TOP,
			"La peça de dalt ha d'anar a la ranura top")
		assert_eq(ClothingLibrary.slot_for(StringName(outfit["bottom"])), ClothingLibrary.SLOT_BOTTOM,
			"La peça de baix ha d'anar a la ranura bottom")


func test_arms_down_on_ready() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Test"
	npc.dialogue_id = &"cambrer"
	tree.root.add_child(npc)
	assert_true(npc._body.skeleton != null, "El model ha de tenir esquelet")
	assert_true(npc._character != null, "L'NPC ha de portar un ModularCharacter")
	if npc._body.skeleton == null:
		return
	var sho := _bone(npc._body.skeleton, "upperarm_l")
	var hand := _bone(npc._body.skeleton, "hand_l")
	assert_true(sho != -1 and hand != -1, "Calen ossos de braç")
	var sy: float = npc._body.skeleton.get_bone_global_pose(sho).origin.y
	var hy: float = npc._body.skeleton.get_bone_global_pose(hand).origin.y
	assert_true(hy < sy - 0.25, "Les mans han de penjar per sota de les espatlles")
	var hp: Vector3 = npc._body.skeleton.get_bone_global_pose(hand).origin
	assert_true(absf(hp.x) > 0.06 and absf(hp.x) < 0.65,
		"Les mans han de quedar al costat del cos, no a dins (x=%.3f, y=%.3f, z=%.3f)" % [hp.x, hp.y, hp.z])
	assert_true(hp.y > 0.55 and hp.y < 1.2, "Les mans han de quedar a l'alçada de la cuixa")
	assert_true(absf(hp.z) < 0.35, "Les mans no han d'anar darrere l'esquena")
	# Roba modular posada i clips incrustats Idle/Walk del GLB base.
	assert_true(npc._character.is_wearing_top(), "L'NPC ha de portar peça de dalt")
	assert_true(npc._character.is_wearing_bottom(), "L'NPC ha de portar peça de baix")
	assert_true(npc._body.animation_player != null, "El personatge modular ha de tenir AnimationPlayer")
	if npc._body.animation_player != null:
		assert_true(npc._body.animation_player.has_animation("Idle"), "Ha de tenir el clip Idle")
		assert_true(npc._body.animation_player.has_animation("Walk"), "Ha de tenir el clip Walk")
	assert_eq(npc._body._swing_bones.size(), 0, "Amb clips incrustats no cal la marxa procedural")
	tree.root.remove_child(npc)
	npc.queue_free()


## Estat d'una conversa entre NPCs: el director el posa a caminar, el planta
## mirant l'altre i, en acabar, el torna a deixar disponible per a la patrulla.
func test_conversation_state() -> void:
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"cambrer"
	assert_true(npc.is_available_for_chatter(), "Un NPC viu i quiet pot conversar")
	npc.walk_to_conversation(Vector3(0, 0, 1), Vector3(0, 0, 2))
	assert_true(npc.is_talking(), "En anar a la trobada ha d'estar ocupat")
	assert_false(npc.is_available_for_chatter(), "No es pot triar dues vegades")
	npc.begin_conversation(Vector3(0, 0, 2))
	assert_true(npc.is_talking(), "Durant la conversa ha d'estar ocupat")
	npc.end_conversation()
	assert_false(npc.is_talking(), "En acabar ha de quedar lliure")
	assert_true(npc.is_available_for_chatter(), "I tornar a estar disponible")


## En mirar un NPC de prop ha de sortir un rètol amb el seu nom; en deixar-lo
## de mirar o allunyar-se'n, s'ha d'amagar.
func test_name_label_follows_player_look() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var cam := Camera3D.new()
	cam.add_to_group("player")
	tree.root.add_child(cam)
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Cambrer"
	npc.dialogue_id = &"cambrer"
	tree.root.add_child(npc)
	npc.global_position = Vector3.ZERO
	assert_true(npc._name_label != null, "L'NPC ha de tenir un rètol amb el nom")
	assert_false(npc._name_label.visible, "El nom no s'ha de veure d'entrada")
	# Càmera davant de l'NPC, apuntant-hi (la Camera3D mira cap a -Z).
	cam.global_position = Vector3(0.0, 1.2, 4.0)
	cam.global_rotation = Vector3.ZERO
	npc._body._name_check_t = 0.0
	npc._body.update_name_label(0.0)
	assert_eq(npc._name_label.text, "Cambrer")
	assert_true(npc._name_label.visible, "Mirant l'NPC de prop n'ha de sortir el nom")
	# Girar-se d'esquena: el nom s'amaga.
	cam.global_rotation = Vector3(0.0, PI, 0.0)
	npc._body._name_check_t = 0.0
	npc._body.update_name_label(0.0)
	assert_false(npc._name_label.visible, "Si no el mires, el nom s'amaga")
	# Tornar a mirar-lo però des de massa lluny: tampoc no surt.
	cam.global_position = Vector3(0.0, 1.2, -20.0)
	cam.global_rotation = Vector3.ZERO
	npc._body._name_check_t = 0.0
	npc._body.update_name_label(0.0)
	assert_false(npc._name_label.visible, "Fora de l'abast del rètol no s'ha de veure")
	tree.root.remove_child(npc)
	npc.queue_free()
	cam.remove_from_group("player")
	tree.root.remove_child(cam)
	cam.queue_free()


func test_patrol_moves() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"cambrer"
	npc.patrol_route = [Vector3(0, 0, 0), Vector3(0, 0, 6)]
	npc.patrol_speed = 2.0
	npc.patrol_wait = 0.0
	tree.root.add_child(npc)
	npc.global_position = Vector3(0, 0, 0)
	npc._patrol_i = 1
	var p0 := npc.global_position
	for i in range(60):
		npc._physics_process(1.0 / 60.0)
	var moved: float = Vector2(npc.global_position.x - p0.x, npc.global_position.z - p0.z).length()
	assert_true(moved > 0.3, "L'NPC ha de patrullar")
	tree.root.remove_child(npc)
	npc.queue_free()


## Els FBX Mixamo porten un AnimationPlayer amb un únic clip estàtic
## ("mixamo_com"). Abans això desactivava la marxa procedural i tots els NPC
## (menys el taverner) lliscaven rígids; ara s'ignora aquest clip.
func test_gather_at_walks_toward_target() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"cambrer"
	tree.root.add_child(npc)
	npc.global_position = Vector3(0, 0, 0)
	npc.gather_at(Vector3(0, 0, 6), [], 3.0, 1.5)
	assert_true(npc.is_gathering(), "L'NPC ha d'estar en mode concentració")
	var p0 := npc.global_position
	for i in range(60):
		npc._physics_process(1.0 / 60.0)
	var moved: float = Vector2(npc.global_position.x - p0.x, npc.global_position.z - p0.z).length()
	assert_true(moved > 0.3, "L'NPC ha d'apropar-se al punt de concentració")
	tree.root.remove_child(npc)
	npc.queue_free()


func test_gather_stops_and_faces_target() -> void:
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"guarda"
	(Engine.get_main_loop() as SceneTree).root.add_child(npc)
	npc.gather_at(Vector3(0, 0, 1.0), [], 3.0, 2.0)
	npc._fear.gather_tick(0.1)
	assert_true(npc.is_gathering(), "En arribar-se segueix en mode concentració (mirant el cos)")
	assert_eq(npc.velocity.x, 0.0)
	assert_eq(npc.velocity.z, 0.0)


## Els models modulars porten clips incrustats Idle/Walk: en caminar han de
## reproduir Walk i en aturar-se tornar a Idle sense marxa procedural.
func test_modular_models_use_embedded_clips() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"cambrer"
	npc.patrol_speed = 1.6
	tree.root.add_child(npc)
	assert_true(npc._body.animation_player != null, "El personatge modular ha de tenir AnimationPlayer")
	assert_eq(npc._body._walk_clip, "Walk", "El clip de marxa ha de ser Walk")
	assert_eq(npc._body._idle_clip, "Idle", "El clip de repòs ha de ser Idle")
	assert_eq(npc._body.current_anim, "Idle", "Ha de començar en Idle")
	assert_eq(npc._body._swing_bones.size(), 0, "Amb clips incrustats no cal la marxa procedural")
	npc.velocity = Vector3(0, 0, 1.5)
	npc._body.animate(1.0 / 60.0)
	assert_eq(npc._body.current_anim, "Walk", "En caminar ha de reproduir Walk")
	npc.velocity = Vector3.ZERO
	npc._body.animate(1.0 / 60.0)
	assert_eq(npc._body.current_anim, "Idle", "En aturar-se ha de tornar a Idle")
	tree.root.remove_child(npc)
	npc.queue_free()


## El taverner (model Quaternius) sí que ha d'usar els clips incrustats.
func test_innkeeper_uses_embedded_clips() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"innkeeper"
	npc.patrol_speed = 1.2
	tree.root.add_child(npc)
	assert_true(npc._body.animation_player != null, "El model del taverner ha de tenir AnimationPlayer")
	if npc._body.animation_player == null:
		return
	assert_eq(npc._body._walk_clip, "Walk", "El taverner ha de caminar amb el clip Walk")
	assert_eq(npc._body._idle_clip, "Idle", "El taverner ha de reposar amb el clip Idle")
	assert_eq(npc._body.current_anim, "Idle", "Ha de començar en Idle")
	assert_true(npc._body.animation_player.is_playing(), "L'animació incrustada ha d'estar en marxa")
	assert_eq(npc._body._swing_bones.size(), 0, "Amb clips incrustats no cal la marxa procedural")
	npc.velocity = Vector3(0, 0, 1.5)
	npc._body.animate(1.0 / 60.0)
	assert_eq(npc._body.current_anim, "Walk", "En caminar ha de reproduir el clip Walk")
	npc.velocity = Vector3.ZERO
	npc._body.animate(1.0 / 60.0)
	assert_eq(npc._body.current_anim, "Idle", "En aturar-se ha de tornar a l'Idle")
	tree.root.remove_child(npc)
	npc.queue_free()


func _bone(skel: Skeleton3D, suffix: String) -> int:
	for i in range(skel.get_bone_count()):
		if skel.get_bone_name(i).ends_with(suffix):
			return i
	return -1


func _palm_normal(skel: Skeleton3D, left: bool) -> Vector3:
	var s := "_Left" if left else "_Right"
	var hi := _bone(skel, s + "Hand")
	# Els personatges PSX només tenen ossos de dit índex (no del mig).
	var m1 := _bone(skel, s + "HandIndex1")
	var m3 := _bone(skel, s + "HandIndex3")
	if hi == -1 or m1 == -1 or m3 == -1:
		return Vector3.ZERO
	var h: Vector3 = skel.get_bone_global_pose(hi).origin
	var a: Vector3 = skel.get_bone_global_pose(m1).origin
	var b: Vector3 = skel.get_bone_global_pose(m3).origin
	var f: Vector3 = (a - h).normalized()
	var d: Vector3 = b - a
	var n: Vector3 = d - f * d.dot(f)
	if n.length() < 0.0001:
		return Vector3.ZERO
	return n.normalized()
