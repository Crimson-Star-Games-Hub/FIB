class_name StealthIndicator
extends Label
## Indicador discret d'estat furtiu mentre el jugador va ajupit.
##
## Apareix just sota el punt de mira i mostra si algun NPC et té a la vista
## («◉ VIGILAT») o si passes desapercebut («◌ OCULT»). Només es mostra amb
## l'ajupit actiu: dret no aporta informació nova i el HUD queda net.
##
## La detecció reutilitza `NPC.has_line_of_sight_to_player()`, el mateix raig de
## visió que fan servir els guàrdies i `FactionAlert`, de manera que l'indicador
## no pot contradir el comportament real dels NPCs. La consulta es fa cada
## `SCAN_INTERVAL` segons per no llançar raycasts a cada fotograma.

const SCAN_INTERVAL := 0.15
const HIDDEN_TEXT := "◌ OCULT"
const SEEN_TEXT := "◉ VIGILAT"
const HIDDEN_COLOR := Color(0.55, 0.43, 0.16)
const SEEN_COLOR := Color(0.9, 0.35, 0.25)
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
	var seen := is_seen_by_npc()
	visible = true
	text = status_text(seen)
	add_theme_color_override("font_color", status_color(seen))


## Cert si algun NPC viu té contacte visual amb el jugador.
func is_seen_by_npc() -> bool:
	if not is_inside_tree():
		return false
	for node in get_tree().get_nodes_in_group("npcs"):
		if node == null or not is_instance_valid(node):
			continue
		if node.has_method("is_dead") and bool(node.call("is_dead")):
			continue
		if node.has_method("has_line_of_sight_to_player") and bool(
				node.call("has_line_of_sight_to_player")
		):
			return true
	return false


## Text de l'indicador per a un estat de detecció donat.
static func status_text(seen: bool) -> String:
	return SEEN_TEXT if seen else HIDDEN_TEXT


## Color de l'indicador per a un estat de detecció donat.
static func status_color(seen: bool) -> Color:
	return SEEN_COLOR if seen else HIDDEN_COLOR


func _player_node() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		if is_inside_tree():
			_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player
