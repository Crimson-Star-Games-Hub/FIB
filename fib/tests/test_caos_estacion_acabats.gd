extends McpTestSuite
## Proves dels **acabats de La Estación** (fase 5 de Ciudad Caos 2.0): estació,
## vies, vagons, dipòsit, tallers i cotes. El que comparteix amb els altres
## districtes ho comprova `test_caos_facanes.gd`.

const BUILDING := preload("res://scripts/caos_estacion_edificio.gd")
const TRACKS := preload("res://scripts/caos_estacion_tracks.gd")
const WAGONS := preload("res://scripts/caos_estacion_wagons.gd")
const TANK := preload("res://scripts/caos_estacion_tank.gd")
const NAVES := preload("res://scripts/caos_estacion_naves.gd")
const CANOPY := preload("res://scripts/caos_estacion_canopy.gd")
const STREET := preload("res://scripts/caos_estacion_street.gd")
const BUILDER := preload("res://scripts/caos_estacion_builder.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")

const WAGON_NAMES := ["FurgoVermell", "FurgoNegre", "FurgoVerd", "CisternaVerd", "CotxePassatgers", "PlataformaCàrrega", "PlataformaFerros"]
## El que el jugador pot trepitjar sense fer un esglaó.
const STEP := 0.12


func suite_name() -> String:
	return "caos_estacion_acabats"


func _world() -> Node3D:
	var world := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(world)
	track(world)
	return world


func _bounds(node: Node3D) -> AABB:
	var out := AABB()
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mi.global_transform * mi.get_aabb()
		out = box if out.size == Vector3.ZERO else out.merge(box)
	return out


## Cap material pla: tot surt de les peces compartides o dels atles.
func test_nothing_is_left_grey() -> void:
	var world := _world()
	BUILDING.new(BUILDER.new(world)).build(world)
	NAVES.new(BUILDER.new(world)).build(world)
	var seen := 0
	for mi: MeshInstance3D in world.find_children("*", "MeshInstance3D", true, false):
		if mi.material_override is StandardMaterial3D and mi.name.contains("_obra"):
			seen += 1
			assert_true((mi.material_override as StandardMaterial3D).albedo_texture != null, "%s és d'un color pla" % mi.name)
	assert_gt(seen, 5, "No s'ha construït l'estació")


## Pel mig de l'edifici s'hi passa dret: cap col·lisió dins de l'arc.
func test_the_station_arch_is_open() -> void:
	var world := _world()
	BUILDING.new(BUILDER.new(world)).build(world)
	var free := AABB(Vector3(-2.5, 0.2, BUILDING.NORTH_Z - 1.5), Vector3(5.0, 2.2, BUILDING.SOUTH_Z - BUILDING.NORTH_Z + 3.0))
	for shape: CollisionShape3D in world.find_children("*", "CollisionShape3D", true, false):
		if shape.get_parent() is Area3D or not (shape.shape is BoxShape3D):
			continue
		var size := (shape.shape as BoxShape3D).size
		assert_false((shape.global_transform * AABB(-size * 0.5, size)).intersects(free), "%s tapa el pas" % shape.get_parent().name)


## Les dotze són a dalt i les tres a la dreta de qui el mira.
func test_the_clock_reads_from_outside() -> void:
	var world := _world()
	var mesh = MESH.new(world, "Rellotge", MATERIALS.pieces())
	var facing := Basis(Vector3.UP, PI)
	BUILDING.clock(mesh, Vector3.ZERO, facing, 1.0)
	mesh.commit()
	var box := _bounds(world)
	assert_true(box.position.z < -0.15, "L'esfera ha de sortir cap enfora")
	assert_true(box.end.z < 0.08, "El rellotge travessa la paret")
	assert_true(absf(box.size.x - box.size.y) < 0.05, "L'esfera ha de ser rodona")


## Balast, travesses i carrils a cotes creixents, i el pas de taulons s'hi trepitja.
func test_tracks_can_be_crossed_on_foot() -> void:
	var levels: Array[float] = [TRACKS.BED_Y, TRACKS.BALLAST_TOP, TRACKS.SLEEPER_TOP, TRACKS.BOARD_TOP, TRACKS.RAIL_TOP]
	for i in range(1, levels.size()):
		assert_gt(levels[i], levels[i - 1], "Les cotes de la via han de créixer")
	assert_true(TRACKS.RAIL_TOP < STEP, "Els carrils farien ensopegar")
	assert_true(STREET.EDGE_Y < STEP, "La vora de l'andana faria ensopegar")


## Set vagons sòlids, tots damunt d'una via i lluny del pas de vianants.
func test_wagons_stand_on_the_tracks() -> void:
	var world := _world()
	await WAGONS.new(BUILDER.new(world)).build(world)
	for id: String in WAGON_NAMES:
		var wagon := world.find_child(id, true, false) as Node3D
		assert_true(wagon != null, "Falta %s" % id)
		if wagon == null:
			continue
		assert_true(TRACKS.TRACKS.any(func(z: float) -> bool: return is_equal_approx(z, wagon.position.z)), "%s és fora de la via" % id)
		assert_eq(wagon.find_children("ColisioVago*", "", true, false).size(), 1, "%s no és sòlid" % id)
		var box := _bounds(wagon)
		assert_true(box.position.y > -0.05 and box.end.y < 4.6, "%s: alçada %.2f" % [id, box.end.y])
		assert_true(box.position.x > TRACKS.CROSSING_HALF + 0.5 or box.end.x < -TRACKS.CROSSING_HALF - 0.5, "%s tapa el pas" % id)


func test_the_tunnel_closes_the_west_end() -> void:
	assert_true(TRACKS.TUNNEL_X > TRACKS.TRACK_X.x, "Les vies han d'entrar a la boca")
	assert_true(TRACKS.TUNNEL_DARK < TRACKS.TUNNEL_DEEP, "El fons fosc surt per darrere")
	for z: float in TRACKS.TRACKS:
		assert_true(z > TRACKS.TUNNEL_Z.x and z < TRACKS.TUNNEL_Z.y, "La via %.0f no passa per la boca" % z)


## El dipòsit es veu per sobre de la marquesina i el mural hi dona la volta sense tall.
func test_the_water_tank_is_a_landmark() -> void:
	var world := _world()
	TANK.build(BUILDER.new(world), world, Vector3.ZERO)
	var box := _bounds(world)
	assert_true(box.end.y > CANOPY.RIDGE_Y * 2.0 and box.end.y < 24.0, "El dipòsit fa %.1f m" % box.end.y)
	assert_gt(world.find_children("Colisio*", "", true, false).size(), 0, "El dipòsit no té col·lisió")
	var mural := load(MATERIALS.TEX_ESTACION + "tank.png") as Texture2D
	assert_eq([mural.get_width(), mural.get_height()], [2048, 1024], "El mural ha canviat de mida")


## Els caps plans de les peces tornejades tenen la normal de l'eix.
func test_flat_caps_are_shaded_flat() -> void:
	var world := _world()
	var mesh = MESH.new(world, "Disc", MATERIALS.pieces())
	STONE.spin(mesh, &"metall", Vector3.ZERO, Vector3.BACK, [[1.0, 0.0], [1.0, 1.0], [0.01, 1.01]], Color.WHITE, 12)
	mesh.commit()
	var mi := world.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var arrays := mi.mesh.surface_get_arrays(0)
	var flat := 0
	for n: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		flat += int(n.z > 0.98)
	assert_gt(flat, 20, "El cap del disc encara fa ombra de con")
