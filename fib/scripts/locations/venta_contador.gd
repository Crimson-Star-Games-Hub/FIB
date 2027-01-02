extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: **Venta del Contador**, al port, a mig camí entre Ciudad Caos i Granada. El món surt de
## `scripts/travel/road/lloc_venta_contador.gd`. És on mor l'Alcalde (vegeu `venta_contador_spawner.gd`).


func _init() -> void:
	_ciutat("venta_contador", "Venta del Contador", &"venta_contador", {
		"primary": Color(0.74, 0.71, 0.64), "secondary": Color(0.55, 0.42, 0.30),
		"accent": Color(0.52, 0.22, 0.14), "light": Color(1.00, 0.84, 0.62),
		"glow": Color(1.00, 0.62, 0.30), "dark": Color(0.08, 0.06, 0.05),
	})
	title = "VENTA DEL CONTADOR"
	ambience = &"exterior"
	footsteps = &"sand"
	_planol([-40.0, 40.0, -72.0, 72.0], [
		_sala("Venta", [18.0, 26.0, -10.0, 10.0], "Venta", "building", "Parets de calç, una barra i una llar. La meitat de migdia fa generacions que no té teulada."),
		_sala("Era", [5.0, 18.0, -20.0, 16.0], "Era", "plaza", "L'era de davant de la casa, amb el pou i l'abeurador. Aquí para la caravana."),
		_sala("Corral", [26.0, 34.0, -10.0, 11.0], "Corral", "plaza", "El corral del darrere. La tàpia dona al barranc."),
		_sala("Aparcament", [5.0, 34.0, 16.0, 36.0], "Carros", "plaza", "On deixen els carros els que fan nit."),
		_sala("Carretera", [-5.0, 5.0, -72.0, 72.0], "Carretera", "street", "Al nord baixa cap a Granada; al sud, cap a Ciudad Caos i El Raso."),
		_sala("Port", [-40.0, -5.0, -72.0, 72.0], false, "street", "Vessant d'espart i oliveres velles."),
	], [])
	_cami(0.0, 69.0)
	map["camins"].append({"floor": 0, "x": 0.0, "z": -69.0, "label": "Camí cap a fora"})
	default_arrival = &"fast_travel_venta_contador"
	people = "res://scripts/venta_contador_spawner.gd"
	caravan = {"position": Vector3(7.4, 0.05, 12.6), "yaw": -PI * 0.5, "look": 4112}
	parking = {"position": Vector3(9.0, 0.05, 25.0), "yaw": 0.0}
	parking_more = [[13.5, 0.05, 25.0, 0.0], [18.0, 0.05, 25.0, 0.0], [22.5, 0.05, 25.0, 0.0],
		[27.0, 0.05, 25.0, 0.0], [31.5, 0.05, 25.0, 0.0]]
	arrivals = {"fast_travel_venta_contador": {"position": Vector3(0.0, 0.2, 48.0), "yaw": 0.0}}
	quest_areas = [["venta_alcalde", Vector3(15.0, 0.5, 3.6), 6.0]]
	soundscape = {
		"loops": [
			["wind", "VentPort", Vector3(0.0, 6.0, 0.0), -15.0, 8.0, 70.0, []],
			["wind", "VentTeulada", Vector3(22.0, 4.0, 7.0), -18.0, 3.0, 22.0, []],
			["birds", "OcellsEra", Vector3(14.0, 4.0, -14.0), -21.0, 5.0, 36.0, [[6.0, 20.0]]],
		],
		"calls": [["iron", "PolitjaPou", Vector3(10.5, 2.4, -10.5), -22.0, 4.0, 30.0, [], [40.0, 110.0], [0.9, 1.05]]],
	}
	_ambient(4112, [Vector3(12.0, 1.6, 2.0), Vector3(22.0, 2.0, 6.0)], [Vector3(15.6, 1.2, -16.6)], [[-4.0, -24.0, 4.0, 40.0]])
	light_shafts = [{"from": Vector3(22.0, 6.0, 7.0), "to": Vector3(21.0, 0.1, 6.0), "width": 2.6, "density": 0.012,
		"color": "light", "emission": 0.02}]
