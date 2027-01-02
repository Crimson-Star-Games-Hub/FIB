class_name StoryEvents
extends RefCounted
## Moments importants de la història que es poden provar sense jugar tot el que hi porta (F1 → ESDEVENIMENTS).
##
## Cada fila d'`EVENTS` diu on passa, què se suposa que ja ha fet el jugador (`flags`, `fetes`) i què porta a sobre.
## `start()` primer neteja les trames principals, perquè el mateix moment es pugui repetir tants cops com calgui i
## no hi quedin restes del que s'hagi jugat abans. Un esdeveniment nou és una fila. Vegeu [[Mecàniques del joc]].
##
##   id, grup, nom, text  què es veu al menú
##   lloc                 fitxa de l'escena; `at` i `yaw` o `arribada` diuen on surt el jugador
##   flags, fetes         flags activats i missions ja cobrades
##   missio               la que queda en seguiment
##   objectes             id → quants
##   suports              bàndol que pot rebre tots els suports de la batalla
##   neteja               prefixos de més que s'esborren (la Successió només es toca si l'esdeveniment en va)

const Registry := preload("res://scripts/locations/location_registry.gd")
## Prefix de les arribades que resol `SceneTransitions.arrival()`.
const ARRIVAL_PREFIX := "esdeveniment_"

const GROUP_PIECE := "LA PEÇA DE L'ALCALDE"
const GROUP_CDE := "GESTES · CONFEDERACIÓ"
const GROUP_HORDA := "GESTES · HORDA"
const GROUP_WAR := "LA GUERRA PER LA PRESA"
const GROUP_RASO := "LA SUCCESSIÓ D'EL RASO"

## Flags de les trames principals, per prefix.
const STORY_PREFIXES: Array[String] = ["alcalde_", "carlos_sap_alcalde", "salma_estela", "salma_peca", "cambista_cita",
	"cambista_provat", "peca_", "orbital_", "guardia_enviat", "final_guarda", "tecnat_audiencia", "granada_alcalde_",
	"gesta_", "cauce_puerto_", "dique_", "montjuic_", "terra_lliure_", "terra_proves_", "cde_", "asamblea_president",
	"arena_", "penitencia_", "sgh_", "audiencia_", "matador_domina", "vicari_domina", "mzero_",
	"marxa_", "escaramussa_", "batalla_", "presa_", "comporta_", "gascon_"]
const SUCCESSION_PREFIXES: Array[String] = ["successio_", "govern_raso", "assalt_", "anarquia_raso", "camp_", "javier",
	"vandal_", "ajuntament_", "sargento_", "carlos_mort"]
## Morts, ferits i botins que es tornen a posar com al principi.
const ACTOR_PREFIXES: Array[String] = ["alcalde_bosc", "raso_traginer_port", "venta_contador_", "guardia_peca", "guardia_enviat", "cauce_", "dique_", "montjuic_",
	"puerto_gesta", "asamblea_", "arena_os", "mzero_", "riba_", "escaramussa_", "presa_", "hospital_universitari_"]
const STORY_QUESTS: Array[StringName] = [&"rastre_alcalde", &"estela_peca", &"gesta_puerto", &"gesta_barcelona", &"gesta_terra",
	&"gesta_horda", &"penitencia_horda", &"preparacio_cde", &"marxa_ebre", &"riba_nord", &"batalla_presa"]
const STORY_ITEMS: Array[StringName] = [&"clau_orbital", &"itinerari_alcalde"]

# --- El que se suposa que ja ha passat ---------------------------------------
# Les llistes que en sumen d'altres són `static var` perquè GDScript no suma llistes dins d'una constant.
const AWAKE: Array[String] = ["parlar_amb_alcalde", "talked_president", "tt_inhib_dialeg", "tt_inhib_ja_parlat"]
const MAYOR: Array[String] = ["alcalde_marxat", "alcalde_emboscat", "alcalde_noticia"]
const MAYOR_FOUND: Array[String] = ["alcalde_marxat", "alcalde_emboscat", "alcalde_noticia", "alcalde_vist",
	"carlos_sap_alcalde"]
static var PIECE: Array = MAYOR_FOUND + ["salma_estela_fet"]
static var DEED_CDE: Array = MAYOR_FOUND + ["gesta_puerto_iniciada", "cauce_puerto_net", "dique_control_net",
	"gesta_puerto_feta", "gesta_cde", "cde_audiencia_convocada"]
static var READY_CDE: Array = DEED_CDE + ["cde_audiencia_feta", "cde_preparacio_parlada", "presa_vist_comportes",
	"presa_vist_sala", "cde_preparacio_informada", "marxa_iniciada", "marxa_costat_cde", "marxa_costat_fet", "marxa_riba_armada"]
const CAMP: Array[String] = ["marxa_riba_caigut", "marxa_riba_feta", "escaramussa_armada"]
static var DEED_HORDA: Array = MAYOR_FOUND + ["gesta_horda_iniciada", "arena_oberta", "arena_guanyada",
	"gesta_horda_feta", "sgh_matador_convocada"]
static var READY_HORDA: Array = DEED_HORDA + ["marxa_iniciada", "marxa_costat_horda", "marxa_costat_fet", "marxa_riba_armada"]
const MARCHED: Array[String] = ["marxa_riba_caigut", "marxa_riba_feta", "escaramussa_armada", "escaramussa_guanyada", "marxa_combustible", "marxa_subministrament_fet",
	"batalla_presa_armada"]
const DONE_MAYOR: Array[StringName] = [&"despertar", &"rastre_alcalde"]
static var DONE_CDE: Array = DONE_MAYOR + [&"gesta_puerto"]
static var DONE_HORDA: Array = DONE_MAYOR + [&"gesta_horda"]

## Tots els suports que es poden portar a la batalla, per bàndol.
const SUPPORTS := {
	"cde": {"govern_raso": "carlos", "successio_resolta": true, "gesta_terra_feta": true, "terra_lliure_treva": true,
		"gesta_barcelona_feta": true, "tecnat_audiencia_feta": true},
	"horda": {"govern_raso": "vandalo", "successio_resolta": true, "audiencia_gran_matador": true,
		"audiencia_vicari": true, "matador_domina_vicari": true},
}

static var EVENTS: Array[Dictionary] = [
	# --- La guerra -----------------------------------------------------------
	{"id": "presa_cde", "grup": GROUP_WAR, "nom": "Batalla de la Presa · amb la Confederació (defensar)",
		"text": "Cinc onades de la Horda, més de cent persones, i el cacic Brama a l'última. Surts a la ciutat, al costat de la capitana, i la sirena ja ha sonat.",
		"lloc": "zaragoza", "at": Vector3(-33.0, 5.2, 8.0), "yaw": 0.0, "suports": "cde",
		"flags": READY_CDE + MARCHED, "fetes": DONE_CDE + [&"preparacio_cde", &"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	{"id": "presa_horda", "grup": GROUP_WAR, "nom": "Batalla de la Presa · amb la Horda (atacar)",
		"text": "Cal prendre el pont, les comportes i la sala en un quart d'hora: hi ha una metralladora, franctiradors i, al final, la Capitana Gascón. Surts a l'entrada del campament.",
		"lloc": "zaragoza", "at": Vector3(46.0, 5.2, -96.0), "yaw": PI, "suports": "horda",
		"flags": READY_HORDA + MARCHED, "fetes": DONE_HORDA + [&"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	{"id": "presa_brama", "grup": GROUP_WAR, "nom": "Batalla de la Presa · última onada i cacic Brama",
		"text": "La defensa, directament a la cinquena onada. En Brama baixa pel pont amb tota la gent que li queda.",
		"lloc": "zaragoza", "at": Vector3(48.6, 5.2, 9.0), "yaw": 0.0, "suports": "cde",
		"flags": _with(READY_CDE + MARCHED, {"batalla_presa_onada": 4}),
		"fetes": DONE_CDE + [&"preparacio_cde", &"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	{"id": "presa_orbital", "grup": GROUP_WAR, "nom": "Batalla de la Presa · el tret orbital i les comportes",
		"text": "La defensa a la quarta onada, amb el pont i les comportes perduts. El designador és a la sala de turbines, al costat del quadre; la palanca, a la passera.",
		"lloc": "zaragoza", "at": Vector3(-33.0, 5.2, 8.0), "yaw": 0.0, "suports": "cde",
		"flags": _with(READY_CDE + MARCHED + ["orbital_tecnat_actiu", "orbital_objectiu_triat"], {"orbital_objectiu": "horda",
			"batalla_presa_onada": 3, "presa_caigut_pont": true, "presa_caigut_comportes": true}),
		"fetes": DONE_CDE + [&"preparacio_cde", &"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	{"id": "presa_gascon", "grup": GROUP_WAR, "nom": "Batalla de la Presa · duel amb la Capitana Gascón",
		"text": "L'atac amb el pont i les comportes ja preses. Només queda la sala de turbines, i la Capitana no s'aparta.",
		"lloc": "zaragoza", "at": Vector3(-8.0, 5.2, 9.0), "yaw": PI * 0.5, "suports": "horda",
		"flags": _with(READY_HORDA + MARCHED, {"presa_caigut_pont": true, "presa_caigut_comportes": true}),
		"fetes": DONE_HORDA + [&"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	{"id": "riba_cde", "grup": GROUP_WAR, "nom": "La riba nord · amb la Confederació (cobrir la fugida)",
		"text": "Surts al cap del pont. Quan el creuis, la Horda baixarà pel camí del nord: fes passar la gent de la riba. El control cau sempre.",
		"lloc": "zaragoza", "at": Vector3(46.5, 5.2, 9.0), "yaw": 0.0, "flags": READY_CDE,
		"fetes": DONE_CDE + [&"preparacio_cde"], "missio": &"riba_nord"},
	{"id": "riba_horda", "grup": GROUP_WAR, "nom": "La riba nord · amb la Horda (prendre el Control Norte)",
		"text": "Surts al camí, amb l'avantguarda. Hi ha guàrdies al control i un tirador a la torre.",
		"lloc": "zaragoza", "arribada": &"zaragoza_cami_nord", "flags": READY_HORDA,
		"fetes": DONE_HORDA, "missio": &"riba_nord"},
	{"id": "riba_ocupada_cde", "grup": GROUP_WAR, "nom": "La riba plena · el pont amb la Horda a l'altra banda",
		"text": "L'escaramussa ja s'ha guanyat i la batalla encara no ha començat. Prova de creuar: no s'hi ha de poder passar.",
		"lloc": "zaragoza", "at": Vector3(46.5, 5.2, 9.0), "yaw": 0.0, "flags": READY_CDE + CAMP + ["escaramussa_guanyada"],
		"fetes": DONE_CDE + [&"preparacio_cde", &"riba_nord"], "missio": &"marxa_ebre", "objectes": {&"combustible": 20}},
	{"id": "riba_ocupada_horda", "grup": GROUP_WAR, "nom": "La riba plena · el pont amb la Confederació a l'altra banda",
		"text": "El mateix des del campament de la Horda.",
		"lloc": "zaragoza", "arribada": &"zaragoza_campament", "flags": READY_HORDA + CAMP + ["escaramussa_guanyada"],
		"fetes": DONE_HORDA + [&"riba_nord"], "missio": &"marxa_ebre", "objectes": {&"kit_primers_auxilis": 4}},
	{"id": "pont_cde", "grup": GROUP_WAR, "nom": "Escaramussa del pont · amb la Confederació",
		"text": "Cal netejar el Puente de Piedra i després portar combustible o farmacioles a la capitana.",
		"lloc": "zaragoza", "at": Vector3(46.0, 5.2, 11.0), "yaw": 0.0, "flags": READY_CDE + CAMP,
		"fetes": DONE_CDE + [&"preparacio_cde", &"riba_nord"], "missio": &"marxa_ebre", "objectes": {&"combustible": 20}},
	{"id": "pont_horda", "grup": GROUP_WAR, "nom": "Escaramussa del pont · amb la Horda",
		"text": "El mateix pont des de l'altra riba. En acabat, parla amb en Rejón.",
		"lloc": "zaragoza", "at": Vector3(46.0, 5.2, -68.0), "yaw": PI, "flags": READY_HORDA + CAMP,
		"fetes": DONE_HORDA + [&"riba_nord"], "missio": &"marxa_ebre", "objectes": {&"kit_primers_auxilis": 4}},
	{"id": "decidir_cde", "grup": GROUP_WAR, "nom": "Què se'n fa de la presa · guanya la Confederació",
		"text": "La batalla s'ha guanyat. Ets davant del quadre general. Amb tots els suports surt també la comuna.",
		"lloc": "zaragoza", "at": Vector3(-33.6, 5.2, -1.3), "yaw": PI * 0.5, "suports": "cde",
		"flags": READY_CDE + MARCHED + ["batalla_presa_resolta", "batalla_presa_guanyada", "batalla_cde_guanyada"],
		"fetes": DONE_CDE + [&"preparacio_cde", &"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	{"id": "decidir_horda", "grup": GROUP_WAR, "nom": "Què se'n fa de la presa · guanya la Horda",
		"text": "El mateix quadre, amb la ciutat en mans de la Horda.",
		"lloc": "zaragoza", "at": Vector3(-33.6, 5.2, -1.3), "yaw": PI * 0.5, "suports": "horda",
		"flags": READY_HORDA + MARCHED + ["batalla_presa_resolta", "batalla_presa_guanyada", "batalla_horda_guanyada"],
		"fetes": DONE_HORDA + [&"riba_nord", &"marxa_ebre"], "missio": &"batalla_presa"},
	# --- La peça -------------------------------------------------------------
	{"id": "noticia", "grup": GROUP_PIECE, "nom": "La notícia arriba a El Raso",
		"text": "L'Alcalde ja és mort i ningú no t'ho ha dit. Surts de l'Ajuntament: a la plaça hi ha un traginer que et crida.",
		"lloc": "raso", "arribada": &"raso_from_ajuntament", "flags": ["alcalde_marxat", "alcalde_emboscat"],
		"fetes": [&"despertar"]},
	{"id": "venta", "grup": GROUP_PIECE, "nom": "El cos de l'Alcalde a la Venta del Contador",
		"text": "El setge ja ha passat. Arribes per la carretera: l'Alcalde és a la porta, amb l'itinerari a sobre.",
		"lloc": "venta_contador", "arribada": &"fast_travel_venta_contador", "flags": MAYOR,
		"fetes": [&"despertar"], "missio": &"rastre_alcalde"},
	{"id": "android", "grup": GROUP_PIECE, "nom": "L'android de la Guàrdia, a la platja",
		"text": "L'escorta espera la recollida a la vora de l'aigua, a ponent del buc, amb la clau orbital al xassís.",
		"lloc": "platja_naufragi", "arribada": &"fast_travel_naufragi", "flags": PIECE, "fetes": DONE_MAYOR,
		"missio": &"estela_peca", "objectes": {&"itinerari_alcalde": 1}},
	{"id": "clau_salma", "grup": GROUP_PIECE, "nom": "La clau orbital · destruir-la amb la Salma",
		"text": "Ets amb la Salma a El Ensanche i portes la clau. Demana Electrònica 40. El Cambista, que la vendria a les illes, és a prop.",
		"lloc": "caos_ensanche", "at": Vector3(30.0, 0.2, -16.0), "yaw": 0.0, "flags": PIECE,
		"fetes": DONE_MAYOR + [&"estela_peca"], "objectes": {&"clau_orbital": 1}},
	{"id": "clau_tecnat", "grup": GROUP_PIECE, "nom": "La clau orbital · lliurar-la al Tecnat",
		"text": "Ets davant de la Subh, a Granada, amb la clau. Després pots demanar audiència i triar el blanc del tret.",
		"lloc": "granada", "at": Vector3(-4.8, 6.4, -22.0), "yaw": PI * 0.5,
		"flags": PIECE + ["granada_4112_conegut"], "fetes": DONE_MAYOR + [&"estela_peca"],
		"objectes": {&"clau_orbital": 1}},
	{"id": "clau_guarda", "grup": GROUP_PIECE, "nom": "La clau orbital · la Guàrdia i la fi del món",
		"text": "L'oficial de les illes espera al Dique. Si li dones la clau, s'acaba la partida.",
		"lloc": "puerto_hundido_dique", "at": Vector3(10.0, 0.8, -22.5), "yaw": 0.0,
		"flags": PIECE + ["cambista_cita_guarda"], "fetes": DONE_MAYOR + [&"estela_peca"],
		"objectes": {&"clau_orbital": 1}},
	# --- Gestes de la Confederació -------------------------------------------
	{"id": "gesta_puerto", "grup": GROUP_CDE, "nom": "Puerto Hundido · El Cauce i El Dique ocupats",
		"text": "Surts al Cauce. Cal fer fora la colla d'aquí i la del Dique.",
		"lloc": "puerto_hundido_cauce", "flags": MAYOR_FOUND + ["gesta_puerto_iniciada"], "fetes": DONE_MAYOR,
		"missio": &"gesta_puerto"},
	{"id": "gesta_barcelona", "grup": GROUP_CDE, "nom": "Barcelona · la pujada de Montjuïc",
		"text": "El control i la torre del telefèric, ocupats.",
		"lloc": "barcelona_montjuic", "flags": MAYOR_FOUND + ["gesta_barcelona_iniciada"], "fetes": DONE_MAYOR,
		"missio": &"gesta_barcelona"},
	{"id": "gesta_terra", "grup": GROUP_CDE, "nom": "Terrassa · les proves de Terra Lliure",
		"text": "Dues coses per mirar al campus de l'hospital, i la Doctora Vila a l'entrada.",
		"lloc": "hospital_universitari", "flags": MAYOR_FOUND + ["gesta_terra_iniciada"], "fetes": DONE_MAYOR,
		"missio": &"gesta_terra"},
	{"id": "president", "grup": GROUP_CDE, "nom": "Zaragoza · audiència amb el President",
		"text": "La gesta és feta i el President t'espera a l'Estrado. Després, la Clara t'envia a mirar la presa.",
		"lloc": "zaragoza_asamblea", "flags": DEED_CDE, "fetes": DONE_CDE, "relacions": {&"confederacio_ebre": 20}},
	# --- Gestes de la Horda --------------------------------------------------
	{"id": "arena", "grup": GROUP_HORDA, "nom": "M-Zero · l'ós de la Monumental",
		"text": "Ets al costat de la campana. En tocar-la surt l'ós. Ja portes els dos nuclis per a en Brama.",
		"lloc": "m_zero_monumental", "at": Vector3(1.6, 0.2, -3.0), "yaw": 0.0,
		"flags": MAYOR_FOUND + ["gesta_horda_iniciada"], "fetes": DONE_MAYOR, "missio": &"gesta_horda",
		"objectes": {&"nucli_sentinella": 2}},
	{"id": "penitencia", "grup": GROUP_HORDA, "nom": "M-Zero · la penitència de Zona Cero",
		"text": "El pla de vidre on el Purgatorio fa agenollar la gent vuit hores.",
		"lloc": "m_zero", "at": Vector3(0.0, 0.3, -34.0), "yaw": 0.0,
		"flags": MAYOR_FOUND + ["penitencia_iniciada"], "fetes": DONE_MAYOR, "missio": &"penitencia_horda"},
	{"id": "tron", "grup": GROUP_HORDA, "nom": "M-Zero · el Gran Matador i el Vicari",
		"text": "Tots dos t'han convocat a la Sala del Trono. Parla amb tots dos i pots fer que un mani sobre l'altre.",
		"lloc": "m_zero_monumental", "at": Vector3(41.5, 0.2, -14.0), "yaw": 0.0,
		"flags": DEED_HORDA + ["penitencia_iniciada", "penitencia_feta", "sgh_vicari_convocada"],
		"fetes": DONE_HORDA + [&"penitencia_horda"], "relacions": {&"segona_gran_horda": 30}},
	# --- La Successió --------------------------------------------------------
	{"id": "successio", "grup": GROUP_RASO, "nom": "L'Alcalde ha marxat: qui mana ara?",
		"text": "Comença la Successió. Ets davant de l'Ajuntament i els quatre candidats són al seu lloc.",
		"lloc": "raso", "arribada": &"raso_from_ajuntament", "flags": ["alcalde_marxat"], "fetes": [&"despertar"],
		"missio": &"successio", "neteja": SUCCESSION_PREFIXES},
	{"id": "assalt_camp", "grup": GROUP_RASO, "nom": "Assalt al camp dels Vàndalos, amb en Carlos",
		"text": "Tres guàrdies d'El Raso t'acompanyen. Cal acabar amb els quatre Vàndalos del camp.",
		"lloc": "camp_vandals", "flags": {"alcalde_marxat": true, "successio_decidida": true,
			"successio_candidat": "carlos", "successio_carlos_sargento": true, "assalt_camp_en_curs": true},
		"fetes": [&"despertar"], "missio": &"successio", "neteja": SUCCESSION_PREFIXES},
	{"id": "assalt_ajuntament", "grup": GROUP_RASO, "nom": "Assalt a l'Ajuntament, amb en Javier",
		"text": "Entres amb en Javier i els seus. Cal acabar amb en Carlos i la guàrdia.",
		"lloc": "ajuntament", "flags": {"alcalde_marxat": true, "successio_decidida": true,
			"successio_candidat": "vandalo", "assalt_ajuntament_en_curs": true},
		"fetes": [&"despertar"], "missio": &"successio", "neteja": SUCCESSION_PREFIXES},
]

## Equip per poder provar els combats amb un personatge acabat de crear.
const LOADOUT := {&"m4a1": 1, &"municio_plom": 240, &"armilla_antibales": 1, &"kit_primers_auxilis": 3}


static func _with(flags: Array, more: Dictionary) -> Dictionary:
	var out := more.duplicate()
	for flag: String in flags:
		out[flag] = true
	return out


static func by_id(id: String) -> Dictionary:
	for event in EVENTS:
		if event["id"] == id:
			return event
	return {}


static func groups() -> Array[String]:
	var out: Array[String] = []
	for event in EVENTS:
		if not event["grup"] in out:
			out.append(event["grup"])
	return out


## Lloc exacte on surt el jugador, per a `SceneTransitions.arrival()`.
static func arrival(key: String) -> Dictionary:
	var event := by_id(key.trim_prefix(ARRIVAL_PREFIX))
	return {"position": event["at"], "yaw": event["yaw"]} if event.has("at") else {}


## Deixa la partida a punt per a l'esdeveniment. Retorna el mateix que `FreeTravel.to_scene()`: `ok`, `reason`,
## `scene_path` i `title`; canviar d'escena és cosa de qui la crida.
static func start(id: String, all_supports := false, equipped := true) -> Dictionary:
	var event := by_id(id)
	if event.is_empty():
		return {"ok": false, "reason": "Aquest esdeveniment no existeix."}
	# Comprova el lloc abans de tocar res, i desa la partida de debò: a partir d'aquí ja no es desa sola.
	var trip := FreeTravel.to_scene(event["lloc"])
	if not trip["ok"]:
		return trip
	SaveGame.autosave_now(true)
	GameState.cheat_event = StringName(id)
	GameState.woke_up = true
	_wipe(event)
	_set_flags(event, all_supports)
	_set_quests(event)
	_give(event, equipped)
	var place: StringName = Registry.by_id(event["lloc"]).provincial
	if place != &"":
		GameState.discover_provincial_location(place)
	if event.has("at"):
		GameState.set_pending_arrival(StringName(ARRIVAL_PREFIX + id))
	elif event.has("arribada"):
		GameState.set_pending_arrival(event["arribada"])
	return trip


static func _has_prefix(text: String, prefixes: Array) -> bool:
	return prefixes.any(func(prefix: String) -> bool: return text.begins_with(prefix))


static func _wipe(event: Dictionary) -> void:
	var prefixes: Array = STORY_PREFIXES + (event.get("neteja", []) as Array)
	for flag: String in DialogueManager.flags.keys():
		if _has_prefix(flag, prefixes):
			DialogueManager.flags.erase(flag)
	# El botí d'un cos porta el nom del cos al mig de la clau: per això s'hi busca, i no només al principi.
	var actors: Array = ACTOR_PREFIXES + (event.get("neteja", []) as Array)
	for memory: Dictionary in [GameState.dead_enemies, GameState.actor_states, GameState.looted_items]:
		for key: Variant in memory.keys():
			if actors.any(func(prefix: String) -> bool: return prefix in String(key)):
				memory.erase(key)
	for item in STORY_ITEMS:
		var count := GameState.inventory.count_of(item)
		if count > 0:
			GameState.inventory.remove_item(item, count)


## Es posen directament, sense avisar: l'escena que es deixa enrere no ha de reaccionar a res d'això.
static func _set_flags(event: Dictionary, all_supports: bool) -> void:
	var flags := {}
	for flag in AWAKE:
		flags[flag] = true
	if event["flags"] is Dictionary:
		flags.merge(event["flags"], true)
	else:
		for flag: String in event["flags"]:
			flags[flag] = true
	if all_supports and event.has("suports"):
		flags.merge(SUPPORTS[event["suports"]], true)
	DialogueManager.flags.merge(flags, true)


static func _set_quests(event: Dictionary) -> void:
	var data := QuestManager.to_save_data()
	var reset: Array = STORY_QUESTS + event["fetes"]
	if event.has("neteja"):
		reset.append(&"successio")
	for quest: StringName in reset:
		for table: String in ["status", "progress", "deadlines", "deadline_pending", "pending_rewards", "claimed_rewards"]:
			data[table].erase(String(quest))
	for quest: StringName in event["fetes"]:
		data["status"][String(quest)] = QuestManager.Status.COMPLETED
		data["claimed_rewards"][String(quest)] = true
	data["tracked"] = String(event.get("missio", ""))
	# En restaurar-les, les que comencen per un flag activat s'engeguen soles amb el progrés que toca.
	QuestManager.restore_from_save_data(data)


static func _give(event: Dictionary, equipped: bool) -> void:
	var wanted: Dictionary = event.get("objectes", {}).duplicate()
	if equipped:
		for item: StringName in LOADOUT:
			wanted[item] = maxi(int(wanted.get(item, 0)), LOADOUT[item])
	for item: StringName in wanted:
		var missing := int(wanted[item]) - GameState.inventory.count_of(item)
		if missing > 0:
			GameState.force_add_item(ItemDB.by_id(item), missing)
	if equipped:
		for item: StringName in LOADOUT:
			if GameState.is_equipable(ItemDB.by_id(item)):
				GameState.equip(item)
	var relations: Dictionary = event.get("relacions", {})
	for faction: StringName in relations:
		if GameState.get_faction_relation(faction) < relations[faction]:
			GameState.set_faction_relation(faction, relations[faction])
	GameState.cheat_full_heal()
