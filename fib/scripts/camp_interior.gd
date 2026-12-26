extends RefCounted
## **Interior del Camp dels Vàndalos**: foguera central, tendes de retalls,
## tugurio i laboratori de la droga, clos de baralles, tron del líder amb el
## rellotge de trofeus, gàbia penjant, munt de ferralla i estanques.
##
## Totes les coordenades surten de `CampTerrain.height` perquè res no floti.
## Les estructures obertes (tendes, tugurio, clos, gàbia) tenen col·lisió
## explícita a les parets i als pals, no una caixa AABB sencera.

const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const FIRE_SCRIPT := preload("res://scripts/camp_fire.gd")

# --- Posicions clau (compartides amb `camp_spawner.gd` i les proves) --------
const FIRE_POS := Vector3(2.2, 0.0, -4.2)
const TENT_A_POS := Vector3(-11.4, 0.0, 2.4)
const TENT_B_POS := Vector3(14.5, 0.0, -17.0)
const TENT_C_POS := Vector3(11.8, 0.0, 2.6)
const PIT_POS := Vector3(11.5, 0.0, -7.0)
const PIT_RADIUS := 3.08
const PIT_OUTER_RADIUS := 3.75
const PIT_GAP_INDEX := 8
const PIT_SEGMENTS := 16
const BRUTE_POS := Vector3(6.4, 0.0, -7.0)
const DRUG_SHACK_POS := Vector3(-14.0, 0.0, -15.5)
const DRUG_SHACK_YAW := 62.0
const DRUG_TABLE_LOCAL := Vector3(1.2, 0.0, 4.5)
const DRUG_STILL_LOCAL := Vector3(-2.2, 0.0, 5.25)
const DRUG_CRATE_LOCAL := Vector3(3.4, 0.0, 3.7)
const DRUG_CRATE2_LOCAL := Vector3(-4.6, 0.0, 6.1)
const DRUG_NPC_LOCAL := Vector3(-0.9, 0.0, 4.9)
const LEADER_PLATFORM_POS := Vector3(-0.5, 0.0, -25.2)
const LEADER_PLATFORM_SIZE := Vector3(3.8, 0.26, 2.6)
const LEADER_PLATFORM_HEIGHT := 0.26
const RACK_POS := Vector3(-0.5, 0.0, -29.3)
const CAGE_POS := Vector3(-9.2, 0.0, -26.2)
const SCRAP_PILE_POS := Vector3(8.6, 0.0, -26.8)
const LEADER_TORCHES := [Vector3(-3.55, 0.0, -23.9), Vector3(2.55, 0.0, -23.9)]

## [pos, gir, escala]
const INTERIOR_PIKES := [
	[Vector3(-5.7, 0.0, -22.6), -8.0, 0.92], [Vector3(4.35, 0.0, -22.3), 10.0, 0.9],
	[Vector3(17.7, 0.0, -21.8), 30.0, 0.9], [Vector3(-18.3, 0.0, -8.8), -20.0, 0.88],
	[Vector3(6.7, 0.0, 3.2), 8.0, 0.86],
]


func _init(_builder = null) -> void:
	pass


static func local_to_world(origin: Vector3, yaw_deg: float, local: Vector3) -> Vector3:
	var a := deg_to_rad(yaw_deg)
	var c := cos(a)
	var s := sin(a)
	return Vector3(origin.x + local.x * c + local.z * s, 0.0,
		origin.z - local.x * s + local.z * c)


static func yaw_to(from: Vector3, to: Vector3) -> float:
	return rad_to_deg(atan2(to.x - from.x, to.z - from.z))


func build(builder, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "InteriorCamp"
	parent.add_child(root)
	_build_fire(builder, root)
	_build_tents(builder, root)
	_build_drug_lab(builder, root)
	_build_pit(builder, root)
	_build_leader(builder, root)
	_build_dressing(builder, root)


# ============================================================================
#  Foguera central i seients de tronc
# ============================================================================

func _build_fire(b, root: Node3D) -> void:
	var gy: float = TERRAIN_SCRIPT.height(FIRE_POS.x, FIRE_POS.z)
	b.camp("fire_pit", Vector3(FIRE_POS.x, gy, FIRE_POS.z), 14.0, 1.05, false,
		"FogueraCentral", root)
	FIRE_SCRIPT.add_light(root, Vector3(FIRE_POS.x, gy + 1.45, FIRE_POS.z),
		b.WARM_FIRE, 4.8, 18.0, true, false, 1.7, "LlumFogueraCentral")
	FIRE_SCRIPT.add_particles(root, Vector3(FIRE_POS.x, gy + 0.2, FIRE_POS.z),
		1.05, true, 26)
	FIRE_SCRIPT.add_flame(root, Vector3(FIRE_POS.x, gy + 0.21, FIRE_POS.z),
		1.18, 3.1, "FlamaFogueraCentral")
	# Troncs per seure, només a la banda est (el camí passa per l'oest).
	for spec in [[Vector2(2.25, -0.55), 0.35], [Vector2(0.25, -2.25), 1.25], [Vector2(2.45, -2.15), 2.15]]:
		var off: Vector2 = spec[0]
		var px: float = FIRE_POS.x + off.x
		var pz: float = FIRE_POS.z + off.y
		var py: float = TERRAIN_SCRIPT.height(px, pz)
		var yaw := float(spec[1])
		b.mesh_cylinder(0.23, 1.85, Vector3(px, py + 0.21, pz), b.mat("wood_rough"),
			Vector3(PI * 0.5, yaw, 0.0), root)
		b.mesh_cylinder(0.235, 0.18, Vector3(px, py + 0.22, pz), b.mat("wood_dark"),
			Vector3(PI * 0.5, yaw + 0.1, 0.0), root)


# ============================================================================
#  Tenda A (oest), Tenda B (est) i tenda reutilitzada de la Platja (est-sud)
# ============================================================================

func _build_tents(b, root: Node3D) -> void:
	_place_tent(b, root, TENT_A_POS, FIRE_POS, "TendaOest")
	_place_tent(b, root, TENT_B_POS, FIRE_POS, "TendaEst")
	# Tercera tenda: model PB_ScavTent reutilitzat del kit de la Platja.
	var c_yaw := yaw_to(TENT_C_POS, FIRE_POS)
	var cy: float = TERRAIN_SCRIPT.height(TENT_C_POS.x, TENT_C_POS.z)
	b.platja("scav_tent", Vector3(TENT_C_POS.x, cy, TENT_C_POS.z), c_yaw, 1.05, true,
		"TendaSaquejadors", root)
	# Caixes, barrils i palets dels voltants (kit de la Platja reutilitzat).
	var props := [
		["crate", Vector3(-7.2, 0.0, 7.6), 18.0, 1.0],
		["crate_open", Vector3(-8.7, 0.0, 8.6), -22.0, 0.95],
		["beach_barrel_blue", Vector3(-5.9, 0.0, 8.8), 65.0, 1.0],
		["beach_barrel_rust", Vector3(6.2, 0.0, -9.4), 30.0, 1.0],
		["pallet", Vector3(18.2, 0.0, 2.5), 12.0, 1.0],
		["crate", Vector3(18.2, 0.2, 2.5), 12.0, 0.85],
		["crate", Vector3(9.4, 0.0, 7.4), -14.0, 0.9],
		["beach_barrel_rust", Vector3(10.3, 0.0, 8.2), 40.0, 1.0],
		["crate_open", Vector3(20.2, 0.0, -13.2), 22.0, 1.0],
	]
	for spec in props:
		var pos: Vector3 = spec[1]
		var gy: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
		pos.y = gy + (0.17 if pos.y > 0.1 else 0.0)
		var alias := String(spec[0])
		if alias.begins_with("beach_"):
			b.platja(alias.trim_prefix("beach_"), pos, float(spec[2]), float(spec[3]), true,
				"PropPlatja", root)
		else:
			b.platja(alias, pos, float(spec[2]), float(spec[3]), true, "PropPlatja", root)


func _place_tent(b, root: Node3D, pos: Vector3, target: Vector3, node_name: String) -> void:
	var gy: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
	var yaw := yaw_to(pos, target)
	b.camp("tent", Vector3(pos.x, gy, pos.z), yaw, 1.0, false, node_name, root)
	# Paret del darrere i costat est (l'oest i el davant queden oberts).
	var back := local_to_world(pos, yaw, Vector3(0.0, 0.0, -2.0))
	b.add_box_collision(root, Vector3(4.6, 2.15, 0.28),
		Vector3(back.x, gy + 1.1, back.z), deg_to_rad(yaw), node_name + "ParetDarrere")
	var side := local_to_world(pos, yaw, Vector3(2.25, 0.0, -0.25))
	b.add_box_collision(root, Vector3(0.26, 1.45, 3.2),
		Vector3(side.x, gy + 0.75, side.z), deg_to_rad(yaw), node_name + "ParetEst")
	# Pals interiors de la tenda.
	for lx in [-2.15, 2.15]:
		for lz in [-1.95, 1.95]:
			var lp := local_to_world(pos, yaw, Vector3(lx, 0.0, lz))
			b.add_cylinder_collision(root, Vector3(lp.x, gy, lp.z), 0.11, 1.8,
				node_name + "Pal")


# ============================================================================
#  Tugurio i laboratori de la droga
# ============================================================================

func _build_drug_lab(b, root: Node3D) -> void:
	var lab := Node3D.new()
	lab.name = "TugurioDroga"
	root.add_child(lab)
	var yaw := DRUG_SHACK_YAW
	var gy: float = TERRAIN_SCRIPT.height(DRUG_SHACK_POS.x, DRUG_SHACK_POS.z)
	b.camp("drug_shack", Vector3(DRUG_SHACK_POS.x, gy, DRUG_SHACK_POS.z), yaw, 1.0, false,
		"Tugurio", lab)
	# Col·lisió de les tres parets i dels pals de la façana (el davant és obert).
	_add_local_wall(b, lab, DRUG_SHACK_POS, yaw, gy, Vector3(0.0, 0.0, 1.95),
		Vector3(5.65, 2.8, 0.3), 1.4, "TugurioParetDarrere")
	_add_local_wall(b, lab, DRUG_SHACK_POS, yaw, gy, Vector3(2.9, 0.0, 0.3),
		Vector3(0.3, 2.45, 3.3), 1.22, "TugurioParetDreta")
	_add_local_wall(b, lab, DRUG_SHACK_POS, yaw, gy, Vector3(-2.9, 0.0, 1.15),
		Vector3(0.3, 2.5, 1.6), 1.25, "TugurioParetEsquerra")
	for lx in [-2.7, 2.7]:
		for lz in [-1.7, 1.7]:
			var lp := local_to_world(DRUG_SHACK_POS, yaw, Vector3(lx, 0.0, lz))
			var py: float = TERRAIN_SCRIPT.height(lp.x, lp.z)
			b.add_cylinder_collision(lab, Vector3(lp.x, py, lp.z), 0.16, 2.7, "PalTugurio")
	# Estris del laboratori a la façana.
	_place_local_camp(b, lab, "drug_table", DRUG_SHACK_POS, yaw, DRUG_TABLE_LOCAL,
		yaw - 24.0, 1.0, true, "TaulaDroga")
	_place_local_camp(b, lab, "drug_still", DRUG_SHACK_POS, yaw, DRUG_STILL_LOCAL,
		yaw - 58.0, 1.0, true, "AlambíDroga")
	_place_local_camp(b, lab, "drug_crate", DRUG_SHACK_POS, yaw, DRUG_CRATE_LOCAL,
		yaw - 76.0, 1.0, true, "CaixaDroga")
	_place_local_camp(b, lab, "drug_crate", DRUG_SHACK_POS, yaw, DRUG_CRATE2_LOCAL,
		yaw + 34.0, 0.95, true, "CaixaDrogaEsquerra")
	# Llum verda de la bombeta del tugurio i suau contrapunt al taulell.
	var lamp := local_to_world(DRUG_SHACK_POS, yaw, Vector3(0.45, 0.0, 0.45))
	var lgy: float = TERRAIN_SCRIPT.height(lamp.x, lamp.z)
	FIRE_SCRIPT.add_light(lab, Vector3(lamp.x, lgy + 2.15, lamp.z), b.DRUG_GREEN, 2.5, 9.5,
		false, false, 7.2, "LlumVerdaTugurio")
	var table := local_to_world(DRUG_SHACK_POS, yaw, DRUG_TABLE_LOCAL)
	var tgy: float = TERRAIN_SCRIPT.height(table.x, table.z)
	FIRE_SCRIPT.add_light(lab, Vector3(table.x, tgy + 1.45, table.z), b.DRUG_GREEN, 0.85, 4.6,
		false, false, 9.1, "LlumVerdaTaula")


func _add_local_wall(b, parent: Node3D, origin: Vector3, yaw_deg: float, gy: float,
		local: Vector3, size: Vector3, center_h: float, node_name: String) -> void:
	var w := local_to_world(origin, yaw_deg, local)
	b.add_box_collision(parent, size, Vector3(w.x, gy + center_h, w.z),
		deg_to_rad(yaw_deg), node_name)


func _place_local_camp(b, parent: Node3D, asset: String, origin: Vector3, yaw_deg: float,
		local: Vector3, asset_yaw: float, scale_f: float, collide: bool, node_name: String) -> Node3D:
	var w := local_to_world(origin, yaw_deg, local)
	var gy: float = TERRAIN_SCRIPT.height(w.x, w.z)
	return b.camp(asset, Vector3(w.x, gy, w.z), asset_yaw, scale_f, collide, node_name, parent)


# ============================================================================
#  Clos de baralles
# ============================================================================

func _build_pit(b, root: Node3D) -> void:
	var gy: float = TERRAIN_SCRIPT.height(PIT_POS.x, PIT_POS.z)
	b.camp("pit_ring", Vector3(PIT_POS.x, gy - 0.02, PIT_POS.z), 0.0, 1.0, false,
		"ClosDeBaralles", root)
	# Col·lisió dels trams del mur, amb l'obertura oest per on s'hi entra.
	for i in range(PIT_SEGMENTS):
		if i == PIT_GAP_INDEX:
			continue
		var a: float = TAU * float(i) / float(PIT_SEGMENTS)
		var cx := PIT_POS.x + cos(a) * PIT_RADIUS
		var cz := PIT_POS.z + sin(a) * PIT_RADIUS
		b.add_box_collision(root, Vector3(0.62, 0.74, 1.16),
			Vector3(cx, gy + 0.35, cz), -a, "ColisioClos%d" % i)
	# Fanal vermell penjat d'un pal fora del clos, a l'est.
	var pole_pos := Vector3(PIT_POS.x + 4.15, 0.0, PIT_POS.z + 0.25)
	var py: float = TERRAIN_SCRIPT.height(pole_pos.x, pole_pos.z)
	b.mesh_cylinder(0.09, 4.9, Vector3(pole_pos.x, py + 2.45, pole_pos.z), b.mat("iron"),
		Vector3.ZERO, root)
	b.add_cylinder_collision(root, Vector3(pole_pos.x, py, pole_pos.z), 0.16, 4.9, "PalFanalClos")
	b.mesh_box(Vector3(1.15, 0.09, 0.09), Vector3(pole_pos.x - 0.5, py + 4.72, pole_pos.z),
		b.mat("iron"), Vector3.ZERO, root)
	b.mesh_cylinder(0.018, 0.55, Vector3(pole_pos.x - 1.0, py + 4.44, pole_pos.z),
		b.mat("iron"), Vector3.ZERO, root)
	b.mesh_box(Vector3(0.25, 0.32, 0.25), Vector3(pole_pos.x - 1.0, py + 4.04, pole_pos.z),
		b.mat("iron"), Vector3.ZERO, root)
	b.mesh_box(Vector3(0.18, 0.23, 0.18), Vector3(pole_pos.x - 1.0, py + 4.04, pole_pos.z),
		b.mat("ember"), Vector3.ZERO, root)
	FIRE_SCRIPT.add_light(root, Vector3(pole_pos.x - 1.0, py + 4.0, pole_pos.z), b.BLOOD_RED,
		2.7, 12.5, false, false, 4.6, "LlumVermellaClos")


# ============================================================================
#  Tron del líder, rellotge de trofeus, gàbia i ferralla
# ============================================================================

func _build_leader(b, root: Node3D) -> void:
	var gy: float = TERRAIN_SCRIPT.height(LEADER_PLATFORM_POS.x, LEADER_PLATFORM_POS.z)
	# Tarima de fusta massissa on s'enfila el líder.
	b.solid_box(LEADER_PLATFORM_SIZE, Vector3(LEADER_PLATFORM_POS.x,
		gy + LEADER_PLATFORM_HEIGHT * 0.5, LEADER_PLATFORM_POS.z),
		b.mat("wood_rough"), Vector3.ZERO, root).name = "TarimaLider"
	# Segon graó davant la tarima.
	b.solid_box(Vector3(2.2, 0.13, 0.55), Vector3(LEADER_PLATFORM_POS.x,
		gy + 0.065, LEADER_PLATFORM_POS.z + LEADER_PLATFORM_SIZE.z * 0.5 + 0.3),
		b.mat("wood"), Vector3.ZERO, root).name = "GraoLider"
	# Catifa de taulons vermells envellits sobre la tarima (una mica enrere).
	b.mesh_box(Vector3(1.5, 0.025, 1.9), Vector3(LEADER_PLATFORM_POS.x,
		gy + LEADER_PLATFORM_HEIGHT + 0.013, LEADER_PLATFORM_POS.z - 0.1),
		b.mat("tarp_red"), Vector3.ZERO, root)
	# Rellotge de trofeus darrere del líder.
	var ry: float = TERRAIN_SCRIPT.height(RACK_POS.x, RACK_POS.z)
	b.camp("trophy_rack", Vector3(RACK_POS.x, ry, RACK_POS.z), 0.0, 1.0, false,
		"RellotgeDeTrofeus", root)
	b.add_box_collision(root, Vector3(4.5, 1.3, 0.9),
		Vector3(RACK_POS.x, ry + 0.65, RACK_POS.z), 0.0, "ColisioRellotge")
	# Torxes del líder (brasers alts).
	for pos in LEADER_TORCHES:
		var ty: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
		b.camp("torch_post", Vector3(pos.x, ty, pos.z), 0.0, 1.0, false, "TorxaLider", root)
		b.add_cylinder_collision(root, Vector3(pos.x, ty, pos.z), 0.17, 2.7, "ColisioTorxaLider")
		FIRE_SCRIPT.add_light(root, Vector3(pos.x + 0.1, ty + 3.02, pos.z + 0.04),
			b.WARM_FIRE, 2.6, 11.0, false, false, pos.x * 0.6, "LlumTorxaLider")
		FIRE_SCRIPT.add_particles(root, Vector3(pos.x + 0.1, ty + 2.96, pos.z + 0.04),
			0.55, true, 10)
		FIRE_SCRIPT.add_flame(root, Vector3(pos.x + 0.1, ty + 2.73, pos.z - 0.03),
			0.66, pos.x * 0.41 + 2.2, "FlamaTorxaLider")
	# Gàbia penjant a l'oest i munt de ferralla a l'est.
	var cy: float = TERRAIN_SCRIPT.height(CAGE_POS.x, CAGE_POS.z)
	b.camp("hanging_cage", Vector3(CAGE_POS.x, cy, CAGE_POS.z), 0.0, 1.0, false,
		"GabiaPresos", root)
	b.add_cylinder_collision(root, Vector3(CAGE_POS.x - 0.72, cy, CAGE_POS.z), 0.22, 3.4,
		"ColisioPostGabia")
	b.add_cylinder_collision(root, Vector3(CAGE_POS.x + 0.62, cy, CAGE_POS.z), 0.55, 1.5,
		"ColisioGabia")
	var sy: float = TERRAIN_SCRIPT.height(SCRAP_PILE_POS.x, SCRAP_PILE_POS.z)
	b.camp("scrap_pile", Vector3(SCRAP_PILE_POS.x, sy, SCRAP_PILE_POS.z), 22.0, 1.05, true,
		"MuntFerralla", root)


# ============================================================================
#  Estanques del camp
# ============================================================================

func _build_dressing(b, root: Node3D) -> void:
	for spec in INTERIOR_PIKES:
		var pos: Vector3 = spec[0]
		var gy: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
		b.camp("skull_pike", Vector3(pos.x, gy, pos.z), float(spec[1]), float(spec[2]),
			false, "EstacaTrofeu", root)
		b.add_cylinder_collision(root, Vector3(pos.x, gy, pos.z), 0.16, 2.1, "ColisioEstacaTrofeu")
