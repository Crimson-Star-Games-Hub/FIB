extends Node
## Guard de tancament de la finestra (autoload `QuitGuard`).
##
## Quan el jugador prem la X de la finestra o tanca el joc des del sistema,
## Godot no ha de sortir directament si hi ha una partida en curs: primer es
## demana confirmació. Al menú principal es pot sortir sense preguntar.
##
## El diàleg és un `ConfirmationDialog` fill d'aquest autoload, de manera que
## funciona també amb el joc en pausa (`process_mode = ALWAYS`).

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

const MAIN_MENU_SCENE := LocationRegistryScript.MAIN_MENU_SCENE
const DIALOG_TITLE := "SORTIR DEL JOC"
const DIALOG_TEXT := "Vols sortir del joc?\nEls canvis que no hagis guardat es perdran."

var _dialog: ConfirmationDialog


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Desactivem el tancament automàtic per poder interceptar la petició.
	get_tree().auto_accept_quit = false
	_dialog = ConfirmationDialog.new()
	_dialog.name = "ConfirmacioTancar"
	_dialog.title = DIALOG_TITLE
	_dialog.dialog_text = DIALOG_TEXT
	_dialog.ok_button_text = "SORTIR"
	_dialog.cancel_button_text = "CANCEL·LAR"
	_dialog.confirmed.connect(_on_confirmed)
	add_child(_dialog)


## En sortir del joc, cap tasca de fons no es pot quedar a mitges.
func _exit_tree() -> void:
	FeinaAPart.acaba_tot()


func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_CLOSE_REQUEST:
		return
	if not is_inside_tree():
		return
	var tree := get_tree()
	if tree == null:
		return
	var scene := tree.current_scene
	if scene == null or scene.scene_file_path == MAIN_MENU_SCENE:
		tree.quit()
		return
	if _dialog == null:
		tree.quit()
		return
	_dialog.popup_centered()


func _on_confirmed() -> void:
	if is_inside_tree():
		var save_game := get_node_or_null("/root/SaveGame")
		if save_game != null and save_game.has_method("can_save") and bool(save_game.call("can_save")):
			save_game.call("autosave_now", true)
		get_tree().quit()
