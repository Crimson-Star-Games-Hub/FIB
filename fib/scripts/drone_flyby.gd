class_name DroneFlyby
extends Node3D
## **Dron de vigilància** que creua el cel de tant en tant.
##
## Mentre l'**Inhibidor** no estigui actiu (flag `tt_inhib_dialeg` de
## `DialogueManager`), aquest mòdul programa un vol cada interval aleatori: un
## dron petit creua el cel per sobre del jugador, a tota velocitat i a força
## alçada, amb el so de `assets/Sounds/drone_passing_by.mp3`. Quan l'inhibidor
## s'activa, deixa de programar vols i retira el que hi hagués en l'aire.
##
## És un **detall ambiental**, no un esdeveniment explícit: el dron passa lluny
## (desplaçat lateralment), no porta llums potents ni fa ombra a terra, i el so
## arriba atenuat per la distància.
##
## S'afegeix a les escenes exteriors (actualment `scenes/raso.tscn`), no com a
## autoload, perquè només té sentit on hi ha cel obert.

const INHIBITOR_FLAG := "tt_inhib_dialeg"
const DIALOGUE_MANAGER_PATH := "/root/DialogueManager"
const AUDIO_PATH := "res://assets/Sounds/drone_passing_by.mp3"

## El tall de l'àudio comença quan el so ja ha arrencat i s'atura abans de la
## cua de silenci del final. La duració del vol s'hi sincronitza.
const AUDIO_START := 13.0
const AUDIO_LENGTH := 13.5
const AUDIO_FADE_OUT := 1.5
const AUDIO_VOLUME_DB := 0.0
const AUDIO_UNIT_SIZE := 30.0
const AUDIO_MAX_DISTANCE := 240.0
## La música de fons baixa suaument mentre passa el dron perquè el brunzit no
## quedi ofegat per la ràdio.
const RADIO_PATH := "/root/Radio"

## Temps entre vols. El primer és més curt perquè el jugador en vegi un aviat.
const FIRST_DELAY_MIN := 25.0
const FIRST_DELAY_MAX := 60.0
const INTERVAL_MIN := 80.0
const INTERVAL_MAX := 170.0

## Geometria del pas: alçada sobre el jugador, mitja llargada del recorregut i
## desplaçament lateral (perquè passi de costat i no just pel damunt).
const ALTITUDE_MIN := 44.0
const ALTITUDE_MAX := 58.0
const CROSS_HALF_LENGTH := 120.0
const LATERAL_OFFSET_MIN := 45.0
const LATERAL_OFFSET_MAX := 95.0

const BODY_SIZE := Vector3(0.46, 0.16, 1.5)
const ARM_LENGTH := 0.95
const ROTOR_RADIUS := 0.3
const BODY_COLOR := Color(0.09, 0.10, 0.11)
const ROTOR_SPEED := 42.0
const BANK_ANGLE := 0.18

## El primer cop que el jugador veu un dron en pantalla es marca aquest flag.
## Desbloqueja la pregunta sobre sorolls i coses voladores als diàlegs.
const DRONE_SEEN_FLAG := "ha_vist_dron"

## Reacció ambiental dels NPC propers: una possibilitat per vol, un sol NPC i
## un subtítol que no obre diàleg.
const NPC_COMMENT_RADIUS := 30.0
const NPC_COMMENT_CHANCE := 0.4
const NPC_COMMENT_MIN_DELAY := 1.2
const NPC_COMMENT_MAX_DELAY := 3.2
const NPC_COMMENT_DURATION := 4.0
const NPC_COMMENT_LINES: Array[String] = [
	"Que ha sigut allò?",
	"Ho heu sentit!?",
	"Em sembla que m'estic tornant boig... escolto coses.",
	"Això no era un ocell.",
	"Ho has sentit, això? Com un brunzit...",
]

var _rng := RandomNumberGenerator.new()
var _delay := 0.0
var _flight: Node3D = null
var _flight_from := Vector3.ZERO
var _flight_to := Vector3.ZERO
var _flight_elapsed := 0.0
var _rotors: Array[Node3D] = []
var _audio: AudioStreamPlayer3D = null
var _dm: Node = null
var _radio: Node = null
var _seen := false
var _comment_delay := -1.0
var _comment_npc: Node3D = null
var _comment_line := ""


func _ready() -> void:
	_dm = get_node_or_null(DIALOGUE_MANAGER_PATH)
	_radio = get_node_or_null(RADIO_PATH)
	if _dm != null and _dm.has_signal("flag_changed"):
		_dm.flag_changed.connect(_on_flag_changed)
	_rng.randomize()
	if inhibitor_active(_dm):
		set_process(false)
		return
	_delay = pick_first_delay(_rng)
	set_process(true)


## Si l'escena es descarrega a mig vol, la música ha de recuperar el volum.
func _exit_tree() -> void:
	_set_ambient_duck(false)


func _process(delta: float) -> void:
	if _flight != null:
		_advance_flight(delta)
		return
	_delay -= delta
	if _delay <= 0.0:
		_launch()


## Cert si el jugador ja ha encès l'Inhibidor.
static func inhibitor_active(dm: Node) -> bool:
	if dm == null or not dm.has_method("get_flag"):
		return false
	return bool(dm.get_flag(INHIBITOR_FLAG, false))


## Interval aleatori entre vols, en segons.
static func pick_interval(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(INTERVAL_MIN, INTERVAL_MAX)


## Espera aleatòria abans del primer vol, en segons.
static func pick_first_delay(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(FIRST_DELAY_MIN, FIRST_DELAY_MAX)


## Trajectòria recta que creua el cel per sobre de `origin` (normalment el
## jugador). Retorna `{"from": Vector3, "to": Vector3, "distance": float}`.
static func flight_path(origin: Vector3, rng: RandomNumberGenerator) -> Dictionary:
	var angle := rng.randf() * TAU
	var travel := Vector3(cos(angle), 0.0, sin(angle))
	var side := Vector3(-travel.z, 0.0, travel.x)
	var altitude := rng.randf_range(ALTITUDE_MIN, ALTITUDE_MAX)
	var lateral := rng.randf_range(LATERAL_OFFSET_MIN, LATERAL_OFFSET_MAX)
	if rng.randf() < 0.5:
		lateral = -lateral
	var middle := Vector3(origin.x, altitude, origin.z) + side * lateral
	var from := middle - travel * CROSS_HALF_LENGTH
	var to := middle + travel * CROSS_HALF_LENGTH
	return {
		"from": from,
		"to": to,
		"distance": from.distance_to(to),
	}


func _on_flag_changed(flag: String, value: Variant) -> void:
	if flag == INHIBITOR_FLAG and bool(value):
		_stop_all()


## Atura la programació i retira el dron si encara és a l'aire.
func _stop_all() -> void:
	set_process(false)
	_clear_flight()


func _launch() -> void:
	var origin := _anchor()
	var plan := flight_path(origin, _rng)
	_flight_from = plan.get("from", origin + Vector3(0, ALTITUDE_MIN, 0))
	_flight_to = plan.get("to", origin + Vector3(0, ALTITUDE_MIN, 0))
	_flight_elapsed = 0.0
	_build_drone()
	_face_along(_flight_to - _flight_from)
	_seen = false
	_schedule_npc_comment()
	SoundCues.notify(self, "Brunzit d'un dron", _flight_from)
	_set_ambient_duck(true)


func _anchor() -> Vector3:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		return (player as Node3D).global_position
	return global_position


func _advance_flight(delta: float) -> void:
	_flight_elapsed += delta
	var t := clampf(_flight_elapsed / AUDIO_LENGTH, 0.0, 1.0)
	if _flight != null:
		_flight.global_position = _flight_from.lerp(_flight_to, t)
	for rotor in _rotors:
		if is_instance_valid(rotor):
			rotor.rotate_y(delta * ROTOR_SPEED)
	if not _seen:
		_check_seen_by_player()
	_update_npc_comment(delta)
	_fade_audio()
	if _flight_elapsed >= AUDIO_LENGTH:
		_clear_flight()
		_delay = pick_interval(_rng)


func _fade_audio() -> void:
	if _audio == null:
		return
	var remaining := AUDIO_LENGTH - _flight_elapsed
	if remaining < AUDIO_FADE_OUT:
		var gain := clampf(remaining / AUDIO_FADE_OUT, 0.0, 1.0)
		_audio.volume_db = lerpf(-60.0, AUDIO_VOLUME_DB, gain)


func _clear_flight() -> void:
	if _audio != null and is_instance_valid(_audio):
		_audio.stop()
	if _flight != null and is_instance_valid(_flight):
		_flight.queue_free()
	_flight = null
	_audio = null
	_rotors.clear()
	_reset_npc_comment()
	_set_ambient_duck(false)


# ============================================================================
#  Lectura del dron i reacció dels NPC
# ============================================================================

## Marca `ha_vist_dron` el primer cop que el dron entra a l'escena visible de
## la càmera. No n'hi ha prou de sentir-lo: cal veure'l.
func _check_seen_by_player() -> void:
	if _flight == null or not is_inside_tree():
		return
	if GameState.modal_open:
		return
	var viewport := get_viewport()
	if viewport == null:
		return
	var cam := viewport.get_camera_3d()
	if cam == null:
		return
	if not cam.is_position_in_frustum(_flight.global_position):
		return
	_seen = true
	_set_flag(DRONE_SEEN_FLAG, true)


## Tria, amb una probabilitat, un NPC viu i a prop perquè faci un comentari
## espontani mentre passa el dron.
func _schedule_npc_comment() -> void:
	_reset_npc_comment()
	if _rng.randf() > NPC_COMMENT_CHANCE:
		return
	var tree := get_tree()
	if tree == null:
		return
	var player := tree.get_first_node_in_group("player")
	if not player is Node3D:
		return
	var player_pos := (player as Node3D).global_position
	var candidates: Array[Node3D] = []
	for node in tree.get_nodes_in_group("npcs"):
		if not node is Node3D:
			continue
		var npc := node as Node3D
		if not _npc_can_comment(npc):
			continue
		if npc.global_position.distance_to(player_pos) > NPC_COMMENT_RADIUS:
			continue
		candidates.append(npc)
	if candidates.is_empty():
		return
	_comment_npc = candidates[_rng.randi_range(0, candidates.size() - 1)]
	_comment_line = NPC_COMMENT_LINES[
		_rng.randi_range(0, NPC_COMMENT_LINES.size() - 1)
	]
	_comment_delay = _rng.randf_range(NPC_COMMENT_MIN_DELAY, NPC_COMMENT_MAX_DELAY)


func _update_npc_comment(delta: float) -> void:
	if _comment_delay < 0.0:
		return
	_comment_delay -= delta
	if _comment_delay > 0.0:
		return
	_comment_delay = -1.0
	if GameState.modal_open:
		return
	if _comment_npc == null or not is_instance_valid(_comment_npc):
		return
	if not _npc_can_comment(_comment_npc):
		return
	var hud := get_tree().get_first_node_in_group("hud")
	if hud == null or not hud.has_method("show_subtitle"):
		return
	var speaker := String(_comment_npc.get("display_name"))
	if speaker.is_empty():
		speaker = "Veí"
	hud.show_subtitle(speaker, _comment_line, NPC_COMMENT_DURATION)


func _npc_can_comment(npc: Node3D) -> bool:
	if npc == null or not is_instance_valid(npc) or not npc.is_inside_tree():
		return false
	for method in [
		"is_dead", "is_sleeping", "is_going_home", "is_returning_to_post",
		"is_talking", "is_gathering", "is_panicking", "is_hostile", "is_away",
	]:
		if npc.has_method(method) and bool(npc.call(method)):
			return false
	return true


func _reset_npc_comment() -> void:
	_comment_delay = -1.0
	_comment_npc = null
	_comment_line = ""


func _set_flag(flag: String, value: Variant) -> void:
	if _dm != null and _dm.has_method("set_flag"):
		_dm.set_flag(flag, value)


## Baixa (o restaura) la música mentre el dron és a l'aire.
func _set_ambient_duck(active: bool) -> void:
	if _radio == null or not is_instance_valid(_radio):
		return
	if _radio.has_method("set_ambient_active"):
		_radio.set_ambient_active(active)


# ============================================================================
#  Construcció del dron
# ============================================================================

func _build_drone() -> void:
	var metal := MaterialFactory.make_metal(BODY_COLOR, 0.45, 907)
	var dark := MaterialFactory.make_material(Color(0.03, 0.035, 0.04), 0.7, 0.2, 0.7, 3.0, 908)
	var led := MaterialFactory.make_material(Color(0.5, 0.04, 0.03), 0.45, 0.0, 0.3, 2.0, 909)
	led.emission_enabled = true
	led.emission = Color(1.0, 0.08, 0.05)
	led.emission_energy_multiplier = 1.4

	_flight = Node3D.new()
	_flight.name = "Dron"
	add_child(_flight)
	_rotors.clear()

	# Fuselatge allargat (el morro mira cap a −Z, com `look_at`).
	_add_mesh(_flight, MeshFactory.beveled_box(BODY_SIZE, 0.02), Vector3.ZERO, metal)
	_add_mesh(_flight, MeshFactory.beveled_box(Vector3(0.30, 0.10, 0.34), 0.015),
		Vector3(0, 0.12, 0.25), dark)

	# Quatre braços amb rotor, girats 45° respecte dels eixos del cos.
	for i in range(4):
		var blade_yaw := TAU * float(i) / 4.0 + PI * 0.25
		var arm_dir := Vector3(cos(blade_yaw), 0.0, sin(blade_yaw))
		var arm_pos := arm_dir * (ARM_LENGTH * 0.5)
		var arm := _add_mesh(_flight, MeshFactory.box(Vector3(0.07, 0.05, ARM_LENGTH)),
			arm_pos + Vector3(0, 0.02, 0), metal)
		arm.rotation.y = -blade_yaw + PI * 0.5
		var hub := arm_dir * ARM_LENGTH
		_add_mesh(_flight, MeshFactory.cylinder(0.05, 0.07, 12),
			hub + Vector3(0, 0.05, 0), dark)
		var rotor := Node3D.new()
		rotor.position = hub + Vector3(0, 0.1, 0)
		_flight.add_child(rotor)
		_add_mesh(rotor, MeshFactory.box(Vector3(ROTOR_RADIUS * 2.0, 0.012, 0.035)),
			Vector3.ZERO, dark)
		_add_mesh(rotor, MeshFactory.box(Vector3(0.035, 0.012, ROTOR_RADIUS * 2.0)),
			Vector3.ZERO, dark)
		_rotors.append(rotor)

	# Llum de navegació mínima: un punt vermell, sense OmniLight.
	_add_mesh(_flight, MeshFactory.sphere(0.035), Vector3(0, 0.1, -0.68), led)

	_flight.global_position = _flight_from
	_build_audio()


func _build_audio() -> void:
	_audio = AudioStreamPlayer3D.new()
	_audio.stream = load(AUDIO_PATH)
	_audio.bus = &"Ambience"
	_audio.volume_db = AUDIO_VOLUME_DB
	_audio.unit_size = AUDIO_UNIT_SIZE
	_audio.max_distance = AUDIO_MAX_DISTANCE
	_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_audio.panning_strength = 1.6
	# El so s'atura amb el joc (menú de pausa), com la resta d'ambient.
	_audio.process_mode = Node.PROCESS_MODE_PAUSABLE
	_flight.add_child(_audio)
	if _audio.stream is AudioStream:
		_audio.play(AUDIO_START)


func _face_along(direction: Vector3) -> void:
	if _flight == null or direction.length_squared() < 0.0001:
		return
	var target := _flight.global_position + direction
	_flight.look_at(target, Vector3.UP)
	# Inclina lleugerament el cos perquè el vol no sembli rígid (després de
	# `look_at`, que reescriu la rotació).
	_flight.rotate_object_local(Vector3.FORWARD, BANK_ANGLE)


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	# Un dron a 50 m no ha de projectar una ombra delatora a terra.
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi
