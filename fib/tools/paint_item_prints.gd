extends SceneTree
## Pinta el full d'impresos dels objectes solts (etiquetes d'ampolla, capses de
## munició, diari, contracte, nota i registre) a
## `assets/materials/furniture/item_prints_color.jpg`. Els rectangles són els
## mateixos que `PRINTS` a `assets/models/furniture_source/furn_pickups.py`.
## Lletres amb fonts del sistema, només rasteritzades.
##
##   godot --path fib --script res://tools/paint_item_prints.gd

const OUT := "res://assets/materials/furniture/item_prints_color.jpg"
const SIZE := Vector2i(2048, 1024)
const INK := Color(0.13, 0.11, 0.09)


class Sheet extends Control:
	var fonts := {}
	var rng := RandomNumberGenerator.new()

	func f(names: String, weight := 400, italic := false) -> SystemFont:
		var key := "%s%d%s" % [names, weight, italic]
		if not fonts.has(key):
			var sf := SystemFont.new()
			sf.font_names = PackedStringArray(names.split(","))
			sf.font_weight = weight
			sf.font_italic = italic
			fonts[key] = sf
		return fonts[key]

	func text(s: String, r: Rect2, y: float, size: int, col: Color, font: Font, align := HORIZONTAL_ALIGNMENT_CENTER, pad := 14.0) -> void:
		draw_string(font, Vector2(r.position.x + pad, r.position.y + y), s, align, r.size.x - pad * 2.0, size, col)

	func paper(r: Rect2, col: Color, stains := 5, dirt := 0.10) -> void:
		draw_rect(r, col)
		for i in 900:
			var p := r.position + Vector2(rng.randf(), rng.randf()) * r.size
			var d := rng.randf_range(-0.05, 0.03)
			draw_rect(Rect2(p, Vector2(rng.randf_range(1, 5), 1)).intersection(r), Color(col.r + d, col.g + d, col.b + d * 1.2, 0.5))
		for i in stains:
			var c := r.position + Vector2(rng.randf_range(0.15, 0.85), rng.randf_range(0.15, 0.85)) * r.size
			var rad: float = rng.randf_range(0.04, 0.13) * minf(r.size.x, r.size.y)
			for k in 7:
				draw_circle(c, rad * (1.0 - k * 0.1), Color(0.34, 0.22, 0.09, dirt * 0.22))
		for k in 9:  # vores brutes
			draw_rect(r.grow(-k * 1.6), Color(0.28, 0.18, 0.08, 0.035 * (9 - k) / 2.0), false, 2.0)

	func frame(r: Rect2, inset: float, col: Color, w := 2.0) -> void:
		draw_rect(r.grow(-inset), col, false, w)

	func script_lines(r: Rect2, y0: float, step: float, lines: Array, size: int, col: Color, font: Font, pad := 26.0) -> void:
		for i in lines.size():
			text(lines[i], r, y0 + step * i + rng.randf_range(-1.5, 1.5), size, col, font, HORIZONTAL_ALIGNMENT_LEFT, pad + rng.randf_range(0, 4))

	func star(c: Vector2, r: float, col: Color, n := 5) -> void:
		var pts := PackedVector2Array()
		for i in n * 2:
			var a := -PI * 0.5 + PI * i / n
			pts.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
		draw_colored_polygon(pts, col)

	## Firma il·legible: ningú no sap de qui és el contracte.
	func signature(at: Vector2, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 90:
			var t := i / 89.0
			pts.append(at + Vector2(t * 190.0 + sin(t * 31.0) * 11.0, sin(t * 26.0) * (30.0 - 24.0 * t) + cos(t * 9.0) * 7.0))
		draw_polyline(pts, col, 3.0, true)
		draw_line(at + Vector2(-6, 26), at + Vector2(214, 12), col, 2.5, true)

	func _draw() -> void:
		rng.seed = 41
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE)), Color(0.7, 0.65, 0.52))
		var serif := f("Georgia,Times New Roman", 700)
		var serif_i := f("Georgia,Times New Roman", 400, true)
		var body := f("Georgia,Times New Roman")
		var sans := f("Arial", 700)
		var black := f("Impact,Arial Black", 400)
		var mono := f("Courier New", 700)
		var hand := f("Segoe Script,Lucida Handwriting,Ink Free", 400)
		var gold := Color(0.60, 0.44, 0.16)
		# --- Vins i licors
		var r := Rect2(0, 0, 384, 256)
		paper(r, Color(0.84, 0.79, 0.66), 3); frame(r, 9, Color(0.36, 0.07, 0.06), 4); frame(r, 16, gold, 1.5)
		text("Viña Almenara", r, 74, 46, Color(0.36, 0.07, 0.06), serif_i)
		text("TINTO", r, 122, 36, INK, serif); text("CRIANZA EN BARRICA", r, 152, 17, INK, body)
		draw_line(Vector2(90, 168), Vector2(294, 168), gold, 2); text("El Raso · Murcia", r, 196, 22, INK, serif_i); text("75 cl          13,5 % vol.", r, 226, 15, INK, body)
		r = Rect2(384, 0, 384, 256)
		paper(r, Color(0.88, 0.86, 0.76), 2); frame(r, 9, Color(0.26, 0.34, 0.16), 4); frame(r, 16, gold, 1.5)
		text("Llanos del Mar", r, 74, 44, Color(0.24, 0.32, 0.15), serif_i)
		text("BLANCO", r, 122, 36, INK, serif); text("UVA MERSEGUERA", r, 152, 17, INK, body)
		draw_line(Vector2(474, 168), Vector2(678, 168), gold, 2); text("Cosecha de la costa", r, 196, 22, INK, serif_i); text("75 cl          11,5 % vol.", r, 226, 15, INK, body)
		r = Rect2(768, 0, 384, 256)
		paper(r, Color(0.11, 0.12, 0.10), 0); frame(r, 8, gold, 4); frame(r, 16, gold, 1.5)
		star(Vector2(960, 58), 26, gold); text("GRAN CORONA", r, 124, 40, Color(0.80, 0.63, 0.30), serif)
		text("Champagne · Brut Réserve", r, 164, 22, Color(0.80, 0.72, 0.52), serif_i); text("MÉTODO TRADICIONAL", r, 206, 16, gold, body)
		r = Rect2(1152, 0, 256, 256)
		paper(r, Color(0.78, 0.69, 0.50), 2); frame(r, 8, INK, 3); star(Vector2(1230, 50), 14, gold); star(Vector2(1280, 44), 18, gold); star(Vector2(1330, 50), 14, gold)
		text("Duque", r, 112, 50, Color(0.30, 0.10, 0.05), serif_i); text("COGNAC", r, 160, 34, INK, serif); text("V. S. O. P.", r, 194, 20, INK, body); text("70 cl · 40 %", r, 226, 15, INK, body)
		r = Rect2(1408, 0, 256, 256)
		paper(r, Color(0.80, 0.74, 0.60), 2); draw_rect(Rect2(1408, 88, 256, 62), Color(0.10, 0.09, 0.08)); frame(r, 8, INK, 3)
		text("Old Barrow", r, 66, 38, INK, serif_i); text("WHISKY", r, 134, 42, Color(0.82, 0.70, 0.44), serif); text("Aged in oak casks", r, 186, 19, INK, serif_i); text("70 cl · 43 %", r, 224, 15, INK, body)
		r = Rect2(1664, 0, 256, 256)
		paper(r, Color(0.80, 0.82, 0.82), 1); draw_rect(Rect2(1664, 0, 256, 34), Color(0.42, 0.07, 0.06)); draw_rect(Rect2(1664, 222, 256, 34), Color(0.42, 0.07, 0.06))
		star(Vector2(1792, 74), 28, Color(0.42, 0.07, 0.06)); text("NORDKA", r, 156, 50, Color(0.10, 0.14, 0.24), black); text("VODKA · 40 %", r, 196, 24, Color(0.10, 0.14, 0.24), sans)
		r = Rect2(1920, 0, 128, 128)
		paper(r, Color(0.80, 0.78, 0.71), 1); draw_rect(Rect2(1966, 20, 36, 88), Color(0.52, 0.05, 0.04)); draw_rect(Rect2(1940, 46, 88, 36), Color(0.52, 0.05, 0.04))
		r = Rect2(1920, 128, 128, 128)
		paper(r, Color(0.56, 0.42, 0.10), 2, 0.3); draw_rect(Rect2(1920, 196, 128, 60), Color(0.07, 0.07, 0.07)); text("VOLTA", r, 46, 30, Color(0.07, 0.07, 0.07), black, 1, 4); text("1,5 V", r, 108, 26, Color(0.62, 0.50, 0.2), sans, 1, 4)
		# --- Cervesa, conserves i capses
		r = Rect2(0, 256, 384, 192)
		paper(r, Color(0.78, 0.62, 0.26), 2); draw_rect(Rect2(0, 300, 384, 74), Color(0.42, 0.06, 0.04)); frame(r, 7, Color(0.42, 0.06, 0.04), 3)
		text("La Huertana", r, 98, 52, Color(0.90, 0.80, 0.55), serif_i); text("CERVEZA RUBIA", r, 146, 24, Color(0.28, 0.06, 0.04), sans); text("33 cl · 5 %", r, 172, 15, INK, body)
		r = Rect2(384, 256, 384, 192)
		paper(r, Color(0.36, 0.36, 0.22), 3, 0.2); text("RACIÓN", r, 78, 62, Color(0.80, 0.76, 0.58), black); text("CARNE Y LEGUMBRES", r, 114, 24, Color(0.80, 0.76, 0.58), mono); text("PESO NETO 425 g   LOTE 7-0114", r, 152, 16, Color(0.74, 0.70, 0.52), mono)
		r = Rect2(768, 256, 288, 192)
		paper(r, Color(0.24, 0.10, 0.06), 0); frame(r, 10, gold, 3); frame(r, 17, gold, 1); text("Bombones", r, 88, 44, Color(0.82, 0.65, 0.32), serif_i); text("SURTIDO SELECTO", r, 126, 18, Color(0.80, 0.68, 0.44), body); star(Vector2(912, 408), 12, gold)
		r = Rect2(1056, 256, 256, 192)
		paper(r, Color(0.62, 0.50, 0.30), 3, 0.2); draw_rect(Rect2(1056, 270, 256, 58), Color(0.36, 0.07, 0.05)); text("9 mm", r, 60, 46, Color(0.84, 0.76, 0.58), black); text("50 CARTUCHOS", r, 104, 22, INK, sans); text("BALA DE PLOMO", r, 134, 18, INK, mono); text("NO GOLPEAR", r, 166, 14, INK, sans)
		r = Rect2(1312, 256, 256, 192)
		paper(r, Color(0.66, 0.56, 0.36), 3, 0.2); draw_rect(Rect2(1312, 366, 256, 62), Color(0.10, 0.22, 0.15)); text("CALIBRE", r, 44, 26, INK, sans); text("12", r, 100, 62, Color(0.36, 0.07, 0.05), black); text("25 CARTUCHOS", r, 152, 24, Color(0.82, 0.76, 0.58), sans)
		r = Rect2(1568, 256, 256, 192)
		paper(r, Color(0.68, 0.56, 0.26), 2, 0.2); draw_rect(Rect2(1568, 292, 256, 70), Color(0.07, 0.06, 0.05)); text("PÓLVORA", r, 90, 48, Color(0.80, 0.66, 0.30), black); text("NEGRA · GRANO FINO", r, 136, 18, INK, sans); text("500 g", r, 168, 22, INK, serif)
		r = Rect2(1824, 256, 224, 192)
		paper(r, Color(0.50, 0.40, 0.11), 2, 0.25); draw_rect(Rect2(1824, 256, 224, 56), Color(0.40, 0.06, 0.04)); text("ACUMULADOR", r, 40, 27, Color(0.85, 0.78, 0.6), sans, 1, 4); text("12 V", r, 118, 56, INK, black); text("45 Ah  + / -", r, 160, 22, INK, mono)
		# --- Contracte
		r = Rect2(0, 448, 408, 576)
		paper(r, Color(0.74, 0.65, 0.46), 7, 0.22)
		text("CONTRATO", r, 62, 40, INK, serif); text("GA 01502", r, 96, 26, Color(0.40, 0.07, 0.05), mono); draw_line(Vector2(36, 560), Vector2(372, 560), INK, 2)
		script_lines(r, 146, 27, ["Se encarga al portador la destrucción", "de la máquina instalada en el búnker", "subterráneo de El Raso, a la que se", "accede por el alcantarillado.", "", "Se dará por cumplido cuando deje de", "funcionar por completo.", "", "RECOMPENSA:  500 vainas,", "contra entrega de este documento."], 19, INK, body, 34)
		text("Leído y conforme", r, 468, 17, INK, serif_i, HORIZONTAL_ALIGNMENT_LEFT, 34); signature(Vector2(40, 950), Color(0.10, 0.12, 0.26))
		# --- Nota de la contrasenya: el joc ja la dona escrita, aquí no se'n llegeix cap
		r = Rect2(408, 448, 408, 288)
		paper(r, Color(0.82, 0.78, 0.67), 3, 0.16)
		for i in 7:
			draw_line(Vector2(420, 500 + 34 * i), Vector2(804, 500 + 34 * i), Color(0.35, 0.45, 0.60, 0.45), 1.2)
		script_lines(r, 48, 34, ["Ordenador del búnker", "", "clave:"], 27, Color(0.10, 0.12, 0.28), hand)
		var blot := PackedVector2Array()
		for i in 60:
			blot.append(Vector2(540 + i * 3.4, 592 + sin(i * 1.7) * 13.0 + rng.randf_range(-5, 5)))
		draw_polyline(blot, Color(0.10, 0.12, 0.28), 5.0); draw_line(Vector2(530, 622), Vector2(752, 618), Color(0.10, 0.12, 0.28), 3)
		# --- Tapa del caviar
		r = Rect2(408, 736, 288, 288)
		draw_rect(r, Color(0.05, 0.09, 0.18)); draw_circle(r.get_center(), 128, gold, false, 5); draw_circle(r.get_center(), 116, gold, false, 2)
		text("Caviar", r, 142, 60, Color(0.82, 0.66, 0.34), serif_i); text("ESTURIÓN IMPERIAL", r, 180, 19, Color(0.80, 0.70, 0.48), body); star(Vector2(552, 806), 20, gold); text("100 g", r, 222, 20, gold, body)
		# --- Diari
		r = Rect2(816, 448, 440, 576)
		paper(r, Color(0.60, 0.55, 0.43), 7, 0.30)
		text("EL ECO DEL RASO", r, 50, 40, INK, serif); draw_line(Vector2(832, 508), Vector2(1240, 508), INK, 3); draw_line(Vector2(832, 530), Vector2(1240, 530), INK, 1)
		text("Diario de la mañana                             Edición de provincia", r, 77, 11, INK, body, HORIZONTAL_ALIGNMENT_LEFT, 20)
		text("CORTADA LA CARRETERA", r, 118, 27, INK, serif); text("DE LA COSTA", r, 148, 27, INK, serif)
		draw_rect(Rect2(836, 612, 256, 170), Color(0.30, 0.28, 0.23))
		for i in 40:  # fotografia de trama gruixuda
			draw_rect(Rect2(836 + rng.randf() * 220, 700 + rng.randf() * 60, rng.randf_range(8, 34), rng.randf_range(8, 22)), Color(0.12, 0.11, 0.10, 0.55))
		draw_rect(Rect2(836, 612, 256, 60), Color(0.48, 0.45, 0.37)); draw_rect(Rect2(880, 636, 40, 66), Color(0.16, 0.15, 0.13)); draw_rect(Rect2(980, 622, 60, 80), Color(0.18, 0.17, 0.14))
		for c in 3:
			for l in 40:
				var y := (800 if c < 2 else 612) + l * 9.4
				if y < 1008 and l % 11 != 10:
					draw_rect(Rect2(836 + c * 136, y, 122 * (1.0 if l % 7 != 6 else rng.randf_range(0.3, 0.8)), 3.2), Color(0.16, 0.14, 0.11, 0.62))
		# --- Registre
		r = Rect2(1256, 448, 792, 576)
		paper(r, Color(0.76, 0.70, 0.54), 8, 0.2)
		for side in 2:
			var x := 1280.0 + side * 396.0
			for l in 21:
				draw_line(Vector2(x, 520 + l * 23.5), Vector2(x + 344, 520 + l * 23.5), Color(0.30, 0.40, 0.52, 0.5), 1)
			for cx in [56.0, 226.0, 282.0]:
				draw_line(Vector2(x + cx, 490), Vector2(x + cx, 1000), Color(0.55, 0.16, 0.12, 0.6), 1.5)
			for h in [["LOTE", 4.0], ["NOMBRE", 64.0], ["SAL.", 232.0], ["DEST.", 288.0]]:
				draw_string(sans, Vector2(x + h[1], 508), h[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
			var names := ["J. Marín", "A. Soler", "P. Cánovas", "L. Egea", "R. Vidal", "M. Belda", "T. Ros", "C. Nicolás", "F. Alarcón", "E. Pina", "S. Conesa"]
			for l in 20:
				var y := 516.0 + (l + 1) * 23.5
				draw_string(hand, Vector2(x + 4, y - 4), "%d" % (311 + l + side * 20), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.10, 0.12, 0.24))
				draw_string(hand, Vector2(x + 64, y - 4), names[(l * 7 + side * 3) % names.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.10, 0.12, 0.24))
				draw_string(hand, Vector2(x + 234, y - 4), "%d/%d" % [1 + (l * 5) % 28, 1 + l % 12], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.10, 0.12, 0.24))
				draw_string(hand, Vector2(x + 288, y - 4), ["Coso", "Casa C.", "Coso", "Emb."][(l + side) % 4], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.10, 0.12, 0.24))
				if (l * 3 + side) % 7 == 0:
					draw_line(Vector2(x + 60, y - 9), Vector2(x + 200, y - 11), Color(0.45, 0.07, 0.05), 2.5)
		draw_rect(Rect2(1640, 448, 24, 576), Color(0.25, 0.18, 0.08, 0.28))
		draw_set_transform(Vector2(1996, 900), -PI * 0.5)
		draw_string(hand, Vector2.ZERO, "no tocar", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(0.50, 0.07, 0.05))
		draw_set_transform(Vector2.ZERO)


func _init() -> void:
	var vp := SubViewport.new()
	vp.size = SIZE
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var sheet := Sheet.new()
	sheet.size = Vector2(SIZE)
	vp.add_child(sheet)
	for i in 6:
		await process_frame
	vp.get_texture().get_image().save_jpg(OUT, 0.93)
	print("[paint_item_prints] desat ", OUT)
	quit()
