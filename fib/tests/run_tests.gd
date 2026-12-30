extends SceneTree
## Executa els tests de res://tests sense l'editor ni el pont MCP.
##
## Ús:   godot --headless --path . --script res://tests/run_tests.gd
##       ... -- 0/5            només el primer de cinc blocs (per repartir la feina)
##       ... -- panic npc_lod  només aquestes suites (fitxer sense `test_` ni `.gd`)
## Surt amb codi 0 si tot passa. Una suite que no carrega compta com a fallada.
##
## Les proves corren dins d'un tic de física: fora d'aquí, `move_and_slide`
## avança el temps real del fotograma i el resultat depèn de l'ordinador.

const TESTS_DIR := "res://tests/"
## Fotogrames per buidar la cua d'alliberaments abans de sortir.
const SETTLE_FRAMES := 5


func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	await physics_frame
	var broken: Array[String] = []
	var suites: Array = []
	for fname in _selected_files(OS.get_cmdline_user_args(), broken):
		var script := load(TESTS_DIR + fname) as GDScript
		var suite: Object = null
		if script != null and script.can_instantiate():
			suite = script.new()
		if suite is McpTestSuite:
			suites.append(suite)
		else:
			broken.append("%s no carrega o no és una McpTestSuite" % fname)
	if suites.is_empty():
		broken.append("no hi ha cap suite per executar")
	suites.sort_custom(func(a, b): return a.suite_name() < b.suite_name())

	var results := {"total": 0, "passed": 0, "failed": 0, "skipped": 0}
	var failures: Array = []
	while not suites.is_empty():
		# Cada suite té el seu tic: així el que l'anterior ha alliberat amb
		# `queue_free` ja no és al món i ningú no hi pot topar.
		await physics_frame
		var partial: Dictionary = McpTestRunner.new().run_suites([suites.pop_front()], "", "", {}, true)
		for key in results:
			results[key] += int(partial[key])
		failures.append_array(partial.get("failures", []))
	await _settle()
	for orphan in _orphans():
		broken.append(orphan)
	print("")
	print("=== Tests: %d total · %d correctes · %d fallats · %d saltats ===" % [
		results.total, results.passed, results.failed, results.skipped
	])
	for f in failures:
		printerr("FALLA [%s / %s]: %s" % [f.suite, f.test, f.message])
	for problem in broken:
		printerr("FALLA [executor]: %s" % problem)
	quit(0 if results.failed == 0 and broken.is_empty() else 1)


## Deixa acabar els `queue_free` pendents i atura el que encara sona o s'anima.
func _settle() -> void:
	for tween in get_processed_tweens():
		tween.kill()
	for type in ["AudioStreamPlayer", "AudioStreamPlayer2D", "AudioStreamPlayer3D"]:
		for player in root.find_children("*", type, true, false):
			player.stop()
	for i in range(SETTLE_FRAMES):
		await process_frame


## Nodes que una prova ha creat i no ha alliberat (cal `track()`). Godot pot
## petar en tancar-se si en queda algun amb script.
func _orphans() -> Array[String]:
	var out: Array[String] = []
	for id in Node.get_orphan_node_ids():
		var node := instance_from_id(id) as Node
		if node != null and node.get_parent() == null:
			var script := node.get_script() as Script
			out.append("node orfe: %s «%s» %s" % [
				node.get_class(), node.name, script.resource_path if script != null else ""])
	return out


## Fitxers que toca executar segons els arguments, en ordre alfabètic.
func _selected_files(args: PackedStringArray, broken: Array[String]) -> Array[String]:
	var files: Array[String] = []
	for fname in DirAccess.get_files_at(TESTS_DIR):
		if fname.begins_with("test_") and fname.ends_with(".gd"):
			files.append(fname)
	files.sort()
	if args.is_empty():
		return files

	var chosen: Array[String] = []
	if args.size() == 1 and args[0].contains("/"):
		var block := args[0].get_slice("/", 0).to_int()
		var blocks := args[0].get_slice("/", 1).to_int()
		if blocks < 1 or block < 0 or block >= blocks:
			broken.append("bloc no vàlid: %s" % args[0])
			return chosen
		for i in range(files.size()):
			if i % blocks == block:
				chosen.append(files[i])
		return chosen
	for arg in args:
		var fname := "test_%s.gd" % arg
		if fname in files:
			chosen.append(fname)
		else:
			broken.append("no existeix %s" % fname)
	return chosen
