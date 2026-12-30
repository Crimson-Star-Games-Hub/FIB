@tool
extends McpTestSuite
## Navegació de persecució compartida (`ChaseNavigation`): ventall de bigotis
## per triar la direcció més lliure, detecció d'encallament i rodeigs/reculades.
## La fan servir `Enemy` (gossos mutants) i els NPCs hostils (el Doctor Garcia
## i companyia), que abans caminaven en línia recta i quedaven encallats contra
## els mobles mentre els mataven per darrere.

const NAV_SCRIPT := "res://scripts/chase_navigation.gd"
const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const NPC_SCRIPT := "res://scripts/npc.gd"


func suite_name() -> String:
	return "chase_navigation"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## El mòdul existeix i l'apliquen els dos tipus de perseguidor del joc: si un
## dia s'hi afegís un enemic nou, hauria de passar per aquí també.
func test_navigation_module_is_shared_by_enemies_and_hostile_npcs() -> void:
	var nav := _read_text(NAV_SCRIPT)
	assert_contains(nav, "func direction", "El mòdul ha de triar direccions evitant obstacles")
	assert_contains(nav, "func update_stuck", "El mòdul ha de detectar encallaments")
	assert_contains(nav, "func start_detour", "Un cos encallat ha de rodejar o recular")
	var enemy := _read_text(ENEMY_SCRIPT)
	assert_contains(enemy, "ChaseNavigation", "Enemy ha de reutilitzar la navegació compartida")
	var npc := _read_text(NPC_SCRIPT)
	assert_contains(npc, "ChaseNavigation", "Els NPCs hostils han d'esquivar obstacles com els enemics")


## Amb una paret gairebé a sobre (el camí recte tapat a menys de 0,9 m, on el
## ventall penalitza anar de dret), la direcció triada ha de ser lateral en
## lloc de la recta que toparia contra la paret.
func test_direction_flanks_a_wall_in_the_way() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var body := CharacterBody3D.new()
	track(body)
	tree.root.add_child(body)
	body.global_position = Vector3.ZERO
	# Paret ampla a 0,8 m del cos: dins del llindar on anar de dret queda
	# penalitzat i cal flanquejar (més lluny, el cos encara té espai per
	# avançar i la recta és la millor puntuació).
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 2.0, 0.8)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 1, -1.2)
	tree.root.add_child(wall)

	var nav := ChaseNavigation.new()
	nav.sync(body, 1.9, 0.4)
	var straight := Vector3(0, 0, -1)
	var straight_free := nav.clearance(straight)
	var picked: Vector3 = nav.direction(straight, 0.016)
	var angle := rad_to_deg(absf(straight.angle_to(picked)))
	assert_true(angle > 20.0, "Amb la paret al davant ha de desviar-se lateralment (angle %.0f°)" % angle)
	assert_true(nav.clearance(picked) > straight_free,
		"La direcció triada ha de tenir més espai lliure que la recta")

	tree.root.remove_child(wall)
	wall.queue_free()
	tree.root.remove_child(body)
	body.queue_free()


## Un cos que vol moure's però no avança (cantonada tancada) ha d'engegar un
## rodeig lateral i, després de diversos rodeigs fallits, recular.
func test_stuck_body_detours_then_backs_off() -> void:
	var nav := ChaseNavigation.new()
	var body := CharacterBody3D.new()
	track(body)
	(Engine.get_main_loop() as SceneTree).root.add_child(body)
	nav.sync(body, 1.9, 0.4)
	var desired := Vector3(0, 0, 1)
	for i in range(40):  # més de STUCK_TIME a 60 Hz
		nav.update_stuck(1.0 / 60.0, body.global_position, desired * 2.6)
	assert_true(nav.detour_timer > 0.0, "Encallat ha d'engegar un rodeig")
	var angle := rad_to_deg(absf(desired.angle_to(nav.detour_dir)))
	assert_true(angle > 50.0 and angle < 120.0, "El rodeig ha de ser lateral (angle %.0f)" % angle)
	# Tres intents seguits sense sortir: reculada (direcció oposada amb biaix).
	nav.detour_attempts = 2
	nav.start_detour(desired)
	angle = rad_to_deg(absf(desired.angle_to(nav.detour_dir)))
	assert_true(angle > 120.0, "Després de diversos rodeigs ha de recular (angle %.0f)" % angle)


## Cas del Doctor Garcia: un NPC hostil amb una paret (o un parell de mobles)
## entre ell i el jugador ha de rodejar-la i arribar a l'abast d'atac, no
## quedar-s'hi encallat mentre el jugador el dispara tranquil·lament.
func test_hostile_npc_rounds_obstacles_to_reach_player() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3(0, 0, 0)

	# Terra: l'NPC és grounded i necessita un sòl per no caure durant la
	# simulació (el mateix escenari que el test del gos, però amb gravetat).
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(60.0, 1.0, 60.0)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	floor_body.position = Vector3(0, -0.5, 0)
	tree.root.add_child(floor_body)

	# Paret ampla (4 m) entre l'NPC i el jugador: la ruta directa queda tapada
	# i cal rodejar-la per un costat.
	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.0, 2.0, 0.8)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0, 1, -3)
	tree.root.add_child(wall)

	var npc := NPC.new()
	track(npc)
	npc.display_name = "Doctor de prova"
	npc.model_id = &"doctor_garcia"
	npc.chase_speed = 2.6
	npc.attack_range = 1.7
	tree.root.add_child(npc)
	npc.global_position = Vector3(0, 0.2, -6)
	npc.make_hostile()
	assert_true(npc.is_hostile(), "L'NPC ha de tornar-se hostil en ser atacat")

	var max_side := 0.0
	var clipped := false
	for i in range(900):  # 15 s de simulació
		npc._physics_process(1.0 / 60.0)
		var pos := npc.global_position
		max_side = maxf(max_side, absf(pos.x))
		if absf(pos.x) < 1.2 and pos.z > -3.3 and pos.z < -2.7:
			clipped = true
	var dist := Vector2(
		npc.global_position.x - player.global_position.x,
		npc.global_position.z - player.global_position.z
	).length()
	assert_false(clipped, "L'NPC no ha de travessar la paret")
	assert_true(max_side > 1.0, "L'NPC ha de desviar-se lateralment per rodejar la paret")
	assert_true(dist < 2.5, "L'NPC ha d'acabar a l'abast del jugador (dist %.2f)" % dist)

	tree.root.remove_child(npc)
	npc.queue_free()
	tree.root.remove_child(wall)
	wall.queue_free()
	tree.root.remove_child(floor_body)
	floor_body.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
