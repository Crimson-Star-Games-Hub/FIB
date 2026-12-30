class_name BunkerProps
extends RefCounted
## Equipament, decoració i il·luminació del búnker amb els assets hero de
## Blender (`BrutalistAssets.spawn_bunker`). Manté les mateixes zones de joc:
## túnel, vestíbul, passadís, sala de control, magatzem i sala de generadors.

const ASSETS := preload("res://scripts/brutalist_assets.gd")
const LOOT_CONTAINER := preload("res://scripts/loot_container.gd")
const FLOOR_H := 3.4

var _world: Node3D
var _shell: BunkerShell
var _flicker_lights: Array
var _flicker_base: Array
var _alarm_lights: Array
var _alarm_base: Array
var inhibitor_machine: Node3D = null
var inhibitor_lights: Array = []


func _init(world: Node3D, shell: BunkerShell, flicker_lights: Array,
		flicker_base: Array, alarm_lights: Array, alarm_base: Array) -> void:
	_world = world
	_shell = shell
	_flicker_lights = flicker_lights
	_flicker_base = flicker_base
	_alarm_lights = alarm_lights
	_alarm_base = alarm_base


func _hero(parent: Node3D, asset: String, pos: Vector3, yaw_deg := 0.0,
		scale_f := 1.0, collide := false) -> Node3D:
	return ASSETS.spawn_bunker(parent, asset, pos, yaw_deg, scale_f, collide)


func _light(parent: Node3D, pos: Vector3, color: Color, energy: float,
		light_range: float, flicker := false) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	parent.add_child(light)
	if flicker:
		_flicker_lights.append(light)
		_flicker_base.append(energy)
	return light


func _alarm_light(parent: Node3D, pos: Vector3, energy := 1.1, light_range := 6.0) -> OmniLight3D:
	var light := _light(parent, pos, Color(1.0, 0.13, 0.08), energy, light_range, false)
	_alarm_lights.append(light)
	_alarm_base.append(energy)
	return light


func _ceiling_lamp(parent: Node3D, pos: Vector3, color: Color, energy: float,
		light_range := 10.0, flicker := false) -> void:
	_hero(parent, "ceiling_lamp", pos, 0.0)
	_light(parent, pos + Vector3(0, -0.36, 0), color, energy, light_range, flicker)


func _emergency(parent: Node3D, pos: Vector3, yaw_deg: float) -> void:
	_hero(parent, "emergency_light", pos, yaw_deg, 1.0, false)


func _sign(text: String, pos: Vector3, yaw_deg: float, width: float,
		font_size := 24, h_scale := 1.0) -> void:
	var root := Node3D.new()
	root.name = "Retol_" + text.to_pascal_case().replace(" ", "")
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	_world.add_child(root)
	var plate := ASSETS.spawn_bunker(root, "sign_plate", Vector3.ZERO, 0.0, 1.0, false)
	if plate != null:
		plate.scale = Vector3(width / 1.06, h_scale, 1.0)
	var face_size := Vector2(maxf(0.3, width - 0.10), maxf(0.16, width - 0.10) /
		maxf(0.2, SignLibrary.aspect_for(text, "bunker")))
	if SignLibrary.make_face(root, text, face_size, Vector3(0.0, 0.0, 0.118), "bunker",
			{"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = font_size
	var approx_w := maxf(0.4, float(text.length()) * 0.55 * float(font_size))
	label.pixel_size = (width - 0.22) / approx_w
	label.modulate = Color(0.86, 0.88, 0.72)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 4
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0, 0, 0.115)
	root.add_child(label)


# ============================================================================
#  Túnel de ventilació
# ============================================================================

func build_tunnel_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesTunel"
	_world.add_child(root)
	# Conducte penjat al sostre i ventiladors axials a les parets.
	_hero(root, "vent_duct", Vector3(0, 2.93, 11.45), 90.0, 1.0, false)
	_hero(root, "vent_fan", Vector3(-1.999, 2.45, 12.3), 90.0, 1.0, false)
	_hero(root, "vent_fan", Vector3(1.999, 2.45, 9.35), -90.0, 1.0, false)
	_hero(root, "wall_pipe", Vector3(1.999, 2.55, 12.65), -90.0, 1.0, false)
	_hero(root, "power_box", Vector3(1.966, 1.85, 15.2), -90.0, 1.0, false)
	_emergency(root, Vector3(-1.999, 3.0, 9.7), 90.0)
	_light(root, Vector3(-1.55, 2.85, 9.7), Color(1.0, 0.62, 0.28), 0.55, 4.5, true)
	# Marc metàl·lic de la porta del clavegueram i fons fosc.
	_shell.mesh_box(Vector3(2.0, 2.6, 0.10), Vector3(0, 1.3, 16.34),
		_shell.dark_mat, Vector3.ZERO, root)
	for sx in [-0.98, 0.98]:
		_shell.mesh_box(Vector3(0.14, 2.62, 0.26), Vector3(sx, 1.31, 15.87),
			_shell.steel_dark_mat, Vector3.ZERO, root)
		for i in range(6):
			_shell.mesh_box(Vector3(0.10, 0.20, 0.016), Vector3(sx, 0.35 + float(i) * 0.30, 15.732),
				_shell.hazard_yellow_mat if i % 2 == 0 else _shell.hazard_black_mat,
				Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.10, 0.14, 0.26), Vector3(0, 2.67, 15.87),
		_shell.steel_dark_mat, Vector3.ZERO, root)
	# Llums de sostre verdoses del túnel.
	_ceiling_lamp(root, Vector3(0, FLOOR_H, 9.85), Color(0.55, 1.0, 0.62), 1.15, 7.5)
	_ceiling_lamp(root, Vector3(0, FLOOR_H, 14.3), Color(0.68, 0.92, 0.72), 1.1, 7.5, true)


# ============================================================================
#  Vestíbul de seguretat
# ============================================================================

func build_lobby_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesVestibul"
	_world.add_child(root)
	# Taulell de seguretat, cadira del guàrdia i armariets.
	_hero(root, "security_desk", Vector3(-4.35, 0.0, 5.45), 0.0, 1.0, true)
	_hero(root, "operator_chair", Vector3(-4.35, 0.0, 4.3), 0.0, 1.0, true)
	for i in range(4):
		_hero(root, "locker", Vector3(-6.45 + float(i) * 0.60, 0.0, 7.68), 180.0, 1.0, true)
	for lx in [5.65, 6.25]:
		_hero(root, "locker", Vector3(float(lx), 0.0, 7.68), 180.0, 1.0, true)
	# Armer a la paret oest, bancs a la paret sud.
	_hero(root, "weapon_rack", Vector3(-7.72, 0.0, 4.6), 90.0, 1.0, true)
	_hero(root, "bench", Vector3(-6.2, 0.0, -5.70), 0.0, 1.0, true)
	_hero(root, "bench", Vector3(6.2, 0.0, -5.70), 0.0, 1.0, true)
	# Caixa de subministrament i ràdio de comunicacions al racó sud-est.
	_hero(root, "supply_crate", Vector3(7.05, 0.0, -4.78), 0.0, 1.0, true)
	_hero(root, "radio", Vector3(7.05, 0.565, -4.78), 0.0, 1.0, false)
	# Equips de paret.
	_hero(root, "power_box", Vector3(-7.966, 1.65, -4.0), 90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(-7.999, 3.15, 4.9), 90.0, 1.0, false)
	_hero(root, "wall_pipe", Vector3(7.999, 2.55, 5.0), -90.0, 1.0, false)
	_hero(root, "cable_tray", Vector3(7.999, 3.18, 5.0), -90.0, 1.0, false)
	_emergency(root, Vector3(-7.999, 3.0, 6.85), 90.0)
	_light(root, Vector3(-7.55, 2.85, 6.85), Color(1.0, 0.62, 0.28), 0.6, 4.5, true)
	# Llums d'emergència vermelles sobre les obertures (s'apaguen en activar l'Inhibidor).
	_emergency(root, Vector3(0.0, 3.08, 7.998), 180.0)
	_alarm_light(root, Vector3(0.0, 2.76, 7.4), 1.05, 5.5)
	_emergency(root, Vector3(0.0, 3.08, -5.998), 0.0)
	# Llums de sostre entre les bigues.
	var heights := [
		[-5.2, 5.8, false], [5.2, 5.8, false], [-5.2, -4.7, false],
		[5.2, -4.7, false], [-2.0, 0.9, true], [2.0, 0.9, false],
	]
	for entry in heights:
		_ceiling_lamp(root, Vector3(float(entry[0]), FLOOR_H, float(entry[1])),
			Color(1.0, 0.72, 0.40), 1.5, 9.5, bool(entry[2]))


# ============================================================================
#  Passadís de control
# ============================================================================

func build_corridor_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesPassadis"
	_world.add_child(root)
	_hero(root, "power_box", Vector3(3.966, 1.65, -9.9), -90.0, 1.0, false)
	_emergency(root, Vector3(0.0, 3.08, -12.0), 0.0)
	_light(root, Vector3(0.0, 2.85, -11.55), Color(1.0, 0.55, 0.25), 0.45, 4.0, false)
	_ceiling_lamp(root, Vector3(0.0, FLOOR_H, -8.15), Color(1.0, 0.68, 0.36), 1.35, 8.5)
	_ceiling_lamp(root, Vector3(0.0, FLOOR_H, -9.8), Color(1.0, 0.68, 0.36), 1.35, 8.5, true)


# ============================================================================
#  Sala de control i Inhibidor
# ============================================================================

func build_control_room_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesSalaControl"
	_world.add_child(root)
	# Màquina de l'Inhibidor (asset hero principal).
	inhibitor_machine = _hero(root, "inhibitor", Vector3(0.0, 0.0, -25.4), 0.0, 1.0, true)
	if inhibitor_machine != null:
		inhibitor_machine.set_meta(StaticBatcher.KEEP_META, true)
	# Quatre consoles d'operador i cadires.
	_hero(root, "console", Vector3(-10.5, 0.0, -15.0), 0.0, 1.0, true)
	_hero(root, "console", Vector3(10.5, 0.0, -15.0), 0.0, 1.0, true)
	_hero(root, "console", Vector3(-9.0, 0.0, -22.0), 90.0, 1.0, true)
	_hero(root, "console", Vector3(9.0, 0.0, -22.0), -90.0, 1.0, true)
	_hero(root, "operator_chair", Vector3(-10.5, 0.0, -13.75), 180.0, 1.0, true)
	_hero(root, "operator_chair", Vector3(10.5, 0.0, -13.75), 180.0, 1.0, true)
	_hero(root, "operator_chair", Vector3(-7.7, 0.0, -22.0), -90.0, 1.0, true)
	_hero(root, "operator_chair", Vector3(7.7, 0.0, -22.0), 90.0, 1.0, true)
	# Racks de servidors contra la paret sud.
	for sx in [-12.0, -11.25, -10.5, 10.5, 11.25, 12.0]:
		_hero(root, "server_rack", Vector3(float(sx), 0.0, -27.535), 0.0, 1.0, true)
	# Tauler d'estat a la paret nord, quadre elèctric a la paret est.
	_hero(root, "status_board", Vector3(-8.8, 2.05, -12.4), 180.0, 1.0, false)
	_hero(root, "power_box", Vector3(13.966, 1.55, -16.5), -90.0, 1.0, false)
	# Runa en un racó i llum d'alarma vermella.
	_hero(root, "rubble", Vector3(13.25, 0.0, -27.05), 35.0, 0.55, true)
	_emergency(root, Vector3(-5.5, 3.08, -27.998), 0.0)
	_alarm_light(root, Vector3(-5.5, 2.8, -27.3), 1.15, 6.5)
	# Llums fredes de sostre entre les bigues.
	var lamps := [
		[-8.8, -16.4, false], [8.8, -16.4, false], [0.0, -16.4, false],
		[-5.05, -22.0, false], [5.05, -22.0, false], [0.0, -23.0, false],
	]
	for entry in lamps:
		_ceiling_lamp(root, Vector3(float(entry[0]), FLOOR_H, float(entry[1])),
			Color(0.82, 0.90, 1.0), 1.85, 11.5, bool(entry[2]))
	# Llums de la màquina (vermelles fins que s'activa l'Inhibidor).
	var mpos := Vector3(0.0, 0.0, -25.4)
	for sx in [-1.65, 1.65]:
		var l := _light(root, mpos + Vector3(float(sx), 2.05, 1.55),
			Color(1.0, 0.14, 0.08), 1.25, 6.0, false)
		inhibitor_lights.append(l)


# ============================================================================
#  Magatzem
# ============================================================================

func build_storage_room_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesMagatzem"
	_world.add_child(root)
	# Tres prestatgeries a la paret oest i dues a la paret nord.
	for z in [-4.25, 0.0, 4.25]:
		_hero(root, "storage_rack", Vector3(-17.66, 0.0, float(z)), 90.0, 1.0, true)
	for rx in [-16.9, -13.15]:
		_hero(root, "storage_rack", Vector3(float(rx), 0.0, -5.66), 0.0, 1.0, true)
	# Caixes de subministrament, caixes de munició i ràdio de sobretaula.
	_hero(root, "supply_crate", Vector3(-16.5, 0.0, 5.40), 0.0, 1.0, true)
	_hero(root, "ammo_crate", Vector3(-16.55, 0.56, 5.42), -12.0, 1.0, false)
	_hero(root, "supply_crate", Vector3(-12.6, 0.0, 5.42), 0.0, 1.0, true)
	_hero(root, "radio", Vector3(-12.6, 0.565, 5.42), 180.0, 1.0, false)
	_hero(root, "supply_crate", Vector3(-9.55, 0.0, 4.85), 10.0, 1.0, true)
	_hero(root, "ammo_crate", Vector3(-15.1, 0.0, 5.45), 15.0, 1.0, true)
	_hero(root, "ammo_crate", Vector3(-9.15, 0.0, 3.55), 35.0, 1.0, true)
	# Barrils i quadre elèctric.
	_hero(root, "fuel_barrel", Vector3(-9.3, 0.0, -5.15), 20.0, 1.0, true)
	_hero(root, "fuel_barrel", Vector3(-10.0, 0.0, -5.3), -40.0, 1.0, true)
	_hero(root, "power_box", Vector3(-8.434, 1.65, -4.0), -90.0, 1.0, false)
	_emergency(root, Vector3(-8.4, 3.0, 4.0), -90.0)
	_light(root, Vector3(-7.95, 2.85, 4.0), Color(1.0, 0.62, 0.28), 0.55, 4.5, false)
	# Tres llums càlides de sostre.
	for z in [-4.5, 1.5, 4.5]:
		_ceiling_lamp(root, Vector3(-13.2, FLOOR_H, float(z)),
			Color(1.0, 0.72, 0.40), 1.65, 9.5, z < 0.0)


# ============================================================================
#  Sala de generadors
# ============================================================================

func build_generator_room_dressing() -> void:
	var root := Node3D.new()
	root.name = "ObjectesGeneradors"
	_world.add_child(root)
	# Dos grups electrògens sobre bancada.
	_hero(root, "generator", Vector3(12.0, 0.0, -3.1), 0.0, 1.0, true)
	_hero(root, "generator", Vector3(12.0, 0.0, 0.5), 0.0, 1.0, true)
	# Dipòsit horitzontal, barrils, escala i runa.
	_hero(root, "fuel_tank", Vector3(17.31, 0.0, 3.8), -90.0, 1.0, true)
	_hero(root, "fuel_barrel", Vector3(16.5, 0.0, -5.2), 10.0, 1.0, true)
	_hero(root, "fuel_barrel", Vector3(17.2, 0.0, -4.9), -30.0, 1.0, true)
	_hero(root, "fuel_barrel", Vector3(16.7, 0.0, -4.4), 55.0, 1.0, true)
	_hero(root, "ladder", Vector3(17.68, 0.0, 0.6), -90.0, 1.0, false)
	_hero(root, "rubble", Vector3(9.6, 0.0, 5.05), 30.0, 0.65, true)
	_hero(root, "power_box", Vector3(13.0, 1.65, -5.966), 0.0, 1.0, false)
	_emergency(root, Vector3(13.0, 3.0, 5.999), 180.0)
	_light(root, Vector3(13.0, 2.82, 5.5), Color(1.0, 0.55, 0.25), 0.6, 4.5, true)
	for z in [-4.6, 1.5, 4.6]:
		_ceiling_lamp(root, Vector3(13.2, FLOOR_H, float(z)),
			Color(1.0, 0.64, 0.34), 1.65, 9.5, z < 0.0)


# ============================================================================
#  Botí d'exploració del búnker
# ============================================================================

## Contenidors saquejables sobre les caixes i els armaris existents. El búnker
## alterna exploració i combat: el vestíbul i les sales laterals amaguen
## subministraments bàsics i una mica de munició abans dels gossos rabiosos.
func build_loot() -> void:
	var root := Node3D.new()
	root.name = "BotiBunker"
	_world.add_child(root)
	# Caixa de subministrament del vestíbul (sota la ràdio).
	_make_loot(root, LOOT_CONTAINER.Kind.CAIXA, Vector3(7.05, 0.0, -4.78), 0.0,
		"bunker_vestibul_caixa", ItemDB.basic_loot_pool(), 0.25)
	# Magatzem: dues caixes de subministrament i una caixa de munició.
	_make_loot(root, LOOT_CONTAINER.Kind.CAIXA, Vector3(-16.5, 0.0, 5.40), 0.0,
		"bunker_magatzem_caixa_1", ItemDB.loot_pool(), 0.2)
	_make_loot(root, LOOT_CONTAINER.Kind.CAIXA, Vector3(-12.6, 0.0, 5.42), 0.0,
		"bunker_magatzem_caixa_2", ItemDB.basic_loot_pool(), 0.25)
	_make_loot(root, LOOT_CONTAINER.Kind.CAIXA, Vector3(-15.1, 0.0, 5.45), 0.0,
		"bunker_magatzem_municio", [], 0.0,
		[{"id": &"municio_plom", "count": 12}, {"id": &"municio_escopeta", "count": 6}])


func _make_loot(parent: Node3D, kind: int, pos: Vector3, yaw_deg: float,
		persistent_id: String, table: Array, empty_chance: float,
		initial_entries: Array = []) -> void:
	# Reutilitza el LootContainer invisible que el catàleg ha adjuntat a la
	# caixa o armari de Blender corresponent.
	LootPropCatalog.configure_for_prop(null, parent, kind,
		pos, yaw_deg, table, initial_entries, empty_chance, 1, 2, 1, 2,
		StringName(persistent_id))


# ============================================================================
#  Rètols de parets i obertures
# ============================================================================

func build_signs() -> void:
	# Vestíbul: sobre l'armariet de la paret nord, i sobre les obertures laterals.
	_sign("ZONA DE SEGURIDAD", Vector3(-5.0, 2.55, 8.0), 180.0, 2.2, 24, 1.0)
	_sign("ALMACÉN", Vector3(-8.0, 3.12, 0.0), 90.0, 1.65, 25, 0.78)
	_sign("GENERADORES", Vector3(8.0, 3.12, 0.0), -90.0, 1.85, 25, 0.78)
	# Sala de control: a la cara interior de la llinda del passadís.
	_sign("SALA DE CONTROL", Vector3(0.0, 3.15, -12.4), 180.0, 2.2, 24, 0.84)
