extends RefCounted
## Maqueta de **Puerto Hundido · El Dique**: el port, el vaixell encallat i les bombes de la CdE.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel nord, pel control de la CdE, i es baixa al moll.
##   z -64..-16   terra ferma (cota 0,5): control, bombeig, aqüeducte i tinglados.
##   z -16..60    el port inundat: vaixell, grua caiguda, contenidors i far. Passeres a 0,60.

const HORA := 8.4
const ARRIBADA := [6.0, 0.6, -60.0, 180.0]
const PERIMETRE := {
	"nord": [["runa", -58, -50], ["runa", 50, 58]],
	"ponent": [["runa", -70, -14], ["estacada", -17, 47]],
	"llevant": [["runa", -70, -14, {"cases": ["VLC_CasaSenseSostre", "VLC_CasaEsventrada"]}], ["roques", -17, 47]],
	"sud": [["roques", 10, 57], ["estacada", -57, 11]],
}
const LIMITS := [54.0, -67.8, 44.0]
const DESCOBREIX := &"barcelona"
const SORTIDES := [
	["puerto_hundido", &"puerto_hundido_from_dique", "EL CABANYAL", 6.0, 0.5, -65.6, 6.0, 1.4],
]
## Peu de cada pas: s'hi ha de poder arribar caminant.
const PASSOS := [[-10, 0.6, -18]]
const COLOR_LLUM := Color(0.92, 0.95, 1.0)

const MOLL := 0.5

const TERRES := [
	[-460, 460, -16, 460, 0.0, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	[-460, 460, -68, -16, MOLL, "MAT_KcCdeConcrete", -0.6, "MAT_KcSeaweedWall"],
]

const LLIT := {"fons": -1.9, "riba": 7.0, "vora": 0.28}
const AIGUA := [[-460, 460, -16, 460, 0.38, "mar"]]

const PECES := [
	# --- Passos cap als altres llocs ---
	["CDE_PortaControl", 6.0, MOLL, -65.6, 180],
	# --- La CdE vol recuperar la ciutat -----------------------------------------------------
	["CDE_PortaControl", 6.0, MOLL, -52.0, 180],
	["CDE_TorreGuaita", -4.0, MOLL, -46.6, 180],
	["CDE_PatrullaSisRodes", 16.0, MOLL, -45.0, 160],
	["CDE_CamioBlindat", 21.0, MOLL, -45.0, 180],
	["CDE_Barraco", 36.0, MOLL, -46.0, 0],
	["CDE_Barraco", 36.0, MOLL, -37.0, 0],
	["CDE_Bombeig", -40.0, MOLL, -38.0, 0],
	["CDE_Bombeig", -40.0, MOLL, -47.3, 0],
	["CDE_Transformador", -48.4, MOLL, -38.0, 0],
	["CDE_Diposit", 13.6, MOLL, -38.0, 0],
	["CDE_Turbina", -20.0, MOLL, -46.0, 0],
	["CDE_Bandera", 1.0, MOLL, -44.0, 0],
	["CDE_Tauler", 12.0, MOLL, -46.0, 180],
	["CDE_Megafon", 0, MOLL, -20.0, 0],
	["CDE_Font", 24.0, MOLL, -36.0, 0],
	# --- Els tinglados ----------------------------------------------------------------------------
	["VLC_Tinglado", -38.0, 0, -24.0, 0, {"clavada": true}],
	["VLC_Tinglado", -24.0, 0, -24.0, 0, {"clavada": true}],
	["VLC_Tinglado", 14.0, 0, -24.0, 0, {"clavada": true}],
	["VLC_Tinglado", 28.0, 0, -24.0, 0, {"clavada": true}],
	["VLC_Tinglado", 42.0, 0, -24.0, 0, {"clavada": true}],
	# --- El vaixell encallat, la grua i els contenidors -----------------------------------------------
	["VLC_VaixellProa", 18.0, 0, 0, 0],
	["VLC_VaixellTram", 3.0, 0, 0, 0],
	["VLC_GruaCaiguda", 4.0, 0, 16.0, 0],
	["VLC_ContenidorsInundats", -23.4, 0, 10.0, 0],
	["VLC_ContenidorsInundats", 38.0, 0, -4.0, 70],
	["VLC_FarCurt", 41.0, 0, 22.0, -90],
	["VLC_CasaEnfonsada", -34.0, 0, 30.0, 90],
	["VLC_CasaBarcassa", -22.0, 0, 24.0, 0],
	# --- Passeres ---------------------------------------------------------------------------------------
	["VLC_PlataformaBidons", -9.3, 0, -14.1, 0],
	["VLC_PasseraPenjada", -9.3, 0, -8.1, 90],
	["VLC_PlataformaBidons", -9.3, 0, -2.1, 0],
	["VLC_PlataformaBidons", -5.3, 0, -2.1, 0],
	["VLC_PontBarques", -9.3, 0, 3.9, 90],
	["VLC_PlataformaBidons", -11.6, 0, 9.9, 0],
	["VLC_PlataformaBidons", -7.6, 0, 9.9, 0],
	["VLC_PlataformaBidons", -11.6, 0, 13.9, 0],
	["VLC_PlataformaBidons", -11.6, 0, 17.9, 90],
	["VLC_PlataformaBidons", -11.6, 0, 21.9, 0],
	["VLC_PasseraPenjada", -5.6, 0, 21.9, 0],
	["VLC_PlataformaBidons", 0.4, 0, 21.9, 0],
	["VLC_PontBarques", 6.4, 0, 21.9, 0],
	["VLC_PlataformaBidons", 12.4, 0, 21.9, 0],
	["VLC_PasseraPenjada", 18.4, 0, 21.9, 0],
	["VLC_PlataformaBidons", 24.4, 0, 21.9, 0],
	["VLC_PontBarques", 30.4, 0, 21.9, 0],
	["VLC_PlataformaBidons", 35.0, 0, 21.9, 0],
	["VLC_MercatFlotant", 0.4, 0, 25.9, 180],
	["VLC_MercatFlotant", 12.4, 0, 25.9, 180],
	["VLC_HortFlotant", 24.4, 0, 25.9, 0],
	["VLC_SiniaMarea", -9.6, 0, 26.0, 0],
	["VLC_TroncEncallat", 30.0, 0, 11.0, 30],
	["VLC_TroncEncallat", -26.0, 0, -8.0, -20],
	["VLC_CotxeSubmergit", -18.0, 0, -9.0, 60],
	["VLC_CotxeSubmergit", 6.0, 0, 30.0, 200],
	["VLC_FanalAlgues", -7.0, 0, -11.8, 0],
	["VLC_FanalAlgues", 14.8, 0, 19.2, 80],
	["VLC_Canyis", -42.0, 0, 8.0, 80],
	["VLC_Canyis", -46.0, 0, 20.0, 60],
	["VLC_GruaCaiguda", -60.0, 0, 70.0, 40, {"fons": true}],
	["VLC_VaixellProa", 90.0, 0, 90.0, 200, {"fons": true}],
]

const TIRES := [
	["CDE_Mur", 0.0, MOLL, -65.6, 180, 14, [-4, 0, 0]],
	["CDE_Mur", 12.0, MOLL, -65.6, 180, 11, [4, 0, 0]],
	["CDE_Mur", 0.0, MOLL, -52.0, 180, 14, [-4, 0, 0]],
	["CDE_Mur", 12.0, MOLL, -52.0, 180, 11, [4, 0, 0]],
	# Aqüeducte: del bombeig cap al dipòsit
	["CDE_Aqueducte", -29.8, MOLL + 5.0, -38.0, 0, 5, 8.0, {"clavada": true}],
	["CDE_SuportAlt", -25.8, MOLL, -38.0, 0, 5, 8.0],
	["CDE_Fanal", -44.0, MOLL, -32.0, 180, 10, [10, 0, 0]],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-460, 460, -68, 460], "y": MOLL,
	"barri": {"pas": 13.0, "radi": 215.0, "mida": [8, 11], "alt": [6.0, 13.0], "buit": 0.25, "marge": 4.0, "y": MOLL,
		"paret": "MAT_KcStuccoCream", "teulada": "MAT_RoofTile"},
}

const VISTES := {
	"1_arribada": [6, 2.2, -60, 6, 5, -30],
	"2_moll": [-1, 2.2, -18, 9, 7, 2],
	"3_vaixell": [-11.2, 2.3, 7.6, 14, 7, -1],
	"4_grua": [0.4, 2.3, 23.4, 8, 5, 6],
	"5_far": [27, 2.3, 21, 42, 6, 22],
	"6_bombeig": [-24, 2.2, -31, -42, 5, -42],
	"7_general": [-58, 40, 58, 6, 0, -8],
}
