extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Granada · El Sacromonte. El món surt de `scripts/ciutats/maqueta_granada_sacromonte.gd`.

const MAP_BLOCKS: Array = [
	[-43.3, -3.9, 22.2, 28.4], [3.9, 43.3, 22.2, 28.4], [-43.3, -3.9, 0.2, 6.4], [3.9, 43.3, 0.2, 6.4],
	[-44.7, -5.3, -21.8, -15.6], [5.3, 44.7, -21.8, -15.6], [20.2, 43.0, 47.1, 54.4], [-35.4, -20.2, 47.1, 54.4],
	[-44.7, -37.3, 47.7, 52.3], [-48.0, -2.2, -46.0, -22.0], [2.2, 48.0, -46.0, -22.0], [-48.0, -9.0, -58.0, -46.0], [9.0, 48.0, -58.0, -46.0],
]


func _init() -> void:
	_ciutat("granada_sacromonte", "Granada · El Sacromonte", &"granada", {
		"primary": Color(0.58, 0.40, 0.28), "secondary": Color(0.84, 0.80, 0.72),
		"accent": Color(0.12, 0.40, 0.46), "light": Color(1.00, 0.84, 0.62),
		"glow": Color(1.00, 0.66, 0.34), "dark": Color(0.07, 0.055, 0.05),
	})
	_planol([-48.0, 48.0, -58.0, 62.0], [
		_sala("Puerta del Sacromonte", [-6.0, 6.0, 55.0, 62.0], "Puerta", "street", "Porta que torna a l'Albaicín.", {"icon": "gate"}),
		_sala("Calle Baja", [-48.0, 48.0, 28.4, 47.0], "Calle Baja", "street", "Carrer de baix, amb la primera filera de coves."),
		_sala("Aljibe del Barrio", [6.7, 11.1, 42.0, 46.0], false, "building", "Aljub del barri.", {"reach": 2.0}),
		_sala("Segunda Hilera", [-48.0, 48.0, 6.4, 22.0], "Segunda hilera", "street", "Coves de mitja costa, amb dos miradors."),
		_sala("Tercera Hilera", [-48.0, 48.0, -15.6, 0.0], "Tercera hilera", "street", "Les coves més altes, vigilades des del turó."),
		_sala("Puerta de los Niveles", [-4.2, 4.2, -21.8, -19.1], "Niveles", "building", "Porta que entra dins del turó.", {"icon": "gate", "reach": 2.0}),
		_sala("Galería de Servidores", [-2.0, 2.0, -46.2, -22.0], "Galería", "building", "Coves convertides en galeria de servidors.", {"reach": 0.5}),
		_sala("Laboratorio Oculto", [-9.0, 9.0, -58.0, -46.0], "Laboratorio", "building", "Laboratori que el Tecnat no ensenya a ningú.", {"icon": "factory", "reach": 0.5}),
	], MAP_BLOCKS)
	default_arrival = &"granada_sacromonte_from_granada"
	arrivals = {
		"granada_sacromonte_from_granada": {"position": Vector3(0.0, 0.2, 56.5), "yaw": 0.0},
	}
	_portal(["granada_sacromonte", "granada", 47.8, 48.0, "El Sacromonte"], [0.0, 60.6, "Sortida a l'Albaicín"])
	soundscape = {
		"loops": [
			[&"hum", "ServidorsGaleria", Vector3(0.0, 5.6, -34.0), -13.0, 5.0, 22.0, []],
			[&"hum", "NodeLaboratori", Vector3(0.0, 5.6, -54.0), -12.0, 4.0, 20.0, [], 0.8],
			[&"wind", "VentTuro", Vector3(0.0, 12.0, -20.0), -19.0, 10.0, 60.0, []],
			[&"radio", "RadioCova", Vector3(-18.6, 1.4, 27.0), -20.0, 2.5, 18.0, [[17.0, 23.5]]],
			[&"crowd", "VeusCarrerBaix", Vector3(12.0, 1.6, 40.0), -22.0, 4.5, 26.0, [[8.0, 22.0]]],
			[&"birds", "OcellsMirador", Vector3(-28.0, 5.0, 16.0), -19.0, 5.0, 30.0, [[6.0, 20.0]]],
			[&"crickets", "GrillsCoves", Vector3(24.0, 2.6, 14.0), -18.0, 6.0, 36.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"dog", "GosCoves", Vector3(38.0, 2.6, 16.0), -23.0, 7.0, 60.0, [[19.0, 8.0]], [45.0, 120.0], [0.85, 1.0]],
		],
	}
	_ambient(4303, [Vector3(0.0, 2.4, 42.0), Vector3(0.0, 5.8, -52.0)], [Vector3(-13.0, 3.2, 13.0), Vector3(12.0, 3.2, 14.0)], [[-44.0, 30.0, 44.0, 46.0]])
	light_shafts = [
		{"from": Vector3(0.0, 7.2, -54.0), "to": Vector3(0.0, 4.2, -54.0), "width": 3.0, "density": 0.012, "color": "accent", "emission": 0.016},
	]
	puddles = [Vector3(-10.0, 0.05, 36.0), Vector3(22.0, 0.05, 40.0), Vector3(-28.0, 0.05, 42.0), Vector3(8.0, 0.05, 50.0)]
