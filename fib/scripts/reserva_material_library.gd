class_name ReservaMaterialLibrary
extends RefCounted
## Materials `MAT_Rv*` del kit de reserva (`assets/models/reserva/`). La resta de
## noms surten de les biblioteques d'El Raso, dels mobles i de la mansió.
##
## Cada fila de `ROWS` és com les de `FurnitureMaterialLibrary`:
## [textura, color, rugositat, metall, escala, relleu, extres, color de cantell].

const PREFIX := "MAT_Rv"
const TEX_ROOT := "res://assets/materials/reserva/"
const RUSTY := FurnitureMaterialLibrary.RUST_EDGE
const WOOD := FurnitureMaterialLibrary.WOOD_EDGE
const CLOTH := FurnitureMaterialLibrary.CLOTH
const BARE := FurnitureMaterialLibrary.BARE
const SOFT := {"edge_strength": 0.2, "streak": 0.05, "grime_amount": 0.5}
const RAW := {"edge_strength": 0.3, "edge_roughness": 0.9, "streak": 0.15, "grime_amount": 0.6}
const PLANT := {"edge_strength": 0.4, "streak": 0.0, "grime_amount": 0.35, "variation": 0.3}

const ROWS := {
	# Plàstics
	"PlasticRed": ["plaster001", Color(0.50, 0.07, 0.05), 0.38, 0.0, 1.0, 0.1, SOFT, Color(0.62, 0.30, 0.25)],
	"PlasticOrange": ["plaster001", Color(0.66, 0.26, 0.05), 0.38, 0.0, 1.0, 0.1, SOFT, Color(0.72, 0.45, 0.28)],
	"PlasticYellow": ["plaster001", Color(0.70, 0.54, 0.10), 0.38, 0.0, 1.0, 0.1, SOFT, Color(0.74, 0.64, 0.35)],
	"PlasticGreen": ["plaster001", Color(0.10, 0.32, 0.17), 0.38, 0.0, 1.0, 0.1, SOFT, Color(0.34, 0.48, 0.38)],
	"PlasticBlue": ["plaster001", Color(0.08, 0.21, 0.42), 0.38, 0.0, 1.0, 0.1, SOFT, Color(0.36, 0.45, 0.58)],
	"PlasticPink": ["plaster001", Color(0.66, 0.34, 0.37), 0.42, 0.0, 1.0, 0.1, SOFT, Color(0.72, 0.52, 0.52)],
	"PlasticWhite": ["plaster001", Color(0.72, 0.70, 0.64), 0.40, 0.0, 1.0, 0.1, SOFT, Color(0.62, 0.57, 0.46)],
	"PlasticBlack": ["plaster001", Color(0.035, 0.036, 0.038), 0.46, 0.0, 1.0, 0.2, SOFT, Color(0.14, 0.14, 0.14)],
	"PlasticGrey": ["plaster001", Color(0.27, 0.28, 0.28), 0.50, 0.0, 1.0, 0.15, SOFT, Color(0.42, 0.42, 0.40)],
	# Xapa i ferro pintats
	"PaintSky": ["plaster001", Color(0.34, 0.50, 0.56), 0.42, 0.0, 0.5, 0.15, RUSTY],
	"PaintMint": ["plaster001", Color(0.45, 0.60, 0.50), 0.42, 0.0, 0.5, 0.15, RUSTY],
	"PaintPink": ["plaster001", Color(0.66, 0.42, 0.40), 0.42, 0.0, 0.5, 0.15, RUSTY],
	"PaintNavy": ["plaster001", Color(0.05, 0.09, 0.17), 0.40, 0.0, 0.5, 0.15, RUSTY],
	"PaintOlive": ["plaster001", Color(0.20, 0.22, 0.12), 0.66, 0.0, 0.5, 0.2, RUSTY],
	"PaintSand": ["plaster001", Color(0.52, 0.44, 0.30), 0.62, 0.0, 0.5, 0.2, RUSTY],
	"PaintCream": ["plaster001", Color(0.68, 0.61, 0.47), 0.42, 0.0, 0.5, 0.15, RUSTY],
	"PaintWhite": ["plaster001", Color(0.72, 0.71, 0.66), 0.42, 0.0, 0.5, 0.15, RUSTY],
	"PaintOrange": ["plaster001", Color(0.60, 0.23, 0.05), 0.44, 0.0, 0.5, 0.15, RUSTY],
	"PaintYellow": ["plaster001", Color(0.66, 0.46, 0.06), 0.46, 0.0, 0.5, 0.15, RUSTY],
	"PaintMaroon": ["plaster001", Color(0.20, 0.045, 0.045), 0.42, 0.0, 0.5, 0.15, RUSTY],
	"PaintForest": ["plaster001", Color(0.06, 0.14, 0.09), 0.44, 0.0, 0.5, 0.15, RUSTY],
	# Teles
	"Denim": ["fabric019", Color(0.12, 0.19, 0.30), 0.95, 0.0, 3.0, 0.9, CLOTH, Color(0.34, 0.42, 0.52)],
	"CanvasOlive": ["fabric019", Color(0.21, 0.22, 0.13), 0.96, 0.0, 2.6, 1.0, CLOTH, Color(0.32, 0.33, 0.22)],
	"CanvasSand": ["fabric019", Color(0.52, 0.44, 0.31), 0.96, 0.0, 2.6, 1.0, CLOTH, Color(0.62, 0.54, 0.40)],
	"CanvasBlue": ["fabric019", Color(0.12, 0.25, 0.38), 0.94, 0.0, 2.6, 0.9, CLOTH, Color(0.30, 0.42, 0.52)],
	"CanvasRed": ["fabric019", Color(0.44, 0.09, 0.07), 0.94, 0.0, 2.6, 0.9, CLOTH, Color(0.56, 0.26, 0.21)],
	"CanvasOrange": ["fabric019", Color(0.60, 0.27, 0.08), 0.94, 0.0, 2.6, 0.9, CLOTH, Color(0.68, 0.42, 0.24)],
	"TweedBrown": ["fabric019", Color(0.27, 0.18, 0.11), 0.96, 0.0, 3.0, 1.1, CLOTH, Color(0.38, 0.28, 0.19)],
	"CordOrange": ["fabric030", Color(0.55, 0.25, 0.08), 0.95, 0.0, 2.6, 0.8, CLOTH, Color(0.66, 0.40, 0.21)],
	"CordOlive": ["fabric030", Color(0.29, 0.29, 0.14), 0.95, 0.0, 2.6, 0.8, CLOTH, Color(0.42, 0.42, 0.26)],
	"VelvetBlue": ["fabric030", Color(0.05, 0.10, 0.23), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.16, 0.24, 0.38)],
	"VelvetPurple": ["fabric030", Color(0.15, 0.05, 0.17), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.28, 0.15, 0.30)],
	"VelvetBlack": ["fabric030", Color(0.030, 0.028, 0.030), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.12, 0.11, 0.11)],
	"SilkGold": ["fabric030", Color(0.58, 0.42, 0.17), 0.50, 0.0, 2.2, 0.4, CLOTH, Color(0.70, 0.55, 0.30)],
	"KnitGrey": ["fabric019", Color(0.34, 0.34, 0.33), 0.97, 0.0, 3.0, 1.3, CLOTH, Color(0.46, 0.46, 0.44)],
	"CarpetGrey": ["carpet015", Color(0.27, 0.27, 0.26), 0.97, 0.0, 1.5, 0.9, CLOTH, Color(0.36, 0.36, 0.34)],
	"Burlap": ["fabric019", Color(0.40, 0.30, 0.18), 0.97, 0.0, 2.2, 1.5, CLOTH, Color(0.52, 0.41, 0.27)],
	"TarpBlue": ["fabric019", Color(0.10, 0.25, 0.42), 0.55, 0.0, 2.0, 0.6, CLOTH, Color(0.32, 0.45, 0.58)],
	"Rope": ["fabric019", Color(0.47, 0.37, 0.23), 0.96, 0.0, 5.0, 1.5, CLOTH, Color(0.58, 0.48, 0.33)],
	"LeatherBlack": ["leather037", Color(0.040, 0.037, 0.035), 0.42, 0.0, 1.6, 0.45, CLOTH, Color(0.18, 0.15, 0.13)],
	"LeatherCream": ["leather037", Color(0.58, 0.50, 0.37), 0.46, 0.0, 1.6, 0.4, CLOTH, Color(0.46, 0.36, 0.24)],
	"LeatherOxblood": ["leather037", Color(0.20, 0.045, 0.040), 0.40, 0.0, 1.6, 0.45, CLOTH, Color(0.36, 0.15, 0.12)],
	# Fustes
	"Ebony": ["wood051", Color(0.055, 0.042, 0.035), 0.30, 0.0, 0.9, 0.25, {"edge_strength": 0.3, "streak": 0.0, "grime_amount": 0.4, "clearcoat": 0.35}, Color(0.17, 0.12, 0.09)],
	"Birch": ["wood060", Color(0.60, 0.47, 0.31), 0.52, 0.0, 0.9, 0.35, WOOD, Color(0.68, 0.56, 0.40)],
	"Mahogany": ["wood051", Color(0.25, 0.085, 0.045), 0.34, 0.0, 0.9, 0.3, WOOD, Color(0.42, 0.20, 0.12)],
	"Plywood": ["wood060", Color(0.52, 0.39, 0.24), 0.80, 0.0, 0.7, 0.5, WOOD, Color(0.60, 0.47, 0.31)],
	"WoodGrey": ["wood051", Color(0.33, 0.30, 0.26), 0.90, 0.0, 0.8, 1.2, WOOD, Color(0.45, 0.42, 0.37)],
	"WoodBurnt": ["wood066", Color(0.040, 0.035, 0.032), 0.94, 0.0, 1.0, 1.5, WOOD, Color(0.11, 0.095, 0.085)],
	"WoodWhite": ["wood051", Color(0.66, 0.63, 0.55), 0.72, 0.0, 0.8, 0.5, WOOD, Color(0.40, 0.32, 0.23)],
	"WoodBlue": ["wood051", Color(0.17, 0.32, 0.38), 0.72, 0.0, 0.8, 0.7, WOOD, Color(0.42, 0.34, 0.25)],
	"WoodRed": ["wood066", Color(0.36, 0.09, 0.06), 0.70, 0.0, 0.8, 0.7, WOOD, Color(0.42, 0.30, 0.21)],
	"WoodGreen": ["wood051", Color(0.13, 0.25, 0.17), 0.70, 0.0, 0.8, 0.7, WOOD, Color(0.40, 0.33, 0.24)],
	"Wicker": ["fabric019", Color(0.47, 0.32, 0.17), 0.82, 0.0, 2.6, 1.6, CLOTH, Color(0.58, 0.43, 0.26)],
	# Metalls
	"Gold": ["brass048a", Color(0.80, 0.56, 0.22), 0.24, 1.0, 1.0, 0.3, BARE, Color(0.95, 0.76, 0.42)],
	# Daurat pintat dels rètols: el metall pur sobre negre no reflecteix res i no es llegeix.
	"SignGold": ["brass048a", Color(0.88, 0.64, 0.27), 0.42, 0.25, 0.8, 0.3, BARE, Color(0.98, 0.80, 0.46)],
	"Aluminium": ["metal046a", Color(0.58, 0.59, 0.59), 0.40, 0.85, 1.0, 0.25, BARE, Color(0.74, 0.75, 0.75)],
	"Galvanized": ["metal009", Color(0.44, 0.46, 0.47), 0.52, 0.7, 1.0, 0.5, BARE, Color(0.58, 0.60, 0.60)],
	"CastIron": ["metal053c", Color(0.085, 0.083, 0.082), 0.68, 0.7, 1.2, 0.9, BARE, Color(0.24, 0.23, 0.22)],
	"BurntMetal": ["rust009", Color(0.17, 0.115, 0.085), 0.92, 0.3, 0.9, 1.0, RAW, Color(0.30, 0.19, 0.13)],
	"RustLight": ["rust009", Color(0.52, 0.30, 0.17), 0.88, 0.2, 0.9, 0.9, RAW, Color(0.36, 0.25, 0.18)],
	"Lead": ["metal009", Color(0.24, 0.25, 0.27), 0.62, 0.7, 1.0, 0.5, BARE, Color(0.38, 0.39, 0.41)],
	# Obra i pedra
	"Concrete": ["concrete034", Color(0.44, 0.43, 0.40), 0.90, 0.0, 0.5, 1.2, RAW, Color(0.52, 0.51, 0.47)],
	"ConcreteDark": ["concrete036", Color(0.24, 0.24, 0.23), 0.92, 0.0, 0.5, 1.3, RAW, Color(0.33, 0.33, 0.31)],
	"Brick": ["bricks023", Color(0.48, 0.26, 0.18), 0.92, 0.0, 0.62, 1.3, RAW, Color(0.52, 0.34, 0.25)],
	"BrickPlain": ["plaster007", Color(0.45, 0.21, 0.13), 0.93, 0.0, 1.6, 1.0, RAW, Color(0.55, 0.33, 0.23)],
	"PlasterWhite": ["plaster003", Color(0.66, 0.63, 0.55), 0.92, 0.0, 0.6, 0.7, RAW, Color(0.54, 0.49, 0.40)],
	"PlasterOchre": ["plaster003", Color(0.55, 0.38, 0.19), 0.92, 0.0, 0.6, 0.7, RAW, Color(0.60, 0.50, 0.36)],
	"Gypsum": ["plaster007", Color(0.68, 0.66, 0.60), 0.95, 0.0, 1.4, 0.8, RAW, Color(0.72, 0.70, 0.64)],
	"Sandstone": ["concrete034", Color(0.58, 0.45, 0.29), 0.90, 0.0, 0.7, 1.2, RAW, Color(0.66, 0.54, 0.38)],
	"Slate": ["concrete036", Color(0.13, 0.14, 0.16), 0.78, 0.0, 0.8, 1.0, RAW, Color(0.24, 0.25, 0.27)],
	"Rock": ["concrete031", Color(0.37, 0.34, 0.29), 0.95, 0.0, 0.6, 1.6, RAW, Color(0.48, 0.45, 0.39)],
	"Asphalt": ["asphalt026c", Color(0.095, 0.098, 0.10), 0.93, 0.0, 0.8, 1.0, RAW, Color(0.18, 0.18, 0.18)],
	"MarbleWhite": ["marble012", Color(0.70, 0.68, 0.63), 0.26, 0.0, 0.5, 0.15, SOFT, Color(0.58, 0.55, 0.48)],
	"MarbleGreen": ["marble016", Color(0.09, 0.21, 0.15), 0.24, 0.0, 0.55, 0.15, SOFT, Color(0.20, 0.30, 0.24)],
	"MarbleRed": ["marble016", Color(0.30, 0.09, 0.07), 0.24, 0.0, 0.55, 0.15, SOFT, Color(0.42, 0.22, 0.18)],
	"TileWhite": ["plaster001", Color(0.72, 0.71, 0.66), 0.20, 0.0, 0.7, 0.06, SOFT, Color(0.46, 0.42, 0.34)],
	"TileGreen": ["plaster001", Color(0.12, 0.29, 0.22), 0.20, 0.0, 0.7, 0.06, SOFT, Color(0.40, 0.40, 0.32)],
	"TileBlue": ["plaster001", Color(0.09, 0.20, 0.38), 0.20, 0.0, 0.7, 0.06, SOFT, Color(0.42, 0.42, 0.38)],
	"Jade": ["marble016", Color(0.20, 0.42, 0.31), 0.22, 0.0, 0.8, 0.1, SOFT, Color(0.40, 0.58, 0.48)],
	"Ivory": ["plaster001", Color(0.70, 0.62, 0.47), 0.32, 0.0, 1.5, 0.12, SOFT, Color(0.50, 0.39, 0.24)],
	# Natura
	"LeafGreen": ["plaster001", Color(0.11, 0.21, 0.055), 0.55, 0.0, 2.0, 0.3, PLANT, Color(0.30, 0.37, 0.13)],
	"LeafOlive": ["plaster001", Color(0.25, 0.29, 0.17), 0.70, 0.0, 2.0, 0.3, PLANT, Color(0.42, 0.44, 0.30)],
	"LeafYoung": ["plaster001", Color(0.27, 0.36, 0.09), 0.55, 0.0, 2.0, 0.3, PLANT, Color(0.46, 0.50, 0.20)],
	"LeafRed": ["plaster001", Color(0.36, 0.10, 0.045), 0.65, 0.0, 2.0, 0.3, PLANT, Color(0.50, 0.26, 0.12)],
	"LeafDark": ["plaster001", Color(0.055, 0.105, 0.035), 0.70, 0.0, 2.0, 0.3, PLANT, Color(0.14, 0.19, 0.07)],
	"LeafSilver": ["plaster001", Color(0.40, 0.44, 0.34), 0.72, 0.0, 2.0, 0.3, PLANT, Color(0.52, 0.54, 0.42)],
	"Cactus": ["plaster007", Color(0.20, 0.31, 0.17), 0.72, 0.0, 2.0, 0.7, PLANT, Color(0.42, 0.42, 0.25)],
	"Straw": ["fabric030", Color(0.58, 0.45, 0.20), 0.95, 0.0, 3.0, 1.0, PLANT, Color(0.68, 0.56, 0.31)],
	"Moss": ["ground054", Color(0.14, 0.20, 0.06), 0.97, 0.0, 2.5, 1.3, PLANT, Color(0.27, 0.32, 0.13)],
	"BarkBrown": ["wood066", Color(0.20, 0.145, 0.10), 0.95, 0.0, 2.0, 1.6, WOOD, Color(0.30, 0.23, 0.16)],
	"Sand": ["ground080", Color(0.55, 0.45, 0.30), 0.96, 0.0, 1.0, 1.0, RAW, Color(0.62, 0.52, 0.37)],
	"FlowerRed": ["plaster001", Color(0.52, 0.05, 0.05), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.62, 0.20, 0.16)],
	"FlowerPink": ["plaster001", Color(0.66, 0.20, 0.36), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.72, 0.42, 0.50)],
	"FlowerBlush": ["plaster001", Color(0.72, 0.52, 0.54), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.72, 0.60, 0.58)],
	"FlowerYellow": ["plaster001", Color(0.72, 0.54, 0.07), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.74, 0.62, 0.26)],
	"FlowerWhite": ["plaster001", Color(0.74, 0.72, 0.65), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.68, 0.64, 0.50)],
	"FlowerPurple": ["plaster001", Color(0.29, 0.12, 0.42), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.45, 0.30, 0.54)],
	"FlowerMagenta": ["plaster001", Color(0.50, 0.05, 0.27), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.60, 0.24, 0.42)],
	"FlowerLilac": ["plaster001", Color(0.44, 0.38, 0.62), 0.60, 0.0, 3.0, 0.2, PLANT, Color(0.56, 0.50, 0.66)],
	"FruitOrange": ["plaster007", Color(0.68, 0.29, 0.045), 0.46, 0.0, 4.0, 0.7, PLANT, Color(0.60, 0.42, 0.18)],
	# Menjar, os, cera
	"Bread": ["plaster007", Color(0.52, 0.31, 0.13), 0.90, 0.0, 3.0, 0.9, SOFT, Color(0.64, 0.46, 0.25)],
	"Meat": ["leather027", Color(0.36, 0.10, 0.075), 0.48, 0.0, 3.0, 0.6, SOFT, Color(0.55, 0.33, 0.26)],
	"Fat": ["leather027", Color(0.68, 0.56, 0.41), 0.48, 0.0, 3.0, 0.4, SOFT, Color(0.60, 0.46, 0.30)],
	"Cheese": ["plaster007", Color(0.68, 0.49, 0.17), 0.60, 0.0, 3.0, 0.4, SOFT, Color(0.55, 0.36, 0.13)],
	"Bone": ["plaster007", Color(0.60, 0.52, 0.38), 0.76, 0.0, 2.5, 0.6, SOFT, Color(0.42, 0.33, 0.21)],
	"Wax": ["plaster001", Color(0.70, 0.62, 0.45), 0.44, 0.0, 2.0, 0.2, SOFT, Color(0.62, 0.51, 0.33)],
	"Ash": ["ground054", Color(0.27, 0.26, 0.25), 0.97, 0.0, 3.0, 1.0, RAW, Color(0.36, 0.35, 0.34)],
}
## Vidres i líquids: color i opacitat.
const GLASS := {
	"GlassBlue": Color(0.08, 0.20, 0.40, 0.62), "GlassRed": Color(0.42, 0.04, 0.03, 0.66),
	"GlassSmoke": Color(0.06, 0.055, 0.05, 0.70), "GlassPane": Color(0.52, 0.58, 0.56, 0.26),
	"GlassMilk": Color(0.74, 0.72, 0.65, 0.82), "Water": Color(0.14, 0.22, 0.20, 0.72),
	"Wine": Color(0.16, 0.01, 0.025, 0.86), "Formalin": Color(0.55, 0.52, 0.22, 0.50),
}
## Llums i neons: color i intensitat.
const GLOW := {
	"NeonRed": [Color(1.0, 0.14, 0.08), 2.8], "NeonPink": [Color(1.0, 0.25, 0.55), 2.6], "NeonBlue": [Color(0.20, 0.45, 1.0), 2.6],
	"NeonGreen": [Color(0.22, 1.0, 0.40), 2.4], "NeonYellow": [Color(1.0, 0.76, 0.20), 2.6], "NeonWhite": [Color(0.85, 0.92, 1.0), 2.2],
	"Flame": [Color(1.0, 0.48, 0.12), 3.0], "Ember": [Color(1.0, 0.22, 0.04), 1.8], "BulbWarm": [Color(1.0, 0.72, 0.38), 2.4],
	"ScreenBlue": [Color(0.30, 0.52, 0.80), 0.9], "ScreenGreen": [Color(0.25, 0.85, 0.42), 1.0], "Toxic": [Color(0.45, 1.0, 0.15), 1.2],
}
## Carrosseries: color i quant n'ha menjat l'òxid (`car_paint.gdshader`).
const CARS := {
	"CarWhite": [Color(0.66, 0.65, 0.60), 0.36], "CarCream": [Color(0.62, 0.54, 0.38), 0.38], "CarRed": [Color(0.42, 0.06, 0.05), 0.40],
	"CarOrange": [Color(0.58, 0.24, 0.06), 0.42], "CarYellow": [Color(0.62, 0.45, 0.08), 0.42], "CarSky": [Color(0.33, 0.47, 0.54), 0.40],
	"CarNavy": [Color(0.06, 0.10, 0.20), 0.40], "CarMint": [Color(0.42, 0.55, 0.44), 0.40], "CarOlive": [Color(0.19, 0.21, 0.12), 0.38],
	"CarBlack": [Color(0.030, 0.032, 0.036), 0.30], "CarGrey": [Color(0.32, 0.33, 0.33), 0.40], "CarBrown": [Color(0.24, 0.14, 0.08), 0.46],
	"CarBurnt": [Color(0.14, 0.10, 0.08), 0.92],
}
const CAR_PAINT_SHADER := "res://shaders/car_paint.gdshader"

static var _cache: Dictionary = {}


static func get_material(mat_name: String) -> Material:
	if not mat_name.begins_with(PREFIX):
		return RasoMaterialLibrary.get_material(mat_name)
	if _cache.has(mat_name):
		return _cache[mat_name]
	var made := _make(mat_name)
	if made != null:
		# La cara impresa va mil·límetres davant de la seva base: de lluny ha de guanyar sempre.
		if mat_name.begins_with(PREFIX + "Tex"):
			SurfaceLift.apply_over(made)
		else:
			SurfaceLift.apply_named(made, mat_name)
		_cache[mat_name] = made
	return made


static func _make(mat_name: String) -> Material:
	var key := mat_name.trim_prefix(PREFIX)
	if ROWS.has(key):
		return FurnitureMaterialLibrary._surface(mat_name, ROWS[key])
	if CARS.has(key):
		return _car(CARS[key], mat_name)
	if key.begins_with("Tex"):
		return _printed(key, mat_name)
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	if GLASS.has(key):
		mat.albedo_color = GLASS[key]
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.12
		mat.metallic_specular = 0.6
	elif GLOW.has(key):
		var color: Color = GLOW[key][0]
		mat.albedo_color = color * 0.25
		mat.roughness = 0.3
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = GLOW[key][1]
	else:
		push_warning("ReservaMaterialLibrary: material desconegut %s" % mat_name)
		return null
	return mat


static func _car(spec: Array, mat_name: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = mat_name
	mat.shader = load(CAR_PAINT_SHADER) as Shader
	mat.set_shader_parameter("rust_albedo", PbrShaderMaterial.load_tex("rust009", "color"))
	mat.set_shader_parameter("rust_normal", PbrShaderMaterial.load_tex("rust009", "normal"))
	mat.set_shader_parameter("paint_color", spec[0])
	mat.set_shader_parameter("rust_amount", spec[1])
	return mat


## Cares impreses amb UV pròpies: `MAT_RvTex_<fitxer>` (paper, xapa), `MAT_RvTexCloth_<fitxer>`
## (tela) i `MAT_RvTexGlow_<fitxer>` (rètol o pantalla amb llum).
static func _printed(key: String, mat_name: String) -> Material:
	var kind := key.get_slice("_", 0)
	var file := key.trim_prefix(kind + "_")
	var tex: Texture2D = null
	for ext in [".png", ".jpg"]:
		if ResourceLoader.exists(TEX_ROOT + file + ext):
			tex = load(TEX_ROOT + file + ext) as Texture2D
			break
	if tex == null:
		push_warning("ReservaMaterialLibrary: falta la textura %s" % file)
		return null
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	mat.albedo_texture = tex
	mat.roughness = 0.95 if kind == "TexCloth" else 0.7
	mat.normal_enabled = true
	mat.normal_scale = 0.4
	mat.normal_texture = PbrShaderMaterial.load_tex("fabric019" if kind == "TexCloth" else "plaster001", "normal")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if tex.has_alpha() else BaseMaterial3D.TRANSPARENCY_DISABLED
	if kind == "TexGlow":
		mat.emission_enabled = true
		mat.emission_texture = tex
		mat.emission_energy_multiplier = 1.4
	return mat
