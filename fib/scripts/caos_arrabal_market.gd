extends RefCounted
## **Mercado de la Chapa**: el cor d'El Arrabal. Reutilitza la marquesina de
## l'antiga gasolinera d'El Raso (`RB_GasCanopy`) com a cobert del mercat, amb
## parades, prestatgeries, caixes de fruita, barrils i una foguera on es
## reparteixen les notícies. Els materials i els assets surten del builder del
## districte (`caos_arrabal_builder.gd`).

const CAMP_FIRE := preload("res://scripts/camp_fire.gd")

const FIRE_LIGHT := Color(1.0, 0.56, 0.26)
const CANOPY_POS := Vector3(-14.0, 0.0, 4.5)
const CANOPY_SIZE := Vector2(20.8, 16.0)
const COLUMN_OFFSET := Vector2(8.0, 6.5)
const COLUMN_SIZE := Vector3(0.62, 5.2, 0.62)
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
	_build_stalls(root)
	_build_produce(root)
	_build_fire(root)
	_build_sign(root)


func _build_canopy(root: Node3D) -> void:
	_b.raso("gas_canopy", CANOPY_POS, 0.0, 1.0, false, "MarquesinaMercado", root)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var cp := Vector3(
				CANOPY_POS.x + sx * COLUMN_OFFSET.x, 0.0,
				CANOPY_POS.z + sz * COLUMN_OFFSET.y)
			_b.add_collision_box(root, COLUMN_SIZE, cp + Vector3(0.0, COLUMN_SIZE.y * 0.5, 0.0),
				0.0, "ColisioColumnaMercat")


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
	CAMP_FIRE.add_light(root, Vector3(FIRE_POS.x, gy + 1.45, FIRE_POS.z),
		FIRE_LIGHT, 4.4, 17.0, true, false, 1.2, "LlumFogueróMercat")
	CAMP_FIRE.add_particles(root, Vector3(FIRE_POS.x, gy + 0.2, FIRE_POS.z),
		1.0, true, 20)
	CAMP_FIRE.add_flame(root, Vector3(FIRE_POS.x, gy + 0.21, FIRE_POS.z),
		1.05, 3.0, "FlamaFogueróMercat")
	for spec in BENCHES:
		_b.raso("bench", Vector3(float(spec[0]), 0.0, float(spec[1])),
			float(spec[2]), 1.0, true, "BancMercat", root)


func _build_sign(root: Node3D) -> void:
	# Rètol de la façana sud de la marquesina, mirant cap a l'entrada.
	_b.add_sign("MERCADO DE LA CHAPA", Vector3(CANOPY_POS.x, 4.6, CANOPY_POS.z + CANOPY_SIZE.y * 0.5 + 0.12),
		0.0, 30, Color(0.94, 0.86, 0.68), root)
