class_name ChurchProps
extends RefCounted
## Mobiliari i objectes litúrgics de l'Església de El Raso amb el kit
## Brutalista de Blender (`MansionAssets.spawn_church`) i peces funcionals
## senzilles per a la capella i la sagristia.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const ChurchShellScript := preload("res://scripts/church_shell.gd")

var _world: Node3D
var _shell: ChurchShell
var _rng := RandomNumberGenerator.new()


func _init(world: Node3D, shell: ChurchShell) -> void:
	_world = world
	_shell = shell
	_rng.seed = 20261220


func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, collide := false, scale_f := 1.0, node_name := "") -> Node3D:
	return MANSION_ASSETS.spawn_church(_world, asset, pos, yaw_deg, scale_f, collide, node_name)


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


func build_all() -> void:
	build_nave()
	build_sanctuary()
	build_devotions()
	build_chapel()
	build_sacristy()
	build_lights_and_accents()


# ============================================================================
#  Nau: bancs, confessionaris, pila baptismal i runa
# ============================================================================

func build_nave() -> void:
	var root := _group("Mobiliari")
	for row in range(4):
		var z := 0.5 + float(row) * 3.4
		for sx in [-2.95, 2.95]:
			_hero("pew", Vector3(sx, 0.0, z), 180.0, true)
	_hero("confessional", Vector3(-10.55, 0.0, 12.7), 90.0, true)
	_hero("confessional", Vector3(10.55, 0.0, 12.7), -90.0, true)
	_hero("baptismal_font", Vector3(-4.0, 0.0, 13.4), 0.0, true)
	_hero("holy_water_stoup", Vector3(-2.5, 0.0, 15.3), 0.0, false)
	_hero("holy_water_stoup", Vector3(2.5, 0.0, 15.3), 0.0, false)
	_hero("debris_pile", Vector3(-10.7, 0.0, 14.7), 18.0, false)
	_hero("debris_pile", Vector3(10.7, 0.0, -14.7), 58.0, false)


# ============================================================================
#  Presbiteri: altar, sagrari, crucifix, cadira, ambo i canelobres
# ============================================================================

func build_sanctuary() -> void:
	var root := _group("Presbiteri")
	var sy: float = ChurchShellScript.SANCTUARY_H
	_hero("altar", Vector3(0.0, sy, -12.9), 0.0, true)
	# Sòcol de formigó del sagrari.
	_shell.solid_box(Vector3(0.90, 1.10, 0.72), Vector3(0.0, sy + 0.55, -15.25),
		_shell._concrete_mat, Vector3.ZERO, root)
	_hero("tabernacle", Vector3(0.0, sy + 1.10, -15.25), 0.0, false)
	_hero("crucifix", Vector3(0.0, 6.2, -15.63), 0.0, false)
	_hero("celebrant_chair", Vector3(-3.4, sy, -14.95), 0.0, true)
	_hero("ambo", Vector3(3.0, sy, -11.1), 0.0, true)
	_hero("candelabra", Vector3(-4.5, sy, -11.6), 0.0, true)
	_hero("candelabra", Vector3(4.5, sy, -11.6), 0.0, true)
	for sx in [-1.15, 1.15]:
		_hero("altar_candlestick", Vector3(sx, sy + 1.104, -13.05), 0.0, false)
	# Tauleta de credència amb calze i gerres.
	_credence_table(Vector3(-4.75, sy, -14.75), root)


func _credence_table(pos: Vector3, parent: Node3D) -> void:
	_shell.mesh_box(Vector3(1.0, 0.06, 0.55), pos + Vector3(0, 0.88, 0), _shell._concrete_light_mat, Vector3.ZERO, parent)
	for sx in [-0.42, 0.42]:
		for sz in [-0.21, 0.21]:
			_shell.mesh_box(Vector3(0.06, 0.85, 0.06), pos + Vector3(sx, 0.425, sz), _shell._steel_dark_mat, Vector3.ZERO, parent)
	_shell.mesh_box(Vector3(0.96, 0.035, 0.51), pos + Vector3(0, 0.20, 0), _shell._oak_mat, Vector3.ZERO, parent)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 0.46, 0)
	parent.add_child(body)
	_shell.add_collision(body, Vector3(1.0, 0.92, 0.55))
	# Calze de bronze i dues gerres de vidre.
	var top := pos + Vector3(0, 0.94, 0)
	_shell.mesh_cylinder(0.09, 0.025, top + Vector3(-0.18, 0.02, 0), _shell._bronze_mat, Vector3.ZERO, parent)
	_shell.mesh_cylinder(0.03, 0.14, top + Vector3(-0.18, 0.10, 0), _shell._bronze_mat, Vector3.ZERO, parent)
	_shell.mesh_cylinder(0.085, 0.13, top + Vector3(-0.18, 0.23, 0), _shell._bronze_mat, Vector3.ZERO, parent)
	_shell.mesh_cylinder(0.078, 0.02, top + Vector3(-0.18, 0.30, 0), _shell._dark_mat, Vector3.ZERO, parent)
	for i in range(2):
		_shell.mesh_cylinder(0.055, 0.20, top + Vector3(0.16 + float(i) * 0.16, 0.10, 0.05 - float(i) * 0.10),
			_shell._water_mat, Vector3.ZERO, parent)
		_shell.mesh_cylinder(0.03, 0.05, top + Vector3(0.16 + float(i) * 0.16, 0.225, 0.05 - float(i) * 0.10),
			_shell._water_mat, Vector3.ZERO, parent)


# ============================================================================
#  Devocions: estacions, estàtues, ciris votius i aplics
# ============================================================================

func build_devotions() -> void:
	var root := _group("Devocions")
	for side in [-1, 1]:
		for z in ChurchShellScript.STATION_Z:
			_hero("station_plaque", Vector3(float(side) * 11.78, 1.85, float(z)),
				-90.0 * float(side), false)
	_hero("madonna", Vector3(-10.4, 0.0, -7.8), 90.0, true)
	_hero("christ_statue", Vector3(10.4, 0.0, -7.8), -90.0, true)
	_hero("votive_rack", Vector3(-11.35, 0.0, 10.6), 90.0, true)
	_hero("votive_rack", Vector3(11.35, 0.0, 10.6), -90.0, true)


func build_lights_and_accents() -> void:
	var root := _group("Llums penjades")
	for p in ChurchShellScript.PENDANTS:
		var pos: Vector3 = p
		_hero("nave_pendant", pos, 0.0, false)
	_hero("sanctuary_lamp", ChurchShellScript.SANCTUARY_LAMP_POS, 0.0, false)
	for spec in ChurchShellScript.SCONCES:
		var spos: Vector3 = spec[0]
		var syaw: float = float(spec[1])
		_hero("wall_sconce", spos, syaw, false)


# ============================================================================
#  Capella del Santíssim (ala oest)
# ============================================================================

func build_chapel() -> void:
	var root := _group("Capella")
	# Altar petit de formigó amb drap de lli.
	_shell.solid_box(Vector3(1.70, 0.85, 0.65), Vector3(-10.0, 0.425, -15.35),
		_shell._concrete_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(1.78, 0.06, 0.72), Vector3(-10.0, 0.88, -15.35),
		_shell._terrazzo_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(1.66, 0.016, 0.62), Vector3(-10.0, 0.918, -15.35),
		_shell._bronze_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(1.70, 0.30, 0.03), Vector3(-10.0, 0.76, -15.01),
		_shell._runner_mat, Vector3.ZERO, root)
	_hero("crucifix", Vector3(-10.0, 2.35, -15.72), 0.0, false, 0.28)
	_hero("altar_candlestick", Vector3(-10.55, 0.926, -15.35), 0.0, false)
	_hero("altar_candlestick", Vector3(-9.45, 0.926, -15.35), 0.0, false)
	_hero("votive_rack", Vector3(-11.35, 0.0, -12.8), 90.0, true)


# ============================================================================
#  Sagristia (ala est)
# ============================================================================

func build_sacristy() -> void:
	var root := _group("Sagristia")
	# Armari de vestiments de roure (CH_SacristyCabinet) contra la paret est.
	_hero("sacristy_cabinet", Vector3(11.42, 0.0, -12.6), -90.0, true)
	# Taula de sagristia amb palangana, calze i gerres.
	var tp := Vector3(8.95, 0.0, -15.15)
	_shell.mesh_box(Vector3(1.25, 0.06, 0.56), tp + Vector3(0, 0.88, 0), _shell._concrete_light_mat, Vector3.ZERO, root)
	for sx in [-0.55, 0.55]:
		for sz in [-0.22, 0.22]:
			_shell.mesh_box(Vector3(0.055, 0.85, 0.055), tp + Vector3(sx, 0.425, sz), _shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(1.20, 0.035, 0.51), tp + Vector3(0, 0.22, 0), _shell._oak_mat, Vector3.ZERO, root)
	var tbody := StaticBody3D.new()
	tbody.position = tp + Vector3(0, 0.46, 0)
	root.add_child(tbody)
	_shell.add_collision(tbody, Vector3(1.25, 0.92, 0.56))
	var top := tp + Vector3(0, 0.94, 0)
	_shell.mesh_cylinder(0.22, 0.10, top + Vector3(-0.30, 0.05, 0), _shell._concrete_light_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.19, 0.016, top + Vector3(-0.30, 0.106, 0), _shell._water_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.08, 0.025, top + Vector3(0.22, 0.02, 0), _shell._bronze_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.028, 0.14, top + Vector3(0.22, 0.10, 0), _shell._bronze_mat, Vector3.ZERO, root)
	_shell.mesh_cylinder(0.075, 0.12, top + Vector3(0.22, 0.23, 0), _shell._bronze_mat, Vector3.ZERO, root)
	for i in range(2):
		_shell.mesh_cylinder(0.05, 0.18, top + Vector3(-0.02 + float(i) * 0.10, 0.09, 0.12 - float(i) * 0.24),
			_shell._water_mat, Vector3.ZERO, root)
