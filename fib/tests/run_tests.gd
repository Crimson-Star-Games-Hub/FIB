extends SceneTree
## Executa tots els tests de res://tests sense l'editor ni el pont MCP.
## Ús: godot --headless --path . --script res://tests/run_tests.gd
## Sortida: resum per consola i codi de sortida 0 si tot passa.

func _initialize() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	var suites: Array = []
	var dir := DirAccess.open("res://tests")
	if dir == null:
		printerr("No puc obrir res://tests")
		quit(1)
		return
	dir.list_dir_begin()
	var fname := dir.get_next()
	while not fname.is_empty():
		if fname.begins_with("test_") and fname.ends_with(".gd"):
			var script = load("res://tests/" + fname)
			if script != null and script.can_instantiate():
				var inst = script.new()
				if inst is McpTestSuite:
					suites.append(inst)
		fname = dir.get_next()
	suites.sort_custom(func(a, b): return a.suite_name() < b.suite_name())

	var runner := McpTestRunner.new()
	var results: Dictionary = runner.run_suites(suites, "", "", {}, true)
	print("")
	print("=== Tests: %d total · %d correctes · %d fallats · %d saltats ===" % [
		results.total, results.passed, results.failed, results.skipped
	])
	if results.has("failures"):
		for f in results.failures:
			printerr("FALLA [%s / %s]: %s" % [f.suite, f.test, f.message])
	quit(0 if results.failed == 0 else 1)
