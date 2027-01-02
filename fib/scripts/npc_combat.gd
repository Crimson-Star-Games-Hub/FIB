class_name NpcCombat
extends RefCounted
## Suport de combat armat per als NPCs humans: equipa el model de l'arma a la
## mà de l'animador, reprodueix el so de l'arma i, en els trets a distància,
## genera el flaix de boca de canó i la traça del projectil.
##
## La decisió de mal i el temporitzador d'atac continuen a `NPC`; aquest mòdul
## només s'ocupa de la part visual i sonora perquè `npc.gd` no creixi més.

const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")

const RANGED_DEFAULT_RANGE := 12.0
const MUZZLE_FLASH_ENERGY := 3.0
const MUZZLE_FLASH_TIME := 0.08
const MUZZLE_FLASH_RANGE := 6.0
const MUZZLE_FLASH_COLOR := Color(1.0, 0.82, 0.52)
## Segons que el brunzit d'un cop s'avança a l'impacte.
const SWING_SOUND_LEAD := 0.12
const TRACER_WIDTH := 0.016
const TRACER_COLOR := Color(1.0, 0.86, 0.58)
const TRACER_LIFETIME := 0.06
## Fins on arriba una bala perduda, i radi on una bala que encerta és per al jugador.
const MISS_REACH := 40.0
const PLAYER_CLEARANCE := 2.2

var _npc: Node3D
var _animator = null
var _audio: WeaponAudio
var _muzzle_light: OmniLight3D
var _flash_tween: Tween


func setup(npc: Node3D, animator) -> void:
	_npc = npc
	_animator = animator


func is_ranged(weapon_id: StringName) -> bool:
	return NpcWeaponLibraryScript.is_ranged(weapon_id)


func is_melee(weapon_id: StringName) -> bool:
	return NpcWeaponLibraryScript.is_melee(weapon_id)


func damage_type_for(weapon_id: StringName) -> StringName:
	return NpcWeaponLibraryScript.damage_type_for(weapon_id)


func attack_reach(attack_range: float, ranged_range: float, weapon_id: StringName) -> float:
	if is_ranged(weapon_id):
		return maxf(attack_range, ranged_range if ranged_range > 0.0 else RANGED_DEFAULT_RANGE)
	return attack_range


## Equipa o desequipa l'arma visible i sonora segons si l'NPC està en combat.
func equip(weapon_id: StringName, armed: bool) -> void:
	if _animator != null:
		if armed and weapon_id != &"":
			_animator.equip_weapon(weapon_id, NpcWeaponLibraryScript.mode_for(weapon_id))
		else:
			_animator.clear_weapon()
	if armed and weapon_id != &"" and _audio == null and _npc != null:
		_audio = WeaponAudio.new()
		_audio.name = "NpcWeaponAudio"
		_npc.add_child(_audio)


## Reprodueix l'animació d'atac i els efectes de so i visuals corresponents.
func play_attack(weapon_id: StringName, target_world: Vector3, hit: bool) -> void:
	if _animator != null:
		_animator.play_attack(NpcWeaponLibraryScript.attack_animation_for(weapon_id))
	_play_weapon_sound(weapon_id)
	if not is_ranged(weapon_id) or _npc == null:
		return
	var from := muzzle_position()
	if not _npc.is_inside_tree():
		return
	_spawn_muzzle_flash(from)
	var to: Vector3 = target_world
	if not hit:
		to += Vector3(randf_range(-0.9, 0.9), randf_range(-0.25, 0.45), randf_range(-0.9, 0.9))
	_spawn_tracer(from, to)
	_spawn_impact(from, to, weapon_id, hit)


## Fum del canó i, si falla, la bala a la paret; si encerta un altre NPC, la ferida.
## Quan toca el jugador ja ho diuen la vinyeta i la sacsejada.
func _spawn_impact(from: Vector3, to: Vector3, weapon_id: StringName, hit: bool) -> void:
	var fx := ImpactEffects.of(_npc)
	if fx == null:
		return
	var direction := from.direction_to(to)
	fx.muzzle(from, direction, ShotModel.smoke(ItemDB.by_id(weapon_id)))
	if not hit:
		var exclude: Array[RID] = []
		if _npc is CollisionObject3D:
			exclude.append((_npc as CollisionObject3D).get_rid())
		fx.shoot(from, from + direction * MISS_REACH, exclude)
	elif _npc.get_tree().get_nodes_in_group("player").all(func(player: Node) -> bool:
			return (player as Node3D).global_position.distance_to(to) > PLAYER_CLEARANCE):
		fx.wound(to, direction)


## El tret sona a l'instant; el brunzit d'un cop, quan l'arma cau.
func _play_weapon_sound(weapon_id: StringName) -> void:
	var def := ItemDB.by_id(weapon_id) if _audio != null and weapon_id != &"" else null
	if def == null:
		return
	var delay: float = _animator.time_to_impact() - SWING_SOUND_LEAD if _animator != null else 0.0
	if delay <= 0.0 or not _npc.is_inside_tree():
		_audio.play_attack(def)
		return
	var wait := _npc.create_tween()
	wait.tween_interval(delay)
	wait.tween_callback(func() -> void:
		if _animator.current_attack() != &"":
			_audio.play_attack(def))


func play_reload(weapon_id: StringName) -> void:
	var def := ItemDB.by_id(weapon_id) if _audio != null and weapon_id != &"" else null
	if def != null:
		_audio.play_reload(def)
	SoundCues.notify(_npc, "Recarrega", _npc.global_position)


func muzzle_position() -> Vector3:
	if _animator != null:
		var pos: Vector3 = _animator.muzzle_world_position()
		if pos != Vector3.ZERO:
			return pos
	if _npc == null:
		return Vector3.ZERO
	return _npc.global_position + Vector3(0.0, 1.35, 0.0) - _npc.global_transform.basis.z * 0.45


func _spawn_muzzle_flash(pos: Vector3) -> void:
	if _muzzle_light == null:
		_muzzle_light = OmniLight3D.new()
		_muzzle_light.name = "NpcMuzzleFlash"
		_muzzle_light.top_level = true
		_muzzle_light.light_color = MUZZLE_FLASH_COLOR
		_muzzle_light.omni_range = MUZZLE_FLASH_RANGE
		_muzzle_light.shadow_enabled = false
		_npc.add_child(_muzzle_light)
	_muzzle_light.global_position = pos
	_muzzle_light.light_energy = MUZZLE_FLASH_ENERGY
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_flash_tween = _npc.create_tween()
	_flash_tween.tween_property(_muzzle_light, "light_energy", 0.0, MUZZLE_FLASH_TIME)


func _spawn_tracer(from: Vector3, to: Vector3) -> void:
	tracer(_npc.get_parent(), from, to)


## Traça d'un tret, en coordenades del món. També la fan servir les armes fixes (`WarEmplacement`).
static func tracer(parent: Node, from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	if length < 0.05:
		return
	if parent == null:
		return
	var mesh := MeshInstance3D.new()
	mesh.name = "NpcTracer"
	var box := BoxMesh.new()
	box.size = Vector3(TRACER_WIDTH, TRACER_WIDTH, length)
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = TRACER_COLOR
	mat.emission_enabled = true
	mat.emission = TRACER_COLOR
	mat.emission_energy_multiplier = 2.0
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)
	mesh.global_position = (from + to) * 0.5
	mesh.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.95 else Vector3.RIGHT)
	var tw := mesh.create_tween()
	tw.tween_interval(TRACER_LIFETIME)
	tw.tween_callback(mesh.queue_free)
