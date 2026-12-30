class_name CatacumbesProps
extends RefCounted
## Mobiliari i objectes de les Catacumbes de l'Església de El Raso amb el kit
## Brutalista de Blender (`CatacumbesAssets.spawn`) i peces reutilitzades de
## l'Església (`MansionAssets.spawn_church`: crucifix, canelobres, aplics i
## vitrines de ciris). Manté les mateixes zones i posicions de joc.

const ASSETS := preload("res://scripts/catacumbes_assets.gd")
const MANSION := preload("res://scripts/mansion_assets.gd")
const ShellScript := preload("res://scripts/catacumbes_shell.gd")

## Fondària i alçada del jaç dels nínxols respecte del seu origen.
const NICHE_BED := Vector2(0.20, -0.312)
## La volta dels màrtirs, a 5 m de l'eix.
const MARTYRS_LAMP_Y := 5.0

var _world: Node3D
var _shell: CatacumbesShell
var _niche_id := 0


func _init(world: Node3D, shell: CatacumbesShell) -> void:
	_world = world
	_shell = shell


func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, scale_f := 1.0,
		collide := false, node_name := "") -> Node3D:
	return ASSETS.spawn(_world, asset, pos, yaw_deg, scale_f, collide, node_name)


func _church(asset: String, pos: Vector3, yaw_deg := 0.0, scale_f := 1.0,
		collide := false, node_name := "") -> Node3D:
	return MANSION.spawn_church(_world, asset, pos, yaw_deg, scale_f, collide, node_name)


func _group(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	_world.add_child(node)
	return node


func build_all() -> void:
	build_niches()
	build_crypt()
	build_ossuary()
	build_martyrs_chamber()
	build_entry_details()
	build_lamps_and_lights()


# ============================================================================
#  Nínxols (loculi) i ossos
# ============================================================================

func build_niches() -> void:
	var root := _group("Ninxols")
	# Galeria central: dues files de nínxols a cada mur, saltant l'obertura
	# de les cambres laterals (z 4..8).
	for side in [-1.0, 1.0]:
		var wall_x: float = float(side) * 3.0
		var yaw: float = 90.0 if side < 0.0 else -90.0
		for z in [-6.0, -2.5, 1.0, 12.0, 15.0, 18.0]:
			for y in [1.15, 2.55]:
				_niche(root, Vector3(wall_x, y, z), yaw, 1.0)
	# Cripta dels capellans: paret oest, nord i sud (deixant l'absis del sud).
	for z in [4.0, 7.0, 10.0]:
		for y in [1.1, 2.5]:
			_niche(root, Vector3(-13.0, y, z), 90.0, 1.0)
	for x in [-11.5, -9.0, -5.5, -4.0]:
		for y in [1.1, 2.5]:
			_niche(root, Vector3(x, y, 2.0), 0.0, 1.0)
	for x in [-11.5, -4.5]:
		for y in [1.1, 2.5]:
			_niche(root, Vector3(x, y, 12.0), 180.0, 1.0)
	# Osari: paret est (amb el nínxol trencat), nord i sud.
	for z in [4.0, 10.0]:
		for y in [1.1, 2.5]:
			_niche(root, Vector3(13.0, y, z), -90.0, 1.0)
	_niche(root, Vector3(13.0, 1.9, 7.0), -90.0, 0.0, true)
	for x in [4.8, 7.2, 10.4]:
		for y in [1.1, 2.5]:
			_niche(root, Vector3(x, y, 2.0), 0.0, 1.0)
	for x in [5.2, 8.2, 11.2]:
		_niche(root, Vector3(x, 1.9, 12.0), 180.0, 1.0)
	# Cambra dels màrtirs: fons (deixant l'espai central de la creu) i laterals.
	for x in [-6.0, -3.0, 3.0, 6.0]:
		for y in [1.1, 2.5]:
			_niche(root, Vector3(x, y, -20.0), 0.0, 1.0)
	for side in [-1.0, 1.0]:
		var wall_x: float = float(side) * 8.0
		var yaw: float = 90.0 if side < 0.0 else -90.0
		for z in [-18.0, -15.0, -12.0]:
			for y in [1.1, 2.5]:
				_niche(root, Vector3(wall_x, y, z), yaw, 1.0)


## Peça encastada dins del gruix del mur: és obra, no un moble que hi xoqui.
func _inset(asset: String, pos: Vector3, yaw_deg: float, scale_f := 1.0) -> void:
	var node := _hero(asset, pos, yaw_deg, scale_f, false)
	if node != null:
		node.remove_meta(&"fib_asset")


## Col·loca un nínxol (o la variant trencada) i, segons un patró estable,
## ossos a dins, una reixa de ferro o un nínxol buit.
func _niche(parent: Node3D, pos: Vector3, yaw: float, _scale_hint: float,
		force_broken := false) -> void:
	_niche_id += 1
	var id := _niche_id
	var h := (id * 37 + 11) % 100
	var yaw_rad := deg_to_rad(yaw)
	var out := Vector3(sin(yaw_rad), 0.0, cos(yaw_rad))
	if force_broken or h < 14:
		_inset("loculus_broken", pos, yaw)
		if force_broken:
			_hero("rubble", pos + out * 0.75 + Vector3(0, -pos.y, 0), yaw + 25.0, 0.55, false)
		return
	# Prop de la meitat encara conserven la làpida
	if h % 9 < 4:
		_inset("loculus_sealed", pos, yaw)
		return
	_inset("loculus", pos, yaw)
	var bed := pos - out * NICHE_BED.x + Vector3(0.0, NICHE_BED.y, 0.0)
	if h % 5 < 3:
		_inset("bone_stack", bed, yaw + float((id % 3) * 6 - 6), 0.66)
	elif h % 2 == 0:
		# Petit memorial de cera consumida dins el nínxol.
		_inset("candle_stubs", bed, yaw + float((id % 3) * 9 - 9), 0.44)
	if h > 72:
		_inset("grille_bent" if id % 3 == 0 else "grille", pos + out * 0.022, yaw)


# ============================================================================
#  Cripta dels capellans
# ============================================================================

func build_crypt() -> void:
	var root := _group("CriptaCapellans")
	# Tres sarcòfags de pedra: un sencer, el del mig obert i el tercer desgastat.
	_hero("sarcophagus", Vector3(-8.0, 0.0, 3.5), 0.0, 1.0, true)
	_hero("sarcophagus_open", Vector3(-10.0, 0.0, 6.5), 0.0, 1.0, true)
	_hero("sarcophagus_worn", Vector3(-8.0, 0.0, 9.5), 0.0, 1.0, true)
	# Absis de la paret sud: crucifix de bronze (reutilitzat de l'església),
	# dos conjunts d'espelmes, cera consumida i una vitrina de ciris.
	_church("crucifix", Vector3(-8.0, 1.68, 11.97), 180.0, 0.72, false)
	_hero("candle_cluster", Vector3(-9.3, 0.0, 11.35), 0.0, 0.9, false)
	_hero("candle_cluster", Vector3(-6.7, 0.0, 11.35), 0.0, 0.9, false)
	_hero("candle_stubs", Vector3(-8.0, 0.0, 10.74), 12.0, 0.9, false)
	_church("votive_rack", Vector3(-4.25, 0.0, 11.35), 180.0, 1.0, true)
	# Plaques funeràries de pedra i bronze a la paret oest.
	for i in range(3):
		_hero("plaque", Vector3(-12.98, 0.95 + float(i) * 0.80, 5.5), 90.0, 1.0, false)
	# Urnes funeràries (una sencera i una de trencada).
	_hero("urn", Vector3(-4.0, 0.0, 5.4), 25.0, 1.0, false)
	_hero("urn_broken", Vector3(-4.25, 0.0, 9.9), -15.0, 1.0, false)
	# Ossos escampats vora els sarcòfags.
	_hero("bone_scatter", Vector3(-11.2, 0.0, 8.55), 30.0, 1.0, false)
	_hero("bone_scatter", Vector3(-5.9, 0.0, 3.3), 70.0, 0.9, false)
	# Munt de runa al racó nord-est de la cripta.
	_hero("rubble", Vector3(-4.3, 0.0, 2.7), 140.0, 0.55, false)
	# Llums càlides de les espelmes (parpelleig suau).
	_shell.add_light(Vector3(-9.3, 0.55, 11.15), Color(1.0, 0.68, 0.34), 0.55, 5.0, _world, true)
	_shell.add_light(Vector3(-6.7, 0.55, 11.15), Color(1.0, 0.68, 0.34), 0.55, 5.0, _world, true)
	_shell.add_light(Vector3(-8.0, 2.6, 10.6), Color(1.0, 0.62, 0.32), 0.45, 4.5, _world, false)


# ============================================================================
#  Osari
# ============================================================================

func build_ossuary() -> void:
	var root := _group("Osari")
	# Quatre munts d'ossos i calaveres als racons.
	_hero("ossuary_pile", Vector3(5.8, 0.0, 3.6), 20.0, 1.0, false)
	_hero("ossuary_pile", Vector3(11.3, 0.0, 3.4), -30.0, 1.0, false)
	_hero("ossuary_pile", Vector3(5.6, 0.0, 10.7), 70.0, 1.0, false)
	_hero("ossuary_pile", Vector3(10.4, 0.0, 10.5), 200.0, 1.0, false)
	# Altar-reliquiari central amb la capsa de relíquies i ciris.
	_hero("altar_reliquary", Vector3(8.8, 0.0, 7.2), 0.0, 1.0, true)
	_hero("reliquary_box", Vector3(8.8, 1.16, 7.2), 0.0, 1.0, false)
	_hero("candle_cluster", Vector3(6.4, 0.0, 7.2), 90.0, 0.85, false)
	_hero("candle_cluster", Vector3(10.2, 0.0, 5.4), -150.0, 0.8, false)
	# Runa del nínxol trencat, urna trencada, ossos escampats i cera consumida.
	_hero("rubble", Vector3(12.0, 0.0, 8.7), 60.0, 0.7, false)
	_hero("urn_broken", Vector3(4.0, 0.0, 11.4), 10.0, 1.0, false)
	_hero("bone_scatter", Vector3(7.4, 0.0, 9.35), 20.0, 1.0, false)
	_hero("bone_scatter", Vector3(4.0, 0.0, 9.2), -35.0, 0.9, false)
	_hero("candle_stubs", Vector3(8.2, 0.0, 10.3), 15.0, 0.9, false)
	_shell.add_light(Vector3(6.4, 0.55, 7.0), Color(1.0, 0.68, 0.34), 0.5, 4.5, _world, true)
	_shell.add_light(Vector3(10.9, 0.5, 8.9), Color(1.0, 0.68, 0.34), 0.45, 4.5, _world, true)
	_shell.add_light(Vector3(8.8, 2.0, 6.6), Color(1.0, 0.72, 0.42), 0.5, 6.0, _world, false)


# ============================================================================
#  Cambra dels màrtirs
# ============================================================================

func build_martyrs_chamber() -> void:
	var root := _group("CambraMartirs")
	# Tarima (part de `CT_MartyrsRoom`) i altar-reliquiari central.
	_shell.solid(Vector3(4.4, 0.30, 2.8), Vector3(0.0, 0.15, -17.0), root)
	_hero("altar_reliquary", Vector3(0.0, 0.30, -17.0), 0.0, 1.0, true)
	# El reliquiari es pot agafar: tornar-lo al Rector o vendre'l.
	var relic := ItemPickup.new()
	relic.name = "Reliquiari"
	relic.item_id = &"reliquiari"
	relic.persistent_id = &"reliquiari_martirs"
	relic.position = Vector3(0.0, 1.46, -17.0)
	root.add_child(relic)
	# Crucifix presidint el fons i dos canelobres flanquejant l'altar.
	_church("crucifix", Vector3(0.0, 2.55, -19.93), 0.0, 1.05, false)
	_church("candelabra", Vector3(-1.85, 0.30, -16.9), 0.0, 1.0, false)
	_church("candelabra", Vector3(1.85, 0.30, -16.9), 0.0, 1.0, false)
	# Espelmes als peus de l'altar i als costats, amb cera consumida i ossos.
	_hero("candle_cluster", Vector3(-1.35, 0.0, -15.25), 10.0, 0.85, false)
	_hero("candle_cluster", Vector3(1.35, 0.0, -15.25), -10.0, 0.85, false)
	_hero("candle_cluster", Vector3(-4.2, 0.0, -15.4), 40.0, 0.8, false)
	_hero("candle_cluster", Vector3(4.2, 0.0, -15.4), -40.0, 0.8, false)
	_hero("candle_stubs", Vector3(-2.9, 0.0, -14.8), 25.0, 0.9, false)
	_hero("candle_stubs", Vector3(2.7, 0.0, -15.1), -15.0, 0.85, false)
	_hero("bone_scatter", Vector3(-5.8, 0.0, -16.6), 15.0, 1.0, false)
	_hero("bone_scatter", Vector3(6.7, 0.0, -14.0), -25.0, 0.9, false)
	# Bancs de pedra per als fidels.
	for sx in [-4.5, 4.5]:
		for z in [-14.0, -11.5]:
			_hero("stone_bench", Vector3(sx, 0.0, z), 0.0, 1.0, true)
	# Runa, urnes (una de trencada) i ossos escampats als angles.
	_hero("rubble", Vector3(-6.5, 0.0, -18.6), 10.0, 0.8, false)
	_hero("rubble", Vector3(6.5, 0.0, -9.7), 70.0, 0.75, false)
	_hero("urn_broken", Vector3(-7.15, 0.0, -9.45), 25.0, 1.0, false)
	_hero("urn", Vector3(7.15, 0.0, -18.9), -20.0, 1.0, false)
	_hero("bone_scatter", Vector3(2.9, 0.0, -9.4), 15.0, 0.85, false)
	# Llums: càlides de les espelmes, vermellosa sobre el reliquiari i de sala.
	for cpos in [Vector3(-1.35, 0.55, -15.25), Vector3(1.35, 0.55, -15.25),
			Vector3(-4.2, 0.5, -15.35), Vector3(4.2, 0.5, -15.35)]:
		_shell.add_light(cpos, Color(1.0, 0.68, 0.34), 0.55, 5.0, _world, true)
	var martyr_light := OmniLight3D.new()
	martyr_light.position = Vector3(0.0, 2.5, -16.4)
	martyr_light.light_color = Color(1.0, 0.58, 0.28)
	martyr_light.light_energy = 1.5
	martyr_light.omni_range = 8.5
	_world.add_child(martyr_light)
	_shell.flicker_lights.append(martyr_light)
	_shell.flicker_base.append(1.5)
	_shell.add_light(Vector3(-5.0, 3.35, -12.0), Color(1.0, 0.70, 0.40), 1.0, 8.5, _world, false)
	_shell.add_light(Vector3(5.0, 3.35, -12.0), Color(1.0, 0.70, 0.40), 1.0, 8.5, _world, false)


# ============================================================================
#  Detalls de l'entrada i llums penjades
# ============================================================================

func build_entry_details() -> void:
	var root := _group("DetallsEntrada")
	_hero("rubble", Vector3(-2.35, 0.0, 20.6), 35.0, 0.55, false)
	_hero("urn", Vector3(2.45, 0.0, 20.4), 30.0, 1.0, false)
	_shell.add_light(Vector3(0.0, 4.0, 21.0), Color(0.62, 0.74, 0.86), 0.55, 5.5, _world, false)


func build_lamps_and_lights() -> void:
	var root := _group("Llums")
	# Llums d'oli penjades de la galeria i de l'escala d'entrada.
	for z in [-5.0, 4.0, 14.0, 23.0]:
		var ceiling_y: float = CatacumbesShell.GALLERY_H if z < 20.0 else CatacumbesShell.ENTRY_H
		_hero("oil_lamp", Vector3(0.0, ceiling_y, z), 0.0, 1.0, false)
		_shell.add_light(Vector3(0.0, ceiling_y - 1.42, z), Color(1.0, 0.68, 0.32),
			1.15, 9.0, _world, true)
	# Espelmes encastades a les parets de la galeria (alternes).
	for z in [-7.0, 1.0, 10.0, 17.0]:
		_hero("candle_cluster", Vector3(-2.6, 0.0, z), 90.0, 0.75, false)
		_shell.add_light(Vector3(-2.35, 0.5, z), Color(1.0, 0.68, 0.32), 0.5, 4.5, _world, true)
	for z in [-6.0, 2.0, 11.0, 18.0]:
		_hero("candle_cluster", Vector3(2.6, 0.0, z), -90.0, 0.75, false)
	# Una llàntia per cambra i dues als màrtirs, a la clau o al flanc de la volta.
	for pos in [Vector3(-8.0, CatacumbesShell.CHAMBER_H, 7.0), Vector3(8.0, CatacumbesShell.CHAMBER_H, 7.0), Vector3(-5.0, MARTYRS_LAMP_Y, -12.0), Vector3(5.0, MARTYRS_LAMP_Y, -12.0)]:
		_hero("oil_lamp", pos, 0.0, 1.0, false)
	_shell.add_light(Vector3(-8.0, 2.9, 7.0), Color(1.0, 0.72, 0.44), 1.15, 9.5, _world, false)
	_shell.add_light(Vector3(8.0, 2.9, 7.0), Color(1.0, 0.72, 0.44), 1.15, 9.5, _world, false)
	# Aplics reutilitzats de l'església amb la seva llum càlida.
	var sconces := [
		[Vector3(-2.835, 2.35, -4.25), 90.0, true],
		[Vector3(2.835, 2.35, 13.5), -90.0, true],
		[Vector3(-12.99, 2.1, 8.5), 90.0, false],
		[Vector3(12.99, 2.1, 5.5), -90.0, false],
		[Vector3(-7.815, 2.4, -16.5), 90.0, true],
		[Vector3(7.815, 2.4, -13.5), -90.0, true],
	]
	for spec in sconces:
		var pos: Vector3 = spec[0]
		var yaw: float = float(spec[1])
		_church("wall_sconce", pos, yaw, 1.0, false)
		if bool(spec[2]):
			var out := Vector3(sin(deg_to_rad(yaw)), 0.0, cos(deg_to_rad(yaw)))
			_shell.add_light(pos + out * 0.35, Color(1.0, 0.72, 0.40), 0.65, 6.0, _world, true)
