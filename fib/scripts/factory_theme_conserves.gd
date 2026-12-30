extends RefCounted
## Producció de **Conserves del Mar**: línia d'enllaunat amb cintes i
## etiquetadora, autoclau, dipòsits de salmorra, taules de neteja de peix,
## retort i cambra freda. Els assets són models de Blender de `FactoryAssets`
## (i barrils/caixes reutilitzats del clavegueram on cal).

const ASSETS := preload("res://scripts/factory_assets.gd")
const BRUTALIST := preload("res://scripts/brutalist_assets.gd")

var _b: FactoryBuilder


func _init(builder: FactoryBuilder) -> void:
	_b = builder


func _hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		collide := false, scale_f := 1.0) -> Node3D:
	return ASSETS.spawn(parent, asset, pos, yaw_deg, scale_f, collide)


func build(parent: Node3D) -> void:
	_build_canning_line(parent)
	_build_brine_tanks(parent)
	_build_fish_tables(parent)
	_build_cold_room(parent)
	_build_cold_light(parent)


func _build_canning_line(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "LiniaEnllaunat"
	parent.add_child(root)
	# Cinc mòduls de cinta de 4 m: el cinquè (X=6) és la variant aturada amb
	# corretja estripada, corró desmuntat i llaunes escampades. La línia
	# s'acaba a X=8,2 perquè a l'est hi ha els dipòsits de salmorra.
	for i in range(5):
		var x := -10.3 + float(i) * 4.13
		if i == 4:
			_hero(root, "conveyor_stalled", Vector3(x, 0.0, 1.8), 0.0, true)
		else:
			_hero(root, "conveyor", Vector3(x, 0.0, 1.8), 0.0, true)
	# Safates de llaunes sobre la corretja (a 0,885 m).
	var trays := [-11.0, -9.4, -7.8, -5.8, -4.2, -2.6, -0.8, 0.8]
	for tx in trays:
		_hero(root, "can_tray", Vector3(float(tx), 0.885, 1.8), 0.0, false)
	# Safates bolcades, caixes obertes i cartró xafat vora la línia aturada.
	_hero(root, "can_tray_spilled", Vector3(5.4, 0.0, 0.22), 15.0, false)
	_hero(root, "can_tray_spilled", Vector3(-9.2, 0.0, 0.05), -18.0, false)
	_hero(root, "crate_open_cans", Vector3(4.4, 0.0, 3.55), 10.0, true, 0.85)
	_hero(root, "crate_open_cans", Vector3(8.0, 0.0, 3.45), -12.0, true, 0.85)
	# Etiquetadora aturada al final de la línia, a la nau.
	_hero(root, "labeler_stalled", Vector3(9.0, 0.0, -2.3), 0.0, true)
	_hero(root, "cardboard_collapsed", Vector3(12.2, 0.0, -3.75), 25.0, false)
	# Palets de caixes preparades a ponent.
	_hero(root, "pallet_crates", Vector3(-12.8, 0.0, 4.9), 0.0, true)
	_hero(root, "pallet_crates", Vector3(-12.8, 0.0, 7.15), 0.0, true)
	# Rètol interior de la línia a la paret sud.
	_b.sign_plate("ENLATADO", Vector3(0.0, 4.65, FactoryLayout.Z_HALF - 0.26), PI, 26, root)


func _build_brine_tanks(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Salmorra"
	parent.add_child(root)
	var yaws := [0.0, 12.0, -10.0]
	var zs := [1.7, 4.75, 7.95]
	for i in range(3):
		var z: float = zs[i]
		_hero(root, "brine_tank", Vector3(12.55, 0.0, z), float(yaws[i]), true)
		_b.floor_stain(Vector3(11.35, 0.0, z + 0.5), Vector3(1.3, 0.012, 0.7), "concrete_wet", 0.25, root)
	# Autoclau-retort a la paret sud de la nau.
	_hero(root, "retort", Vector3(0.0, 0.0, 8.55), 0.0, true)
	# Barrils de sal reutilitzats del clavegueram i caixes de fusta.
	for z in [0.2, 3.5, 5.95]:
		BRUTALIST.spawn_clavegueram(root, "barrel", Vector3(-13.5, 0.0, z), 15.0, 1.0, true)
	BRUTALIST.spawn_clavegueram(root, "crate", Vector3(10.35, 0.0, 6.15), 10.0, 1.0, true)
	BRUTALIST.spawn_clavegueram(root, "crate", Vector3(10.55, 0.0, 7.0), -12.0, 1.0, true)
	# Canonades de salmorra a la paret est, enganxades al mur.
	for z in [1.7, 4.75, 7.95]:
		_b.mesh_cylinder(0.075, 2.3, Vector3(14.675, 1.15, z), _b.mat("rust"), Vector3.ZERO, root)
	_b.mesh_cylinder(0.075, 6.8, Vector3(14.675, 2.0, 4.8), _b.mat("rust"), Vector3(PI * 0.5, 0.0, 0.0), root)


func _build_fish_tables(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "TaulesPeix"
	parent.add_child(root)
	var xs := [-8.25, -5.75, 3.4, 5.9]
	for x in xs:
		_hero(root, "fish_table", Vector3(float(x), 0.0, 4.6), 0.0, true)
	# Caixes de peix amb gel i peixos sobre les taules (tauler a 0,94 m).
	var crate_specs := [
		[-8.9, 0.94, 4.55, 6.0], [-6.55, 0.94, 4.55, -8.0],
		[4.15, 0.94, 4.55, 8.0], [6.6, 0.94, 4.55, -5.0],
	]
	for spec in crate_specs:
		_hero(root, "fish_crate", Vector3(float(spec[0]), float(spec[1]), float(spec[2])),
			float(spec[3]), false)
	# Una caixa buida a terra vora la taula oest.
	_hero(root, "fish_crate", Vector3(-10.6, 0.0, 5.6), 22.0, false)


func _build_cold_room(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "CambraFreda"
	parent.add_child(root)
	# Panells aïllants blancs a les parets de la sala tècnica (x 4,25..14,75,
	# z -9,75..-5,25) amb juntes verticals d'acer.
	var x0 := FactoryLayout.TECH_X + 0.25
	var x1 := FactoryLayout.X_HALF - 0.25
	var z0 := -FactoryLayout.Z_HALF + 0.25
	var z1 := FactoryLayout.SERVICE_Z - 0.25
	var panel := _b.mat("cold_panel")
	var h := 3.30
	var cy := 1.75
	_b.mesh_box(Vector3(x1 - x0 - 0.16, h, 0.08), Vector3((x0 + x1) * 0.5, cy, z0 + 0.04), panel, Vector3.ZERO, root)
	var side_len := z1 - z0 - 0.16
	var side_cz := (z0 + z1) * 0.5
	_b.mesh_box(Vector3(0.08, h, side_len), Vector3(x0 + 0.04, cy, side_cz), panel, Vector3.ZERO, root)
	_b.mesh_box(Vector3(0.08, h, side_len), Vector3(x1 - 0.04, cy, side_cz), panel, Vector3.ZERO, root)
	# Paret sud (cara nord de la paret de serveis) amb el buit de la porta.
	var door_lo := FactoryLayout.TECH_DOOR_X - FactoryLayout.INNER_DOOR_W * 0.5 - 0.08
	var door_hi := FactoryLayout.TECH_DOOR_X + FactoryLayout.INNER_DOOR_W * 0.5 + 0.08
	for seg in [Vector2(x0 + 0.08, door_lo), Vector2(door_hi, x1 - 0.08)]:
		var w: float = seg.y - seg.x
		_b.mesh_box(Vector3(w, h, 0.08), Vector3((seg.x + seg.y) * 0.5, cy, z1 - 0.04),
			panel, Vector3.ZERO, root)
	# Juntes verticals d'acer cada ~1,2 m a les parets.
	for i in range(1, 8):
		var x := x0 + (x1 - x0) * float(i) / 8.0
		_b.mesh_box(Vector3(0.06, h, 0.03), Vector3(x, cy, z0 + 0.095), _b.mat("galvanized"), Vector3.ZERO, root)
		if absf(x - FactoryLayout.TECH_DOOR_X) > 1.2:
			_b.mesh_box(Vector3(0.06, h, 0.03), Vector3(x, cy, z1 - 0.095), _b.mat("galvanized"), Vector3.ZERO, root)
	for i in range(1, 4):
		var z := z0 + (z1 - z0) * float(i) / 4.0
		_b.mesh_box(Vector3(0.03, h, 0.06), Vector3(x0 + 0.095, cy, z), _b.mat("galvanized"), Vector3.ZERO, root)
		_b.mesh_box(Vector3(0.03, h, 0.06), Vector3(x1 - 0.095, cy, z), _b.mat("galvanized"), Vector3.ZERO, root)
	# Prestatgeries congelades, compressor i porta aïllant encastats a la cara
	# interior dels panells.
	_hero(root, "cold_shelf", Vector3(7.4, 0.0, -9.345), 0.0, true)
	_hero(root, "cold_shelf", Vector3(14.345, 0.0, -7.4), -90.0, true)
	_hero(root, "compressor", Vector3(11.7, 0.0, -9.245), 0.0, true)
	var cold_door_x := 11.6
	var panel_face_z := z1 - 0.08
	_hero(root, "cold_door", Vector3(cold_door_x, 0.0, panel_face_z - 0.07), 180.0, false)
	# Marc d'acer de la porta aïllant, recolzat al panell i envoltant la fulla.
	for sx in [-1.02, 1.02]:
		_b.mesh_box(Vector3(0.10, 2.65, 0.10),
			Vector3(cold_door_x + sx, 0.014 + 2.65 * 0.5, panel_face_z - 0.03),
			_b.mat("galvanized"), Vector3.ZERO, root)
	_b.mesh_box(Vector3(1.94, 0.10, 0.10),
		Vector3(cold_door_x, 2.61, panel_face_z - 0.03), _b.mat("galvanized"), Vector3.ZERO, root)
	# Gel i bassals a terra, i una caixa oberta oblidada a la cambra freda.
	for pos in [Vector3(6.0, 0.0, -6.3), Vector3(11.0, 0.0, -6.0), Vector3(13.0, 0.0, -8.4)]:
		_b.floor_stain(pos, Vector3(1.2, 0.012, 0.9), "concrete_wet", 0.3, root)
	_hero(root, "crate_open_cans", Vector3(4.95, 0.0, -8.05), 15.0, false, 0.82)
	_b.sign_plate("CÁMARA FRÍA", Vector3(9.5, 3.12, FactoryLayout.SERVICE_Z + FactoryLayout.WALL_T * 0.5 + 0.01),
		0.0, 18, root)


func _build_cold_light(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "LlumCambraFreda"
	parent.add_child(root)
	_b.add_light(Vector3(9.4, 3.1, -7.3), Color(0.55, 0.78, 0.92), 1.7, 8.5, root, false)
