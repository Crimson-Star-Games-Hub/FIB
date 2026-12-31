class_name HudVisibility
extends Node
## Decideix què es veu del HUD i quan: cada bloc apareix quan canvia alguna cosa
## que li pertoca, o mentre és important, i després s'esvaeix.
##
## Amb `show_hud` premut, o amb l'opció «HUD sempre visible», surt tot. Amb una
## pantalla oberta (inventari, diàleg, mapa...) no surt res, excepte el bloc de
## vida (`life`): des de l'inventari —o des de qualsevol pantalla— el jugador
## ha de veure quants PV té abans de decidir quant curar-se.

const FADE_IN := 7.0
const FADE_OUT := 1.8
## Segons que un bloc es queda a la vista després d'un canvi.
const DEFAULT_TIME := 5.0

class Block:
	var nodes: Array[Control] = []
	var left := 0.0
	var alpha := 0.0
	## Si torna cert, el bloc no s'amaga (vida baixa, poques bales...).
	var needed := Callable()

var _blocks := {}


func _init() -> void:
	name = "Visibilitat"
	# En pausa també ha de poder amagar-ho tot.
	process_mode = Node.PROCESS_MODE_ALWAYS


func add_block(id: StringName, nodes: Array[Control], needed := Callable()) -> void:
	var block := Block.new()
	block.nodes = nodes
	block.needed = needed
	_blocks[id] = block
	_apply(block)


## Ensenya un bloc durant `time` segons.
func wake(id: StringName, time := DEFAULT_TIME) -> void:
	if _blocks.has(id):
		_blocks[id].left = maxf(_blocks[id].left, time)


## Cert si ara mateix el bloc s'hauria de veure.
func wants(id: StringName) -> bool:
	var block: Block = _blocks[id]
	if _covered():
		# La vida es queda visible amb una pantalla oberta: sense veure els PV
		# no es pot saber quant cal curar-se des de l'inventari.
		return id == &"life"
	# Construint, el mode ja diu les seves tecles i aquestes hi volen dir altres coses.
	if id == &"help" and GameState.build_mode:
		return false
	if GameSettings.access[&"hud_always"] or _asked():
		return true
	return block.left > 0.0 or (block.needed.is_valid() and bool(block.needed.call()))


## Hi ha una pantalla al davant: inventari, diàleg, mapa, pausa...
func _covered() -> bool:
	return GameState.modal_open or (is_inside_tree() and get_tree().paused)


func _asked() -> bool:
	return InputMap.has_action(&"show_hud") and Input.is_action_pressed(&"show_hud")


func _process(delta: float) -> void:
	var covered := _covered()
	for id in _blocks:
		var block: Block = _blocks[id]
		var shown := wants(id)
		if not covered:
			block.left = maxf(0.0, block.left - delta)
		var target := 1.0 if shown else 0.0
		if is_equal_approx(block.alpha, target):
			continue
		block.alpha = move_toward(block.alpha, target, delta * (FADE_IN if shown else FADE_OUT))
		if covered and id != &"life":
			block.alpha = 0.0
		_apply(block)


func _apply(block: Block) -> void:
	for node in block.nodes:
		node.modulate.a = block.alpha
