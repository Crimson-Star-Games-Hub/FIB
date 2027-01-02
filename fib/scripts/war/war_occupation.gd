class_name WarOccupation
extends Node3D
## La riba que té l'enemic mentre ningú no dona el senyal de la batalla. Hi ha gent a cada lloc, una metralladora i
## tiradors que tapen el pont i el riu, i qui cau és rellevat: el relleu surt del campament o de la ciutat i hi va
## a peu. Si el jugador posa els peus a la riba, hi baixen tots els que calgui. No hi ha cap mur: es pot provar.
##
## Cada lloc és `{kind, at, yaw, from}`, on `from` és el camí per on arriba qui el cobreix (el primer punt, d'on
## surt). Serveix per a tots dos bàndols; qui hi va i quan ho decideix `zaragoza_batalla_spawner.gd`.

const STEP := 0.5
const ENGAGE := 17.0
const LEASH := 13.0
## Segons que triga a sortir el relleu d'un mort, de normal i amb l'alarma donada.
const RELIEF := 8.0
const RELIEF_ALARM := 1.5
## Amb el jugador a la seva riba, cada tant en surten uns quants a buscar-lo.
const HUNT_EVERY := 3.0
const HUNTERS := 3
const HUNT_ENGAGE := 34.0
## L'arma que es queda sense ningú torna a tirar al cap d'aquests segons.
const GUN_BACK := 14.0
## Temps per recular abans que obrin foc, quan el jugador acaba de guanyar el pont i en entrar al lloc.
const GRACE := 12.0
const GRACE_LOADED := 4.0
const WARNING := "LA RIBA ÉS PLENA D'ENEMICS. RECULA ABANS QUE OBRIN FOC!"
const ALARM := "T'HAN VIST A LA SEVA RIBA. BAIXEN TOTS!"
const ALARM_PAUSE := 30.0

var team: StringName = &"horda"
## Franja de Z (de, a) que cobreixen les armes fixes, i la de la seva riba.
var field := Vector2.ZERO
var ground := Vector2.ZERO
## Camins per on surten els que van a buscar el jugador.
var sources: Array = []
var _posts: Array[Dictionary] = []
var _guns: Array[Dictionary] = []
var _hunters: Array[NPC] = []
var _dead := WarDead.new(18)
var _acc := 0.0
var _hunt_left := 0.0
var _quiet := 0.0
var _hold := INF
var _count := 0


func _ready() -> void:
	name = "RibaOcupada"


## Afegeix llocs. Amb `walking`, qui els ha de cobrir hi ve caminant; si no, ja hi és.
func hold(posts: Array, walking: bool) -> void:
	for row: Dictionary in posts:
		var post := row.duplicate()
		post["wait"] = 0.0
		post["npc"] = null
		_posts.append(post)
		if not walking:
			_fill(post, true)
		else:
			# No surten tots alhora de la mateixa porta.
			post["wait"] = 0.7 * _posts.size()


## Arma fixa: hi posa algú des del començament, però no tira fins a `open_fire()`.
func add_gun(place: WarEmplacement, weapon: StringName) -> void:
	place.field = field
	place.cease = true
	_guns.append({"place": place, "weapon": weapon, "wait": 0.0})
	_man(_guns[-1])


func open_fire(grace: float) -> void:
	_hold = grace
	if grace >= GRACE:
		_tell(WARNING)


## Combatents que ja hi eren i que ara guarden la riba.
func adopt(npcs: Array) -> void:
	for npc: NPC in npcs:
		if not is_instance_valid(npc) or npc.is_dead():
			continue
		npc.reparent(self)
		npc.died.connect(_on_died)
		var free := _posts.filter(func(row: Dictionary) -> bool: return not _alive(row["npc"]))
		if free.is_empty():
			_hunters.append(npc)
			npc.march([sources[0][-1]], ENGAGE, LEASH)
			continue
		free.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return npc.global_position.distance_squared_to(a["at"]) < npc.global_position.distance_squared_to(b["at"]))
		free[0]["npc"] = npc
		npc.march([free[0]["at"]], ENGAGE, LEASH)


func soldiers() -> Array[NPC]:
	var out: Array[NPC] = []
	for row in _posts:
		if _alive(row["npc"]):
			out.append(row["npc"])
	for npc in _hunters:
		if _alive(npc):
			out.append(npc)
	return out


## S'ha acabat la guàrdia: buida les armes i retorna els que queden dempeus, que passen a mans de qui la demana.
func dismiss() -> Array[NPC]:
	for row in _guns:
		var place := row["place"] as WarEmplacement
		place.leave()
		place.cease = false
		place.field = Vector2.ZERO
		if _alive(place.gunner):
			place.gunner.queue_free()
	var out := soldiers()
	_posts.clear()
	_guns.clear()
	_hunters.clear()
	set_physics_process(false)
	return out


func is_alarmed() -> bool:
	var player := _player()
	return player != null and player.global_position.z > ground.x and player.global_position.z < ground.y \
		and player.global_position.y > PresaGround.DECK_Y and not GameState.health.is_dead()


func _physics_process(delta: float) -> void:
	if GameState.modal_open:
		return
	_acc += delta
	if _acc < STEP:
		return
	var step := _acc
	_acc = 0.0
	var alarm := is_alarmed()
	if _hold < INF and _hold > 0.0:
		_hold -= step
		if _hold <= 0.0:
			for row in _guns:
				(row["place"] as WarEmplacement).cease = false
	for row in _posts:
		_relieve(row, step, alarm)
	for row in _guns:
		_reman(row, step)
	_hunters.assign(_hunters.filter(_alive))
	_quiet -= step
	if alarm:
		_hunt(step)


func _relieve(row: Dictionary, step: float, alarm: bool) -> void:
	if _alive(row["npc"]):
		return
	if row["npc"] != null:
		row["npc"] = null
		row["wait"] = RELIEF
	row["wait"] = minf(float(row["wait"]), RELIEF_ALARM if alarm else INF) - step
	if float(row["wait"]) <= 0.0:
		_fill(row, false)


func _fill(row: Dictionary, in_place: bool) -> void:
	var way: Array = row["from"]
	var npc := _spawn(row["kind"], row["at"] if in_place else way[0], float(row.get("yaw", 0.0)), {})
	row["npc"] = npc
	if npc != null:
		npc.march(([] if in_place else way.slice(1)) + [row["at"]], ENGAGE, LEASH)


func _spawn(kind: StringName, at: Vector3, yaw: float, extra: Dictionary) -> NPC:
	_count += 1
	var npc := WarFighters.troop(self, kind, "riba_%s_%d" % [team, _count], _count, at, yaw, extra)
	if npc != null:
		npc.make_hostile(true)
		npc.died.connect(_on_died)
	return npc


func _man(row: Dictionary) -> void:
	var place := row["place"] as WarEmplacement
	var npc := _spawn(team, place.seat(), place.global_rotation.y, {"combat_weapon": row["weapon"], "ranged_attack_range": 20.0})
	if npc != null:
		npc.march([place.seat()], ENGAGE, LEASH)
		place.man(npc)


func _reman(row: Dictionary, step: float) -> void:
	if (row["place"] as WarEmplacement).is_manned():
		row["wait"] = GUN_BACK
		return
	row["wait"] = float(row["wait"]) - step
	if float(row["wait"]) <= 0.0:
		row["wait"] = GUN_BACK
		_man(row)


## Els que surten a buscar-lo van cap on és ara; als que ja hi van, se'ls torna a dir on.
func _hunt(step: float) -> void:
	if _quiet <= 0.0:
		_tell(ALARM)
	_quiet = ALARM_PAUSE
	_hunt_left -= step
	if _hunt_left > 0.0:
		return
	_hunt_left = HUNT_EVERY
	var goal := _player().global_position
	for npc in _hunters:
		npc.march([goal], HUNT_ENGAGE)
	var room := PresaForces.limit(PresaForces.MAX_FOES) - soldiers().size()
	# De la porta més llunyana: que no surtin del no-res davant seu.
	var ways := sources.duplicate()
	ways.sort_custom(func(a: Array, b: Array) -> bool:
		return goal.distance_squared_to(a[0]) > goal.distance_squared_to(b[0]))
	for i in mini(HUNTERS, room):
		var way: Array = ways[i % maxi(1, ways.size() - 1)]
		var npc := _spawn(&"matador" if team == &"horda" and i == 0 else team, way[0], 0.0, {})
		if npc != null:
			_hunters.append(npc)
			npc.march(way.slice(1) + [goal], HUNT_ENGAGE)


func _on_died(npc: Node) -> void:
	_dead.add(npc as NPC, get_tree())


func _player() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D


static func _alive(npc: Variant) -> bool:
	return is_instance_valid(npc) and not (npc as NPC).is_dead()


func _tell(text: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, "damage")
