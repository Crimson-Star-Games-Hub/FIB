class_name RasoGasolinera
extends RefCounted
## Vella gasolinera d'El Raso reconvertida en mercat, amb estètica
## Brutalista/Racionalista: marquesina de formigó amb cassetons, sortidors
## racionalistes, botiga/taller de totxo i formigó, tòtem de preus i parades
## de mercat. Els models són del kit de Blender (`RasoAssets`); l'orquestració
## (banc de fabricació, botiga i botí) viu a `raso_world.gd`.

const RASO_WEAR := preload("res://scripts/raso_wear.gd")

const MARKET_CX := 42.0
const MARKET_CZ := 35.0
const SHOP_CX := 51.0
const SHOP_CZ := 42.0


func _init(world: Node3D) -> void:
	_w = world


var _w: Node3D


func build(market: Node3D) -> void:
	# Esplanada de formigó de l'antic pati de servei, amb juntes i drenatges.
	_w._mesh_box(Vector3(27.0, 0.08, 21.0), Vector3(44.5, 0.065, 37.0),
		RasoPilotZone.paving(&"pads"), Vector3.ZERO, market)
	for x in [35.5, 44.0, 52.5]:
		_w._mesh_box(Vector3(0.16, 0.025, 15.0), Vector3(x, 0.12, 35.0),
			_w._mat("brut_steel"), Vector3.ZERO, market)
	for z in [31.0, 38.5]:
		_w._mesh_box(Vector3(23.0, 0.025, 0.16), Vector3(44.0, 0.12, z),
			_w._mat("brut_steel"), Vector3.ZERO, market)
	# Illots de formigó dels sortidors. La cara superior queda 1 cm per sota del
	# pedestal propi del sortidor (Y=0,24) perquè no coincideixin dos plans amb
	# materials diferents i no hi hagi z-fighting a la base.
	for z in [32.0, 38.0]:
		_w._mesh_box(Vector3(1.9, 0.15, 3.8), Vector3(37.0, 0.155, z),
			_w._mat("brut_concrete"), Vector3.ZERO, market)
	# Marquesina brutalista (hero) amb columnes massisses i cassetons.
	_w._hero("gas_canopy", Vector3(MARKET_CX, 0.0, MARKET_CZ), 0.0, 1.0, false, market)
	for sx in [34.0, 50.0]:
		for sz in [28.5, 41.5]:
			_w._collision_box(Vector3(0.62, 5.2, 0.62), Vector3(sx, 2.6, sz), market)
	# Sortidors racionalistes, encarats cap al carrer Major (est).
	for z in [32.0, 38.0]:
		_w._hero("fuel_pump", Vector3(37.0, 0.0, z), 90.0, 1.0, true, market)
	# Tòtem de preus a l'entrada del pati.
	_w._hero("gas_totem", Vector3(33.0, 0.0, 26.9), 0.0, 1.0, false, market)
	_w._collision_box(Vector3(2.0, 6.2, 1.15), Vector3(33.0, 3.1, 26.9), market)
	# Botiga/taller: cos baix de totxo i formigó amb aparador i persiana.
	RasoPilotZone.paint_walls(_w._hero("gas_shop", Vector3(SHOP_CX, 0.0, SHOP_CZ), 180.0, 1.0, false, market), RasoPilotZone.HOUSE_WALLS[0])
	_w._collision_box(Vector3(11.6, 4.3, 8.8), Vector3(SHOP_CX, 2.15, SHOP_CZ), market)
	RASO_WEAR.new(_w).dress_gasolinera(market, SHOP_CX, SHOP_CZ)
	_w._add_sign("MERCADO", Vector3(52.6, 3.32, 37.22), PI, 30, Color(0.92, 0.88, 0.76))
	_w._add_sign("ANTIGUA GASOLINERA", Vector3(52.6, 4.05, 37.0), PI, 18, Color(0.88, 0.72, 0.42))
	# Expositors i gèneres del mercat: prestatgeries contra la botiga i caixes
	# de fruita i verdura vora les parades. Les prestatgeries queden 25 cm per
	# davant de la façana i les caixes del costat de la botiga, fora del volum
	# del GLB de la botiga, perquè no comparteixin cares.
	_w._hero("market_shelf", Vector3(48.0, 0.0, 36.95), 180.0, 1.0, true, market)
	_w._hero("market_shelf", Vector3(55.2, 0.0, 36.95), 180.0, 1.0, true, market)
	for spec in [
		[Vector3(32.2, 0.0, 35.4), 20.0],
		[Vector3(35.6, 0.0, 37.4), -12.0],
		[Vector3(45.7, 0.0, 36.95), 14.0],
		[Vector3(45.3, 0.0, 44.6), 28.0],
	]:
		_w._hero("produce_crate", spec[0], float(spec[1]), 1.0, true, market)
	# Parades de mercat sota la marquesina i al costat de la botiga. Cada parada
	# té la seva versió desmuntada (tauler plegat, pals i lona enrotllada) que
	# `RasoDailyLife` intercanvia fora de l'horari del mercat.
	for spec in [
		[Vector3(34.0, 0.0, 34.0), 0.3],
		[Vector3(34.0, 0.0, 39.0), -0.4],
		[Vector3(43.0, 0.0, 45.4), 0.9],
	]:
		var stall: Node3D = _w._hero("market_stall", spec[0], float(spec[1]), 1.0, true, market)
		var folded: Node3D = _build_dismantled_stall(spec[0], float(spec[1]), market)
		_w.register_market_stall(stall, folded)
	# Caixes, barrils i runa del mercat (les caixes queden davant del volum de
	# la botiga, no dins seu).
	for i in range(5):
		_w._hero("crate", Vector3(52.0 + float(i % 2) * 1.1, 0.0, 33.8 + float(i) * 0.72),
			float((i * 37) % 60) - 30.0, 1.0, true, market)
	for pos in [Vector3(55.2, 0.0, 34.2), Vector3(56.1, 0.0, 35.0), Vector3(31.0, 0.0, 47.5)]:
		_w._hero("barrel", pos, 0.0, 1.0, true, market)
	_w._build_car(Vector3(32.0, 0.0, 44.0), 0.2, false, market)
	_w._rubble_pile(Vector3(57.0, 0.0, 30.0), 2.4, 8, market)


## Parada desmuntada fora de l'horari: tauler plegat a terra, pals creuats,
## lona enrotllada i una caixa de fusta. Substitueix el GLB `RB_MarketStall`
## quan el mercat és tancat.
func _build_dismantled_stall(pos: Vector3, yaw: float, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "ParadaDesmuntada"
	root.position = pos
	root.rotation.y = yaw
	root.visible = false
	parent.add_child(root)
	var wood: Material = _w._mat("wood")
	var steel: Material = _w._mat("brut_steel")
	var concrete: Material = _w._mat("brut_concrete_dark")
	# Tauler plegat i recolzat sobre dos travessers baixos.
	_w._mesh_box(Vector3(2.15, 0.10, 0.86), Vector3(0.0, 0.18, 0.0), wood,
		Vector3(0.02, 0.0, 0.015), root)
	_w._mesh_box(Vector3(1.86, 0.08, 0.12), Vector3(0.0, 0.07, 0.28), concrete,
		Vector3.ZERO, root)
	_w._mesh_box(Vector3(1.86, 0.08, 0.12), Vector3(0.0, 0.07, -0.28), concrete,
		Vector3.ZERO, root)
	# Pals de la parada creuats damunt el tauler.
	_w._mesh_box(Vector3(2.35, 0.07, 0.07), Vector3(0.0, 0.265, 0.10), steel,
		Vector3.ZERO, root)
	_w._mesh_box(Vector3(2.35, 0.07, 0.07), Vector3(0.08, 0.335, -0.02), steel,
		Vector3(0.0, 0.34, 0.0), root)
	# Lona enrotllada al costat i caixa de fusta.
	_w._mesh_box(Vector3(0.62, 0.20, 0.20), Vector3(-0.62, 0.46, 0.22), wood,
		Vector3(0.0, 0.22, 0.0), root)
	_w._mesh_box(Vector3(0.46, 0.36, 0.44), Vector3(0.82, 0.18, -0.28), wood,
		Vector3.ZERO, root)
	return root
