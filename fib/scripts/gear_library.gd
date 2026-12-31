class_name GearLibrary
extends RefCounted
## Equipament que es porta per sobre de la roba: armadures, cascos, barrets i
## màscares. Mateix format que `ClothingLibrary`; les malles surten de
## `assets/models/characters_source/gear` i les posa `CharacterGear`.
## Cap peça sola no arriba a la jaqueta de l'Alcalde, i totes juntes topen amb
## `Armor.MAX_TOTAL_PROTECTION_PERCENT`.

const SLOT_ARMOR := &"armor"
const SLOT_HEAD := &"head"
const SLOT_FACE := &"face"
const SLOTS: Array[StringName] = [SLOT_ARMOR, SLOT_HEAD, SLOT_FACE]
const ICON_DIR := "res://assets/Icons/equipament/%s.png"
const WEAR_DEFAULT := 0.6

## `prot`: Plom, Violència, Rovell i Voltage. `hat`: amaga el cabell que hi
## quedaria a dins. `mask`: tapa la barba i mitja cara.
const ITEMS := {
	# --- Armadures ---
	&"armilla_antibales": {"name": "Armilla antibales", "slot": SLOT_ARMOR, "mesh": &"armor_carrier", "prot": [14, 10, 8, 1],
		"value": 260, "weight": 6.5, "desc": "Plaques balístiques, portacarregadors i una ràdio que ja no rep res."},
	&"armilla_antibales_negra": {"name": "Armilla antibales negra", "slot": SLOT_ARMOR, "mesh": &"armor_carrier", "prot": [13, 11, 8, 1],
		"tint": Color(0.105, 0.105, 0.11), "value": 270, "weight": 6.5, "desc": "D'un cos de seguretat privat. Algú n'ha arrencat l'escut."},
	&"cuirassa_ferralla": {"name": "Cuirassa de ferralla", "slot": SLOT_ARMOR, "mesh": &"armor_scrap", "prot": [9, 12, 10, 0], "wear": 0.85,
		"value": 120, "weight": 11.0, "desc": "Planxes de cotxe reblades a cops de martell i una espatllera de pneumàtic."},
	&"armadura_pneumatic": {"name": "Armadura de pneumàtics", "slot": SLOT_ARMOR, "mesh": &"armor_tyre", "prot": [4, 13, 10, 8], "insulating": true, "wear": 0.8,
		"value": 90, "weight": 8.5, "desc": "Bandes de roda encavalcades i cosides amb filferro. El cautxú aïlla el corrent."},
	&"cuirassa_cuir": {"name": "Cuirassa de cuir bullit", "slot": SLOT_ARMOR, "mesh": &"armor_leather", "prot": [3, 8, 9, 2], "wear": 0.65,
		"value": 95, "weight": 4.2, "desc": "Cuir endurit amb cera, faldellí de tires i braçals. Lleugera i sense soroll."},
	&"armadura_antiavalots": {"name": "Armadura antiavalots", "slot": SLOT_ARMOR, "mesh": &"armor_riot", "prot": [8, 15, 9, 6], "insulating": true, "wear": 0.5,
		"value": 240, "weight": 7.0, "desc": "Closca de polímer de l'antiga policia: aguanta cops de porra, de pedra i de gos."},
	&"cuirassa_daurada": {"name": "Cuirassa del Sol", "slot": SLOT_ARMOR, "mesh": &"armor_deco", "prot": [7, 9, 12, 0], "wear": 0.35,
		"value": 380, "weight": 6.0, "desc": "Llautó estriat amb un sol de raigs i esmalt negre. Feta per a un ball, no per a una guerra."},
	# --- Cascos ---
	&"casc_militar": {"name": "Casc militar", "slot": SLOT_HEAD, "mesh": &"helmet_combat", "prot": [6, 6, 5, 0], "hat": true,
		"value": 90, "weight": 1.5, "desc": "Acer pintat, folre de cintes i barballera."},
	&"casc_ferralla": {"name": "Casc de ferralla", "slot": SLOT_HEAD, "mesh": &"helmet_scrap", "prot": [5, 7, 5, 0], "hat": true, "mask": true, "wear": 0.85,
		"value": 45, "weight": 2.4, "desc": "Una olla, dues planxes i una escletxa per mirar."},
	&"casc_obra": {"name": "Casc d'obra", "slot": SLOT_HEAD, "mesh": &"helmet_works", "prot": [1, 4, 2, 4], "insulating": true, "hat": true, "wear": 0.7,
		"value": 18, "weight": 0.4, "desc": "Groc, ratllat i homologat per a uns quants volts."},
	&"casc_antiavalots": {"name": "Casc antiavalots", "slot": SLOT_HEAD, "mesh": &"helmet_riot", "prot": [4, 8, 4, 4], "insulating": true, "hat": true, "wear": 0.5,
		"value": 85, "weight": 1.6, "desc": "Amb la visera aixecada, que baixada no s'hi veu res."},
	# --- Barrets ---
	&"gorra_oliva": {"name": "Gorra oliva", "slot": SLOT_HEAD, "mesh": &"hat_cap", "prot": [0, 0, 1, 0], "hat": true,
		"tint": Color(0.30, 0.31, 0.20), "value": 8, "weight": 0.1, "desc": "Gorra de visera desfilada."},
	&"gorra_vermella": {"name": "Gorra vermella", "slot": SLOT_HEAD, "mesh": &"hat_cap", "prot": [0, 0, 1, 0], "hat": true,
		"tint": Color(0.42, 0.11, 0.09), "value": 8, "weight": 0.1, "desc": "Propaganda d'un taller que ningú no recorda."},
	&"gorra_llana": {"name": "Gorra de llana", "slot": SLOT_HEAD, "mesh": &"hat_beanie", "prot": [0, 1, 2, 0], "hat": true,
		"tint": Color(0.17, 0.20, 0.23), "value": 9, "weight": 0.12, "desc": "Per a les nits de platja, que el món també s'ha refredat."},
	&"barret_feltre": {"name": "Barret de feltre", "slot": SLOT_HEAD, "mesh": &"hat_fedora", "prot": [0, 0, 1, 0], "hat": true,
		"value": 24, "weight": 0.15, "desc": "Copa pinçada i cinta de setí. Encara fa patxoca."},
	&"barret_palla": {"name": "Barret de palla", "slot": SLOT_HEAD, "mesh": &"hat_straw", "prot": [0, 0, 2, 0], "hat": true,
		"value": 10, "weight": 0.1, "desc": "El sol de Múrcia no perdona, ni abans ni ara."},
	&"boina": {"name": "Boina", "slot": SLOT_HEAD, "mesh": &"hat_beret", "prot": [0, 0, 1, 0], "hat": true,
		"value": 9, "weight": 0.1, "desc": "De feltre negre, caiguda cap a un costat."},
	&"boina_vermella": {"name": "Boina vermella", "slot": SLOT_HEAD, "mesh": &"hat_beret", "prot": [0, 1, 1, 0], "hat": true,
		"tint": Color(0.33, 0.06, 0.06), "value": 16, "weight": 0.1, "desc": "De la guàrdia. La duen els que manen patrulla."},
	&"mocador_cap": {"name": "Mocador de cap", "slot": SLOT_HEAD, "mesh": &"hat_hood", "prot": [0, 0, 1, 0], "hat": true,
		"tint": Color(0.36, 0.17, 0.13), "value": 5, "weight": 0.05, "desc": "Lligat al clatell amb dos nusos."},
	# --- Cara i coll ---
	&"mascara_gas": {"name": "Màscara antigàs", "slot": SLOT_FACE, "mesh": &"face_gasmask", "prot": [0, 1, 7, 0], "mask": true, "wear": 0.6,
		"value": 70, "weight": 0.7, "desc": "Cautxú, dues lents i un filtre que val més no obrir."},
	&"ulleres_proteccio": {"name": "Ulleres de protecció", "slot": SLOT_FACE, "mesh": &"face_goggles", "prot": [0, 1, 2, 0],
		"value": 22, "weight": 0.2, "desc": "Muntura de llautó i corretja de cuir."},
	&"mocador_cara": {"name": "Mocador de cara", "slot": SLOT_FACE, "mesh": &"face_bandana", "prot": [0, 0, 2, 0], "mask": true,
		"tint": Color(0.40, 0.13, 0.10), "value": 5, "weight": 0.05, "desc": "Contra la pols i contra els testimonis."},
	&"mocador_cara_negre": {"name": "Mocador de cara negre", "slot": SLOT_FACE, "mesh": &"face_bandana", "prot": [0, 0, 2, 0], "mask": true,
		"tint": Color(0.10, 0.10, 0.105), "value": 5, "weight": 0.05, "desc": "Fa olor de fum."},
	&"bufanda": {"name": "Bufanda", "slot": SLOT_FACE, "mesh": &"face_scarf", "prot": [0, 1, 2, 0],
		"tint": Color(0.42, 0.33, 0.20), "value": 11, "weight": 0.2, "desc": "Dues voltes i encara en sobra."},
}

static var _defs: Array[ItemDef] = []


static func all_defs() -> Array[ItemDef]:
	if not _defs.is_empty():
		return _defs
	for id: StringName in ITEMS:
		var spec: Dictionary = ITEMS[id]
		var icon_path := ICON_DIR % id
		var def := ItemDef.create(id, String(spec["name"]), ItemDef.Category.ARMOR, float(spec["weight"]), int(spec["value"]), 1, &"", 0.0, 0.0,
			String(spec["desc"]), load(icon_path) as Texture2D if ResourceLoader.exists(icon_path) else null)
		def.equip_slot = spec["slot"]
		def.outfit_mesh = spec["mesh"]
		def.outfit_tint = spec.get("tint", Color.WHITE)
		def.insulating = spec.get("insulating", false)
		var prot: Array = spec["prot"]
		def.armor_protection = {Attribute.PLOM: prot[0], Attribute.VIOLENCIA: prot[1], Attribute.ROVELL: prot[2], Attribute.VOLTAGE: prot[3]}
		_defs.append(def)
	return _defs


static func ids_for_slot(slot: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in ITEMS:
		if ITEMS[id]["slot"] == slot:
			out.append(id)
	return out


static func is_gear(id: StringName) -> bool:
	return ITEMS.has(id)


static func wear_of(id: StringName) -> float:
	return float((ITEMS.get(id, {}) as Dictionary).get("wear", WEAR_DEFAULT))


static func is_hat(id: StringName) -> bool:
	return bool((ITEMS.get(id, {}) as Dictionary).get("hat", false))


static func is_mask(id: StringName) -> bool:
	return bool((ITEMS.get(id, {}) as Dictionary).get("mask", false))
