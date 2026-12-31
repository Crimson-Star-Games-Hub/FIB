extends "res://scripts/scene_exit_trigger.gd"
## Porta entre dos districtes de la mateixa ciutat: es travessa caminant, sense pantalla de càrrega.
##
## En acostar-s'hi, `districte_transit.gd` munta l'altre costat a trossos; en creuar el pla de la porta
## es canvia d'escena conservant lloc, mirada i velocitat. Si encara no està a punt, es fa el canvi de sempre.

const TRANSIT := preload("res://scripts/ciutats/districte_transit.gd")
const PREPARE_AT := 36.0
## Metres enllà del pla de la porta: en tornar cal desfer-los, i així no s'hi rebota.
const SWAP_DEPTH := 0.3
const MAX_DEPTH := 4.0
const SIDE_SLACK := 0.6
const MAX_RISE := 4.0

## Unió de `districte_unio.gd`.
var unio: Dictionary = {}


func _ready() -> void:
	super()
	# La caixa ja no fa res: el que compta és travessar el pla.
	set_deferred("monitoring", false)


func _physics_process(_delta: float) -> void:
	if _busy or get_viewport() != get_tree().root:
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var offset := player.global_position - (unio["at"] as Vector3)
	if offset.length() > PREPARE_AT:
		return
	var transit := TRANSIT.of(get_tree())
	var depth := offset.dot(unio["out"])
	if depth > -PREPARE_AT:
		transit.prepara(unio["id"], offset.length())
	var side := (offset - (unio["out"] as Vector3) * depth)
	if depth < SWAP_DEPTH or depth > MAX_DEPTH or absf(side.y) > MAX_RISE \
			or Vector2(side.x, side.z).length() > float(unio["half"]) + SIDE_SLACK:
		return
	if GameState.modal_open or GameState.is_dead():
		return
	if transit.a_punt(unio["id"]):
		_busy = true
		transit.creua(unio, player)
		_busy = false
	else:
		_on_body_entered(player)
