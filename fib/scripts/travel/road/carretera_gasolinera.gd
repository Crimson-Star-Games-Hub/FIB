extends RefCounted
## **Gasolinera del Pou**: tres homes que van trobar un dipòsit ple i cobren per litre. No barren el pas. Se'ls
## pot comprar, arreglar la bomba a canvi de combustible, buidar-los el dipòsit d'amagat o treure'ls d'allà.

const RECTA := true
const LIMITS := [39.0, -72.0, 72.0]
const ESPLANADA := [4.2, 40.0, -24.0, 24.0]
const OBERT := true
const PERMIS := "carretera_permis"

const PASSOS := [[0.0, 0.0, -66.0], [15.0, 0.0, 0.0], [30.0, 0.0, -11.0], [36.4, 0.0, 4.0], [28.0, 0.0, 12.0]]

const TERRES := [
	[4.4, 36.0, -16.0, 16.0, 0.03, "MAT_KcConcreteStained", -0.2, "MAT_KcConcretePale"],
	[14.1, 16.0, -5.6, 5.6, 0.13, "MAT_KcConcretePale", 0.0, "MAT_KcConcretePale"],
]

const PECES := [
	["RB_service_canopy", 15.0, 0.03, 0.0, 90, {"pas": true}],
	["RB_service_shop", 29.4, 0.03, 0.0, -90],
	["RB_pump_sixties", 15.05, 0.10, -3.4, -90],
	["RB_pump_sixties", 15.05, 0.10, 3.4, -90],
	["RB_price_totem", 6.6, 0.0, 17.6, 90],
	# On s'estan: foc, taula i sacs de sorra.
	["RV_BarrelFire", 20.6, 0.03, -5.4, 0],
	["RV_FormicaTable", 21.0, 0.03, 6.0, 12],
	["RV_TubeChairWorn", 19.9, 0.03, 6.6, 110],
	["RV_CrateSeats", 21.8, 0.03, -7.2, 40],
	["RV_SandbagWall", 8.4, 0.03, 9.6, -78],
	["RV_SandbagWall", 8.2, 0.03, -10.2, -104],
	["RV_BarricadeTyres", 7.8, 0.0, -14.2, 80],
	["RV_OilDispenser", 23.6, 0.03, 3.4, -90],
	["RV_TyreStack", 23.6, 0.03, -3.6, 0],
	["RV_SleepingBag", 22.6, 0.03, 10.6, 60, {"pas": true}],
	# Darrere, el dipòsit.
	["RV_StorageTankLadder", 30.4, 0.03, -13.4, 0],
	["RV_DrumCluster", 34.2, 0.03, -8.6, 200],
	["RV_PortableGenerator", 27.2, 0.03, -10.4, 20],
	["RV_FenceTin", 24.6, 0.0, -17.4, 0],
	["RV_FenceTin", 27.6, 0.0, -17.5, 0],
	["RV_FenceTin", 30.6, 0.0, -17.4, 0],
	# El que han desballestat.
	["RV_CarStripped", 30.0, 0.03, 12.6, 100],
	["RV_CarOverturned", 35.0, 0.0, 17.6, 30],
	["KC_CamionCaja", 12.0, 0.0, 20.0, 82],
	["RV_CrackWeeds", 10.6, 0.03, 5.0, 30, {"pas": true}],
	["RV_CrackWeeds", 18.4, 0.03, -12.2, 100, {"pas": true}],
]
## Pilars de la marquesina, que el model no porta: [x, y, z, ample, alt, fons].
const SOLIDS := [
	[8.5, 2.6, -8.0, 0.6, 5.2, 0.6], [21.5, 2.6, -8.0, 0.6, 5.2, 0.6],
	[8.5, 2.6, 8.0, 0.6, 5.2, 0.6], [21.5, 2.6, 8.0, 0.6, 5.2, 0.6],
]
const TAQUES := [["oil_stain", 12.0, -3.0, 2.4, 2.0, 10.0], ["oil_stain", 18.2, 3.6, 1.9, 2.4, 70.0], ["oil_stain", 29.0, 9.6, 2.0, 1.6, 30.0]]
const LLUMS := [[15.0, 4.6, 0.0, 14.0, 1.6, Color(1.0, 0.78, 0.50)]]

const BOTI := [
	["RV_JerrycanFuel", 28.6, 0.03, -12.4, 30, "combustible", 1, 1, "amo"],
	["RV_JerrycanFuel", 32.4, 0.03, -12.0, -20, "combustible", 1, 1, "amo"],
	["", 34.2, 0.03, -8.6, 200, "combustible", 1, 1, "amo"],
	["RV_AmmoBoxOpen", 21.9, 0.03, 8.0, 20, "ammo", 1, 2, "amo"],
	["RV_ToolTrolley", 27.4, 0.03, 9.4, 70, "general", 2, 3],
]

const GENT := [
	{"nom": "En Benigno", "pos": [18.4, -0.6], "gir": 90.0, "arma": "escopeta_rovell", "vida": 140.0, "mal": 11.0,
		"model": "raso_rancher", "dialeg": "carretera_benigno"},
	{"nom": "Home del Pou", "pos": [9.6, 8.2], "gir": 90.0, "arma": "pistola_plom", "vida": 90.0, "mal": 8.0,
		"aspecte": 7301, "dialeg": "carretera_pou"},
	{"nom": "Home del Pou", "pos": [19.4, -5.2], "gir": -100.0, "arma": "pistola_casolana", "vida": 85.0, "mal": 7.0,
		"aspecte": 7302, "dialeg": "carretera_pou"},
]

const ENEMICS := []
