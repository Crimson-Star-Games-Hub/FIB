extends RefCounted
## Atenció d'un `NPC`: què mira, si la boca segueix la veu gravada i a quina alçada
## és el terra que trepitja.

const INTERVAL := 0.2
## Distància a què es mira qui parla i qui passa.
const SPEAKER_RANGE := 6.0
const PLAYER_RANGE := 3.5
## Qui no parla amb el jugador li dona un cop d'ull i torna al que feia.
const GLANCE_CYCLE := 9.0
const GLANCE_TIME := 3.2
## El terra es torna a mirar cada tants metres, o fins que se sap del cert.
const GROUND_STEP := 0.3
const GROUND_SPEED := 0.5

var npc: NPC
## Cert mentre és l'interlocutor del diàleg obert.
var in_dialogue := false
var _next := 0.0
var _clock := 0.0
var _lift := 0.0
var _wanted_lift := 0.0
var _probed := Vector3.INF
var _exact := false
var _first := true

## Qui parla ara mateix, perquè els altres el mirin.
static var _speakers: Array[NPC] = []


func _init(owner_npc: NPC) -> void:
	npc = owner_npc
	_clock = float(owner_npc.get_instance_id() % 97) * 0.1
	owner_npc.tree_exiting.connect(_leave)


func _leave() -> void:
	_speakers.erase(npc)


func speaking_changed(on: bool) -> void:
	_speakers.erase(npc)
	if on:
		_speakers.append(npc)
	_next = 0.0


func tick(delta: float) -> void:
	_clock += delta
	GroundProbe.work()
	var presence := npc.presence()
	if presence == null:
		return
	_follow_voice(presence)
	_next -= delta
	if _next > 0.0:
		return
	_next = INTERVAL
	presence.grounded = npc.is_on_floor() and not npc._seat.is_in_control() \
		and npc._animator.current_pose() != CharacterAnimator.POSE_SIT
	presence.look_at = _pick_target()


## Alçada del terra visible per sobre de la col·lisió, suavitzada. Assegut no
## s'aplica: l'alçada la mana el seient.
func ground_lift(delta: float) -> float:
	if not npc.is_inside_tree() or not npc.is_visible_in_tree():
		return _lift
	if npc._seat.is_in_control():
		_wanted_lift = 0.0
	elif npc.is_on_floor() and (not _exact or npc.global_position.distance_to(_probed) > GROUND_STEP):
		_probed = npc.global_position
		var ground := GroundProbe.at(npc.get_world_3d(), _probed, [npc.get_rid()] as Array[RID], npc.collision_mask, npc)
		_exact = ground.get("exact", true)
		_wanted_lift = clampf(float(ground.get("y", _probed.y)) - _probed.y, 0.0, GroundProbe.MAX_LIFT)
		if _first and _exact:
			_first = false
			_lift = _wanted_lift
	_lift = move_toward(_lift, _wanted_lift, GROUND_SPEED * delta)
	return _lift


## Mentre sona la veu gravada, la boca la segueix i el gest dura el mateix.
func _follow_voice(presence: CharacterPresence) -> void:
	var on := in_dialogue and VoiceMouth.is_playing()
	if on:
		npc._animator.play_talk_burst(INTERVAL)
	elif presence.voiced:
		npc._animator.set_talking(false)
	presence.voiced = on


func _pick_target() -> Variant:
	if npc._sleeping or npc._fleeing or npc._chaos_active:
		return null
	var camera := npc.get_viewport().get_camera_3d()
	if in_dialogue or npc._hostile:
		return camera
	if npc._interaction.convo_hold:
		return _nearest_partner()
	var speaker := _nearest_speaker()
	if speaker != null:
		return speaker
	if camera != null and camera.global_position.distance_to(npc.global_position + Vector3.UP * 1.6) < PLAYER_RANGE \
			and (npc._player_nearby or fposmod(_clock, GLANCE_CYCLE) < GLANCE_TIME):
		return camera
	return null


func _nearest_speaker() -> NPC:
	var best: NPC = null
	var closest := SPEAKER_RANGE
	for other in _speakers:
		if not is_instance_valid(other) or other == npc or not other.is_inside_tree():
			continue
		var distance := other.global_position.distance_to(npc.global_position)
		if distance < closest:
			closest = distance
			best = other
	return best


## L'altre NPC de la conversa, encara que ara calli.
func _nearest_partner() -> Variant:
	for other in npc.get_tree().get_nodes_in_group("npcs"):
		if other != npc and (other as Node3D).global_position.distance_to(npc._interaction.convo_face) < 0.6:
			return other
	return npc._interaction.convo_face + Vector3.UP * 1.6
