extends RefCounted
## Maqueta de **Puerto Hundido** (València): El Cabanyal inundat. Taula per a `maqueta_world.gd`.
##
## X cap a l'est (la mar), Z cap al sud. El fang és a la cota 0, l'aigua a 0,38 i tot el que
## es trepitja en sec (passeres, tarimes i llindars) a 0,60. Entre les cases l'aigua fa
## prop de dos metres: s'hi neda, i s'hi puja agafant-se a la vora.
##   x -8..8     Carrer Major d'aigua, amb la passera que va de l'estació a La Isla.
##   x -36..-25  Segon canal, el dels pescadors, amb el rai de la salaó al fons.
##   x 6..40, z -21..-7   el portacontenidors encallat, partit entre les cases.
##   x 27..48    la mar: far, grua caiguda i contenidors.
##   z -64..-28  La Isla: terra ferma amb el Micalet, la Llotja, el Mercat i el lloc de la CdE.

const HORA := 9.4
const ARRIBADA := [0.0, 0.8, 39.0, 0.0]
const PERIMETRE := {
	"nord": "runa", "sud": "estacada",
	"ponent": [["runa", -66, -26], ["estacada", -29, 47]],
	"llevant": [["runa", -66, -26], ["estacada", -29, 47]],
}
const LIMITS := [49.0, -63.5, 45.0]
const DESCOBREIX := &"puerto_hundido"
const SORTIDES := [
	["mapa", &"", "", 0.0, 0.5, 42.5, 6.0, 1.0],
	["puerto_hundido_cauce", &"puerto_hundido_cauce_from_puerto_hundido", "EL CAUCE", 0.0, 0.54, -61.0, 6.0, 1.2],
	["puerto_hundido_dique", &"puerto_hundido_dique_from_puerto_hundido", "EL DIQUE", 45.6, 0.54, -48.0, 1.4, 6.0],
	["puerto_hundido_llotja", &"puerto_hundido_llotja_from_puerto_hundido", "LA LLOTJA DE LA SEDA", -36.8, 0.5, -42.3, 2.6, 1.4, "porta"],
]
## Peu de cada pas: s'hi ha de poder arribar caminant.
const PASSOS := [[0, 0.6, -57], [42.0, 0.6, -48], [-36.8, 0.6, -39], [-4.0, 0.6, 36.6]]
const COLOR_LLUM := Color(1.0, 0.74, 0.44)

const ILLA := 0.54  # terra ferma: 6 cm per sota dels llindars

const TERRES := [
	[-60, 60, -28, 60, 0.0, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	[-60, 60, -80, -28, ILLA, "MAT_KcStoneGodella", -0.6, "MAT_KcSeaweedWall"],
	# Moll de pedra a la vora de La Isla
	[-46, 46, -29.2, -28.05, 0.62, "MAT_KcStoneAlabaster", -0.4, "MAT_KcSeaweedWall"],
]
const LLIT := {"fons": -1.7, "riba": 6.0, "vora": 0.24}
const AIGUA := [[-460, 460, -28, 460, 0.38, "mar"], [60, 460, -460, -28, 0.38, "mar"], [-460, -60, -460, -28, 0.38, "mar"]]

const PECES := [
	# --- Passos cap als altres llocs ---
	["VLC_FanalAlgues", -4.0, ILLA, -60.4, 10],
	["VLC_FanalAlgues", 4.0, ILLA, -60.4, 190],
	["CDE_PortaControl", 45.6, ILLA, -48.0, -90],
	# --- L'estació fa de porta: s'hi arriba en barca pel sud --------------------
	["VLC_EstacioTaronges", 0, 0, 39.6, 180],
	["VLC_CasaBarcassa", 12, 0, 31.4, 0],

	# --- Passera del Carrer Major, de sud a nord --------------------------------
	["VLC_PlataformaBidons", 0, 0, 34.2, 0],
	["VLC_PlataformaBidons", -4.05, 0, 34.2, 180],  # fins a l'arc on s'aparca el vehicle
	["VLC_PasseraPenjada", 0, 0, 28.2, 90],
	["VLC_PlataformaBidons", 0, 0, 22.2, 90],
	["VLC_PontBarques", 0, 0, 16.2, 90],
	["VLC_PlataformaBidons", 0, 0, 10.2, 0],
	["VLC_PasseraPenjada", 0, 0, 4.2, 90],
	["VLC_PlataformaBidons", 0, 0, -1.8, 180],
	["VLC_PontBarques", 0, 0, -7.8, 90],
	["VLC_PlataformaBidons", 0, 0, -13.8, 0],
	["VLC_PasseraPenjada", 0, 0, -19.8, 90],
	["VLC_PlataformaBidons", 0, 0, -25.8, 0],
	# Ramals fins als embarcadors
	["VLC_PlataformaBidons", -4.05, 0, 22.2, 0],
	["VLC_PlataformaBidons", 4.05, 0, 22.2, 180],
	["VLC_PlataformaBidons", -4.05, 0, -1.8, 90],
	["VLC_PlataformaBidons", 4.05, 0, 10.2, 90],
	["VLC_PlataformaBidons", 4.05, 0, 6.15, 0],
	["VLC_PlataformaBidons", -4.05, 0, -25.8, 0],
	# Mercat flotant
	["VLC_MercatFlotant", -4.05, 0, 10.2, 90],
	["VLC_MercatFlotant", 4.05, 0, 14.25, -90],
	["VLC_MercatFlotant", 4.05, 0, -1.8, -90],

	# --- Primera filera de ponent -------------------------------------------------
	["VLC_CasaVerda", -12.2, 0, 29.6, 90],
	["VLC_CasaSenseSostre", -12.2, 0, 20.9, 90],
	["VLC_CasaEsventrada", -12.2, 0, 12.2, 90],
	["VLC_BusPont", -12.2, 0, 3.4, 0],
	["VLC_CasaCantonada", -12.2, 0, -5.4, 0],
	["VLC_CasaEsventrada", -12.2, 0, -14.2, 90],
	["VLC_CasaVerda", -12.2, 0, -22.9, 90],
	# --- Primera filera de llevant -------------------------------------------------
	["VLC_CasaBlava", 12.2, 0, 22.9, -90],
	["VLC_CasaEnfonsada", 12.2, 0, 14.2, -90],
	["VLC_CasaSenseSostre", 12.2, 0, -2.0, -90],
	["VLC_PasseraPenjada", 10.2, 0, 6.3, 0],
	["VLC_PasseraPenjada", 18.2, 0, 6.3, 0],

	# --- Segona filera de ponent, d'esquena, amb el canal dels pescadors ----------
	["VLC_CasaBlava", -21.4, 0, 29.6, -90],
	["VLC_CasaSenseSostre", -21.4, 0, 20.9, -90],
	["VLC_CasaEsventrada", -21.4, 0, 12.2, -90],
	["VLC_PasseraPenjada", -22.2, 0, 3.4, 0],
	["VLC_CasaEnfonsada", -21.4, 0, -5.4, -90],
	["VLC_CasaSenseSostre", -21.4, 0, -14.2, -90],
	["VLC_CasaBlava", -21.4, 0, -22.9, -90],
	["VLC_PlataformaBidons", -28.3, 0, 3.4, 0],
	["VLC_PlataformaBidons", -32.4, 0, 3.4, 90],
	["VLC_SiniaMarea", -31.0, 0, -4.2, 0],
	["VLC_Barraca", -40.6, 0, 3.4, 90],
	["VLC_Barraca", -40.6, 0, -9.0, 90],
	["VLC_CasaBarcassa", -31.6, 0, -16.6, 90],
	["VLC_HortFlotant", -41.0, 0, -17.4, 0],
	["VLC_HortFlotant", -41.0, 0, -21.6, 180],
	["VLC_Canyis", -36.6, 0, -23.4, 0],
	["VLC_Canyis", -44.4, 0, -25.0, 70],

	# --- El rai de la salaó: peix, xarxes i nanses ------------------------------------
	["RV_FishermanHut", -43.4, 0.6, 27.6, 90, {"solida": true}],
	["RV_FishCleaningTable", -34.6, 0.6, 22.6, 180, {"solida": true}],
	["RV_FishBoxStack", -37.6, 0.6, 21.2, 20, {"solida": true}],
	["RV_FishBoxStack", -40.4, 0.6, 30.8, 95, {"solida": true}],
	["RV_NetDrying", -42.6, 0.6, 21.6, 8, {"solida": true}],
	["RV_NetDrying", -36.0, 0.6, 30.9, 184, {"solida": true}],
	["RV_LobsterPots", -33.0, 0.6, 30.2, 70],
	["RV_NetHeap", -44.0, 0.6, 24.2, 130],
	["RV_BarrelFire", -38.8, 0.6, 26.0, 0, {"solida": true}],
	["RV_Llagut", -27.0, -0.25, 27.6, 168],

	# --- El portacontenidors encallat -------------------------------------------------
	["VLC_VaixellProa", 17.0, 0, -14.2, 180],
	["VLC_VaixellTram", 34.4, 0, -14.2, 180],
	["VLC_ContenidorsInundats", 30.6, 0, 1.0, 0],
	["VLC_PlataformaBidons", 24.3, 0, 6.3, 0],
	["VLC_PlataformaBidons", 28.35, 0, 7.0, 90],
	["VLC_TroncEncallat", 21.0, 0, -4.6, 15],

	# --- Llevant: la mar ----------------------------------------------------------------
	["VLC_CasaCantonada", 21.6, 0, 14.6, 0],
	["VLC_CasaEsventrada", 21.4, 0, 23.4, 90],
	["VLC_GruaCaiguda", 36.0, 0, 24.0, 90],
	["VLC_FarCurt", 43.2, 0, -1.0, 0],
	["VLC_PlataformaBidons", 44.3, 0, 5.2, 0],
	["VLC_PasseraPenjada", 38.3, 0, 6.1, 0],
	["VLC_PlataformaBidons", 32.4, 0, 7.4, 0],
	["VLC_CasaBarcassa", 25.6, 0, 36.6, 20],

	# --- La Isla ---------------------------------------------------------------------------
	["VLC_Micalet", 0, 0, -46, 0, {"clavada": true}],
	["VLC_LlotjaSeda", -27.0, 0, -49, 0, {"clavada": true}],
	["VLC_MercatCentral", 24.0, 0, -47.6, 0, {"clavada": true}],
	["VLC_Tinglado", -20.0, 0, -35.0, 0, {"clavada": true}],
	["CDE_Bombeig", 38.6, ILLA, -34.2, 0],
	["CDE_Bandera", 30.4, ILLA, -31.6, 0],
	["CDE_Tauler", 26.0, ILLA, -32.0, 0],
	["CDE_Mur", 32.6, ILLA, -35.4, -90],
	["CDE_PatrullaSisRodes", 19.0, ILLA, -33.6, 80],
	["CDE_Megafon", 10.4, ILLA, -31.4, 0],
	["CDE_Font", 7.6, ILLA, -38.6, 0],
	["CDE_Banc", 11.6, ILLA, -38.4, 0],

	# --- Marques de l'aigua --------------------------------------------------------------------
	["VLC_FanalAlgues", 5.2, 0, 27.0, 200],
	["VLC_FanalAlgues", -4.9, 0, 15.8, 20],
	["VLC_FanalAlgues", -4.7, 0, -12.0, 0],
	["VLC_FanalAlgues", 4.6, 0, -22.6, 180],
	["VLC_CotxeSubmergit", 4.6, 0, 17.6, 200],
	["VLC_CotxeSubmergit", -4.6, 0, 29.1, 30],
	["VLC_CotxeSubmergit", -30.6, 0, 11.0, 75],
	["VLC_TroncEncallat", -4.0, 0, -18.6, 80],
	["VLC_Canyis", 6.4, 0, -25.6, 0],
	["VLC_Canyis", 30.0, 0, 11.6, 90],
]

const TIRES := [
	# Embarcadors seguits davant de cada filera: 60 cm sobre el fang
	["VLC_EmbarcadorFacana", -8.15, 0, 31.8, 90, 6, 4.0],
	["VLC_EmbarcadorFacana", -8.15, 0, -4.7, 90, 6, 4.0],
	["VLC_EmbarcadorFacana", 8.15, 0, 12.2, -90, 4, 4.0],
	["VLC_EmbarcadorFacana", 8.15, 0, -4.0, -90, 2, 4.0],
	["VLC_EmbarcadorFacana", -25.45, 0, 10.0, -90, 6, 4.0],
	["VLC_EmbarcadorFacana", -25.45, 0, -23.0, -90, 6, 4.0],
	# Rai de bidons de la salaó
	["VLC_PlataformaBidons", -29.5, 0, 22.0, 0, 5, [-4, 0, 0]],
	["VLC_PlataformaBidons", -29.5, 0, 26.0, 90, 5, [-4, 0, 0]],
	["VLC_PlataformaBidons", -33.5, 0, 30.0, 0, 4, [-4, 0, 0]],
	# Dic de la CdE
	["CDE_Aqueducte", 16.0, ILLA, -56.8, 0, 4, 8.0],
]

const FONS := {
	"terra": "MAT_KcEarth",
	"barri": {"pas": 13.0, "radi": 215.0, "mida": [8, 11], "alt": [5.0, 11.0], "buit": 0.3, "marge": 5.0,
		"paret": "MAT_KcStuccoCream", "teulada": "MAT_RoofTile", "sense": [[44, 460, -400, 400], [-46, 46, -72, 60]]},
	"forat": [-60, 60, -80, 60],
}

const VISTES := {
	"1_arribada": [0, 2.3, 39.4, 0, 4.5, 0],
	"2_carrer": [-1.0, 2.3, 23.0, 7, 5.0, -12],
	"3_mercat": [-6.8, 2.3, 17.0, 4, 1.6, 2],
	"4_vaixell": [2.4, 2.3, -1.4, 15, 6.5, -15],
	"5_isla": [-3, 2.3, -26.6, 2, 13, -46],
	"6_general": [-58, 38, 66, 4, 2, -10],
	"7_mar": [60, 26, 40, 14, 3, -8],
	"8_pescadors": [-28.6, 2.3, 9.6, -38, 2.4, -8],
	"9_salao": [-29.4, 2.4, 24.0, -42, 2.6, 25],
}
