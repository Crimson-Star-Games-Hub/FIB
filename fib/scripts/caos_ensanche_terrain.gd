extends RefCounted
## Terreny d'**El Ensanche (Ciudad Caos)**: grans avingudes i places de formigó
## fred amb solars de terra i runa entre els blocs inacabats. Reutilitza el
## terreny pla compartit `caos_district_terrain.gd`.

const DISTRICT_TERRAIN := preload("res://scripts/caos_district_terrain.gd")

const HALF_X := 60.0
const Z0 := -68.0
const Z1 := 60.0
const GRID_STEP := 2.0

## Rectangles de formigó [x0, z0, x1, z1].
const CONCRETE_RECTS := [
	[-44.0, -5.0, -18.0, 5.0],     # Avinguda de ponent (porta del Casco)
	[-18.0, -16.0, 18.0, 16.0],    # Plaza de la Reconstrucción
	[-10.0, -28.0, 10.0, -16.0],   # Paseo de l'Embaixada
	[-5.0, 16.0, 5.0, 46.0],       # Avinguda sud (cap a l'Estació)
	[18.0, -22.0, 26.0, -14.0],    # accés a la Delegació del Tecnat
	[18.0, -2.0, 24.0, 12.0],      # accés a la Casa de Canvi
	[18.0, -20.0, 44.0, 20.0],     # esplanada est
	[-44.0, 8.0, -18.0, 20.0],     # carreró sud-oest
]


static func is_concrete(x: float, z: float) -> bool:
	for r in CONCRETE_RECTS:
		if x >= float(r[0]) and x <= float(r[2]) and z >= float(r[1]) and z <= float(r[3]):
			return true
	return false


func build(parent: Node3D) -> void:
	DISTRICT_TERRAIN.build(parent, {
		"half_x": HALF_X, "z0": Z0, "z1": Z1, "grid_step": GRID_STEP,
		"node_name": "TerrenyEnsanche", "collision_name": "ColisioTerrenyEnsanche",
		"rects": CONCRETE_RECTS,
		"layer_a": {"folder": "concrete036", "tint": Color(0.40, 0.41, 0.42), "scale": 0.4, "roughness": 0.9},
		"layer_b": {"folder": "ground080", "tint": Color(0.375, 0.375, 0.36), "scale": 0.42, "normal": 0.75},
		"options": {"joint_size": 4.0},
	})
