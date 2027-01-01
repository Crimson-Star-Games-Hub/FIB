extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: Puerto Hundido · El Cabanyal i La Isla. El món surt de `scripts/ciutats/maqueta_puerto_hundido.gd`.

const MAP_BLOCKS: Array = [
	[5.9, 18.0, 29.4, 33.5], [-16.6, -7.8, 25.3, 33.9], [-16.6, -7.0, 16.6, 25.2], [-16.7, -8.0, 8.1, 16.3],
	[-16.5, -7.6, -9.7, -0.8], [-16.6, -7.0, -18.5, -9.9], [-16.6, -7.8, -27.2, -18.6], [7.0, 16.6, 18.6, 27.2],
	[6.9, 16.7, 10.1, 18.6], [7.8, 16.6, -6.3, 2.3], [-26.6, -17.0, 25.3, 33.9], [-25.8, -17.0, 16.6, 25.2],
	[-25.8, -17.0, 7.9, 16.5], [-26.7, -16.9, -9.5, -1.0], [-25.8, -17.0, -18.5, -9.9], [-26.6, -17.0, -27.2, -18.6],
	[-35.0, -27.0, -6.2, -2.2], [-46.6, -34.6, -0.6, 7.4], [-46.6, -34.6, -13.0, -5.0], [-33.7, -29.5, -22.6, -10.5],
	[-45.0, -41.8, 26.0, 29.2], [23.7, 38.6, -2.1, 4.9], [17.3, 26.2, 10.3, 19.2], [17.0, 25.8, 19.1, 27.7],
	[32.5, 39.5, 10.4, 37.2], [19.2, 32.0, 32.6, 40.6], [-26.3, -13.7, -41.2, -28.8], [34.5, 44.8, -38.9, -29.7],
]


func _init() -> void:
	_ciutat("puerto_hundido", "Puerto Hundido · El Cabanyal i La Isla", &"puerto_hundido", {
		"primary": Color(0.36, 0.46, 0.46), "secondary": Color(0.74, 0.62, 0.46),
		"accent": Color(0.12, 0.42, 0.48), "light": Color(1.00, 0.88, 0.70),
		"glow": Color(1.00, 0.74, 0.44), "dark": Color(0.05, 0.06, 0.065),
	})
	title = "PUERTO HUNDIDO"
	_planol([-48.0, 48.0, -63.0, 46.0], [
		_sala("Estació dels Tarongers", [-16.5, 16.5, 35.9, 43.3], "Estació", "building", "Façana de l'estació, per on s'arriba en barca.", {"icon": "gate", "reach": 2.0}),
		_sala("Carrer Major", [-7.0, 7.0, -28.0, 35.9], "Carrer Major", "street", "Carrer d'aigua amb una passera al mig."),
		_sala("Canal dels Pescadors", [-34.6, -26.7, -28.0, 20.0], "Canal", "street", "Segon canal, amb sínia i barraques."),
		_sala("Rai de la Salaó", [-46.0, -28.0, 19.0, 33.9], "La salaó", "plaza", "Rai de bidons on se sala peix."),
		_sala("Vaixell Encallat", [8.3, 40.6, -21.9, -6.9], "El vaixell", "building", "Un portacontenidors partit entre les cases.", {"reach": 3.0}),
		_sala("Far Curt", [39.2, 47.2, -4.9, 3.1], false, "building", "Far a la vora de la mar.", {"icon": "tower", "reach": 2.0}),
		_sala("La Isla", [-47.0, 47.0, -41.5, -28.0], "La Isla", "plaza", "Terra ferma, amb el lloc de la Confederació."),
		_sala("Llotja de la Seda", [-45.2, -9.7, -56.2, -41.8], "La Llotja", "building", "La Llotja, on ara es canvia i es ven.", {"icon": "market", "reach": 2.0}),
		_sala("El Micalet", [-5.4, 5.4, -51.4, -40.1], "Micalet", "building", "Torre campanar, la més alta de la ciutat.", {"icon": "church", "reach": 2.0}),
		_sala("Mercat Central", [11.9, 36.1, -55.9, -39.3], "Mercat", "building", "Mercat de ferro i ceràmica.", {"icon": "market", "reach": 2.0}),
	], MAP_BLOCKS)
	people = "res://scripts/puerto_hundido_spawner.gd"
	default_arrival = &"fast_travel_puerto_hundido"
	# El camió espera a terra ferma: aquí el traginer recull els viatgers amb barca.
	caravan = {"position": Vector3(1.15, 0.65, 37.9), "yaw": PI * 0.5, "look": 6103}
	parking = {"position": Vector3(-4.0, 0.6, 39.2), "yaw": 0.0}
	# La via arriba pel mar, sobre un pont de fusta, i el tren s'atura davant de l'arc de llevant.
	train = {"position": Vector3(6.0, 0.6, 45.6), "yaw": 0.0, "arrival": "tren_puerto_hundido", "trestle": Vector2(-70.0, 12.0)}
	arrivals = {
		"tren_puerto_hundido": {"position": Vector3(4.25, 0.8, 39.2), "yaw": 0.0},
		"fast_travel_puerto_hundido": {"position": Vector3(0.0, 0.8, 39.0), "yaw": 0.0},
		"puerto_hundido_from_cauce": {"position": Vector3(0.0, 0.8, -56.6), "yaw": PI},
		"puerto_hundido_from_dique": {"position": Vector3(41.4, 0.8, -48.0), "yaw": PI * 0.5},
		"puerto_hundido_from_llotja": {"position": Vector3(-36.8, 0.8, -38.4), "yaw": PI},
	}
	_cami(0.0, 42.5)
	soundscape = {
		"loops": [
			[&"water", "AiguaCarrerMajor", Vector3(0.0, 0.6, 10.0), -14.0, 5.0, 34.0, []],
			[&"water", "AiguaMar", Vector3(42.0, 0.6, 12.0), -10.0, 5.0, 34.0, []],
			[&"water", "AiguaCanal", Vector3(-30.0, 0.6, -8.0), -15.0, 5.0, 34.0, []],
			[&"machine", "BombeigIlla", Vector3(38.6, 2.0, -34.2), -17.0, 5.0, 34.0, []],
			[&"market_chatter", "MercatFlotant", Vector3(3.0, 1.8, 11.0), -19.0, 5.0, 34.0, [[7.0, 21.0]]],
			[&"fire", "FocSalao", Vector3(-38.8, 1.4, 26.0), -15.0, 5.0, 34.0, []],
			[&"wind", "VentMar", Vector3(44.0, 6.0, 20.0), -18.0, 5.0, 34.0, []],
			[&"insects", "InsectesCanal", Vector3(-36.0, 1.6, -22.0), -19.0, 5.0, 34.0, [[19.0, 7.0]]],
		],
		"calls": [
			[&"raven", "CorbVaixell", Vector3(18.0, 10.0, -14.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
			[&"bell", "CampanaMicalet", Vector3(0.0, 34.0, -46.0), -20.0, 5.0, 44.0, [[7.0, 21.0]], [20.0, 60.0], [0.9, 1.05]],
		],
	}
	_ambient(4321, [Vector3(0.0, 2.0, -34.0), Vector3(0.0, 2.0, 10.0)], [Vector3(-36.0, 1.4, -22.0)], [[-44.0, -40.0, 44.0, -30.0]])
	light_shafts = [
		{"from": Vector3(24.0, 12.0, -47.6), "to": Vector3(24.0, 1.0, -47.6), "width": 5.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
	puddles = [Vector3(6.0, 0.6, -36.0), Vector3(-8.0, 0.6, -33.0), Vector3(16.0, 0.6, -36.5), Vector3(-30.0, 0.6, -37.0)]
