extends RefCounted
## Terreny de **La Estación (Ciudad Caos)**: formigó fosc i sutge a l'andana, el
## pas de vianants, el pati sud i els accessos, i terra i grava bruta a la resta
## del pati de vies. Reutilitza `caos_district_terrain.gd`.

const DISTRICT_TERRAIN := preload("res://scripts/caos_district_terrain.gd")

const HALF_X := 60.0
const Z0 := -68.0
const Z1 := 60.0
const GRID_STEP := 2.0

## Rectangles de formigó [x0, z0, x1, z1].
const CONCRETE_RECTS := [
	[-44.0, -36.0, 44.0, -20.0],   # accés i edifici de l'estació
	[-34.0, -20.0, 34.0, 8.0],     # andana i marquesina
	[-44.0, -20.0, -22.0, 8.0],    # mercat negre
	[22.0, -20.0, 44.0, 8.0],      # tallers
	[-3.0, 8.0, 3.0, 32.0],        # pas de vianants sobre les vies
	[-40.0, 30.0, 40.0, 44.0],     # pati sud (corrals i magatzem)
]


static func is_concrete(x: float, z: float) -> bool:
	for r in CONCRETE_RECTS:
		if x >= float(r[0]) and x <= float(r[2]) and z >= float(r[1]) and z <= float(r[3]):
			return true
	return false


func build(parent: Node3D) -> void:
	DISTRICT_TERRAIN.build(parent, {
		"half_x": HALF_X, "z0": Z0, "z1": Z1, "grid_step": GRID_STEP,
		"node_name": "TerrenyEstacion", "collision_name": "ColisioTerrenyEstacion",
		"rects": CONCRETE_RECTS,
		"surface_a": {"id": "concrete", "tint": Color(0.31, 0.32, 0.33), "roughness": 0.9},
		"surface_b": {"id": "camp_clearing", "tint": Color(0.17, 0.17, 0.16), "roughness": 0.97},
		"uv_a": Vector3.ONE * 0.25, "uv_b": Vector3.ONE * 0.18,
	})
