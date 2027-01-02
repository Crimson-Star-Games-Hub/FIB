class_name WarChronicles
extends RefCounted
## Cròniques de la guerra de l'Ebre i de la clau de designació. Cada una té un
## cos i uns quants paràgrafs que depenen del que ha fet el jugador: qui hi va
## anar, què va costar i qui en paga la factura. `SuccessionRegistry` les
## serveix amb les d'El Raso, i el HUD no en veu cap diferència.
##
## Una fila nova: el cos a `BODIES` i, si cal, condicions a `EXTRAS`.

const BODIES := {
	&"presa_cde": {
		"title": "Crònica de la Presa — L'Aixeta i l'Acta",
		"body": "L'endemà, a l'Estrado, van llegir els noms en veu alta. Van trigar més que qualsevol votació.\n\nLa Confederació conserva la presa. Els tributs es mantenen, els torns d'aigua també, i els pobles de riu avall han enviat formatge en lloc de soldats, que és el que sempre envien quan ja ha passat tot.\n\nEl coixinet de la tercera comporta continua sent de plom. Està apuntat per a l'any que ve.",
		"lost": "L'endemà, a l'Estrado, van llegir els noms en veu alta. El teu no era a la llista dels morts, i hi va haver qui ho va trobar una llàstima.\n\nLa Confederació conserva la presa. Els carros de la Horda han tornat al sud amb els bidons buits, i ara a cada bidó li toca més gent.\n\nEl coixinet de la tercera comporta continua sent de plom. Està apuntat per a l'any que ve.",
	},
	&"presa_horda": {
		"title": "Crònica de la Presa — Dos Gots",
		"body": "El primer dia, a M-Zero, ningú no es va creure que n'hi hagués per repetir. Alguns van omplir les sabates.\n\nLa Horda té la presa i cobra per l'aigua, com feien els altres. La tarifa és més baixa i la porta un home amb maça en lloc d'un home amb segell. A Zaragoza diuen que és la barbàrie; a les iurtes diuen que és dimarts i que hi ha sopa.\n\nDels enginyers que feien anar les turbines en queden cinc. Ningú no els pega. Ningú no els deixa marxar.",
		"lost": "El primer dia, a M-Zero, ningú no es va creure que n'hi hagués per repetir. Tu ho vas saber de lluny, per un traginer que reia.\n\nLa Horda té la presa i cobra per l'aigua, com feien els altres. Zaragoza encara vota, però ara vota com es reparteix el que li deixen.\n\nDels enginyers que feien anar les turbines en queden cinc. Ningú no els pega. Ningú no els deixa marxar.",
	},
	&"presa_comuna": {
		"title": "Crònica de la Presa — La Taula Llarga",
		"body": "Hi van posar una taula de portes velles, perquè no n'hi havia cap de prou llarga. Un seient per cada poble que beu, un per als qui fan anar les màquines i un per a l'hospital.\n\nLa primera reunió va durar catorze hores i només van acordar l'hora de la segona. Dues famílies de Zaragoza se n'han anat amb els segells. Els tributs s'han acabat, i amb ells la paga de la guarnició: ara la presa la guarda qui té torn, i alguns s'hi adormen.\n\nEl coixinet de plom, però, l'han canviat. L'havien demanat onze anys seguits els mateixos que ara votaven.",
	},
	&"presa_purga": {
		"title": "Crònica de la Presa — La Nit Neta",
		"body": "El Vicari va fer tancar les comportes al capvespre i els seus van trencar els volants a cops de mall, cantant.\n\nAquella nit es van apagar Zaragoza, el port i mig centenar de pobles que mai no havien sentit parlar del Purgatorio. Al cap d'una setmana, l'aigua sobreeixia per damunt de l'assut i baixava quan volia. Als molins hi ha gent fent cua amb el gra a coll; als pous, gent amb ganivets.\n\nA M-Zero tothom continua tenint set. Ara, com que en té tothom, n'hi ha que en diuen justícia.",
	},
	&"presa_trencada": {
		"title": "Crònica de la Presa — Riu Avall",
		"body": "La primera càrrega va saltar sense que ningú no la sentís, perquè cridaven tots. La segona la van sentir a Tarragona.\n\nL'Ebre va baixar durant sis hores amb tot el que tenia desat des de feia un segle i mig. Es va endur la passera, els cossos de tots dos bàndols, els horts de la ribera i les barques. Després es va quedar en el que és: un riu, amb fang a banda i banda i cap interruptor.\n\nNo l'ha guanyat ningú. A Zaragoza reparteixen aigua amb galledes i a M-Zero ja no tenen on anar a buscar-la.",
	},
	&"final_guarda": {
		"title": "Crònica de la Península — El Cel Obert",
		"body": "L'oficial va dir la veritat: ells creien que era precisa.\n\nLa clau sap dir on, però per corregir el tret cal un relé a terra, i l'únic que queda és a Morón, en mans dels altres. Sense relé, la plataforma fa el que li van ensenyar fa cent cinquanta anys: busca senyals irradiats i dispara al més fort. Després, al següent.\n\nEl primer va ser el Sacromonte. El segon, la torre de l'Ensanche, perquè hi havia una ràdio encesa. Zaragoza tenia els llums de la presa. M-Zero brillava sola.\n\nA El Raso va caure de matinada. Hi havia una cua al mercat.\n\nA les illes ho van apuntar hora per hora, amb bona lletra. A la columna d'observacions hi van escriure: «Desviació superior a la prevista». I després van anar a esmorzar.",
	},
}

## Paràgrafs afegits. `ids`: en quines cròniques; `si`: flags i valor que calen; `no`: flags que l'impedeixen.
const EXTRAS: Array[Dictionary] = [
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna", &"presa_trencada", &"presa_purga"], "si": {"orbital_objectiu": "horda"},
		"text": "Del tret de Morón en queda un cercle de sorra fosa on hi havia la rereguarda, i la meitat eren carros amb criatures. A Granada van estar tres setmanes sense dessalar. Hi van morir trenta-una persones grans, i al registre hi consta «calor»."},
	{"ids": [&"presa_cde", &"presa_comuna"], "si": {"orbital_tret_fet": true},
		"text": "El tret el vas cridar tu, des del quadre de la sala, amb la gent de la Horda encara a mig riu. Ho van sentir a dotze pobles. A Granada ho van apuntar com una decisió a instància de part."},
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna", &"presa_trencada", &"presa_purga"], "si": {"presa_comporta_oberta": true},
		"text": "Les comportes es van obrir a mitja batalla i l'aigua va baixar per damunt de tot el que hi havia al riu. Qui hi era, en va sortir com va poder; qui no hi arribarà mai més és al llibre de baixes. Des d'aleshores, ningú no obre una comporta sense mirar abans qui hi ha davant."},
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna", &"presa_purga"], "si": {"presa_turbines_rebentades": true},
		"text": "Les turbines no van girar mai més. La pressa d'obrir les comportes va salvar la presa a costa del que la feia una presa i no un mur: ara és un mur, i el riu hi passa per damunt quan vol."},
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna", &"presa_trencada", &"presa_purga"], "si": {"orbital_objectiu": "zem005"},
		"text": "Al port expliquen que una nit, cap a ponent, el mar es va fer de dia. Des d'aleshores no s'ha vist cap dron. Granada va passar tres setmanes a mig got, i el Consell va fer saber que havia valgut la pena. No va dir a qui."},
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna", &"presa_trencada", &"presa_purga"], "si": {"peca_destruida": true},
		"text": "Ningú no va mirar al cel aquell dia. N'hi ha una que sí, dalt d'una torre de ràdio, amb un grapat de ferralla freda en un pot de conserva."},
	{"ids": [&"presa_cde"], "si": {"terra_lliure_exposada": true},
		"text": "A Terrassa hi ha un terç de la guarnició que no va poder ser a la presa. Fan guàrdia en un hospital on ja no opera ningú a partir de les vuit."},
	{"ids": [&"presa_cde", &"presa_trencada"], "si": {"terra_lliure_treva": true},
		"text": "Trenta persones amb braçal vermell van baixar de Terrassa a fer torniquets. Ningú no va demanar de quin bàndol era la cama."},
	{"ids": [&"presa_cde", &"presa_comuna"], "si": {"govern_raso": "carlos"},
		"text": "Els homes d'en Carlos van tornar a El Raso de nit i en formació. Van cobrar per avançat; era la condició."},
	{"ids": [&"presa_horda", &"presa_purga"], "si": {"govern_raso": "vandalo"},
		"text": "En Javier va enviar gent i va rebre un carro d'aigua cada mes. A El Raso ja hi ha qui en revèn."},
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna"], "si": {"presa_presos_lliures": true},
		"text": "Els presoners de les gàbies van sortir per la porta gran. Un es va girar per demanar si havia de tornar les sabates."},
	{"ids": [&"presa_trencada"], "si": {"presa_avisats": true},
		"text": "Algú havia fet córrer la veu als pobles de la ribera que aquella nit dormissin a dalt. No tothom en va fer cas. Però n'hi va haver prou perquè l'endemà hi hagués qui enterrés els altres."},
	{"ids": [&"presa_cde", &"presa_horda", &"presa_comuna", &"presa_trencada", &"presa_purga"], "si": {"marxa_farmacioles": true},
		"text": "Les benes que vas portar es van acabar a mitja tarda. Fins llavors, van servir."},
	{"ids": [&"presa_horda", &"presa_purga"], "si": {"matador_domina_vicari": true},
		"text": "La llista de l'aigua la porta el Brama, que roba, però poc. El Vicari resa en una habitació amb finestra i porta."},
	{"ids": [&"presa_horda", &"presa_purga", &"presa_trencada"], "si": {"gascon_desti": "executada"},
		"text": "A la capitana la van enterrar sota la sala de turbines. El seu fill va fer el torn aquella nit, perquè li tocava."},
	{"ids": [&"presa_horda", &"presa_purga"], "si": {"gascon_desti": "presonera"},
		"text": "La capitana Gascón dorm en una cambra tancada per fora i es lleva abans que els guardes. Cada dimarts la treuen perquè engreixi les pales. De moment, és qui mana més."},
	{"ids": [&"presa_horda", &"presa_purga", &"presa_trencada"], "si": {"gascon_desti": "lliure"},
		"text": "La capitana Gascón va entrar sola a l'Assemblea, coixejant, i va llegir els noms un per un. Ningú no li va demanar comptes fins a l'endemà."},
	{"ids": [&"presa_cde", &"presa_comuna"], "si": {"marxa_costat_cde": true, "batalla_cde_guanyada": true},
		"text": "El Brama va quedar estès al cap del pont, a quatre passes de l'aigua. Els seus el van venir a buscar de nit, i ningú no els va disparar."},
]

## Morts del bàndol del jugador a partir dels quals la crònica en parla.
const HEAVY_LOSSES := 25


static func has(id: StringName) -> bool:
	return BODIES.has(id)


static func title(id: StringName) -> String:
	return String((BODIES.get(id, {}) as Dictionary).get("title", ""))


static func body(id: StringName, flags := {}) -> String:
	var entry: Dictionary = BODIES.get(id, {})
	if entry.has("lost") and bool(flags.get("batalla_presa_perduda", false)):
		return String(entry["lost"])
	return String(entry.get("body", ""))


static func extras(id: StringName, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for row in EXTRAS:
		if (row["ids"] as Array).has(id) and _matches(row["si"], flags):
			out.append(String(row["text"]))
	if id != &"final_guarda" and int(flags.get("presa_baixes", 0)) >= HEAVY_LOSSES:
		out.append("Dels que van baixar al riu amb tu, en van tornar pocs. Algú ha deixat les seves coses a la porta de la sala de turbines, en fila, per si hi ha família.")
	var book := _loss_book(flags)
	if book != "":
		out.append(book)
	return out


## El llibre de baixes amb noms: els dos contingents del teu bàndol que hi van perdre més.
static func _loss_book(flags: Dictionary) -> String:
	var side := PresaForces.player_side(flags)
	var losses: Array = []
	for row in PresaForces.contingents(flags, side):
		var slug := String(row["nom"]).to_lower().replace(" ", "_")
		var n := int(flags.get("presa_baixes_%s" % slug, 0))
		if n >= 3:
			losses.append([n, String(row["nom"])])
	losses.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	if losses.is_empty():
		return ""
	var names: Array[String] = []
	for i in mini(2, losses.size()):
		names.append("%s hi va perdre %d dels seus" % [losses[i][1], int(losses[i][0])])
	return "El llibre de baixes es va llegir sencer a la porta de la sala: " + "; ".join(names) + "."


static func _matches(rules: Dictionary, flags: Dictionary) -> bool:
	return rules.keys().all(func(flag: String) -> bool:
		var have: Variant = flags.get(flag, false)
		return typeof(have) == typeof(rules[flag]) and have == rules[flag])
