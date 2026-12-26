@tool
extends McpTestSuite
## Tests del guard de tancament: l'autoload ha d'existir i el tancament de
## finestra no ha de sortir directament sense confirmació.


func suite_name() -> String:
	return "quit_guard"


func test_autoload_exists_and_disables_auto_quit() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var guard := tree.root.get_node_or_null("QuitGuard")
	assert_true(guard != null, "Falta l'autoload QuitGuard")
	assert_false(tree.auto_accept_quit, "El tancament de finestra ha de passar pel guard")


func test_dialog_is_built() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		skip("No hi ha SceneTree disponible")
		return
	var guard := tree.root.get_node_or_null("QuitGuard")
	assert_true(guard != null, "Falta l'autoload QuitGuard")
	assert_true(guard.has_node("ConfirmacioTancar"), "El guard ha de tenir el diàleg de confirmació")
