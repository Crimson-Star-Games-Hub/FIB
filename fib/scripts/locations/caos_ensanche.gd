extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: Ciudad Caos · El Ensanche.

# --- Plànol d'El Ensanche (exterior) -----------------------------------------
# Coordenades de `scripts/caos_ensanche_world.gd` (X −44..+44, Z −44..+44).
# Portal de ponent des del Casco, plaça de la Reconstrucció al centre, Embaixada
# al nord amb La Colonia a ponent, Casa de Canvi i torre de formigó a llevant,
# Tecnat al nord-est, i entre blocs populars el pas a La Estación, al sud.
const MAP_ROOMS: Array = [
	{"name": "Portal del Ensanche", "floor": 0, "x0": -44.0, "x1": -38.0, "z0": -8.8, "z1": 8.8, "label": "Portal", "icon": "gate", "kind": "street", "desc": "Portal de ponent de l'Ensanche."},
	{"name": "Avenida de la Reconstrucción", "floor": 0, "x0": -38.0, "x1": -18.0, "z0": -8.8, "z1": 8.8, "label": "Avenida", "kind": "street", "desc": "Avinguda del tramvia, que duu del portal a la plaça."},
	{"name": "Plaza de la Reconstrucción", "floor": 0, "x0": -19.0, "x1": 25.0, "z0": -20.6, "z1": 20.0, "label": "Plaza de la Reconstrucción", "icon": "plaza", "kind": "plaza", "desc": "Plaça de la Reconstrucció, centre de l'Ensanche."},
	{"name": "Paseo de la Embajada", "floor": 0, "x0": -11.5, "x1": 15.2, "z0": -28.0, "z1": -16.0, "label": false, "kind": "street", "desc": "Passeig cap a l'Embaixada."},
	{"name": "Embajada de la CdE", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -42.0, "z1": -28.0, "label": "Embajada de la CdE", "icon": "palace", "kind": "building", "desc": "Embajada de la Confederació de l'Ebre, al nord."},
	{"name": "Casa de Cambio", "floor": 0, "x0": 22.8, "x1": 35.7, "z0": -1.7, "z1": 11.7, "label": "Casa de Cambio", "icon": "bank", "kind": "building", "reach": 3.0, "desc": "Casa de Canvi, a llevant."},
	{"name": "Calle del Tecnat", "floor": 0, "x0": 22.8, "x1": 41.0, "z0": -35.2, "z1": -9.6, "label": false, "kind": "street", "desc": "Carrer del Tecnat."},
	{"name": "Delegación del Tecnat", "floor": 0, "x0": 24.4, "x1": 35.6, "z0": -33.6, "z1": -22.4, "label": "Tecnat", "icon": "factory", "kind": "building", "reach": 3.0, "desc": "Delegació del Tecnat, al nord-est."},
	{"name": "La Colonia", "floor": 0, "x0": -42.0, "x1": -11.5, "z0": -34.0, "z1": -21.0, "label": "La Colonia", "icon": "palace", "kind": "plaza", "desc": "Jardí tancat dels rics, amb porta al passeig de l'Embaixada."},
	{"name": "Obra Aturada", "floor": 0, "x0": -30.6, "x1": -19.0, "z0": -20.0, "z1": -9.2, "label": "Obra", "kind": "rubble", "reach": 3.0, "desc": "Esquelet de formigó d'un edifici que no es va acabar mai."},
	{"name": "Torre de Hormigón", "floor": 0, "x0": 40.0, "x1": 46.0, "z0": -6.5, "z1": 8.5, "label": "Torre", "kind": "building", "reach": 5.0, "desc": "Torre de formigó de setze plantes."},
	{"name": "Calle del Ensanche Oeste", "floor": 0, "x0": -44.0, "x1": -18.0, "z0": 20.0, "z1": 29.2, "label": false, "kind": "street", "desc": "Carrer oest de l'Ensanche."},
	{"name": "Calle del Ensanche", "floor": 0, "x0": -18.0, "x1": 44.0, "z0": 20.0, "z1": 29.2, "label": false, "kind": "street", "desc": "Carrer central de l'Ensanche."},
	{"name": "Paso a la Estación", "floor": 0, "x0": -9.0, "x1": 9.0, "z0": 26.0, "z1": 44.0, "label": false, "kind": "street", "desc": "Pas sud obert cap a La Estación."},
]

## Edificis on no s'entra, `[x0, x1, z0, z1]`: surten de `caos_ensanche_blocks.gd`.
const MAP_BLOCKS: Array = [
	[-46.0, -31.0, -21.0, -8.8], [-46.0, -31.5, 8.8, 20.0], [-31.5, -19.0, 9.2, 19.8], [-46.0, -44.0, 20.0, 26.0],
	[-46.0, -9.0, 29.2, 46.0], [-45.0, -36.8, 26.0, 29.2], [-32.2, -24.0, 26.0, 29.2], [-19.5, -11.3, 26.0, 29.2],
	[9.0, 46.0, 29.2, 46.0], [11.3, 19.5, 26.0, 29.2], [24.0, 32.2, 26.0, 29.2], [36.8, 45.0, 26.0, 29.2],
	[44.0, 46.0, 9.5, 26.0], [25.0, 44.0, 11.9, 20.0], [24.0, 40.8, -9.6, -1.9], [41.0, 46.0, -46.0, -7.4],
	[16.0, 41.0, -46.0, -35.2], [-46.0, -42.0, -34.4, -21.2], [-42.0, -28.6, -46.0, -34.2], [-28.0, -14.6, -46.0, -34.0],
	[15.2, 22.8, -35.0, -17.6],
]


func _init() -> void:
	id = "caos_ensanche"
	scene = "res://scenes/caos_ensanche.tscn"
	title = "EL ENSANCHE"
	card_title = "Ciudad Caos · El Ensanche"
	zone = "caos_ensanche"
	weather_zone = "ensanche"
	ambience = &"city"
	# La ciutat dels rics i la dels altres: l'obra i els motors a la plaça; aigua i
	# silenci dins de La Colonia.
	soundscape = {
		"loops": [
			[&"generator", "MotorObra", Vector3(8.5, 1.0, 9.0), -15.0, 4.0, 30.0, []],
			[&"generator", "MotorTecnat", Vector3(24.8, 1.0, -20.2), -18.0, 3.5, 24.0, [], 1.12],
			[&"hum", "BrunzitTecnat", Vector3(30.0, 3.0, -22.6), -23.0, 4.0, 16.0, []],
			[&"fountain", "FontColonia", Vector3(-26.5, 1.6, -27.4), -13.0, 3.5, 26.0, []],
			[&"birds", "OcellsColonia", Vector3(-33.0, 4.0, -26.0), -19.0, 4.5, 24.0, [[6.0, 20.0]]],
			[&"neon", "NeoCasaDeCanvi", Vector3(22.4, 3.6, 5.0), -20.0, 3.0, 18.0, [[18.0, 6.0]]],
			[&"crowd", "VeusCarrerSud", Vector3(4.0, 2.0, 24.0), -20.0, 5.0, 32.0, [[7.0, 23.0]]],
			[&"radio", "RadioBalcoSud", Vector3(-14.0, 8.0, 25.6), -19.0, 2.5, 22.0, [[17.0, 23.5]]],
			[&"wires", "VentGrua", Vector3(-9.5, 18.0, -8.0), -19.0, 8.0, 48.0, []],
			[&"crickets", "GrillsPasSud", Vector3(-6.0, 0.4, 38.0), -20.0, 4.0, 24.0, [[20.0, 6.0]]],
		],
		"calls": [
			[&"iron", "GruaPlaza", Vector3(-9.5, 14.0, -8.0), -12.0, 7.0, 46.0, [], [12.0, 38.0], [0.42, 0.6]],
			[&"hammer", "CopsObra", Vector3(0.0, 1.2, 0.0), -14.0, 4.0, 34.0, [[8.0, 18.0]], [6.0, 20.0], [0.8, 0.96]],
			[&"sheet", "TancaObra", Vector3(-7.2, 1.0, 6.2), -19.0, 4.0, 24.0, [], [18.0, 50.0], [0.7, 0.9]],
			[&"dog", "GosBlocsSud", Vector3(24.0, 1.0, 24.0), -23.0, 7.0, 64.0, [[19.0, 8.0]], [40.0, 110.0], [0.8, 0.95]],
		],
		# Dins de la reixa de La Colonia la ciutat gairebé no se sent.
		"quiet": [[-42.0, -34.0, -11.5, -20.5, -11.0]],
	}
	provincial = &"ciudad_caos"
	default_arrival = &"caos_ensanche_from_casco"

	map = {
		"name": "Ciudad Caos · El Ensanche",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -44.0, "z1": 44.0},
		"rooms": MAP_ROOMS,
		"blocks": MAP_BLOCKS,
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
		# Del Tecnat surten les caravanes cap a Granada.
		"caos_ensanche_from_granada": {
			"position": Vector3(30.0, 0.2, -14.5),
			"yaw": PI,
		},
		# I de l'Embaixada de la Confederació, cap a Zaragoza.
		"caos_ensanche_from_zaragoza": {
			"position": Vector3(0.0, 0.2, -21.5),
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
