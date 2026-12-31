extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Puerto Hundido · El Cauce. El món surt de `scripts/ciutats/maqueta_puerto_hundido_cauce.gd`.

const MAP_BLOCKS: Array = [
	[22.0, 30.0, 16.1, 20.1], [-33.2, -23.7, -0.6, 6.6], [-46.1, -35.7, -11.5, -1.2], [-46.4, -36.6, 11.2, 20.8],
	[-16.6, -12.3, -11.3, -5.9], [-16.6, -7.7, 48.0, 56.9], [7.7, 16.3, 48.2, 57.0], [16.7, 25.3, 47.4, 57.0],
	[-25.3, -16.7, 47.4, 57.0], [-34.3, -25.7, 48.2, 57.0], [25.9, 34.1, 48.4, 57.1], [37.0, 45.0, 46.0, 58.0],
	[-42.4, -33.9, 30.7, 40.5], [8.0, 20.1, 39.7, 43.8], [-22.3, -13.7, -42.4, -33.6], [-31.3, -22.7, -42.4, -32.8],
	[-40.3, -31.7, -42.4, -33.6], [13.7, 22.3, -42.4, -32.8], [22.7, 31.3, -42.4, -33.6], [31.9, 40.1, -42.5, -33.8],
]


func _init() -> void:
	_ciutat("puerto_hundido_cauce", "Puerto Hundido · El Cauce", &"puerto_hundido", {
		"primary": Color(0.36, 0.46, 0.46), "secondary": Color(0.74, 0.62, 0.46),
		"accent": Color(0.12, 0.42, 0.48), "light": Color(1.00, 0.88, 0.70),
		"glow": Color(1.00, 0.74, 0.44), "dark": Color(0.05, 0.06, 0.065),
	})
	_planol([-52.0, 52.0, -59.0, 67.0], [
		_sala("Riba Sud", [-46.0, 46.0, 44.0, 67.0], "Riba sud", "street", "Cases de rajola a la vora del llit inundat."),
		_sala("Pas del Cauce", [-5.0, 5.0, -31.0, 44.0], "Passera", "street", "Passera d'autobusos i bidons que creua l'aigua."),
		_sala("Museu de Costelles", [14.8, 41.7, -9.9, 10.4], "El Museu", "building", "El museu blanc, mig enfonsat.", {"icon": "palace", "reach": 2.0}),
		_sala("Arena de Fang", [-46.0, -10.0, -12.0, 22.0], "L'Arena", "plaza", "Banc de fang on la Horda lluita amb un toro de ferralla.", {"icon": "camp"}),
		_sala("Torres de Serrans", [-11.7, 11.7, -48.9, -35.3], "Serrans", "building", "Porta de la ciutat vella.", {"icon": "gate", "reach": 2.0}),
		_sala("Riba Nord", [-46.0, 46.0, -59.0, -31.0], "Riba nord", "street", "Les primeres cases de la ciutat vella."),
	], MAP_BLOCKS)
	default_arrival = &"puerto_hundido_cauce_from_puerto_hundido"
	arrivals = {
		"puerto_hundido_cauce_from_puerto_hundido": {"position": Vector3(0.0, 0.8, 60.0), "yaw": 0.0},
	}
	_portal(["puerto_hundido_cauce", "puerto_hundido", 0.0, -60.6, "El Cauce"], [0.0, 64.6, "Sortida al Cabanyal"])
	soundscape = {
		"loops": [
			[&"water", "AiguaEix", Vector3(0.0, 0.6, 10.0), -14.0, 5.0, 34.0, []],
			[&"water", "AiguaMuseu", Vector3(28.0, 0.6, 0.0), -13.0, 5.0, 34.0, []],
			[&"fire", "FocArena", Vector3(-20.0, 1.4, 18.0), -14.0, 5.0, 34.0, []],
			[&"crowd", "VeusArena", Vector3(-29.0, 2.0, 3.0), -18.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"insects", "InsectesCanyis", Vector3(-26.0, 1.6, 28.0), -18.0, 5.0, 34.0, [[19.0, 7.0]]],
			[&"wind", "VentLlit", Vector3(20.0, 5.0, 26.0), -19.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"raven", "CorbMuseu", Vector3(28.0, 12.0, 0.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"iron", "FerrosArena", Vector3(-20.6, 1.6, -8.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4322, [Vector3(0.0, 2.0, 54.0), Vector3(-29.0, 2.6, 3.0)], [Vector3(-24.0, 1.4, 26.0)], [[-44.0, 58.5, 44.0, 63.0]])
	light_shafts = [
		{"from": Vector3(28.0, 10.0, 0.0), "to": Vector3(28.0, 1.0, 0.0), "width": 6.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(-5.0, 0.55, 58.0), Vector3(6.0, 0.55, 60.0), Vector3(-14.0, 0.55, 60.0), Vector3(20.0, 0.55, 60.0)]
