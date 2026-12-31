extends RefCounted
## **Supermercat**: un «Alimentación 24 horas» a peu de carretera. L'Amparo i en Nando hi viuen des de fa
## anys; al magatzem, amb la paret del darrere esfondrada, s'hi ha ficat una canilla. No hi ha res que
## barri el pas: es pot parlar, comerciar, treure'n els gossos, robar o seguir de llarg.

const RECTA := true
const LIMITS := [39.0, -72.0, 72.0]
const ESPLANADA := [4.2, 40.0, -20.0, 20.0]
## Que hi hagi enemics no impedeix de seguir el viatge.
const OBERT := true
const NET := "LA CANILLA DEL MAGATZEM ÉS MORTA"
## S'encén quan no queda cap gos, i quan l'Amparo deixa agafar les coses de la botiga.
const FLAG_NET := "carretera_gossos_morts"
const PERMIS := "carretera_permis"

const PASSOS := [[0.0, 0.0, -66.0], [20.0, 0.0, 3.2], [35.6, 0.0, -9.0], [24.0, 0.0, -7.6], [30.0, 0.0, 5.4]]

const WHITE := {"MAT_KcWall": "MAT_KcWhitewash"}

const TERRES := [
	[4.4, 15.98, -18.0, 18.0, 0.03, "MAT_KcConcreteStained", -0.2, "MAT_KcConcretePale"],
	[16.02, 31.98, -11.98, 11.98, 0.05, "MAT_KcTileCream", -0.2, "MAT_KcConcretePale"],
]

const PECES := [
	# Façana, a ponent.
	["KC_ModPersiana", 16.0, 0.0, -10.0, -90, {"pinta": WHITE}],
	["KC_ModMur", 16.0, 0.0, -6.0, -90, {"pinta": WHITE}],
	["KC_ModMurFinestra", 16.0, 0.0, -2.0, -90, {"pinta": WHITE}],
	["KC_ModMurBotiga", 16.0, 0.0, 2.0, -90, {"pinta": WHITE}],
	["KC_ModMurFinestra", 16.0, 0.0, 6.0, -90, {"pinta": WHITE}],
	["KC_ModPersiana", 16.0, 0.0, 10.0, -90, {"pinta": WHITE}],
	# Darrere: el magatzem és obert al camp.
	["KC_ModMurTrencat", 32.0, 0.0, -6.0, 90, {"pinta": WHITE}],
	["KC_ModPilar", 16.0, 0.0, 12.0, 0], ["KC_ModPilar", 32.0, 0.0, 12.0, 90],
	["KC_ModPilar", 32.0, 0.0, -12.0, 180], ["KC_ModPilar", 16.0, 0.0, -12.0, -90],
	# Paret entre la botiga i el magatzem, amb la persiana baixada.
	["KC_ModMur", 18.0, 0.0, -4.0, 0], ["KC_ModPersiana", 22.0, 0.0, -4.0, 0],
	["KC_ModMur", 26.0, 0.0, -4.0, 0], ["KC_ModMur", 30.0, 0.0, -4.0, 0],
	# Botiga.
	["RV_ShopCounterGlass", 19.2, 0.05, 7.4, 180],
	["RV_ShoppingBaskets", 17.0, 0.05, 0.0, 90],
	["RV_BakeryRack", 17.2, 0.05, -2.6, 90],
	["RV_ButcherCase", 27.4, 0.05, -3.0, 0],
	["RV_DrinksFridge", 31.2, 0.05, 0.0, -90],
	["RV_DrinksChest", 31.2, 0.05, 1.6, -90],
	["RV_ShopShelvesEmpty", 31.4, 0.05, 3.8, -90],
	["RV_ShoppingCartTipped", 24.0, 0.05, 4.9, 30],
	# Racó on viuen.
	["RV_BedWroughtIron", 30.4, 0.05, 10.2, 0],
	["RV_CotFolding", 27.4, 0.05, 10.8, 90],
	["RV_FoldingScreen", 25.2, 0.05, 9.4, 90],
	["RV_StoveIronPot", 23.4, 0.05, 11.2, 180],
	["RV_ChairPainted", 23.2, 0.05, 9.4, 160],
	["RV_ClothesHorse", 28.2, 0.05, 7.2, 10],
	# Magatzem.
	["RV_IndustrialShelfLoaded", 19.0, 0.05, -11.3, 0],
	["RV_IndustrialShelfLoaded", 21.5, 0.05, -11.3, 0],
	["RV_GrainSacks", 25.0, 0.05, -10.9, 10],
	["RV_BottleCrates", 17.3, 0.05, -5.6, 90],
	["RV_PalletJack", 22.4, 0.05, -5.6, 74],
	["RV_BoneHeap", 28.0, 0.05, -9.4, 40, {"pas": true}],
	["RV_BoneHeap", 34.0, 0.0, -6.0, 200, {"pas": true}],
	# Aparcament.
	["RV_ShoppingCart", 13.6, 0.03, 5.6, 100],
	["RV_CarStripped", 9.0, 0.03, -8.6, 92],
	["RV_CarBurnt", 9.4, 0.03, 11.6, 86],
	["RV_ConcreteLampPost60s", 6.2, 0.03, 1.4, 90],
	["RV_CrackWeeds", 11.6, 0.03, 2.0, 30, {"pas": true}],
	["RV_CrackWeeds", 8.0, 0.03, -2.4, 120, {"pas": true}],
	["RV_WasteBinFull", 15.3, 0.03, 7.4, 0],
]

const TIRES := [
	["KC_ModMur", 18.0, 0.0, -12.0, 180, 4, [4, 0, 0], {"pinta": WHITE}],
	["KC_ModMur", 18.0, 0.0, 12.0, 0, 4, [4, 0, 0], {"pinta": WHITE}],
	["KC_ModMur", 32.0, 0.0, -2.0, 90, 4, [0, 0, 4], {"pinta": WHITE}],
	["KC_ModForjat", 16.0, 3.2, -10.0, -90, 6, [0, 0, 4]],
	["KC_ModForjat", 20.0, 3.2, -10.0, -90, 6, [0, 0, 4]],
	["KC_ModForjat", 24.0, 3.2, -10.0, -90, 6, [0, 0, 4]],
	["KC_ModForjat", 28.0, 3.2, -6.0, -90, 5, [0, 0, 4]],
	["KC_ModAmpit", 16.0, 3.2, -10.0, -90, 6, [0, 0, 4], {"pinta": WHITE}],
	["KC_ModAmpit", 32.0, 3.2, -2.0, 90, 4, [0, 0, 4], {"pinta": WHITE}],
	["KC_ModAmpit", 18.0, 3.2, -12.0, 180, 3, [4, 0, 0], {"pinta": WHITE}],
	["KC_ModAmpit", 18.0, 3.2, 12.0, 0, 4, [4, 0, 0], {"pinta": WHITE}],
	# Prestatges de la botiga: buits, menys els de davant del taulell.
	["RV_GondolaEmpty", 21.6, 0.05, -1.0, 0, 4, [1.24, 0, 0]],
	["RV_GondolaEmpty", 21.6, 0.05, 1.4, 0, 2, [1.24, 0, 0]],
	["RV_GondolaFull", 24.1, 0.05, 1.4, 0, 2, [1.24, 0, 0]],
]

## Rètol de l'ampit: [text de `CaosSigns`, x, y, z, gir, ample].
const RETOLS := [["ALIMENTACIÓN 24 HORAS", 15.80, 4.12, 2.0, -90, 7.6]]

const LLUMS := [
	[20.0, 2.5, 6.0, 9.0, 1.3, Color(1.0, 0.74, 0.46)], [28.0, 2.3, 9.0, 8.0, 1.5, Color(1.0, 0.66, 0.38)],
	[26.0, 2.6, 0.0, 9.0, 0.7, Color(0.92, 0.88, 0.76)], [23.0, 2.6, -8.0, 9.0, 0.5, Color(0.80, 0.86, 0.90)],
]

## [peça, x, y, z, gir, botí, mínim, màxim, "amo"]: amb amo, agafar-ho sense permís és robar.
const BOTI := [
	["", 24.7, 0.05, 1.4, 0, "food", 2, 3, "amo"],
	["RV_CashRegister", 19.5, 1.0, 7.4, 180, "safe", 1, 2, "amo"],
	["", 19.0, 0.05, -11.3, 0, "food", 3, 4],
	["", 21.5, 0.05, -11.3, 0, "general", 2, 3],
	["RV_CrateStraw", 30.2, 0.05, -5.0, 14, "medicine", 1, 2],
]

const GENT := [
	{"nom": "Amparo", "pos": [19.2, 8.6], "gir": 0.0, "arma": "escopeta_rovell", "vida": 120.0, "mal": 11.0,
		"model": "casco_vecina", "dialeg": "carretera_amparo"},
	{"nom": "Nando", "pos": [22.2, 10.4], "gir": 40.0, "arma": "ganivet", "vida": 90.0, "mal": 7.0,
		"aspecte": 7411, "dialeg": "carretera_nando"},
]

const ENEMICS := [
	{"tipus": "gos", "ruta": [[24.0, -7.6], [29.0, -7.8]], "vista": 12.0},
	{"tipus": "gos", "rabios": true, "ruta": [[19.0, -8.6], [25.4, -8.8]], "vista": 13.0},
	{"tipus": "gos", "ruta": [[35.6, -9.0], [36.0, 2.0]], "vista": 14.0},
]
