extends RefCounted
## Maqueta de **Zaragoza**: l'interior de l'Assemblea de la Confederació de l'Ebre.
## Taula per a `maqueta_world.gd`; l'escena hereta de `maqueta_interior.tscn`.
##
## X cap a l'est, Z cap al sud. L'hemicicle té el centre a l'origen i mira al nord.
##   z  15..21    vestíbul: s'hi entra pel sud.
##   z   0..11    hemicicle de quatre mòduls, amb un passadís de 2 m al voltant.
##   z  -8..-2    estrada presidencial.

const INTERIOR := true
const HORA := 11.0
const SOL := [58.0, 24.0, 2.4]
const ARRIBADA := [0.0, 0.2, 17.0, 0.0]
const SORTIDES := [["zaragoza", &"zaragoza_from_asamblea", "LA RIBERA", 0.0, 0.0, 20.6, 2.8, 0.4, "porta"]]
const LIMITS := [14.0, -9.0, 21.4]
const COLOR_LLUM := Color(1.0, 0.86, 0.62)

const BLANCA := Color(1.0, 0.93, 0.82)

const MUR := "MAT_KcConcreteWhite"
const FUSTA := "MAT_KcVarnishedWood"
const PEDRA := "MAT_KcStoneAlabaster"
const LLAUTO := "MAT_KcBrassPolished"
const ALT := 9.0

const TERRES := [
	[-14.4, 14.4, -9.2, 21.6, 0.0, "MAT_KcMarbleWhite", -0.5, MUR],
	# Sanefa fosca al voltant de l'hemicicle i catifa fins a l'estrada
	[-13.0, 13.0, -8.0, -7.8, 0.012, "MAT_KcSlate", -0.01, "MAT_KcSlate"],
	[-12.9, -12.7, -7.8, 14.8, 0.012, "MAT_KcSlate", -0.01, "MAT_KcSlate"],
	[12.7, 12.9, -7.8, 14.8, 0.012, "MAT_KcSlate", -0.01, "MAT_KcSlate"],
	[-13.0, 13.0, 14.8, 15.0, 0.012, "MAT_KcSlate", -0.01, "MAT_KcSlate"],
	[-1.1, 1.1, 12.0, 20.8, 0.018, "MAT_KcTarpBlue", -0.01, "MAT_KcTarpBlue"],
	# Parets de la sala
	[-14.2, -13.6, -9.0, 16.0, ALT, MUR, -0.3, MUR],
	[13.6, 14.2, -9.0, 16.0, ALT, MUR, -0.3, MUR],
	[-13.6, 13.6, -9.0, -8.4, ALT, MUR, -0.3, MUR],
	[-13.6, -1.9, 15.4, 16.0, ALT, MUR, -0.3, MUR],
	[1.9, 13.6, 15.4, 16.0, ALT, MUR, -0.3, MUR],
	[-1.9, 1.9, 15.4, 16.0, ALT, MUR, 3.5, MUR],
	# Arrambador de fusta amb un fil de llautó
	[-13.6, -13.48, -8.3, 15.3, 2.4, FUSTA, 0.0, FUSTA],
	[13.48, 13.6, -8.3, 15.3, 2.4, FUSTA, 0.0, FUSTA],
	[-13.4, 13.4, -8.4, -8.28, 2.4, FUSTA, 0.0, FUSTA],
	[-13.4, -2.3, 15.28, 15.4, 2.4, FUSTA, 0.0, FUSTA],
	[2.3, 13.4, 15.28, 15.4, 2.4, FUSTA, 0.0, FUSTA],
	[-13.6, -13.52, -8.3, 15.3, 2.56, LLAUTO, 2.44, LLAUTO],
	[13.52, 13.6, -8.3, 15.3, 2.56, LLAUTO, 2.44, LLAUTO],
	# Portalada: brancals i llinda d'alabastre
	[-2.3, -1.9, 15.1, 16.06, 3.9, PEDRA, 0.0, PEDRA],
	[1.9, 2.3, 15.1, 16.06, 3.9, PEDRA, 0.0, PEDRA],
	[-1.85, 1.85, 15.12, 16.04, 3.88, PEDRA, 3.45, PEDRA],
	# Sostre amb la claraboia damunt de l'hemicicle
	[-14.2, -6.0, -9.0, 16.0, ALT + 0.7, MUR, ALT, MUR],
	[6.0, 14.2, -9.0, 16.0, ALT + 0.7, MUR, ALT, MUR],
	[-6.0, 6.0, -9.0, -1.0, ALT + 0.7, MUR, ALT, MUR],
	[-6.0, 6.0, 10.0, 16.0, ALT + 0.7, MUR, ALT, MUR],
	# Cornisa esglaonada
	[-13.6, -12.8, -8.4, 15.4, ALT - 0.02, MUR, ALT - 0.55, MUR],
	[12.8, 13.6, -8.4, 15.4, ALT - 0.02, MUR, ALT - 0.55, MUR],
	[-12.7, 12.7, -8.4, -7.6, ALT - 0.02, MUR, ALT - 0.55, MUR],
	[-12.7, 12.7, 14.6, 15.4, ALT - 0.02, MUR, ALT - 0.55, MUR],
	# Marc de la claraboia
	[-6.3, -5.9, -1.3, 10.3, ALT + 0.02, LLAUTO, ALT - 0.12, LLAUTO],
	[5.9, 6.3, -1.3, 10.3, ALT + 0.02, LLAUTO, ALT - 0.12, LLAUTO],
	[-5.8, 5.8, -1.3, -0.9, ALT + 0.02, LLAUTO, ALT - 0.12, LLAUTO],
	[-5.8, 5.8, 9.9, 10.3, ALT + 0.02, LLAUTO, ALT - 0.12, LLAUTO],
	# Vestíbul
	[-4.6, -4.0, 16.0, 21.4, 4.4, MUR, -0.3, MUR],
	[4.0, 4.6, 16.0, 21.4, 4.4, MUR, -0.3, MUR],
	[-4.0, 4.0, 20.8, 21.4, 4.4, MUR, -0.3, MUR],
	[-4.6, 4.6, 16.0, 21.4, 5.0, MUR, 4.4, MUR],
	[-1.4, 1.4, 20.62, 20.8, 3.0, FUSTA, 0.0, FUSTA],
	[-0.03, 0.03, 20.56, 20.7, 2.9, LLAUTO, 0.05, LLAUTO],
]

const FILERES := [
	# Pilastres de les parets llargues i del fons
	[6, 0, 0, 4.6, [-13.6, -13.2, -8.0, -7.2, ALT - 0.6, PEDRA, 0.0, PEDRA]],
	[6, 0, 0, 4.6, [13.2, 13.6, -8.0, -7.2, ALT - 0.6, PEDRA, 0.0, PEDRA]],
	[2, 13.6, 0, 0, [-7.2, -6.4, -8.4, -8.0, ALT - 0.6, PEDRA, 0.0, PEDRA]],
	[2, 13.6, 0, 0, [-7.2, -6.4, 15.0, 15.4, ALT - 0.6, PEDRA, 0.0, PEDRA]],
	# Barres de la claraboia, en els dos sentits i a dues cotes
	[7, 1.5, 0, 0, [-4.55, -4.45, -1.0, 10.0, ALT + 0.62, "MAT_KcCdeBronze", ALT + 0.45, "MAT_KcCdeBronze"]],
	[6, 0, 0, 1.6, [-6.0, 6.0, 0.55, 0.65, ALT + 0.42, "MAT_KcCdeBronze", ALT + 0.28, "MAT_KcCdeBronze"]],
]

const AIGUA := [[-6.0, 6.0, -1.0, 10.0, ALT + 0.66, "MAT_KcGlassFrost"]]

const PECES := [
	["ZGZ_Estrada", 0, 0, -5.2, 0],
	["CDE_Estendard", -9.8, 3.0, -8.34, 0, {"clavada": true}],
	["CDE_Estendard", 9.8, 3.0, -8.34, 0, {"clavada": true}],
	["CDE_Bust", -9.8, 0, -6.4, 0],
	["CDE_Bust", 9.8, 0, -6.4, 0],
	["CDE_UrnaCabina", -9.9, 0, 14.0, 180],
	["CDE_UrnaCabina", 9.9, 0, 14.0, 180],
	["CDE_Banc", -5.0, 0, 14.7, 180],
	["CDE_Banc", 5.0, 0, 14.7, 180],
	["CDE_Banc", -3.4, 0, 18.4, 90],
	["CDE_Banc", 3.4, 0, 18.4, -90],
	["RV_DecoFernPedestal", -3.2, 0, 16.7, 0],
	["RV_DecoFernPedestal", 3.2, 0, 16.7, 0],
	["RV_DecoLightColumn", -6.0, 0, -5.6, 0],
	["RV_DecoLightColumn", 6.0, 0, -5.6, 0],
	["RV_ChandelierDecoLarge", -9.6, ALT, 3.0, 0],
	["RV_ChandelierDecoLarge", 9.6, ALT, 3.0, 0],
	["RV_ChandelierDecoLarge", 0, ALT, 12.4, 0],
	["RV_ChandelierDecoLarge", 0, ALT, -4.2, 0],
	["RV_ChandelierDecoMedium", 0, 4.4, 18.4, 0],
]

const TIRES := [
	["CDE_Estendard", -13.54, 3.0, -4.9, 90, 4, [0, 0, 4.6], {"clavada": true}],
	["CDE_Estendard", 13.54, 3.0, -4.9, -90, 4, [0, 0, 4.6], {"clavada": true}],
	["CDE_Banc", -13.0, 0, -4.9, 90, 2, [0, 0, 4.6]],
	["CDE_Banc", 13.0, 0, -4.9, -90, 2, [0, 0, 4.6]],
]

## Radi zero: els mòduls tenen el seu centre a l'origen i només cal girar-los.
const RODES := [["ZGZ_Hemicicle", 0, 0, 0, 0.0, 8, -2, 1, 180, {"desfasa": 22.5}]]

## Passadís del voltant, peu de l'estrada, primera fila, escales de dalt i urnes.
const PASSOS := [[-12.4, 0, 4], [12.4, 0, 4], [0, 0, 1], [0, 0, 12.6], [9.9, 0, 12.4], [2.6, 0.9, -4.0]]

const LLUMS := [
	# Claror de la claraboia i aranyes
	[0.0, 7.6, 4.5, 18.0, 3.0, Color(0.92, 0.95, 1.0)],
	[-9.6, 6.2, 3.0, 13.0, 3.0, BLANCA], [9.6, 6.2, 3.0, 13.0, 3.0, BLANCA],
	[0.0, 6.2, 12.4, 13.0, 3.0, BLANCA], [0.0, 6.0, -4.2, 13.0, 2.8, BLANCA],
	[0.0, 3.0, 18.4, 7.0, 1.5, COLOR_LLUM],
]

const FONS := {}

const VISTES := {
	"1_arribada": [0, 1.7, 19.4, 0, 2.2, 4],
	"2_hemicicle": [0.6, 3.2, 12.6, 0, 1.8, -5],
	"3_estrada": [0, 1.7, 2.4, 0, 2.8, -6],
	"4_des_de_l_estrada": [0, 2.9, -4.6, 0, 1.6, 8],
	"5_passadis": [-12.6, 1.7, -6.2, -9.4, 2.2, 10],
	"6_bust": [-8.0, 1.7, -3.0, -10.4, 2.6, -8],
}
