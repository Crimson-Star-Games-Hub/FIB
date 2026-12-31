@tool
extends McpTestSuite
## Converses ambientals entre NPCs: dades editables, regles de trobada,
## reproducció de línies amb subtítols i bloqueig de més d'una conversa alhora.

const ChatterScript := preload("res://scripts/npc_conversation_director.gd")

const VALID_IDS := [
	"vip_magnat", "vip_directora", "guarda_vip", "guarda_despatx",
	"guarda", "cambrer", "cuiner", "mutant", "mercader", "viatger",
	"innkeeper",
	"granada_alcalde", "granada_angustias", "granada_vecina", "granada_vecino",
	"granada_curro", "granada_guarda", "granada_registradora",
]


func suite_name() -> String:
	return "npc_chatter"


func shallow_new() -> Node:
	var d: Node = ChatterScript.new()
	track(d)
	return d


func test_conversations_data_is_valid() -> void:
	var d = shallow_new()
	d._load_conversations()
	assert_gt(d._conversations.size(), 30, "Calen moltes converses (>30)")
	var seen := {}
	var total_lines := 0
	var generic := 0
	for raw in d._conversations:
		var conv: Dictionary = raw as Dictionary
		var cid := String(conv.get("id", ""))
		assert_true(cid != "", "Cada conversa ha de tenir id")
		assert_false(seen.has(cid), "Id de conversa duplicat: " + cid)
		seen[cid] = true

		var a_id := String(conv.get("a", ""))
		var b_id := String(conv.get("b", ""))
		if a_id == "*" and b_id == "*":
			generic += 1
		else:
			assert_contains(VALID_IDS, a_id, "Participant A desconegut: " + a_id)
			assert_contains(VALID_IDS, b_id, "Participant B desconegut: " + b_id)

		var lines: Array = conv.get("lines", []) as Array
		assert_gt(lines.size(), 0, "La conversa " + cid + " no té línies")
		for raw_line in lines:
			var line: Dictionary = raw_line as Dictionary
			var speaker := String(line.get("speaker", ""))
			assert_true(speaker == "a" or speaker == "b",
				"Parlant invàlid a " + cid + ": " + speaker)
			assert_true(String(line.get("text", "")) != "",
				"Línia buida a " + cid)
			total_lines += 1
	assert_gt(total_lines, 150, "Cal un bon grapat de línies de conversa")
	assert_gt(generic, 5, "Calen converses genèriques per a qualsevol parella")


func test_pair_rules() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var d = shallow_new()
	var a: NPC = NPC.new()
	var b: NPC = NPC.new()
	track(a)
	track(b)
	tree.root.add_child(a)
	tree.root.add_child(b)
	a.dialogue_id = &"cambrer"
	b.dialogue_id = &"cuiner"
	a.global_position = Vector3(0, 0, 0)
	b.global_position = Vector3(0, 0, 6)
	assert_true(d._pair_ok(a, b), "Dos NPC a prop i a la mateixa planta poden conversar")

	# Massa lluny.
	b.global_position = Vector3(0, 0, 30)
	assert_false(d._pair_ok(a, b), "A més de 18 m no es troben")

	# Mateixa distància en horitzontal, però una altra planta.
	b.global_position = Vector3(0, 7, 6)
	assert_false(d._pair_ok(a, b), "No es pot conversar entre plantes")

	# Un NPC que ja està parlant no pot començar-ne una altra.
	b.global_position = Vector3(0, 0, 2)
	b.begin_conversation(a.global_position)
	assert_false(d._pair_ok(a, b), "Un NPC que ja parla no s'ha de triar")
	b.end_conversation()


func test_conversation_lifecycle() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var d = shallow_new()
	var a: NPC = NPC.new()
	var b: NPC = NPC.new()
	track(a)
	track(b)
	tree.root.add_child(a)
	tree.root.add_child(b)
	a.display_name = "Cambrer"
	b.display_name = "Cuinera"
	a.dialogue_id = &"cambrer"
	b.dialogue_id = &"cuiner"
	a.global_position = Vector3.ZERO
	b.global_position = Vector3(0, 0, 2)

	var conv := {
		"id": "prova",
		"a": "cambrer",
		"b": "cuiner",
		"lines": [
			{"speaker": "a", "text": "Hola."},
			{"speaker": "b", "text": "Adéu."},
		],
	}
	d._begin_talk(a, b, conv)
	assert_true(d._active, "La conversa ha d'estar activa")
	assert_eq(d._phase, "talk", "Ha de ser en fase de diàleg")
	assert_true(a.is_talking() and b.is_talking(), "Tots dos NPC han de quedar-se quiets")

	# Primera línia (després del petit beat inicial).
	d._tick_talk(1.0)
	assert_eq(d._last_speaker, "Cambrer", "La primera línia és del participant A")
	assert_eq(d._last_text, "Hola.")

	# Segona línia.
	d._tick_talk(10.0)
	assert_eq(d._last_speaker, "Cuinera", "La segona línia és del participant B")
	assert_eq(d._last_text, "Adéu.")

	# En acabar, s'allibera la parella.
	d._tick_talk(10.0)
	assert_false(d._active, "La conversa ha d'haver acabat")
	assert_false(a.is_talking(), "L'NPC A ha de tornar a la patrulla")
	assert_false(b.is_talking(), "L'NPC B ha de tornar a la patrulla")


func test_only_one_conversation_at_a_time() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var d = shallow_new()
	var a: NPC = NPC.new()
	var b: NPC = NPC.new()
	var c: NPC = NPC.new()
	track(a)
	track(b)
	track(c)
	tree.root.add_child(a)
	tree.root.add_child(b)
	tree.root.add_child(c)
	a.dialogue_id = &"cambrer"
	b.dialogue_id = &"cuiner"
	c.dialogue_id = &"guarda"
	var conv := {"id": "una", "a": "cambrer", "b": "cuiner", "lines": [
		{"speaker": "a", "text": "Una."},
	]}
	d._start_conversation(conv, a, b)
	assert_true(d._active, "La primera conversa comença")
	var before_a: NPC = d._npc_a
	var before_b: NPC = d._npc_b
	d._start_conversation(conv, b, c)
	assert_eq(d._npc_a, before_a, "No s'ha de substituir la conversa activa (A)")
	assert_eq(d._npc_b, before_b, "No s'ha de substituir la conversa activa (B)")
	d._finish(false)
