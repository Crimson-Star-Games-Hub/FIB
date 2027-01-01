extends RefCounted
## Maqueta de **M-Zero** (Madrid), capital de la Segona Gran Horda: la Vía de los Trofeos.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud i es camina cap al buit.
##   z  40..62    Plaza de la Independencia: Puerta de Alcalá i el toro de ferralla.
##   z -14..40    La Gran Vía (18 m d'ample): calçada a -0,12 i voreres a 0.
##   x  16..46    corrals i forges, darrere les façanes de llevant.
##   x -46..-16   la corrala, darrere les de ponent.
##   z -74..-14   Zona Cero: cràter de 24 m de radi amb centre a (0, -44). S'hi entra pel
##                tram de vora que falta, just al final de l'avinguda.

const HORA := 17.7
const ARRIBADA := [0.0, 0.2, 57.4, 0.0]
const PERIMETRE := {"nord": "runa", "sud": "runa", "ponent": "runa", "llevant": "runa"}
const LIMITS := [48.0, -76.0, 62.0]
const DESCOBREIX := &"m_zero"
const SORTIDES := [
	["mapa", &"", "", 0.0, 0.0, 61.2, 6.0, 1.2],
	["m_zero_monumental", &"m_zero_monumental_from_m_zero", "LA MONUMENTAL", 45.6, 0.0, 41.0, 1.4, 5.0],
	["m_zero_metro", &"m_zero_metro_from_m_zero", "EL METRO", 20.0, -1.0, 45.6, 2.6, 1.4],
]
## Peu de cada pas: s'hi ha de poder arribar caminant.
const PASSOS := [[42.0, 0, 41.0], [20.0, 0, 52.0]]
const COLOR_LLUM := Color(1.0, 0.46, 0.16)

const VIA := -0.12

## La Gran Vía fa pujada fins a la cantonada del ponent i cau cap a llevant.
const RELLEU := [[-26.0, 14.0, 34.0, 44.0, 3.0], [32.0, 10.0, 24.0, 30.0, -1.6]]

const TERRES := [
	[-52, 52, -80, -14, 0.0, "MAT_KcHordeAsh", -0.6, "MAT_KcHordeAsh"],
	[-52, -6, -14, 62, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[6, 52, -14, 42, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[-6, 6, -14, 40, VIA, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[-6, 6, 40, 62, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	# Al voltant del forat de la boca de metro
	[6, 18.6, 42, 62, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[21.4, 52, 42, 62, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[18.6, 21.4, 42, 44.2, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
	[18.6, 21.4, 49.2, 62, 0.0, "MAT_KcStoneSmoked", -0.6, "MAT_KcStoneSmoked"],
]

const PECES := [
	# --- Passos cap als altres llocs ---
	["HOR_ArcoCuernos", 0, 0, 61.0, 0],
	["HOR_ArcoCuernos", 45.6, 0, 41.0, -90],
	# Parada de la caravana (`Caravan`): el traginer és al camp `caravan` de la fitxa
	["SCO_CamionCaravana", 13.5, 0, 57.4, 180],
	# --- Plaza de la Independencia ------------------------------------------------
	["MZ_PuertaAlcala", 0, 0, 47.6, 0],
	["HOR_ToroChatarra", 0, VIA, 31.0, 0],
	["MZ_BocaMetro", 20.0, 0, 46.2, 0],
	["MZ_QuioscoFundicion", -19.6, 0, 50.6, 30],
	["HOR_BanderaCapote", 16.4, 0, 53.0, 0],
	["HOR_BanderaCapote", -16.0, 0, 44.4, 0],
	["HOR_TotemCascos", 8.4, 0, 52.6, 0],
	["HOR_TotemCascos", -8.4, 0, 52.6, 20],
	["HOR_CarroGuerra", -26.0, 0, 52.0, 60],
	["MZ_Corrala", -36.0, 0, 50.0, 90],
	["MZ_CasaLadrilloRuina", 31.6, 0, 56.0, -90],
	["MZ_CasaLadrillo", 31.6, 0, 47.8, -90],

	# --- Gran Vía: vorera de ponent -------------------------------------------------
	["MZ_EdificioCupula", -20.4, 0, 31.6, 45],
	["MZ_FachadaTemplete", -10.2, 0, 11.0, 90],
	["MZ_CineMarquesina", -10.2, 0, 0.8, 90],
	["MZ_CasaLadrilloRuina", -10.2, 0, -9.4, 90],
	# --- Gran Vía: vorera de llevant ---------------------------------------------------
	["MZ_RascacielosReloj", 18.4, 0, 26.2, -90],
	["MZ_FachadaBombardeada", 10.2, 0, 7.0, -90],
	["MZ_MedianeraAbierta", 12.4, 0, -4.4, -90],
	# --- El botí de la Horda sobre la via --------------------------------------------------
	["HOR_PuertaCuernos", 0, VIA, 16.6, 0],
	["HOR_Empalizada", 7.4, 0, 15.4, 0],
	["HOR_Empalizada", -7.4, 0, 15.4, 0],
	["HOR_CarroDesfile", -2.6, VIA, 3.4, 200],
	["HOR_TronoMatador", 6.6, 0, 8.6, -90],
	["HOR_SoporteEspadas", 7.6, 0, 4.4, -90],
	["HOR_MontanaBotin", 7.0, 0, 0.8, -90],
	["HOR_MuroEscudos", 9.1, 0, 11.6, -90],
	["HOR_HogueraBidon", 2.4, VIA, -7.4, 0],
	["HOR_MotoGuerra", -5.0, VIA, 11.6, 20],
	["HOR_MotoGuerra", -4.8, VIA, 9.0, 35],
	["HOR_TotemCascos", 7.4, 0, 20.2, 180],
	["HOR_TotemCascos", -7.4, 0, 20.4, 180],
	["HOR_TorreBidones", 8.0, 0, -12.6, 180],
	["HOR_CamionAriete", 3.4, VIA, 23.0, 190],
	["MZ_GrupoEscultorico", 15.0, 21.0, 32.0, -90, {"fons": true}],
	["HOR_BanderaCapote", -12.2, 16.8, 4.6, 90],

	# --- Corrala i carreró de ponent -------------------------------------------------------------
	["MZ_Corrala", -27.0, 0, 7.6, 0],
	["MZ_CasaLadrilloRuina", -40.0, 0, 13.6, 0],
	["MZ_EscaleraAndamio", -18.0, 0, 11.4, 90],
	["HOR_CocinaAsador", -41.0, 0, 20.0, 90],
	["MZ_QuioscoFundicion", -34.4, 0, 20.6, 180],
	["MZ_FachadaSombras", -26.0, 0, -9.6, 180],
	["HOR_ContrafuerteCoches", -37.4, 0, -9.0, 180],

	# --- Corrals i forges de llevant ----------------------------------------------------------------
	["MZ_PlantaVagones", 38.6, 0, 6.4, -90],
	["MZ_ChimeneaForja", 40.6, 0, -8.6, -90],
	["HOR_Yurta", 24.0, 0, -7.0, 0],
	["HOR_Yurta", 32.4, 0, -10.0, -30],
	["HOR_Abrevadero", 22.0, 0, 3.6, 90],
	["HOR_JaulaPresos", 28.4, 0, 12.4, 180],
	["HOR_Toril", 34.0, 0, 18.6, 180],
	["HOR_CarroGuerra", 40.6, 0, 20.0, 150],
	["HOR_HogueraBidon", 27.6, 0, 1.6, 0],
	["MZ_VigasRetorcidas", 17.4, 0, -10.2, 0],

	# --- Zona Cero: el cràter i el Purgatorio -------------------------------------------------------------
	["HOR_CruzVigas", 0, 0.04, -47.0, 0],
	["HOR_AltarCirios", 0, 0.04, -41.6, 0],
	["HOR_PulpitoChatarra", 7.6, 0.04, -44.0, -20],
	["HOR_CampanaGrua", -9.6, 0.04, -45.6, 20],
	["HOR_PasoProcesional", 0, 0, -21.0, 0],
	["HOR_CadenadoPenitentes", -5.6, 0, -27.6, 60],
	["HOR_CadenadoPenitentes", 5.6, 0, -27.6, -60],
	["HOR_ArcoCuernos", 0, 0, -15.4, 0],
	["MZ_TorreFundida", 38.6, 0, -28.0, -60],
	["MZ_TorreFundida", -38.0, 0, -34.0, 20],
	["MZ_VigasRetorcidas", 32.4, 0, -46.0, 60],
	["MZ_VigasRetorcidas", -34.0, 0, -52.0, 200],
	["MZ_FachadaSombras", 38.0, 0, -54.0, -90],
	["MZ_TorresInclinadas", 6, 0, -104, 0, {"fons": true}],
]

const TIRES := [
	# Cresta de banyes i foc a les cornises
	["HOR_RemateChatarra", -10.6, 16.9, -2.6, 90, 2, [0, 0, 3.9], {"fons": true}],
	# Terra vitrificat dins del cràter: el fons pla fa 32 × 32 m
	["MZ_SueloVitrificado", -12, 0, -48, 0, 4, [8, 0, 0]],
	["MZ_SueloVitrificado", -12, 0, -40, 90, 4, [8, 0, 0]],
	["MZ_SueloVitrificado", -4, 0, -56, 180, 2, [8, 0, 0]],
	["MZ_SueloVitrificado", -4, 0, -32, -90, 2, [8, 0, 0]],
	# Palissada de la plaça
	["HOR_Empalizada", 24.4, 0, 39.4, 0, 1, 4.0],
]
## Peces en cercle: [peça, centre x, y, z, radi, quantes, primera, última, gir].
## El tram 0 mira al sud i es compta cap a l'est; hi falten els que no van de primera a última.
const RODES := [
	["MZ_BordeCrater", 0, 0, -44, 24.0, 16, 1, 15, 0],
]

const FONS := {
	"terra": "MAT_KcHordeAsh", "forat": [-52, 52, -80, 62],
	"barri": {"pas": 17.0, "radi": 215.0, "mida": [11, 16], "alt": [12.0, 25.0], "buit": 0.3, "marge": 4.0, "plana": true,
		"paret": "MAT_KcBrickMadrid", "teulada": "MAT_KcStoneSmoked", "sense": [[-60, 60, -125, 0], [-9, 9, 60, 150]]},
}

const VISTES := {
	"1_arribada": [0, 1.7, 61, 0, 9, 30],
	"2_plaza": [9, 1.7, 41.5, -9, 13, 20],
	"3_gran_via": [2.8, 1.7, 9.6, -1, 6, -30],
	"4_trofeos": [-7.4, 1.7, -4.0, 6, 5.0, 24],
	"5_crater": [3.4, 1.7, -23.6, -2, 4.0, -46],
	"6_general": [-62, 46, 74, 4, 4, -4],
	"7_general_nord": [48, 42, -92, 0, 4, -20],
	"8_corrales": [17.6, 1.7, 14.0, 38, 2.4, -4],
	"9_corrala": [-15.6, 1.7, 18.4, -34, 5, 12],
}
