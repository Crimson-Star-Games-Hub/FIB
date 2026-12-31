class_name TravelDiscovery
extends RefCounted
## Com se sap que una capital existeix: només s'hi pot viatjar si algú te n'ha parlat, ho has sentit en
## una conversa o ho has llegit. Les fonts són dades del que ja hi ha:
##
##   - Diàlegs: efecte `{"discover_location": "granada"}` i condició `{"knows": "granada"}`.
##   - Converses de fons: camp `discovers` a `converses_npc.json` (sentida sencera i de prop).
##   - Papers i mapes: `ItemDef.discovers`; compta en llegir-los, no en agafar-los.
##   - Fites físiques: `TravelLandmark`.

const PDATA := preload("res://scripts/provincial_map_data.gd")


## El jugador acaba d'obrir un document.
static func read_document(def: ItemDef) -> void:
	if def != null and def.discovers != &"":
		GameState.discover_provincial_location(def.discovers, def.display_name)


## Partides desades quan l'Alcalde encara no obria Granada: si ja s'havia acomiadat, ja en va parlar.
static func migrate(flags: Dictionary) -> void:
	var said_goodbye := bool(flags.get("alcalde_sortida_pendent", false)) \
		or bool(flags.get("alcalde_marxat", false)) and not bool(flags.get("alcalde_mort", false))
	if said_goodbye:
		GameState.discover_provincial_location(PDATA.LOCATION_GRANADA)
