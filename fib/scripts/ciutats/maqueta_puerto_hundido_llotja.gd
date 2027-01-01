extends RefCounted
## Maqueta de **Puerto Hundido** (València): l'interior de la Llotja de la Seda.
## Taula per a `maqueta_world.gd`; l'escena hereta de `maqueta_interior.tscn`.
##
## X cap a l'est, Z cap al sud. Quinze trams de 6 × 6 m, amb una columna al centre de cada un.
## Hi ha un pam d'aigua; s'hi camina per damunt o per les plataformes (cota 0,6).
##   z   9..14    embarcador i porta, entre les columnes x = 0 i x = 6.
##   z   1..5     plataformes de les parades, a llevant i a ponent.
##   z  -9..-7    estrada de pedra on canvien moneda els de la SCO.

const INTERIOR := true
const HORA := 17.5
const SOL := [34.0, 20.0, 3.2]
const ARRIBADA := [3.0, 0.9, 6.5, 0.0]
const LIMITS := [15.4, -9.8, 14.0]
const SORTIDES := [
	["puerto_hundido", &"puerto_hundido_from_llotja", "LA ISLA", 3.0, 0.6, 9.4, 3.0, 0.4, "porta"],
]
const COLOR_LLUM := Color(1.0, 0.70, 0.40)

const PEDRA := "MAT_KcStoneGodella"
const FOSCA := "MAT_KcLimestoneDark"
const TAULO := "MAT_KcPlanksGrey"
const DALT := 11.2

const TERRES := [
	[-16.2, 16.2, -10.2, 10.0, -0.12, PEDRA, -0.6, PEDRA],
	# Mur sud: ampit, brancals de les finestres i part de dalt; la porta és a x 1,5..4,5
	[-15.95, 1.5, 9.05, 9.95, 3.2, PEDRA, -0.4, PEDRA],
	[4.5, 15.95, 9.05, 9.95, 3.2, PEDRA, -0.4, PEDRA],
	[-15.95, -9.9, 9.05, 9.95, 7.6, PEDRA, 3.2, PEDRA],
	[-8.1, -3.9, 9.05, 9.95, 7.6, PEDRA, 3.2, PEDRA],
	[-2.1, 1.5, 9.05, 9.95, 7.6, PEDRA, 3.2, PEDRA],
	[4.5, 8.1, 9.05, 9.95, 7.6, PEDRA, 3.2, PEDRA],
	[9.9, 15.95, 9.05, 9.95, 7.6, PEDRA, 3.2, PEDRA],
	[1.5, 4.5, 9.05, 9.95, 7.6, PEDRA, 4.3, PEDRA],
	[-15.95, 15.95, 9.05, 9.95, DALT, PEDRA, 7.6, PEDRA],
	# Mur nord
	[-15.95, 15.95, -9.95, -9.05, 3.2, PEDRA, -0.4, PEDRA],
	[-15.95, -9.9, -9.95, -9.05, 7.6, PEDRA, 3.2, PEDRA],
	[-8.1, -3.9, -9.95, -9.05, 7.6, PEDRA, 3.2, PEDRA],
	[-2.1, 2.1, -9.95, -9.05, 7.6, PEDRA, 3.2, PEDRA],
	[3.9, 8.1, -9.95, -9.05, 7.6, PEDRA, 3.2, PEDRA],
	[9.9, 15.95, -9.95, -9.05, 7.6, PEDRA, 3.2, PEDRA],
	[-15.95, 15.95, -9.95, -9.05, DALT, PEDRA, 7.6, PEDRA],
	# Murs de llevant i de ponent, i coberta
	[-15.95, -15.05, -9.0, 9.0, DALT, PEDRA, -0.4, PEDRA],
	[15.05, 15.95, -9.0, 9.0, DALT, PEDRA, -0.4, PEDRA],
	[-15.95, 15.95, -9.95, 9.95, DALT + 0.5, PEDRA, DALT, PEDRA],
	# Ratlla de l'aigua: sòcol tacat
	[-14.9, 1.3, 8.96, 9.05, 1.1, FOSCA, 0.0, FOSCA],
	[4.7, 14.9, 8.96, 9.05, 1.1, FOSCA, 0.0, FOSCA],
	[-14.9, 14.9, -9.05, -8.96, 1.1, FOSCA, 0.0, FOSCA],
	[-15.05, -14.96, -8.9, 8.9, 1.1, FOSCA, 0.0, FOSCA],
	[14.96, 15.05, -8.9, 8.9, 1.1, FOSCA, 0.0, FOSCA],
	# Portalada tancada: dues fulles de taulons amb travessers i una tanca de ferro
	[1.5, 2.985, 9.46, 9.58, 4.3, "MAT_KcPlanks", 0.6, "MAT_KcPlanks"],
	[3.015, 4.5, 9.46, 9.58, 4.3, "MAT_KcPlanks", 0.6, "MAT_KcPlanks"],
	[1.6, 2.94, 9.39, 9.465, 1.15, TAULO, 0.95, TAULO], [3.06, 4.4, 9.39, 9.465, 1.15, TAULO, 0.95, TAULO],
	[1.6, 2.94, 9.39, 9.465, 2.65, TAULO, 2.45, TAULO], [3.06, 4.4, 9.39, 9.465, 2.65, TAULO, 2.45, TAULO],
	[1.6, 2.94, 9.39, 9.465, 4.1, TAULO, 3.9, TAULO], [3.06, 4.4, 9.39, 9.465, 4.1, TAULO, 3.9, TAULO],
	[2.6, 3.4, 9.34, 9.395, 1.78, "MAT_KcMetalBlack", 1.70, "MAT_KcMetalBlack"],
	# Embarcador, llindar i graons
	[0.0, 6.0, 9.95, 14.0, 0.6, PEDRA, -0.6, PEDRA],
	[1.5, 4.5, 8.0, 9.95, 0.6, PEDRA, -0.1, PEDRA],
	[1.5, 4.5, 7.4, 8.0, 0.3, PEDRA, -0.1, PEDRA],
	[2.4, 3.6, 4.9, 8.2, 0.68, TAULO, 0.61, TAULO],
	# Estrada del canvi
	[-5.0, 5.0, -9.0, -6.95, 0.6, PEDRA, -0.1, PEDRA],
	[-1.4, 1.4, -6.95, -6.4, 0.3, PEDRA, -0.1, PEDRA],
	[2.4, 3.6, -7.2, -4.9, 0.68, TAULO, 0.61, TAULO],
	[2.4, 3.6, -1.2, 1.2, 0.68, TAULO, 0.61, TAULO],
]

const FILERES := [
	# Traceria: un mainell i un travesser per finestra
	[2, 6.0, 0, 0, [-9.07, -8.93, 9.4, 9.6, 7.6, PEDRA, 3.2, PEDRA]],
	[1, 0, 0, 0, [8.93, 9.07, 9.4, 9.6, 7.6, PEDRA, 3.2, PEDRA]],
	[4, 6.0, 0, 0, [-9.07, -8.93, -9.6, -9.4, 7.6, PEDRA, 3.2, PEDRA]],
	[2, 6.0, 0, 0, [-9.9, -8.1, 9.42, 9.58, 6.3, PEDRA, 6.14, PEDRA]],
	[1, 0, 0, 0, [8.1, 9.9, 9.42, 9.58, 6.3, PEDRA, 6.14, PEDRA]],
	[4, 6.0, 0, 0, [-9.9, -8.1, -9.58, -9.42, 6.3, PEDRA, 6.14, PEDRA]],
]

const AIGUA := [[-70, 70, 9.95, 90, 0.18, "mar"], [-70, 70, -90, -9.95, 0.18, "mar"]]

const PECES := [
	["VLC_PlataformaBidons", 3, 0, 3, 0],
	["VLC_PasseraPenjada", -3, 0.08, 3, 0],
	["VLC_PlataformaBidons", -9, 0, 3, 90],
	["VLC_MercatFlotant", 9, 0, 3, 90],
	["VLC_MercatFlotant", 3, 0, -3, 0],
	["VLC_PlataformaBidons", -3, 0, -3, 180],
	["VLC_HortFlotant", 9, 0, -3, 0],
	["VLC_TroncEncallat", -9, 0.05, -3, 20],
	["VLC_Canyis", -13.4, 0.08, -7.9, 0],
	["VLC_Canyis", 13.2, 0.08, 7.9, 180],
	["SCO_Cambio", 0, 0.6, -8.2, 0],
	["SCO_Bascula", 3.0, 0.6, -8.2, 0],
	["SCO_Farol", -4.2, 0.6, -8.3, 0],
	["SCO_Bandera", 4.5, 0.6, -8.4, 0],
	["RV_WineBarrelTap", -10.2, 0.6, 2.2, 90],
	["RV_GrainSacks", -8.2, 0.6, 4.0, 20],
	["RV_CrateStraw", -4.0, 0.6, -3.8, 10],
	["RV_ChickpeaSack", -2.2, 0.6, -4.0, 0],
	["RV_MailSack", -2.0, 0.6, -2.2, 40],
	["RV_HarborScale", 4.2, 0.6, 3.6, -90],
	["RV_ChandelierIronCandles", 3, 9.4, 3, 0],
	["RV_ChandelierIronCandles", -9, 9.4, 3, 0],
	["RV_ChandelierIronCandles", -3, 9.4, -3, 0],
	["VLC_CasaBlava", 3, 0, 32, 180, {"fons": true}],
	["VLC_CasaVerda", -7, 0, 33, 180, {"fons": true}],
	["VLC_CasaCantonada", 13, 0, 33, 180, {"fons": true}],
]

const TIRES := [
	["VLC_SalaLlotja", -12, 0, -6, 0, 5, [6, 0, 0], {"clavada": true}],
	["VLC_SalaLlotja", -12, 0, 0, 0, 5, [6, 0, 0], {"clavada": true}],
	["VLC_SalaLlotja", -12, 0, 6, 0, 5, [6, 0, 0], {"clavada": true}],
]

## Parades, passera, estrada del canvi i racons d'aigua.
const PASSOS := [[3, 0.6, 3], [-9, 0.6, 3], [-3, 0.6, -3], [0, 0.6, -7.4], [12, 0, -3], [-12, 0, 3]]

const LLUMS := [
	[3, 7.9, 3, 10.0, 1.6, COLOR_LLUM], [-9, 7.9, 3, 10.0, 1.6, COLOR_LLUM], [-3, 7.9, -3, 10.0, 1.6, COLOR_LLUM],
]

const FONS := {}

const VISTES := {
	"1_arribada": [3, 2.2, 6.5, 3, 3.0, 0],
	"2_nau": [-13.8, 2.2, 3.0, 8, 4.2, -1],
	"3_estrada": [3.0, 2.3, 1.0, 0, 2.6, -8.4],
	"4_voltes": [3.0, 2.0, 5.0, -6, 9.0, -5],
	"5_finestres": [0.0, 2.2, -7.8, 4, 4.0, 9],
	"6_parades": [13.6, 2.0, -7.6, 3, 1.6, 2],
}
