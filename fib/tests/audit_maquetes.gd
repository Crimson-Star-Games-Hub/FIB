extends SceneTree
## Comprova les maquetes de ciutat sense mirar-les i n'escriu els defectes. Què vol dir
## cada paraula és a `scripts/ciutats/maqueta_check.gd`.
##   godot --headless --path fib --script res://tests/audit_maquetes.gd -- granada [altres...]
## Sense arguments les passa totes. El codi de sortida és el nombre de defectes.


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var cities := OS.get_cmdline_user_args()
	if cities.is_empty():
		cities = MaquetaCheck.cities()
	var total := 0
	for city in cities:
		print("== ", city)
		if not city in MaquetaCheck.cities():
			printerr("No hi ha cap maqueta amb aquest nom")
			total += 1
			continue
		var world := MaquetaCheck.open_world(city, root)
		await process_frame
		var check := MaquetaCheck.new()
		for line in check.run(world):
			print(line)
		total += check.defectes.size()
		print("%d peces, %d triangles, %d portes accessibles" % [world.get("posades").size(), check.triangles, check.portes])
		world.free()
	print("DEFECTES %d" % total)
	quit(mini(total, 100))
