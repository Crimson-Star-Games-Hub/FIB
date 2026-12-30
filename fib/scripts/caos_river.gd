extends RefCounted
## **Riu Segura i Puente de los Peligros** al sud d'El Casco Viejo.
##
## El Segura és un fil d'aigua verda al fons d'un llit sec entre murs. S'hi passa
## pel pont de pedra de dos arcs; els ampits tenen una col·lisió alta perquè
## ningú no caigui al llit, d'on no es pot sortir. Fase 1: volums grisos.

const KIT := preload("res://scripts/caos_facade_kit.gd")

## Marges del riu. El terreny del Casco s'atura aquí (`caos_casco_terrain.gd`).
const Z0 := 50.0
const Z1 := 78.0
const HALF_X := 260.0
const BED_Y := -4.4
const WATER_Y := -4.05
const WATER_WIDTH := 9.0
const WALL_THICK := 0.8
const PARAPET_HEIGHT := 1.05
const PARAPET_THICK := 0.45
const BARRIER_HEIGHT := 3.4
const BARRIER_HALF_X := 46.0

const BRIDGE_HALF_WIDTH := 4.6
const BRIDGE_TOP := 0.03
const ARCH_COUNT := 2
const ARCH_STEPS := 14
const ARCH_RISE := 3.4
const PIER := 2.6

var _b
var _kit


func _init(builder) -> void:
	_b = builder
	_kit = KIT.new(builder)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "RioSegura"
	parent.add_child(root)
	_build_channel(root)
	_build_bridge(root)
	KIT.merge(root)


func _build_channel(root: Node3D) -> void:
	var stone := KIT.grey(0.5)
	var width := Z1 - Z0
	var cz := (Z0 + Z1) * 0.5
	_b.add_mesh_box(Vector3(HALF_X * 2.0 - 1.0, 0.4, width - 0.3), Vector3(0.0, BED_Y - 0.2, cz), KIT.grey(0.34),
		Vector3.ZERO, root)
	_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.1, WATER_WIDTH), Vector3(0.0, WATER_Y, cz + 3.0),
		_water_material(), Vector3.ZERO, root)
	# Illes de canyes al llit.
	for spec: Array in [[-31.0, 58.0, 9.0], [-14.0, 74.0, 7.0], [17.0, 57.0, 11.0], [36.0, 73.5, 8.0]]:
		_b.add_mesh_box(Vector3(float(spec[2]), 1.7, 2.2),
			Vector3(float(spec[0]), BED_Y + 0.8, float(spec[1])), KIT.grey(0.3), Vector3.ZERO, root)
	for side: float in [-1.0, 1.0]:
		var wall_z := Z0 + WALL_THICK * 0.5 if side < 0.0 else Z1 - WALL_THICK * 0.5
		var edge_z := Z0 - PARAPET_THICK * 0.5 if side < 0.0 else Z1 + PARAPET_THICK * 0.5
		_b.add_mesh_box(Vector3(HALF_X * 2.0, -BED_Y + 0.3, WALL_THICK),
			Vector3(0.0, (BED_Y - 0.35) * 0.5, wall_z), stone, Vector3.ZERO, root)
		for sx: float in [-1.0, 1.0]:
			var x0 := BRIDGE_HALF_WIDTH
			var length := HALF_X - x0
			_b.add_mesh_box(Vector3(length, PARAPET_HEIGHT, PARAPET_THICK),
				Vector3(sx * (x0 + length * 0.5), PARAPET_HEIGHT * 0.5 - 0.02, edge_z), stone,
				Vector3.ZERO, root)
			var reach := BARRIER_HALF_X - x0
			_b.add_collision_box(root, Vector3(reach, BARRIER_HEIGHT, PARAPET_THICK),
				Vector3(sx * (x0 + reach * 0.5), BARRIER_HEIGHT * 0.5, edge_z), 0.0, "ColisioAmpitRiu")


func _build_bridge(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PuenteDeLosPeligros"
	root.add_child(node)
	var stone := KIT.grey(0.62)
	var z0 := Z0 - 0.6
	var z1 := Z1 + 0.6
	var length := z1 - z0
	var cz := (z0 + z1) * 0.5
	var width := BRIDGE_HALF_WIDTH * 2.0
	_b.add_mesh_box(Vector3(width, 0.5, length), Vector3(0.0, BRIDGE_TOP - 0.25, cz), stone,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(width, 0.5, length), Vector3(0.0, -0.25, cz), 0.0, "ColisioPont")
	# Dos arcs rebaixats fets amb dovelles verticals sota el tauler.
	var span := (Z1 - Z0 - PIER * (ARCH_COUNT - 1)) / ARCH_COUNT
	for arch in ARCH_COUNT:
		var start := Z0 + (span + PIER) * arch
		var step := span / ARCH_STEPS
		for i in ARCH_STEPS:
			var t := (i + 0.5) / ARCH_STEPS * 2.0 - 1.0
			var under := BED_Y + 0.3 + ARCH_RISE * sqrt(maxf(0.0, 1.0 - t * t))
			var h := -0.4 - under
			_b.add_mesh_box(Vector3(width - 0.5, h, step + 0.02),
				Vector3(0.0, under + h * 0.5, start + step * (i + 0.5)), stone, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(width + 1.4, -BED_Y - 0.4, PIER),
		Vector3(0.0, (BED_Y - 0.4) * 0.5, (Z0 + Z1) * 0.5), stone, Vector3.ZERO, node)
	for side: float in [-1.0, 1.0]:
		var x := side * (BRIDGE_HALF_WIDTH - PARAPET_THICK * 0.5)
		_b.add_mesh_box(Vector3(PARAPET_THICK, PARAPET_HEIGHT + 0.1, length - 0.1),
			Vector3(x, PARAPET_HEIGHT * 0.5, cz), stone, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(PARAPET_THICK, BARRIER_HEIGHT, length),
			Vector3(x, BARRIER_HEIGHT * 0.5, cz), 0.0, "ColisioBaranaPont")
	# Capelleta de la Virgen de los Peligros, a l'entrada sud del pont.
	_kit.block(node, Vector3(3.2, 5.2, 2.6), Vector3(6.8, 2.6, Z1 + 1.9), 0.72)
	_kit.block(node, Vector3(3.8, 0.4, 3.2), Vector3(6.8, 5.35, Z1 + 1.9), 0.72, false)
	_kit.block(node, Vector3(1.8, 1.6, 1.6), Vector3(6.8, 6.3, Z1 + 1.9), 0.72, false)


static func _water_material() -> Material:
	var mat := KIT.PBR.make(&"concrete_dark")
	mat.albedo_color = Color(0.10, 0.16, 0.11)
	mat.roughness = 0.12
	mat.resource_name = "AiguaSeguraProvisional"
	return mat
