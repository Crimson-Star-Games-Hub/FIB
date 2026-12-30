class_name RasoGasolinera
extends RefCounted
## Vella gasolinera d'El Raso reconvertida en mercat: marquesina dels seixanta
## amb pilars acampanats, sortidors, botiga, rètol de preus i parades de fusta i
## lona. Els models són del kit de Blender (`RasoAssets`, amb els recanvis de
## `RasoPilotZone`); l'orquestració viu a `raso_world.gd`.

const MARKET_CX := 42.0
const MARKET_CZ := 35.0
const SHOP_CX := 51.0
const SHOP_CZ := 42.0
## Alçada on es lliguen les garlandes als pilars.
const LIGHTS_Y := 3.70


func _init(world: Node3D) -> void:
	_w = world


var _w: Node3D


func build(market: Node3D) -> void:
	# Esplanada de formigó de l'antic pati de servei (les juntes les fa el shader).
	_w._mesh_box(Vector3(27.0, 0.08, 21.0), Vector3(44.5, 0.065, 37.0),
		RasoPilotZone.paving(&"pads"), Vector3.ZERO, market)
	# Illots de formigó dels sortidors. La cara superior queda 1 cm per sota del
	# pedestal propi del sortidor (Y=0,24) perquè no coincideixin dos plans amb
	# materials diferents i no hi hagi z-fighting a la base.
	for z in [32.0, 38.0]:
		_w._mesh_box(Vector3(1.9, 0.15, 3.8), Vector3(37.0, 0.155, z),
			_w._mat("brut_concrete"), Vector3.ZERO, market)
	# Marquesina de formigó sobre quatre pilars acampanats.
	_prop("gas_canopy", Vector3(MARKET_CX, 0.0, MARKET_CZ), 0.0, 1.0, false, market)
	for sx in [34.0, 50.0]:
		for sz in [28.5, 41.5]:
			_w._collision_box(Vector3(0.62, 5.2, 0.62), Vector3(sx, 2.6, sz), market)
	# Garlandes de bombetes de pilar a pilar, per sobre de les parades.
	for z in [28.5, 41.5]:
		_prop("string_lights", Vector3(MARKET_CX, LIGHTS_Y, z), 0.0, 1.0, false, market)
	# Sortidors dels seixanta, encarats cap al carrer Major (est).
	for z in [32.0, 38.0]:
		_prop("fuel_pump", Vector3(37.0, 0.0, z), 90.0, 1.0, true, market)
	# Tòtem de preus a l'entrada del pati.
	_prop("gas_totem", Vector3(33.0, 0.0, 26.9), 0.0, 1.0, false, market)
	_w._collision_box(Vector3(2.0, 6.2, 1.15), Vector3(33.0, 3.1, 26.9), market)
	# Botiga/taller: murs arrebossats, aparador tapiat i persianes.
	RasoPilotZone.paint_walls(_prop("gas_shop", Vector3(SHOP_CX, 0.0, SHOP_CZ), 180.0, 1.0, false, market), RasoPilotZone.HOUSE_WALLS[0])
	_w._collision_box(Vector3(11.6, 4.3, 8.8), Vector3(SHOP_CX, 2.15, SHOP_CZ), market)
	_w._add_sign("MERCADO", Vector3(52.6, 3.32, 37.22), PI, 30, Color(0.92, 0.88, 0.76))
	_w._add_sign("ANTIGUA GASOLINERA", Vector3(52.6, 4.05, 37.0), PI, 18, Color(0.88, 0.72, 0.42))
	# Expositors i gèneres del mercat: prestatgeries contra la botiga i caixes
	# de fruita i verdura vora les parades. Les prestatgeries queden 25 cm per
	# davant de la façana i les caixes del costat de la botiga, fora del volum
	# del GLB de la botiga, perquè no comparteixin cares.
	_prop("market_shelf", Vector3(48.0, 0.0, 36.95), 180.0, 1.0, true, market)
	_prop("market_shelf", Vector3(55.2, 0.0, 36.95), 180.0, 1.0, true, market)
	for spec in [
		[Vector3(32.2, 0.0, 35.4), 20.0],
		[Vector3(35.6, 0.0, 37.4), -12.0],
		[Vector3(45.7, 0.0, 36.95), 14.0],
		[Vector3(45.3, 0.0, 44.6), 28.0],
	]:
		_prop("produce_crate", spec[0], float(spec[1]), 1.0, true, market)
	# Parades de mercat sota la marquesina i al costat de la botiga. Cada parada
	# té la seva versió desmuntada (tauler plegat, pals i lona enrotllada) que
	# `RasoDailyLife` intercanvia fora de l'horari del mercat.
	for spec in [
		["market_stall", Vector3(34.0, 0.0, 34.0), 0.3],
		["stall_goods", Vector3(34.0, 0.0, 39.0), -0.4],
		["market_stall", Vector3(43.0, 0.0, 45.4), 0.9],
	]:
		var stall: Node3D = _prop(String(spec[0]), spec[1], float(spec[2]), 1.0, true, market)
		var folded: Node3D = _build_dismantled_stall(spec[1], float(spec[2]), market)
		_w.register_market_stall(stall, folded)
	# Caixes, barrils i runa del mercat (les caixes queden davant del volum de
	# la botiga, no dins seu).
	for i in range(5):
		_prop("crate", Vector3(52.0 + float(i % 2) * 1.1, 0.0, 33.8 + float(i) * 0.72),
			float((i * 37) % 60) - 30.0, 1.0, true, market)
	for pos in [Vector3(55.2, 0.0, 34.2), Vector3(56.1, 0.0, 35.0), Vector3(31.0, 0.0, 47.5)]:
		RasoPilotZone.paint_yard(_prop("barrel", pos, pos.x * 40.0, 1.0, true, market), pos)
	_w._build_car(Vector3(32.0, 0.0, 44.0), 0.2, false, market)
	_w._rubble_pile(Vector3(57.0, 0.0, 30.0), 2.4, 8, market)


## Posa la peça que toca a El Raso (el recanvi nou si n'hi ha).
func _prop(asset: String, pos: Vector3, yaw: float, scale_f: float, collide: bool, parent: Node3D) -> Node3D:
	return _w._hero(RasoPilotZone.asset_for(asset), pos, yaw, scale_f, collide, parent)


## Parada desmuntada fora de l'horari: taulons, pals lligats i lona enrotllada.
## Substitueix la parada oberta quan el mercat és tancat.
func _build_dismantled_stall(pos: Vector3, yaw: float, parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "ParadaDesmuntada"
	root.position = pos
	root.rotation.y = yaw
	root.visible = false
	parent.add_child(root)
	_prop("stall_folded", Vector3.ZERO, 0.0, 1.0, false, root)
	return root
