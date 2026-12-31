extends "res://scripts/location_scene.gd"
## Arrel de les maquetes: col·loca el jugador a l'`ARRIBADA` de la taula i posa l'hora.
## Les maquetes no són a `location_registry.gd`: s'obren des de l'editor amb F6.


func _before_arrival() -> void:
	var sol: Array = get_node("World").call("taula", "SOL", [])
	if not sol.is_empty():
		var sun: DirectionalLight3D = get_node("Sunlight")
		sun.rotation_degrees = Vector3(-float(sol[0]), sol[1], 0.0)
		sun.light_energy = sol[2]


func _after_arrival(_arrival_id: StringName, arrived: bool) -> void:
	var world := get_node("World")
	var clock := get_node_or_null("/root/DayNight")
	if clock != null:
		clock.set("time_of_day", world.call("taula", "HORA", 17.0))
	var at: Array = world.call("taula", "ARRIBADA", [])
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if arrived or player == null or at.is_empty():
		return
	player.global_position = Vector3(at[0], at[1], at[2])
	player.rotation.y = deg_to_rad(at[3])
