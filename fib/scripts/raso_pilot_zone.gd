class_name RasoPilotZone
extends RefCounted
## **Zona pilot** de la fase 4 gràfica: la Plaça Major i el Carrer Major sud.
##
## Diu quins punts hi pertanyen, quins models substitueixen els antics i quins
## materials de terra s'hi fan servir. La resta d'El Raso i les altres escenes
## que comparteixen el kit `RB_*` segueixen amb els models i materials d'abans:
## el dia que s'ampliï, n'hi ha prou d'estendre `ZONES`.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const ROAD_BUILDER := preload("res://scripts/raso_road_builder.gd")
const PAVING_SHADER := preload("res://shaders/paving.gdshader")

## Rectangles [x0, x1, z0, z1]: la plaça i el carrer amb les cases que hi donen.
const ZONES: Array = [
	[-34.0, 34.0, -30.0, 22.0],
	[-26.0, 26.0, 22.0, 76.0],
]
## Passeig del Sud: les llosanes passen a ser lloses petites, sense junta oberta.
const BOULEVARD_Z0 := 22.0
## Les peces de la vora es fan 4 mm més petites perquè no comparteixin pla amb la base.
const BORDER_GAP := 0.004

## Model antic -> model nou dins de la zona.
const REPLACEMENTS := {
	"car": "car_saloon",
	"car_wreck": "car_saloon_wreck",
	"rubble": "rubble_chunks",
	"street_lamp": "lamp_column",
	"bench": "bench_iron",
	"bus_stop": "bus_shelter",
}
## Herbes que surten de les vores: [x0, z0, x1, z1, quantes].
const WEED_RUNS: Array = [
	[-33.6, -28.0, -33.6, 21.0, 11], [33.6, -28.0, 33.6, -10.0, 5],
	[-33.0, 21.7, -10.6, 21.7, 6], [10.6, 21.7, 33.0, 21.7, 6],
	[-10.4, 52.6, -10.4, 75.0, 8], [10.4, 43.5, 10.4, 67.0, 8],
	[-12.3, 53.0, -12.3, 61.5, 4], [12.3, 53.0, 12.3, 61.5, 4],
]
const WEED_JITTER := 0.2
const WEED_SCALE := Vector2(0.55, 1.15)
## La runa nova escampa trossos més lluny que la vella: s'encongeix perquè
## ocupi el mateix lloc.
const RUBBLE_SCALE := 0.8
const PAINTS: Array[String] = ["MAT_CarPaint", "MAT_CarPaintGreen", "MAT_CarPaintBlue",
	"MAT_CarPaintOchre", "MAT_CarPaintRed"]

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
}

static var _pavings: Dictionary = {}
static var _asphalt: ShaderMaterial


static func contains(x: float, z: float) -> bool:
	for raw in ZONES:
		var r: Array = raw
		if x >= float(r[0]) and x <= float(r[1]) and z >= float(r[2]) and z <= float(r[3]):
			return true
	return false


## Cert si hi pot créixer una mata: dins la zona i fora de les cases del carrer.
static func grows_weeds(x: float, z: float) -> bool:
	return contains(x, z) and not (absf(x) > 12.0 and absf(z - 57.0) < 5.6)


## Nom del model que toca en aquest punt del món.
static func asset_for(asset: String, x: float, z: float) -> String:
	return String(REPLACEMENTS.get(asset, asset)) if contains(x, z) else asset


## Material de paviment (`slabs`, `setts` o `panot`), compartit.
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


## Asfalt del Carrer Major: el de sempre, amb pedaços, esquerdes segellades i
## pintura vial gastada.
static func street_asphalt() -> ShaderMaterial:
	if _asphalt == null:
		_asphalt = ROAD_BUILDER.asphalt_material().duplicate() as ShaderMaterial
		_asphalt.resource_name = "MAT_RasoMainStreet"
		_asphalt.set_shader_parameter("street_detail", 1.0)
		_asphalt.set_shader_parameter("crossing_z", CROSSING_Z)
	return _asphalt


## Pinta un cotxe segons on és: cada cotxe té color propi i sempre el mateix.
static func paint_car(car: Node3D, pos: Vector3) -> void:
	var index := absi(int(floor(pos.x * 3.0)) * 7 + int(floor(pos.z * 3.0)) * 5) % PAINTS.size()
	var paint := RasoMaterialLibrary.get_material(PAINTS[index])
	for raw in car.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var src := mi.mesh.surface_get_material(i)
			if src != null and src.resource_name == "MAT_CarPaint":
				mi.set_surface_override_material(i, paint)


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


## Herbes a les vores del paviment i al peu de les cases del carrer.
static func build_weeds(world, parent: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4407
	for run in WEED_RUNS:
		var count := int(run[4])
		for i in range(count):
			var t := (float(i) + rng.randf()) / float(count)
			var pos := Vector3(lerpf(run[0], run[2], t) + rng.randf_range(-WEED_JITTER, WEED_JITTER), 0.0,
				lerpf(run[1], run[3], t) + rng.randf_range(-WEED_JITTER, WEED_JITTER))
			HeroExtraAssets.spawn(parent, "weeds", world._g(pos), rng.randf() * 360.0,
				rng.randf_range(WEED_SCALE.x, WEED_SCALE.y))


## Marc de fosa de la tapa del clavegueram, a ran de la calçada.
static func build_manhole_frame(world, parent: Node3D, pos: Vector3) -> void:
	RASO_ASSETS.spawn(parent, "manhole_frame", pos)
	world._mesh_cylinder(0.71, 0.02, pos + Vector3(0.0, 0.004, 0.0), world._mat("dark"),
		Vector3.ZERO, parent)
