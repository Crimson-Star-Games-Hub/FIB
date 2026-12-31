extends RefCounted
## Terreny amb desnivells suaus per a **El Raso**: una plataforma plana sota
## l'hospital (que inclou el pàrquing del davant), connectada per rampes
## cosinus, perquè res no quedi flotant ni enterrat i els canvis d'alçada siguin
## pendents, no esglaons. El motel i la piscina reposen al terra pla.
##
## Viu fora de `raso_world.gd` (que ja és molt gran) i proporciona:
##   1. `height(x, z)` — alçada del terreny en un punt, per encaixar-hi edificis,
##      carreteres i props (determinista i compartida per tothom).
##   2. `build()` — construeix la malla de terreny i la seva col·lisió,
##      substituint el terra pla.
##
## L'hospital reposa sobre una **plataforma rectangular plana** (`half` =
## mitja amplada i fondària) que cobreix l'edifici i el pàrquing, i la
## plataforma cau cap al terra (0) amb una **rampa cosinus** de `ramp` metres,
## contínua i tangent al terra. Així:
##   - Cap edifici no trepitja el pendent d'un altre (l'església i l'Ajuntament,
##     que abans quedaven enterrats al turó de l'hospital, ara són a pla).
##   - Les carreteres poden seguir el relleu com a pendents suaus, no com a
##     trams plans a diferents alçades.
## Els límits del mapa els amaga el mòdul `raso_perimeter.gd` (boira, faldó i
## vegetació), no pas aquest terreny.

## Grava dels solars, a sobre de la terra del poble.
const YARD_GRAVEL := "gravel043"
const YARD_GRAVEL_TINT := Vector3(0.62, 0.57, 0.48)

## Terra seca i polsosa del poble (capa A) i terra de bosc de fora (capa B, a
## joc amb `forest_floor`, el del faldó llunyà).
const TOWN_LAYER := {
	"folder": "ground080", "tint": Color(0.54, 0.525, 0.485), "scale": 0.42, "normal": 0.75, "roughness": 0.96,
}
const FOREST_LAYER := {
	"folder": "ground054", "tint": Color(0.20, 0.215, 0.125), "gain": 1.5, "scale": 0.4, "roughness": 0.97,
}

const GRID_STEP := 2.0
const EXTENT_X := 96.0
const EXTENT_Z0 := -120.0
const EXTENT_Z1 := 120.0
## Cota del terra de bosc que continua més enllà de la malla de terreny.
const FOREST_EDGE_Y := -0.01

# Plataformes dels edificis: {center, half, height, ramp}.
# `half` és la mitja mida (X, Z) de la zona plana que cobreix l'edifici (amb un
# petit marge), `height` l'alçada de la plataforma i `ramp` els metres de rampa
# cosinus que la connecten amb el terra pla.
const FEATURE_PLATFORMS := [
	# Hospital (60×24) + pàrquing del davant: la plataforma plana inclou el
	# pàrquing sencer perquè la carretera hi acabi enrasada i no arribi mai a la
	# façana de l'edifici. La rampa comença al sud del pàrquing, cap a la plaça.
	{"center": Vector3(-6.0, 0.0, -76.0), "half": Vector2(32.0, 23.0), "height": 0.8, "ramp": 7.0},
	# El motel i la piscina reposen directament sobre el terra pla: abans
	# quedaven damunt d'una plataforma de 0,5 m que els feia semblar flotants.
]

var _w


func _init(world) -> void:
	_w = world


static func height(x: float, z: float) -> float:
	var h := 0.0
	for platform in FEATURE_PLATFORMS:
		h = maxf(h, _platform_height(platform, x, z))
	return h


static func _platform_height(platform: Dictionary, x: float, z: float) -> float:
	var c: Vector3 = platform["center"]
	var half: Vector2 = platform["half"]
	var peak: float = platform["height"]
	var ramp: float = platform["ramp"]
	var d := _rect_distance(x, z, c.x, c.z, half.x, half.y)
	if d >= ramp:
		return 0.0
	if d <= 0.0:
		return peak
	var t := d / ramp
	return peak * (0.5 + 0.5 * cos(t * PI))


## Distància d'un punt al rectangle definit per `half`: 0 si és a dins, i la
## distància euclidiana a la vora més propera si és a fora.
static func _rect_distance(x: float, z: float, cx: float, cz: float, hx: float, hz: float) -> float:
	var dx := absf(x - cx) - hx
	var dz := absf(z - cz) - hz
	if dx <= 0.0 and dz <= 0.0:
		return 0.0
	var ox := maxf(dx, 0.0)
	var oz := maxf(dz, 0.0)
	return sqrt(ox * ox + oz * oz)


static func inside_extent(x: float, z: float) -> bool:
	return absf(x) <= EXTENT_X and z >= EXTENT_Z0 and z <= EXTENT_Z1


## Alçada de la superfície on es recolzen arbres, mates i carretera: dins la
## malla de terreny és `height(x, z)`; fora, la cota del faldó de bosc.
static func ground_y(x: float, z: float) -> float:
	if inside_extent(x, z):
		return height(x, z)
	return FOREST_EDGE_Y


## Material del terra: el comparteixen la malla del poble i el faldó llunyà
## (`raso_perimeter.gd`) perquè no es vegi on acaba l'una i on comença l'altre.
static func material() -> ShaderMaterial:
	return GroundMaterial.make(TOWN_LAYER, FOREST_LAYER, {
		"yard_detail": 1.0, "tint_c": YARD_GRAVEL_TINT,
		"albedo_c": PbrShaderMaterial.load_tex(YARD_GRAVEL, "color"),
		"normal_c": PbrShaderMaterial.load_tex(YARD_GRAVEL, "normal"),
	})


func build(parent: Node3D) -> void:
	var cols := int(roundi(EXTENT_X * 2.0 / GRID_STEP))
	var rows := int(roundi((EXTENT_Z1 - EXTENT_Z0) / GRID_STEP))
	# Una sola superfície: el color de vèrtex barreja la terra seca del poble amb
	# el terra de bosc de la corona exterior, sense cap tall ni graó.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := PackedVector3Array()
	for iz in range(rows):
		var z0 := EXTENT_Z0 + float(iz) * GRID_STEP
		var z1 := z0 + GRID_STEP
		for ix in range(cols):
			var x0 := -EXTENT_X + float(ix) * GRID_STEP
			var x1 := x0 + GRID_STEP
			var v00 := Vector3(x0, height(x0, z0), z0)
			var v10 := Vector3(x1, height(x1, z0), z0)
			var v01 := Vector3(x0, height(x0, z1), z1)
			var v11 := Vector3(x1, height(x1, z1), z1)
			_add_tri(st, faces, v00, v10, v11)
			_add_tri(st, faces, v00, v11, v01)
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, material())

	var mi := MeshInstance3D.new()
	mi.name = "Terreny"
	mi.mesh = mesh
	parent.add_child(mi)

	var body := StaticBody3D.new()
	body.name = "ColisioTerreny"
	parent.add_child(body)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var col := CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)


## Límit entre la sorra del poble i el terra de bosc: una vora ondulada cap
## endins (2-6 m) perquè no quedi una línia recta entre tots dos materials.
static func _inside_town_rect(x: float, z: float) -> bool:
	var wobble := 2.4 * sin(x * 0.085 + z * 0.045) + 1.7 * sin(z * 0.19 - x * 0.11 + 1.7) \
		+ 1.0 * sin((x + z) * 0.29 + 0.6)
	var inset := 3.2 + wobble
	return absf(x) <= 82.0 - inset and z >= -102.0 + inset * 0.6 and z <= 104.0 - inset * 0.6


static func _add_tri(st: SurfaceTool, faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.set_color(Color(1.0 if _inside_town_rect(a.x, a.z) else 0.0, 0.0, 0.0))
	st.add_vertex(a)
	st.set_color(Color(1.0 if _inside_town_rect(b.x, b.z) else 0.0, 0.0, 0.0))
	st.add_vertex(b)
	st.set_color(Color(1.0 if _inside_town_rect(c.x, c.z) else 0.0, 0.0, 0.0))
	st.add_vertex(c)
	faces.append(a)
	faces.append(b)
	faces.append(c)
