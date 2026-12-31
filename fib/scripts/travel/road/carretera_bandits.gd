extends RefCounted
## **Carretera tallada**: un cotxe amb planxes travessat a l'asfalt i quatre bandolers que en viuen. El
## campament és a la dreta; per l'esquerra, rere el mur de pedra seca, s'hi pot passar ajupit.

const PASSOS := [[0.0, 0.0, -66.0], [-18.0, 0.0, -8.0], [11.5, 0.0, -17.0], [0.0, 0.0, -20.0]]

const PECES := [
	["RV_CarBarrier", 0.6, 0.0, -12.0, 4],
	["RV_ChevalDeFrise", -3.1, 0.0, -11.2, 12],
	["RV_JerseyBarrier", 4.5, 0.0, -10.6, -8],
	["RV_BarricadeTyres", 7.7, -0.05, -10.4, 6],
	["RV_NailTrap", -1.4, 0.0, -5.4, 20, {"pas": true}],
	["RV_NailTrap", 1.7, 0.0, -4.2, -14, {"pas": true}],
	["RV_SandbagWall", 5.0, 0.0, -15.6, 160],
	["RV_TripodCampfire", 11.6, -0.05, -18.6, 20],
	["RV_CarStripped", 13.0, -0.1, -8.6, 70],
	["RV_SleepingBag", 14.6, -0.02, -19.6, 60, {"pas": true}],
	["RV_SleepingBag", 9.4, -0.02, -21.8, -20, {"pas": true}],
	["RV_CrateSeats", 12.0, -0.05, -14.4, 30],
	["KC_MilCaixes", 16.4, -0.08, -15.6, -78],
	["RV_SignDangerBent", -5.5, -0.05, 8.0, 0],
]
const FOCS := [[11.6, 0.05, -18.6, 0.8]]

## Botí: [x, y, z, gir, peça o "", taula, mínim i màxim de coses].
const BOTI := [
	["RV_AmmoBoxOpen", 14.9, 0.0, -13.9, 30, "ammo", 2, 3],
	["", 16.4, 0.0, -15.6, -78, "general", 2, 3],
	["RV_JerrycanFuel", 10.6, 0.0, -11.2, 15, "combustible", 1, 1],
]

const ENEMICS := [
	{"tipus": "bandit", "nom": "Bandoler", "ruta": [[2.4, -14.6]], "gir": 180.0,
		"arma": "escopeta_rovell", "vida": 80.0, "mal": 9.0, "aspecte": 7101},
	{"tipus": "bandit", "nom": "Bandolera", "ruta": [[9.9, -17.6]], "gir": 150.0,
		"arma": "pistola_casolana", "vida": 65.0, "mal": 6.0, "aspecte": 7102},
	{"tipus": "bandit", "nom": "Bandoler", "ruta": [[13.6, -20.2]], "gir": -30.0,
		"arma": "barra_ferro", "vida": 75.0, "mal": 10.0, "aspecte": 7103},
	{"tipus": "bandit", "nom": "Cap de la colla", "ruta": [[-3.2, -24.0]], "gir": 90.0,
		"arma": "pistola_plom", "vida": 95.0, "mal": 8.0, "aspecte": 7104},
]
