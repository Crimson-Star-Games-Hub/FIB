class_name MotelBuilder
extends "res://scripts/world_builder.gd"
## Materials de les peces soltes de l'interior del Motel (rètols, neó, catifa) i
## la llum de les finestres. Les primitives, les col·lisions, els llums i el
## parpelleig viuen a `WorldBuilder`; els acabats de l'edifici, a `MotelFinishes`.
## El fan servir `motel_shell.gd`, `motel_upper_floor.gd`, `motel_props.gd` i
## `motel_room_props.gd`.

const RED_NEON := Color(0.95, 0.18, 0.12)
const MOON := Color(0.45, 0.60, 0.95)
const DAY := Color(0.80, 0.86, 0.92)
## Part de la força dels llums que arriba a la sala: sencers rentaven el paper
## pintat i els sostres.
const LAMP_GAIN := 0.5


func _init(root: Node3D = null, rooms: Array = []) -> void:
	super._init(root)
	_create_materials(rooms)


func _create_materials(rooms: Array) -> void:
	mats["carpet"] = MotelFinishes.carpet()
	mats["metal"] = RasoMaterialLibrary.get_material("MAT_Steel")
	mats["white"] = RasoMaterialLibrary.get_material("MAT_SignWhite")
	mats["neon"] = RasoMaterialLibrary.get_material("MAT_NeonRed")
	mats["window"] = CasaRasoFinishes.window_material()
	for room in rooms:
		mats["bed_%d" % int(room["num"])] = PbrShaderMaterial.make("MAT_BedSpreadFabric", {
			"folder": "fabric019", "tint": (room["color"] as Color).lerp(Color(0.40, 0.36, 0.28), 0.35), "roughness": 0.95, "uv_scale": 1.6,
			"normal": 1.3, "edge_strength": 0.18, "edge_color": (room["color"] as Color).lightened(0.25),
			"edge_roughness": 0.95, "streak": 0.0, "grime_amount": 0.45, "variation": 0.12})


## Color de la claror que entra per les finestres: lluna de nit, cel de dia.
static func window_color() -> Color:
	return MOON.lerp(DAY, CasaRasoFinishes.daylight())


static func window_energy(night: float) -> float:
	return night * lerpf(1.0, 2.4, CasaRasoFinishes.daylight())


func add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node = null, flicker := false) -> OmniLight3D:
	return super(pos, color, energy * LAMP_GAIN, light_range, parent, flicker)
