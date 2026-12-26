extends Node3D
## Escena base del joc principal (fora de la introducció de la mansió).
##
## La primera entrada desactiva el mode de primera missió (el HUD mostra XP,
## Vaines, equipament i atributs), neteja els flags i carrega les missions del
## joc principal. Les entrades posteriors (per exemple, tornant de El Raso)
## conserven la partida i no repeteixen el despertar.
##
## L'escena comença a l'Hospital Central en ruïnes: el jugador desperta d'un
## coma a la sala de recuperació i el **Doctor Garcia**, que és al costat del
## llit, li explica què ha passat i que l'Alcalde vol parlar amb ell. La
## conversa de despertar s'inicia automàticament al cap d'un moment. Si el
## jugador torna del poble, apareix davant de la porta de sortida.

## Directori de les missions del joc principal (subdirectoris a `quests/`).
const MAIN_QUEST_DIR := "res://quests/"
## Diàleg del metge que desperta el jugador.
const WAKE_DIALOGUE := &"doctor_garcia"
const WAKE_NPC_NAME := "Doctor Garcia"
## Petita pausa perquè el jugador vegi l'escena abans que s'obri el diàleg.
const WAKE_DELAY := 1.0
## Propietari del modal temporal que bloqueja el control durant la pausa del
## despertar (evita girar la càmera i parlar amb el Doctor sense veure'l).
const WAKE_MODAL := &"wake"
## Alçada a la qual mira la càmera del jugador en orientar-se cap al Doctor.
const WAKE_LOOK_HEIGHT := 1.55
## Alçada dels ulls de reserva si la càmera encara no és a l'arbre.
const WAKE_EYE_HEIGHT := 1.6


## Posició interior de l'hospital on apareix el jugador quan torna de El Raso
## (just davant de la porta de sortida del passadís central).
const ENTRANCE_POSITION := Vector3(-6.0, 0.2, 25.6)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false
	# Només la primera entrada (el despertar) reinicia els flags i les
	# missions. En tornar de El Raso a l'hospital, la partida s'ha de conservar.
	if not GameState.woke_up:
		DialogueManager.flags.clear()
		QuestManager.load_quests(MAIN_QUEST_DIR)
		# La missió de l'origen viu en un directori propi: es carrega i s'activa
		# només quan el personatge ja l'ha triada a la creació.
		QuestManager.start_origin_quest(GameState.character_origin)


func _ready() -> void:
	if GameState.hospital_entry_from_raso:
		GameState.hospital_entry_from_raso = false
		_place_player_at_entrance()
	else:
		_start_wake_sequence()


## Quan el jugador torna del poble, apareix dins del passadís, davant de la
## porta que acaba de travessar.
func _place_player_at_entrance() -> void:
	# Si el jugador va sortir abans d'acabar el despertar, donem la introducció
	# per passada perquè no es reiniciïn els flags en futures visites.
	GameState.woke_up = true
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = ENTRANCE_POSITION
		body.rotation.y = PI


## Obre el diàleg de despertar un cop l'escena ha arrencat. Si el jugador ja
## té una altra pantalla oberta (per exemple, per una càrrega immediata), no
## s'hi sobreposa.
func _start_wake_sequence() -> void:
	# Si ja s'ha despertat abans, no es repeteix la conversa.
	if GameState.woke_up:
		return
	# Durant la pausa el control queda bloquejat amb un modal i la càmera mira
	# el Doctor: així no es pot girar i obrir el diàleg mirant cap a una altra
	# banda. El modal es retira just abans d'obrir el diàleg (que n'apila un).
	var wake_locked := false
	if not GameState.modal_open:
		_face_player_at_doctor()
		GameState.push_modal(WAKE_MODAL)
		wake_locked = true
	await get_tree().create_timer(WAKE_DELAY).timeout
	if not is_inside_tree():
		return
	if wake_locked and GameState.has_modal(WAKE_MODAL):
		if GameState.modal_owner() != WAKE_MODAL:
			GameState.pop_modal(WAKE_MODAL)
			return
		GameState.pop_modal(WAKE_MODAL)
	elif GameState.modal_open:
		if wake_locked:
			GameState.pop_modal(WAKE_MODAL)
		return
	GameState.woke_up = true
	if not DialogueManager.start_dialogue(WAKE_DIALOGUE, WAKE_NPC_NAME):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Retira el modal de la pausa si l'escena es descarrega abans que venci el
## temporitzador (canvi d'escena forçós, càrrega o tancament de les proves).
func _exit_tree() -> void:
	if GameState.has_modal(WAKE_MODAL):
		GameState.pop_modal(WAKE_MODAL)


## Gira el jugador i la càmera cap al Doctor Garcia perquè el despertar es
## vegi de cara. Només s'usa en la pausa inicial abans del diàleg.
func _face_player_at_doctor() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var doctor: Node3D = null
	for node in get_tree().get_nodes_in_group("npcs"):
		if node is Node3D and String(node.get("dialogue_id")) == String(WAKE_DIALOGUE):
			doctor = node as Node3D
			break
	if doctor == null:
		return
	var head := player.get_node_or_null("Head") as Node3D
	var camera := player.get_node_or_null("Head/Camera3D") as Node3D
	var eye: Vector3 = camera.global_position if camera != null \
		else player.global_position + Vector3(0.0, WAKE_EYE_HEIGHT, 0.0)
	var to_target := doctor.global_position + Vector3(0.0, WAKE_LOOK_HEIGHT, 0.0) - eye
	var flat := Vector2(to_target.x, to_target.z)
	if flat.length_squared() < 0.000001:
		return
	player.rotation.y = atan2(-to_target.x, -to_target.z)
	if head != null:
		head.rotation.x = atan2(to_target.y, flat.length())
