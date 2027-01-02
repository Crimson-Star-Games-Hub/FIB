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
## Cada quant un guarda o soldat busca un enemic natural de l'altre bàndol.
const FACTION_ENEMY_SCAN_INTERVAL := 0.45
## Distància a què deixa de perseguir un enemic natural que s'ha allunyat.
const FACTION_ENEMY_DROP_RANGE := 45.0
## Grup de les coses que el jugador defensa (el camió d'una caravana): qui porta arma de foc hi dispara. Són
## cossos amb `is_dead()` i `take_damage_from()`.
const DEFENDED_GROUP := &"defended"
## Compten com si fossin més a prop: és el que han vingut a buscar.
const DEFENDED_PULL := 0.6

var npc: NPC
var npc_attack_timer := 0.0
## Blanc actual d'un NPC hostil (el jugador o un acompanyant proper).
var combat_target: Node3D = null
var _combat_target_timer := 0.0
## Combat natural entre guardes/soldats de bàndols contraris (CdE i SGH):
## és independent de si l'NPC és hostil al jugador.
var _faction_target: NPC = null
var _faction_combat := false
var _faction_scan_left := 0.0
## Ruta de patrulla guardada en tornar-se hostil per poder-la restaurar.
var patrol_route_saved: Array = []


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Torna l'NPC hostil: deixa de patrullar, passa a la capa d'enemics (perquè
## el raycast del jugador el pugui encertar) i comença a perseguir-lo.
func make_hostile(unaware := false) -> void:
	if npc._dead or npc._hostile or npc.is_companion:
		return
	if npc._away:
		# És fora de l'escena: quedaria invisible però sòlid. Ho serà en tornar.
		npc._hostile_when_back = true
		return
	npc._hostile_when_back = false
	# Si estava en un combat natural entre faccions, ara el prioritza el
	# combat contra el jugador i els seus acompanyants.
	if _faction_combat or _faction_target != null:
		npc._tactics.disengage()
		clear_faction_combat()
	npc.clear_player_immunity()
	npc._routine.wake_for_event()
	# Un NPC que es defensa deixa de fugir: el pànic és només per als qui no
	# planten cara.
	npc._fear.drop_fear()
	npc._nav.reset()
	npc._hostile = true
	if unaware:
		npc._awareness.take_post()
	else:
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
	npc._tactics.on_hit(applied)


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
	var armed := (npc._hostile or npc.is_companion or _faction_combat) and not npc._dead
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
		return NPC.FACTION_SIGHT_RANGE * NPC.CROUCH_SIGHT_MULT \
			* Perception.crouch_sight_factor(npc._game_state())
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
	npc._tactics.disengage()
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


## Tria blanc i hi lluita. Com s'hi acosta i quan colpeja ho decideix
## `npc_tactics.gd`; si l'ha perdut de vista, el busca `npc_awareness.gd`.
func hostile_tick(delta: float) -> void:
	if npc._dead:
		return
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	npc_attack_timer = maxf(0.0, npc_attack_timer - delta)
	_select_hostile_target(delta)
	var target := combat_target if is_instance_valid(combat_target) and not _target_is_dead(combat_target) else null
	if npc._march.tick(delta, target):
		npc._advance_intimidation(delta, false)
		return
	if target == null:
		npc._advance_intimidation(delta, false)
		npc._tactics.disengage()
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	var target_is_player := target.is_in_group("player")
	if target_is_player:
		npc._player = target
		if not npc._awareness.pursue_tick(delta, target):
			npc._advance_intimidation(delta, false)
			npc._tactics.disengage()
			return
	npc._advance_intimidation(delta, target_is_player)
	npc._tactics.fight(target, delta)


## Va per `who` i no es distreu amb ningú més durant aquests segons.
func focus(who: Node3D, seconds: float) -> void:
	if who != null and not _player_is_invisible() and _same_floor(who):
		combat_target = who
		_combat_target_timer = seconds


## Cert si l'NPC és un guarda o soldat d'un dels dos bàndols naturals (CdE o
## SGH). Els civils, els personatges sense facció de guerra i els qui no
## poden atacar no hi entren.
func is_faction_soldier() -> bool:
	if npc._dead or npc._away or npc._sleeping or npc.attack_damage <= 0.0:
		return false
	if npc.war_side() == &"":
		return false
	return npc.faction_guard or npc.troop or Faction.war_side(npc.combat_team) != &""


## Cert mentre l'NPC lluita contra un enemic natural de l'altre bàndol.
func in_faction_combat() -> bool:
	return _faction_combat


## Blanc natural actual (per a proves i diagnòstic).
func faction_target() -> NPC:
	return _faction_target


## Atura el combat natural sense tocar la rutina (en morir o passar a aliat).
func clear_faction_combat() -> void:
	_faction_target = null
	_faction_combat = false
	_faction_scan_left = 0.0


## Cert si un atac amb `attacker_team` ve d'un enemic natural del bàndol.
func is_natural_enemy_attack(attacker_team: StringName) -> bool:
	var mine := npc.war_side()
	var theirs := Faction.war_side(attacker_team)
	return mine != &"" and theirs != &"" and mine != theirs


## Un membre del bàndol contrari li ha fet mal: respon contra ell (o contra
## el soldat enemic proper) sense tornar-se hostil al jugador.
func respond_to_faction_attack(attacker: Node3D, attacker_team: StringName) -> void:
	if npc._dead or npc.is_companion or npc._hostile:
		return
	var foe := attacker as NPC
	if foe == null or not foe.is_faction_soldier() or foe.war_side() == npc.war_side():
		if Faction.war_side(attacker_team) != &"":
			foe = _nearest_faction_enemy_of_side(Faction.war_side(attacker_team))
		else:
			foe = null
	if foe == null:
		return
	if _faction_combat and _faction_target == foe:
		return
	if _faction_combat:
		npc._tactics.disengage()
	_faction_target = foe
	_begin_faction_combat()


## Tria un blanc enemic natural de l'altre bàndol, encara que no sigui hostil
## al jugador.
func force_faction_target(target: NPC) -> void:
	if npc._dead or npc._hostile or npc.is_companion:
		return
	if target == null or not target.is_faction_soldier() or target.war_side() == npc.war_side():
		return
	if _faction_combat and _faction_target != target:
		npc._tactics.disengage()
	_faction_target = target
	_begin_faction_combat()


## Un tic del combat natural entre CdE i SGH. Retorna cert si s'ha encarregat
## del moviment i dels atacs de l'NPC.
func faction_combat_tick(delta: float) -> bool:
	if not is_faction_soldier() or npc._hostile or npc.is_companion:
		_leave_faction_combat()
		return false
	if npc._modal_open():
		if _faction_combat:
			npc.velocity.x = 0.0
			npc.velocity.z = 0.0
			return true
		return false
	npc_attack_timer = maxf(0.0, npc_attack_timer - delta)
	if _faction_target != null and not _faction_target_valid():
		npc._tactics.disengage()
		_faction_target = null
	_faction_scan_left = maxf(0.0, _faction_scan_left - delta)
	if _faction_target == null or _faction_scan_left <= 0.0:
		_faction_scan_left = FACTION_ENEMY_SCAN_INTERVAL
		var found := _nearest_faction_enemy()
		if found != null and found != _faction_target:
			if _faction_combat:
				npc._tactics.disengage()
			_faction_target = found
			_begin_faction_combat()
	if _faction_target == null:
		_leave_faction_combat()
		return false
	if not _faction_combat:
		_begin_faction_combat()
	npc._tactics.fight(_faction_target, delta)
	return true


func _begin_faction_combat() -> void:
	if _faction_combat or _faction_target == null:
		return
	_faction_combat = true
	npc._routine.wake_for_event()
	npc._fear.drop_fear()
	npc._nav.reset()
	npc_attack_timer = 0.0
	npc.reset_intimidation()
	if npc._prompt != null:
		npc._prompt.visible = false
	sync_combat_equipment()


func _leave_faction_combat() -> void:
	if not _faction_combat and _faction_target == null:
		return
	clear_faction_combat()
	npc._tactics.disengage()
	npc_attack_timer = 0.0
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	npc._nav.reset()
	sync_combat_equipment()
	if npc._prompt != null:
		npc._prompt.visible = (npc._player_nearby and not npc._away and not npc._going_home
			and npc.has_interaction() and not npc.is_talking() and not npc._hostile
			and not npc.is_companion and not npc._gather_active and not npc._chaos_active
			and not npc._fleeing)
	if npc.is_inside_tree():
		npc._routine.resume()


func _faction_target_valid() -> bool:
	if _faction_target == null or not is_instance_valid(_faction_target):
		return false
	if _faction_target.is_dead() or _faction_target.is_away():
		return false
	if not _faction_target.is_faction_soldier():
		return false
	if _faction_target.war_side() == npc.war_side():
		return false
	if absf(_faction_target.global_position.y - npc.global_position.y) > TARGET_FLOOR_TOLERANCE:
		return false
	return npc.global_position.distance_to(_faction_target.global_position) <= FACTION_ENEMY_DROP_RANGE


## Soldat enemic natural viu, a prop, al mateix pis i amb el raig lliure.
func _nearest_faction_enemy() -> NPC:
	if not npc.is_inside_tree():
		return null
	var side := npc.war_side()
	if side == &"":
		return null
	var best: NPC = null
	var best_dist := INF
	for node in npc.get_tree().get_nodes_in_group("npcs"):
		var other := node as NPC
		if other == null or other == npc or other.is_dead() or other.is_away():
			continue
		if not other.is_faction_soldier() or other.war_side() == side:
			continue
		if absf(other.global_position.y - npc.global_position.y) > TARGET_FLOOR_TOLERANCE:
			continue
		var d := npc.global_position.distance_to(other.global_position)
		if d > NPC.FACTION_SIGHT_RANGE or d >= best_dist:
			continue
		if not has_clear_shot_to(other):
			continue
		best = other
		best_dist = d
	return best


func _nearest_faction_enemy_of_side(side: StringName) -> NPC:
	if side == &"" or not npc.is_inside_tree():
		return null
	var best: NPC = null
	var best_dist := INF
	for node in npc.get_tree().get_nodes_in_group("npcs"):
		var other := node as NPC
		if other == null or other == npc or other.is_dead() or other.is_away():
			continue
		if not other.is_faction_soldier() or other.war_side() != side:
			continue
		if absf(other.global_position.y - npc.global_position.y) > TARGET_FLOOR_TOLERANCE:
			continue
		var d := npc.global_position.distance_to(other.global_position)
		if d > NPC.FACTION_SIGHT_RANGE or d >= best_dist:
			continue
		if not has_clear_shot_to(other):
			continue
		best = other
		best_dist = d
	return best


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
		if npc._npc_combat != null and npc._npc_combat.is_ranged(npc.combat_weapon):
			for node: Node3D in npc.get_tree().get_nodes_in_group(DEFENDED_GROUP):
				var d := npc.global_position.distance_to(node.global_position) * DEFENDED_PULL
				if d < best_dist and not _target_is_dead(node):
					best_dist = d
					best = node
		# Un soldat hostil al jugador també és enemic natural dels soldats de
		# l'altre bàndol: si en veu un, també el pot triar.
		if npc.war_side() != &"":
			for node in npc.get_tree().get_nodes_in_group("npcs"):
				var foe := node as NPC
				if foe == null or foe == npc or foe.is_dead() or foe.is_away():
					continue
				if not foe.is_faction_soldier() or foe.war_side() == npc.war_side():
					continue
				if absf(foe.global_position.y - npc.global_position.y) > TARGET_FLOOR_TOLERANCE:
					continue
				if not has_clear_shot_to(foe):
					continue
				var d := npc.global_position.distance_to(foe.global_position)
				if d < best_dist:
					best_dist = d
					best = foe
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
## (brandament) o arma a distància (tret amb traça i possible fallada). El mal del
## tret és immediat; el del cop arriba quan l'animació connecta (`npc_tactics.gd`).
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
	if not ranged:
		npc._tactics.begin_strike(aim)
	elif hit:
		deal_damage(aim)


## Mal de l'arma actual contra `who` (sense blanc, el jugador).
func deal_damage(who: Node3D) -> void:
	if who == null or not is_instance_valid(who) or who.is_in_group("player"):
		_deal_damage_to_player()
	else:
		_deal_damage_to_npc_target(who)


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
	# Un aliat amb equip `player` que en realitat és de la CdE o de la SGH no
	# ha de fer passar el seu atac per un crim del jugador.
	if attacker_team == &"player" and npc.is_companion and npc.war_side() != &"":
		attacker_team = npc.war_side()
	if target is NPC:
		target.call("take_damage_from", dtype, npc.attack_damage, attacker_team, npc)
	else:
		target.call("take_damage_from", dtype, npc.attack_damage, attacker_team)


## Cert si el raig des dels ulls de l'NPC fins al pit del blanc no queda tallat
## per parets, mobles o altres personatges.
func has_clear_shot_to(target: Node3D) -> bool:
	if target == null or not is_instance_valid(target) or not npc.is_inside_tree():
		return false
	return shot_blocker(target) == null


## El que tapa el tret cap al blanc (paret, moble o company), o null.
func shot_blocker(target: Node3D) -> Node:
	var from := npc.global_position + Vector3(0.0, SIGHT_EYE_HEIGHT, 0.0)
	var to := target.global_position + Vector3(0.0, _target_height(target), 0.0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [npc.get_rid()]
	var blocker := npc.get_world_3d().direct_space_state.intersect_ray(query) \
		.get("collider") as Node
	if blocker == target or (blocker != null and target.is_in_group("player")
			and blocker.is_in_group("player")):
		return null
	return blocker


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
