extends RefCounted
## **Mercado de la Chapa**: el cor d'El Arrabal. Un cobert de xapa ondulada i
## encavallades soldades a trossos (`caos_scrap.gd`), amb parades de carrer, prestatgeries, caixes de fruita, barrils i una foguera on es
## reparteixen les notícies. Els materials i els assets surten del builder del
## districte (`caos_arrabal_builder.gd`).

const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")

const FIRE_LIGHT := Color(1.0, 0.56, 0.26)
const CANOPY_POS := Vector3(-14.0, 0.0, 4.5)
const COLUMN_OFFSET := Vector2(8.0, 6.5)
const COLUMN_SIZE := Vector3(0.62, 4.6, 0.62)
## Naus del cobert, de ponent a llevant: [x0, x1, alçada afegida].
const BAYS := [[-24.4, -17.3, 0.0], [-17.5, -10.5, 0.72], [-10.7, -3.6, 0.14]]
const ROOF_Z := Vector2(-3.5, 12.5)
## Alçada de la coberta a les vores nord i sud.
const ROOF_Y := Vector2(5.62, 5.06)
const TRUSS := 0.55
const GAPS := 0.03
## Parades de carrer: [x, z, graus, color de `SCRAP.CLOTHS`].
const STREET_STALLS := [
	[-21.6, -7.3, 4.0, 1], [-17.9, -7.5, -3.0, 2], [-10.4, -7.4, 2.0, 3], [-21.7, 14.6, -6.0, 4], [-5.7, 14.6, 86.0, 1],
]
## Garlandes de bombetes: [d'on, on, panxa].
const STRINGS := [
	[Vector3(-22.0, 4.7, -1.9), Vector3(-6.0, 4.7, -1.9), 0.35], [Vector3(-22.0, 4.55, 5.0), Vector3(-6.0, 4.55, 5.0), 0.45],
	[Vector3(-22.0, 4.35, 11.2), Vector3(-6.0, 4.35, 11.2), 0.35], [Vector3(-6.0, 4.6, 11.2), Vector3(8.3, 5.4, 14.6), 0.8],
	[Vector3(-22.0, 4.5, 11.2), Vector3(-27.6, 4.7, 17.4), 0.5],
]
## Llum que fan les garlandes de nit.
const BULB_LIGHTS := [Vector3(-18.5, 4.0, 0.6), Vector3(-9.5, 4.0, 5.4)]
const BULB_COLOR := Color(1.0, 0.76, 0.46)
const BULB_ENERGY := 1.7
const BULB_RANGE := 11.0
const FIRE_POS := Vector3(-14.0, 0.0, 16.4)

## [x, z, yaw]
const STALLS := [
	[-19.6, 3.2, 0.35],
	[-19.2, 8.1, -0.25],
	[-8.4, 3.4, 3.45],
	[-8.8, 8.2, 2.85],
]

## [asset, x, z, yaw, escala]
const PRODUCE := [
	["produce_crate", -17.4, 4.8, 12.0, 1.0],
	["produce_crate", -18.0, 6.6, -18.0, 0.95],
	["produce_crate", -10.3, 4.9, 22.0, 1.0],
	["produce_crate", -10.6, 6.9, -8.0, 0.95],
	["produce_crate", -15.2, 10.9, 34.0, 1.0],
	["crate", -22.0, 4.6, 16.0, 1.0],
	["crate", -21.7, 6.8, -22.0, 0.92],
	["barrel", -23.2, 9.7, 0.0, 1.0],
	["barrel", -4.4, 10.8, 28.0, 1.0],
	["barrel", -3.6, 4.2, 0.0, 1.0],
	["crate", -25.6, 10.6, 10.0, 1.0],
]

## [x, z, yaw]
const BENCHES := [
	[-17.4, 18.4, 26.0],
	[-10.4, 18.2, -28.0],
	[-14.2, 20.4, 0.0],
]


func _init(builder) -> void:
	_b = builder


var _b


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "MercadoDeLaChapa"
	parent.add_child(root)
	_build_canopy(root)
	await _b.respira()
	_build_stalls(root)
	await _b.respira()
	_build_street_stalls(root)
	await _b.respira()
	_build_produce(root)
	await _b.respira()
	_build_fire(root)
	await _b.respira()
	_build_sign(root)
	await _b.respira()


func _build_canopy(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MarquesinaMercado"
	root.add_child(node)
	var mesh = MESH.new(node, "Cobert", MATERIALS.pieces())
	var rng := RandomNumberGenerator.new()
	rng.seed = 1971
	for z: float in [CANOPY_POS.z - COLUMN_OFFSET.y, CANOPY_POS.z + COLUMN_OFFSET.y]:
		var y := _roof_y(z) - TRUSS - 0.10
		SCRAP.truss(mesh, Vector3(BAYS[0][0] + 0.1, y, z), Vector3(BAYS[2][1] - 0.1, y, z), TRUSS)
		for x: float in [CANOPY_POS.x - COLUMN_OFFSET.x, CANOPY_POS.x + COLUMN_OFFSET.x]:
			SCRAP.lattice_post(mesh, Vector3(x, 0.0, z), y + 0.02)
	for bay: Array in BAYS:
		var lift: float = bay[2]
		for x: float in [bay[0] + 0.12, (bay[0] + bay[1]) * 0.5, bay[1] - 0.12]:
			SCRAP.truss(mesh, Vector3(x, ROOF_Y.y + lift - 0.30, ROOF_Z.y - 0.05), Vector3(x, ROOF_Y.x + lift - 0.30, ROOF_Z.x + 0.05), 0.24)
			for z: float in [CANOPY_POS.z - COLUMN_OFFSET.y, CANOPY_POS.z + COLUMN_OFFSET.y]:
				mesh.rod(&"xapa", Vector3(x, _roof_y(z) - 0.16, z), Vector3(x, _roof_y(z) + lift - 0.02, z), 0.03, SCRAP.STEEL, 5)
		SCRAP.patchwork(mesh, Vector3(bay[0], ROOF_Y.y + lift, ROOF_Z.y), Vector3.RIGHT * (bay[1] - bay[0]),
			Vector3(0.0, ROOF_Y.x - ROOF_Y.y, ROOF_Z.x - ROOF_Z.y), rng, GAPS)
	for s: Array in STRINGS:
		SCRAP.bulbs(mesh, s[0], s[1], s[2])
	mesh.commit()
	for p: Vector3 in BULB_LIGHTS:
		var light := OmniLight3D.new()
		light.name = "LlumBombetes"
		light.position = p
		light.light_color = BULB_COLOR
		light.light_energy = BULB_ENERGY
		light.omni_range = BULB_RANGE
		light.shadow_enabled = false
		root.add_child(light)
		_b.night_lights.append({"light": light, "energy": BULB_ENERGY, "range": BULB_RANGE})
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var cp := Vector3(
				CANOPY_POS.x + sx * COLUMN_OFFSET.x, 0.0,
				CANOPY_POS.z + sz * COLUMN_OFFSET.y)
			_b.add_collision_box(root, COLUMN_SIZE, cp + Vector3(0.0, COLUMN_SIZE.y * 0.5, 0.0),
				0.0, "ColisioColumnaMercat")


static func _roof_y(z: float) -> float:
	return lerpf(ROOF_Y.x, ROOF_Y.y, inverse_lerp(ROOF_Z.x, ROOF_Z.y, z))


func _build_street_stalls(root: Node3D) -> void:
	var mesh = MESH.new(root, "ParadesCarrer", MATERIALS.pieces())
	var rng := RandomNumberGenerator.new()
	rng.seed = 1972
	for s: Array in STREET_STALLS:
		var turn := deg_to_rad(float(s[2]))
		var pos := Vector3(s[0], 0.0, s[1])
		var size := SCRAP.stall(mesh, pos, Basis(Vector3.UP, turn), SCRAP.CLOTHS[s[3]], rng)
		_b.add_collision_box(root, size, pos + Vector3.UP * size.y * 0.5, turn, "ColisioParadaCarrer")
	mesh.commit()


func _build_stalls(root: Node3D) -> void:
	for i in range(STALLS.size()):
		var spec: Array = STALLS[i]
		var pos := Vector3(float(spec[0]), 0.0, float(spec[1]))
		_b.raso("market_stall", pos, float(spec[2]), 1.0, true, "ParadaMercat%d" % i, root)
	# Prestatgeries contra la vora oest de la plaça, mirant cap al passadís.
	_b.raso("market_shelf", Vector3(-25.6, 0.0, 2.4), 90.0, 1.0, true, "PrestatgerMercatA", root)
	_b.raso("market_shelf", Vector3(-25.6, 0.0, 5.4), 90.0, 1.0, true, "PrestatgerMercatB", root)


func _build_produce(root: Node3D) -> void:
	for i in range(PRODUCE.size()):
		var spec: Array = PRODUCE[i]
		_b.raso(String(spec[0]),
			Vector3(float(spec[1]), 0.0, float(spec[2])),
			float(spec[3]), float(spec[4]), true, "GènereMercat%d" % i, root)


func _build_fire(root: Node3D) -> void:
	var gy := FIRE_POS.y
	_b.camp("fire_pit", Vector3(FIRE_POS.x, gy, FIRE_POS.z), 18.0, 1.05, false,
		"FogueróMercat", root)
	_b.add_cylinder_collision(root, Vector3(FIRE_POS.x, gy, FIRE_POS.z), 0.95, 0.7,
		"ColisioFogueró")
	DistrictShadows.limit_light(CAMP_FIRE.add_light(root, Vector3(FIRE_POS.x, gy + 1.45, FIRE_POS.z),
		FIRE_LIGHT, 4.4, 17.0, true, false, 1.2, "LlumFogueróMercat"))
	CAMP_FIRE.add_particles(root, Vector3(FIRE_POS.x, gy + 0.2, FIRE_POS.z),
		1.0, true, 20)
	CAMP_FIRE.add_flame(root, Vector3(FIRE_POS.x, gy + 0.21, FIRE_POS.z),
		1.05, 3.0, "FlamaFogueróMercat")
	for spec in BENCHES:
		_b.raso("bench", Vector3(float(spec[0]), 0.0, float(spec[1])),
			float(spec[2]), 1.0, true, "BancMercat", root)


func _build_sign(root: Node3D) -> void:
	# Rètol penjat de l'encavallada del sud, mirant cap a l'entrada.
	_b.add_sign("MERCADO DE LA CHAPA", Vector3(CANOPY_POS.x, 4.74, CANOPY_POS.z + COLUMN_OFFSET.y + 0.10),
		0.0, 30, Color(0.94, 0.86, 0.68), root)
