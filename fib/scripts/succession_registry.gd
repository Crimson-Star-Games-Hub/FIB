class_name SuccessionRegistry
extends RefCounted
## Registre central dels resultats de la missió **Successió** (`successio`).
##
## Cada candidat té un id (`carlos`, `andres`, `garcia`, `vandalo`), un títol
## de govern, un text d'epíleg i la recompensa associada. Els diàlegs finals
## fixen `govern_raso` a l'id del guanyador; l'epíleg i la interfície consulten
## aquest registre en lloc de repartir textos i condicions pel codi.

const CANDIDATE_CARLOS := &"carlos"
const CANDIDATE_ANDRES := &"andres"
const CANDIDATE_GARCIA := &"garcia"
const CANDIDATE_VANDALO := &"vandalo"

const ALL: Array[StringName] = [
	CANDIDATE_CARLOS, CANDIDATE_ANDRES, CANDIDATE_GARCIA, CANDIDATE_VANDALO,
]

## Ids de diàleg dels candidats (per a la interfície i les proves).
const DIALOGUE_IDS := {
	CANDIDATE_CARLOS: &"carlos",
	CANDIDATE_ANDRES: &"capella",
	CANDIDATE_GARCIA: &"doctor_garcia",
	CANDIDATE_VANDALO: &"vandal_lider",
}

const NAMES := {
	CANDIDATE_CARLOS: "Carlos",
	CANDIDATE_ANDRES: "Rector Andrés",
	CANDIDATE_GARCIA: "Doctor Garcia",
	CANDIDATE_VANDALO: "Javier",
}

## Obre la crònica quan el jugador se n'assabenta lluny d'El Raso.
const AWAY_INTRO := "La notícia corre pels camins en un full rebregat, i arriba fins on ets.\n\n"

## Títol del nou règim i text de la «Crònica d'El Raso» que es mostra en acabar.
const EPILOGUES := {
	CANDIDATE_CARLOS: {
		"title": "Crònica d'El Raso — L'Orde de Ferro",
		"body": "L'Alcalde va marxar, però el seu puny no es va tancar.\n\nEn Carlos va ocupar el despatx de la planta tercera i va imposar la llei marcial. Els guàrdies del Raso van continuar obeint-lo, i la vella esquadra paramilitar es va convertir en l'únic govern que El Raso coneixia. El Doctor Garcia va tornar a la seva consulta sense aixecar la veu, i el Rector Andrés va beneir el nou ordre des de l'altar.\n\nEls Vàndalos del bosc no van trigar a sentir el cop. El camp va ser arrasat, els seus homes morts o dispersats, i els boscos de ponent van quedar en silenci. Al poble hi va tornar el carrer net i la por a la nit.\n\nTu vas rebre l'armament de la guàrdia i el permís per anar i venir. De nit encara se senten els cops de martell sobre l'acer: algú forja una nova lleva de barres de ferro."
	},
	CANDIDATE_ANDRES: {
		"title": "Crònica d'El Raso — La Ciutat de Déu",
		"body": "El Rector Andrés no va demanar cap tron. Va demanar un altar més ple.\n\nAmb el suport de la Pilar i de la congregació, la parròquia va passar a repartir el pa, dictar les normes i administrar la justícia. Les campanes trencades van tornar a sonar cada matí, i els qui no resaven van aprendre a callar quan passaven per davant de l'església.\n\nPerò la parròquia no es va quedar només amb la fe: la guàrdia del Raso va jurar defensar el poble sota la seva llei, el despatx de l'Alcalde va quedar sense amo, i el camp dels Vàndalos va obrir les portes i va deixar les armes a l'església. Per primera vegada en deu anys, ningú no havia de disparar perquè El Raso tingués un govern.\n\nL'Andrés et va rebre com a fill pròdig i et va penjar al coll el Sant Crist del Raso. No era una arma, va dir, sinó un recordatori que el poder també pesa.\n\nQuan surts al carrer portes la benedicció del rector i la mirada dels fidels a l'esquena. El Raso havia canviat d'amo, però no de por."
	},
	CANDIDATE_GARCIA: {
		"title": "Crònica d'El Raso — La Pau dels Vius",
		"body": "El Doctor Garcia va trigar poc a convocar en Javier i la guàrdia a la mateixa taula. No hi havia banderes, només una ampolla de licor barat i una llista de noms que ja no tornarien.\n\nEl més difícil va ser lligar la guàrdia al consell: donar-li un lloc a la taula i el capdavant dels seus homes, amb una condició: que responguessin davant el consell i no davant d'un sol home. Qui la manava va acceptar a contracor, perquè no hi havia cap altra manera de mantenir El Raso dempeus.\n\nLa treva es va signar amb sang i tinta: els Vàndalos deixarien les armes i entrarien al Consell del Raso, i el poble els reconeixeria com a veïns. La guerra que durava una dècada s'havia acabat, o almenys havia après a esperar.\n\nEl Doctor et va donar un dels seus kits mèdics i et va aconsellar que no et fiessis de ningú que prometés pau massa de pressa. Ni tan sols d'ell.\n\nVas sortir de l'hospital amb la sensació estranya que, per primera vegada en molt de temps, El Raso tenia una oportunitat."
	},
	CANDIDATE_VANDALO: {
		"title": "Crònica d'El Raso — El Retorn",
		"body": "Aquella nit els carrers d'El Raso van tornar a ser dels Vàndalos.\n\nEn Javier va entrar a l'ajuntament amb tu i amb els seus. El Sargento va caure a la façana abans que li donés temps de pujar, i els dos guàrdies de l'Ajuntament van caure un darrere l'altre. En Carlos va defensar el despatx de l'Alcalde fins que li van trencar les costelles.\n\nSense Sargento ni Carlos, la guàrdia va deixar d'existir; el poble es va quedar sense cap altra força armada. En Javier va ocupar el despatx i el camp va pujar a la ciutat: el vigilant de la torre va prendre la porta de l'Ajuntament, i el brètol i el químic es van quedar a l'armament. El Rector Andrés va callar des de l'altar, i qui va gosar aixecar la veu va trobar la pistola d'en Javier.\n\nQuan va sortir al balcó, la gent del poble va saber de seguida què significava. Els Vàndalos havien tornat, i aquesta vegada no pensaven marxar. En Javier et va donar una de les seves armes i et va oferir quedar-te, però no li vas prometre res.\n\nL'endemà el camp aixecava de nou les seves banderes sobre l'ajuntament. El Raso tornava a tenir amo, i no era cap dels que havien promès protegir-lo."
	},
	&"carlos_auto": {
		"title": "Crònica d'El Raso — L'Orde de Ferro",
		"body": "Ningú no va triar a temps, i en Carlos no va esperar cap cerimònia.\n\nUna setmana després que l'Alcalde marxés, els guàrdies del Raso van creuar el bosc de ponent i van arrasar el camp dels Vàndalos. En Javier i els seus van caure aquella mateixa nit. Ningú no va preguntar qui havia donat l'ordre: tothom sabia que només hi havia un home disposat a donar-la.\n\nEn Carlos va ocupar el despatx de la planta tercera i va imposar la llei marcial. El Raso va tornar a tenir carrers nets i por a la nit. Tu no vas rebre cap arma, ni cap medalla, ni cap recompensa: només la sospita que, per a ell, ja has vist massa."
	},
	&"final_guarda": {
		"title": "Crònica de la Península — El Cel Obert",
		"body": "La clau va arribar a les illes, i els canons van obrir foc.\n\nLa Guàrdia Atlàntica creia disparar amb precisió: un tret per cada niu de mutants, una neteja. Però un segle i mig d'òrbita havia rovellat la punteria, i la plataforma no distingia un exèrcit d'una ciutat, ni una ciutat d'un hospital. Distingia senyals irradiats. I la península sencera brillava com un sol que ningú no havia sabut apagar.\n\nEl primer impacte va caure sobre el mar. El segon, sobre la llum. Després van venir els altres, un rere l'altre, fins que el cel de sobre de la península va ser una segona posta de sol que no es ponia mai.\n\nEl Raso, Ciudad Caos, Zaragoza, Granada: noms que ja no els diu ningú. A les illes, en canvi, algú va apuntar en un llibre que la neteja havia començat. El llibre era l'única cosa que hi quedava en peu."
	},
	&"presa_cde": {
		"title": "Crònica de la Presa — L'Aigua Queda",
		"body": "La batalla de la presa va durar el que dura un riu baixant del nord: prou per decidir-ho tot.\n\nLa Confederació va aguantar les comportes, la casa de control i el pont, i la Horda va haver de retrocedir amb les banderes mullades. L'aigua i la llum van continuar sent de qui les vota i les reparteix.\n\nAl marge del riu, entre els que havien aguantat, hi havia un nom que l'acta de l'Assemblea ja coneixia. No era un general. Era una peça petita que havia estat al lloc correcte quan el riu va decidir."
	},
	&"presa_horda": {
		"title": "Crònica de la Presa — La Plaça és del Riu",
		"body": "La batalla de la presa va durar el que dura un riu baixant del nord: prou per decidir-ho tot.\n\nEls Matadores van prendre les comportes a l'alba, el Purgatorio va beneir les banderes a la casa de control, i el pont va canviar de mans abans que el sol hi fes ombra. L'aigua i la llum van passar a qui les pren amb les mans.\n\nLa Confederació va tancar files cap a la ciutat amb l'aixeta tancada. I enmig de la pols del pont hi havia algú que havia arribat allà amb el bàndol guanyador, i que ara entenia què vol dir ser-ne."
	},
	&"presa_trencada": {
		"title": "Crònica de la Presa — La Ruïna Compartida",
		"body": "Algú havia sabotejat les comportes abans que comencés la batalla, i quan els exèrcits es van trobar a la presa, el riu ja no era de ningú.\n\nL'aigua va baixar sense demanar permís a cap bandera. Les comportes van aguantar el que van poder, la casa de control va quedar sense llum, i el pont va veure passar, per sota, tot el que les dues causes havien vingut a guanyar.\n\nCap dels dos exèrcits no va guanyar la presa. La va perdre el riu, que és l'única cosa que hi havia guanyat mai."
	},
	&"anarquia": {
		"title": "Crònica d'El Raso — El Buit",
		"body": "El Raso es va quedar sense cap home fort a qui seguir.\n\nSense cap dels quatre candidats, les poques lleialtats que quedaven es van trencar. Els guàrdies van deixar de respondre a ningú, les cases es van tancar i les armes van començar a parlar per elles soles. Els Vàndalos del bosc van aprofitar el caos per fer-se forts a les afores, i ningú no va gosar anar-hi a plantar-los cara.\n\nAl poble, totes les mirades et reconeixen. Ets el foraster que va deixar El Raso sense líder. Ara cada veí, cada guàrdia i cada home del poble et mira com el que ets: un enemic.\n\nEl Raso ja no tornarà a ser mai el mateix."
	},
}


static func epilogue_title(id: StringName) -> String:
	var entry: Variant = EPILOGUES.get(id, null)
	if entry is Dictionary:
		return String((entry as Dictionary).get("title", ""))
	return ""


static func epilogue_body(id: StringName) -> String:
	var entry: Variant = EPILOGUES.get(id, null)
	if entry is Dictionary:
		return String((entry as Dictionary).get("body", ""))
	return ""


## Paràgrafs extra de l'epíleg segons com s'ha viscut la Successió (actes,
## ajudants morts, suport del Doctor...). Es concatenen al cos principal.
static func epilogue_bonus_paragraphs(id: StringName, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var key := String(id)
	if key == "andres":
		var acte := String(flags.get("successio_andres_acte", ""))
		if acte == "autoritat":
			out.append("Quan la congregació va dubtar, la teva veu es va alçar per sobre dels bancs. Els qui dubtaven van callar, i el Rector et va mirar com qui reconeix un aliat.")
		elif acte == "pilar":
			out.append("No vas haver de parlar gaire: la Pilar va respondre per tu, i la congregació va veure que la parròquia i el poble anaven de la mà.")
		elif acte == "sinceritat":
			out.append("No vas prometre santedat, només honestedat. Els fidels ho van agrair tant com el silenci dels dubtosos.")
		elif acte == "dubte":
			out.append("La congregació va escoltar el teu discurs amb dubtes; l'acte es va fer, però la parròquia no et va donar el mateix marge que si haguessis parlat amb fermesa.")
		if bool(flags.get("pilar_morta", false)):
			out.append("La Pilar no va ser-hi per veure-ho, però la seva absència va planar sobre cada campana.")
		if bool(flags.get("successio_andres_sargento", false)):
			out.append("El Sargento va jurar davant dels seus homes defensar la parròquia i el poble; la guàrdia va conservar les armes, però les va posar al servei de la congregació.")
			var sargento_via := String(flags.get("successio_andres_sargento_via", ""))
			if bool(flags.get("successio_andres_deute_guardia", false)) or sargento_via == "garantia_deute":
				out.append("La parròquia va haver de prometre menjar per a les famílies de la guàrdia: aquella lleialtat es va comprar amb la dispensa, no amb la fe.")
			elif sargento_via == "autoritat":
				out.append("No va ser una adhesió entusiasta: el Sargento va callar quan li vas recordar que la guàrdia no et pertanyia i que el poble ja havia triat.")
		elif bool(flags.get("sargento_mort", false)):
			out.append("Sense el Sargento, ningú no va voler agafar les armes contra el poble; la guàrdia que quedava va acceptar la parròquia o va deixar el camí lliure.")
		if bool(flags.get("successio_andres_carlos_exiliat", false)):
			out.append("En Carlos va agafar la seva pistola i va marxar d'El Raso sense mirar enrere; el seu despatx va quedar buit per primera vegada en deu anys.")
		else:
			var carlos_via := String(flags.get("successio_andres_carlos_via", ""))
			if carlos_via == "cedit":
				out.append("En Carlos va acceptar manar la guàrdia perquè no li vas deixar cap sortida; va obeir la parròquia amb la paraula a la boca i el ressentiment a dins.")
			elif carlos_via == "pacte_fallit" or bool(flags.get("successio_andres_carlos_condicio", false)):
				out.append("En Carlos va quedar-se a la guàrdia només després que l'amenaça li fallés i la parròquia li'n fes una oferta que no podia rebutjar; es va quedar, però amb les seves condicions.")
			elif bool(flags.get("successio_andres_carlos", false)):
				out.append("En Carlos va acceptar ser el cap de la guàrdia de la parròquia; va jurar defensar el poble i, per primera vegada, va rebre ordres d'un consell de fidels.")
			elif bool(flags.get("carlos_mort", false)):
				out.append("En Carlos ja era mort quan la parròquia va arribar al poder; ningú no va reclamar el seu despatx.")
		if bool(flags.get("successio_andres_javier", false)):
			out.append("En Javier i els seus van lliurar els fusells a l'església i van baixar al poble a treballar la terra i les fàbriques. La parròquia els va donar menjar, i ningú no els va assenyalar amb el dit.")
			var javier_via := String(flags.get("successio_andres_javier_via", ""))
			if javier_via == "amenaca":
				out.append("No va ser una promesa el que el va fer baixar les armes, sinó l'amenaça que la guàrdia i el poble l'enterraven al bosc.")
			elif javier_via == "sargento_mort":
				out.append("El camp es va desarmar quan en Javier va veure que la guàrdia no tenia amo i que el poble ja no responia a ningú.")
		elif bool(flags.get("javier_mort", false)) or bool(flags.get("assalt_camp_guanyat", false)):
			out.append("Quan la parròquia va arribar al poder, el camp dels Vàndalos ja era buit; la pau va néixer sobre una victòria que no era seva.")
		if bool(flags.get("successio_andres_garcia", false)):
			out.append("El Doctor Garcia va respondre per l'amnistia davant del poble i va curar els antics Vàndalos com havia fet deu anys enrere.")
			var garcia_via := String(flags.get("successio_andres_garcia_via", ""))
			if garcia_via == "aval_guardia":
				out.append("El Doctor Garcia va respondre per l'amnistia quan la guàrdia ja havia callat els dubtes de la parròquia, no abans.")
			elif garcia_via == "skill":
				out.append("El Doctor Garcia va respondre per l'amnistia perquè li vas parlar com algú que coneix les ferides, no com algú que porta un exèrcit.")
	elif key == "garcia":
		if bool(flags.get("successio_garcia_sargento", false)):
			out.append("El Sargento va seure a la taula amb la cara tensa, però va complir la seva paraula: els guàrdies no van aixecar cap arma aquell dia.")
			var garcia_sargento_via := String(flags.get("successio_garcia_sargento_via", ""))
			if garcia_sargento_via == "condicional_fallit":
				out.append("El primer intent de forçar el Sargento va caure en sac; només va seure a la taula quan li va prometre que les famílies de la guàrdia també menjarien del consell.")
			elif garcia_sargento_via == "condicional":
				out.append("El Sargento va seure a la taula amb una promesa condicional: defensaria el consell mentre el consell defensés les seves famílies.")
		if bool(flags.get("successio_garcia_carlos", false)):
			var garcia_carlos_via := String(flags.get("successio_garcia_carlos_via", ""))
			if garcia_carlos_via == "cedit":
				out.append("En Carlos va manar la guàrdia sota el consell perquè no li vas deixar cap altra sortida; va complir la seva part amb la mateixa fredor amb què va cedir.")
			elif garcia_carlos_via == "pacte_fallit" or bool(flags.get("successio_garcia_carlos_condicio", false)):
				out.append("En Carlos va acceptar el consell després que l'amenaça li fallés, i va posar les seves condicions abans de seure a la taula.")
			elif bool(flags.get("sargento_mort", false)):
				out.append("Sense el Sargento, en Carlos va ser qui va lligar la guàrdia al consell; la va manar amb mà de ferro, però va respondre davant la taula.")
			else:
				out.append("En Carlos va acceptar manar la guàrdia sota el consell; mai no va deixar de mirar el seient d'en Javier de reüll.")
		elif bool(flags.get("sargento_mort", false)) and bool(flags.get("carlos_mort", false)):
			out.append("Sense el Sargento ni en Carlos, els dos guàrdies que quedaven es van quedar a l'Ajuntament com a homes del consell, sense amo.")
	elif key == "vandalo":
		if bool(flags.get("successio_garcia_suport_vandals", false)):
			out.append("El Doctor Garcia va complir la seva paraula i va cosir els ferits de les dues bandes fins que es va fer de dia. Mai no va acceptar una cadira al costat d'en Javier.")
			var suport_via := String(flags.get("successio_garcia_suport_via", ""))
			if suport_via == "pagat":
				out.append("El Doctor Garcia va acceptar ajudar-lo després que li paguessis les medicines; mai no va dir que ho fes per convicció.")
			elif suport_via == "skill":
				out.append("El Doctor Garcia es va deixar convèncer per la teva manera de parlar-li, no pels diners.")
		elif bool(flags.get("garcia_mort", false)):
			out.append("Amb el Doctor Garcia mort, els ferits d'aquella nit es van curar com van poder, sense ningú que els cosís les ferides.")
		else:
			out.append("El Doctor Garcia es va quedar a l'hospital; els ferits d'aquella nit es van curar com van poder.")
	elif key == "carlos":
		if bool(flags.get("sargento_mort", false)):
			out.append("Sense el Sargento, els guàrdies van obeir en Carlos per por o per costum; ningú no va preguntar qui havia donat l'ordre.")
		elif bool(flags.get("successio_carlos_sargento", false)):
			out.append("El Sargento va complir la seva paraula i va jurar lleialtat a en Carlos davant dels seus homes; la guàrdia va tornar a tenir un amo, i aquesta vegada no era l'Alcalde.")
	if bool(flags.get("successio_parlat_carlos", false)) \
			and bool(flags.get("successio_parlat_andres", false)) \
			and bool(flags.get("successio_parlat_garcia", false)) \
			and bool(flags.get("successio_parlat_lider", false)):
		out.append("Abans de decidir havies escoltat les quatre veus que es disputaven El Raso; el poble ho va recordar.")
	return out


static func epilogue_full_body(id: StringName, flags: Dictionary, away := false) -> String:
	var body := epilogue_body(id)
	if body.is_empty():
		return ""
	if away:
		body = AWAY_INTRO + body
	var extras := epilogue_bonus_paragraphs(id, flags)
	for extra in extras:
		body += "\n\n" + extra
	return body
