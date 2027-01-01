extends RefCounted
## Maqueta de **Granada · El Sacromonte**: les coves, i el que el Tecnat no ensenya.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. El vessant puja cap al nord en tres terrasses.
##   z  22..60    carrer de baix (y 0).
##   z   0..22    segona filera (y 2,08).
##   z -22..0     tercera filera (y 4,16), amb la porta de nivells al fons de l'eix.
##   z -60..-22   dins del turó (cim a 10,4): galeria de servidors i laboratori amagat a (0, -52).

const HORA := 18.6
const ARRIBADA := [0.0, 0.2, 56.5, 0.0]
const PERIMETRE := {"sud": "", "ponent": "terra", "llevant": "terra"}
const LIMITS := [48.0, -61.0, 64.0]
const SORTIDES := [["granada", &"granada_from_sacromonte", "GRANADA", 0.0, 0.0, 62.4, 6.0, 1.4]]
const COLOR_LLUM := Color(1.0, 0.70, 0.40)

const A := 2.08
const B := 4.16
const TURO := 10.4
const SOSTRE := 7.5

const TERRES := [
	[-52, 52, 22, 68, 0.0, "MAT_KcBrickAragon", -0.5, "MAT_KcCobble"],
	[-52, 52, 0, 22, A, "MAT_KcBrickAragon", -0.5, "MAT_KcRubblework"],
	[-52, 52, -22, 0, B, "MAT_KcBrickAragon", -0.5, "MAT_KcRubblework"],
	# El turó, buit on hi ha la galeria i el laboratori, i la tapa de sobre
	[-52, -2.2, -46, -22, TURO, "MAT_KcEarth", -0.5, "MAT_KcRubblework"],
	[2.2, 52, -46, -22, TURO, "MAT_KcEarth", -0.5, "MAT_KcRubblework"],
	[-52, -9, -58, -46, TURO, "MAT_KcEarth", -0.5, "MAT_KcRubblework"],
	[9, 52, -58, -46, TURO, "MAT_KcEarth", -0.5, "MAT_KcRubblework"],
	[-52, 52, -66, -58, TURO, "MAT_KcEarth", -0.5, "MAT_KcRubblework"],
	[-2.2, 2.2, -46, -22, B, "MAT_KcLimestone", -0.5, "MAT_KcLimestone"],
	[-9, 9, -58, -46, B, "MAT_KcLimestone", -0.5, "MAT_KcLimestone"],
	[-2.2, 2.2, -46, -22, TURO, "MAT_KcEarth", SOSTRE, "MAT_KcRubblework"],
	[-9, 9, -58, -46, TURO, "MAT_KcEarth", SOSTRE + 0.4, "MAT_KcRubblework"],
]

const PECES := [
	["TEC_ArcPorta", 0, 0, 61.0, 180],
	# --- L'eix: dues costes i la porta del nivell de dalt ------------------------------------
	["GRX_RampaEmpedrada", 0, 0, 34.0, 0],
	["GRX_RampaEmpedrada", 0, A, 12.0, 0],
	["TEC_PortaNivells", 0, B, -20.4, 0],
	["TEC_PalVeu", 6.0, B, -13.0, 0],
	["TEC_DronVigilancia", -3.4, B, -16.0, 0],
	["TEC_Bandera", -7.0, B, -13.0, 0],
	# --- Carrer de baix ----------------------------------------------------------------------------
	["GRX_Aljibe", 9.0, 0, 44.0, -90],
	["TEC_TaulellRepartiment", -12.0, 0, 46.0, 0],
	["TEC_BancRajola", -6.0, 0, 42.0, 0],
	["TEC_BancRajola", 6.0, 0, 38.0, 180],
	["TEC_PalVeu", -7.0, 0, 50.0, 0],
	["TEC_CasaDosPlantes", 24.0, 0, 51.0, 180],
	["TEC_CasaDosPlantes", 31.6, 0, 51.0, 180],
	["TEC_CasaDosPlantes", 39.2, 0, 51.0, 180],
	["TEC_CasaDosPlantes", -24.0, 0, 51.0, 180],
	["TEC_CasaDosPlantes", -31.6, 0, 51.0, 180],
	["TEC_Safareig", -41.0, 0, 50.0, 180],
	["GRX_Granado", 14.0, 0, 38.0, 30],
	["GRX_Granado", -18.0, 0, 38.0, 80],
	["GRX_Granado", 34.0, 0, 38.0, 140],
	["GRX_Granado", -36.0, 0, 38.0, 200],
	# --- Segona i tercera filera -----------------------------------------------------------------------
	["GRX_Mirador", 30.0, A, 16.6, 0],
	["GRX_Mirador", -30.0, A, 16.6, 0],
	["GRX_Aljibe", -44.4, A, 14.0, 90],
	["GRX_Granado", 12.0, A, 14.0, 0],
	["GRX_Granado", -14.0, A, 13.0, 70],
	["GRX_Cipres", 5.0, A, 18.0, 0],
	["GRX_Cipres", -5.0, A, 18.0, 0],
	["GRX_Cipres", 5.0, B, -3.0, 0],
	["GRX_Cipres", -5.0, B, -3.0, 0],
	["GRX_Mirador", 24.0, B, -5.4, 0],
	["GRX_Mirador", -24.0, B, -5.4, 0],
	["TEC_DipositAigua", 42.0, B, -6.0, 0],
	["TEC_MollDrons", -42.0, B, -6.0, 90],
	# --- El laboratori amagat -------------------------------------------------------------------------------
	["TEC_NodeEnergia", 0, B, -55.0, 0],
	["TEC_ConsolaBaixa", 0, B, -51.4, 0],
	["TEC_LlitRegeneracio", -6.6, B, -48.4, 90],
	["TEC_LlitRegeneracio", -6.6, B, -52.0, 90],
	["TEC_LlitRegeneracio", -6.6, B, -55.6, 90],
	["TEC_CapsulaMedica", 7.0, B, -48.4, 90],
	["TEC_CapsulaMedica", 7.0, B, -51.6, 90],
	["TEC_CapsulaMedica", 7.0, B, -54.8, 90],
	["TEC_VitrinaTractats", 4.4, B, -57.2, 0],
	["TEC_VitrinaTractats", -4.4, B, -57.2, 0],
	# --- Al cim -----------------------------------------------------------------------------------------------
	["TEC_MinaretAntena", 14.0, TURO, -34.0, 0, {"fons": true}],
	["TEC_MinaretAntena", -14.0, TURO, -34.0, 0, {"fons": true}],
	["GRX_TorreComares", -120.0, 10.0, -90.0, 30, {"fons": true}],
]

const TIRES := [
	["TEC_MurEstuc", 4.0, 0, 61.0, 180, 12, [4, 0, 0]],
	["TEC_MurEstuc", -4.0, 0, 61.0, 180, 12, [-4, 0, 0]],
	# Coves: tres fileres contra el vessant
	["GRX_CuevaFachada", 8.6, 0, 27.3, 0, 4, [10, 0, 0]],
	["GRX_CuevaFachada", -8.6, 0, 27.3, 0, 4, [-10, 0, 0]],
	["GRX_CuevaFachada", 8.6, A, 5.3, 0, 4, [10, 0, 0]],
	["GRX_CuevaFachada", -8.6, A, 5.3, 0, 4, [-10, 0, 0]],
	["GRX_CuevaFachada", 10.0, B, -16.7, 0, 4, [10, 0, 0]],
	["GRX_CuevaFachada", -10.0, B, -16.7, 0, 4, [-10, 0, 0]],
	["GRX_CuevaInterior", 0, B, -24.2, 0, 6, [0, 0, -4]],
	["GRX_PlacetaEmpedrada", 0, 0.02, 54.0, 0, 5, [0, 0, -4]],
	["GRX_Cipres", -30.0, TURO, -28.0, 0, 3, [-7, 0, 0]],
	["GRX_Cipres", 30.0, TURO, -28.0, 0, 3, [7, 0, 0]],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-52, 52, -66, 68],
	"barri": {"pas": 16.0, "radi": 215.0, "mida": [8, 11], "alt": [5.0, 8.0], "buit": 0.35, "marge": 6.0,
		"paret": "MAT_KcStuccoWhite", "teulada": "MAT_RoofTile", "sense": [[-460, 460, -460, 0]]},
	"serra": {"baix": 50.0, "alt": 95.0, "neu": 0.80},
}

const VISTES := {
	"1_arribada": [0, 1.7, 57, 0, 6, 10],
	"2_coves": [18, 1.7, 36, 34, 3, 25],
	"3_terrassa": [-4, 3.8, 9.6, -30, 5, 4],
	"4_porta": [3, 5.9, -8, 0, 8, -21],
	"5_galeria": [0.2, 5.8, -23.5, 0, 5.6, -50],
	"6_laboratori": [3.4, 5.9, -47, -2, 5.2, -55],
	"7_general": [54, 40, 62, 0, 2, -10],
}
