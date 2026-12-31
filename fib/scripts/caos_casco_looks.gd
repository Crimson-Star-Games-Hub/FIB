extends RefCounted
## Aspecte de cada edifici d'**El Casco Viejo 2.0**. Les mides són a
## `caos_casco_blocks.gd` i no es toquen des d'aquí. A més de les claus de
## `caos_ensanche_looks.gd` i `caos_arrabal_looks.gd`:
##
##   - `wood`, `wood_b`: fusta de les botigues i de la fusteria
##   - `shutter`: persianes de corda i porticons
##   - `bay`: color dels miradors; `miradors`: cel·les on n'hi ha, per cara
##   - `hidden`: tram d'una cara que queda dins de la casa del costat, per cara
##   - `turret`: cantonada amb torrella ("sw", "ne"...)
##
## Colors de la Múrcia vella: almagra, albero, crema, verd aigua i rosa.

const CREAM := Color(0.82, 0.74, 0.58)
const ALBERO := Color(0.79, 0.60, 0.33)
const ALMAGRA := Color(0.60, 0.29, 0.21)
const ROSE := Color(0.75, 0.52, 0.44)
const WATER := Color(0.55, 0.62, 0.55)
const SAND := Color(0.72, 0.63, 0.49)
const BLUE := Color(0.52, 0.58, 0.62)
const LIME := Color(0.80, 0.78, 0.70)
const BRICK := Color(0.50, 0.33, 0.235)
const RAW := Color(0.60, 0.57, 0.51)
const STONE := Color(0.76, 0.70, 0.58)
const WHITE_WOOD := Color(0.78, 0.75, 0.67)
const GREEN_WOOD := Color(0.15, 0.27, 0.20)
const RED_WOOD := Color(0.34, 0.10, 0.10)
const BROWN_WOOD := Color(0.27, 0.17, 0.10)
const BLUE_WOOD := Color(0.17, 0.25, 0.34)
const GREEN_CLOTH := Color(0.20, 0.36, 0.24)
const RED_CLOTH := Color(0.52, 0.17, 0.14)
const OCHRE_CLOTH := Color(0.68, 0.48, 0.20)

const LOOKS := {
	# Calle Mayor.
	"MayorOestSud": {"style": &"historic", "wall": ALBERO, "side": SAND, "parapet": STONE, "trim": STONE, "awning": RED_CLOTH,
		"wood": RED_WOOD, "wood_b": GREEN_WOOD, "shutter": GREEN_WOOD, "bay": WHITE_WOOD, "miradors": {"e": [1]},
		"shops": {"e": ["RELOJERÍA MONTIEL", "portal", "CONFITERÍA LA GLORIA"]}},
	"MayorOestNord": {"style": &"historic", "wall": ALMAGRA, "side": ROSE, "parapet": STONE, "trim": LIME, "awning": GREEN_CLOTH,
		"wood": BROWN_WOOD, "wood_b": BLUE_WOOD, "shutter": BROWN_WOOD, "bay": WHITE_WOOD, "miradors": {"e": [0, 3], "n": [0, 5]},
		"shops": {"e": ["SOMBRERERÍA FUENTES", "HELADOS", "ENCAJES Y MANTILLAS AMPARO"], "n": ["Café del Cardenal", "", "portal", "Abanicos Casa Bernal"]}},
	"MayorEstSud": {"style": &"historic", "wall": CREAM, "side": SAND, "parapet": STONE, "trim": STONE, "awning": OCHRE_CLOTH,
		"wood": GREEN_WOOD, "wood_b": BROWN_WOOD, "shutter": GREEN_WOOD, "bay": GREEN_WOOD, "miradors": {"w": [1, 2]}, "turret": "sw",
		"shops": {"w": ["LIBRERÍA ANTICUARIA BELTRÁN", "portal", "JOYERÍA ROSELL"]}},
	"EdificioModerno": {"style": &"vidriera", "wall": Color(0.77, 0.66, 0.48), "side": SAND, "parapet": SAND, "trim": SAND,
		"awning": GREEN_CLOTH, "base": &"carreu", "base_color": Color(0.74, 0.63, 0.46)},
	# Passeig del riu, damunt de la muralla.
	"RiberaEstA": {"style": &"historic", "wall": ROSE, "side": SAND, "parapet": STONE, "trim": LIME, "awning": GREEN_CLOTH,
		"wood": BROWN_WOOD, "shutter": BROWN_WOOD, "bay": WHITE_WOOD, "miradors": {"s": [1, 2]}},
	"RiberaEstB": {"style": &"historic", "wall": WATER, "side": CREAM, "parapet": STONE, "trim": LIME, "awning": RED_CLOTH,
		"wood": GREEN_WOOD, "shutter": GREEN_WOOD, "bay": WHITE_WOOD, "miradors": {"s": [2]}},
	"RiberaEstC": {"style": &"historic", "wall": ALBERO, "side": SAND, "parapet": STONE, "trim": STONE, "awning": GREEN_CLOTH,
		"wood": RED_WOOD, "shutter": GREEN_WOOD},
	# Plaça i Adoberías.
	"PlazaPonent": {"style": &"historic", "wall": WATER, "side": CREAM, "parapet": STONE, "trim": LIME, "awning": OCHRE_CLOTH,
		"wood": BLUE_WOOD, "wood_b": BROWN_WOOD, "shutter": GREEN_WOOD, "bay": WHITE_WOOD, "miradors": {"e": [1]},
		"shops": {"e": ["CERERÍA SANTA CLARA", "portal", "BELENES EL ANGELICO"], "w": ["SASTRERÍA OLMOS", "portal", ""]}},
	"AdoberiasNord": {"style": &"historic", "wall": SAND, "side": ROSE, "parapet": STONE, "trim": STONE, "awning": RED_CLOTH,
		"wood": BROWN_WOOD, "shutter": BROWN_WOOD, "bay": GREEN_WOOD, "miradors": {"n": [1]},
		"shops": {"e": ["", "CURTIDOS HIJOS DE SEVILLA", "portal", "", ""], "n": ["", "portal", "", ""]}},
	"AdoberiasSud": {"style": &"historic", "wall": ALMAGRA, "side": SAND, "parapet": STONE, "trim": STONE, "awning": GREEN_CLOTH,
		"wood": BROWN_WOOD, "shutter": GREEN_WOOD, "shops": {"e": ["", "", "portal", "", ""]}},
	"PonentNord": {"style": &"historic", "wall": CREAM, "side": ROSE, "parapet": STONE, "trim": STONE, "awning": GREEN_CLOTH,
		"wood": GREEN_WOOD, "shutter": GREEN_WOOD, "bay": WHITE_WOOD, "miradors": {"e": [2, 6], "s": [1, 3]}, "shops": {"s": ["", "portal", "", ""]}},
	"FonsPalacio": {"hidden": {"s": [-60.0, -44.0]}, "style": &"historic", "wall": BLUE, "side": SAND, "parapet": STONE, "trim": LIME, "awning": RED_CLOTH,
		"wood": BROWN_WOOD, "shutter": BROWN_WOOD},
	"FonsCatedral": {"style": &"historic", "wall": ALBERO, "side": CREAM, "parapet": STONE, "trim": STONE, "awning": GREEN_CLOTH,
		"wood": GREEN_WOOD, "shutter": GREEN_WOOD},
	# Carrer d'El Coso.
	"CosoNord": {"style": &"historic", "wall": ROSE, "side": CREAM, "parapet": STONE, "trim": LIME, "awning": GREEN_CLOTH,
		"wood": GREEN_WOOD, "shutter": GREEN_WOOD},
	"CosoEst": {"hidden": {"w": [-58.0, -38.0], "s": [44.0, 60.0]}, "style": &"historic", "wall": SAND, "side": ROSE, "parapet": STONE, "trim": STONE, "awning": RED_CLOTH,
		"wood": BROWN_WOOD, "shutter": BROWN_WOOD, "bay": WHITE_WOOD, "miradors": {"s": [1]},
		"shops": {"s": ["NOTARÍA", "portal", "", "", ""]}},
	"CalleCosoFons": {"style": &"historic", "wall": ALMAGRA, "side": SAND, "parapet": STONE, "trim": LIME, "awning": OCHRE_CLOTH,
		"wood": GREEN_WOOD, "shutter": GREEN_WOOD, "bay": WHITE_WOOD, "miradors": {"w": [1]}, "shops": {"w": ["BOTICA DEL COSO", "portal"]}},
	"HospitalEst": {"hidden": {"n": [44.0, 60.0]}, "style": &"historic", "wall": ALBERO, "side": CREAM, "parapet": STONE, "trim": STONE, "awning": RED_CLOTH,
		"wood": RED_WOOD, "wood_b": BROWN_WOOD, "shutter": GREEN_WOOD, "bay": GREEN_WOOD, "miradors": {"n": [4]},
		"shops": {"n": ["", "", "portal", "Bodega La Parra", "TABERNA", "Taberna El Rejoneo"]}},
	# Pasaje del Cardenal.
	"PasajeSud": {"style": &"deco", "wall": Color(0.80, 0.75, 0.64), "side": CREAM, "parapet": STONE, "awning": GREEN_CLOTH, "wood": BROWN_WOOD},
	"PasajeFons": {"hidden": {"w": [15.6, 28.0]}, "style": &"historic", "wall": CREAM, "side": SAND, "parapet": STONE, "trim": STONE, "awning": GREEN_CLOTH,
		"wood": BROWN_WOOD, "shutter": BROWN_WOOD},
	# Riba sud: la ciutat popular.
	"RibaSudA": {"style": &"popular_mao", "wall": BRICK, "side": CREAM, "parapet": Color(0.66, 0.60, 0.48), "awning": GREEN_CLOTH},
	"RibaSudB": {"style": &"popular_formigo", "wall": RAW, "side": SAND, "parapet": Color(0.62, 0.47, 0.35), "awning": OCHRE_CLOTH, "base": &"local"},
	"RibaSudC": {"style": &"popular_guix", "wall": ALBERO, "side": CREAM, "parapet": CREAM, "awning": RED_CLOTH, "base": &"local"},
	"RibaSudD": {"style": &"popular_mao", "wall": Color(0.62, 0.48, 0.37), "side": SAND, "parapet": Color(0.70, 0.64, 0.52), "awning": GREEN_CLOTH},
	"RibaSudFons": {"style": &"popular_formigo", "wall": RAW, "side": SAND, "parapet": RAW, "awning": OCHRE_CLOTH},
}
