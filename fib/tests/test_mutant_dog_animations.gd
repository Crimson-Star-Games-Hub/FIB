extends McpTestSuite
## Proves del gos mutant animat del clavegueram i del búnquer:
##   - GLB amb esquelet quadrúpede i les 6 animacions (Idle, Walk, Run,
##     Attack, Hit, Death) i materials PBR amb textures incrustades;
##   - transicions de locomoció (Idle/Walk/Run), atac, rebre mal i mort;
##   - integració amb `MutantDog`/`Enemy`: el cadàver queda en la pose final
##     de Death (també en reconstruir-lo com a cadàver persistent).

const DOG_GLB := "res://assets/models/creatures/dog_mutant.glb"
const DOG_MODEL_SCRIPT := "res://scripts/mutant_dog_model.gd"
const DOG_SCRIPT := "res://scripts/mutant_dog.gd"
const BUILD_SCRIPT := "res://assets/models/creatures_source/build_dog.py"
const TEX_SCRIPT := "res://assets/models/creatures_source/prepare_dog_textures.py"


func suite_name() -> String:
	return "mutant_dog_animations"


func _new_model(tree: SceneTree) -> MutantDogModel:
	var model := MutantDogModel.new()
	tree.root.add_child(model)
	track(model)
	return model


func _root_bone_index(skel: Skeleton3D) -> int:
	if skel == null:
		return -1
	for i in range(skel.get_bone_count()):
		var bn := skel.get_bone_name(i)
		if bn == "tripo__Root" or bn.ends_with("Root"):
			return i
	return 0


func _root_pose_differs_from_rest(model: MutantDogModel) -> bool:
	var skel := model.skeleton()
	if skel == null:
		return false
	var idx := _root_bone_index(skel)
	if idx < 0:
		return false
	var rest := skel.get_bone_rest(idx).origin
	var pose := skel.get_bone_pose_position(idx)
	var prot := skel.get_bone_rest(idx).basis.get_rotation_quaternion()
	var pq := skel.get_bone_pose_rotation(idx)
	return rest.distance_to(pose) > 0.02 or prot.angle_to(pq) > 0.15


func test_dog_asset_has_skeleton_and_all_animations() -> void:
	assert_true(FileAccess.file_exists(BUILD_SCRIPT), "Ha d'existir l'script de Blender del gos")
	assert_true(FileAccess.file_exists(TEX_SCRIPT), "Ha d'existir l'script de textures del gos")
	var src := FileAccess.get_file_as_string(DOG_MODEL_SCRIPT)
	assert_contains(src, "dog_mutant.glb", "El model ha de carregar el GLB del gos mutant")
	for anim in ["Idle", "Walk", "Run", "Attack", "Hit", "Death"]:
		assert_contains(src, "\"%s\"" % anim, "El controlador ha d'esmentar l'animació %s" % anim)
	assert_true(ResourceLoader.exists(DOG_GLB), "Ha d'existir el GLB del gos mutant")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var model := _new_model(tree)
	model.setup()
	assert_true(model.is_built(), "El model del gos s'ha de construir")
	var ap := model.animation_player()
	assert_true(ap != null, "El gos ha de tenir AnimationPlayer")
	var skel := model.skeleton()
	assert_true(skel != null, "El gos ha de tenir Skeleton3D")
	if skel != null:
		assert_gt(skel.get_bone_count(), 25, "L'esquelet del gos ha de ser quadrúpede complet")
	assert_true(model.has_all_animations(), "Han d'existir les 6 animacions del gos")
	if ap != null:
		for loop_name in ["Idle", "Walk", "Run"]:
			assert_true(ap.has_animation(loop_name), "Falta l'animació en bucle %s" % loop_name)
			if ap.has_animation(loop_name):
				assert_eq(ap.get_animation(loop_name).loop_mode, Animation.LOOP_LINEAR,
					"%s ha de ser en bucle" % loop_name)
		for one_shot in ["Attack", "Hit", "Death"]:
			assert_true(ap.has_animation(one_shot), "Falta l'animació %s" % one_shot)
			if ap.has_animation(one_shot):
				assert_ne(ap.get_animation(one_shot).loop_mode, Animation.LOOP_LINEAR,
					"%s no ha de ser en bucle" % one_shot)
				assert_gt(ap.get_animation(one_shot).length, 0.15,
					"%s ha de tindre durada visible" % one_shot)
	assert_eq(model.current_animation(), &"Idle", "El gos ha de començar en Idle")
	# Malla amb material PBR del GLB (difusa, normals i rugositat incrustades).
	var found_mesh := false
	for sub in model.find_children("*", "MeshInstance3D", true, false):
		if sub is MeshInstance3D:
			var mi := sub as MeshInstance3D
			if mi.mesh != null and mi.mesh.get_surface_count() > 0:
				found_mesh = true
				var mat := mi.get_active_material(0) as StandardMaterial3D
				assert_true(mat != null, "La malla del gos ha de tindre material StandardMaterial3D")
				if mat != null:
					assert_true(mat.albedo_texture != null, "El gos ha de tindre textura difusa incrustada")
					assert_true(mat.normal_enabled and mat.normal_texture != null,
						"El gos ha de tindre mapa de normals actiu")
					assert_true(mat.roughness_texture != null,
						"El gos ha de tindre textura de rugositat PBR")
				assert_eq(mi.cast_shadow, GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
					"El gos ha de projectar ombra")
				break
	if not found_mesh:
		assert_true(false, "No s'ha trobat cap MeshInstance3D dins el model del gos")


func test_locomotion_attack_hit_and_death_state_machine() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var model := _new_model(tree)
	model.setup()
	var ap := model.animation_player()
	assert_true(ap != null, "Cal AnimationPlayer per provar les transicions")
	if ap == null:
		return
	assert_eq(model.current_animation(), &"Idle", "Comença en Idle")
	model.update_locomotion(0.0)
	assert_eq(model.current_animation(), &"Idle", "Aturat s'ha de quedar en Idle")
	model.update_locomotion(3.2)
	assert_eq(model.current_animation(), &"Run", "A 3.2 m/s ha de trotar en Run")
	assert_true(ap.speed_scale > 0.8 and ap.speed_scale < 1.2,
		"La velocitat de Run s'ha d'ajustar a la velocitat real")
	model.update_locomotion(1.8)
	assert_eq(model.current_animation(), &"Walk", "A poc menys de 2 m/s ha de passar a Walk")
	# Atac: one-shot que no es deixa trepitjar per la locomoció fins que acaba.
	model.play_attack()
	assert_eq(model.current_animation(), &"Attack", "Atacar ha de reproduir Attack")
	assert_true(model.is_one_shot_active(), "Attack és una acció d'un sol cop")
	model.update_locomotion(3.2)
	assert_eq(model.current_animation(), &"Attack", "La locomoció no ha de tallar Attack")
	model._on_animation_finished(&"Attack")
	assert_false(model.is_one_shot_active(), "En acabar Attack s'ha d'alliberar l'acció")
	assert_eq(model.current_animation(), &"Idle", "Després d'Attack ha de tornar a Idle")
	# Rebre mal.
	model.play_hit()
	assert_eq(model.current_animation(), &"Hit", "Rebre mal ha de reproduir Hit")
	assert_true(model.is_one_shot_active(), "Hit és una acció d'un sol cop")
	model._on_animation_finished(&"Hit")
	assert_eq(model.current_animation(), &"Idle", "Després de Hit ha de tornar a Idle")
	# Mort: queda fix en la pose final de Death i ignora més ordres.
	model.play_death()
	assert_true(model.is_dead(), "Després de Death el model ha de quedar marcat com a mort")
	assert_eq(model.current_animation(), &"Death", "Morir ha de reproduir Death")
	model.play_attack()
	assert_eq(model.current_animation(), &"Death", "Un gos mort no ha de poder atacar")
	model._on_animation_finished(&"Death")
	assert_eq(model.current_animation(), &"Death", "La pose de Death s'ha de mantindre")
	assert_false(ap.is_playing(), "La pose de cadàver ha de quedar pausada")
	assert_true(_root_pose_differs_from_rest(model),
		"La pose final de Death ha de reposar el cos a terra")


func test_dog_takes_hit_attacks_and_leaves_animated_corpse() -> void:
	GameState.start_new_character("Prova gos", GameState.GENDER_MALE, {})
	GameState.modal_open = false
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var dog := MutantDog.new()
	dog.setup("Gos mutant", 55.0, 9.0, Attribute.VIOLENCIA, 25, 0)
	dog.display_name = "Gos mutant"
	dog.persistent_id = &"gos_prova_anim"
	dog.chase_speed = 3.2
	dog.aggro_range = 17.0
	dog.attack_range = 1.8
	tree.root.add_child(dog)
	track(dog)
	assert_true(dog.dog_model() != null and dog.dog_model().is_built(),
		"MutantDog ha de crear el model animat")
	if dog.dog_model() == null:
		return
	assert_eq(dog.dog_model().current_animation(), &"Idle", "El gos en repòs ha d'estar en Idle")
	assert_gt(dog.dog_model().skeleton().get_bone_count(), 25, "Cal esquelet quadrúpede real")
	# Fer-li mal: ha de canviar a Hit i mantenir la salut.
	dog.take_damage(Attribute.VIOLENCIA, 5.0)
	assert_eq(dog.dog_model().current_animation(), &"Hit", "En rebre mal ha de reproduir Hit")
	assert_true(dog.health.current_hp() < 55.0, "El mal ha de restar salut")
	# Atacar: reprodueix Attack.
	dog._deal_damage_to_player()
	assert_eq(dog.dog_model().current_animation(), &"Attack", "En atacar ha de reproduir Attack")
	# Cop mortal: el cadàver queda saquejable i el model fa Death.
	dog.take_damage(Attribute.VIOLENCIA, 999.0)
	assert_true(dog.is_dead(), "El gos ha de morir amb un cop letal")
	dog.become_corpse()
	assert_true(dog.corpse_loot() != null, "El cadàver del gos ha de tindre botí")
	assert_true(dog.dog_model().is_dead(), "El model ha de quedar en estat de mort")
	assert_eq(dog.dog_model().current_animation(), &"Death", "El cadàver ha de reproduir Death")
	# Les Vaines no són mai botí de gos.
	assert_eq(dog.vaines_reward, 0, "Un gos mutant no ha de donar Vaines")
	tree.root.remove_child(dog)
	dog.queue_free()


func test_persistent_corpse_spawns_in_final_death_pose() -> void:
	GameState.start_new_character("Prova cadàver", GameState.GENDER_MALE, {})
	GameState.modal_open = false
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var dog := MutantDog.new()
	dog.persistent_id = &"gos_prova_cadaver"
	dog.spawn_as_corpse = true
	dog.display_name = "Gos mutant"
	tree.root.add_child(dog)
	track(dog)
	assert_true(dog.is_dead(), "El gos reconstruït com a cadàver ha d'estar mort")
	assert_true(dog.dog_model() != null and dog.dog_model().is_built(),
		"El cadàver persistent ha de carregar el model animat")
	if dog.dog_model() == null:
		return
	var ap := dog.dog_model().animation_player()
	assert_true(ap != null, "Cal AnimationPlayer al cadàver persistent")
	if ap != null:
		assert_eq(dog.dog_model().current_animation(), &"Death",
			"El cadàver persistent ha d'estar en la pose Death")
		assert_false(ap.is_playing(), "La pose de Death del cadàver persistent ha d'estar pausada")
	assert_true(_root_pose_differs_from_rest(dog.dog_model()),
		"El cadàver persistent ha de quedar tombat, no dempeus")
	assert_true(absf(dog.rotation.z) < 0.01,
		"El model animat ja tomba el gos dins l'animació; no cal girar tot el node")
	assert_true(dog.corpse_loot() != null, "El cadàver persistent ha de tindre zona de saqueig")
	tree.root.remove_child(dog)
	dog.queue_free()
