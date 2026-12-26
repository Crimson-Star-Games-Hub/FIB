extends RefCounted
## **Catedral de Santa María (ruïna)** i **Palacio Episcopal** del Casco Viejo,
## amb la font seca de la plaça del Cardenal. És arquitectura barroca/neoclàssica
## en ruïnes feta amb volums PBR i els ajudants de `caos_casco_builder.gd`
## (columnes, arcs, cornises, rosassa, frontons i murs esglaonats).

const CATHEDRAL_Z := -26.5
const CATHEDRAL_CENTER := Vector3(0.0, 0.0, -33.5)
const CATHEDRAL_SIZE := Vector3(25.0, 20.0, 14.0)
const TOWER_X := 8.6
const TOWER_W := 5.6
const PALACIO_POS := Vector3(-26.0, 0.0, -22.0)
const PALACIO_CENTER := Vector3(-33.9, 5.5, -22.0)
const FOUNTAIN_POS := Vector3(-8.0, 0.0, 8.0)
const FOUNTAIN_RADIUS := 3.0

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "CatedralYPlaza"
	parent.add_child(root)
	_build_fountain(root)
	_build_cathedral(root)
	_build_palacio(root)


func _build_fountain(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "FontPlazaCardenal"
	node.position = FOUNTAIN_POS
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var dark: Material = _b.mat("limestone_dark")
	var brick: Material = _b.mat("brick")
	# Brocal circular de pedra (dos graons) i pica seca.
	_b.add_mesh_cylinder(FOUNTAIN_RADIUS + 0.5, 0.25, Vector3(0.0, 0.125, 0.0), brick,
		Vector3.ZERO, node)
	_b.add_mesh_cylinder(FOUNTAIN_RADIUS, 0.55, Vector3(0.0, 0.52, 0.0), stone,
		Vector3.ZERO, node)
	_b.add_mesh_cylinder(FOUNTAIN_RADIUS - 0.35, 0.08, Vector3(0.0, 0.82, 0.0), dark,
		Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(FOUNTAIN_RADIUS * 1.9, 0.9, FOUNTAIN_RADIUS * 1.9),
		Vector3(0.0, 0.45, 0.0), 0.0, "ColisioFont")
	# Pedestal central i tassa superior.
	_b.add_mesh_cylinder(0.55, 2.4, Vector3(0.0, 2.0, 0.0), stone, Vector3.ZERO, node)
	_b.add_mesh_cylinder(1.55, 0.28, Vector3(0.0, 3.3, 0.0), stone, Vector3.ZERO, node)
	_b.add_mesh_cylinder(1.25, 0.1, Vector3(0.0, 3.46, 0.0), dark, Vector3.ZERO, node)
	_b.add_mesh_cylinder(0.22, 1.0, Vector3(0.0, 4.0, 0.0), stone, Vector3.ZERO, node)
	# Testa de lleó/figureta trencada: un bloc de pedra abatut a la vora.
	_b.add_mesh_box(Vector3(0.75, 0.55, 0.55), Vector3(2.1, 0.28, 2.0), stone,
		Vector3(0.2, 0.6, 0.35), node)


func _build_cathedral(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "CatedralSantaMaria"
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var plaster: Material = _b.mat("plaster_cream")
	var plaster_ochre: Material = _b.mat("plaster_ochre")
	var dark: Material = _b.mat("charcoal")
	var iron: Material = _b.mat("wrought_iron")
	var roof: Material = _b.mat("terracotta")
	# Cos de la nau i col·lisió principal.
	_b.add_mesh_box(Vector3(21.0, 12.0, 13.5), Vector3(0.0, 6.0, -33.5), plaster,
		Vector3.ZERO, node)
	_b.add_collision_box(node, CATHEDRAL_SIZE, Vector3(0.0, CATHEDRAL_SIZE.y * 0.5, -33.5),
		0.0, "ColisioCatedral")
	# Façana principal (pla XY, +Z mirant a la plaça).
	var fac: Node3D = _b.facade(node, Vector3(0.0, 0.0, CATHEDRAL_Z), 0.0, "FacanaCatedral")
	# Cos central de la façana.
	_b.add_mesh_box(Vector3(11.6, 16.0, 1.3), Vector3(0.0, 8.0, -0.45), stone, Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(9.8, 5.0, 0.7), Vector3(0.0, 13.2, 0.18), plaster, Vector3.ZERO, fac)
	# Portal major i columnes.
	_b.add_arched_opening(fac, 0.0, 0.0, 4.2, 6.4, stone_dark, dark, 0.22)
	for sx: float in [-2.9, 2.9]:
		_b.add_column(fac, Vector3(sx, 0.35, 0.55), 6.2, 0.34, stone)
	# Finestres laterals del cos central.
	for sx: float in [-4.5, 4.5]:
		_b.add_arched_opening(fac, sx, 7.0, 1.3, 2.3, stone_dark, dark, 0.16)
	# Rosassa.
	_b.add_round_window(fac, 0.0, 11.5, 2.25, stone_dark, dark)
	# Cornises i frontó.
	_b.add_cornice(fac, 0.0, 7.9, 12.2, 0.55, stone_dark, 0.4)
	_b.add_cornice(fac, 0.0, 15.5, 12.6, 0.7, stone_dark, 0.5)
	_b.add_pediment(fac, 0.0, 15.9, 11.8, 2.8, stone_dark, plaster_ochre)
	# Creu de ferro al capdamunt.
	for part in [[Vector3(0.0, 19.4, 0.2), Vector3(0.16, 2.0, 0.16)],
			[Vector3(0.0, 19.8, 0.2), Vector3(1.0, 0.16, 0.16)]]:
		_b.add_mesh_box(part[1], part[0], iron, Vector3.ZERO, fac)
	# Graons davant el portal (alçades decreixents, sense solapar-se ni tocar el
	# terra per la cara inferior).
	for i in range(3):
		_b.add_mesh_box(Vector3(8.0 - float(i) * 0.8, 0.22, 0.8),
			Vector3(0.0, 0.05 + float(2 - i) * 0.09, 0.65 + float(i) * 0.84), stone_dark,
			Vector3.ZERO, fac)
	# Torre oest (esquerra), escapçada i en ruïnes.
	_build_tower(node, -TOWER_X, 13.5, true, stone, stone_dark, plaster, dark, iron, roof)
	# Torre est (dreta), més alta i amb cúpula.
	_build_tower(node, TOWER_X, 20.5, false, stone, stone_dark, plaster, dark, iron, roof)
	# Runa i pedres caigudes a la base, fora dels graons i del pas.
	for spec in [[-18.0, -23.0, 18.0, 1.1], [7.2, -21.6, -30.0, 0.85],
			[-9.4, -21.8, 45.0, 0.85]]:
		_b.raso("rubble", Vector3(float(spec[0]), 0.0, float(spec[1])),
			float(spec[2]), float(spec[3]), false, "RunaCatedral", node)
	# Pedres soltes de la cornisa caiguda, separades dels graons.
	for i in range(7):
		var px := -13.0 + float(i) * 4.2
		_b.add_mesh_box(Vector3(0.9, 0.45, 0.7),
			Vector3(px, 0.22, -23.4 - float(i % 3) * 0.45), stone_dark,
			Vector3(0.1 * float(i % 3), 0.5 * float(i), 0.15), node)


func _build_tower(parent: Node3D, x: float, height: float, ruined: bool,
		stone: Material, stone_dark: Material, plaster: Material, dark: Material,
		iron: Material, roof: Material) -> void:
	var node := Node3D.new()
	node.name = "TorreOest" if x < 0.0 else "TorreEst"
	node.position = Vector3(x, 0.0, CATHEDRAL_Z)
	parent.add_child(node)
	var w := TOWER_W
	var d := TOWER_W
	_b.add_mesh_box(Vector3(w, height, d), Vector3(0.0, height * 0.5, 0.0),
		stone if not ruined else plaster, Vector3.ZERO, node)
	_b.add_collision_box(parent, Vector3(w + 0.2, height, d + 0.2),
		Vector3(x, height * 0.5, CATHEDRAL_Z), 0.0, "ColisioTorre")
	# Façana de la torre (local +Z sud).
	var fac: Node3D = _b.facade(node, Vector3(0.0, 0.0, d * 0.5 + 0.02), 0.0, "FacanaTorre")
	if ruined:
		_b.add_arched_opening(fac, 0.0, 6.5, 1.3, 2.6, stone_dark, dark, 0.14)
		_b.add_cornice(fac, 0.0, 5.6, w + 0.3, 0.4, stone_dark, 0.15)
		# Coronació trencada: blocs esglaonats.
		for i in range(5):
			var px := -1.9 + float(i) * 0.95
			var bh := 0.7 + float((i * 3) % 3) * 0.5
			_b.add_mesh_box(Vector3(0.95, bh, 1.1),
				Vector3(px, height + bh * 0.5, -1.2 + float(i % 2) * 0.7), stone_dark,
				Vector3(0.0, 0.12 * float(i % 2), 0.0), node)
	else:
		for sx: float in [-1.15, 1.15]:
			_b.add_arched_opening(fac, sx, height - 6.2, 1.2, 3.4, stone_dark, dark, 0.14)
		_b.add_round_window(fac, 0.0, height - 1.8, 0.85, stone_dark, dark)
		_b.add_cornice(fac, 0.0, height - 8.6, w + 0.35, 0.45, stone_dark, 0.18)
		_b.add_cornice(fac, 0.0, height, w + 0.5, 0.55, stone_dark, 0.22)
		# Tambor i cúpula.
		_b.add_mesh_cylinder(2.0, 1.2, Vector3(0.0, height + 0.6, 0.0), stone_dark,
			Vector3.ZERO, node)
		var dome := MeshInstance3D.new()
		dome.mesh = MeshFactory.sphere(2.05, 2.6, 20, 10)
		dome.material_override = roof
		dome.position = Vector3(0.0, height + 2.25, 0.0)
		node.add_child(dome)
		_b.add_mesh_cylinder(0.18, 1.3, Vector3(0.0, height + 3.95, 0.0), iron,
			Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.8, 0.13, 0.13), Vector3(0.0, height + 4.05, 0.0), iron,
			Vector3.ZERO, node)
	# Les torres tenen la base fins a la cornisa del cos.
	_b.add_mesh_box(Vector3(w + 0.35, 0.55, d + 0.35), Vector3(0.0, 4.7, 0.0),
		stone_dark, Vector3.ZERO, node)


func _build_palacio(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PalacioEpiscopal"
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var plaster: Material = _b.mat("plaster_cream")
	var plaster_ochre: Material = _b.mat("plaster_ochre")
	var dark: Material = _b.mat("charcoal")
	var roof: Material = _b.mat("terracotta")
	# Cos de l'edifici (façana a l'est, x = -26).
	var bw := 16.5
	var bd := 19.5
	var bh := 11.0
	_b.add_mesh_box(Vector3(bw, bh, bd), PALACIO_CENTER, plaster_ochre, Vector3.ZERO, node)
	_b.add_collision_box(node, Vector3(bw + 0.6, bh + 0.4, bd + 0.3),
		Vector3(PALACIO_CENTER.x + 0.2, (bh + 0.4) * 0.5, PALACIO_CENTER.z), 0.0,
		"ColisioPalacio")
	# Coberta de teula.
	_b.add_mesh_box(Vector3(bw + 0.9, 0.4, bd + 0.9), Vector3(PALACIO_CENTER.x, bh + 0.22, PALACIO_CENTER.z),
		roof, Vector3.ZERO, node)
	_b.add_mesh_box(Vector3(bw + 0.5, 0.3, bd + 0.5), Vector3(PALACIO_CENTER.x, bh + 0.5, PALACIO_CENTER.z),
		roof, Vector3(0.0, 0.0, 0.0), node)
	# Façana a l'est (local +Z = est), una mica més estreta que el cos perquè
	# les cares laterals no coincideixin.
	var fac: Node3D = _b.facade(node, PALACIO_POS, 90.0, "FacanaPalacio")
	_b.add_mesh_box(Vector3(bd - 0.4, bh, 0.7), Vector3(0.0, bh * 0.5, 0.2), plaster, Vector3.ZERO, fac)
	# Sòcol de pedra, cornises i pilastres.
	_b.add_mesh_box(Vector3(bd - 0.2, 0.9, 0.8), Vector3(0.0, 0.45, 0.35), stone_dark,
		Vector3.ZERO, fac)
	_b.add_cornice(fac, 0.0, 5.7, bd + 0.2, 0.55, stone, 0.55)
	_b.add_cornice(fac, 0.0, 10.4, bd + 0.4, 0.75, stone_dark, 0.65)
	for px: float in [-8.8, -4.4, 0.0, 4.4, 8.8]:
		_b.add_mesh_box(Vector3(0.55, 9.6, 0.42), Vector3(px, 5.15, 0.48), stone,
			Vector3.ZERO, fac)
	# Portal central tancat (fosc) i finestres d'arc a les dues plantes.
	_b.add_arched_opening(fac, 0.0, 0.9, 2.6, 4.2, stone_dark, dark, 0.28)
	_b.add_sign("PALACIO EPISCOPAL", Vector3(0.0, 5.1, 0.95), 0.0, 26,
		Color(0.92, 0.84, 0.64), fac)
	for wx: float in [-6.8, 6.8]:
		_b.add_arched_opening(fac, wx, 1.5, 1.4, 3.1, stone_dark, dark, 0.2)
	for wx: float in [-6.8, -2.2, 2.2, 6.8]:
		_b.add_arched_opening(fac, wx, 6.8, 1.35, 2.7, stone_dark, dark, 0.2)
	# Frontó central i creu petita.
	_b.add_pediment(fac, 0.0, 10.9, 6.4, 1.9, stone_dark, plaster)
	for part in [[Vector3(0.0, 13.45, 0.35), Vector3(0.12, 1.3, 0.12)],
			[Vector3(0.0, 13.7, 0.35), Vector3(0.65, 0.12, 0.12)]]:
		_b.add_mesh_box(part[1], part[0], stone_dark, Vector3.ZERO, fac)
	# Runa a la base, separada del sòcol del Palau Episcopal.
	_b.raso("rubble", Vector3(-22.6, 0.0, -9.6), 25.0, 0.9, false, "RunaPalacio", node)
	_b.raso("rubble", Vector3(-22.5, 0.0, -33.4), -20.0, 0.85, false, "RunaPalacio2", node)
