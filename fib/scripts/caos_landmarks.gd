extends RefCounted
## **Fites de Ciudad Caos 2.0**: les siluetes que es reconeixen des de lluny.
## Cada fita té una sola construcció: la fa servir el districte on es pot tocar
## i també `caos_skyline.gd` quan només es veu de fons.
##
## Fase 1: volums grisos. `pos` és el centre de la base.

const KIT := preload("res://scripts/caos_facade_kit.gd")

## Torre de la catedral: tres cossos decreixents, templets, tambor i cúpula.
## La real fa 93-98 m; aquí és a dos terços, com la nau i la plaça.
const CATHEDRAL_TOWER_WIDTH := 10.4
const CATHEDRAL_TOWER_HEIGHT := 62.0
const TOWER_GREY := 0.68

## Torre de formigó: 16 plantes en ziga-zaga amb ampits continus d'1,7 m.
const CONCRETE_FLOORS := 16
const CONCRETE_FLOOR_H := 3.35
const CONCRETE_SIZE := Vector2(16.0, 15.0)
const CONCRETE_PARAPET := 1.7
const CONCRETE_GREY := 0.46
const ZIGZAG_ANGLE := 0.42

## Dipòsit d'aigua de l'estació.
const TANK_HEIGHT := 19.0

const BASE_SINK := 0.07


static func cathedral_tower(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := _node(parent, "TorreCatedral", pos)
	var mat := KIT.grey(TOWER_GREY)
	var w := CATHEDRAL_TOWER_WIDTH
	# [amplada, alçada] de cada cos, de baix a dalt.
	var y := 0.0
	for tier: Array in [[w, 22.0], [w * 0.9, 15.0], [w * 0.68, 9.0]]:
		var tw := float(tier[0])
		var th := float(tier[1])
		b.add_mesh_box(Vector3(tw, th, tw), Vector3(0.0, y + th * 0.5, 0.0), mat, Vector3.ZERO, node)
		y += th
		b.add_mesh_box(Vector3(tw + 1.1, 0.7, tw + 1.1), Vector3(0.0, y - 0.2, 0.0), mat,
			Vector3.ZERO, node)
	# Quatre templets («conjuratorios») a les cantonades del segon cos.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			b.add_mesh_box(Vector3(1.5, 4.2, 1.5), Vector3(sx * w * 0.41, 39.0, sz * w * 0.41), mat,
				Vector3.ZERO, node)
	b.add_mesh_cylinder(w * 0.27, 6.0, Vector3(0.0, y + 3.0, 0.0), mat, Vector3.ZERO, node)
	y += 6.0
	var dome := MeshInstance3D.new()
	dome.mesh = MeshFactory.sphere(w * 0.29, w * 0.62, 20, 10)
	dome.material_override = mat
	dome.position = Vector3(0.0, y + 0.3, 0.0)
	node.add_child(dome)
	b.add_mesh_cylinder(0.9, 3.0, Vector3(0.0, y + 4.4, 0.0), mat, Vector3.ZERO, node)
	b.add_mesh_cylinder(0.16, CATHEDRAL_TOWER_HEIGHT - y - 5.0,
		Vector3(0.0, (CATHEDRAL_TOWER_HEIGHT + y + 5.0) * 0.5, 0.0), mat, Vector3.ZERO, node)
	return node


static func concrete_tower(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := _node(parent, "TorreDeFormigo", pos)
	var mat := KIT.grey(CONCRETE_GREY)
	var dark := KIT.grey(CONCRETE_GREY * 0.62)
	var sx := CONCRETE_SIZE.x
	var sz := CONCRETE_SIZE.y
	for f in CONCRETE_FLOORS:
		var y := CONCRETE_FLOOR_H * f
		# Les tres darreres plantes reculen: coronació esglaonada.
		var inset := maxf(0.0, float(f - (CONCRETE_FLOORS - 4))) * 1.5
		b.add_mesh_box(Vector3(sx - 1.2 - inset * 2.0, CONCRETE_FLOOR_H, sz - 1.2 - inset * 2.0),
			Vector3(0.0, y + CONCRETE_FLOOR_H * 0.5, 0.0), dark, Vector3.ZERO, node)
		if f == 0:
			continue
		# Ampits en ziga-zaga: cada façana són quatre trams que es trenquen.
		var parapet_y := y + CONCRETE_PARAPET * 0.5 - 0.3
		for side: float in [-1.0, 1.0]:
			for i in 4:
				var bend := ZIGZAG_ANGLE * (1.0 if i % 2 == 0 else -1.0)
				var lx := (sx - inset * 2.0) / 4.0
				var lz := (sz - inset * 2.0) / 4.0
				b.add_mesh_box(Vector3(lx / cos(bend) + 0.1, CONCRETE_PARAPET, 0.3),
					Vector3((i - 1.5) * lx, parapet_y, side * (sz * 0.5 - inset)), mat,
					Vector3(0.0, bend * side, 0.0), node)
				b.add_mesh_box(Vector3(0.3, CONCRETE_PARAPET + 0.02, lz / cos(bend) + 0.1),
					Vector3(side * (sx * 0.5 - inset), parapet_y, (i - 1.5) * lz), mat,
					Vector3(0.0, bend * side, 0.0), node)
	b.add_mesh_box(Vector3(5.0, 3.6, 5.0),
		Vector3(0.0, CONCRETE_FLOOR_H * CONCRETE_FLOORS + 1.7, 0.0), mat, Vector3.ZERO, node)
	return node


static func water_tank(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := _node(parent, "DiposDAigua", pos)
	var mat := KIT.grey(0.6)
	for i in 6:
		var a := TAU * i / 6.0
		b.add_mesh_box(Vector3(0.5, TANK_HEIGHT - 6.0, 0.5),
			Vector3(cos(a) * 2.7, (TANK_HEIGHT - 6.0) * 0.5, sin(a) * 2.7), mat, Vector3.ZERO, node)
	b.add_mesh_cylinder(0.7, TANK_HEIGHT - 6.0, Vector3(0.0, (TANK_HEIGHT - 6.0) * 0.5, 0.0), mat,
		Vector3.ZERO, node)
	b.add_mesh_cylinder(4.0, 5.4, Vector3(0.0, TANK_HEIGHT - 3.4, 0.0), mat, Vector3.ZERO, node)
	b.add_mesh_cylinder(4.3, 0.5, Vector3(0.0, TANK_HEIGHT - 0.6, 0.0), mat, Vector3.ZERO, node)
	return node


## Cristo de Monteagudo: una roca que surt sola de l'horta, amb el castell i la
## figura al capdamunt. Només es veu de lluny.
static func monteagudo(b, parent: Node3D, pos: Vector3) -> Node3D:
	var node := _node(parent, "CristoDeMonteagudo", pos)
	var rock := KIT.grey(0.34)
	var pale := KIT.grey(0.72)
	var hill := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 13.0
	cone.bottom_radius = 62.0
	cone.height = 74.0
	cone.radial_segments = 11
	hill.mesh = cone
	hill.material_override = rock
	hill.position = Vector3(0.0, 35.0, 0.0)
	hill.scale = Vector3(1.0, 1.0, 0.6)
	node.add_child(hill)
	b.add_mesh_box(Vector3(24.0, 9.0, 11.0), Vector3(0.0, 74.0, 0.0), rock, Vector3.ZERO, node)
	b.add_mesh_box(Vector3(3.0, 15.0, 2.4), Vector3(0.0, 85.5, 0.0), pale, Vector3.ZERO, node)
	b.add_mesh_box(Vector3(11.0, 1.8, 1.8), Vector3(0.0, 89.0, 0.0), pale, Vector3.ZERO, node)
	b.add_mesh_box(Vector3(2.0, 2.6, 2.0), Vector3(0.0, 94.0, 0.0), pale, Vector3.ZERO, node)
	return node


static func _node(parent: Node3D, nm: String, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = nm
	# La base entra al terra: mai no comparteix pla amb res.
	node.position = pos + Vector3.DOWN * BASE_SINK
	parent.add_child(node)
	return node
