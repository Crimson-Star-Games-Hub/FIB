extends RefCounted
## **Comboi caigut**: un comboi de la Confederació que no va arribar enlloc. La gent que hi anava ja no hi és;
## les sentinelles que el protegien, sí.

const PASSOS := [[0.0, 0.0, -66.0], [-18.0, 0.0, -8.0], [4.6, 0.0, -9.0]]

const PECES := [
	["CDE_CamioBlindat", 0.8, 0.0, -16.0, 206],
	["CDE_RemolcNuclis", -3.4, 0.0, -5.0, 156],
	["CDE_PatrullaSisRodes", 9.4, -0.1, -22.0, 250],
	["RV_Crater", 5.0, -0.12, -2.6, 0, {"pas": true}],
	["KC_MilCaixes", 7.4, -0.05, -8.2, 62],
	["KC_MilCaixes", 5.0, -0.02, -11.8, 12],
	["RV_BodyBag", 7.8, -0.02, -13.2, 74, {"pas": true}],
	["RV_BodyBag", 9.0, -0.04, -13.7, 80, {"pas": true}],
	["RV_DrumCluster", -7.6, -0.05, -12.4, 30],
	["RV_AsphaltRubble", 2.6, 0.0, 0.8, 20, {"pas": true}],
]

const BOTI := [
	["", 7.4, 0.0, -8.2, 62, "ammo", 3, 4],
	["", 5.0, 0.0, -11.8, 12, "armory", 2, 3],
	["RV_TravelTrunk", 9.8, 0.0, -10.2, -20, "medicine", 2, 3],
]

const ENEMICS := [
	{"tipus": "sentinella", "ruta": [[3.0, -7.4], [-0.6, 3.4], [-6.4, -2.0]], "vista": 15.0},
	{"tipus": "sentinella", "ruta": [[5.4, -17.4], [4.8, -27.0], [-3.0, -26.0]], "vista": 15.0},
]
