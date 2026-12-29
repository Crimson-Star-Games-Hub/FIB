extends RefCounted
## Terreny d'**El Arrabal** (Ciudad Caos): esplanada plana amb asfalt vell als
## carrers i la plaça del mercat i terra trepitjada als solars. La malla i la
## col·lisió les construeix el mòdul compartit `caos_district_terrain.gd`.

const DISTRICT_TERRAIN := preload("res://scripts/caos_district_terrain.gd")

const HALF_X := 56.0
const Z0 := -68.0
const Z1 := 60.0
const GRID_STEP := 2.0

## Rectangles on el terra és asfalt [x0, z0, x1, z1].
const ASPHALT_RECTS := [
	[-7.0, 12.0, 7.0, 50.0],       # accés des del control fins a la plaça
	[-31.0, -8.0, 5.0, 22.0],      # plaça del mercat
	[4.0, -16.0, 23.0, -6.0],      # passatge cap a la posada
	[5.0, 4.0, 19.0, 13.0],        # passatge cap a les barraques
]


static func is_asphalt(x: float, z: float) -> bool:
	for r in ASPHALT_RECTS:
		if x >= float(r[0]) and x <= float(r[2]) and z >= float(r[1]) and z <= float(r[3]):
			return true
	return false


func build(parent: Node3D) -> void:
	DISTRICT_TERRAIN.build(parent, {
		"half_x": HALF_X, "z0": Z0, "z1": Z1, "grid_step": GRID_STEP,
		"node_name": "TerrenyArrabal", "collision_name": "ColisioTerrenyArrabal",
		"rects": ASPHALT_RECTS,
		"layer_a": {"folder": "asphalt026c", "tint": Color(0.93, 0.95, 1.0), "gain": 1.8, "scale": 0.5, "roughness": 0.9, "normal": 0.7},
		"layer_b": {"folder": "ground080", "tint": Color(0.425, 0.415, 0.385), "scale": 0.42, "normal": 0.75},
	})
