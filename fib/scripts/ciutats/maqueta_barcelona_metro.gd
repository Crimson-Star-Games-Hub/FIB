extends RefCounted
## Maqueta de **Barcelona**: el metro, tres estacions unides per la via. Els trens no funcionen: s'hi va caminant.
## Taula per a `maqueta_world.gd`; l'escena hereta de `maqueta_interior.tscn`.
##
## X cap a l'est, Z cap al sud. La solera és a 0,2 m i les andanes, a 1,1.
##   x -31..15, z 0       Arc de Triomf (sortida a l'Eixample pel nord) i un túnel ensorrat a ponent.
##   x 15..55, z 0..40    túnel amb cambra de manteniment, corba i un cotxe encallat.
##   x 55, z 40..70       Santa Maria (sortida a la Ciutat Vella per llevant).
##   x 55..15, z 70..110  túnel esfondrat amb galeria de servei, i corba.
##   x 15..-31, z 110     Colom (sortida al Port pel sud) i un altre túnel ensorrat.
## Les corbes són `BCN_TunelCorba` en cercle: 24 m de radi, sis peces per quart de volta.

const INTERIOR := true
const HORA := 19.0
const SOL := [60.0, 0.0, 0.0]
const ARRIBADA := [0.0, 3.8, -14.0, 180.0]
const LIMITS := [74.0, -19.0, 129.0]
const SORTIDES := [
	["barcelona", &"barcelona_from_metro", "L'EIXAMPLE", 0.0, ALT, -17.3, 2.8, 0.7],
	["barcelona_vella", &"barcelona_vella_from_metro", "LA CIUTAT VELLA", 72.3, ALT, 55.0, 0.7, 2.8],
	["barcelona_port", &"barcelona_port_from_metro", "EL PORT", 0.0, ALT, 127.3, 2.8, 0.7],
]
const COLOR_LLUM := Color(1.0, 0.66, 0.36)
const FOC := Color(1.0, 0.50, 0.20)
const FRED := Color(0.72, 0.84, 1.0)
const VERMELL := Color(1.0, 0.20, 0.12)

const ANDANA := 1.1
## Replà de dalt de les escales.
const ALT := 3.66
const CARRIL := 0.4
const SOLERA := 0.2
const FIX := {"clavada": true}

const TERRES := [
	[-73, 74, -20, 130, -0.14, "MAT_KcEarth", -0.7, "MAT_KcEarth"],
]
const AIGUA := [
	[27.4, 31.0, -0.6, 0.6, 0.215, "MAT_KcAsphalt"],
	[52.2, 54.4, 30.0, 39.0, 0.215, "MAT_KcAsphalt"],
	[54.2, 58.4, 70.6, 77.6, 0.222, "MAT_KcAsphalt"],
	[-22.6, -15.6, 106.6, 113.4, 0.275, "MAT_KcAsphalt"],
	[16.0, 23.0, 110.4, 113.0, 0.222, "MAT_KcAsphalt"],
]

const PECES := [
	# --- Arc de Triomf (eix X) ------------------------------------------------------------
	["BCN_AndanaMetro", -8.0, 0, 0, 0],
	["BCN_AndanaAcces", 0.0, 0, 0, 0],
	["BCN_AndanaMetro", 8.0, 0, 0, 0],
	["BCN_TestaAndana", -13.5, 0, 0, 0],
	["BCN_TestaAndana", 13.5, 0, 0, 180],
	["BCN_EscalaMetro", 0, ANDANA, -7.55, 0, FIX],
	["BCN_RetolArc", 5.4, 1.62, 7.16, 180, FIX],
	["BCN_RetolArc", 7.0, 1.62, -7.16, 0, FIX],
	["BCN_RetolArc", -6.0, 1.62, -7.16, 0, FIX],
	["BCN_VagoMetro", -4.6, CARRIL, -1.75, 0, FIX],
	# --- Túnel de l'Arc a Santa Maria ------------------------------------------------------
	["BCN_TunelNinxol", 19.0, 0, 0, 0],
	["BCN_TunelMetro", 27.0, 0, 0, 180],
	["BCN_TunelMetro", 55.0, 0, 28.0, -90],
	["BCN_TunelMetro", 55.0, 0, 36.0, 90],
	["BCN_VagoMetro", 56.75, CARRIL, 31.6, -90, FIX],
	# --- Santa Maria (eix Z) -----------------------------------------------------------------
	["BCN_AndanaMetro", 55.0, 0, 47.0, -90],
	["BCN_AndanaAcces", 55.0, 0, 55.0, -90],
	["BCN_AndanaMetro", 55.0, 0, 63.0, -90],
	["BCN_TestaAndana", 55.0, 0, 41.5, -90],
	["BCN_TestaAndana", 55.0, 0, 68.5, 90],
	["BCN_EscalaMetro", 62.55, ANDANA, 55.0, -90, FIX],
	["BCN_RetolSantaMaria", 47.84, 1.62, 60.4, 90, FIX],
	["BCN_RetolSantaMaria", 62.16, 1.62, 48.6, -90, FIX],
	["BCN_RetolSantaMaria", 62.16, 1.62, 61.4, -90, FIX],
	# --- Túnel de Santa Maria a Colom ----------------------------------------------------------
	["BCN_TunelMetro", 55.0, 0, 74.0, -90],
	["BCN_TunelGaleria", 55.0, 0, 82.0, 90],
	["BCN_TunelMetro", 27.0, 0, 110.0, 0],
	["BCN_TunelNinxol", 19.0, 0, 110.0, 180],
	# --- Colom (eix X) ------------------------------------------------------------------------------
	["BCN_AndanaMetro", -8.0, 0, 110.0, 180],
	["BCN_AndanaAcces", 0.0, 0, 110.0, 180],
	["BCN_AndanaMetro", 8.0, 0, 110.0, 180],
	["BCN_TestaAndana", -13.5, 0, 110.0, 0],
	["BCN_TestaAndana", 13.5, 0, 110.0, 180],
	["BCN_EscalaMetro", 0, ANDANA, 117.55, 180, FIX],
	["BCN_RetolColom", -5.4, 1.62, 102.84, 0, FIX],
	["BCN_RetolColom", -7.0, 1.62, 117.16, 180, FIX],
	["BCN_RetolColom", 6.0, 1.62, 117.16, 180, FIX],
	# --- Ramals tallats, cap a altres línies -------------------------------------------------------------
	["BCN_TunelMetro", -19.0, 0, 0, 0],
	["BCN_TunelEnsorrat", -27.0, 0, 0, 180],
	["BCN_TunelMetro", -19.0, 0, 110.0, 180],
	["BCN_TunelEnsorrat", -27.0, 0, 110.0, 180],
	# --- Qui hi ha viscut: Arc -------------------------------------------------------------------------------
	["RV_BarrelFire", 9.6, ANDANA, 5.4, 0],
	["RV_MattressFloorBed", 7.0, ANDANA, 6.2, 90],
	["RV_SleepingBag", 11.0, ANDANA, 6.4, 40],
	["RV_SuitcaseStack", -5.6, ANDANA, 6.4, 180],
	["RV_NewspapersScattered", -2.0, ANDANA, 5.0, 0],
	["RV_TrashHeap", -11.0, ANDANA, -6.4, 0],
	["RV_SandbagWall", 9.6, ANDANA, -6.3, 0],
	# Cambra de manteniment
	["RV_PalletBed", 20.6, SOLERA, 6.1, 90],
	["RV_SuitcaseOpen", 18.6, SOLERA, 5.0, 10],
	["RV_CableReelSmall", 21.0, SOLERA, 4.7, 0],
	["RV_SkeletonSitting", 17.0, SOLERA, 5.6, 90],
	# --- Santa Maria --------------------------------------------------------------------------------------------
	["RV_RidgeTent", 49.6, ANDANA, 47.4, 90],
	["RV_RidgeTent", 49.6, ANDANA, 52.6, 90],
	["RV_StoveIronPot", 50.6, ANDANA, 50.0, 90],
	["RV_BarrelFire", 60.4, ANDANA, 63.0, 0],
	["RV_BottleCrates", 61.4, ANDANA, 65.6, -90],
	["RV_PlanterConcrete", 60.6, ANDANA, 46.0, 90],
	["RV_ChairBroken", 59.6, ANDANA, 48.6, 200],
	["RV_StageSpotlight", 61.2, ANDANA, 51.4, 200],
	["RV_TrashBags", 48.8, ANDANA, 64.4, 90],
	# --- Colom ----------------------------------------------------------------------------------------------------
	["RV_BarrelFire", -9.4, ANDANA, 115.0, 0],
	["RV_FishBoxStack", -11.4, ANDANA, 116.0, 180],
	["RV_LobsterPots", 10.6, ANDANA, 116.0, 0],
	["RV_CrateSeats", -8.0, ANDANA, 116.2, 180],
	["RV_BoatSkeleton", 6.0, ANDANA, 104.6, 90],
	["RV_CableReelLarge", -10.0, ANDANA, 104.6, 0],
	["RV_BoneHeap", -24.6, SOLERA, 108.4, 0],
	# Cambra de la banda del port
	["RV_BikeGenerator", 18.4, SOLERA, 104.8, 0],
	["RV_ArchiveBoxStack", 16.9, SOLERA, 105.4, 90],
	["RV_StoolThreeLeg", 20.0, SOLERA, 105.2, 0],
	# --- Senyals i llums d'emergència de la via ----------------------------------------------------------------------
	["RV_RailSignalLight", 24.4, SOLERA, -3.3, 90],
	["RV_RailSignalLight", 51.8, SOLERA, 27.0, 0],
	["RV_RailSignalLight", 58.2, SOLERA, 71.4, 180],
	["RV_RailSignalLight", 24.4, SOLERA, 106.8, -90],
	["RV_RailSignalLight", -17.0, SOLERA, 3.2, 90],
	["RV_RailSignalLight", -17.0, SOLERA, 113.2, 90],
	["RV_QuayLamp", 59.4, SOLERA, 85.0, 0],
	["RV_HurricaneLantern", 41.6, SOLERA, 6.4, 0],
	["RV_HurricaneLantern", 47.0, SOLERA, 99.8, 0],
]

const RODES := [
	["BCN_TunelCorba", 31.0, 0, 24.0, 24.0, 24, 6, 11, 0, {"desfasa": 7.5}],
	["BCN_TunelCorba", 31.0, 0, 86.0, 24.0, 24, 0, 5, 0, {"desfasa": 7.5}],
]

## Les tres sortides, les sis andanes, les dues cambres, la galeria i els dos ramals.
const PASSOS := [
	[0, ALT, -14.4], [69.4, ALT, 55], [0, ALT, 124.4],
	[4, ANDANA, 5], [4, ANDANA, -5], [50, ANDANA, 56], [60, ANDANA, 58], [4, ANDANA, 105], [4, ANDANA, 115],
	[17.8, 0.2, 5.0], [18.4, 0.2, 106.0], [60.0, 0.2, 82.0], [55, 0.2, 73], [48, 0.2, 103], [-20, 0.2, 0], [-20, 0.2, 110],
]

const LLUMS := [
	# Focs
	[9.6, 2.7, 5.2, 14.0, 4.0, FOC], [60.2, 2.7, 63.0, 14.0, 4.0, FOC], [-9.4, 2.7, 114.8, 14.0, 4.0, FOC],
	[50.9, 2.4, 50.0, 9.0, 2.0, FOC],
	# Claror del carrer que passa per les portes de dalt
	[0, 5.4, -15.4, 10.0, 3.6, FRED], [70.2, 5.4, 55, 10.0, 3.6, FRED], [0, 5.4, 125.4, 10.0, 3.6, FRED],
	# Reflex general de les estacions, molt fluix
	[-4.0, 4.4, 0, 14.0, 1.0, COLOR_LLUM], [55, 4.4, 57, 14.0, 1.0, COLOR_LLUM], [2.0, 4.4, 110, 14.0, 1.0, COLOR_LLUM],
	# Senyals de la via i fanals
	[24.4, 1.8, -2.7, 9.0, 1.8, VERMELL], [52.6, 1.8, 27.0, 9.0, 1.8, VERMELL], [57.4, 1.8, 71.6, 9.0, 1.8, VERMELL],
	[24.4, 1.8, 107.6, 9.0, 1.8, VERMELL], [-17.0, 1.8, 2.6, 8.0, 1.6, VERMELL], [-17.0, 1.8, 112.6, 8.0, 1.6, VERMELL],
	[41.6, 0.9, 6.7, 9.0, 1.8, COLOR_LLUM], [47.0, 0.9, 99.6, 9.0, 1.8, COLOR_LLUM],
	[56.6, 2.3, 34.0, 6.0, 1.2, COLOR_LLUM], [-3.0, 2.3, -1.75, 6.0, 1.2, COLOR_LLUM],
	# Cambres i galeria
	[19.4, 2.2, 5.4, 6.0, 1.6, COLOR_LLUM], [18.8, 2.2, 105.0, 6.0, 1.6, COLOR_LLUM], [59.9, 2.3, 82.0, 7.0, 1.6, COLOR_LLUM],
]

## Tot és sota terra: no hi ha res més enllà dels murs.
const FONS := {}

const VISTES := {
	"1_escala": [0, 5.3, -14.0, 0, 1.4, -4],
	"2_arc": [-11.0, 2.8, 5.0, 8, 2.2, -2.0],
	"3_arc_via": [12.6, 1.9, 0.6, -10, 2.0, -0.6],
	"4_boca": [16.4, 1.9, 1.6, 30, 1.7, 0.4],
	"5_corba": [30.0, 1.9, 0.6, 46, 1.6, 6.0],
	"6_vago": [53.6, 1.9, 21.6, 56.4, 1.7, 32],
	"7_dins_vago": [56.75, 2.75, 27.0, 56.75, 2.4, 37],
	"8_santa_maria": [59.6, 2.8, 44.0, 51.5, 2.2, 62],
	"9_esfondrament": [54.0, 1.9, 72.0, 55.6, 1.8, 82],
	"10_galeria": [59.9, 1.9, 78.8, 60.0, 1.4, 86],
	"11_colom": [-11.0, 2.8, 105.4, 6, 2.0, 113],
	"12_ramal": [-15.8, 1.9, 110.4, -28, 1.6, 110],
	"13_cambra": [17.6, 1.9, 4.6, 21.0, 1.0, 6.6],
}
