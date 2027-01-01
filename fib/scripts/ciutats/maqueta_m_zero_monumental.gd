extends RefCounted
## Maqueta de **M-Zero · La Monumental**: palau i arena del Gran Matador, i les naus de Los Corrales.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud.
##   z 8..60    explanada: mercat, iurtes i boca de metro.
##   centre (0, -24), radi 27   plaça de toros: la porta gran mira al sud i ocupa 45°; la resta, grades.
##   x -62..-32  nau d'estació amb els corrals i la forja.
##   x  32..62   corrala, sala del tron i presons.

const HORA := 18.2
const ARRIBADA := [0.0, 0.2, 57.0, 0.0]
const PERIMETRE := {"nord": "runa", "sud": "runa", "ponent": "runa", "llevant": "runa"}
const LIMITS := [62.0, -58.0, 65.6]
const SORTIDES := [
	["m_zero", &"m_zero_from_monumental", "VÍA DE LOS TROFEOS", 0.0, 0.0, 63.6, 6.0, 1.4],
	["m_zero_metro", &"m_zero_metro_from_monumental", "EL METRO", 24.0, -1.0, 46.4, 2.6, 1.4],
]
const COLOR_LLUM := Color(1.0, 0.46, 0.16)

## El descampat del voltant de la plaça no es va anivellar mai.
const RELLEU := [[-44.0, 32.0, 28.0, 30.0, 2.2], [50.0, 24.0, 24.0, 26.0, 1.8]]

const TERRES := [
	[-66, 66, 10, 45, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[-66, 22.6, 45, 50, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[25.4, 66, 45, 50, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[-66, 66, 50, 66, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[-66, 66, -62, -40, 0.0, "MAT_KcHordeAsh", -0.6, "MAT_KcHordeAsh"],
	[-66, -16, -40, 10, 0.0, "MAT_KcHordeAsh", -0.6, "MAT_KcHordeAsh"],
	[16, 66, -40, 10, 0.0, "MAT_KcHordeAsh", -0.6, "MAT_KcHordeAsh"],
	[-16, 16, -39.99, 9.99, -0.006, "MAT_KcArenaSand", -0.6, "MAT_KcArenaSand"],
]

const PECES := [
	# --- Passos cap als altres llocs ---
	["HOR_ArcoCuernos", 0, 0, 63.6, 0],
	["MZ_PlazaFachada", 0, 0, 3.0, 0],
	# --- L'arena ----------------------------------------------------------------------
	["HOR_ToroChatarra", 0, 0, -24.0, 0],
	["HOR_TronoMatador", 0, 0, -34.4, 0],
	["HOR_HogueraBidon", -6.4, 0, -30.0, 0],
	["HOR_HogueraBidon", 6.4, 0, -30.0, 0],
	["HOR_CarroGuerra", -7.4, 0, -20.0, 60],
	["HOR_JaulaPresos", 7.6, 0, -19.4, -90],

	# --- Explanada ------------------------------------------------------------------------
	["HOR_BanderaCapote", -13.4, 0, 13.0, 0],
	["HOR_BanderaCapote", 13.4, 0, 13.0, 0],
	["HOR_TotemCascos", -5.0, 0, 13.6, 0],
	["HOR_TotemCascos", 5.0, 0, 13.6, 0],
	["HOR_PuertaCuernos", 0, 0, 42.0, 0],
	["HOR_CarroDesfile", -7.6, 0, 27.0, 40],
	["MZ_GrupoEscultorico", 12.0, 0, 27.0, -20],
	["MZ_BocaMetro", 24.0, 0, 47.0, 0],
	["MZ_QuioscoFundicion", -16.0, 0, 36.0, 60],
	["MZ_QuioscoFundicion", 18.0, 0, 36.6, -60],
	["HOR_Yurta", -24.0, 0, 22.0, 40],
	["HOR_Yurta", -27.0, 0, 31.6, 70],
	["HOR_CocinaAsador", -19.0, 0, 28.6, 60],
	["HOR_MontanaBotin", 21.4, 0, 21.6, -30],
	["HOR_SoporteEspadas", 17.0, 0, 18.4, -40],
	["HOR_CamionAriete", 26.0, 0, 31.4, 200],
	["HOR_MotoGuerra", -11.6, 0, 38.0, 30],
	["HOR_MotoGuerra", -13.4, 0, 39.2, 45],
	["HOR_TorreBidones", 9.0, 0, 46.6, 0],

	# --- Los Corrales: nau d'estació, estables i forja -----------------------------------------
	["MZ_NaveEstacion", -46.0, 0, -4.0, 0],
	["MZ_NaveEstacion", -46.0, 0, -12.0, 0],
	["MZ_NaveEstacion", -46.0, 0, -20.0, 0],
	["MZ_NaveEstacion", -46.0, 0, -28.0, 0],
	["HOR_Toril", -55.0, 0, -8.0, 90],
	["HOR_Toril", -55.0, 0, -14.0, 90],
	["HOR_Toril", -55.0, 0, -20.0, 90],
	["HOR_Toril", -55.0, 0, -26.0, 90],
	["HOR_CamionAriete", -40.6, 0, -24.0, 0],
	["HOR_CarroGuerra", -40.6, 0, -13.0, 170],
	["HOR_Abrevadero", -48.4, 0, -11.0, 90],
	["MZ_ChimeneaForja", -46.0, 0, -44.0, 0],
	["HOR_ContrafuerteCoches", -56.0, 0, -41.0, 0],
	["HOR_ContrafuerteCoches", -51.4, 0, -46.0, 0],
	["MZ_PlantaVagones", -48.0, 0, 44.0, 90],
	["MZ_CasaLadrillo", -42.0, 0, 12.0, 0],
	["MZ_CasaLadrilloRuina", -50.2, 0, 12.0, 0],

	# --- Sala del tron, corrala i presons ---------------------------------------------------------
	["MZ_SalaTrono", 40.0, 0, -6.0, 0],
	["MZ_SalaTrono", 40.0, 0, -10.0, 0],
	["MZ_SalaTrono", 40.0, 0, -14.0, 0],
	["MZ_SalaTrono", 40.0, 0, -18.0, 0],
	["HOR_TronoMatador", 39.2, 0.02, -18.0, 0, {"clavada": true}],
	["MZ_CasaLadrillo", 40.0, 0, -21.0, 0],
	["MZ_Corrala", 50.0, 0, 22.0, -90],
	["MZ_MedianeraAbierta", 47.0, 0, 40.0, -90],
	["MZ_CasaLadrilloRuina", 48.0, 0, 51.0, -90],
	["HOR_JaulaPresos", 52.6, 0, -4.0, -90],
	["HOR_JaulaPresos", 52.6, 0, -9.0, -90],
	["HOR_JaulaPresos", 52.6, 0, -14.0, -90],
	["HOR_CampanaGrua", 50.0, 0, 6.0, 0],
	["MZ_PasadizoToril", 34.0, 0, -36.0, 90],
	["MZ_PasadizoToril", 38.0, 0, -36.0, 90],
	["MZ_PasadizoToril", 42.0, 0, -36.0, 90],
	["MZ_VigasRetorcidas", 50.0, 0, -44.0, 30],
	["MZ_TorreFundida", 0, 0, -96.0, 0, {"fons": true}],
	["MZ_RascacielosReloj", -74.0, 0, 96.0, 90, {"fons": true}],
]

const TIRES := [
	["HOR_Empalizada", 10.0, 0, 41.0, 0, 4, [4.0, 0, 0]],
	["HOR_Empalizada", -22.0, 0, 41.0, 0, 4, [4.0, 0, 0]],
]

const RODES := [
	["MZ_PlazaGradas", 0, 0, -24.0, 27.0, 16, 1, 14, 0, {"desfasa": 11.25}],
	["HOR_BarreraArena", 0, 0, -24.0, 13.6, 20, 1, 19, 180],
]

const FONS := {
	"terra": "MAT_KcHordeAsh", "forat": [-66, 66, -62, 66],
	"barri": {"pas": 17.0, "radi": 215.0, "mida": [11, 16], "alt": [12.0, 25.0], "buit": 0.25, "marge": 4.0, "plana": true,
		"paret": "MAT_KcBrickMadrid", "teulada": "MAT_KcStoneSmoked"},
}

const VISTES := {
	"1_arribada": [0, 1.7, 57, 0, 7, 20],
	"2_puerta": [-9, 1.7, 25, 1, 9, 3],
	"3_arena": [-5, 1.7, -13.4, 2, 5, -32],
	"4_general": [58, 48, 62, -4, 0, -16],
	"5_corrales": [-46, 1.7, 3, -47, 3, -24],
	"6_trono": [40.8, 1.7, -3.0, 39.4, 1.8, -18],
	"7_mercado": [6, 1.7, 36, -26, 3, 24],
}
