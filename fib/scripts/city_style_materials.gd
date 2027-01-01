class_name CityStyleMaterials
extends RefCounted
## Files de material dels kits de ciutat i de facció (`MAT_Kc*`), a part de les del Kit
## Ciudad perquè cada taula es pugui llegir sencera. Les demana `CityMaterialLibrary`;
## ningú més no ha de cridar aquesta classe.
##
## Les textures surten de `assets/models/ciutats_source/paint_ciutats.py`.

## Ceràmica, guix i paviments amb dibuix propi: [textura, color, rugositat, escala, relleu, brutícia].
## L'escala són repeticions per metre: 0,8 fa rajoles de 15 cm si el dibuix en té vuit.
const PATTERN := {
	# Granada i Tecnat
	"NasridStar": ["nasridstar", Color(1, 1, 1), 0.26, 1.10, 0.7, 0.35],
	"NasridLace": ["nasridlace", Color(1, 1, 1), 0.26, 1.10, 0.7, 0.35],
	"NasridWave": ["nasridwave", Color(1, 1, 1), 0.26, 1.25, 0.7, 0.35],
	"Yeseria": ["yeseria", Color(1.0, 0.97, 0.90), 0.86, 1.10, 1.5, 0.45],
	"YeseriaClean": ["yeseria", Color(1.40, 1.44, 1.50), 0.80, 1.10, 1.3, 0.12],
	"Tapial": ["tapial", Color(1.22, 1.36, 1.42), 0.95, 0.40, 1.3, 0.45],
	"TapialNew": ["tapial", Color(1.48, 1.86, 2.05), 0.95, 0.40, 1.1, 0.2],
	"TecSolar": ["tecsolar", Color(1, 1, 1), 0.18, 1.0, 0.6, 0.12],
	"GlazeTurquoise": ["cabanyald", Color(0.10, 0.44, 0.46), 0.18, 1.6, 0.8, 0.15],
	"GlazeWhite": ["cabanyald", Color(0.98, 0.98, 0.95), 0.18, 1.6, 0.8, 0.15],
	# Puerto Hundido
	"CabanyalGreen": ["cabanyala", Color(1, 1, 1), 0.24, 0.80, 0.8, 0.5],
	"CabanyalBlue": ["cabanyalb", Color(1, 1, 1), 0.24, 0.80, 0.8, 0.5],
	"CabanyalYellow": ["cabanyalc", Color(1, 1, 1), 0.24, 0.80, 0.8, 0.5],
	"CabanyalPlainBlue": ["cabanyald", Color(0.20, 0.40, 0.55), 0.20, 0.80, 0.9, 0.5],
	"CabanyalPlainGreen": ["cabanyald", Color(0.14, 0.38, 0.27), 0.20, 0.80, 0.9, 0.5],
	"CabanyalPlainOchre": ["cabanyald", Color(0.72, 0.48, 0.17), 0.20, 0.80, 0.9, 0.5],
	"CabanyalPlainWhite": ["cabanyald", Color(0.95, 0.94, 0.88), 0.20, 0.80, 0.9, 0.5],
	"CabanyalPlainWine": ["cabanyald", Color(0.40, 0.12, 0.11), 0.20, 0.80, 0.9, 0.5],
	"Mussels": ["mussels", Color(1, 1, 1), 0.5, 0.85, 1.6, 0.4],
	# M-Zero
	"CraterGlass": ["craterglass", Color(1, 1, 1), 0.2, 0.30, 1.2, 0.3],
	# Zaragoza
	"Mudejar": ["mudejar", Color(1.08, 1.0, 0.92), 0.92, 0.50, 1.6, 0.5],
	# Barcelona
	"Trencadis": ["trencadis", Color(1, 1, 1), 0.22, 0.80, 1.0, 0.45],
	"Panot": ["panot", Color(1.15, 1.13, 1.08), 0.9, 1.25, 1.2, 0.55],
	"Sgraffito": ["sgraffito", Color(1, 1, 1), 0.9, 0.50, 1.2, 0.5],
	"SgraffitoGreen": ["sgraffito", Color(0.72, 1.0, 0.86), 0.9, 0.50, 1.2, 0.5],
	"SgraffitoGrey": ["sgraffito", Color(0.74, 0.98, 1.22), 0.9, 0.50, 1.2, 0.5],
	"Hydraulic": ["hydraulic", Color(1, 1, 1), 0.48, 1.25, 0.6, 0.4],
	"PlaneBark": ["planebark", Color(1, 1, 1), 0.88, 0.45, 1.0, 0.25],
	# Teula d'escata vidriada, per a cúpules de València, Zaragoza i Barcelona
	"ScaleBlue": ["scaleroof", Color(0.10, 0.26, 0.52), 0.18, 0.75, 1.4, 0.4],
	"ScaleGreen": ["scaleroof", Color(0.10, 0.36, 0.24), 0.18, 0.75, 1.4, 0.4],
	"ScaleYellow": ["scaleroof", Color(0.78, 0.54, 0.16), 0.18, 0.75, 1.4, 0.4],
	"ScaleWhite": ["scaleroof", Color(0.95, 0.93, 0.86), 0.18, 0.75, 1.4, 0.4],
	"ScaleSlate": ["scaleroof", Color(0.22, 0.24, 0.27), 0.55, 0.75, 1.4, 0.5],
}
## Materials sense dibuix propi: [textura, color, rugositat, escala, relleu, brutícia, color del cantell gastat (opcional)].
const PLAIN := {
	# Confederació de l'Ebre: tot reparat i del mateix gris verdós
	"CdeConcrete": ["concrete042a", Color(0.60, 0.61, 0.58), 0.86, 0.40, 0.9, 0.35],
	"CdeConcreteDark": ["concrete042a", Color(0.33, 0.35, 0.34), 0.86, 0.40, 0.9, 0.35],
	"CdePatch": ["concrete036", Color(0.68, 0.68, 0.64), 0.90, 0.45, 1.0, 0.3],
	"CdeBrick": ["bricks023", Color(0.80, 0.55, 0.42), 0.92, 0.62, 1.0, 0.35],
	# Tecnat: net
	"LimeClean": ["plaster001", Color(0.90, 0.885, 0.84), 0.90, 0.45, 0.7, 0.16],
	"StuccoWhite": ["plaster001", Color(0.93, 0.91, 0.86), 0.55, 0.35, 0.35, 0.10],
	"WoodPale": ["wood051", Color(0.66, 0.50, 0.33), 0.70, 0.9, 0.8, 0.2],
	"MarbleWhite": ["marble012", Color(0.86, 0.85, 0.82), 0.32, 0.35, 0.5, 0.15],
	"RedPlaster": ["plaster003", Color(0.60, 0.34, 0.23), 0.94, 0.40, 1.2, 0.45],
	"Cobble": ["gravel043", Color(0.46, 0.44, 0.40), 0.90, 0.55, 1.8, 0.45],
	# Pedra de cada ciutat
	"StoneGranite": ["concrete034", Color(0.50, 0.49, 0.47), 0.88, 0.50, 1.0, 0.65],
	"StoneSmoked": ["concrete034", Color(0.30, 0.285, 0.265), 0.92, 0.50, 1.1, 0.8],
	"StoneSooted": ["concrete034", Color(0.55, 0.50, 0.42), 0.91, 0.45, 1.2, 0.9],  # M-Zero: calcària amb un segle i mig de sutge
	"StoneMontjuic": ["concrete034", Color(0.60, 0.51, 0.40), 0.90, 0.50, 1.2, 0.6],
	"StoneGodella": ["concrete034", Color(0.70, 0.61, 0.46), 0.90, 0.50, 1.2, 0.55],
	"StoneAlabaster": ["concrete034", Color(0.76, 0.71, 0.61), 0.84, 0.45, 0.9, 0.35],
	"BrickAragon": ["bricks023", Color(0.86, 0.60, 0.42), 0.93, 0.62, 1.1, 0.4],
	"BrickMadrid": ["bricks023", Color(0.66, 0.35, 0.26), 0.92, 0.62, 1.1, 0.6],
	"ConcreteWhite": ["concrete042a", Color(0.86, 0.85, 0.80), 0.70, 0.40, 0.6, 0.4],
	"SaltCrust": ["plaster003", Color(0.76, 0.74, 0.68), 0.96, 0.60, 1.4, 0.35],
	"SeaweedWall": ["plaster003", Color(0.13, 0.17, 0.08), 0.62, 0.80, 1.5, 0.5],
	"Algae": ["plaster001", Color(0.12, 0.19, 0.07), 0.55, 1.6, 0.8, 0.3],
	# Hospital Universitari de Terrassa: prefabricat clar amb un segle i mig de pluja
	"HutConcrete": ["concrete042a", Color(0.97, 0.955, 0.90), 0.88, 0.40, 0.9, 0.55, Color(0.60, 0.585, 0.54)],
	"HutConcreteDark": ["concrete042a", Color(0.56, 0.555, 0.53), 0.90, 0.40, 1.0, 0.6, Color(0.40, 0.395, 0.37)],
	"HutCream": ["concrete042a", Color(0.90, 0.82, 0.69), 0.90, 0.36, 1.0, 0.85, Color(0.62, 0.56, 0.47)],
	"HutInner": ["plaster001", Color(0.60, 0.65, 0.58), 0.90, 0.50, 1.0, 0.8, Color(0.55, 0.52, 0.46)],
	"HutFloor": ["tiles043", Color(0.33, 0.30, 0.25), 0.70, 0.9, 0.5, 0.8],
	# Horda
	"HordeAsh": ["plaster003", Color(0.20, 0.185, 0.17), 0.97, 0.60, 1.4, 0.6],
	"HornBone": ["plaster001", Color(0.68, 0.59, 0.43), 0.60, 1.8, 0.7, 0.6],
	"HornDark": ["plaster001", Color(0.16, 0.125, 0.10), 0.45, 1.8, 0.7, 0.4],
	"Hide": ["plaster003", Color(0.20, 0.115, 0.065), 0.85, 1.1, 1.1, 0.6],
	"MeatRoasted": ["plaster001", Color(0.36, 0.145, 0.055), 0.40, 1.6, 1.0, 0.7],
	"ArenaSand": ["ground080", Color(0.72, 0.52, 0.31), 0.97, 0.45, 1.0, 0.3],
	"WaxCandle": ["plaster001", Color(0.78, 0.68, 0.50), 0.42, 1.2, 0.4, 0.3],
	# Sindicat
	"VarnishedWood": ["wood051", Color(0.40, 0.21, 0.11), 0.30, 0.9, 0.7, 0.25],
	"BaizeGreen": ["fabric019", Color(0.06, 0.20, 0.13), 0.96, 1.6, 0.8, 0.25],
}
## Planxa pintada i ben mantinguda (la del Kit Ciudad va mig rovellada): color.
const ENAMEL := {
	"CdeSteel": Color(0.30, 0.37, 0.33), "CdeSteelDark": Color(0.14, 0.18, 0.165),
	"CdeWhite": Color(0.80, 0.81, 0.77), "CdeBlue": Color(0.12, 0.27, 0.40),
	"CdeOrange": Color(0.70, 0.32, 0.08), "ScoGreen": Color(0.05, 0.16, 0.115),
	"ScoCream": Color(0.80, 0.73, 0.57), "TecIvory": Color(0.86, 0.84, 0.78),
	"BcnIron": Color(0.10, 0.17, 0.13), "HordeRed": Color(0.42, 0.045, 0.035),
	"HordeBlack": Color(0.055, 0.05, 0.05),
	"HutAlu": Color(0.47, 0.49, 0.49), "HutPanel": Color(0.20, 0.38, 0.39), "HutBlue": Color(0.085, 0.19, 0.29),
	"HutShell": Color(0.70, 0.72, 0.69), "HutLetter": Color(0.88, 0.88, 0.84), "HutLouvre": Color(0.20, 0.135, 0.095),
}
## Tela: color.
const CLOTH := {
	"CapoteRed": Color(0.46, 0.04, 0.05), "CapotePink": Color(0.58, 0.16, 0.28),
	"ClothPurple": Color(0.17, 0.06, 0.17), "ClothBlack": Color(0.055, 0.05, 0.05),
	"CdeBanner": Color(0.12, 0.22, 0.29), "CdeCanvas": Color(0.33, 0.37, 0.31),
	"TecBanner": Color(0.05, 0.27, 0.27), "TecLinen": Color(0.82, 0.79, 0.70),
	"ScoStripeGreen": Color(0.06, 0.18, 0.13), "ScoStripeCream": Color(0.78, 0.71, 0.55),
	"ClothSand": Color(0.58, 0.47, 0.31),
}
## Metall nu: [textura, color, rugositat, metall, escala].
const METAL := {
	"BrassPolished": ["brass048a", Color(0.80, 0.60, 0.30), 0.30, 0.9, 1.0],
	"GoldDirty": ["brass048a", Color(0.56, 0.38, 0.13), 0.48, 0.85, 1.0],
	"CopperGreen": ["metal046a", Color(0.28, 0.44, 0.36), 0.72, 0.35, 0.8],
	"IronGreen": ["metal046a", Color(0.12, 0.21, 0.155), 0.58, 0.45, 0.9],
	"MeltedSteel": ["rust009", Color(0.20, 0.155, 0.13), 0.62, 0.6, 0.5],
	"CdeBronze": ["metal009", Color(0.20, 0.155, 0.10), 0.52, 0.6, 0.8],
	"LeadSheet": ["metal009", Color(0.34, 0.36, 0.37), 0.58, 0.6, 0.7],
}
## Rètols pintats amb el text ja compost i UV pròpies: carpeta i nom de la textura.
const SIGN := {
	"HutPlaca": "res://assets/materials/hospital_universitari/placa",
	"HutTotem": "res://assets/materials/hospital_universitari/totem",
}
## Teles amb el dibuix pintat i UV pròpies: carpeta i nom de la textura. Com que són d'`hero_pbr`, `FlagWind` les mou.
const PAINTED_CLOTH := {
	"ClothTerraLliure": "res://assets/materials/hospital_universitari/bandera_terra_lliure",
}
## Llum: [color, emissió].
const GLOW := {
	"LampTecWarm": [Color(1.0, 0.56, 0.22), 0.95], "LampTurquoise": [Color(0.10, 0.72, 0.66), 0.8],
	"LampFire": [Color(1.0, 0.30, 0.04), 1.7], "LampWhite": [Color(0.90, 0.95, 1.0), 1.1],
	"LampCandle": [Color(1.0, 0.50, 0.16), 1.5],
}
## Vidre: [color amb transparència, rugositat].
const GLASS := {
	"GlassDome": [Color(0.55, 0.78, 0.76, 0.28), 0.06],
	"GlassClear": [Color(0.34, 0.42, 0.41, 0.24), 0.07],  # vidre vell de finestra: gris, sense el turquesa del Tecnat
	"GlassWaterTank": [Color(0.18, 0.52, 0.54, 0.62), 0.05],
	"GlassWaterShallow": [Color(0.13, 0.20, 0.17, 0.58), 0.08],
	"GlassWaterMurky": [Color(0.10, 0.115, 0.06, 0.93), 0.12],
	"GlassFrost": [Color(0.80, 0.86, 0.84, 0.72), 0.45],
	"GlassAmber": [Color(0.70, 0.42, 0.12, 0.55), 0.12],
}


static func has_key(key: String) -> bool:
	return PATTERN.has(key) or PLAIN.has(key) or ENAMEL.has(key) or CLOTH.has(key) \
		or METAL.has(key) or GLOW.has(key) or GLASS.has(key) or SIGN.has(key)


## Fitxa per a `PbrShaderMaterial`; buida si és llum o vidre.
static func def(key: String) -> Dictionary:
	if PATTERN.has(key) or PLAIN.has(key):
		var row: Array = PATTERN.get(key, PLAIN.get(key))
		var tint: Color = row[1]
		var soft := PATTERN.has(key)
		# Al dibuix, el desgast de cantell no pot ser del color del tint: el taparia.
		var edge := Color(0.62, 0.55, 0.43) if soft else tint.lightened(0.14)
		if row.size() > 6:
			edge = row[6]
		return {"streak_noise": true, "folder": row[0], "tint": tint, "roughness": row[2], "rough_tex_mix": 1.0 if soft else 0.75,
			"uv_scale": row[3], "normal": row[4], "edge_strength": 0.35 if soft else 0.55, "edge_color": edge,
			"edge_roughness": 0.8, "grime_color": Color(0.09, 0.075, 0.055), "grime_amount": row[5],
			"streak": 0.8 * float(row[5]), "low_damp": 0.4 * float(row[5]), "variation": 0.30 * float(row[5])}
	if ENAMEL.has(key):
		var color: Color = ENAMEL[key]
		# Sense la capa de rovell del Kit Ciudad: només cobreix parets i als sostres surt nu.
		return {"streak_noise": true, "folder": "plaster001", "tint": color, "roughness": 0.52, "rough_tex_mix": 0.4,
			"uv_scale": 0.8, "normal": 0.22, "edge_strength": 0.5, "edge_color": Color(0.30, 0.20, 0.14).lerp(color, 0.35),
			"edge_roughness": 0.8, "edge_metallic": 0.15, "grime_color": Color(0.09, 0.07, 0.05), "grime_amount": 0.45,
			"streak": 0.4, "low_damp": 0.12, "variation": 0.16}
	if METAL.has(key):
		var row: Array = METAL[key]
		return {"streak_noise": true, "folder": row[0], "tint": row[1], "roughness": row[2], "metallic": row[3],
			"uv_scale": row[4], "normal": 0.6, "edge_strength": 0.5, "edge_color": (row[1] as Color).lightened(0.18),
			"edge_roughness": 0.4, "edge_metallic": 0.6, "grime_color": Color(0.07, 0.05, 0.035), "grime_amount": 0.5,
			"variation": 0.18}
	return {}


static func sign_face(mat_name: String, key: String) -> StandardMaterial3D:
	var base: String = SIGN[key]
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	m.albedo_texture = load(base + "_color.png")
	m.normal_enabled = true
	m.normal_texture = load(base + "_normal.png")
	m.roughness_texture = load(base + "_orm.png")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	return m


## Bandera pintada: el teixit i el vent de qualsevol tela, amb el dibuix llegit per les UV.
static func painted_cloth(mat_name: String, key: String) -> ShaderMaterial:
	var m := PbrShaderMaterial.make(mat_name, {"folder": "fabric019", "roughness": 0.95, "normal": 0.35, "edge_strength": 0.0,
		"grime_color": Color(0.16, 0.12, 0.07), "grime_amount": 0.25, "variation": 0.05, "streak": 0.0, "low_damp": 0.0,
		"detail_scale": 9.0, "detail": 0.18, "macro": 0.08})
	m.set_shader_parameter("albedo_tex", load(String(PAINTED_CLOTH[key]) + "_color.png"))
	m.set_shader_parameter("tint", Color.WHITE)
	m.set_shader_parameter("grain_uv", true)
	m.set_shader_parameter("uv_scale", 1.0)
	return m


static func glass(mat_name: String, key: String) -> StandardMaterial3D:
	var row: Array = GLASS[key]
	var m := StandardMaterial3D.new()
	m.resource_name = mat_name
	m.albedo_color = row[0]
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = row[1]
	m.metallic_specular = 0.8
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.rim_enabled = true
	m.rim = 0.35
	return m
