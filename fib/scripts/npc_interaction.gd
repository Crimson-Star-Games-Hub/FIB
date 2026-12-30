extends RefCounted
## Tracte d'un `NPC` amb el jugador i amb altres NPCs: detecció, prompt, frase
## d'aproximació, diàleg, botiga i converses ambientals.

const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
## Segons de parla per lletra, i límits d'una frase.
const TALK_PER_LETTER := 0.055
const TALK_MIN := 1.2
const TALK_MAX := 14.0

const GOLD := Color(0.83, 0.65, 0.25)
# Mentre dura una conversa, l'NPC deixa la patrulla, camina fins al punt de
# trobada, es queda quiet mirant l'altre NPC i no respon al jugador.
const CONVERSATION_WALK_TIMEOUT := 6.0

var npc: NPC
var _proximity_line_spoken := false
var convo_walk_target: Variant = null  # Vector3 o null
var convo_face := Vector3.ZERO
var convo_arrived := false
var convo_hold := false
var _convo_t := 0.0


var _prompt_before := false


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Escolta l'inici i el final dels diàlegs perquè l'NPC que parla faci el gest
## de parlar mentre dura la conversa.
func connect_dialogue_signals() -> void:
	var dm := npc._dialogue_manager()
	if dm == null:
		return
	if dm.has_signal("dialogue_started") and not dm.dialogue_started.is_connected(_on_dialogue_started):
		dm.dialogue_started.connect(_on_dialogue_started)
	if dm.has_signal("dialogue_ended") and not dm.dialogue_ended.is_connected(_on_dialogue_ended):
		dm.dialogue_ended.connect(_on_dialogue_ended)
	if dm.has_signal("dialogue_updated") and not dm.dialogue_updated.is_connected(_on_dialogue_updated):
		dm.dialogue_updated.connect(_on_dialogue_updated)


func _on_dialogue_started(npc_id: StringName, npc_name: String) -> void:
	if npc._dead:
		return
	var matches := (not npc.dialogue_id.is_empty() and npc_id == npc.dialogue_id) \
		or (not npc.display_name.is_empty() and npc_name == npc.display_name)
	if matches:
		npc._presence.in_dialogue = true
		npc.set_speaking(true)
		# Mentre es parla, el rètol «Parlar [E]» fa nosa davant de la cara.
		_prompt_before = npc._prompt != null and npc._prompt.visible
		if npc._prompt != null:
			npc._prompt.visible = false


## Parla el temps que duraria la frase i després espera la resposta. Si la frase té
## veu gravada, `npc_presence.gd` ho allarga o ho talla perquè duri el mateix.
func _on_dialogue_updated(node: Dictionary, _available: Array) -> void:
	if npc._character != null:
		npc._character.voiced = false
	if npc._speaking and not npc._dead and npc._animator != null:
		npc._animator.play_talk_burst(talk_time(String(node.get("text", ""))))


static func talk_time(text: String) -> float:
	return clampf(text.length() * TALK_PER_LETTER, TALK_MIN, TALK_MAX)


func _on_dialogue_ended() -> void:
	npc._presence.in_dialogue = false
	if npc._speaking:
		npc.set_speaking(false)
		if _prompt_before and npc._prompt != null:
			npc._prompt.visible = npc._player_nearby and npc.has_interaction() and not npc._dead
		_prompt_before = false


## El director li demana d'anar a un punt per conversar amb un altre NPC.
## `face` és la posició de l'altre NPC (per mirar-lo en arribar).
func walk_to_conversation(target: Vector3, face: Vector3) -> void:
	if npc._dead:
		return
	convo_walk_target = target
	convo_face = face
	convo_arrived = false
	convo_hold = false
	_convo_t = 0.0
	npc.velocity = Vector3.ZERO
	if npc._prompt != null:
		npc._prompt.visible = false


func convo_walk(delta: float) -> void:
	_convo_t += delta
	var target: Vector3 = convo_walk_target
	var to: Vector3 = target - npc.global_position
	to.y = 0.0
	var dist := to.length()
	if dist < 0.3 or _convo_t >= CONVERSATION_WALK_TIMEOUT:
		convo_walk_target = null
		convo_arrived = true
		npc.velocity.x = 0.0
		npc.velocity.z = 0.0
		npc._face_towards(convo_face, delta, 6.0)
		return
	npc._routine.walk_towards(target, maxf(npc.patrol_speed, 1.2), delta)


## Cert quan l'NPC ja és al punt de trobada (o ha esgotat el temps).
func has_reached_conversation_spot() -> bool:
	return convo_arrived


## Comença la conversa pròpiament: quiet i mirant l'altre NPC.
func begin_conversation(face_pos: Vector3) -> void:
	if npc._dead:
		return
	convo_walk_target = null
	convo_arrived = true
	convo_hold = true
	_convo_t = 0.0
	convo_face = face_pos
	npc.velocity = Vector3.ZERO
	npc.set_speaking(false)
	if npc._prompt != null:
		npc._prompt.visible = false


## Allibera l'NPC: torna a la patrulla normal.
func end_conversation() -> void:
	convo_hold = false
	convo_walk_target = null
	convo_arrived = false
	_convo_t = 0.0
	npc.set_speaking(false)
	if npc._prompt != null and npc._player_nearby and not npc._dead:
		npc._prompt.visible = npc.has_interaction()


## Cert mentre parla amb un altre NPC (caminant cap a ell o ja plantat).
func is_talking() -> bool:
	return convo_hold or convo_walk_target != null


## Disponible per a una conversa ambiental: viu, quiet i sense el jugador a
## tocar (perquè el jugador no li obri un diàleg al mig).
func is_available_for_chatter() -> bool:
	return (not npc._dead and not npc._away and not npc._gather_active and not npc._chaos_active
		and not npc._fleeing and not npc._sleeping and not npc._going_home
		and not npc._returning_to_post and not is_talking() and not npc._player_nearby)


func build_prompt() -> void:
	npc._prompt = Label3D.new()
	npc._prompt.text = npc.interaction_prompt_text()
	npc._prompt.font_size = 24
	npc._prompt.modulate = GOLD
	npc._prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	npc._prompt.position = Vector3(0, npc._body.model_height() + NPC.PROMPT_OFFSET, 0)
	npc._prompt.visible = false
	npc.add_child(npc._prompt)


func build_detection_area() -> void:
	var area := Area3D.new()
	npc._detection_area = area
	area.collision_layer = 0
	area.collision_mask = 1  # detecta el jugador
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = npc.detection_radius
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	npc.add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if npc._dead or npc._sleeping or npc._going_home:
		return
	if body.is_in_group("player"):
		npc._player_nearby = true
		npc._player = body
		# Durant el brot o una conversa entre NPCs no s'ofereix el diàleg. Els
		# NPCs sense diàleg ni botiga (encara pendent d'escriure) tampoc no
		# mostren el prompt de "Parlar" ni el de "Comprar".
		npc._prompt.visible = (npc.has_interaction()
			and not npc.is_companion
			and not is_talking()
			and not npc._gather_active
			and not npc._chaos_active
			and not npc._fleeing)
		maybe_say_proximity_line()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		npc._player_nearby = false
		npc._prompt.visible = false
		if not npc.proximity_line_once:
			_proximity_line_spoken = false


## Mostra la frase d'aproximació (una sola vegada si `proximity_line_once`).
func maybe_say_proximity_line() -> void:
	if _proximity_line_spoken:
		return
	# Sense frase pròpia, se't nota la fama que tens amb la seva gent.
	var line := npc.proximity_line
	if line.is_empty() and npc.has_interaction() and not npc.is_companion \
			and not npc.is_hostile() and not npc.is_sleeping():
		line = Faction.greeting(npc.faction)
	if line.is_empty():
		return
	# Si hi ha un límit vertical, no parla fins que el jugador és a la mateixa
	# alçada (o prou a prop). Així un avís a l'escala no surt des del replà de
	# sota, travessant el forjat.
	if not _proximity_height_ok():
		return
	_proximity_line_spoken = true
	if npc._animator != null:
		npc._animator.play_talk_burst(4.0)
	if not npc.is_inside_tree():
		return
	var hud := npc.get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle(npc.proximity_speaker if not npc.proximity_speaker.is_empty() \
			else npc.display_name, line, 4.0)


## Cert si el jugador és prou a prop en vertical per sentir la frase.
func _proximity_height_ok() -> bool:
	if npc.proximity_max_height_diff < 0.0:
		return true
	var player := npc._player_node()
	if player == null:
		return false
	return absf(player.global_position.y - npc.global_position.y) <= npc.proximity_max_height_diff


## Puntuació per al gestor central: -1 si l'NPC no es pot interactuar ara
## mateix o no es mira prou; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not npc._player_nearby or npc._dead or npc._sleeping or npc._going_home or npc._away \
			or npc._fleeing or is_talking() or npc._hostile or npc.is_companion \
			or npc._chaos_active or npc._gather_active or not npc.has_interaction():
		return -1.0
	var dot := _look_dot_for(cam)
	return dot if dot >= InteractionAimScript.DEFAULT_MIN_DOT else -1.0


## Executa la interacció (inicia el diàleg o obre la botiga del venedor) des
## del gestor central.
func interact() -> void:
	if npc.interact_override.is_valid():
		var handled: Variant = npc.interact_override.call(npc)
		if bool(handled):
			return
	_start_dialogue()


func player_camera() -> Camera3D:
	var p: Node3D = npc._player
	if p == null or not is_instance_valid(p):
		p = null
		if npc.is_inside_tree():
			var found := npc.get_tree().get_first_node_in_group("player")
			if found is Node3D:
				p = found as Node3D
				npc._player = p
	return InteractionAimScript.player_camera(p)


func _look_dot_for(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	# L'NPC és un humanoide: es pot parlar-hi mirant a qualsevol part
	# (caps, tronc, cames), no només el centre.
	return InteractionAimScript.best_grid_dot(cam, npc.global_transform,
		Vector3(-0.35, 0.0, -0.25), Vector3(0.35, 1.8, 0.25), Vector3i(5, 5, 5))


func _look_dot() -> float:
	return _look_dot_for(player_camera())


func is_player_looking(min_dot: float = 0.8) -> bool:
	return _look_dot() >= min_dot


func _start_dialogue() -> void:
	if npc._dead or npc._hostile or npc.is_companion or npc._sleeping or npc._going_home or npc._fleeing \
			or is_talking() or npc._chaos_active or npc._gather_active:
		return
	if npc.dialogue_id == &"":
		if not npc.vendor_id.is_empty():
			_request_vendor_shop()
		return
	var dm: Node = npc._dialogue_manager()
	if dm == null:
		return
	var ok: bool = dm.start_dialogue(npc.dialogue_id, npc.display_name)
	if ok:
		pass  # El DialogueScreen gestiona modal_open i el ratolí.


## Obre directament la botiga del venedor (NPC sense diàleg encara). Passa pel
## DialogueManager perquè el HUD és qui escolta `shop_requested`.
func _request_vendor_shop() -> bool:
	if npc.vendor_id == &"" or not npc.is_inside_tree():
		return false
	var dm: Node = npc._dialogue_manager()
	if dm == null or not dm.has_method("request_shop"):
		return false
	dm.request_shop(npc.vendor_id)
	return true
