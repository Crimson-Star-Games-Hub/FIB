extends RefCounted
## Rètols de Ciudad Caos 2.0, amb un atles per districte: El Ensanche
## (`tools/make_caos_textures.ps1`), El Arrabal (`tools/make_caos_arrabal_textures.ps1`),
## El Casco Viejo (`tools/make_caos_casco_textures.ps1`) i La Estación
## (`tools/make_caos_estacion_textures.ps1`).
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
]
const WIDE := {
	"1 PLAZA CIRCULAR": Rect2(0, 1856, 1024, 96), "TRANVÍA DE LEVANTE": Rect2(0, 1952, 1024, 96),
	"LA COLONIA": Rect2(1024, 1856, 1024, 96), "EDIFICIO AZAHAR": Rect2(1024, 1952, 1024, 96),
	"CASINO": Rect2(1536, 1696, 512, 160),
}
## El Arrabal: la mateixa disposició en un altre atles.
const ARRABAL_TEXTS: Array[String] = [
	"Bar Los Cañizos", "CARNICERÍA HERMANOS NICOLÁS", "TALLERES MULERO", "Frutas La Acequia",
	"PELUQUERÍA MARI CRUZ", "VIDEOCLUB ORIÓN", "ALIMENTACIÓN 24 HORAS", "LOCUTORIO EL PUENTE",
	"KEBAB ORIENTE", "Churrería La Paz", "RECAMBIOS SURESTE", "Peña El Azarbe",
	"ASOCIACIÓN DE VECINOS", "TODO A CIEN", "Droguería Conchi", "BAZAR LEVANTE",
]
const ARRABAL_BLADES: Array[String] = ["KEBAB", "VÍDEO", "TALLER", "CHURROS"]
const ARRABAL_PLATES: Array[String] = ["AVENIDA DE LA FAMA", "PLAZA DEL ARRABAL", "CALLE DEL BARRANCO", "CALLE DE LA POSADA"]
const ARRABAL_WIDE := {
	"26 LA FAMA": Rect2(0, 1856, 1024, 96), "AUTOBUSES DE LA HUERTA": Rect2(0, 1952, 1024, 96),
}
## El Casco Viejo, amb la mateixa disposició.
const CASCO_TEXTS: Array[String] = [
	"CONFITERÍA LA GLORIA", "LIBRERÍA ANTICUARIA BELTRÁN", "JOYERÍA ROSELL", "Abanicos Casa Bernal",
	"Taberna El Rejoneo", "ENCAJES Y MANTILLAS AMPARO", "RELOJERÍA MONTIEL", "SOMBRERERÍA FUENTES",
	"CERERÍA SANTA CLARA", "Café del Cardenal", "SASTRERÍA OLMOS", "BELENES EL ANGELICO",
	"BOTICA DEL COSO", "Bodega La Parra", "NOTARÍA", "CURTIDOS HIJOS DE SEVILLA",
]
const CASCO_BLADES: Array[String] = ["TABERNA", "VINOS", "LIBROS", "HELADOS"]
const CASCO_PLATES: Array[String] = [
	"CALLE MAYOR", "PLAZA DEL CARDENAL", "CALLE DEL COSO", "CALLE DE LAS ADOBERÍAS",
	"PASEO DEL RÍO", "PUENTE DE LOS PELIGROS", "CALLE DE LA CARIDAD", "TRAVESÍA DEL OBISPO",
]
const CASCO_WIDE := {"PASAJE DEL CARDENAL": Rect2(0, 1856, 1024, 96)}
## La Estación: esmalt de la companyia, comerços, horari i matrícules dels vagons.
const ESTACION_TEXTS: Array[String] = [
	"TAQUILLAS", "SALA DE ESPERA", "FACTURACIÓN DE EQUIPAJES", "JEFE DE ESTACIÓN",
	"CONSIGNA", "CANTINA", "PAQUETERÍA EXPRÉS", "Quiosco Levante",
	"PENSIÓN EL VIAJERO", "ULTRAMARINOS EL CARMEN", "Bar La Vía", "LAVANDERÍA LA ESPUMA",
	"CERRAJERÍA SOTO", "MALETAS NAVARRO", "GUARDAMUEBLES LEVANTE", "ACADEMIA DE CONDUCTORES",
]
const ESTACION_BLADES: Array[String] = ["VÍA 1", "VÍA 2", "ESTANCO 14", "BAR LA VÍA"]
const ESTACION_PLATES: Array[String] = [
	"PLAZA DE LA ESTACIÓN", "CALLE DE LA INDUSTRIA", "CALLE DE LOS FERROVIARIOS", "TRAVESÍA DEL MUELLE",
	"LEVANTE 1104", "LEVANTE 2217", "LEVANTE 3051", "LEVANTE 4408",
]
const ESTACION_WIDE := {
	"MURCIA DEL CARMEN": Rect2(0, 1856, 1024, 96), "PROHIBIDO CRUZAR LAS VÍAS": Rect2(0, 1952, 1024, 96),
	"FERROCARRILES DE LEVANTE": Rect2(1024, 1856, 1024, 96), "CARTAGENA MURCIA ALBACETE": Rect2(1024, 1952, 1024, 96),
	"SALIDAS": Rect2(1024, 1280, 1024, 256),
}
## Murals de mitgera: mitja textura cada un.
const MURALS := {"HUERTA VIVA": Rect2(0, 0, 1024, 2048), "Refrescos SEGURA": Rect2(1024, 0, 1024, 2048)}
const FACE_GAP := 0.004
const PLATE_COLOR := Color(0.24, 0.22, 0.20)


static func is_blade(text: String) -> bool:
	return text in BLADES or text in ARRABAL_BLADES or text in CASCO_BLADES or text in ESTACION_BLADES


static func from_arrabal(text: String) -> bool:
	return text in ARRABAL_TEXTS or text in ARRABAL_BLADES or text in ARRABAL_PLATES or ARRABAL_WIDE.has(text)


static func from_casco(text: String) -> bool:
	return text in CASCO_TEXTS or text in CASCO_BLADES or text in CASCO_PLATES or CASCO_WIDE.has(text)


static func from_estacion(text: String) -> bool:
	return text in ESTACION_TEXTS or text in ESTACION_BLADES or text in ESTACION_PLATES or ESTACION_WIDE.has(text)


static func rect_of(text: String) -> Rect2:
	if from_estacion(text):
		return _cell(text, ESTACION_TEXTS, ESTACION_BLADES, ESTACION_PLATES, ESTACION_WIDE)
	if from_casco(text):
		return _cell(text, CASCO_TEXTS, CASCO_BLADES, CASCO_PLATES, CASCO_WIDE)
	if from_arrabal(text):
		return _cell(text, ARRABAL_TEXTS, ARRABAL_BLADES, ARRABAL_PLATES, ARRABAL_WIDE)
	return MURALS[text] if MURALS.has(text) else _cell(text, TEXTS, BLADES, PLATES, WIDE)


static func _cell(text: String, texts: Array[String], blades: Array[String], plates: Array[String], wide: Dictionary) -> Rect2:
	if wide.has(text):
		return wide[text]
	var i := texts.find(text)
	if i >= 0:
		return Rect2(1024 * (i % 2), 160 * (i / 2), 1024, 160)
	i = blades.find(text)
	if i >= 0:
		return Rect2(256 * i, 1280, 256, 256)
	i = plates.find(text)
	return Rect2(512 * (i % 4), 1536 + 160 * (i / 4), 512, 160) if i >= 0 else Rect2()


## Rètol pla de `width` metres centrat a `pos`, orientat amb `basis` (+Z endavant).
static func place(parent: Node3D, mesh, text: String, pos: Vector3, basis: Basis, width: float,
		depth := 0.08) -> float:
	var rect := rect_of(text)
	if not rect.has_area():
		push_error("El rètol «%s» no és a cap atles" % text)
		return 0.0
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


## Mural pintat directament a la paret: sense planxa, i on ha saltat la pintura es
## veu el mur.
static func mural(parent: Node3D, text: String, pos: Vector3, basis: Basis, width: float) -> void:
	_face(parent, text, rect_of(text), pos, basis, width, width * 2.0)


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
	mi.material_override = _material(text)
	mi.transform = Transform3D(basis, pos)
	mi.set_meta(&"sign_text", text)
	parent.add_child(mi)


static func _material(text: String) -> Material:
	var materials := preload("res://scripts/caos_facade_materials.gd")
	if MURALS.has(text):
		return materials.murals()
	if from_estacion(text):
		return materials.estacion_signs()
	if from_casco(text):
		return materials.casco_signs()
	return materials.arrabal_signs() if from_arrabal(text) else materials.pieces()[&"retol"]
