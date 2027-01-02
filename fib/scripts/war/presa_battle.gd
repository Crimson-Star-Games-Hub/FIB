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
## El tret orbital cridat a mig combat: radi de morts segurs i mal per a dins del radi.
const ORBITAL_RADIUS := 10.0
const ORBITAL_DAMAGE := 600.0
const ORBITAL_FLAG := "orbital_tret_fet"
## Segons entre una ordre de reforç i la següent, i quanta gent hi mou.
const ORDER_COOLDOWN := 45.0
const ORDER_COUNT := 5
## Segons de silenci quan cau un cap, abans que la batalla continuï.
const FALLEN_SILENCE := 2.0
## Hora que es fixa durant la batalla: primera llum defensant, capvespre atacant.
const STAGE_HOUR_DEFENCE := 6.8
const STAGE_HOUR_ASSAULT := 17.8

var front: PresaFront
var side := PresaForces.SIDE_CDE
var works: PresaFieldworks
var officer: NPC
## Una fila per combatent viu: `npc`, `post`, `index`, i el que cal per saber si s'ha encallat.
## Hora del dia que es manté durant la batalla (-1: no tocar el rellotge).
var stage_hour := -1.0
var friends: Array[Dictionary] = []
var foes: Array[Dictionary] = []
## Combatents que encara han d'entrar: `{kind, route, post, index, extra}`.
var foe_queue: Array[Dictionary] = []
var friend_queue: Array[Dictionary] = []
## Aliats que queden a la reserva, `{kind, nom}`.
var reserve: Array[Dictionary] = []

var _flags: Dictionary
var _orbital_done := false
var _order_left := 0.0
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


func setup(flags: Dictionary, p_officer: NPC, p_works: PresaFieldworks) -> void:
	_flags = flags.duplicate()
	side = PresaForces.player_side(_flags)
	officer = p_officer
	works = p_works
	front = PresaFront.new(bool(_flags.get("marxa_combustible", false)))
	_orbital_done = bool(_flags.get(ORBITAL_FLAG, false))


func _ready() -> void:
	_status = PresaStatus.new()
	add_child(_status)
	_place_commands()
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
	_order_left = maxf(0.0, _order_left - delta)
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


# --- El tret orbital, les ordres i les comportes --------------------------------
#
# El que el jugador té a la mà a mig combat: un sol tret del cel (si el Tecnat té
# la clau i hi apunta), ordres de reforç a l'oficial amb refredament, i —defensant—
# obrir les comportes com a últim recurs. Textos d'esborrany: pendents de revisió humana.

## Cert si el tret orbital es pot cridar ara mateix.
func orbital_ready() -> bool:
	return not _over and not _orbital_done and PresaForces.orbital_ready(_flags)


## Un sol tret, al lloc més ple de l'enemic (o de la teva reserva, si el cel és de l'altre).
## Mata els de dins del radi, esmena la cua en un quart i deixa la terra cremada.
func call_orbital(target_friendly := false) -> bool:
	if not orbital_ready():
		return false
	_orbital_done = true
	_save(ORBITAL_FLAG, true)
	var rows: Array = friends if target_friendly else foes
	var at := _densest(rows)
	if at == Vector3.INF:
		at = PresaGround.centre(PresaForces.POST_BRIDGE)
	OrbitalFlash.strike(self, at)
	var source: StringName = &"player" if not target_friendly and side == PresaForces.SIDE_CDE else &"orbital"
	for row in rows:
		var npc := row["npc"] as NPC
		if _alive(npc) and npc.global_position.distance_squared_to(at) <= ORBITAL_RADIUS * ORBITAL_RADIUS:
			npc.take_damage_from(Attribute.VIOLENCIA, ORBITAL_DAMAGE, source)
	_cut_queue(friend_queue if target_friendly else foe_queue)
	_sound(SIREN, "El cel s'obre sobre la presa", at + Vector3.UP * 6.0)
	if target_friendly:
		_tell("EL TECNAT US CREMA LA REREGUARDA. EL QUE QUEDAVA A LA CUA, HA QUEDAT A TERRA.", "damage")
	else:
		_tell("EL CEL HA DISPARAT ON TU HAS DIT. LA REREGUARDA ENEMIGA HA QUEDAT ESMENADA.", "quest")
	return true


func _densest(rows: Array) -> Vector3:
	var best := Vector3.INF
	var most := -1
	for row in rows:
		var npc := row["npc"] as NPC
		if not _alive(npc):
			continue
		var near := 0
		for other in rows:
			var foe := other["npc"] as NPC
			if _alive(foe) and foe.global_position.distance_squared_to(npc.global_position) <= ORBITAL_RADIUS * ORBITAL_RADIUS:
				near += 1
		if near > most:
			most = near
			best = npc.global_position
	return best


## Esmena una cua en la part `ORBITAL_CUT`: fora un de cada quatre.
func _cut_queue(queue: Array) -> void:
	var kept: Array = []
	for i in queue.size():
		if i % 4 != 3:
			kept.append(queue[i])
	queue.assign(kept)


## Ordre a l'oficial: mou gent cap a un lloc. Primer de la reserva; si no n'hi ha, redirigeix els més propers.
func order_reinforce(post: StringName) -> bool:
	if _over:
		return false
	if _order_left > 0.0:
		_tell("L'OFICIAL NECESSITA %d S MÉS ABANS DE LA SEGÜENT ORDRE" % ceili(_order_left), "damage")
		return false
	_order_left = ORDER_COOLDOWN
	var moved := 0
	while moved < ORDER_COUNT and not reserve.is_empty():
		var who: Dictionary = reserve.pop_front()
		var hp := float(WarFighters.KINDS[who["kind"]]["vida"]) * (SUPPLIED_HP if bool(_flags.get("marxa_farmacioles", false)) else 1.0)
		var route: Array = PresaGround.from_city(post) if side == PresaForces.SIDE_CDE \
			else PresaGround.from_camp(post, moved) + PresaGround.MARCH_IN[post]
		var npc := _enter({"kind": who["kind"], "index": _next_index(post), "post": post,
			"holds": side == PresaForces.SIDE_CDE, "route": route + [PresaGround.stand(post, moved)],
			"yaw": 0.0 if side == PresaForces.SIDE_CDE else PI,
			"extra": {"display_name": who["nom"], "max_hp": hp}}, true)
		if npc != null:
			moved += 1
	if moved == 0:
		for row in friends:
			if moved >= 4:
				break
			var npc := row["npc"] as NPC
			if row["post"] != post and _alive(npc) and not npc.station.is_valid():
				_redirect(row, post, [])
				moved += 1
	if _alive(officer):
		SoundCues.notify(self, "Ordre a l'oficial: reforça %s" % PresaGround.post_name(post), officer.global_position)
	_tell("ORDRE DONADA: REFORÇA %s (%d)" % [PresaGround.post_name(post).to_upper(), moved])
	return moved > 0


## Cert si defensant ja es pot jugar l'últim recurs: dos llocs caiguts i comportes senceres.
func gates_ready() -> bool:
	if _over or side != PresaForces.SIDE_CDE or bool(_flags.get("presa_comporta_oberta", false)):
		return false
	var fallen := 0
	for post in PresaForces.POSTS:
		if front.has_fallen(post):
			fallen += 1
	return fallen >= 2


## Obre les comportes: l'aigua escombra el pont i la passera, i les turbines peten.
## Esmena la cua enemiga d'aquests dos passos i els deixa a mig recuperar; el preu és
## que la presa ja no donarà llum a ningú, i la decisió final ho hereta.
func open_gates() -> bool:
	if not gates_ready():
		return false
	_save("presa_comporta_oberta", true)
	_save("presa_turbines_rebentades", true)
	_flood(true, true)
	_flood(false, true)
	var kept: Array = []
	var skipped := 0
	for order in foe_queue:
		if order["post"] in [PresaForces.POST_BRIDGE, PresaForces.POST_GATES] and skipped % 3 != 2:
			skipped += 1
			continue
		kept.append(order)
	foe_queue.assign(kept)
	for post: StringName in [PresaForces.POST_BRIDGE, PresaForces.POST_GATES]:
		if front.has_fallen(post):
			front.integrity[post] = PresaFront.RETAKEN
			front.post_retaken.emit(post)
	_sound(SIREN, "Les comportes s'obren", PresaGround.centre(PresaForces.POST_GATES) + Vector3.UP * 6.0)
	_spray_gates()
	_tell("LES COMPORTES S'HAN OBERT. LES TURBINES HAN PETAT.", "damage")
	return true


## El ruixat de les comportes obertes, el mateix que queda després de la batalla.
func _spray_gates() -> void:
	for at in PresaAftermath.SPRAY_SPOTS:
		PresaAftermath.spray(self, at)


## L'escombrada: qui és a la meitat nord del pont o a la passera, l'aigua se'l menja.
## `hits_friends` hi afegeix els teus; el jugador només rep un mal seriós, no la mort, si hi és al mig.
func _flood(friendly: bool, hurt_player := false) -> int:
	var rows: Array = friends if friendly else foes
	var n := 0
	for row in rows:
		var npc := row["npc"] as NPC
		if _alive(npc) and in_flood(npc.global_position):
			npc.take_damage_from(Attribute.VIOLENCIA, 9999.0, &"comportes")
			n += 1
	if hurt_player:
		var player := get_tree().get_first_node_in_group("player") as Node3D
		if player != null and in_flood(player.global_position):
			GameState.take_damage(Attribute.VIOLENCIA, 45.0, player.global_position)
	return n


## La zona que escombra l'aigua quan s'obren les comportes: la part de riu del pont i la passera.
static func in_flood(at: Vector3) -> bool:
	var bridge := at.x > 38.0 and at.x < 54.0 and at.z > -52.0 and at.z < -2.0
	var gates := at.x > -52.0 and at.x < -38.0 and at.z > -52.0 and at.z < 2.0
	return bridge or gates


## Els punts d'[E] de les ordres durant la batalla: el designador al quadre, tres
## ordres que segueixen l'oficial i, defensant, el comandament de les comportes.
func _place_commands() -> void:
	if side == PresaForces.SIDE_CDE:
		_add_command(&"orbital", &"", "Designador orbital: crida el tret [E]",
			PresaGround.MAIN_PANEL + Vector3(2.2, 0.0, 1.6))
		_add_command(&"comportes", &"", "Obre les comportes i rebenta les turbines [E]",
			PresaGround.GATE_PANELS[1] + Vector3(1.8, 0.0, 1.8))
	for post: StringName in PresaForces.POSTS:
		var off := Vector3(-1.5, 0.0, 1.2) if post == PresaForces.POST_BRIDGE \
			else (Vector3(0.0, 0.0, 1.8) if post == PresaForces.POST_GATES else Vector3(1.5, 0.0, 1.2))
		_add_command(&"ordre", post, "Ordre: reforça %s [E]" % PresaGround.post_name(post), Vector3.ZERO, off)


func _add_command(kind: StringName, post: StringName, prompt: String, at: Vector3, follow_off := Vector3.ZERO) -> void:
	var point := CommandPoint.new(self, kind, post, follow_off)
	point.prompt = prompt
	point.position = at
	point.look_center = Vector3(0.0, 0.9, 0.0)
	point.look_half = Vector3(0.45, 0.6, 0.45)
	point.prompt_height = 1.9
	point.reach = 3.0
	add_child(point)


## Si el punt d'ordre s'ha de veure ara.
func command_visible(kind: StringName, _post: StringName) -> bool:
	match kind:
		&"orbital":
			return side == PresaForces.SIDE_CDE and orbital_ready()
		&"comportes":
			return gates_ready()
		&"ordre":
			return not _over
	return false


func command(kind: StringName, post: StringName) -> void:
	match kind:
		&"orbital":
			if not call_orbital():
				_tell("El designador no respon: el cel no és vostre o ja ha disparat.", "damage")
		&"ordre":
			order_reinforce(post)
		&"comportes":
			if not open_gates():
				_tell("Encara no: l'últim recurs és per quan ja s'estiguin perdent dos llocs.", "damage")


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


## Un punt d'ordre amb [E]; les ordres a l'oficial el segueixen a ell.
class CommandPoint extends LookTarget:
	var battle: PresaBattle
	var kind: StringName
	var post: StringName
	var _follow_off := Vector3.ZERO

	func _init(p_battle: PresaBattle, p_kind: StringName, p_post: StringName, follow_off := Vector3.ZERO) -> void:
		battle = p_battle
		kind = p_kind
		post = p_post
		_follow_off = follow_off
		name = "Ordre_%s_%s" % [kind, post]

	func _process(_delta: float) -> void:
		if _follow_off != Vector3.ZERO and is_instance_valid(battle.officer):
			global_position = battle.officer.global_position + _follow_off
		var show := battle.command_visible(kind, post)
		if visible != show:
			visible = show

	func interaction_score(cam: Camera3D) -> float:
		return super(cam) if visible else -1.0

	func interact() -> void:
		if visible:
			battle.command(kind, post)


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
	DialogueManager.set_flag(flag, value)


func _sound(path: String, what: String, at: Vector3) -> void:
	AudioDirector.play_3d(path, at, 6.0, 1.0, 60.0)
	SoundCues.notify(self, what, at)


func _tell(text: String, kind := "quest") -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)
