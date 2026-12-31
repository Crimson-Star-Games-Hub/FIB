class_name ComputerTerminal
extends Node3D
## Ordinador que es pot fer servir amb [E]: obre la pantalla retro del HUD
## (`TerminalScreen`) amb el que diu el seu fitxer `terminals/<id>.json`.
##
## Aquí hi ha les dades i què passa en triar una opció; la pantalla només ho
## dibuixa. Un ordinador amb accions pròpies (l'Inhibidor) hereta d'aquesta
## classe i respon a `run_action()`. Un ordinador sense cap opció a la vista
## no es pot usar. Guia: `documentation/FIB/Escriure als ordinadors.md`.

const TERMINAL_DIR := "res://terminals/"
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
## Llindar de mirada per interactuar amb l'ordinador.
const LOOK_MIN_DOT := 0.8
const DETECTION_RADIUS := 2.2
## Distància del rètol [E] per sobre del node.
const PROMPT_HEIGHT := 0.75

const PHOSPHOR_AMBER := Color(1.0, 0.64, 0.2)
const PHOSPHOR_GREEN := Color(0.38, 1.0, 0.52)

var terminal_id: StringName = &""
## Caixa local que s'ha de mirar per usar-lo.
var look_from := Vector3(-0.3, 0.0, -0.25)
var look_to := Vector3(0.3, 0.5, 0.25)
## Cert si només es pot usar des del costat de la pantalla.
var front_only := false

var _data := {}
var _player_nearby := false
var _player: Node3D = null
var _prompt: Label3D


## Contingut d'un ordinador (buit si no té fitxer o està mal escrit).
static func load_data(id: StringName) -> Dictionary:
	var path := TERMINAL_DIR + String(id) + ".json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		return parsed
	push_warning("L'ordinador «%s» té el fitxer JSON mal escrit" % id)
	return {}


## Fa usable un ordinador que ja és a l'escena com a decoració. No crea res si
## el seu fitxer encara no té cap opció escrita. La
## pantalla mira cap a +Z abans de girar `yaw_deg`.
static func attach(parent: Node3D, id: StringName, pos: Vector3, yaw_deg: float) -> ComputerTerminal:
	if not _has_content(load_data(id).get("options", [])):
		return null
	var terminal := ComputerTerminal.new()
	terminal.terminal_id = id
	terminal.name = "Ordinador_%s" % id
	terminal.position = pos
	terminal.rotation_degrees.y = yaw_deg
	terminal.front_only = true
	parent.add_child(terminal)
	return terminal


static func _has_content(from: Array) -> bool:
	for option: Dictionary in from:
		if not option.has("options") or _has_content(option["options"]):
			return true
	return false


func _ready() -> void:
	add_to_group("interaction_targets")
	_data = load_data(terminal_id)
	_build_visual()
	_build_prompt()
	_build_detection_area()
	set_process(false)


## El rètol surt i s'amaga segons des d'on es mira i si queda res per veure.
func _process(_delta: float) -> void:
	_prompt.visible = _is_in_front(_player) and is_usable()


func _is_in_front(viewer: Node3D) -> bool:
	return viewer != null and (not front_only or to_local(viewer.global_position).z > 0.0)


## Qui porta model propi el crea aquí.
func _build_visual() -> void:
	pass


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.text = "Usar l'ordinador [E]"
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0, PROMPT_HEIGHT, 0)
	_prompt.visible = false
	add_child(_prompt)


func _build_detection_area() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = DETECTION_RADIUS
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		set_process(true)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_player = null
		set_process(false)
		_prompt.visible = false


# --- Interacció ----------------------------------------------------------------

## Puntuació per al gestor central: -1 si el jugador no és a prop o no mira
## prou l'ordinador; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby or not _is_in_front(cam) or not is_usable():
		return -1.0
	var dot := _look_dot(cam)
	return dot if dot >= LOOK_MIN_DOT else -1.0


## Executa la interacció des del gestor central.
func interact() -> void:
	_interact()


func _interact() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("open_terminal"):
		hud.open_terminal(self)


func _look_dot(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	return InteractionAimScript.best_grid_dot(cam, global_transform,
		look_from, look_to, Vector3i(5, 5, 5))


# --- Contingut -----------------------------------------------------------------

func is_usable() -> bool:
	return not visible_options(options()).is_empty()


func title() -> String:
	return String(_data.get("title", "ORDINADOR"))


## Color de la pantalla: «ambre» o «verd» al fitxer.
func phosphor() -> Color:
	return PHOSPHOR_GREEN if String(_data.get("phosphor", "ambre")) == "verd" else PHOSPHOR_AMBER


func options() -> Array:
	return _data.get("options", [])


## Opcions que es veuen ara: les que compleixen la condició i, de les
## carpetes, només les que tenen alguna cosa a dins.
func visible_options(from: Array) -> Array:
	var out: Array = []
	var dm := _dialogue_manager()
	for option: Dictionary in from:
		if option.has("condition") and dm != null and not dm.check_condition(option["condition"]):
			continue
		if option.has("options") and visible_options(option["options"]).is_empty():
			continue
		out.append(option)
	return out


## Aplica una opció de text o d'acció i torna el que ha de sortir per pantalla:
## `{"text": String, "ok": bool}`.
func choose(option: Dictionary) -> Dictionary:
	var result := {"text": entry_text(option), "ok": true}
	if option.has("action"):
		result.merge(run_action(StringName(String(option["action"]))), true)
	if bool(result["ok"]) and option.has("effects"):
		_dialogue_manager().apply_effects(option["effects"])
	return result


## El text pot ser una sola cadena o una llista de paràgrafs.
static func entry_text(option: Dictionary) -> String:
	var text: Variant = option.get("text", "")
	return "\n\n".join(PackedStringArray(text)) if text is Array else String(text)


## Accions pròpies d'un ordinador: torna `{"text", "ok"}` i, si no ha pogut
## fer-la (`ok` fals), els efectes de l'opció no s'apliquen.
func run_action(action: StringName) -> Dictionary:
	push_warning("L'ordinador «%s» no sap fer l'acció «%s»" % [terminal_id, action])
	return {"ok": false}


func _show(text: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle("Ordinador", text, 4.5)
	else:
		print(text)


func _dialogue_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")
