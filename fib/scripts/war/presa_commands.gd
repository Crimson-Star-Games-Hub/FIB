class_name PresaCommands
extends Node
## El que el jugador mana a mig combat a la batalla de la Presa: un sol tret del cel (si el Tecnat té la clau i hi
## apunta), ordres de reforç a l'oficial i, defensant, obrir les comportes com a últim recurs. També porta el compte
## enrere de l'aigua quan qui les obre és la Capitana. Els punts d'[E] els posa `place()`.
## Textos d'esborrany: pendents de revisió humana.

const ORBITAL_FLAG := "orbital_tret_fet"
const OPEN_FLAG := "presa_comporta_oberta"
const BROKEN_FLAG := "presa_turbines_rebentades"
## Radi de morts segurs del tret, i mal per a qui hi és a dins.
const ORBITAL_RADIUS := 10.0
const ORBITAL_DAMAGE := 600.0
## Segons entre una ordre de reforç i la següent, i quanta gent hi mou (de la reserva, o dels que ja lluiten).
const ORDER_COOLDOWN := 45.0
const ORDER_COUNT := 5
const ORDER_MOVED := 4
## Segons entre estirar la palanca i l'aigua: els que calen per sortir corrent de la passera.
const LEVER_SECONDS := 7.0
## Llocs que han d'haver caigut perquè el jugador pugui obrir les comportes.
const LAST_RESORT_POSTS := 2
## De cada tants atacants en cua pels passos inundats, només n'arriba un.
const FLOOD_KEEPS := 3
const FLOOD_KILL := 9999.0
## Mal al jugador si l'aigua l'enxampa. Mai no el mata.
const FLOOD_HURT := 45.0
const FLOODED_POSTS: Array[StringName] = [PresaForces.POST_BRIDGE, PresaForces.POST_GATES]
const ORDER_SPOTS := {&"pont": Vector3(-1.5, 0.0, 1.2), &"comportes": Vector3(0.0, 0.0, 1.8), &"sala": Vector3(1.5, 0.0, 1.2)}

var battle: PresaBattle
## Segons que falten perquè baixi l'aigua; negatiu si ningú no obre res.
var gates_left := -1.0
var _order_left := 0.0


func _init(p_battle: PresaBattle) -> void:
	battle = p_battle
	name = "Ordres"


func tick(delta: float) -> void:
	_order_left = maxf(0.0, _order_left - delta)
	if gates_left < 0.0:
		return
	gates_left -= delta
	if gates_left <= 0.0:
		_release()


# --- El tret orbital -------------------------------------------------------------

## Cert si el tret orbital es pot cridar ara mateix.
func orbital_ready() -> bool:
	return not battle.is_over() and PresaForces.orbital_ready(battle._flags)


## Un sol tret, al lloc més ple de l'enemic (o dels teus, si el cel és de l'altre).
## Mata els de dins del radi, esmena la cua i deixa la terra cremada.
func call_orbital(target_friendly := false) -> bool:
	if not orbital_ready():
		return false
	battle._save(ORBITAL_FLAG, true)
	var rows: Array = battle.friends if target_friendly else battle.foes
	var at := _densest(rows)
	if at == Vector3.INF:
		at = PresaGround.centre(PresaForces.POST_BRIDGE)
	OrbitalFlash.strike(battle, at)
	var source: StringName = &"orbital" if target_friendly else &"player"
	for row in rows:
		var npc := row["npc"] as NPC
		if PresaBattle._alive(npc) and npc.global_position.distance_squared_to(at) <= ORBITAL_RADIUS * ORBITAL_RADIUS:
			npc.take_damage_from(Attribute.VIOLENCIA, ORBITAL_DAMAGE, source)
	cut_queue(battle.friend_queue if target_friendly else battle.foe_queue)
	battle._sound(PresaBattle.SIREN, "El cel s'obre sobre la presa", at + Vector3.UP * 6.0)
	if target_friendly:
		battle._tell("EL TECNAT US CREMA LA REREGUARDA. EL QUE QUEDAVA A LA CUA, HA QUEDAT A TERRA.", "damage")
	else:
		battle._tell("EL CEL HA DISPARAT ON TU HAS DIT. LA REREGUARDA ENEMIGA HA QUEDAT ESMENADA.", "quest")
	return true


func _densest(rows: Array) -> Vector3:
	var best := Vector3.INF
	var most := -1
	for row in rows:
		var npc := row["npc"] as NPC
		if not PresaBattle._alive(npc):
			continue
		var near := 0
		for other in rows:
			var who := other["npc"] as NPC
			if PresaBattle._alive(who) and who.global_position.distance_squared_to(npc.global_position) <= ORBITAL_RADIUS * ORBITAL_RADIUS:
				near += 1
		if near > most:
			most = near
			best = npc.global_position
	return best


## Esmena una cua en la part `PresaForces.ORBITAL_CUT`: fora un de cada quatre.
static func cut_queue(queue: Array) -> void:
	var every := roundi(1.0 / PresaForces.ORBITAL_CUT)
	var kept: Array = []
	for i in queue.size():
		if i % every != every - 1:
			kept.append(queue[i])
	queue.assign(kept)


# --- Ordres a l'oficial ------------------------------------------------------------

## Mou gent cap a un lloc. Primer de la reserva; si no n'hi ha, redirigeix els que són en un altre.
func order_reinforce(post: StringName) -> bool:
	if battle.is_over():
		return false
	if _order_left > 0.0:
		battle._tell("L'OFICIAL NECESSITA %d S MÉS ABANS DE LA SEGÜENT ORDRE" % ceili(_order_left), "damage")
		return false
	_order_left = ORDER_COOLDOWN
	var defends := battle.side == PresaForces.SIDE_CDE
	var moved := 0
	while moved < ORDER_COUNT and not battle.reserve.is_empty():
		var who: Dictionary = battle.reserve.pop_front()
		var hp := float(WarFighters.KINDS[who["kind"]]["vida"]) * (PresaBattle.SUPPLIED_HP if bool(battle._flags.get("marxa_farmacioles", false)) else 1.0)
		var route: Array = PresaGround.from_city(post) if defends else PresaGround.from_camp(post, moved) + PresaGround.MARCH_IN[post]
		var npc := battle._enter({"kind": who["kind"], "index": battle._next_index(post), "post": post, "holds": defends,
			"route": route + [PresaGround.stand(post, moved)], "yaw": 0.0 if defends else PI,
			"extra": {"display_name": who["nom"], "max_hp": hp}}, true)
		if npc != null:
			moved += 1
	if moved == 0:
		for row in battle.friends:
			if moved >= ORDER_MOVED:
				break
			var npc := row["npc"] as NPC
			if row["post"] != post and PresaBattle._alive(npc) and not npc.station.is_valid():
				battle._redirect(row, post, PresaGround.between(row["post"], post))
				moved += 1
	if PresaBattle._alive(battle.officer):
		SoundCues.notify(battle, "Ordre a l'oficial: reforça %s" % PresaGround.post_name(post), battle.officer.global_position)
	battle._tell("ORDRE DONADA: REFORÇA %s (%d)" % [PresaGround.post_name(post).to_upper(), moved])
	return moved > 0


# --- Les comportes -----------------------------------------------------------------

## Cert si defensant ja es pot jugar l'últim recurs: dos llocs caiguts i comportes senceres. Un sol cop.
func gates_ready() -> bool:
	if battle.is_over() or battle.side != PresaForces.SIDE_CDE or gates_left >= 0.0 or bool(battle._flags.get(OPEN_FLAG, false)):
		return false
	return PresaForces.POSTS.filter(battle.front.has_fallen).size() >= LAST_RESORT_POSTS


## El jugador estira la palanca: l'aigua baixa al cap de `LEVER_SECONDS`, i les turbines peten.
func open_gates() -> bool:
	if not gates_ready():
		return false
	arm_gates(LEVER_SECONDS)
	battle._tell("L'AIGUA BAIXARÀ EN %d S. SURT DE LA PASSERA!" % ceili(LEVER_SECONDS), "damage")
	return true


## Engega el compte enrere. També el fa servir la Capitana (`PresaAssault`).
func arm_gates(seconds: float) -> void:
	if gates_left >= 0.0 or bool(battle._flags.get(OPEN_FLAG, false)):
		return
	gates_left = seconds
	_alarm()


func disarm_gates() -> void:
	gates_left = -1.0


## L'aigua escombra el pont i la passera. Si les ha obert qui defensa, s'endú també els atacants i bona part de la
## cua; el preu són les turbines, i la decisió final ho hereta.
func _release() -> void:
	gates_left = -1.0
	battle._save(OPEN_FLAG, true)
	var swept := _sweep(battle.friends)
	if battle.side == PresaForces.SIDE_CDE:
		battle._save(BROKEN_FLAG, true)
		_sweep(battle.foes)
		flood_queue(battle.foe_queue)
		for post in FLOODED_POSTS:
			if battle.front.has_fallen(post):
				battle.front.integrity[post] = PresaFront.RETAKEN
				battle.front.post_retaken.emit(post)
	_hurt_player()
	for at in PresaAftermath.SPRAY_SPOTS:
		PresaAftermath.spray(battle, at)
	_alarm()
	battle._on_flooded(swept)


func _alarm() -> void:
	battle._sound(PresaBattle.SIREN, "Les comportes s'obren", PresaGround.centre(PresaForces.POST_GATES) + Vector3.UP * 6.0)


## Qui és a la part de riu, l'aigua se l'endú. Torna quants.
func _sweep(rows: Array) -> int:
	var n := 0
	for row in rows:
		var npc := row["npc"] as NPC
		if PresaBattle._alive(npc) and in_flood(npc.global_position):
			npc.take_damage_from(Attribute.VIOLENCIA, FLOOD_KILL, &"comportes")
			n += 1
	return n


func _hurt_player() -> void:
	var player := battle.get_tree().get_first_node_in_group("player") as Node3D
	if player != null and in_flood(player.global_position):
		GameState.take_damage(Attribute.VIOLENCIA, clampf(GameState.health.current_hp() - 1.0, 0.0, FLOOD_HURT), player.global_position)


## Dels que encara havien d'entrar pels passos inundats, només n'arriba un de cada `FLOOD_KEEPS`.
static func flood_queue(queue: Array) -> void:
	var kept: Array = []
	var seen := 0
	for order in queue:
		if order["post"] in FLOODED_POSTS:
			seen += 1
			if seen % FLOOD_KEEPS != 0:
				continue
		kept.append(order)
	queue.assign(kept)


## La zona que escombra l'aigua quan s'obren les comportes: la part de riu del pont i la passera.
static func in_flood(at: Vector3) -> bool:
	var bridge := at.x > 38.0 and at.x < 54.0 and at.z > -52.0 and at.z < -2.0
	var gates := at.x > -52.0 and at.x < -38.0 and at.z > -52.0 and at.z < 2.0
	return bridge or gates


# --- Punts d'[E] -------------------------------------------------------------------

## El designador al costat del quadre general, la palanca al quadre de comportes més proper a la ciutat i tres ordres
## que segueixen l'oficial.
func place() -> void:
	if battle.side == PresaForces.SIDE_CDE:
		_add(&"orbital", &"", "Designador orbital: crida el tret [E]", PresaGround.DESIGNATOR)
		_add(&"comportes", &"", "Obre les comportes i rebenta les turbines [E]", PresaGround.GATE_LEVER)
	for post in PresaForces.POSTS:
		_add(&"ordre", post, "Ordre: reforça %s [E]" % PresaGround.post_name(post), Vector3.ZERO, ORDER_SPOTS[post])


func _add(kind: StringName, post: StringName, prompt: String, at: Vector3, follow_off := Vector3.ZERO) -> void:
	var point := CommandPoint.new(self, kind, post, follow_off)
	point.prompt = prompt
	point.position = at
	point.look_center = Vector3(0.0, 0.9, 0.0)
	point.look_half = Vector3(0.45, 0.6, 0.45)
	point.prompt_height = 1.9
	point.reach = 3.0
	battle.add_child(point)


## Si el punt d'ordre s'ha de veure ara.
func is_offered(kind: StringName) -> bool:
	match kind:
		&"orbital":
			return battle.side == PresaForces.SIDE_CDE and orbital_ready()
		&"comportes":
			return gates_ready()
		&"ordre":
			return not battle.is_over() and PresaBattle._alive(battle.officer)
	return false


func give(kind: StringName, post: StringName) -> void:
	match kind:
		&"orbital":
			call_orbital()
		&"ordre":
			order_reinforce(post)
		&"comportes":
			open_gates()


## Un punt d'ordre amb [E]; les ordres a l'oficial el segueixen a ell.
class CommandPoint extends LookTarget:
	var commands: PresaCommands
	var kind: StringName
	var post: StringName
	var _follow_off := Vector3.ZERO

	func _init(p_commands: PresaCommands, p_kind: StringName, p_post: StringName, follow_off := Vector3.ZERO) -> void:
		commands = p_commands
		kind = p_kind
		post = p_post
		_follow_off = follow_off
		name = "Ordre_%s_%s" % [kind, post]

	func _process(_delta: float) -> void:
		visible = commands.is_offered(kind)
		if visible and _follow_off != Vector3.ZERO:
			global_position = commands.battle.officer.global_position + _follow_off

	func interaction_score(cam: Camera3D) -> float:
		return super(cam) if commands.is_offered(kind) else -1.0

	func interact() -> void:
		if commands.is_offered(kind):
			commands.give(kind, post)
