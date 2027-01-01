extends RefCounted
## **Barris del Casco Viejo**: l'Hospital de la Caridad (façana i porta cap a
## l'interior dels Jesuïtes), el recinte exterior d'El Coso (plaça de toros amb
## porta cap a l'arena), el Barrio de las Adoberías amb la casa de la
## curtidora i el mobiliari urbà. Les cases i l'skyline són a `caos_casco_blocks.gd`.

const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const RASO_MATS := preload("res://scripts/raso_material_library.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const STONE := preload("res://scripts/caos_stonework.gd")
const PALACES := preload("res://scripts/caos_casco_palaces.gd")
const COSO := preload("res://scripts/caos_casco_coso.gd")

const HOSPITAL_CENTER := Vector3(28.6, 0.0, 4.0)
const HOSPITAL_SIZE := Vector3(15.4, 9.5, 13.4)
const HOSPITAL_FACADE_X := 20.9
const COSO_CENTER := Vector3(27.0, 0.0, -25.0)
const COSO_RADIUS := 10.5
const TANNERY_POS := Vector3(-38.5, 0.0, 22.0)
const TANNERY_W := 5.4
const TANNERY_D := 6.2
const TANNERY_H := 4.0
const STONE_COLOR := Color(0.66, 0.58, 0.45)
const PLASTER_COLOR := Color(0.72, 0.56, 0.36)
const VAT_BRICK := Color(0.48, 0.28, 0.20)
## Tints de les basses: almagra, ocre i anyil.
const DYES := [Color(0.34, 0.09, 0.06), Color(0.50, 0.33, 0.09), Color(0.09, 0.13, 0.25)]

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 1829


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BarrisDelCasco"
	parent.add_child(root)
	_build_hospital(root)
	await _b.respira()
	await _build_coso_exterior(root)
	await _b.respira()
	_build_adoberias(root)
	await _b.respira()
	_build_ruined_walls(root)
	await _b.respira()
	_build_street_props(root)
	await _b.respira()


# ============================================================================
#  Hospital de la Caridad (façana oest, porta cap a l'interior)
# ============================================================================

func _build_hospital(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "HospitalDeLaCaridad"
	root.add_child(node)
	var wood: Material = _b.mat("wood_dark")
	var mesh = MESH.new(node, "Facana", MATERIALS.pieces())
	PALACES.hospital(mesh, HOSPITAL_CENTER, HOSPITAL_SIZE)
	mesh.commit()
	_b.add_collision_box(node, HOSPITAL_SIZE,
		HOSPITAL_CENTER + Vector3(0.0, HOSPITAL_SIZE.y * 0.5, 0.0), 0.0, "ColisioHospital")
	var fac: Node3D = _b.facade(node, Vector3(HOSPITAL_FACADE_X, 0.0, HOSPITAL_CENTER.z), -90.0, "FacanaHospital")
	_b.add_sign("HOSPITAL DE LA CARIDAD", Vector3(0.0, 5.92, 0.12), 0.0, 24, Color(0.92, 0.84, 0.64), fac)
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
	var mesh = MESH.new(node, "Coso", MATERIALS.pieces())
	COSO.build(mesh, COSO_CENTER, COSO_RADIUS)
	await _b.respira()
	mesh.commit()
	await _b.respira()
	_b.add_cylinder_collision(node, Vector3(COSO_CENTER.x, 0.0, COSO_CENTER.z),
		COSO_RADIUS - 0.3, 8.2, "ColisioCosoExterior")
	# Façana sud del portal (local +Z = sud).
	var z_front := COSO_CENTER.z + COSO_RADIUS
	var fac: Node3D = _b.facade(node, Vector3(COSO_CENTER.x, 0.0, z_front + COSO.PORCH_OUT), 0.0, "FacanaCoso")
	_b.add_sign("PLAZA DE TOROS", Vector3(0.0, 7.45, 0.04), 0.0, 22, Color(0.92, 0.82, 0.6), fac)
	# Banderoles vermelles i ocres (teles PBR) a banda i banda.
	for sx: float in [-3.55, 3.55]:
		var mat: Material = _b.mat("red") if sx < 0.0 else _b.mat("ochre")
		_b.add_mesh_box(Vector3(0.7, 2.1, 0.05), Vector3(sx * 0.86, 4.6, 0.16), mat,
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
	door.panel_material = _b.mat("red")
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
#  Barrio de las Adoberías i casa de la curtidora
# ============================================================================

func _build_adoberias(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "Adoberias"
	root.add_child(node)
	var stone_dark: Material = _b.mat("limestone_dark")
	var plaster: Material = _b.mat("plaster_ochre")
	var wood: Material = _b.mat("wood_dark")
	var leather: Material = PBR_LIBRARY.make(&"leather")
	leather.albedo_color = Color(0.36, 0.2, 0.12)
	# --- Casa de la curtidora, oberta per l'est ---
	var sh := Node3D.new()
	sh.name = "CasaDeLaCurtidora"
	node.add_child(sh)
	var sx := TANNERY_POS.x
	var sz := TANNERY_POS.z
	var hw := TANNERY_W * 0.5
	var hd := TANNERY_D * 0.5
	var th := 0.45
	var wall_h := TANNERY_H
	# Paret del darrere (oest), laterals (nord/sud), fronts i llinda.
	_b.add_mesh_box(Vector3(th, wall_h, TANNERY_D),
		Vector3(sx - hw + th * 0.5, wall_h * 0.5, sz), plaster, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(TANNERY_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz - hd + th * 0.5), plaster, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(TANNERY_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz + hd - th * 0.5), plaster, Vector3.ZERO, sh)
	var front_x := sx + hw - th * 0.5
	var door_w := 2.4
	var side_w := (TANNERY_D - door_w) * 0.5
	_b.add_mesh_box(Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz - hd + side_w * 0.5), plaster, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz + hd - side_w * 0.5), plaster, Vector3.ZERO, sh)
	_b.add_mesh_box(Vector3(th, 1.15, door_w),
		Vector3(front_x, wall_h - 0.575, sz), plaster, Vector3.ZERO, sh)
	# Col·lisions: parets i llinda (el pas queda obert).
	_b.add_collision_box(sh, Vector3(th, wall_h, TANNERY_D),
		Vector3(sx - hw + th * 0.5, wall_h * 0.5, sz), 0.0, "ColisioCasaCurtidoraOest")
	_b.add_collision_box(sh, Vector3(TANNERY_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz - hd + th * 0.5), 0.0, "ColisioCasaCurtidoraNord")
	_b.add_collision_box(sh, Vector3(TANNERY_W - th * 2.0, wall_h, th),
		Vector3(sx, wall_h * 0.5, sz + hd - th * 0.5), 0.0, "ColisioCasaCurtidoraSud")
	_b.add_collision_box(sh, Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz - hd + side_w * 0.5), 0.0, "ColisioCasaCurtidoraFrontA")
	_b.add_collision_box(sh, Vector3(th, wall_h, side_w - 0.06),
		Vector3(front_x, wall_h * 0.5, sz + hd - side_w * 0.5), 0.0, "ColisioCasaCurtidoraFrontB")
	_b.add_collision_box(sh, Vector3(th, 1.15, door_w),
		Vector3(front_x, wall_h - 0.575, sz), 0.0, "ColisioCasaCurtidoraLlinda")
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
	var mesh = MESH.new(node, "Obra", MATERIALS.pieces())
	STONE.tile_roof(mesh, Vector2(sx - hw, sz - hd), Vector2(sx + hw, sz + hd), wall_h + 0.02, 1.15, 0.45)
	# --- Bassals de tenyir (adoberies) ---
	var vats := [[-27.5, 15.5], [-29.8, 18.2], [-26.8, 20.4]]
	for i in range(vats.size()):
		var vx := float(vats[i][0])
		var vz := float(vats[i][1])
		# Vas de maó amb la vora de pedra i el tint assecat al fons.
		STONE.lathe(mesh, &"obra", Vector3(vx, 0.0, vz), [[1.40, -0.05], [1.36, 0.74]], VAT_BRICK, 20)
		STONE.lathe(mesh, &"obra", Vector3(vx, 0.0, vz), [[1.34, 0.72], [1.46, 0.76], [1.46, 0.90], [1.12, 0.93], [1.08, 0.40]], STONE_COLOR, 20)
		STONE.lathe(mesh, &"xapa", Vector3(vx, 0.0, vz), [[1.10, 0.62], [0.5, 0.60], [0.004, 0.60]], DYES[i], 20)
		_b.add_cylinder_collision(node, Vector3(vx, 0.0, vz), 1.4, 0.95,
			"ColisioBassaAdoberia")
	# --- Estenedors de pells ---
	for spec in [[-31.0, 13.5, 20.0], [-25.6, 25.0, -35.0],
			[-25.8, 31.0, 10.0], [-30.0, 23.2, -10.0]]:
		_build_rack(node, Vector3(float(spec[0]), 0.0, float(spec[1])), float(spec[2]),
			wood, leather)
	# --- Murs i restes de les adoberies ---
	_ruin(node, mesh, Vector3(-41.5, 0.0, 9.5), Vector3(-33.5, 0.0, 9.5), 3.2, 0.35, &"mitgera", PLASTER_COLOR)
	_ruin(node, mesh, Vector3(-31.0, 0.0, 33.0), Vector3(-25.0, 0.0, 34.0), 2.6, 0.35, &"carreu", STONE_COLOR)
	_ruin(node, mesh, Vector3(-22.8, 0.0, 11.0), Vector3(-22.8, 0.0, 18.0), 2.4, 0.32, &"mitgera", PLASTER_COLOR)
	mesh.commit()
	_b.raso("crate", Vector3(-24.6, 0.0, 13.2), 12.0, 0.95, true, "CaixaAdoberia", node)
	_b.raso("barrel", Vector3(-25.1, 0.0, 14.1), 0.0, 1.0, true, "BarrilAdoberia", node)
	_b.raso("rubble", Vector3(-34.2, 0.0, 35.6), 25.0, 0.95, false, "RunaAdoberia", node)
	_b.raso("dumpster", Vector3(-21.4, 0.0, 25.2), 90.0, 1.0, true, "ContenidorAdoberia", node)
	_b.platja("scav_tent", Vector3(-39.2, 0.0, 31.0), 35.0, 0.95, true, "TendaAdoberia", node)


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
#  Murs en ruïnes
# ============================================================================

func _build_ruined_walls(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "PerimetreCasco"
	root.add_child(node)
	# Murs en ruïnes per tancar els solars buits entre edificis.
	var mesh = MESH.new(node, "Murs", MATERIALS.pieces())
	_ruin(node, mesh, Vector3(-44.0, 0.0, -37.0), Vector3(-21.6, 0.0, -37.0), 3.4, 0.5, &"carreu", STONE_COLOR)
	_ruin(node, mesh, Vector3(14.1, 0.0, -37.3), Vector3(16.0, 0.0, -15.0), 3.0, 0.5, &"carreu", STONE_COLOR)
	mesh.commit()


## Mur trencat amb la seva col·lisió.
func _ruin(node: Node3D, mesh, a: Vector3, b: Vector3, height: float, thick: float, style: StringName, color: Color) -> void:
	STONE.ruin(mesh, a, b, height, thick, style, color, _rng)
	var dir := b - a
	_b.add_collision_box(node, Vector3(dir.length(), height, thick), (a + b) * 0.5 + Vector3.UP * height * 0.5, atan2(-dir.z, dir.x), "ColisioMurTrencat")


# ============================================================================
#  Mobiliari urbà, fanals i brossa
# ============================================================================

func _build_street_props(root: Node3D) -> void:
	var node := Node3D.new()
	node.name = "MobiliariCasco"
	root.add_child(node)
	var stone_dark: Material = _b.mat("limestone_dark")
	# Bancs i brossa saquejable. Els fanals i els arbres són a `caos_casco_street.gd`.
	for spec in [[-5.5, 14.6, 90.0], [5.5, 14.6, -90.0], [-9.6, 1.2, 0.0],
			[9.6, 1.2, 180.0], [16.6, 1.0, -90.0]]:
		_b.raso("bench", Vector3(float(spec[0]), 0.0, float(spec[1])), float(spec[2]), 1.0,
			true, "BancCasco", node)
	_b.raso("trash_bin", Vector3(2.8, 0.0, 28.6), 0.0, 1.0, false, "PapereraCasco", node)
	_b.raso("trash_bag", Vector3(-2.7, 0.0, 29.4), 30.0, 1.0, false, "BossesCasco", node)
	_b.raso("trash_bin", Vector3(-14.2, 0.0, 5.2), 0.0, 1.0, false, "PapereraPlaçaCasco", node)
	_b.raso("trash_bag", Vector3(14.8, 0.0, 5.2), -20.0, 1.0, false, "BossesPlaçaCasco", node)
	_b.raso("crate", Vector3(18.7, 0.0, 15.8), 15.0, 0.95, true, "CaixaCasco", node)
	_b.raso("barrel", Vector3(17.4, 0.0, 16.1), 0.0, 1.0, true, "BarrilCasco", node)
	_b.raso("rubble", Vector3(-28.0, 0.0, 38.0), 30.0, 1.0, false, "RunaCarrerCasco", node)
	_b.raso("rubble", Vector3(10.5, 0.0, -17.6), -15.0, 1.05, false, "RunaAtriumCasco", node)
	_b.raso("rubble", Vector3(-4.5, 0.0, -21.0), 45.0, 0.9, false, "RunaCatedralCasco", node)
	# Fites de pedra baixes a la plaça.
	for spec in [[-13.6, 15.6], [13.6, 15.6], [-17.0, -9.5], [17.0, -9.5]]:
		var p := Vector3(float(spec[0]), 0.0, float(spec[1]))
		_b.add_mesh_box(Vector3(0.7, 1.1, 0.7), p + Vector3(0.0, 0.55, 0.0), stone_dark,
			Vector3.ZERO, node)
		_b.add_mesh_box(Vector3(0.9, 0.18, 0.9), p + Vector3(0.0, 1.18, 0.0),
			_b.mat("limestone"), Vector3.ZERO, node)
		_b.add_collision_box(node, Vector3(0.8, 1.3, 0.8), p + Vector3(0.0, 0.65, 0.0),
			0.0, "ColisioFitaPlaça")
