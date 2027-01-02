class_name ItemDB
## Base de dades d'objectes de mostra. Un exemplar de cada tipus per poder
## provar el sistema (armes dels 4 tipus de mal, consumible, munició, ferralla,
## materials i luxes).
##
## En el joc definitiu, els objectes es definiran amb recursos .tres o una
## taula de dades; aquí n'hi ha prou per desenvolupar i provar.
##
## La icona de cada objecte surt del seu model 3D (`ItemModel.icon`).

## Id de l'objecte que representa Vaines en mà. Els cadàvers humans el porten
## dins del botí i, en agafar-lo, se suma directament al saldo del jugador.
const VAINES_ITEM_ID := &"vaines"

## Les racions són el menjar de viatge: s'apilen sense límit en una sola fila
## i pesen molt poc, perquè el que importa és la quantitat, no l'espai.
const RATION_WEIGHT := 0.05

## Probabilitat que una banda medicinal trobada al botí de l'hospital surti
## substituïda per un Kit de primers auxilis.
const HOSPITAL_KIT_REPLACEMENT_CHANCE := 0.10


# --- Armes -------------------------------------------------------------------

static func pistola_plom() -> ItemDef:
	return ItemDef.create(
		&"pistola_plom", "Pistola de Plom", ItemDef.Category.WEAPON,
		2.0, 80, 1, Attribute.PLOM, 12.0, 0.0,
		"Arma balística fiable. Fereix amb mal de tipus Plom.",
		ItemModel.icon(&"pistola_plom"),
		450.0,
		false, 0.08, 2.0, 2.0, 12, 1.3
	)

## Fetona post-apocalíptica. Mal de tipus Rovell a curta distància. És l'arma
## que fa més mal per tret (si hi entren tots els perdigons: vegeu `ShotModel`), però també la que té menys cadència de tir.
static func escopeta_rovell() -> ItemDef:
	return ItemDef.create(
		&"escopeta_rovell", "Escopeta Retallada", ItemDef.Category.WEAPON,
		4.5, 140, 1, Attribute.ROVELL, 26.0, 0.0,
		"Escopeta post-apocalíptica. Dispara perdigons: de prop és terrible, de lluny no fa res.",
		ItemModel.icon(&"escopeta_rovell"),
		330.0,
		false, 0.06, 2.5, 0.9, 6, 2.4
	)

static func bat_violencia() -> ItemDef:
	return ItemDef.create(
		&"bat_violencia", "Bat de Violència", ItemDef.Category.WEAPON,
		3.0, 45, 1, Attribute.VIOLENCIA, 15.0, 0.0,
		"Blanca contundent. Mal de tipus Violència, pura força bruta.",
		ItemModel.icon(&"bat_violencia"),
		540.0,
		false, 0.10, 2.0, 1.8
	)

## Arma inicial que el jugador troba en sortir de l'Hospital General: un tros
## de canonada d'acer rovellada. És una arma de Violència molt bàsica, només
## una mica més forta que els cops de puny (5.0 de mal base).
static func barra_ferro() -> ItemDef:
	return ItemDef.create(
		&"barra_ferro", "Barra de ferro", ItemDef.Category.WEAPON,
		2.2, 8, 1, Attribute.VIOLENCIA, 7.0, 0.0,
		"Palanca de ferro rovellada i gruixuda. Contundent, però no gaire millor que els punys.",
		ItemModel.icon(&"barra_ferro"),
		360.0,
		false, 0.05, 1.75, 2.8
	)

static func arc_voltage() -> ItemDef:
	return ItemDef.create(
		&"arc_voltage", "Arc Voltage", ItemDef.Category.WEAPON,
		3.0, 260, 1, Attribute.VOLTAGE, 18.0, 0.0,
		"Arma d'alta tecnologia. Mal de tipus Voltage. Gasta bateries.",
		ItemModel.icon(&"arc_voltage"),
		420.0,
		false, 0.12, 2.2, 1.5, 8, 2.0
	)

## Pistola improvisada amb ferralla. És la primera arma de foc que es pot
## construir al banc de fabricació: fa menys mal que la pistola de plom, però
## només necessita materials que es troben fàcilment.
static func pistola_casolana() -> ItemDef:
	return ItemDef.create(
		&"pistola_casolana", "Pistola cassolana", ItemDef.Category.WEAPON,
		2.4, 55, 1, Attribute.PLOM, 9.0, 0.0,
		"Pistola feta amb ferralla i cargols. Dispara, però no preguntis com.",
		ItemModel.icon(&"pistola_casolana"),
		270.0,
		false, 0.04, 3.0, 2.6, 5, 1.8
	)

## Arma llançable improvisada: un tros de metall amb un cargol lligat a la
## punta. En llançar-la es consumeix, però es pot recuperar del cadàver de
## l'enemic si no s'ha trencat (vegeu `Quitapenas`). Com que és llançable i no
## es desgasta, s'apila sense límit en una sola fila de l'inventari.
static func quitapenas() -> ItemDef:
	return ItemDef.create(
		&"quitapenas", "Quitapenas", ItemDef.Category.WEAPON,
		1.1, 30, ItemDef.UNLIMITED_STACK, Attribute.ROVELL, 7.0, 0.0,
		"Un tros de metall amb un cargol lligat a la punta. Es llança contra l'enemic i fa mal de Rovell; es consumeix en llançar-lo.",
		ItemModel.icon(&"quitapenas"),
		300.0,
		true,
		0.08, 2.5, 1.2
	)


# --- Consumibles i municions -------------------------------------------------

## Kit de primers auxilis: recompensa del Doctor Garcia i troballa rara de
## l'Hospital General. Cura més que una banda medicinal i es pot vendre bé.
static func kit_primers_auxilis() -> ItemDef:
	return ItemDef.create(
		&"kit_primers_auxilis", "Kit de primers auxilis", ItemDef.Category.CONSUMABLE,
		0.4, 100, ItemDef.UNLIMITED_STACK, &"", 0.0, 80.0,
		"Kit mèdic complet amb gases, desinfectant i sutures. Cura 80 PV (amplificat per Medicina).",
		ItemModel.icon(&"kit_primers_auxilis")
	)

## Relíquia única que el Rector Andrés dona com a recompensa de Successió.
## Va a la ranura d'armadura (`SLOT_ARMOR`) i per tant no es pot dur amb cap
## altra (`GearLibrary`): no es veu, no pesa gairebé res i protegeix una
## mica de tots quatre tipus de mal, amb aïllament elèctric.
static func sant_crist_del_raso() -> ItemDef:
	var prot := {
		Attribute.PLOM: 8,
		Attribute.VIOLENCIA: 12,
		Attribute.ROVELL: 14,
		Attribute.VOLTAGE: 10,
	}
	return ItemDef.create(
		&"sant_crist_del_raso", "Sant Crist del Raso", ItemDef.Category.ARMOR,
		1.2, 320, 1, &"", 0.0, 0.0,
		"Relíquia de plata i fusta beneïda per la parròquia d'El Raso. El qui la porta no camina sol.",
		ItemModel.icon(&"sant_crist_del_raso"), 0.0, false, 0.0, 1.0, 0.0, 0, 1.5,
		&"", &"", Color.WHITE, &"cloth", prot, true
	)

static func banda_medicinal() -> ItemDef:
	return ItemDef.create(
		&"banda_medicinal", "Banda medicinal", ItemDef.Category.CONSUMABLE,
		0.2, 25, ItemDef.UNLIMITED_STACK, &"", 0.0, 25.0,
		"Cura 25 PV (amplificat per Medicina).",
		ItemModel.icon(&"banda_medicinal")
	)

## Remei cassolà fet al banc de fabricació amb vi i draps. Cura menys que una
## banda medicinal, però és més fàcil de preparar amb el que es troba a la
## ciutat.
static func remei_cassola() -> ItemDef:
	return ItemDef.create(
		&"remei_cassola", "Remei cassolà", ItemDef.Category.CONSUMABLE,
		0.25, 18, ItemDef.UNLIMITED_STACK, &"", 0.0, 18.0,
		"Barreja de vi, draps i herbes seques. Cura 18 PV (amplificat per Medicina).",
		ItemModel.icon(&"remei_cassola")
	)

## Bales que surten per cada unitat de botí: la munició es troba a grapats, no
## d'una en una.
const AMMO_HANDFUL := {&"municio_plom": 4, &"municio_escopeta": 2}


static func loot_handful(id: StringName) -> int:
	return int(AMMO_HANDFUL.get(id, 1))


static func municio_plom() -> ItemDef:
	return ItemDef.create(
		&"municio_plom", "Munició de Plom", ItemDef.Category.AMMO,
		0.01, 1, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Munició balística per a armes de Plom.",
		ItemModel.icon(&"municio_plom")
	)

static func municio_escopeta() -> ItemDef:
	return ItemDef.create(
		&"municio_escopeta", "Cartutxos d'escopeta", ItemDef.Category.AMMO,
		0.04, 3, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Cartutxos de perdigons per a armes de Rovell.",
		ItemModel.icon(&"municio_escopeta")
	)

static func bateria() -> ItemDef:
	return ItemDef.create(
		&"bateria", "Bateria", ItemDef.Category.AMMO,
		0.15, 14, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Munició de les armes de voltatge: cada una dona quatre trets. També serveix per a electrònica.",
		ItemModel.icon(&"bateria")
	)


# --- Vehicles ----------------------------------------------------------------

## Es compta per litres: així no hi ha mai cap llauna mig plena. S'aboca al dipòsit des del vehicle.
static func combustible() -> ItemDef:
	return ItemDef.create(
		&"combustible", "Combustible (1 L)", ItemDef.Category.MISC,
		0.8, 2, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Un litre de combustible. S'aboca al dipòsit d'un vehicle.",
		ItemModel.icon(&"combustible")
	)

static func corretja_motor() -> ItemDef:
	return ItemDef.create(
		&"corretja_motor", "Corretja de motor", ItemDef.Category.MISC,
		0.3, 20, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Goma i lona, sense cap esquerda. Encaixa al motor d'un cotxe petit.",
		ItemModel.icon(&"corretja_motor")
	)


# --- Materials i ferralla ----------------------------------------------------

static func ferro_vell() -> ItemDef:
	return ItemDef.create(
		&"ferro_vell", "Ferro vell", ItemDef.Category.JUNK,
		1.0, 8, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Material per a Mecànica: modificar i construir.",
		ItemModel.icon(&"ferro_vell")
	)

static func ferralla() -> ItemDef:
	return ItemDef.create(
		&"ferralla", "Ferralla", ItemDef.Category.JUNK,
		0.6, 5, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Xapa rovellada i restes metàl·liques. Material per a Mecànica.",
		ItemModel.icon(&"ferralla")
	)

static func cargols() -> ItemDef:
	return ItemDef.create(
		&"cargols", "Cargols", ItemDef.Category.JUNK,
		0.02, 2, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Cargols i visos de tota mida per a Mecànica.",
		ItemModel.icon(&"cargols")
	)

## Pólvora negra per fabricar munició. És un material escàs: es troba al botí
## general i en petites quantitats a l'estoc del pescador de la gasolinera.
static func polvora() -> ItemDef:
	return ItemDef.create(
		&"polvora", "Pólvora", ItemDef.Category.JUNK,
		0.05, 6, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Pólvora negra per fabricar munició de Plom i cartutxos d'escopeta.",
		ItemModel.icon(&"polvora")
	)

## Kit de reparació d'armes. Les armes de Plom, Violència i Voltatge en
## consumeixen un per reparar-se al banc de fabricació; les de Rovell no el
## necessiten i es reparen només amb matèries primeres.
static func kit_reparacio() -> ItemDef:
	return ItemDef.create(
		&"kit_reparacio", "Kit de reparació", ItemDef.Category.JUNK,
		0.4, 25, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Eines, grapes i recanvis per reparar una arma de Plom, Violència o Voltatge.",
		ItemModel.icon(&"kit_reparacio")
	)

static func plastic() -> ItemDef:
	return ItemDef.create(
		&"plastic", "Plàstic", ItemDef.Category.JUNK,
		0.25, 3, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Ampolles i estris de plàstic per reciclar.",
		ItemModel.icon(&"plastic")
	)

static func cuir() -> ItemDef:
	return ItemDef.create(
		&"cuir", "Cuir", ItemDef.Category.JUNK,
		0.35, 12, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Retalls de cuir gastat. Material per a roba i armadures.",
		ItemModel.icon(&"cuir")
	)


# --- Brossa de la ciutat -----------------------------------------------------
#
# Objectes que només queden a la ciutat perquè ningú no els ha volgut: estris
# trencats, buits o bruts. No serveixen per a cap recepta ni curen, i el mercat
# gairebé no els valora. Són el botí típic dels contenidors i dels maleters.

static func ampolla_buida() -> ItemDef:
	return ItemDef.create(
		&"ampolla_buida", "Ampolla buida", ItemDef.Category.JUNK,
		0.15, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Ampolla de vidre buida i bruta. No serveix per a res.",
		ItemModel.icon(&"ampolla_buida")
	)

static func llauna_rovellada() -> ItemDef:
	return ItemDef.create(
		&"llauna_rovellada", "Llauna rovellada", ItemDef.Category.JUNK,
		0.08, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Llauna esclafada i rovellada. Fa pudor fins i tot seca.",
		ItemModel.icon(&"llauna_rovellada")
	)

static func paper_vell() -> ItemDef:
	return ItemDef.create(
		&"paper_vell", "Paper vell", ItemDef.Category.JUNK,
		0.05, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Diari xop i pamflets mullats. Ningú no els vol.",
		ItemModel.icon(&"paper_vell")
	)

static func drap_brut() -> ItemDef:
	return ItemDef.create(
		&"drap_brut", "Drap brut", ItemDef.Category.JUNK,
		0.1, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Drap greixós i estripat. Massa brut fins i tot per a draps.",
		ItemModel.icon(&"drap_brut")
	)

static func pila_esgotada() -> ItemDef:
	return ItemDef.create(
		&"pila_esgotada", "Pila esgotada", ItemDef.Category.JUNK,
		0.02, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Pila sense càrrega. Només un tros de metall tòxic.",
		ItemModel.icon(&"pila_esgotada")
	)

static func tassa_trencada() -> ItemDef:
	return ItemDef.create(
		&"tassa_trencada", "Tassa trencada", ItemDef.Category.JUNK,
		0.08, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Tassa de ceràmica trencada. El broc encara talla.",
		ItemModel.icon(&"tassa_trencada")
	)


# --- Luxes de la mansio (begudes, menjar i destil.lats) -------------------

static func vi_blanc() -> ItemDef:
	return _as_food(ItemDef.create(
		&"vi_blanc", "Vi blanc", ItemDef.Category.MISC,
		0.75, 15, ItemDef.UNLIMITED_STACK, &"", 0.0, 5.0,
		"Vi blanc de la celler de la mansio.",
		ItemModel.icon(&"vi_blanc")
	))

static func vi_negre() -> ItemDef:
	return _as_food(ItemDef.create(
		&"vi_negre", "Vi negre", ItemDef.Category.MISC,
		0.75, 18, ItemDef.UNLIMITED_STACK, &"", 0.0, 6.0,
		"Vi negre afruitat, servit als banquets.",
		ItemModel.icon(&"vi_negre")
	))

static func cervesa() -> ItemDef:
	return _as_food(ItemDef.create(
		&"cervesa", "Cervesa", ItemDef.Category.MISC,
		0.5, 8, ItemDef.UNLIMITED_STACK, &"", 0.0, 4.0,
		"Cervesa fosca de la cuina de serveis.",
		ItemModel.icon(&"cervesa")
	))

static func caviar() -> ItemDef:
	return _as_food(ItemDef.create(
		&"caviar", "Caviar", ItemDef.Category.MISC,
		0.2, 60, ItemDef.UNLIMITED_STACK, &"", 0.0, 8.0,
		"Caviar negre, delicatessen de la noblesa.",
		ItemModel.icon(&"caviar")
	))

static func filets() -> ItemDef:
	return _as_food(ItemDef.create(
		&"filets", "Filets", ItemDef.Category.MISC,
		0.4, 25, ItemDef.UNLIMITED_STACK, &"", 0.0, 12.0,
		"Filets de carn per al banquet.",
		ItemModel.icon(&"filets")
	))

static func champagne() -> ItemDef:
	return _as_food(ItemDef.create(
		&"champagne", "Champagne", ItemDef.Category.MISC,
		0.8, 45, ItemDef.UNLIMITED_STACK, &"", 0.0, 7.0,
		"Champagne per celebrar la festa.",
		ItemModel.icon(&"champagne")
	))

static func cognac() -> ItemDef:
	return _as_food(ItemDef.create(
		&"cognac", "Cognac", ItemDef.Category.MISC,
		0.7, 35, ItemDef.UNLIMITED_STACK, &"", 0.0, 5.0,
		"Cognac anyenc del despatx privat.",
		ItemModel.icon(&"cognac")
	))

static func whiskey() -> ItemDef:
	return _as_food(ItemDef.create(
		&"whiskey", "Whiskey", ItemDef.Category.MISC,
		0.7, 30, ItemDef.UNLIMITED_STACK, &"", 0.0, 5.0,
		"Whiskey de malta, reserva.",
		ItemModel.icon(&"whiskey")
	))

static func vodka() -> ItemDef:
	return _as_food(ItemDef.create(
		&"vodka", "Vodka", ItemDef.Category.MISC,
		0.7, 22, ItemDef.UNLIMITED_STACK, &"", 0.0, 4.0,
		"Vodka gelada de la cuina.",
		ItemModel.icon(&"vodka")
	))

static func xocolates() -> ItemDef:
	return _as_food(ItemDef.create(
		&"xocolates", "Xocolates", ItemDef.Category.MISC,
		0.3, 12, ItemDef.UNLIMITED_STACK, &"", 0.0, 6.0,
		"Caixa de xocolates artesanals.",
		ItemModel.icon(&"xocolates")
	))


# --- Productes de la casa ranchera de Paco ------------------------------------

static func llet() -> ItemDef:
	return _as_food(ItemDef.create(
		&"llet", "Llet fresca", ItemDef.Category.MISC,
		0.5, 10, ItemDef.UNLIMITED_STACK, &"", 0.0, 6.0,
		"Llet fresca de la vaca de la casa ranchera de Paco.",
		ItemModel.icon(&"llet")
	))

static func ous() -> ItemDef:
	return _as_food(ItemDef.create(
		&"ous", "Ous de corral", ItemDef.Category.MISC,
		0.15, 8, ItemDef.UNLIMITED_STACK, &"", 0.0, 8.0,
		"Ous de corral, encara amb una mica de palla de l'hort.",
		ItemModel.icon(&"ous")
	))

static func formatge() -> ItemDef:
	return _as_food(ItemDef.create(
		&"formatge", "Formatge curat", ItemDef.Category.MISC,
		0.35, 18, ItemDef.UNLIMITED_STACK, &"", 0.0, 12.0,
		"Formatge curat de la casa ranchera, fet amb llet de la seva pròpia vaca.",
		ItemModel.icon(&"formatge")
	))

static func verdures() -> ItemDef:
	return _as_food(ItemDef.create(
		&"verdures", "Verdures de l'hort", ItemDef.Category.MISC,
		0.4, 9, ItemDef.UNLIMITED_STACK, &"", 0.0, 7.0,
		"Tomàquets, cols i blat de moro acabats de collir de l'hort de Paco.",
		ItemModel.icon(&"verdures")
	))


# --- Racions de viatge -------------------------------------------------------

## Ració compacta de menjar conservat. No es menja directament: és la moneda
## dels viatges de llarg abast (teletransport entre destinacions). Es fabrica
## al banc convertint-hi qualsevol menjar (vegeu `Crafting`). No es marca com a
## menjar per evitar conversions circulars.
static func racio() -> ItemDef:
	return ItemDef.create(
		&"racio", "Ració", ItemDef.Category.MISC,
		RATION_WEIGHT, 10, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Ració compacta de menjar conservat. Serveix per pagar els viatges de llarg abast.",
		ItemModel.icon(&"racio")
	)


## Ràdio d'alt rang del Tecnat d'Al-Andalus: objectiu de l'origen científic.
## És un objecte únic i pesat que es pot comprar a la Delegació del Tecnat o
## rebre de la Ingeniera Salma.
static func radio_alt_rang() -> ItemDef:
	return ItemDef.create(
		&"radio_alt_rang", "Ràdio d'alt rang", ItemDef.Category.MISC,
		1.2, 220, 1, &"", 0.0, 0.0,
		"Ràdio de banda alta del Tecnat d'Al-Andalus, amb xassis blindat i antena plegable. Porta el senyal més enllà de les runes.",
		ItemModel.icon(&"radio_alt_rang")
	)


static func paper_contrasenya() -> ItemDef:
	return _as_note(ItemDef.create(
		&"paper_contrasenya", "Paper amb la contrasenya", ItemDef.Category.MISC,
		0.0, 0, 1, &"", 0.0, 0.0,
		"Un paper doblegat amb una contrasenya escrita a mà. L'Alcalde l'ha donat per entrar a l'ordinador del búnker.",
		ItemModel.icon(&"paper_contrasenya")
	))


## Ganzúa: es gasta quan es trenca forçant una porta (`LockPickScreen`).
static func ganzua() -> ItemDef:
	return ItemDef.create(
		&"ganzua", "Ganzúa", ItemDef.Category.MISC,
		0.02, 6, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Dos ferrets doblegats per forçar panys. Es trenquen si s'hi va amb presses.",
		ItemModel.icon(&"ganzua")
	)


## Clau d'una habitació del Motel (`MotelLocks`).
static func clau_motel(room: int) -> ItemDef:
	var id := StringName("clau_motel_%d" % room)
	return ItemDef.create(
		id, "Clau de l'habitació %d" % room, ItemDef.Category.MISC,
		0.05, 0, 1, &"", 0.0, 0.0,
		"Clau del Motel amb el clauer de llautó. Obre l'habitació %d." % room,
		ItemModel.icon(id)
	)


## Llibreta de registre de l'Almacén de la Estación: llista de lots, presoners
## i destinacions. És una nota llegible amb `NoteReader`.
## Ull d'una sentinella: el que en vol el Tecnat.
static func nucli_sentinella() -> ItemDef:
	return ItemDef.create(
		&"nucli_sentinella", "Nucli de sentinella", ItemDef.Category.MISC,
		0.6, 45, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"L'ull d'una sentinella, encara tebi. Qui entengui d'electrònica en deu voler treure alguna cosa.",
		ItemModel.icon(&"nucli_sentinella")
	)


## Reliquiari de les catacumbes: es pot tornar al Rector o vendre'l bé.
static func reliquiari() -> ItemDef:
	return ItemDef.create(
		&"reliquiari", "Reliquiari dels màrtirs", ItemDef.Category.MISC,
		0.9, 190, 1, &"", 0.0, 0.0,
		"Capseta de bronze daurat amb un os a dins. Pesa més del que sembla, i no només a la mà.",
		ItemModel.icon(&"reliquiari")
	)


static func registre_estacion() -> ItemDef:
	return _as_note(ItemDef.create(
		&"registre_estacion", "Registre del Almacén de la Estación", ItemDef.Category.MISC,
		0.1, 0, 1, &"", 0.0, 0.0,
		"Llibreta de l'Almacén de la Estación: lots numerats, noms ratllats i destinacions que passen pel Coso i per la Casa de Canvi. Algú hi ha anotat «no tocar» al marge.",
		ItemModel.icon(&"registre_estacion")
	))


## Vaines en mà: botí monetari dels cadàvers humans. No és un objecte
## d'inventari; en recollir-lo s'afegeix la quantitat al saldo de Vaines.
static func vaines() -> ItemDef:
	return _as_currency(ItemDef.create(
		VAINES_ITEM_ID, "Vaines", ItemDef.Category.MISC,
		0.0, 0, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Monedes de Vaines. En agafar-les s'afegeixen directament al teu saldo.",
		ItemModel.icon(VAINES_ITEM_ID)
	))


## Contracte trobat entre els cadàvers a mig menjar del clavegueram. És una
## nota de lore ambiental llegible: de moment es pot recollir i llegir, però
## la missió de complir-lo encara està pendent (vegeu TO DO).
static func nota_contracte() -> ItemDef:
	return _as_note(ItemDef.create(
		&"nota_contracte", "Contracte GA 01502", ItemDef.Category.MISC,
		0.0, 0, 1, &"", 0.0, 0.0,
		"Contracte GA 01502. Destrueix la màquina del Búnker subterrani al Raso. Recompensa: 500 vaines.",
		ItemModel.icon(&"nota_contracte")
	))


## La clau de designació orbital: sense ella, els canons orbitals previs al
## virus són cecs. L'escorta android la duia al xassís de transport.
static func clau_orbital() -> ItemDef:
	return ItemDef.create(
		&"clau_orbital", "Clau de designació orbital", ItemDef.Category.MISC,
		1.4, 0, 1, &"", 0.0, 0.0,
		"Un nucli quadrat, fred i perfectament mort fins que se'l connecta a una antena prou antiga. El que duien al CSCL Europa sense que ningú del vaixell ho sabés.",
		ItemModel.icon(&"clau_orbital")
	)


## Camí dibuixat a mà que porta l'Alcalde a sobre: és com se sap de Granada si mor abans de dir-ho.
static func itinerari_alcalde() -> ItemDef:
	return _as_note(ItemDef.create(
		&"itinerari_alcalde", "Itinerari de l'Alcalde", ItemDef.Category.MISC,
		0.0, 0, 1, &"", 0.0, 0.0,
		"Un full doblegat en quatre, gastat de tant obrir-lo.\n\nHi ha un camí dibuixat a mà que surt cap a ponent, amb tres pous marcats i un de ratllat. A mig camí, una casa amb una creu al costat: «parets bones». Al final, subratllat dues vegades: «Granada».",
		ItemModel.icon(&"itinerari_alcalde")
	), &"granada")


## Full del quadern de bord del CSCL Europa, a la caixa de mariner de la Platja del Naufragi.
static func full_quadern_bord() -> ItemDef:
	return _as_note(ItemDef.create(
		&"full_quadern_bord", "Full del quadern de bord", ItemDef.Category.MISC,
		0.0, 0, 1, &"", 0.0, 0.0,
		"Arrencat del quadern de bord del CSCL Europa. És de l'expedició de l'any passat.\n\n«Dia 19. Barcelona. Atraquem al moll de sempre. Aquí no governa ningú, i per això hi ha de tot: cada carrer cobra el seu dret de pas.\n\nDia 21. Falten dos homes a la llista. Diuen que s'hi queden. El capità no els ha fet buscar.»",
		ItemModel.icon(&"full_quadern_bord")
	), &"barcelona")

## Dosi de Tiza: metanfetamina barata que circula pel Motel de El Raso. En
## consumir-la dona una eufòria temporal (més moviment, atac cos a cos i
## recàrrega) seguida d'una baixada amb vista borrosa intermitent.
static func tiza() -> ItemDef:
	return ItemDef.create(
		&"tiza", "Dosi de Tiza", ItemDef.Category.CONSUMABLE,
		0.02, 40, ItemDef.UNLIMITED_STACK, &"", 0.0, 0.0,
		"Dosi de Tiza, una metanfetamina barata i criminalment addictiva. Et puja la velocitat, l'atac cos a cos i la recàrrega durant uns minuts; després arriba la baixada, amb la vista borrosa i el cos més lent.",
		ItemModel.icon(&"tiza")
	)


## Marca una definició com a menjar aprofitable. S'usa només dins d'aquest
## fitxer perquè les begudes i el menjar de la mansió es puguin convertir en
## racions al banc de fabricació.
static func _as_food(def: ItemDef) -> ItemDef:
	def.food = true
	return def


## Marca una definició com a nota o document llegible amb `NoteReader`. `discovers` és el lloc del mapa
## que es descobreix en llegir-lo.
static func _as_note(def: ItemDef, discovers: StringName = &"") -> ItemDef:
	def.readable = true
	def.discovers = discovers
	return def


## Marca una definició com a moneda directa (Vaines en mà).
static func _as_currency(def: ItemDef) -> ItemDef:
	def.currency = true
	return def


## Cert si l'id correspon a l'objecte de Vaines en mà.
static func is_vaines_item(id: StringName) -> bool:
	return id == VAINES_ITEM_ID


## Tots els objectes de mostra.
static func all() -> Array[ItemDef]:
	var out: Array[ItemDef] = [
		pistola_plom(), escopeta_rovell(), bat_violencia(), barra_ferro(),
		arc_voltage(), pistola_casolana(), quitapenas(),
		kit_primers_auxilis(), banda_medicinal(), remei_cassola(),
		sant_crist_del_raso(),
		municio_plom(), municio_escopeta(), bateria(),
		ferro_vell(), ferralla(), cargols(), kit_reparacio(), polvora(),
		plastic(), cuir(), combustible(), corretja_motor(),
		ampolla_buida(), llauna_rovellada(), paper_vell(), drap_brut(),
		pila_esgotada(), tassa_trencada(),
		vi_blanc(), vi_negre(), cervesa(), caviar(), filets(), champagne(),
		cognac(), whiskey(), vodka(), xocolates(), racio(),
		llet(), ous(), formatge(), verdures(),
		radio_alt_rang(), paper_contrasenya(), registre_estacion(), nota_contracte(), itinerari_alcalde(), clau_orbital(), full_quadern_bord(), tiza(), vaines(),
		nucli_sentinella(), reliquiari(),
		ganzua(), clau_motel(3), clau_motel(6),
	]
	out.append_array(WeaponCatalog.all())
	out.append_array(ClothingLibrary.all_defs())
	out.append_array(GearLibrary.all_defs())
	return out


## Pool de botí general (hospital, magatzems, caixes i armaris): materials,
## ferralla, munició i algun consumible. Són objectes de poc valor que el
## jugador pot vendre al mercat negre.
static func loot_pool() -> Array[StringName]:
	return [
		&"ferralla", &"cargols", &"plastic", &"cuir", &"ferro_vell",
		&"kit_reparacio", &"polvora", &"municio_plom", &"municio_escopeta",
		&"bateria", &"banda_medicinal", &"ganzua",
	]


## Pool de botí bàsic de les sales d'exploració del clavegueram: materials
## senzills, drap i bateries. No hi entren municipis ni objectes de valor.
static func basic_loot_pool() -> Array[StringName]:
	return [
		&"ferralla", &"cargols", &"plastic", &"cuir", &"ferro_vell",
		&"drap_brut", &"paper_vell", &"bateria", &"ganzua",
	]

## Pool de botí de l'Hospital General: el botí bàsic més bandes medicinals.
## Els contenidors mèdics de l'hospital fan servir aquesta taula; les papereres
## i carrets de neteja continuen amb `basic_loot_pool()`.
static func hospital_loot_pool() -> Array[StringName]:
	var out: Array[StringName] = basic_loot_pool()
	out.append(&"banda_medicinal")
	return out

## Substitucions rares del botí de l'hospital: una banda medicinal té una
## petita possibilitat de convertir-se en un Kit de primers auxilis.
static func hospital_loot_replacements() -> Dictionary:
	return {
		&"banda_medicinal": {
			"id": &"kit_primers_auxilis",
			"chance": HOSPITAL_KIT_REPLACEMENT_CHANCE,
		},
	}


## Pool de botí de les llibreries de l'Ajuntament: paper vell, drap i cuir.
static func library_loot_pool() -> Array[StringName]:
	return [&"paper_vell", &"drap_brut", &"cuir"]

## Alias en català.
static func llibreria_loot_pool() -> Array[StringName]:
	return library_loot_pool()

## Pool de brossa de la ciutat: objectes inútils que han quedat després dels
## anys de saqueig. És el botí dels contenidors, papereres, bosses i maleters
## d'El Raso. Cap d'aquests objectes no cura ni serveix per a receptes.
static func ciutat_loot_pool() -> Array[StringName]:
	return [
		&"ampolla_buida", &"llauna_rovellada", &"paper_vell",
		&"drap_brut", &"pila_esgotada", &"tassa_trencada",
	]


# --- Alias de conveniencia (singular/plural i variants) ----------------------

static func filet() -> ItemDef:
	return filets()

static func xocolata() -> ItemDef:
	return xocolates()

static func whisky() -> ItemDef:
	return whiskey()

static func huevos() -> ItemDef:
	return ous()

static func queso() -> ItemDef:
	return formatge()

static func leche() -> ItemDef:
	return llet()

static func verduras() -> ItemDef:
	return verdures()


## Variants generades en temps d'execució pel banc de fabricació (armes
## modificades). Es guarden aquí perquè `by_id` les pugui resoldre com qualsevol
## altre objecte (equipament, botiga, inventari...).
static var _dynamic_defs: Dictionary = {}


## Registra una definició dinàmica (per exemple, una arma modificada).
static func register(def: ItemDef) -> void:
	if def == null or def.id.is_empty():
		return
	_dynamic_defs[def.id] = def


## Esborra les definicions dinàmiques. S'usa en començar un personatge nou.
static func clear_dynamic_defs() -> void:
	_dynamic_defs.clear()


## Cerca per id. Retorna null si no existeix.
static func by_id(id: StringName) -> ItemDef:
	if _dynamic_defs.has(id):
		return _dynamic_defs[id] as ItemDef
	# Alias de conveniencia (singular/plural i variants).
	match id:
		&"filet": id = &"filets"
		&"xocolata": id = &"xocolates"
		&"whisky": id = &"whiskey"
		&"ferro": id = &"ferro_vell"
		&"cargol": id = &"cargols"
		&"powder": id = &"polvora"
		&"polvora_negra": id = &"polvora"
		&"bateries": id = &"bateria"
		&"barra": id = &"barra_ferro"
		&"iron_bar": id = &"barra_ferro"
		&"municio_escopeta_cartutxos": id = &"municio_escopeta"
		&"medkit": id = &"kit_primers_auxilis"
		&"primers_auxilis": id = &"kit_primers_auxilis"
		&"ammo_small": id = &"municio_plom"
		&"pistol1": id = &"pistola_plom"
		&"ampolla": id = &"ampolla_buida"
		&"llauna": id = &"llauna_rovellada"
		&"paper": id = &"paper_vell"
		&"drap": id = &"drap_brut"
		&"pila": id = &"pila_esgotada"
		&"tassa": id = &"tassa_trencada"
		&"racions": id = &"racio"
		&"ration": id = &"racio"
		&"rations": id = &"racio"
		&"coins": id = VAINES_ITEM_ID
		&"monedes": id = VAINES_ITEM_ID
	# Les armes del catàleg es construeixen soles, sense muntar tota la llista.
	if WeaponCatalog.has(id):
		return WeaponCatalog.by_id(id)
	for item in all():
		if item.id == id:
			return item
	return null
