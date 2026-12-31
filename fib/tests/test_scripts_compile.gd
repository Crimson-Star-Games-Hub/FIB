@tool
extends McpTestSuite
## Tots els scripts del joc han de compilar. Un script trencat no atura cap altra prova: l'escena es
## carrega a mitges i el jugador s'hi troba el forat (va passar amb els cadàvers del clavegueram).

const FOLDERS := ["res://scripts", "res://tools"]


func suite_name() -> String:
	return "scripts_compile"


func test_every_script_compiles() -> void:
	var broken: Array[String] = []
	var count := 0
	var pending: Array[String] = []
	pending.assign(FOLDERS)
	while not pending.is_empty():
		var folder: String = pending.pop_back()
		for name in DirAccess.get_directories_at(folder):
			pending.append(folder.path_join(name))
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".gd"):
				count += 1
				var script := load(folder.path_join(file)) as GDScript
				if script == null or not script.can_instantiate():
					broken.append(folder.path_join(file))
	assert_gt(count, 400, "S'han de trobar els scripts del joc")
	assert_eq(broken.size(), 0, "No compilen: %s" % ", ".join(broken))
