extends RefCounted
## **Ós a la carretera**: un ramader hi va deixar el remolc i una vaca; l'ós se la menja al mig de l'asfalt.
## Mira cap al sud i és cec de l'ull esquerre: arran del mur de llevant, ajupit, s'hi pot passar.

const PASSOS := [[0.0, 0.0, -66.0], [12.4, 0.0, -8.0], [-7.0, 0.0, -6.0]]

const PECES := [
	["KC_CamionCaja", -3.2, 0.0, -22.0, 172],
	["KC_CarroMadera", 6.6, -0.03, -17.6, 60],
	["RV_CarStripped", 9.6, -0.1, 9.0, 104],
	["RV_RockBig", 8.2, -0.05, -1.4, 30],
	["RV_RockBig", 9.0, -0.05, -23.6, 110],
	["RV_BoneHeap", -5.4, -0.04, -14.2, 10, {"pas": true}],
	["RV_AsphaltRubble", -1.4, 0.0, 4.6, 90, {"pas": true}],
	["RV_BodyBag", -5.2, -0.02, -19.6, 65, {"pas": true}],
]

const VAQUES := [[0.7, -10.8, 78.0]]
const TAQUES := [["blood_stain", 0.7, -10.0, 3.8, 3.0, 20.0], ["blood_splat", -0.6, -12.6, 1.8, 1.8, 70.0]]

const BOTI := [
	["", -3.2, 0.0, -18.0, 172, "general", 2, 4],
	["RV_TravelTrunk", 6.4, 0.0, -13.6, -30, "medicine", 1, 2],
]

const ENEMICS := [{"tipus": "os", "ruta": [[0.1, -13.1]], "gir": 194.0}]
