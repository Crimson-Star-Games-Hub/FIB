class_name PresaBattle
extends Node3D
## Batalla de la Presa: el que tenen en comú les dues cares. `PresaDefence` (amb la Confederació, aguantar
## onades) i `PresaAssault` (amb la Horda, prendre els tres llocs) n'hereten i hi posen el guió.
##
## Hi lluiten més de cent persones, però mai totes alhora: cada bàndol té una cua, i n'entra un de nou quan
## n'hi cap. Van amb ordres de marxa (`NPC.march()`), no darrere del jugador. Qui hi ha i per què surt de
## `PresaForces`; on, de `PresaGround`; quan cedeix un lloc, de `PresaFront`; les armes fixes, de
## `PresaFieldworks`. El progrés es desa en flags. Vegeu [[Missions principals]].

signal finished(winner: String)

const STEP := 0.5
## Segons entre dos que entren per la mateixa punta: així arriben en columna i no alhora.
const SPAWN_EVERY := 0.55
const ENGAGE := 15.0
## Fins on s'allunya del seu lloc qui el guarda.
const LEASH := 15.0
const SUPPLIED_HP := 1.25
## Un que marxa i no avança en aquests segons està encallat: passa al punt següent, si no el veu ningú de prop.
const STUCK_SECONDS := 9.0
const STUCK_DISTANCE := 1.0
const UNSEEN := 14.0
## Distància al seu lloc a partir de la qual qui el guarda s'ha perdut, i quant se li dona per tornar-hi.
const LOST := 18.0
const LOST_SECONDS := 12.0
const FROZEN_SECONDS := 30.0
## Cossos que es queden a terra; els més vells es treuen quan el jugador no els té a prop.
const MAX_BODIES := 26
const AWAY_SPEED := 3.8
const LEAVE_SECONDS := 40.0
const WAVE_FLAG := "batalla_presa_onada"
const FALLEN_FLAG := "presa_caigut_%s"
const LOSSES_FLAG := "presa_baixes"
const KILLS_FLAG := "presa_baixes_enemigues"
const TIME_FLAG := "batalla_presa_temps"
const HORN := "res://assets/Sounds/Ambiance/guerra/guerra_banya.wav"
const SIREN := "res://assets/Sounds/Ambiance/guerra/guerra_sirena.wav"
const DRUM := "res://assets/Sounds/Ambiance/guerra/guerra_tambor.wav"
## Segons de silenci quan cau un cap, abans que la batalla continuï.
const FALLEN_SILENCE := 2.0
## Hora que es fixa durant la batalla: primera llum defensant, capvespre atacant.
const STAGE_HOUR_DEFENCE := 6.8
const STAGE_HOUR_ASSAULT := 17.8

var front: PresaFront
var side := PresaForces.SIDE_CDE
var works: PresaFieldworks
var officer: NPC
## Hora del dia que es manté durant la batalla (-1: no tocar el rellotge).
var stage_hour := -1.0
## Una fila per combatent viu: `npc`, `post`, `index`, i el que cal per saber si s'ha encallat.
var friends: Array[Dictionary] = []
var foes: Array[Dictionary] = []
## Combatents que encara han d'entrar: `{kind, route, post, index, extra}`.
var foe_queue: Array[Dictionary] = []
var friend_queue: Array[Dictionary] = []
## Aliats que queden a la reserva, `{kind, nom}`.
var reserve: Array[Dictionary] = []

## El que el jugador pot manar a mig combat: el tret, les ordres i les comportes.
var commands: PresaCommands
var _flags: Dictionary
var _acc := 0.0
var _spawn_left := 0.0
var _over := false
## Fins on els enemics persegueixen els altres (`NpcMarch.fence`).
var foe_fence := INF
var _count := 0
## Últim lloc repartit a cada destí.
var _indexes := {}
var _dead := WarDead.new(MAX_BODIES)
var _status: PresaStatus


func _init() -> void:
	commands = PresaCommands.new(self)
	add_child(commands)


func setup(flags: Dictionary, p_officer: NPC, p_works: PresaFieldworks) -> void:
	_flags = flags.duplicate()
	side = PresaForces.player_side(_flags)
	officer = p_officer
	works = p_works
	front = PresaFront.new(bool(_flags.get("marxa_combustible", false)))


func _ready() -> void:
	_status = PresaStatus.new()
	add_child(_status)
	commands.place()
	reserve = PresaForces.allies(_flags, side)
	# Els que ja han caigut en un intent anterior no tornen.
	reserve = reserve.slice(mini(int(_flags.get(LOSSES_FLAG, 0)), maxi(0, reserve.size() - PresaForces.MAX_FRIENDS[0])))
	for post in PresaForces.POSTS:
		if bool(_flags.get(FALLEN_FLAG % post, false)):
			front.force_fall(post)
	_begin()
	front.post_fallen.connect(_on_post_fallen)
	front.post_retaken.connect(_on_post_retaken)
	_refresh_status()


func is_over() -> bool:
	return _over


func foes_left() -> int:
	return foes.size() + foe_queue.size() + _foes_waiting()


## Enemics que encara no s'han cridat.
func _foes_waiting() -> int:
	return 0


func friends_left() -> int:
	return friends.size() + friend_queue.size() + reserve.size()


func _physics_process(delta: float) -> void:
	if _over or GameState.modal_open:
		return
	commands.tick(delta)
	_hold_hour()
	_spawn_left -= delta
	if _spawn_left <= 0.0:
		_spawn_left = SPAWN_EVERY
		_let_in()
	_acc += delta
	if _acc < STEP:
		return
	var step := _acc
	_acc = 0.0
	foes = foes.filter(_row_alive)
	friends = friends.filter(_row_alive)
	for row in foes + friends:
		_look_after(row, step)
	_tick(step)
	if not _over:
		_refresh_status()


# --- El que posa cada cara -----------------------------------------------------

func _begin() -> void:
	pass


func _tick(_step: float) -> void:
	pass


func _on_post_fallen(_post: StringName) -> void:
	pass


func _on_post_retaken(_post: StringName) -> void:
	pass


## L'aigua ja ha baixat (`PresaCommands`): `swept` és quants dels teus s'ha endut.
func _on_flooded(_swept: int) -> void:
	pass


func _headline() -> String:
	return ""


func _held_posts() -> Array:
	return []


# --- Entrar i moure's ----------------------------------------------------------

## Un de cada bàndol com a molt per tongada: muntar algú costa uns mil·lisegons.
func _let_in() -> void:
	if not foe_queue.is_empty() and foes.size() < PresaForces.limit(PresaForces.MAX_FOES):
		_enter(foe_queue.pop_front(), false)
	elif not friend_queue.is_empty() and friends.size() < PresaForces.limit(PresaForces.MAX_FRIENDS):
		_enter(friend_queue.pop_front(), true)


func _enter(order: Dictionary, friendly: bool) -> NPC:
	var route: Array = order["route"]
	var jitter := Vector3(randf_range(-0.5, 0.5), 0.0, randf_range(-0.5, 0.5)) if route.size() > 1 else Vector3.ZERO
	_count += 1
	var npc := WarFighters.troop(self, order["kind"], "presa_%d" % _count, int(order["index"]), route[0] + jitter,
		float(order.get("yaw", 0.0)), order.get("extra", {}))
	if npc == null:
		return null
	# No és el mateix equip que el jugador: el que maten ells no li dona experiència.
	if friendly:
		npc.make_companion(StringName(side))
	else:
		npc.make_hostile(true)
		npc._march.fence = foe_fence
	npc.died.connect(_on_died.bind(friendly))
	var row := {"npc": npc, "post": order["post"], "index": order["index"], "still": 0.0, "last": npc.global_position,
		"holds": bool(order.get("holds", false))}
	(friends if friendly else foes).append(row)
	if not order.get("free", false):
		npc.march(route if route.size() == 1 else route.slice(1), ENGAGE, LEASH if row["holds"] else 0.0)
	return npc


## Algú que ja era a l'escena i ha de lluitar com els altres.
func enlist(npc: NPC) -> void:
	npc.end_companion()
	npc.make_companion(StringName(side))
	npc.troop = true
	npc.died.connect(_on_died.bind(true))
	var post := PresaForces.POST_BRIDGE
	var defends := side == PresaForces.SIDE_CDE
	var index := _next_index(post)
	friends.append({"npc": npc, "post": post, "index": index, "still": 0.0, "last": npc.global_position, "holds": defends})
	npc.march([PresaGround.stand(post, index)] if defends else (PresaGround.MARCH_IN[post] as Array).slice(3), ENGAGE, LEASH if defends else 0.0)


## Posa a la cua una colla que marxa per `route` i acaba repartida pel lloc.
func _send(kinds: Array, post: StringName, route: Array, friendly := false, holds := false) -> void:
	for i in kinds.size():
		var order := {"kind": kinds[i], "index": _next_index(post), "post": post, "holds": holds,
			"route": route + [PresaGround.spread(post, i)]}
		(friend_queue if friendly else foe_queue).append(order)


func _next_index(post: StringName) -> int:
	_indexes[post] = int(_indexes.get(post, -1)) + 1
	return _indexes[post]


## Dona un altre destí a algú que ja hi és.
func _redirect(row: Dictionary, post: StringName, route: Array) -> void:
	row["post"] = post
	var way := PresaGround.rest_of_way((row["npc"] as NPC).global_position, post)
	if not way.is_empty():
		route = way
	(row["npc"] as NPC).march(route + [PresaGround.spread(post, int(row["index"]))], ENGAGE, LEASH if row["holds"] else 0.0)


func _look_after(row: Dictionary, step: float) -> void:
	var npc := row["npc"] as NPC
	if npc.station.is_valid() or not npc._march.is_active():
		return
	if npc.global_position.y < PresaGround.DECK_Y:
		# Ha caigut al riu: surt a la riba, al punt del camí que li tocava.
		_put(npc, npc._march.next_point())
		return
	# Qui guarda un lloc i se n'ha anat massa lluny perseguint algú no sempre troba el camí de tornada.
	var lost := npc.has_marched() and npc._march.leash > 0.0 and npc.global_position.distance_to(npc._march.goal()) > LOST
	if lost:
		row["lost"] = float(row.get("lost", 0.0)) + step
		if float(row["lost"]) > LOST_SECONDS and _player_gap(npc.global_position) > UNSEEN:
			row["lost"] = 0.0
			_put(npc, npc._march.goal())
		return
	row["lost"] = 0.0
	# Encara no ha arribat i fa massa que no avança, encara que de lluny vagi disparant.
	if npc.has_marched() or npc.global_position.distance_to(row.get("mark", Vector3.INF)) > STUCK_DISTANCE * 2.0:
		row["mark"] = npc.global_position
		row["frozen"] = 0.0
	else:
		row["frozen"] = float(row["frozen"]) + step
		if float(row["frozen"]) > FROZEN_SECONDS and _player_gap(npc.global_position) > UNSEEN:
			row["frozen"] = 0.0
			_put(npc, npc._march.next_point())
			return
	if npc.global_position.distance_to(row["last"]) > STUCK_DISTANCE or npc.has_marched() or npc.is_in_combat() \
			or (npc._hostility.combat_target != null and npc._npc_combat.is_ranged(npc.combat_weapon)):
		row["last"] = npc.global_position
		row["still"] = 0.0
		return
	row["still"] = float(row["still"]) + step
	if float(row["still"]) > STUCK_SECONDS and _player_gap(npc.global_position) > UNSEEN:
		row["still"] = 0.0
		_put(npc, npc._march.next_point())


func _put(npc: NPC, at: Vector3) -> void:
	npc.global_position = at
	npc.velocity = Vector3.ZERO


func _player_gap(at: Vector3) -> float:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	return at.distance_to(player.global_position) if player != null else INF


# --- Armes fixes ---------------------------------------------------------------

## Posa un tirador nou en una arma. Serveix per a tots dos bàndols.
func _man(place: WarEmplacement, kind: StringName, post: StringName, friendly: bool, weapon: StringName) -> void:
	var npc := _enter({"kind": kind, "index": _next_index(post), "post": post, "route": [place.seat()], "free": true,
		"extra": {"combat_weapon": weapon, "ranged_attack_range": 20.0}}, friendly)
	if npc != null:
		npc.march([PresaGround.stand(post, 2)], ENGAGE, LEASH)
		place.man(npc)


# --- Escenari ------------------------------------------------------------------

## Silenci de dos segons: el món s'atura amb un cap a terra i després continua.
func _silence_then(callable: Callable) -> void:
	GameState.modal_open = true
	get_tree().create_timer(FALLEN_SILENCE).timeout.connect(func() -> void:
		GameState.modal_open = false
		callable.call())


func _last_words(who: String, text: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.call("show_subtitle", who, text, 4.5)


## L'hora de la batalla no es mou: primera llum defensant, capvespre atacant.
func _hold_hour() -> void:
	if stage_hour < 0.0:
		return
	var drift := absf(fposmod(DayNight.time_of_day - stage_hour + 12.0, 24.0) - 12.0)
	if drift > 0.05:
		DayNight.set_time(stage_hour)


# --- Recompte ------------------------------------------------------------------

func _count_foes() -> Dictionary:
	var out := {}
	for row in foes:
		for post in PresaForces.POSTS:
			if PresaGround.is_at((row["npc"] as NPC).global_position, post):
				out[post] = int(out.get(post, 0)) + 1
	return out


func _count_friends() -> Dictionary:
	var out := {}
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var who: Array = friends.map(func(row: Dictionary) -> Node3D: return row["npc"])
	if player != null:
		who.append(player)
	if _alive(officer) and officer.is_companion:
		who.append(officer)
	for body: Node3D in who:
		for post in PresaForces.POSTS:
			if PresaGround.is_at(body.global_position, post):
				out[post] = int(out.get(post, 0)) + 1
	return out


func _on_died(npc: Node, friendly: bool) -> void:
	var flag := LOSSES_FLAG if friendly else KILLS_FLAG
	# Sense `set_flag`: és un recompte, i no cal que les missions el tornin a mirar a cada mort.
	DialogueManager.flags[flag] = int(DialogueManager.get_flag(flag, 0)) + 1
	if friendly:
		# El llibre de baixes de la crònica va per contingent, amb el nom que portava posat.
		var slug := String((npc as NPC).display_name).to_lower().replace(" ", "_")
		if slug != "":
			var key := "presa_baixes_%s" % slug
			DialogueManager.flags[key] = int(DialogueManager.get_flag(key, 0)) + 1
	_dead.add(npc as NPC, get_tree())


# --- Acabar --------------------------------------------------------------------

func _finish(winner: String) -> void:
	if _over:
		return
	_over = true
	foe_queue.clear()
	friend_queue.clear()
	if works != null:
		for place: WarEmplacement in [works.gun] + works.towers.values():
			place.leave()
	for row in foes:
		if _row_alive(row):
			_walk_off(row["npc"])
	for row in friends:
		if _row_alive(row):
			(row["npc"] as NPC)._march.cancel()
			(row["npc"] as NPC).end_companion()
			(row["npc"] as NPC).brother_in_arms = true
	if _alive(officer):
		officer.end_companion()
		officer.brother_in_arms = true
	_status.close()
	finished.emit(winner)


## Els vençuts se'n van per on han vingut i, quan ja són lluny, deixen d'existir.
func _walk_off(npc: NPC) -> void:
	npc._march.cancel()
	npc.relentless = false
	npc.stand_down()
	var horda := side == PresaForces.SIDE_CDE
	var bridge := npc.global_position.x > 0.0
	var post := PresaForces.POST_BRIDGE if bridge else PresaForces.POST_GATES
	var route: Array = PresaGround.from_camp(post, _count) + PresaGround.MARCH_IN[post] if horda else PresaGround.from_city(post)
	var back := route.duplicate()
	back.reverse()
	while back.size() > 1 and npc.global_position.distance_to(back[-1]) < (back[0] as Vector3).distance_to(back[-1]):
		back.pop_front()
	npc.gather_at(route[0], back, AWAY_SPEED, 2.5)
	_count += 1
	get_tree().create_timer(LEAVE_SECONDS).timeout.connect(func() -> void:
		if is_instance_valid(npc) and not npc.is_dead():
			npc.queue_free())


# --- Avisos --------------------------------------------------------------------

func _refresh_status() -> void:
	_status.show_front(front, side, _headline(), _held_posts())
	_status.show_forces(friends_left(), foes_left())


func _row_alive(row: Dictionary) -> bool:
	return _alive(row["npc"])


static func _alive(npc: Variant) -> bool:
	return is_instance_valid(npc) and not (npc as NPC).is_dead()


func _save(flag: String, value: Variant) -> void:
	_flags[flag] = value
	DialogueManager.set_flag(flag, value)


func _sound(path: String, what: String, at: Vector3) -> void:
	AudioDirector.play_3d(path, at, 6.0, 1.0, 60.0)
	SoundCues.notify(self, what, at)


func _tell(text: String, kind := "quest") -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)
