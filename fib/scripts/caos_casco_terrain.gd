extends RefCounted
## Terreny d'**El Casco Viejo (Ciudad Caos)**: esplanada de pedra enllosada a la
## plaça, l'atrium de la catedral i els carrers principals, i terra i grava als
## solars i adoberies. Reutilitza `caos_district_terrain.gd`.

const DISTRICT_TERRAIN := preload("res://scripts/caos_district_terrain.gd")
const RIVER := preload("res://scripts/caos_river.gd")

const HALF_X := 60.0
const Z0 := -68.0
const Z1 := 122.0
const GRID_STEP := 2.0

## Rectangles de pedra enllosada [x0, z0, x1, z1].
const STONE_RECTS := [
	[-5.0, 10.0, 5.0, 45.0],      # Calle Mayor i portal
	[-60.0, 40.0, 60.0, 50.0],    # passeig de la riba nord
	[-60.0, 78.0, 60.0, 92.0],    # riba sud
	[-7.0, 92.0, 7.0, 122.0],     # carrer d'El Arrabal
	[-21.0, -26.0, 21.0, 22.0],   # plaça del Cardenal i atrium
	[19.0, -8.0, 24.0, 14.0],     # davant de l'Hospital de la Caridad
	[18.0, -15.0, 36.0, -9.0],    # accés a El Coso
	[-44.0, -8.0, -20.0, 2.0],    # carreró cap a l'Ensanche
	[-44.0, 2.0, -24.0, 36.0],    # carrer de les Adoberies
]


func build(parent: Node3D) -> void:
	# El riu talla el terreny en dues peces.
	_build_bank(parent, "", Z0, RIVER.Z0)
	_build_bank(parent, "RibaSud", RIVER.Z1, Z1)


func _build_bank(parent: Node3D, suffix: String, z0: float, z1: float) -> void:
	DISTRICT_TERRAIN.build(parent, {
		"half_x": HALF_X, "z0": z0, "z1": z1, "grid_step": GRID_STEP,
		"node_name": "TerrenyCasco" + suffix, "collision_name": "ColisioTerrenyCasco" + suffix,
		"rects": STONE_RECTS,
		"layer_a": {"folder": "concrete036", "tint": Color(0.47, 0.42, 0.35), "scale": 0.6, "roughness": 0.86},
		"layer_b": {"folder": "ground080", "tint": Color(0.42, 0.405, 0.37), "scale": 0.42, "normal": 0.75},
		"options": {"joint_size": 1.0, "joint_width": 0.035},
	})
