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

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

static var ZONES: Dictionary = LocationRegistryScript.table("zone", "palette")

const ROLE_KEYS: Array[String] = ["primary", "secondary", "accent", "light", "glow", "dark"]

## Àlies d'escenes/noms usats en altres bandes del codi.
static var ZONE_ALIASES: Dictionary = LocationRegistryScript.zone_aliases()


static func normalize_zone(zone: String) -> String:
	var key := zone.strip_edges().to_lower()
	if ZONES.has(key):
		return key
	if ZONE_ALIASES.has(key):
		return String(ZONE_ALIASES[key])
	return "raso"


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
