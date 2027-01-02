class_name CityKit
extends RefCounted
const AMBIENT_FX := preload("res://scripts/ambient_fx.gd")
## Carregador del **Kit Ciudad** (`assets/models/ciudad_kit/`): edificis, ruïnes,
## mòduls, mobiliari urbà, vehicles i infraestructura d'exterior.
##
## Cada peça porta al catàleg les mides, les col·lisions i els ancoratges que ha
## declarat el seu generador de Blender (`assets/models/ciudad_kit_source/`): aquí no
## s'escriu cap taula per peça.
##
##   CityKit.spawn(root, "KC_CasaBalcones", Vector3(4, 0, -12), 90.0)
##   CityKit.paint(casa, {"MAT_KcWall": "MAT_KcStuccoRose"})
##   for door in CityKit.anchors("KC_CasaBalcones", "door"): ...

## Kits que hi ha: prefix de les peces -> carpeta i mòduls del catàleg. Els de facció
## (`CDE_`, `HOR_`, `TEC_`, `SCO_`) es posen a sobre de qualsevol ciutat.
const KITS := {
	"KC_": {"root": "res://assets/models/ciudad_kit/", "modules": MODULES},
	"CDE_": {"root": "res://assets/models/ciutats/cde/", "modules": [
		"cde_aigua", "cde_carrer", "cde_energia", "cde_guerra", "cde_obra", "cde_poder", "cde_vehicles", "cde_vivenda"]},
	"HOR_": {"root": "res://assets/models/ciutats/hor/", "modules": [
		"hor_campamento", "hor_matadores", "hor_obra", "hor_purgatorio", "hor_trofeus", "hor_vehiculos"]},
	"TEC_": {"root": "res://assets/models/ciutats/tec/", "modules": [
		"tec_barri", "tec_ciencia", "tec_maquines", "tec_obra", "tec_transport"]},
	"SCO_": {"root": "res://assets/models/ciutats/sco/", "modules": [
		"sco_carrer", "sco_comerc"]},
	"GRX_": {"root": "res://assets/models/ciutats/grx/", "modules": [
		"grx_albaicin", "grx_carlesv", "grx_consell", "grx_coves", "grx_fites", "grx_fites2", "grx_muralla", "grx_palau"]},
	"VLC_": {"root": "res://assets/models/ciutats/vlc/", "modules": [
		"vlc_aigua", "vlc_cabanyal", "vlc_fites", "vlc_fites2", "vlc_marques", "vlc_port", "vlc_ruina", "vlc_vaixell"]},
	"MZ_": {"root": "res://assets/models/ciutats/mz/", "modules": [
		"mz_barri", "mz_fites", "mz_granvia", "mz_metro", "mz_ruina", "mz_salvatge", "mz_torres", "mz_ventas", "mz_zonacero"]},
	"ZGZ_": {"root": "res://assets/models/ciutats/zgz/", "modules": [
		"zgz_ciutat", "zgz_civic", "zgz_fites", "zgz_interior", "zgz_pati", "zgz_pilar", "zgz_poligon", "zgz_riba", "zgz_riu", "zgz_ruina"]},
	"BCN_": {"root": "res://assets/models/ciutats/bcn/", "modules": [
		"bcn_arbrat", "bcn_carrer", "bcn_eixample", "bcn_escates", "bcn_fites", "bcn_fites2", "bcn_illa", "bcn_interior",
		"bcn_metro", "bcn_modernisme", "bcn_patis", "bcn_port", "bcn_portals", "bcn_ruina", "bcn_vella"]},
	# Hospital Universitari de Terrassa (generador a `hospital_universitari_source/`)
	"HUT_": {"root": "res://assets/models/hospital_universitari/", "modules": ["hut_edifici", "hut_ruina", "hut_retols", "hut_equipament"]},
	# Hospital genèric, sense cap nom escrit: per a qualsevol hospital inventat (mateix generador)
	"HOS_": {"root": "res://assets/models/hospital_generic/", "modules": ["hos_edifici"]},
}
const MODULES: Array[String] = [
	"kit_arrabal", "kit_arrabal_mercado", "kit_calle", "kit_calle2", "kit_carretera", "kit_casco",
	"kit_casco_monumentos", "kit_casco_ruinas", "kit_ensanche", "kit_ensanche_obra", "kit_ensanche_publico",
	"kit_estacion", "kit_estacion2", "kit_militar", "kit_modulos", "kit_natura", "kit_rural",
	"kit_rural_murs", "kit_trenes", "kit_vehiculos", "kit_vehiculos2", "kit_via",
]
const GROUPS: Array[String] = ["edifici", "ruina", "modul", "carrer", "vehicle", "infra", "natura", "interior"]
const STYLES: Array[String] = ["casco", "ensanche", "estacion", "arrabal", "rural", "militar", "comu",
	"cde", "horda", "tecnat", "sindicat", "granada", "valencia", "madrid", "zaragoza", "barcelona", "terrassa"]

## Combinacions de color per repetir un edifici sense que es noti: [paret, fusteria, pintura, tela].
const PALETTES: Array[Array] = [
	["StuccoOchre", "MAT_JoineryGreen", "MetalGreen", "TarpBlue"],
	["Whitewash", "MAT_JoineryBlue", "MetalBlue", "ClothRed"],
	["StuccoRose", "MAT_JoineryBrown", "MetalRed", "ClothWhite"],
	["StuccoCream", "MAT_JoineryGreen", "MetalOchre", "TarpGreen"],
	["StuccoBlue", "MAT_JoineryBrown", "MetalCream", "TarpOrange"],
	["StuccoGrey", "MAT_JoineryBlue", "MetalGrey", "TarpGrey"],
	["StuccoRed", "MAT_JoineryGreen", "MetalBlack", "ClothWhite"],
	["StuccoGreen", "MAT_JoineryBrown", "MetalYellow", "TarpBlue"],
]

static var _catalog: Dictionary = {}
static var _scene_cache: Dictionary = {}


## Fitxes de totes les peces: nom -> {title, group, style, tris, min, size, solids, anchors}.
static func catalog() -> Dictionary:
	if _catalog.is_empty():
		for kit: Dictionary in KITS.values():
			for module: String in kit["modules"]:
				var json := load(String(kit["root"]) + "catalog/%s.json" % module) as JSON
				if json == null:
					push_warning("CityKit: falta el catàleg %s" % module)
					continue
				_catalog.merge(json.data)
	return _catalog


## Noms de les peces d'un grup i d'un estil (buit = tots).
static func names(group := "", style := "") -> Array[String]:
	var out: Array[String] = []
	for key in catalog():
		var spec: Dictionary = catalog()[key]
		if (group == "" or spec["group"] == group) and (style == "" or spec["style"] == style):
			out.append(key)
	return out


static func path_for(asset: String) -> String:
	var kit: Dictionary = KITS.get(asset.get_slice("_", 0) + "_", {})
	return String(kit.get("root", "")) + asset + ".glb"


## Caixa que ocupa la peça, amb l'origen al seu punt de muntatge.
static func bounds(asset: String) -> AABB:
	var spec: Dictionary = catalog().get(asset, {})
	if spec.is_empty():
		return AABB()
	return AABB(_vec(spec["min"], 0), _vec(spec["size"], 0))


## Punts útils de la peça: [{kind, position, yaw, width, height}].
static func anchors(asset: String, kind := "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw in catalog().get(asset, {}).get("anchors", []):
		if kind == "" or raw[0] == kind:
			out.append({"kind": raw[0], "position": _vec(raw, 1), "yaw": float(raw[4]),
				"width": float(raw[5]), "height": float(raw[6])})
	return out


## Crea el model amb els seus materials, sense afegir-lo a cap node.
static func make(asset: String) -> Node3D:
	if not _scene_cache.has(asset):
		if not ResourceLoader.exists(path_for(asset)):
			push_warning("CityKit: falta el model %s" % asset)
			return null
		_scene_cache[asset] = load(path_for(asset))
	var inst := (_scene_cache[asset] as PackedScene).instantiate() as Node3D
	apply_materials(inst)
	return inst


## Instancia una peça a `pos`. Amb `collide` hi posa les col·lisions del catàleg.
static func spawn(parent: Node, asset: String, pos: Vector3, yaw_deg := 0.0,
		collide := true, node_name := "") -> Node3D:
	var inst := make(asset)
	if inst == null:
		return null
	var wrapper := Node3D.new()
	wrapper.name = node_name if node_name != "" else asset
	parent.add_child(wrapper)
	wrapper.position = pos
	wrapper.rotation_degrees.y = yaw_deg
	wrapper.add_child(inst)
	wrapper.set_meta(&"fib_asset", true)
	if collide:
		add_solids(wrapper, asset)
	var llum := anchors(asset, "light")
	var fum := anchors(asset, "smoke")
	AMBIENT_FX.attach_piece(wrapper, asset, true, Vector3.INF,
		llum[0]["position"] if not llum.is_empty() else Vector3.INF,
		fum[0]["position"] if not fum.is_empty() else Vector3.INF)
	return wrapper


## Un sol cos estàtic amb totes les caixes de la peça.
static func add_solids(node: Node3D, asset: String) -> StaticBody3D:
	var boxes: Array = catalog().get(asset, {}).get("solids", [])
	if boxes.is_empty():
		return null
	var body := StaticBody3D.new()
	body.name = "Collision"
	node.add_child(body)
	for raw in boxes:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = _vec(raw, 3)
		shape.shape = box
		shape.position = _vec(raw, 0)
		shape.rotation_degrees.y = float(raw[6])
		body.add_child(shape)
	return body


## Canvia materials pel nom que porten al model: {"MAT_KcWall": "MAT_KcStuccoRose"}.
## Si la superfície ja onejava (l'ha animada `AmbientFx` en néixer), el drap
## nou hereta el mateix vent: pintar una bandera no la pot deixar quieta.
static func paint(node: Node, swaps: Dictionary) -> void:
	for raw in node.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var src := mi.mesh.surface_get_material(i)
			if src != null and swaps.has(src.resource_name):
				var fresh := CityMaterialLibrary.get_material(String(swaps[src.resource_name]))
				mi.set_surface_override_material(i, _keep_sway(mi.get_active_material(i), fresh))


static func _keep_sway(worn: Material, fresh: Material) -> Material:
	if not (worn is ShaderMaterial and fresh is ShaderMaterial):
		return fresh
	var w := worn as ShaderMaterial
	var strength = w.get_shader_parameter("sway_strength")
	if strength == null or float(strength) <= 0.0001:
		return fresh
	return PbrShaderMaterial.variant(fresh as ShaderMaterial, {
		"sway_mode": w.get_shader_parameter("sway_mode"),
		"sway_strength": w.get_shader_parameter("sway_strength"),
		"sway_speed": w.get_shader_parameter("sway_speed"),
		"sway_length": w.get_shader_parameter("sway_length"),
		"sway_flutter": w.get_shader_parameter("sway_flutter"),
		"sway_anchor_y": w.get_shader_parameter("sway_anchor_y")})


## Pinta la peça amb una de les combinacions de `PALETTES`.
static func vary(node: Node, palette: int) -> void:
	var row: Array = PALETTES[wrapi(palette, 0, PALETTES.size())]
	paint(node, {"MAT_KcWall": CityMaterialLibrary.PREFIX + row[0], "MAT_KcJoinery": row[1],
		"MAT_KcPaint": CityMaterialLibrary.PREFIX + row[2], "MAT_KcCloth": CityMaterialLibrary.PREFIX + row[3]})


static func apply_materials(node: Node) -> void:
	for raw in node.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		for i in range(mi.mesh.get_surface_count()):
			var src := mi.mesh.surface_get_material(i)
			if src != null and src.resource_name != "":
				mi.set_surface_override_material(i, CityMaterialLibrary.get_material(src.resource_name))


static func _vec(raw: Array, at: int) -> Vector3:
	return Vector3(float(raw[at]), float(raw[at + 1]), float(raw[at + 2]))
