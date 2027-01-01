---
tags: [disseny, plan, ciudad_caos]
---

# Pla de Ciudad Caos

> **Canvi del 2027-01-01:** ni Terra Lliure ni l'Embaixada de la Confederació són ja a Ciudad Caos. La Confederació és a Zaragoza, el casino és una ruïna i els districtes es travessen caminant. Aquest pla es conserva tal com es va escriure.
>
> **Repoliment del 2027-01-01 (fases A–C aprovades per l'usuari):** el Tecnat tampoc hi té delegació — és aïllacionista. La Salma és una científica independent i boja que aixeca la seva torre per parlar amb el Tecnat pel seu compte; la ràdio d'alt rang la munta ella amb dos nuclis de sentinella i, amb ella, tots dos poden contactar-hi (la veu envia a Granada). Els Barons deixen el donatiu diari: la relació puja amb un compte per dipòsits i complint encàrrecs. La Horda hi queda reduïda a cel·la: només El Corralero (fase D feta — fora el Matón i la sentinella de l'Almacén; la gàbia és un negoci local de deutors, El Coso una plaça local i el germà Damián un predicador solitari sense facció). Ciudad Caos no té govern: hi manen els diners dels Barons, la caritat dels Jesuïtes i els blocs que s'ho fan sols.

> **Redisseny visual proposat (2026-12-30):** [[Pla de Ciudad Caos 2.0]] substituirà la secció 4 (estil arquitectònic) quan s'aprovi.

> **Estat:** disseny tancat i implementació en curs (2026-12-24). **Fases 1, 2, 3 i 4 implementades i jugables** (El Arrabal, El Casco Viejo amb El Coso i l'Hospital de la Caritat, El Ensanche amb l'Embaixada de la CdE i La Estación amb l'Almacén). Resta la Fase 5 de contingut i poliment.

Ciudad Caos és l'antiga **Múrcia**, la ciutat que, segons el Doctor Garcia, «mai es va refer completament»: anarquia total, fam i desesperació, sense un poder únic que la governi. És la destinació natural després de la [[Missió Successió]] (tots els epílegs hi acaben marxant) i el lloc on han de tancar sentit les missions d'origen pendents (ambaixada de la CdE, ràdio d'alt rang, font d'esclaus i aliances amb faccions secundàries).

## Resum de decisions

| Pregunta | Decisió |
| --- | --- |
| Quan hi pot anar el jugador? | **Després de la Successió**, en tancar l'epíleg (qualsevol final, inclòs l'anarquia i el venciment del termini). Abans, el pas està barrat. |
| Com hi va? | Un cop desbloquejat, per la **carretera/portal de llevant d'El Raso** (nou control a la perifèria est, separat del camí de la platja). L'epíleg ofereix marxar-hi directament. També s'obre com a **ubicació provincial** amb viatge ràpid (2 racions des d'El Raso). |
| És una sola ubicació? | **No.** Al mapa provincial és **una sola ubicació** (`ciudad_caos`), però al món són **4 districtes en escenes separades** + interiors, com ja passa a El Raso. |
| Quins districtes? | **El Arrabal** (entrada i hub), **El Casco Viejo** (ruïnes antigues, Jesuïtes i El Coso), **El Ensanche** (reconstrucció fallida, Embaixada de la CdE, Barons i Tecnat) i **La Estación** (indústria ferroviària, mercat negre i Horda). |
| Estil arquitectònic? | Ruïna urbana de Múrcia en **tres capes**: barroc/neoclàssic ruïnós + racionalisme/brutalisme de reconstrucció fallida + ocupació de xapa i runa. L'antic casino de l'Ensanche és una ruïna Art Deco cremada, no una illa habitada. |
| Faccions? | Cap govern: els Barons de Jerez (diners), els Jesuïtes (caritat), la gent del barri i una sola cel·la de la Segona Gran Horda (El Corralero). Ni la Confederació de l'Ebre (a Zaragoza), ni Terra Lliure, ni el Tecnat (aïllacionista) hi tenen seu. La Guàrdia Atlàntica no hi té seu (només drons o ràdio com a rerefons). |
| Rètols? | Tots els cartells físics en **castellà**; interfície, diàlegs i títols en **català**. |

---

## 1. Quan i com hi arriba el jugador

### 1.1. Desbloqueig (quan)

- El camí a Ciudad Caos és **obert des del primer dia** (ho va canviar la reordenació de viatges i vehicles; el test `test_ciudad_caos` ho asserta: el gate no conté cap `required_flag`). La barrera del control és decorativa i sempre alçada. Ja no existeix el flag `caos_desbloquejat`.

### 1.2. El viatge (com)

- **Nou portal a El Raso:** un brancal propi a la perifèria de llevant d'El Raso, separat del Camí de la platja (per exemple, des de l'Esplanada industrial o un curt ramal nou), amb el rètol físic `CARRETERA A CIUDAD CAOS` i un control de pas. Així encaixa amb el text dels epílegs («el portal de llevant cap a Ciudad Caos») sense tocar el portal de la Platja del Naufragi.
- **Primera arribada:** a peu pel portal de llevant d'El Raso (trigger `road_to` a `scene_exit_trigger.gd`), que descobreix la ubicació provincial i obre el mapa de carretera. Els epílegs de la Successió hi apunten com a destí, però ja no en són la porta.
- **Ubicació provincial:** `ProvincialMapData` afegeix `LOCATION_CAOS := &"ciudad_caos"` (`name: "Ciudad Caos"`, `scene_id: "caos_arrabal"`, `map_id: "caos_arrabal"`, al nord d'El Raso). La fita `FitaCiudadCaos` (`TravelLandmark` a l'entrada d'El Arrabal) descobreix la ubicació i obre les rutes.
- **Rutes i cost:** `El Raso ↔ Ciudad Caos` costa **2 racions** (és el viatge més llarg de la província). La resta de rutes cap a Ciudad Caos (Naufragi, Camp) es calculen per El Raso amb el cost acumulat; cal declarar les arribades `travel_arrival()` per a tots els parells possibles, totes apuntant a l'entrada d'El Arrabal o a la tornada corresponent.
- **Tornada:** es pot tornar a El Raso a peu pel mateix portal o amb viatge ràpid des de la fita (2 racions). El Raso conserva l'estat del govern (`govern_raso`, `anarquia_raso`…).
- **Dins la ciutat:** els districtes es connecten a peu per portes/carrers amb `SceneTransitions` (`SCENES`, `PORTAL_LINKS`, `ARRIVALS`). No hi ha viatge ràpid entre districtes en la primera versió; el mapa local (M) és el del districte on ets.

### 1.3. Rampes de dificultat i moment del dia

- És accessible des del primer dia, tot i que està pensat per a personatges amb equipament mitjà-bó. L'ordre natural de visita és Arrabal → Casco Viejo → Ensanche → Estación, amb enemics i perills creixents.
- Tots els districtes comparteixen el cicle `DayNight`. De dia hi ha mercat, veïns i patrulles; de nit hi ha més bandes, gossos mutants i llums de sodi/generadors. El clima compartit (`SkyWeather` amb `weather_zone = "ciudad_caos"`) ja està preparat per a tempesta al vespre i boira a l'alba.

---

## 2. Per què dividim Ciudad Caos en escenes

Tota la ciutat en una sola escena seria massa gran, pesada i difícil de mantenir: El Raso ja és una escena gran i els interiors ja viuen en escenes a part. Per tant:

- **Una ubicació provincial, quatre districtes.** Al mapa provincial Ciudad Caos és un sol node; al món és un conjunt de 4 escenes exteriors contigües unides per portals, cadascuna amb la seva paleta, la seva densitat i el seu to.
- **Interiors en escenes pròpies**, com fa El Raso amb l'Ajuntament, el Motel, l'Església o les fàbriques.
- Cada districte té la seva entrada a `MapScreen.MAPS`, el seu títol a `ZoneRegistry`, la seva paleta a `ZonePalette` i les seves proves.
- Això permet construir i publicar la ciutat **per fases**: cada districte és jugable i tancat abans de començar el següent.

---

## 3. Districtes

### 3.1. El Arrabal (`scenes/caos_arrabal.tscn`) — Fase 1

**Funció:** entrada de la ciutat i hub neutral. És el primer que veu el jugador en arribar.

- **Zones interiors del districte:**
  - *Control de la Carretera*: el portal des d'El Raso, barrera, garita i fita de viatge.
  - *Mercado de la Chapa*: parades de supervivents (menjar, aigua/racions, munició bàsica, brossa), venedors i trueque.
  - *Cobertizo*: banc de fabricació i reparació, tauler d'encàrrecs.
  - *Barracas del Barranco*: carrerons de xapa i lona, veïns, un sanador/curandero i contactes.
  - *Posada*: punt de descans i de trobada de contactes (pot ser exterior amb taulell i habitacions tancades, o un petit interior si cal).
- **Estil:** auster post-apocalíptic + racionalista de serveis (antics magatzems i duana de carretera) + barraques de xapa, lona, fusta i runa. Sòl de fang i asfalt trencat, cables, generadors i llums de sodi.
- **Faccions:** gent del barri, un petit punxo dels Barons de Jerez i rumors de la CdE i de la Horda. Sense seu de facció principal.
- **Perills:** gossos mutants i saquejadors a la perifèria, més actius de nit. El nucli del mercat és zona segura.
- **Portals:** a El Raso (sud), al Casco Viejo (oest/nord), a El Ensanche (nord/est) i a La Estación (sud-est).

### 3.2. El Casco Viejo (`scenes/caos_casco.tscn`) — Fase 2

**Funció:** la Múrcia antiga en ruïnes; religió, caritat i el poder fosc de la Horda.

- **Zones interiors del districte:**
  - *Plaza del Cardenal*: plaça amb la catedral esfondrada al fons, pou, foguera i vida de carrer.
  - *Catedral de Santa María (ruïna)*: façana i nau esqueletitzada (no transitable en la primera passada, límit visual).
  - *Palau Episcopal / Antic Seminari*: restes de l'antiga diòcesi de Ciudad Caos (d'on ve el Rector Andrés); ruïnes i lore opcional, sense lore dump.
  - *Hospital de la Caridad* (`scenes/caos_caridad.tscn`): interior dels Jesuïtes. Curador, medicines i una missió de caritat. Reutilitza el llenguatge de l'hospital i l'església.
  - *El Coso* (Plaça de Toros): recinte emmurallat amb porta; a dins, `scenes/caos_coso.tscn` amb arena i galeries. Seu de la cel·la dels Matadores i els predicadors d'El Purgatorio.
  - *Barrio de las Adoberies*: carrerons, adoberies en ruïnes i una casa segura clandestina de Terra Lliure.
- **Estil:** **barroc i neoclàssic murcià en ruïnes** — pedra calcària, estuc escrostonat, arcs, balcons de ferro forjat, teula àrab esfondrada, campanar, patis amb tarongers secs — amb afegits racionalistes posteriors. Paleta de pedra, terrissa apagada i vermell fosc.
- **Faccions:** Jesuïtes (Hospital de la Caridad) i la gent del barri. El germà Damián és un predicador solitari sense facció; El Coso és una arena local on mana qui paga, amb compradors ocasionals de la Horda. A l'antic seminari hi pot haver rastres de l'antiga diòcesi.
- **Perills:** saquejadors i gossos a les ruïnes. L'hospital és refugi neutral.
- **Ganxo de missió:** el mercat local de deutors d'El Mayoral per a l'origen de l'esclavista (flag `troba_nova_font_esclaus`).

### 3.3. El Ensanche (`scenes/caos_ensanche.tscn`) — Fase 3

**Funció:** el poder econòmic; la reconstrucció que no es va acabar.

- **Zones interiors del districte:**
  - *Plaza de la Reconstrucción*: gran plaça dura amb una obra aturada al centre.
  - *Bloques del Ensanche*: blocs de formigó, galeries, passarel·les i torres inacabades; carrers amples i buits.
  - *Antic Casino de Murcia*: ruïna Art Deco cremada i mig ensorrada (sense interior jugable). Ja no és l'Embaixada de la CdE: la Confederació és a Zaragoza.
  - *Casa de Canvi de los Barones*: taulell i magatzem dels Barons de Jerez (contraban, objectes rars, favors i deutes); exterior amb taulell i un petit interior.
  - *Torre de la Salma*: torre mig construïda amb antena que una científica independent aixeca pel seu compte per parlar amb el Tecnat. Amb dos nuclis de sentinella hi munta la ràdio d'alt rang de l'origen científic (`radio_alt_rang`).
- **Estil:** **racionalista i brutalista de reconstrucció fallida** — formigó vist, gelosies, balcons correguts, blocs d'habitatges, ferralla i obres aturades — amb les restes **Art Deco negre i daurat** del casino com a ferida més gran del districte.
- **Faccions:** Barons de Jerez (Casa de Canvi) i la Salma, independent i sense facció.
- **Ganxos:** origen científic (la ràdio de la Salma); pujar relació amb els Barons per a l'origen del mercader. L'origen diplomàtic es resol a l'Assemblea de Zaragoza.

### 3.4. La Estación (`scenes/caos_estacion.tscn`) — Fase 4

**Funció:** la cara bruta de la ciutat; indústria morta, mercat negre i esclavatge.

- **Zones interiors del districte:**
  - *Andenes i Marquesina*: estació de ferrocarril amb marquesina de ferro i vidre trencat, vies mortes i vagons.
  - *Talleres*: naus i tallers amb eines, ferralla i botí; possible banc de fabricació secundari.
  - *Mercado Negro*: carreró de parades i magatzems, venedor de contraban i encàrrecs.
  - *Corrales de la Horda*: closos i gàbies on els Matadores guarden presoners; nexe amb l'origen de l'esclavista i amb El Coso.
  - *Magatzem de l'Estació* (`scenes/caos_almacen_estacion.tscn`): interior de magatzem amb botí, registres i una possible missió de rescat/alliberament.
- **Estil:** **industrial racionalista ferroviari** — maó i ferro, marquesina, vies i vagons rovellats, sitges, dipòsits, grues i tanques — amb sutge, oli, òxid i verd de coure. Paleta fosca i freda amb llums de senyal vermells.
- **Faccions:** El Corralero és l'únic home de la Segona Gran Horda que queda a la ciutat; la resta són traficants locals (els Barons al mercat negre, els venedors de presos de l'Almacén) i la gent del barri. Sense govern.
- **Perills:** gossos mutants entre vagons i traficants; zona de més risc de la ciutat.

### 3.5. Resum d'escenes

| Escena | Tipus | Districte pare | Fase | Funció principal |
| --- | --- | --- | --- | --- |
| `caos_arrabal.tscn` | Exterior | — | 1 | Entrada, hub i mercat |
| `caos_casco.tscn` | Exterior | — | 2 | Ruïnes antigues, Jesuïtes, El Coso |
| `caos_caridad.tscn` | Interior | Casco Viejo | 2 | Hospital dels Jesuïtes |
| `caos_coso.tscn` | Interior | Casco Viejo | 2/4 | Arena local i galeries |
| `caos_ensanche.tscn` | Exterior | — | 3 | Blocs, casino en ruïnes, Barons, torre de la Salma |
| `caos_estacion.tscn` | Exterior | — | 4 | Estació, mercat negre, corrals |
| `caos_almacen.tscn` | Interior | Estación | 4 | Magatzem, botí i gàbia |

Els interiors de la Casa de Canvi i de la Posada poden ser taulells exteriors en la primera passada i convertir-se en escena pròpia més endavant si el contingut ho demana.

---

## 4. Estil arquitectònic i identitat visual

Ciudad Caos no és una ciutat reconstruïda sinó **una ciutat que va quedar a mitges**. Això es tradueix en tres capes constructives que conviuen a tots els districtes:

1. **Múrcia vella (barroc/neoclàssic):** pedra calcària sorrenca, estuc, arcs, teules, ferro forjat, campanars i patis. Concentrada al Casco Viejo i en restes aïllades a la resta.
2. **Reconstrucció fallida (racionalista/brutalista):** formigó vist, gelosies, blocs d'habitatges, passarel·les, places dures i obres aturades amb ferralla. És la capa dominant a l'Arrabal i l'Ensanche.
3. **Ocupació i misèria (auster + xapa):** barraques de xapa, lona, fusta i runa enganxades a les ruïnes, cables, generadors, tanques, pintades i rètols en castellà.

**L'Art Deco** (negre i daurat, marbre i llautó) queda reservat a l'Embaixada de la CdE, l'antic casino/banc: una illa daurada neta i vigilada dins del caos. Així es manté la regla del projecte que l'Art Deco és el llenguatge de les elits i es reforça el contrast social.

### Regles visuals

- **Materials PBR sempre** amb `MaterialFactory` / `PbrShaderMaterial` / `hero_pbr.gdshader` (albedo, normal i rugositat); res de colors plans. Nova biblioteca `CaosMaterialLibrary` que delegui en les existents, amb 2–3 sets PBR nous d'AmbientCG (formigó brut, maó industrial, pedra de Múrcia) documentats amb llicència i mida.
- **Il·luminació atmosfèrica** com a `main.tscn`/`raso.tscn`: ACES, SSAO/SSIL, boira, glow suau, `post_process.tscn`, `SkyWeather` amb `climate_enabled = true`, `auto_weather = true`, `weather_zone = "ciudad_caos"`, pluja/vent/bassals/materials mullats, i `AdvancedLighting` (VoxelGI cuit) als interiors.
- **Llums de la ciutat:** llum de sodi, generadors, fogueres, espelmes, llums de senyal ferroviàries i rètols lluminosos vells; res de neó ciberpunk ni d'energia neta. L'Embaixada és l'única zona amb llum daurats i estable.
- **Decals i desgast:** `DecalPass` amb nous decals en castellà (pintades, rètols de serveis, senyals viàries) i una capa `CaosWear` (sutge, humitat, rovell, guix escrostonat, esquerdes, olis) per districte, similar a `RasoWear`.
- **Cartells físics en castellà:** `CONTROL DE ACCESO`, `CARRETERA A CIUDAD CAOS`, `MERCADO`, `HOSPITAL DE LA CARIDAD`, `PLAZA DE TOROS`, `EMBAJADA DE LA CONFEDERACIÓN DEL EBRO`, `CASA DE CAMBIO`, `ESTACIÓN`, `ANDÉN 1`, etc. No es posen cartells que descriguin l'estat evident de les ruïnes.
- **So:** `AmbientDirector` amb llits per a exteriors de ciutat (dia/nit) i interiors; bucles posicionals amb `AmbienceSoundLibrary` (mercaderia, generadors, campanes, metall de l'estació, drons); opcionalment `CaosHubAudio` per districte (com `RasoHubAudio`).
- **Paletes (`ZonePalette`):** una per districte, totes fosques i desaturades amb accents càlids/vermells:
  - Arrabal: cendra i formigó, fusta i rovell, accent carbassa, llum de sodi.
  - Casco Viejo: pedra sorrenca i terrissa apagada, accent vermell fosc, llum de ciri i capvespre.
  - Ensanche: formigó fred i acer, accent daurat (només a l'Embaixada), llum blanca de sodi.
  - Estación: sutge i ferro, accent verd coure i vermell de senyal, llum freda.

---

## 5. Faccions, missions d'origen i contingut

| Faccions / lloc | Districte | Utilitat de joc |
| --- | --- | --- |
| **Barons de Jerez** (Casa de Canvi) | Ensanche / Estación | Comerç de contraban, compte amb saldo, relació per a l'origen del mercader. |
| **Jesuïtes** (Hospital de la Caridad) | Casco Viejo | Curador, medicines, caritat; relació per a l'origen del mercader. |
| **Segona Gran Horda** (cel·la mínima) | Estación (El Corralero) | Contacte de l'origen de l'esclavista (`troba_nova_font_esclaus` via El Mayoral, mercat local de deutors). |
| **La Salma** (independent, sense facció) | Ensanche | Munta la ràdio d'alt rang de l'origen científic (`radio_alt_rang`) amb dos nuclis de sentinella i contacta amb el Tecnat. |

La Confederació de l'Ebre és a Zaragoza (origen diplomàtic), Terra Lliure no surt enlloc de moment i el Tecnat no té delegació fora de les seves fronteres.

- Les missions d'origen tenen els objectius a `fib/quests/origens/`. Tres es poden completar des de Caos (científic, esclavista, mercader); la diplomàtica es resol a Zaragoza. El Contracte GA és de la Guàrdia Atlàntica: la Casa de Canvi només en paga l'efectiu, sense relació amb els Barons.
- Les missions secundàries i els diàlegs s'escriuran seguint la [[Guia de diàlegs i lore]]: 150 anys després de l'Apocalipsi, ningú no recorda el món antic, res de lore dump, cada facció sap només la seva part i la ciutat no té un govern únic (canon del Doctor Garcia).
- Possibles fils de contingut (a validar quan s'escriguin): la lluita dels Jesuïtes per mantenir obert el dispensari, el deute d'un veí amb els Barons, un pres dels corrals de l'Estació, i el pulso entre la CdE i Terra Lliure.

---

## 6. Integració tècnica (què es toca)

- **Registres centrals:** `SceneTransitions` (`SCENES`, `ARRIVALS`, `PORTAL_LINKS`), `ProvincialMapData` (`LOCATION_CAOS`, `ORDER`, `LOCATIONS`, `ROUTES`, `TRAVEL_ARRIVALS`, `location_for_map_id`, `location_for_scene_path`), `MapScreen.MAPS` (un plànol per districte), `ZoneRegistry` (`TITLES`, `CARD_TITLES`), `ZonePalette` (`ZONES`).
- **Portal d'El Raso:** `scene_exit_trigger.gd` amb `road_to = ciudad_caos`, sense flag; la barrera és decorativa i sempre alçada.
- **Viatge provincial:** `GameState` ja té `discover_provincial_location()`, `evaluate_fast_travel()` i `try_fast_travel()`; només calen les dades noves a `ProvincialMapData` i les proves.
- **Estructures de món:** seguir el patró `*_world.gd` / `*_shell.gd` / `*_props.gd` / `*_scene.gd` amb *builders* reutilitzables, scripts per sota de ~400–500 línies. Reutilitzar `MansionAssets`/`HeroMaterialLibrary` per a l'Embaixada Art Deco, `BrutalistAssets`/`HospitalShell` per als interiors, `RasoAssets`/`CampAssets` per a barraques i runa, `FactoryAssets`/`factory_common_props` per a l'Estació, `ChurchShell`/`church_props` com a base del Casco i `HeroDressing`/`PropDresser` per a la decoració.
- **Assets nous:** kits de Blender amb `mansion_builder_lib.py` (weighted normals, `resolve_coplanar_faces`, AO de vèrtex), PBR incrustat o triplanar, pressupost de triangles similar a les zones hero actuals, `.import`/`.uid` conservats i pàgines d'assets documentades.
- **Rendiment:** `StaticBatcher` per cel·les, `ChunkedMultiMesh` per a runa/vegetació, `ReflectionProbe` a les zones cobertes, VoxelGI només als interiors. Cap districte no ha de superar gaire l'empremta d'El Raso.
- **Proves:** nova suite `test_ciudad_caos.gd` (desbloqueig només després de l'epíleg, portal barrat abans, arribada a l'Arrabal, fita provincial i cost de rutes, transicions entre districtes, mapes i títols registrats, paletes de 6 colors, objectius d'origen assolibles) més les actualitzacions de les suites de mapa provincial, transicions i registres. Executar les auditories `audit_zfight.gd`, `audit_overlaps_all.gd`, `audit_light_signs_all.gd` i `audit_curtains_posters_all.gd` sobre les escenes noves.
- **Documentació per fase:** `Mecàniques del joc.md`, `Inici.md`, `TO DO.md`, aquest pla i les pàgines d'assets/escenes que calgui; afegir un consell a `LoadingScreen.MECHANIC_TIPS` quan s'estreni la ruta o un sistema nou.

---

## 7. Fases d'implementació

- [x] **Fase 1 — Viatge i El Arrabal.** Fet el 2026-12-24: flag `caos_desbloquejat` en mostrar l'epíleg de la Successió, viatge en tancar-lo, carretera de llevant d'El Raso amb control i barrera, ubicació provincial `ciudad_caos` amb ruta de 2 racions, i `caos_arrabal.tscn` jugable (Control, Mercat de la Chapa, Cobertizo amb banc, Barracas, Posada, 7 NPCs, botigues `arrabal` i `posada`, mapa local, paleta, títol i proves). Detall a [[El Arrabal (Ciudad Caos)]].
- [x] **Fase 2 — El Casco Viejo i El Coso.** Feta el 2026-12-24: `caos_casco.tscn` amb portal des d'El Arrabal, plaça, catedral en ruïnes, palau episcopal, adoberies, Terra Lliure, Hospital de la Caritat i recinte d'El Coso (i pas tallat a l'Ensanche); `caos_caridad.tscn` (Jesuïtes, botiga `caridad`, cura i almoina); `caos_coso.tscn` (Horda, arena, El Mayoral i `troba_nova_font_esclaus`); 6 NPCs, diàlegs, efecte `faction_relation`, mapes, paletes, configs i proves. Vegeu [[El Casco Viejo (Ciudad Caos)]].
- [x] **Fase 3 — El Ensanche i l'Embaixada.** Feta el 2026-12-24: `caos_ensanche.tscn` (portal obert des del Casco, plaça de la Reconstrucció, grua aturada, monument inacabat, bloques de formigó, Casa de Canvi de los Barons, Delegació del Tecnat, pas tallat a l'Estació) i `caos_embajada.tscn` (interior Art Deco de marbre negre i llautó amb l'Embajadora Clara); 5 NPCs, botigues `barones`/`tecnat`/`embajada`, objecte `radio_alt_rang`, objectius d'origen diplomàtic i científic, relacions de facció, mapes, paletes, configs i proves. Vegeu [[El Ensanche (Ciudad Caos)]].
- [x] **Fase 4 - La Estación.** Feta el 2026-12-24: `scenes/caos_estacion.tscn` i `scenes/caos_almacen.tscn`, edifici de l'estació amb pas `ESTACIÓN` i rellotge, andana i marquesina de ferro amb coberta parcial, quatre vies amb vagons i senyals vermells, Mercado Negro (La Sombra, botiga `estacion`), Talleres amb `BancFabricacioEstacion`, Corrales de la Horda (El Corralero, Matón, presoner, Nadia de Terra Lliure), Almacén exterior i interior amb botí persistent, registre `registre_estacion`, gàbia i Preso del Almacén alliberable; tancament narratiu de l'origen de l'esclavista (`estacion_esclavista_tancat`). Vegeu [[La Estación (Ciudad Caos)]].
- [ ] **Fase 5 - Contingut i poliment.** Missions secundàries, converses ambientals, veus (segons el pla de doblament), so posicional, decals i desgast finals, LOD/optimització, auditories i documentació.

## 8. Decisions preses a la Fase 1 i obertes

- **Portal d'El Raso:** brancal propi a l'extrem est de l'Esplanada industrial (Z 76), separat del Camí de la platja, amb pòrtic `CIUDAD CAOS`, garita i barrera.
- **Cost del viatge ràpid:** 2 racions des d'El Raso (Naufragi o Camp fins a Ciudad Caos, 3 racions via El Raso).
- **Cobertizo i Posada:** en la primera passada són exteriors amb taulell i banc funcionals (sense interior); l'interior queda per a fases posteriors.
- **Ordre de producció:** Arrabal → Casco → Ensanche → Estación; les Fases 1, 2, 3 i 4 ja són fetes.
- Segueix obert si es volen interiors de la Posada/Cobertizo i el nom definitiu dels districtes en el moment d'implementar-los.
- **Repoliment 2027-01-01 (fases A–D, aprovades per l'usuari):** accés obert des del primer dia; sense Embaixada de la CdE (a Zaragoza), sense Terra Lliure i sense delegació del Tecnat (aïllacionista: la Salma hi contacta pel seu compte i la veu envia a Granada); els Barons pugen per compte amb dipòsits i feina, no per donatius; la Horda queda reduïda a El Corralero, amb la gàbia com a negoci local de deutors i El Coso com a plaça local. El Contracte GA és de la Guàrdia Atlàntica. La ciutat no té govern: és el mercat on es converteixen diners, informació i gent entre els tres poders.
