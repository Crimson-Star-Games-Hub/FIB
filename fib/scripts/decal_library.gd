class_name DecalLibrary
extends RefCounted
## Registre central de les textures de decal (RGBA PNG) de la passada de brutícia.
##
## Les textures viuen a `assets/materials/decals/`. Les que són màscares
## neutres (humitat, guix, esquerdes) es tenyeixen amb `tint`; les que ja són
## d'un color propi (molsa, rovell, oli, sang, cartells i pintades) porten un
## tint gairebé blanc. `mix` és el `albedo_mix` del `Decal` (0 = només sota,
## 1 = només decal) i `w`/`h` són els rangs orientatius en metres.

const ROOT := "res://assets/materials/decals/"

const KINDS := {
	"damp_stain": {
		"file": "damp_stain.png", "tint": Color(0.16, 0.19, 0.16), "mix": 0.64,
		"w": [0.8, 1.8], "h": [0.7, 1.5], "surface": "both",
	},
	"damp_streak": {
		"file": "damp_streak.png", "tint": Color(0.15, 0.18, 0.15), "mix": 0.62,
		"w": [0.45, 1.0], "h": [0.9, 2.2], "surface": "wall",
	},
	"plaster_chip": {
		"file": "plaster_chip.png", "tint": Color(0.86, 0.80, 0.70), "mix": 1.0,
		"w": [0.8, 2.1], "h": [0.6, 1.4], "surface": "wall",
	},
	"crack": {
		"file": "crack.png", "tint": Color(0.07, 0.065, 0.06), "mix": 0.86,
		"w": [0.9, 1.8], "h": [0.9, 1.8], "surface": "both",
	},
	"moss_patch": {
		"file": "moss_patch.png", "tint": Color(0.66, 0.76, 0.58), "mix": 0.95,
		"w": [0.55, 1.3], "h": [0.5, 1.1], "surface": "both",
	},
	"rust_streak": {
		"file": "rust_streak.png", "tint": Color(0.95, 0.86, 0.78), "mix": 0.9,
		"w": [0.4, 0.9], "h": [0.8, 2.0], "surface": "wall",
	},
	"oil_stain": {
		"file": "oil_stain.png", "tint": Color(0.9, 0.9, 0.95), "mix": 0.86,
		"w": [0.8, 2.0], "h": [0.7, 1.7], "surface": "floor",
	},
	"blood_stain": {
		"file": "blood_stain.png", "tint": Color(0.92, 0.86, 0.84), "mix": 1.0,
		"w": [0.5, 1.2], "h": [0.5, 1.2], "surface": "both",
	},
	"poster_hospital": {
		"file": "poster_hospital.png", "tint": Color(1.0, 0.98, 0.94), "mix": 1.0,
		"w": [0.62, 0.62], "h": [0.80, 0.80], "surface": "wall",
	},
	"poster_voluntarios": {
		"file": "poster_voluntarios.png", "tint": Color(1.0, 0.98, 0.94), "mix": 1.0,
		"w": [0.62, 0.62], "h": [0.80, 0.80], "surface": "wall",
	},
	"poster_mercado": {
		"file": "poster_mercado.png", "tint": Color(1.0, 0.98, 0.94), "mix": 1.0,
		"w": [0.62, 0.62], "h": [0.80, 0.80], "surface": "wall",
	},
	"graffiti_no_futuro": {
		"file": "graffiti_no_futuro.png", "tint": Color(0.95, 0.9, 0.88), "mix": 1.0,
		"w": [1.5, 2.0], "h": [1.5, 2.0], "surface": "wall",
	},
	"graffiti_resistid": {
		"file": "graffiti_resistid.png", "tint": Color(0.92, 0.9, 0.86), "mix": 1.0,
		"w": [1.4, 1.9], "h": [1.4, 1.9], "surface": "wall",
	},
	# Marques dels combats (`ImpactEffects`); les `_n` són el seu relleu.
	"impact_stone": {
		"file": "impact_stone.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_stone_n": {
		"file": "impact_stone_n.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_metal": {
		"file": "impact_metal.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_metal_n": {
		"file": "impact_metal_n.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_wood": {
		"file": "impact_wood.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_wood_n": {
		"file": "impact_wood_n.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_glass": {
		"file": "impact_glass.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"impact_glass_n": {
		"file": "impact_glass_n.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.05, 0.3], "h": [0.05, 0.3], "surface": "both",
	},
	"blood_splat": {
		"file": "blood_splat.png", "tint": Color.WHITE, "mix": 1.0,
		"w": [0.28, 0.6], "h": [0.28, 0.6], "surface": "both",
	},
}

static var _textures: Dictionary = {}
static var _missing: Dictionary = {}


static func kind_names() -> Array:
	return KINDS.keys()


static func has_kind(kind: String) -> bool:
	return KINDS.has(kind)


## Retorna la textura del decal (o null si no existeix); es comparteix la càrrega.
static func texture(kind: String) -> Texture2D:
	if _textures.has(kind):
		return _textures[kind]
	if _missing.has(kind) or not KINDS.has(kind):
		return null
	var path: String = ROOT + String(KINDS[kind]["file"])
	if not ResourceLoader.exists(path):
		_missing[kind] = true
		return null
	var tex := load(path) as Texture2D
	if tex == null:
		_missing[kind] = true
		return null
	_textures[kind] = tex
	return tex


static func spec(kind: String) -> Dictionary:
	return KINDS.get(kind, {})
