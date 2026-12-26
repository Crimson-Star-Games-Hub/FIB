class_name Armor
extends RefCounted
## Sistema de protecció de la roba i les armadures.
##
## Cada peça de roba declara a `ItemDef.armor_protection` el percentatge enter
## de mal que bloqueja contra cadascun dels 4 tipus (`Attribute.DAMAGE_TYPES`):
## Plom, Violència, Rovell i Voltage. Les proteccions de les peces equipades se
## sumen i es tapen a `MAX_TOTAL_PROTECTION_PERCENT` (40 %).
##
## Regles de disseny:
## - En general la roba protegeix més contra Rovell que contra Plom.
## - Les peces del principi del joc es mouen entre 0 % i 5 % per tipus; les
##   militars són bones contra Violència, Plom i Rovell, i l'única peça
##   "late-game" actual és la caçadora de l'Alcalde (`jaqueta_cuir_blava`).
## - El Voltage gairebé no es pot aturar sense un element aïllant elèctric:
##   les peces sense `insulating` es tapen a `NON_INSULATING_VOLTAGE_CAP` (2 %).

## Límit de protecció d'una sola peça (40 %).
const MAX_PROTECTION_PERCENT := ItemDef.MAX_PROTECTION_PERCENT
## Límit de protecció total amb tota la roba equipada (40 %).
const MAX_TOTAL_PROTECTION_PERCENT := 40
## Sostre de protecció contra Voltage per a peces sense aïllament elèctric.
const NON_INSULATING_VOLTAGE_CAP := 2


## Percentatge efectiu (0..40) d'una peça contra un tipus de mal. Aplica el
## límit de Voltage si la peça no és aïllant.
static func effective_percent(def: ItemDef, damage_type: StringName) -> int:
	if def == null or not Attribute.is_damage_type(damage_type):
		return 0
	var percent := def.protection_percent(damage_type)
	if damage_type == Attribute.VOLTAGE and not def.insulating:
		percent = mini(percent, NON_INSULATING_VOLTAGE_CAP)
	return clampi(percent, 0, MAX_PROTECTION_PERCENT)


## Percentatge total (0..40) que bloquegen unes peces contra un tipus de mal.
static func combined_percent(defs: Array, damage_type: StringName) -> int:
	if not Attribute.is_damage_type(damage_type):
		return 0
	var total := 0
	for raw in defs:
		if raw is ItemDef:
			total += effective_percent(raw as ItemDef, damage_type)
	return mini(total, MAX_TOTAL_PROTECTION_PERCENT)


## Fracció [0..0,40] de mal bloquejada per unes peces contra un tipus.
static func combined_fraction(defs: Array, damage_type: StringName) -> float:
	return float(combined_percent(defs, damage_type)) / 100.0


## Converteix una llista d'ids (o ItemDef) en les definicions existents.
static func defs_for_ids(ids: Array) -> Array[ItemDef]:
	var defs: Array[ItemDef] = []
	for raw in ids:
		var def: ItemDef = null
		if raw is ItemDef:
			def = raw as ItemDef
		else:
			var id := StringName(String(raw))
			if not id.is_empty():
				def = ItemDB.by_id(id)
		if def != null:
			defs.append(def)
	return defs


## Percentatge total (0..40) d'una llista d'ids de peces (p. ex. la roba d'un NPC).
static func combined_ids_percent(ids: Array, damage_type: StringName) -> int:
	return combined_percent(defs_for_ids(ids), damage_type)


## Text de la protecció d'una peça amb tots 4 tipus, per a l'inventari.
static func item_protection_text(def: ItemDef) -> String:
	if def == null:
		return "cap"
	var parts: Array[String] = []
	for dtype in Attribute.DAMAGE_TYPES:
		parts.append("%s %d%%" % [Attribute.display_name(dtype), effective_percent(def, dtype)])
	return " · ".join(parts)


## Text de la protecció total equipada; "cap" si no hi ha cap percentatge actiu.
static func combined_protection_text(defs: Array) -> String:
	var parts: Array[String] = []
	var any_positive := false
	for dtype in Attribute.DAMAGE_TYPES:
		var percent := combined_percent(defs, dtype)
		if percent > 0:
			any_positive = true
		parts.append("%s %d%%" % [Attribute.display_name(dtype), percent])
	if not any_positive:
		return "cap"
	return " · ".join(parts)
