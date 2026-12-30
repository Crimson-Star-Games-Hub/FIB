class_name Perception
extends RefCounted
## Què sap del jugador algú que el busca. El comparteixen els gossos (`Enemy`)
## i els NPCs hostils i guàrdies (`NpcAwareness`).
##
## Quatre estats:
## - **CALM:** fa la seva vida. Només et veu si et té al davant.
## - **SUSPICIOUS:** ha sentit alguna cosa; s'atura i mira cap al soroll.
## - **SEARCHING:** va fins a l'últim lloc on creu que eres i hi dona un cop
##   d'ull. Si no et troba, torna a la calma.
## - **COMBAT:** et veu, o t'ha perdut fa ben poc, i va per tu.
##
## Aquí no es mou res ni es llancen raigs: qui el fa servir diu si veu i si
## sent, i en llegeix l'estat.

enum State { CALM, SUSPICIOUS, SEARCHING, COMBAT }

# --- Balanç -------------------------------------------------------------------
## Meitat del con de visió (graus): 120° en total. Fora d'aquí no et veuen.
const VIEW_HALF_ANGLE := 60.0
## Tan a prop, et noten encara que siguis darrere. Ajupit, cal gairebé tocar-los.
const TOUCH_RANGE := 1.6
const TOUCH_RANGE_CROUCHED := 0.9
## Amb el combat començat et segueixen de vista fins a aquesta distància.
const COMBAT_SIGHT_RANGE := 30.0
## Segons que miren cap al soroll abans d'anar-hi.
const SUSPICION_TIME := 1.2
## Segons que encara et segueixen de prop després de perdre't de vista.
const COMBAT_MEMORY := 2.5
## Temps màxim per arribar al lloc sospitós (si no s'hi pot, es mira des d'on és).
const SEARCH_TRAVEL_TIME := 10.0
## Segons mirant al voltant abans de rendir-se.
const SEARCH_LOOK_TIME := 5.0
## Distància a què es considera que ja hi ha arribat.
const SEARCH_ARRIVE_DISTANCE := 1.2
## Velocitat de cerca, com a fracció de la de persecució.
const SEARCH_SPEED_FACTOR := 0.55
## Escombrada amb el cap mentre busca (graus a cada banda i ritme).
const LOOK_SWEEP := 80.0
const LOOK_SWEEP_SPEED := 1.7

# --- Soroll de les passes -----------------------------------------------------
## Ajupit, cada punt d'Astúcia escurça un 0,5 % l'abast amb què et veuen.
const ASTUCIA_SIGHT_PER_POINT := 0.005
const ASTUCIA_SIGHT_MIN := 0.7
const NOISE_CROUCHED := 0.32
const NOISE_SLOW := 0.65
const NOISE_WALK := 1.0
const NOISE_RUN := 1.25
const NOISE_MIN_SPEED := 0.3
const NOISE_WALK_SPEED := 3.2
const NOISE_RUN_SPEED := 6.5

var state: State = State.CALM
## Últim lloc on creu que ets.
var last_known := Vector3.ZERO
## Cert si ja ha arribat a `last_known` i mira al voltant.
var arrived := false
var _t := 0.0


func reset() -> void:
	_enter(State.CALM)


func in_combat() -> bool:
	return state == State.COMBAT


## Sospita o cerca: sap que hi ha alguna cosa, però no t'ha trobat.
func is_alerted() -> bool:
	return state == State.SUSPICIOUS or state == State.SEARCHING


## T'ha trobat: el veu, el toca o rep un cop seu.
func enter_combat(where: Vector3) -> void:
	last_known = where
	_enter(State.COMBAT)


## Sent alguna cosa en un lloc. En combat només refresca la persecució.
func hear(where: Vector3) -> void:
	last_known = where
	match state:
		State.CALM:
			_enter(State.SUSPICIOUS)
		State.SEARCHING, State.COMBAT:
			arrived = false
			_t = 0.0


## Avança l'estat. `player_pos` només es fa servir si el veu o el sent (o
## l'acaba de perdre).
func update(delta: float, sees: bool, heard: bool, player_pos: Vector3) -> void:
	if sees:
		enter_combat(player_pos)
		return
	if heard:
		hear(player_pos)
	_t += delta
	match state:
		State.COMBAT:
			last_known = player_pos
			if _t >= COMBAT_MEMORY:
				_enter(State.SEARCHING)
		State.SUSPICIOUS:
			if _t >= SUSPICION_TIME:
				_enter(State.SEARCHING)
		State.SEARCHING:
			if not arrived:
				if _t >= SEARCH_TRAVEL_TIME:
					arrive()
			elif _t >= SEARCH_LOOK_TIME:
				_enter(State.CALM)


## Ha arribat a l'últim lloc conegut: comença a mirar al voltant.
func arrive() -> void:
	arrived = true
	_t = 0.0


## Gir (radians) respecte de la direcció d'arribada mentre mira al voltant.
func look_offset() -> float:
	return sin(_t * LOOK_SWEEP_SPEED) * deg_to_rad(LOOK_SWEEP)


func _enter(next: State) -> void:
	state = next
	arrived = false
	_t = 0.0


# --- Consultes compartides ----------------------------------------------------

## Cert si `target` és dins del con de visió de `body`, o tan a prop que el nota.
static func notices(body: Node3D, target: Vector3, crouched: bool) -> bool:
	var to := target - body.global_position
	to.y = 0.0
	if to.length() <= (TOUCH_RANGE_CROUCHED if crouched else TOUCH_RANGE):
		return true
	var forward := -body.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.0001:
		return true
	return forward.angle_to(to) <= deg_to_rad(VIEW_HALF_ANGLE)


## Fins on es deixa veure qui va ajupit, segons l'Astúcia i el talent Pas
## silenciós (1 = com tothom).
static func crouch_sight_factor(gs: Node) -> float:
	if gs == null or not gs.has_method("get_attribute"):
		return 1.0
	var factor := maxf(ASTUCIA_SIGHT_MIN,
		1.0 - float(gs.call("get_attribute", Attribute.ASTUCIA)) * ASTUCIA_SIGHT_PER_POINT)
	if bool(gs.call("has_talent", Talent.PAS_SILENCIOS)):
		factor *= Talent.CROUCH_DETECTION_MULT
	return factor


## Factor de soroll de les passes del jugador [0..1,25]: quiet no en fa, ajupit
## gairebé no se sent i córrer ressona.
static func footstep_noise(player: Node3D, silent_steps: bool) -> float:
	if player == null or not is_instance_valid(player) or not (player is CharacterBody3D):
		return 0.0
	var vel := (player as CharacterBody3D).velocity
	var speed := Vector2(vel.x, vel.z).length()
	if speed < NOISE_MIN_SPEED:
		return 0.0
	if player.has_method("is_crouching") and bool(player.call("is_crouching")):
		return NOISE_CROUCHED * (Talent.CROUCH_DETECTION_MULT if silent_steps else 1.0)
	if speed >= NOISE_RUN_SPEED:
		return NOISE_RUN
	return NOISE_WALK if speed >= NOISE_WALK_SPEED else NOISE_SLOW
