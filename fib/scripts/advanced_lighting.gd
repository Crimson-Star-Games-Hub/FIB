class_name AdvancedLighting
extends Node3D
## Il·luminació avançada de la Fase F: GI voxel beguda, feixos de llum amb
## `FogVolume`, projectors (`light_projector`) per als llums focals i suport
## per als presets de qualitat (SSR i calibratge HDR viuen a `GameSettings`).
##
## Cada escena 3D de joc en porta una instància amb la seva `zone`, col·locada
## després del node del món perquè tota la geometria i els llums dels builders
## ja existeixin quan s'executa `_ready()`. Els nodes que crea són:
##   - un `VoxelGI` amb les dades cuites a `assets/lighting/voxel_gi/<zone>.res`
##     (generades amb `tools/bake_voxel_gi.gd`; només interiors estàtics);
##   - un `FogVolume` amb `FogMaterial` per cada feix de llum de `SHAFTS`;
##   - els `SpotLight3D` focals addicionals de `FOCAL_LIGHTS`, amb projector;
##   - els projectors que faltin als `SpotLight3D` que ja ha creat el món.
##
## Els colors surten de `ZonePalette` (Fase E) perquè la il·luminació avançada
## no introdueixi tons nous fora de la paleta de cada zona. Els projectors són
## màscares procedurals de `LightProjectorLibrary` (sense assets externs).

const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")
const PALETTE := preload("res://scripts/zone_palette.gd")
const GI_DIR := "res://assets/lighting/voxel_gi/"
## `FogVolume.shape = 3` correspon a SHAPE_BOX (Godot no exposa les constants
## de l'enum al llenguatge d'scripts en aquesta versió).
const FOG_SHAPE_BOX := 3

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

## Interiors estàtics amb VoxelGI cuit. `subdiv` és l'índex de la propietat de
## Godot (0 = 64, 1 = 128, 2 = 256, 3 = 512): 128 per a sales petites i 64 per
## als volums grans, per mantenir la mida dels `.res` i el cost de render raonables.
static var GI_CONFIG: Dictionary = LocationRegistryScript.table("zone", "gi")

## Projector per defecte de cada zona per als `SpotLight3D` que no en portin cap.
static var ZONE_PROJECTOR: Dictionary = LocationRegistryScript.table("zone", "light_projector")

## Feixos de llum (`FogVolume`). Cada feix va de `from` a `to`; `color` pot ser
## un rol de `ZonePalette` (primary/secondary/accent/light/glow/dark) o un Color.
static var SHAFTS: Dictionary = LocationRegistryScript.table("zone", "light_shafts")

## Llums focals addicionals amb projector. `pos`/`target` posen el focus; si no
## hi ha `target`, apunta cap avall. Els que ja construeixen els mons (església,
## clavegueram, hospital, mansió, llanterna...) reben el projector des del seu
## builder o des de `_apply_projectors()`.
static var FOCAL_LIGHTS: Dictionary = LocationRegistryScript.table("zone", "focal_lights")

@export var zone: String = ""

var _shaft_count := 0
var _focal_count := 0
var _projector_count := 0
var _gi_node: VoxelGI


func _ready() -> void:
	if zone.is_empty():
		return
	add_to_group("advanced_lighting")
	_build()
	set_meta(&"fib_lighting_built", true)


static func gi_data_path(zone_name: String) -> String:
	return GI_DIR + zone_name + ".res"


static func zones() -> Array:
	return ZONE_PROJECTOR.keys()


static func gi_zones() -> Array:
	return GI_CONFIG.keys()


static func shaft_count_for(zone_name: String) -> int:
	return (SHAFTS.get(zone_name, []) as Array).size()


func _build() -> void:
	_build_voxel_gi()
	_build_shafts()
	_build_focal_lights()
	_apply_projectors()


func _build_voxel_gi() -> void:
	if not GI_CONFIG.has(zone):
		return
	var path := gi_data_path(zone)
	if not ResourceLoader.exists(path):
		push_warning("AdvancedLighting: falta la GI cuita de '%s' (%s)" % [zone, path])
		return
	var data := load(path) as VoxelGIData
	if data == null:
		return
	var cfg: Dictionary = GI_CONFIG[zone]
	var vgi := VoxelGI.new()
	vgi.name = "VoxelGI"
	vgi.position = cfg["pos"]
	vgi.size = cfg["size"]
	vgi.subdiv = int(cfg.get("subdiv", 0))
	vgi.data = data
	vgi.set_meta(&"fib_gi_zone", zone)
	add_child(vgi)
	_gi_node = vgi


func _build_shafts() -> void:
	for spec in SHAFTS.get(zone, []):
		var from: Vector3 = spec["from"]
		var to: Vector3 = spec["to"]
		var color := _resolve_color(spec.get("color", "light"))
		var v := make_shaft(self, from, to, float(spec.get("width", 2.0)),
			float(spec.get("density", 0.02)), color, float(spec.get("emission", 0.025)),
			"FogShaft_%d" % _shaft_count)
		if v == null:
			continue
		v.set_meta(&"fib_shaft_zone", zone)
		_shaft_count += 1


func _build_focal_lights() -> void:
	for spec in FOCAL_LIGHTS.get(zone, []):
		var pos: Vector3 = spec["pos"]
		var target: Vector3 = spec.get("target", pos + Vector3.DOWN)
		var dir := target - pos
		if dir.length_squared() < 0.0001:
			continue
		var light := SpotLight3D.new()
		light.name = String(spec.get("name", "FocalLight_%d" % _focal_count))
		var up := Vector3.UP
		if absf(dir.normalized().dot(Vector3.UP)) > 0.95:
			up = Vector3(0.0, 0.0, 1.0)
		light.transform = Transform3D(Basis.looking_at(dir.normalized(), up), pos)
		light.light_color = _resolve_color(spec.get("color", "glow"))
		light.light_energy = float(spec.get("energy", 1.2))
		light.spot_range = float(spec.get("range", 10.0))
		light.spot_angle = float(spec.get("angle", 40.0))
		light.spot_attenuation = float(spec.get("attenuation", 1.2))
		light.spot_angle_attenuation = float(spec.get("angle_attenuation", 1.1))
		light.light_specular = float(spec.get("specular", 0.6))
		light.light_volumetric_fog_energy = float(spec.get("volumetric", 1.2))
		light.shadow_enabled = bool(spec.get("shadow", false))
		if light.shadow_enabled:
			light.shadow_blur = 1.8
			# Als exteriors, de lluny l'ombra del focus no es veu i costa molt.
			if spec.has("shadow_reach"):
				DistrictShadows.limit_light(light, float(spec["shadow_reach"]))
		light.set_meta(&"fib_focal_light", true)
		LIGHT_PROJECTOR.apply(light, StringName(spec.get("projector", ZONE_PROJECTOR.get(zone, &"flashlight"))))
		add_child(light)
		_focal_count += 1


func _apply_projectors() -> void:
	var root := get_parent()
	if root == null:
		return
	var fallback: StringName = StringName(ZONE_PROJECTOR.get(zone, &"flashlight"))
	for node in root.find_children("*", "SpotLight3D", true, false):
		var light := node as SpotLight3D
		if light == null or light.light_projector != null:
			continue
		LIGHT_PROJECTOR.apply(light, _projector_for_light(light, fallback))
		_projector_count += 1


static func _projector_for_light(light: SpotLight3D, fallback: StringName) -> StringName:
	var n := light.name.to_lower()
	if n.contains("flashlight") or n.contains("llanterna"):
		return &"flashlight"
	if n.contains("surgical") or n.contains("quirofan"):
		return &"surgical"
	return fallback


func _resolve_color(source) -> Color:
	if source is Color:
		return source as Color
	return PALETTE.color(zone, String(source))


## Construeix un `FogVolume` en forma de feix entre dos punts. Reutilitzable per
## qualsevol builder que vulgui un feix de llum localitzat.
static func make_shaft(parent: Node3D, from: Vector3, to: Vector3, width: float,
		density: float, color: Color, emission: float = 0.025,
		node_name: String = "FogShaft") -> FogVolume:
	var dir := to - from
	var length := dir.length()
	if length < 0.001 or parent == null:
		return null
	var d := dir / length
	var up := Vector3.UP if absf(d.dot(Vector3.UP)) < 0.95 else Vector3(0.0, 0.0, 1.0)
	var fog := FogVolume.new()
	fog.name = node_name
	fog.shape = FOG_SHAPE_BOX
	fog.size = Vector3(maxf(width, 0.2), maxf(width * 0.85, 0.2), length)
	fog.transform = Transform3D(Basis.looking_at(d, up), (from + to) * 0.5)
	var mat := FogMaterial.new()
	mat.density = maxf(density, 0.001)
	mat.albedo = color
	mat.emission = color * maxf(emission, 0.0)
	mat.edge_fade = 0.55
	mat.height_falloff = 0.0
	fog.material = mat
	fog.set_meta(&"fib_light_shaft", true)
	parent.add_child(fog)
	return fog


func stats() -> Dictionary:
	return {
		"zone": zone,
		"shafts": _shaft_count,
		"focals": _focal_count,
		"projectors_assigned": _projector_count,
		"gi": _gi_node != null,
	}
