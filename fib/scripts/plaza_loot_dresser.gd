extends RefCounted
## Vesteix la Plaça Major d'El Raso amb tot el loot pobra que hi queda.
##
## Després de tants anys de saqueig, a la ciutat ja no hi ha res útil: els
## contenidors, les papereres, les bosses d'escombraries, els maleters dels
## cotxes i la brossa del terra només guarden objectes inútils de
## `ItemDB.ciutat_loot_pool()`. La majoria de contenidors són buits.
##
## El mòdul és una eina sense estat i rep el constructor de cotxes de
## `raso_world.gd` per reutilitzar el model de cotxe existent sense duplicar-lo.
## Les papereres, contenidors i bosses són models de Blender del kit d'El Raso
## (`RB_TrashBin`, `RB_DumpsterSteel`, `RB_TrashBag`); el botí viu en un
## `LootContainer` invisible adjuntat al prop.

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")

# --- Balanç dels contenidors de la plaça ------------------------------------

## Probabilitat que una paperera sigui buida.
const EMPTY_CHANCE_BIN := 0.85
## Probabilitat que un contenidor gros sigui buit.
const EMPTY_CHANCE_DUMPSTER := 0.90
## Probabilitat que una bossa d'escombraries sigui buida.
const EMPTY_CHANCE_BAG := 0.88
## Probabilitat que un maleter sigui buit.
const EMPTY_CHANCE_TRUNK := 0.75
## Unitats màximes per cada tipus d'objecte trobat.
const COUNT_MAX := 2

## Desplaçament local del maleter respecte del cotxe (sobre la feixa del darrere).
const CAR_TRUNK_OFFSET := Vector3(0, 0.90, 1.30)

# --- Col·locació -------------------------------------------------------------

## Cotxes abandonats aparcats als voltants de la plaça.
const CAR_SPECS := [
	{"pos": Vector3(-22.0, 0.1, 12.0), "yaw": 0.15, "wrecked": false},
	{"pos": Vector3(23.0, 0.1, 12.0), "yaw": -0.25, "wrecked": true},
	{"pos": Vector3(-23.0, 0.1, -18.0), "yaw": 1.40, "wrecked": false},
	{"pos": Vector3(22.0, 0.1, -19.0), "yaw": -1.55, "wrecked": true},
]

## Papereres metàl·liques al costat dels bancs.
const BIN_SPECS := [
	{"pos": Vector3(-7.3, 0.1, -3.2), "yaw": 0.0},
	{"pos": Vector3(7.3, 0.1, -4.8), "yaw": 0.0},
	{"pos": Vector3(1.8, 0.1, -11.8), "yaw": 0.4},
	# Desplaçada del cotxe sinistrat de (-3, 8) perquè la paperera no quedés
	# dins el maleter; queda igualment al costat del banc de (0, 6).
	{"pos": Vector3(2.6, 0.1, 6.2), "yaw": -0.4},
]

## Contenidors grossos als marges de la plaça.
const DUMPSTER_SPECS := [
	{"pos": Vector3(-30.5, 0.1, 17.5), "yaw": 0.10},
	{"pos": Vector3(30.5, 0.1, -26.0), "yaw": -0.12},
	{"pos": Vector3(17.5, 0.1, 19.0), "yaw": 1.45},
]

## Borses d'escombraries acumulades vora els contenidors.
const BAG_SPECS := [
	{"pos": Vector3(-28.65, 0.1, 19.8), "yaw": 0.2},
	{"pos": Vector3(-27.4, 0.1, 18.7), "yaw": -0.5},
	{"pos": Vector3(18.7, 0.1, 20.2), "yaw": 0.8},
	{"pos": Vector3(29.7, 0.1, -24.3), "yaw": -0.3},
]

## Brossa escampada pel terra i sobre els bancs.
const LITTER_SPECS := [
	{"id": &"paper_vell", "count": 2, "pos": Vector3(-4.8, 0.1, 2.6)},
	{"id": &"ampolla_buida", "count": 1, "pos": Vector3(5.2, 0.1, -9.4)},
	{"id": &"llauna_rovellada", "count": 2, "pos": Vector3(-13.5, 0.1, -8.5)},
	{"id": &"drap_brut", "count": 1, "pos": Vector3(13.4, 0.1, 2.0)},
	{"id": &"pila_esgotada", "count": 1, "pos": Vector3(-2.2, 0.1, -17.8)},
	{"id": &"tassa_trencada", "count": 1, "pos": Vector3(4.0, 0.1, 15.5)},
	{"id": &"paper_vell", "count": 1, "pos": Vector3(-18.5, 0.1, 4.5)},
	{"id": &"ampolla_buida", "count": 2, "pos": Vector3(19.2, 0.1, 6.8)},
	{"id": &"llauna_rovellada", "count": 1, "pos": Vector3(-9.0, 0.1, 16.0)},
	{"id": &"drap_brut", "count": 2, "pos": Vector3(11.5, 0.1, -20.8)},
	{"id": &"pila_esgotada", "count": 2, "pos": Vector3(-21.0, 0.1, -11.5)},
	{"id": &"tassa_trencada", "count": 1, "pos": Vector3(22.5, 0.1, -13.0)},
	{"id": &"paper_vell", "count": 3, "pos": Vector3(1.0, 0.1, 12.8)},
	{"id": &"llauna_rovellada", "count": 2, "pos": Vector3(-6.5, 0.1, -24.0)},
	{"id": &"ampolla_buida", "count": 1, "pos": Vector3(-10.0, 0.52, -4.2)},
	{"id": &"llauna_rovellada", "count": 1, "pos": Vector3(10.0, 0.52, -4.2)},
]


## Col·loca tota la brossa de la plaça sota `parent`. `car_builder` ha de ser
## el mètode `_build_car(pos, yaw, wrecked, parent)` de `raso_world.gd` i ha de
## retornar el node del cotxe per poder-hi penjar el maleter.
func dress(parent: Node3D, car_builder: Callable) -> void:
	if parent == null:
		return
	_place_containers(parent)
	_place_litter(parent)
	_place_cars(parent, car_builder)


func _place_containers(parent: Node3D) -> void:
	for spec in BIN_SPECS:
		RASO_ASSETS.spawn(parent, "trash_bin", spec["pos"],
			rad_to_deg(float(spec["yaw"])), 1.0, true)
		_make_loot(LootContainer.Kind.PAPERERA, spec["pos"], float(spec["yaw"]),
			parent, EMPTY_CHANCE_BIN, 1)
	for spec in DUMPSTER_SPECS:
		RASO_ASSETS.spawn(parent, RasoPilotZone.asset_for("dumpster"), spec["pos"],
			rad_to_deg(float(spec["yaw"])), 1.0, true)
		_make_loot(LootContainer.Kind.CONTENIDOR, spec["pos"], float(spec["yaw"]),
			parent, EMPTY_CHANCE_DUMPSTER, 2)
	for spec in BAG_SPECS:
		RASO_ASSETS.spawn(parent, "trash_bag", spec["pos"],
			rad_to_deg(float(spec["yaw"])), 1.0, false)
		_make_loot(LootContainer.Kind.BOSSABROSSA, spec["pos"], float(spec["yaw"]),
			parent, EMPTY_CHANCE_BAG, 1)


func _place_cars(parent: Node3D, car_builder: Callable) -> void:
	if not car_builder.is_valid():
		return
	for spec in CAR_SPECS:
		var car: Variant = car_builder.call(spec["pos"], float(spec["yaw"]),
			bool(spec["wrecked"]), parent)
		if car is Node3D:
			_make_loot(LootContainer.Kind.MALETER, CAR_TRUNK_OFFSET, 0.0,
				car as Node3D, EMPTY_CHANCE_TRUNK, 1)


func _place_litter(parent: Node3D) -> void:
	for i in range(LITTER_SPECS.size()):
		var spec: Dictionary = LITTER_SPECS[i]
		var pickup := ItemPickup.new()
		pickup.item_id = spec["id"]
		pickup.count = int(spec["count"])
		pickup.position = spec["pos"]
		# Gir determinista perquè cada peça quedi diferent sense sort.
		pickup.rotation.y = float(i) * 1.37
		parent.add_child(pickup)


## Configura el botí de brossa de la ciutat sobre el prop de Blender ja
## col·locat (o crea un LootContainer ocult per als maleters dels cotxes).
func _make_loot(kind: LootContainer.Kind, pos: Vector3, yaw: float,
		parent: Node3D, empty_chance: float, max_items: int) -> LootContainer:
	var c := LootPropCatalog.configure_for_prop(null, parent, kind, pos, yaw,
		ItemDB.ciutat_loot_pool(), [], empty_chance, 1, max_items, 1, COUNT_MAX)
	c.hide_visual = true
	return c
