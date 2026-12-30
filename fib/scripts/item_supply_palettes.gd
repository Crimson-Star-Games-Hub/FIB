extends RefCounted
## Colors dels models de provisions (`build_pickup_supplies.py`): farmàcia,
## munició, materials, menjar i objectes de missió. `ItemPickupVisuals` els
## barreja amb la paleta per defecte.
##
## Cada rol és `[color, metall, rugositat, transparent, emissió]`; els tres
## darrers valors es poden ometre.

const STEEL := [Color(0.52, 0.53, 0.54), 0.9, 0.38]
const BRASS := [Color(0.78, 0.58, 0.26), 0.9, 0.3]
const RUBBER := [Color(0.06, 0.06, 0.065), 0.0, 0.7]
const PALE := [Color(0.83, 0.80, 0.71), 0.0, 0.9]

const PALETTES := {
	&"kit_primers_auxilis": {"Body": [Color(0.80, 0.78, 0.71), 0.05, 0.5], "Seal": [Color(0.55, 0.05, 0.05), 0.0, 0.55], "Accent": STEEL, "Dark": RUBBER, "Label": PALE},
	&"banda_medicinal": {"Paper": [Color(0.82, 0.79, 0.71), 0.0, 0.97], "Label": [Color(0.66, 0.62, 0.53), 0.0, 0.97], "Stain": [Color(0.55, 0.50, 0.41), 0.0, 0.97], "Accent": STEEL},
	&"remei_cassola": {"Glass": [Color(0.72, 0.80, 0.74, 0.34), 0.0, 0.08, true], "Liquid": [Color(0.26, 0.30, 0.08), 0.0, 0.3], "Paper": [Color(0.60, 0.50, 0.34), 0.0, 0.95], "Stain": [Color(0.38, 0.29, 0.17), 0.0, 0.95], "Label": PALE, "Food": [Color(0.22, 0.33, 0.12), 0.0, 0.8]},
	&"tiza": {"Paper": [Color(0.70, 0.66, 0.56), 0.0, 0.95], "Label": [Color(0.90, 0.89, 0.85), 0.0, 0.92], "Seal": [Color(0.20, 0.32, 0.42), 0.0, 0.8]},
	&"municio_plom": {"Body": [Color(0.42, 0.33, 0.21), 0.0, 0.94], "Dark": [Color(0.12, 0.10, 0.08), 0.0, 0.95], "Label": PALE, "Seal": [Color(0.50, 0.09, 0.06), 0.0, 0.8], "Gold": BRASS, "Accent": [Color(0.62, 0.36, 0.22), 0.85, 0.34]},
	&"municio_escopeta": {"Gold": BRASS, "Seal": [Color(0.52, 0.06, 0.045), 0.0, 0.42]},
	&"bateria": {"Body": [Color(0.11, 0.13, 0.15), 0.0, 0.5], "Dark": RUBBER, "Accent": [Color(0.70, 0.49, 0.10), 0.1, 0.5], "Label": PALE, "Seal": [Color(0.52, 0.05, 0.04), 0.0, 0.5]},
	&"ferro_vell": {"Rust": [Color(0.33, 0.17, 0.09), 0.45, 0.85], "Body": [Color(0.31, 0.29, 0.27), 0.75, 0.58], "Dark": [Color(0.13, 0.08, 0.05), 0.3, 0.9]},
	&"ferralla": {"Rust": [Color(0.38, 0.22, 0.13), 0.5, 0.78], "Body": [Color(0.36, 0.35, 0.34), 0.85, 0.48], "Accent": STEEL, "Dark": [Color(0.08, 0.07, 0.06), 0.3, 0.8]},
	&"cargols": {"Rust": [Color(0.34, 0.30, 0.26), 0.8, 0.5], "Accent": STEEL, "Dark": [Color(0.07, 0.065, 0.06), 0.4, 0.8]},
	&"kit_reparacio": {"Seal": [Color(0.44, 0.07, 0.05), 0.35, 0.45], "Accent": STEEL, "Dark": RUBBER, "Label": PALE},
	&"polvora": {"Body": [Color(0.20, 0.24, 0.17), 0.45, 0.55], "Dark": RUBBER, "Accent": STEEL, "Label": PALE, "Seal": [Color(0.55, 0.09, 0.05), 0.0, 0.8], "Ink": [Color(0.05, 0.05, 0.055), 0.1, 0.9]},
	&"plastic": {"Body": [Color(0.58, 0.60, 0.57), 0.0, 0.42], "Accent": [Color(0.17, 0.33, 0.42), 0.0, 0.45], "Seal": [Color(0.55, 0.10, 0.07), 0.0, 0.45], "Dark": RUBBER},
	&"cuir": {"Body": [Color(0.33, 0.18, 0.09), 0.0, 0.62], "Food": [Color(0.25, 0.13, 0.065), 0.0, 0.7], "Stain": [Color(0.60, 0.50, 0.35), 0.0, 0.95]},
	&"racio": {"Body": [Color(0.36, 0.36, 0.25), 0.55, 0.5], "Accent": STEEL, "Label": PALE, "Food": [Color(0.66, 0.47, 0.26), 0.0, 0.92]},
	&"llet": {"Glass": [Color(0.86, 0.90, 0.90, 0.28), 0.0, 0.06, true], "Label": [Color(0.91, 0.89, 0.83), 0.0, 0.35], "Foil": STEEL},
	&"ous": {"Body": [Color(0.44, 0.31, 0.18), 0.0, 0.92], "Accent": [Color(0.53, 0.39, 0.24), 0.0, 0.92], "Food": [Color(0.68, 0.46, 0.31), 0.0, 0.62], "Label": [Color(0.84, 0.77, 0.67), 0.0, 0.62]},
	&"formatge": {"Body": [Color(0.50, 0.35, 0.16), 0.0, 0.82], "Food": [Color(0.84, 0.72, 0.44), 0.0, 0.6], "Stain": [Color(0.32, 0.21, 0.12), 0.0, 0.85]},
	&"verdures": {"Accent": [Color(0.74, 0.32, 0.08), 0.0, 0.72], "Stain": [Color(0.52, 0.21, 0.06), 0.0, 0.85], "Body": [Color(0.17, 0.30, 0.09), 0.0, 0.78], "Seal": [Color(0.60, 0.08, 0.045), 0.0, 0.32]},
	&"radio_alt_rang": {"Body": [Color(0.23, 0.25, 0.19), 0.25, 0.6], "Dark": RUBBER, "Accent": STEEL, "Label": [Color(0.80, 0.70, 0.45), 0.0, 0.6], "Seal": [Color(0.65, 0.08, 0.05), 0.0, 0.5]},
	&"nucli_sentinella": {"Body": [Color(0.20, 0.21, 0.23), 0.85, 0.42], "Accent": STEEL, "Dark": RUBBER, "Glass": [Color(0.62, 0.17, 0.05), 0.0, 0.2, false, Color(1.0, 0.24, 0.05)]},
	&"sant_crist_del_raso": {"Body": [Color(0.19, 0.11, 0.065), 0.0, 0.6], "Gold": BRASS, "Accent": [Color(0.66, 0.60, 0.47), 0.3, 0.6], "Label": PALE},
}


## Paleta d'un objecte amb els noms complets de rol; buida si no en té.
static func palette_for(item_id: StringName) -> Dictionary:
	var out := {}
	var roles: Dictionary = PALETTES.get(item_id, {})
	for role: String in roles:
		var spec: Array = (roles[role] as Array).duplicate()
		if spec.size() < 4:
			spec.append(false)
		if spec.size() < 5:
			spec.append(Color(0, 0, 0))
		out["MAT_Pickup" + role] = spec
	return out
