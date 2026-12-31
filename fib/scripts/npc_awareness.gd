extends RefCounted
## Percepció d'un `NPC` que et busca: un hostil que t'ha perdut de vista o un
## guàrdia que va a mirar d'on ve un soroll. Els estats són els de `Perception`,
## compartits amb els gossos; aquí hi ha el que cal per moure un NPC.

## Radi en què un NPC hostil et sent caminar (metres).
const HEARING_RANGE := 8.0
## Distància al lloc de guàrdia a partir de la qual hi torna.
const POST_DISTANCE := 0.8

const Barks := preload("res://scripts/combat_barks.gd")

## Quan et troba, avisa els companys hostils que et busquen fins a aquí (metres).
const CALL_RANGE := 16.0
## Llocs de més que mira després de l'últim on t'ha vist, i com els tria: cap on
## anaves, i si no, al voltant.
const EXTRA_SPOTS := 2
const SPOT_DISTANCE := 5.0
## Segons que mira cada lloc abans d'anar al següent.
const SPOT_LOOK_TIME := 1.7

var npc: NPC
var senses := Perception.new()
## Cert mentre un guàrdia pacífic va a mirar un soroll.
var investigating := false
## Lloc i orientació on era en tornar-se hostil: hi torna si es rendeix.
var _post := Vector3.ZERO
var _look_yaw := 0.0
## Cap on corries l'última vegada que t'ha vist.
var _heading := Vector3.ZERO
var _spots_left := 0
var _look_t := 0.0


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## L'NPC s'ha tornat hostil: sap on ets.
func begin_combat() -> void:
	investigating = false
	_post = npc.global_position if npc.is_inside_tree() else npc.position
	if npc.is_inside_tree():
		SoundCues.notify(npc, "%s t'ataca" % npc.display_name, npc.global_position)
	var player := npc._player_node()
	senses.enter_combat(player.global_position if player != null and player.is_inside_tree() else _post)


## Es queda vigilant on és, sense saber encara que hi ha ningú.
func take_post() -> void:
	investigating = false
	_post = npc.global_position if npc.is_inside_tree() else npc.position
	senses.reset()


## Cert si té el jugador a la vista: raig lliure i, si no està ja en combat,
## dins del con de visió.
func sees_player() -> bool:
	if not npc.has_line_of_sight_to_player():
		return false
	if npc.is_hostile() and senses.in_combat():
		return true
	var player := npc._player_node()
	if player == null:
		return true
	return Perception.notices(npc, player.global_position, npc._hostility.player_is_crouching())


## Un tic d'un NPC hostil contra el jugador. Retorna cert si encara el persegueix;
## si l'ha perdut, el mou buscant-lo (o de tornada) i retorna fals.
func pursue_tick(delta: float, player: Node3D) -> bool:
	if npc.relentless:
		return true
	var sees := false
	if senses.in_combat():
		sees = npc.global_position.distance_to(player.global_position) \
			<= Perception.COMBAT_SIGHT_RANGE and npc._hostility.has_clear_shot_to(player)
	else:
		sees = sees_player()
	var before := senses.state
	senses.update(delta, sees, _hears(player), player.global_position)
	if senses.in_combat():
		if before != Perception.State.COMBAT:
			call_for_help(player.global_position)
			Barks.say(npc, Barks.SPOTTED)
		if player is CharacterBody3D and sees:
			_heading = Vector3((player as CharacterBody3D).velocity.x, 0.0,
				(player as CharacterBody3D).velocity.z)
		return true
	if before == Perception.State.COMBAT:
		_spots_left = EXTRA_SPOTS
		Barks.say(npc, Barks.LOST)
	elif before == Perception.State.SEARCHING and senses.state == Perception.State.CALM:
		Barks.say(npc, Barks.GIVE_UP)
	_search_tick(delta)
	return false


## Els companys del mateix bàndol que et busquen o fan guàrdia a prop venen cap
## aquí. No ho saben tot: venen al lloc on t'ha vist, i allà et busquen.
func call_for_help(where: Vector3) -> void:
	if (npc.faction == &"" and npc.colla == &"") or not npc.is_inside_tree():
		return
	var called := false
	for node in npc.get_tree().get_nodes_in_group("npcs"):
		var ally := node as NPC
		if ally == null or ally == npc or ally.faction != npc.faction or ally.colla != npc.colla \
				or ally.global_position.distance_to(npc.global_position) > CALL_RANGE \
				or ally.is_in_combat():
			continue
		if ally.is_hostile() or ally.faction_guard:
			ally.hear_noise(where)
			called = true
	if called and npc._animator != null:
		npc._animator.play_gesture(&"point", 1.1)


## Lloc que es mira mentre busca, o null.
func look_point() -> Variant:
	if not senses.is_alerted():
		return null
	if not senses.arrived:
		return senses.last_known + Vector3.UP * 1.3
	var yaw := _look_yaw + senses.look_offset() * 1.3
	return npc.global_position + Vector3(-sin(yaw) * 5.0, 1.5, -cos(yaw) * 5.0)


## Un soroll fort (un tret) en un lloc: l'hostil hi va; el guàrdia, també.
func hear(where: Vector3) -> void:
	if npc._dead or npc._sleeping or npc._away or npc.is_companion:
		return
	if npc._hostile:
		senses.hear(where)
		return
	if not npc.faction_guard or npc._fleeing or npc._gather_active or npc._chaos_active \
			or npc._speaking or npc.is_talking():
		return
	if not investigating:
		senses.reset()
	investigating = true
	senses.hear(where)


## Un tic d'un guàrdia pacífic que va a mirar un soroll. En acabar, torna.
func investigate_tick(delta: float) -> void:
	if npc._modal_open():
		_stop()
		return
	senses.update(delta, false, false, senses.last_known)
	if senses.is_alerted():
		_search_tick(delta)
		return
	investigating = false
	npc._nav.reset()
	npc._routine.start_return_to_post()


func _hears(player: Node3D) -> bool:
	var gs := npc._game_state()
	if gs != null and bool(gs.get("cheat_invisible")):
		return false
	var silent := gs != null and gs.has_method("has_talent") \
		and bool(gs.call("has_talent", Talent.PAS_SILENCIOS))
	var noise := Perception.footstep_noise(player, silent)
	return noise > 0.0 and npc.global_position.distance_to(player.global_position) \
		<= HEARING_RANGE * noise


func _search_tick(delta: float) -> void:
	match senses.state:
		Perception.State.SUSPICIOUS:
			_stop()
			_look_yaw = _yaw_to(senses.last_known)
			_turn(_look_yaw, delta)
		Perception.State.SEARCHING:
			if senses.arrived:
				_look_t += delta
				if _spots_left > 0 and _look_t >= SPOT_LOOK_TIME:
					_try_next_spot()
					return
				_stop()
				_turn(_look_yaw + senses.look_offset(), delta)
			elif _walk_to(senses.last_known, Perception.SEARCH_ARRIVE_DISTANCE, delta):
				_look_yaw = npc.rotation.y
				_look_t = 0.0
				senses.arrive()
		_:
			_walk_to(_post, POST_DISTANCE, delta)


## Endevina on has anat: primer, cap on corries; després, un racó del voltant.
func _try_next_spot() -> void:
	_spots_left -= 1
	_look_t = 0.0
	var way := _heading.normalized() if _heading.length() > 0.5 \
		else Vector3.BACK.rotated(Vector3.UP, randf() * TAU)
	_heading = Vector3.ZERO
	npc._hostility.sync_nav()
	npc._nav.target = null
	var dir := npc._nav.best_free_direction(way)
	if npc._nav.clearance(dir) < 1.5:
		return
	senses.hear(npc.global_position + dir * SPOT_DISTANCE)


## Camina cap a un punt esquivant obstacles. Cert si ja hi és.
func _walk_to(goal: Vector3, stop: float, delta: float) -> bool:
	var to := goal - npc.global_position
	to.y = 0.0
	if to.length() <= stop:
		_stop()
		return true
	npc._hostility.sync_nav()
	npc._nav.target = null
	var dir := npc._nav.direction(to.normalized(), delta)
	var speed := npc.chase_speed * Perception.SEARCH_SPEED_FACTOR
	npc.velocity.x = dir.x * speed
	npc.velocity.z = dir.z * speed
	_turn(atan2(-dir.x, -dir.z), delta)
	return false


func _stop() -> void:
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	npc._nav.reset()


func _yaw_to(where: Vector3) -> float:
	var to := where - npc.global_position
	return atan2(-to.x, -to.z)


func _turn(yaw: float, delta: float) -> void:
	npc.rotation.y = lerp_angle(npc.rotation.y, yaw, minf(1.0, delta * 8.0))
