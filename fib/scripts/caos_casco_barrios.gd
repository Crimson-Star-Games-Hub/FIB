extends RefCounted
## **Barris del Casco Viejo**: l'Hospital de la Caridad (façana i porta cap a
## l'interior dels Jesuïtes), el recinte exterior d'El Coso (plaça de toros amb
## porta cap a l'arena), el Barrio de las Adoberías amb la casa segura de Terra
## Lliure, les cases del perímetre, l'skyline i el mobiliari urbà.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const RASO_MATS := preload("res://scripts/raso_material_library.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const HOSPITAL_CENTER := Vector3(28.6, 0.0, 4.0)
const HOSPITAL_SIZE := Vector3(15.4, 9.5, 13.4)
const HOSPITAL_FACADE_X := 20.9
const COSO_CENTER := Vector3(27.0, 0.0, -25.0)
const COSO_RADIUS := 10.5
const COSO_HEIGHT := 7.4
const COSO_SEGMENTS := 24
const SAFEHOUSE_POS := Vector3(-38.5, 0.0, 22.0)
const SAFEHOUSE_W := 5.4
const SAFEHOUSE_D := 6.2
const SAFEHOUSE_H := 4.0

var _b


func _init(builder) -> void:
	_b = builder


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BarrisDelCasco"
	parent.add_child(root)
	_build_hospital(root)
	_build_coso_exterior(root)
	_build_adoberias(root)
	_build_perimeter_and_skyline(root)
	_build_street_props(root)


# ============================================================================
#  Hospital de la Caridad (façana oest, porta cap a l'interior)
# ============================================================================

func _build_hospital(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "HospitalDeLaCaridad"
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var plaster: Material = _b.mat("plaster_cream")
	var plaster_ochre: Material = _b.mat("plaster_ochre")
	var dark: Material = _b.mat("charcoal")
	var roof: Material = _b.mat("terracotta")
	var wood: Material = _b.mat("wood_dark")
	_b.add_mesh_box(HOSPITAL_SIZE, HOSPITAL_CENTER + Vector3(0.0, HOSPITAL_SIZE.y * 0.5, 0.0),
		plaster, Vector3.ZERO, node)
	_b.add_collision_box(node, HOSPITAL_SIZE,
		HOSPITAL_CENTER + Vector3(0.0, HOSPITAL_SIZE.y * 0.5, 0.0), 0.0, "ColisioHospital")
	_b.add_mesh_box(Vector3(HOSPITAL_SIZE.x + 0.8, 0.36, HOSPITAL_SIZE.z + 0.8),
		Vector3(HOSPITAL_CENTER.x, HOSPITAL_SIZE.y + 0.2, HOSPITAL_CENTER.z), roof,
		Vector3.ZERO, node)
	# Façana oest (local +Z = oest), dins del pla del cos per no coincidir-hi.
	var fac: Node3D = _b.facade(node, Vector3(HOSPITAL_FACADE_X, 0.0, HOSPITAL_CENTER.z),
		-90.0, "FacanaHospital")
	_b.add_mesh_box(Vector3(13.1, 9.4, 0.2), Vector3(0.0, 4.7, 0.0), plaster_ochre,
		Vector3.ZERO, fac)
	_b.add_mesh_box(Vector3(13.5, 1.0, 0.28), Vector3(0.0, 0.5, 0.13), stone_dark,
		Vector3.ZERO, fac)
	_b.add_cornice(fac, 0.0, 4.9, 13.6, 0.45, stone, 0.25)
	_b.add_cornice(fac, 0.0, 9.0, 13.7, 0.65, stone_dark, 0.32)
	_b.add_pediment(fac, 0.0, 9.3, 7.8, 1.7, stone_dark, plaster)
	# Portal d'arc, columnes i finestres.
	_b.add_arched_opening(fac, 0.0, 0.25, 3.1, 4.7, stone_dark, dark, 0.2)
	for sx: float in [-2.15, 2.15]:
		_b.add_column(fac, Vector3(sx, 0.35, 0.35), 4.7, 0.26, stone)
	for sx: float in [-4.4, 4.4]:
		_b.add_arched_opening(fac, sx, 1.35, 1.35, 2.9, stone_dark, dark, 0.16)
		_b.add_arched_opening(fac, sx, 5.7, 1.25, 2.0, stone_dark, dark, 0.16)
	_b.add_round_window(fac, 0.0, 6.9, 1.15, stone_dark, dark)
	_b.add_sign("HOSPITAL DE LA CARIDAD", Vector3(0.0, 5.45, 0.42), 0.0, 24,
		Color(0.92, 0.84, 0.64), fac)
	# Creu de pedra al capdamunt.
	for part in [[Vector3(0.0, 11.75, 0.1), Vector3(0.16, 1.5, 0.16)],
			[Vector3(0.0, 12.0, 0.1), Vector3(0.85, 0.16, 0.16)]]:
		_b.add_mesh_box(part[1], part[0], stone_dark, Vector3.ZERO, fac)
	# Porta funcional cap a l'interior (a 0,16 m per davant de la façana).
	var door = DOOR_SCRIPT.new()
	door.name = "PortaCaridad"
	door.width = 2.1
	door.height = 2.8
	door.position = Vector3(HOSPITAL_FACADE_X - 0.18, 1.42, HOSPITAL_CENTER.z)
	door.rotation.y = PI * 0.5
	door.panel_material = wood
	door.scene_path = SceneTransitionsScript.scene_path("caos_caridad")
	door.transition_title = "HOSPITAL DE LA CARIDAD"
	door.arrival_id = &"caos_caridad_from_casco"
	door.prompt_text = "Entrar a l'Hospital de la Caridad [E]"
	node.add_child(door)
	# Llums de paret laterals (encesos de nit).
	for sz: float in [-2.2, 2.2]:
		var lamp := OmniLight3D.new()
		lamp.name = "LlumPortalCaridad"
		lamp.position = Vector3(HOSPITAL_FACADE_X - 0.8, 3.3, HOSPITAL_CENTER.z + sz)
		lamp.light_color = Color(1.0, 0.72, 0.42)
		lamp.light_energy = 1.8
		lamp.omni_range = 8.5
		lamp.shadow_enabled = false
		node.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 1.8, "range": 8.5})
	_b.raso("rubble", Vector3(15.0, 0.0, 12.4), 20.0, 0.9, false, "RunaHospital", node)
	_b.raso("bench", Vector3(19.7, 0.0, 7.4), 90.0, 1.0, true, "BancHospital", node)


# ============================================================================
#  El Coso: recinte exterior de la plaça de toros
# ============================================================================

func _build_coso_exterior(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "RecinteElCoso"
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var brick: Material = _b.mat("brick")
	var dark: Material = _b.mat("charcoal")
	var roof: Material = _b.mat("terracotta")
	var wood: Material = _b.mat("wood_dark")
	# Anell de maó amb sòcol i cornisa de pedra (trams sense solapar-se).
	var seg_len := 2.0 * (COSO_RADIUS - 0.8) * tan(PI / float(COSO_SEGMENTS)) * 0.97
	for i in range(COSO_SEGMENTS):
		var a := TAU * float(i) / float(COSO_SEGMENTS)
		var dir := Vector3(sin(a), 0.0, cos(a))
		var R := COSO_RADIUS - 0.4
		var p := COSO_CENTER + dir * R
		_b.add_mesh_box(Vector3(seg_len, COSO_HEIGHT, 0.8),
			Vector3(p.x, COSO_HEIGHT * 0.5 + 0.02, p.z), brick,
			Vector3(0.0, a, 0.0), node)
		var p_base := COSO_CENTER + dir * (R + 0.04)
		_b.add_mesh_box(Vector3(seg_len + 0.04, 0.9, 0.96),
			Vector3(p_base.x, 0.45, p_base.z), stone_dark, Vector3(0.0, a, 0.0), node)
		_b.add_mesh_box(Vector3(seg_len + 0.04, 0.46, 1.16),
			Vector3(p_base.x, COSO_HEIGHT + 0.27, p_base.z), stone, Vector3(0.0, a, 0.0), node)
		# Pilastres cada dues seccions, fora del portal sud.
		if i % 2 == 0 and not (i == 0 or i == COSO_SEGMENTS - 1 or i == 1 or i == COSO_SEGMENTS - 2):
			var pp := COSO_CENTER + dir * (COSO_RADIUS + 0.18)
			_b.add_mesh_box(Vector3(0.55, COSO_HEIGHT - 0.8, 0.32),
				Vector3(pp.x, COSO_HEIGHT * 0.5 + 0.25, pp.z), stone_dark,
				Vector3(0.0, a, 0.0), node)
	_b.add_cylinder_collision(node, Vector3(COSO_CENTER.x, 0.0, COSO_CENTER.z),
		COSO_RADIUS - 0.3, 8.2, "ColisioCosoExterior")
	# Façana sud del portal (local +Z = sud).
	var z_front := COSO_CENTER.z + COSO_RADIUS
	var fac: Node3D = _b.facade(node, Vector3(COSO_CENTER.x, 0.0, z_front + 0.02), 0.0,
		"FacanaCoso")
	_b.add_arched_opening(fac, 0.0, 0.15, 4.1, 5.15, stone_dark, dark, 0.22)
	for sx: float in [-2.75, 2.75]:
		_b.add_column(fac, Vector3(sx, 0.25, 0.35), 5.2, 0.32, stone)
	_b.add_cornice(fac, 0.0, 5.95, 7.4, 0.65, stone, 0.35)
	_b.add_pediment(fac, 0.0, 6.2, 6.4, 1.4, stone_dark, dark)
	_b.add_sign("PLAZA DE TOROS", Vector3(0.0, 5.62, 0.7), 0.0, 22,
		Color(0.92, 0.82, 0.6), fac)
	# Banderoles vermelles i ocres (teles PBR) a banda i banda.
	for sx: float in [-3.55, 3.55]:
		var mat: Material = _b.mat("red") if sx < 0.0 else _b.mat("ochre")
		_b.add_mesh_box(Vector3(0.7, 2.1, 0.05), Vector3(sx, 4.2, 0.42), mat,
			Vector3(0.0, 0.0, 0.06 if sx < 0.0 else -0.06), fac)
		var lamp := OmniLight3D.new()
		lamp.name = "LlumPortalCoso"
		lamp.position = Vector3(COSO_CENTER.x + sx, 3.3, z_front + 0.9)
		lamp.light_color = Color(1.0, 0.6, 0.28)
		lamp.light_energy = 2.0
		lamp.omni_range = 9.5
		lamp.shadow_enabled = false
		node.add_child(lamp)
		_b.night_lights.append({"light": lamp, "energy": 2.0, "range": 9.5})
	var door = DOOR_SCRIPT.new()
	door.name = "PortaCoso"
	door.width = 2.8
	door.height = 3.4
	door.position = Vector3(COSO_CENTER.x, 1.5, z_front + 0.26)
	door.rotation.y = 0.0
	door.panel_material = wood
	door.scene_path = SceneTransitionsScript.scene_path("caos_coso")
	door.transition_title = "EL COSO"
	door.arrival_id = &"caos_coso_from_casco"
	door.prompt_text = "Entrar a El Coso [E]"
	node.add_child(door)
	# Runa i tanques de fusta a la vora.
	_b.raso("rubble", Vector3(13.8, 0.0, -13.5), 15.0, 0.95,
		false, "RunaCoso", node)
	_b.raso("crate", Vector3(COSO_CENTER.x + 7.2, 0.0, z_front + 2.2), 18.0, 1.0, true,
		"CaixaCoso", node)


# ============================================================================
#  Barrio de las Adoberías i casa segura de Terra Lliure
# ============================================================================

func _build_adoberias(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "Adoberias"
	root.add_child(node)
	var stone: Material = _b.mat("limestone")
	var stone_dark: Material = _b.mat("limestone_dark")
	var plaster: Material = _b.mat("plaster_ochre")
	var brick: Material = _b.mat("brick")
	var wood: Material = _b.mat("wood_dark")
	var roof: Material = _b.mat("terracotta")
	var leather: Material = PBR_LIBRARY.make(&"leather")
	leather.albedo_color = Color(0.36, 0.2, 0.12)
	# --- Casa segura oberta per l'est ---
	var sh := Node3D.new()
	sh.name = "CasaSeguraTerraLliure"
	node.add_child(sh)
	var sx := SAFEHOUSE_POS.x
	var sz := SAFEHOUSE_POS.z
	var hw := SAFEHOUSE_W * 0.5
	var hd := SAFEHOUSE_D * 0.5
	var th := 0.45
	var wall_h := SAFEHOUSE_H
	# Paret del darrere (oest), laterals (nord/sud), fronts i llinda.
	_b.add_mesh_box(Vector3(th, wall_h, SAFEHOUSE_D),
		Vector3(sx - hw + th * 0.5, wall_h * 0.5, sz), plaster, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(SAFEHOUSE_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz - hd + th * 0.5), plaster, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(SAFEHOUSE_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz + hd - th * 0.5), plaster, Vector3.ZERO, sh)
	var front_x := sx + hw - th * 0.5
	var door_w := 2.4
	var side_w := (SAFEHOUSE_D - door_w) * 0.5
	_b.add_mesh_box(Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz - hd + side_w * 0.5), stone, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz + hd - side_w * 0.5), stone, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(th, 1.15, door_w),
		Vector3(front_x, wall_h - 0.575, sz), stone, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(SAFEHOUSE_W + 0.5, 0.3, SAFEHOUSE_D + 0.5),
		Vector3(sx, wall_h + 0.15, sz), roof, Vector3.ZERO, sh)
	# Col·lisions: parets i llinda (el pas queda obert).
	_b.add_collision_box(sh, Vector3(th, wall_h, SAFEHOUSE_D),
		Vector3(sx - hw + th * 0.5, wall_h * 0.5, sz), 0.0, "ColisioCasaSeguraOest")
	_b.add_collision_box(sh, Vector3(SAFEHOUSE_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz - hd + th * 0.5), 0.0, "ColisioCasaSeguraNord")
	_b.add_collision_box(sh, Vector3(SAFEHOUSE_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz + hd - th * 0.5), 0.0, "ColisioCasaSeguraSud")
	_b.add_collision_box(sh, Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz - hd + side_w * 0.5), 0.0, "ColisioCasaSeguraFrontA")
	_b.add_collision_box(sh, Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz + hd - side_w * 0.5), 0.0, "ColisioCasaSeguraFrontB")
	_b.add_collision_box(sh, Vector3(th, 1.15, door_w),
		Vector3(front_x, wall_h - 0.575, sz), 0.0, "ColisioCasaSeguraLlinda")
	# Marc de pedra de la porta.
	for sgn: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.22, 2.9, 0.3),
			Vector3(front_x + 0.25, 1.45, sz + sgn * (door_w * 0.5 + 0.08)), stone_dark,
			Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(0.22, 0.3, door_w + 0.5),
		Vector3(front_x + 0.25, 2.95, sz), stone_dark, Vector3.ZERO, sh)
	# Interior: taula, caixa, llum calenta i un penjoll vermell discret.
	_b.add_mesh_box(Vector3(0.9, 0.78, 1.5), Vector3(sx - hw + 0.9, 0.39, sz),
		wood, Vector3.ZERO, sh)
	_b.add_collision_box(sh, Vector3(0.95, 0.8, 1.55),
		Vector3(sx - hw + 0.9, 0.4, sz), 0.0, "ColisioTaulaCasaSegura")
	_b.add_mesh_box(Vector3(0.45, 1.35, 0.06), Vector3(front_x - 0.12, 3.1, sz + 0.9),
		_b.mat("red"), Vector3.ZERO, sh)
	var lamp := OmniLight3D.new()
	lamp.name = "LlumCasaSegura"
	lamp.position = Vector3(sx - 0.2, 2.9, sz)
	lamp.light_color = Color(1.0, 0.68, 0.38)
	lamp.light_energy = 2.2
	lamp.omni_range = 7.0
	lamp.shadow_enabled = false
	sh.add_child(lamp)
	# --- Bassals de tenyir (adoberies) ---
	var vats := [[-27.5, 15.5], [-29.8, 18.2], [-26.8, 20.4]]
	for i in range(vats.size()):
		var vx := float(vats[i][0])
		var vz := float(vats[i][1])
		_b.add_mesh_cylinder(1.35, 0.9, Vector3(vx, 0.45, vz), brick, Vector3.ZERO, node)
		# Superfície de líquid 3 cm per sobre del brocal (evita cares coplanars).
		_b.add_mesh_cylinder(1.14, 0.04, Vector3(vx, 0.92, vz), _b.mat("limestone_dark"),
			Vector3.ZERO, node)
		_b.add_cylinder_collision(node, Vector3(vx, 0.0, vz), 1.4, 0.95,
			"ColisioBassaAdoberia")
	# --- Estenedors de pells ---
	for spec in [[-31.0, 13.5, 20.0], [-25.6, 25.0, -35.0],
			[-25.8, 31.0, 10.0], [-30.0, 23.2, -10.0]]:
		_build_rack(node, Vector3(float(spec[0]), 0.0, float(spec[1])), float(spec[2]),
			wood, leather)
	# --- Murs i restes de les adoberies ---
	_b.add_ruined_wall(node, Vector3(-41.5, 0.0, 9.5), Vector3(-33.5, 0.0, 9.5), 3.2, 0.35,
		stone, 41)
	_b.add_ruined_wall(node, Vector3(-31.0, 0.0, 33.0), Vector3(-25.0, 0.0, 34.0), 2.6, 0.35,
		stone_dark, 42)
	_b.add_ruined_wall(node, Vector3(-22.8, 0.0, 11.0), Vector3(-22.8, 0.0, 18.0), 2.4, 0.32,
		plaster, 43)
	_b.raso("crate", Vector3(-24.6, 0.0, 13.2), 12.0, 0.95, true, "CaixaAdoberia", node)
	_b.raso("barrel", Vector3(-25.1, 0.0, 14.1), 0.0, 1.0, true, "BarrilAdoberia", node)
	_b.raso("rubble", Vector3(-35.8, 0.0, 30.8), 25.0, 0.95, false, "RunaAdoberia", node)
	_b.raso("dumpster", Vector3(-21.4, 0.0, 25.2), 90.0, 1.0, true, "ContenidorAdoberia", node)
	_b.platja("scav_tent", Vector3(-41.2, 0.0, 31.0), 35.0, 0.95, true, "TendaAdoberia", node)
	_b.raso("dead_tree", Vector3(-24.4, 0.0, 5.0), 25.0, 0.9, false, "ArbreMortAdoberia", node)


func _build_rack(parent: Node3D, pos: Vector3, yaw_deg: float, wood: Material,
		leather: Material) -> void:
	var rack := Node3D.new()
	rack.name = "EstenedorPells"
	rack.position = pos
	rack.rotation_degrees.y = yaw_deg
	parent.add_child(rack)
	# Dues forques de fusta i barra superior.
	for sx: float in [-1.15, 1.15]:
		_b.add_mesh_box(Vector3(0.13, 2.35, 0.13),
			Vector3(sx, 1.175, 0.0), wood, Vector3.ZERO, rack)
		_b.add_mesh_box(Vector3(0.13, 1.4, 0.13),
			Vector3(sx, 0.7, 0.38), wood, Vector3(deg_to_rad(-28.0), 0.0, 0.0), rack)
		_b.add_mesh_box(Vector3(0.13, 1.4, 0.13),
			Vector3(sx, 0.7, -0.38), wood, Vector3(deg_to_rad(28.0), 0.0, 0.0), rack)
	_b.add_mesh_box(Vector3(2.55, 0.11, 0.11), Vector3(0.0, 2.32, 0.0), wood,
		Vector3.ZERO, rack)
	# Pells esteses (dos panells gruixuts separats de la barra).
	for i in range(2):
		var px := -0.55 + float(i) * 1.1
		_b.add_mesh_box(Vector3(0.92, 1.25, 0.035),
			Vector3(px, 1.68, 0.06 - float(i) * 0.12), leather,
			Vector3(0.0, 0.05 * float(i * 2 - 1), 0.04 * float(i * 2 - 1)), rack)
	_b.add_collision_box(parent, Vector3(2.6, 2.3, 0.9),
		pos + Vector3(0.0, 1.15, 0.0), deg_to_rad(yaw_deg), "ColisioEstenedor")


# ============================================================================
#  Perímetre, cases i skyline
# ============================================================================

func _build_perimeter_and_skyline(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PerimetreCasco"
	root.add_child(node)
	# Casa racionalista posterior a la cantonada sud-est, dins dels límits.
	var inner := [
		["house_1f", Vector3(32.0, 0.0, 34.0), 180.0, Vector3(9.8, 5.5, 10.8)],
	]
	for raw in inner:
		var spec: Array = raw as Array
		var pos: Vector3 = spec[1]
		_b.raso(String(spec[0]), pos, float(spec[2]), 1.0, false, "CasaCasco", node)
		var size: Vector3 = spec[3]
		_b.add_collision_box(node, size, pos + Vector3(0.0, size.y * 0.5, 0.0), 0.0,
			"ColisioCasaCasco")
	# Skyline de fons, fora dels límits jugables (X ±44, Z −42..44).
	var backdrop := [
		["house_2f", Vector3(-52.0, 0.0, -4.0), 90.0],
		["house_2f", Vector3(-52.0, 0.0, 14.0), 90.0],
		["house_2f", Vector3(-52.0, 0.0, 36.0), 90.0],
		["house_2f", Vector3(52.0, 0.0, 6.0), -90.0],
		["house_2f", Vector3(52.0, 0.0, 24.0), -90.0],
		["house_2f", Vector3(-34.0, 0.0, 52.0), 180.0],
		["house_2f", Vector3(-14.0, 0.0, 52.0), 180.0],
		["house_2f", Vector3(22.0, 0.0, 52.0), 180.0],
		["house_2f", Vector3(-34.0, 0.0, -52.0), 0.0],
		["house_2f", Vector3(36.0, 0.0, -56.0), 0.0],
		["factory_ruined", Vector3(-4.0, 0.0, -56.0), 0.0],
		["chimney", Vector3(46.0, 0.0, -44.0), 0.0],
		["chimney", Vector3(52.0, 0.0, 46.0), 0.0],
	]
	for raw in backdrop:
		var spec: Array = raw as Array
		_b.raso(String(spec[0]), spec[1] as Vector3, float(spec[2]), 1.0, false,
			"FonsCasco", node)
	# Murs en ruïnes per tancar els solars buits entre edificis.
	_b.add_ruined_wall(node, Vector3(-44.0, 0.0, -37.0), Vector3(-18.0, 0.0, -37.0), 3.4,
		0.5, _b.mat("limestone_dark"), 51)
	_b.add_ruined_wall(node, Vector3(14.0, 0.0, -39.5), Vector3(16.0, 0.0, -15.0), 3.0, 0.5,
		_b.mat("limestone"), 52)
	_b.add_ruined_wall(node, Vector3(40.0, 0.0, 14.0), Vector3(40.0, 0.0, 33.0), 3.2, 0.45,
		_b.mat("limestone_dark"), 53)


# ============================================================================
#  Mobiliari urbà, fanals i brossa
# ============================================================================

func _build_street_props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariCasco"
	root.add_child(node)
	var stone_dark: Material = _b.mat("limestone_dark")
	# Fanals de sodi.
	_b.street_lamp(Vector3(6.4, 0.0, 31.0), 180.0, 2.2, 12.0, node)
	_b.street_lamp(Vector3(-6.4, 0.0, 25.0), 0.0, 2.2, 12.0, node)
	_b.street_lamp(Vector3(-12.6, 0.0, 12.6), 0.0, 2.0, 11.5, node)
	_b.street_lamp(Vector3(12.6, 0.0, 12.6), 180.0, 2.0, 11.5, node)
	_b.street_lamp(Vector3(-17.0, 0.0, -6.0), 0.0, 2.0, 11.0, node)
	_b.street_lamp(Vector3(17.4, 0.0, -8.6), 180.0, 2.0, 11.0, node)
	_b.street_lamp(Vector3(-22.0, 0.0, 9.0), 0.0, 1.9, 10.5, node)
	# Bancs de pedra/fusta, arbres morts i brossa saquejable.
	for spec in [[-5.5, 16.0, 90.0], [5.5, 16.0, -90.0], [-9.6, 1.2, 0.0],
			[9.6, 1.2, 180.0], [16.6, 1.0, -90.0]]:
		_b.raso("bench", Vector3(float(spec[0]), 0.0, float(spec[1])), float(spec[2]), 1.0,
			true, "BancCasco", node)
	for pos in [Vector3(-15.5, 0.0, 18.0), Vector3(15.0, 0.0, 18.0),
			Vector3(-20.5, 0.0, -17.5)]:
		_b.raso("dead_tree", pos, 22.0, 0.9, false, "ArbreMortCasco", node)
	_b.raso("trash_bin", Vector3(7.4, 0.0, 27.0), 0.0, 1.0, false, "PapereraCasco", node)
	_b.raso("trash_bag", Vector3(-7.6, 0.0, 26.2), 30.0, 1.0, false, "BossesCasco", node)
	_b.raso("trash_bin", Vector3(-15.8, 0.0, 5.8), 0.0, 1.0, false, "PapereraPlaçaCasco", node)
	_b.raso("trash_bag", Vector3(14.8, 0.0, 5.2), -20.0, 1.0, false, "BossesPlaçaCasco", node)
	_b.raso("crate", Vector3(21.2, 0.0, 13.2), 15.0, 0.95, true, "CaixaCasco", node)
	_b.raso("barrel", Vector3(22.1, 0.0, 12.5), 0.0, 1.0, true, "BarrilCasco", node)
	_b.raso("rubble", Vector3(-15.0, 0.0, 28.4), 30.0, 1.0, false, "RunaCarrerCasco", node)
	_b.raso("rubble", Vector3(10.5, 0.0, -17.6), -15.0, 1.05, false, "RunaAtriumCasco", node)
	_b.raso("rubble", Vector3(-4.5, 0.0, -21.0), 45.0, 0.9, false, "RunaCatedralCasco", node)
	# Fites de pedra baixes a la plaça.
	for spec in [[-17.0, 14.5], [17.0, 14.5], [-17.0, -9.5], [17.0, -9.5]]:
		var p := Vector3(float(spec[0]), 0.0, float(spec[1]))
		_b.add_mesh_box(Vector3(0.7, 1.1, 0.7), p + Vector3(0.0, 0.55, 0.0), stone_dark,
			Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.9, 0.18, 0.9), p + Vector3(0.0, 1.18, 0.0),
			_b.mat("limestone"), Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.8, 1.3, 0.8), p + Vector3(0.0, 0.65, 0.0),
			0.0, "ColisioFitaPlaça")
