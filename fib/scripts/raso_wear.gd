class_name RasoWear
extends RefCounted
## Segona passada de **desgast, humitats i reparacions** per a la
## gasolinera d'El Raso i el Motel (els altres edificis ja el porten modelat). Col·loca superposicions
## primes del kit de Blender (`damp_patch`, `peel_paint_teal`,
## `peel_paint_ochre`, `repair_plate`, `repair_mortar`) sobre les façanes
## hero amb una combinació determinista diferent per a cada edifici, sense
## tocar col·lisions, portes ni posicions de joc.

var _w: Node3D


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
