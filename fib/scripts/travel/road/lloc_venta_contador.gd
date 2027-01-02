extends RefCounted
## **Venta del Contador**: la casa del port, a mig camí entre Ciudad Caos i Granada. És un lloc del mapa, no un
## esdeveniment del camí, però es munta amb la mateixa mena de taula (`road_world.gd`). La meitat de migdia fa
## generacions que no té teulada. El que hi deixa el setge de l'Alcalde no és aquí: ho posa
## `venta_contador_siege.gd` quan ja ha passat.

const RECTA := true
const HORA := 18.0
const LIMITS := [39.0, -72.0, 72.0]
const ESPLANADA := [4.2, 40.0, -22.0, 37.0]
## Davant de la porta, la terra és pelada de tant passar-hi.
const TREPITJAT := [[13.0, 18.0, -4.0, 6.5]]
const ARRIBADA := [0.0, 0.15, 48.0, 0.0]

## Per on se'n va: la carretera, a banda i banda.
const SORTIDES := [
	["mapa", &"", "", 0.0, 0.0, 69.0, 10.0, 3.0],
	["mapa", &"", "", 0.0, 0.0, -69.0, 10.0, 3.0],
]
const PASSOS := [[0.0, 0.0, 48.0], [0.0, 0.0, -60.0], [14.0, 0.0, 0.0], [22.0, 0.0, 0.0], [14.0, 0.0, 8.0],
	[22.0, 0.0, 7.0], [10.5, 0.0, -14.5], [7.0, 0.0, 14.0], [13.0, 0.0, 18.5], [30.0, 0.0, 0.0]]

const WHITE := {"MAT_KcWall": "MAT_KcWhitewash"}

const TERRES := [
	[18.02, 25.98, -9.98, 9.98, 0.05, "MAT_KcLimestoneDark", -0.2, "MAT_KcConcretePale"],
]

const PECES := [
	# Façana, a ponent, de nord a sud. Tot el que era migdia va caure fa generacions.
	["KC_ModMurFinestra", 18.0, 0.0, -8.0, -90, {"pinta": WHITE}],
	["KC_ModMurFinestra", 18.0, 0.0, -4.0, -90, {"pinta": WHITE}],
	["KC_ModMurPorta", 18.0, 0.0, 0.0, -90, {"pinta": WHITE}],
	["KC_ModMur", 18.0, 0.0, 4.0, -90, {"pinta": WHITE}],
	["KC_ModMurTrencat", 18.0, 0.0, 8.0, -90, {"pinta": WHITE}],
	# Darrere, a llevant.
	["KC_ModMur", 26.0, 0.0, -8.0, 90, {"pinta": WHITE}],
	["KC_ModMurFinestra", 26.0, 0.0, -4.0, 90, {"pinta": WHITE}],
	["KC_ModMurPorta", 26.0, 0.0, 0.0, 90, {"pinta": WHITE}],
	["KC_ModMurFinestra", 26.0, 0.0, 4.0, 90, {"pinta": WHITE}],
	["KC_ModMur", 26.0, 0.0, 8.0, 90, {"pinta": WHITE}],
	# Costats.
	["KC_ModMur", 20.0, 0.0, -10.0, 180, {"pinta": WHITE}], ["KC_ModMur", 24.0, 0.0, -10.0, 180, {"pinta": WHITE}],
	["KC_ModMur", 20.0, 0.0, 10.0, 0, {"pinta": WHITE}], ["KC_ModMurFinestra", 24.0, 0.0, 10.0, 0, {"pinta": WHITE}],
	["KC_ModPilar", 18.0, 0.0, 10.0, 0], ["KC_ModPilar", 26.0, 0.0, 10.0, 90],
	["KC_ModPilar", 26.0, 0.0, -10.0, 180], ["KC_ModPilar", 18.0, 0.0, -10.0, -90],
	["KC_ModTester", 22.0, 3.2, -10.0, 180, {"pinta": WHITE}], ["KC_ModTester", 22.0, 3.2, 10.0, 0, {"pinta": WHITE}],
	# Sala: barra, llar i taules.
	["RV_BarCounterTaps", 21.2, 0.05, -7.6, 180], ["RV_BarCounter", 23.2, 0.05, -7.6, 180],
	["RV_PantryShelf", 21.2, 0.05, -9.45, 0], ["RV_WineBarrelTap", 23.6, 0.05, -9.0, 0],
	["RV_CoalRangeEnamel", 25.2, 0.05, -4.0, -90],
	["RV_DominoTable", 20.0, 0.05, -4.2, 20], ["RV_BentwoodChair", 19.1, 0.05, -4.5, 70],
	["RV_BentwoodChair", 20.9, 0.05, -3.9, -110],
	# Era: pou, abeurador i carro.
	["KC_PozoHierro", 10.5, 0.0, -10.5, 0],
	["RV_StoneTrough", 15.6, 0.0, -16.6, 0],
	["RV_DonkeyCart", 21.5, 0.0, -14.6, 82],
	["RV_BarrelStack", 16.9, 0.0, -11.4, 90],
	["RV_HallBench", 17.35, 0.0, -2.6, -90],
	["RV_PotGeranium", 17.5, 0.0, 1.5, 0],
	["RV_WallLanternArm", 17.98, 2.45, 3.3, -90, {"pas": true}],
	["RV_CypressSlim", 29.5, 0.0, -12.5, 0], ["RV_CypressSlim", 31.5, 0.0, -11.0, 70],
	["RV_CrackWeeds", 15.8, 0.0, 10.4, 30, {"pas": true}], ["RV_ThistlesDry", 28.3, 0.0, 9.4, 80, {"pas": true}],
]

const TIRES := [
	# Teulada: dos vessants al nord; a migdia només queda el de ponent fins a la porta.
	["KC_ModTeulada", 18.0, 3.2, -8.0, -90, 3, [0, 0, 4]],
	["KC_ModTeulada", 26.0, 3.2, -8.0, 90, 3, [0, 0, 4]],
	["KC_ModCarener", 22.0, 4.7, -8.0, 90, 3, [0, 0, 4]],
	# Corral del darrere.
	["RV_GardenWallWorn", 34.0, 0.0, -9.0, 90, 10, [0, 0, 2]],
	["RV_GardenWall", 27.3, 0.0, -10.2, 180, 4, [2, 0, 0]],
]

## Lletres pintades a la calç: [text, x, y, z, gir, alçada de la lletra en metres].
const PINTATS := [["VENTA DEL CONTADOR", 17.985, 2.66, -2.9, -90, 0.34]]

const LLUMS := [
	[22.0, 2.6, -6.0, 9.0, 1.3, Color(1.0, 0.72, 0.44)], [24.6, 1.2, -4.0, 5.0, 1.0, Color(1.0, 0.50, 0.22)],
	[16.6, 2.35, 3.4, 8.0, 3.4, Color(1.0, 0.72, 0.44)],
]
const VISTES := {
	"arribada": [0.0, 1.7, 48.0, 14.0, 2.0, 0.0], "pati": [6.0, 1.7, 8.0, 18.0, 1.6, 0.0],
	"dins": [24.5, 1.7, 3.0, 20.0, 1.2, -6.0], "dalt": [-10.0, 20.0, 26.0, 20.0, 0.0, 0.0],
}
