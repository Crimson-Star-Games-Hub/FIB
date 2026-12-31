extends RefCounted
## Producció de **Textiles Ruiz**: telers, taules de cosir, prestatges de
## bobines, peces de tela, tintoreria i enderroc de la coberta esfondrada.
## Els assets són models de Blender de `FactoryAssets` (i caixes/barris
## reutilitzats del clavegueram on cal).

const ASSETS := preload("res://scripts/factory_assets.gd")
const BRUTALIST := preload("res://scripts/brutalist_assets.gd")

## Barres d'assecar: X, alçada i cota dels tirants de les encavallades.
const RAIL_X := 13.2
const RAIL_Y := 8.5
const TIE_Y := 9.64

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
	# Barres penjades de les encavallades amb peces llargues que s'assequen.
	for sx in [1.0, -1.0]:
		var rail_x := float(sx) * RAIL_X
		_b.mesh_cylinder(0.028, 8.6, Vector3(rail_x, RAIL_Y, 0.0), _b.mat("iron"), Vector3(PI * 0.5, 0.0, 0.0), root)
		for z in [-4.0, 0.0, 4.0]:
			_b.mesh_cylinder(0.012, TIE_Y - RAIL_Y, Vector3(rail_x, (TIE_Y + RAIL_Y) * 0.5, z), _b.mat("iron"), Vector3.ZERO, root)
		for i in range(4):
			_hang_cloth(root, Vector3(rail_x, RAIL_Y, -2.95 + float(i) * 1.95), i, sx > 0.0)
	# Taula de peces doblegades, carro de teles, caixa oberta i cartró.
	_hero(root, "folding_table", Vector3(10.5, 0.0, -2.3), 0.0, true)
	_hero(root, "cloth_trolley", Vector3(12.4, 0.0, 0.9), -20.0, true)
	_hero(root, "crate_open_parts", Vector3(11.0, 0.0, -3.6), -12.0, true)
	_hero(root, "cardboard_collapsed", Vector3(13.7, 0.0, 3.0), -30.0, false)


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
	_b.sign_plate("TINTORERÍA", Vector3(9.5, 3.12, FactoryLayout.SERVICE_Z + FactoryLayout.WALL_T * 0.5 + 0.01),
		0.0, 18, root)


func _build_collapse(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Enderroc"
	parent.add_child(root)
	# Encavallada, taulons, zinc i vidres de la dent que falta, sota el forat.
	_hero(root, "roof_debris", Vector3(6.4, 0.0, 3.4), 0.0, true)


## Peça llarga de roba plegada per damunt de la barra.
func _hang_cloth(parent: Node3D, pos: Vector3, index: int, east: bool) -> void:
	var node := MeshInstance3D.new()
	node.name = "PecaDeTela"
	node.mesh = HospitalFinishes.curtain_mesh(1.45, 3.3 + 0.35 * float(index % 3), index * 7 + int(east))
	node.material_override = _b.mat(["fabric_blue", "fabric_red", "fabric_cream"][(index + int(east)) % 3])
	node.position = pos
	node.rotation.y = PI * 0.5
	parent.add_child(node)
