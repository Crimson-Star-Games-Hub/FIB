class_name RasoDailyLife
extends Node3D
## Vida diària d'El Raso: horaris, llums que s'encenen al capvespre, finestres
## enceses a les cases habitades, fum de xemeneia als àpats, el rellotge de
## l'ajuntament i la campana de l'església.
##
## És un node amb script penjat de `raso_world.gd` abans de construir el món:
## tot el que crea (finestres, fum, agulles del rellotge, so de campana) queda
## sota seu i `StaticBatcher` no ho fusiona. Les cases i els llums s'hi
## registren des de `raso_world.gd` mentre es construeixen.

const CommunityScript := preload("res://scripts/raso_community.gd")
const HouseRegistryScript := preload("res://scripts/house_registry.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")

## Hores del dia (0..24) en què surt fum de les xemeneies (esmorzar i sopar).
const SMOKE_HOURS: Array = [[6.0, 9.0], [18.0, 22.0]]
## Hores en què la campana de l'església toca (inici de pregària i migdia).
const BELL_HOURS: Array[int] = [9, 12, 18]
## Tocs de campana per cada hora de `BELL_HOURS`.
const BELL_TOLLS := 3
## Separació entre tocs (segons reals).
const BELL_TOLL_INTERVAL := 2.3

## Finestra: factor de nit a partir del qual es considera encesa.
const WINDOW_NIGHT_THRESHOLD := 0.4
## Fanals: el factor de nit es remapeja entre aquests valors per encendre's
## suaument durant el crepuscle.
const LAMP_NIGHT_MIN := 0.08
const LAMP_NIGHT_MAX := 0.75

## Geometria del rellotge dins del GLB `RB_TownHall` (coordenades Godot locals
## de l'edifici, extretes de `build_raso_assets.py`). El disc nou tapa les
## agulles fixes de les 3:00 del model i les agulles vives hi passen al davant.
const CLOCK_FACE_LOCAL := Vector3(0.0, 14.45, 10.39)
const CLOCK_FACE_RADIUS := 0.88
const CLOCK_TICKS_RADIUS := 0.75
const CLOCK_HAND_Z := 0.045
const CLOCK_HOUR_LENGTH := 0.46
const CLOCK_MINUTE_LENGTH := 0.68

## Posició de la campana dins del GLB `RB_Church` (coordenades Godot locals).
const BELL_LOCAL := Vector3(-6.0, 17.4, 7.4)

## Finestres de la façana (carrers) dels blocs `RB_HouseBlock*`: posició local
## (x, y, z), amplada i alçada. `z` queda per davant del vidre del GLB i per
## darrere dels mainells d'acer, de manera que la llum no trepitja cap cara.
const WINDOW_Z := 5.052
const WINDOWS_1F: Array = [
	[-3.4, 1.85, 1.05, 1.16],
	[3.4, 1.85, 1.05, 1.16],
]
const WINDOWS_2F: Array = [
	[-2.95, 1.85, 1.16, 1.18],
	[2.95, 1.85, 1.16, 1.18],
	[1.35, 5.55, 1.32, 1.14],
	[3.8, 5.55, 0.68, 1.14],
]
## Punt d'emmisió del fum sobre la xemeneia/xemeneia de ventilació del GLB.
const CHIMNEY_1F := Vector3(-2.7, 4.95, -2.7)
const CHIMNEY_2F := Vector3(-2.8, 9.5, -2.6)

const BELL_SAMPLE_RATE := 16000
const BELL_DURATION := 2.2
const BELL_FUNDAMENTAL := 245.0

var _lights: Array[Dictionary] = []
var _houses: Array[Dictionary] = []
var _market_stalls: Array[Dictionary] = []
var _market_open := true
var _rng := RandomNumberGenerator.new()

var _clock_root: Node3D
var _hour_pivot: Node3D
var _minute_pivot: Node3D
var _bell_player: AudioStreamPlayer3D
var _bell_tolls_left := 0
var _bell_toll_timer := 0.0
var _last_chime_key := ""

var _night_factor := 0.0
var _hour := 12.0
var _time := 0.0
var _soft_tex: GradientTexture2D

static var _bell_stream_cache: AudioStreamWAV


func _ready() -> void:
	_rng.seed = 20261222
	_soft_tex = _make_soft_texture()
	var clock := _clock()
	if clock != null and clock.has_signal("hour_changed"):
		if not clock.is_connected("hour_changed", Callable(self, "_on_hour_changed")):
			clock.hour_changed.connect(_on_hour_changed)
	_refresh_source_state()
	_apply_all()
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	_refresh_source_state()
	_apply_all()
	_update_bell(delta)


## Font única de l'estat temporal: l'autoload `DayNight` (o valors de reserva
## si no hi és, com en algunes proves).
func _refresh_source_state() -> void:
	var clock := _clock()
	if clock == null:
		return
	_hour = float(clock.get("time_of_day"))
	_night_factor = float(clock.call("night_factor"))


func _clock() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("DayNight")


# ============================================================================
#  Registre de llums
# ============================================================================

## Registra un llum exterior perquè el controli la vida diària.
## `night_only`: només s'encén de nit (fanals, porxos, rètols).
## `flicker`: aplica el parpelleig suau de corrent intermitent d'El Raso.
func register_light(light: Light3D, base_energy: float, flicker := true,
		night_only := true) -> void:
	if light == null:
		return
	_lights.append({
		"light": light,
		"base": base_energy,
		"flicker": flicker,
		"night_only": night_only,
		"phase": float(_lights.size()) * 1.3,
		"speed": 2.0 + float(_lights.size() % 3),
	})


## Factor d'encesa dels fanals segons el factor de nit (0 dia, 1 nit).
static func lamp_night_level(night_factor_value: float) -> float:
	return smoothstep(LAMP_NIGHT_MIN, LAMP_NIGHT_MAX, clampf(night_factor_value, 0.0, 1.0))


func light_count() -> int:
	return _lights.size()


# ============================================================================
#  Cases: finestres enceses i fum
# ============================================================================

## Registra una casa ocupada perquè de nit s'encenguin les finestres i als
## àpats surti fum. `resident_key`: id de `HouseRegistry` (casa amb propietari)
## o `generic:<clau>` (casa d'un habitant genèric). Les cases buides o en ruïna
## no es registren.
func register_house(center: Vector3, yaw: float, floors: int,
		resident_key: StringName, layout := {}) -> void:
	if resident_key == &"":
		return
	var root := Node3D.new()
	root.name = "Casa_" + String(resident_key).replace(":", "_")
	root.position = center
	root.rotation.y = yaw
	add_child(root)

	var windows_spec: Array = layout.get("windows", WINDOWS_2F if floors >= 2 else WINDOWS_1F)
	var mat := StandardMaterial3D.new()
	mat.resource_name = "MAT_RasoWindowGlow"
	mat.albedo_color = Color(0.22, 0.15, 0.07, 1.0)
	mat.roughness = 0.4
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.66, 0.32)
	mat.emission_energy_multiplier = 1.35
	var windows: Array[MeshInstance3D] = []
	for spec in windows_spec:
		var quad := QuadMesh.new()
		quad.size = Vector2(float(spec[2]), float(spec[3]))
		quad.material = mat
		var mi := MeshInstance3D.new()
		mi.name = "FinestraEncesa"
		mi.mesh = quad
		mi.position = Vector3(float(spec[0]), float(spec[1]),
			float(spec[4]) if spec.size() > 4 else WINDOW_Z)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		root.add_child(mi)
		windows.append(mi)

	var smoke := _make_chimney_smoke()
	smoke.position = layout.get("smoke", CHIMNEY_2F if floors >= 2 else CHIMNEY_1F)
	root.add_child(smoke)

	_houses.append({
		"resident": resident_key,
		"windows": windows,
		"window_mat": mat,
		"smoke": smoke,
		"glow": _rng.randf_range(1.12, 1.62),
	})


func _make_soft_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.42, 0.78, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0),
	])
	var tex := GradientTexture2D.new()
	tex.width = 48
	tex.height = 48
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = g
	return tex


func _curve_tex(points: Array) -> CurveTexture:
	var curve := Curve.new()
	for p in points:
		curve.add_point(Vector2(float(p[0]), float(p[1])))
	var tex := CurveTexture.new()
	tex.width = 32
	tex.curve = curve
	return tex


func _gradient_tex(stops: Array) -> GradientTexture1D:
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for stop in stops:
		offs.append(float(stop[0]))
		cols.append(stop[1] as Color)
	g.offsets = offs
	g.colors = cols
	var tex := GradientTexture1D.new()
	tex.width = 32
	tex.gradient = g
	return tex


func _make_chimney_smoke() -> GPUParticles3D:
	var smoke := GPUParticles3D.new()
	smoke.name = "FumXemeneia"
	smoke.amount = 14
	smoke.lifetime = 4.6
	smoke.local_coords = false
	smoke.emitting = false
	smoke.visibility_aabb = AABB(Vector3(-3.5, -1.0, -3.5), Vector3(7.0, 9.0, 7.0))
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.16
	pm.direction = Vector3.UP
	pm.spread = 14.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 0.78
	pm.gravity = Vector3(0.18, 0.14, 0.06)
	pm.damping_min = 0.04
	pm.damping_max = 0.1
	pm.scale_min = 0.28
	pm.scale_max = 0.55
	pm.scale_curve = _curve_tex([[0.0, 0.45], [0.35, 1.15], [1.0, 2.6]])
	pm.color_ramp = _gradient_tex([
		[0.0, Color(0.62, 0.62, 0.6, 0.0)],
		[0.16, Color(0.62, 0.62, 0.6, 0.34)],
		[0.65, Color(0.56, 0.58, 0.57, 0.2)],
		[1.0, Color(0.5, 0.52, 0.52, 0.0)],
	])
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -16.0
	pm.angular_velocity_max = 16.0
	smoke.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.9, 0.9)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _soft_tex
	mat.albedo_color = Color(0.68, 0.68, 0.67, 1.0)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_receive_shadows = true
	quad.material = mat
	smoke.draw_pass_1 = quad
	return smoke


## Cert si el resident de la casa continua viu (les cases dels morts queden a
## les fosques). Consulta el registre persistent de morts de `GameState`.
static func resident_is_alive(resident_key: StringName) -> bool:
	var gs: Node = null
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		gs = tree.root.get_node_or_null("GameState")
	if gs == null or not gs.has_method("get_dead_enemy"):
		return true
	var key := String(resident_key)
	var persistent_id := &""
	if key.begins_with("generic:"):
		var home_key := StringName(key.trim_prefix("generic:"))
		for raw in CommunityScript.HABITANTS:
			var cfg: Dictionary = raw as Dictionary
			if StringName(String(cfg.get("home", &""))) == home_key:
				persistent_id = CommunityScript.habitant_persistent_id(
					StringName(String(cfg.get("id", &"habitant"))))
				break
	elif HouseRegistryScript.has_house(StringName(key)):
		var owner_name := HouseRegistryScript.owner_name(StringName(key))
		persistent_id = CommunityScript.unique_persistent_id(owner_name)
	if persistent_id == &"":
		return true
	var record: Dictionary = gs.call("get_dead_enemy", persistent_id)
	return record.is_empty()


## Cert si toca fum segons l'hora (esmorzar/sopar).
static func is_smoke_hour(hour: float) -> bool:
	var h := fposmod(hour, 24.0)
	for raw in SMOKE_HOURS:
		if h >= float(raw[0]) and h < float(raw[1]):
			return true
	return false


## Cert si les finestres han de ser enceses (de nit o crepuscle).
static func are_windows_lit(night_factor_value: float) -> bool:
	return night_factor_value >= WINDOW_NIGHT_THRESHOLD


# ============================================================================
#  Parades del mercat: muntades dins l'horari i desmuntades fora
# ============================================================================

## Registra una parada del mercat: `open_node` és el GLB muntat i `closed_node`
## la versió desmuntada (tauler plegat, pals i lona enrotllada). Fora de
## `RasoCommunity.MARKET_HOURS` s'amaga la parada, se'n desactiva la col·lisió
## i es mostra la desmuntada.
func register_market_stall(open_node: Node3D, closed_node: Node3D) -> void:
	if open_node == null:
		return
	for node in [open_node, closed_node]:
		if node != null:
			node.set_meta(StaticBatcher.DYNAMIC_META, true)
	var shapes: Array = []
	_collect_collision_shapes(open_node, shapes)
	_market_stalls.append({
		"open": open_node,
		"closed": closed_node,
		"shapes": shapes,
	})
	_apply_market_stalls(CommunityScript.is_market_open(_hour))


func _collect_collision_shapes(node: Node, out: Array) -> void:
	if node == null:
		return
	if node is CollisionShape3D:
		out.append(node)
	for child in node.get_children():
		_collect_collision_shapes(child, out)


func market_stall_count() -> int:
	return _market_stalls.size()


func market_open_applied() -> bool:
	return _market_open


func _apply_market_stalls(open: bool) -> void:
	_market_open = open
	for entry in _market_stalls:
		var open_node := entry["open"] as Node3D
		var closed_node := entry["closed"] as Node3D
		if is_instance_valid(open_node):
			open_node.visible = open
		if is_instance_valid(closed_node):
			closed_node.visible = not open
		for shape in (entry["shapes"] as Array):
			if is_instance_valid(shape):
				(shape as CollisionShape3D).disabled = not open


func house_count() -> int:
	return _houses.size()


func lit_window_count() -> int:
	var n := 0
	for h in _houses:
		for mi in (h["windows"] as Array):
			if (mi as MeshInstance3D).visible:
				n += 1
	return n


func smoking_house_count() -> int:
	var n := 0
	for h in _houses:
		if (h["smoke"] as GPUParticles3D).emitting:
			n += 1
	return n


# ============================================================================
#  Rellotge de l'ajuntament i campana de l'església
# ============================================================================

## Construeix el rellotge viu a la façana sud de l'ajuntament (disc, marques i
## agulles) a partir de l'origen de l'edifici.
func build_town_hall_clock(hall_origin: Vector3) -> void:
	if _clock_root != null:
		return
	_clock_root = Node3D.new()
	_clock_root.name = "RellotgeAjuntament"
	_clock_root.position = hall_origin
	add_child(_clock_root)
	var face_center := CLOCK_FACE_LOCAL

	var face_mat := PBR_LIBRARY.make(&"paint_white")
	face_mat = face_mat.duplicate()
	face_mat.albedo_color = Color(0.82, 0.78, 0.67)
	var face := MeshInstance3D.new()
	face.name = "Esfera"
	var disc := CylinderMesh.new()
	disc.top_radius = CLOCK_FACE_RADIUS
	disc.bottom_radius = CLOCK_FACE_RADIUS
	disc.height = 0.03
	disc.radial_segments = 32
	disc.rings = 1
	face.mesh = disc
	face.material_override = face_mat
	face.position = face_center
	face.rotation.x = PI * 0.5
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_clock_root.add_child(face)

	var ink_mat := PBR_LIBRARY.make(&"steel")
	ink_mat = ink_mat.duplicate()
	ink_mat.albedo_color = PBR_LIBRARY.tint_for(&"steel", Color(0.09, 0.09, 0.1))
	ink_mat.roughness = 0.6
	for i in range(12):
		var a := TAU * float(i) / 12.0
		var tick := MeshInstance3D.new()
		tick.name = "Marca%d" % i
		tick.mesh = _box_mesh(Vector3(0.055, 0.14, 0.018))
		tick.material_override = ink_mat
		tick.position = face_center + Vector3(sin(a) * CLOCK_TICKS_RADIUS,
			cos(a) * CLOCK_TICKS_RADIUS, CLOCK_HAND_Z)
		tick.rotation.z = -a
		tick.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_clock_root.add_child(tick)

	_hour_pivot = _make_clock_hand("AguilaHores", CLOCK_HOUR_LENGTH, 0.10, ink_mat,
		face_center + Vector3(0.0, 0.0, CLOCK_HAND_Z + 0.02))
	_minute_pivot = _make_clock_hand("AguilaMinuts", CLOCK_MINUTE_LENGTH, 0.065, ink_mat,
		face_center + Vector3(0.0, 0.0, CLOCK_HAND_Z + 0.045))
	_apply_clock(_hour)


func _box_mesh(size: Vector3) -> BoxMesh:
	var box := BoxMesh.new()
	box.size = size
	return box


func _make_clock_hand(hand_name: String, length: float, width: float,
		mat: Material, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = hand_name
	pivot.position = pos
	_clock_root.add_child(pivot)
	var hand := MeshInstance3D.new()
	hand.name = "Malla"
	hand.mesh = _box_mesh(Vector3(width, length, 0.02))
	hand.material_override = mat
	hand.position = Vector3(0.0, length * 0.5 - 0.06, 0.0)
	hand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(hand)
	return pivot


func has_clock() -> bool:
	return _clock_root != null


## Rotacions (z, en radians) de les agulles per a una hora decimal (0..24).
## Les 12:00 tenen angle 0 (cap amunt) i el sentit és horari.
static func clock_rotations(hour: float) -> Vector2:
	var h := fposmod(hour, 12.0)
	var minute_clock := -TAU * fposmod(hour, 1.0)
	var hour_clock := -TAU * (h / 12.0)
	return Vector2(hour_clock, minute_clock)


func _apply_clock(hour: float) -> void:
	if _hour_pivot == null or _minute_pivot == null:
		return
	var rot := clock_rotations(hour)
	_hour_pivot.rotation.z = rot.x
	_minute_pivot.rotation.z = rot.y


func clock_hour_rotation() -> float:
	return _hour_pivot.rotation.z if _hour_pivot != null else 0.0


func clock_minute_rotation() -> float:
	return _minute_pivot.rotation.z if _minute_pivot != null else 0.0


## Construeix la campana sonora de l'església (sense asset extern: ona
## generada amb parcials de bronze i decadència exponencial).
func build_church_bell(church_origin: Vector3) -> void:
	if _bell_player != null:
		return
	_bell_player = AudioStreamPlayer3D.new()
	_bell_player.name = "CampanaEsglesia"
	_bell_player.position = church_origin + BELL_LOCAL
	_bell_player.stream = bell_stream()
	_bell_player.bus = &"Ambience"
	_bell_player.unit_size = 22.0
	_bell_player.max_distance = 75.0
	_bell_player.volume_db = -2.0
	add_child(_bell_player)


static func bell_stream() -> AudioStreamWAV:
	if _bell_stream_cache != null:
		return _bell_stream_cache
	var frames := int(round(BELL_DURATION * float(BELL_SAMPLE_RATE)))
	var data := PackedByteArray()
	data.resize(frames * 2)
	# [múltiple de la fonamental, amplitud, coeficient de decadència]
	var partials: Array = [
		[0.5, 0.28, 0.9],
		[1.0, 1.0, 1.35],
		[2.0, 0.52, 2.1],
		[2.4, 0.34, 2.7],
		[3.0, 0.22, 3.4],
		[4.2, 0.14, 4.6],
	]
	for i in range(frames):
		var t := float(i) / float(BELL_SAMPLE_RATE)
		var v := 0.0
		for raw in partials:
			var p: Array = raw as Array
			var freq := float(p[0]) * BELL_FUNDAMENTAL
			v += float(p[1]) * sin(TAU * freq * t) * exp(-t * float(p[2]))
		# Cop sec de l'impacte del batall.
		v += 0.22 * sin(TAU * BELL_FUNDAMENTAL * 5.3 * t) * exp(-t * 22.0)
		var tail := clampf((BELL_DURATION - t) / 0.18, 0.0, 1.0)
		var sample := int(clampf(v * 0.26 * tail, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = BELL_SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	_bell_stream_cache = wav
	return wav


## Tocs de campana que toquen a una hora del dia (0 si no és hora de campana).
static func bell_toll_count(hour: int) -> int:
	return BELL_TOLLS if BELL_HOURS.has(hour) else 0


func _on_hour_changed(hour: int, day: int) -> void:
	var tolls := bell_toll_count(hour)
	if tolls <= 0:
		return
	var key := "%d:%d" % [day, hour]
	if key == _last_chime_key:
		return
	_last_chime_key = key
	_bell_tolls_left = tolls
	_bell_toll_timer = 0.0


func pending_bell_tolls() -> int:
	return _bell_tolls_left


func _update_bell(delta: float) -> void:
	if _bell_tolls_left <= 0:
		return
	_bell_toll_timer -= delta
	if _bell_toll_timer > 0.0:
		return
	_bell_tolls_left -= 1
	_bell_toll_timer = BELL_TOLL_INTERVAL
	if _bell_player != null:
		_bell_player.play()


# ============================================================================
#  Aplicació periòdica dels estats

func _apply_all() -> void:
	var lamp_level := lamp_night_level(_night_factor)
	for entry in _lights:
		var light := entry["light"] as Light3D
		if light == null:
			continue
		var factor := 1.0
		if bool(entry.get("night_only", true)):
			factor *= lamp_level
		if bool(entry.get("flicker", true)) and factor > 0.0:
			var base: float = float(entry["base"])
			var phase: float = float(entry["phase"])
			var speed: float = float(entry["speed"])
			var n := sin(_time * speed + phase)
			factor *= clampf(0.72 + n * 0.28, 0.25, 1.0)
			if base > 0.0 and factor <= 0.0:
				factor = 0.0
		light.light_energy = float(entry["base"]) * factor

	if not _market_stalls.is_empty():
		var open_now := CommunityScript.is_market_open(_hour)
		if open_now != _market_open:
			_apply_market_stalls(open_now)
	var windows_lit := are_windows_lit(_night_factor)
	var smoke_on := is_smoke_hour(_hour)
	for h in _houses:
		var alive := resident_is_alive(h["resident"] as StringName)
		var lit := windows_lit and alive
		for mi in (h["windows"] as Array):
			(mi as MeshInstance3D).visible = lit
		var mat := h["window_mat"] as StandardMaterial3D
		if mat != null:
			mat.emission_energy_multiplier = float(h["glow"]) if lit else 0.0
		var smoke := h["smoke"] as GPUParticles3D
		if smoke != null:
			smoke.emitting = alive and smoke_on
	_apply_clock(_hour)
