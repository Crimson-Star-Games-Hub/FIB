extends RefCounted
## Dades del mapa local: definicions de `MAPS`, sales, escales i buits de cada
## escena, amb el tipus de zona (`kind`) i la descripció (`desc`) que el plànol
## ensenya en passar-hi el ratolí.
##
## IMPORTANT: si es fa un canvi estructural a una escena (sales noves, parets
## que divideixen espais, canvis de planta, escales...), cal actualitzar la
## definició corresponent de `MAPS`. Els canvis petits de decoració o d'afegir
## un moble no calen reflectir-se al mapa.

const DEFAULT_MAP := "mansion"

# Límit de canvi de planta segons l'alçada Y del jugador (mansió: F0=0/C0=6, F1=7/C1=13).
const FLOOR_Y_LIMIT := 6.5

# --- Plànol de la mansió (introducció) ---------------------------------------
const MANSION_ROOMS: Array = [
	# ---- Planta baixa (0) ----
	{"name": "Vestíbul", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -5.0, "z1": 22.0, "kind": "room", "desc": "Rebedor principal de la mansió; l'escala puja a la galeria de la planta primera."},
	{"name": "Sala de banquets", "floor": 0, "x0": -34.0, "x1": -14.0, "z0": -5.0, "z1": 28.0, "kind": "room", "desc": "Sala de banquets de l'ala oest, preparada per al sopar de la introducció."},
	{"name": "Saló de ball", "floor": 0, "x0": 14.0, "x1": 34.0, "z0": -5.0, "z1": 28.0, "kind": "room", "desc": "Gran saló de ball de l'ala est, obert al vestíbul."},
	{"name": "Rebedor", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": 22.0, "z1": 28.0, "kind": "room", "desc": "Rebedor posterior entre el vestíbul i el darrere de la casa."},
	{"name": "Cuina", "floor": 0, "x0": -34.0, "x1": -3.0, "z0": -33.0, "z1": -5.0, "kind": "room", "desc": "Cuina de la planta baixa, al nord-oest."},
	{"name": "Rebost", "floor": 0, "x0": 3.0, "x1": 34.0, "z0": -33.0, "z1": -5.0, "kind": "room", "desc": "Rebost i magatzem de queviures, al nord-est."},
	{"name": "Passadís de servei", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": -33.0, "z1": -5.0, "kind": "corridor", "desc": "Passadís estret que uneix la cuina, el rebost i el vestíbul."},
	# ---- Planta primera (1) ----
	{"name": "Galeria nord", "floor": 1, "x0": -14.0, "x1": 14.0, "z0": -8.0, "z1": -5.0, "kind": "corridor", "desc": "Galeria de la planta primera que recorre la façana nord."},
	{"name": "Galeria sud", "floor": 1, "x0": -14.0, "x1": 14.0, "z0": 22.0, "z1": 28.0, "kind": "corridor", "desc": "Galeria de la planta primera que recorre la façana sud."},
	{"name": "Galeria oest", "floor": 1, "x0": -17.0, "x1": -14.0, "z0": -8.0, "z1": 28.0, "kind": "corridor", "desc": "Galeria oest de la planta primera, sobre les sales de banquets i el rebedor."},
	{"name": "Galeria est", "floor": 1, "x0": 14.0, "x1": 17.0, "z0": -8.0, "z1": 28.0, "kind": "corridor", "desc": "Galeria est de la planta primera, sobre el saló de ball."},
	{"name": "Despatx privat (VIP)", "floor": 1, "x0": -34.0, "x1": -3.0, "z0": -33.0, "z1": -8.0, "kind": "room", "desc": "Despatx privat de la planta primera, a l'ala nord-oest."},
	{"name": "Passadís planta alta", "floor": 1, "x0": -3.0, "x1": 3.0, "z0": -33.0, "z1": -8.0, "kind": "corridor", "desc": "Passadís de la planta alta que mena a les habitacions del nord."},
	{"name": "Convidats NE·oest", "floor": 1, "x0": 3.0, "x1": 18.0, "z0": -33.0, "z1": -8.0, "kind": "room", "desc": "Habitació de convidats al nord-est, banda oest."},
	{"name": "Convidats NE·est", "floor": 1, "x0": 18.0, "x1": 34.0, "z0": -33.0, "z1": -8.0, "kind": "room", "desc": "Habitació de convidats al nord-est, banda est."},
	{"name": "Convidats oest·nord", "floor": 1, "x0": -34.0, "x1": -17.0, "z0": -8.0, "z1": 9.0, "kind": "room", "desc": "Habitació de convidats al nord de l'ala oest."},
	{"name": "Convidats oest·sud", "floor": 1, "x0": -34.0, "x1": -17.0, "z0": 9.0, "z1": 28.0, "kind": "room", "desc": "Habitació de convidats al sud de l'ala oest."},
	{"name": "Convidats est·nord", "floor": 1, "x0": 17.0, "x1": 34.0, "z0": -8.0, "z1": 9.0, "kind": "room", "desc": "Habitació de convidats al nord de l'ala est."},
	{"name": "Convidats est·sud", "floor": 1, "x0": 17.0, "x1": 34.0, "z0": 9.0, "z1": 28.0, "kind": "room", "desc": "Habitació de convidats al sud de l'ala est."},
]

# Buit del vestíbul (doble alçada) vist des de la planta primera.
const MANSION_VOID := {"x0": -14.0, "x1": 14.0, "z0": -5.0, "z1": 22.0}

# Escales, per orientar-se en pujar/baixar.
const MANSION_STAIRS: Array = [
	{"floor": 0, "x0": -5.0, "x1": 5.0, "z0": -5.0, "z1": 2.0, "label": "Escala ↑", "desc": "Escala principal que puja del vestíbul a la planta primera.", "to": 1},
	{"floor": 1, "x0": -5.0, "x1": 5.0, "z0": -8.0, "z1": -5.0, "label": "Escala ↓", "desc": "Escala que baixa de la galeria nord al vestíbul.", "to": 0},
]

# --- Plànol de l'Hospital Central (joc principal) ----------------------------
# Coordenades del món de `scripts/game_world.gd` (X −32..+32, Z −28..+28).
# Si es canvia l'estructura de l'hospital, actualitzar aquestes sales.
const HOSPITAL_ROOMS: Array = [
	{"name": "Magatzem oest", "floor": 0, "x0": -32.0, "x1": -8.0, "z0": -28.0, "z1": -6.0, "kind": "room", "desc": "Magatzem de subministraments de l'ala oest de l'hospital."},
	{"name": "Sala de recuperació", "floor": 0, "x0": -32.0, "x1": -8.0, "z0": -6.0, "z1": 14.0, "kind": "room", "desc": "Sala de llits de l'ala oest, entre els magatzems i el passadís central."},
	{"name": "Sala de recuperació sud", "floor": 0, "x0": -20.0, "x1": -8.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Ampliació sud de la sala de recuperació, vora la consulta externa."},
	{"name": "Consulta externa", "floor": 0, "x0": -32.0, "x1": -20.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Consulta per a pacients externs, a l'extrem sud-oest."},
	{"name": "Passadís central", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -28.0, "z1": 28.0, "kind": "corridor", "desc": "Passadís central que travessa l'hospital de nord a sud."},
	{"name": "Quiròfan", "floor": 0, "x0": 8.0, "x1": 32.0, "z0": -28.0, "z1": -6.0, "kind": "room", "desc": "Quiròfan de l'ala est, al costat de la recepció."},
	{"name": "Recepció", "floor": 0, "x0": 8.0, "x1": 32.0, "z0": -6.0, "z1": 14.0, "icon": "hospital", "kind": "room", "desc": "Recepció de l'hospital, entre el quiròfan i la sala d'espera."},
	{"name": "Sala d'espera", "floor": 0, "x0": 8.0, "x1": 20.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Sala d'espera de l'ala sud-est."},
	{"name": "Magatzem est", "floor": 0, "x0": 20.0, "x1": 32.0, "z0": 14.0, "z1": 28.0, "kind": "room", "desc": "Magatzem de l'extrem sud-est de l'hospital."},
]

# L'Hospital Central només té accessible la planta baixa. L'escala cap a la
# planta 1 existeix, però el desprendiment la talla; els ascensors no funcionen.
const HOSPITAL_STAIRS: Array = [
	{"floor": 0, "x0": -8.0, "x1": -4.2, "z0": -2.5, "z1": 7.5, "label": "Escala tallada ▲", "desc": "Escala cap a la planta superior, tallada pel desprendiment."},
]

# --- Plànol de El Raso (poble exterior) --------------------------------------
# Coordenades de `scripts/raso_world.gd`. Els interiors dels edificis són
# escenes a part i no formen part d'aquest plànol: aquí només hi ha els
# exteriors, els carrers i la plaça.
# Només els punts d'interès reals porten etiqueta. Els carrers, l'esplanada i
# els barris de cases (les cases dels NPC no són punts d'interès) es dibuixen
# sense text. `label` pot ser `false` o un text curt alternatiu.
const RASO_ROOMS: Array = [
	{"name": "Hospital General", "floor": 0, "x0": -36.0, "x1": 24.0, "z0": -96.0, "z1": -72.0, "icon": "hospital", "kind": "building", "desc": "Hospital General de El Raso, a l'extrem nord del poble."},
	{"name": "Aparcament de l'Hospital", "floor": 0, "x0": -24.0, "x1": 16.0, "z0": -72.0, "z1": -56.0, "label": "Aparcament", "kind": "plaza", "desc": "Aparcament de l'hospital, entre el passeig i el carrer."},
	{"name": "Passeig de l'Hospital", "floor": 0, "x0": -20.0, "x1": 8.0, "z0": -56.0, "z1": -30.0, "label": false, "kind": "street", "desc": "Passeig que baixa de l'hospital fins a la plaça."},
	{"name": "Passeig de l'Església", "floor": 0, "x0": -66.0, "x1": -38.0, "z0": -36.0, "z1": -30.0, "label": false, "kind": "street", "desc": "Passeig entre la plaça i l'església."},
	{"name": "Accés a l'Aparcament", "floor": 0, "x0": -66.0, "x1": -24.0, "z0": -67.0, "z1": -58.0, "label": false, "kind": "street", "desc": "Accés lateral a l'aparcament des de l'oest."},
	{"name": "Església", "floor": 0, "x0": -38.0, "x1": -20.0, "z0": -54.0, "z1": -32.0, "icon": "church", "kind": "building", "desc": "Església de El Raso; les catacumbes són darrere de l'altar."},
	{"name": "Ajuntament", "floor": 0, "x0": 8.0, "x1": 30.0, "z0": -54.0, "z1": -32.0, "icon": "town_hall", "kind": "building", "desc": "Ajuntament de El Raso, seu de l'Alcalde."},
	{"name": "Plaça Major", "floor": 0, "x0": -34.0, "x1": 34.0, "z0": -30.0, "z1": 22.0, "icon": "plaza", "kind": "plaza", "desc": "Plaça Major, el centre del poble."},
	{"name": "Passeig del Sud", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": 22.0, "z1": 42.5, "label": false, "kind": "street", "desc": "Passeig que surt de la plaça cap al Carrer Major."},
	{"name": "Carrer Major", "floor": 0, "x0": -7.0, "x1": 7.0, "z0": 42.5, "z1": 76.0, "label": false, "kind": "street", "desc": "Carrer Major, que porta cap a ponent i cap a les cases."},
	{"name": "Motel", "floor": 0, "x0": 34.0, "x1": 60.0, "z0": -10.0, "z1": 24.0, "icon": "motel", "kind": "building", "desc": "Motel de El Raso, a llevant de la plaça."},
	{"name": "Mercat (antiga gasolinera)", "floor": 0, "x0": 30.0, "x1": 60.0, "z0": 26.0, "z1": 50.0, "label": "Mercat", "icon": "market", "kind": "building", "desc": "Mercat del poble, instal·lat a l'antiga gasolinera."},
	{"name": "Casa ranchera de Paco", "floor": 0, "x0": 60.0, "x1": 82.0, "z0": 6.0, "z1": 54.0, "label": "Casa ranchera", "icon": "house", "kind": "building", "desc": "Casa i explotació ramadera de Paco, a llevant del mercat."},
	{"name": "Barri de cases (oest)", "floor": 0, "x0": -50.0, "x1": -38.0, "z0": -30.0, "z1": 48.0, "label": false, "kind": "terrain", "desc": "Barri de cases del costat de ponent."},
	{"name": "Barri de cases (sud)", "floor": 0, "x0": -50.0, "x1": 36.0, "z0": 50.0, "z1": 64.0, "label": false, "kind": "terrain", "desc": "Barri de cases del costat de migdia."},
	{"name": "Barri de cases (est)", "floor": 0, "x0": 38.0, "x1": 50.0, "z0": 50.0, "z1": 72.0, "label": false, "kind": "terrain", "desc": "Barri de cases del costat de llevant."},
	{"name": "Esplanada industrial", "floor": 0, "x0": -62.0, "x1": 62.0, "z0": 72.0, "z1": 80.0, "label": false, "kind": "plaza", "desc": "Esplanada oberta davant de les tres fàbriques."},
	{"name": "Fàbrica Conserves del Mar", "floor": 0, "x0": -59.0, "x1": -29.0, "z0": 80.0, "z1": 100.0, "label": "Conserves", "icon": "factory", "kind": "building", "desc": "Fàbrica de conserves del polígon, a ponent."},
	{"name": "Fàbrica Hierros del Mar", "floor": 0, "x0": -15.0, "x1": 15.0, "z0": 80.0, "z1": 100.0, "label": "Hierros", "icon": "factory", "kind": "building", "desc": "Fàbrica metal·lúrgica del polígon, al centre."},
	{"name": "Fàbrica Textiles Ruiz", "floor": 0, "x0": 29.0, "x1": 59.0, "z0": 80.0, "z1": 100.0, "label": "Textiles", "icon": "factory", "kind": "building", "desc": "Fàbrica tèxtil del polígon, a llevant."},
	{"name": "Camí de la platja", "floor": 0, "x0": 34.0, "x1": 84.0, "z0": -36.0, "z1": -26.0, "label": "Platja", "icon": "beach", "kind": "street", "desc": "Camí que surt del poble cap a la Platja del Naufragi."},
	{"name": "Enllaç oest", "floor": 0, "x0": -75.0, "x1": -65.0, "z0": -58.0, "z1": 47.0, "label": false, "kind": "street", "desc": "Via exterior que voreja el poble per ponent."},
	{"name": "Tram sud de l'enllaç oest", "floor": 0, "x0": -66.0, "x1": -7.0, "z0": 42.0, "z1": 51.0, "label": false, "kind": "street", "desc": "Tram sud de l'enllaç oest, darrere de les cases."},
	{"name": "Carretera de Ciudad Caos", "floor": 0, "x0": 62.0, "x1": 82.0, "z0": 72.0, "z1": 80.0, "label": "Ciudad Caos", "kind": "street", "desc": "Carretera que surt del polígon cap a Ciudad Caos."},
	{"name": "Accés a les fàbriques", "floor": 0, "x0": 7.0, "x1": 29.0, "z0": 67.0, "z1": 80.0, "label": false, "kind": "street", "desc": "Accés a les tres fàbriques des de l'esplanada."},
	{"name": "Camí de les fàbriques", "floor": 0, "x0": 19.5, "x1": 28.5, "z0": 80.0, "z1": 104.0, "label": false, "kind": "street", "desc": "Camí que puja entre les fàbriques."},
	{"name": "Camí del camp", "floor": 0, "x0": -84.0, "x1": -8.0, "z0": 63.0, "z1": 70.0, "label": "Camp", "icon": "camp", "kind": "street", "desc": "Camí de terra que surt del poble cap al Camp dels Vàndalos."},
]

# --- Plànol del Camp dels Vàndalos (interior) --------------------------------
# Coordenades de `scripts/camp_terrain.gd` i `scripts/camp_interior.gd`
# (bosc de X -44..44 i Z -55..56; clariana oval al centre i camí de terra).
const CAMP_VANDALS_ROOMS: Array = [
	{"name": "Camp dels Vàndalos", "floor": 0, "x0": -27.0, "x1": 27.0, "z0": -35.0, "z1": 19.0, "label": "Camp", "icon": "camp", "kind": "terrain", "desc": "Clariana central del camp dels Vàndalos."},
	{"name": "Camí del bosc", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": 19.0, "z1": 55.0, "label": false, "kind": "street", "desc": "Camí del bosc que entra al camp pel sud."},
	{"name": "Torre de guaita", "floor": 0, "x0": 3.0, "x1": 9.5, "z0": 10.5, "z1": 16.5, "label": "Torre", "icon": "tower", "kind": "building", "desc": "Torre de guaita des de la qual es controla el camp."},
	{"name": "Tugurio de la droga", "floor": 0, "x0": -21.0, "x1": -8.0, "z0": -22.0, "z1": -8.0, "label": "Tugurio", "kind": "building", "desc": "Tugurio de la droga, a l'oest del camp."},
	{"name": "Clos de baralles", "floor": 0, "x0": 6.5, "x1": 16.5, "z0": -12.0, "z1": -2.0, "label": "Clos", "icon": "arena", "kind": "building", "desc": "Clos de baralles, a l'est de la foguera."},
	{"name": "Tron del líder", "floor": 0, "x0": -11.0, "x1": 10.0, "z0": -32.0, "z1": -21.0, "label": "Tron", "icon": "palace", "kind": "building", "desc": "Tron del líder, al fons del camp."},
	{"name": "Foguera central", "floor": 0, "x0": -4.0, "x1": 7.0, "z0": -9.0, "z1": 1.0, "label": false, "kind": "terrain", "desc": "Foguera central del camp."},
	{"name": "Tendes", "floor": 0, "x0": -17.0, "x1": -6.0, "z0": -1.0, "z1": 9.0, "label": false, "icon": "tent", "kind": "terrain", "desc": "Tendes de campament, a l'oest de la foguera."},
]

# --- Plànol del clavegueram de El Raso (interior) ----------------------------
# Coordenades de `scripts/clavegueram_world.gd` (X −26..+26, Z −36..+32) i
# de les sales laterals de `scripts/clavegueram_chambers.gd`.
const CLAVEGUERAM_ROOMS: Array = [
	{"name": "Boca del clavegueram", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": 24.0, "z1": 32.0, "kind": "corridor", "desc": "Boca d'entrada al clavegueram, al sud."},
	{"name": "Galeria principal nord", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": 0.0, "z1": 24.0, "kind": "corridor", "desc": "Galeria principal nord, entre la boca i el creuament."},
	{"name": "Galeria principal sud", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": -30.0, "z1": 0.0, "kind": "corridor", "desc": "Galeria principal sud, cap a la sala de decantació."},
	{"name": "Sala de manteniment", "floor": 0, "x0": 5.0, "x1": 13.0, "z0": 15.0, "z1": 23.0, "kind": "room", "desc": "Sala de manteniment de les canonades."},
	{"name": "Magatzem de neteja", "floor": 0, "x0": -13.0, "x1": -5.0, "z0": 6.0, "z1": 14.0, "kind": "room", "desc": "Magatzem de neteja, a l'oest de la galeria."},
	{"name": "Sala de decantació", "floor": 0, "x0": -5.0, "x1": 5.0, "z0": -36.0, "z1": -30.0, "kind": "room", "desc": "Sala de decantació, al fons sud."},
	{"name": "Galeria de bombes (est)", "floor": 0, "x0": 5.0, "x1": 26.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria de bombes de l'ala est."},
	{"name": "Túnel de ventilació", "floor": 0, "x0": 23.0, "x1": 26.0, "z0": -1.5, "z1": 1.5, "kind": "corridor", "desc": "Túnel de ventilació, a l'extrem est."},
	{"name": "Galeria oest (enderroc)", "floor": 0, "x0": -26.0, "x1": -5.0, "z0": -22.0, "z1": -14.0, "kind": "rubble", "desc": "Galeria oest, enrunada i sense sortida."},
]

# --- Plànol del búnker secret de l'Inhibidor --------------------------------
# Coordenades de `scripts/bunker_world.gd` (X −18..+18, Z −28..+16).
const BUNKER_ROOMS: Array = [
	{"name": "Túnel de ventilació", "floor": 0, "x0": -2.0, "x1": 2.0, "z0": 8.0, "z1": 16.0, "kind": "corridor", "desc": "Túnel de ventilació que dona accés al búnquer."},
	{"name": "Vestíbul de seguretat", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -6.0, "z1": 8.0, "kind": "room", "desc": "Vestíbul de seguretat, darrere del túnel."},
	{"name": "Passadís de control", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -12.0, "z1": -6.0, "kind": "corridor", "desc": "Passadís de control entre el vestíbul i la sala de control."},
	{"name": "Sala de control", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -28.0, "z1": -12.0, "icon": "bunker", "kind": "room", "desc": "Sala de control principal del búnquer."},
	{"name": "Magatzem", "floor": 0, "x0": -18.0, "x1": -8.0, "z0": -6.0, "z1": 6.0, "kind": "room", "desc": "Magatzem del búnquer, a l'oest del vestíbul."},
	{"name": "Sala de generadors", "floor": 0, "x0": 8.0, "x1": 18.0, "z0": -6.0, "z1": 6.0, "kind": "room", "desc": "Sala de generadors, a l'est del vestíbul."},
]

# --- Plànol del Motel de El Raso (interior) ----------------------------------
# Coordenades de `scripts/motel_world.gd` i `scripts/motel_upper_floor.gd`
# (X −18..15, Z −14..14) en dues plantes. Planta baixa: recepció a l'oest,
# passadís central i habitacions 1..6 (la 3 és d'en Jonatan). Planta alta: replà
# sobre la recepció amb l'escala interior al racó nord-oest i la porta del
# balcó, passadís i habitacions 7..12.
const MOTEL_ROOMS: Array = [
	{"name": "Recepció", "floor": 0, "x0": -18.0, "x1": -6.0, "z0": -14.0, "z1": 14.0, "icon": "motel", "kind": "room", "desc": "Recepció del motel, a ponent; l'escala puja al replà de la planta alta."},
	{"name": "Passadís", "floor": 0, "x0": -6.0, "x1": 15.0, "z0": -3.0, "z1": 3.0, "kind": "corridor", "desc": "Passadís de la planta baixa, amb les habitacions 1 a 6."},
	{"name": "Habitació 1", "floor": 0, "x0": -6.0, "x1": 1.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 1 de la planta baixa."},
	{"name": "Habitació 2", "floor": 0, "x0": 1.0, "x1": 8.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 2 de la planta baixa."},
	{"name": "Habitació 3 (Jonatan)", "floor": 0, "x0": 8.0, "x1": 15.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 3 de la planta baixa, al fons del passadís (hi és en Jonatan)."},
	{"name": "Habitació 4", "floor": 0, "x0": -6.0, "x1": 1.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 4 de la planta baixa."},
	{"name": "Habitació 5", "floor": 0, "x0": 1.0, "x1": 8.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 5 de la planta baixa."},
	{"name": "Habitació 6", "floor": 0, "x0": 8.0, "x1": 15.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 6 de la planta baixa."},
	{"name": "Replà de l'escala", "floor": 1, "x0": -18.0, "x1": -6.0, "z0": -14.0, "z1": 14.0, "kind": "corridor", "desc": "Replà de l'escala a la planta alta, sobre la recepció."},
	{"name": "Passadís (planta alta)", "floor": 1, "x0": -6.0, "x1": 15.0, "z0": -3.0, "z1": 3.0, "kind": "corridor", "desc": "Passadís de la planta alta, amb les habitacions 7 a 12."},
	{"name": "Habitació 7", "floor": 1, "x0": -6.0, "x1": 1.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 7 de la planta alta."},
	{"name": "Habitació 8", "floor": 1, "x0": 1.0, "x1": 8.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 8 de la planta alta."},
	{"name": "Habitació 9", "floor": 1, "x0": 8.0, "x1": 15.0, "z0": 3.0, "z1": 14.0, "kind": "room", "desc": "Habitació 9 de la planta alta."},
	{"name": "Habitació 10", "floor": 1, "x0": -6.0, "x1": 1.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 10 de la planta alta."},
	{"name": "Habitació 11", "floor": 1, "x0": 1.0, "x1": 8.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 11 de la planta alta."},
	{"name": "Habitació 12", "floor": 1, "x0": 8.0, "x1": 15.0, "z0": -14.0, "z1": -3.0, "kind": "room", "desc": "Habitació 12 de la planta alta."},
]

const MOTEL_VOID := {"x0": -18.0, "x1": -11.9, "z0": -14.0, "z1": -11.25}

const MOTEL_STAIRS: Array = [
	{"floor": 0, "x0": -18.0, "x1": -11.9, "z0": -14.0, "z1": -11.25, "label": "Escala ▲", "desc": "Escala interior que puja al replà de la planta alta.", "to": 1},
	{"floor": 1, "x0": -18.0, "x1": -11.9, "z0": -14.0, "z1": -11.25, "label": "Escala ▼", "desc": "Escala que baixa al vestíbul de la recepció.", "to": 0},
]

# --- Plànol de l'església de El Raso (interior) -------------------------------
# Coordenades de `scripts/esglesia_world.gd` (X −12..+12, Z −16..+16).
# La nau central i el presbiteri són al mig; les naus laterals i la sagristia
# queden als costats. La porta de les catacumbes és al darrere de l'altar.
const ESGLESIA_ROOMS: Array = [
	{"name": "Entrada", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": 12.0, "z1": 16.0, "kind": "corridor", "desc": "Entrada de l'església, al sud."},
	{"name": "Nau central", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -8.0, "z1": 12.0, "icon": "church", "kind": "room", "desc": "Nau central de l'església."},
	{"name": "Presbiteri", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -16.0, "z1": -8.0, "kind": "room", "desc": "Presbiteri, amb l'altar; al darrere hi ha la porta de les catacumbes."},
	{"name": "Nau lateral oest", "floor": 0, "x0": -12.0, "x1": -8.0, "z0": -10.0, "z1": 10.0, "kind": "room", "desc": "Nau lateral de ponent."},
	{"name": "Nau lateral est", "floor": 0, "x0": 8.0, "x1": 12.0, "z0": -10.0, "z1": 10.0, "kind": "room", "desc": "Nau lateral de llevant."},
	{"name": "Capella del Santíssim", "floor": 0, "x0": -12.0, "x1": -8.0, "z0": -16.0, "z1": -10.0, "kind": "room", "desc": "Capella del Santíssim, a ponent del presbiteri."},
	{"name": "Sagristia", "floor": 0, "x0": 8.0, "x1": 12.0, "z0": -16.0, "z1": -10.0, "kind": "room", "desc": "Sagristia, a llevant del presbiteri."},
]

# --- Plànol de les catacumbes de l'església (interior) -----------------------
# Coordenades de `scripts/catacumbes_world.gd` (X −13..+13, Z −21..+29).
const CATACUMBES_ROOMS: Array = [
	{"name": "Escala de l'església", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": 20.0, "z1": 28.0, "kind": "stairs", "desc": "Escala que baixa de l'església a les catacumbes."},
	{"name": "Galeria central", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": -8.0, "z1": 20.0, "kind": "corridor", "desc": "Galeria central de les catacumbes."},
	{"name": "Cripta dels capellans", "floor": 0, "x0": -13.0, "x1": -3.0, "z0": 2.0, "z1": 12.0, "kind": "room", "desc": "Cripta dels capellans, a l'oest de la galeria."},
	{"name": "Osari", "floor": 0, "x0": 3.0, "x1": 13.0, "z0": 2.0, "z1": 12.0, "kind": "room", "desc": "Osari, a l'est de la galeria."},
	{"name": "Cambra dels màrtirs", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": -20.0, "z1": -8.0, "kind": "room", "desc": "Cambra dels màrtirs, al fons de la galeria."},
]

# --- Plànols de les tres fàbriques bessones del polígon (interiors) ----------
# Coordenades de `scripts/factory_world.gd` i `scripts/factory_layout.gd`
# (X −14,75..+14,75, Z −9,75..+9,75). Les tres comparteixen la franja de
# serveis del nord (oficina, vestidor, moll i sala tècnica) i la nau gran del
# sud; només canvien els noms de la sala tècnica i de la nau de producció.
# Cada fàbrica canvia els dos noms que la identifiquen; la resta de zones és
# idèntica. Així el mapa no repeteix cinc sales per cada nau.
const FACTORY_CONSERVES_ROOMS := [
	{"name": "Oficina d'entrada", "floor": 0, "x0": -14.75, "x1": -9.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Oficina d'entrada de la fàbrica, al nord-oest."},
	{"name": "Vestidor", "floor": 0, "x0": -9.0, "x1": -4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Vestidor del personal."},
	{"name": "Moll de càrrega", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Moll de càrrega, al centre de la franja de serveis."},
	{"name": "Cambra freda", "floor": 0, "x0": 4.0, "x1": 14.75, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Cambra freda de la fàbrica de conserves."},
	{"name": "Nau d'enllaunat", "floor": 0, "x0": -14.75, "x1": 14.75, "z0": -5.0, "z1": 9.75, "icon": "factory", "kind": "room", "desc": "Nau gran de producció i enllaunat."},
]

const FACTORY_HIERROS_ROOMS := [
	{"name": "Oficina d'entrada", "floor": 0, "x0": -14.75, "x1": -9.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Oficina d'entrada de la fàbrica, al nord-oest."},
	{"name": "Vestidor", "floor": 0, "x0": -9.0, "x1": -4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Vestidor del personal."},
	{"name": "Moll de càrrega", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Moll de càrrega, al centre de la franja de serveis."},
	{"name": "Tall de ferro", "floor": 0, "x0": 4.0, "x1": 14.75, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Tall de ferro de la fàbrica metal·lúrgica."},
	{"name": "Nau de forja", "floor": 0, "x0": -14.75, "x1": 14.75, "z0": -5.0, "z1": 9.75, "icon": "factory", "kind": "room", "desc": "Nau gran de forja."},
]

const FACTORY_TEXTILES_ROOMS := [
	{"name": "Oficina d'entrada", "floor": 0, "x0": -14.75, "x1": -9.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Oficina d'entrada de la fàbrica, al nord-oest."},
	{"name": "Vestidor", "floor": 0, "x0": -9.0, "x1": -4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Vestidor del personal."},
	{"name": "Moll de càrrega", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Moll de càrrega, al centre de la franja de serveis."},
	{"name": "Tintoreria", "floor": 0, "x0": 4.0, "x1": 14.75, "z0": -9.75, "z1": -5.0, "kind": "room", "desc": "Tintoreria de la fàbrica tèxtil."},
	{"name": "Nau de telers", "floor": 0, "x0": -14.75, "x1": 14.75, "z0": -5.0, "z1": 9.75, "icon": "factory", "kind": "room", "desc": "Nau gran dels telers."},
]

# --- Plànol de les cases dels veïns de El Raso (interior reutilitzable) --------
# Coordenades de `scripts/casa_raso_layout.gd` (X −7,2..+7,2, Z −6,2..+6,2).
# Totes les cases comparteixen aquesta planta: menjador al sud, cuina al
# nord-oest i habitació al nord-est.
const CASA_RASO_ROOMS: Array = [
	{"name": "Menjador", "floor": 0, "x0": -7.2, "x1": 7.2, "z0": 0.0, "z1": 6.2, "kind": "room", "desc": "Menjador de la casa, al sud."},
	{"name": "Cuina", "floor": 0, "x0": -7.2, "x1": 0.0, "z0": -6.2, "z1": 0.0, "kind": "room", "desc": "Cuina de la casa, al nord-oest."},
	{"name": "Habitació", "floor": 0, "x0": 0.0, "x1": 7.2, "z0": -6.2, "z1": 0.0, "kind": "room", "desc": "Habitació de la casa, al nord-est."},
]

# --- Plànol de l'Ajuntament de El Raso (interior, 4 plantes) ------------------
# Coordenades de `scripts/ajuntament_world.gd` (X −10..+10, Z −9..+9). El buit
# central (atri) és obert de la planta primera cap amunt i l'escala ocupa
# l'ala oest.
const AJUNTAMENT_ROOMS: Array = [
	# ---- Planta baixa (0) ----
	{"name": "Vestíbul", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Vestíbul de l'ajuntament, davant del carrer."},
	{"name": "Hall central", "floor": 0, "x0": -3.0, "x1": 3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Hall central, sota l'atri."},
	{"name": "Oficina de registre", "floor": 0, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Oficina de registre municipal."},
	{"name": "Sala de plens", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "kind": "room", "desc": "Sala de plens, al fons de la planta baixa."},
	# ---- Planta primera (1) ----
	{"name": "Secretaria", "floor": 1, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "kind": "room", "desc": "Secretaria municipal, al fons de la primera planta."},
	{"name": "Galeria oest (1a)", "floor": 1, "x0": -5.9, "x1": -3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria oest de la planta primera, vora l'atri."},
	{"name": "Despatx de regidors", "floor": 1, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Despatx dels regidors, a l'est de l'atri."},
	{"name": "Sala de reunions", "floor": 1, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Sala de reunions de la primera planta."},
	# ---- Planta segona (2) ----
	{"name": "Biblioteca municipal", "floor": 2, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "kind": "room", "desc": "Biblioteca municipal, al fons de la segona planta."},
	{"name": "Galeria oest (2a)", "floor": 2, "x0": -5.9, "x1": -3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria oest de la planta segona, vora l'atri."},
	{"name": "Oficina d'urbanisme", "floor": 2, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Oficina d'urbanisme, a l'est de l'atri."},
	{"name": "Sala d'exposicions", "floor": 2, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Sala d'exposicions de la segona planta."},
	# ---- Planta tercera (3), la de dalt de tot ----
	{"name": "Despatx de l'Alcalde", "floor": 3, "x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": -4.0, "icon": "town_hall", "kind": "room", "desc": "Despatx de l'Alcalde, al fons de la planta de dalt."},
	{"name": "Galeria oest (3a)", "floor": 3, "x0": -5.9, "x1": -3.0, "z0": -4.0, "z1": 4.0, "kind": "corridor", "desc": "Galeria oest de la tercera planta, vora l'atri."},
	{"name": "Antesala de l'Alcalde", "floor": 3, "x0": 3.0, "x1": 10.0, "z0": -4.0, "z1": 4.0, "kind": "room", "desc": "Antesala del despatx de l'Alcalde."},
	{"name": "Sala de descans", "floor": 3, "x0": -10.0, "x1": 10.0, "z0": 4.0, "z1": 9.0, "kind": "room", "desc": "Sala de descans de la planta de dalt."},
]

const AJUNTAMENT_VOID := {"x0": -3.0, "x1": 3.0, "z0": -4.0, "z1": 4.0}

const AJUNTAMENT_STAIRS: Array = [
	{"floor": 0, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↑", "desc": "Escala que puja de la planta baixa a la primera.", "to": 1},
	{"floor": 1, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↕", "desc": "Escala entre la primera i la segona planta, a l'ala oest de l'atri.", "to": 2},
	{"floor": 2, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↕", "desc": "Escala entre la segona i la tercera planta, a l'ala oest de l'atri.", "to": 3},
	{"floor": 3, "x0": -9.9, "x1": -5.9, "z0": -4.4, "z1": 0.6, "label": "Escala ↓", "desc": "Escala que baixa de la planta de dalt.", "to": 2},
]

# --- Plànol de la Platja del Naufragi (exterior) -----------------------------
# Coordenades de `scripts/platja_naufragi_world.gd`: el camí baixa de Z 78 a
# Z 10 entre penyasegats (X −7..+15) i la cala s'obre de Z −24 a Z 12. El buc
# encallat ocupa la meitat est de la cala i el far és al promontori oest.
const PLATJA_ROOMS: Array = [
	{"name": "Mar", "floor": 0, "x0": -56.0, "x1": 56.0, "z0": -38.0, "z1": -22.0, "label": "Mar", "kind": "water", "desc": "El mar, al sud de la cala."},
	{"name": "Cala del Naufragi", "floor": 0, "x0": -48.0, "x1": 48.0, "z0": -24.0, "z1": 12.0, "label": "Cala", "icon": "beach", "kind": "sand", "desc": "Sorra de la cala del Naufragi."},
	{"name": "Naufragi", "floor": 0, "x0": 4.0, "x1": 30.0, "z0": -24.0, "z1": 6.0, "label": "Naufragi", "icon": "shipwreck", "kind": "building", "desc": "Buc del vaixell encallat a la cala."},
	{"name": "Far", "floor": 0, "x0": -48.0, "x1": -30.0, "z0": -38.0, "z1": -22.0, "label": "Far", "icon": "lighthouse", "kind": "building", "desc": "Far del promontori oest."},
	{"name": "Embarcador", "floor": 0, "x0": -25.5, "x1": -18.5, "z0": -38.0, "z1": -13.5, "label": "Embarcador", "icon": "anchor", "kind": "building", "desc": "Embarcador de la Confraria, a ponent."},
	{"name": "Caseta de la costa", "floor": 0, "x0": -32.0, "x1": -22.0, "z0": -2.0, "z1": 6.5, "label": "Caseta", "icon": "house", "kind": "building", "desc": "Caseta de la Confraria, a la vora del camí."},
	{"name": "Camí de la costa", "floor": 0, "x0": -7.0, "x1": 15.0, "z0": 10.0, "z1": 80.0, "kind": "street", "desc": "Camí que baixa del poble fins a la cala."},
]

# --- Plànol de Ciudad Caos · El Arrabal (exterior) ---------------------------
# Coordenades de `scripts/caos_arrabal_world.gd` (X −44..+44, Z −38..+46).
# El jugador arriba pel sud (Control de la Carretera) i camina cap al nord:
# el mercat queda a l'oest, les barraques a l'est i la posada al nord-est.
const CAOS_ARRABAL_ROOMS: Array = [
	{"name": "Control de la Carretera", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": 32.0, "z1": 46.0, "label": "Control", "icon": "gate", "kind": "building", "desc": "Control d'accés a Ciudad Caos, al sud."},
	{"name": "Carrer de la Carretera", "floor": 0, "x0": -8.0, "x1": 8.0, "z0": 22.0, "z1": 32.0, "label": false, "kind": "street", "desc": "Carrer que puja del control cap al mercat."},
	{"name": "Mercado de la Chapa", "floor": 0, "x0": -34.0, "x1": 4.0, "z0": -8.0, "z1": 22.0, "label": "Mercado", "icon": "market", "kind": "building", "desc": "Mercado de la Chapa, a l'oest."},
	{"name": "Cobertizo", "floor": 0, "x0": -44.0, "x1": -34.0, "z0": -8.0, "z1": 18.0, "label": "Cobertizo", "icon": "house", "kind": "building", "desc": "Cobertizo, al costat de ponent del mercat."},
	{"name": "Plaza del Arrabal", "floor": 0, "x0": 4.0, "x1": 16.0, "z0": -12.0, "z1": 24.0, "label": false, "icon": "plaza", "kind": "plaza", "desc": "Plaça del Arrabal, al centre."},
	{"name": "Barracas del Barranco", "floor": 0, "x0": 16.0, "x1": 44.0, "z0": -12.0, "z1": 24.0, "label": "Barracas", "icon": "tent", "kind": "building", "desc": "Barracas del Barranco, a l'est."},
	{"name": "Posada", "floor": 0, "x0": 4.0, "x1": 30.0, "z0": -38.0, "z1": -12.0, "label": "Posada", "icon": "motel", "kind": "building", "desc": "Posada del Arrabal, al nord-est."},
	{"name": "Paso al Casco Viejo", "floor": 0, "x0": -4.0, "x1": 4.0, "z0": -38.0, "z1": -8.0, "label": false, "kind": "street", "desc": "Pas que surt cap al Casco Viejo."},
]

# --- Plànol de Ciudad Caos · El Casco Viejo (exterior, Fase 2) ---------------
# Coordenades de `scripts/caos_casco_world.gd` (X −44..+44, Z −42..+44).
# Portal sud des d'El Arrabal, plaça del Cardenal al centre, catedral al nord,
# Palacio Episcopal a ponent, Hospital de la Caridad a llevant, El Coso al
# nord-est, Adoberías a sud-oest i el pas tallat a l'Ensanche a l'oest.
const CAOS_CASCO_ROOMS: Array = [
	{"name": "Portal del Casco", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": 30.0, "z1": 44.0, "label": "Portal", "icon": "gate", "kind": "building", "desc": "Portal sud del Casco Viejo."},
	{"name": "Calle Mayor", "floor": 0, "x0": -6.0, "x1": 6.0, "z0": 20.0, "z1": 30.0, "label": false, "kind": "street", "desc": "Carrer que puja del portal cap a la plaça."},
	{"name": "Plaza del Cardenal", "floor": 0, "x0": -20.0, "x1": 20.0, "z0": -10.0, "z1": 20.0, "label": "Plaza", "icon": "plaza", "kind": "plaza", "desc": "Plaça del Cardenal, centre del Casco Viejo."},
	{"name": "Atrio de la Catedral", "floor": 0, "x0": -20.0, "x1": 20.0, "z0": -26.0, "z1": -10.0, "label": false, "kind": "plaza", "desc": "Atri davant de la catedral."},
	{"name": "Catedral de Santa María", "floor": 0, "x0": -14.0, "x1": 14.0, "z0": -42.0, "z1": -26.0, "label": "Catedral", "icon": "church", "kind": "building", "desc": "Catedral de Santa María, al nord."},
	{"name": "Palacio Episcopal", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": -34.0, "z1": -10.0, "label": "Palacio Episcopal", "icon": "palace", "kind": "building", "desc": "Palacio Episcopal, a ponent."},
	{"name": "Paso al Ensanche", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": -10.0, "z1": 2.0, "label": false, "kind": "street", "desc": "Pas oest cap a l'Ensanche."},
	{"name": "Calle de las Adoberías", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": 2.0, "z1": 8.0, "label": false, "kind": "street", "desc": "Carrer de les adoberies."},
	{"name": "Barrio de las Adoberías", "floor": 0, "x0": -44.0, "x1": -20.0, "z0": 8.0, "z1": 34.0, "label": "Adoberías", "icon": "factory", "kind": "terrain", "desc": "Barri de les adoberies, al sud-oest."},
	{"name": "Hospital de la Caridad", "floor": 0, "x0": 20.0, "x1": 44.0, "z0": -6.0, "z1": 14.0, "label": "Hospital de la Caridad", "icon": "hospital", "kind": "building", "desc": "Hospital de la Caridad, a llevant."},
	{"name": "Calle del Coso", "floor": 0, "x0": 20.0, "x1": 44.0, "z0": -12.0, "z1": -6.0, "label": false, "kind": "street", "desc": "Carrer que porta a El Coso."},
	{"name": "El Coso", "floor": 0, "x0": 16.0, "x1": 44.0, "z0": -42.0, "z1": -12.0, "label": "El Coso", "icon": "arena", "kind": "building", "desc": "El Coso, al nord-est."},
]

# --- Plànol de l'Hospital de la Caridad (interior, Fase 2) -------------------
const CAOS_CARIDAD_ROOMS: Array = [
	{"name": "Rebedor", "floor": 0, "x0": -7.0, "x1": -4.0, "z0": -2.0, "z1": 2.0, "label": "Rebedor", "kind": "room", "desc": "Rebedor de l'hospital de la Caridad."},
	{"name": "Nau de la Caritat", "floor": 0, "x0": -4.0, "x1": 7.0, "z0": -6.0, "z1": 6.0, "label": "Hospital de la Caridad", "icon": "hospital", "kind": "room", "desc": "Nau de l'hospital de la Caridad."},
]

# --- Plànol d'El Coso (interior, Fase 2) -------------------------------------
const CAOS_COSO_ROOMS: Array = [
	{"name": "Arena", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -10.0, "z1": 10.0, "label": "Arena", "icon": "arena", "kind": "sand", "desc": "Arena de El Coso, al centre."},
	{"name": "Grada Nord", "floor": 0, "x0": -16.0, "x1": 16.0, "z0": -16.0, "z1": -10.0, "label": "Grada nord", "kind": "room", "desc": "Grada nord de l'arena."},
	{"name": "Grada Oest", "floor": 0, "x0": -16.0, "x1": -10.0, "z0": -10.0, "z1": 10.0, "label": false, "kind": "room", "desc": "Grada de ponent de l'arena."},
	{"name": "Grada Est", "floor": 0, "x0": 10.0, "x1": 16.0, "z0": -10.0, "z1": 10.0, "label": false, "kind": "room", "desc": "Grada de llevant de l'arena."},
	{"name": "Entrada", "floor": 0, "x0": -2.0, "x1": 2.0, "z0": 10.0, "z1": 16.0, "label": "Entrada", "kind": "corridor", "desc": "Entrada de El Coso, al sud."},
	{"name": "Grada Sud Oest", "floor": 0, "x0": -16.0, "x1": -2.0, "z0": 10.0, "z1": 16.0, "label": false, "kind": "room", "desc": "Grada sud-oest de l'arena."},
	{"name": "Grada Sud Est", "floor": 0, "x0": 2.0, "x1": 16.0, "z0": 10.0, "z1": 16.0, "label": false, "kind": "room", "desc": "Grada sud-est de l'arena."},
]

# --- Plànol d'El Ensanche (exterior, Fase 3) ---------------------------------
# Coordenades de `scripts/caos_ensanche_world.gd` (X −44..+44, Z −44..+44).
# Portal de ponent des del Casco, plaça de la Reconstrucció al centre,
# Embaixada al nord, Casa de Canvi a llevant, Tecnat al nord-est i blocs
# inacabats als costats; pas tallat a La Estación al sud.
const CAOS_ENSANCHE_ROOMS: Array = [
	{"name": "Portal del Ensanche", "floor": 0, "x0": -44.0, "x1": -32.0, "z0": -8.0, "z1": 8.0, "label": "Portal", "icon": "gate", "kind": "building", "desc": "Portal de ponent de l'Ensanche."},
	{"name": "Avenida de la Reconstrucción", "floor": 0, "x0": -32.0, "x1": -18.0, "z0": -8.0, "z1": 8.0, "label": false, "kind": "street", "desc": "Avinguda que duu del portal a la plaça."},
	{"name": "Plaza de la Reconstrucción", "floor": 0, "x0": -18.0, "x1": 18.0, "z0": -16.0, "z1": 16.0, "label": "Plaza de la Reconstrucción", "icon": "plaza", "kind": "plaza", "desc": "Plaça de la Reconstrucció, centre de l'Ensanche."},
	{"name": "Paseo de la Embajada", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -28.0, "z1": -16.0, "label": false, "kind": "street", "desc": "Passeig cap a l'Embaixada."},
	{"name": "Embajada de la CdE", "floor": 0, "x0": -16.0, "x1": 16.0, "z0": -44.0, "z1": -28.0, "label": "Embajada de la CdE", "icon": "palace", "kind": "building", "desc": "Embajada de la Confederació de l'Ebre, al nord."},
	{"name": "Casa de Cambio", "floor": 0, "x0": 18.0, "x1": 38.0, "z0": -2.0, "z1": 12.0, "label": "Casa de Cambio", "icon": "bank", "kind": "building", "desc": "Casa de Canvi, a llevant."},
	{"name": "Calle del Tecnat", "floor": 0, "x0": 18.0, "x1": 44.0, "z0": -20.0, "z1": -2.0, "label": false, "kind": "street", "desc": "Carrer del Tecnat."},
	{"name": "Delegación del Tecnat", "floor": 0, "x0": 18.0, "x1": 44.0, "z0": -36.0, "z1": -20.0, "label": "Tecnat", "icon": "factory", "kind": "building", "desc": "Delegació del Tecnat, al nord-est."},
	{"name": "Bloques Noroeste", "floor": 0, "x0": -44.0, "x1": -18.0, "z0": -44.0, "z1": -8.0, "label": "Bloques", "kind": "rubble", "desc": "Blocs inacabats del nord-oest."},
	{"name": "Calle del Ensanche Oeste", "floor": 0, "x0": -44.0, "x1": -18.0, "z0": 8.0, "z1": 20.0, "label": false, "kind": "street", "desc": "Carrer oest de l'Ensanche."},
	{"name": "Calle del Ensanche", "floor": 0, "x0": -18.0, "x1": 18.0, "z0": 16.0, "z1": 20.0, "label": false, "kind": "street", "desc": "Carrer central de l'Ensanche."},
	{"name": "Bloques Sur Oeste", "floor": 0, "x0": -44.0, "x1": -6.0, "z0": 20.0, "z1": 44.0, "label": "Bloques", "kind": "rubble", "desc": "Blocs inacabats del sud-oest."},
	{"name": "Paso a la Estación", "floor": 0, "x0": -6.0, "x1": 6.0, "z0": 20.0, "z1": 44.0, "label": false, "kind": "street", "desc": "Pas sud obert cap a La Estación."},
	{"name": "Bloques Sur Este", "floor": 0, "x0": 6.0, "x1": 44.0, "z0": 20.0, "z1": 44.0, "label": "Bloques", "kind": "rubble", "desc": "Blocs inacabats del sud-est."},
]

# --- Plànol de l'Embaixada de la CdE (interior, Fase 3) ----------------------
# --- Plànol de La Estación (exterior, Fase 4) --------------------------------
# Coordenades de `scripts/caos_estacion_world.gd` (X −44..+44, Z −44..+44).
# Edifici i accés al nord, andana i marquesina al centre, quatre vies, Mercado
# Negro a ponent, Talleres a llevant, Corrales al sud-oest i Almacén al sud-est.
const CAOS_ESTACION_ROOMS: Array = [
	{"name": "Acceso Norte", "floor": 0, "x0": -10.0, "x1": 10.0, "z0": -44.0, "z1": -34.0, "label": "Acceso", "kind": "street", "desc": "Accés nord de La Estación, des de l'Ensanche."},
	{"name": "Estación", "floor": 0, "x0": -28.0, "x1": 28.0, "z0": -34.0, "z1": -22.0, "label": "Estación", "kind": "building", "desc": "Edifici de l'Estación de Múrcia, amb pas central."},
	{"name": "Mercado Negro", "floor": 0, "x0": -44.0, "x1": -22.0, "z0": -22.0, "z1": 8.0, "label": "Mercado Negro", "kind": "market", "desc": "Mercado Negro de contraban, a ponent."},
	{"name": "Andén Principal", "floor": 0, "x0": -22.0, "x1": 24.0, "z0": -22.0, "z1": 8.0, "label": "Andén 1", "kind": "plaza", "desc": "Andana principal sota la marquesina de ferro."},
	{"name": "Talleres", "floor": 0, "x0": 24.0, "x1": 44.0, "z0": -22.0, "z1": 8.0, "label": "Talleres", "kind": "building", "desc": "Talleres de La Estación, amb banc de fabricació."},
	{"name": "Vías y Vagones", "floor": 0, "x0": -44.0, "x1": 44.0, "z0": 8.0, "z1": 30.0, "label": false, "kind": "street", "desc": "Quatre vies amb vagons i pas de vianants central."},
	{"name": "Corrales de la Horda", "floor": 0, "x0": -44.0, "x1": -10.0, "z0": 30.0, "z1": 44.0, "label": "Corrales de la Horda", "kind": "rubble", "desc": "Corrals i gàbies de la Horda, al sud-oest."},
	{"name": "Patio Sur", "floor": 0, "x0": -10.0, "x1": 16.0, "z0": 30.0, "z1": 44.0, "label": false, "kind": "street", "desc": "Pati sud entre els corrals i el magatzem."},
	{"name": "Almacén de la Estación", "floor": 0, "x0": 16.0, "x1": 44.0, "z0": 30.0, "z1": 44.0, "label": "Almacén", "kind": "building", "desc": "Magatzem de l'estació, al sud-est."},
]

# --- Plànol de l'Almacén de la Estación (interior, Fase 4) -------------------
const CAOS_ALMACEN_ROOMS: Array = [
	{"name": "Muelle de Descarga", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": -8.0, "z1": -2.0, "label": false, "kind": "corridor", "desc": "Moll de descàrrega i accés del magatzem."},
	{"name": "Nave del Almacén", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": -2.0, "z1": 8.0, "label": "Almacén de la Estación", "kind": "room", "desc": "Nau del magatzem amb prestatgeries, caixes i gàbia."},
]

const CAOS_EMBAJADA_ROOMS: Array = [
	{"name": "Vestíbulo", "floor": 0, "x0": -6.0, "x1": 6.0, "z0": 4.0, "z1": 10.0, "label": "Vestíbulo", "kind": "room", "desc": "Vestíbul de l'Embaixada de la CdE."},
	{"name": "Salón Principal", "floor": 0, "x0": -12.0, "x1": 12.0, "z0": -10.0, "z1": 4.0, "label": "Salón Principal", "icon": "palace", "kind": "room", "desc": "Saló principal de l'Embaixada."},
]

# Definicions de mapes per escena. Cada mapa té el seu nom, escena, plantes,
# límits del món, sales, escales i buits.
const MAPS := {
	"mansion": {
		"name": "Mansió del Banquet",
		"scene": "res://scenes/main.tscn",
		"floors": ["PLANTA BAIXA", "PLANTA PRIMERA"],
		"bounds": {"x0": -34.0, "x1": 34.0, "z0": -33.0, "z1": 28.0},
		"rooms": MANSION_ROOMS,
		"stairs": MANSION_STAIRS,
		"voids": {1: MANSION_VOID},
		"void_label": "Vestíbul (buit)",
	},
	"hospital": {
		"name": "Hospital Central",
		"scene": "res://scenes/game.tscn",
		"floors": ["PLANTA BAIXA"],
		"bounds": {"x0": -32.0, "x1": 32.0, "z0": -28.0, "z1": 28.0},
		"rooms": HOSPITAL_ROOMS,
		"stairs": HOSPITAL_STAIRS,
		"voids": {},
	},
	"raso": {
		"name": "El Raso",
		"scene": "res://scenes/raso.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -84.0, "x1": 84.0, "z0": -102.0, "z1": 102.0},
		"rooms": RASO_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"ajuntament": {
		"name": "Ajuntament de El Raso",
		"scene": "res://scenes/ajuntament.tscn",
		"floors": ["PLANTA BAIXA", "PLANTA PRIMERA", "PLANTA SEGONA", "PLANTA TERCERA"],
		"bounds": {"x0": -10.0, "x1": 10.0, "z0": -9.0, "z1": 9.0},
		"rooms": AJUNTAMENT_ROOMS,
		"stairs": AJUNTAMENT_STAIRS,
		"voids": {1: AJUNTAMENT_VOID, 2: AJUNTAMENT_VOID, 3: AJUNTAMENT_VOID},
		"void_label": "Atri (buit)",
		"floor_height": 3.8,
	},
	"clavegueram": {
		"name": "Clavegueram de El Raso",
		"scene": "res://scenes/clavegueram.tscn",
		"floors": ["CLAVEGUERAM"],
		"bounds": {"x0": -27.0, "x1": 27.0, "z0": -37.0, "z1": 33.0},
		"rooms": CLAVEGUERAM_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"bunker": {
		"name": "Búnker de l'Inhibidor",
		"scene": "res://scenes/bunker.tscn",
		"floors": ["BÚNKER"],
		"bounds": {"x0": -19.0, "x1": 19.0, "z0": -29.0, "z1": 17.0},
		"rooms": BUNKER_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"motel": {
		"name": "Motel de El Raso",
		"scene": "res://scenes/motel.tscn",
		"floors": ["PLANTA BAIXA", "PLANTA ALTA"],
		"bounds": {"x0": -18.0, "x1": 15.0, "z0": -14.0, "z1": 14.0},
		"rooms": MOTEL_ROOMS,
		"stairs": MOTEL_STAIRS,
		"voids": {1: MOTEL_VOID},
		"void_label": "Escala (buit)",
		"floor_height": 4.4,
	},
	"esglesia": {
		"name": "Església de El Raso",
		"scene": "res://scenes/esglesia.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -12.5, "x1": 12.5, "z0": -16.5, "z1": 16.5},
		"rooms": ESGLESIA_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"catacumbes": {
		"name": "Catacumbes de El Raso",
		"scene": "res://scenes/catacumbes.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -13.5, "x1": 13.5, "z0": -21.0, "z1": 29.0},
		"rooms": CATACUMBES_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"fabrica_conserves": {
		"name": "Conserves del Mar",
		"scene": "res://scenes/fabrica_conserves.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -15.0, "x1": 15.0, "z0": -10.0, "z1": 10.0},
		"rooms": FACTORY_CONSERVES_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"fabrica_hierros": {
		"name": "Hierros del Mar",
		"scene": "res://scenes/fabrica_hierros.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -15.0, "x1": 15.0, "z0": -10.0, "z1": 10.0},
		"rooms": FACTORY_HIERROS_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"fabrica_textiles": {
		"name": "Textiles Ruiz",
		"scene": "res://scenes/fabrica_textiles.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -15.0, "x1": 15.0, "z0": -10.0, "z1": 10.0},
		"rooms": FACTORY_TEXTILES_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"casa_raso": {
		"name": "Casa de El Raso",
		"scene": "res://scenes/casa_raso.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -7.6, "x1": 7.6, "z0": -6.6, "z1": 6.6},
		"rooms": CASA_RASO_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"platja_naufragi": {
		"name": "Platja del Naufragi",
		"scene": "res://scenes/platja_naufragi.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -56.0, "x1": 56.0, "z0": -38.0, "z1": 80.0},
		"rooms": PLATJA_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"camp_vandals": {
		"name": "Camp dels Vàndalos",
		"scene": "res://scenes/camp_vandals.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -55.0, "z1": 56.0},
		"rooms": CAMP_VANDALS_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_arrabal": {
		"name": "Ciudad Caos · El Arrabal",
		"scene": "res://scenes/caos_arrabal.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -38.0, "z1": 46.0},
		"rooms": CAOS_ARRABAL_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_casco": {
		"name": "Ciudad Caos · El Casco Viejo",
		"scene": "res://scenes/caos_casco.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -42.0, "z1": 44.0},
		"rooms": CAOS_CASCO_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_caridad": {
		"name": "Hospital de la Caridad",
		"scene": "res://scenes/caos_caridad.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -7.0, "x1": 7.0, "z0": -6.0, "z1": 6.0},
		"rooms": CAOS_CARIDAD_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_coso": {
		"name": "El Coso",
		"scene": "res://scenes/caos_coso.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -16.0, "x1": 16.0, "z0": -16.0, "z1": 16.0},
		"rooms": CAOS_COSO_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_ensanche": {
		"name": "Ciudad Caos · El Ensanche",
		"scene": "res://scenes/caos_ensanche.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -44.0, "z1": 44.0},
		"rooms": CAOS_ENSANCHE_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_embajada": {
		"name": "Embaixada de la Confederació de l'Ebre",
		"scene": "res://scenes/caos_embajada.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -12.0, "x1": 12.0, "z0": -10.0, "z1": 10.0},
		"rooms": CAOS_EMBAJADA_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_estacion": {
		"name": "Ciudad Caos · La Estación",
		"scene": "res://scenes/caos_estacion.tscn",
		"floors": ["EXTERIORS"],
		"bounds": {"x0": -44.0, "x1": 44.0, "z0": -44.0, "z1": 44.0},
		"rooms": CAOS_ESTACION_ROOMS,
		"stairs": [],
		"voids": {},
	},
	"caos_almacen": {
		"name": "Almacén de la Estación",
		"scene": "res://scenes/caos_almacen.tscn",
		"floors": ["PLANTA ÚNICA"],
		"bounds": {"x0": -12.0, "x1": 12.0, "z0": -8.0, "z1": 8.0},
		"rooms": CAOS_ALMACEN_ROOMS,
		"stairs": [],
		"voids": {},
	},
}

# Zones d'altres mapes que queden explorades en visitar un mapa amb interior.
# Clau: mapa on és el jugador; valor: llista de {map, room} que s'han de marcar
# com a explorats. Els edificis amb interior no es poden trepitjar al plànol
# exterior (la porta fa la transició abans d'entrar-hi), així que visitar
# l'interior —o aparèixer-hi directament— ha de revelar l'edifici del carrer.
const MAP_VISIT_ZONES := {
	"hospital": [{"map": "raso", "room": "Hospital General"}],
	"ajuntament": [{"map": "raso", "room": "Ajuntament"}],
	"esglesia": [{"map": "raso", "room": "Església"}],
	"catacumbes": [{"map": "raso", "room": "Església"}],
	"motel": [{"map": "raso", "room": "Motel"}],
	"fabrica_conserves": [{"map": "raso", "room": "Fàbrica Conserves del Mar"}],
	"fabrica_hierros": [{"map": "raso", "room": "Fàbrica Hierros del Mar"}],
	"fabrica_textiles": [{"map": "raso", "room": "Fàbrica Textiles Ruiz"}],
	"caos_caridad": [{"map": "caos_casco", "room": "Hospital de la Caridad"}],
	"caos_coso": [{"map": "caos_casco", "room": "El Coso"}],
	"caos_embajada": [{"map": "caos_ensanche", "room": "Embajada de la CdE"}],
}


static func map_ids() -> Array:
	return MAPS.keys()


## Zones enllaçades que s'han d'explorar en visitar `map_id` (còpia de la llista).
static func visit_zones_for_map(map_id: String) -> Array:
	var links = MAP_VISIT_ZONES.get(map_id, [])
	if not (links is Array):
		return []
	return links.duplicate(true)


static func map_definition(map_id: String) -> Dictionary:
	return MAPS.get(map_id, MAPS[DEFAULT_MAP])


static func map_id_for_scene(scene_path: String) -> String:
	if scene_path.ends_with("casa_raso.tscn"):
		return "casa_raso"
	if scene_path.ends_with("game.tscn"):
		return "hospital"
	if scene_path.ends_with("main.tscn"):
		return "mansion"
	if scene_path.ends_with("raso.tscn"):
		return "raso"
	if scene_path.ends_with("ajuntament.tscn"):
		return "ajuntament"
	if scene_path.ends_with("clavegueram.tscn"):
		return "clavegueram"
	if scene_path.ends_with("bunker.tscn"):
		return "bunker"
	if scene_path.ends_with("motel.tscn"):
		return "motel"
	if scene_path.ends_with("esglesia.tscn"):
		return "esglesia"
	if scene_path.ends_with("catacumbes.tscn"):
		return "catacumbes"
	if scene_path.ends_with("fabrica_conserves.tscn"):
		return "fabrica_conserves"
	if scene_path.ends_with("fabrica_hierros.tscn"):
		return "fabrica_hierros"
	if scene_path.ends_with("fabrica_textiles.tscn"):
		return "fabrica_textiles"
	if scene_path.ends_with("platja_naufragi.tscn"):
		return "platja_naufragi"
	if scene_path.ends_with("camp_vandals.tscn"):
		return "camp_vandals"
	if scene_path.ends_with("caos_arrabal.tscn"):
		return "caos_arrabal"
	if scene_path.ends_with("caos_casco.tscn"):
		return "caos_casco"
	if scene_path.ends_with("caos_caridad.tscn"):
		return "caos_caridad"
	if scene_path.ends_with("caos_coso.tscn"):
		return "caos_coso"
	if scene_path.ends_with("caos_ensanche.tscn"):
		return "caos_ensanche"
	if scene_path.ends_with("caos_embajada.tscn"):
		return "caos_embajada"
	if scene_path.ends_with("caos_estacion.tscn"):
		return "caos_estacion"
	if scene_path.ends_with("caos_almacen.tscn"):
		return "caos_almacen"
	return DEFAULT_MAP


static func floor_names_for_map(map_id: String) -> Array:
	return map_definition(map_id).get("floors", ["PLANTA ÚNICA"])


static func rooms_in_map(map_id: String) -> Array:
	return map_definition(map_id).get("rooms", [])


static func rooms_for_map(map_id: String, floor: int) -> Array:
	var out: Array = []
	for r in rooms_in_map(map_id):
		if int(r.floor) == floor:
			out.append(r)
	return out


## Text que es dibuixa damunt d'una zona. El camp `label` de la definició pot
## ser `false` (zona sense etiqueta) o un text curt; si no hi és, s'usa el nom.
static func room_label(room: Dictionary) -> String:
	var label = room.get("label", true)
	if label is bool:
		return String(room.get("name", "")) if label else ""
	return String(label)


## Text descriptiu de la sala (només es mostra en passar-hi el ratolí).
static func room_desc(room: Dictionary) -> String:
	return String(room.get("desc", ""))


## Tipus de zona per estil·lar el plànol ("room", "corridor", "building"...).
static func room_kind(room: Dictionary) -> String:
	return String(room.get("kind", "room"))


static func stairs_for_map(map_id: String, floor: int) -> Array:
	var out: Array = []
	for s in map_definition(map_id).get("stairs", []):
		if int(s.floor) == floor:
			out.append(s)
	return out


static func void_for_map(map_id: String, floor: int) -> Dictionary:
	var voids: Dictionary = map_definition(map_id).get("voids", {})
	return voids.get(floor, {})


static func void_label_for_map(map_id: String) -> String:
	return String(map_definition(map_id).get("void_label", "Vestíbul (buit)"))


static func bounds_for_map(map_id: String) -> Dictionary:
	return map_definition(map_id).get("bounds", {"x0": -34.0, "x1": 34.0, "z0": -33.0, "z1": 28.0})


static func floor_for_y(y: float) -> int:
	return 1 if y >= FLOOR_Y_LIMIT else 0


## Planta corresponent a una alçada per a un mapa concret. Els mapes amb
## `floor_height` (com l'ajuntament) es divideixen en franges regulars; la
## mansió conserva el llindar clàssic de dues plantes.
static func floor_for_map_y(map_id: String, y: float) -> int:
	var def := map_definition(map_id)
	var floors := floor_names_for_map(map_id)
	if floors.size() <= 1:
		return 0
	if def.has("floor_height"):
		var h := maxf(0.1, float(def["floor_height"]))
		return clampi(int(floor(y / h)), 0, floors.size() - 1)
	return floor_for_y(y)


## Àlies de compatibilitat: mapa de la mansió.
static func rooms_for_floor(floor: int) -> Array:
	return rooms_for_map(DEFAULT_MAP, floor)


static func stairs_for_floor(floor: int) -> Array:
	return stairs_for_map(DEFAULT_MAP, floor)
