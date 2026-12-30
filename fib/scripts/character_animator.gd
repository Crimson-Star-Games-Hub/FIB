class_name CharacterAnimator
extends RefCounted
## Capa d'animació procedural per als personatges humans modulars
## (`ModularCharacter`, esquelet `game_engine` de 53 ossos).
##
## Els clips incrustats `Idle`/`Walk` continuen portant cames i respiració;
## aquesta capa hi afegeix, per sobre i amb barreja suau, les accions que els
## clips no tenen: parlar, apuntar amb armes, guarda de combat, cops de puny,
## cops amb arma cos a cos, retrocés de tret, rebre mal i caure mort.
##
## Les poses es calculen com a rotacions globals (espai de l'esquelet, amb el
## personatge mirant cap a +Z) relatives a la pose de referència `Idle`, i es
## converteixen a rotacions locals en ordre jeràrquic. Així no acumulen deriva
## entre fotogrames, el skinning amb shape keys del cos les aplica igual que
## els clips i la roba modular les copia amb la resta de la pose local.

const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")

const X_AXIS := Vector3.RIGHT
const Y_AXIS := Vector3.UP
const Z_AXIS := Vector3.BACK

const TALK_BLEND_SPEED := 5.0
const AIM_BLEND_SPEED := 9.0
const COMBAT_BLEND_SPEED := 8.0
const PUNCH_DURATION := 0.42
const MELEE_DURATION := 0.56
const SHOOT_DURATION := 0.34
const HIT_DURATION := 0.38
const HIT_VOLTAGE_DURATION := 0.52
const DEATH_DURATION := 0.95
const CONVULSE_DURATION := 2.6
const DAILY_BLEND_SPEED := 4.0
# Cicle de la postura de treball: cada volta fa una pausa curta per aixecar el
# cap i mirar el client abans de tornar a les mans.
const WORK_CYCLE := 7.5
const WORK_PAUSE_START := 4.8
const WORK_PAUSE_FULL := 5.3
const WORK_PAUSE_END := 6.3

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
## Inclinació de les cames assegut, amb els peus una mica endavant (radians).
const SIT_CALF_ANGLE := -0.06
## Cames recollides enrere amb els talons aixecats (bancs amb reclinatori).
const TUCKED_CALF_ANGLE := 0.44
const TUCKED_FOOT_ANGLE := 0.40

## Cert si, assegut, ha de recollir les cames per no topar amb res al davant.
var tuck_legs := false

var _skeleton: Skeleton3D
var _bone_idx: Dictionary = {}
var _ref_rot: Dictionary = {}
var _time := 0.0

# --- Estats d'animació --------------------------------------------------------
var _talking := false
var _talk_timer := -1.0
var _talk_blend := 0.0
var _aiming := false
var _aim_blend := 0.0
var _combat_ready := false
var _combat_blend := 0.0
var _grip_blend := 0.0
var _daily_pose: StringName = &""
var _daily_blend := 0.0
var _work_curl_blend := 0.0
# Pose local original i aplicada dels ossos modificats per la capa procedural:
# permet restaurar-la si `apply_to` es crida dues vegades el mateix fotograma
# o quan s'acaba una acció, sense acumular rotacions.
var _modified_local: Dictionary = {}
var _applied_local: Dictionary = {}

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
var _attack_t := 0.0
var _attack_dur := 0.0
var _next_punch_left := false

var _hit_kind: StringName = &""
var _hit_t := 0.0
var _hit_dur := 0.0
var _hit_dir := Vector3(0.0, 0.0, 1.0)
var _hit_strength := 1.0

var _dead := false
var _death_t := 0.0
var _death_dur := DEATH_DURATION
var _death_variant := 0
var _convulse_pending := false
var _convulse_left := 0.0

# --- Arma a la mà -------------------------------------------------------------
var _weapon_id: StringName = &""
var _weapon_mode: StringName = NpcWeaponLibraryScript.MODE_FISTS
var _weapon_node: Node3D


# --- Cicle de vida ------------------------------------------------------------

## Lliga l'animador a un esquelet i captura la pose de referència (Idle a t=0).
func bind(skel: Skeleton3D, ap: AnimationPlayer = null) -> void:
	_skeleton = skel
	_bone_idx.clear()
	_ref_rot.clear()
	_modified_local.clear()
	_applied_local.clear()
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
	if _weapon_id != &"":
		_build_weapon_node()


func skeleton() -> Skeleton3D:
	return _skeleton


## Avança rellotges, barreges i temporitzadors (el crida `ModularCharacter`).
func advance(delta: float) -> void:
	if delta <= 0.0:
		return
	_time += delta
	_talk_blend = move_toward(_talk_blend, 1.0 if _talking else 0.0,
		delta * TALK_BLEND_SPEED)
	if _talk_timer > 0.0:
		_talk_timer -= delta
		if _talk_timer <= 0.0:
			_talk_timer = -1.0
			_talking = false
	_aim_blend = move_toward(_aim_blend, 1.0 if _aiming and not _dead else 0.0,
		delta * AIM_BLEND_SPEED)
	_combat_blend = move_toward(_combat_blend, 1.0 if _combat_ready and not _dead else 0.0,
		delta * COMBAT_BLEND_SPEED)
	_daily_blend = move_toward(_daily_blend, 1.0 if _daily_pose != POSE_NONE and not _dead else 0.0,
		delta * DAILY_BLEND_SPEED)
	_work_curl_blend = move_toward(_work_curl_blend,
		1.0 if _daily_pose == POSE_WORK and not _dead else 0.0, delta * DAILY_BLEND_SPEED)
	var grip_on := not _dead and (_combat_ready or _aiming or _attack_kind != &"")
	_grip_blend = move_toward(_grip_blend, 1.0 if grip_on else 0.0, delta * 12.0)
	if _attack_kind != &"":
		_attack_t += delta
		if _attack_t >= _attack_dur:
			_attack_kind = &""
			_attack_t = 0.0
			_attack_dur = 0.0
	if _hit_kind != &"":
		_hit_t += delta
		if _hit_t >= _hit_dur:
			_hit_kind = &""
			_hit_t = 0.0
			_hit_dur = 0.0
	if _dead:
		_death_t = minf(_death_t + delta, _death_dur)
		if _convulse_pending and _death_t >= _death_dur:
			_convulse_pending = false
			_convulse_left = CONVULSE_DURATION
		if _convulse_left > 0.0:
			_convulse_left = maxf(0.0, _convulse_left - delta)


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


## Inicia una acció d'atac: `punch`, `melee` o `shoot`.
func play_attack(kind: StringName, duration: float = -1.0) -> void:
	if _dead:
		return
	match kind:
		&"punch":
			_next_punch_left = not _next_punch_left
			_attack_kind = &"punch_left" if _next_punch_left else &"punch_right"
			_attack_dur = PUNCH_DURATION if duration <= 0.0 else duration
		&"melee":
			_attack_kind = &"melee"
			_attack_dur = MELEE_DURATION if duration <= 0.0 else duration
		&"shoot":
			_attack_kind = &"shoot"
			_attack_dur = SHOOT_DURATION if duration <= 0.0 else duration
		_:
			return
	_attack_t = 0.0


func current_attack() -> StringName:
	return _attack_kind


## Reacció en rebre mal. `from_dir` és la direcció (espai esquelet) des del
## personatge cap a l'atacant; `strength` escala la intensitat (0.5..1.5).
func play_hit(damage_type: StringName, from_dir: Vector3 = Vector3.ZERO,
		strength: float = 1.0) -> void:
	if _dead:
		return
	match damage_type:
		Attribute.VOLTAGE:
			_hit_kind = &"voltage"
			_hit_dur = HIT_VOLTAGE_DURATION
		Attribute.PLOM, Attribute.ROVELL:
			_hit_kind = &"gun"
			_hit_dur = HIT_DURATION
		_:
			_hit_kind = &"blunt"
			_hit_dur = HIT_DURATION
	_hit_t = 0.0
	_hit_strength = clampf(strength, 0.45, 1.6)
	if from_dir.length_squared() > 0.0001:
		_hit_dir = from_dir.normalized()
	else:
		_hit_dir = Vector3(0.0, 0.0, 1.0)


func is_reacting_to_hit() -> bool:
	return _hit_kind != &""


func current_hit() -> StringName:
	return _hit_kind


func play_death(convulse: bool = false, variant: int = 0) -> void:
	if _dead:
		return
	_dead = true
	_death_t = 0.0
	_death_dur = DEATH_DURATION
	_death_variant = absi(variant) % 2
	_convulse_pending = convulse
	_convulse_left = 0.0
	_attack_kind = &""
	_hit_kind = &""
	_talking = false
	_aiming = false
	_combat_ready = false


## Fixa directament la pose final de cadàver (per reconstruir cossos persistents).
func set_dead_pose(variant: int = 0) -> void:
	_dead = true
	_death_t = _death_dur
	_death_variant = absi(variant) % 2
	_convulse_pending = false
	_convulse_left = 0.0
	_attack_kind = &""
	_hit_kind = &""
	_talking = false
	_aiming = false
	_combat_ready = false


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


## Torna a posar l'arma a la mà quan una altra capa ha mogut el cos.
func refresh_weapon() -> void:
	_update_weapon_transform()


func _update_weapon_transform() -> void:
	if _weapon_node == null or _skeleton == null:
		return
	var hand := _bone_index("hand_r")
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
	var idx := _bone_index("hand_r" if right else "hand_l")
	if idx < 0:
		return _skeleton.global_position
	return _skeleton.global_transform * _skeleton.get_bone_global_pose(idx).origin


# --- Aplicació de la pose -----------------------------------------------------

## Aplica les capes actives a l'esquelet com a rotacions locals.
func apply_to(skel: Skeleton3D) -> void:
	if skel == null:
		return
	if skel != _skeleton or _ref_rot.is_empty():
		bind(skel)
	_restore_modified_locals(skel)

	var deltas: Dictionary = {}
	var offsets: Dictionary = {}
	var weight := 0.0

	if _dead:
		_build_death_pose(deltas, offsets)
		weight = 1.0
	else:
		var pose_d: Dictionary = {}
		var pose_o: Dictionary = {}
		if _aim_blend > 0.001 and _weapon_mode == NpcWeaponLibraryScript.MODE_RANGED:
			_build_aim_pose(pose_d, pose_o)
			_merge_pose(deltas, offsets, pose_d, pose_o, _aim_blend)
			weight = maxf(weight, _aim_blend)
		elif _combat_blend > 0.001:
			_build_combat_ready_pose(pose_d, pose_o, _weapon_mode)
			_merge_pose(deltas, offsets, pose_d, pose_o, _combat_blend)
			weight = maxf(weight, _combat_blend)
		if _attack_kind != &"":
			# Durant un atac, la base de combat ha de ser completa perquè el
			# cop surti de la guarda (encara que l'NPC acabés de tornar-se hostil).
			if _combat_blend < 0.999:
				var base_d: Dictionary = {}
				var base_o: Dictionary = {}
				if _weapon_mode == NpcWeaponLibraryScript.MODE_RANGED:
					_build_aim_pose(base_d, base_o)
				else:
					_build_combat_ready_pose(base_d, base_o, _weapon_mode)
				_merge_pose(deltas, offsets, base_d, base_o, 1.0)
			var atk_d: Dictionary = {}
			var atk_o: Dictionary = {}
			_build_attack_pose(atk_d, atk_o)
			_merge_pose(deltas, offsets, atk_d, atk_o, 1.0)
			weight = 1.0
		if _daily_blend > 0.001 and not _aiming and not _combat_ready \
				and _attack_kind == &"" and _hit_kind == &"":
			var daily_d: Dictionary = {}
			var daily_o: Dictionary = {}
			_build_daily_pose(daily_d, daily_o)
			# Qui treballa deixa la feina i aixeca el cap per parlar.
			var daily := _daily_blend * (1.0 - _talk_blend * _work_curl_blend)
			_merge_pose(deltas, offsets, daily_d, daily_o, daily)
			weight = maxf(weight, daily)
		if _talk_blend > 0.001:
			var talk_d: Dictionary = {}
			var talk_o: Dictionary = {}
			_build_talk_pose(talk_d, talk_o)
			_merge_pose(deltas, offsets, talk_d, talk_o, _talk_blend)
			weight = maxf(weight, _talk_blend)
		if _hit_kind != &"":
			var hit_d: Dictionary = {}
			var hit_o: Dictionary = {}
			_build_hit_pose(hit_d, hit_o)
			_merge_pose(deltas, offsets, hit_d, hit_o, 1.0)
			weight = 1.0

	var curl_by_idx: Dictionary = {}
	if _grip_blend > 0.001 and not _dead:
		_collect_finger_curls(curl_by_idx)
	elif _work_curl_blend > 0.001 and not _dead \
			and _attack_kind == &"" and _hit_kind == &"":
		_collect_work_finger_curls(curl_by_idx)
	if (deltas.is_empty() or weight <= 0.001) and curl_by_idx.is_empty():
		_update_weapon_transform()
		return

	var delta_by_idx: Dictionary = {}
	if weight > 0.001:
		for bone_name in deltas:
			var idx := _bone_index(bone_name)
			if idx >= 0:
				delta_by_idx[idx] = (deltas[bone_name] as Quaternion).normalized()

	# S'apliquen rotacions locals en ordre jeràrquic (pare abans que fill): així
	# el skinning amb shape keys del cos (`Hide_*`) deforma també els dits i la
	# roba modular ho copia amb la resta de la pose local, sense overrides
	# globals que puguin desincronitzar el fill d'una mà overridada.
	var global_q: Dictionary = {}
	for i in range(skel.get_bone_count()):
		var parent_idx := skel.get_bone_parent(i)
		var parent_q: Quaternion = global_q[parent_idx] if parent_idx >= 0 else Quaternion.IDENTITY
		var base_local := skel.get_bone_pose_rotation(i)
		var final_local := base_local
		var modified := false
		if delta_by_idx.has(i):
			var delta: Quaternion = delta_by_idx[i]
			var ref_q: Quaternion = _ref_rot.get(i, base_local)
			var target_global := (delta * ref_q).normalized()
			var target_local := (parent_q.inverse() * target_global).normalized()
			final_local = target_local if weight >= 0.999 else base_local.slerp(target_local, weight)
			modified = true
		if curl_by_idx.has(i):
			final_local = (final_local * (curl_by_idx[i] as Quaternion)).normalized()
			modified = true
		if modified:
			_modified_local[i] = base_local
			_applied_local[i] = final_local
			skel.set_bone_pose_rotation(i, final_local)
		global_q[i] = (parent_q * final_local).normalized()
	_update_weapon_transform()


func _bone_index(bone_name: String) -> int:
	return int(_bone_idx.get(bone_name, -1))


## Torna a la pose del clip els ossos que va modificar l'última aplicació, si
## encara conserven la rotació que hi vam posar (si l'AnimationPlayer ja ha
## escrit la pose nova del clip, no cal fer res).
func _restore_modified_locals(skel: Skeleton3D) -> void:
	if _modified_local.is_empty():
		return
	for idx in _modified_local.keys():
		var base_q: Quaternion = _modified_local[idx]
		var applied_q: Quaternion = _applied_local.get(idx, base_q)
		var cur_q := skel.get_bone_pose_rotation(idx)
		if cur_q.is_equal_approx(applied_q):
			skel.set_bone_pose_rotation(idx, base_q)
	_modified_local.clear()
	_applied_local.clear()


## Tanca els dits en puny o al voltant del mànec de l'arma (rotació local).
func _collect_finger_curls(out: Dictionary) -> void:
	var right_weight := _grip_blend
	var left_weight := _grip_blend
	if _weapon_mode == NpcWeaponLibraryScript.MODE_RANGED:
		# La mà dreta subjecta la pistola; l'esquerra queda relaxada.
		left_weight *= 0.18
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
		var idx := _bone_index(base_name + side)
		if idx >= 0:
			out[idx] = Quaternion(finger_axis, FINGER_CURL_ANGLE * weight)
	for base_name in THUMB_CURL_BONES:
		var idx := _bone_index(base_name + side)
		if idx >= 0:
			out[idx] = Quaternion(THUMB_CURL_AXIS, THUMB_CURL_ANGLE * weight)


# --- Construcció de poses -----------------------------------------------------

func _add_rot(deltas: Dictionary, bone: String, axis: Vector3, angle: float) -> void:
	if absf(angle) < 0.0001:
		return
	var q := Quaternion(axis, angle)
	var prev: Quaternion = deltas.get(bone, Quaternion.IDENTITY)
	deltas[bone] = q * prev


func _merge_pose(deltas: Dictionary, offsets: Dictionary, src_d: Dictionary,
		src_o: Dictionary, weight: float) -> void:
	if weight <= 0.0:
		return
	for bone in src_d:
		var q: Quaternion = src_d[bone]
		if weight < 0.999:
			q = Quaternion.IDENTITY.slerp(q, weight)
		var prev: Quaternion = deltas.get(bone, Quaternion.IDENTITY)
		deltas[bone] = q * prev
	for bone in src_o:
		var off: Vector3 = src_o[bone]
		offsets[bone] = (offsets.get(bone, Vector3.ZERO) as Vector3) + off * weight


func _pulse(t: float, start: float, peak: float, end: float) -> float:
	if t <= start or t >= end:
		return 0.0
	if t < peak:
		return smoothstep(start, peak, t)
	return 1.0 - smoothstep(peak, end, t)


## Pose d'apuntar amb arma a distància (pistola, escopeta o arc).
func _build_aim_pose(d: Dictionary, _o: Dictionary) -> void:
	# Tronc lleugerament girat perquè l'espatlla dreta quedi endavant.
	_add_rot(d, "spine_01", X_AXIS, 0.04)
	_add_rot(d, "spine_02", X_AXIS, 0.04)
	_add_rot(d, "spine_02", Y_AXIS, -0.12)
	_add_rot(d, "spine_03", X_AXIS, 0.02)
	_add_rot(d, "neck_01", Y_AXIS, 0.06)
	_add_rot(d, "head", X_AXIS, 0.03)
	_add_rot(d, "head", Y_AXIS, 0.10)
	# Braç dret estès cap endavant (el canó segueix el +Y local de la mà).
	_add_rot(d, "upperarm_r", Z_AXIS, 0.45)
	_add_rot(d, "upperarm_r", X_AXIS, -1.48)
	_add_rot(d, "lowerarm_r", X_AXIS, -0.95)
	_add_rot(d, "hand_r", X_AXIS, -0.85)
	# Braç esquerre relaxat i una mica plegat a la cintura, sense creuar-se
	# davant del pit ni tapar la línia de tir.
	_add_rot(d, "upperarm_l", X_AXIS, -0.20)
	_add_rot(d, "upperarm_l", Z_AXIS, -0.10)
	_add_rot(d, "lowerarm_l", X_AXIS, -0.55)
	_add_rot(d, "hand_l", X_AXIS, -0.20)


## Pose de guàrdia de combat (punys alçats o arma a punt).
func _build_combat_ready_pose(d: Dictionary, _o: Dictionary, mode: StringName) -> void:
	_add_rot(d, "spine_01", X_AXIS, 0.07)
	_add_rot(d, "spine_02", X_AXIS, 0.04)
	_add_rot(d, "head", X_AXIS, 0.03)
	if mode == NpcWeaponLibraryScript.MODE_MELEE:
		# Arma a la mà dreta, a punt per brandar; esquerra de guarda.
		_add_rot(d, "spine_02", Y_AXIS, -0.10)
		_add_rot(d, "upperarm_r", Z_AXIS, 0.30)
		_add_rot(d, "upperarm_r", X_AXIS, -0.30)
		_add_rot(d, "lowerarm_r", X_AXIS, -2.00)
		_add_rot(d, "hand_r", X_AXIS, -2.00)
		_add_rot(d, "upperarm_l", Z_AXIS, -0.40)
		_add_rot(d, "upperarm_l", X_AXIS, -0.35)
		_add_rot(d, "lowerarm_l", X_AXIS, -1.95)
		_add_rot(d, "hand_l", X_AXIS, -1.95)
	else:
		# Punys: guarda de boxa amb els colzes avall i els punys a l'alçada
		# de la cara. El canell acompanya el colze perquè el puny quedi recte.
		_add_rot(d, "upperarm_r", Z_AXIS, 0.40)
		_add_rot(d, "upperarm_r", X_AXIS, -0.30)
		_add_rot(d, "lowerarm_r", X_AXIS, -2.15)
		_add_rot(d, "hand_r", X_AXIS, -2.15)
		_add_rot(d, "upperarm_l", Z_AXIS, -0.40)
		_add_rot(d, "upperarm_l", X_AXIS, -0.30)
		_add_rot(d, "lowerarm_l", X_AXIS, -2.15)
		_add_rot(d, "hand_l", X_AXIS, -2.15)


func _build_attack_pose(d: Dictionary, _o: Dictionary) -> void:
	if _attack_kind == &"":
		return
	var t := clampf(_attack_t / maxf(0.01, _attack_dur), 0.0, 1.0)
	match _attack_kind:
		&"punch_left", &"punch_right":
			_build_punch_pose(d, t, _attack_kind == &"punch_left")
		&"melee":
			_build_melee_pose(d, t)
		&"shoot":
			_build_shoot_pose(d, t)


func _build_punch_pose(d: Dictionary, t: float, left: bool) -> void:
	var windup := _pulse(t, 0.0, 0.16, 0.34)
	var strike := _pulse(t, 0.18, 0.36, 1.0)
	var arm := "upperarm_l" if left else "upperarm_r"
	var elbow := "lowerarm_l" if left else "lowerarm_r"
	var hand := "hand_l" if left else "hand_r"
	var other_arm := "upperarm_r" if left else "upperarm_l"
	var other_elbow := "lowerarm_r" if left else "lowerarm_l"
	# Endarrere breu i extensió ràpida cap endavant.
	_add_rot(d, arm, X_AXIS, 0.18 * windup - 1.18 * strike)
	_add_rot(d, arm, Z_AXIS, (0.10 if left else -0.10) * strike)
	_add_rot(d, elbow, X_AXIS, -0.15 * windup + 0.72 * strike)
	_add_rot(d, hand, X_AXIS, -0.15 * windup + 0.68 * strike)
	# L'altre braç recula una mica per donar contrapès.
	_add_rot(d, other_arm, X_AXIS, 0.12 * strike)
	_add_rot(d, other_elbow, X_AXIS, 0.10 * strike)
	# Maluc i espatlles acompanyen el cop.
	var twist := (0.26 if left else -0.26) * strike
	_add_rot(d, "spine_01", Y_AXIS, twist * 0.5)
	_add_rot(d, "spine_02", Y_AXIS, twist)
	_add_rot(d, "spine_01", X_AXIS, 0.08 * strike)
	_add_rot(d, "head", Y_AXIS, -twist * 0.6)


func _build_melee_pose(d: Dictionary, t: float) -> void:
	var windup := _pulse(t, 0.0, 0.26, 0.44)
	var strike := _pulse(t, 0.28, 0.48, 1.0)
	# Aixeca l'arma enrere i la deixa caure endavant amb el tors.
	_add_rot(d, "upperarm_r", X_AXIS, 0.35 * windup - 1.15 * strike)
	_add_rot(d, "upperarm_r", Z_AXIS, -0.15 * windup + 0.35 * strike)
	_add_rot(d, "lowerarm_r", X_AXIS, -0.15 * windup + 0.72 * strike)
	_add_rot(d, "hand_r", X_AXIS, -0.15 * windup + 0.68 * strike)
	_add_rot(d, "upperarm_l", X_AXIS, 0.10 * windup + 0.22 * strike)
	_add_rot(d, "lowerarm_l", X_AXIS, 0.12 * strike)
	_add_rot(d, "hand_l", X_AXIS, 0.12 * strike)
	var twist := -0.28 * windup + 0.38 * strike
	_add_rot(d, "spine_01", Y_AXIS, twist * 0.6)
	_add_rot(d, "spine_02", Y_AXIS, twist)
	_add_rot(d, "spine_01", X_AXIS, -0.06 * windup + 0.16 * strike)
	_add_rot(d, "head", Y_AXIS, -twist * 0.5)


func _build_shoot_pose(d: Dictionary, t: float) -> void:
	var recoil := _pulse(t, -0.05, 0.08, 0.85)
	# Retrocedir l'arma i el tors per l'impuls del tret (el canó puja una mica).
	_add_rot(d, "upperarm_r", X_AXIS, 0.10 * recoil)
	_add_rot(d, "lowerarm_r", X_AXIS, -0.18 * recoil)
	_add_rot(d, "hand_r", X_AXIS, -0.30 * recoil)
	_add_rot(d, "spine_02", X_AXIS, -0.08 * recoil)
	_add_rot(d, "head", X_AXIS, -0.05 * recoil)


## Postures de vida quotidiana (treballar, seure i recolzar-se). Els ossos
## segueixen la convenció de la resta de poses: personatge mirant cap a +Z,
## X cap a la seva dreta i Y amunt.
func _build_daily_pose(d: Dictionary, _o: Dictionary) -> void:
	match _daily_pose:
		POSE_WORK:
			_build_work_pose(d)
		POSE_SIT:
			_build_sit_pose(d)
		POSE_LEAN:
			_build_lean_pose(d)


func _build_work_pose(d: Dictionary) -> void:
	var tm := _time
	# Cicle de feina amb una pausa breu per aixecar el cap i mirar el client.
	# Les mans treballen a l'alçada de la cintura, prop del cos, amb els colzes
	# plegats i tancats; la dreta fa el gest principal i l'esquerra subjecta.
	var cycle := fposmod(tm, WORK_CYCLE)
	var pause := smoothstep(WORK_PAUSE_START, WORK_PAUSE_FULL, cycle) \
		* (1.0 - smoothstep(WORK_PAUSE_END, WORK_CYCLE - 0.2, cycle))
	var busy := 1.0 - pause
	var breath := sin(tm * 1.4)
	# Cames obertes i genolls una mica flexionats per acompanyar el tors.
	_add_rot(d, "thigh_l", X_AXIS, -0.12)
	_add_rot(d, "thigh_r", X_AXIS, -0.10)
	_add_rot(d, "thigh_l", Z_AXIS, 0.07)
	_add_rot(d, "thigh_r", Z_AXIS, -0.07)
	_add_rot(d, "calf_l", X_AXIS, 0.18)
	_add_rot(d, "calf_r", X_AXIS, 0.16)
	# Tors inclinat sobre la feina, amb respiració i un balanceig molt suau.
	_add_rot(d, "spine_01", X_AXIS, 0.14 + breath * 0.02 - pause * 0.06)
	_add_rot(d, "spine_01", Z_AXIS, sin(tm * 0.8) * 0.015)
	_add_rot(d, "spine_02", X_AXIS, 0.12 + breath * 0.015 - pause * 0.07)
	_add_rot(d, "spine_02", Y_AXIS, sin(tm * 1.2) * 0.04 * busy)
	# El cap mira avall cap a les mans; a la pausa s'aixeca i mira endavant.
	_add_rot(d, "neck_01", X_AXIS, lerpf(0.20, -0.02, pause))
	_add_rot(d, "head", X_AXIS, lerpf(0.40 + sin(tm * 1.3) * 0.04, -0.06, pause))
	_add_rot(d, "head", Y_AXIS, lerpf(sin(tm * 0.7) * 0.06, sin(tm * 0.9) * 0.20, pause))
	var work_r := sin(tm * 2.6) * busy
	var work_l := sin(tm * 2.6 + 1.1) * busy
	var detail := sin(tm * 5.2) * busy
	# Braç dret: el que treballa més, amb el colze una mica obert i l'avantbraç
	# creuat cap al centre perquè les dues mans treballin juntes davant del cos.
	_add_rot(d, "upperarm_r", Z_AXIS, -0.10)
	_add_rot(d, "upperarm_r", X_AXIS, -0.18 + work_r * 0.05 + breath * 0.02)
	_add_rot(d, "lowerarm_r", X_AXIS, -1.12 + work_r * 0.16 + detail * 0.03)
	_add_rot(d, "lowerarm_r", Z_AXIS, 0.15 + work_l * 0.05)
	_add_rot(d, "lowerarm_r", Y_AXIS, 0.66 + work_l * 0.06)
	_add_rot(d, "hand_r", X_AXIS, -1.04 + work_r * 0.14 + detail * 0.06)
	_add_rot(d, "hand_r", Z_AXIS, 0.15 + work_l * 0.05)
	_add_rot(d, "hand_r", Y_AXIS, 0.68 + work_r * 0.05)
	# Braç esquerre: subjecta la peça o el drap amb un moviment més curt.
	_add_rot(d, "upperarm_l", Z_AXIS, 0.12)
	_add_rot(d, "upperarm_l", X_AXIS, -0.16 + work_l * 0.04 + breath * 0.02)
	_add_rot(d, "lowerarm_l", X_AXIS, -1.02 + work_l * 0.08 - detail * 0.02)
	_add_rot(d, "lowerarm_l", Z_AXIS, -0.15 + work_r * 0.04)
	_add_rot(d, "lowerarm_l", Y_AXIS, -0.56 + work_r * 0.04)
	_add_rot(d, "hand_l", X_AXIS, -0.94 + work_l * 0.08 - detail * 0.04)
	_add_rot(d, "hand_l", Z_AXIS, -0.15 + work_r * 0.03)
	_add_rot(d, "hand_l", Y_AXIS, -0.58 - work_r * 0.04)


func _build_sit_pose(d: Dictionary) -> void:
	var tm := _time
	# Assegut: cuixes horitzontals endavant, cames caient i tors una mica
	# enrere recolzat al respatller. El propietari baixa el model amb
	# `pose_vertical_offset()` perquè el maluc quedi a l'alçada del seient.
	_add_rot(d, "thigh_l", X_AXIS, -1.42)
	_add_rot(d, "thigh_r", X_AXIS, -1.42)
	_add_rot(d, "thigh_l", Z_AXIS, 0.06)
	_add_rot(d, "thigh_r", Z_AXIS, -0.06)
	# Cada gir és respecte de la postura de repòs, no de l'os pare: per deixar
	# caure les cames verticals n'hi ha prou amb un angle petit.
	var calf := TUCKED_CALF_ANGLE if tuck_legs else SIT_CALF_ANGLE
	var foot := TUCKED_FOOT_ANGLE if tuck_legs else 0.0
	_add_rot(d, "calf_l", X_AXIS, calf)
	_add_rot(d, "calf_r", X_AXIS, calf)
	_add_rot(d, "foot_l", X_AXIS, foot)
	_add_rot(d, "foot_r", X_AXIS, foot)
	_add_rot(d, "spine_01", X_AXIS, -0.08 + sin(tm * 1.2) * 0.015)
	_add_rot(d, "spine_02", X_AXIS, -0.04 + sin(tm * 1.4 + 0.5) * 0.015)
	_add_rot(d, "neck_01", X_AXIS, 0.06)
	_add_rot(d, "head", X_AXIS, 0.04 + sin(tm * 0.8) * 0.03)
	_add_rot(d, "head", Y_AXIS, sin(tm * 0.45) * 0.14)
	_add_rot(d, "upperarm_r", Z_AXIS, -0.05)
	_add_rot(d, "upperarm_r", X_AXIS, -0.36)
	_add_rot(d, "lowerarm_r", X_AXIS, -0.92)
	_add_rot(d, "hand_r", X_AXIS, -0.25)
	_add_rot(d, "upperarm_l", Z_AXIS, 0.05)
	_add_rot(d, "upperarm_l", X_AXIS, -0.36)
	_add_rot(d, "lowerarm_l", X_AXIS, -0.92)
	_add_rot(d, "hand_l", X_AXIS, -0.25)


func _build_lean_pose(d: Dictionary) -> void:
	var tm := _time
	# Recolzat de costat: tors inclinat, una cama creuada per davant, braços
	# plegats i el cap girant a poc a poc per mirar qui passa.
	_add_rot(d, "thigh_l", X_AXIS, -0.08)
	_add_rot(d, "thigh_r", X_AXIS, -0.22)
	_add_rot(d, "thigh_r", Z_AXIS, -0.14)
	_add_rot(d, "calf_r", X_AXIS, 0.42)
	_add_rot(d, "foot_r", X_AXIS, 0.16)
	_add_rot(d, "spine_01", Z_AXIS, -0.08 + sin(tm * 0.7) * 0.015)
	_add_rot(d, "spine_01", X_AXIS, -0.06)
	_add_rot(d, "spine_02", Z_AXIS, -0.07)
	_add_rot(d, "spine_02", X_AXIS, -0.04)
	_add_rot(d, "neck_01", X_AXIS, 0.05)
	_add_rot(d, "head", Y_AXIS, sin(tm * 0.55) * 0.28)
	_add_rot(d, "head", X_AXIS, 0.04 + sin(tm * 0.9 + 0.4) * 0.025)
	_add_rot(d, "upperarm_r", Z_AXIS, 0.34)
	_add_rot(d, "upperarm_r", X_AXIS, -0.48)
	_add_rot(d, "lowerarm_r", X_AXIS, -1.86)
	_add_rot(d, "hand_r", X_AXIS, -1.45)
	_add_rot(d, "upperarm_l", Z_AXIS, -0.34)
	_add_rot(d, "upperarm_l", X_AXIS, -0.48)
	_add_rot(d, "lowerarm_l", X_AXIS, -1.86)
	_add_rot(d, "hand_l", X_AXIS, -1.45)


func _build_talk_pose(d: Dictionary, _o: Dictionary) -> void:
	var tm := _time
	var nod := 0.06 + sin(tm * 6.5) * 0.07 + sin(tm * 3.1 + 0.7) * 0.04
	var turn := sin(tm * 2.2) * 0.12
	var tilt := sin(tm * 1.7 + 0.4) * 0.05
	_add_rot(d, "spine_02", X_AXIS, 0.02 + sin(tm * 2.4) * 0.025)
	_add_rot(d, "spine_02", Z_AXIS, sin(tm * 1.3) * 0.03)
	_add_rot(d, "neck_01", X_AXIS, nod * 0.45)
	_add_rot(d, "neck_01", Y_AXIS, turn * 0.4)
	_add_rot(d, "head", X_AXIS, nod)
	_add_rot(d, "head", Y_AXIS, turn)
	_add_rot(d, "head", Z_AXIS, tilt)
	# Mà dreta que acompanya el discurs amb petits cops de canell.
	_add_rot(d, "upperarm_r", Z_AXIS, 0.42)
	_add_rot(d, "upperarm_r", X_AXIS, -0.42 + sin(tm * 2.6) * 0.07)
	_add_rot(d, "lowerarm_r", X_AXIS, -1.28 + sin(tm * 5.2) * 0.13)
	_add_rot(d, "hand_r", X_AXIS, -1.18 + sin(tm * 5.2) * 0.15)
	_add_rot(d, "hand_r", Z_AXIS, sin(tm * 4.3 + 0.5) * 0.20)
	# Braç esquerre més discret.
	_add_rot(d, "upperarm_l", X_AXIS, -0.30 + sin(tm * 2.1 + 1.0) * 0.05)
	_add_rot(d, "lowerarm_l", X_AXIS, -0.95 + sin(tm * 3.4) * 0.08)
	_add_rot(d, "hand_l", X_AXIS, -0.90 + sin(tm * 3.4) * 0.08)


func _build_hit_pose(d: Dictionary, _o: Dictionary) -> void:
	if _hit_kind == &"":
		return
	var t := clampf(_hit_t / maxf(0.01, _hit_dur), 0.0, 1.0)
	var s := _hit_strength
	var lateral := clampf(_hit_dir.x, -1.0, 1.0)
	if _hit_kind == &"voltage":
		var env := sin(t * PI) * s
		var jitter := sin(_time * 58.0)
		var jitter2 := sin(_time * 47.0 + 1.3)
		_add_rot(d, "spine_01", X_AXIS, -0.12 * env + 0.05 * jitter * env)
		_add_rot(d, "spine_02", Z_AXIS, 0.08 * jitter2 * env)
		_add_rot(d, "head", X_AXIS, -0.20 * env + 0.09 * jitter * env)
		_add_rot(d, "head", Z_AXIS, 0.10 * jitter2 * env)
		_add_rot(d, "upperarm_r", X_AXIS, -0.35 * env + 0.12 * jitter * env)
		_add_rot(d, "upperarm_l", X_AXIS, -0.35 * env - 0.12 * jitter * env)
		_add_rot(d, "lowerarm_r", X_AXIS, -0.45 * env + 0.18 * jitter2 * env)
		_add_rot(d, "lowerarm_l", X_AXIS, -0.45 * env - 0.18 * jitter2 * env)
		_add_rot(d, "hand_r", X_AXIS, -0.45 * env + 0.10 * jitter * env)
		_add_rot(d, "hand_l", X_AXIS, -0.45 * env - 0.10 * jitter2 * env)
		_add_rot(d, "hand_r", Z_AXIS, 0.25 * jitter * env)
		_add_rot(d, "hand_l", Z_AXIS, 0.25 * jitter2 * env)
		return
	var curve := _pulse(t, 0.0, 0.18, 1.0) * s
	if _hit_kind == &"gun":
		_add_rot(d, "spine_01", X_AXIS, -0.24 * curve)
		_add_rot(d, "spine_02", X_AXIS, -0.26 * curve)
		_add_rot(d, "spine_02", Z_AXIS, 0.18 * lateral * curve)
		_add_rot(d, "spine_03", Y_AXIS, -0.18 * lateral * curve)
		_add_rot(d, "head", X_AXIS, -0.34 * curve)
		_add_rot(d, "head", Y_AXIS, 0.16 * lateral * curve)
		_add_rot(d, "upperarm_r", X_AXIS, -0.22 * curve)
		_add_rot(d, "lowerarm_r", X_AXIS, -0.35 * curve)
		_add_rot(d, "hand_r", X_AXIS, -0.35 * curve)
		_add_rot(d, "upperarm_l", X_AXIS, -0.18 * curve)
		_add_rot(d, "lowerarm_l", X_AXIS, -0.30 * curve)
		_add_rot(d, "hand_l", X_AXIS, -0.30 * curve)
	else:
		# Cop contundent (puny o arma cos a cos): el tors recula i els braços
		# es mouen per absorbir l'impacte.
		_add_rot(d, "spine_01", X_AXIS, -0.18 * curve)
		_add_rot(d, "spine_02", X_AXIS, -0.22 * curve)
		_add_rot(d, "spine_02", Z_AXIS, 0.24 * lateral * curve)
		_add_rot(d, "spine_03", Y_AXIS, -0.22 * lateral * curve)
		_add_rot(d, "head", X_AXIS, -0.30 * curve)
		_add_rot(d, "head", Z_AXIS, -0.12 * lateral * curve)
		_add_rot(d, "upperarm_r", X_AXIS, -0.42 * curve)
		_add_rot(d, "upperarm_r", Z_AXIS, 0.20 * curve)
		_add_rot(d, "lowerarm_r", X_AXIS, -0.55 * curve)
		_add_rot(d, "hand_r", X_AXIS, -0.55 * curve)
		_add_rot(d, "upperarm_l", X_AXIS, -0.34 * curve)
		_add_rot(d, "upperarm_l", Z_AXIS, -0.18 * curve)
		_add_rot(d, "lowerarm_l", X_AXIS, -0.45 * curve)
		_add_rot(d, "hand_l", X_AXIS, -0.45 * curve)


func _build_death_pose(d: Dictionary, _o: Dictionary) -> void:
	var p := death_progress()
	var buckle := smoothstep(0.0, 0.32, p)
	var fall := smoothstep(0.18, 0.78, p)
	var settle := smoothstep(0.68, 1.0, p)
	var side := -1.0 if _death_variant == 1 else 1.0
	# Els genolls cedeixen al principi, però en quedar estirat a terra les
	# cames s'estiren perquè els peus no quedin alçats.
	var knees := buckle * (1.0 - 0.82 * settle)
	# Cos que es plega endavant.
	_add_rot(d, "spine_01", X_AXIS, 0.22 * buckle + 0.50 * fall)
	_add_rot(d, "spine_02", X_AXIS, 0.18 * buckle + 0.42 * fall)
	_add_rot(d, "spine_02", Z_AXIS, 0.10 * side * fall)
	_add_rot(d, "spine_03", Y_AXIS, -0.10 * side * fall)
	_add_rot(d, "neck_01", X_AXIS, 0.18 * buckle + 0.30 * fall)
	_add_rot(d, "head", X_AXIS, 0.16 * buckle + 0.28 * fall)
	_add_rot(d, "head", Y_AXIS, 0.30 * side * fall)
	_add_rot(d, "thigh_l", X_AXIS, -0.45 * knees - 0.05 * fall)
	_add_rot(d, "calf_l", X_AXIS, 0.85 * knees + 0.10 * fall)
	_add_rot(d, "thigh_r", X_AXIS, -0.30 * knees - 0.18 * fall)
	_add_rot(d, "calf_r", X_AXIS, 0.95 * knees + 0.25 * fall)
	# Els braços cauen flàccids al costat (un d'ells una mica més obert).
	_add_rot(d, "upperarm_r", X_AXIS, -0.25 * buckle - 0.35 * fall + 0.10 * settle)
	_add_rot(d, "upperarm_r", Z_AXIS, -0.10 * fall - 0.22 * side * settle)
	_add_rot(d, "lowerarm_r", X_AXIS, -0.25 * fall + 0.15 * settle)
	_add_rot(d, "hand_r", X_AXIS, -0.25 * fall + 0.15 * settle)
	_add_rot(d, "upperarm_l", X_AXIS, -0.20 * buckle - 0.30 * fall)
	_add_rot(d, "upperarm_l", Z_AXIS, 0.10 * fall + 0.20 * side * settle)
	_add_rot(d, "lowerarm_l", X_AXIS, -0.20 * fall + 0.10 * settle)
	_add_rot(d, "hand_l", X_AXIS, -0.20 * fall + 0.10 * settle)
	# Convulsions després de caure.
	if _convulse_left > 0.0:
		var env := minf(1.0, _convulse_left * 0.8)
		var j := sin(_time * 52.0) * env
		var j2 := sin(_time * 41.0 + 1.1) * env
		_add_rot(d, "spine_02", Z_AXIS, 0.05 * j)
		_add_rot(d, "head", Z_AXIS, 0.08 * j2)
		_add_rot(d, "upperarm_r", X_AXIS, 0.10 * j)
		_add_rot(d, "upperarm_l", X_AXIS, 0.10 * j2)
		_add_rot(d, "lowerarm_r", X_AXIS, 0.16 * j2)
		_add_rot(d, "lowerarm_l", X_AXIS, 0.16 * j)
		_add_rot(d, "calf_r", X_AXIS, 0.10 * j)
		_add_rot(d, "calf_l", X_AXIS, 0.10 * j2)
