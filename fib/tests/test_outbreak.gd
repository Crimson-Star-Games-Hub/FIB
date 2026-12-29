@tool
extends McpTestSuite
## Brot del virus: repartiment caòtic dels NPC (envoltar el cadàver, córrer
## sense rumb i intentar fugir per la porta) i morts sense ordre fix.

const OUTBREAK_SCRIPT := "res://scripts/outbreak_director.gd"


func suite_name() -> String:
	return "outbreak"


## Els racons al voltant del cadàver han de quedar a prop seu, sense
## encavalcar-se i sense caure dins la plataforma del monument.
func test_ring_slots_surround_without_overlap() -> void:
	var d = load(OUTBREAK_SCRIPT).new()
	track(d)
	d._corpse_pos = Vector3(8.0, 0.0, 9.0)
	var used: Array = []
	for i in range(4):
		var p: Vector3 = d._ring_slot(used)
		used.append(p)
		var dist: float = Vector2(p.x - d._corpse_pos.x, p.z - d._corpse_pos.z).length()
		assert_true(dist >= 1.2, "Cada racó ha de ser a prop del cos però no a sobre")
		assert_false(d._inside_monument(p), "Cap racó pot quedar dins del monument")
		for j in range(i):
			var q: Vector3 = used[j]
			assert_true(Vector2(q.x - p.x, q.z - p.z).length() >= 0.9, "Els racons no es poden encavalcar")
	d.free()


## Un NPC en pànic es mou sense quedar-se clavat i no accepta diàlegs.
func test_panic_wander_moves() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.dialogue_id = &"cambrer"
	tree.root.add_child(npc)
	npc.global_position = Vector3(8.0, 0.0, 9.0)
	npc.panic_wander(Vector3(8.0, 0.0, 9.0), 4.0, 5.0, [], Rect2(Vector2(6.8, -1.5), Vector2(6.0, 21.0)))
	assert_true(npc.is_panicking(), "L'NPC ha d'estar en mode pànic")
	assert_false(npc.is_available_for_chatter(), "Amb pànic no pot començar una conversa")
	var p0 := npc.global_position
	# Corre a l'atzar i pot tornar a prop de la sortida: compta el punt més llunyà.
	var moved := 0.0
	for i in range(90):
		npc._physics_process(1.0 / 60.0)
		moved = maxf(moved, Vector2(npc.global_position.x - p0.x, npc.global_position.z - p0.z).length())
	assert_true(moved > 0.3, "L'NPC ha de córrer sense rumb")
	assert_true(npc.is_panicking(), "Després de moure's segueix en pànic")
	tree.root.remove_child(npc)
	npc.queue_free()


## Els papers del caos: un convidat fuig a la porta, un guàrdia el bloqueja i
## la resta no forma files (uns envolten el cos, els altres corren).
func test_chaotic_roles() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var d = load(OUTBREAK_SCRIPT).new()
	tree.root.add_child(d)
	track(d)
	var npcs: Array = []
	for cfg in [
		["Cambrer", &"cambrer", Vector3(-27, 0, 2)],
		["Cuinera", &"cuiner", Vector3(-30, 0, -23)],
		["Guàrdia de Seguretat", &"guarda_vip", Vector3(-9, 0, 16.5)],
		["Guarda", &"guarda", Vector3(0, 0, 24)],
		["Directora Cendra", &"vip_directora", Vector3(20, 0, 1)],
		["Mercadera", &"mercader", Vector3(-27, 0, 25.5)],
	]:
		var npc := NPC.new()
		npc.display_name = cfg[0]
		npc.dialogue_id = cfg[1]
		npc.position = cfg[2]
		tree.root.add_child(npc)
		track(npc)
		npcs.append(npc)

	d._start_gathering(Vector3(8.0, 0.0, 9.0))

	assert_true(d._fugitive != null and d._fugitive.dialogue_id == &"cambrer", "El cambrer ha d'intentar fugir a la porta")
	assert_true(d._door_guard != null and d._door_guard.dialogue_id == &"guarda", "El guàrdia del rebedor ha de barrar la porta")
	assert_true(d._fugitive.is_gathering(), "El fugitiu va cap a la porta")
	assert_false(d._fugitive.is_panicking(), "El fugitiu segueix una ruta, no deambula")
	assert_eq(d._death_queue.size(), npcs.size() - 5, "Primer només moren els que corren sense rumb; la roda i la porta esperen")

	var gathering := 0
	var panicking := 0
	for n in npcs:
		var npc := n as NPC
		if npc.is_gathering() and npc != d._fugitive:
			gathering += 1
		elif npc.is_panicking():
			panicking += 1
	assert_eq(gathering, 3, "Uns quants NPC han d'envoltar el cadàver")
	assert_true(panicking >= 1, "La resta ha de córrer sense rumb")
	tree.root.remove_child(d)
	d.free()
