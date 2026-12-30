class_name WeaponProceduralModels
extends RefCounted
## Models procedurals de reserva per al viewmodel. Només es fan servir si falta el
## GLB d'una arma: totes les equipables tenen model a `HeroWeaponLibrary`.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")


## Afegeix a `parent` el model de reserva de l'arma.
static func build(parent: Node, model_id: StringName, melee: bool) -> void:
	match String(model_id):
		"escopeta_rovell":
			_build_shotgun(parent)
		"arc_voltage":
			_build_arc(parent)
		_:
			if melee:
				_build_generic_melee(parent)
			else:
				_build_generic_gun(parent)


static func _mat(color: Color, roughness: float, metallic: float, seed: int) -> StandardMaterial3D:
	return MaterialFactoryScript.make_material(color, roughness, metallic, 0.6, 3.5, seed)


static func _add_mesh(
	parent: Node,
	mesh: Mesh,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	# L'arma en primera persona no projecta ombra (evita taques estranyes).
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _cyl(top: float, bottom: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = 20
	return c


static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


## Escopeta de canó doble amb culata de fusta.
static func _build_shotgun(parent: Node) -> void:
	var metal := _mat(Color(0.14, 0.13, 0.12), 0.45, 0.8, 131)
	var rust := _mat(Color(0.34, 0.16, 0.09), 0.85, 0.3, 132)
	var wood := _mat(Color(0.30, 0.18, 0.09), 0.55, 0.0, 133)
	# Canons.
	for x in [-0.016, 0.016]:
		_add_mesh(parent, _cyl(0.018, 0.018, 0.62), Vector3(x, 0.020, -0.33), metal, Vector3(PI * 0.5, 0, 0))
	# Caixa de mecanismes i guarda mà.
	_add_mesh(parent, _box(Vector3(0.075, 0.075, 0.22)), Vector3(0, 0.010, -0.10), metal)
	_add_mesh(parent, _box(Vector3(0.080, 0.060, 0.16)), Vector3(0, -0.010, 0.02), rust)
	# Corredora (pump).
	_add_mesh(parent, _box(Vector3(0.070, 0.055, 0.13)), Vector3(0, -0.025, -0.28), wood)
	# Culata.
	_add_mesh(parent, _box(Vector3(0.070, 0.115, 0.30)), Vector3(0, -0.055, 0.20), wood, Vector3(-0.18, 0, 0))


## Arc de voltatge amb anells lluminosos.
static func _build_arc(parent: Node) -> void:
	var metal := _mat(Color(0.16, 0.17, 0.18), 0.4, 0.9, 141)
	var glow := MaterialFactoryScript.make_material(Color(0.30, 0.80, 1.0), 0.3, 0.2, 0.4, 3.0, 142)
	glow.emission_enabled = true
	glow.emission = Color(0.35, 0.85, 1.0)
	glow.emission_energy_multiplier = 2.2
	_add_mesh(parent, _cyl(0.020, 0.024, 0.70), Vector3(0, 0.02, -0.22), metal, Vector3(PI * 0.5, 0, 0))
	for i in range(4):
		_add_mesh(parent, _cyl(0.032, 0.032, 0.022), Vector3(0, 0.02, -0.10 - float(i) * 0.12), glow, Vector3(PI * 0.5, 0, 0))
	# Empunyadura.
	_add_mesh(parent, _box(Vector3(0.042, 0.13, 0.065)), Vector3(0, -0.08, 0.02), metal, Vector3(0.22, 0, 0))
	# Dues pues a la punta.
	for x in [-0.026, 0.026]:
		_add_mesh(parent, _cyl(0.006, 0.004, 0.10), Vector3(x, 0.02, -0.60), glow, Vector3(PI * 0.5, 0, 0))


static func _build_generic_melee(parent: Node) -> void:
	var mat := _mat(Color(0.25, 0.23, 0.20), 0.6, 0.5, 151)
	_add_mesh(parent, _cyl(0.030, 0.025, 0.80), Vector3(0, 0.25, 0), mat)


static func _build_generic_gun(parent: Node) -> void:
	var mat := _mat(Color(0.14, 0.14, 0.15), 0.4, 0.85, 152)
	_add_mesh(parent, _box(Vector3(0.06, 0.07, 0.40)), Vector3(0, 0.0, -0.18), mat)
