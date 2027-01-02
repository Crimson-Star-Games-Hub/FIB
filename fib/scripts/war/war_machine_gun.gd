class_name WarMachineGun
extends WarEmplacement
## Metralladora de trípode amb escut (`CDE_Metralladora`). Escombra un arc davant seu i mata qui hi corre
## al descobert; els sacs i les parets en protegeixen. No pot mirar enrere: qui hi arriba pel costat o
## per darrere troba el tirador d'esquena. Cada pocs segons canvia la cinta, i llavors es pot avançar.

enum Mode { WATCH, LAY, BURST, BREATHE, BELT }

const GUN := "CDE_Metralladora"
const STAND := "CDE_MetralladoraPeu"
const MUZZLE := Vector3(0.0, 1.05, 1.42)
const SEAT := Vector3(0.0, 0.0, -0.74)
## Empunyadures de pala (esquerra i dreta del tirador) i calaix de la cinta, respecte de l'arma.
const GRIP_L := Vector3(0.095, 1.035, -0.445)
const GRIP_R := Vector3(-0.095, 1.035, -0.445)
const BELT_BOX := Vector3(-0.205, 1.06, -0.03)
## Sotragada de l'arma a cada tret (metres).
const KICK := 0.016
const ARC := deg_to_rad(48.0)
const TURN_RATE := deg_to_rad(52.0)
const REACH := 58.0
## Segons que triga a encarar-se, que tira, que respira i que canvia la cinta.
const LAY_TIME := 0.9
const BURST_TIME := 1.8
const BREATHE_TIME := 1.3
const BELT_TIME := 5.5
const BURSTS_PER_BELT := 4
const SHOT_EVERY := 0.1
const SPREAD := 0.026
const DAMAGE_PLAYER := 10.0
const DAMAGE_NPC := 26.0
## Qui li arriba tan a prop fora de l'arc el fa deixar l'arma.
const FLANKED := 2.6
const SHOT_SOUND := "res://assets/Sounds/Guns/Reals/cetme_c_shot.wav"
const BELT_SOUND := "res://assets/Sounds/Guns/Reals/cetme_c_reload.wav"
## Trets que porta la cinta quan el jugador s'hi asseu: quatre cintes de les caixes del pont.
const PLAYER_SHOTS := 320
## Després de pujar, l'[E] de baixar no es compta fins que passen aquests mil·lisegons.
const DISMOUNT_GUARD_MS := 600

var mode := Mode.WATCH
var _gun: Node3D
var _heading := 0.0
var _clock := 0.0
var _shot := 0.0
var _bursts := 0
var player_shots := 0
var _shot_left := 0.0
var _mount_msec := 0
var _seat: Seat


static func place(parent: Node3D, at: Vector3, yaw: float) -> WarMachineGun:
	var out := WarMachineGun.new()
	out.name = "Metralladora"
	out.position = at
	out.rotation.y = yaw
	parent.add_child(out)
	return out


func _ready() -> void:
	CityKit.spawn(self, STAND, Vector3.ZERO, 0.0, true)
	_gun = CityKit.spawn(self, GUN, Vector3.ZERO, 0.0, true)
	for body: CollisionObject3D in find_children("*", "CollisionObject3D", true, false):
		_solids.append(body.get_rid())
	_seat = Seat.new(self)
	add_child(_seat)


func seat() -> Vector3:
	return to_global(SEAT.rotated(Vector3.UP, _heading))


func muzzle() -> Vector3:
	return to_global(MUZZLE.rotated(Vector3.UP, _heading))


## Qui pren el lloc la gira cap a l'altra banda.
func face(yaw: float) -> void:
	rotation.y = yaw
	_heading = 0.0
	_gun.rotation.y = 0.0


## La seva arma es queda a l'esquena: les dues mans són a les empunyadures.
func man(npc: NPC) -> void:
	super(npc)
	npc._npc_combat.equip(&"", false)
	npc._animator.set_combat_ready(false)
	npc._animator.set_aiming(false)
	_hold()


func leave() -> void:
	if player_manned:
		player_dismount()
	super()
	_let_go()


func _on_gunner_died(npc: Node) -> void:
	super(npc)
	if npc == gunner:
		_let_go()


func _let_go() -> void:
	_gun.position = Vector3.ZERO
	if not is_instance_valid(gunner):
		return
	gunner._animator.mount(null)
	if not gunner.is_dead():
		gunner._hostility.sync_combat_equipment()


## Les mans segueixen l'arma; mentre canvia la cinta, la dreta va al calaix i torna.
func _hold() -> void:
	var right := GRIP_R
	if mode == Mode.BELT:
		right = GRIP_R.lerp(BELT_BOX, clampf(sin(PI * _clock / BELT_TIME) * 1.8, 0.0, 1.0))
	gunner._animator.mount({"_l": _gun.global_transform * GRIP_L, "_r": _gun.global_transform * right,
		"ahead": _gun.global_basis.z.normalized()})


func _rest() -> void:
	super()
	mode = Mode.WATCH
	_clock = 0.0


## Angle fins a `where` respecte del centre de l'arc.
func bearing(where: Vector3) -> float:
	var local := to_local(where)
	return atan2(local.x, local.z)


func covers(where: Vector3) -> bool:
	return absf(bearing(where)) <= ARC and global_position.distance_to(where) <= REACH


func _serve(delta: float) -> void:
	_stay(global_rotation.y + _heading + PI)
	_gun.position = _gun.basis.z * -randf() * KICK if mode == Mode.BURST else Vector3.ZERO
	_hold()
	_clock -= delta
	if _flanked():
		leave()
		return
	match mode:
		Mode.WATCH:
			if _clock <= 0.0:
				_clock = 0.25
				target = _pick()
				if target != null:
					mode = Mode.LAY
					_clock = LAY_TIME
					if target.is_in_group("player"):
						SoundCues.notify(self, "La metralladora gira cap a tu", global_position)
					AudioDirector.play_impact(&"metal", muzzle())
		Mode.LAY:
			_follow(delta)
			if _clock <= 0.0:
				mode = Mode.BURST
				_clock = BURST_TIME
				_shot = 0.0
		Mode.BURST:
			_follow(delta)
			_shot -= delta
			while _shot <= 0.0:
				_shot += SHOT_EVERY
				_shoot()
			if _clock <= 0.0:
				_bursts += 1
				var dry := _bursts % BURSTS_PER_BELT == 0
				mode = Mode.BELT if dry else Mode.BREATHE
				_clock = BELT_TIME if dry else BREATHE_TIME
				if dry:
					AudioDirector.play_3d(BELT_SOUND, global_position, 0.0, 0.8, 18.0)
					SoundCues.notify(self, "La metralladora canvia la cinta", global_position)
		Mode.BREATHE, Mode.BELT:
			if _clock <= 0.0:
				mode = Mode.WATCH


func _flanked() -> bool:
	return _rivals().any(func(who: Node3D) -> bool:
		return not (stubborn and who is NPC) and not covers(who.global_position) and who.global_position.distance_to(seat()) < FLANKED)


## Cert si hi ha un enemic a tocar: ningú no s'hi asseu amb algú a l'esquena. Val per quan la defensa el jugador.
func is_contested() -> bool:
	return get_tree().get_nodes_in_group("npcs").any(func(npc: NPC) -> bool:
		return npc.is_hostile() and not npc.is_dead() and npc.global_position.distance_to(seat()) < FLANKED * 2.0)


func _pick() -> Node3D:
	var best: Node3D = null
	var best_gap := INF
	for who in _rivals():
		var gap := global_position.distance_to(who.global_position)
		if gap < best_gap and covers(who.global_position) and _sees(who, to_global(EYE)):
			best = who
			best_gap = gap
	return best


func _follow(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var wanted := clampf(bearing(target.global_position), -ARC, ARC)
	_heading = move_toward(_heading, wanted, TURN_RATE * delta)
	_gun.rotation.y = _heading


func _shoot() -> void:
	var from := muzzle()
	var way := global_basis.orthonormalized() * Vector3.BACK.rotated(Vector3.UP, _heading)
	if is_instance_valid(target):
		# El canó només s'inclina: de costat apunta on és l'arma, encara que el blanc s'hagi mogut.
		var to := target.global_position + CHEST - from
		way.y = to.y / maxf(1.0, Vector2(to.x, to.z).length())
	way = (way + Vector3(randfn(0.0, SPREAD), randfn(0.0, SPREAD * 0.6), randfn(0.0, SPREAD))).normalized()
	AudioDirector.play_3d(SHOT_SOUND, from, 0.0, randf_range(0.82, 0.9), 22.0)
	var at_player := is_instance_valid(target) and target.is_in_group("player")
	_fire(from, way, REACH, DAMAGE_PLAYER if at_player else DAMAGE_NPC, 1.6)


# --- Servida pel jugador -------------------------------------------------------

## Puja al seient si l'arma és lliure i no tens ningú a tocar per darrere.
func player_mount() -> bool:
	if player_manned or is_manned():
		return false
	var player := _player()
	if player == null or GameState.health.is_dead():
		return false
	if is_contested():
		_tell("No t'hi pots asseure: tens algú a tocar.", "damage")
		return false
	player_manned = true
	player_shots = PLAYER_SHOTS
	_shot_left = 0.0
	_mount_msec = Time.get_ticks_msec()
	player.global_position = seat()
	player.set_physics_process(false)
	_tell("ETS A LA METRALLADORA. Apunta amb la càmera, dispara amb l'atac, baixa amb [E].", "quest")
	return true


func player_dismount() -> void:
	if not player_manned:
		return
	player_manned = false
	var player := _player()
	if player != null:
		player.set_physics_process(true)
		player.global_position = to_global(Vector3(0.0, 0.1, -1.9))
		player.velocity = Vector3.ZERO


func _physics_process(delta: float) -> void:
	if not player_manned or GameState.modal_open:
		return
	var player := _player()
	if player == null:
		player_dismount()
		return
	player.global_position = seat()
	if Time.get_ticks_msec() - _mount_msec > DISMOUNT_GUARD_MS and Input.is_action_just_pressed("interact"):
		player_dismount()
		return
	_follow_player(delta)
	if _flanked_at(seat()):
		_tell("T'ARRIBEN PER L'ESQUENA. FORA DE LA METRALLADORA!", "damage")
		player_dismount()
		return
	_shot_left -= delta
	if Input.is_action_pressed("attack") and _shot_left <= 0.0:
		_shot_left = SHOT_EVERY
		if player_shots > 0:
			_player_shoot()
		else:
			_shot_left = 0.6
			_tell("La cinta s'ha acabat. Baixa amb [E].", "damage")


func _follow_player(delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var ahead := cam.global_position - cam.global_basis.z * 24.0
	var wanted := clampf(bearing(ahead), -ARC, ARC)
	_heading = move_toward(_heading, wanted, TURN_RATE * 1.7 * delta)
	_gun.rotation.y = _heading


func _flanked_at(at: Vector3) -> bool:
	return get_tree().get_nodes_in_group("npcs").any(func(npc: NPC) -> bool:
		return npc.is_hostile() and not npc.is_dead() and not npc.is_companion \
			and not covers(npc.global_position) and npc.global_position.distance_to(at) < FLANKED)


func _player_shoot() -> void:
	player_shots -= 1
	_bursts += 1
	var from := muzzle()
	var cam := get_viewport().get_camera_3d()
	var way := global_basis.orthonormalized() * Vector3.BACK.rotated(Vector3.UP, _heading)
	if cam != null:
		way = (cam.global_position - cam.global_basis.z * 40.0 - from).normalized()
	way = (way + Vector3(randfn(0.0, SPREAD * 1.5), randfn(0.0, SPREAD), randfn(0.0, SPREAD * 1.5))).normalized()
	AudioDirector.play_3d(SHOT_SOUND, from, 0.0, randf_range(0.82, 0.9), 22.0)
	var hit := _trace(from, from + way * REACH)
	var end: Vector3 = hit.get("position", from + way * REACH)
	_tracer(from, end)
	var fx := ImpactEffects.of(self)
	if fx != null:
		fx.muzzle(from, way, 1.6)
	if hit.is_empty() or not hit["collider"] is CharacterBody3D:
		if fx != null and not hit.is_empty():
			fx.strike(hit, way)
		return
	if not _is_rival(hit["collider"]):
		return
	if fx != null:
		fx.wound(end, way)
	_hurt(hit["collider"], DAMAGE_NPC)


func _tracer(from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	if length < 0.1:
		return
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.025, 0.025, length)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.85, 0.5, 0.8)
	mesh.material = mat
	var line := MeshInstance3D.new()
	line.mesh = mesh
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	line.global_position = (from + to) * 0.5
	add_child(line)
	line.look_at(to, Vector3.UP)
	var tween := line.create_tween()
	tween.tween_property(mat, "albedo_color:a", 0.0, 0.09)
	tween.tween_callback(line.queue_free)


func _player() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D


func _tell(text: String, kind := "quest") -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, kind)


## El seient del tirador, amb [E]: només quan l'arma és lliure.
class Seat extends LookTarget:
	var gun: WarMachineGun

	func _init(p_gun: WarMachineGun) -> void:
		gun = p_gun
		name = "SeientMetralladora"
		position = SEAT
		prompt = "Agafa la metralladora [E]"
		look_center = Vector3(0.0, 1.0, 0.0)
		look_half = Vector3(0.7, 0.9, 0.7)
		prompt_height = 2.1
		reach = 2.8

	func interaction_score(cam: Camera3D) -> float:
		return -1.0 if gun.is_manned() else super(cam)

	func interact() -> void:
		gun.player_mount()
