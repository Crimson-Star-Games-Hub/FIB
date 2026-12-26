@tool
extends McpTestSuite
## Tests de les accions de joc definides a l'InputMap. Les interaccions del món
## han de passar per `interact`, no per comparacions literals de `KEY_E`.


func suite_name() -> String:
	return "input_actions"


func test_interact_action_exists() -> void:
	assert_true(InputMap.has_action("interact"), "Falta l'acció interact a l'InputMap")
	var events := InputMap.action_get_events("interact")
	assert_gt(events.size(), 0, "interact ha de tenir almenys una tecla")
	var has_e := false
	for event in events:
		if event is InputEventKey:
			var key := event as InputEventKey
			if key.physical_keycode == KEY_E or key.keycode == KEY_E:
				has_e = true
	assert_true(has_e, "interact ha d'incloure la tecla E")
