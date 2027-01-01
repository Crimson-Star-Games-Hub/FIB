extends RefCounted
## Maqueta de **Hospital Universitari de Terrassa**: el campus del Consorci
## Sanitari de Terrassa (carrer de Torrebonica), entre Terrassa i Sabadell.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel sud, pel camí que ve de Barcelona.
##   z -62..30   campus a cota 0: edifici principal al nord, aparcament a llevant,
##               magatzem de servei a ponent i explanada d'accés.
##   z  30..68   vial d'accés a -0,16, amb la sortida al mapa al fons (z 65,5).
## L'edifici principal és el bloc del kit `HUT_` (PR 33): 40 × 16 m de façanes
## amb l'entrada i la marquesina descentrades a la banda de ponent del front.
## És una closca de façanes: no s'hi entra, l'interior és l'altra escena.
## L'interior és `maqueta_hospital_universitari_interior.gd`.

const HORA := 10.0
const ARRIBADA := [0.0, 0.2, 60.0, 0.0]
const LIMITS := [48.0, -62.0, 68.0]
const SORTIDES := [
	["mapa", &"", "", 0.0, 0.0, 65.5, 6.0, 1.4],
	["hospital_universitari_interior", &"hospital_universitari_interior_from_exterior", "L'HOSPITAL", -4.0, 0.0, -35.4, 2.8, 1.6],
]

const CARRER := -0.16

const TERRES := [
	# Campus (cota 0) i vial d'accés (-0,16)
	[-48, 48, -62, 30, 0.0, "MAT_KcPanot", -0.6, "MAT_KcPanot"],
	[-14, 14, 30, 68, CARRER, "MAT_KcAsphalt", -0.6, "MAT_KcAsphalt"],
	[-48, -14, 30, 68, CARRER, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	[14, 48, 30, 68, CARRER, "MAT_KcEarth", -0.6, "MAT_KcEarth"],
	# Entorn immediat, més avall
	[-90, 90, -95, 110, -0.7, "MAT_KcEarth", -1.4, "MAT_KcEarth"],
]

const PECES := [
	# --- Edifici principal: bloc HUT_ de 40 × 16 m centrat a (0, -44) ---------------------
	# Davant (sud), amb l'entrada descentrada; les peces s'alternen perquè no es noti la repetició
	["HUT_FacanaVella", -16.0, 0, -36.0, 0],
	["HUT_Entrada", -4.0, 0, -36.0, 0],
	["HUT_Facana", 8.0, 0, -36.0, 0],
	["HUT_FacanaVella", 16.0, 0, -36.0, 0],
	# Darrere (nord)
	["HUT_Facana", -16.0, 0, -52.0, 180],
	["HUT_FacanaVella", -8.0, 0, -52.0, 180],
	["HUT_Facana", 0.0, 0, -52.0, 180],
	["HUT_FacanaVella", 8.0, 0, -52.0, 180],
	["HUT_Facana", 16.0, 0, -52.0, 180],
	# Llevant i ponent
	["HUT_FacanaVella", 20.0, 0, -48.0, 90],
	["HUT_Facana", 20.0, 0, -40.0, 90],
	["HUT_Facana", -20.0, 0, -48.0, -90],
	["HUT_FacanaVella", -20.0, 0, -40.0, -90],
	# Cantonades
	["HUT_Cantonada", -20.0, 0, -36.0, 0],
	["HUT_Cantonada", 20.0, 0, -36.0, 90],
	["HUT_Cantonada", 20.0, 0, -52.0, 180],
	["HUT_Cantonada", -20.0, 0, -52.0, -90],
	# Cobertes a 14,4 m, alternant la tècnica
	["HUT_CobertaTecnica", -16.0, 14.4, -36.0, 0],
	["HUT_Coberta", -8.0, 14.4, -36.0, 0],
	["HUT_CobertaTecnica", 0.0, 14.4, -36.0, 0],
	["HUT_Coberta", 8.0, 14.4, -36.0, 0],
	["HUT_CobertaTecnica", 16.0, 14.4, -36.0, 0],
	["HUT_Coberta", -16.0, 14.4, -44.0, 0],
	["HUT_CobertaTecnica", -8.0, 14.4, -44.0, 0],
	["HUT_Coberta", 0.0, 14.4, -44.0, 0],
	["HUT_CobertaTecnica", 8.0, 14.4, -44.0, 0],
	["HUT_Coberta", 16.0, 14.4, -44.0, 0],
	# Tòtem de l'hospital a l'accés del recinte
	["HUT_Totem", 7.0, 0, 26.0, 0],
	# --- Aparcament i magatzem de servei --------------------------------------------------
	["KC_Aparcamiento", 30.0, 0.22, -14.0, 0],
	["KC_AlmacenMercancias", -30.0, 0, -14.0, 0],
	# --- Instal·lacions ---------------------------------------------------------------------
	["KC_SubestacionElectrica", -38.0, 0, 16.0, 0],
	["KC_CasetaGenerador", -33.0, 0, 24.0, 0],
	# --- Ambulància a la badia de ponent de l'accés ------------------------------------------
	["RV_AmbulanceOld", -18.0, 0, -28.0, 90],
	# --- Explanada d'accés: font, bancs, fanals i arbres --------------------------------------
	["BCN_FontFigures", -8.0, 0, -24.0, 0],
	["KC_BancoJardinera", 8.0, 0, -24.0, 0],
	["BCN_FanalBanc", 10.0, 0, -18.0, 45],
	["BCN_FanalBanc", -10.0, 0, -18.0, -45],
	["BCN_PlatanMort", 18.0, 0, 8.0, 0],
	["BCN_PlatanMort", -16.0, 0, -24.0, 90],
	["BCN_PlatanMort", -20.0, 0, 4.0, 40],
	["BCN_PlatanMort", 27.0, 0, 18.0, 200],
	["KC_MastilSodio", 34.0, 0, 2.0, 0],
	["KC_MastilSodio", 34.0, 0, -24.0, 0],
	# --- Al fons, el vial que torna cap a Barcelona -------------------------------------------
	["KC_FarolaAvenida", -7.0, CARRER, 52.0, 90],
	["KC_FarolaAvenida", 7.0, CARRER, 52.0, -90],
]

const TIRES := [
	# Voreres del camí d'accés, de l'explanada al vial
	["BCN_VoreraPanot", -3.4, 0, -20.0, 90, 5, [0, 0, 8]],
	["BCN_VoreraPanot", 3.4, 0, -20.0, -90, 5, [0, 0, 8]],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-48, 48, -62, 68], "y": -0.7,
	"barri": {"pas": 20.0, "radi": 220.0, "mida": [15, 18], "alt": [10.0, 18.0], "buit": 0.08, "marge": 8.0, "plana": true,
		"paret": "MAT_KcStuccoWhite", "teulada": "MAT_RoofTile", "sense": [[-56, 56, -70, 76]]},
	"serra": {"baix": 26.0, "alt": 62.0},
}

const VISTES := {
	"1_arribada": [0, 1.7, 58, 0, 4, -10],
	"2_acces": [12.0, 1.7, -12.0, 0.0, 6, -42],
	"3_explanada": [-14.0, 1.7, -14.0, 8, 5, -30],
	"4_aparcament": [18.0, 1.7, -2.0, 34, 8, -18],
	"5_magatzem": [-16.0, 1.7, -4.0, -32, 6, -16],
	"6_general": [-62, 38, 62, 0, 0, -30],
}
