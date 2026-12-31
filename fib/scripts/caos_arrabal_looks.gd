extends RefCounted
## Aspecte de cada edifici d'**El Arrabal 2.0**. Les mides són a
## `caos_arrabal_blocks.gd` i no es toquen des d'aquí; les claus són les de
## `caos_ensanche_looks.gd`, i a més:
##
##   - `bare`: cel·les sense galeria als extrems, on ja hi ha un bloc veí
##   - `stairs`: cel·les on va una torre d'escala, per cara
##   - `shops`: comerços dels baixos per cara, en ordre; "" deixa un local buit
##   - `mural`: pintura d'una mitgera: [text, amplada, cota de baix]
##
## El formigó vist mana a ponent i a llevant; al nord hi ha els blocs baixos,
## crema i rosa.

const RAW := Color(0.60, 0.57, 0.51)
const RAW_WARM := Color(0.62, 0.55, 0.45)
const RAW_DARK := Color(0.52, 0.50, 0.46)
const CREAM := Color(0.80, 0.71, 0.54)
const PINK := Color(0.75, 0.55, 0.48)
const SAND := Color(0.70, 0.62, 0.48)
const OCHRE := Color(0.74, 0.56, 0.35)
const BRICK := Color(0.50, 0.33, 0.235)
const BRICK_PALE := Color(0.62, 0.48, 0.37)
const GREEN_CLOTH := Color(0.20, 0.36, 0.24)
const RED_CLOTH := Color(0.52, 0.17, 0.14)
const OCHRE_CLOTH := Color(0.68, 0.48, 0.20)
const BLUE_CLOTH := Color(0.20, 0.32, 0.46)

const LOOKS := {
	# Ponent, darrere el mercat.
	"BlocCobertizo": {"style": &"popular_formigo", "wall": RAW, "side": SAND, "parapet": Color(0.64, 0.60, 0.52),
		"awning": GREEN_CLOTH, "stairs": {"e": [2, 9]}},
	"BlocNordOest": {"style": &"popular_formigo", "wall": RAW_WARM, "side": CREAM, "parapet": Color(0.58, 0.43, 0.32),
		"awning": OCHRE_CLOTH, "base": &"local", "bare": [0, 1], "stairs": {"e": [4]},
		"shops": {"e": ["Peña El Azarbe", "", "RECAMBIOS SURESTE", "", "TALLERES MULERO"]}},
	"BlocPonentSud": {"style": &"popular_guix", "wall": OCHRE, "side": SAND, "parapet": CREAM,
		"awning": RED_CLOTH, "bare": [1, 0], "stairs": {"e": []}},
	"BlocSudOest": {"style": &"popular_mao", "wall": BRICK, "side": CREAM, "parapet": Color(0.66, 0.60, 0.48),
		"awning": GREEN_CLOTH, "base": &"local",
		"shops": {"n": ["", "", "Droguería Conchi", "", "TODO A CIEN", ""], "e": ["BAZAR LEVANTE", "", "PELUQUERÍA MARI CRUZ"]}},
	# Nord: cinc plantes, crema i rosa.
	"LinealNordOest": {"style": &"popular_guix", "wall": CREAM, "side": PINK, "parapet": Color(0.76, 0.70, 0.58),
		"awning": GREEN_CLOTH, "base": &"local", "bare": [9, 0], "stairs": {"s": [13]},
		"shops": {"s": ["ASOCIACIÓN DE VECINOS", "", "Bar Los Cañizos", "BAR"]}},
	"LinealNordEst": {"style": &"popular_guix", "wall": PINK, "side": CREAM, "parapet": Color(0.78, 0.68, 0.56),
		"awning": BLUE_CLOTH, "base": &"local", "bare": [0, 11], "stairs": {"s": [7]},
		"shops": {"s": ["LOCUTORIO EL PUENTE"]}},
	"BlocPosada": {"style": &"popular_mao", "wall": BRICK_PALE, "side": SAND, "parapet": Color(0.70, 0.64, 0.52),
		"awning": RED_CLOTH, "stairs": {"w": [2], "e": [2], "s": []}},
	# Llevant: el pati de les Barracas.
	"BlocNordEst": {"style": &"popular_mao", "wall": BRICK, "side": SAND, "parapet": Color(0.62, 0.56, 0.46),
		"awning": OCHRE_CLOTH, "base": &"local", "bare": {"s": [0, 4]}, "stairs": {"s": [2], "w": [4]},
		"shops": {"s": ["Churrería La Paz", "CHURROS", ""]}},
	"BlocLlevant": {"style": &"popular_formigo", "wall": RAW_DARK, "side": SAND, "parapet": Color(0.60, 0.56, 0.49),
		"awning": GREEN_CLOTH},
	"BlocSudEst": {"style": &"popular_formigo", "wall": RAW, "side": OCHRE, "parapet": Color(0.66, 0.50, 0.38),
		"awning": BLUE_CLOTH, "base": &"local",
		"shops": {"w": ["VIDEOCLUB ORIÓN", "VÍDEO", ""]}},
	# Entre l'avinguda i el pati, amb les mitgeres pintades.
	"TorrePati": {"style": &"popular_formigo", "wall": RAW_WARM, "side": CREAM, "parapet": Color(0.62, 0.47, 0.35),
		"awning": OCHRE_CLOTH, "base": &"local", "mural": {"s": ["Refrescos SEGURA", 6.6, 5.4]},
		"shops": {"w": ["ALIMENTACIÓN 24 HORAS", "Frutas La Acequia"], "e": ["", ""]}},
	"BlocPati": {"style": &"popular_guix", "wall": SAND, "side": CREAM, "parapet": Color(0.72, 0.52, 0.42),
		"awning": GREEN_CLOTH, "base": &"local", "mural": {"s": ["HUERTA VIVA", 5.4, 3.2]},
		"shops": {"w": ["KEBAB", "KEBAB ORIENTE", "CARNICERÍA HERMANOS NICOLÁS"]}},
	# Baixos sota els blocs aixecats.
	"BaixosPonent": {"wall": Color(0.46, 0.42, 0.37), "parapet": SAND, "awning": GREEN_CLOTH,
		"shops": {"e": ["", "portal", "", "", "", "", "", "portal", ""]}},
	"CobertizoModel": {"wall": Color(0.55, 0.47, 0.36), "parapet": SAND, "awning": GREEN_CLOTH, "pier": Color(0.34, 0.30, 0.26)},
	"PosadaModel": {"wall": Color(0.58, 0.36, 0.26), "parapet": CREAM, "awning": RED_CLOTH, "pier": Color(0.60, 0.54, 0.44),
		"shops": {"s": ["", "", ""], "w": ["", "", "portal", ""], "e": ["portal", "", "", ""]}},
}
