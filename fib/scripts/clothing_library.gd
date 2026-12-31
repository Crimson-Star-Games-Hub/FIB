class_name ClothingLibrary
extends RefCounted
## Catàleg de roba modular (Fase E).
##
## Cada peça defineix un `outfit_mesh` (una clau de `ModularCharacter.GARMENT_PATHS`:
## GLB a `assets/models/characters/garments/{male,female}/`), una ranura (`top`
## o `bottom`) i un tint propi. Qualsevol peça de dalt es pot combinar amb
## qualsevol de baix perquè totes comparteixen el mateix esquelet de 53 ossos.
## Els NPCs en porten una de cada per defecte i, en morir, la poden deixar anar
## al cadàver perquè el jugador se la posi.

const SLOT_TOP := &"top"
const SLOT_BOTTOM := &"bottom"
const SLOT_MESH_MAP := {
	&"top_tshirt": "top_tshirt", &"top_shirt": "top_shirt", &"top_jacket": "top_jacket",
	&"top_turtleneck": "top_turtleneck", &"bottom_trousers": "bottom_trousers",
	&"bottom_jeans": "bottom_jeans", &"bottom_workpants": "bottom_workpants",
	&"bottom_shorts": "bottom_shorts",
	&"top_tshirt_torn": "top_tshirt_torn", &"top_shirt_torn": "top_shirt_torn",
	&"top_militar": "top_militar", &"top_leather": "top_leather",
	&"top_doctor_coat": "top_doctor_coat", &"top_coat_worn": "top_coat_worn",
	&"bottom_jeans_torn": "bottom_jeans_torn", &"bottom_militar": "bottom_militar",
	&"top_sweater": "top_sweater", &"top_boho": "top_boho", &"top_suit": "top_suit",
	&"top_fisherman": "top_fisherman", &"bottom_trousers_alt": "bottom_trousers_alt",
	&"bottom_jeans_alt": "bottom_jeans_alt", &"bottom_shorts_jeans": "bottom_shorts_jeans",
	&"top_tank": "top_tank", &"top_vest": "top_vest", &"top_hoodie": "top_hoodie", &"top_trench": "top_trench",
	&"bottom_skirt": "bottom_skirt", &"bottom_overalls": "bottom_overalls", &"bottom_tucked": "bottom_tucked",
}
## Peces reservades a rols concrets (no surten a l'atzar per als vianants).
const RESTRICTED_ITEMS: Array[StringName] = [
	&"jaqueta_militar", &"pantalons_militars", &"bata_metge", &"jaqueta_cuir_blava",
	&"casaca_tintorer", &"impermeable_naufragi",
]

## Roba post-apocalíptica de la gent corrent d'El Raso (`Habitant del Raso`):
## res de roba neta, d'uniforme militar ni de metge. Les peces són les
## gastades, estripades o plenes de pols del catàleg.
const POST_APOCALYPTIC_TOPS: Array[StringName] = [
	&"camiseta_estripada", &"camisa_estripada", &"abric_desgastat",
	&"jaqueta_marro", &"jersei_rovell", &"jersei_brut", &"camisa_rustica",
	&"tirants_blanca", &"armilla_encoixinada", &"dessuadora_grisa", &"dessuadora_granat", &"gavardina",
]
const POST_APOCALYPTIC_BOTTOMS: Array[StringName] = [
	&"texans_estripats", &"pantalons_feina", &"pantalons_oliva",
	&"pantalons_curts", &"texans_negres", &"pantalons_bruts",
	&"texans_gastats", &"granota_texana", &"granota_feina", &"pantalons_botes",
]
## Peces que només surten a l'atzar per a dones (el jugador es pot posar el que vulgui).
const FEMALE_BOTTOMS: Array[StringName] = [&"faldilla_llana", &"faldilla_fosca"]
## Peces amples de cuixa: no caben sota l'abric estripat.
const WIDE_BOTTOMS: Array[StringName] = [
	&"granota_texana", &"granota_feina", &"pantalons_botes", &"pantalons_botes_negres",
	&"faldilla_llana", &"faldilla_fosca", &"pantalons_feina", &"pantalons_oliva",
]

const WEAR_DEFAULT := 0.55

## Directori d'icones existents (packs 2D del projecte, no es dupliquen fitxers).
const ICON_CLOTH := "res://assets/Icons/Doomsday Icons/Doomsday Icons/PatchworkCloth1.png"
const ICON_CLOTH_B := "res://assets/Icons/Doomsday Icons/Doomsday Icons/Cloth1.png"
const ICON_CLOTH_C := "res://assets/Icons/CyberCity_Icons/CyberCity_Icons/ClothingPile_2.png"
const ICON_CLOTH_D := "res://assets/Icons/Other Worlds Icons/Other Worlds Icons/Clothes1.png"

## id -> {name, slot, mesh, tint, desc, value, weight, icon}
const ITEMS := {
	# --- Dalt -----------------------------------------------------------------
	&"camiseta_blanca": {
		"name": "Camiseta blanca", "slot": SLOT_TOP, "mesh": &"top_tshirt",
		"tint": Color(0.93, 0.91, 0.87), "value": 12, "weight": 0.25, "icon": ICON_CLOTH_B,
		"desc": "Camiseta de cotó blanca, gastada però sencera. Es pot combinar amb qualsevol pantaló.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"camiseta_verda": {
		"name": "Camiseta verda", "slot": SLOT_TOP, "mesh": &"top_tshirt",
		"tint": Color(0.30, 0.50, 0.35), "value": 14, "weight": 0.25, "icon": ICON_CLOTH_B,
		"desc": "Camiseta verda d'abric lleuger, amb la vora del coll una mica estirada.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"camisa_grisa": {
		"name": "Camisa grisa", "slot": SLOT_TOP, "mesh": &"top_shirt",
		"tint": Color(0.58, 0.60, 0.62), "value": 22, "weight": 0.35, "icon": ICON_CLOTH,
		"desc": "Camisa de botons grisa, de feina o de despatx. Màniga llarga i coll dur.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"camisa_blava": {
		"name": "Camisa blava", "slot": SLOT_TOP, "mesh": &"top_shirt",
		"tint": Color(0.27, 0.42, 0.64), "value": 24, "weight": 0.35, "icon": ICON_CLOTH,
		"desc": "Camisa blava de botons, amb la pitrera marcada i els punys doblegats.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"jaqueta_marro": {
		"name": "Jaqueta de caputxa", "slot": SLOT_TOP, "mesh": &"top_jacket",
		"tint": Color(0.42, 0.28, 0.18), "value": 35, "weight": 0.80, "icon": ICON_CLOTH_C,
		"desc": "Jaqueta amb caputxa, de teixit gruixut i color marró. Escalfa i aguanta l'ús.",
		"protection": {Attribute.PLOM: 3, Attribute.VIOLENCIA: 4, Attribute.ROVELL: 5, Attribute.VOLTAGE: 0},
	},
	&"americana_negra": {
		"name": "Americana negra", "slot": SLOT_TOP, "mesh": &"top_suit",
		"tint": Color(0.11, 0.11, 0.12), "value": 40, "weight": 0.80, "icon": ICON_CLOTH_C,
		"desc": "Americana negra de tall antic, encara presentable entre la runa.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"jaqueta_vestir": {
		"name": "Jaqueta de vestir", "slot": SLOT_TOP, "mesh": &"top_suit",
		"tint": Color(0.16, 0.19, 0.27), "value": 44, "weight": 0.80, "icon": ICON_CLOTH_C,
		"desc": "Jaqueta de vestir blau fosc, ben tallada i encara respectable. Per a qui vol manar sense cridar.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"jersei_teal": {
		"name": "Jersei verd aigua", "slot": SLOT_TOP, "mesh": &"top_turtleneck",
		"tint": Color(0.19, 0.43, 0.43), "value": 26, "weight": 0.50, "icon": ICON_CLOTH_D,
		"desc": "Jersei de coll alt verd aigua, teixit gruixut per a les nits fredes.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"jersei_rovell": {
		"name": "Jersei rovellat", "slot": SLOT_TOP, "mesh": &"top_turtleneck",
		"tint": Color(0.62, 0.33, 0.16), "value": 26, "weight": 0.50, "icon": ICON_CLOTH_D,
		"desc": "Jersei de coll alt color rovell, amb la llana ja una mica apelfada.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"jersei_llana": {
		"name": "Jersei de llana", "slot": SLOT_TOP, "mesh": &"top_sweater",
		"tint": Color(0.50, 0.52, 0.56), "value": 28, "weight": 0.55, "icon": ICON_CLOTH_D,
		"desc": "Jersei de llana gruixut, de trenes, que encara abriga a les nits fredes.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"jersei_pescador": {
		"name": "Jersei de pescador", "slot": SLOT_TOP, "mesh": &"top_fisherman",
		"tint": Color(0.24, 0.37, 0.40), "value": 24, "weight": 0.50, "icon": ICON_CLOTH_D,
		"desc": "Jersei de punt gruixut i coll rodó, fet per suportar la humitat del mar.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"brusa_cordons": {
		"name": "Brusa de cordons", "slot": SLOT_TOP, "mesh": &"top_boho",
		"tint": Color(0.68, 0.63, 0.55), "value": 20, "weight": 0.35, "icon": ICON_CLOTH_B,
		"desc": "Brusa clara amb el pit cordat, senzilla i còmoda per als dies de mercat.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	# --- Dalt: variants post-apocalíptiques i rols -----------------------------
	&"camiseta_estripada": {
		"name": "Camiseta estripada", "slot": SLOT_TOP, "mesh": &"top_tshirt_torn",
		"tint": Color(0.72, 0.70, 0.63), "value": 8, "weight": 0.22, "icon": ICON_CLOTH_B,
		"desc": "Camiseta de cotó bruta i estripada, amb forats i una màniga esqueixada. Això és el que queda després de tants anys.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 0, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"camisa_estripada": {
		"name": "Camisa esquinçada", "slot": SLOT_TOP, "mesh": &"top_shirt_torn",
		"tint": Color(0.49, 0.50, 0.48), "value": 16, "weight": 0.35, "icon": ICON_CLOTH,
		"desc": "Camisa de botons gastada, amb estrips i la vora desfilada. Encara abriga, però no gaire.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"abric_desgastat": {
		"name": "Abric desgastat", "slot": SLOT_TOP, "mesh": &"top_coat_worn",
		"tint": Color.WHITE, "finish": &"cloth", "value": 30, "weight": 0.85, "icon": ICON_CLOTH_C,
		"desc": "Abric llarg de camperol, ple de sutge i amb la faldilla esquinçada. Serveix per passar desapercebut entre la runa.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 3, Attribute.ROVELL: 4, Attribute.VOLTAGE: 0},
	},
	&"jaqueta_militar": {
		"name": "Jaqueta militar", "slot": SLOT_TOP, "mesh": &"top_militar",
		"tint": Color.WHITE, "finish": &"cloth", "value": 48, "weight": 0.95, "icon": ICON_CLOTH_C,
		"desc": "Caçadora de campanya amb caputxa, camuflatge boscós i folre aïllant, gastada per la pols. Uniforme dels guàrdies de l'Alcalde.",
		"protection": {Attribute.PLOM: 12, Attribute.VIOLENCIA: 14, Attribute.ROVELL: 16, Attribute.VOLTAGE: 4},
		"insulating": true,
	},
	&"jaqueta_cuir_blava": {
		"name": "Caçadora de cuir blava", "slot": SLOT_TOP, "mesh": &"top_leather",
		"tint": Color.WHITE, "finish": &"leather", "value": 70, "weight": 0.95, "icon": ICON_CLOTH_C,
		"desc": "Caçadora de cuir blau fosc, lluminosa i ben cosida, amb un folre gruixut i aïllant. No és roba de qualsevol: qui la porta mana.",
		"protection": {Attribute.PLOM: 34, Attribute.VIOLENCIA: 36, Attribute.ROVELL: 40, Attribute.VOLTAGE: 22},
		"insulating": true,
	},
	# Peces úniques: només n'hi ha una de cada al món.
	&"casaca_tintorer": {
		"name": "Casaca de tintorer", "slot": SLOT_TOP, "mesh": &"top_coat_worn",
		"tint": Color(0.30, 0.38, 0.62), "finish": &"cloth", "value": 95, "weight": 1.3, "icon": ICON_CLOTH_C,
		"desc": "Casaca de feina de Textiles Ruiz, engomada per dins perquè els tints no hi passessin. El corrent tampoc no hi passa.",
		"protection": {Attribute.PLOM: 3, Attribute.VIOLENCIA: 6, Attribute.ROVELL: 10, Attribute.VOLTAGE: 16},
		"insulating": true,
	},
	&"impermeable_naufragi": {
		"name": "Impermeable del Naufragi", "slot": SLOT_TOP, "mesh": &"top_coat_worn",
		"tint": Color(0.86, 0.66, 0.24), "finish": &"leather", "value": 90, "weight": 1.2, "icon": ICON_CLOTH_D,
		"desc": "Impermeable de coberta del CSCL Europa. La sal l'ha tornat dur com una closca.",
		"protection": {Attribute.PLOM: 8, Attribute.VIOLENCIA: 12, Attribute.ROVELL: 16, Attribute.VOLTAGE: 4},
		"insulating": true,
	},
	&"bata_metge": {
		"name": "Bata de metge", "slot": SLOT_TOP, "mesh": &"top_doctor_coat",
		"tint": Color.WHITE, "finish": &"cloth", "value": 36, "weight": 0.55, "icon": ICON_CLOTH_D,
		"desc": "Bata llarga blanca de metge, amb taques de sang seca i brutícia de l'hospital. Inspira respecte i una mica de por.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"jersei_brut": {
		"name": "Jersei brut", "slot": SLOT_TOP, "mesh": &"top_sweater",
		"tint": Color(0.38, 0.28, 0.20), "value": 12, "weight": 0.45, "icon": ICON_CLOTH_D,
		"desc": "Jersei de llana desgastat i ple de taques, amb pedaços i la vora estirada.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"camisa_rustica": {
		"name": "Camisa rústica", "slot": SLOT_TOP, "mesh": &"top_boho",
		"tint": Color(0.40, 0.34, 0.27), "value": 18, "weight": 0.45, "icon": ICON_CLOTH,
		"desc": "Camisa folgada de teixit bast, amb cordons i vores gastades. Dona un aire de rodamón.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	# --- Baix ----------------------------------------------------------------
	&"pantalons_grisos": {
		"name": "Pantalons grisos", "slot": SLOT_BOTTOM, "mesh": &"bottom_trousers",
		"tint": Color(0.44, 0.45, 0.47), "value": 18, "weight": 0.45, "icon": ICON_CLOTH,
		"desc": "Pantalons de vestir grisos, amb plec i cinturó. Es poden posar amb qualsevol part de dalt.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"pantalons_negres": {
		"name": "Pantalons negres", "slot": SLOT_BOTTOM, "mesh": &"bottom_trousers",
		"tint": Color(0.13, 0.13, 0.14), "value": 20, "weight": 0.45, "icon": ICON_CLOTH,
		"desc": "Pantalons negres de cintura alta, foscos com la mateixa nit d'El Raso.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"texans_blaus": {
		"name": "Texans blaus", "slot": SLOT_BOTTOM, "mesh": &"bottom_jeans",
		"tint": Color(0.23, 0.36, 0.57), "value": 24, "weight": 0.55, "icon": ICON_CLOTH_B,
		"desc": "Texans blaus resistents, amb butxaques i costures dobles.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"texans_negres": {
		"name": "Texans negres", "slot": SLOT_BOTTOM, "mesh": &"bottom_jeans",
		"tint": Color(0.15, 0.16, 0.18), "value": 26, "weight": 0.55, "icon": ICON_CLOTH_B,
		"desc": "Texans negres, gastats als genolls però encara forts.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"texans_estripats": {
		"name": "Texans estripats", "slot": SLOT_BOTTOM, "mesh": &"bottom_jeans_torn",
		"tint": Color(0.24, 0.35, 0.52), "value": 16, "weight": 0.50, "icon": ICON_CLOTH_B,
		"desc": "Texans blaus amb els genolls esqueixats i la vora dels camals desfilada. Deixen veure la pell sota les estripades.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"pantalons_feina": {
		"name": "Pantalons de feina", "slot": SLOT_BOTTOM, "mesh": &"bottom_workpants",
		"tint": Color(0.58, 0.48, 0.31), "value": 28, "weight": 0.60, "icon": ICON_CLOTH_C,
		"desc": "Pantalons de feina amb butxaques de càrrega laterals, de roba forta, amb reforços de goma i plens de pols.",
		"protection": {Attribute.PLOM: 3, Attribute.VIOLENCIA: 4, Attribute.ROVELL: 5, Attribute.VOLTAGE: 3},
		"insulating": true,
	},
	&"pantalons_oliva": {
		"name": "Pantalons oliva", "slot": SLOT_BOTTOM, "mesh": &"bottom_workpants",
		"tint": Color(0.33, 0.38, 0.23), "value": 28, "weight": 0.60, "icon": ICON_CLOTH_C,
		"desc": "Pantalons de feina color oliva, amb butxaques de càrrega i reforços.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 3, Attribute.ROVELL: 4, Attribute.VOLTAGE: 0},
	},
	&"pantalons_militars": {
		"name": "Pantalons militars", "slot": SLOT_BOTTOM, "mesh": &"bottom_militar",
		"tint": Color.WHITE, "finish": &"cloth", "value": 38, "weight": 0.70, "icon": ICON_CLOTH_C,
		"desc": "Pantalons de càrrega amb camuflatge boscós i genolleres gastades. Part de l'uniforme dels qui guarden l'Ajuntament.",
		"protection": {Attribute.PLOM: 8, Attribute.VIOLENCIA: 10, Attribute.ROVELL: 11, Attribute.VOLTAGE: 1},
	},
	&"pantalons_curts": {
		"name": "Pantalons curts", "slot": SLOT_BOTTOM, "mesh": &"bottom_shorts",
		"tint": Color(0.58, 0.50, 0.38), "value": 14, "weight": 0.30, "icon": ICON_CLOTH_D,
		"desc": "Pantalons curts de càrrega fins als genolls, bruts de pols. Còmodes per a la calor.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"pantalons_curts_blaus": {
		"name": "Pantalons curts blaus", "slot": SLOT_BOTTOM, "mesh": &"bottom_shorts",
		"tint": Color(0.30, 0.40, 0.56), "value": 14, "weight": 0.30, "icon": ICON_CLOTH_D,
		"desc": "Pantalons curts blaus fins als genolls, senzills i còmodes per moure's per la platja.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"pantalons_foscos": {
		"name": "Pantalons foscos", "slot": SLOT_BOTTOM, "mesh": &"bottom_trousers_alt",
		"tint": Color(0.20, 0.22, 0.25), "value": 26, "weight": 0.55, "icon": ICON_CLOTH,
		"desc": "Pantalons foscos de carrer, amb butxaques i teixit reforçat. Aguanten el dia a dia.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"pantalons_bruts": {
		"name": "Pantalons bruts", "slot": SLOT_BOTTOM, "mesh": &"bottom_trousers_alt",
		"tint": Color(0.33, 0.30, 0.24), "value": 14, "weight": 0.45, "icon": ICON_CLOTH_C,
		"desc": "Pantalons de carrer plens de pols i greix, amb les butxaques desgastades.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"texans_clàssics": {
		"name": "Texans clàssics", "slot": SLOT_BOTTOM, "mesh": &"bottom_jeans_alt",
		"tint": Color(0.24, 0.36, 0.55), "value": 26, "weight": 0.55, "icon": ICON_CLOTH_B,
		"desc": "Texans de tall clàssic, ajustats i amb costures dobles. Resistents com pocs.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"texans_gastats": {
		"name": "Texans gastats", "slot": SLOT_BOTTOM, "mesh": &"bottom_jeans_alt",
		"tint": Color(0.28, 0.33, 0.40), "value": 16, "weight": 0.45, "icon": ICON_CLOTH_B,
		"desc": "Texans descolorits pel sol i la pols, amb els genolls gastats però sencers.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"pantalons_curts_texans": {
		"name": "Pantalons curts texans", "slot": SLOT_BOTTOM, "mesh": &"bottom_shorts_jeans",
		"tint": Color(0.27, 0.39, 0.56), "value": 14, "weight": 0.30, "icon": ICON_CLOTH_D,
		"desc": "Pantalons curts de texà, fins a mig cuixa. Lleugers per a la calor de la platja.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	# --- Peces fetes a partir del patró (`cloth/new_garments.py`) ---------------
	&"tirants_blanca": {
		"name": "Samarreta de tirants", "slot": SLOT_TOP, "mesh": &"top_tank",
		"tint": Color(0.62, 0.60, 0.55), "value": 8, "weight": 0.20, "icon": ICON_CLOTH_B,
		"desc": "Cotó prim i groguenc. Per treballar al sol o per no tenir res més.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 0, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"tirants_negra": {
		"name": "Samarreta de tirants negra", "slot": SLOT_TOP, "mesh": &"top_tank",
		"tint": Color(0.12, 0.12, 0.125), "value": 9, "weight": 0.20, "icon": ICON_CLOTH_B,
		"desc": "De les que duen els que volen ensenyar els braços.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 0, Attribute.ROVELL: 1, Attribute.VOLTAGE: 0},
	},
	&"armilla_encoixinada": {
		"name": "Armilla encoixinada", "slot": SLOT_TOP, "mesh": &"top_vest",
		"tint": Color(0.30, 0.31, 0.21), "value": 34, "weight": 0.70, "icon": ICON_CLOTH,
		"desc": "Fileres de farciment i cremallera de metall. Abriga el cos i deixa els braços lliures.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 3, Attribute.ROVELL: 4, Attribute.VOLTAGE: 1},
	},
	&"armilla_taronja": {
		"name": "Armilla de rescat", "slot": SLOT_TOP, "mesh": &"top_vest",
		"tint": Color(0.52, 0.21, 0.07), "value": 32, "weight": 0.70, "icon": ICON_CLOTH,
		"desc": "Taronja cremat pel sol. Es veu de lluny, que era la gràcia.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 3, Attribute.ROVELL: 4, Attribute.VOLTAGE: 1},
	},
	&"dessuadora_grisa": {
		"name": "Dessuadora grisa", "slot": SLOT_TOP, "mesh": &"top_hoodie",
		"tint": Color(0.36, 0.36, 0.35), "value": 24, "weight": 0.60, "icon": ICON_CLOTH_D,
		"desc": "Amb caputxa i butxaca de cangur. Còmoda i amb més història que tu.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"dessuadora_granat": {
		"name": "Dessuadora granat", "slot": SLOT_TOP, "mesh": &"top_hoodie",
		"tint": Color(0.30, 0.09, 0.09), "value": 24, "weight": 0.60, "icon": ICON_CLOTH_D,
		"desc": "Caputxa grossa i cordons nous fets de corda vella.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"gavardina": {
		"name": "Gavardina", "slot": SLOT_TOP, "mesh": &"top_trench",
		"tint": Color(0.42, 0.35, 0.24), "value": 62, "weight": 1.60, "icon": ICON_CLOTH,
		"desc": "Tela encerada, botons de llautó i cinturó. Per caminar sota la pluja sense pressa.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 3, Attribute.ROVELL: 5, Attribute.VOLTAGE: 1},
	},
	&"gavardina_negra": {
		"name": "Gavardina negra", "slot": SLOT_TOP, "mesh": &"top_trench",
		"tint": Color(0.11, 0.11, 0.12), "value": 66, "weight": 1.60, "icon": ICON_CLOTH,
		"desc": "Negra i fins al genoll. Qui la porta no diu mai gaire cosa.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 3, Attribute.ROVELL: 5, Attribute.VOLTAGE: 1},
	},
	&"faldilla_llana": {
		"name": "Faldilla de llana", "slot": SLOT_BOTTOM, "mesh": &"bottom_skirt",
		"tint": Color(0.32, 0.22, 0.17), "value": 20, "weight": 0.60, "icon": ICON_CLOTH,
		"desc": "Llarga fins a mitja cama, amb cinturó i botes de cordons.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"faldilla_fosca": {
		"name": "Faldilla fosca", "slot": SLOT_BOTTOM, "mesh": &"bottom_skirt",
		"tint": Color(0.13, 0.14, 0.16), "value": 22, "weight": 0.60, "icon": ICON_CLOTH,
		"desc": "Roba gruixuda i fosca, bona per a l'església i per a l'hort.",
		"protection": {Attribute.PLOM: 0, Attribute.VIOLENCIA: 1, Attribute.ROVELL: 2, Attribute.VOLTAGE: 0},
	},
	&"granota_texana": {
		"name": "Granota texana", "slot": SLOT_BOTTOM, "mesh": &"bottom_overalls",
		"tint": Color(0.23, 0.29, 0.38), "value": 30, "weight": 0.80, "icon": ICON_CLOTH_B,
		"desc": "Pitet, tirants i botons de llautó. Butxaques per a tot.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"granota_feina": {
		"name": "Granota de feina", "slot": SLOT_BOTTOM, "mesh": &"bottom_overalls",
		"tint": Color(0.34, 0.27, 0.18), "value": 30, "weight": 0.80, "icon": ICON_CLOTH_B,
		"desc": "Lona marró apedaçada. Fa olor d'oli de motor.",
		"protection": {Attribute.PLOM: 1, Attribute.VIOLENCIA: 2, Attribute.ROVELL: 3, Attribute.VOLTAGE: 0},
	},
	&"pantalons_botes": {
		"name": "Pantalons amb botes", "slot": SLOT_BOTTOM, "mesh": &"bottom_tucked",
		"tint": Color(0.31, 0.30, 0.20), "value": 44, "weight": 1.40, "icon": ICON_CLOTH_C,
		"desc": "Camals ficats dins de botes altes i butxaques als costats.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 4, Attribute.ROVELL: 5, Attribute.VOLTAGE: 1},
	},
	&"pantalons_botes_negres": {
		"name": "Pantalons negres amb botes", "slot": SLOT_BOTTOM, "mesh": &"bottom_tucked",
		"tint": Color(0.13, 0.13, 0.135), "value": 46, "weight": 1.40, "icon": ICON_CLOTH_C,
		"desc": "Lona negra i botes de canya. Fets per córrer i per xutar portes.",
		"protection": {Attribute.PLOM: 2, Attribute.VIOLENCIA: 4, Attribute.ROVELL: 5, Attribute.VOLTAGE: 1},
	},
}

## Aspecte fix per rol d'NPC (si no hi és, s'escull de manera determinista).
const ROLE_OUTFITS := {
	"vip_magnat": [&"americana_negra", &"pantalons_negres"],
	"vip_directora": [&"jaqueta_vestir", &"pantalons_foscos"],
	"guarda_vip": [&"jaqueta_militar", &"pantalons_militars"],
	"guarda_despatx": [&"jaqueta_militar", &"pantalons_militars"],
	"guarda": [&"jaqueta_militar", &"pantalons_militars"],
	"carlos": [&"jaqueta_militar", &"pantalons_militars"],
	"alcalde": [&"jaqueta_cuir_blava", &"pantalons_negres"],
	"doctor_garcia": [&"bata_metge", &"pantalons_grisos"],
	"metge": [&"bata_metge", &"pantalons_grisos"],
	"infermera": [&"bata_metge", &"pantalons_grisos"],
	"cambrer": [&"camiseta_blanca", &"pantalons_negres"],
	"cuiner": [&"camiseta_blanca", &"pantalons_grisos"],
	"capella": [&"americana_negra", &"pantalons_negres"],
	"mecanic": [&"tirants_blanca", &"granota_feina"],
	"obrer": [&"camiseta_verda", &"granota_texana"],
	"obrer_conserves": [&"camiseta_blanca", &"pantalons_feina"],
	"obrer_textil": [&"camisa_estripada", &"pantalons_curts"],
	"hostaler": [&"camisa_grisa", &"pantalons_negres"],
	"mutant": [&"camiseta_estripada", &"texans_estripats"],
	"captaire": [&"camisa_estripada", &"texans_estripats"],
	"viatger": [&"gavardina", &"pantalons_botes"],
	"empresari": [&"jaqueta_vestir", &"pantalons_negres"],
	# Paco, el pagès de la casa ranchera dels afores d'El Raso.
	"raso_rancher": [&"camisa_grisa", &"pantalons_feina"],
	# Camp dels Vàndalos (quatre perfils fixos).
	"vandalo_guarda": [&"jaqueta_cuir_blava", &"texans_negres"],
	"vandalo_lider": [&"abric_desgastat", &"pantalons_negres"],
	"vandalo_bruto": [&"camiseta_estripada", &"texans_estripats"],
	"vandalo_quimic": [&"camisa_rustica", &"texans_gastats"],
	# Ciudad Caos · El Arrabal.
	"arrabal_mercader": [&"camisa_grisa", &"pantalons_foscos"],
	"arrabal_posadera": [&"camiseta_blanca", &"pantalons_foscos"],
	"arrabal_curandera": [&"camiseta_blanca", &"pantalons_grisos"],
	"arrabal_vecino": [&"camisa_estripada", &"texans_gastats"],
	"arrabal_vecina": [&"jaqueta_marro", &"pantalons_bruts"],
	# Ciudad Caos · El Casco Viejo, la Caridad i El Coso.
	"casco_terraliure": [&"jaqueta_marro", &"pantalons_foscos"],
	"casco_predicador": [&"abric_desgastat", &"pantalons_negres"],
	"casco_vecina": [&"camisa_grisa", &"pantalons_negres"],
	"casco_hermana": [&"camiseta_blanca", &"pantalons_grisos"],
	"casco_mayoral": [&"abric_desgastat", &"pantalons_negres"],
	"casco_cautivo": [&"camisa_estripada", &"texans_estripats"],
	# Ciudad Caos · El Ensanche i l'Embaixada de la CdE.
	"ensanche_cambista": [&"camisa_grisa", &"pantalons_negres"],
	"ensanche_tecnico": [&"bata_metge", &"pantalons_grisos"],
	"ensanche_obrero": [&"camisa_rustica", &"pantalons_feina"],
	"ensanche_guardia": [&"jaqueta_cuir_blava", &"pantalons_negres"],
	"embajada_cde": [&"jaqueta_marro", &"pantalons_negres"],
	# Ciudad Caos · La Estación.
	"estacion_corralero": [&"abric_desgastat", &"pantalons_negres"],
	"estacion_horda": [&"camisa_estripada", &"pantalons_bruts"],
	"estacion_traficante": [&"jaqueta_marro", &"pantalons_foscos"],
	"estacion_terraliure": [&"camisa_grisa", &"pantalons_negres"],
	"estacion_mecanico": [&"camisa_rustica", &"pantalons_feina"],
	"estacion_prisionero": [&"camisa_estripada", &"texans_estripats"],
}

static var _defs_cache: Array[ItemDef] = []
static var _defs_by_id: Dictionary = {}


## Totes les definicions de roba com a `ItemDef` (categoria ARMOR amb
## `equip_slot`, `outfit_mesh` i `outfit_tint`).
static func all_defs() -> Array[ItemDef]:
	if not _defs_cache.is_empty():
		return _defs_cache
	for id in ITEMS.keys():
		var spec: Dictionary = ITEMS[id]
		var def := ItemDef.create(
			id, String(spec["name"]), ItemDef.Category.ARMOR,
			float(spec["weight"]), int(spec["value"]), 1, &"", 0.0, 0.0,
			String(spec["desc"]), _load_icon(id, String(spec["icon"]))
		)
		def.equip_slot = StringName(spec["slot"])
		def.outfit_mesh = StringName(spec["mesh"])
		def.outfit_tint = spec["tint"] as Color
		def.outfit_finish = StringName(spec.get("finish", &"cloth"))
		def.armor_protection = (spec.get("protection", {}) as Dictionary).duplicate(true)
		def.insulating = bool(spec.get("insulating", false))
		_defs_cache.append(def)
		_defs_by_id[id] = def
	return _defs_cache


## Icona feta amb el model de la peça o, si encara no en té, la genèrica.
static func _load_icon(id: StringName, path: String) -> Texture2D:
	var own := GearLibrary.ICON_DIR % id
	if ResourceLoader.exists(own):
		return load(own) as Texture2D
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


static func item_ids() -> Array[StringName]:
	all_defs()
	var out: Array[StringName] = []
	for k in ITEMS.keys():
		out.append(StringName(k))
	return out


static func ids_for_slot(slot: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for k in ITEMS.keys():
		var spec: Dictionary = ITEMS[k]
		if StringName(spec["slot"]) == slot:
			out.append(StringName(k))
	return out


static func is_clothing(id: StringName) -> bool:
	all_defs()
	return _defs_by_id.has(id)


## Peces de vestir genèriques per a vianants (exclou uniformes i peces de rol).
static func _random_ids_for_slot(slot: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for k in ITEMS.keys():
		var id := StringName(k)
		if RESTRICTED_ITEMS.has(id) or FEMALE_BOTTOMS.has(id):
			continue
		var spec: Dictionary = ITEMS[k]
		if StringName(spec["slot"]) == slot:
			out.append(id)
	return out


static func spec(id: StringName) -> Dictionary:
	return ITEMS.get(id, {})


static func mesh_for(id: StringName) -> StringName:
	var s: Dictionary = spec(id)
	return StringName(s.get("mesh", &""))


## Quant de gastada i bruta és una peça (0 nova, 1 parracs). Per defecte, la roba
## de fa un segle i mig no és mai nova; `wear` a la fitxa la corregeix.
static func wear_of(id: StringName) -> float:
	return float(spec(id).get("wear", WEAR_DEFAULT))


static func tint_for(id: StringName) -> Color:
	var s: Dictionary = spec(id)
	return s.get("tint", Color.WHITE) as Color


static func slot_for(id: StringName) -> StringName:
	var s: Dictionary = spec(id)
	return StringName(s.get("slot", &""))


## Assigna una peça de dalt i una de baix a un rol (i zona opcional per al tint).
## Si el rol no té conjunt fix, tria de manera determinista perquè cada NPC
## tingui un aspecte estable entre execucions.
static func default_outfit(role: String, zone: String = "") -> Dictionary:
	var top_ids := _random_ids_for_slot(SLOT_TOP)
	var bottom_ids := _random_ids_for_slot(SLOT_BOTTOM)
	if top_ids.is_empty() or bottom_ids.is_empty():
		return {"top": &"", "bottom": &""}
	var r := role.strip_edges().to_lower()
	if ROLE_OUTFITS.has(r):
		var pair: Array = ROLE_OUTFITS[r]
		return {
			"top": StringName(pair[0]),
			"bottom": StringName(pair[1]),
			"zone": zone,
		}
	var h := absi(("%s|%s" % [r, zone]).hash())
	# Barreja també el perfil de la zona per afavorir combinacions coherents.
	if not zone.is_empty():
		var pal := ZonePalette.colors(zone)
		h += int(round((pal[0].r + pal[2].b) * 97.0))
	return {
		"top": top_ids[h % top_ids.size()],
		"bottom": bottom_ids[(h / 7 + 3) % bottom_ids.size()],
		"zone": zone,
	}


## Tint final de la roba d'un personatge en una zona (paleta + peça).
static func zone_tint(item_id: StringName, zone: String) -> Color:
	return ZonePalette.outfit_tint(zone, tint_for(item_id))


static func clear_cache() -> void:
	_defs_cache.clear()
	_defs_by_id.clear()
