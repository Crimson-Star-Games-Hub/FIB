extends RefCounted
## Mort d'un `NPC`: caiguda, cadàver persistent, botí i roba que se'n pot treure.

const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")
const HumanRagdoll := preload("res://scripts/human_ragdoll.gd")

## Alçada (metres) a què queda l'eix del cos ajagut: mig gruix del pit.
const LYING_HEIGHT := 0.15
## Quant s'abaixa el cos perquè, assegut, les natges toquin a terra.
const SEATED_DROP := 0.86
const SEATED := &"assegut"
## Caiguda animada: quant baixa el cos quan cedeixen els genolls, i segons que
## triguen a cedir i a tocar a terra (van amb `CharacterBodyPoses.death`).
const BUCKLE_DROP := 0.27
const BUCKLE_TIME := 0.28
const FALL_TIME := 0.52
## Més lluny de la càmera, la caiguda és animada i no amb física.
const RAGDOLL_DISTANCE := 35.0
## Empenta (m/s) que un cop mortal de força 1 dona al cos.
const RAGDOLL_PUSH := 1.7

# Cadàver saquejable creat en morir (CorpseLoot).
const CORPSE_LOOT_EMPTY_CHANCE := 0.45
const CORPSE_LOOT_MIN_ITEMS := 1
const CORPSE_LOOT_MAX_ITEMS := 2
const CORPSE_LOOT_COUNT_MIN := 1
const CORPSE_LOOT_COUNT_MAX := 2
## Vaines que porta un humà normal dins del cadàver (item `vaines`, 4-15).
## Els NPCs amb una quantitat fixa (per exemple l'Alcalde, 250) sobreescriuen
## `vaines_drop` amb un valor >= 0.
const VAINES_DROP_MIN := 4
const VAINES_DROP_MAX := 15

## Trets que li quedaven a qui portava una arma de foc: el cadàver els deixa.
const WEAPON_AMMO_MIN := 5
const WEAPON_AMMO_MAX := 10

var npc: NPC
var _settled := false
var _convulse_time := 0.0
var _rest_pos := Vector3.ZERO
var _rest_rot := Vector3.ZERO
var corpse_loot: CorpseLoot = null
var corpse_top_id: StringName = &""
var corpse_bottom_id: StringName = &""
## Ranura -> id de l'armadura, el barret i la màscara que duia en morir.
var corpse_gear: Dictionary = {}


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Mort pel brot del virus: atura la patrulla i fa caure el cos a terra.
## Amb `convulse`, el cadàver es convulsiona uns segons abans de quedar-se
## quiet. El cadàver reposa a terra i no es mou ni travessa el sòl (s'atura la
## física perquè la gravetat no l'estiri avall, evitant el no-clip).
func die(convulse: bool = false) -> void:
	if npc._dead:
		return
	# Un cadàver ha de quedar visible encara que l'NPC estigués dormint.
	npc._routine.wake_for_event()
	npc._seat.release(true)
	npc._dead = true
	npc._hostile = false
	if npc.is_companion:
		npc.remove_from_group("companions")
	npc.set_speaking(false)
	AudioDirector.play_impact(&"flesh", npc.global_position)
	if npc.death_flag != &"":
		var dm := npc._dialogue_manager()
		if dm != null and dm.has_method("set_flag"):
			dm.set_flag(String(npc.death_flag), true)
			# Si l'Alcalde mor, el poble també queda sense líder: els diàlegs
			# que reaccionen a `alcalde_marxat` han de continuar funcionant.
			if npc.death_flag == &"alcalde_mort":
				dm.set_flag("alcalde_marxat", true)
	npc._persist_death()
	_prepare_corpse_state()
	if npc._animator != null:
		npc._animator.play_death(convulse, _death_variant_for_pos())
	if convulse or not _fall_loose():
		_lay_down(convulse)
	npc._spawn_corpse_loot()
	npc.died.emit(npc)


## Variant de caiguda estable per posició (perquè el cadàver persistent surti
## amb la mateixa pose final que quan va morir).
func _death_variant_for_pos() -> int:
	return int(floor(absf(npc.global_position.x * 7.0 + npc.global_position.z * 13.0))) % 2


## Atura la rutina, el combat i la col·lisió d'un NPC que ha mort. Compartit
## entre la mort en joc (`die`) i la reconstrucció en carregar l'escena
## (`become_corpse`).
func _prepare_corpse_state() -> void:
	# El cadàver ha de quedar visible i present encara que l'NPC hagi mort
	# adormit o absent per horari (amagat amb `hide_actor`): sense això, el
	# cos i el seu `CorpseLoot` (fill d'aquest node) no es veuen ni es poden
	# saquejar.
	npc.visible = true
	npc._away = false
	npc._sleeping = false
	npc._going_home = false
	npc._returning_to_post = false
	if npc._body != null and npc._body.has_method("_show_model"):
		npc._body.call("_show_model")
	npc.reset_intimidation()
	npc._hostility.clear_faction_combat()
	npc._tactics.disengage()
	if npc._character != null:
		# La caiguda es veu sencera encara que l'NPC mori lluny.
		npc._character.process_mode = Node.PROCESS_MODE_INHERIT
		npc._character.set_pose_step(1)
	npc._gather_active = false
	npc._chaos_active = false
	npc._fleeing = false
	npc._flee_hidden = false
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	npc.patrol_route = []
	npc._player_nearby = false
	npc._speaking = false
	if npc._animator != null:
		npc._animator.set_talking(false)
		npc._animator.set_aiming(false)
		npc._animator.set_combat_ready(false)
	if npc._npc_combat != null:
		npc._npc_combat.equip(npc.combat_weapon, false)
	if npc._body.animation_player != null:
		# El cadàver ha de quedar quiet: si no, es quedaria reproduint el Walk.
		npc._body.animation_player.stop(true)
		npc._body.current_anim = ""
	if npc._prompt != null:
		npc._prompt.visible = false
	if npc._name_label != null:
		npc._name_label.visible = false
	if npc._detection_area != null:
		npc._detection_area.monitoring = false
	# Deixa de xocar amb res (es pot passar per sobre del cadàver) i atura la
	# física perquè el cos no caigui pel terra ni continuï patrullant.
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.set_physics_process(false)


## Converteix l'NPC en cadàver persistent en carregar l'escena: mateixa pose
## final que `_lay_down`, però sense animació ni so.
func become_corpse() -> void:
	if npc._dead:
		return
	npc._dead = true
	npc._hostile = false
	_prepare_corpse_state()
	var seated := npc.corpse_pose == SEATED
	if seated:
		npc.position.y -= SEATED_DROP
	else:
		npc.position.y += LYING_HEIGHT
		npc.rotation.x = deg_to_rad(-90.0)
	_rest_pos = npc.position
	_rest_rot = npc.rotation
	_settled = true
	if npc._animator != null:
		npc._animator.set_dead_pose(_death_variant_for_pos(), seated)
	if npc._character != null:
		npc._character.refresh_pose_now()
	npc._spawn_corpse_loot()


## Desa la mort de l'NPC persistent a `GameState` (posició i orientació).
## Amb `at`, desa aquella posició: la pelvis on el ragdoll s'ha aturat, perquè
## en recarregar l'escena el cadàver surti on ha quedat, no on era dret.
func persist_death(at: Variant = null) -> void:
	if npc.persistent_id == &"" or not npc.is_inside_tree():
		return
	var gs := npc._game_state()
	if gs != null and gs.has_method("mark_enemy_dead"):
		var scene_path := ""
		var current := npc.get_tree().current_scene
		if current != null:
			scene_path = current.scene_file_path
		var pos := npc.global_position if at == null else (at as Vector3)
		gs.mark_enemy_dead(npc.persistent_id, pos, npc.rotation.y, scene_path)


## Taula d'objectes del cadàver d'aquest NPC (per defecte, el botí general).
func corpse_loot_table() -> Array:
	return ItemDB.loot_pool()


## Quantitat de Vaines en mà que porta el cadàver: fixa si `vaines_drop` >= 0,
## o aleatòria entre 4 i 15 per als humans normals.
func vaines_carried() -> int:
	if npc.vaines_drop >= 0:
		return npc.vaines_drop
	return randi_range(VAINES_DROP_MIN, VAINES_DROP_MAX)


## Arma que portava: la que tenia posada o la del seu rol (un cadàver
## reconstruït en carregar l'escena no arriba a equipar-se'n cap).
func _carried_weapon_id() -> StringName:
	if npc.combat_weapon != &"" or not npc.use_default_weapon:
		return npc.combat_weapon
	return NpcWeaponLibraryScript.default_for(npc.model_id, npc.dialogue_id)


## Crea la zona de saqueig del cadàver perquè es pugui escorcollar amb la
## mateixa pantalla de botí que els contenidors.
func spawn_corpse_loot() -> void:
	if corpse_loot != null and is_instance_valid(corpse_loot):
		return
	if not npc.is_inside_tree():
		return
	var entries := LootContainer.generate_entries(
		corpse_loot_table(), CORPSE_LOOT_MIN_ITEMS, CORPSE_LOOT_MAX_ITEMS,
		CORPSE_LOOT_COUNT_MIN, CORPSE_LOOT_COUNT_MAX, CORPSE_LOOT_EMPTY_CHANCE
	)
	var carried := vaines_carried()
	if carried > 0:
		entries.append({"id": ItemDB.VAINES_ITEM_ID, "count": carried})
	var weapon := ItemDB.by_id(_carried_weapon_id())
	if npc.drops_weapon and weapon != null:
		entries.append({"id": weapon.id, "count": 1})
	var ammo := Combat.ammo_id(weapon)
	if ammo != &"":
		var rounds := randi_range(WEAPON_AMMO_MIN, WEAPON_AMMO_MAX)
		entries.append({"id": ammo,
			"count": ceili(float(rounds) / Combat.rounds_per_ammo(weapon))})
	for id in npc.carried_items:
		entries.append({"id": StringName(id), "count": 1})
	# La roba que porta l'NPC també és botí: en agafar-la del cadàver, la peça
	# desapareix del cos fins a deixar-lo en roba interior (estil Fallout).
	# Els ids de la peça original es conserven per poder sincronitzar el model
	# amb el botí en reconstruir un cadàver persistent.
	if corpse_top_id.is_empty():
		corpse_top_id = npc.top_item
	if corpse_bottom_id.is_empty():
		corpse_bottom_id = npc.bottom_item
	for gear_id: StringName in corpse_gear.values():
		entries.push_front({"id": gear_id, "count": 1})
	if not corpse_bottom_id.is_empty() and ItemDB.by_id(corpse_bottom_id) != null:
		entries.push_front({"id": corpse_bottom_id, "count": 1})
	if not corpse_top_id.is_empty() and ItemDB.by_id(corpse_top_id) != null:
		entries.push_front({"id": corpse_top_id, "count": 1})
	var loot := CorpseLoot.new()
	var title := npc.display_name if not npc.display_name.is_empty() else "persona"
	# Els NPCs amb `persistent_id` conserven el botí del cadàver entre escenes,
	# igual que els enemics persistents (clau `corpse_<id>`).
	var persist := npc.persistent_id != &""
	var state_id := StringName("corpse_%s" % String(npc.persistent_id)) if persist else &""
	loot.configure(title, entries, state_id, persist)
	loot.top_level = true
	npc.add_child(loot)
	loot.global_position = npc.global_position + Vector3(0.0, SEATED_DROP if npc.corpse_pose == SEATED else 0.05, 0.0)
	loot.item_taken.connect(_on_corpse_item_taken)
	loot.item_put.connect(_on_corpse_item_put)
	corpse_loot = loot
	if persist:
		loot.persist_now()
	_sync_corpse_clothing_to_loot()


## Sincronitza la roba visible del cadàver amb el botí que li queda: en
## reconstruir un cadàver persistent, la roba ja presa no ha de tornar a sortir
## al cos, i la que s'hi hagi tornat a deixar sí que s'hi ha de veure.
func _sync_corpse_clothing_to_loot() -> void:
	if npc._character == null or corpse_loot == null or not is_instance_valid(corpse_loot):
		return
	var has_top := false
	var has_bottom := false
	var left: Array[StringName] = []
	for raw in corpse_loot.loot_entries():
		if not (raw is Dictionary):
			continue
		var id := StringName((raw as Dictionary).get("id", &""))
		left.append(id)
		if not corpse_top_id.is_empty() and id == corpse_top_id:
			has_top = true
		elif not corpse_bottom_id.is_empty() and id == corpse_bottom_id:
			has_bottom = true
	if not corpse_top_id.is_empty():
		if has_top and npc.top_item != corpse_top_id:
			npc._character.set_top_item(corpse_top_id)
			npc.top_item = corpse_top_id
		elif not has_top and not npc.top_item.is_empty():
			npc._character.remove_top()
			npc.top_item = &""
	if not corpse_bottom_id.is_empty():
		if has_bottom and npc.bottom_item != corpse_bottom_id:
			npc._character.set_bottom_item(corpse_bottom_id)
			npc.bottom_item = corpse_bottom_id
		elif not has_bottom and not npc.bottom_item.is_empty():
			npc._character.remove_bottom()
			npc.bottom_item = &""
	for slot: StringName in corpse_gear:
		_wear_gear(slot, left.has(corpse_gear[slot]))


## Posa o treu del cos una peça d'equipament que duia en morir.
func _wear_gear(slot: StringName, worn: bool) -> void:
	if worn == npc.gear_items.has(slot):
		return
	npc._character.set_gear_item(slot, corpse_gear[slot] if worn else &"")
	if worn:
		npc.gear_items[slot] = corpse_gear[slot]
	else:
		npc.gear_items.erase(slot)


func _on_corpse_item_taken(id: StringName, _count: int) -> void:
	if npc._character == null:
		return
	if id == corpse_top_id:
		npc._character.remove_top()
		npc.top_item = &""
	if id == corpse_bottom_id:
		npc._character.remove_bottom()
		npc.bottom_item = &""
	if corpse_gear.values().has(id):
		_wear_gear(corpse_gear.find_key(id), false)


func _on_corpse_item_put(id: StringName, _count: int) -> void:
	if npc._character == null:
		return
	if id == corpse_top_id and npc.top_item.is_empty():
		npc._character.set_top_item(id)
		npc.top_item = id
	elif id == corpse_bottom_id and npc.bottom_item.is_empty():
		npc._character.set_bottom_item(id)
		npc.bottom_item = id
	elif corpse_gear.values().has(id):
		_wear_gear(corpse_gear.find_key(id), true)


## Caiguda amb física, si hi ha qui la vegi de prop. Fals si no es pot.
func _fall_loose() -> bool:
	if npc._animator == null or npc._body.skeleton == null or not npc.is_inside_tree():
		return false
	var skel: Skeleton3D = npc._body.skeleton
	var camera := npc.get_viewport().get_camera_3d()
	if camera == null or not HumanRagdoll.has_bones(skel) \
			or camera.global_position.distance_to(npc.global_position) > RAGDOLL_DISTANCE:
		return false
	npc._animator.go_limp()
	var ragdoll := HumanRagdoll.new()
	npc.add_child(ragdoll)
	var moving := Vector3(npc.velocity.x, 0.0, npc.velocity.z)
	var push: Vector3 = skel.global_basis.orthonormalized() * npc._animator.last_push()
	ragdoll.begin(skel, moving, push * RAGDOLL_PUSH)
	ragdoll.settled.connect(_on_ragdoll_settled)
	return true


## El botí s'agafa d'on ha quedat el cos, no d'on era dret; el cadàver
## persistent també es desa on s'ha aturat el ragdoll.
func _on_ragdoll_settled(where: Vector3) -> void:
	if corpse_loot != null and is_instance_valid(corpse_loot):
		corpse_loot.global_position = Vector3(where.x, where.y - 0.1, where.z)
	persist_death(where)
	npc.set_process(false)


## Fa caure el cos endavant fins a quedar estirat a terra. El pivot es puja a
## l'alçada del tors perquè, en rotar, el cos reposi sobre el terra en lloc
## d'enfonsar-s'hi (o de quedar surant a l'aire).
func _lay_down(convulse: bool) -> void:
	# Primer els genolls cedeixen (petita pujada del tors) i tot seguit el cos
	# cau endavant fins a quedar estirat; l'animador plega els membres alhora.
	var base_y := npc.position.y
	var tw := npc.create_tween()
	tw.set_trans(Tween.TRANS_QUAD)
	tw.tween_property(npc, "position:y", base_y - BUCKLE_DROP, BUCKLE_TIME).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(npc, "position:y", base_y + LYING_HEIGHT, FALL_TIME).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(npc, "rotation:x", deg_to_rad(-90.0), FALL_TIME).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		_rest_pos = npc.position
		_rest_rot = npc.rotation
		_settled = true
		if convulse:
			_convulse_time = 2.6
	)


## Convulsions: mentre dura `_convulse_time` sacseja el cadàver al voltant de
## la posició de repòs, i després el deixa quiet (i atura el processament).
func settle_tick(delta: float) -> void:
	if _convulse_time > 0.0:
		_convulse_time -= delta
		var t := float(Time.get_ticks_msec()) / 1000.0
		npc.position = _rest_pos + Vector3(
			sin(t * 42.0) * 0.06,
			0.0,
			cos(t * 47.0) * 0.06
		)
		npc.rotation = _rest_rot + Vector3(
			sin(t * 33.0) * 0.07,
			sin(t * 29.0) * 0.05,
			cos(t * 37.0) * 0.07
		)
	elif _settled:
		npc.position = npc.position.lerp(_rest_pos, minf(1.0, delta * 10.0))
		npc.rotation = npc.rotation.lerp(_rest_rot, minf(1.0, delta * 10.0))
		if npc.position.distance_to(_rest_pos) < 0.001 and (npc.rotation - _rest_rot).length() < 0.001:
			npc.set_process(false)
