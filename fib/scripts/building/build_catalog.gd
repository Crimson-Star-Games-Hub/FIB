class_name BuildCatalog
extends RefCounted
## Catàleg de tot el que es pot construir. Cada peça és un model que ja existeix
## en algun kit del joc (`RasoAssets`, `MansionAssets`, `BrutalistAssets`...) o
## una peça d'estructura de `BuildStructures`. Les taules són a
## `build_catalog_data.gd` i companyia; aquí només hi ha les consultes i la instanciació.
##
## L'identificador d'una peça és `kit/àlies`, per exemple `raso/sofa`.

const Data := preload("res://scripts/building/build_catalog_data.gd")

## On es pot posar una peça.
const MOUNT_FLOOR := &"floor"
const MOUNT_WALL := &"wall"
const MOUNT_CEILING := &"ceiling"

static var _entries: Dictionary = {}
static var _order: Array[StringName] = []


## Categories en ordre de presentació: [{"id": StringName, "label": String}].
static func categories() -> Array:
	return Data.CATEGORIES


static func ids() -> Array[StringName]:
	_load()
	return _order


static func has(id: StringName) -> bool:
	_load()
	return _entries.has(id)


## Fitxa d'una peça ({} si no existeix): `id`, `kit`, `asset`, `name`,
## `category`, `mount`, `material`, `light`, `function`, `front` i `scale`.
static func entry(id: StringName) -> Dictionary:
	_load()
	return _entries.get(id, {})


static func in_category(category: StringName) -> Array[StringName]:
	_load()
	var out: Array[StringName] = []
	for id in _order:
		if _entries[id]["category"] == category:
			out.append(id)
	return out


static func _load() -> void:
	if not _entries.is_empty():
		return
	for kit in Data.KITS:
		for row in Data.KITS[kit]:
			var opts: Dictionary = row[5] if row.size() > 5 else {}
			var id := StringName("%s/%s" % [kit, row[0]])
			_entries[id] = {
				"id": id, "kit": StringName(kit), "asset": String(row[0]), "name": String(row[1]),
				"category": StringName(row[2]), "mount": StringName(row[3]),
				"material": StringName(row[4]), "light": opts.get("light", {}),
				"function": StringName(opts.get("function", &"")), "front": int(opts.get("front", 1)),
				"scale": float(opts.get("scale", 1.0)),
			}
			_order.append(id)


## Instancia el model a l'origen de `parent` amb els materials del seu kit.
static func spawn(id: StringName, parent: Node, collide := false) -> Node3D:
	var info := entry(id)
	if info.is_empty():
		return null
	var asset: String = info["asset"]
	if info["kit"] == &"struct":
		return BuildStructures.spawn(parent, asset, collide)
	var loader := _loader(info["kit"])
	if not loader.is_valid():
		return null
	return loader.call(parent, asset, Vector3.ZERO, 0.0, info["scale"], collide) as Node3D


## Funció que instancia les peces d'un kit; totes tenen la mateixa signatura:
## (pare, àlies, posició, gir, escala, col·lisió).
static func _loader(kit: StringName) -> Callable:
	match kit:
		&"raso":
			return RasoAssets.spawn
		&"mansion":
			return MansionAssets.spawn
		&"hospital":
			return MansionAssets.spawn_hospital
		&"church":
			return MansionAssets.spawn_church
		&"casa":
			return MansionAssets.spawn_casa
		&"ajuntament":
			return MansionAssets.spawn_ajuntament
		&"platja":
			return MansionAssets.spawn_platja
		&"clavegueram":
			return BrutalistAssets.spawn_clavegueram
		&"bunker":
			return BrutalistAssets.spawn_bunker
		&"factories":
			return FactoryAssets.spawn
		&"catacumbes":
			return CatacumbesAssets.spawn
		&"extra":
			return HeroExtraAssets.spawn
		&"ranch":
			return RanchAssets.spawn
		&"camp":
			return CampAssets.spawn
	return Callable()
