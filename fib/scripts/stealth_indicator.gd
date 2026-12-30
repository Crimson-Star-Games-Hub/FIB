class_name StealthIndicator
extends Label
## Indicador discret d'estat furtiu mentre el jugador va ajupit.
##
## Apareix just sota el punt de mira i diu, de pitjor a millor: si algú et
## persegueix, si et busquen, si algun NPC et té a la vista o si passes
## desapercebut. Només es mostra amb l'ajupit actiu: el HUD queda net.
##
## Llegeix els mateixos estats que mouen els gossos i els NPCs (`Perception`:
## `is_in_combat()`, `is_alerted()` i `sees_player()`), de manera que no pot
## contradir el que faran. La consulta es fa cada
## `SCAN_INTERVAL` segons per no llançar raycasts a cada fotograma.

enum Level { HIDDEN, SEEN, SEARCHED, CHASED }

const SCAN_INTERVAL := 0.15
const HIDDEN_TEXT := "◌ OCULT"
const SEEN_TEXT := "◉ VIGILAT"
const SEARCHED_TEXT := "◎ ET BUSQUEN"
const CHASED_TEXT := "◉ DESCOBERT"
const HIDDEN_COLOR := Color(0.55, 0.43, 0.16)
const SEEN_COLOR := Color(0.86, 0.7, 0.35)
const SEARCHED_COLOR := Color(0.95, 0.55, 0.2)
const CHASED_COLOR := Color(0.9, 0.35, 0.25)
const INK := Color(0.04, 0.04, 0.05)
const FONT_SIZE := 13

var _scan_t := 0.0
var _player: Node3D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_font_size_override("font_size", FONT_SIZE)
	add_theme_color_override("font_outline_color", INK)
	add_theme_constant_override("outline_size", 3)
	visible = false
	_refresh()


func _process(delta: float) -> void:
	_scan_t -= delta
	if _scan_t > 0.0:
		return
	_scan_t = SCAN_INTERVAL
	_refresh()


## Actualitza visibilitat, text i color segons la postura i la visió dels NPCs.
func _refresh() -> void:
	var player := _player_node()
	if player == null or not player.has_method("is_crouching"):
		visible = false
		return
	if not bool(player.call("is_crouching")):
		visible = false
		return
	var level := detection_level()
	visible = true
	text = status_text(level)
	add_theme_color_override("font_color", status_color(level))


## La pitjor situació entre tots els gossos i NPCs vius de l'escena.
func detection_level() -> Level:
	var worst := Level.HIDDEN
	if not is_inside_tree():
		return worst
	for group in [&"enemies", &"npcs"]:
		for node in get_tree().get_nodes_in_group(group):
			if _asks(node, &"is_dead"):
				continue
			if _asks(node, &"is_in_combat"):
				return Level.CHASED
			if _asks(node, &"is_alerted"):
				worst = Level.SEARCHED
			elif worst == Level.HIDDEN and _asks(node, &"sees_player"):
				worst = Level.SEEN
	return worst


static func _asks(node: Node, method: StringName) -> bool:
	return node.has_method(method) and bool(node.call(method))


## Text de l'indicador per a un nivell de detecció donat.
static func status_text(level: Level) -> String:
	return [HIDDEN_TEXT, SEEN_TEXT, SEARCHED_TEXT, CHASED_TEXT][level]


## Color de l'indicador per a un nivell de detecció donat.
static func status_color(level: Level) -> Color:
	return [HIDDEN_COLOR, SEEN_COLOR, SEARCHED_COLOR, CHASED_COLOR][level]


func _player_node() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		if is_inside_tree():
			_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player
