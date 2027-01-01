extends RefCounted
## Terres, aigua i col·lisions de les maquetes. El fa servir `maqueta_world.gd`.

const SEA_SHADER := preload("res://shaders/sea_water.gdshader")
## Aigua d'albufera: verda, gairebé quieta i sota un cel de dia (el shader ve d'una posta de sol).
const LAGOON := {
	"deep_color": Color(0.035, 0.060, 0.050), "shallow_color": Color(0.115, 0.150, 0.105),
	"scatter_color": Color(0.070, 0.110, 0.075), "sky_color": Color(0.36, 0.43, 0.46),
	"foam_color": Color(0.50, 0.52, 0.46), "wave_amp": 0.02, "wave_speed": 0.3, "normal_strength": 1.8,
	"roughness_v": 0.12, "absorption": 3.2, "caustic_strength": 0.08,
}
const TERRENY := preload("res://scripts/ciutats/maqueta_terreny.gd")
## Llosa de dalt de cada terra: gruix i vol sobre els costats, perquè no comparteixin pla.
const CAP := 0.08
const LIP := 0.05
## Per sota d'aquest gruix no cal costat: una sola llosa.
const THIN := 0.12

var world: Node3D
## Relleu de la ciutat (o null) i files d'`AIGUA` de la taula.
var relleu: CiutatRelleu
var aigues: Array = []
var night_lights: Array[Dictionary] = []
## Compartits per totes les ciutats: generar les textures de soroll de nou aturava el joc uns 80 ms.
static var _sea: ShaderMaterial


func _init(owner: Node3D) -> void:
	world = owner


## [x0, x1, z0, z1, dalt, material, baix, material_costats, "pla"?]: bloc macís amb la llosa a dalt.
func terra(row: Array) -> void:
	if relleu != null and not (row.size() > 8 and row[8] == "pla") and TERRENY.cal(self, row):
		TERRENY.terra(self, row)
		return
	var size := Vector3(row[1] - row[0], row[4] - row[6], row[3] - row[2])
	var center := Vector3((row[0] + row[1]) * 0.5, 0.0, (row[2] + row[3]) * 0.5)
	var thin := size.y <= THIN
	var top := Vector3(size.x, size.y if thin else CAP, size.z)
	if not thin:
		top += Vector3(LIP, 0.0, LIP) * 2.0
		_box(Vector3(size.x, size.y - CAP, size.z), center + Vector3.UP * (row[6] + (size.y - CAP) * 0.5), row[7], "Costats")
	_box(top, center + Vector3.UP * (row[4] - top.y * 0.5), row[5], "Terra")
	add_collision_box(world, size, center + Vector3.UP * (row[6] + size.y * 0.5), 0.0, "TerraCol")


## Si aquest lloc es pot tocar: col·lisió dels terres i aigua on es neda (al districte veí, no).
func terreny_toca() -> bool:
	return true


## [quantes, dx, dy, dz, fila de `terra`]: el mateix bloc repetit a passos iguals.
func filera(row: Array) -> void:
	for i in int(row[0]):
		var t: Array = (row[4] as Array).duplicate()
		for k: Array in [[0, row[1]], [1, row[1]], [2, row[3]], [3, row[3]], [4, row[2]], [6, row[2]]]:
			t[k[0]] += float(k[1]) * i
		terra(t)


## [x0, x1, z0, z1, y, material]: làmina sense col·lisió. "mar" fa servir l'aigua amb onades.
func aigua(row: Array) -> void:
	var mi := lamina(Rect2(row[0], row[2], row[1] - row[0], row[3] - row[2]), row[4], "", "Aigua")
	mi.material_override = _sea_material() if row[5] == "mar" else CityMaterialLibrary.get_material(row[5])
	mi.set_meta(&"static_batcher_keep", true)
	if terreny_toca() and row[5] == "mar":
		WaterLevel.add(world, Rect2(row[0], row[2], row[1] - row[0], row[3] - row[2]), row[4])


func lamina(area: Rect2, y: float, material: String, node_name: String) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = area.size
	mesh.subdivide_width = clampi(int(area.size.x / 4.0), 0, 60)
	mesh.subdivide_depth = clampi(int(area.size.y / 4.0), 0, 60)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = Vector3(area.get_center().x, y, area.get_center().y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if material != "":
		mi.material_override = CityMaterialLibrary.get_material(material)
	world.add_child(mi)
	return mi


func add_collision_box(parent: Node3D, size: Vector3, pos: Vector3, yaw := 0.0, node_name := "Col") -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	body.rotation.y = yaw
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)
	return body


## Material de muntanya llunyana: sense boira de l'escena, que se la menjaria.
func _box(size: Vector3, pos: Vector3, material: String, node_name: String) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = CityMaterialLibrary.get_material(material)
	world.add_child(mi)


func _sea_material() -> ShaderMaterial:
	if _sea == null:
		_sea = ShaderMaterial.new()
		_sea.shader = SEA_SHADER
		_sea.resource_name = "SeaWater"
		var noise := FastNoiseLite.new()
		noise.seed = 77
		noise.frequency = 0.022
		var ripple := NoiseTexture2D.new()
		ripple.seamless = true
		ripple.as_normal_map = true
		ripple.bump_strength = 6.0
		ripple.noise = noise
		_sea.set_shader_parameter("ripple_tex", ripple)
		for key: String in LAGOON:
			_sea.set_shader_parameter(key, LAGOON[key])
	return _sea
