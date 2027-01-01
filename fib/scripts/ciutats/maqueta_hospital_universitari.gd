extends RefCounted
## Maqueta de **Hospital Universitari de Terrassa**: el campus del Consorci
## Sanitari de Terrassa (carrer de Torrebonica), entre Terrassa i Sabadell.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud, pel camí que ve de Barcelona.
##   z -72..30   campus a cota 0: edifici principal al nord, aparcament a llevant,
##               magatzem de servei a ponent i explanada d'accés.
##   z  30..68   vial d'accés a -0,16, amb la sortida al mapa al fons (z 65,5).
## L'edifici copia l'hospital de debò amb el kit `HUT_`, un segle i mig després: un bloc
## salmó de 76 m i nou plantes al nord, amb dues ales (la de llevant, 2 m més endavant),
## el cos d'entrada de formigó amb aletes, dues marquesines i el nom al terrat. El cap de
## ponent i un tram de cada ala s'han esfondrat: la runa és al peu. Terra Lliure hi té la
## bandera. Només s'hi entra per les portes, amb [E].
## L'interior és `maqueta_hospital_universitari_interior.gd`.

const HORA := 10.0
const ARRIBADA := [0.0, 0.2, 60.0, 0.0]
const LIMITS := [54.0, -72.0, 68.0]
## El recinte es tanca amb coses que es veuen: runa dels blocs del darrere i marges de terra.
const PERIMETRE := {"nord": "runa", "sud": "terra", "ponent": "terra", "llevant": "terra"}
const SORTIDES := [
	["mapa", &"", "", 0.0, 0.0, 65.5, 6.0, 1.4],
	["hospital_universitari_interior", &"hospital_universitari_interior_from_exterior", "L'HOSPITAL", -4.0, 0.0, -35.4, 5.0, 1.6, "porta"],
]

const CARRER := -0.16
## Cotes dels terrats del bloc i del cos d'entrada.
const TERRAT := 33.13
const TERRAT_PODI := 13.13

const TERRES := [
	# Campus (cota 0) i vial d'accés (-0,16)
	[-60, 60, -80, 30, 0.0, "MAT_KcPanot", -0.6, "MAT_KcPanot"],
	[-14, 14, 30, 76, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[-60, -14, 30, 76, CARRER, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	[14, 60, 30, 76, CARRER, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	# Entorn immediat, més avall
	[-90, 90, -95, 110, -0.7, "MAT_KcEarth", -1.4, "MAT_KcEarth"],
]

const PECES := [
	# --- Ala de ponent (façana a z -46), amb el cap i el primer tram esfondrats -------------
	["HUT_TesteraEsfondrada", -36.0, 0, -46.0, 0],
	["HUT_TramEsfondrat", -30.0, 0, -46.0, 0],
	["HUT_TramVell", -22.0, 0, -46.0, 0],
	["HUT_Tram", -14.0, 0, -46.0, 0],
	["HUT_Escala", -8.0, 0, -45.6, 0],
	# --- Ala de llevant (façana a z -44); el tram esfondrat hi és girat: cau per darrere -----
	["HUT_Tram", -2.0, 0, -44.0, 0],
	["HUT_TramVell", 6.0, 0, -44.0, 0],
	["HUT_Tram", 14.0, 0, -44.0, 0],
	["HUT_TramEsfondrat", 22.0, 0, -58.0, 180],
	["HUT_TramVell", 30.0, 0, -44.0, 0],
	["HUT_Testera", 36.0, 0, -58.0, 180],
	# Terrat
	["HUT_Lletres", -4.0, TERRAT, -46.9, 0],
	["HUT_Terrat", -20.0, TERRAT, -54.0, 0],
	["HUT_Terrat", 30.0, TERRAT, -50.0, 0],
	# --- Cos d'entrada, marquesines i runa --------------------------------------------------
	["HUT_Podi", -4.0, 0, -32.0, 0],
	["HUT_Marquesina", -15.0, 0, -31.95, 0],
	["HUT_MarquesinaTrencada", 7.0, 0, -31.95, 0],
	["HUT_Runa", -30.0, 0, -45.9, 0],
	["HUT_Runa", -38.1, 0, -51.0, -90],
	["HUT_Runa", 21.0, 0, -43.9, 0],
	# --- Terra Lliure: bandera damunt de l'entrada i a l'explanada --------------------------
	["HUT_BanderaTerrat", 0.0, TERRAT_PODI, -33.2, 0],
	["HUT_Bandera", 13.0, 0, -20.5, 0],
	# Tòtem de l'hospital a l'accés del recinte
	["HUT_Totem", 7.0, 0, 26.0, 0],
	# --- Aparcament i magatzem de servei --------------------------------------------------
	["KC_Aparcamiento", 30.0, 0.22, -14.0, 0],
	["KC_AlmacenMercancias", -30.0, 0, -14.0, 0],
	# --- Instal·lacions ---------------------------------------------------------------------
	["KC_SubestacionElectrica", -38.0, 0, 16.0, 0],
	["KC_CasetaGenerador", -33.0, 0, 24.0, 0],
	# --- Ambulància a la badia de ponent de l'accés ------------------------------------------
	["RV_AmbulanceOld", -26.5, 0, -30.0, 70],
	# --- Explanada d'accés: font, bancs, fanals i arbres --------------------------------------
	["BCN_FontFigures", -8.0, 0, -24.0, 0],
	["KC_BancoJardinera", 8.0, 0, -24.0, 0],
	["BCN_FanalBanc", 10.0, 0, -18.0, 45],
	["BCN_FanalBanc", -10.0, 0, -18.0, -45],
	["BCN_PlatanMort", 18.0, 0, 8.0, 0],
	["BCN_PlatanMort", -20.0, 0, -22.0, 90],
	["BCN_PlatanMort", -20.0, 0, 4.0, 40],
	["BCN_PlatanMort", 27.0, 0, 18.0, 200],
	["KC_MastilSodio", 34.0, 0, 2.0, 0],
	["KC_MastilSodio", 34.0, 0, -24.0, 0],
	# --- Al fons, el vial que torna cap a Barcelona -------------------------------------------
	["KC_MastilSodio", -7.0, CARRER, 52.0, 90],
	["KC_MastilSodio", 7.0, CARRER, 52.0, -90],
]

const TIRES := [
	# Voreres del camí d'accés, de l'explanada al vial
	["BCN_VoreraPanot", -3.4, 0, -20.0, 90, 5, [0, 0, 8]],
	["BCN_VoreraPanot", 3.4, 0, -20.0, -90, 5, [0, 0, 8]],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-60, 60, -80, 76], "y": -0.7,
	"barri": {"pas": 20.0, "radi": 220.0, "mida": [15, 18], "alt": [10.0, 18.0], "buit": 0.08, "marge": 8.0, "plana": true,
		"paret": "MAT_KcStuccoWhite", "teulada": "MAT_RoofTile", "sense": [[-68, 68, -88, 84]]},
	"serra": {"baix": 26.0, "alt": 62.0},
}

const VISTES := {
	"1_arribada": [0, 1.7, 58, 0, 14, -30],
	"2_acces": [6.0, 1.7, -6.0, -4.0, 7, -36],
	"3_explanada": [-14.0, 1.7, 8.0, -6, 17, -46],
	"4_ponent": [-45.0, 1.7, -23.0, -31, 17, -48],
	"5_portes": [-4.0, 1.7, -24.5, -4, 3.2, -35],
	"6_general": [-52, 34, 44, -2, 12, -44],
	"7_llevant": [44.0, 1.7, -26.0, 24, 18, -50],
	"8_bandera": [9.0, 1.7, -14.5, 14.6, 7.0, -21],
}
