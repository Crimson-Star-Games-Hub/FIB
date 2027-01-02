extends RefCounted
## Maqueta de **Barcelona**: una cruïlla de l'Eixample que ningú no governa.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud, per sota l'arc, i el temple tanca l'eix.
##   carrers de 20 m: el gran, de sud a nord (x -10..10), i el travesser (z -10..10).
##   Asfalt a -0,16 i voreres a 0. Els xamfrans són quadrats de 8 m amb centre a (±14, ±14).
##   ponent       braç de la Confederació: control, racions i barracó.
##   llevant      braç del Sindicat Comercial: casino, canvi i caravana.
##   nord-oest    pati d'illa amb horts i mercat; s'hi entra pel portal del carrer travesser.
##   z -96..-52   plaça del temple.

const HORA := 17.2
const ARRIBADA := [0.0, 0.0, 63.0, 0.0]
# Llevant va en trams: la porta de la Ciutat Vella (x 49,6) és lluny de la vora (x 57)
# perquè la carena hi deixi el pas obert i es vegi el districte real a l'altra banda.
const PERIMETRE := {"nord": "runa", "sud": "runa", "ponent": "runa",
	"llevant": [["runa", -100.5, -6.0], ["runa", 6.0, 70.9]]}
const LIMITS := [57.0, -98.0, 68.4]
const DESCOBREIX := &"barcelona"
const SORTIDES := [
	["barcelona_metro", &"barcelona_metro_from_eixample", "EL METRO", 4.0, -2.72, 31.7, 2.8, 0.8],
	["barcelona_port", &"barcelona_port_from_barcelona", "EL PORT", 0.0, -0.16, 66.7, 10.0, 1.2],
	["barcelona_montjuic", &"barcelona_montjuic_from_barcelona", "MONTJUÏC", -53.2, -0.16, 4.7, 1.2, 6.0],
	["barcelona_vella", &"barcelona_vella_from_barcelona", "LA CIUTAT VELLA", 49.6, -0.16, 0.0, 1.2, 3.8],
]
## Peu de cada pas: s'hi ha de poder arribar caminant.
const PASSOS := [[-49.6, 0, 6.8], [49.4, 0, 0]]

const CARRER := -0.16

## El pla puja de la mar cap a la muntanya: el temple és dalt de tot.
const RELLEU := [[0.0, -66.0, 64.0, 78.0, 5.0]]

const TERRES := [
	# Asfalt, amb el forat de l'entrada de metro a (4, 34)
	[-10, 10, -52, 31, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[-10, 2.45, 31, 37, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[5.55, 10, 31, 37, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[-10, 10, 37, 68, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[-58, -10, -10, 10, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[10, 58, -10, 10, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	# Les quatre illes, amb la cantonada avançada fins a la vorada
	[-58, -10, -52, -10, 0.0, "MAT_KcPanot", -0.6, "MAT_KcPanot"],
	[10, 58, -52, -10, 0.0, "MAT_KcPanot", -0.6, "MAT_KcPanot"],
	[-58, -10, 10, 68, 0.0, "MAT_KcPanot", -0.6, "MAT_KcPanot"],
	[10, 58, 10, 68, 0.0, "MAT_KcPanot", -0.6, "MAT_KcPanot"],
	[-18, -6, -10, -6, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"], [-10, -6, -18, -10, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"],
	[6, 18, -10, -6, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"], [6, 10, -18, -10, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"],
	[-18, -6, 6, 10, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"], [-10, -6, 10, 18, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"],
	[6, 18, 6, 10, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"], [6, 10, 10, 18, 0.0, "MAT_KcPanot", -0.5, "MAT_KcPanot"],
	# Plaça del temple
	[-58, 58, -100, -52, 0.0, "MAT_KcStoneMontjuic", -0.6, "MAT_KcStoneMontjuic"],
]

const PECES := [
	# --- Passos cap als altres llocs ---
	["CDE_PortaControl", -53.2, CARRER, 4.7, 90, {"clavada": true}],
	["CDE_Mur", -53.2, CARRER, -1.5, 90, {"clavada": true}],
	["CDE_Mur", -53.2, CARRER, -5.5, 90, {"clavada": true}],
	["SCO_Garita", -5.4, CARRER, 66.7, 180],
	["SCO_Garita", 5.4, CARRER, 66.7, 180],
	# Parada de la caravana (`Caravan`): el traginer és al camp `caravan` de la fitxa
	["SCO_CamionCaravana", 13.0, CARRER, 62.0, 180],
	# --- L'eix: arc, metro, pont entre illes i temple -------------------------------
	["BCN_ArcTriomf", 0, CARRER, 57.0, 0],
	["BCN_MurCarrer", 14.2, 0, 57.0, 180],
	["BCN_MurCarrer", -14.2, 0, 57.0, 180],
	["BCN_EntradaMetro", 4.008, CARRER + 0.006, 34.008, 0],
	["BCN_PontIlles", 0, 0, -42.0, 0, {"clavada": true}],
	["BCN_TempleInacabat", 0, 0, -75.5, 0],
	["BCN_TempleCimbori", 0, 0, -75.5, 0, {"clavada": true}],
	# --- La cruïlla ---------------------------------------------------------------------
	["BCN_XamfraModernista", -14, 0.005, -14, 45],
	["BCN_XamfraModernista", 14, 0.005, -14, -45],
	["BCN_XamfraVagons", -14, 0, 14, 135],
	["BCN_XamfraModernista", 14, 0.005, 14, -135],
	["BCN_FontFigures", -8.6, 0, -8.6, 45],
	["BCN_QuioscFlors", 0, CARRER, 0, 0],
	["BCN_FanalBanc", 8.4, 0, 8.4, 45],
	["BCN_FanalBanc", 8.4, 0, -8.4, -45],

	# --- Carrer gran, vorera de ponent (miren a llevant) -----------------------------------
	["BCN_FacanaEnsorrada", -10, 0, -22, 90],
	["BCN_FacanaRegiaRuina", -10, 0, -32, 90],
	["BCN_FacanaEnderroc", -10, 0, -42, 90],
	["BCN_FacanaRenda", -10, 0, -50, 90],
	["BCN_FacanaCremada", -10.005, 0, 22, 90],
	["BCN_FacanaRenda", -10, 0, 30, 90],
	["BCN_CasaEscates", -16.2, 0, 39.2, 90],
	["BCN_FacanaEnsorrada", -10, 0, 48.4, 90],
	# --- Carrer gran, vorera de llevant --------------------------------------------------------
	["BCN_FacanaCremada", 10, 0, -22, -90],
	["BCN_FacanaRegia", 10, 0, -32, -90],
	["BCN_FacanaEnsorrada", 10, 0, -42, -90],
	["BCN_FacanaRenda", 10, 0, -50, -90],
	["BCN_FacanaRenda", 10, 0, 22, -90],
	["BCN_FacanaRegiaRuina", 10, 0, 32, -90],
	["BCN_FacanaEnderroc", 10, 0, 42, -90],
	["BCN_FacanaRenda", 10, 0, 50, -90],
	["BCN_CoronamentTrencadis", -10, 21.77, -50, 90],
	["BCN_CoronamentTrencadis", 10, 21.77, -50, -90],
	["BCN_CoronamentTrencadis", 10, 21.77, 22, -90],
	["BCN_CoronamentTrencadis", -10, 21.77, 30, 90],

	# --- Carrer travesser, vorera nord (miren al sud) ----------------------------------------------
	["BCN_FacanaCremada", -22, 0, -9.995, 0],
	["BCN_PortalModernista", -28, 0, -10, 0],
	["BCN_FacanaRenda", -34, 0, -10, 0],
	["BCN_FacanaRegia", -44, 0, -10, 0],
	["BCN_CasaOnades", 30.0, 0, -18.2, 0],
	["BCN_FacanaRenda", 46.0, 0, -10, 0],
	# --- Carrer travesser, vorera sud (miren al nord) --------------------------------------------------
	["BCN_FacanaRenda", -22, 0, 10, 180],
	["BCN_FacanaRegia", -32, 0, 10, 180],
	["BCN_FacanaRenda", -42, 0, 10, 180],
	["BCN_FacanaRenda", -50, 0, 10, 180],
	["BCN_FacanaEnsorrada", 22, 0, 10, 180],
	["BCN_FacanaRegia", 32, 0, 10, 180],
	["BCN_FacanaRenda", 42, 0, 10, 180],
	["BCN_FacanaEnderroc", 50, 0, 10, 180],

	# --- Braç de ponent: la Confederació de l'Ebre -----------------------------------------------------------
	["CDE_PortaControl", -29.0, CARRER, 2.0, 90, {"clavada": true}],
	["CDE_Mur", -29.0, CARRER, 8.0, 90, {"clavada": true}],
	["CDE_Mur", -29.0, CARRER, -4.0, 90, {"clavada": true}],
	["CDE_Mur", -29.0, CARRER, -8.0, 90, {"clavada": true}],
	["CDE_Barraco", -46.0, CARRER, -1.6, 90],
	["CDE_PatrullaSisRodes", -39.0, CARRER, -3.4, 90],
	["CDE_QuioscRacions", -35.0, CARRER, 3.4, 90],
	["CDE_Bandera", -33.0, CARRER, -4.6, 0],
	["CDE_Tauler", -26.6, CARRER, -4.4, 90],
	["CDE_CarroRepartiment", -24.6, CARRER, 4.4, 30],
	# --- Braç de llevant: el Sindicat Comercial ------------------------------------------------------------------
	["SCO_MarquesinaCasino", 32.0, 0, 9.0, 180],
	["SCO_Garita", 21.0, CARRER, -4.6, -90],
	["SCO_Garita", 21.0, CARRER, 4.6, -90],
	["SCO_Bandera", 22.4, CARRER, -2.6, 0],
	["SCO_Bandera", 22.4, CARRER, 2.6, 0],
	["SCO_Pabellon", 41.4, CARRER, -1.4, -90],
	["SCO_CamionCaravana", 30.0, CARRER, -3.2, 90],
	["SCO_Cotizaciones", 26.0, CARRER, 4.4, 180],
	["SCO_Cambio", 39.0, CARRER, 4.6, 180],
	["SCO_CajaFuerte", 43.6, CARRER, 4.2, 160],
	["SCO_Bascula", 36.4, CARRER, -4.0, 0],
	["SCO_Farol", 25.0, CARRER, 1.0, 90],
	["SCO_Farol", 36.0, CARRER, 1.6, 90],
	["BCN_MurCarrer", 49.6, CARRER, 6.0, 90],
	["BCN_MurCarrer", 49.6, CARRER, -6.0, 90],

	# --- Pati d'illa del nord-oest -------------------------------------------------------------------------------------
	["BCN_TorreAiguaIlla", -44.6, 0, -38.6, 45],
	["BCN_MercatPati", -28.0, 0, -24.0, 0],
	["BCN_HortPati", -40.6, 0, -27.0, 0],
	["BCN_HortPati", -33.6, 0, -37.0, 90],
	["BCN_HortPati", -25.0, 0, -37.0, 0],

	# --- Plaça del temple --------------------------------------------------------------------------------------------------
	["BCN_MercatPati", 32.0, 0, -66.0, 90],
	["SCO_Pabellon", 32.0, 0, -80.0, -90],
	["SCO_TarimaSubasta", 24.0, 0, -58.6, -20],
	["BCN_QuioscFlors", -24.0, 0, -58.6, 30],
	["BCN_PlatanMort", -34.0, 0, -66.0, 0],
	["BCN_PlatanMort", -30.0, 0, -80.0, 120],
	["BCN_HortPati", -42.0, 0, -76.0, 90],
	["BCN_FanalBanc", 15.0, 0, -58.4, 0],
	["BCN_FanalBanc", -15.0, 0, -58.4, 0],
	["BCN_FontFigures", 8.6, 0, -58.0, 0],

	["BCN_TresXemeneies", 0, 0, -150, 0, {"fons": true}],
	["BCN_TorreTeleferic", -96, 0, 90, 40, {"fons": true}],
	["CDE_CamioBlindat", 24.0, 0, -70.0, 200],
	["SCO_Bandera", 27.4, 0, -76.0, 0],

	# --- Plàtans dels escocells -------------------------------------------------------------------------------------------------
	["BCN_PlatanMort", -7.1, CARRER, -28.0, 0],
	["BCN_PlatanMort", 7.1, CARRER, -24.0, 90],
	["BCN_PlatanMort", -7.1, CARRER, 24.0, 200],
	["BCN_PlatanMort", 7.1, CARRER, 44.0, 40],
	["BCN_PlatanMort", -24.0, CARRER, 7.1, 300],
]

const TIRES := [
	# Voreres de panot
	["BCN_VoreraPanot", -8, CARRER, -48, 90, 4, [0, 0, 8]],
	["BCN_VoreraPanot", 8, CARRER, -48, -90, 4, [0, 0, 8]],
	["BCN_VoreraPanot", -8, CARRER, 22, 90, 4, [0, 0, 8]],
	["BCN_VoreraPanot", 8, CARRER, 22, -90, 4, [0, 0, 8]],
	["BCN_VoreraPanot", -46, CARRER, -8, 0, 4, [8, 0, 0]],
	["BCN_VoreraPanot", 22, CARRER, -8, 0, 4, [8, 0, 0]],
	["BCN_VoreraPanot", -46, CARRER, 8, 180, 4, [8, 0, 0]],
	["BCN_VoreraPanot", 22, CARRER, 8, 180, 4, [8, 0, 0]],
	# Façanes que donen al pati d'illa
	["BCN_FacanaEnderroc", -18, 0, -40, -90, 1, [0, 0, 8]],
	["BCN_FacanaEnsorrada", -18, 0, -32, -90, 1, [0, 0, 8]],
	["BCN_FacanaDarrere", -18, 0, -24, -90, 1, [0, 0, 8]],
	["BCN_FacanaDarrere", -50, 0, -40, 90, 3, [0, 0, 8]],
	["BCN_FacanaDarrere", -38, 0, -44, 0, 2, [8, 0, 0]],
	["BCN_FacanaDarrere", -22, 0, -18, 180, 1, 8.0],
	["BCN_FacanaDarrere", -42, 0, -18, 180, 2, [8, 0, 0]],
	# Façanes de la plaça
	["BCN_FacanaRenda", -46, 0, -52, 180, 1, [8, 0, 0]],
	["BCN_FacanaEnsorrada", -38, 0, -52, 180, 1, [8, 0, 0]],
	["BCN_FacanaEnderroc", -30, 0, -52.005, 180, 1, [8, 0, 0]],
	["BCN_FacanaRenda", -22, 0, -52, 180, 1, [8, 0, 0]],
	["BCN_FacanaRenda", 18, 0, -52, 180, 1, [8, 0, 0]],
	["BCN_FacanaCremada", 26, 0, -52.005, 180, 1, [8, 0, 0]],
	["BCN_FacanaRenda", 34, 0, -52, 180, 1, [8, 0, 0]],
	["BCN_FacanaEnsorrada", 42, 0, -52, 180, 1, [8, 0, 0]],
	["BCN_FacanaRenda", 50, 0, -52, 180, 1, [8, 0, 0]],
	["CDE_TancaCua", -35.0, 0, 7.4, 0, 2, 2.0],
]

const FONS := {
	"terra": "MAT_KcAsphalt", "forat": [-58, 58, -100, 68],
	"barri": {"pas": 20.0, "radi": 225.0, "mida": [16, 18], "alt": [17.0, 23.0], "buit": 0.08, "marge": 9.0, "plana": true,
		"paret": "MAT_KcStuccoOchre", "teulada": "MAT_RoofTile"},
	"serra": {"baix": 26.0, "alt": 62.0},
}

const VISTES := {
	"1_arribada": [0, 1.6, 64, 0, 9, 30],
	"2_carrer_gran": [-3.0, 1.6, 27.0, 2, 9, -20],
	"3_cruilla": [7.6, 1.7, 16.0, -9, 8, -12],
	"4_temple": [2.0, 1.6, -30.0, -1, 15, -76],
	"5_pati": [-20.0, 1.7, -30.0, -42, 5, -34],
	"6_general": [-40, 52, -112, 4, 0, -8],
	"7_cde": [-17.0, 1.7, 0.6, -40, 4, 0],
	"8_sindicat": [16.0, 1.7, 0.4, 40, 5, 2],
	"9_placa": [30, 1.7, -54.6, -4, 14, -78],
}
