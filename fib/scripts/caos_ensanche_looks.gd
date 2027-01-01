extends RefCounted
## Aspecte de cada edifici d'El Ensanche 2.0. Les mides són a
## `caos_ensanche_blocks.gd` i no es toquen des d'aquí.
##
##   - `style` / `base`: estil de les plantes i dels baixos (`caos_facade_materials.gd`)
##   - `wall`, `side`: color de la façana i de les mitgeres
##   - `parapet`, `trim`, `awning`: ampits, cornises i tendals
##   - `balcony`: `corregut`, `parelles` o `cinta` · `rail`: `obra`, `barrots` o `vidre`
##   - `bare`: cel·les sense galeria a cada extrem (racó amb un altre bloc)
##   - `shops`: rètols dels baixos per cel·la; per cara si és un diccionari

const CREAM := Color(0.80, 0.72, 0.56)
const OCHRE := Color(0.75, 0.57, 0.34)
const SALMON := Color(0.72, 0.57, 0.44)
const PINK := Color(0.76, 0.58, 0.53)
const WHITE := Color(0.78, 0.76, 0.69)
const SAND := Color(0.70, 0.62, 0.48)
const BRICK := Color(0.50, 0.33, 0.235)
const BRICK_PALE := Color(0.62, 0.48, 0.37)
const GREEN_CLOTH := Color(0.20, 0.36, 0.24)
const RED_CLOTH := Color(0.52, 0.17, 0.14)
const OCHRE_CLOTH := Color(0.68, 0.48, 0.20)
const BLUE_CLOTH := Color(0.20, 0.32, 0.46)

const LOOKS := {
	"AvenidaNordA": {"style": &"avinguda_mao", "wall": BRICK_PALE, "side": CREAM, "parapet": WHITE,
		"awning": GREEN_CLOTH, "balcony": &"corregut", "rail": &"obra",
		"shops": ["ZAPATERÍA BELMONTE", "portal", "Cafetería Trafalgar", "CAFÉ"]},
	"AvenidaNordB": {"style": &"avinguda_guix", "wall": CREAM, "side": SALMON, "parapet": CREAM,
		"awning": GREEN_CLOTH, "balcony": &"corregut", "rail": &"vidre", "stripes": true,
		"shops": ["ELECTRODOMÉSTICOS SEGURA", "portal", "FARMACIA"]},
	"AvenidaSudA": {"style": &"avinguda_guix", "wall": SALMON, "side": SAND, "parapet": WHITE,
		"awning": OCHRE_CLOTH, "balcony": &"parelles", "rail": &"barrots",
		"shops": ["Peluquería Loli", "portal", "AUTOESCUELA VEGA", "FOTO"]},
	"AvenidaSudB": {"style": &"avinguda_cinta", "wall": Color(0.46, 0.56, 0.56), "side": CREAM, "parapet": WHITE,
		"awning": BLUE_CLOTH, "balcony": &"cinta", "trim": Color(0.72, 0.70, 0.64),
		"shops": {"n": ["CAJA DE AHORROS DE LA VEGA", "portal", "ÓPTICA LEVANTE"], "s": ["", "Ferretería Sureste", ""]}},
	"AvenidaSudC": {"style": &"avinguda_mao", "wall": BRICK, "side": OCHRE, "parapet": Color(0.74, 0.66, 0.52),
		"awning": GREEN_CLOTH, "balcony": &"parelles", "rail": &"obra",
		"shops": {"n": ["Bar El Limonar", "BAR", "portal"], "e": ["PENSIÓN CARMEN", "portal", "HOTEL"],
			"s": ["Panadería San Blas", "", "PAN"]}},
	"PlazaSudEst": {"style": &"avinguda_guix", "wall": OCHRE, "side": CREAM, "parapet": CREAM,
		"awning": RED_CLOTH, "balcony": &"parelles", "rail": &"barrots",
		"shops": {"w": ["RECREATIVOS JÚPITER", "portal"], "s": ["MUEBLES LA HUERTA", "", "portal", "Mercería Paquita", ""]}},
	"PlazaNordEst": {"style": &"avinguda_mao", "wall": BRICK_PALE, "side": SALMON, "parapet": WHITE,
		"awning": GREEN_CLOTH, "balcony": &"corregut", "rail": &"barrots",
		"shops": {"w": ["ULTRAMARINOS EL HUERTANO", "portal"], "n": ["", "FOTO", "portal", ""]}},
	"LlevantNord": {"style": &"avinguda_guix", "wall": SAND, "side": CREAM, "parapet": SAND,
		"awning": OCHRE_CLOTH, "balcony": &"parelles", "rail": &"obra"},
	"FonsCasino": {"style": &"avinguda_mao", "wall": BRICK, "side": CREAM, "parapet": WHITE,
		"awning": GREEN_CLOTH, "balcony": &"corregut", "rail": &"obra"},
	"CasaDeCambioAlta": {"style": &"historic", "wall": Color(0.77, 0.62, 0.42), "side": SAND, "parapet": SAND,
		"awning": RED_CLOTH, "trim": Color(0.72, 0.66, 0.54)},
	"PopularSudOest": {"style": &"popular_mao", "wall": BRICK, "side": SAND, "parapet": Color(0.68, 0.61, 0.48),
		"awning": GREEN_CLOTH},
	"PopularTancaOest": {"style": &"popular_formigo", "wall": Color(0.58, 0.55, 0.49), "side": SAND,
		"parapet": Color(0.60, 0.56, 0.49), "awning": OCHRE_CLOTH, "bare": [1, 0]},
	"PopularSudEst": {"style": &"popular_guix", "wall": Color(0.72, 0.60, 0.43), "side": SALMON,
		"parapet": Color(0.60, 0.44, 0.33), "awning": GREEN_CLOTH},
	"PopularTancaEst": {"style": &"popular_mao", "wall": BRICK_PALE, "side": SAND, "parapet": Color(0.66, 0.60, 0.50),
		"awning": BLUE_CLOTH, "bare": [0, 1]},
	"LlevantEst": {"style": &"popular_formigo", "wall": Color(0.60, 0.57, 0.51), "side": SAND,
		"parapet": Color(0.63, 0.50, 0.38), "awning": GREEN_CLOTH},
	"CasinoEnRuines": {"style": &"deco", "wall": Color(0.62, 0.57, 0.49), "name": "CASINO"},
	"ColoniaPonent": {"style": &"deco", "wall": Color(0.84, 0.79, 0.68), "name": "EDIFICIO AZAHAR"},
	"ColoniaNordA": {"style": &"deco", "wall": Color(0.86, 0.80, 0.68)},
	"ColoniaNordB": {"style": &"deco", "wall": Color(0.84, 0.77, 0.66)},
	"ColoniaLlevant": {"style": &"deco", "wall": Color(0.85, 0.80, 0.70)},
}
