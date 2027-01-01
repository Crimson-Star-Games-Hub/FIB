class_name MutantBear
extends MutantDog
## Ós bru mutat de les carreteres. Comparteix amb el gos els sentits, el model animat i el cadàver; el que
## canvia és com viu i com lluita (`bear_fight.gd`).
##
## Mentre no et troba, menja d'esquena al món. És **cec de l'ull esquerre**: per aquell costat t'hi pots
## acostar molt més. No cal matar-lo per passar.

const HP := 290.0
const SWIPE_DAMAGE := 25.0
const XP := 130
const CHASE_SPEED := 5.6
const WALK_SPEED := 1.2
const SIGHT := 17.0
const HEARING := 9.0
const REACH := 2.5
const COOLDOWN := 1.6
const BEAR_BAR_HEIGHT := 2.05
## Pell gruixuda i greix: les bales i els cops hi entren menys.
const HIDE := {Attribute.PLOM: 14, Attribute.VIOLENCIA: 12, Attribute.ROVELL: 6}
## Fins on hi veu pel costat de l'ull cec, i a partir de quin angle hi és.
const BLIND_SIGHT := 5.0
const BLIND_FROM := 0.17
## Només un cop així de fort (part de la vida) el fa encongir.
const FLINCH_SHARE := 0.10
const FLINCH_WAIT := 3.0
const BEAR_TURN := 4.5

const BearFight := preload("res://scripts/bear_fight.gd")

var _fight := BearFight.new(self)
var _flinch := 0.0
## Cap on mira quan menja.
var _home_yaw := 0.0


func _init() -> void:
	setup("Ós mutat", HP, SWIPE_DAMAGE, Attribute.VIOLENCIA, XP, 0, HIDE)
	enemy_id = &"os_mutat"
	chase_speed = CHASE_SPEED
	patrol_speed = WALK_SPEED
	attack_range = REACH
	attack_cooldown = COOLDOWN
	aggro_range = SIGHT
	hearing_range = HEARING


## Posa a `parent` un ós, viu o mort segons la partida (`road_encounter.gd`).
static func spawn(parent: Node3D, at: Vector3, yaw: float, id: StringName) -> MutantBear:
	var bear := MutantBear.new()
	bear.name = "OsMutat"
	bear.persistent_id = id
	var record: Dictionary = GameState.get_dead_enemy(id)
	bear.spawn_as_corpse = not record.is_empty()
	bear.position = record.get("position", at)
	bear.rotation.y = float(record.get("yaw", yaw))
	bear._home_yaw = yaw
	parent.add_child(bear)
	return bear


func _build_collision() -> void:
	body_height = 1.35
	body_radius = 0.55
	step_probe_distance = 2.0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.95, 1.2, 2.3)
	shape.shape = box
	shape.position = Vector3(0, 0.75, -0.2)
	add_child(shape)


func _build_visuals() -> void:
	_dog_model = BearModel.new()
	_dog_model.name = "BearModel"
	add_child(_dog_model)
	_dog_model.setup()


func _build_health_bar() -> void:
	super()
	if _bar_root != null:
		_bar_root.position = Vector3(0, BEAR_BAR_HEIGHT, 0)


## De l'ós se'n treu molta carn i cuir, i sempre alguna cosa.
func corpse_sure_loot() -> Array:
	var out: Array = [{"id": &"cuir", "count": 3}, {"id": &"filets", "count": 2}]
	out.append_array(super())
	return out


func _sees_player(dist: float) -> bool:
	if not is_in_combat() and dist > BLIND_SIGHT and is_on_blind_side(_player.global_position):
		return false
	return super(dist)


func is_on_blind_side(where: Vector3) -> bool:
	var to := global_transform.affine_inverse() * where
	return atan2(-to.x, -to.z) > BLIND_FROM


func _on_alert_changed(alerted: bool) -> void:
	_bear_model().set_alerted(alerted)
	if alerted and not _dead:
		_voice(-14.0, 0.62)
		SoundCues.notify(self, "L'ós ensuma", global_position)


func _play_hurt_sound() -> void:
	_voice(-12.0, 0.66)


func show_roar() -> void:
	_bear_model().play_roar()
	_voice(2.0, 0.5)
	AudioDirector.play_3d(String(AudioDirector.COMBAT_PATHS["enemy_death"]), global_position, -2.0, 0.5, 14.0)
	SoundCues.notify(self, "L'ós s'alça i rugeix", global_position)


func show_charge() -> void:
	_voice(-5.0, 0.52)
	SoundCues.notify(self, "L'ós carrega!", global_position)


func _show_attack() -> void:
	if not _dead:
		_bear_model().play_attack()
	_voice(-8.0, 0.58)


func _begin_attack() -> void:
	_show_attack()
	_fight.begin_swipe()


## El topa amb tot el pes.
func land_charge(factor: float) -> void:
	_show_attack()
	var before := attack_damage
	attack_damage *= factor
	connect_attack()
	attack_damage = before


func _fight_own_way(delta: float, desired: Vector3, dist: float, level: bool) -> bool:
	return _fight.tick(delta, desired, dist, level)


func _face(dir: Vector3, delta: float) -> void:
	turn_towards(dir, BEAR_TURN * delta)


func _on_damaged(applied: float, dtype: StringName) -> void:
	damaged.emit(applied, dtype)
	_refresh_bar()
	_play_hurt_sound()
	if _flinch <= 0.0 and applied >= health.max_hp() * FLINCH_SHARE and health.current_hp() > 0.0 \
			and _fight.state == BearFight.State.CHASE:
		_flinch = FLINCH_WAIT
		_bear_model().play_hit()


func _physics_process(delta: float) -> void:
	_flinch = maxf(0.0, _flinch - delta)
	super(delta)
	if _dead:
		return
	if not is_in_combat():
		_fight.leave()
	var home := not is_in_combat() and not is_alerted() and velocity.length_squared() < 0.01 \
		and patrol_points.is_empty()
	if home:
		rotation.y = lerp_angle(rotation.y, _home_yaw, minf(1.0, delta * 1.5))
	_bear_model().set_eating(home and absf(angle_difference(rotation.y, _home_yaw)) < 0.3)


func _bear_model() -> BearModel:
	return _dog_model as BearModel


func fight_state() -> int:
	return _fight.state


func _voice(volume: float, pitch: float) -> void:
	AudioDirector.play_3d(String(AudioDirector.COMBAT_PATHS["dog_roar"]), global_position, volume,
		pitch * randf_range(0.94, 1.06), 12.0)
