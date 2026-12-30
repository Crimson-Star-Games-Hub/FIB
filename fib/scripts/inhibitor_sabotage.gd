extends InhibitorTerminal
## Rebentar l'Inhibidor des de la mateixa màquina. Només s'ofereix a qui té el
## contracte GA 01502 en curs, i demana confirmar-ho: l'Alcalde queda enemistat
## amb el jugador, el seu encàrrec fracassa i els drons continuen volant.

const QUEST := &"contracte_ga"
const DESTROYED_FLAG := "inhibidor_destruit"
const MAYOR_ENEMY_FLAG := "alcalde_atacat"
const CONFIRM_SECONDS := 6.0

signal destroyed

var _confirm_until := -1.0


static func is_destroyed() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var dm := tree.root.get_node_or_null("DialogueManager") if tree != null else null
	return dm != null and bool(dm.get_flag(DESTROYED_FLAG, false))


func _build_visual() -> void:
	pass


func _apply_active_state(_announce: bool) -> void:
	pass


func _build_prompt() -> void:
	super()
	_prompt.text = "Rebentar l'Inhibidor [E]"


func _can_sabotage() -> bool:
	var qm := get_tree().root.get_node_or_null("QuestManager")
	return qm != null and bool(qm.is_active(QUEST))


func _on_body_entered(body: Node3D) -> void:
	if _can_sabotage():
		super(body)


func _interact() -> void:
	if not _can_sabotage():
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now > _confirm_until:
		_confirm_until = now + CONFIRM_SECONDS
		_show("No hi haurà manera d'arreglar-lo, i l'Alcalde sabrà qui ha estat. Torna-ho a fer si n'estàs segur.")
		return
	sabotage()


func sabotage() -> void:
	var dm := _dialogue_manager()
	var qm := get_tree().root.get_node_or_null("QuestManager")
	# Primer el contracte: en fracassar l'encàrrec de l'Alcalde la nota desapareix.
	dm.set_flag(DESTROYED_FLAG, true)
	dm.set_flag(MAYOR_ENEMY_FLAG, true)
	dm.set_flag("tt_inhib_dialeg", false)
	qm.fail_quest(&"despertar", "HAS REBENTAT L'INHIBIDOR")
	if _prompt != null:
		_prompt.visible = false
	_player_nearby = false
	destroyed.emit()
