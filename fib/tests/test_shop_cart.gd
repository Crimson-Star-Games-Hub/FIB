@tool
extends McpTestSuite
## Proves de `ShopCart`: agrupació per objecte i tipus, ordre d'inserció,
## extracció d'unitats i buidatge. És la lògica pura de la cistella de la
## botiga, sense inventari, estoc ni Vaines.

func suite_name() -> String:
	return "shop_cart"


func test_add_groups_same_item_and_kind() -> void:
	var cart := ShopCart.new()
	assert_eq(cart.add(ShopCart.KIND_BUY, &"bateria", 2), 2)
	assert_eq(cart.add(ShopCart.KIND_BUY, &"bateria", 1), 1)
	assert_eq(cart.count_of(ShopCart.KIND_BUY, &"bateria"), 3,
		"Afegir el mateix objecte ha de sumar unitats")
	assert_eq(cart.entries().size(), 1, "No ha de duplicar la fila")
	assert_eq(cart.total_units(), 3)


func test_buy_and_sell_are_separate() -> void:
	var cart := ShopCart.new()
	cart.add(ShopCart.KIND_BUY, &"bateria", 2)
	cart.add(ShopCart.KIND_SELL, &"bateria", 5)
	assert_eq(cart.count_of(ShopCart.KIND_BUY, &"bateria"), 2)
	assert_eq(cart.count_of(ShopCart.KIND_SELL, &"bateria"), 5)
	assert_eq(cart.entries_of(ShopCart.KIND_BUY).size(), 1)
	assert_eq(cart.entries_of(ShopCart.KIND_SELL).size(), 1)
	assert_eq(cart.total_units(), 7)


func test_add_keeps_insertion_order() -> void:
	var cart := ShopCart.new()
	cart.add(ShopCart.KIND_BUY, &"cervesa", 1)
	cart.add(ShopCart.KIND_BUY, &"bateria", 1)
	cart.add(ShopCart.KIND_BUY, &"cervesa", 1)
	var entries := cart.entries()
	assert_eq(entries.size(), 2)
	assert_eq(StringName(entries[0].item_id), &"cervesa",
		"El primer objecte afegit ha de quedar primer")
	assert_eq(StringName(entries[1].item_id), &"bateria")


func test_remove_decrements_and_drops_empty_rows() -> void:
	var cart := ShopCart.new()
	cart.add(ShopCart.KIND_SELL, &"ferralla", 2)
	assert_eq(cart.remove(ShopCart.KIND_SELL, &"ferralla", 1), 1)
	assert_eq(cart.count_of(ShopCart.KIND_SELL, &"ferralla"), 1)
	assert_eq(cart.remove(ShopCart.KIND_SELL, &"ferralla", 1), 1)
	assert_true(cart.is_empty(), "En quedar a zero, la fila ha de desaparèixer")
	assert_eq(cart.remove(ShopCart.KIND_SELL, &"ferralla", 1), 0,
		"Treure d'una cistella buida no ha de fer res")


func test_clear_empties_everything() -> void:
	var cart := ShopCart.new()
	cart.add(ShopCart.KIND_BUY, &"bateria", 1)
	cart.add(ShopCart.KIND_SELL, &"ferralla", 2)
	cart.clear()
	assert_true(cart.is_empty())
	assert_eq(cart.total_units(), 0)
