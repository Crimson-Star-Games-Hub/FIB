extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Casco Viejo.

# --- Plànol de Ciudad Caos · El Casco Viejo (exterior) -----------------------
# Coordenades de `scripts/caos_casco_world.gd` (X −44..+44, Z −42..+92).
# S'hi arriba d'El Arrabal per la riba sud i es creua el riu pel pont. Calle
# Mayor amunt hi ha la plaça del Cardenal, amb la catedral al nord, el Palacio
# Episcopal a ponent, l'Hospital de la Caridad i el Pasaje a llevant, El Coso al
# nord-est, les Adoberías al sud-oest i el pas a l'Ensanche a l'oest.
const MAP_ROOMS: Array = [
	{"name": "Riba Sur", "floor": 0, "x0": -44.0, "x1": 44.0, "z0": 78.0, "z1": 92.0, "label": "Riba Sur", "kind": "street", "desc": "Riba popular del Segura, des d'on s'arriba d'El Arrabal."},
	{"name": "Río Segura Oeste", "floor": 0, "x0": -44.0, "x1": -4.2, "z0": 50.0, "z1": 78.0, "label": "Río Segura", "kind": "terrain", "desc": "Llit gairebé sec del Segura."},
	{"name": "Puente de los Peligros", "floor": 0, "x0": -4.2, "x1": 4.2, "z0": 50.0, "z1": 78.0, "label": "Puente", "icon": "gate", "kind": "street", "desc": "Pont de pedra sobre el Segura."},
	{"name": "Río Segura Este", "floor": 0, "x0": 4.2, "x1": 44.0, "z0": 50.0, "z1": 78.0, "label": false, "kind": "terrain", "desc": "Llit gairebé sec del Segura."},
	{"name": "Paseo del Río", "floor": 0, "x0": -44.0, "x1": 44.0, "z0": 41.4, "z1": 50.0, "label": false, "kind": "street", "desc": "Passeig de la riba nord, al peu de la muralla."},
	{"name": "Portal del Casco", "floor": 0, "x0": -5.3, "x1": 5.3, "z0": 39.6, "z1": 42.0, "label": "Portal", "icon": "gate", "kind": "building", "reach": 3.0, "desc": "Portal sud del Casco Viejo."},
	{"name": "Calle Mayor", "floor": 0, "x0": -3.6, "x1": 3.6, "z0": 17.0, "z1": 39.6, "label": false, "kind": "street", "desc": "Carrer que puja del portal cap a la plaça."},
	{"name": "Plaza del Cardenal", "floor": 0, "x0": -15.0, "x1": 20.8, "z0": -10.0, "z1": 17.0, "label": "Plaza", "icon": "plaza", "kind": "plaza", "desc": "Plaça del Cardenal, centre del Casco Viejo."},
	{"name": "Atrio de la Catedral", "floor": 0, "x0": -44.0, "x1": 16.4, "z0": -38.0, "z1": -10.0, "label": false, "kind": "plaza", "desc": "Atri davant de la catedral."},
	{"name": "Catedral de Santa María", "floor": 0, "x0": -12.5, "x1": 12.5, "z0": -40.5, "z1": -26.5, "label": "Catedral", "icon": "church", "kind": "building", "reach": 3.0, "desc": "Catedral de Santa María, al nord."},
	{"name": "Torre de la Catedral", "floor": 0, "x0": -20.8, "x1": -12.5, "z0": -36.4, "z1": -26.0, "label": false, "kind": "building", "reach": 3.0, "desc": "Campanar de la catedral, que es veu des de tota la ciutat."},
	{"name": "Palacio Episcopal", "floor": 0, "x0": -42.3, "x1": -25.2, "z0": -31.9, "z1": -12.1, "label": "Palacio", "icon": "palace", "kind": "building", "reach": 3.0, "desc": "Palacio Episcopal, a ponent."},
	{"name": "Paso al Ensanche", "floor": 0, "x0": -44.0, "x1": -15.0, "z0": -10.0, "z1": 3.6, "label": false, "kind": "street", "desc": "Pas oest cap a l'Ensanche."},
	{"name": "Calle de las Adoberías", "floor": 0, "x0": -44.0, "x1": -21.5, "z0": 3.6, "z1": 8.0, "label": false, "kind": "street", "desc": "Carrer de les adoberies."},
	{"name": "Barrio de las Adoberías", "floor": 0, "x0": -44.0, "x1": -21.5, "z0": 8.0, "z1": 39.6, "label": "Adoberías", "icon": "factory", "kind": "terrain", "desc": "Barri de les adoberies, al sud-oest."},
	{"name": "Hospital de la Caridad", "floor": 0, "x0": 20.9, "x1": 36.3, "z0": -2.7, "z1": 10.7, "label": "Hospital", "icon": "hospital", "kind": "building", "desc": "Hospital de la Caridad, a llevant."},
	{"name": "Calle del Coso", "floor": 0, "x0": 12.5, "x1": 44.0, "z0": -38.0, "z1": -4.5, "label": false, "kind": "street", "desc": "Carrer que porta a El Coso."},
	{"name": "Pasaje del Cardenal", "floor": 0, "x0": 20.0, "x1": 44.0, "z0": 10.8, "z1": 28.0, "label": "Pasaje", "kind": "building", "reach": 3.0, "desc": "Passatge Art Déco amb reixa, tancat."},
	{"name": "El Coso", "floor": 0, "x0": 16.8, "x1": 37.2, "z0": -35.2, "z1": -14.8, "label": "El Coso", "icon": "arena", "kind": "building", "desc": "El Coso, al nord-est."},
]

## Edificis on no s'entra, `[x0, x1, z0, z1]`: surten de `caos_casco_blocks.gd`.
const MAP_BLOCKS: Array = [
	[-21.5, -3.6, 17.0, 39.6], [3.6, 20.0, 17.0, 28.0], [3.6, 46.0, 28.0, 39.6], [-21.5, -15.0, 3.6, 14.4],
	[-46.0, -44.0, 4.0, 41.0], [-46.0, -44.0, -38.0, -10.0], [-46.0, -12.6, -44.0, -40.5], [13.0, 39.0, -44.0, -38.0],
	[39.0, 46.0, -44.0, -13.5], [44.0, 46.0, -13.5, -4.5], [36.8, 46.0, -4.5, 10.8], [-34.0, -7.0, 92.0, 94.0],
	[7.0, 34.0, 92.0, 94.0],
]


func _init() -> void:
	id = "caos_casco"
	scene = "res://scenes/caos_casco.tscn"
	title = "CASCO VIEJO"
	card_title = "Ciudad Caos · El Casco Viejo"
	zone = "caos_casco"
	weather_zone = "casco"
	ambience = &"city"
	# Barri antic: el riu, la campana i els coloms; la gent, cap a El Coso.
	soundscape = {
		"loops": [
			[&"water", "SeguraPonent", Vector3(-20.0, -3.4, 66.0), -15.0, 6.0, 38.0, [], 0.92],
			[&"water", "SeguraLlevant", Vector3(20.0, -3.4, 66.0), -15.0, 6.0, 38.0, [], 1.0],
			[&"pigeons", "ColomsPlaza", Vector3(-4.0, 3.0, 2.0), -19.0, 5.0, 32.0, [[7.0, 20.0]]],
			[&"crowd", "GraderiaCoso", Vector3(27.0, 4.0, -25.0), -16.0, 7.0, 44.0, [[17.0, 23.0]]],
			[&"drip", "BassesAdoberia", Vector3(-28.2, 0.6, 18.0), -18.0, 3.0, 18.0, []],
			[&"radio", "RadioCalleMayor", Vector3(4.2, 6.4, 31.0), -20.0, 2.5, 20.0, [[17.0, 23.5]]],
			[&"neon", "NeoPasaje", Vector3(22.4, 3.6, 13.2), -20.0, 3.0, 18.0, [[18.0, 6.0]]],
			[&"wires", "VentPont", Vector3(0.0, 4.0, 64.0), -21.0, 8.0, 44.0, []],
			[&"crickets", "GrillsRibera", Vector3(-26.0, -2.4, 57.0), -17.0, 5.0, 36.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"raven", "CorbTorre", Vector3(-15.6, 20.0, -31.2), -15.0, 9.0, 70.0, [[7.0, 20.0]], [18.0, 60.0], [0.9, 1.05]],
			[&"cough", "TosCaridad", Vector3(21.0, 1.6, 7.0), -20.0, 3.0, 16.0, [], [16.0, 50.0], [0.85, 1.0]],
			[&"drop", "GotesPont", Vector3(0.0, -2.6, 60.5), -12.0, 4.0, 26.0, [], [2.0, 7.0], [0.85, 1.15]],
			[&"iron", "PersianaMayor", Vector3(-4.0, 5.0, 24.0), -20.0, 4.0, 22.0, [], [20.0, 55.0], [0.6, 0.8]],
		],
		# La campana de la catedral toca al matí, al migdia i al vespre.
		"chimes": [
			[&"bell", "CampanaCatedral", Vector3(-15.6, 18.0, -31.2), -9.0, 14.0, 160.0, {7: 3, 12: 5, 20: 3}],
		],
	}
	provincial = &"ciudad_caos"
	default_arrival = &"caos_casco_from_arrabal"

	map = {
		"name": "Ciudad Caos · El Casco Viejo",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -42.0, "z1": 92.0},
		"rooms": MAP_ROOMS,
		"blocks": MAP_BLOCKS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# El Casco Viejo (Fase 2): s'hi arriba del portal nord d'El Arrabal per la
		# riba sud del Segura i es torna pel mateix lloc. L'Hospital de la Caridad i El Coso
		# són interiors amb porta pròpia al Casco.
		"caos_casco_from_arrabal": {
			"position": Vector3(0.0, 0.2, 86.0),
			"yaw": 0.0,
		},
		"caos_casco_from_caridad": {
			"position": Vector3(19.4, 0.2, 4.0),
			"yaw": PI * 0.5,
		},
		"caos_casco_from_coso": {
			"position": Vector3(27.0, 0.2, -13.2),
			"yaw": PI,
		},
		"caos_casco_from_ensanche": {
			"position": Vector3(-40.0, 0.2, -3.0),
			"yaw": -PI * 0.5,
		},
	}
	portals = [
		{
			"id": "arrabal_casco",
			"a": {"map": "caos_arrabal", "floor": 0, "x": 0.0, "z": -36.5, "label": "Casco Viejo"},
			"b": {"map": "caos_casco", "floor": 0, "x": 0.0, "z": 90.0, "label": "Sortida a El Arrabal"},
		},
	]

	palette = {
		"name": "Ciudad Caos · El Casco Viejo",
		"colors": {
			"primary": Color(0.42, 0.36, 0.29), "secondary": Color(0.36, 0.27, 0.20),
			"accent": Color(0.56, 0.20, 0.14), "light": Color(0.98, 0.86, 0.66),
			"glow": Color(1.00, 0.70, 0.38), "dark": Color(0.075, 0.065, 0.055),
		},
	}
	zone_aliases = ["casco", "casco_viejo"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(-2.9, 5.4, 24.0), "to": Vector3(-2.9, 0.2, 24.0), "width": 3.4, "density": 0.011, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 5.2, 36.0), "to": Vector3(0.0, 0.2, 36.0), "width": 3.0, "density": 0.010, "color": "light", "emission": 0.012},
		{"from": Vector3(12.6, 5.2, 12.6), "to": Vector3(12.6, 0.2, 12.6), "width": 2.6, "density": 0.010, "color": "glow", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalCatedralCasco", "pos": Vector3(0.0, 8.0, -19.5), "target": Vector3(0.0, 3.0, -27.0), "color": "glow", "energy": 1.2, "range": 26.0, "angle": 52.0, "projector": &"street", "volumetric": 1.1},
		{"name": "FocalPlazaCasco", "pos": Vector3(0.0, 6.5, 8.0), "target": Vector3(0.0, 0.0, 8.0), "color": "light", "energy": 1.0, "range": 20.0, "angle": 58.0, "projector": &"street", "volumetric": 1.0},
	]
	ambient_life = {
		"seed": 4205, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 18, "insect_radius": 4.5,
		"dust_centers": [Vector3(-8.0, 3.4, 8.0), Vector3(16.0, 3.0, 8.0),
			Vector3(0.0, 3.2, 30.0), Vector3(-30.0, 2.8, 18.0)],
		"insect_centers": [Vector3(-28.0, 1.0, 18.0), Vector3(18.0, 1.0, 8.0),
			Vector3(-6.0, 1.0, -18.0)],
	}
	decals = {
		"seed": 1205, "exterior": true, "floors": 30,
		"floor_rects": [[-14.5, -24.0, 16.0, 16.5], [-3.0, 17.0, 3.0, 49.0],
			[18.0, -13.0, 40.0, -5.0], [-43.0, -8.0, -22.0, 36.0],
			[-40.0, 43.0, 40.0, 49.0], [-40.0, 79.0, 40.0, 90.0]],
		"floor_kinds": ["damp_stain", "crack", "moss_patch", "oil_stain",
			"blood_stain", "crack", "damp_stain", "moss_patch"],
	}
	dressing = {
		"seed": 3205, "exterior": true,
		"floor_rects": [[-14.5, -24.0, 16.0, 16.5], [-3.0, 17.0, 3.0, 49.0],
			[18.0, -13.0, 40.0, -5.0], [-40.0, 79.0, 40.0, 90.0], [-44.0, 4.0, -24.0, 32.0]],
		"papers": 9, "cables": 0, "weeds": 12, "tarps": 2, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-8.0, 0.05, 12.0), Vector3(0.0, 0.05, 30.0),
		Vector3(14.0, 0.05, 5.0), Vector3(-18.0, 0.05, -18.0),
		Vector3(21.0, 0.05, -10.0), Vector3(-28.0, 0.05, 22.0),
	]
