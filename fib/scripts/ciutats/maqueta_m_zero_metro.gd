extends RefCounted
## Maqueta de **M-Zero** (Madrid): una estació de metro sota la Gran Vía, camp dels penitents.
## Taula per a `maqueta_world.gd`; l'escena hereta de `maqueta_interior.tscn`.
##
## X cap a l'est, Z cap al sud. La via va de ponent a llevant; el carrer és a 5,6 m.
##   x -40..-16   tres trams de túnel esfondrat: s'hi arriba per aquí.
##   x -16..16    l'estació: dues andanes a 1,1 m i un forat al sostre a x 5..10.
##   x  16..40    tres trams més, fins a l'esllavissada que tanca el túnel.

const INTERIOR := true
const HORA := 19.0
const SOL := [52.0, 30.0, 2.6]
const ARRIBADA := [-36.4, 0.4, 1.0, -90.0]
const LIMITS := [40.0, -8.4, 8.4]
const SORTIDES := [
	["m_zero", &"m_zero_from_metro", "VÍA DE LOS TROFEOS", -39.7, 0.0, 0.0, 0.6, 7.0],
]
const COLOR_LLUM := Color(1.0, 0.50, 0.20)

const MUR := "MAT_KcConcreteStained"
const RAJOLA := "MAT_KcTileCream"
const FRIS := "MAT_KcTileBlue"
const TERRA := "MAT_KcConcretePale"
const CARRER := 5.6
const ANDANA := 1.1

const TERRES := [
	[-42, 42, -12, 12, -0.12, "MAT_KcBallast", -0.7, MUR],
	# Llit de la via dins l'estació
	[-16, 16, -3.7, 3.7, 0.0, "MAT_KcBallast", -0.12, "MAT_KcBallast"],
	# Andanes, amb la vora de pedra
	[-16, 16, 4.1, 8.4, ANDANA, TERRA, -0.12, MUR],
	[-16, 16, -8.4, -4.1, ANDANA, TERRA, -0.12, MUR],
	[-16, 16, 3.7, 4.1, ANDANA + 0.03, "MAT_KcStoneGranite", -0.12, MUR],
	[-16, 16, -4.1, -3.7, ANDANA + 0.03, "MAT_KcStoneGranite", -0.12, MUR],
	# Graons de la via a l'andana
	[-14.6, -13.0, 2.9, 3.7, 0.56, MUR, 0.0, MUR],
	[-14.6, -13.0, -3.7, -2.9, 0.56, MUR, 0.0, MUR],
	[12.6, 14.2, 2.9, 3.7, 0.56, MUR, 0.0, MUR],
	# Parets de l'estació: formigó, rajola i fris
	[-16.4, 16.4, 8.4, 9.0, CARRER, MUR, -0.12, MUR],
	[-16.4, 16.4, -9.0, -8.4, CARRER, MUR, -0.12, MUR],
	[-15.9, 15.9, 8.3, 8.4, 3.6, RAJOLA, ANDANA, RAJOLA],
	[-15.9, 15.9, -8.4, -8.3, 3.6, RAJOLA, ANDANA, RAJOLA],
	[-15.9, 15.9, 8.26, 8.4, 3.95, FRIS, 3.65, FRIS],
	[-15.9, 15.9, -8.4, -8.26, 3.95, FRIS, 3.65, FRIS],
	# Testeres, a banda i banda de la boca del túnel
	[-16.4, -15.95, 3.75, 8.4, CARRER, MUR, -0.12, MUR],
	[-16.4, -15.95, -8.4, -3.75, CARRER, MUR, -0.12, MUR],
	[15.95, 16.4, 3.75, 8.4, CARRER, MUR, -0.12, MUR],
	[15.95, 16.4, -8.4, -3.75, CARRER, MUR, -0.12, MUR],
	# Sostre, amb el forat de x 5..10
	[-16.4, 5.0, -9.0, 9.0, CARRER + 0.6, "MAT_KcAsphalt", CARRER, MUR],
	[10.0, 16.4, -9.0, 9.0, CARRER + 0.6, "MAT_KcAsphalt", CARRER, MUR],
	[5.0, 10.0, -9.0, -3.4, CARRER + 0.6, "MAT_KcAsphalt", CARRER, MUR],
	[5.0, 10.0, 4.4, 9.0, CARRER + 0.6, "MAT_KcAsphalt", CARRER, MUR],
	# Terra del carrer a banda i banda del túnel
	[-60, -16.4, 5.9, 40, CARRER, "MAT_KcStoneSmoked", -0.7, MUR],
	[-60, -16.4, -40, -5.9, CARRER, "MAT_KcStoneSmoked", -0.7, MUR],
	[16.4, 60, 5.9, 40, CARRER, "MAT_KcStoneSmoked", -0.7, MUR],
	[16.4, 60, -40, -5.9, CARRER, "MAT_KcStoneSmoked", -0.7, MUR],
	[-16.4, 16.4, 9.0, 40, CARRER, "MAT_KcStoneSmoked", -0.7, MUR],
	[-16.4, 16.4, -40, -9.0, CARRER, "MAT_KcStoneSmoked", -0.7, MUR],
	# Caps del túnel
	[-60, -40.2, -5.9, 5.9, CARRER, MUR, -0.7, MUR],
	[40.2, 60, -5.9, 5.9, CARRER, MUR, -0.7, MUR],
]

const FILERES := [
	# Pilars de les andanes, bigues i travesses
	[8, 4.2, 0, 0, [-14.95, -14.45, 4.6, 5.1, CARRER, RAJOLA, ANDANA, RAJOLA]],
	[8, 4.2, 0, 0, [-14.95, -14.45, -5.1, -4.6, CARRER, RAJOLA, ANDANA, RAJOLA]],
	[5, 4.2, 0, 0, [-14.9, -14.5, -8.3, 8.3, CARRER - 0.02, MUR, CARRER - 0.4, MUR]],
	[2, 4.2, 0, 0, [10.3, 10.7, -8.3, 8.3, CARRER - 0.02, MUR, CARRER - 0.4, MUR]],
	[46, 0.7, 0, 0, [-15.85, -15.6, -3.1, -0.6, 0.09, "MAT_KcSleeper", -0.02, "MAT_KcSleeper"]],
	[46, 0.7, 0, 0, [-15.85, -15.6, 0.6, 3.1, 0.09, "MAT_KcSleeper", -0.02, "MAT_KcSleeper"]],
	[2, 0, 0, 1.44, [-16, 16, -2.61, -2.54, 0.2, "MAT_KcRailSteel", 0.09, "MAT_KcRailSteel"]],
	[2, 0, 0, 1.44, [-16, 16, 1.1, 1.17, 0.2, "MAT_KcRailSteel", 0.09, "MAT_KcRailSteel"]],
]

const PECES := [
	# Barricada de l'entrada i camp a l'andana sud
	["HOR_TotemCascos", -15.0, ANDANA, 6.8, -30],
	["HOR_HogueraBidon", -4.6, 0.0, 0.2, 0],
	["HOR_JaulaPresos", 13.6, ANDANA, 6.3, -90],
	["HOR_AltarCirios", 0.6, ANDANA, -6.4, 0],
	["HOR_CadenadoPenitentes", -5.6, ANDANA, -6.6, 0],
	["HOR_SoporteEspadas", -10.4, ANDANA, -7.6, 0],
	["HOR_SoporteEspadas", 6.0, ANDANA, 7.6, 180],
	["KC_VagonCerrado", 9.6, 0.0, -1.85, 0, {"clavada": true}],
	["RV_BunkBedWood", -11.6, ANDANA, 7.2, 0],
	["RV_BunkBedWood", -9.6, ANDANA, 7.2, 0],
	["RV_MattressFloorBed", -6.6, ANDANA, 7.0, 90],
	["RV_MattressFloorBed", -2.8, ANDANA, 7.0, -90],
	["RV_MailSack", 0.0, ANDANA, 7.6, 20],
	["RV_CementSacks", 11.4, ANDANA, -7.0, 0],
	["RV_BarrelFire", 2.8, ANDANA, 6.6, 0],
	["RV_RailSignalLight", -17.0, 0.05, 3.2, 90],
	["RV_RailSignalLight", 17.0, 0.05, -3.2, -90],
	["HOR_MontanaBotin", 38.0, 0.1, 0.4, -90],
	["HOR_BarreraArena", 30.4, 0.1, -1.7, 90],
	# El carrer, vist per les esquerdes
	["MZ_FachadaMonumental", -30, CARRER, -15, 0, {"fons": true}],
	["MZ_FachadaTemplete", -20, CARRER, -15, 0, {"fons": true}],
	["MZ_FachadaMonumental", 24, CARRER, -15, 0, {"fons": true}],
	["MZ_CineMarquesina", 36, CARRER, -15, 0, {"fons": true}],
	["MZ_FachadaMonumental", -26, CARRER, 15, 180, {"fons": true}],
	["MZ_FachadaMonumental", 30, CARRER, 15, 180, {"fons": true}],
	["MZ_FachadaMonumental", 6, CARRER, -15, 0, {"fons": true}],
	["MZ_FachadaTemplete", 8, CARRER, 15, 180, {"fons": true}],
]

const TIRES := [
	["MZ_TunelMetro", -36, 0, 0, 0, 3, [8, 0, 0]],
	["MZ_TunelMetro", 20, 0, 0, 0, 3, [8, 0, 0]],
]

## Via, les dues andanes, el vagó, i el botí del fons.
const PASSOS := [[-20, 0.2, 0], [-9, ANDANA, 5.8], [3, ANDANA, 5.8], [-12, ANDANA, -5.8], [8, 0, 1.8], [34, 0.2, 2.4]]

const LLUMS := [
	[-4.6, 2.2, 0.2, 15.0, 4.5, COLOR_LLUM], [0.6, 3.6, -5.0, 10.0, 2.6, COLOR_LLUM],
	[-10.6, 3.8, 6.0, 10.0, 2.6, Color(1.0, 0.66, 0.36)], [2.8, 2.8, 6.4, 10.0, 2.4, COLOR_LLUM],
	[7.5, 5.2, 0.6, 14.0, 1.6, Color(0.86, 0.90, 1.0)],
	[36.0, 2.4, 0.0, 8.0, 1.6, COLOR_LLUM],
]

const FONS := {"terra": "MAT_KcHordeAsh", "forat": [-60, 60, -40, 40], "y": 5.6}

const VISTES := {
	"1_arribada": [-37.0, 1.9, 1.0, -16, 2.2, 0],
	"2_boca": [-19.6, 1.9, 0.6, 0, 2.4, -0.6],
	"3_estacio": [-13.8, 2.9, 6.0, 6, 2.0, -4],
	"4_altar": [-1.4, 2.9, 5.8, 0.6, 2.6, -7],
	"5_forat": [2.0, 1.8, 2.4, 10, 3.6, -1.6],
	"6_final": [20.0, 1.9, 1.6, 38, 1.8, 0],
}
