extends Node
## Coordina l'alerta de les faccions armades (autoload `FactionAlert`).
##
## Quan el jugador ataca un membre d'una facció (per exemple, qualsevol veí de
## **El Raso**), tota la facció queda en alerta. Els **guàrdies** de la facció
## només s'hi tornen hostils si tenen **contacte visual** amb el jugador en
## aquell moment o mentre l'alerta dura: si estan darrere d'una paret no es
## mouen, però si en algun moment veuen el jugador mentre encara hi ha combat
## s'hi afegeixen.
##
## L'alerta s'apaga quan passa `CALM_AFTER_SECONDS` sense que cap membre
## hostil de la facció (o un guàrdia que el pugui veure) tingui el jugador a la
## vista. Llavors els qui s'havien tornat hostils per l'alerta recuperen la
## patrulla i el prompt de diàleg.
##
## Quan l'alerta s'apaga, el crim no s'oblida: si la facció et busca
## (`GameState.crimes`), un guàrdia que et vegi armat la torna a encendre.
##
## Per afegir-hi una facció nova n'hi ha prou que els NPC tinguin `faction`
## (i `faction_guard = true` per als que han d'atacar). Vegeu `npc.gd`.

## Temps sense contacte visual abans que la facció es calmi (segons).
const CALM_AFTER_SECONDS := 10.0
## Cada quant es revisa el contacte visual dels guàrdies (segons).
const SIGHT_SCAN_INTERVAL := 0.2
## Cada quant els guàrdies de les faccions que et busquen miren si et veuen.
const WANTED_SCAN_INTERVAL := 0.5

## Faccions en alerta: nom → segons acumulats sense veure el jugador.
var _alerted: Dictionary = {}
var _scan_t := 0.0
var _wanted_t := 0.0
## Escena on va començar l'alerta. En canviar d'escena, l'alerta es neteja:
## els guàrdies de la zona anterior ja no hi són i no han de perseguir-te
## per tot el món.
var _scene: Node = null


func _ready() -> void:
	DayNight.hour_changed.connect(func(_hour: int, _day: int) -> void: GameState.crimes.settle())


## Els guàrdies d'una facció que et busca ataquen si et veuen amb una arma a la
## mà. Desarmat, t'hi pots acostar a pagar la multa.
func _scan_wanted() -> void:
	if GameState.equipped_weapon() == null:
		return
	var wanted: Array[StringName] = GameState.crimes.wanted_factions()
	if wanted.is_empty():
		return
	for node in get_tree().get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or npc.is_dead() or npc.is_hostile() or npc.is_companion \
				or not npc.is_faction_guard() or not npc.faction in wanted:
			continue
		if npc.sees_player():
			provoke(npc.faction)


## Posa una facció en alerta. Si ja hi era, no reinicia el temporitzador (només
## el contacte visual el reinicia). Fa una revisió immediata perquè els guàrdies
## que ja t'estan veient ataquin de seguida.
func provoke(faction: StringName) -> void:
	if faction == &"":
		return
	var key := String(faction)
	if _alerted.is_empty():
		_scene = _current_scene()
	if not _alerted.has(key):
		_alerted[key] = 0.0
	_scan_faction(key)


## Cert si la facció està en alerta (guàrdies buscant-te o combatint).
func is_alerted(faction: StringName) -> bool:
	return _alerted.has(String(faction))


## Neteja totes les alertes. S'usa en canviar d'escena o començar una partida.
func reset() -> void:
	_alerted.clear()
	_scan_t = 0.0
	_scene = null


func _physics_process(delta: float) -> void:
	_wanted_t -= delta
	if _wanted_t <= 0.0:
		_wanted_t = WANTED_SCAN_INTERVAL
		_scan_wanted()
	if _alerted.is_empty():
		return
	var scene := _current_scene()
	if _scene != scene:
		reset()
		return
	for key in _alerted.keys():
		_alerted[key] = float(_alerted[key]) + delta
	_scan_t -= delta
	if _scan_t > 0.0:
		return
	_scan_t = SIGHT_SCAN_INTERVAL
	# `keys()` ja és una còpia: `_calm_faction` pot esborrar entrades sense
	# trencar la iteració.
	for key in _alerted.keys():
		_scan_faction(String(key))


## Revisa una facció: promou els guàrdies que hi tenen contacte visual i mira
## si algun membre hostil encara et veu. Si ningú no et veu durant prou estona,
## la facció es calma.
func _scan_faction(key: String) -> void:
	var tree := get_tree()
	if tree == null:
		return
	var seen := false
	for node in tree.get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or npc.is_dead() or String(npc.faction) != key:
			continue
		# Només compten els guàrdies i els membres ja hostils: un veí neutral
		# que passi per allà no manté l'alerta encesa.
		var guard := npc.is_faction_guard()
		if not guard and not npc.is_hostile():
			continue
		if not npc.sees_player():
			continue
		seen = true
		if guard and not npc.is_hostile():
			npc.make_hostile_from_faction()
	if seen:
		_alerted[key] = 0.0
	elif float(_alerted.get(key, 0.0)) >= CALM_AFTER_SECONDS:
		_calm_faction(key)


## Apaga l'alerta i retorna a la normalitat només els NPC que s'hi havien
## tornat hostils per culpa de la facció (no els que ja eren hostils per una
## missió o un diàleg).
func _calm_faction(key: String) -> void:
	_alerted.erase(key)
	var tree := get_tree()
	if tree == null:
		return
	for node in tree.get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or String(npc.faction) != key:
			continue
		npc.calm_from_faction()
	if _alerted.is_empty():
		_scene = null


func _current_scene() -> Node:
	var tree := get_tree()
	return tree.current_scene if tree != null else null
