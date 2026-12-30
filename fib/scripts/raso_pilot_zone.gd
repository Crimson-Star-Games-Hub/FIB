class_name RasoPilotZone
extends RefCounted
## Models i terres nous d'**El Raso** (fase 4 gràfica). Va començar com a zona
## pilot a la Plaça Major i el Carrer Major; ara val per a tot el poble.
##
## Diu quins models substitueixen els antics i quins materials de terra s'hi fan
## servir. Les altres escenes que comparteixen el kit `RB_*` (Camp dels Vàndals,
## Ciudad Caos) segueixen amb els models d'abans perquè no passen per aquí.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const ROAD_BUILDER := preload("res://scripts/raso_road_builder.gd")
const PAVING_SHADER := preload("res://shaders/paving.gdshader")

## Les peces de la vora es fan 4 mm més petites perquè no comparteixin pla amb la base.
const BORDER_GAP := 0.004

## Model antic -> model nou.
const REPLACEMENTS := {
	"car": "car_saloon",
	"car_wreck": "car_saloon_wreck",
	"rubble": "rubble_chunks",
	"street_lamp": "lamp_column",
	"bench": "bench_iron",
	"bus_stop": "bus_shelter",
	"fountain": "fountain_stone",
	"power_pole": "power_pole_wood",
	"gas_canopy": "service_canopy",
	"gas_shop": "service_shop",
	"gas_totem": "price_totem",
	"fuel_pump": "pump_sixties",
	"market_stall": "stall_canvas",
	"market_shelf": "shelf_goods",
	"produce_crate": "crate_produce",
	"dumpster": "dumpster_steel",
	"barrel": "drum_steel",
	"crate": "crate_slats",
	"container": "container_box",
}
## Arbres morts: dues espècies que s'alternen, cadascuna amb la seva escala.
const DEAD_TREES: Array = [["dead_tree_oak", 1.18], ["dead_tree_olive", 1.30]]
## Color de l'arrebossat de cada casa (el material `MAT_BrickRaw` del model).
const HOUSE_WALLS: Array[String] = ["MAT_TownWallCream", "MAT_TownWallOchre", "MAT_TownWallRose"]
## Tàpies en ruïnes: llargada del tram modelat i mida de la col·lisió.
const RUIN_WALL_LENGTH := 4.6
const RUIN_WALL_COLLIDER := Vector3(4.6, 1.5, 0.35)
## La runa nova escampa trossos més lluny que la vella: s'encongeix perquè
## ocupi el mateix lloc.
const RUBBLE_SCALE := 0.8
const PAINTS: Array[String] = ["MAT_CarPaint", "MAT_CarPaintGreen", "MAT_CarPaintBlue",
	"MAT_CarPaintOchre", "MAT_CarPaintRed"]

## Colors dels contenidors i bidons.
const YARD_PAINTS: Array[String] = ["MAT_YardGreen", "MAT_YardBlue", "MAT_YardCream", "MAT_YardRed"]

## Pas de vianants del Carrer Major (Z inicial i final).
const CROSSING_Z := Vector2(53.6, 56.0)
## Llum del fanal nou respecte del peu (sota la lluminària).
const LAMP_LIGHT_OFFSET := Vector3(1.25, 5.45, 0.0)
## Marquesina: sobre la vorera oest, d'esquena a la casa i oberta al carrer.
const BUS_STOP_POSITION := Vector3(-9.35, 0.18, 53.4)
const BUS_STOP_YAW := 90.0

## Paviments: [set, mida de peça, trencajunts, junta, solcs, color, faixa cada, escala].
const PAVINGS := {
	&"slabs": ["concrete034", Vector2(0.60, 0.40), 0.5, 0.007, 0.0, Color(0.365, 0.348, 0.312), 4.0, 0.5],
	&"setts": ["concrete031", Vector2(0.20, 0.10), 0.5, 0.009, 0.0, Color(0.215, 0.210, 0.200), 0.0, 0.9],
	&"panot": ["concrete034", Vector2(0.20, 0.20), 0.0, 0.004, 2.0, Color(0.335, 0.325, 0.298), 0.0, 0.8],
	&"pads": ["concrete031", Vector2(4.0, 3.0), 0.0, 0.016, 0.0, Color(0.300, 0.292, 0.272), 0.0, 0.35],
}

static var _pavings: Dictionary = {}
static var _asphalt: ShaderMaterial


## Nom del model que toca posar.
static func asset_for(asset: String) -> String:
	return String(REPLACEMENTS.get(asset, asset))


## Arbre mort que toca en aquest punt: [model, escala].
static func dead_tree_for(pos: Vector3) -> Array:
	var index := absi(int(floor(pos.x * 1.7)) * 3 + int(floor(pos.z * 1.3)))
	var kind: Array = DEAD_TREES[index % DEAD_TREES.size()]
	return [kind[0], float(kind[1]) * (0.88 + 0.08 * float(index % 4))]


## Canvia el totxo d'un edifici pel mur `wall`.
static func paint_walls(building: Node3D, wall: String) -> void:
	_swap_material(building, "MAT_BrickRaw", RasoMaterialLibrary.get_material(wall))


## Canvia la fusta pintada (porticons, marcs, bigues vistes) d'una casa.
static func paint_joinery(building: Node3D, joinery: Material) -> void:
	_swap_material(building, "MAT_HouseJoinery", joinery)


## Canvia la pintura d'una fulla de porta que no és una `Door`.
static func paint_door(leaf: Node3D, paint: Material) -> void:
	_swap_material(leaf, "MAT_DoorPaint", paint)


static func _swap_material(model: Node3D, from: String, to: Material) -> void:
	if model == null:
		return
	for raw in model.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var src := mi.mesh.surface_get_material(i)
			if src != null and src.resource_name == from:
				mi.set_surface_override_material(i, to)


## Tàpia en ruïnes de `length` metres: trams repetits, un de cada dos girat.
static func build_ruin_wall(world, root: Node3D, length: float) -> void:
	var count := maxi(1, int(round(length / RUIN_WALL_LENGTH)))
	for i in range(count):
		var x := (float(i) - float(count - 1) * 0.5) * (RUIN_WALL_LENGTH - 0.02)
		RASO_ASSETS.spawn(root, "ruin_wall", Vector3(x, 0.0, 0.0), 180.0 * float(i % 2))
		world._collision_box(RUIN_WALL_COLLIDER, Vector3(x, RUIN_WALL_COLLIDER.y * 0.5, 0.0), root)


## Material de paviment (`slabs`, `setts`, `panot` o `pads`), compartit.
static func paving(kind: StringName) -> ShaderMaterial:
	if _pavings.has(kind):
		return _pavings[kind]
	var spec: Array = PAVINGS[kind]
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_Paving_" + String(kind)
	mat.shader = PAVING_SHADER
	mat.set_shader_parameter("albedo_tex", PbrShaderMaterial.load_tex(String(spec[0]), "color"))
	mat.set_shader_parameter("normal_tex", PbrShaderMaterial.load_tex(String(spec[0]), "normal"))
	mat.set_shader_parameter("orm_tex", PbrShaderMaterial.load_tex(String(spec[0]), "orm"))
	mat.set_shader_parameter("piece", spec[1])
	mat.set_shader_parameter("bond", spec[2])
	mat.set_shader_parameter("joint", spec[3])
	mat.set_shader_parameter("grooves", spec[4])
	mat.set_shader_parameter("stone_color", spec[5])
	mat.set_shader_parameter("band_every", spec[6])
	mat.set_shader_parameter("tex_scale", spec[7])
	_pavings[kind] = mat
	return mat


## Asfalt del Carrer Major: el de tot el poble, amb la pintura vial i el pas de
## vianants dibuixats al shader.
static func street_asphalt() -> ShaderMaterial:
	if _asphalt == null:
		_asphalt = ROAD_BUILDER.asphalt_material().duplicate() as ShaderMaterial
		_asphalt.resource_name = "MAT_RasoMainStreet"
		_asphalt.set_shader_parameter("street_marks", 1.0)
		_asphalt.set_shader_parameter("crossing_z", CROSSING_Z)
	return _asphalt


## Pinta un cotxe segons on és: cada cotxe té color propi i sempre el mateix.
static func paint_car(car: Node3D, pos: Vector3) -> void:
	var index := absi(int(floor(pos.x * 3.0)) * 7 + int(floor(pos.z * 3.0)) * 5) % PAINTS.size()
	_swap_material(car, "MAT_CarPaint", RasoMaterialLibrary.get_material(PAINTS[index]))


## Pinta un contenidor o un bidó segons on és, amb la mateixa idea que els cotxes.
static func paint_yard(prop: Node3D, pos: Vector3) -> void:
	var index := absi(int(floor(pos.x * 1.3)) * 3 + int(floor(pos.z * 1.7)) * 5) % YARD_PAINTS.size()
	_swap_material(prop, "MAT_YardPaint", RasoMaterialLibrary.get_material(YARD_PAINTS[index]))


## Terra de la plaça: una sola llosa plana (les peces les dibuixa el shader) i
## la rotonda de llambordins al voltant de la font.
static func build_plaza_floor(world, plaza: Node3D) -> void:
	world._mesh_box(Vector3(67.99, 0.1075, 51.99), Vector3(0.0, 0.05875, -4.0),
		paving(&"slabs"), Vector3.ZERO, plaza)
	for ring in [[7.6, 0.1175, &"setts"], [6.4, 0.135, &"panot"]]:
		var mi := MeshInstance3D.new()
		mi.name = "Rotonda"
		mi.mesh = MeshFactory.cylinder(float(ring[0]), 0.06, 72)
		mi.material_override = paving(ring[2])
		mi.position = Vector3(0.0, float(ring[1]) - 0.03, -4.0)
		plaza.add_child(mi)


## Marc de fosa de la tapa del clavegueram, a ran de la calçada.
static func build_manhole_frame(world, parent: Node3D, pos: Vector3) -> void:
	RASO_ASSETS.spawn(parent, "manhole_frame", pos)
	world._mesh_cylinder(0.71, 0.02, pos + Vector3(0.0, 0.004, 0.0), world._mat("dark"),
		Vector3.ZERO, parent)
