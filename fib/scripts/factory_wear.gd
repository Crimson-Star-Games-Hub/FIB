class_name FactoryWear
extends RefCounted
## Desgast de les tres fàbriques bessones: regalims de
## rovell sota els finestrals, humitat, oli, sutge, gel i tints. Tot són decals
## (`DecalDresser`) que es fonen amb la paret; el que cobreix superfícies
## senceres ja ho fan els materials de `FactoryFinishes`. A terra hi ha, a més,
## vidres, engrunes i retalls.

const INNER_X := FactoryLayout.INNER_X
const INNER_Z := FactoryLayout.INNER_Z
const SERVICE_FACE := FactoryLayout.SERVICE_Z + FactoryLayout.WALL_T * 0.5
const TECH_X0 := FactoryLayout.TECH_X + FactoryLayout.WALL_T * 0.5
const THEME_SEEDS := {"conserves": 2101, "hierros": 2102, "textiles": 2103}
const GLASS_SHARDS := 9
const CRUMBS := 11

## Cares de paret: [normal cap a dins, coordenada de la cara, eix lliure].
const WALLS := {
	"est": [Vector3.LEFT, INNER_X], "oest": [Vector3.RIGHT, -INNER_X],
	"sud": [Vector3.FORWARD, INNER_Z], "serveis": [Vector3.BACK, SERVICE_FACE],
}

var _b: FactoryBuilder
var _theme: String
var _rng := RandomNumberGenerator.new()
var _root: Node3D


func _init(builder: FactoryBuilder, theme: String) -> void:
	_b = builder
	_theme = theme
	_rng.seed = int(THEME_SEEDS.get(theme, 2100))


func build(parent: Node3D) -> void:
	_root = Node3D.new()
	_root.name = "Desgast"
	parent.add_child(_root)
	_rust_streaks()
	_floor_stains()
	_glass_shards()
	_debris_chips()
	match _theme:
		"conserves":
			_conserves_wear()
		"hierros":
			_hierros_wear()
		"textiles":
			_textiles_wear()


## Decal de paret; `along` és la X o la Z segons la cara.
func _wall(face: String, kind: String, along: float, y: float, size: Vector2, tint: Variant = null) -> void:
	var spec: Array = WALLS[face]
	var normal: Vector3 = spec[0]
	var pos := Vector3(float(spec[1]), y, along) if absf(normal.x) > 0.5 else Vector3(along, y, float(spec[1]))
	_root.add_child(DecalDresser.make_wall(kind, pos, normal, size, 0.0, {} if tint == null else {"tint": tint}))


## Regalims a sota de cada finestral.
func _rust_streaks() -> void:
	for face in ["est", "oest"]:
		for z in [-2.0, 2.0, 6.0]:
			for side in [-1.0, 1.0]:
				_streak(face, z + side * _rng.randf_range(0.7, 1.35), 6.15)
	for x in [-12.4, -7.5, 7.5, 12.4]:
		_streak("sud", x + _rng.randf_range(-1.2, 1.2), 6.65)
	for x in [-13.4, -5.2, 5.1, 12.2]:
		_wall("serveis", "damp_streak", x, 5.4, Vector2(0.9, 2.3))


func _streak(face: String, along: float, top: float) -> void:
	var h := _rng.randf_range(1.3, 2.6)
	_wall(face, "rust_streak", along, top - h * 0.5, Vector2(_rng.randf_range(0.45, 0.85), h))


func _floor_stains() -> void:
	for s in [[Vector3(-11.6, 0, 0.2), Vector2(1.5, 1.1), "oil_stain", 0.3], [Vector3(9.2, 0, 0.4), Vector2(1.7, 1.2), "oil_stain", 0.5],
			[Vector3(-1.8, 0, 4.8), Vector2(1.6, 1.2), "puddle", 0.6], [Vector3(-9.4, 0, 8.6), Vector2(1.6, 1.0), "oil_stain", 0.2],
			[Vector3(4.2, 0, -2.6), Vector2(1.2, 1.0), "puddle", 0.8], [Vector3(0.4, 0, -7.6), Vector2(1.9, 1.5), "oil_stain", 1.1]]:
		_stain(s[0], s[1], s[2], s[3])


func _stain(pos: Vector3, size: Vector2, kind: String, yaw := 0.0) -> void:
	_b.floor_stain(pos, Vector3(size.x, 0.0, size.y), kind, yaw, _root)


## Triangles de vidre al peu dels finestrals, en una sola malla per grup.
func _glass_shards() -> void:
	for c in [Vector3(-7.4, 0, 9.2), Vector3(12.4, 0, 9.3), Vector3(14.2, 0, -2.0), Vector3(-14.1, 0, 2.2)]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(GLASS_SHARDS):
			var center := Vector3(_rng.randf_range(-0.7, 0.7), 0.009 + 0.0012 * i, _rng.randf_range(-0.35, 0.35))
			var turn := _rng.randf_range(0.0, TAU)
			var size := _rng.randf_range(0.04, 0.17)
			for k in range(3):
				var a := turn - k * _rng.randf_range(1.7, 2.3)
				st.set_uv(Vector2(cos(a), sin(a)))
				st.add_vertex(center + Vector3(cos(a), 0.0, sin(a)) * size)
		st.generate_normals()
		st.generate_tangents()
		_mesh(st.commit(), c, _b.mat("glass"), "Vidres")


## Engrunes de maó i guix a les vores de la nau.
func _debris_chips() -> void:
	var bits := MeshFactory.box(Vector3(0.12, 0.06, 0.09))
	for i in range(CRUMBS):
		for side in [-1.0, 1.0]:
			var pos := Vector3(side * _rng.randf_range(14.25, 14.5), 0.03, _rng.randf_range(-4.2, 9.2))
			var mi := _mesh(bits, pos, _b.mat("brick" if i % 3 else "concrete"), "Engruna")
			mi.rotation = Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(0.0, TAU), _rng.randf_range(-0.2, 0.2))
			mi.scale = Vector3.ONE * _rng.randf_range(0.45, 1.15)


func _mesh(mesh: Mesh, pos: Vector3, mat: Material, node_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root.add_child(mi)
	return mi


## Cambra freda amb gel, salmorra a la nau i peix podrit.
func _conserves_wear() -> void:
	for s in [[Vector3(7.8, 0, -7.4), Vector2(2.2, 1.5), "frost", 0.3], [Vector3(12.9, 0, -6.9), Vector2(1.6, 1.2), "frost", -0.2],
			[Vector3(5.5, 0, -8.4), Vector2(1.4, 1.0), "frost", 0.6], [Vector3(12.3, 0, 3.0), Vector2(2.2, 1.5), "concrete_wet", 0.2],
			[Vector3(11.6, 0, 6.2), Vector2(2.0, 1.3), "concrete_wet", -0.3], [Vector3(5.9, 0, 0.8), Vector2(1.7, 1.2), "oil_stain", -0.1],
			[Vector3(0.4, 0, 7.4), Vector2(2.0, 1.2), "rust_wash", 0.1], [Vector3(-7.0, 0, 5.6), Vector2(2.4, 1.3), "concrete_wet", 0.2]]:
		_stain(s[0], s[1], s[2], s[3])
	_litter(["paper", "cream"], Rect2(7.0, -4.2, 4.2, 1.0), 12, Vector2(0.21, 0.14))


## Sutge de la forja i oli de la premsa.
func _hierros_wear() -> void:
	for s in [[Vector3(10.9, 0, 2.4), Vector2(2.6, 3.0), "burn_mark", 0.1], [Vector3(10.6, 0, 4.6), Vector2(2.0, 1.8), "burn_mark", 0.4],
			[Vector3(8.3, 0, -1.0), Vector2(2.6, 2.1), "oil_stain", 0.2], [Vector3(7.1, 0, 6.4), Vector2(1.6, 1.1), "oil_stain", -0.4],
			[Vector3(-8.2, 0, 2.7), Vector2(1.8, 1.5), "burn_mark", 0.3], [Vector3(7.7, 0, -8.4), Vector2(1.9, 1.3), "oil_stain", 0.3],
			[Vector3(11.2, 0, -6.0), Vector2(1.4, 1.1), "oil_stain", -0.2]]:
		_stain(s[0], s[1], s[2], s[3])
	for z in [1.0, 3.6]:
		_wall("est", "damp_stain", z, 5.0, Vector2(2.2, 3.0), Color(0.03, 0.028, 0.026))
	_litter(["iron", "rust"], Rect2(-9.2, 0.8, 3.0, 2.4), 14, Vector2(0.10, 0.035))
	_litter(["iron", "rust"], Rect2(6.0, -9.0, 4.0, 3.0), 12, Vector2(0.12, 0.04))


## Tints de la tintoreria, floridura i retalls de roba.
func _textiles_wear() -> void:
	for s in [[Vector3(6.2, 0, -6.4), Vector2(1.9, 1.4), "dye_red", 0.2], [Vector3(9.8, 0, -6.1), Vector2(1.8, 1.2), "dye_blue", -0.3],
			[Vector3(10.1, 0, -8.5), Vector2(1.4, 1.1), "dye_red", 0.5], [Vector3(9.2, 0, -4.3), Vector2(1.2, 0.9), "dye_blue", 0.4],
			[Vector3(-13.6, 0, 8.4), Vector2(1.9, 1.4), "mould", 0.2], [Vector3(6.4, 0, 3.4), Vector2(4.2, 3.4), "puddle", -0.4],
			[Vector3(9.6, 0, 7.8), Vector2(2.2, 1.6), "mould", 0.1], [Vector3(3.0, 0, 6.0), Vector2(2.0, 1.4), "mould", 1.0]]:
		_stain(s[0], s[1], s[2], s[3])
	for spec in [["oest", 8.7, 0.9], ["est", 8.6, 1.0], ["est", 5.8, 0.8]]:
		_wall(spec[0], "moss_patch", spec[1], spec[2], Vector2(1.5, 1.5))
	_litter(["fabric_red", "fabric_blue", "fabric_cream"], Rect2(-12.5, -4.2, 25.0, 13.0), 22, Vector2(0.21, 0.13))


## Papers, encenalls o retalls escampats dins d'un rectangle de terra.
func _litter(kinds: Array, area: Rect2, count: int, size: Vector2) -> void:
	for i in range(count):
		var s := size * _rng.randf_range(0.6, 1.3)
		var pos := Vector3(_rng.randf_range(area.position.x, area.end.x), 0.0085 + 0.0009 * i, _rng.randf_range(area.position.y, area.end.y))
		var mi := _mesh(_scrap(s), pos, _b.mat(String(kinds[i % kinds.size()])), "Retall")
		mi.rotation.y = _rng.randf_range(0.0, TAU)


## Full o retall amb les puntes una mica aixecades.
func _scrap(size: Vector2) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array[Vector3] = []
	for j in range(4):
		for i in range(4):
			var u := i / 3.0 - 0.5
			var v := j / 3.0 - 0.5
			grid.append(Vector3(u * size.x + _rng.randf_range(-0.03, 0.03) * size.x, _rng.randf_range(0.0, 0.05) * size.x * (absf(u) + absf(v)) * 2.0,
				v * size.y + _rng.randf_range(-0.05, 0.05) * size.y))
	for j in range(3):
		for i in range(3):
			var k := j * 4 + i
			for q in [k, k + 1, k + 5, k, k + 5, k + 4]:
				st.set_uv(Vector2(grid[q].x, grid[q].z))
				st.add_vertex(grid[q])
	st.generate_normals()
	st.generate_tangents()
	return st.commit()
