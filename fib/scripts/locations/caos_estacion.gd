extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · La Estación.

# --- Plànol de l'Embaixada de la CdE (interior, Fase 3) ----------------------
# --- Plànol de La Estación (exterior, Fase 4) --------------------------------
# Coordenades de `scripts/caos_estacion_world.gd` (X −44..+44, Z −44..+44).
# Edifici i accés al nord, andana i marquesina al centre, quatre vies, Mercado
# Negro a ponent, Talleres a llevant, Corrales al sud-oest i Almacén al sud-est.
const MAP_ROOMS: Array = [
	{"name": "Acceso Norte", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -44.0, "z1": -34.0, "label": "Acceso", "kind": "street", "desc": "Accés nord de La Estación, des de l'Ensanche."},
	{"name": "Estación", "floor": 0, "x0": -28.0, "x1": 28.0, "z0": -34.0, "z1": -22.0, "label": "Estación", "kind": "building", "desc": "Edifici de l'Estación de Múrcia, amb pas central."},
	{"name": "Mercado Negro", "floor": 0, "x0": -44.0, "x1": -22.0, "z0": -22.0, "z1": 8.0, "label": "Mercado Negro", "kind": "market", "desc": "Mercado Negro de contraban, a ponent."},
	{"name": "Andén Principal", "floor": 0, "x0": -22.0, "x1": 24.0, "z0": -22.0, "z1": 8.0, "label": "Andén 1", "kind": "plaza", "desc": "Andana principal sota la marquesina de ferro."},
	{"name": "Talleres", "floor": 0, "x0": 24.0, "x1": 44.0, "z0": -22.0, "z1": 8.0, "label": "Talleres", "kind": "building", "desc": "Talleres de La Estación, amb banc de fabricació."},
	{"name": "Vías y Vagones", "floor": 0, "x0": -44.0, "x1": 44.0, "z0": 8.0, "z1": 30.0, "label": false, "kind": "street", "desc": "Quatre vies amb vagons i pas de vianants central."},
	{"name": "Corrales de la Horda", "floor": 0, "x0": -44.0, "x1": -10.0, "z0": 30.0, "z1": 44.0, "label": "Corrales de la Horda", "kind": "rubble", "desc": "Corrals i gàbies de la Horda, al sud-oest."},
	{"name": "Patio Sur", "floor": 0, "x0": -10.0, "x1": 16.0, "z0": 30.0, "z1": 44.0, "label": false, "kind": "street", "desc": "Pati sud entre els corrals i el magatzem."},
	{"name": "Almacén de la Estación", "floor": 0, "x0": 16.0, "x1": 44.0, "z0": 30.0, "z1": 44.0, "label": "Almacén", "kind": "building", "desc": "Magatzem de l'estació, al sud-est."},
]


func _init() -> void:
	id = "caos_estacion"
	scene = "res://scenes/caos_estacion.tscn"
	title = "LA ESTACIÓN"
	card_title = "Ciudad Caos · La Estación"
	zone = "caos_estacion"
	weather_zone = "estacion"
	ambience = &"exterior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_estacion_from_ensanche"

	map = {
		"name": "Ciudad Caos · La Estación",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -44.0, "z1": 44.0},
		"rooms": MAP_ROOMS,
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
		{"name": "FocalAndenEstacion", "pos": Vector3(0.0, 7.8, -2.0), "target": Vector3(0.0, 0.2, 2.0), "color": "light", "energy": 1.4, "range": 24.0, "angle": 58.0, "projector": &"street", "shadow": true, "volumetric": 1.2},
		{"name": "FocalCorralesHorda", "pos": Vector3(-27.0, 4.4, 31.0), "target": Vector3(-27.0, 0.4, 36.0), "color": "glow", "energy": 1.1, "range": 15.0, "angle": 50.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalAlmacenMuelle", "pos": Vector3(28.0, 4.6, 30.6), "target": Vector3(28.0, 1.2, 32.0), "color": "accent", "energy": 1.3, "range": 13.0, "angle": 48.0, "projector": &"street", "volumetric": 1.1},
	]
	ambient_life = {
		"seed": 4207, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 10, "insect_radius": 4.5,
		"dust_centers": [Vector3(0.0, 3.2, -10.0), Vector3(-26.0, 2.6, -8.0),
			Vector3(30.0, 2.8, 36.0), Vector3(0.0, 2.2, 19.0)],
		"insect_centers": [Vector3(-27.0, 1.2, 36.0), Vector3(8.0, 1.0, 33.0)],
		"audio_focus": [
			[&"wind", Vector3(0.0, 3.4, 6.0), -17.0, 7.0, 50.0],
			[&"hum", Vector3(33.0, 2.6, -8.0), -23.0, 4.0, 14.0],
			[&"crickets", Vector3(-30.0, 1.2, 32.0), -19.0, 4.0, 24.0],
		],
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
