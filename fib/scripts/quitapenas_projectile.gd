class_name QuitapenasProjectile
extends Node3D
## Projectil visible de la Quitapenas.
##
## El llançament no és instantani: surt de la càmera, vola cap a l'objectiu i
## s'encarrega de resoldre l'impacte.
##   - Si toca un enemic, s'hi clava (`Enemy.stick_quitapenas`) i aplica el mal.
##   - Si toca una paret o un NPC, rebota, cau a terra i deixa la recuperació
##     allà on s'atura (mai penjada a l'aire).
##
## El resultat del roll (intacta / trencada / esmicolada) es decideix en el
## moment del llançament i viatja amb el projectil; així el HUD futur d'àudio
## pot reaccionar a l'impacte amb el senyal `GameState.quitapenas_impact`.

const QuitapenasBreakScript := preload("res://scripts/quitapenas_break.gd")

enum State { FLYING, BOUNCING }

## Velocitat de vol durant la fase dirigida.
const SPEED := 22.0
## Velocitat amb què el projectil corregeix el rumb cap a un enemic mòbil.
const TURN_RATE := 14.0
const GRAVITY := 12.0
## Temps màxim de vol abans de deixar caure la recuperació.
const MAX_LIFETIME := 4.0
## Pèrdua d'energia a cada rebot.
const BOUNCE_DAMPING := 0.45
## Velocitat per sota de la qual el projectil es considera aturat.
const MIN_BOUNCE_SPEED := 1.4
## Nombre de bots abans de donar-lo per aturat.
const MAX_BOUNCES := 3
## Radi extra per detectar l'enemic objectiu abans que el raig hi xoqui.
const HIT_RADIUS := 0.45
const SPIN_SPEED := 16.0
## Alçada del pit de l'enemic on es dirigeix el projectil.
const TARGET_HEIGHT := 1.15

var weapon: ItemDef
var result: Dictionary = {}
var target: Node3D = null

var _velocity := Vector3.ZERO
var _aim_point := Vector3.ZERO
var _state := State.FLYING
var _life := 0.0
var _bounces := 0
var _spin := 0.0
var _model: Node3D
var _thrower_rid := RID()
var _finished := false


func _ready() -> void:
	_model = Quitapenas.build_model()
	_model.scale = Vector3.ONE * Quitapenas.PROJECTILE_MODEL_SCALE
	add_child(_model)

	name = "QuitapenasProjectile"
	_spin = randf() * TAU


## Configura i engega el projectil. Cal cridar-lo just després d'afegir-lo a
## l'arbre, amb la posició inicial ja assignada.
func launch(
	thrower: CollisionObject3D,
	target_node: Node3D,
	aim_point: Vector3,
	impact_result: Dictionary,
	thrown_weapon: ItemDef,
) -> void:
	weapon = thrown_weapon
	result = impact_result.duplicate(true)
	target = target_node
	_aim_point = aim_point
	_thrower_rid = thrower.get_rid() if thrower != null else RID()
	var dir := aim_point - global_position
	if dir.length_squared() < 0.0001:
		dir = -global_transform.basis.z
	_velocity = dir.normalized() * SPEED


func _physics_process(delta: float) -> void:
	if _finished:
		return
	_life += delta
	if _life >= MAX_LIFETIME:
		_land()
		return
	if _state == State.FLYING:
		_update_flight(delta)
	else:
		_update_bounce(delta)
	_update_visual(delta)


func _update_flight(delta: float) -> void:
	if target != null and (not is_instance_valid(target) or _is_dead(target)):
		target = null
	if target != null:
		var chest := target.global_position + Vector3(0.0, TARGET_HEIGHT, 0.0)
		var to_target := chest - global_position
		if to_target.length() <= HIT_RADIUS + 0.4:
			_hit_enemy(target)
			return
		var desired := to_target.normalized() * SPEED
		_velocity = _velocity.lerp(desired, minf(1.0, delta * TURN_RATE))
	elif global_position.distance_to(_aim_point) <= 0.6:
		# Tret sense objectiu sòlid: es considera arribat i cau a terra.
		_land()
		return
	_move(delta)


func _update_bounce(delta: float) -> void:
	_velocity.y -= GRAVITY * delta
	_move(delta)


## Avança el projectil i resol la primera col·lisió del trajecte.
func _move(delta: float) -> void:
	var from := global_position
	var to := from + _velocity * delta
	var hit := _ray(from, to)
	if hit.is_empty():
		global_position = to
		return
	_handle_hit(hit)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 2)
	if _thrower_rid.is_valid():
		query.exclude = [_thrower_rid]
	return space.intersect_ray(query)


func _handle_hit(hit: Dictionary) -> void:
	var collider = hit.get("collider")
	var normal := Vector3.UP
	var raw_normal = hit.get("normal")
	if raw_normal is Vector3:
		normal = raw_normal as Vector3
	var point: Vector3 = hit.get("position", global_position)
	global_position = point + normal * 0.04
	if _state == State.FLYING:
		if _is_stickable(collider):
			_hit_enemy(collider)
			return
		# NPCs i altres cossos que reben mal el reben igualment, però la
		# Quitapenas no s'hi queda clavada: només s'enganxa a geometria estàtica.
		var damageable: bool = collider != null and collider.has_method("take_damage")
		if damageable:
			_damage_target(collider)
		if Quitapenas.is_intact(result):
			if damageable:
				# Un NPC intacte no és una superfície on clavar-la: rebota i cau.
				_state = State.BOUNCING
				_bounces = 0
			else:
				# Contra una paret o un sostre, l'arma intacta s'hi queda clavada.
				# Contra el terra, simplement hi descansa.
				if normal.y > Quitapenas.WALL_MAX_NORMAL_Y:
					_land()
				else:
					_stick_to_surface(point, normal)
				return
		else:
			# Trencada o esmicolada: primer es veu l'esclat de fragments i, uns
			# instants després, apareix el material recuperable a terra.
			_break_on_surface(point, normal)
			return
	_bounce(normal)


func _bounce(normal: Vector3) -> void:
	_bounces += 1
	_velocity = _velocity.bounce(normal) * BOUNCE_DAMPING
	if _bounces >= MAX_BOUNCES or _velocity.length() < MIN_BOUNCE_SPEED:
		_land()


## Clava l'arma a l'enemic i li aplica el mal. L'ordre importa: si el cop mata
## l'enemic, la seva mort ja ha de veure el resultat pendent per deixar el botí.
func _hit_enemy(enemy: Node) -> void:
	if _finished:
		return
	_finished = true
	if enemy.has_method("stick_quitapenas"):
		enemy.call("stick_quitapenas", result)
	_damage_target(enemy)
	if not Quitapenas.is_intact(result):
		# L'arma es trenca contra l'enemic: l'esclat es veu a l'impacte. El
		# material el deixa l'enemic quan mor (amb un petit retard).
		var parent := get_parent()
		if parent != null:
			QuitapenasBreakScript.spawn(parent, global_position, result, false)
	_emit_impact(true)
	queue_free()


func _damage_target(victim: Node) -> void:
	if victim == null or weapon == null or not victim.has_method("take_damage"):
		return
	var dtype := Combat.damage_type(weapon)
	var critical := Combat.is_critical(weapon, randf())
	var power := Combat.attack_power(
		weapon, GameState.stats, GameState.attack_talent_multiplier(dtype), critical
	)
	var sneak := is_inside_tree() \
		and PlayerAttack.is_sneak_attack(get_tree().get_first_node_in_group("player"), victim)
	if sneak:
		power *= Combat.sneak_multiplier(weapon, GameState.stats)
	power *= GameSettings.damage_mult("dealt")
	var applied: float = victim.take_damage(dtype, power)
	GameState.combat_hit.emit(victim, applied, critical, sneak)


## L'arma s'ha trencat o esmicolat: reprodueix l'esclat i deixa que l'efecte
## faci aparèixer el material amb un petit retard.
func _break_on_surface(point: Vector3, normal: Vector3) -> void:
	if _finished:
		return
	_finished = true
	var parent := get_parent()
	if parent != null:
		QuitapenasBreakScript.spawn(parent, point + normal * 0.08, result, true)
	_emit_impact(false)
	queue_free()


## L'arma intacta s'ha clavat en una paret o superfície: deixa un pickup
## orientat segons la normal, no el fa caure a terra.
func _stick_to_surface(point: Vector3, normal: Vector3) -> void:
	if _finished:
		return
	_finished = true
	var parent := get_parent()
	if parent != null:
		var index := 0
		for entry in Quitapenas.drop_entries(result):
			ItemPickup.spawn_drop(
				parent, point,
				StringName(entry.get("id", &"")),
				int(entry.get("count", 1)),
				index,
				false,
				normal
			)
			index += 1
	_emit_impact(false)
	queue_free()


## El projectil s'atura: deixa la recuperació al terra i desapareix.
func _land() -> void:
	if _finished:
		return
	_finished = true
	_spawn_recovery()
	_emit_impact(false)
	queue_free()


func _spawn_recovery() -> void:
	var parent := get_parent()
	if parent == null:
		return
	var index := 0
	for entry in Quitapenas.drop_entries(result):
		ItemPickup.spawn_drop(
			parent, global_position,
			StringName(entry.get("id", &"")),
			int(entry.get("count", 1)),
			index,
			true
		)
		index += 1


func _emit_impact(on_enemy: bool) -> void:
	var outcome := int(result.get("outcome", Quitapenas.Outcome.INTACT))
	GameState.quitapenas_impact.emit(
		outcome, StringName(result.get("material", &"")), on_enemy
	)


func _update_visual(delta: float) -> void:
	if _model == null:
		return
	_spin += delta * SPIN_SPEED
	var dir := _velocity.normalized()
	if dir.length_squared() < 0.0001:
		dir = Vector3.UP
	_model.quaternion = Quaternion(Vector3.UP, dir) * Quaternion(Vector3.UP, _spin)


func _is_stickable(collider) -> bool:
	return (
		collider != null
		and collider.has_method("stick_quitapenas")
		and collider.has_method("take_damage")
		and not _is_dead(collider)
	)


func _is_dead(collider) -> bool:
	return collider.has_method("is_dead") and bool(collider.call("is_dead"))
