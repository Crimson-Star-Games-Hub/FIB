extends RefCounted
## Maqueta de **Puerto Hundido · El Cauce**: el llit del Túria inundat, el museu de costelles i els canyissers.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud i es creua l'aigua cap a les Torres de Serrans.
##   z  44..64    riba sud (cota 0,5): cases de rajola.
##   z -31..44    l'aigua, d'uns dos metres, amb la superfície a 0,38 i passeres a 0,60. A l'est, el
##                museu; a l'oest, un banc de fang on viuen els qui tallen canyís.
##   z -62..-31   riba nord (cota 0,5): les torres i la ciutat vella.

const HORA := 17.6
const ARRIBADA := [0.0, 0.6, 60.0, 0.0]
const PERIMETRE := {
	"nord": "runa", "sud": "runa",
	"ponent": [["runa", -61, -29], ["roques", -33, 46], ["runa", 42, 70]],
	"llevant": [["runa", -61, -29], ["roques", -33, 46], ["runa", 42, 70]],
}
const LIMITS := [52.0, -58.0, 67.0]
const SORTIDES := [
	["puerto_hundido", &"puerto_hundido_from_cauce", "EL CABANYAL", 0.0, 0.5, 64.6, 6.0, 1.4],
]

const RIBA := 0.5
const BANC := 0.46

const TERRES := [
	[-460, 460, -31, 44, 0.0, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	[-460, 460, 44, 68, RIBA, "MAT_KcStoneGodella", -0.6, "MAT_KcSeaweedWall"],
	[-460, 460, -66, -31, RIBA, "MAT_KcStoneGodella", -0.6, "MAT_KcSeaweedWall"],
]

const LLIT := {"fons": -1.9, "riba": 7.0, "vora": 0.2, "bancs": [[-29.0, 5.0, 24.0, 19.0, BANC]]}
const AIGUA := [[-460, 460, -31, 44, 0.38, "mar"]]

const PECES := [
	# --- Passos cap als altres llocs ---
	["VLC_FanalAlgues", -4.0, RIBA, 64.0, 10],
	["VLC_FanalAlgues", 4.0, RIBA, 64.0, 190],
	# --- L'eix: de la riba sud a les torres ------------------------------------------------
	["VLC_PlataformaBidons", 0, 0, 41.9, 0],
	["VLC_BusPont", 0, 0, 33.9, 90],
	["VLC_PlataformaBidons", 0, 0, 25.9, 0],
	["VLC_PasseraPenjada", 0, 0, 19.9, 90],
	["VLC_PlataformaBidons", 0, 0, 13.9, 0],
	["VLC_PontBarques", 0, 0, 7.9, 90],
	["VLC_PlataformaBidons", 0, 0, 1.9, 0],
	["VLC_PlataformaBidons", 0, 0, -2.1, 90],
	["VLC_PasseraPenjada", 0, 0, -8.1, 90],
	["VLC_PlataformaBidons", 0, 0, -14.1, 0],
	["VLC_BusPont", 0, 0, -22.1, 90],
	["VLC_PlataformaBidons", 0, 0, -30.1, 0, {"clavada": true}],
	["VLC_TorresSerrans", 0, 0, -42.0, 0, {"clavada": true}],
	# --- A llevant: el museu mig enfonsat --------------------------------------------------------
	["VLC_PasseraPenjada", 6.0, 0, 13.9, 0],
	["VLC_PlataformaBidons", 12.0, 0, 13.9, 0],
	["VLC_PontBarques", 18.0, 0, 13.9, 0],
	["VLC_PlataformaBidons", 24.0, 0, 13.9, 0],
	["VLC_PlataformaBidons", 28.0, 0, 13.9, 0],
	["VLC_PlataformaBidons", 28.0, 0, 9.9, 90],
	["VLC_PlataformaBidons", 28.0, 0, 5.9, 0],
	["VLC_MuseuCostelles", 28.0, 0, 0, 0],
	["VLC_HortFlotant", 12.0, 0, 9.9, 0],
	["VLC_HortFlotant", 12.0, 0, 17.9, 0],
	["VLC_SiniaMarea", 26.0, 0, 18.1, 0],
	["VLC_MercatFlotant", 4.1, 0, 25.9, 90],
	["VLC_MercatFlotant", -4.1, 0, 25.9, -90],
	# --- A ponent: el banc de fang dels canyissers ---------------------------------------------------
	["VLC_PasseraPenjada", -6.0, 0, 1.9, 0],
	["VLC_Barraca", -37.0, 0, 9.0, 90, {"clavada": true}],
	["RV_FishermanHut", -31.0, BANC, -5.6, 30, {"solida": true}],
	["RV_BoatUnderConstruction", -23.0, BANC, 12.0, 65, {"solida": true}],
	["RV_Llagut", -12.4, 0.0, 10.4, 205, {"solida": true}],
	["RV_NetDrying", -22.0, BANC, -4.4, 15, {"solida": true}],
	["RV_NetDrying", -26.6, BANC, -5.6, 8, {"solida": true}],
	["RV_LobsterPots", -19.0, BANC, 1.0, 40],
	["RV_NetHeap", -28.4, BANC, 2.4, 100],
	["RV_BarrelFire", -25.4, BANC, 4.4, 0, {"solida": true}],
	["VLC_TroncEncallat", -38.0, 0.4, -4.0, 60, {"clavada": true}],
	["VLC_HortFlotant", -22.0, 0, 24.6, 0],
	["VLC_HortFlotant", -26.0, 0, 24.6, 180],
	["VLC_Canyis", -13.6, 0.35, -5.6, 100, {"clavada": true}],
	["VLC_Canyis", -19.0, 0.3, -9.4, 20, {"clavada": true}],
	["VLC_Canyis", -43.0, 0.35, 0.0, 80, {"clavada": true}],
	["VLC_Canyis", -34.0, 0.35, -10.0, 5, {"clavada": true}],
	["VLC_Canyis", -43.4, 0.35, 15.0, 110, {"clavada": true}],
	["VLC_Canyis", -31.6, 0.3, 19.0, 170, {"clavada": true}],
	# --- Riba sud --------------------------------------------------------------------------------------
	["VLC_CasaCantonada", -12.0, 0, 52.6, 180, {"clavada": true}],
	["VLC_CasaVerda", 12.0, 0, 52.6, 180, {"clavada": true}],
	["VLC_CasaSenseSostre", 21.0, 0, 52.6, 180, {"clavada": true}],
	["VLC_CasaBlava", -21.0, 0, 52.6, 180, {"clavada": true}],
	["VLC_CasaEsventrada", -30.0, 0, 52.6, 180, {"clavada": true}],
	["VLC_CasaEsventrada", 30.0, 0, 52.6, 180, {"clavada": true}],
	["VLC_Barraca", 41.0, 0, 52.0, 180, {"clavada": true}],
	["VLC_CasaEnfonsada", -38.0, 0, 36.0, 180],
	["VLC_CasaBarcassa", 14.0, 0, 41.8, 180],
	# --- Riba nord ----------------------------------------------------------------------------------------
	["VLC_CasaVerda", -18.0, 0, -38.0, 0, {"clavada": true}],
	["VLC_CasaSenseSostre", -27.0, 0, -38.0, 0, {"clavada": true}],
	["VLC_CasaEsventrada", -36.0, 0, -38.0, 0, {"clavada": true}],
	["VLC_CasaBlava", 18.0, 0, -38.0, 0, {"clavada": true}],
	["VLC_CasaSenseSostre", 27.0, 0, -38.0, 0, {"clavada": true}],
	["VLC_CasaEsventrada", 36.0, 0, -38.0, 0, {"clavada": true}],
	["VLC_Micalet", 24.0, 0, -86.0, 0, {"fons": true}],
	["VLC_MercatCentral", -26.0, 0, -80.0, 0, {"fons": true}],
	# --- El que ha portat l'aigua -----------------------------------------------------------------------------
	["VLC_CotxeSubmergit", 8.0, 0, 30.0, 40],
	["VLC_CotxeSubmergit", -9.0, 0, 34.0, -60],
	["VLC_CotxeSubmergit", 10.0, 0, -20.0, 160],
	["VLC_TroncEncallat", 13.0, 0, 0, 30],
	["VLC_TroncEncallat", -12.0, 0, -22.0, 100],
	["VLC_FanalAlgues", 3.4, 0, 16.0, 0],
	["VLC_FanalAlgues", -3.4, 0, -14.0, 120],
	["VLC_FanalAlgues", 21.0, 0, 17.4, 60],
	["VLC_Canyis", -22.0, 0, 28.0, 0],
	["VLC_Canyis", -30.0, 0, 27.0, 10],
	["VLC_Canyis", 44.0, 0, 20.0, 80],
	["VLC_Canyis", 40.0, 0, -18.0, 20],
	["VLC_Canyis", -30.0, 0, -20.0, 0],
	["VLC_Canyis", 16.0, 0, -26.0, 0],
]

const FONS := {
	"terra": "MAT_KcStoneGodella", "forat": [-460, 460, -66, 68], "y": RIBA,
	"barri": {"pas": 13.0, "radi": 215.0, "mida": [8, 11], "alt": [5.0, 11.0], "buit": 0.2, "marge": 3.0, "y": RIBA,
		"paret": "MAT_KcStuccoCream", "teulada": "MAT_RoofTile", "sense": [[-44, 44, -100, -60]]},
}

const VISTES := {
	"1_arribada": [0, 2.3, 60, 0, 6, 0],
	"2_bus": [2.6, 2.3, 41, 6, 5, -10],
	"3_museu": [14, 2.3, 15, 29, 5, -2],
	"4_canyissers": [-9, 2.4, 3.2, -30, 4, 3],
	"5_torres": [-1, 2.3, -12, 1, 9, -42],
	"6_general": [60, 42, 70, -4, 0, -4],
	"7_ribera": [6, 2.3, 46.4, -22, 5, 48],
}
