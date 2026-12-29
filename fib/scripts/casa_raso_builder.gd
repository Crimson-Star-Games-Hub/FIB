class_name CasaRasoBuilder
extends WorldBuilder
## Materials PBR de l'**interior reutilitzable de les cases de El Raso** amb
## estètica Brutalista/Racionalista: formigó vist, pintura escrostonada d'un
## sol to apagat per casa, terrazzo de formigó i serveis d'acer.
##
## Hereta de `WorldBuilder` (caixes, cilindres, col·lisions i llums). La paleta
## ve de `HouseRegistry`, de manera que la mateixa escena pot ser la casa de la
## Remedios o la del Joaquín sense duplicar malles ni codi.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

const CONCRETE_COLOR := Color(0.54, 0.53, 0.50)
const CONCRETE_DARK_COLOR := Color(0.25, 0.26, 0.25)
const CONCRETE_LIGHT_COLOR := Color(0.66, 0.64, 0.59)
const CEILING_COLOR := Color(0.44, 0.44, 0.42)
const FLOOR_BASE := Color(0.45, 0.44, 0.41)
const STEEL_COLOR := Color(0.24, 0.26, 0.28)
const DARK := Color(0.035, 0.038, 0.036)


func _init(root: Node3D = null, palette: Dictionary = {}) -> void:
	super._init(root)
	_create_materials(palette)


func _create_materials(palette: Dictionary) -> void:
	var accent: Color = palette.get("wall", Color(0.46, 0.38, 0.27))
	var floor_tint: Color = palette.get("floor", Color(0.30, 0.20, 0.12))
	var ceiling_tint: Color = palette.get("ceiling", Color(0.34, 0.29, 0.22))
	var seed := int(palette.get("seed", 600))
	# Pintura d'un sol to (dada) que es cou amb el formigó vist.
	accent = accent.lightened(0.16)
	var floor_col := FLOOR_BASE.lerp(floor_tint.lightened(0.42), 0.34)
	var floor_alt := floor_col.darkened(0.11).lerp(Color(0.40, 0.39, 0.36), 0.25)
	var ceiling_col := CEILING_COLOR.lerp(ceiling_tint.lightened(0.35), 0.22)

	mats["concrete"] = PBR_LIBRARY.make(&"concrete")
	mats["concrete"].albedo_color = CONCRETE_COLOR
	mats["concrete"].uv1_scale = Vector3(0.55, 0.55, 0.55)
	mats["concrete_dark"] = PBR_LIBRARY.make(&"concrete_dark")
	mats["concrete_dark"].albedo_color = CONCRETE_DARK_COLOR
	mats["concrete_light"] = PBR_LIBRARY.make(&"paint_white")
	mats["concrete_light"].albedo_color = CONCRETE_LIGHT_COLOR
	mats["ceiling"] = PBR_LIBRARY.make(&"concrete")
	mats["ceiling"].albedo_color = ceiling_col
	mats["ceiling"].uv1_scale = Vector3(0.5, 0.5, 0.5)
	mats["floor"] = PBR_LIBRARY.make(&"concrete")
	mats["floor"].albedo_color = floor_col
	mats["floor"].uv1_scale = Vector3(0.8, 0.8, 0.8)
	mats["floor_alt"] = PBR_LIBRARY.make(&"concrete")
	mats["floor_alt"].albedo_color = floor_alt
	mats["floor_alt"].uv1_scale = Vector3(0.8, 0.8, 0.8)
	mats["accent"] = PBR_LIBRARY.make(&"paint_white")
	mats["accent"].albedo_color = accent
	mats["accent"].uv1_scale = Vector3(0.6, 0.6, 0.6)
	mats["steel"] = PBR_LIBRARY.make(&"steel")
	mats["steel"].albedo_color = PBR_LIBRARY.tint_for(&"steel", STEEL_COLOR)
	mats["rust"] = PBR_LIBRARY.make(&"rust")
	mats["plywood"] = PBR_LIBRARY.make(&"plywood")
	mats["wood"] = PBR_LIBRARY.make(&"plywood")
	mats["wood"].albedo_color = PBR_LIBRARY.tint_for(&"plywood", Color(0.40, 0.30, 0.19))
	mats["door"] = PBR_LIBRARY.make(&"paint_green")
	mats["door"].albedo_color = accent.darkened(0.18)
	mats["metal"] = MaterialFactory.make_metal(Color(0.30, 0.33, 0.34), 0.45, seed + 5)
	mats["glass"] = MaterialFactory.make_glass(Color(0.20, 0.27, 0.27, 0.58), seed + 6)
	mats["dark"] = MaterialFactory.make_material(DARK, 0.9, 0.0, 0.3, 1.0, seed + 7)
	mats["paper"] = PBR_LIBRARY.make(&"paint_white")
	mats["paper"].albedo_color = Color(0.78, 0.75, 0.64)
	mats["lamp"] = emissive(Color(1.0, 0.78, 0.55), 2.4, seed + 8)
	mats["lamp_cool"] = emissive(Color(0.82, 0.92, 0.88), 2.2, seed + 9)
