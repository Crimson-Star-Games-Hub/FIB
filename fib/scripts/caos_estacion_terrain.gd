extends RefCounted
## Terreny de **La Estación (Ciudad Caos)**: formigó gastat a l'andana, el
## pati sud i els accessos, i terra seca a la resta. Els paviments acabats els posa a
## sobre `caos_estacion_street.gd`. Reutilitza `caos_district_terrain.gd`.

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


func build(parent: Node3D) -> void:
	DISTRICT_TERRAIN.build(parent, {
		"half_x": HALF_X, "z0": Z0, "z1": Z1, "grid_step": GRID_STEP,
		"node_name": "TerrenyEstacion", "collision_name": "ColisioTerrenyEstacion",
		"rects": CONCRETE_RECTS,
		"layer_a": {"folder": "concrete036", "tint": Color(0.47, 0.42, 0.35), "scale": 0.6, "roughness": 0.88},
		"layer_b": {"folder": "ground080", "tint": Color(0.43, 0.38, 0.31), "scale": 0.42, "normal": 0.75},
		"options": {"joint_size": 3.0},
	})
