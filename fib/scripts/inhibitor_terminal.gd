class_name InhibitorTerminal
extends ComputerTerminal
## Ordinador de control del búnker. Des de la seva pantalla, i amb el paper de
## la contrasenya a l'inventari, el jugador pot encendre l'Inhibidor.
## L'activació marca el flag `tt_inhib_dialeg`, que desbloqueja la recompensa de
## l'Alcalde i completa l'objectiu de la missió `despertar`.

signal activated

const REQUIRED_ITEM := &"paper_contrasenya"
const ACTIVE_FLAG := "tt_inhib_dialeg"

var _screen: ShaderMaterial
var _lamp: OmniLight3D
var _lamp_mat: StandardMaterial3D
var _activated := false


func _init() -> void:
	terminal_id = &"inhibidor"
	look_from = Vector3(-0.55, 0.0, -0.2)
	look_to = Vector3(0.55, 1.7, 0.2)


func _ready() -> void:
	super()
	var dm := _dialogue_manager()
	if dm != null and bool(dm.get_flag(ACTIVE_FLAG, false)):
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
	super()
	_prompt.position = Vector3(0, 1.95, 0)


## La pantalla del joc fa el mateix color que la del model.
func phosphor() -> Color:
	return PHOSPHOR_GREEN if _activated else PHOSPHOR_AMBER


func _interact() -> void:
	var state := _dialogue_manager()
	if state != null and bool(state.get_flag("inhibidor_destruit", false)):
		_show("No respon. A l'altra banda ja no queda res per encendre.")
		return
	super()


func run_action(action: StringName) -> Dictionary:
	match action:
		&"estat":
			return {"ok": true, "text": "L'Inhibidor ja està en marxa." if _activated \
				else "L'Inhibidor està apagat."}
		&"encendre":
			return _turn_on()
	return super(action)


func _turn_on() -> Dictionary:
	if _activated:
		return {"ok": true, "text": "L'Inhibidor ja està en marxa."}
	if not GameState.has_item(REQUIRED_ITEM):
		return {"ok": false,
			"text": "Accés denegat.\n\nCal el paper amb la contrasenya de l'Alcalde per encendre l'Inhibidor."}
	var dm := _dialogue_manager()
	if dm != null:
		dm.set_flag(ACTIVE_FLAG, true)
	_apply_active_state(true)
	activated.emit()
	return {"ok": true, "text": "Contrasenya acceptada.\n\nL'Inhibidor s'ha encès."}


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
