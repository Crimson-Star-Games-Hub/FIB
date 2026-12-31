extends RefCounted
## Maqueta de **M-Zero** (Madrid): la línia de metro, de la Puerta de Alcalá a Las Ventas.
## Taula per a `maqueta_world.gd`; l'escena hereta de `maqueta_interior.tscn`.
##
## X cap a l'est, Z cap al sud. El tren ja no funciona: es camina per la via entre tres estacions.
##   x -136.43..-120.43   ramal enrunat de ponent.
##   x -119.93..-87.93   estació Puerta de Alcalá (z 10.43): escala al sud cap a la Vía de los Trofeos.
##   x -87.43..-33    túnel inundat, amb un vagó aturat, una sala de servei i una corba en S.
##   x -16..16         estació Sol, sota la Zona Cero: cremada, oberta al cel i camp dels penitents.
##   x  33..87.43     l'altra corba i una esllavissada: es volta per la galeria de servei.
##   x  87.93..119.93   estació Las Ventas (z -10.43): escala al nord cap a la Monumental.
##   x  120.43..136.43  ramal amb un vagó mort.
## La traça és simètrica respecte de l'origen. Mòduls: `assets/models/ciutats_source/mz_metro.py`.

const INTERIOR := true
const HORA := 19.0
const SOL := [58.0, 20.0, 2.6]
const ARRIBADA := [-107.93, 1.2, 20.23, 0.0]
const LIMITS := [139.0, -31.7, 31.7]
const SORTIDES := [
	["m_zero", &"m_zero_from_metro", "VÍA DE LOS TROFEOS", -107.93, 4.7, 30.23, 3.0, 1.2],
	["m_zero_monumental", &"m_zero_monumental_from_metro", "LA MONUMENTAL", 107.93, 4.7, -30.23, 3.0, 1.2],
]
const COLOR_LLUM := Color(1.0, 0.50, 0.20)

const MUR := "MAT_KcConcreteStained"
const RAJOLA := "MAT_KcTileCream"
const TERRA := "MAT_KcConcretePale"
const PEDRA := "MAT_KcStoneSmoked"
const CENDRA := "MAT_KcHordeAsh"
const CARRER := 5.6
const ANDANA := 1.1
const VIA := 0.18

const TERRES := [
	[-140, 140, -32, 32, -0.12, "MAT_KcBallast", -0.7, MUR],
	# --- La Zona Cero, vista des de sota ---
	[-32.5, -16.5, 5.86, 32, CARRER, CENDRA, -0.7, MUR],
	[-32.5, -16.5, -32, -5.86, CARRER, CENDRA, -0.7, MUR],
	[16.5, 32.5, 5.86, 32, CARRER, CENDRA, -0.7, MUR],
	[16.5, 32.5, -32, -5.86, CARRER, CENDRA, -0.7, MUR],
	[-16.5, 16.5, 8.1, 32, CARRER, CENDRA, -0.7, MUR],
	[-16.5, 16.5, -32, -8.1, CARRER, CENDRA, -0.7, MUR],
	# Graons de la via a les andanes de Sol
	[-14.6, -13.0, 2.9, 3.7, 0.64, MUR, 0.0, MUR],
	[-14.6, -13.0, -3.7, -2.9, 0.64, MUR, 0.0, MUR],
	[12.6, 14.2, 2.9, 3.7, 0.64, MUR, 0.0, MUR],
	# --- Puerta de Alcalá: passadís, replà, sala de servei i terreny de damunt ---
	[-109.43, -106.43, 18.38, 21.43, 1.1, TERRA, -0.7, MUR],
	[-109.43, -106.43, 27.37, 30.93, 4.7, TERRA, -0.7, MUR],
	[-106.43, -106.03, 18.55, 31.33, 7.8, MUR, -0.7, RAJOLA],
	[-109.83, -109.43, 18.55, 31.33, 7.8, MUR, -0.7, RAJOLA],
	[-109.43, -106.43, 30.93, 31.33, 7.8, MUR, -0.7, RAJOLA],
	[-109.43, -106.43, 18.55, 22.43, 7.7, MUR, 4.2, MUR],
	[-109.43, -106.43, 22.43, 27.63, 7.7, MUR, 7.3, MUR],
	[-75.03, -65.03, 14.41, 18.63, 0.3, TERRA, -0.7, MUR],
	[-75.03, -65.03, 18.63, 19.03, 3.2, MUR, -0.7, MUR],
	[-65.03, -64.63, 14.73, 19.03, 3.2, MUR, -0.7, MUR],
	[-75.43, -75.03, 14.73, 19.03, 3.2, MUR, -0.7, MUR],
	[-75.43, -64.63, 14.73, 19.03, 3.4, MUR, 2.95, MUR],
	[-140, -32.5, -31.57, 18.48, 6.15, PEDRA, 5.95, MUR],
	[-106.03, -32.5, 18.48, 31.93, 6.15, PEDRA, 5.95, MUR],
	[-140, -109.83, 18.48, 31.93, 6.15, PEDRA, 5.95, MUR],
	[-137.03, -136.43, 6.03, 14.83, 5.6, MUR, -0.7, MUR],
	# Graons de la via a l'andana
	[-90.93, -89.33, 13.33, 14.13, 0.64, MUR, 0.0, MUR],
	[-118.53, -116.93, 6.73, 7.53, 0.64, MUR, 0.0, MUR],
	# --- Las Ventas ---
	[106.43, 109.43, -21.43, -18.38, 1.1, TERRA, -0.7, MUR],
	[106.43, 109.43, -30.93, -27.37, 4.7, TERRA, -0.7, MUR],
	[106.03, 106.43, -31.33, -18.55, 7.8, MUR, -0.7, RAJOLA],
	[109.43, 109.83, -31.33, -18.55, 7.8, MUR, -0.7, RAJOLA],
	[106.43, 109.43, -31.33, -30.93, 7.8, MUR, -0.7, RAJOLA],
	[106.43, 109.43, -22.43, -18.55, 7.7, MUR, 4.2, MUR],
	[106.43, 109.43, -27.63, -22.43, 7.7, MUR, 7.3, MUR],
	[65.03, 86.43, -18.63, -14.41, 0.18, TERRA, -0.7, MUR],
	[65.03, 86.43, -19.03, -18.63, 3.2, MUR, -0.7, MUR],
	[64.63, 65.03, -19.03, -14.73, 3.2, MUR, -0.7, MUR],
	[86.43, 86.83, -19.03, -14.73, 3.2, MUR, -0.7, MUR],
	[64.63, 86.83, -19.03, -14.73, 3.4, MUR, 2.95, MUR],
	[75.43, 75.73, -15.43, -14.73, 2.95, MUR, 0.18, MUR],
	[75.43, 75.73, -18.63, -16.73, 2.95, MUR, 0.18, MUR],
	[75.43, 75.73, -16.73, -15.43, 2.95, MUR, 2.4, MUR],
	[32.5, 140, -18.48, 31.57, 6.15, PEDRA, 5.95, MUR],
	[32.5, 106.03, -31.93, -18.48, 6.15, PEDRA, 5.95, MUR],
	[109.83, 140, -31.93, -18.48, 6.15, PEDRA, 5.95, MUR],
	[136.43, 137.03, -14.83, -6.03, 5.6, MUR, -0.7, MUR],
	[89.33, 90.93, -14.13, -13.33, 0.64, MUR, 0.0, MUR],
	[116.93, 118.53, -7.53, -6.73, 0.64, MUR, 0.0, MUR],
]

## Escales de les dues sortides.
const FILERES := [
	[18, 0, 0.2, 0.33, [-109.43, -106.43, 21.43, 21.79, 1.3, TERRA, 0.7, MUR]],
	[18, 0, 0.2, -0.33, [106.43, 109.43, -21.79, -21.43, 1.3, TERRA, 0.7, MUR]],
]

## Túnel inundat: només l'aigua que cap entre el balast.
const AIGUA := [[-87.63, -32.6, -4.4, 14.43, 0.28, "MAT_KcCraterGlass"]]

const PECES := [
	# --- Línia, de Sol cap a llevant ---
	["MZ_TesteraAnden", 16.25, 0, 0, 0],
	["MZ_TunelMetro", 20.5, 0, 0, 0],
	["MZ_TunelMetro", 28.5, 0, 0, 0],
	["MZ_TunelCurva", 32.5, 0, 0, 0],
	["MZ_TunelCurva", 38.71, 0, -0.82, 15],
	["MZ_TunelCerrado", 47.96, 0, -5.22, 30],
	["MZ_TunelCurva", 57.22, 0, -9.61, -165],
	["MZ_TunelCurva", 63.43, 0, -10.43, -180],
	["MZ_TunelPuerta", 67.43, 0, -10.43, -180],
	["MZ_TunelCerrado", 75.43, 0, -10.43, 0],
	["MZ_TunelPuerta", 83.43, 0, -10.43, -180],
	["MZ_TesteraAnden", 87.68, 0, -10.43, 0],
	["MZ_AndenBoveda", 91.93, 0, -10.43, 0],
	["MZ_AndenBoveda", 99.93, 0, -10.43, 0],
	["MZ_AndenPaso", 107.934, 0, -10.43, -180],
	["MZ_AndenBoveda", 115.93, 0, -10.43, 0],
	["MZ_TesteraAnden", 120.18, 0, -10.43, 0],
	["MZ_TunelCerrado", 124.43, 0, -10.43, 0],
	["MZ_TunelCerrado", 132.43, 0, -10.43, 0],
	# --- Línia, de Sol cap a ponent ---
	["MZ_TesteraAnden", -16.25, 0, 0, 180],
	["MZ_TunelMetro", -20.5, 0, 0, -180],
	["MZ_TunelMetro", -28.5, 0, 0, -180],
	["MZ_TunelCurva", -32.5, 0, 0, -180],
	["MZ_TunelCurva", -38.71, 0, 0.82, -165],
	["MZ_TunelCerrado", -47.96, 0, 5.22, -150],
	["MZ_TunelCurva", -57.22, 0, 9.61, 15],
	["MZ_TunelCurva", -63.43, 0, 10.43, 0],
	["MZ_TunelPuerta", -67.43, 0, 10.43, 0],
	["MZ_TunelCerrado", -75.43, 0, 10.43, -180],
	["MZ_TunelCerrado", -83.43, 0, 10.43, -180],
	["MZ_TesteraAnden", -87.68, 0, 10.43, -180],
	["MZ_AndenBoveda", -91.93, 0, 10.43, -180],
	["MZ_AndenBoveda", -99.93, 0, 10.43, -180],
	["MZ_AndenPaso", -107.934, 0, 10.43, 0],
	["MZ_AndenBoveda", -115.93, 0, 10.43, -180],
	["MZ_TesteraAnden", -120.18, 0, 10.43, -180],
	["MZ_TunelCerrado", -124.43, 0, 10.43, -180],
	["MZ_TunelCerrado", -132.43, 0, 10.43, -180],
	# --- Trens morts i esllavissades ---
	["MZ_VagonMetro", -97.93, 0, 12.18, 0, {"clavada": true}],
	["MZ_VagonMetro", -78.03, 0, 12.18, 0, {"clavada": true}],
	["MZ_VagonMetro", 128.63, 0, -12.18, 0, {"clavada": true}],
	["MZ_VagonMetro", 7.6, 0, -1.75, 180, {"clavada": true}],
	["MZ_DerrumbeMetro", 75.43, 0, -10.43, 0],
	["MZ_DerrumbeMetro", -132.43, 0, 10.43, 180],
	# --- Rètols ---
	["MZ_RotuloAlcala", -101.93, 3.3, 5.43, 90, {"clavada": true}],
	["MZ_RotuloAlcala", -113.93, 3.3, 15.43, 90, {"clavada": true}],
	["MZ_RotuloSol", -4, 3.3, -5.2, 90, {"clavada": true}],
	["MZ_RotuloSol", 5, 3.3, 5.2, 90, {"clavada": true}],
	["MZ_RotuloVentas", 101.93, 3.3, -5.43, 90, {"clavada": true}],
	["MZ_RotuloVentas", 113.93, 3.3, -15.43, 90, {"clavada": true}],
	# --- Camp dels penitents, a Sol ---
	["HOR_TotemCascos", -14.6, ANDANA, 5.6, -30],
	["HOR_HogueraBidon", -4.6, VIA, 0.4, 0],
	["HOR_JaulaPresos", 13.4, ANDANA, 5.7, -90],
	["HOR_AltarCirios", -1.6, ANDANA, -5.7, 0],
	["HOR_CadenadoPenitentes", -8.4, ANDANA, -5.6, 0],
	["RV_BunkBedWood", -11.4, ANDANA, 6.1, 0],
	["RV_BunkBedWood", -9.2, ANDANA, 6.1, 0],
	["RV_MattressFloorBed", -6.4, ANDANA, 6.0, 90],
	["RV_MattressFloorBed", -2.8, ANDANA, 6.0, -90],
	["RV_MailSack", 0.0, ANDANA, 6.4, 20],
	["RV_BarrelFire", 3.0, ANDANA, 5.8, 0],
	["RV_CementSacks", 11.4, ANDANA, -6.0, 0],
	# --- Puerta de Alcalá ---
	["RV_BarrelFire", -103.93, ANDANA, 4.83, 0],
	["RV_MattressFloorBed", -101.53, ANDANA, 4.43, 90],
	["RV_CementSacks", -115.93, ANDANA, 16.43, 0],
	["RV_RailSignalLight", -86.43, 0.1, 7.33, 90],
	["RV_MailSack", -72.43, 0.3, 17.63, 30],
	["RV_BunkBedWood", -66.43, 0.3, 17.73, 0],
	# --- Las Ventas ---
	["HOR_HogueraBidon", 100.93, VIA, -10.03, 0],
	["HOR_SoporteEspadas", 114.93, ANDANA, -4.23, 180],
	["HOR_TotemCascos", 103.53, ANDANA, -16.03, 200],
	["RV_BarrelFire", 79.43, VIA, -17.43, 0],
	["RV_CementSacks", 70.43, VIA, -17.83, 0],
	["RV_RailSignalLight", 121.63, 0.1, -7.33, -90],
	# --- La Zona Cero, per les esquerdes ---
	["MZ_TorreFundida", -4, CARRER, -24, 20, {"fons": true}],
	["MZ_FachadaSombras", 22, CARRER, -15, 0, {"fons": true}],
	["MZ_VigasRetorcidas", -13, CARRER, -13, 40, {"fons": true}],
	["MZ_FachadaSombras", -24, CARRER, 15, 180, {"fons": true}],
	["MZ_TorreFundida", 14, CARRER, 24, 200, {"fons": true}],
	["MZ_VigasRetorcidas", 5, CARRER, 12, 100, {"fons": true}],
]

const TIRES := [
	["MZ_AndenQuemado", -12, 0, 0, 0, 4, [8, 0, 0]],
]

## Tota la línia, de punta a punta: andanes, vagons, sala de servei, corbes, galeria i ramals.
const PASSOS := [
	[-107.93, ANDANA, 16.03], [-107.93, ANDANA, 4.83], [-97.93, 1.1, 12.18], [-78.03, 1.1, 12.18],
	[-123.43, VIA, 10.43], [-71.43, 0.3, 16.43], [-48, VIA, 5.21], [-24, VIA, 2.6],
	[0, ANDANA, 5.4], [-12, ANDANA, -5.4], [7.6, 1.1, -1.75], [24, VIA, 2.6], [48, VIA, -5.21],
	[70.43, VIA, -16.03], [79.43, VIA, -16.03], [107.93, ANDANA, -16.03], [123.43, VIA, -8.43],
	[107.93, 4.7, -28.43], [-107.93, 4.7, 28.43],
]

const LLUMS := [
	[-4.6, 2.4, 1.6, 15.0, 4.5, COLOR_LLUM], [-1.6, 3.6, -4.6, 10.0, 2.6, COLOR_LLUM],
	[-10.4, 3.6, 5.2, 10.0, 2.4, Color(1.0, 0.66, 0.36)], [3.0, 2.8, 5.6, 10.0, 2.4, COLOR_LLUM],
	[-103.93, 2.8, 5.03, 11.0, 3.0, COLOR_LLUM], [100.93, 2.4, -8.73, 13.0, 3.6, COLOR_LLUM],
	[79.43, 1.6, -17.03, 7.0, 2.4, COLOR_LLUM], [-69.43, 2.4, 16.43, 6.0, 1.6, COLOR_LLUM],
	[-107.93, 6.4, 27.93, 11.0, 3.0, Color(0.86, 0.90, 1.0)], [107.93, 6.4, -27.93, 11.0, 3.0, Color(0.86, 0.90, 1.0)],
]

const FONS := {"terra": "MAT_KcHordeAsh", "forat": [-140, 140, -32, 32], "y": 5.6}

const VISTES := {
	"1_arribada": [-107.93, 2.8, 20.93, -107.93, 2.6, 0],
	"2_alcala": [-116.93, 2.8, 5.03, -93.93, 2.2, 11.43],
	"3_vagon": [-92.93, 2.8, 12.33, -103.93, 2.4, 12.13],
	"4_inundado": [-85.43, 1.9, 8.83, -63.43, 1.6, 9.43],
	"5_curva": [-64.43, 1.9, 9.83, -50, 1.8, 6.43],
	"6_sol": [-14.4, 2.9, 5.6, 6, 2.4, -3],
	"7_sol_cel": [-8, 1.9, 2.6, 9, 4.6, -5],
	"8_derrumbe": [61.43, 1.9, -9.43, 75.43, 1.9, -11.43],
	"9_galeria": [66.43, 1.8, -15.63, 79.43, 1.4, -16.43],
	"10_ventas": [89.93, 2.8, -5.23, 113.93, 2.4, -12.43],
	"11_salida": [107.93, 2.8, -18.83, 107.93, 4.6, -28.43],
	"12_ramal": [114.93, 1.9, -8.83, 130.43, 1.8, -11.43],
}
