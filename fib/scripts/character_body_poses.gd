extends RefCounted
## Poses de cos sencer de `CharacterAnimator`: apuntar, guàrdia, vida
## quotidiana, reacció a un cop i mort. Cada funció omple `d` amb el gir de cada
## os respecte del repòs, en espai de l'esquelet (el personatge mira cap a +Z i
## +X és la seva esquerra).

const X_AXIS := Vector3.RIGHT
const Y_AXIS := Vector3.UP
const Z_AXIS := Vector3.BACK

# Cicle de la postura de treball: cada volta fa una pausa curta per aixecar el
# cap i mirar el client abans de tornar a les mans.
const WORK_CYCLE := 7.5
const WORK_PAUSE_START := 4.8
const WORK_PAUSE_FULL := 5.3
const WORK_PAUSE_END := 6.3
## Inclinació de les cames assegut, amb els peus una mica endavant (radians).
const SIT_CALF_ANGLE := -0.06
## Cames recollides enrere amb els talons aixecats (bancs amb reclinatori).
const TUCKED_CALF_ANGLE := 0.44
const TUCKED_FOOT_ANGLE := 0.40


static func _turn(deltas: Dictionary, bone: String, axis: Vector3, angle: float) -> void:
	if absf(angle) < 0.0001:
		return
	var q := Quaternion(axis, angle)
	var prev: Quaternion = deltas.get(bone, Quaternion.IDENTITY)
	deltas[bone] = q * prev


static func pulse(t: float, start: float, peak: float, end: float) -> float:
	if t <= start or t >= end:
		return 0.0
	if t < peak:
		return smoothstep(start, peak, t)
	return 1.0 - smoothstep(peak, end, t)


static func aim(d: Dictionary) -> void:
	# Tronc lleugerament girat perquè l'espatlla dreta quedi endavant.
	_turn(d, "spine_01", X_AXIS, 0.04)
	_turn(d, "spine_02", X_AXIS, 0.04)
	_turn(d, "spine_02", Y_AXIS, -0.12)
	_turn(d, "spine_03", X_AXIS, 0.02)
	_turn(d, "neck_01", Y_AXIS, 0.06)
	_turn(d, "head", X_AXIS, 0.03)
	_turn(d, "head", Y_AXIS, 0.10)
	# Braç dret estès cap endavant (el canó segueix el +Y local de la mà).
	_turn(d, "upperarm_r", Z_AXIS, 0.45)
	_turn(d, "upperarm_r", X_AXIS, -1.48)
	_turn(d, "lowerarm_r", X_AXIS, -0.95)
	_turn(d, "hand_r", X_AXIS, -0.85)
	# Braç esquerre relaxat i una mica plegat a la cintura, sense creuar-se
	# davant del pit ni tapar la línia de tir.
	_turn(d, "upperarm_l", X_AXIS, -0.20)
	_turn(d, "upperarm_l", Z_AXIS, -0.10)
	_turn(d, "lowerarm_l", X_AXIS, -0.55)
	_turn(d, "hand_l", X_AXIS, -0.20)


static func guard(d: Dictionary, armed: bool) -> void:
	_turn(d, "spine_01", X_AXIS, 0.07)
	_turn(d, "spine_02", X_AXIS, 0.04)
	_turn(d, "head", X_AXIS, 0.03)
	if armed:
		# Arma a la mà dreta, a punt per brandar; esquerra de guarda.
		_turn(d, "spine_02", Y_AXIS, -0.10)
		_turn(d, "upperarm_r", Z_AXIS, 0.30)
		_turn(d, "upperarm_r", X_AXIS, -0.30)
		_turn(d, "lowerarm_r", X_AXIS, -2.00)
		_turn(d, "hand_r", X_AXIS, -2.00)
		_turn(d, "upperarm_l", Z_AXIS, -0.40)
		_turn(d, "upperarm_l", X_AXIS, -0.35)
		_turn(d, "lowerarm_l", X_AXIS, -1.95)
		_turn(d, "hand_l", X_AXIS, -1.95)
	else:
		# Punys: guarda de boxa amb els colzes avall i els punys a l'alçada
		# de la cara. El canell acompanya el colze perquè el puny quedi recte.
		_turn(d, "upperarm_r", Z_AXIS, 0.40)
		_turn(d, "upperarm_r", X_AXIS, -0.30)
		_turn(d, "lowerarm_r", X_AXIS, -2.15)
		_turn(d, "hand_r", X_AXIS, -2.15)
		_turn(d, "upperarm_l", Z_AXIS, -0.40)
		_turn(d, "upperarm_l", X_AXIS, -0.30)
		_turn(d, "lowerarm_l", X_AXIS, -2.15)
		_turn(d, "hand_l", X_AXIS, -2.15)


static func work(d: Dictionary, tm: float) -> void:
	# Cicle de feina amb una pausa breu per aixecar el cap i mirar el client.
	# Les mans treballen a l'alçada de la cintura, prop del cos, amb els colzes
	# plegats i tancats; la dreta fa el gest principal i l'esquerra subjecta.
	var cycle := fposmod(tm, WORK_CYCLE)
	var pause := smoothstep(WORK_PAUSE_START, WORK_PAUSE_FULL, cycle) \
		* (1.0 - smoothstep(WORK_PAUSE_END, WORK_CYCLE - 0.2, cycle))
	var busy := 1.0 - pause
	var breath := sin(tm * 1.4)
	# Cames obertes i genolls una mica flexionats per acompanyar el tors.
	_turn(d, "thigh_l", X_AXIS, -0.12)
	_turn(d, "thigh_r", X_AXIS, -0.10)
	_turn(d, "thigh_l", Z_AXIS, 0.07)
	_turn(d, "thigh_r", Z_AXIS, -0.07)
	_turn(d, "calf_l", X_AXIS, 0.18)
	_turn(d, "calf_r", X_AXIS, 0.16)
	# Tors inclinat sobre la feina, amb respiració i un balanceig molt suau.
	_turn(d, "spine_01", X_AXIS, 0.14 + breath * 0.02 - pause * 0.06)
	_turn(d, "spine_01", Z_AXIS, sin(tm * 0.8) * 0.015)
	_turn(d, "spine_02", X_AXIS, 0.12 + breath * 0.015 - pause * 0.07)
	_turn(d, "spine_02", Y_AXIS, sin(tm * 1.2) * 0.04 * busy)
	# El cap mira avall cap a les mans; a la pausa s'aixeca i mira endavant.
	_turn(d, "neck_01", X_AXIS, lerpf(0.20, -0.02, pause))
	_turn(d, "head", X_AXIS, lerpf(0.40 + sin(tm * 1.3) * 0.04, -0.06, pause))
	_turn(d, "head", Y_AXIS, lerpf(sin(tm * 0.7) * 0.06, sin(tm * 0.9) * 0.20, pause))
	var work_r := sin(tm * 2.6) * busy
	var work_l := sin(tm * 2.6 + 1.1) * busy
	var detail := sin(tm * 5.2) * busy
	# Braç dret: el que treballa més, amb el colze una mica obert i l'avantbraç
	# creuat cap al centre perquè les dues mans treballin juntes davant del cos.
	_turn(d, "upperarm_r", Z_AXIS, -0.10)
	_turn(d, "upperarm_r", X_AXIS, -0.18 + work_r * 0.05 + breath * 0.02)
	_turn(d, "lowerarm_r", X_AXIS, -1.12 + work_r * 0.16 + detail * 0.03)
	_turn(d, "lowerarm_r", Z_AXIS, 0.15 + work_l * 0.05)
	_turn(d, "lowerarm_r", Y_AXIS, 0.61 + work_l * 0.06)
	_turn(d, "hand_r", X_AXIS, -1.04 + work_r * 0.14 + detail * 0.06)
	_turn(d, "hand_r", Z_AXIS, 0.15 + work_l * 0.05)
	_turn(d, "hand_r", Y_AXIS, 0.68 + work_r * 0.05)
	# Braç esquerre: subjecta la peça o el drap amb un moviment més curt.
	_turn(d, "upperarm_l", Z_AXIS, 0.12)
	_turn(d, "upperarm_l", X_AXIS, -0.16 + work_l * 0.04 + breath * 0.02)
	_turn(d, "lowerarm_l", X_AXIS, -1.02 + work_l * 0.08 - detail * 0.02)
	_turn(d, "lowerarm_l", Z_AXIS, -0.15 + work_r * 0.04)
	_turn(d, "lowerarm_l", Y_AXIS, -0.51 + work_r * 0.04)
	_turn(d, "hand_l", X_AXIS, -0.94 + work_l * 0.08 - detail * 0.04)
	_turn(d, "hand_l", Z_AXIS, -0.15 + work_r * 0.03)
	_turn(d, "hand_l", Y_AXIS, -0.58 - work_r * 0.04)


static func sit(d: Dictionary, tm: float, tuck_legs: bool) -> void:
	# Assegut: cuixes horitzontals endavant, cames caient i tors una mica
	# enrere recolzat al respatller. El propietari baixa el model amb
	# `pose_vertical_offset()` perquè el maluc quedi a l'alçada del seient.
	_turn(d, "thigh_l", X_AXIS, -1.42)
	_turn(d, "thigh_r", X_AXIS, -1.42)
	_turn(d, "thigh_l", Z_AXIS, 0.06)
	_turn(d, "thigh_r", Z_AXIS, -0.06)
	# Cada gir és respecte de la postura de repòs, no de l'os pare: per deixar
	# caure les cames verticals n'hi ha prou amb un angle petit.
	var calf := TUCKED_CALF_ANGLE if tuck_legs else SIT_CALF_ANGLE
	var foot := TUCKED_FOOT_ANGLE if tuck_legs else 0.0
	_turn(d, "calf_l", X_AXIS, calf)
	_turn(d, "calf_r", X_AXIS, calf)
	_turn(d, "foot_l", X_AXIS, foot)
	_turn(d, "foot_r", X_AXIS, foot)
	_turn(d, "spine_01", X_AXIS, -0.08 + sin(tm * 1.2) * 0.015)
	_turn(d, "spine_02", X_AXIS, -0.04 + sin(tm * 1.4 + 0.5) * 0.015)
	_turn(d, "neck_01", X_AXIS, 0.06)
	_turn(d, "head", X_AXIS, 0.04 + sin(tm * 0.8) * 0.03)
	_turn(d, "head", Y_AXIS, sin(tm * 0.45) * 0.14)
	_turn(d, "upperarm_r", Z_AXIS, -0.05)
	_turn(d, "upperarm_r", X_AXIS, -0.36)
	_turn(d, "lowerarm_r", X_AXIS, -0.92)
	_turn(d, "hand_r", X_AXIS, -0.25)
	_turn(d, "upperarm_l", Z_AXIS, 0.05)
	_turn(d, "upperarm_l", X_AXIS, -0.36)
	_turn(d, "lowerarm_l", X_AXIS, -0.92)
	_turn(d, "hand_l", X_AXIS, -0.25)


static func lean(d: Dictionary, tm: float) -> void:
	# Recolzat de costat: tors inclinat, una cama creuada per davant, braços
	# plegats i el cap girant a poc a poc per mirar qui passa.
	_turn(d, "thigh_l", X_AXIS, -0.08)
	_turn(d, "thigh_r", X_AXIS, -0.22)
	_turn(d, "thigh_r", Z_AXIS, -0.14)
	_turn(d, "calf_r", X_AXIS, 0.42)
	_turn(d, "foot_r", X_AXIS, 0.16)
	_turn(d, "spine_01", Z_AXIS, -0.08 + sin(tm * 0.7) * 0.015)
	_turn(d, "spine_01", X_AXIS, -0.06)
	_turn(d, "spine_02", Z_AXIS, -0.07)
	_turn(d, "spine_02", X_AXIS, -0.04)
	_turn(d, "neck_01", X_AXIS, 0.05)
	_turn(d, "head", Y_AXIS, sin(tm * 0.55) * 0.28)
	_turn(d, "head", X_AXIS, 0.04 + sin(tm * 0.9 + 0.4) * 0.025)
	_turn(d, "upperarm_r", Z_AXIS, 0.34)
	_turn(d, "upperarm_r", X_AXIS, -0.48)
	_turn(d, "lowerarm_r", X_AXIS, -1.86)
	_turn(d, "hand_r", X_AXIS, -1.45)
	_turn(d, "upperarm_l", Z_AXIS, -0.34)
	_turn(d, "upperarm_l", X_AXIS, -0.48)
	_turn(d, "lowerarm_l", X_AXIS, -1.86)
	_turn(d, "hand_l", X_AXIS, -1.45)


static func hit(d: Dictionary, kind: StringName, t: float, s: float, lateral: float, time: float) -> void:
	if kind == &"voltage":
		var env := sin(t * PI) * s
		var jitter := sin(time * 58.0)
		var jitter2 := sin(time * 47.0 + 1.3)
		_turn(d, "spine_01", X_AXIS, -0.12 * env + 0.05 * jitter * env)
		_turn(d, "spine_02", Z_AXIS, 0.08 * jitter2 * env)
		_turn(d, "head", X_AXIS, -0.20 * env + 0.09 * jitter * env)
		_turn(d, "head", Z_AXIS, 0.10 * jitter2 * env)
		_turn(d, "upperarm_r", X_AXIS, -0.35 * env + 0.12 * jitter * env)
		_turn(d, "upperarm_l", X_AXIS, -0.35 * env - 0.12 * jitter * env)
		_turn(d, "lowerarm_r", X_AXIS, -0.45 * env + 0.18 * jitter2 * env)
		_turn(d, "lowerarm_l", X_AXIS, -0.45 * env - 0.18 * jitter2 * env)
		_turn(d, "hand_r", X_AXIS, -0.45 * env + 0.10 * jitter * env)
		_turn(d, "hand_l", X_AXIS, -0.45 * env - 0.10 * jitter2 * env)
		_turn(d, "hand_r", Z_AXIS, 0.25 * jitter * env)
		_turn(d, "hand_l", Z_AXIS, 0.25 * jitter2 * env)
		return
	var curve := pulse(t, 0.0, 0.18, 1.0) * s
	if kind == &"gun":
		_turn(d, "spine_01", X_AXIS, -0.24 * curve)
		_turn(d, "spine_02", X_AXIS, -0.26 * curve)
		_turn(d, "spine_02", Z_AXIS, 0.18 * lateral * curve)
		_turn(d, "spine_03", Y_AXIS, -0.18 * lateral * curve)
		_turn(d, "head", X_AXIS, -0.34 * curve)
		_turn(d, "head", Y_AXIS, 0.16 * lateral * curve)
		_turn(d, "upperarm_r", X_AXIS, -0.22 * curve)
		_turn(d, "lowerarm_r", X_AXIS, -0.35 * curve)
		_turn(d, "hand_r", X_AXIS, -0.35 * curve)
		_turn(d, "upperarm_l", X_AXIS, -0.18 * curve)
		_turn(d, "lowerarm_l", X_AXIS, -0.30 * curve)
		_turn(d, "hand_l", X_AXIS, -0.30 * curve)
	else:
		# Cop contundent (puny o arma cos a cos): el tors recula i els braços
		# es mouen per absorbir l'impacte.
		_turn(d, "spine_01", X_AXIS, -0.18 * curve)
		_turn(d, "spine_02", X_AXIS, -0.22 * curve)
		_turn(d, "spine_02", Z_AXIS, 0.24 * lateral * curve)
		_turn(d, "spine_03", Y_AXIS, -0.22 * lateral * curve)
		_turn(d, "head", X_AXIS, -0.30 * curve)
		_turn(d, "head", Z_AXIS, -0.12 * lateral * curve)
		_turn(d, "upperarm_r", X_AXIS, -0.42 * curve)
		_turn(d, "upperarm_r", Z_AXIS, 0.20 * curve)
		_turn(d, "lowerarm_r", X_AXIS, -0.55 * curve)
		_turn(d, "hand_r", X_AXIS, -0.55 * curve)
		_turn(d, "upperarm_l", X_AXIS, -0.34 * curve)
		_turn(d, "upperarm_l", Z_AXIS, -0.18 * curve)
		_turn(d, "lowerarm_l", X_AXIS, -0.45 * curve)
		_turn(d, "hand_l", X_AXIS, -0.45 * curve)


## Caiguda endavant: els genolls cedeixen i el cos s'estira de bocaterrosa. Qui
## gira tot el cos fins a terra és `npc_corpse.gd`; aquí, ajagut, els membres
## només s'obren de costat, perquè cap no quedi alçat ni travessi el terra.
static func death(d: Dictionary, p: float, side: float, convulse_left: float, time: float) -> void:
	var buckle := smoothstep(0.0, 0.30, p)
	var fall := smoothstep(0.30, 0.85, p)
	var give := buckle * (1.0 - fall)
	_turn(d, "spine_01", X_AXIS, 0.30 * give)
	_turn(d, "spine_02", X_AXIS, 0.34 * give)
	_turn(d, "spine_02", Z_AXIS, 0.07 * side * fall)
	_turn(d, "neck_01", X_AXIS, 0.30 * give - 0.10 * fall)
	_turn(d, "neck_01", Y_AXIS, 0.45 * side * fall)
	_turn(d, "head", X_AXIS, 0.35 * give - 0.12 * fall)
	_turn(d, "head", Y_AXIS, 1.15 * side * fall)
	_turn(d, "thigh_l", X_AXIS, -0.75 * give)
	_turn(d, "calf_l", X_AXIS, 1.05 * give)
	_turn(d, "thigh_r", X_AXIS, -0.55 * give)
	_turn(d, "calf_r", X_AXIS, 1.20 * give)
	_turn(d, "thigh_l", Z_AXIS, (0.10 if side > 0.0 else 0.26) * fall)
	_turn(d, "calf_l", Z_AXIS, (0.06 if side > 0.0 else -0.10) * fall)
	_turn(d, "thigh_r", Z_AXIS, (-0.26 if side > 0.0 else -0.10) * fall)
	_turn(d, "calf_r", Z_AXIS, (0.10 if side > 0.0 else -0.06) * fall)
	for foot in ["foot_l", "foot_r"]:
		_turn(d, foot, X_AXIS, 0.25 * give + 1.15 * fall)
	# Un braç queda al costat del cap i l'altre, al llarg del cos.
	var up := "_r" if side > 0.0 else "_l"
	var down := "_l" if side > 0.0 else "_r"
	var out := -1.0 if side > 0.0 else 1.0
	for bone in ["upperarm", "lowerarm", "hand"]:
		_turn(d, bone + up, X_AXIS, -0.45 * give)
		_turn(d, bone + down, X_AXIS, -0.30 * give)
	_turn(d, "upperarm" + up, Z_AXIS, 1.35 * out * fall)
	_turn(d, "lowerarm" + up, Z_AXIS, 2.45 * out * fall)
	_turn(d, "hand" + up, Z_AXIS, 2.60 * out * fall)
	_turn(d, "upperarm" + down, Z_AXIS, -0.22 * out * fall)
	_turn(d, "lowerarm" + down, Z_AXIS, -0.10 * out * fall)
	# Convulsions després de caure.
	if convulse_left > 0.0:
		var env := minf(1.0, convulse_left * 0.8)
		var j := sin(time * 52.0) * env
		var j2 := sin(time * 41.0 + 1.1) * env
		_turn(d, "spine_02", Z_AXIS, 0.05 * j)
		_turn(d, "head", Z_AXIS, 0.08 * j2)
		_turn(d, "upperarm_r", X_AXIS, 0.10 * j)
		_turn(d, "upperarm_l", X_AXIS, 0.10 * j2)
		_turn(d, "lowerarm_r", X_AXIS, 0.16 * j2)
		_turn(d, "lowerarm_l", X_AXIS, 0.16 * j)
		_turn(d, "calf_r", X_AXIS, 0.10 * j)
		_turn(d, "calf_l", X_AXIS, 0.10 * j2)


