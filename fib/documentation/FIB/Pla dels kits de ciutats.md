---
tags: [disseny, plan, ciutats, assets, blender]
---

# Pla dels kits de ciutats

> **Estat (2026-12-31):** fets els 259 models i les maquetes de catorze districtes. Cap ciutat no és encara al joc: vegeu [[Guia per muntar les ciutats]] i [[TO DO]].
> **Objectiu:** deixar fets els assets 3D i el disseny de Barcelona, Puerto Hundido, M-Zero, Zaragoza i Granada abans d'un període llarg sense Claude, de manera que després es puguin muntar les zones sense modelar res.

## 1. Resum

| Ciutat | Ciutat real | Qui hi mana | Idea visual | Peces pròpies |
| --- | --- | --- | --- | --- |
| **Granada** | Granada | Tecnat d'Al-Andalus (capital) | A dalt, palaus nassarites amb tecnologia; a baix, barris blancs, senzills i nets | 30 |
| **Puerto Hundido** | València | Ningú. Presència de la CdE i de la Horda | La mar s'ha menjat la ciutat: carrers d'aigua, passeres i barques | 33 |
| **M-Zero** | Madrid | Segona Gran Horda (capital) | Monuments apedaçats amb ferralla, banyes i trofeus al voltant d'un cràter | 30 |
| **Zaragoza** | Saragossa | Confederació de l'Ebre | Reconstruïda, austera i funcional: formigó, totxo i aigua canalitzada | 26 |
| **Barcelona** | Barcelona | Ningú. Presència de la CdE i del Sindicat Comercial | L'Eixample partit en illes fortificades: cada illa és un poble | 32 |

A més, **104 peces de facció** que serveixen per a qualsevol ciutat. Total: **259 peces**, totes fetes (Granada en té 34 perquè quatre s'han partit en dues).

### Les tres decisions que aguanten el pla

1. **Base de ciutat i capa de facció, per separat.** La CdE surt a tres d'aquestes ciutats i la Horda a dues. Els seus murs, banderes i vehicles es fan un sol cop i es posen a sobre de la ciutat que calgui. Si un dia una ciutat canvia de mans, canvia la capa, no la ciutat.
2. **Només es modela el que no existeix.** Ja hi ha 177 peces d'exterior, 1.170 de reserva i un muntador de façanes (secció 3). Cada ciutat hi afegeix el que la fa reconeixible.
3. **Cada ciutat s'entrega amb una maqueta muntada.** Un magatzem de models no és una ciutat: cal deixar decidit on va cada cosa.

## 2. Què queda fet de cada ciutat

Una ciutat es dona per acabada quan té les sis coses:

| Lliurable | On | Per a què et serveix sense Claude |
| --- | --- | --- |
| **Kit** de models amb col·lisions i ancoratges | `assets/models/<kit>/` | Agafar peces i col·locar-les |
| **Conjunts**: trams de carrer, places i racons ja muntats | `scenes/conjunts/<ciutat>/*.tscn` | Arrossegar un tros de carrer sencer a l'editor |
| **Maqueta** del districte principal, a nivell final | `scenes/maquetes/<ciutat>.tscn` | Passejar-hi, copiar-la i convertir-la en zona jugable |
| **Volums grisos** dels altres districtes, a escala | `scenes/maquetes/<ciutat>_<districte>.tscn` | Saber on va cada edifici i cada carrer |
| **Fitxa de ciutat**: plànol, districtes, entrades, paleta, llum, rètols, llocs per a NPCs i missions | `documentation/FIB/<Ciutat>.md` | Decidir i escriure sense haver de redissenyar |
| **Galeria** amb el nom i les mides de cada peça | `tools/city_kit_gallery.tscn` | Trobar què hi ha |

Les maquetes **no es registren** a `location_registry.gd`: no s'hi pot arribar jugant i no afecten la partida. Per activar-ne una se segueix [[Afegir una ubicació nova]].

**No hi entra:** diàlegs, missions, NPCs amb nom, veus ni balanç. La fitxa només proposa llocs i conflictes.

## 3. Què ja existeix i no s'ha de repetir

Tot això ja és a `main` (fusionat el 2026-12-31). Els kits nous en depenen.

| Peça | PR | Què en fan servir les ciutats |
| --- | --- | --- |
| Kit Ciudad (`CityKit`, 177 peces `KC_*`) | [FIB#20](https://github.com/Crimson-Star-Games-Hub/FIB/pull/20) | Generador, galeria, mòduls d'obra, trens, vehicles, control militar, ruïnes |
| Kit de reserva (`ReservaAssets`, 1.170 peces `RV_*`) | [FIB#21](https://github.com/Crimson-Star-Games-Hub/FIB/pull/21) | Mobles, barques i passeres, casino, laboratori, rètols, plantes, runa |
| Ciudad Caos 2.0 (`caos_facade_kit.gd`, skyline, riu, tramvia) | [FIB#22](https://github.com/Crimson-Star-Games-Hub/FIB/pull/22) | Edificis de fons i de carrer a partir d'una fitxa de dades |
| Personatges nous (6 armadures, teixits) | [FIB#23](https://github.com/Crimson-Star-Games-Hub/FIB/pull/23) | Base per vestir la gent de cada facció |

Comprovat el 2026-12-31: el FIB#22 xoca amb el FIB#20 a `AGENTS.md` i a `test_spent_casings.gd`, i amb el FIB#23 només en aquest últim. Són conflictes petits.

**Límits que venen d'aquests kits:**

- Els edificis `KC_*` són només façana. Per això cada ciutat porta **un interior propi**.
- El joc no té natació. A Puerto Hundido l'aigua on es camina fa com a molt 0,5 m; la fonda queda barrada per la col·lisió.
- No hi ha cap bandera de facció feta. Entren a les capes de facció.

## 4. Regles comunes

1. **Primer la ciutat real.** En una captura sense rètols s'ha de poder dir quina ciutat és.
2. **Un segle i mig.** Vegetació, òxid, sediment i reparacions velles. Res no sembla abandonat fa cinc anys.
3. **Qui mana es veu al terra i a la llum**, no només a les banderes: net o brut, regat o sec, llum estable o foc.
4. **Districtes de 88 × 88 m**, com a Ciudad Caos. Les fites enormes es fan a dos terços, com la catedral de Múrcia, o són de fons.
5. **Art Déco només a les elits**, com fins ara: a Zaragoza, dins dels edificis dels Ciutadans; a Barcelona, al casino del Sindicat.
6. **Rètols:** castellà a Madrid, Zaragoza i Granada; català i castellà a Barcelona; valencià i castellà a Puerto Hundido. Cap rètol no descriu l'estat evident.
7. **Marques i logotips reals, cap.**

### Fites reals: fidels o inspirades

Els edificis antics es poden fer fidels. Els d'arquitectes recents poden tenir drets d'autor o marca registrada, i si el joc es ven això és un risc. L'[article 35.2 de la LPI](https://upo.es/biblioteca/servicios/pubdig/propiedadintelectual/tutoriales/derechos_autor/htm_20.htm) permet reproduir obres de la via pública, però no està clar que empari una reproducció en 3D dins d'un joc comercial. Fins que ho miri algú que hi entengui, la norma és:

- **Fidel:** Alhambra, Torres de Serrans, Micalet, Llotja, el Pilar, Aljafería, Puerta de Alcalá, Santa Maria del Mar, Arc de Triomf.
- **Inspirada, amb disseny propi:** el temple inacabat i la casa ondulada de Barcelona, el museu blanc de València, les torres inclinades de Madrid, la torre i el pont moderns de Zaragoza.

## 5. Capes de facció

Prefixos: `CDE_`, `HOR_`, `TEC_` i `SCO_`. Totes les peces de mur i de terra encaixen a la quadrícula de 4 m dels mòduls `KC_Mod*`.

### 5.1. Confederació de l'Ebre (`CDE_`)

**Llenguatge:** auster i funcional. Formigó prefabricat, totxo, acer pintat de gris verdós i números d'inventari a tot arreu. Tot és recte, reparat i repetit. L'aigua passa per canonades a la vista: qui la controla, mana. Llum blanca i estable.

| Grup | Peces | n |
| --- | --- | --- |
| Obra | Mur prefabricat de 4 m · cantonada de mur · porta de control amb barrera i garita · torre de guaita de formigó · barracó de tributaris · bloc d'habitatge estàndard | 6 |
| Aigua i energia | Aqüeducte de canonada, tram de 8 m · suport en alt · estació de bombeig · font pública amb comptador · dipòsit elevat amb número · turbina a la vista · transformador tancat | 7 |
| Poder | Bandera i màstil · estendard de façana · tribuna d'assemblea · urna i cabina de vot · tauler de lleis i torns · bust d'enginyer fundador | 6 |
| Carrer | Fanal estàndard · banc de formigó · quiosc de racions · megàfon de pal · tanca de cua · carro de repartiment | 6 |
| Vehicles | Camió blindat de comboi · remolc de nuclis de fusió · patrulla de sis rodes | 3 |

### 5.2. Segona Gran Horda (`HOR_`)

**Llenguatge:** no construeixen, **s'apropien**. Agafen un monument i el cobreixen de trofeus, xapa, banyes i foc. Res no és simètric ni està a nivell. Dues veus barrejades: els **Matadores** (arena, capot, espasa, or brut) i **El Purgatorio** (creus, ciris, cadenes, cendra). Llum de foc.

| Grup | Peces | n |
| --- | --- | --- |
| Obra | Palissada de punxes i xapa · porta de banyes · torre de bidons i biga · passarel·la penjada · contrafort de cotxes apilats · remat de ferralla per a cornisa | 6 |
| Trofeus | Tòtem de cascos i matrícules · arc de banyes · bandera i capot gegant · mur d'escuts de facció robats · toro de ferralla gegant · muntanya de botí | 6 |
| Matadores | Barrera d'arena amb burladero · tron del Gran Matador · carro de desfilada · suport d'espases i banderilles · toril de ferro | 5 |
| Purgatorio | Altar de ciris fosos · pas processional amb ruedes · creu de bigues · campana penjada d'una grua · cadenat de penitents · púlpit de ferralla | 6 |
| Campament | Iurta de lones i cuir · foguera en bidó gran · gàbia de presoners · abeurador · cuina d'ast | 5 |
| Vehicles | Camió ariet amb banyes · moto de guerra · carro de guerra estirat | 3 |

### 5.3. Tecnat d'Al-Andalus (`TEC_`)

**Llenguatge:** dos nivells que no es barregen.

- **Mutants:** ceràmica vidrada, estuc blanc, llautó i vidre. La geometria nassarita **és** la tecnologia: les gelosies són plaques solars, els estels de vuit puntes són llums i els canals refrigeren les màquines. Llum càlida i turquesa, silenci i aigua. Res de neó.
- **Humans:** calç, fusta clara i rajola senzilla. Tot net, igual i en bon estat, sense cap màquina a la vista. Còmode i vigilat.

| Grup | Peces | n |
| --- | --- | --- |
| Obra dels mutants | Mur d'estuc amb sòcol de mosaic · arc de ferradura amb porta corredissa · gelosia solar · columna amb nervi de llum · cúpula d'estels · pèrgola fotovoltaica · paviment amb canal refrigerant | 7 |
| Màquines | Minaret d'antena · dipòsit de vidre d'aigua pura · node d'energia en estel · consola de taula baixa · braç de cultiu · moll de drons · dron de reg · dron de vigilància | 8 |
| Cultiu i ciència | Hivernacle octogonal · columna de cultiu vertical · càpsula mèdica · astrolabi projector · vitrina de tractats · llit de regeneració | 6 |
| Barri dels humans | Casa de calç de dues plantes · casa amb pati · taulell de repartiment · bany públic · escola oberta · safareig amb canal · banc de rajola | 7 |
| Control i transport | Pal de veu i càmera · porta entre nivells · càpsula de transport · tram de rail · bandera i estendard | 5 |

### 5.4. Sindicat Comercial de l'Onyer (`SCO_`)

**Llenguatge:** diners que viatgen. Fusta envernissada, verd fosc, llautó i lona de ratlles; tot es plega i es carrega. L'interior de joc surt de les peces de casino del kit de reserva.

| Grup | Peces | n |
| --- | --- | --- |
| Comerç | Pavelló plegable de lona · taulell de canvi amb reixa · caixa forta de carro · bàscula de mercaderies · tarima de subhasta · tauler de cotitzacions | 6 |
| Presència | Bandera i estendard · marquesina de casino · caseta de guàrdia · fanal de llautó | 4 |
| Transport | Camió de caravana · gavarra de mercaderies | 2 |

## 6. Les cinc ciutats

### 6.1. Granada, capital del Tecnat (`GRX_`)

**En una captura:** la muralla vermella a dalt amb cúpules de vidre encès, i a sota un barri blanc impecable on tot és igual.

**Per què és la primera:** els diàlegs del joc ja hi envien el jugador («arribar a Granada») i és la que menys cobreixen els kits que hi ha.

| Districte | Base real | Què hi ha |
| --- | --- | --- |
| **La Alhambra** (maqueta) | Palaus, Alcazaba i Generalife | Ciutat dels mutants: consell, laboratoris, jardins d'aigua |
| **El Albaicín** | Carrers costeruts, cármenes, aljubs, mirador | Barri dels humans, net i vigilat, amb la muralla sempre a la vista |
| **La Vega** | Horta i sèquies | Hivernacles, tractament d'aigua i arribada de combois de la CdE |
| **El Sacromonte** | Coves excavades | Servidors, magatzem fred i el que el Tecnat no ensenya |

| Grup | Peces | n |
| --- | --- | --- |
| Fites | Torre de Comares · Pati dels Lleons a escala · Porta de la Justícia · torre de l'Alcazaba · palau quadrat de pati rodó · façana de la catedral | 6 |
| Muralla | Tram de tapial de 8 m · torre de muralla · llenç trencat i refet amb vidre · rampa empedrada | 4 |
| Mòduls nassarites | Galeria d'arcs de 4 m · arcada polilobulada · sostre de mocàrabs · alfarge de fusta · bassa llarga amb murta · font de lleons · sòcol d'enrajolat · finestra geminada | 8 |
| Albaicín | Carmen amb jardí tapiat · casa de cantonada en pendent · carrer d'escales, tram · aljub amb arc · mirador amb barana · placeta empedrada, mòdul | 6 |
| Coves i vega | Façana de cova · interior de cova, mòdul · sèquia amb comporta · xiprer retallat · magraner | 5 |
| Interior | Sala del Consell: mur, cúpula i estrada | 1 |

**Paleta:** terra vermella, calç, turquesa i llautó. **Conflicte del lloc:** des de cada carrer humà es veu la muralla, i des de la muralla es veu cada carrer.

### 6.2. Puerto Hundido (`VLC_`)

**En una captura:** cases de rajola amb l'aigua al primer pis, una torre octogonal al fons i un vaixell portacontenidors encallat entre els blocs.

**Què va passar (proposta):** sense ningú que mantingués dics i bombes, la mar i l'Albufera es van ajuntar. El port i el Cabanyal són sota l'aigua; la ciutat vella és una illa.

| Districte | Base real | Què hi ha |
| --- | --- | --- |
| **El Cabanyal** (maqueta) | Cases baixes de rajola, vora la mar | Poble d'aigua: passeres, barques i mercat flotant |
| **La Isla** | Torres de Serrans, Micalet, Llotja, Mercat Central | Terra ferma disputada, sense amo |
| **El Dique** | El Grau i el port | Vaixell encallat, grues i l'estació de bombeig de la CdE, que vol recuperar la ciutat |
| **El Cauce** | Llit del Túria i ciutat de la ciència | Closques blanques mig enfonsades i campament de la Horda a la plaça de bous |

| Grup | Peces | n |
| --- | --- | --- |
| Fites | Torres de Serrans · Micalet · Llotja de la Seda · façana de l'estació amb taronges de ceràmica · Mercat Central, cos i cúpula · museu blanc de costelles | 6 |
| Cabanyal | Casa de rajola verda i blanca · casa de rajola blava de dues plantes · casa de cantonada amb frontó · casa enfonsada fins al primer pis · casa esventrada amb escala a la vista · barraca valenciana sobre pilots | 6 |
| Port | Vaixell portacontenidors, proa · vaixell, tram de buc trencat · grua de port caiguda · tinglado modernista · contenidors apilats i inundats · far curt | 6 |
| Viure sobre l'aigua | Plataforma de bidons de 4 m · passera penjada · pont de barques · parada de mercat flotant · casa sobre barcassa · hort flotant · sínia de marea · embarcador de façana | 8 |
| Marques de l'aigua | Línia de musclos i algues per a façana, 4 m · fanal inclinat amb algues · cotxe submergit · bus fent de pont · bardissa de canyís · tronc i brossa encallats | 6 |
| Interior | Sala de columnes de la Llotja amb un pam d'aigua, mòdul | 1 |

**Paleta:** verd d'alga, blanc salí, rajola descolorida i cel baix. **Tècnica:** es parteix de `sea_water.gdshader`; cal un material de «línia d'aigua» que tinti i mulli qualsevol façana per sota d'una cota.

### 6.3. M-Zero, capital de la Horda (`MZ_`)

**En una captura:** la Gran Vía amb totes les cornises plenes de banyes i foc, i al final del carrer el buit del cràter.

| Districte | Base real | Què hi ha |
| --- | --- | --- |
| **La Vía de los Trofeos** (maqueta) | Gran Vía i Callao | Avinguda de desfilades: façanes monumentals vestides amb el botí de cada guerra |
| **La Monumental** | Plaça de Las Ventas | Palau i arena del Gran Matador |
| **La Zona Cero** | Un barri sencer esborrat | Cràter vitrificat, esquelets de torres i processons del Purgatorio |
| **Los Corrales** | Atocha i les vies | Tallers de guerra, mercat d'esclaus i cavallerisses |

| Grup | Peces | n |
| --- | --- | --- |
| Fites | Plaça neomudèjar, façana i torres · plaça, tram de grades · Puerta de Alcalá · edifici de cantonada amb cúpula · gratacel dels anys vint amb rellotge · torres inclinades, parella · nau d'estació de ferro i vidre | 7 |
| Gran Vía | Façana monumental de 10 plantes · façana amb templet al terrat · cinema de gran marquesina · boca de metro · baixos de granit amb aparador saquejat · grup escultòric de terrat | 6 |
| Barri | Corrala amb galeries i pati · casa de totxo i balcons · mitgera oberta amb pisos habitats · quiosc de fosa | 4 |
| Zona Cero | Vora de cràter, tram · terra vitrificat, mòdul · esquelet de torre fosa · façana ombrejada per l'explosió · bigues retorçades · túnel de metro obert al cel | 6 |
| Reconstrucció salvatge | Forat de façana tapat amb xapa · planta afegida de vagons · pont entre terrats · escala de bastida · xemeneia de forja sobre edifici | 5 |
| Interior | Sala del tron sota les grades, mòdul de volta · passadís del toril | 2 |

**Paleta:** granit fumat, totxo, vermell capot, or brut i cendra. **Contradicció a resoldre:** [[Lore del Joc]] diu que la Horda «no construeix ciutats; les saqueja». Aquí es respecta: M-Zero no té ni un edifici nou, només monuments ocupats i coberts.

### 6.4. Zaragoza (`ZGZ_`)

**En una captura:** les torres del Pilar restaurades sobre el riu, amb canonades numerades, cues ordenades i ni un paper a terra.

| Districte | Base real | Què hi ha |
| --- | --- | --- |
| **La Ribera** (maqueta) | Pont de Pedra, Ebre i assut | Turbines, resclosa, aqüeducte i passeig: el cor de la CdE a la vista |
| **El Foro** | Plaça del Pilar i la Seo | Assemblea, vot i cerimònia. Només hi viuen Ciutadans |
| **El Polígono** | Barris obrers i Delicias | Blocs estàndard de tributaris, tallers i racions |
| **La Aljafería** | Palau fortificat | Caserna, presó i entrada dels Salvatges |

Els quatre estaments del lore es llegeixen caminant: del marbre del Foro als barracons de la Aljafería.

| Grup | Peces | n |
| --- | --- | --- |
| Fites | Basílica del Pilar, façana i cúpules · torre del Pilar · Pont de Pedra, tram · Aljafería, porta i torrassa · torre mudèjar · muralla romana · torre de l'aigua moderna | 7 |
| Riu i enginyeria | Assut amb comportes · sala de turbines de vidre i formigó · resclosa de canal · mur de riba amb escala · sortida de canal amb reixa · pont de canonades | 6 |
| Ciutat | Casa de totxo amb ràfec aragonès · bloc restaurat amb pedaços de formigó · porxos de passeig, mòdul · mercat de ferro · edifici de l'Assemblea · magatzem de racions | 6 |
| Polígon | Nau taller de sostre corb · menjador col·lectiu · pati de formació · safareig col·lectiu · hort en testos numerats | 5 |
| Interior | Hemicicle de l'Assemblea, mòdul de grada · estrada presidencial Art Déco | 2 |

**Paleta:** totxo clar, formigó, gris verdós i aigua blava. **Risc:** que quedi avorrida. Es compensa amb moviment (aigua, turbines, combois) i amb el contrast entre estaments.

### 6.5. Barcelona (`BCN_`)

**En una captura:** una cruïlla amb els quatre xamfrans tapiats i vigilats, cadascun amb la seva bandera, i al fons un temple a mig fer amb les grues rovellades.

**Idea:** sense govern comú, cada illa de l'Eixample s'ha tancat. Els carrers són terra de ningú, els xamfrans són les portes i els patis interiors són horts, places i mercats.

Una illa real fa [113,3 m de costat](https://www.slate.fr/story/209108/barcelone-eixample-gaudi-cerda-architectes-modernistes-empreinte-ville) i no cap en un districte. La maqueta té **una cruïlla sencera i un pati d'illa**, que és el que la fa reconeixible.

| Districte | Base real | Què hi ha |
| --- | --- | --- |
| **L'Eixample** (maqueta) | Cruïlla, passeig i pati d'illa | Dues illes enfrontades i una de neutral |
| **La Ciutat Vella** | Gòtic, Born, Santa Maria del Mar | Carrerons, i el casino i mercat del Sindicat sota el ferro del Born |
| **El Port** | Barceloneta, Colom, Port Vell | Contraban, telefèric trencat i gavarres |
| **Montjuïc** | Castell i Palau | Guarnició petita de la CdE amb antena i dipòsit d'aigua |

| Grup | Peces | n |
| --- | --- | --- |
| Fites | Temple inacabat amb grues · casa ondulada de pedra · casa d'escates i ossos · Arc de Triomf · Santa Maria del Mar, façana · columna del navegant · tres xemeneies · torre de telefèric | 8 |
| Eixample | Xamfrà modernista amb tribuna · façana regia amb esgrafiats · façana senzilla de rendes · façana del darrere amb galeries · coronament de trencadís · portal modernista amb porter mort | 6 |
| Illa fortificada | Xamfrà tapiat amb porta de vagons · mur de carrer entre façanes · pont entre illes · torre d'aigua d'illa · hort de pati, mòdul · coberta de mercat de pati | 6 |
| Ciutat Vella i port | Carreró gòtic amb arc · casa gòtica de pedra · mercat de ferro del Born, tram · bloc estret de la Barceloneta · magatzem de port amb porxos | 5 |
| Carrer | Fanal-banc de ferro i trencadís · panot de flor, mòdul de vorera · font de quatre figures · quiosc de flors · plàtan mig mort · entrada de metro | 6 |
| Interior | Vestíbul modernista amb escala i ascensor | 1 |

**Paleta:** pedra de Montjuïc, ferro verd, ceràmica trencada i ombra de plàtan.

## 7. Materials i façanes

**Estils nous del muntador de façanes** (una fila de dades cadascun): modernista, renda de l'Eixample, gòtic, rajola del Cabanyal, eclèctic valencià, monumental de Gran Vía, corrala, totxo aragonès, prefabricat de la CdE i calç de l'Albaicín.

**Textures pròpies, pintades amb els mateixos scripts que els mobles:** mosaic nassarita (tres dibuixos), rajola del Cabanyal (quatre), trencadís, panot de flor, esgrafiat, tapial, teula vidriada, vidre de cràter i crosta de musclos. Si alguna surt millor d'AmbientCG (CC0), et demanaré permís abans de descarregar-la.

**Cal·ligrafia àrab:** cap text inventat. Només geometria i motius vegetals fins que una persona que llegeixi àrab en validi les frases.

| Límit | Valor |
| --- | --- |
| Edifici o mòdul | 15.000 triangles |
| Fita única | 26.000 per peça; les més grans es parteixen |
| Materials per peça | 24 com a màxim |
| Vista de maqueta a qualitat Mitjana | 2 M de triangles, 1.000 crides de dibuix, 2 GB de VRAM |
| Pes al repositori | uns 110 MB en total (el Kit Ciudad fa 0,42 MB per peça) |

## 8. Producció

### Fases

- [x] **0. Base comuna.** El generador i `CityKit` accepten diversos kits, i hi ha 18 textures pròpies. Falten la línia d'aigua i els estils de façana, que es faran amb les maquetes.
- [x] **1. Capes de facció:** CdE, Tecnat, Sindicat i Horda (104 peces).
- [x] **2. Els cinc kits de ciutat:** Granada (34), Puerto Hundido (33), M-Zero (30), Zaragoza (26) i Barcelona (32). Llista a [[Catàleg dels kits de ciutats]].
- [x] **3. Les maquetes:** catorze districtes, el principal de cada ciutat i nou més.
- [x] **4. Tancament:** guia i comprovador perquè una altra IA hi continuï. La prova real de fer jugable una maqueta seguint la guia **no s'ha fet**.

**Per què aquest ordre:** l'usuari va decidir el 2026-12-31 fer primer tots els models i deixar les maquetes per al final, sense pilot de Granada. Si l'accés s'acaba abans d'hora, ja estarà fet el que no podria fer sense Claude.

### Temps

| Fase | Temps de feina de Claude (estimació) |
| --- | --- |
| 0 | 1 h |
| 1 | 3 h |
| 2 | 6 h |
| 3 | 8 h |
| 4 | 2 h |
| **Total** | **unes 20 h**, sense comptar les teves revisions |

Surt de dues sessions reals: les 1.170 peces de reserva van sortir en menys de dues hores i els quatre districtes de Ciudad Caos 2.0 en unes cinc. Les fites d'aquest pla són més difícils que un moble, i per això el càlcul és més alt per peça.

### Com es dona per bona cada fase

- Captures de cada fita **al costat de la foto real**, mirades una per una.
- `test_city_kit.gd` ampliat als kits nous: catàleg, materials, pressupost, col·lisions i portes lliures.
- `audit_city_kit.gd` a 0. A les maquetes, també `audit_zfight`, `audit_overlaps_all`, `audit_floating_all`, `audit_light_signs_all` i `audit_curtains_posters_all`.
- `run_tests.bat` en verd i maqueta dins del pressupost de rendiment.
- Recorregut a peu de la maqueta, escales i passeres incloses.

### Riscos

| Risc | Què s'hi fa |
| --- | --- |
| L'accés s'acaba a mitges | Un PR per fase i kits abans que maquetes |
| Les cinc ciutats s'assemblen | Fites pròpies, paleta pròpia i la prova de la captura sense rètols |
| El repositori creix massa (ja fa uns 1,8 GB) | Pressupost de MB per kit i textures compartides |
| Un model surt malament i no hi ha ningú per refer-lo | Es conserven els generadors de Blender amb `README`; qualsevol peça es pot tornar a construir amb una ordre |

## 9. Decisions per confirmar

| Pregunta | Proposta |
| --- | --- |
| Quan perds l'accés? | És el que més canvia el pla. Amb menys d'una setmana: fases 0 a 3 i deixar les maquetes per a l'últim. |
| Fem Granada primer? | Decidit: primer tots els models, i les maquetes al final. |
| Per què és enfonsada València? | Dics abandonats i mar alta, sense cap explosió. |
| Hi ha hagut bombes a Madrid? | Sí, com diu el lore; el cràter és el centre de la ciutat. |
| «Mutants» o «ghouls»? | «Mutants», com ja diuen els diàlegs. [[Lore del Joc]] encara diu «ghouls» i s'hauria d'unificar. |
| «M-Zero» o «Madrid Zero»? | «M-Zero» als mapes i a la parla; «Madrid Zero» com a nom antic. |
| Presència de Terra Lliure a Barcelona? | El lore la situa a Terrassa i Sabadell, al costat. No l'has mencionada i no hi és; una illa podria ser seva. |
| Vestuari de cada facció? | Fora d'aquest pla. Es pot afegir com a fase 6 sobre les armadures del FIB#23. |

El Sindicat Comercial encara no existeix a `faction.gd`: s'hi haurà d'afegir quan Barcelona sigui jugable.

## 10. Fonts

Mides comprovades el 2026-12-31; la resta es verifiquen quan es modeli cada fita.

- Illa de l'Eixample, 113,3 m: [Slate](https://www.slate.fr/story/209108/barcelone-eixample-gaudi-cerda-architectes-modernistes-empreinte-ville).
- Micalet, uns 51 m fins a la terrassa: [Ajuntament de València](https://www.valencia.es/documents/d/guest/9-el-micalet), [Barceló](https://www.barcelo.com/guia-turismo/es/espana/valencia/que-ver/miguelete-valencia/).
- Las Ventas, arena de 60 m de diàmetre i estil neomudèjar: [Comunidad de Madrid](https://www.comunidad.madrid/node/75312), [Wikipedia](https://en.wikipedia.org/wiki/Las_Ventas).
- Torres del Pilar, entre 90 i 98 m segons la font: [Turismo de Aragón](https://www.turismodearagon.com/ficha/una-catedral-dos-experiencias-museo-pilarista-y-la-torre-mirador/), [Wikipedia](https://en.wikipedia.org/wiki/Basilica_del_Pilar).
- Pati dels Lleons, quatre canals i font central: [Wikipedia](https://en.wikipedia.org/wiki/Court_of_the_Lions).
- Llibertat de panorama: [UPO](https://upo.es/biblioteca/servicios/pubdig/propiedadintelectual/tutoriales/derechos_autor/htm_20.htm), [Legal Today](https://www.legaltoday.com/practica-juridica/derecho-mercantil/mercantil/proteccion-legal-de-las-esculturas-2023-11-27/).
