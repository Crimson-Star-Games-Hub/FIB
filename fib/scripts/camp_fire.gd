extends RefCounted
## Focs, brases, fum i llums de flama del **Camp dels Vàndalos**.
##
## Reutilitza `FlickeringOmni` (pampalluga determinista) i `GradientTexture2D`
## per a les partícules, com fa `AmbientLife`, però aquí els focus són fixos i
## els demana cada mòdul del camp (foguera central, torxes, brasers i fanal de
## la torre).

const FLICKER_OMNI := preload("res://scripts/flickering_omni.gd")
const CAMP_FLAME := preload("res://scripts/camp_flame.gd")
const EMBER_AMOUNT := 20
const SMOKE_AMOUNT := 11
const EMBER_LIFETIME := 2.6
const SMOKE_LIFETIME := 4.8

static var _soft_tex: GradientTexture2D


static func _texture() -> GradientTexture2D:
	if _soft_tex != null:
		return _soft_tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 0.8, 1.0])
	g.colors = PackedColorArray([
		Color(1, 1, 1, 1), Color(1, 1, 1, 0.48), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0),
	])
	_soft_tex = GradientTexture2D.new()
	_soft_tex.width = 48
	_soft_tex.height = 48
	_soft_tex.fill = GradientTexture2D.FILL_RADIAL
	_soft_tex.fill_from = Vector2(0.5, 0.5)
	_soft_tex.fill_to = Vector2(1.0, 0.5)
	_soft_tex.gradient = g
	return _soft_tex


static func _particle_material(additive: bool, color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _texture()
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	return m


static func _gradient_tex(stops: Array) -> GradientTexture1D:
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for s in stops:
		offs.append(float(s[0]))
		cols.append(s[1] as Color)
	g.offsets = offs
	g.colors = cols
	var tex := GradientTexture1D.new()
	tex.width = 32
	tex.gradient = g
	return tex


static func _curve_tex(points: Array) -> CurveTexture:
	var curve := Curve.new()
	for p in points:
		curve.add_point(Vector2(float(p[0]), float(p[1])))
	var tex := CurveTexture.new()
	tex.width = 32
	tex.curve = curve
	return tex


## Llum de flama amb pampalluga suau (o parpelleig elèctric si `deep_cuts`).
static func add_light(root: Node3D, pos: Vector3, color: Color, energy: float,
		light_range: float, shadows: bool = false, deep_cuts: bool = false,
		seed_offset: float = 0.0, node_name: String = "LlumFlama") -> OmniLight3D:
	var light = FLICKER_OMNI.new()
	light.name = node_name
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = shadows
	light.shadow_blur = 1.6
	light.base_energy = energy
	light.flicker_speed = 1.35
	light.min_factor = 0.62
	light.deep_cuts = deep_cuts
	light.seed_offset = seed_offset
	root.add_child(light, true)
	return light


## Flama animada (cinc llengües amb shader propi) amb la base a `pos`.
## Retorna el node mogut; viu fora del `StaticBatcher` perquè té script.
static func add_flame(root: Node3D, pos: Vector3, size: float = 1.0,
		seed_offset: float = 0.0, node_name: String = "Flama") -> Node3D:
	var flame = CAMP_FLAME.new()
	flame.name = node_name
	flame.position = pos
	flame.set("flame_height", 1.02 * size)
	flame.set("flame_width", 0.36 * size)
	flame.set("intensity", 1.5)
	flame.set("seed_offset", seed_offset)
	root.add_child(flame, true)
	return flame


## Fum, brases i espurnes de flama d'una foguera o braser. `size` escala la
## columna, les partícules i l'abast.
static func add_particles(root: Node3D, pos: Vector3, size: float = 1.0,
		with_smoke: bool = true, ember_amount: int = EMBER_AMOUNT) -> void:
	# Brases ascendents.
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(0.2, 0.06, 0.2) * size
	pm.direction = Vector3(0.0, 1.0, 0.05)
	pm.spread = 24.0
	pm.initial_velocity_min = 0.35 * size
	pm.initial_velocity_max = 1.25 * size
	pm.gravity = Vector3(0.12, 0.55, 0.04)
	pm.damping_min = 0.2
	pm.damping_max = 0.4
	pm.scale_min = 0.55
	pm.scale_max = 1.35
	pm.color_ramp = _gradient_tex([
		[0.0, Color(1.0, 0.86, 0.48, 0.0)],
		[0.12, Color(1.0, 0.78, 0.34, 1.0)],
		[0.55, Color(1.0, 0.42, 0.12, 0.85)],
		[1.0, Color(0.62, 0.12, 0.04, 0.0)],
	])
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.55 * size
	pm.turbulence_noise_scale = 1.8
	pm.turbulence_influence_min = 0.15
	pm.turbulence_influence_max = 0.42
	var embers := _make_particles("Brases", Vector3(0.0, 0.75 * size, 0.0),
		clampi(ember_amount, 6, 40), EMBER_LIFETIME, pm, 0.055 * size,
		_particle_material(true, Color(1.0, 0.74, 0.36, 0.9)),
		AABB(Vector3(-2.4, -0.6, -2.4) * size, Vector3(4.8, 5.2, 4.8) * size))
	root.add_child(embers, true)
	embers.position = pos + Vector3(0.0, 0.75 * size, 0.0)
	# Llagmes de partícules que pugen i s'apaguen (complementen el shader).
	var fm := ParticleProcessMaterial.new()
	fm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	fm.emission_box_extents = Vector3(0.13, 0.05, 0.13) * size
	fm.direction = Vector3(0.0, 1.0, 0.0)
	fm.spread = 13.0
	fm.initial_velocity_min = 0.32 * size
	fm.initial_velocity_max = 0.72 * size
	fm.gravity = Vector3(0.0, 0.28, 0.0)
	fm.damping_min = 0.15
	fm.damping_max = 0.3
	fm.scale_min = 0.55
	fm.scale_max = 1.15
	fm.scale_curve = _curve_tex([[0.0, 0.55], [0.35, 1.0], [1.0, 0.18]])
	fm.color_ramp = _gradient_tex([
		[0.0, Color(1.0, 0.92, 0.62, 0.0)],
		[0.16, Color(1.0, 0.86, 0.46, 0.92)],
		[0.55, Color(1.0, 0.48, 0.12, 0.78)],
		[1.0, Color(0.66, 0.1, 0.02, 0.0)],
	])
	fm.turbulence_enabled = true
	fm.turbulence_noise_strength = 0.32 * size
	fm.turbulence_noise_scale = 2.4
	fm.turbulence_influence_min = 0.12
	fm.turbulence_influence_max = 0.35
	var tongues := _make_particles("Llagmes", Vector3(0.0, 0.26 * size, 0.0),
		12, 0.58, fm, 0.2 * size,
		_particle_material(true, Color(1.0, 0.72, 0.34, 0.85)),
		AABB(Vector3(-1.8, -0.4, -1.8) * size, Vector3(3.6, 4.2, 3.6) * size))
	root.add_child(tongues, true)
	tongues.position = pos + Vector3(0.0, 0.26 * size, 0.0)
	if not with_smoke:
		return
	# Columna de fum gris-càlida que s'eixampla en pujar.
	var sm := ParticleProcessMaterial.new()
	sm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	sm.emission_sphere_radius = 0.22 * size
	sm.direction = Vector3(0.14, 1.0, 0.08)
	sm.spread = 13.0
	sm.initial_velocity_min = 0.32 * size
	sm.initial_velocity_max = 0.62 * size
	sm.gravity = Vector3(0.16, 0.22, 0.05)
	sm.damping_min = 0.05
	sm.damping_max = 0.12
	sm.scale_min = 0.55
	sm.scale_max = 0.9
	sm.scale_curve = _curve_tex([[0.0, 0.5], [0.45, 1.35], [1.0, 2.8]])
	sm.color_ramp = _gradient_tex([
		[0.0, Color(0.34, 0.28, 0.24, 0.0)],
		[0.14, Color(0.32, 0.27, 0.24, 0.46)],
		[0.62, Color(0.27, 0.25, 0.24, 0.28)],
		[1.0, Color(0.24, 0.23, 0.23, 0.0)],
	])
	sm.angle_min = -180.0
	sm.angle_max = 180.0
	sm.turbulence_enabled = true
	sm.turbulence_noise_strength = 0.42 * size
	sm.turbulence_noise_scale = 1.5
	sm.turbulence_influence_min = 0.08
	sm.turbulence_influence_max = 0.24
	var smoke := _make_particles("Fum", Vector3(0.0, 1.15 * size, 0.0),
		SMOKE_AMOUNT, SMOKE_LIFETIME, sm, 0.62 * size,
		_particle_material(false, Color(0.62, 0.56, 0.52, 0.72)),
		AABB(Vector3(-3.5, -0.4, -3.5) * size, Vector3(7.0, 8.5, 7.0) * size))
	root.add_child(smoke, true)
	smoke.position = pos + Vector3(0.0, 1.15 * size, 0.0)


static func _make_particles(node_name: String, pos: Vector3, amount: int,
		lifetime: float, process: ParticleProcessMaterial, quad_size: float,
		material: StandardMaterial3D, aabb: AABB) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = node_name
	p.position = pos
	p.amount = amount
	p.lifetime = lifetime
	p.preprocess = lifetime
	p.randomness = 0.55
	p.process_material = process
	p.visibility_aabb = aabb
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad := QuadMesh.new()
	quad.size = Vector2(quad_size, quad_size)
	quad.material = material
	p.draw_pass_1 = quad
	return p
