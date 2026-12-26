extends Node3D
## Interior del **Coso** (plaça de toros de Ciudad Caos), feu de la Gran Horda
## a la ciutat. Arena circular de sorra envoltada d'una barrera de fusta, graons
## de pedra i un anell de maó amb arquivoltes, amb el palco d'El Mayoral al
## nord, gàbies i estaques de cranis. El jugador entra pel túnel sud, on hi ha
## la porta de tornada al Casco Viejo.
##
## Coordenades: centre de l'arena a (0, 0, 0), radi interior de la barrera
## 10,35 m, anell exterior 15,2 m. Arribada a (0, 0,2, 13,0) mirant al nord.

const BUILDER_SCRIPT := preload("res://scripts/caos_casco_builder.gd")
const TERRAIN_SCRIPT := preload("res://scripts/caos_district_terrain.gd")
const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const ARENA_RADIUS := 10.35
const OUTER_RADIUS := 15.2
const OUTER_WALL_HEIGHT := 7.0
const OUTER_SEGMENTS := 32
const STAND_SEGMENTS := 24
const TUNNEL_HALF_W := 1.6
const TUNNEL_Z_BACK := 15.9
const TUNNEL_H := 3.6
const DOOR_Z := 15.82
## [radi, alçada del graó]
const STANDS := [[11.2, 1.15], [12.5, 2.15], [13.8, 3.15]]

## [x, z, gir]
const TORCH_POSTS := [
	[-5.8, -5.8, 45.0], [5.8, -5.8, -45.0],
	[-5.8, 5.8, 135.0], [5.8, 5.8, -135.0],
]
## [asset, x, z, gir, escala] — allunyats de la barrera i de les torxes.
const ARENA_PROPS := [
	["crate", -6.6, 1.4, 14.0, 0.95],
	["crate", -6.0, 2.2, -22.0, 0.85],
	["barrel", -7.0, 0.3, 0.0, 1.0],
	["crate", 6.6, 1.4, 31.0, 0.9],
	["crate", 6.0, 2.2, -10.0, 0.85],
	["barrel", 7.0, 0.3, 0.0, 1.0],
]
const CAGE_POS := Vector3(-5.8, 0.0, -3.5)

var _b


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_terrain()
	_build_outer_ring()
	_build_stands()
	_build_barrier()
	_build_tunnel_and_door()
	_build_palco()
	_build_props_and_torches()
	StaticBatcherScript.bake_deferred(self)


func _build_terrain() -> void:
	TERRAIN_SCRIPT.build(self, {
		"half_x": 17.0, "z0": -17.0, "z1": 17.0, "grid_step": 2.0,
		"node_name": "TerraCoso", "collision_name": "ColisioTerraCoso",
		"rects": [[-17.0, -17.0, 17.0, 17.0]],
		"surface_a": {"id": "camp_clearing", "tint": Color(0.47, 0.37, 0.24), "roughness": 0.96},
		"surface_b": {"id": "stone", "tint": Color(0.3, 0.27, 0.23), "roughness": 0.9},
		"uv_a": Vector3.ONE * 0.22, "uv_b": Vector3.ONE * 0.26,
	})


func _build_outer_ring() -> void:
	var node := Node3D.new()
	node.name = "AnellExteriorCoso"
	add_child(node)
	var brick: Material = _b.mat("brick")
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var r_mid := OUTER_RADIUS - 0.4
	var seg_len := 2.0 * (OUTER_RADIUS - 0.8) * tan(PI / float(OUTER_SEGMENTS)) * 0.97
	for i in range(OUTER_SEGMENTS):
		var a := TAU * float(i) / float(OUTER_SEGMENTS)
		var dir := Vector3(sin(a), 0.0, cos(a))
		# Obertura sud per al túnel d'entrada (tres trams).
		if cos(a) > 0.86 and absf(sin(a)) < 0.28:
			continue
		var p := dir * r_mid
		_b.add_mesh_box(Vector3(seg_len, OUTER_WALL_HEIGHT, 0.8),
			Vector3(p.x, OUTER_WALL_HEIGHT * 0.5, p.z), brick, Vector3(0.0, a, 0.0), node)
		_b.add_mesh_box(Vector3(seg_len + 0.05, 0.62, 1.15),
			Vector3(p.x, OUTER_WALL_HEIGHT + 0.31, p.z), stone, Vector3(0.0, a, 0.0), node)
		_b.add_mesh_box(Vector3(seg_len + 0.04, 0.9, 1.0),
			Vector3(p.x, 0.45, p.z), stone_dark, Vector3(0.0, a, 0.0), node)
		# Pilastres interiors cada dues seccions.
		if i % 2 == 0 and not (cos(a) > 0.8 and absf(sin(a)) < 0.38):
			var pp := dir * (r_mid - 0.55)
			_b.add_mesh_box(Vector3(0.55, OUTER_WALL_HEIGHT - 0.9, 0.34),
				Vector3(pp.x, OUTER_WALL_HEIGHT * 0.5 + 0.2, pp.z), stone_dark,
				Vector3(0.0, a, 0.0), node)
	# Arc de maó cec sobre el túnel per tancar la visual del sud.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(2.9, OUTER_WALL_HEIGHT, 0.9),
			Vector3(side * 2.95, OUTER_WALL_HEIGHT * 0.5, OUTER_RADIUS - 0.55),
			brick, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(3.2, 3.0, 0.9),
		Vector3(0.0, 5.5, OUTER_RADIUS - 0.55), brick, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(9.4, 0.5, 1.15),
		Vector3(0.0, OUTER_WALL_HEIGHT + 0.25, OUTER_RADIUS - 0.55), stone, Vector3.ZERO, node)


func _build_stands() -> void:
	var node := Node3D.new()
	node.name = "GradasCoso"
	add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	for tier in range(STANDS.size()):
		var r := float(STANDS[tier][0])
		var h := float(STANDS[tier][1])
		var depth := 1.3
		var seg_len := 2.0 * (r - depth * 0.5) * tan(PI / float(STAND_SEGMENTS)) * 0.96
		var mat: Material = stone if tier % 2 == 0 else stone_dark
		for i in range(STAND_SEGMENTS):
			var a := TAU * float(i) / float(STAND_SEGMENTS)
			var dir := Vector3(sin(a), 0.0, cos(a))
			# Deixa el passadís del túnel lliure al sud.
			if cos(a) > 0.82 and absf(sin(a)) < 0.32:
				continue
			var p := dir * r
			_b.add_mesh_box(Vector3(seg_len, h, depth),
				Vector3(p.x, h * 0.5, p.z), mat, Vector3(0.0, a, 0.0), node)


func _build_barrier() -> void:
	var node := Node3D.new()
	node.name = "BarreraArena"
	add_child(node)
	var wood: Material = _b.mat("wood_dark")
	var stone_dark: Material = _b.mat("limestone_dark")
	var iron: Material = _b.mat("wrought_iron")
	var seg_count := 24
	var seg_len := 2.0 * (ARENA_RADIUS - 0.18) * tan(PI / float(seg_count)) * 0.95
	for i in range(seg_count):
		var a := TAU * float(i) / float(seg_count)
		var dir := Vector3(sin(a), 0.0, cos(a))
		# Obertura sud cap al túnel.
		if i == 0:
			continue
		var p := dir * ARENA_RADIUS
		_b.add_mesh_box(Vector3(seg_len, 1.25, 0.35),
			Vector3(p.x, 0.625, p.z), wood, Vector3(0.0, a, 0.0), node)
		_b.add_mesh_box(Vector3(seg_len + 0.02, 0.12, 0.45),
			Vector3(p.x, 1.32, p.z), stone_dark, Vector3(0.0, a, 0.0), node)
		_b.add_collision_box(node, Vector3(seg_len, 1.4, 0.4),
			Vector3(p.x, 0.7, p.z), a, "ColisioBarreraCoso")
		if i % 3 == 0:
			var pp := dir * (ARENA_RADIUS - 0.18)
			_b.add_mesh_box(Vector3(0.22, 1.75, 0.22),
				Vector3(pp.x, 0.875, pp.z), iron, Vector3(0.0, a, 0.0), node)
	# Llinda d'entrada a l'arena (arc de fusta).
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.3, 2.7, 0.35),
			Vector3(side * 1.55, 1.35, ARENA_RADIUS + 0.1), wood, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(3.4, 0.32, 0.4), Vector3(0.0, 2.82, ARENA_RADIUS + 0.1),
		wood, Vector3.ZERO, node)


func _build_tunnel_and_door() -> void:
	var node := Node3D.new()
	node.name = "TunelEntradaCoso"
	add_child(node)
	var brick: Material = _b.mat("brick")
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var dark: Material = _b.mat("charcoal")
	var wood: Material = _b.mat("wood_dark")
	var tunnel_len := TUNNEL_Z_BACK - 9.8
	var z_mid := 9.8 + tunnel_len * 0.5
	for side: float in [-1.0, 1.0]:
		var wx := side * (TUNNEL_HALF_W + 0.25)
		_b.add_mesh_box(Vector3(0.5, TUNNEL_H, tunnel_len + 0.4),
			Vector3(wx, TUNNEL_H * 0.5, z_mid), brick, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.5, TUNNEL_H + 0.2, tunnel_len + 0.4),
			Vector3(wx, TUNNEL_H * 0.5, z_mid), 0.0, "ColisioTunelCoso")
	# Sostre del túnel.
	_b.add_mesh_box(Vector3(TUNNEL_HALF_W * 2.0 + 1.0, 0.25, tunnel_len + 0.4),
		Vector3(0.0, TUNNEL_H + 0.12, z_mid), stone_dark, Vector3.ZERO, node)
	# Paret del fons amb obertura per a la porta (una mica més ampla i alta que
	# el túnel perquè no coincideixin cares).
	var door_w := 2.1
	var door_h := 2.8
	var back_h := 4.0
	var back_z := TUNNEL_Z_BACK + 0.25
	var side_w := TUNNEL_HALF_W + 0.55 - door_w * 0.5
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(side_w, back_h, 0.5),
			Vector3(side * (door_w * 0.5 + side_w * 0.5), back_h * 0.5, back_z),
			stone, Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(side_w, back_h, 0.5),
			Vector3(side * (door_w * 0.5 + side_w * 0.5), back_h * 0.5, back_z),
			0.0, "ColisioPortaCoso")
	var lintel_h := back_h - door_h
	_b.add_mesh_box(Vector3(door_w + 0.2, lintel_h, 0.5),
		Vector3(0.0, door_h + lintel_h * 0.5, back_z), stone, Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(door_w + 0.2, lintel_h, 0.5),
		Vector3(0.0, door_h + lintel_h * 0.5, back_z), 0.0, "ColisioLlindaCoso")
	# Marc de pedra i buit fosc darrere la porta.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.22, door_h + 0.25, 0.32),
			Vector3(side * (door_w * 0.5 + 0.1), (door_h + 0.25) * 0.5, back_z - 0.32),
			stone_dark, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(door_w + 0.45, 0.24, 0.34),
		Vector3(0.0, door_h + 0.12, back_z - 0.32), stone_dark, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(door_w + 0.3, door_h + 0.2, 0.12),
		Vector3(0.0, door_h * 0.5, back_z + 0.35), dark, Vector3.ZERO, node)
	# Porta funcional cap al Casco Viejo.
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaCoso"
	door.width = door_w
	door.height = door_h
	door.position = Vector3(0.0, 1.4, DOOR_Z)
	door.panel_material = wood
	door.scene_path = SceneTransitionsScript.scene_path("caos_casco")
	door.transition_title = "CASCO VIEJO"
	door.arrival_id = &"caos_casco_from_coso"
	door.prompt_text = "Sortir al Casco Viejo [E]"
	node.add_child(door)
	# Teles i estaques a l'entrada del túnel.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.45, 1.5, 0.05),
			Vector3(side * (TUNNEL_HALF_W - 0.02), 2.2, 12.4 + side * 0.8),
			_b.mat("red"), Vector3.ZERO, node)


func _build_palco() -> void:
	var node := Node3D.new()
	node.name = "PalcoMayoral"
	add_child(node)
	var wood: Material = _b.mat("wood_dark")
	var stone_dark: Material = _b.mat("limestone_dark")
	var red: Material = _b.mat("red")
	# Tarima en gradinada dins l'arena, al nord.
	_b.add_mesh_box(Vector3(3.2, 0.26, 2.2), Vector3(0.0, 0.13, -8.9), stone_dark,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(3.2, 0.26, 2.2), Vector3(0.0, 0.13, -8.9), 0.0,
		"ColisioPalcoCoso")
	_b.add_mesh_box(Vector3(3.3, 0.12, 0.35), Vector3(0.0, 0.32, -7.9), wood,
		Vector3.ZERO, node)
	# Tron de fusta amb drap vermell.
	_b.add_mesh_box(Vector3(1.25, 1.55, 0.18), Vector3(0.0, 1.05, -9.72), wood,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(1.05, 1.2, 0.06), Vector3(0.0, 1.08, -9.61), red,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(1.35, 0.7, 0.32), Vector3(0.0, 0.62, -9.75), wood,
		Vector3.ZERO, node)
	# Dos penjolls vermells als pals del palco.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.14, 3.2, 0.14),
			Vector3(side * 1.75, 1.6, -9.6), wood, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.5, 1.3, 0.05),
			Vector3(side * 1.45, 2.45, -9.55), red, Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.3, 0.3, 0.3),
			Vector3(side * 1.75, 3.3, -9.6), stone_dark, Vector3(0.45, 0.4, 0.0), node)
	# Graons laterals per pujar-hi.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.6, 0.13, 1.0),
			Vector3(side * 1.9, 0.07, -8.2), stone_dark, Vector3.ZERO, node)


func _build_props_and_torches() -> void:
	var node := Node3D.new()
	node.name = "PropsCoso"
	add_child(node)
	# Torxes de flama al voltant de l'arena i del palco.
	for i in range(TORCH_POSTS.size()):
		var spec: Array = TORCH_POSTS[i]
		var p := Vector3(float(spec[0]), 0.0, float(spec[1]))
		var yaw := float(spec[2])
		_b.camp("torch_post", p, yaw, 1.0, false, "TorxaCoso%d" % i, node)
		CAMP_FIRE.add_light(node, p + Vector3(0.1, 3.0, 0.04), Color(1.0, 0.56, 0.26),
			3.3, 16.0, i == 0, false, float(i) * 0.9, "LlumTorxaCoso%d" % i)
		CAMP_FIRE.add_flame(node, p + Vector3(0.1, 2.73, -0.03), 1.0,
			float(i) * 1.3, "FlamaTorxaCoso%d" % i)
	# Gàbia penjant i presoner al costat.
	_b.camp("hanging_cage", CAGE_POS, 15.0, 1.0, false, "GabiaCoso", node)
	# Estaques de cranis i restes, allunyades de la barrera.
	for i in range(6):
		var a := deg_to_rad(30.0 + float(i) * 60.0)
		var r := 8.7
		_b.camp("skull_pike", Vector3(sin(a) * r, 0.0, cos(a) * r), rad_to_deg(a),
			0.9, false, "EstacaCoso%d" % i, node)
	# Caixes, barrils i ferralla fora del passadís central.
	for spec in ARENA_PROPS:
		_b.raso(String(spec[0]), Vector3(float(spec[1]), 0.0, float(spec[2])),
			float(spec[3]), float(spec[4]), true, "PropCoso", node)
	_b.camp("scrap_pile", Vector3(-6.2, 0.0, -0.9), 25.0, 0.75, false, "FerrallaCoso", node)
	_b.camp("scrap_pile", Vector3(6.0, 0.0, -1.0), -35.0, 0.72, false, "FerrallaCoso2", node)
	# Bancs de fusta per als qui guaiten la lluita.
	for spec in [[-3.5, 4.8, 20.0], [3.5, 4.8, -20.0], [-1.2, -6.3, 180.0]]:
		_b.raso("bench", Vector3(float(spec[0]), 0.0, float(spec[1])), float(spec[2]),
			1.0, true, "BancCoso", node)
	# Caps de biga i corda de la gàbia.
	var iron: Material = _b.mat("wrought_iron")
	_b.add_mesh_box(Vector3(0.08, 7.5, 0.08), Vector3(CAGE_POS.x, 6.5, CAGE_POS.z), iron,
		Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(0.1, 7.4, 0.1), Vector3(6.4, 6.4, -5.2), iron,
		Vector3.ZERO, node)
