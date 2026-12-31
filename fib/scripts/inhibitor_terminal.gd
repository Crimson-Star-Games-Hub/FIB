class_name InhibitorTerminal
extends Node3D
## Ordinador de control del búnker. Amb el paper de la contrasenya a l'inventari,
## el jugador pot encendre l'Inhibidor. L'activació marca el flag
## `tt_inhib_dialeg`, que desbloqueja la recompensa de l'Alcalde i completa
## l'objectiu de la missió `despertar`.

signal activated

const REQUIRED_ITEM := &"paper_contrasenya"
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
## Llindar de mirada per interactuar amb l'ordinador.
const LOOK_MIN_DOT := 0.8

var _player_nearby := false
var _player: Node3D = null
var _prompt: Label3D
var _screen: ShaderMaterial
var _lamp: OmniLight3D
var _lamp_mat: StandardMaterial3D
var _activated := false


func _ready() -> void:
	add_to_group("interaction_targets")
	_build_visual()
	_build_prompt()
	_build_detection_area()
	var dm := _dialogue_manager()
	if dm != null and bool(dm.get_flag("tt_inhib_dialeg", false)):
		_apply_active_state(false)


## La màquina ja no hi és: l'ordinador continua encès, però no hi troba res.
func show_destroyed() -> void:
	AnimatedScreens.show_page(_screen, ScreenPages.Page.NO_REPLY, AnimatedScreens.RED)


func _build_visual() -> void:
	# Asset hero de Blender (BrutalistAssets): taula, monitor CRT, teclat i
	# cables. La pantalla i el pilot en tenen material propi per poder canviar-los.
	var console := BrutalistAssets.spawn_bunker(self, "terminal", Vector3.ZERO, 0.0,
		1.0, true, "OrdinadorHero")
	if console != null:
		_screen = AnimatedScreens.isolate(console)
		_lamp_mat = BrutalistAssets.duplicate_named_material(console, "MAT_TerminalLamp")
	_lamp = OmniLight3D.new()
	_lamp.position = Vector3(0.66, 1.11, 0.36)
	_lamp.light_color = Color(1.0, 0.16, 0.08)
	_lamp.light_energy = 0.7
	_lamp.omni_range = 2.2
	add_child(_lamp)



func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.text = "Usar l'ordinador [E]"
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0, 1.95, 0)
	_prompt.visible = false
	add_child(_prompt)


func _build_detection_area() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.2
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		if _prompt != null:
			_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_player = null
		if _prompt != null:
			_prompt.visible = false


func _player_camera() -> Camera3D:
	return InteractionAimScript.player_camera(_player)


func _look_dot(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	return InteractionAimScript.best_grid_dot(cam, global_transform,
		Vector3(-0.55, 0.0, -0.2), Vector3(0.55, 1.7, 0.2), Vector3i(5, 5, 5))


func _is_player_looking() -> bool:
	return _look_dot(_player_camera()) >= LOOK_MIN_DOT


## Puntuació per al gestor central: -1 si el jugador no és a prop o no mira
## prou l'ordinador; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby:
		return -1.0
	var dot := _look_dot(cam)
	return dot if dot >= LOOK_MIN_DOT else -1.0


## Executa la interacció (encén l'Inhibidor o informa del que falta) des del
## gestor central.
func interact() -> void:
	_interact()


func _interact() -> void:
	var state := _dialogue_manager()
	if state != null and bool(state.get_flag("inhibidor_destruit", false)):
		_show("No respon. A l'altra banda ja no queda res per encendre.")
		return
	if _activated:
		_show("L'Inhibidor ja està en marxa.")
		return
	if not GameState.has_item(REQUIRED_ITEM):
		_show("Cal el paper amb la contrasenya de l'Alcalde per encendre l'Inhibidor.")
		return
	var dm := _dialogue_manager()
	if dm != null:
		dm.set_flag("tt_inhib_dialeg", true)
	_apply_active_state(true)
	_show("Contrasenya acceptada. L'Inhibidor s'ha encès.")
	activated.emit()


func _apply_active_state(announce: bool) -> void:
	_activated = true
	AnimatedScreens.show_page(_screen, ScreenPages.Page.INHIBITOR_ON, AnimatedScreens.GREEN)
	if _lamp_mat != null:
		_lamp_mat.emission = Color(0.3, 1.0, 0.45)
	if _lamp != null:
		_lamp.light_color = Color(0.35, 1.0, 0.5)
		_lamp.light_energy = 1.1
	if _prompt != null:
		_prompt.text = "Inhibidor actiu [E]"
	if announce:
		var hud := get_tree().get_first_node_in_group("hud")
		if hud != null and hud.has_method("show_feedback"):
			hud.show_feedback("INHIBIDOR ACTIVAT")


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
