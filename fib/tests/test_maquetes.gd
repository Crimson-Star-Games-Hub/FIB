@tool
extends McpTestSuite
## Maquetes de les ciutats futures: cap peça que falti, floti, s'encavalqui o quedi enterrada,
## i totes les portes accessibles a peu des de l'arribada. Per veure'n el detall d'una:
## `audit_maquetes.gd -- <ciutat>`.


func test_every_city_is_clean() -> void:
	var cities := MaquetaCheck.cities()
	assert_true(cities.has("granada"), "Falta la maqueta de Granada")
	var root: Node = Engine.get_main_loop().root
	for city in cities:
		var world := MaquetaCheck.open_world(city, root)
		var check := MaquetaCheck.new()
		assert_eq("\n".join(check.run(world)), "", "%s té defectes" % city)
		# Un interior té menys peces, i cap porta de casa.
		var interior: bool = world.call("taula", "INTERIOR", false)
		assert_true(world.get("posades").size() > (12 if interior else 20), "%s és gairebé buida" % city)
		assert_true(not interior or (world.call("taula", "PASSOS", []) as Array).size() >= 4, "%s: calen quatre PASSOS o més" % city)
		assert_true(interior or check.portes > 5, "%s: massa poques portes accessibles" % city)
		world.free()


func test_tables_have_views_and_arrival() -> void:
	for city in MaquetaCheck.cities():
		var data := (load("res://scripts/ciutats/maqueta_%s.gd" % city) as GDScript).get_script_constant_map()
		for key: String in ["LIMITS", "ARRIBADA", "HORA", "TERRES", "PECES", "FONS", "VISTES"]:
			assert_true(data.has(key), "%s: falta %s" % [city, key])
		assert_true((data["VISTES"] as Dictionary).size() >= 5, "%s: calen cinc vistes o més" % city)
