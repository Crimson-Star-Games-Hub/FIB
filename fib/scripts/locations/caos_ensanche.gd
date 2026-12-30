extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Ensanche.

# --- Plànol d'El Ensanche (exterior, Fase 3) ---------------------------------
# Coordenades de `scripts/caos_ensanche_world.gd` (X −44..+44, Z −44..+44).
# Portal de ponent des del Casco, plaça de la Reconstrucció al centre,
# Embaixada al nord amb La Colonia a ponent, Casa de Canvi i torre de formigó a
# llevant, Tecnat al nord-est, blocs populars i pas a La Estación al sud.
const MAP_ROOMS: Array = [
	{"name": "Portal del Ensanche", "floor": 0, "x0": -44.0, "x1": -32.0, "z0": -8.0, "z1": 8.0, "label": "Portal", "icon": "gate", "kind": "building", "desc": "Portal de ponent de l'Ensanche."},
	{"name": "Avenida de la Reconstrucción", "floor": 0, "x0": -32.0, "x1": -18.0, "z0": -9.0, "z1": 9.0, "label": false, "kind": "street", "desc": "Avinguda que duu del portal a la plaça."},
	{"name": "Plaza de la Reconstrucción", "floor": 0, "x0": -18.0, "x1": 18.0, "z0": -16.0, "z1": 16.0, "label": "Plaza de la Reconstrucción", "icon": "plaza", "kind": "plaza", "desc": "Plaça de la Reconstrucció, centre de l'Ensanche."},
	{"name": "Paseo de la Embajada", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -28.0, "z1": -16.0, "label": false, "kind": "street", "desc": "Passeig cap a l'Embaixada."},
	{"name": "Embajada de la CdE", "floor": 0, "x0": -16.0, "x1": 16.0, "z0": -44.0, "z1": -28.0, "label": "Embajada de la CdE", "icon": "palace", "kind": "building", "desc": "Embajada de la Confederació de l'Ebre, al nord."},
	{"name": "Casa de Cambio", "floor": 0, "x0": 18.0, "x1": 38.0, "z0": -2.0, "z1": 12.0, "label": "Casa de Cambio", "icon": "bank", "kind": "building", "desc": "Casa de Canvi, a llevant."},
	{"name": "Calle del Tecnat", "floor": 0, "x0": 18.0, "x1": 41.0, "z0": -20.0, "z1": -9.5, "label": false, "kind": "street", "desc": "Carrer del Tecnat."},
	{"name": "Delegación del Tecnat", "floor": 0, "x0": 18.0, "x1": 44.0, "z0": -36.0, "z1": -20.0, "label": "Tecnat", "icon": "factory", "kind": "building", "desc": "Delegació del Tecnat, al nord-est."},
	{"name": "La Colonia", "floor": 0, "x0": -42.0, "x1": -11.5, "z0": -34.0, "z1": -20.5, "label": "La Colonia", "icon": "palace", "kind": "plaza", "desc": "Jardí tancat dels rics, amb porta al passeig de l'Embaixada."},
	{"name": "Bloques Noroeste", "floor": 0, "x0": -44.0, "x1": -19.0, "z0": -20.5, "z1": -9.0, "label": "Bloques", "kind": "building", "desc": "Edificis de l'avinguda i l'obra aturada."},
	{"name": "Torre de Hormigón", "floor": 0, "x0": 36.0, "x1": 44.0, "z0": -8.0, "z1": 9.5, "label": "Torre", "kind": "building", "desc": "Torre de formigó de setze plantes."},
	{"name": "Calle del Ensanche Oeste", "floor": 0, "x0": -44.0, "x1": -18.0, "z0": 20.0, "z1": 26.0, "label": false, "kind": "street", "desc": "Carrer oest de l'Ensanche."},
	{"name": "Calle del Ensanche", "floor": 0, "x0": -18.0, "x1": 44.0, "z0": 20.0, "z1": 26.0, "label": false, "kind": "street", "desc": "Carrer central de l'Ensanche."},
	{"name": "Bloques Sur Oeste", "floor": 0, "x0": -44.0, "x1": -9.0, "z0": 26.0, "z1": 44.0, "label": "Bloques", "kind": "rubble", "desc": "Blocs populars habitats del sud-oest."},
	{"name": "Paso a la Estación", "floor": 0, "x0": -9.0, "x1": 9.0, "z0": 26.0, "z1": 44.0, "label": false, "kind": "street", "desc": "Pas sud obert cap a La Estación."},
	{"name": "Bloques Sur Este", "floor": 0, "x0": 9.0, "x1": 44.0, "z0": 26.0, "z1": 44.0, "label": "Bloques", "kind": "rubble", "desc": "Blocs populars habitats del sud-est."},
]


func _init() -> void:
	id = "caos_ensanche"
	scene = "res://scenes/caos_ensanche.tscn"
	title = "EL ENSANCHE"
	card_title = "Ciudad Caos · El Ensanche"
	zone = "caos_ensanche"
	weather_zone = "ensanche"
	ambience = &"exterior"
	provincial = &"ciudad_caos"
	default_arrival = &"caos_ensanche_from_casco"

	map = {
		"name": "Ciudad Caos · El Ensanche",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -44.0, "z1": 44.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		# El Ensanche i l'Embaixada de la CdE (Fase 3): s'entra des del portal de
		# ponent del Casco Viejo i la porta de l'Embaixada dona a l'interior Art Deco.
		"caos_ensanche_from_casco": {
			"position": Vector3(-37.5, 0.2, 0.0),
			"yaw": -PI * 0.5,
		},
		"caos_ensanche_from_embajada": {
			"position": Vector3(0.0, 0.2, -23.6),
			"yaw": PI,
		},
		"caos_ensanche_from_estacion": {
			"position": Vector3(0.0, 0.2, 36.0),
			"yaw": 0.0,
		},
	}
	portals = [
		{
			"id": "casco_ensanche",
			"a": {"map": "caos_casco", "floor": 0, "x": -42.3, "z": -3.0, "label": "El Ensanche"},
			"b": {"map": "caos_ensanche", "floor": 0, "x": -41.0, "z": 0.0, "label": "Sortida al Casco Viejo"},
		},
	]

	palette = {
		"name": "Ciudad Caos · El Ensanche",
		"colors": {
			"primary": Color(0.34, 0.37, 0.40), "secondary": Color(0.27, 0.29, 0.31),
			"accent": Color(0.68, 0.52, 0.24), "light": Color(0.88, 0.92, 0.96),
			"glow": Color(0.95, 0.78, 0.44), "dark": Color(0.055, 0.06, 0.065),
		},
	}
	zone_aliases = ["ensanche"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(0.0, 9.5, 0.0), "to": Vector3(0.0, 0.3, 0.0), "width": 6.0, "density": 0.009, "color": "light", "emission": 0.012},
		{"from": Vector3(-27.5, 5.3, 6.2), "to": Vector3(-27.5, 0.2, 6.2), "width": 2.6, "density": 0.010, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 6.5, -27.6), "to": Vector3(0.0, 0.2, -25.2), "width": 5.0, "density": 0.010, "color": "accent", "emission": 0.016},
	]
	focal_lights = [
		{"name": "FocalObraEnsanche", "pos": Vector3(0.0, 8.0, 2.5), "target": Vector3(0.0, 0.2, 0.0), "color": "light", "energy": 1.3, "range": 22.0, "angle": 58.0, "projector": &"street", "volumetric": 1.1},
		{"name": "FocalEmbajadaEnsanche", "pos": Vector3(0.0, 5.5, -21.0), "target": Vector3(0.0, 4.0, -27.8), "color": "glow", "energy": 1.5, "range": 22.0, "angle": 50.0, "projector": &"deco", "volumetric": 1.0},
	]
	ambient_life = {
		"seed": 4206, "exterior": true, "dust": 3, "insects": 1, "steam": 0, "drips": 0,
		"insect_amount": 12, "insect_radius": 4.5,
		"dust_centers": [Vector3(0.0, 4.2, 0.0), Vector3(-28.0, 3.2, 0.0),
			Vector3(30.0, 3.4, -20.0), Vector3(20.0, 3.0, 5.0)],
		"insect_centers": [Vector3(-20.0, 1.0, 8.0), Vector3(24.0, 1.0, 14.0)],
		"audio_focus": [
			[&"wind", Vector3(0.0, 3.4, 4.0), -17.0, 7.0, 50.0],
			[&"hum", Vector3(30.0, 2.4, -24.0), -23.0, 4.0, 15.0],
			[&"crickets", Vector3(-24.0, 1.2, 22.0), -19.0, 4.0, 26.0],
		],
	}
	decals = {
		"seed": 1206, "exterior": true, "floors": 30,
		"floor_rects": [[-44.0, -8.0, -18.0, 8.0], [-18.0, -16.0, 18.0, 16.0],
			[-10.0, -28.0, 10.0, -16.0], [18.0, -20.0, 40.0, -10.0],
			[-6.0, 16.0, 6.0, 44.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"crack", "oil_stain", "moss_patch", "damp_stain"],
	}
	dressing = {
		"seed": 3206, "exterior": true,
		"floor_rects": [[-44.0, -8.0, -18.0, 8.0], [-18.0, -16.0, 18.0, 16.0],
			[-10.0, -28.0, 10.0, -16.0], [18.0, -20.0, 40.0, -10.0],
			[-8.0, 16.0, 8.0, 42.0]],
		"papers": 10, "cables": 0, "weeds": 9, "tarps": 2, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-24.0, 0.05, 1.5), Vector3(-6.0, 0.05, 6.0),
		Vector3(7.0, 0.05, 11.0), Vector3(20.0, 0.05, -11.0),
		Vector3(0.0, 0.05, 27.0), Vector3(-22.0, 0.05, 23.0),
	]
