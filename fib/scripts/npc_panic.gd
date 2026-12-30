extends Node
## Coordina el pànic dels NPCs neutrals quan el jugador ataca algú (autoload
## `NpcPanic`).
##
## Quan un `NPC` rep mal, el director busca els **neutrals de la mateixa zona**
## (fins a `FEAR_RADIUS` metres del jugador) i els fa fugir: corren allunyant-se
## del perill fins que perden de vista el jugador o són prou lluny, i llavors
## s'amaguen i es queden quiets fins que el jugador marxa o passa una estona.
##
## **Els guàrdies no fugen mai:** els `faction_guard` queden fora del pànic i,
## si tenen contacte visual, s'hi tornen hostils amb `FactionAlert`. La víctima
## tampoc no fuig: es defensa amb `make_hostile`, com abans.
##
## El pànic no trepitja els esdeveniments scriptats: els NPC que ja corren sense
## rumb pel brot (`panic_wander`) o s'apleguen al voltant d'un cos (`gather_at`)
## no hi entren.
##
## Els primers fugitius deixen anar una frase de por en subtítol, esglaonada
## perquè no se solapin. Les línies viuen a `FEAR_LINES`, així que es poden
## ampliar sense tocar la resta del sistema.

## Radi horitzontal de la "zona" que sent l'agressió (metres).
const FEAR_RADIUS := 30.0
## Nombre màxim de comentaris per agressió.
const COMMENT_MAX := 3
## Probabilitat que cada fugitiu addicional digui una frase.
const COMMENT_CHANCE := 0.65
## Retard abans de la primera frase i entre frases (segons).
const COMMENT_FIRST_DELAY := 0.35
const COMMENT_GAP := 1.7
## Durada del subtítol de cada frase.
const COMMENT_DURATION := 3.4
## Temps mínim entre tandes de comentaris: si el jugador encadena cops, els
## fugitius no repeteixen frases sense parar.
const COMMENT_COOLDOWN := 4.0

## Frases de por dels NPCs neutrals. No són diàlegs: surten com a subtítol
## ambiental i no aturen el joc.
const FEAR_LINES: Array[String] = [
	"No et moguis! Aquest home ha perdut el cap!",
	"S'ha tornat boig! Fuig!",
	"Deixa les armes! No volem problemes!",
	"Per l'amor de Déu... que algú l'aturi!",
	"No vull morir aquí! Amaga't!",
	"Tens por? Jo sí. Corre i no miris enrere!",
	"Què fas?! Ets un animal!",
	"Ajuda'm! Aquest home ataca la gent!",
]

## Canvis de les frases quan qui juga porta una dona.
const FEMALE_WORDS := {"Aquest home": "Aquesta dona", "boig": "boja"}

## Comentaris pendents: [nom del parlant, text].
var _comments: Array = []
var _comment_t := 0.0
var _last_line := -1
## Instant (ms) de l'última tanda de comentaris, per no repetir-los sense parar.
var _last_comment_ms := -100000
## Escena on viu aquest pànic. En canviar-ne, s'oblida tot el que hi havia
## pendent (els NPC de l'escena anterior ja no existeixen).
var _scene: Node = null

# Última línia mostrada (útil per a proves i depuració).
var _last_speaker := ""
var _last_text := ""


func _ready() -> void:
	set_process(false)


## El jugador ha atacat `victim`. Fa fugir els neutrals que hi ha a prop del
## punt de l'agressió (`threat_position`) i programa els seus comentaris.
func provoke(victim: Node, threat_position: Vector3) -> void:
	if victim == null or not victim.is_inside_tree():
		return
	var tree := get_tree()
	if tree == null:
		return
	var scene := tree.current_scene
	if scene != _scene:
		_scene = scene
		_comments.clear()
		_comment_t = 0.0
	var candidates: Array = []
	for node in tree.get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or npc == victim or npc.is_dead():
			continue
		# Els guàrdies no s'amaguen: fan front amb FactionAlert. La víctima
		# tampoc no entra, perquè ja s'ha tornat hostil abans d'arribar aquí.
		# Els NPCs essencials marcats `panic_immune` queden a lloc perquè el
		# jugador sempre els pugui parlar (p. ex. l'Elías darrere el taulell).
		if npc.is_hostile() or npc.is_companion or npc.is_faction_guard() or npc.is_fleeing() \
				or npc.is_panic_immune():
			continue
		# Els esdeveniments scriptats (brot, aplec al voltant d'un cos) tenen
		# prioritat i no s'han de trencar.
		if npc.is_gathering() or npc.is_panicking():
			continue
		if npc.is_sleeping() or npc.is_going_home():
			continue
		if not _in_scene(npc, scene):
			continue
		if _flat_distance(npc.global_position, threat_position) > FEAR_RADIUS:
			continue
		npc.flee_from_threat(threat_position)
		if npc.is_fleeing():
			candidates.append(npc)
	if candidates.is_empty():
		return
	_queue_comments(candidates, threat_position)
	if not _comments.is_empty() and not is_processing():
		set_process(true)


## Cert si encara hi ha cap frase de por per mostrar.
func pending_comments() -> int:
	return _comments.size()


## Neteja el pànic pendent (canvi d'escena, partida nova o proves).
func reset() -> void:
	_comments.clear()
	_comment_t = 0.0
	_last_line = -1
	_last_comment_ms = -100000
	_last_speaker = ""
	_last_text = ""
	_scene = null
	set_process(false)


func _process(delta: float) -> void:
	if _comments.is_empty():
		set_process(false)
		return
	var scene := get_tree().current_scene
	if _scene != scene:
		reset()
		return
	_comment_t -= delta
	if _comment_t > 0.0:
		return
	var entry: Array = _comments.pop_front()
	_last_speaker = String(entry[0])
	_last_text = String(entry[1])
	_show_subtitle(_last_speaker, _last_text)
	if _comments.is_empty():
		set_process(false)
	else:
		_comment_t = COMMENT_GAP


## Afegeix fins a `COMMENT_MAX` frases, començant pels qui són més a prop del
## perill (són els que més clarament han vist l'agressió). Si fa poc que n'han
## dit, no se'n posen més.
func _queue_comments(candidates: Array, threat_position: Vector3) -> void:
	if not _comments.is_empty() \
			or Time.get_ticks_msec() - _last_comment_ms < int(COMMENT_COOLDOWN * 1000.0):
		return
	candidates.sort_custom(func(a, b) -> bool:
		return _flat_distance(a.global_position, threat_position) \
			< _flat_distance(b.global_position, threat_position)
	)
	var added := 0
	for npc in candidates:
		if added >= COMMENT_MAX:
			break
		if added > 0 and randf() > COMMENT_CHANCE:
			continue
		var speaker := String(npc.display_name)
		if speaker.is_empty():
			speaker = "Supervivent"
		_comments.append([speaker, _pick_line()])
		added += 1
	if added > 0:
		_last_comment_ms = Time.get_ticks_msec()
		if _comment_t <= 0.0:
			_comment_t = COMMENT_FIRST_DELAY


func _pick_line() -> String:
	var index := randi() % FEAR_LINES.size()
	if FEAR_LINES.size() > 1 and index == _last_line:
		index = (index + 1) % FEAR_LINES.size()
	_last_line = index
	var line := FEAR_LINES[index]
	if GameState.character_gender == GameState.GENDER_FEMALE:
		for word: String in FEMALE_WORDS:
			line = line.replace(word, FEMALE_WORDS[word])
	return line


func _show_subtitle(speaker: String, text: String) -> void:
	var tree := get_tree()
	if tree == null:
		return
	var hud := tree.get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle(speaker, text, COMMENT_DURATION)


## Els NPC d'altres escenes (o els de proves, quan no hi ha escena actual) no
## han de reaccionar a una agressió que passa en una altra banda del món.
func _in_scene(node: Node, scene: Node) -> bool:
	if scene == null:
		return true
	return scene == node or scene.is_ancestor_of(node)


func _flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
