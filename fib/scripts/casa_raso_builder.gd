class_name CasaRasoBuilder
extends WorldBuilder
## Materials menuts de l'**interior reutilitzable de les cases d'El Raso**:
## porta, instal·lació elèctrica, radiador i llums. Els acabats grans (calç,
## sòcol, bigues i mosaic) són a `CasaRasoFinishes`.
##
## Hereta de `WorldBuilder` (caixes, cilindres, col·lisions i llums). La paleta
## ve de `HouseRegistry`.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

const STEEL_COLOR := Color(0.24, 0.26, 0.28)
const DARK := Color(0.035, 0.038, 0.036)
const PAPER_COLOR := Color(0.78, 0.75, 0.64)
## Pintura de la porta, una per casa.
const JOINERY := ["MAT_JoineryGreen", "MAT_JoineryBlue", "MAT_JoineryBrown", "MAT_JoineryCream"]


func _init(root: Node3D = null, palette: Dictionary = {}) -> void:
	super._init(root)
	_create_materials(palette)


func _create_materials(palette: Dictionary) -> void:
	var seed := int(palette.get("seed", 600))
	mats["steel"] = PBR_LIBRARY.make(&"steel")
	mats["steel"].albedo_color = PBR_LIBRARY.tint_for(&"steel", STEEL_COLOR)
	mats["rust"] = PBR_LIBRARY.make(&"rust")
	mats["wood"] = RasoMaterialLibrary.get_material("MAT_JoineryBrown")
	mats["door"] = RasoMaterialLibrary.get_material(JOINERY[(seed / 20) % JOINERY.size()])
	mats["metal"] = MaterialFactory.make_metal(Color(0.30, 0.33, 0.34), 0.45, seed + 5)
	mats["dark"] = MaterialFactory.make_material(DARK, 0.9, 0.0, 0.3, 1.0, seed + 7)
	mats["paper"] = PBR_LIBRARY.make(&"paint_white")
	mats["paper"].albedo_color = PAPER_COLOR
	mats["cream"] = RasoMaterialLibrary.get_material("MAT_FrameWhite")
	mats["enamel"] = PBR_LIBRARY.make(&"paint_green")
	mats["enamel"].cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["lamp"] = emissive(Color(1.0, 0.78, 0.55), 3.2, seed + 8)
	mats["lamp_cool"] = emissive(Color(0.82, 0.92, 0.88), 2.4, seed + 9)
	mats["ember"] = emissive(Color(1.0, 0.26, 0.05), 1.6, seed + 10)
