extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · La Estación.

# --- Plànol de La Estación (exterior) ----------------------------------------
# Coordenades de `scripts/caos_estacion_world.gd` (X −44..+44, Z −44..+44).
# Esplanada i edifici al nord, andana i marquesina al centre, quatre vies amb la
# boca del túnel a ponent, Mercado Negro a ponent, Talleres a llevant, Corrales
# al sud-oest i Almacén al sud-est.
const MAP_ROOMS: Array = [
	{"name": "Acceso Norte", "floor": 0, "x0": -44.0, "x1": 44.0, "z0": -41.5, "z1": -33.0, "label": "Acceso", "icon": "gate", "kind": "street", "desc": "Esplanada nord de La Estación, des de l'Ensanche."},
	{"name": "Estación", "floor": 0, "x0": -26.0, "x1": 26.0, "z0": -33.0, "z1": -23.0, "label": "Estación", "icon": "palace", "kind": "building", "desc": "Edifici de l'Estación de Múrcia, amb pas central."},
	{"name": "Pasos de la Estación", "floor": 0, "x0": -44.0, "x1": 44.0, "z0": -33.0, "z1": -20.0, "label": false, "kind": "street", "desc": "Passos a banda i banda de l'edifici, cap a l'andana."},
	{"name": "Depósito de Agua", "floor": 0, "x0": -39.3, "x1": -32.7, "z0": -32.0, "z1": -25.3, "label": "Depósito", "kind": "building", "reach": 3.0, "desc": "Dipòsit pintat, a ponent de la façana."},
	{"name": "Mercado Negro", "floor": 0, "x0": -44.0, "x1": -28.0, "z0": -20.0, "z1": 8.0, "label": "Mercado Negro", "icon": "market", "kind": "market", "desc": "Mercado Negro de contraban, a ponent."},
	{"name": "Andén Principal", "floor": 0, "x0": -28.0, "x1": 26.6, "z0": -23.0, "z1": 8.0, "label": "Andén 1", "kind": "plaza", "desc": "Andana principal sota la marquesina de ferro."},
	{"name": "Patio de Talleres", "floor": 0, "x0": 26.6, "x1": 44.0, "z0": -23.0, "z1": 8.0, "label": false, "kind": "street", "desc": "Pati de càrrega entre les oficines i les vies."},
	{"name": "Talleres", "floor": 0, "x0": 27.0, "x1": 41.6, "z0": -14.6, "z1": -1.4, "label": "Talleres", "icon": "factory", "kind": "building", "desc": "Talleres de La Estación, amb banc de fabricació."},
	{"name": "Boca del Túnel", "floor": 0, "x0": -44.0, "x1": -40.7, "z0": 9.3, "z1": 29.7, "label": "Túnel", "icon": "gate", "kind": "building", "reach": 3.0, "desc": "Boca del soterrament, on moren les quatre vies."},
	{"name": "Vías y Vagones", "floor": 0, "x0": -40.7, "x1": 44.0, "z0": 8.0, "z1": 30.0, "label": "Vías", "kind": "street", "desc": "Quatre vies amb vagons i pas de vianants central."},
	{"name": "Corrales de la Horda", "floor": 0, "x0": -43.5, "x1": -13.4, "z0": 30.0, "z1": 43.5, "label": "Corrales", "icon": "camp", "kind": "rubble", "desc": "Corrals i gàbies de la Horda, al sud-oest."},
	{"name": "Patio Sur", "floor": 0, "x0": -13.4, "x1": 44.0, "z0": 30.0, "z1": 43.5, "label": false, "kind": "street", "desc": "Pati sud entre els corrals i el magatzem."},
	{"name": "Almacén de la Estación", "floor": 0, "x0": 18.0, "x1": 38.0, "z0": 32.0, "z1": 43.0, "label": "Almacén", "icon": "house", "kind": "building", "reach": 3.0, "desc": "Magatzem de l'estació, al sud-est."},
]

## Edificis on no s'entra, `[x0, x1, z0, z1]`: surten de `caos_estacion_blocks.gd`.
const MAP_BLOCKS: Array = [
	[29.4, 43.4, -33.6, -23.8], [-46.0, -44.0, -41.3, -31.7], [-46.0, -44.0, -26.3, -16.7], [-46.0, -44.0, -11.3, -1.7],
	[-46.0, -44.0, 3.7, 13.3], [-46.0, -44.0, 18.7, 28.3], [44.0, 46.0, -41.3, -31.7], [44.0, 46.0, -26.3, -16.7],
	[44.0, 46.0, -11.3, -1.7], [44.0, 46.0, 3.7, 13.3], [44.0, 46.0, 18.7, 28.3], [-32.3, -21.7, 10.6, 13.4],
	[-35.3, -24.7, 20.6, 23.4], [-31.0, -20.0, 15.7, 18.3], [27.6, 38.4, 25.7, 28.3], [19.8, 30.2, 20.6, 23.4],
	[19.6, 28.4, 10.7, 13.3], [15.8, 29.2, 15.6, 18.4], [8.6, 19.4, 25.6, 28.4],
]


func _init() -> void:
	id = "caos_estacion"
	scene = "res://scenes/caos_estacion.tscn"
	title = "LA ESTACIÓN"
	card_title = "Ciudad Caos · La Estación"
	zone = "caos_estacion"
	weather_zone = "estacion"
	ambience = &"city"
	# Ferro vell: la marquesina que grinyola, el taller, el mercat de sotamà i els corrals.
	soundscape = {
		"loops": [
			[&"market_chatter", "XiuxiueigMercadoNegro", Vector3(-36.0, 1.8, -6.0), -19.0, 4.5, 26.0, [[10.0, 3.0]], 0.9],
			[&"generator", "MotorTalleres", Vector3(30.0, 1.0, -3.6), -15.0, 4.0, 30.0, [[7.0, 23.0]], 0.94],
			[&"fire", "BraserCorral", Vector3(-27.0, 0.8, 31.3), -14.0, 3.0, 20.0, []],
			[&"wires", "VentMarquesina", Vector3(0.0, 8.0, -7.0), -17.0, 8.0, 48.0, []],
			[&"wind", "BocaTunel", Vector3(-42.0, 3.0, 19.5), -15.0, 6.0, 34.0, [], 0.78],
			[&"drip", "DegoteigDiposit", Vector3(-36.0, 1.0, -28.6), -17.0, 3.0, 18.0, []],
			[&"hum", "LlumAlmacen", Vector3(28.0, 3.4, 31.6), -23.0, 3.5, 14.0, [[18.0, 6.0]]],
			[&"crickets", "GrillsVies", Vector3(8.0, 0.4, 26.0), -19.0, 5.0, 32.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"iron", "MarquesinaPonent", Vector3(-14.0, 8.0, -4.0), -11.0, 7.0, 44.0, [], [9.0, 30.0], [0.4, 0.6]],
			[&"iron", "MarquesinaLlevant", Vector3(16.0, 8.0, 2.0), -12.0, 7.0, 44.0, [], [13.0, 40.0], [0.45, 0.7]],
			[&"hammer", "EnclusaTalleres", Vector3(36.2, 1.2, -8.0), -12.0, 4.5, 38.0, [[8.0, 20.0]], [5.0, 18.0], [0.95, 1.12]],
			[&"chain", "CadenesCorral", Vector3(-33.0, 1.2, 37.5), -15.0, 3.0, 20.0, [], [7.0, 26.0], [0.7, 0.9]],
			[&"cough", "TosCorral", Vector3(-34.0, 1.4, 36.5), -19.0, 3.0, 18.0, [], [20.0, 60.0], [0.85, 1.0]],
			[&"sheet", "VagonsSolts", Vector3(24.0, 2.6, 17.0), -17.0, 5.0, 32.0, [], [20.0, 60.0], [0.55, 0.75]],
			[&"raven", "CorbSemafor", Vector3(12.0, 7.0, 29.0), -18.0, 7.0, 50.0, [[7.0, 20.0]], [30.0, 90.0], [0.85, 1.0]],
		],
	}
	provincial = &"ciudad_caos"
	default_arrival = &"caos_estacion_from_ensanche"

	map = {
		"name": "Ciudad Caos · La Estación",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -44.0, "z1": 44.0},
		"rooms": MAP_ROOMS,
		"blocks": MAP_BLOCKS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# La Estación (Fase 4): s'hi entra pel pas sud de l'Ensanche i s'arriba a
		# l'accés nord de l'estació mirant cap al sud. L'Almacén és al sud-est.
		"caos_estacion_from_ensanche": {
			"position": Vector3(0.0, 0.2, -38.2),
			"yaw": PI,
		},
		"caos_estacion_from_almacen": {
			"position": Vector3(28.0, 0.2, 30.6),
			"yaw": 0.0,
		},
	}
	# La línia que s'acaba al mar: el cotxe amb motor és a la quarta via, amb el camí lliure fins al túnel.
	train = {"position": Vector3(14.0, 0.0, 27.0), "yaw": 0.0, "arrival": "tren_caos_estacion"}
	arrivals["tren_caos_estacion"] = {"position": Vector3(12.0, 0.2, 31.4), "yaw": PI}
	portals = [
		{
			"id": "ensanche_estacion",
			"a": {"map": "caos_ensanche", "floor": 0, "x": 0.0, "z": 42.0, "label": "La Estación"},
			"b": {"map": "caos_estacion", "floor": 0, "x": 0.0, "z": -41.0, "label": "Sortida a El Ensanche"},
		},
	]

	palette = {
		"name": "Ciudad Caos · La Estación",
		"colors": {
			"primary": Color(0.22, 0.23, 0.25), "secondary": Color(0.28, 0.20, 0.16),
			"accent": Color(0.24, 0.46, 0.38), "light": Color(0.78, 0.86, 0.96),
			"glow": Color(1.00, 0.30, 0.20), "dark": Color(0.045, 0.05, 0.055),
		},
	}
	zone_aliases = ["estacion"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(0.0, 7.4, -12.0), "to": Vector3(0.0, 0.2, -12.0), "width": 7.0, "density": 0.009, "color": "light", "emission": 0.013},
		{"from": Vector3(-27.0, 6.5, 36.0), "to": Vector3(-27.0, 0.2, 36.0), "width": 5.0, "density": 0.012, "color": "glow", "emission": 0.018},
		{"from": Vector3(28.0, 6.2, 31.5), "to": Vector3(28.0, 0.2, 31.5), "width": 4.2, "density": 0.011, "color": "accent", "emission": 0.016},
	]
	focal_lights = [
		{"name": "FocalAndenEstacion", "pos": Vector3(0.0, 7.8, -2.0), "target": Vector3(0.0, 0.2, 2.0), "color": "light", "energy": 1.4, "range": 24.0, "angle": 58.0, "projector": &"street", "shadow": true, "shadow_reach": 26.0, "volumetric": 1.2},
		{"name": "FocalCorralesHorda", "pos": Vector3(-27.0, 4.4, 31.0), "target": Vector3(-27.0, 0.4, 36.0), "color": "glow", "energy": 1.1, "range": 15.0, "angle": 50.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalAlmacenMuelle", "pos": Vector3(28.0, 4.6, 30.6), "target": Vector3(28.0, 1.2, 32.0), "color": "accent", "energy": 1.3, "range": 13.0, "angle": 48.0, "projector": &"street", "volumetric": 1.1},
	]
	ambient_life = {
		"seed": 4207, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 10, "insect_radius": 4.5,
		"dust_centers": [Vector3(0.0, 3.2, -10.0), Vector3(-26.0, 2.6, -8.0),
			Vector3(30.0, 2.8, 36.0), Vector3(0.0, 2.2, 19.0)],
		"insect_centers": [Vector3(-27.0, 1.2, 36.0), Vector3(8.0, 1.0, 33.0)],
	}
	decals = {
		"seed": 1207, "exterior": true, "floors": 32,
		"floor_rects": [[-44.0, -34.0, 44.0, -22.0], [-34.0, -20.0, 34.0, 8.0],
			[-44.0, -20.0, -22.0, 8.0], [22.0, -20.0, 44.0, 8.0],
			[-4.0, 8.0, 4.0, 32.0], [-40.0, 30.0, 40.0, 44.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"oil_stain", "crack", "damp_stain", "moss_patch"],
	}
	dressing = {
		"seed": 3207, "exterior": true,
		"floor_rects": [[-44.0, -34.0, 44.0, -22.0], [-34.0, -20.0, 34.0, 8.0],
			[-44.0, -20.0, -22.0, 8.0], [22.0, -20.0, 44.0, 8.0],
			[-4.0, 8.0, 4.0, 32.0], [-40.0, 30.0, 40.0, 44.0]],
		"papers": 10, "cables": 0, "weeds": 9, "tarps": 3, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-6.0, 0.05, 3.0), Vector3(8.0, 0.05, 5.0),
		Vector3(-2.0, 0.05, 19.0), Vector3(12.0, 0.05, 31.0),
		Vector3(24.0, 0.05, 30.0), Vector3(-20.0, 0.05, 31.0),
	]
