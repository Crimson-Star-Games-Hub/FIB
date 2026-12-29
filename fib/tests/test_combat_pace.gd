extends McpTestSuite
## Ritme del combat: ningú que et persegueixi no pot ser més lent que tu
## caminant enrere, però sempre et queda l'opció de fugir corrent.

const PlayerScript := preload("res://scripts/player.gd")
const DogSpawnerScript := preload("res://scripts/mutant_dog_spawner.gd")
const CampSpawnerScript := preload("res://scripts/camp_spawner.gd")

const STEP := 1.0 / 60.0
## Velocitat mínima d'una persona que lluita: per sota, es guanya caminant.
const MIN_PERSON_SPEED := 4.5


func suite_name() -> String:
	return "combat_pace"


func _build_floor(tree: SceneTree) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60.0, 0.4, 120.0)
	shape.shape = box
	body.add_child(shape)
	body.position = Vector3(0, -0.2, 0)
	track(body)
	tree.root.add_child(body)


func test_dogs_outrun_a_walking_player_but_not_a_sprinting_one() -> void:
	for speed in [DogSpawnerScript.DOG_CHASE_SPEED, DogSpawnerScript.RABID_CHASE_SPEED]:
		assert_gt(speed, PlayerScript.WALK_SPEED, "Un gos ha d'atrapar qui camina")
		assert_true(speed < PlayerScript.SPRINT_SPEED, "D'un gos s'ha de poder fugir corrent")
	assert_gt(DogSpawnerScript.RABID_CHASE_SPEED, DogSpawnerScript.DOG_CHASE_SPEED,
		"El gos rabiós ha de ser el més ràpid")


func test_people_keep_up_with_a_walking_player() -> void:
	var npc := NPC.new()
	assert_true(npc.chase_speed >= MIN_PERSON_SPEED, "Una persona no pot perseguir-te a pas de tortuga")
	assert_true(npc.chase_speed <= PlayerScript.WALK_SPEED, "Una persona no t'ha d'atrapar corrent")
	npc.free()
	for cfg in CampSpawnerScript.ROSTER:
		assert_true(float(cfg["speed"]) >= MIN_PERSON_SPEED, "%s és massa lent" % cfg["name"])
		assert_true(float(cfg["speed"]) <= PlayerScript.WALK_SPEED, "%s és massa ràpid" % cfg["name"])


## El criteri de la fase: dos gossos no es poden vèncer només caminant enrere.
func test_walking_backwards_does_not_keep_two_dogs_away() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	_build_floor(tree)
	var player := CharacterBody3D.new()
	player.add_to_group("player")
	player.position = Vector3(0, 0, 0)
	track(player)
	tree.root.add_child(player)
	var dogs: Array[MutantDog] = []
	for x in [-1.5, 1.5]:
		var dog := MutantDog.new()
		dog.setup("Gos de prova", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
		dog.chase_speed = DogSpawnerScript.DOG_CHASE_SPEED
		dog.aggro_range = 20.0
		dog.attack_range = 1.8
		dog.position = Vector3(x, 0, -7)
		dog.rotation.y = PI  # de cara al jugador
		track(dog)
		tree.root.add_child(dog)
		dogs.append(dog)
	var bitten := 0
	for i in range(480):  # 8 s caminant enrere
		player.global_position.z += PlayerScript.WALK_SPEED * STEP
		for dog in dogs:
			var ready_to_bite: bool = dog._attack_timer <= 0.0
			dog._physics_process(STEP)
			if ready_to_bite and dog._attack_timer > 0.0:
				bitten += 1
	assert_gt(bitten, 1, "Caminant enrere, dos gossos t'han d'acabar mossegant")
