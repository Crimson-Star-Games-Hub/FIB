class_name ZonePalette
extends RefCounted
## Paleta de 6 colors per zona (Fase E — coherència d'estil 2D/3D).
##
## Cada zona del joc té una paleta pròpia de 6 colors amb rols fixos:
##   `primary`   — color dominant de l'entorn (parets, roba de feina, terra)
##   `secondary` — color de suport (fusta, metall vell, teixit)
##   `accent`    — color d'accent (llums d'avís, sang, rovell, detalls)
##   `light`     — to càlid/fred de la llum interior o ambiental
##   `glow`      — to del halo/emissió de llums i focus
##   `dark`      — ombra/contorn per a decals i fustes fosques
##
## S'usa de manera centralitzada per `AmbientLife` (llums), `DecalPass`
## (tints de decals), els personatges modulars (to de la roba) i qualsevol
## color d'escena que abans anava solt pel codi.

const ZONES := {
	"mansion": {
		"name": "Mansió",
		"colors": {
			"primary": Color(0.16, 0.14, 0.13), "secondary": Color(0.28, 0.22, 0.16),
			"accent": Color(0.72, 0.50, 0.20), "light": Color(1.00, 0.86, 0.64),
			"glow": Color(1.00, 0.74, 0.38), "dark": Color(0.055, 0.048, 0.045),
		},
	},
	"hospital": {
		"name": "Hospital",
		"colors": {
			"primary": Color(0.42, 0.50, 0.46), "secondary": Color(0.55, 0.56, 0.52),
			"accent": Color(0.56, 0.18, 0.16), "light": Color(0.80, 0.94, 0.86),
			"glow": Color(0.58, 0.92, 0.74), "dark": Color(0.10, 0.15, 0.14),
		},
	},
	"esglesia": {
		"name": "Església",
		"colors": {
			"primary": Color(0.34, 0.30, 0.27), "secondary": Color(0.42, 0.31, 0.20),
			"accent": Color(0.55, 0.14, 0.12), "light": Color(1.00, 0.88, 0.66),
			"glow": Color(1.00, 0.72, 0.34), "dark": Color(0.07, 0.06, 0.06),
		},
	},
	"ajuntament": {
		"name": "Ajuntament",
		"colors": {
			"primary": Color(0.30, 0.31, 0.30), "secondary": Color(0.38, 0.30, 0.20),
			"accent": Color(0.68, 0.48, 0.18), "light": Color(0.98, 0.90, 0.72),
			"glow": Color(0.95, 0.76, 0.42), "dark": Color(0.075, 0.075, 0.07),
		},
	},
	"motel": {
		"name": "Motel",
		"colors": {
			"primary": Color(0.30, 0.22, 0.20), "secondary": Color(0.46, 0.34, 0.24),
			"accent": Color(0.78, 0.26, 0.42), "light": Color(1.00, 0.82, 0.66),
			"glow": Color(1.00, 0.38, 0.58), "dark": Color(0.085, 0.06, 0.07),
		},
	},
	"casa_raso": {
		"name": "Cases d'El Raso",
		"colors": {
			"primary": Color(0.44, 0.39, 0.31), "secondary": Color(0.36, 0.27, 0.19),
			"accent": Color(0.56, 0.28, 0.15), "light": Color(0.98, 0.88, 0.70),
			"glow": Color(0.96, 0.72, 0.38), "dark": Color(0.10, 0.085, 0.07),
		},
	},
	"catacumbes": {
		"name": "Catacumbes",
		"colors": {
			"primary": Color(0.24, 0.23, 0.20), "secondary": Color(0.33, 0.28, 0.22),
			"accent": Color(0.38, 0.46, 0.26), "light": Color(0.86, 0.82, 0.64),
			"glow": Color(0.72, 0.76, 0.42), "dark": Color(0.035, 0.035, 0.03),
		},
	},
	"clavegueram": {
		"name": "Clavegueram",
		"colors": {
			"primary": Color(0.19, 0.26, 0.23), "secondary": Color(0.30, 0.27, 0.18),
			"accent": Color(0.58, 0.38, 0.16), "light": Color(0.72, 0.90, 0.78),
			"glow": Color(0.46, 0.84, 0.62), "dark": Color(0.035, 0.055, 0.05),
		},
	},
	"bunker": {
		"name": "Búnquer",
		"colors": {
			"primary": Color(0.25, 0.27, 0.22), "secondary": Color(0.33, 0.31, 0.25),
			"accent": Color(0.66, 0.17, 0.13), "light": Color(0.92, 0.78, 0.58),
			"glow": Color(1.00, 0.26, 0.18), "dark": Color(0.05, 0.055, 0.045),
		},
	},
	"fabrica_conserves": {
		"name": "Fàbrica de conserves",
		"colors": {
			"primary": Color(0.34, 0.40, 0.36), "secondary": Color(0.46, 0.36, 0.24),
			"accent": Color(0.70, 0.32, 0.16), "light": Color(0.90, 0.90, 0.78),
			"glow": Color(0.94, 0.74, 0.44), "dark": Color(0.075, 0.085, 0.08),
		},
	},
	"fabrica_hierros": {
		"name": "Fàbrica de ferros",
		"colors": {
			"primary": Color(0.25, 0.26, 0.28), "secondary": Color(0.35, 0.30, 0.25),
			"accent": Color(0.62, 0.28, 0.14), "light": Color(0.86, 0.83, 0.74),
			"glow": Color(0.92, 0.60, 0.32), "dark": Color(0.045, 0.05, 0.055),
		},
	},
	"fabrica_textiles": {
		"name": "Fàbrica tèxtil",
		"colors": {
			"primary": Color(0.39, 0.37, 0.40), "secondary": Color(0.48, 0.38, 0.34),
			"accent": Color(0.64, 0.26, 0.34), "light": Color(0.92, 0.88, 0.78),
			"glow": Color(0.88, 0.58, 0.62), "dark": Color(0.08, 0.075, 0.085),
		},
	},
	"raso": {
		"name": "El Raso",
		"colors": {
			"primary": Color(0.53, 0.43, 0.27), "secondary": Color(0.34, 0.30, 0.24),
			"accent": Color(0.64, 0.30, 0.16), "light": Color(0.96, 0.86, 0.68),
			"glow": Color(0.95, 0.70, 0.36), "dark": Color(0.11, 0.09, 0.065),
		},
	},
	"platja": {
		"name": "Platja",
		"colors": {
			"primary": Color(0.72, 0.63, 0.46), "secondary": Color(0.28, 0.42, 0.46),
			"accent": Color(0.66, 0.30, 0.16), "light": Color(1.00, 0.92, 0.74),
			"glow": Color(1.00, 0.60, 0.30), "dark": Color(0.09, 0.13, 0.15),
		},
	},
	"camp_vandals": {
		"name": "Camp dels Vàndalos",
		"colors": {
			"primary": Color(0.21, 0.18, 0.12), "secondary": Color(0.37, 0.27, 0.17),
			"accent": Color(0.64, 0.16, 0.11), "light": Color(1.00, 0.78, 0.50),
			"glow": Color(1.00, 0.56, 0.24), "dark": Color(0.05, 0.045, 0.038),
		},
	},
	"caos_arrabal": {
		"name": "Ciudad Caos · El Arrabal",
		"colors": {
			"primary": Color(0.36, 0.34, 0.30), "secondary": Color(0.42, 0.30, 0.20),
			"accent": Color(0.68, 0.30, 0.14), "light": Color(0.98, 0.86, 0.66),
			"glow": Color(1.00, 0.68, 0.34), "dark": Color(0.065, 0.06, 0.055),
		},
	},
	"caos_casco": {
		"name": "Ciudad Caos · El Casco Viejo",
		"colors": {
			"primary": Color(0.42, 0.36, 0.29), "secondary": Color(0.36, 0.27, 0.20),
			"accent": Color(0.56, 0.20, 0.14), "light": Color(0.98, 0.86, 0.66),
			"glow": Color(1.00, 0.70, 0.38), "dark": Color(0.075, 0.065, 0.055),
		},
	},
	"caos_caridad": {
		"name": "Hospital de la Caridad",
		"colors": {
			"primary": Color(0.40, 0.34, 0.27), "secondary": Color(0.44, 0.30, 0.20),
			"accent": Color(0.60, 0.18, 0.14), "light": Color(1.00, 0.86, 0.64),
			"glow": Color(1.00, 0.72, 0.38), "dark": Color(0.07, 0.055, 0.045),
		},
	},
	"caos_coso": {
		"name": "El Coso",
		"colors": {
			"primary": Color(0.38, 0.24, 0.17), "secondary": Color(0.32, 0.24, 0.16),
			"accent": Color(0.62, 0.16, 0.11), "light": Color(1.00, 0.78, 0.52),
			"glow": Color(1.00, 0.50, 0.24), "dark": Color(0.06, 0.04, 0.032),
		},
	},
	"caos_ensanche": {
		"name": "Ciudad Caos · El Ensanche",
		"colors": {
			"primary": Color(0.34, 0.37, 0.40), "secondary": Color(0.27, 0.29, 0.31),
			"accent": Color(0.68, 0.52, 0.24), "light": Color(0.88, 0.92, 0.96),
			"glow": Color(0.95, 0.78, 0.44), "dark": Color(0.055, 0.06, 0.065),
		},
	},
	"caos_embajada": {
		"name": "Embaixada de la Confederació de l'Ebre",
		"colors": {
			"primary": Color(0.07, 0.07, 0.09), "secondary": Color(0.20, 0.14, 0.08),
			"accent": Color(0.85, 0.65, 0.26), "light": Color(1.00, 0.82, 0.50),
			"glow": Color(1.00, 0.72, 0.34), "dark": Color(0.025, 0.022, 0.025),
		},
	},
	"caos_estacion": {
		"name": "Ciudad Caos · La Estación",
		"colors": {
			"primary": Color(0.22, 0.23, 0.25), "secondary": Color(0.28, 0.20, 0.16),
			"accent": Color(0.24, 0.46, 0.38), "light": Color(0.78, 0.86, 0.96),
			"glow": Color(1.00, 0.30, 0.20), "dark": Color(0.045, 0.05, 0.055),
		},
	},
	"caos_almacen": {
		"name": "Almacén de la Estación",
		"colors": {
			"primary": Color(0.24, 0.20, 0.17), "secondary": Color(0.30, 0.24, 0.18),
			"accent": Color(0.62, 0.28, 0.12), "light": Color(0.80, 0.86, 0.92),
			"glow": Color(0.75, 0.86, 1.00), "dark": Color(0.04, 0.045, 0.05),
		},
	},
}

const ROLE_KEYS: Array[String] = ["primary", "secondary", "accent", "light", "glow", "dark"]

## Àlies d'escenes/noms usats en altres bandes del codi.
const ZONE_ALIASES := {
	"house": "casa_raso", "casa": "casa_raso", "church": "esglesia", "sewer": "clavegueram",
	"factory": "fabrica_conserves", "fabrica": "fabrica_conserves", "beach": "platja",
	"raso_forest": "raso", "forest": "raso", "mansion_scene": "mansion", "hospital_scene": "hospital",
	"camp": "camp_vandals", "vandals": "camp_vandals", "campamento": "camp_vandals",
	"ciudad_caos": "caos_arrabal", "caos": "caos_arrabal",
	"casco": "caos_casco", "casco_viejo": "caos_casco", "caridad": "caos_caridad",
	"coso": "caos_coso", "ensanche": "caos_ensanche", "embajada": "caos_embajada",
	"embajada_cde": "caos_embajada", "estacion": "caos_estacion",
	"estacion_almacen": "caos_almacen", "almacen": "caos_almacen",
}


static func normalize_zone(zone: String) -> String:
	var key := zone.strip_edges().to_lower()
	if ZONES.has(key):
		return key
	if ZONE_ALIASES.has(key):
		return String(ZONE_ALIASES[key])
	return "raso"


static func has_zone(zone: String) -> bool:
	return ZONES.has(normalize_zone(zone))


static func zone_names() -> Array[String]:
	var out: Array[String] = []
	for k in ZONES.keys():
		out.append(String(k))
	return out


## Diccionari de 6 colors amb rols (`primary`, `secondary`, `accent`, `light`, `glow`, `dark`).
static func palette(zone: String) -> Dictionary:
	return (ZONES[normalize_zone(zone)] as Dictionary)["colors"]


## Llista de 6 colors en ordre de rols (per validar i recórrer).
static func colors(zone: String) -> Array[Color]:
	var pal := palette(zone)
	var out: Array[Color] = []
	for role in ROLE_KEYS:
		out.append(pal[role] as Color)
	return out


static func color(zone: String, role: String) -> Color:
	var pal := palette(zone)
	return pal.get(role, Color.WHITE) as Color


static func primary(zone: String) -> Color:
	return color(zone, "primary")


static func secondary(zone: String) -> Color:
	return color(zone, "secondary")


static func accent(zone: String) -> Color:
	return color(zone, "accent")


static func light(zone: String) -> Color:
	return color(zone, "light")


static func glow(zone: String) -> Color:
	return color(zone, "glow")


static func dark(zone: String) -> Color:
	return color(zone, "dark")


## Color de llum per a un tipus de llum d'`AmbientLife`: els tons càlids i
## freds surten de la paleta de la zona; el vermell d'emergència es conserva
## però barrejat amb l'accent perquè pertanyi a la zona.
static func lamp_color(zone: String, kind: String) -> Color:
	var pal := palette(zone)
	match kind:
		"red":
			return (pal["accent"] as Color).lerp(Color(1.0, 0.20, 0.14), 0.62)
		"cold":
			return (pal["light"] as Color).lerp(Color(0.72, 0.90, 1.0), 0.38)
		_:
			return (pal["light"] as Color).lerp(pal["glow"] as Color, 0.36)


## To del halo/emissió del llum.
static func lamp_glow(zone: String, kind: String) -> Color:
	var pal := palette(zone)
	match kind:
		"red":
			return (pal["accent"] as Color).lerp(Color(1.0, 0.22, 0.14), 0.55)
		"cold":
			return (pal["glow"] as Color).lerp(Color(0.56, 0.90, 0.88), 0.45)
		_:
			return (pal["glow"] as Color).lerp(pal["light"] as Color, 0.20)


## Aplica la paleta de la zona a un tint de decal existent (conserva l'alfa).
static func decal_tint(zone: String, kind: String, base: Color) -> Color:
	if zone.is_empty():
		return base
	var pal := palette(zone)
	var role := "secondary"
	var blend := 0.30
	if kind.contains("poster") or kind.contains("graffiti"):
		role = "light"
		blend = 0.18
		match kind:
			"poster_voluntarios":
				role = "accent"
				blend = 0.32
			"poster_hospital":
				role = "primary"
				blend = 0.28
			"poster_mercado":
				role = "accent"
				blend = 0.26
			"graffiti_resistid":
				role = "glow"
				blend = 0.30
			"graffiti_no_futuro":
				role = "accent"
				blend = 0.30
	else:
		match kind:
			"moss_patch":
				role = "primary"
				blend = 0.42
			"rust_streak":
				role = "accent"
				blend = 0.36
			"blood_stain", "blood_splat":
				role = "accent"
				blend = 0.28
			"oil_stain", "damp_stain", "damp_streak", "crack":
				role = "dark"
				blend = 0.34
			"plaster_chip":
				role = "secondary"
				blend = 0.24
	var tinted := base.lerp(pal.get(role, Color.WHITE) as Color, blend)
	tinted.a = base.a
	return tinted


## Barreja un color de roba amb l'accent de la zona (tints dels personatges).
static func outfit_tint(zone: String, base: Color, amount: float = 0.18) -> Color:
	if zone.is_empty():
		return base
	var out := base.lerp(accent(zone), clampf(amount, 0.0, 1.0))
	out.a = base.a
	return out
