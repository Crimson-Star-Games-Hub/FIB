extends RefCounted
## Rutina d'un `NPC`: casa i nit, franges horàries, presència i tornada al lloc.
## Els valors que es configuren (`schedule`, `home_position`...) són a `NPC`.

## Distància a la porta de casa on l'NPC ja considera que hi ha arribat.
const HOME_ARRIVE_DISTANCE := 1.0
## Temps màxim (en segons reals) per arribar a casa abans de desaparèixer
## igualment. Evita que un NPC es quedi encallat contra una paret tota la nit.
const HOME_WALK_TIMEOUT := 60.0
## Distància al lloc de feina o de vida diürna per donar-lo per assolit.
const POST_ARRIVE_DISTANCE := 0.4
const POST_YAW_TOLERANCE := 0.05
## Distància a què el jugador ja no s'adona que algú canvia de lloc.
const UNSEEN_DISTANCE := 25.0
## Temps màxim per tornar al lloc de dia abans de reprendre la rutina igualment.
const POST_WALK_TIMEOUT := 60.0

var npc: NPC
var _home_walk_t := 0.0
var _return_post_t := 0.0
var _base_route: Array = []
var _base_speed := 0.0
var _base_wait := 0.0
var _base_day_position: Variant = null
var _base_rotation_y := 0.0
var _base_pose: StringName = &""
## Orientació de la franja actual (la d'un banc, si s'hi ha d'asseure).
var _band_yaw := 0.0


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Desa la patrulla i la postura pròpies, per tornar-hi fora de cap franja.
func capture_base() -> void:
	_base_route = npc.patrol_route.duplicate()
	_base_speed = npc.patrol_speed
	_base_wait = npc.patrol_wait
	_base_day_position = npc.day_position
	_base_rotation_y = npc.rotation.y
	_band_yaw = npc.rotation.y
	_base_pose = npc.daily_pose


func connect_day_night() -> void:
	var clock := _day_night()
	if clock == null:
		return
	if clock.has_signal("phase_changed") \
			and not clock.phase_changed.is_connected(_on_day_phase_changed):
		clock.phase_changed.connect(_on_day_phase_changed)
	if clock.has_signal("hour_changed") \
			and not clock.hour_changed.is_connected(_on_day_night_hour_changed):
		clock.hour_changed.connect(_on_day_night_hour_changed)
	if clock.has_signal("time_skipped") \
			and not clock.time_skipped.is_connected(_on_time_skipped):
		clock.time_skipped.connect(_on_time_skipped)


## Ha passat una estona de cop: ja és a casa o al lloc que li toca.
func _on_time_skipped(_hours: float) -> void:
	if npc._dead or npc._hostile or npc.is_companion or npc._away or npc._gather_active \
			or npc._chaos_active or npc.is_talking():
		return
	if npc._fleeing:
		npc.calm_from_fear()
	if npc._sleeping or should_sleep_now():
		if not npc._sleeping:
			sleep_at_home()
		return
	npc._going_home = false
	npc._returning_to_post = false
	if npc.day_position is Vector3:
		npc._seat.release(false)
		npc.global_position = npc.day_position
		npc.rotation.y = _band_yaw
		npc._patrol_i = 0
		npc._wait_t = 0.0
		if npc._seat.wanted:
			npc._seat.start_seated(npc.day_position, _band_yaw)


func _day_night() -> Node:
	if not npc.is_inside_tree():
		return null
	var tree := npc.get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


## Cert si l'hora del joc cau dins d'algun interval [inici, final) de `ranges`.
static func is_in_hour_ranges(hour: float, ranges: Array) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in ranges:
		if not (raw is Array) or (raw as Array).size() < 2:
			continue
		var start := fposmod(float(raw[0]), 24.0)
		var end := fposmod(float(raw[1]), 24.0)
		if start <= end:
			if h >= start and h < end:
				return true
		elif h >= start or h < end:
			return true
	return false


## Cert si l'NPC ha de ser fora de l'escena segons `presence_hours`/`absence_hours`.
func is_absent_by_schedule() -> bool:
	if npc.presence_hours.is_empty() and npc.absence_hours.is_empty():
		return false
	var clock := _day_night()
	if clock == null:
		return false
	var hour := float(clock.get("time_of_day"))
	if not npc.presence_hours.is_empty() and not is_in_hour_ranges(hour, npc.presence_hours):
		return true
	if not npc.absence_hours.is_empty() and is_in_hour_ranges(hour, npc.absence_hours):
		return true
	return false


## Cert si aquest NPC ha d'anar a dormir quan es fa fosc.
func should_sleep_now() -> bool:
	if not npc.sleeps_at_night or npc.faction_guard or npc._dead or npc._hostile or npc._fleeing:
		return false
	if npc.home_position == null or not (npc.home_position is Vector3):
		return false
	var clock := _day_night()
	if clock == null or not clock.is_night():
		return false
	# Els esdeveniments del brot (pànic o concentració) manen sobre la rutina.
	return not npc._gather_active and not npc._chaos_active


## El rellotge ha canviat de fase: de nit cap a casa; de dia, despertar.
func _on_day_phase_changed(is_night: bool) -> void:
	if npc._dead:
		return
	if is_night:
		if npc._away:
			# Si és fora de l'escena (per exemple a l'església) i es fa fosc,
			# passa la nit a casa directament; de matí hi despertarà.
			if should_sleep_now():
				sleep_at_home()
			return
		if should_sleep_now():
			_begin_going_home()
	elif npc._sleeping or npc._going_home:
		_wake_up()


## Ha canviat l'hora: comprova si l'NPC ha d'aparèixer o desaparèixer i si
## comença una altra franja de la seva rutina diària.
func _on_day_night_hour_changed(hour: int, _day: int) -> void:
	_update_schedule_presence()
	apply_schedule_band(false, float(hour) + 0.01)


## Cert si la franja `band` conté l'hora indicada.
static func band_matches_hour(band: Dictionary, hour: float) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in band.get("hours", []) as Array:
		if not (raw is Array) or (raw as Array).size() < 2:
			continue
		var start := fposmod(float(raw[0]), 24.0)
		var end := fposmod(float(raw[1]), 24.0)
		if start <= end:
			if h >= start and h < end:
				return true
		elif h >= start or h < end:
			return true
	return false


## Franja activa de `schedule` per a l'hora donada (buit si no n'hi ha cap).
func active_schedule_band(hour: float) -> Dictionary:
	for raw in npc.schedule:
		if raw is Dictionary and band_matches_hour(raw as Dictionary, hour):
			return raw as Dictionary
	return {}


## Aplica la franja de rutina que toca. Amb `immediate` (en néixer l'escena)
## col·loca l'NPC directament al lloc de la franja; si no, el fa caminar cap
## al nou destí com fa amb la tornada al lloc de dia.
func apply_schedule_band(immediate: bool, hour_override: float = -1.0) -> void:
	if npc.schedule.is_empty() and npc.daily_pose == _base_pose and not npc.sits_on_bench:
		return
	var hour := hour_override
	if hour < 0.0:
		var clock := _day_night()
		if clock != null:
			hour = float(clock.get("time_of_day"))
		else:
			hour = 12.0
	var band := active_schedule_band(hour) if not npc.schedule.is_empty() else {}
	var new_pos: Variant = _base_day_position
	var new_route: Array = _base_route.duplicate()
	var new_speed := _base_speed
	var new_wait := _base_wait
	var new_pose := _base_pose
	var new_yaw := _base_rotation_y
	var new_activity := &""
	var on_bench := bool(band.get("bench", false)) if not band.is_empty() else npc.sits_on_bench
	if not band.is_empty():
		if band.has("position") and band["position"] is Vector3:
			new_pos = band["position"] as Vector3
		if band.has("route") and band["route"] is Array:
			new_route = (band["route"] as Array).duplicate()
		new_speed = float(band.get("speed", new_speed))
		new_wait = float(band.get("wait", new_wait))
		new_pose = StringName(band.get("pose", &"")) if band.get("pose", null) != null else &""
		new_yaw = float(band.get("yaw", new_yaw))
		new_activity = StringName(band.get("activity", &""))
	var pose_changed := new_pose != npc.daily_pose
	var target_changed := false
	if new_pos is Vector3:
		var target: Vector3 = new_pos as Vector3
		var old_pos: Variant = npc.day_position
		if not immediate and old_pos is Vector3 \
				and (old_pos as Vector3).distance_to(target) > POST_ARRIVE_DISTANCE:
			target_changed = true
		npc.day_position = target
	npc.patrol_route = new_route
	npc.patrol_speed = new_speed
	npc.patrol_wait = new_wait
	npc.daily_pose = new_pose
	npc.current_activity = new_activity
	_band_yaw = new_yaw
	if immediate and npc.day_position is Vector3 and not npc._away:
		npc.global_position = npc.day_position as Vector3
		npc.rotation.y = new_yaw
		if on_bench:
			npc._seat.start_seated(npc.global_position, new_yaw)
	elif target_changed and npc.is_inside_tree() and not npc._dead and not npc._away \
			and not npc._sleeping and not npc._going_home and not npc._hostile and not npc._fleeing \
			and not npc.is_companion:
		start_return_to_post()
		npc._interaction.convo_hold = false
		npc._interaction.convo_walk_target = null
		npc._wait_t = 0.0
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
	elif not immediate and not target_changed and not npc._away and not npc._sleeping \
			and npc._patrol_i >= npc.patrol_route.size():
		npc._patrol_i = 0
	npc._seat.wanted = on_bench
	if pose_changed:
		sync_daily_pose(false)


## Canvia la postura quotidiana (work/sit/lean) i l'aplica a l'animador.
func set_daily_pose(pose: StringName) -> void:
	npc.daily_pose = pose
	sync_daily_pose(false)


func sync_daily_pose(moving: bool) -> void:
	if npc._animator == null:
		return
	var want: StringName = &""
	if not moving and npc.daily_pose != &"" and not npc._dead and not npc._hostile and not npc._fleeing \
			and not npc.is_companion \
			and (not npc._seat.wanted or npc._seat.is_in_control()):
		want = npc.daily_pose
	npc._animator.tuck_legs = npc.tuck_legs
	npc._animator.set_pose(want)


## Aplica l'horari de presència: amaga l'NPC fora de les seves hores o el fa
## tornar quan li toca. Si torna de nit, se'n va directament a dormir.
func _update_schedule_presence() -> void:
	if not npc.is_inside_tree() or npc._dead or npc._hostile or npc._fleeing or npc._gather_active or npc._chaos_active:
		return
	if is_absent_by_schedule():
		_set_away(true)
		return
	if npc._away:
		_set_away(false)
		if npc._hostile:
			return
		if should_sleep_now():
			sleep_at_home()
		elif npc.day_position is Vector3:
			var to_post: Vector3 = (npc.day_position as Vector3) - npc.global_position
			to_post.y = 0.0
			if to_post.length() > POST_ARRIVE_DISTANCE:
				start_return_to_post()
			elif npc._seat.wanted:
				npc._seat.start_seated(npc.day_position, _band_yaw)


## Marca l'NPC com a absent (fora de l'escena) o el torna a mostrar.
func _set_away(away: bool) -> void:
	if npc._away == away:
		return
	npc._away = away
	if away:
		hide_actor()
	else:
		if npc._sleeping:
			return
		_show_actor()
		npc.velocity = Vector3.ZERO


## Amaga el cos i li treu la col·lisió, la IA i la interacció.
func hide_actor() -> void:
	npc._seat.release(false)
	npc.velocity = Vector3.ZERO
	npc._push_velocity = Vector3.ZERO
	npc._player_nearby = false
	npc.set_speaking(false)
	if npc._prompt != null:
		npc._prompt.visible = false
	if npc._name_label != null:
		npc._name_label.visible = false
	npc.visible = false
	npc.collision_layer = 0
	npc.collision_mask = 0
	if npc._detection_area != null:
		npc._detection_area.monitoring = false
	npc.set_physics_process(false)
	if npc._character != null:
		# Ningú no el veu: tampoc no cal animar-lo.
		npc._character.process_mode = Node.PROCESS_MODE_DISABLED


## Torna a mostrar el cos amb col·lisió, IA i detecció.
func _show_actor() -> void:
	npc.visible = true
	npc.collision_layer = 1
	npc.collision_mask = 1
	if npc._detection_area != null:
		npc._detection_area.monitoring = true
	npc.set_physics_process(true)
	if npc._character != null:
		npc._character.process_mode = Node.PROCESS_MODE_INHERIT
	if npc._hostile_when_back:
		npc.make_hostile()


## Reprèn la vida normal després d'un ensurt o d'un combat: el que toqui a
## aquesta hora, no el que feia quan va començar.
func resume() -> void:
	if npc._dead or npc._hostile or not npc.is_inside_tree():
		return
	if is_absent_by_schedule():
		_set_away(true)
		return
	if should_sleep_now():
		_begin_going_home()
		return
	apply_schedule_band(false)
	if npc.day_position is Vector3 and not npc.is_companion:
		var to: Vector3 = (npc.day_position as Vector3) - npc.global_position
		to.y = 0.0
		if to.length() > POST_ARRIVE_DISTANCE:
			start_return_to_post()


func move_post(pos: Vector3, yaw: float, via: Array[Vector3]) -> void:
	_base_day_position = pos
	_base_rotation_y = yaw
	_base_route = [pos]
	npc.day_position = pos
	npc.patrol_route = [pos]
	_band_yaw = yaw
	npc._seat.set_detour(via)
	start_return_to_post()


## Comença a caminar cap al lloc de la franja actual.
func start_return_to_post() -> void:
	npc._returning_to_post = true
	_return_post_t = 0.0


## Deixa el que estigui fent i comença a caminar cap a la porta de casa.
func _begin_going_home() -> void:
	if npc._sleeping or npc._going_home:
		return
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	npc._interaction.convo_arrived = false
	npc._returning_to_post = false
	npc._going_home = true
	_home_walk_t = 0.0
	npc._wait_t = 0.0
	npc.velocity.x = 0.0
	npc.velocity.z = 0.0
	if npc._prompt != null:
		npc._prompt.visible = false
	if npc._name_label != null:
		npc._name_label.visible = false


func go_home_tick(delta: float) -> void:
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	_home_walk_t += delta
	var home: Vector3 = npc.home_position
	var to: Vector3 = home - npc.global_position
	to.y = 0.0
	var dist: float = to.length()
	if dist <= HOME_ARRIVE_DISTANCE or _home_walk_t >= HOME_WALK_TIMEOUT:
		sleep_at_home()
		return
	var step := npc._seat.next_point(home)
	walk_towards(step, npc.sleep_walk_speed, delta)


## De matí, l'NPC torna caminant des de casa seva fins al seu lloc de dia
## (l'aparador, l'autobús, el costat del llit de l'hospital...). Quan hi és,
## reprèn la patrulla normal.
func return_to_post_tick(delta: float) -> void:
	if npc._modal_open():
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	if not (npc.day_position is Vector3):
		npc._returning_to_post = false
		return
	var post: Vector3 = npc.day_position
	if _return_post_t == 0.0 and npc._seat.wanted:
		npc._seat.plan_arrival(post, _band_yaw)
	_return_post_t += delta
	var step := npc._seat.next_point(post)
	var to: Vector3 = post - npc.global_position
	to.y = 0.0
	var dist: float = to.length()
	var at_bench := npc._seat.wanted and not npc._seat.has_detour()
	if dist <= POST_ARRIVE_DISTANCE and not at_bench and not npc._player_nearby \
			and npc.patrol_route.size() < 2 and _return_post_t < POST_WALK_TIMEOUT \
			and absf(angle_difference(npc.rotation.y, _band_yaw)) > POST_YAW_TOLERANCE:
		# Ja hi és: només li falta girar-se cap on mirava.
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc.rotation.y = lerp_angle(npc.rotation.y, _band_yaw, minf(1.0, delta * 6.0))
		return
	var late := _return_post_t >= POST_WALK_TIMEOUT
	if late and dist > POST_ARRIVE_DISTANCE and not npc._seat.wanted and _nobody_watching(post):
		# No hi sap arribar i ningú no ho veu: l'hi posem.
		npc.global_position = post
	if at_bench or dist <= POST_ARRIVE_DISTANCE or late:
		npc._returning_to_post = false
		npc._patrol_i = 0
		npc._wait_t = 0.0
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		if npc._seat.wanted:
			npc._seat.arrive()
		return
	walk_towards(step, maxf(npc.patrol_speed, npc.sleep_walk_speed), delta)


## Cert si el jugador és prou lluny d'on és l'NPC i d'on ha d'aparèixer.
func _nobody_watching(where: Vector3) -> bool:
	var player := npc._player_node()
	if player == null:
		return true
	return player.global_position.distance_to(npc.global_position) > UNSEEN_DISTANCE \
		and player.global_position.distance_to(where) > UNSEEN_DISTANCE


## Camina cap a un punt rodejant el que trobi (`ChaseNavigation`). El fan servir
## totes les caminades de la vida diària: patrulla, casa, feina i converses.
func walk_towards(point: Vector3, speed: float, delta: float) -> void:
	var to := point - npc.global_position
	to.y = 0.0
	var dist := to.length()
	if dist < 0.001:
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		return
	npc._hostility.sync_nav()
	# El jugador també és un obstacle: es passa pel costat, no per sobre.
	npc._nav.target = null
	npc._nav.goal_distance = dist
	var dir := npc._nav.direction(to / dist, delta)
	npc.velocity.x = dir.x * speed
	npc.velocity.z = dir.z * speed
	npc._face_towards(npc.global_position + dir, delta, 6.0)


## Desapareix a casa seva fins que es faci de dia. No es desactiva del tot:
## continua dins de l'arbre per rebre el senyal de matí i tornar a aparèixer.
func sleep_at_home() -> void:
	if npc.home_position is Vector3:
		npc.global_position = npc.home_position
	npc._sleeping = true
	npc._going_home = false
	_home_walk_t = 0.0
	npc._returning_to_post = false
	hide_actor()


## Torna a aparèixer a la porta de casa seva i reprèn la rutina diürna.
func _wake_up() -> void:
	if npc._dead:
		return
	npc._sleeping = false
	npc._going_home = false
	_home_walk_t = 0.0
	npc._patrol_i = 0
	npc._wait_t = 0.0
	# Si a aquesta hora encara és fora de l'escena, no es mostra.
	if is_absent_by_schedule():
		npc._away = true
		hide_actor()
		return
	npc._away = false
	_show_actor()
	npc.velocity = Vector3.ZERO
	# De matí no n'hi ha prou a aparèixer a casa: cal tornar al lloc de dia.
	start_return_to_post()


## Força l'NPC a ser present en una posició concreta (esdeveniments d'escena,
## com l'assemblea de l'església): el treu de l'absència o de casa i el planta
## al lloc indicat amb la postura donada.
func ensure_present_at(pos: Vector3, yaw: float, pose: StringName = &"") -> void:
	if npc._dead:
		return
	npc._seat.release(false)
	npc._seat.wanted = npc.sits_on_bench
	npc._sleeping = false
	npc._going_home = false
	_home_walk_t = 0.0
	npc._returning_to_post = false
	_return_post_t = 0.0
	npc._interaction.convo_hold = false
	npc._interaction.convo_walk_target = null
	if npc._away:
		npc._away = false
		_show_actor()
	elif not npc.visible:
		_show_actor()
	npc.global_position = pos
	npc.rotation.y = yaw
	if npc.sits_on_bench:
		npc._seat.start_seated(pos, yaw)
	npc.daily_pose = pose
	sync_daily_pose(false)
	npc.velocity = Vector3.ZERO


## Desperta l'NPC si un esdeveniment (brot, atac, conversa...) el necessita.
## També el fa present si estava absent per horari: sense això, un NPC mort
## mentre era fora de l'escena quedaria invisible i el cadàver no es podria
## veure ni saquejar.
func wake_for_event() -> void:
	if npc._dead or (not npc._sleeping and not npc._going_home and not npc._returning_to_post \
			and not npc._away):
		return
	npc._away = false
	npc._sleeping = false
	npc._going_home = false
	_home_walk_t = 0.0
	npc._returning_to_post = false
	npc.visible = true
	npc.collision_layer = 1
	npc.collision_mask = 1
	if npc._detection_area != null:
		npc._detection_area.monitoring = true
	npc.set_physics_process(true)
	if npc._character != null:
		npc._character.process_mode = Node.PROCESS_MODE_INHERIT
	npc._patrol_i = 0
