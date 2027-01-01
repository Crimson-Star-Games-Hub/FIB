class_name PresaBattle
extends Node3D
## Director de la batalla de la Presa. Té dues cares segons el bàndol:
##
## - **Confederació (defensar):** la Horda baixa en onades pels dos passos del
##   riu. Cada aliat guarda un lloc; el jugador va on fa falta. Un lloc sense
##   defensors cedeix, i les colles que hi anaven passen a la sala de turbines.
##   Si cau la sala, s'ha perdut la presa.
## - **Horda (atacar):** la colla segueix el jugador. Cada lloc pres el guarden
##   dos dels seus, i la ciutat envia una reserva a recuperar-lo. Cal tenir-los
##   tots tres abans que arribi la columna de l'Aljafería.
##
## Qui hi ha i per què surt de `PresaForces`; on, de `PresaGround`; quan cedeix
## un lloc, de `PresaFront`. El progrés es desa en flags: si es torna a entrar a
## l'escena, continua a l'onada on era. Vegeu [[Missions principals]].

signal finished(winner: String)

const WARNING_SECONDS := 14.0
const WAVE_PAUSE := 16.0
## Distància a què una colla que marxa carrega contra qui té davant.
const ENGAGE_DISTANCE := 15.0
## Segons sense ningú a prop abans que un atacant torni a marxar cap al lloc.
const REGROUP_SECONDS := 5.0
const MARCH_SPEED := 3.5
const STEP := 0.5
## Temps que té la Horda abans que arribi la columna de l'Aljafería.
const RELIEF_SECONDS := 600.0
const RESERVE_SIZE := 2
const HOLDERS := 2
## Part de la salut que tornen els metges entre onades.
const MEDIC_HEAL := 0.35
## Salut de més de qui ha anat a la batalla amb farmacioles a la motxilla.
const SUPPLIED_HP := 1.25
## Segons sense avançar gens abans de donar per encallat algú que marxa.
const STUCK_SECONDS := 10.0
const STUCK_DISTANCE := 1.0
## Fins on s'allunya del seu lloc qui el guarda.
const LEASH := 18.0
const WAVE_FLAG := "batalla_presa_onada"
const FALLEN_FLAG := "presa_caigut_%s"
const LOSSES_FLAG := "presa_baixes"
const TIME_FLAG := "batalla_presa_temps"

var front: PresaFront
var side := PresaForces.SIDE_CDE
var wave_index := 0
var allies: Array[NPC] = []
var officer: NPC
## Una fila per enemic (`_track()`): on va o què guarda, i quant fa que no té ningú davant.
var attackers: Array[Dictionary] = []

var _flags: Dictionary
var _waves: Array[Dictionary] = []
var _countdown := WARNING_SECONDS
var _time_left := RELIEF_SECONDS
var _acc := 0.0
var _over := false
var _status: PresaStatus


func setup(flags: Dictionary, p_officer: NPC) -> void:
	_flags = flags.duplicate()
	side = PresaForces.player_side(_flags)
	officer = p_officer
	front = PresaFront.new(bool(_flags.get("marxa_combustible", false)))
	wave_index = int(_flags.get(WAVE_FLAG, 0))
	_time_left = float(_flags.get(TIME_FLAG, RELIEF_SECONDS))


func _ready() -> void:
	_status = PresaStatus.new()
	add_child(_status)
	if side == PresaForces.SIDE_CDE:
		_waves = PresaForces.waves(_flags)
		for post in PresaForces.POSTS:
			if bool(_flags.get(FALLEN_FLAG % post, false)):
				front.force_fall(post)
		_post_allies()
		_tell("LA HORDA BAIXA CAP AL RIU")
	else:
		_muster_allies()
		_spawn_garrison()
		_countdown = 0.0
		_tell("PREN ELS TRES LLOCS ABANS QUE ARRIBI LA COLUMNA DE L'ALJAFERÍA")
	front.post_fallen.connect(_on_post_fallen)
	if PresaForces.orbital_on_horda(_flags) and wave_index == 0:
		_orbital_flash()
	_refresh_status()


func is_over() -> bool:
	return _over


func attackers_left() -> int:
	return attackers.filter(func(row: Dictionary) -> bool: return _alive(row["npc"])).size()


func _physics_process(delta: float) -> void:
	if _over or GameState.modal_open:
		return
	_acc += delta
	if _acc < STEP:
		return
	var step := _acc
	_acc = 0.0
	for row in attackers:
		_drive(row, step)
	for npc in allies:
		_pull_from_river(npc)
	front.tick(step, _count_attackers(), _count_defenders())
	if side == PresaForces.SIDE_CDE:
		_tick_defence(step)
	else:
		_tick_assault(step)
	_refresh_status()


# --- Defensar (Confederació) -------------------------------------------------

func _post_allies() -> void:
	var list := PresaForces.allies(_flags, side)
	var posts := PresaForces.assign_posts(list.size(), _flags)
	var used := {}
	for i in list.size():
		var post := front.next_target(posts[i])
		var n := int(used.get(post, 0))
		used[post] = n + 1
		var at := PresaGround.stand(post, n)
		var npc := _ally(list[i], i, at)
		if npc != null and not npc.is_dead():
			npc.companion_post = at


func _tick_defence(step: float) -> void:
	if attackers_left() > 0:
		return
	if _countdown > 0.0:
		_countdown -= step
		return
	if wave_index >= _waves.size():
		_finish(PresaForces.SIDE_CDE)
		return
	_launch_wave(_waves[wave_index])
	wave_index += 1
	_countdown = WAVE_PAUSE


func _launch_wave(wave: Dictionary) -> void:
	_save(WAVE_FLAG, wave_index)
	if wave_index > 0:
		_medics()
	var queued := {}
	for wanted: StringName in wave:
		var post := front.next_target(wanted)
		# Un lloc caigut ja és seu: la colla hi passa de llarg.
		var route: Array = PresaGround.MARCH_IN[post]
		if post != wanted and wanted == PresaForces.POST_BRIDGE:
			route = PresaGround.MARCH_IN[wanted] + [Vector3(40.0, 5.1, 5.0), Vector3(-14.0, 5.1, 6.0)]
		for kind: StringName in wave[wanted]:
			var n := int(queued.get(route[0], 0))
			queued[route[0]] = n + 1
			_attacker(kind, "presa_onada%d_%s_%d" % [wave_index, wanted, n], n, post, route)
	_tell("ONADA %d DE %d" % [wave_index + 1, _waves.size()], "damage")
	SoundCues.notify(self, "Trompetes a l'altra riba", Vector3(0.0, 6.0, -60.0))
	AudioDirector.play_impact(&"metal", PresaGround.centre(PresaForces.POST_GATES))


# --- Atacar (Horda) ----------------------------------------------------------

func _muster_allies() -> void:
	var list := PresaForces.allies(_flags, side)
	for i in list.size():
		var at := PresaGround.HORDA_MUSTER + Vector3(float(i % 3) * 2.0 - 2.0, 0.0, -2.0 * float(i / 3))
		_ally(list[i], i, at)


func _spawn_garrison() -> void:
	var squads := PresaForces.garrison(_flags)
	for post in PresaForces.POSTS:
		if bool(_flags.get(FALLEN_FLAG % post, false)):
			front.force_fall(post)
			continue
		var squad: Array = squads[post]
		for i in squad.size():
			var npc := WarFighters.spawn(self, squad[i], "presa_guarnicio_%s_%d" % [post, i], i,
				PresaGround.stand(post, i), PI if post == PresaForces.POST_HALL else 0.0)
			if npc != null and not npc.is_dead():
				_track(npc, post, [PresaGround.stand(post, i)], true)


## Cert si encara hi ha algú de la guarnició d'aquest lloc.
func _is_held(post: StringName) -> bool:
	return attackers.any(func(row: Dictionary) -> bool:
		return row["holds"] and row["post"] == post and _alive(row["npc"]))


func _tick_assault(step: float) -> void:
	_time_left -= step
	# Sense `set_flag`: és un rellotge, i no cal que les missions el tornin a mirar cada mig segon.
	DialogueManager.flags[TIME_FLAG] = _time_left
	for post in PresaForces.POSTS:
		if front.has_fallen(post) or _is_held(post):
			continue
		_capture(post)
	if PresaForces.POSTS.all(front.has_fallen):
		_finish(PresaForces.SIDE_HORDA)
	elif _time_left <= 0.0:
		_finish(PresaForces.SIDE_CDE)


func _capture(post: StringName) -> void:
	# Cal que hi hagi algú dels teus per prendre'l; morir-hi tots no val.
	if not _friends_at(post):
		return
	front.force_fall(post)
	_save(FALLEN_FLAG % post, true)
	_tell("HEU PRES: %s" % PresaGround.post_name(post).to_upper(), "quest")
	var placed := 0
	for npc in allies:
		if placed < HOLDERS and _alive(npc) and npc.companion_post == null:
			npc.companion_post = PresaGround.stand(post, placed)
			placed += 1
	if PresaForces.POSTS.all(front.has_fallen):
		return
	# La ciutat hi respon amb la gent que té a mà.
	for i in RESERVE_SIZE:
		_attacker(&"cde", "presa_reserva_%s_%d" % [post, i], i, post, PresaGround.MARCH_OUT[post])


# --- Comú --------------------------------------------------------------------

func _ally(row: Dictionary, index: int, at: Vector3) -> NPC:
	var kind: StringName = row["kind"]
	var supplied := SUPPLIED_HP if bool(_flags.get("marxa_farmacioles", false)) else 1.0
	var npc := WarFighters.spawn(self, kind, "presa_aliat_%s_%d" % [side, index], index, at,
		0.0 if side == PresaForces.SIDE_CDE else PI,
		{"display_name": row["nom"], "max_hp": float(WarFighters.KINDS[kind]["vida"]) * supplied})
	if npc == null or npc.is_dead():
		return npc
	npc.make_companion()
	npc.died.connect(_on_ally_died)
	allies.append(npc)
	return npc


func _attacker(kind: StringName, id: String, index: int, post: StringName, route: Array) -> void:
	var npc := WarFighters.spawn(self, kind, id, index, PresaGround.file_spot(route, index))
	if npc == null or npc.is_dead():
		return
	_march(_track(npc, post, route, false), route.slice(1))


## `holds`: defensa el lloc i hi torna; si no, hi marxa pel camí.
func _track(npc: NPC, post: StringName, route: Array, holds: bool) -> Dictionary:
	var row := {"npc": npc, "post": post, "route": route, "holds": holds, "idle": 0.0,
		"still": 0.0, "last": npc.global_position}
	attackers.append(row)
	return row


func _march(row: Dictionary, route: Array) -> void:
	var npc := row["npc"] as NPC
	if row["holds"]:
		npc.gather_at(row["route"][0], [], MARCH_SPEED, 0.6)
	else:
		npc.gather_at(PresaGround.centre(row["post"]), route, MARCH_SPEED, 2.5)


## Un atacant que marxa carrega quan té algú a prop; un que ja no té ningú
## davant torna a marxar cap al seu lloc.
func _drive(row: Dictionary, step: float) -> void:
	var npc := row["npc"] as NPC
	if not _alive(npc):
		return
	if npc.global_position.y < PresaGround.DECK_Y:
		# Ha caigut al riu: torna a sortir al punt del camí que té més a prop.
		var back := _route_ahead(npc, row["post"], row["route"])
		npc.global_position = back[0]
		npc.velocity = Vector3.ZERO
	var close := _rival_distance(npc) <= ENGAGE_DISTANCE
	if row["holds"] and npc.global_position.distance_to(row["route"][0]) > LEASH:
		# Qui guarda un lloc no el deixa per perseguir ningú.
		close = false
		row["idle"] = REGROUP_SECONDS
	if close:
		row["idle"] = 0.0
		if not npc.is_hostile():
			npc.make_hostile_from_faction()
		return
	row["idle"] = float(row["idle"]) + step
	var wanted := front.next_target(row["post"]) if side == PresaForces.SIDE_CDE else row["post"] as StringName
	var moved: bool = wanted != row["post"]
	row["post"] = wanted
	if npc.is_hostile() and float(row["idle"]) >= REGROUP_SECONDS:
		npc.stand_down()
		moved = true
	if moved and not npc.is_hostile():
		_march(row, _route_ahead(npc, wanted, row["route"]))
	elif not row["holds"] and not npc.is_hostile() and not PresaGround.is_at(npc.global_position, wanted):
		_free_if_stuck(row, npc, step)


## Ningú no es queda enganxat a mig camí: l'onada no s'acabaria mai.
func _free_if_stuck(row: Dictionary, npc: NPC, step: float) -> void:
	if npc.global_position.distance_to(row["last"]) > STUCK_DISTANCE:
		row["last"] = npc.global_position
		row["still"] = 0.0
		return
	row["still"] = float(row["still"]) + step
	if float(row["still"]) < STUCK_SECONDS:
		return
	row["still"] = 0.0
	var ahead := _route_ahead(npc, row["post"], row["route"])
	npc.global_position = ahead[mini(1, ahead.size() - 1)]
	npc.velocity = Vector3.ZERO
	_march(row, ahead.slice(1))


## Punts del camí que encara té per davant.
func _route_ahead(npc: NPC, post: StringName, fallback: Array) -> Array:
	var route: Array = PresaGround.MARCH_IN[post] if side == PresaForces.SIDE_CDE else fallback
	var nearest := 0
	for i in route.size():
		if npc.global_position.distance_to(route[i]) < npc.global_position.distance_to(route[nearest]):
			nearest = i
	return route.slice(nearest)


func _rival_distance(npc: NPC) -> float:
	var best := INF
	for who in _friends():
		var to := who.global_position - npc.global_position
		if absf(to.y) < 2.2:
			best = minf(best, to.length())
	return best


func _pull_from_river(npc: NPC) -> void:
	if not _alive(npc) or npc.global_position.y >= PresaGround.DECK_Y:
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if npc.companion_post != null:
		npc.global_position = npc.companion_post
	elif player != null and player.global_position.y >= PresaGround.DECK_Y:
		npc.global_position = player.global_position + player.global_basis.z * 1.5
	npc.velocity = Vector3.ZERO


## El jugador i els aliats vius.
func _friends() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		out.append(player)
	for npc in allies:
		if _alive(npc):
			out.append(npc)
	if _alive(officer) and officer.is_companion:
		out.append(officer)
	return out


func _friends_at(post: StringName) -> bool:
	return _friends().any(func(who: Node3D) -> bool: return PresaGround.is_at(who.global_position, post))


func _count_attackers() -> Dictionary:
	var out := {}
	if side == PresaForces.SIDE_HORDA:
		return out
	for row in attackers:
		if not _alive(row["npc"]):
			continue
		for post in PresaForces.POSTS:
			if PresaGround.is_at((row["npc"] as NPC).global_position, post):
				out[post] = int(out.get(post, 0)) + 1
	return out


func _count_defenders() -> Dictionary:
	var out := {}
	for post in PresaForces.POSTS:
		out[post] = 1 if _friends_at(post) else 0
	return out


func _medics() -> void:
	var doctor := String(_flags.get("govern_raso", "")) == "garcia"
	if not doctor and not bool(_flags.get("marxa_farmacioles", false)):
		return
	for npc in allies:
		if _alive(npc):
			npc.health.set_current_hp(npc.health.current_hp() + npc.health.max_hp() * MEDIC_HEAL)
	GameState.health.set_current_hp(GameState.health.current_hp() + GameState.health.max_hp() * MEDIC_HEAL)
	_tell("LES LLITERES DEL DOCTOR GARCIA ARRIBEN A LA PRIMERA LÍNIA" if doctor
		else "LES FARMACIOLES ARRIBEN A LA PRIMERA LÍNIA")


func _on_post_fallen(post: StringName) -> void:
	_save(FALLEN_FLAG % post, true)
	if post == PresaForces.POST_HALL:
		_finish(PresaForces.SIDE_HORDA)
		return
	_tell("HA CAIGUT: %s. VAN CAP A LA SALA DE TURBINES" % PresaGround.post_name(post).to_upper(), "damage")
	SoundCues.notify(self, "Crits de victòria de la Horda", PresaGround.centre(post))


func _on_ally_died(npc: Node) -> void:
	_save(LOSSES_FLAG, int(DialogueManager.get_flag(LOSSES_FLAG, 0)) + 1)
	_tell("HA CAIGUT: %s" % (npc as NPC).display_name.to_upper(), "damage")


func _finish(winner: String) -> void:
	if _over:
		return
	_over = true
	for row in attackers:
		if _alive(row["npc"]):
			(row["npc"] as NPC).stand_down()
			(row["npc"] as NPC).gather_at(row["route"][0], [], MARCH_SPEED, 2.5)
	for npc in allies:
		if _alive(npc):
			npc.companion_post = null
			npc.end_companion()
	if _alive(officer):
		officer.end_companion()
	_status.close()
	finished.emit(winner)


## La rereguarda crema a l'altra banda de l'horitzó abans que baixi ningú.
func _orbital_flash() -> void:
	var light := OmniLight3D.new()
	light.position = Vector3(10.0, 60.0, -190.0)
	light.omni_range = 260.0
	light.light_color = Color(1.0, 0.82, 0.62)
	light.light_energy = 0.0
	add_child(light)
	var tween := create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(light, "light_energy", 14.0, 0.12)
	tween.tween_property(light, "light_energy", 0.0, 2.6)
	tween.tween_callback(light.queue_free)
	_tell("UNA LLUM BAIXA DEL CEL DARRERE DE LES COLLES DE LA HORDA")


func _refresh_status() -> void:
	var extra := ""
	if side == PresaForces.SIDE_HORDA:
		extra = "La columna de l'Aljafería arriba en %d:%02d" % [int(_time_left) / 60, int(_time_left) % 60]
	elif attackers_left() > 0:
		extra = "Onada %d de %d · %d atacants" % [wave_index, _waves.size(), attackers_left()]
	elif wave_index < _waves.size():
		extra = "Onada %d de %d en %d s" % [wave_index + 1, _waves.size(), ceili(maxf(0.0, _countdown))]
	_status.show_front(front, side, extra, PresaForces.POSTS.filter(_is_held))


static func _alive(npc: Variant) -> bool:
	return is_instance_valid(npc) and not (npc as NPC).is_dead()


func _save(flag: String, value: Variant) -> void:
	DialogueManager.set_flag(flag, value)


func _tell(text: String, kind := "quest") -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)
