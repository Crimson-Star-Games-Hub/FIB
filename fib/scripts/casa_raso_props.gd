extends Node3D
## Mobiliari Brutalista/Racionalista de l'**interior reutilitzable de les cases
## de El Raso**, fet a Blender (`assets/models/casa_brutalist/`).
##
## Substitueix el pack PSX `PSX modular house interior pack`: cada peça surt de
## `MansionAssets.spawn_casa()` amb materials PBR reals, escala en metres i
## origen a la base o a la paret. La casa base és la mateixa per a tots els
## veïns; cada propietari afegeix els mobles del seu token de `decor` i té els
## seus contenidors de botí amb un `persistent_id` propi.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")

const WALL_W := CasaRasoLayout.X0 + CasaRasoLayout.WALL_T * 0.5
const WALL_E := CasaRasoLayout.X1 - CasaRasoLayout.WALL_T * 0.5
const WALL_N := CasaRasoLayout.Z0 + CasaRasoLayout.WALL_T * 0.5
const WALL_S := CasaRasoLayout.Z1 - CasaRasoLayout.WALL_T * 0.5

const TABLE_TOP := 0.755
const SIDEBOARD_TOP := 0.7675
const KITCHEN_TOP := 0.88
const NIGHTSTAND_TOP := 0.55

var _house_id: StringName = &""


func _ready() -> void:
	_house_id = _active_house_id()
	_build_base_furniture()
	_build_owner_decor()
	_build_loot()


func _active_house_id() -> StringName:
	var gs := get_node_or_null("/root/GameState")
	if gs != null:
		var id: StringName = gs.get("current_house")
		if HouseRegistry.has_house(id):
			return id
	return HouseRegistry.default_id()


func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, collide := false,
		scale_f := 1.0, parent: Node = null) -> Node3D:
	return MANSION_ASSETS.spawn_casa(parent if parent != null else self, asset,
		pos, yaw_deg, scale_f, collide)


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	add_child(node)
	return node


# ============================================================================
#  Mobiliari comú
# ============================================================================

func _build_base_furniture() -> void:
	# Variants gastades o brutes segons el perfil de desgast de la casa.
	var wear := CasaRasoWear.profile(_house_id)
	var table_asset := "table_worn" if bool(wear.get("table_worn", false)) else "table"
	var stove_asset := "stove_dirty" if bool(wear.get("stove_dirty", false)) else "kitchen_stove"
	var sofa_asset := "sofa_worn" if bool(wear.get("sofa_worn", false)) else "sofa"
	var base_asset := "kitchen_base_worn" if bool(wear.get("base_worn", false)) else "kitchen_base"
	# --- Rebedor ---
	var hallway := _group("Rebedor")
	_hero("doormat", CasaRasoLayout.DOORMAT_POS, 0.0, false, 1.0, hallway)
	_hero("mirror", Vector3(WALL_E - 0.004, 1.55, 4.0), -90.0, false, 1.0, hallway)

	# --- Menjador ---
	var living := _group("Menjador")
	_hero(table_asset, CasaRasoLayout.TABLE_POS, 90.0, true, 1.0, living)
	_hero("chair", Vector3(-3.65, 0.0, 1.38), 0.0, true, 1.0, living)
	_hero("chair", Vector3(-3.65, 0.0, 3.82), 180.0, true, 1.0, living)
	_hero("chair", Vector3(-2.30, 0.0, 2.6), -90.0, true, 1.0, living)
	_hero("chair", Vector3(-5.00, 0.0, 2.6), 90.0, true, 1.0, living)
	_hero("rug", CasaRasoLayout.RUG_POS, 90.0, false, 1.0, living)
	_hero("cup", Vector3(-3.55, TABLE_TOP, 2.25), 25.0, false, 1.0, living)
	_hero("bottle", Vector3(-3.45, TABLE_TOP, 2.95), -15.0, false, 1.0, living)
	# Sofà, taula de centre i catifa petita de la zona de estar.
	_hero(sofa_asset, CasaRasoLayout.COUCH_POS, 90.0, true, 1.0, living)
	_hero("coffee_table", Vector3(-5.15, 0.0, 1.55), 90.0, true, 1.0, living)
	# Aparador amb ràdio i llum de taula a la paret nord.
	_hero("sideboard", Vector3(-3.9, 0.0, -5.82), 0.0, true, 1.0, living)
	_hero("radio", Vector3(-4.35, SIDEBOARD_TOP, -5.80), 0.0, false, 1.0, living)
	_hero("table_lamp", Vector3(-3.32, SIDEBOARD_TOP, -5.80), 0.0, false, 1.0, living)
	_hero("painting_c", Vector3(-4.0, 1.98, WALL_S - 0.004), 180.0, false, 1.0, living)
	_hero("wall_shelf", Vector3(-5.6, 1.85, WALL_N + 0.004), 0.0, false, 1.0, living)

	# --- Cuina ---
	var kitchen := _group("Cuina")
	var has_fridge := HouseRegistry.has_decor(_house_id, "fridge")
	var fridge_z := -5.30
	if has_fridge:
		var fridge_asset := "fridge_broken" if bool(wear.get("fridge_broken", false)) else "fridge"
		_hero(fridge_asset, Vector3(WALL_W + 0.36, 0.0, fridge_z), 90.0, true, 1.0, kitchen)
	var module_x := WALL_W + 0.33
	var cursor_z := -5.12 if has_fridge else WALL_N + 0.45
	# Cuina econòmica, pica i dos mòduls baixos seguits contra la paret oest.
	var stove_z := cursor_z + 0.31
	_hero(stove_asset, Vector3(module_x, 0.0, stove_z), 90.0, true, 1.0, kitchen)
	cursor_z += 0.62
	var sink_z := cursor_z + 0.62
	_hero("kitchen_sink", Vector3(module_x, 0.0, sink_z), 90.0, true, 1.0, kitchen)
	cursor_z += 1.24
	var base1_z := cursor_z + 0.62
	_hero(base_asset, Vector3(module_x, 0.0, base1_z), 90.0, true, 1.0, kitchen)
	cursor_z += 1.24
	var base2_z := cursor_z + 0.62
	_hero("kitchen_base", Vector3(module_x, 0.0, base2_z), 90.0, true, 1.0, kitchen)
	# Armaris alts sobre la pica i el primer mòdul.
	_hero("wall_cabinet", Vector3(WALL_W + 0.004, 1.48, sink_z), 90.0, false, 1.0, kitchen)
	_hero("wall_cabinet", Vector3(WALL_W + 0.004, 1.48, base1_z), 90.0, false, 1.0, kitchen)
	# Olla als fogons, paella al taulell i tassa vora la pica.
	_hero("pot", Vector3(module_x, 0.952, stove_z + 0.15), 25.0, false, 1.0, kitchen)
	_hero("pan", Vector3(module_x + 0.02, KITCHEN_TOP, base1_z), 75.0, false, 1.0, kitchen)
	_hero("cup", Vector3(module_x + 0.10, KITCHEN_TOP, sink_z + 0.35), 20.0, false, 1.0, kitchen)

	# --- Habitació ---
	var bedroom := _group("Habitacio")
	_hero("bed", CasaRasoLayout.BED_POS, 0.0, true, 1.0, bedroom)
	_hero("nightstand", Vector3(4.98, 0.0, -5.80), 0.0, true, 1.0, bedroom)
	_hero("table_lamp", Vector3(4.98, NIGHTSTAND_TOP, -5.80), 0.0, false, 1.0, bedroom)
	_hero("rug", Vector3(4.35, 0.0, -2.55), 0.0, false, 0.55, bedroom)


# ============================================================================
#  Detalls propis de cada propietari
# ============================================================================

func _build_owner_decor() -> void:
	var decor := _group("Decoracio")
	if HouseRegistry.has_decor(_house_id, "couch"):
		_hero("armchair", Vector3(-5.8, 0.0, 4.4), 125.0, true, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "plant"):
		_hero("plant", Vector3(6.35, 0.0, 4.6), 15.0, true, 1.0, decor)
		_hero("plant", Vector3(-6.45, 0.0, 3.35), -25.0, false, 0.8, decor)
	if HouseRegistry.has_decor(_house_id, "paintings"):
		_hero("painting_a", Vector3(-4.0, 2.10, WALL_N + 0.004), 0.0, false, 1.0, decor)
		_hero("painting_b", Vector3(-2.0, 2.15, WALL_N + 0.004), 0.0, false, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "clock"):
		_hero("clock", Vector3(2.8, 2.65, WALL_N + 0.004), 0.0, false, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "books"):
		_hero("shelf", Vector3(1.55, 0.0, -5.91), 0.0, true, 1.0, decor)
		_hero("books", Vector3(-3.92, SIDEBOARD_TOP, -5.82), 15.0, false, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "basketball"):
		_hero("basketball", Vector3(3.2, 0.0, 4.55), 0.0, false, 1.0, decor)
		_hero("basket_hoop", Vector3(3.7, 2.45, WALL_S - 0.004), 180.0, false, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "tools"):
		_hero("toolbox", Vector3(5.45, 0.0, 4.15), -22.0, false, 1.0, decor)
		_hero("tools", Vector3(4.75, 0.0, 4.35), 25.0, false, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "boxes"):
		_hero("cardboard_box", Vector3(-6.35, 0.0, 4.45), 12.0, false, 1.0, decor)
		_hero("cardboard_box", Vector3(-6.35, 0.0, 5.12), -8.0, false, 0.9, decor)
	if HouseRegistry.has_decor(_house_id, "bottle"):
		_hero("bottle", Vector3(-0.65, 0.0, 0.35), 20.0, false, 1.0, decor)
		_hero("bottle", Vector3(-0.42, 0.0, 0.12), -35.0, false, 1.0, decor)
	if HouseRegistry.has_decor(_house_id, "net"):
		_hero("bucket", Vector3(-5.15, 0.0, 4.75), 20.0, false, 1.0, decor)
		_hero("bucket", Vector3(-4.65, 0.0, 5.05), -25.0, false, 1.0, decor)
		_hero("fish_net", Vector3(-5.25, 0.0, 4.05), 15.0, false, 1.0, decor)
	# Brutícia i peces trencades del perfil de desgast de la casa.
	if CasaRasoWear.flag(_house_id, "chair_broken"):
		_hero("chair_broken", Vector3(2.2, 0.0, 3.75), 25.0, false, 1.0, decor)


# ============================================================================
#  Botí
# ============================================================================

func _build_loot() -> void:
	var loot := _group("Boti")
	# Armari de l'habitació: és el moble on el propietari guarda el que té.
	# La malla Brutalista és la pròpia de Blender i el contenidor només en
	# conserva la interacció, la detecció i el botí persistent.
	_hero("wardrobe", CasaRasoLayout.WARDROBE_POS, -90.0, true, 1.0, loot)
	_make_loot(LootContainer.Kind.ARMARI, CasaRasoLayout.WARDROBE_POS, -90.0,
		"casa_%s_armari" % String(_house_id), 0.3, 2, loot)
	# Caixa de la cuina: eines, draps i ferralla.
	_hero("crate", CasaRasoLayout.CRATE_POS, 15.0, true, 1.0, loot)
	_make_loot(LootContainer.Kind.CAIXA, CasaRasoLayout.CRATE_POS, 15.0,
		"casa_%s_caixa" % String(_house_id), 0.45, 2, loot)


func _make_loot(kind: LootContainer.Kind, pos: Vector3, yaw: float,
		persistent_id: String, empty_chance: float, max_items: int,
		parent: Node) -> LootContainer:
	# Important: l'id automàtic es basa en la posició dins l'escena i seria el
	# mateix per a totes les cases. Amb un id propi, cada casa té el seu botí.
	var container := LootPropCatalog.configure_for_prop(null, parent, kind, pos, yaw,
		ItemDB.loot_pool(), [], empty_chance, 1, max_items, 1, 2,
		StringName(persistent_id))
	# La malla visible ja és el moble de Blender col·locat just a sobre.
	container.hide_visual = true
	return container
