extends RefCounted
## Maqueta de **Barcelona · Montjuïc**: el castell i la guarnició de la CdE, amb la ciutat i el port als peus.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud i es puja cap al castell, que és al nord.
##   z  22..62    jardins morts i control de la CdE (y 0).
##   z   2..22    terrassa del mirador (y 2,08).
##   z -10..2     esplanada, fossat eixut (z -10..-4) i pont (y 4,16).
##   z -50..-10   castell: muralles de 7 m amb quatre baluards i el pati d'armes. No hi ha cap peça de
##                castell: les muralles són files de `TERRES`.
## La ciutat i el mar són 18 m més avall.

const HORA := 9.0
const ARRIBADA := [0.0, 0.2, 58.6, 0.0]
const PERIMETRE := {"sud": "", "ponent": "terra", "llevant": "terra"}
const LIMITS := [48.0, -58.0, 65.4]
const SORTIDES := [
	["barcelona", &"barcelona_from_montjuic", "L'EIXAMPLE", 0.0, 0.0, 63.2, 6.0, 1.2],
]
const COLOR_LLUM := Color(0.95, 0.94, 0.90)

const A := 2.08
const B := 4.16
const MUR := B + 7.0
const BALUARD := B + 8.2
const FONDO := 0.9
const PLA := -18.0

const TERRES := [
	[-52, 52, 22, 66, 0.0, "MAT_KcEarth", -8.6, "MAT_KcStoneMontjuic"],
	[-52, 52, 2, 22, A, "MAT_KcPanot", -8.6, "MAT_KcStoneMontjuic"],
	[-52, 52, -4, 2, B, "MAT_KcStoneMontjuic", -8.6, "MAT_KcStoneCourse"],
	[-52, 52, -10, -4, FONDO, "MAT_KcEarth", -8.6, "MAT_KcStoneMontjuic"],
	[-52, 52, -62, -10, B, "MAT_KcStoneMontjuic", -8.6, "MAT_KcStoneCourse"],
	[-2.4, 2.4, -10.1, -3.9, B + 0.02, "MAT_KcCdeConcrete", B - 0.5, "MAT_KcCdeConcrete"],
	# Muralles, amb el pas de la porta i la llinda
	[-34, -2.2, -14.2, -10.2, MUR, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[2.2, 34, -14.2, -10.2, MUR, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[-2.2, 2.2, -14.0, -10.4, MUR, "MAT_KcStoneCourse", B + 4.2, "MAT_KcStoneCourse"],
	[-34, -30, -46, -14.2, MUR, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[30, 34, -46, -14.2, MUR, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[-34, 34, -50, -46, MUR, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	# Baluards de cantonada
	[-41, -33.6, -17, -10.4, BALUARD, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[33.6, 41, -17, -10.4, BALUARD, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[-41, -33.6, -52, -44, BALUARD, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	[33.6, 41, -52, -44, BALUARD, "MAT_KcStoneCourse", B - 0.1, "MAT_KcStoneCourse"],
	# Cordó de pedra i ampit amb merlets, per la banda de fora
	[-33.6, 33.6, -10.5, -9.95, MUR - 1.0, "MAT_KcStoneMontjuic", MUR - 1.35, "MAT_KcStoneMontjuic"],
	[-34.25, -33.7, -44, -17, MUR - 1.0, "MAT_KcStoneMontjuic", MUR - 1.35, "MAT_KcStoneMontjuic"],
	[33.7, 34.25, -44, -17, MUR - 1.0, "MAT_KcStoneMontjuic", MUR - 1.35, "MAT_KcStoneMontjuic"],
	[-32.4, -30, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-28.5, -26.1, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-24.6, -22.2, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-20.7, -18.3, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-16.8, -14.4, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-12.9, -10.5, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-9, -6.6, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-5.1, -2.7, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-1.2, 1.2, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[2.7, 5.1, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[6.6, 9, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[10.5, 12.9, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[14.4, 16.8, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[18.3, 20.7, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[22.2, 24.6, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[26.1, 28.5, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[30, 32.4, -10.9, -10.25, MUR + 1.1, "MAT_KcStoneMontjuic", MUR - 0.1, "MAT_KcStoneMontjuic"],
	[-41.25, -33.4, -17.25, -10.15, BALUARD - 0.9, "MAT_KcStoneMontjuic", BALUARD - 1.25, "MAT_KcStoneMontjuic"],
	[-41.25, -33.4, -52.25, -43.75, BALUARD - 0.9, "MAT_KcStoneMontjuic", BALUARD - 1.25, "MAT_KcStoneMontjuic"],
	[33.4, 41.25, -17.25, -10.15, BALUARD - 0.9, "MAT_KcStoneMontjuic", BALUARD - 1.25, "MAT_KcStoneMontjuic"],
	[33.4, 41.25, -52.25, -43.75, BALUARD - 0.9, "MAT_KcStoneMontjuic", BALUARD - 1.25, "MAT_KcStoneMontjuic"],
	# Falda de la muntanya i fons del port
	[-74, 74, -84, 76, -8.0, "MAT_KcEarth", PLA - 0.5, "MAT_KcRubblework"],
	[-460, 460, 90, 460, PLA - 3.0, "MAT_KcArenaSand", PLA - 4.0, "MAT_KcArenaSand"],
	[-460, 460, 84, 90, PLA + 0.02, "MAT_KcPanot", PLA - 4.0, "MAT_KcStoneMontjuic"],
]

const AIGUA := [[-460, 460, 90, 460, PLA - 1.2, "mar"]]

const PECES := [
	# --- Passos cap als altres llocs ---
	["CDE_PortaControl", 0, 0, 63.2, 0],
	# --- Jardins morts i control --------------------------------------------------------
	["CDE_PortaControl", 0, 0, 44.0, 0],
	["CDE_TorreGuaita", -10.0, 0, 40.0, 0],
	["CDE_Tauler", 8.6, 0, 50.0, -20],
	["CDE_PatrullaSisRodes", 11.0, 0, 34.0, 60],
	["CDE_QuioscRacions", -14.0, 0, 52.0, 0],
	["CDE_Font", 15.0, 0, 53.0, 0],
	["BCN_TorreTeleferic", 38.0, 0, 48.0, 0],
	["BCN_FontFigures", -24.0, 0, 34.0, 0],
	["BCN_QuioscFlors", -34.0, 0, 50.0, 90],
	["BCN_FanalBanc", -16.0, 0, 32.0, 0],
	["BCN_FanalBanc", 20.0, 0, 32.0, 0],
	# --- Les dues pujades --------------------------------------------------------------------
	["GRX_RampaEmpedrada", 0, 0, 34.0, 0],
	["GRX_RampaEmpedrada", 0, A, 14.0, 0],
	# --- Terrassa del mirador ---------------------------------------------------------------------
	["BCN_FontFigures", 12.0, A, 14.0, 0],
	["BCN_FanalBanc", -10.0, A, 17.0, 0],
	["BCN_FanalBanc", 24.0, A, 17.0, 0],
	["BCN_FanalBanc", -28.0, A, 17.0, 0],
	["BCN_HortPati", -20.0, A, 10.0, 0],
	["CDE_Megafon", 6.0, A, 17.6, 0],
	# --- Porta del castell ------------------------------------------------------------------------------
	["CDE_Estendard", -5.0, B + 0.6, -10.2, 0, {"clavada": true}],
	["CDE_Estendard", 5.0, B + 0.6, -10.2, 0, {"clavada": true}],
	["CDE_Fanal", -4.0, B, -0.6, 0],
	["CDE_Fanal", 4.0, B, -0.6, 0],
	# --- Pati d'armes ---------------------------------------------------------------------------------------
	["CDE_Bandera", 0, B, -24.0, 0],
	["KC_MilAntena", 9.0, B, -23.0, 0],
	["CDE_Transformador", 16.0, B, -20.0, 0],
	["CDE_Diposit", 23.6, B, -22.0, 0],
	["CDE_Barraco", -20.0, B, -21.0, 0],
	["CDE_Barraco", -20.0, B, -30.0, 0],
	["CDE_Barraco", -20.0, B, -39.0, 0],
	["CDE_CamioBlindat", 24.0, B, -37.0, 0],
	["CDE_RemolcNuclis", 19.0, B, -37.0, 0],
	["CDE_UrnaCabina", 5.4, B, -40.0, 0],
	["CDE_Tribuna", -4.6, B, -41.0, 0],
	["CDE_Font", 9.4, B, -32.0, 0],
	["CDE_CarroRepartiment", -8.6, B, -29.0, 30],
	# --- A dalt de les muralles ----------------------------------------------------------------------------------
	["CDE_TorreGuaita", -37.3, BALUARD, -13.6, 0, {"fons": true}],
	["CDE_TorreGuaita", 37.3, BALUARD, -48.0, 0, {"fons": true}],
	["CDE_Bandera", 37.3, BALUARD, -13.6, 0],
	["CDE_Megafon", -37.3, BALUARD, -48.0, 0],
]

const TIRES := [
	["CDE_Mur", -6.0, 0, 63.2, 0, 11, [-4, 0, 0]],
	["CDE_Mur", 6.2, 0, 63.2, 0, 11, [4, 0, 0]],
	["CDE_Mur", -6.0, 0, 44.0, 0, 11, [-4, 0, 0]],
	["CDE_Mur", 6.2, 0, 44.0, 0, 6, [4, 0, 0]],
	["CDE_TancaCua", -2.7, 0, 49.0, 90, 4, [0, 0, 2]],
	["BCN_PlatanMort", -30.0, 0, 27.0, 0, 3, [-8, 0, 0]],
	["BCN_PlatanMort", 28.0, 0, 27.0, 90, 3, [8, 0, 0]],
	["BCN_PlatanMort", -22.0, 0, 57.0, 40, 4, [-7, 0, 0]],
	["BCN_PlatanMort", 34.0, A, 9.0, 60, 2, [9, 0, 0]],
	["BCN_PlatanMort", -34.0, A, 9.0, 20, 2, [-9, 0, 0]],
	["CDE_Fanal", -10.0, B, -45.4, 0, 3, [10, 0, 0]],
]

const FONS := {
	"terra": "MAT_KcPanot", "forat": [-460, 460, 84, 460], "y": PLA,
	"barri": {"pas": 19.0, "radi": 235.0, "mida": [14, 17], "alt": [12.0, 20.0], "buit": 0.08, "marge": 6.0, "plana": true, "y": PLA,
		"paret": "MAT_KcStuccoOchre", "teulada": "MAT_RoofTile", "sense": [[-86, 86, -96, 90]]},
	"serra": {"baix": 26.0, "alt": 62.0},
}

const VISTES := {
	"1_arribada": [0, 1.7, 59, 0, 5, 10],
	"2_jardins": [-14, 1.7, 41, -22, 5, 24],
	"3_mirador": [6, 3.8, 8, 34, 6, 70],
	"4_porta": [2.4, 5.9, 1.4, -1, 8, -14],
	"5_pati": [3, 5.9, -16.5, 2, 6, -40],
	"6_general": [-66, 44, 70, 4, 0, -10],
	"7_antena": [-9, 5.9, -34, 14, 8, -20],
}
