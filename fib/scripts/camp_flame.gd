extends Node3D
## Flama animada del **Camp dels Vàndalos**: cinc llengües de foc en malles
## teardrop amb `shaders/camp_flame.gdshader`, que onegen, lampegen i es
## trenquen per la punta amb `TIME`. El node té script perquè `StaticBatcher`
## no el fusioni i la flama es pugui moure a cada fotograma.
##
## `camp_fire.add_flame()` instancia aquest script sota les fogueres, torxes i
## brasers; la llum càlida i les brases/fum viuen a `camp_fire.gd`.

const FLAME_SHADER := preload("res://shaders/camp_flame.gdshader")
const TONGUES := 5
const RING_SEGMENTS := 10

@export var flame_height := 1.0
@export var flame_width := 0.36
@export var intensity := 2.7
@export var seed_offset := 0.0

var _built := false


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	var rng := RandomNumberGenerator.new()
	rng.seed = int(absf(seed_offset) * 997.0) + 17
	# Llengua central alta i quatre llengües laterals separades, més baixes i
	# tombades cap enfora: així es llegeix una flama de múltiples puntes.
	var specs := [
		[Vector3(0.0, 0.0, 0.0), 0.94, 0.62, 0.0, 2.0],
		[Vector3(0.76, 0.0, 0.12), 0.60, 0.46, 0.9, 2.3],
		[Vector3(-0.74, 0.0, 0.06), 0.56, 0.44, 1.9, 2.1],
		[Vector3(0.10, 0.0, -0.72), 0.54, 0.42, 2.8, 2.5],
		[Vector3(-0.14, 0.0, 0.66), 0.68, 0.46, 3.7, 2.2],
	]
	for i in range(mini(TONGUES, specs.size())):
		var spec: Array = specs[i]
		var off: Vector3 = spec[0]
		var hf: float = float(spec[1])
		var wf: float = float(spec[2])
		var w := flame_width * wf
		var h := flame_height * hf
		var mi := MeshInstance3D.new()
		mi.name = "Llengua%d" % i
		mi.mesh = _tongue_mesh(w, h)
		mi.position = Vector3(off.x * flame_width, 0.0, off.z * flame_width)
		mi.rotation.y = float(i) * 1.37 + rng.randf_range(-0.25, 0.25)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-flame_width * 2.6, -0.15, -flame_width * 2.6),
			Vector3(flame_width * 5.2, flame_height * 1.6 + 0.3, flame_width * 5.2))
		var mat := ShaderMaterial.new()
		mat.shader = FLAME_SHADER
		mat.set_shader_parameter("phase", float(spec[3]) + rng.randf_range(-0.2, 0.2))
		mat.set_shader_parameter("speed", float(spec[4]))
		mat.set_shader_parameter("bend", 0.14 + 0.045 * float(i % 2))
		mat.set_shader_parameter("intensity", intensity * (1.0 if i == 0 else 0.82))
		mat.set_shader_parameter("seed", rng.randf_range(0.1, 0.95))
		mi.material_override = mat
		add_child(mi)


## Malla teardrop (base arrodonida, panxa i punta tancada) en Y=0..h.
func _tongue_mesh(width: float, height: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 10
	var grid: Array = []
	for r in range(rings + 1):
		var v := float(r) / float(rings)
		# Perfil de gota: panxa cap a un terç de l'alçada i punta fina.
		var belly := sin(pow(v, 0.62) * PI)
		var radius := width * (0.96 * belly + 0.03) * (1.0 - 0.32 * v)
		if r == 0 or r == rings:
			radius = 0.002
		var y := v * height
		var ring: Array = []
		for s in range(RING_SEGMENTS + 1):
			var u := float(s) / float(RING_SEGMENTS)
			var a := u * TAU
			ring.append(Vector3(cos(a) * radius, y, sin(a) * radius))
		grid.append(ring)
	for r in range(rings):
		var a: Array = grid[r]
		var b: Array = grid[r + 1]
		for s in range(RING_SEGMENTS):
			var a0: Vector3 = a[s]
			var a1: Vector3 = a[s + 1]
			var b0: Vector3 = b[s]
			var b1: Vector3 = b[s + 1]
			var u0 := float(s) / float(RING_SEGMENTS)
			var u1 := float(s + 1) / float(RING_SEGMENTS)
			var v0 := float(r) / float(rings)
			var v1 := float(r + 1) / float(rings)
			_vert(st, a0, u0, v0)
			_vert(st, b0, u0, v1)
			_vert(st, b1, u1, v1)
			_vert(st, a0, u0, v0)
			_vert(st, b1, u1, v1)
			_vert(st, a1, u1, v0)
	st.generate_normals()
	st.generate_tangents()
	return st.commit()


static func _vert(st: SurfaceTool, p: Vector3, u: float, v: float) -> void:
	st.set_uv(Vector2(u, v))
	st.add_vertex(p)
