extends RefCounted
## Maqueta de **Barcelona · El Port**: la Rambla, Colom, els molls del contraban i la Barceloneta.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel nord, per la Rambla, i es baixa cap al mar.
##   z -64..-24   la Rambla (x -10..10) entre façanes; a llevant, la Barceloneta; a ponent, la foneria.
##   z -24..8     plaça de Colom i molls. Terra a 0, aigua a -1,3.
##   z   8..46    un espigó a l'eix amb gavarres, i a llevant el dic del telefèric.

const HORA := 18.4
const ARRIBADA := [0.0, 0.2, -61.0, 180.0]
const PERIMETRE := {"nord": "runa", "sud": "estacada", "ponent": [["runa", -71, 8.5], ["estacada", 7.5, 51]], "llevant": [["runa", -71, 8.5], ["estacada", 7.5, 51]]}
const LIMITS := [58.0, -68.2, 48.0]
const SORTIDES := [
	["barcelona_metro", &"barcelona_metro_from_port", "EL METRO", -19.3, -2.56, 3.0, 0.8, 2.8],
	["barcelona", &"barcelona_from_port", "L'EIXAMPLE", 0.0, 0.0, -66.4, 10.0, 1.2],
	["puerto_hundido_dique", &"puerto_hundido_dique_from_barcelona", "EL DIQUE", 0.0, 0.0, 43.0, 10.0, 1.0],
]
## Peu de cada pas: s'hi ha de poder arribar caminant.
const PASSOS := [[4.4, 0, 41.6]]

const MAR := -1.3
const GAVARRA := -1.85

const TERRES := [
	# Moll, amb el forat de l'entrada de metro a (-17, 3)
	[-62, 62, -68, 1.45, 0.0, "MAT_KcPanot", -4.4, "MAT_KcStoneMontjuic"],
	[-62, -20, 1.45, 4.55, 0.0, "MAT_KcPanot", -4.4, "MAT_KcStoneMontjuic"],
	[-14, 62, 1.45, 4.55, 0.0, "MAT_KcPanot", -4.4, "MAT_KcStoneMontjuic"],
	[-62, 62, 4.55, 8, 0.0, "MAT_KcPanot", -4.4, "MAT_KcStoneMontjuic"],
	[-460, -62, 0, 8, -0.02, "MAT_KcPanot", -4.4, "MAT_KcStoneMontjuic"],
	[62, 460, 0, 8, -0.02, "MAT_KcPanot", -4.4, "MAT_KcStoneMontjuic"],
	[-6, 6, 8, 44, -0.02, "MAT_KcStoneMontjuic", -4.4, "MAT_KcStoneMontjuic"],
	[34, 56, 8, 40, -0.02, "MAT_KcStoneMontjuic", -4.4, "MAT_KcStoneMontjuic"],
	[-460, 460, 8, 460, -4.0, "MAT_KcArenaSand", -5.0, "MAT_KcArenaSand"],
]

const AIGUA := [[-460, 460, 8, 460, MAR, "mar"]]

const PECES := [
	# --- Passos cap als altres llocs ---
	["SCO_Garita", -5.4, 0, -66.4, 180],
	["SCO_Garita", 5.4, 0, -66.4, 180],
	# --- La Rambla ---------------------------------------------------------------------------
	["BCN_QuioscFlors", 0, 0, -50.0, 180],
	["BCN_QuioscFlors", 0, 0, -36.0, 180],
	["BCN_FontFigures", 0, 0, -43.0, 180],
	["BCN_PlatanMort", -5.4, 0, -54.0, 0],
	["BCN_PlatanMort", 5.4, 0, -46.0, 120],
	["BCN_PlatanMort", -5.4, 0, -36.0, 220],
	["BCN_PlatanMort", 5.4, 0, -30.0, 40],
	# --- Colom i els molls ------------------------------------------------------------------------
	["BCN_ColumnaNavegant", 0, 0, -13.0, 180],
	# Els lleons fan rotllana a la graderia; en falta un, que algú va arrencar
	["BCN_LleoNavegant", 3.74, 0.68, -11.45, 67.5, {"clavada": true}],
	["BCN_LleoNavegant", 1.55, 0.68, -9.26, 22.5, {"clavada": true}],
	["BCN_LleoNavegant", -1.55, 0.68, -9.26, -22.5, {"clavada": true}],
	["BCN_LleoNavegant", -3.74, 0.68, -11.45, -67.5, {"clavada": true}],
	["BCN_LleoNavegant", -3.74, 0.68, -14.55, -112.5, {"clavada": true}],
	["BCN_LleoNavegant", -1.55, 0.68, -16.74, -157.5, {"clavada": true}],
	["BCN_LleoNavegant", 3.74, 0.68, -14.55, 112.5, {"clavada": true}],
	["BCN_MagatzemPort", -24.0, 0, -9.0, 0],
	["BCN_MagatzemPort", -46.0, 0, -9.0, 0],
	["BCN_TresXemeneies", -46.0, 0, -36.0, 0],
	["BCN_TorreTeleferic", 45.0, 0, 26.0, 0],
	# --- El Sindicat: gavarres i comerç al moll --------------------------------------------------------
	["SCO_Gabarra", -8.8, GAVARRA, 18.0, 0, {"clavada": true}],
	["SCO_Gabarra", 8.8, GAVARRA, 26.0, 180, {"clavada": true}],
	["SCO_Gabarra", -8.8, GAVARRA, 34.0, 180, {"clavada": true}],
	["SCO_Gabarra", -26.0, GAVARRA, 10.8, 90, {"clavada": true}],
	["SCO_Pabellon", 0, 0, 38.0, 180, {"clavada": true}],
	["SCO_Pabellon", 16.0, 0, 3.0, 180],
	["SCO_Bascula", 3.6, 0, 14.0, -90, {"clavada": true}],
	["SCO_CajaFuerte", -3.6, 0, 26.0, 0, {"clavada": true}],
	["SCO_Cotizaciones", -10.6, 0, -2.0, 180],
	["SCO_Cambio", 10.4, 0, -4.0, 180],
	["SCO_CamionCaravana", 24.0, 0, -0.6, 90],
	["SCO_Garita", -4.0, 0, 6.0, 180],
	["SCO_Garita", 4.0, 0, 6.0, 180],
	["SCO_Farol", 0, 0, 5.0, 0],
	["BCN_EntradaMetro", -17.008, 0.006, 3.008, 90],
	["SCO_Bandera", -7.4, 0, 6.0, 0],
	["BCN_FanalBanc", -9.6, 0, -17.0, 90],
	["BCN_FanalBanc", 9.6, 0, -17.0, -90],
	["BCN_MurCarrer", -31.0, 0, -22.4, 0],
	["BCN_MurCarrer", -23.0, 0, -22.4, 0],
]

const TIRES := [
	["BCN_FacanaRenda", -10, 0, -58, 90, 1, [0, 0, 8]],
	["BCN_FacanaEnsorrada", -10, 0, -50, 90, 1, [0, 0, 8]],
	["BCN_FacanaRenda", -10, 0, -42, 90, 1, [0, 0, 8]],
	["BCN_FacanaEnderroc", -10, 0, -34, 90, 1, [0, 0, 8]],
	["BCN_FacanaCremada", 10, 0, -58, -90, 1, [0, 0, 8]],
	["BCN_FacanaRenda", 10, 0, -50, -90, 1, [0, 0, 8]],
	["BCN_FacanaEnsorrada", 10, 0, -42, -90, 1, [0, 0, 8]],
	["BCN_FacanaRenda", 10, 0, -34, -90, 1, [0, 0, 8]],
	["BCN_FacanaCremada", -22, 0, -30, 0, 1, [8, 0, 0]],
	# La Barceloneta: tres fileres de cases estretes i dos carrers de 7 m
	["BCN_BlocBarceloneta", 19, 0, -13, 0, 2, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 28.4, 0, -13, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 33.1, 0, -13, 180, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 37.8, 0, -13, 0, 2, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 47.2, 0, -13, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 51.9, 0, -13, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 19, 0, -31, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 23.7, 0, -31, 0, 2, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 33.1, 0, -31, 180, 1, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 37.8, 0, -31, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 42.5, 0, -31, 0, 2, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 51.9, 0, -31, 180, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 19, 0, -49, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 23.7, 0, -49, 180, 1, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 28.4, 0, -49, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 33.1, 0, -49, 0, 2, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 42.5, 0, -49, 180, 1, [4.7, 0, 0]],
	["BCN_BlocBarcelonetaRuina", 47.2, 0, -49, 0, 1, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", 51.9, 0, -49, 0, 1, [4.7, 0, 0]],
]

const FONS := {
	"terra": "MAT_KcPanot", "forat": [-460, 460, 8, 460],
	"barri": {"pas": 17.0, "radi": 215.0, "mida": [12, 15], "alt": [14.0, 21.0], "buit": 0.08, "marge": 6.0, "plana": true,
		"paret": "MAT_KcStuccoOchre", "teulada": "MAT_RoofTile", "sense": [[-68, 68, -76, 8]]},
	"serra": {"baix": 26.0, "alt": 62.0},
}

const VISTES := {
	"1_arribada": [0, 1.7, -61, 0.5, 9, -20],
	"2_colom": [-8, 1.7, -25, 1, 13, -11],
	"3_moll": [-4.6, 1.7, 31, -10, 8, -8],
	"4_espigo": [3.4, 1.7, 9, -4, 1, 30],
	"5_barceloneta": [17.4, 1.7, -22, 46, 6, -23],
	"6_general": [54, 46, 74, 0, 2, -14],
	"7_magatzems": [-12.6, 1.7, 4.6, -36, 5, -6],
}
