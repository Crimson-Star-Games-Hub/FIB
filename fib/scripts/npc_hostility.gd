extends RefCounted
## Hostilitat d'un `NPC`: tornar-se hostil, veure el jugador, triar blanc i atacar.
## La part visual i sonora de les armes és a `NpcCombat`.

const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")

## Alçada dels ulls de l'NPC i del pit del jugador per al raig de visió.
const SIGHT_EYE_HEIGHT := 1.55
const SIGHT_TARGET_HEIGHT := 1.2
## Ajupit, el jugador només els ensenya el que sobresurt d'aquesta alçada.
const SIGHT_CROUCHED_HEIGHT := 0.75
## Diferència vertical màxima entre l'NPC i el jugador perquè es considerin
## a la mateixa planta i pugui targetar-lo/perseguir-lo. Evita que un NPC de
## la planta de dalt ataqui el jugador de sota a través del forjat.
const TARGET_FLOOR_TOLERANCE := 2.2
## Diferència vertical màxima perquè un atac cos a cos connecti (a més de la
## línia lliure sense forjat, parets ni mobles al mig).
const MELEE_HEIGHT_TOLERANCE := 1.6
## Alçada i radi aproximats del cos de l'NPC, per calibrar els bigotis del
## mòdul de navegació (coincideixen amb la càpsula de `_build_collision`).
const NAV_BODY_HEIGHT := 1.8
const NAV_BODY_RADIUS := 0.35
## Radi de cerca del blanc hostil del jugador o dels acompanyants.
const HOSTILE_TARGET_SCAN_INTERVAL := 0.45

var npc: NPC
var npc_attack_timer := 0.0
## Blanc actual d'un NPC hostil (el jugador o un acompanyant proper).
var combat_target: Node3D = null
var _combat_target_timer := 0.0
## Ruta de patrulla guardada en tornar-se hostil per poder-la restaurar.
var patrol_route_saved: Array = []


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Torna l'NPC hostil: deixa de patrullar, passa a la capa d'enemics (perquè
## el raycast del jugador el pugui encertar) i comença a perseguir-lo.
func make_hostile() -> void:
	if npc._dead or npc._hostile or npc.is_companion:
		return
	if npc._away:
		# És fora de l'escena: quedaria invisible però sòlid. Ho serà en tornar.
		npc._hostile_when_back = true
		return
	npc._hostile_when_back = false
	npc._routine.wake_for_event()
	# Un NPC que es defensa deixa de fugir: el pànic és només per als qui no
	# planten cara.
	npc._fleeing = false
	npc._flee_hidden = false
	npc._nav.reset()
	npc._hostile = true
	npc._awareness.begin_combat()
	npc_attack_timer = 0.0
	npc.reset_intimidation()
	sync_combat_equipment()
	patrol_route_saved = npc.patrol_route.duplicate()
	npc.patrol_route = []
	npc.collision_layer = 3  # capa 1 (món/jugador) + capa 2 (enemics)
	if npc._prompt != null:
		npc._prompt.visible = false


## Torna l'NPC hostil perquè la seva facció està en alerta i t'ha vist. Queda
## marcat per poder-lo calmar quan la facció perdi el contacte visual.
func make_hostile_from_faction() -> void:
	if npc._dead or npc._hostile:
		return
	npc._hostile_by_faction = true
	npc.make_hostile()


## L'animador reacciona al cop amb una sotragada segons el tipus de mal i la
## direcció des de la qual arriba (perquè el tors reculi cap al costat oposat).
func react_to_hit(damage_type: StringName, applied: float) -> void:
	if npc._animator == null:
		return
	var from_dir := Vector3(0.0, 0.0, 1.0)
	if npc._body.skeleton != null and npc.is_inside_tree():
		var p := npc._player_node()
		if p != null:
			var local := npc._body.skeleton.global_transform.affine_inverse() * p.global_position
			local.y = 0.0
			if local.length_squared() > 0.0001:
				from_dir = local.normalized()
	var strength := clampf(0.6 + applied / 18.0, 0.6, 1.5)
	npc._animator.play_hit(damage_type, from_dir, strength)


## Canvia l'arma de combat en calent (per exemple el ganivet d'en Jonatan) i
## actualitza el model si ja és hostil.
func set_combat_weapon(weapon_id: StringName) -> void:
	npc.combat_weapon = weapon_id
	if npc._hostile and not npc._dead:
		sync_combat_equipment()


## Equipa o guarda l'arma i posa l'animador en postura de combat/apuntar.
func sync_combat_equipment() -> void:
	if npc._animator == null or npc._npc_combat == null:
		return
	var armed := (npc._hostile or npc.is_companion) and not npc._dead
	npc._npc_combat.equip(npc.combat_weapon, armed)
	npc._animator.set_combat_ready(armed)
	npc._animator.set_aiming(armed and npc._npc_combat.is_ranged(npc.combat_weapon))


## Avisa el director de pànic perquè els neutrals que hi ha a prop del punt de
## l'agressió fugin. Els guàrdies queden fora del pànic i responen amb
## `FactionAlert`.
func alert_neutral_bystanders() -> void:
	var director := npc._panic_director()
	if director == null or not director.has_method("provoke"):
		return
	var threat := npc.global_position
	var player := npc._player_node()
	if player != null:
		threat = player.global_position
	director.provoke(npc, threat)


## Marca de manera persistent que el jugador ha atacat aquest NPC. Així el món
## pot recordar-ho en tornar a l'escena (per exemple, el sergent de l'Ajuntament
## exigeix deixar les armes si has agredit l'Alcalde o els seus guàrdies).
##
## Només porten aquest flag l'Alcalde, en Carlos, els guàrdies de l'Ajuntament i
## el Sargento: agredir-los fa fracassar l'encàrrec de l'Alcalde. Pegar a un
## veí alerta la guàrdia, però no tanca la missió principal.
func set_attack_flag() -> void:
	if npc.attack_flag == &"":
		return
	var dm := npc._dialogue_manager()
	if dm != null and dm.has_method("set_flag"):
		dm.set_flag(String(npc.attack_flag), true)
	var qm := npc._quest_manager()
	if qm != null and npc.faction == &"raso":
		qm.fail_quest(&"despertar", "HAS ATACAT ELS HOMES DE L'ALCALDE")


## Avisa la facció que l'NPC ha estat atacat (o que ha començat un combat per
## diàleg), perquè els guàrdies que et vegin s'hi afegeixin.
func provoke_faction_alert() -> void:
	if npc.faction == &"":
		return
	var alert := npc._faction_alert()
	if alert != null:
		alert.provoke(npc.faction)


## Contacte visual amb el jugador: dins de l'abast i amb el raig lliure de
## parets i mobles. Els altres NPC també tapen la visió.
func has_line_of_sight_to_player() -> bool:
	if npc._dead or npc._away or npc._sleeping or not npc.visible or not npc.is_inside_tree() or _player_is_invisible():
		return false
	var player := npc._player_node()
	if player == null:
		return false
	var origin := npc.global_position + Vector3(0.0, SIGHT_EYE_HEIGHT, 0.0)
	var target := player.global_position + Vector3(0.0, _target_height(player), 0.0)
	if origin.distance_to(target) > effective_sight_range():
		return false
	var space := npc.get_world_3d().direct_space_state
	if space == null:
		return false
	var query := PhysicsRayQueryParameters3D.create(origin, target, 1)
	query.exclude = [npc.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false
	var collider = hit.get("collider")
	return collider is Node and (collider as Node).is_in_group("player")


## Abast visual efectiu: els guàrdies veuen menys lluny el jugador ajupit i res
## amb la trampa d'invisibilitat activa.
func effective_sight_range() -> float:
	if _player_is_invisible():
		return 0.0
	if player_is_crouching():
		var range := NPC.FACTION_SIGHT_RANGE * NPC.CROUCH_SIGHT_MULT
		var gs := npc._game_state()
		if gs != null and gs.has_method("has_talent") \
				and bool(gs.call("has_talent", Talent.PAS_SILENCIOS)):
			range *= Talent.CROUCH_DETECTION_MULT
		return range
	return NPC.FACTION_SIGHT_RANGE


## Cert si el jugador té activada la trampa d'invisibilitat.
func _player_is_invisible() -> bool:
	if not npc.is_inside_tree():
		return false
	var gs := npc.get_tree().root.get_node_or_null("GameState")
	return gs != null and bool(gs.get("cheat_invisible"))


func _target_height(target: Node3D) -> float:
	return SIGHT_CROUCHED_HEIGHT if target.is_in_group("player") and player_is_crouching() \
		else SIGHT_TARGET_HEIGHT


## Cert si el jugador actual està ajupit. Consulta el mètode `is_crouching()`
## del controlador del jugador, sense acoblar l'NPC a la classe Player.
func player_is_crouching() -> bool:
	var player := npc._player_node()
	return player != null and player.has_method("is_crouching") and bool(player.call("is_crouching"))


## La facció ha perdut el contacte visual: recupera la patrulla i el prompt.
## Només afecta els NPC que s'havien tornat hostils per l'alerta de facció.
func calm_from_faction() -> void:
	if npc._dead or not npc._hostile or not npc._hostile_by_faction:
		return
	npc._hostile_by_faction = false
	npc._hostile = false
	npc.reset_intimidation()
	npc._nav.reset()
	npc_attack_timer = 0.0
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	npc.collision_layer = 1
	sync_combat_equipment()
	npc.patrol_route = patrol_route_saved.duplicate()
	npc._patrol_i = 0
	npc._wait_t = 0.0
	npc._routine.resume()
	if npc._prompt != null:
		npc._prompt.visible = (npc._player_nearby and not npc._away and not npc._going_home
			and npc.has_interaction()
			and not npc.is_talking()
			and not npc._gather_active
			and not npc._chaos_active
			and not npc._fleeing)


## Persecució i atac contra el jugador o un acompanyant proper. L'NPC s'atura a
## `attack_range` i ataca cada `attack_cooldown` segons; si el blanc s'allunya,
## el persegueix rodejant obstacles amb `ChaseNavigation`.
func hostile_tick(delta: float) -> void:
	if npc._dead:
		return
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	npc_attack_timer = maxf(0.0, npc_attack_timer - delta)
	_select_hostile_target(delta)
	var target := combat_target
	if target == null or not is_instance_valid(target) or _target_is_dead(target):
		npc._advance_intimidation(delta, false)
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	var target_is_player := target.is_in_group("player")
	if target_is_player:
		npc._player = target
		if not npc._awareness.pursue_tick(delta, target):
			npc._advance_intimidation(delta, false)
			return
	npc._advance_intimidation(delta, target_is_player)
	var to: Vector3 = target.global_position - npc.global_position
	to.y = 0.0
	var dist := to.length()
	var desired: Vector3 = to / dist if dist > 0.001 else Vector3.FORWARD
	var ranged: bool = npc._npc_combat != null and npc._npc_combat.is_ranged(npc.combat_weapon)
	var reach := npc.attack_range
	if npc._npc_combat != null:
		reach = npc._npc_combat.attack_reach(npc.attack_range, npc.ranged_attack_range, npc.combat_weapon)
	var clear_shot := has_clear_shot_to(target)
	var vertical_ok := true
	if not ranged:
		vertical_ok = absf(target.global_position.y - npc.global_position.y) <= MELEE_HEIGHT_TOLERANCE
	var can_strike := clear_shot and vertical_ok
	var should_move := dist > reach or not vertical_ok
	if not clear_shot and dist > 0.5:
		should_move = true
	if should_move:
		# Ruta evitant obstacles (llits, caixes, parets...): el mateix ventall
		# de bigotis que fan servir els gossos mutants.
		sync_nav(target)
		var move_dir := npc._nav.direction(desired, delta)
		npc.velocity.x = move_dir.x * npc.chase_speed
		npc.velocity.z = move_dir.z * npc.chase_speed
		# Mentre rodeja mira cap on camina; en línia recta, mira el blanc.
		if absf(desired.angle_to(move_dir)) > deg_to_rad(45.0):
			desired = move_dir
	else:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._nav.reset()
		if npc_attack_timer <= 0.0 and can_strike:
			npc_attack_timer = npc.attack_cooldown
			perform_combat_attack(target)
	if dist > 0.05:
		var yaw := atan2(-desired.x, -desired.z)
		npc.rotation.y = lerp_angle(npc.rotation.y, yaw, minf(1.0, delta * 8.0))


## Tria el blanc hostil: el jugador o l'acompanyant viu més proper del mateix
## pis. Es recalcula periòdicament per repartir els atacs quan hi ha aliats.
func _select_hostile_target(delta: float) -> void:
	_combat_target_timer = maxf(0.0, _combat_target_timer - delta)
	if combat_target != null and is_instance_valid(combat_target) \
			and not _target_is_dead(combat_target) and _combat_target_timer > 0.0 \
			and _same_floor(combat_target):
		return
	_combat_target_timer = HOSTILE_TARGET_SCAN_INTERVAL
	var best: Node3D = npc._player_node()
	if best != null and (_player_is_invisible() or not _same_floor(best)):
		best = null
	var best_dist := INF
	if best != null:
		best_dist = npc.global_position.distance_to(best.global_position)
	if npc.is_inside_tree():
		for node in npc.get_tree().get_nodes_in_group("companions"):
			var ally := node as NPC
			if ally == null or ally == npc or ally.is_dead() or not ally.is_companion:
				continue
			if absf(ally.global_position.y - npc.global_position.y) > NPC.COMPANION_CATCHUP_HEIGHT:
				continue
			var d := npc.global_position.distance_to(ally.global_position)
			if d < best_dist:
				best_dist = d
				best = ally
	combat_target = best


## Cert si `node` és a la mateixa planta (o prou a prop en vertical, com en
## pujar una escala) per ser perseguit o atacat. Evita atacs a través del
## forjat entre plantes de l'Ajuntament o de qualsevol edifici.
func _same_floor(node: Node3D) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return absf(node.global_position.y - npc.global_position.y) <= TARGET_FLOOR_TOLERANCE


func _target_is_dead(target: Node3D) -> bool:
	if target == null or not is_instance_valid(target):
		return true
	if target.has_method("is_dead"):
		return bool(target.call("is_dead"))
	return false


## Executa un atac segons l'arma equipada: puny (braços), arma cos a cos
## (brandament) o arma a distància (tret amb traça i possible fallada).
func perform_combat_attack(target: Node3D = null) -> void:
	var aim := target
	if aim == null or not is_instance_valid(aim):
		aim = combat_target
	if aim == null or not is_instance_valid(aim):
		aim = npc._player
	var ranged: bool = npc._npc_combat != null and npc._npc_combat.is_ranged(npc.combat_weapon)
	var hit := true
	if ranged:
		hit = randf() <= clampf(npc.ranged_hit_chance, 0.0, 1.0)
	var target_pos := npc.global_position
	if aim != null and is_instance_valid(aim):
		target_pos = aim.global_position + Vector3(0.0, 1.15, 0.0)
	if npc._npc_combat != null:
		npc._npc_combat.play_attack(npc.combat_weapon, target_pos, hit)
	elif npc._animator != null:
		npc._animator.play_attack(NpcWeaponLibraryScript.attack_animation_for(npc.combat_weapon))
	if ranged and not hit:
		return
	if aim == null or not is_instance_valid(aim) or aim.is_in_group("player"):
		_deal_damage_to_player()
	else:
		_deal_damage_to_npc_target(aim)


## Aplica el mal de l'atac actual amb el tipus de mal de l'arma (Plom, Rovell,
## Voltage o Violència) i la intimidació activa.
func _deal_damage_to_player() -> void:
	var gs := npc._game_state()
	if gs == null:
		return
	var amount := npc.attack_damage * npc.intimidation_damage_multiplier()
	var dtype: StringName = Attribute.VIOLENCIA
	if npc._npc_combat != null:
		dtype = npc._npc_combat.damage_type_for(npc.combat_weapon)
	var applied: float = gs.take_damage(dtype, amount, npc.global_position)
	# El cop que provoca la intimidació encara es rep sencer.
	if applied > 0.0:
		npc.try_intimidate()


## Ataca un acompanyant (o qualsevol NPC contrari) amb el tipus i la potència
## de l'arma equipada.
func _deal_damage_to_npc_target(target: Node3D) -> void:
	if target == null or not is_instance_valid(target):
		return
	if not target.has_method("take_damage_from"):
		return
	var dtype: StringName = Attribute.VIOLENCIA
	if npc._npc_combat != null:
		dtype = npc._npc_combat.damage_type_for(npc.combat_weapon)
	var attacker_team := npc.combat_team
	if attacker_team == &"":
		attacker_team = npc.faction if npc.faction != &"" else &"enemy"
	target.call("take_damage_from", dtype, npc.attack_damage, attacker_team)


## Cert si el raig des dels ulls de l'NPC fins al pit del blanc no queda tallat
## per parets, mobles o altres personatges.
func has_clear_shot_to(target: Node3D) -> bool:
	if target == null or not is_instance_valid(target):
		return false
	if not npc.is_inside_tree():
		return false
	var space := npc.get_world_3d().direct_space_state
	if space == null:
		return true
	var from := npc.global_position + Vector3(0.0, SIGHT_EYE_HEIGHT, 0.0)
	var to := target.global_position + Vector3(0.0, _target_height(target), 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [npc.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return true
	var collider = hit.get("collider")
	if collider == target:
		return true
	return target.is_in_group("player") and collider is Node \
		and (collider as Node).is_in_group("player")


## Cert si el raig fins al pit del jugador no queda tallat (compatibilitat).
func _has_clear_shot_to_player() -> bool:
	var player := npc._player_node()
	return has_clear_shot_to(player)


## Sincronitza el mòdul de navegació amb la silueta de l'NPC i l'objectiu
## actuals (els bigotis han de fer els raycasts des d'aquest cos).
func sync_nav(target: Node3D = null) -> void:
	npc._nav.sync(npc, NAV_BODY_HEIGHT, NAV_BODY_RADIUS, npc.collision_mask)
	npc._nav.target = target if target != null else npc._player_node()
	npc._nav.goal_distance = INF
