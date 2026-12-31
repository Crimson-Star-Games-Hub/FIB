extends RefCounted
## Maqueta de **Puerto Hundido · El Cauce**: el llit del Túria inundat, el museu de costelles i la Horda.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud i es creua l'aigua cap a les Torres de Serrans.
##   z  44..64    riba sud (cota 0,5): cases de rajola.
##   z -31..44    l'aigua. Llit a 0, superfície a 0,38, passeres a 0,60. A l'est, el museu; a l'oest, el
##                banc de fang on la Horda s'ha fet una arena.
##   z -62..-31   riba nord (cota 0,5): les torres i la ciutat vella.

const HORA := 17.6
const ARRIBADA := [0.0, 0.6, 60.0, 0.0]
const LIMITS := [52.0, -58.0, 67.0]
const SORTIDES := [
	["puerto_hundido", &"puerto_hundido_from_cauce", "EL CABANYAL", 0.0, 0.5, 64.6, 6.0, 1.4],
]

const RIBA := 0.5
const BANC := 0.6

const TERRES := [
	[-460, 460, -31, 44, 0.0, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	[-460, 460, 44, 68, RIBA, "MAT_KcStoneGodella", -0.6, "MAT_KcSeaweedWall"],
	[-460, 460, -66, -31, RIBA, "MAT_KcStoneGodella", -0.6, "MAT_KcSeaweedWall"],
	[-46, -10, -12, 22, BANC, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
]

const AIGUA := [[-460, 460, -31, 44, 0.38, "mar"]]

const PECES := [
	# --- Passos cap als altres llocs ---
	["HOR_ArcoCuernos", 0, RIBA, 64.6, 0],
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
	# --- A ponent: l'arena de fang de la Horda ------------------------------------------------------
	["VLC_PasseraPenjada", -6.0, 0, 1.9, 0],
	["HOR_ArcoCuernos", -12.0, BANC, 1.9, 90],
	["HOR_ToroChatarra", -29.0, BANC, 3.0, 90],
	["HOR_Yurta", -41.0, BANC, -6.4, 60],
	["HOR_Yurta", -41.6, BANC, 16.0, 110],
	["HOR_TorreBidones", -14.6, BANC, -8.6, 90],
	["HOR_TotemCascos", -14.0, BANC, 6.4, 90],
	["HOR_TotemCascos", -14.0, BANC, -2.8, 90],
	["HOR_BanderaCapote", -16.0, BANC, 17.0, 90],
	["HOR_HogueraBidon", -20.0, BANC, 18.0, 0],
	["HOR_CocinaAsador", -29.0, BANC, 19.0, 180],
	["HOR_JaulaPresos", -28.0, BANC, -9.4, 0],
	["HOR_CarroGuerra", -20.6, BANC, -8.0, 40],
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

const RODES := [["HOR_BarreraArena", -29.0, BANC, 3.0, 8.6, 13, 0, 10, 180, {"desfasa": -50.0}]]

const FONS := {
	"terra": "MAT_KcStoneGodella", "forat": [-460, 460, -66, 68], "y": RIBA,
	"barri": {"pas": 13.0, "radi": 215.0, "mida": [8, 11], "alt": [5.0, 11.0], "buit": 0.2, "marge": 3.0, "y": RIBA,
		"paret": "MAT_KcStuccoCream", "teulada": "MAT_RoofTile", "sense": [[-44, 44, -100, -60]]},
}

const VISTES := {
	"1_arribada": [0, 2.3, 60, 0, 6, 0],
	"2_bus": [2.6, 2.3, 41, 6, 5, -10],
	"3_museu": [14, 2.3, 15, 29, 5, -2],
	"4_horda": [-9, 2.4, 3.2, -30, 4, 3],
	"5_torres": [-1, 2.3, -12, 1, 9, -42],
	"6_general": [60, 42, 70, -4, 0, -4],
	"7_ribera": [6, 2.3, 46.4, -22, 5, 48],
}
