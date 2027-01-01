extends RefCounted
## Maqueta de **Granada · La Vega**: l'horta que dona de menjar al Tecnat. Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud; l'Alhambra és al nord i es veu des de tot arreu.
##   eix x 0        passeig amb canal, de l'entrada a la porta de nivells.
##   x -48..-6      ponent: camps i cases dels humans que hi treballen. Net i senzill.
##   x   6..48      llevant: hivernacles, drons i laboratori de cultiu dels mutants.
##   z  34..58      entrada: hi arriben els combois de la CdE amb els nuclis.

const HORA := 9.8
const ARRIBADA := [0.0, 0.2, 57.5, 0.0]
const PERIMETRE := {"nord": "terra", "sud": "", "ponent": "filat", "llevant": "filat"}
const LIMITS := [50.0, -58.0, 66.0]
const SORTIDES := [
	["granada", &"granada_from_vega", "GRANADA", 0.0, 0.0, 64.4, 6.0, 1.4],
	["granada", &"granada_from_vega", "GRANADA", 0.0, 0.0, -53.0, 6.0, 1.6],
]
const COLOR_LLUM := Color(1.0, 0.86, 0.62)

const TERRES := [
	[-54, -2, -62, 34, 0.0, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
	[2, 54, -62, 34, 0.0, "MAT_KcLimestone", -0.5, "MAT_KcLimestone"],
	[-54, 54, 34, 70, 0.0, "MAT_KcBrickAragon", -0.5, "MAT_KcBrickAragon"],
	[-2, 2, -62, 34, -0.02, "MAT_KcLimestone", -0.5, "MAT_KcLimestone"],
	# El turó de l'Alhambra, de fons
	[-130, 130, -170, -92, 15.0, "MAT_KcEarth", -1.0, "MAT_KcRubblework"],
]

const PECES := [
	["TEC_ArcPorta", 0, 0, 63.0, 180],
	# --- Entrada: el comboi de la CdE descarrega ------------------------------------------
	["TEC_Bandera", -6.0, 0, 50.0, 0],
	["TEC_Bandera", 6.0, 0, 50.0, 0],
	["TEC_PalVeu", 9.0, 0, 44.0, 0],
	["CDE_RemolcNuclis", 20.0, 0, 46.0, 90],
	["CDE_CamioBlindat", 29.4, 0, 46.0, 90],
	["CDE_PatrullaSisRodes", 38.0, 0, 47.0, 70],
	["TEC_NodeEnergia", 18.0, 0, 39.6, 0],
	["TEC_NodeEnergia", 23.0, 0, 39.6, 0],
	["TEC_DronVigilancia", 13.0, 0, 42.0, 0],
	["TEC_TaulellRepartiment", -14.0, 0, 42.0, 0],
	["TEC_DipositAigua", -8.4, 0, 40.0, 0],
	["GRX_Aljibe", -22.0, 0, 42.0, 0],
	# --- Ponent: cases i serveis dels humans ---------------------------------------------------
	["TEC_CasaPati", -34.0, 0, 46.0, 90],
	["TEC_Safareig", -42.0, 0, 24.0, 90],
	["TEC_EscolaOberta", -32.0, 0, 24.6, 0],
	["TEC_BancRajola", -24.6, 0, 22.0, -90],
	# --- Llevant: cultiu dels mutants ---------------------------------------------------------------
	["TEC_MollDrons", 40.0, 0, 26.0, -90],
	["TEC_MinaretAntena", 42.0, 0, -44.0, 0],
	["TEC_CupulaEstels", 38.0, 0, -28.0, 0, {"fons": true}],
	["TEC_ConsolaBaixa", 34.6, 0, 26.6, 0],
	["TEC_DronReg", 13.0, 0, 26.0, 0],
	["TEC_DronReg", 26.0, 1.6, 3.6, 40, {"clavada": true}],
	["TEC_DronReg", -20.0, 2.0, 4.0, 200, {"clavada": true}],
	["TEC_BracCultiu", 32.6, 0, 14.0, -90],
	["TEC_BracCultiu", 32.6, 0, 8.0, -90],
	["TEC_BracCultiu", 32.6, 0, 2.0, -90],
	# --- Al capdavall de l'eix: el nivell dels mutants ---------------------------------------------------
	["TEC_PortaNivells", 0, 0, -50.0, 0],
	["GRX_FuenteLeones", 0, 0, -38.0, 0, {"clavada": true}],
	# --- L'Alhambra, de fons ----------------------------------------------------------------------------------
	["GRX_TorreComares", 12.0, 15.0, -104.0, 0, {"fons": true}],
	["GRX_TorreVela", -52.0, 15.0, -104.0, 0, {"fons": true}],
	["GRX_PalacioCarlosV", 44.0, 15.0, -122.0, 0, {"fons": true}],
	["TEC_MinaretAntena", 76.0, 15.0, -106.0, 0, {"fons": true}],
	["TEC_MinaretAntena", -20.0, 15.0, -110.0, 0, {"fons": true}],
]

const TIRES := [
	["TEC_MurEstuc", 4.0, 0, 63.0, 180, 12, [4, 0, 0]],
	["TEC_MurEstuc", -4.0, 0, 63.0, 180, 12, [-4, 0, 0]],
	["TEC_PavimentCanal", 0, 0.02, 32.0, 0, 17, [0, 0, -4], {"clavada": true}],
	["GRX_PlacetaEmpedrada", 0, 0.02, 52.0, 0, 5, [0, 0, -4]],
	["GRX_Cipres", -3.6, 0, 30.0, 0, 9, [0, 0, -8]],
	["GRX_Cipres", 3.6, 0, 30.0, 0, 9, [0, 0, -8]],
	# Sèquies de ponent i arbres fruiters
	["GRX_Acequia", -46.0, 0, 14.0, 0, 10, [4, 0, 0]],
	["GRX_Acequia", -46.0, 0, -6.0, 0, 10, [4, 0, 0]],
	["GRX_Acequia", -46.0, 0, -26.0, 0, 10, [4, 0, 0]],
	# A llevant moren en una arqueta; a ponent vénen de més enllà del filat
	["GRX_AcequiaArqueta", -7.1, 0, 14.0, 0, 3, [0, 0, -20]],
	["GRX_Acequia", -50.0, 0, 14.0, 0, 11, [-4, 0, 0], {"fons": true}],
	["GRX_Acequia", -50.0, 0, -6.0, 0, 11, [-4, 0, 0], {"fons": true}],
	["GRX_Acequia", -50.0, 0, -26.0, 0, 11, [-4, 0, 0], {"fons": true}],
	["GRX_Granado", -44.0, 0, 7.0, 0, 6, [7, 0, 0]],
	["GRX_Granado", -41.0, 0, 1.0, 120, 5, [7, 0, 0]],
	["GRX_Granado", -44.0, 0, -13.0, 60, 6, [7, 0, 0]],
	["GRX_Granado", -41.0, 0, -19.0, 200, 5, [7, 0, 0]],
	["TEC_CasaDosPlantes", -42.0, 0, -36.0, 0, 5, [7.6, 0, 0]],
	["TEC_CasaDosPlantes", -42.0, 0, -50.0, 0, 5, [7.6, 0, 0]],
	# Hivernacles i cultiu vertical
	["TEC_Hivernacle", 12.0, 0, 17.0, 0, 6, [0, 0, -9]],
	["TEC_Hivernacle", 22.0, 0, 17.0, 0, 6, [0, 0, -9]],
	["TEC_CultiuVertical", 28.4, 0, 18.0, 0, 9, [0, 0, -5]],
	["TEC_PergolaFotovoltaica", 38.0, 0, 16.0, 0, 6, [0, 0, -4]],
	["TEC_TramRail", 47.0, 0, 28.0, 90, 10, [0, 0, -8]],
	["TEC_GelosiaSolar", 10.0, 0, 33.4, 0, 9, [4, 0, 0]],
	["TEC_MurEstuc", -46.0, 0, 33.4, 0, 9, [4, 0, 0]],
	["TEC_ColumnaLlum", -5.6, 0, 26.0, 0, 5, [0, 0, -16]],
	["GRX_MuroTapial", -120.0, 15.0, -93.0, 0, 30, [8, 0, 0], {"fons": true}],
]

## La vega continua a banda i banda del filat, fins on arriba la vista.
const CAMPS := [
	[-48.0, -7.4, -3.4, 11.4, "col"],
	[-48.0, -7.4, -23.4, -8.6, "faves"],
	[-94.0, -52.5, -3.4, 11.4, "blat"],
	[-94.0, -52.5, -23.4, -8.6, "col"],
	[-94.0, -52.5, -58.0, -28.6, "blat"],
	[-94.0, -52.5, 16.6, 40.0, "faves"],
	[-94.0, -52.5, 43.0, 68.0, "guaret"],
	[-150.0, -98.0, -70.0, -30.0, "guaret"],
	[-150.0, -98.0, -26.0, 12.0, "blat"],
	[-150.0, -98.0, 18.0, 60.0, "col"],
	[53.0, 96.0, -60.0, -26.0, "blat"],
	[53.0, 96.0, -22.0, 8.0, "faves"],
	[53.0, 96.0, 12.0, 42.0, "blat"],
	[100.0, 150.0, -66.0, -10.0, "guaret"],
	[100.0, 150.0, -4.0, 46.0, "blat"],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-54, 54, -62, 70],
	"barri": {"pas": 22.0, "radi": 215.0, "mida": [9, 12], "alt": [5.0, 8.0], "buit": 0.55, "marge": 8.0,
		"paret": "MAT_KcStuccoWhite", "teulada": "MAT_RoofTile", "sense": [[-140, 140, -460, -80]]},
	"serra": {"baix": 50.0, "alt": 95.0, "neu": 0.80},
}

const VISTES := {
	"1_arribada": [0, 1.7, 58, 0, 8, 0],
	"2_eix": [1.4, 1.7, 22, 0, 6, -50],
	"3_horta": [-9, 1.7, 10.4, -34, 2, 0],
	"4_hivernacles": [17, 1.7, 24, 19, 3, -10],
	"5_combois": [6, 1.7, 52, 28, 2, 43],
	"6_general": [-60, 40, 66, 4, 0, -20],
	"7_cases": [-6, 1.7, -30, -30, 3, -38],
}
