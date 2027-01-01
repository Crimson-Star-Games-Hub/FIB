extends RefCounted
## **Gossos al voral**: un camió de mudances bolcat fa anys i una canilla que s'hi ha fet el cau. Rere el mur
## de l'esquerra es pot passar sense que et sentin.

const PASSOS := [[0.0, 0.0, -66.0], [-18.0, 0.0, -8.0], [6.6, 0.0, -13.4]]

const PECES := [
	["RV_TruckBox", 3.5, 0.0, -9.0, 152],
	["RV_CarOverturned", -2.0, 0.0, -10.4, 24],
	["RV_CarStripped", -9.6, -0.1, -4.0, 96],
	["RV_SuitcaseOpen", 5.2, 0.0, -4.4, 40, {"pas": true}],
	["RV_SuitcaseCardboard", 0.4, 0.0, -5.0, -25, {"pas": true}],
	["RV_BoneHeap", 10.6, -0.06, -14.8, 10, {"pas": true}],
	["RV_BoneHeap", 1.2, 0.0, -14.6, 130, {"pas": true}],
	["RV_BodyBag", 4.9, -0.02, -15.8, 65, {"pas": true}],
	["RV_AsphaltRubble", -1.0, 0.0, -3.0, 90, {"pas": true}],
]

const BOTI := [
	["", 4.8, 0.0, -11.5, 152, "general", 2, 4],
	["RV_SuitcaseLeather", 10.9, 0.0, -9.6, -40, "medicine", 1, 2],
]

const ENEMICS := [
	{"tipus": "gos", "ruta": [[0.6, -15.4], [1.6, -20.0], [-1.0, -17.0]], "vista": 15.0},
	{"tipus": "gos", "ruta": [[9.0, -16.6], [12.4, -11.4]], "vista": 14.0},
	{"tipus": "gos", "ruta": [[-4.6, -22.6], [0.6, -26.0]], "vista": 14.0},
	{"tipus": "gos", "rabios": true, "ruta": [[6.0, -21.4], [9.6, -24.0]], "vista": 17.0},
]
