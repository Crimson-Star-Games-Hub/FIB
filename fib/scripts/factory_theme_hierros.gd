extends RefCounted
## Producció de **Hierros del Mar**: forja de totxo amb xemeneia, enclusa,
## martell pilot, premsa hidràulica, prestatgeries de barres, pont grua i
## taller de tall. Els assets són models de Blender de `FactoryAssets`.

const ASSETS := preload("res://scripts/factory_assets.gd")
const BRUTALIST := preload("res://scripts/brutalist_assets.gd")

var _b: FactoryBuilder


func _init(builder: FactoryBuilder) -> void:
	_b = builder


func _hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		collide := false, scale_f := 1.0) -> Node3D:
	return ASSETS.spawn(parent, asset, pos, yaw_deg, scale_f, collide)


func build(parent: Node3D) -> void:
	_build_forge(parent)
	_build_anvil_and_hammer(parent)
	_build_press(parent)
	_build_stock_racks(parent)
	_build_crane(parent)
	_build_metal_shop(parent)


func _build_forge(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Forja"
	parent.add_child(root)
	# Forja de totxo refractari amb boca encesa, campana i xemeneia fins a coberta.
	_hero(root, "forge", Vector3(12.4, 0.0, 2.4), -90.0, true)
	_b.add_light(Vector3(10.7, 1.6, 2.4), Color(1.0, 0.38, 0.12), 2.4, 10.5, root, true)
	# Tanc de trempar rectangular i bassal d'oli.
	_hero(root, "quench_tank", Vector3(10.55, 0.0, 6.6), 12.0, true)
	_b.floor_stain(Vector3(12.1, 0.0, 7.7), Vector3(1.6, 0.012, 1.0), "puddle", -0.3, root)
	_b.sign_plate("FORJA", Vector3(0.0, 4.65, FactoryLayout.Z_HALF - 0.26), PI, 26, root)


func _build_anvil_and_hammer(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "EnclusaIMartell"
	parent.add_child(root)
	_hero(root, "anvil", Vector3(-8.0, 0.0, 2.0), 15.0, true)
	_hero(root, "power_hammer", Vector3(3.4, 0.0, 6.0), 0.0, true)
	# Banc de feines d'acer doble amb panell d'eines.
	_hero(root, "workbench", Vector3(-6.5, 0.0, 5.55), 0.0, true)
	_hero(root, "workbench", Vector3(-4.3, 0.0, 5.55), 0.0, true)
	# Espurnes enceses a prop de l'enclusa.
	for i in range(7):
		_b.mesh_box(Vector3(0.035, 0.035, 0.16),
			Vector3(-7.8 + _b.rng.randf_range(-0.6, 0.6), 0.03,
				1.7 + _b.rng.randf_range(-0.5, 0.5)),
			_b.mat("forge"), Vector3(_b.rng.randf_range(0.0, 1.2), 0.0,
				_b.rng.randf_range(0.0, 1.2)), root)


func _build_press(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Premsa"
	parent.add_child(root)
	_hero(root, "hydraulic_press_stalled", Vector3(8.0, 0.0, -1.8), 0.0, true)
	_b.add_light(Vector3(8.0, 1.75, -1.8), Color(1.0, 0.42, 0.14), 0.9, 5.0, root, false)


func _build_stock_racks(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "MagatzemBarres"
	parent.add_child(root)
	_hero(root, "bar_rack", Vector3(-8.0, 0.0, 8.85), 0.0, true)
	_hero(root, "bar_rack", Vector3(-1.5, 0.0, 8.85), 0.0, true)
	_hero(root, "bar_rack", Vector3(6.5, 0.0, 8.85), 0.0, true)
	_hero(root, "bar_stack", Vector3(-11.2, 0.0, 6.7), 0.0, true)
	# Munt d'aram i retalls metàl·lics al racó est i vora els feixos.
	_hero(root, "scrap_pile", Vector3(10.8, 0.0, -3.4), 30.0, true)
	_hero(root, "scrap_pile", Vector3(-12.9, 0.0, 4.6), 70.0, true)
	for i in range(5):
		_b.mesh_box(Vector3(_b.rng.randf_range(0.3, 0.8), 0.05, _b.rng.randf_range(0.2, 0.6)),
			Vector3(12.7 + _b.rng.randf_range(-1.0, 1.0), 0.035,
				-4.1 + _b.rng.randf_range(-0.8, 0.8)), _b.mat("iron"),
			Vector3(_b.rng.randf_range(-0.15, 0.15), 0.0, 0.0), root)
	# Barril rovellat reutilitzat del clavegueram.
	BRUTALIST.spawn_clavegueram(root, "barrel", Vector3(-11.7, 0.0, 5.6), 15.0, 1.0, true)
	# Caixes obertes de peces i cartró xafat vora el magatzem.
	_hero(root, "crate_open_parts", Vector3(-9.8, 0.0, 3.9), 10.0, true)
	_hero(root, "crate_open_parts", Vector3(10.2, 0.0, 4.9), -15.0, true)
	_hero(root, "cardboard_collapsed", Vector3(11.4, 0.0, 8.8), 25.0, false)
	_hero(root, "cardboard_collapsed", Vector3(-1.2, 0.0, 3.2), 40.0, false)


func _build_crane(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PontGrup"
	parent.add_child(root)
	# Pont grua sobre la nau, penjat de les corretges de la coberta.
	_hero(root, "overhead_crane", Vector3(0.0, 0.0, 0.0), 0.0, false)


func _build_metal_shop(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "TallDeFerro"
	parent.add_child(root)
	# Serra de tall aturada, prestatgeria de barres, mola i caixa de peces oberta.
	_hero(root, "cut_saw_stalled", Vector3(7.2, 0.0, -7.25), 0.0, true)
	_hero(root, "bar_rack", Vector3(13.95, 0.0, -7.5), 90.0, true, 0.82)
	_hero(root, "grinder", Vector3(5.8, 0.0, -9.51), 0.0, true)
	_hero(root, "crate_open_parts", Vector3(11.2, 0.0, -8.65), 15.0, true)
	_b.add_light(Vector3(6.1, 1.05, -9.0), Color(1.0, 0.52, 0.18), 1.1, 5.0, root, true)
	_b.sign_plate("TALLER DE HIERRO", Vector3(9.5, 3.05, FactoryLayout.SERVICE_Z + FactoryLayout.WALL_T * 0.5 + 0.01),
		0.0, 18, root)
