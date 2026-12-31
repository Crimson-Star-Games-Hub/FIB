@tool
extends McpTestSuite
## Proves del catàleg de construcció: taules ben formades i totes les peces
## instanciables, amb una mida que càpiga en una habitació.

const MAX_SIDE := 4.5
const MAX_HEIGHT := 3.7
## El que penja del sostre ha de deixar espai a sota.
const MAX_CEILING_DROP := 2.2
const MIN_ENTRIES := 300
## Fondària màxima d'una peça de paret respecte del seu costat llarg.
const MAX_WALL_DEPTH_RATIO := 1.25
const MOUNTS: Array[StringName] = [&"floor", &"wall", &"ceiling"]
const FUNCTIONS: Array[StringName] = [&"", &"bed", &"crafting"]
const MAX_LIGHT_ENERGY := 4.0
const MAX_LIGHT_RANGE := 12.0
## La llum ha de sortir de la peça, no d'un racó de l'habitació.
const LIGHT_MARGIN := 0.35

## Kit -> [taula d'àlies del carregador, carpeta dels GLB].
var _kits := {
	&"raso": [RasoAssets.MODELS, RasoAssets.ROOT],
	&"mansion": [MansionAssets.MODELS, MansionAssets.ROOT],
	&"hospital": [MansionAssets.HOSPITAL_MODELS, MansionAssets.HOSPITAL_ROOT],
	&"church": [MansionAssets.CHURCH_MODELS, MansionAssets.CHURCH_ROOT],
	&"casa": [MansionAssets.CASA_MODELS, MansionAssets.CASA_ROOT],
	&"ajuntament": [MansionAssets.AJUNTAMENT_MODELS, MansionAssets.AJUNTAMENT_ROOT],
	&"platja": [MansionAssets.PLATJA_MODELS, MansionAssets.PLATJA_ROOT],
	&"clavegueram": [BrutalistAssets.CLAVEGUERAM_MODELS, BrutalistAssets.CLAVEGUERAM_ROOT],
	&"bunker": [BrutalistAssets.BUNKER_MODELS, BrutalistAssets.BUNKER_ROOT],
	&"factories": [FactoryAssets.MODELS, FactoryAssets.ROOT],
	&"catacumbes": [CatacumbesAssets.MODELS, CatacumbesAssets.ROOT],
	&"extra": [HeroExtraAssets.MODELS, HeroExtraAssets.ROOT],
	&"ranch": [RanchAssets.MODELS, RanchAssets.ROOT],
	&"camp": [CampAssets.MODELS, CampAssets.ROOT],
}


func suite_name() -> String:
	return "build_catalog"


## Les peces d'estructura les genera `BuildStructures` i tenen la seva suite.
func _is_structure(id: StringName) -> bool:
	return BuildCatalog.entry(id)["kit"] == &"struct"


func _fail_list(problems: PackedStringArray, what: String) -> void:
	assert_eq(problems.size(), 0, "%s: %s" % [what, ", ".join(problems)])


func test_every_category_has_pieces() -> void:
	var known := {}
	for category in BuildCatalog.categories():
		assert_false(known.has(category["id"]), "categoria repetida: %s" % category["id"])
		known[category["id"]] = true
		assert_true(not String(category["label"]).is_empty())
		assert_gt(BuildCatalog.in_category(category["id"]).size(), 0, "buida: %s" % category["id"])
	assert_gt(BuildCatalog.ids().size(), MIN_ENTRIES)


func test_rows_are_valid() -> void:
	var categories := {}
	for category in BuildCatalog.categories():
		categories[category["id"]] = true
	var names := {}
	var rows := 0
	var bad := PackedStringArray()
	for kit in BuildCatalog.Data.KITS:
		rows += (BuildCatalog.Data.KITS[kit] as Array).size()
	for id in BuildCatalog.ids():
		var info := BuildCatalog.entry(id)
		if names.has(info["name"]) or String(info["name"]).is_empty():
			bad.append("%s (nom)" % id)
		names[info["name"]] = true
		if not categories.has(info["category"]):
			bad.append("%s (categoria)" % id)
		if not MOUNTS.has(info["mount"]):
			bad.append("%s (muntatge)" % id)
		if not BuildCosts.RECIPES.has(info["material"]):
			bad.append("%s (material)" % id)
		if not FUNCTIONS.has(info["function"]):
			bad.append("%s (funció)" % id)
		if absi(int(info["front"])) != 1 or float(info["scale"]) <= 0.0:
			bad.append("%s (cara o escala)" % id)
	_fail_list(bad, "fitxes incorrectes")
	assert_eq(rows, BuildCatalog.ids().size(), "hi ha àlies repetits dins d'un kit")


func test_every_kit_is_covered_and_models_exist() -> void:
	var seen := {}
	var bad := PackedStringArray()
	for id in BuildCatalog.ids():
		if _is_structure(id):
			continue
		var info := BuildCatalog.entry(id)
		seen[info["kit"]] = true
		var models: Dictionary = _kits[info["kit"]][0]
		var alias := StringName(info["asset"])
		if not models.has(alias):
			bad.append("%s (àlies)" % id)
		elif not ResourceLoader.exists("%s%s.glb" % [_kits[info["kit"]][1], models[alias]]):
			bad.append("%s (model)" % id)
	_fail_list(bad, "peces sense model")
	for kit in _kits:
		assert_true(seen.has(kit), "cap peça del kit %s" % kit)


func test_pieces_spawn_within_room_size() -> void:
	var bad := PackedStringArray()
	for id in BuildCatalog.ids():
		if _is_structure(id):
			continue
		var shape := BuildShape.of(id)
		var size := shape.aabb.size
		if shape.is_empty() or shape.cells.is_empty():
			bad.append("%s (buida)" % id)
		elif size.x > MAX_SIDE or size.z > MAX_SIDE or size.y > MAX_HEIGHT:
			bad.append("%s %s" % [id, size])
	_fail_list(bad, "peces buides o massa grans")


func test_wall_and_ceiling_pieces_are_sane() -> void:
	var bad := PackedStringArray()
	for id in BuildCatalog.ids():
		var info := BuildCatalog.entry(id)
		if _is_structure(id) or info["mount"] == &"floor":
			continue
		var box := BuildShape.of(id).aabb
		if info["mount"] == &"wall":
			# Penjada d'esquena a la paret: no pot ser molt més fonda que ampla.
			if box.size.z > maxf(box.size.x, box.size.y) * MAX_WALL_DEPTH_RATIO:
				bad.append("%s (massa fonda)" % id)
		elif box.size.y > MAX_CEILING_DROP:
			bad.append("%s (penja massa)" % id)
	_fail_list(bad, "muntatge dubtós")


func test_lights_are_well_formed() -> void:
	var bad := PackedStringArray()
	for id in BuildCatalog.ids():
		var light: Dictionary = BuildCatalog.entry(id)["light"]
		if light.is_empty():
			continue
		if not (light.get("pos") is Vector3 and light.get("color") is Color):
			bad.append("%s (posició o color)" % id)
			continue
		var energy := float(light.get("energy", 0.0))
		var reach := float(light.get("range", 0.0))
		if energy <= 0.0 or energy > MAX_LIGHT_ENERGY or reach <= 0.0 or reach > MAX_LIGHT_RANGE:
			bad.append("%s (energia o abast)" % id)
		if not BuildShape.of(id).aabb.grow(LIGHT_MARGIN).has_point(light["pos"]):
			bad.append("%s (llum fora de la peça)" % id)
	_fail_list(bad, "llums incorrectes")
	for id in BuildCatalog.in_category(&"lights"):
		assert_false((BuildCatalog.entry(id)["light"] as Dictionary).is_empty(), "no fa llum: %s" % id)


func test_functions_and_scale() -> void:
	assert_eq(BuildCatalog.entry(&"extra/crafting_bench")["function"], &"crafting")
	assert_eq(BuildCatalog.entry(&"raso/bed")["function"], &"bed")
	assert_true(BuildCatalog.entry(&"raso/no_existeix").is_empty())
	assert_true(BuildCatalog.spawn(&"raso/no_existeix", null) == null)
	# L'escala de la taula s'aplica al model i, per tant, a la forma.
	var holder := track(Node3D.new()) as Node3D
	var full := MansionAssets.local_aabb(MansionAssets.spawn(holder, "chandelier", Vector3.ZERO))
	var scaled := BuildShape.of(&"mansion/chandelier").aabb
	var factor := float(BuildCatalog.entry(&"mansion/chandelier")["scale"])
	assert_true(factor < 1.0)
	assert_true(absf(scaled.size.y - full.size.y * factor) < 0.02, "escala %s de %s" % [scaled, full])
