extends RefCounted
## **Brutícia i droga del Camp dels Vàndalos**: escampalls de càscares de
## drogues (ampolles, vials i xeringues buides) i decals de sang i oli. Les
## roderes i els bassals són del terreny (`camp_terrain.gd`).
##
## Els escampalls (`CV_DrugScatter`) es col·loquen amb posicions fixes i
## separades dels estris perquè no se superposin amb taules, caixes ni parets.

const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const INTERIOR := preload("res://scripts/camp_interior.gd")
const DECAL_OFFSET := 0.060

## Escampalls dins l'espai local del tugurio [x, z, escala, gir local].
const LAB_SCATTERS := [
	[0.6, 7.2, 1.0, 24.0], [-2.4, 8.0, 0.92, 102.0], [4.2, 7.2, 0.95, -38.0],
	[1.0, 9.8, 1.05, 150.0], [4.2, 9.6, 0.9, 66.0], [-4.7, 4.0, 0.9, -12.0],
]

## Escampalls dins la clariana [x, z, escala, gir].
const CAMP_SCATTERS := [
	[10.4, -12.0, 1.05, 18.0], [5.6, -1.8, 0.95, 72.0], [2.4, -20.6, 1.0, -28.0],
	[-6.0, -1.6, 0.95, 44.0], [7.0, 1.6, 0.92, 128.0], [3.2, 18.3, 0.95, 10.0],
	[-5.4, -24.9, 1.0, 164.0],
]

## Decals de terra [tipus, x, z, amplada, fondària, gir, alçada extra].
const FLOOR_DECALS := [
	["blood_stain", 11.5, -7.0, 4.4, 3.8, 18.0, 0.08],
	["blood_stain", 9.6, -12.1, 1.8, 1.3, -30.0, 0.0],
	["blood_stain", -0.2, -22.2, 2.6, 1.5, 12.0, 0.0],
	["blood_stain", -7.7, -24.7, 1.6, 1.25, 40.0, 0.0],
	["blood_stain", 2.1, -6.3, 1.35, 1.0, -18.0, 0.0],
	["oil_stain", -9.7, -11.9, 2.2, 1.6, 28.0, 0.0],
	["oil_stain", 4.2, -14.6, 1.7, 1.3, -12.0, 0.0],
]


func build(builder, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BruticiaIDroga"
	parent.add_child(root)
	_build_drug_scatters(builder, root)
	_build_decals(builder, root)


# ============================================================================
#  Càscares de drogues
# ============================================================================

func _build_drug_scatters(b, root: Node3D) -> void:
	var yaw := INTERIOR.DRUG_SHACK_YAW
	var idx := 0
	for spec in LAB_SCATTERS:
		var local := Vector3(float(spec[0]), 0.0, float(spec[1]))
		var w := INTERIOR.local_to_world(INTERIOR.DRUG_SHACK_POS, yaw, local)
		_place_scatter(b, root, w.x, w.z, yaw + float(spec[3]), float(spec[2]), "CascaresTugurio%d" % idx)
		idx += 1
	for spec in CAMP_SCATTERS:
		_place_scatter(b, root, float(spec[0]), float(spec[1]), float(spec[3]),
			float(spec[2]), "CascaresCamp%d" % idx)
		idx += 1
	# Petit escampall extra dins la gàbia i al peu de la tarima del líder.
	_place_scatter(b, root, -8.55, -25.35, 30.0, 0.62, "CascaresGabia")


func _place_scatter(b, root: Node3D, x: float, z: float, yaw_deg: float,
		scale_f: float, node_name: String) -> void:
	var gy: float = TERRAIN_SCRIPT.height(x, z)
	var lift := 0.018
	b.camp("drug_scatter", Vector3(x, gy + lift, z), yaw_deg, scale_f, false,
		node_name, root)


func scatter_count() -> int:
	return LAB_SCATTERS.size() + CAMP_SCATTERS.size() + 1


# ============================================================================
#  Decals de brutícia
# ============================================================================

func _build_decals(b, root: Node3D) -> void:
	var decals := Node3D.new()
	decals.name = "DecalsBruticia"
	root.add_child(decals)
	for i in range(FLOOR_DECALS.size()):
		var spec: Array = FLOOR_DECALS[i]
		var x := float(spec[1])
		var z := float(spec[2])
		var gy: float = TERRAIN_SCRIPT.height(x, z)
		b.floor_decal(String(spec[0]), Vector3(x, gy + DECAL_OFFSET + float(spec[6]), z),
			Vector2(float(spec[3]), float(spec[4])), deg_to_rad(float(spec[5])), decals)
	# Rastres de sang a l'entrada de la gàbia i al taulell del laboratori.
	var table := INTERIOR.local_to_world(INTERIOR.DRUG_SHACK_POS, INTERIOR.DRUG_SHACK_YAW,
		INTERIOR.DRUG_TABLE_LOCAL + Vector3(0.0, 0.0, 1.7))
	b.floor_decal("blood_stain", Vector3(table.x, TERRAIN_SCRIPT.height(table.x, table.z) + DECAL_OFFSET,
		table.z), Vector2(1.5, 1.1), 0.6, decals)
