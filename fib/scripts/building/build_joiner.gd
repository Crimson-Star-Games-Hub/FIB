extends RefCounted
## Fuster de `BuildStructures`: acumula taulons i claus i en fa una sola malla,
## amb una superfície per material. Al color de vèrtex hi va el desgast que
## llegeix `hero_pbr`: R aresta, G brutícia, B to del tauló i A oclusió.

const BOARD := &"MAT_ScrapBoard"
const PAINTED := &"MAT_ScrapPainted"
const FRAME := &"MAT_ScrapFrame"
const IRON := &"MAT_FnIron"
## Fusta recuperada: la dels kits de mobles és envernissada i aquí quedaria nova.
const WOODS := {
	BOARD: {
		"folder": "wood066", "tint": Color(0.385, 0.312, 0.252), "roughness": 0.9, "uv_scale": 0.8, "normal": 1.2,
		"edge_color": Color(0.52, 0.45, 0.36), "edge_roughness": 0.9, "edge_strength": 0.6,
		"grime_color": Color(0.09, 0.07, 0.05), "grime_amount": 0.7, "variation": 0.36, "streak": 0.15, "low_damp": 0.15,
	},
	PAINTED: {
		"folder": "wood060", "tint": Color(0.44, 0.425, 0.35), "roughness": 0.8, "uv_scale": 0.7, "normal": 0.6,
		"edge_color": Color(0.34, 0.27, 0.20), "edge_roughness": 0.9, "edge_strength": 1.0,
		"grime_color": Color(0.13, 0.10, 0.07), "grime_amount": 0.9, "variation": 0.2, "streak": 0.45, "streak_noise": true,
		"streak_color": Color(0.20, 0.16, 0.115), "low_damp": 0.15,
	},
	FRAME: {
		"folder": "wood066", "tint": Color(0.29, 0.236, 0.19), "roughness": 0.92, "uv_scale": 1.0, "normal": 1.2,
		"edge_color": Color(0.38, 0.32, 0.25), "edge_roughness": 0.92, "edge_strength": 0.5,
		"grime_color": Color(0.05, 0.04, 0.03), "grime_amount": 0.7, "variation": 0.3, "streak": 0.15, "low_damp": 0.15,
	},
}

const BEVEL := 0.004
const BOARD_WIDTH := Vector2(0.10, 0.19)
const BOARD_GAP := Vector2(0.003, 0.009)
## Els taulons no sobresurten tots igual: com a molt, això cap endins.
const BOARD_UNEVEN := 0.006
const NAIL_RADIUS := 0.0055
const NAIL_HEIGHT := 0.002
const NAIL_SIDES := 6

static var _nail_arrays: Array = []
static var _materials: Dictionary = {}

var rng := RandomNumberGenerator.new()
## S'aplica a tot el que s'hi afegeix.
var place := Transform3D.IDENTITY
var _parts: Dictionary = {}


func _init(seed_value: int) -> void:
	rng.seed = seed_value


## Tauló entre dues cantonades. `shade` és l'oclusió i `grime`, la brutícia.
func board(mat: StringName, lo: Vector3, hi: Vector3, bevel := BEVEL, shade := 1.0,
		grime := 0.12, front_shade := -1.0) -> void:
	beam(mat, hi - lo, Transform3D(Basis.IDENTITY, (lo + hi) * 0.5), bevel, shade, grime, front_shade)


## Tac quadrat centrat a l'eix.
func block(mat: StringName, half: float, y0: float, y1: float, bevel: float) -> void:
	board(mat, Vector3(-half, y0, -half), Vector3(half, y1, half), bevel)


## Tauló de qualsevol orientació. La veta segueix el costat més llarg.
func beam(mat: StringName, size: Vector3, xform: Transform3D, bevel: float, shade := 1.0,
		grime := 0.12, front_shade := -1.0) -> void:
	var arrays := WoodGrain.oriented(MeshFactory.beveled_box(size.snappedf(0.001), bevel), 0) \
		.surface_get_arrays(0)
	_append(mat, arrays, place * xform, shade, grime, front_shade)


## Falca (rampa): perfil triangular entre `low` i `high`, en (z, y).
func wedge(mat: StringName, x0: float, x1: float, low: Vector2, high: Vector2) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a := Vector3(0, low.y, low.x)
	var b := Vector3(0, high.y, high.x)
	var c := Vector3(0, low.y, high.x)
	var l := Vector3(x0, 0, 0)
	var r := Vector3(x1, 0, 0)
	var up := Vector3(0, a.z - b.z, b.y - a.y).normalized()
	MeshFactory._add_tri(st, a + l, b + l, c + l, Vector3.LEFT)
	MeshFactory._add_tri(st, a + r, b + r, c + r, Vector3.RIGHT)
	MeshFactory._add_polygon(st, [a + l, a + r, b + r, b + l], up, Vector3.ONE, 1)
	MeshFactory._add_polygon(st, [b + l, b + r, c + r, c + l], Vector3.FORWARD, Vector3.ONE, 2)
	_append(mat, WoodGrain.oriented(st.commit(), 0).surface_get_arrays(0), place, 1.0, 0.3, -1.0)


## Taulons drets de cap a cap de `rect` (pla XY), entre `z0` i `z1`.
## Opcions: `mat`, `width`, `gap`, `uneven`, `painted` i `splice`
## (probabilitats), `nails` (distància dels claus al cap), `front_shade`, `grime`.
func cladding(rect: Rect2, z0: float, z1: float, opts := {}) -> void:
	var widths: Vector2 = opts.get("width", BOARD_WIDTH)
	var gaps: Vector2 = opts.get("gap", BOARD_GAP)
	var x := rect.position.x
	while x < rect.end.x - 0.001:
		var width := snappedf(rng.randf_range(widths.x, widths.y), 0.005)
		var gap := snappedf(rng.randf_range(gaps.x, gaps.y), 0.001)
		# L'última arriba just al límit, sense deixar un llistó ridícul.
		if rect.end.x - x - width - gap < widths.x * 0.75:
			width = rect.end.x - x
		var front := z1 - snappedf(rng.randf_range(0.0, float(opts.get("uneven", BOARD_UNEVEN))), 0.001)
		var cuts: Array = [rect.position.y, rect.end.y]
		if rng.randf() < float(opts.get("splice", 0.0)):
			cuts.insert(1, snappedf(lerpf(rect.position.y, rect.end.y, rng.randf_range(0.25, 0.75)), 0.01))
		for i in cuts.size() - 1:
			var mat: StringName = opts.get("mat", BOARD)
			if rng.randf() < float(opts.get("painted", 0.0)):
				mat = PAINTED
			var y0: float = cuts[i] + (0.002 if i > 0 else 0.0)
			var y1: float = cuts[i + 1] - (0.002 if i < cuts.size() - 2 else 0.0)
			board(mat, Vector3(x, y0, z0), Vector3(x + width, y1, front), BEVEL, 1.0,
				float(opts.get("grime", 0.12)), float(opts.get("front_shade", -1.0)))
			if opts.has("nails"):
				var inset: float = opts["nails"]
				for y in [y0 + inset, y1 - inset]:
					for nx in [x + width * 0.22, x + width * 0.78]:
						nail(Vector3(nx + rng.randf_range(-0.006, 0.006), y + rng.randf_range(-0.01, 0.01),
							front), Vector3.BACK)
		x += width + gap


## Cabota de clau que surt de `pos` cap a `normal`.
func nail(pos: Vector3, normal: Vector3) -> void:
	if _nail_arrays.is_empty():
		_nail_arrays = WoodGrain.oriented(_nail_mesh(), 0).surface_get_arrays(0)
	var up := Vector3.RIGHT if absf(normal.y) > 0.5 else Vector3.UP
	_append(IRON, _nail_arrays, place * Transform3D(Basis.looking_at(-normal, up), pos), 1.0, 0.3, -1.0)


static func _nail_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3.BACK * NAIL_HEIGHT
	for i in NAIL_SIDES:
		var a := Vector3.RIGHT.rotated(Vector3.BACK, TAU * i / NAIL_SIDES) * NAIL_RADIUS
		var b := Vector3.RIGHT.rotated(Vector3.BACK, TAU * (i + 1) / NAIL_SIDES) * NAIL_RADIUS
		MeshFactory._add_tri(st, top, top + a * 0.75, top + b * 0.75, Vector3.BACK)
		MeshFactory._add_polygon(st, [a, b, top + b * 0.75, top + a * 0.75],
			((a + b).normalized() + Vector3.BACK * 0.4).normalized(), Vector3.ONE, 1)
	return st.commit()


func _append(mat: StringName, src: Array, xform: Transform3D, shade: float, grime: float,
		front_shade: float) -> void:
	if not _parts.has(mat):
		_parts[mat] = [PackedVector3Array(), PackedVector3Array(), PackedFloat32Array(),
			PackedColorArray(), PackedVector2Array(), PackedInt32Array()]
	var part: Array = _parts[mat]
	var base := (part[0] as PackedVector3Array).size()
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
	var tangents: PackedFloat32Array = src[Mesh.ARRAY_TANGENT]
	var uvs: PackedVector2Array = src[Mesh.ARRAY_TEX_UV]
	# Cada tauló surt d'un tros diferent de la textura i té el seu to.
	var shift := Vector2(rng.randf(), rng.randf()) * 3.0
	var tone := rng.randf()
	var dirt := grime + rng.randf_range(0.0, 0.12)
	for i in verts.size():
		var n := normals[i]
		var flat := absf(n[n.abs().max_axis_index()]) > 0.99
		var p := xform * verts[i]
		part[0].append(p)
		part[1].append((xform.basis * n).normalized())
		var t := (xform.basis * Vector3(tangents[i * 4], tangents[i * 4 + 1], tangents[i * 4 + 2])).normalized()
		part[2].append_array([t.x, t.y, t.z, tangents[i * 4 + 3]])
		part[3].append(Color(0.04 if flat else 0.6, clampf(dirt + 0.35 * (1.0 - p.y / 0.8), dirt, 0.9), tone,
			front_shade if front_shade >= 0.0 and n.z > 0.5 else shade))
		part[4].append(uvs[i] + shift)
	for i in src[Mesh.ARRAY_INDEX]:
		part[5].append(base + i)


func commit() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	for mat in _parts:
		var part: Array = _parts[mat]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = part[0]
		arrays[Mesh.ARRAY_NORMAL] = part[1]
		arrays[Mesh.ARRAY_TANGENT] = part[2]
		arrays[Mesh.ARRAY_COLOR] = part[3]
		arrays[Mesh.ARRAY_TEX_UV] = part[4]
		arrays[Mesh.ARRAY_INDEX] = part[5]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(mesh.get_surface_count() - 1,
			_material(mat))
	return mesh


static func _material(mat: StringName) -> Material:
	if not _materials.has(mat):
		var source: Material = PbrShaderMaterial.make(mat, WOODS[mat]) if WOODS.has(mat) \
			else RasoMaterialLibrary.get_material(mat)
		_materials[mat] = WoodGrain.material_for(source)
	return _materials[mat]
