extends RefCounted
## Crea NPCs a partir d'una **fitxa**: un diccionari on cada clau és el nom
## d'una propietat de `NPC` (`display_name`, `model_id`, `dialogue_id`,
## `faction`, `max_hp`...). És l'únic lloc que en fa `NPC.new()`.
##
## A més de les propietats, la fitxa admet:
##   - `id`: nom del node.
##   - `position` i `yaw`: on apareix i cap on mira.
##   - `home`: casa on dorm (clau de `HouseRegistry`).
##   - `groups` i `metas`: grups i metadades del node.
##
## Sense `patrol_route`, l'NPC es queda quiet al seu lloc. Una clau que no
## existeix dona error: així una errada d'escriptura no passa desapercebuda.
## Guia: `documentation/FIB/Afegir un NPC nou.md`.

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const SPECIAL_KEYS: Array[String] = ["id", "position", "yaw", "home", "groups", "metas"]
## Espera d'un NPC sense ruta: a la pràctica, no es mou mai.
const STAND_WAIT := 999.0


## Crea l'NPC de la fitxa sense afegir-lo a l'escena.
static func build(sheet: Dictionary) -> NPC:
	var npc := NPC.new()
	if sheet.has("id"):
		npc.name = String(sheet["id"])
	npc.position = sheet.get("position", Vector3.ZERO)
	npc.rotation.y = float(sheet.get("yaw", 0.0))
	if not sheet.has("patrol_route"):
		npc.patrol_route = [npc.position]
		npc.patrol_speed = 0.0
		npc.patrol_wait = STAND_WAIT
	for key in sheet:
		if SPECIAL_KEYS.has(String(key)):
			continue
		if not String(key) in npc:
			push_error("Fitxa d'NPC '%s': la propietat '%s' no existeix" % [
				sheet.get("display_name", sheet.get("id", "?")), key])
			continue
		var value: Variant = sheet[key]
		if value is Array or value is Dictionary:
			# Les fitxes són constants compartides i l'NPC en modifica la còpia.
			value = value.duplicate(true)
		npc.set(String(key), value)
	if sheet.has("home"):
		npc.home_position = _home_position(StringName(sheet["home"]))
	for group in sheet.get("groups", []):
		npc.add_to_group(StringName(group))
	var metas: Dictionary = sheet.get("metas", {})
	for meta in metas:
		npc.set_meta(StringName(meta), metas[meta])
	return npc


## Crea l'NPC i l'afegeix a `parent` tenint en compte si ja havia mort: surt
## viu, com a cadàver, o retorna `null` si el seu cadàver és en una altra escena.
static func spawn(parent: Node, sheet: Dictionary) -> NPC:
	var npc := build(sheet)
	var gs := parent.get_node_or_null("/root/GameState")
	if NpcPersistenceScript.apply(npc, gs, NpcPersistenceScript.scene_path_for(parent)) == "absent":
		npc.free()
		return null
	parent.add_child(npc)
	return npc


static func _home_position(home: StringName) -> Variant:
	var door: Variant = HouseRegistry.home_door(home)
	return door if door is Vector3 else HouseRegistry.generic_home(home)
