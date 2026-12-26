@tool
extends McpTestSuite
## Tests de la pila de modals de `GameState`: evita que inventari, botiga,
## diàleg i càrrega es puguin obrir els uns sobre els altres.


func suite_name() -> String:
	return "modal_stack"


func setup() -> void:
	GameState.clear_modals()


func teardown() -> void:
	GameState.clear_modals()


func test_stack_keeps_open_until_empty() -> void:
	assert_false(GameState.modal_open, "Al començar no hi ha d'haver cap modal")
	GameState.push_modal(&"inventory")
	assert_true(GameState.modal_open)
	assert_eq(GameState.modal_owner(), &"inventory")
	GameState.push_modal(&"shop")
	assert_eq(GameState.modal_owner(), &"shop")
	assert_true(GameState.pop_modal(&"inventory"), "Inventari ha de sortir de la pila")
	assert_true(GameState.modal_open, "La botiga encara ha de bloquejar el joc")
	assert_eq(GameState.modal_owner(), &"shop")
	assert_true(GameState.pop_modal(&"shop"))
	assert_false(GameState.modal_open, "Sense propietaris el joc es desbloqueja")


func test_duplicate_owner_is_idempotent() -> void:
	GameState.push_modal(&"inventory")
	GameState.push_modal(&"inventory")
	assert_eq(GameState.modal_owner(), &"inventory")
	assert_true(GameState.pop_modal(&"inventory"))
	assert_false(GameState.modal_open)


func test_pop_unknown_owner_returns_false() -> void:
	assert_false(GameState.pop_modal(&"nonexistent"))
	assert_false(GameState.modal_open)


func test_legacy_bool_assignments() -> void:
	GameState.modal_open = true
	assert_true(GameState.modal_open)
	assert_true(GameState.has_modal(&"generic"))
	GameState.modal_open = false
	assert_false(GameState.modal_open)


func test_clear_modals() -> void:
	GameState.push_modal(&"inventory")
	GameState.push_modal(&"dialogue")
	GameState.clear_modals()
	assert_false(GameState.modal_open)
	assert_eq(GameState.modal_owner(), &"")
