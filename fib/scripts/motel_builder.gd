class_name MotelBuilder
extends "res://scripts/world_builder.gd"
## Materials PBR de l'interior del Motel (estètica Brutalista/Racionalista:
## formigó vist, acer, fustes fosques i vinil). La resta de primitives, llums
## i el parpelleig viuen a `WorldBuilder`, compartits amb la resta de móns.
## El fan servir `motel_world.gd` (parets i estructura), `motel_props.gd`
## (recepció, passadís, portes, rètols i llums) i `motel_room_props.gd`.

const WALL := Color(0.24, 0.24, 0.22)
const WALL_PANEL := Color(0.16, 0.16, 0.15)
const WOOD := Color(0.23, 0.14, 0.09)
const WOOD_DARK := Color(0.12, 0.08, 0.06)
const GOLD := Color(0.55, 0.55, 0.52)
const CARPET := Color(0.16, 0.16, 0.15)
const CARPET_DARK := Color(0.10, 0.10, 0.095)
const VELVET := Color(0.24, 0.09, 0.07)
const MATTRESS := Color(0.55, 0.51, 0.42)
const METAL := Color(0.18, 0.20, 0.22)
const GLASS := Color(0.12, 0.17, 0.20)
const WHITE := Color(0.74, 0.72, 0.65)
const GREEN := Color(0.18, 0.30, 0.20)
const RED_NEON := Color(0.95, 0.18, 0.12)
const AMBER := Color(1.0, 0.64, 0.30)
const MOON := Color(0.45, 0.60, 0.95)


func _init(root: Node3D = null, rooms: Array = []) -> void:
	super._init(root)
	_create_materials(rooms)


func _create_materials(rooms: Array) -> void:
	# Formigó vist i materials del kit d'El Raso (PBR hero amb textures CC0).
	mats["wall"] = RasoMaterialLibrary.get_material("MAT_ConcreteRaw")
	mats["panel"] = RasoMaterialLibrary.get_material("MAT_BoardConcrete")
	mats["floor"] = RasoMaterialLibrary.get_material("MAT_ConcreteDark")
	mats["ceiling"] = RasoMaterialLibrary.get_material("MAT_BoardConcrete")
	mats["reveal"] = RasoMaterialLibrary.get_material("MAT_Steel")
	mats["trim"] = RasoMaterialLibrary.get_material("MAT_Steel")
	mats["wood"] = RasoMaterialLibrary.get_material("MAT_Plywood")
	mats["wood_dark"] = RasoMaterialLibrary.get_material("MAT_Wood")
	mats["carpet"] = RasoMaterialLibrary.get_material("MAT_MotelCarpet")
	mats["carpet_dark"] = RasoMaterialLibrary.get_material("MAT_MotelCarpet")
	mats["velvet"] = RasoMaterialLibrary.get_material("MAT_MotelVinyl")
	mats["mattress"] = RasoMaterialLibrary.get_material("MAT_Mattress")
	mats["metal"] = RasoMaterialLibrary.get_material("MAT_Steel")
	mats["steel_dark"] = RasoMaterialLibrary.get_material("MAT_Iron")
	mats["rust"] = RasoMaterialLibrary.get_material("MAT_Rust")
	mats["glass"] = RasoMaterialLibrary.get_material("MAT_GlassWindow")
	mats["glass_dirty"] = RasoMaterialLibrary.get_material("MAT_GlassDirty")
	mats["white"] = RasoMaterialLibrary.get_material("MAT_SignWhite")
	mats["green"] = RasoMaterialLibrary.get_material("MAT_HospitalGreen")
	mats["neon"] = RasoMaterialLibrary.get_material("MAT_NeonRed")
	mats["bulb"] = RasoMaterialLibrary.get_material("MAT_LampWarm")
	mats["screen"] = RasoMaterialLibrary.get_material("MAT_ScreenGreen")
	mats["moon"] = emissive(MOON, 0.7, 916)
	mats["stain"] = MaterialFactory.make_material(Color(0.18, 0.02, 0.02), 0.95, 0.0, 0.3, 2.0, 917)
	for room in rooms:
		var n := int(room["num"])
		mats["bed_%d" % n] = MaterialFactory.make_fabric(room["color"], 930 + n)
