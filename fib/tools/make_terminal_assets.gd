extends SceneTree
## Genera la font de píxels i els sons dels ordinadors del joc
## (`assets/ui/terminal/`). Tot és propi: ni la font ni els sons venen de fora.
##
## Cada lletra són cinc columnes de 8 bits (el bit més baix és la fila de dalt).
## Les lletres amb accent es componen sobre la lletra base.
##
## Ús: godot --headless --path fib --script res://tools/make_terminal_assets.gd
## i després `--import`.

const OUT := "res://assets/ui/terminal/"
const CELL := Vector2i(6, 12)
## Fila de la cel·la on comença la lletra: a sobre hi queda lloc per als accents.
const GLYPH_TOP := 3
const BASELINE := 10
const COLUMNS := 16

const GLYPHS := {
	" ": "0000000000", "!": "00005F0000", "\"": "0007000700", "#": "147F147F14",
	"$": "242A7F2A12", "%": "2313086462", "&": "3649562050", "'": "0000070000",
	"(": "001C224100", ")": "0041221C00", "*": "2A1C7F1C2A", "+": "08083E0808",
	",": "0050300000", "-": "0808080808", ".": "0060600000", "/": "2010080402",
	"0": "3E5149453E", "1": "00427F4000", "2": "4261514946", "3": "2141454B31",
	"4": "1814127F10", "5": "2745454539", "6": "3C4A494930", "7": "0171090503",
	"8": "3649494936", "9": "064949291E", ":": "0036360000", ";": "0056360000",
	"<": "0814224100", "=": "1414141414", ">": "0041221408", "?": "0201510906",
	"@": "324979413E", "A": "7E1111117E", "B": "7F49494936", "C": "3E41414122",
	"D": "7F4141221C", "E": "7F49494941", "F": "7F09090901", "G": "3E4149497A",
	"H": "7F0808087F", "I": "00417F4100", "J": "2040413F01", "K": "7F08142241",
	"L": "7F40404040", "M": "7F020C027F", "N": "7F0408107F", "O": "3E4141413E",
	"P": "7F09090906", "Q": "3E4151215E", "R": "7F09192946", "S": "4649494931",
	"T": "01017F0101", "U": "3F4040403F", "V": "1F2040201F", "W": "3F4038403F",
	"X": "6314081463", "Y": "0708700807", "Z": "6151494543", "[": "007F414100",
	"\\": "0204081020", "]": "0041417F00", "^": "0402010204", "_": "4040404040",
	"`": "0001020400", "a": "2054545478", "b": "7F48444438", "c": "3844444420",
	"d": "384444487F", "e": "3854545418", "f": "087E090102", "g": "18A4A4A47C",
	"h": "7F08040478", "i": "00447D4000", "j": "4080847D00", "k": "7F10284400",
	"l": "00417F4000", "m": "7C04180478", "n": "7C08040478", "o": "3844444438",
	"p": "FC24242418", "q": "18242418FC", "r": "7C08040408", "s": "4854545420",
	"t": "043F444020", "u": "3C4040207C", "v": "1C2040201C", "w": "3C4030403C",
	"x": "4428102844", "y": "1CA0A0A07C", "z": "4464544C44", "{": "0008364100",
	"|": "00007F0000", "}": "0041360800", "~": "1008081008",
	"·": "0018180000", "¡": "00007D0000", "¿": "3048454020", "«": "08142A1422",
	"»": "22142A1408", "–": "0808080808", "—": "0808080808", "…": "4000400040",
	"‘": "0000070000", "’": "0000070000", "“": "0007000700", "”": "0007000700",
	"€": "143E554122", "º": "0002050200", "°": "0002050200", "ª": "0007050700",
	"×": "2214081422", "►": "7F3E1C0800", "▲": "10181C1810", "▼": "040C1C0C04",
	"█": "7F7F7F7F7F", "↑": "04027F0204", "↓": "10207F2010", "→": "08082A1C08",
	"←": "081C2A0808",
}
const DOTLESS_I := "00447C4000"
## Lletra composta -> lletra base i accent.
const COMPOSED := {
	"à": "a`", "è": "e`", "ì": "i`", "ò": "o`", "ù": "u`",
	"á": "a´", "é": "e´", "í": "i´", "ó": "o´", "ú": "u´",
	"ä": "a¨", "ë": "e¨", "ï": "i¨", "ö": "o¨", "ü": "u¨", "ñ": "n~", "ç": "c¸",
	"À": "A`", "È": "E`", "Ì": "I`", "Ò": "O`", "Ù": "U`",
	"Á": "A´", "É": "E´", "Í": "I´", "Ó": "O´", "Ú": "U´",
	"Ä": "A¨", "Ë": "E¨", "Ï": "I¨", "Ö": "O¨", "Ü": "U¨", "Ñ": "N~", "Ç": "C¸",
}
## Píxels de cada accent (columna, fila de l'accent: 0 a dalt, 1 a sota).
const MARKS := {
	"`": [Vector2i(1, 0), Vector2i(2, 1)],
	"´": [Vector2i(3, 0), Vector2i(2, 1)],
	"¨": [Vector2i(1, 1), Vector2i(3, 1)],
	"~": [Vector2i(1, 0), Vector2i(2, 0), Vector2i(4, 0),
		Vector2i(0, 1), Vector2i(2, 1), Vector2i(3, 1)],
}
## Fila de la lletra on comença l'accent: les majúscules són més altes.
const MARK_ROW_LOWER := -1
const MARK_ROW_UPPER := -3

const RATE := 22050
const LEVEL := 0.35


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	_make_font()
	_save_wav("terminal_key", _tone([[1900.0, 0.012]]))
	_save_wav("terminal_ok", _tone([[880.0, 0.07], [1320.0, 0.12]]))
	_save_wav("terminal_error", _tone([[165.0, 0.11], [0.0, 0.04], [165.0, 0.16]]))
	_save_wav("terminal_on", _tone([[660.0, 0.16]]))
	quit()


# --- Font ---------------------------------------------------------------------

func _make_font() -> void:
	var letters := GLYPHS.keys() + COMPOSED.keys()
	var rows := ceili(float(letters.size()) / COLUMNS)
	var image := Image.create(COLUMNS * CELL.x, rows * CELL.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 0))
	var chars := ""
	for i in letters.size():
		var origin := Vector2i(i % COLUMNS, i / COLUMNS) * CELL
		_draw_letter(image, origin, letters[i])
		chars += "char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=0 xadvance=%d page=0 chnl=15\n" % [
			(letters[i] as String).unicode_at(0), origin.x, origin.y, CELL.x, CELL.y, CELL.x]
	image.save_png(OUT + "terminal_font.png")
	var file := FileAccess.open(OUT + "terminal_font.fnt", FileAccess.WRITE)
	file.store_string("info face=\"FIB Terminal\" size=%d bold=0 italic=0 charset=\"\" unicode=1 stretchH=100 smooth=0 aa=0 padding=0,0,0,0 spacing=0,0\n" % CELL.y)
	file.store_string("common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0\n" % [
		CELL.y, BASELINE, image.get_width(), image.get_height()])
	file.store_string("page id=0 file=\"terminal_font.png\"\n")
	file.store_string("chars count=%d\n" % letters.size())
	file.store_string(chars)
	print("Font: %d lletres" % letters.size())


func _draw_letter(image: Image, origin: Vector2i, letter: String) -> void:
	if not COMPOSED.has(letter):
		_draw_columns(image, origin, GLYPHS[letter])
		return
	var base: String = COMPOSED[letter][0]
	var mark: String = COMPOSED[letter][1]
	_draw_columns(image, origin, DOTLESS_I if base == "i" else GLYPHS[base])
	if mark == "¸":
		for p in [Vector2i(2, 7), Vector2i(1, 8), Vector2i(2, 8)]:
			_dot(image, origin, p)
		return
	var row := MARK_ROW_UPPER if base == base.to_upper() else MARK_ROW_LOWER
	for p: Vector2i in MARKS[mark]:
		_dot(image, origin, p + Vector2i(0, row))


func _draw_columns(image: Image, origin: Vector2i, columns: String) -> void:
	for x in 5:
		var bits := columns.substr(x * 2, 2).hex_to_int()
		for y in 8:
			if bits & (1 << y):
				_dot(image, origin, Vector2i(x, y))


func _dot(image: Image, origin: Vector2i, p: Vector2i) -> void:
	image.set_pixelv(origin + p + Vector2i(0, GLYPH_TOP), Color.WHITE)


# --- Sons ---------------------------------------------------------------------

## Xiulet d'ona quadrada: llista de [freqüència, segons]. 0 Hz és silenci.
func _tone(notes: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for note in notes:
		var count := int(float(note[1]) * RATE)
		for i in count:
			var t := float(i) / RATE
			var edge := minf(1.0, minf(float(i), float(count - i)) / 40.0)
			out.append(signf(sin(TAU * float(note[0]) * t)) * LEVEL * edge)
	return out


func _save_wav(file_name: String, samples: PackedFloat32Array) -> void:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(samples[i] * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.data = data
	wav.save_to_wav(OUT + file_name + ".wav")
