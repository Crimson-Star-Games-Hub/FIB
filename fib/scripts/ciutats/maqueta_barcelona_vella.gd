extends RefCounted
## Maqueta de **Barcelona · La Ciutat Vella**: carrerons, Santa Maria del Mar i el mercat del Sindicat.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud, per un carreró de 2,8 m que s'obre a la plaça.
##   z 32..56    carreró cobert (x 0) i dos carrers laterals (x ±17).
##   z  4..32    plaça de Santa Maria. A llevant, el ferro del Born (x 24..40).
##   z -40..-5   nau ensorrada de l'església, que ara és hort i mercat.
##   nord-est    casino del Sindicat; nord-oest, carreró cap a ponent.

const HORA := 16.6
const ARRIBADA := [0.0, 0.2, 60.0, 0.0]
const LIMITS := [54.0, -44.0, 66.0]
const SORTIDES := [
	["barcelona", &"barcelona_from_vella", "L'EIXAMPLE", 0.0, 0.0, 65.0, 6.0, 1.2],
]

const TERRES := [
	[-58, 58, -46, 67, 0.0, "MAT_KcStoneMontjuic", -0.6, "MAT_KcStoneMontjuic"],
]

const PECES := [
	# --- Passos cap als altres llocs ---
	["SCO_Garita", -3.8, 0, 64.4, 0],
	["SCO_Garita", 3.8, 0, 64.4, 0],
	# --- Cases dels carrerons ------------------------------------------------------------
	["BCN_CasaGotica", 10.6, 0, 50.4, 0],
	["BCN_CasaGotica", -10.6, 0, 50.4, 0],
	["BCN_CasaGotica", 10.4, 0, 37.8, 180],
	["BCN_CasaGotica", -10.4, 0, 37.8, 180],
	# --- Plaça de Santa Maria -----------------------------------------------------------------
	["BCN_SantaMariaMar", 0, 0, 0, 0],
	["BCN_CasaGotica", -26.0, 0, 25.0, 90],
	["BCN_CasaGotica", -26.0, 0, 12.6, 90],
	["BCN_FontFigures", -10.0, 0, 20.0, 0],
	["BCN_PlatanMort", 9.4, 0, 21.0, 60],
	["BCN_FanalBanc", -11.0, 0, 11.0, 90],
	["BCN_QuioscFlors", 13.6, 0, 12.0, -60],
	["SCO_Bandera", 19.6, 0, 20.0, 0],
	["SCO_Bandera", 19.6, 0, 26.0, 0],
	["SCO_Garita", 19.8, 0, 29.4, -90],
	# --- Nau ensorrada ------------------------------------------------------------------------------
	["BCN_HortPati", -5.0, 0, -12.0, 0],
	["BCN_HortPati", 5.0, 0, -12.0, 90],
	["BCN_MercatPati", 0, 0, -23.0, 0],
	["BCN_TorreAiguaIlla", 0, 0, -34.0, 0],
	# --- El Born, amb el mercat del Sindicat a dins ---------------------------------------------------
	["SCO_TarimaSubasta", 32.0, 0, -4.0, 0],
	["SCO_Cotizaciones", 28.6, 0, 1.0, 40],
	["SCO_Cambio", 35.6, 0, 3.0, -90],
	["SCO_Bascula", 28.0, 0, 8.0, 90],
	["SCO_CajaFuerte", 35.4, 0, 10.0, -40],
	["SCO_Farol", 30.0, 0, 15.6, 0],
	["SCO_Farol", 34.0, 0, 21.0, 0],
	["SCO_Pabellon", 32.0, 0, 36.6, 180],
	["SCO_CamionCaravana", 45.0, 0, 38.0, 20],
	["SCO_Pabellon", 38.6, 0, 47.0, 200],
	# --- Casino -------------------------------------------------------------------------------------------
	["BCN_VestibulModernista", 32.0, 0, -22.0, 0],
	["SCO_MarquesinaCasino", 32.0, 0, -17.1, 0],
	["SCO_Garita", 26.4, 0, -15.6, 0],
	["SCO_Garita", 37.6, 0, -15.6, 0],
	["SCO_Farol", 23.6, 0, -12.6, 0],
	["SCO_Farol", 40.4, 0, -12.6, 0],
	["BCN_CasaGotica", 21.4, 0, -23.0, 0],
	["BCN_CasaGotica", 42.6, 0, -24.0, 0],
	["BCN_CasaGotica", 21.4, 0, -36.0, 0],
	["BCN_CasaGotica", 33.6, 0, -36.0, 0],
	# --- Carrerons de ponent -----------------------------------------------------------------------------------
	["BCN_CasaGotica", -25.0, 0, -2.0, 180],
	["BCN_CasaGotica", -37.0, 0, -2.0, 180],
	["BCN_CasaGotica", -25.0, 0, -25.6, 0],
	["BCN_CasaGotica", -37.0, 0, -25.6, 0],
	["BCN_EntradaMetro", -44.0, -9.0, 60.0, 0, {"fons": true}],
	["BCN_ColumnaNavegant", 70.0, 0, 96.0, 0, {"fons": true}],
	["BCN_TorreTeleferic", 120.0, 0, 60.0, 0, {"fons": true}],
]

const TIRES := [
	["BCN_CarreroGotic", 0, 0, 51.0, 0, 3, [0, 0, -8]],
	["BCN_CarreroGotic", -23.0, 0, -13.6, 90, 3, [-8, 0, 0]],
	["BCN_MercatBorn", 32.0, 0, 25.0, 0, 6, [0, 0, -6]],
	# Murs de la nau ensorrada
	["BCN_MurCarrer", -13.0, 0, -11.0, -90, 4, [0, 0, -8]],
	["BCN_MurCarrer", 13.0, 0, -11.0, 90, 4, [0, 0, -8]],
	["BCN_MurCarrer", -8.0, 0, -41.2, 180, 3, [8, 0, 0]],
	# Filera de cases estretes
	["BCN_BlocBarceloneta", 26.0, 0, 55.0, 0, 6, [4.7, 0, 0]],
	["BCN_BlocBarceloneta", -24.0, 0, 34.6, 90, 5, [0, 0, 4.7]],
	["BCN_BlocBarceloneta", 48.0, 0, 28.0, -90, 8, [0, 0, -4.7]],
	["BCN_BlocBarceloneta", -42.0, 0, 9.0, 90, 5, [0, 0, 4.7]],
]

const FONS := {
	"terra": "MAT_KcStoneMontjuic", "forat": [-58, 58, -46, 67],
	"barri": {"pas": 13.0, "radi": 215.0, "mida": [9, 12], "alt": [12.0, 19.0], "buit": 0.08, "marge": 5.0, "plana": true,
		"paret": "MAT_KcStuccoOchre", "teulada": "MAT_RoofTile"},
	"serra": {"baix": 26.0, "alt": 62.0},
}

const VISTES := {
	"1_arribada": [0, 1.7, 60, 0, 4, 40],
	"2_carrero": [0.3, 1.7, 45, 0, 3.4, 20],
	"3_placa": [-9, 1.7, 29, 2, 11, 0],
	"4_born": [32, 1.7, 30, 32, 4, 0],
	"5_casino": [27, 1.7, -8.6, 33, 4, -22],
	"6_nau": [6.6, 1.7, -7.6, -4, 4, -30],
	"7_general": [66, 50, 64, 0, 0, 0],
}
