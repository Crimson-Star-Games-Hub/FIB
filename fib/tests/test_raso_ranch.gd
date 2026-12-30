@tool
extends McpTestSuite
## Proves de la **casa ranchera de Paco** als afores d'El Raso: mòdul del món i
## kit de Blender (`ranch_austere`), casa, cobert, parada, cultius, clos i
## molí de vent; vaca rigada amb animacions; NPC únic Paco (sense diàleg, però
## ja venedor directe); botiga de productes de la terra i mapa.

const RANCH_SCRIPT := "res://scripts/raso_ranch.gd"
const RANCH_ASSETS := "res://scripts/ranch_assets.gd"
const RANCH_MATERIALS := "res://scripts/ranch_material_library.gd"
const COW_MODEL := "res://scripts/ranch_cow_model.gd"
const COW_SCRIPT := "res://scripts/ranch_cow.gd"
const WINDPUMP_SCRIPT := "res://scripts/ranch_windpump.gd"
const COW_GLB := "res://assets/models/creatures/cow.glb"
const COW_SOURCE := "res://assets/models/cow_source/build_cow.py"
const COW_TEX_SCRIPT := "res://assets/models/cow_source/prepare_cow_textures.py"
const RANCH_SOURCE := "res://assets/models/ranch_austere_source/build_ranch_assets.py"
const RANCH_PARTS_SOURCE := "res://assets/models/ranch_austere_source/ranch_house_parts.py"
const RANCH_SHACK_SOURCE := "res://assets/models/ranch_austere_source/ranch_shack_builder.py"
const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const MIN_OVERLAP := 0.12
const MIN_VOLUME := 0.02

var _last_vendor := &""


class VendorTestNPC:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_detection_area() -> void:
		pass


func suite_name() -> String:
	return "raso_ranch"


func setup() -> void:
	GameState.modal_open = false
	GameState.inventory.clear(true)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	ShopManager.reset_all_stock()
	ShopManager.last_reset_day = ShopManager.current_day()
	_last_vendor = &""


func teardown() -> void:
	GameState.modal_open = false
	if DialogueManager.shop_requested.is_connected(_on_test_shop):
		DialogueManager.shop_requested.disconnect(_on_test_shop)


func _on_test_shop(vendor_id: StringName) -> void:
	_last_vendor = vendor_id


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _subtree_aabb(node: Node) -> AABB:
	var out := AABB()
	var any := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out = mi.global_transform * mi.get_aabb()
			any = true
	for child in node.get_children():
		var sub := _subtree_aabb(child)
		if sub.size.length_squared() > 0.0001:
			out = sub if not any else out.merge(sub)
			any = true
	return out


func _collect_props(node: Node, out: Array) -> void:
	if node is Node3D and node.has_meta(&"fib_asset"):
		out.append(node)
		return
	for child in node.get_children():
		_collect_props(child, out)


func _collect_nodes(node: Node, out: Array) -> void:
	out.append(node)
	for child in node.get_children():
		_collect_nodes(child, out)


func _volume(box: AABB) -> float:
	return box.size.x * box.size.y * box.size.z


# ============================================================================
#  Estructura, assets i mapa
# ============================================================================

func test_ranch_module_files_and_world_integration() -> void:
	for path in [RANCH_SCRIPT, RANCH_ASSETS, RANCH_MATERIALS, COW_MODEL,
			COW_SCRIPT, WINDPUMP_SCRIPT, COW_GLB]:
		assert_true(ResourceLoader.exists(path), "Ha d'existir %s" % path)
	for path in [COW_SOURCE, COW_TEX_SCRIPT, RANCH_SOURCE, RANCH_PARTS_SOURCE,
			RANCH_SHACK_SOURCE]:
		assert_true(FileAccess.file_exists(path), "Ha d'existir %s" % path)
	assert_true(FileAccess.file_exists(COW_GLB + ".import"), "cow.glb ha d'estar importat")
	var world := _read_text(RASO_WORLD)
	assert_contains(world, "raso_ranch.gd", "El món d'El Raso ha de carregar el mòdul de la casa ranchera")
	assert_contains(world, "RANCH_SCRIPT.new(self).build()",
		"El món ha de muntar la casa ranchera en construir-se")
	var script = load(RANCH_SCRIPT)
	assert_true(script != null, "raso_ranch.gd ha de compilar")
	var lines := _read_text(RANCH_SCRIPT).split("\n").size()
	assert_true(lines <= 500, "raso_ranch.gd ha de ser manageable (%d línies)" % lines)
	var cow_lines := _read_text(COW_SCRIPT).split("\n").size()
	assert_true(cow_lines <= 400, "ranch_cow.gd ha de ser manageable (%d línies)" % cow_lines)


func test_ranch_assets_kit_and_pbr_materials_exist() -> void:
	assert_eq(RanchAssets.MODELS.size(), 28,
		"El kit de la casa ranchera ha de tenir 28 GLB (xavola, casa bonica reutilitzable, 5 mòduls de casa, 8 fruits i la resta del conjunt)")
	for alias in ["produce_tomato", "produce_apple", "produce_melon",
			"produce_pepper", "produce_cabbage", "produce_lettuce",
			"produce_corn", "produce_carrot", "ranch_house", "ranch_shack",
			"house_wall", "house_window_shutter", "house_door", "house_roof",
			"house_chimney"]:
		assert_true(RanchAssets.MODELS.has(StringName(alias)), "Falta l'àlies '%s'" % alias)
	for key in RanchAssets.MODELS.keys():
		var path := RanchAssets.path_for(String(key))
		assert_true(FileAccess.file_exists(path), "Falta el GLB %s" % path)
		assert_true(ResourceLoader.exists(path), "El GLB %s no està importat" % path)
		assert_true(FileAccess.file_exists(path + ".import"), "Falta el .import de %s" % path)
		var ps := load(path) as PackedScene
		assert_true(ps != null, "El GLB %s ha de carregar" % path)
	# Materials nous amb el shader hero (PBR) i compartits resolts per HeroMaterialLibrary.
	for mat_name in ["MAT_RanchPlaster", "MAT_RanchRoofTile", "MAT_RanchSoil",
			"MAT_RanchHay", "MAT_RanchCropLeaf", "MAT_RanchCropLeafLight",
			"MAT_RanchCropFruit", "MAT_RanchCropCorn", "MAT_RanchCropWheat",
			"MAT_RanchWater", "MAT_RanchAwning", "MAT_RanchPump",
			"MAT_RanchSheetFaded", "MAT_RanchTarp",
			"MAT_ProduceTomato", "MAT_ProduceApple", "MAT_ProduceMelon",
			"MAT_ProduceMelonStripe", "MAT_ProducePepper", "MAT_ProduceCabbage",
			"MAT_ProduceLettuce", "MAT_ProduceCorn", "MAT_ProduceCornHusk",
			"MAT_ProduceCarrot", "MAT_ProduceCheese"]:
		assert_true(RanchMaterialLibrary.DEFS.has(mat_name), "Falta la definició %s" % mat_name)
		var mat := RanchMaterialLibrary.get_material(mat_name)
		assert_true(mat != null, "El material %s ha de resoldre's" % mat_name)
		if mat != null:
			assert_true(mat is ShaderMaterial, "%s ha de ser PBR amb hero_pbr" % mat_name)
	var shared := RanchMaterialLibrary.get_material("MAT_WoodWarm")
	assert_true(shared != null, "Els materials compartits amb HeroMaterialLibrary s'han de resoldre")
	assert_true(FileAccess.file_exists(RANCH_SOURCE), "Falta l'script de Blender del kit ranchero")


func test_map_has_ranch_zone() -> void:
	var found := false
	for room in MapScreen.rooms_in_map("raso"):
		if String(room.get("name", "")) == "Casa ranchera de Paco":
			found = true
			assert_eq(MapScreen.room_label(room), "Casa ranchera",
				"La zona del mapa ha de tenir l'etiqueta curta")
			assert_true(float(room.get("x0", 0.0)) <= RasoRanch.HOUSE_POSITION.x
				and float(room.get("x1", 0.0)) >= RasoRanch.HOUSE_POSITION.x,
				"El mapa ha de cobrir la casa ranchera")
			assert_true(float(room.get("z0", 0.0)) <= RasoRanch.HOUSE_POSITION.z
				and float(room.get("z1", 0.0)) >= RasoRanch.HOUSE_POSITION.z,
				"El mapa ha de cobrir la casa ranchera en Z")
	assert_true(found, "Falta la zona 'Casa ranchera de Paco' al mapa d'El Raso")


# ============================================================================
#  Muntatge del conjunt: col·locació, rètols i sense encavalcaments
# ============================================================================

func test_ranch_builds_complete_inside_bounds_without_overlaps() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var world := Node3D.new()
	world.name = "MockRanchWorld"
	tree.root.add_child(world)
	track(world)
	RasoRanch.new(world).build()
	assert_true(world.get_node_or_null("CasaRanchera") != null, "S'ha de muntar el node CasaRanchera")
	# Rètol físic de la parada en castellà.
	var sign_found := false
	for face in world.find_children("RetolParada", "MeshInstance3D", true, false):
		sign_found = true
		assert_eq(String(face.get_meta(&"sign_text", "")), "FRUTAS Y VERDURAS",
			"El rètol físic de la parada ha de ser en castellà")
	for label in world.find_children("RetolParada", "Label3D", true, false):
		sign_found = true
		assert_eq((label as Label3D).text, "FRUTAS Y VERDURAS",
			"El rètol físic de la parada ha de ser en castellà")
	assert_true(sign_found, "La parada ha de tenir el rètol físic FRUTAS Y VERDURAS")
	# Nodes clau.
	var names: Array[String] = []
	for n in world.find_children("*", "", true, false):
		names.append(String(n.name))
	for expected in ["CasaRancheraEdifici", "CobertRanchero", "ParadaProductes",
			"PortaClos", "BassaAigua", "MoliDeVent", "Vaca", "Espantaocells"]:
		assert_true(names.has(expected), "Falta el node '%s' a la casa ranchera" % expected)
	var cow_count := 0
	for n in world.find_children("*", "", true, false):
		if n is RanchCow:
			cow_count += 1
	assert_eq(cow_count, 1, "Hi ha d'haver exactament una vaca al clos")
	# Cultius: 10 parcel·les (2 columnes x 5 files).
	var crop_names := {}
	for n in world.find_children("*", "", true, false):
		if n is Node3D and n.has_meta(&"fib_asset") \
				and String(n.name).begins_with("Ranch_RA_Crop"):
			crop_names[n.get_parent().get_parent()] = int(crop_names.get(n.get_parent().get_parent(), 0)) + 1
	# Comptem directament els wrappers de cultius dins Cultius.
	var crops_root := world.get_node_or_null("CasaRanchera/Cultius")
	assert_true(crops_root != null, "Ha d'existir el node Cultius")
	if crops_root != null:
		assert_eq(crops_root.get_child_count(), 10, "Hi ha d'haver 10 parcel·les de cultiu")
	# Fruites i verdures de Blender muntades a la parada.
	var stand_node := world.get_node_or_null("CasaRanchera/ParadaProductes")
	assert_true(stand_node != null, "Ha d'existir el node ParadaProductes")
	var produce_children := 0
	if stand_node != null:
		for child in stand_node.get_children():
			if child is Node3D and String(child.name).contains("RA_Produce"):
				produce_children += 1
	assert_true(produce_children >= 24,
		"La parada ha de mostrar les fruites i verdures GLB de Blender (%d)" % produce_children)
	# Tots els props del conjunt dins dels límits del poble i sense encavalcaments.
	var props: Array = []
	_collect_props(world, props)
	assert_true(props.size() >= 35, "La casa ranchera ha de tenir una colla de props (%d)" % props.size())
	for prop in props:
		var box := _subtree_aabb(prop as Node)
		var c := box.get_center()
		assert_true(c.x <= 81.8 and c.x >= -82.0, "%s ha de quedar dins el poble en X" % String((prop as Node).name))
		assert_true(c.z >= -102.0 and c.z <= 104.0, "%s ha de quedar dins el poble en Z" % String((prop as Node).name))
	for i in range(props.size()):
		var a := _subtree_aabb(props[i] as Node)
		for j in range(i + 1, props.size()):
			var b := _subtree_aabb(props[j] as Node)
			var inter := a.intersection(b)
			if inter.size.x >= MIN_OVERLAP and inter.size.y >= MIN_OVERLAP \
					and inter.size.z >= MIN_OVERLAP and _volume(inter) >= MIN_VOLUME:
				assert_true(false, "Encavalcament entre %s i %s (%s)" % [
					String((props[i] as Node).name), String((props[j] as Node).name),
					str(inter.size)])
				return
	# Paco i la parada: posició dins dels límits i a prop de la parada.
	assert_true(absf(RasoRanch.PACO_POSITION.x) <= 78.0
		and RasoRanch.PACO_POSITION.z >= -90.0 and RasoRanch.PACO_POSITION.z <= 100.0,
		"Paco ha de ser dins dels límits del poble")
	var dx := RasoRanch.PACO_POSITION.x - RasoRanch.STAND_POSITION.x
	var dz := RasoRanch.PACO_POSITION.z - RasoRanch.STAND_POSITION.z
	assert_true(Vector2(dx, dz).length() < 3.0,
		"Paco ha de ser darrere la parada, a menys de 3 m del taulell")
	# Col·lisions explícites: casa, cobert, porta i parada en tenen.
	var colliders := world.find_children("*", "StaticBody3D", true, false).size()
	assert_true(colliders >= 8,
		"Les estructures de la casa ranchera han de tenir col·lisions explícites (%d)" % colliders)


# ============================================================================
#  Vaca de Blender: esquelet, animacions, materials i comportament
# ============================================================================

func test_cow_glb_is_rigged_with_all_animations_and_pbr_textures() -> void:
	assert_true(ResourceLoader.exists(COW_MODEL), "Ha d'existir ranch_cow_model.gd")
	assert_true(FileAccess.file_exists(COW_GLB), "Ha d'existir cow.glb")
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var model := RanchCowModel.new()
	tree.root.add_child(model)
	track(model)
	assert_true(model.is_built(), "El model de la vaca s'ha de construir")
	var skel := model.skeleton()
	assert_true(skel != null, "La vaca ha de tenir Skeleton3D")
	if skel != null:
		assert_true(skel.get_bone_count() >= 18, "L'esquelet de la vaca ha de ser complet (%d ossos)" % skel.get_bone_count())
		var head_idx := skel.find_bone("Head")
		var tail_idx := skel.find_bone("Tail1")
		assert_true(head_idx >= 0, "L'esquelet ha de tenir el cap (Head)")
		assert_true(tail_idx >= 0, "L'esquelet ha de tenir la cua (Tail1)")
		if head_idx >= 0 and tail_idx >= 0:
			assert_true(skel.get_bone_rest(head_idx).origin.z < skel.get_bone_rest(tail_idx).origin.z,
				"La vaca ha de mirar cap a -Z (cap davant de la cua)")
	var ap := model.animation_player()
	assert_true(ap != null, "La vaca ha de tenir AnimationPlayer")
	assert_true(model.has_all_animations(), "Han d'existir Idle, Walk, Graze i Death")
	if ap != null:
		for anim_name in ["Idle", "Walk", "Graze"]:
			assert_true(ap.has_animation(anim_name), "Falta l'animació %s" % anim_name)
			if ap.has_animation(anim_name):
				assert_eq(ap.get_animation(anim_name).loop_mode, Animation.LOOP_LINEAR,
					"%s ha de ser en bucle" % anim_name)
				assert_gt(ap.get_animation(anim_name).length, 0.5,
					"%s ha de tenir durada visible" % anim_name)
		assert_true(ap.has_animation("Death"), "Falta l'animació Death")
		if ap.has_animation("Death"):
			assert_ne(ap.get_animation("Death").loop_mode, Animation.LOOP_LINEAR,
				"Death no ha de ser en bucle")
			assert_gt(ap.get_animation("Death").length, 1.5,
				"Death ha de tenir una durada visible")
	assert_eq(model.current_animation(), &"Idle", "La vaca comença en Idle")
	model.play_walk(0.75)
	assert_eq(model.current_animation(), &"Walk", "Caminar ha de reproduir Walk")
	model.play_graze()
	assert_eq(model.current_animation(), &"Graze", "Pasturar ha de reproduir Graze")
	model.play_idle()
	assert_eq(model.current_animation(), &"Idle", "Aturar-se ha de tornar a Idle")
	model.play_death()
	assert_true(model.is_dead(), "Després de play_death el model ha de quedar mort")
	assert_eq(model.current_animation(), &"Death", "Morir ha de reproduir Death")
	model.play_walk(0.75)
	assert_eq(model.current_animation(), &"Death", "Una vaca morta no ha de tornar a caminar")
	model._on_animation_finished(&"Death")
	assert_eq(model.current_animation(), &"Death", "La pose de Death s'ha de mantindre")
	if ap != null:
		assert_false(ap.is_playing(), "La pose de cadàver ha de quedar pausada")
	if skel != null:
		var root_idx_pose := skel.find_bone("Root")
		if root_idx_pose >= 0:
			var rest_o := skel.get_bone_rest(root_idx_pose).origin
			var pose_o := skel.get_bone_pose_position(root_idx_pose)
			var rest_q := skel.get_bone_rest(root_idx_pose).basis.get_rotation_quaternion()
			var pose_q := skel.get_bone_pose_rotation(root_idx_pose)
			assert_true(rest_o.distance_to(pose_o) > 0.15 or rest_q.angle_to(pose_q) > 0.5,
				"La pose final de Death ha de deixar el cos a terra")
	# Materials PBR amb textures incrustades (albedo, normals i rugositat).
	var found_pbr := false
	var hide_triplanar := false
	for sub in model.find_children("*", "MeshInstance3D", true, false):
		var mi := sub as MeshInstance3D
		if mi.mesh == null:
			continue
		for si in range(mi.mesh.get_surface_count()):
			var mat := mi.get_active_material(si) as StandardMaterial3D
			if mat != null and mat.resource_name == "MAT_CowHide":
				hide_triplanar = mat.uv1_triplanar
			if mat != null and mat.albedo_texture != null \
					and mat.normal_enabled and mat.normal_texture != null \
					and mat.roughness_texture != null:
				found_pbr = true
	assert_true(found_pbr, "La vaca ha de tenir materials PBR amb textures incrustades")
	assert_true(hide_triplanar, "La pell de la vaca s'ha de projectar en triplanar")
	assert_true(FileAccess.file_exists(COW_GLB + ".import"), "cow.glb ha de tenir .import")
	var import_text := _read_text(COW_GLB + ".import")
	assert_contains(import_text, "gltf/embedded_image_handling=2",
		"Les textures de la vaca han d'anar incrustades al GLB")


func test_cow_behaves_inside_its_pen() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var cow := RanchCow.new()
	cow.pen_center = Vector3(10.0, 0.0, 10.0)
	cow.pen_half = Vector2(3.0, 4.0)
	cow.position = Vector3(10.0, 0.2, 10.0)
	tree.root.add_child(cow)
	track(cow)
	assert_true(cow.cow_model() != null and cow.cow_model().is_built(),
		"RanchCow ha de construir el model de la vaca")
	assert_true(cow.is_inside_pen(cow.global_position),
		"La vaca ha de començar dins del clos")
	# Forcem un estat de pastura i comprovem que el model canvia d'animació.
	cow._enter_state(RanchCow.State.GRAZE, 5.0)
	assert_eq(cow.state_name(), "graze")
	assert_eq(cow.cow_model().current_animation(), &"Graze")
	cow._enter_state(RanchCow.State.IDLE, 2.0)
	assert_eq(cow.cow_model().current_animation(), &"Idle")
	# Simulem uns quants fotogrames: ha de romandre dins del clos.
	for i in range(180):
		cow._physics_process(1.0 / 60.0)
	assert_true(cow.is_inside_pen(cow.global_position),
		"La vaca no pot sortir del clos")
	# Pot caure morta i quedar-se a terra amb l'animació Death.
	cow.die()
	assert_true(cow.is_dead(), "Després de die() la vaca ha de quedar morta")
	assert_eq(cow.state_name(), "dead", "L'estat de la vaca morta ha de ser dead")
	assert_eq(cow.cow_model().current_animation(), &"Death",
		"En morir ha de reproduir l'animació Death")
	for i in range(90):
		cow._physics_process(1.0 / 60.0)
	assert_eq(cow.state_name(), "dead", "Una vaca morta no ha de reprendre la rutina")
	# Una parcel·la de prova: el molí de vent gira el rodet.
	var pump := RanchWindpump.new()
	pump.position = Vector3(40.0, 0.0, 40.0)
	tree.root.add_child(pump)
	track(pump)
	assert_true(pump.rotor() != null, "El molí de vent ha de tenir el rodet separat")
	if pump.rotor() != null:
		var before := pump.rotor().rotation.z
		pump._process(0.5)
		pump._process(0.5)
		assert_true(absf(pump.rotor().rotation.z - before) > 0.1,
			"El rodet del molí de vent ha de girar")


# ============================================================================
#  Paco: NPC únic sense diàleg, però venedor directe
# ============================================================================

func test_paco_is_unique_without_dialogue_but_direct_vendor() -> void:
	var paco: Dictionary = _sheets(RASO_SPAWNER)["Paco"]
	assert_eq(String(paco["id"]), "Paco", "El spawner ha de crear Paco amb el seu nom")
	assert_eq(StringName(paco["model_id"]), &"raso_rancher", "Paco ha de tenir model propi")
	assert_eq(StringName(paco["vendor_id"]), &"paco", "Paco ha de ser venedor directe")
	assert_eq(StringName(paco["dialogue_id"]), &"",
		"Paco encara no ha de tenir diàleg: l'usuari el donarà més endavant")
	assert_false(FileAccess.file_exists("res://dialogues/paco.json"),
		"Encara no hi ha d'existir dialogues/paco.json")
	assert_true(NPC.MODELS.has("raso_rancher"), "Falta el model raso_rancher a NPC.MODELS")
	var model_path := String(NPC.MODELS.get("raso_rancher", ""))
	assert_true(FileAccess.file_exists(model_path), "El model base de Paco ha d'existir")
	assert_true(CharacterStyleLibrary.has_role_profile("raso_rancher"),
		"Paco ha de tenir un perfil d'aspecte únic (raso_rancher)")
	var profile := CharacterStyleLibrary.profile_for("raso_rancher", "raso")
	assert_eq(String(profile.get("gender", "")), "home", "Paco ha de ser un home gran")
	assert_eq(int(profile.get("age", -1)), CharacterStyleLibrary.AGE_OLD, "Paco ha de ser gran")
	assert_true(ClothingLibrary.ITEMS.has(profile.get("top", &"")), "La peça de dalt de Paco ha d'existir")
	assert_true(ClothingLibrary.ITEMS.has(profile.get("bottom", &"")), "La peça de baix de Paco ha d'existir")
	assert_true(ClothingLibrary.ROLE_OUTFITS.has("raso_rancher"),
		"Falta el conjunt de roba de Paco a ROLE_OUTFITS")
	# El prompt i l'obertura directa de la botiga funcionen amb un NPC lleuger.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree")
		return
	var npc := VendorTestNPC.new()
	npc.display_name = "Paco"
	npc.model_id = &"raso_rancher"
	npc.dialogue_id = &""
	npc.vendor_id = &"paco"
	npc.sleeps_at_night = false
	npc.patrol_route = [Vector3.ZERO]
	tree.root.add_child(npc)
	track(npc)
	assert_true(npc.has_interaction(), "Paco ha de ser interactuable encara que no tingui diàleg")
	assert_eq(npc.interaction_prompt_text(), "Comprar [E]",
		"El prompt de Paco ha de ser Comprar [E]")
	assert_true(npc._prompt != null, "Paco ha de tenir el Label3D del prompt")
	if npc._prompt != null:
		assert_eq(npc._prompt.text, "Comprar [E]", "El prompt visible ha de dir Comprar [E]")
	# Prémer interact ha d'emetre shop_requested amb el venedor paco, sense diàleg.
	# Marquem modal obert perquè el HUD (si alguna altra suite n'ha deixat un) no
	# intenti obrir cap ShopScreen: el senyal de DialogueManager es comprova igual.
	DialogueManager.shop_requested.connect(_on_test_shop)
	GameState.modal_open = true
	_last_vendor = &""
	npc._interaction._start_dialogue()
	assert_eq(_last_vendor, &"paco", "Paco ha d'obrir directament la botiga paco")
	assert_true(DialogueManager.current_npc_id == &"", "No s'ha d'iniciar cap diàleg amb Paco")
	_last_vendor = &""
	DialogueManager.request_shop(&"paco")
	assert_eq(_last_vendor, &"paco", "DialogueManager.request_shop ha d'emetre el senyal")
	GameState.modal_open = false
	# Un NPC sense diàleg ni botiga continua sense prompt.
	var quiet := VendorTestNPC.new()
	quiet.display_name = "Mut"
	quiet.dialogue_id = &""
	quiet.sleeps_at_night = false
	tree.root.add_child(quiet)
	track(quiet)
	assert_false(quiet.has_interaction(), "Sense diàleg ni botiga no ha de ser interactuable")
	# Un NPC amb diàleg continua mostrant Parlar [E].
	var talker := VendorTestNPC.new()
	talker.display_name = "Cambrer"
	talker.dialogue_id = &"cambrer"
	talker.sleeps_at_night = false
	tree.root.add_child(talker)
	track(talker)
	assert_eq(talker.interaction_prompt_text(), "Parlar [E]",
		"Un NPC amb diàleg ha de mostrar Parlar [E]")


# ============================================================================
#  Botiga de Paco i aliments nous
# ============================================================================

func test_paco_sells_only_food_and_new_products_exist() -> void:
	assert_true(ShopManager.has_vendor(&"paco"), "ShopManager ha de tenir el venedor paco")
	assert_contains(ShopManager.vendor_name(&"paco"), "Paco", "El nom del venedor ha de ser Paco")
	var def: Dictionary = ShopManager.vendor_def(&"paco")
	var catalog: Dictionary = def.get("catalog", {})
	assert_true(catalog.size() >= 5, "Paco ha de vendre prou varietat de menjar")
	for item_id in catalog.keys():
		var item := ItemDB.by_id(StringName(item_id))
		assert_true(item != null, "L'objecte %s del catàleg ha d'existir" % item_id)
		if item != null:
			assert_true(item.is_food(), "%s ha de ser menjar" % item_id)
			assert_true(item.base_value > 0, "%s ha de tenir valor" % item_id)
			assert_true(item.icon != null, "%s ha de tenir icona" % item_id)
			assert_true(item.is_stackable(), "%s ha de ser apilable" % item_id)
			assert_true(Crafting.ration_yield_for(item) > 0, "%s ha de donar racions" % item_id)
		GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
		assert_gt(ShopManager.buy_price(&"paco", StringName(item_id)),
			ShopManager.sell_price(&"paco", StringName(item_id)),
			"compra > venda per a %s (Mercat 0)" % item_id)
		GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 100)
		assert_gt(ShopManager.buy_price(&"paco", StringName(item_id)),
			ShopManager.sell_price(&"paco", StringName(item_id)),
			"compra > venda per a %s (Mercat 100)" % item_id)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	var overrides: Dictionary = def.get("overrides", {})
	for item_id in overrides.keys():
		var ov: Dictionary = overrides[item_id]
		assert_true(not String(ov.get("note", "")).is_empty(),
			"El preu especial de %s ha de tenir nota" % item_id)
		assert_true(ov.has("buy_mult") or ov.has("sell_mult"),
			"El preu especial de %s ha de tenir multiplicador" % item_id)
	# Productes nous de la casa ranchera.
	for id in [&"llet", &"ous", &"formatge", &"verdures"]:
		var item := ItemDB.by_id(id)
		assert_true(item != null, "Ha d'existir l'aliment %s" % id)
		if item != null:
			assert_true(item.is_food(), "%s ha de ser menjar" % id)
			assert_true(item.icon != null, "%s ha de tenir icona" % id)
			assert_true(item.base_value > 0, "%s ha de valer Vaines" % id)
			assert_true(not item.description.is_empty(), "%s ha de tenir descripció" % id)
		assert_true(catalog.has(String(id)), "Paco ha de vendre %s" % id)
	var all_ids := {}
	for item in ItemDB.all():
		all_ids[item.id] = true
	for id in [&"llet", &"ous", &"formatge", &"verdures"]:
		assert_true(all_ids.has(id), "%s ha de sortir a ItemDB.all()" % id)


func test_paco_shop_buy_sell_and_daily_reset() -> void:
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	var initial: int = ShopManager.stock_of(&"paco", &"llet")
	assert_gt(initial, 0, "Paco ha de tindre llet a l'estoc inicial")
	GameState.add_vaines(100000)
	var price: int = ShopManager.buy_price(&"paco", &"llet")
	assert_true(ShopManager.buy_from_vendor(&"paco", &"llet", 2),
		"S'ha de poder comprar llet a Paco")
	assert_eq(ShopManager.stock_of(&"paco", &"llet"), initial - 2,
		"Comprar ha de baixar l'estoc de Paco")
	assert_eq(GameState.inventory.count_of(&"llet"), 2, "La llet ha d'arribar a l'inventari")
	assert_eq(GameState.inventory.vaines, 100000 - price * 2,
		"S'han de descomptar les Vaines")
	var sell_price: int = ShopManager.sell_price(&"paco", &"llet")
	assert_true(ShopManager.sell_to_vendor(&"paco", &"llet", 1),
		"S'ha de poder vendre llet a Paco")
	assert_eq(ShopManager.stock_of(&"paco", &"llet"), initial - 1,
		"El que li vens s'afegeix al seu estoc")
	assert_eq(GameState.inventory.count_of(&"llet"), 1, "Queda una unitat de llet")
	assert_eq(GameState.inventory.vaines, 100000 - price * 2 + sell_price,
		"Paco ha de pagar el preu de venda")
	# El reset diari restaura l'estoc base de Paco.
	ShopManager.last_reset_day = ShopManager.current_day() - 1
	ShopManager._reset_if_new_day()
	assert_eq(ShopManager.stock_of(&"paco", &"llet"), initial,
		"El reset diari ha de restaurar l'estoc base de Paco")

## Fitxes que crea un spawner, indexades pel nom visible.
func _sheets(path: String) -> Dictionary:
	var spawner: Node = (load(path) as GDScript).new()
	var out := {}
	for sheet in spawner.call("full_roster"):
		out[String(sheet["display_name"])] = sheet
	spawner.free()
	return out
