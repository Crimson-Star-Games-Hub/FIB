extends Door
## Sortida del clavegueram per l'escala de gat i la tapa del sostre.
##
## Reaprofita la detecció del jugador, el prompt, l'àrea d'interacció i la
## transició de `Door`, però no construeix cap model de porta ni cap col·lisió:
## l'escala metàl·lica (`CV_SteelLadder`) i la tapa rodona (`CV_HatchCover`)
## ja són al món i són la representació visual de la sortida. Igual que la
## tapa del carrer, en interactuar-hi es carrega l'escena de destinació amb la
## pantalla de càrrega i el flag d'arribada.

## Caixa d'interacció que envolta l'escala i la tapa (amplada × alçada).
const INTERACT_WIDTH := 1.35
const INTERACT_HEIGHT := 4.2
## Alçada del prompt dins del node (el node és al mig de l'escala).
const PROMPT_LOCAL_Y := -0.35
## Pausa breu abans de la pantalla de càrrega, com a les portes de transició.
const CLIMB_HOLD_TIME := 0.22


func _ready() -> void:
	width = INTERACT_WIDTH
	height = INTERACT_HEIGHT
	metal_door = true
	super._ready()
	if _prompt != null:
		_prompt.position = Vector3(0.0, PROMPT_LOCAL_Y, 0.0)


## No hi ha cap fulla de porta: l'escala i la tapa són l'única geometria.
func _build_visual() -> void:
	pass


## No cal so de frontissa; pujar l'escala no és obrir una porta.
func _build_audio() -> void:
	pass


func _play_open_sound() -> void:
	pass


func _play_close_sound() -> void:
	pass


func _begin_transition() -> void:
	if _transitioning:
		return
	_transitioning = true
	if _prompt != null:
		_prompt.visible = false
	GameState.modal_open = true
	await get_tree().create_timer(CLIMB_HOLD_TIME).timeout
	if not is_inside_tree():
		return
	_apply_arrival_flag()
	LoadingScreen.change_scene_to(scene_path, transition_title)
