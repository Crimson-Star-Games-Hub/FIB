class_name ChurchProps
extends RefCounted
## Mobiliari i objectes litúrgics de l'Església de El Raso amb el kit
## de Blender (`MansionAssets.spawn_church`, `furniture_source/furn_church.py`).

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
	_group("Mobiliari")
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
	_group("Presbiteri")
	var sy: float = ChurchShellScript.SANCTUARY_H
	_hero("altar", Vector3(0.0, sy, -12.9), 0.0, true)
	# El retaule tapa la paret; el sagrari i el Crist hi van al davant.
	var retable := _hero("retable", Vector3(0.0, sy, -15.745), 0.0, false)
	_hero("tabernacle_plinth", Vector3(0.0, sy, -15.02), 0.0, true)
	_hero("tabernacle", Vector3(0.0, sy + 1.10, -15.02), 0.0, false)
	# El Crist va clavat al retaule: en forma part.
	MANSION_ASSETS.spawn_church(retable, "crucifix", Vector3(0.0, 6.10 - sy, 0.125), 0.0, 0.84, false)
	_hero("celebrant_chair", Vector3(-3.4, sy, -14.95), 0.0, true)
	_hero("ambo", Vector3(3.0, sy, -11.1), 0.0, true)
	_hero("candelabra", Vector3(-4.5, sy, -11.6), 0.0, true)
	_hero("candelabra", Vector3(4.5, sy, -11.6), 0.0, true)
	for sx in [-1.15, 1.15]:
		_hero("altar_candlestick", Vector3(sx, sy + 1.104, -13.05), 0.0, false)
	# Tauleta de credència amb calze i gerres.
	_hero("credence_table", Vector3(-4.75, sy, -14.75), 0.0, true)


# ============================================================================
#  Devocions: estacions, estàtues, ciris votius i aplics
# ============================================================================

func build_devotions() -> void:
	_group("Devocions")
	for side in [-1, 1]:
		for z in ChurchShellScript.STATION_Z:
			_hero("station_plaque", Vector3(float(side) * 11.78, 1.85, float(z)),
				-90.0 * float(side), false)
	_hero("madonna", Vector3(-10.4, 0.0, -7.8), 90.0, true)
	_hero("christ_statue", Vector3(10.4, 0.0, -7.8), -90.0, true)
	_hero("votive_rack", Vector3(-11.35, 0.0, 10.6), 90.0, true)
	_hero("votive_rack", Vector3(11.35, 0.0, 10.6), -90.0, true)


func build_lights_and_accents() -> void:
	_group("Llums penjades")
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
	_group("Capella")
	_hero("side_altar", Vector3(-10.0, 0.0, -15.38), 0.0, true)
	_hero("crucifix", Vector3(-10.0, 2.35, -15.72), 0.0, false, 0.28)
	_hero("altar_candlestick", Vector3(-10.55, 0.916, -15.38), 0.0, false)
	_hero("altar_candlestick", Vector3(-9.45, 0.916, -15.38), 0.0, false)
	_hero("votive_rack", Vector3(-11.35, 0.0, -12.8), 90.0, true)


# ============================================================================
#  Sagristia (ala est)
# ============================================================================

func build_sacristy() -> void:
	_group("Sagristia")
	# Armari de vestiments de roure (CH_SacristyCabinet) contra la paret est.
	_hero("sacristy_cabinet", Vector3(11.42, 0.0, -12.6), -90.0, true)
	# Taula de sagristia amb palangana, calze i gerres.
	_hero("sacristy_table", Vector3(8.95, 0.0, -15.15), 0.0, true)
