class_name RibaNord
extends Node3D
## «La riba nord»: la Horda arriba per la carretera i pren el Control Norte, que cau sempre.
##   Amb la Horda, el jugador l'assalta amb l'avantguarda (`WarSkirmish` i un tirador a la torre).
##   Amb la Confederació, cobreix la gent de la riba mentre creua el pont. Comença quan ell hi arriba; els que se
##   salven lluiten després a la batalla (`PresaForces`, `EbreFront.SAVED`).
## Acaba amb `EbreFront.FALLEN`; el campament i l'escaramussa vénen després de parlar amb l'oficial.

signal fallen

const STEP := 0.25
## Per on vénen: la carretera i, quan el mur ha caigut, l'esvoranc.
const ROAD: Array = [Vector3(46.0, 5.1, -143.0), Vector3(46.5, 5.1, -112.0), Vector3(47.2, 5.1, -90.0), Vector3(47.2, 5.1, -74.0)]
const BREACH: Array = [Vector3(-46.0, 5.1, -143.0), Vector3(-46.0, 5.1, -94.0), Vector3(-46.0, 5.1, -74.0)]

# --- Amb la Horda -------------------------------------------------------------
const GUARDS: Array = [
	[Vector3(43.6, 5.1, -91.6)], [Vector3(49.6, 5.1, -92.4)], [Vector3(42.6, 5.1, -82.0), Vector3(52.0, 5.1, -76.0)],
	[Vector3(51.0, 5.1, -83.0)], [Vector3(41.4, 5.1, -75.6)], [Vector3(47.6, 5.1, -68.4), Vector3(40.6, 5.1, -66.0)],
	[Vector3(52.0, 5.1, -66.6)], [Vector3(42.0, 5.1, -61.0)], [Vector3(49.4, 5.1, -58.6)],
]
const VANGUARD: Array = [Vector3(43.6, 5.1, -131.0), Vector3(48.4, 5.1, -131.6), Vector3(44.6, 5.1, -134.0), Vector3(47.4, 5.1, -134.4),
	Vector3(43.4, 5.1, -128.6)]
const TOWER := Vector3(36.0, 5.0, -67.0)

# --- Amb la Confederació ------------------------------------------------------
## La gent de la riba: quan surt cada colla i d'on.
const PEOPLE: Array = [
	{"surt": 13.0, "on": [Vector3(42.4, 5.1, -60.6), Vector3(51.6, 5.1, -61.0), Vector3(48.0, 5.1, -66.0)]},
	{"surt": 34.0, "on": [Vector3(-4.0, 5.1, -65.6), Vector3(-12.0, 5.1, -65.8), Vector3(4.0, 5.1, -66.0)]},
	{"surt": 44.0, "on": [Vector3(-47.0, 5.1, -63.4), Vector3(-45.0, 5.1, -65.0), Vector3(-38.6, 5.1, -55.6)]},
]
## Camí de la gent: recte fins a la barana, per la riba fins al pont i, entre els sacs, a la ciutat.
const LANE_Z := -54.4
const BANK_LANE := Vector3(36.0, 5.1, LANE_Z)
const ESCAPE: Array = [Vector3(45.0, 5.1, -53.0), Vector3(46.0, 5.1, -45.0), Vector3(44.4, 5.1, -33.0), Vector3(47.7, 5.1, -25.0),
	Vector3(44.4, 5.1, -17.0), Vector3(47.7, 5.1, -9.0), Vector3(48.4, 5.1, 2.0), Vector3(46.5, 5.1, 9.0), Vector3(36.0, 5.1, 9.0)]
## Carregats amb el que han pogut agafar.
const RUN := 2.6
const SAFE_Z := -5.0
## Quants cal salvar perquè la Capitana en parli, i per a l'objectiu opcional.
const MANY := 7
const WATCH: Array = [Vector3(44.0, 5.1, -84.0), Vector3(48.6, 5.1, -82.6), Vector3(43.0, 5.1, -66.0), Vector3(49.6, 5.1, -64.4),
	Vector3(-44.0, 5.1, -67.4)]
## El jugador ha creuat el pont.
const START_Z := -49.0
const PRELUDE := 4.0
const WALL_AT := 17.0
const SEND_EVERY := 2.2
const ALIVE := 9
## Al principi n'hi vénen menys: la gent ha de tenir temps de sortir.
const ALIVE_FIRST := 7
## Fins que no han passat la muralla no es distreuen: si no, es queden picant la paret per qui és a l'altra banda.
const PAST_WALL_Z := -69.0
const ENGAGE_ROAD := 5.0
const ENGAGE := 16.0
const LIMIT := 150.0

var wall: NorthWall
var horda := false
var _people: Array[Dictionary] = []
var _watch: Array[NPC] = []
var _raiders: Array[NPC] = []
var _sniper: WarSniper
var _clock := -1.0
var _acc := 0.0
var _send_left := PRELUDE
var _sent := 0
var _over := false


## Camí d'entrada fins a un punt de la riba.
static func way_in(at: Vector3) -> Array:
	return ROAD if at.x > 0.0 else BREACH


func _ready() -> void:
	name = "RibaNord"
	if horda:
		_assault()
	else:
		_evacuation()


func _assault() -> void:
	set_physics_process(false)
	var rows: Array = GUARDS.map(func(route: Array) -> Dictionary: return {"kind": &"cde", "ruta": route, "gir": 0.0})
	var skirmish := WarSkirmish.place(self, {
		"id": "riba_nord", "arma": EbreFront.ARMED, "guanyada": EbreFront.FALLEN,
		"enemics": rows, "aliats": VANGUARD.map(func(at: Vector3) -> Dictionary: return {"kind": &"horda", "pos": at, "nom": "Avantguarda de la Horda"}),
	})
	_sniper = WarSniper.perch(self, TOWER, PI, WarSniper.PLATFORM)
	var npc := WarFighters.troop(self, &"cde", "riba_nord_torre", 0, _sniper.seat(), 0.0, {"combat_weapon": &"mauser_m43"})
	if npc != null:
		npc.make_hostile(true)
		npc.march([TOWER], 15.0, 10.0)
		_sniper.man(npc)
	skirmish.cleared.connect(_on_control_taken)


func _on_control_taken() -> void:
	if is_instance_valid(_sniper.gunner) and not _sniper.gunner.is_dead():
		# Sol a dalt, es rendeix i se'n va riu enllà.
		var npc := _sniper.gunner
		_sniper.leave()
		npc.global_position = _sniper.foot()
		npc.relentless = false
		npc.stand_down()
		npc.gather_at(ESCAPE[3], ESCAPE.slice(0, 3), 4.0)
		get_tree().create_timer(18.0).timeout.connect(npc.queue_free)
	_tell("EL CONTROL NORTE ÉS VOSTRE. PARLA AMB EN REJÓN", "quest")
	AudioDirector.play_3d(PresaBattle.HORN, PresaGround.OFFICER_HORDA_ROAD, 6.0, 1.0, 60.0)
	wall.blow()
	fallen.emit()


func _evacuation() -> void:
	var index := 0
	for group: Dictionary in PEOPLE:
		for at: Vector3 in group["on"]:
			var npc := WarFighters.troop(self, &"torn", "riba_nord_vei_%d" % index, index, at, 0.6 * index,
				{"display_name": "Gent de la riba", "combat_weapon": &"", "max_hp": 130.0, "attack_damage": 0.0})
			index += 1
			if npc == null:
				continue
			npc.died.connect(_on_someone_lost)
			_people.append({"npc": npc, "surt": group["surt"], "ruta": ([] if at.x > 38.0 else [Vector3(at.x, 5.1, LANE_Z), BANK_LANE]) + ESCAPE, "i": 0})
	for i in WATCH.size():
		var npc := WarFighters.troop(self, &"cde", "riba_nord_guarda_%d" % i, i, WATCH[i])
		if npc != null:
			npc.brother_in_arms = true
			_watch.append(npc)


func _physics_process(delta: float) -> void:
	if _over or GameState.modal_open:
		return
	_acc += delta
	if _acc < STEP:
		return
	var step := _acc
	_acc = 0.0
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if _clock < 0.0:
		if player != null and player.global_position.z < START_Z:
			_start()
		return
	var before := _clock
	_clock += step
	for row in _people:
		if before < float(row["surt"]) and _clock >= float(row["surt"]) and _alive(row["npc"]):
			(row["npc"] as NPC).station = _flee.bind(row)
	if before < WALL_AT and _clock >= WALL_AT:
		_tell("HAN VOLAT LA MURALLA, A PONENT!", "damage")
		wall.blow()
	_send(step)
	_raiders.assign(_raiders.filter(_alive))
	for npc in _raiders:
		if npc.has_meta("end") and (npc.global_position.z > PAST_WALL_Z or npc.has_marched()):
			npc.march(npc.get_meta("end"), ENGAGE)
			npc.remove_meta("end")
	if _running().is_empty() or _clock > LIMIT:
		_end()


func _start() -> void:
	_clock = 0.0
	for row in _people:
		if _alive(row["npc"]):
			(row["npc"] as NPC).make_companion(&"cde")
			# Fins que no els toca sortir, esperen: la feina la fa `_flee`.
			(row["npc"] as NPC).station = _wait.bind(row)
	for npc in _watch:
		npc.make_companion(&"cde")
		npc.march([npc.global_position], 20.0, 12.0)
	AudioDirector.play_3d(PresaBattle.HORN, ROAD[1], 8.0, 1.0, 90.0)
	SoundCues.notify(self, "La banya de la Horda", ROAD[1])
	_tell("LA HORDA VE PEL CAMÍ DEL NORD. COBREIX LA GENT FINS AL PONT!", "damage")


func _wait(_delta: float, row: Dictionary) -> void:
	(row["npc"] as NPC).velocity = Vector3.ZERO


## Corre cap al pont, punt per punt. Qui ja és a la ciutat deixa de comptar com a blanc.
func _flee(delta: float, row: Dictionary) -> void:
	var npc := row["npc"] as NPC
	var route: Array = row["ruta"]
	var i := int(row["i"])
	if npc.global_position.y < PresaGround.DECK_Y:
		npc.global_position = route[maxi(0, i - 1)]
	if npc._march._go(route[i], 1.0 if i < route.size() - 1 else 1.6, RUN, delta):
		if i == route.size() - 1:
			npc.station = Callable()
			npc.end_companion()
			npc.gather_at(PresaGround.CITY_ROAD[&"pont"][0], [PresaGround.CITY_ROAD[&"pont"][1]], 2.4)
		else:
			row["i"] = i + 1


func _send(step: float) -> void:
	_send_left -= step
	if _send_left > 0.0 or _raiders.size() >= (ALIVE if _clock > WALL_AT else ALIVE_FIRST):
		return
	_send_left = SEND_EVERY
	var west := wall.is_open() and _sent % 2 == 1
	_sent += 1
	var way: Array = BREACH if west else ROAD
	var end := [Vector3(-46.0, 5.1, LANE_Z), Vector3(-8.0, 5.1, LANE_Z), BANK_LANE] if west else [Vector3(46.0, 5.1, -58.0)]
	var npc := WarFighters.troop(self, &"matador" if _sent % 6 == 0 else &"horda", "riba_nord_raider_%d" % _sent, _sent, way[0], PI)
	if npc == null:
		return
	npc.make_hostile(true)
	npc.march(way.slice(1), ENGAGE_ROAD)
	npc.set_meta("end", end)
	_raiders.append(npc)


func _running() -> Array:
	return _people.filter(func(row: Dictionary) -> bool:
		return _alive(row["npc"]) and (row["npc"] as NPC).global_position.z < SAFE_Z)


static func _alive(npc: Variant) -> bool:
	return is_instance_valid(npc) and not (npc as NPC).is_dead()


func _on_someone_lost(_npc: Node) -> void:
	if _clock >= 0.0 and not _over:
		_tell("HA CAIGUT ALGÚ DE LA RIBA", "damage")


func _end() -> void:
	_over = true
	var saved := _people.filter(func(row: Dictionary) -> bool: return _alive(row["npc"])).size()
	for npc in _watch:
		if _alive(npc):
			npc.end_companion()
			npc.gather_at(ESCAPE[-1], ESCAPE.slice(0, -1), 3.6)
	DialogueManager.set_flag(EbreFront.SAVED, saved)
	if saved >= MANY:
		DialogueManager.set_flag(EbreFront.MANY_SAVED, true)
	DialogueManager.set_flag(EbreFront.FALLEN, true)
	_tell("EL CONTROL NORTE HA CAIGUT. N'HAN PASSAT %d DE %d. TORNA A LA CIUTAT!" % [saved, _people.size()], "quest")
	fallen.emit()


## Els de la Horda que queden dempeus, per quedar-se a la riba.
func raiders() -> Array[NPC]:
	return _raiders


func _tell(text: String, kind: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)
