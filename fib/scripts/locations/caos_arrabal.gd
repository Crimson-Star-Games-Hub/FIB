extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Arrabal.

# --- Plànol de Ciudad Caos · El Arrabal (exterior) ---------------------------
# Coordenades de `scripts/caos_arrabal_world.gd` (X −44..+44, Z −38..+46).
# El jugador arriba pel sud (Control de la Carretera) i puja per l'avinguda cap
# al pas del nord: mercat, Cobertizo i pista a ponent; plaça, Posada i
# barraques a llevant.
const MAP_ROOMS: Array = [
	{"name": "Control de la Carretera", "floor": 0, "x0": -11.5, "x1": 14.5, "z0": 32.0, "z1": 43.2, "label": "Control", "icon": "gate", "kind": "street", "desc": "Control d'accés a Ciudad Caos, al sud, amb l'autobús encallat."},
	{"name": "Carrer de la Carretera", "floor": 0, "x0": -11.5, "x1": 17.4, "z0": -9.0, "z1": 32.0, "label": false, "kind": "street", "desc": "Avenida de la Fama, que puja del control cap al mercat."},
	{"name": "Carrer dels Baixos", "floor": 0, "x0": -44.0, "x1": -11.5, "z0": -15.0, "z1": 30.2, "label": false, "kind": "street", "desc": "Carrers de ponent, entre els blocs, el Cobertizo i el mercat."},
	{"name": "Pista del Solar", "floor": 0, "x0": -34.0, "x1": -9.2, "z0": -36.0, "z1": -13.0, "label": "Pista", "kind": "terrain", "desc": "Solar de ponent amb la pista de futbet del barri."},
	{"name": "Mercado de la Chapa", "floor": 0, "x0": -32.6, "x1": -4.6, "z0": -9.0, "z1": 21.0, "label": "Mercado", "icon": "market", "kind": "market", "desc": "Mercado de la Chapa: parades sota coberts de xapa i foguera."},
	{"name": "Cobertizo", "floor": 0, "x0": -44.0, "x1": -32.8, "z0": -1.4, "z1": 10.4, "label": "Cobertizo", "icon": "house", "kind": "building", "reach": 3.0, "desc": "Cobertizo, taller amb banc de fabricació als baixos del bloc de ponent."},
	{"name": "Plaza del Arrabal", "floor": 0, "x0": 4.6, "x1": 24.0, "z0": -16.8, "z1": 13.4, "label": false, "icon": "plaza", "kind": "plaza", "desc": "Plaça del Arrabal, davant de la Posada."},
	{"name": "Barracas del Barranco", "floor": 0, "x0": 17.4, "x1": 43.5, "z0": -12.8, "z1": 27.5, "label": "Barracas", "icon": "tent", "kind": "terrain", "desc": "Barracas del Barranco: tendes, xapa i horts entre els blocs."},
	{"name": "Posada", "floor": 0, "x0": 10.0, "x1": 22.2, "z0": -34.4, "z1": -17.1, "label": "Posada", "icon": "motel", "kind": "building", "reach": 3.0, "desc": "Posada del Arrabal, amb el taulell a la plaça."},
	{"name": "Paso al Casco Viejo", "floor": 0, "x0": -9.2, "x1": 30.0, "z0": -38.0, "z1": -9.0, "label": false, "kind": "street", "desc": "Pas que surt cap al Casco Viejo."},
]

## Edificis on no s'entra, `[x0, x1, z0, z1]`: surten de `caos_arrabal_blocks.gd`.
const MAP_BLOCKS: Array = [
	[-46.0, -34.0, -36.2, -15.0], [-46.0, -33.0, 21.0, 27.0], [-46.0, -11.5, 30.2, 42.9], [-39.7, -29.8, 27.0, 30.2],
	[-24.2, -14.3, 27.0, 30.2], [-46.0, -5.2, -40.0, -36.4], [5.2, 46.0, -40.0, -36.4], [30.0, 46.0, -36.2, -13.2],
	[44.0, 46.0, -10.8, -2.1], [44.0, 46.0, 2.8, 11.5], [44.0, 46.0, 16.4, 25.1], [14.5, 46.0, 30.7, 42.9],
	[17.2, 26.9, 27.5, 30.7], [32.4, 42.1, 27.5, 30.7], [9.6, 17.4, -5.6, 3.2], [9.4, 15.6, 13.6, 22.2],
]


func _init() -> void:
	id = "caos_arrabal"
	scene = "res://scenes/caos_arrabal.tscn"
	title = "CIUDAD CAOS"
	card_title = "Ciudad Caos · El Arrabal"
	zone = "caos_arrabal"
	weather_zone = "ciudad_caos"
	ambience = &"city"
	# Barri popular: gent, motors, gossos i feina de xapa.
	soundscape = {
		"loops": [
			[&"market_chatter", "XerramecaMercat", Vector3(-14.0, 1.8, 3.0), -15.0, 5.0, 32.0, [[8.0, 20.0]]],
			[&"crowd", "VeusBarraques", Vector3(26.0, 1.6, 8.0), -20.0, 5.0, 30.0, [[7.0, 23.0]]],
			[&"fire", "FogueraMercat", Vector3(-14.0, 0.8, 16.4), -13.0, 3.0, 20.0, []],
			[&"generator", "MotorTorrePati", Vector3(13.5, 1.4, -1.2), -16.0, 4.0, 28.0, []],
			[&"radio", "RadioFinestra", Vector3(12.5, 5.4, 17.9), -19.0, 2.5, 20.0, [[17.0, 23.5]]],
			[&"wires", "VentTerrats", Vector3(0.0, 12.0, 0.0), -20.0, 8.0, 50.0, []],
			[&"insects", "CigalesHorts", Vector3(39.0, 1.6, -6.5), -25.0, 3.5, 20.0, [[11.0, 18.0]]],
			[&"crickets", "GrillsHorts", Vector3(38.0, 0.6, -6.5), -19.0, 4.0, 24.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"hammer", "CopsCobertizo", Vector3(-31.3, 1.0, 4.5), -13.0, 4.0, 34.0, [[8.0, 19.0]], [7.0, 22.0], [0.92, 1.08]],
			[&"sheet", "XapaMercat", Vector3(-20.0, 3.4, 0.0), -17.0, 4.0, 28.0, [], [14.0, 40.0], [0.7, 0.95]],
			[&"cloth", "LonesMercat", Vector3(-9.0, 3.2, 8.0), -17.0, 3.0, 18.0, [], [8.0, 24.0], [0.7, 0.9]],
			[&"plates", "PlatsPosada", Vector3(16.0, 1.2, -15.0), -17.0, 3.0, 20.0, [[12.0, 23.0]], [9.0, 28.0], [0.95, 1.1]],
			[&"dog", "GosBarranco", Vector3(40.0, 1.0, 24.0), -22.0, 7.0, 70.0, [[19.0, 8.0]], [35.0, 95.0], [0.82, 0.96]],
		],
	}
	provincial = &"ciudad_caos"
	default_arrival = &"caos_arrabal_from_raso"
	caravan = {"position": Vector3(8.5, 0.05, 38.5), "yaw": PI * 0.5, "look": 6106}
	parking = {"position": Vector3(-3.5, 0.0, 38.5), "yaw": 0.0}
	parking_more = [[-8.5, 0.0, 38.0, 0.0], [-8.5, 0.0, 30.0, 0.0], [10.0, 0.0, 31.0, 0.0], [14.0, 0.0, 26.5, 0.0], [-12.5, 0.0, 26.0, 0.0]]

	map = {
		"name": "Ciudad Caos · El Arrabal",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -38.0, "z1": 46.0},
		"rooms": MAP_ROOMS,
		"blocks": MAP_BLOCKS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# Ciudad Caos: el jugador arriba a El Arrabal pel control de la carretera
		# (sud del districte) mirant cap al nord, i en torna a El Raso cap a la
		# carretera de llevant.
		"caos_arrabal_from_raso": {
			"position": Vector3(0.0, 0.2, 40.5),
			"yaw": 0.0,
		},
		"fast_travel_caos": {
			"position": Vector3(0.0, 0.2, 40.5),
			"yaw": 0.0,
		},
		"caos_arrabal_from_casco": {
			"position": Vector3(0.0, 0.2, -30.0),
			"yaw": PI,
		},
	}
	portals = [
		{
			"id": "raso_ciudad_caos",
			"a": {"map": "raso", "floor": 0, "x": 79.4, "z": 76.0, "label": "Ciudad Caos"},
			"b": {"map": "caos_arrabal", "floor": 0, "x": 0.0, "z": 40.5, "label": "Carretera de El Raso"},
		},
	]

	palette = {
		"name": "Ciudad Caos · El Arrabal",
		"colors": {
			"primary": Color(0.36, 0.34, 0.30), "secondary": Color(0.42, 0.30, 0.20),
			"accent": Color(0.68, 0.30, 0.14), "light": Color(0.98, 0.86, 0.66),
			"glow": Color(1.00, 0.68, 0.34), "dark": Color(0.065, 0.06, 0.055),
		},
	}
	zone_aliases = ["ciudad_caos", "caos"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(-14.0, 4.2, 5.5), "to": Vector3(-14.0, 0.2, 5.5), "width": 3.2, "density": 0.011, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 5.0, 28.0), "to": Vector3(0.0, 0.2, 28.0), "width": 2.6, "density": 0.010, "color": "light", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalMercadoArrabal", "pos": Vector3(-14.0, 4.6, 5.5), "target": Vector3(-14.0, 0.0, 5.5), "color": "glow", "energy": 1.1, "range": 14.0, "angle": 58.0, "projector": &"street"},
		{"name": "FocalControlArrabal", "pos": Vector3(0.0, 5.2, 36.0), "target": Vector3(0.0, 0.0, 36.0), "color": "light", "energy": 0.9, "range": 13.0, "angle": 56.0, "projector": &"street"},
	]
	ambient_life = {
		"seed": 4204, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 18, "insect_radius": 4.5,
		"dust_centers": [Vector3(-14.0, 3.2, 6.0), Vector3(22.0, 2.8, 4.0),
			Vector3(0.0, 3.0, 34.0)],
		"insect_centers": [Vector3(24.0, 1.0, 10.0), Vector3(-20.0, 1.0, 16.0)],
	}
	decals = {
		"seed": 1204, "exterior": true, "floors": 26,
		"floor_rects": [[-30.0, -6.0, 4.0, 22.0], [-6.0, 22.0, 6.0, 44.0],
			[16.0, -12.0, 40.0, 22.0], [4.0, -20.0, 26.0, -12.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"crack", "damp_stain", "oil_stain", "blood_stain"],
	}
	dressing = {
		"seed": 3204, "exterior": true,
		"floor_rects": [[-30.0, -6.0, 4.0, 22.0], [16.0, -12.0, 40.0, 22.0],
			[-10.0, 22.0, 10.0, 42.0]],
		"papers": 8, "cables": 0, "weeds": 11, "tarps": 2, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-10.0, 0.05, 16.0), Vector3(2.0, 0.05, 28.0),
		Vector3(-18.0, 0.05, 6.0), Vector3(24.0, 0.05, 4.0),
		Vector3(16.0, 0.05, -12.0), Vector3(0.0, 0.05, 38.0),
	]
