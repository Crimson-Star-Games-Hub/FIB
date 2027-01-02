extends RefCounted
## Maqueta de **Zaragoza**, capital de la Confederació de l'Ebre: La Ribera i la plaça del Pilar.
## Taula per a `maqueta_world.gd`.
##
## X cap a l'est, Z cap al sud. S'hi arriba pel nord i es creua el riu cap al Pilar.
##   z -148..-90  fora muralla: el camí de Ciudad Caos i l'erm on la Horda planta el campament (`HordaCamp`).
##   z -87..-52   riba esquerra (cota 5): control, barracons, bombeig i aqüeducte.
##   z -52..0     l'Ebre, de ponent a llevant. Llit a 0, aigua a 1; per sobre de l'assut, a 4.
##   z   0..41    riba dreta (cota 5): passeig, sala de turbines i basílica.
##   z  41..65    plaça del Pilar. A llevant, l'Assemblea; a ponent, la muralla romana.
##   z  65..104   darrere els porxos: mercat, menjador, magatzem i tallers per torns.

const HORA := 11.0
const ARRIBADA := [46.0, 5.2, -80.0, 180.0]
const PERIMETRE := {"nord": "terra", "ponent": [["terra", -151, -91], ["runa", -91, -50], ["terra", -2, 108]],
	"llevant": [["terra", -151, -91], ["runa", -91, -50], ["terra", -2, 108]], "sud": "runa"}
const LIMITS := [70.0, -148.0, 105.0]
const DESCOBREIX := &"zaragoza"
## Al nord es torna a Ciudad Caos; a ponent hi ha la Aljafería, i a la plaça, l'Assemblea.
const SORTIDES := [
	["mapa", &"", "", 46.0, RIBA, -147.0, 6.0, 1.4],
	["zaragoza_aljaferia", &"zaragoza_aljaferia_from_zaragoza", "LA ALJAFERÍA", -66.0, RIBA, 62.0, 1.4, 6.0],
	["zaragoza_asamblea", &"zaragoza_asamblea_from_zaragoza", "ASAMBLEA DE LA CONFEDERACIÓN", 50.4, RIBA, 53.0, 1.0, 5.0, "porta"],
]
const COLOR_LLUM := Color(0.92, 0.95, 1.0)

const RIBA := 5.0

## La ciutat s'aixeca una mica des del passeig de la ribera.
const RELLEU := [[-8.0, 62.0, 54.0, 40.0, 2.4]]

const TERRES := [
	[-460, 460, -52, 0, 0.0, "MAT_KcEarth", -1.0, "MAT_KcEarth"],
	# Riba dreta: passeig i plaça de llosa, barri de formigó, i la terra dels costats
	[-70, 70, 0, 66, RIBA, "MAT_KcLimestone", -0.5, "MAT_KcCdeConcrete"],
	[-70, 70, 66, 108, RIBA, "MAT_KcCdeConcrete", -0.5, "MAT_KcCdeConcrete"],
	[-460, -70, 0, 8, RIBA - 0.02, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
	[70, 460, 0, 8, RIBA - 0.02, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
	# Riba esquerra; el cap del pont surt 4 m cap al riu
	[-70, 70, -90, -52, RIBA, "MAT_KcCdeConcrete", -0.5, "MAT_KcCdeConcrete"],
	# Fora muralla: l'erm, partit pel camí
	[-70, 42.5, -152, -90, RIBA, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
	[42.5, 49.5, -152, -90, RIBA, "MAT_KcAsphalt", -0.5, "MAT_KcEarth"],
	[49.5, 70, -152, -90, RIBA, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
	[38.5, 53.5, -52, -48, RIBA, "MAT_KcLimestone", -0.5, "MAT_KcCdeConcrete"],
	[-460, -70, -60, -52, RIBA - 0.02, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
	[70, 460, -60, -52, RIBA - 0.02, "MAT_KcEarth", -0.5, "MAT_KcEarth"],
]

const AIGUA := [[-43, 460, -52, 0, 0.96, "mar"], [-460, -53, -52, 0, 3.96, "mar"]]

const PECES := [
	# --- Riba esquerra: control d'entrada -------------------------------------------
	["CDE_PortaControl", 46, RIBA, -72, 180],
	["CDE_PortaControl", 46, RIBA, -87, 180],
	["CDE_TorreGuaita", 36.0, RIBA, -67.0, 180],
	["CDE_PatrullaSisRodes", 56.0, RIBA, -64.0, 200],
	["CDE_CamioBlindat", 61.0, RIBA, -63.0, 180],
	["CDE_Tauler", 53.4, RIBA, -57.0, -90],
	["CDE_Megafon", 39.4, RIBA, -58.0, 0],
	# Parada de la caravana (`Caravan`): el traginer és al camp `caravan` de la fitxa
	["SCO_CamionCaravana", 57.0, RIBA, -79.6, 180],
	# --- El que queda fora del recinte refet: cases que ningú no ha tocat -------------------------
	["ZGZ_CasaAleroRuina", 21.0, RIBA, -79.6, 90],
	["ZGZ_BlocEnsorrat", 3.0, RIBA, -80.0, 0],
	["ZGZ_CasaAleroRuina", -14.5, RIBA, -79.8, 180],
	["ZGZ_BlocEnsorrat", -34.0, RIBA, -80.0, 180],
	["ZGZ_CasaAleroRuina", 78.0, RIBA, 88.0, -90, {"fons": true}],
	["ZGZ_BlocEnsorrat", 78.5, RIBA, 40.0, -90, {"fons": true}],
	["ZGZ_CasaAleroRuina", 78.0, RIBA, 22.0, -90, {"fons": true}],
	["ZGZ_BlocEnsorrat", -79.0, RIBA, 94.0, 90, {"fons": true}],
	["ZGZ_CasaAleroRuina", -79.0, RIBA, 34.0, 90, {"fons": true}],
	# El que queda del raval, a l'altra banda del camí
	["ZGZ_CasaAleroRuina", 61.4, RIBA, -117.0, -90],
	["ZGZ_CasaAleroRuina", 61.4, RIBA, -134.0, -90],
	# --- Aigua: bombeig, aqüeducte i torre ----------------------------------------------
	["CDE_Bombeig", -30.0, RIBA, -61.0, 0],
	["ZGZ_TorreAgua", 23.76, RIBA, -61.8, 180],
	["CDE_Transformador", -41.0, RIBA, -61.0, 0],
	["CDE_Barraco", -57.0, RIBA, -60.0, 0],
	["CDE_Barraco", -57.0, RIBA, -68.0, 0],
	["ZGZ_HortTestos", -20.0, RIBA, -68.4, 0],
	["ZGZ_HortTestos", -11.0, RIBA, -68.4, 0],
	["ZGZ_HortTestos", -2.0, RIBA, -68.4, 0],

	# --- El riu: pont, assut, resclosa i central -------------------------------------------
	["ZGZ_PontPedra", 46, 0, -8, 90],
	["ZGZ_PontPedra", 46, 0, -24, 90],
	["ZGZ_PontPedra", 46, 0, -40, 90],
	["ZGZ_Assut", -48, 0, -10.9, 90],
	["ZGZ_Assut", -48, 0, -32.6, 90],
	["ZGZ_Resclosa", -48, 0, -47.8, 90],
	["ZGZ_SalaTurbines", -28.2, 0, -5.6, 180],

	# --- La basílica i les quatre torres -----------------------------------------------------
	["ZGZ_Pilar", 0, RIBA, 24, 0],
	["ZGZ_PilarTorre", 32, RIBA, 32, 0],
	["ZGZ_PilarTorre", -32, RIBA, 32, 0],
	["ZGZ_PilarTorre", 32, RIBA, 16, 180],
	# La del nord-oest va caure cap a ponent: en queda mig fust, i el capitell és a terra
	["ZGZ_PilarTorreTrencada", -32, RIBA, 16, 0],
	["ZGZ_CapitellCaigut", -43.6, RIBA, 15.6, 14],

	# --- Plaça del Pilar -----------------------------------------------------------------------
	["ZGZ_Assemblea", 57.4, RIBA, 53.0, -90],
	["ZGZ_CasaAlero", 62.6, RIBA, 28.6, -90],
	["ZGZ_BlocEnsorrat", 62.6, RIBA, 12.4, -90],
	["ZGZ_MurallaRomana", -56.0, RIBA, 48.0, 90],
	["ZGZ_MurallaRomana", -56.0, RIBA, 32.0, 90],
	["ZGZ_TorreMudejar", -56.0, RIBA, 16.0, 90],
	["CDE_Bust", 0, RIBA, 52.0, 0],
	["CDE_Tribuna", 38.4, RIBA, 53.0, -90],
	["CDE_UrnaCabina", 26.0, RIBA, 60.6, 180],
	["CDE_Bandera", 40.0, RIBA, 45.0, 0],
	["CDE_Bandera", 40.0, RIBA, 60.6, 0],
	["ZGZ_PatiFormacio", -38.0, RIBA, 52.0, 90],
	["CDE_Font", -12.0, RIBA, 52.0, 0],
	["CDE_Font", 12.0, RIBA, 52.0, 0],
	["CDE_Megafon", -26.0, RIBA, 45.0, 0],
	["CDE_Megafon", 26.0, RIBA, 45.0, 0],
	["CDE_QuioscRacions", 18.4, RIBA, 60.4, 180],
	["CDE_CarroRepartiment", 14.0, RIBA, 61.6, 20],
	["CDE_CarroRepartiment", 43.0, RIBA, 6.0, 80],
	["CDE_PortaControl", -66.0, RIBA, 62.0, 90],

	# --- Darrere els porxos: el barri que treballa per torns ---------------------------------------
	["ZGZ_MercatFerro", 0, RIBA, 90.0, 180],
	["ZGZ_Menjador", 21.0, RIBA, 84.6, 0],
	["ZGZ_MagatzemRacions", 41.0, RIBA, 84.0, 0],
	["ZGZ_BlocRestaurat", 60.0, RIBA, 84.0, -90],
	["ZGZ_NauTaller", -20.6, RIBA, 84.0, 0],
	["ZGZ_Safareig", -38.0, RIBA, 83.0, 0],
	["ZGZ_BlocEnsorrat", -58.0, RIBA, 84.0, 90],
	["CDE_Bloc", 24.0, RIBA, 98.4, 180],
	["CDE_Bloc", -24.0, RIBA, 98.4, 180],
	["CDE_Diposit", 42.0, RIBA, 97.4, 0],
	["CDE_RemolcNuclis", -42.0, RIBA, 95.0, 90],
	["CDE_Turbina", -52.0, RIBA, 97.0, 0],
	["CDE_CamioBlindat", 52.0, RIBA, 97.0, 0],
]

const TIRES := [
	# Mur del nord, a banda i banda del control
	# (els dos trams de x -44 i -48 els posa `NorthWall`: la Horda els esbotza)
	["CDE_Mur", 40.0, RIBA, -72, 180, 21, 4.0],
	["CDE_Mur", -52.0, RIBA, -72, 180, 4, 4.0],
	["CDE_Mur", 68.2, RIBA, -72, 180, 5, 4.0],
	# Tanca del recinte: al nord, i a ponent amb la porta cap a la Aljafería
	["CDE_Mur", 40.0, RIBA, -87, 180, 21, 4.0],
	["CDE_Mur", -52.0, RIBA, -87, 180, 4, 4.0],
	["CDE_Mur", 68.2, RIBA, -87, 180, 5, 4.0],
	["CDE_Mur", -66.0, RIBA, 55.8, 90, 13, [0, 0, -4]],
	["CDE_Mur", -66.0, RIBA, 68.2, 90, 10, [0, 0, 4]],
	# Aqüeducte de la CdE: del bombeig a la torre d'aigua
	["CDE_Aqueducte", -19.8, RIBA + 5.0, -61.0, 0, 5, 8.0, {"clavada": true}],
	["CDE_SuportAlt", -15.8, RIBA, -61.0, 0, 4, 8.0],
	# Molls de les dues ribes: la coronació de pedra sobresurt del terra, com una vora, i no hi parpelleja
	["ZGZ_MurRiba", -13.0, 0.03, 0, 180, 7, [8, 0, 0], {"clavada": true}],
	["ZGZ_MurRiba", 57.6, 0.03, 0, 180, 2, [8, 0, 0], {"clavada": true}],
	["ZGZ_MurRiba", -29.6, 0.03, -52, 0, 9, [8, 0, 0], {"clavada": true}],
	["ZGZ_MurRiba", 57.6, 0.03, -52, 0, 2, [8, 0, 0], {"clavada": true}],
	# Porxos de la plaça; al mig, el pas cap al mercat
	["ZGZ_PorxosRuina", -40.0, RIBA, 66.0, 180, 1, [8, 0, 0]],
	["ZGZ_Porxos", -32.0, RIBA, 66.0, 180, 4, [8, 0, 0]],
	["ZGZ_Porxos", 8.0, RIBA, 66.0, 180, 5, [8, 0, 0]],
	# Fanals, bancs i cues
	["CDE_Fanal", -24.0, RIBA, 7.0, 180, 7, [10, 0, 0]],
	["CDE_Fanal", -24.0, RIBA, 63.0, 180, 3, [8, 0, 0]],
	["CDE_Fanal", 30.4, RIBA, -56.6, 0, 1, 8.0],
	["CDE_Banc", -19.0, RIBA, 4.4, 180, 6, [10, 0, 0]],
	["CDE_Banc", -7.0, RIBA, 46.4, 0, 4, [4.6, 0, 0]],
	["CDE_TancaCua", 21.0, RIBA, 57.0, 0, 4, 2.0],
	["CDE_TancaCua", 16.6, RIBA, 91.3, 0, 4, 2.0],
]

const FONS := {
	"terra": "MAT_KcEarth", "forat": [-460, 460, -52, 0], "y": RIBA,
	"barri": {"pas": 17.0, "radi": 225.0, "mida": [10, 15], "alt": [9.0, 17.0], "buit": 0.25, "marge": 14.0, "y": RIBA,
		"paret": "MAT_KcBrickAragon", "teulada": "MAT_RoofTile", "sense": [[-82, 82, -165, 118]]},
}

const VISTES := {
	"1_arribada": [46, 6.7, -80, 46, 10, -40],
	"2_pont": [44.6, 6.7, -46, 4, 20, 22],
	"3_riu": [58, 6.7, -53, -20, 8, -6],
	"4_plaza": [-22, 6.7, 60, 14, 17, 26],
	"5_asamblea": [20, 6.7, 47, 57, 14, 54],
	"6_general": [96, 58, -82, 2, 8, 24],
	"7_porxos": [-34, 6.7, 63.4, 8, 9, 60],
	"8_barri": [9.6, 6.7, 76.4, 32, 8, 86],
	"10_fora_muralla": [46, 6.7, -140, -10, 7, -104],
	"9_presa": [-34, 7.0, -53.4, -50, 4, -18],
}
