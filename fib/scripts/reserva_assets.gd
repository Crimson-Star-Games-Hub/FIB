class_name ReservaAssets
extends RefCounted
const AMBIENT_FX := preload("res://scripts/ambient_fx.gd")
## Carregador del kit de reserva (`assets/models/reserva/`): peces fetes per
## avançat que encara no són a cap escena. El catàleg surt de les fitxes que
## escriu `reserva_source/build_reserva.py`. Guia: «Assets de reserva.md».
##
##   ReservaAssets.spawn(self, "RV_VanDelivery", Vector3(4, 0, 2), 90.0, 1.0, true)
##   ReservaAssets.make("RV_CarCompact", {"MAT_RvCarCream": "MAT_RvCarSky"})   # un altre color

const ROOT := "res://assets/models/reserva/"
const SHEETS := ROOT + "cataleg/"

static var _catalog: Dictionary = {}
static var _scenes: Dictionary = {}


## Nom de la peça -> {familia, descripcio, muntatge, etiquetes, mida, triangles}.
static func catalog() -> Dictionary:
	if _catalog.is_empty():
		for file in ResourceLoader.list_directory(SHEETS):
			if file.ends_with(".json"):
				_catalog.merge((load(SHEETS + file) as JSON).data)
	return _catalog


static func families() -> PackedStringArray:
	var out := PackedStringArray()
	for sheet: Dictionary in catalog().values():
		if not out.has(sheet.familia):
			out.append(sheet.familia)
	out.sort()
	return out


## Peces d'una família o amb una etiqueta («bar», «hospital», «exterior»...).
static func find(word: String) -> PackedStringArray:
	var out := PackedStringArray()
	for id: String in catalog():
		var sheet: Dictionary = catalog()[id]
		if sheet.familia == word or (sheet.etiquetes as Array).has(word):
			out.append(id)
	return out


static func path_for(id: String) -> String:
	return "%s%s/%s.glb" % [ROOT, (catalog().get(id, {}) as Dictionary).get("familia", ""), id]


## Crea la peça amb els seus materials. `swap` canvia materials pel nom, per fer variants.
static func make(id: String, swap: Dictionary = {}) -> Node3D:
	if not _scenes.has(id):
		if not ResourceLoader.exists(path_for(id)):
			push_warning("ReservaAssets: falta el model %s" % id)
			return null
		_scenes[id] = load(path_for(id))
	var inst := (_scenes[id] as PackedScene).instantiate() as Node3D
	inst.name = id
	apply_materials(inst, swap)
	AnimatedScreens.attach(inst)
	return inst


## Com `RasoAssets.spawn`: l'origen és la base (o el punt de muntatge a paret i sostre).
static func spawn(parent: Node, id: String, pos: Vector3, yaw_deg: float = 0.0,
		scale_f: float = 1.0, collide: bool = false, swap: Dictionary = {}) -> Node3D:
	var inst := make(id, swap)
	if inst == null:
		return null
	var wrapper := Node3D.new()
	wrapper.name = "Reserva_" + id
	parent.add_child(wrapper)
	wrapper.position = pos
	wrapper.rotation_degrees.y = yaw_deg
	wrapper.scale = Vector3.ONE * scale_f
	wrapper.add_child(inst)
	wrapper.set_meta(&"fib_asset", true)
	if collide:
		PropCollision.add_for_prop(wrapper, MansionAssets.local_aabb(inst), id)
	AMBIENT_FX.attach_piece(wrapper, id)
	return wrapper


static func apply_materials(node: Node, swap: Dictionary = {}) -> void:
	var mi := node as MeshInstance3D
	if mi != null and mi.mesh != null:
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			if src != null:
				var mat_name := String(src.resource_name)
				var mat := ReservaMaterialLibrary.get_material(String(swap.get(mat_name, mat_name)))
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		apply_materials(child, swap)
