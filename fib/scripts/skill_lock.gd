class_name SkillLock
extends RefCounted
## Pany que només s'obre amb prou habilitat: forçat (Astúcia o Mecànica) o
## electrònic (Electrònica). N'hi ha prou amb una de les habilitats. El fan
## servir els contenidors del `LootPropCatalog` que declaren `lock`.

const FORCED: Array[StringName] = [Attribute.ASTUCIA, Attribute.MECANICA]
const ELECTRONIC: Array[StringName] = [Attribute.ELECTRONICA]

var skills: Array[StringName] = []
var minimum := 0


func _init(p_skills: Array[StringName] = [], p_minimum: int = 0) -> void:
	skills = p_skills
	minimum = p_minimum


## Cert si el jugador el sap obrir.
func can_open() -> bool:
	for skill in skills:
		if GameState.get_attribute(skill) >= minimum:
			return true
	return false


## "Astúcia o Mecànica 20".
func requirement() -> String:
	var names: Array[String] = []
	for skill in skills:
		names.append(Attribute.display_name(skill))
	return "%s %d" % [" o ".join(names), minimum]
