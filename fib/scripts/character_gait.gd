extends RefCounted
## Marxa dels personatges: fa que la gambada s'adigui amb la velocitat real i
## n'afegeix les variants que els clips no tenen (córrer, recular, caminar de
## costat, girar-se sense moure's del lloc, ajupit i ferit).
##
## Les trajectòries dels peus de caminar surten del clip `Walk`, escalades a la
## velocitat i girades cap on es mou. Les de córrer són aquí. Tot acaba en un
## lloc per a cada turmell, i `CharacterMotion` hi doblega les cames.

## Metres per cicle del clip `Walk` per cada metre de cama. El clip està animat
## per a uns 2,4 m/s: reproduït més lent sense escurçar la gambada, rellisca.
const CLIP_TRAVEL := 2.9
const CLIP_LENGTH := 1.0333
## Moment del clip en què el peu esquerre toca a terra (fracció del cicle).
const CLIP_LEFT_STRIKE := 0.30
## Segons per cicle caminant (a poc a poc i de pressa) i corrent.
const WALK_CYCLE_SLOW := 1.28
const WALK_CYCLE_FAST := 0.92
const RUN_CYCLE_SLOW := 0.74
const RUN_CYCLE_FAST := 0.60
## Velocitats entre les quals es passa de caminar a córrer.
const RUN_START := 2.3
const RUN_FULL := 3.3
## Part del cicle de cursa amb el peu a terra.
const RUN_DUTY := 0.32
## Separació de cada peu respecte de l'eix del cos, caminant i corrent.
const WALK_WIDTH := 0.095
const RUN_WIDTH := 0.065
## Anant de costat els peus s'han d'obrir, o les cames es creuarien.
const SIDE_WIDTH := 0.20
const SIDE_DEPTH := 0.05
## Amb quina rapidesa es nota un canvi de velocitat (m/s per segon).
const SPEED_RESPONSE := 11.0
## Velocitat de gir (rad/s) a partir de la qual, aturat, ha de moure els peus.
const TURN_START := 0.7
const TURN_FULL := 2.2
const TURN_STEP_RATE := 1.9
const TURN_LIFT := 0.075
## Vol del peu corrent: moment, recorregut, alçada i inclinació de la punta.
const SWING_T: Array[float] = [0.0, 0.20, 0.42, 0.66, 0.86, 1.0]
const SWING_Z: Array[float] = [-0.58, -0.66, -0.20, 0.34, 0.52, 0.42]
const SWING_Y: Array[float] = [0.13, 0.36, 0.40, 0.27, 0.11, 0.0]
const SWING_PITCH: Array[float] = [0.75, 1.30, 1.05, 0.30, -0.15, -0.10]
## Braceig corrent (radians): centre i amplada del vaivé, obertura i colze plegat.
const RUN_ARM_BACK := 0.22
const RUN_ARM_SWING := 0.84
const RUN_ARM_OPEN := 0.08
const RUN_ELBOW := 1.36

## Velocitat que es veu, en espai de l'esquelet (+Z endavant).
var velocity := Vector3.ZERO
## 0 caminant, 1 corrent.
var run := 0.0
## 0 aturat, 1 en marxa.
var moving := 0.0
## 0 quiet, 1 girant-se sense moure's del lloc.
var turning := 0.0
## 0 sa, 1 coix.
var wounded := 0.0
## Fase del cicle [0..1); 0 és quan el peu esquerre toca a terra.
var phase := 0.0
## Direcció de la gambada i si es fa cap enrere.
var heading := 0.0
var backwards := false
var _turn_phase := 0.0
var _wanted := Vector3.ZERO
var _yaw_rate := 0.0
var _acceleration := Vector3.ZERO


## Velocitat real de l'actor i de gir, en espai de l'esquelet.
func drive(local_velocity: Vector3, yaw_rate: float) -> void:
	_wanted = Vector3(local_velocity.x, 0.0, local_velocity.z)
	_yaw_rate = yaw_rate


func advance(delta: float) -> void:
	var before := velocity
	velocity = velocity.move_toward(_wanted, SPEED_RESPONSE * delta)
	_acceleration = _acceleration.lerp((velocity - before) / delta, minf(1.0, delta * 8.0))
	var speed := velocity.length()
	run = move_toward(run, smoothstep(RUN_START, RUN_FULL, speed), delta * 4.5)
	moving = smoothstep(0.05, 0.55, speed)
	var wants_turn := smoothstep(TURN_START, TURN_FULL, absf(_yaw_rate)) * (1.0 - moving)
	turning = move_toward(turning, wants_turn, delta * 6.0)
	_turn_phase = fposmod(_turn_phase + delta * TURN_STEP_RATE, 1.0)
	if speed > 0.1:
		_aim_stride(atan2(velocity.x, velocity.z), delta)


## Tria si camina endavant o enrere i cap a on van les passes. Entre 100 i 115
## graus no canvia: si no, vorejant algú aniria saltant d'una a l'altra.
func _aim_stride(angle: float, delta: float) -> void:
	var limit := deg_to_rad(100.0 if backwards else 115.0)
	var back := absf(angle) > limit
	var target := wrapf(angle + PI, -PI, PI) if back else angle
	if back != backwards:
		backwards = back
		heading = target
	heading = lerp_angle(heading, target, minf(1.0, delta * 9.0))


func speed() -> float:
	return velocity.length()


## Segons que dura un cicle (dues passes) a la velocitat actual.
func cycle_time() -> float:
	var v := speed()
	var walk := lerpf(WALK_CYCLE_SLOW, WALK_CYCLE_FAST, clampf((v - 0.5) / 1.9, 0.0, 1.0))
	var sprint := lerpf(RUN_CYCLE_SLOW, RUN_CYCLE_FAST, clampf((v - 2.6) / 3.0, 0.0, 1.0))
	return lerpf(walk, sprint, run) * (1.0 + 0.12 * wounded)


## Ritme a què s'ha de reproduir el clip `Walk` (negatiu reculant).
func clip_rate() -> float:
	return CLIP_LENGTH / cycle_time() * (-1.0 if backwards else 1.0)


func sync_clip(position_ratio: float) -> void:
	phase = fposmod(position_ratio - CLIP_LEFT_STRIKE, 1.0)


func _foot_phase(left: bool) -> float:
	return phase if left else fposmod(phase + 0.5, 1.0)


## Mida de la gambada respecte de la del clip.
func stride_scale(leg: float) -> float:
	return clampf(speed() * cycle_time() / (CLIP_TRAVEL * leg), 0.0, 1.25)


func stride_direction() -> Vector3:
	return Vector3(sin(heading), 0.0, cos(heading))


## Gir del maluc i dels peus cap on va, quan no va de dret.
func hip_yaw() -> float:
	return clampf(heading * 0.55, -0.75, 0.75) * moving


## On ha d'anar el turmell. `clip_foot` és el del clip, `rest` el d'estar dret,
## i `leg` la llargada de la cama. Torna [posició, inclinació de la punta, pes
## de la rotació del clip].
func foot_target(left: bool, clip_foot: Vector3, rest: Vector3, leg: float) -> Array:
	var side := 1.0 if left else -1.0
	var limb := leg / 0.87
	var ahead := stride_direction()
	var stride := stride_scale(leg)
	# El costat dolent fa passes curtes i gairebé no s'aixeca.
	if left and wounded > 0.0:
		stride *= 1.0 - 0.45 * wounded
	var lift := maxf(0.0, clip_foot.y - rest.y) * lerpf(0.45, 1.0, clampf(stride, 0.0, 1.0))
	var sideways := absf(sin(heading))
	var walk := Vector3(side * lerpf(WALK_WIDTH, SIDE_WIDTH, sideways) * limb, rest.y + lift,
		side * SIDE_DEPTH * sideways) \
		+ ahead * (clip_foot.z * stride)
	var pitch := 0.0
	var clip_weight := lerpf(0.45, 1.0, clampf(stride, 0.0, 1.0)) * moving
	var step := walk
	if run > 0.001:
		var fast := _run_foot(_foot_phase(left), leg)
		var sprint := Vector3(side * RUN_WIDTH * limb, rest.y + fast.y, 0.0) + ahead * fast.x
		step = walk.lerp(sprint, run)
		pitch = fast.z * run
		clip_weight *= 1.0 - run
	var out := rest.lerp(step, moving)
	if turning > 0.001:
		var wave := sin(_turn_phase * TAU) * side
		out.y += maxf(0.0, wave) * TURN_LIFT * limb * turning
		pitch += maxf(0.0, wave) * 0.35 * turning
	return [out, pitch, clip_weight]


## Trajectòria del turmell corrent: (endavant, amunt, inclinació de la punta).
func _run_foot(t: float, leg: float) -> Vector3:
	var limb := leg / 0.87
	var contact := minf(speed() * cycle_time() * RUN_DUTY, leg * 1.15)
	if backwards:
		t = 1.0 - t
	if t < RUN_DUTY:
		var k := t / RUN_DUTY
		var push := smoothstep(0.5, 1.0, k)
		return Vector3(lerpf(0.42, -0.58, k) * contact, 0.13 * push * limb,
			lerpf(-0.10, 0.75, push))
	var s := (t - RUN_DUTY) / (1.0 - RUN_DUTY)
	return Vector3(_curve(SWING_Z, s) * contact, _curve(SWING_Y, s) * limb,
		_curve(SWING_PITCH, s))


static func _curve(values: Array[float], t: float) -> float:
	var i := 0
	while i < SWING_T.size() - 2 and t > SWING_T[i + 1]:
		i += 1
	var k := (t - SWING_T[i]) / (SWING_T[i + 1] - SWING_T[i])
	return cubic_interpolate(values[i], values[i + 1], values[maxi(i - 1, 0)],
		values[mini(i + 2, values.size() - 1)], clampf(k, 0.0, 1.0))


## Desplaçament de la pelvis: rebot de la cursa i coixesa.
func pelvis_offset(leg: float) -> Vector3:
	var out := Vector3.ZERO
	var bounce := -cos((phase - RUN_DUTY * 0.5) * 2.0 * TAU)
	out.y += (-0.055 + 0.035 * bounce) * run * leg / 0.87
	# Caminant a poc a poc cal abaixar una mica el maluc perquè el genoll cedeixi.
	out.y -= 0.018 * moving * (1.0 - run)
	if wounded > 0.0 and moving > 0.0:
		var limp := maxf(0.0, cos((_foot_phase(true) - 0.22) * TAU))
		out.y -= 0.055 * limp * wounded * moving
	return out


## Balanceig del maluc en l'eix vertical, oposat al de les espatlles.
func pelvis_swing() -> float:
	return -cos(phase * TAU) * 0.15 * run


## Inclinació del tronc com a vector: cap on s'inclina i quants radians.
func lean() -> Vector3:
	var out := velocity.normalized() * (0.17 * run) if speed() > 0.1 else Vector3.ZERO
	out += _acceleration.limit_length(9.0) * 0.016
	# En un revolt el cos cau cap a dins (+X és l'esquerra del personatge).
	out.x += clampf(_yaw_rate * speed() * 0.022, -0.16, 0.16)
	return out


## Braços de cursa, com a girs absoluts respecte de la postura de repòs. Els
## colzes van una mica oberts: enganxats al cos, les mans s'ajunten al pit.
func add_run_arms(d: Dictionary) -> void:
	var swing := cos(phase * TAU)
	for side: String in ["_r", "_l"]:
		var s := swing if side == "_r" else -swing
		var out := 1.0 if side == "_r" else -1.0
		var shoulder := RUN_ARM_BACK - RUN_ARM_SWING * s
		d["upperarm" + side] = Quaternion(Vector3.RIGHT, shoulder) \
			* Quaternion(Vector3.BACK, -RUN_ARM_OPEN * out)
		var elbow := Quaternion(Vector3.UP, 0.26 * out * maxf(s, 0.0)) \
			* Quaternion(Vector3.RIGHT, shoulder - RUN_ELBOW - 0.22 * s)
		d["lowerarm" + side] = elbow
		d["hand" + side] = elbow
