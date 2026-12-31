class_name ScreenPages
extends RefCounted
## Què hi diu cada pantalla amb text (`AnimatedScreens`), i la lletra de punts amb
## què s'escriu. Són màquines d'El Raso: el text va en castellà i sense accents,
## com el d'un terminal antic. «Ñ» s'escriu amb normalitat.
##
## Una pàgina nova és una constant a `Page` i les seves línies a `TEXT`. Les de
## terminal tenen fins a 32 lletres per línia; les dels visors, 12 i centrades.

enum Page { CENSUS, ADMISSIONS, BUNKER, LOCKED, INHIBITOR_ON, NO_REPLY, GUARD, ARCHIVE,
	PUMP, VENDING, RADIO, BATTERY }

const COLUMNS := 32
const READOUT_COLUMNS := 12
## Límit de la taula `page_rows` del shader.
const MAX_PAGES := 16

const TEXT := {
	Page.CENSUS: [
		"> CENSO MUNICIPAL /LISTAR",
		"  0117  CALLE MAYOR      14",
		"  0118  CALLE DEL POZO    9",
		"  0119  PLAZA            22",
		"  0120  CAMINO DEL MAR    6",
		"  TOTAL HOJA 04          51",
		"",
		"> IMPUESTOS /PENDIENTES",
		"  EXPEDIENTE 2204  AGUA",
		"  EXPEDIENTE 2209  LUZ",
		"  EXPEDIENTE 2217  VADO",
		"  3 REGISTROS LEIDOS",
		"",
		"> COPIA /CINTA 2",
		"  GRABANDO... 25%",
		"  GRABANDO... 50%",
		"  GRABANDO... 75%",
		"  COPIA TERMINADA",
		"",
	],
	Page.ADMISSIONS: [
		"> ADMISIONES /TURNO",
		"  CAMA 03   OCUPADA",
		"  CAMA 04   LIBRE",
		"  CAMA 05   OCUPADA",
		"  CAMA 06   LIMPIEZA",
		"",
		"> FARMACIA /EXISTENCIAS",
		"  SUERO 0,9%        112",
		"  GASA ESTERIL      340",
		"  ANALGESICO         58",
		"  REPONER: VENDAS",
		"",
		"> CITAS /HOY",
		"  09:15  TRAUMATOLOGIA",
		"  09:40  PEDIATRIA",
		"  10:05  RADIOLOGIA",
		"  10:30  CONSULTA 2",
		"",
	],
	Page.BUNKER: [
		"> ESTADO /GENERAL",
		"  GENERADOR 1     EN LINEA",
		"  GENERADOR 2     RESERVA",
		"  FILTRO DE AIRE  71%",
		"  PRESION         1012 HPA",
		"  TEMPERATURA     16 C",
		"",
		"> PUERTAS /REVISAR",
		"  SECTOR A        OK",
		"  SECTOR B        OK",
		"  SECTOR C        OK",
		"",
		"> RED EXTERIOR /LLAMAR",
		"  NODO 1  SIN RESPUESTA",
		"  NODO 2  SIN RESPUESTA",
		"  NODO 3  SIN RESPUESTA",
		"  REINTENTO EN 60 S",
		"",
	],
	Page.LOCKED: [
		"> INHIBIDOR /ARRANCAR",
		"  ACCESO RESTRINGIDO",
		"  CLAVE DE ACCESO: ______",
		"",
		"  BOBINAS         EN REPOSO",
		"  CONDENSADOR     CARGADO",
		"  ESPERANDO CLAVE...",
		"",
	],
	Page.INHIBITOR_ON: [
		"> INHIBIDOR /ESTADO",
		"  CLAVE ACEPTADA",
		"  BOBINAS         ACTIVAS",
		"  POTENCIA        100%",
		"  CAMPO           ESTABLE",
		"",
		"> INHIBIDOR /MEDIR",
		"  LECTURA 1       40,2 KHZ",
		"  LECTURA 2       40,1 KHZ",
		"  LECTURA 3       40,2 KHZ",
		"",
	],
	Page.NO_REPLY: [
		"> INHIBIDOR /ESTADO",
		"  SIN RESPUESTA",
		"  ERROR 07: LINEA ABIERTA",
		"",
	],
	Page.GUARD: [
		"> GUARDIA /RONDA",
		"  PUERTA NORTE    CERRADA",
		"  PUERTA SUR      CERRADA",
		"  TUNEL           SENSOR OK",
		"  ARMERIA         CERRADA",
		"",
		"> SENSORES /LEER",
		"  PASILLO 1       0",
		"  PASILLO 2       2",
		"  VENTILACION     0",
		"  ALMACEN         1",
		"",
	],
	Page.ARCHIVE: [
		"> LISTAR EXPEDIENTES",
		"  0412  ARCHIVO       1.204",
		"  0413  CENSO        18.330",
		"  0414  RACIONES        977",
		"  0415  SIN TITULO        1",
		"",
		"> ABRIR 0415",
		"  CLAVE DE ACCESO: ______",
		"  CLAVE INCORRECTA",
		"",
	],
	Page.PUMP: ["25,0 ML/H", "VOL 312 ML", "25,0 ML/H", "GOTEO OK"],
	Page.VENDING: ["ELIJA", "BEBIDA FRIA", "0,60", "MONEDAS"],
	Page.RADIO: ["87,6 MHZ", "91,2 MHZ", "96,8 MHZ", "103,4 MHZ", "BUSCANDO"],
	Page.BATTERY: ["13,2 V", "4,1 A", "CARGA 68%"],
}
## Pàgines per a visors petits: es veuen senceres i centrades.
const READOUTS := [Page.PUMP, Page.VENDING, Page.RADIO, Page.BATTERY]

## Lletra de 5×7 punts, de l'espai (32) a «_» (95): una columna per byte, el bit
## baix a dalt. «@» dibuixa la Ñ i «^» el quadrat ple del cursor.
const FONT := "0000000000" + "00005F0000" + "0007000700" + "147F147F14" + "242A7F2A12" + "2313086462" \
	+ "3649562050" + "0008070300" + "001C224100" + "0041221C00" + "2A1C7F1C2A" + "08083E0808" \
	+ "0040301000" + "0808080808" + "0000606000" + "2010080402" \
	+ "3E5149453E" + "00427F4000" + "7249494946" + "2141494D33" + "1814127F10" + "2745454539" \
	+ "3C4A494931" + "4121110907" + "3649494936" + "464949291E" + "0000140000" + "0040340000" \
	+ "0008142241" + "1414141414" + "0041221408" + "0201590906" \
	+ "7C0911217C" + "7C1211127C" + "7F49494936" + "3E41414122" + "7F4141413E" + "7F49494941" \
	+ "7F09090901" + "3E41415173" + "7F0808087F" + "00417F4100" + "2040413F01" + "7F08142241" \
	+ "7F40404040" + "7F021C027F" + "7F0408107F" + "3E4141413E" \
	+ "7F09090906" + "3E4151215E" + "7F09192946" + "2649494932" + "03017F0103" + "3F4040403F" \
	+ "1F2040201F" + "3F4038403F" + "6314081463" + "0304780403" + "6159494D43" + "007F414141" \
	+ "0204081020" + "004141417F" + "7F7F7F7F7F" + "4040404040"
const FIRST_CODE := 32
const GLYPHS := 64
const ATLAS_COLUMNS := 16
const CELL := Vector2i(6, 8)
## Cada punt de la lletra ocupa aquests píxels: amb menys, de prop es veuria borrosa.
const DOT := 8


## Codi de la matriu per a una lletra.
static func code_of(letter: String) -> int:
	if letter == "Ñ":
		return "@".unicode_at(0)
	var code := letter.to_upper().unicode_at(0)
	return code if code >= FIRST_CODE and code < FIRST_CODE + GLYPHS else FIRST_CODE


## Matriu de lletres de 16×4 caselles.
static func glyph_atlas() -> ImageTexture:
	var rows := ceili(float(GLYPHS) / ATLAS_COLUMNS)
	var image := Image.create(ATLAS_COLUMNS * CELL.x, rows * CELL.y, false, Image.FORMAT_L8)
	for i in GLYPHS:
		var corner := Vector2i(i % ATLAS_COLUMNS, i / ATLAS_COLUMNS) * CELL
		for x in 5:
			var bits := FONT.substr((i * 5 + x) * 2, 2).hex_to_int()
			for y in 7:
				if bits & (1 << y):
					image.set_pixelv(corner + Vector2i(x, y), Color.WHITE)
	image.resize(image.get_width() * DOT, image.get_height() * DOT, Image.INTERPOLATE_NEAREST)
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## Primera fila i nombre de files de cada pàgina dins de `text_texture()`.
static func rows_table() -> Array[Vector2i]:
	var table: Array[Vector2i] = []
	var first := 0
	for page: int in MAX_PAGES:
		var count := (TEXT.get(page, []) as Array).size()
		table.append(Vector2i(first, count))
		first += count
	return table


## Tot el text, una lletra per píxel.
static func text_texture() -> ImageTexture:
	var data := PackedByteArray()
	for page: int in MAX_PAGES:
		for line: String in TEXT.get(page, []):
			var width := READOUT_COLUMNS if READOUTS.has(page) else COLUMNS
			var indent := (width - line.length()) / 2 if READOUTS.has(page) else 0
			for x in COLUMNS:
				var at := x - indent
				data.append(code_of(line[at]) if at >= 0 and at < line.length() else FIRST_CODE)
	return ImageTexture.create_from_image(
		Image.create_from_data(COLUMNS, data.size() / COLUMNS, false, Image.FORMAT_R8, data))
