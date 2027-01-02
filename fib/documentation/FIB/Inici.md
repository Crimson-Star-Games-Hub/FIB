---
tags: [index, documentacio]
---

# Codename Iberia — Documentació

Vault de documentació del joc **Codename Iberia** (abans FIB) (Godot 4.6, estètica art decó negre i daurat, post-apocalíptic).

## Pàgines

- **Registre de canvis:** és a les descripcions dels pull requests i a `git log`. El changelog antic (fins al 2026-12-31) es va retirar perquè feia conflictuar tots els PRs; es recupera amb `git show fa9e7649:fib/documentation/FIB/Changelog.md`.
- [[Mecàniques del joc]] — resum de tots els sistemes i apartats del joc.
- [[Afegir una ubicació nova]] — guia pas a pas: la fitxa única de cada lloc (`scripts/locations/`), l'escena base i el registre.
- [[Afegir un NPC nou]] — guia pas a pas: la fitxa de cada NPC, la fàbrica i el spawner base.
- [[TO DO]] — llista permanent de coses pendents demanades per a més endavant.
- [[Workflow OpenCode + Claude (gràfics)]] — repartiment entre les dues IA: Claude dissenya assets/textures a la seva branca, OpenCode integra a Godot; briefs, worktrees paral·lels, control de qualitat i xec-listes d'entrega.
- [[Projecte GOTY]] — pla per consolidar el joc abans d'afegir-hi coses: errors, coherència i profunditat de les mecàniques, per fases.
- [[Pla de qualitat i polit]] — roadmap de millores, QoL, rendiment i polit per fases.
- [[Pla gràfic realista i optimitzat]] — proposta per fases (2026-12-29) de rendiment, materials, il·luminació, assets i interfície, amb mesures reals i pressupostos.
- [[Assets Brutalistes de l'Hospital]] — catàleg, materials i arquitectura Brutalista/Racionalista de l'Hospital Central (interior i exterior).
- [[Assets Brutalistes de les cases]] — catàleg, materials i interior Brutalista de les cases dels veïns d'El Raso.
- [[Assets Brutalistes de l'Església]] — catàleg, materials i interior Brutalista/Racionalista de l'església de El Raso.
- [[Assets Brutalistes de l'Ajuntament]] — catàleg, materials i interior Brutalista/Racionalista de l'Ajuntament de El Raso (30 models de Blender).
- [[Assets Brutalistes del Clavegueram i el Búnker]] — catàleg, materials i arquitectura Brutalista/Racionalista del clavegueram i del búnker de l'Inhibidor (models de la fase 4: sales, equipament, restes i portes blindades).
- [[Assets Brutalistes d'El Raso, la gasolinera i el Motel]] — catàleg, materials i arquitectura Brutalista/Racionalista de l'exterior d'El Raso, la gasolinera/mercat i el Motel (57 models de Blender).
- [[Bosc perimetral d'El Raso]] — bosc realista no transitable, textures CC0 de Poly Haven, instanciació MultiMesh, LODs, lots espacials i carretera del bosc.
- [[Camp dels Vàndalos]] — clariana improvisada al bosc d'El Raso: camí de terra des del portal de ponent, palissada i filferro punxós, torre de guaita, tugurio de la droga, clos de baralles, tron del líder i els quatre vàndalos (Javier i el vigilant amb diàleg; porta amb permís de pas).
- [[Missió Successió]] — disseny i implementació de la missió Successió: quatre candidats a substituir l'Alcalde, objectius opcionals, recompenses variables, assalts amb acompanyants i epílegs.
- [[Missions principals]] — les dues trames del joc (la peça orbital de l'Alcalde i la guerra CdE–SGH pel riu Ebre), les decisions tancades i l'estat d'implementació per fases.
- [[Casa ranchera de Paco]] — casa de camp als afores de llevant d'El Raso: xavola post-apocalíptica de xapa, taulons i teules reaprofitades, cobert, parada amb 28 fruites i verdures GLB de Blender (amb meló), 10 parcel·les de cultiu, clos amb molí de vent i la vaca orgànica rigada de Blender amb Remesh Voxel (28.260 tris, 22 ossos i animacions `Idle`/`Walk`/`Graze`/`Death`), espantaocells refet, casa rural bonica i cinc mòduls de casa reutilitzables al kit, Paco (NPC únic que ven 5 aliments i té un cotxe tapat) i la seva botiga `paco`.
- [[Rendiment i LODs]] — pla i resultats de la passada de rendiment del 2026-12-19: LODs del bosc, `ChunkedMultiMesh`, `StaticBatcher` per cel·les, presets i mesures abans/després.
- [[Il·luminació avançada (Fase F)]] — VoxelGI cuit amb GPU als 15 interiors, `FogVolume` per als feixos de llum, `light_projector` procedural per als focus, SSR actiu a Alt i calibratge de bloom/HDR emissiu per preset.
- [[Assets Brutalistes de la Platja del Naufragi]] — catàleg, materials i estructura Brutalista/Racionalista de la Platja del Naufragi: far, caseta de la Confraria, embarcador, escullera, vaixell CSCL Europa i natura costanera (34 models de Blender).
- [[Assets Brutalistes de les Catacumbes]] — catàleg, materials i arquitectura Brutalista/Racionalista de les catacumbes de l'Església de El Raso (15 models de Blender).
- [[Assets Brutalistes de les Fàbriques Bessones]] — catàleg, materials i arquitectura Brutalista/Racionalista dels interiors de Conserves del Mar, Hierros del Mar i Textiles Ruiz (38 models de Blender).
- [[Disseny de la mansió]] — plànol espacial de la mansió de dues plantes (primera missió).
- [[Disseny de NPCs i missió El Banquet]] — NPCs, diàlegs i estructura de la missió del banquet.
- [[Construcció]] — el mode de construcció: controls, costos, catàleg i com afegir una peça o una zona nova.
- [[Pla de viatges i vehicles]] — les sis fases fetes (El Raso obert, descoberta de capitals, caravana, sis vehicles, tren, el viatge animat amb esdeveniments i set escenes de carretera, amb l'ós, i Granada amb gent).
- [[Ós mutant]] — model, pelatge, moviments i combat de l'ós de la carretera.
- [[Escriure esdeveniments de viatge]] — com s'escriu un esdeveniment del camí: un fitxer JSON amb textos, respostes, controls i efectes, com fer que porti a una escena de carretera i com provar-lo.
- [[Disseny del Motel]] — plànol de l'interior del Motel, NPCs i les quatre resolucions del rescat.
- [[Pla dels kits de ciutats]] — proposta (2026-12-31) per deixar fets els assets 3D i el disseny de Granada, Puerto Hundido (València), M-Zero (Madrid), Zaragoza i Barcelona: capes de facció, peces, districtes, fases i decisions per confirmar.
- [[Pla de Ciudad Caos]] — pla complet de Ciudad Caos: desbloqueig i viatge després de la Successió, quatre districtes en escenes separades, interiors, faccions, missions d'origen, estil arquitectònic i fases d'implementació.
- [[Guia per muntar les ciutats]] — les cinc ciutats, ja jugables, amb catorze districtes i quatre interiors, com se'n fa un amb una taula i un comprovador, i encàrrecs ja escrits per continuar amb OpenCode i DeepSeek.
- [[Catàleg dels kits de ciutats]] — les 324 peces de les cinc ciutats, de les quatre faccions, de l'Hospital Universitari de Terrassa (`HUT_`) i d'un hospital genèric sense nom (`HOS_`), amb mides, portes i com es col·loca cada una (la genera `tools/city_kit_catalog.gd`).
- [[Pla de Ciudad Caos 2.0]] — redisseny visual, amb els quatre districtes acabats i la ciutat tancada (so, mapes i rendiment): la Múrcia contemporània com a base, blocs populars brutalistes, enclavaments Art Déco, riu Segura, referències, kit de façanes i fases.
- [[El Arrabal (Ciudad Caos)]] — Fase 1 de Ciudad Caos: accés desbloquejat per l'epíleg de la Successió, carretera d'El Raso, escena d'El Arrabal (mercat, taller, barraques, posada), NPCs, botigues, mapa local i auditories.
- [[El Casco Viejo (Ciudad Caos)]] — Fase 2 de Ciudad Caos: El Casco Viejo (catedral en ruïnes, Palau Episcopal, Hospital de la Caritat, El Coso i Adoberies), interiors dels Jesuïtes i de la Horda, diàlegs, botiga `caridad`, efecte de relació de facció i auditories.
- [[El Ensanche (Ciudad Caos)]] — Fase 3 de Ciudad Caos: plaça de la Reconstrucció, antic casino en ruïnes, La Colonia, Casa de Canvi dels Barons i Delegació del Tecnat; com es fan les ferides dels edificis.
- [[La Estación (Ciudad Caos)]] — Fase 4 de Ciudad Caos: l'estació de Múrcia amb andana, marquesina i vagons; Mercado Negro de La Sombra, Talleres amb banc de fabricació, Corrales de la Horda i Almacén interior amb botí, registre i alliberament del pres; portal obert des de l'Ensanche i tancament narratiu de l'origen de l'esclavista.
- [[Venta del Contador]] — casa de camí a mig camí de Granada, on l'Alcalde passa l'última nit; també explica com es fa un lloc a mitja carretera.
- [[Hospital Universitari de Terrassa]] — primer node satèl·lit de la província de Barcelona: campus exterior amb l'edifici real refet i mig esfondrat, banderes de Terra Lliure i planta baixa interior, descobert en descobrir Barcelona; Terrassa i Sabadell seran les dues ubicacions següents de la província.
- [[Disseny de l'Església i les Catacumbes]] — plànol de l'església catòlica, la congregació i les catacumbes del darrere.
- [[Disseny de les fàbriques bessones]] — plànol dels tres interiors del polígon industrial i la producció de cada nau.
- [[Disseny de la Platja del Naufragi]] — la cala del CSCL Europa, el camí costaner, el buc encallat i el far.
- [[Guia de diàlegs i lore]] — cronologia, regla contra el lore dump, canon d'El Raso i checklist per escriure diàlegs.
- [[Registre de diàlegs]] — tots els diàlegs agrupats per zona amb l'estat de revisió (pàgina generada amb `tools/dialogue_review.py`).
- [[Hub local]] — hub web `127.0.0.1:8765`: panell accionable, editor de diàlegs, To Do, peticions per a Claude/agents, feedback in-game [F8], llegidor de la documentació amb wikilinks i pestanya de Git/PRs per detectar branques sense PR i publicar-les.
- [[Escriure als ordinadors]] — com escriure entrades de lore i accions a la pantalla retro dels ordinadors (`terminals/`), i quin fitxer és cadascun.
- [[Lore del Joc]] — els tres grans poders d'Ibèria i el rerefons polític del món.
- [[Assets hero de la mansió]] — catàleg, pipeline Blender, materials i convencions dels 30 assets Art Deco de la mansió.
- [[Armes reals]] — les quinze armes basades en models reals: estadístiques, modificacions i on viu cada peça.
- [[Assets hero de la Fase C]] — catàleg, convencions i integració del tier hero de la Fase C: 7 armes, terminal de l'Inhibidor, llar, teles amb plecs, variants de trons i caixes, HeroDressing, portes HERO i banc de fabricació.
- [[Pantalles animades]] — monitors, ordinadors, televisors i visors en moviment: tipus, textos i com afegir-ne.
- [[Assets de reserva]] — guia del kit de peces fetes per avançat (mobles, vehicles, rètols, plantes, runa...), encara sense lloc a cap escena: com posar-ne, canviar-ne el color i afegir-ne.
- [[Catàleg dels assets de reserva]] — llista completa del kit per famílies, amb mides i etiquetes (la genera `tools/reserva_catalog.gd`).
- [[Personatges modulars (Fase E)]] - personatges modulars realistes amb MakeHuman/MPFB2 + Blender (53 ossos, 12 tons de pell amb rostre masculí/femení, variants envellides amb arrugues, cicatrius, 10 formes de cara i 10 trets, 5 complexions, 34 pentinats, 6 barbes, roba interior i 30 malles de roba per gènere amb plecs simulats, 51 objectes de roba i 24 armadures, cascos, barrets i màscares visibles), perfils de rol i gènere (`CharacterStyleLibrary`), roba al cadàver, `ClothingLibrary`, `ModularCharacter`, animacions procedurals (`CharacterAnimator`: parlar, apuntar, cops, rebre mal i morir), combat armat dels NPCs (`NpcWeaponLibrary`/`NpcCombat`), `CharacterPreview`, `ZonePalette` i unificació d'armes/NPCs.
- [[Gossos mutants del clavegueram]] — model realista i animat dels gossos mutants (Tripo Studio + Blender: 38 ossos, 6 animacions Idle/Walk/Run/Attack/Hit/Death, textures PBR incrustades), integració amb `MutantDog`/`Enemy` i cadàvers persistents.
- [[Kit Ciudad (exteriors)]] — 177 models d'exterior per a zones futures: edificis, ruïnes, mòduls, carrer, vehicles, trens, horta, carretera i control de pas. Galeria, carregador i catàleg. Encara no surten a cap escena.
- [[Pickups d'objectes (Blender)]] — els 44 models dels objectes solts: begudes, menjar, medicina, munició, ferralla, papers, monedes i roba.
- [[Doblament (veu dels NPCs)]] — com es generen i reprodueixen les veus dels NPCs (OmniVoice, manifest i proves).

## Per a la IA

Abans de començar a treballar: mira `git log` i els últims pull requests per saber l'estat actual.
En acabar qualsevol sessió amb canvis: explica els canvis a la descripció del pull request i, si s'han tocat mecàniques, actualitza [[Mecàniques del joc]].
Tot el que l'usuari digui que queda **per a més endavant** s'apunta a [[TO DO]] a la mateixa sessió.
