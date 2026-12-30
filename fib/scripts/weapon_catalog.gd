class_name WeaponCatalog
extends RefCounted
## Armes basades en armes reals: estadístiques i textos, en una sola taula.
##
## `ItemDB.all()` i `ItemDB.by_id()` en llegeixen les definicions. Les seves
## modificacions i materials de desmuntatge són a `WeaponModCatalog`, el model a
## `HeroWeaponLibrary` i els sons a `WeaponSoundLibrary`. Encara no surten a cap
## botiga ni botí: només s'aconsegueixen amb el menú de trampes.
##
## Per afegir-ne una: fila aquí, model a `build_weapons.py`, icona a `ICON_DIR`,
## so a `tools/make_weapon_sounds.py` i, com a mínim, dues modificacions.

## Icones renderitzades del mateix model amb `build_weapon_icons.py`.
const ICON_DIR := "res://assets/Icons/Weapons/"

## Camps opcionals i el valor que prenen quan una fila no els porta.
const DEFAULTS := {
	"crit": 0.08, "crit_mult": 2.0, "mag": 0, "reload": 0.0, "auto": false,
}

const WEAPONS := {
	# --- Pistoles ---------------------------------------------------------------
	&"glock_17": {
		"name": "Glock 17", "type": Attribute.PLOM, "damage": 11.0, "rate": 3.0,
		"mag": 17, "reload": 1.3, "crit": 0.07, "weight": 0.9, "value": 170, "durability": 620.0,
		"desc": "Pistola austríaca de 9 mm amb el bastidor de plàstic. Lleugera, ràpida i amb molts trets.",
	},
	&"colt_1911": {
		"name": "Colt 1911", "type": Attribute.PLOM, "damage": 17.0, "rate": 2.0,
		"mag": 7, "reload": 1.5, "crit": 0.09, "crit_mult": 2.1, "weight": 1.2, "value": 190, "durability": 560.0,
		"desc": "Pistola del .45 amb galtes de noguera. Pocs trets, però cadascun fa mal.",
	},
	&"colt_python": {
		"name": "Colt Python", "type": Attribute.PLOM, "damage": 27.0, "rate": 1.2,
		"mag": 6, "reload": 2.6, "crit": 0.14, "crit_mult": 2.5, "weight": 1.4, "value": 280, "durability": 520.0,
		"desc": "Revòlver del .357 Magnum. Sis cartutxos, un retrocés brutal i poca pressa per recarregar.",
	},
	# --- Subfusells -------------------------------------------------------------
	&"uzi": {
		"name": "Uzi", "type": Attribute.PLOM, "damage": 6.0, "rate": 9.0, "auto": true,
		"mag": 32, "reload": 1.7, "crit": 0.03, "weight": 3.5, "value": 310, "durability": 900.0,
		"desc": "Subfusell israelià de 9 mm. Escup plom sense parar i es menja els carregadors.",
	},
	&"mp5": {
		"name": "MP5", "type": Attribute.PLOM, "damage": 7.5, "rate": 8.0, "auto": true,
		"mag": 30, "reload": 1.9, "crit": 0.05, "weight": 2.9, "value": 380, "durability": 1000.0,
		"desc": "Subfusell alemany de la policia. Més precís que l'Uzi i igual de golafre.",
	},
	# --- Fusells automàtics -----------------------------------------------------
	&"ak47": {
		"name": "AK-47", "type": Attribute.PLOM, "damage": 14.0, "rate": 6.0, "auto": true,
		"mag": 30, "reload": 2.2, "crit": 0.05, "weight": 4.3, "value": 520, "durability": 1500.0,
		"desc": "Fusell d'assalt soviètic d'acer i fusta. Un segle i mig després, encara dispara.",
	},
	&"m4a1": {
		"name": "M4A1", "type": Attribute.PLOM, "damage": 11.5, "rate": 7.5, "auto": true,
		"mag": 30, "reload": 1.9, "crit": 0.07, "weight": 3.4, "value": 560, "durability": 950.0,
		"desc": "Carabina americana de 5,56 mm. Lleugera i ràpida, però vol més manteniment que un AK.",
	},
	&"cetme_c": {
		"name": "CETME C", "type": Attribute.PLOM, "damage": 19.0, "rate": 4.5, "auto": true,
		"mag": 20, "reload": 2.4, "crit": 0.07, "crit_mult": 2.1, "weight": 4.5, "value": 540, "durability": 1100.0,
		"desc": "El fusell reglamentari de la mili espanyola, del 7,62. Pesat, sorollós i contundent.",
	},
	# --- Fusells de precisió i de palanca ---------------------------------------
	&"mauser_m43": {
		"name": "Mauser M43", "type": Attribute.PLOM, "damage": 48.0, "rate": 0.7,
		"mag": 5, "reload": 2.5, "crit": 0.20, "crit_mult": 2.5, "weight": 3.9, "value": 360, "durability": 700.0,
		"desc": "Fusell de forrellat fet a La Corunya. Un tret cada vegada, però que compta.",
	},
	&"dragunov_svd": {
		"name": "Dragunov SVD", "type": Attribute.PLOM, "damage": 36.0, "rate": 1.4,
		"mag": 10, "reload": 2.3, "crit": 0.18, "crit_mult": 2.4, "weight": 4.3, "value": 640, "durability": 800.0,
		"desc": "Fusell de precisió semiautomàtic amb mira òptica. L'eina de qui no es vol acostar.",
	},
	&"winchester_94": {
		"name": "Winchester 94", "type": Attribute.PLOM, "damage": 28.0, "rate": 1.1,
		"mag": 7, "reload": 2.6, "crit": 0.12, "crit_mult": 2.2, "weight": 3.1, "value": 300, "durability": 750.0,
		"desc": "Carabina de palanca amb la culata refeta amb cuir. Vella ja abans del col·lapse.",
	},
	# --- Escopeta ---------------------------------------------------------------
	&"remington_870": {
		"name": "Remington 870", "type": Attribute.ROVELL, "damage": 32.0, "rate": 0.95,
		"mag": 6, "reload": 2.7, "crit": 0.06, "weight": 3.6, "value": 330, "durability": 800.0,
		"desc": "Escopeta de bomba del calibre 12 amb una cartutxera al costat. Neteja passadissos.",
	},
	# --- Armes de tall ----------------------------------------------------------
	&"matxet": {
		"name": "Matxet", "type": Attribute.VIOLENCIA, "damage": 17.0, "rate": 1.9,
		"crit": 0.10, "weight": 0.8, "value": 70, "durability": 480.0,
		"desc": "Matxet d'Albacete de tallar canya, amb el mànec embenat.",
	},
	&"katana": {
		"name": "Katana", "type": Attribute.VIOLENCIA, "damage": 23.0, "rate": 2.0,
		"crit": 0.15, "crit_mult": 2.2, "weight": 1.2, "value": 260, "durability": 420.0,
		"desc": "Sabre japonès despenjat de la paret d'algun col·leccionista. Talla com el primer dia.",
	},
	# --- Energia ----------------------------------------------------------------
	&"taser_x26": {
		"name": "Taser X26", "type": Attribute.VOLTAGE, "damage": 17.0, "rate": 1.2,
		"crit": 0.10, "crit_mult": 1.8, "weight": 0.4, "value": 210, "durability": 380.0,
		"desc": "Pistola elèctrica de la policia, trucada perquè no s'acabin mai els cartutxos.",
	},
}

## Icones ja carregades: `ItemDB` crea definicions noves a cada consulta i, sense
## guardar-les, es tornarien a llegir del disc cada vegada.
static var _icons: Dictionary = {}


static func ids() -> Array:
	return WEAPONS.keys()


static func has(id: StringName) -> bool:
	return WEAPONS.has(id)


static func all() -> Array[ItemDef]:
	var out: Array[ItemDef] = []
	for id in WEAPONS:
		out.append(by_id(id))
	return out


## Definició nova de l'arma, o `null` si no és del catàleg.
static func by_id(id: StringName) -> ItemDef:
	if not WEAPONS.has(id):
		return null
	var row: Dictionary = WEAPONS[id]
	var def := ItemDef.create(
		id, row["name"], ItemDef.Category.WEAPON, row["weight"], row["value"], 1,
		row["type"], row["damage"], 0.0, row["desc"], _icon(id),
		row["durability"], false,
		_field(row, "crit"), _field(row, "crit_mult"), row["rate"], _field(row, "mag"), _field(row, "reload")
	)
	def.automatic = _field(row, "auto")
	return def


static func _icon(id: StringName) -> Texture2D:
	if not _icons.has(id):
		_icons[id] = load(icon_path(id))
	return _icons[id]


static func icon_path(id: StringName) -> String:
	return ICON_DIR + String(id) + ".png"


static func _field(row: Dictionary, key: String) -> Variant:
	return row.get(key, DEFAULTS[key])
