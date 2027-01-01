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

## Baixes que la tria del jugador o les batalles prèvies treuen a cada onada.
const ORBITAL_CUT := 1
const SQUAD_MIN := 1
## Més acompanyants que això no caben a la passera de la presa.
const MAX_ALLIES := 9

## `si`: flags que calen (valor exacte); `no`: flags que l'impedeixen.
const CONTINGENTS: Array[Dictionary] = [
	{"id": &"guardia_presa", "team": SIDE_CDE, "kind": &"cde", "n": 3,
		"nom": "Guarnició de la presa", "per_que": "Hi viuen: si cau la presa, cauen casa seva."},
	{"id": &"raso_carlos", "team": SIDE_CDE, "kind": &"raso", "n": 2, "si": {"govern_raso": "carlos"},
		"nom": "Columna d'El Raso", "per_que": "En Carlos vol cable elèctric fins al poble i ho paga amb homes."},
	{"id": &"terra_treva", "team": SIDE_CDE, "kind": &"terra", "n": 2, "si": {"terra_lliure_treva": true},
		"nom": "Brigada de Terra Lliure", "per_que": "L'hospital de Terrassa opera amb la llum d'aquesta presa."},
	{"id": &"escorta_tecnat", "team": SIDE_CDE, "kind": &"tecnat", "n": 1, "si": {"tecnat_audiencia_feta": true},
		"no": {"peca_destruida": true, "peca_entregada_guarda": true},
		"nom": "Escorta del Tecnat", "per_que": "Granada compra blat de l'Ebre i no el vol comprar a la Horda."},
	{"id": &"port_barcelona", "team": SIDE_CDE, "kind": &"portuari", "n": 1, "si": {"gesta_barcelona_feta": true},
		"nom": "Estibadors de Barcelona", "per_que": "Amb la ruta de Montjuïc oberta, els combois arriben."},
	{"id": &"port_puerto", "team": SIDE_CDE, "kind": &"portuari", "n": 1, "si": {"gesta_puerto_feta": true},
		"nom": "Barquers de Puerto Hundido", "per_que": "Pugen riu amunt amb les barcasses que ja no els roben."},

	{"id": &"colla_brama", "team": SIDE_HORDA, "kind": &"horda", "n": 3,
		"nom": "Colla del cacic Brama", "per_que": "A M-Zero l'aigua es raciona i la colla que pren el riu beu primer."},
	{"id": &"raso_vandalos", "team": SIDE_HORDA, "kind": &"vandalo", "n": 2, "si": {"govern_raso": "vandalo"},
		"nom": "Vàndalos d'El Raso", "per_que": "En Javier paga així la protecció de la Horda."},
	{"id": &"quadrilla_matador", "team": SIDE_HORDA, "kind": &"matador", "n": 2, "si": {"audiencia_gran_matador": true},
		"nom": "Quadrilla del Gran Matador", "per_que": "El Gran Matador no reparteix botí on no ha enviat ningú."},
	{"id": &"penitents", "team": SIDE_HORDA, "kind": &"penitent", "n": 1, "si": {"audiencia_vicari": true},
		"nom": "Penitents del Purgatorio", "per_que": "El Vicari vol ser-hi quan es decideixi què es fa amb l'aigua."},
	{"id": &"guardia_trono", "team": SIDE_HORDA, "kind": &"matador", "n": 1, "si": {"matador_domina_vicari": true},
		"nom": "Guàrdia de la Sala del Trono", "per_que": "Amb el Purgatorio callat, ja no cal vigilar-lo."},
	{"id": &"columna_foc", "team": SIDE_HORDA, "kind": &"penitent", "n": 1, "si": {"vicari_domina_matador": true},
		"nom": "Columna del foc", "per_que": "Els Matadores caminen darrere del sermó, i el sermó també camina."},
]

## Onades de la Horda contra la presa: `lloc: quants`.
const WAVES: Array[Dictionary] = [
	{POST_BRIDGE: 2, POST_GATES: 1},
	{POST_BRIDGE: 2, POST_GATES: 2},
	{POST_BRIDGE: 1, POST_GATES: 3, POST_HALL: 1},
]
## Defensa de la Confederació quan el jugador ataca amb la Horda.
const GARRISON := {POST_BRIDGE: 2, POST_GATES: 2, POST_HALL: 3}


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
		if row["id"] == &"guardia_presa" and bool(flags.get("terra_lliure_exposada", false)):
			# La Confederació ha enviat gent a Terrassa a escorcollar l'hospital.
			copy["n"] = int(row["n"]) - 1
		if row["id"] == &"colla_brama" and orbital_on_horda(flags):
			copy["n"] = int(row["n"]) - ORBITAL_CUT
		out.append(copy)
	return out


## Cert si els canons del Tecnat han disparat contra la rereguarda de la Horda.
static func orbital_on_horda(flags: Dictionary) -> bool:
	return String(flags.get("orbital_objectiu", "")) == "horda"


static func supports_for(flags: Dictionary, side: String) -> int:
	var n := 0
	for row in contingents(flags, side):
		n += int(row["n"])
	return mini(n, MAX_ALLIES)


## Llista `[tipus, nom del contingent]`, un per combatent aliat.
static func allies(flags: Dictionary, side: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row in contingents(flags, side):
		for i in int(row["n"]):
			if out.size() < MAX_ALLIES:
				out.append({"kind": row["kind"], "nom": row["nom"]})
	return out


## On es posa cada aliat que defensa: un a cada lloc i la resta al que el
## jugador ha reforçat (`presa_reforc`).
static func assign_posts(count: int, flags: Dictionary) -> Array[StringName]:
	var main := StringName(String(flags.get("presa_reforc", POST_GATES)))
	if not POSTS.has(main):
		main = POST_GATES
	var out: Array[StringName] = []
	for i in count:
		out.append(POSTS[i] if i < POSTS.size() else main)
	return out


## Atacants extra que l'enemic guanya pel que el jugador ha deixat fer.
static func enemy_extra(flags: Dictionary, enemy: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for row in contingents(flags, enemy):
		if row.has("si"):
			for i in int(row["n"]):
				out.append(row["kind"])
	return out


## Onades que la presa ha d'aguantar: `{lloc: [tipus, ...]}` per onada.
static func waves(flags: Dictionary) -> Array[Dictionary]:
	var extra := enemy_extra(flags, SIDE_HORDA)
	var cut := ORBITAL_CUT if orbital_on_horda(flags) else 0
	var out: Array[Dictionary] = []
	for w in WAVES.size():
		var wave := {}
		for post: StringName in WAVES[w]:
			var squad: Array[StringName] = []
			for i in maxi(SQUAD_MIN, int(WAVES[w][post]) - cut):
				squad.append(&"matador" if w == WAVES.size() - 1 and i == 0 else &"horda")
			wave[post] = squad
		out.append(wave)
	for i in extra.size():
		(out[1 + i % (out.size() - 1)][POST_GATES] as Array).append(extra[i])
	return out


## Guarnició confederada quan el jugador ataca: `{lloc: [tipus, ...]}`.
static func garrison(flags: Dictionary) -> Dictionary:
	var out := {}
	for post: StringName in GARRISON:
		var n := int(GARRISON[post])
		if post == POST_GATES and bool(flags.get("terra_lliure_exposada", false)):
			n -= 1
		var squad: Array[StringName] = []
		for i in n:
			squad.append(&"cde")
		out[post] = squad
	var extra := enemy_extra(flags, SIDE_CDE)
	for i in extra.size():
		(out[POSTS[(i + 1) % POSTS.size()]] as Array).append(extra[i])
	return out


## Què dirà l'oficial que hi ha: una línia per contingent, amb el perquè.
static func roll_call(flags: Dictionary, side: String) -> String:
	var lines: Array[String] = []
	for row in contingents(flags, side):
		lines.append("%s (%d)" % [row["nom"], row["n"]])
	return ". ".join(lines) + "."
