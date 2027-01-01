extends RefCounted
## **Horta i serra** que tanquen Ciudad Caos pel sud quan el districte ja és
## acabat: bancals de terra, tarongers mig secs i la Cresta del Gallo amb relleu
## suau. Sense col·lisions; només es veu de lluny.

const SIERRA := preload("res://shaders/far_sierra.gdshader")
const PLANTS := preload("res://scripts/caos_plants.gd")

const EARTH := Color(0.47, 0.36, 0.23)
const DRY_LEAF := Color(0.38, 0.33, 0.17)
const GREEN_LEAF := Color(0.23, 0.29, 0.13)
const DEAD_SHARE := 0.45
const SKIP := 0.22
const ROAD_HALF := 7.0
const SIDES := 7
const SIERRA_ROWS := 14
const SIERRA_STEPS := 320
const RIDGE := 15.0


## Tarongers en fileres, amb el camí de la carretera lliure.
static func grove(mesh, rng: RandomNumberGenerator, z0: float, half_x: float, depth: float, step: float,
		pause := Callable()) -> void:
	var x := -half_x
	while x <= half_x:
		if pause.is_valid():
			await pause.call()
		var z := z0
		while z < z0 + depth:
			var pos := Vector3(x + rng.randf_range(-0.7, 0.7), -0.15, z + rng.randf_range(-0.7, 0.7))
			var size := rng.randf_range(1.2, 2.1)
			var dead := rng.randf() < DEAD_SHARE
			var skip := rng.randf() < SKIP
			if not skip and absf(pos.x) > ROAD_HALF:
				_tree(mesh, pos, size, dead, rng)
			z += step
		x += step


static func _tree(mesh, pos: Vector3, size: float, dead: bool, rng: RandomNumberGenerator) -> void:
	var trunk := size * 0.55
	mesh.rod(&"obra", pos, pos + Vector3.UP * (trunk + 0.3), 0.10, PLANTS.BARK, 5)
	if dead:
		for i in 5:
			var a := TAU * i / 5.0 + rng.randf()
			mesh.rod(&"obra", pos + Vector3.UP * trunk, pos + Vector3(cos(a) * size * 0.7, trunk + size * rng.randf_range(0.5, 1.0), sin(a) * size * 0.7), 0.045, PLANTS.BARK, 4)
		return
	var color := GREEN_LEAF.lerp(DRY_LEAF, rng.randf())
	var rings: Array = []
	for k: Array in [[0.0, 0.45], [0.35, 1.0], [0.85, 0.92], [1.25, 0.50], [1.40, 0.08]]:
		var ring: Array = []
		var lift := pos + Vector3.UP * (trunk + float(k[0]) * size)
		for j in SIDES:
			var a := TAU * j / SIDES
			ring.append(lift + Vector3(cos(a), 0.0, sin(a)) * size * float(k[1]) * rng.randf_range(0.78, 1.15))
		rings.append(ring)
	rings.reverse()
	mesh.loft(&"obra", rings, color)


## Serra de carena irregular amb barrancs: malla llisa de `SIERRA_ROWS` files.
static func sierra(root: Node3D, material: Material, radius: float, depth: float, height: Vector2, arc: float) -> void:
	place_sierra(root, material, sierra_arrays(radius, depth, height, arc))


## Malla de la serra. Només dades: es pot calcular en un altre fil.
static func sierra_arrays(radius: float, depth: float, height: Vector2, arc: float) -> Array:
	var noise := FastNoiseLite.new()
	noise.seed = 1905
	noise.frequency = 1.0
	noise.fractal_octaves = 4
	var gully := FastNoiseLite.new()
	gully.seed = 1906
	gully.frequency = 1.0
	gully.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	gully.fractal_octaves = 3
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	for i in SIERRA_STEPS + 1:
		var a := lerpf(-arc, arc, float(i) / SIERRA_STEPS)
		var fade := smoothstep(0.0, 0.18, 1.0 - absf(a) / arc)
		var crest := lerpf(height.x, height.y, clampf(noise.get_noise_1d(a * 2.6) * 0.9 + 0.5, 0.0, 1.0)) * fade
		var dir := Vector3(sin(a), 0.0, cos(a))
		for k in SIERRA_ROWS + 1:
			var t := float(k) / SIERRA_ROWS
			var cut := gully.get_noise_2d(a * 7.0, t * 0.9) * RIDGE * sin(PI * minf(t * 0.8 + 0.1, 1.0)) * fade
			cut += gully.get_noise_2d(a * 24.0, t * 2.6 + 9.0) * RIDGE * 0.35 * sin(PI * t) * fade
			st.set_uv(Vector2(a * 64.0, t * 6.0))
			st.add_vertex(dir * (radius + depth * t - cut * 0.8) + Vector3.UP * (-2.0 + crest * pow(t, 0.85) + cut * t * 0.55))
	for i in SIERRA_STEPS:
		for k in SIERRA_ROWS:
			var a0 := i * (SIERRA_ROWS + 1) + k
			var b0 := a0 + SIERRA_ROWS + 1
			for index: int in [a0, b0, a0 + 1, b0, b0 + 1, a0 + 1]:
				st.add_index(index)
	st.generate_normals()
	st.generate_tangents()
	return st.commit_to_arrays()


## Roca, matoll i boirina de la distància. `snow`: part de l'alçada on comença la neu (més d'1, sense neu).
static func sierra_material(haze: Color, top: float, snow := 2.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = SIERRA
	mat.resource_name = "SerraLlunyana"
	mat.set_shader_parameter("mask", CityMaterialLibrary.DECAY_MASK)
	mat.set_shader_parameter("haze", haze)
	mat.set_shader_parameter("top", top)
	mat.set_shader_parameter("snow", snow)
	return mat


static func place_sierra(root: Node3D, material: Material, arrays: Array) -> void:
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = "Sierra"
	mi.mesh = mesh
	mi.material_override = material
	root.add_child(mi)
