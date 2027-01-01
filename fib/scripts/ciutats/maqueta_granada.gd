extends RefCounted
## Maqueta de **Granada**, capital del Tecnat d'Al-Andalus. Taula per a `maqueta_world.gd`.
##
## De sud a nord (X cap a l'est, Z cap al sud; l'Alhambra és al nord):
##   z 36..64    El Albaicín (y 0): barri dels humans, carrer net amb cases iguals i serveis.
##   z  6..22    Terrassa dels cármenes (y 2,08), encara dels humans.
##   z -10..6    Terrassa del Generalife (y 4,16): jardins i cultiu dels mutants.
##   z -66..-10  La Alhambra (y 6,24): muralla, palaus, consell i laboratoris.
## Les rampes de l'eix (x 0) pugen 2,08 m cadascuna; la porta entre nivells és entre la
## primera i la segona. Els carrers d'escales dels costats pugen 1,92 m i hi queda un graó.

const HORA := 17.4
const ARRIBADA := [0.0, 0.2, 61.5, 0.0]
const PERIMETRE := {"ponent": [["terra", -12, 72]], "llevant": [["terra", -12, 72]], "sud": ""}
const LIMITS := [51.2, -61.0, 69.0]
const DESCOBREIX := &"granada"
## Al sud es torna a Ciudad Caos; a ponent hi ha la Vega i a llevant el Sacromonte.
const SORTIDES := [
	["mapa", &"", "", 0.0, 0.0, 67.6, 6.0, 1.4],
	["granada_vega", &"granada_vega_from_granada", "LA VEGA", -49.2, 0.0, 48.0, 1.4, 6.0],
	["granada_sacromonte", &"granada_sacromonte_from_granada", "EL SACROMONTE", 49.2, 0.0, 48.0, 1.4, 6.0],
]
const COLOR_LLUM := Color(1.0, 0.70, 0.40)

const A := 2.08  # terrassa dels cármenes
const B := 4.16  # terrassa del Generalife
const C := 6.24  # la Alhambra

const TERRES := [
	# Barri baix: calçada de còdol i voreres
	[-52, 52, 22, 72, 0.0, "MAT_KcBrickAragon", -0.5, "MAT_KcCobble"],
	# Terrasses de la costa, amb mur de contenció de tapial
	[-52, 52, 6, 22, A, "MAT_KcBrickAragon", -0.5, "MAT_KcRubblework"],
	[-52, 52, -10, 6, B, "MAT_KcEarth", -0.5, "MAT_KcRubblework"],
	[-49.2, 49.2, -65.2, -10, C, "MAT_KcLimestone", -0.5, "MAT_KcTapial"],
	# Camins de rajola de la terrassa del Generalife i avinguda dels palaus
	[-44, 44, 2.6, 5.6, B + 0.04, "MAT_KcLimestone", B - 0.04, "MAT_KcLimestone"],
	# Ampits de les terrasses: obra baixa que deixa passar les escales
	[-33.4, -2.8, 21.5, 21.9, A + 0.9, "MAT_KcBrickAragon", A - 0.1, "MAT_KcLimeClean"],
	[2.8, 27.4, 21.5, 21.9, A + 0.9, "MAT_KcBrickAragon", A - 0.1, "MAT_KcLimeClean"],
	[32.6, 51, 21.5, 21.9, A + 0.9, "MAT_KcBrickAragon", A - 0.1, "MAT_KcLimeClean"],
	[-51, -2.8, 5.5, 5.9, B + 0.9, "MAT_KcBrickAragon", B - 0.1, "MAT_KcStuccoWhite"],
	[2.8, 37.4, 5.5, 5.9, B + 0.9, "MAT_KcBrickAragon", B - 0.1, "MAT_KcStuccoWhite"],
	[42.6, 51, 5.5, 5.9, B + 0.9, "MAT_KcBrickAragon", B - 0.1, "MAT_KcStuccoWhite"],
]

const PECES := [
	# --- L'eix: del carrer dels humans al palau -------------------------------
	["GRX_RampaEmpedrada", 0, 0, 34, 0],
	["TEC_PortaNivells", 0, A, 20.0, 180],
	["GRX_RampaEmpedrada", 0, A, 18, 0],
	["GRX_RampaEmpedrada", 0, B, 2, 0],
	["GRX_PuertaJusticia", 0, C, -14.6, 0],
	["GRX_CalleEscaleras", -36, 0, 26, 0],
	["GRX_CalleEscaleras", 30, 0, 26, 0],
	["GRX_CalleEscaleras", 40, A, 10, 0],

	# --- El Albaicín: carrer major, tot igual i net ----------------------------
	["TEC_ArcPorta", 0, 0, 66.2, 180],
	["TEC_ArcPorta", -47.8, 0, 48.0, 90],
	["TEC_ArcPorta", 47.8, 0, 48.0, -90],
	["TEC_CasaDosPlantes", -16.5, 0, 41, 0],
	["TEC_CasaDosPlantes", -24.1, 0, 41, 0],
	["TEC_CasaDosPlantes", -31.7, 0, 41, 0],
	["TEC_CasaDosPlantes", 16.5, 0, 41, 0],
	["TEC_CasaDosPlantes", 24.1, 0, 41, 0],
	["GRX_Aljibe", -9.4, 0, 41.4, 0],
	["TEC_Safareig", 9.0, 0, 41.4, 0],
	["TEC_BanyPublic", 36, 0, 40.8, 0],
	["TEC_EscolaOberta", -41.5, 0, 41, 0],
	["TEC_CasaDosPlantes", -9.5, 0, 57.5, 180],
	["TEC_CasaDosPlantes", -17.1, 0, 57.5, 180],
	["TEC_CasaDosPlantes", -24.7, 0, 57.5, 180],
	["TEC_CasaPati", -35.5, 0, 58, 180],
	["TEC_TaulellRepartiment", 9.0, 0, 56, 180],
	["TEC_CasaDosPlantes", 17.5, 0, 57.5, 180],
	["TEC_CasaDosPlantes", 25.1, 0, 57.5, 180],
	["TEC_CasaPati", 36.0, 0, 58, 180],
	["TEC_PalVeu", -5.4, 0, 45.6, 200],
	["TEC_PalVeu", 29.5, 0, 53.2, 0],
	["TEC_PalVeu", -29.5, 0, 45.8, 180],
	["TEC_BancRajola", -13.0, 0, 46.0, 0],
	# Parada de la caravana (`Caravan`): el traginer és al camp `caravan` de la fitxa
	["SCO_CamionCaravana", 12.0, 0, 48.6, -90],
	["TEC_BancRajola", 13.4, 0, 46.0, 0],
	["TEC_BancRajola", -20.6, 0, 52.4, 180],
	["TEC_BancRajola", 21.3, 0, 52.4, 180],
	["TEC_Bandera", 5.2, 0, 45.4, 0],
	["GRX_Granado", -3.4, 0, 54.6, 40],
	["GRX_Granado", 30.4, 0, 45.8, 120],
	["GRX_Granado", -35.8, 0, 50.0, 80],
	["TEC_DronVigilancia", 3.0, 0, 38.2, 180],
	["TEC_DronReg", -28.6, 0, 48.6, 20],
	# Segona filera: cases velles arrambades al mur de la costa
	["GRX_CasaPendiente", -12.0, 0, 28.6, 0],
	["GRX_CasaPendiente", -25.0, 0, 28.6, 0],
	["GRX_CasaPendiente", 13.0, 0, 28.6, 0],
	["GRX_CasaPendiente", 41.0, 0, 28.6, 0],

	# --- Terrassa dels cármenes -------------------------------------------------
	["GRX_Carmen", -13.6, A, 12.6, 0],
	["GRX_CarmenJardin", -13.6, A, 12.6, 0],
	["GRX_Carmen", 13.6, A, 12.6, 0],
	["GRX_CarmenJardin", 13.6, A, 12.6, 0],
	["GRX_Carmen", -29.2, A, 12.6, 0],
	["GRX_CarmenJardin", -29.2, A, 12.6, 0],
	["GRX_Aljibe", 25.6, A, 9.0, 0],
	["GRX_Granado", 30.0, A, 9.2, 0],
	["GRX_Granado", 34.0, A, 12.4, 70],
	["GRX_Cipres", 24.4, A, 14.2, 0],
	["GRX_Cipres", 28.6, A, 14.2, 0],
	["TEC_BancRajola", 26.6, A, 15.8, 0],
	["GRX_CuevaFachada", -42.6, A, 11.6, 0],
	["TEC_PalVeu", 5.0, A, 19.6, 30],

	# --- Terrassa del Generalife ------------------------------------------------
	["GRX_Mirador", -11.0, B, 2.2, 0],
	["GRX_Mirador", 11.0, B, 2.2, 0],
	["TEC_Hivernacle", -21.0, B, -4.4, 0],
	["TEC_Hivernacle", -29.0, B, -4.4, 0],
	["TEC_Hivernacle", 21.0, B, -4.4, 0],
	["TEC_BracCultiu", -25.0, B, -0.6, 0],
	["TEC_BracCultiu", -33.4, B, -0.6, 0],
	["TEC_CultiuVertical", -15.8, B, -6.6, 0],
	["TEC_CultiuVertical", 15.8, B, -6.6, 0],
	["GRX_AlbercaArrayanes", 34.0, B, -4.6, 0],
	["TEC_ArcPorta", 40.0, B, 4.2, 0],
	["TEC_MollDrons", -39.0, B, -4.6, 0],
	["TEC_DronReg", -36.4, B, 0.4, 0],
	["GRX_Granado", 25.6, B, 1.0, 20],
	["GRX_Granado", -44.0, B, 0.6, 50],

	# --- La muralla (cara al sud) amb la Vela a la cantonada ---------------------
	["GRX_MuroVidrio", 9.8, C, -12.0, 0],
	["GRX_TorreMuralla", 17.0, C, -12.0, 0],
	["GRX_MuroTapial", 24.2, C, -12.0, 0],
	["GRX_MuroTapial", 32.2, C, -12.0, 0],
	["GRX_TorreMuralla", 39.4, C, -12.0, 0],
	["GRX_MuroTapial", 46.6, C, -12.0, 0],
	["GRX_MuroTapial", -9.8, C, -12.0, 0],
	["GRX_TorreMuralla", -17.0, C, -12.0, 0],
	["GRX_MuroVidrio", -24.2, C, -12.0, 0],
	["GRX_TorreVela", -37.0, C, -20.6, 0],

	# --- L'avinguda i el Consell ---------------------------------------------------
	["TEC_NodeEnergia", 0, C, -39.0, 0],
	["TEC_MinaretAntena", 0, C, -57.6, 0],
	["TEC_Bandera", -5.4, C, -20.6, 0],
	["TEC_Bandera", 4.2, C, -20.6, 0],
	["GRX_SalaConsejo", -14.6, C, -24.2, 90],
	["GRX_SalaConsejoCupula", -14.6, C, -24.2, 90],
	["GRX_SalaConsejoEstrado", -14.6, C, -24.2, 90],
	["TEC_DipositAigua", -26.4, C, -19.0, 180],
	["TEC_CapsulaMedica", -25.4, C, -26.4, 0],
	["TEC_CultiuVertical", -22.4, C, -27.0, 0],

	# --- Els palaus ------------------------------------------------------------------
	["GRX_PatioLeones", -14.6, C, -44.0, 90],
	["GRX_AlbercaArrayanes", -31.0, C, -38.4, 90],
	["GRX_TorreComares", -31.0, C, -54.4, 180],
	["GRX_PalacioCarlosV", 24.6, C, -38.6, 0],
	["GRX_PatioCarlosV", 24.6, C, -38.6, 0],
	["TEC_Astrolabi", 24.6, C, -38.6, 0],
	["TEC_ConsolaBaixa", 24.6, C, -33.2, 180],
	["TEC_VitrinaTractats", 5.4, C, -29.6, -90],
	["TEC_BancRajola", 5.6, C, -46.4, -90],
	["TEC_BancRajola", 5.6, C, -25.4, -90],
	["TEC_DronVigilancia", 2.6, C, -20.8, 0],
	["TEC_CapsulaTransport", 43.6, C + 4.62, -44.0, 90],
]

const TIRES := [
	# Tanca del barri amb els seus passos
	["TEC_MurEstuc", 4.0, 0, 66.2, 180, 12, [4, 0, 0]],
	["TEC_MurEstuc", -4.0, 0, 66.2, 180, 12, [-4, 0, 0]],
	["TEC_MurEstuc", -47.8, 0, 24.0, 90, 6, [0, 0, 4]],
	["TEC_MurEstuc", -47.8, 0, 52.0, 90, 4, [0, 0, 4]],
	["TEC_MurEstuc", 47.8, 0, 24.0, -90, 6, [0, 0, 4]],
	["TEC_MurEstuc", 47.8, 0, 52.0, -90, 4, [0, 0, 4]],
	# Placeta del carrer major
	["GRX_PlacetaEmpedrada", -4, 0.03, 47.4, 0, 3, 4.0],
	["GRX_PlacetaEmpedrada", -4, 0.03, 51.4, 0, 3, 4.0],
	# Avinguda amb canal que refrigera les màquines
	["TEC_PavimentCanal", 0, C + 0.02, -21.4, 0, 9, [0, 0, -4]],
	["TEC_ColumnaLlum", 3.2, C, -23.4, 90, 5, 6.5],
	["TEC_ColumnaLlum", -3.2, C, -23.4, 90, 5, 6.5],
	# Galeria del pati de la bassa
	["GRX_GaleriaArcos", -38.4, C, -32.4, 90, 4, 4.0],
	# Muralla dels altres tres costats
	["GRX_MuroTapial", 44.0, C, -65.0, 180, 12, 8.0],
	["GRX_MuroTapial", 49.0, C, -18.6, 90, 6, 8.0],
	["GRX_MuroTapial", -49.0, C, -58.6, -90, 6, 8.0],
	# Rail de càpsules arran de la muralla de llevant
	["TEC_TramRail", 43.6, C, -20.0, 90, 5, 8.0],
	# Xiprers del passeig del Generalife i pèrgoles al nord del palau
	["GRX_Cipres", 5.6, B, -8.6, 0, 3, 3.2],
	["GRX_Cipres", -12.0, B, -8.6, 0, 3, 3.2],
	["TEC_PergolaFotovoltaica", 14.0, C, -59.0, 0, 6, 4.0],
	# Sèquia que travessa la terrassa
	["GRX_Acequia", 24.4, B, 2.0, 90, 0, 4.0],
]

const FONS := {
	"terra": "MAT_KcDryLeaf", "forat": [-49.0, 49.0, -65.0, 71.8],
	"barri": {"pas": 13.0, "radi": 215.0, "mida": [7, 11], "alt": [5.5, 8.5], "buit": 0.25, "marge": 6.0,
		"paret": "MAT_KcLimeClean", "teulada": "MAT_RoofTile", "sense": [[-400, 400, -400, -60]]},
	"serra": {"gir": 180.0, "radi": 260.0, "baix": 60.0, "alt": 118.0, "arc": 1.5, "neu": 0.74, "color": Color(0.60, 0.63, 0.68)},
}

const VISTES := {
	"1_arribada": [0, 1.7, 63, 0, 6.5, 0],
	"2_carrer": [-28, 1.7, 49.5, 20, 3.0, 45],
	"3_porta": [0.5, 3.8, 21.6, 0, 10, -14],
	"4_avinguda": [0.8, 8.0, -19.4, -1, 9.0, -57],
	"5_palaus": [-31, 8.0, -29.6, -31, 12, -54],
	"6_general": [-62, 44, 78, 2, 4, -10],
	"7_general_nord": [58, 46, -84, -4, 4, -14],
	"8_generalife": [38, 6.0, 1.4, -20, 7, -5],
	"9_carmenes": [-41, 3.9, 20.4, 0, 6.0, 12],
}
