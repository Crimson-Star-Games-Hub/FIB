class_name XpRewards
extends RefCounted
## Experiència que no ve de lluitar: descobrir llocs, convèncer algú i obrir el
## que està tancat. La dels objectius de missió és al camp `xp` de cada objectiu.
##
## Amb tot el contingut d'una partida s'ha d'arribar al nivell 7-10
## (`tests/test_progression.gd` en fa el recompte; amb els descobriments a
## 14 XP, una partida completa en fa ~4.400 i acaba a nivell 7).

## Entrar per primer cop en un lloc amb nom (les cases dels veïns, no).
## Amb 140 pujar de nivell era quasi gratis (el nivell 1 en demana 100): ara
## és només un toc d'exploració, no un nivell sencer. Balanç: 140 / 10 = 14.
const DISCOVERY := 14
## Superar un control d'habilitat en un diàleg: base i extra per cada punt demanat.
const CHECK_BASE := 15
const CHECK_PER_POINT := 3
## Obrir un pany o un terminal amb una habilitat.
const LOCK := 40
## Forçar el pany d'una porta: base, més un punt per cada nivell que demana.
const DOOR_BASE := 5


## Experiència per superar un `check` de diàleg, segons el que demana.
static func for_check(check: Variant) -> int:
	return CHECK_BASE + CHECK_PER_POINT * hardest_minimum(check)


## Experiència per forçar una porta, segons la Mecànica que demana.
static func for_door(level: int) -> int:
	return DOOR_BASE + level


## Mínim més alt que demana un `check`, també dins d'`any` i `all`.
static func hardest_minimum(check: Variant) -> int:
	if not (check is Dictionary):
		return 0
	var data := check as Dictionary
	var hardest := int(data.get("min", 0)) if data.has("attr") else 0
	for key in ["any", "all"]:
		if data.get(key) is Array:
			for sub in data[key]:
				hardest = maxi(hardest, hardest_minimum(sub))
	return hardest


## Clau de `visited_zones` que dóna experiència: les escenes amb fitxa, però no
## cada casa d'El Raso (`...tscn:casa`).
static func is_discovery(zone_key: String) -> bool:
	return zone_key.ends_with(".tscn")
