extends CanvasLayer
## Pantalla de càrrega global (autoload `LoadingScreen`).
##
## S'usa per a les transicions entre escenes que no han de ser instantànies
## (per exemple, sortir de l'Hospital Central cap a El Raso). Mentre es carrega
## la destinació es mostra:
##   - un fons aleatori de les captures reals del joc a
##     `assets/Backgrounds/Captures/` (generades amb `tools/capture_backgrounds.gd`);
##   - una barra de progrés i el títol de la zona;
##   - un **consell de mecàniques del joc** triat a l'atzar.
##
## REGLA PER A LA IA (també a `AGENTS.md`): quan s'implementi una **mecànica
## important** nova, afegir un consell a `MECHANIC_TIPS`. Només mecàniques
## importants: res de decoració, ajustos de balanç menors ni detalls interns.

## Directoris d'on es tria el fons. S'accepten imatges .png, .jpg/.jpeg i .webp.
## Només captures reals de les escenes del joc: els packs externs CyberCity i
## Doomsday es van retirar perquè no encaixaven amb l'estètica del món.
const BACKGROUND_FOLDERS: Array[String] = [
	"res://assets/Backgrounds/Captures",
]

## Consells de mecàniques importants. Cada càrrega en mostra un a l'atzar.
const MECHANIC_TIPS: Array[String] = [
	"LA PRESA · Un lloc només cau si hi ha atacants i ningú que el defensi. Mentre hi siguis tu, aguanta.",
	"LA PRESA · Per un lloc perdut hi entra més gent. Per recuperar-lo, fes-ne fora tothom i queda-t'hi uns segons.",
	"ARMES FIXES · Una metralladora muntada no pot mirar enrere. Avança de sacs en sacs, aprofita quan canvia la cinta o busca-li l'esquena: també s'hi pot arribar nedant.",
	"LA PRESA · A mig combat pots manar: demana reforços a l'oficial amb [E] i, defensant, crida el tret del Tecnat des de la sala o obre les comportes quan ja s'hagin perdut dos llocs.",
	"ARMES FIXES · Si una metralladora és lliure, seu-hi amb [E]: mira on vols tirar, dispara amb l'atac i baixa amb [E]. Vigila l'esquena.",
	"FRANCTIRADORS · Si veus lluir una mira, posa't a cobert abans del tret o corre de costat. Amb una arma que hi arribi, el pots fer caure de la torre.",
	"LA PRESA · Abans de la batalla, el combustible reforça les comportes i les farmacioles curen els teus. L'oficial accepta qualsevol de les dues coses.",
	"CONSTRUCCIÓ · A l'habitació 6 del Motel pots construir (l'Elías en té la clau): prem [B], tria una peça amb [Q], gira-la amb la roda i posa-la amb el clic.",
	"CONSTRUCCIÓ · Desmunta els mobles que no vulguis amb [R] per recuperar-ne materials, o desa'ls al magatzem amb [G] per posar-los més tard de franc.",
	"MIRES · Amb una mira telescòpica, apunta amb el botó dret per mirar pel tub. Si en té diversos augments, canvia'ls amb la roda.",
	"MIRES · Al banc de fabricació pots canviar la mira d'una arma: la que treus queda a l'armari i tornar-la a muntar és de franc.",
	"MIRES · Amb Mecànica 75 es fan mires de visió nocturna i de zoom variable; amb 80, la tèrmica, que veu la calor dels cossos.",
	"PORTES · Mira una porta i prem [E] per obrir-la o tancar-la.",
	"FEEDBACK · Veus alguna cosa rara jugant? Prem [F8]/[F9], escriu-la i continua: arribarà al hub local amb l'escena i la posició ja apuntades.",
	"INVENTARI · Prem [I] per obrir l'inventari per categories: les piles d'objectes no tenen límit de quantitat; les armes i armadures no s'apilen.",
	"OBJECTES EN 3D · A l'inventari [I], arrossega l'objecte de la fitxa amb el ratolí per girar-lo i mirar-te'l bé.",
	"MAPA · Prem [M] per veure el plànol de la zona on ets; canvia a PROVINCIAL per veure els llocs de la província.",
	"MAPA · La roda del ratolí allunya el plànol fins a veure'l sencer.",
	"MAPA · Les zones que encara no has visitat surten com a siluetes amb «?» al plànol local; explora-les per revelar-ne el nom i la descripció.",
	"VIATGE · Al mapa [M], PROVINCIAL et porta a peu als llocs de la província. Com més lluny, més racions costa.",
	"CARAVANA · A l'entrada de cada capital hi ha un traginer: parla-hi amb [E] per anar a una altra. Si no pots pagar, hi vas d'escorta.",
	"CAPITALS · Només pots viatjar a les ciutats de què has sentit a parlar: pregunta, escolta les converses i llegeix els papers.",
	"VEHICLES · El cotxe és sempre on l'has deixat. Mira'l i prem [E] per viatjar, repostar o obrir el maleter.",
	"VEHICLES · N'hi ha sis, i cadascun s'aconsegueix d'una manera. A les capitals, mira els que semblen abandonats: potser només els falten peces.",
	"TREN · A La Estación hi ha un cotxe amb motor propi. Si algú l'engega, va a Puerto Hundido per molt menys que la caravana.",
	"ROBAR · A la carretera hi ha llocs amb amo. Si al botí hi diu «Robar», que no et vegin, o demana permís abans.",
	"PEL CAMÍ · Mentre viatges poden passar coses. Cada resposta diu què costa; [Espai] accelera el viatge.",
	"A LA CARRETERA · A peu pots passar ajupit [Ctrl] sense lluitar. En cotxe, deixa el pas lliure i torna-hi, o fes mitja volta.",
	"ESCORTA · Sense Vaines, la caravana et porta de franc, però hauràs de defensar el camió. Atura primer qui li dispara.",
	"COMBUSTIBLE · Els traginers de cada capital en venen, i als cotxes espatllats d'El Raso se'n pot xuclar amb [E].",
	"MARXA FORÇADA · Si et falten racions, també pots viatjar: ho pagues amb salut, però el camí no et matarà.",
	"MAPA · Troba la fita de la platja, la porta del campament i la carretera de Ciudad Caos per poder-hi viatjar des del mapa provincial.",
	"CIUDAD CAOS · La carretera de llevant d'El Raso hi porta des del primer dia.",
	"CIUDAD CAOS · A El Arrabal pots comprar al mercat, fabricar al cobertizo i descansar a la posada abans d'endinsar-te a la ciutat.",
	"CIUDAD CAOS · Des del nord d'El Arrabal s'arriba al Casco Viejo: allí hi ha l'Hospital de la Caritat i, al nord-est, El Coso de la Horda.",
	"CIUDAD CAOS · A ponent del Casco Viejo s'obre El Ensanche: a la Casa de Canvi i a la Delegació del Tecnat hi ha botigues i relacions de facció.",
	"CIUDAD CAOS · Al sud de l'Ensanche hi ha La Estación: al Mercado Negro pots comprar contraban, als Talleres hi ha un banc de fabricació i a l'Almacén s'hi amaguen presos i registres.",
	"GRANADA · Acosta't a la Delegació del Tecnat, a El Ensanche, per descobrir Granada. Per la porta del sud surts al camí i tries cap on vas.",
	"ZARAGOZA · Les taquilles de La Estación o El Cambista d'El Ensanche diuen com s'hi va. Pel control del nord surts al camí i tries cap on vas.",
	"PUERTO HUNDIDO · Es descobreix a les vies de llevant de La Estación. Parla amb la gent: no tothom és qui diu.",
	"NEDAR · On no fas peu, nedes, però a poc a poc. Ves cap a una riba o una plataforma i hi pujaràs sol.",
	"M-ZERO · Acosta't als corrals de la Horda, a La Estación, per descobrir la seva capital.",
	"BARCELONA · Es descobreix al Dique de Puerto Hundido. Del seu port surt un vaixell cap al Dique, de franc.",
	"METRO · A Barcelona i a M-Zero el tren ja no funciona, però pots caminar per les vies d'una estació a l'altra.",
	"MISSIONS · Prem [J] per obrir el diari i triar quina missió segueixes. Totes les que tens en curs avancen igualment.",
	"RECOMPENSES · Quan resolguis una missió, torna a parlar amb qui te l'ha encarregada per cobrar-la.",
	"ATRIBUTS · Prem [C] per obrir el personatge i repartir els punts que guanyes en pujar de nivell.",
	"TALENTS · A la creació pots triar un talent bàsic; els nivells primers (1, 2, 3, 5, 7, 11...) donen punts per gastar a la pestanya TALENTS de [C]. Pagant, els pots repartir de nou.",
	"FACCIONS · La relació va de -100 a +100. Amb els amics compres més barat; els enemics no et venen res.",
	"CRIMS · Si algú et veu atacar un veí, el poble ho recorda. Es paga la multa a un guàrdia, desarmat; també compten els favors i els dies.",
	"DORMIR · A la posada d'El Arrabal i als llits del Motel pots dormir fins al matí o fins al vespre: et cura i guarda la partida.",
	"ORDINADORS · Alguns ordinadors encara funcionen: mira la pantalla i prem [E] per llegir-ne els arxius o fer-hi accions.",
	"SAQUEIG · Mira una caixa, armari o contenidor i prem [E]: clic per agafar, Maj+clic o [F] per agafar-ho tot i [Tab] per obrir la interfície completa.",
	"CADÀVERS · Després de matar algú, mira el cadàver i prem [E] per escorcollar-lo amb la llista ràpida; amb [Tab] hi pots deixar objectes.",
	"ROBA · Els NPCs porten peces de dalt i de baix; en morir-les al cadàver les pots agafar [E] i posar-te-les o canviar-les des de l'inventari [I].",
	"ARMADURES · La roba de dalt i de baix bloqueja un percentatge del mal (Plom, Violència, Rovell i Voltage); contra el Voltage cal aïllament elèctric.",
	"EQUIPAMENT · A l'inventari [I] també pots posar-te armadura, casc i màscara: es veuen al personatge i cada peça frena un tipus de mal diferent.",
	"PERSONATGE · A la pantalla [C] veus el teu personatge en 3D amb la roba de dalt i de baix que portis equipada.",
	"APARENÇA · En crear un personatge pots triar edat, to de pell, forma de la cara, pentinat, barba, colors i cicatriu.",
	"COMBAT · Clic esquerre per atacar; el dany depèn de l'arma i de l'atribut.",
	"COMBAT ARMAT · Els NPCs poden atacar amb els punys, armes cos a cos o armes de foc: apunta primer o busca cobertura.",
	"CRÍTIC · Cada arma té una probabilitat baixa de fer un crític; a l'inventari [I] en veus la probabilitat i el multiplicador.",
	"CADÈNCIA · Cada arma té el seu ritme; l'escopeta fa més mal però dispara més lent. A l'inventari [I] en veus la cadència.",
	"RECÀRREGA · Prem [R] per recarregar amb les bales que portis a la motxilla. El HUD mostra les del carregador i les que et queden.",
	"FOC AUTOMÀTIC · Amb un subfusell o un fusell automàtic, mantén premut el botó d'atac per continuar disparant.",
	"HUD · Cada dada surt quan canvia o quan cal, i després s'amaga. Mantén [V] per veure-ho tot; a Opcions pots deixar-lo sempre a la vista.",
	"MUNICIÓ · La pistola gasta Munició de Plom; l'escopeta, cartutxos, i l'Arc Voltage, bateries. Se'n troben a caixes, a sobre de gent armada, a les botigues i al banc de fabricació.",
	"PUNTERIA · Amb una arma de foc, mantén el botó dret per apuntar: la vista s'acosta i l'arma es centra.",
	"ESQUIVAR · Els cops i les mossegades es veuen venir: aparta't quan s'aixeca l'arma o el gos salta, i fallaran.",
	"RECÀRREGA ENEMIGA · Qui et dispara també es queda sense bales. Si el sents recarregar, tens un parell de segons.",
	"ENCANONAR · Apunta de prop algú pacífic amb el botó dret i aixecarà les mans.",
	"PERSECUCIÓ · Si et perden de vista, et busquen a l'últim lloc on t'han vist i, al cap d'una estona, es rendeixen.",
	"RESISTÈNCIA · Córrer, bloquejar i els cops forts gasten la mateixa barra. Si l'esgotes, et quedes venut uns segons.",
	"COP FORT · Amb una arma cos a cos, mantén premut el clic esquerre per clavar un cop molt més fort.",
	"SOROLL · Els trets fan venir els gossos i els guàrdies; les parets els apaguen. Un cop o una Quitapenas gairebé no se senten.",
	"PER SORPRESA · Ajupit, ataca qui encara no t'ha descobert: el cop fa molt més mal, i més com més Astúcia tinguis.",
	"PUNTERIA · Quiet, ajupit i apuntant amb el botó dret encertes molt més que corrent. L'escopeta només serveix de prop.",
	"QUITAPENAS · Amb la Quitapenas a la mà, mantén el botó dret per fer un zoom lleu abans de llançar-la.",
	"AUTORITAT · Amb Autoritat alta, els enemics humans es poden intimidar i fan menys mal fins al final del combat.",
	"BLOCATGE · Amb una arma cos a cos, mantén el botó dret per aturar els cops que venen de cara; gasten resistència i els trets no es bloquegen.",
	"ARMES · Equipa una arma des de l'inventari [I]: la veuràs a la mà i es mou en atacar.",
	"SALUT · Les benes curen de cop, també enmig d'un combat. El menjar cura a poc a poc i només quan ningú no et pega.",
	"PANYS · Per forçar una porta calen Mecànica i ganzúes. Busca el pitó que frega, aixeca'l amb [W] i deixa'l anar just a la línia.",
	"PANYS · Algunes caixes fortes i armaris demanen Astúcia, Mecànica o Electrònica. En mirar-los veuràs quanta en cal.",
	"EXPERIÈNCIA · No cal lluitar per pujar de nivell: també compten les missions, els llocs nous i convèncer la gent.",
	"MOVIMENT · Shift per córrer i Espai per saltar.",
	"CAIGUDA · Els salts des de balcons o plantes altes fan mal; vigila l'alçada abans de saltar.",
	"AJUPIR · Mantén [Ctrl] per ajupir-te: et senten i et veuen menys, i els mobles baixos et tapen. El HUD diu si vas ocult, et busquen o t'han descobert.",
	"DIÀLEG · Fes clic o prem Espai per avançar el text; tria les respostes amb els números.",
	"VAINES · La moneda del món. Compra i ven objectes al mercat negre.",
	"HOSPITAL · Les portes interiors s'obren i es tanquen amb [E]; la del passadís central et deixa a El Raso.",
	"MÓN · Els interiors dels edificis són escenes a part i s'obren des de la seva porta.",
	"CLAVEGUERAM · Algunes tapes del carrer s'obren amb [E] i baixen a galeries subterrànies.",
	"GOSSOS MUTANTS · Corren més que tu caminant. Només veuen el que tenen al davant: passa'ls per darrere, ajupit, o fuig corrent.",
	"FACCIÓ · Si ataques un veí de El Raso, els guàrdies que et vegin vindran a buscar-te. Amagar-te els calma, però no els fa oblidar.",
	"PÀNIC · Atacar un civil fa fugir i amagar-se els altres veïns de la zona; els guàrdies, en canvi, et faran front.",
	"BÚNKER · El túnel de ventilació del clavegueram porta al búnker de l'Inhibidor.",
	"BÚNKER · Les portes blindades entre sales s'obren amb el botó del brancal [E]; tanca-les per aïllar el combat de cada sala.",
	"DRONS · Si veus alguna cosa volar pel cel, pregunta als veïns pels sorolls estranys.",
	"DIA I NIT · Cada minut real és una hora del joc. De nit es fa fosc i els veïns se'n van a dormir a casa; els guàrdies i l'Alcalde no dormen.",
	"LLANTERNA · Prem [Bloq Maj] per encendre-la a les zones fosques; la llum fa que els enemics et detectin des de més lluny.",
	"BOTIGA · Parla amb el pescador del mercat: fes clic als objectes per posar-los a la cistella i prem [E] per confirmar la compra o la venda.",
	"FABRICACIÓ · Al banc del taller de la gasolinera pots crear objectes i modificar armes amb [E]; cada recepta demana la seva habilitat.",
	"RACIONS · A la pestanya RACIONS del banc pots convertir qualsevol menjar en racions; serviran per pagar els viatges de llarg abast.",
	"DURABILITAT · Les armes es desgasten en colpejar. Repara-les al banc de fabricació: les de Rovell només volen matèries primeres.",
	"KIT DE REPARACIÓ · Les armes de Plom, Violència i Voltatge en consumeixen un per reparar-se; les de Rovell no.",
	"QUITAPENAS · Equipa-la i ataca, o prem [G] per llançar-ne una de l'inventari. Fa mal de Rovell i es consumeix.",
	"QUITAPENAS · Recupera-la del cadàver de l'enemic; un 25% de les vegades es trenca (només en queda metall o cargols) i un 15% s'esmicola del tot.",
	"AJUNTAMENT · Si has atacat l'Alcalde o els seus homes, el Sargento et bloquejarà l'entrada [E] fins que deixis les armes.",
	"MOTEL · Al Motel de El Raso, les decisions importen: pots matar, pagar, enredar o trair. La gent ho recordarà.",
	"ESGLÉSIA · A l'església de El Raso hi ha missa i congregació; parla amb el rector [E].",
	"ESGLÉSIA · Quan el Rector parla davant la congregació, la mirada et porta a qui parla i les decisions només surten quan has de triar.",
	"CATACUMBES · Darrere de l'altar de l'església hi ha una porta que baixa a les catacumbes.",
	"PLATJA · El camí de llevant de El Raso baixa fins al Naufragi, on va encallar el CSCL Europa.",
	"CAMINS · Algunes sortides es fan només caminant: creua el pas i l'escena canviarà sola.",
	"CASES · Les portes de les cases de El Raso són dels veïns: si et veuen entrar sense permís, vindran a buscar-te.",
	"ORIGEN · L'origen triat a la creació decideix les Vaines, les relacions inicials i la primera missió.",
	"RÀDIO · A Opcions o a la pantalla del personatge [C] pots triar l'emissora (Senyal Extranya, Anys Daurats...); a Opcions també triar quines cançons sonen.",
	"GUARDAT · A la pausa [Esc] pots guardar en tres ranures; CONTINUAR al menú obre les partides.",
	"AUTOGUARDAT · El joc desa sol en canviar d'escena, pujar de nivell o completar una missió. Cada personatge té el seu autoguardat.",
	"RANURES RÀPIQUES · A l'inventari [I] assigna armes, consumibles o menjar a les tecles [1]-[9]; prem-les per equipar-los o usar-los.",
	"CURAR-SE RÀPID · Assigna benes o kits a una ranura ràpida [1]-[9] i prem la tecla per curar-te sense obrir l'inventari.",
	"RETRO · El filtre retro PS1 (píxels grossos i colors esglaonats) és opcional: el pots activar o desactivar a Opcions > Vídeo.",
	"CONTROLS · A Opcions > Remapatge de controls pots canviar tecles i botons, i jugar amb comandament (moviment, càmera, combat i interfície).",
	"ESPRINT I AJUPIR · A Opcions pots triar si esprintar, ajupir-te, apuntar i bloquejar es mantenen o s'alternen amb una pulsació.",
	"WAYPOINTS · El HUD et marca la fletxa i la distància fins al següent pas de l'objectiu que segueixes (portes, escales o clavegueram); al mapa [M] surt el rombe ◆ de la missió activa.",
	"ZARAGOZA · Mentre l'enemic tingui l'altra riba, el Puente de Piedra és terra de ningú: els que hi caiguin són rellevats. Si la Horda té el nord, la ciutat s'hi entra per l'Aljafería.",
	"ACOMPANYANTS · Durant un assalt els teus acompanyants et segueixen i ataquen els hostils; si canvies de planta, et tornen a trobar al costat.",
	"SUCCESSIÓ · Quan l'Alcalde marxi, explora els candidats i tria successor: pots canviar de candidat fins que El Raso tingui nou líder.",
	"RECEPTA FIXADA · Al banc de fabricació, prem [F] sobre una recepta per veure'n l'estat i els materials al HUD.",
	"NOTES · Les notes que trobes es llegeixen en agafar-les; des de l'inventari [I] les pots tornar a obrir.",
	"VAINES · Les Vaines són als cadàvers dels humans (4-15; l'Alcalde 250): escorcolla'ls [E] i se sumen al saldo. Els gossos no en porten.",
	"TIZA · La Dosi de Tiza de l'inventari [I] et dona una eufòria de tres minuts (moviment, atac cos a cos i recàrrega); després arriba la baixada. Tornar-ne a prendre cancel·la la baixada.",
	"SENTINELLES · Carreguen abans de disparar: un bon cop mentre l'ull s'encén els talla la descàrrega. Si no hi arribes, amaga't.",
	"GOVERN · Després de la Successió, els preus d'El Raso depenen de qui mana. Llegeix el ban de la plaça.",
	"ACCESSIBILITAT · A les opcions pots triar la dificultat, la mida dels subtítols, el contrast i avisos visuals dels sons importants.",
]

## Temps mínim que la pantalla roman visible (perquè no passi en un flaix).
const MIN_VISIBLE_TIME := 0.9

## Emès quan la cortina s'ha retirat i l'escena nova ja és a l'arbre. El fa
## servir `SaveGame` per col·locar el jugador i programar l'autoguardat.
signal scene_loaded

## Fosa a negre en entrar i en sortir de la cortina. La d'entrada comença
## completament negra perquè el món que hi ha darrere (per exemple, el buit que
## es veu per una porta oberta) quedi tapat abans que la pantalla es dibuixi.
const FADE_IN_TIME := 0.35
const FADE_OUT_TIME := 0.3

var _root: Control
var _background: TextureRect
var _title: Label
var _status: Label
var _progress: ProgressBar
var _tip: Label
var _fade: ColorRect
var _fade_tween: Tween
var _backgrounds: Array[String] = []
var _last_background := ""
var _target_scene := ""
var _loading := false
var _finishing := false
var _use_direct_change := false
var _elapsed := 0.0


func _ready() -> void:
	layer = 128
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	visible = false
	set_process(false)


## Cert mentre hi ha una transició en curs.
func is_loading() -> bool:
	return _loading


## Inicia una transició amb pantalla de càrrega cap a `path`. Un personatge
## mort no canvia de zona: abans ha de carregar partida o començar de nou.
func change_scene_to(path: String, title: String = "") -> void:
	if _loading or path.is_empty() or GameState.is_dead():
		return
	_loading = true
	_finishing = false
	_use_direct_change = false
	_elapsed = 0.0
	_target_scene = path
	_title.text = title if not title.is_empty() else "EL RASO"
	_status.text = "CARREGANT..."
	_progress.value = 0.0
	visible = true
	_fade_in_from_black()
	GameState.modal_open = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_pick_background()
	_tip.text = _pick_tip()
	FeinaAPart.en_pausa = true
	FeinaAPart.acaba_lectura()
	var err := ResourceLoader.load_threaded_request(path, "PackedScene")
	if err != OK:
		# Fallback: si la càrrega en fil no arrenca, canviem directament.
		_use_direct_change = true
		_status.text = "CARREGANT..."
	set_process(true)


func _process(delta: float) -> void:
	if not _loading or _finishing:
		return
	_elapsed += delta
	if _use_direct_change:
		if _elapsed >= MIN_VISIBLE_TIME:
			_finish_direct()
		return

	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(_target_scene, progress)
	var pct := 0.0
	if not progress.is_empty():
		pct = float(progress[0])
	_progress.value = maxf(_progress.value, clampf(pct * 100.0, 0.0, 95.0))
	# Petita progressió visual encara que la càrrega sigui instantània.
	if pct <= 0.0 and _elapsed < MIN_VISIBLE_TIME:
		var fake := 90.0 * clampf(_elapsed / MIN_VISIBLE_TIME, 0.0, 1.0)
		_progress.value = maxf(_progress.value, fake)
	_status.text = "CARREGANT... %d%%" % int(round(_progress.value))

	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_progress.value = 100.0
		_status.text = "LLEST"
		if _elapsed >= MIN_VISIBLE_TIME:
			_finish_threaded()
	elif status == ResourceLoader.THREAD_LOAD_FAILED \
			or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_finish_direct()


func _finish_threaded() -> void:
	if _finishing:
		return
	_finishing = true
	var packed: Resource = ResourceLoader.load_threaded_get(_target_scene)
	if packed is PackedScene:
		get_tree().change_scene_to_packed(packed)
	else:
		get_tree().change_scene_to_file(_target_scene)
	_hide_after_change()


func _finish_direct() -> void:
	if _finishing:
		return
	_finishing = true
	_progress.value = 100.0
	_status.text = "LLEST"
	get_tree().change_scene_to_file(_target_scene)
	_hide_after_change()


func _hide_after_change() -> void:
	FeinaAPart.en_pausa = false
	# Deixem que l'escena nova arrenqui i només després obrim la cortina,
	# esvaint-la a poc a poc perquè el canvi no sigui un tall sec.
	await get_tree().process_frame
	await get_tree().process_frame
	_fade_out_to_scene()
	if _fade_tween != null:
		await _fade_tween.finished
	visible = false
	_root.modulate.a = 1.0
	_fade.color.a = 0.0
	GameState.modal_open = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_loading = false
	_finishing = false
	_target_scene = ""
	set_process(false)
	scene_loaded.emit()
	var save_game := get_node_or_null("/root/SaveGame")
	if save_game != null and save_game.has_method("request_autosave") \
			and not bool(save_game.call("is_loading")):
		save_game.call("request_autosave", 1.5)


## Entra amb la cortina completament negra i la deixa aparèixer suaument.
func _fade_in_from_black() -> void:
	if _fade == null:
		return
	_fade.color.a = 1.0
	_start_fade_tween(_fade, "color:a", 0.0, FADE_IN_TIME)


## Esvaeix tota la cortina per deixar veure l'escena nova.
func _fade_out_to_scene() -> void:
	if _fade == null:
		return
	_fade.color.a = 0.0
	_root.modulate.a = 1.0
	_start_fade_tween(_root, "modulate:a", 0.0, FADE_OUT_TIME)


func _start_fade_tween(target: Object, property: String, to: float, duration: float) -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(target, property, to, duration)


# ============================================================================
#  Fons i consells
# ============================================================================

func _pick_tip() -> String:
	if MECHANIC_TIPS.is_empty():
		return ""
	return MECHANIC_TIPS[randi() % MECHANIC_TIPS.size()]


func _scan_backgrounds() -> void:
	if not _backgrounds.is_empty():
		return
	for folder in BACKGROUND_FOLDERS:
		var dir := DirAccess.open(folder)
		if dir == null:
			continue
		dir.list_dir_begin()
		var fname := dir.get_next()
		while not fname.is_empty():
			if not dir.current_is_dir():
				var lower := fname.to_lower()
				if lower.ends_with(".png") or lower.ends_with(".jpg") \
						or lower.ends_with(".jpeg") or lower.ends_with(".webp"):
					var path := folder + "/" + fname
					if not _backgrounds.has(path):
						_backgrounds.append(path)
			fname = dir.get_next()
		dir.list_dir_end()


func _pick_background() -> void:
	_scan_backgrounds()
	_background.texture = null
	if _backgrounds.is_empty():
		return
	var start := randi() % _backgrounds.size()
	for i in range(_backgrounds.size()):
		var path: String = _backgrounds[(start + i) % _backgrounds.size()]
		# No repetir la mateixa captura en dues càrregues seguides.
		if _backgrounds.size() > 1 and path == _last_background:
			continue
		var res: Resource = ResourceLoader.load(path)
		if res is Texture2D:
			_background.texture = res as Texture2D
			_last_background = path
			return


# ============================================================================
#  Interfície
# ============================================================================

func _build_ui() -> void:
	_root = Control.new()
	_root.name = "Cortina"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	_background = TextureRect.new()
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_background)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.02, 0.025, 0.62)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)

	# Franja inferior fosca perquè el consell es llegeixi sempre.
	var bottom := ColorRect.new()
	bottom.anchor_left = 0.0
	bottom.anchor_right = 1.0
	bottom.anchor_top = 1.0
	bottom.anchor_bottom = 1.0
	bottom.offset_top = -240.0
	bottom.color = Color(0.015, 0.015, 0.02, 0.9)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(bottom)

	# Títol i barra de càrrega centrals.
	var center := VBoxContainer.new()
	center.anchor_left = 0.5
	center.anchor_right = 0.5
	center.anchor_top = 0.5
	center.anchor_bottom = 0.5
	center.offset_left = -300.0
	center.offset_right = 300.0
	center.offset_top = -110.0
	center.offset_bottom = 110.0
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 14)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	var eyebrow := _label("FIB · DESPRÉS DEL VIRUS", 14, Color(0.83, 0.65, 0.25))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(eyebrow)

	_title = _label("EL RASO", 54, Color(0.95, 0.88, 0.7))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_title)

	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(260, 2)
	line.color = Color(0.83, 0.65, 0.25, 0.9)
	line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(line)

	_status = _label("CARREGANT...", 15, Color(0.86, 0.8, 0.68))
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_status)

	_progress = ProgressBar.new()
	_progress.custom_minimum_size = Vector2(420, 14)
	_progress.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_progress.show_percentage = false
	_progress.add_theme_stylebox_override("background", _bar_style(Color(0.08, 0.075, 0.06, 0.95), Color(0.3, 0.25, 0.15)))
	_progress.add_theme_stylebox_override("fill", _bar_style(Color(0.83, 0.65, 0.25, 1.0), Color(0.83, 0.65, 0.25)))
	center.add_child(_progress)

	# Consell de mecàniques a la franja inferior.
	var tip_panel := PanelContainer.new()
	tip_panel.anchor_left = 0.0
	tip_panel.anchor_right = 1.0
	tip_panel.anchor_top = 1.0
	tip_panel.anchor_bottom = 1.0
	tip_panel.offset_left = 40.0
	tip_panel.offset_right = -40.0
	tip_panel.offset_top = -150.0
	tip_panel.offset_bottom = -58.0
	tip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tip_style := StyleBoxFlat.new()
	tip_style.bg_color = Color(0.03, 0.028, 0.025, 0.92)
	tip_style.border_color = Color(0.55, 0.43, 0.16)
	tip_style.set_border_width_all(1)
	tip_style.set_corner_radius_all(3)
	tip_style.content_margin_left = 20
	tip_style.content_margin_right = 20
	tip_style.content_margin_top = 12
	tip_style.content_margin_bottom = 12
	tip_panel.add_theme_stylebox_override("panel", tip_style)
	_root.add_child(tip_panel)

	_tip = _label("", 17, Color(0.9, 0.85, 0.75))
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tip_panel.add_child(_tip)

	# Fosa negra per sobre de tota la interfície: quan la cortina apareix,
	# comença opaca i s'esvaeix, de manera que el món que hi ha darrere queda
	# tapat abans que es dibuixi la pantalla de càrrega.
	_fade = ColorRect.new()
	_fade.name = "Fosa"
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_fade)


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.02))
	l.add_theme_constant_override("outline_size", 3)
	return l


func _bar_style(fill: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	return s
