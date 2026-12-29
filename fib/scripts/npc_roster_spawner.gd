extends Node3D
## Base dels spawners: fa aparèixer tots els NPCs de `roster()`.
##
## Un lloc nou només ha de definir `roster()` amb les fitxes de la seva gent
## (vegeu `npc_factory.gd`) i, si cal, `defaults()` amb el que comparteixen.
## Amb `persistent_prefix()`, cada NPC amb `id` rep l'identificador
## `<prefix>_<id>` i el flag de mort `<prefix>_<id>_mort`.

const NpcFactoryScript := preload("res://scripts/npc_factory.gd")

var _npcs: Array[NPC] = []


func _ready() -> void:
	for sheet in full_roster():
		spawn_npc(sheet)


## Fitxes dels NPCs d'aquest lloc.
func roster() -> Array:
	return []


## Valors comuns a totes les fitxes; cada fitxa els pot sobreescriure.
func defaults() -> Dictionary:
	return {}


func persistent_prefix() -> String:
	return ""


## Fitxes completes, amb els valors comuns i els identificadors aplicats.
func full_roster() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw in roster():
		var sheet: Dictionary = defaults().duplicate()
		sheet.merge(raw as Dictionary, true)
		if not persistent_prefix().is_empty() and not sheet.has("persistent_id"):
			var key := "%s_%s" % [persistent_prefix(), String(sheet["id"]).to_lower()]
			sheet["persistent_id"] = StringName(key)
			sheet["death_flag"] = StringName(key + "_mort")
		out.append(sheet)
	return out


## Crea un NPC a partir de la fitxa (`null` si és mort en una altra escena).
func spawn_npc(sheet: Dictionary) -> NPC:
	var npc := NpcFactoryScript.spawn(self, sheet)
	if npc != null:
		_npcs.append(npc)
	return npc


func spawned_count() -> int:
	return _npcs.size()
