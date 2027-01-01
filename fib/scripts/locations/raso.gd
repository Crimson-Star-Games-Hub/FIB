extends "res://scripts/locations/location_def.gd"
## Fitxa d'ubicació: El Raso.

# --- Plànol de El Raso (poble exterior) --------------------------------------
# Coordenades de `scripts/raso_world.gd`. Els interiors dels edificis són
# escenes a part i no formen part d'aquest plànol: aquí només hi ha els
# exteriors, els carrers i la plaça.
# Només els punts d'interès reals porten etiqueta. Els carrers, l'esplanada i
# els barris de cases (les cases dels NPC no són punts d'interès) es dibuixen
# sense text. `label` pot ser `false` o un text curt alternatiu.
const MAP_ROOMS: Array = [
	{"name": "Hospital General", "floor": 0, "x0": -36.0, "x1": 24.0, "z0": -96.0, "z1": -72.0, "icon": "hospital", "kind": "building", "desc": "Hospital General de El Raso, a l'extrem nord del poble."},
	{"name": "Aparcament de l'Hospital", "floor": 0, "x0": -24.0, "x1": 16.0, "z0": -72.0, "z1": -56.0, "label": "Aparcament", "kind": "plaza", "desc": "Aparcament de l'hospital, entre el passeig i el carrer."},
	{"name": "Passeig de l'Hospital", "floor": 0, "x0": -20.0, "x1": 8.0, "z0": -56.0, "z1": -30.0, "label": false, "kind": "street", "desc": "Passeig que baixa de l'hospital fins a la plaça."},
	{"name": "Passeig de l'Església", "floor": 0, "x0": -66.0, "x1": -38.0, "z0": -36.0, "z1": -30.0, "label": false, "kind": "street", "desc": "Passeig entre la plaça i l'església."},
	{"name": "Accés a l'Aparcament", "floor": 0, "x0": -66.0, "x1": -24.0, "z0": -67.0, "z1": -58.0, "label": false, "kind": "street", "desc": "Accés lateral a l'aparcament des de l'oest."},
	{"name": "Església", "floor": 0, "x0": -38.0, "x1": -20.0, "z0": -54.0, "z1": -32.0, "icon": "church", "kind": "building", "desc": "Església de El Raso; les catacumbes són darrere de l'altar."},
	{"name": "Ajuntament", "floor": 0, "x0": 8.0, "x1": 30.0, "z0": -54.0, "z1": -32.0, "icon": "town_hall", "kind": "building", "desc": "Ajuntament de El Raso, seu de l'Alcalde."},
	{"name": "Plaça Major", "floor": 0, "x0": -34.0, "x1": 34.0, "z0": -30.0, "z1": 22.0, "icon": "plaza", "kind": "plaza", "desc": "Plaça Major, el centre del poble."},
	{"name": "Passeig del Sud", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": 22.0, "z1": 42.5, "label": false, "kind": "street", "desc": "Passeig que surt de la plaça cap al Carrer Major."},
	{"name": "Carrer Major", "floor": 0, "x0": -7.0, "x1": 7.0, "z0": 42.5, "z1": 76.0, "label": false, "kind": "street", "desc": "Carrer Major, que porta cap a ponent i cap a les cases."},
	{"name": "Motel", "floor": 0, "x0": 34.0, "x1": 60.0, "z0": -10.0, "z1": 24.0, "icon": "motel", "kind": "building", "desc": "Motel de El Raso, a llevant de la plaça."},
	{"name": "Mercat (antiga gasolinera)", "floor": 0, "x0": 30.0, "x1": 60.0, "z0": 26.0, "z1": 50.0, "label": "Mercat", "icon": "market", "kind": "building", "desc": "Mercat del poble, instal·lat a l'antiga gasolinera."},
	{"name": "Casa ranchera de Paco", "floor": 0, "x0": 60.0, "x1": 82.0, "z0": 6.0, "z1": 54.0, "label": "Casa ranchera", "icon": "house", "kind": "building", "desc": "Casa i explotació ramadera de Paco, a llevant del mercat."},
	{"name": "Barri de cases (oest)", "floor": 0, "x0": -50.0, "x1": -38.0, "z0": -30.0, "z1": 48.0, "label": false, "kind": "terrain", "desc": "Barri de cases del costat de ponent."},
	{"name": "Barri de cases (sud)", "floor": 0, "x0": -50.0, "x1": 36.0, "z0": 50.0, "z1": 64.0, "label": false, "kind": "terrain", "desc": "Barri de cases del costat de migdia."},
	{"name": "Barri de cases (est)", "floor": 0, "x0": 38.0, "x1": 50.0, "z0": 50.0, "z1": 72.0, "label": false, "kind": "terrain", "desc": "Barri de cases del costat de llevant."},
	{"name": "Esplanada industrial", "floor": 0, "x0": -62.0, "x1": 62.0, "z0": 72.0, "z1": 80.0, "label": false, "kind": "plaza", "desc": "Esplanada oberta davant de les tres fàbriques."},
	{"name": "Fàbrica Conserves del Mar", "floor": 0, "x0": -59.0, "x1": -29.0, "z0": 80.0, "z1": 100.0, "label": "Conserves", "icon": "factory", "kind": "building", "desc": "Fàbrica de conserves del polígon, a ponent."},
	{"name": "Fàbrica Hierros del Mar", "floor": 0, "x0": -15.0, "x1": 15.0, "z0": 80.0, "z1": 100.0, "label": "Hierros", "icon": "factory", "kind": "building", "desc": "Fàbrica metal·lúrgica del polígon, al centre."},
	{"name": "Fàbrica Textiles Ruiz", "floor": 0, "x0": 29.0, "x1": 59.0, "z0": 80.0, "z1": 100.0, "label": "Textiles", "icon": "factory", "kind": "building", "desc": "Fàbrica tèxtil del polígon, a llevant."},
	{"name": "Camí de la platja", "floor": 0, "x0": 34.0, "x1": 84.0, "z0": -36.0, "z1": -26.0, "label": "Platja", "icon": "beach", "kind": "street", "desc": "Camí que surt del poble cap a la Platja del Naufragi."},
	{"name": "Enllaç oest", "floor": 0, "x0": -75.0, "x1": -65.0, "z0": -58.0, "z1": 47.0, "label": false, "kind": "street", "desc": "Via exterior que voreja el poble per ponent."},
	{"name": "Tram sud de l'enllaç oest", "floor": 0, "x0": -66.0, "x1": -7.0, "z0": 42.0, "z1": 51.0, "label": false, "kind": "street", "desc": "Tram sud de l'enllaç oest, darrere de les cases."},
	{"name": "Carretera de Ciudad Caos", "floor": 0, "x0": 62.0, "x1": 82.0, "z0": 72.0, "z1": 80.0, "label": "Ciudad Caos", "kind": "street", "desc": "Carretera que surt del polígon cap a Ciudad Caos."},
	{"name": "Accés a les fàbriques", "floor": 0, "x0": 7.0, "x1": 29.0, "z0": 67.0, "z1": 80.0, "label": false, "kind": "street", "desc": "Accés a les tres fàbriques des de l'esplanada."},
	{"name": "Camí de les fàbriques", "floor": 0, "x0": 19.5, "x1": 28.5, "z0": 80.0, "z1": 104.0, "label": false, "kind": "street", "desc": "Camí que puja entre les fàbriques."},
	{"name": "Camí del camp", "floor": 0, "x0": -84.0, "x1": -8.0, "z0": 63.0, "z1": 70.0, "label": "Camp", "icon": "camp", "kind": "street", "desc": "Camí de terra que surt del poble cap al Camp dels Vàndalos."},
]


func _init() -> void:
	id = "raso"
	scene = "res://scenes/raso.tscn"
	title = "EL RASO"
	card_title = "El Raso"
	zone = "raso"
	weather_zone = "raso"
	footsteps = &"concrete"
	ambience = &"exterior"
	provincial = &"raso"
	# La clara del camí de les fàbriques on cau l'Alcalde a l'emboscada
	# (missió `rastre_alcalde`); el mateix punt que `DialogueManager.MAYOR_CORPSE_POS`.
	quest_areas = [[&"clara_alcalde", Vector3(24.0, 0.5, 99.0), 6.0]]

	parking = {"position": Vector3(74.0, 0.0, 64.5), "yaw": 0.0}
	parking_more = [[70.0, 0.0, 65.0, 0.0], [66.0, 0.0, 60.0, 0.0], [62.0, 0.0, 60.0, 0.0], [78.0, 0.0, 64.5, 0.0], [70.0, 0.0, 56.5, 0.0]]

	map = {
		"name": "El Raso",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -84.0, "x1": 84.0, "z0": -102.0, "z1": 102.0},
		"rooms": MAP_ROOMS,
		"stairs": [],
		"voids": {},
	}

	arrivals = {
		"raso_from_esglesia": {
			"position": Vector3(-28.0, 0.2, -28.6),
			"yaw": PI,
		},
		"raso_from_fabrica_conserves": {
			"position": Vector3(-55.5, 0.2, 76.3),
			"yaw": 0.0,
		},
		"raso_from_fabrica_hierros": {
			"position": Vector3(-11.5, 0.2, 76.3),
			"yaw": 0.0,
		},
		"raso_from_fabrica_textiles": {
			"position": Vector3(32.5, 0.2, 76.3),
			"yaw": 0.0,
		},
		"raso_from_platja_naufragi": {
			"position": Vector3(76.5, 0.2, -31.0),
			"yaw": PI * 0.5,
		},
		"raso_from_camp_vandals": {
			"position": Vector3(-76.8, 0.2, 64.5),
			"yaw": -PI * 0.5,
		},
		"raso_from_motel_upper": {
			"position": Vector3(35.0, 4.51, 12.0),
			"yaw": PI * 0.5,
			"keep_height": true,
		},
		"raso_from_ciudad_caos": {
			"position": Vector3(76.4, 0.2, 76.0),
			"yaw": PI * 0.5,
		},
		# Plaça, davant de la porta de l'Ajuntament i mirant cap al carrer (sud).
		"raso_from_ajuntament": {
			"position": Vector3(19.0, 0.2, -30.0),
			"yaw": PI,
		},
		# Carrer Major, al costat de la tapa i mirant cap al sud.
		"raso_from_clavegueram": {
			"position": Vector3(2.5, 0.2, 60.2),
			"yaw": PI,
		},
		# Davant de la façana oest del motel, mirant cap al carrer.
		"raso_from_motel": {
			"position": Vector3(34.3, 0.2, 5.0),
			"yaw": PI * 0.5,
		},
	}

	palette = {
		"name": "El Raso",
		"colors": {
			"primary": Color(0.53, 0.43, 0.27), "secondary": Color(0.34, 0.30, 0.24),
			"accent": Color(0.64, 0.30, 0.16), "light": Color(0.96, 0.86, 0.68),
			"glow": Color(0.95, 0.70, 0.36), "dark": Color(0.11, 0.09, 0.065),
		},
	}
	zone_aliases = ["raso_forest", "forest"]
	light_projector = &"street"
	light_shafts = [
		{"from": Vector3(0.0, 4.8, -4.0), "to": Vector3(0.0, 0.2, -4.0), "width": 4.0, "density": 0.010, "color": "glow", "emission": 0.012},
		{"from": Vector3(-6.0, 4.3, -69.0), "to": Vector3(-6.0, 0.2, -69.0), "width": 3.0, "density": 0.010, "color": "glow", "emission": 0.012},
		{"from": Vector3(42.0, 4.2, 35.0), "to": Vector3(42.0, 0.2, 35.0), "width": 3.0, "density": 0.010, "color": "glow", "emission": 0.012},
		{"from": Vector3(19.0, 2.8, -30.5), "to": Vector3(19.0, 0.2, -30.5), "width": 2.4, "density": 0.010, "color": "glow", "emission": 0.012},
	]
	focal_lights = [
		{"name": "FocalPlaca", "pos": Vector3(0.0, 4.7, -4.0), "color": "glow", "energy": 1.2, "range": 12.0, "angle": 46.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalAjuntament", "pos": Vector3(19.0, 2.9, -30.5), "color": "glow", "energy": 1.1, "range": 10.0, "angle": 44.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalEsglesia", "pos": Vector3(-28.0, 2.9, -30.5), "color": "glow", "energy": 1.0, "range": 10.0, "angle": 44.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalMercat", "pos": Vector3(42.0, 4.3, 35.0), "color": "glow", "energy": 1.2, "range": 12.0, "angle": 46.0, "projector": &"street", "volumetric": 1.0},
	]
	ambient_life = {
		"seed": 4201, "exterior": true, "dust": 3, "insects": 0, "steam": 0, "drips": 0,
		"dust_centers": [Vector3(-8.0, 2.8, 0.0), Vector3(10.0, 3.1, 12.0), Vector3(0.0, 2.4, -16.0)],
		"audio_focus": [[&"wind", Vector3(0.0, 2.5, -8.0), -19.0, 6.0, 42.0]],
	}
	decals = {
		"seed": 1201, "exterior": true, "floors": 22,
		"floor_rects": [[-30.0, -27.0, 30.0, 19.0]],
		"floor_kinds": ["oil_stain", "oil_stain", "crack", "crack", "damp_stain", "blood_stain"],
	}
	dressing = {
		"seed": 3201, "exterior": true, "floor_rects": [[-30.0, -27.0, 30.0, 19.0]],
		"papers": 4, "cables": 0, "weeds": 10, "tarps": 0, "drapes": 0, "panels": 0,
	}
	puddles = [
		Vector3(-9.0, 0.17, 1.0), Vector3(8.5, 0.17, 4.0),
		Vector3(-16.0, 0.17, -17.0), Vector3(15.0, 0.17, -18.0),
		Vector3(2.0, 0.14, 46.0), Vector3(42.0, 0.16, 34.0),
	]
