extends CharacterBody3D
## Controlador FPS bàsic: WASD, salt, sprint i mira amb el ratolí.

const WALK_SPEED := 5.0
const SPRINT_SPEED := 8.5
const JUMP_VELOCITY := 4.5
# Sensibilitat base del ratolí; les opcions (`GameSettings.mouse_sensitivity`)
# la multipliquen.
const MOUSE_SENS := 0.0022
## Velocitat de gir amb la palanca dreta del comandament (rad/s).
const GAMEPAD_LOOK_SENS := 2.8
const STICK_DEADZONE := 0.18
const GRAVITY := 12.0
# --- Dany de caiguda ----------------------------------------------------------
## Alçada de caiguda (en metres) per sota de la qual l'aterratge no fa mal.
## Per sobre d'una planta de l'Ajuntament (3,8 m) perquè baixar l'escala
## corrents o saltar a un replà no faci mal.
const FALL_SAFE_HEIGHT := 4.5
## Mal base (PV) per cada metre de caiguda per sobre del llindar segur.
const FALL_DAMAGE_PER_METER := 7.0
const BOB_AMP := 0.05
const BOB_FREQ := 9.0
# Pujada automàtica d'esglaons petits (escales, vorades, llindars).
const STEP_UP_HEIGHT := 0.6
# Durada de la pujada suau d'un esglaó (en segons); com més gran, més gradual.
const STEP_UP_TIME := 0.15
## Un graó baix es puja en menys temps, però mai en menys d'aquesta part.
const STEP_UP_MIN_SHARE := 0.35
## Marge per deixar de nedar: a la vora no s'alterna a cada fotograma entre nedar i caminar.
const SWIM_HOLD := 0.12

# --- Ajupir-se (Ctrl) --------------------------------------------------------
## Velocitat mentre el jugador està ajupit (no es pot esprintar).
const CROUCH_SPEED := 2.6
## Baixada del cap/càmera en ajupir-se (metres).
const CROUCH_CAMERA_DROP := 0.55
## Velocitat d'interpolació de la càmera en ajupir-se o aixecar-se.
const CROUCH_LERP := 10.0

# --- Apuntar amb armes de foc (botó dret) ------------------------------------
## Factor del FOV mentre s'apunta: un valor més baix acosta més la vista.
const AIM_FOV_FACTOR := 0.72
## Factor del FOV en apuntar una arma llançable (Quitapenas): un zoom més lleu,
## perquè el llançament no necessita la precisió d'un tret.
const THROW_AIM_FOV_FACTOR := 0.88
## Velocitat amb què la càmera passa del FOV normal al d'apuntar.
const AIM_LERP := 12.0

## Velocitat constant quan s'activa la trampa de super velocitat.
const CHEAT_SUPER_SPEED := 24.0

# --- No clip (trampa) ---------------------------------------------------------
## Velocitat base de vol amb el no clip (m/s); esprintar la multiplica.
const CHEAT_NOCLIP_SPEED := 12.0
const CHEAT_NOCLIP_SPRINT_FACTOR := 2.0

# --- Llanterna (Bloq Maj) -----------------------------------------------------
## Abast i obertura del focus de la llanterna.
const FLASHLIGHT_RANGE := 34.0
const FLASHLIGHT_ANGLE := 42.0
const FLASHLIGHT_ATTENUATION := 0.7
## Intensitat i to càlid de la llum (una llanterna de mà, no un llum de sostre).
const FLASHLIGHT_ENERGY := 9.0
const FLASHLIGHT_COLOR := Color(1.0, 0.92, 0.74)
## Petita desviació a la dreta, avall i endavant: sembla que es porta a la mà i
## la llum neix fora de la càpsula del cos perquè no es tapi a si mateixa.
const FLASHLIGHT_OFFSET := Vector3(0.3, -0.15, -0.35)

const WeaponViewmodelScript := preload("res://scripts/weapon_viewmodel.gd")
const WeaponAudioScript := preload("res://scripts/weapon_audio.gd")
const QuitapenasProjectileScript := preload("res://scripts/quitapenas_projectile.gd")
const RunAudioScript := preload("res://scripts/run_audio.gd")
const FootstepAudioScript := preload("res://scripts/footstep_audio.gd")
const HeartbeatAudioScript := preload("res://scripts/heartbeat_audio.gd")

## Velocitat horitzontal mínima perquè el bucle de córrer tingui sentit (evita
## que soni quan el jugador empeny una paret sense avançar).
const RUN_MIN_SPEED := 0.5

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

var _bob_time := 0.0
var _cam_base_y := 0.0
var _head_base_y := 0.0
var _attack_timer := 0.0
# Estat de recàrrega ([R]): l'arma de foc triga `reload_time` a omplir el
# carregador. Es cancel·la si es canvia d'arma.
var _reloading := false
var _reload_timer := 0.0
var _reload_weapon_id: StringName = &""
# Postura actual: ajupit (Ctrl) i bloquejant amb una arma cos a cos (botó dret).
var _crouching := false
var _blocking := false
var _crouch_body: PlayerCrouch
## Resol a qui toquen els cops i els trets.
var _attack: PlayerAttack
## Segons amb el botó d'atacar premut des de l'últim cop (-1 = cap cop fort en
## preparació).
var _heavy_hold := -1.0
# Cert mentre el jugador apunta amb una arma de foc (botó dret, ADS).
var _aiming := false
# Estat de la pujada suau d'esglaons.
var _climb_from_y := 0.0
var _climb_to_y := 0.0
var _climb_t := 0.0
var _climb_time := STEP_UP_TIME
## No toca fons: sura i avança a braçades.
var _swimming := false
var _default_floor_snap := 0.1
# Màscara de col·lisions normal, per restaurar-la en desactivar el no clip.
var _default_collision_mask := 1
var _noclip_active := false
# Cert quan el jugador ha mort (en combat, per una caiguda o pel brot).
var _dead := false
# Seguiment de la caiguda en curs: alçada màxima assolida des que el jugador
# ha deixat el terra, per aplicar el dany de caiguda en aterrar.
var _fall_tracking := false
var _fall_peak_y := 0.0
## Opcions mantenir/alternar: estat dels modes alternables.
var _sprint_toggled := false
var _crouch_toggled := false
var _aim_toggled := false
var _block_toggled := false
## Palanca dreta del comandament per mirar (eix X i Y).
var _look_stick := Vector2.ZERO
## Assegut en una arma fixa (`WarMachineGun`): mira, però no camina ni fa servir la seva arma.
var _mounted := false
# Cert quan ja s'ha mostrat l'avís del Convidat Nerviós en pujar les escales.
var _climb_warning_shown := false
# Model de l'arma equipada que es veu en primera persona.
var _viewmodel = null
# Mira de l'arma: augments, visió nocturna o tèrmica i retícula.
var _scope: ScopeView
# Sons de l'arma equipada (tret, recàrrega i llançament).
var _weapon_audio = null
# Bucle de passos mentre el jugador corre (esprinta).
var _run_audio = null
# Passos caminant/corrent i so d'aterratge.
var _footstep_audio = null
# Batec del cor a salut baixa.
var _heartbeat = null
# Flaix de boca de foc per a les armes de foc.
var _muzzle_flash: OmniLight3D
# Intensitat del tremolor de càmera (trauma) i estat de contacte amb el terra.
var _trauma := 0.0
var _was_on_floor := true
var _muzzle_tween: Tween
# Focus de la llanterna que s'encén amb Bloq Maj.
var _flashlight: SpotLight3D
# Animació de caiguda de la vista en morir (per poder-la aturar en reviure).
var _death_tween: Tween

func _ready() -> void:
	_cam_base_y = camera.position.y
	_head_base_y = head.position.y
	_default_floor_snap = floor_snap_length
	_crouch_body = PlayerCrouch.new(self)
	_attack = PlayerAttack.new(self, camera)
	_default_collision_mask = collision_mask
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	add_to_group("player")
	# El bloqueig és transitori: una escena nova comença sempre dret i sense
	# barrera (l'estat global no s'ha de quedar encallat entre escenes).
	GameState.blocking = false
	_crouching = false
	_blocking = false
	# L'arma equipada es mostra a la mà (amb la seva animació d'atac).
	_viewmodel = WeaponViewmodelScript.new()
	_viewmodel.name = "WeaponViewmodel"
	camera.add_child(_viewmodel)
	_scope = ScopeView.create(camera, _viewmodel)
	# Els sons de l'arma neixen de la càmera, com el model en primera persona.
	_weapon_audio = WeaponAudioScript.new()
	_weapon_audio.name = "WeaponAudio"
	camera.add_child(_weapon_audio)
	# Els passos de cursa són un bucle no posicional: acompanyen el jugador
	# sense patir atenuació per distància.
	_build_run_audio()
	_build_footstep_audio()
	_build_heartbeat()
	_build_muzzle_flash()
	if not GameState.damaged.is_connected(_on_player_damaged):
		GameState.damaged.connect(_on_player_damaged)
	if not GameState.health_changed.is_connected(_on_health_changed):
		GameState.health_changed.connect(_on_health_changed)
	_on_health_changed(GameState.health.current_hp(), GameState.health.max_hp())
	# Si canvia l'arma, la recàrrega en curs es cancel·la i el HUD rep l'estat
	# del carregador nou.
	if not GameState.equipment_changed.is_connected(_on_equipment_changed):
		GameState.equipment_changed.connect(_on_equipment_changed)
	# Llanterna de mà: un focus càlid des de la càmera per veure-hi en llocs
	# foscos. L'estat es desa a GameState perquè sobrevisqui als canvis d'escena.
	_build_flashlight()
	if not GameState.flashlight_changed.is_connected(_apply_flashlight):
		GameState.flashlight_changed.connect(_apply_flashlight)
	_apply_flashlight(GameState.flashlight_on)
	# El cos de primera persona no es veu mai des de dins, però podria tapar la
	# llanterna (la llum hi neix a prop). Li traiem l'ombra perquè no faci
	# artifacts ni taqui el feix.
	var body := get_node_or_null("BodyMesh")
	if body is GeometryInstance3D:
		(body as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Apliquem les opcions (FOV, sensibilitat, invertir eix) i ens subscribim
	# als canvis perquè les opcions fetes al menú s'apliquin en viu.
	_apply_settings()
	GameSettings.settings_changed.connect(_apply_settings)
	_sync_noclip_state()
	if not GameState.died.is_connected(die):
		GameState.died.connect(die)
	# Si l'escena s'obre amb el personatge mort, no se'n recupera el control: el
	# HUD hi mostra les opcions de mort.
	if GameState.is_dead():
		die()

func _process(_delta: float) -> void:
	_update_mission_triggers()

func _unhandled_input(event: InputEvent) -> void:
	if _dead:
		return
	# Amb una pantalla oberta (inventari), el jugador no controla el ratolí.
	if GameState.modal_open:
		return
	if _scope.handle_input(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("flashlight"):
		_toggle_flashlight()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("throw") and not _mounted:
		_try_throw()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("reload") and not _mounted:
		_try_reload()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if motion.axis == JOY_AXIS_RIGHT_X:
			_look_stick.x = motion.axis_value
		elif motion.axis == JOY_AXIS_RIGHT_Y:
			_look_stick.y = motion.axis_value
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := MOUSE_SENS * GameSettings.mouse_sensitivity
		if _aiming:
			sens *= _aim_sensitivity()
		rotation.y -= event.relative.x * sens
		var y_delta: float = event.relative.y
		if GameSettings.invert_y:
			y_delta = -y_delta
		head.rotation.x = clampf(
			head.rotation.x - y_delta * sens,
			deg_to_rad(-89.0),
			deg_to_rad(89.0)
		)
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("attack") and not _mounted and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_try_attack()

func _physics_process(delta: float) -> void:
	var noclip := _sync_noclip_state()
	if _dead:
		_reset_toggles()
		_look_stick = Vector2.ZERO
		_set_running(false)
		velocity = Vector3.ZERO
		return
	if _mounted:
		_update_gamepad_look(delta)
		GameState.stamina.tick(delta, false)
		velocity = Vector3.ZERO
		_reset_fall_tracking()
		return
	_was_on_floor = is_on_floor()
	_update_toggles()
	_update_stance(delta)
	_update_gamepad_look(delta)
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_update_reload(delta)
	_attack.update(delta)
	GameState.stamina.tick(delta, _blocking)
	_update_heavy_attack(delta)
	# Amb una pantalla oberta no ens movem (el personatge s'atura).
	if GameState.modal_open:
		_look_stick = Vector2.ZERO
		_set_running(false)
		if noclip:
			velocity = Vector3.ZERO
			_reset_fall_tracking()
			return
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED)
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		move_and_slide()
		# Obrir un menú a mig caure no estalvia el cop.
		if _climb_t > 0.0:
			_reset_fall_tracking()
		else:
			_update_fall_tracking()
		return
	_update_automatic_fire()
	if noclip:
		_process_noclip(delta)
		return
	var water := WaterLevel.depth(self, global_position)
	_swimming = water >= WaterLevel.SWIM_DEPTH - (SWIM_HOLD if _swimming else 0.0)
	if _climb_t > 0.0:
		# Durant una pujada suau controlem la vertical manualment: desactivem
		# gravetat i salt perquè no interfereixin amb la interpolació.
		velocity.y = 0.0
		_reset_fall_tracking()
	elif _swimming:
		velocity.y = WaterLevel.float_speed(water)
		_reset_fall_tracking()
	else:
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		elif Input.is_action_just_pressed("jump") and not _crouching:
			velocity.y = JUMP_VELOCITY
			if _footstep_audio != null:
				_footstep_audio.play_jump()

	var sprinting := not _crouching and Input.is_action_pressed("sprint")
	if GameSettings.sprint_toggle:
		sprinting = not _crouching and _sprint_toggled
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if sprinting and input_dir != Vector2.ZERO:
		sprinting = _pay_sprint(delta)
	var speed := _move_speed_value(sprinting) * WaterLevel.speed_factor(water)
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

	var push_speed := Vector2(velocity.x, velocity.z).length()

	move_and_slide()
	# El dany de caiguda es calcula en tocar terra; durant la pujada d'esglaons
	# no compta (el cos s'enlaira artificialment).
	if _climb_t > 0.0:
		_reset_fall_tracking()
	else:
		_update_fall_tracking()
	# El bucle de passos només sona mentre s'esprinta de veritat: a terra,
	# amb direcció i amb velocitat suficient. Si el jugador s'atura, cau o
	# queda bloquejat contra una paret, s'apaga suaument.
	var moved_speed := Vector2(velocity.x, velocity.z).length()
	var running_now := (
		sprinting
		and direction != Vector3.ZERO
		and is_on_floor()
		and moved_speed > RUN_MIN_SPEED
	)
	_set_running(running_now)
	if _viewmodel != null:
		_viewmodel.set_sprinting(running_now)
	if _footstep_audio != null:
		_footstep_audio.update_steps(
			delta, moved_speed, sprinting, _crouching, is_on_floor()
		)
		if not _was_on_floor and is_on_floor():
			_footstep_audio.play_landing()
	# Emputxar NPCs lleugerament en xocar-hi, per poder passar.
	if push_speed > 0.1:
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			var collider := col.get_collider()
			if collider is NPC and collider.has_method("apply_push"):
				var npc := collider as NPC
				var push_dir := npc.global_position - global_position
				push_dir.y = 0.0
				if push_dir.length() > 0.01:
					npc.apply_push(push_dir, push_speed)
	if (is_on_floor() or _swimming) and direction != Vector3.ZERO and _climb_t <= 0.0:
		var step := PlayerStep.height(self, direction, WaterLevel.CLIMB_OUT if _swimming else STEP_UP_HEIGHT)
		if step > 0.0:
			_start_climb(step)
	_update_step_climb(delta, direction != Vector3.ZERO)
	_head_bob(delta, direction)
	_update_shake(delta)


## Sincronitza la col·lisió amb la trampa de no clip: treu la màscara de
## col·lisions per travessar parets i deixa el cos quiet en activar-la.
func _sync_noclip_state() -> bool:
	var active := GameState.cheat_noclip
	if active == _noclip_active:
		return active
	_noclip_active = active
	collision_mask = 0 if active else _default_collision_mask
	if active:
		_climb_t = 0.0
		floor_snap_length = 0.0
		velocity = Vector3.ZERO
		_reset_fall_tracking()
	else:
		floor_snap_length = _default_floor_snap
	return active


## Vol lliure amb el no clip: WASD segueix la càmera, salt puja i ajupir-se
## baixa. Sense gravetat ni dany de caiguda.
func _process_noclip(delta: float) -> void:
	_reset_fall_tracking()
	_set_running(false)
	if _viewmodel != null:
		_viewmodel.set_sprinting(false)
	_update_shake(delta)
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var vertical := 0.0
	if Input.is_action_pressed("jump"):
		vertical += 1.0
	if Input.is_action_pressed("crouch"):
		vertical -= 1.0
	var cam_basis := camera.global_transform.basis if camera != null else global_transform.basis
	var direction := (
		cam_basis.x * input_dir.x
		+ cam_basis.z * input_dir.y
		+ Vector3.UP * vertical
	)
	velocity = Vector3.ZERO
	if direction.length_squared() > 0.0001:
		var sprinting := Input.is_action_pressed("sprint")
		if GameSettings.sprint_toggle:
			sprinting = _sprint_toggled
		var speed := CHEAT_NOCLIP_SPEED * (CHEAT_NOCLIP_SPRINT_FACTOR if sprinting else 1.0)
		if GameState.cheat_super_speed:
			speed = CHEAT_SUPER_SPEED
		velocity = direction.normalized() * speed
	global_position += velocity * delta


## Gasta resistència corrent. Fals si no en queda: toca caminar.
func _pay_sprint(delta: float) -> bool:
	if GameState.cheat_super_speed or GameState.cheat_invincible:
		return true
	if GameState.stamina.spend(Stamina.SPRINT_COST * delta) > 0.0:
		return true
	_sprint_toggled = false
	return false


## Velocitat horitzontal efectiva segons la postura, la trampa de super
## velocitat i la fase dels efectes de la Tiza.
func _move_speed_value(sprinting: bool) -> float:
	if GameState.cheat_super_speed:
		return CHEAT_SUPER_SPEED
	var speed := CROUCH_SPEED if _crouching else (
		SPRINT_SPEED if sprinting else WALK_SPEED
	)
	return speed * GameState.tiza_move_speed_multiplier()


## Temps entre atacs: la Tiza accelera només els cops cos a cos.
func _attack_cooldown_for(weapon: ItemDef) -> float:
	var cooldown := Combat.attack_cooldown(weapon)
	if Combat.is_melee(weapon):
		cooldown /= maxf(0.1, GameState.tiza_melee_speed_multiplier())
	return cooldown


## Resistència que costa un cop fort.
static func heavy_cost() -> float:
	return Stamina.HEAVY_COST \
		* (Talent.HEAVY_COST_MULT if GameState.has_talent(Talent.ALE_LLARG) else 1.0)


## Durada de la recàrrega d'una arma de foc, escurçada per la Tiza.
func _reload_duration_for(weapon: ItemDef) -> float:
	var time := weapon.reload_time / maxf(0.1, GameState.tiza_reload_speed_multiplier())
	if GameState.has_talent(Talent.MA_RAPIDA):
		time *= Talent.RELOAD_TIME_MULT
	return maxf(0.1, time)


## Comença una pujada suau: de la posició actual fins al cim de l'esglaó.
## Desactiva el *floor snap* mentre dura perquè no estiri el cos cap avall
## durant la interpolació.
func _start_climb(height: float) -> void:
	_climb_from_y = global_position.y
	_climb_to_y = global_position.y + height
	_climb_time = STEP_UP_TIME * maxf(height / STEP_UP_HEIGHT, STEP_UP_MIN_SHARE)
	_climb_t = _climb_time
	floor_snap_length = 0.0


## Avança la pujada suau amb una interpolació suavitzada (ease-in-out) i
## restaura el *floor snap* en acabar. Si el jugador s'atura a mitja pujada,
## es cancel·la i es deixa que la física el torni a posar a terra.
func _update_step_climb(delta: float, moving: bool) -> void:
	if _climb_t <= 0.0:
		return
	if not moving:
		_climb_t = 0.0
		floor_snap_length = _default_floor_snap
		return
	_climb_t -= delta
	if _climb_t <= 0.0:
		_climb_t = 0.0
		global_position.y = _climb_to_y
		floor_snap_length = _default_floor_snap
		return
	var t := 1.0 - _climb_t / _climb_time
	var eased := smoothstep(0.0, 1.0, t)
	global_position.y = lerpf(_climb_from_y, _climb_to_y, eased)


# --- Dany de caiguda ----------------------------------------------------------

## Mal base per una caiguda de `height` metres. Per sota de `FALL_SAFE_HEIGHT`
## no fa mal; a partir d'allà creix linealment amb l'alçada.
static func fall_damage_for_height(height: float) -> float:
	return maxf(0.0, height - FALL_SAFE_HEIGHT) * FALL_DAMAGE_PER_METER


## Actualitza el pic de caiguda mentre el jugador és a l'aire i aplica el mal
## corresponent en tornar a tocar terra. El dany és la diferència entre el punt
## més alt de la caiguda i l'alçada d'aterratge.
func _update_fall_tracking() -> void:
	if is_on_floor():
		if _fall_tracking:
			_fall_tracking = false
			var drop := _fall_peak_y - global_position.y
			_apply_fall_damage(fall_damage_for_height(drop))
		return
	if not _fall_tracking:
		_fall_tracking = true
		_fall_peak_y = global_position.y
	elif global_position.y > _fall_peak_y:
		_fall_peak_y = global_position.y


func _reset_fall_tracking() -> void:
	_fall_tracking = false
	_fall_peak_y = 0.0


## Aplica el mal de caiguda al jugador (no es pot bloquejar amb l'arma).
func _apply_fall_damage(amount: float) -> void:
	if amount <= 0.0 or _dead:
		return
	GameState.take_fall_damage(amount)


## Aplica les opcions que afecten la càmera (FOV). La sensibilitat i
## l'inversió de l'eix Y es llegeixen a cada esdeveniment de ratolí.
func _apply_settings() -> void:
	camera.fov = GameSettings.fov * (_aim_fov_factor() if _aiming else 1.0)


## Factor de zoom d'apuntar segons l'arma: les llançables (Quitapenas) fan un
## zoom més lleu que les armes de foc.
func _aim_fov_factor(weapon: ItemDef = null) -> float:
	if weapon == null:
		weapon = GameState.equipped_weapon()
	if weapon != null and weapon.throwable:
		return THROW_AIM_FOV_FACTOR
	return AIM_FOV_FACTOR


## Sensibilitat en apuntar: la de les opcions, reduïda segons els augments.
func _aim_sensitivity() -> float:
	return GameSettings.ads_sensitivity * _scope.sensitivity(GameSettings.fov * AIM_FOV_FACTOR)


## Llegeix l'opció mantenir/alternar: si el mode alternança està actiu, val
## l'estat commutat; si no, el botó ha d'estar premut.
static func _resolve_hold_toggle(held: bool, use_toggle: bool, toggled: bool) -> bool:
	return toggled if use_toggle else held


## Estat següent d'un mode mantenir/alternar. Amb alternança activa, cada
## pulsació commuta; si no, l'estat commutat sempre queda apagat.
static func _next_toggle_state(use_toggle: bool, just_pressed: bool, current: bool) -> bool:
	if not use_toggle:
		return false
	if just_pressed:
		return not current
	return current


## Actualitza els estats alternables quan es prem l'acció. Amb una pantalla
## oberta o mort, tots els modes alternables es reinicien.
func _update_toggles() -> void:
	var can_act := not _dead and not GameState.modal_open
	if not can_act:
		_reset_toggles()
		return
	_sprint_toggled = _next_toggle_state(
		GameSettings.sprint_toggle, Input.is_action_just_pressed("sprint"), _sprint_toggled
	)
	_crouch_toggled = _next_toggle_state(
		GameSettings.crouch_toggle, Input.is_action_just_pressed("crouch"), _crouch_toggled
	)
	_aim_toggled = _next_toggle_state(
		GameSettings.aim_toggle, Input.is_action_just_pressed("aim"), _aim_toggled
	)
	_block_toggled = _next_toggle_state(
		GameSettings.block_toggle, Input.is_action_just_pressed("block"), _block_toggled
	)


func _reset_toggles() -> void:
	_sprint_toggled = false
	_crouch_toggled = false
	_aim_toggled = false
	_block_toggled = false


## Gira la càmera amb la palanca dreta del comandament, amb la mateixa
## sensibilitat (i sensibilitat ADS) que el ratolí.
func _update_gamepad_look(delta: float) -> void:
	if _dead or GameState.modal_open or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var stick := Vector2(
		_apply_stick_deadzone(_look_stick.x),
		_apply_stick_deadzone(_look_stick.y)
	)
	if stick.length_squared() <= 0.0001:
		return
	var sens := GAMEPAD_LOOK_SENS * GameSettings.mouse_sensitivity
	if _aiming:
		sens *= _aim_sensitivity()
	rotation.y -= stick.x * sens * delta
	var y_delta := stick.y
	if GameSettings.invert_y:
		y_delta = -y_delta
	head.rotation.x = clampf(
		head.rotation.x - y_delta * sens * delta,
		deg_to_rad(-89.0),
		deg_to_rad(89.0)
	)


static func _apply_stick_deadzone(value: float) -> float:
	if absf(value) <= STICK_DEADZONE:
		return 0.0
	return signf(value) * (absf(value) - STICK_DEADZONE) / (1.0 - STICK_DEADZONE)


## Actualitza la postura del jugador: ajupit amb Ctrl i bloqueig amb el botó
## dret (només si porta una arma cos a cos). També interpola la càmera a
## l'altura dret/aixecat perquè el canvi no sigui un salt. Amb les opcions
## mantenir/alternar, el botó commuta l'estat en lloc d'haver-se de mantenir.
func _update_stance(delta: float) -> void:
	var can_act := not _dead and not GameState.modal_open
	var crouch_held := Input.is_action_pressed("crouch")
	_crouching = _crouch_body.apply(can_act and _resolve_hold_toggle(
		crouch_held, GameSettings.crouch_toggle, _crouch_toggled
	))
	if _crouching:
		_sprint_toggled = false

	var weapon := GameState.equipped_weapon()
	var melee := weapon != null and Combat.is_melee(weapon)
	if melee:
		_aim_toggled = false
	else:
		_block_toggled = false
	var block_held := Input.is_action_pressed("block")
	if GameState.stamina.exhausted:
		_block_toggled = false
	var wants_block := (
		can_act
		and not GameState.build_mode
		and not GameState.stamina.exhausted
		and weapon != null
		and melee
		and _resolve_hold_toggle(block_held, GameSettings.block_toggle, _block_toggled)
	)
	if wants_block != _blocking:
		_blocking = wants_block
		GameState.blocking = wants_block
		if _viewmodel != null:
			_viewmodel.set_blocking(wants_block)

	# El botó dret apunta amb les armes a distància: les de foc fan un zoom més
	# marcat i les llançables (Quitapenas) un de lleu. Les cos a cos bloquegen.
	var aim_held := Input.is_action_pressed("aim")
	var wants_aim := (
		can_act
		and not GameState.build_mode
		and weapon != null
		and not Combat.is_melee(weapon)
		and not _blocking
		and _resolve_hold_toggle(aim_held, GameSettings.aim_toggle, _aim_toggled)
	)
	if wants_aim != _aiming:
		_aiming = wants_aim
		if _viewmodel != null:
			_viewmodel.set_aiming(wants_aim)
	# La càmera s'acosta suaument al zoom d'apuntar i torna al FOV normal en
	# deixar anar el botó (o en desequipar l'arma).
	var target_fov := GameSettings.fov
	if _aiming:
		target_fov *= _aim_fov_factor(weapon)
		# Recarregant no es pot mirar per la mira.
		if not _reloading:
			target_fov = _scope.target_fov(weapon, target_fov)
	_scope.update(delta, weapon, _aiming and not _reloading)
	camera.fov = lerpf(camera.fov, target_fov, minf(1.0, delta * AIM_LERP))

	var target_head_y := _head_base_y - (CROUCH_CAMERA_DROP if _crouching else 0.0)
	head.position.y = lerpf(head.position.y, target_head_y, minf(1.0, delta * CROUCH_LERP))


## Cert mentre el jugador està ajupit. Els enemics i els NPC ho consulten per
## reduir el radi amb què el detecten.
func is_crouching() -> bool:
	return _crouching


## Cert mentre el jugador apunta amb una arma de foc.
func is_aiming() -> bool:
	return _aiming


func _head_bob(delta: float, direction: Vector3) -> void:
	if not GameSettings.bob_enabled():
		camera.position.y = lerpf(camera.position.y, _cam_base_y, minf(1.0, delta * 8.0))
		return
	if direction and is_on_floor():
		_bob_time += delta * BOB_FREQ
		camera.position.y = _cam_base_y + sin(_bob_time) * BOB_AMP
	else:
		camera.position.y = lerpf(camera.position.y, _cam_base_y, delta * 8.0)


## Tremolor de càmera amb trauma que decau. La intensitat global surt de les
## opcions (0 = desactivat).
func _update_shake(delta: float) -> void:
	_trauma = maxf(0.0, _trauma - delta * 1.9)
	var strength := GameSettings.shake_strength()
	if _trauma <= 0.0 or strength <= 0.0:
		camera.h_offset = lerpf(camera.h_offset, 0.0, minf(1.0, delta * 14.0))
		camera.v_offset = lerpf(camera.v_offset, 0.0, minf(1.0, delta * 14.0))
		return
	var shake := _trauma * _trauma * strength
	var t := float(Time.get_ticks_msec()) * 0.001
	camera.h_offset = sin(t * 47.0) * 0.032 * shake
	camera.v_offset = sin(t * 61.0 + 1.7) * 0.025 * shake


## Afegeix tremolor de càmera (0..1). Els cops i els trets hi sumen.
func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

# --- Passos de cursa ----------------------------------------------------------

## Crea el reproductor del bucle de passos. Comença en silenci; `_set_running`
## el posa en marxa només mentre el jugador esprinta.
func _build_run_audio() -> void:
	_run_audio = RunAudioScript.new()
	_run_audio.name = "RunAudio"
	add_child(_run_audio)


func _build_footstep_audio() -> void:
	_footstep_audio = FootstepAudioScript.new()
	_footstep_audio.name = "FootstepAudio"
	add_child(_footstep_audio)


func _build_heartbeat() -> void:
	_heartbeat = HeartbeatAudioScript.new()
	_heartbeat.name = "HeartbeatAudio"
	add_child(_heartbeat)


## Llum curta de boca de foc, penjada de la càmera. Només s'il·lumina el món;
## el model de l'arma viu en una capa exclosa.
func _build_muzzle_flash() -> void:
	_muzzle_flash = OmniLight3D.new()
	_muzzle_flash.name = "MuzzleFlash"
	_muzzle_flash.position = Vector3(0.28, -0.12, -0.58)
	_muzzle_flash.light_color = Color(1.0, 0.78, 0.45)
	_muzzle_flash.light_energy = 0.0
	_muzzle_flash.omni_range = 7.0
	_muzzle_flash.light_cull_mask = 0xFFFFFFFF & ~WeaponViewmodelScript.VIEWMODEL_LAYER_BIT
	_muzzle_flash.shadow_enabled = false
	camera.add_child(_muzzle_flash)


## Delega l'encesa i l'apagada del bucle al mòdul `RunAudio`, que gestiona els
## *fades* i evita reiniciar el so si l'estat no canvia.
func _set_running(on: bool) -> void:
	if _run_audio != null:
		_run_audio.set_running(on)

# --- Llanterna ----------------------------------------------------------------

## Crea el focus de la llanterna penjat de la càmera (apunta sempre on mira el
## jugador). Comença amagat; `_apply_flashlight` en decideix la visibilitat.
func _build_flashlight() -> void:
	var light := SpotLight3D.new()
	light.name = "Flashlight"
	light.position = FLASHLIGHT_OFFSET
	light.spot_range = FLASHLIGHT_RANGE
	light.spot_angle = FLASHLIGHT_ANGLE
	light.spot_angle_attenuation = FLASHLIGHT_ATTENUATION
	light.light_color = FLASHLIGHT_COLOR
	light.light_energy = FLASHLIGHT_ENERGY
	light.light_specular = 0.5
	# No il·luminem el model de l'arma en primera persona: la llum neix a tocar
	# de la càmera i el deixaria cremat. El món (capa 1) sí que s'il·lumina.
	light.light_cull_mask = 0xFFFFFFFF & ~WeaponViewmodelScript.VIEWMODEL_LAYER_BIT
	light.shadow_enabled = true
	light.shadow_blur = 1.5
	light.visible = false
	preload("res://scripts/light_projector_library.gd").apply(light, &"flashlight")
	camera.add_child(light)
	_flashlight = light


## Aplica l'estat de la llanterna al focus (l'emet `GameState`).
func _apply_flashlight(on: bool) -> void:
	if _flashlight != null:
		_flashlight.visible = on


## Commuta la llanterna. L'estat el mostra el HUD amb un indicador discret
## (sense missatges al centre de la pantalla).
func _toggle_flashlight() -> void:
	GameState.toggle_flashlight()

# --- Combat -------------------------------------------------------------------

## Amaga l'arma mentre les mans fan una altra cosa (construir) i la torna.
func set_viewmodel_visible(on: bool) -> void:
	if not on:
		_cancel_reload()
	if _viewmodel == null:
		return
	if on:
		_viewmodel.refresh()
	else:
		_viewmodel.visible = false


## Seu en una arma fixa o se n'aixeca. Qui l'asseu és qui li mou la posició.
func set_mounted(on: bool) -> void:
	_mounted = on
	velocity = Vector3.ZERO
	_reset_fall_tracking()
	if _dead:
		return
	_crouching = false
	_blocking = false
	_aiming = false
	_heavy_hold = -1.0
	_reset_toggles()
	_scope.reset()
	GameState.blocking = false
	_set_running(false)
	head.position.y = _head_base_y
	camera.fov = GameSettings.fov
	if _viewmodel != null:
		_viewmodel.set_blocking(false)
		_viewmodel.set_aiming(false)
	set_viewmodel_visible(not on)


func _try_attack() -> void:
	# Servint una arma fixa, l'atac és de l'arma fixa i mai no dispara l'equipada.
	if _mounted:
		return
	# Amb el bloqueig activat no s'ataca: cal deixar anar el botó dret.
	if _blocking or _reloading or GameState.build_mode:
		return
	if _attack_timer > 0.0:
		return
	var weapon := GameState.equipped_weapon()
	# Les armes llançables (Quitapenas) no fan un atac normal: es consumeixen i
	# es projecten contra l'objectiu.
	if weapon != null and weapon.throwable:
		_throw_weapon(weapon)
		return
	# Una arma amb la durabilitat esgotada no es pot fer servir: cal reparar-la
	# al banc de fabricació. Els punys no tenen durabilitat.
	if WeaponDurability.is_broken(weapon):
		_notify_broken_weapon()
		return
	# Les armes de foc gasten una bala del carregador a cada tret. Amb el
	# carregador buit no surt res: el HUD recorda que es recarrega amb [R].
	if weapon != null and weapon.has_magazine():
		if not GameState.consume_round(weapon):
			if GameState.spare_rounds(weapon) > 0:
				GameState.weapon_empty.emit()
			else:
				GameState.out_of_ammo.emit()
			return
	_attack_timer = _attack_cooldown_for(weapon)
	if _viewmodel != null:
		_viewmodel.play_attack(weapon)
	if _weapon_audio != null:
		_weapon_audio.play_attack(weapon)
	NoiseEvents.emit_from(self, NoiseEvents.radius_for(weapon))
	if weapon != null and not Combat.is_melee(weapon) and not weapon.throwable:
		_flash_muzzle()
		add_trauma(0.05)
	_perform_attack(weapon)
	# Mantenint el botó després del cop, se'n prepara un de fort.
	_heavy_hold = 0.0 if Combat.is_melee(weapon) else -1.0


## Armes automàtiques: continuen disparant mentre es manté el botó d'atac. El
## primer tret (i l'avís de carregador buit) el fa la pulsació normal.
func _update_automatic_fire() -> void:
	if _mounted or _attack_timer > 0.0 or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if not Input.is_action_pressed("attack"):
		return
	if keeps_firing(GameState.equipped_weapon()):
		_try_attack()


## Cert si l'arma ha de tornar a disparar sola amb el botó premut.
static func keeps_firing(weapon: ItemDef) -> bool:
	return weapon != null and weapon.automatic and not WeaponDurability.is_broken(weapon) \
		and GameState.rounds_in_magazine(weapon) > 0


## Cop fort: es carrega mantenint el botó d'atacar i surt sol quan és a punt.
func _update_heavy_attack(delta: float) -> void:
	if _heavy_hold < 0.0:
		return
	var weapon := GameState.equipped_weapon()
	if _mounted or not Input.is_action_pressed("attack") or GameState.modal_open or _blocking \
			or not Combat.is_melee(weapon) or WeaponDurability.is_broken(weapon):
		_heavy_hold = -1.0
		return
	_heavy_hold += delta
	if _heavy_hold < Combat.HEAVY_HOLD_TIME or _attack_timer > 0.0:
		return
	_heavy_hold = -1.0
	_heavy_attack(weapon)


func _heavy_attack(weapon: ItemDef) -> void:
	var cost := heavy_cost()
	if GameState.stamina.current < cost or GameState.stamina.spend(cost) <= 0.0:
		return
	_attack_timer = _attack_cooldown_for(weapon) * Combat.HEAVY_COOLDOWN_MULT
	if _viewmodel != null:
		_viewmodel.play_attack(weapon)
	if _weapon_audio != null:
		_weapon_audio.play_attack(weapon)
	NoiseEvents.emit_from(self, NoiseEvents.radius_for(weapon))
	add_trauma(0.1)
	_perform_attack(weapon, Combat.HEAVY_DAMAGE_MULT)


## Resol el cop o el tret (vegeu `PlayerAttack`) i en desgasta l'arma.
func _perform_attack(weapon: ItemDef, power_mult: float = 1.0) -> void:
	# Cada impacte desgasta l'arma equipada. Quan s'esgota, el proper atac
	# avisarà que cal reparar-la. El talent Manteniment en redueix el desgast.
	if _attack.perform(weapon, power_mult) and weapon != null and WeaponDurability.wear_on_hit(
		weapon, GameState.wear_talent_multiplier()
	) <= 0.0:
		_notify_broken_weapon()


## Flaix curt de la boca de foc. S'apaga sol perquè no quedi una llum fixa.
func _flash_muzzle() -> void:
	if _muzzle_flash == null:
		return
	if _muzzle_tween != null and _muzzle_tween.is_valid():
		_muzzle_tween.kill()
	_muzzle_flash.light_energy = 3.2
	_muzzle_tween = create_tween()
	_muzzle_tween.tween_property(_muzzle_flash, "light_energy", 0.0, 0.09)


func _on_player_damaged(_amount: float, _damage_type: StringName) -> void:
	add_trauma(0.32)
	var audio := _audio_director()
	if audio != null:
		audio.call("play_player_hurt")


func _on_health_changed(current: float, maximum: float) -> void:
	# Partida carregada o personatge nou sense canviar d'escena.
	if _dead and current > 0.0:
		revive()
		return
	if _heartbeat != null and maximum > 0.0:
		_heartbeat.set_health_ratio(current / maximum)


func _audio_director() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("AudioDirector")


# --- Carregador i recàrrega ([R]) ---------------------------------------------

## Comença a recarregar l'arma equipada si és una arma de foc amb el carregador
## a mitges. Mentre dura, no es pot disparar.
func _try_reload() -> void:
	if _dead or _mounted or _blocking or _reloading or GameState.modal_open:
		return
	var weapon := GameState.equipped_weapon()
	if weapon == null or not weapon.has_magazine():
		return
	if GameState.missing_rounds(weapon) <= 0:
		return
	# Sense bales a la motxilla no hi ha recàrrega: el HUD ho avisa.
	if GameState.spare_rounds(weapon) <= 0:
		GameState.out_of_ammo.emit()
		return
	_start_reload(weapon)


func _start_reload(weapon: ItemDef) -> void:
	_reloading = true
	_reload_weapon_id = weapon.id
	var duration := _reload_duration_for(weapon)
	_reload_timer = duration
	if _weapon_audio != null:
		_weapon_audio.play_reload(weapon)
	if _viewmodel != null:
		_viewmodel.play_reload(duration)
	GameState.reload_changed.emit(true)


## Avança el temporitzador de recàrrega. En arribar a zero, hi passa les
## bales de la motxilla.
func _update_reload(delta: float) -> void:
	if not _reloading:
		return
	# Amb un menú obert no es recarrega: la recàrrega s'atura on era.
	if _viewmodel != null:
		_viewmodel.set_reload_paused(GameState.modal_open)
	if GameState.modal_open:
		return
	_reload_timer = maxf(0.0, _reload_timer - delta)
	if _reload_timer > 0.0:
		return
	_finish_reload()


func _finish_reload() -> void:
	_reloading = false
	_reload_timer = 0.0
	var weapon := ItemDB.by_id(_reload_weapon_id)
	_reload_weapon_id = &""
	if weapon != null:
		GameState.reload_from_inventory(weapon)
		if _weapon_audio != null:
			_weapon_audio.stop_reload(weapon)
	GameState.reload_changed.emit(false)


## Cancel·la una recàrrega en curs (canvi d'arma, mort...). No omple res.
func _cancel_reload() -> void:
	if not _reloading:
		return
	_reloading = false
	_reload_timer = 0.0
	var weapon := ItemDB.by_id(_reload_weapon_id)
	if _weapon_audio != null:
		_weapon_audio.stop_reload(weapon)
	if _viewmodel != null:
		_viewmodel.cancel_reload()
	_reload_weapon_id = &""
	GameState.reload_changed.emit(false)


func _on_equipment_changed(slot: StringName, _id: StringName) -> void:
	if slot == GameState.SLOT_WEAPON:
		_cancel_reload()
		if _mounted and _viewmodel != null:
			# Canviar d'arma amb la metralladora a les mans no ha de treure-la de la vista.
			_viewmodel.visible = false


# --- Quitapenas (arma llançable, [G]) ----------------------------------------

## Llança una Quitapenas: la de la mà si n'hi ha una d'equipada o, si no, la
## primera que hi hagi a l'inventari. El llançament consumeix una unitat.
func _try_throw() -> void:
	if _dead or _mounted or _blocking or _reloading or GameState.modal_open:
		return
	if _attack_timer > 0.0:
		return
	var weapon := GameState.equipped_weapon()
	if weapon == null or not weapon.throwable:
		weapon = Quitapenas.find_in_inventory()
	if weapon == null:
		return
	_throw_weapon(weapon)


## Consumeix l'objecte després del gest de llançament i crea el projectil.
func _throw_weapon(weapon: ItemDef) -> void:
	if weapon == null or not GameState.inventory.has_item(weapon.id):
		return
	_attack_timer = Combat.attack_cooldown(weapon)
	if _weapon_audio != null:
		_weapon_audio.play_attack(weapon)
	var animate := GameState.is_equipped(weapon) and _viewmodel != null
	if animate:
		_viewmodel.play_throw(weapon)
		# Deixem que el gest es vegi abans que l'objecte surti de la mà.
		await get_tree().create_timer(Quitapenas.THROW_ANIM_TIME).timeout
		if _dead or GameState.modal_open:
			return
	if Quitapenas.take_from_inventory() == null:
		return
	_spawn_quitapenas_projectile(weapon)


## Crea el projectil visible. Si el raig de mira encerta un enemic, el projectil
## el persegueix i s'hi clava; si no, vola fins al punt d'impacte i rebota.
func _spawn_quitapenas_projectile(weapon: ItemDef) -> void:
	var parent := _loot_parent()
	if parent == null:
		return
	var space := get_world_3d().direct_space_state
	var from := camera.global_position
	var dir := -camera.global_transform.basis.z
	var to := from + dir * Quitapenas.THROW_RANGE
	var query := PhysicsRayQueryParameters3D.create(from, to, 1 | 2)
	var exclude: Array[RID] = [get_rid()]
	if is_inside_tree():
		for node in get_tree().get_nodes_in_group("companions"):
			if node is CollisionObject3D:
				exclude.append((node as CollisionObject3D).get_rid())
	query.exclude = exclude
	var hit := space.intersect_ray(query)
	var aim_point: Vector3 = to
	var target_enemy: Node3D = null
	if not hit.is_empty():
		aim_point = hit.get("position", to)
		var collider = hit.get("collider")
		if collider is Node3D and _is_stickable(collider):
			target_enemy = collider as Node3D
	var projectile := QuitapenasProjectileScript.new()
	parent.add_child(projectile)
	projectile.global_position = camera.global_position + dir * 0.55
	projectile.launch(self, target_enemy, aim_point, Quitapenas.roll_impact(), weapon)


## Cert si el cos impactat pot quedar-se la Quitapenas clavada.
func _is_stickable(collider) -> bool:
	return (
		collider != null
		and collider.has_method("stick_quitapenas")
		and collider.has_method("take_damage")
		and (not collider.has_method("is_dead") or not bool(collider.call("is_dead")))
	)


## Node on viure els projectils i els objectes generats en temps d'execució.
func _loot_parent() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.current_scene if tree.current_scene != null else tree.root


## Avisa el jugador que l'arma s'ha trencat i cal reparar-la al banc. El HUD
## escolta el senyal i mostra el missatge sense que el controlador conegui la
## interfície.
func _notify_broken_weapon() -> void:
	GameState.weapon_broken.emit()

# --- Missió: triggers de planta i brot del virus ------------------------------

func _update_mission_triggers() -> void:
	# Aquests esdeveniments (avís d'escala, planta superior i brot del virus)
	# són exclusius de la missió d'introducció de la mansió. El mateix
	# controlador viu a l'Ajuntament i a la resta del joc principal: allà el
	# flag `parlar_amb_alcalde` (que DialogueManager tradueix a l'àlies
	# `talked_president`) no ha de disparar cap brot ni matar els NPC de la zona.
	if not GameState.first_mission:
		return
	var tree := get_tree()
	if tree == null:
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		return
	# Avís del Convidat Nerviós la primera vegada que puja les escales: un
	# subtítol curt que fa d'avançament del que passarà al banquet.
	if not _climb_warning_shown and GameState.first_mission and _on_stairs():
		_climb_warning_shown = true
		var hud := tree.get_first_node_in_group("hud")
		if hud != null and hud.has_method("show_subtitle"):
			hud.show_subtitle(
				"Convidat Nerviós",
				"Puja, si vols... però no baixis quan comenci. Alguna cosa va malament aquí dins.",
				5.5
			)
	# Marca que el jugador ha pujat a la planta superior.
	if global_position.y > 6.5:
		if not bool(dm.get_flag("reached_second_floor", false)):
			dm.set_flag("reached_second_floor", true)
	# Brot del virus: en tornar a la planta baixa després de parlar amb el President.
	if bool(dm.get_flag("talked_president", false)) and not bool(dm.get_flag("virus_outbreak", false)):
		if global_position.y < 3.0:
			dm.set_flag("virus_outbreak", true)
			_trigger_virus_outbreak(tree)

## Cert si el jugador és a l'escala que puja de la planta baixa a la primera.
func _on_stairs() -> bool:
	var p := global_position
	return p.y > 2.5 and p.y < 7.0 and p.x > -6.0 and p.x < 6.0 and p.z > -9.0 and p.z < 3.0


func _trigger_virus_outbreak(tree: SceneTree) -> void:	# Delega la seqüència del col·lapse al director del brot: mort del Convidat
	# Nerviós, pànic, subtítols i morts en cadena fins al jugador.
	var director := tree.get_first_node_in_group("outbreak_director")
	if director != null and director.has_method("start"):
		director.start()
		return
	# Fallback sense director: almenys els NPC cauen.
	for n in tree.get_nodes_in_group("npcs"):
		if is_instance_valid(n) and n.has_method("die"):
			n.die()


## Mort del jugador, sigui quina sigui la causa: congela el control i fa caure
## la vista a terra. Es crida sola quan la salut arriba a zero.
func die() -> void:
	if _dead:
		return
	_dead = true
	_reset_fall_tracking()
	_crouching = false
	_blocking = false
	_aiming = false
	_reset_toggles()
	_look_stick = Vector2.ZERO
	_scope.reset()
	GameState.blocking = false
	_set_running(false)
	if _footstep_audio != null:
		_footstep_audio.update_steps(0.0, 0.0, false, false, false)
	if _heartbeat != null:
		_heartbeat.set_health_ratio(1.0)
	_trauma = 0.0
	camera.h_offset = 0.0
	camera.v_offset = 0.0
	camera.fov = GameSettings.fov
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _viewmodel != null:
		_viewmodel.set_blocking(false)
		_viewmodel.set_aiming(false)
		_viewmodel.visible = false
	if _flashlight != null:
		_flashlight.visible = false
	if _death_tween:
		_death_tween.kill()
	_death_tween = create_tween()
	_death_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_death_tween.tween_property(head, "rotation:x", deg_to_rad(70.0), 1.4)
	_death_tween.parallel().tween_property(head, "position:y", 0.35, 1.4)


## Reincorpora el jugador després de crear el personatge nou: atura
## l'animació de mort, torna la vista al seu lloc i recupera el control.
func revive() -> void:
	_dead = false
	_mounted = false
	_reset_fall_tracking()
	_crouching = false
	_blocking = false
	_aiming = false
	_reset_toggles()
	_look_stick = Vector2.ZERO
	GameState.blocking = false
	_set_running(false)
	if _heartbeat != null:
		_on_health_changed(GameState.health.current_hp(), GameState.health.max_hp())
	_trauma = 0.0
	camera.h_offset = 0.0
	camera.v_offset = 0.0
	camera.fov = GameSettings.fov
	if _death_tween:
		_death_tween.kill()
		_death_tween = null
	head.rotation.x = 0.0
	_attack.reset()
	GameState.stamina.reset()
	_heavy_hold = -1.0
	head.position.y = _head_base_y
	camera.position.y = _cam_base_y
	velocity = Vector3.ZERO
	_bob_time = 0.0
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if _viewmodel != null:
		_viewmodel.set_blocking(false)
		_viewmodel.refresh()
	_apply_flashlight(GameState.flashlight_on)
