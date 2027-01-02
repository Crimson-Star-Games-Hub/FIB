extends Node
## Gestor global de botigues i venedors (autoload `ShopManager`).
##
## Cada venedor (per exemple, el mercat de la vella gasolinera de El Raso) té:
##   - un **catàleg base**: què ven i quant n'hi ha, coherent amb la seva
##     realitat (una gasolinera ven menjar, beguda, bateries, ferralla...);
##   - un **estoc actual** que comença com el catàleg, baixa quan el jugador hi
##     compra i puja quan el jugador li ven (el que li vens s'afegeix al seu
##     estoc de venda);
##   - possibles **preus especials** per a objectes concrets que valora més o
##     menys, amb una nota que la interfície mostra al jugador.
##
## L'estoc es conserva entre escenes i es reinicia **cada dia** del joc (el
## rellotge de `DayNight`: 1 minut real = 1 hora del joc i un dia dura 24
## minuts reals). En crear un personatge nou, `GameState` també ho reinicia.

signal stock_changed(vendor_id: StringName)

# --- Definicions dels venedors -------------------------------------------------
#
# Cada venedor és un diccionari amb:
#   display_name → nom visible a la botiga.
#   faction      → facció del venedor: la relació mou els preus i, si és dolenta,
#                  no ven res. Opcional: el mercat negre no fa preguntes.
#   special      → { id_objecte: {count, min} }: només ho treu a qui té prou
#                  Mercat negre el dia que omple la botiga.
#   catalog      → { id_objecte: quantitat } (el que ven i quant n'hi ha).
#   overrides    → { id_objecte: { buy_mult, sell_mult, note } } preus especials
#                  opcionals. buy_mult/sell_mult són multiplicadors que s'apliquen
#                  sobre el preu base (1.0 = preu normal). `note` és el text que
#                  explica al jugador per què aquest objecte té un preu diferent.

const RasoGovernmentScript := preload("res://scripts/raso_government.gd")
const VENDORS := {
	"gasolinera": {
		"faction": &"raso",
		"display_name": "Joaquín · mercat de la gasolinera",
		"special": {
			"kit_primers_auxilis": {"count": 1, "min": 10},
			"quitapenas": {"count": 2, "min": 20},
		},
		"catalog": {
			"banda_medicinal": 2,
			"bateria": 3,
			"municio_plom": 48,
			"filets": 4,
			"cervesa": 4,
			"ferralla": 5,
			"cargols": 8,
			"ganzua": 6,
			"polvora": 4,
			"ferro_vell": 3,
			"kit_reparacio": 2,
			"combustible": 8,
		},
		"overrides": {
			"bateria": {
				"buy_mult": 1.25, "sell_mult": 1.5,
				"note": "Sense llum no hi ha mercat: valora les bateries i te les paga més bé.",
			},
			"filets": {
				"buy_mult": 1.2, "sell_mult": 1.4,
				"note": "El menjar fresc val or: paga bé el que li portis.",
			},
			"ferralla": {
				"buy_mult": 0.85, "sell_mult": 0.6,
				"note": "Ja li'n sobra: la ferralla l'interessa poc.",
			},
		},
	},
	# Casa ranchera de Paco: només ven aliments de la seva terra i la seva vaca.
	"paco": {
		"faction": &"raso",
		"display_name": "Paco — casa ranchera",
		"catalog": {
			"llet": 6,
			"ous": 12,
			"formatge": 4,
			"verdures": 8,
			"filets": 3,
		},
		"overrides": {
			"llet": {
				"buy_mult": 0.9, "sell_mult": 1.3,
				"note": "La llet surt de la seva vaca: la ven fresca i en compra de bona.",
			},
			"verdures": {
				"buy_mult": 0.9, "sell_mult": 1.25,
				"note": "L'hort és de casa: verdura fresca a bon preu.",
			},
			"filets": {
				"buy_mult": 1.15, "sell_mult": 1.4,
				"note": "La carn val cara: en compra pocs i la paga bé.",
			},
		},
	},
	# Conserves del Mar: el que surt de la salaó. La sal i les piles hi van cares.
	"conserves": {
		"faction": &"raso",
		"display_name": "Nuria — Conserves del Mar",
		"catalog": {
			"racio": 8,
			"caviar": 1,
			"filets": 3,
			"llauna_rovellada": 10,
		},
		"overrides": {
			"racio": {
				"buy_mult": 0.85, "sell_mult": 0.9,
				"note": "Les fan aquí mateix: surten més barates que enlloc.",
			},
			"bateria": {
				"buy_mult": 1.2, "sell_mult": 1.4,
				"note": "La cambra freda se les menja: les paga bé.",
			},
		},
	},
	# El Arrabal (Ciudad Caos): la parada de Mateo i la taula de la posada.
	"arrabal": {
		"faction": &"arrabal",
		"display_name": "Mateo · mercat de El Arrabal",
		"catalog": {
			"racio": 6,
			"banda_medicinal": 2,
			"bateria": 3,
			"municio_plom": 48,
			"municio_escopeta": 18,
			"cervesa": 4,
			"ferralla": 5,
			"cargols": 8,
			"polvora": 4,
			"kit_reparacio": 2,
			"cuirassa_cuir": 1,
			"barret_palla": 2,
			"mocador_cara": 3,
			"gorra_llana": 2,
			"casc_obra": 1,
		},
		"overrides": {
			"racio": {
				"buy_mult": 1.2, "sell_mult": 1.25,
				"note": "A Ciudad Caos el menjar de viatge es paga més car.",
			},
			"municio_plom": {
				"buy_mult": 1.15, "sell_mult": 1.35,
				"note": "Qui més dispara, més paga la munició.",
			},
		},
	},
	"posada": {
		"faction": &"arrabal",
		"display_name": "La Encarna · posada de El Arrabal",
		"catalog": {
			"cervesa": 5,
			"filets": 3,
			"formatge": 4,
			"ous": 8,
			"vi_negre": 2,
		},
		"overrides": {
			"cervesa": {
				"buy_mult": 0.9, "sell_mult": 1.2,
				"note": "La cervesa surt de la nevera: la ven a bon preu.",
			},
			"formatge": {
				"buy_mult": 0.95, "sell_mult": 1.3,
				"note": "Li agrada el formatge curat i el paga bé.",
			},
		},
	},
	# El Casco Viejo (Ciudad Caos): farmaciola de l'Hospital de la Caridad.
	"caridad": {
		"faction": &"jesuites",
		"display_name": "Hermana Ángeles · Hospital de la Caridad",
		"catalog": {
			"banda_medicinal": 2,
			"remei_cassola": 3,
			"kit_primers_auxilis": 1,
			"racio": 4,
			"llet": 4,
		},
		"overrides": {
			"banda_medicinal": {
				"buy_mult": 0.85, "sell_mult": 1.1,
				"note": "Les germanes les fan amb draps rentats; surten més barates.",
			},
			"remei_cassola": {
				"buy_mult": 0.9, "sell_mult": 1.15,
				"note": "Remei fet a la infermeria amb herbes del claustre.",
			},
		},
	},
	# El Ensanche (Ciudad Caos): Barons de Jerez i el taller independent de la Salma. L'Assemblea de la CdE és a Zaragoza.
	"barones": {
		"faction": &"barons_de_jerez",
		"display_name": "El Cambista · Casa de Canvi de los Barons",
		"special": {
			"escopeta_rovell": {"count": 1, "min": 20},
			"cuirassa_daurada": {"count": 1, "min": 30},
		},
		"catalog": {
			"champagne": 1,
			"cognac": 2,
			"whiskey": 2,
			"vi_negre": 3,
			"municio_escopeta": 18,
			"municio_plom": 24,
			"polvora": 2,
			"kit_reparacio": 1,
			"cuir": 2,
		},
		"overrides": {
			"municio_escopeta": {
				"buy_mult": 0.9, "sell_mult": 1.25,
				"note": "Els Barons miren les cartutxos com moneda: en compren molts i els venen bé.",
			},
			"whiskey": {
				"buy_mult": 1.1, "sell_mult": 1.2,
				"note": "Whiskey de contraban: car, però sempre en tenen.",
			},
		},
	},
	"salma": {
		"faction": &"arrabal",
		"display_name": "La Salma · el seu taller",
		"special": {
			"arc_voltage": {"count": 1, "min": 30},
			"armadura_antiavalots": {"count": 1, "min": 20},
		},
		"catalog": {
			"bateria": 4,
			"kit_reparacio": 2,
			"cargols": 8,
			"plastic": 5,
			"banda_medicinal": 1,
		},
		"overrides": {
			"bateria": {
				"buy_mult": 0.85, "sell_mult": 1.3,
				"note": "Les bateries de la Salma són les úniques que aguanten la humitat de la ciutat. Diu.",
			},
		},
	},
	"asamblea": {
		"faction": &"confederacio_ebre",
		"display_name": "Delegada Clara · Confederació de l'Ebre",
		"catalog": {
			"champagne": 2,
			"caviar": 2,
			"vi_blanc": 2,
			"formatge": 3,
			"kit_primers_auxilis": 1,
			"banda_medicinal": 1,
		},
		"overrides": {
			"champagne": {
				"buy_mult": 0.95, "sell_mult": 1.25,
				"note": "La champagne de les visites oficials es ven a preu de protocol.",
			},
			"kit_primers_auxilis": {
				"buy_mult": 0.9, "sell_mult": 1.15,
				"note": "Dotació sanitària de la Confederació: cara de comprar, valuosa de vendre.",
			},
		},
	},
	# Traginers de la caravana: n'hi ha un a cada capital i sempre porta combustible.
	"caravana": {
		"display_name": "Traginer · provisions del camí",
		"catalog": {
			"combustible": 80,
			"racio": 8,
			"banda_medicinal": 2,
			"kit_reparacio": 1,
		},
	},
	# La casa del port, a mig camí de Granada.
	"ventera": {
		"display_name": "Venta del Contador",
		"catalog": {"racio": 5, "cervesa": 6, "formatge": 3, "ous": 4, "banda_medicinal": 2},
	},
	# Gent del camí (`carretera_supermercat.gd` i `carretera_gasolinera.gd`).
	"carretera_amparo": {
		"display_name": "Amparo · Alimentación 24 horas",
		"catalog": {"racio": 6, "filets": 2, "cervesa": 5, "banda_medicinal": 1, "municio_escopeta": 12, "ganzua": 2},
		"overrides": {
			"racio": {
				"buy_mult": 1.2, "sell_mult": 1.3,
				"note": "Amb el magatzem perdut, cada llauna compta: ven cares les racions i les paga bé.",
			},
		},
	},
	"carretera_benigno": {
		"display_name": "En Benigno · gasolinera del Pou",
		"catalog": {"combustible": 40, "kit_reparacio": 1, "ferralla": 4, "corretja_motor": 1},
		"overrides": {
			"combustible": {
				"buy_mult": 1.35, "sell_mult": 0.7,
				"note": "És l'únic combustible en molts quilòmetres, i ho sap.",
			},
		},
	},
	# La Estación (Ciudad Caos): mercat negre de La Sombra.
	"estacion": {
		"display_name": "La Sombra · mercado negro de La Estación",
		"special": {
			"pistola_plom": {"count": 1, "min": 10},
			"quitapenas": {"count": 3, "min": 20},
			"jaqueta_militar": {"count": 1, "min": 30},
			"armilla_antibales_negra": {"count": 1, "min": 25},
			"mascara_gas": {"count": 1, "min": 10},
		},
		"catalog": {
			"banda_medicinal": 2,
			"kit_primers_auxilis": 1,
			"municio_plom": 36,
			"municio_escopeta": 12,
			"bateria": 3,
			"polvora": 2,
			"kit_reparacio": 2,
			"combustible": 20,
			"corretja_motor": 1,
			"cervesa": 4,
			"vi_negre": 2,
			"tiza": 2,
		},
		"overrides": {
			"kit_primers_auxilis": {
				"buy_mult": 1.15, "sell_mult": 1.25,
				"note": "Material sanitari de contraban: el ven car i el torna a comprar bé.",
			},
			"tiza": {
				"buy_mult": 0.9, "sell_mult": 1.1,
				"note": "La Tiza surt del laboratori del camp i aquí es ven sense preguntes.",
			},
		},
	},
}

## Com més n'hi vens el mateix dia, menys en paga: el que baixa el preu per cada
## 100 Vaines de valor venudes del mateix objecte, i fins on pot baixar.
const GLUT_PER_100_VALUE := 0.15
const GLUT_MIN := 0.5
## Fracció del preu que conserva una arma trencada del tot; una de sencera val el
## 100 % i entremig puja en proporció a la durabilitat.
const MIN_CONDITION_PRICE := 0.2

# Estoc actual de cada venedor: { vendor_id: { item_id: count } }.
var stock: Dictionary = {}
## Durabilitat de les armes que el jugador ha venut i que el venedor encara té,
## de la més gastada a la més sencera: { vendor_id: { item_id: [float] } }. Són
## part de `stock`; les unitats que no hi surten són noves.
var worn_stock: Dictionary = {}
## Unitats que el jugador ha venut avui: { vendor_id: { item_id: count } }.
var sold_today: Dictionary = {}
## Últim dia de joc en què s'ha fet el reset de l'estoc.
var last_reset_day := -1


func _ready() -> void:
	set_process(true)
	_reset_if_new_day()


func _process(_delta: float) -> void:
	_reset_if_new_day()


# --- Reset diari ----------------------------------------------------------------

## Si el rellotge ha canviat de dia, restaura l'estoc de tots els venedors al
## seu catàleg base (es desfan les compres i vendes del dia anterior).
func _reset_if_new_day() -> void:
	var day := current_day()
	if day != last_reset_day:
		last_reset_day = day
		reset_all_stock()


func current_day() -> int:
	var clock := get_node_or_null("/root/DayNight")
	if clock == null:
		return 1
	return int(clock.get("day"))


## Restaura l'estoc de tots els venedors i neteja qualsevol estoc sobrant.
func reset_all_stock() -> void:
	stock.clear()
	worn_stock.clear()
	sold_today.clear()
	for vendor_id in VENDORS.keys():
		_fill_vendor_stock(String(vendor_id))


func _fill_vendor_stock(vendor_id: String) -> void:
	var def: Dictionary = VENDORS.get(vendor_id, {})
	var catalog: Dictionary = def.get("catalog", {})
	var entry: Dictionary = {}
	for item_id in catalog.keys():
		entry[String(item_id)] = int(catalog[item_id])
	var special: Dictionary = def.get("special", {})
	for item_id in special.keys():
		if mercat_negre() >= int(special[item_id]["min"]):
			entry[String(item_id)] = int(entry.get(String(item_id), 0)) + int(special[item_id]["count"])
	stock[vendor_id] = entry


# --- Consultes ------------------------------------------------------------------

func vendor_def(vendor_id: StringName) -> Dictionary:
	return VENDORS.get(String(vendor_id), {})


func vendor_name(vendor_id: StringName) -> String:
	return String(vendor_def(vendor_id).get("display_name", String(vendor_id)))


## Quantitat actual d'un objecte a l'estoc del venedor.
func stock_of(vendor_id: StringName, item_id: StringName) -> int:
	var entry: Dictionary = stock.get(String(vendor_id), {})
	return int(entry.get(String(item_id), 0))


## Llistat ordenat de l'estoc actual (el que el venedor ofereix): cada entrada
## és { item_id: StringName, count: int }. Inclou el que el jugador li ha venut.
func stock_entries(vendor_id: StringName) -> Array:
	var entry: Dictionary = stock.get(String(vendor_id), {})
	var out: Array = []
	for item_id in entry.keys():
		var count := int(entry[item_id])
		if count <= 0:
			continue
		var def := ItemDB.by_id(StringName(item_id))
		if def == null:
			continue
		out.append({"item_id": StringName(item_id), "count": count})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(ItemDB.by_id(a.item_id).display_name).to_lower() \
			< String(ItemDB.by_id(b.item_id).display_name).to_lower())
	return out


## Cert si el venedor existeix.
func has_vendor(vendor_id: StringName) -> bool:
	return VENDORS.has(String(vendor_id))


## Facció del venedor (buit si no respon davant de ningú).
func vendor_faction(vendor_id: StringName) -> StringName:
	return vendor_def(vendor_id).get("faction", &"")


## Cert si el venedor no vol tractes amb el jugador.
func refuses(vendor_id: StringName) -> bool:
	return Faction.rejects_player(vendor_faction(vendor_id))


# --- Preus -----------------------------------------------------------------------

## Preu especial d'un objecte ({} si no en té cap).
func override(vendor_id: StringName, item_id: StringName) -> Dictionary:
	var def := vendor_def(vendor_id)
	return def.get("overrides", {}).get(String(item_id), {})


## Nota visible del preu especial (buit si no n'hi ha).
func override_note(vendor_id: StringName, item_id: StringName) -> String:
	return String(override(vendor_id, item_id).get("note", ""))


## Part del preu que es conserva segons l'estat (1.0 si no es gasta o és nova).
static func condition_factor(def: ItemDef, durability: float) -> float:
	if def == null or not def.is_durable() or durability < 0.0:
		return 1.0
	return lerpf(MIN_CONDITION_PRICE, 1.0, clampf(durability / def.max_durability, 0.0, 1.0))


## Preu que pagues per comprar un objecte a aquest venedor (>= 1 Vaina).
## `durability` és l'estat de l'exemplar (-1 = nou).
func buy_price(vendor_id: StringName, item_id: StringName, durability: float = -1.0) -> int:
	var def := ItemDB.by_id(item_id)
	if def == null:
		return 0
	var base := Market.buy_price(def.base_value, mercat_negre(), market_buy_multiplier())
	var mult: float = override(vendor_id, item_id).get("buy_mult", 1.0) \
		* (1.0 - Faction.price_shift(vendor_faction(vendor_id)))
	if vendor_faction(vendor_id) == Faction.RASO:
		mult *= RasoGovernmentScript.price_multiplier(def)
	return maxi(1, roundi(float(base) * mult * condition_factor(def, durability)))


## Preu que et paguen per vendre un objecte a aquest venedor (0 si no val res).
## El límit respecte del preu de compra és a `Market.cap_sell_price`: el mira a
## tots els venedors, perquè portar-ne d'un a l'altre no sigui un negoci segur.
func sell_price(vendor_id: StringName, item_id: StringName, durability: float = -1.0) -> int:
	var def := ItemDB.by_id(item_id)
	if def == null:
		return 0
	return _after_glut(_full_sell_price(vendor_id, def, durability), def,
		sold_units(vendor_id, item_id))


## Unitats d'aquest objecte que el jugador li ha venut avui.
func sold_units(vendor_id: StringName, item_id: StringName) -> int:
	return int((sold_today.get(String(vendor_id), {}) as Dictionary).get(String(item_id), 0))


func _after_glut(price: int, def: ItemDef, sold: int) -> int:
	if price <= 0:
		return 0
	var gs := _game_state()
	if gs != null and gs.has_talent(Talent.CONTACTES):
		return price
	var drop := GLUT_PER_100_VALUE * float(def.base_value * sold) / 100.0
	return maxi(1, roundi(float(price) * maxf(GLUT_MIN, 1.0 - drop)))


func _full_sell_price(vendor_id: StringName, def: ItemDef, durability: float) -> int:
	var item_id := def.id
	var base := Market.sell_price(def.base_value, mercat_negre(), market_sell_multiplier())
	var mult: float = override(vendor_id, item_id).get("sell_mult", 1.0) \
		* (1.0 + Faction.price_shift(vendor_faction(vendor_id)))
	var price := maxi(0, roundi(float(base) * mult * condition_factor(def, durability)))
	var cheapest := buy_price(vendor_id, item_id, durability)
	for other in VENDORS:
		if (VENDORS[other]["catalog"] as Dictionary).has(String(item_id)) \
				or (VENDORS[other].get("special", {}) as Dictionary).has(String(item_id)):
			cheapest = mini(cheapest, buy_price(StringName(other), item_id, durability))
	return Market.cap_sell_price(price, cheapest, def.base_value)


## Durabilitat de les unitats usades que té el venedor (la més gastada primer).
func worn_units(vendor_id: StringName, item_id: StringName) -> Array:
	return (worn_stock.get(String(vendor_id), {}) as Dictionary).get(String(item_id), [])


## Cost de comprar `count` unitats: primer surten les usades, després les noves.
func buy_total(vendor_id: StringName, item_id: StringName, count: int) -> int:
	var worn := worn_units(vendor_id, item_id)
	var used := mini(count, worn.size())
	var total := buy_price(vendor_id, item_id) * (count - used)
	for i in range(used):
		total += buy_price(vendor_id, item_id, float(worn[i]))
	return total


## Ingrés de vendre `count` unitats en l'ordre de `Inventory.sale_order`.
func sell_total(vendor_id: StringName, item_id: StringName, count: int) -> int:
	var def := ItemDB.by_id(item_id)
	var gs := _game_state()
	if def == null or gs == null:
		return 0
	var total := 0
	var sold := sold_units(vendor_id, item_id)
	if not def.is_durable():
		var full := _full_sell_price(vendor_id, def, -1.0)
		for i in range(count):
			total += _after_glut(full, def, sold + i)
		return total
	var units: Array = gs.inventory.sale_order(def.id, gs.equipped_weapon_uid())
	for i in range(mini(count, units.size())):
		total += _after_glut(
			_full_sell_price(vendor_id, def, float(units[i].durability)), def, sold + i)
	return total


## Atribut Mercat negre del personatge actual.
func mercat_negre() -> int:
	var gs := get_node_or_null("/root/GameState")
	if gs == null:
		return 0
	return int(gs.get_attribute(Attribute.MERCAT_NEGRE))


## Multiplicador de compra que aporta el talent Regateig (1.0 si no el té).
func market_buy_multiplier() -> float:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("market_buy_multiplier"):
		return float(gs.market_buy_multiplier())
	return 1.0


## Multiplicador de venda que aporta el talent Regateig (1.0 si no el té).
func market_sell_multiplier() -> float:
	var gs := get_node_or_null("/root/GameState")
	if gs != null and gs.has_method("market_sell_multiplier"):
		return float(gs.market_sell_multiplier())
	return 1.0


# --- Transaccions -----------------------------------------------------------------

## Cert si el jugador pot comprar `count` unitats (estoc, Vaines i pes).
func can_buy(vendor_id: StringName, item_id: StringName, count: int = 1) -> bool:
	if count <= 0:
		return false
	var def := ItemDB.by_id(item_id)
	if def == null:
		return false
	if stock_of(vendor_id, item_id) < count:
		return false
	var gs := _game_state()
	if gs == null:
		return false
	var cost := buy_total(vendor_id, item_id, count)
	if not gs.inventory.has_vaines(cost):
		return false
	if not gs.inventory.has_room(def, count):
		return false
	return true


## Compra `count` unitats al venedor: treu estoc, descompta Vaines i afegeix
## l'objecte a l'inventari del jugador. Retorna cert si s'ha fet.
func buy_from_vendor(vendor_id: StringName, item_id: StringName, count: int = 1) -> bool:
	if not can_buy(vendor_id, item_id, count):
		return false
	var def := ItemDB.by_id(item_id)
	var gs := _game_state()
	gs.inventory.spend_vaines(buy_total(vendor_id, item_id, count))
	# Les armes usades es lliuren amb el desgast que tenien quan les va comprar.
	var worn := worn_units(vendor_id, item_id)
	var used := mini(count, worn.size())
	for i in range(used):
		gs.inventory.add_item(def, 1, float(worn.pop_front()))
	if count > used:
		gs.inventory.add_item(def, count - used)
	_change_stock(vendor_id, item_id, -count)
	return true


## Ven `count` unitats al venedor: treu l'objecte de l'inventari, paga Vaines i
## afegeix l'objecte a l'estoc del venedor (fins al reset del dia). Retorna cert
## si s'ha fet. No accepta objectes que no donin cap Vaina.
func sell_to_vendor(vendor_id: StringName, item_id: StringName, count: int = 1) -> bool:
	if count <= 0:
		return false
	var def := ItemDB.by_id(item_id)
	if def == null:
		return false
	var gs := _game_state()
	if gs == null:
		return false
	if not gs.inventory.has_item(def.id, count):
		return false
	var income := sell_total(vendor_id, item_id, count)
	if income <= 0:
		return false
	if def.is_durable():
		var units: Array = gs.inventory.sale_order(def.id, gs.equipped_weapon_uid())
		for unit in units.slice(0, count):
			gs.inventory.remove_at(gs.inventory.index_of_uid(int(unit.uid)))
			_add_worn_unit(vendor_id, item_id, float(unit.durability))
	else:
		gs.inventory.remove_item(def.id, count)
	gs.inventory.add_vaines(income)
	var sales: Dictionary = sold_today.get_or_add(String(vendor_id), {})
	sales[String(item_id)] = int(sales.get(String(item_id), 0)) + count
	_change_stock(vendor_id, item_id, count)
	return true


func _add_worn_unit(vendor_id: StringName, item_id: StringName, durability: float) -> void:
	var vendor: Dictionary = worn_stock.get_or_add(String(vendor_id), {})
	var units: Array = vendor.get_or_add(String(item_id), [])
	units.append(durability)
	units.sort()


func _change_stock(vendor_id: StringName, item_id: StringName, delta: int) -> void:
	var key := String(vendor_id)
	var item_key := String(item_id)
	if not stock.has(key):
		stock[key] = {}
	var entry: Dictionary = stock[key]
	var current := int(entry.get(item_key, 0))
	var next := maxi(0, current + delta)
	if next <= 0:
		entry.erase(item_key)
	else:
		entry[item_key] = next
	stock_changed.emit(vendor_id)


func _game_state() -> Node:
	return get_node_or_null("/root/GameState")
