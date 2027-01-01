extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Hospital Universitari de Terrassa (exterior del campus).
## El món surt de `scripts/ciutats/maqueta_hospital_universitari.gd`.

const MAP_BLOCKS: Array = [
	[-38.1, 38.1, -60.0, -46.0], [-6.0, 38.1, -46.0, -44.0], [-22.0, 14.0, -44.0, -35.0],
	[15.8, 41.0, -22.1, -5.9], [-39.4, -18.9, -20.1, -8.3], [-43.3, -32.7, 11.7, 20.3],
]


func _init() -> void:
	_ciutat("hospital_universitari", "Hospital Universitari de Terrassa", &"hospital_universitari", {
		"primary": Color(0.62, 0.64, 0.58), "secondary": Color(0.66, 0.68, 0.62),
		"accent": Color(0.16, 0.36, 0.44), "light": Color(1.00, 0.94, 0.82),
		"glow": Color(1.00, 0.80, 0.52), "dark": Color(0.07, 0.07, 0.06),
	})
	_planol([-54.0, 54.0, -72.0, 68.0], [
		_sala("Edifici principal", [-38.1, 38.1, -60.0, -32.0], "Hospital", "building", "L'hospital: un bloc de nou plantes amb les de dalt esfondrades a ponent i a llevant. S'hi entra pel mig, sota el cos d'aletes.", {"icon": "hospital", "reach": 2.0}),
		_sala("Explanada d'accés", [-14.0, 14.0, -33.0, 30.0], "Accés", "plaza", "Explanada davant la porta, amb la bandera de Terra Lliure i la badia d'ambulàncies a ponent."),
		_sala("Aparcament", [15.8, 41.0, -22.1, -5.9], "Aparcament", "building", "Estructura d'aparcament annexa, a llevant.", {"reach": 2.0}),
		_sala("Magatzem de servei", [-39.4, -18.9, -20.1, -8.3], "Magatzem", "building", "Magatzem i moll de subministraments, a ponent.", {"reach": 2.0}),
		_sala("Instal·lacions", [-43.3, -32.7, 11.7, 25.5], "Instal·lacions", "building", "Subestació i grup electrogen del campus.", {"reach": 2.5}),
		_sala("Vial d'accés", [-54.0, 54.0, 30.0, 68.0], false, "street", "Camí asfaltat que baixa cap a la carretera de Barcelona."),
	], MAP_BLOCKS)
	_cami(0.0, 65.5)
	default_arrival = &"fast_travel_hospital_universitari"
	people = "res://scripts/hospital_universitari_spawner.gd"
	quest_areas = [[&"hospital_campus", Vector3(0.0, 0.2, 0.0), 7.0],
		[&"hospital_magatzem", Vector3(-28.0, 0.0, -15.0), 6.0]]
	parking = {"position": Vector3(-8.5, -0.16, 40.0), "yaw": 0.0}
	parking_more = [[8.5, -0.16, 40.0, 0.0]]
	arrivals = {
		"fast_travel_hospital_universitari": {"position": Vector3(0.0, 0.2, 60.0), "yaw": 0.0},
		"hospital_universitari_from_interior": {"position": Vector3(-4.0, 0.2, -31.8), "yaw": 0.0},
	}
	soundscape = {
		"loops": [
			["wind", "VentCampus", Vector3(0.0, 8.0, 20.0), -19.0, 5.0, 38.0, []],
			["wind", "VentEsfondrament", Vector3(-31.0, 14.0, -44.0), -17.0, 6.0, 40.0, []],
			["generator", "GrupElectrogen", Vector3(-33.0, 1.5, 24.0), -19.0, 5.0, 34.0, []],
			["hum", "Subestacio", Vector3(-38.0, 2.0, 16.0), -20.0, 5.0, 30.0, []],
			["fountain", "FontAcces", Vector3(-8.0, 1.5, -24.0), -18.0, 5.0, 30.0, []],
			["birds", "OcellsExplanada", Vector3(12.0, 4.0, -10.0), -20.0, 5.0, 36.0, [[6.0, 20.0]]],
			["crowd", "VeusAcces", Vector3(-3.0, 1.8, -34.0), -20.0, 5.0, 32.0, [[7.0, 21.0]]],
		],
		"calls": [
			["iron", "FerrosVial", Vector3(0.0, 2.0, 55.0), -21.0, 5.0, 44.0, [], [35.0, 90.0], [0.9, 1.05]],
		],
	}
	_ambient(4346, [Vector3(0.0, 2.6, -20.0), Vector3(-4.0, 2.0, -30.0), Vector3(-30.0, 4.0, -40.0)], [Vector3(14.0, 1.4, -8.0)], [[-6.0, 30.0, 6.0, 60.0]])
	light_shafts = [
		{"from": Vector3(0.0, 14.0, -30.0), "to": Vector3(0.0, 0.1, -30.0), "width": 6.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(2.0, -0.27, 44.0), Vector3(-3.0, -0.11, 18.0)]
