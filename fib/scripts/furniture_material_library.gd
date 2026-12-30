class_name FurnitureMaterialLibrary
extends RefCounted
## Materials `MAT_Fn*` dels mobles de les cases i de l'equipament de l'hospital
## (`assets/models/furniture_source/`). Els serveix `HeroMaterialLibrary`.
##
## Cada fila és [textura, color, rugositat, metall, escala, relleu, extres].

const PREFIX := "MAT_Fn"
const RUST_EDGE := {"edge_color": Color(0.20, 0.11, 0.065), "edge_roughness": 0.8, "edge_strength": 0.55, "streak": 0.45,
	"streak_color": Color(0.16, 0.085, 0.045), "grime_color": Color(0.10, 0.07, 0.045), "grime_amount": 0.6}
const WOOD_EDGE := {"edge_strength": 0.45, "edge_roughness": 0.6, "streak": 0.0, "low_damp": 0.12, "grime_amount": 0.6}
const CLOTH := {"edge_strength": 0.18, "edge_roughness": 0.95, "streak": 0.0, "grime_amount": 0.45, "variation": 0.12}
const BARE := {"edge_strength": 0.35, "edge_metallic": 1.0, "edge_roughness": 0.3, "streak": 0.15, "rust": 0.12}

const ROWS := {
	"VelvetGreen": ["fabric030", Color(0.055, 0.165, 0.115), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.13, 0.27, 0.20)],
	"VelvetGold": ["fabric030", Color(0.47, 0.315, 0.115), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.60, 0.44, 0.21)],
	"VelvetRed": ["fabric030", Color(0.235, 0.040, 0.045), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.36, 0.10, 0.10)],
	"Burl": ["wood066", Color(0.40, 0.225, 0.105), 0.30, 0.0, 1.3, 0.2, {"edge_strength": 0.3, "edge_roughness": 0.4, "streak": 0.0, "grime_amount": 0.4, "variation": 0.25, "clearcoat": 0.4}, Color(0.52, 0.33, 0.17)],
	"Lacquer": ["plaster001", Color(0.022, 0.020, 0.020), 0.13, 0.0, 0.5, 0.04, {"edge_strength": 0.2, "streak": 0.0, "grime_amount": 0.3, "clearcoat": 0.5}, Color(0.12, 0.09, 0.06)],
	"MarbleBlack": ["marble016", Color(0.34, 0.325, 0.31), 0.24, 0.0, 0.55, 0.12, {"edge_strength": 0.25, "streak": 0.0, "grime_amount": 0.3, "clearcoat": 0.35}, Color(0.24, 0.22, 0.20)],
	"BronzeDark": ["metal009", Color(0.115, 0.085, 0.055), 0.42, 0.85, 0.9, 0.3, BARE, Color(0.42, 0.30, 0.16)],
	"Walnut": ["wood051", Color(0.27, 0.155, 0.09), 0.42, 0.0, 0.9, 0.35, WOOD_EDGE, Color(0.42, 0.27, 0.16)],
	"Oak": ["wood060", Color(0.44, 0.29, 0.165), 0.5, 0.0, 0.9, 0.4, WOOD_EDGE, Color(0.55, 0.40, 0.26)],
	"Teak": ["wood060", Color(0.345, 0.225, 0.125), 0.46, 0.0, 0.9, 0.35, WOOD_EDGE, Color(0.54, 0.35, 0.19)],
	"VinylRust": ["leather027", Color(0.27, 0.135, 0.07), 0.46, 0.0, 1.6, 0.4, CLOTH, Color(0.46, 0.25, 0.14)],
	"Spread": ["fabric019", Color(0.42, 0.23, 0.10), 0.95, 0.0, 1.6, 1.3, CLOTH, Color(0.52, 0.34, 0.2)],
	"Drape": ["fabric030", Color(0.44, 0.37, 0.23), 0.95, 0.0, 2.0, 0.8, CLOTH, Color(0.56, 0.44, 0.26)],
	"LeafDry": ["plaster001", Color(0.33, 0.215, 0.09), 0.8, 0.0, 2.0, 0.5, {"edge_strength": 0.4, "streak": 0.0}, Color(0.45, 0.33, 0.17)],
	"Bark": ["wood066", Color(0.27, 0.20, 0.13), 0.9, 0.0, 2.5, 1.2, WOOD_EDGE, Color(0.36, 0.28, 0.19)],
	"Lemon": ["plaster001", Color(0.66, 0.50, 0.07), 0.45, 0.0, 3.0, 0.7, {"edge_strength": 0.1, "streak": 0.0}, Color(0.6, 0.5, 0.2)],
	"Aubergine": ["plaster001", Color(0.060, 0.022, 0.050), 0.24, 0.0, 2.0, 0.2, {"edge_strength": 0.1, "streak": 0.0}, Color(0.12, 0.06, 0.1)],
	"Onion": ["plaster001", Color(0.44, 0.235, 0.09), 0.42, 0.0, 3.0, 0.5, {"edge_strength": 0.15, "streak": 0.0}, Color(0.5, 0.33, 0.17)],
	"Vise": ["plaster001", Color(0.10, 0.19, 0.20), 0.5, 0.0, 1.4, 0.5, RUST_EDGE, Color(0.24, 0.23, 0.21)],
	"OilCan": ["plaster001", Color(0.21, 0.24, 0.13), 0.5, 0.0, 1.2, 0.4, RUST_EDGE, Color(0.24, 0.20, 0.13)],
	"ShadeEnamel": ["plaster001", Color(0.13, 0.22, 0.17), 0.36, 0.0, 1.2, 0.3, RUST_EDGE, Color(0.24, 0.22, 0.18)],
	"Pine": ["wood066", Color(0.45, 0.335, 0.215), 0.68, 0.0, 0.7, 0.6, WOOD_EDGE, Color(0.60, 0.48, 0.33)],
	"Rush": ["fabric030", Color(0.56, 0.44, 0.25), 0.9, 0.0, 3.0, 0.7, CLOTH, Color(0.62, 0.50, 0.30)],
	"Formica": ["plaster001", Color(0.66, 0.60, 0.46), 0.34, 0.0, 0.5, 0.12, {"edge_strength": 0.4, "streak": 0.0}, Color(0.30, 0.20, 0.13)],
	"FormicaGreen": ["plaster001", Color(0.36, 0.43, 0.35), 0.42, 0.0, 0.5, 0.15, {"edge_strength": 0.5, "streak": 0.35, "grime_amount": 0.8}, Color(0.30, 0.35, 0.28)],
	"Velvet": ["fabric030", Color(0.29, 0.09, 0.075), 0.95, 0.0, 2.6, 0.5, CLOTH, Color(0.36, 0.15, 0.125)],
	"MustardPlastic": ["plaster001", Color(0.60, 0.40, 0.08), 0.4, 0.0, 1.0, 0.1, {"edge_strength": 0.2, "streak": 0.0}, Color(0.66, 0.5, 0.2)],
	"Ball": ["leather037", Color(0.40, 0.19, 0.085), 0.7, 0.0, 3.0, 0.6, CLOTH, Color(0.52, 0.30, 0.16)],
	"Zinc": ["metal009", Color(0.50, 0.52, 0.52), 0.5, 0.66, 1.0, 0.4, BARE, Color(0.62, 0.63, 0.63)],
	"Coir": ["fabric019", Color(0.34, 0.225, 0.125), 0.95, 0.0, 3.0, 1.2, CLOTH, Color(0.42, 0.30, 0.18)],
	"Cork": ["plaster007", Color(0.50, 0.33, 0.19), 0.95, 0.0, 2.0, 1.0, CLOTH, Color(0.58, 0.42, 0.27)],
	"Net": ["fabric019", Color(0.17, 0.25, 0.22), 0.95, 0.0, 1.6, 1.4, CLOTH, Color(0.3, 0.38, 0.34)],
	"Mustard": ["fabric030", Color(0.55, 0.37, 0.11), 0.95, 0.0, 2.6, 0.7, CLOTH, Color(0.62, 0.46, 0.2)],
	"Crochet": ["fabric019", Color(0.62, 0.55, 0.43), 0.95, 0.0, 3.2, 1.0, CLOTH, Color(0.68, 0.62, 0.5)],
	"Check": ["fabric030", Color(0.30, 0.38, 0.44), 0.95, 0.0, 3.0, 0.7, CLOTH, Color(0.42, 0.49, 0.54)],
	"Blanket": ["fabric019", Color(0.25, 0.33, 0.29), 0.95, 0.0, 2.4, 0.8, CLOTH, Color(0.34, 0.41, 0.36)],
	"BlanketWard": ["fabric019", Color(0.42, 0.56, 0.53), 0.95, 0.0, 2.4, 0.7, CLOTH, Color(0.5, 0.62, 0.58)],
	"Sheet": ["fabric030", Color(0.70, 0.66, 0.57), 0.92, 0.0, 3.0, 0.4, CLOTH, Color(0.74, 0.70, 0.62)],
	"Ticking": ["fabric030", Color(0.60, 0.55, 0.45), 0.92, 0.0, 2.6, 0.5, CLOTH, Color(0.62, 0.57, 0.47)],
	"Foam": ["concrete031", Color(0.62, 0.49, 0.25), 0.95, 0.0, 2.0, 1.0, CLOTH, Color(0.6, 0.5, 0.3)],
	"VinylGreen": ["leather037", Color(0.12, 0.27, 0.235), 0.42, 0.0, 2.2, 0.35, CLOTH, Color(0.30, 0.38, 0.34)],
	"VinylBlack": ["leather037", Color(0.045, 0.045, 0.045), 0.46, 0.0, 2.2, 0.4, CLOTH, Color(0.16, 0.15, 0.14)],
	"VinylTan": ["leather027", Color(0.36, 0.20, 0.105), 0.48, 0.0, 1.6, 0.4, CLOTH, Color(0.48, 0.32, 0.2)],
	"Enamel": ["plaster001", Color(0.70, 0.685, 0.62), 0.30, 0.0, 0.5, 0.12, RUST_EDGE],
	"EnamelGreen": ["plaster001", Color(0.33, 0.44, 0.37), 0.40, 0.0, 0.5, 0.15, RUST_EDGE],
	"EnamelGrey": ["plaster001", Color(0.36, 0.385, 0.38), 0.45, 0.0, 0.5, 0.15, RUST_EDGE],
	"EnamelBlue": ["plaster001", Color(0.125, 0.225, 0.29), 0.40, 0.0, 0.5, 0.15, RUST_EDGE],
	"ShellGreen": ["plaster001", Color(0.20, 0.33, 0.29), 0.45, 0.0, 1.0, 0.2, {"edge_strength": 0.25, "streak": 0.1, "grime_amount": 0.6}, Color(0.34, 0.45, 0.41)],
	"Folder": ["cardboard002", Color(0.56, 0.45, 0.27), 0.92, 0.0, 1.5, 0.2, {"edge_strength": 0.1, "streak": 0.0}, Color(0.5, 0.4, 0.26)],
	"Yellow": ["plaster001", Color(0.62, 0.48, 0.10), 0.45, 0.0, 0.5, 0.15, RUST_EDGE],
	"Red": ["plaster001", Color(0.36, 0.06, 0.045), 0.44, 0.0, 0.5, 0.15, RUST_EDGE],
	"Black": ["plaster001", Color(0.045, 0.047, 0.05), 0.42, 0.0, 0.8, 0.25, RUST_EDGE],
	"MachineGreen": ["plaster001", Color(0.20, 0.335, 0.27), 0.42, 0.0, 0.5, 0.2, RUST_EDGE],
	"Brick": ["bricks023", Color(0.60, 0.40, 0.30), 0.92, 0.0, 0.62, 1.3, {"edge_strength": 0.2, "streak": 0.15, "grime_amount": 0.75, "grime_color": Color(0.05, 0.04, 0.035)}, Color(0.55, 0.38, 0.28)],
	"SootSteel": ["metal053c", Color(0.15, 0.14, 0.13), 0.74, 0.5, 0.8, 0.8, {"edge_strength": 0.4, "edge_roughness": 0.7, "streak": 0.3, "grime_amount": 0.7}, Color(0.25, 0.15, 0.10)],
	"Coal": ["ground054", Color(0.030, 0.028, 0.027), 0.8, 0.0, 3.0, 1.2, {"edge_strength": 0.2, "streak": 0.0}, Color(0.09, 0.085, 0.08)],
	"Anvil": ["metal053c", Color(0.20, 0.195, 0.19), 0.42, 0.85, 1.4, 0.6, BARE, Color(0.55, 0.54, 0.52)],
	"Salt": ["plaster007", Color(0.72, 0.69, 0.62), 0.9, 0.0, 3.0, 1.0, {"edge_strength": 0.2, "streak": 0.0}, Color(0.78, 0.76, 0.70)],
	"FishDry": ["leather027", Color(0.50, 0.40, 0.25), 0.62, 0.0, 3.0, 0.9, CLOTH, Color(0.62, 0.53, 0.38)],
	"Rust": ["rust009", Color(0.44, 0.25, 0.15), 0.86, 0.25, 0.9, 0.9, {"edge_strength": 0.3, "streak": 0.25, "grime_amount": 0.6}, Color(0.30, 0.20, 0.14)],
	"Iron": ["metal053c", Color(0.16, 0.15, 0.14), 0.62, 0.8, 1.2, 0.7, BARE, Color(0.36, 0.34, 0.32)],
	"Chrome": ["metal046a", Color(0.60, 0.61, 0.60), 0.24, 0.9, 1.0, 0.12, BARE, Color(0.82, 0.83, 0.82)],
	"Steel": ["metal009", Color(0.60, 0.615, 0.61), 0.38, 0.78, 1.0, 0.3, BARE, Color(0.74, 0.75, 0.75)],
	"Brass": ["brass048a", Color(0.62, 0.44, 0.19), 0.34, 1.0, 1.0, 0.4, BARE, Color(0.86, 0.68, 0.36)],
	"Copper": ["brass048a", Color(0.55, 0.28, 0.16), 0.36, 1.0, 1.0, 0.4, BARE, Color(0.8, 0.5, 0.33)],
	"Rubber": ["rubber004", Color(0.05, 0.05, 0.05), 0.85, 0.0, 2.0, 0.5, {"edge_strength": 0.1, "streak": 0.0}, Color(0.12, 0.12, 0.12)],
	"Bakelite": ["plaster001", Color(0.05, 0.032, 0.024), 0.28, 0.0, 1.0, 0.1, {"edge_strength": 0.2, "streak": 0.0}, Color(0.14, 0.09, 0.07)],
	"Plastic": ["plaster001", Color(0.52, 0.49, 0.41), 0.48, 0.0, 1.0, 0.15, {"edge_strength": 0.2, "streak": 0.1}, Color(0.60, 0.57, 0.5)],
	"Leather": ["leather037", Color(0.215, 0.085, 0.048), 0.40, 0.0, 1.6, 0.45, CLOTH, Color(0.40, 0.21, 0.12)],
	"LeatherGreen": ["leather037", Color(0.115, 0.165, 0.06), 0.48, 0.0, 1.6, 0.35, CLOTH, Color(0.24, 0.29, 0.19)],
	"FeltGreen": ["fabric019", Color(0.09, 0.20, 0.13), 0.97, 0.0, 3.0, 0.5, CLOTH, Color(0.2, 0.3, 0.2)],
	"FeltRed": ["fabric019", Color(0.30, 0.06, 0.05), 0.97, 0.0, 3.0, 0.5, CLOTH, Color(0.4, 0.18, 0.14)],
	"PaintRed": ["plaster001", Color(0.42, 0.055, 0.04), 0.42, 0.0, 0.5, 0.15, RUST_EDGE],
	"SafeGreen": ["plaster001", Color(0.12, 0.165, 0.14), 0.46, 0.0, 0.5, 0.2, RUST_EDGE],
	"Grey": ["plaster001", Color(0.30, 0.31, 0.30), 0.55, 0.0, 0.5, 0.15, RUST_EDGE],
	"PaperOld": ["plaster001", Color(0.58, 0.48, 0.32), 0.95, 0.0, 1.0, 0.2, {"edge_strength": 0.1, "streak": 0.0}, Color(0.42, 0.33, 0.2)],
	"Terrazzo": ["terrazzo005", Color(0.62, 0.59, 0.53), 0.42, 0.0, 1.2, 0.15, {"edge_strength": 0.25, "streak": 0.1}, Color(0.55, 0.51, 0.44)],
	"Porcelain": ["plaster001", Color(0.74, 0.72, 0.66), 0.16, 0.0, 0.6, 0.05, {"edge_strength": 0.12, "streak": 0.2}, Color(0.5, 0.45, 0.38)],
	"Glaze": ["plaster001", Color(0.13, 0.30, 0.31), 0.18, 0.0, 0.8, 0.1, {"edge_strength": 0.3, "streak": 0.0}, Color(0.42, 0.30, 0.2)],
	"Terracotta": ["plaster007", Color(0.47, 0.235, 0.14), 0.88, 0.0, 1.0, 0.5, {"edge_strength": 0.3, "streak": 0.2}, Color(0.6, 0.38, 0.27)],
	"Marble": ["marble012", Color(0.62, 0.59, 0.53), 0.30, 0.0, 0.5, 0.2, {"edge_strength": 0.3, "streak": 0.0}, Color(0.55, 0.51, 0.44)],
	"Soil": ["ground054", Color(0.16, 0.11, 0.07), 0.95, 0.0, 1.5, 1.0, {"edge_strength": 0.0, "streak": 0.0}, Color(0.2, 0.14, 0.1)],
	"Leaf": ["plaster001", Color(0.13, 0.23, 0.07), 0.5, 0.0, 2.0, 0.3, {"edge_strength": 0.5, "streak": 0.0}, Color(0.42, 0.42, 0.16)],
	"Card": ["cardboard002", Color(0.46, 0.33, 0.21), 0.92, 0.0, 1.2, 0.5, {"edge_strength": 0.3, "streak": 0.0, "low_damp": 0.2}, Color(0.56, 0.43, 0.3)],
	"Tape": ["plaster001", Color(0.46, 0.34, 0.19), 0.35, 0.0, 1.0, 0.1, {"edge_strength": 0.0, "streak": 0.0}, Color(0.5, 0.4, 0.25)],
	"Paper": ["plaster001", Color(0.68, 0.63, 0.51), 0.95, 0.0, 1.0, 0.15, {"edge_strength": 0.1, "streak": 0.0}, Color(0.5, 0.43, 0.32)],
	"Ink": ["plaster001", Color(0.07, 0.07, 0.075), 0.9, 0.0, 1.0, 0.1, {"edge_strength": 0.0, "streak": 0.0}, Color(0.1, 0.1, 0.1)],
	"Stain": ["plaster001", Color(0.16, 0.10, 0.06), 0.6, 0.0, 1.0, 0.1, {"edge_strength": 0.0, "streak": 0.0}, Color(0.16, 0.10, 0.06)],
	"BookRed": ["fabric030", Color(0.30, 0.065, 0.05), 0.8, 0.0, 4.0, 0.3, CLOTH, Color(0.45, 0.24, 0.18)],
	"BookGreen": ["fabric030", Color(0.09, 0.17, 0.11), 0.8, 0.0, 4.0, 0.3, CLOTH, Color(0.28, 0.33, 0.24)],
	"BookBlue": ["fabric030", Color(0.09, 0.13, 0.21), 0.8, 0.0, 4.0, 0.3, CLOTH, Color(0.28, 0.32, 0.38)],
	"BookTan": ["leather027", Color(0.34, 0.215, 0.12), 0.7, 0.0, 3.0, 0.3, CLOTH, Color(0.5, 0.37, 0.25)],
	"BookCream": ["fabric030", Color(0.56, 0.50, 0.38), 0.85, 0.0, 4.0, 0.3, CLOTH, Color(0.45, 0.38, 0.28)],
	"Gilt": ["brass048a", Color(0.66, 0.46, 0.19), 0.42, 0.82, 1.4, 0.6, {"edge_strength": 0.55, "edge_metallic": 0.0, "edge_roughness": 0.7, "streak": 0.0, "grime_color": Color(0.10, 0.055, 0.03), "grime_amount": 0.75}, Color(0.30, 0.12, 0.07)],
	"Limestone": ["concrete034", Color(0.62, 0.54, 0.41), 0.82, 0.0, 0.8, 0.8, {"edge_strength": 0.35, "edge_roughness": 0.8, "streak": 0.12, "grime_amount": 0.6}, Color(0.74, 0.67, 0.54)],
	"Linen": ["fabric030", Color(0.72, 0.68, 0.59), 0.95, 0.0, 3.4, 0.5, CLOTH, Color(0.76, 0.72, 0.64)],
	"Gesso": ["plaster001", Color(0.70, 0.64, 0.53), 0.55, 0.0, 1.6, 0.35, {"edge_strength": 0.45, "streak": 0.05, "grime_amount": 0.7}, Color(0.46, 0.33, 0.20)],
	"Polychrome": ["plaster001", Color(0.62, 0.42, 0.29), 0.42, 0.0, 2.2, 0.25, {"edge_strength": 0.25, "streak": 0.05, "grime_amount": 0.75, "grime_color": Color(0.12, 0.05, 0.03)}, Color(0.44, 0.27, 0.17)],
	"HairCarved": ["wood051", Color(0.12, 0.062, 0.034), 0.68, 0.0, 3.0, 0.8, {"edge_strength": 0.3, "streak": 0.0}, Color(0.26, 0.16, 0.10)],
	"RobeBlue": ["plaster001", Color(0.09, 0.17, 0.36), 0.48, 0.0, 1.6, 0.35, {"edge_strength": 0.5, "streak": 0.05, "grime_amount": 0.6}, Color(0.56, 0.42, 0.22)],
	"RobeRose": ["plaster001", Color(0.60, 0.40, 0.35), 0.52, 0.0, 1.6, 0.35, {"edge_strength": 0.4, "streak": 0.05, "grime_amount": 0.6}, Color(0.66, 0.56, 0.42)],
	"RobeRed": ["plaster001", Color(0.42, 0.07, 0.05), 0.48, 0.0, 1.6, 0.35, {"edge_strength": 0.5, "streak": 0.05, "grime_amount": 0.6}, Color(0.56, 0.40, 0.20)],
	"PlasterCast": ["plaster001", Color(0.66, 0.59, 0.47), 0.7, 0.0, 1.6, 0.4, {"edge_strength": 0.35, "streak": 0.05, "grime_amount": 0.8}, Color(0.76, 0.70, 0.58)],
	"RetableRed": ["plaster001", Color(0.27, 0.055, 0.04), 0.6, 0.0, 0.8, 0.4, {"edge_strength": 0.2, "streak": 0.1, "grime_amount": 0.6}, Color(0.4, 0.2, 0.12)],
	"RetableBlue": ["plaster001", Color(0.07, 0.13, 0.23), 0.6, 0.0, 0.8, 0.4, {"edge_strength": 0.2, "streak": 0.1, "grime_amount": 0.6}, Color(0.3, 0.3, 0.28)],
	"Meat": ["plaster001", Color(0.30, 0.055, 0.045), 0.34, 0.0, 3.0, 0.7, {"edge_strength": 0.1, "streak": 0.0}, Color(0.40, 0.16, 0.12)],
	"Cheese": ["plaster001", Color(0.70, 0.52, 0.22), 0.55, 0.0, 3.0, 0.35, {"edge_strength": 0.15, "streak": 0.0}, Color(0.74, 0.60, 0.34)],
	"Rind": ["plaster001", Color(0.40, 0.25, 0.10), 0.72, 0.0, 3.0, 0.9, {"edge_strength": 0.25, "streak": 0.0}, Color(0.52, 0.38, 0.2)],
	"Cabbage": ["plaster001", Color(0.30, 0.42, 0.17), 0.52, 0.0, 3.0, 0.5, {"edge_strength": 0.35, "streak": 0.0}, Color(0.52, 0.60, 0.36)],
	"Choc": ["plaster001", Color(0.105, 0.048, 0.026), 0.36, 0.0, 3.0, 0.25, {"edge_strength": 0.25, "streak": 0.0}, Color(0.20, 0.11, 0.07)],
	"Carrot": ["plaster001", Color(0.62, 0.23, 0.05), 0.55, 0.0, 4.0, 0.7, {"edge_strength": 0.1, "streak": 0.0}, Color(0.60, 0.34, 0.14)],
	"Tomato": ["plaster001", Color(0.50, 0.065, 0.035), 0.24, 0.0, 2.0, 0.1, {"edge_strength": 0.05, "streak": 0.0}, Color(0.5, 0.2, 0.1)],
	"Egg": ["plaster001", Color(0.63, 0.43, 0.29), 0.60, 0.0, 4.0, 0.2, {"edge_strength": 0.05, "streak": 0.0}, Color(0.66, 0.5, 0.38)],
	"Spirit": ["plaster001", Color(0.40, 0.16, 0.035), 0.10, 0.0, 1.0, 0.0, {"edge_strength": 0.0, "streak": 0.0, "grime_amount": 0.0}, Color(0.4, 0.16, 0.035)],
	"Coin": ["brass048a", Color(0.68, 0.51, 0.22), 0.38, 0.55, 6.0, 0.3, {"edge_strength": 0.3, "streak": 0.0, "grime_amount": 0.25}, Color(0.86, 0.68, 0.36)],
	"Shadow": ["plaster001", Color(0.02, 0.018, 0.015), 0.95, 0.0, 1.0, 0.1, {"edge_strength": 0.0, "streak": 0.0}, Color(0.02, 0.02, 0.02)],
}
## Color lineal mitjà de les teles, cuirs i cartró: sense dividir-hi, el vellut
## vermell sortiria marró fosc. Així el color de la taula és el que es veu.
const MEAN := {
	"fabric019": Vector3(0.88, 0.88, 0.88), "fabric030": Vector3(0.106, 0.105, 0.106), "leather027": Vector3(0.0052, 0.0052, 0.0052),
	"leather037": Vector3(0.127, 0.040, 0.022), "cardboard002": Vector3(0.497, 0.280, 0.074), "plaster001": Vector3(0.683, 0.656, 0.630),
	"plaster007": Vector3(0.523, 0.520, 0.475), "rubber004": Vector3(0.0235, 0.0253, 0.0319), "marble012": Vector3(0.421, 0.425, 0.471),
	"ground054": Vector3(0.332, 0.260, 0.157), "concrete031": Vector3(0.129, 0.121, 0.109),
}
## Vidres: color i opacitat.
const GLASS := {
	"GlassClear": Color(0.70, 0.76, 0.74, 0.22), "GlassGreen": Color(0.10, 0.20, 0.09, 0.72),
	"GlassAmber": Color(0.32, 0.15, 0.04, 0.72), "GlassDirty": Color(0.42, 0.44, 0.38, 0.42),
	"GlassWater": Color(0.38, 0.55, 0.60, 0.45), "GlassSpirit": Color(0.40, 0.19, 0.035, 0.82), "GlassWine": Color(0.52, 0.51, 0.27, 0.50),
	"Fluid": Color(0.62, 0.60, 0.42, 0.55),
}
## Teles i catifa pintades amb UV pròpies (`paint_textures.py`).
const PAINTED_ROOT := "res://assets/materials/furniture/"
const PAINTED := {"PaintingA": "painting_a", "PaintingB": "painting_b", "PaintingC": "painting_c", "Rug": "rug",
	"MapPlan": "map_plan", "RugHall": "rug_hall", "RugDeco": "rug_deco", "PortraitA": "portrait_a", "PortraitB": "portrait_b", "Prints": "item_prints"}
## Làmines mates (paper i teixit): sense vernís ni pinzellada.
const PAINTED_MATTE := ["Rug", "RugHall", "RugDeco", "MapPlan", "Prints"]
## Llums petites: color i intensitat.
const GLOW := {
	"Trace": [Color(0.35, 1.0, 0.55), 1.6], "PilotRed": [Color(1.0, 0.16, 0.08), 1.6], "PilotAmber": [Color(1.0, 0.55, 0.12), 1.4],
	"Bulb": [Color(1.0, 0.76, 0.42), 2.2],
}

## Vidres de llum encesos: color, claror i intensitat.
const GLASS_LAMPS := {
	"Alabaster": [Color(0.86, 0.74, 0.54), Color(1.0, 0.72, 0.40), 1.35],
	"Globe": [Color(0.82, 0.77, 0.66), Color(1.0, 0.80, 0.54), 1.15],
	"GlassShade": [Color(0.03, 0.17, 0.08), Color(0.10, 0.42, 0.16), 0.55],
	"Bulb": [Color(0.9, 0.85, 0.7), Color(1.0, 0.78, 0.48), 3.0],
}


static func has_material(mat_name: String) -> bool:
	return mat_name.begins_with(PREFIX)


static func make(mat_name: String) -> Material:
	var key := mat_name.trim_prefix(PREFIX)
	if ROWS.has(key):
		return _surface(mat_name, ROWS[key])
	var mat := StandardMaterial3D.new()
	mat.resource_name = mat_name
	if GLASS.has(key):
		mat.albedo_color = GLASS[key]
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.35 if key == "GlassDirty" else 0.08
		mat.metallic_specular = 0.6
	elif GLOW.has(key):
		mat.albedo_color = Color(0.03, 0.03, 0.03)
		mat.emission_enabled = true
		mat.emission = GLOW[key][0]
		mat.emission_energy_multiplier = GLOW[key][1]
	elif key == "Screen":
		mat.albedo_color = Color(0.016, 0.024, 0.021)
		mat.roughness = 0.14
		mat.metallic_specular = 0.6
	elif PAINTED.has(key):
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		var base: String = PAINTED_ROOT + PAINTED[key]
		mat.albedo_texture = load(base + "_color.jpg")
		mat.roughness = 0.95 if key in PAINTED_MATTE else 0.42
		mat.normal_enabled = true
		mat.normal_scale = 0.12 if key == "Prints" else 0.5
		mat.normal_texture = PbrShaderMaterial.load_tex("fabric019", "normal") if key in PAINTED_MATTE else load(base + "_normal.jpg")
	elif key == "Mirror":
		mat.albedo_color = Color(0.66, 0.68, 0.66)
		mat.metallic = 0.6
		mat.roughness = 0.10
		mat.normal_enabled = true
		mat.normal_scale = 0.06
		mat.normal_texture = PbrShaderMaterial.load_tex("metal009", "normal")
	elif key == "LampShade":
		mat.albedo_color = Color(0.72, 0.62, 0.44)
		mat.albedo_texture = PbrShaderMaterial.load_tex("fabric030", "color")
		mat.roughness = 0.95
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.62, 0.30)
		mat.emission_energy_multiplier = 0.42
	elif GLASS_LAMPS.has(key):
		mat.albedo_color = GLASS_LAMPS[key][0]
		mat.roughness = 0.22
		mat.emission_enabled = true
		mat.emission = GLASS_LAMPS[key][1]
		mat.emission_energy_multiplier = GLASS_LAMPS[key][2]
	else:
		push_warning("FurnitureMaterialLibrary: material desconegut %s" % mat_name)
		return null
	return mat


static func _surface(mat_name: String, row: Array) -> Material:
	var def := {"folder": row[0], "tint": row[1], "roughness": row[2], "metallic": row[3], "uv_scale": row[4],
		"normal": row[5], "variation": 0.12, "rough_tex_mix": 0.6, "low_damp": 0.15, "detail": 0.12, "detail_normal": 0.15, "macro": 0.10}
	if MEAN.has(row[0]):
		var c := (row[1] as Color).srgb_to_linear()
		var mean: Vector3 = MEAN[row[0]]
		def["tint"] = Color(c.r / mean.x, c.g / mean.y, c.b / mean.z).linear_to_srgb()
	def.merge(row[6], true)
	if row.size() > 7:
		def["edge_color"] = row[7]
	return PbrShaderMaterial.make(mat_name, def)
