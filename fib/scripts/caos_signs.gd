extends RefCounted
## Rètols d'El Ensanche 2.0, tots en un sol atles (`tools/make_caos_textures.ps1`).
## Són comerços inventats i en castellà. Cada rètol és una planxa amb gruix i una
## cara 4 mm per davant, marcada amb `sign_text` per a les auditories.

const SIZE := 2048.0
const TEXTS: Array[String] = [
	"Bar El Limonar", "FARMACIA", "Mercería Paquita", "ELECTRODOMÉSTICOS SEGURA",
	"ZAPATERÍA BELMONTE", "Cafetería Trafalgar", "ULTRAMARINOS EL HUERTANO", "Peluquería Loli",
	"AUTOESCUELA VEGA", "Ferretería Sureste", "RECREATIVOS JÚPITER", "MUEBLES LA HUERTA",
	"ÓPTICA LEVANTE", "PENSIÓN CARMEN", "Panadería San Blas", "CAJA DE AHORROS DE LA VEGA",
]
const BLADES: Array[String] = ["BAR", "+", "HOTEL", "CAFÉ", "P", "PAN", "FOTO", "24 H"]
const PLATES: Array[String] = [
	"AVENIDA DE LA RECONSTRUCCIÓN", "PLAZA DE LA RECONSTRUCCIÓN", "PASEO DE LOS NARANJOS",
	"CALLE DEL INGENIERO", "CALLE DE LA ACEQUIA", "CALLE DE LA ESTACIÓN", "CALLE DEL AZAHAR",
	"CALLE DEL TRANVÍA",
]
const WIDE := {
	"1 PLAZA CIRCULAR": Rect2(0, 1856, 1024, 96), "TRANVÍA DE LEVANTE": Rect2(0, 1952, 1024, 96),
	"LA COLONIA": Rect2(1024, 1856, 1024, 96), "EDIFICIO AZAHAR": Rect2(1024, 1952, 1024, 96),
}
const FACE_GAP := 0.004
const PLATE_COLOR := Color(0.24, 0.22, 0.20)


static func rect_of(text: String) -> Rect2:
	if WIDE.has(text):
		return WIDE[text]
	var i := TEXTS.find(text)
	if i >= 0:
		return Rect2(1024 * (i % 2), 160 * (i / 2), 1024, 160)
	i = BLADES.find(text)
	if i >= 0:
		return Rect2(256 * i, 1280, 256, 256)
	i = PLATES.find(text)
	return Rect2(512 * (i % 4), 1536 + 160 * (i / 4), 512, 160) if i >= 0 else Rect2()


## Rètol pla de `width` metres centrat a `pos`, orientat amb `basis` (+Z endavant).
static func place(parent: Node3D, mesh, text: String, pos: Vector3, basis: Basis, width: float,
		depth := 0.08) -> float:
	var rect := rect_of(text)
	var height := width * rect.size.y / rect.size.x
	if mesh != null:
		mesh.box(&"metall", pos, Vector3(width + 0.06, height + 0.06, depth), PLATE_COLOR, basis)
	_face(parent, text, rect, pos + basis.z * (depth * 0.5 + FACE_GAP), basis, width, height)
	return height


## Banderola de dues cares, perpendicular a la façana.
static func blade(parent: Node3D, mesh, text: String, pos: Vector3, basis: Basis, size: float) -> void:
	var turned := Basis(-basis.z, basis.y, basis.x)
	mesh.box(&"metall", pos, Vector3(size + 0.05, size + 0.05, 0.12), PLATE_COLOR, turned)
	mesh.box(&"metall", pos - basis.z * (size * 0.5 + 0.12), Vector3(0.05, 0.05, 0.30), PLATE_COLOR, basis)
	for k: float in [1.0, -1.0]:
		var face := Basis(turned.x * k, turned.y, turned.z * k)
		_face(parent, text, rect_of(text), pos + face.z * (0.06 + FACE_GAP), face, size, size)


static func _face(parent: Node3D, text: String, rect: Rect2, pos: Vector3, basis: Basis,
		width: float, height: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Mig píxel endins: el filtratge no agafa el rètol del costat.
	var uv0 := (rect.position + Vector2(3, 3)) / SIZE
	var uv1 := (rect.end - Vector2(3, 3)) / SIZE
	for k in 4:
		var sx := 1.0 if k in [1, 2] else -1.0
		var sy := 1.0 if k >= 2 else -1.0
		st.set_normal(Vector3.BACK)
		st.set_tangent(Plane(1, 0, 0, 1))
		st.set_uv(Vector2(uv1.x if sx > 0.0 else uv0.x, uv0.y if sy > 0.0 else uv1.y))
		st.add_vertex(Vector3(sx * width * 0.5, sy * height * 0.5, 0.0))
	for i: int in [0, 3, 2, 0, 2, 1]:
		st.add_index(i)
	var mi := MeshInstance3D.new()
	mi.name = "Retol"
	mi.mesh = st.commit()
	mi.material_override = preload("res://scripts/caos_facade_materials.gd").pieces()[&"retol"]
	mi.transform = Transform3D(basis, pos)
	mi.set_meta(&"sign_text", text)
	parent.add_child(mi)
