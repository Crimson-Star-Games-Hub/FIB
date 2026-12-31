extends RefCounted
## Paleta i estils Art Deco del plànol local (`map_canvas.gd`).
## Cada tipus de zona (`kind` a `map_data.gd`) té el seu farcit, vora i trama.

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_BRIGHT := Color(1.0, 0.86, 0.50)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const GOLD_FAINT := Color(0.42, 0.33, 0.14)
const INK := Color(0.035, 0.033, 0.03)
const TEXT_SOFT := Color(0.92, 0.87, 0.76)
const TEXT_MUTED := Color(0.66, 0.61, 0.52)
const TEXT_FAINT := Color(0.46, 0.43, 0.37)
const CANVAS_BG := Color(0.030, 0.027, 0.024, 1.0)
const PANEL_TOOLTIP_BG := Color(0.052, 0.047, 0.040, 0.97)

## Ordre de dibuix: primer el terra (carrers, aigua, terreny), després places,
## sales i passadissos, i al final els edificis i les escales.
const KIND_LAYER := {
	"ghost": -1,
	"street": 0, "sand": 0, "water": 0, "terrain": 0, "rubble": 0,
	"plaza": 1,
	"corridor": 2, "room": 2,
	"building": 3, "market": 3, "stairs": 3, "void": 3,
}

## Els blocs on no s'entra van per sobre de carrers i places i per sota dels edificis.
const BLOCK_LAYER := 3

const KIND_STYLES := {
	"room": {
		"fill": Color(0.105, 0.092, 0.076, 0.97),
		"border": Color(0.56, 0.44, 0.20, 0.92),
		"width": 2.4, "pattern": "plain",
	},
	"corridor": {
		"fill": Color(0.125, 0.104, 0.078, 0.97),
		"border": Color(0.50, 0.40, 0.19, 0.88),
		"width": 2.0, "pattern": "planks",
	},
	"building": {
		"fill": Color(0.170, 0.140, 0.095, 0.98),
		"border": Color(0.80, 0.62, 0.27, 1.0),
		"width": 2.6, "pattern": "frame", "shadow": true,
	},
	"market": {
		"fill": Color(0.150, 0.118, 0.075, 0.98),
		"border": Color(0.78, 0.58, 0.25, 1.0),
		"width": 2.4, "pattern": "planks", "shadow": true,
	},
	"street": {
		"fill": Color(0.060, 0.057, 0.052, 0.96),
		"border": Color(0.32, 0.27, 0.16, 0.55),
		"width": 1.2, "pattern": "dots",
	},
	"plaza": {
		"fill": Color(0.086, 0.078, 0.064, 0.97),
		"border": Color(0.44, 0.35, 0.17, 0.72),
		"width": 1.4, "pattern": "tiles",
	},
	"sand": {
		"fill": Color(0.125, 0.108, 0.080, 0.97),
		"border": Color(0.46, 0.39, 0.22, 0.72),
		"width": 1.4, "pattern": "dots_fine",
	},
	"water": {
		"fill": Color(0.032, 0.072, 0.085, 0.97),
		"border": Color(0.25, 0.42, 0.44, 0.80),
		"width": 1.5, "pattern": "waves",
	},
	"terrain": {
		"fill": Color(0.050, 0.070, 0.054, 0.97),
		"border": Color(0.30, 0.36, 0.22, 0.65),
		"width": 1.4, "pattern": "ticks",
	},
	"block": {
		"fill": Color(0.098, 0.088, 0.076, 0.97),
		"border": Color(0.46, 0.37, 0.19, 0.70),
		"width": 1.2, "pattern": "diagonal",
	},
	"rubble": {
		"fill": Color(0.082, 0.074, 0.066, 0.97),
		"border": Color(0.42, 0.35, 0.24, 0.75),
		"width": 1.5, "pattern": "cross",
	},
	"stairs": {
		"fill": Color(0.185, 0.150, 0.085, 0.98),
		"border": Color(0.58, 0.46, 0.21, 0.95),
		"width": 1.8, "pattern": "treads",
	},
	"void": {
		"fill": Color(0.018, 0.018, 0.020, 1.0),
		"border": Color(0.24, 0.20, 0.11, 0.70),
		"width": 1.2, "pattern": "diagonal",
	},
	"ghost": {
		"fill": Color(0.11, 0.095, 0.075, 0.22),
		"border": Color(0.60, 0.47, 0.20, 0.45),
		"width": 1.1, "pattern": "plain",
	},
	"undiscovered": {
		"fill": Color(0.028, 0.028, 0.032, 0.94),
		"border": Color(0.42, 0.35, 0.18, 0.50),
		"width": 1.3, "pattern": "diagonal",
	},
}


static func kind_style(kind: String) -> Dictionary:
	return KIND_STYLES.get(kind, KIND_STYLES["room"])


static func kind_layer(kind: String) -> int:
	return int(KIND_LAYER.get(kind, 2))


## Color de l'etiqueta segons el tipus de zona (jerarquia visual del plànol).
static func label_color(kind: String, is_stair: bool = false) -> Color:
	if is_stair:
		return Color(0.88, 0.71, 0.35)
	if kind == "building" or kind == "market":
		return Color(1.0, 0.90, 0.64)
	if kind == "water":
		return Color(0.64, 0.80, 0.82)
	if kind in ["street", "terrain", "sand", "rubble"]:
		return TEXT_MUTED
	return TEXT_SOFT
