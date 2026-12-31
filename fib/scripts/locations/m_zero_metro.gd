extends "res://scripts/ciutats/ciutat_def.gd"
## Fitxa d'ubicació: M-Zero · El Metro. El món surt de `scripts/ciutats/maqueta_m_zero_metro.gd`.


func _init() -> void:
	_ciutat("m_zero_metro", "M-Zero · El Metro", &"m_zero", {
		"primary": Color(0.36, 0.32, 0.30), "secondary": Color(0.50, 0.32, 0.24),
		"accent": Color(0.62, 0.14, 0.10), "light": Color(1.00, 0.82, 0.62),
		"glow": Color(1.00, 0.46, 0.18), "dark": Color(0.06, 0.05, 0.045),
	})
	weather_zone = ""
	ambience = &"interior"
	light_projector = &"street"
	_planol([-138.0, 138.0, -32.0, 32.0], [
		_sala("Salida de Alcalá", [-109.4, -106.4, 18.4, 31.0], "Salida", "room", "Escala que puja a la Vía de los Trofeos.", {"icon": "gate"}),
		_sala("Puerta de Alcalá", [-119.9, -87.9, 2.8, 18.0], "Puerta de Alcalá", "room", "Estació de volta de rajola, amb un vagó aturat a l'andana."),
		_sala("Ramal Oeste", [-136.4, -120.4, 6.7, 14.1], false, "room", "Ramal que acaba en una esllavissada."),
		_sala("Túnel Inundado", [-87.4, -63.4, 6.7, 14.1], "Túnel", "room", "Túnel amb aigua entre les vies i un altre vagó."),
		_sala("Cuarto de Bombas", [-75.0, -65.0, 14.4, 18.6], false, "room", "Sala de servei on algú hi ha dormit."),
		_sala("Curva de Alcalá", [-63.4, -32.5, -3.7, 14.1], "Curva", "room", "Corba en S cap a Sol."),
		_sala("Boca Abierta Oeste", [-32.5, -16.5, -3.7, 3.7], false, "room", "Túnel obert al cel."),
		_sala("Sol", [-16.5, 16.5, -7.6, 7.6], "Sol", "room", "Estació cremada sota la Zona Cero, on acampen els penitents.", {"icon": "camp"}),
		_sala("Boca Abierta Este", [16.5, 32.5, -3.7, 3.7], false, "room", "Túnel obert al cel."),
		_sala("Curva de Ventas", [32.5, 63.4, -14.1, 3.7], "Curva", "room", "Corba en S cap a Las Ventas."),
		_sala("Túnel de Ventas", [63.4, 87.4, -14.1, -6.7], "Túnel", "room", "Tallat per una esllavissada: es volta per la galeria."),
		_sala("Galería de Servicio", [65.0, 86.4, -18.6, -14.4], "Galería", "room", "Pas de servei que volta l'esllavissada."),
		_sala("Las Ventas", [87.9, 119.9, -18.0, -2.8], "Las Ventas", "room", "Estació de la plaça de toros."),
		_sala("Ramal Este", [120.4, 136.4, -14.1, -6.7], false, "room", "Ramal amb un vagó mort."),
		_sala("Salida de Ventas", [106.4, 109.4, -31.0, -18.4], "Salida", "room", "Escala que puja a la Monumental.", {"icon": "gate"}),
	], [])
	map["floors"] = ["PLANTA ÚNICA"]
	visit_zones = [{"map": "m_zero", "room": "Boca de Metro"}]
	default_arrival = &"m_zero_metro_from_m_zero"
	arrivals = {
		"m_zero_metro_from_m_zero": {"position": Vector3(-107.93, 1.2, 20.4), "yaw": 0.0},
		"m_zero_metro_from_monumental": {"position": Vector3(107.93, 1.2, -20.4), "yaw": PI},
	}
	_portal(["m_zero_metro", "m_zero", 20.0, 45.8, "El Metro"], [-107.9, 30.0, "Sortida a la Vía de los Trofeos"])
	_portal(["m_zero_metro_ventas", "m_zero_monumental", 24.0, 46.6, "El Metro"], [107.9, -30.0, "Sortida a la Monumental"])
	soundscape = {
		"loops": [
			[&"fire", "FocCamp", Vector3(-4.6, 1.0, 0.4), -15.0, 5.0, 34.0, []],
			[&"crowd", "VeusPenitents", Vector3(-4.0, 2.4, 5.4), -23.0, 5.0, 34.0, []],
			[&"wind", "VentForat", Vector3(4.0, 5.0, 0.5), -19.0, 5.0, 40.0, []],
			[&"fire", "FocAlcala", Vector3(-103.9, 1.8, 4.9), -18.0, 4.0, 26.0, []],
			[&"water", "AiguaTunel", Vector3(-68.0, 0.4, 9.5), -20.0, 5.0, 34.0, []],
			[&"drip", "DegoteigTunel", Vector3(-78.0, 3.0, 8.4), -16.0, 5.0, 34.0, []],
			[&"drip", "DegoteigCorba", Vector3(-46.0, 3.0, 5.0), -17.0, 5.0, 34.0, []],
			[&"drip", "DegoteigLlevant", Vector3(48.0, 3.0, -5.0), -17.0, 5.0, 34.0, []],
			[&"hum", "LlumGaleria", Vector3(79.0, 2.4, -16.4), -24.0, 3.0, 18.0, []],
			[&"fire", "FocVentas", Vector3(100.9, 1.0, -10.0), -16.0, 5.0, 34.0, []],
		],
		"calls": [
			[&"chain", "CadenesAndana", Vector3(-8.4, 2.0, -5.6), -20.0, 5.0, 44.0, [], [20.0, 60.0], [0.9, 1.05]],
			[&"iron", "FerrosTunel", Vector3(75.0, 2.0, -10.4), -22.0, 5.0, 60.0, [], [35.0, 90.0], [0.7, 0.9]],
			[&"sheet", "XapaVago", Vector3(-78.0, 2.0, 12.2), -22.0, 5.0, 50.0, [], [30.0, 80.0], [0.8, 1.0]],
		],
	}
	ambient_life = {
		"seed": 4333, "wall_h": 5.4, "dust": 2, "steam": 0, "drips": 0, "lamps": 0,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	}
	decals = {"seed": 4333, "wall_h": 5.4, "walls": 0, "floors": 0, "posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.0, "moss": 0.0, "rust": 0.0}
	dressing = {"seed": 4333, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0}
	light_shafts = [
		{"from": Vector3(4.0, 6.0, 1.0), "to": Vector3(2.0, 0.2, 0.0), "width": 4.0, "density": 0.01, "color": "light", "emission": 0.014},
		{"from": Vector3(-107.93, 7.4, 29.4), "to": Vector3(-107.93, 3.0, 25.0), "width": 2.0, "density": 0.01, "color": "light", "emission": 0.014},
	]
