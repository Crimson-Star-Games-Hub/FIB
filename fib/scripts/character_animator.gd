class_name CharacterAnimator
extends RefCounted
## Capa d'animació procedural per als personatges humans modulars
## (`ModularCharacter`, esquelet `game_engine` de 53 ossos).
##
## Els clips incrustats `Idle`/`Walk` porten la base; aquesta capa hi posa a
## sobre, amb barreja suau, tot el que els clips no tenen. Té dues parts:
##   - **poses**, amb girs globals (espai de l'esquelet, mirant cap a +Z)
##     respecte de la pose `Idle`, que es passen a locals en ordre jeràrquic:
##     `character_body_poses.gd` (apuntar, guàrdia, vida quotidiana, cops, mort),
##     `character_attack_poses.gd` (atacs) i `character_action_poses.gd`
##     (postures de por, gestos i conversa);
##   - **moviment**: `character_motion.gd` (peus, maluc, mirada, equilibri) i
##     `character_grip.gd` (mans a l'arma), que hi van després.
## Tot surt de la pose del clip a cada fotograma: no acumula deriva, i la roba
## modular ho copia perquè comparteix l'esquelet.

const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")
const BodyPoses := preload("res://scripts/character_body_poses.gd")
const AttackPoses := preload("res://scripts/character_attack_poses.gd")
const ActionPoses := preload("res://scripts/character_action_poses.gd")
const MotionScript := preload("res://scripts/character_motion.gd")
const Grip := preload("res://scripts/character_grip.gd")

const X_AXIS := Vector3.RIGHT

const TALK_BLEND_SPEED := 4.0
const AIM_BLEND_SPEED := 6.0
const COMBAT_BLEND_SPEED := 6.0
const SHOOT_DURATION := 0.34
const HIT_DURATION := 0.42
const HIT_VOLTAGE_DURATION := 0.52
const DEATH_DURATION := 0.95
const CONVULSE_DURATION := 2.6
const DAILY_BLEND_SPEED := 4.0
const GESTURE_DURATION := 1.1
## Empenta que rep el cos amb un cop de força 1 (m/s).
const HIT_PUSH := 1.7
## Part de la guàrdia que es perd corrent: els braços han de bracejar.
const RUN_GUARD_LOSS := 0.8

# --- Postures de vida quotidiana ---------------------------------------------
## Postures estàtiques de la capa procedural per a la vida diària del poble.
## Es barregen amb el clip Idle i cedeixen davant del combat, apuntar o rebre mal.
const POSE_NONE := &""
const POSE_WORK := &"work"
const POSE_SIT := &"sit"
const POSE_LEAN := &"lean"
const DAILY_POSES: Array[StringName] = [POSE_WORK, POSE_SIT, POSE_LEAN]
## Desplaçament vertical del model quan seu (el personatge baixa del maluc
## a l'alçada del seient d'un banc o un banc de l'església).
const SIT_MODEL_DROP := 0.42

## Cert si, assegut, ha de recollir les cames per no topar amb res al davant.
var tuck_legs := false
## Peus, maluc, mirada i equilibri (vegeu `character_motion.gd`).
var motion := MotionScript.new()

var _skeleton: Skeleton3D
var _bone_idx: Dictionary = {}
var _ref_rot: Dictionary = {}
var _time := 0.0

# --- Estats d'animació --------------------------------------------------------
var _talking := false
var _talk_timer := -1.0
var _talk_blend := 0.0
var _speech := ActionPoses.new()
var _aiming := false
var _aim_blend := 0.0
var _combat_ready := false
var _combat_blend := 0.0
var _grip_blend := 0.0
var _daily_pose: StringName = &""
var _daily_blend := 0.0
var _work_curl_blend := 0.0
# Pose local original i aplicada dels ossos que toca la capa: permet
# restaurar-la si `apply_to` es crida dues vegades el mateix fotograma o quan
# s'acaba una acció, sense acumular girs.
var _modified_local: Dictionary = {}
var _applied_local: Dictionary = {}
var _modified_position: Dictionary = {}
var _applied_position: Dictionary = {}

## Ossos dels dits (ordre pare→fill) i angle de tancament per fer puny o agafar
## l'arma. El polze gira en un eix local diferent de la resta de dits.
const FINGER_CURL_BONES: Array[String] = [
	"index_01", "index_02", "index_03",
	"middle_01", "middle_02", "middle_03",
	"ring_01", "ring_02", "ring_03",
	"pinky_01", "pinky_02", "pinky_03",
]
const THUMB_CURL_BONES: Array[String] = ["thumb_01", "thumb_02", "thumb_03"]
const FINGER_CURL_AXIS := Vector3(0.0, 0.0, 1.0)
const FINGER_CURL_ANGLE := 1.15
const THUMB_CURL_AXIS := Vector3(1.0, 0.0, 0.0)
const THUMB_CURL_ANGLE := 0.80

var _attack_kind: StringName = &""
var _attack_pose: StringName = &""
var _attack_t := 0.0
var _attack_dur := 0.0
var _next_punch_left := false

var _hit_kind: StringName = &""
var _hit_t := 0.0
var _hit_dur := 0.0
var _hit_dir := Vector3(0.0, 0.0, 1.0)
var _hit_strength := 1.0

var _gesture: StringName = &""
var _gesture_t := 0.0
var _gesture_dur := 0.0
var _reload_t := -1.0
var _reload_dur := 0.0

var _dead := false
## Cert si el cos el porta la física (`human_ragdoll.gd`): aquí no es toca.
var _limp := false
var _death_t := 0.0
var _death_dur := DEATH_DURATION
var _death_variant := 0
var _dead_seated := false
var _convulse_pending := false
var _convulse_left := 0.0

# --- Arma a la mà -------------------------------------------------------------
var _weapon_id: StringName = &""
var _weapon_mode: StringName = NpcWeaponLibraryScript.MODE_FISTS
var _weapon_node: Node3D
## Arma fixa que serveix: on va cada mà i cap on mira, en coordenades del món. Buit: cap.
var _mount := {}


# --- Cicle de vida ------------------------------------------------------------

## Lliga l'animador a un esquelet i captura la pose de referència (Idle a t=0).
func bind(skel: Skeleton3D, ap: AnimationPlayer = null) -> void:
	_skeleton = skel
	_bone_idx.clear()
	_ref_rot.clear()
	_modified_local.clear()
	_applied_local.clear()
	_modified_position.clear()
	_applied_position.clear()
	if skel == null:
		return
	for i in range(skel.get_bone_count()):
		_bone_idx[skel.get_bone_name(i)] = i
	skel.clear_bones_global_pose_override()
	if ap != null and ap.has_animation("Idle"):
		ap.play("Idle")
		ap.seek(0.0, true)
		ap.advance(0.0)
	skel.force_update_all_bone_transforms()
	for i in range(skel.get_bone_count()):
		_ref_rot[i] = skel.get_bone_global_pose(i).basis.get_rotation_quaternion()
	motion.bind(skel)
	if _weapon_id != &"":
		_build_weapon_node()


func skeleton() -> Skeleton3D:
	return _skeleton


func bone_index(bone_name: String) -> int:
	return int(_bone_idx.get(bone_name, -1))


## Gir global d'un os a la pose de repòs.
func reference_rotation(index: int) -> Quaternion:
	return _ref_rot.get(index, Quaternion.IDENTITY)


## Escriu el gir local d'un os recordant el que hi havia, per poder-lo tornar.
func write_rotation(index: int, value: Quaternion) -> void:
	value = value.normalized()
	if not _modified_local.has(index):
		_modified_local[index] = _skeleton.get_bone_pose_rotation(index)
	_applied_local[index] = value
	_skeleton.set_bone_pose_rotation(index, value)


func write_position(index: int, value: Vector3) -> void:
	if not _modified_position.has(index):
		_modified_position[index] = _skeleton.get_bone_pose_position(index)
	_applied_position[index] = value
	_skeleton.set_bone_pose_position(index, value)


## Avança rellotges, barreges i temporitzadors (el crida `ModularCharacter`).
func advance(delta: float) -> void:
	if delta <= 0.0:
		return
	_time += delta
	motion.advance(delta)
	if _skeleton != null and not _dead:
		motion.track(_skeleton, delta)
	_advance_talk(delta)
	_aim_blend = _toward(_aim_blend, _aiming, delta * AIM_BLEND_SPEED)
	_combat_blend = _toward(_combat_blend, _combat_ready, delta * COMBAT_BLEND_SPEED)
	_daily_blend = _toward(_daily_blend, _daily_pose != POSE_NONE, delta * DAILY_BLEND_SPEED)
	_work_curl_blend = _toward(_work_curl_blend, _daily_pose == POSE_WORK,
		delta * DAILY_BLEND_SPEED)
	_grip_blend = _toward(_grip_blend, _combat_ready or _aiming or _attack_kind != &"" or is_mounted(),
		delta * 12.0)
	if _attack_kind != &"":
		_attack_t += delta
		if _attack_t >= _attack_dur:
			cancel_attack()
	if _hit_kind != &"":
		_hit_t += delta
		if _hit_t >= _hit_dur:
			_hit_kind = &""
			_hit_t = 0.0
			_hit_dur = 0.0
	if _gesture != &"":
		_gesture_t += delta
		if _gesture_t >= _gesture_dur:
			_gesture = &""
	if _reload_t >= 0.0:
		_reload_t += delta
		if _reload_t >= _reload_dur:
			_reload_t = -1.0
	if _dead:
		_death_t = minf(_death_t + delta, _death_dur)
		if _convulse_pending and _death_t >= _death_dur:
			_convulse_pending = false
			_convulse_left = CONVULSE_DURATION
		if _convulse_left > 0.0:
			_convulse_left = maxf(0.0, _convulse_left - delta)


func _toward(value: float, on: bool, step: float) -> float:
	return move_toward(value, 1.0 if on and not _dead else 0.0, step)


func _advance_talk(delta: float) -> void:
	_talk_blend = _toward(_talk_blend, _talking, delta * TALK_BLEND_SPEED)
	if _talk_blend > 0.0:
		_speech.advance_talk(delta)
	if _talk_timer > 0.0:
		_talk_timer -= delta
		if _talk_timer <= 0.0:
			_talk_timer = -1.0
			_talking = false


# --- Ordres públiques ---------------------------------------------------------

func set_talking(on: bool) -> void:
	_talking = on and not _dead
	if not on:
		_talk_timer = -1.0


## Parla durant `duration` segons (per a subtítols de proximitat).
func play_talk_burst(duration: float) -> void:
	if _dead:
		return
	_talking = true
	_talk_timer = maxf(0.1, duration)


func is_talking() -> bool:
	return _talking


func set_aiming(on: bool) -> void:
	_aiming = on and not _dead


func is_aiming() -> bool:
	return _aiming


func set_combat_ready(on: bool) -> void:
	_combat_ready = on and not _dead


func is_combat_ready() -> bool:
	return _combat_ready


## Fixa una postura de vida quotidiana: `work` (treballar), `sit` (seure) o
## `lean` (recolzar-se). Buit o `none` torna a la pose Idle.
func set_pose(pose: StringName) -> void:
	if _dead:
		_daily_pose = POSE_NONE
		return
	_daily_pose = pose if DAILY_POSES.has(pose) else POSE_NONE


## Posa la postura de cop, sense transició (qui ja apareix assegut a l'escena).
func snap_pose(pose: StringName) -> void:
	set_pose(pose)
	_daily_blend = 1.0 if _daily_pose != POSE_NONE else 0.0


## Àlies de `set_pose` per als sistemes de rutines diàries.
func set_daily_pose(pose: StringName) -> void:
	set_pose(pose)


func current_pose() -> StringName:
	return _daily_pose


func is_pose_active() -> bool:
	return _daily_pose != POSE_NONE and _daily_blend > 0.01


## Desplaçament vertical que ha d'aplicar el propietari del model perquè la
## postura quedi a l'alçada correcta (seure baixa el cos al seient).
func pose_vertical_offset() -> float:
	if _daily_pose == POSE_SIT:
		return -SIT_MODEL_DROP * _daily_blend
	return 0.0


## Postura de por o de sigil: `crouch`, `cower`, `hands_up` o buit.
func set_stance(stance: StringName) -> void:
	motion.set_stance(&"" if _dead else stance)


func current_stance() -> StringName:
	return motion.stance


## Coixesa i mà al costat: 0 sa, 1 molt ferit.
func set_wounded(amount: float) -> void:
	motion.gait.wounded = clampf(amount, 0.0, 1.0)


## Punt del món que mira (o null per deixar de mirar).
func look_at_point(point: Variant) -> void:
	motion.look_target = point


## Punt del món cap a on apunta l'arma (o null).
func aim_at_point(point: Variant) -> void:
	motion.aim_target = point


## Gest d'una sola vegada: `point`, `startle` o `wave`.
func play_gesture(gesture: StringName, duration: float = GESTURE_DURATION) -> void:
	if _dead or not ActionPoses.GESTURES.has(gesture):
		return
	_gesture = gesture
	_gesture_t = 0.0
	_gesture_dur = maxf(0.2, duration)


## Talla el gest en marxa (qui s'espantava i ara planta cara).
func cancel_gesture() -> void:
	_gesture = &""


func current_gesture() -> StringName:
	return _gesture


## Recarrega l'arma de foc durant `duration` segons.
func play_reload(duration: float) -> void:
	if _dead or _weapon_mode != NpcWeaponLibraryScript.MODE_RANGED:
		return
	_reload_t = 0.0
	_reload_dur = maxf(0.4, duration)


func is_reloading() -> bool:
	return _reload_t >= 0.0


## Inicia una acció d'atac: `punch`, `melee` o `shoot`.
func play_attack(kind: StringName, duration: float = -1.0) -> void:
	if _dead:
		return
	match kind:
		&"punch":
			_next_punch_left = not _next_punch_left
			_attack_pose = AttackPoses.PUNCH_LEFT if _next_punch_left else AttackPoses.PUNCH_RIGHT
			_attack_kind = _attack_pose
		&"melee":
			_attack_pose = AttackPoses.pick_melee(_weapon_id, _attack_pose)
			_attack_kind = &"melee"
		&"shoot":
			_attack_pose = &""
			_attack_kind = &"shoot"
		_:
			return
	_attack_dur = duration
	if duration <= 0.0:
		_attack_dur = SHOOT_DURATION if kind == &"shoot" else AttackPoses.duration_of(_attack_pose)
	_attack_t = 0.0


func current_attack() -> StringName:
	return _attack_kind


## Segons que falten perquè el cop en marxa connecti (0 si ja ha passat).
func time_to_impact() -> float:
	if _attack_kind == &"" or _attack_pose == &"":
		return 0.0
	var scale := _attack_dur / AttackPoses.duration_of(_attack_pose)
	return maxf(0.0, AttackPoses.impact_time(_attack_pose) * scale - _attack_t)


## Talla l'atac (un cop fort el desbarata).
func cancel_attack() -> void:
	_attack_kind = &""
	_attack_t = 0.0
	_attack_dur = 0.0


## Reacció en rebre mal. `from_dir` és la direcció (espai esquelet) des del
## personatge cap a l'atacant; `strength` escala la intensitat (0.5..1.5).
func play_hit(damage_type: StringName, from_dir: Vector3 = Vector3.ZERO,
		strength: float = 1.0) -> void:
	if _dead:
		return
	_hit_dur = HIT_DURATION
	match damage_type:
		Attribute.VOLTAGE:
			_hit_kind = &"voltage"
			_hit_dur = HIT_VOLTAGE_DURATION
		Attribute.PLOM, Attribute.ROVELL:
			_hit_kind = &"gun"
		_:
			_hit_kind = &"blunt"
	_hit_t = 0.0
	_hit_strength = clampf(strength, 0.45, 1.6)
	_hit_dir = from_dir.normalized() if from_dir.length_squared() > 0.0001 \
		else Vector3(0.0, 0.0, 1.0)
	motion.push(-_hit_dir, HIT_PUSH * _hit_strength)


func is_reacting_to_hit() -> bool:
	return _hit_kind != &""


func current_hit() -> StringName:
	return _hit_kind


func play_death(convulse: bool = false, variant: int = 0) -> void:
	if _dead:
		return
	_start_dead(variant)
	_death_t = 0.0
	_death_dur = DEATH_DURATION
	_convulse_pending = convulse


## Fixa directament la pose final de cadàver (per reconstruir cossos persistents).
func set_dead_pose(variant: int = 0, seated := false) -> void:
	_start_dead(variant)
	_dead_seated = seated
	_death_t = _death_dur


func _start_dead(variant: int) -> void:
	_dead = true
	_death_variant = absi(variant) % 2
	_convulse_pending = false
	_convulse_left = 0.0
	_attack_kind = &""
	_hit_kind = &""
	_gesture = &""
	_reload_t = -1.0
	_talking = false
	_aiming = false
	_combat_ready = false


## Deixa l'esquelet en mans de la física, tal com és ara.
func go_limp() -> void:
	_limp = true
	_modified_local.clear()
	_applied_local.clear()
	_modified_position.clear()
	_applied_position.clear()


## Cap on empeny l'últim cop, en espai de l'esquelet, amb la seva força.
func last_push() -> Vector3:
	return -_hit_dir * _hit_strength


func is_dead() -> bool:
	return _dead


func death_progress() -> float:
	if not _dead:
		return 0.0
	return clampf(_death_t / maxf(0.01, _death_dur), 0.0, 1.0)


func is_convulsing() -> bool:
	return _convulse_left > 0.0


# --- Arma ---------------------------------------------------------------------

func equip_weapon(weapon_id: StringName, mode: StringName) -> void:
	_weapon_id = weapon_id
	_weapon_mode = mode if weapon_id != &"" else NpcWeaponLibraryScript.MODE_FISTS
	if _weapon_node != null:
		_weapon_node.queue_free()
		_weapon_node = null
	if _weapon_id != &"" and _skeleton != null:
		_build_weapon_node()


## Agafa les empunyadures d'una arma fixa: `{"_l": lloc, "_r": lloc, "ahead": direcció}`. Amb `null`, la deixa.
func mount(grips: Variant) -> void:
	_mount = grips if grips is Dictionary and not _dead else {}


func is_mounted() -> bool:
	return not _mount.is_empty()


func clear_weapon() -> void:
	equip_weapon(&"", NpcWeaponLibraryScript.MODE_FISTS)


func equipped_weapon_id() -> StringName:
	return _weapon_id


func weapon_mode() -> StringName:
	return _weapon_mode


func weapon_node() -> Node3D:
	return _weapon_node


func _build_weapon_node() -> void:
	if _skeleton == null or _weapon_id == &"":
		return
	var model := NpcWeaponLibraryScript.build_model(_weapon_id)
	if model == null:
		return
	_weapon_node = model
	_skeleton.add_child(_weapon_node)
	_update_weapon_transform()


func _weapon_offset(mode: StringName) -> Transform3D:
	if mode == NpcWeaponLibraryScript.MODE_RANGED:
		# El canó canònic apunta a -Z; la mà apunta cap al seu +Y local.
		return Transform3D(
			Basis(Quaternion(X_AXIS, PI * 0.5)),
			Vector3(0.0, 0.065, 0.015)
		)
	return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.07, 0.0))


func _update_weapon_transform() -> void:
	if _weapon_node == null or _skeleton == null:
		return
	var hand := bone_index("hand_r")
	if hand < 0:
		return
	var hand_pose := _skeleton.get_bone_global_pose(hand)
	_weapon_node.transform = hand_pose * _weapon_offset(_weapon_mode)


## Posició mundial de la boca del canó (o de la punta de l'arma cos a cos).
func muzzle_world_position() -> Vector3:
	if _weapon_node == null or not _weapon_node.is_inside_tree():
		return Vector3.ZERO
	var local := Vector3(0.0, 0.0, -0.40)
	if _weapon_mode != NpcWeaponLibraryScript.MODE_RANGED:
		local = Vector3(0.0, 0.38, 0.0)
	return _weapon_node.global_transform * local


func hand_world_position(right: bool = true) -> Vector3:
	if _skeleton == null or not _skeleton.is_inside_tree():
		return Vector3.ZERO
	var idx := bone_index("hand_r" if right else "hand_l")
	if idx < 0:
		return _skeleton.global_position
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(idx).origin


# --- Aplicació de la pose -----------------------------------------------------

## Aplica les capes actives a l'esquelet.
func apply_to(skel: Skeleton3D) -> void:
	if skel == null:
		return
	if skel != _skeleton or _ref_rot.is_empty():
		bind(skel)
	if _limp:
		return
	_restore_modified_locals(skel)
	var curls: Dictionary = {}
	if _dead:
		var fallen: Dictionary = {}
		if _dead_seated:
			BodyPoses.dead_seated(fallen)
		else:
			BodyPoses.death(fallen, death_progress(), -1.0 if _death_variant == 1 else 1.0,
				_convulse_left, _time)
		_write_pose(skel, fallen, {}, {}, curls)
		_update_weapon_transform()
		return
	var pose: Dictionary = {}
	var weights: Dictionary = {}
	var shove: Dictionary = {}
	motion.lunge = _collect_layers(pose, weights)
	if _hit_kind != &"":
		BodyPoses.hit(shove, _hit_kind, clampf(_hit_t / maxf(0.01, _hit_dur), 0.0, 1.0),
			_hit_strength, clampf(_hit_dir.x, -1.0, 1.0), _time)
	if _grip_blend > 0.001:
		_collect_finger_curls(curls)
	elif _work_curl_blend > 0.001 and _hit_kind == &"":
		_collect_work_finger_curls(curls)
	_write_pose(skel, pose, weights, shove, curls)
	motion.apply(self, _combat_blend, _aim_weight(), _shown_daily())
	if is_mounted():
		Grip.hold_mounted(self, _mount)
	elif _weapon_mode == NpcWeaponLibraryScript.MODE_RANGED and _weapon_node != null:
		_hold_gun()
	if motion.shown_stance() == MotionScript.STANCE_COWER:
		Grip.shield_head(self, smoothstep(0.0, 1.0, motion.stance_blend()))
	_update_weapon_transform()


## Quant apunta: disparar compta com apuntar encara que ningú li ho hagi dit.
func _aim_weight() -> float:
	if _weapon_mode != NpcWeaponLibraryScript.MODE_RANGED:
		return 0.0
	return 1.0 if _attack_kind == &"shoot" else _aim_blend


func _shown_daily() -> float:
	if _aiming or _combat_ready or _attack_kind != &"" or _hit_kind != &"":
		return 0.0
	# Qui treballa deixa la feina i aixeca el cap per parlar.
	return _daily_blend * (1.0 - _talk_blend * _work_curl_blend)


## Omple `pose` amb el gir de cada os i `weights` amb quant tapa el clip. Les
## capes van de menys a més importants. Retorna l'avanç del cos (metres).
func _collect_layers(pose: Dictionary, weights: Dictionary) -> float:
	var ranged := _weapon_mode == NpcWeaponLibraryScript.MODE_RANGED
	var armed := _weapon_mode == NpcWeaponLibraryScript.MODE_MELEE
	var gait = motion.gait
	var daily := _shown_daily()
	if daily > 0.001:
		_layer(pose, weights, _daily_layer(), daily)
	if gait.wounded > 0.01 and daily < 0.5:
		var limp: Dictionary = {}
		ActionPoses.fill(limp, ActionPoses.WOUNDED)
		_layer(pose, weights, limp, gait.wounded)
	if gait.run > 0.001:
		var arms: Dictionary = {}
		gait.add_run_arms(arms)
		_layer(pose, weights, arms, gait.run)
	if motion.stance_blend() > 0.001:
		var stance: Dictionary = {}
		ActionPoses.stance(stance, motion.shown_stance(), _time)
		_layer(pose, weights, stance, smoothstep(0.0, 1.0, motion.stance_blend()))
	if _talk_blend > 0.001:
		var talk: Dictionary = {}
		var hands_free := _daily_pose != POSE_WORK and not _combat_ready and not _aiming \
			and motion.stance == &""
		_speech.talk(talk, _time, hands_free)
		_layer(pose, weights, talk, smoothstep(0.0, 1.0, _talk_blend))
	if is_mounted():
		var lean: Dictionary = {}
		BodyPoses.gunner(lean)
		_layer(pose, weights, lean, 1.0)
	if ranged and maxf(_combat_blend, _aim_weight()) > 0.001:
		var gun: Dictionary = {}
		BodyPoses.aim(gun)
		_layer(pose, weights, gun, maxf(_combat_blend, _aim_weight()))
	elif _combat_blend > 0.001:
		var ready: Dictionary = {}
		BodyPoses.guard(ready, armed)
		_layer(pose, weights, ready, _combat_blend * (1.0 - RUN_GUARD_LOSS * gait.run))
	if _gesture != &"":
		var gesture: Dictionary = {}
		var t := clampf(_gesture_t / _gesture_dur, 0.0, 1.0)
		ActionPoses.gesture(gesture, _gesture, t)
		_layer(pose, weights, gesture, ActionPoses.gesture_weight(t))
	if _attack_pose == &"" or _attack_kind == &"":
		return 0.0
	# El cop surt de la guàrdia i hi torna, encara que no hi fos del tot.
	var strike: Dictionary = {}
	BodyPoses.guard(strike, armed)
	var at := clampf(_attack_t / maxf(0.01, _attack_dur), 0.0, 1.0)
	var forward := AttackPoses.apply(strike, _attack_pose, at)
	var shown := smoothstep(0.0, 0.12, at) * (1.0 - smoothstep(0.82, 1.0, at))
	_layer(pose, weights, strike, maxf(shown, _combat_blend * (1.0 - gait.run)))
	return forward


func _daily_layer() -> Dictionary:
	var d: Dictionary = {}
	match _daily_pose:
		POSE_WORK:
			BodyPoses.work(d, _time)
		POSE_SIT:
			BodyPoses.sit(d, _time, tuck_legs)
		POSE_LEAN:
			BodyPoses.lean(d, _time)
	return d


## Posa una capa per sobre de les que ja hi ha, os per os.
static func _layer(pose: Dictionary, weights: Dictionary, layer: Dictionary, weight: float) -> void:
	if weight <= 0.0:
		return
	for bone: String in layer:
		var under: float = weights.get(bone, 0.0)
		var total := weight + under * (1.0 - weight)
		pose[bone] = (pose[bone] as Quaternion).slerp(layer[bone], weight / total) \
			if under > 0.0 else layer[bone]
		weights[bone] = total


## Passa la pose a girs locals en ordre jeràrquic (pare abans que fill). `shove`
## són girs que se sumen al que ja feia cada os. Sense pes a `weights`, 1.
func _write_pose(skel: Skeleton3D, pose: Dictionary, weights: Dictionary, shove: Dictionary,
		curls: Dictionary) -> void:
	if pose.is_empty() and shove.is_empty() and curls.is_empty():
		return
	var goals: Dictionary = {}
	for bone: String in pose:
		goals[bone_index(bone)] = [(pose[bone] as Quaternion).normalized(), weights.get(bone, 1.0)]
	var pushes: Dictionary = {}
	for bone: String in shove:
		pushes[bone_index(bone)] = shove[bone]
	var steady: Array[Quaternion] = []
	var final: Array[Quaternion] = []
	for i in range(skel.get_bone_count()):
		var parent := skel.get_bone_parent(i)
		var steady_parent := steady[parent] if parent >= 0 else Quaternion.IDENTITY
		var final_parent := final[parent] if parent >= 0 else Quaternion.IDENTITY
		var local := skel.get_bone_pose_rotation(i)
		var touched := false
		if goals.has(i):
			var target := (steady_parent.inverse() * (goals[i][0] as Quaternion)
				* reference_rotation(i)).normalized()
			local = target if goals[i][1] >= 0.999 else local.slerp(target, goals[i][1])
			touched = true
		if curls.has(i):
			local = (local * (curls[i] as Quaternion)).normalized()
			touched = true
		var whole := (steady_parent * local).normalized()
		steady.append(whole)
		if pushes.has(i):
			local = (final_parent.inverse() * (pushes[i] as Quaternion) * whole).normalized()
			touched = true
		final.append((final_parent * local).normalized())
		if touched:
			write_rotation(i, local)


## Mans a l'arma de foc: encarada si apunta, avall si només està a punt.
func _hold_gun() -> void:
	var aim := _aim_weight()
	var weight := maxf(aim, _combat_blend)
	if weight <= 0.001:
		return
	var recoil := 0.0
	if _attack_kind == &"shoot":
		recoil = BodyPoses.pulse(clampf(_attack_t / _attack_dur, 0.0, 1.0), -0.05, 0.10, 0.9)
	var reload := _reload_t / _reload_dur if _reload_t >= 0.0 else -1.0
	Grip.apply(self, _weapon_id, _weapon_offset(_weapon_mode), smoothstep(0.0, 1.0, weight),
		smoothstep(0.0, 1.0, aim), motion.aim_pitch(), recoil, reload)


## Torna a la pose del clip els ossos que va modificar l'última aplicació, si
## encara conserven el que hi vam posar (si l'AnimationPlayer ja hi ha escrit la
## pose nova del clip, no cal fer res).
func _restore_modified_locals(skel: Skeleton3D) -> void:
	for idx: int in _modified_local:
		if skel.get_bone_pose_rotation(idx).is_equal_approx(_applied_local[idx]):
			skel.set_bone_pose_rotation(idx, _modified_local[idx])
	for idx: int in _modified_position:
		if skel.get_bone_pose_position(idx).is_equal_approx(_applied_position[idx]):
			skel.set_bone_pose_position(idx, _modified_position[idx])
	_modified_local.clear()
	_applied_local.clear()
	_modified_position.clear()
	_applied_position.clear()


## Tanca els dits en puny o al voltant del mànec de l'arma (rotació local).
func _collect_finger_curls(out: Dictionary) -> void:
	var right_weight := _grip_blend
	var left_weight := _grip_blend
	if _weapon_mode == NpcWeaponLibraryScript.MODE_RANGED:
		# La dreta empunya i l'esquerra abraça el guardamà o la culata.
		left_weight *= 0.62 if Grip.is_long(_weapon_id) else 0.9
	elif _weapon_mode == NpcWeaponLibraryScript.MODE_MELEE:
		left_weight *= 0.85
	_collect_hand_curls(out, "_r", right_weight)
	_collect_hand_curls(out, "_l", left_weight)


## Dits mig plegats perquè les mans de treball no quedin obertes i rígides:
## l'esquerra subjecta una peça i la dreta la manipula.
func _collect_work_finger_curls(out: Dictionary) -> void:
	var w := _work_curl_blend
	var work_r := sin(_time * 2.6)
	_collect_hand_curls(out, "_r", clampf(0.55 + work_r * 0.06, 0.0, 0.9) * w)
	_collect_hand_curls(out, "_l", 0.52 * w)


func _collect_hand_curls(out: Dictionary, side: String, weight: float) -> void:
	if weight <= 0.001:
		return
	# Els ossos de la mà esquerra estan mirallats: el mateix tancament cap al
	# palmell necessita el signe oposat a l'eix local Z.
	var finger_axis := FINGER_CURL_AXIS * (1.0 if side == "_r" else -1.0)
	for base_name in FINGER_CURL_BONES:
		var idx := bone_index(base_name + side)
		if idx >= 0:
			out[idx] = Quaternion(finger_axis, FINGER_CURL_ANGLE * weight)
	for base_name in THUMB_CURL_BONES:
		var idx := bone_index(base_name + side)
		if idx >= 0:
			out[idx] = Quaternion(THUMB_CURL_AXIS, THUMB_CURL_ANGLE * weight)
