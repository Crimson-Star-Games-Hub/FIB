extends RefCounted
## Producció de **Textiles Ruiz**: telers, taules de cosir, prestatges de
## bobines, peces de tela, tintoreria i enderroc de la coberta esfondrada.
## Els assets són models de Blender de `FactoryAssets` (i caixes/barris
## reutilitzats del clavegueram on cal).

const ASSETS := preload("res://scripts/factory_assets.gd")
const BRUTALIST := preload("res://scripts/brutalist_assets.gd")

var _b: FactoryBuilder


func _init(builder: FactoryBuilder) -> void:
	_b = builder


func _hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		collide := false, scale_f := 1.0) -> Node3D:
	return ASSETS.spawn(parent, asset, pos, yaw_deg, scale_f, collide)


func build(parent: Node3D) -> void:
	_build_looms(parent)
	_build_sewing_tables(parent)
	_build_spool_store(parent)
	_build_cloth_racks(parent)
	_build_dye_room(parent)
	_build_collapse(parent)


func _build_looms(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Telers"
	parent.add_child(root)
	for x in [-9.0, -4.5, 0.0]:
		_loom(Vector3(float(x), 0.0, 2.5), 0.0, root, false)
	_loom(Vector3(-12.2, 0.0, 3.8), 0.0, root, false)
	for x in [-7.5, -2.5, 2.0]:
		_loom(Vector3(float(x), 0.0, 6.5), 0.0, root, false)
	# Teler aixafat sota el forat de la teulada, runa i ferralla. Es deixa un
	# marge respecte les bigues i la runa perquè no es trepitgin.
	_loom(Vector3(11.6, 0.0, 8.0), 20.0, root, true)
	_b.rubble(Vector3(7.4, 0.0, 4.9), 1.1, 9, root)
	_hero(root, "scrap_pile", Vector3(11.6, 0.0, 4.4), 35.0, false)
	_b.sign_plate("TELARES", Vector3(0.0, 4.65, FactoryLayout.Z_HALF - 0.26), PI, 26, root)


## Teler industrial (`broken` fa servir la variant ensorrada amb tela a terra).
func _loom(pos: Vector3, yaw: float, parent: Node3D, broken := false) -> void:
	_hero(parent, "loom_broken" if broken else "loom", pos, yaw, true)


func _build_sewing_tables(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "TaulesDeCosir"
	parent.add_child(root)
	for pos in [Vector3(-8.1, 0.0, -2.2), Vector3(-5.9, 0.0, -2.2),
			Vector3(0.9, 0.0, -2.2), Vector3(3.1, 0.0, -2.2)]:
		_hero(root, "sewing_table", pos, 0.0, true)
	# Cistelles de retalls a terra vora les taules.
	BRUTALIST.spawn_clavegueram(root, "crate", Vector3(-9.8, 0.0, -3.4), 18.0, 0.85, true)
	BRUTALIST.spawn_clavegueram(root, "crate", Vector3(4.4, 0.0, -3.4), -12.0, 0.85, true)


func _build_spool_store(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Bobines"
	parent.add_child(root)
	# Tres prestatgeries de bobines a la paret oest, encaixades entre els
	# pilastres i amb el dors tocant el sòcol pintat.
	for z in [-2.0, 2.0, 6.0]:
		_hero(root, "spool_rack", Vector3(-14.41, 0.0, float(z)), 90.0, true)
	# Cistelles de retalls a la cantonada sud-oest i prestatgeria de bobines
	# tombada de costat amb les bobines i les teles escampades.
	BRUTALIST.spawn_clavegueram(root, "crate", Vector3(-13.2, 0.0, -3.9), 8.0, 1.0, true)
	BRUTALIST.spawn_clavegueram(root, "crate", Vector3(-10.95, 0.0, -3.7), -14.0, 0.9, true)
	_hero(root, "spool_rack_tipped", Vector3(-12.8, 0.0, -1.85), 90.0, true)


func _build_cloth_racks(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PecesDeTela"
	parent.add_child(root)
	# Barres penjades amb peces llargues a les parets est i oest, amb suports.
	for sx in [1.0, -1.0]:
		var rail_x: float = float(sx) * 13.9
		var wall_x: float = float(sx) * (FactoryLayout.X_HALF - FactoryLayout.WALL_T * 0.5)
		_b.mesh_cylinder(0.05, 8.4, Vector3(rail_x, 8.2, 1.5), _b.mat("rust"),
			Vector3(PI * 0.5, 0.0, 0.0), root)
		for bz in [-2.3, 0.1, 2.5, 4.9]:
			_b.mesh_box(Vector3(absf(wall_x - rail_x), 0.08, 0.08),
				Vector3((wall_x + rail_x) * 0.5, 8.2, bz), _b.mat("iron"), Vector3.ZERO, root)
		for i in range(4):
			var z := -1.8 + float(i) * 2.0
			var cloth_mat: Material = _b.mat("fabric_blue") if i % 2 == 0 else _b.mat("fabric_red")
			_b.mesh_box(Vector3(0.05, 3.4, 1.35), Vector3(rail_x, 6.45, z), cloth_mat, Vector3.ZERO, root)
	# Taula de peces doblegades, carro de teles, caixa oberta i cartró.
	_hero(root, "folding_table", Vector3(10.5, 0.0, -2.3), 0.0, true)
	_hero(root, "cloth_trolley", Vector3(12.4, 0.0, 0.9), -20.0, true)
	_hero(root, "crate_open_parts", Vector3(11.0, 0.0, -3.6), -12.0, true)
	_hero(root, "cardboard_collapsed", Vector3(13.2, 0.0, 2.8), -30.0, false)


func _build_dye_room(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Tintoreria"
	parent.add_child(root)
	_hero(root, "dye_vat_red", Vector3(7.0, 0.0, -7.5), 0.0, true)
	_hero(root, "dye_vat_blue", Vector3(10.8, 0.0, -7.5), 25.0, true)
	# Bassals de tint a terra.
	_b.floor_stain(Vector3(5.75, 0.0, -6.75), Vector3(1.3, 0.012, 0.8), "dye_red", 0.3, root)
	_b.floor_stain(Vector3(12.0, 0.0, -6.6), Vector3(1.2, 0.012, 0.7), "dye_blue", -0.2, root)
	# Canonades de tint a la paret nord i baixants, enganxats al mur.
	_b.mesh_cylinder(0.07, 4.6, Vector3(9.0, 2.50, -9.68), _b.mat("rust"),
		Vector3(0.0, 0.0, PI * 0.5), root)
	for x in [6.4, 9.0, 11.6]:
		_b.mesh_cylinder(0.085, 1.25, Vector3(float(x), 1.95, -9.665), _b.mat("rust"),
			Vector3.ZERO, root)
		_b.mesh_box(Vector3(0.16, 0.08, 0.26), Vector3(float(x), 2.48, -9.66), _b.mat("iron"),
			Vector3.ZERO, root)
	# Barrils de tint concentrat reutilitzats del clavegueram i caixa de retalls.
	BRUTALIST.spawn_clavegueram(root, "barrel", Vector3(4.85, 0.0, -6.0), 20.0, 1.0, true)
	_hero(root, "crate_open_parts", Vector3(13.3, 0.0, -8.85), -10.0, true)
	_b.add_light(Vector3(8.9, 3.0, -7.3), Color(0.60, 0.85, 0.68), 1.9, 9.0, root, true)
	_b.sign_plate("TINTORERÍA", Vector3(9.5, 3.05, FactoryLayout.SERVICE_Z + FactoryLayout.WALL_T * 0.5 + 0.01),
		0.0, 18, root)


func _build_collapse(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Enderroc"
	parent.add_child(root)
	# Bigues caigudes de la coberta, creuades sobre la nau.
	_b.mesh_box(Vector3(0.24, 0.24, 10.5), Vector3(5.4, 1.55, 3.4),
		_b.mat("metal"), Vector3(deg_to_rad(18.0), 0.35, deg_to_rad(-22.0)), root)
	_b.mesh_box(Vector3(0.20, 0.20, 8.2), Vector3(7.2, 0.55, 4.3),
		_b.mat("iron"), Vector3(deg_to_rad(-10.0), -0.55, deg_to_rad(28.0)), root)
	_b.mesh_box(Vector3(0.16, 0.16, 6.4), Vector3(3.8, 3.0, 5.1),
		_b.mat("metal"), Vector3(deg_to_rad(38.0), 0.2, deg_to_rad(-12.0)), root)
	# Runa de teules, formigó i vidres trencats sota el forat.
	_b.rubble(Vector3(6.2, 0.0, 4.2), 2.2, 22, root)
	for i in range(6):
		_b.mesh_box(Vector3(_b.rng.randf_range(0.5, 1.3), 0.04,
				_b.rng.randf_range(0.25, 0.55)),
			Vector3(5.0 + _b.rng.randf_range(-1.4, 1.4), 0.03,
				3.3 + _b.rng.randf_range(-1.2, 1.2)), _b.mat("glass"),
			Vector3(_b.rng.randf_range(0.0, 0.25), _b.rng.randf_range(0.0, 6.0), 0.05), root)
