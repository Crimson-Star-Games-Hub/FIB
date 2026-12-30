class_name ChaseNavigation
extends RefCounted
## Navegació de persecució compartida pels perseguidors del joc: `Enemy`
## (sentinelles i gossos mutants) i els NPCs hostils (`NPC._hostile_tick`,
## com el Doctor Garcia o l'Alcalde). Abans d'existir aquest mòdul, els NPCs
## hostils caminaven en línia recta cap al jugador i quedaven encallats contra
## llits, caixes i parets mentre els remataven per darrere.
##
## Combina dues peces:
## 1. **Ventall de bigotis:** raycasts endavant que trien la direcció més
##    lliure cap a l'objectiu, de manera que el cos comença a rodejar la caixa
##    abans de topar-hi.
## 2. **Encallament:** si el cos vol moure's però no avança (cantonada tancada),
##    engega un rodeig lateral i, després de diversos intents fallits, una
##    reculada que sempre desfa l'encallament.
##
## Ús des del `_physics_process` del cos que persegueix:
##   _nav.sync(self, body_height, body_radius)
##   _nav.target = _player
##   var move_dir := _nav.direction(cap_a_lobjectiu, delta)
##   ...aplicar la velocitat i cridar move_and_slide()...
##   _nav.update_stuck(delta, posicio_abans, velocitat_volguda)
## I `_nav.reset()` quan el cos s'atura o perd l'objectiu.

# --- Ventall de bigotis --------------------------------------------------------
## Distància que mira endavant cada "bigoti" per detectar parets, caixes i
## altres col·lisions.
const AVOID_PROBE_DISTANCE := 2.6
## Nombre de direccions provades al ventall (de -AVOID_MAX_ANGLE a +).
const AVOID_SAMPLES := 13
## Angle màxim del ventall respecte a la direcció cap a l'objectiu.
const AVOID_MAX_ANGLE := 100.0
## Segons entre recàlculs del ventall (estalvia raycasts i evita tremolor).
const AVOID_REFRESH := 0.08

# --- Encallament ----------------------------------------------------------------
## Si el moviment real cau per sota d'aquesta fracció del desitjat, compta com
## a encallat i s'activa un rodeig.
const STUCK_MOVE_RATIO := 0.35
## Segons seguits gairebé sense avançar per considerar-se encallat.
const STUCK_TIME := 0.45
## Durada d'un rodeig lateral abans de tornar a provar la ruta directa.
const DETOUR_TIME := 1.3
## Després d'aquests rodeigs fallits, el cos recula per desencallar-se.
const DETOURS_BEFORE_BACKOFF := 3
## Angle (en graus) de la direcció triada per sota del qual es considera que
## es torna a anar de dret i es reinicia el comptador de rodeigs.
const STRAIGHT_RESET_ANGLE := 30.0

## Alçada màxima d'una vorada que es passa per sobre, i quant s'avança.
const CURB_HEIGHT := 0.3
const CURB_STRIDE := 0.2

## Cos que navega (enemic o NPC hostil): se'n fan els raycasts, la posició i
## la màscara de col·lisió. El fixa `sync()`; sense cos, la navegació no fa res.
var body: CharacterBody3D = null
## Objectiu de la persecució (el jugador). Els bigotis l'ignoren com a
## obstacle: és allà on el cos vol arribar.
var target: Node3D = null
## Alçada i radi aproximats del cos, per calibrar els bigotis (el gos és baix,
## l'NPC alt...).
var body_height := 1.9
var body_radius := 0.4
## Màscara de col·lisió dels bigotis (la del cos que navega).
var collision_mask := 1
## Alçada d'esglaó baix que el cos pot superar (0 = cap). Els bigotis tracten
## aquests obstacles baixos com a transitables perquè el cos s'hi acosti i els
## pugi, en lloc de rodejar-los per una banda o quedar-s'hi encallat.
var step_up_height := 0.0
## Distància que falta per arribar on va: una paret que quedi més enllà del
## destí no és cap obstacle. Sense límit mentre es persegueix algú.
var goal_distance := INF

var avoid_timer := 0.0
var avoid_dir := Vector3.ZERO
var avoid_offset := 0.0
var detour_dir := Vector3.ZERO
var detour_timer := 0.0
var detour_attempts := 0
var stuck_timer := 0.0


## Copia del cos les dimensions i la màscara actuals. Cridar-ho cada tick és
## barat i fa que les subclasses que canvien de silueta (per exemple
## `MutantDog`, que s'ajusta a `_ready`) quedin sempre calibrades.
func sync(p_body: CharacterBody3D, p_height: float, p_radius: float, p_mask := 1) -> void:
	body = p_body
	body_height = p_height
	body_radius = p_radius
	collision_mask = p_mask


## Direcció de persecució evitant obstacles. Combina el ventall de bigotis
## (raycasts) amb un rodeig temporal quan el cos queda encallat. Així no
## s'atura contra una caixa ni es queda bloquejat en una cantonada.
func direction(target_dir: Vector3, delta: float) -> Vector3:
	# Rodeig actiu: seguim la tangent triada fins que expira el temps o la
	# ruta directa cap a l'objectiu torna a estar lliure.
	if detour_timer > 0.0:
		detour_timer = maxf(0.0, detour_timer - delta)
		if detour_timer <= 0.0 or _way_is_clear(target_dir):
			detour_timer = 0.0
		else:
			return detour_dir
	avoid_timer = maxf(0.0, avoid_timer - delta)
	if avoid_timer > 0.0 and avoid_dir != Vector3.ZERO:
		return avoid_dir
	avoid_timer = AVOID_REFRESH
	avoid_dir = best_free_direction(target_dir)
	return avoid_dir


## Prova un ventall de direccions i tria la millor: prou lliure d'obstacles,
## el més propera possible a la direcció cap a l'objectiu i coherent amb el
## costat triat en l'últim recàlcul (per no oscil·lar esquerra/dreta).
func best_free_direction(target_dir: Vector3) -> Vector3:
	# Cas habitual: el camí directe cap a l'objectiu és lliure. No cal provar
	# el ventall sencer (estalvia raycasts amb molts cossos perseguint alhora).
	if _way_is_clear(target_dir):
		avoid_offset = 0.0
		detour_attempts = 0
		return target_dir
	var step := (AVOID_MAX_ANGLE * 2.0) / float(maxi(AVOID_SAMPLES - 1, 1))
	var best_dir := target_dir
	var best_ang := 0.0
	var best_score := -INF
	for i in range(AVOID_SAMPLES):
		var ang := -AVOID_MAX_ANGLE + step * float(i)
		var dir := target_dir.rotated(Vector3.UP, deg_to_rad(ang))
		var free := clearance(dir)
		# Puntuació: com més espai lliure, millor; els girs grans penalitzen i
		# es manté el costat de l'últim recàlcul per no tremolar.
		var score := minf(free, AVOID_PROBE_DISTANCE) / AVOID_PROBE_DISTANCE * 2.0
		score -= absf(ang) / AVOID_MAX_ANGLE * 0.9
		score -= absf(ang - avoid_offset) / AVOID_MAX_ANGLE * 0.5
		if free < AVOID_PROBE_DISTANCE * 0.35:
			score -= 2.5
		if score > best_score:
			best_score = score
			best_ang = ang
			best_dir = dir
	avoid_offset = best_ang
	# Si pot anar pràcticament de dret, qualsevol encallament anterior ha
	# quedat resolt: reiniciem l'escalada de rodeigs.
	if absf(best_ang) <= STRAIGHT_RESET_ANGLE:
		detour_attempts = 0
	return best_dir


func _way_is_clear(target_dir: Vector3) -> bool:
	return clearance(target_dir) >= minf(AVOID_PROBE_DISTANCE, goal_distance)


## Espai lliure (fins a AVOID_PROBE_DISTANCE) en una direcció horitzontal.
## Prova dues alçades i els dos costats del cos perquè un sol raig prim no
## detectaria bé caixes baixes ni cantonades.
func clearance(dir: Vector3) -> float:
	if body == null or not body.is_inside_tree():
		return AVOID_PROBE_DISTANCE
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 0.0001:
		return AVOID_PROBE_DISTANCE
	flat = flat.normalized()
	var space := body.get_world_3d().direct_space_state
	if space == null:
		return AVOID_PROBE_DISTANCE
	var right := Vector3(-flat.z, 0.0, flat.x) * (body_radius * 0.8)
	var exclude: Array[RID] = [body.get_rid()]
	if target is CollisionObject3D and is_instance_valid(target):
		exclude.append((target as CollisionObject3D).get_rid())
	var free := AVOID_PROBE_DISTANCE
	for h in probe_heights():
		var origin: Vector3 = body.global_position + Vector3(0.0, h, 0.0)
		for side in [Vector3.ZERO, right, -right]:
			var from: Vector3 = origin + side
			var query := PhysicsRayQueryParameters3D.create(
				from, from + flat * AVOID_PROBE_DISTANCE, collision_mask, exclude
			)
			query.collide_with_areas = false
			var hit := space.intersect_ray(query)
			if not hit.is_empty():
				var hit_pos: Vector3 = hit.position
				if step_up_height > 0.0 and _is_climbable_step(space, flat, hit_pos, exclude):
					continue
				free = minf(free, from.distance_to(hit_pos))
	return free


## Cert si l'obstacle tocat pel bigoti és un esglaó baix que el cos pot pujar:
## el punt d'impacte no és més alt que `step_up_height` i just a sobre seu no
## hi ha paret ni moble alt que tapi el pas.
func _is_climbable_step(space: PhysicsDirectSpaceState3D, flat: Vector3,
		hit_pos: Vector3, exclude: Array[RID]) -> bool:
	if body == null:
		return false
	var rel_y := hit_pos.y - body.global_position.y
	if rel_y > step_up_height + 0.08:
		return false
	var high_from := Vector3(hit_pos.x, body.global_position.y + step_up_height + 0.08,
		hit_pos.z) - flat * 0.15
	var high_to := high_from + flat * 0.45
	var high_hit := space.intersect_ray(
		PhysicsRayQueryParameters3D.create(high_from, high_to, collision_mask, exclude))
	return high_hit.is_empty()


## Alçades dels bigotis, proporcionals a l'alçada del cos.
func probe_heights() -> Array[float]:
	var h := clampf(body_height, 0.6, 2.0)
	return [maxf(0.25, h * 0.3), maxf(0.5, h * 0.7)]


## Detecta que el cos vol moure's però no avança (caixa o cantonada) i
## engega un rodeig lateral o, si ja n'ha provat uns quants, una reculada.
func update_stuck(delta: float, before: Vector3, wanted_velocity: Vector3) -> void:
	var wanted := Vector2(wanted_velocity.x, wanted_velocity.z).length()
	if wanted < 0.01 or body == null:
		stuck_timer = 0.0
		return
	var moved := Vector2(
		body.global_position.x - before.x, body.global_position.z - before.z
	).length()
	if moved < wanted * delta * STUCK_MOVE_RATIO:
		stuck_timer += delta
	else:
		stuck_timer = maxf(0.0, stuck_timer - delta * 2.0)
	if stuck_timer >= STUCK_TIME:
		start_detour(wanted_velocity)


## Tria un costat lliure (esquerra/dreta respecte a l'objectiu) i el manté
## durant DETOUR_TIME. Si els costats també estan bloquejats o ja s'ha
## encallat massa vegades, recula per una direcció oposada fins a desfer
## l'encallament.
func start_detour(desired: Vector3) -> void:
	stuck_timer = 0.0
	if desired.length_squared() < 0.0001:
		return
	var target_dir := Vector3(desired.x, 0.0, desired.z).normalized()
	if _step_over(target_dir):
		return
	detour_attempts += 1
	if detour_attempts >= DETOURS_BEFORE_BACKOFF:
		# Rodeigs insuficients: el camí d'entrada era lliure, així que recular
		# (amb una mica de biaix lateral altern) sempre acaba desencallant.
		var side := -1.0 if (detour_attempts % 2) == 0 else 1.0
		detour_dir = target_dir.rotated(Vector3.UP, deg_to_rad(150.0 * side))
		detour_timer = DETOUR_TIME * 1.4
		return
	var left := target_dir.rotated(Vector3.UP, deg_to_rad(90.0))
	var right := target_dir.rotated(Vector3.UP, deg_to_rad(-90.0))
	var left_free := clearance(left)
	var right_free := clearance(right)
	if maxf(left_free, right_free) < body_radius * 2.5:
		# Cantonada tancada pels dos costats: reculem.
		detour_dir = -target_dir
	else:
		var side := left if left_free >= right_free else right
		# Un 15% cap a l'objectiu per no allunyar-nos més del compte.
		detour_dir = (side + target_dir * 0.15).normalized()
	detour_timer = DETOUR_TIME


## Passa per sobre d'una vorada o d'un illot baix que frena el cos i que els
## bigotis no veuen. Només per a qui camina amb gravetat: després cau tot sol.
func _step_over(dir: Vector3) -> bool:
	if body == null or body.motion_mode != CharacterBody3D.MOTION_MODE_GROUNDED:
		return false
	var up := Vector3.UP * CURB_HEIGHT
	var forward := dir * CURB_STRIDE
	if not body.test_move(body.global_transform, forward) \
			or body.test_move(body.global_transform, up) \
			or body.test_move(body.global_transform.translated(up), forward):
		return false
	body.global_position += up + forward
	return true


## Oblida l'estat de navegació (quan el cos s'atura o perd l'objectiu).
func reset() -> void:
	avoid_timer = 0.0
	avoid_dir = Vector3.ZERO
	avoid_offset = 0.0
	detour_dir = Vector3.ZERO
	detour_timer = 0.0
	detour_attempts = 0
	stuck_timer = 0.0
