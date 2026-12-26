class_name RasoWear
extends RefCounted
## Segona passada de **desgast, humitats i reparacions** per als edificis
## Brutalistes d'El Raso, la gasolinera i el Motel. Col·loca superposicions
## primes del kit de Blender (`damp_patch`, `peel_paint_teal`,
## `peel_paint_ochre`, `repair_plate`, `repair_mortar`) sobre les façanes
## hero amb una combinació determinista diferent per a cada edifici, sense
## tocar col·lisions, portes ni posicions de joc.

var _w: Node3D

## Pla de les façanes on es munten les superposicions (cares de maó vistes):
## els assets neixen a z = 0 i creixen cap a +Z, així que l'origen s'hi ha de
## deixar a tocar (uns mil·límetres endavant) perquè no quedin flotant.
const HOUSE_FACADE_Z := 4.76
const TOWN_HALL_FACADE_Z := 9.81


func _init(world: Node3D) -> void:
	_w = world


func _overlay(parent: Node, asset: String, pos: Vector3, yaw_deg: float,
		scale_f := 1.0) -> Node3D:
	var node: Node3D = _w._hero(asset, pos, yaw_deg, scale_f, false, parent)
	_no_shadow(node)
	return node


func _no_shadow(node: Node) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_no_shadow(child)


# ============================================================================
#  Edificis d'El Raso
# ============================================================================

func dress_church(church: Node, cx: float, cz: float, gy: float) -> void:
	# Façana sud (portal i fenedures) i campanar oest.
	_overlay(church, "damp_patch", Vector3(cx + 4.9, gy + 3.3, cz + 10.09), 0.0, 0.72)
	_overlay(church, "repair_mortar", Vector3(cx + 3.5, gy + 1.55, cz + 10.10), 0.0, 0.62)
	_overlay(church, "repair_plate", Vector3(cx - 6.0, gy + 5.4, cz + 9.96), 0.0, 0.62)
	_overlay(church, "peel_paint_ochre", Vector3(cx - 6.1, gy + 13.1, cz + 9.94), 0.0, 0.50)
	# Lateral est: humitat i pegat de formigó fresc entre contraforts.
	_overlay(church, "damp_patch", Vector3(cx + 7.42, gy + 3.0, cz - 1.8), 90.0, 0.75)
	_overlay(church, "repair_mortar", Vector3(cx + 7.40, gy + 5.6, cz + 1.8), 90.0, 0.58)


func dress_town_hall(hall: Node, cx: float, cz: float, gy: float) -> void:
	# Façana sud: pintura escrostonada entre finestres, humitat baixa i
	# reparacions de formigó i xapa d'acer a les plantes altes.
	_overlay(hall, "peel_paint_ochre", Vector3(cx - 6.65, gy + 5.75, cz + TOWN_HALL_FACADE_Z), 0.0, 0.68)
	_overlay(hall, "damp_patch", Vector3(cx - 6.65, gy + 2.05, cz + TOWN_HALL_FACADE_Z), 0.0, 0.66)
	_overlay(hall, "repair_mortar", Vector3(cx + 6.65, gy + 11.0, cz + TOWN_HALL_FACADE_Z), 0.0, 0.58)
	_overlay(hall, "repair_plate", Vector3(cx + 6.65, gy + 5.75, cz + TOWN_HALL_FACADE_Z), 0.0, 0.55)
	# Lateral oest del cos baix de totxo.
	_overlay(hall, "damp_patch", Vector3(cx - 10.86, gy + 1.8, cz + 1.5), -90.0, 0.75)
	_overlay(hall, "peel_paint_teal", Vector3(cx - 10.87, gy + 4.5, cz - 2.2), -90.0, 0.55)


func dress_house(house: Node, palette: int, ruined: bool,
		wall_height: float = 7.2) -> void:
	# Cada casa rep una combinació pròpia segons la paleta (0..2).
	# Les cases d'una planta fan `wall_height` = 3,6 m: les peces altes de
	# façana es mantenen per sota del sostre en lloc de quedar flotant al cel.
	match palette % 3:
		0:
			_overlay(house, "damp_patch", Vector3(-4.05, 1.1, HOUSE_FACADE_Z), 0.0, 0.42)
			_overlay(house, "repair_mortar", Vector3(4.05, 2.75, HOUSE_FACADE_Z), 0.0, 0.40)
		1:
			_overlay(house, "peel_paint_teal", Vector3(4.05, 2.95, HOUSE_FACADE_Z), 0.0, 0.34)
			_overlay(house, "damp_patch", Vector3(-4.15, 2.8, HOUSE_FACADE_Z), 0.0, 0.34)
			var plate_y := minf(7.0, wall_height - 0.25)
			_overlay(house, "repair_plate", Vector3(0.0, plate_y, HOUSE_FACADE_Z), 0.0, 0.42)
		_:
			_overlay(house, "repair_plate", Vector3(-4.15, 2.95, HOUSE_FACADE_Z), 0.0, 0.40)
			_overlay(house, "damp_patch", Vector3(4.28, 1.15, HOUSE_FACADE_Z), 0.0, 0.30)
			_overlay(house, "peel_paint_ochre", Vector3(-4.15, 0.85, HOUSE_FACADE_Z), 0.0, 0.30)
	if ruined:
		var damp_y := minf(4.4, wall_height - 0.66)
		var mortar_y := minf(5.2, wall_height - 0.37)
		_overlay(house, "damp_patch", Vector3(2.8, damp_y, HOUSE_FACADE_Z), 0.0, 0.45)
		_overlay(house, "repair_mortar", Vector3(-3.0, mortar_y, HOUSE_FACADE_Z), 0.0, 0.42)


func dress_factory(factory: Node, index: int, front_z: float, ruined: bool) -> void:
	# Façana nord (front_z = -10): cada nau té la seva variant de desgast.
	var z := front_z + 0.06
	match index % 3:
		0:
			_overlay(factory, "peel_paint_ochre", Vector3(5.7, 3.3, z), 180.0, 0.68)
			_overlay(factory, "damp_patch", Vector3(-4.6, 2.5, z), 180.0, 0.72)
			_overlay(factory, "repair_plate", Vector3(10.0, 3.5, z - 0.01), 180.0, 0.52)
		1:
			_overlay(factory, "peel_paint_teal", Vector3(-6.0, 4.1, z), 180.0, 0.62)
			_overlay(factory, "damp_patch", Vector3(5.7, 2.5, z), 180.0, 0.68)
			_overlay(factory, "repair_mortar", Vector3(-8.1, 2.2, z), 180.0, 0.60)
		_:
			_overlay(factory, "peel_paint_teal", Vector3(-4.7, 3.6, z), 180.0, 0.58)
			_overlay(factory, "damp_patch", Vector3(5.6, 2.7, z), 180.0, 0.72)
			_overlay(factory, "repair_mortar", Vector3(9.6, 2.6, z), 180.0, 0.62)
			_overlay(factory, "repair_plate", Vector3(-9.6, 3.1, z - 0.01), 180.0, 0.55)
	if ruined:
		_overlay(factory, "repair_mortar", Vector3(1.0, 3.3, z), 180.0, 0.75)
		_overlay(factory, "damp_patch", Vector3(7.8, 4.6, z), 180.0, 0.55)


func dress_motel(motel: Node, cx: float, cz: float) -> void:
	# Laterals sud i nord del bloc i faixa alta de la façana oest.
	_overlay(motel, "damp_patch", Vector3(cx - 4.2, 2.2, cz + 11.87), 0.0, 0.80)
	_overlay(motel, "repair_mortar", Vector3(cx + 3.2, 2.6, cz + 11.88), 0.0, 0.68)
	_overlay(motel, "peel_paint_teal", Vector3(cx + 2.4, 2.5, cz - 11.87), 180.0, 0.72)
	_overlay(motel, "repair_plate", Vector3(cx - 5.6, 2.1, cz - 11.88), 180.0, 0.58)
	_overlay(motel, "peel_paint_ochre", Vector3(cx - 9.88, 7.12, cz - 5.2), -90.0, 0.32)
	_overlay(motel, "damp_patch", Vector3(cx - 9.88, 2.0, cz - 10.9), -90.0, 0.55)


# ============================================================================
#  Gasolinera / mercat
# ============================================================================

func dress_gasolinera(market: Node, shop_cx: float, shop_cz: float) -> void:
	# Botiga: pintura escrostonada i xapa reparada al lateral est; humitat
	# als baixos de la façana nord i al lateral oest.
	_overlay(market, "peel_paint_teal", Vector3(shop_cx + 5.86, 1.85, shop_cz), 90.0, 0.76)
	_overlay(market, "repair_plate", Vector3(shop_cx + 5.86, 2.05, shop_cz + 2.6), 90.0, 0.58)
	_overlay(market, "damp_patch", Vector3(shop_cx - 5.82, 1.55, shop_cz + 0.6), -90.0, 0.62)
	_overlay(market, "damp_patch", Vector3(shop_cx + 3.4, 0.66, shop_cz - 4.42), 180.0, 0.26)
	_overlay(market, "repair_mortar", Vector3(shop_cx - 4.55, 0.72, shop_cz - 4.42), 180.0, 0.30)
	# Marquesina: humitat i pintura a la faixa frontal nord.
	_overlay(market, "damp_patch", Vector3(43.6, 5.06, 27.24), 180.0, 0.27)
	_overlay(market, "peel_paint_ochre", Vector3(39.8, 5.06, 27.24), 180.0, 0.20)
	_overlay(market, "repair_plate", Vector3(45.4, 5.06, 27.23), 180.0, 0.26)
