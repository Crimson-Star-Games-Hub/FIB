class_name CityMaterialLibrary
extends RefCounted
## Materials `MAT_Kc*` del Kit Ciudad (`assets/models/ciudad_kit/`). Tot el que no
## és d'aquí es demana a `RasoMaterialLibrary`, que ja resol la resta de kits. Les files
## dels kits de ciutats i de faccions són a `CityStyleMaterials`.
##
## `MAT_KcWall`, `MAT_KcJoinery`, `MAT_KcPaint` i `MAT_KcCloth` són noms genèrics:
## `CityKit.paint()` els canvia pel color de cada edifici.

const PREFIX := "MAT_Kc"
const ALIASES := {
	"MAT_KcWall": "MAT_KcStuccoOchre", "MAT_KcJoinery": "MAT_JoineryGreen",
	"MAT_KcPaint": "MAT_KcMetalGreen", "MAT_KcCloth": "MAT_KcTarpBlue",
}

## Arrebossat que salta i deixa veure el totxo: [color, part que cobreix].
const STUCCO := {
	"StuccoOchre": [Color(0.66, 0.54, 0.39), 0.80],
	"StuccoCream": [Color(0.78, 0.71, 0.57), 0.82],
	"StuccoRose": [Color(0.64, 0.47, 0.40), 0.78],
	"StuccoRed": [Color(0.50, 0.24, 0.18), 0.80],
	"StuccoBlue": [Color(0.45, 0.51, 0.54), 0.78],
	"StuccoGreen": [Color(0.48, 0.52, 0.43), 0.80],
	"StuccoGrey": [Color(0.55, 0.54, 0.50), 0.84],
	"Whitewash": [Color(0.86, 0.84, 0.77), 0.90],
	# Hospital de Terrassa: salmó menjat pel sol, amb la pintura que cau a clapes
	"HutRender": [Color(0.61, 0.43, 0.345), 0.70],
}
## Planxa pintada amb rovell a sota: color de la pintura.
const PAINTED := {
	"MetalGreen": Color(0.20, 0.31, 0.24), "MetalBlue": Color(0.20, 0.31, 0.42),
	"MetalRed": Color(0.46, 0.15, 0.11), "MetalOchre": Color(0.62, 0.43, 0.15),
	"MetalCream": Color(0.72, 0.68, 0.56), "MetalGrey": Color(0.40, 0.42, 0.41),
	"MetalBlack": Color(0.09, 0.09, 0.09), "MetalYellow": Color(0.72, 0.53, 0.10),
	"SignBlue": Color(0.10, 0.22, 0.44), "SignGreen": Color(0.10, 0.30, 0.19),
	"SignWhite": Color(0.80, 0.78, 0.70), "SignRed": Color(0.52, 0.07, 0.05),
}
## Tela i lona: color.
const CLOTH := {
	"TarpBlue": Color(0.16, 0.22, 0.30), "TarpGreen": Color(0.21, 0.25, 0.17),
	"TarpOrange": Color(0.50, 0.27, 0.14), "TarpGrey": Color(0.42, 0.40, 0.36),
	"Sandbag": Color(0.62, 0.52, 0.36), "ClothRed": Color(0.37, 0.12, 0.10),
	"ClothWhite": Color(0.74, 0.70, 0.61),
}
## Pedra, formigó, terra i fusta: [textura, color, rugositat, escala, relleu].
const SOLID := {
	"Limestone": ["concrete034", Color(0.68, 0.585, 0.44), 0.88, 0.55, 1.1],
	"LimestoneDark": ["concrete034", Color(0.46, 0.39, 0.29), 0.90, 0.55, 1.2],
	"Rubblework": ["plaster003", Color(0.58, 0.49, 0.37), 0.94, 0.40, 1.6],
	"Adobe": ["plaster003", Color(0.50, 0.35, 0.22), 0.95, 0.45, 1.4],
	"ConcreteCold": ["concrete042a", Color(0.47, 0.48, 0.47), 0.88, 0.40, 1.1],
	"ConcretePale": ["concrete042a", Color(0.64, 0.62, 0.57), 0.88, 0.40, 1.0],
	"ConcreteStained": ["concrete036", Color(0.33, 0.33, 0.31), 0.90, 0.45, 1.2],
	"BrickIndustrial": ["bricks023", Color(0.74, 0.44, 0.34), 0.92, 0.62, 1.0],
	"BrickSooty": ["bricks023", Color(0.36, 0.25, 0.21), 0.94, 0.62, 1.1],
	"TileBlue": ["tiles043", Color(0.18, 0.32, 0.48), 0.40, 1.0, 0.6],
	"TileCream": ["tiles043", Color(0.72, 0.67, 0.54), 0.42, 1.0, 0.6],
	"TileGreen": ["tiles043", Color(0.18, 0.38, 0.30), 0.40, 1.0, 0.6],
	"Asphalt": ["asphalt026c", Color(0.24, 0.235, 0.225), 0.94, 0.45, 1.2],
	"Ballast": ["gravel043", Color(0.38, 0.35, 0.31), 0.96, 0.65, 1.6],
	"Earth": ["ground054", Color(0.46, 0.36, 0.25), 0.96, 0.40, 1.3],
	"Sleeper": ["wood066", Color(0.17, 0.13, 0.10), 0.93, 1.1, 1.4],
	"Planks": ["wood060", Color(0.42, 0.33, 0.23), 0.90, 0.9, 1.2],
	"PlanksGrey": ["wood060", Color(0.40, 0.37, 0.32), 0.93, 0.9, 1.3],
	"Cactus": ["plaster001", Color(0.24, 0.32, 0.17), 0.72, 1.6, 0.9],
	"Meat": ["plaster001", Color(0.42, 0.13, 0.10), 0.55, 2.4, 0.6], "Fish": ["plaster001", Color(0.46, 0.50, 0.52), 0.42, 3.0, 0.4],
	"DryLeaf": ["plaster001", Color(0.40, 0.32, 0.19), 0.94, 1.6, 0.5],
	"Leaf": ["plaster001", Color(0.15, 0.21, 0.09), 0.86, 1.6, 0.5],
	"StoneCourse": ["bricks023", Color(0.65, 0.575, 0.465), 0.94, 0.26, 1.5],
	"Thatch": ["wood066", Color(0.47, 0.365, 0.265), 0.96, 2.2, 1.6],
	"LeafLight": ["plaster001", Color(0.27, 0.33, 0.15), 0.80, 2.0, 0.4],
	"Agave": ["plaster001", Color(0.33, 0.40, 0.34), 0.74, 1.2, 0.4],
	"PlasticSheet": ["plaster001", Color(0.62, 0.62, 0.55), 0.45, 0.6, 0.5],
	"SailCloth": ["plaster001", Color(0.56, 0.51, 0.42), 0.95, 1.2, 0.6],
	"Slate": ["plaster003", Color(0.19, 0.20, 0.21), 0.82, 0.8, 1.2],
}
## Metall nu: [textura, color, rugositat, metall, escala].
const METAL := {
	"RailSteel": ["metal009", Color(0.46, 0.43, 0.40), 0.42, 0.9, 1.0],
	"CorrugatedRust": ["rust009", Color(0.40, 0.24, 0.16), 0.86, 0.2, 0.7],
	"CorrugatedZinc": ["metal046a", Color(0.46, 0.46, 0.44), 0.62, 0.5, 0.9],
	"CastIron": ["rust009", Color(0.13, 0.115, 0.105), 0.72, 0.5, 1.1],
}
## Llums: [color, emissió].
const GLOW := {
	"LampSodium": [Color(1.0, 0.55, 0.20), 2.2], "SignalRed": [Color(1.0, 0.10, 0.06), 2.4],
	"SignalGreen": [Color(0.20, 0.95, 0.45), 1.8], "LampCold": [Color(0.80, 0.90, 1.0), 1.8],
}

## Quant acusa l'abandonament cada família (la resta, 1): qui hi viu en té cura.
const DECAY_SHARE := {
	"Cde": 0.45, "Tec": 0.2, "Sco": 0.6, "Leaf": 0.0, "DryLeaf": 0.0, "Agave": 0.0, "Cactus": 0.0, "Meat": 0.0,
	"Fish": 0.0, "Ballast": 0.5, "Earth": 0.3, "ArenaSand": 0.3, "HordeAsh": 0.6, "CraterGlass": 0.25,
	"Algae": 0.0, "Seaweed": 0.0, "Mussels": 0.0, "Wax": 0.0, "Horn": 0.4, "Cloth": 0.6, "Capote": 0.6,
}

static var _cache: Dictionary = {}
## Variants per abandonament: "nom|decay|molsa|cota". Cap ciutat no toca el material d'una altra.
static var _decayed: Dictionary = {}
## Taques, esquerdes i regalims; la pinta `ciutats_source/paint_desgast.py`.
const DECAY_MASK := preload("res://assets/materials/desgast/desgast_mask.png")
## Abandonament dels materials que es demanen ara. El posa i el treu `CiutatDesgast`
## mentre es munta una ciutat; fora d'això sempre és 0.
static var decay := 0.0
static var decay_moss := 0.5
static var decay_ground := 0.0


static func has_material(mat_name: String) -> bool:
	var key := mat_name.trim_prefix(PREFIX)
	return ALIASES.has(mat_name) or STUCCO.has(key) or PAINTED.has(key) or CLOTH.has(key) \
		or SOLID.has(key) or METAL.has(key) or GLOW.has(key) or CityStyleMaterials.has_key(key)


static func get_material(mat_name: String) -> Material:
	var clean := _clean(mat_name)
	if decay <= 0.0 or not clean is ShaderMaterial or not String((clean as ShaderMaterial).shader.resource_path).contains("hero_pbr"):
		return clean
	var share := 1.0
	for start: String in DECAY_SHARE:
		if mat_name.trim_prefix(PREFIX).begins_with(start):
			share = DECAY_SHARE[start]
	if share <= 0.0:
		return clean
	var key := "%s|%.2f|%.2f|%.2f" % [mat_name, decay, decay_moss, decay_ground]
	if not _decayed.has(key):
		_decayed[key] = PbrShaderMaterial.variant(clean, {"decay": decay * share, "decay_moss": decay_moss, "decay_ground": decay_ground, "decay_mask": DECAY_MASK,
			"decay_under": _under(mat_name.trim_prefix(PREFIX))})
	return _decayed[key]


## Què queda a la vista quan salta la capa de fora: rovell a la planxa, morter a l'arrebossat i la ceràmica.
static func _under(key: String) -> Color:
	key = String(ALIASES.get(PREFIX + key, key)).trim_prefix(PREFIX)
	if PAINTED.has(key) or METAL.has(key) or CityStyleMaterials.ENAMEL.has(key) or CityStyleMaterials.METAL.has(key):
		return Color(0.33, 0.20, 0.13)
	if STUCCO.has(key) or CityStyleMaterials.PATTERN.has(key) or key.begins_with("Tile") or key.begins_with("Plaster"):
		return Color(0.50, 0.46, 0.41)
	return Color(0, 0, 0, 0)


static func _clean(mat_name: String) -> Material:
	mat_name = String(ALIASES.get(mat_name, mat_name))
	if not mat_name.begins_with(PREFIX):
		return RasoMaterialLibrary.get_material(mat_name)
	if _cache.has(mat_name):
		return _cache[mat_name]
	var key := mat_name.trim_prefix(PREFIX)
	var made: Material
	if GLOW.has(key) or CityStyleMaterials.GLOW.has(key):
		made = _glow(mat_name, GLOW.get(key, CityStyleMaterials.GLOW.get(key)))
	elif CityStyleMaterials.GLASS.has(key):
		made = CityStyleMaterials.glass(mat_name, key)
	elif CityStyleMaterials.SIGN.has(key):
		made = CityStyleMaterials.sign_face(mat_name, key)
	elif CityStyleMaterials.PAINTED_CLOTH.has(key):
		made = CityStyleMaterials.painted_cloth(mat_name, key)
	else:
		made = PbrShaderMaterial.make(mat_name, _def(key))
	if made == null:
		push_warning("CityMaterialLibrary: material desconegut %s" % mat_name)
		return null
	SurfaceLift.apply_named(made, mat_name)
	_cache[mat_name] = made
	return made


static func _def(key: String) -> Dictionary:
	if STUCCO.has(key):
		var row: Array = STUCCO[key]
		return {"layer": "plaster001", "streak_noise": true, "layer_amount": row[1], "layer_tint": row[0], "layer_scale": 0.4,
			"folder": "bricks023", "tint": Color(0.60, 0.40, 0.31), "roughness": 0.92, "uv_scale": 0.70, "normal": 1.2,
			"edge_color": (row[0] as Color).lightened(0.1), "edge_roughness": 0.9, "grime_color": Color(0.10, 0.08, 0.055),
			"grime_amount": 0.7, "variation": 0.2}
	if PAINTED.has(key):
		return {"layer": "metal053c", "streak_noise": true, "layer_amount": 0.84, "layer_tint": PAINTED[key], "layer_scale": 0.33,
			"edge_strength": 0.3, "folder": "rust009", "tint": Color(0.36, 0.28, 0.24), "roughness": 0.74, "metallic": 0.1,
			"uv_scale": 0.55, "normal": 0.6, "edge_color": Color(0.36, 0.22, 0.14), "edge_roughness": 0.85, "edge_metallic": 0.2,
			"grime_color": Color(0.08, 0.055, 0.035), "grime_amount": 0.7, "variation": 0.24}
	if CLOTH.has(key) or CityStyleMaterials.CLOTH.has(key):
		var cloth: Color = CLOTH.get(key, CityStyleMaterials.CLOTH.get(key))
		return {"folder": "fabric019", "tint": cloth, "roughness": 0.95, "uv_scale": 1.6, "normal": 0.9,
			"edge_strength": 0.2, "edge_color": cloth.lightened(0.15), "edge_roughness": 0.95,
			"grime_color": Color(0.12, 0.09, 0.06), "grime_amount": 0.7, "variation": 0.22, "streak": 0.2, "low_damp": 0.08}
	if SOLID.has(key):
		var row: Array = SOLID[key]
		return {"streak_noise": true, "folder": row[0], "tint": row[1], "roughness": row[2], "uv_scale": row[3], "normal": row[4],
			"edge_strength": 0.6, "edge_color": (row[1] as Color).lightened(0.14), "edge_roughness": 0.9,
			"grime_color": (row[1] as Color).darkened(0.78), "grime_amount": 0.75, "variation": 0.24}
	if METAL.has(key):
		var row: Array = METAL[key]
		return {"streak_noise": true, "folder": row[0], "tint": row[1], "roughness": row[2], "metallic": row[3], "uv_scale": row[4],
			"normal": 0.8, "edge_strength": 0.5, "edge_color": (row[1] as Color).lightened(0.12), "edge_roughness": 0.6,
			"edge_metallic": 0.5, "grime_color": Color(0.09, 0.055, 0.035), "grime_amount": 0.75, "variation": 0.24}
	return CityStyleMaterials.def(key)


static func _glow(mat_name: String, row: Array) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	m.albedo_color = (row[0] as Color).darkened(0.35)
	m.roughness = 0.35
	m.emission_enabled = true
	m.emission = row[0]
	m.emission_energy_multiplier = row[1]
	return m
