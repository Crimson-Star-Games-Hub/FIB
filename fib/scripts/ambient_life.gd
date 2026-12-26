class_name AmbientLife
extends Node3D
## Vida ambiental de la Fase D: partícules (`GPUParticles3D`), llums que
## parpelleguen, cables penjants, calaixeres animades, vent a cortines/herbes/
## arbres i àudio posicional lligat als focus.
##
## Cada escena 3D en porta un node amb la seva `zone`. Igual que `DecalPass` i
## `HeroDressing`, dos/quatre fotogrames de física després d'arrencar construeix
## els emissors amb un RNG determinista i sales de `MapScreen` (o coordenades
## explícites als exteriors). Els elements decoratius no alteren la jugabilitat:
## els únics interactius són les `DrawerUnit` (poden obrir-se amb [E]).

@export var zone: String = ""

const FLICKER_OMNI := preload("res://scripts/flickering_omni.gd")

const ZONE_CONFIG := {
	"mansion": {
		"seed": 4101, "wall_h": 5.2, "dust": 3, "steam": 0, "drips": 0, "lamps": 1,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hearth": true, "hum_lamps": true,
	},
	"hospital": {
		"seed": 4102, "wall_h": 6.2, "dust": 3, "steam": 0, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 0, "drawers": 1, "hum_lamps": true,
	},
	"esglesia": {
		"seed": 4103, "wall_h": 8.0, "dust": 3, "steam": 0, "drips": 1, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	},
	"ajuntament": {
		"seed": 4104, "wall_h": 3.35, "dust": 2, "steam": 0, "drips": 1, "lamps": 1,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hum_lamps": true,
	},
	"motel": {
		"seed": 4105, "wall_h": 2.95, "dust": 1, "steam": 0, "drips": 1, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hum_lamps": true,
	},
	"casa_raso": {
		"seed": 4106, "wall_h": 2.95, "dust": 1, "steam": 0, "drips": 0, "lamps": 1,
		"lamp_kind": "warm", "cables": 0, "drawers": 1, "hum_lamps": false,
	},
	"catacumbes": {
		"seed": 4107, "wall_h": 3.2, "dust": 2, "steam": 0, "drips": 3, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "water_loop": 1, "hum_lamps": false,
	},
	"clavegueram": {
		"seed": 4108, "wall_h": 3.6, "dust": 1, "steam": 3, "drips": 4, "lamps": 2,
		"lamp_kind": "red", "cables": 2, "drawers": 0, "water_loop": 1, "hum_lamps": true,
	},
	"bunker": {
		"seed": 4109, "wall_h": 3.6, "dust": 2, "steam": 2, "drips": 0, "lamps": 2,
		"lamp_kind": "red", "cables": 2, "drawers": 1, "machine_loop": 1, "hum_lamps": true,
	},
	"fabrica_conserves": {
		"seed": 4110, "wall_h": 4.4, "dust": 3, "steam": 2, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 2, "drawers": 0, "machine_loop": 1, "hum_lamps": true,
	},
	"fabrica_hierros": {
		"seed": 4111, "wall_h": 4.4, "dust": 3, "steam": 2, "drips": 1, "lamps": 1,
		"lamp_kind": "warm", "cables": 2, "drawers": 0, "machine_loop": 1, "hum_lamps": true,
	},
	"fabrica_textiles": {
		"seed": 4112, "wall_h": 4.4, "dust": 3, "steam": 1, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 1, "drawers": 0, "machine_loop": 1, "hum_lamps": true,
	},
	"raso": {
		"seed": 4201, "exterior": true, "dust": 3, "insects": 0, "steam": 0, "drips": 0,
		"dust_centers": [Vector3(-8.0, 2.8, 0.0), Vector3(10.0, 3.1, 12.0), Vector3(0.0, 2.4, -16.0)],
		"audio_focus": [[&"wind", Vector3(0.0, 2.5, -8.0), -19.0, 6.0, 42.0]],
	},
	"platja": {
		"seed": 4202, "exterior": true, "dust": 2, "insects": 4, "steam": 0, "drips": 0,
		"insect_amount": 28, "insect_radius": 5.5,
		"dust_centers": [Vector3(9.0, 2.4, -6.0), Vector3(-8.0, 2.0, 8.0)],
		"insect_centers": [Vector3(-18.0, 1.0, 8.0), Vector3(8.0, 1.0, 12.0),
			Vector3(22.0, 1.0, -4.0), Vector3(-6.0, 1.2, 24.0)],
		"audio_focus": [
			[&"insects", Vector3(4.0, 1.4, 6.0), -16.0, 4.0, 28.0],
			[&"crickets", Vector3(-16.0, 1.4, 14.0), -17.0, 4.0, 26.0],
			[&"wind", Vector3(0.0, 2.5, 0.0), -19.0, 6.0, 42.0],
		],
	},
	"camp_vandals": {
		"seed": 4203, "exterior": true, "dust": 2, "insects": 3, "steam": 0, "drips": 0,
		"insect_amount": 24, "insect_radius": 5.5,
		"dust_centers": [Vector3(2.6, 2.8, -4.2), Vector3(0.0, 2.6, 25.0)],
		"insect_centers": [Vector3(-8.0, 1.0, 24.0), Vector3(7.0, 1.0, 34.0),
			Vector3(9.0, 1.0, -22.0)],
		"audio_focus": [
			[&"fire", Vector3(2.2, 1.1, -4.2), -11.0, 4.0, 22.0],
			[&"crickets", Vector3(-10.0, 1.4, 16.0), -17.0, 4.0, 28.0],
			[&"wind", Vector3(0.0, 3.0, 24.0), -19.0, 7.0, 46.0],
		],
	},
	"caos_arrabal": {
		"seed": 4204, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 18, "insect_radius": 4.5,
		"dust_centers": [Vector3(-14.0, 3.2, 6.0), Vector3(22.0, 2.8, 4.0),
			Vector3(0.0, 3.0, 34.0)],
		"insect_centers": [Vector3(24.0, 1.0, 10.0), Vector3(-20.0, 1.0, 16.0)],
		"audio_focus": [
			[&"fire", Vector3(-15.0, 1.0, 8.0), -13.0, 4.0, 20.0],
			[&"wind", Vector3(0.0, 3.2, 16.0), -18.0, 7.0, 46.0],
			[&"hum", Vector3(26.0, 2.0, 2.0), -24.0, 4.0, 14.0],
		],
	},
	"caos_casco": {
		"seed": 4205, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 18, "insect_radius": 4.5,
		"dust_centers": [Vector3(-8.0, 3.4, 8.0), Vector3(16.0, 3.0, 8.0),
			Vector3(0.0, 3.2, 30.0), Vector3(-30.0, 2.8, 18.0)],
		"insect_centers": [Vector3(-28.0, 1.0, 18.0), Vector3(18.0, 1.0, 8.0),
			Vector3(-6.0, 1.0, -18.0)],
		"audio_focus": [
			[&"wind", Vector3(0.0, 3.2, 10.0), -18.0, 7.0, 48.0],
			[&"hum", Vector3(24.0, 2.2, 0.0), -24.0, 4.0, 14.0],
			[&"crickets", Vector3(-30.0, 1.2, 20.0), -18.0, 4.0, 26.0],
		],
	},
	"caos_caridad": {
		"seed": 4113, "wall_h": 6.2, "dust": 3, "steam": 0, "drips": 1, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": true,
	},
	"caos_coso": {
		"seed": 4114, "wall_h": 5.5, "dust": 3, "steam": 0, "drips": 0, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": true,
	},
	"caos_ensanche": {
		"seed": 4206, "exterior": true, "dust": 3, "insects": 1, "steam": 0, "drips": 0,
		"insect_amount": 12, "insect_radius": 4.5,
		"dust_centers": [Vector3(0.0, 4.2, 0.0), Vector3(-28.0, 3.2, 0.0),
			Vector3(30.0, 3.4, -20.0), Vector3(20.0, 3.0, 5.0)],
		"insect_centers": [Vector3(-20.0, 1.0, 8.0), Vector3(24.0, 1.0, 14.0)],
		"audio_focus": [
			[&"wind", Vector3(0.0, 3.4, 4.0), -17.0, 7.0, 50.0],
			[&"hum", Vector3(30.0, 2.4, -24.0), -23.0, 4.0, 15.0],
			[&"crickets", Vector3(-24.0, 1.2, 22.0), -19.0, 4.0, 26.0],
		],
	},
	"caos_embajada": {
		"seed": 4115, "wall_h": 7.2, "dust": 3, "steam": 0, "drips": 0, "lamps": 2,
		"lamp_kind": "warm", "cables": 0, "drawers": 0, "hum_lamps": false,
	},
	"caos_estacion": {
		"seed": 4207, "exterior": true, "dust": 3, "insects": 2, "steam": 0, "drips": 0,
		"insect_amount": 10, "insect_radius": 4.5,
		"dust_centers": [Vector3(0.0, 3.2, -10.0), Vector3(-26.0, 2.6, -8.0),
			Vector3(30.0, 2.8, 36.0), Vector3(0.0, 2.2, 19.0)],
		"insect_centers": [Vector3(-27.0, 1.2, 36.0), Vector3(8.0, 1.0, 33.0)],
		"audio_focus": [
			[&"wind", Vector3(0.0, 3.4, 6.0), -17.0, 7.0, 50.0],
			[&"hum", Vector3(33.0, 2.6, -8.0), -23.0, 4.0, 14.0],
			[&"crickets", Vector3(-30.0, 1.2, 32.0), -19.0, 4.0, 24.0],
		],
	},
	"caos_almacen": {
		"seed": 4116, "wall_h": 6.5, "dust": 3, "steam": 1, "drips": 2, "lamps": 2,
		"lamp_kind": "cold", "cables": 1, "drawers": 2, "hum_lamps": true,
	},
}

const MAX_DUST_AMOUNT := 44
const STEAM_AMOUNT := 18
const DRIP_AMOUNT := 3
const INSECT_LIFETIME := 7.0
const DUST_LIFETIME := 8.0
const STEAM_LIFETIME := 3.2
const EMBER_LIFETIME := 2.1
const HANGING_CABLE_MAT := "MAT_Rubber"
const HANGING_CABLE_CAP_MAT := "MAT_PaintedMetal"
const DRAWER_ATTEMPTS := 14
const WALL_TOLERANCE := 0.78

var _rng := RandomNumberGenerator.new()
var _cfg: Dictionary = {}
var _space: PhysicsDirectSpaceState3D
var _soft_tex: GradientTexture2D
var _time := 0.0
var _built := false
var _particles_count := 0
var _audio_count := 0
var _lamp_count := 0
var _cable_count := 0
var _drawer_count := 0
var _hearth_done := false
var _hero_sway_done := false
var _sway_cache: Dictionary = {}
var _cable_pivots: Array[Dictionary] = []
var _tree_nodes: Array[Dictionary] = []
var _tree_seen := {}


func _ready() -> void:
	if zone.is_empty():
		return
	add_to_group("ambient_life")
	_soft_tex = _make_soft_texture()
	call_deferred("_build")
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	_tick_sway()
	if _built:
		if not _hearth_done:
			_try_attach_hearth()
		if not _hero_sway_done:
			_apply_hero_sway()


func _build() -> void:
	for i in range(3):
		await get_tree().physics_frame
	if not is_inside_tree():
		return
	var world := get_world_3d()
	_space = world.direct_space_state if world != null else null
	_cfg = ZONE_CONFIG.get(zone, {})
	if _cfg.is_empty():
		return
	_rng.seed = int(_cfg.get("seed", 1))
	if bool(_cfg.get("exterior", false)):
		_scatter_exterior(_cfg)
	else:
		_scatter_interior(_cfg)
	_apply_hero_sway()
	_collect_tree_sway()
	if bool(_cfg.get("hearth", false)):
		_try_attach_hearth()
	_built = true


# ============================================================================
#  Disposició
# ============================================================================

func _scatter_interior(cfg: Dictionary) -> void:
	var rooms := DecalPass.ground_rooms(zone)
	if rooms.is_empty():
		return
	var sorted := rooms.duplicate()
	sorted.sort_custom(func(a, b): return _room_area(a) > _room_area(b))
	var wall_h := float(cfg.get("wall_h", 4.0))
	for i in range(int(cfg.get("dust", 0))):
		var room: Dictionary = sorted[i % sorted.size()]
		var c := _room_center(room)
		c.y = wall_h * 0.55
		var ex := Vector3(minf(_room_w(room) * 0.32, 4.5), wall_h * 0.24, minf(_room_d(room) * 0.32, 4.2))
		_add_dust(c, ex, int(cfg.get("dust_amount", MAX_DUST_AMOUNT)))
	for i in range(int(cfg.get("steam", 0))):
		var room: Dictionary = sorted[i % sorted.size()]
		var c := _room_center(room)
		c.x += _rng.randf_range(-1.0, 1.0) * minf(_room_w(room) * 0.25, 2.2)
		c.z += _rng.randf_range(-1.0, 1.0) * minf(_room_d(room) * 0.25, 2.2)
		c.y = 0.22
		_add_steam(c, float(cfg.get("steam_amount", STEAM_AMOUNT)))
		if bool(cfg.get("steam_audio", true)):
			_add_audio("steam", c + Vector3.UP * 0.5, -15.0, 2.2, 14.0,
				_rng.randf_range(0.85, 1.15))
	for i in range(int(cfg.get("drips", 0))):
		var room: Dictionary = sorted[(i + 1) % sorted.size()]
		var x0 := float(room.get("x0", 0.0)) + 0.9
		var x1 := float(room.get("x1", 0.0)) - 0.9
		var z0 := float(room.get("z0", 0.0)) + 0.9
		var z1 := float(room.get("z1", 0.0)) - 0.9
		if x1 <= x0 or z1 <= z0:
			continue
		var x := _rng.randf_range(x0, x1)
		var z := _rng.randf_range(z0, z1)
		_add_drips(Vector3(x, wall_h - 0.12, z), wall_h, int(cfg.get("drip_amount", DRIP_AMOUNT)))
		_add_audio("drip", Vector3(x, 0.08, z), -16.0, 1.8, 12.0, _rng.randf_range(0.85, 1.25))
	for i in range(int(cfg.get("lamps", 0))):
		var room: Dictionary = sorted[(i + 2) % sorted.size()]
		var c := _room_center(room)
		c.x += _rng.randf_range(-0.22, 0.22) * _room_w(room)
		c.z += _rng.randf_range(-0.22, 0.22) * _room_d(room)
		c.y = wall_h - 0.32
		_add_flicker_lamp(c, String(cfg.get("lamp_kind", "warm")))
		if bool(cfg.get("hum_lamps", false)):
			_add_audio("hum", c + Vector3.DOWN * 0.1, -18.0, 2.0, 13.0, _rng.randf_range(0.9, 1.1))
	for i in range(int(cfg.get("cables", 0))):
		var room: Dictionary = sorted[(i + 1) % sorted.size()]
		var c := _room_center(room)
		c.x += _rng.randf_range(-1.4, 1.4)
		c.z += _rng.randf_range(-1.4, 1.4)
		c.y = wall_h - 0.06
		_add_hanging_cable(c, _rng.randf_range(0.8, wall_h * 0.42))
	if _space != null:
		_place_drawers(rooms, int(cfg.get("drawers", 0)))
	if int(cfg.get("water_loop", 0)) > 0:
		var c := _room_center(sorted[0])
		_add_audio("water", Vector3(c.x, 0.25, c.z), -14.0, 3.0, 20.0, 0.95)
	if int(cfg.get("machine_loop", 0)) > 0:
		var c := _room_center(sorted[0])
		_add_audio("machine", Vector3(c.x, 0.8, c.z), -15.0, 3.5, 22.0, 0.9)


func _scatter_exterior(cfg: Dictionary) -> void:
	for c in cfg.get("dust_centers", []):
		_add_dust(c, Vector3(5.5, 2.6, 5.5), int(cfg.get("dust_amount", MAX_DUST_AMOUNT)))
	var centers: Array = cfg.get("insect_centers", [])
	for i in range(mini(int(cfg.get("insects", 0)), centers.size())):
		_add_insects(centers[i], float(cfg.get("insect_radius", 5.0)),
			int(cfg.get("insect_amount", 30)))
	for entry in cfg.get("audio_focus", []):
		_add_audio(String(entry[0]), entry[1], float(entry[2]), float(entry[3]), float(entry[4]), 1.0)


static func _room_area(room: Dictionary) -> float:
	return maxf(1.0, _room_w(room) * _room_d(room))


static func _room_w(room: Dictionary) -> float:
	return float(room.get("x1", 0.0)) - float(room.get("x0", 0.0))


static func _room_d(room: Dictionary) -> float:
	return float(room.get("z1", 0.0)) - float(room.get("z0", 0.0))


static func _room_center(room: Dictionary) -> Vector3:
	return Vector3(
		(float(room.get("x0", 0.0)) + float(room.get("x1", 0.0))) * 0.5,
		0.0,
		(float(room.get("z0", 0.0)) + float(room.get("z1", 0.0))) * 0.5)


# ============================================================================
#  Partícules
# ============================================================================

func _make_soft_texture() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.42, 0.78, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1), Color(1, 1, 1, 0.52), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0),
	])
	var tex := GradientTexture2D.new()
	tex.width = 48
	tex.height = 48
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.gradient = g
	return tex


func _particle_material(additive: bool, color: Color,
		billboard: int = BaseMaterial3D.BILLBOARD_PARTICLES) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = billboard
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _soft_tex
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	return m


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
	for s in stops:
		offs.append(float(s[0]))
		cols.append(s[1])
	g.offsets = offs
	g.colors = cols
	var tex := GradientTexture1D.new()
	tex.width = 32
	tex.gradient = g
	return tex


func _add_particles(name: String, pos: Vector3, amount: int, lifetime: float,
		pm: ParticleProcessMaterial, mesh: Mesh, aabb: AABB, preprocess: float = 1.0) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = name
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = preprocess
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = aabb
	p.process_material = pm
	p.draw_pass_1 = mesh
	p.emitting = true
	add_child(p)
	_particles_count += 1
	return p


func _add_dust(pos: Vector3, extents: Vector3, amount: int) -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = extents
	pm.direction = Vector3(0.25, 0.1, 0.35)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.01
	pm.initial_velocity_max = 0.06
	pm.gravity = Vector3(0.0, 0.012, 0.0)
	pm.scale_min = 0.55
	pm.scale_max = 1.4
	pm.color = Color(1.0, 0.93, 0.78, 0.55)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.12
	pm.turbulence_noise_scale = 1.8
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.16
	var quad := QuadMesh.new()
	quad.size = Vector2(0.035, 0.035)
	quad.material = _particle_material(true, Color(1.0, 0.93, 0.78, 0.7))
	_add_particles("DustMotes", pos, clampi(amount, 8, MAX_DUST_AMOUNT), DUST_LIFETIME, pm, quad,
		AABB(-extents * 1.8, extents * 3.6), 3.0)


func _add_steam(pos: Vector3, amount: float) -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.45
	pm.direction = Vector3.UP
	pm.spread = 22.0
	pm.initial_velocity_min = 0.22
	pm.initial_velocity_max = 0.5
	pm.gravity = Vector3(0.02, 0.16, 0.0)
	pm.damping_min = 0.05
	pm.damping_max = 0.12
	pm.scale_min = 0.35
	pm.scale_max = 0.7
	pm.scale_curve = _curve_tex([[0.0, 0.55], [0.4, 1.15], [1.0, 2.1]])
	pm.color_ramp = _gradient_tex([
		[0.0, Color(0.72, 0.76, 0.72, 0.0)],
		[0.18, Color(0.72, 0.76, 0.72, 0.34)],
		[0.7, Color(0.66, 0.7, 0.67, 0.2)],
		[1.0, Color(0.6, 0.64, 0.62, 0.0)],
	])
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -18.0
	pm.angular_velocity_max = 18.0
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 1.0)
	quad.material = _particle_material(false, Color(0.72, 0.76, 0.72, 1.0))
	_add_particles("SteamVapor", pos, int(amount), STEAM_LIFETIME, pm, quad,
		AABB(Vector3(-1.6, -0.1, -1.6), Vector3(3.2, 3.0, 3.2)), 2.0)


func _add_drips(pos: Vector3, wall_h: float, amount: int) -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(1.6, 0.03, 1.6)
	pm.direction = Vector3.DOWN
	pm.spread = 2.0
	pm.initial_velocity_min = 0.04
	pm.initial_velocity_max = 0.12
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.7
	pm.scale_max = 1.15
	pm.color = Color(0.74, 0.83, 0.9, 0.82)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.014, 0.14)
	quad.material = _particle_material(false, Color(0.76, 0.85, 0.92, 0.85),
		BaseMaterial3D.BILLBOARD_FIXED_Y)
	var fall_time := clampf(sqrt(2.0 * maxf(wall_h, 1.0) / 9.8) + 0.1, 0.75, 1.7)
	_add_particles("CeilingDrips", pos, clampi(amount, 1, 6), fall_time, pm, quad,
		AABB(Vector3(-2.2, -wall_h * 0.65, -2.2), Vector3(4.4, wall_h + 1.2, 4.4)), 1.2)


func _add_insects(center: Vector3, radius: float, amount: int) -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = radius
	pm.direction = Vector3(0.3, 0.2, 0.1)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.08
	pm.initial_velocity_max = 0.32
	pm.gravity = Vector3(0.0, 0.025, 0.0)
	pm.scale_min = 0.65
	pm.scale_max = 1.4
	pm.color_ramp = _gradient_tex([
		[0.0, Color(1.0, 0.88, 0.45, 0.0)],
		[0.2, Color(1.0, 0.9, 0.5, 0.95)],
		[0.42, Color(1.0, 0.82, 0.4, 0.2)],
		[0.62, Color(1.0, 0.9, 0.52, 0.9)],
		[1.0, Color(1.0, 0.8, 0.35, 0.0)],
	])
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.75
	pm.turbulence_noise_scale = 2.4
	pm.turbulence_influence_min = 0.2
	pm.turbulence_influence_max = 0.55
	var quad := QuadMesh.new()
	quad.size = Vector2(0.034, 0.034)
	quad.material = _particle_material(true, Color(1.0, 0.88, 0.45, 0.85))
	_add_particles("BeachInsects", center, clampi(amount, 8, 60), INSECT_LIFETIME, pm, quad,
		AABB(Vector3(-radius * 2.2, -radius * 1.5, -radius * 2.2),
			Vector3(radius * 4.4, radius * 3.0, radius * 4.4)), 2.0)


func _add_embers(pos: Vector3) -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.22, 0.06, 0.12)
	pm.direction = Vector3(0.0, 1.0, 0.15)
	pm.spread = 24.0
	pm.initial_velocity_min = 0.12
	pm.initial_velocity_max = 0.42
	pm.gravity = Vector3(0.0, 0.24, 0.0)
	pm.damping_min = 0.05
	pm.damping_max = 0.16
	pm.scale_min = 0.45
	pm.scale_max = 1.0
	pm.color_ramp = _gradient_tex([
		[0.0, Color(1.0, 0.78, 0.35, 0.95)],
		[0.55, Color(1.0, 0.42, 0.12, 0.8)],
		[1.0, Color(0.55, 0.1, 0.03, 0.0)],
	])
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.18
	pm.turbulence_noise_scale = 0.9
	var quad := QuadMesh.new()
	quad.size = Vector2(0.024, 0.024)
	quad.material = _particle_material(true, Color(1.0, 0.6, 0.25, 1.0))
	_add_particles("HearthEmbers", pos, 16, EMBER_LIFETIME, pm, quad,
		AABB(Vector3(-0.7, -0.2, -0.7), Vector3(1.4, 1.9, 1.4)), 1.0)


# ============================================================================
#  Llums, cables i calaixeres
# ============================================================================

func _add_flicker_lamp(pos: Vector3, kind: String) -> void:
	# Els colors del llum i del halo surten de la paleta de la zona (Fase E).
	var glow_col := ZonePalette.lamp_color(zone, kind)
	var emit_col := ZonePalette.lamp_glow(zone, kind)
	var energy := 1.2
	var base_emission := 2.4
	match kind:
		"cold":
			energy = 1.15
			base_emission = 2.5
		"red":
			energy = 1.05
			base_emission = 2.8
		_:
			energy = 1.0
			base_emission = 2.2
	var em := StandardMaterial3D.new()
	em.albedo_color = glow_col.darkened(0.6)
	em.roughness = 0.32
	em.emission_enabled = true
	em.emission = emit_col
	em.emission_energy_multiplier = base_emission
	var root := Node3D.new()
	root.name = "FlickerLamp_%d" % _lamp_count
	root.position = pos
	add_child(root)
	var housing := _fixture_material()
	var glow_mesh: Mesh
	var house_size: Vector3
	var glow_pos := Vector3.ZERO
	if kind == "cold":
		var tube := BoxMesh.new()
		tube.size = Vector3(0.95, 0.048, 0.13)
		glow_mesh = tube
		house_size = Vector3(1.03, 0.055, 0.19)
		_add_mesh(root, _box_mesh(house_size), Vector3(0.0, 0.055, 0.0), housing, "Carcassa")
	else:
		var bulb := SphereMesh.new()
		bulb.radius = 0.085 if kind == "warm" else 0.07
		bulb.height = bulb.radius * 2.0
		bulb.radial_segments = 12
		bulb.rings = 6
		glow_mesh = bulb
		house_size = Vector3(0.19, 0.07, 0.19) if kind == "warm" else Vector3(0.2, 0.11, 0.16)
		_add_mesh(root, _box_mesh(house_size), Vector3(0.0, 0.08, 0.0), housing, "Carcassa")
	var glow := MeshInstance3D.new()
	glow.name = "Bombeta"
	glow.mesh = glow_mesh
	glow.position = glow_pos
	glow.material_override = em
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(glow)
	var light := OmniLight3D.new()
	light.name = "Llum"
	light.light_color = glow_col
	light.omni_range = 8.5 if kind == "cold" else 6.8
	light.omni_attenuation = 1.2
	light.light_energy = energy
	light.shadow_enabled = false
	light.set_script(FLICKER_OMNI)
	light.set("base_energy", energy)
	light.set("flicker_speed", 1.15 if kind == "cold" else 0.72)
	light.set("min_factor", 0.3 if kind != "red" else 0.22)
	light.set("deep_cuts", true)
	light.set("lamp_material", em)
	light.set("lamp_base_emission", base_emission)
	light.set("seed_offset", float(_lamp_count) * 3.71)
	root.add_child(light)
	_lamp_count += 1


func _fixture_material() -> Material:
	var m := BrutalistMaterialLibrary.get_material("MAT_PaintedMetal")
	if m != null:
		return m
	return MaterialFactory.make_material(Color(0.08, 0.085, 0.09), 0.5, 0.6, 0.5, 3.0, 31)


func _box_mesh(size: Vector3) -> Mesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, nm: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _add_hanging_cable(anchor: Vector3, length: float) -> void:
	var pivot := Node3D.new()
	pivot.name = "HangingCable_%d" % _cable_count
	pivot.position = anchor
	add_child(pivot)
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.013
	mesh.bottom_radius = 0.019
	mesh.height = length
	mesh.radial_segments = 8
	mesh.rings = 1
	var cable_mat := BrutalistMaterialLibrary.get_material(HANGING_CABLE_MAT)
	if cable_mat == null:
		cable_mat = MaterialFactory.make_material(Color(0.02, 0.02, 0.022), 0.85, 0.0, 0.6, 4.0, 33)
	var mi := _add_mesh(pivot, mesh, Vector3(0.0, -length * 0.5, 0.0), cable_mat, "Cable")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cap_mat := BrutalistMaterialLibrary.get_material(HANGING_CABLE_CAP_MAT)
	if cap_mat != null:
		_add_mesh(pivot, _box_mesh(Vector3(0.055, 0.075, 0.04)), Vector3(0.0, -length - 0.025, 0.0),
			cap_mat, "Connector")
	_cable_pivots.append({
		"node": pivot,
		"phase": _rng.randf_range(0.0, TAU),
		"speed": _rng.randf_range(0.85, 1.35),
		"base": pivot.rotation,
	})
	_cable_count += 1


# ============================================================================
#  Calaixeres interactives (raig físic com DecalPass/HeroDressing)
# ============================================================================

func _place_drawers(rooms: Array, count: int) -> void:
	if count <= 0:
		return
	var placed := 0
	for attempt in range(count * DRAWER_ATTEMPTS):
		if placed >= count:
			break
		var hit := _wall_hit(rooms)
		if hit.is_empty():
			continue
		var normal: Vector3 = hit["flat_normal"]
		var pos: Vector3 = hit["position"]
		var unit := DrawerUnit.new()
		unit.name = "DrawerUnit_%d" % _drawer_count
		unit.position = Vector3(pos.x + normal.x * (unit.body_depth * 0.5 + 0.04), 0.0,
			pos.z + normal.z * (unit.body_depth * 0.5 + 0.04))
		unit.rotation.y = atan2(normal.x, normal.z)
		add_child(unit)
		_drawer_count += 1
		placed += 1


func _wall_hit(rooms: Array) -> Dictionary:
	var total := 0.0
	for room in rooms:
		total += _room_area(room)
	var pick := _rng.randf() * total
	var room: Dictionary = rooms[0]
	for r in rooms:
		pick -= _room_area(r)
		if pick <= 0.0:
			room = r
			break
	var side := _rng.randi_range(0, 3)
	var along0: float
	var along1: float
	var normal: Vector3
	match side:
		0:
			normal = Vector3(1, 0, 0)
			along0 = minf(float(room.get("z0", 0.0)), float(room.get("z1", 0.0)))
			along1 = maxf(float(room.get("z0", 0.0)), float(room.get("z1", 0.0)))
		1:
			normal = Vector3(-1, 0, 0)
			along0 = minf(float(room.get("z0", 0.0)), float(room.get("z1", 0.0)))
			along1 = maxf(float(room.get("z0", 0.0)), float(room.get("z1", 0.0)))
		2:
			normal = Vector3(0, 0, 1)
			along0 = minf(float(room.get("x0", 0.0)), float(room.get("x1", 0.0)))
			along1 = maxf(float(room.get("x0", 0.0)), float(room.get("x1", 0.0)))
		_:
			normal = Vector3(0, 0, -1)
			along0 = minf(float(room.get("x0", 0.0)), float(room.get("x1", 0.0)))
			along1 = maxf(float(room.get("x0", 0.0)), float(room.get("x1", 0.0)))
	if along1 - along0 <= 1.8:
		return {}
	var along := _rng.randf_range(along0 + 0.9, along1 - 0.9)
	var along_is_z := side <= 1
	var bound := (float(room.get("x0", 0.0)) if side == 0 else float(room.get("x1", 0.0))) \
		if along_is_z else (float(room.get("z0", 0.0)) if side == 2 else float(room.get("z1", 0.0)))
	var start := Vector3(bound + normal.x * 2.6, 0.8, along) if along_is_z \
		else Vector3(along, 0.8, bound + normal.z * 2.6)
	var dir := -normal
	var query := PhysicsRayQueryParameters3D.create(start, start + dir * 3.0)
	query.collide_with_areas = false
	var hit := _space.intersect_ray(query)
	if hit.is_empty() or not (hit.get("collider") is StaticBody3D):
		return {}
	var n: Vector3 = hit["normal"]
	if n.dot(-dir) < 0.85 or absf(n.y) > 0.25:
		return {}
	var pos: Vector3 = hit["position"]
	var wall_coord := pos.x if along_is_z else pos.z
	if absf(wall_coord - bound) > WALL_TOLERANCE:
		return {}
	var flat := Vector3(n.x, 0.0, n.z)
	if flat.length_squared() < 0.1:
		return {}
	hit["flat_normal"] = flat.normalized()
	return hit


# ============================================================================
#  Àudio posicional
# ============================================================================

func _add_audio(kind: String, pos: Vector3, volume_db: float, unit_size: float,
		max_dist: float, pitch: float) -> void:
	var stream := AmbienceSoundLibrary.positional_loop_stream(StringName(kind))
	if stream == null:
		return
	var player := AudioStreamPlayer3D.new()
	player.name = "PosAudio_%s_%d" % [kind, _audio_count]
	player.stream = stream
	player.bus = &"Ambience"
	player.volume_db = volume_db
	player.unit_size = unit_size
	player.max_distance = max_dist
	player.pitch_scale = pitch
	player.position = pos
	player.autoplay = true
	player.add_to_group("ambient_audio")
	add_child(player)
	_audio_count += 1


# ============================================================================
#  Llar (quan HeroDressing ja ha col·locat HE_Llar)
# ============================================================================

func _try_attach_hearth() -> void:
	if _hearth_done:
		return
	var parent := get_parent()
	if parent == null:
		return
	var dressing := parent.get_node_or_null("HeroDressing")
	if dressing == null:
		return
	var hearth := dressing.get_node_or_null("Hero_Hearth") as Node3D
	if hearth == null:
		return
	_hearth_done = true
	var xf := hearth.global_transform
	var front := xf.basis.z.normalized()
	var base := hearth.global_position + Vector3.UP * 0.30 + front * 0.24
	_add_embers(base)
	var glow := OmniLight3D.new()
	glow.name = "HearthFlicker"
	glow.position = base + Vector3.UP * 0.18 + front * 0.3
	glow.light_color = Color(1.0, 0.58, 0.26)
	glow.omni_range = 5.2
	glow.light_energy = 1.35
	glow.shadow_enabled = false
	glow.set_script(FLICKER_OMNI)
	glow.set("base_energy", 1.35)
	glow.set("flicker_speed", 0.7)
	glow.set("min_factor", 0.55)
	glow.set("deep_cuts", false)
	glow.set("seed_offset", 7.3)
	add_child(glow)
	_lamp_count += 1
	_add_audio("fire", base + front * 0.35, -13.0, 2.2, 16.0, 1.0)


# ============================================================================
#  Vent: materials de cortines/herbes + arbres + cables
# ============================================================================

func _apply_hero_sway() -> void:
	if _hero_sway_done or not is_inside_tree():
		return
	var dressed := get_tree().get_nodes_in_group("hero_dressed")
	if dressed.is_empty():
		return
	_hero_sway_done = true
	for node in dressed:
		var nm := String((node as Node).name)
		var mode := 0
		if nm.begins_with("Dress_cloth_drape"):
			mode = 1
		elif nm.begins_with("Dress_weeds"):
			mode = 2
		if mode != 0:
			_apply_sway(node, mode)


func _apply_sway(node: Node, mode: int) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var cur := mi.get_surface_override_material(i)
				if cur == null:
					cur = mi.mesh.surface_get_material(i)
				if cur is ShaderMaterial:
					var mat := _sway_material(cur as ShaderMaterial, mode)
					if mat != null:
						mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_sway(child, mode)


func _sway_material(src: ShaderMaterial, mode: int) -> ShaderMaterial:
	var key := "%d|%d" % [src.get_instance_id(), mode]
	if _sway_cache.has(key):
		return _sway_cache[key] as ShaderMaterial
	var dup := src.duplicate() as ShaderMaterial
	if dup == null:
		return null
	if mode == 1:
		dup.set_shader_parameter("sway_strength", 0.085)
		dup.set_shader_parameter("sway_speed", 1.25)
	else:
		dup.set_shader_parameter("sway_strength", 0.055)
		dup.set_shader_parameter("sway_speed", 1.9)
	dup.set_shader_parameter("sway_mode", mode)
	dup.resource_name = src.resource_name
	_sway_cache[key] = dup
	return dup


func _collect_tree_sway() -> void:
	if not is_inside_tree():
		return
	for n in get_tree().get_nodes_in_group("wind_sway"):
		if not (n is Node3D) or _tree_seen.has(n.get_instance_id()):
			continue
		var node := n as Node3D
		_tree_seen[node.get_instance_id()] = true
		var nm := String(node.name)
		var h := float((abs(nm.hash()) % 1000)) * 0.0137
		_tree_nodes.append({
			"node": node,
			"base": node.rotation,
			"phase": h,
			"amp": 0.009,
		})


func _weather_wind_factor() -> float:
	# El vent del clima compartit (`SkyWeather`) reforça el balanceig dels
	# arbres i els cables quan bufa més fort.
	if not is_inside_tree():
		return 1.0
	var tree := get_tree()
	if tree == null:
		return 1.0
	for node in tree.get_nodes_in_group("sky_weather"):
		if node.has_method("wind_strength"):
			return 1.0 + float(node.call("wind_strength")) * 1.6
	return 1.0


func _tick_sway() -> void:
	var wind_gain := _weather_wind_factor()
	for entry in _cable_pivots:
		var n: Node3D = entry["node"]
		if not is_instance_valid(n):
			continue
		var base: Vector3 = entry["base"]
		var t := _time * float(entry["speed"]) + float(entry["phase"])
		n.rotation = Vector3(base.x + sin(t) * 0.065 * wind_gain, base.y,
			base.z + cos(t * 0.83) * 0.045 * wind_gain)
	var i := _tree_nodes.size() - 1
	while i >= 0:
		var e: Dictionary = _tree_nodes[i]
		var n: Node3D = e["node"]
		if not is_instance_valid(n):
			_tree_nodes.remove_at(i)
		else:
			var base: Vector3 = e["base"]
			var ph: float = e["phase"]
			var amp: float = float(e["amp"]) * wind_gain
			n.rotation = Vector3(
				base.x + sin(_time * 0.85 + ph) * amp,
				base.y,
				base.z + cos(_time * 0.68 + ph * 1.7) * amp * 0.8)
		i -= 1


# ============================================================================
#  Consultes per a proves i diagnòstic
# ============================================================================

func particles_count() -> int:
	return _particles_count


func audio_count() -> int:
	return _audio_count


func lamp_count() -> int:
	return _lamp_count


func cable_count() -> int:
	return _cable_count


func drawer_count() -> int:
	return _drawer_count


func is_built() -> bool:
	return _built
