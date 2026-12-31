extends RefCounted
## **Escorta de la caravana**: la carretera està tallada amb pneumàtics i han deixat arribar el camió fins al
## mig. S'ha d'aguantar fins que no en quedi cap; si el camió crema, la resta del camí es fa a peu.

const ARRIBADA := [3.6, 0.15, 21.0, 0.0]
## El camió que es defensa: [x, z, gir, vida].
const CAMIO := [0.0, 14.0, 180.0, 380.0]
const PASSOS := [[0.0, 0.0, -20.0], [-8.0, 0.0, 4.0], [9.0, 0.0, 4.0]]

const PECES := [
	["RV_BarricadeTyres", -1.7, 0.0, -9.6, 4],
	["RV_BarricadeTyres", 1.9, 0.0, -9.2, -6],
	["RV_NailTrap", 0.4, 0.0, -5.4, 10, {"pas": true}],
	["RV_CarBurnt", 6.4, -0.05, -12.0, 78],
	["RV_RockBig", -7.8, -0.05, 10.6, 30],
	["RV_JerseyBarrier", 5.2, 0.0, 6.4, 4],
	["RV_JerseyBarrier", -4.6, 0.0, 5.2, -10],
	["RV_SandbagWall", -8.8, -0.08, -14.6, 168],
]

const BOTI := [["RV_AmmoBoxOpen", -9.6, 0.0, -16.6, 20, "ammo", 1, 2]]

## Els dos guardes de la caravana.
const ALIATS := [
	{"nom": "Guarda de la caravana", "pos": [-3.0, 8.4], "arma": "pistola_plom", "vida": 130.0, "mal": 8.0, "aspecte": 7201},
	{"nom": "Guarda de la caravana", "pos": [3.4, 9.4], "arma": "escopeta_rovell", "vida": 130.0, "mal": 8.0, "aspecte": 7202},
]

const ENEMICS := [
	{"tipus": "bandit", "nom": "Assaltant", "ruta": [[-8.6, -17.4]], "gir": 180.0, "batalla": true,
		"arma": "pistola_casolana", "vida": 60.0, "mal": 6.0, "aspecte": 7111},
	{"tipus": "bandit", "nom": "Assaltant", "ruta": [[5.4, -15.4]], "gir": 180.0, "batalla": true,
		"arma": "pistola_plom", "vida": 60.0, "mal": 6.0, "aspecte": 7112},
	{"tipus": "bandit", "nom": "Assaltant", "ruta": [[0.2, -24.0]], "gir": 180.0, "batalla": true,
		"arma": "escopeta_rovell", "vida": 75.0, "mal": 8.0, "aspecte": 7113},
	{"tipus": "bandit", "nom": "Assaltant", "ruta": [[13.6, -10.0]], "gir": 150.0, "batalla": true,
		"arma": "barra_ferro", "vida": 70.0, "mal": 9.0, "aspecte": 7114},
	{"tipus": "bandit", "nom": "Assaltant", "ruta": [[-13.0, -12.0]], "gir": -150.0, "batalla": true,
		"arma": "ganivet", "vida": 65.0, "mal": 8.0, "aspecte": 7115},
]
