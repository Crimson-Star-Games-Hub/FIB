extends RefCounted
## El que comparteixen totes les escenes de carretera: un tros de 140 m entre turons, amb el que hi ha quedat
## d'un segle i mig d'abandonament. Les coordenades són les de `RoadTerrain`; el format, el de
## `maqueta_world.gd` i `road_world.gd`. Cada escena nova és una taula `carretera_<id>.gd` amb el que hi afegeix.

const LIMITS := [31.0, -72.0, 72.0]
const HORA := 17.0
## Punt A: al sud, mirant al nord. Al costat hi ha el cotxe (`COTXE`).
const ARRIBADA := [-1.6, 0.15, 60.0, 0.0]
## On s'atura el cotxe del jugador: [x, z, gir].
const COTXE := [1.7, 62.5, 0.0]
## Caps de l'escena, on se surt a peu: z del sud i del nord.
const CAPS := [68.0, -68.0]
const FONS := {"terra": "MAT_KcEarth", "forat": [-89.0, 89.0, -140.0, 140.0],
	"serra": {"gir": 180.0, "baix": 34.0, "alt": 70.0, "radi": 260.0, "arc": 3.1}}
const VISTES := {
	"sud": [1.0, 1.7, 66.0, 0.0, 1.2, 20.0], "nord": [-1.0, 1.7, -64.0, 0.0, 1.2, -10.0],
	"dalt": [30.0, 26.0, 34.0, 0.0, 0.0, -8.0], "voral": [-14.0, 1.7, 24.0, 4.0, 1.0, -16.0],
}

const PECES := [
	["RV_SignCurve", 5.4, -0.05, 44.0, 0],
	["RV_SignSpeed40Bent", -5.6, -0.05, -38.0, 180],
	["RV_PoleTransformer", 13.5, -0.15, 52.0, 90],
	["RV_PoleTransformer", 14.5, -0.15, -52.0, 90],
	["RV_CarBurnt", -8.6, -0.05, 41.0, 24],
	["RV_AsphaltRubble", 2.9, 0.0, 27.0, 40, {"pas": true}],
	["RV_AsphaltRubble", -2.6, 0.0, -47.0, 200, {"pas": true}],
]
const TIRES := [
	["KC_Guardarrail", -5.1, 0.0, 56.0, 90, 4, [0, 0, -4.1]],
	["KC_Guardarrail", 5.1, 0.0, -36.0, -90, 5, [0, 0, -4.1]],
	["KC_MuroPiedraSeca", -15.2, -0.15, 22.0, 90, 4, [0, 0, -4.1]],
	["KC_MuroPiedraSeca", -15.0, -0.15, -2.0, 90, 5, [0, 0, -4.1]],
	["KC_MuroPiedraSeca", 19.0, -0.15, 8.0, 90, 5, [0, 0, -4.1]],
]
const NATURA := [
	["RV_OliveTreeOld", 1.7, 18.0, 60.0, 0.9, 1.25, "tronc", 150.0],
	["RV_CarobTree", 1.3, 20.0, 60.0, 0.9, 1.3, "tronc", 150.0],
	["RV_DeadOrchardTree", 0.9, 11.0, 50.0, 0.8, 1.15, "tronc", 130.0],
	["RV_CypressSlim", 0.5, 24.0, 58.0, 0.9, 1.3, "tronc", 170.0],
	["RV_RockBig", 2.0, 9.5, 60.0, 0.7, 1.6, "bloc", 110.0],
	["RV_RockSlabs", 1.2, 9.0, 55.0, 0.8, 1.5, "", 80.0],
	["RV_RocksSmall", 7.0, 6.0, 40.0, 0.7, 1.5, "", 34.0],
	["RV_Agave", 1.8, 9.0, 45.0, 0.8, 1.2, "", 70.0],
	["RV_AgaveBloom", 0.5, 10.0, 45.0, 0.9, 1.2, "", 110.0],
	["RV_Esparto", 9.0, 7.6, 46.0, 0.6, 1.15, "", 60.0],
	["RV_ThistlesDry", 4.0, 5.4, 26.0, 0.7, 1.1, "", 34.0],
]
