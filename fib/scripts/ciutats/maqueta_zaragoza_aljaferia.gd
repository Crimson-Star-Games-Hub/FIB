extends RefCounted
## Maqueta de **Zaragoza · La Aljafería**: caserna de la CdE i porta d'entrada dels Salvatges.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud, per on entren els que no són ciutadans.
##   z 34..66    fora: control, cua numerada, racions i aigua.
##   z 24..34    fossat eixut amb un pont a l'eix.
##   z 14..24    palau fortificat (la porta de ferradura) i mur de plafons a banda i banda.
##   z -56..14   dins, tot en quadrícula: patis de formació al mig, barracons a ponent, serveis a llevant.

const HORA := 9.5
const ARRIBADA := [0.0, 0.2, 60.5, 0.0]
const PERIMETRE := {"nord": "", "sud": "", "ponent": "terra", "llevant": "terra"}
const LIMITS := [50.0, -58.0, 69.0]
const SORTIDES := [
	["zaragoza", &"zaragoza_from_aljaferia", "LA RIBERA", 0.0, 0.0, 67.0, 6.0, 1.4],
	# El camí de ponent: amb la Horda a la riba nord, els de la Confederació entren i surten per aquí
	["mapa", &"", "", -51.0, 0.0, 59.0, 1.4, 6.0],
]
const COLOR_LLUM := Color(0.92, 0.95, 1.0)

const TERRES := [
	[-54, 54, 34, 70, 0.0, "MAT_KcEarth", -2.6, "MAT_KcCdeConcrete"],
	[-54, 54, -62, 24, 0.0, "MAT_KcCdeConcrete", -2.6, "MAT_KcLimestone"],
	[-54, 54, 24, 34, -2.2, "MAT_KcEarth", -2.8, "MAT_KcEarth"],
	[-3.4, 3.4, 23.9, 34.1, 0.02, "MAT_KcLimestone", -0.6, "MAT_KcLimestone"],
]

const PECES := [
	# --- Fora: el control i la cua --------------------------------------------------------
	["CDE_PortaControl", 0, 0, 50.0, 0],
	["CDE_PortaControl", 0, 0, 67.0, 0],
	["CDE_TorreGuaita", -13.0, 0, 45.6, 0],
	["CDE_TorreGuaita", 13.0, 0, 45.6, 0],
	["CDE_Tauler", -8.0, 0, 55.0, 30],
	["CDE_QuioscRacions", 20.0, 0, 57.0, 0],
	["CDE_Font", -20.0, 0, 57.0, 0],
	["CDE_Font", -25.0, 0, 57.0, 0],
	["CDE_Megafon", 7.4, 0, 54.0, 0],
	["CDE_CarroRepartiment", 26.0, 0, 58.0, 30],
	["CDE_PatrullaSisRodes", 24.0, 0, 42.6, 90],
	["CDE_UrnaCabina", -24.0, 0, 41.6, 0],
	# --- El palau -----------------------------------------------------------------------------
	["ZGZ_Aljaferia", 0, 0, 19.0, 0],
	["ZGZ_TorreMudejar", 19.0, 0, 12.0, -90],
	["CDE_TorreGuaita", -45.0, 0, 17.0, 0],
	["CDE_TorreGuaita", 45.0, 0, 17.0, 0],
	# --- Patis de formació --------------------------------------------------------------------------
	["ZGZ_PatiFormacio", 0, 0, 1.0, 0],
	["ZGZ_PatiFormacio", 0, 0, -16.0, 0],
	["CDE_Bust", 0, 0, -29.0, 0],
	["CDE_Bandera", -5.0, 0, -29.0, 0],
	["CDE_Bandera", 5.0, 0, -29.0, 0],
	["CDE_Bloc", 0, 0, -42.0, 0],
	# --- Serveis: menjador, racions i garatge ----------------------------------------------------------
	["ZGZ_Menjador", 27.0, 0, -1.0, -90],
	["ZGZ_MagatzemRacions", 27.0, 0, -22.0, -90],
	["ZGZ_NauTaller", 28.0, 0, -44.0, -90],
	["CDE_CamioBlindat", 43.0, 0, -4.0, 0],
	["CDE_CamioBlindat", 43.0, 0, -15.0, 0],
	["CDE_RemolcNuclis", 43.0, 0, -26.0, 180],
	["CDE_Transformador", 43.0, 0, -38.0, -90],
	["CDE_Diposit", 43.0, 0, -48.0, 0],
	["ZGZ_Safareig", -18.0, 0, -49.0, 0],
	["ZGZ_HortTestos", -30.0, 0, -49.0, 0],
	["ZGZ_HortTestos", -40.0, 0, -49.0, 0],
]

const TIRES := [
	# Mur del palau, a banda i banda de la porta
	["CDE_Mur", -14.2, 0, 21.0, 0, 9, [-4, 0, 0]],
	["CDE_Mur", 14.2, 0, 21.0, 0, 9, [4, 0, 0]],
	# Tanca exterior
	["CDE_Mur", -6.0, 0, 50.0, 0, 11, [-4, 0, 0]],
	["CDE_Mur", 6.2, 0, 50.0, 0, 11, [4, 0, 0]],
	["CDE_Mur", -6.0, 0, 67.0, 0, 11, [-4, 0, 0]],
	["CDE_Mur", 6.2, 0, 67.0, 0, 11, [4, 0, 0]],
	["CDE_Mur", -46.0, 0, -56.0, 180, 24, [4, 0, 0]],
	# Cues de dos en dos cap al pont
	["CDE_TancaCua", -2.6, 0, 37.0, 90, 5, [0, 0, 2]],
	["CDE_TancaCua", 2.6, 0, 37.0, 90, 5, [0, 0, 2]],
	["CDE_TancaCua", 14.0, 0, 60.6, 0, 6, [2, 0, 0]],
	# Barracons, tots iguals
	["CDE_Barraco", -20.0, 0, 6.0, 0, 6, [0, 0, -8.6]],
	["CDE_Barraco", -36.0, 0, 6.0, 0, 6, [0, 0, -8.6]],
	# Fanals dels carrers interiors
	["CDE_Fanal", -10.4, 0, 8.0, 90, 6, [0, 0, -9]],
	["CDE_Fanal", 10.4, 0, 8.0, -90, 6, [0, 0, -9]],
	["CDE_Banc", -9.4, 0, 3.4, 90, 4, [0, 0, -9]],
	["CDE_Banc", 9.4, 0, 3.4, -90, 4, [0, 0, -9]],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-54, 54, -62, 70],
	"barri": {"pas": 18.0, "radi": 215.0, "mida": [10, 15], "alt": [9.0, 16.0], "buit": 0.3, "marge": 8.0,
		"paret": "MAT_KcBrickAragon", "teulada": "MAT_RoofTile", "sense": [[-60, 60, 60, 460]]},
}

const VISTES := {
	"1_arribada": [0, 1.7, 63, 0, 5, 20],
	"2_puente": [5.4, 1.7, 41, -1, 5, 19],
	"3_patio": [-7.6, 1.7, 11.0, 3, 5, -30],
	"4_barracones": [-28.0, 1.7, 10.0, -28, 3, -40],
	"5_servicios": [16.4, 1.7, 6.0, 26, 4, -24],
	"6_general": [58, 44, 66, 0, 0, -8],
	"7_torre": [2.0, 1.7, -24.0, 12, 10, 14],
}
