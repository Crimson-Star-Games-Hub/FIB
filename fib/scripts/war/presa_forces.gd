class_name PresaForces
extends RefCounted
## Qui compareix a la batalla de la Presa i per què. Només dades i regles
## pures, sense escena: cada contingent existeix perquè algú hi té un interès
## material i una decisió anterior del jugador ho ha fet possible.
## L'ordre de batalla de `PresaBattle` surt d'aquí. Vegeu [[Missions principals]].

const SIDE_CDE := "cde"
const SIDE_HORDA := "horda"
const POST_BRIDGE := &"pont"
const POST_GATES := &"comportes"
const POST_HALL := &"sala"
const POSTS: Array[StringName] = [POST_BRIDGE, POST_GATES, POST_HALL]

## Part de la rereguarda que el tret orbital esmena quan el jugador el crida a mig combat
## (`PresaCommands.call_orbital`): abans era un retall passiu de les onades, ara és un sol tret, el teu.
const ORBITAL_CUT := 0.25
## Part de la guarnició que és a Terrassa escorcollant l'hospital.
const TERRASSA_CUT := 0.33
## Combatents vius alhora de cada bàndol, com a molt, per perfil de qualitat (de Baix a Ultra): la resta
## espera torn darrere.
const MAX_FOES: Array[int] = [16, 20, 24, 30]
const MAX_FRIENDS: Array[int] = [12, 14, 18, 22]

## `si`: flags que calen (valor exacte); `no`: flags que l'impedeixen; `n_flag`: flag que diu quants són (sense el
## flag, `n`).
const CONTINGENTS: Array[Dictionary] = [
	{"id": &"guardia_presa", "team": SIDE_CDE, "kind": &"cde", "n": 26,
		"nom": "Guarnició de la presa", "per_que": "Hi viuen: si cau la presa, cauen casa seva."},
	{"id": &"riba_nord", "team": SIDE_CDE, "kind": &"torn", "n": 4, "n_flag": "marxa_riba_salvats",
		"nom": "Gent de la riba nord", "per_que": "Van passar el pont corrent i hi tenen la casa, a l'altra banda."},
	{"id": &"torn_nit", "team": SIDE_CDE, "kind": &"torn", "n": 10,
		"nom": "Torn de nit de les turbines", "per_que": "Milicians de la ciutat: sense la presa no hi ha cuines ni forn."},
	{"id": &"raso_carlos", "team": SIDE_CDE, "kind": &"raso", "n": 10, "si": {"govern_raso": "carlos"},
		"nom": "Columna d'El Raso", "per_que": "En Carlos vol cable elèctric fins al poble i ho paga amb homes."},
	{"id": &"terra_treva", "team": SIDE_CDE, "kind": &"terra", "n": 8, "si": {"terra_lliure_treva": true},
		"nom": "Brigada de Terra Lliure", "per_que": "L'hospital de Terrassa opera amb la llum d'aquesta presa."},
	{"id": &"escorta_tecnat", "team": SIDE_CDE, "kind": &"tecnat", "n": 4, "si": {"tecnat_audiencia_feta": true},
		"no": {"peca_destruida": true, "peca_entregada_guarda": true},
		"nom": "Escorta del Tecnat", "per_que": "Granada compra blat de l'Ebre i no el vol comprar a la Horda."},
	{"id": &"port_barcelona", "team": SIDE_CDE, "kind": &"portuari", "n": 6, "si": {"gesta_barcelona_feta": true},
		"nom": "Estibadors de Barcelona", "per_que": "Amb la ruta de Montjuïc oberta, els combois arriben."},
	{"id": &"port_puerto", "team": SIDE_CDE, "kind": &"portuari", "n": 6, "si": {"gesta_puerto_feta": true},
		"nom": "Barquers de Puerto Hundido", "per_que": "Pugen riu amunt amb les barcasses que ja no els roben."},

	{"id": &"colla_brama", "team": SIDE_HORDA, "kind": &"horda", "n": 38,
		"nom": "Colla del cacic Brama", "per_que": "A M-Zero l'aigua es raciona i la colla que pren el riu beu primer."},
	{"id": &"colles_erm", "team": SIDE_HORDA, "kind": &"horda", "n": 16,
		"nom": "Colles de l'erm", "per_que": "Gent de pous secs: han caminat cinc dies cap a l'únic riu que corre."},
	{"id": &"raso_vandalos", "team": SIDE_HORDA, "kind": &"vandalo", "n": 10, "si": {"govern_raso": "vandalo"},
		"nom": "Vàndalos d'El Raso", "per_que": "En Javier paga així la protecció de la Horda."},
	{"id": &"quadrilla_matador", "team": SIDE_HORDA, "kind": &"matador", "n": 8, "si": {"audiencia_gran_matador": true},
		"nom": "Quadrilla del Gran Matador", "per_que": "El Gran Matador no reparteix botí on no ha enviat ningú."},
	{"id": &"penitents", "team": SIDE_HORDA, "kind": &"penitent", "n": 8, "si": {"audiencia_vicari": true},
		"nom": "Penitents del Purgatorio", "per_que": "El Vicari vol ser-hi quan es decideixi què es fa amb l'aigua."},
	{"id": &"guardia_trono", "team": SIDE_HORDA, "kind": &"matador", "n": 5, "si": {"matador_domina_vicari": true},
		"nom": "Guàrdia de la Sala del Trono", "per_que": "Amb el Purgatorio callat, ja no cal vigilar-lo."},
	{"id": &"columna_foc", "team": SIDE_HORDA, "kind": &"penitent", "n": 5, "si": {"vicari_domina_matador": true},
		"nom": "Columna del foc", "per_que": "Els Matadores caminen darrere del sermó, i el sermó també camina."},
]

## Onades de la Horda contra la presa: `lloc: quants`. Creixen: primer tempten, després hi van tots.
const WAVES: Array[Dictionary] = [
	{POST_BRIDGE: 10, POST_GATES: 5},
	{POST_BRIDGE: 11, POST_GATES: 8},
	{POST_BRIDGE: 13, POST_GATES: 10},
	{POST_BRIDGE: 14, POST_GATES: 11},
	{POST_BRIDGE: 15, POST_GATES: 13, POST_HALL: 2},
]
## Des de l'onada `MATADOR_WAVE`, un de cada `MATADOR_EVERY` és Matador.
const MATADOR_WAVE := 1
const MATADOR_EVERY := 5
## Ferits que el metge de la Horda torna a cada onada, i vida dels que arriben sense haver begut (vegeu `PresaRaids`).
const WOUNDED_BACK := 2
const THIRSTY_HP := 0.75
## Defensa de la Confederació quan el jugador ataca amb la Horda, i la gent que envia a recuperar un lloc.
const GARRISON := {POST_BRIDGE: 11, POST_GATES: 8, POST_HALL: 9}
const COUNTERATTACK := 7
## Milicians que la ciutat encara pot enviar als llocs que aguanten.
const CITY_RESERVE := 32
## Escorta de la Capitana, i els qui crida cada cop que la fereixen.
const CAPTAIN_GUARD := 5
## Colla que entra per un lloc perdut: la primera i les que la segueixen mentre no es recupera.
const BREACH_FIRST := 7
const BREACH_MORE := 4


static func player_side(flags: Dictionary) -> String:
	return SIDE_HORDA if bool(flags.get("marxa_costat_horda", false)) else SIDE_CDE


static func _matches(rules: Dictionary, flags: Dictionary) -> bool:
	for flag: String in rules:
		var want: Variant = rules[flag]
		var have: Variant = flags.get(flag, false)
		if typeof(have) != typeof(want) or have != want:
			return false
	return true


static func _any(rules: Dictionary, flags: Dictionary) -> bool:
	return rules.keys().any(func(flag: String) -> bool:
		return flags.get(flag, false) is bool and flags.get(flag, false) == rules[flag])


## Contingents d'un bàndol segons les decisions preses. Cada fila és una còpia
## amb `n` ja corregit.
static func contingents(flags: Dictionary, side: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in CONTINGENTS:
		if row["team"] != side or not _matches(row.get("si", {}), flags) \
				or _any(row.get("no", {}), flags):
			continue
		var copy := row.duplicate(true)
		if row.has("n_flag"):
			copy["n"] = int(flags.get(row["n_flag"], row["n"]))
			if copy["n"] <= 0:
				continue
		if row["id"] == &"guardia_presa" and bool(flags.get("terra_lliure_exposada", false)):
			# La Confederació ha enviat gent a Terrassa a escorcollar l'hospital.
			copy["n"] = int(row["n"]) - roundi(int(row["n"]) * TERRASSA_CUT)
		out.append(copy)
	return out


## Cert si els canons del Tecnat han disparat contra la rereguarda de la Horda.
static func orbital_on_horda(flags: Dictionary) -> bool:
	return String(flags.get("orbital_objectiu", "")) == "horda"


## El Tecnat té la clau i el relé: la peça no és feta trossos ni és de la Guàrdia.
static func tecnat_has_key(flags: Dictionary) -> bool:
	return bool(flags.get("orbital_tecnat_actiu", false)) \
		and not bool(flags.get("peca_destruida", false)) \
		and not bool(flags.get("peca_entregada_guarda", false))


## Hi ha un tret a punt per cridar a mig combat: hi apunta la Horda i encara no s'ha fet.
## Amb la Confederació el crida el jugador; amb la Horda, el dispara el Tecnat contra la teva columna.
static func orbital_ready(flags: Dictionary) -> bool:
	return tecnat_has_key(flags) and orbital_on_horda(flags) \
		and not bool(flags.get("orbital_tret_fet", false))


static func supports_for(flags: Dictionary, side: String) -> int:
	var n := 0
	for row in contingents(flags, side):
		n += int(row["n"])
	return n


## Tots els combatents d'un bàndol, `{kind, nom}`, barrejats perquè cada tongada en porti de tots els contingents.
static func allies(flags: Dictionary, side: String) -> Array[Dictionary]:
	var left := contingents(flags, side)
	var total := supports_for(flags, side)
	var out: Array[Dictionary] = []
	for i in total:
		# El contingent que va més endarrerit respecte del que li toca.
		var best := 0
		for k in left.size():
			if _lag(left[k], i, total) > _lag(left[best], i, total):
				best = k
		left[best]["sent"] = int(left[best].get("sent", 0)) + 1
		out.append({"kind": left[best]["kind"], "nom": left[best]["nom"]})
	return out


static func _lag(row: Dictionary, done: int, total: int) -> float:
	return float(row["n"]) * (done + 1) / total - int(row.get("sent", 0))


## Quants aliats ha de tenir cada lloc quan es defensa: repartits, i un terç de més on el jugador ha
## enviat els reforços (`presa_reforc`).
static func quotas(count: int, flags: Dictionary) -> Dictionary:
	var main := StringName(String(flags.get("presa_reforc", POST_GATES)))
	if not POSTS.has(main):
		main = POST_GATES
	var share := count / 4
	var out := {POST_BRIDGE: share, POST_GATES: share, POST_HALL: share}
	out[main] = count - share * 2
	return out


## Atacants extra que l'enemic guanya pel que el jugador ha deixat fer.
static func enemy_extra(flags: Dictionary, enemy: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for row in contingents(flags, enemy):
		if row.has("si"):
			for i in int(row["n"]):
				out.append(row["kind"])
	return out


## Onades que la presa ha d'aguantar: `{lloc: [tipus, ...]}` per onada. El tret orbital ja no
## retalla res d'entrada: el que esmena ho esmena a mig combat, quan el crides (`PresaCommands`).
static func waves(flags: Dictionary) -> Array[Dictionary]:
	var extra := enemy_extra(flags, SIDE_HORDA)
	var out: Array[Dictionary] = []
	for w in WAVES.size():
		var wave := {}
		for post: StringName in WAVES[w]:
			var squad: Array[StringName] = []
			for i in int(WAVES[w][post]):
				squad.append(&"matador" if w >= MATADOR_WAVE and i % MATADOR_EVERY == 0 else &"horda")
			wave[post] = squad
		out.append(wave)
	for i in extra.size():
		var wave: Dictionary = out[1 + i % (out.size() - 1)]
		(wave[POST_GATES if i % 2 == 0 else POST_BRIDGE] as Array).append(extra[i])
	return out


## Guarnició confederada quan el jugador ataca: `{lloc: [tipus, ...]}`.
static func garrison(flags: Dictionary) -> Dictionary:
	var out := {}
	for post: StringName in GARRISON:
		var n := int(GARRISON[post])
		if bool(flags.get("terra_lliure_exposada", false)):
			n -= roundi(n * TERRASSA_CUT)
		var squad: Array[StringName] = []
		for i in n:
			squad.append(&"torn" if i % 3 == 2 else &"cde")
		out[post] = squad
	# Els contingents que han vingut per les decisions del jugador es reparteixen; la meitat, de reserva.
	var extra := enemy_extra(flags, SIDE_CDE)
	for i in range(0, extra.size(), 2):
		(out[POSTS[(i / 2 + 1) % POSTS.size()]] as Array).append(extra[i])
	return out


static func limit(table: Array[int]) -> int:
	return table[clampi(GameSettings.quality_preset, 0, table.size() - 1)]


## Què dirà l'oficial que hi ha: una línia per contingent, amb el perquè.
static func roll_call(flags: Dictionary, side: String) -> String:
	var lines: Array[String] = []
	for row in contingents(flags, side):
		lines.append("%s (%d)" % [row["nom"], row["n"]])
	return ". ".join(lines) + "."
